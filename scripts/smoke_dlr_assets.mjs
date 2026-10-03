// Test de fumée des sprites Aseprite de DLR : monstres (Kehrbot, Chariot fou),
// PNJ Christof, icônes du Sac (clé de l'AirBnb humide, PC avec Minecraft) et
// marqueur de la carte du monde (map_marker_dlr).
//
// Chromium, émulation téléphone 915×412, densité 2,625 (zoom entier 3) :
//   - chaque planche est chargée (requête réseau réussie) ;
//   - chaque sprite est DESSINÉ avec ses teintes propres (absentes des
//     placeholders) et plus aucune couleur propre au placeholder n'est à
//     l'écran ; monstres et Christof sont ANIMÉS (les pixels de leurs teintes
//     changent d'une capture à l'autre) ;
//   - Christof : un tap sur lui ouvre son dialogue ;
//   - Sac : les deux icônes sont dessinées dans le panneau ;
//   - carte du monde (depuis le bus de Luxembourg-Ville) : le marqueur DLR est
//     dessiné (médaillon crème + engrenage orange), un tap ouvre sa fiche ;
//   - aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : dlr_sprite_kehrbot.png, dlr_sprite_chariot_fou.png,
// dlr_chariot_telegraphe.png, dlr_sprite_christof.png, dlr_christof_dialogue.png,
// dlr_sac_icones.png, dlr_carte_monde_marqueur.png, dlr_carte_monde_fiche.png.
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_dlr_assets.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });

const echecs = [];
let nOk = 0;
function verifie(nom, ok, detail = "") {
  if (ok) nOk++;
  else echecs.push(nom);
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
}

// --- vraies classes du jeu (positions, collisions) ---------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "dlr-assets-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Dlr, DLR_MONSTER_SPAWNS } from ${src("world/Dlr.ts")};
export { LaboMecatroniqueInterior } from ${src("world/LaboMecatroniqueInterior.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const dlr = new M.Dlr();
const labo = new M.LaboMecatroniqueInterior();
const SPAWNS = M.DLR_MONSTER_SPAWNS;
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });

// --- navigateur -------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
  "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "map:laboMecatronique", "map:airbnbHumide", "dlr:arrival"];
function sauvegarde(over = {}) {
  return {
    version: M.SAVE_VERSION,
    currentMap: "dlr",
    player: { x: dlr.spawn.x, y: dlr.spawn.y, hp: 20, level: 5, xp: 200 },
    inventory: {},
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "active", step: 2, kehrbots: 0, chariots: 0 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met"], seenSkillToast: true, boatUnlocked: true, seen: VUES },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString(),
    ...over
  };
}
let p, ctx;
async function ouvre(save, debug, attente = 1500) {
  ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([sv, dbg]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(sv));
      localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
      sessionStorage.setItem("injecte", "1");
    }
    window.__seen = new Set();
    const ft = CanvasRenderingContext2D.prototype.fillText;
    CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
      if (typeof t === "string") window.__seen.add(t);
      return ft.call(this, t, x, y, w);
    };
  }, [save, debug]);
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

/** Pixels de couleurs exactes (liste hex) dans la capture, éventuellement dans un carré CSS centré sur c ; + empreinte de leurs positions. */
function compte(buf, hexes, c = null, r = 0) {
  const { width, height, pixels } = decodePng(buf);
  const cibles = new Set(hexes.map((h) => parseInt(h, 16)));
  let n = 0, h = 0, sx = 0, sy = 0;
  const x0 = c ? Math.max(0, Math.round((c.x - r) * DPR)) : 0, x1 = c ? Math.min(width, Math.round((c.x + r) * DPR)) : width;
  const y0 = c ? Math.max(0, Math.round((c.y - r) * DPR)) : 0, y1 = c ? Math.min(height, Math.round((c.y + r) * DPR)) : height;
  for (let y = y0; y < y1; y++) {
    for (let x = x0; x < x1; x++) {
      const q = (y * width + x) * 4;
      if (cibles.has((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2])) { n++; h = (h * 31 + x * 7 + y) >>> 0; sx += x; sy += y; }
    }
  }
  return { n, h, x: n ? sx / n / DPR : 0, y: n ? sy / n / DPR : 0 };
}
function posLibre(carte, cx, cy, dist) {
  for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
    const x = cx + dx * dist, y = cy + dy * dist;
    if (!carte.collides(x, y, 12)) return { x, y };
  }
  return null;
}

// --- 1. Monstres de DLR ---------------------------------------------------------------
const MONSTRES = [
  { kind: "kehrbot", png: "monster_kehrbot.png", spawn: SPAWNS.findIndex((s) => s.kind === "kehrbot"), dist: 150,
    teintes: ["5fd3a8", "8ff5cf", "f08a24"], placeholder: ["8f979c"] },
  { kind: "chariot_fou", png: "monster_chariot_fou.png", spawn: SPAWNS.findIndex((s) => s.kind === "chariot_fou"), dist: 0,
    teintes: ["f7d774", "5fe0e8", "fff3c4"], placeholder: ["5b7a8c", "c92a2a", "fff6c2"] }
];
for (const m of MONSTRES) {
  const s = SPAWNS[m.spawn];
  const c = centre(s.tx, s.ty);
  // Chariot fou : Poulpette au bord de la route, 100 px plus au sud (il fonce vers elle)
  const pos = m.kind === "chariot_fou" ? { x: c.x + 34, y: c.y + 100 } : posLibre(dlr, c.x, c.y, m.dist);
  verifie(`${m.kind} : position de Poulpette libre`, pos && !dlr.collides(pos.x, pos.y, 12));
  await ouvre(sauvegarde({ player: { x: pos.x, y: pos.y, hp: 20, level: 5, xp: 200 } }), { god: true }, 300); // Kehrbot : lent (45 px/s), il met plus de 2 s à rejoindre Poulpette
  verifie(`${m.kind} : planche ${m.png} chargée`, (await charges()).includes(m.png));
  const vues = [];
  let best = { n: 0, buf: null };
  for (let k = 0; k < 14; k++) {
    const buf = await p.screenshot();
    if (k === 0) writeFileSync(join(OUT, `dlr_sprite_${m.kind}.png`), buf);
    if (k === 6) writeFileSync(join(OUT, `dlr_sprite_${m.kind}_2.png`), buf);
    const v = compte(buf, m.teintes);
    vues.push({ ...v, ph: compte(buf, m.placeholder).n });
    if (m.kind === "chariot_fou" && v.n > best.n) best = { n: v.n, buf };
    await pause(110);
  }
  // Le Kehrbot poursuit Poulpette (détection 170) et finit sous elle : on ne
  // compte que les captures où il est encore à côté
  const vis = vues.filter((v) => v.n > 150);
  verifie(`${m.kind} : sprite dessiné`, vis.length >= (m.kind === "kehrbot" ? 4 : 10), vues.map((v) => v.n).join("/"));
  verifie(`${m.kind} : plus de placeholder`, vues.every((v) => v.ph === 0), vues.map((v) => v.ph).join("/"));
  verifie(`${m.kind} : sprite animé`, new Set(vis.map((v) => v.h)).size >= 3, `${new Set(vis.map((v) => v.h)).size} empreintes`);
  if (m.kind === "chariot_fou") {
    // Le télégraphe l'agrandit de 20 % (surface x1,44) : la plus grande surface vue vs la plus petite
    const ns = vis.map((v) => v.n);
    verifie("chariot_fou : télégraphe visible (agrandi)", Math.max(...ns) / Math.min(...ns) > 1.2, `x${(Math.max(...ns) / Math.min(...ns)).toFixed(2)}`);
    const ys = vis.map((v) => v.y);
    verifie("chariot_fou : il fonce le long de la route", Math.max(...ys) - Math.min(...ys) > 30, `${(Math.max(...ys) - Math.min(...ys)).toFixed(0)} px`);
    if (best.buf) writeFileSync(join(OUT, "dlr_chariot_telegraphe.png"), best.buf);
  }
  await ctx.close();
}

// --- 2. Christof dans le labo -----------------------------------------------------------
{
  const spot = labo.christofSpot;
  const pos = { x: spot.x + T, y: spot.y + 0.6 * T };
  verifie("Christof : position de Poulpette libre", !labo.collides(pos.x, pos.y, 12));
  await ouvre(sauvegarde({ currentMap: "laboMecatronique", player: { x: pos.x, y: pos.y, hp: 20, level: 5, xp: 200 } }), { god: true, freezeMonsters: true });
  verifie("Christof : planche npc_christof.png chargée", (await charges()).includes("npc_christof.png"));
  const TEINTES = ["eccb6c", "2f7f8c", "7fd8e2", "f2f2ee"];
  const vues = [];
  for (let k = 0; k < 8; k++) {
    const buf = await p.screenshot();
    if (k === 0) writeFileSync(join(OUT, "dlr_sprite_christof.png"), buf);
    vues.push(compte(buf, TEINTES.slice(0, 3)));
    await pause(160);
  }
  verifie("Christof : sprite dessiné (cheveux blonds, t-shirt, tablette)", vues.every((v) => v.n > 300), vues.map((v) => v.n).join("/"));
  verifie("Christof : animé (respiration, il fait hello)", new Set(vues.map((v) => v.h)).size > 1);
  // Tap sur la blouse (#f2f2ee, la teinte du placeholder reprise par le sprite)
  const buf = await p.screenshot();
  const blouse = compte(buf, ["f2f2ee"]);
  verifie("Christof : blouse blanche à l'écran", blouse.n > 500, `${blouse.n} px`);
  await p.mouse.click(blouse.x, blouse.y);
  await pause(500);
  await p.screenshot({ path: join(OUT, "dlr_christof_dialogue.png") });
  verifie("Christof : un tap ouvre son dialogue", await texteVu("Christof"));
  await ctx.close();
}

// --- 3. Icônes du Sac -------------------------------------------------------------------
{
  await ouvre(sauvegarde({ inventory: { cle_airbnb: 1, pc_minecraft: 1 } }), { god: true, freezeMonsters: true });
  await p.mouse.click(VP.width - 46, 46);
  await pause(600);
  const buf = await p.screenshot({ path: join(OUT, "dlr_sac_icones.png") });
  const ch = await charges();
  verifie("Sac : planches item_cle_airbnb et item_pc_minecraft chargées", ch.includes("item_cle_airbnb.png") && ch.includes("item_pc_minecraft.png"));
  const cle = compte(buf, ["5f9a92", "c49a34"]);
  const pc = compte(buf, ["62b33d", "7fb6f2"]);
  verifie("Sac : icône de la clé de l'AirBnb humide dessinée (laiton, porte-clé vert-de-gris)", cle.n > 300, `${cle.n} px`);
  verifie("Sac : icône du PC avec Minecraft dessinée (herbe, ciel)", pc.n > 150, `${pc.n} px`);
  verifie("Sac : étincelles dorées du légendaire", compte(buf, ["fffbe8"]).n > 0);
  await ctx.close();
}

// --- 4. Carte du monde : marqueur DLR ----------------------------------------------------
{
  // Densité réelle du canvas (le jeu la ramène de 2,625 à 2 si la machine rame : le zoom change)
  let SC = 1, ANC_DLR = { x: 0, y: 0 };
  const calibre = async () => {
    const d = (await p.evaluate(() => { const c = document.querySelector("canvas"); return c ? c.width / window.innerWidth : 0; })) || DPR;
    SC = Math.max(1, Math.round((VP.height * d) / 320)) / d;
    ANC_DLR = { x: (Math.round((VP.width / SC - 960) / 2) + 637) * SC, y: (Math.round((VP.height / SC - 432) / 2) + 288) * SC };
  };
  // Sur le bus de la Gare centrale de Luxembourg-Ville : la carte du monde s'ouvre
  await ouvre(sauvegarde({ currentMap: "luxembourg", player: { x: 11.5 * T, y: 38 * T, hp: 20, level: 5, xp: 200 } }), { god: true, freezeMonsters: true }, 800);
  await pause(800);
  await calibre();
  const buf = await p.screenshot({ path: join(OUT, "dlr_carte_monde_marqueur.png") });
  verifie("Carte du monde : planche map_marker_dlr.png chargée", (await charges()).includes("map_marker_dlr.png"));
  const creme = compte(buf, ["f7eecb"], ANC_DLR, 20 * SC).n;
  const engrenage = compte(buf, ["f08a24", "ffb45c", "b85e14"], ANC_DLR, 20 * SC).n;
  const gris = compte(buf, ["9aa0a6"], ANC_DLR, 20 * SC).n;
  verifie("Carte du monde : marqueur DLR dessiné (médaillon crème, engrenage orange)", creme > 300 && engrenage > 50, `${creme} crème, ${engrenage} orange`);
  verifie("Carte du monde : plus de pastille placeholder grise", gris === 0, `${gris} px`);
  await p.mouse.click(ANC_DLR.x, ANC_DLR.y);
  await pause(400);
  const buf2 = await p.screenshot({ path: join(OUT, "dlr_carte_monde_fiche.png") });
  verifie("Carte du monde : un tap sur DLR ouvre sa fiche", await texteVu("Un centre de recherche allemand"));
  const dore = compte(buf2, ["efc321"], ANC_DLR, 20 * SC).n;
  verifie("Carte du monde : marqueur DLR sélectionné (liseré doré)", dore > 50, `${dore} px`);
  await ctx.close();
}

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
