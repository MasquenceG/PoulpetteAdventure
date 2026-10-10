// Test de fumée des cartes peintes de Port de Sóller (extérieur, hall de
// l'Hôtel, chambre 44, Restaurant de paëlla) et de la paëlla posée sur la
// table du restaurant (prop_paella).
//
// Partie 1 (Node) : chaque PNG livré a exactement la taille de sa carte en
// unités monde (classe du jeu × 32) et celle déclarée dans Sprites.ts ; les
// teintes des sprites que les tests de fumée comptent à l'écran (Méduse,
// Touriste, Serveuse, Bébé-Poulpette) n'apparaissent sur aucune des quatre
// cartes.
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) :
//   - chaque carte se charge en mode peint (planche chargée, plus aucune
//     couleur de tuile placeholder à l'écran) ;
//   - Méduse (dans l'eau), Touriste, Bébé-Poulpette et Serveuse restent
//     visibles sur les cartes peintes (leurs teintes de base à l'écran) ;
//   - à la marche (joystick) : collisions contre l'Hôtel, un palmier, la mer,
//     une maison, le mur d'enceinte, une porte fermée du hall et une table du
//     restaurant ; portes qui fonctionnent (Sóller -> hall -> chambre 44 et
//     retour, hall -> Sóller, Sóller -> restaurant et retour) ;
//   - l'arrêt de bus (prop_bus) est posé par le moteur à sa case ;
//   - restaurant : la paëlla est dessinée sur la table, un tap la met dans le
//     Sac, et elle n'est pas dessinée si elle est déjà prise au chargement ;
//   - aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : soller_*.png.
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte_soller.mjs"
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
const tmp = mkdtempSync(join(tmpdir(), "carte-soller-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Soller } from ${src("world/Soller.ts")};
export { HotelSollerInterior } from ${src("world/HotelSollerInterior.ts")};
export { Chambre44Interior } from ${src("world/Chambre44Interior.ts")};
export { RestaurantPaellaInterior } from ${src("world/RestaurantPaellaInterior.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { TILE_COLORS, Tile } from ${src("constants.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const CARTES = {
  soller: { map: new M.Soller(), png: "map_soller.png", sprite: "map_soller" },
  hotelSoller: { map: new M.HotelSollerInterior(), png: "map_hotel_soller.png", sprite: "map_hotel_soller" },
  chambre44: { map: new M.Chambre44Interior(), png: "map_chambre44.png", sprite: "map_chambre44" },
  restaurantPaella: { map: new M.RestaurantPaellaInterior(), png: "map_restaurant_paella.png", sprite: "map_restaurant_paella" }
};
// teintes de base des sprites comptées à l'écran par les tests de fumée
const MEDUSE = "c8a8e8", TOURISTE = "7fb4d9", SERVEUSE = "d9d4c8", BEBE = "f08a3c";
const PAELLA = "ecb83a"; // riz au safran de prop_paella (aussi dans la grande poêle de la cuisine, loin de la table)

// --- 1. Planches livrées --------------------------------------------------------------
for (const [id, c] of Object.entries(CARTES)) {
  const { width, height, pixels } = decodePng(readFileSync(join(racine, "public/assets", c.png)));
  const def = M.SPRITES[c.sprite];
  const w = c.map.width * T, h = c.map.height * T;
  verifie(`${c.png} : ${width}×${height} = carte ${id} (${w}×${h}) = Sprites.ts`, width === w && height === h && def.frameWidth === w && def.drawWidth === w && def.frameHeight === h && def.drawHeight === h);
  const interdites = [MEDUSE, TOURISTE, SERVEUSE, BEBE].map((x) => parseInt(x, 16));
  let n = 0;
  for (let q = 0; q < pixels.length; q += 4) if (interdites.includes((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2])) n++;
  verifie(`${c.png} : aucune teinte réservée aux sprites (Méduse, Touriste, Serveuse, Bébé-Poulpette)`, n === 0, `${n} px`);
}
{
  const { width, height } = decodePng(readFileSync(join(racine, "public/assets/prop_paella.png")));
  verifie(`prop_paella.png : ${width}×${height} (32×22, comme Sprites.ts)`, width === 32 && height === 22 && M.SPRITES.prop_paella.frameWidth === 32 && M.SPRITES.prop_paella.drawHeight === 22);
}

// --- navigateur -------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
  "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:audun", "audun_arrivee",
  "map:hallImmeuble", "map:dernierAppartement", "map:carrefour", "map:soller", "soller_arrivee", "map:hotelSoller",
  "map:chambre44", "map:restaurantPaella"];
function sauvegarde(carte, x, y, inv = {}, step = 2) {
  return {
    version: M.SAVE_VERSION,
    currentMap: carte,
    player: { x, y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, cle_boite_aux_lettres: 1, lettre_hotel_soller: 1, plant_tomate_cerise: 1, ...inv },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "done", step: 5 },
      capMajorque: { stage: "active", step }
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
  }, [save]);
  p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
  await p.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(attente);
}
const pause = (ms) => p.waitForTimeout(ms);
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
  soller: [M.Tile.WarmPavement, M.Tile.OchreWall, M.Tile.Sand, M.Tile.Water].map(hexTuile).concat(["8a5a33"]),
  hotelSoller: [M.Tile.MarbleFloor, M.Tile.DoorClosed].map(hexTuile),
  chambre44: [M.Tile.Rug, M.Tile.Bed].map(hexTuile),
  restaurantPaella: [M.Tile.PaellaTable, M.Tile.PaellaPan].map(hexTuile).concat(["c94f4f"])
};

// --- 2a. Chaque carte en mode peint, personnages visibles -----------------------------------
const soller = CARTES.soller.map;
const VUES_CARTES = [
  ["soller", 16 * T, 22.5 * T, "soller_baie", [[MEDUSE, { x: 7.5 * T, y: 22.5 * T }, "Méduse dans l'eau"], [TOURISTE, { x: 24.5 * T, y: 22.5 * T }, "Touriste sur la placette"]]],
  ["soller", 35.5 * T, 21 * T, "soller_hotel", []],
  ["soller", 22.5 * T, 35 * T, "soller_restaurant", []],
  ["soller", 50 * T, 38 * T, "soller_bus", []],
  ["soller", 30 * T, 6 * T, "soller_nord", []],
  ["hotelSoller", 8.5 * T, 6.5 * T, "soller_hall", []],
  ["chambre44", 5.5 * T, 5.5 * T, "soller_chambre44", [[BEBE, null, "Bébé-Poulpette"]]],
  ["restaurantPaella", 8.5 * T, 8.5 * T, "soller_restaurant_interieur", [[SERVEUSE, null, "Serveuse"]]]
];
for (const [id, x, y, nom, persos] of VUES_CARTES) {
  await ouvre(sauvegarde(id, x, y));
  const buf = await p.screenshot({ path: join(OUT, `${nom}.png`) });
  verifie(`${nom} : planche ${CARTES[id].png} chargée`, (await charges()).includes(CARTES[id].png));
  const n = compte(buf, PLACEHOLDERS[id]);
  verifie(`${nom} : carte peinte (plus aucune couleur de tuile placeholder)`, n === 0, `${n} px`);
  const cam = camera(CARTES[id].map, { x, y });
  for (const [hex, w, quoi] of persos) {
    const k = w ? compte(buf, [hex], ecran(cam, w), 40) : compte(buf, [hex]);
    verifie(`${nom} : ${quoi} visible (#${hex})`, k > 30, `${k} px`);
  }
  if (nom === "soller_bus") verifie("soller : arrêt de bus (prop_bus) posé par le moteur", (await charges()).includes("prop_bus.png"));
  await ctx.close();
}

// --- 2b. Collisions et portes, à la marche ------------------------------------------------
const hall = CARTES.hotelSoller.map;
let porteFermee = -1;
for (let x = 0; x < hall.width; x++) if (hall.get(x, 0) === M.Tile.DoorClosed) { porteFermee = x; break; }
verifie("hall : au moins une porte de chambre fermée dans la grille", porteFermee >= 0, `colonne ${porteFermee}`);
const resto = CARTES.restaurantPaella.map;
const COLLISIONS = [
  { carte: "soller", nom: "Hôtel, par le sud (hors porte)", x: 32.5 * T, y: 21.5 * T, dx: 0, dy: -80, axe: "y", attendu: 20 * T + R },
  { carte: "soller", nom: "palmier en pot (19,10), par le sud", x: 19.5 * T, y: 12 * T, dx: 0, dy: -80, axe: "y", attendu: 11 * T + R },
  // hauts-fonds : on y entre, l'eau profonde (colonne 10 à la ligne 22) bloque à 11 * T + R
  { carte: "soller", nom: "la mer : hauts-fonds praticables, bloquée par l'eau profonde", x: 16.5 * T, y: 22.5 * T, dx: -80, dy: 0, axe: "x", attendu: 11 * T + R, ms: 5000 },
  { carte: "soller", nom: "maison (34..42, 4..9), par le sud", x: 38.5 * T, y: 11.5 * T, dx: 0, dy: -80, axe: "y", attendu: 10 * T + R },
  { carte: "soller", nom: "mur d'enceinte est", x: 57 * T, y: 30.5 * T, dx: 80, dy: 0, axe: "x", attendu: 59 * T - R },
  { carte: "hotelSoller", nom: `porte fermée (colonne ${porteFermee})`, x: (porteFermee + 0.5) * T, y: 2.5 * T, dx: 0, dy: -80, axe: "y", attendu: 1 * T + R }
];
for (const t of COLLISIONS) {
  await ouvre(sauvegarde(t.carte, t.x, t.y), 1200);
  await pousse(t.dx, t.dy, t.ms ?? 2500);
  await pause(6000); // sauvegarde auto toutes les 5 s
  const s = await etat();
  const pos = s.player;
  verifie(`${t.carte} / ${t.nom} : ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu})`, s.currentMap === t.carte && pos && Math.abs(pos[t.axe] - t.attendu) < 4, `arrêt en ${pos && Math.round(pos.x)},${pos && Math.round(pos.y)} sur ${s.currentMap}`);
  await ctx.close();
}
const porteHotel = soller.buildings.find((x) => x.door === "hotel");
const porteResto = soller.buildings.find((x) => x.door === "restaurant");
const PORTES = [
  { carte: "soller", nom: "porte de l'Hôtel -> hall", x: porteHotel.outsideSpawn.x, y: porteHotel.outsideSpawn.y, dx: 0, dy: -80, vers: "hotelSoller", inv: { paella_poulet: 1 } },
  { carte: "soller", nom: "porte de l'Hôtel SANS la paëlla : reste fermée (aucun changement de carte)", x: porteHotel.outsideSpawn.x, y: porteHotel.outsideSpawn.y, dx: 0, dy: -80, vers: "soller" },
  { carte: "hotelSoller", nom: "porte 44 -> chambre 44", x: hall.returnFromChambre.x, y: hall.returnFromChambre.y, dx: 0, dy: -80, vers: "chambre44", inv: { paella_poulet: 1 } },
  { carte: "chambre44", nom: "sortie -> hall", x: CARTES.chambre44.map.spawn.x, y: CARTES.chambre44.map.spawn.y, dx: 0, dy: 80, vers: "hotelSoller" },
  { carte: "hotelSoller", nom: "sortie -> Port de Sóller", x: hall.spawn.x, y: hall.spawn.y, dx: 0, dy: 80, vers: "soller" },
  { carte: "soller", nom: "porte du restaurant -> salle", x: porteResto.outsideSpawn.x, y: porteResto.outsideSpawn.y, dx: 0, dy: -80, vers: "restaurantPaella" },
  { carte: "restaurantPaella", nom: "sortie -> Port de Sóller", x: resto.spawn.x, y: resto.spawn.y, dx: 0, dy: 80, vers: "soller" }
];
for (const t of PORTES) {
  await ouvre(sauvegarde(t.carte, t.x, t.y, t.inv ?? {}), 1200);
  await pousse(t.dx, t.dy, 1500);
  await pause(3000);
  const s = await etat();
  verifie(`${t.carte} / ${t.nom} : carte=${s.currentMap}`, s.currentMap === t.vers);
  await ctx.close();
}

// --- 2c. Restaurant : la paëlla sur la table ------------------------------------------------
{
  const pos = { x: resto.paellaTable.x, y: resto.paellaTable.y + 2 * T };
  await ouvre(sauvegarde("restaurantPaella", pos.x, pos.y));
  const cam = camera(resto, pos);
  const tbl = ecran(cam, { x: resto.paellaTable.x, y: resto.paellaTable.y - 13 });
  const avant = await p.screenshot({ path: join(OUT, "soller_paella_avant.png") });
  const nAvant = compte(avant, [PAELLA], tbl, 16);
  verifie(`restaurant : paëlla dessinée sur la table (#${PAELLA})`, nAvant > 40, `${nAvant} px`);
  const tap = ecran(cam, resto.paellaTable);
  await p.mouse.click(tap.x, tap.y);
  await pause(500);
  await p.screenshot({ path: join(OUT, "soller_paella_dialogue.png") });
  for (let i = 0; i < 10; i++) { await p.mouse.click(600, 60); await pause(400); }
  await pause(6000);
  const s = await etat();
  verifie("restaurant : tap sur la table -> paella_poulet dans le Sac", (s.inventory?.paella_poulet ?? 0) === 1, JSON.stringify(s.inventory));
  await ctx.close();
  await ouvre(sauvegarde("restaurantPaella", pos.x, pos.y, { paella_poulet: 1 }, 3));
  const apres = await p.screenshot({ path: join(OUT, "soller_paella_apres.png") });
  verifie("restaurant : paëlla déjà prise au chargement -> table vide", compte(apres, [PAELLA], tbl, 16) === 0);
  await ctx.close();
}

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
