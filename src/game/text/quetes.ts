/**
 * TEXTES — JOURNAL DE QUÊTES (onglet « Quêtes » du Sac)
 *
 * Pour chaque quête : son titre, le libellé de chacune de ses étapes (dans
 * l'ordre où elles apparaissent) et l'indice « → … » qui dit quoi faire
 * ensuite. Une étape n'est montrée qu'une fois atteinte (pas de spoiler). Les
 * libellés longs se replient tout seuls sur plusieurs lignes.
 *
 * Les petites fonctions (`questWelcomeStepKills`…) servent aux libellés avec un
 * compteur : elles reçoivent le nombre à afficher, rien d'autre. Ne pas
 * toucher à la partie entre parenthèses ni aux ${…}.
 *
 * Rangement : une section par quête, dans l'ordre de l'histoire. Les quêtes
 * « Cap sur … » sont les voyages de Poulpette (voir aussi les fichiers par
 * carte pour les dialogues).
 *
 * TODO(narrative) : titres et libellés des étapes de « Cap sur DLR »,
 * « Cap sur Audun-le-Tiche » et « Cap sur Majorque » sont provisoires, à relire.
 */

// ###########################################################################
// SANS QUÊTE
// ###########################################################################

/** Quand : aucune quête n'est visible dans le journal (au tout début). */
export const QUESTS_NONE = "(aucune quête en cours)";
/** Quand : même situation, deuxième ligne. */
export const QUESTS_START_HINT = "Va donc saluer Grosse Marmotte !";

// ###########################################################################
// QUÊTE 1 — Bienvenue chez les Guilis (île des Guilis)
// ###########################################################################

export const QUEST_WELCOME_TITLE = "Bienvenue sur l'île des Guilis";
/** Étape : chatouiller les Chats. `kills` = déjà chatouillés (sur 3). */
export function questWelcomeStepKills(kills: number): string {
  return `Chatouiller 3 Chats (${kills}/3)`;
}
/** Indice : les 3 Chats sont chatouillés. */
export const QUEST_WELCOME_NEXT_TURN_IN = "Retourne voir Grosse Marmotte !";

// ###########################################################################
// QUÊTE 2 — Cap sur l'île du Dodo
// ###########################################################################

export const QUEST_VOYAGE_TITLE = "Cap sur l'île du Dodo";
export const QUEST_VOYAGE_STEP_1 = "Aider Grosse Marmotte à préparer Le Bato";
export const QUEST_VOYAGE_STEP_2 = "Saluer Petite Chouette qui chante";
/** Étape : récolter la cassonade. `have` = déjà récoltées (sur 3). */
export function questVoyageStepSugar(have: number): string {
  return `Récolter de la cassonade (${have}/3)`;
}
export const QUEST_VOYAGE_STEP_4 = "Rapporter la cassonade à Grosse Marmotte";
/** Indice : la cassonade est récoltée. */
export const QUEST_VOYAGE_NEXT_TURN_IN = "Rentre voir Grosse Marmotte !";

// ###########################################################################
// QUÊTE 3 — Cap sur la Normandie
// ###########################################################################

export const QUEST_NORMANDIE_TITLE = "Cap sur la Normandie";
export const QUEST_NORMANDIE_STEP_1 = "Repenser à chatChoux et Choupisson (revoir la photo)";
export const QUEST_NORMANDIE_STEP_2 = "Demander à Grosse Marmotte si elle sait où ils sont";
export const QUEST_NORMANDIE_STEP_3 = "Trouver leur appartement en Normandie";
export const QUEST_NORMANDIE_STEP_4 = "Trouver quelqu'un qui les a connus à l'ESIGELEC";
/** Indice : la note de l'appartement est lue. */
export const QUEST_NORMANDIE_NEXT_ESIGELEC = "Direction : ESIGELEC !";

// ###########################################################################
// QUÊTE 4 — Cap sur le Luxembourg
// ###########################################################################

export const QUEST_LUXEMBOURG_TITLE = "Cap sur le Luxembourg";
export const QUEST_LUXEMBOURG_STEP_1 = "Prendre le bus à Normandie";
export const QUEST_LUXEMBOURG_STEP_2 = "Trouver la clé de l'appartement, à Clausen";
export const QUEST_LUXEMBOURG_STEP_3 = "Trouver l'Appartement miteux et la note de Choupisson";
export const QUEST_LUXEMBOURG_STEP_4 = "Retrouver Petit-Choupisson à Belval";
export const QUEST_LUXEMBOURG_STEP_5 = "Retourner à la Gare centrale";
/** Indice : retour à la Gare centrale fait. */
export const QUEST_LUXEMBOURG_NEXT_DLR = "Direction : DLR ?";

// ###########################################################################
// QUÊTE 5 — Cap sur DLR (provisoire)
// ###########################################################################

export const QUEST_DLR_TITLE = "Cap sur DLR";
export const QUEST_DLR_STEP_1 = "Arriver à DLR en bus";
export const QUEST_DLR_STEP_2 = "Trouver Christof, au Laboratoire mécatronique";
/**
 * Étape : nettoyer le site. `kehrbots` / `chariots` = déjà chatouillés ;
 * `kehrbotsTarget` / `chariotsTarget` = à chatouiller.
 */
export function questDlrStepCleanUp(
  kehrbots: number,
  chariots: number,
  kehrbotsTarget: number,
  chariotsTarget: number
): string {
  return `Nettoyer DLR : Kehrbots ${kehrbots}/${kehrbotsTarget}, Chariots fous ${chariots}/${chariotsTarget}`;
}
export const QUEST_DLR_STEP_4 = "Retourner voir Christof";
export const QUEST_DLR_STEP_5 = "Reprendre le bus vers Audun-le-Tiche";
/** Indice : la carte est nettoyée. */
export const QUEST_DLR_NEXT_CHRISTOF = "Retourne voir Christof !";
/** Indice : Christof a parlé d'Audun-le-Tiche. */
export const QUEST_DLR_NEXT_BUS = "Direction : le bus, vers Audun-le-Tiche !";

// ###########################################################################
// QUÊTE 6 — Cap sur Audun-le-Tiche (provisoire)
// ###########################################################################

export const QUEST_AUDUN_TITLE = "Cap sur Audun-le-Tiche";
export const QUEST_AUDUN_STEP_1 = "Arriver à Audun-le-Tiche en bus";
export const QUEST_AUDUN_STEP_2 = "Parler au Propriétaire, au Dernier appartement";
export const QUEST_AUDUN_STEP_3 = "Ouvrir la boîte aux lettres avec la clé";
export const QUEST_AUDUN_STEP_4 = "Reprendre le bus, direction Majorque";
/** Indice : Poulpette a la clé de la boîte aux lettres. */
export const QUEST_AUDUN_NEXT_MAILBOX = "La boîte aux lettres est dans l'entrée du Dernier appartement !";
/** Indice : la lettre est lue. */
export const QUEST_AUDUN_NEXT_BUS = "Direction : le bus, vers Majorque !";

// ###########################################################################
// QUÊTE 7 — Cap sur Majorque (provisoire)
// ###########################################################################

export const QUEST_MAJORQUE_TITLE = "Cap sur Majorque";
export const QUEST_MAJORQUE_STEP_1 = "Arriver à Port de Sóller";
export const QUEST_MAJORQUE_STEP_2 = "Explorer le port (la paëlla du restaurant, facultatif)";
export const QUEST_MAJORQUE_STEP_3 = "Trouver la chambre 44, à l'Hôtel 5 étoiles";
export const QUEST_MAJORQUE_STEP_4 = "Retrouver Bébé-Poulpette";
export const QUEST_MAJORQUE_STEP_5 = "Rentrer ensemble";
/** Indice : Poulpette est arrivée au port. */
export const QUEST_MAJORQUE_NEXT_HOTEL = "Direction : l'Hôtel 5 étoiles, chambre 44 !";
/** Indice : Poulpette est dans la chambre 44. */
export const QUEST_MAJORQUE_NEXT_BEBE = "Parle à la petite poulpette !";

// ###########################################################################
// QUÊTE 8 — Cap sur la Moselle (la dernière)
// ###########################################################################

export const QUEST_MOSELLE_TITLE = "Cap sur la Moselle";
export const QUEST_MOSELLE_STEP_1 = "Arriver dans l'Est de la Moselle frontalière";
export const QUEST_MOSELLE_STEP_2 = "Retrouver chatChoux et Choupisson, dans le salon de leur maison";
/** Indice : Poulpette est arrivée en Moselle. */
export const QUEST_MOSELLE_NEXT_HOUSE = "Entre dans la maison, au bout du chemin : le salon t'attend !";

// ###########################################################################
// QUÊTES FACULTATIVES — commerces d'Audun-le-Tiche et de Port de Sóller
// ###########################################################################

// TODO(narrative) : titres et libellés provisoires, à relire.

export const QUEST_BOULANGERIE_TITLE = "Les mirabelles de la Boulangère (facultatif)";
/** Étape : rapporter les mirabelles. `have` = dans le Sac, `target` = à rapporter. */
export function questBoulangerieStepMirabelles(have: number, target: number): string {
  return `Rapporter ${target} mirabelles à la Boulangère (${have}/${target})`;
}
/** Indice : les mirabelles sont dans le Sac. */
export const QUEST_BOULANGERIE_NEXT_TURN_IN = "Retourne voir la Boulangère, à O PÉTRIN D'AUDUN !";

export const QUEST_GLACIER_TITLE = "La terrasse du Glacier (facultatif)";
/** Étape : chasser les Touristes. `n` = déjà chassés, `target` = à chasser. */
export function questGlacierStepTouristes(n: number, target: number): string {
  return `Chasser ${target} Touristes de la terrasse (${n}/${target})`;
}
/** Indice : les Touristes sont chassés. */
export const QUEST_GLACIER_NEXT_TURN_IN = "Retourne voir le Glacier, à Gelats Sóller !";
