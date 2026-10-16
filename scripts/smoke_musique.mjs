// Test de fumée de la musique et des effets de combat.
//  1. Partitions : chaque mesure de chaque thème compte le bon nombre de pas.
//  2. Rendu hors ligne (OfflineAudioContext) de chaque thème : ni silence, ni NaN,
//     ni saturation ; la couche de combat ajoute de l'énergie, la version intérieur
//     en retire ; le thème de fin se tait après sa dernière mesure.
//  3. Dans le jeu : la musique démarre au premier tap, un intérieur filtre à 1400 Hz,
//     un monstre à portée active la couche de combat, aucune erreur en console.
// Le test charge les modules TypeScript : il lui faut le serveur de dev de Vite.
// Depuis la racine (une seule ligne, tout dans le même conteneur) :
//   docker run --rm -v "${PWD}:/app" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npx tsc --noEmit || exit 1; npx vite --port 5173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 8; node scripts/smoke_musique.mjs"
import { chromium } from "playwright-core";

const BASE = "http://127.0.0.1:5173";
const erreurs = [];
let echecs = 0;
function verifie(ok, msg) {
  console.log(`${ok ? "OK  " : "FAIL"} ${msg}`);
  if (!ok) echecs++;
}

const b = await chromium.launch({ args: ["--autoplay-policy=no-user-gesture-required"] });

// ------------------------------------------------------------ 1 + 2 : hors ligne
{
  const p = await b.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  await p.goto(`${BASE}/debug.html`, { waitUntil: "domcontentloaded" });

  const res = await p.evaluate(async () => {
    const { MusicEngine, validateThemes } = await import("/src/game/audio/MusicEngine.ts");
    const { THEMES } = await import("/src/game/audio/themes.ts");
    const { MAP_MUSIC } = await import("/src/game/audio/scenes.ts");
    const SR = 44100;

    async function rend(id, seconds, opts = {}) {
      const ctx = new OfflineAudioContext(2, SR * seconds, SR);
      const eng = new MusicEngine(ctx, ctx.destination);
      eng.setInterior(!!opts.interior);
      eng.setTheme(id, 0);
      if (opts.combat) eng.setCombat(true);
      eng.advance();
      for (let t = 0.25; t < seconds; t += 0.25) {
        ctx.suspend(t).then(() => {
          if (opts.combat) eng.setCombat(true);
          eng.advance();
          ctx.resume();
        });
      }
      const buf = await ctx.startRendering();
      const d = buf.getChannelData(0);
      let peak = 0, sum = 0, nan = false;
      for (let i = 0; i < d.length; i++) {
        const v = d[i];
        if (!Number.isFinite(v)) { nan = true; break; }
        const a = Math.abs(v);
        if (a > peak) peak = a;
        sum += v * v;
      }
      const rmsOf = (from, to) => {
        let s = 0;
        const i0 = Math.floor(from * SR), i1 = Math.min(d.length, Math.floor(to * SR));
        for (let i = i0; i < i1; i++) s += d[i] * d[i];
        return Math.sqrt(s / Math.max(1, i1 - i0));
      };
      return { rms: Math.sqrt(sum / d.length), peak, nan, tail: rmsOf(seconds - 2, seconds), head: rmsOf(0, 6) };
    }

    const out = { erreurs: validateThemes(), themes: {}, cartes: Object.keys(MAP_MUSIC).length };
    for (const id of Object.keys(THEMES)) {
      const th = THEMES[id];
      const len = (th.bars * th.stepsPerBar * 60) / (th.bpm * 2);
      const normal = await rend(id, id === "fin" ? len + 6 : Math.min(len, 24));
      const court = await rend(id, 8);
      const combat = await rend(id, 8, { combat: true });
      const inte = await rend(id, 8, { interior: true });
      out.themes[id] = { len, normal, court: court.rms, combat: combat.rms, interieur: inte.rms, cPeak: combat.peak };
    }

    // Enchaînement de deux thèmes en fondu : pas d'exception, du son après la bascule
    const ctx = new OfflineAudioContext(2, SR * 10, SR);
    const eng = new MusicEngine(ctx, ctx.destination);
    eng.setTheme("guilis", 0);
    eng.advance();
    for (let t = 0.25; t < 10; t += 0.25) {
      ctx.suspend(t).then(() => {
        if (Math.abs(t - 4) < 0.01) eng.setTheme("dlr", t);
        eng.advance();
        ctx.resume();
      });
    }
    const buf = await ctx.startRendering();
    const d = buf.getChannelData(0);
    let s = 0;
    for (let i = SR * 6; i < SR * 10; i++) s += d[i] * d[i];
    out.fondu = Math.sqrt(s / (SR * 4));
    return out;
  });

  verifie(res.erreurs.length === 0, `partitions valides${res.erreurs.length ? " : " + res.erreurs.join(" ; ") : ""}`);
  verifie(res.cartes >= 34, `${res.cartes} cartes ont une musique`);
  for (const [id, t] of Object.entries(res.themes)) {
    const n = t.normal;
    console.log(`     ${id}: ${t.len.toFixed(1)} s, rms ${n.rms.toFixed(3)}, crête ${n.peak.toFixed(2)}, combat ${t.combat.toFixed(3)}, intérieur ${t.interieur.toFixed(3)}`);
    verifie(!n.nan, `${id} : aucun NaN`);
    verifie(n.rms > 0.01, `${id} : le thème sonne (rms ${n.rms.toFixed(3)})`);
    verifie(n.peak < 1.6, `${id} : crête raisonnable avant compresseur (${n.peak.toFixed(2)})`);
    if (id !== "fin") {
      verifie(t.combat > t.court * 1.05, `${id} : la couche de combat ajoute de l'énergie`);
      verifie(t.interieur < t.court * 0.9, `${id} : la version intérieur est plus dépouillée`);
    } else {
      verifie(n.tail < n.rms * 0.15, `fin : le thème se tait après la dernière mesure (fin ${n.tail.toFixed(4)})`);
    }
  }
  verifie(res.fondu > 0.01, `bascule guilis -> dlr en fondu (rms ${res.fondu.toFixed(3)})`);
  await p.close();
}

// ----------------------------------------------------------------- 3 : dans le jeu
const VP = { width: 915, height: 412 };
function save(map_, x, y, overrides) {
  return {
    version: 9,
    currentMap: map_,
    player: { x, y, hp: 20, level: 6, xp: 999999 },
    inventory: {},
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "done", step: 6 },
      capLuxembourg: { stage: "active", step: 4 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
        "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint"]
    },
    settings: { sound: true, vibration: false },
    savedAt: new Date().toISOString(),
    ...overrides
  };
}

async function jeu(sv, debug) {
  const ctx = await b.newContext({ viewport: VP, deviceScaleFactor: 2.625, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([s, d]) => {
    localStorage.setItem("poulpette_save", JSON.stringify(s));
    localStorage.setItem("poulpette_debug", JSON.stringify(d));
    // Espion audio : nombre d'oscillateurs créés, cibles des rampes (filtre, couche de combat)
    window.__aud = { osc: 0, targets: [], ctxState: null };
    const co = BaseAudioContext.prototype.createOscillator;
    BaseAudioContext.prototype.createOscillator = function () { window.__aud.osc++; return co.call(this); };
    const st = AudioParam.prototype.setTargetAtTime;
    AudioParam.prototype.setTargetAtTime = function (v, t, tc) { window.__aud.targets.push([v, tc]); return st.call(this, v, t, tc); };
    const R = window.AudioContext;
    window.AudioContext = class extends R { constructor(...a) { super(...a); window.__aud.ctx = this; } };
  }, [sv, debug]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  await p.goto(`${BASE}/`, { waitUntil: "networkidle" });
  await p.waitForTimeout(1500);
  return { ctx, p };
}
const lire = (p) => p.evaluate(() => ({ osc: window.__aud.osc, targets: window.__aud.targets, state: window.__aud.ctx?.state ?? null }));

// Plein air, aucun monstre : musique oui, filtre ouvert, pas de combat
{
  const { ctx, p } = await jeu(save("dodo", 5 * 32, 5 * 32), { god: true, freezeMonsters: true });
  const avant = await lire(p);
  verifie(avant.osc === 0, "avant le premier tap, aucun contexte audio (politique navigateur)");
  await p.touchscreen.tap(450, 100);
  await p.waitForTimeout(2500);
  const a = await lire(p);
  verifie(a.state === "running", `le contexte audio tourne après le tap (${a.state})`);
  verifie(a.osc > 20, `la musique joue dans le jeu (${a.osc} oscillateurs)`);
  verifie(!a.targets.some(([v]) => v === 1400), "plein air : filtre ouvert");
  await ctx.close();
}
// Intérieur : filtre à 1400 Hz
{
  const { ctx, p } = await jeu(save("maison", 144, 160), { god: true, freezeMonsters: true });
  await p.touchscreen.tap(450, 100);
  await p.waitForTimeout(2000);
  const a = await lire(p);
  verifie(a.osc > 4, `maison : la musique joue (${a.osc} oscillateurs)`);
  verifie(a.targets.some(([v]) => v === 1400), "maison : filtre passe-bas de l'intérieur (1400 Hz)");
  await ctx.close();
}
// Un pigeon à portée (monstres actifs) : la couche de combat entre
{
  const T = 32;
  const { ctx, p } = await jeu(save("luxembourg", 17.5 * T + 60, 32.5 * T), { god: true, noclip: true });
  await p.touchscreen.tap(450, 100);
  await p.waitForTimeout(2500);
  const a = await lire(p);
  verifie(a.targets.some(([v, tc]) => v === 1 && tc === 0.35), "monstre à portée : la couche de combat entre");
  await ctx.close();
}

verifie(erreurs.length === 0, `aucune erreur console${erreurs.length ? " : " + erreurs.slice(0, 5).join(" | ") : ""}`);
await b.close();
console.log(echecs === 0 ? "\nTOUT PASSE" : `\n${echecs} ÉCHEC(S)`);
process.exit(echecs === 0 ? 0 : 1);
