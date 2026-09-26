// Test de fumée des icônes des objets légendaires (DST de math, Terrine de
// Yoann) : sauvegarde avec les deux objets, ouverture du Sac en émulation
// téléphone (915×412, densité 2,625), PNG chargés, icônes réellement
// dessinées (couleurs du sprite lues dans le canvas, pas le placeholder),
// aucune erreur. Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_objets_legendaires.mjs"
import { chromium } from "playwright-core";

const erreurs = [];
const b = await chromium.launch();
const save = {
  version: 6, currentMap: "guilis",
  player: { x: 704, y: 340, hp: 5, level: 1, xp: 0 },
  inventory: { coquillage: 3, dst_math: 1, terrine: 1 }, house: { level: 1 },
  quests: { welcome: { stage: "done", kills: 3, shells: 3 }, voyage: {} },
  nodesTaken: {}, spawnsKilled: {},
  flags: { talkedTo: [], seenSkillToast: true, boatUnlocked: true, seen: [] },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
};
const W = 915, H = 412, DPR = 2.625;
const ctx = await b.newContext({ viewport: { width: W, height: H }, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
await ctx.addInitScript((s) => {
  if (!sessionStorage.getItem("injecte")) {
    localStorage.setItem("poulpette_save", JSON.stringify(s));
    sessionStorage.setItem("injecte", "1");
  }
}, save);
const page = await ctx.newPage();
page.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
page.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
page.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });
await page.goto("http://localhost:4173/", { waitUntil: "domcontentloaded" });
await page.waitForTimeout(1500);
// (aucun tap dans le monde : il ouvrirait le dialogue d'un PNJ)
await page.waitForTimeout(400);

// Ouvre le Sac (bouton en haut à droite, TouchControls.inventoryZone)
await page.mouse.click(W - 46, 46);
await page.waitForTimeout(600);

const charges = await page.evaluate(() =>
  performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));
for (const f of ["item_dst_math.png", "item_terrine.png"]) {
  if (!charges.includes(f)) erreurs.push(`PNG non chargé : ${f}`);
}

// Géométrie d'InventoryPanel : panneau 460×280 centré, lignes à py+52 (34 px
// chacune), puis +8, titre « Objets légendaires », +24 ; icône centrée en
// (px+32, ry+14) sur 26 px CSS.
const pw = Math.min(460, W - 60), ph = Math.min(280, H - 40);
const px0 = (W - pw) / 2, py0 = (H - ph) / 2;
let ry = py0 + 52 + 34 + 8 + 24;
const icones = [
  { nom: "dst_math", ry, couleurs: { papier: [0xf4, 0xea, 0xc6], or: [0xf1, 0xc2, 0x32], encre: [0x2e, 0x3d, 0x8a] } },
  { nom: "terrine", ry: ry + 34, couleurs: { vichy: [0xbd, 0x34, 0x2d], kraft: [0xef, 0xdc, 0xae], gres: [0xa8, 0x5a, 0x3a] } }
];
for (const ic of icones) {
  const cx = px0 + 32, cy = ic.ry + 14;
  const res = await page.evaluate(({ cx, cy, dpr, couleurs }) => {
    const c = document.querySelector("canvas");
    const g = c.getContext("2d");
    const s = Math.round(26 * dpr);
    const x0 = Math.round((cx - 13) * dpr), y0 = Math.round((cy - 13) * dpr);
    const d = g.getImageData(x0, y0, s, s).data;
    const n = {};
    for (const k of Object.keys(couleurs)) n[k] = 0;
    for (let i = 0; i < d.length; i += 4) {
      for (const [k, [r, gg, bb]] of Object.entries(couleurs)) {
        if (Math.abs(d[i] - r) <= 6 && Math.abs(d[i + 1] - gg) <= 6 && Math.abs(d[i + 2] - bb) <= 6) n[k]++;
      }
    }
    return n;
  }, { cx, cy, dpr: DPR, couleurs: ic.couleurs });
  console.log(`${ic.nom} :`, JSON.stringify(res));
  for (const [k, v] of Object.entries(res)) if (v < 20) erreurs.push(`${ic.nom} : couleur « ${k} » quasi absente (${v} px) — icône non dessinée ?`);
  await page.screenshot({ path: `/out/legendaire-${ic.nom}.png`, clip: { x: cx - 20, y: cy - 20, width: 40, height: 40 } });
}
await page.screenshot({ path: "/out/legendaires-sac.png" });

console.log("PNG charges:", JSON.stringify(charges));
if (erreurs.length > 0) {
  console.log("ERREURS:");
  for (const e of erreurs) console.log(" - " + e);
  process.exitCode = 1;
} else {
  console.log("OK : icônes dessinées, aucune erreur console/réseau");
}
await b.close();
