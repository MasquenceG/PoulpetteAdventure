# Le métier : techniques validées et erreurs déjà commises

Tout ce qui suit a été appris en produisant les assets de PoulpetteAdventure
avec l'utilisateur, en septembre 2026. Chaque point vient d'un essai regardé à
l'aperçu, souvent d'une critique de l'utilisateur.

## Sommaire

1. Avant de dessiner
2. Personnage animé
3. Carte / décor
4. Petits objets et icônes
5. Erreurs déjà commises (à ne pas refaire)
6. Liste de contrôle avant de montrer

---

## 1. Avant de dessiner

- **Mesure l'existant.** Si l'asset en remplace un, relève sa taille réelle
  dans le jeu, sa largeur utile, sa ligne de sol, sa palette
  (`ase.ps1 read existant.png` liste les couleurs par fréquence). La première
  Poulpette était trop petite et trop tassée par rapport à l'ancienne : ça ne
  se voit qu'en les comparant côte à côte à la taille du jeu.
- **Lis le code du jeu** pour les dimensions : taille de tuile, cadre et
  taille dessinée des sprites, grille des cartes. Ne devine pas.
- **Regarde les références** fournies (photos, captures de style). Décris-toi
  ce qui fait l'identité du sujet avant de poser un pixel. Pour Poulpette :
  dôme crème, petits yeux noirs brillants écartés, sourire fin, tentacules
  duveteux qui s'enroulent, dessous côtelé.
- **Palette** : 4 teintes par matière (ombre profonde, ombre, base, lumière),
  plus un contour. Ombres légèrement plus froides/saturées, lumières plus
  chaudes. Réutilise la palette d'un asset voisin pour la cohérence.

## 2. Personnage animé

### Résolution native plus fine que l'affichage (« 1 pour 1 » mal compris)

`SpriteDef` (`src/game/render/Sprites.ts`) sépare `frameWidth`/`frameHeight`
(résolution du PNG livré) de `drawWidth`/`drawHeight` (taille affichée en
unités monde) : **rien n'oblige à les faire coïncider**. « 1 pixel dessiné =
1 unité monde » (Poulpette, les cartes) est un choix, pas une règle du
moteur. Pour un petit personnage (PNJ, monstre), dessiner à 2× ou 3× la
taille d'affichage donne beaucoup plus de place pour le détail (texture,
doigts, plis), puis laisser le moteur réduire au plus proche voisin
(`ctx.imageSmoothingEnabled = false` dans `Game.ts`) donne un résultat net
tant que le ratio natif/affiché est un **entier exact** (2 ou 3, jamais un
ratio fractionnaire qui ferait disparaître des colonnes de pixels sources ou
créerait un moiré).

- Multiplie **toutes** les coordonnées/rayons du script par `SCALE` (une
  fonction `S(v) = v * SCALE`) : la construction géométrique reste identique,
  seule l'échelle change. Les seuils d'éclairement (`th`) et les tables de
  rampe ne changent pas (ils travaillent en éclairement normalisé, pas en
  pixels).
- **Un détail fin (1 caractère natif) ne survit pas forcément au downscale**
  : l'échantillonnage plus-proche-voisin peut tomber juste à côté. Vu sur la
  Chouette (25/09/2026) : le reflet d'œil (`W`) d'un seul caractère
  disparaissait complètement une fois réduit à la taille d'affichage —
  élargi à 2 caractères (`WW`), il redevient visible. Règle : tout détail
  d'1 pixel « logique » doit occuper au moins `SCALE` pixels natifs pour
  être garanti visible après downscale.
- **Vérifie le downscale, pas seulement le dessin en haute résolution** :
  extraire une frame, la réduire au plus proche voisin exactement comme le
  fait le moteur (diviser par `SCALE`, échantillonner le pixel dont le
  centre tombe le plus proche), puis zoomer ce résultat réduit pour
  l'inspecter. Un script de contrôle réutilisable pour ça peut vivre à côté
  du personnage ou dans le scratchpad ; s'il sert à plusieurs personnages,
  le passer dans `pixel.lua`.
- **Sur le téléphone visé, le natif ×3 s'affiche pixel pour pixel** (zoom
  entier 3 de `Game.resize`, même quand la densité redescend à 2) : c'est
  ce rendu-là qu'on juge d'abord (`assets-src/monstres/controle.lua`, posé
  sur la vraie carte). La réduction ×1 reste le pire cas d'un autre écran.
  Pour qu'un œil y survive (Mouette, 26/09/2026), on le cale sur la grille
  des pixels d'affichage : ellipse qui couvre exactement un bloc de 2×3
  unités, reflet rond centré dans le bloc du haut à gauche. Un œil posé à
  une position quelconque se réduisait en « >< », l'air de plisser les yeux.
- Déclare `frameWidth`/`frameHeight` à la résolution native dans `Sprites.ts`
  et `assets.json`, **`drawWidth`/`drawHeight` inchangés** (taille en jeu,
  cercle de collision et ligne de sol restent calculés dessus).

### Ressembler à une fiche modèle : la décalquer

Quand l'utilisateur a choisi un design (fiche IA), « dans le même esprit » ne
suffit pas : trois essais de la troupe construits avec des formes génériques
(`px.sphere`, `px.tube`) ont été jugés « pas ressemblants » (25/09/2026). Le
4e essai, nettement meilleur, combine deux changements — les deux comptent,
pas un seul :

- **Modèle** : agent `pixel-artist` lancé explicitement avec `model: opus`
  (au lieu du `sonnet` par défaut de l'agent) pour ce travail de jugement
  visuel fin (comparer objectivement une teinte, une proportion, la lecture
  d'une expression). Sonnet, avec la même méthode ci-dessous, restait en
  dessous. Repasser en Opus (`Agent(..., model: "opus")`) dès qu'un rendu
  pixel art est jugé « pas assez ressemblant » après un essai en Sonnet, avant
  de retenter d'autres ajustements de méthode.
- **Méthode** (ce qui suit) : décalquer la fiche plutôt que réinterpréter.

La méthode qui marche (4e essai) :

1. Extraire la fiche **exacte** (`git show <commit>:public/assets/x.png`,
   attention : dans `cmd`, `^` est un caractère d'échappement, utiliser
   `~1`), la ranger dans `reference/` à côté du script.
2. Relever sa carte de pixels en texte (un caractère par classe de teinte,
   avec règles de colonnes) et son histogramme : coordonnées et teintes
   exactes. Reprendre ces teintes dans `palette.pxs` (le Chat était
   lavande, la fiche est gris neutre).
3. Relever chaque zone en points de contrôle, en coordonnées de la fiche,
   et la peindre avec `px.tracer` à la résolution native (échelle = natif /
   largeur de frame de la fiche) : même placement dans le cadre, aucune
   copie de pixel.
4. Comparer côte à côte à chaque construction (`assets-src/cote_a_cote.lua`
   à la taille du jeu, `assets-src/cote_zoom.lua` par zone) et **mesurer**
   quand un écart est douteux (carte de pixels de son propre rendu) : un
   zoom réduit à l'écran trompe d'un ou deux pixels.
5. Vérifier en jeu : un détail fidèle à la fiche peut mal se lire en
   mouvement (clignement dans un cycle de marche à 8 images/s = air
   endormi ; reflet d'œil gris sur un chat gris = paupière).

Contours : 2 px natifs (≈ 0,67 unité) partout ; sur un petit membre dont la
largeur approche 4 px natifs, passer à `t = 1`, sinon il n'en reste que le
contour.

**Structure** (voir `assets-src/personnages/poulpette/poulpette.lua`) :

- Calques séparés : `fond` (membres derrière), `avant` (membres devant),
  `tete` / corps, `visage`. Le visage à part permet clignement et
  expressions en ne redessinant qu'un calque.
- Chaque frame est une **variation de paramètres** de la même construction :
  décalage vertical de 1 px (respiration, rebond de marche), écrasement
  `sx`/`sy` de ±4 à 8 % (anticipation, impact), écartement et enroulement des
  membres. Le style reste identique d'une frame à l'autre par construction.
- Vues : face, dos (même disposition, sans visage, membres avant passés
  derrière), profil vers la droite (le jeu fait le miroir). Le profil
  demande sa propre disposition, plus compacte, pas la vue de face décalée.
- 4 frames par animation, planche horizontale. Durées : repos 250 ms,
  marche 125 ms, attaque 90 ms, dash 80 ms.
- **Vérifie les bords** : rien ne doit toucher la ligne 0 du cadre (la tête
  était coupée dans l'attaque vers le haut et le dash). Un petit contrôle
  automatique (première/dernière ligne non vide de chaque calque) évite ça.
- **Planche de revue** : toutes les animations, une ligne chacune, sur de
  l'herbe (`assets-src/personnages/poulpette/planche.lua`), et un avant/après à la taille du
  jeu (`compare.lua`).

**Profil vers la droite** : avec la lumière en haut à gauche, le visage est
côté ombre. Le placer assez haut sur la tête (sur la demi-ombre, pas sur le
bas assombri), sinon yeux et bouche se fondent dans le contour ; la bouche
en petite encoche au bord du visage se lit mieux qu'un trait sous l'œil.

**Visage** : yeux 4×4 arrondis (coins vides) avec un reflet blanc en haut à
gauche ; de profil 3×4. Clignement : une ligne horizontale. Bouche : 4 à 6 px
en U. Pas de joues roses si le modèle n'en a pas.

**Humains et PNJ sans fiche modèle** (Geoffrey, Yoann, Vache, 27/09/2026) :
`px.tracer` avec `k = 3` et les points relevés directement en **unités monde
du cadre affiché** (pas de fiche) : on raisonne à la taille du jeu, le détail
vient du ×3. Chaque pièce est posée avec un contour intérieur dans la teinte
la plus sombre de sa rampe (`line`), puis `T:silhouette("O", 2)` pose le
contour prune sur tout le bord extérieur. Proportions de chibi cohérentes
avec la troupe : tête ≈ 40 % de la hauteur ; « assez grand » = tête un peu
réduite (échelle 0,9 autour du cou), torse étroit, jambes longues ; « un peu
enrobé » = épaules étroites et ventre qui déborde (forme de poire), rayures
du tablier bombées par le ventre. Un accessoire animé donne vie à l'attente
sans agiter le personnage (vapeur d'une tasse, sans contour, par-dessus le
fond). Premier jet trop trapu (pull large, jambes courtes) : juger dans le
décor, à côté de Poulpette (`assets-src/personnages/controle_pnj.lua`).
Animal d'ambiance de profil : trop petit au premier jet (à peine la taille
de Poulpette), agrandi par une échelle globale autour de la ligne des sabots ;
pattes du côté caché sur presque la même hanche que celles de devant, sinon
elles se cachent derrière aux temps de contact.
Luxembourg (Dédé, Charel, Petit-Choupisson, 28/09/2026) : un long tablier
évasé sur un petit personnage se lit comme une **jupe** (et une houppe
ronde sur le crâne comme un **chignon**) : tablier droit à bavette,
arrêté à mi-cuisse, pantalon bien visible ; coiffure plaquée sans bosse.
« Grand et dégingandé » : cadre plus haut (64×120), jambes de 22 unités,
tête 0,86 × 0,9 sur un cou apparent, tout le dessin descendu par
`px.tracer(..., { oy = 4 * K })` plutôt que de toucher le haut du cadre.
Un objet clair tenu devant une chemise blanche disparaît : le descendre
devant le tablier sombre. Hérisson vu de face : une seule couronne de
piquants autour d'un grand visage fait « potiron à mèches » ; deux rangs
de piquants décalés d'un demi-pas (rang arrière plus sombre), manteau
plus large que le visage et mèches qui retombent sur le front.
Monstres d'Audun-le-Tiche et de Sóller (02/10/2026, premier jet) : des
« yeux rouges » rendus comme un œil tout rouge à pupille noire font peur
(regard de démon), et des aplats rouges calés sur la grille font du
maquillage de clown ; ce qui se lit « yeux fatigués » sans inquiéter : cils
sombres **à plat** (en biais = air méchant), demi-lune claire avec pupille,
paupière basse rouge. De la fumée en boules rondes à reflet se lit comme des
bulles, en rubans comme des vers : petits nuages bosselés (trois boules
fusionnées), cernés de leur propre teinte sombre, ombre en bas à droite, sans
reflet rond. Guêpe : sans taille fine ni abdomen en goutte, elle se lit
abeille. Créature aquatique : bras sous la surface cernés de bleu d'eau
profonde (pas de prune) et anneau d'écume en tirets sur la ligne d'eau.
Un humain dans le cadre monstre 48×48 (pieds sur la ligne centre + rayon)
plafonne à ~33 unités de haut : il paraît petit à côté de Poulpette.
Le télégraphe d'un chargeur (frame 1 ×1,2) se mesure contre le même monstre
en patrouille, pas en max/min d'une série : après la première charge il
télégraphie sous Poulpette, dessinée par-dessus les monstres
(`scripts/smoke_monstres_audun_soller.mjs`).
PNJ d'Audun et de Sóller (02/10/2026, premier jet) : un membre de la famille
de Poulpette (Bébé-Poulpette) se construit avec SES briques
(`px.sphere`/`px.tube`, mêmes yeux 7×7) à 1 pixel par unité, puis chaque
pixel posé en bloc 3×3 dans le cadre natif (agrandissement entier) : côte à
côte, les deux sœurs ont le même grain. Bébé = dôme plus petit, mêmes yeux
(donc énormes), tentacules courts, joues, un nœud. Visage féminin : cils
relevés + sourcils en biais + grand sourire = air narquois ; sourcils hauts
et ronds, petits cils, sourire plus court. Un clin d'œil une frame sur quatre
passe bien en attente à 4 images/s.
chatChoux et Choupisson (09/10/2026, portraits d'après une photo) : on garde
deux ou trois traits qui identifient chacun (natte sur l'épaule, puces
d'oreilles, grand sourire ; barbe courte, t-shirt rouge sombre à col en V),
pas la ressemblance du visage, qui ne survit pas à 64×96. Deux PNJ posés sur
des cases voisines (32 unités d'écart) peuvent se tenir la main : main
intérieure de chacun vers le bord de son cadre (x 46 et x 17), les deux
planches respirent en phase (même `frameAt`), la main du PNJ dessiné en second
couvre l'autre. Des manches courtes en ellipses cernées font des épaulettes :
polygone en `lineOuter = true` (pas de trait contre le torse) et un ourlet
tracé à part. Une barbe qui déborde du menton fait « grande barbe » : la
borner au contour de la mâchoire, joues dégagées au-dessus des favoris.
Test « animé » : une capture d'écran prend près d'une seconde, autant que la
boucle de 4 frames à 4 images/s : des pauses régulières retombent sur la même
frame, varier les pauses (`smoke_pnj_moselle.mjs`).
Redessinés le même jour d'après une 2e photo, l'utilisateur choisissant parmi
plusieurs propositions (planches « actuelle | A | B » à 64×96 réel, zoom 3 et
zoom 1 ×3, puis le couple posé sur le parquet du salon à côté de Poulpette).
Il a choisi UNE frame par personnage : c'est l'expression de référence, gardée
sur les 4 frames d'attente (le moteur les joue à égalité, `frameAt(t, 4, 4)`),
la vie vient de la respiration et d'un détail (mèches, main qui se balance).
Pièges vus : un bras posé le long du torse avec un pixel natif d'écart laisse
une colonne transparente que `T:silhouette` cerne (un « 8 » noir sur la
manche) : faire chevaucher le bras sur le corps d'au moins une demi-unité ;
un point déjà décalé par `U(y)` (y + respiration) tracé avec le `xf` par
défaut `up` est décalé deux fois : `xf = fix`. Un dip-dye se fait en bandes
de palette selon la hauteur, transitions tramées (Bayer 2×2) sur 3 lignes
natives seulement ; un dégradé crème→terracotta disparaît sur le parquet
chaud. Un chignon bas est invisible de face : le décaler derrière la nuque,
côté ombre. Quand un sprite perd la teinte du placeholder que les tests
comptent, compter sa nouvelle teinte principale et la bannir des cartes où il
se tient (`maison_moselle.lua`, `H.FORBID`).
Icônes 68×68 : tout trait de moins de ~5 px natifs (tige, tuteur) est mangé
par la silhouette de 2 px et devient une ligne noire ; des feuilles pointues
et dentelées se lisent comme du cannabis : lobes ronds. Sur un fond de riz
jaune, un os de pilon crème disparaît : blanc cassé cerné de brun.
`build.ps1 -Livrer` recopie AUSSI les PNG des autres assets depuis les
`build\` locaux, parfois périmés (`prop_table_cle.png`, `world_map_bg.png`
le 02/10/2026) : `git status` après chaque livraison, et
`git checkout -- <fichier>` pour ce qui n'est pas du lot.

**Tentacules / membres souples** (`px.tube`) :

- Tige **courte** qui part en éventail, puis spirale. Rayon de spirale
  décroissant (R0 ≈ 3,5–4,2 → R1 ≈ 1,6), largeur 5–5,5 → 2,2 px : il faut que
  la boucle soit nettement plus large que le membre, sinon elle devient un
  beignet plein avec un trou.
- Face intérieure de la spirale dans la teinte « dessous » (mauve pour
  Poulpette) : c'est ce qui fait lire l'enroulement.
- Trait entre deux tours dans la teinte la plus sombre, pas en noir.
- `px.fillHoles` pour boucher le cœur des spirales (sinon on voit le sol).
- Trop de membres qui se recouvrent dans un petit espace = fouillis
  illisible. En retirer vaut mieux qu'en ajouter.

## 3. Carte / décor

Voir `assets-src/cartes/guilis/guilis.lua` (1280×768, 96 couleurs, 2 s de calcul).

- **Grille exacte du jeu** : recalcule-la avec le même code que le jeu
  (formules comprises). Chaque élément solide (arbre, rocher, maison) tombe
  sur sa case de collision. L'eau infranchissable suit ses cases. Vérifie-la
  contre la grille réelle exportée par `assets-src/cartes/dump_map.ts`
  (`guilis.lua grille=<json>` échoue au moindre écart).
- **Eau profonde infranchissable : pas d'interpolation bilinéaire simple**
  (Dodo, 26/09/2026). Sur un rivage en escalier, la bilinéaire trace une
  diagonale qui peint jusqu'à ~11 px d'eau profonde sur des cases
  praticables, et l'inverse. `assets-src/cartes/dodo/dodo.lua` la calcule à
  part, sur un champ « eau profonde oui/non » dont la transition est
  resserrée autour de la frontière de case (fraction `(a - 0,5) × 2,5 + 0,5`) :
  coins arrondis de ~3 px, et les bandes praticables (peu profond, sable,
  herbe) restent lisses. Un contrôle au pixel fait échouer le build si l'eau
  profonde déborde de ses cases (marge 6 px) ou si une case solide n'a pas son
  objet. Les « pas japonais » du Dodo sont des récifs solides : un galet qui
  remplit chaque case, pour qu'on lise une barrière et ses passages.
- **Plan d'eau intérieur praticable** (lagon) : masque à part, rectangle
  arrondi posé sur les limites de ses cases (la bilinéaire coupait les coins à
  45°), berge de terre de 3 px seulement sur la rive nord (vue 3/4), écume sur
  les autres rives, rides d'écume autour de ce qui est posé dans l'eau.
- **Charme** : l'utilisatrice aimait la carte précédente pour ses gros arbres
  touffus (≈ 2 cases de large, feuillage qui déborde au-dessus du tronc) et sa
  maison détaillée (lucarne, auvent, lanterne, fumée, fleurs). Des objets trop
  petits rendent la carte « vide ».
- **Rivages** : un niveau par case (0 eau profonde, 1 peu profonde, 2 sable,
  3 herbe), interpolé linéairement entre les centres des cases, puis seuillé
  à 0,5 / 1,5 / 2,5. Les bords tombent sur les limites des cases, avec des
  coins arrondis. Ajoute un bruit faible (amplitude ≈ 0,22 sur une période
  de 17 px, plus 0,06 sur 6 px) : plus fort, les bords font « papier
  déchiré ».
- **Relief** : liseré sombre de 1 px sur le bord de l'herbe, et 2 px de sable
  assombri *sous* l'herbe (bords sud seulement) : l'herbe paraît surélevée.
- **Eau** : bande d'écume claire tramée le long du sable, bande plus foncée
  vers le large, vaguelettes = tirets de 3 à 6 px clairsemés ; étoiles dans
  l'eau profonde (le style des cartes du jeu).
- **Herbe** : grandes plages plus claires ou plus sombres à **bords nets**
  (seuil sur un bruit lent), sans tramage. Touffes en « v » de 3 px
  clairsemées, quelques mottes. Fleurs 3×3 à 5 pétales sur deux feuilles, en
  bouquets de 4 à 7, sinon elles disparaissent à la taille réelle.
- **Objets** : triés par leur base (y) avant d'être dessinés, contour sombre,
  ombre portée vers le bas et la droite, en ellipse aplatie (arbres, rochers)
  ou en biseau (bâtiment). Arbres ≈ 2,2 cases de large et 2,8 de haut
  (Guilis, 25/09) : à 1,5 case ils se perdent.
- **Calques** `sol` et `decor` dans le `.aseprite` : l'utilisateur peut
  retoucher l'un sans l'autre.
- **Grande carte sans fiche modèle** (Normandie, 1920×1408, 26/09/2026).
  Peu d'obstacles dans la grille, donc la prairie paraissait vide. On la
  remplit avec du décor plat, qui ne peut pas passer pour un obstacle :
  prairies fleuries (taches de fleurs 3×3 d'une espèce dominante, plus
  denses au centre), talus fleuri au pied des haies, parvis pavés devant les
  portes, chemins entre les lieux, ronds de champignons, pommes tombées.
  Des arbres peuvent pousser sur des cases solides qui existent déjà (chênes
  plantés dans les haies du bord).
- **Bâtiment de plusieurs cases** (`Tile.House`) : murs sur les ~70 px du bas,
  toit en croupe au-dessus. Le trapèze du toit ne doit pas laisser vides les
  coins hauts des cases : faîtage à 24 px au-dessus des cases, retrait de
  16 à 18 px, sinon le contrôle « case solide sans objet » échoue. Un
  nom de lieu s'écrit sur une enseigne en lettres de pixels 3×5
  (`normandie.lua`, `GLYPH`), lisible au zoom 3.
- **Haies** : une case = 5 boules serrées plus 0 à 2 bosses sur le dessus,
  posées en un seul `px.blobs` par groupe et triées par leur base. Des
  boules identiques d'une case à l'autre donnent un « chapelet ».
- **Intérieurs** (Normandie, 26/09/2026) : `assets-src/cartes/interieur.lua`
  met en commun la méthode de `maison.lua` (boîte de murs à onglets vue de
  dessus, porte du mur du bas, ombres par tables de teintes calculées,
  contrôle de la grille et contrôle au pixel). Chaque meuble est peint sous
  un nom (`R.cur`) : le build échoue s'il manque au centre d'une de ses
  cases, s'il déborde de plus de ~14 px sur une case praticable, s'il
  mord sur un mur, ou si un point d'arrivée est encombré. Un objet haut
  contre le mur du fond (frigos du Rotomagus) monte sur la face du mur
  (`overWall`). Ce qui est à plat (tapis, estrade, papiers au sol) est
  déclaré `flat` et peut être n'importe où. Pour un objet vu de côté contre
  un mur latéral (portes vitrées des frigos), on triche comme Stardew : on
  montre la façade, sinon on ne lit plus ce que c'est. Sols déjà essayés :
  bâtons rompus (`I.herringbone`, lames de 8×16 : à 6×12 le motif fait
  « briques »), dalles de 32, lino de 16, octogones à cabochons (un damier
  terre cuite/crème de 16 était trop criard).
- **Audun-le-Tiche** (02/10/2026, premier jet) : une ville sans grille
  d'obstacles au sol paraît vide en pavé uni ; trottoirs de dalles devant
  chaque façade (bordure, caniveau), placette aux pavés en éventail, flaques,
  feuilles mortes structurent sans rien ajouter de solide. Le bruit lent à
  seuil bas (herbe, terre rouge) refaisait du camouflage : grandes plages
  (période 64–70) et quelques pixels isolés. Un repère haut (chevalement)
  se pose sur les cases d'un bâtiment et peut dépasser par le haut (le
  contrôle ne borne que les côtés et le bas). Interieurs : un objet tapable
  posé SUR la bordure (boîtes aux lettres, porte d'ascenseur) se contrôle
  comme un mur (`interieur.lua` : `WALLS`), un portail sur le mur du haut
  (escalier) marque ses pixels d'ouverture dans `R.door`. Une affichette de
  travers : cisailler par paliers qui tombent entre les lettres (une
  rotation déforme les lettres 3×5).
- **Port de Sóller** (03/10/2026, premier jet) : la mer suit exactement ses
  cases (monstre aquatique) ; pour qu'un rivage en escalier ne se voie pas
  au large, le dégradé de profondeur suit la formule lisse du rivage (sans
  arrondi), bornée près des cases de sable. Piège : `edgeDist` renvoie 99
  quand aucune case voisine n'est différente : ce n'est pas une distance,
  la traiter comme « loin » sinon une bande claire traverse la baie. Le
  large en taches de bruit faisait du camouflage : lignes de houle
  sinueuses à la place. La promenade est une courbe lisse posée sur des
  cases de pavé (purement visuelle). Contre les grandes surfaces sobres :
  trottoir clair au pied de chaque façade, rails de tram et rose des vents à
  plat, terrasses de bistrot et bancs bas, parasols sur le sable.
  Intérieurs : des tomettes de 16 en quinconce font « briques », en carré
  non ; des chocolats bruns sur un oreiller font des yeux (petits, dorés) ;
  deux meubles du même `kind` dans `finish` doivent partager un seul nom de
  propriétaire. `finish{forbid=...}` refuse les teintes des sprites que les
  tests comptent à l'écran.
- **Décors tapables** (DLR, 03/10/2026) : un objet que le jeu rend tapable
  (zone dans le code, dialogue qui le décrit) doit être peint DANS sa zone
  et ressembler à ce que dit le dialogue (« parabole tournée vers le ciel » :
  une cuvette, paroi du haut-gauche à l'ombre, sinon on lit une table ronde).
  Lui donner une teinte propre, contrôlée au build (dans la zone, nulle part
  ailleurs) : le test de fumée peut alors la chercher. Relire les zones
  tapables du code avant de peindre une carte.
- **Maison de la Moselle** (08/10/2026, six pièces d'après un brief de
  décor) : les briques génériques sont dans `interieur.lua` (`I.pen`,
  `I.objAt` = objet posé avec contour en coordonnées de la carte, `I.planks`,
  `I.wallPainter`, `I.frame`, `I.couple`, `I.garland`, `I.hangingPlant`,
  `I.windowTop`, `I.doorTop`, `I.stairsUp`/`stairsDown`, `I.rug`,
  `R:tintMask`/`R:ellipseMask` pour une lumière colorée au sol). Les bandes
  des murs latéraux représentent la face du mur couchée : le haut du mur est
  au bord extérieur, le sol à la plinthe ; une porte-fenêtre y montre donc
  terrasse près de la plinthe, ciel vers le bord. Un objet volumineux posé sur
  une case libre (le vase de l'îlot) mord vite de plus de 14 px : baisser le
  plateau plutôt que relever la tolérance. Des patchs à « + » sur une couette
  se lisent comme des croix de pharmacie ; un tapis à anneaux concentriques
  comme une cible ; un coussin de sol trop rond comme un ballon (aplatir
  l'ellipse). Les silhouettes d'une photo doivent être bornées à la fenêtre du
  cadre (`I.couple` coupe les épaules qui sortent). Un point d'arrivée
  d'une liaison (`from_<pièce>` dans `dump_map.ts`) se contrôle comme le
  départ. `build.ps1 -Livrer` recopie TOUS les PNG Aseprite (ici un
  `map_airbnb_humide.png` périmé) : copier le seul PNG de la carte à la main.
- **Fin de la Moselle** (09/10/2026, premier jet) : salle de bain, jardin et
  extérieur 2304×1664. Le jardin réutilise `interieur.lua` : la haie de
  bordure est traitée comme un mur (`Hedge` dans `WALLS`), la façade de la
  maison et la porte-fenêtre sont peintes dans la bande ouest, les pixels
  d'ouverture marqués dans `R.door`. Des clôtures fines passent le contrôle
  « objet au centre de sa case » si un piquet tombe sur chaque centre. Les
  teintes qu'un test compte (cultures du potager) se vérifient au build : sur
  leur seul carré, pas ailleurs (une pancarte à pictogramme les réutilisait).
  Un travertin en Voronoi de 11 px faisait mosaïque : 15 px et joints sobres.
  Extérieur (`cartes/moselle/moselle.lua`, script autonome) : grille recalculée
  avec les formules de `Moselle.ts` (`Math.round` = `floor(x + 0.5)`) et
  comparée à `dump_map.ts moselle`. Rivière peu profonde : champ resserré, puis
  tout pixel d'eau à plus de 6 px de ses cases repasse en berge (même test au
  build). Toits en croupe : retrait plafonné à 10 px, sinon les coins hauts du
  bloc restent vides. Un houppier peut couvrir le centre d'une case de façade
  (vue 3/4), jamais une voiture ; il est réduit s'il approche à moins de 2
  cases de la porte, des voitures ou de la case du bus. Dix maisons d'un même
  peintre paramétré (matériau de façade, toit, volets, détails de base) restent
  toutes différentes. Le PNG fait ~0,7 Mo pour 472 couleurs (plages calmes).
- **Avant-plan 2.5D** (Audun-le-Tiche, 10/10/2026, pilote) : pour que
  Poulpette passe derrière une cime ou un toit, le fond reste peint en entier
  et on en découpe une copie exacte des parties hautes, que le moteur
  redessine par-dessus les entités (`map_<carte>_avant.png` atlas +
  `.json`, `assets-src/cartes/avant.lua`). **Règle de frontière** : chaque
  objet haut (arbre, bâtiment) est peint sous `AV.obj(id, yb, fn)`, `yb` =
  bas de son emprise sur la grille ; sa pièce ne garde que les pixels qu'il a
  peints EN DERNIER (ordre du peintre) au-dessus de `Ycut = yb - 32`. Pied du
  tronc, rangée de contact, porte : fond seul. Une entité dont les pieds sont
  devant `yb` n'est jamais couverte tant qu'elle dépasse de moins de ~30
  unités au-dessus de ses pieds (Poulpette, monstres 48×48) ; un PNJ 64×96
  posé juste devant une façade aurait la tête cachée : à régler avant
  d'étendre aux cartes qui en ont. Portes et case d'un prop posé par le
  moteur (`prop_bus`) : `AV.exclude`, contrôlées. Murs d'enceinte et décor
  vu de dessus : jamais sous `AV.obj` (tout le mur passerait devant). Le
  crochet remplace `decorCv:set` (`px.blobs` n'appelle pas `dput`). Le build
  échoue sur un « trou » : pixel d'avant-plan d'un objet repeint ensuite par
  un objet placé devant mais sous sa propre Ycut (le moteur y montrerait une
  entité qui devrait être cachée). Limite connue : collée au nord d'un
  mirabellier (rayon 12, pieds 2 px dans sa case), Poulpette laisse voir
  3 rangées de tentacules à travers le bas de la cime, qui reste au fond.
  Revue : `assets-src/cartes/avant_revue.lua` (avant seul sur damier, masque,
  Poulpette sans/avec avant-plan aux positions réelles, ×3). Livraison à la
  main (`build.ps1 -Livrer` ne copie que les PNG déclarés dans `assets.json`).
- **Avant-plan étendu à toutes les cartes extérieures** (16/10/2026) : le
  crochet ne voit que `cv:set` ; un script qui écrit `decor.p[i]` en direct
  (Moselle, briques `interieur.lua`) passe d'abord par `decor:set` (sortie
  identique, vérifiée au pixel contre les PNG livrés). Un pixel effacé
  (`set(x, y, nil)`) redevient du sol : jamais un trou. Ce qui va sous
  `AV.obj` : toits et façades, arbres, palmiers en pots, grands décors
  tapables praticables (antenne, abri à vélos, borne : `yb` = leur ligne de
  pied, pas une case), haut des voitures, trampoline. Ce qui reste au fond :
  pourtour (haies, murs, toits vus de dessus de la rangée du bas, haut
  fourneau de Belval dans la colonne de bord), rochers, récifs, haies basses,
  mobilier bas (tables de bistrot, bancs, parasols), barques. Exclus
  (`AV.exclude`) : portes (cx ± 28, yb - 48..yb - 1), case du bus (32×56), la
  table de pique-nique de DLR (prop posé par le moteur). Un palmier peint puis
  recouvert par un bâtiment (Sóller (20,30)) donne une pièce vide, sans
  erreur. Fichiers nommés d'après l'id de carte du jeu (`jardinMoselle`, pas
  `jardin_moselle`). Taille : Moselle 83 pièces, atlas 1024×1235 (~5 Mo
  décodé) ; les autres sous 3,3 Mo.
- **Commerces** (10/10/2026, premier jet) : une enseigne de façade en lettres
  3×5 à k = 2 se lit bien au zoom 3 ; un N de 3 colonnes (`#.# / ### / ###`)
  se lit M : N sur 4 colonnes ; l'accent de É/Ó se pose en biais de 2-3 px au
  pixel fin au-dessus de la lettre. Un prop posé par le moteur AVANT les PNJ
  (`prop_stand_glace`) avec un PNJ derrière lui : comptoir sous ses pieds, rien
  au milieu au-dessus (il passe par-dessus), seulement ce qui est derrière lui
  sur les côtés (ardoise, cornet d'enseigne) ; contrôle au build.
  **PNJ derrière un comptoir** (« elle est debout sur le présentoir »,
  l'utilisateur, 16/10/2026) : le moteur dessine le PNJ après la carte, ses
  pieds sont 12 unités sous son centre (4 au-dessus du bas de sa case) ; si
  le plateau du comptoir est peint au-dessus de sa case, les pieds tombent
  dessus. Commencer le plateau SOUS les pieds (bande de sol visible) et
  poser une ombre de contact à ses pieds ; contrôle au build. Une
  étiquette du placeholder peut s'afficher aux premières images, avant le
  chargement de la planche : un test d'absence oublie d'abord les textes vus.
  `git worktree` : `.\ase.ps1` marche depuis le worktree (outputs dans son
  `assets-src\.apercu\`) ; en PowerShell, `[IO.File]` lit relativement au
  dossier du PROCESSUS, pas à `cd` : toujours un chemin absolu.
- Du décor hors grille ne doit pas avoir l'air solide (un sentier, des
  coquillages : oui ; un buisson : non). Les entités que le jeu dessine
  lui-même (ressources, PNJ) ne vont pas sur la carte.

## 4. Petits objets et icônes

- À 16–32 px, chaque pixel compte : écris le `.pxs` à la main, ou pose les
  volumes avec `px.sphere` / `px.blobs` puis retouche la grille.
- Silhouette nette et contrastée sur le fond où l'objet sera affiché
  (inventaire sombre, herbe…). Teste-le sur ce fond.
- 1 ou 2 pixels de reflet suffisent à rendre une matière (métal, verre, eau).
- **Icônes du Sac : leur taille se compte en pixels CSS, pas en unités
  monde.** `InventoryPanel` les dessine sur 26 px CSS, et le canvas est
  transformé par la densité de l'écran (`Game.resize`, `setTransform(dpr)`),
  pas par le zoom entier du monde. Sur le téléphone visé (densité 2,625),
  26 px CSS = 68 pixels réels : une icône native 68×68 y tombe à 1 pixel
  natif = 1 pixel de l'écran (coquillage, 25/09/2026). Un natif « 3 × 26 =
  78 » y perdrait 10 lignes au plus proche voisin. Vérifier aussi à densité
  2 (52 px, le moteur y redescend si le téléphone rame) : les traits de
  1 px peuvent sauter, contours de 2 px natifs. Comparaison à ces tailles :
  `assets-src/objets/coquillage/compare.lua`.
- **Ressources posées sur la carte (`node_*`) : taille en unités monde**, pas
  en pixels CSS. Le zoom entier du monde (`Game.resize`) vaut 3 pixels réels
  par unité sur le téléphone visé (412 px CSS de haut, densité 2,625 comme 2) :
  natif = 3 × la taille dessinée (huîtres : 90×90 pour 30 unités, 25/09/2026)
  donne 1 pixel natif = 1 pixel de l'écran ; le natif IA 120 (×4) y perdait
  une ligne sur quatre. Comparaison posée sur la vraie carte :
  `assets-src/objets/huitre/compare.lua`.
- Texture fine et désordonnée (stries de croissance des huîtres) : relever
  à la main silhouettes, lèvres, reflets, puis poser les stries comme des
  bandes qui suivent la géométrie de la coquille (anneaux autour de la
  charnière, bandes parallèles à la lèvre) ondulées par `px.vnoise`, avec
  l'éclairage relevé sur la fiche. Tracer chaque strie à la main était
  illisible (aplats trop lisses : « galets »). Relever les plages exactes
  d'une teinte par ligne plutôt que compter à l'œil dans la carte de pixels
  (erreurs de 2 à 5 px constatées).
- **Palette partagée pleine** (beignet, 25/09/2026) : `build.lua` lit un
  octet par pixel, et toutes les lettres, chiffres et signes ASCII sont
  pris (le beignet a utilisé les 5 derniers : guillemet, apostrophe, accent
  grave, antislash, accolade fermante).
  **Tranché (26/09/2026) : palette locale autorisée, dans le `.pxs` de
  l'objet lui-même, après `include ../../palette.pxs`.** Une nouvelle
  entrée `palette` / `<car> <couleur>` placée après l'include redéfinit ce
  caractère pour CE fichier seulement (chaque `.pxs` est compilé isolément :
  pas de collision entre objets). Réutilise donc n'importe quelle lettre
  déjà prise ailleurs (ex. `2`/`4` de Grosse Marmotte) tant qu'elle ne sert à
  rien dans ce sprite précis — mais ne touche jamais `palette.pxs` partagé
  pour une teinte qui n'appartient qu'à un seul objet. Exemple :
  ```
  include ../../palette.pxs
  palette
  2 #9c6b3a   # cassonade : grain sombre (reprend la lettre de Grosse Marmotte, sans lien)
  ```
- **Icône sans fiche modèle** (DST de math, Terrine de Yoann, 27/09/2026) :
  un objet étroit (feuille de papier) doit quand même occuper le cadre
  comme ses voisins, sinon il paraît plus petit dans la liste du Sac ; les
  étincelles peuvent mordre sur un bord (contour complet par-dessus) plutôt
  que de rétrécir l'objet. Un mot écrit en lettres 3×5 (« chatChoux »,
  « TERRINE ») se lit à 68 pixels réels et identifie l'objet. Les objets
  légendaires partagent un signe commun : trois étincelles dorées.
  Comparaison : `assets-src/objets/compare_sac.lua`.
- Glaçage zébré (beignet) : relever les bandes roses comme des traits
  (`T:stroke`, liseré sombre puis cœur décalé vers la lumière), le blanc
  comme une zone pleine, puis ombrer le blanc automatiquement sur son bord
  bas-droit (demi-teinte, gris dans les coins). Les largeurs relevées bord à
  bord sur la fiche donnent des bandes trop épaisses : ×0,82.
- **Icône d'application (PWA, 26/09/2026)** : 192 et 512 n'ont que 64 (et
  32) comme diviseur commun utile, d'où une grille logique 64×64 agrandie ×3
  et ×8 au plus proche voisin (`assets-src/icones/pwa/icone.lua`). Un
  personnage déjà validé en jeu s'y **pose pixel pour pixel** (frame 1 de son
  PNG livré), on ne le redessine pas d'après l'ancienne illustration. Icône
  maskable : tout ce qui compte dans le disque central de rayon 0,4 × côté
  (25,6 px logiques) ; contrôle visuel avec le cercle du lanceur superposé
  (`revue.lua`).
- **Interface (HUD, panneaux, 29/09/2026)** : ni unités monde ni pixels CSS
  bruts, mais des « pixels d'interface » de `k` pixels réels entiers
  (`src/game/ui/UiPixels.ts`, `k` = 3 sur le téléphone visé). Le zoom du
  monde triplerait le HUD sur un 1080p de bureau sans que ses zones de tap
  suivent. Cadre de panneau en 9 tranches : un bord à motif (piqûre) se
  **répète** et ne s'étire pas, peint une fois à 1:1 dans une toile en cache
  puis agrandi ×k ; longueurs arrondies à la période du motif. Un milieu aux
  colonnes identiques (case, barre) peut s'étirer. Au premier jet, des
  interrupteurs de 26×14 étaient trop petits à côté du texte de 14 px : 36×18.
  Règles complètes : `assets-src/ui/README.md`.
- **Icône d'un objet déjà posé sur une carte** (DLR, 30/09/2026) : relire le
  sprite `prop_*` avant de dessiner (même objet, mêmes teintes du détail qui
  l'identifie). Un PC portable dessiné « d'après la description » a dû être
  refait en tour + écran comme `prop_bureau_pc`, et le porte-clé de
  `item_cle_airbnb` repris aux teintes de `prop_pique_nique_cle`. Sur le fond
  sombre du Sac, une coque noire disparaît : l'éclaircir d'un cran.
- Un générateur qui écrit plusieurs `.pxs` déjà livrés (`marqueurs.lua`)
  prend un paramètre `only=<sprite>` pour en ajouter un sans réécrire les
  autres (ni leur palette).
- Décalque d'une icône : même méthode que la troupe. Piège vu sur le
  coquillage : deux passes `on` enchaînées (« ~ » puis « ^ sur ~ ») repeignent
  toute la première ; poser d'abord la teinte conditionnelle.

## 5. Erreurs déjà commises (à ne pas refaire)

| Erreur | Ce que l'utilisateur a vu | Correction |
| --- | --- | --- |
| Pieuvre avec deux tentacules droits et parallèles | « Pourquoi Poulpette a des jambes ? » (rejet total) | tiges courtes en éventail, spirales, petit tentacule central à l'arrière |
| Bande sombre verticale entre deux membres | une cravate | arche ouverte, ou remplissage par un membre arrière |
| Spirales épaisses à petit rayon | des beignets | membre plus fin, boucle plus large |
| Traits noirs dans les petites spirales | des gribouillis | trait dans la teinte sombre de la rampe |
| Personnage plus petit que l'existant | « trop tassée » | mesurer l'existant, comparer à la taille du jeu |
| Herbe tramée en taches | du camouflage | plages nettes sans tramage |
| Bruit fort sur les rivages | papier déchiré | amplitude de bruit ≈ 0,2 |
| Taches sombres dans l'eau profonde | des salissures | eau unie + vaguelettes + étoiles |
| Fleurs de 1–2 px | invisibles | fleurs 3×3 en bouquets |
| Ombre de maison rectangulaire et haute | un bloc noir | ombre en biseau, seulement au niveau des murs |
| Tête collée au bord du cadre | tête coupée | contrôle de la première ligne non vide |
| Racines de tentacules collées au bord de la tête, tige courte avant la spirale | « articulation qui cloche », raide, mal raccordé | racines reculées sous le dôme, tige (`len`) allongée pour une courbe ample avant l'enroulement |
| Côté droit = pur miroir géométrique du côté gauche | tentacules « en plastique », répétition mécanique | petite variation de longueur/angle par membre sur un des deux côtés (`RIGHT_JITTER`), jamais un miroir strict |
| Tête petite par rapport aux tentacules et à la fiche modèle | « trop ronde/compacte » | comparer `rx`/`ryTop` du dôme à la fiche modèle, pas seulement à l'ancienne version |
| Personnage dessiné au 1:1 (résolution native = taille affichée) | « tu dessines sur une trop petite zone [...] pas assez de détail » | dessiner à 2×/3× la taille d'affichage (`drawWidth`/`drawHeight` inchangés dans `Sprites.ts`), downscale plus-proche-voisin du moteur |
| Reflet d'œil ou détail fin d'1 seul caractère natif à haute résolution | invisible une fois réduit à l'affichage | tout détail voulu visible doit occuper au moins `SCALE` pixels natifs (ex. `WW` au lieu de `W`) |
| Sauvegarde de test injectée avec une ancienne `version` | PNJ absent de la pièce (la migration remet la quête à zéro) | toujours la `SAVE_VERSION` courante (`SaveManager.ts`) dans les tests de fumée |
| Paramètre `ase.ps1 lua` avec `\|` ou `,` non entre guillemets | chemin non traduit / tableau PowerShell | un paramètre = un chemin seul ; options entre guillemets (`"o1=192,288,..."`) |
| Icône d'action (bouton d'attaque) en tentacule enroulée, 47 px | un serpent avec un œil (spirale trop petite, bout noir au centre) | silhouette universelle et simple (épée de bois), vérifiée à la taille du jeu |
| Script `.lua` réécrit avec `Set-Content -Encoding utf8` (PowerShell 5.1) | `unexpected symbol near '<\239>'` : le BOM casse le Lua, et un `Select-String erreur` masquait l'échec (anciens `.pxs` reconstruits) | réécrire en UTF-8 sans BOM (`[IO.File]::WriteAllText(..., New-Object Text.UTF8Encoding $false)`) ; lire la fin de la sortie du script, pas seulement les erreurs filtrées |
| Personnage construit avec des formes génériques « d'après » la fiche | « toujours pas ressemblant aux images IA » (3 essais) | décalquer la fiche : carte de pixels, teintes exactes, zones relevées en coordonnées de la fiche, `px.tracer` |

## 6. Liste de contrôle avant de montrer

- [ ] Aperçu ouvert et regardé (et agrandissements ×3 pour une grande image).
- [ ] Rendu à la taille du jeu, sur un fond réaliste, à côté de l'existant.
- [ ] Taille, cadre, ligne de sol conformes au code du jeu.
- [ ] Palette fermée, une lumière, contours 1 px, aucun anti-aliasing.
- [ ] Rien ne touche les bords du cadre.
- [ ] Sources (`.pxs`, script Lua) rangées à côté des sorties, et la commande
      pour tout reconstruire notée dans un README.
