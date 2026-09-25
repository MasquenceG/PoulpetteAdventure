// Test de fumée générique : place Poulpette près d'un PNJ/monstre de la
// troupe sur sa carte, vérifie chargement sans erreur et capture une scène.
// Usage : CARTE=guilis|dodo PLAYER_X=.. PLAYER_Y=.. NOM=.. node scripts/smoke_troupe.mjs
import { chromium } from "playwright-core";

const CARTE = process.env.CARTE || "guilis";
const PLAYER_X = Number(process.env.PLAYER_X || 704);
const PLAYER_Y = Number(process.env.PLAYER_Y || 340);
const NOM = process.env.NOM || "scene";

const erreurs = [];
const b = await chromium.launch();

const save = {
  version: 6, currentMap: CARTE,
  player: { x: PLAYER_X, y: PLAYER_Y, hp: 5, level: 1, xp: 0 },
  inventory: {}, house: { level: 1 },
  quests: { welcome: {}, voyage: {} },
  nodesTaken: {}, spawnsKilled: {},
  flags: { talkedTo: [], seenSkillToast: true, boatUnlocked: true, seen: [] },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
};

// Contexte neuf + addInitScript : un simple reload() laisse une fenêtre où
// le jeu démarre sans sauvegarde et pourrait la réécrire avant l'injection
// (voir CLAUDE.md, recette de test de fumée).
const ctx = await b.newContext({ viewport: { width: 915, height: 412 }, deviceScaleFactor: 2.625, isMobile: true, hasTouch: true });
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
for (let i = 0; i < 3; i++) { await page.mouse.click(457, 120); await page.waitForTimeout(300); }
await page.waitForTimeout(500);

const charges = await page.evaluate(() =>
  performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));

await page.screenshot({ path: `/out/${NOM}-scene.png` });

console.log("PNG charges:", JSON.stringify(charges));
if (erreurs.length > 0) {
  console.log("ERREURS:");
  for (const e of erreurs) console.log(" - " + e);
  process.exitCode = 1;
} else {
  console.log("OK : aucune erreur console/réseau");
}
await b.close();
