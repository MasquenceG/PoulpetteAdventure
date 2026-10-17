# 🗺️ Feuille de route — Poulpette Adventure

Plan par itérations. Chaque itération est jouable, déployée sur **staging** d'abord,
puis promue en production sur demande. Les agents Claude utiles sont notés par phase.

> **État au 2 septembre 2026 — l'Alpha est terminée et en production.**
> Les itérations 0, 1 et 2 sont livrées, testées sur téléphone et promues sur
> `main` (commit `af3f8be`, `GAME_VERSION` 0.3.0-alpha2, `SAVE_VERSION` 5).
> La suite du travail commence à l'**itération 3 — Beta 1**.

## ✅ Itération 0 — Pre-Alpha « ça bouge »

**Objectif : une boucle de jeu jouable de bout en bout, uniquement en placeholders.**

- [x] Projet Vite + TypeScript strict, PWA installable (manifest + service worker).
- [x] Île des Guilis générée en tuiles colorées (eau, sable, herbe, maison, ponton).
- [x] Poulpette (rond blanc) : joystick dynamique, collisions, caméra.
- [x] Bouton d'attaque, un type de monstre (carré rouge) avec poursuite, PV, loot.
- [x] PNJ Guili (rond vert) : tap → dialogue avec pause du jeu (tutoriel).
- [x] Inventaire placeholder (bouton en haut à droite, pause).
- [x] Sauvegarde localStorage versionnée + chaîne de migrations.
- [x] Pipeline GitHub Actions → Azure SWA (staging / production) + `github-init.md`.
- [x] Agents Claude : game-master, cloud-architect, senior-developer, tech-lead.

**Agents utilisés** : cloud-architect (pipeline), senior-developer (implémentation).

## ✅ Itération 1 — Alpha 1 « le cœur du RPG »

**Objectif : les systèmes RPG de base, toujours en placeholders.**

- [x] Statistiques de Poulpette (PV max, force, vitesse), cap niveau 5, onglet « Poulpette ».
- [x] Inventaire réel : 4 objets, algues ramassables sur la carte (repousse 120 s),
      consommation au tap (algue +1 PV, beignet soin complet).
- [x] Système de quêtes simple : onglet « Quêtes », quête « Bienvenue chez les
      Guilis » donnée par Guili (dialogues selon l'avancement, récompense).
- [x] 3 types de monstres (Chatouilleux, Pincefort, Piquotin chargeur télégraphié),
      réapparition par point de spawn, équilibrage chiffré par le game-master.
- [x] XP et niveaux (bandeau + anneau doré), compétence Propulsion (appui long ⚔,
      dash invulnérable 3 tuiles, cooldown 3 s).
- [x] Migration de sauvegarde v1 → v2 + robustesse (sauvegardes corrompues
      normalisées, copie de secours si version future) — testée sous Chromium.

**Agents utilisés** : game-master (spec chiffrée complète), senior-developer
(implémentation), tech-lead (revue : 🔶 → correctifs de robustesse appliqués).

## ✅ Itération 2 — Alpha 2 « le hub et le monde »

**Objectif : l'île des Guilis devient un vrai hub.**

- [x] Intérieur de la maison : lit (sieste), établi, pièce qui s'agrandit ;
      améliorations niveaux 2 et 3 payées en coquillages, perles, algues et
      sucrebulle (PV max +1 puis +3, Propulsion rechargée en 2,2 s).
- [x] **La Coquillette** au ponton et la carte du monde « La Mer des Bulles » :
      marqueurs tapables, fiche de destination, voyage gratuit dans les deux sens.
- [x] Système multi-cartes : classe de base `GameMap`, tuiles-portails avec
      verrou anti-rebond, fondu de transition, sauvegarde de la carte courante,
      ressources et réapparitions suivies par carte.
- [x] **Île du Dodo** (36×26) : lagune de haut-fonds ralentissants, barrière
      de récifs à passages, jardin de sucrebulle, la **Petite chouette qui chante**, et le
      **Gloutonet** — premier ennemi à distance (bulles télégraphiées).
- [x] Sons placeholder WebAudio (15 bips, aucun asset) et vibrations limitées à
      une toutes les 250 ms ; réglages Sons / Vibrations dans l'onglet Poulpette.
- [x] Quête « Cap sur l'île du Dodo » en 4 étapes ; cap de niveau porté à 8 ;
      bancs d'huîtres sur l'île des Guilis ; migration de sauvegarde v2 → v3.

**Agents utilisés** : game-master (spec chiffrée : cartes, monstre, équilibrage),
**narrative-designer** (Fête des Bulles, noms des lieux, tous les dialogues),
senior-developer (implémentation), tech-lead (revue avant merge).

### ✅ Finition de l'Alpha (retours de test sur téléphone)

- [x] **Un seul fondu** au changement de carte : la courbe alpha était inversée,
      l'écran révélait l'ancienne carte avant de re-noircir. Durée 0,9 s.
- [x] **Messages de zone à usage unique** (nom du lieu, ambiance de la maison,
      embarquement) mémorisés dans la sauvegarde ; migration v3 → v4. Le message
      du bateau verrouillé, lui, se répète : il explique pourquoi rien ne se passe.
- [x] **Bouton de fermeture des panneaux réparé** : les boutons ⚔ et 🎒,
      invisibles mais toujours à l'écoute, avalaient les taps destinés au panneau
      (le ✕ de la carte du monde tombait pile sous 🎒). `TouchControls.inputMode`
      neutralise le HUD selon ce qui est ouvert.
- [x] **Renommages** : Guili → **Grosse Marmotte** (marron), île des Ronrons →
      **île du Dodo**, Tonton Ronron → **Petite chouette qui chante** (rose),
      Dodo en difficulté ★☆☆. Migration v4 → v5 (les identifiants renommés
      vivaient dans la sauvegarde).
- [x] Promotion en **production** (`staging` → `main`) sur demande de l'utilisateur.

### Reporté de l'Alpha 2 vers plus tard

- **Marmite et recettes** (cuisiner ses beignets) : proposé par le game-master,
  hors périmètre de la feuille de route pour cette itération.
- **Commande du jour** d'un PNJ (échange répétable avec cooldown réel).

## Itération 3 — Beta 1 « les vrais assets »

**Objectif : remplacer les placeholders par du pixel art cozy en vue 3/4 façon
Stardew Valley, dessiné au pixel près avec Aseprite.**

**Changement de méthode (25/09/2026)** : la génération d'images par IA
(ComfyUI, Qwen-Image-Edit) est abandonnée — pixels flous et irréguliers, même
après extraction de grille. Tous les assets sont redessinés avec **Aseprite
dans Docker** (`C:\Users\maxgo\source\claude-code\pixel-art\ase.ps1`) par
l'agent **`pixel-artist`**. Les assets actuels du jeu, issus de l'IA, restent
en place jusqu'à leur remplacement ; les designs que l'utilisateur y a choisis
servent de fiches modèles.

- [x] Système de sprites dans le moteur : `SpriteBank`, bascule automatique
      placeholder → sprite pilotée par `public/assets/assets.json`, taille de
      l'image distincte de la taille dessinée.
- [x] Cartes peintes (`MAP_BACKGROUNDS`, tuile `Tree`), personnages, objets et
      icône PWA livrés… en version IA, **à remplacer** (plan ci-dessous).
- [x] Outillage Aseprite opérationnel, agent `pixel-artist` (Aseprite).
- [x] Effet 2.5D, moteur + Audun-le-Tiche : pièces d'avant-plan (cimes, toits) intercalées avec les entités par tri en Y (`AvantPlan.ts`, `map_X_avant.png/.json`). Tri en Y des entités hautes (PNJ de 96 px) : fait.
- [x] Avant-plan étendu à toutes les cartes extérieures peintes (branche `claude/avant-plan-cartes`, avis de l'utilisateur attendu) : Guilis, Dodo, Normandie, Luxembourg, DLR, Sóller, Moselle et jardin de la Moselle (toits, façades, cimes, palmiers en pots, antenne, abri à vélos, voitures, trampoline, épouvantail).
- [x] Commerces facultatifs dessinés avec Aseprite (branche
      `claude/commerces-assets`, avis de l'utilisateur attendu) : porte et
      enseigne « O PÉTRIN D'AUDUN » sur `map_audun` (avant-plan régénéré),
      intérieur `map_boulangerie_audun`, `npc_boulangere`, `npc_glacier`,
      `prop_stand_glace` (cases `IceStand` déclarées dans `soller.lua`),
      icônes `item_mirabelle`, `item_tarte_mirabelle`, `item_glace_orange`.
- [ ] Écran titre + écran « installe-moi » PWA.
- [x] Passer `GAME_VERSION` à `0.4.0-beta1`.

### Plan de remplacement des assets (Aseprite)

**Inventaire** : ce que le jeu affiche aujourd'hui, et la cible en pixel art
natif (1 pixel = 1 unité monde, aucune mise à l'échelle).

| Asset (`public/assets/`) | Aujourd'hui (IA) | Cible Aseprite | Point de départ |
| --- | --- | --- | --- |
| `poulpette_*` (8 planches) | cadres de 74 px dessinés sur 48 | 48×48 × 4 frames | **intégrées** (étape 1) : `assets-src/personnages/poulpette/` |
| `map_guilis` | 1920×1152 dessinée sur 1280×768 | 1280×768 | **intégrée** (étape 1) : `assets-src/cartes/guilis/guilis.lua` |
| `map_dodo` | 1728×1248 → 1152×832 | 1152×832 | **intégrée** (étape 4) : `assets-src/cartes/dodo/dodo.lua` |
| `map_maison` | 896×576 → 448×288 | 448×288 | **intégrée** (étape 4) : `assets-src/cartes/maison/maison.lua` |
| `npc_marmotte` | 106 → 80 | 80×80 × 4 | fiche modèle marmotte 1 |
| `npc_chouette` | 106 → 64 | 64×64 × 4 | fiche modèle chouette 2 (rose) |
| `monster_chat`, `monster_crabe` | 87 et 117 → 48 | 48×48 × 4 | fiches chat 2, crabe 3 |
| `item_beignet`, `_cassonade` (+ ~~`item_coquillage`~~) | 55 à 77 → 26 px d'écran | natif 68×68 → 26 px CSS (1 px natif = 1 px réel à densité 2,625) | beignet et cassonade **intégrés** (étape 3) ; fiches objets variante 1. **Coquillage retiré du jeu (octobre 2026)** : source conservée dans `assets-src/objets/coquillage/`, PNG et déclaration supprimés |
| `node_cassonade` (+ ~~`node_huitre`~~) | 120 et 84 → 30 | natif 90×90 → 30 unités (1 px natif = 1 px réel au zoom entier 3) | cassonade **intégrée** (étape 3) : `assets-src/objets/node_cassonade/` ; fiches variante 1. **Huîtres retirées du jeu (octobre 2026)** : source conservée dans `assets-src/objets/huitre/` |
| icône PWA (`public/icons/`) | illustration « La vague » | 64×64, agrandie ×8 (512) et ×3 (192) | **intégrée** (étape 5) : `assets-src/icones/pwa/icone.lua` |
| `monster_pigeon`, `monster_renert` | placeholders | natif 144×144 × 4 → 48×48 | ✅ dessinés avec Aseprite (créations originales, `assets-src/monstres/pigeon/`, `assets-src/monstres/renert/`), livrés ; pigeon : marche + picorage, jabot gonflé par l'agrandissement ×1,2 du moteur au télégraphe ; renard : trot 4 frames, queue en panache à bout crème ; avis de l'utilisateur attendu |
| `monster_chat_sauvage`, `monster_mouette` | placeholders (déclarés, non livrés) | 48×48 × 4 | description de `GAME_DESIGN.md` |
| `map_normandie` (60×44) | rendu par tuiles | 1920×1408 | **intégrée** (étape 6) : `assets-src/cartes/normandie/normandie.lua` |
| `ui_heart` | cœurs dessinés par le code | 15×14 × 2 (pixels d'interface) | ✅ dessiné avec Aseprite (étape 7, `assets-src/ui/hud/`) : plein / vide en creux ; avis de l'utilisateur attendu |
| `prop_bus`, `map_luxembourg` | rendu par tuiles | 32×56 ; 1920×1408 | **intégrés** (étape 8) : `assets-src/objets/arret_bus/`, `assets-src/cartes/luxembourg/luxembourg.lua` |
| `map_clausen_bar`, `map_appartement_miteux`, `map_appartement_miteux_chambre` | rendu par tuiles | 512×352, 448×288, 320×224 | **intégrées** (étape 8) : `assets-src/cartes/clausen_bar/`, `appartement_miteux/`, `appartement_miteux_chambre/` |
| `prop_table_cle` | rien (veste et clé non peintes : la table ne disait pas qu'il y avait un objet à prendre) | 40×32 × 2 (1 pixel = 1 unité) | ✅ dessiné avec Aseprite (étape 8, `assets-src/objets/table_cle/`), posé par le moteur sur la table du fond de Clausen : frame 0 veste + clé, frame 1 veste seule une fois la clé dans le Sac ; avis de l'utilisateur attendu |
| `npc_charel`, `npc_dede`, `npc_petit_choupisson` | placeholders (déclarés, non livrés) | voir fiche étape 8 | description de `GAME_DESIGN.md`/`ROADMAP.md` (étape 8, pas encore dessiné) |
| `item_cle_appartement` | pastille de couleur | natif 68×68 → 26 px CSS | fiche étape 8 |
| `world_map_bg`, `map_marker_guilis`/`_dodo`/`_normandie`/`_luxembourg`/`_dlr`/`_audun`/`_soller`, `map_poulpette` | ✅ dessinés avec Aseprite (`assets-src/ui/carte_monde/`), avis de l'utilisateur attendu | 960×432 ; 32×32 × 3 par destination ; 24×24 × 4 (unités monde, zoom entier) | fiche étape 8 |

Les planches `tile_*` et `prop_*` déclarées dans `Sprites.ts` ne servent plus
depuis les cartes peintes : à retirer à la fin, pas à dessiner.

**Étapes** — un merge vers `staging` par étape, chacune montrée à l'utilisateur
et validée avant la suivante :

0. ✅ **Fondations** (branche `claude/agent-aseprite`)
   - Outillage Aseprite rapatrié dans le dépôt, le prototype `pixel-art`
     n'est plus utilisé : `.\ase.ps1`, `tools/aseprite/` (Dockerfile, scripts,
     bibliothèque Lua, `METIER.md`, `API-LUA.md`).
   - `assets-src/` : sources versionnées avec le jeu (travaux Poulpette et
     Guilis rapatriés), palette partagée `palette.pxs`, `build.ps1` qui
     construit tout et livre les PNG déclarés « Aseprite ».
   - Nouveau format de provenance dans `assets.json` (outil, source, commande).
   - **Zoom entier** du moteur (`Game.resize`) : ≈ 3,38 pixels d'écran par
     unité sur un téléphone 1080p devient 3, donc des pixels réguliers ;
     ≈ 11 cases de haut au lieu de 10. À valider en jeu. Reste à faire pour
     les icônes du Sac (étape 3).
   - `assets-local-creation/` retiré (scripts IA morts) ; photos de la peluche
     → `assets-src/reference/`, test de fumée → `scripts/smoke_carte.mjs`,
     export de grille → `assets-src/cartes/dump_map.ts`.
1. ✅ **Poulpette et l'île des Guilis** — intégrées sur `claude/agent-aseprite`,
   **validées par l'utilisateur** le 25/09/2026 après plusieurs itérations.
   - Poulpette : 8 planches 48×48 dessinées sur 48 (`S(…, 4, 48, 48, 48, 48)`),
     dôme plus haut et plus clair que dans le prototype, profil élargi et
     visage déplacé sur la partie claire, palette partagée, rien au bord du
     cadre, bas sur la ligne 38. Itérations de retouche validées par
     l'utilisateur : tête/yeux agrandis, tentacules avant raccourcies et
     repliées (silhouette dégagée), raccord tête-tentacule corrigé en vue de
     profil (les tubes partaient avec un vide jusqu'à 2,5 px du bord du dôme),
     attaque plus ample, et yeux redessinés en cercle noir plein avec deux
     reflets blancs (au lieu d'un demi-cercle) pour coller à la peluche de
     référence sans perdre en expressivité.
   - Île des Guilis : 1280×768 = 1 pixel par unité, grille vérifiée case par
     case contre le jeu (`guilis.lua grille=…`), arbres agrandis (≈ 2,2 cases
     de large), maison enrichie (lucarne, auvent, lanterne, fumée, massifs de
     fleurs), Le Bato en barque vue de 3/4. Bateau et fumée de cheminée
     validés tels quels.
   - Test de fumée des cartes et captures téléphone (915×412, densité 2,625) :
     aucune erreur, collision contre l'arbre OK.
2. ✅ **La troupe** — Chat, Crabe, Grosse Marmotte, Petite chouette,
   intégrées sur `claude/agent-aseprite`, en attente de l'avis de
   l'utilisateur (même processus que Poulpette et l'île des Guilis).
   - **Premier essai rejeté** par l'utilisateur (« Ho non ça ne va pas du
     tout... Aucun ne va ») : trop schématique par rapport aux PNG IA
     remplacés (formes génériques `px.sphere`/`px.tube` appliquées
     mécaniquement, silhouette/pose trop éloignées de l'original — rouleau à
     pâtisserie non tenu, ailes lues comme des cornes, rayures du Chat
     invisibles, pinces du Crabe fermées sans doigts). Repris intégralement
     (25/09/2026) en étudiant chaque PNG IA d'origine en détail avant de
     recoder, avec un niveau de détail intermédiaire (plusieurs teintes
     d'ombrage, texture lisible) au lieu du minimalisme de Poulpette.
   - **Deuxième essai rejeté** par l'utilisateur (« tu essaies de dessiner
     sur une trop petite zone [...] réduis la taille des pixels en eux-
     mêmes, et agrandis la zone de dessin pour avoir du 1 pour 1 ») : les
     4 personnages étaient dessinés au 1:1 (résolution native = taille
     affichée), alors que `Sprites.ts` sépare déjà `frameWidth`/`frameHeight`
     (résolution du PNG) de `drawWidth`/`drawHeight` (taille affichée) —
     rien n'imposait ce 1:1.
   - **Troisième essai (25/09/2026)** : même construction/pose que le 2e
     essai (déjà validées), redessinée à **3× la résolution d'affichage**
     par personnage (240×240, 192×192, 144×144, 144×144), downscale
     plus-proche-voisin exact vers `drawWidth`/`drawHeight` **inchangés**
     (80×80, 64×64, 48×48, 48×48). Plus de détail permis par la résolution
     (texture de fourrure/plumage/carapace, doigts et griffes distincts,
     plis de toque, dégradé de ventre plus fin). Downscale vérifié net (pas
     de moiré) avec un script de contrôle dédié à chaque itération, pas
     seulement le dessin en haute résolution. Leçon retenue : un reflet
     d'œil trop fin (1 caractère natif) ne survit pas au downscale — élargi
     à 2 caractères sur les 4 personnages.
   - **Troisième essai jugé insuffisant** (« niveau résolution on est
     mieux, mais ce n'est toujours pas ressemblant aux images IA ») : la
     résolution était bonne, la construction (formes génériques du 2e essai
     agrandies) ne l'était pas.
   - **Quatrième essai (25/09/2026) : décalque de la fiche modèle.** Pour
     chaque personnage, le PNG IA d'origine exact (`git show 96a0728:…`,
     rangé dans `assets-src/<famille>/<sujet>/reference/`) sert de fiche
     stricte : carte de pixels relevée en texte, teintes exactes reprises
     dans `palette.pxs` (gris neutre du Chat au lieu du lavande, contour
     bleu nuit de la chouette…), puis chaque zone (silhouette, tablier,
     rouleau, disques du visage, yeux, rayures, pinces…) relevée à la main
     en coordonnées de la fiche et peinte à la résolution native avec
     `px.tracer` (nouvelle brique de `pixel.lua` : courbes lisses, aplats,
     contours de 2 px natifs). Aucun pixel de la fiche n'est copié ni
     réduit. Comparaison côte à côte à chaque itération
     (`assets-src/cote_a_cote.lua`, `assets-src/cote_zoom.lua`), à la taille
     du jeu et en zoom par zone. Résolutions et tailles affichées
     inchangées (240/192/144/144 → 80/64/48/48), même placement que la
     fiche.
   - Écarts volontaires à la fiche : plus de clignement dans le cycle de
     marche du Chat et du Crabe (à 8–14 images/s, ça donnait un air endormi
     ou un clignotement en jeu) ; reflets d'yeux plus marqués.
   - Test de fumée Chromium en émulation téléphone (915×412, densité 2,625,
     `smoke_troupe.mjs`) après chaque personnage : les quatre PNG chargés
     sans erreur console/réseau, personnages visibles en jeu.
   - En attente de l'avis de l'utilisateur sur ce 4e essai.
3. ✅ **Objets et ressources** : 3 icônes du Sac, bancs d'huîtres, plants de
   cassonade. Un objet à la fois (demande de l'utilisateur), même méthode
   que le 4e essai de la troupe (décalque de la fiche IA).
   - [x] `item_coquillage` (25/09/2026, en attente de l'avis de
     l'utilisateur) : `assets-src/objets/coquillage/` (`coquillage.lua` →
     `item_coquillage.pxs`), décalque du PNG IA d'origine (git `ef3da69`,
     74×74). Natif **68×68** affiché sur 26 px CSS inchangés : les icônes du
     Sac sont en pixels CSS (`InventoryPanel`, transformation par la
     densité), et 26 × 2,625 = 68,25 pixels réels sur le téléphone visé,
     soit 1 pixel natif = 1 pixel de l'écran (un natif « 3 × 26 = 78 »
     perdrait 10 lignes au plus proche voisin). Test de fumée : icône
     chargée et visible dans le Sac, aucune erreur.
   - [x] `item_beignet` (25/09/2026, en attente de l'avis de
     l'utilisateur) : `assets-src/objets/beignet/` (`beignet.lua` →
     `item_beignet.pxs`), décalque du PNG IA d'origine (git `ef3da69`,
     55×55) : glaçage blanc zébré de bandes roses relevées sur la fiche,
     paroi du trou, flanc doré. Natif **68×68** sur 26 px CSS (même calcul
     que le coquillage), trou transparent. Test de fumée : icône chargée
     et visible dans le Sac, aucune erreur. ⚠️ La palette partagée n'a
     plus aucun caractère libre (voir `tools/aseprite/METIER.md`).
   - [x] `item_cassonade` (26/09/2026, en attente de l'avis de
     l'utilisateur) : `assets-src/objets/cassonade/` (`cassonade.lua` →
     `item_cassonade.pxs`), décalque du PNG IA d'origine (git `ef3da69`,
     77×77) : silhouette du tas, bosses et grains isolés relevés sur la
     fiche, grain du sucre en bruit déterministe modulé par l'éclairage d'un
     cône (clair et scintillant à gauche, rose soutenu à droite). Natif
     **68×68** sur 26 px CSS (même calcul que le coquillage), première
     palette locale (10 roses redéfinis dans le `.pxs`, `palette.pxs`
     inchangé). Test de fumée : icône chargée et visible dans le Sac, aucune
     erreur.
   - [x] `node_huitre` (25/09/2026, en attente de l'avis de l'utilisateur) :
     `assets-src/objets/huitre/` (`huitre.lua` → `node_huitre.pxs`),
     décalque du PNG IA d'origine (git `ef3da69`, 120×120) : silhouettes,
     lèvres, tranches, reflets et sable relevés sur la fiche, stries de
     croissance suivant la géométrie de chaque coquille. Natif **90×90**
     affiché sur 30×30 unités inchangées : le zoom entier du monde vaut
     3 pixels réels par unité sur le téléphone visé (densité 2,625 comme 2),
     soit 1 pixel natif = 1 pixel de l'écran. Test de fumée : visible sur
     les Guilis, aucune erreur.
   - [x] `node_cassonade` (26/09/2026, en attente de l'avis de
     l'utilisateur) : `assets-src/objets/node_cassonade/`
     (`node_cassonade.lua` → `node_cassonade.pxs`), décalque du PNG IA
     d'origine (git `ef3da69`, 84×84) : dôme de mousse olive, quatre boutons
     roses mouchetés sur leurs tiges, trois feuilles à nervure sombre et leurs
     ombres sur la mousse, relevés sur la fiche. Natif **90×90** sur 30×30
     unités inchangées (même calcul que l'huître), palette locale (les 30
     teintes de la fiche redéfinies dans le `.pxs`). Test de fumée : visible
     sur l'île du Dodo, ramassage OK, aucune erreur.
   - ✅ **Étape 3 terminée** (5 objets sur 5), en attente de l'avis de
     l'utilisateur.
4. **Île du Dodo et intérieur de la maison.**
   - [x] `map_dodo` (26/09/2026, en attente de l'avis de l'utilisateur) :
     `assets-src/cartes/dodo/dodo.lua`, 1152×832 (1 pixel = 1 unité),
     composition décalquée de l'ancienne carte IA
     (`reference/map_dodo_ia.png`). Grille recalculée comme `DodoIsland.ts`,
     comparée case par case à `grille_dodo.json` (export `dump_map.ts`), plus
     un contrôle au pixel : eau profonde peinte sur ses seules cases (marge
     6 px) et un objet sur chaque case solide. Les « pas japonais » sont les
     récifs (`Reef`, solides) ; lagon et bordure sont des haut-fonds
     praticables. Test de fumée (915×412, densité 2,625) : arbre, récif et eau
     profonde bloquent au bon endroit, lagon et passage de la barrière
     praticables, aucune erreur.
   - [x] `map_maison` (26/09/2026, en attente de l'avis de l'utilisateur) :
     `assets-src/cartes/maison/maison.lua`, pièce du niveau 1, 448×288
     (1 pixel = 1 unité), composition décalquée de l'ancienne carte IA
     (`reference/map_maison_ia.png`) : murs en « boîte » à onglets, plancher
     de planches, lit à couette à losanges, étagère et cadre au trèfle, établi
     et ses outils, tapis rond de corde spiralée, porte et paillasson. Grille
     et points (arrivée, lit, établi) recalculés comme `HomeInterior.ts`,
     comparés à `grille_maison.json` (export `dump_map.ts`), plus un contrôle
     au pixel : murs peints exactement sur les cases de mur, porte sur la case
     de sortie, lit/établi/tapis sur leurs cases. Test de fumée (915×412,
     densité 2,625) : tap sur le lit = sieste (fondu bleu, PV au max), les
     quatre murs bloquent au bon endroit, sortie par la porte vers les Guilis,
     aucune erreur.
   - ✅ **Étape 4 terminée**, en attente de l'avis de l'utilisateur.
5. ✅ **Icône de l'application** (26/09/2026, en attente de l'avis de
   l'utilisateur) : `assets-src/icones/pwa/` (`icone.lua`, `build.ps1
   -Livrer`). Grille logique 64×64 agrandie d'un facteur entier au plus
   proche voisin (×3 → `icon-192.png`, ×8 → `icon-512.png` et
   `icon-maskable-512.png`, même image). Poulpette n'est pas redessinée
   d'après l'ancienne icône IA : c'est la frame 1 de `poulpette_idle` validée,
   posée pixel pour pixel. Fond « La vague » décalqué de l'icône IA
   (`reference/`) : sable, écume, mer turquoise en bandes, remous autour de
   Poulpette, bulles-cristaux et scintillements. Poulpette tient dans le
   disque central de 80 % de l'icône maskable (contrôlé sur
   `icone_maskable.png`). Test de fumée : manifeste servi, 3 icônes aux
   tailles déclarées, aucune erreur.
   - **À ce stade, tous les assets déjà présents dans le jeu sont dessinés
     avec Aseprite** : plus aucun PNG issu de l'IA n'est livré. Restent
     seulement des assets qui n'ont encore jamais été dessinés (Chat sauvage,
     Mouette, carte Normandie : étape 6 ; interface : étape 7).
6. **Normandie** — la carte, ses intérieurs, PNJ et quêtes sont déjà
   **entièrement implémentés et jouables en code** (rendu par tuiles). Côté
   assets, la carte extérieure, les cinq intérieurs, le Chat sauvage et la
   Mouette sont dessinés ; il reste les deux PNJ humains et les deux objets
   du Sac. Descriptions et identités dans
   `GAME_DESIGN.md` (sections 2, 3, 4) ; dimensions et grilles ci-dessous,
   directement dérivées du code (`src/game/world/*.ts`,
   `src/game/entities/Monster.ts`), à recalculer comme les cartes déjà
   livrées (même principe que `guilis.lua`/`dodo.lua`/`maison.lua`) — ne pas
   les copier sans vérifier contre le code au moment de dessiner, il peut
   avoir bougé depuis cette liste.

   - [x] **Chat sauvage** (26/09/2026, en attente de l'avis de
     l'utilisateur) : `assets-src/monstres/chat_sauvage/chat_sauvage.lua`,
     chat forestier fauve sur la construction du Chat. Fiche d'origine :
     (`monster_chat_sauvage`) — même famille visuelle
     que le Chat (`monster_chat`, déjà livré), un ton plus corsé. Cadre
     48×48 affiché (`width`/`height` 22×22 dans `MONSTER_KINDS.chat_sauvage`),
     4 frames de trot, même méthode que le Chat/Crabe (résolution native ×3
     = 144×144, downscale plus-proche-voisin). Son entrée `SPRITES` dans
     `Sprites.ts` n'est encore qu'un stub (`S("monster_chat_sauvage.png")`,
     32×32 par défaut) : à mettre à jour vers `S(file, 4, 144, 144, 48, 48)`
     au moment de l'intégration, comme `monster_chat`.
   - [x] **Mouette** (26/09/2026, en attente de l'avis de l'utilisateur) :
     `assets-src/monstres/mouette/mouette.lua`, création originale, 4 frames
     de vol. Test de fumée des deux monstres : `scripts/smoke_monstres.mjs`.
     Fiche d'origine : (`monster_mouette`) — nouveau monstre, aérien, jamais
     posé. Cadre 48×48 affiché (`width`/`height` 20×20), vole en cercle en
     « idle » (pas d'immobilité comme le Crabe), se fige puis pique en
     piqué rapide. Placeholder actuel : triangle blanc-gris (`#c9d6de`).
     4 frames, même méthode que les autres monstres ; même remarque que le
     Chat sauvage, l'entrée `SPRITES` est encore un stub à mettre à jour.
   - [x] **Carte Normandie** (26/09/2026, en attente de l'avis de
     l'utilisateur) : `assets-src/cartes/normandie/normandie.lua`, création
     originale. Grille comparée à `grille_normandie.json` et contrôle au
     pixel. Test de fumée `scripts/smoke_normandie.mjs` : collisions (mur,
     haies, eau profonde) OK, aucune erreur. Fiche d'origine :
     `map_normandie`, carte `normandie`, 60×44
     cases = **1920×1408**, 1 pixel = 1 unité monde. Mer au nord (8 rangées
     de haut-fond), bocage sur les trois autres bords (haies), ponton en
     (30, 5)–(30, 7) et Le Bato en (30, 4). Quatre bâtiments posés en dur (`Tile.House`
     aujourd'hui, une vraie façade à peindre), chacun avec sa porte au
     centre du mur sud (`Normandie.ts::BUILDINGS`, à revérifier au moment de
     dessiner) :
     - Premier appartement : cases (27,23)–(31,26).
     - ESIGELEC : cases (25,13)–(31,16).
     - Rotomagus : cases (46,12)–(51,15).
     - Boucherie de Yoann : cases (6,33)–(10,36).
     Pâture à Vaches (enclos de haies, sud-est, cases 40–55 × 32–41) et petit
     verger de pommiers (cases 16–18 × 32–34) à peindre aussi. Trois Vaches
     (PNJ animal, blanc et noir, dessinées : voir « Vaches » plus bas) y
     errent.
   - ✅ **Les cinq intérieurs ci-dessous sont peints** (26/09/2026, en
     attente de l'avis de l'utilisateur) : un script par carte dans
     `assets-src/cartes/<carte>/`, briques communes dans
     `assets-src/cartes/interieur.lua`, grille comparée à
     `grille_<carte>.json` (export `dump_map.ts`) et contrôle au pixel.
     Test de fumée `scripts/smoke_interieurs.mjs` : collisions et portes
     correctes, aucune erreur.
   - [x] **Premier appartement** (`map_appartement`, carte `appartement`) —
     14×9 cases = **448×288** (même grille que `map_maison`, `ROOM_SIZE[1]`).
     Murs blancs (nouvelle teinte, `Tile.WallWhite` = `#e8e4da`, à distinguer
     des murs bruns des autres pièces), canapé anthracite en (2,2)–(3,2),
     meuble télé gris + petite télé noire en (11,2), table blanche en (7,4)
     — porte une note tapable. Sortie au centre du mur sud (case 7,8).
   - [x] **Hall d'entrée d'ESIGELEC** (`map_esigelec_hall`, carte
     `esigelecHall`) — 16×10 cases = **512×320**. Mur sud (côté porte de la
     rue, vers Normandie) entièrement **vitré** (`Tile.GlassWall` =
     `#a8d8e8`) sauf la case de la porte (8,9) ; porte vers Devoir surveillé
     au centre du mur nord (8,0). Deux coins salon symétriques — petite
     table (`Tile.LoungeTable` = `#b8b0a0`) entourée de 4 chaises
     (`Tile.Chair` = `#4a6b7a`) — centrés en (4,5) et (12,5). **Geoffrey**
     se tient au centre de la case (6,7) (`geoffreySpot`, voir PNJ
     ci-dessous), entre les deux coins salon.
   - [x] **Devoir surveillé** (`map_devoir_surveille`, carte
     `devoirSurveille`) — 12×9 cases = **384×288**. Bureau du prof
     (`Tile.TeacherDesk` = même brun que les murs, `#6b4a2e`) à l'avant de
     la salle, case (6,2) — porte le DST de math à ramasser. Pupitres
     d'élèves (`Tile.Desk` = `#8a6a3a`) en deux rangées de 4, cases x∈{3,5,7,9},
     y∈{4,6}, allée centrale (x=6) libre. Sortie au centre du mur sud
     (6,8), vers le Hall d'entrée (pas directement Normandie).
   - [x] **Boucherie de Yoann** (`map_boucherie`, carte `boucherie`) —
     14×9 cases = **448×288** (même grille que le Premier appartement).
     Étale (`Tile.ButcherCounter` = `#c94f4f`) en ligne horizontale
     complète sur la rangée y=4 (x=1 à 12) : sépare l'entrée (bas,
     accessible, murs bruns classiques `Tile.Wall`) de l'arrière-boutique
     (haut, jamais accessible — peut donc être peinte librement, le joueur
     ne s'en approchera jamais). **Yoann** se tient juste derrière l'étale
     (`yoannSpot`, voir PNJ ci-dessous). Sortie au centre du mur sud (7,8).
   - [x] **Rotomagus** (`map_rotomagus`, carte `rotomagus`) — 20×13 cases =
     **640×416** (plus grand que la maison de Poulpette, sur demande
     explicite de l'utilisateur). Ambiance « restaurant chaleureux, bois
     moderne » (murs actuellement `Tile.Wall`, la même teinte brune que les
     autres pièces — à faire ressortir comme plus « moderne » que la maison
     rustique de Poulpette si l'occasion s'y prête en peignant). Grands
     frigos à viande (`Tile.MeatFridge` = `#9fb4c2`, bloc 2×5) contre le mur
     gauche, cases (1,1)–(2,5). Quatre tables doubles (`Tile.DinerTable` =
     `#c9a06a`, flanquée d'une chaise `Tile.Chair` de chaque côté) en grille
     2×2, centrées en (7,3), (13,3), (7,8), (13,8). Sortie au centre du mur
     sud (10,12). ⚠️ **Pas de serveur à peindre pour l'instant** : son
     dialogue et son identité restent WIP, l'utilisateur les précisera dans
     une prochaine session — ne pas lui inventer une apparence par avance.
   - [x] **Geoffrey** (PNJ, `npc_geoffrey`) — humain, cheveux foncés, assez
     grand (`GAME_DESIGN.md`, section 2). Stationnaire (pas d'errance),
     affiche un « ! » comme Marmotte/Chouette. Rayon de collision
     `Npc.radius` = 12 (bas du personnage = centre du cadre + rayon).
     → Dessiné (27/09/2026, en attente de l'avis de l'utilisateur) :
     `assets-src/personnages/geoffrey/geoffrey.lua`, natif 192×288 affiché
     64×96, bas ligne 60 ; pull moutarde, jean, tasse rouge fumante.
   - [x] **Yoann** (PNJ, `npc_yoann`) — humain, chapeau melon noir, un peu
     enrobé, « un homme vraiment adorable » (`GAME_DESIGN.md`, section 2).
     Stationnaire, « ! » au-dessus de la tête. Même convention de rayon que
     Geoffrey. → Dessiné (27/09/2026, en attente de l'avis de
     l'utilisateur) : `assets-src/personnages/yoann/yoann.lua`, natif
     192×240 affiché 64×80, bas ligne 52 ; moustache, nœud papillon rouge,
     tablier rayé bleu et blanc.
   - [x] **Vaches** (PNJ, `npc_vache`, un sprite pour `vache0`…`vache2`) —
     blanc et noir, pur décor, errent dans la pâture. → Dessinées
     (27/09/2026, en attente de l'avis de l'utilisateur) :
     `assets-src/personnages/vache/vache.lua`, natif 192×192 affiché 64×64,
     sabots ligne 44, 4 frames de marche de profil (miroir et arrêt gérés
     par `Npc.draw`). Test de fumée des trois PNJ :
     `scripts/smoke_pnj_normandie.mjs`.
   - [x] **DST de math de chatChoux** (`item_dst_math`) — icône du Sac,
     objet légendaire, une copie de contrôle avec le nom « chatChoux »
     souligné deux fois en haut. Palette actuelle : `#f2d675` (jaune papier).
     Comme les autres icônes du Sac : natif **68×68**, affiché sur 26 px CSS
     inchangés (1 pixel natif = 1 pixel réel à densité 2,625, même calcul
     que le coquillage/beignet/cassonade).
   - [x] **Terrine de Yoann** (`item_terrine`) — icône du Sac, objet
     légendaire, un petit pot de terrine (charcuterie) offert par Yoann.
     Palette actuelle : `#a85a3a` (brun-roux). Même convention que le DST
     de math : natif 68×68, affiché 26 px CSS.
     → Les deux icônes sont dessinées (`assets-src/objets/dst_math/`,
     `assets-src/objets/terrine/`, créations originales, trois étincelles
     dorées comme signe commun des légendaires), intégrées et vues dans le
     Sac (`scripts/smoke_objets_legendaires.mjs`). En attente de l'avis de
     l'utilisateur.
7. **Interface** : cœurs, cadres des panneaux, écran titre.
   - [x] **Bouton du menu et panneau du Sac** (29/09/2026, en attente de
     l'avis de l'utilisateur) : cuir cousu, laiton, toile bleu nuit ;
     `assets-src/ui/interface/`, règles de style réutilisables dans
     `assets-src/ui/README.md`, échelle entière du HUD dans
     `src/game/ui/UiPixels.ts`. Test : `scripts/smoke_sac.mjs`.
   - [x] **Deuxième passe, même style** (29/09/2026, en attente de l'avis de
     l'utilisateur ; `assets-src/ui/hud/hud.lua`) : bouton d'attaque
     (médaillon crème, épée de bois, liseré de laiton qui se remplit pendant
     le maintien), jauge de Propulsion en 12 perles (bleues en recharge, d'or
     quand elle est prête), joystick (anneau de laiton, pastille crème),
     cœurs `ui_heart` (plein / en creux), boîte de dialogue (`ui_frame`,
     languette du nom, flèche « continuer »), bandeau d'indice `ui_hint` et
     bannière de niveau, pictos (cadenas du Bato, zzz de la sieste, étoiles,
     flèche) à la place des émojis, fiche, bouton ✕ et bouton vert de la
     carte du monde, cadre du panneau de la maison (désactivé ; ses boutons
     restent vectoriels). Test : `scripts/smoke_interface.mjs`.
   - [x] **Sac et Quêtes défilants** (30/09/2026, en attente de l'avis de
     l'utilisateur) : contenu piloté par des données (`BAG_SECTIONS`,
     `QUEST_DEFS` dans `InventoryPanel.ts` : ajouter une quête = une entrée),
     hauteur mesurée et mise en cache, glissé au doigt avec inertie et bornes,
     tap distinct du glissé (> 8 px), molette, barre de défilement de laiton
     (rail, pouce crème, flèches), libellés longs repliés. Remplace le mode
     compact des quêtes. Test : `scripts/smoke_sac_defilement.mjs`.
   - [ ] Écran titre (fonctionnalité à coder, pas seulement un asset) ;
     boutons du panneau de la maison quand il sera réactivé.
8. **Le bus, Luxembourg-Ville et la carte du monde** — code posé (session du
   28/09/2026), **rien encore dessiné** : consultation de design avec l'agent
   `pixel-artist` (specs uniquement, aucun PNG livré — l'utilisateur a été
   explicite là-dessus) pour que le dessin puisse se faire sereinement dans
   une prochaine session. Comme pour Normandie, dimensions et coordonnées
   sont dérivées du code (`src/game/world/LuxembourgVille.ts`,
   `ClausenBarInterior.ts`, `AppartementMiteuxInterior.ts`,
   `AppartementMiteuxChambreInterior.ts`, `src/game/ui/WorldMapPanel.ts`) —
   à revérifier au moment de dessiner, comme pour Normandie.

   - **Le bus** (`prop_bus`, `Sprites.ts`) : un seul sprite, 1 frame (pas
     d'animation prévue, comme `prop_boat`). Dessiné aux dimensions de son
     placeholder actuel — cadre carré autour de ~30×24 unités, posé sur la
     tuile (32×32) comme Le Bato. Palette placeholder actuelle : carrosserie
     `#4a5a78` (bleu-gris, à distinguer de la coque marron du Bato `#7a4f2a`
     et du bleu de l'eau), vitres `#a8d8e8` (même bleu clair que
     `Tile.GlassWall`, cohérent avec les vitres déjà peintes du Hall
     d'ESIGELEC), roues : contour brun-prune de la palette, jamais noir pur.
     Se pose à deux endroits : Normandie (entre le Rotomagus et l'enclos des
     Vaches, case (48, 24), simple herbe avant déblocage) et Luxembourg-Ville
     (Gare centrale, case (11, 38), présent en permanence dès l'ouverture de
     la carte).
     ⚠️ *Relecture `pixel-artist` (28/09/2026)* : un bus de ~30×24 unités
     serait **plus petit que Poulpette** (cadre 48, ~40 de large) et que
     Geoffrey (64×96) — incohérent à l'échelle du jeu. Il ne peut pas non plus
     être peint dans `map_normandie` (il n'existe qu'après Dédé). Deux
     options, à trancher avec l'utilisateur et le `senior-developer` avant de
     dessiner : (a) un vrai bus à l'échelle, ~96×64 unités (3×2 cases), les
     cases voisines de la case portail rendues solides pour qu'on ne marche
     pas « dans » la carrosserie, la case portail devant sa porte ; (b) un
     **arrêt de bus** sur une seule case (poteau à pictogramme + petit abri,
     ~32×56, bas sur le bas de la case) — le bus lui-même n'apparaît alors
     que sur la carte du monde. (b) ne demande aucun changement de grille.
   - [x] **Arrêt de bus** — **tranché par l'utilisateur : option (b)**, un
     arrêt sur une seule case, pas un vrai bus. Dessiné le 28/09/2026
     (`assets-src/objets/arret_bus/prop_bus.pxs`, 32×56, poteau BUS et
     abri vitré bleu-gris, dalle de béton), en attente de l'avis de
     l'utilisateur. `Game.ts::busDrawY` pose le bas du cadre sur le bas de
     la case ; aucune grille modifiée. Contrôle sur les deux cartes :
     `assets-src/objets/arret_bus/controle.lua`.
   - [x] **Carte Luxembourg-Ville** dessinée le 28/09/2026
     (`assets-src/cartes/luxembourg/luxembourg.lua`, 1920×1408), en attente
     de l'avis de l'utilisateur. Test : `scripts/smoke_carte_luxembourg.mjs`.
     Écart assumé : les `Tile.Flower` sont praticables, donc peintes en
     parterres à ras du sol (pas en pots, qui auraient l'air d'obstacles).
   - **Carte Luxembourg-Ville** (fiche d'origine) (`map_luxembourg`, carte `luxembourg`) —
     60×44 cases = **1920×1408** (même taille que `map_normandie`), 1 pixel =
     1 unité monde. Sol pavé (`Tile.Pavement` = `#9a9488`, à peindre en pavés
     façon centre-ville plutôt qu'en herbe) ; façade continue de bâtiments en
     bordure de carte (`Tile.House`) sur les quatre bords, pas de bocage.
     Quelques carrés d'herbe urbaine avec un arbre (`Tile.Grass`/`Tile.Tree`),
     coins (16,24), (30,30), (40,34), (54,12) — 3×3 cases chacun — et des
     pots de fleurs isolés (`Tile.Flower`) dispersés. Style « un peu
     haussmannien à la luxembourgeoise » (demande utilisateur) : beaucoup de
     bâtiments fermés, sans porte ni enseigne peinte dessus (`DECOR_BUILDINGS`
     dans le code, dix blocs, purement décoratifs) — seuls Clausen et
     l'Appartement miteux ont une vraie porte :
     - Clausen : cases (24,6)–(29,9), porte en (26,9)
       (`Tile.DoorClausen`, ouverte dès le début).
     - Appartement miteux : cases (44,23)–(49,26), porte en (46,26)
       (`Tile.DoorAppartementMiteux`, fermée tant que la clé n'est pas
       trouvée — façade actuellement rose, `Tile.HouseMiteux` = `#d98fb0`,
       demande explicite de l'utilisateur, « bâtiment rose de l'extérieur »).
     Gare centrale (zone libre, pas de bâtiment), sud-ouest, autour de la
     case (11, 38) — le bus y est posé en permanence. Belval (zone libre,
     « ancienne zone industrielle rénovée »), sud-est, autour de la case
     (51, 37) — quelques blocs de béton (`Tile.Rock` réutilisée) et un arbre
     isolé ; c'est là que Petit-Choupisson apparaît.
   - [x] **Clausen** (`map_clausen_bar`, carte `clausenBar`, dessiné le
     28/09/2026, en attente de l'avis de l'utilisateur :
     `assets-src/cartes/clausen_bar/clausen_bar.lua` — murs d'ardoise,
     enseigne CLAUSEN en néon rose, étagères de bouteilles rétroéclairées,
     carreaux de ciment hexagonaux, comptoir de chêne à bandeau LED ambre et
     façade de tasseaux, tireuse, alambic de cuivre et son serpentin,
     tabourets de cuir, table bistrot en marbre ; derrière : frigos vitrés,
     fûts, casiers, caillebotis où se tient Charel. Veste et clé non
     peintes) — 16×11 cases =
     **512×352**. Bar moderne : comptoir (`Tile.BarCounter` = `#7a4a2a`) en
     ligne horizontale complète sur la rangée y=5 (x=1 à 14), séparant
     l'arrière-comptoir (haut, jamais accessible — **Charel** s'y tient en
     (8,4), `charelSpot`) de la salle (bas, accessible). Alambic en cuivre au
     centre de la salle (`Tile.CopperStill` = `#b8763f`), case (8,8). Table
     du fond, coin bas-gauche (`Tile.BackTable` = `#8a6a4a`), case (3,9) — la
     veste de Choupisson et la clé y sont posées (tap pour les récupérer).
     Deux tabourets devant le comptoir (`Tile.Chair`), cases (6,6) et (10,6).
     Sortie au centre du mur sud (8,10).
   - [x] **Appartement miteux, entrée/cuisine** (`map_appartement_miteux`, carte
     `appartementMiteux`, dessiné le 28/09/2026, en attente de l'avis de
     l'utilisateur : `assets-src/cartes/appartement_miteux/`, murs et parquet
     communs aux deux pièces dans `miteux.lua` — plâtre jauni, humidité,
     fissures, parquet à l'anglaise usé, chemin de couloir élimé, porte de
     la chambre écaillée, cuisine : évier plein, plaque poussiéreuse,
     placard qui pend) — 14×9 cases = **448×288** (même grille que le
     Premier appartement de Normandie, `ROOM_SIZE[1]`). « Blanc avec parquet
     à l'intérieur » (demande utilisateur, murs `Tile.Wall` classiques pour
     l'instant) : entrée simple, sans salon. Coin cuisine minuscule et sale
     (`Tile.DirtyKitchen` = `#6a7a5a`, à peindre en évier plein/plaque
     poussiéreuse plutôt qu'en herbe), cases (2,2)–(3,2). Porte vers la
     chambre au centre du mur nord (7,0) (`Tile.DoorChambre`). Sortie au
     centre du mur sud (7,8), vers Luxembourg-Ville.
   - [x] **Appartement miteux, chambre** (`map_appartement_miteux_chambre`, carte
     `appartementMiteuxChambre`, dessinée le 28/09/2026, en attente de l'avis
     de l'utilisateur : `assets-src/cartes/appartement_miteux_chambre/` —
     lit de métal au matelas nu taché, bureau de mélaminé, lampe, tasse,
     fenêtre au store cassé, radiateur ; la note n'est pas peinte) — 10×7 cases = **320×224** (volontairement
     plus petite que le reste de l'appartement, « minuscule » au sens du
     texte). Lit sans drap contre le mur gauche (`Tile.BareBed` = `#7a7368`,
     à peindre sans literie, matelas nu), cases (1,2)–(2,2). Bureau contre le
     mur droit (`Tile.StudyDesk` = `#5a4a38`), case (7,2) — la note « Stage
     terminé ! » y est posée. Sortie au centre du mur sud (5,6), vers
     l'entrée de l'appartement (pas directement Luxembourg-Ville, même
     principe que Devoir surveillé → Hall d'entrée).
   - [x] **Charel** (PNJ, `npc_charel`, 28/09/2026, en attente de l'avis
     de l'utilisateur) — jeune barman aux cheveux noirs peignés sur le côté
     (description figée dans `GAME_DESIGN.md`), chemise blanche manches
     retroussées, tablier à bavette bordeaux ; il essuie un verre avec un
     torchon bleu ciel (animation d'attente). Natif 192×288, affiché 64×96,
     bas ligne 60, « ! » à 44. Création originale,
     `assets-src/personnages/charel/charel.lua`. Il se tient juste derrière
     le comptoir de Clausen : ses pieds touchent le bord arrière du plateau
     (le moteur n'a pas encore de calque de premier plan pour cacher ses
     jambes derrière le comptoir, même cas que Yoann).
   - [x] **Dédé** (PNJ, `npc_dede`, 28/09/2026, en attente de l'avis de
     l'utilisateur) — serveur grand et dégingandé (petite tête sur un long
     cou, oreilles un peu décollées, cheveux châtains en bataille), gilet
     anthracite à boutons sur chemise blanche et nœud papillon, long
     pantalon noir, plateau levé avec un verre de vin, torchon sur le bras.
     Natif 192×360, affiché 64×120 (plus grand que Geoffrey), bas ligne 72,
     « ! » à 57. Création originale, `assets-src/personnages/dede/dede.lua`,
     posé sur le tapis central du Rotomagus (`dedeSpot`).
   - [x] **Petit-Choupisson** (PNJ, `npc_petit_choupisson`, 28/09/2026, en
     attente de l'avis de l'utilisateur) — jeune hérisson trapu vu de face,
     gabarit des PNJ animaux (comme la chouette) : boule de piquants brun
     clair à pointes pâles en deux rangs, mèches ébouriffées sur le front et
     trois épis sur le crâne, grand visage-ventre crème, museau pointu et
     truffe noire, petites pattes roses. Attente : petit rebond, épis qui
     ondulent. Natif 192×192, affiché 64×64, bas ligne 44, « ! » à 26.
     Création originale, `assets-src/personnages/petit_choupisson/`.
   - [x] **Clé de l'appartement miteux** (`item_cle_appartement`,
     28/09/2026, en attente de l'avis de l'utilisateur) — vieille clé en
     laiton posée en diagonale (anneau, bague, panneton à deux dents), avec
     un porte-clé en carton rose (le rose de la façade de l'Appartement
     miteux) qui pend à l'anneau. Pas d'étincelles (objet de quête, pas
     légendaire). Natif 68×68, affiché 26 px CSS,
     `assets-src/objets/cle_appartement/cle_appartement.lua`.
   - Contrôle en jeu des trois PNJ et de la clé : `scripts/smoke_pnj_luxembourg.mjs`.
   - Contrôle en jeu des trois intérieurs (collisions, portes, taps sur la
     table, la cuisine et le bureau peints) :
     `scripts/smoke_interieurs_luxembourg.mjs`.
   - **Carte du monde** (`WorldMapPanel.ts`) — refonte du visuel demandée par
     l'utilisateur (« quelque chose du genre "carte du monde pixel" »). Fiche
     **relue et corrigée par `pixel-artist` le 28/09/2026** (voir la note en
     fin d'étape) : le code posé cette session ne peut **pas** recevoir les
     assets tels quels, il faut d'abord les prérequis moteur ci-dessous.

     **Pourquoi la première version ne tenait pas.** Le panneau dessine en
     pixels CSS (`setTransform(dpr)`, pas le zoom entier du monde) :
     - fond 1152×648 étiré plein écran (`drawFullscreen`) : sur le téléphone
       visé (915×412 CSS = 2402×1082 pixels réels), 2,085 pixels réels par
       pixel en largeur et 1,67 en hauteur — rangées et colonnes irrégulières,
       et **déformé de 25 %** (image 16:9 sur un écran 20:9 : une île ronde
       devient ovale). Contraire à la règle « aucune mise à l'échelle non
       entière » ;
     - marqueurs 68×68 affichés sur 68 px CSS : 2,625 pixels réels par pixel
       (irrégulier), et un sixième de la hauteur de l'écran chacun ;
     - Poulpette `poulpette_idle` réduite à 0,58 : 1,52 pixel réel par pixel
       source — la moitié des pixels sautent (reflets des yeux, sourire).
       Réduire un dessin validé est interdit dans ce projet.

     **Principe retenu : la carte du monde est dessinée dans l'espace du
     monde**, au zoom entier du jeu (`Game.scale`, 3 pixels réels par pixel
     sur le téléphone visé, entier sur tout écran, y compris au repli
     densité 2). 1 pixel dessiné = 1 unité : exactement la taille de pixel
     des cartes et de Poulpette en jeu, donc une carte du monde qui
     appartient au même jeu. Rien n'est étiré ni réduit. Seuls les textes
     (titre, noms, fiche, boutons) restent en pixels CSS.

     **Prérequis moteur (`senior-developer`, avant toute livraison)** :
     1. `WorldMapPanel.draw` reçoit le zoom entier (`Game.scale`) et dessine
        fond, routes, marqueurs et Poulpette sous `ctx.scale(scale)`, le fond
        à 1:1, **centré**, décalage arrondi à l'unité entière (donc à un
        nombre entier de pixels réels). Hors de l'image : remplissage avec la
        couleur du bord de mer `#172f6e` (au lieu de `#123a63`). Le damier
        placeholder reste le repli sans sprite.
     2. Positions des destinations en **coordonnées de l'image** (ancres
        ci-dessous) au lieu de `fx`/`fy` en fraction de l'écran — sinon les
        marqueurs glissent hors de leurs îles d'un écran à l'autre. Taps
        convertis dans le même repère (`TAP_R` peut rester en CSS).
     3. `Sprites.ts` : `world_map_bg: S(…, 1, 960, 432, 960, 432)`,
        `map_marker_island`/`map_marker_city: S(…, 3, 32, 32, 32, 32)`,
        nouveau `map_poulpette: S("map_poulpette.png", 4, 24, 24, 24, 24)`.
        `drawFullscreen` n'a alors plus d'usage.
     4. Marqueur : frame 0 normal, 1 sélectionné, 2 verrouillé ; quand le
        sprite est là, plus d'anneau doré vectoriel ni d'émoji 🔒 (repli
        placeholder inchangé).
     5. Poulpette : `map_poulpette` animé (4 frames, rythme de
        `poulpette_idle`), sans anneau blanc ; tant qu'il n'est pas livré,
        repli sur `poulpette_idle` **à 1:1** (jamais `POULPETTE_SCALE`
        0,58), puis sur la pastille 🐙. Dans les deux cas, bas du personnage
        8 unités au-dessus du centre du marqueur.
     6. Routes pixelisées (détail ci-dessous) : segments tracés pixel par
        pixel en unités (Bresenham, `fillRect` 1×1), opaques — pas de
        `stroke` anti-aliasé ni d'alpha sur du pixel art.
     7. Noms des destinations : contour sombre 1–2 px CSS (`#2a1c24`)
        autour du texte blanc, illisible sinon sur le sable ou l'herbe.

     ✅ **Prérequis moteur faits (session du 28/09/2026)** : les points 1 à 7
     ci-dessus sont implémentés dans `WorldMapPanel.ts` et `Sprites.ts`
     (`world_map_bg`/`map_marker_island`/`map_marker_city` retaillés,
     `map_poulpette` déclaré non livré), `Game.render` passe désormais
     `this.scale` au panneau, `SpriteBank.drawFullscreen` est retiré (plus
     d'usage). `npm run build` et `scripts/smoke_luxembourg.mjs` passent (le
     marqueur de Luxembourg-Ville, repéré par sa couleur placeholder plutôt
     que par une position `fx`/`fy` fixe, s'ouvre et se sélectionne
     normalement). Aucun PNG livré : toujours du placeholder géométrique en
     unités monde (damier, pastilles, anneau doré, 🔒, Poulpette en
     `poulpette_idle` 1:1). Reste à dessiner : `world_map_bg`,
     `map_marker_island`/`map_marker_city`, `map_poulpette` — voir plus bas
     pour les specs visuelles complètes.

     - `world_map_bg` : **960×432**, 1 frame. Pas une carte de jeu (aucune
       grille de collision), mais même taille de pixel. Surfaces visibles
       relevées pour choisir la taille : 800×360 unités sur le téléphone
       visé, 640×360 sur un 16:9 1080p, 610×274 au repli densité 2 du
       téléphone visé, jamais plus de 400 de haut ni ~950 de large sur un
       téléphone (zoom ≥ 2). L'image centrée couvre donc tous les cas.
       - **Zone sûre** (toujours visible) : x 176–784, y 80–352 (608×272).
         Terres utiles, marqueurs, Poulpette, noms et routes y tiennent
         entièrement. Au-delà : marge perdue, rognée selon l'écran — mer
         (haut, côtés) ou continent (bas) sans aucun détail important.
         Aucune île coupée par le bord de l'image.
       - Bandes recouvertes par l'interface (téléphone visé, image centrée) :
         titre « La Mer des Bulles » en haut à gauche (y < 88, x < 280),
         bouton ✕ en haut à droite, fiche de destination en bas (y > 320 ;
         y > 296 au repli densité 2). Aucun marqueur ni nom dessous.
       - **Géographie** (cohérente avec `GAME_DESIGN.md` §5) : la Mer des
         Bulles occupe le nord et le centre ; un **continent** borde le sud
         et sort de l'image par le bas. Normandie est sur sa côte nord (on y
         va au Bato) ; Luxembourg-Ville est **dans les terres**, à l'est,
         au moins ~48 px de bois et de collines entre elle et la mer (pas de
         façade maritime, le Bato n'y va pas). La côte monte d'environ y 245
         à l'ouest à y 215 à l'est. Une route de terre relie l'ouest à l'est
         du continent.
       - **Ancres proposées** (centre du marqueur, en pixels de l'image, à
         ajuster au dessin puis recopier dans le code) : Île des Guilis
         (360, 184), Île du Dodo (608, 128), Normandie (256, 262),
         Luxembourg-Ville (688, 276). Même disposition relative que
         l'actuelle, resserrée dans la zone sûre.
       - **Îles** : silhouettes recalculées depuis la grille du jeu
         (`assets-src/cartes/dump_map.ts`) à 3 px par case — Guilis 40×24 →
         ~120×72, Dodo 36×26 → ~108×78 — puis peintes à la main (pas une
         réduction de `map_guilis`/`map_dodo`). On doit les reconnaître :
         Guilis herbe, sable, 3–4 couronnes d'arbres rondes, la maison (toit
         rouge, ~5×4 px) et le ponton ; Dodo son lagon, ses haut-fonds, ses
         récifs et des taches roses de cassonade.
       - **Pas de divulgâchage** : Normandie et Luxembourg-Ville sont
         `revealOnly` (ni marqueur ni route avant leur quête), mais le fond
         est le même du début à la fin. Le continent reste donc générique à
         leurs emplacements (patchwork de champs, haies, bois, la route) :
         aucune ville, vache, bâtiment ni falaise reconnaissable ; leur
         identité arrive avec le marqueur et le nom. Idée à valider avec
         l'utilisateur plus tard, pas dans cette fiche : des nuages qui se
         dissipent au déblocage (calque en plus, code en plus).
       - **Style et palette** : vue de dessus avec la tranche 3/4 des terres
         (sable ou falaise de 2–3 px au sud, ombre portée d'1 px sur l'eau
         côté sud-est : lumière unique en haut à gauche). Mêmes rampes que
         `guilis.lua`/`dodo.lua` pour que les îles lointaines ressemblent aux
         vraies : mer profonde `#172f6e`/`#1d3a86`/`#2b52a6`, haut-fonds
         `#3a98c8`/`#4cb3dd`/`#82d3ee`, écume `#c4ecf8`/`#f2fbff` (1 px sur
         les rives), sable `#e0c085`/`#f0d59c`/`#f9e8bf`, herbe
         `#58a03c`/`#6cb64a`/`#88cb5d`, chemin `#b8905a`/`#d3ad73`. Signature
         « Mer des Bulles » : petites grappes de bulles (cercles de 3 à 5 px,
         reflet 1 px) et vaguelettes (arcs de 3 px) semées à la main,
         espacées, jamais sous un marqueur ni sur une route. Palette fermée,
         aucune transparence partielle, **aucun texte dans l'image** (les
         noms sont dessinés par le code). Rose des vents facultative, dans
         la marge perdue seulement.
     - `map_marker_island` et `map_marker_city` : **32×32 unités, planche de
       3 frames** (96×32) : normal / sélectionné / verrouillé. 32 unités =
       96 pixels réels ≈ 37 px CSS sur le téléphone visé : lisible, du même
       ordre que les icônes du Sac, sans cacher l'île ; la zone de tap reste
       `TAP_R` = 46 px CSS. Recommandation : **un marqueur par mode de
       transport** (comme le code) — il dit au joueur comment il ira, et
       resservira pour les destinations suivantes ; l'identité de chaque
       lieu vient du fond (îles) et du nom. Des vignettes par destination
       restent possibles, à trancher avec l'utilisateur.
       - Île / Le Bato : médaillon **rond** (~26 px), fond crème de Poulpette
         (`#f7eecb`, lumière `#fdf9e6`), contour brun-prune `#2a1c24` 1 px,
         ancre bleu mer `#2b52a6` au centre.
       - Ville / bus : médaillon **carré arrondi** (~24 px), même fond et
         contour, avant de bus de face dans les teintes de `prop_bus`
         (carrosserie `#4a5a78`, vitres `#a8d8e8`). Rond/carré = même
         langage que le repli placeholder.
       - Ombre portée 1 px en bas à droite intégrée ; bas du médaillon ligne
         29, rien au bord du cadre.
       - Frame 1 (sélectionné) : liseré doré `#efc321` de 1 px autour du
         contour, médaillon remonté d'1 px. Frame 2 (verrouillé, seule l'île
         du Dodo l'utilise aujourd'hui) : médaillon dans les gris du Chat
         (`#58595a`→`#9a9894`) et petit cadenas pixel ~7×7 à la place du
         pictogramme.
     - `map_poulpette` (**nouvel asset proposé**, remplace la réduction à
       0,58) : **24×24 unités, 4 frames** (96×24). Mini-Poulpette redessinée
       à la main, pas réduite : dôme crème, deux yeux 2×2 avec reflet blanc
       (un détail d'1 px ne tient pas, voir `METIER.md`), sourire de 2 px,
       quatre petits tentacules en éventail enroulés, dessous mauve ; ~18–20
       px de large, bas ligne 21. Les 4 frames : respiration/rebond d'1 px,
       comme `poulpette_idle`. Posée comme un pion de jeu de société sur le
       haut du médaillon (bas à 8 unités au-dessus du centre du marqueur,
       soit centre du pion = ancre − 17 en y). Dessiner `poulpette_idle` à
       1:1 à la place (48×48, ~40 de large) serait net mais masquerait
       l'île et les noms voisins.
     - **Traits de route** : garder **deux styles**, un par mode de transport
       (Bato depuis Guilis, bus depuis Normandie, `GAME_DESIGN.md` §5), mais
       pixelisés : 1 unité d'épaisseur (3 pixels réels — impossible de faire
       « plus fin » sans mélanger deux tailles de pixel), opaques ; on les
       distingue par la couleur et le rythme, pas l'épaisseur.
       - Le Bato : tirets 3 unités pleins / 3 vides, écume `#f2fbff`, en
         ligne droite sur la mer (les ancres ci-dessus laissent les trajets
         Guilis→Dodo et Guilis→Normandie au-dessus de l'eau).
       - Le bus : points d'1 unité toutes les 3 unités, ambre `#efc321`, qui
         **suivent la route de terre peinte** (polyligne de points de
         passage relevés dans l'image, livrés avec le fond, par exemple
         (256, 262) → (330, 288) → (450, 296) → (570, 300) → (688, 276)) au
         lieu d'une ligne droite à travers champs. Route peinte en tons de
         chemin sombres (`#a07c4b`/`#b8905a`) pour que l'ambre ressorte.

   ✅ **Carte du monde dessinée (29/09/2026, en attente de l'avis de
   l'utilisateur)** : `world_map_bg` 960×432, quatre marqueurs **par
   destination** (tranché par l'utilisateur : `map_marker_guilis`,
   `map_marker_dodo`, `map_marker_normandie`, `map_marker_luxembourg`,
   32×32 × 3 frames, à la place de `map_marker_island`/`map_marker_city`)
   et `map_poulpette` 24×24 × 4 frames, dans `assets-src/ui/carte_monde/`.
   Ancres de la fiche gardées telles quelles ; les îles sont placées pour
   que marqueur et pion ne cachent ni la maison des Guilis ni le lagon du
   Dodo. `WorldMapPanel.ts` : champ `marker` par destination, `routeVia`
   relevé sur la route peinte, pion animé. Test : `scripts/smoke_carte_monde.mjs`.

   ✅ **Relecture `pixel-artist` faite (28/09/2026)**, sans dessin ni
   livraison (demande de l'utilisateur). La fiche initiale avait été rédigée
   par la session `senior-developer` sans consultation (l'agent n'était pas
   disponible dans son environnement). Corrigé : la carte du monde (espace de
   dessin, tailles, positions, routes, Poulpette dédiée) et la taille du bus
   (point ouvert). Relu sans changement : Luxembourg-Ville, ses intérieurs,
   la clé et les PNJ — dimensions tirées du code, à revérifier au moment de
   dessiner comme d'habitude. **Restent à trancher avec l'utilisateur avant
   de dessiner** : marqueurs par transport ou par destination, (bus :
   tranché, arrêt de bus sur une case), et l'apparence de Charel, Dédé et
   Petit-Choupisson.

**Agents** : **pixel-artist** (dessin Aseprite, intégration des assets),
game-master (lisibilité), senior-developer (zoom entier), tech-lead (revue).

## Itération 4 — Beta 2 et suite

- [ ] Plus de cartes, boss, météo/heure du jour, succès…
- [ ] Monitoring léger (taille du bundle, Lighthouse PWA).
- [ ] Polissage performance (Android milieu de gamme, 60 fps).
- [x] **Musique et effets sonores** (branche `claude/musique`, en attente de l'avis de l'utilisateur) : un thème synthétisé par carte (Guilis, Dodo, Normandie, Luxembourg, DLR, Audun, Sóller, Moselle) et un pour l'écran « Fin » ; les intérieurs jouent une version dépouillée (une voix, filtre passe-bas) ; couche de combat quand un monstre a repéré Poulpette ; la sieste ralentit et filtre la musique ; fondu enchaîné entre cartes ; musique suspendue quand l'onglet est masqué. Effets de combat refaits (coup, mort, dégât, propulsion, éclatement, défaite) et alerte des monstres chargeurs. Aucun réglage de plus (le réglage « Son » coupe tout), pas d'ambiances. Écoute dans la page `/debug`. Pistes : réglage de volume, thèmes d'intérieur propres, bruits de pas.
- [x] **Textes rangés par carte** (`src/game/text/`, refactor pur) : un fichier par carte, guide `LISEZ-MOI.md`, contrôle `scripts/verif_textes.mjs`. À venir : réécriture des dialogues (l'utilisateur) et des textes provisoires `TODO(narrative)` (DLR, libellés de quêtes), uniquement dans ce dossier.

### Normandie — troisième carte (en cours)

Fil narratif complet dans **[GAME_DESIGN.md](GAME_DESIGN.md)** (le but ultime
de Poulpette : retrouver chatChoux et Choupisson).

- [x] Carte (60×44, mer au nord, bocage sur les autres bords), bâtiments posés
      en dur, deux nouveaux monstres extérieurs (Chat sauvage, Mouette).
- [x] Trajet en bateau depuis l'île des Guilis, dialogue de révélation de la
      Grosse Marmotte, PNJ Geoffrey et Yoann, Vaches.
- [x] Fonction de gameplay des bâtiments : Premier appartement, ESIGELEC
      (Hall d'entrée + « Devoir surveillé »), Boucherie de Yoann et Rotomagus
      ont tous les quatre un intérieur jouable.
- [x] Serveur du Rotomagus (**Dédé**) : révèle la piste du Luxembourg et fait
      apparaître le bus entre le Rotomagus et l'enclos des Vaches
      (`Normandie.ts::unlockBus`, `Game.ts::talkToDede`).
- [ ] Objets uniques légendaires : DST de math et Terrine de Yoann
      implémentés, 1 autre encore non nommé ; réécriture du coût de la
      première amélioration de la maison toujours en attente.

### Luxembourg-Ville — quatrième carte (implémentée)

Suite directe de la scène du Rotomagus (voir ci-dessus et
`GAME_DESIGN.md` section 6). Atteinte en bus depuis Normandie, et depuis
n'importe où une fois débloquée (carte du monde, voir « Interface » ci-dessous).

- [x] Carte (60×44, comme Normandie), pavée, bâtiments décoratifs sans porte
      (densité urbaine) et deux bâtiments accessibles (Clausen, l'Appartement
      miteux), Gare centrale (bus) et Belval (zone libre).
- [x] Intérieurs : Clausen (`clausenBar`, PNJ **Charel**, la clé de
      l'appartement sur une table), l'Appartement miteux entrée/cuisine
      (`appartementMiteux`) et sa chambre (`appartementMiteuxChambre`, la note
      « Stage terminé ! »).
- [x] PNJ **Petit-Choupisson**, à Belval, une fois la note lue : évoque DLR,
      point de choix ouvert de retour à la Gare centrale.
- [x] Quête suivie « Cap sur le Luxembourg » (`SaveData.quests.capLuxembourg`,
      `SAVE_VERSION` 9), nouvel objet de quête unique `cle_appartement`.
- [x] Monstres de ville : **Pigeon grand-ducal** (`pigeon`, chargeur
      télégraphié) et **Renert** (`renert`, poursuite simple), 7 points
      (`LUXEMBOURG_MONSTER_SPAWNS`), test `scripts/smoke_monstres_luxembourg.mjs`.
- [x] Sprites du Pigeon grand-ducal et du Renert dessinés avec Aseprite
      (natif 144×144 affiché 48×48, 4 frames, `assets-src/monstres/pigeon/`
      et `renert/`), livrés et déclarés dans `assets.json` ; le test de
      fumée vérifie qu'ils sont chargés, dessinés et animés. Avis de
      l'utilisateur attendu.
- [x] DLR (Allemagne) : **implémenté** avec des placeholders (branche
      `claude/dlr`, en attente de l'avis de l'utilisateur) — voir « DLR —
      cinquième carte » ci-dessous. Audun-le-Tiche et Port de Sóller :
      **implémentés** avec des placeholders — voir « Audun-le-Tiche et Port
      de Sóller — sixième et septième cartes » plus bas.

### DLR (Allemagne) — cinquième carte (implémentée, placeholders)

Suite du point de choix ouvert à la Gare centrale de Luxembourg-Ville. Fil
narratif complet dans **[GAME_DESIGN.md](GAME_DESIGN.md)** (sections 1, 2, 3,
4, 5, 6 et noms figés), d'après la version de l'utilisateur dans
`brouillon-histoire.md`. **Dialogues** : l'utilisateur n'en a pas écrit ; le
code porte des répliques minimales fonctionnelles marquées
`TODO(narrative)` (`Game.ts`, `InventoryPanel.ts`) à réécrire par le
narrative-designer. Les sprites n'existent pas (placeholders géométriques ;
assets Aseprite plus tard sur demande, le moteur bascule tout seul).

- [x] Carte `dlr` (`src/game/world/Dlr.ts`, 60×44, béton et espace vert,
      route de 4 tuiles à l'ouest `Tile.Road`, labo au centre-nord, AirBnb
      humide au nord-est, table de pique-nique devant le labo, arrêt de bus au
      sud-est, bâtiments décoratifs sans porte ni écriture) ; `MapId`,
      `MAP_BACKGROUNDS` (`map_dlr`, inerte tant que le PNG n'est pas livré),
      destination de `WorldMapPanel` (bus, `revealOnly`, marqueur
      `map_marker_dlr` non dessiné, débloquée à `capLuxembourg.step >= 5`,
      dérivé au chargement).
- [x] Intérieurs : **Laboratoire mécatronique** (`laboMecatronique`, 20×13,
      bandes jaunes, bras robotique 2×2, imprimante 3D, tableau, vitrine,
      cafetière) et **AirBnb humide** (`airbnbHumide`, 14×9, porte
      `Tile.DoorClosed` puis `DoorAirbnb` une fois `cle_airbnb` en poche,
      dérivé de l'inventaire).
- [x] PNJ **Christof** (labo, près du bras robotique).
- [x] Monstres **Kehrbot** (4 points, poursuite simple) et **Chariot fou** (2
      points, chargeur télégraphié verrouillé nord-sud : `CHARGER_CONFIG`
      étendu avec `telegraphTime`, `chargeDist`, `lockAxisY`), clés
      `dlr:<indice>` (ne jamais réordonner `DLR_MONSTER_SPAWNS`).
- [x] Objets : `cle_airbnb` (quête, unique) et `pc_minecraft` (légendaire,
      unique), section du Sac, icônes non dessinées (pastille).
- [x] Quête suivie « Cap sur DLR » : `SaveData.quests.capDlr`, `SAVE_VERSION`
      10 + migration, entrée `QUEST_DEFS`, scénarios et formulaires de
      `/debug`. Test : `scripts/smoke_dlr.mjs`.
- [x] Bus DLR → Audun-le-Tiche : ouvert (drapeau `AUDUN_ENABLED` supprimé).
      Le bus de DLR à l'étape 4 passe la quête à l'étape 5 et la carte du
      monde propose Audun-le-Tiche ; « Cap sur DLR » passe à `done` à la
      première arrivée à Audun-le-Tiche.
- [x] Sprites dessinés avec Aseprite (branche `claude/dlr-assets`, en
      attente de l'avis de l'utilisateur) : `monster_kehrbot` et
      `monster_chariot_fou` (natif 144×144 → 48×48), `npc_christof` (192×288
      → 64×96), `item_cle_airbnb` et `item_pc_minecraft` (68×68, le PC
      légendaire), `map_marker_dlr` (32×32 × 3). Test de fumée :
      `scripts/smoke_dlr_assets.mjs`.
- [x] Carte extérieure peinte avec Aseprite (branche `claude/dlr-assets`, en
      attente de l'avis de l'utilisateur) : `map_dlr` (1920×1408,
      `assets-src/cartes/dlr/dlr.lua`, grille contrôlée contre le jeu),
      enseigne « LABO MÉCATRONIQUE » peinte sur la façade, table de
      pique-nique peinte vide.
- [x] Clé de l'AirBnb sur la table de pique-nique : sprite
      `prop_pique_nique_cle` (28×22, `assets-src/objets/pique_nique_cle/`)
      posé par `Game.ts::drawPaintedMapOverlays` tant que `cle_airbnb` n'est
      pas dans le Sac. Test : `scripts/smoke_carte_dlr.mjs`.
- [x] Quatre décors tapables d'ambiance (branche `claude/dlr-decor`) :
      soufflerie, antenne-relais, abri à vélos, borne de recharge
      (`Dlr.ts::DLR_DECORS`). Test : `scripts/smoke_dlr_decor.mjs`.
- [x] **Décors tapables peints dans `map_dlr.png` (pixel-artist, 03/10/2026,
      avis de l'utilisateur attendu)** : antenne-relais, abri à vélos et
      borne de recharge peints directement dans la carte, dans leur zone (pas
      de prop : rien ne disparaît en jeu) ; la soufflerie était déjà un bloc
      peint. Test : `scripts/smoke_dlr_decor.mjs` (teinte propre de chaque
      décor dans sa zone, visible en jeu).
      Audit du 03/10/2026 (avant correction) sur `map_dlr.png` : la soufflerie (tuiles 40-50 ×
      15-20) est un bloc de halle d'essais bien identifiable ; antenne
      (zone 336-400 × 240-304), vélos (272-400 × 624-688) et borne
      (144-208 × 304-368) sont de la pelouse ou du béton nu, rien de peint.
      Pistes : l'appui-vélos peint (deux vélos, ~1106-1142 × 400-414) et le
      mât de toit du labo existent déjà ailleurs sur la carte.
- [x] Intérieurs peints avec Aseprite (branche `claude/dlr-assets`, en
      attente de l'avis de l'utilisateur) : `map_labo_mecatronique` (640×416,
      `assets-src/cartes/labo_mecatronique/`) et `map_airbnb_humide`
      (448×288, `assets-src/cartes/airbnb_humide/`), grilles contrôlées
      contre le jeu ; bureau peint vide, le PC avec Minecraft est le sprite
      `prop_bureau_pc` (38×32, `assets-src/objets/bureau_pc/`) posé par
      `Game.ts::drawPaintedMapOverlays` tant que `pc_minecraft` n'est pas
      dans le Sac. Test : `scripts/smoke_interieurs_dlr.mjs`.

**Choix par défaut retenus à l'implémentation** (l'utilisateur peut les
changer) :
- « Carte nettoyée » : compteurs `kehrbots` (0 à 4) et `chariots` (0 à 2)
  dans `capDlr`, comptés aux étapes 1 et 2 (respawn normal) ; à 4/2 la quête
  passe à l'étape 3 (retour à Christof) et **DLR se vide sans respawn** dès
  cet instant (interprétation : le brief disait « une fois la quête rendue »,
  vider dès que les compteurs sont pleins évite de recroiser des monstres en
  rentrant voir Christof).
- Chariot fou : chatouillé comme les autres monstres ; défaite « Arrêt
  d'urgence ! » (Kehrbot : « Mise en veille… » + bip triste `sad`).
- Christof : répliques en français avec le marqueur « (en anglais) ».
- Carte du monde : trait de bus Luxembourg → DLR (`busFrom`) ; DLR est
  visible de partout dès qu'elle est débloquée (la règle `Destination.from`,
  « pas depuis Normandie », a été supprimée le 01/10/2026 : voir « Carte du
  monde simplifiée » plus bas).
- « Cap sur le Luxembourg » n'est pas modifiée ; « Cap sur DLR » reste
  `active` à l'étape 5. Récompense : 15 XP au retour à Christof.
- L'AirBnb humide (clé puis PC) est hors quête.
- Positions : labo au centre-nord, AirBnb humide au nord-est, table de
  pique-nique devant le labo, arrêt de bus au sud-est.
**Stats indicatives** (proposition du narrative-designer, à équilibrer avec
le game-master ; même échelle que `MONSTER_KINDS`) :
- **Kehrbot** — poursuite simple : PV 5, patrouille 30, poursuite 45 (lent),
  détection 170 (tenace), contact 1, xp 12, respawn 60 s. « Se met en veille »
  (bip triste) à la défaite.
- **Chariot fou** — chargeur télégraphié (`updateCharger`), immobile (garé)
  hors charge : PV 6, détection 140, télégraphe 0,5 s (feux clignotants),
  vitesse de charge 190 **verrouillée sur l'axe de la route** (nord-sud),
  portée max 200 px puis freinage, dégâts 2 en charge / 1 au contact,
  récupération 1,2 s, xp 15, respawn 70 s.
- Points (en tuiles, à ajuster sur la carte) : Kehrbot au nord-est,
  nord-ouest, sud et sud-est du labo (à 8 tuiles au moins de l'arrêt de bus,
  de la porte du labo et de la table de pique-nique, comme à Luxembourg-Ville,
  avec un smoke test) ; Chariot fou sur la route de l'ouest, un au nord, un
  au sud.

**Points ouverts** (à trancher avec l'utilisateur ; la plupart ont reçu un
« choix par défaut » ci-dessus, implémenté, en attendant sa décision) :
- Christof près du bras robotique et arrêt de bus au sud-est : encore des
  *(propositions)*, gardées mais non validées.
- Emplacement du Laboratoire, de l'AirBnb humide et de la table de
  pique-nique sur la carte ; taille et plan de l'intérieur de l'AirBnb humide.
- « Carte nettoyée des monstres » alors que les monstres réapparaissent :
  compter les chatouilles dans la quête (4 + 2) ou suspendre le respawn à DLR
  jusqu'à la fin de la quête ? *Choix par défaut implémenté* : compteurs dans
  `capDlr` (étapes 1 et 2), et dès qu'ils sont pleins (étape 3) DLR se vide sans
  respawn.
- Comment « chatouiller » un Chariot fou (le Kehrbot « se met en veille » ;
  rien d'écrit pour le Chariot).
- Le PC avec Minecraft n'a aucun rôle écrit (ni porte à débloquer ni prérequis
  du départ pour Audun-le-Tiche) ; il fait 4 objets légendaires avec le DST,
  la terrine et la veste alors que la première amélioration de la maison en
  demande 3 (amélioration en pause).
- L'AirBnb humide est-il une étape de la quête ou reste-t-il optionnel ?
- Retour vers Christof : « Christof dit qu'Anaelle... » suppose que Poulpette
  retourne lui parler une fois la carte nettoyée.
- **Anaelle = chatChoux** : lu ainsi (Anaelle est le prénom de chatChoux, une
  humaine, tel que Christof le dit) ; à confirmer.
- Christof parle anglais mais le jeu est entièrement en français : afficher
  ses répliques en français avec un signe « (en anglais) », ou un peu
  d'anglais réel ?
- Carte du monde : le bus part de Normandie (hub) ; DLR se rejoint depuis la
  Gare centrale et Audun-le-Tiche depuis DLR. Définir d'où partent les traits
  de bus (`WorldMapPanel.ts::drawRoutes`) et si DLR est accessible depuis
  Normandie.
- Faut-il clore « Cap sur le Luxembourg » (`stage: "done"`) à l'arrivée à DLR ?
- Récompense (XP) de « Cap sur DLR » : non précisée.


### Audun-le-Tiche et Port de Sóller — sixième et septième cartes (implémentées, placeholders)

Suite de « Cap sur DLR ». Fil narratif complet et dialogues finaux dans
**[GAME_DESIGN.md](GAME_DESIGN.md)** (sections 2, 3, 4, 5, 6 et « Spécification
d'implémentation »). Tout est en **placeholders** (formes géométriques, aucun
asset) ; chaque entité garde son chemin sprite (planches déclarées dans
`Sprites.ts`, non livrées) et son repli.

- [x] Cartes `audun` (`Audun.ts`, 48×36) et `soller` (`Soller.ts`, 60×44),
      intérieurs `hallImmeuble`, `dernierAppartement`, `carrefour`, `hotelSoller`, `chambre44`,
      `restaurantPaella` ; 17 nouvelles tuiles (`Tile.RedEarth` à
      `Tile.PaellaPan`) ; `MapId`, `travelTo`, sorties `Exit` par carte.
- [x] Monstres : **Droguée** et **Guêpe de mirabelle** (4 points chacune, Audun,
      clés `audun:<indice>`), **Méduse** (4 points dans l'eau, **aquatique** :
      `MonsterKindDef.aquatic` + `GameMap.leavesWater`, ne quitte jamais son plan
      d'eau, recul d'un coup compris) et **Touriste** (4 points sur la promenade,
      Sóller, clés `soller:<indice>`). Réutilisent les deux machines à états
      (`CHARGER_CONFIG` gagne `chargeDamage` : le Touriste ne fait que 1 dégât
      même en ruée).
- [x] PNJ : **Propriétaire**, **Bébé-Poulpette** (disparaît dès
      `capMajorque.step >= 4`), **Serveuse**.
- [x] Objets : `cle_boite_aux_lettres` et `lettre_hotel_soller` (quête,
      uniques ; la lettre se relit d'un tap dans le Sac), `plant_tomate_cerise`
      et `paella_poulet` (légendaires uniques, section « Objets légendaires »).
      Sauvegarde à `capAudun.step >= 2` / `>= 3` : clé / lettre redonnées au
      chargement.- [x] **Hôtel de Port de Sóller fermé sans la paëlla** (sans message, comme le
      Rotomagus avec la terrine) : porte posée en `Tile.DoorClosed`, basculée en
      `Tile.DoorHotel` par `Soller.ts::unlockHotel()` dès `paella_poulet > 0`
      (ramassage et chargement, donc aussi les sauvegardes existantes). Aucun
      changement de format de sauvegarde. Grille de `map_soller` régénérée
      (`soller.lua` : `DoorClosed`), scénarios `/debug` à jour.
- [x] **Hauts-fonds à Port de Sóller** : `addShallowShoreline(2)` en fin de
      `Soller.ts::generate` (~90 cases `Tile.Shallow` le long du sable, ×0,72) ;
      l'eau au large reste solide. La Méduse reste en eau profonde
      (`leavesWater` inchangé). `soller.lua` compare la grille en appliquant la
      même règle (PNG inchangé, le dégradé peint couvre déjà la bande).
- [x] Quêtes suivies « Cap sur Audun-le-Tiche » (`capAudun`, 4 étapes) et
      « Cap sur Majorque » (`capMajorque`, 5 étapes), `SAVE_VERSION` 11 +
      migration 10 → 11 (`sanitizeCapAudun`, `sanitizeCapMajorque`), entrées
      `QUEST_DEFS`, scénarios et formulaires de `/debug`.
- [x] Chaîne de bus Normandie > Luxembourg > DLR > Audun > Sóller : marqueurs
      `map_marker_audun` / `map_marker_soller` (repli : pastilles `#a8553a` et
      `#e0a94a`), `Destination.busFrom` (trait de la chaîne), `revealOnly`.
      Déblocages dérivés (`capDlr.step >= 5`, `capAudun.step >= 3`), sans champ
      de plus. (Une première version limitait la visibilité par carte avec
      `Destination.from` ; supprimé, voir « Carte du monde simplifiée ».)
- [x] Messages à usage unique `audun_arrivee` et `soller_arrivee` (`firstTime`).
- [x] Test : `scripts/smoke_audun_soller.mjs`.
- [x] **Carte du monde simplifiée (01/10/2026)** : un lieu débloqué est visible
      et joignable depuis n'importe quelle carte (`Destination.from` supprimé,
      `visibleDestinations()` = `!revealOnly || unlocked`). `busFrom` et le tracé
      en chaîne restent, purement visuels. Luxembourg-Ville (688, 276) → (510, 300)
      et DLR (836, 300) → (637, 288), sur la route peinte, pour que tous les
      marqueurs tiennent dans x ∈ [190, 770] (DLR était hors écran sur un écran
      large : le fond est centré et rogné). Test : `scripts/smoke_carte_monde.mjs`
      (partie 3 : 7 destinations visibles et cliquables depuis chaque carte, deux
      écrans, voyage direct).
- [x] **Fond de la carte du monde recalé (pixel-artist, 01/10/2026, avis de
      l'utilisateur attendu)** : `world_map_bg.lua` lit les ancres et les
      `routeVia` dans `WorldMapPanel.ts` (le build échoue si un point ambré du
      bus n'est pas au centre de la route peinte). Route de terre Normandie →
      Luxembourg-Ville (510, 300) → DLR (637, 288), tout droit sous le trait
      DLR → Audun-le-Tiche (740, 254), puis jusqu'au bord est ; clairière de
      prairie sous chaque marqueur à terre (ni arbre ni colline dans le cadre
      du marqueur, du pion et du nom) ; couloir libre sous le trait Audun →
      Sóller ; petite île de Majorque sous Port de Sóller (720, 95) avec jetée,
      voilier, maison ocre et pins. Marqueurs `map_marker_audun` (chevalement
      de mine rouille, maison grise) et `map_marker_soller` (maison ocre,
      palmier, plage) livrés : plus de pastille placeholder.
- [x] **Dernière carte « Est de la Moselle frontalière »** : implémentée en
      placeholders (voir la section « Est de la Moselle frontalière » plus
      bas). Le fondu de Bébé-Poulpette (étape 5) enchaîne sur la Moselle ;
      l'écran « À suivre… » provisoire (`FIN_PROVISOIRE`) a disparu. Retour
      possible seulement après la fin (arrêt de bus actif + marqueur de carte
      du monde).
- [x] **Monstres dessinés (pixel-artist, 02/10/2026, avis de l'utilisateur
      attendu)** : `monster_droguee`, `monster_guepe_mirabelle`,
      `monster_meduse`, `monster_touriste` (Aseprite, natif 144×144 → 48×48,
      teintes de base des placeholders). Test :
      `scripts/smoke_monstres_audun_soller.mjs`.
- [x] **PNJ et icônes du Sac dessinés (pixel-artist, 02/10/2026, avis de
      l'utilisateur attendu)** : `npc_proprietaire`, `npc_serveuse`,
      `npc_bebe_poulpette`, `item_cle_boite_aux_lettres`,
      `item_lettre_hotel_soller`, `item_plant_tomate_cerise`,
      `item_paella_poulet`. Tests : `scripts/smoke_pnj_audun_soller.mjs`,
      `scripts/smoke_sac_audun_soller.mjs`.
- [x] **Cartes peintes d'Audun-le-Tiche (pixel-artist, 02/10/2026, avis de
      l'utilisateur et revue tech-lead attendus)** : `map_audun`,
      `map_hall_immeuble`, `map_dernier_appartement`, `map_carrefour`,
      `prop_plant_tomate` (posé par le moteur). Test :
      `scripts/smoke_carte_audun.mjs`.
- [x] **Cartes peintes de Port de Sóller (pixel-artist, 03/10/2026, avis de
      l'utilisateur et revue tech-lead attendus)** : `map_soller`,
      `map_hotel_soller`, `map_chambre44`, `map_restaurant_paella`,
      `prop_paella` (posé par le moteur). Test :
      `scripts/smoke_carte_soller.mjs`.

**Choix par défaut retenus à l'implémentation** (à valider avec le
game-master / l'utilisateur) :
- Stats indicatives : Droguée PV 4, poursuite 32, détection 90, xp 10 ;
  Guêpe de mirabelle PV 2, piqué 175 (2 dégâts), détection 100, xp 10 ;
  Méduse PV 4, poursuite 22, détection 110, xp 10 ; Touriste PV 4, ruée 150
  sur 90 px (1 dégât), détection 100, xp 12. Respawn 50 à 60 s.
- Droguée : pas de « léger ralentissement » du joueur au contact de sa fumée
  (la doc laisse la valeur à fixer) ; seulement 1 dégât de contact.
- Récompenses d'XP : 15 à la lecture de la lettre, 25 aux retrouvailles avec
  Bébé-Poulpette.
- Positions : Dernier appartement au centre d'Audun, Carrefour au nord-est
  côté route, bus à l'est ; hôtel au centre-est de Sóller, restaurant côté
  plage, bus au sud-est. Dernier appartement en deux cartes : entrée de l'immeuble (boîtes aux lettres, ascenseur en panne, escalier) puis la pièce à l'étage.
- Gag de la Serveuse : après le cri, fondu et retour devant le restaurant,
  paëlla gardée ; reprendre la table dit « déjà pris » ; la Serveuse rassure
  si Poulpette revient lui parler.
- Textes provisoires (`TODO(narrative)`) : accueil de la Serveuse, texte de la
  caisse et du rayon jardinerie, annonce du bus vers Majorque.


### Est de la Moselle frontalière — huitième et dernière carte (implémentée en placeholders, assets à dessiner)

La **fin du jeu** : la maison de chatChoux et Choupisson. Fil narratif, tailles,
fiches et spécification complète dans **[GAME_DESIGN.md](GAME_DESIGN.md)**
(sections 1, 2, 4, 5, 6 « Fin du jeu » et « Spécification d'implémentation
(Est de la Moselle frontalière) »). Décisions de l'utilisateur : **aucun
monstre, aucun objet** (ni légendaire), **aucune pièce verrouillée**, accès
par fondu depuis la chambre 44, écran de fin **« Fin »** (et non « À suivre... »)
après la discussion avec chatChoux et Choupisson. Ids, nom de quête, positions
et dialogues sont **validés** (passe de relecture des dialogues possible après
le déploiement en staging). **Le code est écrit** (branche `claude/moselle`,
placeholders, `SAVE_VERSION` 12) ; l'écran de fin provisoire (`FIN_PROVISOIRE`,
« À suivre… ») a disparu. Reste : les assets (voir plus bas).

**Décidé par l'utilisateur (03/10/2026)** : retour possible après la fin (un
**arrêt de bus** posé sur la carte extérieure, actif **seulement après la
fin**, et un marqueur `map_marker_moselle` sur la carte du monde, visible de
partout une fois la Moselle atteinte, destination choisissable une fois la
fin vue) ; après l'écran « Fin », un tap le ferme et Poulpette reste dans le
salon, libre de ses mouvements (répliques de boucle) ; sortie de la maison =
porte d'entrée, mur sud du salon ; jardin accessible uniquement depuis le
salon ; rivière en eau peu profonde qui ralentit sans bloquer ; PC avec
Minecraft de DLR non lié au PC portable gris ; veste de Choupisson non
retirée du Sac ; voitures : Renault Captur **grise** et Peugeot 208
**anthracite**, solides et **tapables** (décision du 08/10/2026) ; seule la discussion du salon déclenche la
fin ; anciennes sauvegardes de test sans importance (reset total). **Rien
d'ouvert** (GAME_DESIGN.md, section 6, « Questions ouvertes »).

**Évolution future (v2, hors périmètre actuel)** : une **cinématique de fin**
est prévue par l'utilisateur dans une v2. L'écran « Fin » actuel est un
écran simple, à remplacer à ce moment-là ; ne rien préparer de plus
maintenant.

**Développement** (placeholders d'abord, ordre suggéré) :
- [x] Neuf cartes (`MapId`, classes `GameMap`, `travelTo`/`enterMap`, liste de
      validation de `currentMap` dans `SaveManager.ts`) : `moselle` **72×52**,
      `salonMoselle` **24×16**, `jardinMoselle` **32×24**, `couloirMoselle`
      **22×6**, `chambreCouple` **18×12**, `chambrePoulpette`,
      `deuxiemeChambre` et `bureauMoselle` **14×10**, `salleDeBain` **12×9**
      (cases de 32 px ; ids validés).
- [x] Liaisons (`GameMap.links`) : porte de la maison (mur sud) → salon ; salon ↔ jardin ;
      salon ↔ couloir (escalier) ; couloir → 5 portes (bureau, chambre du
      couple, chambre de Poulpette, deuxième chambre, salle de bain) ; chaque
      pièce ressort sur le couloir ; aucune porte verrouillée ; jardin sans
      sortie vers l'extérieur ; rivière en eau peu profonde (ralentit, ne
      bloque pas) ; **arrêt de bus** (`Tile.Bus`, case (8, 42)) posé
      seulement quand `capMoselle.step >= 2` (fin vue), pas de ponton.
- [x] Fondu d'arrivée depuis la chambre 44 (remplace `FIN_PROVISOIRE`,
      supprimé) ; point d'arrivée extérieur, case (6, 26). **Non fait** :
      Bébé-Poulpette qui « arrive avec Poulpette » en suivante (la spécification
      d'implémentation la place seulement dans la chambre du couple).
- [x] PNJ : chatChoux et Choupisson (salon), Bébé-Poulpette (chambre du
      couple), Petit-Choupisson (deuxième chambre) ; Petit-Choupisson absent de
      Belval quand `capMajorque.step >= 5`.
- [x] Quête « Cap sur la Moselle » (nom validé) : `capMoselle`, `SAVE_VERSION`
      11 → 12 + migration par défaut (`sanitizeCapMoselle`), entrée
      `QUEST_DEFS`, scénarios et formulaires de `/debug`.
- [x] Scène finale : trois échanges courts dans le salon, puis écran « Fin »
      plein écran (dialogues validés, dans GAME_DESIGN.md section 6) ; un tap ferme l'écran, Poulpette reste dans le salon,
      réplique de boucle des PNJ (`capMoselle.step >= 2`).
- [x] Carte du monde : entrée `moselle` dans `WorldMapPanel.ts` (`revealOnly`,
      visible dès `capMoselle.step >= 1`, sélectionnable dès `>= 2`, ancre
      (580, 372)), arrivée au pied de l'arrêt de bus sans rejouer
      la quête ; `smoke_carte_monde.mjs` étendu à 8 destinations.
- [x] Décors d'ambiance tapables : 77 décors sur 30 cartes (branche `claude/decors-ambiance`, `world/Decors.ts`, textes dans `text/ambiance.ts`), une réplique chacun. Liste retenue dans `INTERACTIONS_PROPOSEES.md`.
- [x] **Voitures tapables** (décision du 08/10/2026) : Renault Captur et
      Peugeot 208, solides, zone de tap = voiture + 0,5 tuile, appuis (46, 28)
      et (53, 28), texte complet puis variante courte, suivi en mémoire
      (`MOSELLE_CAR_TAPS`, `Game.ts::tapMoselleCar`), rien en sauvegarde.
- [x] **Pont** sur la rivière (`Tile.Bridge`, x 30-33, y 26-27, sans
      ralentissement) et **potager** du jardin (enclos x 16-22, y 5-11, quatre
      carrés, brouette, arrosoir), placeholders. Test : `smoke_moselle.mjs`.
- [x] Test de fumée `scripts/smoke_moselle.mjs` (arrivée, pièces atteignables,
      PNJ aux bons endroits, Petit-Choupisson absent de Belval, fin).
- [x] Mettre à jour CLAUDE.md, README.md, GAME_DESIGN.md et CHANGELOG.md au
      moment de l'implémentation (retirer « fin provisoire »).

**Assets** (agent `pixel-artist`, planches déclarées dans `Sprites.ts` avec
repli placeholder ; **tout le reste avant chatChoux et Choupisson**) :
- [x] `map_moselle` **2304×1664** (dessinée, branche `claude/moselle-final-assets`, avis de l'utilisateur attendu) : prairie dorée, rivière claire, **pont de bois** (x 30-33, y 26-27), gués, dix maisons voisines sans porte, LA maison crème à volets turquoise et cinq fenêtres allumées, 70 arbres fruitiers et saules, portillon fermé, rond de gravier vide sur la case du bus. PNG ~0,7 Mo. ⚠️ La plus grande carte peinte du jeu (≈ 15 Mo décodée) : vérifier la mémoire et le 60 fps sur Android milieu de gamme. Test : `scripts/smoke_carte_moselle.mjs`.
- [x] Les deux voitures devant la maison : **Renault Captur grise** (46-47, 29) et **Peugeot 208 anthracite** (53-54, 29), peintes dans la carte, solides et tapables (zones de tap en code).
- [x] `map_salon_moselle` **768×512**, `map_couloir_moselle` **704×192**, `map_chambre_couple` **576×384**, `map_chambre_poulpette`, `map_deuxieme_chambre`, `map_bureau_moselle` **448×320** (branche `claude/moselle-interieurs-assets`, avis de l'utilisateur attendu).
- [x] `map_jardin_moselle` **1024×768** (branche `claude/moselle-final-assets`, avis attendu) : pommier, terrasse, cuisine d'extérieur, trampoline, potager (les quatre cultures comptées par les tests, sur leurs seuls carrés), brouette, arrosoir.
- [x] `map_salle_de_bain` **384×288** (même branche, avis attendu) : marbre, zellige, baignoire à mousse, deux vasques, douche à galets.
- [x] Contrôle : grilles des cartes contre le jeu (`dump_map.ts`), taille dessinée = taille de la carte en pixels, teintes des sprites bannies des cartes.
- [ ] `npc_bebe_poulpette` et `npc_petit_choupisson` : **déjà dessinés**, à vérifier dans leurs nouvelles pièces (fonds).
- [x] **`npc_chatchoux` et `npc_choupisson`** (humains, en couple), dessinés (branche `claude/moselle-final-assets`) : premier jet d'après `photo_cadre.jpg` (tenues de maison), puis redessinés le 09/10/2026 d'après une photo d'été, variante choisie par l'utilisateur parmi quatre propositions (robe à imprimé de feuilles-éventails et sac rond rouge ; t-shirt dip-dye orange→noir et épis), avis en jeu attendu. Ils se tiennent la main d'une case à l'autre. Test : `scripts/smoke_pnj_moselle.mjs`.
- [x] `map_marker_moselle` 32×32 × 3 états et **retouche de `world_map_bg`** (clairière sous l'ancre (580, 372), chemin depuis Luxembourg-Ville, rivière à deux ponts) ; `world_map_bg.lua` lit les ancres de `WorldMapPanel.ts`.
      `busFrom`) ; `world_map_bg.lua` lit les ancres de `WorldMapPanel.ts`.
