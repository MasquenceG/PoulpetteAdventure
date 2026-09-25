# Construit toutes les sources d'assets du jeu, et livre les PNG au jeu.
#
#   .\assets-src\build.ps1                  construit tout
#   .\assets-src\build.ps1 -Filtre poulpette   seulement les sources dont le chemin contient "poulpette"
#   .\assets-src\build.ps1 -Livrer          construit, puis copie dans public/assets/ chaque PNG
#                                           declare "Aseprite" dans public/assets/assets.json
#
# Ce qui est construit :
#   - chaque .pxs qui decrit un sprite (ligne "size") -> <son dossier>\build\
#     (.png, .gif, .aseprite) ; apercu agrandi dans assets-src\.apercu\ ;
#   - chaque script Lua marque "-- @livrable" (en tete) -> lance depuis son
#     dossier, sortie dans <son dossier>\build\. Les scripts generateurs de
#     .pxs (ex. poulpette.lua) n'ont PAS ce marqueur : ils ecraseraient les
#     retouches faites a la main dans les .pxs.
# Les dossiers build\ et .apercu\ sont ignores par git : seuls les .pxs, les
# scripts et les PNG livres dans public/assets/ sont versionnes.

param([switch]$Livrer, [string]$Filtre = '')

$ErrorActionPreference = 'Continue'   # docker ecrit son statut sur stderr
$src = $PSScriptRoot
$root = Split-Path $src -Parent
$ase = Join-Path $root 'ase.ps1'
$echecs = 0

function Ignore([string]$path) {
    return $path -match '\\(build|\.apercu|reference)\\' -or ($Filtre -and $path -notmatch [regex]::Escape($Filtre))
}

# 1. Sprites decrits en .pxs
foreach ($f in Get-ChildItem $src -Recurse -Filter *.pxs) {
    if (Ignore $f.FullName) { continue }
    if (-not (Select-String -LiteralPath $f.FullName -Pattern '^\s*size\s' -Quiet)) { continue }   # palette partagee
    $out = Join-Path $f.DirectoryName 'build'
    $r = @(& $ase build $f.FullName --out $out)
    if ($LASTEXITCODE -ne 0) { $r; $echecs++; continue }
    $r[0]
}

# 2. Scripts Lua qui produisent une image finale (cartes...)
foreach ($f in Get-ChildItem $src -Recurse -Filter *.lua) {
    if (Ignore $f.FullName) { continue }
    if (-not (Select-String -LiteralPath $f.FullName -Pattern '^--\s*@livrable' -Quiet)) { continue }
    Push-Location $f.DirectoryName
    $r = @(& $ase lua $f.FullName --out (Join-Path $f.DirectoryName 'build'))
    $code = $LASTEXITCODE
    Pop-Location
    if ($code -ne 0) { $r; $echecs++; continue }
    $r | Where-Object { $_ -match '^\[ok\]' }
}

if ($echecs -gt 0) { Write-Host "[!] $echecs echec(s)" -ForegroundColor Red; exit 1 }

# 3. Livraison : seulement les assets declares comme dessines avec Aseprite
if ($Livrer) {
    $registre = Get-Content (Join-Path $root 'public\assets\assets.json') -Raw -Encoding UTF8 | ConvertFrom-Json
    $construits = Get-ChildItem $src -Recurse -Filter *.png | Where-Object { $_.FullName -match '\\build\\' }
    foreach ($nom in $registre.assets.PSObject.Properties.Name) {
        $entree = $registre.assets.$nom
        if (-not ($entree.outil -and $entree.outil -match 'Aseprite')) { continue }
        $png = $construits | Where-Object { $_.Name -eq $nom } | Select-Object -First 1
        if (-not $png) { Write-Host "[!] $nom : declare Aseprite mais absent des build\" -ForegroundColor Red; $echecs++; continue }
        Copy-Item $png.FullName (Join-Path $root "public\assets\$nom") -Force
        Write-Host "[livre] $nom" -ForegroundColor Green
    }
    if ($echecs -gt 0) { exit 1 }
}
