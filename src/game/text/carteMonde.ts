/**
 * TEXTES — CARTE DU MONDE (la Mer des Bulles)
 *
 * L'écran qui s'ouvre quand Poulpette monte sur Le Bato ou dans un bus : titre,
 * fiche de chaque destination (le nom est celui de la carte, voir les fichiers
 * par carte), boutons et ligne de transport.
 *
 * RÈGLES (voir LISEZ-MOI.md) : ne jamais toucher aux noms des constantes (en
 * MAJUSCULES) ; garder les apostrophes et points de suspension typographiques.
 * Le nom d'une destination vient de MAP_NAME_* (guilis.ts, dodo.ts, …) : pour
 * le changer, modifier le nom de la carte dans son fichier.
 *
 * Rangement : en-tête de l'écran -> fiches des destinations (dans l'ordre de
 * l'histoire) -> bas de fiche et boutons.
 */

// ###########################################################################
// EN-TÊTE DE L'ÉCRAN
// ###########################################################################

/** Titre en haut à gauche de l'écran. */
export const WORLD_MAP_TITLE = "La Mer des Bulles";
/** Sous-titre sous le titre. */
export const WORLD_MAP_SUBTITLE = "Où va-t-on aujourd'hui ?";

// ###########################################################################
// FICHES DES DESTINATIONS (une phrase sous le nom de la destination)
// ###########################################################################

/** Île des Guilis. */
export const WORLD_MAP_INFO_GUILIS = "Ta maison, Guili et la plage.";
/** Île du Dodo. */
export const WORLD_MAP_INFO_DODO = "Le jardin de cassonade de la Petite chouette.";
/** Normandie. */
export const WORLD_MAP_INFO_NORMANDIE = "Un bocage inconnu, et la piste de ChatChoux et Choupisson.";
/** Luxembourg-Ville. */
export const WORLD_MAP_INFO_LUXEMBOURG = "Un long trajet en bus depuis Normandie, sur la piste de Choupisson.";
/** DLR (Allemagne). */
export const WORLD_MAP_INFO_DLR = "Un centre de recherche allemand : ChatChoux y a fait son stage.";
/** Audun-le-Tiche. */
export const WORLD_MAP_INFO_AUDUN = "Une ville-village grise de Lorraine : ChatChoux et Choupisson y ont logé.";
/** Port de Sóller. */
export const WORLD_MAP_INFO_SOLLER = "Majorque : une baie au grand soleil, et une chambre 44.";
/** Est de la Moselle frontalière. */
export const WORLD_MAP_INFO_MOSELLE = "La maison de ChatChoux et Choupisson, à l'est de la Moselle frontalière.";

// ###########################################################################
// BAS DE FICHE ET BOUTONS
// ###########################################################################

/** Quand : la destination n'est pas encore joignable (à la place de sa fiche). */
export const WORLD_MAP_TOO_FAR = "Trop loin pour aujourd'hui…";
/** Ligne de transport sous la fiche d'une destination atteinte en bus. */
export const WORLD_MAP_TRIP_BUS = "Voyage gratuit — en bus";
/** Ligne de transport sous la fiche d'une destination atteinte par Le Bato. */
export const WORLD_MAP_TRIP_BOAT = "Voyage gratuit — Le Bato";
/** Bouton de départ pour une destination en bus. */
export const WORLD_MAP_GO_BUS = "Monter dans le bus";
/** Bouton de départ pour une destination en bateau. */
export const WORLD_MAP_GO_BOAT = "Larguer les amarres";
