# Écran titre : brief pour le pixel-artist

**Dessiné** (17/10/2026) : `titre.lua` (`@livrable`, fond + logo, contrôle
des 12 places d'étoiles lues dans `TitleScreen.ts`, maquette de la zone
visible du téléphone dans `assets-src\.apercu\titre_maquette*.png`),
`ui_titre_etoile.pxs` (à la main), `ui_button_danger.pxs` (variante rouge de
`ui_button`, pas encore branchée). Construire : `.\assets-src\build.ps1
-Filtre ui\titre`, puis copier les quatre PNG de `build\` dans
`public/assets/` (`-Livrer` recopie aussi d'autres PNG parfois périmés).

Code : `src/game/ui/TitleScreen.ts`. Textes : `src/game/text/interface.ts`
(section « ÉCRAN TITRE »). Style : `assets-src/ui/README.md` (palette
`palette_ui.pxs`, contour prune `O` #2a1c24 sur tout objet posé, lumière en
haut à gauche, jamais d'alpha partiel, jamais de noir pur).

Tout est dessiné en **pixels d'interface** (1 pixel = `k` pixels réels, `k` = 3
sur le téléphone visé 915×412 à densité 2,625 : l'écran visible fait alors
~800×360 pixels d'interface). Les trois planches sont déjà **déclarées dans
`Sprites.ts`** ; le moteur les prend dès qu'elles figurent dans
`public/assets/assets.json` (rien à coder). Tant qu'elles manquent, l'écran
garde ses placeholders (dégradé de nuit, étoiles, île en polygone, titre en
texte) dessinés dans le même repère : le dessin doit les remplacer, pas les
déplacer.

## Ambiance

Une nuit calme sur la mer, juste après le crépuscule : ciel bleu nuit qui
vire au violet puis à une fine bande orangée à l'horizon, étoiles, lune
crème (#f4e6c3), mer bleu nuit avec quelques reflets, la **silhouette de l'île
des Guilis** à l'horizon (colline, un palmier, la cabane de Poulpette avec
une fenêtre allumée #ffd76a). Cosy, doux, pas sombre : lisible comme le HUD.

## Planches

| Fichier | Taille native (px d'interface) | Sur téléphone (px réels, k=3) | Frames |
| --- | --- | --- | --- |
| `ui_titre_fond.png` | **896×416** | 2688×1248 | 1 |
| `ui_titre_logo.png` | **320×112** | 960×336 | 1 |
| `ui_titre_etoile.png` | **28×7** (4 images de 7×7) | 21×21 par image | 4 |

Un PNG de mauvaise taille est ignoré (placeholder gardé) : respecter les
tailles au pixel près. Déclarer chaque fichier dans `assets.json` (outil,
source `.lua`, note), et construire avec `.\assets-src\build.ps1 -Filtre
ui\titre -Livrer`.

### `ui_titre_fond` : fond « cover »

Posé centré, à échelle **entière** (`k × m`, m = plus petit entier qui couvre
l'écran : 1 sur téléphone, 3 sur un 1080p de bureau), donc **rogné** sur les
bords selon l'écran. Sur le téléphone visé, la zone toujours visible est le
**centre 784×352** (marges perdues : jusqu'à ~48 px à gauche/droite et ~32 px
en haut/bas) ; ne rien d'important hors de ce cadre centré.

- **Horizon : ligne 208** (mer en dessous, ciel au-dessus), bande orangée
  juste au-dessus.
- **Île des Guilis** posée sur l'horizon, côté gauche : x 110 à 344, sommet
  vers y 164 (le placeholder donne l'emprise). Le logo est au centre, Poulpette
  au centre-bas : ne rien d'important derrière eux (x 288 à 608).
- Lune en haut à droite (≈ x 780, y 70, rayon 15).
- Étoiles fixes éparses dans le ciel (y < 194), plus pâles que celles qui
  scintillent.
- **Laisser libres les 12 places des étoiles qui scintillent** (coin haut-gauche
  du sprite 7×7, en pixels du fond) : (60,40) (150,96) (236,30) (330,120)
  (404,18) (520,70) (610,28) (700,110) (780,46) (840,130) (96,150) (470,150).
- Mer : reflets en tirets de 1 pixel de haut, plus larges en bas ; le moteur
  ne les anime pas avec le PNG (fond statique : seule Poulpette bouge). Le
  bas de l'écran (y > 330) reste sombre pour la lisibilité des boutons et du
  numéro de version.

### `ui_titre_logo` : logo

« PoulpetteAdventure », grand, lisible en paysage, fond transparent,
contour prune `O` de 1 pixel, lettres or `#ffd76a` (rampe laiton `V v y Y`
du HUD) avec ombre/tranche de 2 pixels vers le bas (vue 3/4, comme les
boutons). Une touche d'identité (tentacule, perle, vaguelette) bienvenue mais
le mot doit rester lisible à 130 px CSS de haut. Posé centré, **bord haut à 5 %
de la hauteur de l'écran** (≈ 20 px CSS sur 412), à l'échelle `k` (ou `k × lm`
sur grand écran : plus grand multiple entier tenant dans 60 % de la largeur et
36 % de la hauteur).

### `ui_titre_etoile` : étoile qui scintille

4 images 7×7 sur une planche 28×7 : éteinte (quasi invisible) / petite /
pleine (croix de 5 pixels) / petite. Crème pâle `#fff6d8` et bleu pâle
`#b9c4ee`, contour inutile (sur le ciel). Jouée à ~2,5 images/s avec un
décalage par étoile, aux 12 positions du fond ci-dessus.

## Ce que dessine le moteur (ne pas peindre dans les planches)

- **Poulpette** : `poulpette_idle` (déjà livrée), 48×48 × ×(k × 2) sur
  téléphone, centrée, haut à 42 % de l'écran, balancement de ±2 pixels. Ne
  pas la peindre dans le fond.
- **Boutons** : `ui_button` (3 tranches étirées, déjà livré) + libellé en
  texte (« Jouer » ou « Continuer » ; « Nouvelle partie » qui devient
  « Effacer la partie ? Touche encore » à la confirmation), rangée centrée à
  80 % de la hauteur.
- **Numéro de version** : texte discret en bas à gauche (14 px CSS du bord).
- Un bouton « Nouvelle partie » rouge (confirmation) n'existe pas en sprite :
  si souhaité, ajouter plus tard `ui_button_danger.png` (24×40 × 2) et dire
  au développeur de le brancher.
