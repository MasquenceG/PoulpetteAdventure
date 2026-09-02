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

**Objectif : remplacer les placeholders par du pixel art style Stardew Valley.**

- [x] Générateur local opérationnel (RTX 5080, Docker, ComfyUI + LoRA pixel art),
      piloté par un script unique — voir **[pixel-generator.md](pixel-generator.md)**.
- [ ] Sprites de Poulpette avec animations (marche 4 directions, combat, manger…),
      tileset des deux îles, PNJ, monstres.
      ⏳ **Livraison en cours** : la branche `origin/assets/poulpette-marche`
      (`c1557fb`) apporte `poulpette_walk_down.png` et `poulpette_walk_up.png`
      (4 frames de 32×32, palette verrouillée de 16 couleurs) ; `walk_side`
      manque encore. Cette branche part d'un commit **antérieur** au système de
      sprites et aux renommages : n'en reprendre que `public/assets/`, jamais
      merger telle quelle. Détail dans CLAUDE.md.
- [x] Système d'animation par spritesheet dans le moteur : `SpriteBank`
      (`src/game/render/Sprites.ts`), bascule automatique placeholder → sprite
      pilotée par `public/assets/assets.json`, marche 4 directions, attaque,
      Propulsion, télégraphe des monstres, tuiles, décor, cœurs du HUD.
- [x] Liste de courses `assets-manifest.json` (10 lots, 41 fichiers) et
      validateur `npm run assets:check`.
- [ ] UI habillée (cadres, boutons, cœurs pixel art).
- [ ] Écran titre + écran « installe-moi » PWA.
- [ ] Passer `GAME_VERSION` à `0.4.0-beta1` quand l'itération démarre.

**Ordre conseillé** : suivre l'ordre des lots d'`assets-manifest.json` — Poulpette
d'abord (c'est elle qu'on regarde tout le temps), puis les monstres, puis les
tuiles, puis le décor et l'UI. Chaque lot livré est immédiatement visible dans le
jeu sans toucher au code : c'est `public/assets/assets.json` qui commande.

**Agents** : **pixel-artist** (prompts de génération, palettes, contrôle qualité des
sprites), game-master (cohérence visuelle/lisibilité), senior-developer, tech-lead.

## Itération 4 — Beta 2 et suite

- [ ] Plus de cartes, boss, météo/heure du jour, succès…
- [ ] Monitoring léger (taille du bundle, Lighthouse PWA).
- [ ] Polissage performance (Android milieu de gamme, 60 fps).

---

## 📌 Note pour la Beta : génération des assets (à trancher plus tard)

Exigences : style Stardew Valley, gratuit, fiable, avec animations
(marche, combat, manger…). Machine locale disponible : **RTX 5080**.

**Piste privilégiée — génération locale (gratuite) :**
- Stable Diffusion (SDXL ou Flux.1-dev) via **ComfyUI** ou **Automatic1111** sur la
  RTX 5080, avec des LoRA spécialisés pixel art (ex. « pixel-art-xl »).
- Post-traitement : réduction/quantification de palette + mise à la grille
  (ex. Aseprite — payant mais compilable gratuitement depuis les sources — ou
  libresprite/GIMP + scripts).
- Pour les animations : génération de frames clés puis retouche manuelle, ou outils
  dédiés type spritesheet par pose.

**Piste de secours — API en ligne** (si la génération locale n'est pas assez fiable) :
API d'images avec quota gratuit, à réévaluer au moment de la Beta.

**Piste complémentaire :** packs d'assets libres (itch.io, OpenGameArt, licences
CC0) comme base, retouchés pour coller au style.

Décision à prendre au début de l'itération 3, avec l'agent `pixel-artist`
(voir `.claude/agents/pixel-artist.md`, qui détaille déjà le pipeline envisagé).

👉 **Installation** : [assets-pipeline.md](assets-pipeline.md) — préparation d'une
RTX 5080 (Blackwell), ComfyUI, LoRA pixel art, et le post-traitement qui
transforme une image « style pixel » en véritable sprite 32×32.

👉 **Mode d'emploi** : [pixel-generator.md](pixel-generator.md) — les commandes,
l'écriture des prompts, les réglages de `repixel`, la palette partagée et la
livraison dans le dépôt.

**Répartition du travail** : le générateur tourne sur la machine de
l'utilisateur, donc une **session Claude Code locale** produit les sprites et
les pousse sur une branche `assets/*` ; la **session cloud** relit, intègre au
moteur et déploie sur staging. Le dépôt sert de contrat entre les deux — il
transporte `CLAUDE.md` et les agents, donc la session locale hérite des mêmes
règles sans qu'on ait à les lui réexpliquer.
