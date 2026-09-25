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

## 2e passe (25/09/2026) : articulation des tentacules, tête et yeux, attaque

Retour utilisateur sur la 1re passe (voir capture en jeu) : Poulpette trop
ronde/compacte par rapport à la peluche et à l'ancienne version IA, yeux trop
petits, attaque pas assez dynamique, et un problème d'articulation des
tentacules (départ raide, mal raccordé au dôme, spirales trop mécaniques et
trop semblables entre elles).

Diagnostic (en comparant `poulpette_planche.png` d'alors à la fiche modèle
`poulpette_concept_1_apercu.png`) : les racines des tentacules étaient
posées presque collées au bord de la tête, avec une tige très courte avant
la spirale — l'enroulement démarrait donc quasi immédiatement contre la
tête, d'où l'aspect raide. Le côté droit était un pur miroir géométrique du
côté gauche (`mirror()`), donc une symétrie parfaite qui ne se voit jamais
sur un organisme réel. La tête (`rx` 11.5) était petite par rapport aux
tentacules, contrairement à la fiche modèle où le dôme domine largement.

Correctifs dans `poulpette.lua` :

- **Tête** : `rx` 11.5→13.5, `ryTop` 12→14, `ryBot` 9.5→11.
- **Yeux** : masque 4×4 → 5×5, plus rapprochés, reflet plus large (`EYE`,
  `EYE_SIDE` et leurs variantes fermées).
- **Racines des tentacules** (`FRONT_LEFT`, `SIDE`) reculées plus bas et plus
  loin sous le dôme, `len` (tige avant spirale) allongé pour une courbe
  ample avant l'enroulement, `w0` élargi pour un raccord charnu au corps.
- **Fin du miroir strict** : `RIGHT_JITTER` ajoute une petite variation de
  longueur et d'angle par membre sur le côté droit, pour casser la symétrie
  mécanique qui faisait paraître les tentacules « en plastique ».
- **Attaque plus dynamique** : amplitudes de `spread`/`curl`/`sx`/`sy`/`hy`
  (et `lean`/`reach` de profil) très augmentées dans les 4 frames clés des
  3 variantes d'attaque (face/dos/profil), pour une anticipation et un
  impact plus lisibles.

Avant/après à la taille du jeu, contre la 1re passe livrée :
`poulpette_avant_apres_v2.png` (générée avec `compare.lua`,
`olddir=public/assets`).

## 3e passe (25/09/2026) : yeux, tentacules avant, raccord tête-tentacule

Retour utilisateur sur la 2e passe (capture walk_side à l'appui) : les yeux
« ont l'air démoniaques » (grands disques `E` presque pleins, juste un reflet
`W`), les deux tentacules avant « ENCORE trop envahissantes » malgré la
réduction précédente, et surtout un **bug de raccord** sur `walk_side` : les
tentacules flottent, un vide visible entre la tête et le tentacule.

Diagnostic du raccord (script de calcul, pas à l'œil) : le disque de départ
d'un tentacule (`px.tube`, centre `(x,y)`, rayon `w0/2`) est comparé au bord
réel de l'ellipse de tête (`px.sphere`, `rx`/`ryTop`/`ryBot`) le long du
rayon qui passe par ce centre. Sur `SIDE`, les 4 racines avaient un vide de
0,6 à 2,5 px ; sur `FRONT_LEFT`, 0,5 à 0,8 px (moins visible de face, mais
réel).

Correctifs dans `poulpette.lua` :

- **Yeux** : nouvelle couleur `Y` (blanc d'œil crème, `assets-src/palette.pxs`),
  masque restructuré — grand fond `Y`, pupille `E` nettement plus petite et
  centrée, reflet `W` dedans. Construction classique « cute » (contour,
  blanc, petite pupille) au lieu d'un disque noir plein.
- **`FRONT_LEFT` (« cote »/« avant »)** : `len` et `w0` réduits une nouvelle
  fois, `curl` renforcé (la spirale s'enroule plus tôt, le tentacule se
  replie au lieu de s'étaler devant le visage).
- **Racines de `FRONT_LEFT` et `SIDE`** avancées vers le centre de la tête
  (delta calculé par script, marge ~1,5 px de recouvrement avec le bord de
  l'ellipse), pour que chaque tentacule parte bien *du* dôme sur toutes les
  vues.

Vérifié au zoom ×8 (face/dos) et ×10 (profil) sur les 4 frames de chaque
animation concernée, en particulier `walk_side` et `attack_side` où le raccord
avait cassé.
