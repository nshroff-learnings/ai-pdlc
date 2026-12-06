param([Parameter(Mandatory)][string]$WorkflowId,[Parameter(Mandatory)][string]$InputFile)
$ErrorActionPreference='Stop'
if($WorkflowId -notmatch '^[a-f0-9]{32}$'){throw 'Invalid workflow ID'}
$root=Split-Path $PSScriptRoot -Parent
$dir=Join-Path $root "runs/$WorkflowId/findings"
if(!(Test-Path -LiteralPath $dir -PathType Container)){throw 'Unknown workflow'}
$f=Get-Content -LiteralPath $InputFile -Raw | ConvertFrom-Json
foreach($key in @('agent','observation','evidence','status')){if(!$f.$key){throw "Missing $key"}}
if($f.status -notin @('verified','hypothesis','blocked')){throw 'Invalid status'}
$id=[guid]::NewGuid().ToString('N')
@{id=$id;workflow=$WorkflowId;agent=$f.agent;observation=$f.observation;evidence=$f.evidence;status=$f.status;created=[DateTime]::UtcNow.ToString('o')} | ConvertTo-Json -Depth 10 | Set-Content -LiteralPath (Join-Path $dir "$id.json") -Encoding utf8
Write-Output $id
