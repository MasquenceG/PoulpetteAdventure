/**
 * Sauvegarde versionnée dans localStorage, avec chaîne de migrations
 * pour les futures mises à jour du jeu.
 */

export interface SaveData {
  version: number;
  player: { x: number; y: number; hp: number };
  inventory: Record<string, number>;
  flags: {
    talkedTo: string[];
    monstersKilled: string[];
  };
  savedAt: string;
}

const STORAGE_KEY = "poulpette_save";

/** Version courante du format de sauvegarde. */
export const SAVE_VERSION = 1;

/**
 * Migrations : à chaque changement de format, ajouter une entrée
 * `n: (old) => new` qui fait passer une sauvegarde de la version n
 * à la version n+1. Elles sont appliquées en chaîne au chargement.
 */
type Migration = (save: Record<string, unknown>) => Record<string, unknown>;
const MIGRATIONS: Record<number, Migration> = {
  // Exemple pour plus tard :
  // 1: (save) => ({ ...save, version: 2, skills: {} }),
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
