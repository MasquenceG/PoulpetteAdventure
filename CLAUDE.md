# PoulpetteAdventure — guide pour Claude Code

RPG temps réel mobile (Chrome Android, paysage) en pixel art façon Stardew Valley.
Héroïne : Poulpette, pieuvre blanche. Carte de départ et hub : l'île des Guilis.

## Où en est le projet (2 septembre 2026)

**L'Alpha est terminée et déployée en production.** Itérations 0 (pre-Alpha),
1 (Alpha 1) et 2 (Alpha 2) livrées, testées sur téléphone par l'utilisateur et
promues sur `main`. Le jeu est jouable de bout en bout : deux îles, une maison
améliorable, quêtes, combat, sauvegarde migrée, PWA installable.

| Repère | Valeur |
| --- | --- |
| `GAME_VERSION` (`src/game/constants.ts`) | `0.3.0-alpha2` |
| `SAVE_VERSION` (`src/game/save/SaveManager.ts`) | `6` |
| Dernier commit en production | `af3f8be` |
| Prochaine itération | **Beta 1 — les vrais assets** (voir ROADMAP.md) |

Le moteur est **prêt à recevoir les sprites** : tout est déjà branché, il ne
manque que les PNG (voir « Livraison des assets » plus bas).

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

## Déroulé d'une session

0. **Créer une branche dédiée** en tout début de session, à partir de `staging`
   (jamais de commit direct sur `main` ou `staging` — les deux sont protégées
   côté GitHub, seule une PR peut y intégrer du travail).
1. **Travailler sur la branche de session** (`claude/...`).
2. **Valider avant de proposer quoi que ce soit** :
   - `npm run build` (typecheck + build) ;
   - `npm run assets:check` si des assets sont concernés ;
   - un **test de fumée sous Chromium** (recette ci-dessous) avec de vraies
     assertions, pas seulement « la page s'affiche » ;
   - une **revue par l'agent `tech-lead`** avant toute PR. Corriger ce qu'il
     classe 🔴/🔶 avant de déployer.
3. **Ne jamais laisser du travail non poussé ou non documenté** : committer et
   pousser la branche de session au fil de l'eau. Si l'utilisateur demande
   d'ouvrir une PR (« ouvre une PR », « propose ça », etc.), le faire
   directement (`git push`, mise à jour de la doc si besoin, PR vers `staging`
   — jamais de merge direct).
   ⚠️ Le skill `end-session` ne s'invoque **que** si l'utilisateur tape
   littéralement `/end-session` (ou dit explicitement « termine/clos la
   session ») — jamais pour une simple demande de PR, et jamais de sa propre
   initiative. C'est un skill que l'utilisateur seul déclenche.
4. **Attendre le retour de l'utilisateur** (il teste sur son téléphone après
   merge sur `staging`), puis promouvoir en production **seulement s'il le
   demande explicitement** (PR de `staging` vers `main`).

### Test de fumée sous Chromium

Aucun harnais de test n'est committé (le projet n'a aucune dépendance de
runtime). La recette utilisée jusqu'ici, à recréer dans le scratchpad :

```bash
npm run build
npm run preview -- --port 4173 &        # servir le build (garder le PID)
npm i --no-save playwright-core         # pilote le Chromium préinstallé
# puis un script node qui fait :
#   chromium.launch({ executablePath: "/opt/pw-browsers/chromium" })
#   page.setViewportSize({ width: 800, height: 400 })   // paysage mobile
#   page.on("console") / page.on("pageerror") → échouer sur toute erreur
#   page.evaluate(...) pour injecter une sauvegarde de test dans localStorage
#   page.screenshot(...) pour les captures envoyées à l'utilisateur
```

Points qui ont réellement attrapé des bugs : injecter une sauvegarde de la
**version précédente** et vérifier après migration que la progression est
intacte ; taper aux coordonnées d'un bouton et vérifier l'**effet**, pas juste
l'absence d'erreur ; surveiller la console (Chrome refuse `navigator.vibrate`
avant tout geste utilisateur).

⚠️ `pkill -f "vite preview"` tue aussi la commande Bash qui l'exécute
(code de sortie 144) : viser un PID explicite.

## Ce qui reste à faire

### Beta 1 — les vrais assets (prochaine itération)

Le système est déjà en place, il ne manque que les fichiers :

- `assets-manifest.json` — la **liste de courses** : 10 lots ordonnés, 36
  fichiers, 57 frames, prompts déjà écrits.
- `npm run assets:check` — le validateur : chaque échec affiche le réglage
  `repixel` qui corrige le problème.
- `src/game/render/Sprites.ts` — le banc de sprites. Il ne charge **que** les
  fichiers déclarés dans `public/assets/assets.json` : livraison partielle =
  aucun 404, les entités non livrées gardent leur placeholder.

Reste ensuite : UI habillée (cadres, boutons, cœurs pixel art), écran titre et
écran « installe-moi » PWA. Penser à passer `GAME_VERSION` en `0.4.0-beta1`.

### Livraison des assets : session cloud ↔ session locale

Le générateur de pixel art tourne **sur la machine de l'utilisateur** (RTX 5080).
Une session Claude Code lancée depuis le web **n'y a pas accès** : la connexion
MCP au générateur est bloquée par la politique réseau de l'environnement cloud
(`AUTH_HEADER_REJECTED` sur le tunnel Cloudflare), et la messagerie entre
sessions n'a jamais vu la session locale. **Ne pas retenter, c'est structurel.**

Le contrat est donc **le dépôt git** :

| Session | Rôle |
| --- | --- |
| locale (machine de l'utilisateur) | génère les sprites, remplit `public/assets/assets.json`, pousse sur une branche `assets/*` |
| cloud (ici) | écrit la liste de courses et le moteur, relit la livraison, merge, déploie |

**Direction artistique retenue (23 septembre 2026, branche `assets/poulpette-marche`)** :
pixel art cozy en vue 3/4 (« 2.5D ») façon Stardew. Deux pistes précédentes
ont été abandonnées par l'utilisateur : le pixel art en sprites 32×32 (vue de
profil impossible à générer), puis la feutrine / peluche (jugée « atroce »).
Les personnages restent **placeholders de l'Alpha** en attendant ; le travail
porte sur les cartes.

**Cartes peintes** : une île n'est plus dessinée tuile par tuile mais par une
image de fond unique (`map_guilis.png`, 640×384, affichée ×2 : un pixel de
carte = 2 unités monde). **La grille de tuiles reste la vérité des
collisions** — la carte est générée *à partir d'elle* :
1. `assets-local-creation/dump_map.ts` exporte la grille réelle de l'île ;
2. `gen_map.py plan` la rend en maquette colorée 2.5D (toit et houppiers qui
   débordent au-dessus de leur case) ;
3. `gen_map.py gen` la fait redessiner par Qwen-Image-Edit-2511 (maquette en
   image1, référence de style en image2, LoRA Lightning 4 steps : ~25 s/carte) ;
4. `gen_map.py controle` superpose la grille et mesure l'accord case par case
   (carte livrée : 94 %) ;
5. `gen_map.py pixel` réduit ×2 et limite la palette (octree + k-means, 96
   couleurs — pas median cut, qui rend le toit rouge brun).
Tout décor peint qui bloque le passage doit exister dans la grille : d'où la
tuile `Tree` (tronc solide) ajoutée à l'île des Guilis, dessinée sur la
maquette, et le prompt qui interdit tout arbre ou rocher en plus. Rendu :
`MAP_BACKGROUNDS` dans `Game.ts` + `SpriteBank.drawBackground` ; sans carte
livrée, le rendu par tuiles de l'Alpha reprend tout seul.

Reste à faire : `assets-manifest.json` et `assets:check` décrivent encore les
lots pixel art et ignorent les cartes peintes ; l'effet 2.5D complet (Poulpette
qui passe *derrière* un toit ou un feuillage) demande un calque de premier
plan découpé depuis la maquette, avec tri en Y.

### Contenu retiré (session du 2 septembre 2026)

- **Amélioration de la maison désactivée** : trop facile à obtenir avec
  seulement deux îles. Le code reste en place (`HousePanel`, `upgradeHouse()`
  dans `Game.ts`, `HOUSE_UPGRADES` dans `stats.ts`) mais l'établi n'ouvre plus
  le panneau — il affiche juste un message. `houseLevel` reste bloqué à 1.
  À réactiver quand il y aura assez de cartes pour justifier une vraie
  progression (retirer le message dans `handleTap`, redonner `this.housePanel.show()`).
- **Pincefort, Gloutonet, Perle et Algue croquante retirés** (pas juste
  désactivés — code, sprites du manifest et références supprimés). Ces noms
  sont libres pour de nouveaux ennemis/objets qui arriveront avec de
  nouvelles cartes. La quête « Cap sur l'île du Dodo » ne demande plus de
  chasser de Gloutonets, seulement de récolter la cassonade.
  `VoyageQuest.gloutonets` reste dans le format de sauvegarde (toujours à 0,
  ignoré par le jeu) pour ne pas casser les sauvegardes existantes — pas
  besoin de bump de `SAVE_VERSION`.

### Reporté volontairement de l'Alpha 2

- **Marmite et recettes** (cuisiner ses beignets) — proposé par le game-master.
- **Commande du jour** d'un PNJ (échange répétable avec cooldown réel).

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
  cartes et des portails, quêtes, HUD. Porte aussi `firstTime(clé)` (messages à
  usage unique, mémorisés dans la sauvegarde), `requestSave()` (aucune écriture
  localStorage dans la boucle), le fondu de transition entre cartes et le fondu
  de sieste (tap sur le lit : `this.sleep`, même modèle que le fondu de
  transition — jamais les deux en même temps).
- `src/game/world/GameMap.ts` — classe de base des cartes (tuiles, collisions
  cercle/AABB, génération d'île).
- `src/game/world/` — `GuilisIsland` (hub : maison, ponton, huîtres),
  `DodoIsland` (haut-fonds, récifs, jardin de cassonade), `HomeInterior`
  (lit, établi — amélioration désactivée pour l'instant, voir « Contenu retiré »).
  Les ressources ramassables (huîtres, cassonade) sont à usage unique : une
  fois prises, elles ne repoussent jamais (`Game.updateNodes()`). Les
  monstres de l'île des Guilis (tutoriel) ne réapparaissent pas non plus une
  fois tués (`Game.addSpawns()`/`onMonsterKilled()`, `spawn.timer = Infinity`)
  — contrairement à l'île du Dodo, qui garde son respawn habituel.
- `src/game/stats.ts` — table de niveaux (PV/force/vitesse), courbe d'XP, cap.
- `src/game/items.ts` — définitions d'objets et piles d'inventaire.
- `src/game/entities/` — Player (stats par niveau, Propulsion, vitesse selon le
  terrain), Npc (couleur de placeholder par PNJ), Monster (2 types : Chat et
  Piquotin, chargeur télégraphié), Bubble (pool de projectiles pré-alloué,
  inutilisé depuis le retrait du Gloutonet — prêt pour un futur ennemi à distance).
- `src/game/render/Sprites.ts` — banc de sprites : charge les planches déclarées
  dans `public/assets/assets.json` et les dessine, avec **repli automatique sur
  les placeholders**. Aucun fichier déclaré = aucune requête, rendu Alpha inchangé.
- `src/game/audio.ts` — bips WebAudio placeholder et vibrations throttlées.
- `src/game/input/TouchControls.ts` — joystick dynamique, boutons attaque/inventaire,
  taps. `inputMode` neutralise les boutons du HUD quand un panneau couvre le jeu,
  sinon leurs zones invisibles avalent les taps destinés au panneau.
- `src/game/ui/` — DialogueBox, InventoryPanel (3 onglets Sac/Poulpette/Quêtes
  + réglages son/vibration), WorldMapPanel (carte du monde), HousePanel
  (améliorations de la maison — code conservé mais son déclencheur est
  désactivé, voir « Contenu retiré »). Tous mettent le jeu en pause.
- `src/game/save/SaveManager.ts` — localStorage versionné + migrations.

## Personnages et lieux (noms figés)

Tout nom de personnage, lieu, monstre ou objet utilisé dans le jeu doit être
ajouté à cette liste : c'est la seule source canonique des noms figés.

- **Poulpette** — l'héroïne, petite pieuvre blanche.
- **Île des Guilis** — carte de départ et hub. Habitants : les Guilis.
- **Grosse Marmotte** — PNJ de l'île des Guilis, placeholder marron (id `marmotte`).
  Voix de boulangère enjouée.
- **Île du Dodo** — deuxième île, difficulté ★☆☆.
- **Petite chouette qui chante** — PNJ de l'île du Dodo, placeholder rose
  (id `chouette`). Elle chante pour endormir l'île, ce qui lui donne son nom
  (« hou-hou »).
- **Le Bato** — le bateau, au ponton (anciennement « La Coquillette »).
  **La Mer des Bulles** — la carte du monde.
- Monstres (id de code entre parenthèses) : **Chat** (`chat`, anciennement
  « Chatouilleux » — de simples chats, Poulpette n'aime pas les chats),
  **Piquotin** (`piquotin`, chargeur télégraphié).
  Pincefort et Gloutonet ont été retirés (voir « Contenu retiré » plus bas) ;
  ces noms sont libres pour de futurs monstres.
- Objets (id de code entre parenthèses, nom d'affichage complet) :
  - Coquillage (`coquillage`)
  - Beignet de Guili (`beignet`)
  - **Cassonade** (`cassonade`, anciennement « Sucrebulle »)
  - Perle et Algue croquante ont été retirées (voir « Contenu retiré » plus bas) ;
    ces noms sont libres pour de futurs objets.
