# Assets du jeu

Les vrais assets vivent ici. Ils sont servis tels quels par Vite et précachés
par le service worker (le jeu reste jouable hors ligne). Seuls les `.png`
livrés y vont : les sources (`.pxs`, scripts Lua, `.aseprite`) vivent à part.

## Comment produire un asset

Avec **Aseprite dans Docker**, par l'agent `pixel-artist`
(`.claude/agents/pixel-artist.md`) : dessin au pixel près, à la taille où le
jeu l'affiche. Plus de génération d'images par IA (abandonnée le 25/09/2026) ;
les assets actuels qui en sont issus sont remplacés au fil du plan de
ROADMAP.md (Beta 1).

## `assets.json` — la provenance, et pourquoi elle est obligatoire

Le moteur ne charge **que** les fichiers déclarés ici : un fichier présent mais
non déclaré est ignoré. Et un asset sans sa source ni sa commande de
construction n'est **pas reproductible**. Chaque fichier livré a donc son
entrée. Pour un asset Aseprite :

```json
{
  "assets": {
    "poulpette_idle.png": {
      "outil": "Aseprite 1.3.18.6 (pixel-art/ase.ps1)",
      "source": "assets-src/personnages/poulpette/poulpette_idle.pxs",
      "construire": "ase.ps1 build assets-src/personnages/poulpette/poulpette_idle.pxs --out assets-src/personnages/poulpette/build",
      "frames": 4,
      "frameWidth": 48,
      "frameHeight": 48
    }
  }
}
```

Les entrées des assets issus de l'IA gardent leur ancien format (graine,
prompt, `repixel`) jusqu'à leur remplacement.

- **`frames` / `frameWidth` / `frameHeight`** : ils doivent correspondre à
  l'entrée de `SPRITES` dans `src/game/render/Sprites.ts` et à la taille réelle
  du PNG (cadre de l'image, en pixels). Sinon le moteur garde le placeholder.
- **Taille dessinée** : dans `SPRITES`, les deux derniers nombres (`drawWidth`,
  `drawHeight`) donnent la taille en jeu, en unités monde. Un asset Aseprite
  est dessiné à cette taille (1 pixel = 1 unité, image = taille dessinée). Une
  carte n'est affichée que si sa taille dessinée est exactement celle de sa
  carte.

## Conventions de nommage

| Type | Motif | Exemple |
| --- | --- | --- |
| Carte peinte | `map_<carte>.png` | `map_guilis.png` |
| Animation | `<sujet>_<action>_<direction>.png` | `poulpette_walk_down.png` |
| Sprite fixe | `<sujet>_<état>.png` | `monster_chat.png` |
| Objet | `item_<id>.png` | `item_cassonade.png` |

Les identifiants d'objets et de monstres suivent ceux du code
(`src/game/items.ts`, `src/game/entities/Monster.ts`).
