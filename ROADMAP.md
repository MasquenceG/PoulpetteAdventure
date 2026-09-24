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
Stardew Valley.** Mode d'emploi : **[assets-local-creation/README.md](assets-local-creation/README.md)**.

- [x] Génération locale opérationnelle (RTX 5080, Docker, ComfyUI,
      Qwen-Image-Edit-2511). Pistes abandonnées : sprites 32×32, feutrine.
- [x] Système de sprites dans le moteur : `SpriteBank`
      (`src/game/render/Sprites.ts`), bascule automatique placeholder → sprite
      pilotée par `public/assets/assets.json`.
- [x] Cartes peintes : une image de fond par île, générée à partir de la grille
      de collision (`MAP_BACKGROUNDS`, tuile `Tree`).
- [ ] Île des Guilis dans le style riche recherché (livrée, en attente d'avis).
- [ ] Île du Dodo et intérieur de la maison, niveau 1 (livrés, en attente d'avis).
- [x] Poulpette animée d'après la peluche (concept 1, rebonds ; taille à confirmer en jeu).
- [x] PNJ (Grosse Marmotte, Petite chouette) et monstres (Chat, Crabe) animés.
- [ ] Effet 2.5D : passer derrière un toit ou un feuillage (calque de premier plan, tri en Y).
- [ ] UI habillée (cadres, boutons, cœurs pixel art).
- [ ] Écran titre + écran « installe-moi » PWA.
- [ ] Passer `GAME_VERSION` à `0.4.0-beta1`.

**Agents** : **pixel-artist** (direction artistique, contrôle qualité),
game-master (lisibilité), senior-developer, tech-lead.

## Itération 4 — Beta 2 et suite

- [ ] Plus de cartes, boss, météo/heure du jour, succès…
- [ ] Monitoring léger (taille du bundle, Lighthouse PWA).
- [ ] Polissage performance (Android milieu de gamme, 60 fps).

### Normandie — troisième carte (en cours)

Fil narratif complet dans **[GAME_DESIGN.md](GAME_DESIGN.md)** (le but ultime
de Poulpette : retrouver ChatChoux et Choupisson).

- [x] Carte (60×44, mer au nord, bocage sur les autres bords), bâtiments posés
      en dur, deux nouveaux monstres extérieurs (Chat sauvage, Mouette).
- [ ] Trajet en bateau depuis l'île du Dodo (pas encore accessible en jeu).
- [ ] PNJ (Geoffrey, Yoann, Vaches) et dialogue de révélation de la Grosse
      Marmotte.
- [ ] Fonction de gameplay des bâtiments (Premier appartement, ESIGELEC dont
      « Devoir surveillé », Rotomagus, Boucherie de Yoann) — à préciser par
      l'utilisateur.
- [ ] Objets uniques légendaires (DST de math + 2 autres non encore nommés) et
      réécriture du coût de la première amélioration de la maison.

