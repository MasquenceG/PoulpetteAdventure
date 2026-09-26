// Test de fumée des monstres de Normandie (Chat sauvage, Mouette) : leurs
// planches se chargent sans erreur, ils sont DESSINÉS avec leur sprite (pas le
// placeholder) et ils sont ANIMÉS, en émulation téléphone (915×412, densité
// 2,625). Poulpette invincible, monstres libres (ils poursuivent / piquent).
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_monstres.mjs"
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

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

// Teintes propres à chaque sprite (palettes locales des .pxs) : le moteur
// dessine au zoom entier sans lissage, elles arrivent exactes à l'écran.
const SUJETS = [
  { nom: "chat_sauvage", png: "monster_chat_sauvage.png", x: 10 * T + 70, y: 22 * T,
    teintes: ["e0b23c", "8a7659", "2e241d"] },
  { nom: "mouette", png: "monster_mouette.png", x: 8 * T + 60, y: 10 * T + 40,
    teintes: ["26292f", "a9b8c4", "efc321"] }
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

const resultats = [];
for (const s of SUJETS) {
  const ctx = await b.newContext({ viewport: { width: 915, height: 412 }, deviceScaleFactor: 2.625, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([sv, d]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(sv));
      localStorage.setItem("poulpette_debug", JSON.stringify(d));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sauvegarde(s.x, s.y), { god: true }]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1200);
  for (let i = 0; i < 3; i++) { await p.mouse.click(600, 90); await p.waitForTimeout(300); }
  const charges = await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name)
    .filter((n) => n.includes("/assets/") && n.endsWith(".png")).map((n) => n.split("/").pop()));
  // Plusieurs captures espacées : le sprite doit être là et changer d'image
  const vues = [];
  for (let k = 0; k < 4; k++) {
    const buf = await p.screenshot({ path: `/out/monstre-${s.nom}-${k + 1}.png` });
    vues.push(empreinte(buf, s.teintes));
    await p.waitForTimeout(170);
  }
  const visible = vues.every((v) => v.n > 150);
  const anime = new Set(vues.map((v) => v.h)).size > 1;
  resultats.push(`${s.nom} : planche ${charges.includes(s.png) ? "chargee" : "ABSENTE"}, pixels du sprite ${vues.map((v) => v.n).join("/")} -> ${visible ? "visible" : "INVISIBLE"}, ${anime ? "anime" : "FIGE"}`);
  if (!charges.includes(s.png) || !visible || !anime) process.exitCode = 1;
  await ctx.close();
}

for (const r of resultats) console.log("MONSTRE", r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
