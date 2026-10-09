// Test de fumée des PNJ Aseprite de la maison de la Moselle : ChatChoux et
// Choupisson, côte à côte dans le grand salon (salonMoselle), dessinés
// d'après une photo d'été de l'utilisateur et de sa compagne
// (assets-src/personnages/chatchoux/, assets-src/personnages/choupisson/).
//
// Partie 1 (Node) : planches livrées à la taille de Sprites.ts / assets.json,
//   aucune transparence partielle, rien ne touche le bord d'une frame, teinte
//   de base du sprite présente (#c3d1db robe de ChatChoux, #e89a32 t-shirt de
//   Choupisson : smoke_moselle.mjs et smoke_interieurs_moselle.mjs les
//   comptent à l'écran ; les teintes des placeholders, #c77dba et #4a8fb8,
//   ont disparu avec les sprites d'été), bas du dessin sur la ligne du
//   cercle de collision (centre + 12),
//   teintes propres aux sprites (cherchées à l'écran ici) absentes de
//   map_salon_moselle.png, couleurs d'yeux des placeholders absentes des
//   planches.
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625, zoom
//   entier 3), Poulpette deux cases sous le couple, « Cap sur la Moselle » à
//   l'étape 1 (scène pas encore vue) :
//   - les planches sont chargées ;
//   - chacun est DESSINÉ à sa place (teintes propres autour de son point,
//     teinte de base du sprite, plus aucune couleur du placeholder) ;
//   - ils se tiennent la main (peau entre les deux cases) ;
//   - ils sont ANIMÉS (4 images/s) ;
//   - un tap sur l'un ou l'autre ouvre la scène (« Poulpette ?! C'est bien toi ? ») ;
//   - aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : pnj_moselle_couple_v2.png (et _zoom, _dialogue).
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_pnj_moselle.mjs"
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
const tmp = mkdtempSync(join(tmpdir(), "pnj-moselle-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { SalonMoselleInterior } from ${src("world/MoselleInterieurs.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const salon = new M.SalonMoselleInterior();

// teintes propres (cheveux, peau, vêtement) ; base = teinte principale du sprite (comptée aussi par
// smoke_moselle.mjs et smoke_interieurs_moselle.mjs) ; placeholder = corps et yeux du placeholder
// (Game.ts::populateSalonMoselle), absents de la planche et de l'écran une fois le sprite chargé
const PNJ = [
  { id: "chatchoux", png: "npc_chatchoux.png", spot: salon.chatchouxSpot, base: "c3d1db", placeholder: ["c77dba", "2a1a2e"],
    teintes: ["966038", "f3c8aa", "93a6b6", "c3d1db"] },
  { id: "choupisson", png: "npc_choupisson.png", spot: salon.choupissonSpot, base: "e89a32", placeholder: ["4a8fb8", "0f1f2a"],
    teintes: ["59392a", "eebf9e", "f6bd55", "e89a32"] }
];
const PEAU_MAINS = ["da9880", "f3c8aa", "eebf9e", "f9d9bd", "fde0c9"];
const hexOf = (px, q) => (px[q] << 16) | (px[q + 1] << 8) | px[q + 2];

// --- 1. Planches livrées ------------------------------------------------------------------
const declares = JSON.parse(readFileSync(join(racine, "public/assets/assets.json"), "utf8")).assets;
const carte = decodePng(readFileSync(join(racine, "public/assets/map_salon_moselle.png")));
const teintesCarte = new Set();
for (let q = 0; q < carte.pixels.length; q += 4) teintesCarte.add(hexOf(carte.pixels, q));
for (const n of PNJ) {
  const def = M.SPRITES[`npc_${n.id}`];
  const { width, height, pixels } = decodePng(readFileSync(join(racine, "public/assets", n.png)));
  const d = declares[n.png];
  verifie(`${n.png} : déclaré Aseprite dans assets.json, comme Sprites.ts`, d && /Aseprite/.test(d.outil) && d.frames === def.frames && d.frameWidth === def.frameWidth && d.frameHeight === def.frameHeight);
  verifie(`${n.png} : ${width}×${height} = ${def.frames} × ${def.frameWidth} × ${def.frameHeight}, natif x3 de ${def.drawWidth}×${def.drawHeight}`,
    width === def.frames * def.frameWidth && height === def.frameHeight && def.frameWidth === 3 * def.drawWidth && def.frameHeight === 3 * def.drawHeight);
  let partiel = 0, bord = 0, base = 0, bas = 0, oeil = 0;
  const cible = parseInt(n.base, 16), yeux = new Set(n.placeholder.map((h) => parseInt(h, 16)));
  const propres = new Map(n.teintes.map((h) => [parseInt(h, 16), 0]));
  for (let y = 0; y < height; y++) {
    for (let x = 0; x < width; x++) {
      const q = (y * width + x) * 4, a = pixels[q + 3];
      if (a !== 0 && a !== 255) partiel++;
      if (a === 255) {
        const fx = x % def.frameWidth, v = hexOf(pixels, q);
        if (fx === 0 || fx === def.frameWidth - 1 || y === 0 || y === height - 1) bord++;
        if (v === cible) base++;
        if (yeux.has(v)) oeil++;
        if (propres.has(v)) propres.set(v, propres.get(v) + 1);
        bas = Math.max(bas, y);
      }
    }
  }
  const ligne = (def.drawHeight / 2 + 12) * 3;
  verifie(`${n.png} : aucune transparence partielle`, partiel === 0, `${partiel} px`);
  verifie(`${n.png} : rien ne touche le bord d'une frame`, bord === 0, `${bord} px`);
  verifie(`${n.png} : teinte de base du sprite #${n.base} présente`, base > 300, `${base} px`);
  verifie(`${n.png} : couleurs du placeholder (#${n.placeholder.join(", #")}) absentes`, oeil === 0, `${oeil} px`);
  verifie(`${n.png} : bas du dessin sur la ligne ${ligne} (centre + rayon 12, x3) à 3 px près`, Math.abs(bas + 1 - ligne) <= 3, `bas ${bas + 1}`);
  verifie(`${n.png} : teintes propres présentes dans la planche`, [...propres.values()].every((c) => c > 50), [...propres.values()].join("/"));
  const surCarte = [n.base, ...n.placeholder, ...n.teintes].filter((h) => teintesCarte.has(parseInt(h, 16)));
  verifie(`${n.png} : ses teintes cherchées à l'écran sont absentes de map_salon_moselle.png`, surCarte.length === 0, surCarte.join(","));
}
const peauCarte = PEAU_MAINS.filter((h) => teintesCarte.has(parseInt(h, 16)));
verifie("teintes de peau des mains absentes de map_salon_moselle.png", peauCarte.length === 0, peauCarte.join(","));

// --- navigateur -------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
const POS = { x: 7.5 * T + T / 2, y: 13.5 * T }; // Poulpette deux cases sous le couple, entre les deux
function sauvegarde() {
  return {
    version: M.SAVE_VERSION,
    currentMap: "salonMoselle",
    player: { x: POS.x, y: POS.y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, cle_boite_aux_lettres: 1, lettre_hotel_soller: 1, plant_tomate_cerise: 1, paella_poulet: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "done", step: 4 },
      capMajorque: { stage: "done", step: 5 },
      capMoselle: { stage: "active", step: 1 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun", "proprietaire"], seenSkillToast: true, boatUnlocked: true, seen: [] },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}
let p, ctx;
async function ouvre(attente = 1500) {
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
  }, [sauvegarde()]);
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

function camera(pos) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const W = salon.width * T, H = salon.height * T;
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
      if (cibles.has(hexOf(pixels, (y * width + x) * 4))) { n++; h = (h * 31 + x * 7 + y) >>> 0; }
    }
  }
  return { n, h };
}

// --- 2. Le couple dans le salon -----------------------------------------------------------
verifie("position de Poulpette libre, à moins de 2,5 cases de chacun", !salon.collides(POS.x, POS.y, 12) && PNJ.every((n) => Math.hypot(POS.x - n.spot.x, POS.y - n.spot.y) < 2.5 * T));
await ouvre();
const cam = camera(POS);
const ch = await charges();
for (const n of PNJ) verifie(`${n.id} : planche ${n.png} chargée`, ch.includes(n.png));
const R = 34 * SC;
const vues = { chatchoux: [], choupisson: [] };
let mains = [];
// les mains jointes : à mi-chemin des deux cases, 8 unités au-dessus de leurs points (ligne 40 du cadre)
const milieu = ecran(cam, { x: (salon.chatchouxSpot.x + salon.choupissonSpot.x) / 2, y: salon.chatchouxSpot.y - 8 });
for (let k = 0; k < 8; k++) {
  const buf = await p.screenshot();
  if (k === 0) {
    writeFileSync(join(OUT, "pnj_moselle_couple_v2.png"), buf);
    await p.screenshot({ path: join(OUT, "pnj_moselle_couple_v2_zoom.png"), clip: { x: milieu.x - 110, y: milieu.y - 90, width: 220, height: 150 } });
  }
  for (const n of PNJ) {
    const sc = ecran(cam, n.spot);
    vues[n.id].push({ ...compte(buf, n.teintes, sc, R), base: compte(buf, [n.base], sc, R).n, oeil: compte(buf, n.placeholder).n });
  }
  mains.push(compte(buf, PEAU_MAINS, milieu, 4).n);
  // pauses irrégulières : une capture prend près d'une seconde, la boucle d'attente aussi (4 frames à 4 images/s)
  await pause(90 + 70 * k);
}
for (const n of PNJ) {
  const v = vues[n.id];
  verifie(`${n.id} : sprite dessiné à sa place`, v.every((e) => e.n > 200), v.map((e) => e.n).join("/"));
  verifie(`${n.id} : teinte de base #${n.base} à l'écran`, v.every((e) => e.base > 150), v.map((e) => e.base).join("/"));
  verifie(`${n.id} : plus de placeholder (#${n.placeholder.join(", #")})`, v.every((e) => e.oeil === 0), v.map((e) => e.oeil).join("/"));
  verifie(`${n.id} : animé (attente)`, new Set(v.map((e) => e.h)).size >= 3, `${new Set(v.map((e) => e.h)).size} empreintes`);
}
verifie("ils se tiennent la main (peau à mi-chemin des deux cases, sur toutes les frames)", mains.every((m) => m > 20), mains.join("/"));
await ctx.close();

// Un tap sur l'un ou l'autre ouvre la scène finale
for (const n of PNJ) {
  await ouvre();
  const sc = ecran(cam, n.spot);
  await p.mouse.click(sc.x, sc.y - 10 * SC);
  await pause(600);
  if (n.id === "chatchoux") await p.screenshot({ path: join(OUT, "pnj_moselle_couple_v2_dialogue.png") });
  verifie(`${n.id} : un tap ouvre la scène (« Poulpette ?! C'est bien toi ? »)`, await texteVu("Poulpette ?! C'est bien toi ?"));
  await ctx.close();
}

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
