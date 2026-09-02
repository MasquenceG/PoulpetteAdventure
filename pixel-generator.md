# 🖌️ Utiliser le générateur de pixel art local

> **À qui s'adresse ce document.** À toute session Claude Code tournant **sur la
> machine de l'utilisateur** et chargée de produire des assets pour
> PoulpetteAdventure. Une session cloud (celles qui ont construit les itérations
> Alpha) n'a accès ni au GPU ni au disque local : elle ne peut pas exécuter ces
> commandes.
>
> Ce guide décrit **l'usage** du générateur. Son **installation** est décrite
> dans [assets-pipeline.md](assets-pipeline.md).

Un générateur de sprites **32×32**, style jeu de ferme 16-bit type Stardew
Valley, tourne en local sur la RTX 5080 de cette machine. Il est piloté par un
seul script PowerShell. Tout s'exécute dans Docker : **ne propose jamais
d'installer Python, Node ou un runtime sur Windows.**

---

## 1. L'appel

```powershell
& "C:\Users\maxgo\source\claude-code\pixel-art\pixel.ps1" <commande> [options]
```

Appelable depuis n'importe quel dossier — il ne change pas ton répertoire
courant. Tu peux le mettre dans une variable pour alléger :

```powershell
$pixel = "C:\Users\maxgo\source\claude-code\pixel-art\pixel.ps1"
& $pixel health
```

**Commence toujours par `health`.** S'il répond que le générateur n'est pas
démarré, demande à l'utilisateur de lancer :

```powershell
& "C:\Users\maxgo\source\claude-code\pixel-art\scripts\start.ps1"
```

Compter une minute (bien plus au tout premier lancement). N'enchaîne pas
d'autres commandes tant que `health` échoue : elles échoueront toutes.

---

## 2. Ta liste de courses

**`assets-manifest.json`, à la racine du dépôt, dit quoi produire.** C'est le
contrat entre la session locale (qui génère) et la session cloud (qui intègre).
Tu n'as pas à inventer les sujets ni les tailles : tout y est.

Il est découpé en **lots ordonnés** (`batches`). Chaque entrée donne le nom de
fichier attendu, les dimensions, le nombre de frames, le nombre de couleurs
maximum, un **prompt déjà écrit**, et ce que le sprite remplace dans le code.
Les animations ont un `framePrompts` : une pose par frame, à générer **avec la
même graine**.

```powershell
# Ce qu'il reste à faire, et l'état de ce qui est déjà livré
npm run assets:check

# Se concentrer sur un lot
npm run assets:check -- --batch poulpette-marche
```

**Traite un lot à la fois, dans l'ordre.** Le premier lot (Poulpette) sert de
référence de palette pour tous les autres : ne passe à la suite qu'une fois
qu'il est validé en jeu.

## 3. Le cycle de travail

### Générer

```powershell
& $pixel generate "a cute small white octopus, standing, facing the viewer"
```

**~20 secondes de GPU.** La sortie donne trois choses :

```
  asset_id : a-20260830-075842-703
  sprite   : C:\...\pixel-art\output\assets\a-20260830-075842-703.png
  apercu   : C:\...\pixel-art\output\preview\a-20260830-075842-703.png
```

### Regarder — non négociable

**Ouvre le fichier `apercu` avec l'outil Read.** Tu ne peux pas juger un sprite
sans le voir, et tu ne dois jamais affirmer qu'un résultat convient sans
l'avoir ouvert.

Deux choses pour le lire correctement :

- Il est agrandi **au plus proche voisin** : ce que tu vois est exactement ce
  que contient le fichier, sans lissage ajouté.
- Le **damier gris n'est pas dans le sprite**, c'est la transparence. Sans lui,
  un sujet blanc sur fond transparent s'afficherait blanc sur blanc et tu ne
  saurais pas si le détourage a réussi ou si le sprite est vide.

Le fichier `sprite` est le vrai PNG 32×32 à livrer. Inutile de l'ouvrir, il est
illisible à cette taille.

### Corriger — la distinction qui compte

Un sprite raté l'est pour l'une de deux raisons, et le remède diffère :

| Ce qui ne va pas | Quoi faire |
| --- | --- |
| **Le dessin** : mauvaise pose, mauvais sujet, silhouette ratée | `generate` avec un prompt revu — il faut refaire tourner le GPU |
| **Le rendu pixel** : reste de fond, trop/pas assez de couleurs, détails effacés | **`repixel`** — instantané, sans GPU |

```powershell
& $pixel repixel a-20260830-075842-703 --colors 12 --opaque-cut 0.3
```

`repixel` reprend l'image 1024×1024 d'origine et refait seulement la
pixellisation. **Réflexe : quand un sprite est presque bon, essaie deux ou
trois `repixel` avant de relancer une génération.** Chaque `generate`
monopolise le GPU 20 secondes ; `repixel` est gratuit. Chaque appel crée un
nouvel asset, l'original est conservé.

### Rapatrier dans le dépôt

Les sprites du jeu vivent dans **`public/assets/`** (servis tels quels par Vite
et précachés par le service worker de la PWA) :

```powershell
Copy-Item "C:\Users\maxgo\source\claude-code\pixel-art\output\assets\a-20260830-075842-703.png" "public\assets\poulpette_idle.png"
```

**Note toujours la graine et le prompt** dans `public/assets/assets.json` (voir
[son README](public/assets/README.md)). Sans eux, le sprite n'est pas
reproductible et personne ne pourra générer une frame assortie dans six mois.

---

## 4. Écrire un bon prompt

Le prompt part **en anglais**. **N'écris que le sujet** : le style pixel art, la
vue de dessus, la demande de fond uni et le négatif sont ajoutés
automatiquement. Les répéter dilue le prompt et dégrade le résultat.

✅ `"a cute small white octopus with big round eyes, standing, facing the viewer"`
❌ `"pixel art 32x32 top down cute white octopus, transparent background, 16-bit"`

**Ne nomme jamais la couleur du fond.** C'est mesuré, pas théorique : le modèle
n'obéit qu'à peu près (un « magenta » demandé ressort en violet approximatif),
et surtout la couleur déteint sur le sujet — un poulpe blanc demandé sur fond
magenta revient rose. Le détourage déduit la couleur des coins de l'image
produite, il fonctionne donc quel que soit le fond choisi par le modèle.

Autres principes :

- **Un seul sujet, centré.** Le pipeline recadre sur le sujet ; deux sujets
  donnent un sprite illisible.
- **Décris la pose et l'orientation** : `facing the viewer` / `seen from
  behind` / `side view walking, left leg forward`. C'est ce qui fait les quatre
  directions.
- **Reste concret** : « petit corps rond, gros yeux » marche mieux
  qu'« adorable et charmant ».
- **Fixe la graine** (`--seed 1234`) dès qu'un style te plaît. C'est le
  principal levier de cohérence entre assets. La graine utilisée est toujours
  affichée en fin de génération.

### Cas particuliers

**Tuile de terrain** (herbe, sable, eau) — pas de sujet à détourer :

```powershell
& $pixel generate "lush green grass with small flowers" --background none --no-trim
```

Sans ces deux options, le pipeline essaierait de découper un « personnage »
dans la texture.

**Frames de marche** — génère chaque frame séparément **avec la même graine**,
en ne changeant que la pose dans le prompt, puis assemble :

```powershell
& $pixel sheet <id1> <id2> <id3> <id4> --name poulpette_walk_down
```

Les frames de tailles différentes sont refusées plutôt que silencieusement
décalées.

---

## 5. La palette partagée

Ce qui fait qu'un jeu « tient ensemble » visuellement, ce n'est pas la qualité
d'un sprite isolé : c'est que **tous les assets partagent les mêmes couleurs**.

1. Génère librement jusqu'à obtenir **un** asset qui fait référence (en général
   le personnage principal).
2. Fige sa palette :
   ```powershell
   & $pixel palette --from a-20260830-075842-703 --name poulpette
   ```
3. Tous les sprites suivants seront projetés sur ces couleurs exactes.

`& $pixel palette` seul affiche l'état courant ; `--unlock` rend la liberté.

⚠️ **Vérifie l'état de la palette avant une série d'assets.** Si elle est
verrouillée sur une palette qui ne convient pas au sujet (une palette de poulpe
blanc appliquée à un tileset d'herbe), les résultats seront ternes sans que la
cause soit évidente.

---

## 6. Réglages fins de `repixel`

| Symptôme | Réglage |
| --- | --- |
| Il reste des blocs de fond autour du sujet | `--bg-tol 110` à `140` |
| Une ombre portée au sol a été gardée | `--bg-tol 110`, ou reformuler le prompt |
| Des morceaux du sujet ont disparu | `--bg-tol 60` à `75` |
| Liseré coloré sur le contour | `--defringe 4`, puis `8` si besoin |
| Détails fins effacés (antennes, doigts) | `--opaque-cut 0.25` |
| Bords hachés, pixels isolés parasites | `--opaque-cut 0.6` |
| Rendu terne, délavé | `--colors 24 --merge 8` |
| Pas assez « 16-bit », trop de nuances | `--merge 30` |
| Le sujet est minuscule dans la case | vérifier qu'on n'a pas mis `--no-trim` |

⚠️ **`--defringe` vaut 0 par défaut, et c'est délibéré.** Il ronge le contour du
sujet pour supprimer la couleur de fond qui a débordé dessus. C'est tentant,
mais mesuré : ça ampute les parties fines — tentacules, pattes, antennes — qui
ne font que quelques pixels de large à cette échelle. La réduction vote déjà à
la majorité dans chaque bloc, donc un liseré de quelques pixels ne l'emporte
presque jamais. Ne le monte que si tu **vois** un halo dans l'aperçu.

Même logique pour `--bg-tol` : au-delà de ~130, la détection de fond fuit à
l'intérieur du sujet par ses bords les moins contrastés, et le sprite se vide.

---

## 7. Modèles

```powershell
& $pixel models
```

**N'utilise jamais un modèle marqué `INUTILISABLE`.** La génération réussirait
quand même, en l'ignorant purement et simplement, et tu chercherais pendant dix
appels pourquoi le style ne prend pas. Signale le problème à l'utilisateur : tu
ne peux pas réinstaller un modèle à sa place.

Deux paramètres, à ne pas cumuler à la légère :

- `--checkpoint` (défaut `sd_xl_base_1.0.safetensors`)
- `--lora` (défaut `pixel-art-xl.safetensors`, `none` pour s'en passer)

Mesuré à graine fixe sur un même sujet : **les valeurs par défaut donnent la
silhouette la plus nette.** Un checkpoint déjà spécialisé pixel art (type
*Sprite Shaper*) rend plus plat seul, et franchement bruité si on lui ajoute en
plus le LoRA — les deux styles se superposent au lieu de s'additionner. Avec un
checkpoint spécialisé, commence donc par `--lora none`.

Garde les valeurs par défaut sauf raison précise. Si tu changes de modèle,
compare **à graine identique**, sinon tu compares du hasard.

---

## 8. Ce que le moteur de jeu attend

- **Tuiles : 32×32** (constante `TILE` dans `src/game/constants.ts`).
- **Personnages** : tenant dans ~32×32.
- **Animations** : planches horizontales, frames de taille fixe, **4 à 6
  frames** (marche 4 directions, attaque, manger, repos).
- **PNG avec transparence, sans anti-aliasing** — garanti par le pipeline.
- **Poids** : le jeu est une PWA hors ligne. Regrouper en atlas plutôt que
  multiplier les fichiers.
- **Destination** : `public/assets/`, provenance dans `public/assets/assets.json`.

Ordre de remplacement conseillé, **un lot à la fois** : personnage principal
(marche 4 directions) → tileset → monstres et PNJ → décor → interface.

Les couleurs des placeholders actuels (`TILE_COLORS` dans
`src/game/constants.ts`) sont un bon point de départ pour la palette : elles
ont été choisies pour être lisibles sur petit écran.

---

## 9. Ce qu'il ne faut pas faire

- **N'enchaîne pas dix générations sans regarder.** Chacune monopolise le GPU
  de l'utilisateur ~20 s. Génère, ouvre l'aperçu, ajuste.
- **Ne juge pas un sprite sur le seul aperçu agrandi.** Le seul test qui compte
  est le rendu à taille réelle, dans le jeu.
- **Ne remplace pas tous les placeholders d'un coup.** Un lot, on regarde en
  jeu, on ajuste, on continue.
- **Ne copie pas les images de `output\raw\`** dans le dépôt : ce sont les
  sources 1024×1024, plusieurs mégaoctets pièce. Seul `output\assets\` contient
  les vrais sprites.

---

## 10. Si quelque chose cloche

| Commande | Ce qu'elle vérifie |
| --- | --- |
| `& $pixel health` | GPU vu, ComfyUI répond, état de la palette |
| `& $pixel models` | modèles installés et réellement utilisables |
| `& $pixel list` | les assets récents et leurs graines |

Diagnostic plus profond, à demander à l'utilisateur de lancer depuis le dossier
`C:\Users\maxgo\source\claude-code\pixel-art` :

```powershell
docker compose exec tools python selftest.py
```

Il vérifie tout le post-traitement sans toucher au GPU, et dit donc tout de
suite si un problème vient du traitement d'image ou de ComfyUI.

**Toute la chaîne est locale.** Il n'y a ni service en ligne, ni clé d'API, ni
quota : si ça ne répond pas, c'est que Docker Desktop est arrêté ou que la pile
n'a pas été démarrée.

---

## 11. Livrer dans le dépôt

0. **Pars de `origin/staging` à jour** :
   `git fetch origin staging && git checkout -b assets/<lot> origin/staging`.
   La première livraison est partie d'un commit vieux de plusieurs jours : la
   branche « supprimait » alors tout le travail fait entre-temps, et la session
   cloud a dû en extraire `public/assets/` à la main au lieu de merger.
1. Sprites dans `public/assets/`, provenance dans `public/assets/assets.json`.
2. **`npm run assets:check` doit être vert.** C'est ta boucle de retour : il
   vérifie les dimensions, le découpage des frames, la transparence, les bords
   lissés, le nombre de couleurs, la conformité à la palette verrouillée et la
   présence de la provenance — et il te dit quel réglage corriger.
3. `npm run build` doit passer.
4. Commit sur la branche **`assets/<lot>`** (ex. `assets/poulpette-marche`),
   puis push. **Ne toucher qu'à `public/assets/`** (et à `assets-manifest.json`
   s'il faut corriger une entrée) : le code du moteur appartient à la session
   cloud, sans quoi les deux branches se marchent dessus.
5. La session cloud relit et déploie sur staging.

**Le moteur bascule tout seul.** Dès qu'un fichier figure dans `assets.json`,
il remplace son placeholder au prochain chargement — aucune modification de
code n'est nécessaire, ni de ton côté ni du mien. Un sprite absent, mal
dimensionné ou non déclaré laisse simplement le placeholder en place : le jeu
ne casse jamais en cours de livraison.

Le message de commit mentionne le lot livré ; le détail reproductible (graine,
prompt, réglages) vit dans `assets.json`, pas dans le message.

### Ce que `assets:check` ne peut pas voir

Il vérifie la **conformité technique**, pas la beauté ni la lisibilité. Un
sprite peut être parfaitement conforme et complètement raté. Le jugement
visuel reste le tien : ouvre l'aperçu, et fais confiance au rendu à taille
réelle dans le jeu plutôt qu'à l'agrandissement.
