# Sprites du jeu

Les vrais assets pixel art vivent ici. Ils sont servis tels quels par Vite et
précachés par le service worker (le jeu reste jouable hors ligne).

> **Pre-Alpha / Alpha : ce dossier est vide, et c'est voulu.** Le jeu tourne
> uniquement avec des formes géométriques dessinées au canvas. Les assets
> arrivent en Beta (itération 3 de [ROADMAP.md](../../ROADMAP.md)).

## Comment produire un asset

Voir **[pixel-generator.md](../../pixel-generator.md)** — le générateur tourne
en local sur le GPU de l'utilisateur, une session cloud ne peut pas l'exécuter.

## `assets.json` — la provenance, et pourquoi elle est obligatoire

Un sprite sans sa graine ni son prompt n'est **pas reproductible** : impossible
de régénérer une frame assortie six mois plus tard, ou de refaire la même pose
dans une autre direction. Chaque fichier livré doit donc avoir son entrée.

```jsonc
{
  // Palette verrouillée pour l'ensemble du jeu (null tant qu'aucune n'est figée)
  "palette": { "name": "poulpette", "from": "a-20260830-075842-703" },

  "assets": {
    "poulpette_walk_down.png": {
      "asset_ids": ["a-2026...-001", "a-2026...-002", "a-2026...-003", "a-2026...-004"],
      "prompt": "a cute small white octopus with big round eyes, seen from behind, walking",
      "seed": 1234,
      "checkpoint": "sd_xl_base_1.0.safetensors",
      "lora": "pixel-art-xl.safetensors",
      "repixel": "--colors 12 --opaque-cut 0.3",
      "frames": 4,
      "frameWidth": 32,
      "frameHeight": 32
    }
  }
}
```

- **`asset_ids`** : les identifiants rendus par le générateur, dans l'ordre des
  frames. C'est ce qui permet de relancer un `repixel` sans régénérer.
- **`seed`** : la même pour toutes les frames d'une animation, sinon le style
  saute d'une image à l'autre.
- **`frames` / `frameWidth` / `frameHeight`** : lus par le moteur pour découper
  la planche.

## Conventions de nommage

| Type | Motif | Exemple |
| --- | --- | --- |
| Animation | `<sujet>_<action>_<direction>.png` | `poulpette_walk_down.png` |
| Sprite fixe | `<sujet>_<état>.png` | `guili_idle.png` |
| Tuile | `tile_<nom>.png` | `tile_grass.png` |
| Objet | `item_<id>.png` | `item_sucrebulle.png` |

Les identifiants d'objets et de monstres suivent ceux du code
(`src/game/items.ts`, `src/game/entities/Monster.ts`) : `sucrebulle`,
`gloutonet`, `chatouilleux`…
