/**
 * Séquenceur de la musique : planifie les notes un peu à l'avance sur l'horloge
 * audio (jamais dans la boucle de rendu), enchaîne les thèmes en fondu, ajoute
 * la couche de combat et ralentit pour la sieste. Fonctionne aussi sur un
 * `OfflineAudioContext` (rendu déterministe pour les tests).
 */

import { noteFreq, playNote, playPerc, type Instrument } from "./synth";
import { COMBAT_PATTERNS, THEMES, type Theme, type ThemeId, type Voice } from "./themes";

/** Fondu enchaîné entre deux thèmes (s). */
const CROSSFADE = 1.2;
/** Les notes sont planifiées jusqu'à cette avance (s). */
export const LOOKAHEAD = 0.35;
/** La couche de combat reste encore ce temps (s) après la dernière menace. */
const COMBAT_TAIL = 2.5;
/** Coupure du filtre passe-bas (Hz) : plein air, intérieur, sieste. */
const CUTOFF_OPEN = 18000;
const CUTOFF_INTERIOR = 1400;
const CUTOFF_SLEEP = 450;
const SLEEP_TEMPO = 0.6;

interface StepEvent {
  /** Fréquences de l'accord ; vide pour une percussion. */
  freqs: number[];
  hit: string;
  /** Durée en pas. */
  len: number;
}

interface ParsedVoice {
  inst: Instrument;
  gain: number;
  core: boolean;
  /** Un évènement (ou null) par pas du thème entier. */
  events: (StepEvent | null)[];
}

interface ParsedTheme {
  theme: Theme;
  totalSteps: number;
  voices: ParsedVoice[];
  combat: ParsedVoice[];
}

interface Playing {
  parsed: ParsedTheme;
  bus: GainNode;
  /** Prochain pas à planifier (compte absolu, la boucle se fait par modulo). */
  step: number;
  /** Instant de ce prochain pas. */
  time: number;
  finished: boolean;
}

/** Transforme un motif en jetons, en vérifiant la longueur ; `errors` reçoit les anomalies. */
function parseVoice(id: string, voice: Voice, totalSteps: number, errors: string[]): ParsedVoice {
  const tokens = voice.pat.split(/\s+/).filter((t) => t && t !== "|");
  const events: (StepEvent | null)[] = [];
  const perc = voice.inst === "perc";
  const shift = voice.transpose ?? 0;
  let last: StepEvent | null = null;
  if (tokens.length === 0 || totalSteps % tokens.length !== 0) {
    errors.push(`${id}: ${tokens.length} jetons pour ${totalSteps} pas`);
  }
  for (const t of tokens) {
    if (t === ".") {
      events.push(null);
      last = null;
    } else if (t === "-") {
      if (last) last.len++;
      else errors.push(`${id}: « - » sans note à prolonger`);
      events.push(null);
    } else if (perc) {
      if (!/^[ksh]$/.test(t)) errors.push(`${id}: percussion inconnue « ${t} »`);
      last = { freqs: [], hit: t, len: 1 };
      events.push(last);
    } else {
      const freqs = t.split("+").map((n) => noteFreq(n) * Math.pow(2, shift / 12));
      if (freqs.some((f) => !Number.isFinite(f))) errors.push(`${id}: note invalide « ${t} »`);
      last = { freqs, hit: "", len: 1 };
      events.push(last);
    }
  }
  // Répétition du motif sur tout le thème
  const base = events.slice();
  while (base.length > 0 && events.length < totalSteps) {
    for (const e of base) {
      events.push(e ? { ...e } : null);
      if (events.length >= totalSteps) break;
    }
  }
  return { inst: voice.inst, gain: voice.gain ?? 1, core: voice.core === true, events };
}

const parsedCache = new Map<ThemeId, ParsedTheme>();

function parseTheme(id: ThemeId, errors: string[] = []): ParsedTheme {
  const hit = parsedCache.get(id);
  if (hit) return hit;
  const theme = THEMES[id];
  const totalSteps = theme.stepsPerBar * theme.bars;
  // Chaque mesure compte `stepsPerBar` jetons (les motifs sont écrits mesure par mesure)
  for (const v of theme.voices) {
    for (const bar of v.pat.split("|")) {
      const n = bar.split(/\s+/).filter(Boolean).length;
      if (n % theme.stepsPerBar !== 0) {
        errors.push(`${id}: mesure de ${n} jetons (attendu ${theme.stepsPerBar}) : « ${bar.trim()} »`);
      }
    }
  }
  const voices = theme.voices.map((v, i) => parseVoice(`${id}#${i}`, v, totalSteps, errors));

  // Couche de combat : basse tendue sur la fondamentale + percussions appuyées
  const pattern = COMBAT_PATTERNS[theme.stepsPerBar];
  const combat: ParsedVoice[] = [];
  if (pattern) {
    const fifth = noteFreq(theme.combatRoot) * Math.pow(2, 7 / 12);
    const tokens = pattern.bass.split(" ");
    // On pose la fondamentale partout, puis la quinte aux pas marqués F
    const bassPat = tokens.map((t) => (t === "R" || t === "F" ? theme.combatRoot : t)).join(" ");
    const bass = parseVoice(`${id}#combat`, { inst: "growl", pat: bassPat }, totalSteps, errors);
    tokens.forEach((t, i) => {
      if (t !== "F") return;
      for (let s = i; s < totalSteps; s += tokens.length) {
        const e = bass.events[s];
        if (e) e.freqs = [fifth];
      }
    });
    combat.push(bass);
    combat.push(parseVoice(`${id}#combat-perc`, { inst: "perc", pat: pattern.perc }, totalSteps, errors));
  }
  const parsed = { theme, totalSteps, voices, combat };
  if (errors.length === 0) parsedCache.set(id, parsed);
  return parsed;
}

/** Contrôle statique de tous les thèmes : liste des anomalies (vide si tout va bien). */
export function validateThemes(): string[] {
  const errors: string[] = [];
  (Object.keys(THEMES) as ThemeId[]).forEach((id) => {
    parsedCache.delete(id);
    parseTheme(id, errors);
  });
  return errors;
}

export class MusicEngine {
  private readonly filter: BiquadFilterNode;
  private readonly combatBus: GainNode;
  private current: Playing | null = null;
  private retiring: { bus: GainNode; until: number }[] = [];
  private interior = false;
  private sleeping = false;
  private combatUntil = -1;
  private tempoScale = 1;
  /** Son coupé : la grille avance, mais aucune note n'est créée (pas de synthèse inutile). */
  private muted = false;

  constructor(private readonly ctx: BaseAudioContext, out: AudioNode) {
    this.filter = ctx.createBiquadFilter();
    this.filter.type = "lowpass";
    this.filter.frequency.value = CUTOFF_OPEN;
    this.filter.Q.value = 0.6;
    this.filter.connect(out);
    this.combatBus = ctx.createGain();
    this.combatBus.gain.value = 0;
    this.combatBus.connect(this.filter);
  }

  /** Thème courant (null : silence). */
  get theme(): ThemeId | null {
    return this.current?.parsed.theme.id ?? null;
  }

  /** Change de thème en fondu ; le même thème n'est jamais relancé. `startAt` : instant de départ (s). */
  setTheme(id: ThemeId | null, startAt = this.ctx.currentTime + 0.05): void {
    if (id === this.theme) return;
    const now = this.ctx.currentTime;
    if (this.current) {
      const old = this.current;
      old.bus.gain.cancelScheduledValues(now);
      old.bus.gain.setValueAtTime(old.bus.gain.value, now);
      old.bus.gain.linearRampToValueAtTime(0, now + CROSSFADE);
      this.retiring.push({ bus: old.bus, until: now + CROSSFADE + 0.1 });
      this.current = null;
    }
    if (id === null) return;
    const bus = this.ctx.createGain();
    bus.gain.setValueAtTime(0, now);
    bus.gain.linearRampToValueAtTime(1, now + CROSSFADE);
    bus.connect(this.filter);
    this.current = { parsed: parseTheme(id), bus, step: 0, time: Math.max(startAt, now), finished: false };
  }

  setMuted(on: boolean): void {
    this.muted = on;
  }

  setInterior(on: boolean): void {
    if (on === this.interior) return;
    this.interior = on;
    this.applyFilter();
  }

  setSleeping(on: boolean): void {
    if (on === this.sleeping) return;
    this.sleeping = on;
    this.applyFilter();
  }

  /** À appeler tant que la menace est là : la couche de combat entre tout de suite, sort `COMBAT_TAIL` s après la dernière fois. */
  setCombat(on: boolean): void {
    if (on) this.combatUntil = this.ctx.currentTime + COMBAT_TAIL;
  }

  private applyFilter(): void {
    const now = this.ctx.currentTime;
    const target = this.sleeping ? CUTOFF_SLEEP : this.interior ? CUTOFF_INTERIOR : CUTOFF_OPEN;
    this.filter.frequency.setTargetAtTime(target, now, 0.35);
  }

  /** À appeler régulièrement : planifie les notes jusqu'à `now + LOOKAHEAD`. */
  advance(): void {
    const now = this.ctx.currentTime;
    this.tempoScale += ((this.sleeping ? SLEEP_TEMPO : 1) - this.tempoScale) * 0.06;

    for (let i = this.retiring.length - 1; i >= 0; i--) {
      if (now >= this.retiring[i].until) {
        this.retiring[i].bus.disconnect();
        this.retiring.splice(i, 1);
      }
    }

    this.setCombatLayer(now < this.combatUntil);

    const p = this.current;
    if (!p || p.finished) return;
    const until = now + LOOKAHEAD;
    const { theme, totalSteps } = p.parsed;
    while (p.time < until) {
      if (p.step >= totalSteps) {
        if (!theme.loop) {
          p.finished = true;
          return;
        }
      }
      const idx = p.step % totalSteps;
      const stepDur = 60 / (theme.bpm * 2) / this.tempoScale;
      // Un pas déjà dépassé (onglet gelé) est abandonné plutôt que joué en rafale
      if (p.time >= now - 0.02 && !this.muted) {
        try {
          this.playStep(p.parsed.voices, idx, p.time, stepDur, p.bus, true);
          if (this.combatActive) this.playStep(p.parsed.combat, idx, p.time, stepDur, this.combatBus, false);
        } catch {
          // Une note invalide est sautée : le pas avance quand même
        }
      }
      p.time += stepDur;
      p.step++;
    }
  }

  private combatActive = false;
  private setCombatLayer(on: boolean): void {
    if (on === this.combatActive) return;
    this.combatActive = on;
    this.combatBus.gain.setTargetAtTime(on ? 1 : 0, this.ctx.currentTime, 0.35);
  }

  private playStep(voices: ParsedVoice[], idx: number, t: number, stepDur: number, out: AudioNode, themed: boolean): void {
    for (const v of voices) {
      if (themed && this.interior && !v.core) continue;
      const e = v.events[idx];
      if (!e) continue;
      if (v.inst === "perc") {
        playPerc(this.ctx, out, e.hit, t, v.gain);
        continue;
      }
      const dur = e.len * stepDur;
      // Accord : chaque note à volume réduit pour garder la même puissance
      const vel = v.gain / Math.sqrt(e.freqs.length);
      for (const f of e.freqs) playNote(this.ctx, out, v.inst, f, t, dur, vel);
    }
  }

  /** Coupe tout (fin de partie du moteur, ou test). */
  dispose(): void {
    this.filter.disconnect();
  }
}
