# PoulpetteAdventure — guide pour Claude Code

RPG temps réel mobile (Chrome Android, paysage) en pixel art façon Stardew Valley.
Héroïne : Poulpette, pieuvre blanche. Carte de départ et hub : l'île des Guilis.

## Commandes

- `npm run dev` — serveur de dev (ajouter `-- --host` pour tester sur téléphone).
- `npm run build` — typecheck TypeScript **puis** build Vite. Doit passer avant tout commit.
- `npm run icons` — régénère les icônes PWA placeholder (`public/icons/`).
- `npm run assets:check` — valide les sprites livrés dans `public/assets/` contre
  la liste de courses `assets-manifest.json` (dimensions, frames, transparence,
  couleurs, provenance). `-- --batch <id>` pour un seul lot.

## Règles du projet

1. **Placeholders uniquement** en pre-Alpha/Alpha : formes géométriques, pas d'assets.
   Les vrais assets arrivent en Beta (voir ROADMAP.md). Ils vivent dans
   `public/assets/`, avec leur provenance (graine, prompt) dans
   `public/assets/assets.json` — sans quoi ils ne sont pas reproductibles.
   Le moteur bascule **tout seul** : un sprite déclaré dans `assets.json`
   remplace son placeholder, sans aucune modification de code. Tout rendu
   d'entité doit donc garder ses deux chemins (sprite et placeholder).
2. **Sauvegarde** : tout changement du format `SaveData`
   (`src/game/save/SaveManager.ts`) incrémente `SAVE_VERSION` et ajoute une migration
   dans `MIGRATIONS`. Ne jamais casser une sauvegarde existante.
3. **100 % hors ligne** : aucun appel réseau au runtime du jeu. Les sons sont
   synthétisés (WebAudio), jamais chargés depuis un fichier.
4. **Performance mobile** : pas d'allocations dans la boucle de rendu, culling des
   tuiles, cible 60 fps sur Android milieu de gamme.
5. **Déploiement** : branche `staging` → environnement staging de la SWA
   `swa-poulpetteadventure` ; branche `main` → production, uniquement sur demande
   explicite de l'utilisateur. Toujours staging d'abord.
6. Textes du jeu et docs en français ; identifiants de code en anglais.

## Convention de session

- Chaque session Claude Code **crée sa propre branche** en tout début de travail
  (à partir de `staging`), jamais de commit direct sur `main` ou `staging`.
- En fin de session, utiliser le skill **`end-session`** (`/end-session`) : il met
  à jour la documentation, ouvre une PR vers `staging` et archive proprement la
  session. Ne jamais laisser une session se terminer avec du travail non poussé
  ou non documenté.

## Agents disponibles (.claude/agents/)

- `game-master` — jouabilité, équilibrage, design de quêtes/PNJ.
- `cloud-architect` — Azure SWA, pipeline, PWA/cache.
- `senior-developer` — implémentation.
- `tech-lead` — revue de code et de PR (à solliciter avant merge).
- `narrative-designer` — histoire, dialogues, noms des lieux et objets.
- `pixel-artist` — style visuel, palettes, sprites et animations (à partir de la Beta).
  Le générateur tourne **en local** sur la machine de l'utilisateur : seule une
  session locale peut l'exécuter (voir `pixel-generator.md`).

## Architecture

- `src/game/Game.ts` — boucle 60 Hz (timestep fixe), caméra, orchestration des
  cartes et des portails, quêtes, HUD.
- `src/game/world/GameMap.ts` — classe de base des cartes (tuiles, collisions
  cercle/AABB, génération d'île).
- `src/game/world/` — `GuilisIsland` (hub : maison, ponton, algues, huîtres),
  `DodoIsland` (haut-fonds, récifs, jardin de sucrebulle), `HomeInterior`
  (lit, établi, pièce qui s'agrandit avec le niveau de maison).
- `src/game/stats.ts` — table de niveaux (PV/force/vitesse), courbe d'XP, cap.
- `src/game/items.ts` — définitions d'objets et piles d'inventaire.
- `src/game/entities/` — Player (stats par niveau, Propulsion, vitesse selon le
  terrain), Npc, Monster (4 types : chargeur télégraphié, tireur à distance),
  Bubble (pool de projectiles pré-alloué).
- `src/game/render/Sprites.ts` — banc de sprites : charge les planches déclarées
  dans `public/assets/assets.json` et les dessine, avec **repli automatique sur
  les placeholders**. Aucun fichier déclaré = aucune requête, rendu Alpha inchangé.
- `src/game/audio.ts` — bips WebAudio placeholder et vibrations throttlées.
- `src/game/input/TouchControls.ts` — joystick dynamique, boutons attaque/inventaire,
  taps. `inputMode` neutralise les boutons du HUD quand un panneau couvre le jeu,
  sinon leurs zones invisibles avalent les taps destinés au panneau.
- `src/game/ui/` — DialogueBox, InventoryPanel (3 onglets Sac/Poulpette/Quêtes
  + réglages son/vibration), WorldMapPanel (carte du monde), HousePanel
  (améliorations de la maison). Tous mettent le jeu en pause.
- `src/game/save/SaveManager.ts` — localStorage versionné + migrations.
