# Changelog

Historique des changements notables du projet, une entrée par PR mergée vers
`staging` ou `main`. Format libre inspiré de [Keep a Changelog](https://keepachangelog.com/fr/),
adapté à un projet solo : date, branche/PR, résumé.

## [Non publié]

<!-- La prochaine entrée en cours de préparation va ici, ajoutée par le skill
     end-session au moment de l'ouverture de la PR. -->

### 2026-09-02 — branche `claude/game-names-list-pug0fa`

- Renommage de trois noms figés du jeu : le monstre « Chatouilleux » devient
  « Chat » (id `chat`), le bateau « La Coquillette » devient « Le Bato »,
  l'objet « Sucrebulle » devient « Cassonade » (id `cassonade`).
- Migration de sauvegarde v5 → v6 (`SaveManager.ts`) : réécrit les anciennes
  clés `sucrebulle` (inventaire, quête du voyage, repousse des nœuds de
  récolte) vers `cassonade`.
- Documentation dans `CLAUDE.md` de la liste exhaustive des noms figés du jeu
  (PNJ, monstres, objets, cartes) avec leurs ids de code, pour éviter les
  divergences lors de futurs renommages.

### 2026-09-02 — Dégradé de la bordure des cartes

- Adoucit la bordure des cartes (Île des Guilis, Île du Dodo) : l'eau
  profonde (bloquante) touchait directement le sable, créant une limite
  brutale. Ajout de `GameMap.addShallowShoreline()` : convertit en eau peu
  profonde (praticable, ralentissante — comme la lagune de l'île du Dodo)
  toute eau profonde à 2 tuiles ou moins de la terre ; les récifs restent
  une barrière solide et ne sont jamais adoucis. L'eau profonde plus au
  large reste la vraie limite infranchissable.
- Aucun changement de `SaveData` / `SAVE_VERSION` (génération procédurale
  uniquement, pas de format de sauvegarde touché).

### 2026-09-02

- Ajout de la convention de session dans `CLAUDE.md` (branche dédiée par
  session, PR obligatoire vers `staging` en fin de session).
- Ajout du skill `end-session` : checklist de clôture propre d'une session
  (doc à jour, `CHANGELOG.md`, build, PR, archivage).
- Ajout de ce `CHANGELOG.md`.
- Merge de `staging` (clôture de l'Alpha) dans la branche de session ; fusion
  de la section « Déroulé d'une session » de `CLAUDE.md` avec la nouvelle
  convention (PR obligatoire vers `staging`, plus de merge direct).
