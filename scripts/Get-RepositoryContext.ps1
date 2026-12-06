param([Parameter(Mandatory)][string]$RepositoryId,[string]$Target='')
$ErrorActionPreference='Stop'
$root=Split-Path $PSScriptRoot -Parent
$config=Join-Path $root 'config/repositories.local.json'
if(!(Test-Path -LiteralPath $config)){ $config=Join-Path $root 'config/repositories.json' }
$repo=@((Get-Content -LiteralPath $config -Raw | ConvertFrom-Json).repositories | Where-Object id -eq $RepositoryId)
if($repo.Count -ne 1){throw 'Repository not uniquely registered'}
$base=(Resolve-Path -LiteralPath $repo[0].path).Path
$sha=& git -C $base rev-parse HEAD
if($LASTEXITCODE -ne 0){throw 'Git revision unavailable'}
$dirty=@(& git -C $base status --porcelain)
if($LASTEXITCODE -ne 0){throw 'Git status unavailable'}
$paths=@($repo[0].mandatory)
if($Target){
 $full=[IO.Path]::GetFullPath((Join-Path $base $Target))
 $relative=[IO.Path]::GetRelativePath($base,$full)
 if($relative -eq '..' -or $relative.StartsWith('../') -or $relative.StartsWith('..\')){throw 'Target outside repository'}
 $dir=Split-Path $full -Parent
 while($dir -and $dir -ne $base){$p=Join-Path $dir 'AGENTS.md';if(Test-Path -LiteralPath $p){$paths+= [IO.Path]::GetRelativePath($base,$p)};$dir=Split-Path $dir -Parent}
}
$files=@(foreach($p in ($paths | Select-Object -Unique)){ $f=Join-Path $base $p; if(!(Test-Path -LiteralPath $f -PathType Leaf)){throw "Missing mandatory context: $p"}; @{path=$f;sha256=(Get-FileHash -LiteralPath $f).Hash} })
@{repository=$RepositoryId;commit=$sha;dirty=($dirty.Count -gt 0);files=$files} | ConvertTo-Json -Depth 6
