---
name: fin-session
description: Termine le travail d'une session PoulpetteAdventure selon le git flow du projet - docs à jour, commit et push de la branche feature/<nom>, puis merge --no-ff dans staging (develop) par l'agent git-ops, sans PR. À utiliser quand le travail est prêt à être testé sur staging.
argument-hint: [nom-de-session]
---

# Terminer une session : merge de `feature/<nom>` dans `staging`

Aucune PR. Aucune revue `tech-lead` obligatoire (il n'est invoqué que si
l'utilisateur le demande). Seul **`git-ops`** touche à git.

1. **Docs dans le même changement** (dans le worktree de la session) :
   `CHANGELOG.md` (entrée sous `## [Non publié]`, datée, avec le nom de la
   branche), et `CLAUDE.md` / `ROADMAP.md` / `README.md` / `GAME_DESIGN.md` si
   l'état du projet, un nom figé ou un format de sauvegarde change
   (`SAVE_VERSION` + migration). **Ne change pas `GAME_VERSION`** : elle ne
   bouge que dans une release (skill `release`).
2. **Validation** : `npm run build` ; `node scripts/verif_textes.mjs` si des
   textes bougent ; le test de fumée Chromium qui couvre le changement
   (recette de `CLAUDE.md`, preview + Playwright dans le même conteneur) ; pour
   des assets, la capture en émulation téléphone 915×412 et l'avis visuel de
   l'utilisateur. Annonce les résultats **réels** (chiffres, échecs compris).
3. **Commit et push** : demande à `git-ops` (opération 2) de committer par
   chemins explicites puis de pousser `feature/<nom>`.
4. **Merge** : demande à `git-ops` (opération 3) : « merge `feature/<nom>` dans
   staging, build et smokes verts : <résultats> ». Il rattrape staging sur la
   feature, fait `git merge --no-ff` dans staging et pousse. Conflit de code :
   il s'arrête et te renvoie les fichiers, tu les résous puis tu le rappelles.
5. Rends à l'utilisateur : SHA du merge sur staging, fichiers touchés, ce qui
   n'est pas vérifié (téléphone réel, son…). L'utilisateur teste sur
   l'environnement staging.
6. **Fermeture** (seulement quand la session est vraiment finie ou que
   l'utilisateur le dit) : demande à `git-ops` l'opération 6 (supprimer worktree,
   branche locale et distante, déjà dans staging) et rends l'état final.

La production n'est jamais touchée ici : voir le skill `release`.
