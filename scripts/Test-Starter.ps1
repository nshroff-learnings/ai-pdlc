$ErrorActionPreference='Stop'
$dir=& "$PSScriptRoot/New-Workflow.ps1" -Type incident -Request 'Synthetic test only'
$id=Split-Path $dir -Leaf
$file=Join-Path $dir 'evidence/test.json'
@{agent='sre-agent';observation='Synthetic observation';evidence=@('fixture');status='hypothesis'} | ConvertTo-Json | Set-Content -LiteralPath $file
& "$PSScriptRoot/Publish-Finding.ps1" -WorkflowId $id -InputFile $file | Out-Null
if(@(Get-ChildItem -LiteralPath (Join-Path $dir 'findings') -Filter '*.json').Count -ne 1){throw 'Finding test failed'}
Write-Output "Smoke test passed: $dir"
