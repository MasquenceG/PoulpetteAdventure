/**
 * TEXTES — EST DE LA MOSELLE FRONTALIÈRE (la dernière carte) : extérieur,
 * maison de ChatChoux et Choupisson (salon, jardin, couloir, chambres, bureau,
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
 * (« ChatChoux : … », « Poulpette : … »).
 *
 * Rangement : noms -> pensées de Poulpette (voitures) -> scène finale et
 * personnages -> écran « Fin » -> bandeaux d'indice.
 */

import type { MoselleCarId } from "../world/Moselle";

// ###########################################################################
// NOMS DES LIEUX ET DES PERSONNAGES
// ###########################################################################

/** Nom de la carte extérieure, affiché à la première arrivée. */
export const MAP_NAME_MOSELLE = "Est de la Moselle frontalière";
/** Noms des pièces de la maison, affichés à la première arrivée dans chaque pièce. */
export const MAP_NAME_SALON_MOSELLE = "Grand salon";
export const MAP_NAME_JARDIN_MOSELLE = "Jardin";
export const MAP_NAME_COULOIR_MOSELLE = "Couloir de l'étage";
export const MAP_NAME_CHAMBRE_COUPLE = "Chambre de ChatChoux et Choupisson";
export const MAP_NAME_CHAMBRE_POULPETTE = "Chambre de Poulpette";
export const MAP_NAME_DEUXIEME_CHAMBRE = "Deuxième chambre";
export const MAP_NAME_BUREAU_MOSELLE = "Bureau";
export const MAP_NAME_SALLE_DE_BAIN = "Salle de bain";

/** Étiquette de la maison sur la carte extérieure. */
export const BUILDING_NAME_MAISON_MOSELLE = "Maison de ChatChoux et Choupisson";
/** Étiquettes des voitures sur la carte extérieure. */
export const CAR_NAME_CAPTUR = "Renault Captur";
export const CAR_NAME_P208 = "Peugeot 208";

/** Noms des PNJ (aussi le titre de leur boîte de dialogue). Bébé-Poulpette et Petit-Choupisson : voir soller.ts et luxembourg.ts. */
export const NAME_CHATCHOUX = "ChatChoux";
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
      "Le Captur gris : un coffre immense, des sièges moelleux. La voiture des grands déménagements.",
      "Poulpette y a voyagé sur une pile de cartons, ventouses collées au pare-brise.",
      "Choupisson y a oublié sa veste, évidemment. Le siège arrière en parle encore."
    ],
    repeat: ["Poulpette tapote la portière. Pour une fois, c'est elle qui est arrivée la première."]
  },
  p208: {
    title: "La Peugeot 208",
    first: [
      "Petite, vive, anthracite : la Peugeot 208 adore les virages. Poulpette, beaucoup moins.",
      "Sur la route des vacances, radio à fond : tout le monde chantait faux, même la pieuvre.",
      "Un soir de pluie, tout le monde est rentré trempé en riant. Le siège avant sèche encore."
    ],
    repeat: ["Poulpette fredonne le refrain du voyage. La 208 se tait, mais ses phares ont l'air de sourire."]
  }
};

// ###########################################################################
// PERSONNAGES (dialogues des PNJ, dans l'ordre de l'histoire)
// ###########################################################################

// === ChatChoux et Choupisson (salon) : la scène finale ===

/** Titre de la boîte de dialogue de la scène du salon et de ses répliques de boucle. */
export const MOSELLE_TITRE_SCENE = "ChatChoux et Choupisson";
/** Quand : tap sur ChatChoux ou Choupisson (avant la fin). Trois échanges courts qui s'enchaînent, puis l'écran « Fin ». */
export const MOSELLE_SCENE: ReadonlyArray<string[]> = [
  // échange 1 (retrouvailles)
  [
    "ChatChoux : Poulpette ?! C'est bien toi ?",
    "Choupisson : Ma petite pieuvre ! Tu nous as retrouvés !",
    "Poulpette : Je vous ai cherchés partout ! Même à Majorque !",
    "ChatChoux : Quel voyage ! Viens, assieds-toi avec nous."
  ],
  // échange 2 (aventures de jeunesse)
  [
    "ChatChoux : On a fini nos études en Normandie, tu sais.",
    "Choupisson : Puis un stage au Luxembourg. Un tout petit pays !",
    "ChatChoux : Et moi, un stage en Allemagne, avec plein de robots.",
    "Choupisson : Audun, bof. Mais Majorque, quel soleil !",
    "ChatChoux : Quelle belle jeunesse, tous ces voyages !"
  ],
  // échange 3 (le foyer), puis fondu vers l'écran « Fin »
  [
    "Choupisson : Maintenant, on est rentrés. Enfin chez nous.",
    "ChatChoux : Une maison, un jardin, un pommier, un trampoline !",
    "Choupisson : Et une chambre aux couleurs de la mer, pour toi !",
    "Poulpette : Je suis tellement contente de vous voir !",
    "ChatChoux : Nous aussi. On est enfin heureux, ici."
  ]
];
/** Quand : tap sur ChatChoux ou Choupisson une fois la fin vue (réplique de boucle). */
export const MOSELLE_BOUCLE_COUPLE = [
  "ChatChoux : Reste autant que tu veux, petite pieuvre.",
  "Choupisson : On est bien, ici. Pas besoin de partir !"
];

// === Bébé-Poulpette (chambre de ChatChoux et Choupisson ; facultatif) ===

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
  "Ça alors ! Poulpette ! Cette fois, je finis ma phrase !",
  "À Belval, je voulais dire : ils sont partis à Audun !",
  "Mais tu les as trouvés quand même. Bravo !",
  "Moi, j'ai une chambre ici. Je ne bouge plus. Enfin... presque."
];
/** Quand : conversation une fois la fin vue (réplique de boucle). */
export const MOSELLE_PETIT_BOUCLE = ["Ça alors ! Toujours là, Poulpette ? Moi aussi !"];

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
export const MOSELLE_ARRIVEE_INDICE = "Direction : la maison de ChatChoux et Choupisson, à l'est !";
