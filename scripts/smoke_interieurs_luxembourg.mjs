// Test de fumée des trois intérieurs peints de Luxembourg-Ville (Clausen,
// Appartement miteux entrée/cuisine et chambre) : chaque carte peinte se
// charge, aucune erreur, collisions contre les murs et les meubles (comptoir,
// tabouret, alambic, table du fond, cuisine, lit, bureau), portes (sorties,
// porte de la chambre), taps sur la table, la cuisine et le bureau repérés
// par une couleur de la carte peinte, et captures en émulation téléphone
// (915×412, densité 2,625).
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_interieurs_luxembourg.mjs"
import { readFileSync } from "node:fs";
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 14; // rayon de collision de Poulpette
const DPR = 2.625;
const erreurs = [];
const b = await chromium.launch();

function sauvegarde(map, x, y, extra = {}) {
  return {
    version: 9, currentMap: map,
    player: { x, y, hp: 20, level: 6, xp: 0 },
    inventory: { dst_math: 1, terrine: 1, ...(extra.inventory || {}) }, house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: extra.step ?? 2 }
    },
    nodesTaken: {}, spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"], seenSkillToast: true, boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

async function ouvre(save, telephone) {
  const ctx = await b.newContext(telephone
    ? { viewport: { width: 915, height: 412 }, deviceScaleFactor: DPR }
    : { viewport: { width: 800, height: 400 } });
  await ctx.addInitScript(([s, d]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify(d));
      sessionStorage.setItem("injecte", "1");
    }
  }, [save, { god: true, freezeMonsters: true }]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1200);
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

/** Boîte englobante (unités monde) d'une couleur exacte dans une carte livrée. */
function boiteCarte(fichier, hex) {
  const { width, pixels } = decodePng(readFileSync(`public/assets/${fichier}`));
  const cible = parseInt(hex, 16);
  let x0 = Infinity, y0 = Infinity, x1 = -1, y1 = -1;
  for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
    if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) {
      const x = i % width, y = Math.floor(i / width);
      x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y);
    }
  }
  return { x0, y0, x1, y1 };
}

/** Centre (pixels CSS) des pixels d'une couleur exacte dans une capture. */
function centreEcran(buf, hex, dpr) {
  const { width, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let sx = 0, sy = 0, n = 0;
  for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
    if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) { sx += i % width; sy += Math.floor(i / width); n++; }
  }
  return n > 20 ? { x: sx / n / dpr, y: sy / n / dpr } : null;
}

/** Nombre de pixels d'une couleur exacte dans une capture. */
function compte(buf, hex) {
  const { pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let n = 0;
  for (let q = 0; q < pixels.length; q += 4) if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) n++;
  return n;
}

const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// 0. Les couleurs repères des taps n'existent que sur leur meuble.
const REPERES = [
  ["map_clausen_bar.png", "dcd8d0", "marbre de la table du fond", { x0: 94, y0: 280, x1: 129, y1: 317 }],
  ["map_appartement_miteux.png", "c1a97b", "porte de placard de la cuisine", { x0: 60, y0: 50, x1: 131, y1: 97 }],
  ["map_appartement_miteux_chambre.png", "b39868", "plateau du bureau", { x0: 220, y0: 50, x1: 259, y1: 97 }]
];
for (const [f, hex, nom, z] of REPERES) {
  const bx = boiteCarte(f, hex);
  verifie(`${f} : ${nom} (#${hex}) seulement sur son meuble`, bx.x0 >= z.x0 && bx.y0 >= z.y0 && bx.x1 <= z.x1 && bx.y1 <= z.y1, JSON.stringify(bx));
}

// 1. Collisions : carte, départ, poussée, coordonnée attendue à l'arrêt.
const TESTS = [
  { map: "clausenBar", nom: "comptoir (rangée 5)", x: 4 * T + 16, y: 7 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 6 * T + R },
  { map: "clausenBar", nom: "tabouret (6,6)", x: 6 * T + 16, y: 8 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 7 * T + R },
  { map: "clausenBar", nom: "alambic (8,8)", x: 8 * T + 16, y: 9 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 9 * T + R },
  { map: "clausenBar", nom: "table du fond (3,9)", x: 5 * T + 16, y: 9 * T + 16, dx: -80, dy: 0, axe: "x", attendu: 4 * T + R },
  { map: "clausenBar", nom: "mur droit", x: 12 * T + 16, y: 8 * T + 16, dx: 80, dy: 0, axe: "x", attendu: 15 * T - R },
  { map: "appartementMiteux", nom: "cuisine (2,2)-(3,2)", x: 3 * T, y: 4 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 3 * T + R },
  { map: "appartementMiteux", nom: "mur gauche", x: 3 * T + 16, y: 6 * T + 16, dx: -80, dy: 0, axe: "x", attendu: T + R },
  { map: "appartementMiteuxChambre", nom: "lit (1,2)-(2,2)", x: 2 * T, y: 4 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 3 * T + R },
  { map: "appartementMiteuxChambre", nom: "bureau (7,2)", x: 7 * T + 16, y: 4 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 3 * T + R },
  { map: "appartementMiteuxChambre", nom: "mur droit", x: 7 * T + 16, y: 4 * T + 16, dx: 80, dy: 0, axe: "x", attendu: 9 * T - R }
];
// 2. Portes : on marche dessus, la carte courante change.
const PORTES = [
  { map: "clausenBar", nom: "sortie vers Luxembourg-Ville", x: 8 * T + 16, y: 9 * T + 16, dx: 0, dy: 80, carte: "luxembourg" },
  { map: "appartementMiteux", nom: "porte de la chambre", x: 7 * T + 16, y: 2 * T + 16, dx: 0, dy: -80, carte: "appartementMiteuxChambre" },
  { map: "appartementMiteux", nom: "sortie vers Luxembourg-Ville", x: 7 * T + 16, y: 7 * T + 16, dx: 0, dy: 80, carte: "luxembourg" },
  { map: "appartementMiteuxChambre", nom: "sortie vers l'entrée", x: 5 * T + 16, y: 5 * T + 16, dx: 0, dy: 80, carte: "appartementMiteux" }
];

const chargees = new Set();
for (const t of TESTS) {
  const { ctx, p } = await ouvre(sauvegarde(t.map, t.x, t.y, { inventory: { cle_appartement: 1 } }), false);
  (await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop())))
    .forEach((n) => chargees.add(n));
  await pousse(p, t.dx, t.dy, 2500);
  await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
  const s = await etat(p);
  const pos = s.player;
  const ok = s.currentMap === t.map && pos && Math.abs(pos[t.axe] - t.attendu) < 4;
  verifie(`${t.map} / ${t.nom} : ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu})`, ok, ok ? "" : `arret en ${pos && Math.round(pos.x)},${pos && Math.round(pos.y)} sur ${s.currentMap}`);
  await ctx.close();
}
for (const t of PORTES) {
  const { ctx, p } = await ouvre(sauvegarde(t.map, t.x, t.y, { inventory: { cle_appartement: 1 } }), false);
  await pousse(p, t.dx, t.dy, 1500);
  await p.waitForTimeout(6500);
  const s = await etat(p);
  verifie(`${t.map} / ${t.nom} : carte=${s.currentMap} (attendu ${t.carte})`, s.currentMap === t.carte);
  await ctx.close();
}

// 3. Taps sur la carte peinte (téléphone) : effet de jeu vérifié.
{
  // table du fond de Clausen -> la clé
  const { ctx, p } = await ouvre(sauvegarde("clausenBar", 5.5 * T, 9.5 * T, { step: 1 }), true);
  const c = centreEcran(await p.screenshot({ path: "/out/l1-clausen-table-avant.png" }), "dcd8d0", DPR);
  if (c) {
    await p.mouse.click(c.x, c.y); await p.waitForTimeout(400);
    for (let i = 0; i < 4; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(300); }
  }
  const s = await etat(p);
  verifie("Clausen : tap sur la table peinte -> clé dans le Sac (étape 2)", !!c && (s.inventory?.cle_appartement ?? 0) === 1 && s.quests?.capLuxembourg?.step === 2, JSON.stringify({ c, cle: s.inventory?.cle_appartement, step: s.quests?.capLuxembourg?.step }));
  await ctx.close();
}
{
  // cuisine -> dialogue « La cuisine » (aucun effet de sauvegarde : on vérifie
  // que le nom jaune du dialogue apparaît, DialogueBox #ffd76a)
  const { ctx, p } = await ouvre(sauvegarde("appartementMiteux", 3 * T, 4 * T, { inventory: { cle_appartement: 1 } }), true);
  const avant = await p.screenshot();
  const c = centreEcran(avant, "c1a97b", DPR);
  if (c) { await p.mouse.click(c.x, c.y); await p.waitForTimeout(500); }
  const apres = await p.screenshot({ path: "/out/l2-cuisine-dialogue.png" });
  const dialogue = !!c && compte(avant, "ffd76a") < 5 && compte(apres, "ffd76a") > 20;
  verifie("Appartement miteux : tap sur la cuisine peinte -> dialogue ouvert", dialogue, JSON.stringify(c));
  await ctx.close();
}
{
  // bureau de la chambre -> la note (étape 3)
  const { ctx, p } = await ouvre(sauvegarde("appartementMiteuxChambre", 7.5 * T, 3.5 * T, { inventory: { cle_appartement: 1 }, step: 2 }), true);
  const c = centreEcran(await p.screenshot(), "b39868", DPR);
  if (c) {
    await p.mouse.click(c.x, c.y); await p.waitForTimeout(400);
    for (let i = 0; i < 5; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(300); }
  }
  const s = await etat(p);
  verifie("Chambre : tap sur le bureau peint -> note lue (étape 3)", !!c && s.quests?.capLuxembourg?.step === 3, JSON.stringify({ c, step: s.quests?.capLuxembourg?.step }));
  await ctx.close();
}

// 4. Captures téléphone
const VUES = [
  ["l3-clausen", "clausenBar", 8 * T + 16, 9 * T + 16],
  ["l4-clausen-comptoir", "clausenBar", 8 * T + 16, 6 * T + 16],
  ["l5-appartement-miteux", "appartementMiteux", 7 * T + 16, 7 * T + 16],
  ["l6-appartement-miteux-cuisine", "appartementMiteux", 3 * T, 4 * T],
  ["l7-chambre", "appartementMiteuxChambre", 5 * T + 16, 5 * T + 16]
];
for (const [nom, map, x, y] of VUES) {
  const { ctx, p } = await ouvre(sauvegarde(map, x, y, { inventory: { cle_appartement: 1 } }), true);
  await p.waitForTimeout(500);
  await p.screenshot({ path: `/out/${nom}.png` });
  await ctx.close();
}

const attendues = ["map_clausen_bar.png", "map_appartement_miteux.png", "map_appartement_miteux_chambre.png"];
for (const f of attendues) verifie(`carte peinte chargée : ${f}`, chargees.has(f));
for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
