// Test de fumée de l'avant-plan 2.5D (src/game/render/AvantPlan.ts).
//
// Données : `map_X_avant.png` + `map_X_avant.json` (voir l'en-tête d'AvantPlan.ts).
// Le test fonctionne en deux modes, sans rien écrire dans public/ :
//   - SYNTHÉTIQUE (toujours) : un atlas fabriqué ici (un aplat magenta) est
//     servi par page.route, déclaré dans un assets.json patché, pour Audun
//     (au-dessus d'un mirabellier) et les Guilis (au-dessus de Marmotte, pour
//     le « ! »). Mesure : couleur de l'aplat à l'écran.
//   - RÉEL (pour chaque carte dont map_<id>_avant.{png,json} existent et sont
//     déclarés dans assets.json : Audun, Guilis, Dodo, Normandie, Luxembourg,
//     DLR, Sóller, Moselle, jardin de la Moselle) : les vraies pièces. Mesure :
//     la fenêtre autour de Poulpette égale le fond peint quand elle est cachée
//     (au nord d'un toit ou d'un houppier), et en diffère quand elle est devant
//     (au sud), ou quand l'atlas est refusé (contre-épreuve).
// Vérifie aussi : atlas bloqué / JSON absent / pièces hors atlas = rendu
// actuel sans erreur, console propre, aucun appel réseau pour une carte dont
// l'atlas n'est pas déclaré.
// Captures dans SHOTS_DIR : avant_*.png.
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_avant_plan.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync, readFileSync, existsSync, statSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { deflateSync } from "node:zlib";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const SC = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
const K = SC * DPR; // pixels réels par unité monde (entier)
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });

const echecs = [];
let nOk = 0;
function verifie(nom, ok, detail = "") {
  if (ok) nOk++;
  else echecs.push(nom);
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " - " + detail : ""}`);
}

// --- PNG minimal (RGBA 8 bits) --------------------------------------------------------------
const CRC = new Uint32Array(256).map((_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c >>> 0;
});
function crc32(buf) {
  let c = 0xffffffff;
  for (const b of buf) c = CRC[(c ^ b) & 255] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type, "ascii"), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
}
function encodePng(w, h, rgba) {
  const raw = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) {
    raw[y * (w * 4 + 1)] = 0;
    Buffer.from(rgba.buffer, rgba.byteOffset + y * w * 4, w * 4).copy(raw, y * (w * 4 + 1) + 1);
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0);
  ihdr.writeUInt32BE(h, 4);
  ihdr[8] = 8;
  ihdr[9] = 6;
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", ihdr),
    chunk("IDAT", deflateSync(raw)),
    chunk("IEND", Buffer.alloc(0))
  ]);
}
const MAGENTA = "ff00ff";
function aplat(w, h) {
  const px = new Uint8Array(w * h * 4);
  for (let q = 0; q < px.length; q += 4) { px[q] = 255; px[q + 1] = 0; px[q + 2] = 255; px[q + 3] = 255; }
  return encodePng(w, h, px);
}

// --- données du jeu ---------------------------------------------------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "avant-plan-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Audun, AUDUN_MONSTER_SPAWNS } from ${src("world/Audun.ts")};
export { GuilisIsland } from ${src("world/GuilisIsland.ts")};
export { DodoIsland } from ${src("world/DodoIsland.ts")};
export { Normandie } from ${src("world/Normandie.ts")};
export { LuxembourgVille } from ${src("world/LuxembourgVille.ts")};
export { Dlr } from ${src("world/Dlr.ts")};
export { Soller } from ${src("world/Soller.ts")};
export { Moselle } from ${src("world/Moselle.ts")};
export { JardinMoselleInterior } from ${src("world/MoselleInterieurs.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const audun = new M.Audun();
const guilis = new M.GuilisIsland();

const IDS_CARTES = ["audun", "guilis", "dodo", "normandie", "luxembourg", "dlr", "soller", "moselle", "jardinMoselle"];
function sauvegarde(carte, x, y, quetes = {}) {
  const tues = {};
  for (let i = 0; i < 30; i++) for (const id of IDS_CARTES) tues[`${id}:${i}`] = Date.now();
  return {
    version: M.SAVE_VERSION,
    currentMap: carte,
    player: { x, y, hp: 20, level: 5, xp: 200 },
    inventory: {},
    house: { level: 1 },
    quests: {
      welcome: { stage: "none", kills: 0, shells: 0 },
      voyage: { stage: "none", step: 0, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "none", step: 0 },
      capLuxembourg: { stage: "none", step: 0 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "active", step: 1 },
      capMajorque: { stage: "none", step: 0 },
      ...quetes
    },
    nodesTaken: {},
    spawnsKilled: tues,
    flags: {
      talkedTo: [], seenSkillToast: true, boatUnlocked: true,
      seen: [...IDS_CARTES.map((id) => `map:${id}`), "audun_arrivee", "soller_arrivee", "moselle_arrivee", "dlr:arrival", "luxembourg:arrival",
        "luxembourg:dlr_hint", "normandie:arrival", "marmotte:photo_hint"]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

// --- navigateur -------------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
let erreurs = [];
let requetes = [];
let p, ctx;

/**
 * Ouvre le jeu. `donnees` : { carte: { png: Buffer|null, json: Buffer|string|null, pngStatus?: number } } ;
 * chaque carte listée est déclarée dans assets.json (patché au vol) et servie
 * par route. Une carte absente de `donnees` n'est pas déclarée.
 */
async function ouvre(save, donnees = {}, attente = 1800) {
  erreurs = [];
  requetes = [];
  ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true, serviceWorkers: "block" });
  await ctx.addInitScript(([sv]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(sv));
      localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
      sessionStorage.setItem("injecte", "1");
    }
    // Journal d'ordre des appels : avant-plan (drawImage de l'atlas) et « ! »
    window.__ordre = [];
    const di = CanvasRenderingContext2D.prototype.drawImage;
    CanvasRenderingContext2D.prototype.drawImage = function (img, ...a) {
      if (img && img.src && img.src.includes("_avant.png") && window.__ordre.length < 5000) window.__ordre.push("A");
      else if (img && img.src && img.src.includes("poulpette") && window.__ordre.length < 5000) window.__ordre.push("P");
      else if (img && img.src && img.src.includes("npc_geoffrey") && window.__ordre.length < 5000) window.__ordre.push("G");
      return di.call(this, img, ...a);
    };
    const ft = CanvasRenderingContext2D.prototype.fillText;
    CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
      if (t === "!" && window.__ordre.length < 5000) window.__ordre.push("!");
      return ft.call(this, t, x, y, w);
    };
  }, [save]);
  // Service worker : on veut passer par le réseau (et nos routes), pas le précache
  await ctx.route("**/*", async (route) => {
    const url = route.request().url();
    const nom = url.split("/").pop().split("?")[0];
    requetes.push(nom);
    if (nom === "assets.json") {
      const res = await route.fetch();
      const reg = await res.json();
      // `retirer` : cartes dont la d�claration r�elle est �t�e du registre
      for (const carte of donnees.retirer ?? []) delete reg.assets[`map_${carte}_avant.png`];
      for (const carte of Object.keys(donnees)) if (carte !== "retirer") reg.assets[`map_${carte}_avant.png`] = { note: "test" };
      return route.fulfill({ response: res, json: reg });
    }
    const m = /^map_(\w+)_avant\.(png|json)$/.exec(nom);
    if (m && donnees[m[1]]) {
      const d = donnees[m[1]];
      if (m[2] === "png") {
        if (d.png === null) return route.fulfill({ status: d.pngStatus ?? 404, body: "" });
        return route.fulfill({ status: 200, contentType: "image/png", body: d.png });
      }
      if (d.json === null) return route.fulfill({ status: 404, body: "" });
      return route.fulfill({ status: 200, contentType: "application/json", body: d.json });
    }
    return route.continue();
  });
  p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (mm) => mm.type() === "error" && erreurs.push(`console: ${mm.text()}`));
  await p.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(attente);
}
const fermer = () => ctx.close();

function camera(carte, pos) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const W = carte.width * T, H = carte.height * T;
  return {
    x: W < viewW ? (W - viewW) / 2 : Math.max(0, Math.min(pos.x - viewW / 2, W - viewW)),
    y: H < viewH ? (H - viewH) / 2 : Math.max(0, Math.min(pos.y - viewH / 2, H - viewH))
  };
}
/** Pixel réel (capture) du point monde w. */
const px = (cam, w) => ({ x: Math.round((w.x - cam.x) * K), y: Math.round((w.y - cam.y) * K) });
function lit(img, x, y) {
  if (x < 0 || y < 0 || x >= img.width || y >= img.height) return -1;
  const q = (y * img.width + x) * 4;
  return (img.pixels[q] << 16) | (img.pixels[q + 1] << 8) | img.pixels[q + 2];
}
/** Pourcentage de pixels réels de la fenêtre (centre c, demi-taille h/v en unités monde) égaux à `hex`. */
function partCouleur(img, c, hx, hy, hex) {
  const cible = parseInt(hex, 16);
  let n = 0, tot = 0;
  for (let y = c.y - Math.round(hy * K); y <= c.y + Math.round(hy * K); y++)
    for (let x = c.x - Math.round(hx * K); x <= c.x + Math.round(hx * K); x++) { tot++; if (lit(img, x, y) === cible) n++; }
  return { n, tot, part: n / tot };
}
const ordre = () => p.evaluate(() => window.__ordre.slice());
function marcheOk(carte, x, y) { return !carte.collides(x, y, R); }

// --- 1. Audun, synthétique : au nord d'un mirabellier, puis devant le tronc --------------------
// Mirabellier (9,9) : tronc sur la tuile, houppier au-dessus. Pièce factice : aplat 96x64
// posé juste au-dessus du tronc (bas de la pièce = haut du tronc), yb = bas de la tuile.
const cx = 9.5 * T, cyT = 9.5 * T;
const PIECE = { w: 96, h: 64, dx: cx - 48, dy: cyT - 64, yb: 10 * T };
const donneesAudun = {
  audun: {
    png: aplat(128, 64),
    json: JSON.stringify({ map: "audun", width: 128, height: 64, pieces: [[0, 0, PIECE.w, PIECE.h, PIECE.dx, PIECE.dy, PIECE.yb]] })
  }
};
const nord = { x: cx, y: cyT - 40 };
const sud = { x: cx, y: 11.5 * T };
verifie("audun : points d'essai praticables", marcheOk(audun, nord.x, nord.y) && marcheOk(audun, sud.x, sud.y), `nord ${marcheOk(audun, nord.x, nord.y)} sud ${marcheOk(audun, sud.x, sud.y)}`);

await ouvre(sauvegarde("audun", nord.x, nord.y), donneesAudun);
{
  const cam = camera(audun, nord);
  const buf = await p.screenshot({ path: join(OUT, "avant_synth_nord.png") });
  const img = decodePng(buf);
  const c = px(cam, nord);
  const r = partCouleur(img, c, 20, 20, MAGENTA);
  verifie("synthétique : Poulpette au nord du tronc, recouverte par la pièce", r.part > 0.97, `${(r.part * 100).toFixed(1)} % de magenta`);
  const o = await ordre();
  verifie("avant-plan dessiné (drawImage de l'atlas)", o.includes("A"));
  verifie("aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
  const reqs = requetes.filter((n) => /_avant\./.test(n));
  verifie("seule la carte déclarée est demandée (png + json d'Audun)", reqs.sort().join() === "map_audun_avant.json,map_audun_avant.png", reqs.join());
}
await fermer();

await ouvre(sauvegarde("audun", sud.x, sud.y), donneesAudun);
{
  const cam = camera(audun, sud);
  const img = decodePng(await p.screenshot({ path: join(OUT, "avant_synth_sud.png") }));
  const c = px(cam, sud);
  const r = partCouleur(img, c, 20, 20, MAGENTA);
  verifie("synthétique : Poulpette devant le tronc, jamais recouverte (aucun magenta)", r.n === 0, `${r.n} px magenta`);
  // Poulpette (blanche) bien là : le centre n'est pas la couleur du fond autour
  const centre = lit(img, c.x, c.y);
  const coin = lit(img, c.x - Math.round(40 * K), c.y);
  verifie("Poulpette visible au centre (pixel différent du sol voisin)", centre !== coin, `centre #${centre.toString(16)} sol #${coin.toString(16)}`);
  const pieceVisible = await ordre();
  verifie("la pièce est tout de même dessinée (elle est dans la vue)", pieceVisible.includes("A"));
  verifie("aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
}
await fermer();

// --- 2. Guilis, synthétique : le « ! » reste visible au-dessus de la pièce ----------------------
{
  // Marmotte à (22T, 9T) ; la pièce couvre le haut de son sprite et le « ! »
  const mx = 22 * T, my = 9 * T;
  const dxp = mx - 32, dyp = my - 56;
  let pj = null;
  for (let y = my + 2 * T; y <= my + 5 * T; y += 8) if (marcheOk(guilis, mx, y)) { pj = { x: mx, y }; break; }
  verifie("guilis : point d'essai praticable sous Marmotte", pj !== null);
  const donnees = {
    guilis: { png: aplat(64, 64), json: JSON.stringify({ map: "guilis", width: 64, height: 64, pieces: [[0, 0, 64, 64, dxp, dyp, my + 32]] }) }
  };
  await ouvre(sauvegarde("guilis", pj.x, pj.y), donnees);
  const cam = camera(guilis, pj);
  const img = decodePng(await p.screenshot({ path: join(OUT, "avant_synth_point_exclamation.png") }));
  // fenêtre à l'intérieur de la pièce, autour de la tête de Marmotte
  const c = px(cam, { x: mx, y: my - 30 });
  const r = partCouleur(img, c, 12, 14, MAGENTA);
  const o = await ordre();
  const bangs = o.filter((v) => v === "!").length;
  verifie("guilis : le « ! » de Marmotte est dessiné", bangs > 0, `${bangs} appels`);
  verifie("guilis : la pièce recouvre bien Marmotte (fenêtre quasi toute magenta)", r.part > 0.6, `${(r.part * 100).toFixed(1)} %`);
  // Le « ! » est blanc : il doit rester des pixels blancs dans la fenêtre malgré l'aplat
  const blancs = partCouleur(img, px(cam, { x: mx, y: my - 56 + 22 }), 14, 22, "ffffff");
  verifie("guilis : pixels blancs du « ! » visibles par-dessus l'avant-plan", blancs.n >= 4, `${blancs.n} px blancs`);
  // Ordre : dans le journal, chaque « ! » suit un dessin de l'atlas de sa propre image
  // (les images d'avant le chargement de l'atlas n'ont pas encore de pi�ce : on commence au premier A)
  const debut = o.indexOf("A");
  let ok = debut >= 0, vuA = true;
  for (const v of o.slice(debut)) { if (v === "A") vuA = true; else if (v === "!" && !vuA) ok = false; if (v === "!") vuA = false; }
  verifie("ordre de rendu : pièces puis « ! » à chaque image", ok);
  verifie("aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
  await fermer();
}

// --- 2b. Tri en Y d'une entité haute : Geoffrey (64x96) dans le hall d'ESIGELEC ---------------
// Geoffrey à (6,5T ; 7,5T) = (208 ; 240), sprite 64x96 centré : tête vers y 192, pieds vers 288.
// clé de tri = 240 + 24 = 264. Même pièce factice (aplat sur sa tête, y 150..250), deux yb :
//   yb 300 > 264 : Geoffrey est DERRIÈRE l'objet -> recouvert (magenta, "G" puis "A") ;
//   yb 250 <= 264 : Geoffrey est DEVANT l'objet -> sa tête n'est pas recouverte ("A" puis "G").
// Avec l'ancien rendu statique, le second cas était recouvert à tort.
{
  const gx = 6.5 * T, gy = 7.5 * T;
  const donneesHall = (yb) => ({
    esigelecHall: { png: aplat(96, 100), json: JSON.stringify({ map: "esigelecHall", width: 96, height: 100, pieces: [[0, 0, 96, 100, gx - 48, 150, yb]] }) }
  });
  const quetes = { capNormandie: { stage: "active", step: 3 } };
  const joueur = { x: 3 * T, y: 7.5 * T };
  const hall = { width: 16, height: 10 };
  // fenêtre sur la tête de Geoffrey, dans la pièce (y 192..250) et dans son sprite
  const tete = { x: gx, y: 215 };

  await ouvre(sauvegarde("esigelecHall", joueur.x, joueur.y, quetes), donneesHall(300));
  {
    const cam = camera(hall, joueur);
    const img = decodePng(await p.screenshot({ path: join(OUT, "avant_geoffrey_derriere.png") }));
    const r = partCouleur(img, px(cam, tete), 14, 14, MAGENTA);
    const o = await ordre();
    const g = o.lastIndexOf("G"), a = o.lastIndexOf("A");
    verifie("Geoffrey 96 px derrière l'objet (yb 300) : sa tête est recouverte", r.part > 0.97, `${(r.part * 100).toFixed(1)} % de magenta`);
    verifie("Geoffrey derrière : ordre « Geoffrey puis pièce »", g >= 0 && a >= 0 && g < a, `G@${g} A@${a}`);
    verifie("Geoffrey derrière : aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
  }
  await fermer();

  await ouvre(sauvegarde("esigelecHall", joueur.x, joueur.y, quetes), donneesHall(250));
  {
    const cam = camera(hall, joueur);
    const img = decodePng(await p.screenshot({ path: join(OUT, "avant_geoffrey_devant.png") }));
    const r = partCouleur(img, px(cam, tete), 14, 14, MAGENTA);
    const o = await ordre();
    const g = o.lastIndexOf("G"), a = o.lastIndexOf("A");
    verifie("Geoffrey 96 px devant l'objet (yb 250) : sa tête est visible (pas toute magenta)", r.part < 0.5, `${(r.part * 100).toFixed(1)} % de magenta`);
    verifie("Geoffrey devant : ordre « pièce puis Geoffrey »", g >= 0 && a >= 0 && a < g, `G@${g} A@${a}`);
    verifie("Geoffrey devant : aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
  }
  await fermer();

  // Clé égale : Poulpette à y 264 = clé de Geoffrey (240 + 24). Elle est dessinée après lui (dessus) ;
  // un cran plus haut (y 263) elle est dessinée avant (dessous). Pièce loin de là (yb 300, hors de leur zone).
  for (const [y, apres] of [[264, true], [263, false]]) {
    await ouvre(sauvegarde("esigelecHall", gx, y, quetes), donneesHall(300));
    const o = await ordre();
    const g = o.lastIndexOf("G"), pl = o.lastIndexOf("P");
    verifie(`clé égale : Poulpette y ${y} ${apres ? "après (au-dessus de)" : "avant (sous)"} Geoffrey`, g >= 0 && pl >= 0 && (apres ? pl > g : pl < g), `G@${g} P@${pl}`);
    await fermer();
  }

  // Poulpette (48 px, clé = y) : avec yb 250, à y 230 elle est derrière (recouverte), à y 262 devant
  // (sa tête monte jusqu'à y 238, dans la pièce, mais n'est pas recouverte).
  const pieceP = { esigelecHall: { png: aplat(96, 100), json: JSON.stringify({ map: "esigelecHall", width: 96, height: 100, pieces: [[0, 0, 96, 100, 120, 150, 250]] }) } };
  for (const [nom, y, attendu] of [["derrière (y 230 < yb 250)", 230, true], ["devant (y 262 >= yb 250)", 262, false]]) {
    const pj = { x: 168, y };
    await ouvre(sauvegarde("esigelecHall", pj.x, pj.y, {}), pieceP);
    const cam = camera(hall, pj);
    const img = decodePng(await p.screenshot({ path: join(OUT, `avant_poulpette_${attendu ? "derriere" : "devant"}.png`) }));
    const r = partCouleur(img, px(cam, { x: pj.x, y: 244 }), 3, 3, MAGENTA);
    verifie(`Poulpette 48 px ${nom} : ${attendu ? "recouverte" : "pas recouverte"}`, attendu ? r.part > 0.97 : r.part < 0.97, `${(r.part * 100).toFixed(1)} % de magenta`);
    await fermer();
  }
}

// --- 3. Replis ---------------------------------------------------------------------------------
async function sansAvant(nom, donnees, tolereReseau = false) {
  await ouvre(sauvegarde("audun", nord.x, nord.y), donnees);
  const cam = camera(audun, nord);
  const img = decodePng(await p.screenshot({ path: join(OUT, `avant_repli_${nom}.png`) }));
  const r = partCouleur(img, px(cam, nord), 20, 20, MAGENTA);
  const o = await ordre();
  verifie(`repli « ${nom} » : rendu actuel (aucun magenta, aucune pièce dessinée)`, r.n === 0 && !o.includes("A"), `magenta ${r.n}, A ${o.includes("A")}, requetes ${requetes.filter((n) => /avant/.test(n)).join()}`);
  const e = tolereReseau ? erreurs.filter((m) => !/Failed to load resource|ERR_/.test(m)) : erreurs;
  verifie(`repli « ${nom} » : aucune erreur JS/console${tolereReseau ? " (hors ressource volontairement refusée)" : ""}`, e.length === 0, e.join(" | "));
  await fermer();
}
await sansAvant("non déclaré", { retirer: ["audun"] });
await sansAvant("atlas 404", { audun: { png: null, json: donneesAudun.audun.json } }, true);
await sansAvant("json 404", { audun: { png: donneesAudun.audun.png, json: null } }, true);
await sansAvant("json illisible", { audun: { png: donneesAudun.audun.png, json: "{pas du json" } });
await sansAvant("autre carte", { audun: { png: donneesAudun.audun.png, json: JSON.stringify({ map: "dlr", pieces: [[0, 0, 96, 64, 100, 100, 200]] }) } });
await sansAvant("pièce hors atlas", { audun: { png: aplat(32, 32), json: JSON.stringify({ map: "audun", width: 32, height: 32, pieces: [[0, 0, 96, 64, PIECE.dx, PIECE.dy, PIECE.yb]] }) } });

// --- 4. Données réelles, carte par carte (si livrées) --------------------------------------------
// Pour chaque carte extérieure peinte dont l'atlas est livré et déclaré :
//   - Node : JSON cohérent (bonne carte, pièces dans l'atlas, triées par yb), transparence
//     binaire, chaque pièce copie exacte du fond peint, atlas < 2 Mio ;
//   - jeu : jusqu'à deux points « derrière » (sous la plus grande pièce, puis sous une pièce
//     moyenne : un toit, puis une cime) où Poulpette est entièrement cachée (la fenêtre autour
//     d'elle égale le fond peint), contre-épreuve atlas refusé (elle redevient visible), et un
//     point « devant » (au sud du bas de l'emprise, aucune pièce autour) où elle reste visible.
// Captures : avant_reel_<carte>_<cas>.png.
const dirAssets = join(racine, "public/assets");
const registre = JSON.parse(readFileSync(join(dirAssets, "assets.json"), "utf8"));
const CARTES = [
  { id: "audun", carte: audun, fond: "map_audun.png" },
  { id: "guilis", carte: guilis, fond: "map_guilis.png" },
  { id: "dodo", carte: new M.DodoIsland(), fond: "map_dodo.png" },
  { id: "normandie", carte: new M.Normandie(), fond: "map_normandie.png" },
  { id: "luxembourg", carte: new M.LuxembourgVille(), fond: "map_luxembourg.png" },
  { id: "dlr", carte: new M.Dlr(), fond: "map_dlr.png" },
  { id: "soller", carte: new M.Soller(), fond: "map_soller.png" },
  { id: "moselle", carte: new M.Moselle(), fond: "map_moselle.png" },
  { id: "jardinMoselle", carte: new M.JardinMoselleInterior(), fond: "map_jardin_moselle.png" }
];
const VUE = { w: VP.width / SC, h: VP.height / SC };
let nCartes = 0;
for (const { id, carte, fond: fondNom } of CARTES) {
  const nomPng = `map_${id}_avant.png`;
  const reelPng = join(dirAssets, nomPng);
  const reelJson = join(dirAssets, `map_${id}_avant.json`);
  if (!(existsSync(reelPng) && existsSync(reelJson) && registre.assets[nomPng])) {
    console.log(`-- ${id} : avant-plan non livré, ignoré`);
    continue;
  }
  nCartes++;
  const atlas = decodePng(readFileSync(reelPng));
  const data = JSON.parse(readFileSync(reelJson, "utf8"));
  const fond = decodePng(readFileSync(join(dirAssets, fondNom)));
  const W = carte.width * T, H = carte.height * T;
  console.log(`-- ${id} : atlas ${atlas.width}x${atlas.height} (${((atlas.width * atlas.height * 4) / 1048576).toFixed(1)} Mo décodé), ${data.pieces.length} pièces`);
  verifie(`${id} réel : JSON cohérent (carte, taille du monde, pièces dans l'atlas et triées par yb)`,
    data.map === id && data.width === W && data.height === H && fond.width === W && fond.height === H &&
      data.pieces.every(([sx, sy, w, h]) => sx + w <= atlas.width && sy + h <= atlas.height) &&
      data.pieces.every((q, i) => i === 0 || data.pieces[i - 1][6] <= q[6]));
  verifie(`${id} réel : atlas < 2 Mio`, statSync(reelPng).size < 2 * 1024 * 1024, `${statSync(reelPng).size} octets`);
  verifie(`${id} réel : transparence binaire (alpha 0 ou 255)`, (() => { for (let q = 3; q < atlas.pixels.length; q += 4) if (atlas.pixels[q] !== 0 && atlas.pixels[q] !== 255) return false; return true; })());
  // calque d'avant-plan reconstruit (masque opaque, monde)
  const couche = new Uint8Array(W * H);
  let differents = 0, sousYcut = 0;
  for (const [sx, sy, w, h, dx, dy, yb] of data.pieces)
    for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
      const a = ((sy + y) * atlas.width + sx + x) * 4;
      if (atlas.pixels[a + 3] === 0) continue;
      couche[(dy + y) * W + dx + x] = 1;
      if (dy + y >= yb - T) sousYcut++;
      const f = ((dy + y) * W + dx + x) * 4;
      if (atlas.pixels[a] !== fond.pixels[f] || atlas.pixels[a + 1] !== fond.pixels[f + 1] || atlas.pixels[a + 2] !== fond.pixels[f + 2]) differents++;
    }
  verifie(`${id} réel : chaque pièce reprend exactement les pixels du fond peint`, differents === 0, `${differents} px différents`);
  verifie(`${id} réel : aucun pixel sous la frontière yb - 32`, sousYcut === 0, `${sousYcut} px`);
  const opaqueAutour = (cx, cy, r) => {
    for (let y = Math.round(cy) - r; y <= Math.round(cy) + r; y++) for (let x = Math.round(cx) - r; x <= Math.round(cx) + r; x++) {
      if (x < 0 || y < 0 || x >= W || y >= H || !couche[y * W + x]) return false;
    }
    return true;
  };
  const libreAutour = (cx, cy, rx, ry) => {
    for (let y = Math.round(cy) - ry; y <= Math.round(cy) + ry; y++) for (let x = Math.round(cx) - rx; x <= Math.round(cx) + rx; x++) {
      if (x >= 0 && y >= 0 && x < W && y < H && couche[y * W + x]) return false;
    }
    return true;
  };
  // à l'écran, loin des bords (HUD : cœurs, joystick, bouton d'attaque)
  const auCentre = (w) => { const cam = camera(carte, w); const sx = (w.x - cam.x) / VUE.w, sy = (w.y - cam.y) / VUE.h; return sx > 0.2 && sx < 0.8 && sy > 0.2 && sy < 0.8; };
  // Fenêtre de 25×25 pixels réels autour de Poulpette comparée au fond peint. Une caméra
  // bornée au bord de la carte tombe sur une demi-unité (le jeu l'arrondit au pixel réel) :
  // on garde le meilleur des décalages de -2 à +2 pixels réels.
  const ecart = (img, cam, w) => {
    const c = px(cam, w);
    let best = null;
    for (let oy = -2; oy <= 2; oy++) for (let ox = -2; ox <= 2; ox++) {
      let diff = 0, tot = 0;
      for (let y = c.y - 12; y <= c.y + 12; y++)
        for (let x = c.x - 12; x <= c.x + 12; x++) {
          const wx = Math.floor(cam.x + (x + ox + 0.5) / K), wy = Math.floor(cam.y + (y + oy + 0.5) / K);
          const f = (wy * W + wx) * 4;
          const v = (fond.pixels[f] << 16) | (fond.pixels[f + 1] << 8) | fond.pixels[f + 2];
          tot++;
          if (lit(img, x, y) !== v) diff++;
        }
      if (!best || diff < best.diff) best = { diff, tot };
    }
    return best;
  };
  const parAire = [...data.pieces].sort((a, c) => c[2] * c[3] - a[2] * a[3]);
  const choix = [parAire[0], parAire[Math.floor(parAire.length / 2)]].filter((q, i, l) => q && l.indexOf(q) === i);
  let cas = 0, casDevant = 0;
  for (const piece of choix) {
    const [, , w, h, dx, dy, yb] = piece;
    let cible = null;
    for (let oy = h - 6; oy >= 5 && !cible; oy -= 3)
      for (let ox = 5; ox < w - 5 && !cible; ox += 3) {
        const wx = dx + ox, wy = dy + oy;
        if (opaqueAutour(wx, wy, 5) && marcheOk(carte, wx, wy) && auCentre({ x: wx, y: wy })) cible = { x: wx, y: wy };
      }
    if (!cible) { console.log(`-- ${id} : pas de point praticable sous la pièce ${piece.join(",")}`); continue; }
    cas++;
    // derrière : cachée
    await ouvre(sauvegarde(id, cible.x, cible.y), {}, 1800);
    let cam = camera(carte, cible);
    let img = decodePng(await p.screenshot({ path: join(OUT, `avant_reel_${id}_derriere${cas}.png`) }));
    let e = ecart(img, cam, cible);
    const o = await ordre();
    verifie(`${id} réel : pièces chargées et dessinées (drawImage de l'atlas)`, o.includes("A"));
    verifie(`${id} réel : derrière (${Math.round(cible.x)},${Math.round(cible.y)}, pièce yb=${yb}), Poulpette cachée : la fenêtre égale le fond peint`, e.diff === 0, `${e.diff}/${e.tot} px différents`);
    verifie(`${id} réel : aucune erreur console`, erreurs.length === 0, erreurs.join(" | "));
    await fermer();
    // contre-épreuve : atlas refusé, même point
    await ouvre(sauvegarde(id, cible.x, cible.y), { [id]: { png: null, json: null } }, 1800);
    cam = camera(carte, cible);
    img = decodePng(await p.screenshot({ path: join(OUT, `avant_reel_${id}_derriere${cas}_sans.png`) }));
    e = ecart(img, cam, cible);
    verifie(`${id} réel : sans l'atlas, Poulpette est visible au même point (contre-épreuve)`, e.diff > 100, `${e.diff}/${e.tot} px différents`);
    await fermer();
    // devant : au sud du bas de l'emprise, aucune pièce autour de son sprite
    let devant = null;
    for (let y = yb + R; y <= yb + 4 * T && !devant; y += 4)
      for (const ddx of [0, -16, 16, -32, 32, -48, 48]) {
        const q = { x: cible.x + ddx, y };
        if (marcheOk(carte, q.x, q.y) && libreAutour(q.x, q.y, 22, 26) && auCentre(q)) { devant = q; break; }
      }
    if (!devant) { console.log(`-- ${id} : pas de point devant la pièce ${piece.join(",")}`); continue; }
    await ouvre(sauvegarde(id, devant.x, devant.y), {}, 1800);
    cam = camera(carte, devant);
    img = decodePng(await p.screenshot({ path: join(OUT, `avant_reel_${id}_devant${cas}.png`) }));
    e = ecart(img, cam, devant);
    casDevant++;
    verifie(`${id} réel : devant (${Math.round(devant.x)},${Math.round(devant.y)}), Poulpette n'est jamais recouverte`, e.diff > 100, `${e.diff}/${e.tot} px différents du fond`);
    verifie(`${id} réel : aucune erreur console`, erreurs.length === 0, erreurs.join(" | "));
    await fermer();
  }
  verifie(`${id} réel : au moins un point « derrière » et un point « devant » essayés en jeu`, cas > 0 && casDevant > 0, `${cas} derrière, ${casDevant} devant`);
}
verifie("données réelles : au moins une carte livrée testée", nCartes > 0, `${nCartes} cartes`);

// --- 5. Captures « comme la joueuse la voit » : Poulpette à demi cachée -------------------------
// Mêmes poses que les planches de revue (assets-src/cartes/avant_revue.lua) : collée au nord
// d'un toit ou d'un arbre, la tête dépasse. Captures : avant_pose_<carte>_<pose>.png.
const POSES = {
  audun: [["derriere_arbre", 316, 276], ["derriere_facade", 784, 372]],
  guilis: [["derriere_arbre", 304, 276], ["cote_maison", 652, 224]],
  dodo: [["derriere_arbre", 784, 244]],
  normandie: [["derriere_esigelec", 900, 404], ["derriere_pommier", 560, 1012]],
  luxembourg: [["derriere_clausen", 860, 180], ["derriere_chene", 560, 788]],
  dlr: [["derriere_labo", 960, 180], ["derriere_chene", 656, 276]],
  soller: [["derriere_hotel", 1120, 372], ["derriere_palmier", 656, 468]],
  moselle: [["derriere_maison", 1600, 500], ["derriere_poirier", 816, 660]],
  jardinMoselle: [["derriere_pommier", 816, 180]]
};
for (const { id, carte } of CARTES) {
  if (!registre.assets[`map_${id}_avant.png`]) continue;
  for (const [nom, x, y] of POSES[id] ?? []) {
    verifie(`${id} pose ${nom} : praticable`, marcheOk(carte, x, y));
    await ouvre(sauvegarde(id, x, y), {}, 1800);
    await p.screenshot({ path: join(OUT, `avant_pose_${id}_${nom}.png`) });
    verifie(`${id} pose ${nom} : pièces dessinées, aucune erreur console`, (await ordre()).includes("A") && erreurs.length === 0, erreurs.join(" | "));
    await fermer();
  }
}

await b.close();
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
