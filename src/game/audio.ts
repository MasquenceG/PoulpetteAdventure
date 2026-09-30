/**
 * Sons placeholder (bips WebAudio, aucun asset) et vibrations tactiles.
 * Tout est optionnel et silencieux en cas d'échec : le jeu reste jouable
 * sans audio ni vibreur, et 100 % hors ligne.
 */

export type SoundId =
  | "hit"
  | "kill"
  | "pop"
  | "hurt"
  | "pickup"
  | "levelUp"
  | "quest"
  | "dash"
  | "dialogue"
  | "ui"
  | "portal"
  | "travel"
  | "upgrade"
  | "sleep"
  | "defeat"
  | "sad";

interface Beep {
  /** Fréquences successives (Hz). */
  notes: number[];
  /** Durée de chaque note (s). */
  duration: number;
  type: OscillatorType;
  gain: number;
}

const BEEPS: Record<SoundId, Beep> = {
  hit: { notes: [220], duration: 0.04, type: "square", gain: 0.1 },
  kill: { notes: [440, 660], duration: 0.06, type: "triangle", gain: 0.1 },
  pop: { notes: [900], duration: 0.025, type: "sine", gain: 0.06 },
  hurt: { notes: [140], duration: 0.12, type: "sawtooth", gain: 0.12 },
  pickup: { notes: [660], duration: 0.05, type: "triangle", gain: 0.07 },
  levelUp: { notes: [523, 659, 784], duration: 0.09, type: "triangle", gain: 0.12 },
  quest: { notes: [659, 880], duration: 0.11, type: "triangle", gain: 0.12 },
  dash: { notes: [300, 700], duration: 0.06, type: "sine", gain: 0.08 },
  dialogue: { notes: [500], duration: 0.018, type: "square", gain: 0.04 },
  ui: { notes: [400, 300], duration: 0.025, type: "square", gain: 0.05 },
  portal: { notes: [300, 200], duration: 0.1, type: "sine", gain: 0.08 },
  travel: { notes: [392, 523, 659], duration: 0.12, type: "sine", gain: 0.1 },
  upgrade: { notes: [392, 523, 659], duration: 0.13, type: "triangle", gain: 0.14 },
  sleep: { notes: [500, 350], duration: 0.15, type: "sine", gain: 0.06 },
  defeat: { notes: [300, 120], duration: 0.25, type: "sawtooth", gain: 0.12 },
  // Bip triste : le Kehrbot « se met en veille » (trois notes qui retombent)
  sad: { notes: [440, 370, 294], duration: 0.14, type: "sine", gain: 0.1 }
};

/**
 * Vibrations (ms ou motif). Volontairement absentes des événements fréquents
 * (ramassage, coup porté, interface) pour ne pas fatiguer le joueur.
 */
const VIBRATIONS: Partial<Record<SoundId, number | number[]>> = {
  hurt: 35,
  kill: 20,
  dash: 15,
  levelUp: [30, 50, 30],
  upgrade: [60, 60, 120],
  defeat: 180
};

/** Une vibration au maximum toutes les 250 ms. */
const VIBRATION_THROTTLE_MS = 250;

export class Audio {
  private ctx: AudioContext | null = null;
  /** Coupe tous les bips (réglage du joueur). */
  muted = false;
  /** Autorise les vibrations (réglage du joueur). */
  vibrationEnabled = true;
  private lastVibration = 0;
  /** Chrome refuse le vibreur tant que le joueur n'a pas touché l'écran. */
  private gestureDone = false;

  /** À appeler sur le premier geste utilisateur (politique navigateur). */
  unlock(): void {
    this.gestureDone = true;
    if (this.ctx) {
      if (this.ctx.state === "suspended") void this.ctx.resume();
      return;
    }
    try {
      const Ctor = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
      if (Ctor) this.ctx = new Ctor();
    } catch {
      this.ctx = null; // pas d'audio disponible : on continue sans
    }
  }

  play(id: SoundId): void {
    this.vibrate(id);
    if (this.muted || !this.ctx || this.ctx.state !== "running") return;
    const beep = BEEPS[id];
    try {
      const now = this.ctx.currentTime;
      for (let i = 0; i < beep.notes.length; i++) {
        const osc = this.ctx.createOscillator();
        const gain = this.ctx.createGain();
        osc.type = beep.type;
        osc.frequency.value = beep.notes[i];
        const start = now + i * beep.duration;
        const end = start + beep.duration;
        // Enveloppe courte pour éviter les clics
        gain.gain.setValueAtTime(0, start);
        gain.gain.linearRampToValueAtTime(beep.gain, start + 0.005);
        gain.gain.exponentialRampToValueAtTime(0.0001, end);
        osc.connect(gain).connect(this.ctx.destination);
        osc.start(start);
        osc.stop(end);
      }
    } catch {
      // Audio indisponible : silencieux, jamais bloquant.
    }
  }

  private vibrate(id: SoundId): void {
    const pattern = VIBRATIONS[id];
    if (!pattern || !this.vibrationEnabled || !this.gestureDone) return;
    const now = performance.now();
    if (now - this.lastVibration < VIBRATION_THROTTLE_MS) return;
    this.lastVibration = now;
    try {
      navigator.vibrate?.(pattern);
    } catch {
      // Vibreur absent ou refusé : sans importance.
    }
  }
}
