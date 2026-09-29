// Test de fumée de la carte peinte de Luxembourg-Ville et de l'arrêt de bus
// (prop_bus) : la carte se charge à la bonne taille, aucune erreur console,
// collisions contre un bâtiment accessible (Clausen), une façade décorative,
// le pourtour et un bloc de béton de Belval ; la porte de Clausen peinte mène
// bien à l'intérieur ; l'arrêt de bus est dessiné à la Gare centrale ET en
// Normandie une fois débloqué (et absent avant) ; captures en émulation
// téléphone (915×412, densité 2,625) devant chaque lieu.
// Depuis la racine (même conteneur pour le build, le serveur et le test) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte_luxembourg.mjs"
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
const W = 915, H = 412, DPR = 2.625;
const erreurs = [];
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

// Toujours la SAVE_VERSION courante (SaveManager.ts).
function sauvegarde(map, x, y, busDebloque = true) {
  const talkedTo = ["marmotte", "chouette", "chouette_intro"];
  if (busDebloque) talkedTo.push("dede:bus_unlocked");
  return {
    version: 9, currentMap: map,
    player: { x, y, hp: 20, level: 6, xp: 0 },
    inventory: { dst_math: 1, terrine: 1 }, house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: busDebloque ? "active" : "none", step: busDebloque ? 1 : 0 }
    },
    nodesTaken: {}, spawnsKilled: {},
    flags: {
      talkedTo, seenSkillToast: true, boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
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
  p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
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
  for (let p = 0; p < pixels.length; p += 4) {
    if (cibles.has((pixels[p] << 16) | (pixels[p + 1] << 8) | pixels[p + 2])) n++;
  }
  return n;
}

const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " : " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// 1. La carte est chargée et remplace le rendu par tuiles (taille exacte)
{
  const { ctx, p } = await ouvre(sauvegarde("luxembourg", 30 * T, 20 * T));
  const infos = await p.evaluate(async () => {
    const noms = performance.getEntriesByType("resource").map((r) => r.name)
      .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop());
    const img = new Image();
    img.src = "assets/map_luxembourg.png";
    await img.decode();
    return { noms, w: img.width, h: img.height };
  });
  verifie("map_luxembourg.png chargee", infos.noms.includes("map_luxembourg.png"));
  verifie("map_luxembourg.png aux dimensions declarees (1920x1408)", infos.w === 1920 && infos.h === 1408, `${infos.w}x${infos.h}`);
  verifie("prop_bus.png charge", infos.noms.includes("prop_bus.png"));
  // Aucune couleur placeholder de Tile.Pavement (#9a9488) à l'écran : c'est la carte peinte qui est dessinée
  const buf = await p.screenshot({ path: "/out/lux-centre.png" });
  verifie("rendu peint (pas de tuile placeholder Pavement)", compte(buf, ["9a9488"]) < 50, `${compte(buf, ["9a9488"])} px placeholder`);
  await ctx.close();
}

// 2. Collisions : départ, poussée, coordonnée attendue à l'arrêt (bord de la case ± rayon)
const TESTS = [
  { nom: "mur sud de Clausen (case 25,9)", x: 25 * T + 16, y: 12 * T, dx: 0, dy: -80, axe: "y", attendu: 10 * T + R },
  { nom: "facade decorative (case 36,18)", x: 36 * T + 16, y: 21 * T, dx: 0, dy: -80, axe: "y", attendu: 19 * T + R },
  { nom: "facade du pourtour ouest (colonne 0)", x: 3 * T, y: 32 * T + 16, dx: -80, dy: 0, axe: "x", attendu: T + R },
  { nom: "bloc de beton de Belval (case 48,35)", x: 48 * T + 16, y: 38 * T, dx: 0, dy: -80, axe: "y", attendu: 36 * T + R },
  { nom: "Appartement miteux ferme (porte 46,26)", x: 46 * T + 16, y: 29 * T, dx: 0, dy: -80, axe: "y", attendu: 27 * T + R, dialogue: true }
];
for (const t of TESTS) {
  const { ctx, p } = await ouvre(sauvegarde("luxembourg", t.x, t.y));
  await pousse(p, t.dx, t.dy, t.dialogue ? 1500 : 2500);
  if (t.dialogue) {
    // Porte verrouillee : le dialogue « Porte fermee » s'ouvre a l'approche et
    // met le jeu en pause ; on le ferme (2 repliques), puis on pousse la porte.
    for (let i = 0; i < 4; i++) {
      await p.mouse.click(457, 206);
      await p.waitForTimeout(400);
    }
    await pousse(p, t.dx, t.dy, 2500);
  }
  await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
  const sv = await lireSave(p);
  const pos = sv.player;
  const ok = sv.currentMap === "luxembourg" && pos && Math.abs(pos[t.axe] - t.attendu) < 3;
  verifie(`collision ${t.nom}`, ok, `${t.axe}=${pos ? Math.round(pos[t.axe]) : "?"} (attendu ${t.attendu})`);
  await ctx.close();
}

// 3. La porte peinte de Clausen (case 26,9) est un vrai portail
{
  const { ctx, p } = await ouvre(sauvegarde("luxembourg", 26 * T + 16, 12 * T));
  await pousse(p, 0, -80, 2500);
  await p.waitForTimeout(1500);
  await p.screenshot({ path: "/out/lux-porte-clausen.png" });
  await p.waitForTimeout(5000);
  const sv = await lireSave(p);
  verifie("la porte de Clausen mene a l'interieur", sv.currentMap === "clausenBar", `currentMap=${sv.currentMap}`);
  await ctx.close();
}

// 4. L'arrêt de bus : teintes propres au sprite (dessus du toit, lumière du poteau)
const TEINTES_BUS = ["8e9cb8", "b8bcc4"];
{
  const { ctx, p } = await ouvre(sauvegarde("luxembourg", 13 * T, 37 * T + 16));
  await p.waitForTimeout(500);
  const buf = await p.screenshot({ path: "/out/lux-gare.png" });
  const n = compte(buf, TEINTES_BUS);
  verifie("arret de bus dessine a la Gare centrale (11,38)", n > 300, `${n} px`);
  await ctx.close();
}
{
  const { ctx, p } = await ouvre(sauvegarde("normandie", 46 * T + 16, 24 * T + 16, true));
  await p.waitForTimeout(500);
  const buf = await p.screenshot({ path: "/out/normandie-arret-bus.png" });
  const n = compte(buf, TEINTES_BUS);
  verifie("arret de bus dessine en Normandie (48,24) une fois debloque", n > 300, `${n} px`);
  await ctx.close();
}
{
  const { ctx, p } = await ouvre(sauvegarde("normandie", 46 * T + 16, 24 * T + 16, false));
  await p.waitForTimeout(500);
  const buf = await p.screenshot({ path: "/out/normandie-sans-bus.png" });
  const n = compte(buf, TEINTES_BUS);
  verifie("pas d'arret de bus en Normandie avant le deblocage", n < 20, `${n} px`);
  await ctx.close();
}

// 5. Captures téléphone devant chaque lieu
const VUES = [
  ["lux-1-clausen", 26 * T + 16, 12 * T],
  ["lux-2-miteux", 46 * T + 16, 29 * T],
  ["lux-3-belval", 51 * T, 37 * T + 20],
  ["lux-4-place-centrale", 29 * T, 34 * T],
  ["lux-5-boulevard-nord", 13 * T, 3 * T],
  ["lux-6-arrivee-gare", 11.5 * T, 37 * T]
];
for (const [nom, x, y] of VUES) {
  const { ctx, p } = await ouvre(sauvegarde("luxembourg", x, y));
  await p.waitForTimeout(500);
  await p.screenshot({ path: `/out/${nom}.png` });
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
