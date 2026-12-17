# PoulpetteAdventure — guide pour Claude Code

RPG temps réel mobile (Chrome Android, paysage) en pixel art façon Stardew Valley.
Héroïne : Poulpette, pieuvre blanche. Carte de départ et hub : l'île des Guilis.

📖 **[`GAME_DESIGN.md`](GAME_DESIGN.md)** est la référence canonique du game
design (histoire, personnages, objets, cartes, liaisons entre cartes, quêtes,
noms figés). Ce document-ci (CLAUDE.md) décrit comment on travaille ;
GAME_DESIGN.md décrit ce qu'on raconte et à qui. **Tout agent doit le lire**
avant de nommer un personnage/lieu/monstre/objet, d'écrire une quête ou un
dialogue, ou de modifier une carte — et l'enrichir dès qu'un nom se fige.

## Où en est le projet (17 octobre 2026)

**La version 1.0 est sortie** (17/10/2026) : tout le contenu du jeu est livré —
l'histoire complète (toutes les cartes, jusqu'à l'écran « Fin » de la
Moselle), les assets dessinés avec Aseprite, la musique synthétisée, les
commerces facultatifs, l'avant-plan 2.5D et l'écran titre. L'utilisateur a
**validé** tous les textes, tous les visuels et l'écran titre, et le jeu a été
testé sur le téléphone cible. `main` a été avancé sur `staging` par `git-ops`
(production = 1.0 ; la production n'avait que de nouveaux joueurs, aucune
sauvegarde ancienne à ménager au-delà des migrations). Depuis, le projet
suit **git flow sans PR** (voir « Versionnage et git flow »).

| Repère | Valeur |
| --- | --- |
| `GAME_VERSION` (`src/game/constants.ts`) | `1.0.0` (ne change que dans une release) |
| `SAVE_VERSION` (`src/game/save/SaveManager.ts`) | `14` |
| Production (`main`) | tag `v1.0.0` (commit `a52c9f4`) |
| Développement (`staging` = develop) | testé par l'utilisateur sur l'environnement staging |
| Prochaine étape | Beta 2 et suite, au gré de l'utilisateur (voir ROADMAP.md, itération 4) |

## Commandes

- `npm run dev` — serveur de dev (ajouter `-- --host` pour tester sur téléphone).
- `npm run build` — typecheck TypeScript **puis** build Vite. Doit passer avant tout commit.
- Icônes PWA (`public/icons/`) : icône « La vague » (192, 512 et maskable
  512), choisie par l'utilisateur, dessinée avec Aseprite
  (`assets-src/icones/pwa/`, `build.ps1 -Livrer`). Android uniquement : pas
  d'icône Apple ni desktop.
- `.\ase.ps1 <build|lua|read|version|ui>` — Aseprite dans Docker
  (`tools/aseprite/`), pour dessiner les assets ; `.\assets-src\build.ps1
  [-Filtre x] [-Livrer]` construit toutes les sources et livre les PNG.
  Voir l'agent `pixel-artist` et `assets-src/README.md`.
- **Page `/debug`** (`npm run dev` puis `/debug`, ou en jeu : 5 taps sur le
  numéro de version en bas à gauche) : éditer la sauvegarde, scénarios de
  test, triches (invincible, noclip, hitbox…), supprimer la sauvegarde.
  Voir « Architecture ».
- **Écran titre** : sauté sous navigateur automatisé ; l'afficher avec `?titre`
  dans l'URL (ou via le réglage « Écran titre » de `/debug`).
- `npm run verif:textes` (= `node scripts/verif_textes.mjs`) — contrôle statique des textes du jeu (aucune
  phrase hors de `src/game/text/`, aucune nouvelle réplique de plus de 120
  caractères) ; sans build ni navigateur, à lancer avant tout merge touchant
  des textes. Une seule ligne dans Docker :
  `docker run --rm -v "${PWD}:/app" -w /app node:20-slim node scripts/verif_textes.mjs`
- `npm run assets:check` — valide les sprites contre `assets-manifest.json`,
  l'ancienne liste de courses pixel art 32×32. **Obsolète** : elle décrit des
  sprites abandonnés et ignore les cartes peintes.

Aucun runtime n'est installé sur la machine : toutes ces commandes se lancent
dans un conteneur (`docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npm run build"`).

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
5. **Déploiement** : GitHub Pages (https://masquenceg.github.io/PoulpetteAdventure/,
   dépôt public). Branche `staging` (develop) → build de vérification seulement ;
   branche `main` → production, **uniquement par une release ou un hotfix sur
   demande explicite de l'utilisateur** (skill `release`). Toujours staging
   d'abord. Site servi sous `/PoulpetteAdventure/` (`BASE_PATH`) : jamais de
   chemin absolu `/…` vers `public/`, utiliser des chemins relatifs ou
   `import.meta.env.BASE_URL`.
6. Textes du jeu et docs en français ; identifiants de code en anglais. Les
   textes affichés vivent dans `src/game/text/` (voir « Architecture »), jamais
   en dur dans le code.

## Versionnage et git flow (sans PR)

**Versionnage — SemVer `MAJOR.MINOR.PATCH`.**
- `GAME_VERSION` (`src/game/constants.ts`) est la source de vérité ; le champ
  `"version"` de `package.json` lui est aligné. **Elles ne changent que dans une
  branche `release/*` ou `hotfix/*`**, jamais dans une feature.
- **MAJOR** : refonte majeure ou rupture assumée du jeu (jamais de perte de
  sauvegarde : toute évolution de `SaveData` garde sa migration) ;
  **MINOR** : nouveau contenu ou fonctionnalité (carte, quête, système, écran) ;
  **PATCH** : correctifs, retouches d'assets ou de textes sans nouveauté.
- `SAVE_VERSION` est un entier **indépendant**, incrémenté par les features qui
  changent `SaveData` (règle 2) ; la release le cite dans le CHANGELOG.
- Chaque version en production porte un **tag annoté `vX.Y.Z` sur `main`**
  (actuel : `v1.0.0`). `CHANGELOG.md` : les features écrivent sous
  `## [Non publié]` ; la release renomme cette section en `## [X.Y.Z] - date`.

**Git flow — pas de PR, tout passe par l'agent `git-ops`.** Voir
`.claude/agents/git-ops.md` pour le détail des opérations.

| Branche | Rôle |
| --- | --- |
| `main` | Production, taguée `vX.Y.Z`, uniquement via `release/*` ou `hotfix/*` |
| `staging` | **develop** : intégration, environnement staging, testée par l'utilisateur |
| `feature/<nom>` | **Une par session**, depuis `staging`, fusionnée dans `staging` en `--no-ff` |
| `release/X.Y.Z` | Depuis `staging`, sur ordre de l'utilisateur : passage de version, correctifs seulement ; fusionnée dans `main` (+ tag) puis dans `staging` |
| `hotfix/X.Y.Z` | Depuis `main` (dernier tag) pour un correctif urgent ; fusionnée dans `main` (+ tag) puis dans `staging` |

L'ancien préfixe `claude/…` est abandonné. Les merges de flux sont en
`--no-ff` (jamais de squash) : une branche déjà intégrée se reconnaît avec
`git branch --merged`. Jamais de commit direct sur `main`/`staging` hors des
merges du flux, jamais de `push --force`.

**Skills du projet** (`.claude/skills/`) : `/nouvelle-session` (ouvrir),
`/fin-session` (merge dans `staging`), `/release` (release ou hotfix, sur ordre
explicite de l'utilisateur seulement).

## Déroulé d'une session

**`git-ops` est le seul à modifier git** (Haiku 5.5, voir
`.claude/agents/git-ops.md`) : il crée branches et worktrees, committe, pousse,
merge, tague, fait le ménage. La session et ses agents (`senior-developer`,
`pixel-artist`, `tech-lead`…) **ne lancent aucune commande git qui modifie
l'état** ; la lecture seule (`status`, `diff`, `log`) est permise. L'utilisateur
lui a donné toutes les autorisations des opérations du flux ; si le système de
permissions de la machine refuse tout de même une commande, personne ne le
contourne : on rapporte la commande exacte à l'utilisateur.

**Un worktree par SESSION** (pas par feature) : dossier frère du dépôt
`..\PoulpetteAdventure-<nom-de-session>`, branche `feature/<nom-de-session>`,
pour toute la durée de la session ; les features s'empilent sur cette branche.
**Tout le travail a lieu dans ce worktree, jamais dans le dossier principal**
(qui reste sur `staging`, propre, sans travail dedans : des agents y ont déjà
écrit par erreur des copies partielles).

0. **Début de session** : skill `/nouvelle-session` (= `git-ops` ouvre le
   worktree et la branche depuis `origin/staging`).
1. **Travailler dans le worktree de la session**, et demander à `git-ops` de
   committer/pousser au fil de l'eau.
2. **Valider avant de proposer quoi que ce soit** :
   - `npm run build` (typecheck + build) ;
   - si des assets sont concernés, l'asset vu en jeu en émulation téléphone
     (915×412, densité 2,625) et l'avis de l'utilisateur (agent `pixel-artist`) ;
   - un **test de fumée sous Chromium** (recette ci-dessous) avec de vraies
     assertions, pas seulement « la page s'affiche ».
   Le **`tech-lead` n'est plus un passage obligatoire** : il n'est invoqué que
   **quand l'utilisateur le demande** (revue d'une branche ; il rend alors le SHA
   relu et on corrige ses 🔴/🔶).
3. **Ne jamais laisser du travail non poussé ou non documenté** : doc à jour
   (`CHANGELOG.md` sous `[Non publié]`…) dans le même changement que le code,
   branche de session poussée par `git-ops` au fil de l'eau.
4. **Merge dans `staging`** : skill `/fin-session`. Dès que build et tests de
   fumée sont verts (et, pour un travail purement graphique, que l'utilisateur
   a donné son avis visuel), la session demande à `git-ops` de merger
   `feature/<nom>` dans `staging` : il rattrape `staging` sur la feature, fait
   `git merge --no-ff`, pousse `staging` et rend le SHA. En cas de conflit de
   code il s'arrête et renvoie à la session. La branche reste ouverte tant que
   la session dure ; en fin de session `git-ops` supprime worktree et branches
   déjà dans `staging`.
5. **Attendre le retour de l'utilisateur** (il teste sur son téléphone sur
   l'environnement staging). La production ne bouge que par une **release**
   (skill `/release`), **seulement s'il la demande explicitement**.

### Test de fumée sous Chromium

Aucun harnais de test n'est committé (le projet n'a aucune dépendance de
runtime). La recette utilisée jusqu'ici, à recréer dans le scratchpad :

```bash
npm run build
npm run preview -- --port 4173 --host 127.0.0.1 &   # servir le build (garder le PID)
npm i --no-save playwright-core                      # pilote le Chromium préinstallé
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

**Erreurs déjà commises par des agents, à ne pas refaire :**

- ⚠️ **`vite preview` répond 403 à un client Docker** (Vite 4/5/6, requêtes
  dont le header `Host` n'est pas `localhost`/`127.0.0.1`, ex. Playwright
  lancé depuis un autre conteneur) : `npm run preview` et le conteneur de
  test **doivent tourner dans le même conteneur Docker**, jamais deux
  conteneurs séparés qui se parlent en réseau. Lancer les deux dans une seule
  invocation `docker run` (build, `vite preview --host 127.0.0.1`, puis le
  script Playwright, dans le même `sh -c "..."`, `preview` en fond avec `&`
  et un `sleep` avant le test) — voir la recette complète dans l'en-tête de
  `scripts/smoke_carte.mjs`. Ne pas contourner en servant `dist/` via nginx :
  ça marche mais ce n'est pas nécessaire et ça ajoute une étape.
- ⚠️ `pkill -f "vite preview"` tue aussi la commande Bash qui l'exécute
  (code de sortie 144) : viser un PID explicite, ou laisser le conteneur
  Docker se terminer avec `--rm` plutôt que tuer le process à la main.
- ⚠️ Toujours `--host 127.0.0.1` sur `npm run preview`, jamais l'option par
  défaut : sans elle, Vite n'écoute que sur `localhost` côté conteneur et un
  client dans le même conteneur qui vise `127.0.0.1` peut échouer selon la
  résolution IPv4/IPv6.
- Si un agent invente une nouvelle façon de contourner un blocage réseau/port
  au lieu d'utiliser cette recette, c'est le signe qu'il n'a pas lu cette
  section : la lire est la première étape de tout test de fumée.

## État : 1.0.0 en production

La 1.0.0 est sortie (tag `v1.0.0` sur `main`, 17/10/2026) : plus rien de
prévu côté contenu, la suite (Beta 2 et suite, voir ROADMAP.md) se décide avec
l'utilisateur et passera par des features puis des releases `1.x`. L'écran
« installe-moi » PWA est **abandonné** (17/10/2026).

### Écran titre (codé et testé, assets à dessiner)

`src/game/ui/TitleScreen.ts` : écran plein écran, jeu en pause, `inputMode`
`"panel"`. Boutons Jouer / Continuer / Nouvelle partie ; « Nouvelle partie »
demande une confirmation en deux taps qui s'annule seule après 4 s.
`Game.titleWanted()` décide de l'afficher, dans cet ordre : drapeau
`sessionStorage` de rechargement voulu, `?titre`, réglage `/debug`
« Écran titre » (auto / toujours / jamais), `navigator.webdriver` = sauté (pour
ne pas casser les tests de fumée). Le premier geste crée l'`AudioContext` et
lance le thème `titre` (`TITRE_SCENE`, mélodie des Guilis à 60 bpm).
Sauvegarde inchangée (`SAVE_VERSION` 14). Test : `scripts/smoke_ecran_titre.mjs`.
Assets dessinés avec Aseprite (branche `claude/ecran-titre-assets`, avis de
l'utilisateur attendu ; brief et sources : `assets-src/ui/titre/`, script
`titre.lua`) : `ui_titre_fond` 896×416, `ui_titre_logo` 320×112,
`ui_titre_etoile` 28×7 (4 images de 7×7) ; `ui_button_danger` 24×40 × 2 livré
mais pas encore branché (à déclarer dans `Sprites.ts` et à utiliser dans
`TitleScreen.drawButton`). Sans eux, repli sur le rendu par le code. Bouton d'installation
PWA abandonné.

### Beta 1 — les assets (livrés)

**Tout ce qui suit est validé par l'utilisateur le 17/10/2026** (visuels
corrigés le matin même). Les faits techniques sont conservés ci-dessous.

**Les assets sont dessinés au pixel près avec Aseprite**, dans Docker, par
l'agent **`pixel-artist`** (`.claude/agents/pixel-artist.md`). Tout est dans
ce dépôt : outil `.\ase.ps1` et `tools/aseprite/` (Dockerfile, scripts,
bibliothèque Lua, `METIER.md`), sources dans `assets-src/`. Le prototype
`C:\Users\maxgo\source\claude-code\pixel-art` n'est plus utilisé. **Plus
aucune génération d'images par IA** (abandonnée le 25/09/2026 : pixels flous
et irréguliers). Plan de remplacement, inventaire et étapes : **ROADMAP.md,
Beta 1**.

- **Direction artistique** : pixel art cozy en vue 3/4 (« 2.5D ») façon
  Stardew, lisible sur téléphone en paysage. Abandonnés : génération IA,
  feutrine.
- **Cartes peintes** : une image de fond par carte, dessinée *à partir de* la
  grille de tuiles, qui reste la vérité des collisions (`MAP_BACKGROUNDS` dans
  `Game.ts`, `SpriteBank.drawBackground`). Sa taille dessinée doit valoir
  exactement la carte en unités monde, sinon le rendu par tuiles reprend. En
  mode peint, lit et établi sont dans l'image : `drawHomeDecor` n'est plus
  appelé.
- **Déjà en Aseprite** (étapes 0 à 4 de ROADMAP.md, livrées) : Poulpette (8
  planches 48×48, `assets-src/personnages/poulpette/`), l'île des Guilis
  (`map_guilis.png` 1280×768), la troupe (Marmotte, Chouette, Chat, Crabe),
  les objets et ressources du Sac (beignet, cassonade, plant de cassonade ;
  coquillage et huîtres retirés du jeu en octobre 2026), l'île du Dodo (`map_dodo.png` 1152×832) et l'intérieur
  de la maison (`map_maison.png` 448×288). Toutes les cartes ont leur grille
  contrôlée contre le jeu (`grille=<sortie de dump_map.ts>`).
- **Icône PWA** (étape 5) : dessinée avec Aseprite aussi
  (`assets-src/icones/pwa/`), Poulpette idle validée posée pixel pour pixel
  sur le fond « La vague ». **Plus aucun asset livré n'est issu de l'IA.**
  Les designs IA choisis par l'utilisateur restent des fiches modèles
  (liste dans l'agent `pixel-artist`). Les assets pas encore dessinés
  du tout (serveur du Rotomagus) restent hors périmètre tant que
  l'utilisateur ne les demande pas.
- **Chat sauvage et Mouette** (livré) : `assets-src/monstres/chat_sauvage/` et
  `assets-src/monstres/mouette/`, natif 144×144 affiché 48×48. Test de
  fumée : `scripts/smoke_monstres.mjs`.
- **Carte extérieure de Normandie** (livré) : `map_normandie.png` 1920×1408,
  `assets-src/cartes/normandie/normandie.lua`, création originale, grille
  contrôlée contre le jeu. Test de fumée : `scripts/smoke_normandie.mjs`.
- **Les cinq intérieurs de Normandie** (livré) : `map_appartement` 448×288, `map_esigelec_hall`
  512×320, `map_devoir_surveille` 384×288, `map_boucherie` 448×288,
  `map_rotomagus` 640×416 ; un script par carte dans `assets-src/cartes/`,
  briques communes dans `assets-src/cartes/interieur.lua`, grilles
  contrôlées contre le jeu. Test de fumée : `scripts/smoke_interieurs.mjs`.
- **Objets légendaires du Sac** (livré) : `item_dst_math` et `item_terrine`, natif 68×68,
  créations originales (`assets-src/objets/dst_math/`,
  `assets-src/objets/terrine/`). Test de fumée :
  `scripts/smoke_objets_legendaires.mjs`.
- **PNJ de Normandie** (livré) : `npc_geoffrey` (natif 192×288, affiché 64×96),
  `npc_yoann` (192×240 → 64×80), `npc_vache` (192×192 → 64×64, un sprite
  pour les trois vaches, miroir et arrêt gérés par `Npc.draw`), créations
  originales dans `assets-src/personnages/`. Contrôle dans le décor :
  `assets-src/personnages/controle_pnj.lua`. Test de fumée :
  `scripts/smoke_pnj_normandie.mjs`.
- **Luxembourg-Ville extérieure et arrêt de bus** (livré) :
  `map_luxembourg.png` 1920×1408 (`assets-src/cartes/luxembourg/`, grille
  contrôlée contre le jeu) et `prop_bus.png` 32×56
  (`assets-src/objets/arret_bus/`, arrêt sur une case, bas du cadre sur le
  bas de la case via `Game.ts::busDrawY`). Test de fumée :
  `scripts/smoke_carte_luxembourg.mjs`.
- **Pigeon grand-ducal et Renert** (Luxembourg-Ville, livré) : `monster_pigeon` / `monster_renert` dessinés avec
  Aseprite (`assets-src/monstres/pigeon/`, `assets-src/monstres/renert/`,
  natif 144×144 → 48×48, teintes de base = celles des placeholders).
  Test de fumée :
  `scripts/smoke_monstres_luxembourg.mjs`. Ne jamais réordonner ni insérer au
  milieu de `LUXEMBOURG_MONSTER_SPAWNS` (les morts sont sauvées sous
  `luxembourg:<indice>`) : ajouter seulement à la fin.
- **DLR (Allemagne)** (livré) : carte `Dlr.ts` + intérieurs `LaboMecatroniqueInterior` et
  `AirbnbHumideInterior`, Christof, Kehrbot et Chariot fou, `cle_airbnb` et
  `pc_minecraft`, quête « Cap sur DLR » (`capDlr`, `SAVE_VERSION` 10). Livré
  d'abord en placeholders, tous les sprites et cartes peintes sont maintenant
  livrés (voir les paragraphes DLR plus bas). `DLR_MONSTER_SPAWNS` : ne jamais réordonner (clés
  `dlr:<indice>`). Le bus de DLR mène désormais à Audun-le-Tiche (le drapeau
  `AUDUN_ENABLED` a été supprimé). Test de fumée : `scripts/smoke_dlr.mjs`.
  Quatre décors tapables d'ambiance (soufflerie, antenne-relais, abri à
  vélos, borne de recharge : `Dlr.ts::DLR_DECORS`, `Game.ts::tapDlrDecor`,
  suivi en mémoire, rien en sauvegarde) : `scripts/smoke_dlr_decor.mjs`.
  Antenne, abri à vélos et borne sont peints dans `map_dlr.png`, dans leur
  zone (`dlr.lua::DECOR_ZONES`, une teinte propre par décor contrôlée au
  build et par le test) ; la soufflerie est le bloc de béton peint.
- **Audun-le-Tiche et Port de Sóller** (livré) : sixième et septième cartes (d'abord jouées en
  placeholders, assets livrés depuis). `Audun.ts` (48×36 :
  verger de mirabelliers, terre rouge, brique, route au nord, bus à l'est) +
  intérieurs `ImmeubleAudunInterior` (entrée : boîtes aux lettres, ascenseur en panne, escalier), `DernierAppartementInterior` (étage : Propriétaire) et
  `CarrefourInterior` (Plant de tomate cerise) ; `Soller.ts` (60×44 : baie à
  gauche, plage, promenade, bus au sud-est) + `HotelSollerInterior` (hall, une
  seule porte ouvrante), `Chambre44Interior` (Bébé-Poulpette),
  `RestaurantPaellaInterior` (paëlla, Serveuse). Monstres Droguée et Guêpe de
  mirabelle (`AUDUN_MONSTER_SPAWNS`, clés `audun:<indice>`), Méduse
  (**aquatique** : `MonsterKindDef.aquatic`, `GameMap.leavesWater`) et Touriste
  (`SOLLER_MONSTER_SPAWNS`, clés `soller:<indice>` ; ne jamais réordonner, ajouter
  à la fin). Objets `cle_boite_aux_lettres`, `lettre_hotel_soller` (relisible
  depuis le Sac), `plant_tomate_cerise`, `paella_poulet`. Quêtes « Cap sur
  Audun-le-Tiche » (`capAudun`) et « Cap sur Majorque » (`capMajorque`),
  `SAVE_VERSION` 11. Bus en **chaîne** Normandie > Luxembourg > DLR > Audun >
  Sóller (`WorldMapPanel` : `busFrom`, tracé purement visuel : un lieu débloqué est visible et joignable depuis n'importe quelle carte). Le fondu de
  Bébé-Poulpette enchaîne sur la dernière carte (voir « Est de la Moselle
  frontalière » plus bas ; l'écran « À suivre… » provisoire, `FIN_PROVISOIRE`, a
  disparu). Dialogues de la doc (≤120 caractères). Planches
  déclarées dans `Sprites.ts` mais non livrées : aucune (monstres, PNJ et
  icônes dessinés, voir les paragraphes suivants ; Audun-le-Tiche, Port de
  Sóller et leurs intérieurs peints). Test de fumée :
  `scripts/smoke_audun_soller.mjs`.
- **Est de la Moselle frontalière — la dernière carte, jouable de bout en bout**
  (livré ; d'abord en placeholders, assets livrés depuis). `Moselle.ts` (72×52 : herbe, rivière en eau
  peu profonde `Tile.Shallow` qui ralentit sans bloquer, dix maisons décoratives,
  la maison de chatChoux et Choupisson, porte (50, 26), Renault Captur grise et
  Peugeot 208 anthracite solides et non tapables, arrivée (6, 26), arrêt de bus
  (8, 42) posé par `unlockBus()` seulement une fois la fin vue) et
  `MoselleInterieurs.ts` (huit classes : `SalonMoselleInterior` 24×16,
  `JardinMoselleInterior` 32×24, `CouloirMoselleInterior` 22×6,
  `ChambreCoupleInterior` 18×12, `ChambrePoulpetteInterior`,
  `DeuxiemeChambreInterior`, `BureauMoselleInterior` 14×10,
  `SalleDeBainInterior` 12×9). Aucun monstre, aucun objet, aucune porte fermée.
  **Les liaisons sont déclarées par carte** (`GameMap.links`, `MapLink` : tuile
  `Exit`/`DoorRoom`/`DoorStairs` -> carte et point d'arrivée, lues par
  `Game.ts::checkPortals`/`linkUnderPlayer`) ; le jardin n'a aucune liaison avec
  l'extérieur. Quête « Cap sur la Moselle » (`capMoselle`, étapes 0/1/2,
  `SAVE_VERSION` 12) : démarrée par le fondu de `talkToBebePoulpette`
  (`capMajorque` close dans la même écriture), terminée par la scène du salon
  (`talkTochatChoux` : trois échanges chaînés, `finishGame()` : étape 2, arrêt
  de bus, `endScreen` plein écran « Fin », `saveNow()`, tap accepté après 3 s,
  jamais rejoué à la reprise). Seule cette scène déclenche la fin ; Bébé-Poulpette
  (chambre du couple) et Petit-Choupisson (deuxième chambre) sont facultatifs
  (`talkToBebePoulpetteMoselle`, `talkToPetitChoupissonMoselle`, répliques de
  boucle à `capMoselle.step >= 2`) ; Petit-Choupisson ne s'affiche plus à Belval
  dès `capMajorque.step >= 5`. Carte du monde : destination `moselle`
  (`revealOnly`, ancre (580, 372), marqueur `map_marker_moselle`, `busFrom:
  "luxembourg"`), visible dès l'étape 1 (`WorldMapPanel.revealed`), joignable
  dès l'étape 2, arrivée au pied de l'arrêt sans rejouer l'arrivée. Toutes les
  planches de la Moselle sont livrées : `map_moselle` 2304×1664 (`assets-src/cartes/
  moselle/moselle.lua`, grille recalculée comme `Moselle.ts` et comparée à
  `dump_map.ts moselle` ; PNG ~0,7 Mo mais ~15 Mo décodé : mémoire à vérifier
  sur Android milieu de gamme ; test `scripts/smoke_carte_moselle.mjs`),
  `map_jardin_moselle` et `map_salle_de_bain` (testées par
  `smoke_interieurs_moselle.mjs`), `map_marker_moselle` et la retouche de
  `world_map_bg` (chemin depuis Luxembourg-Ville, rivière, deux ponts).
  `npc_chatchoux` et `npc_choupisson` sont
  dessinés (redessinés le 09/10/2026 d'après une photo d'été choisie par
  l'utilisateur) :
  portraits chibi, `assets-src/personnages/chatchoux/` et `choupisson/`, natif
  192×288 → 64×96. Elle : chignon bas, robe d'été à imprimé de
  feuilles-éventails (#c3d1db), sac rond rouge, yeux rieurs ; lui : épis,
  t-shirt dip-dye orange→noir (#e89a32), sourire en coin. Les teintes des
  placeholders (#c77dba, #4a8fb8) ont disparu des sprites : les tests comptent
  #c3d1db et #e89a32, bannies des cartes de la maison (`maison_moselle.lua`).
  Ils se tiennent la main d'une case à l'autre ; « ! » de chatChoux à 45
  (`Npc.ts::NPC_MARKER`, elle est plus petite). Les autres propositions sont
  hors dépôt (`assets-src/personnages/.etude/`, ignoré). Test :
  `scripts/smoke_pnj_moselle.mjs`. Dialogues copiés de GAME_DESIGN.md (testés mot pour mot). Test de fumée :
  `scripts/smoke_moselle.mjs` (`PARTIE1_SEULE=1` pour la seule partie Node).
- **Commerces facultatifs** (livré, `SAVE_VERSION` 14) : la boulangerie
  « O PÉTRIN D'AUDUN » d'Audun-le-Tiche (maison (40,14)-(45,18), porte
  `Tile.DoorRoom` en (42,18) liée par `GameMap.links` à
  `BoulangerieAudunInterior` 14×9 ; Boulangère ; 3 `mirabelle` **lâchées à
  100 % par les Guêpes de mirabelle**, `Game.countCommerceKill` ; récompense
  `tarte_mirabelle`, soin +3) et le stand « Gelats Sóller » de Port de Sóller
  (extérieur, 2 `Tile.IceStand` en (19,22)-(20,22), Glacier derrière ; 2
  Touristes chassés après l'acceptation ; récompense `glace_orange`, soin +2 ;
  `SOLLER_MONSTER_SPAWNS` 8 et 9 ajoutés à la fin). Suivi : `quests.boulangerie`
  et `quests.glacier` (`stage`, `step` 0/1/2, `touristes`). Tout est dessiné
  avec Aseprite, créations originales : `map_audun` montre la porte (42,18)
  et l'enseigne « O PÉTRIN D'AUDUN » (`audun.lua`, porte exclue de
  l'avant-plan) ; `map_boulangerie_audun` 448×288
  (`assets-src/cartes/boulangerie_audun/`, grille contrôlée contre
  `dump_map.ts boulangerieAudun`) ; `npc_boulangere` et `npc_glacier`
  (192×288 → 64×96, `assets-src/personnages/boulangere/`, `glacier/`) ;
  `item_mirabelle`, `item_tarte_mirabelle`, `item_glace_orange` (68×68,
  teintes de base des repères conservées) ; `prop_stand_glace` (64×64,
  `assets-src/objets/stand_glace/`, bas du cadre sur le bas des tuiles du
  stand, posé par `Game.ts::drawGlaceStand` AVANT les PNJ : le Glacier passe
  par-dessus, le milieu au-dessus du comptoir est laissé vide). `map_soller`
  ne peint pas le stand (cases `IceStand` déclarées et laissées libres dans
  `soller.lua`). Test de fumée : `scripts/smoke_commerces.mjs`.
- **Six pièces peintes de la maison de la Moselle** (livré) :
  `map_salon_moselle` 768×512, `map_couloir_moselle` 704×192,
  `map_chambre_couple` 576×384, `map_chambre_poulpette`, `map_deuxieme_chambre`
  et `map_bureau_moselle` 448×320, dessinées avec Aseprite d'après le brief de
  décor du narrative-designer (un script par pièce dans `assets-src/cartes/`,
  briques génériques dans `interieur.lua` : parquet à lames, murs à cimaise,
  fenêtres, cadres, guirlandes, plantes suspendues, portes du mur du haut,
  escaliers, lumières colorées au sol ; palette et souvenirs de la maison dans
  `assets-src/cartes/maison_moselle.lua`). Grilles contrôlées contre le jeu
  (`dump_map.ts salonMoselle|couloirMoselle|chambreCouple|chambrePoulpette|
  deuxiemeChambre|bureauMoselle`, points d'arrivée des liaisons `from_<pièce>`
  compris) ; teintes des PNJ et des tuiles de repli refusées au build ; le
  bureau garde ses aplats `#15171a`/`#8a9096` (contrôle au build). Aucun code
  moteur touché (`Sprites.ts` et `MAP_BACKGROUNDS` étaient déjà déclarés).
  Jardin et salle de bain peints ensuite (branche
  `claude/moselle-final-assets`). Test de fumée :
  `scripts/smoke_interieurs_moselle.mjs`.
- **Cartes peintes de Port de Sóller** (livré) :
  `map_soller` 1920×1408 (`assets-src/cartes/soller/soller.lua` : baie qui
  suit exactement les cases d'eau, la Méduse y reste lisible ; plage,
  promenade, palmiers en pots sur les cases Tree, rails du tram et rose des
  vents à plat, façades majorquines, Hôtel « HOTEL » et Restaurant
  « PAELLA » ; case du bus libre), `map_hotel_soller` 512×352 (une seule
  porte ouvrante, la 44), `map_chambre44` 320×224 et `map_restaurant_paella`
  512×352 (briques de `interieur.lua`). Grilles contrôlées contre le jeu
  (`dump_map.ts soller|hotelSoller|chambre44|restaurantPaella`), teintes des
  sprites comptées par les tests bannies des cartes. La table de la paëlla
  est peinte avec un dessous-de-plat vide : `prop_paella` (32×22,
  `assets-src/objets/paella/`) y est posé par
  `Game.ts::drawPaintedMapOverlays` tant que `paella_poulet` n'est pas dans
  le Sac (`PAELLA_PROP_DY`). Test de fumée : `scripts/smoke_carte_soller.mjs`.
- **Cartes peintes d'Audun-le-Tiche** (livré) :
  `map_audun` 1536×1152 (`assets-src/cartes/audun/audun.lua` : pavé mouillé,
  verger de mirabelliers, terre rouge et vieille voie, maisons de brique et
  d'enduit, immeuble « A LOUER », Carrefour à toit plat, chevalement
  rouillé, mur d'enceinte), `map_hall_immeuble` 384×256,
  `map_dernier_appartement` 448×288 et `map_carrefour` 576×384 (briques de
  `interieur.lua`, étendues aux tuiles d'Audun : boîtes aux lettres et
  ascenseur posés sur la bordure, escalier contrôlé comme une porte). Grilles
  contrôlées contre le jeu (`dump_map.ts audun|hallImmeuble|
  dernierAppartement|carrefour`). L'étagère du rayon jardinerie est peinte
  avec une place libre : `prop_plant_tomate` (18×20,
  `assets-src/objets/plant_tomate/`) y est posé par
  `Game.ts::drawPaintedMapOverlays` tant que `plant_tomate_cerise` n'est pas
  dans le Sac (`PLANT_TOMATE_PROP_DY`). Test de fumée :
  `scripts/smoke_carte_audun.mjs`.
- **PNJ et icônes du Sac d'Audun-le-Tiche et de Port de Sóller** (livré) : dessinés avec Aseprite, créations originales.
  `npc_proprietaire` (`assets-src/personnages/proprietaire/`, 192×288 →
  64×96, crâne dégarni, moustache grise, gilet de laine taupe, trousseau de
  clés qui tinte) et `npc_serveuse` (`assets-src/personnages/serveuse/`,
  chignon à œillet, chemisier blanc cassé, jupe rouge, carnet, clin d'œil) ;
  `npc_bebe_poulpette` (`assets-src/personnages/bebe_poulpette/`, 192×192 →
  64×64) construite comme Poulpette (mêmes briques, mêmes yeux) à 1 pixel par
  unité puis posée en blocs 3×3, orange, nœud turquoise, petit bond de joie.
  Icônes 68×68 : `item_cle_boite_aux_lettres` (petite clé de laiton, jeton
  bleu à enveloppe), `item_lettre_hotel_soller` (enveloppe à cachet de cire
  et étoiles dorées), `item_plant_tomate_cerise` et `item_paella_poulet`
  (légendaires : trois étincelles). Teintes de base des placeholders reprises
  (#6e5a46, #d9d4c8, #f08a3c, #f2ead2, #d94a3a, #e8b830). Contrôle des PNJ
  sur fonds unis : `assets-src/personnages/controle_fonds.lua`. Tests de
  fumée : `scripts/smoke_pnj_audun_soller.mjs`,
  `scripts/smoke_sac_audun_soller.mjs`.
- **Monstres d'Audun-le-Tiche et de Port de Sóller** (livré) : dessinés avec Aseprite, créations originales, natif
  144×144 → 48×48. `monster_droguee` (`assets-src/monstres/droguee/`, jeune
  femme en bonnet vert sauge et manteau moutarde, paupières lourdes sur des
  yeux rouges, cigarette roulée et volutes vertes et roses),
  `monster_guepe_mirabelle` (`assets-src/monstres/guepe_mirabelle/`, guêpe
  ronde de profil qui serre une mirabelle), `monster_meduse`
  (`assets-src/monstres/meduse/`, ombrelle mauve qui affleure, anneau
  d'écume, bras sous la surface) et `monster_touriste`
  (`assets-src/monstres/touriste/`, chapeau de paille, chemise hawaïenne,
  appareil photo, chaussettes dans des sandales). Teintes de base des
  placeholders reprises (#e8dcc0, #d62828, #e8b92b, #c8a8e8, #7fb4d9) :
  `smoke_audun_soller.mjs` les compte toujours. Contrôle sur fonds unis (cartes
  encore rendues par tuiles) : `assets-src/monstres/controle_fonds.lua`. Test
  de fumée : `scripts/smoke_monstres_audun_soller.mjs`.
- **Monstres, PNJ, icônes et marqueur de DLR** (livré) : dessinés avec Aseprite, créations
  originales. `monster_kehrbot` (`assets-src/monstres/kehrbot/`, aspirobot à
  visière et yeux de diodes, brosses qui tournent) et `monster_chariot_fou`
  (`assets-src/monstres/chariot_fou/`, navette d'essai jaune « TEST » sans
  conducteur, gyrophare ; frame 1 garée, agrandie par le moteur au
  télégraphe), natif 144×144 → 48×48 ; `npc_christof`
  (`assets-src/personnages/christof/`, 192×288 → 64×96, blouse de labo,
  lunettes rondes, tablette, fait « hello ») ; `item_cle_airbnb` et
  `item_pc_minecraft` (`assets-src/objets/`, 68×68, mêmes teintes et même
  objet que `prop_pique_nique_cle` / `prop_bureau_pc`) ; `map_marker_dlr`
  (`marqueurs.lua only=map_marker_dlr`). Les teintes de base reprennent
  celles des placeholders (#d5dadd, #e0a92b, #f2f2ee) : `smoke_dlr.mjs` les
  compte toujours. Test de fumée : `scripts/smoke_dlr_assets.mjs`.
- **Intérieurs de DLR et PC sur le bureau** (livré) : `map_labo_mecatronique` 640×416 et
  `map_airbnb_humide` 448×288 dessinés avec Aseprite
  (`assets-src/cartes/labo_mecatronique/`, `assets-src/cartes/airbnb_humide/`,
  briques de `interieur.lua`, grilles contrôlées contre le jeu). Le bureau de
  l'AirBnb est peint vide : `prop_bureau_pc` (38×32,
  `assets-src/objets/bureau_pc/`) y est posé par
  `Game.ts::drawPaintedMapOverlays` tant que `pc_minecraft` n'est pas dans le
  Sac (`PC_DESK_PROP_DY`). Test de fumée : `scripts/smoke_interieurs_dlr.mjs`.
- **Carte extérieure de DLR et clé sur la table de pique-nique** (livré) : `map_dlr`
  1920×1408 dessinée avec Aseprite (`assets-src/cartes/dlr/dlr.lua`, grille
  contrôlée contre le jeu, enseigne « LABO MÉCATRONIQUE » peinte). La table
  est peinte vide : `prop_pique_nique_cle` (28×22,
  `assets-src/objets/pique_nique_cle/`) y est posé par
  `Game.ts::drawPaintedMapOverlays` tant que `cle_airbnb` n'est pas dans le
  Sac (`PICNIC_KEY_PROP_DY`). `#a8763e` n'apparaît que sur la table (tapée
  par `smoke_dlr.mjs`). Test de fumée : `scripts/smoke_carte_dlr.mjs`.
- **Porte verrouillée de l'Appartement miteux** : `Game.ts::checkLockedDoor`
  affiche le dialogue « Porte fermée » à l'approche sans la clé. Test de
  fumée à la marche : `scripts/smoke_luxembourg_porte.mjs`.
- **Carte du monde** (livré) : `world_map_bg` 960×432, un marqueur par
  destination (`map_marker_<lieu>`, 32×32 × 3) et `map_poulpette` 24×24 × 4,
  `assets-src/ui/carte_monde/`. Test de fumée : `scripts/smoke_carte_monde.mjs`.
  Recalé sur les nouvelles ancres (livré) : ancres et route du bus lues dans `WorldMapPanel.ts`, île de
  Majorque sous Port de Sóller, marqueurs `map_marker_audun`/`_soller` livrés.
- **Bouton du menu et panneau du Sac** (livré) : sprites `ui_*` de
  `assets-src/ui/interface/`, dessinés en « pixels d'interface » (entier de
  pixels réels, 3 sur le téléphone visé : `src/game/ui/UiPixels.ts`). Les
  règles de style de tout le HUD (palette, cadre 9 tranches, médaillons,
  barre) sont dans `assets-src/ui/README.md`. Test de fumée :
  `scripts/smoke_sac.mjs`.
- **Défilement du Sac et des Quêtes** (livré) : `InventoryPanel` garde
  l'en-tête et le pied fixes ; le contenu (liste de lignes construite depuis
  `BAG_SECTIONS` et `QUEST_DEFS`, hauteur mesurée puis mise en cache) défile
  dans une fenêtre coupée, au doigt (`TouchControls.onPanelPointer`, inertie
  dans `update(dt)`, un geste de plus de 8 px n'est jamais un tap) et à la
  molette (`onPanelWheel`), avec barre de laiton. Ajouter une quête ou une
  section d'objets = une entrée de tableau (voir les commentaires en tête de
  `InventoryPanel.ts`). Test de fumée : `scripts/smoke_sac_defilement.mjs`.
- **Reste du HUD, même style** (livré) : bouton d'attaque (épée de bois) et jauge de Propulsion en
  perles, joystick, cœurs, boîte de dialogue, bandeau d'indice, bannière de
  niveau, pictos (plus d'émoji dans le canvas hors repli et triches),
  fiche et boutons de la carte du monde ; `assets-src/ui/hud/hud.lua`,
  cadres mis en cache par `UiSkinCache` (`UiPixels.ts`). Test de fumée : `scripts/smoke_interface.mjs`.
- **Tailles** : `S(fichier, frames, largeurImage, hauteurImage,
  largeurDessinée, hauteurDessinée)` dans `Sprites.ts`. Un asset Aseprite est
  dessiné à sa taille en jeu (image = taille dessinée). Le moteur ignore un
  PNG de mauvaise taille et garde le placeholder.
- **Zoom entier** (`Game.resize`) : le monde est agrandi d'un nombre entier
  de pixels réels d'écran par unité, le plus proche de 10 cases de haut ;
  sinon les rangées de pixels sont irrégulières. La hauteur visible varie
  donc un peu selon l'écran.

**Avant-plan 2.5D** (Poulpette qui passe *derrière* un toit, une cime, un
palmier) : livré pour **toutes les cartes extérieures peintes** — Audun-le-Tiche
(pilote), puis Guilis, Dodo, Normandie,
Luxembourg-Ville, DLR, Port de Sóller, Est de la Moselle et le jardin de la
Moselle (livré). Chaque script de carte peint ses objets hauts sous `AV.obj`
(`assets-src/cartes/avant.lua`, `METIER.md`), exclut portes et props posés par
le moteur (`AV.exclude`) et écrit `map_<MapId>_avant.png/.json` (copiés à la
main, déclarés dans `assets.json` ; jardin : `map_jardinMoselle_avant`). Le
plus gros atlas est celui de la Moselle (1024×1235, ~5 Mo décodé, 170 Ko). Le
tri en Y des entités hautes (PNJ de 96 px) est fait (livré). Il ne reste plus
que l'écran titre (voir « Écran titre » plus bas) ; l'écran « installe-moi »
PWA est abandonné (17/10/2026).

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
- `cloud-architect` — GitHub Pages, pipeline, PWA/cache.
- `senior-developer` — implémentation.
- `tech-lead` — revue de code d'une branche de session, **seulement quand
  l'utilisateur la demande** (plus obligatoire avant un merge dans `staging`).
- `git-ops` — Haiku 5.5, **seul à modifier git**, git flow sans PR : worktree
  et branche `feature/…` de session, commits, push, merge `--no-ff` dans
  `staging`, releases/hotfix (`main` + tag `vX.Y.Z`) sur ordre, ménage.
- `narrative-designer` — histoire, dialogues, noms des lieux et objets.
- `pixel-artist` — pixel artist expert d'Aseprite (dans Docker) : dessine,
  anime, retouche et intègre tous les assets au pixel près. Jamais d'IA.

## Architecture

- `src/game/Game.ts` — boucle 60 Hz (timestep fixe), caméra, orchestration des
  cartes et des portails, quêtes, HUD. Porte aussi `firstTime(clé)` (messages à
  usage unique, mémorisés dans la sauvegarde), `requestSave()` (aucune écriture
  localStorage dans la boucle), le fondu de transition entre cartes et le fondu
  de sieste (tap sur le lit : `this.sleep`, même modèle que le fondu de
  transition — jamais les deux en même temps).
- `src/game/world/GameMap.ts` — classe de base des cartes (tuiles, collisions
  cercle/AABB, génération d'île).
- `src/game/world/` — `GuilisIsland` (hub : maison, ponton),
  `DodoIsland` (haut-fonds, récifs, jardin de cassonade), `HomeInterior`
  (lit, établi — amélioration désactivée pour l'instant, voir « Contenu retiré »),
  `Dlr` (DLR, 60×44 : route à l'ouest, labo, AirBnb humide, arrêt de bus ; intérieurs `LaboMecatroniqueInterior`, `AirbnbHumideInterior`), `Audun` (48×36 ; `ImmeubleAudunInterior`, `DernierAppartementInterior`, `CarrefourInterior`), `Soller` (60×44 ; `HotelSollerInterior`, `Chambre44Interior`, `RestaurantPaellaInterior`), `Moselle` (72×52, la dernière carte ; huit pièces dans `MoselleInterieurs.ts`, liaisons dans `GameMap.links`), `Normandie` (60×44, très grande : mer au nord, bocage sur les autres bords,
  accessible en jeu par le bateau depuis les Guilis, avec ses PNJ, monstres et
  intérieurs ; voir GAME_DESIGN.md section 4).
  Les ressources ramassables (cassonade) sont à usage unique : une
  fois prises, elles ne repoussent jamais (`Game.updateNodes()`). Les
  monstres de l'île des Guilis (tutoriel) ne réapparaissent pas non plus une
  fois tués (`Game.addSpawns()`/`onMonsterKilled()`, `spawn.timer = Infinity`)
  — contrairement à l'île du Dodo et à Normandie, qui gardent leur respawn habituel.
- `src/game/stats.ts` — table de niveaux (PV/force/vitesse), courbe d'XP, cap.
- `src/game/items.ts` — définitions d'objets et piles d'inventaire.
- `src/game/entities/` — Player (stats par niveau, Propulsion, vitesse selon le
  terrain), Npc (couleur de placeholder par PNJ), Monster (12 types dont Kehrbot et Chariot fou de DLR, Droguée, Guêpe de mirabelle, Méduse et Touriste, 2
  machines à états génériques : Chat/Chat sauvage/Renert/Kehrbot en poursuite simple,
  Droguée/Méduse en poursuite simple (la Méduse est aquatique : elle ne quitte jamais l'eau),
  Crabe/Mouette/Pigeon/Chariot fou/Guêpe de mirabelle/Touriste en chargeur télégraphié via `updateCharger`
  (configurable par monstre : `telegraphTime`, `chargeDist`, `lockAxisY`, `chargeDamage`) — la
  Mouette et le Pigeon patrouillent pendant leur « idle » au lieu de rester
  immobiles comme le Crabe ; Pigeon grand-ducal et Renert rôdent à
  Luxembourg-Ville, points dans `LUXEMBOURG_MONSTER_SPAWNS`, sprites
  dessinés ; Kehrbot et Chariot fou rôdent à DLR, points dans
  `DLR_MONSTER_SPAWNS`, sprites dessinés),
  Bubble (pool de projectiles pré-alloué, inutilisé depuis le retrait du
  Gloutonet — prêt pour un futur ennemi à distance).
- `src/game/render/Sprites.ts` — banc de sprites : charge les planches déclarées
  dans `public/assets/assets.json` et les dessine, avec **repli automatique sur
  les placeholders**. Aucun fichier déclaré = aucune requête, rendu Alpha inchangé.
- `src/game/render/AvantPlan.ts` — avant-plan 2.5D (le haut des arbres et les
  toits recouvrent Poulpette/PNJ/monstres qui passent derrière). Données par
  carte extérieure peinte `X`, dans `public/assets/` : `map_X_avant.png` (atlas,
  transparence binaire, pièces en étagères, **déclaré dans `assets.json`**) et
  `map_X_avant.json` (`{"map","width","height","pieces":[[sx,sy,w,h,dx,dy,yb],...]}`,
  (dx,dy) en unités monde = pixels du fond, pièces triées par `yb`). `X` = id de
  carte du jeu (`MapId`). Rendu : les pièces visibles (culling caméra) sont
  intercalées avec les entités par **tri en Y** (`AvantPlan.begin` /
  `drawBefore` / `flush` ; `Game.drawEntitiesSorted`, tableaux pré-alloués,
  tri par insertion stable) et AVANT les « ! », barres de vie et zone
  d'attaque (différés via `drawOverlay` de `Npc`/`Monster`/`Player`).
  Clé de tri d'une entité = ses pieds (`footKey` : `y + max(0, drawHeight/2 - 24)`,
  `Npc.sortKey`/`Monster.sortKey` ; Poulpette = `y`, dessinée en dernier).
  Une pièce de bas `yb` recouvre les entités de clé < `yb` (derrière
  l'objet) ; les autres sont dessinées par-dessus (à clé égale, la pièce passe
  dessous et Poulpette au-dessus des autres entités). La découpe `yb - 32`
  reste exacte pour les entités de 48 px ; un PNJ de 96 px devant l'objet
  n'est plus recouvert. Sans avant-plan prêt, l'ordre de dessin d'origine est
  conservé.
  Atlas chargé à la demande à l'entrée de la carte, un seul en mémoire ; non
  déclaré, absent ou invalide = rendu inchangé, aucune requête. Données
  produites par le pixel-artist (`assets-src/cartes/avant.lua`, `METIER.md`) ;
  livrées pour Audun, Guilis, Dodo, Normandie, Luxembourg, DLR, Sóller,
  Moselle et le jardin de la Moselle (`jardinMoselle`) ; test :
  `scripts/smoke_avant_plan.mjs` (synthétique, replis, puis données réelles
  carte par carte et captures `avant_pose_*`).
- `src/game/audio/` — musique, effets et vibrations, tout synthétisé.
  `index.ts` : façade `Audio` (contexte, limiteur, `setScene`, `setCombat`,
  `setSleeping`, `setHidden`, bips d'interface, vibrations). `MusicEngine.ts` :
  séquenceur à planification anticipée (minuteur de 60 ms, jamais dans la
  boucle de rendu), fondu enchaîné entre thèmes, couche de combat, filtre
  d'intérieur/sieste. `themes.ts` : **les partitions** (un thème par carte,
  notation en chaîne documentée en tête de fichier, `validateThemes()`).
  `scenes.ts` : `MAP_MUSIC`, une entrée par `MapId` (le build échoue si une
  carte n'a pas de musique) et `FIN_SCENE`. `synth.ts` : instruments.
  `sfx.ts` : effets de combat. Ajouter une carte = une entrée dans `MAP_MUSIC`.
  Écoute dans `/debug`, test : `scripts/smoke_musique.mjs` (il lui faut le
  serveur de dev de Vite, recette en tête du script). `verif_textes` ignore
  ce dossier.
- `src/game/input/TouchControls.ts` — joystick dynamique, boutons attaque/inventaire,
  taps. `inputMode` neutralise les boutons du HUD quand un panneau couvre le jeu,
  sinon leurs zones invisibles avalent les taps destinés au panneau.
- `src/game/ui/TitleScreen.ts` — écran titre (voir « Écran titre » plus haut).
- `src/game/ui/` — DialogueBox, InventoryPanel (3 onglets Sac/Poulpette/Quêtes
  + réglages son/vibration), WorldMapPanel (carte du monde), HousePanel
  (améliorations de la maison — code conservé mais son déclencheur est
  désactivé, voir « Contenu retiré »). Tous mettent le jeu en pause.
- `src/game/world/Decors.ts` — décors tapables d'ambiance, toutes cartes
  (`AMBIANCE_DECORS` : id, carte, zone en tuiles, marge, portée ; une réplique
  par id dans `text/ambiance.ts`). Testés EN DERNIER par
  `Game.ts::tapAmbianceDecor` (aucun tap existant n'est préempté), rien en
  sauvegarde. Ajouter un décor = une ligne `d(...)` + une entrée de texte ;
  test : `scripts/smoke_decors_ambiance.mjs`. (Les 4 décors DLR gardent
  `DLR_DECORS`.)
- `src/game/text/` — **tous les textes affichés par le jeu**, un fichier par
  carte (`guilis.ts`, `dodo.ts`, `normandie.ts`, `luxembourg.ts`, `dlr.ts`,
  `audun.ts`, `soller.ts`, `moselle.ts`) plus `quetes.ts`, `objets.ts`,
  `monstres.ts`, `carteMonde.ts` et `interface.ts` ; `index.ts` les
  réexporte. Le code de jeu (`Game.ts`, `ui/`, `world/`, `items.ts`…) importe
  ces constantes et **ne contient plus aucune phrase** : tout nouveau
  dialogue, indice, nom de lieu/objet/monstre s'écrit dans `src/game/text/`
  (même organisation : noms -> pensées de Poulpette -> PNJ -> bandeaux, un
  commentaire « Quand : … » par texte, ≤ 120 caractères par réplique).
  Guide pour l'auteur des textes : `src/game/text/LISEZ-MOI.md`. Contrôle
  statique : `scripts/verif_textes.mjs` (voir « Commandes » : longueur des
  répliques, aucune phrase en dur hors du dossier ; tolère les libellés de
  repère des décors placeholder et les outils de debug, marqués
  `// texte-technique`).
- `src/game/save/SaveManager.ts` — localStorage versionné + migrations.
- `src/game/debug.ts` — triches de développement (`DEBUG`), lues une fois au
  démarrage depuis la clé `poulpette_debug`, **hors** de `SaveData`. Tout
  nouveau code de triche lit `DEBUG.xxx` sans allouer.
- `debug.html` + `src/debug/main.ts` — page `/debug` (deuxième entrée Vite,
  DOM classique, pas de canvas). Elle édite une copie de la sauvegarde et
  l'écrit via `SaveManager`, puis écrit `poulpette_debug_signal` : un jeu
  ouvert dans un autre onglet se recharge **sans sauvegarder**. Quand un
  champ de `SaveData` change, penser à mettre à jour ses scénarios et ses
  formulaires.

## Personnages, lieux et noms figés

Déplacé dans **[`GAME_DESIGN.md`](GAME_DESIGN.md)** (section « Noms figés »)
avec le reste du game design (histoire, quêtes, cartes, liaisons entre
cartes). C'est la seule source canonique des noms figés : tout nom de
personnage, lieu, monstre ou objet utilisé dans le jeu doit y être ajouté.
