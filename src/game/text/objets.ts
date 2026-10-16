/**
 * TEXTES — OBJETS DU SAC (noms)
 *
 * Le nom de chaque objet, tel qu'il apparaît dans le Sac, dans les bandeaux
 * « Machin +1 » et dans le panneau d'amélioration de la maison. Les clés
 * (`beignet`, `cle_airbnb`…) sont des identifiants : ne jamais les modifier.
 *
 * Rangement : objets des Guilis -> Normandie -> Luxembourg -> DLR ->
 * Audun-le-Tiche -> Port de Sóller (dans l'ordre de l'histoire).
 *
 * Les descriptions des objets sont écrites dans les dialogues de leur carte
 * (par exemple DST_MATH_FOUND dans normandie.ts) ; il n'y a pas de fiche d'objet.
 */

import type { ItemId } from "../items";

/** Nom affiché de chaque objet. */
export const ITEM_NAMES: Record<ItemId, string> = {
  // Île des Guilis et île du Dodo
  beignet: "Beignet de Guili",
  cassonade: "Cassonade",
  // Normandie
  dst_math: "DST de math de chatChoux",
  terrine: "Terrine de Yoann",
  // Luxembourg-Ville
  veste_choupisson: "Veste de Choupisson",
  cle_appartement: "Clé de l'appartement miteux",
  // DLR
  cle_airbnb: "Clé de l'AirBnb humide",
  pc_minecraft: "PC avec Minecraft",
  // Audun-le-Tiche
  cle_boite_aux_lettres: "Clé de la boîte aux lettres",
  lettre_hotel_soller: "Lettre de l'hôtel de Port de Sóller",
  plant_tomate_cerise: "Plant de tomate cerise",
  // Port de Sóller
  paella_poulet: "Paëlla de poulet",
  // Commerces facultatifs (Audun-le-Tiche : boulangerie ; Port de Sóller : stand de glace)
  mirabelle: "Mirabelle",
  tarte_mirabelle: "Tarte aux mirabelles",
  glace_orange: "Glace à l'orange"
};
