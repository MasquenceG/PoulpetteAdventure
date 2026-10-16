/**
 * TEXTES — AUDUN-LE-TICHE (extérieur, entrée de l'immeuble, Dernier
 * appartement, Carrefour)
 *
 * Quête « Cap sur Audun-le-Tiche » : l'arrivée en bus, le Propriétaire du
 * Dernier appartement (clé de la boîte aux lettres), l'entrée de l'immeuble
 * (boîtes aux lettres, ascenseur en panne, lettre de l'hôtel de Majorque), le
 * Carrefour (plant de tomate cerise), puis le bus vers Majorque.
 *
 * Dialogues FINAUX de GAME_DESIGN.md section 6, sauf les textes marqués
 * TODO(narrative), provisoires.
 *
 * RÈGLES (voir LISEZ-MOI.md) : une réplique = une chaîne, au plus 120
 * caractères ; apostrophes typographiques et guillemets « » à conserver ;
 * ne jamais toucher aux noms des constantes (en MAJUSCULES).
 *
 * Rangement : noms -> pensées de Poulpette (dans l'ordre de l'histoire) ->
 * Propriétaire -> bandeaux d'indice.
 */

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte (aussi le titre de la boîte d'arrivée), affiché à la première arrivée. */
export const MAP_NAME_AUDUN = "Audun-le-Tiche";
/** Nom de la carte intérieure (le hall de l'immeuble). */
export const MAP_NAME_HALL_IMMEUBLE = "Entrée de l'immeuble";
/** Nom de la carte intérieure (l'étage du Propriétaire). */
export const MAP_NAME_DERNIER_APPARTEMENT = "Dernier appartement";
/** Nom de la carte intérieure (le supermarché). */
export const MAP_NAME_CARREFOUR = "Carrefour";
/** Nom de la carte intérieure (la boulangerie, facultative). Nom exact : casse de l'enseigne. */
export const MAP_NAME_BOULANGERIE = "O PÉTRIN D'AUDUN";

/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_DERNIER_APPARTEMENT = "Dernier appartement";
/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_CARREFOUR = "Carrefour";
/** Étiquette (et enseigne à peindre) de la boulangerie sur la carte extérieure. */
export const BUILDING_NAME_BOULANGERIE = "O PÉTRIN D'AUDUN";

/** Nom du PNJ (aussi le titre de sa boîte de dialogue). */
export const NAME_PROPRIETAIRE = "Propriétaire";
/** Nom du PNJ de la boulangerie (aussi le titre de sa boîte de dialogue). */
export const NAME_BOULANGERE = "Boulangère";

// ###########################################################################
// PENSÉES DE POULPETTE (narration : personne ne lui répond)
// ###########################################################################

// === L'arrivée en bus ===

/** Quand : toute première arrivée à Audun-le-Tiche (le titre de la boîte est MAP_NAME_AUDUN). Lance « Cap sur Audun-le-Tiche ». */
export const AUDUN_ARRIVAL = ["Brrr… Je n'aime pas du tout cet endroit. Mais je doit rester courageuse ! Je dois retrouver chatChoux et Choupisson."];

// === L'entrée de l'immeuble : boîtes aux lettres, ascenseur, lettre ===

/** Titre de la boîte de dialogue des boîtes aux lettres. */
export const TITLE_BOITE_AUX_LETTRES = "Boîte aux lettres";
/** Quand : tap sur les boîtes aux lettres SANS la clé. */
export const MAILBOX_LOCKED = ["Une rangée de boîtes aux lettres. Elles sont fermées à clé."];
/** Titre de la boîte de dialogue de l'ascenseur. */
export const TITLE_ASCENSEUR = "Ascenseur";
/** Quand : tap sur l'ascenseur (pur décor). */
export const ELEVATOR_BROKEN = ["Un panneau est scotché sur l'ascenseur : « HORS SERVICE ». Il faudra prendre l'escalier."];
/** Quand : boîte aux lettres déjà ouverte (la lettre est dans le Sac). */
export const MAILBOX_EMPTY = ["La boîte aux lettres est vide, maintenant."];
/** Titre de la boîte de dialogue de la lettre quand on la relit depuis le Sac. */
export const TITLE_LETTRE_HOTEL = "Lettre de l'hôtel";
/** Quand : la lettre de l'hôtel (première ouverture de la boîte, puis relecture depuis le Sac). Dernière ligne : Poulpette. */
export const LETTER_LINES = [
  "Hôtel 5 étoiles, Port de Sóller (Majorque).",
  "À l'attention de chatChoux et Choupisson.",
  "Objet : demande de satisfaction. Votre séjour vous a-t-il plu ?",
  "Dites-nous si vous avez aimé la chambre et le petit-déjeuner.",
  "Poulpette : Majorque ! C'est là qu'ils étaient ! Vite, le bus !"
];
/** Quand : première ouverture de la boîte aux lettres AVEC la clé (la lettre suit, voir LETTER_LINES). */
export const MAILBOX_OPEN = ["La clé tourne ! Il y a une grande enveloppe dans la boîte.", ...LETTER_LINES];

// === Carrefour : le rayon jardinerie et la caisse ===

/** Titre de la boîte de dialogue du rayon jardinerie. */
export const TITLE_RAYON_JARDINERIE = "Rayon jardinerie";
/** Quand : première fois que Poulpette tape le rayon. Elle récupère le plant de tomate cerise. */
export const CARREFOUR_FOUND = [
  "Au rayon jardinerie, un petit plant de tomate cerise tend ses grappes rouges. Il a l'air de bien se plaire.",
  "Poulpette le prend délicatement. Il fera très bien dans son sac."
];
/** Quand : le plant est déjà dans le sac. */
export const CARREFOUR_REPEAT = ["Le rayon jardinerie est vide : Poulpette a déjà pris le plant de tomate cerise."];
/** Titre de la boîte de dialogue de la caisse. */
export const TITLE_CAISSE = "La caisse";
/** Quand : tap sur la caisse (pur décor). */
export const CARREFOUR_CASH = ["La caisse est vide : pas un caissier à l'horizon. Poulpette repart les mains vides… ou presque."];

// === Le bus vers Majorque ===

/**
 * Quand : Poulpette monte dans le bus d'Audun-le-Tiche une fois la lettre lue (étape 3). Titre : TITLE_BUS (interface.ts).
 * TODO(narrative) : texte provisoire (la doc ne l'écrit pas), calqué sur AUDUN_DEPART (dlr.ts).
 */
export const MAJORQUE_DEPART = ["Poulpette remonte dans le bus, direction Majorque."];

// ###########################################################################
// PROPRIÉTAIRE (Dernier appartement ; dans l'ordre de l'histoire)
// ###########################################################################

/** Quand : première conversation (étape 1). Il donne la clé de la boîte aux lettres. Première réplique : Poulpette. */
export const PROPRIETAIRE_BEFORE = [
  "Poulpette : Bonjour ! Je cherche un couple, chatChoux et Choupisson.",
  "Un couple ? Oui, ils sont partis il y a un moment.",
  "Ils ont rendu l'appartement.",
  "Mais leur courrier arrive toujours. Tiens, la clé de la boîte.",
  "Elle est en bas, dans l'entrée. Regarde dedans, petite pieuvre."
];
/** Quand : Poulpette a la clé mais n'a pas encore ouvert la boîte (étape 2). */
export const PROPRIETAIRE_DURING = [
  "La boîte aux lettres est en bas, dans l'entrée.",
  "Tu as la clé. Il n'y a plus qu'à tourner !"
];
/** Quand : la lettre est lue (étape 3 et suivantes). Réplique de boucle. */
export const PROPRIETAIRE_AFTER = [
  "Je suis stupide",
  "Hein quoi ?"
];

// ###########################################################################
// BOULANGÈRE (« O PÉTRIN D'AUDUN », quête facultative des mirabelles)
// ###########################################################################

// TODO(narrative) : tous les textes de la boulangerie sont provisoires (contenu facultatif ajouté hors histoire).

/** Quand : première conversation (quête pas commencée). La quête facultative démarre à la fin. */
export const BOULANGERE_INTRO = [
  "Boulangère : Bonjour, petite pieuvre ! Ici, c'est « O PÉTRIN D'AUDUN ».",
  "Boulangère : Plus une seule tarte aux mirabelles ! Les Guêpes du verger ont tout pris.",
  "Boulangère : Rapporte-moi 3 mirabelles et je te fais une tarte. Chatouille les Guêpes, elles en lâchent !"
];
/** Quand : quête en cours, moins de 3 mirabelles dans le Sac. */
export const BOULANGERE_IN_PROGRESS = [
  "Boulangère : Alors, ces mirabelles ? Les Guêpes volent autour du verger, au nord-ouest !"
];
/** Quand : quête en cours, 3 mirabelles dans le Sac. La Tarte aux mirabelles est donnée à la fin. La dernière réplique est celle de Poulpette. */
export const BOULANGERE_TURN_IN = [
  "Boulangère : Trois belles mirabelles ! Dorées, sucrées… Je file au four !",
  "Boulangère : Et voilà, une tarte aux mirabelles toute chaude pour toi !",
  "Poulpette : Miam ! Merci !"
];
/** Quand : quête rendue. Réplique de boucle. */
export const BOULANGERE_DONE = [
  "Boulangère : Ma tarte aux mirabelles, c'est le secret d'Audun. Reviens quand tu veux !"
];

// ###########################################################################
// BANDEAUX D'INDICE
// ###########################################################################

/** Quand : fin de BOULANGERE_INTRO (la quête facultative démarre). */
export const HINT_BOULANGERIE_START = "Quête facultative : rapporte 3 mirabelles à la Boulangère.";
/** Quand : 3 mirabelles dans le Sac, quête en cours. */
export const HINT_MIRABELLES_ENOUGH = "Trois mirabelles : retourne voir la Boulangère !";
/** Quand : 3 mirabelles dans le Sac, quête pas encore commencée. */
export const HINT_MIRABELLES_NUDGE = "Trois mirabelles… la boulangerie d'Audun en cherche !";
/** Quand : fin de BOULANGERE_TURN_IN (l'objet part dans le Sac : mini-sac dessiné au bout du bandeau). */
export const HINT_GOT_TARTE = "Tu as reçu : Tarte aux mirabelles.";

/** Quand : fin de AUDUN_ARRIVAL. */
export const HINT_AUDUN_GO_APARTMENT = "Direction : le Dernier appartement, au centre !";
/** Quand : fin de PROPRIETAIRE_BEFORE (l'objet part dans le Sac : mini-sac dessiné au bout du bandeau). */
export const HINT_GOT_MAILBOX_KEY = "Tu as reçu : Clé de la boîte aux lettres.";
/** Quand : fin de MAILBOX_OPEN (l'objet part dans le Sac : mini-sac dessiné au bout du bandeau). */
export const HINT_GOT_HOTEL_LETTER = "Tu as reçu : Lettre de l'hôtel de Port de Sóller.";
