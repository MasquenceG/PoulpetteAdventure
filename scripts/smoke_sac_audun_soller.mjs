// Test de fumée des icônes Aseprite du Sac d'Audun-le-Tiche et de Port de
// Sóller : clé de la boîte aux lettres, lettre de l'hôtel (objets de quête),
// plant de tomate cerise et paëlla de poulet (légendaires).
//
// Partie 1 (Node) : planches 68×68 déclarées comme dans Sprites.ts (affichées
//   26×26 px CSS) et dans assets.json, aucune transparence partielle, contour
//   prune 2 px présent, étincelles dorées sur les deux légendaires et pas sur
//   les deux objets de quête.
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) : Sac ouvert
//   avec ces quatre objets : les quatre planches sont chargées, chaque icône
//   est dessinée (teintes propres au sprite à l'écran), plus aucune pastille
//   placeholder (#b9b2a0 de la clé), étincelles des légendaires ; un tap sur
//   la lettre la fait relire. Aucune erreur console ni réseau.
// Captures dans SHOTS_DIR : sac_audun_soller.png, sac_audun_soller_lettre.png.
//
// Depuis la racine (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_sac_audun_soller.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync, readFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const DPR = 2.625;
const VP = { width: 915, height: 412 };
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
const tmp = mkdtempSync(join(tmpdir(), "sac-audun-soller-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Audun } from ${src("world/Audun.ts")};
export { SPRITES } from ${src("render/Sprites.ts")};
export { ITEMS } from ${src("items.ts")};
export { SAVE_VERSION } from ${src("save/SaveManager.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const audun = new M.Audun();

const ICONES = [
  { id: "cle_boite_aux_lettres", teintes: ["3d78c8", "f7f4ea", "c49a34"] },
  { id: "lettre_hotel_soller", teintes: ["fcf8ec", "c8343a", "d9a521", "ab9b74"] },
  { id: "plant_tomate_cerise", teintes: ["5aa040", "c8703f", "f27d64"] },
  { id: "paella_poulet", teintes: ["46484f", "dc9050", "f8d96a"] }
];

// --- 1. Planches livrées ------------------------------------------------------------------
const declares = JSON.parse(readFileSync(join(racine, "public/assets/assets.json"), "utf8")).assets;
for (const ic of ICONES) {
  const png = `item_${ic.id}.png`;
  const def = M.SPRITES[`item_${ic.id}`];
  const d = declares[png];
  const { width, height, pixels } = decodePng(readFileSync(join(racine, "public/assets", png)));
  verifie(`${png} : 68×68, déclaré Aseprite, affiché 26×26 px CSS`, width === 68 && height === 68 && def.frameWidth === 68 && def.drawWidth === 26 && d && /Aseprite/.test(d.outil) && d.frameWidth === 68);
  let partiel = 0, prune = 0, or = 0;
  for (let q = 0; q < pixels.length; q += 4) {
    const a = pixels[q + 3];
    if (a !== 0 && a !== 255) partiel++;
    if (a === 255) {
      const c = (pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2];
      if (c === 0x2a1c24) prune++;
      if (c === 0xfffbe8) or++;
    }
  }
  verifie(`${png} : aucune transparence partielle`, partiel === 0, `${partiel} px`);
  verifie(`${png} : contour prune commun (#2a1c24)`, prune > 150, `${prune} px`);
  const leg = M.ITEMS[ic.id].legendary === true;
  verifie(`${png} : ${leg ? "légendaire : trois étincelles" : "objet de quête : pas d'étincelle"}`, leg ? or === 3 : or === 0, `${or} cœurs d'étincelle`);
}

// --- 2. Le Sac ------------------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
const erreurs = [];
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
  "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:audun", "audun_arrivee"];
const save = {
  version: M.SAVE_VERSION,
  currentMap: "audun",
  player: { x: audun.spawn.x, y: audun.spawn.y, hp: 20, level: 5, xp: 200 },
  inventory: { cle_boite_aux_lettres: 1, lettre_hotel_soller: 1, plant_tomate_cerise: 1, paella_poulet: 1 },
  house: { level: 1 },
  quests: {
    welcome: { stage: "done", kills: 3, shells: 3 },
    voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
    capNormandie: { stage: "active", step: 4 },
    capLuxembourg: { stage: "active", step: 5 },
    capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
    capAudun: { stage: "active", step: 3 },
    capMajorque: { stage: "none", step: 0 }
  },
  nodesTaken: {},
  spawnsKilled: {},
  flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun", "proprietaire"], seenSkillToast: true, boatUnlocked: true, seen: VUES },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
};
const ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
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
const p = await ctx.newPage();
p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
await p.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
await p.waitForTimeout(1500);
await p.mouse.click(VP.width - 46, 46);
await p.waitForTimeout(700);
const buf = await p.screenshot({ path: join(OUT, "sac_audun_soller.png") });
const charges = await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name.split("/").pop()));
verifie("Sac : les quatre planches chargées", ICONES.every((ic) => charges.includes(`item_${ic.id}.png`)));

function compte(b2, hexes) {
  const { width, pixels } = decodePng(b2);
  const cibles = new Set(hexes.map((h) => parseInt(h, 16)));
  let n = 0, sx = 0, sy = 0;
  for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
    if (cibles.has((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2])) { n++; sx += i % width; sy += Math.floor(i / width); }
  }
  return { n, x: n ? sx / n / DPR : 0, y: n ? sy / n / DPR : 0 };
}
// À densité 2,625, l'icône de 26 px CSS fait 68 pixels réels : 1 pixel natif
// = 1 pixel de l'écran. On compare donc aux pixels des mêmes teintes dans la
// planche elle-même.
for (const ic of ICONES) {
  const ref = compte(readFileSync(join(racine, "public/assets", `item_${ic.id}.png`)), ic.teintes).n;
  const c = compte(buf, ic.teintes);
  verifie(`Sac : icône ${ic.id} dessinée pixel pour pixel (${c.n} px à l'écran, ${ref} dans la planche)`, ref > 100 && c.n >= 0.85 * ref && c.n <= 1.15 * ref);
}
verifie("Sac : plus de pastille placeholder (#b9b2a0 de la clé)", compte(buf, ["b9b2a0"]).n === 0);
verifie("Sac : étincelles dorées des deux légendaires", compte(buf, ["fffbe8"]).n >= 6, `${compte(buf, ["fffbe8"]).n} px`);
// Un tap sur la lettre (cachet de cire) la fait relire
const cachet = compte(buf, ["c8343a"]);
await p.mouse.click(cachet.x, cachet.y);
await p.waitForTimeout(600);
await p.screenshot({ path: join(OUT, "sac_audun_soller_lettre.png") });
verifie("Sac : un tap sur l'icône de la lettre la fait relire", await p.evaluate(() => [...window.__seen].some((t) => t.includes("demande de satisfaction") || t.includes("Port de Sóller (Majorque)"))));

await b.close();
verifie("aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
