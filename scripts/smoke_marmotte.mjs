// Test de fumée : Grosse Marmotte (île des Guilis). Vérifie que
// npc_marmotte.png (240x240 natif) se charge sans erreur, aucune requête en
// échec, et capture un plan rapproché du PNJ à la taille réelle du jeu.
import { chromium } from "playwright-core";

const erreurs = [];
const b = await chromium.launch();
const p = await b.newPage();
await p.setViewportSize({ width: 800, height: 400 });
p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });

// Sauvegarde : Poulpette juste à côté de la Marmotte (maison, île des Guilis).
// Position approximative de la Marmotte : voir GuilisIsland.ts (spawn NPC).
const save = {
  version: 6, currentMap: "guilis",
  player: { x: 704, y: 340, hp: 5, level: 1, xp: 0 },
  inventory: {}, house: { level: 1 },
  quests: { welcome: {}, voyage: {} },
  nodesTaken: {}, spawnsKilled: {},
  flags: { talkedTo: [], seenSkillToast: true, boatUnlocked: false, seen: [] },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
};

await p.goto("http://localhost:4173/", { waitUntil: "domcontentloaded" });
await p.evaluate((s) => { localStorage.clear(); localStorage.setItem("poulpette_save", JSON.stringify(s)); }, save);
await p.reload({ waitUntil: "networkidle" });
await p.waitForTimeout(1500);
for (let i = 0; i < 3; i++) { await p.mouse.click(400, 120); await p.waitForTimeout(300); }
await p.waitForTimeout(500);

const charges = await p.evaluate(() =>
  performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));

await p.screenshot({ path: "/out/marmotte-scene.png" });

console.log("PNG charges:", JSON.stringify(charges));
console.log("npc_marmotte.png charge:", charges.includes("npc_marmotte.png"));
if (erreurs.length > 0) {
  console.log("ERREURS:");
  for (const e of erreurs) console.log(" - " + e);
  process.exitCode = 1;
} else {
  console.log("OK : aucune erreur console/réseau");
}
await b.close();
