<#
.SYNOPSIS
  Builds the genesis327 mod's client half: a copy of your client's Data/PassiveSkills.datc64 whose 52 Genesis Tree
  nodes have their 3.27 stats, so the tree's tooltips show the values the mod applies.

.DESCRIPTION
  Reads the table from the LocalExile release's own Client/ (never from this repository, which holds no game data),
  changes only the Genesis Tree rows listed in data/genesis-3.27-client.json, and writes
  mods/genesis327/client-assets/Data/PassiveSkills.datc64. Then install mods/genesis327 with Waypoint's
  "Install from folder". Run it again after a client update, and reinstall. Needs the .NET 10 SDK.

.EXAMPLE
  .\tools\build-client-table.ps1 -LocalExile D:\Games\LocalExile\LocalExile
#>
param([Parameter(Mandatory)] [string]$LocalExile)
$ErrorActionPreference = 'Stop'
$root = (Resolve-Path -LiteralPath $LocalExile).Path
$repo = Split-Path -Parent $PSScriptRoot
$out = Join-Path $repo 'mods\genesis327\client-assets\Data\PassiveSkills.datc64'
dotnet run --project (Join-Path $PSScriptRoot 'GenesisClientTable') -c Release -v q "-p:LocalExile=$root" -- `
    $root (Join-Path $repo 'data\genesis-3.27-client.json') $out
if ($LASTEXITCODE -ne 0) { throw "Building the client table failed (exit $LASTEXITCODE)." }
Write-Host "Now install $(Join-Path $repo 'mods\genesis327') with Waypoint's 'Install from folder' (it asks you to confirm the replaced table)."
