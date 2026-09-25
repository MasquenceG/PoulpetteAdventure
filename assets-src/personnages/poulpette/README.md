# Poulpette en vrai pixel art

Les 8 animations du jeu PoulpetteAdventure, dessinées en pixel art natif avec
Aseprite (conteneur `ase.ps1`), sans génération par IA.

| Animation | Vue | Frames |
| --- | --- | --- |
| `poulpette_idle` | face | 4 × 250 ms (respiration, clignement) |
| `poulpette_walk_down` / `_up` / `_side` | face / dos / profil droit | 4 × 125 ms (ondulation) |
| `poulpette_attack` / `_up` / `_side` | face / dos / profil droit | 4 × 90 ms |
| `poulpette_dash` | face | 4 × 80 ms (ramassée en boule) |

- **Cadre natif 48×48**, prévu pour être dessiné sur 48 unités monde : 1 pixel
  = 1 unité, comme les tuiles de 32. Les planches générées actuelles font
  74 px pour 48 unités, donc des pixels irréguliers ; celles-ci restent nettes.
- **Bas des tentacules sur la ligne 38** : le bas du cercle de collision du
  jeu (centre 24, rayon 14).
- **9 couleurs**, contours 1 px, aucun anti-aliasing. Palette relevée sur la
  Poulpette actuelle du jeu : crème pâle, ombres beiges, dessous des
  tentacules mauve.
- **4 calques** dans chaque `.aseprite` : `fond` (tentacules arrière),
  `avant` (tentacules avant), `tete`, `visage`. Changer une expression, c'est
  retoucher le seul calque `visage`.
- **Anatomie** : une pieuvre n'a pas de jambes. Tête ronde, tentacules effilés
  qui s'enroulent en spirale, deux vers le haut près de la tête et les autres
  vers le sol, le dessous mauve visible dans les boucles.

## Construire

```powershell
.\assets-src\personnages\poulpette\build.ps1
```

Construit tous les `poulpette_*.pxs` → `build\` (`.png` planche horizontale,
`.gif`, `.aseprite`) et la planche de revue
`assets-src\.apercu\poulpette_planche.png`, qui montre toutes les animations
sur de l'herbe. Livrer au jeu : `.\assets-src\build.ps1 -Filtre poulpette -Livrer`.

Avant / après à la taille du jeu, contre d'anciennes planches :

```powershell
.\ase.ps1 lua assets-src\personnages\poulpette\compare.lua olddir=<dossier des anciens PNG> newdir=assets-src\personnages\poulpette\build k=3
```

## Les fichiers

| Fichier | Rôle |
| --- | --- |
| `poulpette_*.pxs` | **la source**, pixel par pixel (format : `aseprite/README.md`) |
| `poulpette.lua` | pose les formes de base de chaque frame : tête, tentacules tracés en spirale, contours, ombrage |
| `build.ps1` | construit tout ; `-Rig` régénère d'abord les `.pxs` depuis `poulpette.lua` |
| `planche.lua` | planche de revue de toutes les animations |
| `compare.lua` | avant / après à la taille du jeu, contre une planche actuelle |

⚠️ **`build.ps1 -Rig` écrase les `.pxs`**, donc toute retouche faite à la main
dedans. Une fois qu'on retouche au pixel près (dans un `.pxs`, ou dans
l'interface Aseprite puis `ase.ps1 read`), on ne relance plus `-Rig`.

## Réglages dans `poulpette.lua`

- `FRONT_LEFT` / `SIDE` : disposition des tentacules (racine, direction,
  longueur de tige, sens et rayon de la spirale, largeur).
- `ANIMS` : chaque frame est une variation de ces réglages (décalage de la
  tête, écrasement, écartement et enroulement des tentacules, clignement).
- Constats de mise au point : des tentacules longs et droits, ou deux
  tentacules avant parallèles, se lisent comme des **jambes**. D'où les
  tiges courtes qui s'écartent en diagonale, les spirales tournées vers
  l'intérieur et le petit tentacule central à l'arrière.

## Intégration au jeu (faite le 25/09/2026)

Les PNG sont dans `public/assets/` sous les mêmes noms, déclarés
`S(..., 4, 48, 48, 48, 48)` dans `src/game/render/Sprites.ts`, provenance
Aseprite dans `public/assets/assets.json`.

Réglages du 25/09/2026 (dans `poulpette.lua`, puis `-Rig`, les `.pxs`
n'ayant pas encore de retouche à la main) : tête plus haute (`ryTop` 12) et
plus claire (seuils de rampe), centre de la tête descendu d'un cran pour que
rien ne touche la ligne 0, cœur des spirales en `d`, profil redessiné
(4 tentacules, visage remonté sur la partie claire), palette incluse depuis
`assets-src/palette.pxs`.
