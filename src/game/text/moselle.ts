/**
 * TEXTES — EST DE LA MOSELLE FRONTALIÈRE (la dernière carte) : extérieur,
 * maison de chatChoux et Choupisson (salon, jardin, couloir, chambres, bureau,
 * salle de bain), voitures et fin du jeu
 *
 * Quête « Cap sur la Moselle » : l'arrivée, les voitures tapables, la scène
 * finale du salon (trois échanges qui s'enchaînent), puis l'écran « Fin ».
 * Bébé-Poulpette et Petit-Choupisson sont facultatifs ; après la fin, chaque
 * personnage a une réplique de boucle.
 *
 * Dialogues FINAUX de GAME_DESIGN.md section 6 (validés par l'utilisateur),
 * sauf l'indice d'arrivée, provisoire. Chaque réplique de la scène est copiée
 * telle quelle de GAME_DESIGN.md (le test smoke_moselle.mjs le vérifie) : si
 * tu changes un texte ici, change-le aussi dans GAME_DESIGN.md.
 *
 * RÈGLES (voir LISEZ-MOI.md) : une réplique = une chaîne, au plus 120
 * caractères ; apostrophes typographiques et guillemets « » à conserver ;
 * ne jamais toucher aux noms des constantes (en MAJUSCULES). Dans la scène du
 * salon, le nom de celui qui parle est écrit au début de la réplique
 * (« chatChoux : … », « Poulpette : … »).
 *
 * Rangement : noms -> pensées de Poulpette (voitures) -> scène finale et
 * personnages -> écran « Fin » -> bandeaux d'indice.
 */

import type { MoselleCarId } from "../world/Moselle";
import type { MaisonObjetId } from "../world/MaisonObjets";

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte extérieure, affiché à la première arrivée. */
export const MAP_NAME_MOSELLE = "Est de la Moselle frontalière";
/** Noms des pièces de la maison, affichés à la première arrivée dans chaque pièce. */
export const MAP_NAME_SALON_MOSELLE = "Grand salon";
export const MAP_NAME_JARDIN_MOSELLE = "Jardin";
export const MAP_NAME_COULOIR_MOSELLE = "Couloir de l'étage";
export const MAP_NAME_CHAMBRE_COUPLE = "Chambre de chatChoux et Choupisson";
export const MAP_NAME_CHAMBRE_POULPETTE = "Chambre de Poulpette";
export const MAP_NAME_DEUXIEME_CHAMBRE = "Deuxième chambre";
export const MAP_NAME_BUREAU_MOSELLE = "Bureau";
export const MAP_NAME_SALLE_DE_BAIN = "Salle de bain";

/** Étiquette de la maison sur la carte extérieure. */
export const BUILDING_NAME_MAISON_MOSELLE = "Maison de chatChoux et Choupisson";
/** Étiquettes des voitures sur la carte extérieure. */
export const CAR_NAME_CAPTUR = "Renault Captur";
export const CAR_NAME_P208 = "Peugeot 208";

/** Noms des PNJ (aussi le titre de leur boîte de dialogue). Bébé-Poulpette et Petit-Choupisson : voir soller.ts et luxembourg.ts. */
export const NAME_CHATCHOUX = "chatChoux";
export const NAME_CHOUPISSON = "Choupisson";

// ###########################################################################
// PENSÉES DE POULPETTE (narration : personne ne lui répond)
// ###########################################################################

// === Les voitures devant la maison (ambiance, aucune quête ni objet) ===
// Premier tap : texte complet (`first`) ; retap dans la même partie : variante courte (`repeat`).

/** Quand : tap sur la Renault Captur grise ou sur la Peugeot 208 anthracite, Poulpette à moins d'une tuile. */
export const MOSELLE_CAR_TEXT: Record<MoselleCarId, { title: string; first: string[]; repeat: string[] }> = {
  captur: {
    title: "Le Renault Captur",
    first: [
      "Le Captu !",
      "Poulpette y a voyagé plein de fois, elle a même conduit des fois."
    ],
    repeat: ["Poulpette tapote la portière. Pour une fois, c'est elle qui est arrivée la première."]
  },
  p208: {
    title: "La Peugeot 208",
    first: [
      "La 208, Choupisson adore prendre les virages avec. Poulpette, beaucoup moins.",
      "Sur la route des vacances, Deezer à fond : Choupisson chantait faux. chatChoux aussi en fait."
    ],
    repeat: ["Poulpette fredonne le refrain du voyage. La 208 se tait, mais ses phares ont l'air de sourire."]
  }
};

// === Les objets légendaires installés dans la maison ===
// Chaque objet du Sac se pose sur son emplacement (silhouette noire + « ? »)
// avec un fondu au noir. Une fois posé, un tap = une courte réplique.
// TODO(narrative) : toutes ces répliques sont provisoires.

/** Quand : tap sur une silhouette alors que l'objet n'est pas dans le Sac (bandeau, aucun blocage). */
export const MAISON_OBJET_MANQUANT = "Il manque quelque chose, ici…";
/** Quand : juste après le fondu qui installe un objet (bandeau). */
export const MAISON_OBJET_POSE = "Voilà, ça a trouvé sa place !";
/** Quand : tap sur un objet déjà posé (la boîte de dialogue porte le nom de l'objet). */
export const MAISON_OBJET_REPLIQUES: Record<MaisonObjetId, string[]> = {
  dst_math: ["Le DST de math, encadré comme un diplôme. Poulpette n'ose pas regarder la note 🤭."],
  terrine: ["La terrine de Yoann, bien au frais."],
  paella_poulet: ["La paëlla fume encore. Poulpette a bien fait de s'enfuir avec !"],
  veste_choupisson: ["La veste de Choupisson, enfin à son crochet. Elle ne traînera plus dans la voiture."],
  pc_minecraft: ["Le PC ronronne, Minecraft ouvert. Un monde à moitié bâti attend sagement."],
  plant_tomate_cerise: ["Le plant de tomate cerise a trouvé sa terre. Bientôt, des tomates pour tout le monde !"]
};

// ###########################################################################
// PERSONNAGES (dialogues des PNJ, dans l'ordre de l'histoire)
// ###########################################################################

// === chatChoux et Choupisson (salon) : la scène finale ===

/** Titre de la boîte de dialogue de la scène du salon et de ses répliques de boucle. */
export const MOSELLE_TITRE_SCENE = "chatChoux et Choupisson";
/** Quand : tap sur chatChoux ou Choupisson (avant la fin). Trois échanges courts qui s'enchaînent, puis l'écran « Fin ». */
export const MOSELLE_SCENE: ReadonlyArray<string[]> = [
  // échange 1 (retrouvailles)
  [
    "Choupisson : Poulpette ?!",
    "chatChoux : Ma petite pieuvre ! Tu nous as retrouvés !",
    "Poulpette : Je vous ai cherchés partout ! De la Normandie jusqu'à Majorque !",
    "chatChoux : Quel voyage ! Viens, assieds-toi avec nous."
  ],
  // échange 2 (Poulpette raconte son aventure)
  [
    "Poulpette : Grosse Marmotte m'a dit que vous étiez en Normandie.",
    "Poulpette : Alors j'ai pris le bateau, mais vous n'y étiez pas. J'ai revu votre pote Geoffrey.",
    "Poulpette : Il m'a dit que Choupisson était parti au Luxembourg. C'est bien comme petite ville.",
    "Poulpette : Ton appartement était vraiment nul, t'as oublié ta veste d'ailleurs...",
    "Poulpette : Ensuite, je suis allée à DLR, mais vous n'y étiez pas non plus. Trop nul, ton appartement, chatChoux !",
    "Poulpette : Mais le pire c'était Audun !! Il y avait des droguées partout.",
    "Poulpette : J'ai suivi votre piste jusqu'à Majorque, quelle belle ville que Port de Sóller ! J'ai failli rester.",
    "Poulpette : J'ai rencontré Bébé-Poulpette, elle m'a dit que vous étiez en Moselle. On est rentrées toutes les deux !",
    "Poulpette : Et maintenant je suis là, avec vous !"
  ],
  // échange 3 (le foyer), puis fondu vers l'écran « Fin »
  [
    "Choupisson : Tu as fait tout ça pour nous retrouver !",
    "chatChoux : Tu as toujours été très courageuse.",
    "Choupisson : On a enfin notre chez nous.",
    "chatChoux : Une maison, un jardin, un pommier, un trampoline !",
    "Choupisson : Et une chambre aux couleurs de la mer, pour toi !",
    "chatChoux : On peut enfin être heureux, ici. Et débuter notre vie de famille.",
    "Poulpette : Je suis tellement contente de vous voir !",
    "chatChoux : Nous aussi Poulpette. Bienvenue à la maison !"
  ]
];
/** Quand : tap sur chatChoux ou Choupisson une fois la fin vue (réplique de boucle). */
export const MOSELLE_BOUCLE_COUPLE = [
  "chatChoux : Reste autant que tu veux.",
  "Choupisson : On est bien, ici. Pas besoin de partir !"
];

// === Bébé-Poulpette (chambre de chatChoux et Choupisson ; facultatif) ===

/** Quand : conversation avant la fin. */
export const MOSELLE_BEBE_LINES = [
  "Bloup ! Regarde, il y a des photos partout !",
  "Ils sont si contents que tu sois là, grande sœur.",
  "J'espère que tu vas rester longtemps. Bloup !"
];
/** Quand : conversation une fois la fin vue (réplique de boucle). */
export const MOSELLE_BEBE_BOUCLE = ["Bloup ! Reste encore un peu, grande sœur."];

// === Petit-Choupisson (deuxième chambre ; facultatif) ===

/** Quand : conversation avant la fin. Il finit enfin sa phrase de Belval. */
export const MOSELLE_PETIT_LINES = [
  "Poulpette ! Cette fois, je finis ma phrase !",
  "À Belval, je voulais dire : ils sont partis en Moselle !",
  "Mais tu les as trouvés quand même. Bravo !",
  "Moi, j'ai une chambre ici. Je ne bouge plus."
];
/** Quand : conversation une fois la fin vue (réplique de boucle). */
export const MOSELLE_PETIT_BOUCLE = ["Toujours là, Poulpette ? Moi aussi !"];

// ###########################################################################
// ÉCRAN DE FIN
// ###########################################################################

/** Le mot qui apparaît au centre de l'écran noir, à la fin du jeu. */
export const FIN_WORD = "Fin";
/** Rappel qui clignote sous le mot, une fois le tap accepté (3 secondes après le début de l'écran). */
export const FIN_TAP_HINT = "toucher pour fermer";

// ###########################################################################
// BANDEAUX D'INDICE
// ###########################################################################

/**
 * Quand : juste après le fondu qui amène Poulpette de la chambre 44 à la Moselle.
 * TODO(narrative) : indice d'arrivée provisoire, la doc n'écrit aucun texte pour l'arrivée.
 */
export const MOSELLE_ARRIVEE_INDICE = "Enfin ! Je les ai trouvés !";
