$ErrorActionPreference='Stop'
$p="$PSScriptRoot/Invoke-PDLC.ps1"
$d=& $p -Action New -Type incident -Request 'Synthetic test'
$id=Split-Path $d -Leaf
try {
 $blocked=$false; try { & $p -Action Advance -WorkflowId $id } catch {$blocked=$true}; if(!$blocked){throw 'Unapproved transition allowed'}
 $blocked=$false; try { & $p -Action CheckIntake -WorkflowId $id } catch {$blocked=$true}; if(!$blocked){throw 'Empty intake accepted'}
 $f=Join-Path $d 'test.json'; @{agent='intake-agent';summary='synthetic answer';status='confirmed'} | ConvertTo-Json | Set-Content $f
 & $p -Action Record -WorkflowId $id -Kind answer -InputFile $f | Out-Null
 if(!( & $p -Action Memory -WorkflowId $id)){throw 'Memory missing'}
 Write-Output 'V2 smoke checks passed'
} finally {Remove-Item -LiteralPath $d -Recurse -Force}
