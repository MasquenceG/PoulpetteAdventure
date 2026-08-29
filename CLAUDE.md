# PoulpetteAdventure — guide pour Claude Code

RPG temps réel mobile (Chrome Android, paysage) en pixel art façon Stardew Valley.
Héroïne : Poulpette, pieuvre blanche. Carte de départ et hub : l'île des Guilis.

## Commandes

- `npm run dev` — serveur de dev (ajouter `-- --host` pour tester sur téléphone).
- `npm run build` — typecheck TypeScript **puis** build Vite. Doit passer avant tout commit.
- `npm run icons` — régénère les icônes PWA placeholder (`public/icons/`).

## Règles du projet

1. **Placeholders uniquement** en pre-Alpha/Alpha : formes géométriques, pas d'assets.
   Les vrais assets arrivent en Beta (voir ROADMAP.md).
2. **Sauvegarde** : tout changement du format `SaveData`
   (`src/game/save/SaveManager.ts`) incrémente `SAVE_VERSION` et ajoute une migration
   dans `MIGRATIONS`. Ne jamais casser une sauvegarde existante.
3. **100 % hors ligne** : aucun appel réseau au runtime du jeu.
4. **Performance mobile** : pas d'allocations dans la boucle de rendu, culling des
   tuiles, cible 60 fps sur Android milieu de gamme.
5. **Déploiement** : branche `staging` → environnement staging de la SWA
   `swa-poulpetteadventure` ; branche `main` → production, uniquement sur demande
   explicite de l'utilisateur. Toujours staging d'abord.
6. Textes du jeu et docs en français ; identifiants de code en anglais.

## Agents disponibles (.claude/agents/)

- `game-master` — jouabilité, équilibrage, design de quêtes/PNJ.
- `cloud-architect` — Azure SWA, pipeline, PWA/cache.
- `senior-developer` — implémentation.
- `tech-lead` — revue de code et de PR (à solliciter avant merge).
- `narrative-designer` — histoire, dialogues, noms des lieux et objets.
- `pixel-artist` — style visuel, palettes, sprites et animations (à partir de la Beta).

## Architecture

- `src/game/Game.ts` — boucle 60 Hz (timestep fixe), caméra, orchestration, HUD.
- `src/game/world/GuilisIsland.ts` — carte en tuiles + collisions cercle/AABB,
  points d'algues, spawn maison.
- `src/game/stats.ts` — table de niveaux (PV/force/vitesse), courbe d'XP, cap.
- `src/game/items.ts` — définitions d'objets et piles d'inventaire.
- `src/game/entities/` — Player (stats par niveau, Propulsion), Npc,
  Monster (3 types dont chargeur à télégraphe, loot).
- `src/game/input/TouchControls.ts` — joystick dynamique, boutons attaque/inventaire, taps.
- `src/game/ui/` — DialogueBox (pause le jeu), InventoryPanel (3 onglets
  Sac/Poulpette/Quêtes, pause le jeu).
- `src/game/save/SaveManager.ts` — localStorage versionné + migrations.
