// Test de fumée des huit pièces peintes de la maison de ChatChoux et Choupisson
// (jardin et salle de bain ajoutés le 09/10/2026 : cultures du potager,
// trampoline, clôture, baignoire, douche, porte-fenêtre, porte du couloir)
// (Est de la Moselle frontalière) : salon, couloir de l'étage, chambre du
// couple, chambre de Poulpette, deuxième chambre, bureau.
//
// Partie 1 (Node) : chaque PNG livré a exactement la taille de sa pièce en
// unités monde (classe du jeu × 32) et celle déclarée dans Sprites.ts ; les
// teintes des PNJ que les tests comptent à l'écran (placeholders de ChatChoux
// et Choupisson, Bébé-Poulpette, Petit-Choupisson) n'apparaissent sur aucune
// carte ; le bureau garde ses aplats #15171a (PC fixe) et #8a9096 (portable).
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) :
//   - chaque pièce se charge en mode peint (planche chargée, plus aucune
//     couleur de tuile placeholder à l'écran), captures avec le PNJ posé ;
//   - PNJ lisibles sur leur fond (pixels de leur teinte comptés) et un tap sur
//     chacun ouvre son dialogue ;
//   - à la marche (joystick) : collisions contre la table, le canapé, la
//     cuisine, le mur du couloir, les étagères et bureaux ; les lits restent
//     praticables ; passages : escalier salon <-> couloir, cinq portes du
//     couloir, sortie de chaque pièce, porte-fenêtre du jardin, porte d'entrée ;
//   - aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : moselle_int_*.png. CARTES=salonMoselle,... limite
// le test à quelques pièces (itération).
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_interieurs_moselle.mjs"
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
const tmp = mkdtempSync(join(tmpdir(), "interieurs-moselle-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export * from ${src("world/MoselleInterieurs.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { TILE_COLORS, Tile } from ${src("constants.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const TOUTES = {
  salonMoselle: { map: new M.SalonMoselleInterior(), png: "map_salon_moselle.png", sprite: "map_salon_moselle" },
  couloirMoselle: { map: new M.CouloirMoselleInterior(), png: "map_couloir_moselle.png", sprite: "map_couloir_moselle" },
  chambreCouple: { map: new M.ChambreCoupleInterior(), png: "map_chambre_couple.png", sprite: "map_chambre_couple" },
  chambrePoulpette: { map: new M.ChambrePoulpetteInterior(), png: "map_chambre_poulpette.png", sprite: "map_chambre_poulpette" },
  deuxiemeChambre: { map: new M.DeuxiemeChambreInterior(), png: "map_deuxieme_chambre.png", sprite: "map_deuxieme_chambre" },
  bureauMoselle: { map: new M.BureauMoselleInterior(), png: "map_bureau_moselle.png", sprite: "map_bureau_moselle" },
  jardinMoselle: { map: new M.JardinMoselleInterior(), png: "map_jardin_moselle.png", sprite: "map_jardin_moselle" },
  salleDeBain: { map: new M.SalleDeBainInterior(), png: "map_salle_de_bain.png", sprite: "map_salle_de_bain" }
};
const FILTRE = (process.env.CARTES || "").split(",").filter(Boolean);
const CARTES = Object.fromEntries(Object.entries(TOUTES).filter(([id]) => !FILTRE.length || FILTRE.includes(id)));
const actif = (id) => id in CARTES;

// teintes des PNJ comptées par les tests de fumée (smoke_moselle.mjs et ici)
const PNJ = {
  // robe de ChatChoux et bande orange du t-shirt de Choupisson (sprites livrés), plus les teintes de leurs placeholders
  chatchoux: ["c3d1db"], choupisson: ["e89a32"],
  placeholders: ["c77dba", "4a8fb8"],
  bebe: ["f08a3c", "ffb36e", "d66c2c"],
  petit: ["d6a66c", "8a5c34", "f1d9b4", "fcefd8", "5a3820", "b98451"]
};
const hexOf = (px, q) => (px[q] << 16) | (px[q + 1] << 8) | px[q + 2];

// --- 1. Planches livrées -------------------------------------------------------------------
const interditesCartes = new Set([...PNJ.chatchoux, ...PNJ.choupisson, ...PNJ.placeholders, ...PNJ.bebe, ...PNJ.petit].map((h) => parseInt(h, 16)));
for (const [id, c] of Object.entries(CARTES)) {
  const { width, height, pixels } = decodePng(readFileSync(join(racine, "public/assets", c.png)));
  const def = M.SPRITES[c.sprite];
  const w = c.map.width * T, h = c.map.height * T;
  verifie(`${c.png} : ${width}×${height} = pièce ${id} (${w}×${h}) = Sprites.ts`, width === w && height === h && def.frameWidth === w && def.drawWidth === w && def.frameHeight === h && def.drawHeight === h);
  let n = 0, carotteHors = 0;
  const parTeinte = new Map();
  for (let q = 0; q < pixels.length; q += 4) {
    const v = hexOf(pixels, q);
    // jardin : #f08a3c (Bébé-Poulpette, absente du jardin) est permise sur les seules carottes du potager (compté par smoke_moselle.mjs)
    if (interditesCartes.has(v) && !(id === "jardinMoselle" && v === 0xf08a3c)) n++;
    if (id === "jardinMoselle" && v === 0xf08a3c) {
      const x = (q / 4) % width, y = Math.floor(q / 4 / width);
      if (x < 544 || x > 607 || y < 288 || y > 351) carotteHors++;
    }
    parTeinte.set(v, (parTeinte.get(v) || 0) + 1);
  }
  verifie(`${c.png} : aucune teinte des PNJ (ils ressortent sur la carte)`, n === 0, `${n} px`);
  if (id === "jardinMoselle") {
    const cultures = ["d63a2e", "a6e06a", "f08a3c", "b9d65a"].map((h) => parTeinte.get(parseInt(h, 16)) || 0);
    verifie("map_jardin_moselle : les quatre cultures du potager peintes (#d63a2e #a6e06a #f08a3c #b9d65a, > 40 px chacune), #f08a3c sur les seules carottes", cultures.every((k) => k > 40) && carotteHors === 0, `${cultures.join("/")} px, ${carotteHors} px de #f08a3c hors des carottes`);
  }
  if (id === "bureauMoselle") {
    const noir = parTeinte.get(0x15171a) || 0, gris = parTeinte.get(0x8a9096) || 0;
    verifie("map_bureau_moselle : PC fixe #15171a et portable #8a9096 en aplats (> 100 px chacun)", noir > 100 && gris > 100, `${noir} / ${gris} px`);
  }
}

// --- navigateur -----------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
function sauvegarde(carte, x, y) {
  return {
    version: M.SAVE_VERSION,
    currentMap: carte,
    player: { x, y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, cle_boite_aux_lettres: 1, lettre_hotel_soller: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "done", step: 4 },
      capMajorque: { stage: "done", step: 5 },
      capMoselle: { stage: "done", step: 2 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun", "proprietaire"], seenSkillToast: true, boatUnlocked: true, seen: [] },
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
    if (cibles.has(hexOf(pixels, (y * width + x) * 4))) n++;
  }
  return n;
}
// couleurs du rendu par tuiles (placeholders) : absentes en mode peint
const hexTuile = (t) => M.TILE_COLORS[t].slice(1).toLowerCase();
const TUILES_COMMUNES = [M.Tile.Floor, M.Tile.WallWhite, M.Tile.Exit, M.Tile.DoorRoom, M.Tile.DoorStairs].map(hexTuile);
const PLACEHOLDERS = {
  salonMoselle: TUILES_COMMUNES.concat([M.Tile.TvStand, M.Tile.Sofa, M.Tile.Chair, M.Tile.Shelf, M.Tile.KitchenUnit, M.Tile.DinerTable].map(hexTuile), ["0e1114"]),
  couloirMoselle: TUILES_COMMUNES,
  chambreCouple: TUILES_COMMUNES.concat([M.Tile.Bed, M.Tile.Shelf].map(hexTuile), ["f2e6c8", "c8d8e8"]),
  chambrePoulpette: TUILES_COMMUNES.concat([M.Tile.SeaRug, M.Tile.Bed, M.Tile.Shelf].map(hexTuile)),
  deuxiemeChambre: TUILES_COMMUNES.concat([M.Tile.Bed, M.Tile.StudyDesk].map(hexTuile)),
  bureauMoselle: TUILES_COMMUNES.concat([M.Tile.StudyDesk].map(hexTuile), ["b6bcc2"]),
  jardinMoselle: TUILES_COMMUNES.concat([M.Tile.Grass, M.Tile.Flower, M.Tile.Hedge, M.Tile.Tree, M.Tile.WarmPavement, M.Tile.TableWhite, M.Tile.Chair, M.Tile.KitchenUnit, M.Tile.Trampoline, M.Tile.DirtPath, M.Tile.VegTomato].map(hexTuile)),
  salleDeBain: TUILES_COMMUNES.concat([M.Tile.MarbleFloor, M.Tile.Bathtub, M.Tile.Shower, M.Tile.KitchenUnit].map(hexTuile))
};
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });

// --- 2a. Chaque pièce en mode peint, PNJ lisibles, tap sur les PNJ ---------------------------------
const VUES = [
  ["salonMoselle", centre(9, 3), "salon_haut"],
  ["salonMoselle", centre(12, 13), "salon_bas", [["chatchoux", "chatchouxSpot", "ChatChoux"], ["choupisson", "choupissonSpot", "Choupisson"]]],
  ["couloirMoselle", centre(6, 3), "couloir_ouest"],
  ["couloirMoselle", centre(16, 3), "couloir_est"],
  ["chambreCouple", centre(9, 8), "chambre_couple", [["bebe", "bebeSpot", "Bébé-Poulpette"]]],
  ["chambrePoulpette", centre(7, 6), "chambre_poulpette"],
  ["deuxiemeChambre", centre(7, 7), "deuxieme_chambre", [["petit", "petitSpot", "Petit-Choupisson"]]],
  ["bureauMoselle", centre(7, 6), "bureau"],
  ["jardinMoselle", centre(6, 13), "jardin_terrasse"],
  ["jardinMoselle", centre(19, 13), "jardin_potager"],
  ["jardinMoselle", centre(24, 11), "jardin_pommier"],
  ["salleDeBain", centre(6, 6), "salle_de_bain"]
];
for (const [id, pos, nom, pnjs = []] of VUES) {
  if (!actif(id)) continue;
  const carte = CARTES[id].map;
  await ouvre(sauvegarde(id, pos.x, pos.y));
  const buf = await p.screenshot({ path: join(OUT, `moselle_int_${nom}.png`) });
  verifie(`${nom} : planche ${CARTES[id].png} chargée`, (await charges()).includes(CARTES[id].png));
  const n = compte(buf, PLACEHOLDERS[id]);
  verifie(`${nom} : pièce peinte (plus aucune couleur de tuile placeholder)`, n === 0, `${n} px`);
  const cam = camera(carte, pos);
  for (const [cle, spot, nomPnj] of pnjs) {
    const sp = ecran(cam, carte[spot]);
    const vus = compte(buf, PNJ[cle], sp, 40);
    verifie(`${nom} : ${nomPnj} lisible sur son fond (${vus} px de sa teinte autour de lui)`, vus > 150, `${vus} px`);
    // un tap sur le PNJ ouvre son dialogue
    await p.mouse.click(sp.x, sp.y);
    await pause(600);
    verifie(`${nom} : tap sur ${nomPnj} -> dialogue`, await texteVu(nomPnj));
    for (let i = 0; i < 8; i++) { await p.mouse.click(600, 90); await pause(250); }
  }
  await ctx.close();
}

// --- 2b. Collisions, à la marche ------------------------------------------------------------
const COLLISIONS = [
  { carte: "salonMoselle", nom: "table à manger, par le sud", x: 12.5 * T, y: 12.6 * T, dx: 0, dy: -80, axe: "y", attendu: 11 * T + R },
  { carte: "salonMoselle", nom: "canapé, par l'est", x: 7.5 * T, y: 6.5 * T, dx: -80, dy: 0, axe: "x", attendu: 6 * T + R },
  { carte: "salonMoselle", nom: "plan de travail, par le sud", x: 16.5 * T, y: 3.4 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { carte: "couloirMoselle", nom: "mur nord entre deux portes", x: 5.5 * T, y: 3.5 * T, dx: 0, dy: -80, axe: "y", attendu: T + R },
  { carte: "chambreCouple", nom: "étagère du couple, par le sud", x: 3.5 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { carte: "chambrePoulpette", nom: "étagère, par le sud", x: 2.5 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { carte: "deuxiemeChambre", nom: "petit bureau, par le sud", x: 10.5 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { carte: "bureauMoselle", nom: "grand bureau, par le sud", x: 6.5 * T, y: 5.5 * T, dx: 0, dy: -80, axe: "y", attendu: 3 * T + R },
  // les lits ne sont pas solides (Tile.Bed hors de SOLID_TILES) : on monte jusqu'au mur du haut
  { carte: "chambreCouple", nom: "lit king size praticable, jusqu'au mur", x: 13.5 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: T + R },
  { carte: "jardinMoselle", nom: "trampoline, par le sud", x: 22.5 * T, y: 18.5 * T, dx: 0, dy: -80, axe: "y", attendu: 17 * T + R },
  { carte: "jardinMoselle", nom: "clôture du potager, par le sud", x: 17.5 * T, y: 13.5 * T, dx: 0, dy: -80, axe: "y", attendu: 12 * T + R },
  { carte: "jardinMoselle", nom: "table, par l'est", x: 9.5 * T, y: 11.5 * T, dx: -80, dy: 0, axe: "x", attendu: 8 * T + R },
  { carte: "salleDeBain", nom: "baignoire, par le sud", x: 2.5 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { carte: "salleDeBain", nom: "douche, par l'ouest", x: 7.5 * T, y: 2.5 * T, dx: 80, dy: 0, axe: "x", attendu: 9 * T - R }
];
for (const t of COLLISIONS) {
  if (!actif(t.carte)) continue;
  await ouvre(sauvegarde(t.carte, t.x, t.y), 1200);
  await pousse(t.dx, t.dy, 2500);
  await pause(6000); // sauvegarde auto toutes les 5 s
  const s = await etat();
  const pos = s.player;
  verifie(`${t.carte} / ${t.nom} : ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu})`, s.currentMap === t.carte && pos && Math.abs(pos[t.axe] - t.attendu) < 4, `arrêt en ${pos && Math.round(pos.x)},${pos && Math.round(pos.y)} sur ${s.currentMap}`);
  await ctx.close();
}

// --- 2c. Passages : escalier, portes du couloir, sorties, jardin, porte d'entrée ----------------
const couloir = TOUTES.couloirMoselle.map;
const PORTES = [
  { carte: "salonMoselle", nom: "escalier -> couloir de l'étage", x: 20.5 * T, y: 1.6 * T, dx: 0, dy: -80, vers: "couloirMoselle" },
  { carte: "salonMoselle", nom: "porte-fenêtre -> jardin", x: 22.4 * T, y: 8.5 * T, dx: 80, dy: 0, vers: "jardinMoselle" },
  { carte: "salonMoselle", nom: "porte d'entrée -> dehors", x: 12.5 * T, y: 13.6 * T, dx: 0, dy: 80, vers: "moselle" },
  { carte: "couloirMoselle", nom: "escalier -> salon", x: 2.5 * T, y: 4.4 * T, dx: 0, dy: 80, vers: "salonMoselle" },
  { carte: "jardinMoselle", nom: "porte-fenêtre -> salon", x: 1.5 * T, y: 12.5 * T, dx: -80, dy: 0, vers: "salonMoselle" }
];
for (const d of couloir.doors) {
  if (!actif(d.id)) continue;
  PORTES.push({ carte: "couloirMoselle", nom: `porte (${d.tx}, 0) -> ${d.id}`, x: (d.tx + 0.5) * T, y: 1.6 * T, dx: 0, dy: -80, vers: d.id });
  const m = TOUTES[d.id].map;
  PORTES.push({ carte: d.id, nom: "sortie -> couloir", x: (Math.floor(m.width / 2) + 0.5) * T, y: (m.height - 1.6) * T, dx: 0, dy: 80, vers: "couloirMoselle" });
}
for (const t of PORTES) {
  if (!actif(t.carte) && !actif(t.vers)) continue;
  await ouvre(sauvegarde(t.carte, t.x, t.y), 1200);
  await pousse(t.dx, t.dy, 1500);
  await pause(3000);
  const s = await etat();
  verifie(`${t.carte} / ${t.nom} : carte=${s.currentMap}`, s.currentMap === t.vers);
  await ctx.close();
}

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
