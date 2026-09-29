// Test de fumée des PNJ de la piste du Luxembourg (Dédé au Rotomagus,
// Charel à Clausen, Petit-Choupisson à Belval) et de l'icône de la clé de
// l'appartement miteux : planches chargées sans erreur, PNJ DESSINÉS avec
// leur sprite (pas le placeholder) et ANIMÉS, en émulation téléphone
// (915×412, densité 2,625) ; puis on TAPE sur chacun (à l'endroit où son
// sprite est dessiné) et on vérifie l'effet de son dialogue (Dédé : le bus
// est débloqué ; Charel : la boîte de dialogue s'ouvre ; Petit-Choupisson :
// capLuxembourg.step passe à 4). Enfin l'icône de la clé est lue dans le Sac.
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_pnj_luxembourg.mjs"
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

const T = 32;
const W = 915, H = 412, DPR = 2.625;
const erreurs = [];
const b = await chromium.launch();

// Toujours la SAVE_VERSION courante (SaveManager.ts) : une version plus
// ancienne ferait rejouer une migration qui remet la quête à zéro.
function sauvegarde(map, x, y, luxStep, inventory, talkedTo) {
  return {
    version: 9, currentMap: map,
    player: { x, y, hp: 5, level: 1, xp: 0 },
    inventory, house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 3, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: luxStep > 0 ? "active" : "none", step: luxStep }
    },
    nodesTaken: {}, spawnsKilled: {},
    flags: { talkedTo, seenSkillToast: true, boatUnlocked: true, seen: ["normandie:arrival", "luxembourg:arrival"] },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

// Teintes propres à chaque sprite (palettes locales des .pxs) : le moteur
// dessine au zoom entier sans lissage, elles arrivent exactes à l'écran.
const SUJETS = [
  { nom: "dede", png: "npc_dede.png", map: "rotomagus", x: 10 * T, y: 8.3 * T, luxStep: 0,
    inventory: { dst_math: 1, terrine: 1 }, talkedTo: ["marmotte"],
    teintes: ["43464e", "c3c8cf", "8a2436"], tap: "43464e",
    effet: async (p) => (await lireSave(p)).flags?.talkedTo?.includes("dede:bus_unlocked"), attendu: "bus debloque" },
  { nom: "charel", png: "npc_charel.png", map: "clausenBar", x: 8.5 * T, y: 6.5 * T, luxStep: 1,
    inventory: { dst_math: 1, terrine: 1 }, talkedTo: ["marmotte", "dede:bus_unlocked"],
    teintes: ["74263a", "211e2a", "a8cce6"], tap: "74263a", dialogue: true,
    attendu: "boite de dialogue ouverte" },
  { nom: "petit_choupisson", png: "npc_petit_choupisson.png", map: "luxembourg", x: 51 * T, y: 38 * T, luxStep: 3,
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1 }, talkedTo: ["marmotte", "dede:bus_unlocked"],
    teintes: ["b98451", "f1d9b4", "cc8b78"], tap: "f1d9b4",
    effet: async (p) => (await lireSave(p)).quests?.capLuxembourg?.step === 4, attendu: "capLuxembourg.step = 4" }
];

async function lireSave(p) {
  return p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
}

function empreinte(buf, teintes) {
  const { width, pixels } = decodePng(buf);
  const cibles = new Set(teintes.map((h) => parseInt(h, 16)));
  let n = 0;
  let h = 0;
  for (let i = 0, p = 0; p < pixels.length; i++, p += 4) {
    const c = (pixels[p] << 16) | (pixels[p + 1] << 8) | pixels[p + 2];
    if (cibles.has(c)) { n++; h = (h * 31 + i + (i % width)) >>> 0; }
  }
  return { n, h };
}

/** Centre (pixels CSS) des pixels d'une teinte dans une capture. */
function centre(buf, teinte) {
  const { width, pixels } = decodePng(buf);
  const cible = parseInt(teinte, 16);
  let sx = 0, sy = 0, n = 0;
  for (let i = 0, p = 0; p < pixels.length; i++, p += 4) {
    if (((pixels[p] << 16) | (pixels[p + 1] << 8) | pixels[p + 2]) === cible) { sx += i % width; sy += Math.floor(i / width); n++; }
  }
  return n ? { x: sx / n / DPR, y: sy / n / DPR } : null;
}

async function ouvrir(sv) {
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

const charges = (p) => p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name)
  .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));

const resultats = [];
for (const s of SUJETS) {
  const { ctx, p } = await ouvrir(sauvegarde(s.map, s.x, s.y, s.luxStep, s.inventory, s.talkedTo));
  // Fait défiler un éventuel message d'arrivée
  for (let i = 0; i < 3; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(300); }
  await p.waitForTimeout(800);
  const pngs = await charges(p);
  // Plusieurs captures espacées : le sprite doit être là et changer d'image
  const vues = [];
  let premiere = null;
  for (let k = 0; k < 4; k++) {
    const buf = await p.screenshot({ path: `/out/pnj-lux-${s.nom}-${k + 1}.png` });
    if (!premiere) premiere = buf;
    vues.push(empreinte(buf, s.teintes));
    await p.waitForTimeout(170);
  }
  const visible = vues.every((v) => v.n > 150);
  const anime = new Set(vues.map((v) => v.h)).size > 1;
  let ligne = `${s.nom} : planche ${pngs.includes(s.png) ? "chargee" : "ABSENTE"}, pixels du sprite ${vues.map((v) => v.n).join("/")} -> ${visible ? "visible" : "INVISIBLE"}, ${anime ? "anime" : "FIGE"}`;
  let ok = pngs.includes(s.png) && visible && anime;

  // Tap sur le PNJ, là où son sprite est dessiné
  const c = centre(premiere, s.tap);
  if (!c) { ligne += ", teinte de tap introuvable"; ok = false; }
  else {
    const nomAvant = empreinte(premiere, ["ffd76a"]).n;
    await p.mouse.click(c.x, c.y);
    await p.waitForTimeout(500);
    const dlg = await p.screenshot({ path: `/out/pnj-lux-${s.nom}-dialogue.png` });
    const nomApres = empreinte(dlg, ["ffd76a"]).n;
    let fait;
    if (s.dialogue) {
      fait = nomApres > nomAvant + 40;
    } else {
      for (let i = 0; i < 12; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(350); }
      await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
      fait = await s.effet(p);
    }
    ligne += `, tap en (${Math.round(c.x)},${Math.round(c.y)}) -> ${fait ? "OK (" + s.attendu + ")" : "ECHEC (" + s.attendu + " attendu)"}`;
    ok = ok && fait;
  }
  resultats.push(ligne);
  if (!ok) process.exitCode = 1;
  await ctx.close();
}

// ---- icône de la clé dans le Sac (seul objet courant : première ligne)
{
  const { ctx, p } = await ouvrir(sauvegarde("clausenBar", 8.5 * T, 8.5 * T, 2, { cle_appartement: 1 }, ["marmotte", "dede:bus_unlocked"]));
  await p.mouse.click(W - 46, 46); // bouton du Sac (TouchControls.inventoryZone)
  await p.waitForTimeout(600);
  const pngs = await charges(p);
  const pw = Math.min(460, W - 60), ph = Math.min(280, H - 40);
  const px0 = (W - pw) / 2, py0 = (H - ph) / 2;
  const cx = px0 + 32, cy = py0 + 52 + 14;
  const couleurs = { laiton: [0xc4, 0x9a, 0x34], lumiere: [0xe4, 0xc5, 0x65], carton: [0xd9, 0x8f, 0xb0] };
  const res = await p.evaluate(({ cx, cy, dpr, couleurs }) => {
    const g = document.querySelector("canvas").getContext("2d");
    const s = Math.round(26 * dpr);
    const d = g.getImageData(Math.round((cx - 13) * dpr), Math.round((cy - 13) * dpr), s, s).data;
    const n = {};
    for (const k of Object.keys(couleurs)) n[k] = 0;
    for (let i = 0; i < d.length; i += 4) {
      for (const [k, [r, gg, bb]] of Object.entries(couleurs)) {
        if (Math.abs(d[i] - r) <= 6 && Math.abs(d[i + 1] - gg) <= 6 && Math.abs(d[i + 2] - bb) <= 6) n[k]++;
      }
    }
    return n;
  }, { cx, cy, dpr: DPR, couleurs });
  await p.screenshot({ path: "/out/pnj-lux-sac.png" });
  await p.screenshot({ path: "/out/pnj-lux-sac-cle.png", clip: { x: cx - 20, y: cy - 20, width: 40, height: 40 } });
  const dessinee = Object.values(res).every((v) => v >= 20);
  resultats.push(`cle_appartement : planche ${pngs.includes("item_cle_appartement.png") ? "chargee" : "ABSENTE"}, couleurs ${JSON.stringify(res)} -> ${dessinee ? "icone dessinee" : "ICONE ABSENTE"}`);
  if (!pngs.includes("item_cle_appartement.png") || !dessinee) process.exitCode = 1;
  await ctx.close();
}

for (const r of resultats) console.log("PNJ", r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
