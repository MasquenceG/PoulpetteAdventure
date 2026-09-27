// Test de fumée des PNJ de Normandie (Geoffrey, Yoann, Vaches) : leurs
// planches se chargent sans erreur, ils sont DESSINÉS avec leur sprite (pas le
// placeholder) et ANIMÉS, en émulation téléphone (915×412, densité 2,625) ;
// puis on TAPE sur Geoffrey et sur Yoann (à l'endroit où leur sprite est
// dessiné) et on vérifie l'effet de leur dialogue dans la sauvegarde
// (Geoffrey : capNormandie.step passe à 4 ; Yoann : la terrine arrive dans le Sac).
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_pnj_normandie.mjs"
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

const T = 32;
const DPR = 2.625;
const erreurs = [];
const b = await chromium.launch();

function sauvegarde(map, x, y, step, inventory) {
  return {
    version: 8, currentMap: map,
    player: { x, y, hp: 5, level: 1, xp: 0 },
    inventory, house: { level: 1 },
    quests: { welcome: {}, voyage: {}, capNormandie: { stage: "active", step } },
    nodesTaken: {}, spawnsKilled: {},
    flags: { talkedTo: ["marmotte"], seenSkillToast: true, boatUnlocked: true, seen: ["normandie:arrival"] },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

// Teintes propres à chaque sprite (palettes locales des .pxs) : le moteur
// dessine au zoom entier sans lissage, elles arrivent exactes à l'écran.
const SUJETS = [
  { nom: "geoffrey", png: "npc_geoffrey.png", map: "esigelecHall", x: 6.5 * T, y: 8.5 * T, step: 3, inventory: {},
    teintes: ["d29b34", "3f2a25", "c4463c"], tap: "d29b34",
    effet: (s) => s.quests?.capNormandie?.step === 4, attendu: "capNormandie.step = 4" },
  { nom: "yoann", png: "npc_yoann.png", map: "boucherie", x: 7.5 * T, y: 5.5 * T, step: 4, inventory: { dst_math: 1 },
    teintes: ["2d3d6b", "3b3540", "c93f3a"], tap: "e9eef2",
    effet: (s) => (s.inventory?.terrine ?? 0) > 0, attendu: "terrine dans le Sac" },
  { nom: "vaches", png: "npc_vache.png", map: "normandie", x: 47.5 * T, y: 38 * T, step: 4, inventory: {},
    teintes: ["2e2c33", "efaca2", "f2eee6"] }
];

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

const resultats = [];
for (const s of SUJETS) {
  const ctx = await b.newContext({ viewport: { width: 915, height: 412 }, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([sv, d]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(sv));
      localStorage.setItem("poulpette_debug", JSON.stringify(d));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sauvegarde(s.map, s.x, s.y, s.step, s.inventory), { god: true, freezeMonsters: true }]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1200);
  for (let i = 0; i < 3; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(300); }
  await p.waitForTimeout(800);
  const charges = await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));
  // Plusieurs captures espacées : le sprite doit être là et changer d'image
  const vues = [];
  let premiere = null;
  for (let k = 0; k < 4; k++) {
    const buf = await p.screenshot({ path: `/out/pnj-${s.nom}-${k + 1}.png` });
    if (!premiere) premiere = buf;
    vues.push(empreinte(buf, s.teintes));
    await p.waitForTimeout(s.nom === "vaches" ? 600 : 170);
  }
  const visible = vues.every((v) => v.n > 150);
  const anime = new Set(vues.map((v) => v.h)).size > 1;
  let ligne = `${s.nom} : planche ${charges.includes(s.png) ? "chargee" : "ABSENTE"}, pixels du sprite ${vues.map((v) => v.n).join("/")} -> ${visible ? "visible" : "INVISIBLE"}, ${anime ? "anime" : "FIGE"}`;
  let ok = charges.includes(s.png) && visible && anime;

  if (s.tap) {
    // Tap sur le PNJ, là où son sprite est dessiné, puis on fait défiler le dialogue
    const c = centre(premiere, s.tap);
    if (!c) { ligne += ", teinte de tap introuvable"; ok = false; }
    else {
      await p.mouse.click(c.x, c.y + 6);
      await p.waitForTimeout(400);
      await p.screenshot({ path: `/out/pnj-${s.nom}-dialogue.png` });
      for (let i = 0; i < 10; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(350); }
      await p.waitForTimeout(6000); // sauvegarde auto toutes les 5 s
      const sv = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
      const fait = s.effet(sv);
      ligne += `, tap en (${Math.round(c.x)},${Math.round(c.y + 6)}) -> ${fait ? "dialogue OK (" + s.attendu + ")" : "ECHEC (" + s.attendu + " attendu)"}`;
      ok = ok && fait;
    }
  }
  resultats.push(ligne);
  if (!ok) process.exitCode = 1;
  await ctx.close();
}

for (const r of resultats) console.log("PNJ", r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
