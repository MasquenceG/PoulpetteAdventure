// Test de fumée des deux commerces facultatifs : la boulangerie « O PÉTRIN
// D'AUDUN » d'Audun-le-Tiche (Boulangère, mirabelles lâchées par les Guêpes,
// Tarte aux mirabelles) et le stand « Gelats Sóller » de Port de Sóller
// (Glacier, 2 Touristes, Glace à l'orange).
//
// Partie 1 (Node, vrai code du jeu bundlé avec esbuild) :
//   - Audun : la maison (40,14)-(45,18) devient visitable (porte DoorRoom
//     (42,18), non solide, `links` vers la boulangerie), les deux autres
//     portes n'ont pas bougé, aucun monstre à moins de 8 tuiles de la porte ;
//   - boulangerie 14x9 : sortie au centre du mur sud, lien retour vers le pied
//     de la porte, Boulangère sur tuile libre et joignable ;
//   - Sóller : stand de 2 tuiles IceStand solides, hors portes/bus/spawns,
//     Glacier joignable ; SOLLER_MONSTER_SPAWNS : les 8 premiers inchangés,
//     2 Touristes ajoutés À LA FIN (indices 8 et 9), chacun libre (centre et
//     cercle de patrouille), à 8 tuiles des portes et du bus, atteignable ;
//   - objets (mirabelle empilable, tarte et glace soignent) et textes (<= 120) ;
//   - sauvegarde : SAVE_VERSION 14, migration v13 -> v14 intacte, sanitizer.
// Partie 2 (Chromium, émulation tactile 915x412, densité 2,625), par de vrais
//   taps et de vrais déplacements :
//   - sauvegarde v13 réelle migrée en v14 (progression intacte) ;
//   - la porte de la boulangerie fait entrer, la sortie ramène devant la porte ;
//   - 3 Guêpes chatouillées = 3 mirabelles (une 4e ne donne rien de plus) ;
//     remise : intro puis remise enchaînées, Tarte reçue, mirabelles retirées
//     du Sac, quête terminée, réplique de boucle ;
//   - quête acceptée avec 0 mirabelle : rappel, état conservé au rechargement ;
//   - Glacier : Touriste chassé AVANT l'acceptation non compté, puis compté ;
//     2 Touristes -> Glace à l'orange, quête terminée, réplique de boucle ;
//   - Tarte et Glace soignent depuis le Sac, la Mirabelle ne se mange pas ;
//   - onglet Quêtes : les deux entrées ;
//   - aucune erreur console ni réseau.
//
// Recette (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v poulpette_commerces_nm:/app/node_modules -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_commerces.mjs"
// PARTIE1_SEULE=1 : seulement la partie Node (sans navigateur).
import { chromium } from "playwright-core";
import { build } from "esbuild";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
const DPR = 2.625;
const VP = { width: 915, height: 412 };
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
const tmp = mkdtempSync(join(tmpdir(), "commerces-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Audun, AUDUN_MONSTER_SPAWNS } from ${src("world/Audun.ts")};
export { BoulangerieAudunInterior } from ${src("world/BoulangerieAudunInterior.ts")};
export { CarrefourInterior } from ${src("world/CarrefourInterior.ts")};
export { Soller, SOLLER_MONSTER_SPAWNS } from ${src("world/Soller.ts")};
export { Monster, MONSTER_KINDS } from ${src("entities/Monster.ts")};
export { SaveManager, SAVE_VERSION, BOULANGERIE_MIRABELLES, GLACIER_TOURISTES } from ${src("save/SaveManager.ts")};
export { Tile, SOLID_TILES, PORTAL_TILES } from ${src("constants.ts")};
export { ITEMS, addItem, STACK_MAX } from ${src("items.ts")};
export * as AudunTxt from ${src("text/audun.ts")};
export * as SollerTxt from ${src("text/soller.ts")};
export * as QuetesTxt from ${src("text/quetes.ts")};
export { ITEM_NAMES } from ${src("text/objets.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const { Tile, Monster, MONSTER_KINDS } = M;

const audun = new M.Audun();
const boulangerie = new M.BoulangerieAudunInterior();
const carrefour = new M.CarrefourInterior();
const soller = new M.Soller();
const CARTES = { audun, boulangerieAudun: boulangerie, soller };
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });
const compteTuiles = (m, t) => {
  const l = [];
  for (let y = 0; y < m.height; y++) for (let x = 0; x < m.width; x++) if (m.get(x, y) === t) l.push([x, y]);
  return l;
};

// --- BFS sur la grille (pas de 4 px, cercle de rayon R) ---------------------------
const STEP = 4;
function bfsAvec(m, from, to, clear) {
  const W = Math.ceil((m.width * T) / STEP), H = Math.ceil((m.height * T) / STEP);
  const idx = (x, y) => y * W + x;
  const s = [Math.round(from.x / STEP), Math.round(from.y / STEP)];
  const g = [Math.round(to.x / STEP), Math.round(to.y / STEP)];
  const prev = new Int32Array(W * H).fill(-2);
  prev[idx(...s)] = -1;
  const q = [s];
  for (let i = 0; i < q.length; i++) {
    const [x, y] = q[i];
    if (x === g[0] && y === g[1]) break;
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= W || ny >= H || prev[idx(nx, ny)] !== -2) continue;
      if (m.collides(nx * STEP, ny * STEP, clear)) continue;
      prev[idx(nx, ny)] = idx(x, y);
      q.push([nx, ny]);
    }
  }
  if (prev[idx(...g)] === -2) return null;
  const pts = [];
  for (let c = idx(...g); c !== -1; c = prev[c]) pts.push({ x: (c % W) * STEP, y: Math.floor(c / W) * STEP });
  pts.reverse();
  const libre = (a, b) => {
    const n = Math.ceil(Math.hypot(b.x - a.x, b.y - a.y) / 2);
    for (let i = 0; i <= n; i++) if (m.collides(a.x + ((b.x - a.x) * i) / n, a.y + ((b.y - a.y) * i) / n, clear)) return false;
    return true;
  };
  const out = [];
  let i = 0;
  while (i < pts.length - 1) {
    let j = pts.length - 1;
    while (j > i + 1 && !libre(pts[i], pts[j])) j--;
    out.push(pts[j]);
    i = j;
  }
  return out;
}
const bfs = (m, from, to) => bfsAvec(m, from, to, R + 3) ?? bfsAvec(m, from, to, R);
const atteignable = (m, from, to) => bfs(m, from, to) !== null;

// =============================================================================
// PARTIE 1 : Node
// =============================================================================
console.log("--- Partie 1 : grilles, objets, textes, sauvegarde (Node) ---");

// 1a. Audun : la boulangerie
const boulB = audun.buildings.find((x) => x.door === "boulangerie");
const dernierB = audun.buildings.find((x) => x.door === "dernierAppartement");
const carrefourB = audun.buildings.find((x) => x.door === "carrefour");
{
  verifie("Audun : un bâtiment « boulangerie » nommé exactement « O PÉTRIN D'AUDUN »", !!boulB && boulB.name === "O PÉTRIN D'AUDUN" && M.AudunTxt.MAP_NAME_BOULANGERIE === "O PÉTRIN D'AUDUN", boulB?.name);
  const dr = compteTuiles(audun, Tile.DoorRoom);
  verifie("Audun : une seule porte de boulangerie (DoorRoom), au centre du mur sud (42,18)", dr.length === 1 && dr[0][0] === 42 && dr[0][1] === 18, JSON.stringify(dr));
  verifie("Audun : la porte est un portail non solide", M.PORTAL_TILES.has(Tile.DoorRoom) && !M.SOLID_TILES.has(Tile.DoorRoom));
  verifie("Audun : le reste de la maison (40,14)-(45,17) est de la brique solide", [[40, 14], [45, 14], [40, 17], [45, 17], [43, 18], [41, 18]].every(([x, y]) => audun.get(x, y) === Tile.BrickWall));
  const dd = compteTuiles(audun, Tile.DoorDernierApp), dc = compteTuiles(audun, Tile.DoorCarrefour);
  verifie("Audun : les deux autres portes n'ont pas bougé ((24,17) et (40,10))", dd.length === 1 && dd[0][0] === 24 && dd[0][1] === 17 && dc.length === 1 && dc[0][0] === 40 && dc[0][1] === 10);
  verifie("Audun : liaison de la porte vers « boulangerieAudun », arrivée = point d'arrivée de la pièce", audun.links?.length === 1 && audun.links[0].tx === 42 && audun.links[0].ty === 18 && audun.links[0].to === "boulangerieAudun" && audun.links[0].arrive.x === boulangerie.spawn.x && audun.links[0].arrive.y === boulangerie.spawn.y, JSON.stringify(audun.links));
  verifie("Audun : pied de la porte libre", !audun.collides(boulB.outsideSpawn.x, boulB.outsideSpawn.y, R));
  verifie("Audun : pied de la porte atteignable depuis le bus, porte franchissable", atteignable(audun, audun.spawn, boulB.outsideSpawn) && atteignable(audun, audun.spawn, { x: boulB.doorX, y: boulB.doorY }));
  const proches = M.AUDUN_MONSTER_SPAWNS.filter((s) => Math.hypot(s.tx - 42, s.ty - 18) < 8);
  verifie("Audun : aucun point d'apparition à moins de 8 tuiles de la porte de la boulangerie", proches.length === 0, JSON.stringify(proches));
  verifie("Audun : points d'apparition inchangés (4 Guêpes puis 4 Droguées)", M.AUDUN_MONSTER_SPAWNS.length === 8 && M.AUDUN_MONSTER_SPAWNS.slice(0, 4).every((s) => s.kind === "guepe_mirabelle") && M.AUDUN_MONSTER_SPAWNS.slice(4).every((s) => s.kind === "droguee"));
  verifie("Audun : le Carrefour et le Dernier appartement restent atteignables", atteignable(audun, audun.spawn, carrefourB.outsideSpawn) && atteignable(audun, audun.spawn, dernierB.outsideSpawn));
}

// 1b. Intérieur
{
  verifie("Boulangerie : 14x9, id « boulangerieAudun », nom « O PÉTRIN D'AUDUN »", boulangerie.width === 14 && boulangerie.height === 9 && boulangerie.id === "boulangerieAudun" && boulangerie.displayName === "O PÉTRIN D'AUDUN");
  verifie("Boulangerie : une seule sortie, au centre du mur sud (7,8)", boulangerie.get(7, 8) === Tile.Exit && compteTuiles(boulangerie, Tile.Exit).length === 1);
  verifie("Boulangerie : liaison de la sortie vers « audun », pied de la porte", boulangerie.links?.length === 1 && boulangerie.links[0].tx === 7 && boulangerie.links[0].ty === 8 && boulangerie.links[0].to === "audun" && boulangerie.links[0].arrive.x === boulB.outsideSpawn.x && boulangerie.links[0].arrive.y === boulB.outsideSpawn.y, JSON.stringify(boulangerie.links));
  verifie("Boulangerie : arrivée libre, une tuile au-dessus de la sortie", !boulangerie.collides(boulangerie.spawn.x, boulangerie.spawn.y, R) && boulangerie.get(Math.floor(boulangerie.spawn.x / T), Math.floor(boulangerie.spawn.y / T)) === Tile.Floor);
  verifie("Boulangerie : comptoir, présentoir et four solides", compteTuiles(boulangerie, Tile.BarCounter).length >= 6 && compteTuiles(boulangerie, Tile.Shelf).length >= 3 && compteTuiles(boulangerie, Tile.KitchenUnit).length >= 2);
  const b = boulangerie.boulangereSpot;
  verifie("Boulangère : sur tuile libre, derrière le comptoir", !boulangerie.collides(b.x, b.y, R) && b.y < 3 * T);
  const tap = { x: b.x, y: b.y + 2 * T };
  verifie("Boulangère : joignable pour lui parler (à moins de 2,5 tuiles)", atteignable(boulangerie, boulangerie.spawn, tap) && Math.hypot(tap.x - b.x, tap.y - b.y) < 2.5 * T);
  verifie("Boulangerie : de la Boulangère on rejoint la sortie (aucun soft-lock)", atteignable(boulangerie, tap, { x: boulangerie.spawn.x, y: (boulangerie.height - 1 + 0.5) * T }));
}

// 1c. Sóller : le stand et ses Touristes
{
  const st = compteTuiles(soller, Tile.IceStand);
  verifie("Sóller : stand = 2 tuiles IceStand côte à côte, (19,22) et (20,22)", st.length === 2 && st[0][0] === 19 && st[1][0] === 20 && st[0][1] === 22 && st[1][1] === 22, JSON.stringify(st));
  verifie("Sóller : le stand est solide et n'est pas un portail", M.SOLID_TILES.has(Tile.IceStand) && !M.PORTAL_TILES.has(Tile.IceStand));
  verifie("Sóller : enseigne « Gelats Sóller » ; ni porte ni intérieur (toujours 2 bâtiments visitables)", M.SollerTxt.STAND_NAME_GELATS === "Gelats Sóller" && compteTuiles(soller, Tile.DoorRoom).length === 0 && soller.buildings.length === 2);
  verifie("Sóller : posé sur la promenade pavée (pavé devant et derrière), pas sur le sable", [19, 20].every((x) => soller.get(x, 21) === Tile.WarmPavement && soller.get(x, 23) === Tile.WarmPavement));
  let eauProche = 99;
  for (let y = 0; y < soller.height; y++) for (let x = 0; x < soller.width; x++) {
    const t = soller.get(x, y);
    if (t === Tile.Water || t === Tile.Shallow) eauProche = Math.min(eauProche, Math.hypot(x - 19, y - 22));
  }
  verifie(`Sóller : stand à plus de 4 tuiles de l'eau (${eauProche.toFixed(1)})`, eauProche > 4);
  const g = soller.glacierSpot;
  verifie("Glacier : derrière le stand (au nord), sur tuile libre", !soller.collides(g.x, g.y, R) && g.y < 22 * T && Math.abs(g.x - soller.stand.x) < 1);
  const tapG = { x: g.x, y: 23.5 * T };
  verifie("Glacier : joignable depuis la terrasse (à moins de 2,5 tuiles)", atteignable(soller, soller.spawn, tapG) && Math.hypot(tapG.x - g.x, tapG.y - g.y) < 2.5 * T);
  const hotelB = soller.buildings.find((x) => x.door === "hotel"), restoB = soller.buildings.find((x) => x.door === "restaurant");
  verifie("Sóller : le bus, les deux portes et le pied du restaurant restent joignables", atteignable(soller, soller.spawn, hotelB.outsideSpawn) && atteignable(soller, soller.spawn, restoB.outsideSpawn) && atteignable(soller, tapG, soller.spawn));

  const ss = M.SOLLER_MONSTER_SPAWNS;
  const ORIGINAUX = [["meduse", 4, 12], ["meduse", 7, 22], ["meduse", 4, 32], ["meduse", 4, 3], ["touriste", 21, 8], ["touriste", 24, 22], ["touriste", 35, 31], ["touriste", 13, 40]];
  verifie("Sóller : les 8 premiers points d'apparition inchangés (même ordre : clés « soller:<indice> »)", ss.length === 10 && ORIGINAUX.every(([k, x, y], i) => ss[i].kind === k && ss[i].tx === x && ss[i].ty === y));
  const PATROL = 40;
  const zones = { bus: [55, 38], "porte hôtel": [35, 19], "porte restaurant": [22, 33] };
  for (const i of [8, 9]) {
    const s = ss[i];
    const c = centre(s.tx, s.ty);
    const half = Math.max(MONSTER_KINDS[s.kind].width, MONSTER_KINDS[s.kind].height) / 2;
    let cercle = !soller.collides(c.x, c.y, half);
    for (let a = 0; a < 360; a += 5) if (soller.collides(c.x + Math.cos((a * Math.PI) / 180) * PATROL, c.y + Math.sin((a * Math.PI) / 180) * PATROL, half)) cercle = false;
    verifie(`Sóller : touriste de la terrasse (${s.tx},${s.ty}) : centre et cercle de patrouille libres, sur le pavé`, s.kind === "touriste" && cercle && soller.get(s.tx, s.ty) === Tile.WarmPavement);
    verifie(`Sóller : touriste (${s.tx},${s.ty}) à 8 tuiles ou plus du bus et des portes`, Object.values(zones).every(([zx, zy]) => Math.hypot(s.tx - zx, s.ty - zy) >= 8));
    verifie(`Sóller : touriste (${s.tx},${s.ty}) atteignable, à moins de 6 tuiles du stand`, atteignable(soller, soller.spawn, c) && Math.hypot(s.tx - 20, s.ty - 22) < 6);
  }
}

// 1d. Objets et textes
{
  const I = M.ITEMS;
  verifie("Objets : mirabelle empilable (non unique, non légendaire, pas de soin)", I.mirabelle?.heal === 0 && !I.mirabelle.unique && !I.mirabelle.legendary);
  verifie("Objets : tarte (soin 3) et glace (soin 2), consommables et non légendaires", I.tarte_mirabelle?.heal === 3 && I.glace_orange?.heal === 2 && !I.tarte_mirabelle.legendary && !I.glace_orange.legendary);
  verifie("Objets : noms « Mirabelle », « Tarte aux mirabelles », « Glace à l'orange »", I.mirabelle.name === "Mirabelle" && I.tarte_mirabelle.name === "Tarte aux mirabelles" && I.glace_orange.name === "Glace à l'orange");
  const inv = {};
  for (let i = 0; i < 120; i++) M.addItem(inv, "mirabelle", 1);
  verifie("Objets : la mirabelle s'empile jusqu'à 99", inv.mirabelle === M.STACK_MAX && M.STACK_MAX === 99);
  const phrases = [];
  for (const k of ["BOULANGERE_INTRO", "BOULANGERE_IN_PROGRESS", "BOULANGERE_TURN_IN", "BOULANGERE_DONE", "HINT_BOULANGERIE_START", "HINT_MIRABELLES_ENOUGH", "HINT_MIRABELLES_NUDGE", "HINT_GOT_TARTE", "MAP_NAME_BOULANGERIE", "BUILDING_NAME_BOULANGERIE", "NAME_BOULANGERE"]) {
    const v = M.AudunTxt[k];
    phrases.push(...(Array.isArray(v) ? v : [v]));
  }
  for (const k of ["GLACIER_INTRO", "GLACIER_IN_PROGRESS", "GLACIER_TURN_IN", "GLACIER_DONE", "HINT_GLACIER_START", "HINT_GLACIER_DONE", "HINT_GOT_GLACE", "STAND_NAME_GELATS", "NAME_GLACIER"]) {
    const v = M.SollerTxt[k];
    phrases.push(...(Array.isArray(v) ? v : [v]));
  }
  phrases.push(M.SollerTxt.hintTouristes(1, 2), M.QuetesTxt.questBoulangerieStepMirabelles(2, 3), M.QuetesTxt.questGlacierStepTouristes(1, 2), M.QuetesTxt.QUEST_BOULANGERIE_TITLE, M.QuetesTxt.QUEST_GLACIER_TITLE);
  verifie(`Textes : ${phrases.length} chaînes, toutes non vides et <= 120 caractères`, phrases.every((s) => typeof s === "string" && s.length > 0 && s.length <= 120), phrases.filter((s) => s.length > 120).join(" | "));
  verifie("Textes : la Boulangère parle de mirabelles et de Guêpes, le Glacier d'oranges de Sóller", M.AudunTxt.BOULANGERE_INTRO.join(" ").includes("mirabelles") && M.AudunTxt.BOULANGERE_INTRO.join(" ").includes("Guêpes") && M.SollerTxt.GLACIER_TURN_IN.join(" ").includes("oranges de Sóller"));
}

// 1e. Sauvegarde v13 -> v14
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
  capMajorque: { stage: "active", step: 2 },
  capMoselle: { stage: "none", step: 0 }
};
const INV_BASE = { beignet: 2, cassonade: 3, dst_math: 1, terrine: 1, cle_boite_aux_lettres: 1, lettre_hotel_soller: 1, paella_poulet: 1 };
const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:audun", "audun_arrivee", "map:soller", "soller_arrivee", "map:boulangerieAudun"];
function sauvegarde(over = {}) {
  const s = {
    version: 14,
    currentMap: "audun",
    player: { x: boulB.outsideSpawn.x, y: boulB.outsideSpawn.y, hp: 20, level: 5, xp: 200 },
    inventory: { ...INV_BASE },
    house: { level: 1 },
    quests: { ...QUETES, boulangerie: { stage: "none", step: 0 }, glacier: { stage: "none", step: 0, touristes: 0 } },
    maisonObjets: [],
    nodesTaken: { "dodo:cassonade:0": 1000 },
    spawnsKilled: { "dlr:2": 2000 },
    flags: { talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun", "proprietaire"], seenSkillToast: true, boatUnlocked: true, seen: VUES },
    settings: { sound: false, vibration: false },
    savedAt: "2026-01-01T00:00:00.000Z",
    ...over
  };
  return s;
}
{
  const sm = new M.SaveManager();
  verifie("SAVE_VERSION vaut 14", M.SAVE_VERSION === 14);
  const v13 = sauvegarde({ version: 13 });
  delete v13.quests.boulangerie;
  delete v13.quests.glacier;
  stock.set("poulpette_save", JSON.stringify(v13));
  const s = sm.load();
  verifie(
    "migration v13 -> v14 : quêtes par défaut, progression intacte (niveau, XP, sac, quêtes, monstres morts, vues)",
    s?.version === 14 && JSON.stringify(s.quests.boulangerie) === JSON.stringify({ stage: "none", step: 0 }) && JSON.stringify(s.quests.glacier) === JSON.stringify({ stage: "none", step: 0, touristes: 0 }) &&
      s.player.level === 5 && s.player.xp === 200 && s.inventory.paella_poulet === 1 && s.inventory.terrine === 1 && s.quests.capMajorque.step === 2 && s.quests.capDlr.kehrbots === 4 &&
      s.spawnsKilled["dlr:2"] === 2000 && s.nodesTaken["dodo:cassonade:0"] === 1000 && s.flags.seen.includes("map:soller") && s.currentMap === "audun",
    JSON.stringify(s?.quests)
  );
  stock.set("poulpette_save", JSON.stringify(sauvegarde({ quests: { ...QUETES, boulangerie: { stage: "active", step: 1 }, glacier: { stage: "active", step: 1, touristes: 1 } }, inventory: { ...INV_BASE, mirabelle: 2, tarte_mirabelle: 1, glace_orange: 1 }, currentMap: "boulangerieAudun" })));
  const t = sm.load();
  verifie("v14 : quêtes en cours, objets et carte « boulangerieAudun » conservés", t?.quests.boulangerie.stage === "active" && t.quests.boulangerie.step === 1 && t.quests.glacier.touristes === 1 && t.inventory.mirabelle === 2 && t.inventory.tarte_mirabelle === 1 && t.inventory.glace_orange === 1 && t.currentMap === "boulangerieAudun");
  const q = (b, g) => { stock.set("poulpette_save", JSON.stringify(sauvegarde({ quests: { ...QUETES, boulangerie: b, glacier: g } }))); return sm.load()?.quests; };
  let r = q({ stage: "done", step: 0 }, { stage: "done", step: 0, touristes: 0 });
  verifie("sanitizer : quête rendue = étape 2 (et compteur de Touristes plein)", r.boulangerie.stage === "done" && r.boulangerie.step === 2 && r.glacier.stage === "done" && r.glacier.step === 2 && r.glacier.touristes === 2, JSON.stringify(r));
  r = q({ stage: "active", step: 0 }, { stage: "active", step: 0, touristes: 9 });
  verifie("sanitizer : en cours étape 0 -> 1, compteur de Touristes borné à 2", r.boulangerie.step === 1 && r.glacier.step === 1 && r.glacier.touristes === 2, JSON.stringify(r));
  r = q({ stage: "none", step: 2 }, { stage: "none", step: 1, touristes: 2 });
  verifie("sanitizer : pas commencée = étape 0 et compteur à 0", r.boulangerie.step === 0 && r.glacier.step === 0 && r.glacier.touristes === 0, JSON.stringify(r));
  r = q("n'importe quoi", 42);
  verifie("sanitizer : champs illisibles -> quêtes par défaut", r.boulangerie.stage === "none" && r.glacier.stage === "none" && r.glacier.touristes === 0);
  r = q({ stage: "active", step: 2 }, { stage: "active", step: 2, touristes: 0 });
  verifie("sanitizer : étape 2 = rendue (done), jamais « en cours » à l'étape 2", r.boulangerie.stage === "done" && r.glacier.stage === "done", JSON.stringify(r));
  stock.set("poulpette_save", JSON.stringify(sauvegarde({ version: 15 })));
  verifie("sauvegarde plus récente (v15) : non chargée et sauvée de côté", sm.load() === null && stock.has("poulpette_save_backup_v15"));
}

if (process.env.PARTIE1_SEULE) {
  console.log(`\n${nOk} OK, ${echecs} ECHEC (partie 1 seule)`);
  process.exit(echecs > 0 ? 1 : 0);
}
console.log("--- Partie 2 : jeu dans Chromium (émulation téléphone) ---");

// --- Chromium ---------------------------------------------------------------------
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});
let p;
let ctxCourant;
const DEBUG_FIGE = { god: true, oneHit: true, freezeMonsters: true, overlay: true };
async function ouvre(save, debug = DEBUG_FIGE, attente = 1500) {
  ctxCourant = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctxCourant.addInitScript(
    ([sv, dbg]) => {
      if (!localStorage.getItem("poulpette_save") && sv) localStorage.setItem("poulpette_save", JSON.stringify(sv));
      if (!localStorage.getItem("poulpette_debug")) localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
      window.__seen = new Set();
      const ft = CanvasRenderingContext2D.prototype.fillText;
      CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
        if (typeof t === "string") {
          window.__seen.add(t);
          if (t.includes("toucher pour continuer")) window.__dlgAt = performance.now();
          const m = / · (\w+) · tuile (-?\d+),(-?\d+) \((\w+)\) · (-?\d+),(-?\d+) ·/.exec(t);
          if (m) window.__st = { map: m[1], tx: +m[2], ty: +m[3], tile: m[4], x: +m[5], y: +m[6], at: performance.now() };
        }
        return ft.call(this, t, x, y, w);
      };
    },
    [save, debug]
  );
  p = await ctxCourant.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => m.type() === "error" && erreurs.push(`console: ${m.text()}`));
  p.on("response", (r) => r.status() >= 400 && erreurs.push(`${r.status()} ${r.url()}`));
  await p.goto(URL_JEU, { waitUntil: "networkidle" });
  await p.waitForTimeout(attente);
}
let enAppui = false;
async function ferme() {
  await lache();
  await ctxCourant.close();
}
const pause = (ms) => p.waitForTimeout(ms);
const etat = () => p.evaluate(() => window.__st);
const lireSave = () => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
const dialogueOuvert = () => p.evaluate(() => performance.now() - (window.__dlgAt || -1e9) < 220);
const texteVu = (f) => p.evaluate((x) => [...window.__seen].some((s) => s.includes(x)), f);
const textesContenant = (f) => p.evaluate((x) => [...window.__seen].filter((s) => s.includes(x)).slice(0, 12), f);
const oublie = () => p.evaluate(() => window.__seen.clear());
async function attendCarte(id, ms = 5000) {
  const t0 = Date.now();
  while (Date.now() - t0 < ms) {
    if ((await etat())?.map === id) return true;
    await pause(100);
  }
  return false;
}
/** Ferme un dialogue par des taps (un tap = une réplique) ; renvoie le nombre de taps. */
async function fermeDialogue(max = 14) {
  for (let i = 0; i < max; i++) {
    if (!(await dialogueOuvert())) return i;
    await p.mouse.click(450, 90);
    await pause(260);
  }
  return max;
}
const ORIG = { x: 140, y: 300 };
async function joystick(dx, dy, mag) {
  const n = Math.hypot(dx, dy) || 1;
  if (!enAppui) { await p.mouse.move(ORIG.x, ORIG.y); await p.mouse.down(); enAppui = true; }
  await p.mouse.move(ORIG.x + (dx / n) * 48 * mag, ORIG.y + (dy / n) * 48 * mag);
}
async function lache() {
  if (enAppui) { await p.mouse.up(); enAppui = false; }
}
/** Marche jusqu'à `cible` (px monde) en suivant le BFS de la vraie carte. S'arrête si la carte change. */
async function marcheVers(cible, { tol = 5, max = 90000 } = {}) {
  const t0 = Date.now();
  let s = await etat();
  let chemin = bfs(CARTES[s.map], s, cible);
  if (!chemin) return { ok: false, s };
  chemin.push({ x: cible.x, y: cible.y });
  let i = 0;
  const depart = s.map;
  let dernier = { x: s.x, y: s.y, t: Date.now() };
  while (i < chemin.length && Date.now() - t0 < max) {
    s = await etat();
    if (s.map !== depart) break;
    if (Math.hypot(s.x - dernier.x, s.y - dernier.y) > 4) dernier = { x: s.x, y: s.y, t: Date.now() };
    else if (Date.now() - dernier.t > 2500) {
      const neuf = bfsAvec(CARTES[s.map], s, cible, 22) ?? bfs(CARTES[s.map], s, cible);
      if (neuf) { chemin = neuf; chemin.push({ x: cible.x, y: cible.y }); i = 0; }
      dernier = { x: s.x, y: s.y, t: Date.now() };
    }
    const w = chemin[i];
    const d = Math.hypot(w.x - s.x, w.y - s.y);
    if (d < (i === chemin.length - 1 ? tol : 10)) { i++; continue; }
    await joystick(w.x - s.x, w.y - s.y, Math.max(0.3, Math.min(1, d / 50)));
    await pause(40);
  }
  await lache();
  await pause(300);
  return { ok: true, s: await etat() };
}
// Zoom entier du jeu (Game.resize) ; le jeu peut ramener sa densité de 2,625 à 2 s'il rame : on le relit.
let SC = 1;
async function majSC() {
  const dpr = await p.evaluate(() => document.querySelector("canvas").width / innerWidth);
  SC = Math.max(1, Math.round((VP.height * dpr) / 320)) / dpr;
}
function ecran(carte, st, wx, wy) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const worldW = carte.width * T, worldH = carte.height * T;
  const cx = worldW < viewW ? (worldW - viewW) / 2 : Math.max(0, Math.min(st.x - viewW / 2, worldW - viewW));
  const cy = worldH < viewH ? (worldH - viewH) / 2 : Math.max(0, Math.min(st.y - viewH / 2, worldH - viewH));
  return { x: (wx - cx) * SC, y: (wy - cy) * SC };
}
async function tapeMonde(cible) {
  await majSC();
  const s = await etat();
  const pt = ecran(CARTES[s.map], s, cible.x, cible.y);
  await p.mouse.click(pt.x, pt.y);
  await pause(450);
}
const ATTAQUE = { x: VP.width - 70, y: VP.height - 70 };
/** Marche à 36 px à l'est du point d'apparition `i` de la carte `nom` et donne des coups jusqu'à sa mort. */
async function chatouille(nom, liste, i) {
  const sp = liste[i];
  const c = centre(sp.tx, sp.ty);
  await marcheVers({ x: c.x + 36, y: c.y });
  // Face au monstre (à l'ouest) : le coup n'atteint que dans la direction du regard
  await joystick(-1, 0, 0.4);
  await pause(160);
  await lache();
  let fait = false;
  for (let k = 0; k < 10 && !fait; k++) {
    await p.mouse.click(ATTAQUE.x, ATTAQUE.y);
    await pause(380);
    fait = (await lireSave()).spawnsKilled?.[`${nom}:${i}`] > 0;
  }
  return fait;
}
// Sac : bouton, onglets, rangées (mêmes mesures que smoke_sac.mjs)
const PW = Math.min(460, VP.width - 60), PH = Math.min(280, VP.height - 40);
const PX = (VP.width - PW) / 2, PY = (VP.height - PH) / 2;
const BTN_SAC = { x: VP.width - 46, y: 46 };
const rangeeSac = (k) => ({ x: PX + 140, y: PY + 60 + 34 * k });
const ONGLET_QUETES = { x: PX + (PW * 5) / 6, y: PY + 18 };

// =============================================================================
// A. Sauvegarde v13 réelle : migrée, progression intacte, l'état se rejoue
// =============================================================================
console.log("A. Migration v13 -> v14");
{
  const v13 = sauvegarde({ version: 13 });
  delete v13.quests.boulangerie;
  delete v13.quests.glacier;
  await ouvre(v13);
  await pause(6200); // autosave inconditionnelle (AUTOSAVE_INTERVAL = 5 s)
  const sv = await lireSave();
  verifie("A. version 14 écrite", sv.version === 14, String(sv.version));
  verifie("A. quêtes des commerces par défaut", JSON.stringify(sv.quests?.boulangerie) === JSON.stringify({ stage: "none", step: 0 }) && JSON.stringify(sv.quests?.glacier) === JSON.stringify({ stage: "none", step: 0, touristes: 0 }), JSON.stringify([sv.quests?.boulangerie, sv.quests?.glacier]));
  verifie("A. progression intacte (niveau, XP, sac, quêtes, monstre mort, carte)", sv.player?.level === 5 && sv.player?.xp === 200 && sv.inventory?.terrine === 1 && sv.inventory?.paella_poulet === 1 && sv.quests?.capMajorque?.step === 2 && sv.quests?.capDlr?.kehrbots === 4 && sv.spawnsKilled?.["dlr:2"] === 2000 && sv.currentMap === "audun", JSON.stringify({ p: sv.player, inv: sv.inventory }));
  await p.screenshot({ path: `${OUT}/commerces-audun-boulangerie.png` });
  await ferme();
}

// =============================================================================
// B. La porte de la boulangerie fait entrer, la sortie ramène devant la porte
// =============================================================================
console.log("B. Porte de la boulangerie");
{
  // Le titre du lieu ne s'affiche qu'à la première visite : « map:boulangerieAudun » n'est pas vu
  const base = sauvegarde();
  base.flags.seen = VUES.filter((k) => k !== "map:boulangerieAudun");
  await ouvre(base);
  const s0 = await etat();
  verifie("B. départ à Audun, devant la porte de la boulangerie", s0?.map === "audun" && Math.abs(s0.x - boulB.outsideSpawn.x) < 4, JSON.stringify(s0));
  await joystick(0, -1, 1);
  const dedans = await attendCarte("boulangerieAudun", 6000);
  await lache();
  verifie("B. marcher sur la porte : Poulpette entre dans la boulangerie", dedans, JSON.stringify(await etat()));
  await pause(500);
  const s1 = await etat();
  verifie("B. arrivée au point prévu (une tuile au-dessus de la sortie)", s1?.map === "boulangerieAudun" && Math.abs(s1.x - boulangerie.spawn.x) < 40 && s1.y <= boulangerie.spawn.y + 4, JSON.stringify(s1));
  await p.screenshot({ path: `${OUT}/commerces-boulangerie-interieur.png` });
  // Carte peinte livrée (map_boulangerie_audun) : plus d'étiquettes de repère du
  // placeholder une fois la planche chargée (on oublie les premières images)
  const titre = await texteVu("O PÉTRIN D'AUDUN");
  await oublie();
  await pause(600);
  verifie("B. nom du lieu affiché, carte peinte (plus d'étiquettes « comptoir » / « four » du placeholder)", titre && !(await texteVu("comptoir")) && !(await texteVu("four")));
  await ferme();

  // Sortie : depuis l'arrivée de la pièce, vers le bas
  await ouvre(sauvegarde({ currentMap: "boulangerieAudun", player: { x: boulangerie.spawn.x, y: boulangerie.spawn.y, hp: 20, level: 5, xp: 200 } }));
  verifie("B. la partie reprend dans la boulangerie", (await etat())?.map === "boulangerieAudun");
  await joystick(0, 1, 1);
  const dehors = await attendCarte("audun", 6000);
  await lache();
  await pause(500);
  const s2 = await etat();
  verifie("B. la sortie ramène à Audun, devant la porte (pied de la porte)", dehors && s2?.map === "audun" && Math.abs(s2.x - boulB.outsideSpawn.x) < 6 && s2.y > boulB.doorY && s2.y < boulB.doorY + 2 * T, JSON.stringify(s2));
  await ferme();
}

// =============================================================================
// C. Quête de la Boulangère : acceptée sans mirabelle, rappel, rechargement
// =============================================================================
console.log("C. Boulangère : acceptation sans mirabelle");
{
  const bs = boulangerie.boulangereSpot;
  await ouvre(sauvegarde({ currentMap: "boulangerieAudun", player: { x: bs.x, y: bs.y + 2 * T, hp: 20, level: 5, xp: 200 } }));
  await tapeMonde(bs);
  verifie("C. tap sur la Boulangère : le dialogue s'ouvre", await dialogueOuvert());
  const taps = await fermeDialogue();
  let sv = await lireSave();
  verifie("C. intro en 3 répliques, quête acceptée (étape 1, en cours)", taps === 3 && sv.quests.boulangerie.stage === "active" && sv.quests.boulangerie.step === 1, `${taps} taps ; ${JSON.stringify(sv.quests.boulangerie)}`);
  verifie("C. bandeau « Quête facultative : rapporte 3 mirabelles »", await texteVu(M.AudunTxt.HINT_BOULANGERIE_START));
  verifie("C. le Sac ne contient aucune mirabelle (rien n'est donné)", sv.inventory.mirabelle === undefined && sv.inventory.tarte_mirabelle === undefined);
  await oublie();
  await pause(4300);
  await tapeMonde(bs);
  const taps2 = await fermeDialogue();
  verifie("C. deuxième conversation : rappel (une réplique sur les Guêpes)", taps2 === 1 && (await texteVu("Alors, ces mirabelles")), `${taps2} taps`);
  // Onglet Quêtes : l'entrée est visible avec son compteur 0/3
  await p.mouse.click(BTN_SAC.x, BTN_SAC.y);
  await pause(300);
  await p.mouse.click(ONGLET_QUETES.x, ONGLET_QUETES.y);
  await pause(300);
  await p.mouse.move(PX + PW / 2, PY + PH / 2);
  await p.mouse.wheel(0, 3000); // les quêtes facultatives sont en fin de liste
  await pause(900);
  verifie("C. onglet Quêtes : « Les mirabelles de la Boulangère (facultatif) » et son compteur (0/3)", (await texteVu("Les mirabelles")) && (await texteVu("Rapporter 3")) && (await texteVu("(0/3)")));
  console.log("   (vu)", JSON.stringify(await textesContenant("irabelle")));
  await p.screenshot({ path: `${OUT}/commerces-quete-boulangerie.png` });
  await p.mouse.click(BTN_SAC.x, BTN_SAC.y);
  await pause(300);
  // Rechargement : quête toujours en cours, Poulpette toujours dans la boulangerie
  await p.reload({ waitUntil: "networkidle" });
  await pause(1500);
  sv = await lireSave();
  verifie("C. après rechargement : quête en cours conservée, même carte", sv.quests.boulangerie.stage === "active" && sv.quests.boulangerie.step === 1 && (await etat())?.map === "boulangerieAudun", JSON.stringify(sv.quests.boulangerie));
  await ferme();
}

// =============================================================================
// D. Guêpes -> mirabelles (avant d'avoir parlé), remise, Tarte, boucle
// =============================================================================
console.log("D. Guêpes, mirabelles, remise");
{
  const G = M.AUDUN_MONSTER_SPAWNS;
  const c0 = centre(G[0].tx, G[0].ty);
  await ouvre(sauvegarde({ player: { x: c0.x + 36, y: c0.y, hp: 20, level: 5, xp: 200 } }));
  let sv;
  for (let i = 0; i < 3; i++) {
    const mort = await chatouille("audun", G, i);
    sv = await lireSave();
    verifie(`D. Guêpe ${i} chatouillée : ${i + 1} mirabelle(s) dans le Sac`, mort && sv.inventory.mirabelle === i + 1, `mort ${mort} ; ${JSON.stringify(sv.inventory)}`);
  }
  verifie("D. au 3e : bandeau « Trois mirabelles… la boulangerie d'Audun en cherche ! » (quête pas commencée)", await texteVu(M.AudunTxt.HINT_MIRABELLES_NUDGE));
  await p.screenshot({ path: `${OUT}/commerces-mirabelles.png` });
  const mort3 = await chatouille("audun", G, 3);
  sv = await lireSave();
  verifie("D. une 4e Guêpe chatouillée ne donne rien de plus (3 mirabelles au plus)", mort3 && sv.inventory.mirabelle === 3, JSON.stringify(sv.inventory));
  verifie("D. aucune quête commencée à ce stade", sv.quests.boulangerie.stage === "none");

  // Direction la boulangerie : par la porte
  const m = await marcheVers(boulB.outsideSpawn);
  await joystick(0, -1, 1);
  const dedans = await attendCarte("boulangerieAudun", 6000);
  await lache();
  await pause(500);
  verifie("D. à pied jusqu'à la porte : entrée dans la boulangerie", m.ok && dedans, JSON.stringify(await etat()));
  const bs = boulangerie.boulangereSpot;
  await marcheVers({ x: bs.x, y: bs.y + 2 * T });
  await oublie();
  await tapeMonde(bs);
  // Intro (3 répliques) puis remise enchaînée (3 répliques) dans la même conversation
  const taps = await fermeDialogue(20);
  sv = await lireSave();
  verifie("D. intro + remise enchaînées : 6 répliques en tout", taps === 6, `${taps} taps`);
  verifie("D. Tarte aux mirabelles dans le Sac", sv.inventory.tarte_mirabelle === 1, JSON.stringify(sv.inventory));
  verifie("D. les mirabelles ont quitté le Sac", sv.inventory.mirabelle === undefined, JSON.stringify(sv.inventory));
  verifie("D. quête terminée (étape 2)", sv.quests.boulangerie.stage === "done" && sv.quests.boulangerie.step === 2, JSON.stringify(sv.quests.boulangerie));
  verifie("D. XP crédités (+10)", sv.player.xp >= 210, String(sv.player.xp));
  await p.screenshot({ path: `${OUT}/commerces-tarte.png` });
  // Boucle
  await oublie();
  await pause(2000);
  await tapeMonde(bs);
  const taps3 = await fermeDialogue();
  sv = await lireSave();
  verifie("D. conversation suivante : réplique de boucle, rien de plus donné", taps3 === 1 && (await texteVu("le secret d'Audun")) && sv.inventory.tarte_mirabelle === 1 && sv.inventory.mirabelle === undefined, `${taps3} taps ; ${JSON.stringify(sv.inventory)}`);
  await ferme();

  // Une Guêpe ne lâche plus de mirabelle une fois la quête rendue
  await ouvre(sauvegarde({ quests: { ...QUETES, boulangerie: { stage: "done", step: 2 }, glacier: { stage: "none", step: 0, touristes: 0 } }, player: { x: c0.x + 36, y: c0.y, hp: 20, level: 5, xp: 200 } }));
  const mortR = await chatouille("audun", G, 0);
  sv = await lireSave();
  verifie("D. quête rendue : une Guêpe chatouillée ne lâche plus de mirabelle", mortR && sv.inventory.mirabelle === undefined, JSON.stringify(sv.inventory));
  await ferme();
}

// =============================================================================
// E. Glacier : Touriste chassé avant l'acceptation non compté, puis compté
// =============================================================================
console.log("E. Glacier : acceptation et décompte");
{
  const S = M.SOLLER_MONSTER_SPAWNS;
  const g = soller.glacierSpot;
  const dep = { x: soller.stand.x + 16, y: soller.stand.bottom + 0.5 * T }; // sur la terrasse, sous le stand
  const sauve = sauvegarde({ currentMap: "soller", player: { x: dep.x, y: dep.y, hp: 20, level: 5, xp: 200 } });
  await ouvre(sauve);
  verifie("E. départ à Port de Sóller, devant le stand", (await etat())?.map === "soller");
  const bufStand = await p.screenshot({ path: `${OUT}/commerces-stand-glace.png` });
  // Sprite prop_stand_glace livré : plus d'étiquette du placeholder ; ses lettres
  // bleu méditerranée (#2c4c7a, « GELATS SÓLLER ») sont à l'écran
  const { pixels: pxStand } = decodePng(bufStand);
  let nLettres = 0;
  for (let q = 0; q < pxStand.length; q += 4) if (((pxStand[q] << 16) | (pxStand[q + 1] << 8) | pxStand[q + 2]) === 0x2c4c7a) nLettres++;
  await oublie();
  await pause(600);
  verifie("E. stand dessiné (sprite) : lettres GELATS SÓLLER à l'écran, plus d'étiquette du placeholder", nLettres > 200 && !(await texteVu("terrasse")), `${nLettres} px #2c4c7a`);

  // 1. Touriste (indice 8) chassé AVANT l'acceptation : pas compté
  const avant = await chatouille("soller", S, 9); // (tue aussi celui de (24,22), à côté)
  let sv = await lireSave();
  verifie("E. Touriste chassé avant l'acceptation : point mort mémorisé, compteur à 0, quête pas commencée", avant && sv.quests.glacier.stage === "none" && sv.quests.glacier.touristes === 0, JSON.stringify({ q: sv.quests.glacier, k: sv.spawnsKilled }));
  // 2. Parler au Glacier : intro (2 répliques), acceptation
  await marcheVers({ x: dep.x, y: dep.y });
  await oublie();
  await tapeMonde(g);
  const taps = await fermeDialogue();
  sv = await lireSave();
  verifie("E. Glacier : intro en 2 répliques, quête acceptée (étape 1, compteur 0)", taps === 2 && sv.quests.glacier.stage === "active" && sv.quests.glacier.step === 1 && sv.quests.glacier.touristes === 0, `${taps} taps ; ${JSON.stringify(sv.quests.glacier)}`);
  verifie("E. bandeau « Quête facultative : chasse 2 Touristes »", await texteVu(M.SollerTxt.HINT_GLACIER_START));
  // 3. Rappel
  await oublie();
  await pause(4300);
  await tapeMonde(g);
  const taps2 = await fermeDialogue();
  verifie("E. Glacier : rappel en une réplique", taps2 === 1 && (await texteVu("ces Touristes")), `${taps2} taps`);
  // 4. Touriste (indice 9) chassé APRÈS l'acceptation : compté
  const apres = await chatouille("soller", S, 8);
  sv = await lireSave();
  verifie("E. Touriste chassé après l'acceptation : compteur 1/2", apres && sv.quests.glacier.touristes === 1 && sv.quests.glacier.stage === "active", JSON.stringify(sv.quests.glacier));
  verifie("E. bandeau « Touristes chassés : 1/2 »", await texteVu(M.SollerTxt.hintTouristes(1, 2)));
  // Onglet Quêtes
  await p.mouse.click(BTN_SAC.x, BTN_SAC.y);
  await pause(300);
  await p.mouse.click(ONGLET_QUETES.x, ONGLET_QUETES.y);
  await pause(300);
  await p.mouse.move(PX + PW / 2, PY + PH / 2);
  await p.mouse.wheel(0, 3000); // les quêtes facultatives sont en fin de liste
  await pause(900);
  verifie("E. onglet Quêtes : « La terrasse du Glacier (facultatif) » et son compteur (1/2)", (await texteVu("La terrasse du")) && (await texteVu("Chasser 2")) && (await texteVu("(1/2)")));
  await p.screenshot({ path: `${OUT}/commerces-quete-glacier.png` });
  await p.mouse.click(BTN_SAC.x, BTN_SAC.y);
  await pause(300);
  // 5. Rechargement : compteur conservé
  await p.reload({ waitUntil: "networkidle" });
  await pause(1500);
  sv = await lireSave();
  verifie("E. après rechargement : compteur 1/2 et quête en cours conservés", sv.quests.glacier.touristes === 1 && sv.quests.glacier.stage === "active" && sv.spawnsKilled["soller:8"] > 0, JSON.stringify(sv.quests.glacier));
  await ferme();
}

// =============================================================================
// F. Glacier : 2e Touriste, remise, Glace à l'orange, boucle
// =============================================================================
console.log("F. Glacier : remise");
{
  const S = M.SOLLER_MONSTER_SPAWNS;
  const g = soller.glacierSpot;
  const dep = { x: soller.stand.x + 16, y: soller.stand.bottom + 0.5 * T };
  await ouvre(sauvegarde({ currentMap: "soller", player: { x: dep.x, y: dep.y, hp: 20, level: 5, xp: 200 }, quests: { ...QUETES, boulangerie: { stage: "none", step: 0 }, glacier: { stage: "active", step: 1, touristes: 1 } } }));
  // Remise trop tôt : rappel seulement
  await tapeMonde(g);
  const tot = await fermeDialogue();
  let sv = await lireSave();
  verifie("F. compteur 1/2 : le Glacier rappelle, aucune glace donnée", tot === 1 && sv.inventory.glace_orange === undefined && sv.quests.glacier.stage === "active", `${tot} taps`);
  const fait = await chatouille("soller", S, 9);
  sv = await lireSave();
  verifie("F. 2e Touriste chassé : compteur 2/2", fait && sv.quests.glacier.touristes === 2, JSON.stringify(sv.quests.glacier));
  verifie("F. bandeau « La terrasse est libre : retourne voir le Glacier ! »", await texteVu(M.SollerTxt.HINT_GLACIER_DONE));
  // Un 3e Touriste (indice 9) ne dépasse pas 2
  const fait3 = await chatouille("soller", S, 8);
  sv = await lireSave();
  verifie("F. un 3e Touriste chassé : compteur toujours à 2", fait3 && sv.quests.glacier.touristes === 2, JSON.stringify(sv.quests.glacier));
  await marcheVers({ x: dep.x, y: dep.y });
  await oublie();
  await pause(2500);
  await tapeMonde(g);
  const taps = await fermeDialogue();
  sv = await lireSave();
  verifie("F. remise en 2 répliques : Glace à l'orange dans le Sac", taps === 2 && sv.inventory.glace_orange === 1, `${taps} taps ; ${JSON.stringify(sv.inventory)}`);
  verifie("F. quête terminée (étape 2, compteur plein), XP crédités", sv.quests.glacier.stage === "done" && sv.quests.glacier.step === 2 && sv.quests.glacier.touristes === 2 && sv.player.xp >= 210, JSON.stringify({ q: sv.quests.glacier, xp: sv.player.xp }));
  verifie("F. réplique sur les oranges de Sóller", await texteVu("oranges de Sóller"));
  await p.screenshot({ path: `${OUT}/commerces-glace.png` });
  await oublie();
  await pause(2500);
  await tapeMonde(g);
  const taps2 = await fermeDialogue();
  sv = await lireSave();
  verifie("F. conversation suivante : réplique de boucle, rien de plus donné", taps2 === 1 && (await texteVu("vallée")) && sv.inventory.glace_orange === 1, `${taps2} taps`);
  await p.reload({ waitUntil: "networkidle" });
  await pause(1500);
  sv = await lireSave();
  verifie("F. après rechargement : Glace et quête terminée conservées", sv.inventory.glace_orange === 1 && sv.quests.glacier.stage === "done");
  await ferme();
}

// =============================================================================
// G. Soins depuis le Sac : Tarte (+3), Glace (+2), la Mirabelle ne se mange pas
// =============================================================================
console.log("G. Objets de soin");
{
  const inv = { mirabelle: 2, tarte_mirabelle: 1, glace_orange: 1 };
  // Sans « Cap sur Audun-le-Tiche » : le jeu ne redonne ni la clé ni la lettre (le Sac ne contient que nos trois objets)
  await ouvre(sauvegarde({ inventory: inv, quests: { ...QUETES, capAudun: { stage: "none", step: 0 }, capMajorque: { stage: "none", step: 0 }, boulangerie: { stage: "none", step: 0 }, glacier: { stage: "none", step: 0, touristes: 0 } }, player: { x: boulB.outsideSpawn.x, y: boulB.outsideSpawn.y, hp: 3, level: 5, xp: 200 } }));
  await p.mouse.click(BTN_SAC.x, BTN_SAC.y);
  await pause(400);
  verifie("G. Sac : les trois objets listés (soin affiché pour la tarte et la glace)", (await texteVu("Mirabelle")) && (await texteVu("Tarte aux mirabelles")) && (await texteVu("Glace à l'orange")));
  await p.screenshot({ path: `${OUT}/commerces-sac.png` });
  // Le jeu est en pause tant que le Sac est ouvert : la sauvegarde n'est écrite qu'à sa fermeture
  const lisApresFermeture = async () => {
    await p.mouse.click(BTN_SAC.x, BTN_SAC.y);
    await pause(500);
    const s = await lireSave();
    await p.mouse.click(BTN_SAC.x, BTN_SAC.y);
    await pause(400);
    return s;
  };
  const hp0 = (await lireSave()).player.hp;
  await p.mouse.click(rangeeSac(0).x, rangeeSac(0).y); // mirabelle : non consommable
  await pause(400);
  await p.mouse.click(rangeeSac(0).x, rangeeSac(0).y);
  await pause(400);
  let sv = await lisApresFermeture();
  verifie("G. la Mirabelle ne se mange pas (PV et nombre inchangés)", sv.player.hp === hp0 && sv.inventory.mirabelle === 2, JSON.stringify({ hp: sv.player.hp, inv: sv.inventory }));
  await p.mouse.click(rangeeSac(1).x, rangeeSac(1).y); // tarte
  await pause(400);
  sv = await lisApresFermeture();
  verifie(`G. Tarte aux mirabelles : +3 PV (${hp0} -> ${sv.player.hp}), consommée`, sv.player.hp === hp0 + 3 && !sv.inventory.tarte_mirabelle && sv.inventory.glace_orange === 1, JSON.stringify({ hp: sv.player.hp, inv: sv.inventory }));
  await p.mouse.click(rangeeSac(1).x, rangeeSac(1).y); // glace (la tarte a disparu de la liste)
  await pause(400);
  sv = await lisApresFermeture();
  verifie(`G. Glace à l'orange : +2 PV (${hp0 + 3} -> ${sv.player.hp}), consommée`, sv.player.hp === hp0 + 5 && !sv.inventory.glace_orange && sv.inventory.mirabelle === 2, JSON.stringify({ hp: sv.player.hp, inv: sv.inventory }));
  await ferme();
}

verifie("aucune erreur console ni réseau", erreurs.length === 0, erreurs.slice(0, 5).join(" | "));
await b.close();
console.log(`\n${nOk} OK, ${echecs} ECHEC`);
process.exit(echecs > 0 ? 1 : 0);
