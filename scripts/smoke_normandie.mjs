// Test de fumée de la carte peinte de Normandie : la carte se charge, aucune
// erreur, collisions contre un bâtiment, une haie et l'eau profonde, et
// captures en émulation téléphone (915×412, densité 2,625) devant chaque lieu.
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_normandie.mjs"
import { chromium } from "playwright-core";

const T = 32;
const erreurs = [];
const b = await chromium.launch();

function sauvegarde(x, y) {
  return {
    version: 6, currentMap: "normandie",
    player: { x, y, hp: 5, level: 1, xp: 0 },
    inventory: {}, house: { level: 1 },
    quests: { welcome: {}, voyage: {}, capNormandie: { stage: "active", step: 4 } },
    nodesTaken: {}, spawnsKilled: {},
    flags: { talkedTo: ["marmotte"], seenSkillToast: true, boatUnlocked: true, seen: ["normandie:arrival"] },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

// Contexte neuf par test : la sauvegarde (et les triches : monstres figés,
// invincible, pour qu'aucun monstre ne pousse Poulpette) posée avant le jeu.
async function ouvre(x, y, telephone) {
  const ctx = await b.newContext(telephone
    ? { viewport: { width: 915, height: 412 }, deviceScaleFactor: 2.625 }
    : { viewport: { width: 800, height: 400 } });
  await ctx.addInitScript(([s, d]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify(d));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sauvegarde(x, y), { god: true, freezeMonsters: true }]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1200);
  for (let i = 0; i < 3; i++) { await p.mouse.click(telephone ? 600 : 400, 90); await p.waitForTimeout(300); }
  return { ctx, p };
}

async function pousse(p, dx, dy, ms) {
  await p.mouse.move(140, 300);
  await p.mouse.down();
  await p.mouse.move(140 + dx, 300 + dy, { steps: 8 });
  await p.waitForTimeout(ms);
  await p.mouse.up();
}

// 1. Collisions : départ, direction de poussée, coordonnée attendue à l'arrêt
// (bord de l'obstacle ± rayon de Poulpette, 14).
const TESTS = [
  { nom: "mur sud de la Boucherie (case 7,36)", x: 7 * T + 16, y: 39 * T, dx: 0, dy: -80, axe: "y", attendu: 37 * T + 14 },
  { nom: "haie du bord ouest (colonne 0)", x: 3 * T, y: 20 * T + 16, dx: -80, dy: 0, axe: "x", attendu: T + 14 },
  { nom: "eau profonde (rangée 5)", x: 40 * T + 16, y: 7 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 6 * T + 14 },
  { nom: "haie du haut de la pâture (case 43,32)", x: 43 * T + 16, y: 30 * T, dx: 0, dy: 80, axe: "y", attendu: 32 * T - 14 }
];
const resultats = [];
let chargees = [];
for (const t of TESTS) {
  const { ctx, p } = await ouvre(t.x, t.y, false);
  if (!chargees.length) {
    chargees = await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name)
      .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));
  }
  await pousse(p, t.dx, t.dy, 2500);
  await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
  const pos = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}").player);
  const ok = pos && pos.x !== undefined && Math.abs(pos[t.axe] - t.attendu) < 4;
  resultats.push(`${t.nom} : ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu}) ${ok ? "OK" : "ECHEC"}`);
  await ctx.close();
}

// 2. Captures téléphone devant chaque lieu
const VUES = [
  ["n1-ponton", 30 * T + 16, 9 * T + 16],
  ["n2-esigelec", 28 * T + 16, 18 * T + 16],
  ["n3-appartement", 29 * T + 16, 28 * T],
  ["n4-rotomagus", 48 * T + 16, 17 * T + 16],
  ["n5-boucherie", 8 * T + 16, 38 * T + 16],
  ["n6-verger", 20 * T, 35 * T],
  ["n7-pature", 47 * T + 16, 30 * T + 16]
];
for (const [nom, x, y] of VUES) {
  const { ctx, p } = await ouvre(x, y, true);
  await p.waitForTimeout(500);
  await p.screenshot({ path: `/out/${nom}.png` });
  await ctx.close();
}

console.log("ASSETS CHARGES :", chargees.join(", ") || "AUCUN");
console.log("MAP_NORMANDIE CHARGEE :", chargees.includes("map_normandie.png") ? "OUI" : "NON");
for (const r of resultats) console.log("COLLISION", r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
await b.close();
