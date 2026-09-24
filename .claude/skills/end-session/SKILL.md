---
name: end-session
description: Termine proprement une session Claude Code sur PoulpetteAdventure — met à jour la documentation, pousse la branche de travail, ouvre une PR vers staging avec des notes pour les prochaines sessions, puis archive la session. Uniquement sur demande explicite de l'utilisateur (il dit "terminer", "clore", "wrap up" la session, ou tape /end-session) — ne jamais l'invoquer de sa propre initiative.
---

# End Session — PoulpetteAdventure

⚠️ **Ce skill ne s'invoque jamais tout seul.** Même quand toutes les conditions
semblent réunies (travail terminé, build vert, PR prête), une session n'a pas
le droit d'appeler `end-session` de sa propre initiative : il faut attendre que
l'utilisateur le demande explicitement. Si le travail est fini avant que
l'utilisateur ne demande de clore, dis-le et attends — ne lance pas la
checklist ci-dessous sans instruction claire.

Objectif : ne jamais laisser une session se terminer avec du travail perdu, non
documenté ou non poussé. Ce skill s'exécute en fin de session, sur la branche de
travail créée en début de session (voir la convention dans `CLAUDE.md`).

Suis les étapes dans l'ordre. Si une étape échoue, corrige avant de continuer —
ne saute jamais une étape pour aller plus vite.

## 1. État des lieux

- `git status` — repérer tout ce qui est non commité, y compris les fichiers non
  suivis. Ne rien laisser derrière : commit ce qui doit l'être, supprime les
  fichiers de scratch/debug qui n'ont rien à faire dans le repo.
- `git diff` (staged + unstaged) — relire une dernière fois les changements.
  Vérifier qu'aucun secret, token ou clé ne traîne (voir `github-init.md` : le
  jeton Azure ne doit **jamais** apparaître dans un fichier commité).
- Vérifier qu'on n'est pas sur `main` ou `staging`. Si c'est le cas, s'arrêter et
  prévenir l'utilisateur — ne jamais committer directement dessus.

## 2. Vérifications de qualité

- `npm run build` (typecheck + build Vite) — **doit passer**. C'est non
  négociable avant toute PR (règle du projet).
- Si des assets ont été touchés (`public/assets/`) : le test de fumée décrit dans
  `assets-local-creation/README.md`, et l'entrée de provenance dans `assets.json`.
- Repasser rapidement sur les règles du projet (`CLAUDE.md`) et vérifier qu'aucune
  n'a été enfreinte par inadvertance, en particulier :
  - placeholders géométriques uniquement en pre-Alpha/Alpha (pas d'assets sans
    entrée dans `assets.json`) ;
  - tout changement de `SaveData` (`src/game/save/SaveManager.ts`) a bien
    incrémenté `SAVE_VERSION` et ajouté une migration dans `MIGRATIONS` ;
  - aucun appel réseau ajouté au runtime du jeu, aucun son chargé depuis un
    fichier (tout est synthétisé en WebAudio) ;
  - pas d'allocations ajoutées dans la boucle de rendu.
- Chercher les oublis de debug : `console.log` de complaisance, code commenté
  mort, `TODO` non intentionnels.

## 3. Mettre à jour la documentation

C'est l'étape la plus importante : une future session (ou l'utilisateur) doit
pouvoir reprendre le travail sans avoir à relire tout le code.

- **`CLAUDE.md`** : si l'architecture a changé (nouveau fichier/module notable
  dans `src/game/`), mettre à jour la section « Architecture ». Si une nouvelle
  règle de projet a émergé pendant la session, l'ajouter à « Règles du projet ».
- **`ROADMAP.md`** : cocher/mettre à jour ce qui a avancé, ajouter ce qui a été
  découvert comme nécessaire mais pas encore fait.
- **`README.md`** : si des commandes, prérequis ou instructions de setup ont
  changé.
- **`assets-local-creation/README.md`** : si le workflow des assets a changé ou
  qu'une leçon a été apprise ; **`C:\Users\maxgo\source\claude-code\pixel-art\CLAUDE.md`**
  si la pile Docker du générateur elle-même a changé.
- Ne pas dupliquer l'information : un seul endroit de vérité par sujet, avec un
  renvoi si besoin depuis les autres fichiers.
- Ne rien laisser uniquement « dans la tête » de la session : toute décision de
  design/archi prise en cours de route, tout compromis, toute limitation connue
  doit finir dans un `.md` ou dans la description de la PR (étape 5).
- **`CHANGELOG.md`** : ajouter une entrée sous `## [Non publié]` résumant les
  changements de la session (ce qui a été ajouté/changé/corrigé), datée du jour.
  Une entrée par PR, écrite pour quelqu'un qui ne lira pas le diff.

## 4. Solliciter une revue si pertinent

- Pour des changements de code non triviaux, envisager de passer par l'agent
  `tech-lead` (revue de code/PR) avant d'ouvrir la PR, conformément à
  `CLAUDE.md`. Corriger ce qui doit l'être.

## 5. Pousser et ouvrir la PR

- S'assurer que la branche locale est à jour par rapport à `origin/staging`
  (fetch + merge si besoin) pour éviter un conflit évitable.
- `git push -u origin <branche-de-travail>`.
- Créer une pull request **vers `staging`** (jamais directement vers `main` —
  voir règle de déploiement dans `CLAUDE.md`). Utiliser le template de PR du
  repo s'il existe.
- La description de la PR doit inclure, en plus du résumé des changements, une
  section **« Notes pour la prochaine session »** : ce qui reste à faire, les
  questions ouvertes, les décisions prises et pourquoi, tout ce qui pourrait
  faire perdre du temps à une session qui reprend le travail à froid.
- Ne jamais merger sa propre PR. La suppression de la branche après merge est
  gérée par le réglage GitHub « Automatically delete head branches » — si ce
  réglage n'est pas encore activé sur le repo, le signaler à l'utilisateur plutôt
  que de supprimer la branche manuellement.

## 6. Archiver la session

- Une fois la PR ouverte avec succès (et seulement à ce moment-là), archiver la
  session en cours via l'outil d'archivage de session (Claude Code Remote), si
  disponible dans l'environnement d'exécution.
- Si quelque chose bloque (build cassé, conflit non résolu, question sans
  réponse qui empêche de conclure), **ne pas archiver** : décrire clairement le
  blocage à l'utilisateur et attendre son retour.

## Rappels

- Une session ne se termine jamais avec des changements non poussés.
- Une session ne se termine jamais avec une information importante seulement
  dans la conversation et nulle part dans le repo.
- En cas de doute sur une étape (documentation à jour incertaine, revue
  nécessaire ou non, etc.), mieux vaut être trop complet que pas assez : le coût
  d'une session suivante qui redécouvre un problème déjà connu est plus élevé
  que celui d'une ligne de documentation en trop.
