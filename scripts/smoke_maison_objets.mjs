// Test de fumée des six objets légendaires installables dans la maison de
// chatChoux et Choupisson (src/game/world/MaisonObjets.ts, Game.ts::tapMaisonObjet).
//
// Partie 1 (Node, vrai code du jeu bundlé avec esbuild) :
//   - six emplacements, un par objet, chacun dans la bonne pièce, sur une case
//     DÉJÀ solide (poser un objet ne change aucune collision) ;
//   - SAVE_VERSION 14 ; migration v12 -> v14 (v13 = objets posés, v14 = commerces) (progression intacte, aucun objet
//     posé) ; sanitizer : identifiants inconnus et doublons écartés, un objet
//     posé n'est jamais aussi dans le Sac ;
//   - répliques : une par objet, <= 120 caractères.
// Partie 2 (Chromium, émulation tactile 915×412, densité 2,625), par de vrais
//   taps (aucune écriture directe dans le jeu) :
//   - silhouette + « ? » à chaque emplacement tant que l'objet n'est pas posé ;
//   - tap avec l'objet dans le Sac : fondu (pas posé avant le milieu du fondu,
//     un second tap pendant le fondu est ignoré), puis posé, quitté le Sac,
//     « ? » disparu, sauvegarde v13 ;
//   - tap sur le « ? » (et non sur la silhouette) pose aussi l'objet ;
//   - tap sur l'objet posé : sa réplique ; rechargement : toujours posé ;
//   - sans l'objet dans le Sac : rien ne se pose, simple bandeau ;
//   - départ d'une sauvegarde v12 réelle : migrée, sac intact ;
//   - aucune erreur console ni réseau.
//
// Recette (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v poulpette_maison_nm:/app/node_modules -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_maison_objets.mjs"
import { chromium } from "playwright-core";
import { build } from "esbuild";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";

const T = 32;
const R = 12; // Player.radius
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const SC = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
const URL_JEU = process.env.GAME_URL || "http://127.0.0.1:4173/";
mkdirSync(OUT, { recursive: true });

const erreurs = [];
let echecs = 0;
let nOk = 0;
function verifie(nom, ok, detail = "") {
  if (typeof nom !== "string") throw new Error("verifie : le nom doit être une chaîne (arguments inversés ?)");
  if (ok) nOk++;
  else echecs++;
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
}

// --- Vraies classes du jeu, bundlées pour Node -----------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "maison-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { MAISON_OBJETS, MAISON_OBJET_IDS } from ${src("world/MaisonObjets.ts")};
export { SalonMoselleInterior, JardinMoselleInterior, ChambreCoupleInterior, BureauMoselleInterior } from ${src("world/MoselleInterieurs.ts")};
export { Soller } from ${src("world/Soller.ts")};
export { SaveManager, SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { SOLID_TILES } from ${src("constants.ts")};
export { ITEMS } from ${src("items.ts")};
export { MAISON_OBJET_REPLIQUES, MAISON_OBJET_MANQUANT, MAISON_OBJET_POSE } from ${src("text/moselle.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);

const CARTES = {
  salonMoselle: new M.SalonMoselleInterior(),
  jardinMoselle: new M.JardinMoselleInterior(),
  chambreCouple: new M.ChambreCoupleInterior(),
  bureauMoselle: new M.BureauMoselleInterior()
};
const IDS = ["dst_math", "terrine", "paella_poulet", "veste_choupisson", "pc_minecraft", "plant_tomate_cerise"];
const PIECE_ATTENDUE = {
  dst_math: "chambreCouple",
  terrine: "salonMoselle",
  paella_poulet: "salonMoselle",
  veste_choupisson: "salonMoselle",
  pc_minecraft: "bureauMoselle",
  plant_tomate_cerise: "jardinMoselle"
};

// 1a. Emplacements
{
  verifie("six objets posables, un par objet légendaire", M.MAISON_OBJETS.length === 6 && IDS.every((id) => M.MAISON_OBJETS.some((o) => o.id === id)));
  for (const o of M.MAISON_OBJETS) {
    verifie(`${o.id} : pièce « ${PIECE_ATTENDUE[o.id]} »`, o.map === PIECE_ATTENDUE[o.id], o.map);
    const m = CARTES[o.map];
    const tx = Math.floor(o.x / T), ty = Math.floor(o.y / T);
    verifie(`${o.id} : dans la carte et sur une case déjà solide (aucune collision modifiée)`, !!m && tx >= 0 && ty >= 0 && tx < m.width && ty < m.height && M.SOLID_TILES.has(m.get(tx, ty)), `case ${tx},${ty}`);
  }
  const bureau = CARTES.bureauMoselle;
  const pc = M.MAISON_OBJETS.find((o) => o.id === "pc_minecraft");
  verifie("pc_minecraft : posé sur le PC portable gris du bureau", Math.hypot(pc.x - bureau.laptop.x, pc.y - bureau.laptop.y) < 1);
}

// 1b. Répliques
{
  for (const id of IDS) {
    const l = M.MAISON_OBJET_REPLIQUES[id];
    verifie(`${id} : une réplique, <= 120 caractères`, Array.isArray(l) && l.length >= 1 && l.every((s) => s.length > 0 && s.length <= 120), l?.map((s) => s.length).join(","));
  }
  verifie("bandeaux : <= 120 caractères", M.MAISON_OBJET_MANQUANT.length <= 120 && M.MAISON_OBJET_POSE.length <= 120);
}

// 1c. Sauvegarde v12 -> v13
const stock = new Map();
globalThis.localStorage = {
  getItem: (k) => (stock.has(k) ? stock.get(k) : null),
  setItem: (k, v) => stock.set(k, String(v)),
  removeItem: (k) => stock.delete(k)
};
const QUETES = {
  welcome: { stage: "done", kills: 3, shells: 3 },
  voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
  capNormandie: { stage: "active", step: 4 },
  capLuxembourg: { stage: "active", step: 5 },
  capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
  capAudun: { stage: "done", step: 4 },
  capMajorque: { stage: "done", step: 5 },
  capMoselle: { stage: "done", step: 2 }
};
const INV_TOUT = { dst_math: 1, terrine: 1, veste_choupisson: 1, cle_appartement: 1, cle_airbnb: 1, pc_minecraft: 1, plant_tomate_cerise: 1, paella_poulet: 1, cle_boite_aux_lettres: 1, lettre_hotel_soller: 1 };
function sauvegarde(over = {}) {
  return {
    version: 13,
    currentMap: "salonMoselle",
    player: { x: 400, y: 440, hp: 20, level: 5, xp: 200 },
    inventory: { ...INV_TOUT },
    house: { level: 1 },
    quests: QUETES,
    maisonObjets: [],
    nodesTaken: { "guilis:huitre:0": 1000 },
    spawnsKilled: { "soller:2": 2000 },
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "proprietaire", "bebe_poulpette"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "map:moselle", "map:salonMoselle", "map:jardinMoselle", "map:chambreCouple", "map:bureauMoselle", "map:audun", "audun_arrivee", "map:soller", "soller_arrivee", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival"]
    },
    settings: { sound: false, vibration: false },
    savedAt: "2026-01-01T00:00:00.000Z",
    ...over
  };
}
{
  const sm = new M.SaveManager();
  verifie("SAVE_VERSION vaut 14", M.SAVE_VERSION === 14);
  const v12 = sauvegarde({ version: 12 });
  delete v12.maisonObjets;
  stock.set("poulpette_save", JSON.stringify(v12));
  const s = sm.load();
  verifie(
    "migration v12 -> v14 : aucun objet posé, progression intacte (niveau, XP, sac, quêtes, position)",
    s?.version === 14 && Array.isArray(s.maisonObjets) && s.maisonObjets.length === 0 && s.player.level === 5 && s.player.xp === 200 && s.inventory.terrine === 1 && s.inventory.paella_poulet === 1 && s.quests.capMoselle.step === 2 && s.currentMap === "salonMoselle" && s.spawnsKilled["soller:2"] === 2000,
    JSON.stringify(s?.maisonObjets)
  );
  stock.set("poulpette_save", JSON.stringify(sauvegarde({ maisonObjets: ["dst_math", "bidon", "dst_math", "terrine", 7, "cle_airbnb"] })));
  const t = sm.load();
  verifie("sanitizer : inconnus, non posables et doublons écartés", JSON.stringify(t?.maisonObjets) === JSON.stringify(["dst_math", "terrine"]), JSON.stringify(t?.maisonObjets));
  verifie("sanitizer : un objet posé n'est plus dans le Sac, les autres y restent", t?.inventory.dst_math === undefined && t?.inventory.terrine === undefined && t?.inventory.paella_poulet === 1 && t?.inventory.cle_airbnb === 1);
  stock.set("poulpette_save", JSON.stringify(sauvegarde({ maisonObjets: "n'importe quoi" })));
  verifie("sanitizer : champ illisible -> aucun objet posé", sm.load()?.maisonObjets.length === 0);
  stock.set("poulpette_save", JSON.stringify(sauvegarde({ version: 15 })));
  verifie("sauvegarde plus récente (v15) : non chargée et sauvée de côté", sm.load() === null && stock.has("poulpette_save_backup_v15"));
}

if (process.env.PARTIE1_SEULE) {
  console.log(`\n${nOk} OK, ${echecs} ECHEC (partie 1 seule)`);
  process.exit(echecs > 0 ? 1 : 0);
}
console.log("--- Partie 2 : jeu dans Chromium (émulation téléphone) ---");

// --- Chromium ------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
let p;
let ctxCourant;
const DEBUG_FIGE = { god: true, freezeMonsters: true, overlay: true };
async function ouvre(save) {
  ctxCourant = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctxCourant.addInitScript(
    ([sv, dbg]) => {
      if (!localStorage.getItem("poulpette_save") && sv) localStorage.setItem("poulpette_save", JSON.stringify(sv));
      if (!localStorage.getItem("poulpette_debug")) localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
      window.__seen = new Set();
      window.__q = new Map(); // « ? » dessinés : x arrondi -> instant du dernier dessin
      const ft = CanvasRenderingContext2D.prototype.fillText;
      CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
        if (typeof t === "string") {
          if (t === "?") window.__q.set(Math.round(x), performance.now());
          window.__seen.add(t);
          if (t.includes("toucher pour continuer")) window.__dlgAt = performance.now();
          const m = / · (\w+) · tuile (-?\d+),(-?\d+) \((\w+)\) · (-?\d+),(-?\d+) ·/.exec(t);
          if (m) window.__st = { map: m[1], tx: +m[2], ty: +m[3], tile: m[4], x: +m[5], y: +m[6], at: performance.now() };
        }
        return ft.call(this, t, x, y, w);
      };
    },
    [save, DEBUG_FIGE]
  );
  p = await ctxCourant.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
  await p.goto(URL_JEU, { waitUntil: "networkidle" });
  await p.waitForTimeout(1500);
}
const pause = (ms) => p.waitForTimeout(ms);
const etat = () => p.evaluate(() => window.__st);
const lireSave = () => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
const dialogueOuvert = () => p.evaluate(() => performance.now() - (window.__dlgAt || -1e9) < 220);
const texteVu = (f) => p.evaluate((x) => [...window.__seen].some((s) => s.includes(x)), f);
const oublie = () => p.evaluate(() => window.__seen.clear());
/** Abscisses (arrondies) des « ? » dessinés à l'instant. */
const interrogations = () => p.evaluate(() => [...window.__q].filter(([, t]) => performance.now() - t < 250).map(([x]) => x).sort((a, c) => a - c));
async function fermeDialogue(max = 8) {
  for (let i = 0; i < max; i++) {
    if (!(await dialogueOuvert())) return;
    await p.mouse.click(450, 90);
    await pause(260);
  }
}
/** Position écran d'un point du monde (mêmes formules que Game.updateCamera). */
function ecran(carte, st, wx, wy) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const worldW = carte.width * T, worldH = carte.height * T;
  const cx = worldW < viewW ? (worldW - viewW) / 2 : Math.max(0, Math.min(st.x - viewW / 2, worldW - viewW));
  const cy = worldH < viewH ? (worldH - viewH) / 2 : Math.max(0, Math.min(st.y - viewH / 2, worldH - viewH));
  return { x: (wx - cx) * SC, y: (wy - cy) * SC };
}
async function tape(carte, wx, wy) {
  const s = await etat();
  const pt = ecran(carte, s, wx, wy);
  await p.mouse.click(pt.x, pt.y);
}
/** Case libre la plus proche (à 1 à 2 tuiles) de l'emplacement, pour y poser Poulpette. */
function departPres(o) {
  const m = CARTES[o.map];
  let meilleur = null;
  for (let ty = 1; ty < m.height - 1; ty++) {
    for (let tx = 1; tx < m.width - 1; tx++) {
      const x = (tx + 0.5) * T, y = (ty + 0.5) * T;
      if (m.collides(x, y, R + 2)) continue;
      const d = Math.hypot(x - o.x, y - o.y);
      if (d < 40 || d > 80) continue;
      if (!meilleur || d < meilleur.d) meilleur = { x, y, d };
    }
  }
  return meilleur;
}
const objet = (id) => M.MAISON_OBJETS.find((o) => o.id === id);

// ============================================================================
// A. Salon, depuis une vraie sauvegarde v12 (migration au chargement)
// ============================================================================
{
  const o = objet("veste_choupisson");
  const d = departPres(o);
  const v12 = sauvegarde({ version: 12, player: { x: d.x, y: d.y, hp: 20, level: 5, xp: 200 } });
  delete v12.maisonObjets;
  await ouvre(v12);
  const salon = CARTES.salonMoselle;
  const s0 = await etat();
  verifie("A. la sauvegarde v12 charge le salon", s0?.map === "salonMoselle", JSON.stringify(s0));
  const xs = await interrogations();
  const attendu = M.MAISON_OBJETS.filter((x) => x.map === "salonMoselle").map((x) => Math.round(x.x)).sort((a, c) => a - c);
  verifie("A. trois silhouettes (« ? ») dans le salon : paëlla, terrine, veste", JSON.stringify(xs) === JSON.stringify(attendu), `vus ${JSON.stringify(xs)} / attendus ${JSON.stringify(attendu)}`);
  await p.screenshot({ path: `${OUT}/maison_objets_salon_avant.png` });

  // Tap sur la silhouette de la veste : fondu, puis posé
  await tape(salon, o.x, o.y);
  await pause(180);
  let sv = await lireSave();
  verifie("A. pendant le fondu, l'objet n'est pas encore posé (le fondu commence avant la pose)", !(sv.maisonObjets ?? []).includes("veste_choupisson"));
  // Un second tap pendant le fondu (sur la terrine) est ignoré : jamais deux fondus
  const t = objet("terrine");
  await tape(salon, t.x, t.y);
  await pause(1500);
  sv = await lireSave();
  verifie("A. après le fondu : la veste est posée et a quitté le Sac", sv.version === 14 && sv.maisonObjets.includes("veste_choupisson") && sv.inventory.veste_choupisson === undefined, JSON.stringify(sv.maisonObjets));
  verifie("A. le tap pendant le fondu a été ignoré (terrine pas posée, encore dans le Sac)", !sv.maisonObjets.includes("terrine") && sv.inventory.terrine === 1);
  verifie("A. migration : le reste du Sac et la progression sont intacts", sv.inventory.dst_math === 1 && sv.inventory.paella_poulet === 1 && sv.inventory.pc_minecraft === 1 && sv.inventory.cle_appartement === 1 && sv.quests.capMoselle.step === 2 && sv.player.level === 5 && sv.spawnsKilled["soller:2"] === 2000);
  verifie("A. bandeau de pose affiché", await texteVu(M.MAISON_OBJET_POSE));
  let xs2 = await interrogations();
  verifie("A. la silhouette de la veste a disparu (2 « ? » restent)", xs2.length === 2 && !xs2.includes(Math.round(o.x)), JSON.stringify(xs2));
  await p.screenshot({ path: `${OUT}/maison_objets_salon_apres.png` });

  // Tap sur l'objet posé : sa réplique
  await oublie();
  await tape(salon, o.x, o.y);
  await pause(450);
  verifie("A. tap sur la veste posée : sa réplique", await texteVu(M.MAISON_OBJET_REPLIQUES.veste_choupisson[0].slice(0, 14)));
  verifie("A. la boîte de dialogue porte le nom de l'objet", await texteVu(M.ITEMS.veste_choupisson.name));
  await fermeDialogue();

  // Rechargement : toujours posé, jamais dans le Sac
  await p.reload({ waitUntil: "networkidle" });
  await pause(1500);
  sv = await lireSave();
  xs2 = await interrogations();
  verifie("A. après rechargement : veste toujours posée, pas dans le Sac", sv.maisonObjets.includes("veste_choupisson") && sv.inventory.veste_choupisson === undefined);
  verifie("A. après rechargement : toujours 2 silhouettes", xs2.length === 2 && !xs2.includes(Math.round(o.x)), JSON.stringify(xs2));
  await ctxCourant.close();
}

// ============================================================================
// B. Sans l'objet dans le Sac : rien ne se pose, simple bandeau
// ============================================================================
{
  const o = objet("terrine");
  const d = departPres(o);
  const inv = { ...INV_TOUT };
  delete inv.terrine;
  await ouvre(sauvegarde({ inventory: inv, player: { x: d.x, y: d.y, hp: 20, level: 5, xp: 200 } }));
  await tape(CARTES.salonMoselle, o.x, o.y);
  await pause(1500);
  const sv = await lireSave();
  verifie("B. sans la terrine : rien n'est posé", (sv.maisonObjets ?? []).length === 0 && sv.inventory.paella_poulet === 1);
  verifie("B. bandeau « il manque quelque chose »", await texteVu(M.MAISON_OBJET_MANQUANT));
  verifie("B. la silhouette reste, aucun dialogue ouvert", (await interrogations()).includes(Math.round(o.x)) && !(await dialogueOuvert()));
  await ctxCourant.close();
}

// ============================================================================
// C. Les six objets, un par un, dans leur pièce (tap sur la silhouette ou sur le « ? »)
// ============================================================================
let i = 0;
for (const id of IDS) {
  const o = objet(id);
  const carte = CARTES[o.map];
  const d = departPres(o);
  verifie(`C. ${id} : case de départ libre trouvée près de l'emplacement`, !!d);
  if (!d) continue;
  await ouvre(sauvegarde({ currentMap: o.map, player: { x: d.x, y: d.y, hp: 20, level: 5, xp: 200 } }));
  const s0 = await etat();
  verifie(`C. ${id} : Poulpette est dans « ${o.map} »`, s0?.map === o.map, JSON.stringify(s0));
  verifie(`C. ${id} : silhouette (« ? ») visible`, (await interrogations()).includes(Math.round(o.x)));
  await p.screenshot({ path: `${OUT}/maison_objets_${id}_avant.png` });
  // Un objet sur deux : on tape le « ? » plutôt que la silhouette
  const surInterro = i++ % 2 === 1;
  await tape(carte, o.x, surInterro ? o.y + o.qy : o.y);
  await pause(1500);
  let sv = await lireSave();
  verifie(`C. ${id} (${surInterro ? "tap sur le « ? »" : "tap sur la silhouette"}) : posé, hors du Sac`, sv.maisonObjets.includes(id) && sv.inventory[id] === undefined, JSON.stringify(sv.maisonObjets));
  verifie(`C. ${id} : seul cet objet a été posé, les cinq autres sont dans le Sac`, sv.maisonObjets.length === 1 && IDS.filter((x) => x !== id).every((x) => sv.inventory[x] === 1));
  verifie(`C. ${id} : plus de « ? » à son emplacement`, !(await interrogations()).includes(Math.round(o.x)));
  await p.screenshot({ path: `${OUT}/maison_objets_${id}_apres.png` });
  await oublie();
  await tape(carte, o.x, o.y);
  await pause(450);
  verifie(`C. ${id} : tap sur l'objet posé -> sa réplique`, await texteVu(M.MAISON_OBJET_REPLIQUES[id][0].slice(0, 14)));
  await fermeDialogue();
  sv = await lireSave();
  verifie(`C. ${id} : la réplique ne change rien à la sauvegarde`, sv.maisonObjets.length === 1 && sv.inventory[id] === undefined);
  await ctxCourant.close();
}

// ============================================================================
// D. Tous posés : aucun « ? », Sac vidé de ces six objets, autres objets intacts
// ============================================================================
{
  const inv = { ...INV_TOUT };
  for (const id of IDS) delete inv[id];
  const d = departPres(objet("veste_choupisson"));
  await ouvre(sauvegarde({ inventory: inv, maisonObjets: [...IDS], player: { x: d.x, y: d.y, hp: 20, level: 5, xp: 200 } }));
  verifie("D. tout posé : aucune silhouette dans le salon", (await interrogations()).length === 0);
  // La quête de la Moselle (fin déjà vue) reste intacte : répliques de boucle à l'étape 2
  const sv = await lireSave();
  verifie("D. quête « Cap sur la Moselle » inchangée (terminée, étape 2) et six objets posés conservés", sv.quests.capMoselle.step === 2 && sv.quests.capMoselle.stage === "done" && sv.maisonObjets.length === 6);
  await ctxCourant.close();
}

// ============================================================================
// E. Paëlla posée : l'Hôtel de Port de Sóller reste ouvert (au rechargement)
// ============================================================================
{
  const soller = new M.Soller();
  const hotel = soller.buildings.find((x) => x.door === "hotel");
  const pied = { x: hotel.outsideSpawn.x, y: hotel.outsideSpawn.y };
  verifie("E. Sóller : case sous la porte de l'Hôtel libre", !soller.collides(pied.x, pied.y, R));
  async function pousseVersLaPorte() {
    await p.mouse.move(140, 300);
    await p.mouse.down();
    await p.mouse.move(140, 270, { steps: 6 });
    await pause(1600);
    await p.mouse.up();
    await pause(500);
  }
  const base = { currentMap: "soller", player: { x: pied.x, y: pied.y, hp: 20, level: 5, xp: 200 } };
  // Contrôle : sans paëlla (ni Sac ni posée), la porte reste fermée
  const sansPaella = { ...INV_TOUT };
  delete sansPaella.paella_poulet;
  await ouvre(sauvegarde({ ...base, inventory: sansPaella }));
  await pousseVersLaPorte();
  verifie("E. sans paëlla : la porte de l'Hôtel reste fermée (contrôle)", (await etat())?.map === "soller", JSON.stringify(await etat()));
  await ctxCourant.close();
  // Paëlla posée dans la maison (hors du Sac), puis rechargement : la porte s'ouvre
  await ouvre(sauvegarde({ ...base, inventory: sansPaella, maisonObjets: ["paella_poulet"] }));
  await p.reload({ waitUntil: "networkidle" });
  await pause(1500);
  await pousseVersLaPorte();
  verifie("E. paëlla posée + rechargement : la porte de l'Hôtel s'ouvre (Poulpette entre)", (await etat())?.map === "hotelSoller", JSON.stringify(await etat()));
  await ctxCourant.close();
}
verifie("aucune erreur console ni réseau", erreurs.length === 0, erreurs.join(" | "));
await b.close();
console.log(`\n${nOk} OK, ${echecs} ECHEC`);
process.exit(echecs > 0 ? 1 : 0);
