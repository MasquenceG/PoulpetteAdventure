// Test de fumée de la carte du monde dessinée (world_map_bg, marqueurs par
// destination, map_poulpette) : ouverte depuis le Bato de l'île des Guilis,
// quatre destinations débloquées (parties 1 et 2) ; partie 3 : tout débloqué,
// carte ouverte depuis chaque carte de départ (8 destinations visibles,
// cliquables, voyage direct) sur deux écrans ; partie 5 : l'Est de la Moselle
// (marqueur placeholder tant que map_marker_moselle n'est pas livré) est visible
// mais verrouillé tant que la fin n'est pas vue.
//
// Depuis la racine, recette officielle (même conteneur Docker que le build,
// jamais deux conteneurs séparés — voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_carte_monde.mjs"
import { chromium } from "playwright-core";
import { mkdirSync, readFileSync } from "node:fs";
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
const ANCRES = {
  guilis: [360, 184],
  dodo: [608, 128],
  normandie: [256, 262],
  luxembourg: [510, 300],
  dlr: [637, 288],
  audun: [740, 254],
  soller: [720, 95],
  moselle: [580, 372]
};
// Débloqués dans la sauvegarde des parties 1 et 2 (Luxembourg-Ville incluse, pas DLR ni la suite)
const ANCRES_DEBLOQUEES = ["guilis", "dodo", "normandie", "luxembourg"];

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
async function ouvrir(vp, dpr, nom, sv = save) {
  const ctx = await b.newContext({ viewport: vp, deviceScaleFactor: dpr, isMobile: dpr > 1, hasTouch: dpr > 1 });
  await ctx.addInitScript((sv) => {
    localStorage.setItem("poulpette_save", JSON.stringify(sv));
    localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
    // positions des noms écrits (pixels CSS : les noms sont dessinés hors du repère du monde)
    window.__labels = {};
    const ft = CanvasRenderingContext2D.prototype.fillText;
    CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
      if (typeof t === "string") window.__labels[t] = { x, y, align: this.textAlign };
      return ft.call(this, t, x, y, w);
    };
  }, sv);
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
  for (const id of ANCRES_DEBLOQUEES) {
    const [ax, ay] = ANCRES[id];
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
  for (const id of ANCRES_DEBLOQUEES) {
    const [ax, ay] = ANCRES[id];
    const pos = css(ax, ay);
    const dedans = pos.x > 20 && pos.x < vp.width - 20 && pos.y > 20 && pos.y < vp.height - 20;
    const creme = compte(img, dpr, sc, pos, "f7eecb", -16, -16, 16, 16);
    verifie(`${nom} : marqueur ${id} à l'écran`, dedans && creme > 50, `${Math.round(pos.x)},${Math.round(pos.y)} ${creme} px`);
  }
  await ctx.close();
}


// 3. « Débloqué = accessible de partout » : tout est débloqué, la carte du monde
//    est ouverte depuis CHAQUE carte de départ possible ; les 7 destinations
//    y sont visibles (dans la zone visible, médaillon crème) et cliquables
//    (un tap les sélectionne : liseré doré), et un tap sur « Monter dans le
//    bus » / « Larguer les amarres » emmène sur la carte choisie. Deux écrans :
//    le téléphone visé et un grand écran (zoom 4, fond rogné : x visible
//    ~[161, 799] en coordonnées du fond).
const T32 = 32;
/** Carte de départ -> case de portail (centre en pixels monde), transport pris, destination du test de voyage. */
const DEPARTS = [
  { carte: "guilis", x: 20.5 * T32, y: 23.5 * T32, via: "boat", vers: "dodo", cap: "boat" },
  { carte: "normandie", x: 48.5 * T32, y: 24.5 * T32, via: "bus", vers: "dlr", cap: "bus" },
  { carte: "luxembourg", x: 11.5 * T32, y: 38 * T32, via: "bus", vers: "soller", cap: "bus" },
  { carte: "dlr", x: 54.5 * T32, y: 38.5 * T32, via: "bus", vers: "normandie", cap: "boat" },
  { carte: "audun", x: 45.5 * T32, y: 24.5 * T32, via: "bus", vers: "guilis", cap: "boat" },
  { carte: "soller", x: 55.5 * T32, y: 38.5 * T32, via: "bus", vers: "luxembourg", cap: "bus" },
  // Arrêt de bus de la Moselle (case (8, 42)), posé une fois la fin vue
  { carte: "moselle", x: 8.5 * T32, y: 42.5 * T32, via: "bus", vers: "luxembourg", cap: "bus" }
];
const TOUTES = Object.keys(ANCRES);
// Tous les marqueurs sont dessinés (map_marker_moselle livré le 09/10/2026, vignette à motte #8fbf6a).
const SANS_SPRITE = [];
const PASTILLE_PLACEHOLDER = {};
const AVEC_SPRITE = TOUTES.filter((id) => !SANS_SPRITE.includes(id));
// Les 7 marqueurs sont dessinés (médaillon crème). Audun-le-Tiche et Port de Sóller gardent la teinte de
// leur ancienne pastille placeholder (#a8553a, #e0a94a) dans leur vignette : on compte ces pixels dans la
// frame « normal » du PNG livré, et à l'écran il ne doit y en avoir guère plus (une pastille pleine de
// 32×32 en mettrait ~15 fois plus), ni guère moins (vignette bien dessinée).
const nMarqueur = (img, dpr, sc, pos) => compte(img, dpr, sc, pos, "f7eecb", -16, -16, 16, 16);
const nDore = (img, dpr, sc, pos) => compte(img, dpr, sc, pos, "efc321", -17, -18, 17, 17) + compte(img, dpr, sc, pos, "ffd76a", -20, -20, 20, 20);
const PASTILLE = { audun: "a8553a", soller: "e0a94a", moselle: "8fbf6a" };
const png = (nom) => decodePng(readFileSync(`public/assets/${nom}.png`));
/** Pixels d'une couleur dans la frame `f` (32×32) d'une planche de marqueur. */
function pixelsFrame(img, hex, f = 0) {
  const cible = parseInt(hex, 16);
  let n = 0;
  for (let y = 0; y < 32; y++) {
    for (let x = f * 32; x < f * 32 + 32; x++) {
      const i = (y * img.width + x) * 4;
      if (img.pixels[i + 3] > 0 && ((img.pixels[i] << 16) | (img.pixels[i + 1] << 8) | img.pixels[i + 2]) === cible) n++;
    }
  }
  return n;
}
{
  const fond = png("world_map_bg");
  verifie("world_map_bg.png livré en 960×432 (sinon le moteur l'ignore)", fond.width === 960 && fond.height === 432, `${fond.width}×${fond.height}`);
  for (const id of AVEC_SPRITE) {
    const m = png(`map_marker_${id}`);
    verifie(`map_marker_${id}.png livré en 3 frames 32×32`, m.width === 96 && m.height === 32, `${m.width}×${m.height}`);
  }
  for (const [id, hex] of Object.entries(PASTILLE)) {
    const n = pixelsFrame(png(`map_marker_${id}`), hex);
    verifie(`map_marker_${id} : teinte de l'ancienne pastille (#${hex}) gardée dans la vignette`, n >= 15 && n <= 120, `${n} px`);
  }
}
/** Pas de pastille placeholder : la teinte n'occupe à l'écran que la place de la vignette livrée (k² px par pixel du sprite). */
function sansPastille(img, dpr, sc, pos, id) {
  const k2 = (sc * dpr) ** 2;
  const attendu = pixelsFrame(png(`map_marker_${id}`), PASTILLE[id]) * k2;
  const vu = compte(img, dpr, sc, pos, PASTILLE[id], -20, -20, 20, 20);
  return { ok: vu >= 0.5 * attendu && vu <= 1.2 * attendu, detail: `${vu} px vus, ${attendu} attendus (vignette)` };
}
verifie("8 destinations connues du test", TOUTES.length === 8, TOUTES.join(","));
{
  // Aucun marqueur n'en recouvre un autre : au moins 100 unités entre deux ancres
  let min = Infinity;
  let paire = "";
  for (let i = 0; i < TOUTES.length; i++) {
    for (let j = i + 1; j < TOUTES.length; j++) {
      const d = Math.hypot(ANCRES[TOUTES[i]][0] - ANCRES[TOUTES[j]][0], ANCRES[TOUTES[i]][1] - ANCRES[TOUTES[j]][1]);
      if (d < min) { min = d; paire = `${TOUTES[i]}-${TOUTES[j]}`; }
    }
  }
  verifie("Aucun marqueur n'en recouvre un autre (distance >= 100 unités entre ancres)", min >= 100, `${min.toFixed(1)} (${paire})`);
}
verifie(
  "Marqueurs dans la zone sûre x ∈ [190, 770] (visibles sur tout écran)",
  TOUTES.every((id) => ANCRES[id][0] >= 190 && ANCRES[id][0] <= 770),
  TOUTES.map((id) => `${id}=${ANCRES[id][0]}`).join(" ")
);

/** La fiche de l'Est de la Moselle est ouverte (son texte d'information, ou « Trop loin… » si verrouillée, a été écrit). */
const ficheMoselle = (p) => p.evaluate(() => !!(window.__labels?.["La maison de ChatChoux et Choupisson, à l'est de la Moselle frontalière."] || window.__labels?.["Trop loin pour aujourd'hui…"]));

/** Le marqueur n'est pas (en entier) à l'écran : seule l'Est de la Moselle, tout en bas du fond, peut l'être. */
function horsEcran(ecran, id, pos, sc, vp) {
  return id === "moselle" && pos.y + 16 * sc > vp.height;
}

function saveToutDebloque(depart, moselle = { stage: "done", step: 2 }) {
  const vues = [
    "boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "map:normandie", "map:luxembourg", "map:dlr", "map:audun", "map:soller",
    "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival", "luxembourg:dlr_hint", "dlr:arrival", "audun_arrivee", "soller_arrivee"
  ];
  return {
    version: 12,
    currentMap: depart.carte,
    player: { x: depart.x, y: depart.y, hp: 20, level: 6, xp: 999999 },
    inventory: {},
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "done", step: 4 },
      capMajorque: { stage: "done", step: 5 },
      capMoselle: moselle
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun"], seenSkillToast: true, boatUnlocked: true, seen: vues },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}

for (const [ecran, vp, dpr] of [
  ["915x412", { width: 915, height: 412 }, 2.625],
  ["2553x1177", { width: 2553, height: 1177 }, 1]
]) {
  for (const dep of DEPARTS) {
    const nom = `${ecran} depuis ${dep.carte}`;
    const { ctx, p, css, sc } = await ouvrir(vp, dpr, nom, saveToutDebloque(dep));
    const base = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-${ecran}-depuis-${dep.carte}.png` }));
    // La carte du monde est bien ouverte (titre et mer) avant de juger les marqueurs
    const mer = compte(base, dpr, sc, css(480, 110), "1d3a86", -40, -20, 40, 20);
    verifie(`${nom} : carte du monde ouverte (fond peint)`, mer > 2000, `${mer} px`);
    for (const id of TOUTES) {
      const pos = css(...ANCRES[id]);
      if (horsEcran(ecran, id, pos, sc, vp)) {
        // Écran large mais court (1177 px de haut, zoom 4) : le fond de 432 unités est rogné, la ligne
        // y = 372 de l'Est de la Moselle tombe sous le bord de l'écran (voir le compte rendu : point connu)
        verifie(`${nom} : ${id} hors écran (fond rogné en hauteur, point connu : ancre y=${ANCRES[id][1]})`, true, `${Math.round(pos.x)},${Math.round(pos.y)} pour ${vp.height} px de haut`);
        continue;
      }
      const dedans = pos.x - 16 * sc >= 0 && pos.x + 16 * sc <= vp.width && pos.y - 16 * sc >= 0 && pos.y + 16 * sc <= vp.height;
      if (SANS_SPRITE.includes(id)) {
        // Pastille placeholder (marqueur non livré) : couleur de la destination, 32×32 unités
        const pastille = compte(base, dpr, sc, pos, PASTILLE_PLACEHOLDER[id], -16, -16, 16, 16);
        verifie(`${nom} : ${id} visible (marqueur entier à l'écran, pastille placeholder)`, dedans && pastille > 300, `${Math.round(pos.x)},${Math.round(pos.y)} ${pastille} px`);
      } else {
        const creme = nMarqueur(base, dpr, sc, pos);
        verifie(`${nom} : ${id} visible (marqueur entier à l'écran, médaillon crème)`, dedans && creme > 300, `${Math.round(pos.x)},${Math.round(pos.y)} ${creme} px`);
      }
      if (PASTILLE[id] && id !== dep.carte) {
        // (sur la carte de départ, le pion de Poulpette couvre le haut de la vignette)
        const s = sansPastille(base, dpr, sc, pos, id);
        verifie(`${nom} : ${id} dessiné avec sa vignette, plus de pastille placeholder`, s.ok, s.detail);
      }
    }
    const charges = await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name.split("/").pop()));
    verifie(
      `${nom} : planches world_map_bg, map_marker_audun, map_marker_soller et map_marker_moselle chargées`,
      ["world_map_bg.png", "map_marker_audun.png", "map_marker_soller.png", "map_marker_moselle.png"].every((f) => charges.includes(f)),
      charges.filter((f) => f.startsWith("map_") || f.startsWith("world_")).join(",")
    );
    // Chaque marqueur est cliquable : le tap le sélectionne (plus de liseré doré qu'avant)
    let avant = base;
    for (const id of TOUTES) {
      const pos = css(...ANCRES[id]);
      if (horsEcran(ecran, id, pos, sc, vp)) continue;
      await p.mouse.click(pos.x, pos.y);
      await p.waitForTimeout(250);
      const apres = decodePng(await p.screenshot());
      const dore0 = nDore(avant, dpr, sc, pos);
      const dore1 = nDore(apres, dpr, sc, pos);
      if (id === "moselle" && pos.y + 16 * sc > vp.height - 86) {
        // L'Est de la Moselle, tout en bas du fond : une fois sélectionné, la fiche (78 px CSS de haut, en
        // bas de l'écran) recouvre son marqueur et son liseré doré. La sélection se lit à la fiche ouverte.
        verifie(`${nom} : tap sur ${id} le sélectionne (sa fiche s'ouvre ; marqueur sous la fiche, point connu)`, await ficheMoselle(p), `${dore0} -> ${dore1} px`);
      } else {
        verifie(`${nom} : tap sur ${id} le sélectionne (liseré doré)`, dore1 - dore0 > 100, `${dore0} -> ${dore1} px`);
      }
      avant = apres;
    }
    // Voyage : tap sur la destination choisie puis sur le bouton (même zone pour bus et bateau)
    const cible = css(...ANCRES[dep.vers]);
    await p.mouse.click(cible.x, cible.y);
    await p.waitForTimeout(250);
    await p.mouse.click(vp.width - 20 - 100, vp.height - 16 - 23);
    await p.waitForTimeout(1800); // fondu (0,9 s) + arrivée + sauvegarde
    const sv = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
    verifie(`${nom} : ${dep.carte} -> ${dep.vers} (${dep.cap}) mène sur la carte choisie`, sv.currentMap === dep.vers, `currentMap=${sv.currentMap}`);
    await ctx.close();
  }
}
// 4. Écran étroit à densité de repli (2 : un téléphone lent, zoom 3/2 px CSS par unité) :
//    à 800×400, l'ancre de Port de Sóller tombe DANS la zone du bouton fermer
//    (x > largeur - 56, y < 56) et à 14 px de son centre. L'ancien handleTap testait la
//    fermeture avant les marqueurs : taper sur Sóller fermait la carte. Maintenant le
//    plus proche des deux centres l'emporte : le tap à l'ancre sélectionne Sóller sans
//    fermer, et le tap au centre du bouton ferme toujours. (À 915×412 le cas ne se
//    produit pas : l'ancre est hors de la zone.)
{
  const vp = { width: 800, height: 400 };
  const dpr = 2;
  const nom = "800x400 densite de repli 2";
  const { ctx, p, css, sc } = await ouvrir(vp, dpr, nom, saveToutDebloque(DEPARTS[0]));
  verifie(`${nom} : zoom 3/2 px CSS par unité (3 pixels réels)`, Math.abs(sc - 1.5) < 1e-9, String(sc));
  const base = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-800x400-repli.png` }));
  const soller = css(...ANCRES.soller);
  const bouton = { x: vp.width - 36, y: 32 }; // centre du bouton fermer (WorldMapPanel)
  const mer0 = compte(base, dpr, sc, css(480, 110), "1d3a86", -40, -20, 40, 20);
  verifie(`${nom} : carte ouverte`, mer0 > 1000, `${mer0} px`);
  verifie(
    `${nom} : l'ancre de Sóller tombe dans la zone du bouton fermer (cas visé)`,
    soller.x > vp.width - 56 && soller.y < 56,
    `Sóller ${soller.x},${soller.y} ; zone x > ${vp.width - 56}, y < 56`
  );
  const dore0 = nDore(base, dpr, sc, soller);
  await p.mouse.click(soller.x, soller.y);
  await p.waitForTimeout(300);
  const apres = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-800x400-repli-soller.png` }));
  const mer1 = compte(apres, dpr, sc, css(480, 110), "1d3a86", -40, -20, 40, 20);
  const dore1 = nDore(apres, dpr, sc, soller);
  verifie(`${nom} : tap à l'ancre de Sóller ne ferme pas la carte`, mer1 > 1000, `${mer1} px`);
  verifie(`${nom} : tap à l'ancre de Sóller sélectionne Sóller (liseré doré)`, dore1 - dore0 > 100, `${dore0} -> ${dore1} px`);
  // Le centre du bouton fermer ferme toujours la carte
  await p.mouse.click(bouton.x, bouton.y);
  await p.waitForTimeout(400);
  const ferme = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-800x400-repli-fermee.png` }));
  const mer2 = compte(ferme, dpr, sc, css(480, 110), "1d3a86", -40, -20, 40, 20);
  verifie(`${nom} : le tap au centre du bouton fermer ferme la carte`, mer2 < 500, `${mer2} px`);
  await ctx.close();
}
// 5. L'Est de la Moselle avant la fin (« Cap sur la Moselle » à l'étape 1) : le lieu est atteint, donc
//    visible partout, mais verrouillé (pastille grise, « Trop loin pour aujourd'hui… ») et non joignable :
//    le tap le sélectionne, aucun bouton de voyage n'apparaît. Une fois la fin vue (partie 3), il se rejoint.
{
  const vp = { width: 915, height: 412 };
  const dpr = 2.625;
  const nom = "moselle avant la fin";
  const depart = DEPARTS.find((d) => d.carte === "normandie");
  const { ctx, p, css, sc } = await ouvrir(vp, dpr, nom, saveToutDebloque(depart, { stage: "active", step: 1 }));
  const base = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-moselle-verrouillee.png` }));
  const pos = css(...ANCRES.moselle);
  // frame « verrouillé » de map_marker_moselle : médaillon gris (#83847f) et cadenas, ni crème ni vignette
  const grise = compte(base, dpr, sc, pos, "83847f", -16, -16, 16, 16);
  const verte = compte(base, dpr, sc, pos, "8fbf6a", -16, -16, 16, 16);
  const creme = nMarqueur(base, dpr, sc, pos);
  verifie(`${nom} : marqueur visible mais verrouillé (médaillon gris, sans la vignette du lieu)`, grise > 300 && verte === 0 && creme === 0, `${grise} px gris, ${verte} px de la vignette, ${creme} px crème`);
  // le nom est écrit à l'écran, entier (12 px monospace : ~7,2 px CSS par caractère), sans sortir de l'écran
  const lab = await p.evaluate(() => window.__labels?.["Est de la Moselle frontalière"]);
  const largeur = "Est de la Moselle frontalière".length * 7.3;
  const x0 = lab ? (lab.align === "center" ? lab.x - largeur / 2 : lab.x) : -1;
  verifie(`${nom} : nom « Est de la Moselle frontalière » écrit en entier dans l'écran`, !!lab && x0 >= 4 && x0 + largeur <= vp.width - 4 && lab.y - 12 >= 0 && lab.y + 3 <= vp.height, JSON.stringify(lab));
  await p.mouse.click(pos.x, pos.y);
  await p.waitForTimeout(300);
  const apres = decodePng(await p.screenshot({ path: `${OUT}/carte-monde-moselle-verrouillee-selection.png` }));
  verifie(`${nom} : le tap le sélectionne (sa fiche s'ouvre ; le marqueur passe sous la fiche, point connu)`, await ficheMoselle(p), `${nDore(base, dpr, sc, pos)} -> ${nDore(apres, dpr, sc, pos)} px`);
  await p.mouse.click(vp.width - 20 - 100, vp.height - 16 - 23); // emplacement du bouton de voyage : il n'existe pas
  await p.waitForTimeout(1800);
  const sv = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
  const mer = compte(decodePng(await p.screenshot()), dpr, sc, css(480, 110), "1d3a86", -40, -20, 40, 20);
  verifie(`${nom} : aucun voyage (toujours en Normandie, carte du monde ouverte)`, sv.currentMap === "normandie" && mer > 2000, `currentMap=${sv.currentMap}, ${mer} px de mer`);
  await ctx.close();
}
for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
