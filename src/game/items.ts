/** Objets de l'Alpha 1 (spec game-master). Piles max 99. */

export type ItemId = "coquillage" | "algue" | "beignet" | "perle" | "sucrebulle";

export interface ItemDef {
  id: ItemId;
  name: string;
  color: string; // placeholder : pastille colorée
  /** Soin au tap dans le Sac : 0 = non consommable, -1 = PV restaurés à fond. */
  heal: number;
}

export const STACK_MAX = 99;

export const ITEMS: Record<ItemId, ItemDef> = {
  coquillage: { id: "coquillage", name: "Coquillage", color: "#e8d0a8", heal: 0 },
  algue: { id: "algue", name: "Algue croquante", color: "#3f9e4d", heal: 1 },
  beignet: { id: "beignet", name: "Beignet de Guili", color: "#e8b04a", heal: -1 },
  perle: { id: "perle", name: "Perle", color: "#dfe8f0", heal: 0 },
  sucrebulle: { id: "sucrebulle", name: "Sucrebulle", color: "#f2a3c7", heal: 0 }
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
