# Construit l'icone de l'application (PWA) et ses planches de revue.
#
#   .\assets-src\icones\pwa\build.ps1           construit build\ + planches dans assets-src\.apercu\
#   .\assets-src\icones\pwa\build.ps1 -Livrer   puis copie les 3 PNG dans public\icons\
#
# Les icones ne sont pas des sprites du jeu : elles ne passent pas par
# assets.json ni par `assets-src\build.ps1 -Livrer` (qui ne livre que dans
# public\assets\). Le manifeste qui les reference est dans vite.config.ts.

param([switch]$Livrer)

$ErrorActionPreference = 'Continue'   # docker ecrit son statut sur stderr
$here = $PSScriptRoot
$root = (Resolve-Path (Join-Path $here '..\..\..')).Path
$ase = Join-Path $root 'ase.ps1'
$out = Join-Path $here 'build'

Push-Location $here
& $ase lua (Join-Path $here 'icone.lua') --out $out
$code = $LASTEXITCODE
Pop-Location
if ($code -ne 0) { exit $code }

Push-Location (Join-Path $root 'assets-src\.apercu')
& $ase lua (Join-Path $here 'revue.lua') --out (Join-Path $root 'assets-src\.apercu')
Pop-Location

if ($Livrer) {
    foreach ($nom in 'icon-192.png', 'icon-512.png', 'icon-maskable-512.png') {
        Copy-Item (Join-Path $out $nom) (Join-Path $root "public\icons\$nom") -Force
        Write-Host "[livre] public\icons\$nom" -ForegroundColor Green
    }
}
