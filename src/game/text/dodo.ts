/**
 * TEXTES — ÎLE DU DODO (jardin de cassonade de la Petite chouette qui chante)
 *
 * Nom de la carte, dialogues de la Petite chouette (quête « Cap sur l'île du
 * Dodo ») et bandeaux d'indice de la récolte de cassonade.
 *
 * RÈGLES (voir LISEZ-MOI.md) : une réplique = une chaîne, au plus 120
 * caractères ; apostrophes typographiques et guillemets « » à conserver ;
 * ne jamais toucher aux noms des constantes (en MAJUSCULES).
 *
 * Rangement : noms -> Petite chouette (dans l'ordre de l'histoire) -> bandeaux.
 */

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte, affiché en grand à la première arrivée. */
export const MAP_NAME_DODO = "Île du Dodo";
/** Nom du PNJ (aussi le titre de la boîte de dialogue). */
export const NAME_CHOUETTE = "Petite chouette qui chante";

// ###########################################################################
// PETITE CHOUETTE QUI CHANTE (dialogues, dans l'ordre de l'histoire)
// ###########################################################################

// === Quête « Cap sur l'île du Dodo » ===

/** Quand : première conversation sur l'île (Poulpette arrive de chez la Grosse Marmotte). */
export const CHOUETTE_INTRO = [
  "Hou-hou… ? Oh, une petite bulle toute blanche. Bienvenue, bienvenue.",
  "Je chante pour endormir l'île. C'est pour ça qu'on l'appelle le Dodo.",
  "De la cassonade ? J'en ai un jardin entier, au nord-est. Sers-toi !",
  "Elle ne pousse qu'une fois par plant, alors cueille-la bien."
];
/** Quand : Poulpette revient lui parler avant d'avoir ses 3 cassonades. */
export const CHOUETTE_PROGRESS = [
  "La cassonade rose est la meilleure. Elle sent la barbe à papa… hou-hou.",
  "Le jardin est au nord-est, sur la mousse. Continue, petite bulle !"
];
/** Quand : Poulpette a ses 3 cassonades. Elle donne 2 beignets (et 5 XP). */
export const CHOUETTE_TURN_IN = [
  "Ton panier déborde, petite bulle ! La Marmotte va en pleurer de joie.",
  "Tiens, prends aussi ces beignets pour la route.",
  "Reviens quand tu veux. Je serai là, à chanter pour les endormis."
];
/** Quand : quête pas en cours (avant ou après), ou cassonade déjà remise. Réplique de boucle. */
export const CHOUETTE_DONE = [
  "Ah, ma petite bulle voyageuse ! Repasse me voir quand tu veux.",
  "Zzzzz... …Hou-houuuu ?"
];

// ###########################################################################
// BANDEAUX D'INDICE
// ###########################################################################

/** Quand : première arrivée sur l'île du Dodo pendant « Cap sur l'île du Dodo ». */
export const HINT_FIND_CHOUETTE = "Trouve la Petite chouette sur le ponton !";
/** Quand : fin de CHOUETTE_INTRO. */
export const HINT_SUGAR_GARDEN = "Le jardin de cassonade est au nord-est !";
/** Quand : chaque cassonade ramassée pendant la quête. `have` = en poche, `target` = à rapporter. */
export function hintSugarCount(have: number, target: number): string {
  return `Cassonade ${have}/${target}`;
}
/** Quand : fin de CHOUETTE_TURN_IN. */
export const HINT_BRING_SUGAR_HOME = "Rentre voir Guili avec la cassonade !";
/** Quand : Poulpette tombe à 0 PV sur l'île du Dodo (elle repart au ponton). */
export const HINT_DEFEAT_DODO = "Poulpette reprend son souffle au ponton…";
