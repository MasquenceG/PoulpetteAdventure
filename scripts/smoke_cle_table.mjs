// Test de fumée de la veste et de la clé posées sur la table du fond de
// Clausen (prop_table_cle, dessiné par le moteur sur la carte peinte) :
//   1. avant ramassage, la clé (laiton #c49a34) est dessinée sur la table, à
//      côté de la veste (jean #3e5f98) ;
//   2. tap sur la table + fin du dialogue : la clé est dans le Sac
//      (inventory.cle_appartement = 1), elle a disparu de la table, la veste
//      reste ;
//   3. sauvegarde rechargée avec la clé (comme la page /debug la donne) : veste
//      seule, et un nouveau tap affiche le message de répétition (une seule
//      réplique : la boîte se ferme après un seul tap) ;
//   4. aucune erreur console.
//
// Depuis la racine, recette officielle (même conteneur Docker que le build,
// jamais deux conteneurs séparés — voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_cle_table.mjs"
import { chromium } from "playwright-core";
import { mkdirSync } from "node:fs";
import { decodePng } from "./png.mjs";

const T = 32;
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });
const erreurs = [];
const launchOpts = process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {};
const b = await chromium.launch(launchOpts);

const LAITON = "c49a34"; // prop_table_cle : laiton de la clé (même teinte que item_cle_appartement)
const JEAN = "3e5f98"; // prop_table_cle : jean de la veste
const NOM_DIALOGUE = "ffd76a"; // DialogueBox : nom de l'interlocuteur

const keyTable = { x: 3.5 * T, y: 9.5 * T }; // ClausenBarInterior.keyTable

function save(inventory, step) {
  return {
    version: 9,
    currentMap: "clausenBar",
    // +2T à droite, même rangée : Poulpette ne cache pas la table et reste à portée (< 2,5 T)
    player: { x: keyTable.x + 2 * T, y: keyTable.y, hp: 20, level: 6, xp: 999999 },
    inventory,
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step }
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
}

async function newPage(sv) {
  const ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript((s) => {
    localStorage.setItem("poulpette_save", JSON.stringify(s));
    localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
  }, sv);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => {
    if (m.type() === "error") erreurs.push(`console: ${m.text()}`);
  });
  p.on("response", (r) => {
    if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`);
  });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1200);
  return { ctx, p };
}

const readSave = (p) => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));

/** Centre (pixels CSS) et nombre des pixels d'une couleur exacte dans une capture. */
function centre(buf, hex) {
  const { width, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let sx = 0, sy = 0, n = 0;
  for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
    if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) {
      sx += i % width;
      sy += Math.floor(i / width);
      n++;
    }
  }
  return n > 20 ? { x: sx / n / DPR, y: sy / n / DPR, n } : null;
}

/** Pixels d'une couleur exacte dans un carré (pixels CSS) centré sur `c` ; sans `c`, sur toute l'image. */
function compte(buf, hex, c, demi) {
  const { width, height, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  const x0 = c ? Math.max(0, Math.round((c.x - demi) * DPR)) : 0;
  const x1 = c ? Math.min(width, Math.round((c.x + demi) * DPR)) : width;
  const y0 = c ? Math.max(0, Math.round((c.y - demi) * DPR)) : 0;
  const y1 = c ? Math.min(height, Math.round((c.y + demi) * DPR)) : height;
  let n = 0;
  for (let y = y0; y < y1; y++) {
    for (let x = x0; x < x1; x++) {
      const q = (y * width + x) * 4;
      if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) n++;
    }
  }
  return n;
}

const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// ------------------------------------------------------------------------
// 1 et 2. Clé sur la table, puis ramassage.
{
  const { ctx, p } = await newPage(save({ dst_math: 1, terrine: 1 }, 1));
  const avant = await p.screenshot({ path: `${OUT}/cle-table-avant.png` });
  const veste = centre(avant, JEAN);
  const laitonAvant = veste ? compte(avant, LAITON, veste, 30) : 0;
  const laitonCentre = centre(avant, LAITON);
  verifie(
    "Avant ramassage : la clé (laiton) est dessinée sur la table, à côté de la veste",
    !!veste && !!laitonCentre && laitonAvant > 60 && Math.hypot(laitonCentre.x - veste.x, laitonCentre.y - veste.y) < 25,
    JSON.stringify({ veste, laitonCentre, laitonAvant })
  );

  // tap sur la veste (sur le plateau, à moins d'une case de keyTable), puis 3 répliques
  if (veste) await p.mouse.click(veste.x, veste.y);
  await p.waitForTimeout(350);
  // (la boîte de dialogue voile le bas de l'écran, table comprise : on ne
  // compte pas le laiton pendant le dialogue)
  await p.screenshot({ path: `${OUT}/cle-table-dialogue.png` });
  for (let i = 0; i < 4; i++) {
    await p.mouse.click(600, 90);
    await p.waitForTimeout(300);
  }
  await p.waitForTimeout(400);
  const apres = await p.screenshot({ path: `${OUT}/cle-table-apres.png` });
  const sv = await readSave(p);
  const laitonApres = veste ? compte(apres, LAITON, veste, 30) : -1;
  const jeanApres = veste ? compte(apres, JEAN, veste, 30) : 0;
  verifie(
    "Après ramassage : la clé est dans le Sac (cle_appartement = 1, étape 2)",
    (sv.inventory?.cle_appartement ?? 0) === 1 && sv.quests?.capLuxembourg?.step === 2,
    JSON.stringify({ cle: sv.inventory?.cle_appartement, step: sv.quests?.capLuxembourg?.step })
  );
  verifie(
    "Après ramassage : la clé a disparu de la table, la veste reste",
    laitonApres === 0 && jeanApres > 0.8 * (veste?.n ?? Infinity),
    JSON.stringify({ laitonApres, jeanApres, jeanAvant: veste?.n })
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 3. Sauvegarde rechargée avec la clé (comme la page /debug) : veste seule,
//    message de répétition au tap.
{
  const { ctx, p } = await newPage(save({ dst_math: 1, terrine: 1, cle_appartement: 1 }, 2));
  const img = await p.screenshot({ path: `${OUT}/cle-table-rechargee.png` });
  const veste = centre(img, JEAN);
  verifie(
    "Rechargée avec la clé : veste seule sur la table",
    !!veste && compte(img, LAITON) === 0,
    JSON.stringify({ veste, laiton: compte(img, LAITON) })
  );
  if (veste) await p.mouse.click(veste.x, veste.y);
  await p.waitForTimeout(350);
  const ouvert = await p.screenshot({ path: `${OUT}/cle-table-repetition.png` });
  await p.mouse.click(600, 90);
  await p.waitForTimeout(400);
  const ferme = await p.screenshot();
  const sv = await readSave(p);
  verifie(
    "Table déjà fouillée : message de répétition (une réplique), rien ne change",
    compte(ouvert, NOM_DIALOGUE) > 20 &&
      compte(ferme, NOM_DIALOGUE) < 5 &&
      (sv.inventory?.cle_appartement ?? 0) === 1 &&
      sv.quests?.capLuxembourg?.step === 2,
    JSON.stringify({ ouvert: compte(ouvert, NOM_DIALOGUE), ferme: compte(ferme, NOM_DIALOGUE), cle: sv.inventory?.cle_appartement })
  );
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
