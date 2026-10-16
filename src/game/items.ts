/** Objets de l'Alpha 1 (spec game-master). Piles max 99. Les noms affichés sont dans `text/objets.ts`. */

import { ITEM_NAMES } from "./text/objets";

export type ItemId =
  | "beignet"
  | "cassonade"
  | "dst_math"
  | "terrine"
  | "veste_choupisson"
  | "cle_appartement"
  | "cle_airbnb"
  | "pc_minecraft"
  | "cle_boite_aux_lettres"
  | "lettre_hotel_soller"
  | "plant_tomate_cerise"
  | "paella_poulet"
  | "mirabelle"
  | "tarte_mirabelle"
  | "glace_orange";

export interface ItemDef {
  id: ItemId;
  name: string;
  color: string; // placeholder : pastille colorée
  /** Soin au tap dans le Sac : 0 = non consommable, -1 = PV restaurés à fond. */
  heal: number;
  /**
   * Objet unique légendaire (un des 3 prévus pour la première amélioration
   * de la maison, voir GAME_DESIGN.md section 3) : affiché dans sa propre
   * section du Sac, jamais consommable.
   */
  legendary?: boolean;
  /**
   * Objet de quête unique (un seul exemplaire possible, `addItem` le
   * plafonne à 1 plutôt qu'à `STACK_MAX`). Distinct de `legendary` : la clé
   * de l'appartement miteux n'a pas sa place dans la section « Objets
   * légendaires » du Sac (voir GAME_DESIGN.md section 3).
   */
  unique?: boolean;
}

export const STACK_MAX = 99;

export const ITEMS: Record<ItemId, ItemDef> = {
  beignet: { id: "beignet", name: ITEM_NAMES.beignet, color: "#e8b04a", heal: -1 },
  cassonade: { id: "cassonade", name: ITEM_NAMES.cassonade, color: "#f2a3c7", heal: 0 },
  dst_math: {
    id: "dst_math",
    name: ITEM_NAMES.dst_math,
    color: "#f2d675",
    heal: 0,
    legendary: true
  },
  terrine: {
    id: "terrine",
    name: ITEM_NAMES.terrine,
    color: "#a85a3a",
    heal: 0,
    legendary: true
  },
  veste_choupisson: {
    id: "veste_choupisson",
    name: ITEM_NAMES.veste_choupisson,
    color: "#6b7d8f",
    heal: 0,
    legendary: true,
    unique: true // un seul exemplaire : plafonné à 1 par addItem et à la lecture de la sauvegarde
  },
  cle_appartement: {
    id: "cle_appartement",
    name: ITEM_NAMES.cle_appartement,
    color: "#c9c04a",
    heal: 0,
    unique: true
  },
  // DLR (voir GAME_DESIGN.md section 3)
  cle_airbnb: {
    id: "cle_airbnb",
    name: ITEM_NAMES.cle_airbnb,
    color: "#7fb3a4",
    heal: 0,
    unique: true
  },
  pc_minecraft: {
    id: "pc_minecraft",
    name: ITEM_NAMES.pc_minecraft,
    color: "#5aa84e",
    heal: 0,
    legendary: true,
    unique: true
  },
  // Audun-le-Tiche et Port de Sóller (voir GAME_DESIGN.md section 3)
  cle_boite_aux_lettres: {
    id: "cle_boite_aux_lettres",
    name: ITEM_NAMES.cle_boite_aux_lettres,
    color: "#b9b2a0",
    heal: 0,
    unique: true
  },
  lettre_hotel_soller: {
    id: "lettre_hotel_soller",
    name: ITEM_NAMES.lettre_hotel_soller,
    color: "#f2ead2",
    heal: 0,
    unique: true // relisible depuis le Sac (tap) : rejoue les répliques de la lettre
  },
  plant_tomate_cerise: {
    id: "plant_tomate_cerise",
    name: ITEM_NAMES.plant_tomate_cerise,
    color: "#d94a3a",
    heal: 0,
    legendary: true,
    unique: true
  },
  paella_poulet: {
    id: "paella_poulet",
    name: ITEM_NAMES.paella_poulet,
    color: "#e8b830",
    heal: 0,
    legendary: true,
    unique: true
  },
  // Commerces facultatifs : boulangerie d'Audun-le-Tiche et stand de glace de Port de Sóller
  mirabelle: {
    id: "mirabelle",
    name: ITEM_NAMES.mirabelle,
    color: "#e8b92b", // lâchée par les Guêpes de mirabelle, rendue à la Boulangère (empilable, 99 max)
    heal: 0
  },
  tarte_mirabelle: {
    id: "tarte_mirabelle",
    name: ITEM_NAMES.tarte_mirabelle,
    color: "#d9a441",
    heal: 3 // récompense de la Boulangère : soin au tap dans le Sac
  },
  glace_orange: {
    id: "glace_orange",
    name: ITEM_NAMES.glace_orange,
    color: "#f2a23a",
    heal: 2 // récompense du Glacier : soin au tap dans le Sac
  }
};

export type Inventory = Partial<Record<ItemId, number>>;

export function addItem(inv: Inventory, id: ItemId, n = 1): void {
  const cap = ITEMS[id].unique ? 1 : STACK_MAX;
  inv[id] = Math.min((inv[id] ?? 0) + n, cap);
}

export function removeItem(inv: Inventory, id: ItemId, n = 1): boolean {
  const count = inv[id] ?? 0;
  if (count < n) return false;
  inv[id] = count - n;
  return true;
}
