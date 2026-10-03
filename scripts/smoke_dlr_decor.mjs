// Test de fumée des 4 décors tapables « pour l'immersion » de DLR : la
// soufflerie, l'antenne-relais, l'abri à vélos et la borne de recharge.
//
// Partie 1 (Node, vrai code du jeu bundlé avec esbuild) :
//   - la grille de DLR est identique à grille_dlr.json (la carte peinte n'a pas
//     bougé : un décor n'ajoute aucune tuile et ne bloque donc aucun passage) ;
//   - géométrie des zones : soufflerie = bloc 40-50 x 15-20 élargi d'une tuile,
//     les trois autres dans les plages demandées ; aucune zone sur un point
//     d'apparition, sur la voie de charge d'un Chariot fou, sur la table de
//     pique-nique ou sur une porte ; zones disjointes ;
//   - atteignabilité (BFS, cercle de Poulpette) du point d'appui de chaque décor
//     depuis l'arrêt de bus, et des points déjà existants (labo, AirBnb).
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) : Poulpette
//   marche au joystick (événements Pointer) jusqu'à chaque décor ; un tap ouvre
//   la boîte (titre + premier texte, ligne par ligne), un second tap donne la
//   variante courte ; tap hors zone et tap trop loin : rien ; la sauvegarde ne
//   contient rien de nouveau ; le suivi est en mémoire (un rechargement redonne
//   le texte complet) ; aucune erreur console.
//
// Recette (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_dlr_decor.mjs"
// (sans conteneur : PW_CHROMIUM_PATH=/opt/pw-browsers/chromium et un preview lancé à la main.)
import { chromium } from "playwright-core";
import { build } from "esbuild";
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
const URL_JEU = process.env.GAME_URL || "http://127.0.0.1:4173/";
mkdirSync(OUT, { recursive: true });

// --- Résultats -----------------------------------------------------------------
const erreurs = [];
let echecs = 0;
let nOk = 0;
function verifie(nom, ok, detail = "") {
  // Garde-fou : verifie(nom, condition, detail). Des arguments inversés rendraient l'assertion inopérante.
  if (typeof nom !== "string") throw new Error(`verifie : le nom doit être une chaîne (arguments inversés ?) — reçu ${typeof nom}`);
  if (ok) nOk++;
  else echecs++;
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
}

// --- Vraies classes du jeu, bundlées pour Node -----------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "dlr-decor-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Dlr, DLR_DECORS, DLR_MONSTER_SPAWNS } from ${src("world/Dlr.ts")};
export { MONSTER_KINDS } from ${src("entities/Monster.ts")};
export { Tile, SOLID_TILES } from ${src("constants.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const { Tile, DLR_DECORS: DECORS, DLR_MONSTER_SPAWNS: SPAWNS, MONSTER_KINDS } = M;
const dlr = new M.Dlr();
const dlrOuvert = new M.Dlr();
dlrOuvert.unlockAirbnbHumide();
const laboB = dlr.buildings.find((x) => x.door === "labo");
const airbnbB = dlr.buildings.find((x) => x.door === "airbnb");
const decor = (id) => DECORS.find((d) => d.id === id);

// Textes attendus (écrits par le narrative-designer, à garder tels quels)
const TEXTES = {
  soufflerie: {
    titre: "La soufflerie",
    first: ["Un énorme tube de béton, sans une seule fenêtre.", "Ça souffle là-dedans, paraît-il. Mais pas assez pour décoiffer une pieuvre."],
    repeat: ["Poulpette colle l'oreille au béton : ça ronronne. Comme un gros chat de pierre."]
  },
  antenne: {
    titre: "L'antenne-relais",
    first: ["Une grande parabole grise, tournée vers le ciel.", "Elle écoute l'espace. Poulpette lui dit bonjour.", "Pas de réponse. Elle est sûrement très concentrée."],
    repeat: ["Poulpette chuchote « coucou » encore une fois. L'espace ne dit toujours rien."]
  },
  velos: {
    titre: "L'abri à vélos",
    first: ["Des vélos tous identiques, rangés au millimètre.", "Un petit lecteur clignote : il attend un badge.", "Poulpette n'a pas de badge. Pas même une poche pour le ranger."],
    repeat: ["Le lecteur clignote toujours. Poulpette lui fait un petit salut poli."]
  },
  borne: {
    titre: "La borne de recharge",
    first: ["Une borne pour chariots autonomes. Un gros câble pend au bout.", "Il est tout seul. Le dernier chariot a dû filer sans le débrancher."],
    repeat: ["Le câble attend toujours son chariot. Il va falloir être patient."]
  }
};

// --- BFS sur la grille (pas de 4 px, cercle de rayon R), comme smoke_dlr.mjs ------
const STEP = 4;
const CLEAR = R + 3;
function bfs(m, from, to) {
  return bfsAvec(m, from, to, CLEAR) ?? bfsAvec(m, from, to, R);
}
function bfsAvec(m, from, to, clear) {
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
      if (m.collides(nx * STEP, ny * STEP, clear)) continue;
      prev[idx(nx, ny)] = idx(x, y);
      q.push([nx, ny]);
    }
  }
  if (prev[idx(...g)] === -2) return null;
  const pts = [];
  for (let c = idx(...g); c !== -1; c = prev[c]) pts.push({ x: (c % W) * STEP, y: Math.floor(c / W) * STEP });
  pts.reverse();
  const libre = (a, b) => {
    const n = Math.ceil(Math.hypot(b.x - a.x, b.y - a.y) / 2);
    for (let i = 0; i <= n; i++) if (m.collides(a.x + ((b.x - a.x) * i) / n, a.y + ((b.y - a.y) * i) / n, clear)) return false;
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
const atteignable = (m, from, to) => bfs(m, from, to) !== null;

/** Teinte propre de chaque décor peint (DECOR_ZONES de dlr.lua) ; la soufflerie est le bloc de béton lui-même. */
const TEINTE_DECOR = { antenne: "c8ccd0", velos: "3a8a9a", borne: "2f5f7a" };
function compteEcran(buf, hex) {
  const { width, height, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let n = 0;
  for (let q = 0; q < width * height * 4; q += 4) if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) n++;
  return n;
}

/** Distance d'un point au rectangle [x0,x1]×[y0,y1] (0 si dedans). */
const distRect = (d, x, y) => Math.hypot(Math.max(d.x0 - x, 0, x - d.x1), Math.max(d.y0 - y, 0, y - d.y1));
const rectsSeCoupent = (a, b) => a.x0 < b.x1 && b.x0 < a.x1 && a.y0 < b.y1 && b.y0 < a.y1;

// =============================================================================
// PARTIE 1 : Node
// =============================================================================
console.log("--- Partie 1 : grille et zones (Node) ---");
{
  // La grille n'a pas bougé : celle de la carte peinte (grille_dlr.json, exportée du jeu)
  const grille = JSON.parse(readFileSync(join(racine, "assets-src/cartes/dlr/grille_dlr.json"), "utf8"));
  let ecarts = 0;
  for (let y = 0; y < 44; y++) for (let x = 0; x < 60; x++) if (dlr.get(x, y) !== grille.tiles[y * 60 + x]) ecarts++;
  verifie("grille de DLR identique à grille_dlr.json (aucune tuile ajoutée par les décors)", dlr.width === grille.width && dlr.height === grille.height && ecarts === 0, `${ecarts} écart(s)`);

  verifie("4 décors déclarés, ids soufflerie, antenne, velos, borne", DECORS.length === 4 && ["soufflerie", "antenne", "velos", "borne"].every((id) => decor(id)), DECORS.map((d) => d.id).join());

  // 1. Soufflerie : le bloc 40-50 x 15-20, zone élargie d'une tuile tout autour
  const s = decor("soufflerie");
  verifie("soufflerie : zone = bloc (x 40-50, y 15-20) élargi d'une tuile", s.x0 === 39 * T && s.x1 === 52 * T && s.y0 === 14 * T && s.y1 === 22 * T, JSON.stringify([s.x0 / T, s.y0 / T, s.x1 / T, s.y1 / T]));
  let bloc = true;
  for (let y = 15; y <= 20; y++) for (let x = 40; x <= 50; x++) if (dlr.get(x, y) !== Tile.ConcreteWall) bloc = false;
  verifie("soufflerie : le bloc 40-50 x 15-20 est bien un mur de béton", bloc);
  // 2. Antenne : pelouse du nord-ouest (x 8-22, y 1-12), tuile libre
  const a = decor("antenne");
  const ta = { x: Math.floor((a.x0 + a.x1) / 2 / T), y: Math.floor((a.y0 + a.y1) / 2 / T) };
  verifie("antenne : sur la pelouse du nord-ouest (x 8-22, y 1-12), tuile d'herbe libre", ta.x >= 8 && ta.x <= 22 && ta.y >= 1 && ta.y <= 12 && dlr.get(ta.x, ta.y) === Tile.Grass, JSON.stringify(ta));
  // 3. Abri à vélos : devant le bloc de l'ouest (x 9-17, y 14-19)
  const v = decor("velos");
  verifie("abri à vélos : zone devant (au sud) du bloc de l'ouest, dans x 9-17", v.x0 >= 9 * T - T && v.x1 <= 17 * T + 2 * T && v.y0 >= 19 * T && v.y0 <= 20 * T && v.y1 <= 22 * T, JSON.stringify([v.x0 / T, v.y0 / T, v.x1 / T, v.y1 / T]));
  // 4. Borne : une tuile à côté de la route (x 1-4)
  const bo = decor("borne");
  const tb = { x: Math.floor((bo.x0 + bo.x1) / 2 / T), y: Math.floor((bo.y0 + bo.y1) / 2 / T) };
  verifie("borne : tuile d'herbe juste à l'est de la route (x 5)", tb.x === 5 && dlr.get(tb.x, tb.y) === Tile.Grass && dlr.get(tb.x - 1, tb.y) === Tile.Road, JSON.stringify(tb));

  // Le centre des décors « ponctuels » est une tuile praticable (rien ne bloque)
  for (const d of [a, v, bo]) {
    const cx = (d.x0 + d.x1) / 2, cy = (d.y0 + d.y1) / 2;
    verifie(`${d.id} : centre de zone sans collision (rien n'est bloqué)`, !dlr.collides(cx, cy, R));
  }

  // Aucune zone sur un point d'apparition, ni trop près ; borne hors voie de charge
  for (const d of DECORS) {
    for (const sp of SPAWNS) {
      const c = { x: (sp.tx + 0.5) * T, y: (sp.ty + 0.5) * T };
      const dist = distRect(d, c.x, c.y) / T;
      verifie(`${d.id} : à ${dist.toFixed(1)} tuiles du point ${sp.kind}(${sp.tx},${sp.ty}) (>= 1,5)`, dist >= 1.5);
    }
  }
  for (const sp of SPAWNS.filter((q) => q.kind === "chariot_fou")) {
    const def = MONSTER_KINDS.chariot_fou;
    const half = Math.max(def.width, def.height) / 2;
    const cx = (sp.tx + 0.5) * T, cy = (sp.ty + 0.5) * T;
    const voie = { x0: cx - half, x1: cx + half, y0: cy - 200 - half, y1: cy + 200 + half };
    for (const d of DECORS) verifie(`${d.id} : hors de la voie de charge du chariot fou (${sp.tx},${sp.ty})`, !rectsSeCoupent(d, voie), `voie x ${voie.x0}..${voie.x1}`);
  }
  verifie("borne : tuile de la borne à moins de 4 tuiles d'un point de départ de Chariot fou", SPAWNS.filter((q) => q.kind === "chariot_fou").some((sp) => Math.hypot(sp.tx - tb.x, sp.ty - tb.y) < 4));

  // Zones disjointes entre elles et des points d'interaction existants
  for (let i = 0; i < DECORS.length; i++) for (let j = i + 1; j < DECORS.length; j++) verifie(`zones disjointes : ${DECORS[i].id} / ${DECORS[j].id}`, !rectsSeCoupent(DECORS[i], DECORS[j]));
  const autres = [
    { nom: "table de pique-nique", x: dlr.picnicTable.x, y: dlr.picnicTable.y },
    { nom: "porte du labo", x: laboB.doorX, y: laboB.doorY },
    { nom: "porte de l'AirBnb", x: airbnbB.doorX, y: airbnbB.doorY },
    { nom: "arrêt de bus", x: dlr.busSpot.x, y: dlr.busSpot.y }
  ];
  for (const d of DECORS) for (const o of autres) verifie(`${d.id} : à plus de 2 tuiles de la ${o.nom}`, distRect(d, o.x, o.y) > 2 * T);

  // Atteignabilité à pied depuis l'arrêt de bus : le point d'appui de chaque décor
  const dep = dlr.spawn;
  for (const d of DECORS) {
    verifie(`${d.id} : point d'appui libre`, !dlr.collides(d.stand.x, d.stand.y, R));
    verifie(`${d.id} : point d'appui à portée de tap (0 px de la zone, règle <= 32 px)`, distRect(d, d.stand.x, d.stand.y) <= T);
    verifie(`${d.id} : atteignable à pied depuis l'arrêt de bus`, atteignable(dlr, dep, d.stand));
  }
  // Rien n'a été bloqué : les accès existants restent atteignables
  verifie("labo : porte toujours franchissable", atteignable(dlr, dep, { x: laboB.doorX, y: laboB.doorY }));
  verifie("AirBnb : porte franchissable une fois ouverte", atteignable(dlrOuvert, dep, { x: airbnbB.doorX, y: airbnbB.doorY }));
  verifie("table de pique-nique : toujours à portée de tap", atteignable(dlr, dep, { x: dlr.picnicTable.x, y: dlr.picnicTable.y + T }));

  // Chaque décor est peint DANS sa zone sur map_dlr.png : sa teinte propre
  // (assets-src/cartes/dlr/dlr.lua, DECOR_ZONES) y est, et nulle part ailleurs ;
  // et la zone n'est plus le fond d'origine (pelouse ou béton) seul.
  const { width, height, pixels } = decodePng(readFileSync(join(racine, "public/assets/map_dlr.png")));
  const FONDS = new Set(["5eaa48", "66b14f", "4c933d", "82c563", "bdb9b0", "b7b3a9", "c2bdb1", "c6c2b9", "b1ada3", "a6a298"].map((h) => parseInt(h, 16)));
  for (const [id, hex] of Object.entries(TEINTE_DECOR)) {
    const d = decor(id);
    const cible = parseInt(hex, 16);
    let dedans = 0, dehors = 0, autres = 0;
    for (let y = 0; y < height; y++) for (let x = 0; x < width; x++) {
      const q = (y * width + x) * 4;
      const v = (pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2];
      const inZ = x >= d.x0 && x < d.x1 && y >= d.y0 && y < d.y1;
      if (v === cible) { if (inZ) dedans++; else dehors++; }
      if (inZ && !FONDS.has(v)) autres++;
    }
    const aire = (d.x1 - d.x0) * (d.y1 - d.y0);
    verifie(`${id} : peint dans sa zone de map_dlr.png (#${hex} : ${dedans} px dedans, ${dehors} dehors)`, dedans >= 30 && dehors === 0);
    verifie(`${id} : la zone n'est plus du fond nu (${Math.round((100 * autres) / aire)} % de pixels hors pelouse/béton)`, autres >= aire * 0.12);
  }
}

// =============================================================================
// PARTIE 2 : Chromium
// =============================================================================
console.log("--- Partie 2 : jeu dans Chromium (émulation téléphone) ---");
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "map:laboMecatronique", "dlr:arrival"];
function sauvegarde() {
  return {
    version: 11,
    currentMap: "dlr",
    player: { x: dlr.spawn.x, y: dlr.spawn.y, hp: 20, level: 5, xp: 200 },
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
let ctxCourant;
async function ouvre(save, debug = { god: true, freezeMonsters: true, overlay: true }, attente = 1500) {
  ctxCourant = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctxCourant.addInitScript(
    ([sv, dbg]) => {
      if (!localStorage.getItem("poulpette_save") && sv) localStorage.setItem("poulpette_save", JSON.stringify(sv));
      if (!localStorage.getItem("poulpette_debug")) localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
      // Lit l'état dans l'overlay /debug et garde trace des textes dessinés.
      window.__seen = new Set();
      const ft = CanvasRenderingContext2D.prototype.fillText;
      CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
        if (typeof t === "string") {
          window.__seen.add(t);
          if (t.includes("toucher pour continuer")) window.__dlgAt = performance.now();
          const m = / · (\w+) · tuile (-?\d+),(-?\d+) \((\w+)\) · (-?\d+),(-?\d+) ·/.exec(t);
          if (m) window.__st = { map: m[1], tx: +m[2], ty: +m[3], tile: m[4], x: +m[5], y: +m[6], at: performance.now() };
        }
        return ft.call(this, t, x, y, w);
      };
    },
    [save, debug]
  );
  p = await ctxCourant.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
  await p.goto(URL_JEU, { waitUntil: "networkidle" });
  await p.waitForTimeout(attente);
}
async function ferme() {
  await lache();
  await ctxCourant.close();
}

const etat = () => p.evaluate(() => window.__st);
const pause = (ms) => p.waitForTimeout(ms);
const lireSave = () => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
const dialogueOuvert = () => p.evaluate(() => performance.now() - (window.__dlgAt || -1e9) < 220);
const vide = () => p.evaluate(() => window.__seen.clear());
const texteVu = (fragment) => p.evaluate((f) => [...window.__seen].some((s) => s.includes(f)), fragment);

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
/** Marche jusqu'à `cible` (px monde) en suivant le BFS de la vraie carte DLR. */
async function marcheVers(cible, { tol = 5, max = 60000 } = {}) {
  const t0 = Date.now();
  let s = await etat();
  const chemin = bfs(dlr, s, cible);
  if (!chemin) return { ok: false, s };
  chemin.push({ x: cible.x, y: cible.y });
  let i = 0;
  while (i < chemin.length && Date.now() - t0 < max) {
    s = await etat();
    const w = chemin[i];
    const d = Math.hypot(w.x - s.x, w.y - s.y);
    if (d < (i === chemin.length - 1 ? tol : 10)) { i++; continue; }
    await joystick(w.x - s.x, w.y - s.y, Math.max(0.3, Math.min(1, d / 50)));
    await pause(40);
  }
  await lache();
  await pause(300);
  return { ok: i >= chemin.length, s: await etat() };
}

// Conversion monde -> écran (pixels CSS) : mêmes formules que Game.resize + updateCamera
const SC = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
function versEcran(joueur, wx, wy) {
  const vw = VP.width / SC, vh = VP.height / SC;
  const cx = Math.max(0, Math.min(joueur.x - vw / 2, 60 * T - vw));
  const cy = Math.max(0, Math.min(joueur.y - vh / 2, 44 * T - vh));
  return { x: (wx - cx) * SC, y: (wy - cy) * SC };
}
/** Tape au point monde (wx, wy), vu depuis la position actuelle de Poulpette. */
async function tapeMonde(wx, wy) {
  const s = await etat();
  const e = versEcran(s, wx, wy);
  await p.mouse.click(e.x, e.y);
  await pause(350);
  return e;
}
/** Le dialogue affiche le titre et les lignes, une par tap ; renvoie le nombre de taps nécessaires pour le fermer. */
async function verifieDialogue(nom, titre, lignes) {
  verifie(`${nom} : boîte ouverte`, await dialogueOuvert());
  verifie(`${nom} : titre « ${titre} »`, await texteVu(titre));
  for (let i = 0; i < lignes.length; i++) {
    verifie(`${nom} : réplique ${i + 1}/${lignes.length} affichée`, await texteVu(lignes[i]), lignes[i]);
    await vide();
    await p.mouse.click(600, 90); // un tap = une réplique
    await pause(300);
  }
  verifie(`${nom} : boîte refermée après ${lignes.length} réplique(s)`, !(await dialogueOuvert()));
}

// Point où taper pour chaque décor (monde) : soufflerie = le mur juste au nord du point d'appui
const CIBLE = {
  soufflerie: { x: 44.5 * T, y: 20.5 * T },
  antenne: { x: 11.5 * T, y: 8.5 * T },
  velos: { x: 10 * T + 16, y: 20.5 * T },
  borne: { x: 5.5 * T, y: 10.5 * T }
};

console.log("A. Marche jusqu'à chaque décor, premier tap, retap");
{
  const save = sauvegarde();
  await ouvre(save);
  const seenAvant = JSON.stringify(save.flags.seen);
  let s = await etat();
  verifie("A. départ à DLR, à côté du bus", s?.map === "dlr", JSON.stringify(s));
  for (const id of ["borne", "antenne", "velos", "soufflerie"]) {
    const d = decor(id);
    const t = TEXTES[id];
    const r = await marcheVers(d.stand);
    s = await etat();
    verifie(`A. ${id} : Poulpette arrive au point d'appui à pied`, r.ok && Math.hypot(s.x - d.stand.x, s.y - d.stand.y) < 12, JSON.stringify(s));
    const vue = await p.screenshot({ path: `${OUT}/dlr-decor-${id}.png` });
    if (TEINTE_DECOR[id]) {
      const n = compteEcran(vue, TEINTE_DECOR[id]);
      verifie(`A. ${id} : décor peint visible en jeu (#${TEINTE_DECOR[id]})`, n > 80, `${n} px`);
    }
    await vide();
    await tapeMonde(CIBLE[id].x, CIBLE[id].y);
    await verifieDialogue(`A. ${id} (1er tap)`, t.titre, t.first);
    await vide();
    await tapeMonde(CIBLE[id].x, CIBLE[id].y);
    await verifieDialogue(`A. ${id} (retap)`, t.titre, t.repeat);
    // Troisième tap : toujours la variante courte
    await vide();
    await tapeMonde(CIBLE[id].x, CIBLE[id].y);
    verifie(`A. ${id} (3e tap) : encore la variante courte`, (await dialogueOuvert()) && (await texteVu(t.repeat[0])));
    await p.mouse.click(600, 90);
    await pause(300);
  }

  // Aucune écriture dans la sauvegarde : mêmes flags « seen », aucun champ nouveau
  await pause(6200); // autosave inconditionnelle (5 s)
  const sv = await lireSave();
  verifie("A. flags.seen inchangé (le suivi est en mémoire, pas dans la sauvegarde)", JSON.stringify(sv.flags?.seen) === seenAvant, JSON.stringify(sv.flags?.seen));
  verifie("A. aucune clé de décor dans la sauvegarde", !/soufflerie|antenne|velos|borne/.test(JSON.stringify(sv)));
  verifie("A. sauvegarde toujours en version 11, inventaire et quête intacts", sv.version === 11 && sv.inventory?.terrine === 1 && sv.quests?.capDlr?.step === 2 && !sv.inventory?.cle_airbnb, JSON.stringify(sv.inventory));
  await ferme();
}

console.log("B. Taps sans effet : hors zone, trop loin");
{
  await ouvre(sauvegarde());
  const d = decor("antenne");
  const r = await marcheVers(d.stand);
  verifie("B. Poulpette à l'antenne", r.ok);
  // Hors zone : 4 tuiles plus à l'est, sur la pelouse
  await vide();
  await tapeMonde(15.5 * T, 8.5 * T);
  verifie("B. tap sur la pelouse à 4 tuiles de l'antenne : aucune boîte", !(await dialogueOuvert()));
  await ferme();
}
{
  await ouvre(sauvegarde());
  const d = decor("borne");
  // À 2,5 tuiles de la zone de la borne, sur l'accotement
  const loin = { x: 8.5 * T + 16, y: 12.5 * T };
  const r = await marcheVers(loin);
  verifie("B. Poulpette à 2,5 tuiles de la borne", r.ok);
  const s = await etat();
  verifie("B. distance à la zone de la borne > 1 tuile", distRect(d, s.x, s.y) > T, `${(distRect(d, s.x, s.y) / T).toFixed(2)} tuiles`);
  await vide();
  await tapeMonde(CIBLE.borne.x, CIBLE.borne.y);
  verifie("B. tap sur la borne trop loin : aucune boîte", !(await dialogueOuvert()));
  // Un pas plus près : le même tap ouvre la boîte
  await marcheVers(d.stand);
  await vide();
  await tapeMonde(CIBLE.borne.x, CIBLE.borne.y);
  verifie("B. même tap une fois à portée : boîte ouverte, texte complet", (await dialogueOuvert()) && (await texteVu(TEXTES.borne.first[0])));
  await ferme();
}

console.log("C. Suivi en mémoire : un rechargement redonne le texte complet");
{
  await ouvre(sauvegarde());
  const d = decor("borne");
  await marcheVers(d.stand);
  await tapeMonde(CIBLE.borne.x, CIBLE.borne.y);
  await p.mouse.click(600, 90); await pause(300);
  await p.mouse.click(600, 90); await pause(300);
  await tapeMonde(CIBLE.borne.x, CIBLE.borne.y);
  verifie("C. retap avant rechargement : variante courte", (await dialogueOuvert()) && (await texteVu(TEXTES.borne.repeat[0])));
  await p.mouse.click(600, 90); await pause(300);
  await pause(6200);
  const sv = await lireSave();
  await p.reload({ waitUntil: "networkidle" });
  await pause(1500);
  const s = await etat();
  verifie("C. rechargé à DLR près de la borne (position sauvegardée)", s?.map === "dlr" && Math.hypot(s.x - sv.player.x, s.y - sv.player.y) < 40, JSON.stringify(s));
  await vide();
  await tapeMonde(CIBLE.borne.x, CIBLE.borne.y);
  verifie("C. après rechargement : texte complet de nouveau", (await dialogueOuvert()) && (await texteVu(TEXTES.borne.first[0])));
  await ferme();
}

await b.close();

// --- Bilan ----------------------------------------------------------------------
for (const e of erreurs) console.log(`ERREUR ${e}`);
verifie("aucune erreur console, aucune erreur de page, aucune réponse HTTP >= 400", erreurs.length === 0, `${erreurs.length} erreur(s)`);
console.log(`\n${nOk} assertions OK, ${echecs} échec(s)`);
process.exit(echecs === 0 ? 0 : 1);
