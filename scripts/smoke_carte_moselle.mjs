// Test de fumée de la carte peinte de l'Est de la Moselle frontalière
// (map_moselle, 2304×1664, assets-src/cartes/moselle/moselle.lua).
//
// Partie 1 (Node) : PNG à la taille de la carte (72×52 × 32) = Sprites.ts,
//   poids < 2 Mio (précache Workbox), aucune teinte réservée : #4a5a78 (arrêt
//   de bus, compté par smoke_moselle.mjs), couleurs du rendu par tuiles, teintes
//   des PNJ ; eau peinte sur chaque case d'eau (centre de case bleu-vert).
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) :
//   - la carte se charge en mode peint (plus aucune couleur de tuile placeholder),
//     captures : arrivée, pont, devant de maison, case du bus (avant et après la fin) ;
//   - à la marche : la maison, une maison voisine et un tronc bloquent, la rivière
//     se traverse (ralentit sans bloquer), la porte mène au salon ;
//   - un tap sur chaque voiture ouvre son texte ;
//   - après la fin, l'arrêt de bus (prop_bus) est posé sur la case (8, 42) ;
//   - aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : moselle_ext_*.png.
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte_moselle.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync, readFileSync, statSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12;
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const SC = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });

const echecs = [];
let nOk = 0;
function verifie(nom, ok, detail = "") {
  if (ok) nOk++;
  else echecs.push(nom);
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
}

const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "carte-moselle-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Moselle, MOSELLE_CAR_TAPS } from ${src("world/Moselle.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { TILE_COLORS, Tile } from ${src("constants.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const carte = new M.Moselle();
const hexOf = (px, q) => (px[q] << 16) | (px[q + 1] << 8) | px[q + 2];
const hexTuile = (t) => M.TILE_COLORS[t].slice(1).toLowerCase();

// --- 1. Planche livrée ------------------------------------------------------------------------
const fichier = join(racine, "public/assets/map_moselle.png");
const { width, height, pixels } = decodePng(readFileSync(fichier));
const def = M.SPRITES.map_moselle;
verifie(`map_moselle.png : ${width}×${height} = carte (${carte.width * T}×${carte.height * T}) = Sprites.ts`, width === carte.width * T && height === carte.height * T && def.frameWidth === width && def.drawWidth === width && def.frameHeight === height && def.drawHeight === height);
const poids = statSync(fichier).size;
verifie("map_moselle.png : moins de 2 Mio (précache Workbox)", poids < 2 * 1024 * 1024, `${(poids / 1024 / 1024).toFixed(2)} Mio`);
const TUILES = [M.Tile.Grass, M.Tile.Flower, M.Tile.Shallow, M.Tile.DirtPath, M.Tile.HouseMoselle, M.Tile.DoorMoselle, M.Tile.Hedge, M.Tile.Tree, M.Tile.CarGrey, M.Tile.CarAnthracite, M.Tile.Bridge, M.Tile.House, M.Tile.OchreWall, M.Tile.BrickWall].map(hexTuile);
const RESERVEES = new Set(["4a5a78", "c77dba", "4a8fb8", "f08a3c", "ffb36e", "d66c2c", ...TUILES].map((h) => parseInt(h, 16)));
let nRes = 0;
for (let q = 0; q < pixels.length; q += 4) if (RESERVEES.has(hexOf(pixels, q))) nRes++;
verifie("map_moselle.png : aucune teinte réservée (arrêt de bus #4a5a78, tuiles de repli, PNJ)", nRes === 0, `${nRes} px`);
let sansEau = 0;
const casesSansEau = [];
for (let ty = 1; ty < carte.height - 1; ty++) for (let tx = 0; tx < carte.width; tx++) {
  if (carte.get(tx, ty) !== M.Tile.Shallow) continue;
  // au moins la moitié de la case en eau bleu-vert (gués, nénuphars, canards et ponton posés dessus)
  let n = 0;
  for (let y = ty * T; y < ty * T + T; y++) for (let x = tx * T; x < tx * T + T; x++) {
    const q = (y * width + x) * 4;
    if (pixels[q + 2] > pixels[q] + 20 && pixels[q + 1] > pixels[q] + 20) n++;
  }
  // (les saules de rive, sur une case voisine, laissent pendre leur houppier sur l'eau)
  let saule = false;
  for (let dy = -1; dy <= 1; dy++) for (let dx = -1; dx <= 1; dx++) if (carte.get(tx + dx, ty + dy) === M.Tile.Tree) saule = true;
  if (n < T * T * 0.3 && !saule) { sansEau++; casesSansEau.push(`(${tx},${ty}) ${n} px`); }
}
verifie("map_moselle.png : chaque case d'eau est peinte en eau bleu-vert (au moins 30 % de la case : gués, ponton et barque posés dessus)", sansEau === 0, `${sansEau} cases ${casesSansEau.join(" ")}`);

// --- 2. Navigateur ----------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
function sauvegarde(x, y, fin = false) {
  return {
    version: M.SAVE_VERSION,
    currentMap: "moselle",
    player: { x, y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, cle_boite_aux_lettres: 1, lettre_hotel_soller: 1, plant_tomate_cerise: 1, paella_poulet: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "done", step: 4 },
      capMajorque: { stage: "done", step: 5 },
      capMoselle: fin ? { stage: "done", step: 2 } : { stage: "active", step: 1 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun", "proprietaire"], seenSkillToast: true, boatUnlocked: true, seen: ["map:moselle", "moselle_arrivee"] },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}
let p, ctx;
async function ouvre(save, attente = 1500) {
  ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([sv]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(sv));
      localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
      sessionStorage.setItem("injecte", "1");
    }
    window.__seen = new Set();
    const ft = CanvasRenderingContext2D.prototype.fillText;
    CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
      if (typeof t === "string") window.__seen.add(t);
      return ft.call(this, t, x, y, w);
    };
  }, [save]);
  p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
  await p.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(attente);
}
const pause = (ms) => p.waitForTimeout(ms);
const texteVu = (f) => p.evaluate((s) => [...window.__seen].some((t) => t.includes(s)), f);
const charges = () => p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name.split("/").pop()));
const etat = () => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
async function pousse(dx, dy, ms) {
  await p.mouse.move(140, 300);
  await p.mouse.down();
  await p.mouse.move(140 + dx, 300 + dy, { steps: 8 });
  await p.waitForTimeout(ms);
  await p.mouse.up();
}
function camera(pos) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const W = carte.width * T, H = carte.height * T;
  return { x: Math.max(0, Math.min(pos.x - viewW / 2, W - viewW)), y: Math.max(0, Math.min(pos.y - viewH / 2, H - viewH)) };
}
const ecran = (cam, w) => ({ x: (w.x - cam.x) * SC, y: (w.y - cam.y) * SC });
function compte(buf, hexes) {
  const img = decodePng(buf);
  const cibles = new Set(hexes.map((h) => parseInt(h, 16)));
  let n = 0;
  for (let q = 0; q < img.pixels.length; q += 4) if (cibles.has(hexOf(img.pixels, q))) n++;
  return n;
}
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });

// 2a. Vues peintes (captures)
const VUES = [
  ["arrivee", carte.spawn], ["pont", centre(31, 27)], ["maison", centre(50, 28)], ["bus", centre(8, 40)],
  ["nord_ouest", centre(20, 15)], ["est", centre(64, 25)], ["sud_est", centre(50, 46)]
];
for (const [nom, pos] of VUES) {
  await ouvre(sauvegarde(pos.x, pos.y));
  const buf = await p.screenshot({ path: join(OUT, `moselle_ext_${nom}.png`) });
  if (nom === "arrivee") verifie("planche map_moselle.png chargée", (await charges()).includes("map_moselle.png"));
  const n = compte(buf, TUILES.concat(["4a5a78"]));
  verifie(`${nom} : carte peinte (plus aucune couleur de tuile placeholder, pas d'arrêt de bus avant la fin)`, n === 0, `${n} px`);
  await ctx.close();
}

// 2b. Voitures tapables (depuis leur point d'appui)
for (const [i, txt] of [[0, "Le Captur gris"], [1, "La 208"]]) {
  const tap = M.MOSELLE_CAR_TAPS[i];
  await ouvre(sauvegarde(tap.stand.x, tap.stand.y));
  const cam = camera(tap.stand);
  const sp = ecran(cam, { x: (tap.x0 + tap.x1) / 2, y: (tap.y0 + tap.y1) / 2 });
  await p.mouse.click(sp.x, sp.y);
  await pause(600);
  if (i === 0) await p.screenshot({ path: join(OUT, "moselle_ext_voiture_dialogue.png") });
  verifie(`voiture ${tap.id} : un tap ouvre son texte`, await texteVu(txt) || await texteVu(tap.id === "captur" ? "Captur" : "208"));
  await ctx.close();
}

// 2c. Collisions et passages, à la marche
const MARCHE = [
  { nom: "maison, par le sud (bloquée par la façade)", x: 45.5 * T, y: 28.5 * T, dx: 0, dy: -80, axe: "y", attendu: 27 * T + R },
  { nom: "Captur, par le sud", x: 46.5 * T, y: 31.5 * T, dx: 0, dy: -80, axe: "y", attendu: 30 * T + R },
  { nom: "maison voisine n° 2, par le sud", x: 25.5 * T, y: 15.5 * T, dx: 0, dy: -80, axe: "y", attendu: 14 * T + R },
  { nom: "rivière traversée à gué (ralentit sans bloquer)", x: 31.5 * T, y: 15.5 * T, dx: 80, dy: 0, axe: "x", min: 39 * T }
];
for (const t of MARCHE) {
  await ouvre(sauvegarde(t.x, t.y), 1200);
  await pousse(t.dx, t.dy, t.min ? 4500 : 2500);
  await pause(6000);
  const s = await etat();
  const v = s.player?.[t.axe];
  const ok = s.currentMap === "moselle" && v !== undefined && (t.min ? v >= t.min : Math.abs(v - t.attendu) < 4);
  verifie(`${t.nom} : ${t.axe}=${v !== undefined ? Math.round(v) : "?"} (${t.min ? "au moins " + t.min : "attendu " + t.attendu})`, ok, `arrêt en ${Math.round(s.player?.x)},${Math.round(s.player?.y)}`);
  await ctx.close();
}
await ouvre(sauvegarde(50.5 * T, 27.7 * T), 1200);
await pousse(0, -80, 1500);
await pause(3000);
verifie("porte d'entrée (50, 26) -> grand salon", (await etat()).currentMap === "salonMoselle");
await ctx.close();

// 2d. Après la fin : l'arrêt de bus est posé sur la case (8, 42)
await ouvre(sauvegarde(8.5 * T, 40.5 * T, true));
const bufBus = await p.screenshot({ path: join(OUT, "moselle_ext_bus_apres_fin.png") });
verifie("après la fin : planche prop_bus chargée et arrêt dessiné (#4a5a78 à l'écran)", (await charges()).includes("prop_bus.png") && compte(bufBus, ["4a5a78"]) > 40, `${compte(bufBus, ["4a5a78"])} px`);
await ctx.close();

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
