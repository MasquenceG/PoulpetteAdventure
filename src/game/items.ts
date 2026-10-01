/** Objets de l'Alpha 1 (spec game-master). Piles max 99. */

export type ItemId =
  | "coquillage"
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
  | "paella_poulet";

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
  coquillage: { id: "coquillage", name: "Coquillage", color: "#e8d0a8", heal: 0 },
  beignet: { id: "beignet", name: "Beignet de Guili", color: "#e8b04a", heal: -1 },
  cassonade: { id: "cassonade", name: "Cassonade", color: "#f2a3c7", heal: 0 },
  dst_math: {
    id: "dst_math",
    name: "DST de math de ChatChoux",
    color: "#f2d675",
    heal: 0,
    legendary: true
  },
  terrine: {
    id: "terrine",
    name: "Terrine de Yoann",
    color: "#a85a3a",
    heal: 0,
    legendary: true
  },
  veste_choupisson: {
    id: "veste_choupisson",
    name: "Veste de Choupisson",
    color: "#6b7d8f",
    heal: 0,
    legendary: true,
    unique: true // un seul exemplaire : plafonné à 1 par addItem et à la lecture de la sauvegarde
  },
  cle_appartement: {
    id: "cle_appartement",
    name: "Clé de l'appartement miteux",
    color: "#c9c04a",
    heal: 0,
    unique: true
  },
  // DLR (voir GAME_DESIGN.md section 3)
  cle_airbnb: {
    id: "cle_airbnb",
    name: "Clé de l'AirBnb humide",
    color: "#7fb3a4",
    heal: 0,
    unique: true
  },
  pc_minecraft: {
    id: "pc_minecraft",
    name: "PC avec Minecraft",
    color: "#5aa84e",
    heal: 0,
    legendary: true,
    unique: true
  },
  // Audun-le-Tiche et Port de Sóller (voir GAME_DESIGN.md section 3)
  cle_boite_aux_lettres: {
    id: "cle_boite_aux_lettres",
    name: "Clé de la boîte aux lettres",
    color: "#b9b2a0",
    heal: 0,
    unique: true
  },
  lettre_hotel_soller: {
    id: "lettre_hotel_soller",
    name: "Lettre de l'hôtel de Port de Sóller",
    color: "#f2ead2",
    heal: 0,
    unique: true // relisible depuis le Sac (tap) : rejoue les répliques de la lettre
  },
  plant_tomate_cerise: {
    id: "plant_tomate_cerise",
    name: "Plant de tomate cerise",
    color: "#d94a3a",
    heal: 0,
    legendary: true,
    unique: true
  },
  paella_poulet: {
    id: "paella_poulet",
    name: "Paëlla de poulet",
    color: "#e8b830",
    heal: 0,
    legendary: true,
    unique: true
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
