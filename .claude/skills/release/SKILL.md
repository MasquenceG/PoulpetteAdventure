---
name: release
description: Sort une version de PoulpetteAdventure en production selon git flow - branche release/X.Y.Z depuis staging, passage de GAME_VERSION et package.json, CHANGELOG, merge --no-ff dans main, tag vX.Y.Z, back-merge dans staging, par l'agent git-ops, sans PR. Aussi pour un hotfix (hotfix/X.Y.Z depuis main). Uniquement sur ordre explicite de l'utilisateur.
argument-hint: <X.Y.Z> | hotfix <X.Y.Z>
disable-model-invocation: true
---

# Release (ou hotfix) : staging → main, tag `vX.Y.Z`

À n'exécuter que si l'utilisateur l'a demandé explicitement (« sors la 1.1.0 »).
Seul **`git-ops`** touche à git. Pas de PR. Pas de revue `tech-lead` obligatoire.

## 0. Choisir le numéro (SemVer)
Lis `git tag -l 'v*'` (le dernier tag) puis propose le numéro, que l'utilisateur
a pu imposer :
- **MAJOR** : refonte majeure ou rupture assumée du jeu ; jamais de perte de
  sauvegarde (toute évolution de `SaveData` garde sa migration).
- **MINOR** : nouveau contenu ou fonctionnalité (carte, quête, système, écran).
- **PATCH** : correctifs, retouches d'assets ou de textes sans nouveauté.
`SAVE_VERSION` est indépendante (entier incrémenté par les features) : cite sa
valeur dans le CHANGELOG de la release.

## 1. Ouvrir la branche
Demande à `git-ops` (opération 4, étape 1 ; opération 5 pour un hotfix) :
`release/X.Y.Z` depuis `origin/staging` (hotfix : `hotfix/X.Y.Z` depuis
`origin/main`), worktree `C:\Users\maxgo\source\repos\PoulpetteAdventure-release-X.Y.Z`.

## 2. Préparer la version (dans ce worktree, par un agent `senior-developer`)
- `src/game/constants.ts` : `GAME_VERSION = "X.Y.Z"`.
- `package.json` : `"version": "X.Y.Z"` (et `package-lock.json` si la version y figure).
- `CHANGELOG.md` : `## [Non publié]` devient `## [X.Y.Z] - <date>` (résumé en
  tête, `SAVE_VERSION`), puis une nouvelle section `## [Non publié]` vide.
- `CLAUDE.md` (tableau « Repère » : version, production), `README.md`,
  `ROADMAP.md` : état à jour.
- Rien d'autre : pas de nouvelle fonctionnalité sur une branche de release.
  Seuls les correctifs bloquants sont acceptés.
- `npm run build`, `node scripts/verif_textes.mjs`, smokes pertinents :
  résultats réels.

## 3. Publier
1. `git-ops` committe et pousse `release/X.Y.Z` (opération 2).
2. Il finit la release (opération 4, étapes 2 à 4) : merge `--no-ff` dans `main`,
   tag annoté `vX.Y.Z`, push de `main` et du tag, back-merge de `main` dans
   `staging`, suppression de la branche de release.
3. Vérifie ensuite en lecture seule : `origin/main` porte le tag `vX.Y.Z`,
   `GAME_VERSION` vaut `"X.Y.Z"` sur `main`, `staging` contient `main`.

## 4. Rapport
Version, SHA de `main` et du tag, SHA de `staging`, résultats des tests, et
rappel que la production se redéploie automatiquement depuis `main` (le
déploiement n'est pas vérifié par ce skill).
