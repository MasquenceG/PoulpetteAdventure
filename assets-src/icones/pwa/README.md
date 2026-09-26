# Icône de l'application (PWA) : « La vague »

Les trois icônes du manifeste (`vite.config.ts`) : `public/icons/icon-192.png`,
`icon-512.png` et `icon-maskable-512.png`. Dessinées au pixel près avec
Aseprite, sans IA (26 septembre 2026).

## Construire et livrer

```powershell
.\assets-src\icones\pwa\build.ps1           # build\ + planches de revue dans assets-src\.apercu\
.\assets-src\icones\pwa\build.ps1 -Livrer   # puis copie les 3 PNG dans public\icons\
```

Les icônes ne sont pas des sprites du jeu : pas d'entrée dans `Sprites.ts`, et
`assets-src\build.ps1 -Livrer` ne les copie pas (il ne livre que dans
`public\assets\`). Leur provenance est notée sous la clé `icones` de
`public/assets/assets.json`, que le moteur ne lit pas.

## Construction

- **Grille logique 64×64**, agrandie d'un facteur **entier** au plus proche
  voisin : ×3 → 192, ×8 → 512. 64 est la seule grille utile qui divise
  exactement 192 et 512 : chaque pixel logique devient un carré régulier.
- **Poulpette n'est pas redessinée** : c'est la frame 1 de `poulpette_idle`
  validée par l'utilisatrice (`public/assets/poulpette_idle.png`, source
  `assets-src/personnages/poulpette/poulpette_idle.pxs`), posée pixel pour
  pixel en (8, 11). Si Poulpette change, reconstruire l'icône suffit.
- **Fond** repris de l'icône IA choisie (`reference/icon-*_ia.png`) : sable en
  haut (plus clair vers la lumière, en haut à gauche), sable mouillé, ligne
  d'écume ondulée, mer en bandes turquoise de plus en plus sombres vers le
  bas, remous d'écume autour de Poulpette, bulles-cristaux et scintillements.
  Palette locale de 17 teintes relevées sur l'icône IA (dans `icone.lua`),
  plus les 9 teintes de Poulpette de `assets-src/palette.pxs`.
- **Maskable** : même image. Android découpe l'icône selon la forme du
  lanceur ; le disque central de 80 % (rayon 25,6 pixels logiques) est
  garanti visible et Poulpette y tient entière. Bulles et étincelles sont du
  décor : un lanceur peut les rogner.

## Les fichiers

| Fichier | Rôle |
| --- | --- |
| `icone.lua` | **la source** (`@livrable`) : peint le fond et le décor, pose Poulpette, écrit `build\icone.aseprite` (calques `fond` / `decor` / `poulpette`), `icone.png` (64×64) et les 3 PNG agrandis |
| `revue.lua` | planches `icone_avant_apres.png` (IA / nouvelle, 512 et 192), `icone_maskable.png` (cercle du lanceur, zone sûre en rouge), `icone_zoom.png` |
| `build.ps1` | construit, fait les planches, livre avec `-Livrer` |
| `reference/` | les anciennes icônes IA (fiche modèle du fond) |

Retouche dans l'interface d'Aseprite : ouvrir `build\icone.aseprite`, puis
repartir de cette version (ne plus relancer `icone.lua`, qui l'écraserait).
