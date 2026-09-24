# Assets du jeu

Les vrais assets vivent ici. Ils sont servis tels quels par Vite et précachés
par le service worker (le jeu reste jouable hors ligne).

## Comment produire un asset

Voir **[assets-local-creation/README.md](../../assets-local-creation/README.md)** :
génération locale sur la RTX 5080, dans Docker.

## `assets.json` — la provenance, et pourquoi elle est obligatoire

Le moteur ne charge **que** les fichiers déclarés ici : un fichier présent mais
non déclaré est ignoré. Et un asset sans sa graine ni ses réglages n'est **pas
reproductible** : impossible de refaire une variante assortie six mois plus
tard. Chaque fichier livré a donc son entrée.

```jsonc
{
  "assets": {
    "map_guilis.png": {
      "asset_ids": ["map/brut_d100L_101.png"],      // sortie brute dans pixel-art/output
      "prompt": "Qwen-Image-Edit : image1 = maquette, image2 = référence de style…",
      "seed": 101,
      "checkpoint": "qwen-image-edit-2511-Q4_K_M.gguf",
      "lora": "Lightning 4 steps (cfg 1.0, denoise 1.0)",
      "repixel": "réduction BOX x2 puis 96 couleurs octree + k-means — gen_map.py pixel",
      "frames": 1,
      "frameWidth": 640,
      "frameHeight": 384
    }
  }
}
```

- **`frames` / `frameWidth` / `frameHeight`** : ils doivent correspondre à
  l'entrée de `SPRITES` dans `src/game/render/Sprites.ts` et à la taille réelle
  du PNG (cadre de l'image, en pixels). Sinon le moteur garde le placeholder.
- **Taille dessinée** : dans `SPRITES`, les deux derniers nombres (`drawWidth`,
  `drawHeight`) donnent la taille en jeu, en unités monde. Un personnage ou une
  carte est livré à la résolution de son dessin, plus fine que sa taille en
  jeu (ex. Poulpette : cadre de 74 px dessiné sur 48 unités ; carte des
  Guilis : 1920×1152 dessinée sur 1280×768) : c'est ce qui le garde net. Une
  carte n'est affichée que si sa taille dessinée est exactement celle de sa
  carte.
- **`seed`** : la même pour toutes les frames d'une animation, sinon le style
  saute d'une image à l'autre.

## Conventions de nommage

| Type | Motif | Exemple |
| --- | --- | --- |
| Carte peinte | `map_<carte>.png` | `map_guilis.png` |
| Animation | `<sujet>_<action>_<direction>.png` | `poulpette_walk_down.png` |
| Sprite fixe | `<sujet>_<état>.png` | `monster_chat.png` |
| Objet | `item_<id>.png` | `item_cassonade.png` |

Les identifiants d'objets et de monstres suivent ceux du code
(`src/game/items.ts`, `src/game/entities/Monster.ts`).
