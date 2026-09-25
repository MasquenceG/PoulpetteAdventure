// Test de fumée d'une carte peinte : captures, assets chargés, erreurs, et
// collision contre un obstacle (CARTE=guilis|dodo|maison). Depuis la racine :
//   docker run --rm -e CARTE=guilis -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte.mjs"
import { chromium } from "playwright-core";

const erreurs = [];
const b = await chromium.launch();
const p = await b.newPage();
await p.setViewportSize({ width: 800, height: 400 });
p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });

async function ouvre(save) {
  await p.goto("http://localhost:4173/", { waitUntil: "domcontentloaded" });
  await p.evaluate((s) => {
    localStorage.clear();
    if (s) localStorage.setItem("poulpette_save", JSON.stringify(s));
  }, save);
  await p.reload({ waitUntil: "networkidle" });
  await p.waitForTimeout(1200);
  for (let i = 0; i < 3; i++) { await p.mouse.click(400, 120); await p.waitForTimeout(350); }
}

async function joystick(dx, dy, ms) {
  await p.mouse.move(140, 300);
  await p.mouse.down();
  await p.mouse.move(140 + dx, 300 + dy, { steps: 8 });
  await p.waitForTimeout(ms);
  await p.mouse.up();
}

// 1. Nouvelle partie : apparition au centre de l'île
await ouvre(null);
const charges = await p.evaluate(() =>
  performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));
await p.screenshot({ path: "/out/c1-depart.png" });

// 2. Vers la maison (nord)
await joystick(0, -80, 1700);
await p.waitForTimeout(300);
await p.screenshot({ path: "/out/c2-maison.png" });

// 3. Vers le ponton (sud)
await joystick(0, 80, 3600);
await p.waitForTimeout(300);
await p.screenshot({ path: "/out/c3-ponton.png" });

// 4. Collision : Poulpette poussée vers le haut contre un obstacle. CARTE=dodo
// teste l'arbre (7, 9) de l'île du Dodo, CARTE=maison le mur du fond de la
// pièce, sinon l'arbre (24, 5) des Guilis.
// Arrêt attendu : bas de l'obstacle + rayon de Poulpette (~14).
const CARTE = process.env.CARTE || "guilis";
const TEST = {
  dodo: { x: 240, y: 360, attendu: 9 * 32 + 32 + 14 },
  maison: { x: 144, y: 120, attendu: 32 + 14 },
  guilis: { x: 784, y: 232, attendu: 5 * 32 + 32 + 14 }
}[CARTE];
const save = {
  version: 6, currentMap: CARTE,
  player: { x: TEST.x, y: TEST.y, hp: 5, level: 1, xp: 0 },
  inventory: {}, house: { level: 1 },
  quests: { welcome: {}, voyage: {} },
  nodesTaken: {}, spawnsKilled: {},
  flags: { talkedTo: ["marmotte"], seenSkillToast: true, boatUnlocked: CARTE === "dodo", seen: [] },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
};
// Contexte neuf : un rechargement ferait sauvegarder la partie en cours par-
// dessus la sauvegarde injectée. Le script d'init la pose avant le jeu.
const ctx2 = await b.newContext({ viewport: { width: 800, height: 400 } });
await ctx2.addInitScript((s) => {
  if (!sessionStorage.getItem("injecte")) {
    localStorage.setItem("poulpette_save", JSON.stringify(s));
    sessionStorage.setItem("injecte", "1");
  }
}, save);
const p2 = await ctx2.newPage();
p2.on("pageerror", (e) => erreurs.push(`pageerror2: ${e.message}`));
await p2.goto("http://localhost:4173/", { waitUntil: "networkidle" });
await p2.waitForTimeout(1200);
for (let i = 0; i < 3; i++) { await p2.mouse.click(400, 120); await p2.waitForTimeout(350); }
await p2.screenshot({ path: "/out/c4-avant.png" });
await p2.mouse.move(140, 300);
await p2.mouse.down();
await p2.mouse.move(140, 220, { steps: 8 });
await p2.waitForTimeout(1500);
await p2.mouse.up();
await p2.screenshot({ path: "/out/c4-arbre.png" });
await p2.waitForTimeout(6500); // sauvegarde auto toutes les 5 s
const pos = await p2.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}").player);
// Balade vers l'est pour une dernière capture de la carte testée
await p2.mouse.move(140, 300);
await p2.mouse.down();
await p2.mouse.move(220, 300, { steps: 8 });
await p2.waitForTimeout(2500);
await p2.mouse.up();
await p2.screenshot({ path: "/out/c5-balade.png" });

console.log("ASSETS CHARGES :", charges.join(", ") || "AUCUN");
console.log(`CARTE ${CARTE}, POSITION APRES POUSSEE CONTRE L'OBSTACLE :`, JSON.stringify(pos),
  Math.abs(pos.y - TEST.attendu) < 4 ? "OK" : `ECHEC (attendu y ≈ ${TEST.attendu})`);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
await b.close();
