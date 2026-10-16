/**
 * Effets de combat : un peu plus que des bips (bruit filtré, glissandi),
 * toujours synthétisés. Les autres sons restent de simples bips (voir index.ts).
 */

import { filterNode, gainNode, noiseBuffer, osc, pluckEnv } from "./synth";

export type CombatSfx = "hit" | "kill" | "pop" | "hurt" | "dash" | "defeat" | "charge";

export const COMBAT_SFX: ReadonlySet<string> = new Set<CombatSfx>(["hit", "kill", "pop", "hurt", "dash", "defeat", "charge"]);

/** Souffle de bruit filtré, dont la coupure glisse de `from` à `to` Hz. */
function noise(ctx: BaseAudioContext, out: AudioNode, t: number, dur: number, peak: number, type: BiquadFilterType, from: number, to: number): void {
  const src = ctx.createBufferSource();
  src.buffer = noiseBuffer(ctx);
  const f = filterNode(ctx, type, from, 1.2);
  f.frequency.setValueAtTime(from, t);
  f.frequency.exponentialRampToValueAtTime(to, t + dur);
  const g = gainNode(ctx, out);
  const end = pluckEnv(g.gain, t, peak, dur);
  src.connect(f);
  f.connect(g);
  src.start(t);
  src.stop(end);
}

/** Oscillateur dont la hauteur glisse de `from` à `to` Hz. */
function slide(ctx: BaseAudioContext, out: AudioNode, t: number, dur: number, peak: number, type: OscillatorType, from: number, to: number): void {
  const g = gainNode(ctx, out);
  const end = pluckEnv(g.gain, t, peak, dur);
  const o = osc(ctx, type, from, t, end);
  o.frequency.setValueAtTime(from, t);
  o.frequency.exponentialRampToValueAtTime(to, t + dur);
  o.connect(g);
}

export function playCombatSfx(ctx: BaseAudioContext, out: AudioNode, id: CombatSfx): void {
  const t = ctx.currentTime;
  switch (id) {
    case "hit":
      noise(ctx, out, t, 0.07, 0.3, "highpass", 2600, 1800);
      slide(ctx, out, t, 0.08, 0.12, "square", 260, 110);
      break;
    case "kill":
      noise(ctx, out, t, 0.09, 0.3, "highpass", 2400, 1500);
      slide(ctx, out, t, 0.1, 0.12, "square", 240, 90);
      [392, 587, 784].forEach((f, i) => slide(ctx, out, t + 0.07 + i * 0.07, 0.12, 0.1, "triangle", f, f * 1.01));
      break;
    case "pop":
      slide(ctx, out, t, 0.06, 0.09, "sine", 700, 1500);
      break;
    case "hurt":
      slide(ctx, out, t, 0.2, 0.16, "sawtooth", 230, 80);
      noise(ctx, out, t, 0.12, 0.2, "lowpass", 900, 200);
      break;
    case "dash":
      noise(ctx, out, t, 0.2, 0.22, "bandpass", 500, 3200);
      break;
    case "defeat":
      slide(ctx, out, t, 0.55, 0.16, "sawtooth", 330, 70);
      slide(ctx, out, t + 0.1, 0.45, 0.08, "square", 220, 55);
      break;
    case "charge":
      // Le monstre se prépare : montée tendue, assez discrète pour ne pas couvrir la musique
      slide(ctx, out, t, 0.35, 0.07, "sawtooth", 180, 520);
      break;
  }
}
