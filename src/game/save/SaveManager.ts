/**
 * Sauvegarde versionnée dans localStorage, avec chaîne de migrations
 * pour les futures mises à jour du jeu.
 */

import type { Inventory } from "../items";

export type QuestStage = "none" | "active" | "done";

export interface QuestSave {
  stage: QuestStage;
  kills: number; // Chatouilleux chatouillés (0-3)
  shells: number; // Coquillages ramassés (0-3)
}

export interface SaveData {
  version: number;
  player: { x: number; y: number; hp: number; level: number; xp: number };
  inventory: Inventory;
  quest: QuestSave;
  flags: {
    talkedTo: string[];
    seenSkillToast: boolean;
  };
  /** Index de touffe d'algue -> date de cueillette (epoch ms), pour la repousse. */
  algaeTaken: Record<string, number>;
  savedAt: string;
}

const STORAGE_KEY = "poulpette_save";

/** Version courante du format de sauvegarde. */
export const SAVE_VERSION = 2;

/**
 * Migrations : à chaque changement de format, ajouter une entrée
 * `n: (old) => new` qui fait passer une sauvegarde de la version n
 * à la version n+1. Elles sont appliquées en chaîne au chargement.
 */
type Migration = (save: Record<string, unknown>) => Record<string, unknown>;
const MIGRATIONS: Record<number, Migration> = {
  // v1 -> v2 : stats/XP/niveau, inventaire par identifiants, quête tutoriel.
  1: (old) => {
    const oldPlayer = (old.player ?? {}) as Partial<{ x: number; y: number; hp: number }>;
    const oldInv = (old.inventory ?? {}) as Record<string, number>;
    const oldFlags = (old.flags ?? {}) as Partial<{ talkedTo: string[]; monstersKilled: string[] }>;
    const talkedTo = Array.isArray(oldFlags.talkedTo) ? oldFlags.talkedTo : [];
    const killed = Array.isArray(oldFlags.monstersKilled) ? oldFlags.monstersKilled : [];
    const shells = oldInv["Coquillage"] ?? 0;
    const migrated: SaveData = {
      version: 2,
      player: {
        x: oldPlayer.x ?? 20 * 32,
        y: oldPlayer.y ?? 14 * 32,
        // Niveau 1 conservé ; les anciens kills créditent leur XP (5 par slime).
        hp: Math.max(1, Math.min(oldPlayer.hp ?? 5, 5)),
        level: 1,
        xp: killed.length * 5
      },
      inventory: { coquillage: shells },
      quest: talkedTo.includes("guili")
        ? { stage: "active", kills: Math.min(killed.length, 3), shells: Math.min(shells, 3) }
        : { stage: "none", kills: 0, shells: 0 },
      flags: { talkedTo, seenSkillToast: false },
      // Les monstres réapparaissent désormais : on abandonne les flags de kills.
      algaeTaken: {},
      savedAt: typeof old.savedAt === "string" ? old.savedAt : new Date().toISOString()
    };
    return migrated as unknown as Record<string, unknown>;
  }
};

export class SaveManager {
  load(): SaveData | null {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return null;
      let data = JSON.parse(raw) as Record<string, unknown>;
      let version = typeof data.version === "number" ? data.version : 1;
      while (version < SAVE_VERSION) {
        const migrate = MIGRATIONS[version];
        if (!migrate) return null; // migration manquante : repartir de zéro
        data = migrate(data);
        version = data.version as number;
      }
      return data as unknown as SaveData;
    } catch {
      return null;
    }
  }

  save(data: Omit<SaveData, "version" | "savedAt">): void {
    try {
      const full: SaveData = {
        ...data,
        version: SAVE_VERSION,
        savedAt: new Date().toISOString()
      };
      localStorage.setItem(STORAGE_KEY, JSON.stringify(full));
    } catch {
      // Stockage indisponible (navigation privée…) : on continue sans sauver.
    }
  }

  clear(): void {
    localStorage.removeItem(STORAGE_KEY);
  }
}
