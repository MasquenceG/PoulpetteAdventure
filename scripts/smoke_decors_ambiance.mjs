// Test de fumée des décors tapables d'ambiance (`world/Decors.ts`, textes
// `text/ambiance.ts`), toutes cartes.
//
// Partie 1 (Node, vrai code du jeu bundlé avec esbuild) :
//   - chaque décor a sa réplique (une phrase <= 120 caractères), chaque réplique
//     son décor ; la zone tient dans la carte ;
//   - atteignabilité : pour chaque décor, un point libre, atteignable à pied
//     depuis le point d'arrivée de la carte, se trouve à portée de l'objet ;
//   - chevauchements avec les taps existants (DLR_DECORS, voitures, objets de la
//     maison de la Moselle, meubles à dialogue) : listés en INFO (ils gardent la
//     priorité, voir la partie 2).
// Partie 2 (Chromium, émulation téléphone 915x412) : Poulpette est placée à
//   portée (sauvegarde), un tap aux coordonnées du décor ouvre la boîte avec le
//   titre et la réplique attendus. Échantillon : extérieur (chêne, panneaux
//   solaires, pommier du jardin, cabane), mur nord (étagère de la maison, salle
//   de bain), zone solide (frigos, canapé). Tap hors zone et trop loin : rien ;
//   le lit et le bureau du PC (taps existants) gardent la priorité ; rien dans
//   la sauvegarde ; aucune erreur console.
//
// Recette (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_decors_ambiance.mjs"
import { chromium } from "playwright-core";
import { build } from "esbuild";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const T = 32;
const R = 12; // Player.radius
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const URL_JEU = process.env.GAME_URL || "http://127.0.0.1:4173/";

const erreurs = [];
let echecs = 0;
let nOk = 0;
function verifie(nom, ok, detail = "") {
  if (typeof nom !== "string") throw new Error("verifie : le nom doit être une chaîne (arguments inversés ?)");
  if (ok) nOk++;
  else echecs++;
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
}

// --- Vraies classes du jeu, bundlées pour Node -----------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "decors-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { AMBIANCE_DECORS } from ${src("world/Decors.ts")};
export { AMBIANCE_TEXT } from ${src("text/ambiance.ts")};
export { DLR_DECORS, Dlr } from ${src("world/Dlr.ts")};
export { Moselle, MOSELLE_CAR_TAPS } from ${src("world/Moselle.ts")};
export { MAISON_OBJETS } from ${src("world/MaisonObjets.ts")};
export { GuilisIsland } from ${src("world/GuilisIsland.ts")};
export { DodoIsland } from ${src("world/DodoIsland.ts")};
export { HomeInterior } from ${src("world/HomeInterior.ts")};
export { Normandie } from ${src("world/Normandie.ts")};
export { ApartmentInterior } from ${src("world/ApartmentInterior.ts")};
export { EsigelecHallInterior } from ${src("world/EsigelecHallInterior.ts")};
export { RotomagusInterior } from ${src("world/RotomagusInterior.ts")};
export { LuxembourgVille } from ${src("world/LuxembourgVille.ts")};
export { AppartementMiteuxInterior } from ${src("world/AppartementMiteuxInterior.ts")};
export { AppartementMiteuxChambreInterior } from ${src("world/AppartementMiteuxChambreInterior.ts")};
export { LaboMecatroniqueInterior } from ${src("world/LaboMecatroniqueInterior.ts")};
export { AirbnbHumideInterior } from ${src("world/AirbnbHumideInterior.ts")};
export { Audun } from ${src("world/Audun.ts")};
export { ImmeubleAudunInterior } from ${src("world/ImmeubleAudunInterior.ts")};
export { DernierAppartementInterior } from ${src("world/DernierAppartementInterior.ts")};
export { CarrefourInterior } from ${src("world/CarrefourInterior.ts")};
export { BoulangerieAudunInterior } from ${src("world/BoulangerieAudunInterior.ts")};
export { Soller } from ${src("world/Soller.ts")};
export { HotelSollerInterior } from ${src("world/HotelSollerInterior.ts")};
export { RestaurantPaellaInterior } from ${src("world/RestaurantPaellaInterior.ts")};
export { SalonMoselleInterior, JardinMoselleInterior, CouloirMoselleInterior, ChambreCoupleInterior, ChambrePoulpetteInterior, DeuxiemeChambreInterior, BureauMoselleInterior, SalleDeBainInterior } from ${src("world/MoselleInterieurs.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const { AMBIANCE_DECORS: DECORS, AMBIANCE_TEXT: TEXTES } = M;

const FABRIQUES = {
  guilis: () => new M.GuilisIsland(), dodo: () => new M.DodoIsland(), maison: () => new M.HomeInterior(1),
  normandie: () => new M.Normandie(), appartement: () => new M.ApartmentInterior(), esigelecHall: () => new M.EsigelecHallInterior(),
  rotomagus: () => new M.RotomagusInterior(), luxembourg: () => new M.LuxembourgVille(),
  appartementMiteux: () => new M.AppartementMiteuxInterior(), appartementMiteuxChambre: () => new M.AppartementMiteuxChambreInterior(),
  dlr: () => new M.Dlr(), laboMecatronique: () => new M.LaboMecatroniqueInterior(), airbnbHumide: () => new M.AirbnbHumideInterior(),
  audun: () => new M.Audun(), hallImmeuble: () => new M.ImmeubleAudunInterior(), dernierAppartement: () => new M.DernierAppartementInterior(),
  carrefour: () => new M.CarrefourInterior(), boulangerieAudun: () => new M.BoulangerieAudunInterior(),
  soller: () => new M.Soller(), hotelSoller: () => new M.HotelSollerInterior(), restaurantPaella: () => new M.RestaurantPaellaInterior(),
  moselle: () => new M.Moselle(), salonMoselle: () => new M.SalonMoselleInterior(), jardinMoselle: () => new M.JardinMoselleInterior(),
  couloirMoselle: () => new M.CouloirMoselleInterior(), chambreCouple: () => new M.ChambreCoupleInterior(),
  chambrePoulpette: () => new M.ChambrePoulpetteInterior(), deuxiemeChambre: () => new M.DeuxiemeChambreInterior(),
  bureauMoselle: () => new M.BureauMoselleInterior(), salleDeBain: () => new M.SalleDeBainInterior()
};
const cartes = {};
const carte = (id) => (cartes[id] ??= FABRIQUES[id]());

// Flood fill (pas de 4 px, cercle de rayon R) depuis le point d'arrivée de la carte
const STEP = 4;
const accessibles = {};
function flood(id) {
  if (accessibles[id]) return accessibles[id];
  const m = carte(id);
  const W = Math.ceil((m.width * T) / STEP), H = Math.ceil((m.height * T) / STEP);
  const vu = new Uint8Array(W * H);
  const q = [];
  const s = [Math.round(m.spawn.x / STEP), Math.round(m.spawn.y / STEP)];
  vu[s[1] * W + s[0]] = 1;
  q.push(s);
  for (let i = 0; i < q.length; i++) {
    const [x, y] = q[i];
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= W || ny >= H || vu[ny * W + nx]) continue;
      if (m.collides(nx * STEP, ny * STEP, R)) continue;
      vu[ny * W + nx] = 1;
      q.push([nx, ny]);
    }
  }
  return (accessibles[id] = { vu, W, H });
}
const distRect = (d, x, y) => Math.hypot(Math.max(d.x0 - x, 0, x - d.x1), Math.max(d.y0 - y, 0, y - d.y1));
/** Un point de stationnement libre, atteignable, à portée de l'objet et tapable (le plus proche du centre). */
function pointAppui(d) {
  const m = carte(d.map);
  const f = flood(d.map);
  const cx = (d.x0 + d.x1) / 2, cy = (d.y0 + d.y1) / 2;
  let best = null;
  for (let y = Math.max(0, d.y0 - d.reach); y <= d.y1 + d.reach; y += STEP) {
    for (let x = Math.max(0, d.x0 - d.reach); x <= d.x1 + d.reach; x += STEP) {
      if (x >= m.width * T || y >= m.height * T) continue;
      if (distRect(d, x, y) > d.reach - 1) continue;
      if (!f.vu[Math.round(y / STEP) * f.W + Math.round(x / STEP)]) continue;
      const dist = Math.hypot(x - cx, y - cy);
      if (!best || dist < best.dist) best = { x, y, dist };
    }
  }
  return best;
}

// =============================================================================
console.log("--- Partie 1 : données (Node) ---");
{
  const ids = new Set(DECORS.map((d) => d.id));
  for (const id of Object.keys(TEXTES)) verifie(`réplique « ${id} » : un décor l'utilise`, ids.has(id));
  for (const id of ids) verifie(`décor « ${id} » : réplique présente`, !!TEXTES[id]);
  for (const [id, t] of Object.entries(TEXTES)) verifie(`réplique « ${id} » : une phrase de <= 120 caractères et un titre`, t.line.length > 0 && t.line.length <= 120 && t.title.length > 0, `${t.line.length} car.`);
  verifie(`${DECORS.length} zones déclarées, ${ids.size} décors`, DECORS.length >= 75);

  // Cercles des taps existants (meubles, objets) par carte, pour l'information
  const existants = (id) => {
    const m = carte(id);
    const pts = [];
    const ajoute = (nom, p) => p && pts.push({ nom, x: p.x, y: p.y });
    if (id === "maison") { ajoute("lit", m.bed); ajoute("établi", m.workbench); ajoute("photo", m.photo); }
    if (id === "dlr") ajoute("table de pique-nique", m.picnicTable);
    if (id === "appartement") ajoute("table", m.table);
    if (id === "appartementMiteux") ajoute("cuisine", m.kitchen);
    if (id === "appartementMiteuxChambre") ajoute("bureau", m.deskPickup);
    if (id === "laboMecatronique") for (const p of m.props) ajoute(`objet ${p.id}`, p);
    if (id === "airbnbHumide") ajoute("bureau du PC", m.deskPickup);
    if (id === "hallImmeuble") { ajoute("boîtes aux lettres", m.mailboxes); ajoute("ascenseur", m.elevator); }
    if (id === "carrefour") { ajoute("rayon jardinerie", m.garden); ajoute("caisse", m.checkout); }
    if (id === "restaurantPaella") ajoute("table de la paëlla", m.paellaTable);
    for (const o of M.MAISON_OBJETS) if (o.map === id) ajoute(`objet de la maison ${o.id}`, o);
    return pts;
  };
  for (const d of DECORS) {
    const m = carte(d.map);
    verifie(`${d.id} @ ${d.map} : objet dans la carte`, d.x0 >= 0 && d.y0 >= 0 && d.x1 <= m.width * T && d.y1 <= m.height * T);
    const p = pointAppui(d);
    verifie(`${d.id} @ ${d.map} : point d'appui libre, atteignable à pied et à portée`, !!p, p ? `(${(p.x / T).toFixed(1)}, ${(p.y / T).toFixed(1)})` : "aucun");
    for (const e of existants(d.map)) {
      // Cercle d'un tap existant (rayon 1 tuile) contre la zone de tap du décor
      const dx = Math.max(d.tx0 - e.x, 0, e.x - d.tx1), dy = Math.max(d.ty0 - e.y, 0, e.y - d.ty1);
      if (Math.hypot(dx, dy) < T) console.log(`INFO  ${d.id} chevauche « ${e.nom} » (${d.map}) : le tap existant garde la priorité`);
    }
    if (d.map === "dlr") for (const o of M.DLR_DECORS) if (d.tx0 < o.x1 && o.x0 < d.tx1 && d.ty0 < o.y1 && o.y0 < d.ty1) console.log(`INFO  ${d.id} chevauche le décor DLR ${o.id}`);
    if (d.map === "moselle") for (const c of M.MOSELLE_CAR_TAPS) if (d.tx0 < c.x1 && c.x0 < d.tx1 && d.ty0 < c.y1 && c.y0 < d.ty1) console.log(`INFO  ${d.id} chevauche la voiture ${c.id}`);
  }
}

// =============================================================================
console.log("--- Partie 2 : jeu dans Chromium (émulation téléphone) ---");
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "map:laboMecatronique", "dlr:arrival"];
function sauvegarde(map, x, y) {
  return {
    version: 11,
    currentMap: map,
    player: { x, y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "active", step: 2, kehrbots: 0, chariots: 0 },
      capAudun: { stage: "none", step: 0 },
      capMajorque: { stage: "none", step: 0 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met"], seenSkillToast: true, boatUnlocked: true, seen: [...VUES] },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

let p;
let ctx;
async function ouvre(map, tx, ty) {
  const save = sauvegarde(map, tx * T, ty * T);
  ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(
    ([sv, dbg]) => {
      if (!localStorage.getItem("poulpette_save")) localStorage.setItem("poulpette_save", JSON.stringify(sv));
      if (!localStorage.getItem("poulpette_debug")) localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
      window.__seen = new Set();
      const ft = CanvasRenderingContext2D.prototype.fillText;
      CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
        if (typeof t === "string") {
          window.__seen.add(t);
          if (t.includes("toucher pour continuer")) window.__dlgAt = performance.now();
        }
        return ft.call(this, t, x, y, w);
      };
    },
    [save, { god: true, freezeMonsters: true, overlay: false }]
  );
  p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
  await p.goto(URL_JEU, { waitUntil: "networkidle" });
  await p.waitForTimeout(1500);
}
const pause = (ms) => p.waitForTimeout(ms);
const dialogueOuvert = () => p.evaluate(() => performance.now() - (window.__dlgAt || -1e9) < 220);
const vide = () => p.evaluate(() => window.__seen.clear());
const texteVu = (f) => p.evaluate((x) => [...window.__seen].some((s) => s.includes(x)), f);

// Monde -> écran : mêmes formules que Game.resize + updateCamera (carte plus petite que l'écran : centrée)
const SC = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
function versEcran(map, joueur, wx, wy) {
  const m = carte(map);
  const vw = VP.width / SC, vh = VP.height / SC;
  const W = m.width * T, H = m.height * T;
  const cx = W < vw ? (W - vw) / 2 : Math.max(0, Math.min(joueur.x - vw / 2, W - vw));
  const cy = H < vh ? (H - vh) / 2 : Math.max(0, Math.min(joueur.y - vh / 2, H - vh));
  return { x: (wx - cx) * SC, y: (wy - cy) * SC };
}
async function tape(map, joueur, wx, wy) {
  const e = versEcran(map, joueur, wx, wy);
  await p.mouse.click(e.x, e.y);
  await pause(350);
}
const lireSave = () => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));

// [carte, id du décor, position de Poulpette (tuiles), point du tap (tuiles)]
const ECHANTILLON = [
  ["guilis", "chene_est", [32.5, 14.5], [33.5, 13.5]],
  ["guilis", "chene_est", [32.5, 14.5], [33.5, 11.5]], // feuillage au-dessus du tronc
  ["dlr", "panneaux_solaires", [12.5, 26.5], [12.5, 27.5]],
  ["maison", "etagere_lit", [4.5, 1.5], [4.5, 0.5]],
  ["rotomagus", "frigos_viande", [3.5, 3.5], [1.5, 3.5]],
  ["appartement", "canape_anthracite", [3, 3.5], [2.5, 2.5]],
  ["salleDeBain", "peignoir", [1.5, 5.5], [0.5, 5.5]],
  ["jardinMoselle", "pommier_balancoire", [25.5, 8.5], [25, 4.5]],
  ["moselle", "cabane_arbre", [19.5, 15.5], [20.5, 15.3]],
  ["dodo", "nenuphars", [18.5, 12.5], [18.5, 11.5]]
];
const clique = (d) => p.mouse.click(600, 90);

console.log("A. Un tap sur le décor ouvre la boîte (titre + réplique)");
for (const [map, id, pj, cible] of ECHANTILLON) {
  const t = TEXTES[id];
  const joueur = { x: pj[0] * T, y: pj[1] * T };
  await ouvre(map, pj[0], pj[1]);
  await vide();
  await tape(map, joueur, cible[0] * T, cible[1] * T);
  const ok = await dialogueOuvert();
  verifie(`A. ${map}/${id} : boîte ouverte`, ok);
  verifie(`A. ${map}/${id} : titre « ${t.title} »`, await texteVu(t.title));
  verifie(`A. ${map}/${id} : réplique affichée`, await texteVu(t.line.slice(0, 40)), t.line.slice(0, 40));
  await vide();
  await clique();
  await pause(300);
  verifie(`A. ${map}/${id} : un tap referme (une seule réplique)`, !(await dialogueOuvert()));
  await ctx.close();
}

console.log("B. Taps sans effet : hors zone, trop loin");
{
  const joueur = { x: 32.5 * T, y: 14.5 * T };
  await ouvre("guilis", 32.5, 14.5);
  await vide();
  await tape("guilis", joueur, 29.5 * T, 15.5 * T); // herbe à 4 tuiles du chêne
  verifie("B. tap sur l'herbe hors zone : aucune boîte", !(await dialogueOuvert()));
  await ctx.close();
  await ouvre("guilis", 28.5, 14.5); // à 5 tuiles du tronc
  await vide();
  await tape("guilis", { x: 28.5 * T, y: 14.5 * T }, 33.5 * T, 13.5 * T);
  verifie("B. tap sur le chêne trop loin : aucune boîte", !(await dialogueOuvert()));
  await ctx.close();
}

console.log("C. Les taps existants gardent la priorité");
{
  // Maison : le lit (tap existant) endort Poulpette, jamais de boîte d'étagère
  await ouvre("maison", 4.5, 2.5);
  await vide();
  await tape("maison", { x: 4.5 * T, y: 2.5 * T }, 2.5 * T, 2.5 * T);
  verifie("C. lit : pas de boîte de décor", !(await texteVu(TEXTES.etagere_lit.title)));
  await ctx.close();
  // AirBnb humide : point commun au bureau du PC (tap existant) et à la zone de la bibliothèque
  await ouvre("airbnbHumide", 10.5, 2.5);
  await vide();
  await tape("airbnbHumide", { x: 10.5 * T, y: 2.5 * T }, 344, 60);
  verifie("C. bureau du PC : sa boîte s'ouvre, pas celle de la bibliothèque", (await dialogueOuvert()) && !(await texteVu(TEXTES.bibliotheque_airbnb.title)));
  await ctx.close();
  // Hors du chevauchement (bibliothèque seule) : la boîte du décor
  await ouvre("airbnbHumide", 9.5, 2.5);
  await vide();
  await tape("airbnbHumide", { x: 9.5 * T, y: 2.5 * T }, 300, 40);
  verifie("C. bibliothèque hors du bureau : boîte du décor", (await dialogueOuvert()) && (await texteVu(TEXTES.bibliotheque_airbnb.title)));
  await pause(6200); // autosave inconditionnelle (5 s)
  const sv = await lireSave();
  verifie("C. aucune clé de décor dans la sauvegarde", !Object.keys(TEXTES).some((k) => JSON.stringify(sv).includes(k)));
  await ctx.close();
}

await b.close();
for (const e of erreurs) console.log(`ERREUR ${e}`);
verifie("aucune erreur console, aucune erreur de page, aucune réponse HTTP >= 400", erreurs.length === 0, `${erreurs.length} erreur(s)`);
console.log(`\n${nOk} assertions OK, ${echecs} échec(s)`);
process.exit(echecs === 0 ? 0 : 1);
