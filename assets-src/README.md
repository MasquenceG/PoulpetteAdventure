# Sources des assets du jeu

Tous les assets de PoulpetteAdventure sont **dessinés au pixel près avec
Aseprite**, dans Docker, par l'agent `pixel-artist`
(`.claude/agents/pixel-artist.md`). Ce dossier contient leurs **sources**,
versionnées avec le jeu : sprites décrits en texte (`.pxs`), scripts Lua,
palette partagée. Aucune image générée par IA.

Outil : `.\ase.ps1` à la racine du dépôt (Aseprite 1.3.18.6 dans Docker) —
format `.pxs`, bibliothèque Lua et commandes dans
[tools/aseprite/README.md](../tools/aseprite/README.md), techniques et erreurs
déjà commises dans [tools/aseprite/METIER.md](../tools/aseprite/METIER.md).

## Construire et livrer

```powershell
.\assets-src\build.ps1                      # construit tout
.\assets-src\build.ps1 -Filtre poulpette    # une seule famille
.\assets-src\build.ps1 -Livrer              # construit, puis copie dans public/assets/
                                            # les PNG déclarés "Aseprite" dans assets.json
```

- Chaque `.pxs` qui décrit un sprite → `<dossier>\build\` (`.png`, `.gif`,
  `.aseprite`) et un aperçu agrandi dans `assets-src\.apercu\`.
- Chaque script Lua marqué `-- @livrable` (cartes…) est lancé depuis son
  dossier, sortie dans `<dossier>\build\`.
- `build\` et `.apercu\` ne sont pas versionnés. Seuls les PNG vont dans
  `public/assets/` (pas les `.gif` ni les `.aseprite`, qui gonfleraient le
  précache de la PWA).

⚠️ Un script générateur de `.pxs` (ex. `poulpette.lua`, lancé par
`personnages\poulpette\build.ps1 -Rig`) **écrase les retouches** faites à la
main dans ces `.pxs` : il n'a pas le marqueur `@livrable` et ne se relance
qu'exprès.

## Organisation

| Dossier | Contenu |
| --- | --- |
| `palette.pxs` | palette partagée, incluse par chaque sprite |
| `reference/` | photos de la vraie peluche Poulpette |
| `personnages/<sujet>/` | Poulpette, PNJ : `.pxs` par animation, script de construction, planche de revue |
| `monstres/<sujet>/` | Chat, Crabe, Chat sauvage, Mouette… |
| `objets/` | icônes du Sac, ressources des cartes |
| `cartes/<carte>/` | un script Lua par carte (1 pixel = 1 unité monde, grille exacte du jeu) ; `cartes/dump_map.ts` exporte la grille réelle d'une carte |
| `cartes/avant.lua` | avant-plan 2.5D : découpe les parties hautes des objets d'une carte (au-dessus de `yb - 32`) en `map_<carte>_avant.png` + `.json`, avec ses contrôles ; branché sur les scripts de toutes les cartes extérieures (`audun`, `guilis`, `dodo`, `normandie`, `luxembourg`, `dlr`, `soller`, `moselle`, `jardin_moselle` : fichiers nommés d'après l'id de carte du jeu, ex. `map_jardinMoselle_avant`). Revue : `cartes/avant_revue.lua`. Ces deux fichiers se copient à la main dans `public/assets/` (règle : `tools/aseprite/METIER.md`, section 3) |
| `objets/stand_glace/` | `prop_stand_glace` : stand « Gelats Sóller » posé par le moteur sur `map_soller` (non peint dans la carte), dessiné AVANT les PNJ : le milieu au-dessus du comptoir reste vide pour le Glacier |
| `icones/` | icône de l'application (PWA) |
| `ui/` | interface : palette `palette_ui.pxs`, règles de style du HUD (`ui/README.md`), bouton et panneau du Sac (`interface/`), carte du monde (`carte_monde/`) |

## Dans l'interface d'Aseprite

`.\ase.ps1 ui` ouvre Aseprite complet dans le navigateur
(http://127.0.0.1:5800) ; `/workspace` = la racine de ce dépôt. Après une
retouche d'un `.aseprite` de `build\`, le relire en source :
`.\ase.ps1 read <fichier.aseprite> -o <fichier.pxs>`.
