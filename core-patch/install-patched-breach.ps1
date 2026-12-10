<#
.SYNOPSIS
  Builds LocalExile's Breach module with the Genesis Tree hooks (genesis-tree-hooks.patch) and installs it into a
  LocalExile release, or puts the original back.

.DESCRIPTION
  Reads the release's commit from release.json, checks that commit out of LocalExile's repository (or uses -Source),
  applies the patch, builds the Breach module in Release as build-release.ps1 does, and replaces
  Modules\Core\Content\Breach\bin\breach.dll and .pdb. The originals are kept in Modules-original-<version>\Breach\ the
  first time. Run it again after every LocalExile update: an update brings an unpatched Breach module, and the
  genesis327 mod then fails to compile until this script is run. Close LocalExile first. Needs git and the .NET 10 SDK.

.EXAMPLE
  .\install-patched-breach.ps1 -LocalExile D:\Games\LocalExile\LocalExile
.EXAMPLE
  .\install-patched-breach.ps1 -LocalExile D:\Games\LocalExile\LocalExile -Restore
#>
param(
    [Parameter(Mandatory)] [string]$LocalExile,
    # A LocalExile checkout at the release's commit, instead of cloning one (it is patched in place).
    [string]$Source,
    [switch]$Restore
)
$ErrorActionPreference = 'Stop'
function Check-Exit([string]$what) { if ($LASTEXITCODE -ne 0) { throw "$what failed (exit $LASTEXITCODE)." } }

$root = (Resolve-Path -LiteralPath $LocalExile).Path
$release = Get-Content -Raw (Join-Path $root 'release.json') | ConvertFrom-Json
$bin = Join-Path $root 'Modules\Core\Content\Breach\bin'
$backup = Join-Path $root "Modules-original-$($release.version)\Breach"
$files = 'breach.dll', 'breach.pdb'

if (Get-Process -Name 'GameServer.Gateway' -ErrorAction SilentlyContinue) { throw 'The Gateway is running: close LocalExile first.' }
if (-not (Test-Path (Join-Path $bin 'breach.dll'))) { throw "No Breach module in $bin." }

if ($Restore) {
    foreach ($f in $files) {
        if (-not (Test-Path (Join-Path $backup $f))) { throw "No original $f in $backup." }
        Copy-Item -LiteralPath (Join-Path $backup $f) -Destination $bin -Force
    }
    Write-Host "Restored the original Breach module of LocalExile $($release.version). The genesis327 mod will not compile with it: disable it in Waypoint."
    return
}

$patch = Join-Path $PSScriptRoot 'genesis-tree-hooks.patch'
$work = Join-Path ([IO.Path]::GetTempPath()) "localexile-genesis327-$($release.commit.Substring(0, 7))"
if (-not $Source) {
    $Source = Join-Path $work 'src'
    if (-not (Test-Path (Join-Path $Source '.git'))) {
        git clone --filter=blob:none --no-checkout https://github.com/LocalExile/LocalExile.git $Source; Check-Exit 'git clone'
    }
    git -C $Source fetch --filter=blob:none origin $release.commit; Check-Exit 'git fetch'
    git -C $Source checkout --force --detach $release.commit; Check-Exit 'git checkout'
    git -C $Source clean -fdq -- Modules tests
}
$head = (git -C $Source rev-parse HEAD).Trim()
if ($head -ne $release.commit) { throw "$Source is at $head; LocalExile $($release.version) is $($release.commit)." }

# Windows PowerShell turns a redirected native stderr line into an error: not a stop here.
$ErrorActionPreference = 'Continue'
git -C $Source apply --check --reverse $patch 2>$null
$applied = $LASTEXITCODE -eq 0
$ErrorActionPreference = 'Stop'
if ($applied) { Write-Host 'The patch is already applied.' }
else { git -C $Source apply $patch; Check-Exit 'git apply (the patch does not fit this LocalExile version)' }

$project = Join-Path $Source 'Modules\Core\Content\Breach'
dotnet build (Join-Path $project 'Breach.csproj') -c Release "-p:Version=$($release.version)" `
    "-p:InformationalVersion=$($release.version)+$($release.commit).genesis327" -p:SatelliteResourceLanguages=en -v q -nologo
Check-Exit 'dotnet build'

if (-not (Test-Path $backup)) {
    New-Item -ItemType Directory -Path $backup -Force | Out-Null
    foreach ($f in $files) { Copy-Item -LiteralPath (Join-Path $bin $f) -Destination $backup }
    Write-Host "Kept the original Breach module in $backup."
}
foreach ($f in $files) { Copy-Item -LiteralPath (Join-Path $project "bin\$f") -Destination $bin -Force }
Write-Host "Installed the patched Breach module into $bin. Start LocalExile; the Gateway log should say 'loaded genesis327'."
