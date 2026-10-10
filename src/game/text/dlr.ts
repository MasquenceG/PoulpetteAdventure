/**
 * TEXTES — DLR (ALLEMAGNE) : extérieur, Laboratoire mécatronique, AirBnb
 * humide et décors tapables
 *
 * Quête « Cap sur DLR » : l'arrivée en bus, Christof (qui demande de chatouiller
 * les Kehrbots et les Chariots fous), les objets du labo, la clé sur la table de
 * pique-nique, l'AirBnb humide et le PC de chatChoux, puis le bus vers Audun-le-Tiche.
 *
 * TODO(narrative) : l'utilisateur n'a écrit AUCUN dialogue pour DLR (retirés du
 * brouillon). Toutes les répliques de ce fichier sont des textes minimaux
 * FONCTIONNELS, à réécrire par le narrative-designer. Christof parle anglais :
 * le jeu reste en français, ses répliques portent le marqueur discret
 * « (en anglais) ». Le « Dou you no ife chatChoux ize ici ? » de Poulpette est
 * un gag voulu par l'utilisateur : à garder tel quel.
 *
 * RÈGLES (voir LISEZ-MOI.md) : une réplique = une chaîne, au plus 120
 * caractères ; apostrophes typographiques et guillemets « » à conserver ;
 * ne jamais toucher aux noms des constantes (en MAJUSCULES).
 *
 * Rangement : noms -> pensées de Poulpette (dans l'ordre de l'histoire) ->
 * Christof -> bandeaux d'indice.
 */

import type { DlrDecorId } from "../world/Dlr";
import type { LaboPropId } from "../world/LaboMecatroniqueInterior";

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte (aussi le titre de la boîte d'arrivée), affiché à la première arrivée. */
export const MAP_NAME_DLR = "DLR (Allemagne)";
/** Nom de la carte intérieure. */
export const MAP_NAME_LABO = "Laboratoire mécatronique";
/** Nom de la carte intérieure. */
export const MAP_NAME_AIRBNB = "AirBnb humide";

/** Étiquette du bâtiment sur la carte extérieure (aussi l'enseigne dessinée sur sa façade). */
export const BUILDING_NAME_LABO = "Laboratoire mécatronique";
/** Étiquette du bâtiment sur la carte extérieure. */
export const BUILDING_NAME_AIRBNB = "AirBnb humide";

/** Nom du PNJ (aussi le titre de sa boîte de dialogue). */
export const NAME_CHRISTOF = "Christof";

// ###########################################################################
// PENSÉES DE POULPETTE (narration : personne ne lui répond)
// ###########################################################################

// === L'arrivée en bus ===

/** Quand : toute première arrivée à DLR (le titre de la boîte est MAP_NAME_DLR). Lance « Cap sur DLR ». */
export const DLR_ARRIVAL = [
  "Le bus s'arrête. DLR, Allemagne : du béton, des pelouses bien tondues et une grande route à l'ouest.",
  "Poulpette s'empresse d'explorer ce site de recherche. chatChoux doit bien être quelque part par ici !"
];

// === Laboratoire mécatronique : les objets du labo (pur décor) ===

/** Quand : tap sur un objet du labo. `title` = titre de la boîte, `lines` = ce que pense Poulpette. */
export const LABO_PROP_TEXT: Record<LaboPropId, { title: string; lines: string[] }> = {
  vitrine: {
    title: "La vitrine",
    lines: ["Dans la vitrine, un Kehrbot démonté. Ses petites pièces sont bien rangées : il a l'air moins méchant comme ça."]
  },
  cafetiere: {
    title: "La cafetière",
    lines: ["Une énorme cafetière allemande, encore tiède. Poulpette préfère le sucre des beignets."]
  },
  tableau: {
    title: "Le tableau blanc",
    lines: ["Un tableau blanc plein de formules et de petits dessins de robots. Poulpette n'y comprend rien, mais les robots sont mignons."]
  },
  imprimante: {
    title: "L'imprimante 3D",
    lines: ["Une imprimante 3D fabrique tranquillement un petit robot, couche après couche."]
  }
};

// === La table de pique-nique : la clé de l'AirBnb ===

/** Titre de la boîte de dialogue de la table de pique-nique. */
export const TITLE_TABLE_PIQUE_NIQUE = "Table de pique-nique";
/** Quand : première fois que Poulpette tape la table. Elle prend la clé de l'AirBnb humide. */
export const PICNIC_FOUND = [
  "Sur la table de pique-nique, à côté du labo, une clé traîne, avec une étiquette : « AirBnb ».",
  "Poulpette la glisse dans son sac. Elle doit ouvrir une porte, quelque part sur le site."
];
/** Quand : la clé est déjà dans le sac. */
export const PICNIC_REPEAT = ["La table de pique-nique est vide : Poulpette a déjà pris la clé de l'AirBnb."];

// === L'AirBnb humide : la porte fermée, le bureau et le PC ===

/** Quand : Poulpette s'approche de la porte de l'AirBnb sans la clé (titre : TITLE_DOOR_LOCKED, interface.ts). */
export const AIRBNB_LOCKED = [
  "La porte est fermée à clé. Poulpette a beau tirer, pousser, tourner la poignée…",
  "Une clé traîne peut-être du côté du labo, sur la table de pique-nique."
];
/** Quand : tap sur la porte de l'AirBnb sans la clé. Bandeau. */
export const AIRBNB_DOOR_HINT = "La porte est fermée à clé.";
/** Titre de la boîte de dialogue du bureau de l'AirBnb. */
export const TITLE_BUREAU_AIRBNB = "Le bureau";
/** Quand : première fois que Poulpette tape le bureau. Elle récupère le PC de chatChoux. */
export const PC_FOUND = [
  "Sur le bureau humide, un vieux PC. À l'écran, un monde de cubes en pause : Minecraft !",
  "C'est l'ordinateur de chatChoux pendant son stage. Poulpette l'emporte précieusement dans son sac."
];
/** Quand : le PC est déjà dans le sac. */
export const PC_REPEAT = ["Le bureau est vide : Poulpette a déjà pris le PC de chatChoux."];

// === Décors tapables « pour l'immersion » (aucune quête, aucun objet) ===
// Premier tap : texte complet (`first`) ; taps suivants dans la même partie : variante courte (`repeat`).

/** Quand : tap sur la soufflerie, l'antenne-relais, l'abri à vélos ou la borne de recharge. */
export const DLR_DECOR_TEXT: Record<DlrDecorId, { title: string; first: string[]; repeat: string[] }> = {
  soufflerie: {
    title: "La soufflerie",
    first: [
      "Un énorme tube de béton, sans une seule fenêtre.",
      "Ça souffle là-dedans, paraît-il. Mais pas assez pour décoiffer une pieuvre."
    ],
    repeat: ["Poulpette colle l'oreille au béton : ça ronronne. Comme un gros chat de pierre."]
  },
  antenne: {
    title: "L'antenne-relais",
    first: [
      "Une grande parabole grise, tournée vers le ciel.",
      "Elle écoute l'espace. Poulpette lui dit bonjour.",
      "Pas de réponse. Elle est sûrement très concentrée."
    ],
    repeat: ["Poulpette chuchote « coucou » encore une fois. L'espace ne dit toujours rien."]
  },
  velos: {
    title: "L'abri à vélos",
    first: [
      "Des vélos tous identiques, rangés au millimètre.",
      "Un petit lecteur clignote : il attend un badge.",
      "Poulpette n'a pas de badge. Pas même une poche pour le ranger."
    ],
    repeat: ["Le lecteur clignote toujours. Poulpette lui fait un petit salut poli."]
  },
  borne: {
    title: "La borne de recharge",
    first: [
      "Une borne pour chariots autonomes. Un gros câble pend au bout.",
      "Il est tout seul. Le dernier chariot a dû filer sans le débrancher."
    ],
    repeat: ["Le câble attend toujours son chariot. Il va falloir être patient."]
  }
};

// === Le bus vers Audun-le-Tiche ===

/** Quand : Poulpette monte dans le bus de DLR après avoir vu Christof (étape 4). Titre : TITLE_BUS (interface.ts). */
export const AUDUN_DEPART = ["Poulpette remonte dans le bus, direction Audun-le-Tiche."];

// ###########################################################################
// CHRISTOF (laboratoire mécatronique ; parle anglais, dans l'ordre de l'histoire)
// ###########################################################################

/** Quand : première conversation (étape 1). Il demande de chatouiller 4 Kehrbots et 2 Chariots fous. */
export const CHRISTOF_INTRO = [
  "Un homme en blouse blanche lève le nez d'un grand bras robotique. Il a l'air de bonne humeur.",
  "Poulpette se lance, dans son anglais à elle : « Dou you no ife chatChoux ize ici ? »",
  "Christof éclate de rire. « (en anglais) Ha ha ! Votre anglais est très créatif. Je veux bien vous aider, petite pieuvre. »",
  "« (en anglais) Mais d'abord, un service : les Kehrbots et les Chariots fous sont partout sur le site. Réglez-moi ça ! »",
  "Il faut chatouiller 4 Kehrbots et 2 Chariots fous. Ensuite, retour auprès de Christof."
];
/**
 * Quand : tant que la carte n'est pas nettoyée (étape 2), avec les compteurs de la quête.
 * `kehrbots` / `chariots` = déjà chatouillés ; `kehrbotsTarget` / `chariotsTarget` = à chatouiller.
 */
export function christofReminder(
  kehrbots: number,
  chariots: number,
  kehrbotsTarget: number,
  chariotsTarget: number
): string[] {
  return [
    `« (en anglais) Pas encore terminé ! Kehrbots : ${kehrbots}/${kehrbotsTarget}. Chariots fous : ${chariots}/${chariotsTarget}. »`
  ];
}
/** Quand : la carte est nettoyée (étape 3). Il révèle qu'Anaelle (chatChoux) est partie à Audun-le-Tiche. */
export const CHRISTOF_TURN_IN = [
  "Christof regarde par la baie vitrée : plus un Kehrbot, plus un Chariot fou. Le site est enfin calme.",
  "« (en anglais) Parfait, petite pieuvre ! Un marché est un marché. Vous cherchez Anaelle, n'est-ce pas ? »",
  "« (en anglais) C'était ma stagiaire. Super compétente, et elle aimait bien travailler ici. »",
  "« (en anglais) Son stage est fini. Elle est partie avec Choupisson... à Audun-le-Tiche. »",
  "Anaelle, c'est chatChoux ! Poulpette se dit que c'est sans doute ce que Petit-Choupisson voulait lui dire. Encore raté de peu !"
];
/** Quand : conversations suivantes (étape 4 et plus). */
export const CHRISTOF_REPEAT = ["« (en anglais) Bonne route vers Audun-le-Tiche, petite pieuvre ! »"];

// ###########################################################################
// BANDEAUX D'INDICE
// ###########################################################################

/** Quand : fin de DLR_ARRIVAL. */
export const HINT_DLR_GO_LABO = "Direction : le Laboratoire mécatronique, au centre-nord !";
/** Quand : fin de PICNIC_FOUND (la clé est dans le sac). */
export const HINT_AIRBNB_KEY_IN_BAG = "La clé de l'AirBnb humide est dans le sac !";
/** Quand : fin de CHRISTOF_INTRO, la carte n'est pas encore nettoyée. */
export const HINT_DLR_CLEAN_UP = "Chatouille les Kehrbots et les Chariots fous (voir le Sac)";
/** Quand : fin de CHRISTOF_INTRO, la carte était déjà nettoyée avant de le rencontrer. */
export const HINT_DLR_ALREADY_CLEAN = "DLR est déjà nettoyée : reparle à Christof !";
/** Quand : chaque Kehrbot chatouillé. `count` = déjà chatouillés, `target` = à chatouiller. */
export function hintKehrbots(count: number, target: number): string {
  return `Kehrbots ${count}/${target}`;
}
/** Quand : chaque Chariot fou chatouillé. `count` = déjà chatouillés, `target` = à chatouiller. */
export function hintChariots(count: number, target: number): string {
  return `Chariots fous ${count}/${target}`;
}
/** Quand : le dernier Kehrbot ou Chariot fou est chatouillé. */
export const HINT_DLR_CLEANED = "DLR est nettoyée : retourne voir Christof !";
/** Quand : fin de CHRISTOF_TURN_IN. */
export const HINT_DLR_GO_TO_BUS = "Retourne au bus, direction Audun-le-Tiche !";
