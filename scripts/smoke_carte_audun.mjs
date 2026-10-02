// Test de fumée des cartes peintes d'Audun-le-Tiche (extérieur, entrée de
// l'immeuble, Dernier appartement, Carrefour) et du plant de tomate posé sur
// l'étagère du Carrefour (prop_plant_tomate).
//
// Partie 1 (Node) : chaque PNG livré a exactement la taille de sa carte en
// unités monde (classe du jeu × 32) et celle déclarée dans Sprites.ts ; les
// teintes des sprites que les tests de fumée comptent à l'écran (Guêpe,
// Droguée) n'apparaissent pas sur map_audun.
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) :
//   - chaque carte se charge en mode peint (planche chargée, plus aucune
//     couleur de tuile placeholder à l'écran) ;
//   - à la marche (joystick) : collisions contre un bâtiment, un mirabellier,
//     le mur d'enceinte et un rayon du Carrefour ; portes qui fonctionnent
//     (Audun -> entrée de l'immeuble -> escalier -> Dernier appartement et
//     retour, Audun -> Carrefour et retour) ;
//   - l'arrêt de bus (prop_bus) est posé par le moteur à sa case ;
//   - boîtes aux lettres et ascenseur peints à leur place : un tap ouvre leur
//     dialogue ;
//   - Carrefour : le plant de tomate est dessiné sur l'étagère, un tap le met
//     dans le Sac, puis il n'est plus dessiné (et pas du tout s'il est déjà
//     pris au chargement) ;
//   - aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : audun_*.png.
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte_audun.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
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
const tmp = mkdtempSync(join(tmpdir(), "carte-audun-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Audun } from ${src("world/Audun.ts")};
export { ImmeubleAudunInterior } from ${src("world/ImmeubleAudunInterior.ts")};
export { DernierAppartementInterior } from ${src("world/DernierAppartementInterior.ts")};
export { CarrefourInterior } from ${src("world/CarrefourInterior.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { TILE_COLORS, Tile } from ${src("constants.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const CARTES = {
  audun: { map: new M.Audun(), png: "map_audun.png", sprite: "map_audun" },
  hallImmeuble: { map: new M.ImmeubleAudunInterior(), png: "map_hall_immeuble.png", sprite: "map_hall_immeuble" },
  dernierAppartement: { map: new M.DernierAppartementInterior(), png: "map_dernier_appartement.png", sprite: "map_dernier_appartement" },
  carrefour: { map: new M.CarrefourInterior(), png: "map_carrefour.png", sprite: "map_carrefour" }
};

// --- 1. Planches livrées --------------------------------------------------------------
for (const [id, c] of Object.entries(CARTES)) {
  const { width, height } = decodePng(readFileSync(join(racine, "public/assets", c.png)));
  const def = M.SPRITES[c.sprite];
  const w = c.map.width * T, h = c.map.height * T;
  verifie(`${c.png} : ${width}×${height} = carte ${id} (${w}×${h}) = Sprites.ts`, width === w && height === h && def.frameWidth === w && def.drawWidth === w && def.frameHeight === h && def.drawHeight === h);
}
{
  const { width, height } = decodePng(readFileSync(join(racine, "public/assets/prop_plant_tomate.png")));
  verifie(`prop_plant_tomate.png : ${width}×${height} (18×20, comme Sprites.ts)`, width === 18 && height === 20 && M.SPRITES.prop_plant_tomate.frameWidth === 18);
  const { pixels } = decodePng(readFileSync(join(racine, "public/assets/map_audun.png")));
  const interdites = ["e8b92b", "d62828", "e8dcc0", "f8e08a", "c48f1c", "d39a3a", "7c9c66"].map((h) => parseInt(h, 16));
  let n = 0;
  for (let q = 0; q < pixels.length; q += 4) if (interdites.includes((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2])) n++;
  verifie("map_audun : aucune teinte réservée aux sprites des monstres (tests de fumée)", n === 0, `${n} px`);
}

// --- navigateur -------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
  "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:audun", "audun_arrivee",
  "map:hallImmeuble", "map:dernierAppartement", "map:carrefour"];
function sauvegarde(carte, x, y, inv = {}) {
  return {
    version: M.SAVE_VERSION,
    currentMap: carte,
    player: { x, y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, ...inv },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "active", step: 1 },
      capMajorque: { stage: "none", step: 0 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun"], seenSkillToast: true, boatUnlocked: true, seen: VUES },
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
function camera(carte, pos) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const W = carte.width * T, H = carte.height * T;
  return {
    x: W < viewW ? (W - viewW) / 2 : Math.max(0, Math.min(pos.x - viewW / 2, W - viewW)),
    y: H < viewH ? (H - viewH) / 2 : Math.max(0, Math.min(pos.y - viewH / 2, H - viewH))
  };
}
const ecran = (cam, w) => ({ x: (w.x - cam.x) * SC, y: (w.y - cam.y) * SC });
function compte(buf, hexes, c = null, r = 0) {
  const { width, height, pixels } = decodePng(buf);
  const cibles = new Set(hexes.map((h) => parseInt(h, 16)));
  let n = 0;
  const x0 = c ? Math.max(0, Math.round((c.x - r) * DPR)) : 0, x1 = c ? Math.min(width, Math.round((c.x + r) * DPR)) : width;
  const y0 = c ? Math.max(0, Math.round((c.y - r) * DPR)) : 0, y1 = c ? Math.min(height, Math.round((c.y + r) * DPR)) : height;
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
    const q = (y * width + x) * 4;
    if (cibles.has((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2])) n++;
  }
  return n;
}
// couleurs du rendu par tuiles (placeholders) de chaque carte : absentes en mode peint
const hexTuile = (t) => M.TILE_COLORS[t].slice(1).toLowerCase();
const PLACEHOLDERS = {
  audun: [M.Tile.Pavement, M.Tile.RedEarth, M.Tile.Grass, M.Tile.BrickWall, M.Tile.Road, M.Tile.Mirabellier].map(hexTuile).concat(["4f8a3a"]),
  hallImmeuble: [M.Tile.Floor, M.Tile.WallWhite, M.Tile.Mailboxes].map(hexTuile),
  dernierAppartement: [M.Tile.Floor, M.Tile.WallWhite, M.Tile.TeacherDesk].map(hexTuile), // (Cardboard #b58a55 = teinte des cartons peints)
  carrefour: [M.Tile.Concrete, M.Tile.WallWhite, M.Tile.Shelf, M.Tile.GardenRack].map(hexTuile)
};

// --- 2a. Chaque carte en mode peint --------------------------------------------------------
const VUES_CARTES = [
  ["audun", 12.5 * T, 18.5 * T, "audun_dernier"],
  ["audun", 8 * T, 8 * T, "audun_verger"],
  ["audun", 10 * T, 27 * T, "audun_terre_rouge"],
  ["audun", 40.5 * T, 12.5 * T, "audun_carrefour"],
  ["audun", 43.5 * T, 24.5 * T, "audun_bus"],
  ["audun", 26 * T, 30 * T, "audun_chevalement"],
  ["hallImmeuble", 6.5 * T, 4.5 * T, "audun_hall"],
  ["dernierAppartement", 7.5 * T, 5.5 * T, "audun_dernier_appartement"],
  ["carrefour", 9.5 * T, 7.5 * T, "audun_carrefour_interieur"]
];
for (const [id, x, y, nom] of VUES_CARTES) {
  await ouvre(sauvegarde(id, x, y));
  const buf = await p.screenshot({ path: join(OUT, `${nom}.png`) });
  verifie(`${nom} : planche ${CARTES[id].png} chargée`, (await charges()).includes(CARTES[id].png));
  const n = compte(buf, PLACEHOLDERS[id]);
  verifie(`${nom} : carte peinte (plus aucune couleur de tuile placeholder)`, n === 0, `${n} px`);
  if (nom === "audun_bus") {
    verifie("audun : arrêt de bus (prop_bus) posé par le moteur", (await charges()).includes("prop_bus.png"));
  }
  await ctx.close();
}

// --- 2b. Collisions et portes, à la marche ------------------------------------------------
const COLLISIONS = [
  { carte: "audun", nom: "immeuble du Dernier appartement, par le sud", x: 26.5 * T, y: 19.5 * T, dx: 0, dy: -80, axe: "y", attendu: 18 * T + R },
  { carte: "audun", nom: "mirabellier (9,9), par le sud", x: 9.5 * T, y: 11.5 * T, dx: 0, dy: -80, axe: "y", attendu: 10 * T + R },
  { carte: "audun", nom: "mur d'enceinte est", x: 44.5 * T, y: 30.5 * T, dx: 80, dy: 0, axe: "x", attendu: 47 * T - R },
  { carte: "audun", nom: "Carrefour, par le sud", x: 37.5 * T, y: 12.5 * T, dx: 0, dy: -80, axe: "y", attendu: 11 * T + R },
  { carte: "carrefour", nom: "rayon (rangée 5), par le sud", x: 6.5 * T, y: 7.5 * T, dx: 0, dy: -80, axe: "y", attendu: 6 * T + R },
  { carte: "dernierAppartement", nom: "bureau du Propriétaire, par le sud", x: 5.5 * T, y: 5.5 * T, dx: 0, dy: -80, axe: "y", attendu: 4 * T + R }
];
for (const t of COLLISIONS) {
  await ouvre(sauvegarde(t.carte, t.x, t.y), 1200);
  await pousse(t.dx, t.dy, 2500);
  await pause(6000); // sauvegarde auto toutes les 5 s
  const s = await etat();
  const pos = s.player;
  verifie(`${t.carte} / ${t.nom} : ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu})`, s.currentMap === t.carte && pos && Math.abs(pos[t.axe] - t.attendu) < 4, `arrêt en ${pos && Math.round(pos.x)},${pos && Math.round(pos.y)} sur ${s.currentMap}`);
  await ctx.close();
}
const audun = CARTES.audun.map;
const porteDernier = audun.buildings.find((x) => x.door === "dernierAppartement");
const porteCarrefour = audun.buildings.find((x) => x.door === "carrefour");
const PORTES = [
  { carte: "audun", nom: "porte de l'immeuble -> entrée", x: porteDernier.outsideSpawn.x, y: porteDernier.outsideSpawn.y, dx: 0, dy: -80, vers: "hallImmeuble" },
  { carte: "hallImmeuble", nom: "pied de l'escalier -> Dernier appartement", x: 9.5 * T, y: 2.5 * T, dx: 0, dy: -80, vers: "dernierAppartement" },
  { carte: "dernierAppartement", nom: "sortie -> entrée de l'immeuble", x: 7.5 * T, y: 7.5 * T, dx: 0, dy: 80, vers: "hallImmeuble" },
  { carte: "hallImmeuble", nom: "sortie -> Audun-le-Tiche", x: 6.5 * T, y: 6.5 * T, dx: 0, dy: 80, vers: "audun" },
  { carte: "audun", nom: "porte du Carrefour -> magasin", x: porteCarrefour.outsideSpawn.x, y: porteCarrefour.outsideSpawn.y, dx: 0, dy: -80, vers: "carrefour" },
  { carte: "carrefour", nom: "sortie -> Audun-le-Tiche", x: 9.5 * T, y: 10.5 * T, dx: 0, dy: 80, vers: "audun" }
];
for (const t of PORTES) {
  await ouvre(sauvegarde(t.carte, t.x, t.y), 1200);
  await pousse(t.dx, t.dy, 1500);
  await pause(3000);
  const s = await etat();
  verifie(`${t.carte} / ${t.nom} : carte=${s.currentMap}`, s.currentMap === t.vers);
  await ctx.close();
}

// --- 2c. Décors tapables peints à leur place ------------------------------------------------
{
  const hall = CARTES.hallImmeuble.map;
  const pos = { x: 4.5 * T, y: 5.5 * T };
  await ouvre(sauvegarde("hallImmeuble", pos.x, pos.y));
  const cam = camera(hall, pos);
  const bx = ecran(cam, hall.mailboxes);
  await p.mouse.click(bx.x, bx.y);
  await pause(500);
  await p.screenshot({ path: join(OUT, "audun_hall_boites.png") });
  verifie("entrée : tap sur les boîtes aux lettres peintes -> dialogue (fermées sans la clé)", await texteVu("fermées à clé"));
  await ctx.close();
  const pos2 = { x: 3 * T, y: 2.5 * T };
  await ouvre(sauvegarde("hallImmeuble", pos2.x, pos2.y));
  const el = ecran(camera(hall, pos2), hall.elevator);
  await p.mouse.click(el.x, el.y);
  await pause(500);
  verifie("entrée : tap sur l'ascenseur peint -> dialogue « Ascenseur »", await texteVu("Ascenseur"));
  await ctx.close();
}

// --- 2d. Carrefour : le plant de tomate sur l'étagère ----------------------------------------
{
  const shop = CARTES.carrefour.map;
  const pos = { x: 15 * T, y: 2.5 * T };
  await ouvre(sauvegarde("carrefour", pos.x, pos.y));
  const cam = camera(shop, pos);
  const g = ecran(cam, shop.garden);
  const avant = await p.screenshot({ path: join(OUT, "audun_carrefour_plant_avant.png") });
  const nAvant = compte(avant, ["d94a3a"], g, 20);
  verifie("Carrefour : plant de tomate dessiné sur l'étagère (tomates #d94a3a)", nAvant > 20, `${nAvant} px`);
  await p.mouse.click(g.x, g.y);
  await pause(500);
  for (let i = 0; i < 6; i++) {
    const sv = await etat();
    if ((sv.inventory?.plant_tomate_cerise ?? 0) > 0) break;
    await p.mouse.click(600, 60); await pause(400);
  }
  await pause(6000);
  const s = await etat();
  const apres = await p.screenshot({ path: join(OUT, "audun_carrefour_plant_apres.png") });
  verifie("Carrefour : tap sur l'étagère -> plant_tomate_cerise dans le Sac", (s.inventory?.plant_tomate_cerise ?? 0) === 1, JSON.stringify(s.inventory));
  verifie("Carrefour : une fois pris, le plant n'est plus dessiné", compte(apres, ["d94a3a"], g, 20) === 0);
  await ctx.close();
  await ouvre(sauvegarde("carrefour", pos.x, pos.y, { plant_tomate_cerise: 1 }));
  verifie("Carrefour : plant déjà pris au chargement -> étagère vide", compte(await p.screenshot(), ["d94a3a"], g, 20) === 0);
  await ctx.close();
}

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
