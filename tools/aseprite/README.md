# Aseprite en conteneur — dessiner au pixel près

**Aseprite**, compilé depuis ses sources dans Docker et piloté en ligne de
commande. Rien n'est installé sur Windows.

```bash
.\ase.ps1 build assets-src\personnages\poulpette\poulpette_idle.pxs --out assets-src\personnages\poulpette\build
```

## Pourquoi Aseprite

Recherche faite (septembre 2026) sur les logiciels gratuits de pixel art, sous
l'angle « un agent peut-il s'en servir sans interface graphique ? » :

| Logiciel | Sans interface | Verdict |
| --- | --- | --- |
| **Aseprite** | `aseprite -b --script x.lua` : API Lua complète (calques, frames, tags, palette, outils de dessin, export PNG/GIF/planche) | **retenu** |
| Pixelorama | CLI limitée à l'**export** de projets existants | ne sait pas dessiner sans interface |
| LibreSprite | scripts JS, mais en mode batch tout ce qui passe par les commandes est désactivé (pas de « document actif ») | trop bridé |
| Krita | scripting Python pensé pour l'interface, image lourde | disproportionné |
| PixiEditor | pas de CLI | — |

**Licence** : Aseprite est payant en binaire, mais son EULA autorise à le
compiler « for your own personal purpose ». C'est ce que fait le
`Dockerfile`. En contrepartie, **l'image `pixelart-aseprite` ne doit jamais
être poussée sur un registre ni partagée**.

Deux variantes compilées depuis le même `Dockerfile` (Aseprite 1.3.18.6, API
Lua 41) :

- cible `cli` → image `pixelart-aseprite` : `LAF_BACKEND=none` (la variante
  « cli » de la CI officielle), sans Skia ni X11. C'est celle de l'agent.
- cible `gui` → image `pixelart-aseprite-ui` : l'interface complète (Skia),
  servie dans le navigateur. C'est celle de l'utilisateur.

## Installation (une fois)

```bash
docker compose -f tools\aseprite\docker-compose.yml build aseprite
```

~5 minutes sur cette machine. Vérifier : `.\ase.ps1 version`.

## Les commandes

| Commande | Effet |
| --- | --- |
| `.\ase.ps1 build <f.pxs> [--out <dossier>] [--preview <dossier>]` | texte → `.aseprite` + `.png` (+ `.gif` si animé) + aperçu |
| `.\ase.ps1 read <image> [-o <f.pxs>] [--frame-w 32]` | image → texte `.pxs` à retoucher |
| `.\ase.ps1 lua <script.lua> [--out <dossier>] [clé=valeur ...]` | script Aseprite libre ; il écrit dans `app.params.out` (= `--out`, sinon le dossier courant) |
| `.\ase.ps1 version` | vérifie que l'image répond |
| `.\ase.ps1 ui [stop]` | interface graphique dans le navigateur (voir plus bas) |

Sorties de `build` : dans `--out` (par défaut le dossier du `.pxs`) ; l'aperçu
agrandi sur damier va dans `--preview` (par défaut `assets-src\.apercu\<nom>_apercu.png`).

Chaque appel est un conteneur jetable **sans réseau**, qui voit les disques en
**lecture seule** et n'écrit que dans le dossier de sortie. Les scripts de
`aseprite/scripts/` sont montés, pas copiés : les modifier ne demande pas de
recompiler.

`ase.ps1` s'appelle depuis **n'importe quel dossier** (par exemple depuis le
dépôt du jeu, avec son chemin absolu). Les chemins relatifs partent du dossier
courant de PowerShell. Pour `lua`, un paramètre `clé=valeur` qui est un chemin
Windows (absolu, ou relatif et existant) est traduit automatiquement en chemin
du conteneur (`/host/c/...`) : le script peut l'ouvrir directement.

## L'interface dans le navigateur

L'application complète, sans rien installer : Aseprite tourne dans un écran
virtuel du conteneur `aseprite-ui`, et le navigateur l'affiche (noVNC, image
de base [jlesage/baseimage-gui](https://github.com/jlesage/docker-baseimage-gui)).

```bash
.\ase.ps1 ui
```

Ouvre http://127.0.0.1:5800 (joignable **depuis ce PC seulement**). Le premier
lancement compile la variante graphique (~10 min). Arrêt : `.\ase.ps1 ui stop`.

| Dans Aseprite | Sur Windows |
| --- | --- |
| `/workspace` | la racine du dÃ©pÃ´t PoulpetteAdventure |
| `/workspace/assets-src/.../build` | sprites construits par `ase.ps1 build` |

Autre dossier racine : variable d'environnement `ASEPRITE_WORKSPACE` avant
`.\ase.ps1 ui`. Les préférences d'Aseprite (raccourcis, thème, zoom) sont
gardées dans le volume Docker `aseprite-config` ; au tout premier démarrage,
`gui/startapp.sh` y pose deux réglages (échelle d'écran ×2, sélecteur de
fichiers ouvert sur `/workspace` au lieu de `/config`). Repartir de zéro :
`docker volume rm poulpette-aseprite_aseprite-config`.

**Le va-et-vient avec l'agent** : l'agent construit `poulpette.aseprite`, tu
l'ouvres dans l'interface, tu retouches et enregistres ; l'agent le relit avec
`.\ase.ps1 read poulpette.aseprite -o poulpette.pxs` et continue à partir de ta
version.

Même compilation, même licence : l'image `pixelart-aseprite-ui` reste locale.

## Le format `.pxs`

Un sprite décrit en texte, un caractère par pixel.

```
# commentaire (ligne commençant par #)
size 32 32                 # obligatoire, avant la première frame
name poulpette_idle        # optionnel (défaut : nom du fichier)
scale 8                    # optionnel, grossissement de l'aperçu
include palette_ferme.pxs  # insère un autre fichier (chemin relatif)

palette
. transparent              # ou 'none'
K #2b2233                  # #rrggbb
G #00000040                # #rrggbbaa : alpha partiel accepté

frame idle1 400            # nom, durée en ms (défaut 100)
layer ombre                # calque ; 'size' lignes de 'largeur' caractères
<32 lignes>
layer corps                # calques empilés du bas vers le haut, par ordre d'apparition
<32 lignes>

frame idle2 400 = idle1    # '= idle1' : reprend tous les calques de idle1…
layer corps                # …et on ne redessine que ce qui change
<32 lignes>

tag idle 1 2 pingpong      # forward | reverse | pingpong
```

- Une frame sans ligne `layer` utilise le calque `main`.
- `#` ne peut pas être une couleur (il ouvre un commentaire).
- Les erreurs sont localisées : `bad.pxs:7 : caractere 'X' absent de la palette`.
- La palette du `.pxs` devient celle du `.aseprite` : à la réouverture dans
  Aseprite, on retrouve exactement les couleurs du jeu.

**Palette partagée** : mettre la palette dans un fichier à part
(`assets-src/palette.pxs`) et l'`include` dans chaque sprite : tous les
assets partagent alors exactement les mêmes couleurs.

## Reprendre une image existante

```bash
.\ase.ps1 read chemin\vers\sprite.png -o assets-src\personnages\poulpette\poulpette.pxs
```

Transforme un PNG, un GIF ou un `.aseprite` en `.pxs` à retoucher. Sert
surtout à repartir d'un fichier retouché dans l'interface, ou à relever la
palette d'un asset existant. Chaque couleur reçoit une lettre (A = la plus
fréquente, avec son nombre de pixels en commentaire), la transparence devient
`.`. Au-delà de 88 couleurs distinctes, la lecture est refusée.

`read` accepte aussi une planche PNG horizontale (`--frame-w 32` la redécoupe)
et un `.aseprite` animé (une frame par frame, calques aplatis).

## Scripts Lua et bibliothèque `lib/pixel.lua`

Pour ce que le format texte ne couvre pas (volumes ombrés, spirales, cartes,
animations paramétrées), `.\ase.ps1 lua` exécute un script arbitraire. Point
de départ : [examples/modele_sprite.lua](examples/modele_sprite.lua), modèle
commenté qui construit un sprite et l'écrit en `.pxs`.

La bibliothèque [scripts/lib/pixel.lua](scripts/lib/pixel.lua) regroupe les
briques validées sur Poulpette et l'Île des Guilis. Les deux scripts ont été
réécrits avec elle et redonnent exactement les mêmes sorties, au pixel près :

```lua
local px = dofile("/app/lib/pixel.lua")
px.run(function()   -- attrape les erreurs que le mode batch avale
  ...
end)
```

| Fonction | Rôle |
| --- | --- |
| `px.canvas(w, h)` | toile de valeurs (caractères ou couleurs) : `set`, `get`, `rect`, `stamp` |
| `px.hex`, `px.ramp` | couleur depuis `"rrggbb"` ; teinte d'une rampe de 4 selon l'éclairement |
| `px.hash`, `px.vnoise` | aléatoire déterministe ; bruit lisse |
| `px.light`, `px.LIGHT`, `px.shade` | la lumière unique et l'éclairement d'une normale |
| `px.sphere` | volume ombré (tête, fruit, chapeau), bas assombri en option |
| `px.blobs` | amas de boules : feuillage, rochers, buissons |
| `px.tubePath`, `px.tube` | tige effilée qui finit en spirale : tentacule, queue, liane |
| `px.drawPart` | pose une pièce avec son contour 1 px |
| `px.fillHoles` | bouche les trous fermés |
| `px.shadowEllipse`, `px.applyShadow` | ombres portées par table de teintes |
| `px.toImage`, `px.save`, `px.savePng`, `px.zoom` | sorties : `.aseprite` + `.png`, agrandissements de contrôle |
| `px.writePxs` | écrit un `.pxs` à calques et frames |
| `px.loadImage` | ouvre une image et renvoie l'Image aplatie d'une frame |
| `px.review` | planche de revue : l'asset à ×1/×2/×4 sur fond d'inventaire clair, sombre et herbe |
| `px.downscale` | réduction plus-proche-voisin identique au moteur (contrôle d'un sprite dessiné en résolution native plus fine) |
| `px.tracer(w, h, k)` → `T:fill/stroke/mask/silhouette`, `px.spline` | décalque d'une fiche modèle : zones relevées en coordonnées de la fiche (courbes, ellipses, traits effilés), peintes à la résolution native avec contour intérieur d'épaisseur fixe ; options `on` (ne repeint que certaines teintes), `clip`, `line`/`t`, `lineOuter`, `xf` (animation). Exemples : scripts de la troupe (`assets-src/personnages/marmotte/`…) |

Comparer à la fiche : `assets-src/cote_a_cote.lua` (fiche et sprite côte à
côte à la taille du jeu) et `assets-src/cote_zoom.lua` (zoom d'une zone), voir
leur en-tête.
| `px.pc` | `app.pixelColor` (le `pc` interne de la bibliothèque n'est pas visible des scripts) |

Le détail des paramètres est documenté en tête de chaque fonction. Une
nouvelle brique réutilisable va dans la bibliothèque, pas dans un script.

Les outils natifs d'Aseprite fonctionnent aussi sans interface :

```lua
local spr = Sprite(32, 32, ColorMode.RGB)
app.useTool { tool = "filled_ellipse", color = Color { r = 80, g = 160, b = 60 },
              points = { Point(4, 4), Point(27, 27) } }
spr:saveAs(app.params.out .. "/test.png")
```

Documentation de l'API : https://www.aseprite.org/api/

⚠️ **Aseprite en mode batch avale certaines erreurs Lua** (code 255, aucun
message). Envelopper le script dans `px.run` (ou `pcall` + `print`).
`os.exit` est désactivé : pour sortir en erreur, `error("", 0)`.

## D'où vient cet outillage

Mis au point dans le prototype `C:\Users\maxgo\source\claude-code\pixel-art`
(septembre 2026), puis rapatrié ici : le jeu est autonome et le prototype
n'est plus utilisé. Les techniques et erreurs apprises sont dans
[METIER.md](METIER.md), l'aide-mémoire de l'API dans [API-LUA.md](API-LUA.md).
Toute nouvelle leçon ou brique va dans ces fichiers et dans la bibliothèque.
