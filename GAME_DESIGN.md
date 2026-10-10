# 🐙 Game design — Poulpette Adventure

Document de référence canonique pour tout ce qui touche à l'histoire, aux
personnages, aux lieux, aux objets et aux quêtes de PoulpetteAdventure. Il
fait pendant à `CLAUDE.md` (guide technique/process) et à `ROADMAP.md`
(planning) : **CLAUDE.md dit comment on travaille, ROADMAP.md dit dans quel
ordre, GAME_DESIGN.md dit ce qu'on raconte et à qui**.

Toute session (Claude ou humaine) qui invente un nom de personnage, de lieu,
de monstre ou d'objet doit d'abord vérifier la section **Noms figés** en bas
de ce fichier, et l'enrichir dès qu'un nom se fige. Ce document est construit
à partir du code réel (`src/game/`), des dialogues qui y sont écrits et de
l'historique consigné dans `CLAUDE.md`/`ROADMAP.md` : il ne fabule pas
au-delà de ce que ces sources établissent déjà. Les zones encore ouvertes
sont signalées explicitement comme telles plutôt que comblées d'office.

Les textes affichés par le jeu (dialogues, pensées de Poulpette, indices,
noms de lieux/objets/monstres, quêtes) sont tous rangés par carte dans
`src/game/text/` (guide : `src/game/text/LISEZ-MOI.md`), jamais dans le code
de jeu.

État de référence : Alpha terminée et en production, itération en cours
**Beta 1 — les vrais assets** (`GAME_VERSION` `0.4.0-beta1`). Voir
`ROADMAP.md` pour le détail des itérations.

---

## 1. Histoire et univers

### Pitch

Poulpette est une petite pieuvre blanche qui vit sur l'**île des Guilis**,
au milieu d'une mer semée d'îles : **la Mer des Bulles**. Le jeu suit son
quotidien d'exploratrice débutante : elle rend service aux habitants de son
île (les **Guilis**), apprend à se défendre, répare et agrandit sa maison,
puis prend Le Bato pour découvrir les îles voisines et aider leurs habitants
à leur tour.

Le but ultime de Poulpette, sous ce quotidien, est de retrouver
**chatChoux** et **Choupisson** — deux humains, un couple, ses ami·es qu'elle a perdu·es de vue. Ce
n'est volontairement pas appuyé dans les quêtes actuelles (c'est un fil de
fond, pas un objectif affiché dès le départ) : la Grosse Marmotte le révèle
seulement une fois les quêtes de l'île des Guilis et de l'île du Dodo
terminées. À partir de là, le principe de design pour la suite du jeu est
à la façon d'un Mario (Peach toujours « dans un autre château ») : à la fin
de chaque nouvelle carte, un PNJ annonce à Poulpette qu'elle a raté chatChoux
et Choupisson de peu, repartis vers une autre île — le prétexte narratif qui
motive chaque nouvelle traversée. chatChoux et Choupisson eux-mêmes ne sont
vus par le joueur qu'à la toute fin du jeu, jamais avant.

### Ton

Mignon, accessible, familial — pas de danger réel ni de mort à l'écran :
les monstres sont « chatouillés », pas tués (voir plus bas), et les PNJ
parlent d'un ton chaleureux, jamais menaçant. Les dialogues jouent sur
l'onomatopée et la tendresse (« petite bulle », « hou-hou »).

### Ce qui est établi

- Poulpette vit déjà sur l'île des Guilis au début du jeu : ce n'est pas une
  arrivante, l'île est chez elle (sa maison y est, avec un lit et un établi).
- Les **Guilis** sont le peuple/l'espèce qui habite l'île des Guilis ; la
  **Grosse Marmotte** en est l'habitante que l'on rencontre (boulangère).
- Les **Chats** embêtent la plage de l'île des Guilis et il faut les
  chatouiller pour que ça cesse — c'est le conflit qui ouvre le jeu
  (quête « Bienvenue chez les Guilis »).
- La **Fête des Bulles** est un évènement à venir sur l'île des Guilis, dont
  l'organisation motive toute la deuxième quête : la Grosse Marmotte veut
  cuisiner des beignets pour la fête mais n'a plus de cassonade, ce qui pousse
  Poulpette à prendre Le Bato pour l'île du Dodo.
- L'île du Dodo est habitée par la **Petite chouette qui chante**, qui
  chante pour endormir l'île (d'où son nom) et cultive un jardin de
  cassonade.
- Le monde s'appelle **la Mer des Bulles** et se parcourt via une carte du
  monde (marqueurs d'îles tapables) et Le Bato, qui fait la traversée
  gratuitement dans les deux sens.
- Le but ultime de Poulpette est de retrouver **chatChoux** (une femme) et
  **Choupisson** (un homme), deux **humains** en couple. Le déclic ne vient pas d'un aveu spontané de
  la Grosse Marmotte, mais d'un objet très simple : une photo, déjà accrochée
  au mur de la maison de Poulpette, où on la voit avec chatChoux et
  Choupisson. Une fois les quêtes actuelles terminées (« Bienvenue chez les
  Guilis » puis « Cap sur l'île du Dodo »), la Grosse Marmotte dit
  simplement qu'elle aime bien cette photo et que Poulpette devrait aller la
  regarder — sans rien révéler elle-même. C'est en retapant la photo que
  Poulpette se souvient qu'elle n'a pas vu ses deux ami·es depuis longtemps :
  ce souvenir, pas un dialogue de la Marmotte, est ce qui déclenche la suite.
  Poulpette retourne alors voir la Grosse Marmotte, qui lui apprend qu'elle
  les a vus pour la dernière fois en Normandie, dans leur appartement, et
  débloque Le Bato vers cette destination.
- Le mécanisme narratif prévu pour enchaîner les futures cartes : à chaque
  fin d'île, un PNJ annonce à Poulpette qu'elle a raté chatChoux et
  Choupisson de peu — ils viennent de repartir vers une autre île. On ne les
  voit jamais avant la toute fin du jeu.
- **DLR (Allemagne)**, cinquième carte — **écrite et implémentée (placeholders)** (version
  de l'utilisateur dans `brouillon-histoire.md`). Poulpette y arrive en bus
  depuis la Gare centrale de Luxembourg-Ville, sur la piste lâchée par
  Petit-Choupisson. C'est un grand centre de recherche allemand (béton,
  espaces verts, une route pour les voitures à l'ouest) dont un seul
  bâtiment est ouvert : le **Laboratoire mécatronique**, où travaille
  **Christof**, l'ancien chef de stage de chatChoux. Il parle anglais (des
  phrases courtes et claires : la barrière de langue vient de Poulpette,
  pas de lui) et n'aide Poulpette qu'à condition qu'elle règle « le souci
  de Kehrbot et de Chariot fou », deux petits robots de labo qui
  s'emballent. Une fois le site nettoyé, il lui apprend que
  **Anaelle** — le nom sous lequel il connaît chatChoux, sa stagiaire — a
  fini son stage et est repartie avec Choupisson à **Audun-le-Tiche**, tout
  près du Luxembourg : c'était donc ça, la fin de phrase que Poulpette
  avait coupée à Petit-Choupisson. Encore un « raté de peu », et le bus
  repart, direction Audun-le-Tiche. À côté, un **AirBnb humide** (la
  location de chatChoux pendant son stage) garde un objet légendaire : un
  **PC avec Minecraft**.
- **Audun-le-Tiche**, sixième carte — **écrite et implémentée
  (placeholders)** (version de l'utilisateur dans `brouillon-histoire.md`).
  Poulpette y arrive en bus depuis DLR. C'est une ville-village ancienne,
  d'après l'ère minière, où il ne fait pas beau : **Poulpette ne s'y sent
  pas bien du tout**, mais garde son courage et cherche. Elle entre dans le
  **Dernier appartement** pour y trouver le **Propriétaire**. Elle lui décrit
  chatChoux et Choupisson ; il répond qu'ils viennent de rendre
  l'appartement et ne sont plus là — encore un « raté de peu ». Il lui
  donne alors la **clé de la boîte aux lettres** de l'immeuble. Dans la
  boîte, Poulpette trouve une **lettre de demande de satisfaction de l'hôtel
  5 étoiles de Port de Sóller, à Majorque**, adressée à chatChoux et
  Choupisson : elle comprend qu'elle doit aller à **Majorque** (voir
  section 6). Elle retourne au bus, où **Majorque est directement proposé**
  (le bus va à Majorque, fondu simple). À côté, un
  **Carrefour** (le magasin) garde un objet légendaire : un **plant de tomate
  cerise**.
- **Port de Sóller** (Majorque), septième carte — **écrite et implémentée
  (placeholders)**. Poulpette y arrive : il fait super beau
  et la baie du port est superbe (contraste voulu avec Audun-le-Tiche). Dans
  le **Restaurant de paëlla**, une **paëlla de poulet** (objet légendaire)
  fume sur une table ; une serveuse s'écrie « Oh, mon prochain repas ! Viens
  là, dans mon assiette ! » et Poulpette, effrayée, s'enfuit en courant (gag
  de pieuvre qui se méfie des restaurants, sans danger réel). Dans l'**Hôtel 5 étoiles** (belle
  entrée avec réception, canapé, bar…), une porte mène à la **chambre 44** :
  Poulpette y retrouve **Bébé-Poulpette**, sa **petite sœur** (une petite
  poulpette orange). Joyeuses retrouvailles, puis Bébé-Poulpette apprend à
  Poulpette que chatChoux et Choupisson ont **quitté l'île avant elle**
  et sont rentrés dans l'est de la Moselle frontalière ! Tout (hôtel,
  chambre 44, restaurant) est ouvert dès l'arrivée, sauf l'hôtel, qui ne s'ouvre qu'avec la paëlla (sans message). Elle propose de rentrer ensemble ;
  Poulpette dit oui, et les deux sœurs voyagent **directement (fondu)** vers
  la dernière carte. Bébé-Poulpette n'apparaît plus dans la chambre 44 si
  Poulpette y retourne.
- **Est de la Moselle frontalière**, huitième et **dernière carte** —
  **écrite et implémentée (placeholders)** (version de l'utilisateur dans
  `brouillon-histoire.md`, intégrée le 03/10/2026). C'est la **fin du jeu** :
  le mécanisme « raté de peu » se referme. Poulpette et Bébé-Poulpette
  arrivent par fondu dans un pays **beau et verdoyant** (herbe, rivière qui
  passe, magnifiques maisons, ambiance « jardin d'Éden »), sans aucun
  monstre. Elles vont à la **maison de chatChoux et Choupisson**, une très
  grande maison dont chaque pièce est visitable (salon, jardin, couloir de
  l'étage, chambre des deux, chambre de Poulpette, deuxième chambre, bureau,
  salle de bain). Devant la maison, deux voitures : une **Renault Captur
  grise** et une **Peugeot 208 anthracite**. **Bébé-Poulpette** attend dans la chambre de
  chatChoux et Choupisson et dit à Poulpette qu'elle espère qu'elle va rester
  longtemps. **Petit-Choupisson** est dans la deuxième chambre : il a donc
  disparu de Belval. **chatChoux et Choupisson** sont dans le salon, super
  contents de voir Poulpette ; ils racontent leurs aventures de jeunesse et
  disent qu'ils sont **enfin heureux dans leur foyer**. Après cette
  discussion, le jeu se termine sur un écran **« Fin »** (détail en
  section 4 et 6) ; une **cinématique de fin** est prévue dans une **v2**
  (hors périmètre actuel). Une fois la fin vue, un **arrêt de bus** de la
  carte devient actif : Poulpette peut repartir et finir ce qui reste
  (décision de l'utilisateur). La chambre de Poulpette, « aux couleurs de la mer », est
  une chambre d'ami (*lecture du narrative-designer, à confirmer : ils lui
  ont gardé une place*).
- **Nuance sur le mécanisme « raté de peu »** : à Audun-le-Tiche c'est
  encore un raté (ils ont rendu l'appartement), à Port de Sóller c'est un
  raté **qui s'inverse** — ils sont rentrés, et c'est Bébé-Poulpette qui
  ouvre la route vers le final. Le mécanisme se referme sur la dernière
  carte : pour la première fois, chatChoux et Choupisson sont là, dans le
  salon, et ne repartent pas.

### Ce qui reste à inventer

- L'origine de Poulpette (famille, pourquoi une pieuvre vit sur une île) —
  non traité : le jeu commence in medias res sur l'île des Guilis. ⚠️ **Le
  brouillon introduit désormais une petite sœur, Bébé-Poulpette** (Port de
  Sóller) : on sait donc que Poulpette a une famille, mais pas pourquoi sa
  sœur est seule dans un hôtel 5 étoiles de Majorque ni pourquoi elle n'a
  jamais été mentionnée avant. À éclaircir (voir points ouverts, section 4,
  Port de Sóller) ; pour l'instant, ne pas l'expliquer plus que le brouillon.
- Le déroulement et la signification de la Fête des Bulles elle-même (qui y
  participe, ce qui s'y passe) — seule sa préparation (la cassonade) est
  jouée pour l'instant.
- L'enjeu à long terme est désormais établi (retrouver chatChoux et
  Choupisson, voir ci-dessus), mais il n'y a toujours ni méchant ni menace
  globale : les Chats et Crabes restent des nuisances locales, pas des
  ennemis narratifs, et rien n'indique que chatChoux ou Choupisson soient en
  danger — juste que Poulpette les cherche.
- Le reste de la Mer des Bulles au-delà des deux îles actuelles : la carte du
  monde est prête à accueillir de nouvelles destinations (voir Itération 4
  dans `ROADMAP.md`), mais rien n'est encore nommé ou écrit pour elles — sauf
  la direction prise après l'île du Dodo (Normandie, voir ci-dessous), dont
  la côte nord donne justement sur la Mer des Bulles (voir section 4) :
  Normandie en est une destination comme une autre, atteignable au Bato.
- Ce qu'il y a « après » l'île du Dodo dans l'histoire de Poulpette : la
  destination est désormais posée — **Normandie** (voir section 4) est la
  troisième carte, où Poulpette arrive en suivant la piste de chatChoux et
  Choupisson, au Bato comme pour l'île du Dodo. Le déroulé jusqu'à son
  arrivée au **Premier appartement** — l'ancien appartement de chatChoux et
  Choupisson, désormais vide, avec une note qui pousse Poulpette vers
  l'ESIGELEC — est écrit en section 6. **Implémenté** : dans le Hall d'entrée
  d'ESIGELEC, Poulpette rencontre **Geoffrey**, qui lui apprend que chatChoux
  et Choupisson viennent tout juste de finir leurs études et ne sont donc
  plus là — encore un « raté de peu ». Ce tronçon de la quête se termine sur
  cette révélation. **Implémenté** aussi : la Boucherie de Yoann, débloquée
  par ce même DST de math, avec une scène similaire chez **Yoann** (voir
  section 6). La suite se passe au **Rotomagus** : c'est là que Poulpette
  retrouve la piste de chatChoux et Choupisson, une fois la terrine de Yoann
  en poche. **Implémenté** : **Dédé**, le serveur, apprend à Poulpette que
  **Choupisson** est parti pour le Luxembourg — Dédé, lui, n'a aucune idée
  d'où est partie chatChoux, qui reste un mystère total tant que
  Petit-Choupisson ne le révèle pas à Belval (voir ci-dessous) — un bus
  apparaît alors entre le Rotomagus et l'enclos des Vaches (voir section 6).
  **Implémenté** aussi : toute la quatrième carte, **Luxembourg-Ville** (voir
  section 4), où Poulpette retrouve la trace de Choupisson (une clé, une
  note) puis rencontre **Petit-Choupisson** à Belval, qui évoque DLR —
  encore une piste, pas encore une carte (voir section 6). Ce contenu (Dédé,
  Luxembourg-Ville, Charel, Petit-Choupisson) part d'un brouillon de
  l'utilisateur (`brouillon-histoire.md`, à la racine du dépôt) ; les
  dialogues ont depuis été relus et polis par le `narrative-designer` et sont
  désormais figés, au même titre que ceux de Geoffrey/Yoann.
- L'origine de chatChoux et Choupisson (qui ils sont pour Poulpette, comment
  elle les a perdus de vue) — non traitée, à inventer le moment venu. Le
  **dénouement** de fin de jeu, lui, est écrit : on les retrouve enfin chez
  eux, dans l'Est de la Moselle frontalière (voir ci-dessus et sections 4 et
  6). Leurs « aventures de jeunesse » racontées dans la scène finale sont
  **écrites et validées par l'utilisateur** (section 6 ; passe de relecture
  possible après le déploiement en staging).
- La suite du jeu : toutes les cartes jusqu'à **Port de Sóller** sont écrites
  **et implémentées (placeholders)**. L'**Est de la Moselle frontalière** (la
  maison de chatChoux et Choupisson, fin du jeu) est **écrit et implémenté
  (placeholders)** : l'ancien écran provisoire (`FIN_PROVISOIRE`) a laissé la
  place à la vraie fin (écran « Fin », section 6). Après l'écran,
  Poulpette reste dans le salon, libre de ses mouvements, et peut reprendre
  le bus pour revenir finir légendaires et monstres. Ce que devient
  l'histoire **au-delà** (suite, cinématique v2) n'est pas défini.

---

## 2. Personnages

### PNJ

| Nom | Carte | Rôle | Description |
| --- | --- | --- | --- |
| **Grosse Marmotte** | Île des Guilis (devant/près de la maison de Poulpette) | Donneuse de quêtes du hub ; boulangère de l'île | Placeholder marron. Voix de boulangère enjouée. Lance la quête tutoriel (chatouiller 3 Chats) puis la quête du voyage vers l'île du Dodo (chercher de la cassonade pour la Fête des Bulles). Reste la donneuse/receveuse de quête même une fois toutes ses quêtes terminées (dialogue de remerciement en boucle). |
| **Petite chouette qui chante** | Île du Dodo | PNJ de destination ; jardinière | Placeholder rose. Chante pour endormir l'île (« hou-hou »). Accueille Poulpette à son arrivée, indique le jardin de cassonade au nord-est, puis réceptionne la cassonade récoltée et donne des beignets pour la route. |
| **Geoffrey** | Normandie (Hall d'entrée d'ESIGELEC, `esigelecHall`) | PNJ de l'arc d'arrivée en Normandie ; ami de chatChoux et Choupisson | Un humain, cheveux foncés, assez grand. **Ami de chatChoux et Choupisson** — ce qui explique qu'il soit en mesure de confirmer à Poulpette qu'ils sont passés par l'ESIGELEC et repartis (encore un « raté de peu », voir section 1). **Implémenté** (`Game.ts::populateEsigelecHall`/`talkToGeoffrey`) : posé dans le coin salon du Hall d'entrée, mais seulement une fois que Poulpette a lu la note sur la table du Premier appartement (`capNormandie.step >= 3`) — avant ça, personne dans la pièce. Son dialogue (5 répliques) révèle que chatChoux et Choupisson viennent tout juste de finir leurs études à l'ESIGELEC et ne sont donc plus là ; ça passe `capNormandie.step` à 4 et clôt ce tronçon de la quête. Répété ensuite, il n'a plus qu'une réplique de regret. Placeholder marron foncé, yeux beige clair. Aucune autre fonction : ne pas lui inventer de quête ou de commerce sans que l'utilisateur ne le précise. |
| **Yoann** | Normandie (Boucherie de Yoann, sud-ouest, intérieur `boucherie`) | Tenancier de la Boucherie de Yoann ; ami de chatChoux et Choupisson | Un humain, chapeau melon noir, un peu enrobé. Un homme vraiment adorable. **Implémenté** (`Game.ts::populateBoucherie`/`talkToYoann`) : posé derrière l'étale, dans l'arrière-boutique (jamais accessible, Poulpette lui parle par-dessus le comptoir). La Boucherie n'est accessible qu'une fois le DST de math de chatChoux récupéré (voir section 4 et 6). Même discours que Geoffrey : Poulpette lui décrit chatChoux et Choupisson, il répond que ça fait longtemps qu'il ne les a pas vus, puis offre à Poulpette une **terrine** — objet légendaire (voir section 3). Reparlé ensuite, il s'excuse d'avoir des clients. Placeholder noir (chapeau), yeux beige clair. Aucune autre fonction : ne pas lui inventer de commerce ou de quête sans que l'utilisateur ne le précise. |
| **Vaches** | Normandie (champ au sud-est) | PNJ animaux d'ambiance, collectifs | **Implémentées** (3, `Game.ts::populateNormandie`) : errent dans leur enclos sans jamais en sortir, ne font que meuh — aucune quête, pur décor vivant. Symbole d'ambiance normande explicitement voulu par l'utilisateur. |
| **Dédé** | Normandie (Rotomagus, intérieur `rotomagus`) | Serveur du Rotomagus ; révèle la piste du Luxembourg | Un humain, serveur grand et dégingandé, gilet gris anthracite. **Implémenté** (`Game.ts::populateRotomagus`/`talkToDede`) : posé dans la salle, toujours présent une fois la porte débloquée (comme Yoann). Poulpette lui décrit chatChoux et Choupisson ; il se souvient les avoir entendus dire que c'était leur dernier repas ici en tant qu'étudiants, avant de partir à l'étranger — et qu'il a entendu **Choupisson** (et lui seul) parler du Luxembourg ; de chatChoux, aucune nouvelle, elle reste un mystère total jusqu'à Petit-Choupisson (voir plus bas). Une fois son dialogue terminé (9 répliques), un bus apparaît entre le Rotomagus et l'enclos des Vaches (`Normandie.ts::unlockBus`). Reparlé ensuite, une seule réplique de regret. Placeholder gris foncé (le gilet), yeux beige clair (mêmes teintes que Yoann). |
| **Charel** | Luxembourg-Ville (Clausen, intérieur `clausenBar`) | Barman de Clausen | Un humain, jeune barman, cheveux noirs bien coiffés. **Implémenté** (`Game.ts::populateClausenBar`/`talkToCharel`) : posé derrière le comptoir (arrière-comptoir jamais accessible, même principe que Yoann/Dédé), toujours là (Clausen est ouvert dès le début). Parle en luxembourgeois ; Poulpette ne comprend rien et le laisse tranquille — pur décor, aucune quête ni objet donné en dialogue. C'est sur une table au fond de la salle, pas par Charel, que Poulpette trouve la veste de Choupisson et la clé de l'appartement miteux (voir section 3 et 6). Placeholder noir (les cheveux), yeux beige clair. |
| **Petit-Choupisson** | Luxembourg-Ville (Belval) | Ami de Poulpette et de Choupisson, croisé en chemin | Un jeune hérisson trapu (un animal, comme la Petite chouette), ami de Poulpette et de Choupisson, piquants brun clair ébouriffés, toujours un peu pressé. **Implémenté** (`Game.ts::populateBelval`/`talkToPetitChoupisson`) : n'apparaît qu'une fois la note « Stage terminé ! » lue dans la chambre de l'Appartement miteux (`capLuxembourg.step >= 3`). Il revient de DLR (là où était chatChoux — première fois que sa destination est révélée dans le jeu) et commence à en dire plus, mais Poulpette l'interrompt, déjà décidée à partir pour l'Allemagne, et repart sans le laisser finir. Reparlé ensuite, une seule réplique amusée. Placeholder brun clair (les piquants), yeux marron foncé. **Dernière carte (à implémenter)** : on le retrouve aussi dans la **deuxième chambre** de la maison de chatChoux et Choupisson (Est de la Moselle frontalière, voir section 4) et il **disparaît de Belval** (voir section 6 pour la condition). Dialogues de la dernière carte : absents du brouillon, **écrits et validés par l'utilisateur** (section 6). |
| **Christof** | DLR (Laboratoire mécatronique, intérieur) — **implémenté (placeholders)** | Ancien chef de stage de chatChoux ; n'aide Poulpette qu'en échange d'un coup de main, puis révèle la piste d'Audun-le-Tiche | Un humain allemand, rigolo. Parle anglais, en phrases courtes et claires : la barrière de langue vient du côté de Poulpette (qui « baragouine un peu l'anglais »), jamais de lui. Posé dans le labo, près du grand bras robotique (*proposition, pas validée par l'utilisateur*). **Enchaînement (version de l'utilisateur, répliques non écrites)** : Poulpette lui demande dans un anglais approximatif (« Dou you no ife chatChoux ize ici ? ») ; il rigole — elle ne parle pas très bien anglais — et veut bien l'aider à condition qu'elle règle le souci de **Kehrbot** et de **Chariot fou**. Une fois la carte nettoyée de ces monstres, il dit qu'**Anaelle** (chatChoux, voir plus bas) était sa stagiaire, super compétente, qu'elle l'aimait bien, et qu'elle a fini son stage et est partie avec Choupisson à **Audun-le-Tiche**. Poulpette se dit que c'est sans doute ce que Petit-Choupisson voulait dire avant qu'elle le coupe. Aucune autre fonction : pas de commerce, pas de quête annexe. |
| **Propriétaire** | Audun-le-Tiche (Dernier appartement, intérieur) — **implémenté (placeholders)** | Propriétaire du Dernier appartement ; donne la clé de la boîte aux lettres, d'où vient la piste de Majorque | Un humain, un homme d'un certain âge, bourru mais attachant, gilet de laine et trousseau de clés à la ceinture. **Nom figé : « Propriétaire », sans prénom** (décision de l'utilisateur). Tic de langage : « Hmm, hmm. » en début de réplique. Poulpette lui décrit chatChoux et Choupisson ; il répond qu'ils ont rendu l'appartement, puis lui **donne la clé de la boîte aux lettres** (directement, en fin de dialogue). Il ne révèle pas lui-même Majorque : c'est la lettre de l'hôtel qui s'en charge (section 6). Après la lettre, une réplique d'encouragement en boucle. Aucune autre fonction : pas de commerce. |
| **Bébé-Poulpette** | Port de Sóller (Hôtel 5 étoiles, chambre 44) — **implémentée (placeholders)** | Petite sœur de Poulpette ; annonce la destination finale et accompagne Poulpette | Une petite poulpette **orange** (Poulpette est blanche), la **petite sœur** de Poulpette. Elles sont super contentes de se retrouver. Elle apprend à Poulpette que chatChoux et Choupisson sont rentrés un peu avant elle dans l'est de la Moselle frontalière, et propose de rentrer ensemble : fondu vers la dernière carte. N'apparaît plus dans la chambre 44 si Poulpette y retourne. Voix (validée) : très enjouée, appelle Poulpette « grande sœur », ponctue d'un « bloup ! ». Dit que chatChoux et Choupisson ont **quitté l'île avant elle**. Présente dès l'arrivée (hôtel et chambre 44 sont ouverts dès le début). **Dernière carte (à implémenter)** : elle se tient dans la **chambre de chatChoux et Choupisson** (Est de la Moselle frontalière) et dit à Poulpette, quand celle-ci lui parle, qu'elle **espère que Poulpette va rester longtemps**. Répliques absentes du brouillon, **écrites et validées par l'utilisateur** (section 6). |
| **Serveuse** *(nom du rôle)* | Port de Sóller (Restaurant de paëlla, intérieur) — **implémentée (placeholders)** | Gag du restaurant : fait fuir Poulpette | Une serveuse humaine. Devant la paëlla de poulet posée sur la table, elle s'exclame : « Oh, mon prochain repas ! Viens là, dans mon assiette ! » ; Poulpette prend peur et s'enfuit. Aucune autre fonction. Ton validé : blague de serveuse gourmande, pas une menace ; clin d'œil rassurant si Poulpette revient (section 6). |
| **chatChoux** | Est de la Moselle frontalière (maison de chatChoux et Choupisson, **grand salon**) — **à implémenter, en dernier** | Le but ultime du jeu, enfin retrouvée ; fin du jeu | Une **humaine** (une femme), en couple avec Choupisson ; Christof l'appelle « Anaelle » (voir plus bas). Dans le salon avec Choupisson, **super contente** de voir Poulpette. Avec lui, elle raconte ses aventures de jeunesse et dit qu'ils sont **enfin heureux dans leur foyer** ; la discussion se termine sur l'écran « Fin » (section 6) ; après quoi ils ont une réplique de boucle. Apparence : à dessiner d'après une **photo fournie par l'utilisateur** (voir section 4 et ROADMAP.md). Dialogues absents du brouillon, **écrits et validés par l'utilisateur** (section 6). Placeholder à choisir (couleur à définir). |
| **Choupisson** | Est de la Moselle frontalière (maison de chatChoux et Choupisson, **grand salon**) — **à implémenter, en dernier** | Le but ultime du jeu, enfin retrouvé ; fin du jeu | Un **humain** (un homme), en couple avec chatChoux. **Tête en l'air** : il a oublié sa veste et sa clé dans un bar de Clausen (voir section 3). Même scène que chatChoux (un seul échange avec le couple, les deux se tiennent côte à côte dans le salon). Apparence : à dessiner d'après la **photo de l'utilisateur**, comme chatChoux. Dialogues absents du brouillon, **écrits et validés par l'utilisateur** (section 6). |

Geoffrey, Yoann, Dédé, Charel, Christof, le Propriétaire, la Serveuse, chatChoux et Choupisson sont les PNJ **humains** du jeu — jusqu'ici les
PNJ étaient des espèces animales (Guilis, chouette, hérisson de Belval) sans lien
affiché avec le monde réel. Normandie, Luxembourg-Ville et DLR introduisent
délibérément des humains, cohérent avec leur cadre « ailleurs » plus
terre-à-terre que la Mer des Bulles (voir section 4).

### chatChoux et Choupisson

Les deux ami·es que Poulpette cherche à retrouver — le but ultime de toute
son aventure (voir section 1). **chatChoux** est une humaine (une femme), **Choupisson**
est un humain (un homme), et ils forment un couple. Ils ne sont pas des PNJ
de carte avant la dernière : **le joueur ne les voit qu'à la toute fin du
jeu**, jamais avant. D'ici là, ils n'existent que par leur absence :
Poulpette les rate toujours de peu, et un PNJ de fin de carte le lui confirme
(mécanisme décrit en section 1). Leur lien avec Poulpette (des proches ?
des compagnons de voyage perdus ?) n'est pas précisé — à inventer le moment
venu, sans anticiper dessus.

**Ce que l'Est de la Moselle frontalière ajoute (implémenté, placeholders)** :
ils apparaissent enfin, **dans le grand salon de leur maison**, côte à côte,
**super contents de voir Poulpette**. Ils lui racontent leurs **aventures de
jeunesse** et disent qu'ils sont **enfin heureux dans leur foyer**. C'est
leur seule scène : ils sont PNJ de la dernière carte uniquement, et leur
discussion avec Poulpette déclenche l'écran de fin « Fin ». Ils ont
une chambre avec un lit king size, des photos partout et une étagère à
souvenirs (celle du couple), un **bureau** où trônent le **PC fixe noir de
Choupisson** et le **PC portable gris de chatChoux**, et une **chambre
d'ami aux couleurs de la mer** pour Poulpette. Devant la maison : une
**Renault Captur grise** et une **Peugeot 208 anthracite**, décor non
tapable (voir section 4 ; le brouillon ne
dit pas laquelle est à qui). Leur **apparence** sera
dessinée **en dernier**, d'après une **photo de l'utilisateur** (consigne du
brouillon : l'agent la lui demande avant de dessiner, voir ROADMAP.md).
**Contrainte de continuité** : chatChoux et Choupisson étant des humains, ne
pas remettre de motifs de chat ou de chouette dans leur maison (les photos
de l'étagère à souvenirs et des murs montrent des humains).

**Ce que DLR ajoute (implémenté, voir section 4 et 6)** : chatChoux y a
fait son stage, sous la direction de **Christof**, qui la connaît sous le
prénom **Anaelle** (sa stagiaire, super compétente, qui l'aimait bien).
Elle a logé dans l'**AirBnb humide** pendant ce
stage, puis est repartie avec Choupisson pour Audun-le-Tiche. **Anaelle**
est le prénom de chatChoux, tel que Christof le dit : dans le jeu
et pour Poulpette, elle reste **chatChoux** (interprétation de la
version de l'utilisateur, à lui faire confirmer). Ils restent invisibles
pour le joueur.

**Ce qu'Audun-le-Tiche et Port de Sóller ajoutent (implémenté, placeholders)** :
ils ont logé dans le **Dernier appartement** d'Audun-le-Tiche, qu'ils ont
rendu juste avant l'arrivée de Poulpette ; ils sont ensuite partis à
**Majorque** (Port de Sóller), puis **rentrés dans l'est de la Moselle
frontalière**, un peu avant Bébé-Poulpette (voir section 4). Ils restent
invisibles pour le joueur jusqu'à la dernière carte.

### Monstres

| Nom (id) | Carte(s) | Comportement |
| --- | --- | --- |
| **Chat** (`chat`) | Île des Guilis | Poursuit Poulpette dès qu'elle entre dans sa portée de détection, sinon patrouille en cercle autour de son point d'origine ; contact simple, dégâts faibles, PV bas — l'ennemi d'introduction. Ne réapparaît pas une fois tué (île tutoriel). |
| **Crabe** (`crabe`) | Île des Guilis et île du Dodo | Un petit crabe orange. Chargeur télégraphié : reste immobile jusqu'à détecter Poulpette, se fige et « gonfle » 0,5 s (télégraphe visuel — ses pinces se dressent), puis charge en ligne droite à grande vitesse (dégâts doublés pendant la charge), s'arrête net sur un obstacle ou après une distance max, puis récupère avant de recommencer. Ne réapparaît pas sur l'île des Guilis (tutoriel) ; réapparaît normalement sur l'île du Dodo. |
| **Chat sauvage** (`chat_sauvage`) | Normandie (bocage à l'est/sud/ouest) | Variant plus corsé du Chat pour Normandie — même poursuite simple et lisible, stats relevées pour rester intéressant à ce stade de la partie : PV 5 (contre 3), vitesse de poursuite 65 (contre 55), détection 130 (contre 120), dégâts de contact **inchangés** (1 — le ton « pas de danger réel » ne bouge pas), xp 10 (contre 1 pour le Chat, une île tutoriel où l'XP des quêtes suffit à progresser). Réapparaît normalement (Normandie n'est pas une carte tutoriel), respawn 55 s. Même placeholder carré que le Chat (même famille visuelle). |
| **Mouette** (`mouette`) | Normandie (façade nord, bord de mer) | Monstre aérien. Vole en cercle en patrouille (ne se pose jamais, contrairement au Crabe planqué) ; à portée de détection (100), se fige et « gonfle » (télégraphe 0,5 s, même grammaire que le Crabe), puis pique en ligne droite vers Poulpette à grande vitesse (180, plus rapide que la charge du Crabe), dégâts doublés pendant le piqué, puis remonte et reprend son vol (récupération courte, 0,6 s). PV 2 (fragile, embêtante pas dangereuse), dégâts 1 hors piqué / 2 en piqué, xp 10, respawn 60 s. Placeholder triangle, blanc-gris. Pas de projectile (pool `Bubble` non réutilisée, gardée pour un futur ennemi à distance). |
| **Pigeon grand-ducal** (`pigeon`) | Luxembourg-Ville (pavé, 4 points) | Chargeur télégraphié, même grammaire que la Mouette : il picore en petit cercle au sol (patrouille 40, vitesse 40), et à portée de détection (90) gonfle son jabot 0,5 s puis donne un coup de bec en ligne droite (vitesse 170, portée max 60 px, dégâts 2 en charge / 1 au contact), puis récupère 1,0 s. PV 4, xp 12, respawn 50 s. Placeholder : cercle gris-bleu (`#7d8fa6`), collier vert-violet, pattes roses. |
| **Renert** (`renert`) | Luxembourg-Ville (3 points) | Le renard du poème luxembourgeois *De Renert*. Poursuite simple comme le Chat sauvage : il rôde en cercle de 40 px près de son point d'origine (vitesse 35), poursuit dès 150 de portée (vitesse 80, plus lent que Poulpette lancée mais tenace), contact 1 dégât. PV 7, xp 20, respawn 75 s. Placeholder : rectangle allongé roux-orangé (`#d9762b`), ventre et bout de queue crème. |
| **Kehrbot** (`kehrbot`) — **implémenté (placeholders)** | DLR (pelouses et dalles autour du Laboratoire mécatronique, **4 points** : nord-est, nord-ouest, sud, sud-est) | Aspirobot de labo qui s'est emballé. Poursuite simple (même famille que le Chat sauvage et le Renert), **lent mais tenace**. Chatouillé, il « se met en veille » avec un petit bip triste (pas de mort, pas de casse : ton du jeu). Un exemplaire démonté traîne dans la vitrine du labo. Stats à fixer à l'implémentation avec le game-master (indicatives dans `ROADMAP.md`). |
| **Chariot fou** (`chariot_fou`) — **implémenté (placeholders)** | DLR (route à l'ouest, **2 points** : l'un au nord, l'autre au sud) | Véhicule autonome de test, sans conducteur. **Chargeur télégraphié** (même machine à états que le Crabe, la Mouette et le Pigeon) : ses feux clignotent 0,5 s, puis il fonce **en ligne droite le long de la route** et freine au bout. Stats à fixer à l'implémentation avec le game-master. Façon de le « chatouiller » non précisée par l'utilisateur (voir points ouverts dans `ROADMAP.md`). |
| **Droguées** (`droguee`, nom du brouillon, **figé**) — **implémentée (placeholders)** | Audun-le-Tiche (rues et placettes) | Version de l'utilisateur : « pixel art de femme qui fume du cannabis médicinal, yeux rouges ». **Nom et concept gardés tels quels** ; description finale dans l'encadré ci-dessous. |
| **Guêpe de mirabelle** (`guepe_mirabelle`, id retenu) — **implémentée (placeholders)** | Audun-le-Tiche (autour des mirabelliers, 4 points) | Guêpe gourmande attirée par les mirabelles (clin d'œil lorrain). *(monstre aérien, même grammaire que la Mouette — vole en cercle près de son arbre, gonfle 0,5 s, pique en ligne droite, dégâts 1/2, PV 2 ; chatouillée, elle s'endort en faisant « bzzz… » et ne laisse rien, comme tous les monstres.)* Stats à fixer avec le game-master. |
| **Méduse** (`meduse`, id retenu) — **implémentée (placeholders)** | Port de Sóller (dans l'eau, à gauche de la carte) | Monstre **aquatique** : « dans l'eau » (brouillon). *(Dérive lentement dans son plan d'eau et n'en sort jamais, poursuite très lente ; contact 1 dégât ; chatouillée, elle rosit et s'éloigne en flottant. Elle reste en eau profonde : elle ne franchit pas les hauts-fonds Tile.Shallow où Poulpette peut marcher, ni ne sort jamais de son plan d'eau.)* |
| **Touriste** (`touriste`, id retenu) — **implémenté (placeholders)** | Port de Sóller (promenade pavée) | Un touriste en chapeau de paille, appareil photo en bandoulière. *(Chargeur télégraphié — il lève son appareil, « flash » de 0,5 s comme télégraphe, puis fonce pour le « meilleur angle » ; il adore la « petite pieuvre mignonne » et veut un selfie : contact = câlin-photo, 1 dégât, jamais méchant. Chatouillé, il éclate de rire et repart bronzer.)* Stats à fixer avec le game-master. |

> **Les Droguées d'Audun-le-Tiche — description finale (nom et concept du
> brouillon gardés, décision de l'utilisateur ; la reformulation « Rêveuses »
> est rejetée).** Des femmes du coin, **pixel art de femme qui fume du
> cannabis médicinal, yeux rouges**, comme l'écrit le brouillon : un petit
> manteau d'automne, une cigarette roulée qui fume, de **petites volutes de
> fumée verte et rose** autour d'elles, et surtout les **yeux rouges** et un
> sourire détendu. Traitement léger, cartoon : on joue la douceur et la
> lenteur, jamais l'excès (pas de seringue, pas de produit détaillé, aucun
> effet de chute ou de malaise). Elles ne sont pas méchantes, juste
> complètement ailleurs.
> **Comportement** : errent lentement en boucle près de leur point d'origine ;
> le contact avec leur nuage de fumée = 1 dégât et léger ralentissement
> (valeurs à fixer avec le game-master). Chatouillées, elles s'insulte
> (« Ech sinn e Stéck Dreck ») et rentrent chez elles. Aucun
> butin. Placeholder : cercle beige avec yeux rouges et volutes
> vert-rose.

**Est de la Moselle frontalière : aucun monstre** (décision de l'utilisateur,
carte de fin « jardin d'Éden »). Pas de `MOSELLE_MONSTER_SPAWNS` à créer ;
Poulpette y marche en paix.

Les monstres ne laissent aucun butin (l'objet Coquillage a été retiré du jeu).

✅ **Pigeon grand-ducal et Renert (Luxembourg-Ville) sont implémentés** :
`LUXEMBOURG_MONSTER_SPAWNS` dans `src/game/world/LuxembourgVille.ts` (4
pigeons en (17,32), (19,37), (29,27), (32,37) ; 3 renards en (19,27), (34,33),
(54,16), en tuiles). Chaque point est vérifié par
`scripts/smoke_monstres_luxembourg.mjs` : centre et cercle de patrouille sans
tuile solide, et au moins 8 tuiles de la Gare/bus, de Belval et des portes de
Clausen et de l'Appartement miteux (les zones de quête restent sans monstre).
Ils gardent leur respawn. Sprites `monster_pigeon` / `monster_renert` déclarés
dans `Sprites.ts` mais pas encore dessinés (placeholders, voir ROADMAP.md).

✅ **Chat sauvage et Mouette sont implémentés** (conçus avec le game-master,
approuvés par l'utilisateur) : `MONSTER_KINDS` dans
`src/game/entities/Monster.ts` avait alors 4 entrées (6 avec le Pigeon et le Renert de Luxembourg). La machine à états du
Crabe (idle → télégraphe → charge → récupération) a été généralisée
(`updateCharger`, paramétrée par `CHARGER_CONFIG`) pour être partagée avec la
Mouette, dont l'« idle » est un vol en cercle continu plutôt qu'une immobilité.
Validé par un test de fumée Chromium (spawns, poursuite du Chat sauvage,
télégraphe + piqué de la Mouette, aucune erreur console).
- **Zonage** (implémenté) : 5 Mouettes sur la façade nord (bord de mer), 5
  Chats sauvages dans le bocage (est/sud/ouest) — un monstre par région
  géographique.
- **Densité** : 5 Mouettes au total (dans la fourchette 4-6 recommandée),
  pas de clusters.
- **Reste à faire** : signal sonore distinct au télégraphe de la Mouette
  (différent du bip du Crabe) — pas encore implémenté, l'audio n'a pas été
  touché dans cette passe.

**Retirés du jeu** (voir `CLAUDE.md`, section « Contenu retiré ») : Pincefort
et Gloutonet. Leurs noms sont libres pour de futurs monstres — ne pas les
réutiliser pour autre chose sans le vouloir vraiment. Le Gloutonet était le
premier ennemi à distance (bulles télégraphiées) ; le pool de projectiles
`Bubble` reste en place dans le moteur, prêt à équiper un futur ennemi
similaire.

---

## 3. Objets

| Nom (id) | Usage |
| --- | --- |
| ~~Coquillage~~ (`coquillage`) | **Retiré du jeu** (octobre 2026) : plus de butin des monstres, plus de bancs d'huîtres, plus de quête qui en demande ni qui en offre. Le nom reste libre. Les sauvegardes existantes l'ignorent (`sanitize` ne garde que les objets connus). |
| **Beignet de Guili** (`beignet`) | Consommable : soigne Poulpette à fond au tap dans le sac. Récompense de quête (2 offerts à la fin de « Bienvenue chez les Guilis » et à mi-parcours de « Cap sur l'île du Dodo »). |
| **Cassonade** (`cassonade`) | Objet de collecte (jardin de la Petite chouette qui chante, île du Dodo, à usage unique par plant) et objet de quête : 3 cassonades sont l'ingrédient que la Grosse Marmotte attend pour lancer sa pâte à beignets en vue de la Fête des Bulles. Aussi utilisée comme coût d'amélioration de la maison (fonctionnalité en pause — voir note ci-dessous, ce coût est amené à changer). |

**Retirés du jeu** : Perle et Algue croquante (voir `CLAUDE.md`). Ces noms
sont libres pour de futurs objets.

Piles d'inventaire limitées à 99 (`STACK_MAX`).

### Objets de quête uniques (non légendaires)

Une clé, pas un trésor : un seul exemplaire possible (`ItemDef.unique`,
`items.ts` — plafonné à 1 plutôt qu'à `STACK_MAX`), mais dans la section
normale du Sac, pas dans « Objets légendaires » (distinct des objets uniques
légendaires ci-dessous).

| Nom (id) | Où le trouver | Rôle |
| --- | --- | --- |
| **Clé de l'appartement miteux** (`cle_appartement`) | Sur une table, dans **Clausen** (Luxembourg-Ville — voir section 4) | **Implémenté** : tap sur la table pour la récupérer (une seule fois, avec la veste de Choupisson). Débloque la porte de l'Appartement miteux (voir section 4 et 6). |
| **Clé de l'AirBnb humide** (`cle_airbnb`, id retenu) — **implémenté (placeholders)** | Sur la **table de pique-nique**, dehors, à côté du Laboratoire mécatronique (**DLR** — voir section 4) | Tap sur la table pour la récupérer (une seule fois, mécanique déduite de la clé de l'appartement miteux). Débloque la porte de l'AirBnb humide (voir section 4 et 6). |

### Objets uniques légendaires

Une catégorie à part des objets ci-dessus : **uniques** (un seul exemplaire
dans le jeu, pas de pile) et **légendaires** (des trouvailles marquantes,
liées à un lieu précis), plutôt que des ressources qu'on collecte en nombre.
Sur consigne de l'utilisateur, la piste actuelle est que la **première
amélioration de la maison** ("Maison douillette") demandera 3 de ces objets
uniques plutôt que les ressources empilables listées ci-dessus — le coût
actuel dans le code (`HOUSE_UPGRADES`, `src/game/stats.ts` : 4 Cassonades
seules, depuis le retrait du Coquillage) n'est donc plus la référence à jour pour cette amélioration, en
attendant sa réécriture.

| Nom (id) | Où le trouver | Rôle |
| --- | --- | --- |
| **DST de math de chatChoux** (`dst_math`) | Sur le bureau du prof, dans **Devoir surveillé** (ESIGELEC, Normandie — voir section 4) | 1 des 3 objets uniques légendaires de la première amélioration de la maison. **Implémenté** : tap sur le bureau pour le récupérer (une seule fois). Débloque aussi la porte de la Boucherie de Yoann (voir section 4). |
| **Terrine de Yoann** (`terrine`) | Offerte par **Yoann**, dans la **Boucherie de Yoann** (Normandie — voir section 4) | 1 des 3 objets uniques légendaires de la première amélioration de la maison. **Implémenté** : Yoann l'offre la première fois qu'on lui parle (une seule fois). |
| **Veste de Choupisson** (`veste_choupisson`) | Sur la table du fond de **Clausen** (Luxembourg-Ville — voir section 4), avec la clé | Objet unique légendaire, **ramassé en même temps que la clé de l'appartement miteux** (même tap, une seule fois ; une sauvegarde qui a déjà la clé la reçoit au chargement). Pas encore de sprite (pastille de couleur). |
| **PC avec Minecraft** (`pc_minecraft`, id retenu) — **implémenté (placeholders)** | Dans l'**AirBnb humide** (DLR — voir section 4), sur le bureau (tap pour le récupérer, une seule fois — mécanique déduite des autres objets légendaires) | Objet unique légendaire de la carte DLR : l'ordinateur de chatChoux pendant son stage. Aucun autre rôle précisé par l'utilisateur (il ne débloque pas de porte comme le DST et la terrine). |
| **Plant de tomate cerise** (`plant_tomate_cerise`, id retenu) — **implémenté (placeholders)** | **Carrefour** (Audun-le-Tiche — voir section 4), au rayon jardinerie (tap pour le récupérer, une seule fois) | Objet unique légendaire de la carte Audun-le-Tiche. Aucun autre rôle précisé par l'utilisateur. |
| **Paëlla de poulet** (`paella_poulet`, id retenu) — **implémentée (placeholders)** | Sur une table du **Restaurant de paëlla** (Port de Sóller — voir section 4) | Objet unique légendaire de la carte Port de Sóller. Poulpette la prend en tapant la table, **puis** la Serveuse s'écrie « Oh, mon prochain repas ! » et Poulpette s'enfuit, paëlla en main — ainsi le gag n'empêche pas de récupérer l'objet (validé). **Débloque la porte de l'Hôtel 5 étoiles** (sans message, comme la terrine pour le Rotomagus : Soller.ts::unlockHotel). |

✅ **Le DST de math et la Terrine de Yoann sont ramassables** (`dst_math`,
`terrine` dans `items.ts`) et s'affichent dans une section dédiée
**« Objets légendaires »** en bas de l'onglet Sac (`ItemDef.legendary`,
`InventoryPanel.ts`), séparée des objets courants. ⚠️ Toujours pas
implémenté : le nouveau modèle de coût de l'amélioration elle-même
(toujours en pause, voir `CLAUDE.md`), ni le 3e objet légendaire.

⚠️ **Inflation des légendaires (point ouvert)** : avec la Veste de Choupisson,
le PC avec Minecraft, le Plant de tomate cerise et la Paëlla de poulet, il y a
désormais **6 objets légendaires** dans le jeu pour une première amélioration
de la maison qui en demande 3. À trancher avec l'utilisateur quand
l'amélioration sera réactivée (par exemple : 3 au choix, ou une amélioration
par palier de 3).

**Est de la Moselle frontalière (dernière carte) : aucun nouvel objet, aucun
objet légendaire** (décision de l'utilisateur). Rien à ramasser dans la
maison ni le jardin : le mobilier, les PC (celui de Choupisson, noir, fixe ;
celui de chatChoux, gris, portable), les étagères à souvenirs, le pommier et
le reste sont du **décor** (éventuellement tapable, section 4). Le total des
légendaires reste à 6. **Décision de l'utilisateur (03/10/2026)** : le **PC avec Minecraft** de
DLR (« l'ordinateur de chatChoux pendant son stage ») n'est **pas lié** au PC
portable gris du bureau : ne jamais établir de lien entre les deux dans les
textes ni les assets.

---

## 4. Cartes

Pour Normandie, voir la sous-section dédiée plus bas : la géographie, les
bâtiments (en dur) et les monstres extérieurs sont désormais implémentés ;
les PNJ, les intérieurs et le trajet en bateau ne le sont pas encore.

### Île des Guilis

Carte de départ et hub du jeu (40×24 tuiles). C'est chez Poulpette : sa
maison (3×2, porte au sud), le ponton avec Le Bato, des rochers repaires
de Crabes, quelques fleurs décoratives sur l'herbe. Sert de tutoriel :
c'est ici que Poulpette apprend à se battre (bouton attaque) et à parler aux
PNJ. Peuplée de 4 Chats et 2 Crabes **qui ne réapparaissent jamais** une
fois tués — l'île tutoriel se « nettoie » définitivement, contrairement au
reste du jeu. Ambiance : accueillante, sans danger réel, bordée d'une plage
puis d'une eau peu profonde avant l'eau profonde (bordure de sécurité).

### Île du Dodo

Deuxième île (36×26 tuiles), difficulté ★☆☆. Signature visuelle : une
lagune centrale de haut-fonds qui ralentit Poulpette, une barrière de récifs
en diagonale avec trois passages, et au nord-est un plateau de mousse — le
jardin de cassonade de la Petite chouette qui chante (5 plants, à usage
unique chacun, il en faut 3 pour la quête). Ponton d'arrivée au sud-ouest
avec Le Bato. Peuplée de 3 Crabes qui, eux, **réapparaissent normalement**
(respawn habituel, contrairement à l'île des Guilis). Aucun Chat ici. Nom en
clin d'œil au chant endormant de la Petite chouette qui chante.

### Maison de Poulpette (intérieur)

Carte intérieure séparée, accessible par la porte de la maison sur l'île des
Guilis. Contient un lit (tap = sieste, PV restaurés à fond, fondu bleuté
propre — jamais en même temps que le fondu de transition entre cartes) et un
établi (déclencheur d'amélioration de la maison, actuellement désactivé —
voir `CLAUDE.md`, « Contenu retiré »). La pièce et son tapis s'agrandissent
selon le niveau de la maison (Cabane → Maison douillette → Maison de
l'exploratrice), mais `houseLevel` est bloqué à 1 tant que l'amélioration
reste en pause. Ambiance : « un lit d'algues, une lampe-coquillage, et ça
sent bon le sel » — encore un peu vide, mais déjà chez elle.

Un troisième objet mural, tapable comme le lit et l'établi : **la photo**
(le cadre doré déjà peint sur `map_maison.png`, à repeindre par le
pixel-artist en portrait plutôt qu'en trèfle). C'est une photo de Poulpette
avec chatChoux et Choupisson (deux humains, un couple). Avant que la Grosse Marmotte n'y fasse
allusion (fin de « Cap sur l'île du Dodo »), la taper affiche un texte
neutre qui nomme simplement les deux ami·es. Une fois l'indice de la
Marmotte donné, le tap suivant déclenche le souvenir qui lance la quête
« Cap sur la Normandie » (voir section 6).

### Normandie

Troisième carte du jeu, et la première fois que le mécanisme « raté de peu »
(voir section 1) se concrétise pour de vrai : Poulpette y arrive en suivant
la piste de chatChoux et Choupisson, après la révélation de la Grosse
Marmotte à la fin de l'île du Dodo. Une carte volontairement **très grande**
(60×44 tuiles, contre 40×24 pour l'île des Guilis), au style « Normandie
côtière ».

✅ **Implémenté** : la géographie (mer/plage/bocage), les bâtiments (en dur,
tuile `Tile.House` réutilisée), le trajet en Bato depuis l'île des Guilis
(carte accessible dans le déroulé normal du jeu, via la quête « Cap sur la
Normandie »), les monstres extérieurs (voir section 2), les Vaches, les
quatre intérieurs (Premier appartement, « Devoir surveillé », Boucherie de
Yoann, Rotomagus), **Dédé** au Rotomagus et le bus qui apparaît une fois son
dialogue terminé — voir `src/game/world/Normandie.ts`,
`ApartmentInterior.ts`, `DevoirSurveilleInterior.ts`, `BoucherieInterior.ts`,
`RotomagusInterior.ts`, testés sous Chromium sans erreur console (voir
section 6 pour le détail de la scène). Le bus mène à **Luxembourg-Ville**,
la quatrième carte (voir sous-section dédiée plus bas).

**Géographie** :
- **Nord** : la mer — **la Mer des Bulles elle-même** : Normandie a une façade
  sur la même mer que l'île des Guilis et l'île du Dodo, ce qui en fait une
  destination du Bato comme les autres (voir section 5), et non un « ailleurs »
  déconnecté du reste du monde.
- **Est, sud et ouest** : du bocage normand vallonné tout autour (haies,
  prairies, un petit verger de pommiers), qui referme la carte sur ses trois
  autres bords sans ajouter de bâtiment. Pas de contenu effrayant ni
  hors-ton : juste de la campagne, cohérente avec l'ambiance mignonne/
  familiale du jeu. Les haies sont une nouvelle tuile solide (`Tile.Hedge`),
  au même titre que les troncs d'arbre.

**Monstres extérieurs** (voir section 2 pour le détail complet) : des
**Chats sauvages** dans le bocage (est/sud/ouest) et des **Mouettes** sur la
façade nord (bord de mer) — un monstre par région géographique, pour que la
carte, volontairement très grande, se sente divisée en zones distinctes.

**Bâtiments** (positions données par l'utilisateur) :

| Nom | Position | Description |
| --- | --- | --- |
| **Premier appartement** | Centre de la carte | **L'ancien appartement de chatChoux et Choupisson** (pas celui de Poulpette), désormais vide — c'est là qu'elle pense d'abord les trouver en arrivant. **Intérieur jouable** (`ApartmentInterior.ts`, carte `appartement`) : même taille que la maison de Poulpette au niveau 1 (demande utilisateur). Murs blancs, canapé anthracite, meuble télé gris avec une petite télé noire, table blanche. Sur la table, une note tapable (« Diplôme ESIGELEC — à récupérer ! ») qui pousse Poulpette vers l'ESIGELEC. |
| **ESIGELEC** | Nord, entre la mer et l'appartement | École d'ingénieurs. On y entre par un **Hall d'entrée** (`EsigelecHallInterior.ts`, carte `esigelecHall`) avant d'atteindre la salle de DST de math **Devoir surveillé**. Poulpette y croise **Geoffrey** (voir section 2), une fois la note de l'appartement lue. |
| **Hall d'entrée** | Intérieur d'ESIGELEC, entre la porte de la rue et Devoir surveillé | **Intérieur jouable** (carte `esigelecHall`, 16×10 tuiles). Le mur sud (côté porte de la rue) est **vitré** (`Tile.GlassWall`) — un hall d'école qui laisse entrer la lumière. Un coin salon de chaque côté : petite table entourée de 4 chaises (`Tile.LoungeTable`/`Tile.Chair`), « style école d'ingénieurs en 2015 ». Porte au mur nord vers Devoir surveillé, sortie au mur sud vers Normandie. **Geoffrey** s'y tient, entre les deux coins salon, une fois que Poulpette a lu la note de l'appartement (voir section 2 et 6). |
| **Devoir surveillé** | Intérieur d'ESIGELEC, au-delà du Hall d'entrée | **Intérieur jouable** (`DevoirSurveilleInterior.ts`, carte `devoirSurveille`) : la salle de DST de math où se déroulent les contrôles, pupitres en rangées, bureau du prof à l'avant. Sur le bureau, Poulpette récupère le **DST de math de chatChoux** (objet légendaire, voir section 3). |
| **Rotomagus** | Nord-est | **Intérieur jouable** (`RotomagusInterior.ts`, carte `rotomagus`, 20×13 tuiles — plus grand que la maison de Poulpette). Un restaurant chaleureux : de grands frigos à viande contre le mur gauche (`Tile.MeatFridge`), plusieurs tables doubles pour les clients au centre (`Tile.DinerTable`/`Tile.Chair`). **N'est accessible qu'une fois la terrine de Yoann récupérée** (voir section 3 et 6) — avant ça, sa porte reste fermée comme le reste. C'est là que Poulpette retrouve la piste de chatChoux et Choupisson (voir section 1 et 6) : **Dédé**, le serveur, révèle la piste du Luxembourg, et un bus apparaît ensuite entre le Rotomagus et l'enclos des Vaches (`Normandie.ts::unlockBus`). |
| **Boucherie de Yoann** | Sud-ouest | **Intérieur jouable** (`BoucherieInterior.ts`, carte `boucherie`, même taille que la maison de Poulpette au niveau 1), tenue par **Yoann** (voir section 2). Un étale (présentoir) barre toute la largeur de la pièce en horizontal : l'arrière-boutique (où se tient Yoann) n'est jamais accessible, Poulpette lui parle par-dessus le comptoir. **N'est accessible qu'une fois le DST de math de chatChoux récupéré** (voir section 3 et 6). |

Le Premier appartement, ESIGELEC, la Boucherie de Yoann et le Rotomagus ont
tous les quatre un intérieur jouable (demande explicite de l'utilisateur :
« il faut que Poulpette puisse rentrer dans les bâtiments, comme pour sa
maison ») — avec **Geoffrey** posé dans le Hall d'entrée (voir section 2), le
DST de math ramassable sur le bureau de « Devoir surveillé », **Yoann** posé
derrière l'étale de sa Boucherie (débloquée par ce même DST de math), et le
Rotomagus débloqué par la terrine que Yoann offre — son serveur reste à
poser (voir section 6).

Chaque bâtiment a une porte au centre de son mur sud (`Normandie.ts::addDoor`,
un `DoorKind` par bâtiment). Pour le Premier appartement et ESIGELEC, c'est
un vrai portail (`Tile.DoorApartment`/`Tile.DoorEsigelec`) : marcher dessus
fait entrer dans l'intérieur correspondant, comme la porte de la maison de
Poulpette sur l'île des Guilis. Pour le Premier appartement, la sortie (tuile
`Exit`) ramène directement devant la porte, côté Normandie. Pour ESIGELEC, la
porte mène au Hall d'entrée ; de là, une seconde porte (`Tile.DoorDst`, mur
nord) mène à Devoir surveillé, et sa propre sortie ramène dans le Hall
(pas directement en Normandie) — trois cartes en enfilade, comme une vraie
école avec son hall avant les salles. Les portes de la Boucherie de Yoann
(`Tile.DoorBoucherie`) et du Rotomagus (`Tile.DoorRotomagus`) suivent le
même principe qu'un portail direct (`Tile.DoorApartment`), mais seulement
**une fois débloquées** : tant que Poulpette n'a pas le DST de math /
la terrine, elles restent posées comme `Tile.DoorClosed` (solide, pas de
portail) — dès qu'elle l'obtient, `Normandie.ts::unlockBoucherie()` /
`unlockRotomagus()` bascule la tuile vers le vrai portail, au ramassage
comme au chargement d'une sauvegarde qui l'aurait déjà (`Game.ts`, pas de
nouveau champ de sauvegarde : purement dérivé de l'inventaire). Taper sur une
porte encore fermée affiche « C'est
fermé pour l'instant. Reviens plus tard ! » (même principe que l'établi
désactivé de la maison). Chaque bâtiment affiche aussi son nom au-dessus du
toit en jeu (`buildings`, `Game.ts::drawMap`) — pour le joueur comme pour le
pixel-artist, tant que la carte n'est pas peinte.

**Champ à Vaches** : au sud-est de la carte, un enclos de haies agrandi
(15×9 tuiles intérieures) où paissent les **3 Vaches** (voir section 2) —
implémentées : elles errent au hasard dans l'enclos sans jamais en sortir
(`Npc.wander`, borné à `Normandie.ts::cowPasture`), à vitesse lente. On peut
leur parler (deux répondent juste « Meuuuh. », la troisième, `vache1`, dit
« Je n'aime pas le maïs... Euh, Meuuuh ! » ; pas de quête, pas de « ! »
au-dessus de la tête) mais elles n'ont aucune autre fonction.

### Luxembourg-Ville

Quatrième carte du jeu, suite directe de la scène du Rotomagus (voir section
1 et 6) : Poulpette y arrive en bus depuis Normandie, sur la piste de
Choupisson (parti « à l'étranger », au Luxembourg selon Dédé). Aussi grande
que Normandie (60×44 tuiles), mais un style radicalement différent : **une
vraie ville**, pavée et dense, plutôt qu'une île ou un bourg — « un peu
haussmannien à la luxembourgeoise » (demande utilisateur).

✅ **Implémenté** : la géographie (pavé, façade continue de bâtiments en
bordure, quelques espaces verts urbains), Clausen et l'Appartement miteux
(portes et intérieurs jouables), la Gare centrale et Belval (zones simples,
sans porte), **Charel** et **Petit-Choupisson**, et toute la quête « Cap sur
le Luxembourg » (voir section 6) — voir `src/game/world/LuxembourgVille.ts`,
`ClausenBarInterior.ts`, `AppartementMiteuxInterior.ts`,
`AppartementMiteuxChambreInterior.ts`, testés sous Chromium sans erreur
console. ⚠️ **Pas encore implémenté** : DLR lui-même — écrit (voir la
sous-section DLR ci-dessous) et implémenté ; pour l'instant seul
l'indice/point de choix à la Gare centrale existe (voir section 6). Rien non
plus pour la suite du voyage (Audun-le-Tiche, Port de Sóller, voir section 1).

**Géographie** : sol pavé partout (`Tile.Pavement`), façade continue de
bâtiments purement décoratifs en bordure de carte (pas de porte, pas
d'enseigne — « beaucoup de bâtiments où Poulpette ne peut pas aller »,
demande utilisateur) plutôt que le bocage de Normandie. Quelques carrés
d'herbe urbaine avec un arbre, et des pots de fleurs isolés, en contraste
avec le pavé. Aucun monstre « pour l'instant » (une ville, pas une nature
sauvage) — décision de l'utilisateur, désormais nuancée par deux petits
animaux de ville, le **Pigeon grand-ducal** et le **Renert** (section 2),
posés loin des zones de quête (Gare, Belval, portes de Clausen et de
l'Appartement miteux) ; les zones de quête restent sans combat.

**Lieux** (positions données par l'utilisateur) :

| Nom | Position | Description |
| --- | --- | --- |
| **Clausen** | Nord | **Intérieur jouable** (`ClausenBarInterior.ts`, carte `clausenBar`, 16×11 tuiles). Un bar moderne, ouvert dès le début (pas de verrou) : un alambic en cuivre au milieu de la salle, un comptoir qui la barre en horizontal (arrière-comptoir jamais accessible, **Charel** s'y tient). Sur une table au fond, Poulpette trouve la veste de Choupisson et la clé de l'Appartement miteux. |
| **Appartement miteux** | Sud-est | **Intérieur jouable en deux pièces** : l'entrée/cuisine (`AppartementMiteuxInterior.ts`, carte `appartementMiteux`, même taille que le Premier appartement de Normandie) et la chambre (`AppartementMiteuxChambreInterior.ts`, carte `appartementMiteuxChambre`, plus petite — « minuscule »). Façade rose vue de l'extérieur (demande explicite de l'utilisateur), blanc avec parquet à l'intérieur. Cuisine minuscule et sale dans l'entrée (pur décor). Dans la chambre, un lit sans drap et un bureau : la note « Stage terminé ! », écrite par Choupisson, s'y trouve. **N'est accessible qu'une fois la clé récupérée à Clausen** (même mécanique conditionnelle que la Boucherie/le Rotomagus en Normandie). |
| **Gare centrale** | Sud-ouest | **Pas un bâtiment** : une zone ouverte, comme le ponton de Normandie. C'est là que Poulpette arrive en bus, et là que le bus repart (`LuxembourgVille.ts::busSpot`, `Tile.Bus` posé en permanence). Une fois Petit-Choupisson rencontré, un indice sur un panneau des départs y évoque DLR (voir section 6). |
| **Belval** | Sud-est | **Pas un bâtiment** : une place ouverte, « ancienne zone industrielle rénovée en zone d'activité », quelques blocs de béton (tuile Rocher réutilisée). C'est là que **Petit-Choupisson** apparaît, une fois la note de la chambre lue. |

Comme en Normandie, chaque bâtiment accessible a une porte au centre de son
mur sud (`LuxembourgVille.ts::addDoor`), un vrai portail vers un intérieur
jouable. La porte de Clausen (`Tile.DoorClausen`) est un portail direct dès
le début ; celle de l'Appartement miteux (`Tile.DoorAppartementMiteux`)
suit le même principe que la Boucherie/le Rotomagus (`Tile.DoorClosed` tant
que la clé n'est pas en poche, `LuxembourgVille.ts::unlockAppartementMiteux`,
purement dérivé de l'inventaire — pas de nouveau champ de sauvegarde). Comme
pour ESIGELEC, l'Appartement miteux a deux cartes en enfilade : l'entrée
mène à la chambre par une porte au mur nord (`Tile.DoorChambre`), la sortie
de la chambre remonte à l'entrée (pas directement à Luxembourg-Ville).

### DLR (Allemagne)

Cinquième carte du jeu, suite du point de choix ouvert à la Gare centrale de
Luxembourg-Ville (voir section 6). Poulpette y arrive en bus, à la recherche
de chatChoux. Aussi grande que Normandie (60×44 tuiles).

✅ **Implémenté avec des placeholders (aucun sprite, dialogues provisoires marqués `TODO(narrative)` dans le code).** Tout ce qui
suit est écrit d'après la version de l'utilisateur (`brouillon-histoire.md`,
section « DLR (Allemagne) »). Ce qui est marqué *(proposition)* est une idée
du `narrative-designer` que l'utilisateur a gardée telle quelle : elle reste à
valider. Les dialogues ne sont pas écrits (l'utilisateur les a retirés du
brouillon) : seul l'enchaînement est fixé (voir section 6).

**Géographie** : béton et espace vert, style « site de recherche
industrielle » — un grand centre de recherche allemand, avec une **route pour
les voitures à l'ouest** et des bâtiments en béton allemand. Comme à
Luxembourg-Ville, tous les bâtiments qui ne sont pas listés ci-dessous sont
**inaccessibles** : béton, sans porte ni écriture. Le Laboratoire
mécatronique est le seul bâtiment du site à porter une enseigne, ce qui le
rend repérable au premier coup d'œil.

**Monstres** (voir section 2) : **Kehrbot** (4 points, sur les pelouses et
les dalles autour du labo : nord-est, nord-ouest, sud, sud-est) et **Chariot
fou** (2 points, sur la route à l'ouest : l'un au nord, l'autre au sud).
Christof exige que la carte en soit nettoyée avant de parler
d'Audun-le-Tiche.

**Lieux** :

| Nom | Position | Description |
| --- | --- | --- |
| **Laboratoire mécatronique** | Centre-nord (choix par défaut, l'utilisateur n'a pas précisé) | **Ouvert dès le début.** Façade en béton brut, grandes baies vitrées, **porte au milieu de la façade sud**, seul bâtiment du site avec une enseigne. **Intérieur jouable (laboMecatronique, 20×13)** : sol de béton lisse avec des bandes jaunes de sécurité, un grand bras robotique au milieu, une imprimante 3D, un tableau blanc plein de formules et de petits dessins de robots, une vitrine où traîne un Kehrbot démonté, une cafetière allemande. **Christof** s'y tient, près du bras robotique *(proposition)*. |
| **Arrêt de bus** *(proposition)* | Sud-est de la carte, à l'opposé de la route | **Pas un bâtiment** : une zone ouverte, comme la Gare centrale de Luxembourg-Ville. C'est là que Poulpette arrive et repart (bus présent en permanence, comme à la Gare centrale). |
| **AirBnb humide** | Non précisée par l'utilisateur | Bâtiment accessible : la **location de chatChoux pendant son stage**. Sa **clé** se trouve sur la table de pique-nique, dehors, à côté du Laboratoire mécatronique — la porte reste donc fermée tant que la clé n'est pas en poche (même principe que l'Appartement miteux, déduit de cette clé ; à confirmer). Intérieur non décrit par l'utilisateur, hormis l'objet légendaire qu'on y trouve : le **PC avec Minecraft** (voir section 3). |
| **Table de pique-nique** | Dehors, à côté du Laboratoire mécatronique | **Pas un bâtiment** : un élément de décor tapable, où Poulpette trouve la **clé de l'AirBnb humide** (voir section 3). |

Chaque bâtiment accessible a sa porte au centre de son mur sud, comme
partout ailleurs (`addDoor`) : pour le Laboratoire c'est écrit par
l'utilisateur, pour l'AirBnb humide c'est la convention du moteur.

**Décors tapables** (zones de tap dans `Dlr.ts::DLR_DECORS`, textes dans
`text/dlr.ts::DLR_DECOR_TEXT`) : de simples boîtes de dialogue d'ambiance, sans
quête ni objet, qui ne bloquent aucun passage (aucune tuile ajoutée). Premier
tap : texte complet ; taps suivants : variante courte (suivi en mémoire pour
la session, rien dans la sauvegarde : un rechargement redonne le texte complet).

- **Table de pique-nique** (tuile 33,14, devant le labo) : la clé de l'AirBnb
  humide, décrite ci-dessus (le seul décor qui donne un objet).
- **La soufflerie** : le grand bloc de béton de l'est (x 40-50, y 15-20), zone
  élargie d'une tuile, accessible par la pelouse sud. Premier tap : « Un énorme
  tube de béton, sans une seule fenêtre. » / « Ça souffle là-dedans, paraît-il.
  Mais pas assez pour décoiffer une pieuvre. » Retap : « Poulpette colle
  l'oreille au béton : ça ronronne. Comme un gros chat de pierre. »
- **L'antenne-relais** : mât et parabole sur la pelouse du nord-ouest (tuile
  11,8). Premier tap : « Une grande parabole grise, tournée vers le ciel. » /
  « Elle écoute l'espace. Poulpette lui dit bonjour. » / « Pas de réponse. Elle
  est sûrement très concentrée. » Retap : « Poulpette chuchote « coucou »
  encore une fois. L'espace ne dit toujours rien. »
- **L'abri à vélos** : devant (au sud de) le bloc de l'ouest (tuiles 9 à 11,
  y 20), près de la route. Premier tap : « Des vélos tous identiques, rangés au
  millimètre. » / « Un petit lecteur clignote : il attend un badge. » /
  « Poulpette n'a pas de badge. Pas même une poche pour le ranger. » Retap :
  « Le lecteur clignote toujours. Poulpette lui fait un petit salut poli. »
- **La borne de recharge** : accotement à l'est de la route (tuile 5,10), près
  du point de départ du Chariot fou nord, hors de sa voie de charge. Premier
  tap : « Une borne pour chariots autonomes. Un gros câble pend au bout. » /
  « Il est tout seul. Le dernier chariot a dû filer sans le débrancher. » Retap :
  « Le câble attend toujours son chariot. Il va falloir être patient. »

Ces décors ne sont pas (ou pas tous) dessinés dans `map_dlr.png` : en
attendant les props du pixel-artist, le rendu par tuiles garde un repère
placeholder simple, la carte peinte n'ajoute rien.

### Audun-le-Tiche

Sixième carte du jeu, suite de « Cap sur DLR » : Poulpette y arrive en bus
depuis l'arrêt de bus de DLR, sur la piste donnée par Christof. Ville-village
frontalière, à deux pas du Luxembourg. **Plus petite que Normandie** :
**48×36 tuiles** (à confirmer avec le `senior-developer`).

✅ **Implémenté avec des placeholders** (aucun sprite ; `Audun.ts`,
`DernierAppartementInterior.ts`, `CarrefourInterior.ts`), d'après la version de
l'utilisateur (`brouillon-histoire.md`, section « Audun-le-Tiche »). Décisions de l'utilisateur
du 1er octobre 2026 : tout ce qui était proposé ici est validé.

**Géographie et style** : « ville-village ancien, post-ère minière. Il ne
fait pas beau. » **Pavé gris et trottoirs**, de la **terre rougeâtre**
(clin d'œil au minerai de fer de la « minette »), de l'herbe humide, des
**mirabelliers** (verger lorrain, qui justifient la Guêpe de mirabelle), de
petites maisons de brique et de pierre alignées, quelques vestiges d'ère
minière (une vieille voie, un chevalement rouillé en décor). Ciel couvert,
pluie fine, lampadaires jaunes. **Ton à tenir** : gris et un peu maussade,
mais **jamais menaçant** — c'est Poulpette qui « n'aime pas du tout »
l'endroit (comme elle n'aime pas les Chats), pas un danger réel. Les
couleurs chaudes des fenêtres et des lampadaires gardent le côté cosy.

**Monstres** (voir section 2) : **Droguées** (nom du brouillon, **gardé**) et
**Guêpe de mirabelle**. Posés loin des deux portes (Dernier appartement,
Carrefour) et du bus, comme à Luxembourg-Ville ; nombre de points à fixer
avec le game-master.

**Lieux** (positions exactes à fixer à l'implémentation) :

| Nom | Position | Description |
| --- | --- | --- |
| **Dernier appartement** | Centre de la carte, façade de brique | **Bâtiment accessible, ouvert dès le début, en deux cartes en enfilade.** La porte de la façade mène à l'**Entrée de l'immeuble** (`hallImmeuble`, rez-de-chaussée) : une rangée de **boîtes aux lettres** (zone tapable) dont l'une contient la **lettre de l'hôtel de Port de Sóller** (voir section 6), un **ascenseur en panne** (zone tapable, « Hors service ») et un **escalier** qui monte au **Dernier appartement** (étage, `dernierAppartement`) : une seule pièce, comme le Premier appartement de Normandie — vide, cartons empilés, un bureau pour le **Propriétaire**, une fenêtre sur la pluie. L'escalier fonctionne dans les deux sens. |
| **Carrefour** (le magasin) | Bord de carte, côté route | **Bâtiment accessible** (grande enseigne, **nom gardé tel quel**, décision de l'utilisateur). Intérieur : rayons, caddies, caisse sans caissier ; le **Plant de tomate cerise** se prend au rayon jardinerie, tap, une seule fois (voir section 3). |
| **O PÉTRIN D'AUDUN** (la boulangerie) | Est de la carte, maison de brique (tuiles (40,14)-(45,18), au sud du Carrefour), porte au centre du mur sud (42,18) | **Bâtiment accessible, facultatif, ouvert dès le début** (nom exact et casse de l'enseigne). Intérieur `boulangerieAudun` (14×9) : comptoir, présentoir de tartes aux mirabelles, four ; la **Boulangère** y tient la quête facultative des mirabelles (section 6). Liaison par `GameMap.links` (porte `Tile.DoorRoom`). |
| **Arrêt de bus** | Bord de carte, côté opposé au verger | **Pas un bâtiment** : zone ouverte, comme à DLR. C'est là que Poulpette arrive et repart (bus présent en permanence). Une fois la lettre lue, **Majorque** y est proposé. |

Chaque bâtiment accessible a sa porte au centre de son mur sud (`addDoor`),
comme partout ailleurs. Les autres bâtiments sont inaccessibles (sans porte
ni écriture, comme à Luxembourg-Ville et DLR).

**Décisions** : le Propriétaire n'a **pas de prénom** (« Propriétaire »
est son nom figé) ; la carte s'appelle « Audun-le-Tiche » sur la carte du
monde, avec son marqueur (`map_marker_audun`, voir section 5).

### Port de Sóller

Septième carte du jeu : la destination « Majorque » révélée par la lettre de
l'hôtel trouvée à Audun-le-Tiche. **Aussi grande que Normandie** (60×44
tuiles).

✅ **Implémenté avec des placeholders** (aucun sprite ; `Soller.ts`,
`HotelSollerInterior.ts`, `Chambre44Interior.ts`,
`RestaurantPaellaInterior.ts`), d'après la version de l'utilisateur
(`brouillon-histoire.md`, section « Port de Sóller »). Décisions de l'utilisateur
du 1er octobre 2026 : tout ce qui était proposé ici est validé.

**Géographie et style** : Port de Sóller est une **crique** : **mer à gauche,
pavé** partout ailleurs. Une baie en fer à cheval, une promenade pavée et une
petite plage de sable le long de l'eau, des palmiers en pots, des barques de
pêcheurs, une façade de maisons ocre aux volets verts, des montagnes en fond.
**Ton** : l'exact opposé d'Audun-le-Tiche — grand soleil, ciel bleu, couleurs
vives. Poulpette trouve la baie « super belle ».

**Hauts-fonds** : l'eau à **2 cases ou moins du sable** est de l'eau peu
profonde (`Tile.Shallow`, comme aux Guilis et au Dodo) : Poulpette peut y
marcher et y est un peu ralentie (×0,72, `TILE_SPEED`) ; elle correspond à la
bande turquoise puis bleu clair de `map_soller`. Plus au large, l'eau profonde
(`Tile.Water`) reste solide. Les **Méduses** restent en eau profonde (elles ne
franchissent pas les hauts-fonds, `GameMap.leavesWater`) mais peuvent longer la
bande ; leurs points d'apparition (inchangés) sont à plus de 2 cases des hauts-fonds. Les monstres
terrestres (Touristes) ne sont pas bloqués par les hauts-fonds (non solides).

**Monstres** (voir section 2) : **Méduse** (dans l'eau, à gauche) et
**Touriste** (sur le pavé de la promenade). Nombre de points à fixer avec le
game-master.

**Lieux** (positions exactes à fixer à l'implémentation) :

| Nom | Position | Description |
| --- | --- | --- |
| **Hôtel 5 étoiles** | Face à la baie, centre-est | **Bâtiment accessible, mais fermé tant que la paëlla n'est pas récupérée** : sa porte est posée en `Tile.DoorClosed` (solide, **aucun message**, même principe que le Rotomagus avec la terrine, `Soller.ts::unlockHotel`) et devient un vrai portail (`Tile.DoorHotel`) dès que la paëlla de poulet est dans le Sac. **Entrée très belle** : une réception vide (pas de réceptionniste), un canapé, un bar, etc. **Une seule porte** donne sur la **chambre 44** (les autres portes du hall sont du décor). |
| **Chambre 44** | Intérieur de l'Hôtel (deuxième pièce en enfilade, comme la chambre de l'Appartement miteux : l'entrée mène à la chambre, la sortie de la chambre remonte au hall) | **Pas de verrou propre** (on n'y arrive que par l'Hôtel, donc avec la paëlla). **Bébé-Poulpette** s'y trouve, tant que `capMajorque.step < 4` : elle disparaît de la chambre une fois les retrouvailles faites (drapeau dans la sauvegarde, voir section 6). |
| **Restaurant de paëlla** | Au bord de l'eau, côté plage | **Bâtiment accessible, ouvert dès l'arrivée.** Intérieur : nappes à carreaux, ardoise du jour, immense poêle à paëlla en cuisine ouverte. Une **paëlla de poulet** (objet légendaire) sur une table, et la **Serveuse**. Scène du gag : voir section 6. |
| **Gelats Sóller** (stand de glace) | Promenade pavée, près du sable (tuiles solides (19,22) et (20,22)) | **Extérieur seulement : ni porte, ni intérieur.** Stand de 2 tuiles (sprite `prop_stand_glace`, posé par le moteur sur la carte peinte, qui ne le montre pas). Le **Glacier** se tient derrière (au nord) ; sa terrasse (le pavé au sud) est squattée par des Touristes (quête facultative, section 6). Deux Touristes de plus rôdent sur la terrasse (points 8 et 9 de `SOLLER_MONSTER_SPAWNS`, ajoutés à la fin). |
| **Arrêt de bus** | Côté terre de la carte, à l'opposé de la mer | **Pas un bâtiment** : zone ouverte, où Poulpette arrive (bus présent en permanence). |

**Décisions** :
- **Transport** : le **bus** va à Majorque, pas de ferry (fondu simple).
- **Accès** : le restaurant est **ouvert dès l'arrivée**, sans nettoyer la
  carte (contrairement à DLR) : les monstres restent facultatifs. **L'hôtel
  (et donc la chambre 44, atteinte par lui) s'ouvre avec la paëlla de poulet**,
  prise au restaurant : sa porte reste fermée et muette (aucun message, aucun
  indice : le joueur comprend en explorant), comme le Rotomagus avec la terrine
  de Yoann.
- **chatChoux et Choupisson ont quitté l'île avant Bébé-Poulpette**, pour
  rentrer dans l'est de la Moselle frontalière ; d'où son « rentrons
  ensemble ».
- **Le gag de la Serveuse** : « mon prochain repas » est une blague de
  serveuse gourmande, pas une menace. Clin d'œil rassurant si Poulpette
  revient (section 6).
- **« Rentrer »** vers l'est de la Moselle frontalière : c'est la « nouvelle
  maison » de chatChoux et Choupisson, pas la maison de Poulpette (sur l'île
  des Guilis). Éviter « chez nous » dans les dialogues avant la dernière
  carte.
- **Dernier trajet** : fondu direct vers la dernière carte, sans bus ni Bato.
  Avant la fin, aucun retour depuis la dernière carte ; après la fin, un
  arrêt de bus actif ouvre la carte du monde (décision du 03/10/2026, voir
  section 5, point 13).
- **Pourquoi Bébé-Poulpette est seule dans un hôtel 5 étoiles** : non
  expliqué, volontairement.

### Est de la Moselle frontalière

Huitième et **dernière carte** du jeu : la maison de chatChoux et
Choupisson, où le fil rouge se referme (voir section 1). Poulpette y arrive
**par fondu direct depuis la chambre 44**, avec Bébé-Poulpette (voir
section 5 et 6). **Très grande** : l'utilisateur demande de ne pas lésiner
sur la taille des cartes.

✅ **Implémentée en placeholders** (branche `claude/moselle`, `Moselle.ts` et
`MoselleInterieurs.ts` ; assets à dessiner). Tout ce qui suit vient de la version de
l'utilisateur (`brouillon-histoire.md`, section « Est de la Moselle
frontalière »), complétée par les **décisions de l'utilisateur du
03/10/2026** (retour après la fin, rivière, voitures, positions, ids,
dialogues). Ce qui reste marqué *(proposition)* est une idée du
`narrative-designer` **non validée** (ambiance, décors tapables, porte-fenêtre,
forme de l'écran « Fin »). Les dialogues sont en section 6.

**Géographie et style** : une carte **belle et verdoyante**, **sol d'herbe**,
**style « jardin d'Éden »**, avec **une rivière qui la traverse** et de
**magnifiques maisons**. **Aucun monstre** (voir section 2), **aucun objet**
(voir section 3). Ton : l'opposé d'Audun-le-Tiche, plus doux encore que
Port de Sóller : lumière dorée, fleurs, arbres fruitiers, oiseaux
*(proposition d'ambiance, rien d'autre n'est fixé)*. Comme à Luxembourg-Ville
et à DLR, les **autres maisons** sont de pur décor : inaccessibles, sans
porte ni écriture *(proposition, par cohérence avec les cartes précédentes :
le brouillon dit seulement « de magnifiques maisons »)*.

**Taille de la carte extérieure : 72×52 cases de 32 px** (2304×1664 px,
contre 60×44 pour Normandie, la plus grande jusqu'ici). Contient la rivière,
les maisons magnifiques et **la maison de chatChoux et Choupisson avec ses
deux voitures devant** : une **Renault Captur grise** et une **Peugeot 208
anthracite** (décision de l'utilisateur ; **solides et tapables**, posées
devant la porte, voir « Décors tapables » plus bas ; le brouillon ne dit pas
laquelle est à qui). **Rivière (décidé) :
eau peu profonde qui ralentit Poulpette, jamais bloquante** (même principe
que les haut-fonds de l'île du Dodo). **Pont (décision de l'utilisateur)** :
un **pont de bois** (`Tile.Bridge`) franchit la rivière là où le chemin
d'arrivée la croise, pour aller jusqu'à la maison sans patauger : tablier de
planches de **4 cases de large sur 2 de haut**, aux cases **x 30-33, y 26-27**
(toute l'eau du chemin, les deux rangées du chemin), prolongé de chaque côté
par le chemin de terre (x 29 et x 34). Praticable, **sans ralentissement**
(contrairement à `Shallow`) ; de petites rambardes de bois bordent ses côtés
nord et sud (dessinées, **non solides** : on peut en descendre dans l'eau). Le
reste de la rivière reste franchissable à gué, en ralentissant, jamais
bloquante. **Positions (validées)** : arrivée de
Poulpette à l'ouest sur un chemin (vers la case (6, 26)), rivière au centre,
maison de chatChoux et Choupisson vers l'est, porte au centre du mur sud
(convention `addDoor`, vers la case (50, 26)).

**Arrêt de bus (décidé : il existe, actif seulement après la fin)** : un
arrêt de bus (`Tile.Bus`, comme les autres arrêts) est posé sur la carte
extérieure, **sans bâtiment**. **Avant la fin** : l'arrêt n'existe pas (simple
herbe, comme le bus de Normandie avant Dédé), aucune carte du monde, aucun
retour possible. **Une fois la fin vue** (`capMoselle` done) : il apparaît ;
marcher dessus ouvre la carte du monde, accessible de partout comme les autres
arrêts, ce qui permet de **revenir finir légendaires et monstres**.
Emplacement **(validé)** : au sud-ouest, au bord du chemin d'arrivée (case
(8, 42)), bien visible et loin de la maison (plus de 40 cases de la
porte) pour ne pas gâcher la scène du salon. Conséquence : une fois la fin
vue, Petit-Choupisson reste **absent de Belval** (`capMajorque.step >= 5`),
ce qui est cohérent : il est dans la deuxième chambre.

**Maison de chatChoux et Choupisson** : une très grande maison, **toutes les
pièces sont visitables** (aucune pièce verrouillée : pas de clé, pas de
`DoorClosed`). Elle a **un seul bâtiment accessible sur la carte**. On entre
**par le grand salon**.

| Pièce (id validé) | Taille (cases de 32 px / pixels) | Contenu | Portes et liaisons |
| --- | --- | --- | --- |
| **Grand salon** (`salonMoselle`) | 24×16 (768×512) | Grande télé, beau canapé, beau fauteuil, belle cuisine **ouverte sur le salon**, belle table à manger, belle étagère à souvenirs, escalier vers l'étage. **chatChoux et Choupisson** s'y tiennent. | **Entrée de la maison (décidé)** : porte de la carte extérieure ; la **sortie de la maison est la porte d'entrée, mur sud du salon** (ramène devant la porte). **Escalier** vers le couloir de l'étage. **Accès au jardin** (porte-fenêtre *(proposition)*). |
| **Jardin** (`jardinMoselle`) | 32×24 (1024×768) | Pommier, belle terrasse avec une table, cuisine d'extérieur, trampoline, **potager** (décor d'ambiance, voir ci-dessous). | **Accessible uniquement depuis le salon** ; la sortie du jardin ramène au salon. **Aucune liaison avec l'extérieur de la carte (décidé).** |
| **Couloir de l'étage** (`couloirMoselle`) | 22×6 (704×192) | Sert de couloir. | Arrivée de l'escalier (retour au salon). **Cinq portes** : bureau, chambre de chatChoux et Choupisson, chambre de Poulpette, deuxième chambre, salle de bain. Répartition des portes sur les murs : libre *(à fixer à l'implémentation et au dessin, aucune contrainte narrative)*. |
| **Chambre de chatChoux et Choupisson** (`chambreCouple`) | 18×12 (576×384) | Grande chambre : **étagère à souvenirs** (une autre que celle du salon), **grand lit king size**, **photos partout**. **Bébé-Poulpette** s'y tient. | Sortie vers le couloir. |
| **Chambre de Poulpette** (`chambrePoulpette`) | 14×10 (448×320) | **Chambre d'ami aux couleurs de la mer** (Poulpette est un animal de la mer). Aucun PNJ. | Sortie vers le couloir. |
| **Deuxième chambre** (`deuxiemeChambre`) | 14×10 (448×320) | « C'est une deuxième chambre » (brouillon : aucun détail). **Petit-Choupisson** s'y tient. | Sortie vers le couloir. |
| **Bureau** (`bureauMoselle`) | 14×10 (448×320) | **Grand bureau au fond**, avec le **PC fixe noir de Choupisson** et le **PC portable gris de chatChoux**. Aucun PNJ. | Sortie vers le couloir. |
| **Salle de bain** (`salleDeBain`) | 12×9 (384×288) | **Super moderne**, avec **douche** et **baignoire**. Aucun PNJ. | Sortie vers le couloir. |

Les tailles de pièces sont celles du brouillon (pour repère : maison de
Poulpette 14×9, Rotomagus 20×13, Normandie 60×44). En mode peint, la taille
dessinée de chaque carte doit valoir exactement la carte en pixels monde
(voir `CLAUDE.md`, « Cartes peintes »).

**Convention de sortie** *(proposition, même principe que l'Appartement
miteux et la Chambre 44)* : chaque pièce de l'étage ressort sur le couloir ;
le couloir ressort sur le salon par l'escalier ; le salon ressort devant la
porte de la maison ; le jardin ressort sur le salon. On ne ressort jamais
directement de la pièce la plus profonde vers la rue.

**Décors tapables d'ambiance** *(proposition, optionnels, sans objet ni
quête, suivi en mémoire comme les décors de DLR, rien en sauvegarde)* :
pommier, trampoline, cuisine d'extérieur, étagères à souvenirs (salon et
chambre du couple), télé, les deux PC du bureau. Textes
non écrits ; à demander au `narrative-designer` si l'utilisateur les veut.

**Potager du jardin (décor d'ambiance, décision de l'utilisateur)** : « un
potager dans le jardin de chatChoux et Choupisson ». Aucune quête, aucun objet
ramassable, rien en sauvegarde, non tapable. Un enclos de **7×7 cases aux cases
x 16-22, y 5-11** (au nord-est de la terrasse, entre elle et le pommier), fermé
par une **clôture basse** (22 tuiles `GardenFence`) ouverte à deux entrées :
**ouest (16, 8)** et **sud (19, 11)**. Dedans, deux **allées de terre battue**
en croix (colonne 19, rangée 8) et **quatre carrés surélevés de 2×2** (bois,
terre brune), solides : **tomates** rouges sur tuteurs (17-18, 6-7), **salades**
vert clair (20-21, 6-7), **carottes** à collets orange et fanes vertes
(17-18, 9-10), **haricots** grimpants sur deux piquets (20-21, 9-10). Hors de
l'enclos : une **brouette** (15, 10) et un **arrosoir** (21, 12), solides. Tout
le reste du jardin et toutes les allées restent atteignables à pied depuis la
porte-fenêtre. Tuiles ajoutées : `GardenFence` (95), `VegTomato` (96),
`VegSalad` (97), `VegCarrot` (98), `VegBeans` (99), `Wheelbarrow` (100),
`WateringCan` (101).

**Voitures tapables (décision de l'utilisateur, remplace « décor non
tapable »)** : un tap sur le **Renault Captur gris** (cases (46-47, 29),
`Tile.CarGrey`) ou la **Peugeot 208 anthracite** (cases (53-54, 29),
`Tile.CarAnthracite`) ouvre une boîte d'ambiance, sans quête ni objet. Les
voitures restent **solides**. Règle (celle des décors de DLR) : le tap doit
tomber dans la zone de la voiture élargie d'une demi-tuile et Poulpette se
trouver à moins d'une tuile de cette zone ; points d'appui à pied dans la
cour : (46, 28) pour le Captur, (53, 28) pour la 208. Premier tap : texte
complet ; retap : variante courte ; suivi en **mémoire** (un `Set`, rien en
sauvegarde, tout se rejoue au rechargement). Textes (≤ 120 caractères) :

- **Le Renault Captur** : « Le Captur gris : un coffre immense, des sièges
  moelleux. La voiture des grands déménagements. » / « Poulpette y a voyagé
  sur une pile de cartons, ventouses collées au pare-brise. » / « Choupisson
  y a oublié sa veste, évidemment. Le siège arrière en parle encore. »
  Retap : « Poulpette tapote la portière. Pour une fois, c'est elle qui est
  arrivée la première. »
- **La Peugeot 208** : « Petite, vive, anthracite : la Peugeot 208 adore les
  virages. Poulpette, beaucoup moins. » / « Sur la route des vacances, radio
  à fond : tout le monde chantait faux, même la pieuvre. » / « Un soir de
  pluie, tout le monde est rentré trempé en riant. Le siège avant sèche
  encore. » Retap : « Poulpette fredonne le refrain du voyage. La 208 se
  tait, mais ses phares ont l'air de sourire. »

**Les personnages de la carte** : chatChoux et Choupisson (grand salon),
Bébé-Poulpette (chambre de chatChoux et Choupisson), Petit-Choupisson
(deuxième chambre). Fiches en section 2. **Ils sont dessinés en dernier**,
après tout le reste de la carte (voir ROADMAP.md).

**Scène finale et fin du jeu** : voir section 6 (« Fin du jeu »). L'écran de
fin s'appelle **« Fin »** ; une cinématique de fin est prévue dans une v2
(hors périmètre).

---

## 5. Liaisons entre les cartes

Voyage par **Le Bato** (îles/Normandie) ou par **le bus** (Normandie ↔
Luxembourg-Ville ↔ DLR ↔ Audun-le-Tiche ↔ Port de Sóller ; toutes implémentées
en placeholders), embarqués depuis un point fixe de chaque carte, et par
**la carte du monde** (« La Mer des Bulles »), un seul et même écran pour
tous les trajets entre cartes, quel que soit le mode de transport — une vue
d'ensemble à marqueurs de destination tapables avec fiche de destination.
Le voyage est gratuit dans les deux sens et ne consomme aucune ressource.

**Règle générale : un lieu débloqué est accessible de partout.** Depuis
n'importe quelle carte où l'on ouvre la carte du monde (ponton, bus), tous les
lieux débloqués sont visibles et on peut y aller directement (Normandie → DLR,
Sóller → Guilis…), sans passer par les maillons intermédiaires. Seul le
déblocage compte (`revealOnly` + `WorldMapPanel.unlocked`) ; le mode de transport
(Bato ou bus) ne change que le style du marqueur et le libellé du bouton. Les
traits pointillés (Bato depuis les Guilis, chaîne de bus) restent un décor qui
raconte la géographie, pas une contrainte de trajet. Les marqueurs sont tous
posés dans la zone x ∈ [190, 770] du fond peint pour rester visibles sur tous les
écrans (le fond est centré et rogné sur les écrans larges).

```mermaid
flowchart LR
    Maison(["🏠 Maison de Poulpette<br/>intérieur"])
    Guilis(["🏝️ Île des Guilis<br/>départ, hub"])
    Dodo(["🏝️ Île du Dodo"])
    Normandie(["🌍 Normandie"])
    Appartement(["🛋️ Premier appartement<br/>intérieur"])
    Hall(["🚪 Hall d'entrée<br/>intérieur d'ESIGELEC"])
    Devoir(["🏫 Devoir surveillé<br/>intérieur d'ESIGELEC"])
    Boucherie(["🥩 Boucherie de Yoann<br/>intérieur"])
    Rotomagus(["🍽️ Rotomagus<br/>intérieur"])
    Luxembourg(["🏙️ Luxembourg-Ville"])
    Clausen(["🍸 Clausen<br/>intérieur"])
    AppartMiteux(["🏚️ Appartement miteux<br/>intérieur"])
    Chambre(["🛏️ Chambre<br/>intérieur"])
    DLR(["🏭 DLR"])
    Labo(["🔬 Laboratoire mécatronique<br/>intérieur"])
    AirBnb(["🏚️ AirBnb humide<br/>intérieur"])
    Audun(["🏘️ Audun-le-Tiche<br/>placeholders"])
    HallImmeuble(["🏢 Entrée de l'immeuble<br/>intérieur"])
    DernierApp(["🏚️ Dernier appartement<br/>intérieur, à l'étage"])
    Carrefour(["🛒 Carrefour<br/>intérieur"])
    Soller(["🏖️ Port de Sóller<br/>Majorque, placeholders"])
    Hotel(["🏨 Hôtel 5 étoiles<br/>intérieur"])
    Chambre44(["🛏️ Chambre 44<br/>intérieur"])
    Resto(["🥘 Restaurant de paëlla<br/>intérieur"])
    Final(["🌿 Est de la Moselle frontalière<br/>dernière carte, placeholders"])
    Salon(["🛋️ Grand salon<br/>intérieur, entrée de la maison"])
    Jardin(["🌳 Jardin<br/>intérieur"])
    Couloir(["🚪 Couloir de l'étage<br/>intérieur"])
    ChambreCouple(["🛏️ Chambre de chatChoux et Choupisson<br/>intérieur"])
    ChambrePoulpette(["🌊 Chambre de Poulpette<br/>intérieur"])
    DeuxiemeChambre(["🛏️ Deuxième chambre<br/>intérieur"])
    Bureau(["💻 Bureau<br/>intérieur"])
    SalleDeBain(["🛁 Salle de bain<br/>intérieur"])

    Maison <-->|porte| Guilis
    Guilis <-->|Le Bato| Dodo
    Guilis <-->|Le Bato| Normandie
    Normandie <-->|porte| Appartement
    Normandie <-->|porte| Hall
    Hall <-->|porte| Devoir
    Normandie <-->|porte, débloquée par le DST de math| Boucherie
    Normandie <-->|porte, débloquée par la terrine| Rotomagus
    Normandie <-->|bus, débloqué par Dédé| Luxembourg
    Luxembourg <-->|porte| Clausen
    Luxembourg <-->|porte, débloquée par la clé| AppartMiteux
    AppartMiteux <-->|porte| Chambre
    Luxembourg <-->|bus, débloqué après Petit-Choupisson| DLR
    DLR <-->|porte| Labo
    DLR <-->|porte, débloquée par la clé de la table de pique-nique| AirBnb
    DLR <-->|bus, débloqué par Christof| Audun
    Audun <-->|porte| HallImmeuble
    HallImmeuble <-->|escalier| DernierApp
    Audun <-->|porte| Carrefour
    Boulangerie(["🥖 O PÉTRIN D'AUDUN<br/>intérieur, facultatif"])
    Audun <-->|porte, facultative| Boulangerie
    Audun <-->|bus, proposé après la lettre de la boîte aux lettres| Soller
    Soller <-->|porte, débloquée par la paëlla| Hotel
    Hotel <-->|porte| Chambre44
    Soller <-->|porte| Resto
    Chambre44 -->|fondu, avec Bébé-Poulpette, aller simple jusqu'à la fin| Final
    Monde(["🗺️ Carte du monde<br/>lieux débloqués"])
    Final <-->|arrêt de bus, actif seulement après la fin| Monde
    Final <-->|porte, entrée de la maison| Salon
    Salon <-->|porte-fenêtre| Jardin
    Salon <-->|escalier| Couloir
    Couloir <-->|porte| ChambreCouple
    Couloir <-->|porte| ChambrePoulpette
    Couloir <-->|porte| DeuxiemeChambre
    Couloir <-->|porte| Bureau
    Couloir <-->|porte| SalleDeBain
```

Toutes les liaisons du diagramme sont **implémentées** (placeholders), y
compris la dernière carte et ses huit pièces (« Est de la Moselle
frontalière » : extérieur, maison de chatChoux et Choupisson ; liaisons
déclarées dans `GameMap.links`). Le retour
Port de Sóller → Audun-le-Tiche en bus est prévu par symétrie avec les
cartes précédentes ; la dernière carte est atteinte par fondu depuis la
chambre 44 (voir point 13). **Retour (décidé)** : la dernière carte a un
**arrêt de bus actif seulement après la fin**, qui ouvre la carte du monde
(« Carte du monde » ci-dessus : tous les lieux débloqués, comme partout). Les
ids de pièces ci-dessus sont **validés** (voir section 4).

Le Premier appartement, le Hall d'entrée, « Devoir surveillé » (les deux
derniers formant l'intérieur d'ESIGELEC), la Boucherie de Yoann, le
Rotomagus, Clausen et l'Appartement miteux (entrée et chambre) sont des
cartes à part entière (`ApartmentInterior.ts`, `EsigelecHallInterior.ts`,
`DevoirSurveilleInterior.ts`, `BoucherieInterior.ts`, `RotomagusInterior.ts`,
`ClausenBarInterior.ts`, `AppartementMiteuxInterior.ts`,
`AppartementMiteuxChambreInterior.ts`), au même principe que la maison de
Poulpette : une porte fait entrer, une sortie (mur sud) fait ressortir juste
avant la porte franchie. Pour l'appartement, la Boucherie, le Rotomagus et
Clausen, ça ramène directement à leur carte extérieure (Normandie ou
Luxembourg-Ville) ; pour ESIGELEC et l'Appartement miteux, ça remonte d'une
carte à la fois (Devoir surveillé → Hall d'entrée → Normandie ; Chambre →
entrée → Luxembourg-Ville), jamais directement de la pièce la plus profonde
à la rue.

Ordre de découverte du joueur :

1. **Île des Guilis** dès le début de partie (spawn initial), avec accès
   immédiat à l'intérieur de la **maison** par la porte.
2. Le ponton et Le Bato sont visibles dès le début mais **verrouillés** :
   tant que la quête du voyage n'est pas lancée, taper dessus affiche un
   message qui explique juste que rien ne se passe encore (« Le Bato dort au
   ponton. Il attend une bonne raison de partir. »).
3. **Île du Dodo** ne devient accessible (Le Bato débloqué, carte du monde
   ouverte sur cette destination) qu'après avoir terminé la quête
   « Bienvenue chez les Guilis » et parlé à la Grosse Marmotte une fois de
   plus, qui lance la quête du voyage.
4. Une fois débarquée sur l'île du Dodo, Poulpette peut reprendre Le Bato à
   tout moment pour rentrer aux Guilis, et inversement — aucune île ne se
   « referme » après une première visite.
5. **Normandie**, la troisième carte, s'ouvre après la révélation de la
   Grosse Marmotte (voir section 1) : Poulpette y suit la piste de chatChoux
   et Choupisson. Sa côte nord donne sur la Mer des Bulles (voir section 4),
   donc on s'y rend **au Bato**, comme pour l'île du Dodo, débarquement au
   ponton nord de Normandie (`Normandie.ts::boatSpot`). Une fois débarquée,
   Poulpette peut reprendre Le Bato pour repartir, même logique que les
   deux îles précédentes.
6. Contrairement au ponton/Bato (point 2 ci-dessus) et à l'île du Dodo
   (visible avec un cadenas 🔒 dès le début), **Normandie n'apparaît pas du
   tout sur la carte du monde** tant que la quête « Cap sur la Normandie »
   n'a pas atteint son étape 2 (révélation de la Grosse Marmotte) : ni
   marqueur, ni trait de route vers elle. Une fois débloquée, elle apparaît
   directement disponible (jamais verrouillée-visible) (`WorldMapPanel.ts::revealOnly`).
7. Sur la carte du monde, les traits pointillés sont groupés par mode de
   transport : ceux du Bato partent tous de **l'île des Guilis**, le hub
   (Guilis↔Dodo, Guilis↔Normandie) ; ceux du bus partent de **Normandie**
   (Normandie↔Luxembourg-Ville), un hub distinct puisqu'on ne rejoint pas
   Luxembourg-Ville par bateau (`WorldMapPanel.ts::drawRoutes`). C'est un
   **décor** : le voyage direct est possible de partout entre lieux débloqués
   (voir la règle générale au début de cette section).
8. **Luxembourg-Ville**, la quatrième carte, s'ouvre une fois **Dédé**
   rencontré au Rotomagus (voir section 1 et 6) : le bus apparaît en
   Normandie, et Luxembourg-Ville apparaît directement disponible sur la
   carte du monde (jamais verrouillée-visible, même principe que Normandie —
   `WorldMapPanel.ts::revealOnly`). Elle se rejoint **au bus**, marcher sur sa
   tuile ouvre la carte du monde exactement comme Le Bato
   (`Tile.Bus` ∈ `PORTAL_TILES`). Une fois débarquée à la Gare centrale,
   Poulpette peut reprendre le bus à tout moment pour rentrer en Normandie,
   même logique que les îles et Le Bato.
9. Contrairement au ponton/Bato (point 2 ci-dessus), le bus **n'apparaît pas
   du tout** sur aucune des deux cartes tant que Dédé n'a pas été rencontré :
   ni tuile, ni marqueur — une simple case d'herbe/de pavé avant ça
   (`Normandie.ts::unlockBus`). La Gare centrale de Luxembourg-Ville, elle,
   a son bus en permanence dès l'arrivée : rien à débloquer côté retour.
10. **DLR**, la cinquième carte, **implémentée (placeholders)**. Elle s'ouvre une fois
    Petit-Choupisson rencontré à Belval et le panneau des départs de la Gare
    centrale lu (`capLuxembourg.step` 5, déjà implémenté) : à cet instant
    Poulpette « a le choix » — retourner en Normandie (ça ne fait rien) ou
    débloquer DLR. Comme Normandie et Luxembourg-Ville, DLR **n'apparaît pas
    du tout** sur la carte du monde avant (`revealOnly`), puis apparaît
    directement disponible. On s'y rend **en bus**, depuis la Gare centrale
    de Luxembourg-Ville (marcher sur la tuile du bus ouvre la carte du
    monde, comme partout) ; une fois débloquée, DLR est aussi visible et
    joignable directement depuis Normandie ou n'importe quelle autre carte.
    À DLR, le bus est à l'**arrêt de bus** au
    sud-est, présent en permanence : Poulpette peut le
    reprendre à tout moment, même logique que les cartes précédentes.
11. **Audun-le-Tiche**, sixième carte, **implémentée (placeholders)** : c'est
    **en bus depuis DLR** que Poulpette repart (« retour dans le bus,
    direction Audun-le-Tiche »), une fois que Christof lui a révélé la
    destination (voir section 6). Elle y arrive à l'arrêt de bus d'Audun
    (présent en permanence). Même logique que les cartes
    précédentes : n'apparaît pas sur la carte du monde avant son déblocage
    (`revealOnly`), puis directement disponible.
12. **Port de Sóller** (Majorque), septième carte, **implémentée
    (placeholders)** : s'ouvre quand Poulpette a lu la **lettre de l'hôtel** dans
    la boîte aux lettres du Dernier appartement (fin de la quête du
    Propriétaire, section 6). Le bus d'Audun-le-Tiche propose alors Majorque
    (marcher sur la tuile du bus ouvre la carte du monde, comme partout).
    **Le bus va à Majorque** (pas de ferry) : fondu simple, aucune
    complication de voyage (décision de l'utilisateur).
13. **Dernière carte (Est de la Moselle frontalière)**, huitième carte,
    **implémentée (placeholders)** (voir section 4). Liaison fixée par le
    brouillon : depuis la chambre 44, une fois les retrouvailles avec
    Bébé-Poulpette faites et sa proposition acceptée, **fondu direct** vers
    cette carte (Poulpette arrive avec Bébé-Poulpette, à l'extérieur, devant
    le chemin menant à la maison, case (6, 26), validée).
    **Décisions de l'utilisateur (03/10/2026)** :
    - **Avant la fin** : aller simple. Pas de bus, pas de Bato, pas de carte
      du monde, aucun retour possible.
    - **Après la fin** (« Fin » vu, `capMoselle` done) : un **arrêt de bus**
      (`Tile.Bus`) devient actif dans la carte et ouvre la carte du monde,
      accessible de partout (règle générale) : Poulpette peut revenir finir
      légendaires et monstres.
    - **Carte du monde** : nouveau marqueur **`map_marker_moselle`** (32×32 × 3
      états, id retenu), `revealOnly`, visible de partout **une fois la
      Moselle atteinte** ; la destination ne peut être **choisie** qu'une fois
      la fin vue (avant, c'est un lieu atteint dont on ne peut pas repartir).
      Ancre **(validée)** : **(580, 372)** dans le fond 960×432 (zone x ∈
      [190, 770] ; au sud de Luxembourg-Ville (510, 300) et de DLR (637, 288),
      à plus de 55 px de tout autre marqueur ; le nom tient sous le marqueur
      avant le bord bas à 432). Le fond `world_map_bg` (et son trait de bus,
      `busFrom`) **devra être retouché par le pixel-artist** (clairière sous
      le marqueur, route), le build de `world_map_bg.lua` lit les ancres de
      `WorldMapPanel.ts`.
    - À l'intérieur de la carte, les liaisons sont celles de la maison (voir
      le diagramme).
    ⚠️ La règle du point 7 (les traits du bus partent tous de Normandie)
    n'est plus vraie avec la chaîne de bus Normandie → Luxembourg-Ville →
    DLR → Audun-le-Tiche → Port de Sóller : le trait du bus est une
    **chaîne dessinée** (`busFrom`, `WorldMapPanel.ts::drawRoutes`), plus un
    hub — purement visuelle, puisque tout lieu débloqué se rejoint
    directement. Chaque nouvelle destination demande
    aussi un marqueur de carte du monde (`map_marker_audun`,
    `map_marker_soller`, puis `map_marker_moselle`).

---

## 6. Quêtes

### Bienvenue chez les Guilis

- **Donnée par** : Grosse Marmotte, sur l'île des Guilis.
- **Carte(s)** : île des Guilis uniquement.
- **Déclenchement** : premier dialogue avec la Grosse Marmotte.
- **Étapes** :
  1. Chatouiller 3 Chats (bouton attaque).
  2. Revenir parler à la Grosse Marmotte une fois l'objectif atteint pour
     rendre la quête.
- **Récompense** : 2 Beignets de Guili + 20 XP.
- **Détail de conception** : la progression se rattrape rétroactivement — un
  joueur qui aurait déjà tué des Chats avant de
  parler à la Grosse Marmotte voit son compteur de quête se caler dessus dès
  qu'elle est acceptée, plutôt que de perdre ce qu'il avait déjà fait.

### Cap sur l'île du Dodo

- **Donnée par** : Grosse Marmotte, sur l'île des Guilis (disponible une
  fois « Bienvenue chez les Guilis » terminée).
- **Carte(s)** : île des Guilis puis île du Dodo, puis retour aux Guilis.
- **Motivation narrative** : la Fête des Bulles approche et la Grosse
  Marmotte n'a plus de cassonade pour sa pâte à beignets.
- **Étapes** (4, comme annoncé dans `ROADMAP.md`) :
  1. Parler à la Grosse Marmotte : elle débloque Le Bato et la traversée
     vers l'île du Dodo sur la carte du monde (+5 XP).
  2. Prendre Le Bato, débarquer sur l'île du Dodo et parler à la Petite
     chouette qui chante, qui indique son jardin de cassonade au nord-est.
  3. Récolter 3 Cassonades dans le jardin (5 plants disponibles, à usage
     unique chacun — de quoi se tromper une fois), puis revenir voir la
     Petite chouette qui chante pour valider cette étape : elle donne
     2 Beignets de Guili (+5 XP) et indique de rentrer voir la Marmotte.
  4. Reprendre Le Bato, rentrer sur l'île des Guilis avec au moins 3
     Cassonades en poche, et parler à la Grosse Marmotte pour rendre la
     quête.
- **Récompense finale** : 3 Cassonades consommées, 10 XP offerts. La Grosse Marmotte ne fait plus référence à la maison dans ce
  dialogue (l'amélioration de la maison est actuellement en pause, voir
  `CLAUDE.md` — inutile de la teaser tant qu'elle n'est pas réactivée).
- **Point d'attention** : si la Grosse Marmotte réclame la cassonade avant
  que le joueur ne l'ait en poche, elle le renvoie au jardin (dialogue
  dédié) plutôt que de refuser silencieusement.
- **Suite** : une fois cette quête rendue, la Grosse Marmotte pousse
  Poulpette vers la photo accrochée dans sa maison — le déclencheur de la
  quête suivante, « Cap sur la Normandie » (voir ci-dessous), plutôt qu'une
  révélation directe à ce moment-là.
- ⚠️ **Note technique** : un des messages d'accroche affiché en jeu au
  lancement de cette quête dit encore « Cap sur l'île des Ronrons » — un
  reliquat du nom de carte d'avant son renommage en « île du Dodo »
  (`CLAUDE.md`, section « Renommages »). Le nom canonique de la quête et de
  la carte est bien **île du Dodo** ; ce texte est à corriger dans le code
  au prochain passage sur ces dialogues.

### Cap sur la Normandie

Suite directe du fil chatChoux/Choupisson (voir section 1) : la première
concrétisation du mécanisme « raté de peu » façon Mario.

- **Donnée par** : Grosse Marmotte, sur l'île des Guilis (disponible une
  fois « Cap sur l'île du Dodo » terminée).
- **Carte(s)** : île des Guilis, maison de Poulpette, puis Normandie.
- **Déclenchement** : pas un dialogue direct — voir « Étapes » ci-dessous,
  le vrai déclencheur est le deuxième tap sur la photo de la maison.
- **Étapes** :
  1. La Grosse Marmotte, dès que « Cap sur l'île du Dodo » est terminée,
     dit à Poulpette qu'elle aime bien la photo accrochée chez elle et
     qu'elle devrait aller la revoir (indice donné une seule fois).
  2. De retour chez elle, Poulpette tape sur la photo : elle se souvient que
     ça fait longtemps qu'elle n'a pas vu chatChoux et Choupisson. C'est ce
     souvenir qui lance la quête pour de bon.
  3. Poulpette retourne voir la Grosse Marmotte lui demander si elle sait où
     ils sont. La Marmotte répond qu'elle les a vus pour la dernière fois en
     Normandie, dans leur appartement, et débloque Le Bato vers cette
     destination (+5 XP).
  4. Poulpette prend Le Bato, débarque en Normandie (voir section 5) et
     entre dans le **Premier appartement** — l'ancien appartement de
     chatChoux et Choupisson (voir section 4) : ils ont déménagé. Une note
     sur la table blanche (« Diplôme ESIGELEC — à récupérer ! ») pousse
     Poulpette vers l'ESIGELEC.
  5. Poulpette entre dans le **Hall d'entrée** d'ESIGELEC et y trouve
     **Geoffrey** (voir section 2), un ami de chatChoux et Choupisson. Il lui
     apprend qu'ils viennent tout juste de finir leurs études et ne sont donc
     plus là — encore un « raté de peu ».
- **Fin de ce tronçon** : la quête reste **active** une fois Geoffrey
  rencontré (`capNormandie.step = 4`) — aucune récompense finale, aucune
  clôture pour l'instant. **Reste à écrire par l'utilisateur** : la suite de
  l'arc après cette révélation.

### La Boucherie de Yoann

Pas une quête suivie dans le Sac (pas de nouvel état dans `capNormandie` ni
de quête dédiée) : une scène optionnelle, débloquée par un objet plutôt que
par une étape de quête — même mécanique de « raté de peu » que Geoffrey,
sans allonger « Cap sur la Normandie ».

- **Déclencheur** : le DST de math de chatChoux en poche (`inventory.dst_math`,
  récupéré dans « Devoir surveillé », voir section 3). Dès que Poulpette
  l'a, la porte de la **Boucherie de Yoann** (voir section 4) devient un vrai
  portail — avant ça, elle reste fermée.
- **Scène** : Poulpette entre, s'approche de l'étale ; **Yoann** (voir
  section 2) est de l'autre côté, dans l'arrière-boutique. Poulpette lui
  décrit chatChoux et Choupisson ; il répond que ça fait longtemps qu'il ne
  les a pas vus, puis lui offre une **terrine** (objet légendaire, voir
  section 3) — cadeau pour la route, la première fois seulement.
- **Ensuite** : reparler à Yoann, il s'excuse d'avoir des clients et lui
  souhaite bonne chance.
- **Suite** : la terrine débloque la porte du **Rotomagus** (voir
  ci-dessous), où la piste continue.

### Le Rotomagus

C'est là que Poulpette retrouve la piste de chatChoux et Choupisson (voir
section 1) — la suite directe de la scène chez Yoann. Comme pour la
Boucherie, pas une quête suivie dans le Sac : débloqué par un objet, pas par
une étape de `capNormandie`.

- **Déclencheur** : la terrine de Yoann en poche (`inventory.terrine`, voir
  ci-dessus). Dès que Poulpette l'a, la porte du **Rotomagus** (voir
  section 4) devient un vrai portail — avant ça, elle reste fermée.
- **Implémenté** : l'intérieur du restaurant (grands frigos à viande,
  plusieurs tables doubles pour les clients, voir section 4), et **Dédé**,
  le serveur, toujours présent une fois la porte débloquée (même principe
  que Yoann derrière l'étale).
- **Scène** (`Game.ts::talkToDede`, 9 répliques) : Dédé s'étonne qu'une
  pieuvre vienne dans un restaurant de viande ; Poulpette décrit chatChoux et
  Choupisson. Dédé les reconnaît aussitôt et se souvient les avoir entendus
  dire que c'était leur dernier repas ici en tant qu'étudiants, avant de
  partir à l'étranger. Poulpette, triste, demande s'il se souvient d'autre
  chose : il a entendu **Choupisson** — et lui seul — parler du
  **Luxembourg**, un petit pays pas bien loin, pas difficile d'y retrouver
  quelqu'un vu comme c'est petit. De chatChoux, Dédé n'a en revanche aucune
  idée où elle est partie : sa destination reste un mystère total jusqu'à ce
  que Petit-Choupisson la révèle à Belval (voir « Cap sur le Luxembourg »
  ci-dessous).
- **Ensuite** : reparler à Dédé, une seule réplique de regret.
- **Suite** : une fois ce dialogue terminé, **un bus apparaît** entre le
  Rotomagus et l'enclos des Vaches (`Normandie.ts::unlockBus`, `Tile.Bus`) —
  Le Bato ne va pas jusqu'au Luxembourg, il faut un autre moyen de transport.
  Luxembourg-Ville apparaît alors sur la carte du monde (voir section 5).

### Cap sur le Luxembourg

Suite directe de la scène du Rotomagus : Poulpette prend le bus pour
Luxembourg-Ville, sur la piste de Choupisson. Contrairement à la Boucherie et
au Rotomagus, c'est une **quête suivie dans le Sac**
(`SaveData.quests.capLuxembourg`, `SAVE_VERSION` 9).

- **Donnée par** : personne — se déclenche toute seule à l'arrivée à
  Luxembourg-Ville (`Game.ts::travelTo`, comme l'arrivée en Normandie).
- **Carte(s)** : Normandie (le bus), puis Luxembourg-Ville et ses intérieurs.
- **Étapes** (`capLuxembourg.step`, 0 à 5) :
  1. Poulpette monte dans le bus à Normandie et débarque à la Gare centrale
     de Luxembourg-Ville (+ dialogue d'arrivée, une seule fois).
  2. Poulpette trouve **Clausen** ; sur une table au fond de la salle, la
     veste de Choupisson et la **clé de l'appartement miteux** (voir
     section 3) — « quelle tête en l'air, Choupisson ! ». **Charel**, le
     barman, ne donne rien lui-même : il parle en luxembourgeois, Poulpette
     ne comprend rien et le laisse tranquille (pur décor).
  3. La clé ouvre l'**Appartement miteux** : une entrée/cuisine minuscule et
     sale, sans salon, puis une chambre elle aussi minuscule (un lit sans
     drap, un bureau). Sur le bureau, une note griffonnée : « Stage
     terminé ! », de l'écriture pressée de Choupisson. Encore raté de peu.
  4. Une fois la note lue, **Petit-Choupisson** (un ami commun) apparaît à
     **Belval**. Il revient de DLR — là où était chatChoux — et commence à
     en dire plus, mais Poulpette ne le laisse pas finir : décidée, elle
     part pour l'Allemagne. Il abandonne, amusé, et lui souhaite bonne
     chance.
  5. De retour à la Gare centrale, sur le bus (celui qui ramène en
     Normandie) : un panneau des départs affiche désormais **DLR** — le
     choix est ouvert, pour une prochaine session (DLR n'est pas
     implémenté, voir section 4). Poulpette peut aussi bien retourner en
     Normandie sans rien faire de plus.
- **Fin de ce tronçon** : la quête reste **active** une fois l'étape 5
  atteinte — aucune récompense finale, aucune clôture, même principe que
  « Cap sur la Normandie » à son époque. **Suite** : DLR, écrit et **implémenté (placeholders)** — voir « Cap sur DLR » ci-dessous.

### Cap sur DLR

Suite directe de « Cap sur le Luxembourg » : Poulpette part pour
l'Allemagne, sur la piste de chatChoux. ✅ **Implémentée avec des placeholders** (`SaveData.quests.capDlr`, dialogues provisoires marqués `TODO(narrative)` dans `Game.ts`) ; Enchaînement d'après la version de l'utilisateur
(`brouillon-histoire.md`) ; **dialogues non écrits** (retirés par
l'utilisateur), à demander au `narrative-designer` le moment venu. Le **nom
de la quête** (« Cap sur DLR », dans la lignée de « Cap sur le
Luxembourg ») et le découpage en étapes sont **proposés** par le
`narrative-designer`, pas encore validés.

- **Donnée par** : personne — se déclencherait toute seule à l'arrivée à DLR,
  comme « Cap sur le Luxembourg » à Luxembourg-Ville *(proposition)*.
- **Carte(s)** : Luxembourg-Ville (Gare centrale, départ), DLR, ses
  intérieurs (Laboratoire mécatronique, AirBnb humide), puis le bus vers
  Audun-le-Tiche.
- **Prérequis** : « Cap sur le Luxembourg » à l'étape 5 — Petit-Choupisson
  rencontré, panneau des départs de la Gare centrale lu (déjà implémenté).
- **Étapes** *(proposées)* :
  1. Poulpette arrive à DLR par le bus (arrêt de bus, sud-est) et
     « s'empresse d'explorer ce site de recherche ».
  2. Dans le **Laboratoire mécatronique** (ouvert dès le début), elle croise
     **Christof** (voir section 2). Elle lui demande dans un anglais
     approximatif si chatChoux est ici ; il rigole et veut bien l'aider, à
     condition qu'elle règle le souci de **Kehrbot** et de **Chariot fou**.
  3. Poulpette **nettoie la carte** : chatouiller les 4 Kehrbots et les 2
     Chariots fous (6 monstres au total).
  4. Christof, une fois la carte nettoyée, dit qu'**Anaelle** (chatChoux) était
     sa stagiaire, super compétente, qu'elle l'aimait bien, et qu'elle a
     fini son stage et est partie avec Choupisson à **Audun-le-Tiche**.
     Poulpette se dit que c'est sans doute ce que Petit-Choupisson voulait
     dire avant qu'elle ne l'interrompe. *(L'utilisateur écrit « Christof
     dit » : on suppose que Poulpette retourne lui parler ; à confirmer.)*
  5. « Retour dans le bus, direction Audun-le-Tiche » : Poulpette reprend le
     bus à l'arrêt de bus de DLR (Audun-le-Tiche devient disponible).
- **Hors quête, optionnel** : l'**AirBnb humide**. Poulpette prend la clé sur
  la table de pique-nique, dehors à côté du labo, ouvre la porte de
  l'AirBnb humide et y trouve le **PC avec Minecraft** (objet légendaire, voir
  section 3). Rien dans la version de l'utilisateur n'en fait une étape de
  la quête ni un prérequis du départ pour Audun-le-Tiche (point ouvert).
- **Fin de ce tronçon** : encore un « raté de peu » — chatChoux et Choupisson
  viennent de repartir pour Audun-le-Tiche.
- **Récompense** : non précisée par l'utilisateur (XP à fixer avec le
  game-master ; les objets légendaires sont ramassés en jeu, pas remis en
  fin de quête).

**Choix par défaut retenus à l'implémentation** (l'utilisateur peut les
changer ; détail dans ROADMAP.md, section DLR) :
- Étapes du code : 1 arrivée à DLR ; 2 Christof rencontré ; 3 carte nettoyée
  (compteurs 4 Kehrbots + 2 Chariots fous, comptés aux étapes 1 et 2, respawn
  normal jusque-là ; à 4/2, DLR se vide sans respawn) ; 4 retour à Christof
  (15 XP), qui révèle qu'Anaelle est partie à Audun-le-Tiche ; 5 retour au bus
  de DLR, direction Audun-le-Tiche. La quête passe à `done` à la première
  arrivée à Audun-le-Tiche (le bus de DLR y mène désormais).
- Chariot fou chatouillé comme les autres monstres (« Arrêt d'urgence ! »),
  Kehrbot « Mise en veille… » avec un bip triste.
- L'AirBnb humide (clé de la table de pique-nique, puis PC) est hors quête.
- Christof : répliques en français avec le marqueur « (en anglais) » ;
  Poulpette dit « Dou you no ife chatChoux ize ici ? » (gag voulu). Tous les
  textes de DLR sont provisoires (`TODO(narrative)`).
- Carte du monde : le trait de bus Luxembourg → DLR suit la route peinte
  (Luxembourg-Ville en (510, 300), DLR en (637, 288) dans le fond) ; DLR est
  visible et joignable de partout dès qu'elle est débloquée (voir section 5).

### Cap sur Audun-le-Tiche

Suite directe de « Cap sur DLR » (dont l'étape 5 est le départ en bus).
✅ **Implémentée avec des placeholders** (`SaveData.quests.capAudun`). Nom de la quête, étapes et quête du
Propriétaire sont **figés** (décisions de l'utilisateur du 1er octobre 2026 ;
les anciennes propositions A à D — courrier perdu, tarte à la mirabelle,
courses, quartier tranquille — sont **rejetées** et supprimées).

- **Donnée par** : personne — se déclenche toute seule à l'arrivée à
  Audun-le-Tiche, comme « Cap sur DLR ».
- **Carte(s)** : Audun-le-Tiche, le Dernier appartement (et le Carrefour,
  hors quête), puis le bus vers Majorque.
- **Prérequis** : « Cap sur DLR » à l'étape 5 (bus pris à DLR).
- **Étapes** :
  1. Poulpette arrive à Audun-le-Tiche. Elle ne s'y sent pas bien du tout,
     mais garde son courage (message d'arrivée à usage unique, `firstTime`).
  2. Elle entre dans le **Dernier appartement** et parle au **Propriétaire**.
     Il lui apprend que chatChoux et Choupisson ont rendu l'appartement, et
     lui **donne la clé de la boîte aux lettres**.
  3. Elle redescend l'escalier jusqu'à l'**entrée de l'immeuble** (rez-de-chaussée,
     intérieur `hallImmeuble`), où elle ouvre la **boîte aux lettres** avec la clé : elle y trouve
     la **lettre de demande de satisfaction de l'hôtel 5 étoiles de Port de
     Sóller (Majorque)**, adressée à chatChoux et Choupisson. Elle comprend
     qu'elle doit aller à Majorque.
  4. Elle retourne au bus : **Majorque est directement proposé** (Port de
     Sóller devient disponible sur la carte du monde dès la lettre lue).
- **Décision : la clé est donnée directement**, à la fin du dialogue, sans
  petite action préalable. Le « geste » de la quête est de se rendre à la
  boîte aux lettres et de l'ouvrir : on reste léger (3 minutes de bus).
  Le Propriétaire n'est pas revu pour « rendre » la quête : elle se termine
  à la lecture de la lettre (il a juste une réplique d'après).
- **Hors quête, optionnel** : le **Carrefour** et son **Plant de tomate
  cerise** (objet légendaire, section 3) ; les monstres de la carte
  (Droguées, Guêpes de mirabelle) hors zones de quête.
- **Fin de ce tronçon** : encore un « raté de peu » — ils ont rendu
  l'appartement, et leur courrier vient de Majorque.
- **Récompense** : XP à fixer avec le game-master ; la vraie récompense
  narrative est la piste de Majorque. Pas de Beignet obligatoire.

### Commerces facultatifs : « O PÉTRIN D'AUDUN » et « Gelats Sóller »

Deux petits contenus **hors histoire** (aucune incidence sur les cinq quêtes
« Cap sur… »), validés par l'utilisateur le 10 octobre 2026. ✅ **Implémentés
en placeholders** (`BoulangerieAudunInterior.ts`, `Audun.ts`, `Soller.ts`,
`Game.ts::talkToBoulangere` / `talkToGlacier` / `countCommerceKill`,
`SAVE_VERSION` 14). Tous les textes sont provisoires (`TODO(narrative)`).

**La boulangerie d'Audun-le-Tiche — « O PÉTRIN D'AUDUN »**
- La **Boulangère** n'a plus de mirabelles à cause des Guêpes de mirabelle.
  Première conversation : la quête démarre (3 répliques).
- **Mirabelles** (`mirabelle`, empilable) : **lâchées à 100 % par les Guêpes de
  mirabelle** chatouillées, tant que la quête n'est pas rendue et que le Sac
  n'en contient pas déjà 3 (on peut donc chasser avant d'avoir parlé). Rien à
  ramasser dans le verger.
- **Remise** (3 mirabelles) : les mirabelles quittent le Sac, la **Tarte aux
  mirabelles** (`tarte_mirabelle`, soin +3 PV au tap dans le Sac) y entre,
  +10 XP. Avec 3 mirabelles à la première visite, remise enchaînée. Ensuite :
  réplique de boucle.
- Suivi : `quests.boulangerie` (`stage`, `step` 0/1/2).

**Le stand de glace de Port de Sóller — « Gelats Sóller »**
- Le **Glacier** (derrière son stand, extérieur) : des Touristes squattent sa
  terrasse. Quête : chasser **2 Touristes**, comptés **après** l'acceptation.
- **Remise** : **Glace à l'orange** (`glace_orange`, soin +2 PV), réplique sur
  les oranges de Sóller, +10 XP. Ensuite : réplique de boucle.
- Suivi : `quests.glacier` (`stage`, `step` 0/1/2, `touristes` 0 à 2).
- Journal de quêtes : les deux entrées sont marquées « (facultatif) ».

**Dialogues finaux (≤120 caractères par réplique, prêts à coller)** :

Propriétaire, **avant** (première visite, 5 répliques, la clé est remise à la
fin) :
```ts
["Poulpette : Bonjour ! Je cherche un couple, chatChoux et Choupisson.",
 "Hmm, hmm. Un couple ? Oui, ils sont partis ce matin.",
 "Hmm, hmm. Ils ont rendu l'appartement. Il est tout vide.",
 "Mais leur courrier arrive toujours. Tiens, la clé de la boîte.",
 "Elle est en bas, dans l'entrée. Regarde dedans, petite pieuvre."]
```
Message système à la remise : « Tu as reçu : Clé de la boîte aux lettres. »

Propriétaire, **pendant** (reparlé avant d'avoir lu la lettre) :
```ts
["Hmm, hmm. La boîte aux lettres est en bas, dans l'entrée.",
 "Tu as la clé. Il n'y a plus qu'à tourner !"]
```

Propriétaire, **après** (reparlé une fois la lettre lue ; boucle) :
```ts
["Hmm, hmm. Une lettre de Majorque ? File vite, petite pieuvre !",
 "Le bus t'attend. Bon voyage !"]
```

Boîte aux lettres (tap, objet de décor interactif de l'entrée) :
```ts
// sans la clé
["Une rangée de boîtes aux lettres. Elles sont fermées à clé."]
// avec la clé, première ouverture : enchaîne avec la lettre ci-dessous
["La clé tourne ! Il y a une grande enveloppe dans la boîte."]
// après ouverture
["La boîte aux lettres est vide, maintenant."]
```

Lettre (s'affiche à l'ouverture, puis se relit depuis le Sac ; 5 répliques) :
```ts
["Hôtel 5 étoiles, Port de Sóller (Majorque).",
 "À l'attention de chatChoux et Choupisson.",
 "Objet : demande de satisfaction. Votre séjour vous a-t-il plu ?",
 "Dites-nous si vous avez aimé la chambre et le petit-déjeuner.",
 "Poulpette : Majorque ! C'est là qu'ils étaient ! Vite, le bus !"]
```
Message système : « Tu as reçu : Lettre de l'hôtel de Port de Sóller. »
(La lettre ne dit pas qu'ils sont partis : c'est Bébé-Poulpette qui le
révélera, voir plus bas.)

Message d'arrivée (une fois, `firstTime`) :
```ts
["Brrr… Je n'aime pas du tout cet endroit. Mais je suis courageuse !"]
```

### Cap sur Majorque

Suite de « Cap sur Audun-le-Tiche ». ✅ **Implémentée avec des placeholders** (`SaveData.quests.capMajorque` ; le fondu de la fin enchaîne sur la dernière carte, voir « Fin du jeu » plus bas ; l'ancien écran provisoire « À suivre… » a disparu). Nom,
étapes et décisions ci-dessous **figés** (utilisateur, 1er octobre 2026).

- **Donnée par** : personne — se déclenche à l'arrivée au Port de Sóller.
- **Carte(s)** : Port de Sóller, Restaurant de paëlla, Hôtel 5 étoiles,
  Chambre 44, puis fondu vers la dernière carte.
- **Prérequis** : « Cap sur Audun-le-Tiche » terminée (lettre lue, Majorque
  proposé). **Voyage** : le **bus** va à Majorque (pas de ferry, pas de
  complication) : tap sur le bus, carte du monde, **fondu simple** comme pour
  toutes les autres destinations en bus.
- **Ordre imposé, sans message** : le Restaurant de paëlla est ouvert dès
  l'arrivée (aucune carte à nettoyer, monstres facultatifs) ; la porte de
  l'**Hôtel 5 étoiles** reste fermée (`Tile.DoorClosed`, solide, aucun
  dialogue, aucun indice) tant que la **paëlla** n'est pas dans le Sac, puis
  s'ouvre (`Soller.ts::unlockHotel`, appelée au ramassage et au chargement,
  donc aussi pour une sauvegarde qui a déjà la paëlla). La Chambre 44 n'a pas
  de verrou propre : on n'y accède que par l'Hôtel. Bébé-Poulpette est déjà
  dans la chambre 44.
- **Étapes** :
  1. Poulpette arrive au Port de Sóller. Grand soleil, baie superbe.
  2. Elle explore (libre) : promenade, monstres facultatifs (**Méduse**,
     **Touriste**).
  3. **Restaurant de paëlla** (nécessaire : elle ouvre l'hôtel) : elle prend la **paëlla de poulet**
     en tapant la table ; la Serveuse s'écrie « Oh, mon prochain repas ! Viens
     là, dans mon assiette ! » ; Poulpette prend peur et s'enfuit (retour à la
     promenade, paëlla gardée, porte de l'hôtel ouverte sans message). Si
     elle revient, la Serveuse la rassure (clin d'œil validé).
  4. Dans l'**Hôtel 5 étoiles** (dont la porte vient de s'ouvrir), elle traverse le hall (réception, canapé,
     bar) et ouvre l'unique porte menant à la **chambre 44**.
  5. Dans la chambre 44, elle retrouve **Bébé-Poulpette**, sa petite sœur.
     Retrouvailles ; Bébé-Poulpette dit que chatChoux et Choupisson ont
     **quitté l'île avant elle** et sont rentrés dans l'est de la Moselle
     frontalière, et propose de rentrer ensemble.
  6. Poulpette dit oui : **fondu** direct vers la dernière carte (« Est de
     la Moselle frontalière », voir « Fin du jeu » ci-dessous ; **implémenté** :
     `Game.ts::talkToBebePoulpette` enchaîne sur `enterMap("moselle", …)`).
- **Note de design** : Bébé-Poulpette n'apparaît plus dans la chambre 44 si
  Poulpette y retourne (drapeau mémorisé dans la sauvegarde ; le fondu étant
  sans retour, le cas ne se présente qu'à la reprise d'une sauvegarde).
- **Fin de ce tronçon** : plus de « raté de peu » — chatChoux et Choupisson
  sont chez eux, la dernière carte les attend. La suite est la scène finale
  (section suivante).
- **Récompense** : XP à fixer avec le game-master.

**Dialogues (≤120 caractères, prêts à coller)** :
```ts
// arrivée (firstTime)
["Oh ! Quelle belle baie ! Ici, je me sens bien."]
// Serveuse, première fois (Poulpette a pris la paëlla)
["Serveuse : Oh, mon prochain repas ! Viens là, dans mon assiette !",
 "Poulpette : Aaah ! Je m'en vais !"]
// Serveuse, si Poulpette revient
["Serveuse : Je plaisantais, petite pieuvre ! C'était pour la paëlla !"]
// Bébé-Poulpette, chambre 44
["Grande sœur ! C'est vraiment toi ? Bloup !",
 "Poulpette : Bébé-Poulpette ! Tu m'as tellement manqué !",
 "Les deux amis sont partis juste avant moi. Bloup !",
 "Ils sont rentrés, à l'est de la Moselle, à la frontière.",
 "On rentre ensemble ? Dis oui, dis oui !",
 "Poulpette : Oui ! Allons les retrouver, toutes les deux !"]
```
(Bébé-Poulpette : très enjouée, appelle Poulpette « grande sœur », ponctue
d'un « bloup ! ». Voix validée.)

### Objets légendaires installés dans la maison (Moselle)

Les six objets légendaires de Poulpette s'installent dans la maison de
chatChoux et Choupisson (demande de l'utilisateur, 10/10/2026, répliques
provisoires `TODO(narrative)`). Tant qu'un objet n'est pas posé, son
emplacement montre une silhouette noire et un « ? » ; objet dans le Sac, un tap
lance un fondu au noir puis l'objet prend sa place (il quitte le Sac). Posé, un
tap donne une courte réplique de Poulpette. Aucune pièce nouvelle : la cuisine
est le coin cuisine ouvert du salon, l'entrée est le mur de la porte d'entrée.

| Objet | Emplacement |
| --- | --- |
| DST de math | accroché au mur du haut, chambre du couple |
| Terrine de Yoann | îlot de la cuisine ouverte (salon) |
| Paëlla de poulet | îlot de la cuisine ouverte (salon) |
| Veste de Choupisson | mur de l'entrée, à gauche de la porte (salon) |
| PC avec Minecraft | PC portable gris du grand bureau (bureau) |
| Plant de tomate cerise | carré de tomates du potager (jardin) |

### Fin du jeu — « Est de la Moselle frontalière »

Suite de « Cap sur Majorque » : la dernière carte, où le fil rouge se
referme. ✅ **Implémentée en placeholders** (branche `claude/moselle` :
cartes, quête, scène du salon, écran « Fin », retour par l'arrêt de bus ;
reste à dessiner : les cartes peintes et chatChoux et Choupisson, dessinés en
dernier). Enchaînement d'après la version de l'utilisateur
(`brouillon-histoire.md`) et décisions de l'utilisateur du 03/10/2026. Ce qui
reste marqué *(proposition)* n'est pas validé. Cette fin **a remplacé l'écran
de fin provisoire** de Port de Sóller (`FIN_PROVISOIRE`, « À suivre… » devant
l'hôtel, supprimé).

- **Nom de la quête (validé)** : « Cap sur la Moselle », dans la lignée des
  autres « Cap sur… ». **Donnée par**
  personne : se déclenche à l'arrivée, comme « Cap sur DLR ».
- **Carte(s)** : Est de la Moselle frontalière (extérieur), puis la maison de
  chatChoux et Choupisson (voir section 4 pour les huit pièces).
- **Prérequis** : « Cap sur Majorque » à l'étape 5 (proposition acceptée,
  fondu lancé).
- **Étapes** :
  1. **Arrivée par fondu** depuis la chambre 44, avec Bébé-Poulpette : une
     carte belle, verdoyante, une rivière, de magnifiques maisons. Poulpette
     et Bébé-Poulpette vont à la maison de chatChoux et Choupisson ; devant,
     une Renault Captur grise et une Peugeot 208 anthracite.
  2. Poulpette **entre par le grand salon**. Elle peut visiter librement toute
     la maison et le jardin (rien n'est verrouillé, rien à ramasser).
  3. **Bébé-Poulpette**, dans la chambre de chatChoux et Choupisson : quand
     Poulpette lui parle, elle dit qu'elle espère que Poulpette va **rester
     longtemps**.
  4. **Petit-Choupisson**, dans la deuxième chambre : Poulpette le retrouve
     là (il a donc disparu de Belval, voir spécification).
  5. **chatChoux et Choupisson**, dans le salon, sont **super contents** de
     voir Poulpette. Ils lui racontent leurs **aventures de jeunesse** et
     disent qu'ils sont **enfin heureux dans leur foyer**.
  6. **Après cette discussion**, le jeu se termine sur un écran **« Fin »**
     (décision de l'utilisateur du 03/10/2026 ; le brouillon disait d'abord
     « À suivre... »). Une **cinématique de fin est prévue dans une v2**
     (**hors périmètre actuel**, voir ROADMAP.md).
  7. **Après l'écran « Fin »** (décidé) : un tap le ferme et Poulpette **reste
     dans le salon, libre de ses mouvements**. chatChoux, Choupisson et les
     autres personnages ont une **réplique de boucle**. L'**arrêt de bus**
     de la carte extérieure devient actif : elle peut repartir par la carte
     du monde pour finir légendaires et monstres.
- **Ordre des étapes 3 et 4** : le brouillon ne dit pas s'il faut voir
  Bébé-Poulpette et Petit-Choupisson avant la discussion du salon.
  **Décision confirmée par l'utilisateur** : seule la discussion avec
  chatChoux et Choupisson déclenche la fin ; voir Bébé-Poulpette et
  Petit-Choupisson avant est facultatif, dans l'ordre que le joueur veut.
- **Écran de fin** : un écran **« Fin »** après la discussion. Forme
  *(proposition)* : fondu au noir, le mot « Fin » centré, petit son doux,
  tap pour fermer. Remplace la boîte de dialogue « Fin provisoire » actuelle
  (voir plus bas).
- **Décisions de l'utilisateur sur les points ouverts (03/10/2026)** :
  retour après la fin **oui** (arrêt de bus actif seulement après la fin,
  marqueur `map_marker_moselle` sur la carte du monde) ; sortie de la maison
  = porte d'entrée, mur sud du salon ; jardin accessible **uniquement** par
  le salon, sans sortie vers l'extérieur ; rivière en eau peu profonde qui
  ralentit sans bloquer ; **PC avec Minecraft de DLR non lié** au PC
  portable gris de chatChoux ; **veste de Choupisson non retirée du Sac**,
  aucune interaction particulière à la fin (les dialogues ci-dessous
  n'évoquent donc pas la veste) ; **voitures** : Renault Captur grise et
  Peugeot 208 anthracite (solides, **tapables** depuis la décision du
  08/10/2026, voir plus haut) ; **dialogues, nom de quête, ids
  de cartes et positions** (arrivée (6, 26), arrêt de bus (8, 42), ancre du
  marqueur (580, 372)) **validés**.
- **Fin de ce tronçon / du jeu** : plus aucun « raté de peu ». Récompense :
  non précisée (XP à fixer avec le game-master ; aucun objet, voir
  section 3).

**Dialogues : absents du brouillon, écrits par le narrative-designer et
validés par l'utilisateur (03/10/2026).** *Une passe de relecture est
possible après le déploiement en staging.* Ils respectent la règle des
120 caractères et 2 à 5 répliques par échange. La scène du salon est
découpée en **trois échanges courts** (retrouvailles, aventures, foyer) qui
s'enchaînent, plutôt qu'un seul pavé. Les aventures citées ne reprennent
que des faits déjà établis (études en Normandie, stage de Choupisson au
Luxembourg, stage de chatChoux à DLR, Audun-le-Tiche, Majorque).

```ts
// Bébé-Poulpette, chambre de chatChoux et Choupisson
["Bloup ! Regarde, il y a des photos partout !",
 "Ils sont si contents que tu sois là, grande sœur.",
 "J'espère que tu vas rester longtemps. Bloup !"]
// Bébé-Poulpette, si on lui reparle (boucle)
["Bloup ! Reste encore un peu, grande sœur."]

// Petit-Choupisson, deuxième chambre
["Ça alors ! Poulpette ! Cette fois, je finis ma phrase !",
 "À Belval, je voulais dire : ils sont partis à Audun !",
 "Mais tu les as trouvés quand même. Bravo !",
 "Moi, j'ai une chambre ici. Je ne bouge plus. Enfin... presque."]

// chatChoux et Choupisson, salon, échange 1 (retrouvailles)
["chatChoux : Poulpette ?! C'est bien toi ?",
 "Choupisson : Ma petite pieuvre ! Tu nous as retrouvés !",
 "Poulpette : Je vous ai cherchés partout ! Même à Majorque !",
 "chatChoux : Quel voyage ! Viens, assieds-toi avec nous."]
// échange 2 (aventures de jeunesse)
["chatChoux : On a fini nos études en Normandie, tu sais.",
 "Choupisson : Puis un stage au Luxembourg. Un tout petit pays !",
 "chatChoux : Et moi, un stage en Allemagne, avec plein de robots.",
 "Choupisson : Audun, bof. Mais Majorque, quel soleil !",
 "chatChoux : Quelle belle jeunesse, tous ces voyages !"]
// échange 3 (le foyer), puis fondu vers l'écran « Fin »
["Choupisson : Maintenant, on est rentrés. Enfin chez nous.",
 "chatChoux : Une maison, un jardin, un pommier, un trampoline !",
 "Choupisson : Et une chambre aux couleurs de la mer, pour toi !",
 "Poulpette : Je suis tellement contente de vous voir !",
 "chatChoux : Nous aussi. On est enfin heureux, ici."]
```
```ts
// Répliques de boucle, une fois la fin vue
// chatChoux et Choupisson (salon)
["chatChoux : Reste autant que tu veux, petite pieuvre.",
 "Choupisson : On est bien, ici. Pas besoin de partir !"]
// Petit-Choupisson (deuxième chambre)
["Ça alors ! Toujours là, Poulpette ? Moi aussi !"]
// Bébé-Poulpette (déjà écrite plus haut : « Bloup ! Reste encore un peu, grande sœur. »)
```

### Spécification d'implémentation (Est de la Moselle frontalière)

À destination du développeur. ✅ **Implémenté en placeholders** (voir
« Choix d'implémentation » à la fin de cette sous-section) ; seuls les assets
restent à faire. Ids **validés** (noms de champs ajustés au style du code).

**Cartes** (`MapId`, une classe `GameMap` chacune) : `moselle` (extérieur,
72×52), `salonMoselle` (24×16), `jardinMoselle` (32×24), `couloirMoselle`
(22×6), `chambreCouple` (18×12), `chambrePoulpette` (14×10),
`deuxiemeChambre` (14×10), `bureauMoselle` (14×10), `salleDeBain` (12×9).
Tailles en cases de 32 px (section 4). Neuf cartes : à ajouter à `MapId`, à
la liste de validation de `currentMap` dans `SaveManager.ts` et à
`travelTo`/`enterMap`.

**Portails et liaisons** : porte au centre du mur sud de la maison
(`addDoor`) → salon ; sortie du salon (mur sud) → devant la porte ; salon ↔
jardin (porte-fenêtre) ; salon ↔ couloir (tuile d'escalier, comme
`hallImmeuble` ↔ `dernierAppartement`) ; couloir → cinq portes vers les
cinq pièces ; chaque pièce ressort sur le couloir. **Aucune porte
verrouillée** (pas de `DoorClosed`). Le jardin n'a **aucune** liaison avec
l'extérieur. **Arrêt de bus** sur la carte extérieure (`Tile.Bus`, case
(8, 42), sud-ouest) : **posé seulement quand `capMoselle.step >=
2`** (fin vue), même modèle que `Normandie.ts::unlockBus` (herbe avant,
`Tile.Bus` après, aussi au chargement d'une sauvegarde qui a déjà la fin).
Pas de ponton.
**Rivière** : tuile d'eau **peu profonde** (ralentit, ne bloque pas ; modèle
des haut-fonds du Dodo), jamais d'eau profonde ni de bordure infranchissable
en travers du chemin de la maison.

**Arrivée** : le fondu de Bébé-Poulpette (`Game.ts::talkToBebePoulpette`)
enchaîne désormais sur `enterMap("moselle", spawn)` au lieu de
`enterMap("soller", …)` + `FIN_PROVISOIRE` (à supprimer). Le même fondu pose
`capMajorque.step = 5`/`done` **et** démarre la nouvelle quête, puis
`saveNow()` : l'état doit être cohérent à chaque écriture (même précaution
que le commentaire existant sur l'étape 4).

**PNJ et placement** : `chatchoux` et `choupisson` dans le salon (côte à
côte, le tap sur l'un ou l'autre lance la même scène) ; `bebe_poulpette`
dans `chambreCouple` ; `petit_choupisson` dans `deuxiemeChambre`. Les ids
`bebe_poulpette` et `petit_choupisson` existent déjà (sprites dessinés) :
`Npc` est déjà instancié par carte (`populate…`), seul le point d'apparition
est nouveau. Aucune condition d'apparition : tous présents dès l'arrivée.

**Petit-Choupisson disparaît de Belval** : `populateBelval` doit ne rien
poser quand `capMajorque.step >= 5` (déjà sauvegardé par le fondu) :
**aucun nouveau champ de sauvegarde nécessaire** pour ce point. Le retour en
bus étant possible après la fin, la disparition est **observable** (Belval
vide) : c'est cohérent, il est dans la deuxième chambre.

**Sauvegarde** *(SAVE_VERSION actuelle : 11)* : règle du projet : **bump
11 → 12** avec une migration qui donne à `capMoselle` sa valeur par défaut
`{ stage: "none", step: 0 }`, rien de plus. Nouvelle quête
`capMoselle: { stage: QuestStage, step: 0 | 1 | 2 }` (0 = pas commencée ;
1 = arrivée dans l'Est de la Moselle ; 2 = discussion du salon terminée, fin
atteinte, `stage: "done"`), sanitisation comme les autres
(`sanitizeCapMoselle`). Les anciennes sauvegardes (écran de fin provisoire)
ne sont **pas** gérées : décision de l'utilisateur (reset total des
sauvegardes de test). Autres impacts : `QUEST_DEFS` (entrée « Cap sur la
Moselle »), page `/debug` (formulaire et scénarios « Arrivée en Moselle »,
« Fin vue »).

**Déclencheur de la fin** : fin du troisième échange du salon
(`onDialogueEnd`) → `capMoselle` à `done`/2, XP éventuel, fondu au noir,
écran **« Fin »**, `saveNow()` (même modèle que le fondu de
Bébé-Poulpette). L'écran de fin est un nouvel affichage plein écran (et non
plus une boîte de dialogue). **Après l'écran (décidé)** : un tap le ferme,
Poulpette reste dans le salon, libre de ses mouvements ; chatChoux,
Choupisson, Bébé-Poulpette et Petit-Choupisson ont une réplique de boucle
(`capMoselle.step >= 2`) ; l'arrêt de bus apparaît (`unlockBus`).
**Reprise de sauvegarde après la fin** : `currentMap` reste dans la maison (ou
la carte où le joueur est parti en bus), l'arrêt de bus est déjà posé. Pas
d'écran « Fin » rejoué à la reprise. La **cinématique de fin** est **v2**,
hors périmètre.

**Carte du monde (décidé : le lieu y figure)** : `map_marker_moselle` (32×32 ×
3 états, id retenu) ; entrée `Destination` `moselle` de `WorldMapPanel.ts`,
`revealOnly`, visible de partout dès que la Moselle est atteinte
(`capMoselle.step >= 1`) mais **destination sélectionnable seulement une fois
la fin vue** (`capMoselle.step >= 2`) ; marqueur de bus (`busFrom`), comme
les autres arrêts. Arrivée par la carte du monde : au pied de l'arrêt de bus
(`Tile.Bus`), sans rejouer l'arrivée par fondu ni la quête. Ancre
**(580, 372) (validée)** dans le fond 960×432 (zone x ∈ [190, 770] ;
anciennes ancres : Guilis (360, 184), Dodo (608, 128), Normandie (256, 262),
Luxembourg (510, 300), DLR (637, 288), Audun (740, 254), Sóller (720, 95) :
aucune à moins de 55 px). **Le fond `world_map_bg` devra être retouché par le
pixel-artist** (clairière et route sous le marqueur ; `world_map_bg.lua` lit
les ancres de `WorldMapPanel.ts`). Test à étendre : `smoke_carte_monde.mjs`
(8 destinations visibles et cliquables après la fin).

**Assets** (planches déclarées dans `Sprites.ts` avec repli placeholder) :
neuf cartes peintes (2304×1664, 768×512, 1024×768, 704×192, 576×384,
448×320 ×3, 384×288 ; image = taille dessinée = taille de la carte en
pixels) ; PNJ `npc_chatchoux` et `npc_choupisson` **à dessiner en dernier,
d'après une photo fournie par l'utilisateur** (l'agent la lui demande
avant) ; `npc_bebe_poulpette` et `npc_petit_choupisson` existent ;
`map_marker_moselle` (32×32 × 3 états) et retouche de `world_map_bg` ; écran
« Fin » (texte, sans asset obligatoire). Les deux
voitures (**Renault Captur grise**, **Peugeot 208 anthracite**) : peintes dans
la carte extérieure (solides, tapables par zone sans tuile propre). Le **pont**
de bois (x 30-33, y 26-27) est peint dans cette carte, ainsi que le **potager**
dans la carte du jardin (voir ROADMAP.md). ⚠️ **Mémoire** : 2304×1664 est la plus grande carte
peinte (≈ 15 Mo décodée contre ≈ 10,8 Mo pour Normandie 1920×1408) : à
vérifier sur Android milieu de gamme (cible 60 fps, `CLAUDE.md`, règle 4).
Test de fumée : `scripts/smoke_moselle.mjs` (arrivée par le fondu,
pièces atteignables, PNJ aux bons endroits, Petit-Choupisson absent de
Belval, écran de fin).

**Choix d'implémentation (placeholders)** :
- Classes `Moselle.ts` et `MoselleInterieurs.ts` ; onze nouvelles tuiles
  (`DoorMoselle`, `DoorRoom`, `HouseMoselle`, `KitchenUnit`, `Bathtub`,
  `Shower`, `SeaRug`, `Trampoline`, `DirtPath`, `CarGrey`, `CarAnthracite`),
  puis huit tuiles ajoutées après coup : `GardenFence`, `VegTomato`,
  `VegSalad`, `VegCarrot`, `VegBeans`, `Wheelbarrow`, `WateringCan` (potager,
  95-101) et `Bridge` (102, pont de la rivière).
  Les liaisons sont déclarées par carte (`GameMap.links` : tuile -> carte et
  point d'arrivée) plutôt que codées en dur dans `checkPortals`.
- Extérieur : porte (50, 26), cour devant (50, 27), arrivée (6, 26) sur un
  chemin de terre ; arrêt de bus (8, 42) au bout d'un sentier au sud-ouest ;
  rivière en `Tile.Shallow` autour de x = 35 (x 30-33 aux rangées du chemin ;
  jamais bloquante) que le **pont** `Tile.Bridge` (x 30-33, y 26-27, 8 tuiles,
  sans ralentissement) franchit sur le chemin ; voitures : Captur grise
  (46-47, 29) et 208 anthracite (53-54, 29), solides et tapables
  (`MOSELLE_CAR_TAPS`, appuis (46, 28) et (53, 28)), de part et d'autre de
  l'allée de la porte ; dix maisons décoratives (`HouseMoselle` est réservée à la maison du
  couple) ; haie de bordure ; arbres fruitiers sur herbe dégagée.
- Salon : sortie (12, 15), escalier (20, 0), porte-fenêtre (23, 8) ;
  chatChoux (7,5 ; 11,5) et Choupisson (8,5 ; 11,5) côte à côte. Jardin :
  sortie (0, 12) ; pommier (25, 6), terrasse, cuisine d'extérieur, trampoline,
  potager (enclos x 16-22, y 5-11).
  Couloir : escalier (2, 5) au sud ; cinq portes au nord, colonnes 3 (chambre
  du couple), 7 (chambre de Poulpette), 11 (deuxième chambre), 15 (bureau),
  19 (salle de bain). Chaque pièce : sortie au centre du mur sud.
  Bébé-Poulpette (8,5 ; 5,5) dans la chambre du couple, Petit-Choupisson
  (7,5 ; 5,5) dans la deuxième chambre.
- Bébé-Poulpette **n'accompagne pas** Poulpette à l'arrivée (la spécification
  ne la place que dans la chambre du couple). Les décors tapables
  d'ambiance (optionnels, *proposition*) ne sont pas faits.
- Écran « Fin » : fondu au noir 1,4 s, mot « Fin » doré, « toucher pour
  fermer » et tap acceptés après 3 s ; en mémoire seulement.
- Carte du monde : la destination est liée visuellement à Luxembourg-Ville
  (`busFrom`) ; l'ancre y = 372 est basse : sur un écran très court, le nom
  passe à droite du marqueur au lieu d'être coupé, et sur un écran large mais
  court (2553×1177) le marqueur sort de l'image (le fond de 432 unités est
  rogné) : à revoir avec la retouche de `world_map_bg`.

### Spécification d'implémentation (Audun-le-Tiche et Port de Sóller)

À destination du développeur. Ids retenus ; noms de champs à ajuster au style
de `SaveManager.ts` (un champ par quête, comme `capDlr`).

**Sauvegarde** : bump `SAVE_VERSION` (10 → 11) avec migration ajoutant, avec
valeurs par défaut sûres, deux quêtes dans `SaveData.quests`, et
sanitisation comme les autres (`sanitizeCap…`) :
- `capAudun: { stage: QuestStage, step: number }` :
  0 = pas commencée ; 1 = arrivée à Audun-le-Tiche (quête active) ;
  2 = Propriétaire rencontré, **clé de la boîte aux lettres donnée** ;
  3 = **boîte ouverte, lettre lue** (Port de Sóller apparaît sur la carte du
  monde, `revealOnly`) ; 4 = de retour au bus, direction Majorque
  (`stage: "done"`).
- `capMajorque: { stage: QuestStage, step: number }` :
  0 = pas commencée ; 1 = arrivée au Port de Sóller ; 2 = paëlla prise /
  scène de la Serveuse vue (optionnel, redondant avec l'inventaire) ;
  3 = chambre 44 atteinte ; 4 = **Bébé-Poulpette rencontrée** ; 5 = proposition
  acceptée, fondu lancé (`stage: "done"`). **Bébé-Poulpette disparaît de la
  chambre 44 dès `capMajorque.step >= 4`** : c'est le drapeau demandé, pas de
  champ séparé.
- Les sauvegardes antérieures reçoivent `capAudun`/`capMajorque` à
  `{ stage: "none", step: 0 }`. Déblocage d'Audun-le-Tiche sur la carte du
  monde : `capDlr.step >= 5` (déjà en place). Déblocage de Port de Sóller :
  `capAudun.step >= 3`.
- Messages à usage unique (`firstTime`) : `audun_arrivee`, `soller_arrivee`.
  Pas de nouvelle clé de sauvegarde.
- Page `/debug` : ajouter les deux quêtes aux formulaires et des scénarios
  (« Arrivée à Audun-le-Tiche », « Lettre lue », « À Port de Sóller »).

**Objets** (`items.ts`, quête uniques non légendaires, `unique: true`, comme
`cle_appartement`) :
- `cle_boite_aux_lettres` — « Clé de la boîte aux lettres ». Donnée par le
  Propriétaire à la fin de son dialogue « avant » (`capAudun.step` 1 → 2).
  Une sauvegarde à `step >= 2` doit la posséder au chargement (même principe
  que la veste de Choupisson).
- `lettre_hotel_soller` — « Lettre de l'hôtel de Port de Sóller ». Reçue à la
  première ouverture de la boîte (`step` 2 → 3) ; relisible depuis le Sac
  (rejoue les répliques de la lettre).
- Légendaires déjà prévus : `plant_tomate_cerise` (Carrefour),
  `paella_poulet` (Restaurant de paëlla, prise avant l'enfuite de Poulpette).

**Cartes et interactions** :
- Audun-le-Tiche : 48×36, bâtiments accessibles = Dernier appartement et
  Carrefour (`addDoor`, porte au centre du mur sud), Arrêt de bus (bus
  permanent). Dernier appartement en deux cartes : Entrée de l'immeuble
  (`hallImmeuble`, 12×8 : objet tapable « boîtes aux lettres » sur le mur près de
  la sortie, une seule zone de tap et une seule boîte ouvrable ; ascenseur en
  panne tapable ; tuile d'escalier) puis Dernier appartement (14×9, à l'étage :
  le Propriétaire derrière son bureau, la sortie redescend au pied de l'escalier).
- Port de Sóller : 60×44, bâtiments accessibles = Hôtel 5 étoiles (+ Chambre
  44 en enfilade), Restaurant de paëlla, Arrêt de bus. Seule la porte de
  l'Hôtel est posée en `DoorClosed` (solide, sans message) jusqu'à la paëlla
  (`Soller.ts::unlockHotel`) ; le Restaurant est ouvert dès l'arrivée.
- Dernière carte : fondu depuis la chambre 44 (`capMajorque.step` 5), voir
  « Spécification d'implémentation (Est de la Moselle frontalière) ».
- Carte du monde : deux nouveaux marqueurs (`map_marker_audun`,
  `map_marker_soller`, 32×32 × 3 états, comme les autres) ; le trait de bus
  n'est plus un hub depuis Normandie mais une **chaîne** dessinée (voir section 5,
  `WorldMapPanel::drawRoutes`), purement visuelle : tout lieu débloqué est
  joignable de partout.

**Monstres** (ids dans `MONSTER_KINDS`) : `droguee`, `guepe_mirabelle` (Audun) ;
`meduse`, `touriste` (Port de Sóller). Pas de butin. Stats
et nombre de points à fixer avec le game-master ; points posés loin des
portes, du bus et de la boîte aux lettres.

**Écarts et choix à l'implémentation (placeholders)** :
- **Dernière carte** : après l'acceptation de Bébé-Poulpette, `capMajorque`
  passe à `done`, étape 5, et le fondu enchaîne sur l'Est de la Moselle
  frontalière (l'ancien écran « À suivre… », `FIN_PROVISOIRE`, est supprimé ;
  voir « Fin du jeu » et sa spécification).
- « Cap sur DLR » passe à `done` à la première arrivée à Audun-le-Tiche.
- **Droguées** : 1 dégât de contact, pas de « léger ralentissement » du joueur
  (valeur laissée à fixer). Stats des quatre monstres indicatives (ROADMAP.md).
- **Méduse** : aquatique, ne quitte jamais l'eau profonde (hauts-fonds exclus). **Touriste** : 1 dégât de
  contact, y compris pendant la ruée.
- **Gag de la Serveuse** : paëlla prise, la Serveuse s'écrie (3 répliques),
  fondu et retour devant le restaurant, paëlla gardée ; la Serveuse rassure
  si Poulpette lui reparle.
- Textes provisoires (`TODO(narrative)`) hors dialogues de la doc : accueil de
  la Serveuse, caisse et jardinerie du Carrefour, annonce du bus vers Majorque,
  fin provisoire. XP : 15 (lettre), 25 (Bébé-Poulpette).

### Questions ouvertes (Audun-le-Tiche, Port de Sóller, dernière carte)

Décidées le 1er octobre 2026 : tout ce qui précède est figé. Reste ouvert :
- **Pourquoi Bébé-Poulpette est seule dans un hôtel 5 étoiles** : volontairement
  pas expliqué (voir section 1, « Ce qui reste à inventer »).
- **Dernière carte (Est de la Moselle frontalière)** : intégrée le 03/10/2026
  (sections 1, 2, 4, 5 et « Fin du jeu » ci-dessus).
  **Tout est tranché par l'utilisateur (03/10/2026)** : retour après la fin
  (arrêt de bus + marqueur de carte du monde), écran « Fin » (cinématique en
  v2, hors périmètre), sortie, jardin, rivière, PC, veste, voitures (Captur
  grise, 208 anthracite, solides et tapables), dialogues, nom de quête, ids,
  positions, déclenchement de la fin par la seule discussion du salon,
  anciennes sauvegardes sans importance. **Aucune question ouverte.** Seule
  réserve : une **passe de relecture des dialogues est possible après le
  déploiement en staging**. Les idées marquées *(proposition)* en section 4
  (ambiance, décors tapables, porte-fenêtre, forme de l'écran « Fin ») ne
  bloquent rien.
- **Inflation des légendaires** (6 pour une amélioration qui en demande 3) :
  à trancher quand la maison redeviendra améliorable (section 3).
- **Stats des monstres** et **positions exactes** des bâtiments des deux
  cartes : à fixer avec le game-master et le senior-developer.
- Vocabulaire : ne pas dire « chez nous » avant la dernière carte (la maison
  de chatChoux et Choupisson n'est pas celle de Poulpette). Dans la dernière
  carte, « chez nous » ne vaut que dans la bouche de chatChoux et
  Choupisson ; la maison de Poulpette reste sur l'île des Guilis.

### Quêtes reportées (non implémentées)

Voir `ROADMAP.md` : marmite/recettes (cuisiner ses propres beignets) et une
commande du jour d'un PNJ (échange répétable à cooldown). Aucune de ces deux
idées n'a de nom de quête figé pour l'instant.

---

## 7. Noms figés

Liste canonique — à consulter avant de nommer quoi que ce soit de nouveau,
et à enrichir dès qu'un nom se fige.

**Personnage principal**
- **Poulpette** — l'héroïne, petite pieuvre blanche.

**Lieux**
- **Île des Guilis** — carte de départ et hub. Habitants : les Guilis.
- **Île du Dodo** — deuxième île, difficulté ★☆☆.
- **Maison de Poulpette** — intérieur jouable, accessible depuis l'île des
  Guilis.
- **La Mer des Bulles** — la carte du monde, le nom du monde dans son
  ensemble.
- **Le Bato** — le bateau, au ponton de chaque île (anciennement
  « La Coquillette »).
- **La Fête des Bulles** — évènement à venir sur l'île des Guilis, moteur de
  la quête « Cap sur l'île du Dodo ».
- **Normandie** — troisième carte, style Normandie côtière (Mer des Bulles au
  nord, bocage sur les autres bords). Atteignable au Bato depuis l'île des
  Guilis (carte du monde, voir section 5). Chaque bâtiment a une porte au
  centre de son mur sud (voir section 4), un vrai portail vers un intérieur
  jouable (Premier appartement, ESIGELEC, Boucherie de Yoann, Rotomagus) —
  ces deux derniers fermés tant que leur objet légendaire n'est pas
  récupéré (DST de math / terrine). Le **bus** vers Luxembourg-Ville apparaît
  entre le Rotomagus et l'enclos des Vaches, une fois Dédé rencontré.
- **Le bus** — moyen de transport vers Luxembourg-Ville, apparaît en Normandie
  une fois Dédé rencontré au Rotomagus (voir section 6) ; présent en
  permanence à la Gare centrale de Luxembourg-Ville pour le retour. Le Bato
  ne va pas jusque-là : Normandie a une façade sur la Mer des Bulles,
  Luxembourg-Ville non.
- **Luxembourg-Ville** — quatrième carte, ville pavée et dense, « un peu
  haussmannien à la luxembourgeoise ». Atteignable en bus depuis Normandie
  (carte du monde, voir section 5), une fois Dédé rencontré. Deux bâtiments
  accessibles (Clausen, l'Appartement miteux), deux zones simples sans
  bâtiment (Gare centrale, Belval), beaucoup de bâtiments purement
  décoratifs (voir section 4).
- **Clausen** — bar au nord de Luxembourg-Ville, ouvert dès le début.
  **Intérieur jouable** (carte `clausenBar`, 16×11 tuiles) : un alambic en
  cuivre au milieu, un comptoir avec **Charel** derrière, une table au fond
  où Poulpette trouve la clé de l'appartement miteux (voir section 6).
- **Appartement miteux** — bâtiment au sud-est de Luxembourg-Ville, façade
  rose. **Intérieur jouable en deux pièces** (entrée/cuisine `appartementMiteux`,
  chambre `appartementMiteuxChambre`, cette dernière plus petite) : la note
  « Stage terminé ! » de Choupisson s'y trouve, sur le bureau de la chambre.
  Débloqué une fois la clé récupérée à Clausen (voir section 6).
- **Gare centrale** — zone (pas un bâtiment) au sud-ouest de Luxembourg-Ville :
  point d'arrivée et de départ du bus. Un panneau des départs y évoque DLR
  une fois Petit-Choupisson rencontré (voir section 6).
- **Belval** — place (pas un bâtiment) au sud-est de Luxembourg-Ville,
  « ancienne zone industrielle rénovée en zone d'activité ». C'est là que
  **Petit-Choupisson** apparaît (voir section 6).
- **DLR** — cinquième carte, centre de recherche allemand (béton et espace
  vert, route pour voitures à l'ouest), aussi grande que Normandie.
  Atteignable en bus depuis la Gare centrale de Luxembourg-Ville, une fois
  Petit-Choupisson rencontré (voir section 5). **Implémenté (placeholders)** (écrit,
  pas dans le code). Un seul bâtiment ouvert dès le début (Laboratoire
  mécatronique), un autre débloqué par une clé (AirBnb humide), tous les
  autres inaccessibles (voir section 4). Nom de la carte tel qu'écrit par
  l'utilisateur : « DLR (Allemagne) ».
- **Laboratoire mécatronique** — bâtiment de DLR, ouvert dès le début, seul
  bâtiment du site avec une enseigne ; **Christof** s'y tient. Béton brut,
  baies vitrées, porte au milieu de la façade sud. Intérieur : béton lisse
  et bandes jaunes de sécurité, grand bras robotique, imprimante 3D,
  tableau blanc, vitrine avec un Kehrbot démonté, cafetière allemande. **Implémenté (placeholders).**
- **Audun-le-Tiche** — sixième carte, ville-village ancienne post-ère
  minière, plus petite que Normandie, où il ne fait pas beau. Atteignable en
  bus depuis DLR (voir section 5). **Implémenté (placeholders).**
- **Dernier appartement** — bâtiment accessible d'Audun-le-Tiche où se tient
  le Propriétaire, à l'étage ; chatChoux et Choupisson viennent de le rendre.
  Sa **boîte aux lettres** (au rez-de-chaussée, dans l'**Entrée de
  l'immeuble**) contient la lettre de l'hôtel de Port de Sóller.
  **Implémenté (placeholders).**
- **Entrée de l'immeuble** (`hallImmeuble`) — rez-de-chaussée du Dernier
  appartement : boîtes aux lettres, **ascenseur en panne** (panneau « Hors
  service ») et **escalier** vers l'appartement. **Implémenté (placeholders).**
- **Carrefour** — le magasin d'Audun-le-Tiche, bâtiment accessible où se
  trouve le Plant de tomate cerise. **Nom gardé tel quel** (décision de
  l'utilisateur, malgré l'enseigne réelle). **Implémenté (placeholders).**
- **O PÉTRIN D'AUDUN** — la boulangerie d'Audun-le-Tiche (nom exact, casse de
  l'enseigne), bâtiment accessible facultatif. **Implémenté (placeholders).**
- **Boulangère** *(nom du rôle)* — PNJ de O PÉTRIN D'AUDUN : quête facultative
  des mirabelles. **Implémentée (placeholders).**
- **Mirabelle** (`mirabelle`) — fruit lâché par les Guêpes de mirabelle,
  empilable, à rapporter à la Boulangère (3).
- **Tarte aux mirabelles** (`tarte_mirabelle`) — récompense de la Boulangère,
  objet de soin (+3 PV).
- **Gelats Sóller** — le stand de glace en extérieur de Port de Sóller (pas de
  bâtiment). **Implémenté (placeholders).**
- **Glacier** *(nom du rôle)* — PNJ de Gelats Sóller : quête facultative des
  Touristes. **Implémenté (placeholders).**
- **Glace à l'orange** (`glace_orange`) — récompense du Glacier, objet de soin
  (+2 PV) ; les oranges de Sóller.
- **Majorque** — nom de la destination révélée par la lettre de l'hôtel et
  proposée au bus d'Audun-le-Tiche ; la carte elle-même s'appelle
  **Port de Sóller**.
- **Port de Sóller** — septième carte, crique de Majorque (mer à gauche,
  pavé, grand soleil), aussi grande que Normandie. **Implémenté (placeholders).**
- **Hôtel 5 étoiles** — bâtiment accessible de Port de Sóller (réception,
  canapé, bar) ; une porte mène à la Chambre 44. **Implémenté (placeholders).**
- **Chambre 44** — pièce de l'Hôtel 5 étoiles où se trouve Bébé-Poulpette
  (une seule fois). **Implémenté (placeholders).**
- **Restaurant de paëlla** — bâtiment accessible de Port de Sóller, avec la
  Serveuse et la Paëlla de poulet. **Implémenté (placeholders).**
- **Est de la Moselle frontalière** — huitième et dernière carte, 72×52
  cases : belle, verdoyante, rivière, magnifiques maisons, style « jardin
  d'Éden », **sans monstre ni objet**. Atteinte par fondu depuis la chambre 44
  avec Bébé-Poulpette (voir section 5) ; arrêt de bus et marqueur de carte
  du monde actifs seulement après la fin. **Implémentée (placeholders)**
  (section 4).
- **Maison de chatChoux et Choupisson** — la très grande maison du couple,
  seul bâtiment accessible de la dernière carte, devant laquelle sont garées
  une **Renault Captur grise** et une **Peugeot 208 anthracite** (décor non
  tapable). On y entre par le grand salon. **À implémenter.**
- **Grand salon** (`salonMoselle`, 24×16) — entrée de la maison :
  grande télé, canapé, fauteuil, cuisine ouverte, table à manger, étagère à
  souvenirs, escalier ; **chatChoux et Choupisson** s'y tiennent.
- **Jardin** (`jardinMoselle`, 32×24) — pommier, terrasse avec
  table, cuisine d'extérieur, trampoline, potager ; accessible depuis le salon.
- **Couloir de l'étage** (`couloirMoselle`, 22×6) — dessert le
  bureau, la chambre de chatChoux et Choupisson, la chambre de Poulpette, la
  deuxième chambre et la salle de bain.
- **Chambre de chatChoux et Choupisson** (`chambreCouple`, 18×12) —
  étagère à souvenirs, lit king size, photos partout ; **Bébé-Poulpette**
  s'y tient.
- **Chambre de Poulpette** (`chambrePoulpette`, 14×10) — chambre
  d'ami aux couleurs de la mer.
- **Deuxième chambre** (`deuxiemeChambre`, 14×10) — **Petit-Choupisson**
  s'y tient.
- **Bureau** (`bureauMoselle`, 14×10) — grand bureau avec le PC
  fixe noir de Choupisson et le PC portable gris de chatChoux.
- **Salle de bain** (`salleDeBain`, 12×9) — moderne, douche et
  baignoire.
- **Arrêt de bus (DLR)** — zone (pas un bâtiment) au sud-est de DLR :
  point d'arrivée et de départ du bus (*nom retenu par défaut*). **Implémenté (placeholders).**
- **AirBnb humide** — bâtiment de DLR, la location de chatChoux pendant son
  stage. Débloqué par la clé de la table de pique-nique ; on y trouve le PC
  avec Minecraft. **Implémenté (placeholders).**
- **Premier appartement** — bâtiment au centre de Normandie, l'ancien
  appartement de chatChoux et Choupisson (désormais vide). **Intérieur
  jouable** (carte `appartement`, même taille que la maison de Poulpette au
  niveau 1) : contient la note « Diplôme ESIGELEC » sur la table, qui lance
  la suite de la quête « Cap sur la Normandie » (voir section 6).
- **ESIGELEC** — école d'ingénieurs, au nord de Normandie, entre la mer et
  le Premier appartement. On y entre par le **Hall d'entrée**, puis
  **Devoir surveillé** ; fonction du bâtiment lui-même (au-delà de ces deux
  salles) à définir.
- **Hall d'entrée** — **intérieur jouable** d'ESIGELEC (carte `esigelecHall`,
  16×10 tuiles), entre la porte de la rue et Devoir surveillé ; mur sud vitré,
  deux coins salon (table + 4 chaises chacun), **Geoffrey** posé une fois la
  note de l'appartement lue.
- **Devoir surveillé** — la salle de DST de math (contrôles), **intérieur
  jouable** d'ESIGELEC (carte `devoirSurveille`), au-delà du Hall d'entrée.
  Le **DST de math de chatChoux** (`dst_math`) s'y ramasse sur le bureau du
  prof.
- **Rotomagus** — restaurant, au nord-est de Normandie. **Intérieur jouable**
  (carte `rotomagus`, 20×13 tuiles, plus grand que la maison de Poulpette) :
  grands frigos à viande contre le mur gauche, plusieurs tables doubles pour
  les clients. Débloqué une fois la terrine de Yoann récupérée (voir
  section 6). **Dédé**, le serveur, y révèle la piste du Luxembourg.
- **Boucherie de Yoann** — bâtiment au sud-ouest de Normandie. **Intérieur
  jouable** (carte `boucherie`, même taille que la maison de Poulpette au
  niveau 1) : un étale barre la pièce en horizontal, **Yoann** posé derrière
  (arrière-boutique jamais accessible). Débloquée une fois le DST de math
  récupéré (voir section 6).

**PNJ**
- **Grosse Marmotte** — PNJ de l'île des Guilis, placeholder marron
  (id `marmotte`). Voix de boulangère enjouée.
- **Petite chouette qui chante** — PNJ de l'île du Dodo, placeholder rose
  (id `chouette`). Chante pour endormir l'île, d'où son nom (« hou-hou »).
- **Geoffrey** — PNJ du Hall d'entrée d'ESIGELEC (Normandie), humain,
  cheveux foncés, assez grand. Ami de chatChoux et Choupisson. Posé une fois
  la note de l'appartement lue ; confirme à Poulpette qu'ils viennent de
  finir leurs études et ne sont plus là, lors de l'arc d'arrivée en
  Normandie (voir section 6).
- **Yoann** — PNJ de la Boucherie de Yoann (Normandie), humain, chapeau
  melon noir, un peu enrobé. Un homme vraiment adorable. Ami de chatChoux
  et Choupisson ; offre la Terrine de Yoann la première fois qu'on lui parle
  (voir section 6).
- **Vaches** — PNJ animaux collectifs, champ au sud-est de Normandie. Ne
  font que meuh, aucune autre fonction.
- **Dédé** — PNJ du Rotomagus (Normandie), humain, serveur grand et
  dégingandé, gilet gris anthracite. Révèle que **Choupisson** (et lui seul)
  est parti pour le Luxembourg — de chatChoux, il n'a aucune nouvelle — et
  déclenche l'apparition du bus (voir section 6).
- **Charel** — PNJ de Clausen (Luxembourg-Ville), humain, jeune barman aux
  cheveux noirs bien coiffés. Parle luxembourgeois, pur décor : la clé de
  l'appartement miteux est trouvée sur une table, pas donnée par lui (voir
  section 6).
- **Petit-Choupisson** — PNJ de Belval (Luxembourg-Ville), un jeune hérisson
  trapu (un animal), ami de Poulpette et de Choupisson, piquants brun clair
  ébouriffés, qui connaît déjà Poulpette. Revient de DLR (là où était chatChoux — première
  révélation de sa destination dans le jeu), interrompu par Poulpette avant
  d'en dire plus (voir section 6). **Dernière carte (implémentée)** : on le
  retrouve dans la deuxième chambre de la maison de chatChoux et Choupisson ;
  il disparaît de Belval.
- **Christof** — PNJ du Laboratoire mécatronique (DLR), humain allemand
  rigolo, ancien chef de stage de chatChoux. Parle anglais (phrases courtes
  et claires ; la barrière de langue vient de Poulpette). N'aide Poulpette
  qu'en échange du nettoyage de la carte (Kehrbot, Chariot fou), puis
  révèle qu'**Anaelle** est partie avec Choupisson à Audun-le-Tiche (voir
  section 6). **Implémenté (placeholders).**
- **Propriétaire** — PNJ du Dernier appartement (Audun-le-Tiche), humain.
  Donne la clé de la boîte aux lettres, d'où vient la piste de Majorque.
  **Nom figé : « Propriétaire », sans prénom** (décision de l'utilisateur).
  **Implémenté (placeholders).**
- **Bébé-Poulpette** — PNJ de la Chambre 44 (Port de Sóller), petite
  poulpette orange, la petite sœur de Poulpette. N'apparaît plus une fois
  partie avec Poulpette. **Implémenté (placeholders).** **Dernière carte (à
  implémenter)** : dans la chambre de chatChoux et Choupisson, elle espère que
  Poulpette va rester longtemps.
- **Serveuse** *(nom du rôle)* — PNJ du Restaurant de paëlla (Port de
  Sóller), humaine ; son « Oh, mon prochain repas ! » fait fuir Poulpette, mais
  son clin d'œil rassurant la rend gourmande, pas méchante. **Implémenté (placeholders).**

**Personnages du fil rouge (vus seulement en fin de jeu : PNJ du grand salon
de la maison de chatChoux et Choupisson, Est de la Moselle frontalière — à
implémenter, dessinés en dernier d'après une photo de l'utilisateur)**
- **chatChoux** — une humaine (une femme), en couple avec Choupisson. Avec lui, le but ultime que Poulpette
  poursuit tout au long du jeu (voir section 1). **Anaelle** est le prénom
  de chatChoux, tel que Christof (DLR) le dit : lui seul l'emploie, chatChoux
  reste son nom dans le jeu (voir section 2). **Décision de l'utilisateur
  (03/10/2026) : chatChoux et Choupisson sont des humains** (un couple), et non
  plus une chouette et un hérisson ; pas d'apparence détaillée pour l'instant
  (l'utilisateur fournira une photo pour dessiner leurs personnages en fin de
  projet).
- **Choupisson** — un humain (un homme), en couple avec chatChoux. Avec elle, le but ultime que Poulpette
  poursuit tout au long du jeu (voir section 1).

**Monstres** (id de code entre parenthèses)
- **Chat** (`chat`) — de simples chats embêtants ; Poulpette n'aime pas les
  chats. Anciennement « Chatouilleux ».
- **Crabe** (`crabe`) — un crabe orange, chargeur télégraphié. Anciennement
  « Piquotin ».
- **Chat sauvage** (`chat_sauvage`) — variant plus corsé du Chat, dans le
  bocage de Normandie.
- **Mouette** (`mouette`) — monstre aérien à piqué télégraphié, sur la
  façade nord de Normandie.
- **Pigeon grand-ducal** (`pigeon`) — oiseau de ville à coup de bec
  télégraphié, à Luxembourg-Ville.
- **Renert** (`renert`) — renard de Luxembourg-Ville, clin d'œil au poème
  *De Renert*.
- **Kehrbot** (`kehrbot`) — aspirobot de labo emballé, poursuite simple,
  lent mais tenace, à DLR. « Se met en veille » quand on le chatouille.
  **Implémenté (placeholders).**
- **Chariot fou** (`chariot_fou`) — véhicule autonome de test sans
  conducteur, chargeur télégraphié sur la route de DLR. **Implémenté (placeholders).**
- **Droguées** (`droguee`, nom du brouillon, **figé**) — habitantes d'Audun-le-Tiche
  qui planent doucement, yeux rouges, volutes de fumée. **Implémentées (placeholders).** (La reformulation « Rêveuses » proposée a été **rejetée** :
  ne pas l'employer.)
- **Guêpe de mirabelle** (`guepe_mirabelle`, id retenu) — guêpe d'Audun-le-Tiche,
  attirée par les mirabelles. **Implémenté (placeholders).**
- **Méduse** (`meduse`, id proposé) — monstre aquatique de Port de Sóller,
  reste dans l'eau. **Implémenté (placeholders).**
- **Touriste** (`touriste`, id proposé) — monstre de la promenade de Port de
  Sóller, appareil photo à flash. **Implémenté (placeholders).**
- *Libres pour de futurs monstres* : Pincefort, Gloutonet (retirés du jeu,
  voir section 2).

**Objets** (id de code entre parenthèses)
- **Beignet de Guili** (`beignet`)
- **Cassonade** (`cassonade`) — anciennement « Sucrebulle ».
- *Libres pour de futurs objets* : Perle, Algue croquante (retirés du jeu,
  voir section 3).

**Objets uniques légendaires** (voir section 3)
- **DST de math de chatChoux** (`dst_math`) — ramassé sur le bureau du prof,
  dans Devoir surveillé (ESIGELEC, Normandie). 1 des 3 objets uniques
  légendaires de la première amélioration de la maison. **Implémenté** :
  affiché dans sa propre section « Objets légendaires » du Sac
  (`ItemDef.legendary`). Débloque aussi la porte de la Boucherie de Yoann.
- **Terrine de Yoann** (`terrine`) — offerte par Yoann, dans la Boucherie de
  Yoann (Normandie). 1 des 3 objets uniques légendaires de la première
  amélioration de la maison. **Implémenté**. Le troisième n'est pas encore
  nommé.
- **PC avec Minecraft** (`pc_minecraft`, id retenu) — trouvé dans l'AirBnb
  humide (DLR). Objet unique légendaire de la carte DLR. **Implémenté (placeholders).**
- **Plant de tomate cerise** (`plant_tomate_cerise`, id retenu) — trouvé au
  Carrefour (Audun-le-Tiche). Objet unique légendaire. **Implémenté (placeholders).**
- **Paëlla de poulet** (`paella_poulet`, id retenu) — sur une table du
  Restaurant de paëlla (Port de Sóller). Objet unique légendaire. **Implémentée
  (placeholders).**
  ⚠️ Avec la Veste de Choupisson, cela fait **6 objets légendaires** pour une
  première amélioration de la maison qui en demande 3 : à trancher avec
  l'utilisateur quand l'amélioration sera réactivée (voir section 3).

**Objets de quête uniques** (non légendaires, voir section 3)
- **Clé de l'appartement miteux** (`cle_appartement`) — trouvée sur une
  table, à Clausen (Luxembourg-Ville). **Implémenté**. Débloque la porte de
  l'Appartement miteux.
- **Clé de la boîte aux lettres** (`cle_boite_aux_lettres`, id retenu) — donnée
  par le Propriétaire (Audun-le-Tiche). Ouvre la boîte aux lettres du Dernier
  appartement. **Implémenté (placeholders).**
- **Lettre de l'hôtel de Port de Sóller** (`lettre_hotel_soller`, id retenu) —
  trouvée dans la boîte aux lettres : demande de satisfaction de l'hôtel
  5 étoiles, adressée à chatChoux et Choupisson. **Implémenté (placeholders).**
- **Clé de l'AirBnb humide** (`cle_airbnb`, id retenu) — trouvée sur la
  table de pique-nique, à côté du Laboratoire mécatronique (DLR).
  Débloque la porte de l'AirBnb humide. **Implémenté (placeholders).**

**Quêtes**
- **Bienvenue chez les Guilis** — quête tutoriel, donnée par la Grosse
  Marmotte.
- **Cap sur l'île du Dodo** — quête du voyage, donnée par la Grosse
  Marmotte.
- **Cap sur la Normandie** — quête déclenchée par la photo de la maison de
  Poulpette, donnée par la Grosse Marmotte.
- **Cap sur le Luxembourg** — quête déclenchée automatiquement à l'arrivée à
  Luxembourg-Ville, suite directe de la scène du Rotomagus.
- **Cap sur DLR** *(nom retenu par défaut)* — quête déclenchée à l'arrivée à DLR,
  suite directe de « Cap sur le Luxembourg ». **Implémenté (placeholders).**
- **Cap sur Audun-le-Tiche** — quête déclenchée à l'arrivée à Audun-le-Tiche,
  suite de « Cap sur DLR ». Sa partie centrale, la quête du Propriétaire
  (clé de la boîte aux lettres, lettre de l'hôtel de Port de Sóller), est
  **figée** (section 6). **Implémenté (placeholders).**
- **Cap sur Majorque** — quête déclenchée à l'arrivée au Port de Sóller, suite
  de « Cap sur Audun-le-Tiche », qui se termine par le fondu vers la dernière
  carte. **Implémenté (placeholders).**
- **Cap sur la Moselle** *(nom validé par l'utilisateur)* — quête de la dernière
  carte (Est de la Moselle frontalière) : arrivée par fondu, visite de la
  maison, discussion avec chatChoux et Choupisson, écran « Fin ».
  **Implémentée (placeholders)** (section 6).

**Écran de fin**
- **« Fin »** — texte de l'écran de fin du jeu, affiché après la discussion
  avec chatChoux et Choupisson (décision de l'utilisateur du 03/10/2026 ; un
  tap le ferme, Poulpette reste dans le salon). Une cinématique de fin est
  prévue en **v2** (hors périmètre). A remplacé l'écran provisoire
  « À suivre… » (`FIN_PROVISOIRE`) de Port de Sóller (supprimé).
  **Implémenté** (`Game.ts::drawEndScreen`, fondu au noir, tap accepté après 3 s).
- **`map_marker_moselle`** *(id retenu)* — marqueur de carte du monde de
  l'Est de la Moselle frontalière (32×32 × 3 états), actif après la fin.
- **Arrêt de bus (Est de la Moselle frontalière)** — arrêt de bus posé sur la
  carte extérieure, actif seulement une fois la fin vue.
