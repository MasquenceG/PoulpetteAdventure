/**
 * Sauvegarde versionnée dans localStorage, avec chaîne de migrations
 * pour les futures mises à jour du jeu.
 */

import { ITEMS, STACK_MAX, type Inventory, type ItemId } from "../items";
import { LEVEL_CAP, statsForLevel } from "../stats";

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
        hp: Math.max(1, Math.min(oldPlayer.hp ?? 5, statsForLevel(1).maxHp)),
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

function asNumber(v: unknown, fallback: number): number {
  return typeof v === "number" && Number.isFinite(v) ? v : fallback;
}

function clampInt(v: unknown, min: number, max: number, fallback: number): number {
  return Math.min(max, Math.max(min, Math.round(asNumber(v, fallback))));
}

/**
 * Valide et normalise champ par champ une sauvegarde déjà à la bonne version :
 * une sauvegarde malformée ne doit jamais empêcher le jeu de démarrer.
 */
function sanitize(data: Record<string, unknown>): SaveData {
  const p = (data.player ?? {}) as Record<string, unknown>;
  const level = clampInt(p.level, 1, LEVEL_CAP, 1);
  const maxHp = statsForLevel(level).maxHp;

  const rawInv = (data.inventory ?? {}) as Record<string, unknown>;
  const inventory: Inventory = {};
  for (const id of Object.keys(ITEMS) as ItemId[]) {
    const n = clampInt(rawInv[id], 0, STACK_MAX, 0);
    if (n > 0) inventory[id] = n;
  }

  const q = (data.quest ?? {}) as Record<string, unknown>;
  const stage: QuestStage = q.stage === "active" || q.stage === "done" ? q.stage : "none";

  const f = (data.flags ?? {}) as Record<string, unknown>;
  const talkedTo = Array.isArray(f.talkedTo)
    ? f.talkedTo.filter((v): v is string => typeof v === "string")
    : [];

  const rawAlgae = (data.algaeTaken ?? {}) as Record<string, unknown>;
  const algaeTaken: Record<string, number> = {};
  for (const key of Object.keys(rawAlgae)) {
    const t = asNumber(rawAlgae[key], 0);
    if (t > 0) algaeTaken[key] = t;
  }

  return {
    version: SAVE_VERSION,
    player: {
      x: asNumber(p.x, 20 * 32),
      y: asNumber(p.y, 14 * 32),
      hp: clampInt(p.hp, 1, maxHp, maxHp),
      level,
      xp: Math.max(0, asNumber(p.xp, 0))
    },
    inventory,
    quest: {
      stage,
      kills: clampInt(q.kills, 0, 3, 0),
      shells: clampInt(q.shells, 0, 3, 0)
    },
    flags: { talkedTo, seenSkillToast: f.seenSkillToast === true },
    algaeTaken,
    savedAt: typeof data.savedAt === "string" ? data.savedAt : new Date().toISOString()
  };
}

export class SaveManager {
  load(): SaveData | null {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return null;
      let data = JSON.parse(raw) as Record<string, unknown>;
      let version = typeof data.version === "number" ? data.version : 1;
      if (version > SAVE_VERSION) {
        // Sauvegarde écrite par une version plus récente du jeu (rollback,
        // PWA en cache…) : on la met de côté avant qu'un autosave l'écrase.
        this.backupRaw(raw, version);
        return null;
      }
      while (version < SAVE_VERSION) {
        const migrate = MIGRATIONS[version];
        if (!migrate) {
          this.backupRaw(raw, version);
          return null; // migration manquante : repartir de zéro, sans détruire l'original
        }
        data = migrate(data);
        version = data.version as number;
      }
      return sanitize(data);
    } catch {
      return null;
    }
  }

  private backupRaw(raw: string, version: number): void {
    try {
      localStorage.setItem(`${STORAGE_KEY}_backup_v${version}`, raw);
    } catch {
      // Faute de place, tant pis pour la copie de secours.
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
