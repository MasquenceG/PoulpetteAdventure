# Les textes du jeu — guide pour les réécrire

Tous les textes que le jeu affiche (dialogues des personnages, pensées de
Poulpette, petits messages en haut de l'écran, noms des lieux, des objets et
des monstres, journal de quêtes, carte du monde) sont dans ce dossier,
**un fichier par carte**. Le reste du code ne contient plus aucune phrase :
réécrire un texte ne demande jamais de toucher à autre chose qu'un fichier d'ici.

## Où trouver quoi

| Je cherche… | Fichier |
| --- | --- |
| Île des Guilis, maison de Poulpette, Grosse Marmotte, Le Bato, la photo | `guilis.ts` |
| Île du Dodo, Petite chouette qui chante | `dodo.ts` |
| Normandie : appartement, ESIGELEC, Geoffrey, Yoann, Dédé, vaches, bus | `normandie.ts` |
| Luxembourg-Ville : Clausen, Charel, Appartement miteux, Petit-Choupisson, Gare | `luxembourg.ts` |
| DLR (Allemagne) : Christof, labo, AirBnb humide, décors à toucher | `dlr.ts` |
| Audun-le-Tiche : Propriétaire, boîtes aux lettres, lettre, Carrefour | `audun.ts` |
| Port de Sóller : Serveuse, paëlla, Bébé-Poulpette (chambre 44) | `soller.ts` |
| Est de la Moselle : maison, voitures, scène finale, écran « Fin » | `moselle.ts` |
| Titre et étapes de chaque quête (onglet « Quêtes » du Sac) | `quetes.ts` |
| Nom des objets du Sac | `objets.ts` |
| Nom des monstres et petit cri quand on en chatouille un | `monstres.ts` |
| Écran de la carte du monde (fiche de chaque destination) | `carteMonde.ts` |
| Messages communs : onglets du Sac, niveau, réglages, « toucher pour continuer »… | `interface.ts` |

`index.ts` ne fait que rassembler tous les fichiers : on n'y touche pas.

## Comment un fichier est rangé

Chaque fichier commence par un en-tête qui dit **quelle carte** il couvre, puis
est découpé en grandes parties séparées par des barres `// ####…` :

1. **NOMS DES LIEUX ET DES PERSONNAGES** : nom de la carte (affiché en grand à
   la première arrivée), étiquettes des bâtiments, noms des PNJ (aussi le titre
   de leur boîte de dialogue).
2. **PENSÉES DE POULPETTE** : tout ce qui est raconté sans que personne ne lui
   réponde (arrivée sur une carte, objet trouvé, décor touché, la photo…).
3. **PERSONNAGES** (ou le nom du PNJ) : les dialogues, dans l'ordre de l'histoire,
   par personnage (`// === Grosse Marmotte ===`).
4. **BANDEAUX D'INDICE** : les petites phrases qui s'affichent en haut de
   l'écran (« Nouvelle quête… », « Direction : … »).

Au-dessus de chaque texte, un commentaire d'une ligne (`/** Quand : … */`)
dit **qui parle, quand ça se déclenche** (étape de quête, première fois,
répétition…). Les variantes d'un même personnage (première fois, répétition,
après la quête) sont côte à côte.

## Modifier une réplique

Un dialogue est une liste de répliques entre guillemets doubles, séparées par
des virgules. L'ordre de la liste est l'ordre d'affichage : à chaque tap, la
réplique suivante apparaît.

```ts
/** Quand : la quête est en cours, Poulpette n'a pas encore fini de récolter. */
export const MARMOTTE_VOYAGE_PROGRESS = [
  "Alors, cette cassonade ? Mon four ronronne déjà d'impatience !",
  "Le Bato t'attend au ponton. Il adore la traversée !"
];
```

- **Changer une réplique** : modifier le texte entre les guillemets.
- **Ajouter une réplique** : ajouter une ligne, avec une virgule à la fin de la
  ligne précédente (la dernière ligne n'a pas de virgule).
- **Supprimer une réplique** : supprimer sa ligne (et la virgule de la
  précédente si c'était la dernière). Une liste ne doit jamais être vide.
- **Un guillemet droit `"` dans une réplique** : l'écrire `\"`, ou mieux
  utiliser les guillemets français `« ... »` comme dans tout le jeu.

## Règles à respecter

- **120 caractères au maximum par réplique** (espaces compris). Au-delà, le
  texte devient pénible à lire sur téléphone. Le contrôle ci-dessous refuse les
  nouvelles répliques trop longues (quatre phrases plus anciennes dépassent un
  peu, il est bienvenu de les raccourcir).
- **Garder le style typographique du jeu** : apostrophe droite `'`, guillemets
  français `« ... »` avec une espace à l'intérieur, points de suspension `…`
  (ou `...` comme dans la phrase d'origine), tiret `—`. Ne pas mélanger.
- **Ne jamais toucher à ce qui n'est pas entre guillemets** : les noms en
  MAJUSCULES (`MARMOTTE_INTRO`…), les clés (`vitrine:`, `captur:`…), les
  accolades, les virgules, le mot `export const`. Le jeu retrouve ses textes par
  ces noms. Un nom changé = un jeu cassé.
- **Textes à trous** (fonctions comme `hintCatsKilled(kills, target)`) : on
  modifie la phrase, mais les `${…}` restent tels quels, ils sont remplacés par
  les nombres ou les noms du moment.
- **Les identifiants techniques ne sont pas ici** (clés de sauvegarde comme
  `firstTime("…")`, ids des PNJ, des cartes et des objets) : ils vivent dans le
  code, ne les cherche pas ici et ne les copie jamais dans un texte. Seuls les
  clés des tableaux de textes (`vitrine:`, `captur:`, `kehrbot:`…) sont des
  identifiants à garder tels quels.
- **Dialogues de la Moselle (fin)** : ils sont copiés mot pour mot de
  `GAME_DESIGN.md` (le test `smoke_moselle.mjs` le vérifie). Les changer ici, c'est
  aussi les changer là-bas.
- **Textes validés** : tous les textes actuels ont été validés par l'utilisateur
  le 17/10/2026 ; plus aucun texte n'est provisoire.

## Ce qui n'est pas dans ce dossier (volontairement)

- Les **étiquettes de repère des décors « placeholder »** (« lit », « établi »,
  « boîtes aux lettres »…) dans `Game.ts` : elles ne s'affichent que quand une
  carte n'est pas encore peinte, c'est un outil pour le dessinateur.
- La **page `/debug`** et ses libellés (outil de développement), le compteur de
  FPS et la mention « triches actives ».

## Vérifier qu'on n'a rien cassé

Aucun programme n'est installé sur la machine : tout passe par Docker, en une
ligne, depuis la racine du dépôt.

- Contrôle des textes (longueur des répliques, aucune phrase oubliée dans le
  code) :

  `docker run --rm -v "${PWD}:/app" -w /app node:20-slim node scripts/verif_textes.mjs`

- Le jeu compile encore (une faute de frappe dans un nom de constante ou une
  virgule manquante se voit ici) :

  `docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npm ci --silent && npm run build"`

- Voir le résultat à l'écran (puis ouvrir http://localhost:5173, et la page
  `/debug` pour sauter directement à la scène à vérifier) :

  `docker run --rm -p 5173:5173 -v "${PWD}:/app" -w /app node:20-slim sh -c "npm ci --silent && npm run dev -- --host"`

Pour les scènes qui comptent (fin du jeu, Moselle, DLR, Audun/Sóller…), les
tests de fumée `scripts/smoke_*.mjs` jouent les dialogues et vérifient leur texte
(recette dans l'en-tête de chaque script, voir aussi `CLAUDE.md`).
