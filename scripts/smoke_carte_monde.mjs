// Test de fumée de la carte du monde dessinée (world_map_bg, marqueurs par
// destination, map_poulpette) : ouverte depuis le Bato de l'île des Guilis,
// les quatre destinations débloquées.
//
// Depuis la racine, recette officielle (même conteneur Docker que le build,
// jamais deux conteneurs séparés — voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte_monde.mjs"
import { chromium } from "playwright-core";
import { mkdirSync } from "node:fs";
import { decodePng } from "./png.mjs";

const T = 32;
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });
const erreurs = [];
const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// Ancres des destinations dans world_map_bg (= DESTINATIONS de WorldMapPanel.ts)
const ANCRES = { guilis: [360, 184], dodo: [608, 128], normandie: [256, 262], luxembourg: [688, 276] };

const save = {
  version: 9,
  currentMap: "guilis",
  player: { x: 20.5 * T, y: 23.5 * T, hp: 20, level: 6, xp: 999999 }, // sur le Bato (20, 23)
  inventory: {},
  house: { level: 1 },
  quests: {
    welcome: { stage: "done", kills: 3, shells: 3 },
    voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
    capNormandie: { stage: "active", step: 4 },
    capLuxembourg: { stage: "active", step: 1 }
  },
  nodesTaken: {},
  spawnsKilled: {},
  flags: {
    talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
    seenSkillToast: true,
    boatUnlocked: true,
    seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
  },
  settings: { sound: false, vibration: false },
  savedAt: new Date().toISOString()
};

const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

/** Ouvre la carte du monde sur un écran donné ; renvoie la page et la conversion ancre -> pixels CSS. */
async function ouvrir(vp, dpr, nom) {
  const ctx = await b.newContext({ viewport: vp, deviceScaleFactor: dpr, isMobile: dpr > 1, hasTouch: dpr > 1 });
  await ctx.addInitScript((sv) => {
    localStorage.setItem("poulpette_save", JSON.stringify(sv));
    localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
  }, save);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`${nom} pageerror: ${e.message}`));
  p.on("console", (m) => {
    if (m.type() === "error") erreurs.push(`${nom} console: ${m.text()}`);
  });
  p.on("response", (r) => {
    if (r.status() >= 400) erreurs.push(`${nom} ${r.status()} ${r.url()}`);
  });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(2000); // chargement + portalLock + déclenchement du Bato
  // même calcul que Game.resize et WorldMapPanel.draw
  const sc = Math.max(1, Math.round((vp.height * dpr) / 320)) / dpr;
  const offX = Math.round((vp.width / sc - 960) / 2);
  const offY = Math.round((vp.height / sc - 432) / 2);
  const css = (ax, ay) => ({ x: (offX + ax) * sc, y: (offY + ay) * sc });
  return { ctx, p, css, sc };
}

/** Nombre de pixels d'une couleur exacte dans un rectangle en unités monde autour d'une ancre. */
function compte(img, dpr, sc, pos, hex, x0, y0, x1, y1) {
  const cible = parseInt(hex, 16);
  const k = sc * dpr; // pixels réels par unité
  let n = 0;
  for (let y = Math.round((pos.y / sc + y0) * k); y < Math.round((pos.y / sc + y1) * k); y++) {
    for (let x = Math.round((pos.x / sc + x0) * k); x < Math.round((pos.x / sc + x1) * k); x++) {
      if (x < 0 || y < 0 || x >= img.width || y >= img.height) continue;
      const i = (y * img.width + x) * 4;
      if (((img.pixels[i] << 16) | (img.pixels[i + 1] << 8) | img.pixels[i + 2]) === cible) n++;
    }
  }
  return n;
}

// 1. Téléphone visé (915×412, densité 2,625 -> zoom entier 3)
{
  const dpr = 2.625;
  const { ctx, p, css, sc } = await ouvrir({ width: 915, height: 412 }, dpr, "telephone");
  const img = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-telephone.png` }));
  verifie("Zoom entier : 3 pixels réels par unité", Math.abs(sc * dpr - 3) < 1e-9, String(sc * dpr));
  const mer = compte(img, dpr, sc, css(480, 110), "1d3a86", -40, -20, 40, 20);
  verifie("Fond peint affiché (mer #1d3a86 entre les îles)", mer > 5000, `${mer} px`);
  for (const [id, [ax, ay]] of Object.entries(ANCRES)) {
    const creme = compte(img, dpr, sc, css(ax, ay), "f7eecb", -16, -16, 16, 16);
    verifie(`Marqueur ${id} dessiné (médaillon crème)`, creme > 300, `${creme} px`);
  }
  const pion = compte(img, dpr, sc, css(...ANCRES.guilis), "fdf9e6", -12, -29, 12, -8);
  verifie("Mini-Poulpette posée sur les Guilis", pion > 60, `${pion} px`);
  const idle = compte(img, dpr, sc, css(...ANCRES.guilis), "f7eecb", -20, -46, 20, -31);
  verifie("Pas de repli sur poulpette_idle (rien au-dessus du pion)", idle === 0, `${idle} px`);
  // Tap sur le Dodo : sa fiche s'ouvre (liseré doré de la frame « sélectionné »), puis on appareille
  const d = css(...ANCRES.dodo);
  await p.mouse.click(d.x, d.y);
  await p.waitForTimeout(300);
  const img2 = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-dodo-selectionne.png` }));
  const dore = compte(img2, dpr, sc, d, "efc321", -17, -18, 17, 17);
  verifie("Tap sur le marqueur du Dodo : sélectionné (liseré doré)", dore > 100, `${dore} px`);
  await p.mouse.click(915 - 20 - 100, 412 - 16 - 23); // « Larguer les amarres »
  await p.waitForTimeout(1500);
  const sv = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
  verifie("La fiche du Dodo mène au voyage", sv.currentMap === "dodo", sv.currentMap);
  await ctx.close();
}

// 2. Écran 16:9 1080p (densité 1) et repli densité 2 du téléphone : captures
//    de contrôle de la zone sûre, marqueurs toujours visibles
for (const [nom, vp, dpr] of [
  ["1080p", { width: 1920, height: 1080 }, 1],
  ["telephone-densite2", { width: 915, height: 412 }, 2]
]) {
  const { ctx, p, css, sc } = await ouvrir(vp, dpr, nom);
  const img = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-${nom}.png` }));
  for (const [id, [ax, ay]] of Object.entries(ANCRES)) {
    const pos = css(ax, ay);
    const dedans = pos.x > 20 && pos.x < vp.width - 20 && pos.y > 20 && pos.y < vp.height - 20;
    const creme = compte(img, dpr, sc, pos, "f7eecb", -16, -16, 16, 16);
    verifie(`${nom} : marqueur ${id} à l'écran`, dedans && creme > 50, `${Math.round(pos.x)},${Math.round(pos.y)} ${creme} px`);
  }
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
