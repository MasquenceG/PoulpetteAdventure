/**
 * Les thèmes musicaux du jeu : une donnée par carte, jouée par `MusicEngine`.
 *
 * Notation d'une voix (`pat`) : un jeton par pas (un pas = une croche), les
 * barres de mesure ne sont que de la mise en page.
 *   c4  f#3  bb2   une note
 *   c4+e4+g4       un accord
 *   .              un silence
 *   -              la note précédente continue
 *   k s h          percussions (grosse caisse, caisse claire, charleston)
 * Un motif plus court que le thème est répété. Chaque mesure doit compter
 * exactement `stepsPerBar` jetons : `validateThemes()` le vérifie (page /debug
 * et test de fumée).
 */

import type { Instrument } from "./synth";

export type ThemeId =
  | "guilis"
  | "dodo"
  | "normandie"
  | "luxembourg"
  | "dlr"
  | "audun"
  | "soller"
  | "moselle"
  | "titre"
  | "fin";

export interface Voice {
  inst: Instrument;
  pat: string;
  /** Volume relatif (1 par défaut). */
  gain?: number;
  /** Seule cette voix reste dans les intérieurs (version dépouillée du thème). */
  core?: boolean;
  /** Transposition en demi-tons. */
  transpose?: number;
}

export interface Theme {
  id: ThemeId;
  /** Noires par minute. */
  bpm: number;
  /** Croches par mesure : 8 pour du 4/4, 6 pour une valse. */
  stepsPerBar: number;
  bars: number;
  /** Faux : le thème se joue une fois, puis se tait (écran de fin). */
  loop: boolean;
  /** Note grave sur laquelle repose la couche de combat. */
  combatRoot: string;
  voices: Voice[];
}

const b = (...bars: string[]): string => bars.join(" | ");
const rests = (n: number): string => Array(n).fill(".").join(" ");

// ------------------------------------------------------------------ Guilis
// Ukulélé et basse ronde, pentatonique majeure : l'île où tout est doux.
const GUILIS_LEAD = b(
  "e5 . g5 . e5 d5 c5 .",
  "a4 . c5 . e5 . d5 c5",
  "a4 . c5 . f5 . e5 c5",
  "d5 . g5 . b4 . d5 .",
  "e5 . g5 . c6 . b5 g5",
  "a5 . e5 . c5 . a4 .",
  "f5 . a5 . g5 . e5 c5",
  "d5 . e5 d5 b4 . g4 ."
);
const GUILIS_BASS = b(
  "c3 . . . g3 . . .",
  "a2 . . . e3 . . .",
  "f2 . . . c3 . . .",
  "g2 . . . d3 . . .",
  "c3 . . . g3 . . .",
  "a2 . . . e3 . . .",
  "f2 . . . c3 . . .",
  "g2 . . . d3 . . ."
);
const GUILIS_PAD = b(
  "c4+e4+g4 - - - - - - -",
  "a3+c4+e4 - - - - - - -",
  "f3+a3+c4 - - - - - - -",
  "g3+b3+d4 - - - - - - -",
  "c4+e4+g4 - - - - - - -",
  "a3+c4+e4 - - - - - - -",
  "f3+a3+c4 - - - - - - -",
  "g3+b3+d4 - - - - - - -"
);

// ------------------------------------------------------------------- Dodo
// Carillons et arpèges de sinus, nappe lente : la mer, en ré éolien.
const DODO_ARP = b(
  "d4 f4 a4 d5 a4 f4 d4 f4",
  "bb3 d4 f4 bb4 f4 d4 bb3 d4",
  "f4 a4 c5 f5 c5 a4 f4 a4",
  "c4 e4 g4 c5 g4 e4 c4 e4",
  "d4 f4 a4 d5 a4 f4 d4 f4",
  "bb3 d4 f4 bb4 f4 d4 bb3 d4",
  "f4 a4 c5 f5 c5 a4 f4 a4",
  "c4 e4 g4 c5 g4 e4 c4 e4"
);
const DODO_LEAD = b(
  "a5 . . . d6 . c6 .",
  "bb5 . . . a5 . . .",
  "c6 . . . a5 . f5 .",
  "g5 . . . e5 . . .",
  "f5 . a5 . d6 . . .",
  "d6 . c6 . bb5 . . .",
  "a5 . c6 . a5 . f5 .",
  "g5 . e5 . d5 . . ."
);
const DODO_PAD = b(
  "d4+f4+a4 - - - - - - -",
  "bb3+d4+f4 - - - - - - -",
  "f4+a4+c5 - - - - - - -",
  "c4+e4+g4 - - - - - - -",
  "d4+f4+a4 - - - - - - -",
  "bb3+d4+f4 - - - - - - -",
  "f4+a4+c5 - - - - - - -",
  "c4+e4+g4 - - - - - - -"
);
const DODO_BASS = b(
  "d3 - - - - - - -",
  "bb2 - - - - - - -",
  "f3 - - - - - - -",
  "c3 - - - - - - -",
  "d3 - - - - - - -",
  "bb2 - - - - - - -",
  "f3 - - - - - - -",
  "c3 - - - - - - -"
);

// -------------------------------------------------------------- Normandie
// Valse musette à l'accordéon, la basse « oum » et les accords « pa-pa ».
const NORMANDIE_LEAD = b(
  "e5 . a5 . e5 c5",
  "d5 . f5 . a5 f5",
  "e5 . g#5 . b5 g#5",
  "a5 - - - - -",
  "c5 . e5 . g5 e5",
  "b4 . d5 . g5 d5",
  "e5 . g#5 . d6 b5",
  "c6 . b5 . a5 -"
);
const NORMANDIE_BASS = b(
  "a2 . . . . .",
  "d3 . . . . .",
  "e3 . . . . .",
  "a2 . . . . .",
  "c3 . . . . .",
  "g2 . . . . .",
  "e3 . . . . .",
  "a2 . . . . ."
);
const NORMANDIE_STAB = b(
  ". . a3+c4+e4 . a3+c4+e4 .",
  ". . a3+d4+f4 . a3+d4+f4 .",
  ". . g#3+b3+d4 . g#3+b3+d4 .",
  ". . a3+c4+e4 . a3+c4+e4 .",
  ". . g3+c4+e4 . g3+c4+e4 .",
  ". . g3+b3+d4 . g3+b3+d4 .",
  ". . g#3+b3+d4 . g#3+b3+d4 .",
  ". . a3+c4+e4 . a3+c4+e4 ."
);

// ------------------------------------------------------------- Luxembourg
// Carillon solennel sur une progression de canon, nappe de cordes.
const LUX_LEAD = b(
  "f#5 . . . a5 . . .",
  "e5 . . . c#5 . . .",
  "d5 . f#5 . b5 . . .",
  "a5 . . . f#5 . c#5 .",
  "b4 . d5 . g5 . . .",
  "a5 . f#5 . d5 . . .",
  "g5 . b5 . d6 . b5 .",
  "c#6 . a5 . e5 . . ."
);
const LUX_PAD = b(
  "d4+f#4+a4 - - - - - - -",
  "e4+a4+c#5 - - - - - - -",
  "d4+f#4+b4 - - - - - - -",
  "c#4+f#4+a4 - - - - - - -",
  "d4+g4+b4 - - - - - - -",
  "d4+f#4+a4 - - - - - - -",
  "d4+g4+b4 - - - - - - -",
  "e4+a4+c#5 - - - - - - -"
);
const LUX_BASS = b(
  "d3 . . . a2 . . .",
  "a2 . . . e3 . . .",
  "b2 . . . f#3 . . .",
  "f#2 . . . c#3 . . .",
  "g2 . . . d3 . . .",
  "d3 . . . a2 . . .",
  "g2 . . . d3 . . .",
  "a2 . . . e3 . . ."
);

// -------------------------------------------------------------------- DLR
// Laboratoire : arpèges carrés, basse pulsée, boîte à rythmes, mi mineur.
const DLR_ARP = b(
  "e4 g4 b4 e5 b4 g4 b4 g4",
  "c4 e4 g4 c5 g4 e4 g4 e4",
  "g4 b4 d5 g5 d5 b4 d5 b4",
  "d4 f#4 a4 d5 a4 f#4 a4 f#4",
  "e4 g4 b4 e5 b4 g4 b4 g4",
  "c4 e4 g4 c5 g4 e4 g4 e4",
  "g4 b4 d5 g5 d5 b4 d5 b4",
  "d4 f#4 a4 d5 a4 f#4 a4 f#4"
);
const DLR_LEAD = b(
  "b5 . . . e6 . d6 .",
  "c6 . . . g5 . . .",
  "d6 . . . b5 . g5 .",
  "a5 . f#5 . d5 . . .",
  "e6 . d6 . b5 . g5 .",
  "c6 . e6 . g6 . e6 .",
  "d6 . b5 . g5 . b5 .",
  "a5 . f#5 . a5 . d6 ."
);
const DLR_BASS = b(
  "e2 . e3 . e2 . e3 .",
  "c2 . c3 . c2 . c3 .",
  "g2 . g3 . g2 . g3 .",
  "d2 . d3 . d2 . d3 .",
  "e2 . e3 . e2 . e3 .",
  "c2 . c3 . c2 . c3 .",
  "g2 . g3 . g2 . g3 .",
  "d2 . d3 . d2 . d3 ."
);

// ----------------------------------------------------------------- Audun
// Ré mineur, nappe sombre et pouls de machine ; une cloche rouillée sonne au loin.
const AUDUN_LEAD = b(
  "a4 . . . d5 . f5 .",
  "e5 . . . d5 . . .",
  "d5 . . . f5 . e5 .",
  "c#5 . . . e5 . . .",
  "a4 . d5 . f5 . a5 .",
  "g5 . . . f5 . d5 .",
  "d5 . f5 . e5 . d5 .",
  "c#5 . . . . . . ."
);
const AUDUN_BELL = b(
  "d4 . . . . . . .",
  rests(8),
  "bb3 . . . . . . .",
  rests(8),
  "d4 . . . . . . .",
  rests(8),
  "bb3 . . . . . . .",
  "a3 . . . . . . ."
);
const AUDUN_PAD = b(
  "d3+f3+a3 - - - - - - -",
  "d3+f3+a3 - - - - - - -",
  "bb2+d3+f3 - - - - - - -",
  "a2+c#3+e3 - - - - - - -",
  "d3+f3+a3 - - - - - - -",
  "g2+bb2+d3 - - - - - - -",
  "bb2+d3+f3 - - - - - - -",
  "a2+c#3+e3 - - - - - - -"
);
const AUDUN_BASS = b(
  "d3 . . . . . d3 .",
  "d3 . . . . . d3 .",
  "bb2 . . . . . bb2 .",
  "a2 . . . . . a2 .",
  "d3 . . . . . d3 .",
  "g2 . . . . . g2 .",
  "bb2 . . . . . bb2 .",
  "a2 . . . . . a2 ."
);

// ----------------------------------------------------------------- Soller
// Cadence andalouse (la, sol, fa, mi), guitare et rythme de habanera.
const SOLLER_LEAD = b(
  "e5 . a5 . c6 b5 a5 .",
  "d5 . g5 . b5 a5 g5 .",
  "c5 . f5 . a5 g5 f5 .",
  "b4 . e5 . g#5 f5 e5 .",
  "a5 . c6 . e6 d6 c6 .",
  "g5 . b5 . d6 c6 b5 .",
  "a5 . c6 . a5 g5 f5 .",
  "e5 . g#5 . b5 g#5 e5 ."
);
const SOLLER_BASS = b(
  "a2 . . a2 a2 . a2 .",
  "g2 . . g2 g2 . g2 .",
  "f2 . . f2 f2 . f2 .",
  "e2 . . e2 e2 . e2 .",
  "a2 . . a2 a2 . a2 .",
  "g2 . . g2 g2 . g2 .",
  "f2 . . f2 f2 . f2 .",
  "e2 . . e2 e2 . e2 ."
);
const SOLLER_STAB = b(
  ". . a3+e4+a4 . . . a3+e4+a4 .",
  ". . g3+d4+g4 . . . g3+d4+g4 .",
  ". . f3+c4+f4 . . . f3+c4+f4 .",
  ". . e3+b3+e4 . . . e3+b3+e4 .",
  ". . a3+e4+a4 . . . a3+e4+a4 .",
  ". . g3+d4+g4 . . . g3+d4+g4 .",
  ". . f3+c4+f4 . . . f3+c4+f4 .",
  ". . e3+b3+e4 . . . e3+b3+e4 ."
);

// ---------------------------------------------------------------- Moselle
// Le thème des Guilis, plus chaud : doublure à l'accordéon, arpèges, rythme doux.
const MOSELLE_ARP = b(
  "c4 e4 g4 e4 c4 e4 g4 e4",
  "a3 c4 e4 c4 a3 c4 e4 c4",
  "f3 a3 c4 a3 f3 a3 c4 a3",
  "g3 b3 d4 b3 g3 b3 d4 b3",
  "c4 e4 g4 e4 c4 e4 g4 e4",
  "a3 c4 e4 c4 a3 c4 e4 c4",
  "f3 a3 c4 a3 f3 a3 c4 a3",
  "g3 b3 d4 b3 g3 b3 d4 b3"
);

// ------------------------------------------------------------------- Fin
// Les Guilis, complets et résolus : la dernière mesure tient l'accord de do.
const FIN_LEAD = b(
  "e5 . g5 . e5 d5 c5 .",
  "a4 . c5 . e5 . d5 c5",
  "a4 . c5 . f5 . e5 c5",
  "d5 . g5 . b4 . d5 .",
  "e5 . g5 . c6 . b5 g5",
  "a5 . e5 . c5 . a4 .",
  "d5 . g5 . b5 . d6 .",
  "c6 - - - - - - -"
);
const FIN_BELL = b(rests(8 * 6), "g5 . b5 . d6 . g6 .", "c6 - - - - - - -");
const FIN_PAD = b(
  "c4+e4+g4+c5 - - - - - - -",
  "a3+c4+e4+a4 - - - - - - -",
  "f3+a3+c4+f4 - - - - - - -",
  "g3+b3+d4+g4 - - - - - - -",
  "c4+e4+g4+c5 - - - - - - -",
  "a3+c4+e4+a4 - - - - - - -",
  "g3+b3+d4+g4 - - - - - - -",
  "c4+e4+g4+c5 - - - - - - -"
);
const FIN_BASS = b(
  "c3 . . . g3 . . .",
  "a2 . . . e3 . . .",
  "f2 . . . c3 . . .",
  "g2 . . . d3 . . .",
  "c3 . . . g3 . . .",
  "a2 . . . e3 . . .",
  "g2 . . . d3 . . .",
  "c3 - - - - - - -"
);

export const THEMES: Record<ThemeId, Theme> = {
  guilis: {
    id: "guilis",
    bpm: 84,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "c3",
    voices: [
      { inst: "pluck", pat: GUILIS_LEAD, core: true },
      { inst: "bass", pat: GUILIS_BASS, gain: 0.9 },
      { inst: "pad", pat: GUILIS_PAD, gain: 0.8 },
      { inst: "perc", pat: ". . h . . . h .", gain: 0.5 }
    ]
  },
  dodo: {
    id: "dodo",
    bpm: 72,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "d3",
    voices: [
      { inst: "bell", pat: DODO_LEAD, core: true },
      { inst: "arp", pat: DODO_ARP, gain: 0.5 },
      { inst: "pad", pat: DODO_PAD, gain: 0.6 },
      { inst: "bass", pat: DODO_BASS, gain: 0.7 }
    ]
  },
  normandie: {
    id: "normandie",
    bpm: 150,
    stepsPerBar: 6,
    bars: 8,
    loop: true,
    combatRoot: "a2",
    voices: [
      { inst: "reed", pat: NORMANDIE_LEAD, core: true },
      { inst: "bass", pat: NORMANDIE_BASS },
      { inst: "pluck", pat: NORMANDIE_STAB, gain: 0.8 }
    ]
  },
  luxembourg: {
    id: "luxembourg",
    bpm: 66,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "d3",
    voices: [
      { inst: "bell", pat: LUX_LEAD, core: true },
      { inst: "pad", pat: LUX_PAD },
      { inst: "bass", pat: LUX_BASS, gain: 0.8 }
    ]
  },
  dlr: {
    id: "dlr",
    bpm: 126,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "e3",
    voices: [
      { inst: "chip", pat: DLR_LEAD, core: true, gain: 1.1 },
      { inst: "chip", pat: DLR_ARP, gain: 0.45 },
      { inst: "bass", pat: DLR_BASS, gain: 0.9 },
      { inst: "perc", pat: "k h . h s h . h", gain: 0.6 }
    ]
  },
  audun: {
    id: "audun",
    bpm: 76,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "d3",
    voices: [
      { inst: "reed", pat: AUDUN_LEAD, core: true, gain: 0.9 },
      { inst: "bell", pat: AUDUN_BELL, gain: 0.8 },
      { inst: "pad", pat: AUDUN_PAD },
      { inst: "bass", pat: AUDUN_BASS, gain: 0.9 },
      { inst: "perc", pat: "k . . . . . h .", gain: 0.45 }
    ]
  },
  soller: {
    id: "soller",
    bpm: 100,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "a2",
    voices: [
      { inst: "guitar", pat: SOLLER_LEAD, core: true, gain: 0.8 },
      { inst: "bass", pat: SOLLER_BASS, gain: 0.8 },
      { inst: "guitar", pat: SOLLER_STAB, gain: 0.35 },
      { inst: "perc", pat: ". . . h . h . h", gain: 0.5 }
    ]
  },
  moselle: {
    id: "moselle",
    bpm: 88,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "c3",
    voices: [
      { inst: "pluck", pat: GUILIS_LEAD, core: true },
      { inst: "reed", pat: GUILIS_LEAD, gain: 0.55, transpose: -12 },
      { inst: "arp", pat: MOSELLE_ARP, gain: 0.6 },
      { inst: "bass", pat: GUILIS_BASS, gain: 0.9 },
      { inst: "pad", pat: GUILIS_PAD, gain: 0.7 },
      { inst: "perc", pat: "k . h . s . h .", gain: 0.45 }
    ]
  },
  // Écran titre : la mélodie des Guilis, plus lente, aux cloches, sans percussions (nuit calme)
  titre: {
    id: "titre",
    bpm: 60,
    stepsPerBar: 8,
    bars: 8,
    loop: true,
    combatRoot: "c3",
    voices: [
      { inst: "bell", pat: GUILIS_LEAD, core: true, gain: 0.9 },
      { inst: "pad", pat: GUILIS_PAD, gain: 0.8 },
      { inst: "bass", pat: GUILIS_BASS, gain: 0.7 }
    ]
  },
  fin: {
    id: "fin",
    bpm: 76,
    stepsPerBar: 8,
    bars: 8,
    loop: false,
    combatRoot: "c3",
    voices: [
      { inst: "pluck", pat: FIN_LEAD, core: true },
      { inst: "bell", pat: FIN_BELL, gain: 0.6 },
      { inst: "pad", pat: FIN_PAD, gain: 0.6 },
      { inst: "bass", pat: FIN_BASS, gain: 0.8 }
    ]
  }
};

/** Couche de combat, rejouée sur la grille du thème : R = fondamentale, F = quinte. */
export const COMBAT_PATTERNS: Record<number, { bass: string; perc: string }> = {
  8: { bass: "R . R . R R . F", perc: "k h s h k k s h" },
  6: { bass: "R . R . R F", perc: "k h s h s h" }
};
