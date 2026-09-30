// Test de fumée de la carte peinte de DLR (map_dlr) et de la clé posée sur la
// table de pique-nique (prop_pique_nique_cle) : la carte se charge à la bonne
// taille et remplace le rendu par tuiles, aucune erreur console ; collisions
// contre le mur du labo, un bâtiment décoratif, la table, le pourtour (nord et
// ouest, après avoir traversé la route, praticable) et la porte fermée de
// l'AirBnb humide ; la porte peinte du labo mène à l'intérieur ; la clé est
// dessinée sur la table avant le tap et disparaît après ; l'arrêt de bus est
// posé sur le quai ; captures en émulation téléphone (915×412, densité 2,625).
// Depuis la racine (même conteneur pour le build, le serveur et le test) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte_dlr.mjs"
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
const W = 915, H = 412, DPR = 2.625;
const erreurs = [];
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

// Toujours la SAVE_VERSION courante (SaveManager.ts : 10).
function sauvegarde(x, y, inventaire = {}) {
  return {
    version: 10, currentMap: "dlr",
    player: { x, y, hp: 20, level: 6, xp: 0 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, ...inventaire }, house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "active", step: 1, kehrbots: 0, chariots: 0 }
    },
    nodesTaken: {}, spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"], seenSkillToast: true, boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "map:laboMecatronique", "dlr:arrival"]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

async function ouvre(sv) {
  const ctx = await b.newContext({ viewport: { width: W, height: H }, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([s, d]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify(d));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sv, { god: true, freezeMonsters: true }]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  p.on("response", (r) => {
    if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`);
    if (/\.m?js(\?|$)/.test(r.url()) && (r.headers()["content-type"] || "").includes("text/html")) erreurs.push(`script servi en HTML : ${r.url()}`);
  });
  await p.goto(process.env.GAME_URL || "http://127.0.0.1:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1200);
  return { ctx, p };
}

const lireSave = (p) => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));

async function pousse(p, dx, dy, ms) {
  await p.mouse.move(140, 300);
  await p.mouse.down();
  await p.mouse.move(140 + dx, 300 + dy, { steps: 8 });
  await p.waitForTimeout(ms);
  await p.mouse.up();
}

function compte(buf, teintes) {
  const { pixels } = decodePng(buf);
  const cibles = new Set(teintes.map((h) => parseInt(h, 16)));
  let n = 0;
  for (let q = 0; q < pixels.length; q += 4) {
    if (cibles.has((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2])) n++;
  }
  return n;
}
function centreCouleur(buf, hex) {
  const { width, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let sx = 0, sy = 0, n = 0;
  for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
    if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) { sx += i % width; sy += Math.floor(i / width); n++; }
  }
  return n > 20 ? { x: sx / n / DPR, y: sy / n / DPR } : null;
}

const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " : " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// 1. La carte est chargée et remplace le rendu par tuiles (taille exacte)
{
  const { ctx, p } = await ouvre(sauvegarde(40 * T, 13 * T));
  const infos = await p.evaluate(async () => {
    const noms = performance.getEntriesByType("resource").map((r) => r.name)
      .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop());
    const img = new Image();
    img.src = "assets/map_dlr.png";
    await img.decode();
    return { noms, w: img.width, h: img.height };
  });
  verifie("map_dlr.png chargee", infos.noms.includes("map_dlr.png"));
  verifie("map_dlr.png aux dimensions declarees (1920x1408)", infos.w === 1920 && infos.h === 1408, `${infos.w}x${infos.h}`);
  verifie("prop_pique_nique_cle.png charge", infos.noms.includes("prop_pique_nique_cle.png"));
  // Aucune couleur placeholder de Tile.Concrete (#b9b7ae) ni Tile.ConcreteWall (#8c8e8f) à l'écran
  const buf = await p.screenshot({ path: "/out/dlr-carte-centre.png" });
  const n = compte(buf, ["b9b7ae", "8c8e8f"]);
  verifie("rendu peint (pas de tuile placeholder Concrete/ConcreteWall)", n < 50, `${n} px placeholder`);
  await ctx.close();
}

// 2. Collisions : départ, poussée, coordonnée attendue à l'arrêt (bord de la case ± rayon)
const TESTS = [
  { nom: "mur sud du labo (case 26,12)", x: 26 * T + 16, y: 15 * T, dx: 0, dy: -80, axe: "y", attendu: 13 * T + R },
  { nom: "batiment decoratif (case 12,19)", x: 12 * T + 16, y: 21 * T + 8, dx: 0, dy: -80, axe: "y", attendu: 20 * T + R },
  { nom: "table de pique-nique (case 33,14)", x: 33 * T + 16, y: 16 * T + 16, dx: 0, dy: -80, axe: "y", attendu: 15 * T + R },
  { nom: "pourtour nord (rangee 0)", x: 30 * T, y: 3 * T, dx: 0, dy: -80, axe: "y", attendu: T + R },
  { nom: "route traversee puis pourtour ouest (colonne 0)", x: 6 * T + 16, y: 20 * T + 16, dx: -80, dy: 0, axe: "x", attendu: T + R, ms: 4000 },
  { nom: "AirBnb humide ferme (porte 49,10)", x: 49 * T + 16, y: 13 * T, dx: 0, dy: -80, axe: "y", attendu: 11 * T + R, dialogue: true }
];
for (const t of TESTS) {
  const { ctx, p } = await ouvre(sauvegarde(t.x, t.y));
  await pousse(p, t.dx, t.dy, t.dialogue ? 1500 : (t.ms || 2500));
  if (t.dialogue) {
    for (let i = 0; i < 4; i++) {
      await p.mouse.click(600, 90);
      await p.waitForTimeout(400);
    }
    await pousse(p, t.dx, t.dy, 2500);
  }
  await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
  const sv = await lireSave(p);
  const pos = sv.player;
  const ok = sv.currentMap === "dlr" && pos && Math.abs(pos[t.axe] - t.attendu) < 3;
  verifie(`collision ${t.nom}`, ok, `${sv.currentMap} ${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu})`);
  await ctx.close();
}

// 3. La porte peinte du labo (case 29,12) est un vrai portail
{
  const { ctx, p } = await ouvre(sauvegarde(29 * T + 16, 15 * T));
  await p.screenshot({ path: "/out/dlr-1-labo.png" });
  await pousse(p, 0, -80, 2500);
  await p.waitForTimeout(6000);
  const sv = await lireSave(p);
  verifie("la porte du labo mene a l'interieur", sv.currentMap === "laboMecatronique", `currentMap=${sv.currentMap}`);
  await ctx.close();
}

// 4. La clé sur la table : dessinée avant le tap, disparue après (teintes propres au sprite)
const TEINTES_CLE = ["5f9a92", "e4c565", "8cc4b8"];
{
  const { ctx, p } = await ouvre(sauvegarde(33 * T + 16, 16 * T));
  await p.waitForTimeout(300);
  const avant = await p.screenshot({ path: "/out/dlr-2-table-avant.png" });
  const nAvant = compte(avant, TEINTES_CLE);
  verifie("cle dessinee sur la table avant le tap", nAvant > 80, `${nAvant} px`);
  const c = centreCouleur(avant, "a8763e");
  verifie("table de pique-nique reperee a l'ecran (#a8763e)", !!c);
  if (c) {
    await p.mouse.click(c.x, c.y);
    await p.waitForTimeout(500);
    for (let i = 0; i < 4; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(400); }
  }
  await p.waitForTimeout(1500);
  const apres = await p.screenshot({ path: "/out/dlr-3-table-apres.png" });
  const nApres = compte(apres, TEINTES_CLE);
  const sv = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
  await p.waitForTimeout(5200);
  const sv2 = await lireSave(p);
  verifie("le tap sur la table donne la cle", (sv2.inventory?.cle_airbnb ?? sv.inventory?.cle_airbnb) === 1, JSON.stringify(sv2.inventory));
  verifie("la cle a disparu de la table apres le tap", nApres < 10, `${nApres} px`);
  await ctx.close();
}
{
  // Clé déjà en poche au chargement : table vide, porte de l'AirBnb ouverte
  const { ctx, p } = await ouvre(sauvegarde(33 * T + 16, 16 * T, { cle_airbnb: 1 }));
  await p.waitForTimeout(300);
  const n = compte(await p.screenshot(), TEINTES_CLE);
  verifie("cle absente de la table quand elle est dans le Sac", n < 10, `${n} px`);
  await ctx.close();
}

// 5. L'arrêt de bus est posé sur le quai (case 54,38)
{
  const { ctx, p } = await ouvre(sauvegarde(51 * T + 16, 37 * T + 16));
  await p.waitForTimeout(300);
  const buf = await p.screenshot({ path: "/out/dlr-4-bus.png" });
  const n = compte(buf, ["8e9cb8", "b8bcc4"]);
  verifie("arret de bus dessine sur le quai (54,38)", n > 300, `${n} px`);
  await ctx.close();
}

// 6. Captures téléphone
const VUES = [
  ["dlr-5-airbnb", 49 * T + 16, 13 * T],
  ["dlr-6-route", 3 * T, 13 * T + 16],
  ["dlr-7-parvis", 29 * T + 16, 18 * T],
  ["dlr-8-parking", 40 * T, 40 * T]
];
for (const [nom, x, y] of VUES) {
  const { ctx, p } = await ouvre(sauvegarde(x, y));
  await p.waitForTimeout(500);
  await p.screenshot({ path: `/out/${nom}.png` });
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
