// Test de fumée des cinq intérieurs peints de Normandie (appartement, hall et
// salle de DST d'ESIGELEC, Boucherie de Yoann, Rotomagus) : chaque carte peinte
// se charge, aucune erreur, collisions contre un mur et un meuble, portes
// (sortie vers la Normandie, porte du hall vers la salle de DST), et captures
// en émulation téléphone (915×412, densité 2,625).
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_interieurs.mjs"
import { chromium } from "playwright-core";

const T = 32;
const R = 14; // rayon de collision de Poulpette
const erreurs = [];
const b = await chromium.launch();

function sauvegarde(map, x, y) {
  return {
    version: 6, currentMap: map,
    player: { x, y, hp: 5, level: 1, xp: 0 },
    inventory: {}, house: { level: 1 },
    quests: { welcome: {}, voyage: {}, capNormandie: { stage: "active", step: 4 } },
    nodesTaken: {}, spawnsKilled: {},
    flags: { talkedTo: ["marmotte"], seenSkillToast: true, boatUnlocked: true, seen: ["normandie:arrival"] },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

async function ouvre(map, x, y, telephone) {
  const ctx = await b.newContext(telephone
    ? { viewport: { width: 915, height: 412 }, deviceScaleFactor: 2.625 }
    : { viewport: { width: 800, height: 400 } });
  await ctx.addInitScript(([s, d]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify(d));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sauvegarde(map, x, y), { god: true, freezeMonsters: true }]);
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

async function etat(p) {
  return p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
}

// 1. Collisions : carte, départ, poussée, coordonnée attendue à l'arrêt.
const TESTS = [
  { map: "appartement", nom: "mur du fond", x: 5 * T + 16, y: 3 * T + 16, dx: 0, dy: -80, axe: "y", attendu: T + R },
  { map: "appartement", nom: "canapé (2,2)", x: 3 * T, y: 5 * T, dx: 0, dy: -80, axe: "y", attendu: 3 * T + R },
  { map: "appartement", nom: "table (7,4)", x: 7 * T + 16, y: 6 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 5 * T + R },
  { map: "esigelecHall", nom: "mur vitré (rangée 9)", x: 2 * T + 16, y: 7 * T + 16, dx: 0, dy: 80, axe: "y", attendu: 9 * T - R },
  { map: "esigelecHall", nom: "fauteuil (4,6)", x: 4 * T + 16, y: 8 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 7 * T + R },
  { map: "devoirSurveille", nom: "pupitre (3,6)", x: 3 * T + 16, y: 7 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 7 * T + R },
  { map: "devoirSurveille", nom: "mur gauche", x: 2 * T + 16, y: 5 * T + 16, dx: -80, dy: 0, axe: "x", attendu: T + R },
  { map: "boucherie", nom: "étale (rangée 4)", x: 3 * T + 16, y: 7 * T, dx: 0, dy: -80, axe: "y", attendu: 5 * T + R },
  { map: "boucherie", nom: "mur droit", x: 10 * T + 16, y: 6 * T + 16, dx: 80, dy: 0, axe: "x", attendu: 13 * T - R },
  { map: "rotomagus", nom: "frigos (colonne 2)", x: 5 * T + 16, y: 3 * T + 16, dx: -80, dy: 0, axe: "x", attendu: 3 * T + R },
  { map: "rotomagus", nom: "chaise (12,8)", x: 12 * T + 16, y: 10 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 9 * T + R }
];
// 2. Portes : on marche dessus, la carte courante change.
const PORTES = [
  { map: "appartement", nom: "sortie vers la Normandie", x: 7 * T + 16, y: 7 * T + 16, dx: 0, dy: 80, carte: "normandie" },
  { map: "esigelecHall", nom: "porte de la salle de DST", x: 8 * T + 16, y: 2 * T + 16, dx: 0, dy: -80, carte: "devoirSurveille" },
  { map: "devoirSurveille", nom: "sortie vers le hall", x: 6 * T + 16, y: 7 * T + 16, dx: 0, dy: 80, carte: "esigelecHall" },
  { map: "boucherie", nom: "sortie vers la Normandie", x: 7 * T + 16, y: 7 * T + 16, dx: 0, dy: 80, carte: "normandie" },
  { map: "rotomagus", nom: "sortie vers la Normandie", x: 10 * T + 16, y: 11 * T + 16, dx: 0, dy: 80, carte: "normandie" }
];

// SEUL=<carte> : ne rejoue que les tests de cette carte (sans captures)
const SEUL = process.env.SEUL;
const resultats = [];
const chargees = new Set();
for (const t of TESTS.filter((t) => !SEUL || t.map === SEUL)) {
  const { ctx, p } = await ouvre(t.map, t.x, t.y, false);
  (await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop())))
    .forEach((n) => chargees.add(n));
  await pousse(p, t.dx, t.dy, 2500);
  await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
  const s = await etat(p);
  const pos = s.player;
  const ok = s.currentMap === t.map && pos && Math.abs(pos[t.axe] - t.attendu) < 4;
  resultats.push(`${t.map} / ${t.nom} : ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu}) ${ok ? "OK" : `ECHEC (arret en ${pos && Math.round(pos.x)},${pos && Math.round(pos.y)} sur ${s.currentMap})`}`);
  await ctx.close();
}
for (const t of PORTES.filter((t) => !SEUL || t.map === SEUL)) {
  const { ctx, p } = await ouvre(t.map, t.x, t.y, false);
  await pousse(p, t.dx, t.dy, 1500);
  await p.waitForTimeout(6500);
  const s = await etat(p);
  resultats.push(`${t.map} / ${t.nom} : carte=${s.currentMap} (attendu ${t.carte}) ${s.currentMap === t.carte ? "OK" : "ECHEC"}`);
  await ctx.close();
}

// 3. Captures téléphone
const VUES = [
  ["i1-appartement", "appartement", 7 * T + 16, 7 * T + 16],
  ["i2-hall", "esigelecHall", 8 * T + 16, 8 * T + 16],
  ["i3-devoir", "devoirSurveille", 6 * T + 16, 7 * T + 16],
  ["i4-boucherie", "boucherie", 7 * T + 16, 5 * T + 16],
  ["i5-rotomagus", "rotomagus", 10 * T + 16, 11 * T + 16],
  ["i6-rotomagus-frigos", "rotomagus", 4 * T, 4 * T]
];
for (const [nom, map, x, y] of VUES.filter(() => !SEUL)) {
  const { ctx, p } = await ouvre(map, x, y, true);
  await p.waitForTimeout(500);
  await p.screenshot({ path: `/out/${nom}.png` });
  await ctx.close();
}

const attendues = ["map_appartement.png", "map_esigelec_hall.png", "map_devoir_surveille.png", "map_boucherie.png", "map_rotomagus.png"];
for (const f of attendues) console.log("CHARGEE", f, chargees.has(f) ? "OUI" : "NON");
for (const r of resultats) console.log("TEST", r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
await b.close();
