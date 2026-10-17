---
name: nouvelle-session
description: Ouvre une session de travail sur PoulpetteAdventure selon le git flow du projet (worktree + branche feature/<nom> depuis staging, via l'agent git-ops). À utiliser en tout début de session, avant d'écrire du code ou de dessiner un asset.
argument-hint: <nom-court-de-session>
---

# Ouvrir une session (git flow, sans PR)

Une session = **un worktree** = **une branche `feature/<nom>`** depuis `staging`
(= develop), pour toute sa durée. Seul l'agent **`git-ops`** touche à git.

1. Choisis un `<nom>` court en minuscules avec tirets (ex. `ecran-titre`,
   `glacier-sprites`) : l'argument du skill, sinon déduis-le de la demande.
2. Appelle l'agent `git-ops` (outil Agent, `subagent_type: git-ops`) avec :
   « Ouvre une session (opération 1) nommée `<nom>` : branche `feature/<nom>`,
   worktree `C:\Users\maxgo\source\repos\PoulpetteAdventure-<nom>` depuis
   origin/staging. Rends le chemin et le SHA. »
3. Retiens le **chemin du worktree** : c'est le seul endroit où écrire (code,
   assets, tests, builds Docker). Donne-le explicitement, avec la consigne
   « n'écris jamais dans C:\Users\maxgo\source\repos\PoulpetteAdventure et ne
   lance aucune commande git qui modifie l'état », à **chaque** agent que tu
   lances (senior-developer, pixel-artist, tech-lead, etc.) et aux sessions
   pairs.
4. Annonce à l'utilisateur : nom de la session, branche, chemin, SHA de départ.

Rappels : pas de PR ; pas de commit direct sur `main`/`staging` ; le dossier
principal reste sur `staging`, propre. Pour terminer : skill `fin-session`.
