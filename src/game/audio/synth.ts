/**
 * Instruments de la musique : tout est synthétisé (oscillateurs et bruit),
 * jamais chargé depuis un fichier. Chaque note crée quelques nœuds jetables,
 * planifiés à l'avance par le séquenceur : rien ne tourne dans la boucle de rendu.
 */

export type Instrument =
  | "pluck" // ukulélé : triangle pincé
  | "bell" // carillon : sinus + partiels inharmoniques, longue résonance
  | "arp" // arpège doux (sinus)
  | "pad" // nappe : deux dents de scie filtrées, attaque lente
  | "reed" // accordéon : dents de scie désaccordées, vibrato léger
  | "bass" // basse ronde
  | "chip" // carré court, façon puce sonore
  | "guitar" // guitare : dent de scie dont le filtre se ferme
  | "growl" // basse tendue de la couche de combat
  | "perc"; // k (grosse caisse), s (caisse claire), h (charleston)

/** Fréquence (Hz) d'un nom de note : `c4`, `f#3`, `bb2`. NaN si le nom est invalide. */
export function noteFreq(name: string): number {
  const m = /^([a-g])(#|b)?(\d)$/.exec(name);
  if (!m) return NaN;
  const base: Record<string, number> = { c: 0, d: 2, e: 4, f: 5, g: 7, a: 9, b: 11 };
  const semi = base[m[1]] + (m[2] === "#" ? 1 : m[2] === "b" ? -1 : 0);
  const midi = 12 * (Number(m[3]) + 1) + semi;
  return 440 * Math.pow(2, (midi - 69) / 12);
}

/** Un bruit blanc d'une seconde, partagé par toutes les percussions. */
const noiseCache = new WeakMap<BaseAudioContext, AudioBuffer>();
export function noiseBuffer(ctx: BaseAudioContext): AudioBuffer {
  let buf = noiseCache.get(ctx);
  if (!buf) {
    buf = ctx.createBuffer(1, ctx.sampleRate, ctx.sampleRate);
    const data = buf.getChannelData(0);
    // Générateur congruentiel : déterministe, donc rendu hors ligne reproductible
    let seed = 12345;
    for (let i = 0; i < data.length; i++) {
      seed = (seed * 1664525 + 1013904223) >>> 0;
      data[i] = (seed / 0x80000000) - 1;
    }
    noiseCache.set(ctx, buf);
  }
  return buf;
}

export function osc(ctx: BaseAudioContext, type: OscillatorType, freq: number, t: number, end: number, detune = 0): OscillatorNode {
  const o = ctx.createOscillator();
  o.type = type;
  o.frequency.value = freq;
  if (detune) o.detune.value = detune;
  o.start(t);
  o.stop(end);
  return o;
}

export function gainNode(ctx: BaseAudioContext, out: AudioNode): GainNode {
  const g = ctx.createGain();
  g.connect(out);
  return g;
}

/** Attaque courte puis décroissance exponentielle (instruments pincés ou frappés). */
export function pluckEnv(g: AudioParam, t: number, peak: number, decay: number): number {
  g.setValueAtTime(0.0001, t);
  g.exponentialRampToValueAtTime(peak, t + 0.006);
  g.exponentialRampToValueAtTime(0.0001, t + decay);
  return t + decay + 0.02;
}

/** Attaque, tenue pendant la durée de la note, relâchement (instruments tenus). */
function heldEnv(g: AudioParam, t: number, dur: number, peak: number, attack: number, release: number): number {
  const sustainEnd = Math.max(t + attack, t + dur);
  g.setValueAtTime(0, t);
  g.linearRampToValueAtTime(peak, t + attack);
  g.setValueAtTime(peak, sustainEnd);
  g.linearRampToValueAtTime(0, sustainEnd + release);
  return sustainEnd + release + 0.02;
}

export function filterNode(ctx: BaseAudioContext, type: BiquadFilterType, freq: number, q = 0.7): BiquadFilterNode {
  const f = ctx.createBiquadFilter();
  f.type = type;
  f.frequency.value = freq;
  f.Q.value = q;
  return f;
}

/** Joue une note. `dur` en secondes, `vel` entre 0 et 1. */
export function playNote(ctx: BaseAudioContext, out: AudioNode, inst: Instrument, freq: number, t: number, dur: number, vel: number): void {
  switch (inst) {
    case "pluck": {
      const g = gainNode(ctx, out);
      const end = pluckEnv(g.gain, t, vel * 0.5, Math.min(1.3, dur * 0.8 + 0.28));
      osc(ctx, "triangle", freq, t, end).connect(g);
      const h = gainNode(ctx, g);
      h.gain.value = 0.35;
      osc(ctx, "sine", freq * 2, t, end).connect(h);
      break;
    }
    case "bell": {
      const g = gainNode(ctx, out);
      const decay = Math.min(2.6, dur + 1.1);
      const end = pluckEnv(g.gain, t, vel * 0.42, decay);
      osc(ctx, "sine", freq, t, end).connect(g);
      const p1 = gainNode(ctx, g);
      p1.gain.value = 0.28;
      osc(ctx, "sine", freq * 2.76, t, end).connect(p1);
      const p2 = gainNode(ctx, g);
      p2.gain.value = 0.12;
      osc(ctx, "sine", freq * 5.4, t, end).connect(p2);
      break;
    }
    case "arp": {
      const g = gainNode(ctx, out);
      const end = pluckEnv(g.gain, t, vel * 0.4, 0.55);
      osc(ctx, "sine", freq, t, end).connect(g);
      const h = gainNode(ctx, g);
      h.gain.value = 0.3;
      osc(ctx, "triangle", freq * 2, t, end).connect(h);
      break;
    }
    case "pad": {
      const f = filterNode(ctx, "lowpass", 950);
      const g = gainNode(ctx, out);
      f.connect(g);
      const end = heldEnv(g.gain, t, dur, vel * 0.16, 0.45, 0.7);
      osc(ctx, "sawtooth", freq, t, end, -7).connect(f);
      osc(ctx, "sawtooth", freq, t, end, 7).connect(f);
      break;
    }
    case "reed": {
      const f = filterNode(ctx, "lowpass", 2400, 1.2);
      const g = gainNode(ctx, out);
      f.connect(g);
      const end = heldEnv(g.gain, t, dur, vel * 0.2, 0.03, 0.09);
      const a = osc(ctx, "sawtooth", freq, t, end, -12);
      const b = osc(ctx, "sawtooth", freq, t, end, 12);
      a.connect(f);
      b.connect(f);
      // Vibrato lent de soufflet
      const lfo = osc(ctx, "sine", 5.2, t, end);
      const depth = ctx.createGain();
      depth.gain.value = 9;
      lfo.connect(depth);
      depth.connect(a.detune);
      depth.connect(b.detune);
      break;
    }
    case "bass": {
      const g = gainNode(ctx, out);
      const end = heldEnv(g.gain, t, dur, vel * 0.55, 0.012, 0.1);
      osc(ctx, "triangle", freq, t, end).connect(g);
      const h = gainNode(ctx, g);
      h.gain.value = 0.5;
      osc(ctx, "sine", freq, t, end).connect(h);
      break;
    }
    case "chip": {
      const g = gainNode(ctx, out);
      const end = pluckEnv(g.gain, t, vel * 0.2, Math.min(0.4, dur * 0.7 + 0.1));
      osc(ctx, "square", freq, t, end).connect(g);
      break;
    }
    case "guitar": {
      const f = filterNode(ctx, "lowpass", 3400, 1.5);
      f.frequency.setValueAtTime(3400, t);
      f.frequency.exponentialRampToValueAtTime(700, t + 0.3);
      const g = gainNode(ctx, out);
      f.connect(g);
      const end = pluckEnv(g.gain, t, vel * 0.34, Math.min(1.1, dur * 0.8 + 0.3));
      osc(ctx, "sawtooth", freq, t, end).connect(f);
      break;
    }
    case "growl": {
      const f = filterNode(ctx, "lowpass", 620, 2);
      const g = gainNode(ctx, out);
      f.connect(g);
      const end = heldEnv(g.gain, t, dur * 0.8, vel * 0.4, 0.008, 0.07);
      osc(ctx, "sawtooth", freq, t, end).connect(f);
      osc(ctx, "square", freq / 2, t, end).connect(f);
      break;
    }
    case "perc":
      break; // voir playPerc
  }
}

/** Percussion : `k` grosse caisse, `s` caisse claire, `h` charleston. */
export function playPerc(ctx: BaseAudioContext, out: AudioNode, hit: string, t: number, vel: number): void {
  if (hit === "k") {
    const g = gainNode(ctx, out);
    const o = ctx.createOscillator();
    o.type = "sine";
    o.frequency.setValueAtTime(150, t);
    o.frequency.exponentialRampToValueAtTime(42, t + 0.13);
    const end = pluckEnv(g.gain, t, vel * 0.75, 0.2);
    o.connect(g);
    o.start(t);
    o.stop(end);
  } else {
    const snare = hit === "s";
    const src = ctx.createBufferSource();
    src.buffer = noiseBuffer(ctx);
    const f = filterNode(ctx, "highpass", snare ? 1600 : 7000);
    const g = gainNode(ctx, out);
    const end = pluckEnv(g.gain, t, vel * (snare ? 0.4 : 0.18), snare ? 0.14 : 0.045);
    src.connect(f);
    f.connect(g);
    src.start(t);
    src.stop(end);
    if (snare) {
      const body = gainNode(ctx, out);
      pluckEnv(body.gain, t, vel * 0.25, 0.1);
      osc(ctx, "triangle", 190, t, end).connect(body);
    }
  }
}
