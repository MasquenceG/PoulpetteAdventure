/** Table de progression de Poulpette (specs game-master Alpha 1 et 2). */

export interface LevelStats {
  maxHp: number;
  force: number; // dégâts par coup
  speed: number; // unités monde / seconde
}

export const LEVEL_CAP = 8;
export const SKILL_UNLOCK_LEVEL = 2; // Propulsion

const TABLE: LevelStats[] = [
  { maxHp: 5, force: 1, speed: 130 }, // niveau 1
  { maxHp: 6, force: 1, speed: 133 },
  { maxHp: 7, force: 2, speed: 136 },
  { maxHp: 8, force: 2, speed: 139 },
  { maxHp: 9, force: 3, speed: 142 },
  { maxHp: 10, force: 3, speed: 145 },
  { maxHp: 11, force: 4, speed: 148 },
  { maxHp: 12, force: 4, speed: 151 } // niveau 8 (cap)
];

export function statsForLevel(level: number): LevelStats {
  return TABLE[Math.min(Math.max(level, 1), LEVEL_CAP) - 1];
}

/** XP cumulée requise pour atteindre `level` (0, 20, 60, 120, 200, 300, 420, 560). */
export function xpForLevel(level: number): number {
  let total = 0;
  for (let n = 1; n < level; n++) total += 20 * n;
  return total;
}

// ------------------------------------------------------------- maison (hub)

export const HOUSE_MAX_LEVEL = 3;

/** PV max supplémentaires selon le niveau de la maison (index = niveau). */
export const HOUSE_HP_BONUS = [0, 0, 1, 3];

/** Cooldown de la Propulsion selon le niveau de la maison (s). */
export const HOUSE_DASH_COOLDOWN = [3, 3, 3, 2.2];

export interface HouseUpgrade {
  level: number;
  name: string;
  /** Coût en objets. */
  cost: Array<{ id: string; count: number }>;
  /** Effets, en clair, pour le panneau. */
  effects: string[];
}

export const HOUSE_UPGRADES: HouseUpgrade[] = [
  {
    level: 2,
    name: "Maison douillette",
    cost: [
      { id: "coquillage", count: 12 },
      { id: "perle", count: 3 },
      { id: "algue", count: 4 }
    ],
    effects: ["PV max +1", "Pièce agrandie et fenêtre"]
  },
  {
    level: 3,
    name: "Maison de l'exploratrice",
    cost: [
      { id: "coquillage", count: 30 },
      { id: "perle", count: 10 },
      { id: "sucrebulle", count: 8 }
    ],
    effects: ["PV max +2 (cumul +3)", "Propulsion rechargée en 2,2 s"]
  }
];
