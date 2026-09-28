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
- [ ] Effet 2.5D : passer derrière un toit ou un feuillage (calque de premier plan, tri en Y).
- [ ] Écran titre + écran « installe-moi » PWA.
- [ ] Passer `GAME_VERSION` à `0.4.0-beta1`.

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
| `item_coquillage`, `_beignet`, `_cassonade` | 55 à 77 → 26 px d'écran | natif 68×68 → 26 px CSS (1 px natif = 1 px réel à densité 2,625) | coquillage, beignet et cassonade **intégrés** (étape 3) : `assets-src/objets/coquillage/` ; fiches objets variante 1 |
| `node_huitre`, `node_cassonade` | 120 et 84 → 30 | natif 90×90 → 30 unités (1 px natif = 1 px réel au zoom entier 3) | huître et cassonade **intégrées** (étape 3) : `assets-src/objets/huitre/`, `assets-src/objets/node_cassonade/` ; fiches variante 1 |
| icône PWA (`public/icons/`) | illustration « La vague » | 64×64, agrandie ×8 (512) et ×3 (192) | **intégrée** (étape 5) : `assets-src/icones/pwa/icone.lua` |
| `monster_chat_sauvage`, `monster_mouette` | placeholders (déclarés, non livrés) | 48×48 × 4 | description de `GAME_DESIGN.md` |
| `map_normandie` (60×44) | rendu par tuiles | 1920×1408 | **intégrée** (étape 6) : `assets-src/cartes/normandie/normandie.lua` |
| `ui_heart` | cœurs dessinés par le code | 16×16 × 2 | nouveau |
| `prop_bus`, `map_luxembourg`, `map_clausen_bar`, `map_appartement_miteux`, `map_appartement_miteux_chambre` | rendu par tuiles | voir fiche étape 8 | description de `GAME_DESIGN.md`/`ROADMAP.md` (étape 8, pas encore dessiné) |
| `npc_charel`, `npc_dede`, `npc_petit_choupisson` | placeholders (déclarés, non livrés) | voir fiche étape 8 | description de `GAME_DESIGN.md`/`ROADMAP.md` (étape 8, pas encore dessiné) |
| `item_cle_appartement` | pastille de couleur | natif 68×68 → 26 px CSS | fiche étape 8 |
| `world_map_bg`, `map_marker_island`, `map_marker_city` | placeholders géométriques (`WorldMapPanel.ts`) | voir fiche étape 8 | fiche étape 8 |

Les planches `tile_*` et `prop_*` déclarées dans `Sprites.ts` ne servent plus
depuis les cartes peintes : à retirer à la fin, pas à dessiner.

**Étapes** — une PR vers `staging` par étape, chacune montrée à l'utilisateur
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
   - [x] **DST de math de ChatChoux** (`item_dst_math`) — icône du Sac,
     objet légendaire, une copie de contrôle avec le nom « ChatChoux »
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
     `#4a5a78` (bleu-gris, à distinguer du bleu du Bato `#7a4f2a` marron/du
     bleu de l'eau), vitres `#a8d8e8` (même bleu clair que `Tile.GlassWall`,
     cohérent avec les vitres déjà peintes du Hall d'ESIGELEC), roues noires.
     Se pose à deux endroits : Normandie (entre le Rotomagus et l'enclos des
     Vaches, case (48, 24), simple herbe avant déblocage) et Luxembourg-Ville
     (Gare centrale, case (11, 38), présent en permanence dès l'ouverture de
     la carte).
   - **Carte Luxembourg-Ville** (`map_luxembourg`, carte `luxembourg`) —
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
   - **Clausen** (`map_clausen_bar`, carte `clausenBar`) — 16×11 cases =
     **512×352**. Bar moderne : comptoir (`Tile.BarCounter` = `#7a4a2a`) en
     ligne horizontale complète sur la rangée y=5 (x=1 à 14), séparant
     l'arrière-comptoir (haut, jamais accessible — **Charel** s'y tient en
     (8,4), `charelSpot`) de la salle (bas, accessible). Alambic en cuivre au
     centre de la salle (`Tile.CopperStill` = `#b8763f`), case (8,8). Table
     du fond, coin bas-gauche (`Tile.BackTable` = `#8a6a4a`), case (3,9) — la
     veste de Choupisson et la clé y sont posées (tap pour les récupérer).
     Deux tabourets devant le comptoir (`Tile.Chair`), cases (6,6) et (10,6).
     Sortie au centre du mur sud (8,10).
   - **Appartement miteux, entrée/cuisine** (`map_appartement_miteux`, carte
     `appartementMiteux`) — 14×9 cases = **448×288** (même grille que le
     Premier appartement de Normandie, `ROOM_SIZE[1]`). « Blanc avec parquet
     à l'intérieur » (demande utilisateur, murs `Tile.Wall` classiques pour
     l'instant) : entrée simple, sans salon. Coin cuisine minuscule et sale
     (`Tile.DirtyKitchen` = `#6a7a5a`, à peindre en évier plein/plaque
     poussiéreuse plutôt qu'en herbe), cases (2,2)–(3,2). Porte vers la
     chambre au centre du mur nord (7,0) (`Tile.DoorChambre`). Sortie au
     centre du mur sud (7,8), vers Luxembourg-Ville.
   - **Appartement miteux, chambre** (`map_appartement_miteux_chambre`, carte
     `appartementMiteuxChambre`) — 10×7 cases = **320×224** (volontairement
     plus petite que le reste de l'appartement, « minuscule » au sens du
     texte). Lit sans drap contre le mur gauche (`Tile.BareBed` = `#7a7368`,
     à peindre sans literie, matelas nu), cases (1,2)–(2,2). Bureau contre le
     mur droit (`Tile.StudyDesk` = `#5a4a38`), case (7,2) — la note « Stage
     terminé ! » y est posée. Sortie au centre du mur sud (5,6), vers
     l'entrée de l'appartement (pas directement Luxembourg-Ville, même
     principe que Devoir surveillé → Hall d'entrée).
   - **Charel** (PNJ, `npc_charel`) — un jeune barman luxembourgeois, pur
     décor (parle en luxembourgeois, aucune quête ni objet donné en
     dialogue — voir `GAME_DESIGN.md` section 6). Aucune description
     physique n'est encore fixée par l'utilisateur au-delà de « jeune
     barman » : ne pas lui inventer d'apparence détaillée sans confirmation.
     Même convention de rayon de collision que les autres PNJ humains
     (`Npc.radius` = 12, bas du personnage = centre du cadre + rayon).
   - **Dédé** (PNJ, `npc_dede`) — le serveur du Rotomagus (Normandie, pas
     Luxembourg-Ville), posé dans l'intérieur déjà peint du Rotomagus
     (`map_rotomagus`). Aucune description physique fixée par l'utilisateur :
     ne pas inventer sans confirmation, comme Charel.
   - **Petit-Choupisson** (PNJ, `npc_petit_choupisson`) — un petit hérisson
     (« ils se connaissent avec Poulpette », `brouillon-histoire.md`), posé
     à Belval. Stationnaire, « ! » au-dessus de la tête comme les autres PNJ
     de quête. Aucune palette ni taille fixée par l'utilisateur au-delà de
     « petit hérisson » : cohérent en gabarit avec les autres PNJ animaux
     (Marmotte 80×80, chouette 64×64) plutôt qu'humain (Geoffrey/Yoann/Dédé/
     Charel, ~64×80 à 64×96) — mais à confirmer par l'utilisateur avant de
     dessiner, pas une évidence tranchée d'office ici.
   - **Clé de l'appartement miteux** (`item_cle_appartement`) — icône du Sac,
     objet de quête unique (pas légendaire, section normale du Sac). Palette
     placeholder actuelle : `#c9c04a` (jaune-doré). Même convention que les
     autres icônes du Sac : natif 68×68, affiché 26 px CSS.
   - **Carte du monde** (`WorldMapPanel.ts`) — refonte du visuel demandée par
     l'utilisateur (« quelque chose du genre "carte du monde pixel" »),
     code déjà réécrit pour recevoir les assets sans retouche :
     - `world_map_bg` : fond plein écran (pas une carte de jeu, pas de
       grille à respecter), dessiné à une résolution de référence
       **1152×648** (16:9, paysage), étiré pour couvrir l'écran
       (`SpriteBank.drawFullscreen`). Style « carte du monde pixel »
       cohérente avec le reste (mer stylisée entre les îles, un semblant de
       route terrestre côté Luxembourg) — au pixel-artist de proposer une
       direction, rien de plus précisé par l'utilisateur pour l'instant.
     - `map_marker_island` et `map_marker_city` : marqueurs de destination,
       natif **68×68** (= `MARKER_R` × 2), affichés à leur taille native
       (pas de mise à l'échelle). Repli placeholder actuel : pastille ronde
       (île) ou carrée arrondie (ville). Un marqueur par mode de transport
       (`Destination.transport` dans le code), pas un par destination — les
       teintes actuelles (`Destination.color`, une par destination) restent
       utilisables comme base de variation si le pixel-artist préfère des
       marqueurs différenciés par destination plutôt que par seul mode de
       transport ; à trancher avec l'utilisateur.
     - Repère « ici » : Poulpette elle-même (`poulpette_idle`, déjà livré),
       réduite à l'échelle **0,58×** (`WorldMapPanel.POULPETTE_SCALE`),
       posée au-dessus du marqueur de la destination courante — remplace
       l'ancien anneau blanc + texte « ici ». Aucun nouvel asset à dessiner
       ici, le sprite existant est réutilisé tel quel.
     - Traits de route : deux styles déjà codés, un par mode de transport —
       pointillés blancs serrés `rgba(255,255,255,0.45)` pour Le Bato (depuis
       l'île des Guilis), pointillés ambrés plus fins `rgba(255,196,90,0.55)`
       pour le bus (depuis Normandie). Purement vectoriel (pas d'asset), à
       laisser tel quel sauf avis contraire de l'utilisateur.

   ⚠️ **Consultation de design faite en interne cette session** (l'outil
   d'invocation de l'agent `pixel-artist` n'était pas disponible dans cet
   environnement) : cette fiche a été rédigée directement par la session
   `senior-developer`, pas par une vraie consultation de l'agent
   `pixel-artist`. À faire relire par `pixel-artist` avant de dessiner quoi
   que ce soit, comme il est d'usage pour toute fiche de cette liste.

**Agents** : **pixel-artist** (dessin Aseprite, intégration des assets),
game-master (lisibilité), senior-developer (zoom entier), tech-lead (revue).

## Itération 4 — Beta 2 et suite

- [ ] Plus de cartes, boss, météo/heure du jour, succès…
- [ ] Monitoring léger (taille du bundle, Lighthouse PWA).
- [ ] Polissage performance (Android milieu de gamme, 60 fps).

### Normandie — troisième carte (en cours)

Fil narratif complet dans **[GAME_DESIGN.md](GAME_DESIGN.md)** (le but ultime
de Poulpette : retrouver ChatChoux et Choupisson).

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
- [ ] DLR lui-même : non implémenté (juste le hint/point de choix à la Gare
      centrale) — à écrire dans une prochaine session, voir
      `brouillon-histoire.md` pour la suite (DLR, Audun-le-Tiche, Port de
      Sóller) : contenu narratif pas encore repris par le narrative-designer.

