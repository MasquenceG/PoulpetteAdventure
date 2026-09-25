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

```bash
.\sprites\poulpette\build.ps1
```

Construit tous les `poulpette_*.pxs` → `output\aseprite\poulpette\` (`.png`
planche horizontale, `.gif`, `.aseprite`) et la planche de revue
`output\preview\poulpette_planche.png`, qui montre toutes les animations sur de
l'herbe.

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

## Intégration au jeu (pas encore faite)

Les PNG vont dans `PoulpetteAdventure/public/assets/` sous les mêmes noms. Dans
`src/game/render/Sprites.ts`, passer les entrées `poulpette_*` de
`S(..., 4, 74, 74, 48, 48)` à `S(..., 4, 48, 48, 48, 48)`, et mettre à jour
`frameWidth` / `frameHeight` (48) et la provenance dans `assets.json`.
