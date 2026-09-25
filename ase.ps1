# Aseprite en ligne de commande (Docker), pour dessiner les assets du jeu au
# pixel pres.
#
#   .\ase.ps1 build  <fichier.pxs> [--out <dossier>] [--preview <dossier>]
#   .\ase.ps1 read   <image.png|.gif|.aseprite> [-o <fichier.pxs>] [--frame-w 48]
#   .\ase.ps1 lua    <script.lua> [--out <dossier>] [cle=valeur ...]
#   .\ase.ps1 version
#   .\ase.ps1 ui [stop] [--no-browser]   interface complete dans le navigateur
#
# Format .pxs, bibliotheque Lua, commandes : tools/aseprite/README.md.
# Chaque appel lance un conteneur jetable, sans reseau, qui voit les disques en
# LECTURE SEULE et n'ecrit que dans le dossier de sortie et le dossier d'apercus.

$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$tools = Join-Path $root 'tools\aseprite'
$compose = Join-Path $tools 'docker-compose.yml'
$image = 'pixelart-aseprite'
$previewDir = Join-Path $root 'assets-src\.apercu'

function Usage {
    Write-Host "Usage : .\ase.ps1 <build|read|lua|version|ui> ..." -ForegroundColor Yellow
    Write-Host "  build <fichier.pxs> [--out <dossier>] [--preview <dossier>]   construit .aseprite / .png / .gif + apercu"
    Write-Host "  read  <image> [-o <fichier.pxs>] [--frame-w N]   image -> texte .pxs a retoucher"
    Write-Host "  lua   <script.lua> [--out <dossier>] [cle=valeur ...]   script Aseprite (sortie : --out, sinon dossier courant)"
    Write-Host "  version"
    Write-Host "  ui [stop] [--no-browser]   interface Aseprite dans le navigateur (port 5800)"
    exit 1
}

if ($args.Count -eq 0) { Usage }

# Interface graphique : service compose a part, conteneur persistant.
if ($args[0] -eq 'ui') {
    $ErrorActionPreference = 'Continue'   # docker compose ecrit son statut sur stderr
    if ($args.Count -gt 1 -and $args[1] -eq 'stop') {
        docker compose -f $compose --profile aseprite-ui stop aseprite-ui
        exit $LASTEXITCODE
    }
    if (-not (docker image ls -q pixelart-aseprite-ui)) {
        Write-Host "Premier lancement : compilation de l'interface (~10 min)..." -ForegroundColor Yellow
    }
    docker compose -f $compose --profile aseprite-ui up -d --build --quiet-build aseprite-ui
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
    $url = 'http://127.0.0.1:5800'
    Write-Host "[ok] Aseprite : $url   (arret : .\ase.ps1 ui stop)" -ForegroundColor Green
    Write-Host "     Fichiers : /workspace = $root" -ForegroundColor DarkGray
    if ($args -notcontains '--no-browser') { Start-Process $url }
    exit 0
}

# `docker image ls` plutot que `inspect` : avec le magasin containerd de Docker
# Desktop, inspect peut repondre "No such image" pour une image presente.
if (-not (docker image ls -q $image)) {
    Write-Host "[!] Image $image absente. La construire (~10-20 min, une seule fois) :" -ForegroundColor Red
    Write-Host "    docker compose -f `"$compose`" build aseprite" -ForegroundColor Yellow
    exit 1
}

# Chemin absolu depuis le dossier courant de PowerShell (pas celui du processus).
function Full([string]$path) {
    return $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($path)
}

$mounts = @{}
function To-Container([string]$path) {
    $full = Full $path
    $drive = $full.Substring(0, 1).ToLower()
    $mounts[$drive] = $true
    return "/host/$drive/" + $full.Substring(3).Replace('\', '/')
}

function Run-Aseprite([string]$script, [hashtable]$params, [string]$outDir, [string]$prevDir = $previewDir) {
    # Scripts montes plutot que copies dans l'image : les modifier ne demande
    # pas de recompiler Aseprite.
    $dockerArgs = @('run', '--rm', '--network', 'none',
                    '--mount', "type=bind,source=$tools\scripts,target=/app,readonly")
    if ($outDir) {
        New-Item -ItemType Directory -Force $outDir | Out-Null
        $dockerArgs += @('--mount', "type=bind,source=$outDir,target=/out")
    }
    New-Item -ItemType Directory -Force $prevDir | Out-Null
    $dockerArgs += @('--mount', "type=bind,source=$prevDir,target=/preview")
    foreach ($d in $mounts.Keys) {
        $dockerArgs += @('--mount', "type=bind,source=$($d.ToUpper()):\,target=/host/$d,readonly")
    }
    $dockerArgs += $image
    foreach ($k in $params.Keys) { $dockerArgs += @('--script-param', "$k=$($params[$k])") }
    $dockerArgs += @('--script', $script)
    & docker @dockerArgs
}

$cmd = $args[0]
$rest = @($args | Select-Object -Skip 1)

switch ($cmd) {
    'version' {
        Run-Aseprite '/app/version.lua' @{} $null; exit $LASTEXITCODE
    }
    'build' {
        if ($rest.Count -lt 1) { Usage }
        $src = (Resolve-Path $rest[0]).Path
        $out = Split-Path $src -Parent
        $prev = $previewDir
        for ($i = 1; $i -lt $rest.Count; $i++) {
            if ($rest[$i] -eq '--out') { $out = Full $rest[++$i] }
            elseif ($rest[$i] -eq '--preview') { $prev = Full $rest[++$i] }
        }
        $p = @{ src = (To-Container $src); out = '/out'; preview = '/preview';
                host_out = $out; host_preview = $prev }
        Run-Aseprite '/app/build.lua' $p $out $prev; exit $LASTEXITCODE
    }
    'read' {
        if ($rest.Count -lt 1) { Usage }
        $src = (Resolve-Path $rest[0]).Path
        $p = @{ src = (To-Container $src) }
        $outDir = $null
        for ($i = 1; $i -lt $rest.Count; $i++) {
            if ($rest[$i] -eq '-o') {
                $target = Full $rest[++$i]
                $outDir = Split-Path $target -Parent
                $p['out'] = '/out/' + (Split-Path $target -Leaf)
                $p['host_out'] = $target
            } elseif ($rest[$i] -eq '--frame-w') {
                $p['frame_w'] = $rest[++$i]
            }
        }
        Run-Aseprite '/app/read.lua' $p $outDir; exit $LASTEXITCODE
    }
    'lua' {
        if ($rest.Count -lt 1) { Usage }
        $script = To-Container (Resolve-Path $rest[0]).Path
        $out = (Get-Location).Path
        $p = @{ preview = '/preview'; host_preview = $previewDir }
        for ($i = 1; $i -lt $rest.Count; $i++) {
            if ($rest[$i] -eq '--out') { $out = Full $rest[++$i]; continue }
            $k, $v = $rest[$i] -split '=', 2
            # Un chemin Windows passe en parametre est traduit en chemin du
            # conteneur : le script peut l'ouvrir tel quel.
            if ($v -match '^[A-Za-z]:[\\/]' -or ($v -match '[\\/]' -and (Test-Path -LiteralPath $v))) {
                $v = To-Container $v
            }
            $p[$k] = $v
        }
        $p['out'] = '/out'
        $p['host_out'] = $out
        Run-Aseprite $script $p $out; exit $LASTEXITCODE
    }
    default { Usage }
}
