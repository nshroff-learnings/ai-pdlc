param([Parameter(Mandatory)][ValidateSet('platform-change','incident','vulnerability','pr-review','optimize','prevent')][string]$Type,[Parameter(Mandatory)][string]$Request)
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$id=[guid]::NewGuid().ToString('N')
$dir=Join-Path $root "runs/$id"
foreach($sub in @('findings','evidence','reviews','proposals')) { New-Item -ItemType Directory -Path (Join-Path $dir $sub) -Force | Out-Null }
@{id=$id;type=$Type;request=$Request;created=[DateTime]::UtcNow.ToString('o');status='intake'} | ConvertTo-Json | Set-Content -LiteralPath (Join-Path $dir 'request.json') -Encoding utf8
Write-Output $dir
