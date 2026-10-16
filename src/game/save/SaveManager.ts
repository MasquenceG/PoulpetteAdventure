/**
 * Sauvegarde versionnée dans localStorage, avec chaîne de migrations
 * pour les futures mises à jour du jeu.
 */

import { ITEMS, STACK_MAX, type Inventory, type ItemId } from "../items";
import { HOUSE_MAX_LEVEL, LEVEL_CAP, statsForLevel } from "../stats";
import { MAISON_OBJET_IDS } from "../world/MaisonObjets";

export type QuestStage = "none" | "active" | "done";

/** Quête tutoriel « Bienvenue chez les Guilis ». */
export interface WelcomeQuest {
  stage: QuestStage;
  kills: number;
  /** Obsolète (l'objet Coquillage est retiré) : conservé dans la sauvegarde, ignoré par le jeu. */
  shells: number;
}

/** Quête Alpha 2 « Cap sur l'île des Ronrons ». */
export interface VoyageQuest {
  stage: QuestStage;
  /** 0 : pas commencée, 1 : amarre, 2 : rencontrer Ronron, 3 : récolte, 4 : retour. */
  step: number;
  gloutonets: number;
  cassonade: number;
}

/** Quête « Cap sur la Normandie ». */
export interface NormandyQuest {
  stage: QuestStage; // "done" n'est pas encore utilisé dans ce tronçon
  /**
   * 0 = pas commencée
   * 1 = souvenir déclenché par la photo, en attente de parler à Grosse Marmotte
   * 2 = Marmotte a révélé la Normandie, Bato débloqué, en route
   * 3 = note lue à l'appartement, en route pour l'ESIGELEC
   * 4 = Geoffrey rencontré à ESIGELEC : chatChoux et Choupisson viennent de
   *     finir leurs études, plus là (fin de ce tronçon)
   */
  step: 0 | 1 | 2 | 3 | 4;
}

/** Quête « Cap sur le Luxembourg ». */
export interface LuxembourgQuest {
  stage: QuestStage; // "done" n'est pas encore utilisé dans ce tronçon
  /**
   * 0 = pas commencée
   * 1 = bus pris, arrivée Gare centrale (quête active)
   * 2 = clé de l'appartement trouvée à Clausen
   * 3 = note « Stage terminé ! » lue dans la chambre de l'appartement miteux
   * 4 = Petit-Choupisson rencontré à Belval, direction DLR évoquée
   * 5 = de retour à la Gare centrale : le choix DLR est ouvert (fin de ce tronçon)
   */
  step: 0 | 1 | 2 | 3 | 4 | 5;
}

/** Quête « Cap sur DLR ». */
export interface DlrQuest {
  stage: QuestStage; // "done" dès la première arrivée à Audun-le-Tiche
  /**
   * 0 = pas commencée
   * 1 = arrivée à DLR par le bus (quête active)
   * 2 = Christof rencontré au Laboratoire mécatronique : il veut la carte nettoyée
   * 3 = carte nettoyée (4 Kehrbots et 2 Chariots fous chatouillés) : retour à Christof
   * 4 = Christof a révélé qu'Anaelle (chatChoux) est partie à Audun-le-Tiche
   * 5 = de retour au bus de DLR, direction Audun-le-Tiche (la quête passe à `done`
   *     à la première arrivée à Audun-le-Tiche)
   */
  step: 0 | 1 | 2 | 3 | 4 | 5;
  /** Kehrbots chatouillés, de 0 à 4 (`DLR_KEHRBOTS`). */
  kehrbots: number;
  /** Chariots fous chatouillés, de 0 à 2 (`DLR_CHARIOTS`). */
  chariots: number;
}

/** Quête « Cap sur Audun-le-Tiche ». */
export interface AudunQuest {
  stage: QuestStage;
  /**
   * 0 = pas commencée
   * 1 = arrivée à Audun-le-Tiche (quête active)
   * 2 = Propriétaire rencontré, clé de la boîte aux lettres donnée
   * 3 = boîte ouverte, lettre lue (Port de Sóller apparaît sur la carte du monde)
   * 4 = de retour au bus, direction Majorque (`stage: "done"`)
   */
  step: 0 | 1 | 2 | 3 | 4;
}

/** Quête « Cap sur Majorque ». */
export interface MajorqueQuest {
  stage: QuestStage;
  /**
   * 0 = pas commencée
   * 1 = arrivée au Port de Sóller
   * 2 = paëlla prise / scène de la Serveuse vue (optionnel)
   * 3 = chambre 44 atteinte
   * 4 = Bébé-Poulpette rencontrée (elle disparaît de la chambre dès `step >= 4`)
   * 5 = proposition acceptée, fondu lancé (`stage: "done"`)
   */
  step: 0 | 1 | 2 | 3 | 4 | 5;
}

/** Quête « Cap sur la Moselle » (dernière carte, fin du jeu). */
export interface MoselleQuest {
  stage: QuestStage;
  /**
   * 0 = pas commencée
   * 1 = arrivée dans l'Est de la Moselle frontalière (quête active)
   * 2 = discussion du salon terminée, écran « Fin » atteint (`stage: "done"`) :
   *     l'arrêt de bus de la carte extérieure devient actif
   */
  step: 0 | 1 | 2;
}

/** Quête facultative de la Boulangère d'Audun-le-Tiche (« O PÉTRIN D'AUDUN ») : 3 mirabelles lâchées par les Guêpes. */
export interface BoulangerieQuest {
  stage: QuestStage;
  /**
   * 0 = pas commencée
   * 1 = acceptée : rapporter les mirabelles (leur nombre se lit dans le Sac)
   * 2 = rendue : Tarte aux mirabelles reçue (`stage: "done"`)
   */
  step: 0 | 1 | 2;
}

/** Quête facultative du Glacier de Port de Sóller (stand « Gelats Sóller ») : chasser 2 Touristes de sa terrasse. */
export interface GlacierQuest {
  stage: QuestStage;
  /**
   * 0 = pas commencée
   * 1 = acceptée : Touristes comptés APRÈS l'acceptation (`touristes`)
   * 2 = rendue : Glace à l'orange reçue (`stage: "done"`)
   */
  step: 0 | 1 | 2;
  /** Touristes chassés depuis l'acceptation, de 0 à `GLACIER_TOURISTES`. */
  touristes: number;
}

/** Mirabelles à rapporter à la Boulangère. */
export const BOULANGERIE_MIRABELLES = 3;
/** Touristes à chasser de la terrasse du Glacier. */
export const GLACIER_TOURISTES = 2;

/** Nombre de Kehrbots et de Chariots fous à chatouiller pour « nettoyer » DLR (= points d'apparition de `Dlr.ts`). */
export const DLR_KEHRBOTS = 4;
export const DLR_CHARIOTS = 2;

export type MapId =
  | "guilis"
  | "dodo"
  | "maison"
  | "normandie"
  | "appartement"
  | "esigelecHall"
  | "devoirSurveille"
  | "boucherie"
  | "rotomagus"
  | "luxembourg"
  | "clausenBar"
  | "appartementMiteux"
  | "appartementMiteuxChambre"
  | "dlr"
  | "laboMecatronique"
  | "airbnbHumide"
  | "audun"
  | "hallImmeuble"
  | "dernierAppartement"
  | "carrefour"
  | "soller"
  | "hotelSoller"
  | "chambre44"
  | "restaurantPaella"
  | "moselle"
  | "salonMoselle"
  | "jardinMoselle"
  | "couloirMoselle"
  | "chambreCouple"
  | "chambrePoulpette"
  | "deuxiemeChambre"
  | "bureauMoselle"
  | "salleDeBain"
  | "boulangerieAudun";

export interface SaveData {
  version: number;
  currentMap: MapId;
  player: { x: number; y: number; hp: number; level: number; xp: number };
  inventory: Inventory;
  house: { level: number };
  quests: {
    welcome: WelcomeQuest;
    voyage: VoyageQuest;
    capNormandie: NormandyQuest;
    capLuxembourg: LuxembourgQuest;
    capDlr: DlrQuest;
    capAudun: AudunQuest;
    capMajorque: MajorqueQuest;
    capMoselle: MoselleQuest;
    boulangerie: BoulangerieQuest;
    glacier: GlacierQuest;
  };
  /**
   * Objets légendaires déjà installés dans la maison de la Moselle (voir
   * `world/MaisonObjets.ts`). Un objet posé a quitté le Sac : il n'y est
   * jamais, y compris après chargement (voir `sanitize`).
   */
  maisonObjets: ItemId[];
  /** Clé « carte:index » -> date de cueillette (epoch ms) : une ressource prise ne repousse plus. */
  nodesTaken: Record<string, number>;
  /**
   * Clé « carte:index » -> date de mort (epoch ms), pour la réapparition —
   * sauf sur l'île des Guilis (tutoriel), où un monstre tué ne réapparaît
   * jamais : la clé y reste, mais sans effet sur le respawn.
   */
  spawnsKilled: Record<string, number>;
  flags: {
    talkedTo: string[];
    seenSkillToast: boolean;
    boatUnlocked: boolean;
    /** Clés des messages d'ambiance déjà vus : ils ne se rejouent jamais. */
    seen: string[];
  };
  settings: { sound: boolean; vibration: boolean };
  savedAt: string;
}

/** Clé localStorage de la partie (lue aussi par la page /debug). */
export const SAVE_STORAGE_KEY = "poulpette_save";
const STORAGE_KEY = SAVE_STORAGE_KEY;

/** Version courante du format de sauvegarde. */
export const SAVE_VERSION = 14;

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
    return {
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
  },
  // v2 -> v3 : multi-cartes, maison à améliorer, deuxième quête, réglages.
  2: (old) => {
    const oldQuest = (old.quest ?? {}) as Record<string, unknown>;
    const oldFlags = (old.flags ?? {}) as Record<string, unknown>;
    const oldAlgae = (old.algaeTaken ?? {}) as Record<string, number>;
    // Les anciens index d'algues appartenaient tous à l'île des Guilis.
    const nodesTaken: Record<string, number> = {};
    for (const key of Object.keys(oldAlgae)) nodesTaken[`guilis:algue:${key}`] = oldAlgae[key];
    return {
      version: 3,
      currentMap: "guilis",
      player: old.player,
      inventory: old.inventory,
      house: { level: 1 },
      quests: {
        welcome: {
          stage: oldQuest.stage ?? "none",
          kills: oldQuest.kills ?? 0,
          shells: oldQuest.shells ?? 0
        },
        voyage: { stage: "none", step: 0, gloutonets: 0, cassonade: 0 }
      },
      nodesTaken,
      spawnsKilled: {},
      flags: {
        talkedTo: oldFlags.talkedTo ?? [],
        seenSkillToast: oldFlags.seenSkillToast ?? false,
        boatUnlocked: false
      },
      settings: { sound: true, vibration: true },
      savedAt: typeof old.savedAt === "string" ? old.savedAt : new Date().toISOString()
    };
  },
  // v4 -> v5 : l'île des Ronrons devient l'île du Dodo, et les PNJ changent de
  // nom. Les identifiants figurant dans la sauvegarde sont donc réécrits.
  4: (old) => {
    const rename = (obj: unknown): Record<string, number> => {
      const out: Record<string, number> = {};
      if (!obj || typeof obj !== "object") return out;
      for (const [key, value] of Object.entries(obj as Record<string, unknown>)) {
        if (typeof value === "number") out[key.replace(/^ronrons:/, "dodo:")] = value;
      }
      return out;
    };
    const oldFlags = (old.flags ?? {}) as Record<string, unknown>;
    const swapId = (v: unknown) =>
      typeof v === "string"
        ? v.replace(/^guili$/, "marmotte").replace(/^ronron$/, "chouette").replace(/^ronron_intro$/, "chouette_intro").replace(/^map:ronrons$/, "map:dodo")
        : v;
    return {
      ...old,
      version: 5,
      currentMap: old.currentMap === "ronrons" ? "dodo" : old.currentMap,
      nodesTaken: rename(old.nodesTaken),
      spawnsKilled: rename(old.spawnsKilled),
      flags: {
        ...oldFlags,
        talkedTo: Array.isArray(oldFlags.talkedTo) ? oldFlags.talkedTo.map(swapId) : [],
        seen: Array.isArray(oldFlags.seen) ? oldFlags.seen.map(swapId) : []
      }
    };
  },
  // v3 -> v4 : les messages d'ambiance deviennent des messages à usage unique.
  3: (old) => {
    const oldFlags = (old.flags ?? {}) as Record<string, unknown>;
    return {
      ...old,
      version: 4,
      flags: { ...oldFlags, seen: ONE_SHOT_KEYS }
    };
  },
  // v5 -> v6 : le Chatouilleux devient le Chat, et le sucrebulle devient la
  // cassonade. Les identifiants figurant dans la sauvegarde sont réécrits.
  5: (old) => {
    const oldInv = (old.inventory ?? {}) as Record<string, unknown>;
    const inventory: Record<string, unknown> = { ...oldInv };
    if ("sucrebulle" in inventory) {
      inventory.cassonade = inventory.sucrebulle;
      delete inventory.sucrebulle;
    }
    const oldQuests = (old.quests ?? {}) as Record<string, unknown>;
    const oldVoyage = (oldQuests.voyage ?? {}) as Record<string, unknown>;
    const voyage: Record<string, unknown> = { ...oldVoyage };
    if ("sucrebulle" in voyage) {
      voyage.cassonade = voyage.sucrebulle;
      delete voyage.sucrebulle;
    }
    const renameNodes = (obj: unknown): Record<string, number> => {
      const out: Record<string, number> = {};
      if (!obj || typeof obj !== "object") return out;
      for (const [key, value] of Object.entries(obj as Record<string, unknown>)) {
        if (typeof value === "number") out[key.replace(/^dodo:sucrebulle:/, "dodo:cassonade:")] = value;
      }
      return out;
    };
    return {
      ...old,
      version: 6,
      inventory,
      quests: { ...oldQuests, voyage },
      nodesTaken: renameNodes(old.nodesTaken)
    };
  },
  // v6 -> v7 : nouvelle quête « Cap sur la Normandie ».
  6: (old) => ({
    ...old,
    version: 7,
    quests: {
      ...((old.quests ?? {}) as Record<string, unknown>),
      capNormandie: { stage: "none", step: 0 }
    }
  }),
  // v7 -> v8 : « Cap sur la Normandie » gagne une étape 4 (rencontre de
  // Geoffrey à l'ESIGELEC). Migration no-op : sanitizeCapNormandie() accepte
  // déjà step jusqu'à 4, une sauvegarde v7 reste donc valide telle quelle ;
  // ce bump documente le changement de format conformément à la convention
  // du projet.
  7: (old) => ({ ...old, version: 8 }),
  // v8 -> v9 : nouvelle quête « Cap sur le Luxembourg » (suite de la scène du
  // Rotomagus, voir GAME_DESIGN.md section 6). Les nouvelles cartes
  // (luxembourg, clausenBar, appartementMiteux, appartementMiteuxChambre) et
  // le nouvel objet de quête (cle_appartement) n'ont pas besoin de migration :
  // une valeur de `MapId`/`ItemId` de plus est un ajout pur, et `sanitize()`
  // les accepte déjà (même précédent que la Boucherie et le Rotomagus).
  8: (old) => ({
    ...old,
    version: 9,
    quests: {
      ...((old.quests ?? {}) as Record<string, unknown>),
      capLuxembourg: { stage: "none", step: 0 }
    }
  }),
  // v9 -> v10 : nouvelle quête « Cap sur DLR » (suite de « Cap sur le
  // Luxembourg », voir GAME_DESIGN.md section 6). Les nouvelles cartes (dlr,
  // laboMecatronique, airbnbHumide) et les nouveaux objets (cle_airbnb,
  // pc_minecraft) n'ont pas besoin de migration : ajouts purs de `MapId` et
  // d'`ItemId`, `sanitize()` itère sur `ITEMS` et accepte les cartes connues.
  // Le déblocage de DLR sur la carte du monde (`capLuxembourg.step >= 5`) et
  // celui de la porte de l'AirBnb humide (`cle_airbnb` en inventaire) sont
  // dérivés au chargement : aucun champ de plus.
  9: (old) => ({
    ...old,
    version: 10,
    quests: {
      ...((old.quests ?? {}) as Record<string, unknown>),
      capDlr: { stage: "none", step: 0, kehrbots: 0, chariots: 0 }
    }
  }),
  // v10 -> v11 : nouvelles quêtes « Cap sur Audun-le-Tiche » et « Cap sur
  // Majorque » (suite de « Cap sur DLR », voir GAME_DESIGN.md section 6). Les
  // nouvelles cartes et les nouveaux objets (cle_boite_aux_lettres,
  // lettre_hotel_soller, plant_tomate_cerise, paella_poulet) sont des ajouts
  // purs de `MapId`/`ItemId`. Le déblocage d'Audun-le-Tiche
  // (`capDlr.step >= 5`) et de Port de Sóller (`capAudun.step >= 3`) sur la
  // carte du monde est dérivé au chargement : aucun champ de plus.
  10: (old) => ({
    ...old,
    version: 11,
    quests: {
      ...((old.quests ?? {}) as Record<string, unknown>),
      capAudun: { stage: "none", step: 0 },
      capMajorque: { stage: "none", step: 0 }
    }
  }),
  // v11 -> v12 : nouvelle quête « Cap sur la Moselle » (dernière carte, fin du
  // jeu, voir GAME_DESIGN.md section 6). Les neuf nouvelles cartes sont des
  // ajouts purs de `MapId`. L'arrêt de bus de la Moselle (`capMoselle.step >= 2`),
  // la destination de la carte du monde et l'absence de Petit-Choupisson à
  // Belval (`capMajorque.step >= 5`) sont dérivés au chargement : aucun champ
  // de plus. Les anciennes sauvegardes (écran de fin provisoire) ne reçoivent
  // que la valeur par défaut : décision de l'utilisateur (reset des sauvegardes de test).
  11: (old) => ({
    ...old,
    version: 12,
    quests: {
      ...((old.quests ?? {}) as Record<string, unknown>),
      capMoselle: { stage: "none", step: 0 }
    }
  }),
  // v12 -> v13 : les objets légendaires peuvent être installés dans la maison
  // de la Moselle (`maisonObjets`, liste d'identifiants d'objets). Aucun objet
  // posé pour les sauvegardes existantes : tout est encore dans le Sac.
  12: (old) => ({
    ...old,
    version: 13,
    maisonObjets: []
  }),
  // v13 -> v14 : deux quêtes facultatives (boulangerie d'Audun-le-Tiche,
  // stand de glace de Port de Sóller). Les nouveaux objets (mirabelle,
  // tarte_mirabelle, glace_orange) et la nouvelle carte (boulangerieAudun) sont
  // des ajouts purs d'`ItemId`/`MapId`. Aucune quête commencée pour les
  // sauvegardes existantes.
  13: (old) => ({
    ...old,
    version: 14,
    quests: {
      ...((old.quests ?? {}) as Record<string, unknown>),
      boulangerie: { stage: "none", step: 0 },
      glacier: { stage: "none", step: 0, touristes: 0 }
    }
  })
};

/**
 * Messages d'ambiance à usage unique. Une sauvegarde antérieure à la v4 vient
 * d'un joueur qui les a forcément déjà vus : on les marque tous comme vus pour
 * qu'ils cessent immédiatement, plutôt que de lui en imposer un dernier tour.
 */
const ONE_SHOT_KEYS = [
  "map:guilis",
  "map:dodo",
  "map:maison",
  "home:first",
  "home:upgraded",
  "boat:depart"
];

function asNumber(v: unknown, fallback: number): number {
  return typeof v === "number" && Number.isFinite(v) ? v : fallback;
}

function clampInt(v: unknown, min: number, max: number, fallback: number): number {
  return Math.min(max, Math.max(min, Math.round(asNumber(v, fallback))));
}

function sanitizeStage(v: unknown): QuestStage {
  return v === "active" || v === "done" ? v : "none";
}

/** Quête du voyage : l'étape doit rester cohérente avec l'état. */
function sanitizeVoyage(v: Record<string, unknown>): VoyageQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 4, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done") step = 4;
  return {
    stage,
    step,
    gloutonets: clampInt(v.gloutonets, 0, 5, 0),
    cassonade: clampInt(v.cassonade, 0, 3, 0)
  };
}

/** Quête « Cap sur la Normandie » : l'étape doit rester cohérente avec l'état. */
function sanitizeCapNormandie(v: Record<string, unknown>): NormandyQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 4, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done") step = 4;
  return { stage, step: step as 0 | 1 | 2 | 3 | 4 };
}

/** Quête « Cap sur le Luxembourg » : l'étape doit rester cohérente avec l'état. */
function sanitizeCapLuxembourg(v: Record<string, unknown>): LuxembourgQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 5, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done") step = 5;
  return { stage, step: step as 0 | 1 | 2 | 3 | 4 | 5 };
}

/** Quête « Cap sur DLR » : étape et compteurs doivent rester cohérents avec l'état. */
function sanitizeCapDlr(v: Record<string, unknown>): DlrQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 5, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done") step = 5;
  let kehrbots = clampInt(v.kehrbots, 0, DLR_KEHRBOTS, 0);
  let chariots = clampInt(v.chariots, 0, DLR_CHARIOTS, 0);
  // Compteurs pleins à l'étape 2 : la carte est nettoyée (étape 3), sinon la quête resterait bloquée
  if (stage === "active" && step === 2 && kehrbots >= DLR_KEHRBOTS && chariots >= DLR_CHARIOTS) step = 3;
  // La carte nettoyée (étape 3 et suivantes) a forcément ses compteurs pleins.
  if (stage === "none") {
    kehrbots = 0;
    chariots = 0;
  } else if (step >= 3) {
    kehrbots = DLR_KEHRBOTS;
    chariots = DLR_CHARIOTS;
  }
  return { stage, step: step as 0 | 1 | 2 | 3 | 4 | 5, kehrbots, chariots };
}

/** Quête « Cap sur Audun-le-Tiche » : l'étape doit rester cohérente avec l'état. */
function sanitizeCapAudun(v: Record<string, unknown>): AudunQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 4, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done" || step === 4) {
    // L'étape 4 n'existe qu'une fois la quête terminée (bus de la lettre).
    return { stage: "done", step: 4 };
  }
  return { stage, step: step as 0 | 1 | 2 | 3 | 4 };
}

/** Quête « Cap sur Majorque » : l'étape doit rester cohérente avec l'état. */
function sanitizeCapMajorque(v: Record<string, unknown>): MajorqueQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 5, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done" || step >= 4) {
    // 4 = retrouvailles faites, 5 = fin du fondu : dans les deux cas la quête est close.
    return { stage: "done", step: 5 };
  }
  return { stage, step: step as 0 | 1 | 2 | 3 | 4 | 5 };
}

/** Quête « Cap sur la Moselle » : l'étape doit rester cohérente avec l'état. */
function sanitizeCapMoselle(v: Record<string, unknown>): MoselleQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 2, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done" || step === 2) {
    // L'étape 2 n'existe qu'une fois la fin vue : la quête est alors terminée.
    return { stage: "done", step: 2 };
  }
  return { stage, step: step as 0 | 1 | 2 };
}

/** Quête de la Boulangère : étape et état cohérents (rendue = terminée). */
function sanitizeBoulangerie(v: Record<string, unknown>): BoulangerieQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 2, 0);
  if (stage === "none") step = 0;
  else if (stage === "active" && step === 0) step = 1;
  else if (stage === "done" || step === 2) return { stage: "done", step: 2 };
  return { stage, step: step as 0 | 1 | 2 };
}

/** Quête du Glacier : étape, état et compteur de Touristes cohérents (rendue = terminée, compteur plein). */
function sanitizeGlacier(v: Record<string, unknown>): GlacierQuest {
  const stage = sanitizeStage(v.stage);
  let step = clampInt(v.step, 0, 2, 0);
  const touristes = clampInt(v.touristes, 0, GLACIER_TOURISTES, 0);
  if (stage === "none") return { stage, step: 0, touristes: 0 };
  if (stage === "done" || step === 2) return { stage: "done", step: 2, touristes: GLACIER_TOURISTES };
  if (step === 0) step = 1;
  return { stage, step: step as 0 | 1 | 2, touristes };
}

/** Cartes connues de la sauvegarde (hors « guilis », valeur de repli). */
const KNOWN_MAPS: ReadonlySet<string> = new Set<MapId>([
  "dodo",
  "maison",
  "normandie",
  "appartement",
  "esigelecHall",
  "devoirSurveille",
  "boucherie",
  "rotomagus",
  "luxembourg",
  "clausenBar",
  "appartementMiteux",
  "appartementMiteuxChambre",
  "dlr",
  "laboMecatronique",
  "airbnbHumide",
  "audun",
  "hallImmeuble",
  "dernierAppartement",
  "carrefour",
  "soller",
  "hotelSoller",
  "chambre44",
  "restaurantPaella",
  "moselle",
  "salonMoselle",
  "jardinMoselle",
  "couloirMoselle",
  "chambreCouple",
  "chambrePoulpette",
  "deuxiemeChambre",
  "bureauMoselle",
  "salleDeBain",
  "boulangerieAudun"
]);

/**
 * Ne garde que les entrées « clé -> date » valides. Une date future (horloge
 * de l'appareil reculée) est ramenée à maintenant plutôt que supprimée : ces
 * clés marquent une ressource prise ou un monstre tué pour de bon, la clé ne
 * doit jamais disparaître au chargement.
 */
function sanitizeTimestamps(raw: unknown): Record<string, number> {
  const out: Record<string, number> = {};
  if (!raw || typeof raw !== "object") return out;
  const now = Date.now();
  for (const [key, value] of Object.entries(raw as Record<string, unknown>)) {
    const t = asNumber(value, 0);
    if (t > 0) out[key] = Math.min(t, now);
  }
  return out;
}

/**
 * Valide et normalise champ par champ une sauvegarde déjà à la bonne version :
 * une sauvegarde malformée ne doit jamais empêcher le jeu de démarrer.
 */
function sanitize(data: Record<string, unknown>): SaveData {
  const p = (data.player ?? {}) as Record<string, unknown>;
  const level = clampInt(p.level, 1, LEVEL_CAP, 1);
  const house = (data.house ?? {}) as Record<string, unknown>;
  const houseLevel = clampInt(house.level, 1, HOUSE_MAX_LEVEL, 1);
  const maxHp = statsForLevel(level).maxHp;

  const rawInv = (data.inventory ?? {}) as Record<string, unknown>;
  const inventory: Inventory = {};
  for (const id of Object.keys(ITEMS) as ItemId[]) {
    // Un objet unique ne dépasse jamais 1 (répare aussi une veste déjà empilée par un ancien chargement)
    const n = clampInt(rawInv[id], 0, ITEMS[id].unique ? 1 : STACK_MAX, 0);
    if (n > 0) inventory[id] = n;
  }
  // Objets posés dans la maison : identifiants connus et posables, sans doublon.
  // Un objet posé n'est plus dans le Sac (il ne peut pas être à deux endroits).
  const rawPlaced = Array.isArray(data.maisonObjets) ? data.maisonObjets : [];
  const maisonObjets: ItemId[] = [];
  for (const id of MAISON_OBJET_IDS) {
    if (rawPlaced.includes(id)) {
      maisonObjets.push(id);
      delete inventory[id];
    }
  }

  const quests = (data.quests ?? {}) as Record<string, unknown>;
  const w = (quests.welcome ?? {}) as Record<string, unknown>;
  const v = (quests.voyage ?? {}) as Record<string, unknown>;
  const cn = (quests.capNormandie ?? {}) as Record<string, unknown>;
  const cl = (quests.capLuxembourg ?? {}) as Record<string, unknown>;
  const cd = (quests.capDlr ?? {}) as Record<string, unknown>;
  const ca = (quests.capAudun ?? {}) as Record<string, unknown>;
  const cm = (quests.capMajorque ?? {}) as Record<string, unknown>;
  const cmo = (quests.capMoselle ?? {}) as Record<string, unknown>;
  const qb = (quests.boulangerie ?? {}) as Record<string, unknown>;
  const qg = (quests.glacier ?? {}) as Record<string, unknown>;

  const f = (data.flags ?? {}) as Record<string, unknown>;
  const talkedTo = Array.isArray(f.talkedTo)
    ? f.talkedTo.filter((s): s is string => typeof s === "string")
    : [];
  const seen = Array.isArray(f.seen)
    ? f.seen.filter((s): s is string => typeof s === "string")
    : [];

  const settings = (data.settings ?? {}) as Record<string, unknown>;
  const currentMap = data.currentMap;

  return {
    version: SAVE_VERSION,
    currentMap: typeof currentMap === "string" && KNOWN_MAPS.has(currentMap) ? (currentMap as MapId) : "guilis",
    player: {
      x: asNumber(p.x, 20 * 32),
      y: asNumber(p.y, 14 * 32),
      // Le bonus de maison est ajouté par le joueur : on borne au socle + bonus max
      hp: clampInt(p.hp, 1, maxHp + 3, maxHp),
      level,
      xp: Math.max(0, asNumber(p.xp, 0))
    },
    inventory,
    house: { level: houseLevel },
    quests: {
      welcome: {
        stage: sanitizeStage(w.stage),
        kills: clampInt(w.kills, 0, 3, 0),
        shells: clampInt(w.shells, 0, 3, 0)
      },
      voyage: sanitizeVoyage(v),
      capNormandie: sanitizeCapNormandie(cn),
      capLuxembourg: sanitizeCapLuxembourg(cl),
      capDlr: sanitizeCapDlr(cd),
      capAudun: sanitizeCapAudun(ca),
      capMajorque: sanitizeCapMajorque(cm),
      capMoselle: sanitizeCapMoselle(cmo),
      boulangerie: sanitizeBoulangerie(qb),
      glacier: sanitizeGlacier(qg)
    },
    maisonObjets,
    nodesTaken: sanitizeTimestamps(data.nodesTaken),
    spawnsKilled: sanitizeTimestamps(data.spawnsKilled),
    flags: {
      talkedTo,
      seenSkillToast: f.seenSkillToast === true,
      boatUnlocked: f.boatUnlocked === true,
      seen
    },
    settings: {
      sound: settings.sound !== false,
      vibration: settings.vibration !== false
    },
    savedAt: typeof data.savedAt === "string" ? data.savedAt : new Date().toISOString()
  };
}

/** Sauvegarde d'une partie neuve, telle que le jeu la créerait. */
export function newGameSave(): SaveData {
  return sanitize({});
}

export class SaveManager {
  load(): SaveData | null {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      if (!raw) return null;
      let data = JSON.parse(raw) as Record<string, unknown>;
      // Un champ `version` absent ou aberrant ne doit JAMAIS être supposé v1 :
      // rejouer la chaîne de migrations sur une sauvegarde récente la détruirait.
      if (typeof data.version !== "number" || !Number.isInteger(data.version) || data.version < 1) {
        this.backupRaw(raw, 0);
        return null;
      }
      let version = data.version;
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
        const next = data.version;
        // Une migration qui n'incrémente pas la version figerait le démarrage.
        if (typeof next !== "number" || next <= version) {
          this.backupRaw(raw, version);
          return null;
        }
        version = next;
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
    try {
      localStorage.removeItem(STORAGE_KEY);
    } catch {
      // Stockage indisponible : rien à effacer.
    }
  }
}
