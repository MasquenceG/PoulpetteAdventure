# 🐙 Poulpette Adventure

RPG en temps réel, mobile, au style pixel art détaillé et coloré inspiré de Stardew Valley.
On y incarne **Poulpette**, une petite pieuvre blanche toute mignonne, qui apparaît sur
**l'île des Guilis** — d'abord tutoriel, puis hub du jeu (maison à améliorer + bateau vers
les autres cartes du monde).

> **État : Alpha terminée et déployée en production** (2 septembre 2026).
> Deux îles jouables, maison améliorable, quêtes, combat, sauvegarde migrée,
> PWA installable — le tout encore en formes placeholder. La suite, c'est la
> **Beta 1 : les vrais sprites** (voir [ROADMAP.md](ROADMAP.md)).

## Caractéristiques

- 🎯 **Cible unique** : Chrome sur Android, en mode paysage.
- 🕹️ **Contrôles tactiles** : joystick dynamique (apparaît sous le pouce), bouton
  d'attaque en bas à droite, inventaire en haut à droite, tap sur un PNJ pour dialoguer
  (le dialogue met le jeu en pause).
- 📴 **100 % hors ligne** : PWA installable, la progression est sauvegardée dans le
  navigateur (localStorage) avec un système de **migrations de sauvegarde** pour les
  futures mises à jour.
- 🟦 **Alpha** : aucun asset graphique, uniquement des formes placeholder (carrés
  et ronds). Le moteur sait déjà afficher des sprites : dès qu'une planche est
  déclarée dans `public/assets/assets.json`, elle remplace son placeholder sans
  la moindre modification de code.

## Stack technique

| Élément | Choix |
| --- | --- |
| Langage | TypeScript strict |
| Build | Vite |
| Rendu | Canvas 2D (aucun framework) |
| PWA | vite-plugin-pwa (Workbox, mise à jour auto) |
| Hébergement | Azure Static Web App `swa-poulpetteadventure` (`rg-minisites`) |
| CI/CD | GitHub Actions (`.github/workflows/deploy.yml`) |

## Développement local

```bash
npm install
npm run dev        # serveur de dev (ouvrir sur le téléphone via l'IP locale)
npm run build      # typecheck + build de production dans dist/
npm run preview    # prévisualiser le build
npm run assets:check  # valide les sprites livrés contre la liste de courses
```

Pour tester sur mobile : lancer `npm run dev -- --host` puis ouvrir
`http://<ip-du-pc>:5173` dans Chrome Android (même réseau Wi-Fi).

## Déploiement

Une seule Static Web App, deux environnements :

| Branche | Environnement | URL |
| --- | --- | --- |
| `staging` | staging (environnement nommé SWA) | `https://<nom-swa>-staging.<region>.azurestaticapps.net` |
| `main` | production | `https://<nom-swa>.<region>.azurestaticapps.net` |

Le travail se fait sur une branche de session (`claude/...`), qui est mergée dans
`staging` une fois validée (build, test de fumée Chromium, revue `tech-lead`).
Le déploiement est automatique à chaque push sur `staging` et `main`.
👉 La configuration initiale GitHub ↔ Azure est décrite dans **[github-init.md](github-init.md)**.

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
    audio.ts               # bips WebAudio placeholder + vibrations
    world/                 # GameMap (base), île des Guilis, île du Dodo,
                           #   intérieur de la maison
    entities/              # Player (Poulpette), Npc, Monster, Bubble
    input/TouchControls.ts # joystick dynamique, boutons, taps
    ui/                    # dialogue, inventaire, carte du monde, maison
    save/SaveManager.ts    # sauvegarde versionnée + migrations
```

## Agents Claude Code

Le projet est accompagné d'agents spécialisés (`.claude/agents/`) :

- **game-master** — jouabilité, équilibrage, propositions de gameplay ;
- **cloud-architect** — Azure SWA, pipeline, PWA, cache ;
- **senior-developer** — implémentation des fonctionnalités ;
- **tech-lead** — revue de code et des PR ;
- **narrative-designer** — histoire, dialogues, noms des lieux et objets ;
- **pixel-artist** — style visuel, palettes, sprites et animations (Beta).

## Feuille de route

Voir **[ROADMAP.md](ROADMAP.md)** pour le plan par itérations (pre-Alpha → Beta).

La génération des assets pixel art (prévue en Beta, en local sur RTX 5080) est
décrite dans deux documents complémentaires :

- **[assets-pipeline.md](assets-pipeline.md)** — l'installation de la pile
  (pilotes RTX 5080, Docker, ComfyUI, LoRA pixel art).
- **[pixel-generator.md](pixel-generator.md)** — le mode d'emploi au quotidien :
  commandes, écriture des prompts, palette partagée, livraison dans le dépôt.
- **`assets-manifest.json`** — la « liste de courses » : 10 lots ordonnés, 41
  fichiers, prompts déjà écrits. Validée par `npm run assets:check`.

⚠️ Le générateur tourne **sur la machine de l'utilisateur**. Les sessions Claude
Code lancées depuis le web n'y ont pas accès : la production d'assets se fait
depuis une session locale, qui livre les sprites par une branche `assets/*`.
Une première livraison attend sur `assets/poulpette-marche` — comment la
reprendre est expliqué dans [CLAUDE.md](CLAUDE.md).

## Reprendre le projet

**[CLAUDE.md](CLAUDE.md)** est le point d'entrée : état du projet, règles,
déroulé d'une session, recette de test, et ce qui reste à faire. Claude Code le
lit automatiquement au démarrage d'une session.
