// Test de fumée de l'interface pixel art du Sac (bouton du menu et panneau,
// assets-src/ui/interface/) :
//   1. le bouton est dessiné avec le sprite (médaillon crème, sac de cuir), pas
//      avec l'émoji, sur trois décors (île des Guilis, Normandie, Clausen) ;
//   2. la pastille « nouveau » apparaît au ramassage d'une huître, disparaît à
//      l'ouverture du Sac ;
//   3. Sac ouvert : cadre de cuir, bouton en frame « ouvert » (anneau de
//      laiton) ; les trois onglets s'activent au tap (onglet actif bleu nuit
//      bordé de laiton) avec leur contenu (cases, interrupteurs, puces) ;
//   4. tap sur un beignet : consommé (PV au max, un beignet de moins) ;
//      interrupteur Sons : bascule (piste verte, réglage sauvegardé) ;
//   5. le bouton referme le Sac ;
//   6. captures sur 16:9 1080p (densité 1) et au repli densité 2 ;
//   7. aucune erreur console, aucune requête en échec.
//
// Depuis la racine, recette officielle (même conteneur Docker que le build,
// jamais deux conteneurs séparés — voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_sac.mjs"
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

// Teintes de la palette d'interface (assets-src/ui/palette_ui.pxs)
const CREME = "f7eecb"; // face du médaillon
const CUIR = "a67445"; // sac, cadre
const LAITON = "efc321"; // anneau « ouvert », coins
const LAITON_CLAIR = "fbe7a0"; // bord de l'onglet actif
const ORANGE = "e9893e"; // pastille
const BLEU_NUIT = "161c3a"; // fond du panneau
const CASE = "1f2750"; // case d'une rangée
const VERT = "6cb64a"; // interrupteur activé
const GRIS = "6d6e6b"; // interrupteur coupé
const BULLE = "78c8ff"; // puce des quêtes, barre d'XP

const INVENTAIRE = { beignet: 3, coquillage: 7, cassonade: 4, cle_appartement: 1, dst_math: 1, terrine: 1 };

function save(map, x, y, extra = {}) {
  return {
    version: 9,
    currentMap: map,
    player: { x, y, hp: 3, level: 5, xp: 250 }, // niveau 5 : 200 -> 300 XP, barre à moitié
    inventory: { ...INVENTAIRE },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 3 }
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
    savedAt: new Date().toISOString(),
    ...extra
  };
}

const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

async function ouvrir(sv, vp, dpr, nom) {
  const ctx = await b.newContext({ viewport: vp, deviceScaleFactor: dpr, isMobile: dpr > 1, hasTouch: dpr > 1 });
  await ctx.addInitScript(([s]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sv]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`${nom} pageerror: ${e.message}`));
  p.on("console", (m) => {
    if (m.type() === "error") erreurs.push(`${nom} console: ${m.text()}`);
  });
  p.on("response", (r) => {
    if (r.status() >= 400) erreurs.push(`${nom} ${r.status()} ${r.url()}`);
  });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1800);
  return { ctx, p };
}

/** Pixels d'une couleur exacte dans un rectangle CSS (x0, y0, x1, y1). */
function compte(img, dpr, hex, x0, y0, x1, y1) {
  const cible = parseInt(hex, 16);
  let n = 0;
  for (let y = Math.max(0, Math.round(y0 * dpr)); y < Math.min(img.height, Math.round(y1 * dpr)); y++) {
    for (let x = Math.max(0, Math.round(x0 * dpr)); x < Math.min(img.width, Math.round(x1 * dpr)); x++) {
      const i = (y * img.width + x) * 4;
      if (((img.pixels[i] << 16) | (img.pixels[i + 1] << 8) | img.pixels[i + 2]) === cible) n++;
    }
  }
  return n;
}

const shot = async (p, nom) => decodePng(await p.screenshot({ path: `${OUT}/${nom}.png` }));
const tap = async (p, x, y) => {
  await p.mouse.click(x, y);
  await p.waitForTimeout(250);
};

// Géométrie de InventoryPanel / TouchControls (pixels CSS)
function geo(vp) {
  const pw = Math.min(460, vp.width - 60);
  const ph = Math.min(280, vp.height - 40);
  return { pw, ph, px: (vp.width - pw) / 2, py: (vp.height - ph) / 2, bx: vp.width - 46, by: 46 };
}
const bouton = (img, dpr, g, hex) => compte(img, dpr, hex, g.bx - 30, g.by - 30, g.bx + 30, g.by + 30);

// ---------------------------------------------------------------- téléphone visé
const VP = { width: 915, height: 412 };
const DPR = 2.625;
const g = geo(VP);

// 1. Le bouton sur trois décors (sans pastille : rien de ramassé)
for (const [nom, map, x, y] of [
  ["guilis", "guilis", 784, 232],
  ["normandie", "normandie", 7 * T + 16, 39 * T],
  ["clausen", "clausenBar", 5.5 * T, 9.5 * T]
]) {
  const { ctx, p } = await ouvrir(save(map, x, y), VP, DPR, nom);
  const img = await shot(p, `sac-bouton-${nom}`);
  const creme = bouton(img, DPR, g, CREME);
  const cuir = bouton(img, DPR, g, CUIR);
  verifie(`${nom} : bouton dessiné avec le sprite (médaillon crème, sac de cuir)`, creme > 1500 && cuir > 800, `${creme} crème, ${cuir} cuir`);
  const orange = compte(img, DPR, ORANGE, g.bx, g.by - 36, g.bx + 36, g.by);
  verifie(`${nom} : pas de pastille sans nouveauté`, orange === 0, `${orange} px`);
  await ctx.close();
}

// 2 à 5. Sur une huître des Guilis : pastille, Sac, onglets, beignet, réglage, fermeture
{
  const { ctx, p } = await ouvrir(save("guilis", 32.5 * T, 10.5 * T), VP, DPR, "sac");
  let img = await shot(p, "sac-pastille");
  const orange = compte(img, DPR, ORANGE, g.bx, g.by - 36, g.bx + 36, g.by);
  verifie("Huître ramassée : pastille « nouveau » dessinée (sprite orange)", orange > 150, `${orange} px`);

  await tap(p, g.bx, g.by);
  img = await shot(p, "sac-onglet-sac");
  const nuit = compte(img, DPR, BLEU_NUIT, g.px, g.py, g.px + g.pw, g.py + g.ph);
  const cuirCadre = compte(img, DPR, CUIR, g.px - 4, g.py - 4, g.px + g.pw + 4, g.py + g.ph + 4);
  verifie("Sac ouvert : cadre de cuir et fond bleu nuit", nuit > 100000 && cuirCadre > 5000, `${nuit} bleu nuit, ${cuirCadre} cuir`);
  const anneau = bouton(img, DPR, g, LAITON);
  verifie("Bouton en frame « ouvert » (anneau de laiton)", anneau > 300, `${anneau} px`);
  const orange2 = compte(img, DPR, ORANGE, g.bx, g.by - 36, g.bx + 36, g.by);
  verifie("Pastille effacée à l'ouverture", orange2 === 0, `${orange2} px`);
  const cases = compte(img, DPR, CASE, g.px, g.py + 40, g.px + g.pw, g.py + g.ph);
  verifie("Onglet Sac : rangées dans leurs cases", cases > 30000, `${cases} px`);

  // Onglet actif = bleu nuit bordé de laiton clair, en haut de sa part du panneau
  // (le bord de l'onglet actif voisin peut mordre un peu sur une part : < 200)
  const ongletActif = (im, i) =>
    compte(im, DPR, LAITON_CLAIR, g.px + (g.pw * i) / 3, g.py, g.px + (g.pw * (i + 1)) / 3, g.py + 30);
  verifie("Onglet Sac actif", ongletActif(img, 0) > 400 && ongletActif(img, 1) < 200, `${ongletActif(img, 0)} / ${ongletActif(img, 1)}`);

  // Beignet (1re rangée) : consommé, Poulpette à 3 PV sur 9
  await tap(p, g.px + 140, g.py + 60);

  await tap(p, g.px + g.pw / 2, g.py + 18);
  img = await shot(p, "sac-onglet-poulpette");
  verifie("Onglet Poulpette actif", ongletActif(img, 1) > 400 && ongletActif(img, 0) < 200, `${ongletActif(img, 1)} / ${ongletActif(img, 0)}`);
  const y0 = g.py + g.ph - 86; // réglages : deux rangées de 30
  const gris = compte(img, DPR, GRIS, g.px + g.pw - 80, y0, g.px + g.pw, y0 + 60);
  verifie("Interrupteurs Sons et Vibrations coupés", gris > 400, `${gris} px gris`);
  const xp = compte(img, DPR, BULLE, g.px, g.py + 70, g.px + g.pw, g.py + 100);
  verifie("Barre d'XP à moitié remplie", xp > 3000 && xp < 20000, `${xp} px`);
  await tap(p, g.px + 100, y0 + 15);
  img = await shot(p, "sac-onglet-poulpette-sons");
  const vert = compte(img, DPR, VERT, g.px + g.pw - 80, y0, g.px + g.pw, y0 + 30);
  verifie("Tap sur Sons : interrupteur activé (piste verte)", vert > 200, `${vert} px vert`);
  const sv = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
  verifie("Réglage Sons sauvegardé", sv.settings?.sound === true, JSON.stringify(sv.settings));
  verifie("Beignet consommé (PV au max, un de moins)", sv.inventory?.beignet === 2 && sv.player?.hp > 3, `beignet ${sv.inventory?.beignet}, PV ${sv.player?.hp}`);

  await tap(p, g.px + (g.pw * 5) / 6, g.py + 18);
  img = await shot(p, "sac-onglet-quetes");
  verifie("Onglet Quêtes actif", ongletActif(img, 2) > 400 && ongletActif(img, 1) < 200, `${ongletActif(img, 2)} / ${ongletActif(img, 1)}`);
  const puces = compte(img, DPR, BULLE, g.px, g.py + 40, g.px + 80, g.py + g.ph);
  const coches = compte(img, DPR, "9ad86a", g.px, g.py + 40, g.px + 80, g.py + g.ph);
  verifie("Quêtes : puces et coches dessinées", puces > 30 && coches > 100, `${puces} puce, ${coches} coche`);

  await tap(p, g.bx, g.by);
  img = await shot(p, "sac-ferme");
  const nuit2 = compte(img, DPR, BLEU_NUIT, g.px, g.py, g.px + g.pw, g.py + g.ph);
  const anneau2 = bouton(img, DPR, g, LAITON);
  verifie("Le bouton referme le Sac", nuit2 < 2000 && anneau2 < 50, `${nuit2} bleu nuit, ${anneau2} laiton`);
  await ctx.close();
}

// 6. Autres écrans : 16:9 1080p (densité 1) et repli densité 2 du téléphone
for (const [nom, vp, dpr] of [
  ["1080p", { width: 1920, height: 1080 }, 1],
  ["telephone-densite2", { width: 915, height: 412 }, 2]
]) {
  const gg = geo(vp);
  const { ctx, p } = await ouvrir(save("guilis", 784, 232), vp, dpr, nom);
  await tap(p, gg.bx, gg.by);
  const img = await shot(p, `sac-${nom}`);
  const creme = bouton(img, dpr, gg, CREME);
  const nuit = compte(img, dpr, BLEU_NUIT, gg.px, gg.py, gg.px + gg.pw, gg.py + gg.ph);
  verifie(`${nom} : bouton et panneau pixel art`, creme > 300 && nuit > 20000, `${creme} crème, ${nuit} bleu nuit`);
  await tap(p, gg.px + (gg.pw * 5) / 6, gg.py + 18);
  await shot(p, `sac-${nom}-quetes`);
  await ctx.close();
}

// 7. Pire cas de l'onglet Quêtes : trois quêtes finies + Luxembourg à l'étape 5
// (avec la flèche) — la dernière ligne ne doit pas toucher le rappel « toucher
// [sac] pour fermer » (bande de 25 px CSS en bas du panneau).
{
  const worst = save("guilis", 784, 232, {
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 }
    }
  });
  const { ctx, p } = await ouvrir(worst, VP, DPR, "quetes-pire-cas");
  await tap(p, g.bx, g.by);
  await tap(p, g.px + (g.pw * 5) / 6, g.py + 18);
  const img = await shot(p, "sac-quetes-pire-cas");
  // Texte or de la flèche (« Direction : DLR ? ») : doit rester au-dessus de la bande du rappel
  const orBande = compte(img, DPR, "ffd76a", g.px + 20, g.py + g.ph - 24, g.px + g.pw - 20, g.py + g.ph - 8);
  const orListe = compte(img, DPR, "ffd76a", g.px + 20, g.py + 200, g.px + g.pw - 20, g.py + g.ph - 26);
  verifie("Quêtes, pire cas : ligne de la flèche présente au-dessus du rappel", orListe > 100, `${orListe} px or`);
  verifie("Quêtes, pire cas : rien d'or dans la bande du rappel de fermeture", orBande === 0, `${orBande} px or`);
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
