# Interface : règles de style (socle de tout le HUD)

Posées avec le bouton du Sac et le panneau du Sac (29/09/2026,
`interface/interface.lua`). Tout nouvel élément d'interface (boîte de dialogue,
bouton ⚔ et jauge de Propulsion, joystick, cœurs, messages, boutons de la
carte du monde…) les applique **à l'identique** et réutilise les sprites
existants avant d'en dessiner de nouveaux.

## Direction : « sac de cuir cousu, toile bleu nuit »

Le panneau est l'intérieur du sac à dos de Poulpette : **cadre de cuir** piqué
d'un fil crème, **coins et liserés de laiton**, **intérieur de toile bleu nuit**
(le texte blanc et or du code y reste lisible sans rien changer). Les boutons
ronds sont des **médaillons crème à tranche**, le langage des marqueurs de la
carte du monde.

## Palette

`palette_ui.pxs` (fermée, incluse par chaque sprite d'interface :
`include ../palette_ui.pxs`). Rampes de 4, sombre → clair :

| Matière | Lettres | Usage |
| --- | --- | --- |
| contour | `O` #2a1c24 | tout contour extérieur, jamais de noir pur |
| crème | `S s C L` | médaillons (face `C`, liseré `L`/`s`, tranche `S`), boutons d'interrupteur |
| cuir | `B b N n` | cadre, onglets inactifs, sac ; `B` = tranche et séparations internes |
| fil | `i I` | piqûre (2 px pleins / 2 vides), `i` sur le côté à l'ombre |
| laiton | `V v y Y` | coins, onglet actif, séparateur, barre, anneau « actif » (`y` = #efc321, l'or de la carte du monde) |
| bleu nuit | `E K k q` | fond `K`, creux et ombre intérieure `E`, cases `k`, reflet `q` |
| bleu | `1 2 3 4` | remplissage de barre (XP), puce bulle |
| vert | `5 6 7 8` | activé, coche, succès |
| gris | `g f h j` | coupé, désactivé |
| orange | `r R x X` | pastille « nouveau » |
| mauve, rose | `m M p P` | Poulpette, beignet (pictos) |
| rouge | `Q T e Z` | cœurs de vie (`Q` tranche, `e` = ancien rouge des cœurs) |

Texte du code posé sur l'habillage : or `#ffd76a` (titres, onglet actif),
blanc (contenu), fil crème `#f4e6c3` (sur le cuir), vert
`rgba(140,230,150,.95)` (succès).

## Règles de dessin

- **Lumière unique en haut à gauche** : bords haut/gauche éclairés (`n`, `Y`,
  `L`), bas/droite à l'ombre ; dans un creux (case, barre), c'est l'inverse :
  ombre `E`/`K` en haut, reflet `q` en bas.
- **Contour 1 px `O`** en 4-voisinage autour de tout objet posé sur le décor
  (médaillon, pastille, cadre, interrupteur, pictos). Dans la toile bleu nuit,
  le laiton (tige, bord d'onglet actif, bord de case légendaire) n'a pas de
  contour : il se détache seul.
- **Épaisseur (vue 3/4)** : les médaillons et boutons ont une **tranche** de
  2 à 3 px sous la face (1 px pour les petits : pastille, bouton
  d'interrupteur) ; le cadre a une tranche de cuir de 2 px en bas (bord bas de
  9 px contre 7 ailleurs). Pas d'ombre portée en transparence : jamais d'alpha
  partiel.
- **Appuyé** : la face descend de 2 px et la tranche n'en fait plus qu'1 (même
  bas de cadre). **Actif** (bouton qui ferme ce qu'il a ouvert, marqueur
  sélectionné) : anneau de laiton `y` de 1 px autour du contour.
- **Tailles** : coins de cadre 12, bords de cadre 7 (bas 9) ; coins de case 6,
  rayon 4 ; bouts de barre 4 ; onglets bouts 8 ; médaillon de bouton ~38 px de
  diamètre dans un cadre de 48 ; pictos 12×12 ; marques de liste 11×11.

## Pixels d'interface : qui dessine quoi, à quelle échelle

Tout sprite `ui_*` est dessiné en **pixels d'interface** : 1 pixel du sprite
= `k` pixels réels, `k` entier (`src/game/ui/UiPixels.ts`) :
`k = max(1, round(densité × 3/2,625))`. Sur le téléphone visé (densité 2,625)
`k = 3`, exactement la taille d'une unité du monde au zoom entier : HUD et
monde ont les mêmes pixels. Au repli densité 2, `k = 2` ; densité 1, `k = 1`.

Pourquoi pas le zoom du monde (`Game.scale`, comme la carte du monde) : le
HUD est placé en pixels CSS (zones de tap fixes), le monde en unités ; sur un
1080p de bureau le zoom du monde vaut 3 px CSS par unité contre 1,14 sur le
téléphone, et un bouton dessiné au zoom du monde y ferait 144 px CSS pour une
zone de tap de 60. Avec `k`, un pixel d'interface vaut toujours ~1 à 1,14 px
CSS : même encombrement partout, pixels réguliers.

- `uiSpriteCentered(ctx, sprites, id, frame, cssX, cssY)` : un sprite centré
  sur un point CSS (bouton, pastille). **À reprendre tel quel pour ⚔ et le
  joystick** (dessin centré sur leur zone de tap, frame « appuyé »).
- `uiBegin` / `uiBlit` / `uiSlice` / `uiEnd` : dans le repère des pixels réels,
  positions entières ; `uiSlice` = 9 ou 3 tranches à **milieu étiré**, réservé
  aux sprites dont les lignes/colonnes du milieu sont identiques (case, barre,
  séparateur). Une barre qui se remplit (jauge de Propulsion) = `ui_bar`
  frame 0 sur toute la largeur puis frame 1 sur la largeur remplie (≥ 8).
- `paintNineTiled` / `paintHTiled` : 9 ou 3 tranches à **milieu répété**
  (piqûre, motif), peintes à 1:1 dans une toile de travail mise en cache,
  puis agrandies ×`k` en un seul `drawImage` (`InventoryPanel.drawSkin`) :
  c'est ce que la boîte de dialogue doit reprendre pour `ui_frame`. Longueurs
  arrondies par `snapFrameLen` (bords = 2 × 12 + n × 4) pour que la piqûre
  tombe juste.
- Positions : le code garde sa mise en page en px CSS et convertit en lignes
  et colonnes du cadre (`rowOf`/`colOf`) : tout l'habillage d'un panneau est
  sur la même grille de pixels.
- Repli : sans planche livrée, chaque élément garde son ancien rendu
  vectoriel (règle du projet).

## Sprites

| Sprite | Taille × frames | Découpe | Frames |
| --- | --- | --- | --- |
| `ui_bag_button` | 48×48 × 4 | entier | normal / appuyé / ouvert / ouvert appuyé |
| `ui_badge` | 14×15 × 1 | entier | pastille « ! » |
| `ui_frame` | 40×40 × 1 | 9 tranches répétées (coins 12, bords 16, période 4) | — |
| `ui_tab` | 24×26 × 2 | 3 tranches répétées (bouts 8) | inactif / actif |
| `ui_tab_icons` | 12×12 × 3 | entier | sac / Poulpette / quêtes |
| `ui_divider` | 16×5 × 1 | 3 tranches étirées (tige lignes 1-3) | — |
| `ui_slot` | 20×20 × 2 | 9 tranches étirées (coins 6) | normale / légendaire |
| `ui_bar` | 12×10 × 2 | 3 tranches étirées (bouts 4) | cadre / remplissage |
| `ui_toggle` | 36×18 × 2 | entier | coupé / activé |
| `ui_marks` | 11×11 × 4 | entier | puce bulle / coche / flèche / étincelle |

Construire : `.\ase.ps1 lua assets-src\ui\interface\interface.lua --out
assets-src\ui\interface` (⚠️ écrase les retouches des `.pxs`), puis
`.\assets-src\build.ps1 -Filtre ui\interface`. Test en jeu :
`scripts/smoke_sac.mjs`.

### Barre de défilement (Sac et Quêtes)

Sans nouveau PNG : rectangles de couleur pleine posés à des positions
entières de pixels d'interface (`InventoryPanel.drawScrollbar`). Colonne de 5
pixels contre le bord droit du cadre (à 12 pixels du bord), visible
seulement si le contenu dépasse. **Rail** : contour prune `O` (#2a1c24),
intérieur de laiton sombre `V` (#8f5a17) ; **pouce** de 3 pixels de large,
crème `C` (#f7eecb) avec lumière `L` (#fdf9e6) en haut et à gauche, ombre `s`
(#e3cfae) en bas et à droite, hauteur proportionnelle à la part visible
(10 pixels au minimum) ; **flèches** de 3 lignes (1, 3, 5 colonnes) aux deux
bouts, laiton clair `Y` (#fbe7a0) s'il reste du contenu de ce côté, `V`
sinon. Les cases du Sac s'arrêtent 4 pixels avant la barre quand elle est
là. Repli sans le cadre : rail et pouce translucides simples.

### Deuxième passe : le reste du HUD (`hud/hud.lua`)

| Sprite | Taille × frames | Découpe | Frames / usage |
| --- | --- | --- | --- |
| `ui_attack_button` | 72×72 × 5 | entier, centré sur la zone de tap (r 42 px CSS) | normal / appuyé / maintien 1/3 / maintien 2/3 / chargé (liseré de laiton plein + anneau actif) |
| `ui_dash_ring` | 72×72 × 14 | entier, même centre que le bouton | 0 à 12 perles bleues (recharge, sens horaire depuis midi) / 13 = prête (perles d'or) |
| `ui_stick_base` | 90×90 × 1 | entier, centré où le pouce se pose | anneau de laiton de rayon 42 (= course du joystick) |
| `ui_stick_knob` | 24×24 × 1 | entier, suit le pouce | petit médaillon crème à rivet |
| `ui_heart` | 15×14 × 2 | entier, pas arrondi au pixel d'interface | plein (rouge, rampe `Q T e Z`) / vide (creux bleu nuit) |
| `ui_picto` | 12×12 × 5 | entier | cadenas / zzz / étoile / étoile vide / flèche bas ; cadenas et zzz posés **dans le monde** (1 px = 1 unité) |
| `ui_hint` | 32×26 × 1 | 3 tranches répétées (bouts 12, période 4) | bandeau d'indice (texte centré ligne 12,5), mini-sac `ui_tab_icons` au bout pour un ramassage |
| `ui_nameplate` | 24×19 × 1 | 3 tranches étirées (bouts 8) | languette du nom (dialogue), à cheval sur le bord haut du cadre, texte or |
| `ui_close_button` | 36×36 × 2 | entier | normal / appuyé (croix de cuir sombre) |
| `ui_button` | 24×40 × 2 | 3 tranches étirées (bouts 10) | bouton vert d'action, libellé blanc cerclé de prune |

- Cadres 9 tranches hors du Sac (dialogue, bannière de niveau, fiche de la
  carte du monde, maison) : `UiSkinCache.frame` (une instance par élément),
  rectangle CSS -> cadre par `uiFitFrame`.
- L'arme du bouton d'attaque est une **épée de bois** (jouet : on chatouille,
  et la Grosse Marmotte parle du « bouton épée »). Une tentacule enroulée,
  essayée d'abord, se lisait comme un serpent à 47 px.
- Plus d'émoji dans le canvas (ils dépendent de la police) : pictos ou texte.
  Restent en repli seulement (sans sprite) et dans l'affichage des triches.

Construire : `.\ase.ps1 lua assets-src\ui\hud\hud.lua --out assets-src\ui\hud`
(⚠️ écrase les retouches), puis `.\assets-src\build.ps1 -Filtre ui\hud`.
Test en jeu : `scripts/smoke_interface.mjs`.
