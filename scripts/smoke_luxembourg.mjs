// Test de fumée de la fin de Normandie (Dédé, bus) et de toute la quête
// « Cap sur le Luxembourg » (Charel/la clé, l'Appartement miteux, la note,
// Petit-Choupisson à Belval, le hint DLR), plus la carte du monde généralisée
// (Tile.Bus ouvre l'écran, Luxembourg-Ville y est listé et joignable) et la
// migration de sauvegarde v8 -> v11, chaîne complète (voir CLAUDE.md, recette de test de fumée).
//
// Depuis la racine, recette officielle (même conteneur Docker que le build,
// jamais deux conteneurs séparés — voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_luxembourg.mjs"
//
// Cette session n'a pas Docker : `npm run build` + `npm run preview -- --port
// 4173 --host 127.0.0.1 &` lancés directement, puis ce script avec
// PW_CHROMIUM_PATH=/opt/pw-browsers/chromium (chromium préinstallé du
// bac à sable, même mécanisme que playwright-core, juste sans conteneur).
import { chromium } from "playwright-core";
import { decodePng } from "./png.mjs";

const T = 32;
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
const erreurs = [];
const launchOpts = process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {};
const b = await chromium.launch(launchOpts);

import { mkdirSync } from "node:fs";
mkdirSync(OUT, { recursive: true });

function baseSave(overrides) {
  return {
    version: 9,
    currentMap: "guilis",
    player: { x: 20 * T, y: 14 * T, hp: 20, level: 6, xp: 999999 },
    inventory: {},
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "none", step: 0 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival"]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString(),
    ...overrides
  };
}

async function newPage(save, debug) {
  const ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(
    ([sv, d]) => {
      localStorage.setItem("poulpette_save", JSON.stringify(sv));
      if (d) localStorage.setItem("poulpette_debug", JSON.stringify(d));
    },
    [save, debug ?? { god: true, freezeMonsters: true }]
  );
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

async function readSave(p) {
  return p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
}

/** Centre (pixels CSS) du nuage de pixels d'une couleur exacte dans une capture. */
function centre(buf, hex) {
  const { width, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let sx = 0,
    sy = 0,
    n = 0;
  for (let i = 0, p = 0; p < pixels.length; i++, p += 4) {
    if (((pixels[p] << 16) | (pixels[p + 1] << 8) | pixels[p + 2]) === cible) {
      sx += i % width;
      sy += Math.floor(i / width);
      n++;
    }
  }
  return n > 20 ? { x: sx / n / DPR, y: sy / n / DPR, n } : null;
}

/** Pixels d'une couleur exacte dans un carré (pixels CSS) centré sur `c`. */
function compteAutour(buf, hex, c, demi) {
  const { width, height, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let n = 0;
  for (let y = Math.max(0, Math.round((c.y - demi) * DPR)); y < Math.min(height, Math.round((c.y + demi) * DPR)); y++) {
    for (let x = Math.max(0, Math.round((c.x - demi) * DPR)); x < Math.min(width, Math.round((c.x + demi) * DPR)); x++) {
      const p = (y * width + x) * 4;
      if (((pixels[p] << 16) | (pixels[p + 1] << 8) | pixels[p + 2]) === cible) n++;
    }
  }
  return n;
}
/** Tape sur une cible repérée par sa couleur placeholder, puis avance le dialogue N fois. */
async function tapColorThenAdvance(p, hex, nomShot, avances = 1) {
  const buf = await p.screenshot({ path: `${OUT}/${nomShot}-avant.png` });
  const c = centre(buf, hex);
  if (!c) {
    erreurs.push(`${nomShot}: couleur ${hex} introuvable à l'écran`);
    return false;
  }
  await p.mouse.click(c.x, c.y);
  await p.waitForTimeout(350);
  for (let i = 0; i < avances; i++) {
    await p.mouse.click(600, 90);
    await p.waitForTimeout(300);
  }
  await p.waitForTimeout(300);
  await p.screenshot({ path: `${OUT}/${nomShot}-apres.png` });
  return true;
}

const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// ------------------------------------------------------------------------
// 1. Dédé, au Rotomagus : dialogue (9 répliques) -> talkedTo contient
//    "dede:bus_unlocked" (dérive Normandie.unlockBus(), pas de nouveau champ).
{
  const dedeSpot = { x: 10 * T, y: 6.5 * T }; // doorX(=10) * T, 6.5 * T (RotomagusInterior.dedeSpot)
  const save = baseSave({
    currentMap: "rotomagus",
    player: { x: dedeSpot.x, y: dedeSpot.y + T, hp: 20, level: 6, xp: 999999 },
    inventory: { dst_math: 1, terrine: 1 }
  });
  const { ctx, p } = await newPage(save);
  const ok = await tapColorThenAdvance(p, "43464e", "dede", 12) // gilet anthracite du sprite npc_dede;
  const sv = await readSave(p);
  verifie(
    "Dédé débloque le bus (talkedTo)",
    ok && sv.flags?.talkedTo?.includes("dede:bus_unlocked"),
    JSON.stringify(sv.flags?.talkedTo)
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 2. Le bus (Normandie) ouvre la carte du monde ; Luxembourg-Ville y est
//    listé (déverrouillé par talkedTo) et joignable -> arrivée Gare centrale.
{
  const busTile = { x: 48.5 * T, y: 24.5 * T }; // Normandie.BUS_TILE (48, 24)
  const save = baseSave({
    currentMap: "normandie",
    player: { x: busTile.x, y: busTile.y, hp: 20, level: 6, xp: 999999 },
    inventory: { dst_math: 1, terrine: 1 },
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival"]
    }
  });
  const { ctx, p } = await newPage(save);
  await p.waitForTimeout(800); // portalLock (0.4s) + déclenchement du portail
  const buf1 = await p.screenshot({ path: `${OUT}/bus-mondemap.png` });
  // Depuis la refonte « zoom entier » (ROADMAP.md étape 8), la carte du monde
  // se dessine dans l'espace du monde : ni fraction d'écran ni fx/fy fixes ne
  // tiennent plus (ça dépend du zoom entier de l'écran). On convertit l'ancre
  // de Luxembourg-Ville (510, 300 dans world_map_bg) exactement comme
  // Game.resize + WorldMapPanel.draw, sans dépendre d'aucune couleur de
  // vignette ; la preuve que la carte est ouverte et que le marqueur est
  // dessiné : le crème du médaillon (#f7eecb, commun aux quatre marqueurs,
  // absent des cartes) sous cette ancre.
  const sc = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
  const offX = Math.round((VP.width / sc - 960) / 2);
  const offY = Math.round((VP.height / sc - 432) / 2);
  const ancre = { x: (offX + 510) * sc, y: (offY + 300) * sc };
  const creme = compteAutour(buf1, "f7eecb", ancre, 16 * sc);
  const marker = creme > 300 ? ancre : null;  verifie("Le bus ouvre la carte du monde (marqueur Luxembourg visible)", !!marker, JSON.stringify({ ancre, creme }));
  if (marker) await p.mouse.click(marker.x, marker.y);
  await p.waitForTimeout(300);
  const bw = 200,
    bh = 46;
  const btn = { x: VP.width - bw - 20 + bw / 2, y: VP.height - bh - 16 + bh / 2 };
  await p.screenshot({ path: `${OUT}/bus-luxembourg-selectionne.png` });
  await p.mouse.click(btn.x, btn.y);
  await p.waitForTimeout(1400); // fondu (0.9s) + arrivée
  // Dialogue d'arrivée (3 répliques)
  for (let i = 0; i < 4; i++) {
    await p.mouse.click(600, 90);
    await p.waitForTimeout(300);
  }
  await p.waitForTimeout(300);
  const sv = await readSave(p);
  verifie(
    "Voyage Normandie -> Luxembourg-Ville",
    sv.currentMap === "luxembourg" && sv.quests?.capLuxembourg?.stage === "active" && sv.quests?.capLuxembourg?.step === 1,
    JSON.stringify({ currentMap: sv.currentMap, capLuxembourg: sv.quests?.capLuxembourg })
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 3. Charel, à Clausen : dialogue en luxembourgeois, aucun effet de quête.
{
  const charelSpot = { x: 8.5 * T, y: 4.5 * T }; // ClausenBarInterior.charelSpot (doorX=8)
  const save = baseSave({
    currentMap: "clausenBar",
    // -T (pas +T) : le comptoir est juste au sud de Charel (rangée 5, solide) —
    // se placer côté sud collerait Poulpette contre lui, et l'écarterait au
    // rechargement (GameMap.collides). Rangée 3, encore côté arrière-comptoir.
    player: { x: charelSpot.x, y: charelSpot.y - T, hp: 20, level: 6, xp: 999999 },
    inventory: { dst_math: 1, terrine: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 1 }
    },
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
    }
  });
  const { ctx, p } = await newPage(save);
  const ok = await tapColorThenAdvance(p, "74263a", "charel", 4) // teinte propre au sprite npc_charel;
  verifie("Charel répond (aucune erreur console)", ok, "");
  await ctx.close();
}

// ------------------------------------------------------------------------
// 4. La table du fond, à Clausen : la clé apparaît dans le sac, l'étape
//    passe à 2 (LuxembourgVille.unlockAppartementMiteux dérivé de l'inventaire).
{
  const keyTable = { x: 3.5 * T, y: 9.5 * T }; // ClausenBarInterior.keyTable
  const save = baseSave({
    currentMap: "clausenBar",
    // +2T à droite, même rangée : Poulpette ne cache pas la table peinte
    // (le repère de couleur ci-dessous) et reste à portée (< 2,5 T).
    player: { x: keyTable.x + 2 * T, y: keyTable.y, hp: 20, level: 6, xp: 999999 },
    inventory: { dst_math: 1, terrine: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 1 }
    },
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
    }
  });
  const { ctx, p } = await newPage(save);
  const ok = await tapColorThenAdvance(p, "dcd8d0", "clef", 4) // marbre de la table peinte (map_clausen_bar);
  const sv = await readSave(p);
  verifie(
    "La clé de l'appartement est trouvée (étape 2)",
    ok && (sv.inventory?.cle_appartement ?? 0) === 1 && sv.quests?.capLuxembourg?.step === 2,
    JSON.stringify({ cle: sv.inventory?.cle_appartement, step: sv.quests?.capLuxembourg?.step })
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 5. Le bureau, dans la chambre de l'Appartement miteux : la note « Stage
//    terminé ! » fait passer l'étape à 3.
{
  const desk = { x: 7.5 * T, y: 2.5 * T }; // AppartementMiteuxChambreInterior.deskPickup (width=10 -> (10-3+0.5)*T)
  const save = baseSave({
    currentMap: "appartementMiteuxChambre",
    player: { x: desk.x, y: desk.y + T, hp: 20, level: 6, xp: 999999 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 2 }
    },
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
    }
  });
  const { ctx, p } = await newPage(save);
  const ok = await tapColorThenAdvance(p, "b39868", "note", 5) // plateau du bureau peint (map_appartement_miteux_chambre);
  const sv = await readSave(p);
  verifie(
    "La note « Stage terminé ! » est lue (étape 3)",
    ok && sv.quests?.capLuxembourg?.step === 3,
    JSON.stringify(sv.quests?.capLuxembourg)
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 6. Petit-Choupisson, à Belval (n'apparaît qu'à l'étape 3) : l'étape passe à 4.
{
  const belval = { x: 51 * T, y: 37 * T }; // LuxembourgVille.belvalSpot
  const save = baseSave({
    currentMap: "luxembourg",
    player: { x: belval.x, y: belval.y + T, hp: 20, level: 6, xp: 999999 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 3 }
    },
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
    }
  });
  const { ctx, p } = await newPage(save);
  const ok = await tapColorThenAdvance(p, "f1d9b4", "petit_choupisson", 6) // teinte propre au sprite npc_petit_choupisson;
  const sv = await readSave(p);
  verifie(
    "Petit-Choupisson rencontré à Belval (étape 4)",
    ok && sv.quests?.capLuxembourg?.step === 4,
    JSON.stringify(sv.quests?.capLuxembourg)
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 7. Retour sur le bus de la Gare centrale (étape 4) : hint DLR, étape 5.
{
  const busSpot = { x: 11.5 * T, y: 38 * T }; // LuxembourgVille.busSpot ; le bus lui-même est à (11, 38)
  const save = baseSave({
    currentMap: "luxembourg",
    player: { x: busSpot.x, y: busSpot.y, hp: 20, level: 6, xp: 999999 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 4 }
    },
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: [
        "boat:depart",
        "bus:depart",
        "map:guilis",
        "map:dodo",
        "map:maison",
        "marmotte:photo_hint",
        "normandie:arrival",
        "luxembourg:arrival"
      ]
    }
  });
  const { ctx, p } = await newPage(save);
  await p.waitForTimeout(800); // portalLock + déclenchement (bus:depart déjà vu -> hint DLR direct)
  for (let i = 0; i < 3; i++) {
    await p.mouse.click(600, 90);
    await p.waitForTimeout(300);
  }
  await p.waitForTimeout(300);
  await p.screenshot({ path: `${OUT}/dlr-hint.png` });
  const sv = await readSave(p);
  verifie(
    "Panneau des départs : choix DLR ouvert (étape 5)",
    sv.quests?.capLuxembourg?.step === 5,
    JSON.stringify(sv.quests?.capLuxembourg)
  );
  await ctx.close();
}

// ------------------------------------------------------------------------
// 8. Migration : une sauvegarde v8 (avant capLuxembourg) charge en v9 avec
//    capLuxembourg par défaut, sans perdre la progression existante.
{
  const oldSave = {
    version: 8,
    currentMap: "normandie",
    player: { x: 14 * T, y: 12 * T, hp: 12, level: 5, xp: 500 },
    inventory: { terrine: 1, coquillage: 7 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 }
      // pas de capLuxembourg : n'existait pas en v8
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival"]
    },
    settings: { sound: true, vibration: true },
    savedAt: new Date(0).toISOString()
  };
  const { ctx, p } = await newPage(oldSave, { god: true });
  await p.screenshot({ path: `${OUT}/migration-chargee.png` });
  await p.waitForTimeout(6200); // autosave inconditionnelle (AUTOSAVE_INTERVAL = 5 s)
  const sv = await readSave(p);
  const intact =
    sv.player?.level === 5 &&
    sv.player?.xp === 500 &&
    (sv.inventory?.terrine ?? 0) === 1 &&
    (sv.inventory?.coquillage ?? 0) === 0 &&
    sv.quests?.capNormandie?.step === 4;
  const migre =
    sv.version === 11 && sv.quests?.capLuxembourg?.stage === "none" && sv.quests?.capLuxembourg?.step === 0;
  verifie("Migration v8 -> v11 : progression intacte", intact, JSON.stringify(sv.player));
  verifie("Migration v8 -> v11 : capLuxembourg par défaut", migre, JSON.stringify(sv.quests?.capLuxembourg));
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
