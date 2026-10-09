/**
 * TEXTES — ÎLE DES GUILIS ET MAISON DE POULPETTE (carte de départ, hub)
 *
 * Tout ce qui s'affiche sur l'île des Guilis et dans la maison de Poulpette :
 * noms des lieux, pensées de Poulpette, dialogues de la Grosse Marmotte (quêtes
 * « Bienvenue chez les Guilis », « Cap sur l'île du Dodo » et « Cap sur la
 * Normandie »), bandeaux d'indice et Le Bato (le bateau du ponton).
 *
 * RÈGLES (voir LISEZ-MOI.md) :
 *  - une réplique = une chaîne ; au plus 120 caractères par réplique ;
 *  - apostrophes typographiques et guillemets « » à conserver tels quels ;
 *  - ne jamais toucher aux noms des constantes (en MAJUSCULES) : le code les utilise.
 *
 * Rangement : noms -> pensées de Poulpette -> Grosse Marmotte (dans l'ordre de
 * l'histoire) -> Le Bato -> bandeaux d'indice.
 */

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte, affiché en grand à la première arrivée (Île des Guilis). */
export const MAP_NAME_GUILIS = "Île des Guilis";
/** Nom de la carte, affiché en grand à la première arrivée (intérieur de la maison). */
export const MAP_NAME_MAISON = "Maison de Poulpette";
/** Nom du PNJ (aussi le titre de la boîte de dialogue). */
export const NAME_MARMOTTE = "Grosse Marmotte";

// ###########################################################################
// PENSÉES DE POULPETTE (narration : personne ne lui répond)
// ###########################################################################

// === La maison de Poulpette ===

/** Titre de la boîte de dialogue des pensées d'ambiance de la maison. */
export const TITLE_MAISON = "Maison";
/** Quand : la toute première fois que Poulpette entre dans sa maison (maison de niveau 1). */
export const HOME_AMBIANCE = [
  "Un lit d'algues, une lampe-coquillage, et ça sent bon le sel.",
  "C'est encore un peu vide… mais c'est déjà chez elle."
];
/** Quand : première entrée dans la maison APRÈS une amélioration (inutilisé tant que l'établi est en pause). */
export const HOME_AMBIANCE_UPGRADED = [
  "Un lit d'algues, une lampe-coquillage, et ça sent bon le sel.",
  "Poulpette range son butin : la maison a l'air toute contente."
];

// === L'établi et le lit ===

/** Quand : Poulpette tape l'établi de la maison (l'amélioration de la maison est en pause). Bandeau. */
export const HINT_WORKBENCH_PAUSED = "L'établi est en pause. Reviens avec de nouvelles cartes explorées !";
/** Quand : à la fin de la sieste (tap sur le lit). Bandeau. */
export const HINT_NAP_DONE = "Poulpette a fait une bonne sieste !";

// === La photo sur le mur (ChatChoux et Choupisson) ===

/** Titre de la boîte de dialogue de la photo. */
export const TITLE_PHOTO = "La photo";
/** Quand : tap sur la photo AVANT que la Grosse Marmotte ait parlé de la photo (MARMOTTE_PHOTO_HINT). */
export const PHOTO_FLAVOR = [
  "Une photo sur le mur : ChatChoux et Choupisson, tout sourire.",
  "Ça, c'était le bon temps..."
];
/** Quand : tap sur la photo APRÈS MARMOTTE_PHOTO_HINT, tant que « Cap sur la Normandie » n'est pas lancée. Elle la lance. */
export const PHOTO_MEMORY = [
  "Poulpette s'arrête devant la photo, plus longtemps que d'habitude.",
  "Ça fait un sacré bail qu'elle n'a pas vu ChatChoux et Choupisson...",
  "Elle devrait peut-être demander à la Grosse Marmotte si elle sait où ils sont."
];
/** Quand : tap sur la photo une fois « Cap sur la Normandie » lancée (en boucle). */
export const PHOTO_ACTIVE_LOOP = [
  "La photo, encore. Poulpette sourit, un peu nostalgique.",
  "Elle les retrouvera. Elle en est sûre."
];

// ###########################################################################
// GROSSE MARMOTTE (dialogues, dans l'ordre de l'histoire)
// ###########################################################################

// === Quête « Bienvenue chez les Guilis » (chatouiller 3 Chats) ===

/** Quand : première conversation (la quête n'est pas encore lancée). Lance la quête. */
export const MARMOTTE_INTRO = [
  "Bonjour Poulpette ! Les Chats embêtent toute la plage…",
  "Tapote le bouton épée pour les chatouiller. Élimine-en 3, veux-tu ?",
  "Si tu as bobo, va faire une sieste dans ton lit : ça soigne tout !"
];
/** Quand : quête en cours, moins de 3 Chats chatouillés. */
export const MARMOTTE_IN_PROGRESS = ["Alors, ces Chats ? Il t'en reste à chatouiller sur la plage !"];
/** Quand : quête en cours, les 3 Chats sont chatouillés. Donne 2 beignets et 20 XP. */
export const MARMOTTE_TURN_IN = [
  "Bravo Poulpette, tu es la fierté de l'île des Guilis !",
  "Tiens : deux beignets tout chauds, et plein d'expérience !"
];

// === Quête « Cap sur l'île du Dodo » (rapporter 3 cassonades) ===

/** Quand : première conversation après « Bienvenue chez les Guilis ». Lance la quête et débloque Le Bato. */
export const MARMOTTE_VOYAGE_START = [
  "Poulpette ! Grande nouvelle : la Fête des Bulles, c'est bientôt !",
  "Mais mon four fait la tête : je n'ai plus une miette de cassonade.",
  "Ça pousse en face, sur l'île du Dodo. Prends Le Bato au ponton !",
  "Demande à la Petite chouette qui chante, elle en a tout un jardin !"
];
/** Quand : quête en cours, Poulpette n'a pas encore fini de récolter. */
export const MARMOTTE_VOYAGE_PROGRESS = [
  "Alors, cette cassonade ? Mon four ronronne déjà d'impatience !",
  "Le Bato t'attend au ponton. Il adore la traversée !"
];
/** Quand : Poulpette a vu la Petite chouette mais n'a pas ses 3 cassonades en poche. */
export const MARMOTTE_MISSING_SUGAR = [
  "Il me faut trois cassonades pour lancer la pâte, Poulpette !",
  "Retourne en cueillir dans le jardin de la Petite chouette."
];
/** Quand : Poulpette rapporte les 3 cassonades. Termine la quête (10 XP). */
export const MARMOTTE_VOYAGE_TURN_IN = [
  "Oooh, de la cassonade toute fraîche ! Elle sent encore les embruns.",
  "Je lance la pâte tout de suite. La Fête des Bulles est sauvée !",
  "Tiens, voilà de quoi te remercier, Poulpette !"
];

// === Quête « Cap sur la Normandie » (la photo, puis la piste) ===

/** Quand : « Cap sur l'île du Dodo » est finie, première conversation. Elle pousse Poulpette vers la photo. */
export const MARMOTTE_PHOTO_HINT = [
  "Dis, Poulpette... j'ai toujours aimé cette photo chez toi.",
  "Celle sur ton mur, avec deux visages qu'on ne voit plus par ici.",
  "Ça ne te dirait pas d'aller la regarder, à l'occasion ?"
];
/** Quand : même situation, mais la Marmotte a déjà parlé de la photo (répétition tant que Poulpette ne l'a pas regardée). */
export const MARMOTTE_PHOTO_REMINDER = [
  "Tu es repassée devant ta photo, Poulpette ? Vas-y, ça te fera du bien."
];
/** Quand : Poulpette a regardé la photo (étape 1 de « Cap sur la Normandie »). Débloque la Normandie. */
export const MARMOTTE_WHEREABOUTS = [
  "Ah, cette photo ! Je me souviens bien de ces deux-là, tiens.",
  "La dernière fois que je les ai vus, c'était en Normandie.",
  "Ils avaient un appartement là-bas, tous les deux, à l'autre bout de la mer.",
  "Le Bato peut t'y mener, Poulpette. Il connaît la route !",
  "Va donc voir si tu les retrouves. Et dis-leur bonjour de ma part !"
];
/** Quand : Normandie débloquée, Poulpette n'a pas encore trouvé le mot de l'ESIGELEC. */
export const MARMOTTE_NORMANDIE_REMINDER = [
  "Le Bato t'attend, Poulpette. La Normandie, c'est par là !"
];
/** Quand : Poulpette a trouvé le mot « Diplôme ESIGELEC » dans l'appartement (étape 3 et suivantes). */
export const MARMOTTE_ESIGELEC_REMINDER = [
  "Alors, cette ESIGELEC ? Je croise les doigts pour toi, Poulpette !"
];

// === Après toutes ces quêtes (et par défaut) ===

/** Quand : toutes les autres situations (réplique de boucle de fin). */
export const MARMOTTE_DONE = [
  "Ça sent le beignet chaud dans toute l'île. Merci Poulpette !",
  "Repasse quand tu veux, la marmite est toujours pleine."
];

// ###########################################################################
// LE BATO (le bateau du ponton)
// ###########################################################################

/** Titre de la boîte de dialogue du bateau. */
export const TITLE_BATO = "Le Bato";
/** Quand : Poulpette monte sur le Bato avant d'avoir reçu la quête du voyage. */
export const BOAT_LOCKED = ["Le Bato dort au ponton. Il attend une bonne raison de partir."];
/** Quand : la toute première fois que Poulpette embarque (juste avant la carte du monde). */
export const BOAT_DEPART = [
  "Poulpette grimpe dans Le Bato. Le vent sent le sucre chaud !",
  "Cap sur la Mer des Bulles ! Les Guilis agitent leurs petites nageoires."
];

// ###########################################################################
// BANDEAUX D'INDICE (petit message en haut de l'écran)
// ###########################################################################

/** Quand : Poulpette accepte « Bienvenue chez les Guilis » (fin de MARMOTTE_INTRO). */
export const HINT_QUEST_WELCOME_START = "Nouvelle quête : Bienvenue chez les Guilis (voir le Sac)";
/** Quand : à chaque Chat chatouillé. `kills` = déjà chatouillés, `target` = à chatouiller. */
export function hintCatsKilled(kills: number, target: number): string {
  return `Chats ${kills}/${target}`;
}
/** Quand : fin de MARMOTTE_TURN_IN. */
export const HINT_QUEST_WELCOME_REWARD = "Récompense : 2 Beignets de Guili + 20 XP !";
/** Quand : Poulpette accepte « Cap sur l'île du Dodo » (fin de MARMOTTE_VOYAGE_START). */
export const HINT_QUEST_VOYAGE_START = "Nouvelle quête : Cap sur l'île des Ronrons (voir le Sac)";
/** Quand : fin de MARMOTTE_VOYAGE_TURN_IN. */
export const HINT_QUEST_VOYAGE_REWARD = "Récompense : 10 XP !";
/** Quand : fin de PHOTO_MEMORY (la photo vient d'être regardée). */
export const HINT_ASK_MARMOTTE = "Va demander à la Grosse Marmotte si elle sait où ils sont !";
/** Quand : fin de MARMOTTE_WHEREABOUTS (la Normandie est débloquée). */
export const HINT_NORMANDIE_UNLOCKED = "Nouvelle destination : Normandie ! (voir la carte du monde)";
