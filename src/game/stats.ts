/** Table de progression de Poulpette (spec game-master Alpha 1). */

export interface LevelStats {
  maxHp: number;
  force: number; // dégâts par coup
  speed: number; // unités monde / seconde
}

export const LEVEL_CAP = 5;
export const SKILL_UNLOCK_LEVEL = 2; // Propulsion

const TABLE: LevelStats[] = [
  { maxHp: 5, force: 1, speed: 130 }, // niveau 1
  { maxHp: 6, force: 1, speed: 133 },
  { maxHp: 7, force: 2, speed: 136 },
  { maxHp: 8, force: 2, speed: 139 },
  { maxHp: 9, force: 3, speed: 142 } // niveau 5 (cap)
];

export function statsForLevel(level: number): LevelStats {
  return TABLE[Math.min(Math.max(level, 1), LEVEL_CAP) - 1];
}

/** XP cumulée requise pour atteindre `level` (0, 20, 60, 120, 200). */
export function xpForLevel(level: number): number {
  let total = 0;
  for (let n = 1; n < level; n++) total += 20 * n;
  return total;
}
