// Test de fumée des deux intérieurs peints de DLR (Laboratoire mécatronique,
// AirBnb humide) et du PC posé sur le bureau (prop_bureau_pc) : chaque carte
// peinte se charge, aucune erreur, collisions contre les murs et les meubles
// (bras robotique, tableau, vitrine, cafetière, lit, bureau), sorties, tap sur
// la vitrine repérée par une couleur de la carte peinte, PC dessiné sur le
// bureau avant le tap et disparu une fois dans le Sac, captures en émulation
// téléphone (915×412, densité 2,625).
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_interieurs_dlr.mjs"
import { readFileSync } from "node:fs";
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
const DPR = 2.625;
const OUT = process.env.SHOTS_DIR || "/out";
const erreurs = [];
const b = await chromium.launch();

const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:laboMecatronique", "map:airbnbHumide"];
function sauvegarde(map, x, y, inventaire = {}) {
  return {
    version: 10, currentMap: map,
    player: { x, y, hp: 20, level: 6, xp: 0 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, ...inventaire }, house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "active", step: 2, kehrbots: 0, chariots: 0 }
    },
    nodesTaken: {}, spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met"], seenSkillToast: true, boatUnlocked: true,
      seen: VUES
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
  await p.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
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
const etat = (p) => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));

function pixels(buf) { return decodePng(buf); }
/** Boîte englobante (unités monde) d'une couleur exacte dans un PNG livré. */
function boiteCarte(fichier, hex) {
  const { width, pixels: px } = pixels(readFileSync(`public/assets/${fichier}`));
  const cible = parseInt(hex, 16);
  let x0 = Infinity, y0 = Infinity, x1 = -1, y1 = -1;
  for (let i = 0, q = 0; q < px.length; i++, q += 4) {
    if (((px[q] << 16) | (px[q + 1] << 8) | px[q + 2]) === cible) {
      const x = i % width, y = Math.floor(i / width);
      x0 = Math.min(x0, x); y0 = Math.min(y0, y); x1 = Math.max(x1, x); y1 = Math.max(y1, y);
    }
  }
  return { x0, y0, x1, y1 };
}
/** Centre (pixels CSS) et nombre des pixels d'une couleur exacte dans une capture. */
function trouve(buf, hex, dpr) {
  const { width, pixels: px } = pixels(buf);
  const cible = parseInt(hex, 16);
  let sx = 0, sy = 0, n = 0;
  for (let i = 0, q = 0; q < px.length; i++, q += 4) {
    if (((px[q] << 16) | (px[q + 1] << 8) | px[q + 2]) === cible) { sx += i % width; sy += Math.floor(i / width); n++; }
  }
  return { n, x: n ? sx / n / dpr : 0, y: n ? sy / n / dpr : 0 };
}

const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// 0. Tailles livrées et couleurs repères
for (const [f, w, h] of [["map_labo_mecatronique.png", 640, 416], ["map_airbnb_humide.png", 448, 288], ["prop_bureau_pc.png", 38, 32]]) {
  const img = pixels(readFileSync(`public/assets/${f}`));
  verifie(`${f} : ${img.width}x${img.height} (attendu ${w}x${h})`, img.width === w && img.height === h);
}
{
  const bx = boiteCarte("map_labo_mecatronique.png", "d5dadd");
  verifie("labo : gris du Kehrbot démonté (#d5dadd) seulement dans la vitrine", bx.x0 >= 416 && bx.x1 <= 479 && bx.y1 <= 63, JSON.stringify(bx));
  const sky = boiteCarte("map_airbnb_humide.png", "7aaaf0");
  verifie("AirBnb : le ciel de l'écran (#7aaaf0) n'est PAS peint dans la carte", sky.x1 < 0, JSON.stringify(sky));
}

// 1. Collisions
const TESTS = [
  { map: "laboMecatronique", nom: "bras robotique (9..10, 5..6), par le sud", x: 9.5 * T, y: 8.5 * T, dx: 0, dy: -80, axe: "y", attendu: 7 * T + R },
  { map: "laboMecatronique", nom: "tableau blanc (3..6, 1)", x: 4.5 * T, y: 3.5 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { map: "laboMecatronique", nom: "vitrine (13..14, 1)", x: 13.5 * T, y: 3.5 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { map: "laboMecatronique", nom: "imprimante 3D (17..18, 1)", x: 17.5 * T, y: 3.5 * T, dx: 0, dy: -80, axe: "y", attendu: 2 * T + R },
  { map: "laboMecatronique", nom: "cafetière (1, 9), par l'est", x: 3.5 * T, y: 9.5 * T, dx: -80, dy: 0, axe: "x", attendu: 2 * T + R },
  { map: "laboMecatronique", nom: "mur droit", x: 17.5 * T, y: 10.5 * T, dx: 80, dy: 0, axe: "x", attendu: 19 * T - R },
  { map: "airbnbHumide", nom: "lit (1..2, 2)", x: 2 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: 3 * T + R },
  { map: "airbnbHumide", nom: "bureau (11, 2)", x: 11.5 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: 3 * T + R },
  { map: "airbnbHumide", nom: "mur gauche", x: 3.5 * T, y: 5.5 * T, dx: -80, dy: 0, axe: "x", attendu: T + R },
  { map: "airbnbHumide", nom: "mur du haut", x: 6.5 * T, y: 4.5 * T, dx: 0, dy: -80, axe: "y", attendu: T + R }
];
const PORTES = [
  { map: "laboMecatronique", nom: "sortie vers DLR", x: 10.5 * T, y: 10.5 * T, dx: 0, dy: 80, carte: "dlr" },
  { map: "airbnbHumide", nom: "sortie vers DLR", x: 7.5 * T, y: 6.5 * T, dx: 0, dy: 80, carte: "dlr" }
];
const chargees = new Set();
const noteChargees = async (p) => (await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name)
  .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()))).forEach((n) => chargees.add(n));
for (const t of TESTS) {
  const { ctx, p } = await ouvre(sauvegarde(t.map, t.x, t.y), false);
  await noteChargees(p);
  await pousse(p, t.dx, t.dy, 2500);
  await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
  const s = await etat(p);
  const pos = s.player;
  const ok = s.currentMap === t.map && pos && Math.abs(pos[t.axe] - t.attendu) < 4;
  verifie(`${t.map} / ${t.nom} : ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu})`, ok, ok ? "" : `arrêt en ${pos && Math.round(pos.x)},${pos && Math.round(pos.y)} sur ${s.currentMap}`);
  await ctx.close();
}
for (const t of PORTES) {
  const { ctx, p } = await ouvre(sauvegarde(t.map, t.x, t.y), false);
  await pousse(p, t.dx, t.dy, 1500);
  await p.waitForTimeout(6500);
  const s = await etat(p);
  verifie(`${t.map} / ${t.nom} : carte=${s.currentMap} (attendu ${t.carte})`, s.currentMap === t.carte);
  await ctx.close();
}

// 2. Labo : tap sur la vitrine peinte -> dialogue (nom jaune de DialogueBox)
{
  const { ctx, p } = await ouvre(sauvegarde("laboMecatronique", 14 * T, 3.5 * T), true);
  const avant = await p.screenshot();
  const c = trouve(avant, "d5dadd", DPR);
  if (c.n > 20) { await p.mouse.click(c.x, c.y); await p.waitForTimeout(500); }
  const apres = await p.screenshot({ path: `${OUT}/dlr-i3-labo-vitrine-dialogue.png` });
  verifie("Labo : tap sur la vitrine peinte -> dialogue ouvert", c.n > 20 && trouve(avant, "ffd76a", DPR).n < 5 && trouve(apres, "ffd76a", DPR).n > 20, JSON.stringify(c));
  await ctx.close();
}

// 3. AirBnb : le PC est dessiné sur le bureau, tap -> dans le Sac, puis il disparaît
{
  const { ctx, p } = await ouvre(sauvegarde("airbnbHumide", 11.5 * T, 4.5 * T), true);
  await noteChargees(p);
  const avant = await p.screenshot({ path: `${OUT}/dlr-i5-pc-avant.png` });
  const c = trouve(avant, "7aaaf0", DPR);
  verifie("AirBnb : le PC (écran Minecraft) est dessiné sur le bureau", c.n > 20, `${c.n} px`);
  if (c.n > 20) {
    await p.mouse.click(c.x, c.y); await p.waitForTimeout(500);
    for (let i = 0; i < 6; i++) {
      const sv = await etat(p);
      if ((sv.inventory?.pc_minecraft ?? 0) > 0 && trouve(await p.screenshot(), "ffd76a", DPR).n < 5) break;
      await p.mouse.click(600, 60); await p.waitForTimeout(400);
    }
  }
  await p.waitForTimeout(6000);
  const s = await etat(p);
  const apres = await p.screenshot({ path: `${OUT}/dlr-i6-pc-apres.png` });
  verifie("AirBnb : tap sur le PC -> pc_minecraft dans le Sac", (s.inventory?.pc_minecraft ?? 0) === 1, JSON.stringify(s.inventory));
  verifie("AirBnb : une fois pris, le PC n'est plus dessiné", trouve(apres, "7aaaf0", DPR).n === 0);
  await ctx.close();
}
{
  // sauvegarde où le PC est déjà dans le Sac : bureau vide dès l'entrée
  const { ctx, p } = await ouvre(sauvegarde("airbnbHumide", 11.5 * T, 4.5 * T, { pc_minecraft: 1 }), true);
  verifie("AirBnb : PC déjà pris -> bureau vide au chargement", trouve(await p.screenshot(), "7aaaf0", DPR).n === 0);
  await ctx.close();
}

// 4. Captures téléphone
for (const [nom, map, x, y] of [
  ["dlr-i1-labo", "laboMecatronique", 10.5 * T, 10.5 * T],
  ["dlr-i2-labo-bras-christof", "laboMecatronique", 11 * T, 7.5 * T],
  ["dlr-i2b-labo-fond", "laboMecatronique", 15 * T, 3 * T],
  ["dlr-i4-airbnb", "airbnbHumide", 7.5 * T, 6.5 * T]
]) {
  const { ctx, p } = await ouvre(sauvegarde(map, x, y), true);
  await p.waitForTimeout(500);
  await p.screenshot({ path: `${OUT}/${nom}.png` });
  await ctx.close();
}

for (const f of ["map_labo_mecatronique.png", "map_airbnb_humide.png", "prop_bureau_pc.png"]) verifie(`image chargée : ${f}`, chargees.has(f));
for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
