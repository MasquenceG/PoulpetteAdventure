# Reconstruit les animations de Poulpette et leur planche de revue.
#
#   .\assets-src\personnages\poulpette\build.ps1        construit les .pxs existants
#   .\assets-src\personnages\poulpette\build.ps1 -Rig   regenere d'abord les .pxs depuis
#                                                       poulpette.lua (ECRASE les retouches
#                                                       faites a la main dans les .pxs)
#
# Sorties : build\ (png, gif, aseprite) et assets-src\.apercu\poulpette_planche.png.

param([switch]$Rig)

$ErrorActionPreference = 'Continue'   # docker ecrit son statut sur stderr
$here = $PSScriptRoot
$root = (Resolve-Path (Join-Path $here '..\..\..')).Path
$ase = Join-Path $root 'ase.ps1'
$out = Join-Path $here 'build'

if ($Rig) {
    Push-Location $here
    & $ase lua poulpette.lua
    Pop-Location
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

& (Join-Path $root 'assets-src\build.ps1') -Filtre 'personnages\poulpette'
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$dir = '/host/' + $out.Substring(0, 1).ToLower() + '/' + $out.Substring(3).Replace('\', '/')
$apercu = Join-Path $root 'assets-src\.apercu'
New-Item -ItemType Directory -Force $apercu | Out-Null
Push-Location $apercu
& $ase lua (Join-Path $here 'planche.lua') "dir=$dir" k=3
Pop-Location
