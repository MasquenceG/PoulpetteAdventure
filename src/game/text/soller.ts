/**
 * TEXTES — PORT DE SÓLLER (Majorque) : extérieur, Hôtel 5 étoiles, Chambre 44,
 * Restaurant de paëlla
 *
 * Quête « Cap sur Majorque » : l'arrivée en bus, la paëlla du restaurant et le
 * gag de la Serveuse, puis les retrouvailles avec Bébé-Poulpette dans la
 * chambre 44 (qui enchaînent sur la dernière carte, la Moselle).
 *
 * Dialogues FINAUX de GAME_DESIGN.md section 6, sauf les textes marqués
 * TODO(narrative), provisoires.
 *
 * RÈGLES (voir LISEZ-MOI.md) : une réplique = une chaîne, au plus 120
 * caractères ; apostrophes typographiques et guillemets « » à conserver ;
 * ne jamais toucher aux noms des constantes (en MAJUSCULES).
 *
 * Rangement : noms -> pensées de Poulpette (dans l'ordre de l'histoire) ->
 * personnages (Serveuse, Bébé-Poulpette) -> bandeaux d'indice.
 */

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte (aussi le titre de la boîte d'arrivée), affiché à la première arrivée. */
export const MAP_NAME_SOLLER = "Port de Sóller";
/** Nom de la carte intérieure (le hall de l'hôtel). */
export const MAP_NAME_HOTEL_SOLLER = "Hôtel 5 étoiles";
/** Nom de la carte intérieure. */
export const MAP_NAME_CHAMBRE_44 = "Chambre 44";
/** Nom de la carte intérieure. */
export const MAP_NAME_RESTAURANT_PAELLA = "Restaurant de paëlla";

/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_HOTEL_SOLLER = "Hôtel 5 étoiles";
/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_RESTAURANT_PAELLA = "Restaurant de paëlla";
/** Étiquette (et enseigne à peindre) du stand de glace, en extérieur : pas de bâtiment, pas d'intérieur. */
export const STAND_NAME_GELATS = "Gelats Sóller";

/** Noms des PNJ (aussi le titre de leur boîte de dialogue). */
export const NAME_SERVEUSE = "Serveuse";
/** Nom du PNJ du stand de glace (aussi le titre de sa boîte de dialogue). */
export const NAME_GLACIER = "Glacier";
export const NAME_BEBE_POULPETTE = "Bébé-Poulpette";

// ###########################################################################
// PENSÉES DE POULPETTE (narration : personne ne lui répond)
// ###########################################################################

// === L'arrivée en bus ===

/** Quand : toute première arrivée à Port de Sóller (le titre de la boîte est MAP_NAME_SOLLER). Lance « Cap sur Majorque ». */
export const SOLLER_ARRIVAL = ["Oh ! Quelle belle baie ! Ici, je me sens bien."];

// === Restaurant de paëlla : la table (facultatif) ===

/** Titre de la boîte de dialogue de la table de la paëlla. */
export const TITLE_TABLE = "La table";
/** Quand : première fois que Poulpette tape la table. Elle prend la paëlla, PUIS la Serveuse s'écrie (SERVEUSE_FIRST). TODO(narrative) : texte provisoire. */
export const PAELLA_FOUND = ["Sur la table, une énorme paëlla de poulet fume encore. Poulpette la prend, tout doucement."];
/** Quand : la paëlla est déjà dans le sac. TODO(narrative) : texte provisoire. */
export const PAELLA_REPEAT = ["La table est vide : Poulpette a déjà pris la paëlla de poulet."];

// ###########################################################################
// PERSONNAGES (dialogues des PNJ, dans l'ordre de l'histoire)
// ###########################################################################

// === Serveuse (Restaurant de paëlla) ===

/** Titre de la boîte de dialogue du gag de la Serveuse (la paëlla vient d'être prise). */
export const TITLE_RESTAURANT = "Restaurant de paëlla";
/** Quand : juste après que Poulpette a pris la paëlla ; elle s'enfuit ensuite à la promenade. Les deux voix sont préfixées. */
export const SERVEUSE_FIRST = [
  "Serveuse : Oh, mon prochain repas ! Viens là, dans mon assiette !",
  "Poulpette : Aaah ! Je m'en vais !"
];
/** Quand : tap sur la Serveuse alors que la paëlla est déjà dans le sac. */
export const SERVEUSE_BACK = ["Serveuse : Je plaisantais, petite pieuvre ! C'était pour la paëlla !"];
/** Quand : tap sur la Serveuse sans avoir pris la paëlla. TODO(narrative) : texte provisoire. */
export const SERVEUSE_HELLO = ["Serveuse : Bienvenue ! La paëlla de poulet du jour est sur la table."];

// === Bébé-Poulpette (Chambre 44) ===

/** Quand : conversation dans la chambre 44 (étape 3). Se termine par le fondu vers la Moselle. Les répliques de Poulpette sont préfixées. */
export const BEBE_POULPETTE_LINES = [
  "Grande sœur ! C'est vraiment toi ? Bloup !",
  "Poulpette : Bébé-Poulpette ! Tu m'as tellement manqué !",
  "Les deux amis sont partis juste avant moi. Bloup !",
  "Ils sont rentrés, à l'est de la Moselle, à la frontière.",
  "On rentre ensemble ? Dis oui, dis oui !",
  "Poulpette : Oui ! Allons les retrouver, toutes les deux !"
];

// === Glacier (stand « Gelats Sóller », quête facultative des Touristes) ===

// TODO(narrative) : tous les textes du Glacier sont provisoires (contenu facultatif ajouté hors histoire).

/** Quand : première conversation (quête pas commencée). La quête facultative démarre à la fin. */
export const GLACIER_INTRO = [
  "Glacier : Ay ay ay ! Mes clients ont fui : des Touristes squattent ma terrasse !",
  "Glacier : Chatouille-m'en deux et je t'offre une glace. Une vraie, à l'orange !"
];
/** Quand : quête en cours, moins de 2 Touristes chassés. */
export const GLACIER_IN_PROGRESS = [
  "Glacier : Alors, ces Touristes ? Ils traînent devant mon stand, côté plage !"
];
/** Quand : quête en cours, 2 Touristes chassés. La Glace à l'orange est donnée à la fin. */
export const GLACIER_TURN_IN = [
  "Glacier : Ma terrasse est libre ! Merci, petite pieuvre !",
  "Glacier : Tiens, une glace à l'orange. Les oranges de Sóller, il n'y a pas meilleur !"
];
/** Quand : quête rendue. Réplique de boucle. */
export const GLACIER_DONE = [
  "Glacier : Les oranges de Sóller poussent dans la vallée, derrière les montagnes. Reviens quand tu veux !"
];

// ###########################################################################
// BANDEAUX D'INDICE
// ###########################################################################

/** Quand : fin de GLACIER_INTRO (la quête facultative démarre). */
export const HINT_GLACIER_START = "Quête facultative : chasse 2 Touristes de la terrasse du Glacier.";
/** Quand : un Touriste est chassé pendant la quête. `n` = déjà chassés, `target` = à chasser. */
export function hintTouristes(n: number, target: number): string {
  return `Touristes chassés : ${n}/${target}`;
}
/** Quand : le compteur de Touristes est plein, quête en cours. */
export const HINT_GLACIER_DONE = "La terrasse est libre : retourne voir le Glacier !";
/** Quand : fin de GLACIER_TURN_IN (l'objet part dans le Sac : mini-sac dessiné au bout du bandeau). */
export const HINT_GOT_GLACE = "Tu as reçu : Glace à l'orange.";

/** Quand : fin de SOLLER_ARRIVAL. */
export const HINT_SOLLER_GO_HOTEL = "Direction : l'Hôtel 5 étoiles, face à la baie !";
