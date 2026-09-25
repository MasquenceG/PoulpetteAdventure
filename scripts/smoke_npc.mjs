// Test de fumee : place Poulpette pres d'un PNJ/monstre et capture, en
// emulation telephone (915x412, densite 2.625). NPCX/NPCY = position monde
// visee, NOM = nom de la capture.
import { chromium } from "playwright-core";

const erreurs = [];
const b = await chromium.launch();
const dpr = Number(process.env.DPR || 2.625);
const ctx = await b.newContext({
  viewport: { width: 915, height: 412 },
  deviceScaleFactor: dpr
});
const p = await ctx.newPage();
p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });

const CARTE = process.env.CARTE || "guilis";
const X = Number(process.env.NPCX);
const Y = Number(process.env.NPCY);
const NOM = process.env.NOM || "npc";

const save = {
  version: 6, currentMap: CARTE,
  player: { x: X, y: Y, hp: 5, level: 1, xp: 0 },
  inventory: {}, house: { level: 1 },
  quests: { welcome: {}, voyage: {} },
  nodesTaken: {}, spawnsKilled: {},
  flags: { talkedTo: ["marmotte"], seenSkillToast: true, boatUnlocked: true, seen: [] },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
};

await ctx.addInitScript((s) => {
  localStorage.setItem("poulpette_save", JSON.stringify(s));
}, save);
await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
await p.waitForTimeout(1500);
for (let i = 0; i < 3; i++) { await p.mouse.click(460, 130); await p.waitForTimeout(350); }
await p.waitForTimeout(500);
await p.screenshot({ path: `/out/${NOM}.png` });

await b.close();
if (erreurs.length) {
  console.log("ERREURS:\n" + erreurs.join("\n"));
  process.exit(1);
}
console.log("[ok] " + NOM);
