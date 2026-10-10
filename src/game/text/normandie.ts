/**
 * TEXTES — NORMANDIE (extérieur, Premier appartement, ESIGELEC, Devoir
 * surveillé, Boucherie de Yoann, Rotomagus, vaches du champ)
 *
 * Quête « Cap sur la Normandie » : l'arrivée en bateau, la note de l'appartement,
 * Geoffrey à l'ESIGELEC, la copie de chatChoux (le DST de math), Yoann et sa
 * terrine, Dédé au Rotomagus qui révèle la piste du Luxembourg, puis le bus.
 *
 * RÈGLES (voir LISEZ-MOI.md) : une réplique = une chaîne, au plus 120
 * caractères ; apostrophes typographiques et guillemets « » à conserver ;
 * ne jamais toucher aux noms des constantes (en MAJUSCULES).
 *
 * Rangement : noms -> pensées de Poulpette (dans l'ordre de l'histoire) ->
 * personnages (Geoffrey, Yoann, Dédé, vaches) -> bandeaux d'indice.
 */

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte (aussi le titre de la boîte d'arrivée), affiché à la première arrivée. */
export const MAP_NAME_NORMANDIE = "Normandie";
/** Nom de la carte intérieure. */
export const MAP_NAME_APPARTEMENT = "Premier appartement";
/** Nom de la carte intérieure (le hall de l'école d'ingénieurs). */
export const MAP_NAME_ESIGELEC_HALL = "Hall d'entrée";
/** Nom de la carte intérieure (la salle du devoir surveillé). */
export const MAP_NAME_DEVOIR_SURVEILLE = "Devoir surveillé";
/** Nom de la carte intérieure. */
export const MAP_NAME_BOUCHERIE = "Boucherie de Yoann";
/** Nom de la carte intérieure (le bar). */
export const MAP_NAME_ROTOMAGUS = "Rotomagus";

/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_APPARTEMENT = "Premier appartement";
/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_ESIGELEC = "ESIGELEC";
/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_ROTOMAGUS = "Rotomagus";
/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_BOUCHERIE = "Boucherie de Yoann";

/** Noms des PNJ (aussi le titre de leur boîte de dialogue). */
export const NAME_GEOFFREY = "Geoffrey";
export const NAME_YOANN = "Yoann";
export const NAME_DEDE = "Dédé";
export const NAME_VACHE = "Vache";

// ###########################################################################
// PENSÉES DE POULPETTE (narration : personne ne lui répond)
// ###########################################################################

// === L'arrivée en bateau ===

/** Quand : toute première arrivée en Normandie (le titre de la boîte est MAP_NAME_NORMANDIE). */
export const NORMANDIE_ARRIVAL = [
  "Poulpette pose une tentacule sur la plage. L'air a un goût différent, ici.",
  "Pas d'îles rondes ni de Guilis à l'horizon : juste un bocage à perte de vue.",
  "Leur appartement doit être par là. Direction le centre de la carte."
];

// === Les portes fermées (Boucherie, Rotomagus, bâtiments décoratifs) ===

/** Quand : tap sur une porte qui ne s'ouvre pas encore (Normandie, et l'Appartement miteux à Luxembourg-Ville). Bandeau. */
export const BUILDING_DOOR_LOCKED = "C'est fermé pour l'instant. Reviens plus tard !";

// === Premier appartement : la note sur la table ===

/** Titre de la boîte de dialogue de la note de l'appartement. */
export const TITLE_NOTE_APPARTEMENT = "La note";
/** Quand : première lecture de la note sur la table blanche (étape 3 de « Cap sur la Normandie »). */
export const NOTE_ESIGELEC = [
  "Poulpette pousse la porte de l'appartement. Personne ne répond.",
  "Le canapé est là, la télé aussi... mais plus une seule affaire à eux.",
  "Sur la table blanche, une note : « Diplôme ESIGELEC — à récupérer ! »",
  "L'ESIGELEC... Poulpette n'a jamais entendu ce mot. Une piste, peut-être.",
  "Direction l'école, alors. Ce n'est pas si loin d'ici."
];
/** Quand : relecture de la note. */
export const NOTE_ESIGELEC_REPEAT = [
  "« Diplôme ESIGELEC — à récupérer ! » Poulpette la connaît par cœur, maintenant."
];

// === Devoir surveillé : la copie de chatChoux ===

/** Titre de la boîte de dialogue du bureau du professeur. */
export const TITLE_BUREAU_PROF = "Bureau du prof";
/** Quand : première fois que Poulpette tape le bureau du prof. Elle récupère l'objet « DST de math de chatChoux ». */
export const DST_MATH_FOUND = [
  "Sur le bureau du prof, une copie oubliée : le nom « chatChoux » en haut, souligné deux fois.",
  "Un DST de maths, presque impeccable. Poulpette reconnaît cette écriture entre mille.",
  "Elle la glisse précieusement dans son sac. Un petit bout de chatChoux, retrouvé."
];
/** Quand : le DST est déjà dans le sac. */
export const DST_MATH_REPEAT = ["La copie de chatChoux est bien à l'abri dans le sac de Poulpette."];

// ###########################################################################
// PERSONNAGES (dialogues des PNJ, dans l'ordre de l'histoire)
// ###########################################################################

// === Geoffrey (hall de l'ESIGELEC) ===

/** Quand : première conversation (étape 4 de « Cap sur la Normandie »). */
export const GEOFFREY_INTRO = [
  "Un grand jeune homme aux cheveux foncés lève les yeux de son téléphone. « Oh, une petite pieuvre ! Tu cherches quelqu'un ? »",
  "Poulpette décrit chatChoux et Choupisson du mieux qu'elle peut. Le visage de Geoffrey s'éclaire aussitôt.",
  "« Ah, ces deux-là ! Bien sûr que je les connais, on a fait toute la promo ensemble. »",
  "« Mais ils ne sont plus à l'ESIGELEC, tu sais. Ils viennent tout juste de finir leurs études ! »",
  "Poulpette sent son cœur se serrer un peu. Encore raté de peu."
];
/** Quand : conversations suivantes. */
export const GEOFFREY_REPEAT = ["« Toujours pas de nouvelles de plus, désolé, petite pieuvre. »"];

// === Yoann (Boucherie de Yoann) ===

/** Quand : première conversation. Il offre la terrine et débloque le Rotomagus. */
export const YOANN_INTRO = [
  "Un homme jovial, chapeau melon noir, un peu enrobé, essuie ses mains sur son tablier. « Tiens, une petite pieuvre ! »",
  "Poulpette lui décrit chatChoux et Choupisson du mieux qu'elle peut.",
  "« Ah, ces deux-là... Ça fait un sacré bout de temps que je ne les ai pas vus, dis donc. »",
  "« Tiens, prends ça — une terrine maison. C'est cadeau, pour la route ! »"
];
/** Quand : la terrine est déjà dans le sac. */
export const YOANN_REPEAT = ["« Désolé, j'ai des clients maintenant. Bonne chance, petite pieuvre ! »"];

// === Dédé (Rotomagus) ===

/** Quand : première conversation. Révèle le Luxembourg et fait apparaître le bus. */
export const DEDE_INTRO = [
  "Un serveur slalome entre les tables, plateau en équilibre. « Une pieuvre, ici ? On sert de la viande, pas du poisson… »",
  "Poulpette bafouille qu'elle ne vient pas manger. Elle décrit chatChoux et Choupisson du mieux qu'elle peut.",
  "« Ah, ceux-là ! » Le visage de Dédé s'éclaire. Il pose son plateau sur la table la plus proche.",
  "« Je les ai entendus, un soir. Leur dernier repas ici, en tant qu'étudiants, qu'ils disaient. »",
  "« Après ça, direction l'étranger. Fini les études, place à autre chose. »",
  "Le cœur de Poulpette se serre un peu. Encore raté de peu. Elle demande si Dédé se souvient d'autre chose.",
  "« Attends… oui ! Choupisson parlait du Luxembourg. Un tout petit pays, pas bien loin d'ici. »",
  "« chatChoux, aucune idée où elle file. Mais avec un pays aussi petit, tu retrouveras vite Choupisson ! »",
  "Le Luxembourg… Poulpette n'y est jamais allée. Mais elle sait maintenant où chercher. Direction le bus !"
];
/** Quand : conversations suivantes. */
export const DEDE_REPEAT = ["« Le Luxembourg, pour Choupisson… Bon courage, petite pieuvre ! »"];

// === Les vaches du champ (pur décor) ===

/** Quand : tap sur n'importe quelle Vache sauf la deuxième. */
export const VACHE_LINES = ["Meuuuh."];
/** Quand : tap sur la deuxième Vache (`vache1`), la seule qui n'aime pas le maïs. */
export const VACHE_MAIS_LINES = ["Je n'aime pas le maïs... Euh, Meuuuh !"];

// ###########################################################################
// LE BUS DE NORMANDIE
// ###########################################################################

/** Quand : toute première montée dans un bus (arrêt près du Rotomagus), avant la carte du monde. Titre : TITLE_BUS (interface.ts). */
export const BUS_DEPART = [
  "Poulpette grimpe dans le bus. Ça n'a pas l'odeur du sel, ni le roulis du Bato…",
  "De longues heures de route s'annoncent. Poulpette s'installe et ferme les yeux."
];

// ###########################################################################
// BANDEAUX D'INDICE
// ###########################################################################

/** Quand : fin de NORMANDIE_ARRIVAL. */
export const HINT_NORMANDIE_GO_APARTMENT = "Direction : l'appartement de chatChoux et Choupisson, au centre !";
/** Quand : fin de NOTE_ESIGELEC. */
export const HINT_NORMANDIE_GO_ESIGELEC = "Direction : ESIGELEC !";
/** Quand : fin de DEDE_INTRO. */
export const HINT_NORMANDIE_BUS_APPEARED = "Un bus est apparu près du Rotomagus !";
