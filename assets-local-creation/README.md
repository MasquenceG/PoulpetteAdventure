# Générer les assets de PoulpetteAdventure

Guide pour Claude Code, qui produit **tous** les assets du jeu en local, sur la
machine de l'utilisateur (RTX 5080, 16 Go de VRAM), en dialogue direct avec
lui. Il n'y a plus de session cloud ni de liste de courses : c'est l'utilisateur
qui dit quoi produire, et **lui seul juge si c'est beau**.

> **La règle d'or : montrer, puis demander l'avis avant de considérer un asset
> comme fini.** La joueuse visée est la compagne de l'utilisateur (25 ans, fan
> de Stardew Valley et de choses mignonnes). Deux directions artistiques ont été
> jetées après coup ; une Poulpette ratée l'a fait pleurer de peur.

---

## 1. La direction artistique

**Pixel art cozy en vue 3/4 (« 2.5D ») façon Stardew Valley** : couleurs
chaudes et saturées, ombrages riches, contours sombres nets, beaucoup de petits
détails. Le modèle visé est `output/map/brut_11.png` : gros arbres touffus,
maison détaillée, objets de grande taille.

Abandonné, ne pas reproposer :

| Piste | Pourquoi |
| --- | --- |
| Sprites pixel art 32×32 (SDXL + LoRA pixel-art-xl, `pixel.ps1`) | vues de profil et animations impossibles à obtenir, rendu pauvre |
| Papier découpé / feutrine (LoRA Felt Puppet, felted-doll-xl) | Poulpette effrayante (bouche, dents), style jugé « atroce » |

Les personnages sont **encore les placeholders de l'Alpha**. Photos de la
vraie peluche Poulpette : `reference/`. Poulpette et les ennemis devront être
**animés** (marche, attaque).

---

## 2. La pile

Tout tourne dans Docker. **Ne jamais proposer d'installer un runtime sur
Windows** ; `python`, `npm` et `bash` sont bloqués sur l'hôte, c'est voulu.

| Élément | Où |
| --- | --- |
| Pile Docker (compose, Dockerfiles, modèles) | `C:\Users\maxgo\source\claude-code\pixel-art` — son `CLAUDE.md` documente l'installation et toute modification du générateur (**à tenir à jour**) |
| `pixelart-comfyui` | ComfyUI + GPU, joignable en `http://comfyui:8188` depuis l'autre conteneur |
| `pixelart-tools` | Python + numpy, PIL, scipy : exécute nos scripts |
| Sorties | `/data/output` dans les conteneurs = `pixel-art\output` sur l'hôte |
| Nos scripts | ce dossier, copiés dans le conteneur avant chaque lancement |

Démarrer la pile (si `docker ps` ne montre pas les deux conteneurs) :
`& "C:\Users\maxgo\source\claude-code\pixel-art\scripts\start.ps1"`

Lancer un script :

```powershell
docker cp assets-local-creation\gen_map.py pixelart-tools:/app/; docker exec pixelart-tools python /app/gen_map.py <commande>
```

**`C:\Users\maxgo\.wslconfig` doit garder `memory=24GB` et `swap=16GB`.** Sans
ça, ComfyUI est tué en chargeant le modèle (code 137, déguisé en erreur DNS).

### Modèles (ComfyUI)

| Rôle | Fichier |
| --- | --- |
| Modèle d'édition d'image | `qwen-image-edit-2511-Q4_K_M.gguf` (unsloth, 12,3 Go, `UnetLoaderGGUF`) |
| Encodeur de texte | `qwen_2.5_vl_7b_fp8_scaled` (`CLIPLoader` type `qwen_image`) |
| VAE | `qwen_image_vae` |
| Accélérateur | LoRA `Qwen-Image-Edit-2511-Lightning-4steps-V1.0-bf16` : 4 steps, cfg 1 |
| Détourage | BiRefNet via `RemoveBackground` — **renvoie le masque du fond** : `InvertMask` avant `JoinImageWithAlpha` |

La version NVFP4 (18,4 Go) ne tient pas en VRAM : ne pas y revenir.

### Temps mesurés

| Génération | Durée |
| --- | --- |
| Image ~1,7 Mpx, 24 steps, cfg 4 | ~400 s |
| Carte entière 2016×1248 d'un coup, 24 steps | ~480 s |
| Même chose en Lightning | ~60 s d'échantillonnage + ~130 s de rechargement |

Le modèle et l'encodeur de texte ne tiennent pas ensemble en VRAM : **chaque
prompt différent recharge les deux**. Le GPU plafonne vers 225 W sur 360 W : la
déquantification GGUF est limitée par la mémoire, c'est normal.

### Travaux longs

Lancer en arrière-plan et prévenir l'utilisateur de l'heure de fin. **Arrêter
la tâche côté hôte ne tue pas le processus dans le conteneur** : utiliser
`stop_gen.py`, qui tue `gen_map.py` et vide la file ComfyUI.

```powershell
docker cp assets-local-creation\stop_gen.py pixelart-tools:/app/; docker exec pixelart-tools python /app/stop_gen.py
```

---

## 3. Les cartes peintes (`gen_map.py`)

Une île n'est plus dessinée tuile par tuile mais par **une image de fond
unique**. **La grille de tuiles reste la vérité des collisions**, et la carte est
générée *à partir d'elle*, jamais l'inverse.

1. `dump_map.ts` exporte la grille réelle (`guilis.json`) :
   `docker run --rm -v "${PWD}:/app" -w /app node:20-slim npx -y tsx assets-local-creation/dump_map.ts > assets-local-creation/guilis.json`,
   puis la copier dans `pixel-art\output\map\`.
2. `plan` dessine une **maquette 2.5D** colorée : sol lissé (masques flous par
   type de sol, sinon la côte sort en escalier), toit et houppiers qui débordent
   au-dessus de leur case, rochers arrondis. `plan_hd.png` à 64 px/case, bordé
   d'une case de mer.
3. Qwen redessine la maquette (image 1) dans le style de la référence
   (`style_crop.png`, image 2). La maquette est **floutée** : nette, le modèle
   recopie les aplats ; floue, elle ne dit plus que *où* sont les choses.
4. `controle <fichier>` superpose la grille (troncs, maison et rochers en rouge,
   porte en jaune, bord de l'eau profonde en rose) et mesure l'accord case par
   case. **Toujours ouvrir l'image de contrôle** : le score ne voit pas un arbre
   inventé sur l'herbe.
5. `pixel <fichier> <facteur> <couleurs>` : réduction par blocs puis palette
   octree + k-means. **Pas de median cut** : il rend le toit rouge brun.

Commandes de génération :

| Commande | Ce qu'elle fait |
| --- | --- |
| `unique <graine> 48 0.9` | **la recette qui marche** : toute la carte d'un coup à 48 px/case, denoise 0,9 (~460 s). Style riche, aucune couture, objets à leur place (94 %) |
| `retouche <tag> <herbe\|sable\|rivage> x0,y0,x1,y1 …` | efface un objet inventé : ne repeint que les cases désignées (bornes droite/bas exclues), sous masque de bruit |
| `retouche <tag> bateau x0,y0,x1,y1` | **ajoute** un objet de la grille oublié par le modèle (sans pré-remplissage, denoise 0,85) |

**Une carte par variable d'environnement** : `CARTE=dodo` ou `CARTE=maison`
(`docker exec -e CARTE=dodo …`). Les sorties vont dans `map/<carte>/`, la grille
dans `map/<carte>/<carte>.json` (`dump_map.ts <carte>`). `VARIANTE=_x` suffixe
les noms pour ne pas écraser un essai.

| Carte | Recette livrée |
| --- | --- |
| Guilis | `unique 11 48 0.9` |
| Dodo | `VARIANTE=_t unique 7 48 0.9`, puis `retouche U48_7_d90_t bateau 3,22,7,26` |
| Maison (niveau 1) | `unique 7 96 0.9` — 96 px/case, la pièce est petite. `DECOR=1` ajoute fenêtre et plantes (variantes `_m`) |
| `regions <graine> <lightning 0\|1>` puis `assemble <nom> [Qa Qb Qc Qd]` | 4 régions à 64 px/case recousues. Abandonné au profit de `unique` |
| `gen <denoise> <lightning> <graines…>` | ancienne génération à 32 px/case (première carte livrée) |

Leçons apprises, chacune payée par un essai raté :

- **Denoise 0,9 plutôt que 1,0.** Le latent de départ est la maquette : en
  gardant 10 % de son signal, la disposition est tenue (plus d'arbre inventé,
  porte et ponton dans leur case) sans aplatir le style. À 1,0 (graine 11), le
  modèle inventait un arbre et des rochers, et décalait la porte (87 % → 94 %).
- **Pour effacer un objet inventé, ne jamais aplatir la zone** : devant un
  rectangle uni, le modèle y dessine un bâtiment. `retouche` recopie le
  morceau de sol voisin le plus uniforme puis raccorde à denoise 0,55.
- **Un aplat de maquette reste un aplat** (à denoise 0,9) : hors Guilis, la
  maquette sème des indices de matière (rides et nénuphars dans le lagon,
  touffes sur la mousse), et `ELEMENTS_CARTE` décrit ces zones par carte.
- **Ne pas donner `brut_11` comme référence de style** (`STYLE=brut11`) : le
  modèle recopie ses dalles grises en gros rochers et invente des blocs.
- **L'échelle compte plus que le prompt.** À 32 px/case, le modèle zoome et
  invente un village. Vers 48–64 px/case, il peint à la bonne échelle.
- **Tout décor peint qui bloque doit exister dans la grille** (d'où la tuile
  `Tree`, dont seul le tronc est solide). Sinon Poulpette traverse un arbre.
- **Le prompt ne décrit que ce qui est présent**, et le négatif nomme ce qui
  est absent : annoncer un ponton fait apparaître un ponton. Malgré ça, le
  modèle invente parfois un arbre ou un rocher : essayer plusieurs graines.
- **Les régions se contredisent** sur la côte (jusqu'à ½ case) et sur la teinte.
  Le recalage des teintes et les coutures qui contournent les objets aident
  sans suffire : préférer `unique`.
- **Lightning** est parfait pour tester une disposition en 25 s, mais aplatit
  le style et dérive en haute définition. Rendu final : 24 steps, cfg 4.

---

## 4. Les personnages (`gen_perso.py`)

1. `concept <photo> <graines…>` redessine une photo (image 1) en personnage
   pixel art dans le style de la référence (image 2), puis BiRefNet le détoure.
   ~190 s par image 1024×1024. **Faire choisir le concept par l'utilisateur.**
2. `vue <concept.png> <graines…>` en tire les vues de dos et de profil (vers la
   droite ; le moteur fait le miroir). Essayer 2 graines : une sur deux rend
   parfois une vue de face au lieu du profil.
3. `planche <face> <dos> <profil> [taille]` fabrique les 8 planches du jeu
   (marche bas/haut/côté, repos, attaque bas/haut/côté, propulsion) par
   **rebonds** : chaque
   frame est la vue déformée (écrasée, étirée, soulevée, inclinée) en grand puis
   réduite, alpha franc, palette commune de 24 couleurs. Demander au modèle
   quatre poses de tentacules donnerait un personnage qui change d'une frame à
   l'autre ; les rebonds restent fidèles et mignons.

**Personnages sans photo** (PNJ, monstres) : `concept_texte <marmotte|chouette|chat|crabe>
<graines…>` les dessine d'après leur description (`PERSOS`), avec la carte seule
comme référence de style. **Ne pas donner le concept de Poulpette en image** :
le modèle recopie ses tentacules (première marmotte : un poulpe coiffé d'une
toque). ~130 s par image. `planche_unique <perso> <concept.png>` fabrique la
planche du jeu (4 frames, cadre et taille dans `PLANCHES_UNIQUES` : le
personnage doit tenir au-dessus de sa ligne du bas, d'où des cadres de 64 à
80 px pour les PNJ).

**Objets** (icônes du Sac `item_*`, ressources des cartes `node_*`) :
`concept_objet <nom> <graines…>` (descriptions dans `OBJETS`, même rendu que
les personnages), puis `icone_nette <nom> <concept.png>` : une seule frame,
grille native, cadre carré. L'utilisateur a choisi la variante 1 de chaque
objet (24/09/2026). Le détourage ne voit pas les trous (le beignet gardait le
fond gris au milieu) : `icone_nette` rend transparentes les zones d'au moins
12 pixels de la couleur exacte du fond, pas les grains isolés de sucre glace.

Cadres de 48 px, personnage de 40 px posé ligne 38 : le moteur centre la frame
sur le cercle de collision (rayon 14), les tentacules tombent au bas du cercle.

Poulpette (24/09/2026) : concept 1 choisi (« on dirait vraiment elle »), dos
graine 1, profil graine 2. Les concepts 2 et 4 restent dans `output/perso/`.

### Netteté : ne jamais réduire un dessin sous sa résolution

Le 24/09/2026, tout paraissait flou sur téléphone. Trois causes, trois règles :

1. **Le canvas** était plafonné à 2× la résolution CSS ; sur un téléphone à
   2,6-3×, le navigateur l'étirait avec lissage. Réglé dans `Game.resize`
   (jusqu'à 3×) et par `image-rendering: pixelated` sur le canvas.
2. **Les personnages** étaient réduits de leur résolution native (~62 px pour
   Poulpette) à 40 px : chaque vrai pixel se mélangeait à ses voisins.
   `planche_nette` (et `planche_unique`) retrouve la grille du dessin
   (`grille.py` : période et décalage des bords), prend une couleur par vrai
   pixel, déforme au plus proche voisin, et livre à la résolution native ;
   `Sprites.ts` sépare taille de l'image et taille dessinée (`dw`, `dh`).
3. **Les cartes** étaient livrées à 32 px/case : `carte_nette` les livre à la
   résolution du dessin (48 px/case pour une île, 64 pour la maison).
   L'extraction de grille ne marche pas sur une carte : ses « pixels » (~5 px)
   ont des bords doux et une grille qui dérive, le toit sort brouillé.

## 5. Livrer dans le jeu

1. Le PNG dans `public/assets/` (ex. `map_guilis.png`).
2. **Sa provenance dans `public/assets/assets.json`** : graine, modèle, LoRA,
   réglages, commande `gen_map.py` utilisée. Sans elle, l'asset n'est pas
   reproductible.
3. **Sa taille exacte dans `SPRITES` (`src/game/render/Sprites.ts`)** : une
   image aux mauvaises dimensions est ignorée et le placeholder reste. Une carte
   peinte est étirée sur toute la carte (`MAP_BACKGROUNDS` dans `Game.ts`) :
   40×24 cases = 1280×768 unités monde.
4. `npm run build` dans un conteneur :
   `docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npm run build"`
5. **Test de fumée sous Chromium** avec `smoke_carte.mjs` : captures, assets
   réellement chargés, erreurs console, et collision contre l'arbre (24, 5)
   (Poulpette doit s'arrêter vers y ≈ 205) :
   `docker run --rm -v "${PWD}:/app" -v "${PWD}\assets-local-creation\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node assets-local-creation/smoke_carte.mjs"`
   (le dossier `shots/` est ignoré par git).
6. Montrer les captures à l'utilisateur, **demander son avis**, puis committer
   et pousser sur la branche de session.

Le moteur garde toujours son repli : sans fichier déclaré, le rendu Alpha
revient tout seul.

---

## 6. Les autres scripts de ce dossier

`make_tiles.py`, `make_pieces.py`, `make_pieces_edit.py`, `make_faces.py` et
`rotate_test.py` datent de la phase feutrine (tuiles tissées, pantins découpés,
rotation par instruction). Style abandonné, mais leurs graphes ComfyUI (Qwen
Edit, détourage BiRefNet) restent de bons exemples pour les personnages.
