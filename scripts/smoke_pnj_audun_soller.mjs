// Test de fumée des PNJ Aseprite d'Audun-le-Tiche et de Port de Sóller :
// Propriétaire (Dernier appartement), Serveuse (Restaurant de paëlla) et
// Bébé-Poulpette (chambre 44).
//
// Partie 1 (Node) : planches livrées à la taille de Sprites.ts / assets.json,
//   aucune transparence partielle, rien ne touche le bord d'une frame, teinte
//   de base du placeholder présente (#6e5a46, #d9d4c8, #f08a3c : le test
//   smoke_audun_soller.mjs compte l'orange de Bébé-Poulpette à l'écran), bas
//   du dessin sur la ligne du cercle de collision (centre + 12).
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625, zoom
//   entier 3) : dans chaque intérieur, Poulpette à côté du PNJ :
//   - la planche est chargée ;
//   - le PNJ est DESSINÉ à sa place (teintes propres au sprite autour de son
//     point, plus aucune couleur d'œil du placeholder à l'écran) ;
//   - il est ANIMÉ (frames d'attente, 4 images/s) ;
//   - un tap sur lui ouvre son dialogue ;
//   - aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : pnj_proprietaire.png, pnj_serveuse.png,
// pnj_bebe_poulpette.png (et *_dialogue.png).
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_pnj_audun_soller.mjs"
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

const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "pnj-audun-soller-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { DernierAppartementInterior } from ${src("world/DernierAppartementInterior.ts")};
export { RestaurantPaellaInterior } from ${src("world/RestaurantPaellaInterior.ts")};
export { Chambre44Interior } from ${src("world/Chambre44Interior.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const dernier = new M.DernierAppartementInterior();
const resto = new M.RestaurantPaellaInterior();
const chambre = new M.Chambre44Interior();

const PNJ = [
  { id: "proprietaire", png: "npc_proprietaire.png", base: "6e5a46", carte: "dernierAppartement", map: dernier, spot: dernier.proprietaireSpot, joueur: { dx: 0, dy: 2 * T },
    teintes: ["b6b4ae", "8e7760", "c49a34", "c9cfb6"], oeil: "e8c49a", texte: "Je cherche un couple", capture: "pnj_proprietaire" },
  { id: "serveuse", png: "npc_serveuse.png", base: "d9d4c8", carte: "restaurantPaella", map: resto, spot: resto.serveuseSpot, joueur: { dx: 0, dy: 2 * T },
    teintes: ["c8433a", "dc9c74", "61392a", "fbfaf5"], oeil: "3a2a1a", texte: "Bienvenue", capture: "pnj_serveuse" },
  { id: "bebe_poulpette", png: "npc_bebe_poulpette.png", base: "f08a3c", carte: "chambre44", map: chambre, spot: chambre.bebeSpot, joueur: { dx: 0, dy: 2 * T },
    teintes: ["ffb36e", "3fb3c4", "c47a78", "d66c2c"], oeil: "4a2a14", texte: "Grande sœur", capture: "pnj_bebe_poulpette" }
];

// --- 1. Planches livrées ------------------------------------------------------------------
const declares = JSON.parse(readFileSync(join(racine, "public/assets/assets.json"), "utf8")).assets;
for (const n of PNJ) {
  const def = M.SPRITES[`npc_${n.id}`];
  const { width, height, pixels } = decodePng(readFileSync(join(racine, "public/assets", n.png)));
  const d = declares[n.png];
  verifie(`${n.png} : déclaré Aseprite dans assets.json, comme Sprites.ts`, d && /Aseprite/.test(d.outil) && d.frames === def.frames && d.frameWidth === def.frameWidth && d.frameHeight === def.frameHeight);
  verifie(`${n.png} : ${width}×${height} = ${def.frames} × ${def.frameWidth} × ${def.frameHeight}, natif x3 de ${def.drawWidth}×${def.drawHeight}`,
    width === def.frames * def.frameWidth && height === def.frameHeight && def.frameWidth === 3 * def.drawWidth && def.frameHeight === 3 * def.drawHeight);
  let partiel = 0, bord = 0, base = 0, bas = 0;
  const cible = parseInt(n.base, 16);
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const q = (y * width + x) * 4, a = pixels[q + 3];
      if (a !== 0 && a !== 255) partiel++;
      if (a === 255) {
        const fx = x % def.frameWidth;
        if (fx === 0 || fx === def.frameWidth - 1 || y === 0 || y === height - 1) bord++;
        if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) base++;
        bas = Math.max(bas, y);
      }
    }
  }
  const ligne = (def.drawHeight / 2 + 12) * 3; // pieds : centre + rayon du Npc, en pixels natifs
  verifie(`${n.png} : aucune transparence partielle`, partiel === 0, `${partiel} px`);
  verifie(`${n.png} : rien ne touche le bord d'une frame`, bord === 0, `${bord} px`);
  verifie(`${n.png} : teinte de base du placeholder #${n.base} présente`, base > 300, `${base} px`);
  verifie(`${n.png} : bas du dessin sur la ligne ${ligne} (centre + rayon 12, x3) à 3 px près`, Math.abs(bas + 1 - ligne) <= 3, `bas ${bas + 1}`);
}

// --- navigateur -------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
  "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:audun", "audun_arrivee", "map:soller", "soller_arrivee",
  "map:hallImmeuble", "map:dernierAppartement", "map:carrefour", "map:hotelSoller", "map:chambre44", "map:restaurantPaella"];
function sauvegarde(carte, pos) {
  const audun = carte === "dernierAppartement";
  return {
    version: M.SAVE_VERSION,
    currentMap: carte,
    player: { x: pos.x, y: pos.y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, paella_poulet: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: audun ? { stage: "active", step: 1 } : { stage: "done", step: 4 },
      capMajorque: audun ? { stage: "none", step: 0 } : { stage: "active", step: 3 }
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

/** Caméra du jeu (Game.updateCamera) : centrée sur une carte plus petite que l'écran, sinon sur Poulpette, bornée. */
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
  let n = 0, h = 0;
  const x0 = c ? Math.max(0, Math.round((c.x - r) * DPR)) : 0, x1 = c ? Math.min(width, Math.round((c.x + r) * DPR)) : width;
  const y0 = c ? Math.max(0, Math.round((c.y - r) * DPR)) : 0, y1 = c ? Math.min(height, Math.round((c.y + r) * DPR)) : height;
  for (let y = y0; y < y1; y++) {
    for (let x = x0; x < x1; x++) {
      const q = (y * width + x) * 4;
      if (cibles.has((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2])) { n++; h = (h * 31 + x * 7 + y) >>> 0; }
    }
  }
  return { n, h };
}

// --- 2. Chaque PNJ dans son intérieur -----------------------------------------------------
for (const n of PNJ) {
  const pos = { x: n.spot.x + n.joueur.dx, y: n.spot.y + n.joueur.dy };
  verifie(`${n.id} : position de Poulpette libre, à moins de 2,5 tuiles`, !n.map.collides(pos.x, pos.y, 12) && Math.hypot(pos.x - n.spot.x, pos.y - n.spot.y) < 2.5 * T);
  await ouvre(sauvegarde(n.carte, pos), { god: true, freezeMonsters: true });
  verifie(`${n.id} : planche ${n.png} chargée`, (await charges()).includes(n.png));
  const cam = camera(n.map, pos);
  const sc = ecran(cam, n.spot);
  const R = 34 * SC;
  const vues = [];
  for (let k = 0; k < 8; k++) {
    const buf = await p.screenshot();
    if (k === 0) writeFileSync(join(OUT, `${n.capture}.png`), buf);
    vues.push({ ...compte(buf, n.teintes, sc, R), base: compte(buf, [n.base], sc, R).n, oeil: compte(buf, [n.oeil]).n });
    await pause(150);
  }
  verifie(`${n.id} : sprite dessiné à sa place`, vues.every((v) => v.n > 200), vues.map((v) => v.n).join("/"));
  verifie(`${n.id} : teinte de base #${n.base} à l'écran`, vues.every((v) => v.base > 150), vues.map((v) => v.base).join("/"));
  verifie(`${n.id} : plus de placeholder (yeux #${n.oeil})`, vues.every((v) => v.oeil === 0), vues.map((v) => v.oeil).join("/"));
  verifie(`${n.id} : animé (attente)`, new Set(vues.map((v) => v.h)).size >= 3, `${new Set(vues.map((v) => v.h)).size} empreintes`);
  await p.mouse.click(sc.x, sc.y);
  await pause(500);
  await p.screenshot({ path: join(OUT, `${n.capture}_dialogue.png`) });
  verifie(`${n.id} : un tap ouvre son dialogue (« ${n.texte} »)`, await texteVu(n.texte));
  await ctx.close();
}

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
