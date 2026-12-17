# 🐙 Poulpette Adventure

RPG en temps réel, mobile, au style pixel art détaillé et coloré inspiré de Stardew Valley.
On y incarne **Poulpette**, une petite pieuvre blanche toute mignonne, qui apparaît sur
**l'île des Guilis** — d'abord tutoriel, puis hub du jeu (maison à améliorer + bateau vers
les autres cartes du monde).

> **État (17 octobre 2026) : version 1.0, en production.** Huit cartes jouables
> de bout en bout (jusqu'à l'écran « Fin »), écran titre, quêtes, combat,
> musique synthétisée, sauvegarde migrée, PWA, assets pixel art dessinés avec
> Aseprite. Textes et visuels validés par l'utilisateur, jeu testé sur le
> téléphone cible. Suite éventuelle : voir [ROADMAP.md](ROADMAP.md).

## Caractéristiques

- 🎯 **Cible unique** : Chrome sur Android, en mode paysage.
- 🕹️ **Contrôles tactiles** : joystick dynamique (apparaît sous le pouce), bouton
  d'attaque en bas à droite, inventaire en haut à droite, tap sur un PNJ pour dialoguer
  (le dialogue met le jeu en pause).
- 📴 **100 % hors ligne** : PWA installable, la progression est sauvegardée dans le
  navigateur (localStorage) avec un système de **migrations de sauvegarde** pour les
  futures mises à jour.
- 🎨 **Assets** : pixel art dessiné avec Aseprite. Dès qu'une planche est déclarée
  dans `public/assets/assets.json`, elle remplace son placeholder sans la
  moindre modification de code (repli automatique sur les formes placeholder).

## Stack technique

| Élément | Choix |
| --- | --- |
| Langage | TypeScript strict |
| Build | Vite |
| Rendu | Canvas 2D (aucun framework) |
| PWA | vite-plugin-pwa (Workbox, mise à jour auto) |
| Hébergement | GitHub Pages : https://masquenceg.github.io/PoulpetteAdventure/ (dépôt public) |
| CI/CD | GitHub Actions (`.github/workflows/deploy.yml`) |

## Développement local

```bash
npm install
npm run dev        # serveur de dev (ouvrir sur le téléphone via l'IP locale)
npm run build      # typecheck + build de production dans dist/
npm run preview    # prévisualiser le build
```

Aucun runtime n'est installé sur la machine de développement : ces commandes se
lancent dans un conteneur, par exemple
`docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npm run build"`.

Pour tester sur mobile : lancer `npm run dev -- --host` puis ouvrir
`http://<ip-du-pc>:5173` dans Chrome Android (même réseau Wi-Fi).

L'**écran titre** s'affiche au lancement ; il est sauté sous navigateur
automatisé (tests), sauf avec `?titre` dans l'URL. La page `/debug` permet de
régler son affichage (auto / toujours / jamais).

## Déploiement

Hébergement sur **GitHub Pages** (un seul site par dépôt) :

| Branche | Effet du push | URL |
| --- | --- | --- |
| `staging` | build de vérification seulement (pas de site) | — |
| `main` | build + déploiement en production | https://masquenceg.github.io/PoulpetteAdventure/ |

Le projet suit **git flow sans PR** : `staging` est la branche *develop*, chaque
session travaille sur une branche `feature/<nom>` (un worktree par session) mergée
dans `staging` en `--no-ff` une fois build et tests de fumée Chromium verts ; la
production (`main`) ne bouge que par une branche `release/X.Y.Z` (ou `hotfix/X.Y.Z`)
taguée `vX.Y.Z` (SemVer). Tout le git passe par l'agent `git-ops` ; la revue
`tech-lead` n'a lieu que sur demande. Détails : [CLAUDE.md](CLAUDE.md), section
« Versionnage et git flow ». Le workflow tourne à chaque push sur `staging`
(build seul) et `main` (build + déploiement). Staging se teste en local (`npm run preview`) : GitHub Pages n'offre pas
d'environnement de préproduction.

Le site est servi sous `/PoulpetteAdventure/` : le workflow construit avec
`BASE_PATH=/PoulpetteAdventure/` (lu par `vite.config.ts`), la base reste `/`
en local. Aucun chemin absolu `/…` vers `public/` dans le code : chemins
relatifs (`assets/...`) ou `import.meta.env.BASE_URL`. La page de debug est
`debug.html`. Dans le dépôt GitHub, *Settings → Pages → Source* doit valoir
**GitHub Actions**.

Avant décembre 2026, le jeu était sur Azure Static Web Apps
(`swa-poulpetteadventure`), abandonné avec l'abonnement Azure désactivé.

Règle du projet : **on déploie toujours d'abord sur staging** ; le passage en production
(merge `staging` → `main`) se fait uniquement sur demande.

## Organisation du code

```
src/
  main.ts                  # bootstrap + enregistrement du service worker
  game/
    Game.ts                # boucle de jeu (60 Hz), cartes, quêtes, HUD
    constants.ts           # tuiles, couleurs, portails, version
    stats.ts               # niveaux, courbe d'XP, améliorations de la maison
    items.ts               # objets et piles d'inventaire
    audio/                 # musique générative (un thème par carte), effets de combat et d'interface, vibrations
    world/                 # GameMap (base), île des Guilis, île du Dodo,
                           #   intérieur de la maison, Normandie, Luxembourg-Ville,
                           #   DLR, Audun-le-Tiche, Port de Sóller, Moselle (+ pièces)
    entities/              # Player (Poulpette), Npc, Monster, Bubble
    input/TouchControls.ts # joystick dynamique, boutons, taps
    ui/                    # dialogue, inventaire, carte du monde, maison
    save/SaveManager.ts    # sauvegarde versionnée + migrations
```

## Agents Claude Code

Le projet est accompagné d'agents spécialisés (`.claude/agents/`) :

- **game-master** — jouabilité, équilibrage, propositions de gameplay ;
- **cloud-architect** — GitHub Pages, pipeline, PWA, cache ;
- **senior-developer** — implémentation des fonctionnalités ;
- **tech-lead** — revue de code d'une branche, uniquement sur demande ;
- **git-ops** — seul agent à modifier git, git flow sans PR (worktree et branche `feature/…` de session, commits, merge `--no-ff` dans `staging`, releases `vX.Y.Z`, ménage) ;
- **narrative-designer** — histoire, dialogues, noms des lieux et objets ;
- **pixel-artist** — direction artistique et contrôle qualité des assets (Beta).

## Feuille de route

Voir **[ROADMAP.md](ROADMAP.md)** pour le plan par itérations (pre-Alpha → Beta).

Les assets (Beta) sont dessinés au pixel près avec **Aseprite**, dans Docker,
par l'agent Claude Code `pixel-artist` (`.claude/agents/pixel-artist.md`) en
dialogue avec l'utilisateur. Plan de remplacement : ROADMAP.md, Beta 1.
Les deux commerces facultatifs (boulangerie « O PÉTRIN D'AUDUN » et stand
« Gelats Sóller ») ont leurs assets dessinés eux aussi.

## Histoire et game design

**[GAME_DESIGN.md](GAME_DESIGN.md)** est la référence de l'histoire (le fil
rouge : retrouver chatChoux et Choupisson), des personnages, des objets, des
cartes et des quêtes. Cartes jouables aujourd'hui : île des Guilis, île du
Dodo, Normandie, Luxembourg-Ville, **DLR (Allemagne)**, **Audun-le-Tiche** et
**Port de Sóller** (Majorque) et **l'Est de la Moselle frontalière** (la maison
de chatChoux et Choupisson, neuf cartes : **le jeu est jouable de bout en bout,
jusqu'à l'écran « Fin »**), le tout en placeholders. Une cinématique de fin est
prévue dans une v2.

## Reprendre le projet

**[CLAUDE.md](CLAUDE.md)** est le point d'entrée : état du projet, règles,
déroulé d'une session, recette de test, et ce qui reste à faire. Claude Code le
lit automatiquement au démarrage d'une session.
