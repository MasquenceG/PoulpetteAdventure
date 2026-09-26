/** Objets de l'Alpha 1 (spec game-master). Piles max 99. */

export type ItemId = "coquillage" | "beignet" | "cassonade" | "dst_math" | "terrine";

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
  }
};

export type Inventory = Partial<Record<ItemId, number>>;

export function addItem(inv: Inventory, id: ItemId, n = 1): void {
  inv[id] = Math.min((inv[id] ?? 0) + n, STACK_MAX);
}

export function removeItem(inv: Inventory, id: ItemId, n = 1): boolean {
  const count = inv[id] ?? 0;
  if (count < n) return false;
  inv[id] = count - n;
  return true;
}
