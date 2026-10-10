/**
 * TEXTES — MONSTRES : noms et petits cris de défaite
 *
 * Les noms servent aux fiches des monstres (pas affichés à l'écran pour
 * l'instant). Les « cris de défaite » sont les petits textes qui flottent un
 * instant au-dessus d'un monstre chatouillé (DLR, Audun-le-Tiche, Port de Sóller).
 *
 * RÈGLES (voir LISEZ-MOI.md) : ne jamais toucher aux noms des constantes (en
 * MAJUSCULES) ; garder les apostrophes et les points de suspension typographiques.
 */

import type { MonsterKindId } from "../entities/Monster";

// ###########################################################################
// NOMS DES MONSTRES (dans l'ordre d'apparition dans le jeu)
// ###########################################################################

// === Île des Guilis ===
export const MONSTER_NAME_CHAT = "Chat";
export const MONSTER_NAME_CRABE = "Crabe";

// === Normandie ===
export const MONSTER_NAME_CHAT_SAUVAGE = "Chat sauvage";
export const MONSTER_NAME_MOUETTE = "Mouette";

// === Luxembourg-Ville ===
export const MONSTER_NAME_PIGEON = "Pigeon grand-ducal";
export const MONSTER_NAME_RENERT = "Renert";

// === DLR ===
export const MONSTER_NAME_KEHRBOT = "Kehrbot";
export const MONSTER_NAME_CHARIOT_FOU = "Chariot fou";

// === Audun-le-Tiche ===
export const MONSTER_NAME_DROGUEE = "Droguée";
export const MONSTER_NAME_GUEPE_MIRABELLE = "Guêpe de mirabelle";

// === Port de Sóller ===
export const MONSTER_NAME_MEDUSE = "Méduse";
export const MONSTER_NAME_TOURISTE = "Touriste";

// ###########################################################################
// CRIS DE DÉFAITE (texte flottant quand le monstre est chatouillé pour de bon)
// ###########################################################################

/**
 * Quand : un monstre de ce type est vaincu. Les Chats, Crabes, Mouettes, Pigeons et
 * Renerts n'en ont pas (clé absente). Texte court : il flotte moins d'une seconde.
 */
export const DEFEAT_TEXT: Partial<Record<MonsterKindId, string>> = {
  // DLR
  kehrbot: "Mise en veille…",
  chariot_fou: "Arrêt d'urgence !",
  // Audun-le-Tiche
  droguee: "Ech sinn e Stéck Dreck !",
  guepe_mirabelle: "Bzzz… zzz…",
  // Port de Sóller
  meduse: "Elle rosit et s'éloigne…",
  touriste: "Ha ha ha !"
};
