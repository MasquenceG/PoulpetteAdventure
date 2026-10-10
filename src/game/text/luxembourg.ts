/**
 * TEXTES — LUXEMBOURG-VILLE (extérieur, Clausen, Appartement miteux et sa
 * chambre, Belval, Gare centrale)
 *
 * Quête « Cap sur le Luxembourg » : l'arrivée en bus, Charel et la veste de
 * Choupisson au bar Clausen, l'Appartement miteux (porte fermée, cuisine, note
 * « Stage terminé ! »), Petit-Choupisson à Belval, le panneau des départs de la
 * Gare centrale qui annonce DLR.
 *
 * RÈGLES (voir LISEZ-MOI.md) : une réplique = une chaîne, au plus 120
 * caractères ; apostrophes typographiques et guillemets « » à conserver ;
 * ne jamais toucher aux noms des constantes (en MAJUSCULES).
 *
 * Rangement : noms -> pensées de Poulpette (dans l'ordre de l'histoire) ->
 * personnages (Charel, Petit-Choupisson) -> bandeaux d'indice.
 */

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte (aussi le titre de la boîte d'arrivée), affiché à la première arrivée. */
export const MAP_NAME_LUXEMBOURG = "Luxembourg-Ville";
/** Nom de la carte intérieure (le bar). */
export const MAP_NAME_CLAUSEN = "Clausen";
/** Nom de la carte intérieure. */
export const MAP_NAME_APPARTEMENT_MITEUX = "Appartement miteux";
/** Nom de la carte intérieure (la chambre de l'Appartement miteux). */
export const MAP_NAME_APPARTEMENT_MITEUX_CHAMBRE = "Chambre";

/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_CLAUSEN = "Clausen";
/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_APPARTEMENT_MITEUX = "Appartement miteux";

/** Noms des PNJ (aussi le titre de leur boîte de dialogue). */
export const NAME_CHAREL = "Charel";
export const NAME_PETIT_CHOUPISSON = "Petit-Choupisson";

// ###########################################################################
// PENSÉES DE POULPETTE (narration : personne ne lui répond)
// ###########################################################################

// === L'arrivée en bus ===

/** Quand : toute première arrivée à Luxembourg-Ville (le titre de la boîte est MAP_NAME_LUXEMBOURG). Lance « Cap sur le Luxembourg ». */
export const LUXEMBOURG_ARRIVAL = [
  "Après un très long trajet, le bus s'arrête enfin. Gare centrale, Luxembourg-Ville.",
  "Des rues pavées à perte de vue, et bien plus de monde que sur n'importe quelle île…",
  "Poulpette n'a aucune piste précise. Juste l'idée qu'un petit pays ne cache pas grand-chose bien longtemps."
];

// === Clausen : l'alambic et la table du fond (la veste et la clé) ===

/** Titre de la boîte de dialogue de l'alambic. */
export const TITLE_ALAMBIC = "L'alambic";
/** Quand : tap sur l'alambic du bar (pur décor). */
export const ALAMBIC_LINES = ["Très bel alambic. Je ne devrais pas y toucher."];
/** Titre de la boîte de dialogue de la table du fond. */
export const TITLE_TABLE_DU_FOND = "Table du fond";
/** Quand : première fois que Poulpette tape la table du fond. Elle prend la veste de Choupisson et la clé. */
export const KEY_TABLE_FOUND = [
  "Sur une table au fond, une veste oubliée… Poulpette la reconnaît aussitôt : celle de Choupisson !",
  "Une clé dépasse d'une poche. Quelle tête en l'air, ce Choupisson !",
  "Poulpette emporte la veste et la clé, le cœur battant. Elle sait maintenant où chercher : leur appartement."
];
/** Quand : la clé est déjà dans le sac. */
export const KEY_TABLE_REPEAT = ["La table du fond est vide : Poulpette a déjà pris la veste de Choupisson et la clé."];

// === L'Appartement miteux : la porte fermée, la cuisine, la note ===

/** Quand : Poulpette s'approche de la porte de l'Appartement miteux sans la clé (titre : TITLE_DOOR_LOCKED, interface.ts). */
export const APPARTEMENT_LOCKED = [
  "La porte est fermée à clé. Poulpette tire, pousse, tourne la poignée dans tous les sens… rien à faire.",
  "Pas de clé dans le sac. Elle doit bien traîner quelque part, du côté de Clausen, là où les jeunes se retrouvent !"
];
/** Titre de la boîte de dialogue de la cuisine. */
export const TITLE_CUISINE = "La cuisine";
/** Quand : tap sur la cuisine de l'Appartement miteux (pur décor). */
export const KITCHEN_FLAVOR = [
  "La cuisine est minuscule, et pas très nette : un évier plein, une plaque poussiéreuse.",
  "Pas franchement le genre d'endroit où l'on a envie de s'attarder…"
];
/** Titre de la boîte de dialogue de la note de la chambre. */
export const TITLE_NOTE_CHAMBRE = "La note";
/** Quand : première lecture de la note sur le bureau de la chambre (étape 3 de « Cap sur le Luxembourg »). */
export const STUDY_NOTE_FOUND = [
  "Dans la chambre, un bureau et un lit sans drap. Personne n'habite plus vraiment ici.",
  "Sur le bureau, un mot griffonné à la va-vite : « Stage terminé ! »",
  "Poulpette reconnaît l'écriture pressée de Choupisson. Encore raté de peu…",
  "Il doit bien rester une trace de lui, quelque part en ville. Poulpette continue de chercher."
];
/** Quand : relecture de la note. */
export const STUDY_NOTE_REPEAT = ["« Stage terminé ! » Poulpette connaît ce mot par cœur, maintenant."];

// === La Gare centrale : le panneau des départs ===

/** Titre de la boîte de dialogue du panneau. */
export const TITLE_PANNEAU_DEPARTS = "Panneau des départs";
/** Quand : Poulpette monte dans le bus de la Gare centrale après avoir vu Petit-Choupisson (étape 4). Fait apparaître DLR. */
export const DLR_HINT = [
  "Sur le grand panneau des départs de la Gare centrale, une nouvelle ligne vient de s'allumer : « DLR ».",
  "Poulpette se souvient : c'est là-bas que chatChoux était. Une prochaine destination, pour bientôt."
];

// ###########################################################################
// PERSONNAGES (dialogues des PNJ, dans l'ordre de l'histoire)
// ###########################################################################

// === Charel (barman de Clausen, parle luxembourgeois ; pur décor) ===

/** Quand : tap sur Charel (toujours la même scène). */
export const CHAREL_LINES = [
  "Un jeune barman aux cheveux noirs bien coiffés essuie un verre derrière le comptoir. « Moien ! Wéi geet et ? »",
  "Poulpette ne comprend pas un mot. Elle sourit poliment et le laisse à son service.",
  "Charel hausse les épaules, sourire aux lèvres, et retourne tranquillement à ses verres."
];

// === Petit-Choupisson (place de Belval) ===

/** Quand : première conversation (étape 4 de « Cap sur le Luxembourg »). */
export const PETIT_CHOUPISSON_INTRO = [
  "Un petit hérisson trapu trottine sur la place de Belval. Poulpette le reconnaît tout de suite : Petit-Choupisson !",
  "« Poulpette ?! Ça alors ! Je reviens tout juste de DLR — c'est là-bas que chatChoux était, tu sais… »",
  "Poulpette ne le laisse pas finir : « L'Allemagne ! J'y vais tout de suite, merci Petit-Choupisson ! »",
  "Petit-Choupisson cligne des yeux, sa phrase encore à moitié dite. Il abandonne et lui sourit.",
  "« Bon courage, alors ! » lance-t-il derrière elle, tandis que Poulpette repart déjà vers la Gare centrale."
];
/** Quand : conversations suivantes. */
export const PETIT_CHOUPISSON_REPEAT = ["« Ça alors, toujours en route pour l'Allemagne ? Bon vent, Poulpette ! »"];

// ###########################################################################
// BANDEAUX D'INDICE
// ###########################################################################

/** Quand : fin de LUXEMBOURG_ARRIVAL. */
export const HINT_LUXEMBOURG_GO_CLAUSEN = "Direction : Clausen, là où traînent les jeunes !";
/** Quand : fin de KEY_TABLE_FOUND (la veste et la clé sont dans le sac). */
export const HINT_KEY_AND_JACKET_IN_BAG = "La veste de Choupisson et la clé de l'appartement miteux sont dans le sac !";
/** Quand : fin de STUDY_NOTE_FOUND. */
export const HINT_FIND_PETIT_CHOUPISSON = "Petit-Choupisson est peut-être quelque part en ville...";
/** Quand : fin de PETIT_CHOUPISSON_INTRO. */
export const HINT_BACK_TO_STATION = "Retourne à la Gare centrale !";
