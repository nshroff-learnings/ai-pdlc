[CmdletBinding()]
param(
 [Parameter(Mandatory)][ValidateSet('New','Status','Record','Memory','Context','CheckIntake','Approve','Advance')][string]$Action,
 [string]$WorkflowId,[ValidateSet('platform-change','incident','vulnerability','pr-review','optimize','prevent')][string]$Type,
 [string]$Request,[string]$InputFile,[string]$Agent,[string]$ExpectedHash,
 [ValidateSet('intake','requirements','design','delivery')][string]$Stage,
 [ValidateSet('answer','finding','evidence','decision','contract','handoff','question','evaluation')][string]$Kind
)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
function SaveJson($path,$obj){ $tmp="$path.$([guid]::NewGuid().ToString('N')).tmp"; $obj | ConvertTo-Json -Depth 30 | Set-Content -LiteralPath $tmp -Encoding utf8; [IO.File]::Move($tmp,$path,$true) }
function ReadJson($path){ Get-Content -LiteralPath $path -Raw | ConvertFrom-Json }
function Hash($path){ (Get-FileHash -LiteralPath $path -Algorithm SHA256).Hash }
if($Action -eq 'New'){
 if(!$Type -or !$Request){throw 'Type and Request required'}
 $dir=& "$PSScriptRoot/New-Workflow.ps1" -Type $Type -Request $Request
 foreach($sub in @('memory','context','approvals','evaluations')){New-Item -ItemType Directory -Path (Join-Path $dir $sub) -Force | Out-Null}
 Copy-Item "$root/templates/intake.md" "$dir/intake.md"; Copy-Item "$root/templates/intake.json" "$dir/intake.json"
 SaveJson "$dir/state.json" @{id=(Split-Path $dir -Leaf);stage='intake';type=$Type;revision=0}
 Write-Output $dir; return
}
if($WorkflowId -notmatch '^[a-f0-9]{32}$'){throw 'Invalid workflow ID'}
$dir=Join-Path $root "runs/$WorkflowId"
if(!(Test-Path -LiteralPath "$dir/state.json")){throw 'Unknown V2 workflow'}
$lock=[IO.File]::Open("$dir/.lock",[IO.FileMode]::OpenOrCreate,[IO.FileAccess]::ReadWrite,[IO.FileShare]::None)
try {
 $state=ReadJson "$dir/state.json"
 function Artifact($s){Join-Path $dir "$s.md"}
 function CheckIntake {
  $i=ReadJson "$dir/intake.json"
  foreach($k in @('problem','objectives','scope','environments','constraints','successCriteria','rollback','sources')){if(!$i.$k){throw "Missing intake field: $k"}}
  if($null -eq $i.PSObject.Properties['blockingQuestions'] -or @($i.blockingQuestions).Count -gt 0){throw 'Blocking questions remain or field missing'}
  if((Get-Content -LiteralPath "$dir/intake.md" -Raw) -eq (Get-Content -LiteralPath "$root/templates/intake.md" -Raw)){throw 'Intake markdown not completed'}
 }
 function CheckApproval($s){
  $a=ReadJson "$dir/approvals/$s.json"
  if($a.hash -ne (Hash (Artifact $s))){throw "Stale $s approval"}
  if($s -eq 'intake' -and $a.intakeJsonHash -ne (Hash "$dir/intake.json")){throw 'Stale intake JSON approval'}
 }
 switch($Action){
 'Status' { $state | ConvertTo-Json -Depth 10 }
 'Memory' { @(Get-ChildItem "$dir/memory","$dir/findings" -Filter '*.json' -File | ForEach-Object {ReadJson $_.FullName}) | ConvertTo-Json -Depth 30 }
 'Record' {if(!$Kind -or !$InputFile){throw 'Kind and InputFile required'}; $v=ReadJson $InputFile; foreach($k in @('agent','summary','status')){if(!$v.$k){throw "Missing $k"}}; $id=[guid]::NewGuid().ToString('N'); SaveJson "$dir/memory/$id.json" @{id=$id;kind=$Kind;created=[datetime]::UtcNow.ToString('o');data=$v}; $id}
 'Context' {if($Agent -notmatch '^[a-z0-9-]+$' -or !$InputFile){throw 'Agent and InputFile required'}; $v=ReadJson $InputFile; if(!$v.task -or !$v.sources){throw 'Context requires task and sources'}; $id=[guid]::NewGuid().ToString('N'); SaveJson "$dir/context/$Agent-$id.json" $v; $id}
 'CheckIntake' {CheckIntake; Hash "$dir/intake.md"}
 'Approve' {if(!$Stage -or $state.stage -ne $Stage){throw 'Wrong approval stage'}; if($Stage -eq 'intake'){CheckIntake}; $h=Hash (Artifact $Stage); if(!$ExpectedHash -or $h -ne $ExpectedHash){throw 'Artifact hash mismatch'}; $a=@{stage=$Stage;hash=$h;recorded=[datetime]::UtcNow.ToString('o');operator=[Environment]::UserName}; if($Stage -eq 'intake'){$a.intakeJsonHash=Hash "$dir/intake.json"}; SaveJson "$dir/approvals/$Stage.json" $a}
 'Advance' {
  $stages=@('intake','requirements','design','implementation','judgment','delivery','complete'); $n=[array]::IndexOf($stages,$state.stage); if($n -lt 0 -or $n -ge 6){throw 'No next stage'}
  foreach($s in @('intake','requirements','design')){if([array]::IndexOf($stages,$s) -le $n){CheckApproval $s}}
  if($n -ge 3){$v=ReadJson "$dir/validation.json"; if(!$v.checks -or @($v.checks | Where-Object {$_.passed -ne $true -or !$_.evidence -or !$_.name}).Count){throw 'Validation missing or failed'}}
  if($n -ge 4){$j=ReadJson "$dir/review.json"; if($j.verdict -ne 'pass' -or $j.independent -ne $true -or !$j.evidence){throw 'Independent review missing or failed'}}
  if($n -eq 5){CheckApproval delivery}
  $state.stage=$stages[$n+1]; $state.revision++; SaveJson "$dir/state.json" $state; $state.stage
 }
 }
} finally {$lock.Dispose()}
