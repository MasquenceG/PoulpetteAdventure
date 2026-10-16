// Test de fumée de la table du fond de Clausen, 2e version : la veste de
// Choupisson ET la clé se prennent ensemble (prop_table_cle refait,
// item_veste_choupisson, objet légendaire du Sac).
//   1. avant ramassage, la veste (jean #4872b4) et la clé (laiton #c49a34,
//      porte-cle rose #d98fb0) sont dessinées sur la table ;
//   2. tap sur la table + fin du dialogue : veste_choupisson = 1 et
//      cle_appartement = 1 dans le Sac, la table est vide (plus de laiton,
//      plus de jean, plus de rose autour de la table) ;
//   3. le Sac ouvert (et défilé vers le bas) montre l'icône de la veste
//      (jean, boutons de métal #e3e7ee) avec ses étincelles dorées (#fde88c),
//      sous le titre « Objets légendaires » ;
//   4. sauvegarde rechargée avec la clé seule (d'avant l'objet veste) : la
//      veste est donnée au chargement, la table est vide, un tap affiche le
//      message de répétition ;
//   5. aucune erreur console.
//
// ⚠️ Nécessite le code de l'objet veste_choupisson (ItemId, déclaration
// `item_veste_choupisson` dans Sprites.ts, section légendaire du Sac,
// ramassage groupé dans Game.ts::handleTap, frame 0 seulement tant que la
// clé n'est pas prise) : sur un code qui ne l'a pas, les étapes 2 à 4
// échouent (c'est voulu : rien d'autre ne lance ce script).
//
// Depuis la racine, recette officielle (même conteneur Docker que le build,
// jamais deux conteneurs séparés — voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_veste_table.mjs"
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

const LAITON = "c49a34"; // clé : base du laiton (prop_table_cle, item_cle_appartement)
const LAITON_CLAIR = "e4c565"; // clé : lumière du laiton (la teinte la plus présente sur la table)
const JEAN = "4872b4"; // jean de la veste (prop_table_cle et item_veste_choupisson)
const ROSE = "d98fb0"; // porte-clé
const METAL = "e3e7ee"; // boutons de métal de l'icône de la veste (propres à l'icône)
const OR_CLAIR = "fde88c"; // étincelles des objets légendaires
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
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
      sessionStorage.setItem("injecte", "1");
    }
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
  await p.waitForTimeout(1500);
  return { ctx, p };
}

const readSave = (p) => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));

/** Centre (pixels CSS) et nombre des pixels d'une couleur exacte, dans un rectangle CSS optionnel. */
function centre(buf, hex, r) {
  const { width, height, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  const x0 = r ? Math.max(0, Math.round(r[0] * DPR)) : 0;
  const y0 = r ? Math.max(0, Math.round(r[1] * DPR)) : 0;
  const x1 = r ? Math.min(width, Math.round(r[2] * DPR)) : width;
  const y1 = r ? Math.min(height, Math.round(r[3] * DPR)) : height;
  let sx = 0, sy = 0, n = 0;
  for (let y = y0; y < y1; y++) {
    for (let x = x0; x < x1; x++) {
      const q = (y * width + x) * 4;
      if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) {
        sx += x;
        sy += y;
        n++;
      }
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

// Géométrie du Sac (InventoryPanel / TouchControls, pixels CSS)
const pw = Math.min(460, VP.width - 60);
const ph = Math.min(280, VP.height - 40);
const panel = { x: (VP.width - pw) / 2, y: (VP.height - ph) / 2 };
const sacBtn = { x: VP.width - 46, y: 46 };
let tablePos = null; // centre de la veste à l'écran (étape 1), même position de départ à l'étape 4

// ------------------------------------------------------------------------
// 1 à 3. Veste et clé sur la table, ramassage groupé, icône dans le Sac.
{
  const { ctx, p } = await newPage(save({ dst_math: 1, terrine: 1 }, 1));
  const avant = await p.screenshot({ path: `${OUT}/veste-table-avant.png` });
  const veste = centre(avant, JEAN);
  const laiton = veste ? compte(avant, LAITON, veste, 30) + compte(avant, LAITON_CLAIR, veste, 30) : 0;
  const rose = veste ? compte(avant, ROSE, veste, 30) : 0;
  tablePos = veste;
  verifie(
    "Avant ramassage : veste (jean), clé (laiton) et porte-clé (rose) dessinés sur la table",
    !!veste && veste.n > 400 && laiton > 100 && rose > 30,
    JSON.stringify({ veste, laiton, rose })
  );

  // tap sur la veste (sur le plateau, à moins d'une case de keyTable), puis les répliques
  if (veste) await p.mouse.click(veste.x, veste.y);
  await p.waitForTimeout(350);
  await p.screenshot({ path: `${OUT}/veste-table-dialogue.png` });
  for (let i = 0; i < 4; i++) {
    await p.mouse.click(600, 90);
    await p.waitForTimeout(300);
  }
  await p.waitForTimeout(400);
  const apres = await p.screenshot({ path: `${OUT}/veste-table-apres.png` });
  const sv = await readSave(p);
  verifie(
    "Après ramassage : la veste ET la clé sont dans le Sac (étape 2)",
    (sv.inventory?.cle_appartement ?? 0) === 1 && (sv.inventory?.veste_choupisson ?? 0) === 1 && sv.quests?.capLuxembourg?.step === 2,
    JSON.stringify({ cle: sv.inventory?.cle_appartement, veste: sv.inventory?.veste_choupisson, step: sv.quests?.capLuxembourg?.step })
  );
  const reste = veste ? { laiton: compte(apres, LAITON, veste, 30) + compte(apres, LAITON_CLAIR, veste, 30), jean: compte(apres, JEAN, veste, 30), rose: compte(apres, ROSE, veste, 30) } : null;
  verifie(
    "Après ramassage : la table est vide (plus de laiton, de jean ni de rose)",
    !!reste && reste.laiton === 0 && reste.jean === 0 && reste.rose === 0,
    JSON.stringify(reste)
  );

  // Sac : ouvrir, défiler tout en bas (molette), chercher l'icône de la veste
  await p.mouse.click(sacBtn.x, sacBtn.y);
  await p.waitForTimeout(300);
  await p.mouse.move(panel.x + pw / 2, panel.y + ph / 2);
  await p.mouse.wheel(0, 1200);
  await p.waitForTimeout(600);
  const sac = await p.screenshot({ path: `${OUT}/veste-sac.png` });
  const zone = [panel.x, panel.y, panel.x + pw, panel.y + ph];
  const icone = centre(sac, JEAN, zone);
  const metal = icone ? compte(sac, METAL, icone, 16) : 0;
  const etincelles = icone ? compte(sac, OR_CLAIR, icone, 18) : 0;
  verifie(
    "Sac : icône de la veste dessinée (jean, boutons de métal) avec ses étincelles dorées",
    !!icone && icone.n > 800 && metal > 10 && etincelles > 10,
    JSON.stringify({ icone, metal, etincelles })
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 4. Sauvegarde d'avant l'objet veste, avec la clé : veste donnée au
//    chargement, table vide, message de répétition au tap.
{
  const { ctx, p } = await newPage(save({ dst_math: 1, terrine: 1, cle_appartement: 1 }, 2));
  const img = await p.screenshot({ path: `${OUT}/veste-table-rechargee.png` });
  const t = tablePos ?? { x: 0, y: 0 };
  verifie(
    "Rechargée avec la clé : table vide (ni laiton, ni jean, ni rose à l'écran)",
    compte(img, LAITON) === 0 && compte(img, JEAN) === 0 && compte(img, ROSE, t, 40) === 0,
    JSON.stringify({ laiton: compte(img, LAITON), jean: compte(img, JEAN) })
  );
  await p.mouse.click(t.x, t.y);
  await p.waitForTimeout(350);
  const ouvert = await p.screenshot({ path: `${OUT}/veste-table-repetition.png` });
  await p.mouse.click(600, 90);
  await p.waitForTimeout(400);
  const ferme = await p.screenshot();
  const sv = await readSave(p);
  verifie(
    "Table vide : message de répétition (une réplique), veste reçue au chargement",
    compte(ouvert, NOM_DIALOGUE) > 20 &&
      compte(ferme, NOM_DIALOGUE) < 5 &&
      (sv.inventory?.cle_appartement ?? 0) === 1 &&
      (sv.inventory?.veste_choupisson ?? 0) === 1,
    JSON.stringify({ ouvert: compte(ouvert, NOM_DIALOGUE), ferme: compte(ferme, NOM_DIALOGUE), veste: sv.inventory?.veste_choupisson })
  );
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
