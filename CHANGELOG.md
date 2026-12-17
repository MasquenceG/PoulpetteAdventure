# Changelog

Historique des changements notables du projet, une entrée par merge de branche de
session dans `staging` (puis `main`). Format libre inspiré de [Keep a Changelog](https://keepachangelog.com/fr/),
adapté à un projet solo : date, branche, résumé.

## [Non publié]

<!-- Les features ajoutent leur entrée ici, en tête (via /fin-session). Une
     release (skill /release) renomme cette section en « ## [X.Y.Z] - date »
     et rouvre une section « [Non publié] » vide. Tout ce qui précède la
     v1.0.0 est livré dans la 1.0.0. -->

### 2026-10-17 — branche `feature/git-flow` : git flow sans PR, versionnage SemVer

- **Git flow sans PR** : `staging` = develop, `main` = production taguée `vX.Y.Z`
  (tag `v1.0.0` posé sur `a52c9f4`), branches `feature/<session>` (un worktree
  par session), `release/X.Y.Z`, `hotfix/X.Y.Z`. Merges `--no-ff` (plus de
  squash). Tout le git passe par l'agent `git-ops`, réécrit en conséquence
  (ouvrir une session, merge dans `staging`, release, hotfix, ménage).
- **Versionnage SemVer** documenté dans `CLAUDE.md` : `GAME_VERSION` et
  `package.json` ne changent que dans une release/hotfix ; `SAVE_VERSION`
  indépendante. `package.json` aligné sur `1.0.0` (il était resté à `0.2.0`).
- **Le `tech-lead` n'est plus obligatoire** avant un merge dans `staging` : il
  n'est invoqué que sur demande de l'utilisateur.
- **Skills du projet** (`.claude/skills/`) : `/nouvelle-session`, `/fin-session`,
  `/release` (release ou hotfix, sur ordre explicite uniquement).
- Docs : `CLAUDE.md`, `README.md`, agents `git-ops`, `tech-lead`, `pixel-artist`.

### 2026-12-17 — branche `claude/github-pages` : passage sur GitHub Pages

- Hébergement : Azure Static Web Apps (abonnement désactivé) remplacé par
  GitHub Pages, https://masquenceg.github.io/PoulpetteAdventure/. Dépôt passé
  en public.
- `deploy.yml` : `main` construit avec `BASE_PATH=/PoulpetteAdventure/` et
  publie `dist/` via `actions/deploy-pages` ; `staging` ne fait plus qu'un
  build de vérification.
- `vite.config.ts` : base configurable (`BASE_PATH`), reprise dans le manifest
  PWA (`start_url`, `scope`, icônes) et dans l'exclusion `/debug` du service
  worker.
- Accès à la page de debug par `debug.html` et retour au jeu par
  `import.meta.env.BASE_URL` (plus de chemins absolus).
- Supprimé : `public/staticwebapp.config.json`.

### 2026-10-17 — branche `claude/v1-0` : version 1.0.0

- `GAME_VERSION` passé de `0.4.0-beta1` à `1.0.0` ; `SAVE_VERSION` inchangé (14).
- Écran titre validé par l'utilisateur sur staging (« génial », conservé tel
  quel : la lune coupée en 1080p et le bouton de confirmation encore vert sont
  acceptés).
- Docs (`CLAUDE.md`, `ROADMAP.md`, `README.md`) : « 1.0 sortie en production ».
- Mise en production par `git-ops` : `main` avancé en fast-forward sur
  `staging`, sans PR ; la production n'avait que de nouveaux joueurs.

### 2026-10-17 — branche `claude/ecran-titre-assets` : assets de l'écran titre (validé)

- Dessinés avec Aseprite (`assets-src/ui/titre/`) : `ui_titre_fond` 896×416
  (nuit sur la mer, île des Guilis à l'horizon avec palmier, cabane à la
  fenêtre allumée, ponton et Le Bato, lune et sa colonne de reflets ; places
  des 12 étoiles qui scintillent contrôlées au build), `ui_titre_logo`
  320×112 (« POULPETTE / ADVENTURE » or à tranche, contour prune, deux
  tentacules enroulés), `ui_titre_etoile` 28×7 × 4 ; `ui_button_danger`
  24×40 × 2 livré mais pas encore branché (absent de `Sprites.ts`).
- `palette_ui.pxs` : or du texte `G` et teintes des étoiles `A`/`a`.
- `scripts/smoke_ecran_titre.mjs` : la partie 1 retire les `ui_titre_*` du
  registre pour garder le contrôle des placeholders ; nouvelle partie 5 bis
  sur les vraies planches.

### 2026-10-17 — branche `claude/ecran-titre` : validation, documentation remise à jour, écran titre

- Validation par l'utilisateur (17/10/2026) de tous les textes actuels, de tous
  les visuels et du test sur le téléphone cible : sortie de l'Alpha/Beta vers la
  1.0, après son test de l'écran titre sur staging.
- Marqueurs `TODO(narrative)` et mentions « provisoire / à relire » retirés des
  commentaires (`src/game/text/*.ts`, `LISEZ-MOI.md`, `InventoryPanel.ts`) ;
  aucun texte affiché modifié.
- Documentation remise à jour : CLAUDE.md (état du projet, mentions « en attente
  de l'avis » remplacées par « validé », passages périmés corrigés), ROADMAP.md
  (cases cochées, section 1.0), README.md, GAME_DESIGN.md (textes validés).
- Bouton « installe-moi » PWA abandonné (n'est plus à faire).
- Écran titre (`ui/TitleScreen.ts`) : Jouer / Continuer, Nouvelle partie à
  confirmation en deux temps (annulation auto après 4 s), thème musical `titre`
  démarré au premier tap, jeu en pause, `?titre` et réglage « Écran titre » de
  `/debug`, sauté sous navigateur automatisé, sauvegarde inchangée (14). Test :
  `scripts/smoke_ecran_titre.mjs`. Fond, logo et étoile restent à dessiner.
- `verif_textes` : la réplique de Petit-Choupisson (`luxembourg.ts`, 128 car.,
  retouchée et validée par l'utilisateur) est ajoutée aux phrases longues connues.

### 2026-10-16 — branche `claude/avant-plan-cartes` : l'avant-plan 2.5D sur toutes les cartes extérieures

- Poulpette passe derrière les toits, façades, arbres et palmiers sur l'île des
  Guilis, l'île du Dodo, la Normandie, Luxembourg-Ville, DLR, Port de Sóller,
  l'Est de la Moselle et le jardin de la Moselle (Audun l'avait déjà) :
  `map_<id>_avant.png` + `.json` produits par chaque script de carte
  (`AV.obj` autour des objets hauts, portes, cases du bus et table de
  pique-nique exclues), déclarés dans `assets.json`. Aucun code moteur touché.
- Fonds inchangés au pixel (contrôlé contre les PNG livrés). `avant.lua` : un
  pixel effacé n'est plus compté comme un trou ; `moselle.lua` et
  `interieur.lua` (`R:dput`) écrivent par `decor:set` (sortie identique).
- `avant_revue.lua` : poses et zones des huit nouvelles cartes.
- `scripts/smoke_avant_plan.mjs` : données réelles testées carte par carte
  (copie exacte du fond, rien sous `yb - 32`, Poulpette cachée derrière,
  visible devant, contre-épreuve sans atlas) et captures `avant_pose_*`.

### 2026-10-16 — branche `claude/decors-ambiance` : décors tapables d'ambiance

- **Mécanisme générique** `src/game/world/Decors.ts` (`AMBIANCE_DECORS`, données
  par carte : zone en tuiles, marge de tap, portée) appelé en dernier par
  `Game.ts::handleTap` : PNJ, portes, meubles de quête, voitures, bus et décors
  DLR gardent la priorité. Une réplique, rien dans la sauvegarde
  (`SAVE_VERSION` inchangé), aucune allocation au rendu.
- **77 décors** sur 30 cartes (lignes cochées de `INTERACTIONS_PROPOSEES.md`).
  Répliques définitives dans `src/game/text/ambiance.ts`.
- Cabane de la Moselle recalée (objet 20-21 x 15-16, tronc en (20,16)).
- Test de fumée : `scripts/smoke_decors_ambiance.mjs`.
### 2026-10-16 — branche `claude/git-ops` : plus de PR, un agent `git-ops`

- **Nouvel agent `git-ops`** (`.claude/agents/git-ops.md`, Haiku 5.5, outils
  limités à PowerShell/lecture) : seul à modifier git (worktree de session,
  commits, push, merge dans `staging`, promotion en `main` sur ordre, ménage).
  Les sessions et les autres agents ne lancent plus de git qui écrit.
- **Plus de PR** : dès que le `tech-lead` valide la branche de session (SHA
  relu), `git-ops` rattrape `staging` sur la branche, fait un merge squash et
  pousse `staging`. Conflit de code = arrêt et retour à la session.
- **Un worktree par session**, plus par feature ; jamais de travail dans le
  dossier principal (qui reste sur `staging`, propre).
- `CLAUDE.md` (« Déroulé d'une session », liste des agents), `README.md`,
  `ROADMAP.md`, `tech-lead.md`, `senior-developer.md`, `pixel-artist.md` mis à jour.
### 2026-10-16 — branche `claude/avant-plan-tri-y` : tri en Y de l'avant-plan 2.5D

- `AvantPlan` : `begin`/`drawBefore`/`flush` ; les pièces sont intercalées avec les entités triées par pieds (`footKey`). Une pièce ne recouvre plus que les entités derrière l'objet : un PNJ de 96 px devant une façade n'est plus coiffé. Rendu des entités de 48 px inchangé.
- `Game.drawEntitiesSorted` : tableaux pré-alloués, tri par insertion, aucune allocation par image ; ordre d'origine conservé sans avant-plan.
- `smoke_avant_plan.mjs` : Geoffrey (96 px) devant/derrière une pièce, Poulpette inchangée, ordre à clé égale.

### 2026-10-16 — branche `claude/avant-plan-tri-y` : tri en Y de l'avant-plan 2.5D

- `AvantPlan` : `begin`/`drawBefore`/`flush` ; les pièces sont intercalées avec les entités triées par pieds (`footKey`). Une pièce ne recouvre plus que les entités derrière l'objet : un PNJ de 96 px devant une façade n'est plus coiffé par sa pièce. Rendu des entités de 48 px inchangé.
- `Game.drawEntitiesSorted` : tableaux pré-alloués, tri par insertion, aucune allocation par image ; ordre d'origine conservé sans avant-plan.
- `smoke_avant_plan.mjs` : Geoffrey (96 px) devant/derrière une pièce, Poulpette inchangée.

### 2026-10-16 — branche `claude/musique` : musique et effets sonores

- **Musique** (`src/game/audio/`) : séquenceur WebAudio à planification anticipée
  (`MusicEngine`), instruments synthétisés (`synth.ts`), huit thèmes de carte et
  un thème de fin décrits comme des données (`themes.ts`), table carte -> thème
  (`scenes.ts`, exhaustive sur `MapId`). Aucun fichier audio, 100 % hors ligne.
- Intérieurs : version dépouillée du thème (une voix, filtre passe-bas) ;
  combat : basse et percussions ajoutées dès qu'un monstre a repéré Poulpette
  (`Monster.aggro`), retirées 2,5 s après ; sieste : tempo et filtre baissés ;
  fondu enchaîné d'1,2 s entre cartes ; contexte suspendu quand l'onglet est masqué ;
  limiteur doux sur la sortie.
- Effets de combat refaits (`sfx.ts`) : coup, mort, dégât, propulsion, éclatement
  de bulle, défaite, et alerte des monstres chargeurs (`charge`). Le réglage « Son »
  coupe musique et effets. Pas de réglage de volume, pas d'ambiances.
- Page `/debug` : écoute de chaque thème (plein air, intérieur, combat, sieste).
- Test de fumée `scripts/smoke_musique.mjs` ; le contrôle des textes ignore le
  dossier `src/game/audio/` (partitions). `audio.ts` devient `audio/index.ts`.

### 2026-10-10 — branche `claude/commerces-assets` : les commerces dessinés avec Aseprite

- **Audun-le-Tiche** : la maison (40,14)-(45,18) devient la boulangerie peinte
  (devanture vert bouteille, enseigne dorée « O PÉTRIN D'AUDUN », vitrines de
  pains, porte vitrée sur la case `DoorRoom` (42,18), cheminée qui fume) ;
  `audun.lua` reprend la porte dans sa grille, `grille_audun.json` régénérée,
  avant-plan régénéré avec la porte exclue (`AV.exclude`).
- **Intérieur** `map_boulangerie_audun` 448×288 (`assets-src/cartes/boulangerie_audun/`) :
  présentoir des tartes presque vide, four à pain qui rougeoie, comptoir à
  vitrine, tables de marbre ; grille contrôlée contre `dump_map.ts
  boulangerieAudun` (cas ajouté au script).
- **Port de Sóller** : cases `IceStand` déclarées dans `soller.lua` (stand non
  peint), le banc de la rangée 22 retiré ; `prop_stand_glace` 64×64
  (`assets-src/objets/stand_glace/`, plaque « GELATS SÓLLER », vitrine de
  parfums, ardoise et grand cornet derrière le Glacier).
- **PNJ** `npc_boulangere` et `npc_glacier` (192×288 → 64×96), **icônes**
  `item_mirabelle`, `item_tarte_mirabelle`, `item_glace_orange` (68×68),
  teintes de base des repères conservées.
- Retour de l'utilisateur (« la Boulangère est sur le présentoir ») : le
  plateau du comptoir de la boulangerie et celui du stand commencent sous les
  pieds du PNJ, avec une ombre de contact ; Boulangère et Glacier se tiennent
  au sol derrière leur comptoir (peinture seule, positions et grilles
  inchangées).
- Code : commentaires seulement (`Sprites.ts`, `Audun.ts`) ; `Npc.ts`
  inchangé (« ! » à 47 comme la Serveuse). Test `smoke_commerces.mjs` adapté :
  les étiquettes du placeholder disparaissent avec les planches livrées
  (vérifie maintenant les lettres du stand à l'écran).

### 2026-10-10 — branche `claude/commerces` : boulangerie d'Audun-le-Tiche et stand de glace de Port de Sóller (facultatifs, placeholders)

- **Boulangerie « O PÉTRIN D'AUDUN »** : la maison de brique (40,14)-(45,18)
  d'Audun devient visitable (porte `Tile.DoorRoom` en (42,18), liaison par
  `GameMap.links`, intérieur `BoulangerieAudunInterior` 14×9). La Boulangère :
  quête facultative de 3 mirabelles, **lâchées à 100 % par les Guêpes de
  mirabelle** (nouveau butin, `Game.countCommerceKill`) ; récompense : Tarte aux
  mirabelles (soin +3).
- **Stand « Gelats Sóller »** (extérieur, 2 tuiles `Tile.IceStand`, (19,22)-(20,22)) :
  le Glacier demande de chasser 2 Touristes (comptés après l'acceptation) ;
  récompense : Glace à l'orange (soin +2). Deux Touristes de plus
  (`SOLLER_MONSTER_SPAWNS` indices 8 et 9, ajoutés à la fin).
- **Objets** `mirabelle`, `tarte_mirabelle`, `glace_orange` (Sac, journal de
  quêtes). **Sprites déclarés mais non livrés** (repli placeholder) :
  `npc_boulangere`, `npc_glacier` (192×288 → 64×96), `item_mirabelle`,
  `item_tarte_mirabelle`, `item_glace_orange` (68×68 → 26), `prop_stand_glace`
  (64×64), `map_boulangerie_audun` (448×288).
- **Sauvegarde v14** : `quests.boulangerie` et `quests.glacier` (migration
  additive v13 -> v14, sanitizer). /debug : deux sections de quête, deux
  scénarios, téléportations.
- Tests : `scripts/smoke_commerces.mjs` ; `smoke_audun_soller`,
  `smoke_maison_objets`, `smoke_moselle` mis à jour (version 14, 10 points
  d'apparition à Sóller).

### 2026-10-10 — branche `claude/maison-objets` : installer les six objets légendaires dans la maison de la Moselle

- **Fonctionnalité** : DST de math (chambre du couple), terrine et paëlla
  (îlot de la cuisine du salon), veste (mur d'entrée du salon), PC (PC portable
  gris du bureau), plant de tomate cerise (carré de tomates du potager).
  Silhouette noire + « ? » tant que non posé ; tap avec l'objet dans le Sac :
  fondu au noir (jamais deux fondus) puis objet posé et retiré du Sac ; objet
  posé tapable (réplique courte, `TODO(narrative)`). Placeholders, icônes `item_*`
  utilisées comme sprite si livrées. Tous les emplacements sont des cases déjà
  solides. `src/game/world/MaisonObjets.ts`, `Game.ts::tapMaisonObjet` /
  `drawMaisonObjets`.
- **Sauvegarde v13** : champ `maisonObjets` (migration v12 -> v13, sanitizer :
  un objet posé n'est jamais dans le Sac). Les tests « a-t-il l'objet »
  (déblocages de Normandie, tables et rayons repris, veste) passent par
  `Game.hasItem` (Sac OU posé).
- **/debug** : interrupteurs « Objets posés » et deux scénarios « Maison ».
- Test de fumée : `scripts/smoke_maison_objets.mjs`.
### 2026-10-10 — branche `claude/hotel-paella` : l'Hôtel de Port de Sóller s'ouvre avec la paëlla

- `Soller.ts` : la porte de l'Hôtel est posée en `Tile.DoorClosed` (solide,
  **aucun message**, pas de dialogue « Porte fermée ») ; `unlockHotel()`
  (idempotente) la bascule en `Tile.DoorHotel`. `Game.ts` l'appelle dès que
  `paella_poulet > 0`, au chargement de la sauvegarde et au ramassage de la
  paëlla (comme la terrine pour le Rotomagus). Le Restaurant reste ouvert.
- Ordre de « Cap sur Majorque » inchangé : restaurant (paëlla) → hôtel →
  chambre 44 → Bébé-Poulpette. Une sauvegarde déjà dans l'hôtel ou la
  chambre 44 sans paëlla n'est pas bloquée (la sortie est une tuile `Exit`).
- `/debug` : les scénarios à l'hôtel, en chambre 44 ou après donnent la
  paëlla ; les téléportations vers l'hôtel et la chambre 44 aussi ;
  `syncCapMajorque` la donne dès l'étape 2.
- Carte peinte : `soller.lua` pose `DoorClosed` (comme la Normandie pour le
  Rotomagus), `grille_soller.json` régénérée ; PNG inchangés.
- Tests : `smoke_audun_soller`, `smoke_carte_soller`, `smoke_moselle`,
  `smoke_pnj_audun_soller` (porte fermée et muette sans paëlla, ouverte avec,
  au ramassage et au rechargement ; restaurant accessible sans paëlla).
- **Hauts-fonds à Port de Sóller** : `Soller.ts` appelle
  `addShallowShoreline(2)` en dernier : l'eau à 2 cases ou moins du sable
  devient `Tile.Shallow` (praticable, ×0,72, ~90 cases), l'eau au large reste
  `Tile.Water` solide. Les Méduses (`leavesWater`) restent en eau profonde ;
  `SOLLER_MONSTER_SPAWNS` inchangé. `soller.lua` applique la même règle dans
  son contrôle de grille (`grille_soller.json` régénérée), `map_soller.png`
  inchangé. Tests : `smoke_audun_soller` (bande, solidité, atteignabilité,
  spawns), `smoke_carte_soller` (marche dans les hauts-fonds jusqu'à l'eau
  profonde).
- Aucun changement de format de sauvegarde (`SAVE_VERSION` inchangé).

### 2026-10-10 — branche `claude/avant-plan` : avant-plan 2.5D (moteur)

- `src/game/render/AvantPlan.ts` : pièces d'avant-plan (haut des arbres, toits) lues dans `map_X_avant.png` + `map_X_avant.json`, dessinées après les entités, en coordonnées monde entières, culling par la caméra, tableaux à plat sans allocation par image. Atlas chargé à la demande à l'entrée de la carte et lâché à sa sortie ; absent, non déclaré dans `assets.json` ou invalide = rendu inchangé, aucune requête.
- Les « ! » des PNJ, barres de vie des monstres et zone d'attaque sont différés derrière l'avant-plan (`drawOverlay`) pour rester visibles.
- Audun-le-Tiche : `map_audun_avant` déclaré dans `public/assets/assets.json`. Test : `scripts/smoke_avant_plan.mjs`.

### 2026-10-09 — branche `claude/textes-par-carte` : tous les textes du jeu rangés par carte (refactor pur)

- **Nouveau dossier `src/game/text/`** : un fichier par carte (`guilis`,
  `dodo`, `normandie`, `luxembourg`, `dlr`, `audun`, `soller`, `moselle`) plus
  `quetes`, `objets`, `monstres`, `carteMonde` et `interface`, réexportés par
  `index.ts`. Chaque fichier : en-tête (carte concernée), sections par lieu et
  par personnage, pensées de Poulpette distinguées des PNJ, un commentaire
  « Quand : … » au-dessus de chaque texte, variantes côte à côte, dans l'ordre
  de l'histoire. Les textes dynamiques (compteurs, noms) sont de petites
  fonctions (`hintCatsKilled`, `christofReminder`…).
- **Le code de jeu ne contient plus de phrase** : `Game.ts` perd ses ~470
  lignes de constantes de dialogue et tous ses `showHint`/`dialogue.show` en
  dur ; `InventoryPanel` (quêtes, Sac, fiche de Poulpette), `WorldMapPanel`
  (fiches des destinations), `HousePanel`, `DialogueBox`, `items.ts`, `stats.ts`,
  `Monster.ts` et les cartes (`displayName`, noms de bâtiments) importent
  leurs textes. Refactor pur : mêmes textes (comparés chaîne à chaîne avant /
  après), mêmes ids et clés de sauvegarde, `SAVE_VERSION` inchangé.
- **`src/game/text/LISEZ-MOI.md`** : guide pour réécrire un dialogue sans
  casser le jeu (où trouver quoi, règles, comment tester).
- **`scripts/verif_textes.mjs`** : contrôle statique (aucune réplique de plus
  de 120 caractères hors phrases anciennes connues, aucune phrase en dur hors
  du dossier). `smoke_moselle.mjs` et `smoke_interface.mjs` lisent désormais
  `src/game/text/` au lieu de `Game.ts`.

### 2026-10-09 — branche `claude/moselle-final-assets` : derniers assets de la Moselle (Aseprite)

- **chatChoux et Choupisson** (`npc_chatchoux`, `npc_choupisson`, natif
  192×288 affiché 64×96) : portraits chibi d'après une photo d'été de
  l'utilisateur et de sa compagne, variante choisie par l'utilisateur parmi
  quatre propositions. Elle : chignon bas, mèches échappées, collier doré,
  grand sourire et yeux rieurs, robe d'été à imprimé de feuilles-éventails, sac
  rond rouge en bandoulière. Lui : épis bruns, barbe de trois jours très
  légère, sourire en coin, t-shirt dip-dye orange→noir (bandes tramées), jean
  sombre. Attente : respiration, expression de référence sur les 4 frames ; ils
  se tiennent la main d'une case à l'autre du salon. Les tests comptent
  désormais #c3d1db (robe) et #e89a32 (t-shirt) au lieu des teintes des
  placeholders, bannies des cartes de la maison ; « ! » de chatChoux abaissé à
  45 (`Npc.ts`). Test : `scripts/smoke_pnj_moselle.mjs`.
- **Carte du monde** : `map_marker_moselle` (la maison crème aux fenêtres
  allumées, un cœur, la rivière ; vignette verte #8fbf6a de l'ancienne
  pastille) ; `world_map_bg` gagne une clairière sous l'ancre (580, 372), le
  chemin depuis Luxembourg-Ville sous le trait du bus et la Moselle avec deux
  ponts. `smoke_carte_monde.mjs` vérifie le marqueur, sa frame verrouillée et
  son nom entier à l'écran.
- **Salle de bain** (`map_salle_de_bain` 384×288) : marbre crème à joints de
  laiton, zellige turquoise, baignoire pleine de mousse (bateau en papier),
  deux vasques et miroirs (un trait de doigt dans la buée), douche à galets et
  étoile de mer.
- **Jardin** (`map_jardin_moselle` 1024×768) : haie fleurie, façade arrière et
  porte-fenêtre, terrasse de travertin, cuisine d'extérieur et four à pizza,
  table et chaises dépareillées (et la place de Poulpette), potager (les quatre
  teintes comptées par `smoke_moselle.mjs`, sur leurs seuls carrés), pommier à
  pomme dorée, balançoire, cerf-volant, trampoline et sa chaussette.
- **Extérieur** (`map_moselle` 2304×1664, la plus grande carte) : prairie
  dorée, rivière claire et son pont, gués, canards, dix maisons voisines toutes
  différentes (sans porte), LA maison crème à volets turquoise et cinq fenêtres
  allumées, Captur et 208, 70 arbres fruitiers et saules, portillon fermé, rond
  de gravier vide sur la case du bus. Grille recalculée comme `Moselle.ts`
  (`dump_map.ts moselle`). Test : `scripts/smoke_carte_moselle.mjs`.
- Outils : `interieur.lua` connaît les tuiles de la salle de bain et du jardin ;
  `dump_map.ts` exporte `moselle`.
- Code moteur : aucun changement (commentaires de `Sprites.ts` et de
  `WorldMapPanel.ts` seulement).

### 2026-10-09 — branche `claude/moselle-interieurs-assets` : six pièces de la maison de la Moselle peintes avec Aseprite

- **Cartes peintes** (d'après le brief de décor du narrative-designer) :
  `map_salon_moselle` 768×512 (cuisine ouverte, étagère à souvenirs en trois
  époques, photo sépia avec une petite pieuvre, paillasson « MOIEN »),
  `map_couloir_moselle` 704×192 (frise de paysages du voyage, cinq portes
  entrouvertes et leurs lueurs, sixième cadre vide), `map_chambre_couple`
  576×384 (photos partout, lit king size bas, coin de Bébé-Poulpette et valise
  « 44 »), `map_chambre_poulpette` 448×320 (sol en mer calme, nautile, hublot,
  cadeaux d'étape), `map_deuxieme_chambre` 448×320 (lit-nid, trois réveils, sac
  bouclé) et `map_bureau_moselle` 448×320 (tour noire à LED, portable gris,
  mini Kehrbot en veille).
- **Outillage** : `interieur.lua` reconnaît les tuiles de la maison
  (`DoorRoom`, `KitchenUnit`, `SeaRug`) et gagne des briques réutilisables
  (parquet à lames, murs à cimaise, fenêtres, cadres photo, silhouettes de
  couple, guirlandes, plantes suspendues, portes du mur du haut, escaliers,
  tapis, lumières colorées au sol) ; `maison_moselle.lua` (palette et
  souvenirs communs) ; `dump_map.ts` exporte les pièces de la Moselle avec les
  points d'arrivée de leurs liaisons. Les autres intérieurs se reconstruisent
  à l'identique.
- **Test** : `scripts/smoke_interieurs_moselle.mjs` (tailles, mode peint, PNJ
  lisibles et tapables, collisions, lits praticables, escaliers, portes).
- Code moteur : aucun changement (commentaire de `Sprites.ts` seulement).
### 2026-10-08 — branche `claude/potager` : potager du jardin, pont sur la rivière, voitures tapables (Moselle, placeholders)

- **Potager** dans le jardin de chatChoux et Choupisson (`jardinMoselle`) :
  enclos de 7×7 cases (x 16-22, y 5-11), clôture basse (22 tuiles) ouverte à
  deux entrées (ouest (16, 8), sud (19, 11)), deux allées de terre battue en
  croix, quatre carrés surélevés de 2×2 solides (tomates (17-18, 6-7),
  salades (20-21, 6-7), carottes (17-18, 9-10), haricots (20-21, 9-10)),
  brouette (15, 10) et arrosoir (21, 12). Décor d'ambiance : rien à ramasser,
  pas de quête, rien en sauvegarde (pas de `SAVE_VERSION`). Sept tuiles
  ajoutées en fin d'enum : `GardenFence` (95), `VegTomato`, `VegSalad`,
  `VegCarrot`, `VegBeans`, `Wheelbarrow`, `WateringCan` (101), rendues par
  `Game.drawPotagerTile` sans allocation. Le potager est à peindre dans
  `map_jardin_moselle` (voir ROADMAP.md).
- **Pont de bois** sur la rivière de la carte extérieure : `Tile.Bridge`
  (102), 4×2 cases aux cases x 30-33, y 26-27, praticable et sans le
  ralentissement de `Shallow`, avec rambardes dessinées (non solides). Le
  reste de la rivière reste franchissable à gué, en ralentissant. `Moselle.ts`
  exporte `MOSELLE_BRIDGE`.
- **Voitures tapables** (la décision « décor non tapable » est levée) :
  Renault Captur (46-47, 29) et Peugeot 208 (53-54, 29), toujours solides ;
  zone de tap = voiture + 0,5 tuile, Poulpette à moins d'une tuile de la zone,
  points d'appui (46, 28) et (53, 28), premier tap = texte complet, retap =
  variante courte, suivi en mémoire (`MOSELLE_CAR_TAPS`,
  `Game.tapMoselleCar`), rien en sauvegarde.
- `scripts/smoke_moselle.mjs` étendu (potager, pont, gué hors pont, voitures,
  sauvegarde inchangée, textes copiés de GAME_DESIGN.md). GAME_DESIGN.md et
  ROADMAP.md mis à jour.

### 2026-10-03 — branche `claude/moselle` : la dernière carte, « Est de la Moselle frontalière » (fin du jeu), en placeholders

- **Neuf cartes** : `moselle` (72×52 : herbe, fleurs, arbres fruitiers, rivière
  peu profonde qui ralentit sans jamais bloquer, dix maisons décoratives sans
  porte, la maison de chatChoux et Choupisson avec sa porte au centre du mur sud
  (50, 26), Renault Captur grise et Peugeot 208 anthracite devant, décor non
  tapable), `salonMoselle` 24×16, `jardinMoselle` 32×24, `couloirMoselle` 22×6,
  `chambreCouple` 18×12, `chambrePoulpette`, `deuxiemeChambre`, `bureauMoselle`
  14×10, `salleDeBain` 12×9. Aucun monstre, aucun objet, aucune porte
  verrouillée. Classes `Moselle.ts` et `MoselleInterieurs.ts`, onze nouvelles
  tuiles (`DoorMoselle`, `DoorRoom`, `HouseMoselle`, `KitchenUnit`, `Bathtub`,
  `Shower`, `SeaRug`, `Trampoline`, `DirtPath`, `CarGrey`, `CarAnthracite`).
- **Liaisons déclarées par carte** (`GameMap.links`, `MapLink`) : porte d'entrée
  <-> salon, salon <-> jardin (porte-fenêtre ; le jardin n'a aucune liaison avec
  l'extérieur), salon <-> couloir (escalier), couloir -> cinq pièces, chaque
  pièce ressort sur le couloir, juste sous sa porte.
- **Arrivée** : le fondu de Bébé-Poulpette (chambre 44) enchaîne sur la Moselle
  (case (6, 26)) au lieu de l'écran « À suivre… » provisoire (`FIN_PROVISOIRE`
  supprimé) ; il pose « Cap sur Majorque » terminée et démarre « Cap sur la
  Moselle » dans la même sauvegarde.
- **PNJ** : chatChoux et Choupisson (salon, côte à côte, la même scène pour l'un
  ou l'autre), Bébé-Poulpette (chambre du couple), Petit-Choupisson (deuxième
  chambre) ; Petit-Choupisson disparaît de Belval dès `capMajorque.step >= 5`.
  Dialogues copiés tels quels de GAME_DESIGN.md.
- **Fin du jeu** : à la fin des trois échanges du salon, « Cap sur la Moselle »
  terminée (étape 2), écran plein écran « Fin » (fondu au noir, tap accepté après
  3 s), `saveNow()`, puis Poulpette reste libre dans le salon avec des répliques
  de boucle. Seule la scène du salon déclenche la fin (voir Bébé-Poulpette et
  Petit-Choupisson est facultatif). Pas rejoué à la reprise d'une sauvegarde.
  Cinématique de fin : v2, hors périmètre.
- **Retour** : l'arrêt de bus de la Moselle (case (8, 42)) n'est posé qu'une fois
  la fin vue (`Moselle.unlockBus`, aussi au chargement) ; carte du monde :
  destination `moselle` (`revealOnly`, ancre (580, 372), `map_marker_moselle`
  placeholder), visible dès l'arrivée mais verrouillée (`WorldMapPanel.revealed`),
  joignable après la fin ; l'arrivée par la carte du monde se fait au pied de
  l'arrêt, sans rejouer l'arrivée ni la quête.
- **Sauvegarde** : `SAVE_VERSION` 11 -> 12, `capMoselle: { stage, step: 0 | 1 | 2 }`
  (migration par défaut, `sanitizeCapMoselle`) ; validation de `currentMap` par
  un ensemble de cartes connues. Quête « Cap sur la Moselle » dans le Sac ;
  page `/debug` (quête, scénarios « Arrivée en Moselle », « Devant chatChoux et
  Choupisson », « Fin vue », téléports, cartes).
- **Assets** : planches déclarées dans `Sprites.ts` mais non livrées (9 cartes
  peintes, `npc_chatchoux`, `npc_choupisson`, `map_marker_moselle`), repli
  placeholder ; rien dans `assets-src/`.
- **Tests** : `scripts/smoke_moselle.mjs` (grilles, liaisons, atteignabilité,
  dialogues, migration, parcours complet jusqu'à l'écran « Fin » et au voyage de
  retour) ; `smoke_audun_soller`, `smoke_carte_monde` (8 destinations, Moselle
  verrouillée avant la fin), `smoke_dlr`, `smoke_dlr_decor` et `smoke_luxembourg`
  mis à jour pour la v12.

### 2026-10-03 — branche `claude/histoire-moselle` : la dernière carte (Est de la Moselle frontalière) écrite dans les docs

- **Docs uniquement, aucun code, aucun asset, aucune sauvegarde touchés.**
  `GAME_DESIGN.md` intègre la section du brouillon « Est de la Moselle
  frontalière » : histoire (fin du jeu), fiches de chatChoux et Choupisson (PNJ
  du grand salon, humains), Bébé-Poulpette (chambre du couple) et
  Petit-Choupisson (deuxième chambre, disparaît de Belval), carte extérieure
  72×52 et maison à huit pièces (salon 24×16, jardin 32×24, couloir 22×6,
  chambre du couple 18×12, chambre de Poulpette, deuxième chambre et bureau
  14×10, salle de bain 12×9), aucun monstre ni objet, voitures (Renault Captur,
  Peugeot 208), liaisons et diagramme, quête « Cap sur la Moselle »
  (nom validé), écran de fin « Fin » (cinématique de fin prévue en v2,
  hors périmètre), spécification d'implémentation, noms figés. Décidé par
  l'utilisateur : retour possible après la fin (arrêt de bus actif seulement
  après la fin + marqueur `map_marker_moselle` sur la carte du monde), sortie
  par la porte d'entrée du salon, jardin sans sortie extérieure, rivière en
  eau peu profonde, PC avec Minecraft non lié au PC portable gris, veste de
  Choupisson gardée dans le Sac. Les anciens statuts « écrite, pas implémentée »
  d'Audun-le-Tiche, de Port de Sóller et de la Paëlla sont corrigés.
- Les dialogues de la scène finale ne sont pas dans le brouillon : écrits par le
  narrative-designer et **validés par l'utilisateur** (section 6 ; relecture
  possible après le déploiement en staging). Dernières décisions : voitures
  Renault Captur grise et Peugeot 208 anthracite (décor non tapable), nom de
  quête « Cap sur la Moselle », ids et positions validés, fin déclenchée par
  la seule discussion du salon, anciennes sauvegardes de test ignorées : plus
  aucune question ouverte.
- `ROADMAP.md` : section « Est de la Moselle frontalière » (checklist de
  développement et d'assets). Contrainte : l'agent `pixel-artist` demande
  d'abord une photo de chatChoux et Choupisson à l'utilisateur et les dessine
  **en dernier**.
- `brouillon-histoire.md` : le curseur `> curseur narrative-designer` est
  déplacé (fin du fichier) et la ligne de fin devient « un écran « Fin ».
  (Une cinématique de fin est prévue dans une v2.) » (autorisé par
  l'utilisateur).

### 2026-10-03 — branche `claude/airbnb-sans-chats` : plus de chats dans l'AirBnb humide

- **`map_airbnb_humide.png`** (Aseprite, `assets-src/cartes/airbnb_humide/airbnb_humide.lua`) :
  les motifs de chat sont retirés (chatChoux n'est plus une chouette) : affiche
  de chat → affiche de montagne, tête de chat dans la buée → smiley, chaussons
  à oreilles de chat → mules de feutre bleu, tasse au chat → tasse à pois
  rouges. Composition, grille et collisions inchangées (448×288).

### 2026-10-03 — branche `claude/chatchoux-humains` : chatChoux et Choupisson sont des humains

- Décision de l'utilisateur : chatChoux (une femme, prénom « Anaelle » cité par Christof) et Choupisson (un homme) sont des humains en couple, plus une chouette et un hérisson. `GAME_DESIGN.md` corrigé (histoire, fiches, noms figés) ; dialogue du Propriétaire d'Audun-le-Tiche reformulé (`Game.ts`) ; `smoke_audun_soller.mjs` et `smoke_pnj_audun_soller.mjs` mis à jour. Aucun id, asset ni format de sauvegarde touché. Inchangés : Petite chouette qui chante, Petit-Choupisson (reste un petit hérisson, ami de Poulpette et de Choupisson : la comparaison « plus petit que Choupisson » est retirée de `GAME_DESIGN.md` et du commentaire de `petit_choupisson.lua`).

### 2026-10-03 — branche `feature/est-moselle-maison` : retrait de l'objet Coquillage

- L'objet **Coquillage** est retiré du jeu : les monstres ne laissent plus de
  butin (`rollLoot` supprimé), les bancs d'huîtres des Guilis disparaissent
  (`oysterSpots`, nœud `huitre`), la quête « Bienvenue chez les Guilis » ne
  demande plus que 3 Chats (2 Beignets + 20 XP inchangés), « Cap sur l'île du
  Dodo » ne donne plus que 10 XP.
- Sprites `item_coquillage` et `node_huitre` retirés de `Sprites.ts`, de
  `assets.json` et de `public/assets/` (sources conservées dans `assets-src/`).
- Coût de l'amélioration de la maison (désactivée) : cassonade seule.
- Sauvegarde : pas de bump de `SAVE_VERSION` — `WelcomeQuest.shells` reste dans
  le format (ignoré), et le Coquillage des sauvegardes existantes est écarté par
  `sanitize` (objet inconnu).

### 2026-10-03 — branche `claude/monstres-audun-soller-assets` : décors tapables de DLR peints

- **`map_dlr.png`** (Aseprite, `assets-src/cartes/dlr/dlr.lua`) : l'antenne-relais
  (grande parabole grise tournée vers le ciel sur un mât en treillis, tuile
  (11, 8)), l'abri à vélos (toit sur poteaux, quatre vélos identiques, lecteur
  de badge à diode verte, tuiles (9..11, 20)) et la borne de recharge (colonne,
  écran, éclair, gros câble qui pend et traîne dans l'herbe, place de recharge
  peinte sur la chaussée, tuile (5, 10)) sont peints dans leur zone tapable,
  conformes aux dialogues. Cases praticables, grille inchangée, aucun code moteur
  touché. Chaque décor a une teinte propre, contrôlée au build (dans sa zone,
  nulle part ailleurs).
- `scripts/smoke_dlr_decor.mjs` : vérifie ces teintes dans les zones de
  `map_dlr.png`, que les zones ne sont plus du fond nu, et que chaque décor est
  visible en jeu au point d'appui.

### 2026-10-03 — branche `claude/monstres-audun-soller-assets` : petites corrections (carte du monde, test DLR, « ! » de Bébé-Poulpette)

- **Marqueur DLR de la carte du monde** : déjà corrigé en amont (PR #55,
  ancre DLR (637, 288), dans la zone sûre x 176–784) ; vérifié par capture à
  915×412, densité 2,625 : marqueur, nom et fiche entièrement visibles, tap
  qui sélectionne.
- **`smoke_dlr.mjs` (section F) et `smoke_dlr_assets.mjs`** : cause = le test,
  pas le jeu. Sur une machine lente, `Game.start()` ramène la densité du
  canvas de 2,625 à 2 (repli de performance voulu) ; le zoom entier passe de
  3/2,625 à 3/2 px CSS par unité et les ancres des marqueurs, calculées une
  fois pour 2,625, tombent à côté. Reproduit avec `docker --cpus=0.4`. Les
  tests relisent désormais la densité effective (`calibre()`).
- **« ! » de Bébé-Poulpette** : `NPC_MARKER.bebe_poulpette` 28 → 21 (tête
  mesurée sur la planche : 19 à 21 unités au-dessus du centre).
- **Carte du monde, tap de Port de Sóller** : sur écran étroit (< ~830 px à
  412 de haut, à densité de repli 2, zoom 3/2), l'ancre de Sóller tombe dans la
  zone du bouton fermer, que `WorldMapPanel.handleTap` testait avant les
  marqueurs : un tap sur Sóller fermait la carte. Dans le recouvrement, le plus
  proche des deux centres l'emporte (`closeWins`). Test : `smoke_carte_monde.mjs`
  partie 4 (800×400, densité 2 ; échoue avec l'ancien `handleTap`). Calibrage
  des ancres mutualisé dans `scripts/carte_monde_ancres.mjs`.
- **Décors tapables de DLR** : audit sur `map_dlr.png`, voir ROADMAP (antenne,
  vélos et borne n'ont rien de peint dessous ; à dessiner par le pixel-artist).

### 2026-10-03 — branche `claude/monstres-audun-soller-assets` : cartes peintes de Port de Sóller

- **Quatre cartes peintes avec Aseprite** (1 pixel = 1 unité, grilles
  contrôlées contre le jeu) : `map_soller` 1920×1408 (baie turquoise qui suit
  exactement les cases d'eau, barques, bouées, plage et parasols, promenade à
  frise de vagues, palmiers en pots, rails du tram, rose des vents, façades
  majorquines, terrasses, Hôtel et Restaurant), `map_hotel_soller` 512×352
  (une seule porte ouvrante, la 44), `map_chambre44` 320×224,
  `map_restaurant_paella` 512×352. Scripts dans `assets-src/cartes/<carte>/`,
  `dump_map.ts` exporte les quatre grilles, `interieur.lua` connaît les tuiles
  de Sóller et refuse les teintes réservées (`forbid`).
- **Code** : déclarations dans `Sprites.ts` (quatre cartes, `prop_paella`
  32×22) et `Game.ts::MAP_BACKGROUNDS` ; la paëlla de poulet est posée par
  `drawPaintedMapOverlays` sur la table du restaurant tant qu'elle n'est pas
  dans le Sac (`PAELLA_PROP_DY`, aucune allocation, repli inchangé).
- Test de fumée : `scripts/smoke_carte_soller.mjs` (tailles, teintes réservées,
  mode peint, Méduse, Touriste, Bébé-Poulpette et Serveuse visibles,
  collisions et portes à la marche, porte fermée du hall, arrêt de bus,
  paëlla posée puis absente une fois prise).

### 2026-10-02 — branche `claude/monstres-audun-soller-assets` : cartes peintes d'Audun-le-Tiche

- **Quatre cartes peintes avec Aseprite** (1 pixel = 1 unité, grilles
  contrôlées contre le jeu) : `map_audun` 1536×1152, `map_hall_immeuble`
  384×256, `map_dernier_appartement` 448×288, `map_carrefour` 576×384.
  Scripts dans `assets-src/cartes/<carte>/`, `dump_map.ts` exporte les quatre
  grilles, `interieur.lua` connaît les tuiles d'Audun.
- **Code** : déclarations dans `Sprites.ts` (quatre cartes, `prop_plant_tomate`)
  et `Game.ts::MAP_BACKGROUNDS` ; le plant de tomate cerise est posé par
  `drawPaintedMapOverlays` sur l'étagère du Carrefour tant qu'il n'est pas
  dans le Sac (`PLANT_TOMATE_PROP_DY`, aucune allocation, repli inchangé).
- Test de fumée : `scripts/smoke_carte_audun.mjs` (tailles, mode peint, collisions
  et portes à la marche, arrêt de bus, taps des boîtes aux lettres et de
  l'ascenseur, plant posé puis disparu une fois pris).

### 2026-10-02 — branche `claude/monstres-audun-soller-assets` : PNJ et icônes du Sac d'Audun-le-Tiche et de Port de Sóller dessinés

- **PNJ dessinés avec Aseprite** : Propriétaire et Serveuse (natif 192×288,
  affichés 64×96, attente animée), Bébé-Poulpette (construite comme Poulpette
  à 1 pixel par unité, posée en blocs 3×3 : natif 192×192, affichée 64×64).
- **Icônes du Sac** (natif 68×68, 26 px CSS) : clé de la boîte aux lettres,
  lettre de l'hôtel, plant de tomate cerise et paëlla de poulet (légendaires,
  trois étincelles).
- Teintes de base des placeholders reprises ; commentaires de `Sprites.ts`
  mis à jour (aucune ligne de code moteur modifiée).
- Tests de fumée : `scripts/smoke_pnj_audun_soller.mjs` (planches, ligne des
  pieds, PNJ dessinés et animés dans leurs intérieurs, tap = dialogue) et
  `scripts/smoke_sac_audun_soller.mjs` (planches, contour, étincelles, icônes
  dans le Sac, tap sur la lettre = relecture).

### 2026-10-02 — branche `claude/monstres-audun-soller-assets` : monstres d'Audun-le-Tiche et de Port de Sóller dessinés

- **Droguée, Guêpe de mirabelle, Méduse et Touriste dessinés avec Aseprite**
  (créations originales, natif 144×144 affiché 48×48, 4 frames) :
  `assets-src/monstres/<nom>/<nom>.lua` → `monster_<nom>.pxs`, livrés dans
  `public/assets/`, provenance dans `assets.json`. Aucune ligne de code moteur
  modifiée (les planches étaient déjà déclarées dans `Sprites.ts`).
- Teintes de base des placeholders reprises (peau #e8dcc0 et yeux #d62828 de
  la Droguée, jaune #e8b92b de la Guêpe, mauve #c8a8e8 de la Méduse, chemise
  #7fb4d9 du Touriste) : `smoke_audun_soller.mjs` passe toujours.
- Contrôle des sprites sur fonds unis (Audun et Sóller sont encore rendus par
  tuiles) : `assets-src/monstres/controle_fonds.lua`.
- Test de fumée : `scripts/smoke_monstres_audun_soller.mjs` (planches, bords,
  transparence, teintes dans le décor, animation, Méduse dans l'eau, yeux et
  volutes de la Droguée, télégraphe de la Guêpe et du Touriste mesuré contre
  la taille en patrouille).

### 2026-10-01 — branche `claude/dlr-decor` : 4 décors tapables à DLR

- **La soufflerie, l'antenne-relais, l'abri à vélos et la borne de recharge** :
  un tap près du décor ouvre une boîte de dialogue d'ambiance (aucune quête,
  aucun objet). Premier tap : texte complet ; retaps : variante courte, suivie
  **en mémoire** pour la session (`Game.dlrDecorSeen`), rien dans la sauvegarde
  (pas de `firstTime`, pas de changement de `SAVE_VERSION`).
- Zones de tap dans `Dlr.ts::DLR_DECORS`, textes dans
  `Game.ts::DLR_DECOR_TEXT`, tap géré par `Game.ts::tapDlrDecor` (tap dans la
  zone, Poulpette à moins d'une tuile). Aucune tuile ajoutée : la grille reste
  celle de la carte peinte. Repères placeholder dessinés seulement hors carte
  peinte. Aucun asset touché.
- Test de fumée : `scripts/smoke_dlr_decor.mjs` (grille identique à
  `grille_dlr.json`, atteignabilité BFS, hors points d'apparition et voies de
  charge, marche au joystick, titres et répliques, retap, tap hors zone ou
  trop loin, sauvegarde inchangée, rechargement).

### 2026-10-01 — branche `ccr-1b5dbd04-6x4gf1` : Audun-le-Tiche et Port de Sóller implémentés

- **Audun-le-Tiche et Port de Sóller, sixième et septième cartes, jouables en
  placeholders** : `Audun.ts` (48×36) et `Soller.ts` (60×44) ; intérieurs
  `ImmeubleAudunInterior` (entrée de l'immeuble : boîtes aux lettres, ascenseur
  en panne, escalier), `DernierAppartementInterior` (étage), `CarrefourInterior`, `HotelSollerInterior`,
  `Chambre44Interior`, `RestaurantPaellaInterior` ; 19 nouvelles tuiles (dont `ElevatorDoor` et `DoorStairs` de l'entrée de l'immeuble).
- **Monstres** Droguée, Guêpe de mirabelle, Méduse (aquatique :
  `MonsterKindDef.aquatic`, `GameMap.leavesWater`) et Touriste
  (`CHARGER_CONFIG.chargeDamage`) ; **PNJ** Propriétaire, Bébé-Poulpette
  (disparaît dès `capMajorque.step >= 4`) et Serveuse ; **objets**
  `cle_boite_aux_lettres`, `lettre_hotel_soller` (relisible depuis le Sac),
  `plant_tomate_cerise`, `paella_poulet`.
- **Quêtes suivies** « Cap sur Audun-le-Tiche » et « Cap sur Majorque »,
  dialogues finaux de `GAME_DESIGN.md` (≤120 caractères). La dernière carte
  « Est de la Moselle frontalière » n'existe pas : le fondu de la chambre 44
  ramène devant l'hôtel avec un écran de fin provisoire « À suivre… ».
- **Sauvegarde v11** : `quests.capAudun` et `quests.capMajorque`, migration
  10 → 11 (`sanitizeCapAudun`, `sanitizeCapMajorque`) ; clé et lettre redonnées
  au chargement selon l'étape ; déblocages de la carte du monde dérivés.
- **Carte du monde et bus** : chaîne Normandie > Luxembourg > DLR > Audun >
  Sóller (`busFrom`, `from`), marqueurs `map_marker_audun`/`map_marker_soller`
  (repli pastille). `AUDUN_ENABLED` supprimé : le bus de DLR mène à Audun.
  « Cap sur DLR » passe à `done` à la première arrivée à Audun-le-Tiche.
- `/debug` : cartes, téléports, scénarios (arrivée à Audun, clé, lettre lue,
  Port de Sóller, devant Bébé-Poulpette) et formulaires des deux quêtes.
  Test : `scripts/smoke_audun_soller.mjs` ; `smoke_dlr.mjs` mis à jour (v11,
  bus vers Audun ouvert).

### 2026-09-30 — branche `claude/dlr-assets` : monstres, Christof, icônes et marqueur de DLR en pixel art

- **Kehrbot** (`monster_kehrbot`) et **Chariot fou** (`monster_chariot_fou`)
  dessinés avec Aseprite, natif 144×144 affiché 48×48, créations originales :
  aspirobot gris clair à anneau vert menthe, visière à deux yeux de diodes et
  brosses orange qui tournent ; navette d'essai jaune sans conducteur (toit
  « TEST », lidar, gyrophare qui clignote en charge, gros phares ronds,
  pare-chocs rayé), frame 1 garée que le moteur agrandit au télégraphe.
- **Christof** (`npc_christof`, 192×288 → 64×96) : ingénieur jovial, cheveux
  blonds en épis, lunettes rondes, blouse de labo ouverte, tablette (tête du
  Kehrbot à l'écran), il fait « hello » en attendant.
- Icônes du Sac : **clé de l'AirBnb humide** (`item_cle_airbnb`, clé moderne
  en laiton, porte-clé vert-de-gris à goutte d'eau, teintes de
  `prop_pique_nique_cle` ; distincte de la vieille clé à anneau et porte-clé
  rose de l'appartement miteux) et **PC avec Minecraft** (`item_pc_minecraft`,
  légendaire à étincelles dorées, tour à LED et écran à monde de cubes, comme
  `prop_bureau_pc`), natif 68×68.
- **Marqueur DLR** de la carte du monde (`map_marker_dlr`) : le labo de béton
  et un engrenage orange ; `marqueurs.lua` accepte `only=<sprite>` pour ne pas
  réécrire les marqueurs déjà livrés.
- Test de fumée `scripts/smoke_dlr_assets.mjs` ; `smoke_dlr.mjs` repère le
  marqueur DLR par son médaillon crème (plus la pastille grise).

### 2026-09-30 — branche `claude/dlr-assets` : intérieurs de DLR en pixel art

- **Laboratoire mécatronique** (`map_labo_mecatronique`, 640×416) et
  **AirBnb humide** (`map_airbnb_humide`, 448×288) dessinés avec Aseprite,
  grilles contrôlées contre le jeu (`dump_map.ts` gagne `laboMecatronique` et
  `airbnbHumide`, `interieur.lua` connaît les tuiles de DLR).
- **PC avec Minecraft sur le bureau** : sprite `prop_bureau_pc` (38×32) posé
  par le moteur sur le bureau peint vide tant que `pc_minecraft` n'est pas
  dans le Sac (`Game.ts::drawPaintedMapOverlays`, `PC_DESK_PROP_DY`), rien à
  sauvegarder. Test de fumée : `scripts/smoke_interieurs_dlr.mjs`.

### 2026-09-30 — branche `claude/dlr-assets` : carte extérieure de DLR en pixel art

- **`map_dlr`** (1920×1408) dessinée avec Aseprite
  (`assets-src/cartes/dlr/dlr.lua`), création originale : route à l'ouest
  (marquages, passages piétons, stationnement, barrières levantes), piste
  cyclable rouge, pelouses tondues et bandes fleuries, parvis du labo,
  bâtiments de béton brut sans porte ni écriture (toits végétalisés, sheds,
  panneaux solaires, gaine de soufflerie), **Laboratoire mécatronique**
  (baies vitrées, brise-soleil, auvent, enseigne « LABO MÉCATRONIQUE »),
  **AirBnb humide** (tuiles moussues, gouttière qui déborde, remontées
  d'humidité, volets gonflés, flaques), quai de l'arrêt de bus, haies de
  thuyas en pourtour. Grille contrôlée contre le jeu (`dump_map.ts` gagne
  `dlr`, `grille_dlr.json`).
- **Clé sur la table de pique-nique** : la table est peinte vide, le moteur
  pose `prop_pique_nique_cle` (28×22) sur le plateau tant que `cle_airbnb`
  n'est pas dans le Sac (`Game.ts::drawPaintedMapOverlays`,
  `PICNIC_KEY_PROP_DY`), rien à sauvegarder. Test de fumée :
  `scripts/smoke_carte_dlr.mjs`.

### 2026-09-30 — branche `claude/dlr` : DLR (Allemagne) implémentée

- **DLR, cinquième carte, jouable en placeholders** : `Dlr.ts` (60×44, route
  à l'ouest `Tile.Road`, labo, AirBnb humide, table de pique-nique, arrêt de
  bus), intérieurs `LaboMecatroniqueInterior` (20×13) et
  `AirbnbHumideInterior` (14×9), 15 nouvelles tuiles, PNJ **Christof**,
  monstres **Kehrbot** (poursuite simple, « mise en veille » + bip `sad`) et
  **Chariot fou** (chargeur télégraphié verrouillé nord-sud : `CHARGER_CONFIG`
  gagne `telegraphTime`, `chargeDist`, `lockAxisY`), objets `cle_airbnb`
  (table de pique-nique, ouvre la porte de l'AirBnb humide) et `pc_minecraft`
  (légendaire), quête suivie **Cap sur DLR** (5 étapes, compteurs 4 + 2).
- **Sauvegarde v10** : `quests.capDlr`, migration 9 → 10 (`sanitizeCapDlr`),
  `MapId` étendu ; déblocage de DLR (carte du monde) et de la porte de
  l'AirBnb (inventaire) dérivés, sans champ de plus.
- **Carte du monde** : DLR (bus, `revealOnly`) visible seulement depuis
  Luxembourg-Ville et DLR (`Destination.from`), trait de bus depuis
  Luxembourg (`busFrom`). Bus de DLR vers Audun-le-Tiche : annonce « pas encore
  ouverte » (`AUDUN_ENABLED` faux) et étape 5.
- Dialogues **provisoires** (`TODO(narrative)`), sprites non dessinés
  (planches déclarées, repli placeholder). `/debug` : scénarios, cartes,
  téléports et formulaire `capDlr`. Test : `scripts/smoke_dlr.mjs`.

- **Correctif de la PR #50** : la veste de Choupisson (`veste_choupisson`) n'était
  pas `unique` et le constructeur de `Game` en rajoutait une à chaque chargement
  quand la clé de l'appartement était en poche : le Sac empilait une veste par
  rechargement. Désormais `unique: true` (plafonnée à 1 par `addItem` et par la
  lecture de la sauvegarde, qui ramène une pile existante à 1), rattrapage
  conditionnel à l'absence de la veste. Test : `scripts/smoke_dlr.mjs`.
- `sanitizeCapDlr` et `/debug` : « étape 2 avec compteurs pleins » est promue à
  l'étape 3 (la quête ne reste plus bloquée).

### 2026-09-30 — documentation : DLR (Allemagne), texte seulement

- **DLR (Allemagne), cinquième carte, reprise dans `GAME_DESIGN.md`** d'après
  la version de l'utilisateur (`brouillon-histoire.md`, curseur du
  narrative-designer avancé jusqu'à Audun-le-Tiche). **Aucun code** : tout
  est marqué « à implémenter ». Histoire (section 1), PNJ **Christof** (2),
  monstres **Kehrbot** et **Chariot fou** (2), clé de l'AirBnb humide et
  **PC avec Minecraft** (3), carte DLR avec Laboratoire mécatronique, arrêt
  de bus et AirBnb humide (4), liaisons Luxembourg-Ville ↔ DLR → Audun-le-Tiche
  (5, avec le diagramme), quête **Cap sur DLR** (6, nom proposé), noms figés (7).
  Lecture retenue : **Anaelle** est le prénom sous lequel Christof connaît
  chatChoux. Les dialogues ne sont pas écrits (retirés par l'utilisateur).
- `ROADMAP.md` : section « DLR — cinquième carte » (checklist, stats
  indicatives des monstres, points ouverts). `README.md` : renvoi vers
  `GAME_DESIGN.md`.

### 2026-09-30 — branche `claude/veste-choupisson-assets`

- **Veste de Choupisson, assets Aseprite** : `prop_table_cle` refait (40×32,
  2 frames inchangées : veste étalée manches ouvertes, clé plus grande en
  travers de la manche, porte-clé rose qui pend devant le chant sombre ;
  frame 1 transparente, la veste et la clé se prenant ensemble) et icône
  légendaire `item_veste_choupisson` (68×68, étincelles dorées), sources dans
  `assets-src/objets/table_cle/` et `assets-src/objets/veste_choupisson/`.
  Le code de l'objet est livré à part. Test : `scripts/smoke_veste_table.mjs`.

### 2026-09-29 — branche `claude/interface-menu-sac`

- **Onglets Sac et Quêtes défilants** (30/09) : le contenu défile dans une
  fenêtre coupée sous le séparateur (onglets et rappel de fermeture fixes) ;
  glissé au doigt avec petite inertie et bornes strictes, molette de souris,
  un geste de plus de 8 px n'est jamais un tap (on ne consomme plus un objet
  par erreur), zones de tap qui suivent le décalage. Barre de défilement de
  laiton (rail, pouce crème, flèches) seulement si ça déborde. Le contenu est
  piloté par des données (`BAG_SECTIONS`, `QUEST_DEFS` : une nouvelle quête =
  une entrée), mesuré une fois et mis en cache ; les libellés trop longs se
  replient. Le mode compact des quêtes disparaît. Routage : `TouchControls`
  relaie glissés et molette au panneau (`onPanelPointer`, `onPanelWheel`),
  `Game.update` fait avancer l'inertie. Format de sauvegarde inchangé.
  Test : `scripts/smoke_sac_defilement.mjs`.
  Réserves tech-lead : un tap sur la colonne de la barre ne consomme plus la
  rangée voisine, garde-fou de compilation si un `ItemId` manque dans
  `BAG_SECTIONS`, retrait des lignes de suite mesuré par marque (repli), tap
  parasite d'un doigt posé avant l'ouverture du Sac ignoré.

- **Réserves de la revue tech-lead corrigées** : rappel « toucher pour
  continuer » mesuré même sans nom de locuteur, cache du Sac repeint quand
  `UI_PX.k` change, onglet Quêtes resserré quand la liste toucherait le rappel
  de fermeture (pire cas : 3 quêtes finies + Luxembourg étape 5), replis
  vectoriels complets (joystick, dialogue), cœurs (pas ≥ 16, police de repli
  déplacée), `lineJoin` de la carte du monde isolé par `save`/`restore`.

- **Bouton du menu et panneau du Sac en pixel art Aseprite** (étape 7
  « Interface », en attente de l'avis de l'utilisateur), socle de style de
  tout le HUD (`assets-src/ui/README.md`, palette `assets-src/ui/palette_ui.pxs`) :
  cadre de cuir cousu à coins de laiton, intérieur bleu nuit, médaillons
  crème. Dix sprites `ui_*` générés par `assets-src/ui/interface/interface.lua` :
  bouton du Sac (sac fermé / ouvert, appuyé), pastille « nouveau », cadre
  9 tranches, onglets et leurs pictos, séparateur, cases des rangées (normale /
  légendaire), barre d'XP, interrupteurs Sons / Vibrations, puces, coches,
  flèches et étincelle.
- `src/game/ui/UiPixels.ts` (nouveau) : « pixels d'interface », un nombre
  entier de pixels réels chacun (3 sur le téléphone visé), taille CSS stable ;
  découpes 9/3 tranches. `Game.resize` appelle `setUiDensity`.
- `InventoryPanel` : habillage pixel art (cadre et onglets peints en cache),
  repli vectoriel sans les planches ; rangées resserrées quand le Sac est
  plein ; une quête terminée tient sur une ligne cochée (la liste dépassait
  du panneau avec quatre quêtes) ; « toucher 🎒 pour fermer » devient
  « toucher [mini-sac] pour fermer ». `TouchControls` : bouton et pastille en
  sprites, frame « appuyé » (150 ms). Zones de tap inchangées.
- `SpriteBank.image(id)` pour les découpes. Test : `scripts/smoke_sac.mjs`.
- **Deuxième passe de l'interface, même style** (en attente de l'avis de
  l'utilisateur) : dix sprites générés par `assets-src/ui/hud/hud.lua` —
  bouton d'attaque (médaillon crème, épée de bois ; normal / appuyé /
  maintien 1/3, 2/3 / chargé), jauge de Propulsion en 12 perles (bleues en
  recharge, d'or quand elle est prête), anneau et pastille du joystick,
  cœurs de vie (plein / en creux), pictos (cadenas, zzz, étoiles, flèche),
  bandeau d'indice, languette du nom, bouton de fermeture, bouton vert.
  Rampe rouge ajoutée à `palette_ui.pxs`.
- Code : `UiPixels.ts` gagne `UiSkinCache` (cadre 9 tranches / bandeau
  3 tranches peints en cache), `uiFitFrame`, `snapFrameLenUp`, `toCss`.
  `TouchControls` : bouton d'attaque, jauge et joystick en sprites (bouton
  enfoncé pendant tout le maintien). `Game` : cœurs, bandeau d'indice (avec
  mini-sac au ramassage), bannière de niveau, zzz de la sieste et cadenas du
  Bato en sprites ; plus d'émoji dans les indices (« voir le Sac »,
  « Maintiens l'épée »). `DialogueBox`, `WorldMapPanel`, `HousePanel`
  (cadre seulement) habillés ; « PV max » avec un petit cœur dessiné. Tout
  élément garde son rendu vectoriel sans sa planche ; zones de tap
  inchangées.
- Correctif : la photo du cadre (dialogue de Grosse Marmotte) laissait
  le lissage d'image activé sur tout le canvas jusqu'au prochain
  redimensionnement (pixel art flou après ce dialogue).
- Test : `scripts/smoke_interface.mjs`.

### 2026-09-29 — branche `claude/monstres-luxembourg-assets`

- **Sprites des monstres de Luxembourg-Ville**, dessinés avec Aseprite
  (créations originales, natif 144×144 × 4 frames affiché 48×48, en
  attente de l'avis de l'utilisateur) :
  - `monster_pigeon` (`assets-src/monstres/pigeon/pigeon.lua`) : pigeon
    biset tout rond, gris-bleu, collier irisé vert et violet, aile claire à
    deux barres sombres, pattes roses, bec à cère blanche, œil cerné
    d'orange ; frames debout, pas, picorage, pas. Le jabot « gonfle » au
    télégraphe par l'agrandissement ×1,2 que le moteur applique déjà.
  - `monster_renert` (`assets-src/monstres/renert/renert.lua`) : renard roux
    chibi, museau pointu, grandes oreilles à bout sombre, joues et ventre
    crème, chaussettes sombres, queue en panache à bout crème ; 4 frames de
    trot.
  - Aucun changement de code moteur : `Sprites.ts` les déclarait déjà.
    Provenance dans `assets.json`.
- `scripts/smoke_monstres_luxembourg.mjs` : nouvelle partie « sprites »
  (planches chargées, monstres dessinés avec leurs teintes propres, plus de
  placeholder, animés), capture du télégraphe ; le témoin de Belval tolère
  quelques pixels du renard voisin qui dépassent au bord de l'écran.

### 2026-09-29 — branche `claude/cle-table-clausen`

- **La clé de l'Appartement miteux se voit sur la table du fond de Clausen**
  (demande de l'utilisateur : rien n'indiquait qu'il fallait taper la
  table). Nouveau sprite `prop_table_cle` (40×32 × 2 frames, 1 pixel =
  1 unité, dessiné avec Aseprite, `assets-src/objets/table_cle/`, en
  attente de l'avis de l'utilisateur) : la veste en jean de Choupisson
  posée sur le plateau de marbre, une manche qui pend, et la clé en laiton
  avec son porte-clé rose (teintes de l'icône `item_cle_appartement`) ;
  frame 1 = la veste seule. `map_clausen_bar.png` n'est pas modifiée.
- `Game.ts::drawPaintedMapOverlays` pose le sprite sur la table
  (`keyTable`, remonté de 12 unités) : frame 0 tant que
  `inventory.cle_appartement` vaut 0, frame 1 ensuite (même condition que
  le tap, rien à sauvegarder, pas de changement de `SAVE_VERSION`). Sans
  le sprite, rien de plus n'est dessiné.
- Test de fumée `scripts/smoke_cle_table.mjs` (clé visible avant, disparue
  après ramassage, veste restante, sauvegarde rechargée avec la clé,
  message de répétition) ; `smoke_luxembourg.mjs` passe toujours.

### 2026-09-28 — branche `claude/luxembourg-assets`

- **Carte du monde dessinée avec Aseprite** (`assets-src/ui/carte_monde/`,
  créations originales, en attente de l'avis de l'utilisateur) :
  - **`world_map_bg`** (960×432, 1 pixel = 1 unité, `world_map_bg.lua`) :
    la Mer des Bulles (bulles et vaguelettes, bord plus sombre raccord avec
    le remplissage `#172f6e`), l'île des Guilis et l'île du Dodo
    recalculées depuis la grille du jeu à 3 px par case (maison au toit
    rouge, ponton, lagon, récifs, jardin de cassonade ; grille du Dodo
    contrôlée contre `grille_dodo.json`), le continent au sud (plage,
    bocage en patchwork, bois, collines, route de terre d'ouest en est).
    Normandie et Luxembourg-Ville restent génériques (pas de divulgâchage).
  - **Marqueurs par destination** (choix de l'utilisateur, remplacent
    `map_marker_island`/`map_marker_city`) : `map_marker_guilis` (maison),
    `map_marker_dodo` (plant de cassonade), `map_marker_normandie` (tête de
    Vache), `map_marker_luxembourg` (toits d'ardoise et clocher ; drapeau retiré à la demande de l'utilisateur, il rappelait celui des Pays-Bas),
    32×32 × 3 frames (normal / sélectionné avec liseré doré / verrouillé
    gris à cadenas), générés par `marqueurs.lua`.
  - **`map_poulpette`** (24×24 × 4 frames, bas ligne 21) : mini-Poulpette
    redessinée (pas une réduction), respiration d'1 px.
  - Code (`WorldMapPanel.ts`) : champ `marker` par destination au lieu du
    choix par mode de transport ; `routeVia` du bus relevé sur la route
    peinte (17 points lissés) ; `map_poulpette` animé (horloge murale, 4
    images/s). `smoke_luxembourg.mjs` repère désormais le marqueur de
    Luxembourg-Ville par son ancre convertie en coordonnées écran (crème du
    médaillon, aucune couleur de vignette), et Dédé / Charel /
    Petit-Choupisson par une teinte de leur sprite livré au lieu des
    anciennes couleurs de placeholder : plus aucun échec. Test de fumée : `scripts/smoke_carte_monde.mjs`
    (téléphone visé, 1080p, repli densité 2 ; tap sur le Dodo puis voyage).
  - Revue à la taille du téléphone : `assets-src/ui/carte_monde/revue.lua`.

- **PNJ de la piste du Luxembourg dessinés avec Aseprite** (créations
  originales, natif ×3, downscale plus-proche-voisin) : **Dédé**
  (`npc_dede`, 192×360 → 64×120, serveur dégingandé, gilet anthracite,
  plateau levé), **Charel** (`npc_charel`, 192×288 → 64×96, jeune barman
  qui essuie un verre) et **Petit-Choupisson** (`npc_petit_choupisson`,
  192×192 → 64×64, jeune hérisson ébouriffé). Entrées ajoutées dans
  `NPC_SPRITES`/`NPC_MARKER` (`Npc.ts`) et `SPRITES` (`Sprites.ts`).
- **Clé de l'appartement miteux** (`item_cle_appartement`, 68×68) : vieille
  clé en laiton et porte-clé en carton rose, icône du Sac.
- **Les trois intérieurs de Luxembourg-Ville peints avec Aseprite**
  (créations originales, 1 pixel = 1 unité, grilles contrôlées contre le
  jeu par `dump_map.ts`) : **Clausen** (`map_clausen_bar`, 512×352, bar
  moderne : néon CLAUSEN, étagères rétroéclairées, carreaux hexagonaux,
  comptoir de chêne à LED, alambic de cuivre, tabourets, table bistrot),
  **l'Appartement miteux** (`map_appartement_miteux`, 448×288 : plâtre
  jauni, parquet usé, cuisine sale, porte de la chambre écaillée) et **sa
  chambre** (`map_appartement_miteux_chambre`, 320×224 : lit au matelas nu,
  bureau). Murs et parquet partagés dans `assets-src/cartes/appartement_miteux/miteux.lua` ;
  `interieur.lua` connaît les nouvelles tuiles. Test de fumée :
  `scripts/smoke_interieurs_luxembourg.mjs` (collisions, portes, taps sur
  la table, la cuisine et le bureau peints).
- **Carte extérieure de Luxembourg-Ville peinte avec Aseprite**
  (`map_luxembourg`, 1920×1408, création originale,
  `assets-src/cartes/luxembourg/luxembourg.lua`) : pavés de rue,
  trottoirs dallés à bordure de granit, places pavées en éventail, rails
  du tram sur le boulevard nord, immeubles haussmanniens à la
  luxembourgeoise (pierre ou enduit pastel, balcons filants, toits à la
  Mansart, drapeaux), Clausen (devanture de bar éclairée, enseigne
  CLAUSEN), l'Appartement miteux (façade rose défraîchie, numéro 13),
  Gare centrale (verrière, voie de bus), Belval (dalles de béton, acier
  Corten, terrasse en bois, haut fourneau dans la bordure est). Grille
  contrôlée contre le jeu (`dump_map.ts luxembourg`).
- **Arrêt de bus** (`prop_bus`, 32×56, `assets-src/objets/arret_bus/`) :
  poteau BUS et petit abri vitré sur une seule case (choix de
  l'utilisateur : un arrêt, pas un vrai bus à l'échelle). Même sprite en
  Normandie (48,24, une fois débloqué) et à la Gare centrale (11,38).
  `Sprites.ts` déclare 32×56 ; `Game.ts::busDrawY` pose le bas du cadre
  sur le bas de la case `Tile.Bus`. Test de fumée :
  `scripts/smoke_carte_luxembourg.mjs` (carte chargée à sa taille,
  collisions contre Clausen, une façade décorative, le pourtour, un bloc
  de Belval et la porte fermée de l'Appartement miteux, porte de Clausen
  vers l'intérieur, arrêt visible aux deux endroits et absent en
  Normandie avant déblocage).
- Test de fumée : `scripts/smoke_pnj_luxembourg.mjs` (sprites chargés,
  visibles et animés, tap sur chaque PNJ avec effet vérifié, icône lue dans
  le Sac).

### 2026-09-28 — branche `claude/normandie-fin-luxembourg`

- **Fin de la scène du Rotomagus** : **Dédé**, le serveur (`Game.ts::populateRotomagus`/`talkToDede`,
  9 répliques), révèle la piste du Luxembourg. Une fois son dialogue
  terminé, un bus apparaît entre le Rotomagus et l'enclos des Vaches
  (`Normandie.ts::unlockBus`, nouvelle tuile `Tile.Bus`). Marcher dessus
  ouvre la carte du monde comme `Tile.Boat` (logique de portail
  factorisée : `checkPortals`/`pushBackFromTravelSpot`, renommée depuis
  `pushBackFromBoat`).
- **Luxembourg-Ville**, quatrième carte du jeu (`LuxembourgVille.ts`,
  60×44 tuiles, ville pavée et dense) : Clausen (`ClausenBarInterior.ts`,
  PNJ **Charel**, la clé de l'appartement trouvée sur une table),
  l'Appartement miteux en deux pièces (`AppartementMiteuxInterior.ts`,
  `AppartementMiteuxChambreInterior.ts`, la note « Stage terminé ! »),
  Gare centrale (zone, point d'arrivée/de départ du bus) et Belval (zone,
  PNJ **Petit-Choupisson**). Douze nouvelles tuiles placeholder (`constants.ts`,
  pur ajout, aucune renumérotation) ; nouvel objet de quête unique `cle_appartement`
  (`items.ts`, `ItemDef.unique`, plafonné à 1 au lieu de `STACK_MAX`).
- Nouvelle quête suivie « Cap sur le Luxembourg » (`SaveData.quests.capLuxembourg`,
  `step` 0 à 5) — **`SAVE_VERSION` passe à 9** (migration 8→9 dans
  `SaveManager.ts`, ajout pur, aucune sauvegarde existante cassée). `MapId`
  gagne `luxembourg`, `clausenBar`, `appartementMiteux`,
  `appartementMiteuxChambre` (ajout pur, sans bump, même précédent que
  Boucherie/Rotomagus).
- **Carte du monde repensée** (`WorldMapPanel.ts`) : fond et marqueurs de
  destination en sprite-ou-placeholder (`world_map_bg`, `map_marker_island`,
  `map_marker_city`, `SpriteBank.drawFullscreen`), Poulpette elle-même
  (`poulpette_idle`, réduite) posée au-dessus de la destination courante à
  la place de l'ancien anneau blanc + « ici ». Deux styles de trait de
  route, un par mode de transport (Bato depuis l'île des Guilis, bus depuis
  Normandie). Luxembourg-Ville listée (`revealOnly`, débloquée par la
  rencontre avec Dédé).
- Nouveaux tests de fumée sous Chromium (`scripts/smoke_luxembourg.mjs`) :
  scène de Dédé, bus + carte du monde + voyage vers Luxembourg-Ville, tout
  le parcours de la quête jusqu'au hint DLR, migration v8→v9. Page `/debug`
  mise à jour (nouvelles cartes, étapes de quête, scénarios de test).
- GAME_DESIGN.md, ROADMAP.md mis à jour ; fiche pixel-artist détaillée pour
  le bus, Luxembourg-Ville et la carte du monde (ROADMAP.md, Beta 1, étape
  8) — écrite en interne cette session, l'outil d'invocation de l'agent
  `pixel-artist` n'étant pas disponible dans cet environnement ; à faire
  relire par lui avant de dessiner quoi que ce soit. Contenu narratif
  (Dédé, Charel, Petit-Choupisson) implémenté à partir d'un brouillon
  utilisateur (`brouillon-histoire.md`), puis relu et poli par le
  `narrative-designer` (dialogues et descriptions physiques figés dans
  `GAME_DESIGN.md`, même titre que Geoffrey/Yoann).

### 2026-09-27 — branche `claude/normandie-assets`

- **PNJ de Normandie** dessinés avec Aseprite, créations originales (aucune
  fiche modèle), natif ×3 comme la troupe, bas du personnage = centre du
  cadre + rayon du Npc (12). **Geoffrey** (`assets-src/personnages/geoffrey/`,
  natif 192×288, affiché 64×96) : premier humain du jeu, tête de chibi,
  cheveux foncés à mèche, pull moutarde sur col de chemise, jean, tasse rouge
  fumante ; attente = respiration, mèche qui rebondit, vapeur qui monte.
  **Yoann** (`assets-src/personnages/yoann/`, natif 192×240, affiché 64×80) :
  chapeau melon, visage rond aux joues roses, moustache et sourire, nœud
  papillon rouge, tablier de boucher rayé bleu et blanc sur un ventre rond,
  mains jointes ; attente = respiration du ventre, tête qui dodeline.
  **Vache** (`assets-src/personnages/vache/`, natif 192×192, affichée 64×64,
  un sprite pour les trois) : profil blanc à taches noires, museau rose,
  cornes, clochette ; 4 frames de marche lente.
- `Npc.ts` : `NPC_SPRITES` et `NPC_MARKER` complétés ; un PNJ errant est
  dessiné en miroir quand il va à gauche et garde sa première frame à
  l'arrêt (ou bloqué contre le bord de sa zone). `Sprites.ts` et
  `assets.json` : trois nouvelles planches.
- Contrôle `assets-src/personnages/controle_pnj.lua` (frames posées sur la
  vraie carte, au zoom 3 et au zoom 1, à côté de Poulpette). Test de fumée
  `scripts/smoke_pnj_normandie.mjs` : planches chargées, PNJ visibles et
  animés, tap sur Geoffrey (étape 4 de la quête) et sur Yoann (terrine dans
  le Sac), aucune erreur.
- **Objets légendaires du Sac** dessinés avec Aseprite, créations originales
  (aucune fiche modèle), natif 68×68 affiché sur 26 px CSS comme les autres
  icônes du Sac. Le **DST de math de chatChoux**
  (`assets-src/objets/dst_math/dst_math.lua`) : copie double à carreaux
  Seyès, marge rouge, « chatChoux » à l'encre bleue souligné deux fois en
  rouge, note entourée, lignes manuscrites, coin corné, gommette étoile dorée.
  La **Terrine de Yoann** (`assets-src/objets/terrine/terrine.lua`) : pot en
  grès vernissé brun-roux coiffé d'un tissu vichy rouge noué d'une ficelle,
  étiquette kraft « TERRINE ». Les deux portent trois étincelles dorées
  (signe commun des objets légendaires) et une palette locale dans leur
  `.pxs`. Entrées `assets.json` ajoutées (les stubs `Sprites.ts` existaient).
- Planche `assets-src/objets/compare_sac.lua` (icônes du Sac côte à côte à
  68 et 52 pixels réels, sur le fond du Sac). Test de fumée
  `scripts/smoke_objets_legendaires.mjs` : PNG chargés, icônes lues dans le
  canvas du Sac ouvert en émulation téléphone, aucune erreur.

### 2026-09-26 — branche `claude/normandie-assets`

- **Chat sauvage et Mouette** dessinés avec Aseprite, natif 144×144 (3×),
  affichés 48×48 comme le Chat et le Crabe. Le **Chat sauvage**
  (`assets-src/monstres/chat_sauvage/chat_sauvage.lua`) reprend la
  construction et le trot du Chat en chat forestier : pelage fauve à
  rayures brun-noir épaisses, raie sur le dos, yeux ambre, queue touffue à
  anneaux et bout noir, oreille entaillée. La **Mouette**
  (`assets-src/monstres/mouette/mouette.lua`) est une création originale :
  goéland dodu, tête ronde, bec jaune à tache rouge, ailes gris perle à bouts
  noirs, pattes roses repliées. Elle a 4 frames de vol (plané, ailes hautes,
  mi-course, ailes basses) ; la première, le plané, sert aussi à l'arrêt et
  pendant le télégraphe. Les deux utilisent une palette locale dans leur
  `.pxs`. Entrées `Sprites.ts` et `assets.json` mises à jour.
- Contrôle `assets-src/monstres/controle.lua` : rendu du téléphone visé posé
  sur la carte de Normandie à côté d'un monstre déjà validé, réduction ×1 du
  pire cas et marges du cadre. Test de fumée `scripts/smoke_monstres.mjs` :
  planches chargées, sprites visibles et animés en jeu, aucune erreur.
- **Carte peinte de Normandie** (`map_normandie.png`, 1920×1408 = 60×44
  cases, 1 pixel = 1 unité monde), dessinée avec Aseprite
  (`assets-src/cartes/normandie/normandie.lua`). C'est une création originale,
  sans fiche modèle. On y trouve la Mer des Bulles (mêmes teintes que les
  îles), une plage normande (galets, laisse de mer), le bocage (haies
  épaisses, chênes plantés dans les haies du pourtour), une prairie fleurie
  (coquelicots, boutons d'or, pâquerettes) et des chemins de terre du ponton
  jusqu'aux bâtiments. Le verger de pommiers et la pâture à Vaches avec ses
  poteaux d'entrée sont peints aussi. Chaque bâtiment a son style normand :
  colombages et ardoise pour le Premier appartement, brique et fronton à
  horloge pour ESIGELEC, chaumière à faîtage d'iris pour le Rotomagus,
  devanture à store rayé pour la Boucherie de Yoann. Les enseignes sont en
  lettres de pixels et les parvis sont pavés.
- La grille est recalculée comme `Normandie.ts` et comparée à l'export du jeu
  (`dump_map.ts normandie` → `grille_normandie.json`). Le build échoue au
  moindre écart, si l'eau profonde déborde de ses cases, si une case solide
  n'a pas son objet ou si un bâtiment dépasse ses cases.
- Moteur : `map_normandie` est déclarée dans `Sprites.ts` et
  `MAP_BACKGROUNDS`. En mode peint, la flèche d'appel s'affiche aussi sur les
  portes de l'appartement, d'ESIGELEC et de DST, comme dans le rendu par
  tuiles. Les étiquettes de noms au-dessus des bâtiments disparaissent en
  mode peint, comme « Maison de Poulpette » sur les Guilis : les enseignes
  peintes les remplacent.
- Test de fumée `scripts/smoke_normandie.mjs` : la carte se charge, les
  collisions (mur de la Boucherie, haie du bord, eau profonde, haie de la
  pâture) sont correctes et la console ne montre aucune erreur. Captures en
  émulation téléphone.
- **Les cinq intérieurs de Normandie peints avec Aseprite** (1 pixel = 1
  unité monde, créations originales) :
  - `map_appartement.png` (448×288) : murs blancs, parquet à bâtons rompus,
    fenêtres sans rideaux et taches de soleil, traces des cadres décrochés,
    canapé anthracite, meuble télé gris et petite télé noire, table blanche
    avec la note ESIGELEC, carton plié. Vide, un peu triste, pas abandonné.
  - `map_esigelec_hall.png` (512×320) : brique et pierre comme la façade,
    mur sud vitré qui laisse voir le parvis, porte bleue « SALLE DST »,
    horloge, panneau d'affichage, enseigne, dallage clair et médaillon « E »,
    deux coins salon (table basse ronde, quatre fauteuils bleu-gris).
  - `map_devoir_surveille.png` (384×288) : tableau vert (sujet du DST à la
    craie), estrade et bureau du prof (pile de copies, pomme), huit pupitres
    et leur chaise, sol en lino. Le DST de chatChoux n'est pas peint à part.
  - `map_boucherie.png` (448×288) : faïence blanche et frise rouge, sol à
    cabochons, étale réfrigérée sur toute la largeur (barquettes de viande,
    balance, caisse) ; arrière-boutique avec jambons et saucissons, chambre
    froide, billot, trancheuse. La place de Yoann reste libre.
  - `map_rotomagus.png` (640×416) : mur vert sapin et tasseaux de chêne,
    enseigne en laiton, appliques et flaques de lumière chaude, frigos de
    maturation vitrés, quatre tables de noyer dressées, chaises à coussin
    vert, tapis terre cuite.
- Briques communes dans `assets-src/cartes/interieur.lua` (boîte de murs à
  onglets, porte, contrôles). Chaque grille est recalculée comme sa classe
  `*Interior.ts` et comparée à l'export `dump_map.ts` (qui connaît
  maintenant les cinq intérieurs). Le build échoue aussi si un mur, une
  porte, un meuble ou un point de tap ne tombe pas sur sa case, ou si un
  point d'arrivée est encombré.
- Moteur : cinq entrées `SPRITES` et `MAP_BACKGROUNDS`. En mode peint, les
  étiquettes « canapé », « télé », « table », « bureau » et « étale »
  disparaissent, comme « lit » et « établi » dans la maison.
- Test de fumée `scripts/smoke_interieurs.mjs` : les cinq cartes se
  chargent, 11 collisions (murs, mur vitré, canapé, table, fauteuil,
  pupitre, étale, frigos, chaise) et 5 portes (sorties, porte du hall vers
  la salle de DST) correctes, aucune erreur console. Captures téléphone.

### 2026-09-26 — branche `claude/rotomagus`

- **Le Rotomagus devient un intérieur jouable** (nouvelle carte
  `RotomagusInterior.ts`, 20×13 tuiles — plus grand que la maison de
  Poulpette). Un restaurant chaleureux : de grands frigos à viande contre le
  mur gauche (nouvelle tuile `Tile.MeatFridge`), quatre tables doubles pour
  les clients au centre (nouvelle tuile `Tile.DinerTable` + `Tile.Chair`
  déjà existant).
- **La porte du Rotomagus se débloque avec la terrine de Yoann** : même
  principe que la Boucherie (`Normandie.ts::unlockRotomagus()`, tant que
  Poulpette n'a pas `inventory.terrine`, porte fermée classique ; débloquée
  au ramassage comme au chargement d'une sauvegarde qui l'aurait déjà). Pas
  de nouveau champ de sauvegarde, donc pas de bump de `SAVE_VERSION`.
- **Pas encore de serveur** : c'est au Rotomagus que Poulpette doit
  retrouver la piste de chatChoux et Choupisson, mais le contenu de cette
  scène (dialogue du serveur, ce qu'il révèle) est encore à écrire par
  l'utilisateur — même consigne que pour Geoffrey et Yoann en leur temps,
  ne pas l'inventer par avance.
- Page `/debug` : deux nouveaux scénarios (porte fermée, à l'intérieur du
  Rotomagus) et une nouvelle téléportation.
- `GAME_DESIGN.md` et `ROADMAP.md` mis à jour (sections 1, 4, 5, 6, 7).
- Vérifié sous Chromium (captures d'écran, aucune erreur console) : porte
  fermée tant que la terrine n'est pas en poche, porte débloquée aussi bien
  au ramassage qu'au chargement d'une sauvegarde qui l'a déjà, intérieur
  affiché correctement (frigos, quatre tables doubles).

### 2026-09-26 — branche `claude/boucherie-yoann`

- **La Boucherie de Yoann devient un intérieur jouable** (nouvelle carte
  `BoucherieInterior.ts`, même taille que la maison de Poulpette au niveau
  1). Un étale (nouvelle tuile `Tile.ButcherCounter`, solide) barre toute la
  largeur de la pièce en horizontal : l'arrière-boutique, où se tient
  **Yoann**, n'est jamais accessible — Poulpette lui parle par-dessus le
  comptoir.
- **La porte de la Boucherie se débloque avec le DST de math** : tant que
  Poulpette ne l'a pas récupéré (dans Devoir surveillé), elle reste une
  porte fermée classique (message « C'est fermé pour l'instant »). Dès
  qu'elle l'obtient — au ramassage comme au chargement d'une sauvegarde qui
  l'aurait déjà — `Normandie.ts::unlockBoucherie()` bascule sa tuile vers un
  vrai portail (`Tile.DoorBoucherie`). Pas de nouveau champ de sauvegarde :
  l'état est entièrement dérivé de l'inventaire, donc pas de bump de
  `SAVE_VERSION` (purement additif, comme `esigelecHall`/`devoirSurveille`
  en leur temps).
- **Yoann rejoint le jeu** (`Game.ts::populateBoucherie`/`talkToYoann`) :
  même discours que Geoffrey (Poulpette décrit chatChoux et Choupisson,
  Yoann répond que ça fait longtemps qu'il ne les a pas vus), puis lui offre
  une **terrine** — nouvel objet légendaire (`terrine` dans `items.ts`),
  affiché dans la section « Objets légendaires » du Sac aux côtés du DST de
  math. En reparlant à Yoann ensuite, il s'excuse d'avoir des clients.
- Page `/debug` : trois nouveaux scénarios (porte fermée, dans la Boucherie
  avant de parler à Yoann, terrine déjà reçue) et une nouvelle téléportation.
- `GAME_DESIGN.md` mis à jour (sections 1, 2, 3, 4, 5, 6, 7).
- Vérifié sous Chromium (captures d'écran, aucune erreur console) : porte
  fermée tant que le DST de math n'est pas en poche, porte débloquée aussi
  bien au ramassage qu'au chargement d'une sauvegarde qui l'a déjà, dialogue
  complet avec Yoann puis terrine dans le Sac, dialogue de répétition après
  une première rencontre.

### 2026-09-26 — branche `claude/esigelec-hall-geoffrey`

- **Hall d'entrée d'ESIGELEC agrandi** (8×6 → 16×10 tuiles). Son mur sud
  (côté porte de la rue) est désormais **vitré** (nouvelle tuile
  `Tile.GlassWall`), et deux coins salon avec petite table et 4 chaises
  chacun (`Tile.LoungeTable`/`Tile.Chair`) meublent la pièce, « style école
  d'ingénieurs en 2015 ».
- **Geoffrey rejoint le Hall d'entrée**, mais seulement une fois que
  Poulpette a lu la note sur la table du Premier appartement
  (`capNormandie.step >= 3`) — `Game.ts::populateEsigelecHall()`, premier
  PNJ du jeu dont la présence même est conditionnelle (les autres PNJ sont
  toujours là, seul leur dialogue varie). Sa réplique (5 lignes) explique
  que chatChoux et Choupisson viennent tout juste de finir leurs études à
  l'ESIGELEC et ne sont donc plus là — encore un « raté de peu ». Ça fait
  passer `capNormandie.step` à 4 et clôt ce tronçon de la quête ; en
  reparlant à Geoffrey ensuite, il n'a plus qu'une réplique de regret.
  `SAVE_VERSION` passe à **8** (migration `7 -> 8`, no-op : une sauvegarde
  v7 avec `capNormandie.step` jusqu'à 3 restait déjà valide, mais la
  convention du projet demande un bump à chaque changement de format).
- Onglet Quêtes (`InventoryPanel.ts`) : 4e ligne de la checklist « Cap sur la
  Normandie » ajoutée (« Trouver quelqu'un qui les a connus à l'ESIGELEC »),
  l'indice contextuel ne s'affiche plus qu'à l'étape 3 exactement (avant la
  rencontre avec Geoffrey).
- Page `/debug` : scénario « Geoffrey déjà rencontré » ajouté, téléportation
  vers le Hall d'entrée repositionnée près de Geoffrey.
- `GAME_DESIGN.md` mis à jour (sections 1, 2, 4, 6, 7).
- Vérifié sous Chromium (captures d'écran, aucune erreur console) : Geoffrey
  absent tant que la note n'est pas lue, dialogue complet (5 répliques) puis
  passage à l'étape 4 et 4e ligne de quête visible dans le Sac, dialogue de
  répétition après une première rencontre.

### 2026-09-26 — branche `claude/appartement-esigelec-dst`

- **Premier appartement agrandi** à la même taille que la maison de
  Poulpette au niveau 1 (14×9, `ROOM_SIZE[1]` de `HomeInterior.ts`,
  désormais exportée et réutilisée pour ne jamais dévier). Canapé, télé et
  table repositionnés en conséquence.
- **ESIGELEC gagne un Hall d'entrée**, avant la salle de DST de math
  (nouvelle carte `EsigelecHallInterior.ts`) : on entre par la rue dans le
  Hall (petite pièce de passage), puis une seconde porte (`Tile.DoorDst`)
  mène à **Devoir surveillé** — la salle de DST de math elle-même. En
  ressortant, on remonte d'une carte à la fois (Devoir surveillé → Hall →
  Normandie), jamais directement de la salle de classe à la rue.
  `checkPortals()` généralisé en conséquence (dispatch de `Tile.Exit` par
  carte d'origine).
- **Le DST de math de chatChoux est maintenant ramassable** : nouvel objet
  `dst_math` (`items.ts`), posé sur le bureau du prof dans Devoir surveillé
  (tap pour le récupérer, une seule fois — texte narratif dédié). Nouveau
  champ `ItemDef.legendary` : les objets légendaires (pour l'instant, seul
  le DST de math) s'affichent dans une section à part, « Objets
  légendaires », en bas de l'onglet Sac — `InventoryPanel.ts` refactorisé
  pour supporter des rangées non uniformes (en-tête de section intercalé).
- `GAME_DESIGN.md` mis à jour (sections 3, 4, 5, 7).
- Vérifié sous Chromium (captures d'écran, aucune erreur console) :
  appartement agrandi avec mobilier repositionné et note toujours
  fonctionnelle, Hall d'entrée et Devoir surveillé traversables dans les
  deux sens (entrée depuis Normandie, porte interne, sortie qui remonte
  d'une carte à la fois), ramassage du DST de math (dialogue + item dans
  l'inventaire), section « Objets légendaires » affichée correctement dans
  le Sac.
- **Revue `tech-lead`** : 🔶 deux téléports/scénarios `/debug` (bureau du
  prof, table de l'appartement) plaçaient Poulpette **pile sur** une tuile
  solide (`Tile.TeacherDesk`/`Tile.TableWhite`) — le filet de sécurité de
  `enterMap()` la renvoyait alors silencieusement au spawn, sans erreur
  console, donnant l'illusion d'avoir testé le tap alors que la position
  réelle différait. Corrigé (décalage d'une case, même principe que
  « Guilis — ponton du Bato » déjà existant) sur les 4 occurrences (2
  téléports + 2 scénarios). 🟢 Garde défensive ajoutée dans `consumeItem()`
  (`if (def.legendary) return false`) pour que « jamais consommable » soit
  porté par le code plutôt que par une coïncidence (`dst_math.heal === 0`).

### 2026-09-26 — branche `claude/normandie-interieurs`

- **Le Premier appartement et ESIGELEC sont maintenant de vrais intérieurs
  jouables** — retour utilisateur : « il faut que Poulpette puisse rentrer
  dans les bâtiments, comme pour sa maison ». Un aller-retour précédent
  avait ajouté un simple placeholder visuel (papier posé dehors, sur
  l'herbe) plutôt qu'une vraie pièce ; cette approche est abandonnée, le
  commit qui l'introduisait retiré de l'historique de cette branche.
  - Nouvelles cartes `ApartmentInterior.ts` (carte `appartement`) et
    `DevoirSurveilleInterior.ts` (carte `devoirSurveille`), même principe
    que `HomeInterior.ts` (pièce avec murs, sortie au mur sud).
  - **Premier appartement** : murs blancs, canapé anthracite, meuble télé
    gris avec petite télé noire, table blanche — décor donné explicitement
    par l'utilisateur. La note ESIGELEC est désormais posée sur la table,
    tapable (`Game.ts::handleTap`, remplace l'ancien tap en extérieur).
  - **Devoir surveillé** (intérieur d'ESIGELEC) : salle de classe, pupitres
    en rangées, bureau du prof à l'avant — encore vide (Geoffrey et le DST
    de math restent volontairement absents, l'utilisateur précisera dans
    une prochaine session).
  - Nouvelles tuiles `Tile.DoorApartment`/`Tile.DoorEsigelec` (portails non
    solides, distincts de `Tile.Door` qui reste câblé en dur vers la
    maison de Poulpette) et `Tile.WallWhite`/`Sofa`/`TvStand`/`TableWhite`/
    `Desk`/`TeacherDesk` (mobilier, solide). `checkPortals()` généralisé :
    la sortie (`Tile.Exit`) ramène maintenant en Normandie, juste devant la
    bonne porte, quand on vient d'un des deux nouveaux intérieurs (au lieu
    d'être câblée en dur vers l'île des Guilis).
  - Rotomagus et la Boucherie de Yoann gardent une porte fermée
    (`Tile.DoorClosed`, message au tap) : aucune fonction de gameplay
    précisée pour eux.
  - `MapId` (`SaveManager.ts`) accueille `"appartement"` et
    `"devoirSurveille"` — purement additif, aucune migration nécessaire
    (les tuiles de carte ne sont jamais sérialisées).
  - Deux nouveaux scénarios `/debug` (« Dans l'appartement », « Devoir
    surveillé ») et deux téléports, sur le même principe que les scénarios
    Normandie existants.
  - `GAME_DESIGN.md` mis à jour (sections 4, 5, 7) : les deux bâtiments ne
    sont plus décrits comme « sans intérieur », schéma Mermaid des liaisons
    entre cartes étendu.
- Vérifié sous Chromium (captures d'écran, aucune erreur console) : entrée
  dans les deux intérieurs (mobilier et étiquettes visibles), tap sur la
  table déclenchant la note, sortie des deux intérieurs ramenant bien
  devant la bonne porte en Normandie, non-régression sur les portes
  fermées de Rotomagus (toujours « C'est fermé... » au tap), et les deux
  nouveaux scénarios `/debug` se chargent sans erreur.

### 2026-09-26 — branche `claude/normandie-quest-menu`

- **Bug corrigé : « Cap sur la Normandie » n'apparaissait jamais dans
  l'onglet Quêtes du sac** (retour utilisateur — l'appartement lui-même
  n'a jamais eu de vraie porte, voir branche précédente, mais l'absence
  totale de la quête dans le menu était bien un bug, pas juste une
  confusion). Deux causes cumulées dans `InventoryPanel.ts` :
  1. `drawQuests()` ne recevait même pas `capNormandie` en paramètre —
     aucun code ne l'affichait, quel que soit son état.
  2. Même corrigé, un `return` en fin de bloc « Cap sur l'île du Dodo »
     (une fois cette quête terminée) aurait empêché tout code placé après
     de s'exécuter — il fallait le lever pour laisser passer la suite.
  Ajout d'une checklist pour « Cap sur la Normandie » (même style que les
  deux quêtes existantes, spoiler-safe) : photo revue → Marmotte
  interrogée → appartement trouvé, avec un indice « → Direction :
  ESIGELEC ! » une fois la dernière étape atteinte.
- Vérifié sous Chromium (captures d'écran, aucune erreur console) aux 4
  états de la quête (`none`, `step 1/2/3`) : absente tant que non
  commencée, checklist correcte à chaque étape, et non-régression de
  l'affichage de « Cap sur l'île du Dodo » (toujours « ✓ Quête
  terminée » une fois le `return` levé).

### 2026-09-26 — branche `claude/normandie-portes-vaches`

- **Correction : les portes des bâtiments de Normandie ne donnaient aucun
  retour au joueur** (retour utilisateur, suite directe de la branche
  précédente) — `Tile.DoorClosed` reste solide (aucun intérieur modélisé),
  mais taper dessus affiche désormais « C'est fermé pour l'instant. Reviens
  plus tard ! » (même principe que l'établi désactivé de la maison), pour
  que ce soit clairement une porte fermée plutôt qu'un mur muet.
- **Nom des 4 bâtiments affiché au-dessus du toit** en jeu (Premier
  appartement, ESIGELEC, Rotomagus, Boucherie de Yoann), pour que le
  joueur — et le pixel-artist, le jour où il peindra cette carte — sache
  quel bloc est quel bâtiment. `Normandie.ts` refactorisé : les 4
  bâtiments sont désormais définis dans un seul tableau `BUILDINGS`
  (nom + bornes), dont `fillRect`/porte/étiquette sont tous dérivés, pour
  ne plus dupliquer les coordonnées à 3 endroits.
- **Champ à Vaches agrandi et peuplé de 3 Vaches** : l'enclos passe de
  10×6 à 15×9 tuiles intérieures. Nouveau système d'errance borné
  (`Npc.wander`/`Npc.update`, générique — utilisable par un futur PNJ) :
  les Vaches se déplacent au hasard, lentement, sans jamais sortir de
  l'enclos. On peut leur parler (« Meuuuh. », toujours la même réponse,
  aucune quête) ; nouveau champ `Npc.showMarker` pour ne pas afficher le
  « ! » au-dessus de leur tête (jamais rien à y annoncer).
- `GAME_DESIGN.md` mis à jour en conséquence (section 4 : portes,
  étiquettes, Champ à Vaches ; section 2 : Vaches marquées
  « implémentées »).
- Vérifié sous Chromium (captures d'écran, aucune erreur console) :
  message de porte fermée + étiquette « ESIGELEC » visible, dialogue
  « Vache »/« Meuuuh. » au tap, absence du « ! » au-dessus des Vaches,
  et déplacement effectif des 3 Vaches entre deux captures espacées de
  4 secondes (toujours à l'intérieur de l'enclos).
- **Revue `tech-lead`** : 🔶 un vrai chevauchement trouvé — `Npc.update()`
  borne le *centre* du PNJ, pas son contour (`radius = 12`) ; les bornes
  initiales de `cowPasture.wander` correspondaient pile aux tuiles
  intérieures de l'enclos, donc une Vache poussée contre un bord se
  dessinait 12 px par-dessus la haie tant qu'elle n'avait pas changé de
  direction (jusqu'à 4 s). Corrigé en retranchant le rayon + une marge
  aux 4 bornes. Revérifié sous Chromium en forçant `Math.random()` à
  toujours pousser les 3 Vaches vers le même coin (pire cas) : elles
  restent bien à l'intérieur de la clôture.

### 2026-09-26 — branche `claude/normandie-guilis-portes`

- **Correction : la route de la carte du monde partait de l'île du Dodo au
  lieu de l'île des Guilis** (retour utilisateur après test sur téléphone,
  suite directe de la branche précédente) — `WorldMapPanel` traçait un
  trait pointillé consécutif Guilis→Dodo→Normandie ; il relie maintenant
  chaque île directement à l'île des Guilis (le hub), en étoile
  (Guilis↔Dodo et Guilis↔Normandie), plus robuste si une 4e destination
  s'ajoute un jour. `GAME_DESIGN.md` (sections 4, 5, 7) et le schéma
  Mermaid mis à jour en conséquence.
- **Marqueur Normandie repositionné** sur la carte du monde (`fx/fy`), en
  bas à gauche de l'île des Guilis (autre retour utilisateur), au lieu du
  coin supérieur droit — repris de la position provisoire posée lors de sa
  création.
- **Ajout de portes sur les bâtiments de Normandie** (Premier appartement,
  ESIGELEC, Rotomagus, Boucherie de Yoann) : ils n'avaient aucune porte,
  juste des blocs pleins. Nouvelle tuile `Tile.DoorClosed` (solide, sans
  portail — à ne pas confondre avec `Tile.Door`, qui est toujours LE
  portail vers l'intérieur de la maison de Poulpette, quelle que soit la
  carte), posée au centre du mur sud de chaque bâtiment. Purement
  décoratif pour l'instant, cohérent avec le fait qu'aucun de ces
  bâtiments n'a d'intérieur modélisé — la porte du Premier appartement
  tombe pile au-dessus de la note ESIGELEC (`appartementNote`), déjà
  placée juste au sud.
- Vérifié sous Chromium (captures d'écran, aucune erreur console) :
  nouveau tracé Guilis→Dodo / Guilis→Normandie sur la carte du monde,
  portes visibles sur ESIGELEC + Premier appartement et sur la Boucherie
  de Yoann.

### 2026-09-26 — branche `claude/normandie-carte-dodo`

- **Normandie ne doit apparaître sur la carte du monde qu'une fois
  débloquée** (auparavant toujours visible, avec un cadenas, comme l'île du
  Dodo) : `WorldMapPanel` filtre désormais Normandie (marqueur, nom et
  trait pointillé de route) tant que `unlocked` ne la contient pas.
  L'île du Dodo garde son comportement d'origine (visible et cadenassée
  avant d'être débloquée) — seule Normandie est concernée. Une fois
  débloquée, le trait pointillé de la route relie bien Dodo → Normandie,
  cohérent avec le fait qu'on parte de l'île du Dodo pour y aller.
- Vérifié sous Chromium (recette CLAUDE.md, coordonnées de tap réelles) :
  sauvegarde avec Poulpette posée sur la tuile du Bato (portail auto au
  chargement), interception de `CanvasRenderingContext2D.fillText` pour
  confirmer sans ambiguïté qu'aucun texte « Normandie » n'apparaît tant que
  `capNormandie.step < 2`, qu'un tap aux coordonnées exactes de son
  marqueur (caché) ne sélectionne rien, puis qu'une fois `step = 2` le
  marqueur apparaît et qu'un tap dessus fait bien apparaître le bouton
  « Larguer les amarres » — captures d'écran à l'appui, aucune erreur
  console.
- **Revue `tech-lead`** : 🔶 approuvé avec réserves — le test de fumée
  Chromium manquait initialement (fait ci-dessus, remplace la vérification
  `tsx` isolée initiale) ; 🟢 `GAME_DESIGN.md` enrichi (section 5, point 6)
  avec la distinction entre l'île du Dodo (visible verrouillée) et
  Normandie (invisible tant que non débloquée), et le schéma Mermaid des
  liaisons entre cartes mis à jour (Dodo→Normandie n'est plus en pointillé,
  c'est désormais implémenté) ; allocation `filter()` par frame dans le
  panneau jugée négligeable, non corrigée.
- **Correction : Le Bato de Normandie était posé sur la plage, pas dans
  l'eau** (`Normandie.ts`) — la tuile `Tile.Boat` était placée sur la ligne
  de sable (`SEA_ROWS`), au lieu de continuer dans l'eau au-delà du ponton
  comme sur l'île des Guilis et l'île du Dodo. Déplacée d'un cran plus loin
  dans l'eau (`SEA_ROWS - 4`), sans toucher à `boatSpot` (le calcul du
  point d'arrivée en provenance d'une autre carte reste inchangé, il
  atterrit toujours sur le ponton). Vérifié sous Chromium : capture d'écran
  confirmant le Bato dans l'eau, et portail toujours déclenché en se tenant
  sur sa nouvelle tuile (ouverture de la carte du monde), sans erreur
  console.

### 2026-09-26 — branche `claude/cap-sur-la-normandie`

- **Nouvelle quête « Cap sur la Normandie »** (premier tronçon, jusqu'à
  « Poulpette part pour l'ESIGELEC » — la suite sera écrite par
  l'utilisateur dans une prochaine session) :
  - Nouveau déclencheur : une **photo** dans la maison de Poulpette
    (Poulpette avec chatChoux et Choupisson, réutilise le cadre doré déjà
    peint dans `map_maison.png`). Grosse Marmotte, une fois « Cap sur
    l'île du Dodo » terminée, pousse Poulpette vers cette photo sans rien
    révéler elle-même ; c'est en la retapant que Poulpette se souvient de
    ses deux ami·es et lance la quête.
  - Grosse Marmotte révèle ensuite que chatChoux et Choupisson ont été
    vus pour la dernière fois en Normandie, dans leur appartement, et
    débloque Le Bato vers cette destination (+5 XP).
  - **Ajout du ponton et du Bato en Normandie** (`Normandie.ts`) :
    n'existaient pas du tout jusqu'ici, rendant le voyage physiquement
    impossible. Nouveau point `appartementNote`, sur l'herbe au sud du
    Premier appartement.
  - En Normandie, Poulpette trouve l'appartement de chatChoux et Choupisson
    vide (déménagé) : une note sur la table (« Diplôme ESIGELEC — à
    récupérer ! ») la pousse vers l'ESIGELEC.
  - `travelTo()` et `enterMap()` généralisés pour gérer une 3e destination
    (auparavant câblés en dur pour Guilis/Dodo seulement).
  - Carte du monde : nouvelle destination « Normandie » (★★☆).
- **`SAVE_VERSION` 6 → 7** : nouveau champ `quests.capNormandie`
  (`{ stage, step }`, même format que les quêtes existantes), migration
  `6 → 7` qui l'ajoute par défaut (`{ stage: "none", step: 0 }`) aux
  sauvegardes existantes.
- `GAME_DESIGN.md` mis à jour (sections 1, 4, 6, 7) avec le nouveau
  déclencheur et la description de l'appartement de chatChoux et
  Choupisson (murs blancs, canapé anthracite, meuble télé gris, petite télé
  noire — pour le pixel-artist).
- Testé sous Chromium (6 scénarios, sans erreur console) : migration d'une
  sauvegarde v6, indice de Grosse Marmotte, déclenchement de la quête par la
  photo, révélation du lieu, lecture de la note, rendu visuel du nouveau
  ponton.
- **Corrections après revue `tech-lead`** :
  - 🔴 `worldMap.unlocked` ne se mettait pas à jour au moment précis de la
    révélation de Grosse Marmotte (aucune vraie transition de carte à ce
    moment-là) : Normandie restait verrouillée sur la carte du monde tant
    que le joueur n'avait pas changé de carte au moins une fois. Corrigé
    (`this.worldMap.unlocked.add("normandie")` dans le callback de
    révélation) et vérifié sous Chromium avec le scénario exact signalé
    (parler à Grosse Marmotte puis, sans transition de carte, marcher jusqu'au
    ponton et ouvrir la carte du monde).
  - 🔶 Ajout d'un éditeur `capNormandie` (état/étape) et de deux scénarios
    de test (« Photo à revoir », « Cap sur la Normandie ») dans la page
    `/debug`, comme pour `welcome`/`voyage`.
  - 🔶 Le trait pointillé de la carte du monde (route du Bato) ne reliait
    que Guilis↔Dodo ; il relie maintenant les destinations consécutives
    (Guilis→Dodo→Normandie).
  - 🟢 Nits : `sanitizeCapNormandie()` force `step = 3` quand `stage ===
    "done"` (cohérence avec `sanitizeVoyage`, sans effet aujourd'hui —
    rien ne met encore `capNormandie.stage` à `"done"`), `saveNow()`
    redondant retiré du callback de la note, style de la migration 6→7
    aligné sur l'idiome du fichier.

### 2026-09-26 — branche `claude/nerf-xp-progression`

- **On montait de niveau beaucoup trop vite avant la Normandie** : les
  récompenses XP des deux quêtes du tutoriel (« Bienvenue chez les Guilis »
  et « Cap sur l'île du Dodo »), à elles seules et sans tuer le moindre
  monstre, totalisaient déjà 145 XP — plus que le seuil du niveau 4 (120)
  sur une courbe où le niveau 2 ne demande que 20 XP. Rééquilibrage complet :
  - Récompenses de quête (`Game.ts`) : « Cap sur l'île du Dodo » passe de
    25/40/60 XP (étapes 1/3/4) à 5/5/10 XP. « Bienvenue chez les Guilis »
    reste à 20 XP (elle amène pile au seuil du niveau 2).
  - XP par monstre (`Monster.ts`, `MONSTER_KINDS`) : Chat 5 → 1 XP, Crabe
    15 → 3 XP. Chat sauvage et Mouette (Normandie uniquement, hors
    tutoriel) inchangés.
  - Résultat vérifié via `xpForLevel` (`stats.ts`) : même en tuant tous les
    monstres rencontrés une fois (4 Chats + 2 Crabes sur les Guilis, 3
    Crabes sur le Dodo, sans farmer les repops), le total atteint 59 XP en
    fin de tutoriel — juste sous le seuil du niveau 3 (60), donc « un peu
    plus que le niveau 2 » comme demandé. Un peu de farming au-delà ne fait
    plus que grignoter le niveau 3, plus l'envolée vers le niveau 5+
    d'avant.
  - `GAME_DESIGN.md` mis à jour (récompenses XP des deux quêtes, comparaison
    Chat sauvage/Chat) pour rester la source canonique.
- Aucun changement de `SaveData` / `SAVE_VERSION` (les champs XP/niveau
  existants restent au même format, seules les valeurs gagnées changent).
- **Retire la mention de la maison dans le dialogue de fin de « Cap sur
  l'île du Dodo »** : Grosse Marmotte ne promet plus « un coussin et des
  planches » pour la maison — l'amélioration de la maison est désactivée
  (voir `CLAUDE.md`, « Contenu retiré »), ce clin d'œil n'avait donc plus
  lieu d'être.

### 2026-09-26 — branche `claude/align-collisions-aseprite-assets`

- **Réaligne la zone d'embarquement du Bato sur les nouveaux assets
  Aseprite** : après la livraison des cartes peintes à la main
  (`claude/agent-aseprite`), audit visuel complet (grid overlay sur les PNG
  + `DEBUG.hitboxes` en jeu réel) des points de collision de l'île des
  Guilis, l'île du Dodo et l'intérieur de la maison. Arbres, rochers,
  récifs, murs, lit, établi et porte de la maison sont bien alignés avec le
  nouvel art. Seul le Bato (même coque réutilisée sur les deux îles)
  déborde d'environ 15-16 unités monde de chaque côté de sa tuile logique
  `Tile.Boat` : un joueur pouvait marcher visuellement sur le bateau sans
  déclencher le portail.
- Réintroduit un rectangle `boatZone` optionnel sur `GameMap`
  (`GuilisIsland`, `DodoIsland`), mesuré précisément sur les PNG. Le
  portail du Bato se déclenche désormais depuis `Tile.Boat` ou depuis une
  tuile `Tile.Pontoon` dans `boatZone` — jamais depuis une simple tuile de
  plage/eau peu profonde voisine qui chevaucherait seulement le rectangle.
- `DEBUG.hitboxes` (page `/debug`, triche « hitbox ») dessine maintenant le
  contour de `boatZone` quand la carte en a une, pour que ce mode de debug
  reflète la vraie zone d'interaction du Bato lors des prochains audits de
  collision.
- Aucun changement de `SaveData` / `SAVE_VERSION`.

### 2026-09-25 — branche `claude/agent-aseprite`

- **Changement de méthode pour les assets** : fin de la génération d'images
  par IA, tout est désormais dessiné au pixel près avec Aseprite dans Docker.
- Agent `pixel-artist` réécrit : pixel artist expert d'Aseprite (outil,
  contraintes du moteur lues dans le code, cycle construire/regarder/valider,
  intégration, provenance, fiches modèles des designs choisis).
- Plan de remplacement des assets (inventaire et 8 étapes) dans ROADMAP.md,
  Beta 1. Docs (`CLAUDE.md`, `README.md`, `public/assets/README.md`) mises à
  jour.
- **Fondations Aseprite dans le dépôt** : `.\ase.ps1` et `tools/aseprite/`
  (rapatriés du prototype `pixel-art`, plus utilisé), sources dans
  `assets-src/` (palette partagée, `build.ps1` qui construit et livre).
  Retrait de `assets-local-creation/` (scripts de génération IA) ; photos de
  la peluche, test de fumée et export de grille conservés ailleurs.
- **Zoom entier** : le monde est agrandi d'un nombre entier de pixels
  d'écran par unité (pixels réguliers) ; la hauteur visible varie un peu
  selon l'écran (≈ 11 cases au lieu de 10 sur un téléphone 1080p).
- **Poulpette en pixel art Aseprite** (étape 1) : les 8 planches IA (cadres de
  74 px) remplacées par des planches 48×48 dessinées sur 48 unités. Par
  rapport au prototype : dôme plus haut et plus clair (plus proche de la
  peluche et du concept 1), cœur des spirales en mauve clair (moins de
  « beignets »), profil redessiné (tentacule qui traîne derrière, un qui
  avance devant, visage sur la partie claire), marge d'au moins 1 px avec le
  bord du cadre dans toutes les frames, palette partagée `assets-src/palette.pxs`.
  `compare.lua` fait maintenant l'avant/après des 8 animations.
- **Île des Guilis en pixel art Aseprite** (étape 1) : `map_guilis.png`
  1280×768 (1 pixel = 1 unité) au lieu de 1920×1152 dessinée sur 1280×768.
  Grille recalculée identique au jeu, contrôlée case par case
  (`guilis.lua grille=<dump_map.ts>`). Gros arbres touffus, maison détaillée
  (lucarne, auvent rayé, lanterne, fumée, massifs de fleurs), Le Bato en
  barque de 3/4 au bout du ponton. `guilis.lua` est marqué `@livrable`.
- `Sprites.ts` (tailles 48/48 et 1280×768, commentaires) et provenance
  `assets.json` au format Aseprite pour ces 9 fichiers ; les autres assets
  restent en version IA.
- **Poulpette, 2e passe** (retour utilisateur sur la 1re passe : « trop
  ronde/compacte », yeux trop petits, attaque pas assez dynamique,
  articulation des tentacules qui cloche) : dôme agrandi (`rx` 11.5→13.5,
  `ryTop` 12→14, `ryBot` 9.5→11, vers l'esprit de la fiche modèle IA
  appréciée), yeux agrandis (4×4 → 5×5, plus rapprochés, reflet plus
  large). Tentacules repensés dans `poulpette.lua` : racines reculées sous
  le dôme (au lieu de naître collées à mi-hauteur), tige avant spirale
  allongée (grande courbe ample avant l'enroulement plutôt qu'un
  enroulement immédiat contre la tête), largeur de base élargie (raccord
  charnu), et surtout **fin du miroir strict gauche/droite** : le côté
  droit garde une petite variation propre à chaque membre (`RIGHT_JITTER`)
  pour casser la répétition mécanique qui donnait l'impression de
  tentacules « en plastique ». Attaque (face/dos/profil) largement plus
  ample (anticipation et impact ~doublés en amplitude d'écartement,
  d'enroulement et d'étirement). `poulpette.lua` régénéré avec `-Rig`
  (aucune retouche manuelle n'existait encore sur les `.pxs`), planches et
  PNG reconstruits et livrés, avant/après à la taille du jeu comparé à la
  1re passe livrée.
- **Poulpette, ajustement fin post-2e-passe** (retour utilisateur) : les deux
  tentacules avant légèrement rembobinées (`len` réduit sur les segments
  « cote » et « avant » de `FRONT_LEFT`), yeux encore agrandis (masque
  5×5 → 7×7).
- **Poulpette, 3e passe** (retour utilisateur : yeux « démoniaques », deux
  tentacules avant encore envahissantes, tentacules qui flottent sans
  toucher la tête sur `walk_side`) : nouvelle couleur partagée `Y` (blanc
  d'œil crème, `assets-src/palette.pxs`) et yeux restructurés — contour,
  grand blanc `Y`, petite pupille `E` centrée avec reflet `W`, au lieu d'un
  disque `E` presque plein. `FRONT_LEFT` (« cote »/« avant ») rembobiné une
  nouvelle fois (`len`, `w0` réduits, spirale qui s'enroule plus tôt).
  **Bug de raccord corrigé** : les racines de tentacules (`FRONT_LEFT` et
  `SIDE` dans `poulpette.lua`) tombaient hors de l'ellipse réelle de la tête
  (`px.sphere`) — un vide mesuré de 0,5 à 2,5 px selon le membre, surtout
  visible sur `walk_side`. Racines recalculées pour recouvrir le bord du
  dôme avec une marge, vérifié au zoom ×8/×10 sur toutes les frames de
  `walk_side` et `attack_side`.
- **Poulpette, 4e passe** (retour utilisateur sur capture d'écran : « pourquoi
  un demi-cercle et pas un cercle complet ? il fallait garder la même
  dimension du noir, mais augmenter le blanc à l'intérieur comme sur la
  peluche ») : bug de la 3e passe identifié (fond `Y` mal recouvert par une
  pupille `E` 7×7 mal centrée, donnant un résidu de blanc en croissant sur un
  bord au lieu d'un disque noir plein). Masques `EYE`/`EYE_SIDE` refaits :
  couleur `Y` retirée, disque `E` de nouveau plein et rond (même silhouette
  7×7 qu'avant, le noir ne rétrécit pas), deux reflets `W` distincts posés
  directement dessus (un gros en haut à gauche, un petit séparé), comme les
  deux touches de lumière sur l'œil de la peluche (`peluche_face.jpg`).
  Vérifié au zoom ×10 sur face et profil, planche complète des 8 animations.
- **La troupe en pixel art Aseprite** (étape 2 de la ROADMAP, Beta 1) :
  Grosse Marmotte, Petite chouette qui chante, Chat et Crabe redessinés,
  remplaçant leurs planches IA. Nouvelles rampes dans `assets-src/palette.pxs`
  (fourrure brune, toque/tablier, plumage rose, robe tigrée grise, carapace
  orange).
  - **Grosse Marmotte** (`assets-src/personnages/marmotte/marmotte.lua`) :
    80×80 × 4 frames (idle/respiration), pieds ligne 52 (`Npc.radius` = 12).
    Silhouette ronde façon boulangère, toque, tablier bordeaux, rouleau à
    pâtisserie tenu devant elle. Itéré : pattes ajoutées (elle flottait),
    rouleau invisible puis rendu visible (dessiné par-dessus le tablier),
    yeux redessinés ronds avec reflet (au lieu de losanges).
  - **Petite chouette qui chante** (`assets-src/personnages/chouette/chouette.lua`) :
    64×64 × 4 frames (chante/balancement), pieds ligne 44. Plumage rose,
    ailes repliées pointant vers le bas (un premier essai les écartait à
    l'horizontale façon chauve-souris, rejeté à l'aperçu), aigrettes, masque
    facial crème, yeux ronds.
  - **Chat** (`assets-src/monstres/chat/chat.lua`) : 48×48 × 4 frames (trot),
    pattes ligne 35 (`MONSTER_KINDS.chat`, rayon 11). Robe tigrée grise,
    pattes et poitrail blancs, queue enroulée. Bug corrigé : une rayure
    tombait sur le ventre blanc et se lisait comme un bouton — les rayures ne
    se posent plus que sur les pixels déjà fourrure.
  - **Crabe** (`assets-src/monstres/crabe/crabe.lua`) : 48×48 × 4 frames
    (trot), pattes ligne 34 (`MONSTER_KINDS.crabe`, rayon 10). Carapace ronde
    orange, pinces **levées** en V au-dessus du corps comme la fiche modèle
    (un premier essai les tendait à l'horizontale, angle corrigé vers la
    verticale après comparaison).
  - Les quatre validés par un test de fumée Chromium (émulation téléphone
    915×412, densité 2,625) : captures en jeu sur l'île des Guilis et l'île
    du Dodo, aucune erreur console.
- **La troupe, reprise complète** (premier essai ci-dessus **rejeté** par
  l'utilisateur : « Ho non ça ne va pas du tout... Aucun ne va. Il aurait
  mieux fallu reprendre les assets actuels et en faire des vrais pixel art à
  ce niveau-là »). Diagnostic : formes trop schématiques (primitives
  génériques appliquées mécaniquement, esprit « boule + tubes courts » de
  Poulpette plaqué sur des sujets qui demandaient plus de détail) et
  silhouette/pose trop éloignées des PNG IA remplacés. Les 4 scripts Lua
  réécrits en profondeur après étude détaillée de chaque PNG IA d'origine
  (zoom ×6/×8 par frame), visant un niveau de détail intermédiaire proche de
  l'IA plutôt que le minimalisme de Poulpette.
  - **Grosse Marmotte** : rouleau à pâtisserie désormais tenu par la main
    levée (dessiné après le bras, invisible sinon — il était caché dans un
    essai intermédiaire), tablier à grande bavette avec pois de farine et
    liens noués sur les hanches (au lieu d'une ellipse sans structure),
    pieds clairs distincts avec griffes, oreilles qui dépassent sous la
    toque avec intérieur rose, truffe et joues roses.
  - **Petite chouette qui chante** : aigrettes fines et incurvées
    **rattachées au bord réel du corps** (elles partaient plusieurs pixels
    au-dessus de la silhouette dans le 1er essai, d'où la lecture « cornes
    flottantes ») ; masque facial réduit et décalé vers le bas pour laisser
    un bandeau rose net sur le front (le masque couvrait presque toute la
    tête) ; ailes avec pointe de plume assombrie ; ventre à dégradé.
  - **Chat** : marque en « M » continue sur le front (segments qui se
    touchent, contre quelques points épars quasi invisibles à la taille du
    jeu) ; rayures obliques sur les flancs ; queue à anneaux sombres
    alternés (calculés le long du tracé du tube) ; intérieur d'oreille rose ;
    moustaches blanches ; petit nez rose et sourire net (le 1er essai
    utilisait deux points de contour qui se lisaient comme deux taches
    noires disjointes).
  - **Crabe** : pinces **ouvertes** en V, chacune avec deux doigts distincts
    (un long extérieur courbe, un court intérieur), séparés par un point
    d'articulation et une paume claire — le 1er essai les fermait en simple
    mitaine ronde sans doigts. Yeux ronds directement sur le bord de la
    carapace (le 1er essai les plaçait à l'endroit où les pinces auraient dû
    s'attacher, illisible). Joues rosées ajoutées, pattes à deux segments
    (jointure visible) au lieu de simples pointes.
  - Deux bugs de bibliothèque/script corrigés au passage : `Canvas:set`/`get`
    (`pixel.lua`) n'arrondissaient pas les coordonnées fractionnaires à
    l'entier, ce qui aliasait un pixel loin de sa position voulue sans
    erreur (yeux de Grosse Marmotte projetés à l'autre bout du sprite) — corrigé
    à la source, bénéficie à tous les scripts futurs. `fillEllipse` (script
    Crabe) ne peignait que sur des pixels déjà occupés, empêchant de
    dessiner les yeux qui débordent légèrement de la silhouette.
  - Nouvelles teintes dans `assets-src/palette.pxs` : museau/oreille et
    truffe/joues de Grosse Marmotte, intérieur d'oreille/nez du Chat, joue du
    Crabe.
  - Comparaisons à 3 colonnes (IA original / 1er essai rejeté / nouvel
    essai) générées pour les quatre (`compare.lua` dans chaque dossier).
  - Revalidé par `npm run build` et un test de fumée Chromium (recette
    CLAUDE.md, conteneur unique) : les 4 PNG chargés sans erreur
    console/réseau, personnages visibles sur l'île des Guilis.
  - **2e essai (Marmotte, Chouette, Chat, Crabe) REJETÉ** : « tu vois bien
    que ça ne va pas du tout... tu essaies de dessiner sur une trop petite
    zone [...] réduis la taille des pixels en eux-mêmes, et agrandis la
    zone de dessin pour avoir du 1 pour 1 ». Diagnostic : les 4 personnages
    étaient dessinés au 1:1 (résolution native = taille affichée en jeu),
    convention suivie pour Poulpette — mais `SpriteDef` (`Sprites.ts`)
    sépare déjà `frameWidth`/`frameHeight` (résolution du PNG livré) de
    `drawWidth`/`drawHeight` (taille affichée, en unités monde) ; c'est déjà
    comme ça que fonctionnaient tous les anciens assets IA.
  - **3e essai (Marmotte, Chouette, Chat, Crabe)** : chaque personnage
    redessiné à **3× la résolution d'affichage** (Marmotte 240×240,
    Chouette 192×192, Chat et Crabe 144×144), `drawWidth`/`drawHeight`
    inchangés (80×80, 64×64, 48×48, 48×48) — le moteur réduit au plus
    proche voisin (`ctx.imageSmoothingEnabled = false`), ratio entier exact
    donc downscale net sans moiré (vérifié avec un script de contrôle
    dédié : extraction d'une frame, downscale identique à celui du moteur,
    zoom de contrôle du résultat réduit — pas seulement du dessin en haute
    résolution). Même construction géométrique que le 2e essai (poses déjà
    validées : rouleau tenu, ailes repositionnées, rayures/moustaches,
    pinces ouvertes), toutes les coordonnées/rayons multipliés par 3, avec
    plus de détail permis par la résolution (texture de fourrure/plumage/
    carapace, doigts et griffes distincts, plis de la toque, degradé du
    ventre de la Chouette plus fin, pois de farine plus nombreux).
  - **Leçon retenue en cours de route** : un reflet d'œil (« W ») d'un seul
    caractère natif ne survit pas au downscale plus-proche-voisin (trop fin,
    l'échantillon peut tomber à côté) — vu sur la Chouette, corrigé en
    élargissant à 2 caractères (« WW »), puis appliqué d'emblée au Chat et
    au Crabe.
  - `Sprites.ts` et `assets.json` mis à jour (`frameWidth`/`frameHeight` à
    la résolution native ×3, `drawWidth`/`drawHeight` inchangés) pour les
    4 fichiers. Chaque personnage livré, buildé et testé (smoke Chromium,
    recette CLAUDE.md) individuellement avant de passer au suivant ;
    `scripts/smoke_troupe.mjs` (généralisation de l'ancien
    `smoke_marmotte.mjs`, contexte neuf + `addInitScript`) place Poulpette
    à côté de chaque personnage sur sa carte.
  - Comparaisons à 3 colonnes (IA original / 2e essai rejeté / 3e essai
    downscalé à la taille d'affichage réelle) régénérées pour les quatre.
  - **3e essai jugé insuffisant** (« niveau résolution on est mieux, mais ce
    n'est toujours pas ressemblant aux images IA »).
  - **4e essai : décalque de la fiche IA d'origine.** Les PNG IA exacts
    (`git show 96a0728:public/assets/…`, frames 106/106/87/117 px) sont
    rangés comme fiches strictes dans `reference/` à côté de chaque script.
    Carte de pixels relevée en texte, teintes exactes reprises dans
    `palette.pxs` (sections Marmotte, Chouette, Chat, Crabe réécrites ; le
    Chat passe du gris lavande au gris neutre de la fiche, la chouette prend
    son contour bleu nuit, le crabe ses oranges). Chaque zone relevée à la
    main en coordonnées de la fiche, peinte à la résolution native avec la
    nouvelle brique `px.tracer` (`pixel.lua` : courbes de Catmull-Rom,
    ellipses, traits effilés, aplats restreints à une teinte ou à un masque,
    contour intérieur d'épaisseur fixe). Aucun pixel de la fiche copié ni
    réduit.
    - Marmotte : toque à deux bouffants inclinée, oreilles rondes à
      intérieur rose, grands yeux à reflet, museau crème, truffe, bouche
      ouverte avec une dent et la langue, joues, tablier blanc à farine et
      bretelles, main gauche sombre posée sur le tablier, rouleau en
      diagonale tenu par la main droite, queue, pieds sombres.
    - Chouette : contour bleu nuit, aigrettes, disques crème du visage,
      grands yeux à fond plat et paupière rose, bec jaune ouvert, ventre
      rose clair, ailes à bout prune, pattes orange, **notes de musique**
      (présentes sur la fiche, elles montent d'une frame à l'autre).
    - Chat : debout de trois quarts, oreilles droites, grands yeux noirs à
      reflet en étoile, « M » sur le front, rayures, museau clair et sourire
      en « w », moustaches, plastron en pointe, queue dressée enroulée,
      quatre pattes blanches.
    - Crabe : grosse boule orange (liseré clair en haut à gauche, ombre en
      bas à droite), pinces en moufle levées, petite pince repliée sur le
      flanc, yeux à reflet, joues, sourire, six pattes effilées.
    - Écarts volontaires : pas de clignement dans les cycles de marche du
      Chat et du Crabe (air endormi / clignotement en jeu).
    - Outils de comparaison `assets-src/cote_a_cote.lua` (fiche et sprite
      côte à côte à la taille du jeu) et `assets-src/cote_zoom.lua` (zoom
      d'une zone). `smoke_troupe.mjs` passe en émulation téléphone
      (915×412, densité 2,625). `npm run build` et test de fumée après
      chaque personnage : aucune erreur console/réseau.
- **Coquillage (icône du Sac) en pixel art Aseprite** (étape 3, premier
  objet) : décalque de la fiche IA (`assets-src/objets/coquillage/`), natif
  68×68 affiché sur 26 px CSS (1 pixel natif = 1 pixel réel à densité
  2,625), 13 teintes relevées sur la fiche ajoutées à `palette.pxs`.
- **Huîtres (ressource des Guilis) en pixel art Aseprite** (étape 3) :
  décalque de la fiche IA (`assets-src/objets/huitre/`), natif 90×90
  affiché sur 30×30 unités monde inchangées (1 pixel natif = 1 pixel réel
  avec le zoom entier 3), 18 teintes de la fiche ajoutées à `palette.pxs`.
- **Beignet (icône du Sac) en pixel art Aseprite** (étape 3) : décalque de la
  fiche IA (`assets-src/objets/beignet/`), natif 68×68 sur 26 px CSS, trou
  transparent ; 5 teintes ajoutées (les derniers caractères libres de
  `palette.pxs`).
- **Cassonade (icône du Sac) en pixel art Aseprite** (étape 3) : décalque de la
  fiche IA (`assets-src/objets/cassonade/`), natif 68×68 sur 26 px CSS, rampe
  de 10 roses en palette locale dans `item_cassonade.pxs`.
- **Plant de cassonade (ressource du Dodo) en pixel art Aseprite** (étape 3,
  qui est ainsi terminée) : décalque de la fiche IA
  (`assets-src/objets/node_cassonade/`), natif 90×90 sur 30 unités, les 30
  teintes de la fiche en palette locale dans `node_cassonade.pxs`.
- **Île du Dodo en pixel art Aseprite** (étape 4, première moitié) :
  `map_dodo.png` 1152×832 (1 pixel = 1 unité) au lieu de 1728×1248 dessinée
  sur 1152×832. Composition décalquée de l'ancienne carte IA (lagon, barrière
  de récifs en diagonale avec ses 3 passages, jardin de mousse et fougères,
  ponton et Bato) ; eau, sable, herbe, arbres, ponton repris des Guilis.
  `assets-src/cartes/dodo/dodo.lua` : grille recalculée et comparée à
  `grille_dodo.json` (export du jeu), et contrôle au pixel que l'eau profonde
  et chaque obstacle tombent sur leur case (le build échoue sinon).
- **Intérieur de la maison en pixel art Aseprite** (étape 4, qui est ainsi
  terminée) : `map_maison.png` 448×288 (1 pixel = 1 unité) au lieu de 896×576
  dessinée sur 448×288. Composition décalquée de l'ancienne carte IA (lit en
  haut à gauche, étagère et cadre au mur, établi et outils à droite, tapis de
  corde spiralée au centre, porte et paillasson en bas).
  `assets-src/cartes/maison/maison.lua` : grille et points d'interaction
  recalculés et comparés à `grille_maison.json` (export du jeu), contrôle au
  pixel des murs, de la porte et des meubles sur leurs cases (le build échoue
  sinon).
- **Icône de l'application en pixel art Aseprite** (étape 5) : les trois
  icônes PWA (`public/icons/icon-192.png`, `icon-512.png`,
  `icon-maskable-512.png`, noms et tailles inchangés) sont une grille 64×64
  agrandie ×3 et ×8 au plus proche voisin. Poulpette y est la frame 1 de
  `poulpette_idle` validée, posée pixel pour pixel (plus l'ancienne Poulpette
  IA) ; le fond « La vague » est décalqué de l'icône IA (sable, écume, mer
  turquoise, bulles-cristaux, scintillements). Poulpette tient dans la zone
  sûre de 80 % de l'icône maskable. Sources `assets-src/icones/pwa/`
  (`build.ps1 -Livrer`), provenance sous la clé `icones` de `assets.json`.
  **Plus aucun asset livré n'est issu de l'IA.**

### 2026-09-24 — branche `claude/debug-page-development-42rwqi`

- **Page `/debug`** (`debug.html` + `src/debug/main.ts`), outil de
  développement utilisable au téléphone. Accès en jeu, même en PWA plein
  écran sans barre d'adresse : **5 taps sur le numéro de version** en bas à
  gauche. On y trouve :
  - infos de build (version, commit, date) et de sauvegarde ;
  - scénarios de test en un tap (nouvelle partie, tutoriel prêt à rendre,
    voyage à lancer, arrivée sur le Dodo, cassonade à rapporter, fin de
    l'Alpha) ;
  - édition de Poulpette (niveau, XP, PV), du Sac, des quêtes, des PNJ
    rencontrés, de la carte et de la position (téléportation, Normandie
    comprise), du Bato, de la maison, des ressources/monstres/messages
    déjà vus, des réglages ;
  - **triches en jeu** : invincible, un coup un KO, traverser les murs,
    monstres figés, Propulsion sans recharge, vitesse ×0,5 à ×3, hitbox et
    collisions, infos à l'écran (FPS, tuile, position). Rangées sous leur
    propre clé `poulpette_debug`, hors de `SaveData` : pas de bump de
    `SAVE_VERSION`. Le jeu affiche « 🛠 triches actives » tant qu'elles
    touchent au gameplay ;
  - test de chaque son et du vibreur ;
  - sauvegarde brute JSON : copier, télécharger, importer (validé par le
    chargeur du jeu) ou écrire tel quel (tests de migration), copies de
    secours ;
  - **supprimer la sauvegarde**, tout effacer, forcer la mise à jour
    (vide le cache du service worker) ; infos sur l'appareil.
- Le jeu se recharge sans sauvegarder quand `/debug` modifie la partie dans
  un autre onglet (clé signal `poulpette_debug_signal`) ou au retour arrière
  depuis `/debug` (cache du navigateur), pour que l'autosave n'écrase rien.
- Avant chaque écriture, `/debug` met la partie de côté dans
  `poulpette_save_backup_debug` (bouton « Restaurer »). Le jeu relit aussi la
  clé signal avant chaque autosave, pour ne jamais écraser une écriture de
  `/debug` arrivée avant l'événement `storage`.
- `/debug` fonctionne hors ligne (précaché, exclu du repli vers
  `index.html`) et en production (route dans `staticwebapp.config.json`).

### 2026-09-24 — branche `claude/game-design-summary-md-9ncnob`

- **`GAME_DESIGN.md`** : le game design (histoire, personnages, objets,
  cartes, liaisons entre cartes, quêtes, noms figés) est extrait de
  `CLAUDE.md` vers ce nouveau fichier, référence canonique que tout agent
  doit lire avant de nommer/écrire du contenu de jeu.
- **Fil narratif chatChoux et Choupisson** : le but ultime de Poulpette
  (retrouver une chouette et un hérisson perdus de vue), révélé par la Grosse
  Marmotte une fois les quêtes actuelles terminées, avec un mécanisme façon
  Mario (« raté de peu ») pour enchaîner les futures cartes. Design
  uniquement pour l'instant : le dialogue de révélation n'est pas encore
  écrit dans le code.
- **Piquotin renommé en Crabe**, de bout en bout (id de code, sprite,
  placeholder recoloré en orange, docs). Aucun impact sur les sauvegardes
  existantes.
- **Normandie, troisième carte** : implémentée (60×44 tuiles, mer au nord
  reliée à la Mer des Bulles, bocage sur les autres bords via une nouvelle
  tuile solide `Tile.Hedge`, 4 bâtiments posés en dur sans fonction de
  gameplay). Peuplée de deux nouveaux monstres extérieurs : **Chat sauvage**
  (variant plus corsé du Chat) et **Mouette** (nouveau comportement aérien à
  piqué télégraphié — la machine à états du Crabe est généralisée en
  `updateCharger()` pour être partagée par les deux). Pas encore accessible
  en jeu normal (aucun trajet en bateau, aucun PNJ) : uniquement en pointant
  `currentMap: "normandie"` dans une sauvegarde. `MapId` élargi sans bump de
  `SAVE_VERSION` (ajout de contenu, pas de changement de format).
- Documentation du lore de Normandie encore à moitié posée : bâtiments
  (Premier appartement, ESIGELEC + « Devoir surveillé », Rotomagus, Boucherie
  de Yoann), PNJ Geoffrey/Yoann/Vaches, DST de math et la catégorie
  « Objets uniques légendaires » — tout ça dans `GAME_DESIGN.md`, rien dans
  le code.
- **Corrige un bug préexistant découvert pendant cette session** : un monstre
  chasseur (Chat, Chat sauvage...) dont la distance à Poulpette tombe
  exactement à 0 (position strictement confondue) produisait une division
  par zéro (`NaN`), figeant le monstre et faisant disparaître le rendu des
  tuiles de la carte le temps que ça dure. Reproduit sur l'île des Guilis
  avec le Chat d'origine, donc totalement indépendant de Normandie ; non
  atteignable en jeu normal (il faudrait spawn littéralement sur la position
  d'un monstre). Garde-fou `distToPlayer || 1` sur la poursuite simple.

### 2026-09-24 — branche `claude/icones-objets`

- **Icônes des objets en pixel art**, dans le style du jeu : Coquillage,
  Beignet de Guili et Cassonade dans le Sac (le panneau affiche désormais les
  icônes, la pastille de couleur reste en repli), bancs d'huîtres et plants de
  cassonade sur les cartes. Livrés à la résolution native de leur dessin.

### 2026-09-24 — branche `claude/icone-pwa`

- **Vraie icône d'application** : « La vague » (Poulpette qui sort de l'eau
  turquoise parmi les bulles), choisie parmi cinq propositions. Générée en
  local (`assets-local-creation/gen_icone.py`), grille de pixels retrouvée
  pour des bords nets. Manifeste : icônes `any` 192 et 512, et une icône
  `maskable` 512 séparée (Android uniquement, pas d'icône Apple ni desktop).
- Retrait du générateur d'icônes placeholder (`npm run icons`), qui aurait
  écrasé la vraie icône.

### 2026-09-24 — branche `claude/zone-attaque`

- **Zone d'attaque de Poulpette rétablie** avec les sprites (elle n'était
  dessinée que par le placeholder de l'Alpha). Elle montre désormais la
  portée réelle du coup : éventail translucide à bord net, rayon + 26 unités,
  ±100° devant elle, orienté comme au début du coup, estompé en 0,3 s.
  Portée et angle partagés entre le dessin et le calcul du coup
  (`ATTACK_REACH`, `ATTACK_MIN_DOT` dans `Player.ts`).

### 2026-09 — branche `assets/poulpette-marche` (en cours)

- **Direction artistique fixée** : pixel art cozy en vue 3/4 façon Stardew,
  après l'abandon des sprites 32×32 puis de la feutrine.
- **Cartes peintes** : l'île des Guilis est dessinée par une image de fond
  unique générée à partir de sa grille de collision (`MAP_BACKGROUNDS`,
  `SpriteBank.drawBackground`). Nouvelle tuile solide `Tree` (seul le tronc
  bloque). Sans carte livrée, le rendu par tuiles de l'Alpha revient.
- `map_guilis.png` passe en 1920×1152 (dessinée sur 1280×768 unités), style riche (Qwen-Image-Edit, génération
  unique à 48 px/case, denoise 0,9).
- **Île du Dodo peinte** (`map_dodo.png`, 1728×1248 dessinée sur 1152×832 unités) : lagon à nénuphars,
  jardin de mousse à fougères, barrière de récifs en rochers. 9 arbres ajoutés
  à la grille (tronc solide), loin des Crabes, de la chouette et du jardin.
- **Poulpette en pixel art**, d'après la peluche (concept 1) : marche dans les
  quatre directions, repos, attaque et propulsion, animées par rebonds. Cadres
  de 48 px au lieu de 32. Attaque orientée : vers le bas, vers le haut (de dos)
  et de côté (fente de profil, miroir pour la gauche) ; repli sur l'attaque de
  face si une planche orientée manque.
- **Grosse Marmotte, Petite chouette qui chante (rose), Chats et Crabes en
  pixel art**, animés : Grosse Marmotte respire, la chouette se balance en
  chantant, chats et crabes trottinent et se retournent selon leur direction
  (plus vite pendant la charge du crabe). « ! » des PNJ et barre de vie des
  monstres replacés au-dessus des sprites.
- **Netteté sur téléphone** : canvas à la densité réelle de l'écran (jusqu'à
  3× au lieu de 2×, `image-rendering: pixelated`), personnages livrés à la
  résolution native de leur dessin, cartes à 48 px/case (64 pour la maison).
- **Intérieur de la maison peint** (`map_maison.png`, 896×576 dessinée sur
  448×288 unités) : parquet, lit à
  courtepointe, établi et ses outils, tapis tressé, porte et paillasson.
- Une carte peinte n'est affichée que si sa taille correspond exactement à
  celle de sa carte (garde-fou pour les pièces agrandies de la maison).
- Génération des assets désormais 100 % locale avec Claude :
  `pixel-generator.md` remplacé par `assets-local-creation/README.md` ;
  `assets-manifest.json` et `assets:check` deviennent obsolètes.

### 2026-09-02 — Cassonade inatteignable sur l'île du Dodo

- **Corrige un plant de cassonade placé sur une tuile d'eau profonde**
  (`DodoIsland.sugarSpots[2]`, signalé par l'utilisateur en test sur
  téléphone : le nœud était visible mais impossible à ramasser, coincé dans
  la bordure de la carte). Repositionné sur une tuile de mousse accessible
  (29.5, 4.5) au lieu de (32.5, 4.5). Vérification systématique des autres
  points fixes (monstres, PNJ, huîtres) : aucun autre cas.

### 2026-09-02 — branche `claude/disable-house-upgrade-jj9qvf`

- **Amélioration de la maison désactivée** : trop facile à obtenir avec
  seulement deux îles. Le code reste en place (`HousePanel`, `upgradeHouse()`,
  `HOUSE_UPGRADES`) mais l'établi affiche désormais un message d'attente au
  lieu d'ouvrir le panneau. `houseLevel` reste bloqué à 1.
- **Pincefort, Gloutonet, Perle et Algue croquante retirés du jeu** (code,
  sprites du manifest et références supprimés, pas juste désactivés). Ces
  noms sont libres pour de futurs ennemis/objets. La quête « Cap sur l'île du
  Dodo » ne demande plus que de récolter la cassonade (ne demande plus de
  chasser de Gloutonets). Dialogues et récompenses ajustés en conséquence.
- `assets-manifest.json` réduit à 36 fichiers / 57 frames (suppression des
  entrées des sprites retirés).
- Aucun changement de `SaveData` / `SAVE_VERSION` : le champ
  `VoyageQuest.gloutonets` reste dans le format de sauvegarde (toujours à 0,
  ignoré par le jeu) pour ne pas casser les sauvegardes existantes ; les
  anciens objets `algue`/`perle` en inventaire sont silencieusement ignorés
  au chargement.
- **Nouvel effet de sieste** : taper sur le lit déclenche désormais un fondu
  bleu nuit (jamais totalement opaque) avec un 💤 qui monte au-dessus de
  Poulpette pendant ~1,4 s, avant de restaurer les PV au max. Contrôles
  neutralisés pendant l'effet, sur le même modèle que le fondu de transition
  entre cartes.
- **Ressources et monstres à usage unique** : les ressources ramassables
  (huîtres, cassonade) ne repoussent plus jamais une fois prises. Les
  monstres de l'île des Guilis (le tutoriel) ne réapparaissent plus une fois
  tués — l'île du Dodo garde son respawn habituel. Aucun changement de
  `SaveData` : `nodesTaken`/`spawnsKilled` gardent le même format, seule la
  logique de relecture change.
  - Rattrapage de la quête tutoriel : un joueur qui tue des Chats avant de
    parler à Grosse Marmotte voit désormais ses kills comptés au démarrage
    de la quête (les Chats ne repoussant plus, sans ce rattrapage la quête
    pouvait devenir incomplétable — trouvé en revue `tech-lead`).
  - `SaveManager.sanitizeTimestamps` clampe désormais une date future
    (horloge d'appareil mal réglée) à « maintenant » au lieu de supprimer la
    clé, pour ne jamais faire réapparaître une ressource/un monstre censé
    être définitivement pris/tué.

### 2026-09-02 — branche `claude/game-names-list-pug0fa`

- Renommage de trois noms figés du jeu : le monstre « Chatouilleux » devient
  « Chat » (id `chat`), le bateau « La Coquillette » devient « Le Bato »,
  l'objet « Sucrebulle » devient « Cassonade » (id `cassonade`).
- Migration de sauvegarde v5 → v6 (`SaveManager.ts`) : réécrit les anciennes
  clés `sucrebulle` (inventaire, quête du voyage, repousse des nœuds de
  récolte) vers `cassonade`.
- Documentation dans `CLAUDE.md` de la liste exhaustive des noms figés du jeu
  (PNJ, monstres, objets, cartes) avec leurs ids de code, pour éviter les
  divergences lors de futurs renommages.

### 2026-09-02 — Dégradé de la bordure des cartes

- Adoucit la bordure des cartes (Île des Guilis, Île du Dodo) : l'eau
  profonde (bloquante) touchait directement le sable, créant une limite
  brutale. Ajout de `GameMap.addShallowShoreline()` : convertit en eau peu
  profonde (praticable, ralentissante — comme la lagune de l'île du Dodo)
  toute eau profonde à 2 tuiles ou moins de la terre ; les récifs restent
  une barrière solide et ne sont jamais adoucis. L'eau profonde plus au
  large reste la vraie limite infranchissable.
- Aucun changement de `SaveData` / `SAVE_VERSION` (génération procédurale
  uniquement, pas de format de sauvegarde touché).

### 2026-09-02

- Ajout de la convention de session dans `CLAUDE.md` (branche dédiée par
  session, PR obligatoire vers `staging` en fin de session).
- Ajout du skill `end-session` : checklist de clôture propre d'une session
  (doc à jour, `CHANGELOG.md`, build, PR, archivage).
- Ajout de ce `CHANGELOG.md`.
- Merge de `staging` (clôture de l'Alpha) dans la branche de session ; fusion
  de la section « Déroulé d'une session » de `CLAUDE.md` avec la nouvelle
  convention (PR obligatoire vers `staging`, plus de merge direct).
