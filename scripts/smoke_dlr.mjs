// Test de fumée de DLR (Allemagne) : cartes, monstres, sauvegarde, quête
// « Cap sur DLR », objets, portes, carte du monde et bus.
//
// Partie 1 (Node, vrai code du jeu bundlé avec esbuild) :
//   - grille de DLR (route de 4 tuiles à l'ouest, un seul bâtiment porteur de
//     porte ouverte, l'AirBnb humide fermé puis ouvert par la clé, arrêt de bus
//     au sud-est), intérieurs du labo et de l'AirBnb humide ;
//   - atteignabilité (BFS, cercle de Poulpette) : portes, table de pique-nique,
//     bus, Christof, bureau du PC, chaque point d'apparition ;
//   - points d'apparition : centre et cercle de patrouille des 4 Kehrbots sans
//     tuile solide, à 8 tuiles au moins du bus, de la porte du labo et de la
//     table de pique-nique ; Chariots fous sur la route, voie de charge libre ;
//   - simulation à 60 Hz du vrai `Monster.update` : Kehrbot en poursuite lente,
//     Chariot fou garé -> télégraphe 0,5 s -> charge nord-sud verrouillée à
//     190 px/s sur 200 px -> repos 1,2 s, 2 dégâts en charge / 1 au contact ;
//   - `SaveManager.load` (localStorage simulé) : migration v9 -> v10,
//     `sanitizeCapDlr`, nouvelles cartes et nouveaux objets acceptés.
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) : Poulpette
//   pilotée UNIQUEMENT au joystick (événements Pointer) et par des taps :
//   migration v9 -> v10 avec progression intacte ; carte du monde (DLR débloquée
//   visible depuis Normandie comme depuis Luxembourg-Ville, cachée tant qu'elle n'est pas débloquée) ; bus Luxembourg ->
//   DLR (quête lancée) ; marche jusqu'à la porte du labo ; Christof (étape 2) ;
//   sortie ; porte de l'AirBnb humide fermée (dialogue « Porte fermée »), clé
//   de la table de pique-nique, porte ouverte, PC avec Minecraft (une seule
//   fois) ; nettoyage des monstres (Kehrbot et Chariot fou chatouillés,
//   compteurs, étape 3, carte vide au rechargement) ; retour à Christof
//   (étape 4) ; départ en bus vers Audun-le-Tiche (ouvert, étape
//   5), retour à Luxembourg-Ville.
//
// Recette (build, preview et test dans le même conteneur, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_dlr.mjs"
// (sans conteneur : PW_CHROMIUM_PATH=/opt/pw-browsers/chromium et un preview lancé à la main.)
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

// --- Résultats -----------------------------------------------------------------
const erreurs = [];
let echecs = 0;
let nOk = 0;
function verifie(nom, ok, detail = "") {
  // Garde-fou : verifie(nom, condition). Des arguments inversés rendraient l'assertion inopérante.
  if (typeof nom !== "string") throw new Error(`verifie : le nom doit être une chaîne (arguments inversés ?) — reçu ${typeof nom}`);
  if (ok) nOk++;
  else echecs++;
  console.log(`${ok ? "OK   " : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
}

// --- Vraies classes du jeu, bundlées pour Node -----------------------------------
const racine = resolve(import.meta.dirname, "..");
const tmp = mkdtempSync(join(tmpdir(), "dlr-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Dlr, DLR_MONSTER_SPAWNS } from ${src("world/Dlr.ts")};
export { LaboMecatroniqueInterior } from ${src("world/LaboMecatroniqueInterior.ts")};
export { AirbnbHumideInterior } from ${src("world/AirbnbHumideInterior.ts")};
export { Monster, MONSTER_KINDS } from ${src("entities/Monster.ts")};
export { SaveManager, SAVE_VERSION, DLR_KEHRBOTS, DLR_CHARIOTS } from ${src("save/SaveManager.ts")};
export { Tile, SOLID_TILES, PORTAL_TILES } from ${src("constants.ts")};
export { ITEMS } from ${src("items.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const { Tile, Monster, MONSTER_KINDS, DLR_MONSTER_SPAWNS: SPAWNS } = M;

const dlr = new M.Dlr();
const dlrOuvert = new M.Dlr();
dlrOuvert.unlockAirbnbHumide();
const labo = new M.LaboMecatroniqueInterior();
const airbnb = new M.AirbnbHumideInterior();
const CARTES = { dlr, laboMecatronique: labo, airbnbHumide: airbnb };
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });
const laboB = dlr.buildings.find((x) => x.door === "labo");
const airbnbB = dlr.buildings.find((x) => x.door === "airbnb");

// --- BFS sur la grille (pas de 4 px, cercle de rayon R) -----------------------------
const STEP = 4;
// Marge de 3 px autour du rayon réel : un chemin qui frôle un coin à exactement R pixels
// coince Poulpette contre lui (pénétration de quelques fractions de pixel, glissement impossible).
const CLEAR = R + 3;
function bfs(m, from, to) {
  // Chemin avec marge ; si le but est dans un passage étroit (porte dans un mur), repli sur le rayon réel
  return bfsAvec(m, from, to, CLEAR) ?? bfsAvec(m, from, to, R);
}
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
  // Simplification par ligne de vue (sans jamais couper un coin solide)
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
const atteignable = (m, from, to) => bfs(m, from, to) !== null;

// =============================================================================
// PARTIE 1 : Node
// =============================================================================
console.log("--- Partie 1 : grille, monstres, sauvegarde (Node) ---");

// 1a. Grille de DLR
{
  verifie("DLR : 60×44 tuiles", dlr.width === 60 && dlr.height === 44);
  verifie("DLR : nom affiché « DLR (Allemagne) »", dlr.displayName === "DLR (Allemagne)");
  let routeOk = true, routeLibre = true;
  for (let y = 1; y <= 42; y++) {
    for (let x = 1; x <= 4; x++) {
      if (dlr.get(x, y) !== Tile.Road) routeOk = false;
      if (M.SOLID_TILES.has(dlr.get(x, y))) routeLibre = false;
    }
  }
  verifie("DLR : route de 4 tuiles de large sur toute la hauteur (x 1..4, y 1..42)", routeOk);
  verifie("DLR : route praticable (aucune tuile solide)", routeLibre);
  let routes = 0;
  for (let y = 0; y < 44; y++) for (let x = 0; x < 60; x++) if (dlr.get(x, y) === Tile.Road) routes++;
  verifie("DLR : la route est uniquement à l'ouest (168 tuiles, x <= 4)", routes === 4 * 42, String(routes));

  const compte = (t) => {
    const l = [];
    for (let y = 0; y < 44; y++) for (let x = 0; x < 60; x++) if (dlr.get(x, y) === t) l.push([x, y]);
    return l;
  };
  const portes = compte(Tile.DoorLabo);
  verifie("DLR : une seule porte ouverte, celle du labo", portes.length === 1, JSON.stringify(portes));
  verifie(
    "DLR : porte du labo au centre du mur sud",
    portes.length === 1 && portes[0][0] === Math.floor((24 + 35) / 2) && portes[0][1] === 12,
    JSON.stringify(portes)
  );
  const fermees = compte(Tile.DoorClosed);
  verifie("DLR : l'AirBnb humide est la seule porte fermée (aucune porte sur les bâtiments décoratifs)", fermees.length === 1, JSON.stringify(fermees));
  verifie(
    "DLR : porte de l'AirBnb humide au centre du mur sud",
    fermees.length === 1 && fermees[0][0] === Math.floor((46 + 52) / 2) && fermees[0][1] === 10,
    JSON.stringify(fermees)
  );
  verifie("DLR : la porte fermée est solide, pas un portail", M.SOLID_TILES.has(Tile.DoorClosed) && !M.PORTAL_TILES.has(Tile.DoorClosed));
  verifie("DLR : sans clé, l'AirBnb humide n'est pas débloqué", dlr.airbnbUnlocked === false);
  verifie(
    "DLR : avec la clé, la porte devient DoorAirbnb (portail non solide)",
    dlrOuvert.airbnbUnlocked === true && dlrOuvert.get(49, 10) === Tile.DoorAirbnb && M.PORTAL_TILES.has(Tile.DoorAirbnb) && !M.SOLID_TILES.has(Tile.DoorAirbnb) && dlrOuvert.get(49, 10) !== Tile.DoorClosed
  );
  verifie("DLR : la porte du labo est un portail non solide", M.PORTAL_TILES.has(Tile.DoorLabo) && !M.SOLID_TILES.has(Tile.DoorLabo));
  const bus = compte(Tile.Bus);
  verifie("DLR : un seul arrêt de bus, à demeure, au sud-est (à l'opposé de la route)", bus.length === 1 && bus[0][0] === 54 && bus[0][1] === 38, JSON.stringify(bus));
  verifie("DLR : la table de pique-nique est solide, à côté du labo", dlr.get(33, 14) === Tile.PicnicTable && M.SOLID_TILES.has(Tile.PicnicTable));
  verifie("DLR : une seule enseigne (le labo), l'AirBnb n'en porte pas", dlr.buildings.filter((b) => b.sign).length === 1 && laboB.sign && !airbnbB.sign);
  verifie("DLR : arrivée libre au-dessus du bus", !dlr.collides(dlr.spawn.x, dlr.spawn.y, R));

  // Atteignabilité
  const dep = dlr.spawn;
  verifie("DLR : sortie du labo atteignable depuis le bus", atteignable(dlr, dep, laboB.outsideSpawn));
  verifie("DLR : porte du labo franchissable", atteignable(dlr, dep, { x: laboB.doorX, y: laboB.doorY }));
  verifie("DLR : pied de l'AirBnb humide atteignable", atteignable(dlr, dep, airbnbB.outsideSpawn));
  verifie("DLR : porte de l'AirBnb franchissable une fois ouverte", atteignable(dlrOuvert, dep, { x: airbnbB.doorX, y: airbnbB.doorY }));
  verifie("DLR : table de pique-nique à portée de tap", atteignable(dlr, dep, { x: dlr.picnicTable.x, y: dlr.picnicTable.y + T }));
  verifie("DLR : bus atteignable", atteignable(dlr, dep, centre(54, 38)) || atteignable(dlr, dep, centre(54, 37)));
  for (const s of SPAWNS) verifie(`DLR : point ${s.kind}(${s.tx},${s.ty}) atteignable`, atteignable(dlr, dep, centre(s.tx, s.ty)));
}

// 1b. Intérieurs
{
  verifie("Labo : 20×13 tuiles (comme le Rotomagus)", labo.width === 20 && labo.height === 13);
  verifie("Airbnb humide : 14×9 tuiles (comme le Premier appartement)", airbnb.width === 14 && airbnb.height === 9);
  verifie("Labo : sortie au centre du mur sud", labo.get(10, 12) === Tile.Exit && M.PORTAL_TILES.has(Tile.Exit));
  verifie("Airbnb humide : sortie au centre du mur sud", airbnb.get(7, 8) === Tile.Exit);
  let bras = 0, bandes = 0, bandesSolides = 0;
  for (let y = 0; y < 13; y++) for (let x = 0; x < 20; x++) {
    if (labo.get(x, y) === Tile.RobotArm) { bras++; if (x < 9 || x > 10 || y < 5 || y > 6) bras += 100; }
    if (labo.get(x, y) === Tile.SafetyStripe) { bandes++; if (M.SOLID_TILES.has(Tile.SafetyStripe)) bandesSolides++; }
  }
  verifie("Labo : grand bras robotique de 2×2 tuiles au milieu, solide", bras === 4 && M.SOLID_TILES.has(Tile.RobotArm));
  verifie("Labo : bandes jaunes de sécurité au sol, non solides", bandes > 10 && bandesSolides === 0, String(bandes));
  verifie(
    "Labo : imprimante 3D, tableau blanc, vitrine et cafetière (solides, contre les murs)",
    [Tile.Printer3D, Tile.Whiteboard, Tile.DisplayCase, Tile.CoffeeMaker].every((t) => M.SOLID_TILES.has(t)) &&
      labo.props.map((p) => p.id).sort().join() === "cafetiere,imprimante,tableau,vitrine"
  );
  const pres = labo.christofSpot;
  verifie("Labo : Christof près du bras robotique (moins de 3 tuiles)", Math.hypot(pres.x - labo.robotArm.x, pres.y - labo.robotArm.y) < 3 * T);
  verifie("Labo : Christof posé sur une tuile libre", !labo.collides(pres.x, pres.y, R));
  verifie("Labo : Christof atteignable depuis l'entrée", atteignable(labo, labo.spawn, { x: pres.x + T, y: pres.y }));
  for (const p of labo.props) verifie(`Labo : ${p.id} à portée de tap`, atteignable(labo, labo.spawn, { x: p.x, y: p.y + 1.2 * T }));
  verifie("Airbnb humide : bureau du PC atteignable", atteignable(airbnb, airbnb.spawn, { x: airbnb.deskPickup.x, y: airbnb.deskPickup.y + T }));
  verifie("Airbnb humide : bureau solide (Tile.PcDesk), sol et murs humides", airbnb.get(11, 2) === Tile.PcDesk && M.SOLID_TILES.has(Tile.PcDesk) && airbnb.get(5, 4) === Tile.DampFloor && airbnb.get(0, 4) === Tile.DampWall);
}

// 1c. Points d'apparition
{
  const kehrbots = SPAWNS.filter((s) => s.kind === "kehrbot");
  const chariots = SPAWNS.filter((s) => s.kind === "chariot_fou");
  verifie("4 Kehrbots déclarés", kehrbots.length === 4);
  verifie("2 Chariots fous déclarés", chariots.length === 2);
  verifie("Ordre figé : Kehrbots aux indices 0 à 3, Chariots fous aux indices 4 et 5", SPAWNS.slice(0, 4).every((s) => s.kind === "kehrbot") && SPAWNS.slice(4).every((s) => s.kind === "chariot_fou"));
  const ZONES = { "arrêt de bus": [54, 38], "porte du labo": [29, 12], "table de pique-nique": [33, 14] };
  const PATROL = 40;
  for (const s of kehrbots) {
    const def = MONSTER_KINDS.kehrbot;
    const half = Math.max(def.width, def.height) / 2;
    const c = centre(s.tx, s.ty);
    const nom = `kehrbot(${s.tx},${s.ty})`;
    verifie(`${nom} : centre sur tuile libre`, !dlr.collides(c.x, c.y, half));
    verifie(`${nom} : disque de patrouille (rayon ${half + PATROL}) sans tuile solide`, !dlr.collides(c.x, c.y, half + PATROL));
    let cercle = true;
    for (let a = 0; a < 360; a += 5) {
      if (dlr.collides(c.x + Math.cos((a * Math.PI) / 180) * PATROL, c.y + Math.sin((a * Math.PI) / 180) * PATROL, half)) cercle = false;
    }
    verifie(`${nom} : 72 points du cercle de patrouille libres`, cercle);
    for (const [zn, [zx, zy]] of Object.entries(ZONES)) {
      const d = Math.hypot(s.tx - zx, s.ty - zy);
      verifie(`${nom} : à ${d.toFixed(1)} tuiles de ${zn} (>= 8)`, d >= 8);
    }
  }
  // Positions cardinales autour du labo (centre du labo : tuile 29,9)
  const [nw, ne, sud, se] = kehrbots;
  verifie("Kehrbot 0 : nord-ouest du labo", nw.tx < 29 && nw.ty < 6);
  verifie("Kehrbot 1 : nord-est du labo", ne.tx > 35 && ne.ty < 6);
  verifie("Kehrbot 2 : sud du labo", sud.ty > 12 && Math.abs(sud.tx - 29) < 6);
  verifie("Kehrbot 3 : sud-est du labo", se.tx > 35 && se.ty > 12);
  const [nord, sudC] = chariots;
  for (const s of chariots) {
    const def = MONSTER_KINDS.chariot_fou;
    const half = Math.max(def.width, def.height) / 2;
    const c = centre(s.tx, s.ty);
    const nom = `chariot_fou(${s.tx},${s.ty})`;
    verifie(`${nom} : garé sur la route, centre libre`, dlr.get(s.tx, s.ty) === Tile.Road && !dlr.collides(c.x, c.y, half));
    // Voie de charge : 200 px vers le haut et vers le bas, sans tuile solide
    let voie = true;
    for (const sens of [-1, 1]) for (let d = 0; d <= 200; d += 4) if (dlr.collides(c.x, c.y + sens * d, half)) voie = false;
    verifie(`${nom} : voie de charge nord-sud (±200 px) libre`, voie);
  }
  verifie("Chariots fous : l'un au nord, l'autre au sud de la route", nord.ty < 22 && sudC.ty > 22);
}

// 1d. Simulation du vrai Monster.update
{
  const DT = 1 / 60;
  const joueur = (x, y) => ({ x, y, radius: 12, hits: [], takeHit(d) { this.hits.push(d); return true; } });
  const def = MONSTER_KINDS;
  verifie(
    "Kehrbot : PV 5, patrouille 30, poursuite 45, détection 170, contact 1, xp 12, respawn 60 s",
    def.kehrbot.hp === 5 && def.kehrbot.patrolSpeed === 30 && def.kehrbot.chaseSpeed === 45 && def.kehrbot.detectRange === 170 && def.kehrbot.contactDamage === 1 && def.kehrbot.xp === 12 && def.kehrbot.respawn === 60
  );
  verifie(
    "Chariot fou : PV 6, vitesse 190, détection 140, contact 1, xp 15, respawn 70 s",
    def.chariot_fou.hp === 6 && def.chariot_fou.chaseSpeed === 190 && def.chariot_fou.detectRange === 140 && def.chariot_fou.contactDamage === 1 && def.chariot_fou.xp === 15 && def.chariot_fou.respawn === 70
  );

  // Kehrbot : poursuite à ~45 px/s, jamais dans un mur, patrouille non bloquée
  for (const s of SPAWNS.filter((q) => q.kind === "kehrbot")) {
    const c = centre(s.tx, s.ty);
    const m = new Monster("kehrbot", c.x, c.y);
    const p = joueur(c.x + 120, c.y);
    const d0 = Math.hypot(p.x - m.x, p.y - m.y);
    let mur = 0;
    for (let i = 0; i < 60; i++) {
      m.update(DT, p, dlr);
      if (dlr.collides(m.x, m.y, 11)) mur++;
    }
    const avance = d0 - Math.hypot(p.x - m.x, p.y - m.y);
    verifie(`kehrbot(${s.tx},${s.ty}) : poursuite lente (${avance.toFixed(1)} px en 1 s, vitesse 45)`, avance > 38 && avance < 52 && mur === 0);
    const m2 = new Monster("kehrbot", c.x, c.y);
    const loin = joueur(-9999, -9999);
    let minX = m2.x, maxX = m2.x, minY = m2.y, maxY = m2.y, mur2 = 0;
    for (let i = 0; i < 60 * 20; i++) {
      m2.update(DT, loin, dlr);
      if (dlr.collides(m2.x, m2.y, 11)) mur2++;
      minX = Math.min(minX, m2.x); maxX = Math.max(maxX, m2.x); minY = Math.min(minY, m2.y); maxY = Math.max(maxY, m2.y);
    }
    verifie(`kehrbot(${s.tx},${s.ty}) : patrouille 20 s sans toucher un mur (étendue ${(maxX - minX).toFixed(0)}×${(maxY - minY).toFixed(0)})`, mur2 === 0 && maxX - minX > 20 && maxY - minY > 20);
  }

  // Chariot fou : sud (le joueur est au sud) puis nord
  for (const [sens, nomSens] of [[1, "vers le sud"], [-1, "vers le nord"]]) {
    const c = centre(2, 20);
    const m = new Monster("chariot_fou", c.x, c.y);
    const p = joueur(c.x, c.y + sens * 110);
    const trace = [];
    for (let i = 0; i < 60 * 6; i++) {
      const x0 = m.x, y0 = m.y;
      m.update(DT, p, dlr);
      trace.push({ t: (i + 1) * DT, v: Math.hypot(m.x - x0, m.y - y0) / DT, dx: m.x - c.x, dy: m.y - c.y });
    }
    const i0 = trace.findIndex((r) => r.v > 100);
    const t0 = trace[i0].t;
    verifie(`chariot fou ${nomSens} : télégraphe de ${t0.toFixed(2)} s avant la charge (0,5 s)`, t0 > 0.45 && t0 < 0.62);
    verifie(`chariot fou ${nomSens} : garé et immobile pendant le télégraphe`, trace.filter((r) => r.t < t0 - 0.02).every((r) => r.v < 1));
    let i1 = i0;
    while (i1 < trace.length && trace[i1].v > 100) i1++;
    const charge = trace.slice(i0, i1);
    const vMax = Math.max(...charge.map((r) => r.v));
    verifie(`chariot fou ${nomSens} : vitesse de charge ${vMax.toFixed(0)} px/s (190)`, vMax > 180 && vMax < 200);
    const fin = charge[charge.length - 1];
    verifie(`chariot fou ${nomSens} : portée ${Math.abs(fin.dy).toFixed(1)} px puis freinage (200)`, Math.abs(fin.dy) > 197 && Math.abs(fin.dy) < 207 && Math.sign(fin.dy) === sens);
    verifie(`chariot fou ${nomSens} : charge verrouillée sur l'axe nord-sud (aucune dérive en x)`, charge.every((r) => Math.abs(r.dx) < 0.01));
    // Récupération de 1,2 s après la charge ; Poulpette étant encore à portée, elle est suivie du télégraphe (0,5 s) de la charge suivante
    let i2 = i1;
    while (i2 < trace.length && trace[i2].v < 1) i2++;
    const repos = trace[i2].t - trace[i1].t;
    verifie(`chariot fou ${nomSens} : immobile ${repos.toFixed(2)} s après la charge (récupération 1,2 s + télégraphe 0,5 s)`, i2 < trace.length && repos > 1.6 && repos < 1.85);
  }
  // Dégâts : 2 en charge, 1 au contact (garé)
  {
    const c = centre(2, 20);
    const m = new Monster("chariot_fou", c.x, c.y);
    const p = joueur(c.x, c.y + 90);
    for (let i = 0; i < 60 * 2; i++) m.update(DT, p, dlr);
    verifie(`chariot fou : 2 dégâts en charge (vus : ${[...new Set(p.hits)].join(",")})`, p.hits.includes(2));
    const m2 = new Monster("chariot_fou", c.x, c.y);
    const p2 = joueur(c.x + 26, c.y);
    m2.update(DT, p2, dlr);
    verifie(`chariot fou : 1 dégât au contact hors charge (${p2.hits.join(",")})`, p2.hits.length === 1 && p2.hits[0] === 1);
  }
  // Charge contre un mur : s'arrête net, jamais dans une tuile solide
  {
    const c = centre(2, 40);
    const m = new Monster("chariot_fou", c.x, c.y);
    const p = joueur(c.x, c.y + 100);
    let mur = 0;
    for (let i = 0; i < 60 * 8; i++) {
      m.update(DT, p, dlr);
      if (dlr.collides(m.x, m.y, 20)) mur++;
    }
    verifie("chariot fou : la charge s'arrête au mur sud, jamais dans une tuile solide", mur === 0 && m.y < 43 * T);
  }
}

// 1e. SaveManager : migration v9 -> v10, sanitizeCapDlr, cartes et objets nouveaux
{
  const stock = new Map();
  globalThis.localStorage = {
    getItem: (k) => (stock.has(k) ? stock.get(k) : null),
    setItem: (k, v) => stock.set(k, String(v)),
    removeItem: (k) => stock.delete(k)
  };
  const base = (over) => ({
    version: 9,
    currentMap: "luxembourg",
    player: { x: 300, y: 400, hp: 9, level: 5, xp: 260 },
    inventory: { terrine: 1, coquillage: 7, cle_appartement: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 }
    },
    nodesTaken: { "guilis:huitre:0": 1000 },
    spawnsKilled: { "luxembourg:2": 2000 },
    flags: { talkedTo: ["marmotte", "dede:bus_unlocked"], seenSkillToast: true, boatUnlocked: true, seen: ["boat:depart", "luxembourg:arrival"] },
    settings: { sound: false, vibration: true },
    savedAt: "2026-01-01T00:00:00.000Z",
    ...over
  });
  const sm = new M.SaveManager();
  stock.set("poulpette_save", JSON.stringify(base()));
  const v10 = sm.load();
  verifie("SAVE_VERSION vaut 11 (v10 = DLR, migrée vers v11 au chargement)", M.SAVE_VERSION === 11);
  verifie("Migration v9 -> v10 : capDlr par défaut", JSON.stringify(v10?.quests.capDlr) === JSON.stringify({ stage: "none", step: 0, kehrbots: 0, chariots: 0 }), JSON.stringify(v10?.quests.capDlr));
  verifie(
    "Migration v9 -> v10 : progression intacte",
    v10?.version === 11 && v10.player.level === 5 && v10.player.xp === 260 && v10.inventory.terrine === 1 && v10.inventory.coquillage === 7 && v10.inventory.cle_appartement === 1 &&
      v10.quests.capLuxembourg.step === 5 && v10.quests.capNormandie.step === 4 && v10.currentMap === "luxembourg" && v10.spawnsKilled["luxembourg:2"] === 2000 && v10.nodesTaken["guilis:huitre:0"] === 1000 &&
      v10.flags.talkedTo.includes("dede:bus_unlocked") && v10.flags.seen.includes("luxembourg:arrival")
  );
  // v10 : compteurs cohérents, valeurs aberrantes ramenées dans les bornes
  const v10b = (capDlr, more = {}) => {
    stock.set("poulpette_save", JSON.stringify(base({ version: 10, quests: { ...base().quests, capDlr }, ...more })));
    return sm.load();
  };
  let q = v10b({ stage: "active", step: 2, kehrbots: 3, chariots: 1 })?.quests.capDlr;
  verifie("capDlr : étape 2 et compteurs conservés", q?.step === 2 && q.kehrbots === 3 && q.chariots === 1, JSON.stringify(q));
  q = v10b({ stage: "active", step: 3, kehrbots: 0, chariots: 0 })?.quests.capDlr;
  verifie("capDlr : étape 3 (carte nettoyée) => compteurs pleins 4/2", q?.kehrbots === M.DLR_KEHRBOTS && q.chariots === M.DLR_CHARIOTS, JSON.stringify(q));
  q = v10b({ stage: "active", step: 99, kehrbots: 99, chariots: -5 })?.quests.capDlr;
  verifie("capDlr : valeurs aberrantes bornées (étape <= 5)", q?.step === 5 && q.kehrbots === 4 && q.chariots === 2, JSON.stringify(q));
  q = v10b({ stage: "none", step: 3, kehrbots: 2, chariots: 1 })?.quests.capDlr;
  verifie("capDlr : « pas commencée » remet tout à zéro", q?.step === 0 && q.kehrbots === 0 && q.chariots === 0, JSON.stringify(q));
  q = v10b({ stage: "active", step: 0, kehrbots: 1, chariots: 0 })?.quests.capDlr;
  verifie("capDlr : active à l'étape 0 -> étape 1", q?.step === 1 && q.kehrbots === 1, JSON.stringify(q));
  q = v10b(undefined)?.quests.capDlr;
  verifie("capDlr : champ absent en v10 -> valeurs par défaut", q?.stage === "none" && q.step === 0, JSON.stringify(q));
  for (const carte of ["dlr", "laboMecatronique", "airbnbHumide"]) {
    const s = v10b({ stage: "none", step: 0, kehrbots: 0, chariots: 0 }, { currentMap: carte });
    verifie(`currentMap « ${carte} » accepté`, s?.currentMap === carte);
  }
  const inconnue = v10b({ stage: "none", step: 0, kehrbots: 0, chariots: 0 }, { currentMap: "carte_inconnue" });
  verifie("currentMap inconnue ramenée à guilis", inconnue?.currentMap === "guilis");
  const inv = v10b({ stage: "none", step: 0, kehrbots: 0, chariots: 0 }, { inventory: { cle_airbnb: 1, pc_minecraft: 1, objet_inconnu: 3 } });
  verifie("Inventaire : cle_airbnb et pc_minecraft acceptés, objet inconnu écarté", inv?.inventory.cle_airbnb === 1 && inv.inventory.pc_minecraft === 1 && !("objet_inconnu" in (inv?.inventory ?? {})), JSON.stringify(inv?.inventory));
  verifie("Objets : clé de quête unique, PC légendaire unique", M.ITEMS.cle_airbnb.unique === true && !M.ITEMS.cle_airbnb.legendary && M.ITEMS.pc_minecraft.legendary === true);
  const spk = v10b({ stage: "active", step: 2, kehrbots: 1, chariots: 0 }, { spawnsKilled: { "dlr:0": 5000, "dlr:4": 6000 } });
  verifie("spawnsKilled « dlr:<indice> » conservé", spk?.spawnsKilled["dlr:0"] === 5000 && spk.spawnsKilled["dlr:4"] === 6000);
  q = v10b({ stage: "active", step: 2, kehrbots: M.DLR_KEHRBOTS, chariots: M.DLR_CHARIOTS })?.quests.capDlr;
  verifie("capDlr : étape 2 avec compteurs pleins promue à l'étape 3 (pas de quête bloquée)", q?.step === 3, JSON.stringify(q));
  const vestes = v10b({ stage: "none", step: 0, kehrbots: 0, chariots: 0 }, { inventory: { cle_appartement: 1, veste_choupisson: 5 } });
  verifie("Inventaire : la veste de Choupisson (objet unique) est plafonnée à 1 à la lecture", vestes?.inventory.veste_choupisson === 1 && M.ITEMS.veste_choupisson.unique === true && M.ITEMS.veste_choupisson.legendary === true, JSON.stringify(vestes?.inventory));
}

// =============================================================================
// PARTIE 2 : Chromium
// =============================================================================
console.log("--- Partie 2 : jeu dans Chromium (émulation téléphone) ---");
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

const VUES_BASE = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint"];
function sauvegarde(over = {}) {
  const { capDlr, ...reste } = over;
  const s = {
    version: 10,
    currentMap: "luxembourg",
    player: { x: dlr.spawn.x, y: dlr.spawn.y, hp: 20, level: 5, xp: 200 },
    inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "none", step: 0, kehrbots: 0, chariots: 0 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: [...VUES_BASE]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString(),
    ...reste
  };
  // `capDlr` l'emporte toujours, même quand `reste.quests` vient d'une autre sauvegarde
  if (capDlr) s.quests = { ...s.quests, capDlr };
  return s;
}
const vuesDlr = [...VUES_BASE, "map:dlr", "map:laboMecatronique", "dlr:arrival"];

let p;
let ctxCourant;
async function ouvre(save, debug = { god: true, freezeMonsters: true, overlay: true }, attente = 1500) {
  ctxCourant = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctxCourant.addInitScript(
    ([sv, dbg]) => {
      if (!localStorage.getItem("poulpette_save") && sv) localStorage.setItem("poulpette_save", JSON.stringify(sv));
      if (!localStorage.getItem("poulpette_debug")) localStorage.setItem("poulpette_debug", JSON.stringify(dbg));
      // Lit l'état dans l'overlay /debug et garde trace des textes dessinés.
      window.__seen = new Set();
      const ft = CanvasRenderingContext2D.prototype.fillText;
      CanvasRenderingContext2D.prototype.fillText = function (t, x, y, w) {
        if (typeof t === "string") {
          window.__seen.add(t);
          if (t.includes("toucher pour continuer")) window.__dlgAt = performance.now();
          if (t === "Porte fermée") {
            const now = performance.now();
            if (now - (window.__porteAt || -1e9) > 600) window.__porteShows = (window.__porteShows || 0) + 1;
            window.__porteAt = now;
          }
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
async function ferme() {
  await lache();
  await ctxCourant.close();
}

const etat = () => p.evaluate(() => window.__st);
const pause = (ms) => p.waitForTimeout(ms);
const lireSave = () => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
const dialogueOuvert = () => p.evaluate(() => performance.now() - (window.__dlgAt || -1e9) < 220);
const porteAffichages = () => p.evaluate(() => window.__porteShows || 0);
const texteVu = (fragment) => p.evaluate((f) => [...window.__seen].some((s) => s.includes(f)), fragment);

async function attendCarte(id, ms = 5000) {
  const t0 = Date.now();
  while (Date.now() - t0 < ms) {
    if ((await etat())?.map === id) return true;
    await pause(100);
  }
  return false;
}
/** Ferme un dialogue par des taps (un tap = une réplique), jamais un tap de trop. */
async function fermeDialogue(max = 14) {
  for (let i = 0; i < max; i++) {
    if (!(await dialogueOuvert())) return i;
    await p.mouse.click(600, 90);
    await pause(260);
  }
  return max;
}

// Joystick : appui à gauche de l'écran (hors boutons), déplacement = direction.
const ORIG = { x: 140, y: 300 };
let enAppui = false;
async function joystick(dx, dy, mag) {
  const n = Math.hypot(dx, dy) || 1;
  if (!enAppui) { await p.mouse.move(ORIG.x, ORIG.y); await p.mouse.down(); enAppui = true; }
  await p.mouse.move(ORIG.x + (dx / n) * 48 * mag, ORIG.y + (dy / n) * 48 * mag);
}
async function lache() {
  if (enAppui) { await p.mouse.up(); enAppui = false; }
}
/** Marche jusqu'à `cible` (px monde) en suivant le BFS de la vraie carte. S'arrête si la carte change ou (option) si un dialogue s'ouvre. */
async function marcheVers(cible, { tol = 5, max = 45000, arretSurDialogue = false, carteBfs = null } = {}) {
  const t0 = Date.now();
  let s = await etat();
  const chemin = bfs(carteBfs || CARTES[s.map], s, cible);
  if (!chemin) return { ok: false, s };
  chemin.push({ x: cible.x, y: cible.y });
  let i = 0;
  const depart = s.map;
  while (i < chemin.length && Date.now() - t0 < max) {
    s = await etat();
    if (s.map !== depart) break;
    if (arretSurDialogue && (await dialogueOuvert())) break;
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

/** Centre (pixels CSS) du nuage de pixels d'une couleur exacte dans une capture. */
function centreCouleur(buf, hex) {
  const { width, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let sx = 0, sy = 0, n = 0;
  for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
    if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) {
      sx += i % width; sy += Math.floor(i / width); n++;
    }
  }
  return n > 20 ? { x: sx / n / DPR, y: sy / n / DPR, n } : null;
}
/** Nombre de pixels d'une couleur exacte dans un carré (pixels CSS) centré sur `c`, ou dans tout l'écran si `c` est nul. */
function compte(buf, hex, c = null, demi = 0) {
  const { width, height, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  const x0 = c ? Math.max(0, Math.round((c.x - demi) * DPR)) : 0, x1 = c ? Math.min(width, Math.round((c.x + demi) * DPR)) : width;
  const y0 = c ? Math.max(0, Math.round((c.y - demi) * DPR)) : 0, y1 = c ? Math.min(height, Math.round((c.y + demi) * DPR)) : height;
  let n = 0;
  for (let y = y0; y < y1; y++) for (let x = x0; x < x1; x++) {
    const q = (y * width + x) * 4;
    if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) n++;
  }
  return n;
}
/**
 * Tape au centre d'une couleur repérée à l'écran ; renvoie vrai si elle a été
 * trouvée. `hex` peut être une liste : la première couleur présente l'emporte
 * (couleur de la carte peinte, puis celle du placeholder).
 */
async function tapeCouleur(hex, nomShot) {
  const buf = await p.screenshot({ path: `${OUT}/${nomShot}.png` });
  let c = null;
  for (const h of [].concat(hex)) { c = centreCouleur(buf, h); if (c) break; }
  if (!c) { erreurs.push(`${nomShot}: couleur ${[].concat(hex).join("/")} introuvable à l'écran`); return false; }
  await p.mouse.click(c.x, c.y);
  await pause(350);
  return true;
}

// Carte du monde : ancre d'un marqueur en pixels CSS (mêmes formules que Game.resize + WorldMapPanel.draw)
// Le zoom dépend de la densité RÉELLE du canvas : si la machine rame, le jeu ramène sa densité de
// 2,625 à 2 (Game.start, repli de performance) et le zoom entier passe de 3/2,625 à 3/2 — les ancres
// calculées une fois pour 2,625 tombaient alors à côté du marqueur (cause des échecs de la section F
// sur une machine lente). `calibre()` relit la densité effective et recalcule SC et les ancres ;
// à appeler juste avant chaque capture ou clic qui s'en sert.
let SC = 1;
let ANC_LUX = { x: 0, y: 0 };
let ANC_DLR = { x: 0, y: 0 };
async function calibre() {
  const dpr = await p.evaluate(() => {
    const c = document.querySelector("canvas");
    return c ? c.width / window.innerWidth : 0;
  });
  const d = dpr > 0 ? dpr : DPR;
  SC = Math.max(1, Math.round((VP.height * d) / 320)) / d;
  const offX = Math.round((VP.width / SC - 960) / 2);
  const offY = Math.round((VP.height / SC - 432) / 2);
  const ancre = (ax, ay) => ({ x: (offX + ax) * SC, y: (offY + ay) * SC });
  ANC_LUX = ancre(510, 300);
  ANC_DLR = ancre(637, 288);
}
const BTN_VOYAGE = { x: VP.width - 200 - 20 + 100, y: VP.height - 46 - 16 + 23 };
const CREME = "f7eecb"; // médaillon crème des marqueurs livrés
// Le marqueur de DLR est livré (map_marker_dlr) : son médaillon est crème comme les autres ;
// avant sa livraison, la pastille placeholder était grise (9aa0a6).

// ---------------------------------------------------------------------------
// A. Migration v9 -> v10 dans le navigateur, progression intacte
console.log("A. Migration v9 -> v10");
{
  const v9 = sauvegarde({ version: 9, currentMap: "luxembourg", player: { x: 11.5 * T, y: 36 * T, hp: 12, level: 5, xp: 500 }, inventory: { terrine: 1, coquillage: 7, cle_appartement: 1 } });
  delete v9.quests.capDlr; // n'existait pas en v9
  v9.spawnsKilled = { "luxembourg:0": Date.now() };
  await ouvre(v9, { god: true, freezeMonsters: true, overlay: true });
  await pause(6200); // autosave inconditionnelle (AUTOSAVE_INTERVAL = 5 s)
  const sv = await lireSave();
  verifie("A. version 11 écrite", sv.version === 11, String(sv.version));
  verifie("A. capDlr par défaut", JSON.stringify(sv.quests?.capDlr) === JSON.stringify({ stage: "none", step: 0, kehrbots: 0, chariots: 0 }), JSON.stringify(sv.quests?.capDlr));
  verifie(
    "A. progression intacte (niveau, XP, sac, quêtes, monstre mort)",
    sv.player?.level === 5 && sv.player?.xp === 500 && sv.inventory?.terrine === 1 && sv.inventory?.coquillage === 7 && sv.inventory?.cle_appartement === 1 &&
      sv.quests?.capLuxembourg?.step === 5 && sv.quests?.capNormandie?.step === 4 && sv.quests?.welcome?.stage === "done" && (sv.spawnsKilled?.["luxembourg:0"] ?? 0) > 0,
    JSON.stringify({ player: sv.player, inv: sv.inventory })
  );
  await ferme();
}

// ---------------------------------------------------------------------------
// B. Carte du monde : une destination débloquée est visible de partout (DLR depuis Normandie
//    comprise) ; tant qu'elle n'est pas débloquée, elle n'apparaît nulle part
console.log("B. Carte du monde");
{
  const busNormandie = { x: 48.5 * T, y: 24.5 * T }; // Normandie.BUS_TILE (48, 24)
  await ouvre(sauvegarde({ currentMap: "normandie", player: { x: busNormandie.x, y: busNormandie.y, hp: 20, level: 5, xp: 200 } }));
  await pause(800); // portalLock (0,4 s) + déclenchement du portail
  await calibre();
  const buf = await p.screenshot({ path: `${OUT}/dlr-carte-depuis-normandie.png` });
  const lux = compte(buf, CREME, ANC_LUX, 16 * SC);
  verifie("B. depuis Normandie, la carte du monde est ouverte (marqueur de Luxembourg-Ville)", lux > 300, `${lux} px crème`);
  const dlrNorm = compte(buf, CREME, ANC_DLR, 20 * SC);
  verifie("B. depuis Normandie, DLR (débloquée) est visible sur la carte du monde", dlrNorm > 300, `${dlrNorm} px crème`);
  await ferme();
}
{
  // Même départ, mais « Cap sur le Luxembourg » pas assez avancée : DLR reste cachée (revealOnly)
  const busNormandie = { x: 48.5 * T, y: 24.5 * T };
  const sv = sauvegarde({ currentMap: "normandie", player: { x: busNormandie.x, y: busNormandie.y, hp: 20, level: 5, xp: 200 } });
  sv.quests.capLuxembourg = { stage: "active", step: 4 };
  await ouvre(sv);
  await pause(800);
  await calibre();
  const buf = await p.screenshot({ path: `${OUT}/dlr-carte-depuis-normandie-verrouillee.png` });
  const lux = compte(buf, CREME, ANC_LUX, 16 * SC);
  const dlrCachee = compte(buf, CREME, ANC_DLR, 20 * SC);
  verifie("B. DLR non débloquée : la carte du monde est ouverte (Luxembourg-Ville visible)", lux > 300, `${lux} px crème`);
  verifie("B. DLR non débloquée : DLR n'apparaît pas", dlrCachee === 0, `${dlrCachee} px`);
  await ferme();
}
{
  // Départ : sur le bus de la Gare centrale (Luxembourg), DLR débloquée par capLuxembourg.step >= 5 (dérivé au chargement)
  await ouvre(sauvegarde({ currentMap: "luxembourg", player: { x: 11.5 * T, y: 38 * T, hp: 20, level: 5, xp: 200 } }));
  await pause(800);
  await calibre();
  const buf = await p.screenshot({ path: `${OUT}/dlr-carte-depuis-luxembourg.png` });
  const n = compte(buf, CREME, ANC_DLR, 20 * SC);
  verifie("B. depuis Luxembourg-Ville, DLR est sur la carte du monde (marqueur dessiné)", n > 300, `${n} px`);
  await p.mouse.click(ANC_DLR.x, ANC_DLR.y);
  await pause(300);
  await p.screenshot({ path: `${OUT}/dlr-carte-selectionnee.png` });
  await p.mouse.click(BTN_VOYAGE.x, BTN_VOYAGE.y);
  await pause(1500); // fondu (0,9 s) + arrivée
  const arrive = await attendCarte("dlr", 3000);
  verifie("B. Luxembourg -> DLR en bus : arrivée à DLR", arrive, JSON.stringify(await etat()));
  const ferm = await fermeDialogue();
  await pause(500);
  const sv = await lireSave();
  verifie(
    "B. « Cap sur DLR » se lance à l'arrivée (étape 1, compteurs à 0)",
    sv.quests?.capDlr?.stage === "active" && sv.quests.capDlr.step === 1 && sv.quests.capDlr.kehrbots === 0 && sv.quests.capDlr.chariots === 0,
    JSON.stringify(sv.quests?.capDlr)
  );
  verifie("B. arrivée mémorisée (flag dlr:arrival), dialogue de 2 répliques", sv.flags?.seen?.includes("dlr:arrival") && ferm === 2, `${ferm} taps ; ${JSON.stringify(sv.flags?.seen)}`);
  const s = await etat();
  verifie("B. Poulpette arrive à côté de l'arrêt de bus", s?.map === "dlr" && Math.abs(s.x - dlr.spawn.x) < 40 && Math.abs(s.y - dlr.spawn.y) < 40, JSON.stringify(s));
  await p.screenshot({ path: `${OUT}/dlr-arrivee.png` });
  await ferme();
}

// ---------------------------------------------------------------------------
// C. Marche jusqu'à la porte du labo, Christof, sortie
console.log("C. Labo et Christof");
{
  await ouvre(sauvegarde({ currentMap: "dlr", capDlr: { stage: "active", step: 1, kehrbots: 0, chariots: 0 }, flags: { talkedTo: ["marmotte", "dede:bus_unlocked"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr } }));
  let s = await etat();
  verifie("C. départ à l'arrêt de bus de DLR", s?.map === "dlr", JSON.stringify(s));
  await p.screenshot({ path: `${OUT}/dlr-carte.png` });
  await marcheVers({ x: laboB.doorX, y: laboB.doorY - 4 });
  verifie("C. marche jusqu'au portail : entrée dans le Laboratoire mécatronique", await attendCarte("laboMecatronique", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await p.screenshot({ path: `${OUT}/dlr-labo.png` });
  // Christof, près du bras robotique : blouse blanche (placeholder #f2f2ee)
  await marcheVers({ x: labo.christofSpot.x, y: labo.christofSpot.y + 1.4 * T });
  const tape = await tapeCouleur("f2f2ee", "dlr-christof");
  verifie("C. Christof repéré et tapé", tape);
  const taps = await fermeDialogue();
  await pause(400);
  let sv = await lireSave();
  verifie("C. rencontre de Christof : dialogue de 5 répliques", taps === 5, `${taps} taps`);
  verifie("C. « Cap sur DLR » étape 2, flag christof:met", sv.quests?.capDlr?.step === 2 && sv.flags?.talkedTo?.includes("christof:met"), JSON.stringify(sv.quests?.capDlr));
  verifie("C. la réplique de Poulpette (gag voulu) est bien à l'écran", await texteVu("Dou you no ife chatChoux ize ici"));
  // Deuxième tap : rappel avec les compteurs, aucun changement d'état
  await tapeCouleur("f2f2ee", "dlr-christof-rappel");
  const taps2 = await fermeDialogue();
  sv = await lireSave();
  verifie("C. Christof rappelle la condition (Kehrbots 0/4, Chariots fous 0/2), étape inchangée", taps2 === 1 && sv.quests?.capDlr?.step === 2 && (await texteVu("Kehrbots : 0/4")), `${taps2} taps`);
  // Objets d'ambiance du labo : la vitrine se laisse taper
  await marcheVers({ x: labo.props.find((q) => q.id === "vitrine").x, y: labo.props.find((q) => q.id === "vitrine").y + 1.2 * T });
  if (await tapeCouleur(["d5dadd", "9fc6d6"], "dlr-vitrine")) verifie("C. la vitrine du Kehrbot démonté répond", (await fermeDialogue()) === 1 && (await texteVu("Kehrbot")));
  // Sortie : retour devant la porte du labo
  await marcheVers({ x: labo.spawn.x, y: (labo.height - 1 + 0.5) * T });
  verifie("C. sortie du labo : retour à DLR", await attendCarte("dlr", 4000), JSON.stringify(await etat()));
  await pause(600);
  s = await etat();
  verifie("C. retour devant la porte du labo", Math.abs(s.x - laboB.outsideSpawn.x) < 20 && Math.abs(s.y - laboB.outsideSpawn.y) < 20, JSON.stringify(s));
  await ferme();
}

// ---------------------------------------------------------------------------
// D. Table de pique-nique, porte de l'AirBnb humide, PC avec Minecraft
console.log("D. Clé, porte et PC");
{
  await ouvre(sauvegarde({ currentMap: "dlr", capDlr: { stage: "active", step: 1, kehrbots: 0, chariots: 0 }, flags: { talkedTo: ["marmotte", "dede:bus_unlocked"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr } }));
  // 1. Sans la clé : la porte reste fermée, dialogue « Porte fermée » une seule fois
  await marcheVers(airbnbB.outsideSpawn, { arretSurDialogue: true });
  await pause(500);
  verifie("D. sans clé, s'approcher de la porte de l'AirBnb affiche « Porte fermée »", (await dialogueOuvert()) && (await porteAffichages()) === 1, String(await porteAffichages()));
  await p.screenshot({ path: `${OUT}/dlr-porte-fermee.png` });
  await fermeDialogue();
  await joystick(0, -1, 1);
  await pause(1500);
  await lache();
  await pause(400);
  let s = await etat();
  verifie("D. la porte reste fermée sans clé (toujours à DLR)", s.map === "dlr" && s.tile !== "DoorAirbnb", JSON.stringify(s));
  // 2. La table de pique-nique donne la clé
  await marcheVers({ x: dlr.picnicTable.x, y: dlr.picnicTable.y + 1.05 * T });
  const tape = await tapeCouleur("a8763e", "dlr-table");
  const taps = await fermeDialogue();
  await pause(500);
  let sv = await lireSave();
  verifie("D. la table de pique-nique donne la clé de l'AirBnb humide", tape && taps === 2 && sv.inventory?.cle_airbnb === 1, `${taps} taps ; ${JSON.stringify(sv.inventory)}`);
  // 3. Le même tap ensuite : rien de plus (une seule clé)
  await tapeCouleur("a8763e", "dlr-table-vide");
  await fermeDialogue();
  sv = await lireSave();
  verifie("D. la clé ne se ramasse qu'une fois", sv.inventory?.cle_airbnb === 1);
  // 4. La porte s'ouvre : entrée dans l'AirBnb humide
  await marcheVers({ x: airbnbB.doorX, y: airbnbB.doorY }, { carteBfs: dlrOuvert });
  verifie("D. avec la clé, la porte s'ouvre : entrée dans l'AirBnb humide", await attendCarte("airbnbHumide", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await p.screenshot({ path: `${OUT}/dlr-airbnb.png` });
  verifie("D. aucun second « Porte fermée » une fois la clé prise", (await porteAffichages()) === 1, String(await porteAffichages()));
  // 5. Le PC avec Minecraft, une seule fois
  await marcheVers({ x: airbnb.deskPickup.x, y: airbnb.deskPickup.y + T });
  const tapePc = await tapeCouleur(["a09074", "6a5a48"], "dlr-bureau");
  const tapsPc = await fermeDialogue();
  await pause(500);
  sv = await lireSave();
  verifie("D. le bureau donne le PC avec Minecraft (objet légendaire unique)", tapePc && tapsPc === 2 && sv.inventory?.pc_minecraft === 1, `${tapsPc} taps ; ${JSON.stringify(sv.inventory)}`);
  await tapeCouleur(["a09074", "6a5a48"], "dlr-bureau-vide");
  const tapsPc2 = await fermeDialogue();
  sv = await lireSave();
  verifie("D. le PC ne se ramasse qu'une fois (dialogue « déjà pris », pas de doublon)", tapsPc2 === 1 && sv.inventory?.pc_minecraft === 1 && (await texteVu("déjà pris le PC")), `${tapsPc2} taps`);
  // 6. Sortie : retour devant la porte de l'AirBnb
  await marcheVers({ x: airbnb.spawn.x, y: (airbnb.height - 1 + 0.5) * T });
  verifie("D. sortie de l'AirBnb : retour à DLR", await attendCarte("dlr", 4000), JSON.stringify(await etat()));
  await pause(500);
  // 7. Le Sac : la clé et le PC y sont, la quête est listée (aucune exception au dessin)
  await p.mouse.click(VP.width - 46, 46);
  await pause(500);
  await p.screenshot({ path: `${OUT}/dlr-sac.png` });
  await p.mouse.click(611, 84); // onglet « Quêtes »
  await pause(500);
  await p.screenshot({ path: `${OUT}/dlr-quetes.png` });
  await ferme();
}
// Rechargement : la porte reste ouverte (dérivé de l'inventaire, sans champ de plus)
{
  const inv = { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1 };
  await ouvre(sauvegarde({ currentMap: "dlr", inventory: inv, capDlr: { stage: "active", step: 1, kehrbots: 0, chariots: 0 }, flags: { talkedTo: ["marmotte", "dede:bus_unlocked"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr } }));
  await marcheVers(airbnbB.outsideSpawn, { carteBfs: dlrOuvert });
  await marcheVers({ x: airbnbB.doorX, y: airbnbB.doorY }, { carteBfs: dlrOuvert });
  verifie("D. clé déjà en poche au chargement : la porte est ouverte, sans dialogue", (await attendCarte("airbnbHumide", 4000)) && (await porteAffichages()) === 0, JSON.stringify(await etat()));
  await ferme();
}

// Correctif de la PR #50 : la veste de Choupisson (donnée avec la clé de l'appartement) ne s'empile plus à chaque chargement
console.log("D'. Veste de Choupisson : pas d'empilement au rechargement");
{
  // Sauvegarde d'avant la veste (clé sans veste) : la veste est rattrapée une fois, puis reste à 1 après chaque rechargement
  await ouvre(sauvegarde({ currentMap: "dlr", inventory: { dst_math: 1, terrine: 1, cle_appartement: 1 } }), { god: true, freezeMonsters: true, overlay: true }, 800);
  const veste = [];
  for (let i = 0; i < 4; i++) {
    await pause(5600); // autosave inconditionnelle (5 s)
    veste.push((await lireSave()).inventory?.veste_choupisson ?? 0);
    await p.reload({ waitUntil: "networkidle" });
    await pause(800);
  }
  verifie("Veste de Choupisson : 1 seule après 4 rechargements successifs", veste.every((n) => n === 1), JSON.stringify(veste));
  await ferme();
  // Une veste déjà empilée par l'ancien bug est ramenée à 1
  await ouvre(sauvegarde({ currentMap: "dlr", inventory: { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 3 } }), { god: true, freezeMonsters: true, overlay: true }, 800);
  await pause(5600);
  const sv = await lireSave();
  verifie("Veste de Choupisson : une pile de 3 (ancien bug) ramenée à 1", sv.inventory?.veste_choupisson === 1, JSON.stringify(sv.inventory));
  await ferme();
}

// ---------------------------------------------------------------------------
// E. Nettoyage des monstres : Kehrbot et Chariot fou chatouillés, compteurs, carte vide
console.log("E. Nettoyage des monstres");
const ATTAQUE = { x: VP.width - 70, y: VP.height - 70 };
const KEHRBOT = "d5dadd";
const CHARIOT = "e0a92b";
const TRICHES = { god: true, oneHit: true, overlay: true };
const TRICHES_FIGEES = { god: true, oneHit: true, freezeMonsters: true, overlay: true };
{
  // Kehrbot 0 (nord-ouest du labo) : dernier de la série (compteur 3/4, Chariots déjà 2/2).
  // Monstre figé (déterministe) : Poulpette à 36 px, à portée de coup.
  const k0 = centre(SPAWNS[0].tx, SPAWNS[0].ty);
  const depart = { x: k0.x + 36, y: k0.y };
  verifie("E. position de départ libre à 36 px du Kehrbot", !dlr.collides(depart.x, depart.y, R));
  const save = sauvegarde({
    currentMap: "dlr",
    player: { x: depart.x, y: depart.y, hp: 20, level: 5, xp: 200 },
    capDlr: { stage: "active", step: 2, kehrbots: 3, chariots: 2 },
    flags: { talkedTo: ["marmotte", "dede:bus_unlocked", "christof:met"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr }
  });
  await ouvre(save, TRICHES_FIGEES, 1500);
  const avant = compte(await p.screenshot({ path: `${OUT}/dlr-kehrbot-avant.png` }), KEHRBOT);
  verifie("E. le Kehrbot est dessiné (placeholder rond gris clair)", avant > 150, `${avant} px`);
  // Coups d'épée jusqu'à ce que le compteur monte
  let tue = false;
  for (let i = 0; i < 10 && !tue; i++) {
    await p.mouse.click(ATTAQUE.x, ATTAQUE.y);
    await pause(380);
    tue = (await lireSave()).quests?.capDlr?.kehrbots === 4;
  }
  const sv = await lireSave();
  verifie("E. le Kehrbot est chatouillé : compteur 4/4", tue, JSON.stringify(sv.quests?.capDlr));
  verifie(
    "E. compteurs pleins : la carte est nettoyée (étape 3), point mort mémorisé sous dlr:0",
    sv.quests?.capDlr?.step === 3 && sv.quests.capDlr.kehrbots === 4 && sv.quests.capDlr.chariots === 2 && (sv.spawnsKilled?.["dlr:0"] ?? 0) > 0,
    JSON.stringify({ q: sv.quests?.capDlr, k: sv.spawnsKilled })
  );
  verifie("E. l'XP du Kehrbot est créditée (12)", sv.player?.xp >= 212, String(sv.player?.xp));
  verifie("E. « Mise en veille… » affiché à sa défaite", await texteVu("Mise en veille"));
  const apres = compte(await p.screenshot({ path: `${OUT}/dlr-kehrbot-apres.png` }), KEHRBOT);
  verifie("E. plus aucun Kehrbot à l'écran", apres === 0, `${apres} px`);
  await pause(300);
  await ferme();
  // Rechargement (étape 3) : la carte reste vide, aucun respawn
  const rech = sauvegarde({ ...save, currentMap: "dlr", player: sv.player, capDlr: sv.quests.capDlr, spawnsKilled: sv.spawnsKilled, flags: sv.flags, inventory: sv.inventory });
  await ouvre(rech, { god: true, overlay: true }, 1500);
  const vide = compte(await p.screenshot({ path: `${OUT}/dlr-carte-nettoyee.png` }), KEHRBOT);
  verifie("E. au rechargement (étape 3), DLR reste sans Kehrbot", vide === 0, `${vide} px`);
  await ferme();
  // Témoin : à l'étape 2 (compteurs pas pleins), le même Kehrbot est bien là
  await ouvre(sauvegarde({ ...save, currentMap: "dlr", capDlr: { stage: "active", step: 2, kehrbots: 3, chariots: 2 } }), { god: true, freezeMonsters: true, overlay: true }, 1500);
  const temoin = compte(await p.screenshot(), KEHRBOT);
  verifie("E. témoin : à l'étape 2, le Kehrbot est présent (respawn normal pendant la quête)", temoin > 150, `${temoin} px`);
  await ferme();
}
{
  // Chariot fou du nord : il fonce le long de la route ; Poulpette, à 34 px de sa voie et 100 px plus
  // au sud, le chatouille au passage. À 100 px de sa position de repos (200 px de charge), il la
  // détecte de nouveau (< 140 px) : il repasse devant elle à chaque cycle, dans un sens puis dans l'autre.
  const c0 = centre(SPAWNS[4].tx, SPAWNS[4].ty);
  const depart = { x: c0.x + 34, y: c0.y + 100 };
  verifie("E. position de départ libre au bord de la route", !dlr.collides(depart.x, depart.y, R));
  await ouvre(
    sauvegarde({
      currentMap: "dlr",
      player: { x: depart.x, y: depart.y, hp: 20, level: 5, xp: 200 },
      capDlr: { stage: "active", step: 2, kehrbots: 0, chariots: 0 },
      flags: { talkedTo: ["marmotte", "dede:bus_unlocked", "christof:met"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr }
    }),
    TRICHES,
    600
  );
  const buf = await p.screenshot({ path: `${OUT}/dlr-chariot-garé.png` });
  verifie("E. le Chariot fou est dessiné (rectangle jaune aux feux)", compte(buf, CHARIOT) > 150, `${compte(buf, CHARIOT)} px`);
  let tue = false;
  for (let i = 0; i < 60 && !tue; i++) {
    if (i % 4 === 0) { await joystick(-1, 0, 0.3); await pause(60); await lache(); }
    await p.mouse.click(ATTAQUE.x, ATTAQUE.y);
    await pause(330); // un peu plus que la durée d'un coup (0,3 s)
    tue = (await lireSave()).quests?.capDlr?.chariots === 1;
  }
  const sv = await lireSave();
  verifie("E. le Chariot fou est chatouillé : compteur 1/2, Kehrbots inchangés", tue && sv.quests.capDlr.kehrbots === 0 && sv.quests.capDlr.step === 2, JSON.stringify(sv.quests?.capDlr));
  verifie("E. mort du Chariot fou mémorisée sous dlr:4", (sv.spawnsKilled?.["dlr:4"] ?? 0) > 0, JSON.stringify(sv.spawnsKilled));
  verifie("E. « Arrêt d'urgence ! » affiché à sa défaite", await texteVu("Arrêt d'urgence"));
  await ferme();
}

// ---------------------------------------------------------------------------
// F. Retour à Christof (étape 4), puis départ en bus (étape 5, Audun pas encore ouvert)
console.log("F. Christof, bus vers Audun-le-Tiche");
{
  const spot = labo.christofSpot;
  await ouvre(
    sauvegarde({
      currentMap: "laboMecatronique",
      player: { x: spot.x + T, y: spot.y, hp: 20, level: 5, xp: 200 },
      capDlr: { stage: "active", step: 3, kehrbots: 4, chariots: 2 },
      flags: { talkedTo: ["marmotte", "dede:bus_unlocked", "christof:met"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr }
    })
  );
  await tapeCouleur("f2f2ee", "dlr-christof-fin");
  const taps = await fermeDialogue();
  await pause(500);
  const sv = await lireSave();
  verifie("F. la carte nettoyée, Christof révèle Audun-le-Tiche : dialogue de 5 répliques", taps === 5 && (await texteVu("Audun-le-Tiche")), `${taps} taps`);
  verifie("F. « Cap sur DLR » étape 4, flag christof:audun, +15 XP", sv.quests?.capDlr?.step === 4 && sv.flags?.talkedTo?.includes("christof:audun") && sv.player?.xp === 215, JSON.stringify({ q: sv.quests?.capDlr, xp: sv.player?.xp }));
  await tapeCouleur("f2f2ee", "dlr-christof-repete");
  const taps2 = await fermeDialogue();
  verifie("F. ensuite Christof ne fait que répéter (1 réplique)", taps2 === 1);
  await ferme();
}
{
  // Bus de DLR : à pied depuis l'arrêt de bus, jusqu'à la tuile du bus
  await ouvre(
    sauvegarde({
      currentMap: "dlr",
      player: { x: dlr.busSpot.x, y: dlr.busSpot.y - 3 * T, hp: 20, level: 5, xp: 215 },
      capDlr: { stage: "active", step: 4, kehrbots: 4, chariots: 2 },
      flags: { talkedTo: ["marmotte", "dede:bus_unlocked", "christof:met", "christof:audun"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr }
    })
  );
  await marcheVers({ x: dlr.busSpot.x, y: dlr.busSpot.y }, { arretSurDialogue: true });
  await pause(900);
  verifie("F. marcher sur le bus de DLR ouvre le dialogue de départ", await dialogueOuvert());
  verifie("F. le bus annonce la direction Audun-le-Tiche (ligne ouverte)", await texteVu("direction Audun-le-Tiche"));
  const taps = await fermeDialogue();
  await pause(600);
  const sv = await lireSave();
  verifie("F. étape 5 atteinte (fin de ce tronçon), quête toujours active", taps === 1 && sv.quests?.capDlr?.step === 5 && sv.quests.capDlr.stage === "active", `${taps} taps ; ${JSON.stringify(sv.quests?.capDlr)}`);
  // La carte du monde s'est ouverte (Luxembourg-Ville visible, DLR où se trouve Poulpette)
  await calibre();
  const buf = await p.screenshot({ path: `${OUT}/dlr-carte-depuis-dlr.png` });
  verifie("F. la carte du monde s'ouvre depuis DLR (marqueur de Luxembourg-Ville)", compte(buf, CREME, ANC_LUX, 16 * SC) > 300, `${compte(buf, CREME, ANC_LUX, 16 * SC)} px`);
  verifie("F. DLR est là aussi (Poulpette y est)", compte(buf, CREME, ANC_DLR, 20 * SC) > 300);
  await p.mouse.click(ANC_LUX.x, ANC_LUX.y);
  await pause(300);
  await p.mouse.click(BTN_VOYAGE.x, BTN_VOYAGE.y);
  verifie("F. départ en bus : retour à Luxembourg-Ville", await attendCarte("luxembourg", 5000), JSON.stringify(await etat()));
  await pause(500);
  const sv2 = await lireSave();
  verifie("F. la sauvegarde suit (carte luxembourg, étape 5 conservée)", sv2.currentMap === "luxembourg" && sv2.quests?.capDlr?.step === 5, JSON.stringify({ m: sv2.currentMap, q: sv2.quests?.capDlr }));
  await ferme();
}
{
  // Étape 5 déjà atteinte : le bus ouvre directement la carte du monde, sans dialogue
  await ouvre(
    sauvegarde({
      currentMap: "dlr",
      player: { x: dlr.busSpot.x, y: dlr.busSpot.y - 3 * T, hp: 20, level: 5, xp: 215 },
      capDlr: { stage: "active", step: 5, kehrbots: 4, chariots: 2 },
      flags: { talkedTo: ["marmotte", "dede:bus_unlocked", "christof:met", "christof:audun"], seenSkillToast: true, boatUnlocked: true, seen: vuesDlr }
    })
  );
  await marcheVers({ x: dlr.busSpot.x, y: dlr.busSpot.y }, { arretSurDialogue: true });
  await pause(900);
  await calibre();
  const buf = await p.screenshot({ path: `${OUT}/dlr-bus-etape5.png` });
  verifie("F. à l'étape 5, le bus ouvre directement la carte du monde", !(await dialogueOuvert()) && (compte(buf, CREME, ANC_LUX, 16 * SC) > 300 || (await texteVu("Où va-t-on aujourd'hui"))));
  // (si la machine rame, le jeu ramène sa densité de 2,625 à 2 : le zoom change et ANC_LUX tombe à côté ; la carte est ouverte quand même)
  await ferme();
}

console.log(`\n${nOk} vérification(s) OK, ${echecs} échec(s)`);
verifie("Aucune erreur console/réseau", erreurs.length === 0, erreurs.join(" | "));
await b.close();
console.log(echecs === 0 ? "\nTOUT EST OK" : `\n${echecs} ECHEC(S)`);
process.exit(echecs === 0 ? 0 : 1);
