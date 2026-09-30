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
**ChatChoux** et **Choupisson** — deux ami·es qu'elle a perdu·es de vue. Ce
n'est volontairement pas appuyé dans les quêtes actuelles (c'est un fil de
fond, pas un objectif affiché dès le départ) : la Grosse Marmotte le révèle
seulement une fois les quêtes de l'île des Guilis et de l'île du Dodo
terminées. À partir de là, le principe de design pour la suite du jeu est
à la façon d'un Mario (Peach toujours « dans un autre château ») : à la fin
de chaque nouvelle carte, un PNJ annonce à Poulpette qu'elle a raté ChatChoux
et Choupisson de peu, repartis vers une autre île — le prétexte narratif qui
motive chaque nouvelle traversée. ChatChoux et Choupisson eux-mêmes ne sont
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
- Le but ultime de Poulpette est de retrouver **ChatChoux** (une chouette) et
  **Choupisson** (un hérisson). Le déclic ne vient pas d'un aveu spontané de
  la Grosse Marmotte, mais d'un objet très simple : une photo, déjà accrochée
  au mur de la maison de Poulpette, où on la voit avec ChatChoux et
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
  fin d'île, un PNJ annonce à Poulpette qu'elle a raté ChatChoux et
  Choupisson de peu — ils viennent de repartir vers une autre île. On ne les
  voit jamais avant la toute fin du jeu.
- **DLR (Allemagne)**, cinquième carte — **écrite et implémentée (placeholders)** (version
  de l'utilisateur dans `brouillon-histoire.md`). Poulpette y arrive en bus
  depuis la Gare centrale de Luxembourg-Ville, sur la piste lâchée par
  Petit-Choupisson. C'est un grand centre de recherche allemand (béton,
  espaces verts, une route pour les voitures à l'ouest) dont un seul
  bâtiment est ouvert : le **Laboratoire mécatronique**, où travaille
  **Christof**, l'ancien chef de stage de ChatChoux. Il parle anglais (des
  phrases courtes et claires : la barrière de langue vient de Poulpette,
  pas de lui) et n'aide Poulpette qu'à condition qu'elle règle « le souci
  de Kehrbot et de Chariot fou », deux petits robots de labo qui
  s'emballent. Une fois le site nettoyé, il lui apprend que
  **Anaelle** — le nom sous lequel il connaît ChatChoux, sa stagiaire — a
  fini son stage et est repartie avec Choupisson à **Audun-le-Tiche**, tout
  près du Luxembourg : c'était donc ça, la fin de phrase que Poulpette
  avait coupée à Petit-Choupisson. Encore un « raté de peu », et le bus
  repart, direction Audun-le-Tiche. À côté, un **AirBnb humide** (la
  location de ChatChoux pendant son stage) garde un objet légendaire : un
  **PC avec Minecraft**.

### Ce qui reste à inventer

- L'origine de Poulpette (famille, pourquoi une pieuvre vit sur une île) —
  non traité, et pas nécessaire pour l'instant : le jeu commence in medias
  res sur l'île des Guilis.
- Le déroulement et la signification de la Fête des Bulles elle-même (qui y
  participe, ce qui s'y passe) — seule sa préparation (la cassonade) est
  jouée pour l'instant.
- L'enjeu à long terme est désormais établi (retrouver ChatChoux et
  Choupisson, voir ci-dessus), mais il n'y a toujours ni méchant ni menace
  globale : les Chats et Crabes restent des nuisances locales, pas des
  ennemis narratifs, et rien n'indique que ChatChoux ou Choupisson soient en
  danger — juste que Poulpette les cherche.
- Le reste de la Mer des Bulles au-delà des deux îles actuelles : la carte du
  monde est prête à accueillir de nouvelles destinations (voir Itération 4
  dans `ROADMAP.md`), mais rien n'est encore nommé ou écrit pour elles — sauf
  la direction prise après l'île du Dodo (Normandie, voir ci-dessous), dont
  la côte nord donne justement sur la Mer des Bulles (voir section 4) :
  Normandie en est une destination comme une autre, atteignable au Bato.
- Ce qu'il y a « après » l'île du Dodo dans l'histoire de Poulpette : la
  destination est désormais posée — **Normandie** (voir section 4) est la
  troisième carte, où Poulpette arrive en suivant la piste de ChatChoux et
  Choupisson, au Bato comme pour l'île du Dodo. Le déroulé jusqu'à son
  arrivée au **Premier appartement** — l'ancien appartement de ChatChoux et
  Choupisson, désormais vide, avec une note qui pousse Poulpette vers
  l'ESIGELEC — est écrit en section 6. **Implémenté** : dans le Hall d'entrée
  d'ESIGELEC, Poulpette rencontre **Geoffrey**, qui lui apprend que ChatChoux
  et Choupisson viennent tout juste de finir leurs études et ne sont donc
  plus là — encore un « raté de peu ». Ce tronçon de la quête se termine sur
  cette révélation. **Implémenté** aussi : la Boucherie de Yoann, débloquée
  par ce même DST de math, avec une scène similaire chez **Yoann** (voir
  section 6). La suite se passe au **Rotomagus** : c'est là que Poulpette
  retrouve la piste de ChatChoux et Choupisson, une fois la terrine de Yoann
  en poche. **Implémenté** : **Dédé**, le serveur, apprend à Poulpette que
  **Choupisson** est parti pour le Luxembourg — Dédé, lui, n'a aucune idée
  d'où est partie ChatChoux, qui reste un mystère total tant que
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
- L'origine de ChatChoux et Choupisson (qui ils sont pour Poulpette, comment
  elle les a perdus de vue) et le dénouement de fin de jeu (comment et où on
  les retrouve enfin) — non traités, à inventer le moment venu.
- La suite après DLR : **Audun-le-Tiche**, **Port de Sóller** et l'**Est de
  la Moselle frontalière** (la maison de ChatChoux et Choupisson, fin du jeu)
  sont esquissés dans `brouillon-histoire.md` mais n'ont ni détail de
  gameplay ni dialogue — à écrire par l'utilisateur/`narrative-designer`
  avant tout code. **DLR**, lui, est désormais écrit (voir ci-dessus et
  sections 4 et 6) mais **pas implémenté**.

---

## 2. Personnages

### PNJ

| Nom | Carte | Rôle | Description |
| --- | --- | --- | --- |
| **Grosse Marmotte** | Île des Guilis (devant/près de la maison de Poulpette) | Donneuse de quêtes du hub ; boulangère de l'île | Placeholder marron. Voix de boulangère enjouée. Lance la quête tutoriel (chatouiller les Chats, ramasser des coquillages) puis la quête du voyage vers l'île du Dodo (chercher de la cassonade pour la Fête des Bulles). Reste la donneuse/receveuse de quête même une fois toutes ses quêtes terminées (dialogue de remerciement en boucle). |
| **Petite chouette qui chante** | Île du Dodo | PNJ de destination ; jardinière | Placeholder rose. Chante pour endormir l'île (« hou-hou »). Accueille Poulpette à son arrivée, indique le jardin de cassonade au nord-est, puis réceptionne la cassonade récoltée et donne des beignets pour la route. |
| **Geoffrey** | Normandie (Hall d'entrée d'ESIGELEC, `esigelecHall`) | PNJ de l'arc d'arrivée en Normandie ; ami de ChatChoux et Choupisson | Un humain, cheveux foncés, assez grand. **Ami de ChatChoux et Choupisson** — ce qui explique qu'il soit en mesure de confirmer à Poulpette qu'ils sont passés par l'ESIGELEC et repartis (encore un « raté de peu », voir section 1). **Implémenté** (`Game.ts::populateEsigelecHall`/`talkToGeoffrey`) : posé dans le coin salon du Hall d'entrée, mais seulement une fois que Poulpette a lu la note sur la table du Premier appartement (`capNormandie.step >= 3`) — avant ça, personne dans la pièce. Son dialogue (5 répliques) révèle que ChatChoux et Choupisson viennent tout juste de finir leurs études à l'ESIGELEC et ne sont donc plus là ; ça passe `capNormandie.step` à 4 et clôt ce tronçon de la quête. Répété ensuite, il n'a plus qu'une réplique de regret. Placeholder marron foncé, yeux beige clair. Aucune autre fonction : ne pas lui inventer de quête ou de commerce sans que l'utilisateur ne le précise. |
| **Yoann** | Normandie (Boucherie de Yoann, sud-ouest, intérieur `boucherie`) | Tenancier de la Boucherie de Yoann ; ami de ChatChoux et Choupisson | Un humain, chapeau melon noir, un peu enrobé. Un homme vraiment adorable. **Implémenté** (`Game.ts::populateBoucherie`/`talkToYoann`) : posé derrière l'étale, dans l'arrière-boutique (jamais accessible, Poulpette lui parle par-dessus le comptoir). La Boucherie n'est accessible qu'une fois le DST de math de ChatChoux récupéré (voir section 4 et 6). Même discours que Geoffrey : Poulpette lui décrit ChatChoux et Choupisson, il répond que ça fait longtemps qu'il ne les a pas vus, puis offre à Poulpette une **terrine** — objet légendaire (voir section 3). Reparlé ensuite, il s'excuse d'avoir des clients. Placeholder noir (chapeau), yeux beige clair. Aucune autre fonction : ne pas lui inventer de commerce ou de quête sans que l'utilisateur ne le précise. |
| **Vaches** | Normandie (champ au sud-est) | PNJ animaux d'ambiance, collectifs | **Implémentées** (3, `Game.ts::populateNormandie`) : errent dans leur enclos sans jamais en sortir, ne font que meuh — aucune quête, pur décor vivant. Symbole d'ambiance normande explicitement voulu par l'utilisateur. |
| **Dédé** | Normandie (Rotomagus, intérieur `rotomagus`) | Serveur du Rotomagus ; révèle la piste du Luxembourg | Un humain, serveur grand et dégingandé, gilet gris anthracite. **Implémenté** (`Game.ts::populateRotomagus`/`talkToDede`) : posé dans la salle, toujours présent une fois la porte débloquée (comme Yoann). Poulpette lui décrit ChatChoux et Choupisson ; il se souvient les avoir entendus dire que c'était leur dernier repas ici en tant qu'étudiants, avant de partir à l'étranger — et qu'il a entendu **Choupisson** (et lui seul) parler du Luxembourg ; de ChatChoux, aucune nouvelle, elle reste un mystère total jusqu'à Petit-Choupisson (voir plus bas). Une fois son dialogue terminé (9 répliques), un bus apparaît entre le Rotomagus et l'enclos des Vaches (`Normandie.ts::unlockBus`). Reparlé ensuite, une seule réplique de regret. Placeholder gris foncé (le gilet), yeux beige clair (mêmes teintes que Yoann). |
| **Charel** | Luxembourg-Ville (Clausen, intérieur `clausenBar`) | Barman de Clausen | Un humain, jeune barman, cheveux noirs bien coiffés. **Implémenté** (`Game.ts::populateClausenBar`/`talkToCharel`) : posé derrière le comptoir (arrière-comptoir jamais accessible, même principe que Yoann/Dédé), toujours là (Clausen est ouvert dès le début). Parle en luxembourgeois ; Poulpette ne comprend rien et le laisse tranquille — pur décor, aucune quête ni objet donné en dialogue. C'est sur une table au fond de la salle, pas par Charel, que Poulpette trouve la veste de Choupisson et la clé de l'appartement miteux (voir section 3 et 6). Placeholder noir (les cheveux), yeux beige clair. |
| **Petit-Choupisson** | Luxembourg-Ville (Belval) | Ami de Poulpette et Choupisson, croisé en chemin | Un jeune hérisson trapu, plus petit que Choupisson, piquants brun clair ébouriffés, toujours un peu pressé. **Implémenté** (`Game.ts::populateBelval`/`talkToPetitChoupisson`) : n'apparaît qu'une fois la note « Stage terminé ! » lue dans la chambre de l'Appartement miteux (`capLuxembourg.step >= 3`). Il revient de DLR (là où était ChatChoux — première fois que sa destination est révélée dans le jeu) et commence à en dire plus, mais Poulpette l'interrompt, déjà décidée à partir pour l'Allemagne, et repart sans le laisser finir. Reparlé ensuite, une seule réplique amusée. Placeholder brun clair (les piquants), yeux marron foncé. |
| **Christof** | DLR (Laboratoire mécatronique, intérieur) — **implémenté (placeholders)** | Ancien chef de stage de ChatChoux ; n'aide Poulpette qu'en échange d'un coup de main, puis révèle la piste d'Audun-le-Tiche | Un humain allemand, rigolo. Parle anglais, en phrases courtes et claires : la barrière de langue vient du côté de Poulpette (qui « baragouine un peu l'anglais »), jamais de lui. Posé dans le labo, près du grand bras robotique (*proposition, pas validée par l'utilisateur*). **Enchaînement (version de l'utilisateur, répliques non écrites)** : Poulpette lui demande dans un anglais approximatif (« Dou you no ife chatChoux ize ici ? ») ; il rigole — elle ne parle pas très bien anglais — et veut bien l'aider à condition qu'elle règle le souci de **Kehrbot** et de **Chariot fou**. Une fois la carte nettoyée de ces monstres, il dit qu'**Anaelle** (ChatChoux, voir plus bas) était sa stagiaire, super compétente, qu'elle l'aimait bien, et qu'elle a fini son stage et est partie avec Choupisson à **Audun-le-Tiche**. Poulpette se dit que c'est sans doute ce que Petit-Choupisson voulait dire avant qu'elle le coupe. Aucune autre fonction : pas de commerce, pas de quête annexe. |

Geoffrey, Yoann, Dédé, Charel et Christof sont les PNJ **humains** du jeu — jusqu'ici les
PNJ étaient des espèces animales (Guilis, chouette, hérisson) sans lien
affiché avec le monde réel. Normandie, Luxembourg-Ville et DLR introduisent
délibérément des humains, cohérent avec leur cadre « ailleurs » plus
terre-à-terre que la Mer des Bulles (voir section 4).

### ChatChoux et Choupisson

Les deux ami·es que Poulpette cherche à retrouver — le but ultime de toute
son aventure (voir section 1). **ChatChoux** est une chouette, **Choupisson**
est un hérisson. Ils ne sont ni des PNJ de carte (on ne leur parle pas, ils
n'ont pas de position sur l'île des Guilis ou l'île du Dodo) ni des
personnages encore écrits en détail : **le joueur ne les voit qu'à la toute
fin du jeu**, jamais avant. D'ici là, ils n'existent que par leur absence :
Poulpette les rate toujours de peu, et un PNJ de fin de carte le lui confirme
(mécanisme encore à écrire, voir section 1). Leur lien avec Poulpette (des
proches ? des compagnons de voyage perdus ?) n'est pas précisé pour l'instant
— à inventer le moment venu, sans anticiper dessus.

**Ce que DLR ajoute (implémenté, voir section 4 et 6)** : ChatChoux y a
fait son stage, sous la direction de **Christof**, qui la connaît sous le
prénom **Anaelle** (sa stagiaire, super compétente, qui l'aimait bien).
Elle a logé dans l'**AirBnb humide** pendant ce
stage, puis est repartie avec Choupisson pour Audun-le-Tiche. **Anaelle**
n'est que le prénom civil que lui donne Christof, un humain : dans le jeu
et pour Poulpette, c'est toujours **ChatChoux** (interprétation de la
version de l'utilisateur, à lui faire confirmer). Ils restent invisibles
pour le joueur.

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

Tous les monstres laissent tomber un Coquillage à leur mort (butin uniforme,
spec game-master).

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
| **Coquillage** (`coquillage`) | Objet de collecte et de butin (récolté aux bancs d'huîtres, laissé par tous les monstres à leur mort). Non consommable. Sert de monnaie de quête (Bienvenue chez les Guilis en demande 3) et de récompense (8 offerts en fin de quête du voyage). Aussi utilisé comme coût d'amélioration de la maison (code présent, fonctionnalité en pause — voir note ci-dessous, ce coût est amené à changer). |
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
actuel dans le code (`HOUSE_UPGRADES`, `src/game/stats.ts` : 12 Coquillages +
4 Cassonades) n'est donc plus la référence à jour pour cette amélioration, en
attendant sa réécriture.

| Nom (id) | Où le trouver | Rôle |
| --- | --- | --- |
| **DST de math de ChatChoux** (`dst_math`) | Sur le bureau du prof, dans **Devoir surveillé** (ESIGELEC, Normandie — voir section 4) | 1 des 3 objets uniques légendaires de la première amélioration de la maison. **Implémenté** : tap sur le bureau pour le récupérer (une seule fois). Débloque aussi la porte de la Boucherie de Yoann (voir section 4). |
| **Terrine de Yoann** (`terrine`) | Offerte par **Yoann**, dans la **Boucherie de Yoann** (Normandie — voir section 4) | 1 des 3 objets uniques légendaires de la première amélioration de la maison. **Implémenté** : Yoann l'offre la première fois qu'on lui parle (une seule fois). |
| **Veste de Choupisson** (`veste_choupisson`) | Sur la table du fond de **Clausen** (Luxembourg-Ville — voir section 4), avec la clé | Objet unique légendaire, **ramassé en même temps que la clé de l'appartement miteux** (même tap, une seule fois ; une sauvegarde qui a déjà la clé la reçoit au chargement). Pas encore de sprite (pastille de couleur). |
| **PC avec Minecraft** (`pc_minecraft`, id retenu) — **implémenté (placeholders)** | Dans l'**AirBnb humide** (DLR — voir section 4), sur le bureau (tap pour le récupérer, une seule fois — mécanique déduite des autres objets légendaires) | Objet unique légendaire de la carte DLR : l'ordinateur de ChatChoux pendant son stage. Aucun autre rôle précisé par l'utilisateur (il ne débloque pas de porte comme le DST et la terrine). |

✅ **Le DST de math et la Terrine de Yoann sont ramassables** (`dst_math`,
`terrine` dans `items.ts`) et s'affichent dans une section dédiée
**« Objets légendaires »** en bas de l'onglet Sac (`ItemDef.legendary`,
`InventoryPanel.ts`), séparée des objets courants. ⚠️ Toujours pas
implémenté : le nouveau modèle de coût de l'amélioration elle-même
(toujours en pause, voir `CLAUDE.md`), ni le 3e objet légendaire.

---

## 4. Cartes

Pour Normandie, voir la sous-section dédiée plus bas : la géographie, les
bâtiments (en dur) et les monstres extérieurs sont désormais implémentés ;
les PNJ, les intérieurs et le trajet en bateau ne le sont pas encore.

### Île des Guilis

Carte de départ et hub du jeu (40×24 tuiles). C'est chez Poulpette : sa
maison (3×2, porte au sud), le ponton avec Le Bato, des bancs d'huîtres à
usage unique (4, ne repoussent jamais une fois pris), des rochers repaires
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
avec ChatChoux et Choupisson. Avant que la Grosse Marmotte n'y fasse
allusion (fin de « Cap sur l'île du Dodo »), la taper affiche un texte
neutre qui nomme simplement les deux ami·es. Une fois l'indice de la
Marmotte donné, le tap suivant déclenche le souvenir qui lance la quête
« Cap sur la Normandie » (voir section 6).

### Normandie

Troisième carte du jeu, et la première fois que le mécanisme « raté de peu »
(voir section 1) se concrétise pour de vrai : Poulpette y arrive en suivant
la piste de ChatChoux et Choupisson, après la révélation de la Grosse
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
| **Premier appartement** | Centre de la carte | **L'ancien appartement de ChatChoux et Choupisson** (pas celui de Poulpette), désormais vide — c'est là qu'elle pense d'abord les trouver en arrivant. **Intérieur jouable** (`ApartmentInterior.ts`, carte `appartement`) : même taille que la maison de Poulpette au niveau 1 (demande utilisateur). Murs blancs, canapé anthracite, meuble télé gris avec une petite télé noire, table blanche. Sur la table, une note tapable (« Diplôme ESIGELEC — à récupérer ! ») qui pousse Poulpette vers l'ESIGELEC. |
| **ESIGELEC** | Nord, entre la mer et l'appartement | École d'ingénieurs. On y entre par un **Hall d'entrée** (`EsigelecHallInterior.ts`, carte `esigelecHall`) avant d'atteindre la salle de DST de math **Devoir surveillé**. Poulpette y croise **Geoffrey** (voir section 2), une fois la note de l'appartement lue. |
| **Hall d'entrée** | Intérieur d'ESIGELEC, entre la porte de la rue et Devoir surveillé | **Intérieur jouable** (carte `esigelecHall`, 16×10 tuiles). Le mur sud (côté porte de la rue) est **vitré** (`Tile.GlassWall`) — un hall d'école qui laisse entrer la lumière. Un coin salon de chaque côté : petite table entourée de 4 chaises (`Tile.LoungeTable`/`Tile.Chair`), « style école d'ingénieurs en 2015 ». Porte au mur nord vers Devoir surveillé, sortie au mur sud vers Normandie. **Geoffrey** s'y tient, entre les deux coins salon, une fois que Poulpette a lu la note de l'appartement (voir section 2 et 6). |
| **Devoir surveillé** | Intérieur d'ESIGELEC, au-delà du Hall d'entrée | **Intérieur jouable** (`DevoirSurveilleInterior.ts`, carte `devoirSurveille`) : la salle de DST de math où se déroulent les contrôles, pupitres en rangées, bureau du prof à l'avant. Sur le bureau, Poulpette récupère le **DST de math de ChatChoux** (objet légendaire, voir section 3). |
| **Rotomagus** | Nord-est | **Intérieur jouable** (`RotomagusInterior.ts`, carte `rotomagus`, 20×13 tuiles — plus grand que la maison de Poulpette). Un restaurant chaleureux : de grands frigos à viande contre le mur gauche (`Tile.MeatFridge`), plusieurs tables doubles pour les clients au centre (`Tile.DinerTable`/`Tile.Chair`). **N'est accessible qu'une fois la terrine de Yoann récupérée** (voir section 3 et 6) — avant ça, sa porte reste fermée comme le reste. C'est là que Poulpette retrouve la piste de ChatChoux et Choupisson (voir section 1 et 6) : **Dédé**, le serveur, révèle la piste du Luxembourg, et un bus apparaît ensuite entre le Rotomagus et l'enclos des Vaches (`Normandie.ts::unlockBus`). |
| **Boucherie de Yoann** | Sud-ouest | **Intérieur jouable** (`BoucherieInterior.ts`, carte `boucherie`, même taille que la maison de Poulpette au niveau 1), tenue par **Yoann** (voir section 2). Un étale (présentoir) barre toute la largeur de la pièce en horizontal : l'arrière-boutique (où se tient Yoann) n'est jamais accessible, Poulpette lui parle par-dessus le comptoir. **N'est accessible qu'une fois le DST de math de ChatChoux récupéré** (voir section 3 et 6). |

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
de ChatChoux. Aussi grande que Normandie (60×44 tuiles).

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
| **AirBnb humide** | Non précisée par l'utilisateur | Bâtiment accessible : la **location de ChatChoux pendant son stage**. Sa **clé** se trouve sur la table de pique-nique, dehors, à côté du Laboratoire mécatronique — la porte reste donc fermée tant que la clé n'est pas en poche (même principe que l'Appartement miteux, déduit de cette clé ; à confirmer). Intérieur non décrit par l'utilisateur, hormis l'objet légendaire qu'on y trouve : le **PC avec Minecraft** (voir section 3). |
| **Table de pique-nique** | Dehors, à côté du Laboratoire mécatronique | **Pas un bâtiment** : un élément de décor tapable, où Poulpette trouve la **clé de l'AirBnb humide** (voir section 3). |

Chaque bâtiment accessible a sa porte au centre de son mur sud, comme
partout ailleurs (`addDoor`) : pour le Laboratoire c'est écrit par
l'utilisateur, pour l'AirBnb humide c'est la convention du moteur.

---

## 5. Liaisons entre les cartes

Voyage par **Le Bato** (îles/Normandie) ou par **le bus** (Normandie ↔
Luxembourg-Ville ↔ DLR, et DLR → Audun-le-Tiche : DLR et Audun-le-Tiche
sont implémentés côté DLR (Audun-le-Tiche reste à écrire)), embarqués depuis un point fixe de chaque carte, et par
**la carte du monde** (« La Mer des Bulles »), un seul et même écran pour
tous les trajets entre cartes, quel que soit le mode de transport — une vue
d'ensemble à marqueurs de destination tapables avec fiche de destination.
Le voyage est gratuit dans les deux sens et ne consomme aucune ressource.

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
    Audun(["🏘️ Audun-le-Tiche<br/>carte à venir"])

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
    DLR -.->|bus, débloqué par Christof| Audun
```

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
   Grosse Marmotte (voir section 1) : Poulpette y suit la piste de ChatChoux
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
   (Guilis↔Dodo, Guilis↔Normandie) — on repart toujours de là, jamais d'une
   île secondaire vers une autre. Ceux du bus partent de **Normandie**
   (Normandie↔Luxembourg-Ville), un hub distinct puisqu'on ne rejoint pas
   Luxembourg-Ville par bateau (`WorldMapPanel.ts::drawRoutes`).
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
    monde, comme partout). À DLR, le bus est à l'**arrêt de bus** au
    sud-est (*proposition*), présent en permanence : Poulpette peut le
    reprendre à tout moment, même logique que les cartes précédentes.
11. **Audun-le-Tiche**, à venir : c'est aussi **en bus depuis DLR** que
    Poulpette repart (« retour dans le bus, direction Audun-le-Tiche »), une
    fois que Christof lui a révélé la destination (voir section 6). La carte
    n'est pas encore écrite (`brouillon-histoire.md`, section suivante).
    ⚠️ La règle du point 7 (les traits du bus partent tous de Normandie)
    n'est plus vraie avec ces deux liaisons : voir les points ouverts dans
    `ROADMAP.md`.

---

## 6. Quêtes

### Bienvenue chez les Guilis

- **Donnée par** : Grosse Marmotte, sur l'île des Guilis.
- **Carte(s)** : île des Guilis uniquement.
- **Déclenchement** : premier dialogue avec la Grosse Marmotte.
- **Étapes** :
  1. Chatouiller 3 Chats (bouton attaque).
  2. Ramasser 3 Coquillages (aux bancs d'huîtres, ou laissés par des
     monstres vaincus).
  3. Revenir parler à la Grosse Marmotte une fois les deux objectifs
     atteints pour rendre la quête.
- **Récompense** : 2 Beignets de Guili + 20 XP.
- **Détail de conception** : la progression se rattrape rétroactivement — un
  joueur qui aurait déjà tué des Chats ou ramassé des coquillages avant de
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
- **Récompense finale** : 3 Cassonades consommées, 8 Coquillages + 10 XP
  offerts. La Grosse Marmotte ne fait plus référence à la maison dans ce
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

Suite directe du fil ChatChoux/Choupisson (voir section 1) : la première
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
     ça fait longtemps qu'elle n'a pas vu ChatChoux et Choupisson. C'est ce
     souvenir qui lance la quête pour de bon.
  3. Poulpette retourne voir la Grosse Marmotte lui demander si elle sait où
     ils sont. La Marmotte répond qu'elle les a vus pour la dernière fois en
     Normandie, dans leur appartement, et débloque Le Bato vers cette
     destination (+5 XP).
  4. Poulpette prend Le Bato, débarque en Normandie (voir section 5) et
     entre dans le **Premier appartement** — l'ancien appartement de
     ChatChoux et Choupisson (voir section 4) : ils ont déménagé. Une note
     sur la table blanche (« Diplôme ESIGELEC — à récupérer ! ») pousse
     Poulpette vers l'ESIGELEC.
  5. Poulpette entre dans le **Hall d'entrée** d'ESIGELEC et y trouve
     **Geoffrey** (voir section 2), un ami de ChatChoux et Choupisson. Il lui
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

- **Déclencheur** : le DST de math de ChatChoux en poche (`inventory.dst_math`,
  récupéré dans « Devoir surveillé », voir section 3). Dès que Poulpette
  l'a, la porte de la **Boucherie de Yoann** (voir section 4) devient un vrai
  portail — avant ça, elle reste fermée.
- **Scène** : Poulpette entre, s'approche de l'étale ; **Yoann** (voir
  section 2) est de l'autre côté, dans l'arrière-boutique. Poulpette lui
  décrit ChatChoux et Choupisson ; il répond que ça fait longtemps qu'il ne
  les a pas vus, puis lui offre une **terrine** (objet légendaire, voir
  section 3) — cadeau pour la route, la première fois seulement.
- **Ensuite** : reparler à Yoann, il s'excuse d'avoir des clients et lui
  souhaite bonne chance.
- **Suite** : la terrine débloque la porte du **Rotomagus** (voir
  ci-dessous), où la piste continue.

### Le Rotomagus

C'est là que Poulpette retrouve la piste de ChatChoux et Choupisson (voir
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
  pieuvre vienne dans un restaurant de viande ; Poulpette décrit ChatChoux et
  Choupisson. Dédé les reconnaît aussitôt et se souvient les avoir entendus
  dire que c'était leur dernier repas ici en tant qu'étudiants, avant de
  partir à l'étranger. Poulpette, triste, demande s'il se souvient d'autre
  chose : il a entendu **Choupisson** — et lui seul — parler du
  **Luxembourg**, un petit pays pas bien loin, pas difficile d'y retrouver
  quelqu'un vu comme c'est petit. De ChatChoux, Dédé n'a en revanche aucune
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
     **Belval**. Il revient de DLR — là où était ChatChoux — et commence à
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
l'Allemagne, sur la piste de ChatChoux. ✅ **Implémentée avec des placeholders** (`SaveData.quests.capDlr`, dialogues provisoires marqués `TODO(narrative)` dans `Game.ts`) ; Enchaînement d'après la version de l'utilisateur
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
     approximatif si ChatChoux est ici ; il rigole et veut bien l'aider, à
     condition qu'elle règle le souci de **Kehrbot** et de **Chariot fou**.
  3. Poulpette **nettoie la carte** : chatouiller les 4 Kehrbots et les 2
     Chariots fous (6 monstres au total).
  4. Christof, une fois la carte nettoyée, dit qu'**Anaelle** (ChatChoux) était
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
- **Fin de ce tronçon** : encore un « raté de peu » — ChatChoux et Choupisson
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
  de DLR, direction Audun-le-Tiche. La carte d'Audun-le-Tiche n'existant pas
  (`AUDUN_ENABLED` faux), le bus annonce que la ligne n'ouvre pas encore ;
  la quête reste `active` à l'étape 5.
- Chariot fou chatouillé comme les autres monstres (« Arrêt d'urgence ! »),
  Kehrbot « Mise en veille… » avec un bip triste.
- L'AirBnb humide (clé de la table de pique-nique, puis PC) est hors quête.
- Christof : répliques en français avec le marqueur « (en anglais) » ;
  Poulpette dit « Dou you no ife chatChoux ize ici ? » (gag voulu). Tous les
  textes de DLR sont provisoires (`TODO(narrative)`).
- Carte du monde : DLR se rejoint depuis la Gare centrale (trait de bus
  Luxembourg → DLR) et n'apparaît pas depuis Normandie.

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
- **Arrêt de bus (DLR)** — zone (pas un bâtiment) au sud-est de DLR :
  point d'arrivée et de départ du bus (*nom retenu par défaut*). **Implémenté (placeholders).**
- **AirBnb humide** — bâtiment de DLR, la location de ChatChoux pendant son
  stage. Débloqué par la clé de la table de pique-nique ; on y trouve le PC
  avec Minecraft. **Implémenté (placeholders).**
- **Premier appartement** — bâtiment au centre de Normandie, l'ancien
  appartement de ChatChoux et Choupisson (désormais vide). **Intérieur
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
  Le **DST de math de ChatChoux** (`dst_math`) s'y ramasse sur le bureau du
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
  cheveux foncés, assez grand. Ami de ChatChoux et Choupisson. Posé une fois
  la note de l'appartement lue ; confirme à Poulpette qu'ils viennent de
  finir leurs études et ne sont plus là, lors de l'arc d'arrivée en
  Normandie (voir section 6).
- **Yoann** — PNJ de la Boucherie de Yoann (Normandie), humain, chapeau
  melon noir, un peu enrobé. Un homme vraiment adorable. Ami de ChatChoux
  et Choupisson ; offre la Terrine de Yoann la première fois qu'on lui parle
  (voir section 6).
- **Vaches** — PNJ animaux collectifs, champ au sud-est de Normandie. Ne
  font que meuh, aucune autre fonction.
- **Dédé** — PNJ du Rotomagus (Normandie), humain, serveur grand et
  dégingandé, gilet gris anthracite. Révèle que **Choupisson** (et lui seul)
  est parti pour le Luxembourg — de ChatChoux, il n'a aucune nouvelle — et
  déclenche l'apparition du bus (voir section 6).
- **Charel** — PNJ de Clausen (Luxembourg-Ville), humain, jeune barman aux
  cheveux noirs bien coiffés. Parle luxembourgeois, pur décor : la clé de
  l'appartement miteux est trouvée sur une table, pas donnée par lui (voir
  section 6).
- **Petit-Choupisson** — PNJ de Belval (Luxembourg-Ville), un jeune hérisson
  trapu, plus petit que Choupisson, piquants brun clair ébouriffés, qui
  connaît déjà Poulpette. Revient de DLR (là où était ChatChoux — première
  révélation de sa destination dans le jeu), interrompu par Poulpette avant
  d'en dire plus (voir section 6).
- **Christof** — PNJ du Laboratoire mécatronique (DLR), humain allemand
  rigolo, ancien chef de stage de ChatChoux. Parle anglais (phrases courtes
  et claires ; la barrière de langue vient de Poulpette). N'aide Poulpette
  qu'en échange du nettoyage de la carte (Kehrbot, Chariot fou), puis
  révèle qu'**Anaelle** est partie avec Choupisson à Audun-le-Tiche (voir
  section 6). **Implémenté (placeholders).**

**Personnages du fil rouge (non joués, vus seulement en fin de jeu)**
- **ChatChoux** — une chouette. Avec Choupisson, le but ultime que Poulpette
  poursuit tout au long du jeu (voir section 1). **Anaelle** est le prénom
  sous lequel Christof (DLR) la connaît : un nom civil
  utilisé par lui seul, ChatChoux reste son nom dans le jeu (voir
  section 2).
- **Choupisson** — un hérisson. Avec ChatChoux, le but ultime que Poulpette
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
- *Libres pour de futurs monstres* : Pincefort, Gloutonet (retirés du jeu,
  voir section 2).

**Objets** (id de code entre parenthèses)
- **Coquillage** (`coquillage`)
- **Beignet de Guili** (`beignet`)
- **Cassonade** (`cassonade`) — anciennement « Sucrebulle ».
- *Libres pour de futurs objets* : Perle, Algue croquante (retirés du jeu,
  voir section 3).

**Objets uniques légendaires** (voir section 3)
- **DST de math de ChatChoux** (`dst_math`) — ramassé sur le bureau du prof,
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
  ⚠️ Avec la Veste de Choupisson, cela fait 4 objets légendaires pour une
  première amélioration de la maison qui en demande 3 : à trancher avec
  l'utilisateur quand l'amélioration sera réactivée (voir section 3).

**Objets de quête uniques** (non légendaires, voir section 3)
- **Clé de l'appartement miteux** (`cle_appartement`) — trouvée sur une
  table, à Clausen (Luxembourg-Ville). **Implémenté**. Débloque la porte de
  l'Appartement miteux.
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
