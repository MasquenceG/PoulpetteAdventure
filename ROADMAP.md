# 🗺️ Feuille de route — Poulpette Adventure

Plan par itérations. Chaque itération est jouable, déployée sur **staging** d'abord,
puis promue en production sur demande. Les agents Claude utiles sont notés par phase.

## ✅ Itération 0 — Pre-Alpha « ça bouge » (cette version)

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

## Itération 1 — Alpha 1 « le cœur du RPG »

**Objectif : les systèmes RPG de base, toujours en placeholders.**

- [ ] Statistiques de Poulpette (PV max, force, vitesse) + écran de stats.
- [ ] Inventaire réel : objets ramassables, utilisation (manger → soin), pile d'objets.
- [ ] Système de quêtes simple (journal, quête du tutoriel donnée par Guili).
- [ ] 2-3 types de monstres, réapparition, équilibrage du combat.
- [ ] XP et niveaux, première compétence.
- [ ] Migration de sauvegarde v1 → v2 (première vraie migration : stats/quêtes).

**Agents** : game-master (conception stats/quêtes/équilibrage), senior-developer,
tech-lead (revue des PR, en particulier la migration de sauvegarde).

## Itération 2 — Alpha 2 « le hub et le monde »

**Objectif : l'île des Guilis devient un vrai hub.**

- [ ] Intérieur de la maison de Poulpette + premières améliorations de la maison.
- [ ] Le bateau au ponton : écran de carte du monde, voyage vers une 2ᵉ carte.
- [ ] Système multi-cartes (chargement, position de sortie/entrée, sauvegarde par carte).
- [ ] 2ᵉ carte jouable avec ses monstres et un PNJ.
- [ ] Sons placeholder (bips) et vibrations tactiles légères.

**Agents** : game-master (design du hub et de la 2ᵉ carte), senior-developer,
tech-lead. *Proposition de nouvel agent : **narrative-designer** (histoire, dialogues,
noms des lieux) — utile à partir d'ici.*

## Itération 3 — Beta 1 « les vrais assets »

**Objectif : remplacer les placeholders par du pixel art style Stardew Valley.**

- [ ] Pipeline d'assets (voir notes ci-dessous) : sprites de Poulpette avec animations
      (marche, combat, manger…), tileset de l'île, PNJ, monstres.
- [ ] Système d'animation par spritesheet dans le moteur.
- [ ] UI habillée (cadres, boutons, cœurs pixel art).
- [ ] Écran titre + écran « installe-moi » PWA.

**Agents** : game-master (cohérence visuelle/lisibilité), senior-developer,
tech-lead. *Proposition de nouvel agent : **pixel-artist** (prompts de génération,
contrôle qualité des sprites, palettes, cohérence du style).*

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

Décision à prendre au début de l'itération 3, avec l'agent pixel-artist proposé.
