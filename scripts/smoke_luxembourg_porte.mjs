// Test de fumée « à la marche » de la porte de l'Appartement miteux, à
// Luxembourg-Ville : aucune téléportation. Poulpette est posée à la Gare
// centrale puis pilotée UNIQUEMENT au joystick (événements Pointer) :
//   1. sans la clé, marcher vers la porte affiche le dialogue « Porte fermée »
//      (une seule fois tant qu'elle reste là), la porte reste fermée ;
//   2. s'éloigner puis revenir réarme le dialogue ;
//   3. avec la clé (posée dans l'inventaire), aucun dialogue et la porte
//      s'ouvre : on entre dans l'Appartement miteux.
// Le chemin est un BFS sur les vraies classes de carte du jeu (bundlées avec
// esbuild, rayon joueur réel) ; position et textes dessinés sont lus par des
// crochets sur le canvas (overlay /debug + fillText).
//
// Recette (build, preview et test dans le même environnement, voir CLAUDE.md) :
//   npm run build && npm run preview -- --port 4173 --host 127.0.0.1 &
//   PW_CHROMIUM_PATH=/opt/pw-browsers/chromium node scripts/smoke_luxembourg_porte.mjs
import { chromium } from "playwright-core";
import { build } from "esbuild";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const T = 32;
const R = 12; // Player.radius
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
const URL_JEU = process.env.GAME_URL || "http://127.0.0.1:4173/";
mkdirSync(OUT, { recursive: true });

// --- Vraies cartes du jeu, bundlées pour Node -------------------------------
const src = resolve("src/game/world");
const tmp = mkdtempSync(join(tmpdir(), "lux-"));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { LuxembourgVille } from ${JSON.stringify(src + "/LuxembourgVille")};
export { ClausenBarInterior } from ${JSON.stringify(src + "/ClausenBarInterior")};
export { AppartementMiteuxInterior } from ${JSON.stringify(src + "/AppartementMiteuxInterior")};
export { AppartementMiteuxChambreInterior } from ${JSON.stringify(src + "/AppartementMiteuxChambreInterior")};
`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "maps.mjs"), logLevel: "error" });
const M = await import(pathToFileURL(join(tmp, "maps.mjs")).href);
const lux = new M.LuxembourgVille();
const luxOuverte = new M.LuxembourgVille();
luxOuverte.unlockAppartementMiteux();
const clausen = new M.ClausenBarInterior();
const miteux = new M.AppartementMiteuxInterior();
const chambre = new M.AppartementMiteuxChambreInterior();
const CARTES = { luxembourg: lux, clausenBar: clausen, appartementMiteux: miteux, appartementMiteuxChambre: chambre };

// --- BFS sur la grille (pas de 4 px, cercle de rayon R) ----------------------
const STEP = 4;
function bfs(m, from, to) {
  const W = Math.ceil((m.width * T) / STEP), H = Math.ceil((m.height * T) / STEP);
  const idx = (x, y) => y * W + x;
  const s = [Math.round(from.x / STEP), Math.round(from.y / STEP)];
  const g = [Math.round(to.x / STEP), Math.round(to.y / STEP)];
  const prev = new Int32Array(W * H).fill(-2);
  prev[idx(...s)] = -1;
  const q = [s];
  for (let i = 0; i < q.length; i++) {
    const [x, y] = q[i];
    if (x === g[0] && y === g[1]) break;
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= W || ny >= H || prev[idx(nx, ny)] !== -2) continue;
      if (m.collides(nx * STEP, ny * STEP, R)) continue;
      prev[idx(nx, ny)] = idx(x, y);
      q.push([nx, ny]);
    }
  }
  if (prev[idx(...g)] === -2) return null;
  const pts = [];
  for (let c = idx(...g); c !== -1; c = prev[c]) pts.push({ x: (c % W) * STEP, y: Math.floor(c / W) * STEP });
  pts.reverse();
  // Simplification par ligne de vue (sans jamais couper un coin solide)
  const libre = (a, b) => {
    const n = Math.ceil(Math.hypot(b.x - a.x, b.y - a.y) / 2);
    for (let i = 0; i <= n; i++) if (m.collides(a.x + ((b.x - a.x) * i) / n, a.y + ((b.y - a.y) * i) / n, R + 2)) return false;
    return true;
  };
  const out = [];
  let i = 0;
  while (i < pts.length - 1) {
    let j = pts.length - 1;
    while (j > i + 1 && !libre(pts[i], pts[j])) j--;
    out.push(pts[j]);
    i = j;
  }
  return out;
}

// Atteignabilité pure (assertions statiques)
function atteignable(m, from, to) {
  return bfs(m, from, to) !== null;
}

// --- Résultats ---------------------------------------------------------------
const erreurs = [];
let echecs = 0;
function verifie(nom, ok, detail = "") {
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) echecs++;
}

// --- 0. Assertions statiques sur la grille ----------------------------------
{
  const gare = lux.spawn;
  const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });
  for (const b of lux.buildings) {
    verifie(`Grille : porte ${b.name} franchissable depuis la Gare`, atteignable(luxOuverte, gare, { x: b.doorX, y: b.doorY }));
    verifie(`Grille : sortie ${b.name} atteignable`, atteignable(luxOuverte, gare, b.outsideSpawn));
  }
  verifie("Grille : Belval atteignable", atteignable(lux, gare, { x: lux.belvalSpot.x, y: lux.belvalSpot.y + T }));
  verifie("Grille : bus atteignable", atteignable(lux, gare, centre(11, 38)) || atteignable(lux, gare, { x: 11.5 * T, y: 37 * T }));
  verifie("Grille : table de Clausen à portée", atteignable(clausen, clausen.spawn, { x: clausen.keyTable.x + T, y: clausen.keyTable.y }));
  verifie("Grille : porte de la chambre franchissable", atteignable(miteux, miteux.spawn, centre(Math.floor(miteux.width / 2), 0)));
  verifie("Grille : bureau à portée", atteignable(chambre, chambre.spawn, { x: chambre.deskPickup.x, y: chambre.deskPickup.y + T }));
}

// --- Navigateur --------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
function sauvegarde(inventory) {
  return {
  version: 9,
  currentMap: "luxembourg",
  player: { x: lux.spawn.x, y: lux.spawn.y, hp: 20, level: 6, xp: 0 },
  inventory,
  house: { level: 1 },
  quests: {
    welcome: { stage: "done", kills: 3, shells: 3 },
    voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
    capNormandie: { stage: "active", step: 4 },
    capLuxembourg: { stage: "active", step: 1 }
  },
  nodesTaken: {},
  spawnsKilled: {},
  flags: {
    talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
    seenSkillToast: true,
    boatUnlocked: true,
    seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival", "map:luxembourg"]
  },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
  };
}
let p;
async function nouvellePage(inventory) {
const save = sauvegarde(inventory);
const ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
await ctx.addInitScript(
  ([sv, dbg]) => {
    localStorage.setItem("poulpette_save", JSON.stringify(sv));
    localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
    // Lit la position dans le texte de l'overlay de debug.
    const ft = CanvasRenderingContext2D.prototype.fillText;
    CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
      if (typeof t === "string") {
        if (t === "Porte fermée") {
          const now = performance.now();
          if (now - (window.__porteAt || -1e9) > 600) window.__porteShows = (window.__porteShows || 0) + 1;
          window.__porteAt = now;
        }
        const m = / · (\w+) · tuile (-?\d+),(-?\d+) \((\w+)\) · (-?\d+),(-?\d+) ·/.exec(t);
        if (m) window.__st = { map: m[1], tx: +m[2], ty: +m[3], tile: m[4], x: +m[5], y: +m[6], at: performance.now() };
      }
      return ft.call(this, t, x, y, w);
    };
  },
  [save, { god: true, freezeMonsters: true, overlay: true }]
);
p = await ctx.newPage();
p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
await p.goto(URL_JEU, { waitUntil: "networkidle" });
await p.waitForTimeout(1500);
}

const etat = () => p.evaluate(() => window.__st);
const pause = (ms) => p.waitForTimeout(ms);
const dialogueVisible = () => p.evaluate(() => performance.now() - (window.__porteAt || -1e9) < 250);
const nbAffichages = () => p.evaluate(() => window.__porteShows || 0);

async function attendCarte(id, ms = 4000) {
  const t0 = Date.now();
  while (Date.now() - t0 < ms) {
    if ((await etat())?.map === id) return true;
    await pause(100);
  }
  return false;
}

// Joystick : appui à gauche de l'écran (hors boutons), déplacement = direction.
const ORIG = { x: 140, y: 300 };
let enAppui = false;
async function joystick(dx, dy, mag) {
  const n = Math.hypot(dx, dy) || 1;
  if (!enAppui) { await p.mouse.move(ORIG.x, ORIG.y); await p.mouse.down(); enAppui = true; }
  await p.mouse.move(ORIG.x + (dx / n) * 48 * mag, ORIG.y + (dy / n) * 48 * mag);
}
async function lache() {
  if (enAppui) { await p.mouse.up(); enAppui = false; }
}

/** Marche jusqu'à `cible` (px monde) en suivant le BFS ; s'arrête si la carte change ou si un dialogue s'ouvre. */
async function marcheVers(cible, { tol = 5, max = 60000, carte = "luxembourg", arretSurDialogue = false, carteBfs = null } = {}) {
  const t0 = Date.now();
  let s = await etat();
  const chemin = bfs(carteBfs || CARTES[carte], s, cible);
  if (!chemin) return { ok: false, s };
  chemin.push({ x: cible.x, y: cible.y });
  let i = 0;
  const depart = s.map;
  while (i < chemin.length && Date.now() - t0 < max) {
    s = await etat();
    if (s.map !== depart) break;
    if (arretSurDialogue && (await dialogueVisible())) break;
    const w = chemin[i];
    const d = Math.hypot(w.x - s.x, w.y - s.y);
    if (d < (i === chemin.length - 1 ? tol : 10)) { i++; continue; }
    await joystick(w.x - s.x, w.y - s.y, Math.max(0.3, Math.min(1, d / 50)));
    await pause(40);
  }
  await lache();
  await pause(300);
  return { ok: true, s: await etat() };
}

const miteuxB = lux.buildings.find((x) => x.door === "appartementMiteux");
const pied = miteuxB.outsideSpawn; // devant la porte (tuile en dessous)
const loin = { x: pied.x, y: pied.y + 6 * T };

// --- Scénario A : sans la clé ---------------------------------------------------
await nouvellePage({ dst_math: 1, terrine: 1 });
{
  let s = await etat();
  verifie("A. Départ à la Gare centrale", s?.map === "luxembourg", JSON.stringify(s));
  // Le BFS doit connaître la porte fermée (solide) : on vise le pied de la porte.
  const r = await marcheVers(pied, { arretSurDialogue: true });
  await pause(500);
  s = await etat();
  verifie("A. Marcher vers la porte sans clé affiche le dialogue « Porte fermée »", await dialogueVisible(), JSON.stringify(s));
  verifie("A. Le dialogue s'est affiché une seule fois", (await nbAffichages()) === 1, String(await nbAffichages()));
  await p.screenshot({ path: `${OUT}/porte-dialogue.png` });
  // Ferme le dialogue (taps) puis reste sur place : pas de répétition en boucle.
  for (let i = 0; i < 4; i++) { await p.mouse.click(600, 90); await pause(250); }
  await pause(1500);
  verifie("A. Dialogue fermé, pas de répétition en restant près de la porte", !(await dialogueVisible()) && (await nbAffichages()) === 1, String(await nbAffichages()));
  // Pousse dans la porte : reste fermée, on est toujours dehors.
  await joystick(0, -1, 1);
  await pause(1500);
  await lache();
  await pause(500);
  s = await etat();
  verifie("A. La porte reste fermée sans clé (toujours à Luxembourg-Ville)", s.map === "luxembourg" && s.tile !== "DoorAppartementMiteux", JSON.stringify(s));
  // S'éloigne, puis revient : le dialogue est réarmé.
  await marcheVers(loin);
  s = await etat();
  verifie("A. Éloignée de la porte : aucun dialogue", !(await dialogueVisible()) && s.map === "luxembourg", JSON.stringify(s));
  await marcheVers(pied, { arretSurDialogue: true });
  await pause(500);
  verifie("A. Revenir vers la porte réarme le dialogue (2e affichage)", (await nbAffichages()) === 2, String(await nbAffichages()));
}

// --- Scénario B : avec la clé ---------------------------------------------------
await nouvellePage({ dst_math: 1, terrine: 1, cle_appartement: 1 });
{
  const r = await marcheVers(pied, { arretSurDialogue: true, carteBfs: luxOuverte });
  await pause(300);
  let s = await etat();
  verifie("B. Avec la clé, aucun dialogue « Porte fermée »", (await nbAffichages()) === 0, String(await nbAffichages()));
  const ok = await marcheVers({ x: miteuxB.doorX, y: miteuxB.doorY }, { carteBfs: luxOuverte });
  const entre = await attendCarte("appartementMiteux", 3000);
  verifie("B. Avec la clé, la porte s'ouvre : entrée dans l'Appartement miteux", entre, JSON.stringify(await etat()));
  verifie("B. Toujours aucun dialogue « Porte fermée »", (await nbAffichages()) === 0, String(await nbAffichages()));
}

verifie("Aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
await b.close();
console.log(echecs === 0 ? "\nTOUT EST OK" : `\n${echecs} ECHEC(S)`);
process.exit(echecs === 0 ? 0 : 1);
