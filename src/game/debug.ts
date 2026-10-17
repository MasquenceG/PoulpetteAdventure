/**
 * Triches de développement, réglées depuis la page /debug.
 *
 * Rangées sous leur propre clé localStorage, hors de SaveData : elles ne font
 * pas partie de la partie (pas de SAVE_VERSION à incrémenter) et « Supprimer
 * la sauvegarde » ne les touche pas. Lues une seule fois au démarrage : la page
 * /debug recharge le jeu quand elle les modifie (voir l'événement `storage`
 * dans Game).
 */

export const DEBUG_STORAGE_KEY = "poulpette_debug";

/**
 * Signal écrit par /debug après chaque modification de la sauvegarde : un jeu
 * ouvert dans un autre onglet se recharge en le voyant. Le jeu n'écoute pas
 * directement la clé de sauvegarde, sinon deux onglets de jeu se
 * rechargeraient l'un l'autre à chaque autosave.
 */
export const DEBUG_SIGNAL_KEY = "poulpette_debug_signal";

export function signalSaveChanged(): void {
  try {
    localStorage.setItem(DEBUG_SIGNAL_KEY, String(Date.now()));
  } catch {
    // Stockage indisponible : l'autre onglet ne sera pas prévenu.
  }
}

export interface DebugFlags {
  /** Poulpette ne prend plus aucun dégât. */
  god: boolean;
  /** Chaque coup tue le monstre touché. */
  oneHit: boolean;
  /** Traverse murs, eau et rochers (bornée aux limites de la carte). */
  noclip: boolean;
  /** Les monstres restent figés sur place. */
  freezeMonsters: boolean;
  /** La Propulsion se recharge instantanément. */
  noDashCooldown: boolean;
  /** Multiplicateur de vitesse de marche. */
  speed: number;
  /** Dessine collisions, portails et zones de contact. */
  hitboxes: boolean;
  /** Affiche FPS, carte, position et tuile en haut de l'écran. */
  overlay: boolean;
  /**
   * Écran titre : « auto » (affiché, sauf navigateur automatisé), « force »
   * (même automatisé), « skip » (jamais). L'adresse `?titre` le force aussi.
   */
  titre: TitreMode;
}

export type TitreMode = "auto" | "force" | "skip";

export const DEBUG_DEFAULTS: Readonly<DebugFlags> = {
  god: false,
  oneHit: false,
  noclip: false,
  freezeMonsters: false,
  noDashCooldown: false,
  speed: 1,
  hitboxes: false,
  overlay: false,
  titre: "auto"
};

export const SPEED_MIN = 0.5;
export const SPEED_MAX = 3;

export function loadDebugFlags(): DebugFlags {
  const flags: DebugFlags = { ...DEBUG_DEFAULTS };
  try {
    const raw = localStorage.getItem(DEBUG_STORAGE_KEY);
    if (!raw) return flags;
    const data = JSON.parse(raw) as Record<string, unknown>;
    flags.god = data.god === true;
    flags.oneHit = data.oneHit === true;
    flags.noclip = data.noclip === true;
    flags.freezeMonsters = data.freezeMonsters === true;
    flags.noDashCooldown = data.noDashCooldown === true;
    flags.hitboxes = data.hitboxes === true;
    flags.overlay = data.overlay === true;
    if (data.titre === "force" || data.titre === "skip") flags.titre = data.titre;
    const speed = data.speed;
    if (typeof speed === "number" && Number.isFinite(speed)) {
      flags.speed = Math.min(SPEED_MAX, Math.max(SPEED_MIN, speed));
    }
  } catch {
    // Clé illisible : triches désactivées.
  }
  return flags;
}

export function saveDebugFlags(flags: DebugFlags): void {
  try {
    localStorage.setItem(DEBUG_STORAGE_KEY, JSON.stringify(flags));
  } catch {
    // Stockage indisponible : tant pis.
  }
}

export function clearDebugFlags(): void {
  try {
    localStorage.removeItem(DEBUG_STORAGE_KEY);
  } catch {
    // Stockage indisponible : rien à effacer.
  }
}

/** Au moins une triche modifie le gameplay (l'affichage seul ne compte pas). */
export function cheatsActive(flags: DebugFlags): boolean {
  return (
    flags.god || flags.oneHit || flags.noclip || flags.freezeMonsters || flags.noDashCooldown || flags.speed !== 1
  );
}

/** Triches en vigueur pour cette session de jeu (figées au chargement). */
export const DEBUG: Readonly<DebugFlags> = loadDebugFlags();
