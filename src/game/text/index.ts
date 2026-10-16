/**
 * TEXTES DU JEU — point d'entrée unique.
 *
 * Tous les textes affichés par le jeu vivent dans ce dossier, un fichier par
 * carte (ou par sujet). Le code du jeu importe depuis ici et ne contient plus
 * aucune phrase. Pour réécrire un texte, lire LISEZ-MOI.md.
 *
 * Ordre = ordre de l'histoire : Guilis -> Dodo -> Normandie -> Luxembourg ->
 * DLR -> Audun-le-Tiche -> Port de Sóller -> Moselle, puis les textes
 * communs (interface, monstres, objets, quêtes, carte du monde).
 */

export * from "./guilis";
export * from "./dodo";
export * from "./normandie";
export * from "./luxembourg";
export * from "./dlr";
export * from "./audun";
export * from "./soller";
export * from "./moselle";
export * from "./ambiance";
export * from "./monstres";
export * from "./objets";
export * from "./quetes";
export * from "./carteMonde";
export * from "./interface";
