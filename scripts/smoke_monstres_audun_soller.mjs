// Test de fumée des sprites Aseprite des monstres d'Audun-le-Tiche (Droguée,
// Guêpe de mirabelle) et de Port de Sóller (Méduse, Touriste).
//
// Partie 1 (Node) : les quatre planches livrées dans public/assets/ ont la
//   taille déclarée dans Sprites.ts (4 × 144 × 144) et dans assets.json, ne
//   contiennent aucune transparence partielle, rien ne touche le bord d'une
//   frame, et chaque planche contient la teinte de base de son placeholder
//   (les tests de smoke_audun_soller.mjs la comptent à l'écran).
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625, zoom
//   entier 3) : pour chaque monstre, Poulpette posée hors de portée de
//   détection près d'un point d'apparition :
//   - la planche est chargée (requête réussie) ;
//   - le monstre est DESSINÉ avec ses teintes propres (absentes des
//     placeholders et des tuiles), dans un carré autour de son point
//     d'apparition, et plus aucune couleur propre au placeholder n'est à
//     l'écran ;
//   - il est ANIMÉ (les pixels de ses teintes changent d'une capture à
//     l'autre) ;
//   - Méduse : elle reste dans l'eau (centre de ses pixels à gauche du
//     rivage) ; Droguée : yeux rouges (#d62828) et volutes à l'écran.
//   Puis Poulpette à portée d'une Guêpe et d'un Touriste : le télégraphe
//   (frame 1 agrandie de 20 %) se voit : surface x1,25 à x1,7 de celle du même
//   monstre en patrouille.
//   Aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : audun_sprite_droguee.png, audun_sprite_guepe.png,
// soller_sprite_meduse.png, soller_sprite_touriste.png,
// audun_guepe_telegraphe.png, soller_touriste_telegraphe.png.
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_monstres_audun_soller.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const SC = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR; // px CSS par unité monde
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });

const echecs = [];
let nOk = 0;
function verifie(nom, ok, detail = "") {
  if (ok) nOk++;
  else echecs.push(nom);
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
}

// --- vraies classes du jeu -----------------------------------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "audun-soller-monstres-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Audun, AUDUN_MONSTER_SPAWNS } from ${src("world/Audun.ts")};
export { Soller, SOLLER_MONSTER_SPAWNS } from ${src("world/Soller.ts")};
export { MONSTER_KINDS } from ${src("entities/Monster.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { Tile } from ${src("constants.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const audun = new M.Audun();
const soller = new M.Soller();
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });

// --- 1. Planches livrées ------------------------------------------------------------------
const MONSTRES = [
  { kind: "droguee", png: "monster_droguee.png", base: "e8dcc0", carte: "audun", map: audun, spawns: M.AUDUN_MONSTER_SPAWNS, dist: 140,
    teintes: ["d39a3a", "7c9c66", "a3552e"], placeholder: ["8a5a3a"], capture: "audun_sprite_droguee.png" },
  { kind: "guepe_mirabelle", png: "monster_guepe_mirabelle.png", base: "e8b92b", carte: "audun", map: audun, spawns: M.AUDUN_MONSTER_SPAWNS, dist: 140,
    teintes: ["f8e08a", "c48f1c", "cfe1f2", "f0a23a"], placeholder: [], capture: "audun_sprite_guepe.png" },
  { kind: "meduse", png: "monster_meduse.png", base: "c8a8e8", carte: "soller", map: soller, spawns: M.SOLLER_MONSTER_SPAWNS, dist: 0,
    teintes: ["f3eafc", "a487cf", "f5bfe0", "1b467e"], placeholder: [], capture: "soller_sprite_meduse.png" },
  { kind: "touriste", png: "monster_touriste.png", base: "7fb4d9", carte: "soller", map: soller, spawns: M.SOLLER_MONSTER_SPAWNS, dist: 140,
    teintes: ["e0604a", "f2b08e", "fbf7ec", "e0704a"], placeholder: ["2a2a2a", "fffbe0"], capture: "soller_sprite_touriste.png" }
];
const declares = JSON.parse(readFileSync(join(racine, "public/assets/assets.json"), "utf8")).assets;
for (const m of MONSTRES) {
  const def = M.SPRITES[`monster_${m.kind}`];
  const { width, height, pixels } = decodePng(readFileSync(join(racine, "public/assets", m.png)));
  const d = declares[m.png];
  verifie(`${m.png} : déclaré Aseprite dans assets.json (4 × 144 × 144)`, d && /Aseprite/.test(d.outil) && d.frames === 4 && d.frameWidth === 144 && d.frameHeight === 144);
  verifie(`${m.png} : ${width}×${height} = frames × largeur de Sprites.ts, affiché 48×48`,
    def.frames === 4 && width === def.frames * def.frameWidth && height === def.frameHeight && def.drawWidth === 48 && def.drawHeight === 48);
  let partiel = 0, bord = 0, base = 0;
  const cible = parseInt(m.base, 16);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const q = (y * width + x) * 4, a = pixels[q + 3];
      if (a !== 0 && a !== 255) partiel++;
      if (a === 255) {
        const fx = x % 144;
        if (fx === 0 || fx === 143 || y === 0 || y === height - 1) bord++;
        if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) base++;
      }
    }
  }
  verifie(`${m.png} : aucune transparence partielle`, partiel === 0, `${partiel} px`);
  verifie(`${m.png} : rien ne touche le bord d'une frame`, bord === 0, `${bord} px`);
  verifie(`${m.png} : teinte de base du placeholder #${m.base} présente`, base > 200, `${base} px`);
}

// --- navigateur -------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
  "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:audun", "audun_arrivee", "map:soller", "soller_arrivee"];
function sauvegarde(carte, pos) {
  return {
    version: M.SAVE_VERSION,
    currentMap: carte,
    player: { x: pos.x, y: pos.y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: carte === "audun" ? { stage: "active", step: 1 } : { stage: "done", step: 4 },
      capMajorque: carte === "audun" ? { stage: "none", step: 0 } : { stage: "active", step: 1 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun"], seenSkillToast: true, boatUnlocked: true, seen: VUES },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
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
  }, [save, debug]);
  p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
  await p.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(attente);
}
const pause = (ms) => p.waitForTimeout(ms);
const charges = () => p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name.split("/").pop()));

/** Caméra du jeu (Game.updateCamera) : Poulpette au centre, bornée à la carte. */
function camera(carte, pos) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const W = carte.width * T, H = carte.height * T;
  return { x: Math.max(0, Math.min(pos.x - viewW / 2, W - viewW)), y: Math.max(0, Math.min(pos.y - viewH / 2, H - viewH)) };
}
/** Point du monde -> px CSS à l'écran. */
const ecran = (cam, w) => ({ x: (w.x - cam.x) * SC, y: (w.y - cam.y) * SC });

/** Pixels de couleurs exactes (liste hex), éventuellement dans un carré CSS de demi-côté r centré sur c ; empreinte et centre. */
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
function posLibre(carte, cx, cy, dist, eauInterdite = true) {
  for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
    const x = cx + dx * dist, y = cy + dy * dist;
    const eau = carte.get(Math.floor(x / T), Math.floor(y / T)) === M.Tile.Water;
    if (!carte.collides(x, y, 12) && !(eauInterdite && eau)) return { x, y };
  }
  return null;
}

// --- 2. Chaque monstre dessiné et animé, dans son décor ---------------------------------
for (const m of MONSTRES) {
  const s = m.spawns.find((q) => q.kind === m.kind);
  const c = centre(s.tx, s.ty);
  // Méduse : Poulpette sur le sable, trois tuiles à droite du rivage de sa ligne
  let pos = null;
  if (m.kind === "meduse") {
    let tx = s.tx;
    while (m.map.get(tx, s.ty) === M.Tile.Water) tx++;
    pos = centre(tx + 2, s.ty);
  } else pos = posLibre(m.map, c.x, c.y, m.dist);
  verifie(`${m.kind} : position de Poulpette libre, hors de l'eau`, pos && !m.map.collides(pos.x, pos.y, 12) && m.map.get(Math.floor(pos.x / T), Math.floor(pos.y / T)) !== M.Tile.Water);
  if (!pos) continue;
  verifie(`${m.kind} : Poulpette hors de portée de détection (${Math.hypot(pos.x - c.x, pos.y - c.y).toFixed(0)} > ${M.MONSTER_KINDS[m.kind].detectRange})`,
    Math.hypot(pos.x - c.x, pos.y - c.y) > M.MONSTER_KINDS[m.kind].detectRange + 8);
  await ouvre(sauvegarde(m.carte, pos), { god: true });
  verifie(`${m.kind} : planche ${m.png} chargée`, (await charges()).includes(m.png));
  const cam = camera(m.map, pos);
  const sc = ecran(cam, c);
  const R = 72 * SC; // patrouille (40) + demi-sprite, en px CSS
  const vues = [];
  for (let k = 0; k < 8; k++) {
    const buf = await p.screenshot();
    if (k === 0) writeFileSync(join(OUT, m.capture), buf);
    vues.push({ ...compte(buf, m.teintes, sc, R), ph: m.placeholder.length ? compte(buf, m.placeholder).n : 0, base: compte(buf, [m.base], sc, R).n,
      rouge: compte(buf, ["d62828"], sc, R).n, fumee: compte(buf, ["6fcf8a", "e88aa8"], sc, R).n });
    await pause(120);
  }
  verifie(`${m.kind} : sprite dessiné près de son point d'apparition`, vues.every((v) => v.n > 150), vues.map((v) => v.n).join("/"));
  verifie(`${m.kind} : teinte de base #${m.base} à l'écran`, vues.every((v) => v.base > 60), vues.map((v) => v.base).join("/"));
  if (m.placeholder.length) verifie(`${m.kind} : plus de placeholder`, vues.every((v) => v.ph === 0), vues.map((v) => v.ph).join("/"));
  verifie(`${m.kind} : sprite animé`, new Set(vues.map((v) => v.h)).size >= 3, `${new Set(vues.map((v) => v.h)).size} empreintes`);
  if (m.kind === "droguee") {
    verifie("droguee : yeux rouges (#d62828) à l'écran", vues.every((v) => v.rouge > 20), vues.map((v) => v.rouge).join("/"));
    verifie("droguee : volutes vertes et roses à l'écran", vues.every((v) => v.fumee > 30), vues.map((v) => v.fumee).join("/"));
  }
  if (m.kind === "meduse") {
    // Centre de ses pixels (px CSS -> monde) à gauche du premier sable de sa ligne
    let tx = s.tx;
    while (m.map.get(tx, s.ty) === M.Tile.Water) tx++;
    const xs = vues.map((v) => v.x / SC + cam.x);
    verifie(`meduse : reste dans l'eau (centre x ${xs.map((x) => x.toFixed(0)).join("/")} < rivage ${tx * T})`, xs.every((x) => x < tx * T));
  }
  await ctx.close();
}

// --- 3. Télégraphe des chargeurs : la frame 1 agrandie de 20 % ---------------------------
// Référence : le même monstre en patrouille, Poulpette hors de portée (taille
// normale, médiane de ses frames). Puis Poulpette à portée, captures dès le
// chargement : le premier télégraphe a lieu près de son point d'apparition,
// loin de Poulpette (ensuite il se fait sous elle, qui est dessinée par-dessus
// les monstres). Teintes propres au sprite seulement (le placeholder, qui
// gonfle aussi, ne doit pas compter).
for (const t of [
  { kind: "guepe_mirabelle", carte: "audun", map: audun, spawns: M.AUDUN_MONSTER_SPAWNS, tx: 10, ty: 11, dist: 95, teintes: ["f8e08a", "c48f1c", "8f6214", "5e4628"], capture: "audun_guepe_telegraphe.png" },
  { kind: "touriste", carte: "soller", map: soller, spawns: M.SOLLER_MONSTER_SPAWNS, tx: 24, ty: 22, dist: 95, teintes: ["e0604a", "f2b08e", "e0704a", "5b8fbc", "fbf7ec"], capture: "soller_touriste_telegraphe.png" }
]) {
  const s = t.spawns.find((q) => q.kind === t.kind && q.tx === t.tx && q.ty === t.ty);
  verifie(`${t.kind}(${t.tx},${t.ty}) : point d'apparition trouvé`, !!s);
  if (!s) continue;
  const c = centre(s.tx, s.ty);
  const R = 72 * SC;
  // a. référence, hors de portée
  const loin = posLibre(t.map, c.x, c.y, 150);
  await ouvre(sauvegarde(t.carte, loin), { god: true });
  const ref = [];
  for (let k = 0; k < 8; k++) {
    ref.push(compte(await p.screenshot(), t.teintes, ecran(camera(t.map, loin), c), R).n);
    await pause(110);
  }
  await ctx.close();
  ref.sort((a, b2) => a - b2);
  const n0 = ref[4];
  // b. à portée, dès le chargement
  const pos = posLibre(t.map, c.x, c.y, t.dist);
  verifie(`${t.kind} : Poulpette à portée (${t.dist} < ${M.MONSTER_KINDS[t.kind].detectRange})`, pos && t.dist < M.MONSTER_KINDS[t.kind].detectRange);
  if (!pos) continue;
  ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([sv, dbg]) => {
    localStorage.setItem("poulpette_save", JSON.stringify(sv));
    localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
  }, [sauvegarde(t.carte, pos), { god: true }]);
  p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  await p.goto("http://127.0.0.1:4173/", { waitUntil: "domcontentloaded" });
  const sc = ecran(camera(t.map, pos), c);
  let best = { n: 0, buf: null };
  const ns = [];
  for (let k = 0; k < 30; k++) {
    const buf = await p.screenshot();
    const n = compte(buf, t.teintes, sc, R).n;
    ns.push(n);
    if (n > best.n) best = { n, buf };
  }
  verifie(`${t.kind} : télégraphe visible (agrandi : ${best.n} px contre ${n0} en patrouille, x${(best.n / n0).toFixed(2)} ; attendu ~x1,44)`,
    n0 > 150 && best.n / n0 > 1.25 && best.n / n0 < 1.7, ns.join("/"));
  if (best.buf) writeFileSync(join(OUT, t.capture), best.buf);
  await ctx.close();
}

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
