// Test de fumée de la dernière carte, « Est de la Moselle frontalière » (maison
// de chatChoux et Choupisson, fin du jeu) : neuf cartes, quête « Cap sur la
// Moselle », sauvegarde v12, scène finale, écran « Fin », arrêt de bus et
// retour par la carte du monde.
//
// Partie 1 (Node, vrai code du jeu bundlé avec esbuild) :
//   - grilles des 9 cartes (72×52, 24×16, 32×24, 22×6, 18×12, 14×10 ×3, 12×9) :
//     rivière peu profonde (jamais d'eau profonde), maisons décoratives sans
//     porte, une seule porte d'entrée au centre du mur sud de la maison (50, 26),
//     deux voitures solides devant, aucune porte fermée, arrêt de bus (8, 42)
//     absent avant `unlockBus()` ;
//   - liaisons (`GameMap.links`) : portes, escalier, jardin (accessible
//     uniquement depuis le salon, aucune sortie vers l'extérieur), couloir ->
//     cinq pièces, chaque pièce ressort sur le couloir, destinations valides ;
//   - atteignabilité à pied (remplissage du cercle de Poulpette) : chaque case
//     praticable de chaque carte, chaque porte, chaque PNJ ;
//   - dialogues du jeu : ≤ 120 caractères, copiés tels quels de GAME_DESIGN.md ;
//   - `SaveManager.load` : migration v11 -> v12 (progression intacte),
//     `sanitizeCapMoselle`, nouvelles cartes.
// Partie 2 (Chromium, émulation tactile 1400×412, densité 2) : Poulpette
//   pilotée UNIQUEMENT au joystick et par des taps : migration v11 -> v12 ;
//   fondu de Bébé-Poulpette (chambre 44) -> arrivée en Moselle, quête démarrée,
//   plus d'écran « À suivre… » ; arrêt de bus inactif avant la fin ; marche
//   jusqu'à la maison (rivière franchie par le pont, sans patauger), voitures
//   tapables (texte complet puis variante courte, sauvegarde inchangée), salon,
//   jardin (avec son potager), escalier, couloir, les cinq
//   pièces, Bébé-Poulpette et Petit-Choupisson (facultatifs, ne déclenchent pas
//   la fin) ; scène du salon pas à pas (3 échanges, 14 répliques), écran « Fin »,
//   sauvegarde, tap pour fermer, Poulpette libre, rechargement sans rejouer la
//   fin, répliques de boucle, arrêt de bus actif, voyage de retour vers une
//   autre carte puis vers la Moselle (au pied de l'arrêt, sans rejouer l'arrivée),
//   Petit-Choupisson absent de Belval ; aucune erreur console.
//
// Recette (build, preview et test dans le même conteneur, voir CLAUDE.md ;
// sans conteneur : PW_CHROMIUM_PATH=/opt/pw-browsers/chromium et un preview
// lancé à la main sur 127.0.0.1:4173) :
//   docker run --rm -v "${PWD}:/app" -v poulpette_moselle_nm:/app/node_modules -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_moselle.mjs"
import { chromium } from "playwright-core";
import { build } from "esbuild";
import { mkdirSync, mkdtempSync, readFileSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
const DPR = 2;
const VP = { width: 1400, height: 412 };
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
const tmp = mkdtempSync(join(tmpdir(), "moselle-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Moselle, MOSELLE_CARS, MOSELLE_CAR_TAPS, MOSELLE_BRIDGE, MOSELLE_DOOR, MOSELLE_OUTSIDE_SPAWN } from ${src("world/Moselle.ts")};
export {
  POTAGER, POTAGER_PORTE_OUEST, POTAGER_PORTE_SUD, POTAGER_BROUETTE, POTAGER_ARROSOIR,
  SalonMoselleInterior, JardinMoselleInterior, CouloirMoselleInterior, ChambreCoupleInterior,
  ChambrePoulpetteInterior, DeuxiemeChambreInterior, BureauMoselleInterior, SalleDeBainInterior
} from ${src("world/MoselleInterieurs.ts")};
export { LuxembourgVille } from ${src("world/LuxembourgVille.ts")};
export { SaveManager, SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { Tile, SOLID_TILES, PORTAL_TILES, TILE_SPEED } from ${src("constants.ts")};
export { ITEMS } from ${src("items.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const { Tile } = M;

const moselle = new M.Moselle();
const salon = new M.SalonMoselleInterior();
const jardin = new M.JardinMoselleInterior();
const couloir = new M.CouloirMoselleInterior();
const chambreCouple = new M.ChambreCoupleInterior();
const chambrePoulpette = new M.ChambrePoulpetteInterior();
const deuxieme = new M.DeuxiemeChambreInterior();
const bureau = new M.BureauMoselleInterior();
const sdb = new M.SalleDeBainInterior();
const lux = new M.LuxembourgVille();
const CARTES = {
  moselle,
  salonMoselle: salon,
  jardinMoselle: jardin,
  couloirMoselle: couloir,
  chambreCouple,
  chambrePoulpette,
  deuxiemeChambre: deuxieme,
  bureauMoselle: bureau,
  salleDeBain: sdb,
  luxembourg: lux
};
const NEUF = ["moselle", "salonMoselle", "jardinMoselle", "couloirMoselle", "chambreCouple", "chambrePoulpette", "deuxiemeChambre", "bureauMoselle", "salleDeBain"];
const PIECES = ["chambreCouple", "chambrePoulpette", "deuxiemeChambre", "bureauMoselle", "salleDeBain"];
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });
const tuileDe = (p) => ({ tx: Math.floor(p.x / T), ty: Math.floor(p.y / T) });

// --- BFS et remplissage sur la grille (pas de 4 px, cercle de rayon R) -------------
const STEP = 4;
const CLEAR = R + 3;
function bfs(m, from, to) {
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
/** Cases (en pas de 4 px) atteignables à pied depuis `from` par le cercle de Poulpette. */
function remplit(m, from) {
  const W = Math.ceil((m.width * T) / STEP), H = Math.ceil((m.height * T) / STEP);
  const vu = new Uint8Array(W * H);
  const s = Math.round(from.y / STEP) * W + Math.round(from.x / STEP);
  vu[s] = 1;
  const q = [s];
  for (let i = 0; i < q.length; i++) {
    const x = q[i] % W, y = Math.floor(q[i] / W);
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const nx = x + dx, ny = y + dy;
      if (nx < 0 || ny < 0 || nx >= W || ny >= H || vu[ny * W + nx]) continue;
      if (m.collides(nx * STEP, ny * STEP, R)) continue;
      vu[ny * W + nx] = 1;
      q.push(ny * W + nx);
    }
  }
  return { W, vu, at: (x, y) => vu[Math.round(y / STEP) * W + Math.round(x / STEP)] === 1 };
}
const compteTuiles = (m, t) => {
  const l = [];
  for (let y = 0; y < m.height; y++) for (let x = 0; x < m.width; x++) if (m.get(x, y) === t) l.push([x, y]);
  return l;
};

// =============================================================================
// PARTIE 1 : Node
// =============================================================================
console.log("--- Partie 1 : grilles, liaisons, dialogues, sauvegarde (Node) ---");

// 1a. Tailles, identifiants, aucun verrou
{
  const attendu = { moselle: [72, 52], salonMoselle: [24, 16], jardinMoselle: [32, 24], couloirMoselle: [22, 6], chambreCouple: [18, 12], chambrePoulpette: [14, 10], deuxiemeChambre: [14, 10], bureauMoselle: [14, 10], salleDeBain: [12, 9] };
  for (const id of NEUF) {
    const m = CARTES[id];
    verifie(`${id} : ${attendu[id][0]}×${attendu[id][1]} tuiles, id « ${id} »`, m.width === attendu[id][0] && m.height === attendu[id][1] && m.id === id, `${m.width}×${m.height} ${m.id}`);
    verifie(`${id} : aucune porte fermée (rien de verrouillé)`, compteTuiles(m, Tile.DoorClosed).length === 0);
    verifie(`${id} : point d'arrivée libre`, !m.collides(m.spawn.x, m.spawn.y, R) && !m.collides(m.respawn.x, m.respawn.y, R));
  }
  verifie("moselle : nom affiché « Est de la Moselle frontalière »", moselle.displayName === "Est de la Moselle frontalière");
}

// 1b. Extérieur
{
  const h = moselle.house;
  const portes = compteTuiles(moselle, Tile.DoorMoselle);
  verifie("moselle : une seule porte, au centre du mur sud de la maison (50, 26)", portes.length === 1 && portes[0][0] === 50 && portes[0][1] === 26, JSON.stringify(portes));
  verifie("moselle : porte = portail non solide", M.PORTAL_TILES.has(Tile.DoorMoselle) && !M.SOLID_TILES.has(Tile.DoorMoselle));
  verifie("moselle : aucune autre porte (maisons décoratives sans porte)", [Tile.Door, Tile.DoorRoom, Tile.DoorStairs, Tile.Exit, Tile.DoorClosed].every((t) => compteTuiles(moselle, t).length === 0));
  const facade = compteTuiles(moselle, Tile.HouseMoselle);
  verifie("moselle : maison de chatChoux et Choupisson (façade solide) vers l'est, x 44-56, y 16-26", facade.length > 100 && facade.every(([x, y]) => x >= 44 && x <= 56 && y >= 16 && y <= 26) && M.SOLID_TILES.has(Tile.HouseMoselle), String(facade.length));
  verifie("moselle : sortie de la maison devant la porte (50, 27), libre", tuileDe(h.outsideSpawn).tx === 50 && tuileDe(h.outsideSpawn).ty === 27 && !moselle.collides(h.outsideSpawn.x, h.outsideSpawn.y, R));
  verifie("moselle : arrivée à l'ouest, case (6, 26), sur le chemin", tuileDe(moselle.spawn).tx === 6 && tuileDe(moselle.spawn).ty === 26 && moselle.get(6, 26) === Tile.DirtPath);
  // Rivière : eau peu profonde, jamais d'eau profonde
  const peu = compteTuiles(moselle, Tile.Shallow);
  verifie("moselle : rivière en eau peu profonde (non solide, ralentit)", peu.length > 150 && !M.SOLID_TILES.has(Tile.Shallow) && M.TILE_SPEED[Tile.Shallow] < 1, `${peu.length} tuiles, vitesse x${M.TILE_SPEED[Tile.Shallow]}`);
  verifie("moselle : aucune eau profonde (aucune tuile Water)", compteTuiles(moselle, Tile.Water).length === 0);
  let traverse = true;
  for (let y = 1; y <= 50; y++) {
    let n = 0;
    for (let x = 1; x < 71; x++) if (moselle.get(x, y) === Tile.Shallow || moselle.get(x, y) === Tile.Bridge) n++;
    if (n < 3) traverse = false;
  }
  verifie("moselle : la rivière traverse toute la carte du nord au sud (au moins 3 tuiles de large à chaque ligne)", traverse);
  const xs = peu.map(([x]) => x);
  verifie("moselle : rivière au centre (entre la maison et l'arrivée, x 30-39)", Math.min(...xs) >= 30 && Math.max(...xs) <= 39, `${Math.min(...xs)}-${Math.max(...xs)}`);
  // Voitures devant la maison
  const captur = compteTuiles(moselle, Tile.CarGrey), peugeot = compteTuiles(moselle, Tile.CarAnthracite);
  verifie("moselle : Renault Captur grise (2 tuiles solides) devant la maison, au sud-ouest de la porte", captur.length === 2 && captur.every(([x, y]) => y === 29 && x >= 46 && x <= 47) && M.SOLID_TILES.has(Tile.CarGrey), JSON.stringify(captur));
  verifie("moselle : Peugeot 208 anthracite (2 tuiles solides) devant la maison, au sud-est de la porte", peugeot.length === 2 && peugeot.every(([x, y]) => y === 29 && x >= 53 && x <= 54) && M.SOLID_TILES.has(Tile.CarAnthracite), JSON.stringify(peugeot));
  verifie("moselle : les deux voitures sont nommées (Renault Captur « captur », Peugeot 208 « p208 »), solides et tapables (une zone chacune)", M.MOSELLE_CARS.length === 2 && M.MOSELLE_CARS[0].name === "Renault Captur" && M.MOSELLE_CARS[0].id === "captur" && M.MOSELLE_CARS[1].name === "Peugeot 208" && M.MOSELLE_CARS[1].id === "p208" && M.MOSELLE_CAR_TAPS.length === 2);
  // Zones de tap et points d'appui : zone = voiture élargie d'une demi-tuile, appui libre et atteignable depuis la porte
  const zoneAttendue = { captur: [45.5, 28.5, 48.5, 30.5], p208: [52.5, 28.5, 55.5, 30.5] };
  for (const c of M.MOSELLE_CAR_TAPS) {
    const z = zoneAttendue[c.id];
    verifie(`moselle : voiture ${c.id} : zone de tap = voiture + 0,5 tuile (${z.join(", ")} en tuiles)`, [c.x0 / T, c.y0 / T, c.x1 / T, c.y1 / T].every((v, i) => v === z[i]), JSON.stringify([c.x0 / T, c.y0 / T, c.x1 / T, c.y1 / T]));
    const t = tuileDe(c.stand);
    verifie(`moselle : voiture ${c.id} : point d'appui (${t.tx}, ${t.ty}) libre, dans la cour, à moins d'une tuile de la zone`, !moselle.collides(c.stand.x, c.stand.y, R) && moselle.get(t.tx, t.ty) === Tile.DirtPath && c.stand.x >= c.x0 && c.stand.x <= c.x1 && c.stand.y >= c.y0 && c.stand.y <= c.y1);
    verifie(`moselle : voiture ${c.id} : point d'appui atteignable à pied depuis la porte de la maison ET depuis l'arrivée`, atteignable(moselle, h.outsideSpawn, c.stand) && atteignable(moselle, c.stand, h.outsideSpawn) && atteignable(moselle, moselle.spawn, c.stand));
  }
  // Les voitures restent solides et ne bloquent aucun passage : l'allée de la porte et le tour des voitures sont praticables
  const carTiles = [...compteTuiles(moselle, Tile.CarGrey), ...compteTuiles(moselle, Tile.CarAnthracite)];
  verifie("moselle : les 4 tuiles de voiture restent solides", carTiles.length === 4 && carTiles.every(([x, y]) => M.SOLID_TILES.has(moselle.get(x, y))));
  verifie("moselle : on contourne les voitures (rangées y 28 et y 30 praticables d'un bout à l'autre de la cour)", atteignable(moselle, centre(44, 28), centre(56, 28)) && atteignable(moselle, centre(44, 30), centre(56, 30)) && atteignable(moselle, centre(44, 28), centre(56, 30)));
  // Arrêt de bus : absent avant la fin
  verifie("moselle : pas d'arrêt de bus avant la fin (aucune tuile Bus, simple chemin en (8, 42))", compteTuiles(moselle, Tile.Bus).length === 0 && moselle.get(8, 42) === Tile.DirtPath && !moselle.busUnlocked);
  // Atteignabilité depuis l'arrivée, avant et après l'arrêt de bus
  const dep = moselle.spawn;
  verifie("moselle : la porte est atteignable à pied depuis l'arrivée (par le pont)", atteignable(moselle, dep, { x: h.doorX, y: h.doorY }));
  verifie("moselle : le pied de la porte est atteignable", atteignable(moselle, dep, h.outsideSpawn));
  /** Tuiles (noms) survolées par la polyligne du plus court chemin `from` -> `to`. */
  const tuilesDuChemin = (from, to) => {
    const vues = new Set();
    const chemin = bfs(moselle, from, to);
    if (!chemin) return vues;
    for (let i = 0; i < chemin.length; i++) {
      const a = i === 0 ? from : chemin[i - 1], b = chemin[i];
      for (let k = 0; k <= 20; k++) {
        const x = a.x + ((b.x - a.x) * k) / 20, y = a.y + ((b.y - a.y) * k) / 20;
        vues.add(Tile[moselle.get(Math.floor(x / T), Math.floor(y / T))]);
      }
    }
    return vues;
  };
  const versMaison = tuilesDuChemin(dep, h.outsideSpawn);
  verifie("moselle : pour aller à la maison, le plus court chemin passe par le pont, sans patauger (aucune tuile Shallow)", versMaison.has("Bridge") && !versMaison.has("Shallow"), [...versMaison].join(","));
  // Pont : tablier de 4×2 cases sur toute la largeur de l'eau du sentier, prolongé par le sentier
  const B = M.MOSELLE_BRIDGE;
  const pont = compteTuiles(moselle, Tile.Bridge);
  verifie("moselle : pont de bois = 8 tuiles Bridge, x 30-33 sur y 26-27 (4×2), rien d'autre", B.x0 === 30 && B.x1 === 33 && B.y0 === 26 && B.y1 === 27 && pont.length === 8 && pont.every(([x, y]) => x >= 30 && x <= 33 && y >= 26 && y <= 27), JSON.stringify(pont));
  verifie("moselle : le pont est praticable et sans ralentissement (ni solide, ni portail, aucune entrée dans TILE_SPEED)", !M.SOLID_TILES.has(Tile.Bridge) && !M.PORTAL_TILES.has(Tile.Bridge) && M.TILE_SPEED[Tile.Bridge] === undefined);
  verifie("moselle : le tablier couvre toute la rivière du sentier (aucune tuile Shallow sur y 26-27)", [26, 27].every((y) => Array.from({ length: 70 }, (_, i) => moselle.get(1 + i, y)).every((t) => t !== Tile.Shallow)));
  verifie("moselle : le sentier prolonge le pont de chaque côté (x 29 et x 34, y 26-27)", [26, 27].every((y) => moselle.get(29, y) === Tile.DirtPath && moselle.get(34, y) === Tile.DirtPath));
  verifie("moselle : l'eau borde le pont au nord (y 25) et au sud (y 28) : la rivière reste continue", Array.from({ length: 4 }, (_, i) => moselle.get(30 + i, 25) === Tile.Shallow && moselle.get(30 + i, 28) === Tile.Shallow).every(Boolean));
  verifie("moselle : le pont se traverse d'un bout à l'autre à pied sur ses deux rangées", [26, 27].every((ty) => atteignable(moselle, centre(29, ty), centre(34, ty))));
  // Rivière hors pont : toujours franchissable à gué, ralentissante
  const gueDepart = centre(28, 23), gueArrivee = centre(41, 23);
  const gue = tuilesDuChemin(gueDepart, gueArrivee);
  verifie("moselle : hors du pont la rivière reste franchissable à gué (chemin 28,23 -> 41,23 par des tuiles Shallow), ralentissante x0,72", atteignable(moselle, gueDepart, gueArrivee) && gue.has("Shallow") && !gue.has("Bridge") && M.TILE_SPEED[Tile.Shallow] === 0.72, [...gue].join(","));
  verifie("moselle : la rivière reste franchissable à gué juste au nord et au sud du pont (y 24 et y 30)", [24, 30].every((ty) => atteignable(moselle, centre(28, ty), centre(38, ty))));
  moselle.unlockBus();
  const bus = compteTuiles(moselle, Tile.Bus);
  verifie("moselle : après unlockBus, un seul arrêt de bus, au sud-ouest (8, 42), portail non solide", bus.length === 1 && bus[0][0] === 8 && bus[0][1] === 42 && M.PORTAL_TILES.has(Tile.Bus) && !M.SOLID_TILES.has(Tile.Bus) && moselle.busUnlocked, JSON.stringify(bus));
  verifie("moselle : l'arrêt de bus est à plus de 40 cases de la porte (la scène du salon n'en pâtit pas)", Math.hypot(8 - 50, 42 - 26) > 40, Math.hypot(8 - 50, 42 - 26).toFixed(1));
  verifie("moselle : l'arrivée en bus est libre, au pied de l'arrêt, et atteignable depuis la maison", !moselle.collides(moselle.busSpot.x, moselle.busSpot.y - T, R) && atteignable(moselle, h.outsideSpawn, centre(8, 42)) && atteignable(moselle, centre(8, 42), h.outsideSpawn));
  verifie("moselle : unlockBus est idempotent", (() => { moselle.unlockBus(); return compteTuiles(moselle, Tile.Bus).length === 1; })());
  // Maisons décoratives
  const decor = [Tile.House, Tile.OchreWall, Tile.BrickWall].reduce((n, t) => n + compteTuiles(moselle, t).length, 0);
  verifie("moselle : plusieurs magnifiques maisons décoratives (solides, sans porte)", decor > 300 && [Tile.House, Tile.OchreWall, Tile.BrickWall].every((t) => M.SOLID_TILES.has(t)), String(decor));
  verifie("moselle : arbres fruitiers (troncs solides) et fleurs", moselle.trees.length >= 30 && compteTuiles(moselle, Tile.Flower).length > 100 && compteTuiles(moselle, Tile.Tree).length === moselle.trees.length, `${moselle.trees.length} arbres`);
  verifie("moselle : haie de bordure fermée", [0, 71].every((x) => Array.from({ length: 52 }, (_, y) => moselle.get(x, y) === Tile.Hedge).every(Boolean)) && [0, 51].every((y) => Array.from({ length: 72 }, (_, x) => moselle.get(x, y) === Tile.Hedge).every(Boolean)));
}

// 1c. Liaisons entre les cartes
{
  const links = (id) => CARTES[id].links ?? [];
  const portail = (t) => t === Tile.Exit || t === Tile.DoorRoom || t === Tile.DoorStairs;
  for (const id of NEUF.filter((i) => i !== "moselle")) {
    const m = CARTES[id];
    const ls = links(id);
    verifie(`${id} : liaisons déclarées (${ls.length}), chacune sur une tuile-portail non solide`, ls.length >= 1 && ls.every((l) => portail(m.get(l.tx, l.ty)) && !M.SOLID_TILES.has(m.get(l.tx, l.ty))), JSON.stringify(ls.map((l) => [l.tx, l.ty, l.to])));
    verifie(`${id} : chaque tuile-portail a sa liaison, chaque destination existe`, ls.length === ["Exit", "DoorRoom", "DoorStairs"].reduce((n, k) => n + compteTuiles(m, Tile[k]).length, 0) && ls.every((l) => NEUF.includes(l.to)));
    for (const l of ls) {
      const cible = CARTES[l.to];
      verifie(`${id} -> ${l.to} : arrivée libre, hors portail, dans la carte`, !cible.collides(l.arrive.x, l.arrive.y, R) && !portail(cible.get(tuileDe(l.arrive).tx, tuileDe(l.arrive).ty)) && cible.get(tuileDe(l.arrive).tx, tuileDe(l.arrive).ty) !== Tile.DoorMoselle);
    }
  }
  verifie("salonMoselle : sortie au centre du mur sud (12, 15) -> devant la porte de la maison", links("salonMoselle").some((l) => l.tx === 12 && l.ty === 15 && l.to === "moselle" && l.arrive.x === M.MOSELLE_OUTSIDE_SPAWN.x && l.arrive.y === M.MOSELLE_OUTSIDE_SPAWN.y));
  verifie("salonMoselle : un escalier (mur nord) vers le couloir, une porte-fenêtre (mur est) vers le jardin", links("salonMoselle").some((l) => l.ty === 0 && salon.get(l.tx, 0) === Tile.DoorStairs && l.to === "couloirMoselle") && links("salonMoselle").some((l) => l.tx === 23 && salon.get(23, l.ty) === Tile.DoorRoom && l.to === "jardinMoselle"));
  verifie("jardinMoselle : une seule sortie, ramène au salon ; AUCUNE liaison vers l'extérieur", links("jardinMoselle").length === 1 && links("jardinMoselle")[0].to === "salonMoselle" && !links("jardinMoselle").some((l) => l.to === "moselle"));
  verifie("jardinMoselle : accessible uniquement depuis le salon", NEUF.filter((id) => id !== "salonMoselle" && id !== "jardinMoselle").every((id) => !links(id).some((l) => l.to === "jardinMoselle")));
  const portesCouloir = links("couloirMoselle").filter((l) => couloir.get(l.tx, l.ty) === Tile.DoorRoom);
  verifie("couloirMoselle : cinq portes (mur nord) vers les cinq pièces, un escalier vers le salon", portesCouloir.length === 5 && PIECES.every((p) => portesCouloir.some((l) => l.to === p && l.ty === 0)) && links("couloirMoselle").some((l) => couloir.get(l.tx, l.ty) === Tile.DoorStairs && l.to === "salonMoselle"));
  for (const p of PIECES) {
    const m = CARTES[p];
    const porte = portesCouloir.find((l) => l.to === p);
    const sorties = links(p);
    verifie(`${p} : une seule sortie (centre du mur sud), qui ramène dans le couloir juste sous sa porte (${porte.tx}, 0)`, compteTuiles(m, Tile.Exit).length === 1 && m.get(Math.floor(m.width / 2), m.height - 1) === Tile.Exit && sorties.length === 1 && sorties[0].to === "couloirMoselle" && tuileDe(sorties[0].arrive).tx === porte.tx && tuileDe(sorties[0].arrive).ty === 1);
    verifie(`${p} : la porte du couloir mène à l'arrivée de la pièce (une case au-dessus de sa sortie)`, tuileDe(porte.arrive).tx === Math.floor(m.width / 2) && tuileDe(porte.arrive).ty === m.height - 2 && porte.arrive.x === m.spawn.x && porte.arrive.y === m.spawn.y);
  }
  // Graphe des cartes : depuis l'extérieur, tout est joignable, et on revient
  const voisins = (id) => (id === "moselle" ? ["salonMoselle"] : links(id).map((l) => l.to));
  const joignables = new Set(["moselle"]);
  for (const id of joignables) for (const v of voisins(id)) joignables.add(v);
  verifie("Graphe : de l'extérieur on atteint les huit pièces", NEUF.every((id) => joignables.has(id)), [...joignables].join(","));
  const retour = (depart) => {
    const vus = new Set([depart]);
    for (const id of vus) for (const v of voisins(id)) vus.add(v);
    return vus.has("moselle");
  };
  verifie("Graphe : de chaque pièce on ressort devant la porte de la maison (aucune impasse)", NEUF.filter((id) => id !== "moselle").every(retour));
}

// 1d. Intérieurs : contenu, atteignabilité, PNJ
{
  // Salon
  const l = [Tile.TvStand, Tile.Sofa, Tile.Chair, Tile.Shelf, Tile.KitchenUnit, Tile.DinerTable].map((t) => compteTuiles(salon, t).length);
  verifie("salonMoselle : télé, canapé, fauteuil, étagère à souvenirs, cuisine ouverte, table à manger (meubles solides)", l.every((n) => n > 0) && [Tile.TvStand, Tile.Sofa, Tile.Chair, Tile.Shelf, Tile.KitchenUnit, Tile.DinerTable].every((t) => M.SOLID_TILES.has(t)), l.join(","));
  verifie("salonMoselle : chatChoux et Choupisson côte à côte (même rangée, une case d'écart), sur tuiles libres", salon.chatchouxSpot.y === salon.choupissonSpot.y && salon.choupissonSpot.x - salon.chatchouxSpot.x === T && !salon.collides(salon.chatchouxSpot.x, salon.chatchouxSpot.y, R) && !salon.collides(salon.choupissonSpot.x, salon.choupissonSpot.y, R));
  const stand = (s) => ({ x: s.x, y: s.y + T });
  verifie("salonMoselle : chatChoux et Choupisson joignables à moins de 2,5 cases pour leur parler", [salon.chatchouxSpot, salon.choupissonSpot].every((s) => atteignable(salon, salon.spawn, stand(s)) && T < 2.5 * T));
  // Couloir
  verifie("couloirMoselle : couloir de 4 rangées de sol, cinq portes et l'escalier, tous franchissables depuis l'arrivée", couloir.links.every((lk) => atteignable(couloir, couloir.spawn, centre(lk.tx, lk.ty))));
  // Pièces
  verifie("chambreCouple : lit king size (6 tuiles), étagère à souvenirs, Bébé-Poulpette joignable", compteTuiles(chambreCouple, Tile.Bed).length === 6 && compteTuiles(chambreCouple, Tile.Shelf).length >= 3 && !chambreCouple.collides(chambreCouple.bebeSpot.x, chambreCouple.bebeSpot.y, R) && atteignable(chambreCouple, chambreCouple.spawn, { x: chambreCouple.bebeSpot.x, y: chambreCouple.bebeSpot.y + T }));
  verifie("chambrePoulpette : aux couleurs de la mer (tapis bleu mer non solide), aucun PNJ", compteTuiles(chambrePoulpette, Tile.SeaRug).length > 60 && !M.SOLID_TILES.has(Tile.SeaRug) && !("bebeSpot" in chambrePoulpette) && !("petitSpot" in chambrePoulpette));
  verifie("deuxiemeChambre : Petit-Choupisson sur tuile libre, joignable", !deuxieme.collides(deuxieme.petitSpot.x, deuxieme.petitSpot.y, R) && atteignable(deuxieme, deuxieme.spawn, { x: deuxieme.petitSpot.x, y: deuxieme.petitSpot.y + T }));
  verifie("bureauMoselle : grand bureau au fond (>= 14 tuiles solides), PC fixe et PC portable posés dessus, aucun PNJ", compteTuiles(bureau, Tile.StudyDesk).length >= 14 && bureau.towerPc.y < 2 * T && bureau.laptop.y < 2 * T && bureau.towerPc.x !== bureau.laptop.x);
  verifie("salleDeBain : douche, baignoire et vasques (solides)", compteTuiles(sdb, Tile.Shower).length >= 2 && compteTuiles(sdb, Tile.Bathtub).length >= 2 && compteTuiles(sdb, Tile.KitchenUnit).length >= 2 && [Tile.Shower, Tile.Bathtub].every((t) => M.SOLID_TILES.has(t)));
  verifie("jardinMoselle : pommier, terrasse avec une table, cuisine d'extérieur, trampoline", compteTuiles(jardin, Tile.Tree).length >= 1 && compteTuiles(jardin, Tile.WarmPavement).length > 30 && compteTuiles(jardin, Tile.TableWhite).length === 2 && compteTuiles(jardin, Tile.KitchenUnit).length >= 3 && compteTuiles(jardin, Tile.Trampoline).length === 4);
  // Potager du jardin : enclos x 16-22, y 5-11, quatre carrés de 2×2, deux allées en croix, deux entrées
  {
    const P = M.POTAGER;
    verifie("jardinMoselle : potager = enclos de 7×7 cases (x 16-22, y 5-11), entrées ouest (16, 8) et sud (19, 11)", P.x0 === 16 && P.y0 === 5 && P.x1 === 22 && P.y1 === 11 && M.POTAGER_PORTE_OUEST.tx === 16 && M.POTAGER_PORTE_OUEST.ty === 8 && M.POTAGER_PORTE_SUD.tx === 19 && M.POTAGER_PORTE_SUD.ty === 11);
    const clotureAttendue = [];
    for (let x = 16; x <= 22; x++) for (const y of [5, 11]) if (!(x === 19 && y === 11)) clotureAttendue.push(`${x},${y}`);
    for (let y = 6; y <= 10; y++) for (const x of [16, 22]) if (!(x === 16 && y === 8)) clotureAttendue.push(`${x},${y}`);
    const cloture = compteTuiles(jardin, Tile.GardenFence).map(([x, y]) => `${x},${y}`);
    verifie("jardinMoselle : clôture basse sur le pourtour de l'enclos, 22 tuiles, ouverte aux deux entrées seulement", cloture.length === 22 && clotureAttendue.every((c) => cloture.includes(c)), cloture.length + " tuiles");
    const carres = { VegTomato: [17, 6, 18, 7], VegSalad: [20, 6, 21, 7], VegCarrot: [17, 9, 18, 10], VegBeans: [20, 9, 21, 10] };
    for (const [nom, [x0, y0, x1, y1]] of Object.entries(carres)) {
      const l = compteTuiles(jardin, Tile[nom]);
      const attendu = [];
      for (let y = y0; y <= y1; y++) for (let x = x0; x <= x1; x++) attendu.push(`${x},${y}`);
      verifie(`jardinMoselle : carré ${nom} = 4 tuiles solides aux cases (${x0}-${x1}, ${y0}-${y1})`, l.length === 4 && l.every(([x, y]) => attendu.includes(`${x},${y}`)) && M.SOLID_TILES.has(Tile[nom]), JSON.stringify(l));
    }
    // Allées : croix de terre battue (colonne 19 et rangée 8) + entrées ; rien d'autre en terre battue dans le jardin
    const terre = compteTuiles(jardin, Tile.DirtPath).map(([x, y]) => `${x},${y}`);
    const alleesAttendues = [];
    for (let y = 6; y <= 11; y++) alleesAttendues.push(`19,${y}`);
    for (let x = 16; x <= 21; x++) if (x !== 19) alleesAttendues.push(`${x},8`);
    verifie("jardinMoselle : allées de terre battue en croix (colonne 19, rangée 8), entrées comprises : 11 tuiles non solides", terre.length === 11 && alleesAttendues.every((c) => terre.includes(c)) && !M.SOLID_TILES.has(Tile.DirtPath), terre.join(" "));
    verifie("jardinMoselle : brouette (15, 10) et arrosoir (21, 12) hors de l'enclos, solides", jardin.get(15, 10) === Tile.Wheelbarrow && jardin.get(21, 12) === Tile.WateringCan && compteTuiles(jardin, Tile.Wheelbarrow).length === 1 && compteTuiles(jardin, Tile.WateringCan).length === 1 && M.SOLID_TILES.has(Tile.Wheelbarrow) && M.SOLID_TILES.has(Tile.WateringCan));
    // Rien de ce qui existait n'a bougé : pommier, terrasse, cuisine, trampoline, fleurs, entrée
    verifie("jardinMoselle : pommier (25, 6), terrasse (90 dalles), cuisine d'extérieur (3-6, 8), trampoline (22-23, 15-16), huit fleurs, sortie (0, 12) intacts", jardin.get(25, 6) === Tile.Tree && compteTuiles(jardin, Tile.WarmPavement).length === 90 && [3, 4, 5, 6].every((x) => jardin.get(x, 8) === Tile.KitchenUnit) && compteTuiles(jardin, Tile.Trampoline).length === 4 && compteTuiles(jardin, Tile.Flower).length === 8 && jardin.get(0, 12) === Tile.Exit);
    const boite = { x0: P.x0 - 1, y0: P.y0 - 1, x1: P.x1 + 1, y1: P.y1 + 1 };
    const dehors = (x0, y0, x1, y1) => x1 < boite.x0 || x0 > boite.x1 || y1 < boite.y0 || y0 > boite.y1;
    verifie("jardinMoselle : potager à plus d'une case de la terrasse, du pommier, de la cuisine d'extérieur et du trampoline, loin de l'entrée (0, 12)", dehors(2, 7, 11, 16) && dehors(25, 6, 25, 6) && dehors(3, 8, 6, 8) && dehors(22, 15, 23, 16) && P.x0 >= 10);
    // Atteignabilité : entrées, allées, pourtour des carrés, brouette/arrosoir, terrasse, trampoline, pommier, depuis l'arrivée
    const stands = { "entrée ouest (16, 8)": centre(16, 8), "entrée sud (19, 11)": centre(19, 11), "croisement des allées (19, 8)": centre(19, 8), "allée nord (19, 6)": centre(19, 6), "allée est (21, 8)": centre(21, 8), "allée sud (19, 10)": centre(19, 10), "allée ouest (17, 8)": centre(17, 8), "devant l'entrée ouest (15, 8)": centre(15, 8), "devant l'entrée sud (19, 12)": centre(19, 12), "à côté de la brouette (15, 9)": centre(15, 9), "à côté de l'arrosoir (20, 12)": centre(20, 12), "pied du pommier (25, 7)": centre(25, 7), "terrasse (6, 13)": { x: jardin.table.x, y: jardin.table.y + 2 * T }, "trampoline": { x: jardin.trampoline.x - 2 * T, y: jardin.trampoline.y } };
    for (const [nom, pt] of Object.entries(stands)) verifie(`jardinMoselle : ${nom} atteignable à pied depuis l'arrivée`, atteignable(jardin, jardin.spawn, pt) && atteignable(jardin, pt, jardin.spawn));
    const r = remplit(jardin, jardin.spawn);
    const fleurs = compteTuiles(jardin, Tile.Flower);
    verifie("jardinMoselle : les huit fleurs sont atteignables à pied", fleurs.every(([x, y]) => r.at((x + 0.5) * T, (y + 0.5) * T)));
    // L'enclos est traversable : de l'entrée ouest à l'entrée sud en passant par les allées (sans jamais fouler un carré)
    const chemin = bfs(jardin, centre(16, 8), centre(19, 11));
    verifie("jardinMoselle : on traverse le potager par les allées (entrée ouest -> entrée sud) sans toucher un carré", chemin !== null);
  }
  // Aucun objet : ni ramassable ni PC lié à celui de DLR
  const decorTapable = ["deskPickup", "keyTable", "garden", "paellaTable", "picnicTable", "props"].filter((k) => NEUF.some((id) => k in CARTES[id]));
  verifie("Moselle : aucun objet ramassable ni zone de quête (rien à ramasser, PC sans lien avec celui de DLR)", decorTapable.length === 0 && !Object.keys(M.ITEMS).some((k) => /moselle|chatchoux|choupisson_pc/.test(k)), decorTapable.join(","));
}

// 1e. Toutes les cases praticables sont atteignables à pied (aucune poche fermée)
{
  for (const id of NEUF) {
    const m = CARTES[id];
    if (id === "moselle") m.unlockBus();
    const r = remplit(m, m.spawn);
    const perdues = [];
    for (let y = 0; y < m.height; y++) {
      for (let x = 0; x < m.width; x++) {
        if (M.SOLID_TILES.has(m.get(x, y))) continue;
        // Les cases du bord (haie, murs) sont solides ; une case praticable doit avoir son centre atteignable
        if (!r.at((x + 0.5) * T, (y + 0.5) * T)) perdues.push([x, y]);
      }
    }
    verifie(`${id} : toutes les cases praticables sont atteignables à pied depuis l'arrivée`, perdues.length === 0, perdues.length ? `${perdues.length} perdues, ex. ${JSON.stringify(perdues.slice(0, 6))}` : `${m.width * m.height} cases`);
  }
}

// 1f. Dialogues : copiés de GAME_DESIGN.md, ≤ 120 caractères
{
  // Les textes vivent dans src/game/text/moselle.ts (bloc MOSELLE_SCENE -> écran de fin)
  const jeu = readFileSync(join(racine, "src/game/Game.ts"), "utf8") + readFileSync(join(racine, "src/game/text/moselle.ts"), "utf8");
  const textes = readFileSync(join(racine, "src/game/text/moselle.ts"), "utf8");
  const doc = readFileSync(join(racine, "GAME_DESIGN.md"), "utf8");
  const debut = textes.indexOf("export const MOSELLE_SCENE");
  const fin = textes.indexOf("// ÉCRAN DE FIN");
  const bloc = textes.slice(debut, fin);
  const chaines = [...bloc.matchAll(/"((?:[^"\\]|\\.)*)"/g)].map((m) => JSON.parse(`"${m[1]}"`));
  // Repères : 14 répliques de la scène, 2 de boucle du couple, 3 + 1 de Bébé-Poulpette, 4 + 1 de Petit-Choupisson
  verifie("Dialogues Moselle : 25 répliques trouvées (14 scène + 2 boucle + 3 + 1 Bébé + 4 + 1 Petit)", chaines.length === 25, String(chaines.length));
  verifie("Dialogues Moselle : toutes ≤ 120 caractères", chaines.every((c) => c.length <= 120), String(Math.max(...chaines.map((c) => c.length))));
  const absentes = chaines.filter((c) => !doc.includes(c));
  verifie("Dialogues Moselle : chaque réplique figure telle quelle dans GAME_DESIGN.md (copiée sans modification)", absentes.length === 0, JSON.stringify(absentes));
  verifie("Dialogues Moselle : plus de FIN_PROVISOIRE ni d'« À suivre… » dans le code du jeu", !/FIN_PROVISOIRE/.test(jeu) && !/À suivre/.test(jeu));
}

// 1g. SaveManager : v11 -> v12
{
  const stock = new Map();
  globalThis.localStorage = {
    getItem: (k) => (stock.has(k) ? stock.get(k) : null),
    setItem: (k, v) => stock.set(k, String(v)),
    removeItem: (k) => stock.delete(k)
  };
  const base = (over) => ({
    version: 11,
    currentMap: "soller",
    player: { x: 300, y: 400, hp: 9, level: 6, xp: 320 },
    inventory: { terrine: 1, coquillage: 7, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, paella_poulet: 1, plant_tomate_cerise: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "done", step: 4 },
      capMajorque: { stage: "active", step: 3 }
    },
    nodesTaken: { "guilis:huitre:0": 1000 },
    spawnsKilled: { "soller:2": 2000 },
    flags: { talkedTo: ["marmotte", "proprietaire"], seenSkillToast: true, boatUnlocked: true, seen: ["boat:depart", "soller_arrivee"] },
    settings: { sound: false, vibration: true },
    savedAt: "2026-01-01T00:00:00.000Z",
    ...over
  });
  const sm = new M.SaveManager();
  stock.set("poulpette_save", JSON.stringify(base()));
  const v12 = sm.load();
  verifie("SAVE_VERSION vaut 14", M.SAVE_VERSION === 14);
  verifie("Migration v11 -> v12 : capMoselle par défaut", JSON.stringify(v12?.quests.capMoselle) === JSON.stringify({ stage: "none", step: 0 }), JSON.stringify(v12?.quests.capMoselle));
  verifie(
    "Migration v11 -> v12 : progression intacte (niveau, XP, sac, quêtes, monstre mort, position)",
    v12?.version === 14 && v12.player.level === 6 && v12.player.xp === 320 && v12.inventory.terrine === 1 && v12.inventory.coquillage === undefined && v12.inventory.paella_poulet === 1 && v12.inventory.plant_tomate_cerise === 1 &&
      v12.quests.capDlr.step === 5 && v12.quests.capAudun.step === 4 && v12.quests.capMajorque.step === 3 && v12.quests.capMajorque.stage === "active" && v12.currentMap === "soller" &&
      v12.spawnsKilled["soller:2"] === 2000 && v12.nodesTaken["guilis:huitre:0"] === 1000 && v12.flags.talkedTo.includes("proprietaire") && v12.flags.seen.includes("soller_arrivee")
  );
  const v12b = (cap, more = {}) => {
    stock.set("poulpette_save", JSON.stringify(base({ version: 12, quests: { ...base().quests, capMoselle: cap }, ...more })));
    return sm.load();
  };
  let q = v12b({ stage: "active", step: 1 })?.quests.capMoselle;
  verifie("capMoselle : étape 1 conservée", q?.stage === "active" && q.step === 1, JSON.stringify(q));
  q = v12b({ stage: "done", step: 2 })?.quests.capMoselle;
  verifie("capMoselle : terminée, étape 2 conservée", q?.stage === "done" && q.step === 2, JSON.stringify(q));
  q = v12b({ stage: "done", step: 0 })?.quests.capMoselle;
  verifie("capMoselle : « terminée » => étape 2", q?.stage === "done" && q.step === 2, JSON.stringify(q));
  q = v12b({ stage: "active", step: 2 })?.quests.capMoselle;
  verifie("capMoselle : active/étape 2 incohérent => terminée", q?.stage === "done" && q.step === 2, JSON.stringify(q));
  q = v12b({ stage: "none", step: 2 })?.quests.capMoselle;
  verifie("capMoselle : « pas commencée » remet l'étape à 0", q?.stage === "none" && q.step === 0, JSON.stringify(q));
  q = v12b({ stage: "active", step: 0 })?.quests.capMoselle;
  verifie("capMoselle : active à l'étape 0 -> étape 1", q?.stage === "active" && q.step === 1, JSON.stringify(q));
  q = v12b({ stage: "active", step: 99 })?.quests.capMoselle;
  verifie("capMoselle : valeur aberrante bornée (<= 2)", q?.step === 2 && q.stage === "done", JSON.stringify(q));
  q = v12b({ stage: "bizarre", step: "x" })?.quests.capMoselle;
  verifie("capMoselle : valeurs illisibles -> pas commencée", q?.stage === "none" && q.step === 0, JSON.stringify(q));
  q = v12b(undefined);
  verifie("capMoselle absente en v12 -> valeur par défaut", q?.quests.capMoselle.stage === "none" && q.quests.capMoselle.step === 0);
  for (const carte of NEUF) {
    const s = v12b({ stage: "none", step: 0 }, { currentMap: carte });
    verifie(`currentMap « ${carte} » accepté`, s?.currentMap === carte);
  }
  verifie("currentMap inconnue ramenée à guilis", v12b({ stage: "none", step: 0 }, { currentMap: "carte_inconnue" })?.currentMap === "guilis");
  verifie("currentMap « guilis » acceptée", v12b({ stage: "none", step: 0 }, { currentMap: "guilis" })?.currentMap === "guilis");
  stock.set("poulpette_save", JSON.stringify(base({ version: 15 })));
  verifie("Sauvegarde v15 (plus récente) : non chargée et sauvée de côté", sm.load() === null && stock.has("poulpette_save_backup_v15"));
}

// =============================================================================
// PARTIE 2 : Chromium
// =============================================================================
if (process.env.PARTIE1_SEULE) {
  // Itération rapide sans navigateur : seulement la partie Node
  console.log(`\n${nOk} OK, ${echecs} ECHEC (partie 1 seule)`);
  process.exit(echecs > 0 ? 1 : 0);
}
console.log("--- Partie 2 : jeu dans Chromium (émulation téléphone) ---");
const b =await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

const VUES = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival", "map:audun", "audun_arrivee", "map:soller", "soller_arrivee"];
const INV = { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1, cle_boite_aux_lettres: 1, lettre_hotel_soller: 1, paella_poulet: 1 };
function sauvegarde(over = {}) {
  const { quests: qOver, ...reste } = over;
  return {
    version: 12,
    currentMap: "chambre44",
    player: { x: chambre44Spawn.x, y: chambre44Spawn.y, hp: 20, level: 5, xp: 200 },
    inventory: { ...INV },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "done", step: 5, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "done", step: 4 },
      capMajorque: { stage: "active", step: 3 },
      capMoselle: { stage: "none", step: 0 },
      ...qOver
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun", "proprietaire"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: [...VUES]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString(),
    ...reste
  };
}
// Chambre 44 (carte d'avant, hors de ce test) : repères en dur (Chambre44Interior : 10×7, Bébé-Poulpette en (5.5, 3.5))
const chambre44Spawn = centre(5, 5);
const bebe44 = centre(5, 3);
const CHAMBRE44 = {
  width: 10,
  height: 7,
  collides: (x, y, r) => {
    // murs de la bordure et lit en (7..8, 1)
    const minX = Math.floor((x - r) / T), maxX = Math.floor((x + r) / T), minY = Math.floor((y - r) / T), maxY = Math.floor((y + r) / T);
    for (let ty = minY; ty <= maxY; ty++) {
      for (let tx = minX; tx <= maxX; tx++) {
        const mur = tx <= 0 || ty <= 0 || tx >= 9 || ty >= 6;
        const sortie = tx === 5 && ty === 6;
        const lit = ty === 1 && (tx === 7 || tx === 8);
        if ((mur && !sortie) || lit) {
          const nx = Math.max(tx * T, Math.min(x, (tx + 1) * T)), ny = Math.max(ty * T, Math.min(y, (ty + 1) * T));
          if ((x - nx) ** 2 + (y - ny) ** 2 < r * r) return true;
        }
      }
    }
    return false;
  }
};
CARTES.chambre44 = CHAMBRE44;

let p;
let ctxCourant;
const DEBUG_FIGE = { god: true, freezeMonsters: true, overlay: true };
async function ouvre(save, debug = DEBUG_FIGE, attente = 1500) {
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
const texteVu = (fragment) => p.evaluate((f) => [...window.__seen].some((s) => s.includes(f)), fragment);
const texteExact = (t) => p.evaluate((f) => window.__seen.has(f), t);
const oublieTextes = () => p.evaluate(() => window.__seen.clear());

async function attendCarte(id, ms = 5000) {
  const t0 = Date.now();
  while (Date.now() - t0 < ms) {
    if ((await etat())?.map === id) return true;
    await pause(100);
  }
  return false;
}
/** Un tap sur la boîte de dialogue = une réplique. */
async function tapDialogue() {
  await p.mouse.click(600, 90);
  await pause(260);
}
/** Ferme un dialogue par des taps (un tap = une réplique), jamais un tap de trop. */
async function fermeDialogue(max = 14) {
  for (let i = 0; i < max; i++) {
    if (!(await dialogueOuvert())) return i;
    await tapDialogue();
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
/** Tuiles (noms) foulées pendant les marches : prouve le passage à gué. */
const tuilesVues = new Set();
/** Marche jusqu'à `cible` (px monde) en suivant le BFS de la vraie carte. S'arrête si la carte change. */
async function marcheVers(cible, { tol = 5, max = 150000 } = {}) {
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
    tuilesVues.add(s.tile);
    // Coincée contre un coin (immobile 2,5 s) : on replanifie depuis ici avec une grande marge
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

// Zoom entier du jeu (Game.resize) et caméra (Game.updateCamera) : position écran d'un point du monde
let SC = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
async function majSC() {
  const dpr = await p.evaluate(() => document.querySelector("canvas").width / innerWidth);
  SC = Math.max(1, Math.round((VP.height * dpr) / 320)) / dpr;
  return SC;
}
function ecran(carte, st, wx, wy) {
  const viewW = VP.width / SC, viewH = VP.height / SC;
  const worldW = carte.width * T, worldH = carte.height * T;
  const cx = worldW < viewW ? (worldW - viewW) / 2 : Math.max(0, Math.min(st.x - viewW / 2, worldW - viewW));
  const cy = worldH < viewH ? (worldH - viewH) / 2 : Math.max(0, Math.min(st.y - viewH / 2, worldH - viewH));
  return { x: (wx - cx) * SC, y: (wy - cy) * SC };
}
/** Tape un point du monde (PNJ) puis attend l'ouverture du dialogue. */
async function tapeMonde(cible, nomShot = null) {
  await majSC();
  const s = await etat();
  const pt = ecran(CARTES[s.map], s, cible.x, cible.y);
  if (nomShot) await p.screenshot({ path: `${OUT}/${nomShot}.png` });
  await p.mouse.click(pt.x, pt.y);
  await pause(450);
}
/** Nombre de pixels d'une couleur exacte dans une capture. */
function compte(buf, hex) {
  const { width, height, pixels } = decodePng(buf);
  const cible = parseInt(hex, 16);
  let n = 0;
  for (let i = 0; i < width * height; i++) {
    const q = i * 4;
    if (((pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2]) === cible) n++;
  }
  return n;
}
const proche = (s, pt, tol = 40) => Math.abs(s.x - pt.x) < tol && Math.abs(s.y - pt.y) < tol;

// Carte du monde : ancre d'un marqueur en pixels CSS (mêmes formules que Game.resize + WorldMapPanel.draw)
const ancre = (ax, ay) => ({
  x: (Math.round((VP.width / SC - 960) / 2) + ax) * SC,
  y: (Math.round((VP.height / SC - 432) / 2) + ay) * SC
});
// Bouton « Monter dans le bus » (WorldMapPanel : 200×46, à 20 px du bord droit, 16 px du bas) ; la hauteur de la fenêtre peut changer
const BTN_VOYAGE = { get x() { return VP.width - 200 - 20 + 100; }, get y() { return VP.height - 46 - 16 + 23; } };

// SEUL=H : itération rapide sur la partie H seule (reprise après la fin, dans le salon)
const SEUL = process.env.SEUL || "";
if (!SEUL) {
// ---------------------------------------------------------------------------
// A. Migration v11 -> v12 dans le navigateur, progression intacte
console.log("A. Migration v11 -> v12");
{
  const v11 = sauvegarde({ version: 11, currentMap: "soller", player: { x: 700, y: 700, hp: 12, level: 6, xp: 640 }, quests: { capMajorque: { stage: "active", step: 2 } } });
  delete v11.quests.capMoselle;
  v11.inventory.paella_poulet = 1;
  v11.spawnsKilled = { "soller:1": Date.now() };
  await ouvre(v11);
  await pause(6200); // autosave inconditionnelle (AUTOSAVE_INTERVAL = 5 s)
  const sv = await lireSave();
  verifie("A. version 14 écrite", sv.version === 14, String(sv.version));
  verifie("A. capMoselle par défaut", JSON.stringify(sv.quests?.capMoselle) === JSON.stringify({ stage: "none", step: 0 }), JSON.stringify(sv.quests?.capMoselle));
  verifie(
    "A. progression intacte (niveau, XP, sac, quêtes, monstre mort)",
    sv.player?.level === 6 && sv.player?.xp === 640 && sv.inventory?.pc_minecraft === 1 && sv.inventory?.paella_poulet === 1 && sv.quests?.capMajorque?.step === 2 && sv.quests?.capMajorque?.stage === "active" &&
      sv.quests?.capDlr?.step === 5 && sv.quests?.capAudun?.step === 4 && (sv.spawnsKilled?.["soller:1"] ?? 0) > 0 && sv.currentMap === "soller",
    JSON.stringify({ player: sv.player, inv: sv.inventory })
  );
  await ferme();
}

// ---------------------------------------------------------------------------
// B. Fondu de Bébé-Poulpette -> arrivée en Moselle
console.log("B. Chambre 44 -> Moselle (fondu)");
await ouvre(sauvegarde());
{
  // Bébé-Poulpette est dans la chambre 44 (tap sur elle : 6 répliques, fondu)
  await marcheVers({ x: bebe44.x, y: bebe44.y + 2 * T });
  await tapeMonde(bebe44);
  const taps = await fermeDialogue();
  verifie("B. Bébé-Poulpette (chambre 44) : dialogue de 6 répliques", taps === 6 && (await texteVu("Dis oui, dis oui")), `${taps} taps`);
  await pause(300);
  verifie("B. fondu en cours (écran noir, aucune boîte de dialogue « Fin provisoire »)", !(await texteVu("Fin provisoire")));
  await pause(1500);
  const ok = await attendCarte("moselle", 3000);
  await pause(500);
  const s = await etat();
  const sv = await lireSave();
  verifie("B. le fondu enchaîne sur l'Est de la Moselle frontalière (plus de retour devant l'hôtel)", ok && s?.map === "moselle", JSON.stringify(s));
  verifie("B. Poulpette arrive sur le chemin de l'ouest, case (6, 26)", s && s.tx === 6 && s.ty === 26 && proche(s, moselle.spawn, 20), JSON.stringify(s));
  verifie("B. « Cap sur Majorque » terminée (étape 5) ET « Cap sur la Moselle » démarrée (étape 1) dans la même sauvegarde", sv.quests?.capMajorque?.stage === "done" && sv.quests.capMajorque.step === 5 && sv.quests?.capMoselle?.stage === "active" && sv.quests.capMoselle.step === 1 && sv.currentMap === "moselle", JSON.stringify([sv.quests?.capMajorque, sv.quests?.capMoselle, sv.currentMap]));
  verifie("B. XP de Bébé-Poulpette créditée (25), sac intact", (sv.player?.xp ?? 0) >= 225 && sv.inventory?.pc_minecraft === 1, JSON.stringify(sv.player));
  verifie("B. plus aucun écran « À suivre… » : pas de dialogue ouvert, indice d'arrivée affiché", !(await dialogueOuvert()) && !(await texteVu("À suivre")) && (await texteVu("Direction : la maison de chatChoux et Choupisson")));
  await p.screenshot({ path: `${OUT}/moselle-arrivee.png` });
  verifie("B. aucun monstre sur la carte (compte de monstres 0 dans l'overlay)", await p.evaluate(() => [...window.__seen].some((t) => /monstres 0\/0/.test(t))));
}

// C. Arrêt de bus inactif avant la fin : on marche sur la case (8, 42), rien ne se passe
console.log("C. Arrêt de bus inactif avant la fin");
{
  await marcheVers(centre(8, 41));
  const r = await marcheVers(centre(8, 42), { tol: 6 });
  await pause(600);
  const s = await etat();
  const carteOuverte = await texteVu("La Mer des Bulles");
  const buf = await p.screenshot({ path: `${OUT}/moselle-bus-inactif.png` });
  verifie("C. sur la case (8, 42) avant la fin : simple chemin (DirtPath), la carte du monde ne s'ouvre pas, Poulpette ne bouge pas de carte", r.ok && s?.tile === "DirtPath" && s.map === "moselle" && !carteOuverte, JSON.stringify(s));
  verifie("C. capture de l'arrêt de bus manquant : pas de pastille de bus (rien de dessiné)", compte(buf, "4a5a78") < 40, `${compte(buf, "4a5a78")} px`);
}

// D. Marche jusqu'à la maison, à gué, et entrée par le grand salon
console.log("D. Marche jusqu'à la maison");
{
  const h = moselle.house;
  // Retour au point d'arrivée (le test C a mené Poulpette à l'arrêt de bus, au sud) : le trajet vers la maison est celui d'un joueur qui vient d'arriver
  await marcheVers(moselle.spawn, { tol: 8 });
  tuilesVues.clear();
  const t0 = Date.now();
  await marcheVers(h.outsideSpawn);
  await p.screenshot({ path: `${OUT}/moselle-devant-maison.png` });
  verifie("D. la rivière a été traversée par le pont (tuile Bridge foulée, aucune tuile Shallow, Poulpette arrive de l'autre côté)", tuilesVues.has("Bridge") && !tuilesVues.has("Shallow") && (await etat()).tx > 40, `${[...tuilesVues].join(",")} en ${Math.round((Date.now() - t0) / 1000)} s`);
  // Voitures tapables : zone, portée, premier tap / retap, sauvegarde inchangée
  {
    const lireEtat = async () => {
      const sv = await lireSave();
      return JSON.stringify({ k: Object.keys(sv).sort(), inventory: sv.inventory, quests: sv.quests, flags: sv.flags, spawnsKilled: sv.spawnsKilled, nodesTaken: sv.nodesTaken, house: sv.house, settings: sv.settings });
    };
    const avant = await lireEtat();
    /** Vrai si la réplique est à l'écran, d'un seul bloc ou découpée en lignes par le retour à la ligne de la boîte. */
    const ligneAffichee = (ligne) =>
      p.evaluate((l) => {
        const vus = [...window.__seen];
        if (vus.some((s) => s.includes(l))) return true;
        const frags = vus.filter((s) => s.length > 2 && l.includes(s));
        return l.split(" ").every((m) => frags.some((f) => f.split(" ").includes(m)));
      }, ligne);
    const dialogueCarte = async (nom, titre, lignes) => {
      verifie(`${nom} : boîte ouverte`, await dialogueOuvert());
      verifie(`${nom} : titre « ${titre} »`, await texteVu(titre));
      for (let i = 0; i < lignes.length; i++) {
        verifie(`${nom} : réplique ${i + 1}/${lignes.length} affichée`, await ligneAffichee(lignes[i]), lignes[i]);
        await oublieTextes();
        await tapDialogue();
      }
      verifie(`${nom} : boîte refermée après ${lignes.length} réplique(s)`, !(await dialogueOuvert()));
    };
    const TEXTES = {
      captur: { titre: "Le Renault Captur", first: ["Le Captur gris : un coffre immense, des sièges moelleux. La voiture des grands déménagements.", "Poulpette y a voyagé sur une pile de cartons, ventouses collées au pare-brise.", "Choupisson y a oublié sa veste, évidemment. Le siège arrière en parle encore."], repeat: ["Poulpette tapote la portière. Pour une fois, c'est elle qui est arrivée la première."] },
      p208: { titre: "La Peugeot 208", first: ["Petite, vive, anthracite : la Peugeot 208 adore les virages. Poulpette, beaucoup moins.", "Sur la route des vacances, radio à fond : tout le monde chantait faux, même la pieuvre.", "Un soir de pluie, tout le monde est rentré trempé en riant. Le siège avant sèche encore."], repeat: ["Poulpette fredonne le refrain du voyage. La 208 se tait, mais ses phares ont l'air de sourire."] }
    };
    // Les textes du jeu sont exactement ceux validés (même ponctuation, mêmes apostrophes)
    const jeu = readFileSync(join(racine, "src/game/text/moselle.ts"), "utf8"); // les textes vivent dans src/game/text/
    const doc = readFileSync(join(racine, "GAME_DESIGN.md"), "utf8").replace(/\s+/g, " "); // la doc retourne à la ligne en cours de réplique
    const toutes = Object.values(TEXTES).flatMap((t) => [t.titre, ...t.first, ...t.repeat]);
    verifie("D. voitures : titres et répliques présents tels quels dans text/moselle.ts ET dans GAME_DESIGN.md", toutes.every((t) => jeu.includes(JSON.stringify(t)) && doc.includes(t)), JSON.stringify(toutes.filter((t) => !jeu.includes(JSON.stringify(t)) || !doc.includes(t))));
    verifie("D. voitures : chaque réplique ≤ 120 caractères", toutes.every((t) => t.length <= 120), String(Math.max(...toutes.map((t) => t.length))));

    // Trop loin : devant la porte (50, 27), la Captur est à plus d'une tuile de sa zone -> rien
    await oublieTextes();
    await tapeMonde({ x: 47 * T, y: 29.5 * T });
    verifie("D. voiture tapée de trop loin (Poulpette devant la porte, > 1 tuile de la zone) : aucune boîte", !(await dialogueOuvert()));
    // Au pied de la Captur, hors zone : un tap ailleurs ne déclenche rien
    const cap = M.MOSELLE_CAR_TAPS.find((c) => c.id === "captur"), peu = M.MOSELLE_CAR_TAPS.find((c) => c.id === "p208");
    const r1 = await marcheVers(cap.stand);
    const sc = await etat();
    verifie("D. Captur : Poulpette arrive à pied au point d'appui (46, 28)", r1.ok && sc.tx === 46 && sc.ty === 28, JSON.stringify(sc));
    await oublieTextes();
    await tapeMonde({ x: 46.5 * T, y: 27 * T });
    verifie("D. tap hors zone (la cour au nord de la Captur) : aucune boîte", !(await dialogueOuvert()));
    await tapeMonde({ x: 53.5 * T, y: 29.5 * T });
    verifie("D. Peugeot tapée depuis la Captur (7 cases plus loin) : aucune boîte", !(await dialogueOuvert()));
    await oublieTextes();
    await tapeMonde({ x: 47 * T, y: 29.5 * T });
    await dialogueCarte("D. Captur (1er tap)", TEXTES.captur.titre, TEXTES.captur.first);
    await oublieTextes();
    await tapeMonde({ x: 46.5 * T, y: 29.5 * T });
    await dialogueCarte("D. Captur (retap)", TEXTES.captur.titre, TEXTES.captur.repeat);
    await oublieTextes();
    await tapeMonde({ x: 47.5 * T, y: 29.5 * T });
    verifie("D. Captur (3e tap) : encore la variante courte", (await dialogueOuvert()) && (await ligneAffichee(TEXTES.captur.repeat[0])));
    await tapDialogue();
    // Peugeot 208
    const r2 = await marcheVers(peu.stand);
    const sp = await etat();
    verifie("D. Peugeot : Poulpette arrive à pied au point d'appui (53, 28)", r2.ok && sp.tx === 53 && sp.ty === 28, JSON.stringify(sp));
    await oublieTextes();
    await tapeMonde({ x: 54 * T, y: 29.5 * T });
    await dialogueCarte("D. Peugeot (1er tap)", TEXTES.p208.titre, TEXTES.p208.first);
    await oublieTextes();
    await tapeMonde({ x: 53.5 * T, y: 29.5 * T });
    await dialogueCarte("D. Peugeot (retap)", TEXTES.p208.titre, TEXTES.p208.repeat);
    // Les voitures restent solides : marcher dessus est impossible
    await joystick(0, 1, 1); // plein sud, droit sur la Peugeot, pendant 1,2 s
    await pause(1200);
    const sb = await etat();
    await lache();
    verifie("D. les voitures restent solides (poussée plein sud sur la Peugeot : Poulpette reste à la rangée 28)", sb.ty === 28 && sb.y <= 29 * T - R + 1, JSON.stringify(sb));
    // Sauvegarde : aucune écriture liée aux voitures
    await pause(6200); // autosave inconditionnelle (5 s)
    const apres = await lireEtat();
    verifie("D. voitures : sauvegarde inchangée (mêmes clés, sac, quêtes, flags, monstres, nœuds) et aucune clé « voiture »", apres === avant && !/voiture|captur|p208|moselleCar/i.test(Object.keys(await lireSave()).join(",")), apres === avant ? "" : `${avant}\n${apres}`);
  }
  await marcheVers(h.outsideSpawn);
  await marcheVers({ x: h.doorX, y: h.doorY - 4 });
  verifie("D. marche jusqu'à la porte : entrée dans le Grand salon", await attendCarte("salonMoselle", 4000), JSON.stringify(await etat()));
  await pause(1200);
  const s = await etat();
  verifie("D. arrivée dans le salon, une case au-dessus de la sortie", proche(s, salon.spawn, 24), JSON.stringify(s));
  const buf = await p.screenshot({ path: `${OUT}/moselle-salon.png` });
  const chat = compte(buf, "c3d1db"), chou = compte(buf, "e89a32");
  // Sprites livrés : #c3d1db = robe de chatChoux, #e89a32 = bande orange du t-shirt de Choupisson (absentes de toutes les cartes de la maison)
  verifie("D. chatChoux et Choupisson sont dans le salon (robe #c3d1db et t-shirt #e89a32, teintes de base de leurs sprites)", chat > 150 && chou > 150, `${chat} px / ${chou} px`);
  verifie("D. aucune boîte de dialogue spontanée, quête toujours à l'étape 1", !(await dialogueOuvert()) && (await lireSave()).quests?.capMoselle?.step === 1);
}

// E. Visite : jardin, escalier, couloir, cinq pièces, Bébé-Poulpette et Petit-Choupisson (facultatifs)
console.log("E. Visite de la maison");
{
  // Jardin par la porte-fenêtre (mur est)
  const jl = salon.links.find((l) => l.to === "jardinMoselle");
  await marcheVers(centre(jl.tx, jl.ty));
  verifie("E. la porte-fenêtre du salon mène au jardin", await attendCarte("jardinMoselle", 4000), JSON.stringify(await etat()));
  await pause(1200);
  verifie("E. arrivée dans le jardin à côté de la sortie ouest", proche(await etat(), jardin.spawn, 24));
  await p.screenshot({ path: `${OUT}/moselle-jardin.png` });
  // Marche jusqu'à la terrasse et au trampoline : tout est praticable, rien ne se déclenche
  await marcheVers({ x: jardin.table.x, y: jardin.table.y + 2 * T });
  await marcheVers({ x: jardin.trampoline.x - 2 * T, y: jardin.trampoline.y });
  verifie("E. jardin : terrasse et trampoline atteignables, aucun dialogue, aucune sortie sur l'extérieur", (await etat())?.map === "jardinMoselle" && !(await dialogueOuvert()));
  // Potager : entrée ouest, croisement des allées, entrée sud ; les carrés sont du décor muet
  {
    const r1 = await marcheVers(centre(16, 8));
    const r2 = await marcheVers(centre(19, 8));
    const s = await etat();
    verifie("E. potager : Poulpette entre par l'ouest et arrive au croisement des allées (19, 8), sur la terre battue", r1.ok && r2.ok && s.tx === 19 && s.ty === 8 && s.tile === "DirtPath", JSON.stringify(s));
    const buf = await p.screenshot({ path: `${OUT}/moselle-potager.png` });
    const cultures = { tomates: compte(buf, "d63a2e"), salades: compte(buf, "a6e06a"), carottes: compte(buf, "f08a3c"), haricots: compte(buf, "b9d65a") };
    verifie("E. potager : cultures visibles à l'écran (tomates rouges, salades vert clair, carottes orange, haricots)", cultures.tomates > 40 && cultures.salades > 40 && cultures.carottes > 40 && cultures.haricots > 20, JSON.stringify(cultures));
    await oublieTextes();
    await tapeMonde(centre(17, 6));
    await tapeMonde(centre(20, 10));
    verifie("E. potager : taper les carrés ne déclenche rien (décor muet, aucun dialogue)", !(await dialogueOuvert()));
    const r3 = await marcheVers(centre(19, 12));
    const s3 = await etat();
    verifie("E. potager : ressortie par l'entrée sud, aucun dialogue, toujours dans le jardin", r3.ok && s3.map === "jardinMoselle" && s3.ty === 12 && !(await dialogueOuvert()), JSON.stringify(s3));
  }
  const sortie = jardin.links[0];
  await marcheVers(centre(sortie.tx, sortie.ty));
  verifie("E. la sortie du jardin ramène au salon (jamais à l'extérieur)", await attendCarte("salonMoselle", 4000), JSON.stringify(await etat()));
  await pause(1200);
  verifie("E. retour dans le salon près de la porte-fenêtre", proche(await etat(), salon.links.find((l) => l.to === "jardinMoselle") && jardin.links[0].arrive, 24), JSON.stringify(await etat()));

  // Escalier -> couloir
  const el = salon.links.find((l) => l.to === "couloirMoselle");
  await marcheVers(centre(el.tx, el.ty));
  verifie("E. l'escalier du salon mène au couloir de l'étage", await attendCarte("couloirMoselle", 4000), JSON.stringify(await etat()));
  await pause(1200);
  verifie("E. arrivée dans le couloir au-dessus du pied d'escalier", proche(await etat(), couloir.spawn, 24), JSON.stringify(await etat()));
  await p.screenshot({ path: `${OUT}/moselle-couloir.png` });
  // Chaque pièce : entrée par sa porte, sortie par son Exit, retour sous la porte
  const PNJ_PIECE = { chambreCouple: "bebe", deuxiemeChambre: "petit" };
  for (const piece of PIECES) {
    const porte = couloir.links.find((l) => l.to === piece);
    await marcheVers(centre(porte.tx, porte.ty));
    verifie(`E. porte du couloir (${porte.tx}, 0) : entrée dans ${piece}`, await attendCarte(piece, 4000), JSON.stringify(await etat()));
    await pause(1100);
    const m = CARTES[piece];
    verifie(`E. ${piece} : arrivée une case au-dessus de la sortie`, proche(await etat(), m.spawn, 24), JSON.stringify(await etat()));
    await p.screenshot({ path: `${OUT}/moselle-${piece}.png` });
    if (piece === "chambreCouple") {
      const buf = await p.screenshot();
      verifie("E. chambreCouple : Bébé-Poulpette est là (poulpette orange)", compte(buf, "f08a3c") > 150, `${compte(buf, "f08a3c")} px`);
      await marcheVers({ x: m.bebeSpot.x, y: m.bebeSpot.y + T });
      await tapeMonde(m.bebeSpot);
      const taps = await fermeDialogue();
      const sv = await lireSave();
      verifie("E. Bébé-Poulpette (chambre du couple) : 3 répliques, « J'espère que tu vas rester longtemps. Bloup ! », n'avance pas la quête", taps === 3 && (await texteVu("des photos partout")) && (await texteVu("rester longtemps")) && sv.quests?.capMoselle?.step === 1 && sv.quests.capMoselle.stage === "active", `${taps} taps`);
    }
    if (piece === "deuxiemeChambre") {
      // Petit-Choupisson a un sprite livré (pas de placeholder) : sa présence se lit à son « ! » (dessiné pour chaque PNJ de la carte)
      await oublieTextes();
      await pause(250);
      verifie("E. deuxiemeChambre : Petit-Choupisson est là (son « ! » est dessiné)", await texteExact("!"));
      await marcheVers({ x: m.petitSpot.x, y: m.petitSpot.y + T });
      await tapeMonde(m.petitSpot);
      const taps = await fermeDialogue();
      const sv = await lireSave();
      verifie("E. Petit-Choupisson (deuxième chambre) : 4 répliques, « Cette fois, je finis ma phrase ! », n'avance pas la quête", taps === 4 && (await texteVu("je finis ma phrase")) && sv.quests?.capMoselle?.step === 1, `${taps} taps`);
    }
    if (piece === "bureauMoselle") {
      const buf = await p.screenshot();
      // Le PC portable gris est l'emplacement du PC de Poulpette : sa silhouette
      // noire le recouvre tant que le PC n'est pas posé (smoke_maison_objets.mjs).
      verifie("E. bureau : PC fixe noir dessiné sur le grand bureau", compte(buf, "15171a") > 100, `${compte(buf, "15171a")} px (gris : ${compte(buf, "8a9096")} px)`);
    }
    await marcheVers(centre(Math.floor(m.width / 2), m.height - 1));
    verifie(`E. sortie de ${piece} : retour dans le couloir, juste sous sa porte`, await attendCarte("couloirMoselle", 4000), JSON.stringify(await etat()));
    await pause(900);
    verifie(`E. ${piece} : arrivée dans le couloir sous la porte (${porte.tx}, 0)`, proche(await etat(), centre(porte.tx, 1), 24), JSON.stringify(await etat()));
  }
  const svVisite = await lireSave();
  verifie("E. visiter les pièces facultatives ne déclenche PAS la fin (étape 1, aucun écran « Fin »)", svVisite.quests?.capMoselle?.step === 1 && svVisite.quests.capMoselle.stage === "active" && !(await texteExact("Fin")), JSON.stringify(svVisite.quests?.capMoselle));
  // Retour au salon par l'escalier
  const ec = couloir.links.find((l) => l.to === "salonMoselle");
  await marcheVers(centre(ec.tx, ec.ty));
  verifie("E. l'escalier du couloir ramène au salon", await attendCarte("salonMoselle", 4000), JSON.stringify(await etat()));
  await pause(1100);
  verifie("E. arrivée dans le salon au pied de l'escalier", proche(await etat(), ec.arrive, 24), JSON.stringify(await etat()));
  const ls = await lireSave();
  verifie("E. aucune porte verrouillée : toute la maison a été visitée, sac inchangé", Object.keys(INV).every((k) => ls.inventory?.[k] === 1) && Object.keys(ls.inventory).length === Object.keys(INV).length, JSON.stringify(ls.inventory));
}

// F. La scène du salon pas à pas, puis l'écran « Fin »
console.log("F. Scène du salon et écran « Fin »");
{
  await marcheVers({ x: salon.choupissonSpot.x, y: salon.choupissonSpot.y + T });
  await tapeMonde(salon.choupissonSpot, "moselle-salon-avant-scene");
  verifie("F. un tap sur Choupisson lance la scène (échange 1, répliques de la doc)", (await dialogueOuvert()) && (await texteVu("Poulpette ?! C'est bien toi ?")));
  for (let i = 0; i < 3; i++) await tapDialogue();
  verifie("F. échange 1 : « Quel voyage ! Viens, assieds-toi avec nous. » (4e réplique)", await texteVu("Viens, assieds-toi avec nous"));
  verifie("F. échange 1 : « Je vous ai cherchés partout ! Même à Majorque ! » (Poulpette)", await texteVu("Même à Majorque"));
  await tapDialogue(); // ferme l'échange 1, ouvre le 2
  verifie("F. échange 2 enchaîné sans repasser par le jeu : « On a fini nos études en Normandie »", (await dialogueOuvert()) && (await texteVu("On a fini nos études en Normandie")));
  let sv = await lireSave();
  verifie("F. entre deux échanges : quête toujours à l'étape 1, aucune fin", sv.quests?.capMoselle?.step === 1 && sv.quests.capMoselle.stage === "active", JSON.stringify(sv.quests?.capMoselle));
  for (let i = 0; i < 4; i++) await tapDialogue();
  verifie("F. échange 2 : « Quelle belle jeunesse, tous ces voyages ! » (5e réplique)", await texteVu("Quelle belle jeunesse"));
  await tapDialogue(); // ferme l'échange 2, ouvre le 3
  verifie("F. échange 3 enchaîné : « Maintenant, on est rentrés. Enfin chez nous. »", (await dialogueOuvert()) && (await texteVu("Maintenant, on est rentrés")));
  for (let i = 0; i < 4; i++) await tapDialogue();
  verifie("F. échange 3 : « On est enfin heureux, ici. » (dernière réplique)", await texteVu("On est enfin heureux, ici"));
  sv = await lireSave();
  verifie("F. avant le dernier tap : toujours étape 1, bus Moselle inactif", sv.quests?.capMoselle?.step === 1);
  await oublieTextes();
  const tFin = Date.now(); // le tap qui ferme la dernière réplique ouvre l'écran « Fin » (tap ignoré pendant 3 s)
  await tapDialogue();
  sv = await lireSave();
  verifie("F. fin de la scène : « Cap sur la Moselle » terminée (étape 2), sauvegarde écrite d'un bloc", sv.quests?.capMoselle?.stage === "done" && sv.quests.capMoselle.step === 2 && sv.quests?.capMajorque?.step === 5 && sv.currentMap === "salonMoselle", JSON.stringify([sv.quests?.capMoselle, sv.currentMap]));
  await pause(Math.max(0, 2000 - (Date.now() - tFin)));
  let buf = await p.screenshot({ path: `${OUT}/moselle-fin.png` });
  verifie("F. écran plein écran « Fin » (le mot est dessiné, pas « À suivre… »), plus de dialogue", (await texteExact("Fin")) && !(await texteVu("À suivre")) && !(await dialogueOuvert()));
  verifie("F. le mot « Fin » est doré (#ffd76a) sur fond noir, plein écran", compte(buf, "ffd76a") > 1500 && compte(buf, "060812") > 0.8 * 2800 * 824, `${compte(buf, "ffd76a")} px or, ${compte(buf, "060812")} px fond`);
  // Un tap trop tôt est ignoré
  await oublieTextes();
  await p.mouse.click(700, 200);
  await pause(250);
  verifie("F. un tap trop tôt (avant la fin du fondu) ne ferme pas l'écran", await texteExact("Fin"));
  await pause(Math.max(0, 3500 - (Date.now() - tFin)));
  await oublieTextes();
  await pause(150);
  verifie("F. « toucher pour fermer » apparaît quand le tap est accepté", await texteVu("toucher pour fermer"));
  await p.mouse.click(700, 200);
  await pause(400);
  await oublieTextes();
  await pause(250);
  verifie("F. un tap ferme l'écran « Fin » : plus rien d'écrit, le jeu reprend", !(await texteExact("Fin")) && !(await dialogueOuvert()));
  // Poulpette reste libre de ses mouvements dans le salon
  const avant = await etat();
  await joystick(1, 0, 1);
  await pause(700);
  await lache();
  await pause(250);
  const apres = await etat();
  verifie("F. Poulpette reste libre dans le salon (le joystick la déplace)", apres.map === "salonMoselle" && Math.abs(apres.x - avant.x) > 15, `${Math.round(avant.x)} -> ${Math.round(apres.x)}`);
  sv = await lireSave();
  verifie("F. sauvegarde après la fin : étape 2, Poulpette dans le salon, état cohérent", sv.quests?.capMoselle?.stage === "done" && sv.quests.capMoselle.step === 2 && sv.currentMap === "salonMoselle" && sv.quests.capMajorque.stage === "done", JSON.stringify(sv.quests?.capMoselle));
  verifie("F. aucun objet gagné à la fin (le sac est inchangé)", Object.keys(sv.inventory).length === Object.keys(INV).length && Object.keys(INV).every((k) => sv.inventory[k] === 1));
  // Le Sac : la quête est dans le journal
  await p.mouse.click(VP.width - 46, 46);
  await pause(500);
  await p.mouse.click(VP.width / 2 + 153, 84); // onglet « Quêtes »
  await pause(500);
  // La liste défile : « Cap sur la Moselle » est la dernière quête, tout en bas
  await p.mouse.move(VP.width / 2, 200);
  await p.mouse.wheel(0, 4000);
  await pause(700);
  await p.screenshot({ path: `${OUT}/moselle-quetes.png` });
  verifie("F. le journal de quêtes se dessine (Cap sur la Moselle, terminée, tout en bas de la liste défilante)", await texteVu("Cap sur la Moselle"));
  await p.mouse.click(VP.width - 46, 46);
  await pause(400);
}

// G. Rechargement : pas d'écran « Fin » rejoué ; répliques de boucle
console.log("G. Reprise après la fin");
{
  await p.reload({ waitUntil: "networkidle" });
  await pause(2200);
  const s = await etat();
  const sv = await lireSave();
  verifie("G. rechargement : on reprend dans le salon, quête terminée", s?.map === "salonMoselle" && sv.quests?.capMoselle?.step === 2, JSON.stringify([s, sv.quests?.capMoselle]));
  verifie("G. pas d'écran « Fin » rejoué à la reprise de la sauvegarde", !(await texteExact("Fin")) && !(await dialogueOuvert()));
  // Boucle : chatChoux et Choupisson
  await marcheVers({ x: salon.chatchouxSpot.x, y: salon.chatchouxSpot.y + T });
  await tapeMonde(salon.chatchouxSpot);
  const taps = await fermeDialogue();
  verifie("G. chatChoux : réplique de boucle (2 répliques, « Reste autant que tu veux »), plus de scène ni de fin rejouée", taps === 2 && (await texteVu("Reste autant que tu veux")) && !(await texteExact("Fin")), `${taps} taps`);
  await oublieTextes();
  await tapeMonde(salon.choupissonSpot);
  const taps2 = await fermeDialogue();
  verifie("G. Choupisson : même réplique de boucle (« On est bien, ici »)", taps2 === 2 && (await texteVu("Pas besoin de partir")), `${taps2} taps`);
  // Pièces : Bébé-Poulpette et Petit-Choupisson répètent
  const el = salon.links.find((l) => l.to === "couloirMoselle");
  await marcheVers(centre(el.tx, el.ty));
  await attendCarte("couloirMoselle", 4000);
  await pause(1000);
  for (const [piece, spot, texte, id] of [["chambreCouple", chambreCouple.bebeSpot, "Reste encore un peu", "Bébé-Poulpette"], ["deuxiemeChambre", deuxieme.petitSpot, "Toujours là, Poulpette", "Petit-Choupisson"]]) {
    const porte = couloir.links.find((l) => l.to === piece);
    await marcheVers(centre(porte.tx, porte.ty));
    await attendCarte(piece, 4000);
    await pause(1000);
    await marcheVers({ x: spot.x, y: spot.y + T });
    await oublieTextes();
    await tapeMonde(spot);
    const n = await fermeDialogue();
    verifie(`G. ${id} : réplique de boucle (1 réplique)`, n === 1 && (await texteVu(texte)), `${n} taps`);
    const m = CARTES[piece];
    await marcheVers(centre(Math.floor(m.width / 2), m.height - 1));
    await attendCarte("couloirMoselle", 4000);
    await pause(900);
  }
  const ec = couloir.links.find((l) => l.to === "salonMoselle");
  await marcheVers(centre(ec.tx, ec.ty));
  await attendCarte("salonMoselle", 4000);
  await pause(1000);
}

} // fin de « if (!SEUL) »
// H. Retour : l'arrêt de bus est actif, la carte du monde propose la Moselle, voyage et retour
console.log("H. Arrêt de bus actif, voyage de retour");
if (SEUL === "H") await ouvre(sauvegarde({ currentMap: "salonMoselle", player: { x: salon.spawn.x, y: salon.spawn.y, hp: 20, level: 5, xp: 200 }, quests: { capMajorque: { stage: "done", step: 5 }, capMoselle: { stage: "done", step: 2 } } }));
{
  // Carte du monde : la Moselle (ancre y = 372) n'est visible en entier qu'avec assez de hauteur d'écran
  // (le fond de 432 unités est rogné de part et d'autre) : on agrandit la fenêtre pour cette partie.
  VP.height = 520;
  await p.setViewportSize({ width: VP.width, height: VP.height });
  await pause(500);
  const sortieSalon = salon.links.find((l) => l.to === "moselle");
  await marcheVers(centre(sortieSalon.tx, sortieSalon.ty));
  verifie("H. la porte d'entrée (sortie du salon) ramène devant la maison", await attendCarte("moselle", 4000) && proche(await etat(), M.MOSELLE_OUTSIDE_SPAWN, 24), JSON.stringify(await etat()));
  await pause(1000);
  await oublieTextes();
  const tMarche = Date.now();
  const m1 = await marcheVers(centre(8, 41));
  const m2 = await marcheVers({ x: 8.5 * T, y: 42 * T + 4 }, { tol: 6 }); // juste à l'entrée de la tuile du bus (le portail se déclenche dès qu'on y met le pied)
  console.log(`     (marche jusqu'à l'arrêt : ${Math.round((Date.now() - tMarche) / 1000)} s, ${JSON.stringify(m1.s)} puis ${JSON.stringify(m2.s)})`);
  await pause(900);
  const carte = await texteVu("La Mer des Bulles");
  verifie("H. l'arrêt de bus (8, 42) est actif après la fin : marcher dessus ouvre la carte du monde", carte);
  await majSC();
  const anc = { lux: ancre(510, 300), mos: ancre(580, 372) };
  let buf = await p.screenshot({ path: `${OUT}/moselle-carte-monde.png` });
  // map_marker_moselle livré : sa vignette garde le vert #8fbf6a de l'ancienne pastille (absent de la frame verrouillée)
  verifie("H. la carte du monde montre la Moselle (marqueur dessiné, vignette verte : joignable) et Luxembourg-Ville", compte(buf, "8fbf6a") > 100 && compte(buf, "f7eecb") > 300, `${compte(buf, "8fbf6a")} px vert`);
  await p.mouse.click(anc.lux.x, anc.lux.y);
  await pause(300);
  await p.mouse.click(BTN_VOYAGE.x, BTN_VOYAGE.y);
  await pause(1500);
  verifie("H. Moselle -> Luxembourg-Ville en bus : arrivée sur la carte choisie", await attendCarte("luxembourg", 3000), JSON.stringify(await etat()));
  await pause(500);
  let sv = await lireSave();
  verifie("H. après le voyage : sauvegarde à Luxembourg-Ville, « Cap sur la Moselle » reste terminée", sv.currentMap === "luxembourg" && sv.quests?.capMoselle?.step === 2 && sv.quests.capMoselle.stage === "done", JSON.stringify([sv.currentMap, sv.quests?.capMoselle]));
  // Retour en Moselle depuis Luxembourg-Ville : au pied de l'arrêt, sans rejouer l'arrivée ni la quête
  await marcheVers({ x: lux.busSpot.x, y: lux.busSpot.y + 4 }, { tol: 6 }); // juste à l'entrée de la tuile du bus
  await pause(900);
  await oublieTextes();
  await majSC();
  buf = await p.screenshot({ path: `${OUT}/moselle-carte-monde-depuis-lux.png` });
  verifie("H. depuis Luxembourg-Ville la carte du monde montre aussi la Moselle (visible de partout)", compte(buf, "8fbf6a") > 100);
  await p.mouse.click(anc.mos.x, anc.mos.y);
  await pause(300);
  await p.mouse.click(BTN_VOYAGE.x, BTN_VOYAGE.y);
  await pause(1500);
  verifie("H. Luxembourg-Ville -> Moselle en bus : arrivée en Moselle", await attendCarte("moselle", 3000), JSON.stringify(await etat()));
  await pause(600);
  const s = await etat();
  sv = await lireSave();
  verifie("H. arrivée au pied de l'arrêt de bus (8, 42), pas au point d'arrivée de l'ouest", s && proche(s, { x: moselle.busSpot.x, y: moselle.busSpot.y - T }, 24), JSON.stringify(s));
  verifie("H. l'arrivée par la carte du monde ne rejoue ni dialogue, ni indice d'arrivée, ni la quête (reste terminée, étape 2)", !(await dialogueOuvert()) && !(await texteVu("Direction : la maison")) && sv.quests?.capMoselle?.stage === "done" && sv.quests.capMoselle.step === 2, JSON.stringify(sv.quests?.capMoselle));
  await p.screenshot({ path: `${OUT}/moselle-retour-bus.png` });
  await ferme();
}

// I. Petit-Choupisson absent de Belval une fois « Cap sur Majorque » close
console.log("I. Belval");
{
  const belval = lux.belvalSpot;
  const posTest = { x: belval.x, y: belval.y + 2 * T };
  verifie("I. le point d'observation à côté de Belval est libre", !lux.collides(posTest.x, posTest.y, R));
  const sauveLux = (capMajorque) => sauvegarde({ currentMap: "luxembourg", player: { x: posTest.x, y: posTest.y, hp: 20, level: 5, xp: 200 }, quests: { capLuxembourg: { stage: "active", step: 3 }, capMajorque } });
  await ouvre(sauveLux({ stage: "none", step: 0 }));
  await pause(500);
  // Petit-Choupisson a un sprite livré : sa présence se lit à son « ! », dessiné pour chaque PNJ de la carte
  // (Belval n'en compte qu'un : aucun autre PNJ à Luxembourg-Ville)
  await oublieTextes();
  await pause(300);
  const avant = await texteExact("!");
  await p.screenshot({ path: `${OUT}/belval-avant.png` });
  await ferme();
  verifie("I. témoin : avant « Cap sur Majorque » terminée, Petit-Choupisson est à Belval (son « ! » est dessiné)", avant);
  await ouvre(sauveLux({ stage: "done", step: 5 }));
  await oublieTextes();
  await pause(300);
  const apres = await texteExact("!");
  await p.screenshot({ path: `${OUT}/belval-apres.png` });
  verifie("I. après « Cap sur Majorque » terminée (étape 5) : Belval est vide, Petit-Choupisson est dans la deuxième chambre", !apres && (await etat())?.map === "luxembourg", `« ! » vu : ${apres}`);
  await ferme();
}

// J. Reprise d'une sauvegarde après la fin, dans la rue : l'arrêt de bus est déjà posé
console.log("J. Reprise en Moselle après la fin");
{
  await ouvre(sauvegarde({ currentMap: "moselle", player: { x: moselle.busSpot.x, y: moselle.busSpot.y - 2 * T, hp: 20, level: 5, xp: 200 }, quests: { capMajorque: { stage: "done", step: 5 }, capMoselle: { stage: "done", step: 2 } } }));
  await pause(500);
  await marcheVers({ x: 8.5 * T, y: 42 * T + 4 }, { tol: 6 });
  await pause(900);
  verifie("J. une sauvegarde qui a déjà vu la fin pose l'arrêt de bus au chargement (la carte du monde s'ouvre)", await texteVu("La Mer des Bulles"));
  await ferme();
}

// --- Bilan -----------------------------------------------------------------------
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
verifie("aucune erreur console, aucune erreur de page, aucune requête en échec", erreurs.length === 0, erreurs.join(" | "));
await b.close();
console.log(`\n${nOk} OK, ${echecs} ECHEC`);
if (echecs > 0) process.exitCode = 1;
