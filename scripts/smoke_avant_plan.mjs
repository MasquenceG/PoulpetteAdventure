// Test de fumÃ©e de l'avant-plan 2.5D (src/game/render/AvantPlan.ts).
//
// DonnÃ©es : `map_X_avant.png` + `map_X_avant.json` (voir l'en-tÃªte d'AvantPlan.ts).
// Le test fonctionne en deux modes, sans rien Ã©crire dans public/ :
//   - SYNTHÃ‰TIQUE (toujours) : un atlas fabriquÃ© ici (un aplat magenta) est
//     servi par page.route, dÃ©clarÃ© dans un assets.json patchÃ©, pour Audun
//     (au-dessus d'un mirabellier) et les Guilis (au-dessus de Marmotte, pour
//     le Â« ! Â»). Mesure : couleur de l'aplat Ã  l'Ã©cran.
//   - RÃ‰EL (si public/assets/map_audun_avant.{png,json} existent et sont
//     dÃ©clarÃ©s dans assets.json) : les vraies piÃ¨ces d'Audun. Mesure : la
//     fenÃªtre autour de Poulpette Ã©gale le fond peint quand elle est cachÃ©e
//     (au nord d'un houppier), et en diffÃ¨re quand elle est devant (au sud).
// VÃ©rifie aussi : atlas bloquÃ© / JSON absent / piÃ¨ces hors atlas = rendu
// actuel sans erreur, console propre, aucun appel rÃ©seau pour une carte dont
// l'atlas n'est pas dÃ©clarÃ©.
// Captures dans SHOTS_DIR : avant_*.png.
//
// Depuis la racine (build, preview et test dans le mÃªme conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_avant_plan.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync, readFileSync, existsSync } from "node:fs";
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
const K = SC * DPR; // pixels rÃ©els par unitÃ© monde (entier)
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

// --- donnÃ©es du jeu ---------------------------------------------------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "avant-plan-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Audun, AUDUN_MONSTER_SPAWNS } from ${src("world/Audun.ts")};
export { GuilisIsland } from ${src("world/GuilisIsland.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const audun = new M.Audun();
const guilis = new M.GuilisIsland();

function sauvegarde(carte, x, y) {
  const tues = {};
  for (let i = 0; i < 30; i++) { tues[`audun:${i}`] = Date.now(); tues[`guilis:${i}`] = Date.now(); }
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
      capMajorque: { stage: "none", step: 0 }
    },
    nodesTaken: {},
    spawnsKilled: tues,
    flags: { talkedTo: [], seenSkillToast: true, boatUnlocked: true, seen: ["map:audun", "map:guilis", "audun_arrivee", "marmotte:photo_hint"] },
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
 * chaque carte listÃ©e est dÃ©clarÃ©e dans assets.json (patchÃ© au vol) et servie
 * par route. Une carte absente de `donnees` n'est pas dÃ©clarÃ©e.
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
    // Journal d'ordre des appels : avant-plan (drawImage de l'atlas) et Â« ! Â»
    window.__ordre = [];
    const di = CanvasRenderingContext2D.prototype.drawImage;
    CanvasRenderingContext2D.prototype.drawImage = function (img, ...a) {
      if (img && img.src && img.src.includes("_avant.png") && window.__ordre.length < 5000) window.__ordre.push("A");
      return di.call(this, img, ...a);
    };
    const ft = CanvasRenderingContext2D.prototype.fillText;
    CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
      if (t === "!" && window.__ordre.length < 5000) window.__ordre.push("!");
      return ft.call(this, t, x, y, w);
    };
  }, [save]);
  // Service worker : on veut passer par le rÃ©seau (et nos routes), pas le prÃ©cache
  await ctx.route("**/*", async (route) => {
    const url = route.request().url();
    const nom = url.split("/").pop().split("?")[0];
    requetes.push(nom);
    if (nom === "assets.json") {
      const res = await route.fetch();
      const reg = await res.json();
      for (const carte of Object.keys(donnees)) reg.assets[`map_${carte}_avant.png`] = { note: "test" };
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
/** Pixel rÃ©el (capture) du point monde w. */
const px = (cam, w) => ({ x: Math.round((w.x - cam.x) * K), y: Math.round((w.y - cam.y) * K) });
function lit(img, x, y) {
  if (x < 0 || y < 0 || x >= img.width || y >= img.height) return -1;
  const q = (y * img.width + x) * 4;
  return (img.pixels[q] << 16) | (img.pixels[q + 1] << 8) | img.pixels[q + 2];
}
/** Pourcentage de pixels rÃ©els de la fenÃªtre (centre c, demi-taille h/v en unitÃ©s monde) Ã©gaux Ã  `hex`. */
function partCouleur(img, c, hx, hy, hex) {
  const cible = parseInt(hex, 16);
  let n = 0, tot = 0;
  for (let y = c.y - Math.round(hy * K); y <= c.y + Math.round(hy * K); y++)
    for (let x = c.x - Math.round(hx * K); x <= c.x + Math.round(hx * K); x++) { tot++; if (lit(img, x, y) === cible) n++; }
  return { n, tot, part: n / tot };
}
const ordre = () => p.evaluate(() => window.__ordre.slice());
function marcheOk(carte, x, y) { return !carte.collides(x, y, R); }

// --- 1. Audun, synthÃ©tique : au nord d'un mirabellier, puis devant le tronc --------------------
// Mirabellier (9,9) : tronc sur la tuile, houppier au-dessus. PiÃ¨ce factice : aplat 96x64
// posÃ© juste au-dessus du tronc (bas de la piÃ¨ce = haut du tronc), yb = bas de la tuile.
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
  verifie("synthÃ©tique : Poulpette au nord du tronc, recouverte par la piÃ¨ce", r.part > 0.97, `${(r.part * 100).toFixed(1)} % de magenta`);
  const o = await ordre();
  verifie("avant-plan dessinÃ© (drawImage de l'atlas)", o.includes("A"));
  verifie("aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
  const reqs = requetes.filter((n) => /_avant\./.test(n));
  verifie("seule la carte dÃ©clarÃ©e est demandÃ©e (png + json d'Audun)", reqs.sort().join() === "map_audun_avant.json,map_audun_avant.png", reqs.join());
}
await fermer();

await ouvre(sauvegarde("audun", sud.x, sud.y), donneesAudun);
{
  const cam = camera(audun, sud);
  const img = decodePng(await p.screenshot({ path: join(OUT, "avant_synth_sud.png") }));
  const c = px(cam, sud);
  const r = partCouleur(img, c, 20, 20, MAGENTA);
  verifie("synthÃ©tique : Poulpette devant le tronc, jamais recouverte (aucun magenta)", r.n === 0, `${r.n} px magenta`);
  // Poulpette (blanche) bien lÃ  : le centre n'est pas la couleur du fond autour
  const centre = lit(img, c.x, c.y);
  const coin = lit(img, c.x - Math.round(40 * K), c.y);
  verifie("Poulpette visible au centre (pixel diffÃ©rent du sol voisin)", centre !== coin, `centre #${centre.toString(16)} sol #${coin.toString(16)}`);
  const pieceVisible = await ordre();
  verifie("la piÃ¨ce est tout de mÃªme dessinÃ©e (elle est dans la vue)", pieceVisible.includes("A"));
  verifie("aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
}
await fermer();

// --- 2. Guilis, synthÃ©tique : le Â« ! Â» reste visible au-dessus de la piÃ¨ce ----------------------
{
  // Marmotte Ã  (22T, 9T) ; la piÃ¨ce couvre le haut de son sprite et le Â« ! Â»
  const mx = 22 * T, my = 9 * T;
  const dxp = mx - 32, dyp = my - 56;
  let pj = null;
  for (let y = my + 2 * T; y <= my + 5 * T; y += 8) if (marcheOk(guilis, mx, y)) { pj = { x: mx, y }; break; }
  verifie("guilis : point d'essai praticable sous Marmotte", pj !== null);
  const donnees = {
    guilis: { png: aplat(64, 64), json: JSON.stringify({ map: "guilis", width: 64, height: 64, pieces: [[0, 0, 64, 64, dxp, dyp, my + 16]] }) }
  };
  await ouvre(sauvegarde("guilis", pj.x, pj.y), donnees);
  const cam = camera(guilis, pj);
  const img = decodePng(await p.screenshot({ path: join(OUT, "avant_synth_point_exclamation.png") }));
  // fenÃªtre Ã  l'intÃ©rieur de la piÃ¨ce, autour de la tÃªte de Marmotte
  const c = px(cam, { x: mx, y: my - 30 });
  const r = partCouleur(img, c, 12, 14, MAGENTA);
  const o = await ordre();
  const bangs = o.filter((v) => v === "!").length;
  verifie("guilis : le Â« ! Â» de Marmotte est dessinÃ©", bangs > 0, `${bangs} appels`);
  verifie("guilis : la piÃ¨ce recouvre bien Marmotte (fenÃªtre quasi toute magenta)", r.part > 0.6, `${(r.part * 100).toFixed(1)} %`);
  // Le Â« ! Â» est blanc : il doit rester des pixels blancs dans la fenÃªtre malgrÃ© l'aplat
  const blancs = partCouleur(img, px(cam, { x: mx, y: my - 56 + 22 }), 14, 22, "ffffff");
  verifie("guilis : pixels blancs du Â« ! Â» visibles par-dessus l'avant-plan", blancs.n >= 4, `${blancs.n} px blancs`);
  // Ordre : dans le journal, chaque Â« ! Â» suit un dessin de l'atlas de sa propre image
  // (les images d'avant le chargement de l'atlas n'ont pas encore de pièce : on commence au premier A)
  const debut = o.indexOf("A");
  let ok = debut >= 0, vuA = true;
  for (const v of o.slice(debut)) { if (v === "A") vuA = true; else if (v === "!" && !vuA) ok = false; if (v === "!") vuA = false; }
  verifie("ordre de rendu : piÃ¨ces puis Â« ! Â» Ã  chaque image", ok);
  verifie("aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
  await fermer();
}

// --- 3. Replis ---------------------------------------------------------------------------------
async function sansAvant(nom, donnees, tolereReseau = false) {
  await ouvre(sauvegarde("audun", nord.x, nord.y), donnees);
  const cam = camera(audun, nord);
  const img = decodePng(await p.screenshot({ path: join(OUT, `avant_repli_${nom}.png`) }));
  const r = partCouleur(img, px(cam, nord), 20, 20, MAGENTA);
  const o = await ordre();
  verifie(`repli Â« ${nom} Â» : rendu actuel (aucun magenta, aucune piÃ¨ce dessinÃ©e)`, r.n === 0 && !o.includes("A"));
  const e = tolereReseau ? erreurs.filter((m) => !/Failed to load resource|ERR_/.test(m)) : erreurs;
  verifie(`repli Â« ${nom} Â» : aucune erreur JS/console${tolereReseau ? " (hors ressource volontairement refusÃ©e)" : ""}`, e.length === 0, e.join(" | "));
  await fermer();
}
await sansAvant("non dÃ©clarÃ©", {});
await sansAvant("atlas 404", { audun: { png: null, json: donneesAudun.audun.json } }, true);
await sansAvant("json 404", { audun: { png: donneesAudun.audun.png, json: null } }, true);
await sansAvant("json illisible", { audun: { png: donneesAudun.audun.png, json: "{pas du json" } });
await sansAvant("autre carte", { audun: { png: donneesAudun.audun.png, json: JSON.stringify({ map: "dlr", pieces: [[0, 0, 96, 64, 100, 100, 200]] }) } });
await sansAvant("piÃ¨ce hors atlas", { audun: { png: aplat(32, 32), json: JSON.stringify({ map: "audun", width: 32, height: 32, pieces: [[0, 0, 96, 64, PIECE.dx, PIECE.dy, PIECE.yb]] }) } });

// --- 4. DonnÃ©es rÃ©elles (si livrÃ©es) -------------------------------------------------------------
const dirAssets = join(racine, "public/assets");
const reelPng = join(dirAssets, "map_audun_avant.png");
const reelJson = join(dirAssets, "map_audun_avant.json");
const registre = JSON.parse(readFileSync(join(dirAssets, "assets.json"), "utf8"));
if (existsSync(reelPng) && existsSync(reelJson) && registre.assets["map_audun_avant.png"]) {
  const atlas = decodePng(readFileSync(reelPng));
  const data = JSON.parse(readFileSync(reelJson, "utf8"));
  const fond = decodePng(readFileSync(join(dirAssets, "map_audun.png")));
  console.log(`-- donnÃ©es rÃ©elles : atlas ${atlas.width}x${atlas.height}, ${data.pieces.length} piÃ¨ces`);
  verifie("rÃ©el : JSON cohÃ©rent (carte audun, piÃ¨ces dans l'atlas et triÃ©es par yb)",
    data.map === "audun" && data.pieces.every(([sx, sy, w, h]) => sx + w <= atlas.width && sy + h <= atlas.height) &&
      data.pieces.every((q, i) => i === 0 || data.pieces[i - 1][6] <= q[6]));
  verifie("rÃ©el : transparence binaire (alpha 0 ou 255)", (() => { for (let q = 3; q < atlas.pixels.length; q += 4) if (atlas.pixels[q] !== 0 && atlas.pixels[q] !== 255) return false; return true; })());
  verifie("rÃ©el : chaque piÃ¨ce reprend exactement les pixels du fond peint", (() => {
    for (const [sx, sy, w, h, dx, dy] of data.pieces)
      for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) {
        const a = ((sy + y) * atlas.width + sx + x) * 4;
        if (atlas.pixels[a + 3] === 0) continue;
        const f = ((dy + y) * fond.width + dx + x) * 4;
        if (atlas.pixels[a] !== fond.pixels[f] || atlas.pixels[a + 1] !== fond.pixels[f + 1] || atlas.pixels[a + 2] !== fond.pixels[f + 2]) return false;
      }
    return true;
  })());
  // Cherche une fenÃªtre 9x9 opaque dont le centre est praticable, puis un point devant la piÃ¨ce
  const opaque = (px0, py0) => { const a = (py0 * atlas.width + px0) * 4; return atlas.pixels[a + 3] === 255; };
  let cible = null;
  const triees = [...data.pieces].sort((a, c) => c[2] * c[3] - a[2] * a[3]);
  for (const [sx, sy, w, h, dx, dy, yb] of triees) {
    for (let oy = 5; oy < h - 5 && !cible; oy += 3)
      for (let ox = 5; ox < w - 5 && !cible; ox += 3) {
        let plein = true;
        for (let j = -4; j <= 4 && plein; j++) for (let i = -4; i <= 4; i++) if (!opaque(sx + ox + i, sy + oy + j)) { plein = false; break; }
        const wx = dx + ox, wy = dy + oy;
        if (plein && marcheOk(audun, wx, wy)) cible = { wx, wy, dx, dy, w, h, yb };
      }
    if (cible) break;
  }
  verifie("rÃ©el : un point praticable sous un houppier trouvÃ©", cible !== null);
  if (cible) {
    const ecart = (img, cam, w) => {
      const c = px(cam, w);
      let diff = 0, tot = 0;
      for (let y = c.y - 12; y <= c.y + 12; y++)
        for (let x = c.x - 12; x <= c.x + 12; x++) {
          const wx = Math.floor(cam.x + (x + 0.5) / K), wy = Math.floor(cam.y + (y + 0.5) / K);
          const f = (wy * fond.width + wx) * 4;
          const v = (fond.pixels[f] << 16) | (fond.pixels[f + 1] << 8) | fond.pixels[f + 2];
          tot++;
          if (lit(img, x, y) !== v) diff++;
        }
      return { diff, tot };
    };
    const pn = { x: cible.wx, y: cible.wy };
    await ouvre(sauvegarde("audun", pn.x, pn.y), {}, 1800); // atlas rÃ©el dÃ©clarÃ© dans assets.json public
    // (dÃ©clarÃ© dans public : pas de route de donnÃ©es ; le patch d'assets.json est neutre)
    let cam = camera(audun, pn);
    let img = decodePng(await p.screenshot({ path: join(OUT, "avant_reel_nord.png") }));
    let e = ecart(img, cam, pn);
    verifie("rÃ©el : au nord (sous le houppier), la fenÃªtre autour de Poulpette Ã©gale le fond peint", e.diff === 0, `${e.diff}/${e.tot} px diffÃ©rents`);
    verifie("rÃ©el : aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
    await fermer();
    // MÃªme point, atlas refusÃ© : Poulpette est visible (la fenÃªtre diffÃ¨re du fond)
    await ouvre(sauvegarde("audun", pn.x, pn.y), { audun: { png: null, json: null } }, 1800);
    cam = camera(audun, pn);
    img = decodePng(await p.screenshot({ path: join(OUT, "avant_reel_nord_sans.png") }));
    e = ecart(img, cam, pn);
    verifie("rÃ©el : sans l'atlas, Poulpette est visible au mÃªme point (contre-Ã©preuve)", e.diff > 100, `${e.diff}/${e.tot} px diffÃ©rents`);
    await fermer();
    // Devant : sous le bas de l'emprise, la piÃ¨ce ne recouvre pas Poulpette
    let ps = null;
    for (let y = cible.yb + R; y <= cible.yb + 4 * T; y += 4) if (marcheOk(audun, cible.wx, y)) { ps = { x: cible.wx, y }; break; }
    verifie("rÃ©el : un point praticable devant la piÃ¨ce trouvÃ©", ps !== null);
    if (ps) {
      await ouvre(sauvegarde("audun", ps.x, ps.y), {}, 1800);
      cam = camera(audun, ps);
      img = decodePng(await p.screenshot({ path: join(OUT, "avant_reel_sud.png") }));
      e = ecart(img, cam, ps);
      verifie("rÃ©el : au sud (devant le tronc), Poulpette n'est jamais recouverte", e.diff > 100, `${e.diff}/${e.tot} px diffÃ©rents du fond`);
      verifie("rÃ©el : aucune erreur console", erreurs.length === 0, erreurs.join(" | "));
      await fermer();
    }
  }
} else {
  console.log("-- donnÃ©es rÃ©elles non livrÃ©es : section ignorÃ©e");
}

await b.close();
console.log(`${nOk} vÃ©rifications OK, ${echecs.length} Ã©chec(s)`);
if (echecs.length) process.exit(1);
