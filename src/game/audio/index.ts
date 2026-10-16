/**
 * Audio du jeu : musique (séquenceur WebAudio, un thème par carte), effets de
 * combat et d'interface, vibrations tactiles. Tout est synthétisé, aucun
 * fichier audio. Optionnel et silencieux en cas d'échec : le jeu reste
 * jouable sans audio ni vibreur, et 100 % hors ligne.
 */

import { MusicEngine } from "./MusicEngine";
import { COMBAT_SFX, playCombatSfx, type CombatSfx } from "./sfx";
import type { MusicScene } from "./scenes";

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
  | "sad"
  | "charge";

interface Beep {
  /** Fréquences successives (Hz). */
  notes: number[];
  /** Durée de chaque note (s). */
  duration: number;
  type: OscillatorType;
  gain: number;
}

/** Bips simples. Les effets de combat (`COMBAT_SFX`) ont leur propre synthèse (sfx.ts). */
const BEEPS: Partial<Record<SoundId, Beep>> = {
  pickup: { notes: [660], duration: 0.05, type: "triangle", gain: 0.07 },
  levelUp: { notes: [523, 659, 784], duration: 0.09, type: "triangle", gain: 0.12 },
  quest: { notes: [659, 880], duration: 0.11, type: "triangle", gain: 0.12 },
  dialogue: { notes: [500], duration: 0.018, type: "square", gain: 0.04 },
  ui: { notes: [400, 300], duration: 0.025, type: "square", gain: 0.05 },
  portal: { notes: [300, 200], duration: 0.1, type: "sine", gain: 0.08 },
  travel: { notes: [392, 523, 659], duration: 0.12, type: "sine", gain: 0.1 },
  upgrade: { notes: [392, 523, 659], duration: 0.13, type: "triangle", gain: 0.14 },
  sleep: { notes: [500, 350], duration: 0.15, type: "sine", gain: 0.06 },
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
/** Le séquenceur est réveillé toutes les 60 ms, indépendamment de l'affichage. */
const SCHEDULER_MS = 60;
/** Volume de la musique par rapport aux effets. */
const MUSIC_VOLUME = 0.35;

export class Audio {
  private ctx: AudioContext | null = null;
  private master: GainNode | null = null;
  private music: MusicEngine | null = null;
  private timer = 0;
  private _muted = false;
  /** Autorise les vibrations (réglage du joueur). */
  vibrationEnabled = true;
  private lastVibration = 0;
  /** Chrome refuse le vibreur tant que le joueur n'a pas touché l'écran. */
  private gestureDone = false;
  /** Ce qui doit jouer : retenu tant que le contexte audio n'existe pas encore. */
  private scene: MusicScene = { theme: null, interior: false };
  private sleeping = false;
  /** Onglet en arrière-plan : le contexte reste suspendu. */
  private hidden = false;

  /** Coupe tout le son, musique comprise (réglage du joueur). */
  get muted(): boolean {
    return this._muted;
  }
  set muted(on: boolean) {
    this._muted = on;
    this.music?.setMuted(on);
    this.applyMaster();
  }

  /** Le contexte audio tourne (le déverrouillage a réussi). */
  get running(): boolean {
    return this.ctx?.state === "running";
  }

  /** À appeler sur le premier geste utilisateur (politique navigateur). */
  unlock(): void {
    this.gestureDone = true;
    if (this.ctx) {
      this.resumeIfVisible();
      return;
    }
    try {
      const Ctor = window.AudioContext ?? (window as unknown as { webkitAudioContext?: typeof AudioContext }).webkitAudioContext;
      if (!Ctor) return;
      const ctx = new Ctor();
      this.ctx = ctx;
      this.master = ctx.createGain();
      // Limiteur doux : musique et effets superposés ne saturent jamais le haut-parleur
      const limiter = ctx.createDynamicsCompressor();
      limiter.threshold.value = -12;
      limiter.knee.value = 10;
      limiter.ratio.value = 8;
      this.master.connect(limiter);
      limiter.connect(ctx.destination);
      const musicBus = ctx.createGain();
      musicBus.gain.value = MUSIC_VOLUME;
      musicBus.connect(this.master);
      this.music = new MusicEngine(ctx, musicBus);
      this.music.setMuted(this._muted);
      this.applyMaster();
      this.music.setInterior(this.scene.interior);
      this.music.setSleeping(this.sleeping);
      this.music.setTheme(this.scene.theme);
      this.timer = window.setInterval(() => {
        try {
          this.music?.advance();
        } catch {
          // Une note défectueuse ne doit jamais geler le séquenceur ni inonder la console
        }
      }, SCHEDULER_MS);
      this.resumeIfVisible();
    } catch {
      this.ctx = null; // pas d'audio disponible : on continue sans
    }
  }

  /** Change la musique (carte, écran de fin) : fondu enchaîné, sans relancer le même thème. */
  setScene(scene: MusicScene): void {
    this.scene = scene;
    if (!this.music) return;
    this.music.setInterior(scene.interior);
    this.music.setTheme(scene.theme);
  }

  /** À appeler à chaque tick : la couche de combat entre aussitôt, sort 2,5 s après la dernière menace. */
  setCombat(on: boolean): void {
    if (on) this.music?.setCombat(true);
  }

  /** La sieste filtre et ralentit la musique. */
  setSleeping(on: boolean): void {
    if (on === this.sleeping) return;
    this.sleeping = on;
    this.music?.setSleeping(on);
  }

  /** Onglet masqué : on suspend le contexte (plus de musique, plus de batterie consommée). */
  setHidden(hidden: boolean): void {
    this.hidden = hidden;
    if (!this.ctx) return;
    if (hidden) void this.ctx.suspend();
    else this.resumeIfVisible();
  }

  private resumeIfVisible(): void {
    if (this.ctx && !this.hidden && this.ctx.state === "suspended") void this.ctx.resume();
  }

  private applyMaster(): void {
    if (this.master && this.ctx) this.master.gain.setTargetAtTime(this._muted ? 0 : 1, this.ctx.currentTime, 0.05);
  }

  play(id: SoundId): void {
    this.vibrate(id);
    if (this._muted || !this.ctx || !this.master || this.ctx.state !== "running") return;
    try {
      if (COMBAT_SFX.has(id)) {
        playCombatSfx(this.ctx, this.master, id as CombatSfx);
        return;
      }
      const beep = BEEPS[id];
      if (!beep) return;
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
        osc.connect(gain).connect(this.master);
        osc.start(start);
        osc.stop(end);
      }
    } catch {
      // Audio indisponible : silencieux, jamais bloquant.
    }
  }

  /** Arrête le séquenceur (page /debug, tests). */
  dispose(): void {
    window.clearInterval(this.timer);
    this.music?.dispose();
    void this.ctx?.close();
    this.ctx = null;
    this.music = null;
    this.master = null;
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
