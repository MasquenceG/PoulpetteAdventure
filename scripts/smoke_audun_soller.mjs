// Test de fumée d'Audun-le-Tiche et de Port de Sóller : cartes, monstres,
// sauvegarde v11, quêtes « Cap sur Audun-le-Tiche » et « Cap sur Majorque »,
// objets, portes, carte du monde et bus.
//
// Partie 1 (Node, vrai code du jeu bundlé avec esbuild) :
//   - grilles d'Audun-le-Tiche (48×36) et de Port de Sóller (60×44) : portes
//     ouvertes au centre du mur sud (aucun DoorClosed), arrêt de bus, mer à
//     gauche de Sóller, intérieurs (tailles, sorties, porte unique de la
//     chambre 44, hall (boîtes aux lettres, ascenseur, escalier), rayon jardinerie, table à la paëlla) ;
//   - atteignabilité (BFS, cercle de Poulpette) : portes, bus, Propriétaire,
//     boîtes aux lettres, jardinerie, chambre 44, Bébé-Poulpette, Serveuse,
//     table à la paëlla, chaque point d'apparition ;
//   - points d'apparition : centre et cercle de patrouille sans tuile solide
//     (sans autre tuile que l'eau pour les Méduses), à 8 tuiles au moins des
//     portes et du bus ;
//   - simulation à 60 Hz du vrai `Monster.update` : Méduse qui ne quitte
//     jamais l'eau (même poussée vers la berge), Guêpe (télégraphe 0,5 s puis
//     piqué, 2 dégâts), Touriste (flash puis ruée, 1 seul dégât), Droguée ;
//   - `SaveManager.load` (localStorage simulé) : migration v10 -> v12 (v11 = Audun/Sóller, v12 = Moselle),
//     `sanitizeCapAudun`/`sanitizeCapMajorque`, nouvelles cartes et objets.
// Partie 2 (Chromium, émulation tactile 1400×412, densité 2) : Poulpette
//   pilotée UNIQUEMENT au joystick (événements Pointer) et par des taps :
//   migration v10 -> v12 avec progression intacte ; bus de DLR -> carte du
//   monde (Audun-le-Tiche apparaît) -> arrivée à Audun-le-Tiche ; carte du
//   monde sans Port de Sóller avant la lettre ; Dernier appartement,
//   Entrée de l'immeuble (boîtes fermées sans clé, ascenseur « HORS SERVICE »),
//   escalier -> Dernier appartement (étage), Propriétaire (clé, dialogue de 5
//   répliques), redescente, boîtes aux lettres (lettre de l'hôtel, étape 3),
//   remontée -> Propriétaire, bus -> Port de Sóller ;
//   Hôtel, chambre 44, Bébé-Poulpette (6 répliques, fondu vers la Moselle,
//   elle disparaît) ; Restaurant (paëlla prise puis gag de la Serveuse, fuite)
//   ; Carrefour (Plant de tomate cerise, une seule fois) ; sauvegarde sans
//   les objets de quête : ils sont redonnés au chargement.
//
// Recette (build, preview et test dans le même conteneur, voir CLAUDE.md ;
// sans conteneur : PW_CHROMIUM_PATH=/opt/pw-browsers/chromium et un preview
// lancé à la main sur 127.0.0.1:4173) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.50.0-noble sh -c "npm install --silent --no-save playwright-core@1.50.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_audun_soller.mjs"
import { chromium } from "playwright-core";
import { build } from "esbuild";
import { mkdirSync, mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const R = 12; // Player.radius
// Densité 2 (pas 2,625) et écran large : le jeu ramène sa densité à 2 si la machine rame (Game.dprCap) ;
// en la fixant, le zoom entier (1,5) est stable et toute la carte du monde (960 unités) tient à l'écran.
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
const tmp = mkdtempSync(join(tmpdir(), "audun-soller-"));
const src = (p) => JSON.stringify(join(racine, "src/game", p));
writeFileSync(
  join(tmp, "entry.ts"),
  `export { Audun, AUDUN_MONSTER_SPAWNS } from ${src("world/Audun.ts")};
export { ImmeubleAudunInterior } from ${src("world/ImmeubleAudunInterior.ts")};
export { DernierAppartementInterior } from ${src("world/DernierAppartementInterior.ts")};
export { CarrefourInterior } from ${src("world/CarrefourInterior.ts")};
export { Soller, SOLLER_MONSTER_SPAWNS } from ${src("world/Soller.ts")};
export { HotelSollerInterior } from ${src("world/HotelSollerInterior.ts")};
export { Chambre44Interior } from ${src("world/Chambre44Interior.ts")};
export { RestaurantPaellaInterior } from ${src("world/RestaurantPaellaInterior.ts")};
export { Dlr } from ${src("world/Dlr.ts")};
export { Monster, MONSTER_KINDS } from ${src("entities/Monster.ts")};
export { SaveManager, SAVE_VERSION } from ${src("save/SaveManager.ts")};
export { Tile, SOLID_TILES, PORTAL_TILES, TILE_SPEED } from ${src("constants.ts")};
export { ITEMS } from ${src("items.ts")};`
);
await build({ entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node", outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine });
const M = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const { Tile, Monster, MONSTER_KINDS } = M;

const audun = new M.Audun();
const hall = new M.ImmeubleAudunInterior();
const dernier = new M.DernierAppartementInterior();
const carrefour = new M.CarrefourInterior();
const soller = new M.Soller();
const hotel = new M.HotelSollerInterior();
const chambre44 = new M.Chambre44Interior();
const resto = new M.RestaurantPaellaInterior();
const dlr = new M.Dlr();
const CARTES = { audun, hallImmeuble: hall, dernierAppartement: dernier, carrefour, soller, hotelSoller: hotel, chambre44, restaurantPaella: resto, dlr };
const centre = (tx, ty) => ({ x: (tx + 0.5) * T, y: (ty + 0.5) * T });
const porteDe = (carte, kind) => carte.buildings.find((x) => x.door === kind);
const dernierB = porteDe(audun, "dernierAppartement");
const carrefourB = porteDe(audun, "carrefour");
const hotelB = porteDe(soller, "hotel");
const restoB = porteDe(soller, "restaurant");

// --- BFS sur la grille (pas de 4 px, cercle de rayon R) -----------------------------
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

// =============================================================================
// PARTIE 1 : Node
// =============================================================================
console.log("--- Partie 1 : grilles, monstres, sauvegarde (Node) ---");

const compteTuiles = (m, t) => {
  const l = [];
  for (let y = 0; y < m.height; y++) for (let x = 0; x < m.width; x++) if (m.get(x, y) === t) l.push([x, y]);
  return l;
};

// 1a. Audun-le-Tiche
{
  verifie("Audun : 48×36 tuiles", audun.width === 48 && audun.height === 36);
  verifie("Audun : nom affiché « Audun-le-Tiche »", audun.displayName === "Audun-le-Tiche" && audun.id === "audun");
  const dd = compteTuiles(audun, Tile.DoorDernierApp), dc = compteTuiles(audun, Tile.DoorCarrefour);
  verifie("Audun : une porte Dernier appartement, au centre du mur sud (24,17)", dd.length === 1 && dd[0][0] === 24 && dd[0][1] === 17, JSON.stringify(dd));
  verifie("Audun : une porte Carrefour, au centre du mur sud (40,10)", dc.length === 1 && dc[0][0] === 40 && dc[0][1] === 10, JSON.stringify(dc));
  verifie("Audun : aucune porte fermée (bâtiments décoratifs sans porte, rien de verrouillé)", compteTuiles(audun, Tile.DoorClosed).length === 0);
  verifie("Audun : portes = portails non solides", [Tile.DoorDernierApp, Tile.DoorCarrefour].every((t) => M.PORTAL_TILES.has(t) && !M.SOLID_TILES.has(t)));
  const bus = compteTuiles(audun, Tile.Bus);
  verifie("Audun : un seul arrêt de bus, à l'est (45,24), à l'opposé du verger", bus.length === 1 && bus[0][0] === 45 && bus[0][1] === 24, JSON.stringify(bus));
  verifie("Audun : arrivée libre au-dessus du bus", !audun.collides(audun.spawn.x, audun.spawn.y, R));
  const mir = compteTuiles(audun, Tile.Mirabellier);
  verifie("Audun : verger de mirabelliers au nord-ouest (troncs solides)", mir.length >= 5 && mir.every(([x, y]) => x < 15 && y < 15) && M.SOLID_TILES.has(Tile.Mirabellier), String(mir.length));
  verifie("Audun : terre rougeâtre présente et praticable", compteTuiles(audun, Tile.RedEarth).length > 100 && !M.SOLID_TILES.has(Tile.RedEarth));
  verifie("Audun : pavé gris dominant", compteTuiles(audun, Tile.Pavement).length > compteTuiles(audun, Tile.RedEarth).length);
  const dep = audun.spawn;
  verifie("Audun : pied du Dernier appartement atteignable depuis le bus", atteignable(audun, dep, dernierB.outsideSpawn));
  verifie("Audun : porte du Dernier appartement franchissable", atteignable(audun, dep, { x: dernierB.doorX, y: dernierB.doorY }));
  verifie("Audun : pied du Carrefour atteignable", atteignable(audun, dep, carrefourB.outsideSpawn));
  verifie("Audun : porte du Carrefour franchissable", atteignable(audun, dep, { x: carrefourB.doorX, y: carrefourB.doorY }));
  verifie("Audun : le bus est atteignable (retour)", atteignable(audun, dernierB.outsideSpawn, centre(45, 24)));
  for (const s of M.AUDUN_MONSTER_SPAWNS) verifie(`Audun : point ${s.kind}(${s.tx},${s.ty}) atteignable`, atteignable(audun, dep, centre(s.tx, s.ty)));
}

// 1b. Port de Sóller
{
  verifie("Sóller : 60×44 tuiles", soller.width === 60 && soller.height === 44);
  verifie("Sóller : nom affiché « Port de Sóller »", soller.displayName === "Port de Sóller" && soller.id === "soller");
  // Mer à gauche : chaque ligne commence par de l'eau, jamais d'eau à droite de la plage
  let merOk = true, droiteSansEau = true, sable = 0;
  for (let y = 1; y <= 42; y++) {
    if (soller.get(1, y) !== Tile.Water) merOk = false;
    for (let x = 26; x < 60; x++) if (soller.get(x, y) === Tile.Water) droiteSansEau = false;
    for (let x = 0; x < 30; x++) if (soller.get(x, y) === Tile.Sand) sable++;
  }
  verifie("Sóller : mer à gauche (colonne 1 d'eau sur toute la hauteur)", merOk);
  verifie("Sóller : aucune eau à droite de x = 26 (pavé partout ailleurs)", droiteSansEau);
  verifie("Sóller : petite plage de sable le long de l'eau", sable > 60, String(sable));
  verifie("Sóller : pavé chaud sur la promenade", soller.get(20, 12) === Tile.WarmPavement || soller.get(16, 12) === Tile.WarmPavement);
  const dh = compteTuiles(soller, Tile.DoorHotel), dr = compteTuiles(soller, Tile.DoorRestaurant);
  // État au chargement : la porte de l'Hôtel est posée fermée (DoorClosed, solide, aucun message)
  // jusqu'à unlockHotel() ; celle du Restaurant est ouverte d'emblée.
  const dc0 = compteTuiles(soller, Tile.DoorClosed);
  verifie("Sóller : porte de l'hôtel posée fermée (DoorClosed) au centre du mur sud (35,19), aucun DoorHotel", dh.length === 0 && dc0.length === 1 && dc0[0][0] === 35 && dc0[0][1] === 19, JSON.stringify({ dh, dc0 }));
  verifie("Sóller : DoorClosed est solide (aucun portail sous les pieds)", M.SOLID_TILES.has(Tile.DoorClosed) && soller.hotelUnlocked === false);
  verifie("Sóller : une porte de restaurant, au centre du mur sud (22,33), ouverte d'emblée", dr.length === 1 && dr[0][0] === 22 && dr[0][1] === 33 && !M.SOLID_TILES.has(Tile.DoorRestaurant), JSON.stringify(dr));
  const bus = compteTuiles(soller, Tile.Bus);
  verifie("Sóller : un seul arrêt de bus, côté terre (55,38)", bus.length === 1 && bus[0][0] === 55 && bus[0][1] === 38, JSON.stringify(bus));
  verifie("Sóller : arrivée libre au-dessus du bus", !soller.collides(soller.spawn.x, soller.spawn.y, R));
  const dep = soller.spawn;
  verifie("Sóller : pied de l'hôtel atteignable depuis le bus", atteignable(soller, dep, hotelB.outsideSpawn));
  verifie("Sóller : porte de l'hôtel infranchissable tant que la paëlla n'est pas prise", !atteignable(soller, dep, { x: hotelB.doorX, y: hotelB.doorY }));
  // unlockHotel() : DoorClosed -> DoorHotel, idempotente (la carte reste ainsi ouverte pour la suite du script)
  soller.unlockHotel();
  soller.unlockHotel();
  const dhApres = compteTuiles(soller, Tile.DoorHotel);
  verifie("Sóller : unlockHotel() pose DoorHotel (35,19), plus aucune DoorClosed, idempotente", soller.hotelUnlocked === true && dhApres.length === 1 && dhApres[0][0] === 35 && dhApres[0][1] === 19 && compteTuiles(soller, Tile.DoorClosed).length === 0 && !M.SOLID_TILES.has(Tile.DoorHotel), JSON.stringify(dhApres));
  verifie("Sóller : porte de l'hôtel franchissable une fois ouverte", atteignable(soller, dep, { x: hotelB.doorX, y: hotelB.doorY }));
  verifie("Sóller : pied du restaurant atteignable", atteignable(soller, dep, restoB.outsideSpawn));
  verifie("Sóller : porte du restaurant franchissable", atteignable(soller, dep, { x: restoB.doorX, y: restoB.doorY }));
  verifie("Sóller : l'eau est solide pour Poulpette (elle reste sur la berge)", M.SOLID_TILES.has(Tile.Water));
  for (const s of M.SOLLER_MONSTER_SPAWNS.filter((q) => q.kind === "touriste")) verifie(`Sóller : touriste(${s.tx},${s.ty}) atteignable`, atteignable(soller, dep, centre(s.tx, s.ty)));

  // Hauts-fonds : l'eau à 2 tuiles ou moins du sable est Tile.Shallow (praticable, ralentit) ;
  // plus au large, Tile.Water reste solide. Sable, promenade et points utiles inchangés.
  let sansSable = 0, basHaut = 0, bandeKo = [], largeKo = [], nShallow = 0;
  for (let y = 1; y <= 42; y++) {
    let xs = 0;
    while (xs < 60 && soller.get(xs, y) !== Tile.Sand) xs++; // premier sable de la ligne
    if (xs >= 60) { sansSable++; continue; }
    for (let k = 1; k <= 2; k++) if (soller.get(xs - k, y) !== Tile.Shallow) bandeKo.push(`(${xs - k},${y})`);
    if (soller.get(xs - 3, y) !== Tile.Water || soller.get(0, y) !== Tile.Water) largeKo.push(`(${xs - 3},${y})`);
  }
  for (let y = 0; y < 44; y++) for (let x = 0; x < 60; x++) if (soller.get(x, y) === Tile.Shallow) nShallow++;
  verifie("Sóller hauts-fonds : chaque ligne a 2 cases Shallow collées au sable", sansSable === 0 && bandeKo.length === 0, bandeKo.slice(0, 6).join(" "));
  verifie("Sóller hauts-fonds : au large (3e case et colonne 0) l'eau profonde reste Water", largeKo.length === 0, largeKo.slice(0, 6).join(" "));
  verifie("Sóller hauts-fonds : Shallow n'est pas solide et ralentit comme ailleurs (TILE_SPEED 0,72)", !M.SOLID_TILES.has(Tile.Shallow) && M.TILE_SPEED[Tile.Shallow] > 0.5 && M.TILE_SPEED[Tile.Shallow] < 1 && M.SOLID_TILES.has(Tile.Water), `${nShallow} cases`);
  verifie("Sóller hauts-fonds : bande de 60 à 120 cases le long de la plage", nShallow >= 60 && nShallow <= 120, String(nShallow));
  // Poulpette entre depuis la plage dans les hauts-fonds, en ressort, et s'arrête au large
  const yb = 22, xs0 = (() => { let x = 0; while (soller.get(x, yb) !== Tile.Sand) x++; return x; })();
  verifie("Sóller hauts-fonds : de la plage on entre dans la bande (cercle libre sur la 1re et la 2e case)", !soller.collides((xs0 - 0.5) * T, (yb + 0.5) * T, R) && !soller.collides((xs0 - 1.5) * T, (yb + 0.5) * T, R));
  verifie("Sóller hauts-fonds : l'eau profonde au-delà bloque (cercle collé à la 3e case)", soller.collides((xs0 - 2.9) * T, (yb + 0.5) * T, R + 4));
  verifie("Sóller hauts-fonds : joignables depuis le bus et on en revient (aller-retour BFS)", atteignable(soller, dep, centre(xs0 - 2, yb)) && atteignable(soller, centre(xs0 - 2, yb), dep));
  verifie("Sóller hauts-fonds : aucun point utile modifié (bus, portes, spawns Touristes en pavé)", soller.get(55, 38) === Tile.Bus && soller.get(22, 33) === Tile.DoorRestaurant && M.SOLLER_MONSTER_SPAWNS.filter((q) => q.kind === "touriste").every((q) => soller.get(q.tx, q.ty) === Tile.WarmPavement || soller.get(q.tx, q.ty) === Tile.Sand));
  verifie("Sóller hauts-fonds : aucune Méduse n'apparaît dans les hauts-fonds, ni à moins de 2 cases", M.SOLLER_MONSTER_SPAWNS.filter((q) => q.kind === "meduse").every((q) => {
    for (let dy = -2; dy <= 2; dy++) for (let dx = -2; dx <= 2; dx++) if (soller.get(q.tx + dx, q.ty + dy) === Tile.Shallow) return false;
    return soller.get(q.tx, q.ty) === Tile.Water;
  }));
}

// 1c. Intérieurs
{
  // Entrée de l'immeuble (rez-de-chaussée) : boîtes aux lettres, ascenseur en panne, escalier
  verifie("Entrée de l'immeuble : 12×8, id « hallImmeuble », nom « Entrée de l'immeuble »", hall.width === 12 && hall.height === 8 && hall.id === "hallImmeuble" && hall.displayName === "Entrée de l'immeuble");
  verifie("Entrée de l'immeuble : sortie au centre du mur sud (6,7)", hall.get(6, 7) === Tile.Exit && compteTuiles(hall, Tile.Exit).length === 1);
  const bal = compteTuiles(hall, Tile.Mailboxes);
  verifie("Entrée de l'immeuble : 2 tuiles de boîtes aux lettres solides, près de la porte", bal.length === 2 && bal.every(([x, y]) => y === 7 && Math.abs(x - 6) <= 2) && M.SOLID_TILES.has(Tile.Mailboxes), JSON.stringify(bal));
  const asc = compteTuiles(hall, Tile.ElevatorDoor);
  verifie("Entrée de l'immeuble : ascenseur (2 tuiles solides, mur nord)", asc.length === 2 && asc.every(([, y]) => y === 0) && M.SOLID_TILES.has(Tile.ElevatorDoor) && !M.PORTAL_TILES.has(Tile.ElevatorDoor), JSON.stringify(asc));
  const esc = compteTuiles(hall, Tile.DoorStairs);
  verifie("Entrée de l'immeuble : une seule tuile d'escalier (portail non solide, mur nord)", esc.length === 1 && esc[0][1] === 0 && M.PORTAL_TILES.has(Tile.DoorStairs) && !M.SOLID_TILES.has(Tile.DoorStairs), JSON.stringify(esc));
  verifie("Entrée de l'immeuble : plus de Propriétaire ni de cartons ici", compteTuiles(hall, Tile.Cardboard).length === 0 && compteTuiles(hall, Tile.TeacherDesk).length === 0);
  verifie("Entrée de l'immeuble : arrivée libre, boîtes aux lettres à portée de tap", !hall.collides(hall.spawn.x, hall.spawn.y, R) && atteignable(hall, hall.spawn, { x: hall.mailboxes.x, y: hall.mailboxes.y - T }));
  verifie("Entrée de l'immeuble : ascenseur à portée de tap", atteignable(hall, hall.spawn, { x: hall.elevator.x, y: hall.elevator.y + T }));
  verifie("Entrée de l'immeuble : escalier franchissable depuis l'entrée", atteignable(hall, hall.spawn, { x: hall.stairs.x, y: hall.stairs.y }));
  verifie("Entrée de l'immeuble : retour de l'escalier libre, et ni sur un portail ni sur la sortie", !hall.collides(hall.returnFromStairs.x, hall.returnFromStairs.y, R) && hall.get(Math.floor(hall.returnFromStairs.x / T), Math.floor(hall.returnFromStairs.y / T)) === Tile.Floor);
  verifie("Entrée de l'immeuble : de l'escalier on rejoint la sortie (aucun soft-lock)", atteignable(hall, hall.returnFromStairs, { x: hall.spawn.x, y: (hall.height - 1 + 0.5) * T }));
  // Dernier appartement (étage)
  verifie("Dernier appartement : 14×9 (comme le Premier appartement)", dernier.width === 14 && dernier.height === 9);
  verifie("Dernier appartement : sortie au centre du mur sud (l'escalier qui redescend)", dernier.get(7, 8) === Tile.Exit && compteTuiles(dernier, Tile.Exit).length === 1);
  verifie("Dernier appartement : plus de boîtes aux lettres (déplacées au rez-de-chaussée)", compteTuiles(dernier, Tile.Mailboxes).length === 0 && !("mailboxes" in dernier));
  verifie("Dernier appartement : cartons empilés (solides), bureau du Propriétaire (solide)", compteTuiles(dernier, Tile.Cardboard).length >= 4 && compteTuiles(dernier, Tile.TeacherDesk).length >= 3);
  verifie("Dernier appartement : Propriétaire derrière son bureau, sur tuile libre", !dernier.collides(dernier.proprietaireSpot.x, dernier.proprietaireSpot.y, R) && dernier.proprietaireSpot.y < 3 * T);
  verifie("Dernier appartement : Propriétaire joignable pour lui parler (à moins de 2,5 tuiles)", atteignable(dernier, dernier.spawn, { x: 6.5 * T, y: 4.5 * T }) && Math.hypot(6.5 * T - dernier.proprietaireSpot.x, 4.5 * T - dernier.proprietaireSpot.y) < 2.5 * T);
  verifie("Dernier appartement : de l'étage on rejoint la sortie vers l'escalier (aucun soft-lock)", atteignable(dernier, { x: 6.5 * T, y: 4.5 * T }, { x: dernier.spawn.x, y: (dernier.height - 1 + 0.5) * T }));
  verifie("Carrefour : sortie au centre du mur sud", carrefour.get(9, carrefour.height - 1) === Tile.Exit);
  verifie("Carrefour : rayon jardinerie (2 tuiles solides) et rayons", compteTuiles(carrefour, Tile.GardenRack).length === 2 && compteTuiles(carrefour, Tile.Shelf).length >= 10);
  verifie("Carrefour : rayon jardinerie à portée de tap", atteignable(carrefour, carrefour.spawn, { x: carrefour.garden.x, y: carrefour.garden.y + T }));
  verifie("Carrefour : caisse à portée de tap", atteignable(carrefour, carrefour.spawn, { x: carrefour.checkout.x, y: carrefour.checkout.y + T }));
  verifie("Hôtel : porte de la chambre 44 UNIQUE (les autres portes du hall sont du décor solide)", compteTuiles(hotel, Tile.DoorChambre44).length === 1 && compteTuiles(hotel, Tile.DoorClosed).length >= 3 && !M.SOLID_TILES.has(Tile.DoorChambre44) && M.SOLID_TILES.has(Tile.DoorClosed));
  verifie("Hôtel : sortie au centre du mur sud, porte de la chambre 44 au centre du mur nord", hotel.get(8, hotel.height - 1) === Tile.Exit && hotel.get(8, 0) === Tile.DoorChambre44);
  verifie("Hôtel : porte de la chambre 44 franchissable depuis l'entrée", atteignable(hotel, hotel.spawn, { x: 8.5 * T, y: 0.5 * T }));
  verifie("Hôtel : marbre non solide, réception (comptoir) et canapé solides", !M.SOLID_TILES.has(Tile.MarbleFloor) && compteTuiles(hotel, Tile.BarCounter).length >= 3 && compteTuiles(hotel, Tile.Sofa).length >= 1);
  verifie("Chambre 44 : sortie au centre du mur sud", chambre44.get(5, chambre44.height - 1) === Tile.Exit);
  verifie("Chambre 44 : Bébé-Poulpette sur tuile libre, joignable", !chambre44.collides(chambre44.bebeSpot.x, chambre44.bebeSpot.y, R) && atteignable(chambre44, chambre44.spawn, { x: chambre44.bebeSpot.x, y: chambre44.bebeSpot.y + 2 * T }));
  verifie("Restaurant : sortie au centre du mur sud", resto.get(8, resto.height - 1) === Tile.Exit);
  verifie("Restaurant : une table à la paëlla (solide), une poêle de 3 tuiles", compteTuiles(resto, Tile.PaellaTable).length === 1 && compteTuiles(resto, Tile.PaellaPan).length === 3 && M.SOLID_TILES.has(Tile.PaellaTable));
  verifie("Restaurant : table à la paëlla à portée de tap", atteignable(resto, resto.spawn, { x: resto.paellaTable.x, y: resto.paellaTable.y + 2 * T }));
  verifie("Restaurant : Serveuse sur tuile libre, joignable", !resto.collides(resto.serveuseSpot.x, resto.serveuseSpot.y, R) && atteignable(resto, resto.spawn, { x: resto.serveuseSpot.x, y: resto.serveuseSpot.y + 2 * T }));
}

// 1d. Points d'apparition
{
  const PATROL = 40;
  const verifPoint = (carte, nom, s, zones, aquatique) => {
    const def = MONSTER_KINDS[s.kind];
    const half = Math.max(def.width, def.height) / 2;
    const c = centre(s.tx, s.ty);
    const nomP = `${nom} ${s.kind}(${s.tx},${s.ty})`;
    const gene = (x, y, r) => (aquatique ? carte.leavesWater(x, y, r) : carte.collides(x, y, r));
    verifie(`${nomP} : centre libre`, !gene(c.x, c.y, half));
    let cercle = true;
    for (let a = 0; a < 360; a += 5) {
      if (gene(c.x + Math.cos((a * Math.PI) / 180) * PATROL, c.y + Math.sin((a * Math.PI) / 180) * PATROL, half)) cercle = false;
    }
    verifie(`${nomP} : 72 points du cercle de patrouille libres${aquatique ? " (que de l'eau)" : ""}`, cercle);
    for (const [zn, [zx, zy]] of Object.entries(zones)) {
      const d = Math.hypot(s.tx - zx, s.ty - zy);
      verifie(`${nomP} : à ${d.toFixed(1)} tuiles de ${zn} (>= 8)`, d >= 8);
    }
  };
  const zAudun = { "bus": [45, 24], "porte Dernier appartement": [24, 17], "porte Carrefour": [40, 10] };
  const zSoller = { "bus": [55, 38], "porte hôtel": [35, 19], "porte restaurant": [22, 33] };
  const sa = M.AUDUN_MONSTER_SPAWNS, ss = M.SOLLER_MONSTER_SPAWNS;
  verifie("Audun : 4 Guêpes de mirabelle (aux indices 0 à 3) et 4 Droguées (4 à 7)", sa.slice(0, 4).every((s) => s.kind === "guepe_mirabelle") && sa.slice(4).length === 4 && sa.slice(4).every((s) => s.kind === "droguee"));
  verifie("Sóller : 4 Méduses (aux indices 0 à 3), 4 Touristes (4 à 7) et 2 Touristes de la terrasse du Glacier (8 et 9, ajoutés à la fin)", ss.slice(0, 4).every((s) => s.kind === "meduse") && ss.length === 10 && ss.slice(4).every((s) => s.kind === "touriste") && ss[4].tx === 21 && ss[7].tx === 13);
  for (const s of sa) verifPoint(audun, "Audun", s, zAudun, false);
  for (const s of ss) verifPoint(soller, "Sóller", s, zSoller, s.kind === "meduse");
  verifie("Guêpes de mirabelle : toutes dans le verger (nord-ouest)", sa.filter((s) => s.kind === "guepe_mirabelle").every((s) => s.tx < 15 && s.ty < 15));
  verifie("Méduses : toutes dans l'eau, à gauche de la carte", ss.filter((s) => s.kind === "meduse").every((s) => soller.get(s.tx, s.ty) === Tile.Water && s.tx < 12));
  verifie("Touristes : tous sur le pavé ou le sable (jamais dans l'eau)", ss.filter((s) => s.kind === "touriste").every((s) => soller.get(s.tx, s.ty) !== Tile.Water));
}

// 1e. Simulation du vrai Monster.update
{
  const DT = 1 / 60;
  const joueur = (x, y) => ({ x, y, radius: 12, hits: [], takeHit(d) { this.hits.push(d); return true; } });
  const def = MONSTER_KINDS;
  verifie("Quatre nouveaux monstres déclarés (droguee, guepe_mirabelle, meduse, touriste)", ["droguee", "guepe_mirabelle", "meduse", "touriste"].every((k) => def[k] && def[k].contactDamage === 1 && def[k].respawn > 0 && def[k].xp > 0));
  verifie("Méduse : aquatique, poursuite très lente (< 30 px/s)", def.meduse.aquatic === true && def.meduse.chaseSpeed < 30 && !def.droguee.aquatic && !def.touriste.aquatic);

  // Méduse : ne quitte jamais l'eau, y compris quand Poulpette est sur la berge et qu'elle la poursuit
  for (const s of M.SOLLER_MONSTER_SPAWNS.filter((q) => q.kind === "meduse")) {
    const c = centre(s.tx, s.ty);
    const m = new Monster("meduse", c.x, c.y);
    const loin = joueur(-9999, -9999);
    let horsEau = 0, minX = m.x, maxX = m.x;
    for (let i = 0; i < 60 * 30; i++) {
      m.update(DT, loin, soller);
      if (soller.leavesWater(m.x, m.y, 12)) horsEau++;
      minX = Math.min(minX, m.x); maxX = Math.max(maxX, m.x);
    }
    verifie("méduse : hors carte compte comme hors de l'eau", soller.leavesWater(-5, 100, 12) && soller.leavesWater(100, -5, 12) && soller.leavesWater(soller.width * 32 + 5, 100, 12));
    verifie(`méduse(${s.tx},${s.ty}) : 30 s de dérive sans jamais toucher autre chose que de l'eau (étendue ${(maxX - minX).toFixed(0)} px)`, horsEau === 0 && maxX - minX > 15);
    // Poulpette sur la berge, à l'est : la méduse la suit vers la plage sans y entrer
    const berge = joueur(c.x + 6 * T, c.y);
    const m2 = new Monster("meduse", c.x, c.y);
    let horsEau2 = 0, xMax = m2.x;
    for (let i = 0; i < 60 * 25; i++) {
      m2.update(DT, berge, soller);
      if (soller.leavesWater(m2.x, m2.y, 12)) horsEau2++;
      xMax = Math.max(xMax, m2.x);
    }
    verifie(`méduse(${s.tx},${s.ty}) : poursuite vers la berge sans jamais sortir de l'eau (${horsEau2} pas hors de l'eau, a avancé de ${(xMax - c.x).toFixed(0)} px)`, horsEau2 === 0);
    // Même coup de l'épée (recul de 320 px/s) : jamais projetée sur la plage
    const m3 = new Monster("meduse", c.x, c.y);
    m3.takeHit(1, c.x - 30, c.y);
    let horsEau3 = 0;
    for (let i = 0; i < 60 * 3; i++) {
      m3.update(DT, loin, soller);
      if (soller.leavesWater(m3.x, m3.y, 12)) horsEau3++;
    }
    verifie(`méduse(${s.tx},${s.ty}) : le recul d'un coup ne la sort pas de l'eau`, horsEau3 === 0);
  }

  // Guêpe de mirabelle : télégraphe 0,5 s puis piqué en ligne droite, 2 dégâts en piqué
  {
    const s = M.AUDUN_MONSTER_SPAWNS[0];
    const c = centre(s.tx, s.ty);
    const m = new Monster("guepe_mirabelle", c.x, c.y);
    const p = joueur(c.x + 70, c.y);
    const trace = [];
    for (let i = 0; i < 60 * 4; i++) {
      const x0 = m.x, y0 = m.y;
      m.update(DT, p, audun);
      trace.push({ t: (i + 1) * DT, v: Math.hypot(m.x - x0, m.y - y0) / DT });
    }
    const i0 = trace.findIndex((r) => r.v > 120);
    // (la toute première image rattrape la patrouille depuis le point d'origine : on mesure après 0,2 s)
    const i1 = trace.findIndex((r) => r.t > 0.2 && r.v > 120);
    const vMax = Math.max(...trace.filter((r) => r.t > 0.2 && r.t < 1.0).map((r) => r.v));
    verifie(`guêpe : piqué à ${vMax.toFixed(0)} px/s (175) après ${trace[i1]?.t.toFixed(2)} s de télégraphe (0,5 s)`, i1 > 0 && trace[i1].t > 0.45 && trace[i1].t < 0.65 && vMax > 165 && vMax < 185);
    verifie(`guêpe : 2 dégâts pendant le piqué (vus : ${[...new Set(p.hits)].join(",")})`, p.hits.includes(2));
  }

  // Touriste : flash 0,5 s puis ruée de 90 px ; JAMAIS plus de 1 dégât (câlin-photo)
  {
    const s = M.SOLLER_MONSTER_SPAWNS.find((q) => q.kind === "touriste" && q.tx === 35);
    const c = centre(s.tx, s.ty);
    const m = new Monster("touriste", c.x, c.y);
    const p = joueur(c.x + 70, c.y);
    const trace = [];
    for (let i = 0; i < 60 * 5; i++) {
      const x0 = m.x, y0 = m.y;
      m.update(DT, p, soller);
      trace.push({ t: (i + 1) * DT, v: Math.hypot(m.x - x0, m.y - y0) / DT, dx: m.x - c.x });
    }
    const vMax = Math.max(...trace.filter((r) => r.t > 0.2 && r.t < 1.0).map((r) => r.v));
    verifie(`touriste : ruée à ${vMax.toFixed(0)} px/s (150)`, vMax > 140 && vMax < 160);
    verifie(`touriste : contact = câlin-photo, 1 dégât au plus, même en ruée (vus : ${[...new Set(p.hits)].join(",")})`, p.hits.length > 0 && p.hits.every((d) => d === 1));
  }

  // Droguée : poursuite lente (~32 px/s), jamais dans un mur, patrouille tranquille
  for (const s of M.AUDUN_MONSTER_SPAWNS.filter((q) => q.kind === "droguee")) {
    const c = centre(s.tx, s.ty);
    const m = new Monster("droguee", c.x, c.y);
    const p = joueur(c.x + 80, c.y);
    const d0 = Math.hypot(p.x - m.x, p.y - m.y);
    let mur = 0;
    for (let i = 0; i < 60; i++) {
      m.update(DT, p, audun);
      if (audun.collides(m.x, m.y, 11)) mur++;
    }
    const avance = d0 - Math.hypot(p.x - m.x, p.y - m.y);
    verifie(`droguée(${s.tx},${s.ty}) : poursuite lente (${avance.toFixed(1)} px en 1 s, vitesse 32)`, avance > 26 && avance < 38 && mur === 0);
    const m2 = new Monster("droguee", c.x, c.y);
    const loin = joueur(-9999, -9999);
    let mur2 = 0;
    for (let i = 0; i < 60 * 20; i++) {
      m2.update(DT, loin, audun);
      if (audun.collides(m2.x, m2.y, 11)) mur2++;
    }
    verifie(`droguée(${s.tx},${s.ty}) : erre 20 s sans toucher un mur`, mur2 === 0);
  }
}

// 1f. SaveManager : migration v10 -> v11, sanitize, cartes et objets nouveaux
{
  const stock = new Map();
  globalThis.localStorage = {
    getItem: (k) => (stock.has(k) ? stock.get(k) : null),
    setItem: (k, v) => stock.set(k, String(v)),
    removeItem: (k) => stock.delete(k)
  };
  const base = (over) => ({
    version: 10,
    currentMap: "dlr",
    player: { x: 300, y: 400, hp: 9, level: 6, xp: 320 },
    inventory: { terrine: 1, coquillage: 7, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "active", step: 5, kehrbots: 4, chariots: 2 }
    },
    nodesTaken: { "guilis:huitre:0": 1000 },
    spawnsKilled: { "dlr:2": 2000 },
    flags: { talkedTo: ["marmotte", "christof:audun"], seenSkillToast: true, boatUnlocked: true, seen: ["boat:depart", "dlr:arrival"] },
    settings: { sound: false, vibration: true },
    savedAt: "2026-01-01T00:00:00.000Z",
    ...over
  });
  const sm = new M.SaveManager();
  stock.set("poulpette_save", JSON.stringify(base()));
  const v11 = sm.load();
  verifie("SAVE_VERSION vaut 14 (v10 migrée jusqu'à v14 au chargement)", M.SAVE_VERSION === 14);
  verifie("Migration v10 -> v12 : capAudun et capMajorque par défaut", JSON.stringify(v11?.quests.capAudun) === JSON.stringify({ stage: "none", step: 0 }) && JSON.stringify(v11?.quests.capMajorque) === JSON.stringify({ stage: "none", step: 0 }), JSON.stringify([v11?.quests.capAudun, v11?.quests.capMajorque]));
  verifie(
    "Migration v10 -> v12 : progression intacte (niveau, XP, sac, quêtes, DLR, monstre mort)",
    v11?.version === 14 && v11.player.level === 6 && v11.player.xp === 320 && v11.inventory.terrine === 1 && v11.inventory.coquillage === undefined && v11.inventory.cle_airbnb === 1 && v11.inventory.pc_minecraft === 1 &&
      v11.quests.capLuxembourg.step === 5 && v11.quests.capDlr.step === 5 && v11.quests.capDlr.kehrbots === 4 && v11.quests.capNormandie.step === 4 && v11.currentMap === "dlr" &&
      v11.spawnsKilled["dlr:2"] === 2000 && v11.nodesTaken["guilis:huitre:0"] === 1000 && v11.flags.talkedTo.includes("christof:audun") && v11.flags.seen.includes("dlr:arrival")
  );
  const v11b = (over, more = {}) => {
    stock.set("poulpette_save", JSON.stringify(base({ version: 11, quests: { ...base().quests, ...over }, ...more })));
    return sm.load();
  };
  let q = v11b({ capAudun: { stage: "active", step: 2 } })?.quests.capAudun;
  verifie("capAudun : étape 2 conservée", q?.stage === "active" && q.step === 2, JSON.stringify(q));
  q = v11b({ capAudun: { stage: "done", step: 1 } })?.quests.capAudun;
  verifie("capAudun : « terminée » => étape 4", q?.stage === "done" && q.step === 4, JSON.stringify(q));
  q = v11b({ capAudun: { stage: "none", step: 3 } })?.quests.capAudun;
  verifie("capAudun : « pas commencée » remet l'étape à 0", q?.step === 0, JSON.stringify(q));
  q = v11b({ capAudun: { stage: "active", step: 0 } })?.quests.capAudun;
  verifie("capAudun : active à l'étape 0 -> étape 1", q?.step === 1, JSON.stringify(q));
  q = v11b({ capAudun: { stage: "active", step: 99 } })?.quests.capAudun;
  verifie("capAudun : valeur aberrante bornée (<= 4)", q?.step === 4, JSON.stringify(q));
  q = v11b({ capMajorque: { stage: "active", step: 4 } })?.quests.capMajorque;
  verifie("capMajorque : étape 4 (fondu interrompu) => quête terminée, étape 5", q?.stage === "done" && q.step === 5, JSON.stringify(q));
  q = v11b({ capAudun: { stage: "active", step: 4 } })?.quests.capAudun;
  verifie("capAudun : active/étape 4 incohérent => terminée", q?.stage === "done" && q.step === 4, JSON.stringify(q));
  q = v11b({ capMajorque: { stage: "done", step: 0 } })?.quests.capMajorque;
  verifie("capMajorque : « terminée » => étape 5", q?.stage === "done" && q.step === 5, JSON.stringify(q));
  q = v11b({ capMajorque: { stage: "none", step: 5 } })?.quests.capMajorque;
  verifie("capMajorque : « pas commencée » remet l'étape à 0", q?.step === 0, JSON.stringify(q));
  q = v11b({ capMajorque: { stage: "active", step: 99 } })?.quests.capMajorque;
  verifie("capMajorque : valeur aberrante bornée (<= 5)", q?.step === 5, JSON.stringify(q));
  q = v11b({ capMajorque: undefined, capAudun: undefined });
  verifie("champs absents en v11 -> valeurs par défaut", q?.quests.capAudun.stage === "none" && q.quests.capMajorque.step === 0);
  for (const carte of ["audun", "hallImmeuble", "dernierAppartement", "carrefour", "soller", "hotelSoller", "chambre44", "restaurantPaella"]) {
    const s = v11b({}, { currentMap: carte });
    verifie(`currentMap « ${carte} » accepté`, s?.currentMap === carte);
  }
  const inconnue = v11b({}, { currentMap: "carte_inconnue" });
  verifie("currentMap inconnue ramenée à guilis", inconnue?.currentMap === "guilis");
  const inv = v11b({}, { inventory: { cle_boite_aux_lettres: 5, lettre_hotel_soller: 2, plant_tomate_cerise: 3, paella_poulet: 9, objet_inconnu: 3 } });
  verifie(
    "Inventaire : les 4 nouveaux objets acceptés et plafonnés à 1, objet inconnu écarté",
    inv?.inventory.cle_boite_aux_lettres === 1 && inv.inventory.lettre_hotel_soller === 1 && inv.inventory.plant_tomate_cerise === 1 && inv.inventory.paella_poulet === 1 && !("objet_inconnu" in (inv?.inventory ?? {})),
    JSON.stringify(inv?.inventory)
  );
  verifie(
    "Objets : clé et lettre = quête uniques (non légendaires), plant et paëlla = légendaires uniques",
    M.ITEMS.cle_boite_aux_lettres.unique === true && !M.ITEMS.cle_boite_aux_lettres.legendary && M.ITEMS.lettre_hotel_soller.unique === true && !M.ITEMS.lettre_hotel_soller.legendary &&
      M.ITEMS.plant_tomate_cerise.legendary === true && M.ITEMS.plant_tomate_cerise.unique === true && M.ITEMS.paella_poulet.legendary === true && M.ITEMS.paella_poulet.unique === true
  );
  const spk = v11b({}, { spawnsKilled: { "audun:0": 5000, "soller:4": 6000 } });
  verifie("spawnsKilled « audun:<indice> » et « soller:<indice> » conservés", spk?.spawnsKilled["audun:0"] === 5000 && spk.spawnsKilled["soller:4"] === 6000);
  // Une sauvegarde plus récente (v15) n'est jamais écrasée
  stock.set("poulpette_save", JSON.stringify(base({ version: 15 })));
  verifie("Sauvegarde v15 (plus récente) : non chargée et sauvée de côté", sm.load() === null && stock.has("poulpette_save_backup_v15"));
}

// =============================================================================
// PARTIE 2 : Chromium
// =============================================================================
console.log("--- Partie 2 : jeu dans Chromium (émulation téléphone) ---");
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

const VUES_BASE = ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint", "map:dlr", "dlr:arrival"];
const INV_BASE = { dst_math: 1, terrine: 1, cle_appartement: 1, veste_choupisson: 1, cle_airbnb: 1, pc_minecraft: 1 };
function sauvegarde(over = {}) {
  const { quests: qOver, ...reste } = over;
  return {
    version: 11,
    currentMap: "dlr",
    player: { x: dlr.spawn.x, y: dlr.spawn.y, hp: 20, level: 5, xp: 200 },
    inventory: { ...INV_BASE },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 5 },
      capDlr: { stage: "active", step: 4, kehrbots: 4, chariots: 2 },
      capAudun: { stage: "none", step: 0 },
      capMajorque: { stage: "none", step: 0 },
      ...qOver
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: [...VUES_BASE]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString(),
    ...reste
  };
}
const vuesAudun = [...VUES_BASE, "map:audun", "audun_arrivee"];
const vuesSoller = [...vuesAudun, "map:soller", "soller_arrivee"];
const flagsAudun = (seen = vuesAudun, extra = []) => ({
  talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked", "christof:met", "christof:audun", ...extra],
  seenSkillToast: true,
  boatUnlocked: true,
  seen
});
const DLR_FINI = { stage: "done", step: 5, kehrbots: 4, chariots: 2 };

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
// Le jeu ramène sa densité de canvas de 2,625 à 2 si la machine rame (Game.dprCap) : le zoom entier
// change alors (3 px/unité à 2 de densité = 1,5 ; à 2,625 = 1,143). On le relit donc dans la page.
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
/** Tape un point du monde (NPC, meuble) et renvoie le nombre de taps pour fermer le dialogue qui suit. */
async function tapeMonde(cible, nomShot = null) {
  await majSC();
  const s = await etat();
  const pt = ecran(CARTES[s.map], s, cible.x, cible.y);
  if (nomShot) await p.screenshot({ path: `${OUT}/${nomShot}.png` });
  await p.mouse.click(pt.x, pt.y);
  await pause(450);
}

/** Nombre de pixels d'une couleur exacte dans une capture (carré centré sur `c` si fourni, en pixels CSS). */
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

// Carte du monde : ancre d'un marqueur en pixels CSS (mêmes formules que Game.resize + WorldMapPanel.draw)
const ancre = (ax, ay) => ({
  x: (Math.round((VP.width / SC - 960) / 2) + ax) * SC,
  y: (Math.round((VP.height / SC - 432) / 2) + ay) * SC
});
let ANC_AUDUN = ancre(740, 254);
let ANC_SOLLER = ancre(720, 95);
/** Relit le zoom du jeu et recalcule les ancres de la carte du monde (à appeler quand elle est ouverte). */
async function majAncres() {
  await majSC();
  ANC_AUDUN = ancre(740, 254);
  ANC_SOLLER = ancre(720, 95);
}
const BTN_VOYAGE = { x: VP.width - 200 - 20 + 100, y: VP.height - 46 - 16 + 23 };
const FERMER_CARTE = { x: VP.width - 36, y: 32 };
// Marqueurs livrés (map_marker_audun / map_marker_soller) : médaillon crème, comme les autres ; leurs
// vignettes gardent la teinte des anciennes pastilles (#a8553a, #e0a94a), en petite quantité.
const CREME = "f7eecb";
const COUL_AUDUN = "a8553a";
const COUL_SOLLER = "e0a94a";
/** Marqueur affiché sur cette ancre (médaillon crème + teinte de sa vignette). */
const marqueurVu = (buf, anc, coul) => compte(buf, CREME, anc, 16 * SC) > 300 && compte(buf, coul, anc, 16 * SC) > 20;
/** Rien sur cette ancre : ni médaillon ni teinte de la destination. */
const marqueurAbsent = (buf, anc, coul) => compte(buf, CREME, anc, 22 * SC) === 0 && compte(buf, coul, anc, 22 * SC) === 0;

// ---------------------------------------------------------------------------
// A. Migration v10 -> v11 dans le navigateur, progression intacte
console.log("A. Migration v10 -> v11");
{
  const v10 = sauvegarde({ version: 10, currentMap: "dlr", player: { x: dlr.spawn.x, y: dlr.spawn.y, hp: 12, level: 6, xp: 640 }, inventory: { ...INV_BASE, coquillage: 7 } });
  delete v10.quests.capAudun;
  delete v10.quests.capMajorque;
  v10.spawnsKilled = { "dlr:0": Date.now() };
  await ouvre(v10);
  await pause(6200); // autosave inconditionnelle (AUTOSAVE_INTERVAL = 5 s)
  const sv = await lireSave();
  verifie("A. version 14 écrite", sv.version === 14, String(sv.version));
  verifie("A. capAudun et capMajorque par défaut", JSON.stringify(sv.quests?.capAudun) === JSON.stringify({ stage: "none", step: 0 }) && JSON.stringify(sv.quests?.capMajorque) === JSON.stringify({ stage: "none", step: 0 }), JSON.stringify([sv.quests?.capAudun, sv.quests?.capMajorque]));
  verifie(
    "A. progression intacte (niveau, XP, sac, quêtes, monstre mort)",
    sv.player?.level === 6 && sv.player?.xp === 640 && sv.inventory?.coquillage === undefined && sv.inventory?.pc_minecraft === 1 && sv.inventory?.cle_airbnb === 1 &&
      sv.quests?.capDlr?.step === 4 && sv.quests?.capLuxembourg?.step === 5 && sv.quests?.capNormandie?.step === 4 && (sv.spawnsKilled?.["dlr:0"] ?? 0) > 0,
    JSON.stringify({ player: sv.player, inv: sv.inventory })
  );
  await p.screenshot({ path: `${OUT}/audun-migration.png` });
  await ferme();
}

// ---------------------------------------------------------------------------
// B. La chaîne : bus de DLR -> Audun-le-Tiche -> Propriétaire -> lettre -> bus -> Port de Sóller
console.log("B. Chaîne DLR -> Audun-le-Tiche -> Port de Sóller");
{
  await ouvre(sauvegarde({ currentMap: "dlr", quests: { capDlr: { stage: "active", step: 4, kehrbots: 4, chariots: 2 } }, flags: flagsAudun(VUES_BASE) }));
  // 1. Bus de DLR : annonce, étape 5, carte du monde avec Audun-le-Tiche
  await marcheVers(centre(54, 38));
  const dlgBus = await fermeDialogue();
  await pause(500);
  let sv = await lireSave();
  verifie("B. bus de DLR (étape 4) : une réplique « direction Audun-le-Tiche », puis étape 5", dlgBus === 1 && sv.quests?.capDlr?.step === 5 && (await texteVu("direction Audun-le-Tiche")), `${dlgBus} taps ; ${JSON.stringify(sv.quests?.capDlr)}`);
  await majAncres();
  let buf = await p.screenshot({ path: `${OUT}/audun-carte-depuis-dlr.png` });
  verifie("B. la carte du monde propose Audun-le-Tiche (marqueur dessiné)", marqueurVu(buf, ANC_AUDUN, COUL_AUDUN), `${compte(buf, CREME, ANC_AUDUN, 16 * SC)} crème, ${compte(buf, COUL_AUDUN, ANC_AUDUN, 16 * SC)} rouille`);
  verifie("B. Port de Sóller n'est pas encore sur la carte du monde", marqueurAbsent(buf, ANC_SOLLER, COUL_SOLLER));
  await p.mouse.click(ANC_AUDUN.x, ANC_AUDUN.y);
  await pause(300);
  await p.screenshot({ path: `${OUT}/audun-carte-selectionnee.png` });
  await p.mouse.click(BTN_VOYAGE.x, BTN_VOYAGE.y);
  await pause(1500); // fondu (0,9 s) + arrivée
  verifie("B. DLR -> Audun-le-Tiche en bus : arrivée à Audun-le-Tiche", await attendCarte("audun", 3000), JSON.stringify(await etat()));
  await pause(300);
  await p.screenshot({ path: `${OUT}/audun-arrivee.png` });
  const dlgArr = await fermeDialogue();
  await pause(500);
  sv = await lireSave();
  verifie("B. « Cap sur Audun-le-Tiche » se lance à l'arrivée (étape 1)", sv.quests?.capAudun?.stage === "active" && sv.quests.capAudun.step === 1, JSON.stringify(sv.quests?.capAudun));
  verifie("B. « Cap sur DLR » est terminée à l'arrivée", sv.quests?.capDlr?.stage === "done" && sv.quests.capDlr.step === 5, JSON.stringify(sv.quests?.capDlr));
  verifie("B. message d'arrivée à usage unique (audun_arrivee), 1 réplique du texte de la doc", sv.flags?.seen?.includes("audun_arrivee") && dlgArr === 1 && (await texteVu("Je n'aime pas du tout cet endroit")), `${dlgArr} taps`);
  const s0 = await etat();
  verifie("B. Poulpette arrive à côté de l'arrêt de bus d'Audun", s0?.map === "audun" && Math.abs(s0.x - audun.spawn.x) < 40 && Math.abs(s0.y - audun.spawn.y) < 40, JSON.stringify(s0));

  // 2. Bus d'Audun avant la lettre : Port de Sóller absent de la carte du monde
  await marcheVers(centre(45, 24));
  await pause(600);
  await majAncres();
  buf = await p.screenshot({ path: `${OUT}/audun-carte-avant-lettre.png` });
  verifie("B. bus d'Audun avant la lettre : carte du monde sans Port de Sóller", marqueurAbsent(buf, ANC_SOLLER, COUL_SOLLER) && marqueurVu(buf, ANC_AUDUN, COUL_AUDUN));
  await p.mouse.click(FERMER_CARTE.x, FERMER_CARTE.y);
  await pause(400);

  // 3. Entrée de l'immeuble (rez-de-chaussée) : boîtes fermées, ascenseur en panne, escalier ; puis l'étage
  await marcheVers({ x: dernierB.doorX, y: dernierB.doorY - 4 });
  verifie("B. marche jusqu'au portail : entrée dans l'Entrée de l'immeuble (pas directement l'appartement)", await attendCarte("hallImmeuble", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await p.screenshot({ path: `${OUT}/audun-hall-immeuble.png` });
  // Boîtes aux lettres sans la clé : fermées à clé
  await marcheVers({ x: hall.mailboxes.x, y: hall.mailboxes.y - T });
  await tapeMonde(hall.mailboxes);
  const tapsFerme = await fermeDialogue();
  sv = await lireSave();
  verifie("B. boîtes aux lettres sans la clé : « fermées à clé », rien ne change", tapsFerme === 1 && (await texteVu("Elles sont fermées à clé")) && sv.quests?.capAudun?.step === 1 && !sv.inventory?.lettre_hotel_soller, `${tapsFerme} taps`);
  // Ascenseur en panne
  await marcheVers({ x: hall.elevator.x, y: hall.elevator.y + T });
  await tapeMonde(hall.elevator, "audun-ascenseur");
  const tapsAsc = await fermeDialogue();
  sv = await lireSave();
  verifie("B. ascenseur : « HORS SERVICE », une réplique, rien ne change", tapsAsc === 1 && (await texteVu("HORS SERVICE")) && (await etat())?.map === "hallImmeuble" && sv.quests?.capAudun?.step === 1, `${tapsAsc} taps`);
  // Escalier : on monte au Dernier appartement
  await marcheVers({ x: hall.stairs.x, y: hall.stairs.y });
  verifie("B. l'escalier mène au Dernier appartement", await attendCarte("dernierAppartement", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await p.screenshot({ path: `${OUT}/audun-dernier-appartement.png` });
  const sHaut = await etat();
  verifie("B. arrivée à l'étage au pied de l'escalier (sortie)", Math.abs(sHaut.x - dernier.spawn.x) < 20 && Math.abs(sHaut.y - dernier.spawn.y) < 20, JSON.stringify(sHaut));
  // Propriétaire
  await marcheVers({ x: 6.5 * T, y: 4.5 * T });
  await tapeMonde(dernier.proprietaireSpot, "audun-proprietaire");
  const tapsProp = await fermeDialogue();
  await pause(500);
  sv = await lireSave();
  verifie("B. Propriétaire, première visite : dialogue de 5 répliques", tapsProp === 5 && (await texteVu("partis ce matin")), `${tapsProp} taps`);
  verifie("B. le Propriétaire donne directement la clé de la boîte aux lettres (étape 2)", sv.inventory?.cle_boite_aux_lettres === 1 && sv.quests?.capAudun?.step === 2 && sv.flags?.talkedTo?.includes("proprietaire"), JSON.stringify([sv.inventory, sv.quests?.capAudun]));
  verifie("B. message système de la remise de la clé", await texteVu("Tu as reçu : Clé de la boîte aux lettres."));
  await tapeMonde(dernier.proprietaireSpot);
  const tapsProp2 = await fermeDialogue();
  sv = await lireSave();
  verifie("B. Propriétaire reparlé avant la lettre : 2 répliques (« La boîte aux lettres est dans l'entrée »)", tapsProp2 === 2 && sv.quests?.capAudun?.step === 2 && sv.inventory?.cle_boite_aux_lettres === 1, `${tapsProp2} taps`);

  // 4. On redescend (escalier dans l'autre sens), boîtes aux lettres avec la clé : la lettre de l'hôtel
  await marcheVers({ x: dernier.spawn.x, y: (dernier.height - 1 + 0.5) * T });
  verifie("B. sortie de l'étage : retour à l'Entrée de l'immeuble (et non à Audun)", await attendCarte("hallImmeuble", 4000), JSON.stringify(await etat()));
  await pause(600);
  const sBas = await etat();
  verifie("B. redescente : arrivée au pied de l'escalier", Math.abs(sBas.x - hall.returnFromStairs.x) < 20 && Math.abs(sBas.y - hall.returnFromStairs.y) < 20, JSON.stringify(sBas));
  await p.screenshot({ path: `${OUT}/audun-hall-retour.png` });
  await marcheVers({ x: hall.mailboxes.x, y: hall.mailboxes.y - T });
  await tapeMonde(hall.mailboxes, "audun-boites");
  const xpAvant = sv.player?.xp ?? 0;
  const tapsLettre = await fermeDialogue();
  await pause(500);
  sv = await lireSave();
  verifie("B. boîte ouverte : 6 répliques (« La clé tourne ! » + les 5 lignes de la lettre)", tapsLettre === 6 && (await texteVu("La clé tourne")) && (await texteVu("Majorque ! C'est là qu'ils étaient")), `${tapsLettre} taps`);
  verifie("B. lettre dans le Sac, « Cap sur Audun-le-Tiche » étape 3", sv.inventory?.lettre_hotel_soller === 1 && sv.quests?.capAudun?.step === 3 && sv.inventory?.cle_boite_aux_lettres === 1, JSON.stringify([sv.inventory, sv.quests?.capAudun]));
  verifie("B. XP créditée à la lecture de la lettre (15)", (sv.player?.xp ?? 0) >= xpAvant + 15, `${xpAvant} -> ${sv.player?.xp}`);
  verifie("B. message système de la lettre", await texteVu("Tu as reçu : Lettre de l'hôtel de Port de Sóller."));
  await tapeMonde(hall.mailboxes);
  const tapsVide = await fermeDialogue();
  sv = await lireSave();
  verifie("B. la boîte est vide ensuite, pas de seconde lettre", tapsVide === 1 && (await texteVu("La boîte aux lettres est vide")) && sv.inventory?.lettre_hotel_soller === 1, `${tapsVide} taps`);
  // Remonter : l'escalier fonctionne dans les deux sens, le Propriétaire est resté à l'étage
  await marcheVers({ x: hall.stairs.x, y: hall.stairs.y });
  verifie("B. on remonte par l'escalier (deuxième fois)", await attendCarte("dernierAppartement", 4000), JSON.stringify(await etat()));
  await pause(600);
  await marcheVers({ x: 6.5 * T, y: 4.5 * T });
  await tapeMonde(dernier.proprietaireSpot);
  const tapsApres = await fermeDialogue();
  verifie("B. Propriétaire après la lettre : 2 répliques d'encouragement (boucle)", tapsApres === 2 && (await texteVu("Une lettre de Majorque")), `${tapsApres} taps`);
  // Le Sac (clé, lettre) et le journal de quêtes se dessinent sans exception
  await p.mouse.click(VP.width - 46, 46);
  await pause(500);
  await p.screenshot({ path: `${OUT}/audun-sac.png` });
  await p.mouse.click(VP.width / 2 + 153, 84); // onglet « Quêtes »
  await pause(500);
  await p.screenshot({ path: `${OUT}/audun-quetes.png` });
  verifie("B. le journal de quêtes (défilant) se dessine sans erreur", await texteVu("Cap sur le Luxembourg"));
  await p.mouse.click(VP.width - 46, 46); // referme le Sac
  await pause(400);

  // 5. Sortie, retour au bus : Majorque proposé
  await marcheVers({ x: dernier.spawn.x, y: (dernier.height - 1 + 0.5) * T });
  verifie("B. redescente de l'étage : Entrée de l'immeuble", await attendCarte("hallImmeuble", 4000), JSON.stringify(await etat()));
  await pause(600);
  await marcheVers({ x: hall.spawn.x, y: (hall.height - 1 + 0.5) * T });
  verifie("B. sortie de l'Entrée de l'immeuble : retour à Audun-le-Tiche", await attendCarte("audun", 4000), JSON.stringify(await etat()));
  await pause(600);
  const sOut = await etat();
  verifie("B. retour devant la porte du bâtiment", Math.abs(sOut.x - dernierB.outsideSpawn.x) < 20 && Math.abs(sOut.y - dernierB.outsideSpawn.y) < 20, JSON.stringify(sOut));
  await marcheVers(centre(45, 24));
  const dlgMaj = await fermeDialogue();
  await pause(500);
  sv = await lireSave();
  verifie("B. bus d'Audun après la lettre : « direction Majorque », « Cap sur Audun-le-Tiche » terminée (étape 4)", dlgMaj === 1 && sv.quests?.capAudun?.stage === "done" && sv.quests.capAudun.step === 4 && (await texteVu("direction Majorque")), `${dlgMaj} taps ; ${JSON.stringify(sv.quests?.capAudun)}`);
  await majAncres();
  buf = await p.screenshot({ path: `${OUT}/audun-carte-apres-lettre.png` });
  verifie("B. la carte du monde propose Port de Sóller (marqueur dessiné)", marqueurVu(buf, ANC_SOLLER, COUL_SOLLER), `${compte(buf, CREME, ANC_SOLLER, 16 * SC)} crème, ${compte(buf, COUL_SOLLER, ANC_SOLLER, 16 * SC)} ocre`);
  await p.mouse.click(ANC_SOLLER.x, ANC_SOLLER.y);
  await pause(300);
  await p.mouse.click(BTN_VOYAGE.x, BTN_VOYAGE.y);
  await pause(1500);
  verifie("B. Audun-le-Tiche -> Port de Sóller en bus : arrivée à Port de Sóller", await attendCarte("soller", 3000), JSON.stringify(await etat()));
  await pause(300);
  await p.screenshot({ path: `${OUT}/soller-arrivee.png` });
  const dlgSol = await fermeDialogue();
  await pause(500);
  sv = await lireSave();
  verifie("B. « Cap sur Majorque » se lance à l'arrivée (étape 1)", sv.quests?.capMajorque?.stage === "active" && sv.quests.capMajorque.step === 1, JSON.stringify(sv.quests?.capMajorque));
  verifie("B. message d'arrivée à usage unique (soller_arrivee), texte de la doc", sv.flags?.seen?.includes("soller_arrivee") && dlgSol === 1 && (await texteVu("Quelle belle baie")), `${dlgSol} taps`);
  const sS = await etat();
  verifie("B. Poulpette arrive à côté de l'arrêt de bus de Sóller", sS?.map === "soller" && Math.abs(sS.x - soller.spawn.x) < 40 && Math.abs(sS.y - soller.spawn.y) < 40, JSON.stringify(sS));

  // 6a. L'Hôtel est fermé sans la paëlla : porte solide, aucun message, aucun changement de carte
  await marcheVers({ x: hotelB.outsideSpawn.x, y: hotelB.outsideSpawn.y });
  await joystick(0, -1, 1);
  await pause(1800);
  await lache();
  await pause(500);
  const sPorte = await etat();
  sv = await lireSave();
  verifie("B. sans la paëlla : pousser la porte de l'Hôtel ne change pas de carte (porte solide)", sPorte?.map === "soller" && sPorte.ty > hotelB.doorY / T, JSON.stringify(sPorte));
  verifie("B. sans la paëlla : aucun dialogue ni message à la porte de l'Hôtel", !(await dialogueOuvert()) && sv.quests?.capMajorque?.step === 1 && !(await texteVu("Porte fermée")));
  verifie("B. sans la paëlla : la tuile de porte reste DoorClosed (jamais DoorHotel sous les pieds)", sPorte?.tile !== "DoorHotel", JSON.stringify(sPorte));

  // 6b. Le Restaurant, lui, est ouvert sans la paëlla : on y prend la paëlla, qui ouvre l'Hôtel
  await marcheVers({ x: restoB.doorX, y: restoB.doorY - 4 });
  verifie("B. le Restaurant est accessible sans la paëlla", await attendCarte("restaurantPaella", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await marcheVers({ x: resto.paellaTable.x, y: resto.paellaTable.y + 2 * T });
  await tapeMonde(resto.paellaTable);
  const tapsB = await fermeDialogue();
  await pause(1800);
  sv = await lireSave();
  verifie("B. la paëlla est prise (Sac) et Poulpette ressort devant le Restaurant", tapsB === 3 && sv.inventory?.paella_poulet === 1 && (await etat())?.map === "soller", `${tapsB} taps ; ${JSON.stringify(await etat())}`);
  await pause(300);

  // 6c. Avec la paëlla : la porte de l'Hôtel est ouverte (même session, sans rechargement)
  // Hôtel -> chambre 44 -> Bébé-Poulpette
  await marcheVers({ x: hotelB.doorX, y: hotelB.doorY - 4 });
  verifie("B. marche jusqu'au portail : entrée dans l'Hôtel 5 étoiles", await attendCarte("hotelSoller", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await p.screenshot({ path: `${OUT}/soller-hotel.png` });
  await marcheVers({ x: 8.5 * T, y: 0.5 * T });
  verifie("B. unique porte du hall : entrée dans la chambre 44", await attendCarte("chambre44", 4000), JSON.stringify(await etat()));
  await pause(1200);
  sv = await lireSave();
  verifie("B. chambre 44 atteinte : « Cap sur Majorque » étape 3", sv.quests?.capMajorque?.step === 3, JSON.stringify(sv.quests?.capMajorque));
  buf = await p.screenshot({ path: `${OUT}/soller-chambre44.png` });
  const orangeAvant = compte(buf, "f08a3c");
  verifie("B. Bébé-Poulpette est dans la chambre 44 (poulpette orange)", orangeAvant > 150, `${orangeAvant} px`);
  await marcheVers({ x: chambre44.bebeSpot.x, y: chambre44.bebeSpot.y + 2 * T });
  await tapeMonde(chambre44.bebeSpot);
  const tapsBebe = await fermeDialogue();
  verifie("B. Bébé-Poulpette : dialogue de 6 répliques (« Grande sœur ! », « Bloup ! »)", tapsBebe === 6 && (await texteVu("Grande sœur")) && (await texteVu("Dis oui, dis oui")), `${tapsBebe} taps`);
  await pause(1600); // fondu
  const finTaps = await fermeDialogue();
  sv = await lireSave();
  verifie("B. proposition acceptée : « Cap sur Majorque » terminée (étape 5)", sv.quests?.capMajorque?.stage === "done" && sv.quests.capMajorque.step === 5, JSON.stringify(sv.quests?.capMajorque));
  // Le fondu enchaîne désormais sur la dernière carte (plus d'écran « À suivre… »)
  verifie("B. le fondu mène à l'Est de la Moselle frontalière (plus d'écran « À suivre… », aucun dialogue de fin provisoire)", finTaps === 0 && !(await texteVu("À suivre")) && (await etat())?.map === "moselle" && sv.quests?.capMoselle?.stage === "active" && sv.quests.capMoselle.step === 1, `${finTaps} taps ; ${JSON.stringify(await etat())} ; ${JSON.stringify(sv.quests?.capMoselle)}`);
  await p.screenshot({ path: `${OUT}/soller-vers-moselle.png` });
  await ferme();
  // Bébé-Poulpette a disparu de la chambre 44 (sauvegarde reprise après le fondu)
  await ouvre(sauvegarde({ currentMap: "chambre44", player: { x: chambre44.spawn.x, y: chambre44.spawn.y, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "done", step: 4 }, capMajorque: { stage: "done", step: 5 }, capMoselle: { stage: "active", step: 1 } }, flags: flagsAudun(vuesSoller, ["proprietaire"]) }));
  await pause(1200);
  buf = await p.screenshot({ path: `${OUT}/soller-chambre44-vide.png` });
  verifie("B. retour dans la chambre 44 : Bébé-Poulpette a disparu (step >= 4)", (await etat())?.map === "chambre44" && compte(buf, "f08a3c") === 0, `${compte(buf, "f08a3c")} px orange`);
  await ferme();
}

// ---------------------------------------------------------------------------
// C. Restaurant de paëlla : la paëlla puis le gag de la Serveuse
console.log("C. Restaurant de paëlla");
{
  await ouvre(sauvegarde({ currentMap: "soller", player: { x: restoB.outsideSpawn.x, y: restoB.outsideSpawn.y, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "done", step: 4 }, capMajorque: { stage: "active", step: 1 } }, flags: flagsAudun(vuesSoller, ["proprietaire"]) }));
  await marcheVers({ x: restoB.doorX, y: restoB.doorY - 4 });
  verifie("C. entrée dans le Restaurant de paëlla", await attendCarte("restaurantPaella", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await p.screenshot({ path: `${OUT}/soller-restaurant.png` });
  // La Serveuse, avant la paëlla : accueil sans gag
  await marcheVers({ x: resto.serveuseSpot.x, y: resto.serveuseSpot.y + 2 * T });
  await tapeMonde(resto.serveuseSpot);
  const tapsAccueil = await fermeDialogue();
  verifie("C. Serveuse avant la paëlla : simple accueil (1 réplique)", tapsAccueil === 1 && (await texteVu("Bienvenue")), `${tapsAccueil} taps`);
  // La paëlla : prise PUIS la Serveuse s'écrie, Poulpette s'enfuit à la promenade avec la paëlla
  await marcheVers({ x: resto.paellaTable.x, y: resto.paellaTable.y + 2 * T });
  await tapeMonde(resto.paellaTable, "soller-paella");
  const tapsPaella = await fermeDialogue();
  await pause(1600);
  let sv = await lireSave();
  verifie("C. la paëlla est prise puis la Serveuse s'écrie (3 répliques : prise + 2 du gag)", tapsPaella === 3 && (await texteVu("Oh, mon prochain repas")) && (await texteVu("Aaah ! Je m'en vais")), `${tapsPaella} taps`);
  verifie("C. la paëlla de poulet est gardée dans le Sac (objet légendaire unique)", sv.inventory?.paella_poulet === 1, JSON.stringify(sv.inventory));
  const sFuite = await etat();
  verifie("C. Poulpette s'enfuit à la promenade, devant le restaurant", sFuite?.map === "soller" && Math.abs(sFuite.x - restoB.outsideSpawn.x) < 20 && Math.abs(sFuite.y - restoB.outsideSpawn.y) < 20, JSON.stringify(sFuite));
  verifie("C. « Cap sur Majorque » étape 2 (scène vue)", sv.quests?.capMajorque?.step === 2, JSON.stringify(sv.quests?.capMajorque));
  // Retour : la Serveuse rassure, la table est vide
  await marcheVers({ x: restoB.doorX, y: restoB.doorY - 4 });
  await attendCarte("restaurantPaella", 4000);
  await pause(1200);
  await marcheVers({ x: resto.serveuseSpot.x, y: resto.serveuseSpot.y + 2 * T });
  await tapeMonde(resto.serveuseSpot);
  const tapsRassure = await fermeDialogue();
  verifie("C. la Serveuse rassure Poulpette si elle revient (« Je plaisantais, petite pieuvre ! »)", tapsRassure === 1 && (await texteVu("Je plaisantais")), `${tapsRassure} taps`);
  await marcheVers({ x: resto.paellaTable.x, y: resto.paellaTable.y + 2 * T });
  await tapeMonde(resto.paellaTable);
  const tapsVide = await fermeDialogue();
  sv = await lireSave();
  verifie("C. la paëlla ne se prend qu'une fois", tapsVide === 1 && sv.inventory?.paella_poulet === 1 && (await texteVu("déjà pris la paëlla")), `${tapsVide} taps`);
  await ferme();
}

// ---------------------------------------------------------------------------
// D. Carrefour : le Plant de tomate cerise
console.log("D. Carrefour");
{
  await ouvre(sauvegarde({ currentMap: "audun", player: { x: carrefourB.outsideSpawn.x, y: carrefourB.outsideSpawn.y, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "active", step: 1 } }, flags: flagsAudun() }));
  await marcheVers({ x: carrefourB.doorX, y: carrefourB.doorY - 4 });
  verifie("D. entrée dans le Carrefour", await attendCarte("carrefour", 4000), JSON.stringify(await etat()));
  await pause(1200);
  await p.screenshot({ path: `${OUT}/audun-carrefour.png` });
  await marcheVers({ x: carrefour.garden.x, y: carrefour.garden.y + T });
  await tapeMonde(carrefour.garden, "audun-jardinerie");
  const taps = await fermeDialogue();
  await pause(400);
  let sv = await lireSave();
  verifie("D. le rayon jardinerie donne le Plant de tomate cerise (2 répliques)", taps === 2 && sv.inventory?.plant_tomate_cerise === 1, `${taps} taps ; ${JSON.stringify(sv.inventory)}`);
  await tapeMonde(carrefour.garden);
  const taps2 = await fermeDialogue();
  sv = await lireSave();
  verifie("D. le plant ne se prend qu'une fois", taps2 === 1 && sv.inventory?.plant_tomate_cerise === 1 && (await texteVu("déjà pris le plant")), `${taps2} taps`);
  await marcheVers({ x: carrefour.spawn.x, y: (carrefour.height - 1 + 0.5) * T });
  verifie("D. sortie du Carrefour : retour à Audun-le-Tiche devant sa porte", (await attendCarte("audun", 4000)), JSON.stringify(await etat()));
  await ferme();
}

// ---------------------------------------------------------------------------
// E. Objets de quête redonnés au chargement, Bébé-Poulpette absente à l'étape 4, monstres présents
console.log("E. Rechargements");
{
  // Sauvegarde à l'étape 3 sans la clé ni la lettre (par exemple éditée) : elles sont redonnées
  await ouvre(sauvegarde({ currentMap: "audun", player: { x: audun.spawn.x, y: audun.spawn.y, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "active", step: 3 } }, flags: flagsAudun() }), DEBUG_FIGE, 800);
  await pause(5800);
  const sv = await lireSave();
  verifie("E. étape 3 sans objets : la clé et la lettre sont redonnées au chargement", sv.inventory?.cle_boite_aux_lettres === 1 && sv.inventory?.lettre_hotel_soller === 1, JSON.stringify(sv.inventory));
  await ferme();
}
{
  // Étape 4 de « Cap sur Majorque » : la chambre 44 est vide
  await ouvre(sauvegarde({ currentMap: "chambre44", player: { x: chambre44.spawn.x, y: chambre44.spawn.y, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "done", step: 4 }, capMajorque: { stage: "active", step: 4 } }, flags: flagsAudun(vuesSoller) }), DEBUG_FIGE, 1500);
  const buf = await p.screenshot({ path: `${OUT}/soller-chambre44-step4.png` });
  verifie("E. étape 4 au chargement : Bébé-Poulpette n'est plus dans la chambre 44", (await etat())?.map === "chambre44" && compte(buf, "f08a3c") === 0, `${compte(buf, "f08a3c")} px orange`);
  // Sauvegarde incohérente (déjà dans la chambre 44 sans la paëlla) : on ressort normalement, sans téléportation
  await marcheVers({ x: chambre44.spawn.x, y: (chambre44.height - 1 + 0.5) * T });
  verifie("E. sauvegarde sans paëlla dans la chambre 44 : sortie vers le hall de l'Hôtel", await attendCarte("hotelSoller", 4000), JSON.stringify(await etat()));
  await pause(800);
  await marcheVers({ x: hotel.spawn.x, y: (hotel.height - 1 + 0.5) * T });
  verifie("E. sauvegarde sans paëlla : sortie de l'Hôtel vers Port de Sóller (devant la porte)", await attendCarte("soller", 4000), JSON.stringify(await etat()));
  await ferme();
}
{
  // Rechargement avec la paëlla dans le Sac : la porte de l'Hôtel est déjà ouverte (sauvegarde existante comprise)
  await ouvre(sauvegarde({ currentMap: "soller", player: { x: hotelB.outsideSpawn.x, y: hotelB.outsideSpawn.y, hp: 20, level: 5, xp: 200 }, inventory: { ...INV_BASE, paella_poulet: 1 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "done", step: 4 }, capMajorque: { stage: "active", step: 2 } }, flags: flagsAudun(vuesSoller, ["proprietaire"]) }), DEBUG_FIGE, 1500);
  await marcheVers({ x: hotelB.doorX, y: hotelB.doorY - 4 });
  verifie("E. rechargement avec la paëlla dans le Sac : l'Hôtel est déjà ouvert", await attendCarte("hotelSoller", 4000), JSON.stringify(await etat()));
  await ferme();
}
{
  // Rechargement SANS la paëlla : la porte de l'Hôtel reste fermée (aucun changement de carte, aucun message)
  await ouvre(sauvegarde({ currentMap: "soller", player: { x: hotelB.outsideSpawn.x, y: hotelB.outsideSpawn.y, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "done", step: 4 }, capMajorque: { stage: "active", step: 1 } }, flags: flagsAudun(vuesSoller, ["proprietaire"]) }), DEBUG_FIGE, 1500);
  await joystick(0, -1, 1);
  await pause(1800);
  await lache();
  await pause(500);
  const s = await etat();
  verifie("E. rechargement sans la paëlla : la porte de l'Hôtel reste fermée, sans dialogue", s?.map === "soller" && s.ty > hotelB.doorY / T && !(await dialogueOuvert()), JSON.stringify(s));
  await ferme();
}
{
  // Monstres d'Audun-le-Tiche et de Sóller dessinés (placeholders)
  await ouvre(sauvegarde({ currentMap: "audun", player: { x: 8.5 * T, y: 8.5 * T, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "active", step: 1 } }, flags: flagsAudun() }), DEBUG_FIGE, 1500);
  let buf = await p.screenshot({ path: `${OUT}/audun-verger.png` });
  verifie("E. Audun : Guêpes de mirabelle dessinées dans le verger (jaune mirabelle)", compte(buf, "e8b92b") > 60, `${compte(buf, "e8b92b")} px`);
  await ferme();
  await ouvre(sauvegarde({ currentMap: "audun", player: { x: 12.5 * T, y: 24.5 * T, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "active", step: 1 } }, flags: flagsAudun() }), DEBUG_FIGE, 1500);
  buf = await p.screenshot({ path: `${OUT}/audun-droguees.png` });
  verifie("E. Audun : Droguées dessinées (yeux rouges)", compte(buf, "d62828") > 20, `${compte(buf, "d62828")} px`);
  await ferme();
  await ouvre(sauvegarde({ currentMap: "soller", player: { x: 16.5 * T, y: 22.5 * T, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "done", step: 4 }, capMajorque: { stage: "active", step: 1 } }, flags: flagsAudun(vuesSoller) }), DEBUG_FIGE, 1500);
  buf = await p.screenshot({ path: `${OUT}/soller-baie.png` });
  verifie("E. Sóller : Méduse dessinée dans l'eau (dôme mauve)", compte(buf, "c8a8e8") > 60, `${compte(buf, "c8a8e8")} px`);
  await ferme();
}
{
  // Combat : une Droguée chatouillée (oneHit), butin, XP, message flottant
  const d0 = M.AUDUN_MONSTER_SPAWNS.findIndex((q) => q.kind === "droguee");
  const sp = M.AUDUN_MONSTER_SPAWNS[d0];
  const c = centre(sp.tx, sp.ty);
  const dep = { x: c.x + 36, y: c.y };
  await ouvre(sauvegarde({ currentMap: "audun", player: { x: dep.x, y: dep.y, hp: 20, level: 5, xp: 200 }, quests: { capDlr: DLR_FINI, capAudun: { stage: "active", step: 1 } }, flags: flagsAudun() }), { god: true, oneHit: true, freezeMonsters: true, overlay: true }, 1500);
  const ATTAQUE = { x: VP.width - 70, y: VP.height - 70 };
  let fait = false;
  for (let i = 0; i < 10 && !fait; i++) {
    await p.mouse.click(ATTAQUE.x, ATTAQUE.y);
    await pause(380);
    fait = (await lireSave()).spawnsKilled?.[`audun:${d0}`] > 0;
  }
  const sv = await lireSave();
  verifie("E. Droguée chatouillée : point mort mémorisé sous audun:<indice>, XP crédités", fait && sv.player?.xp >= 210, JSON.stringify({ k: sv.spawnsKilled, xp: sv.player?.xp, inv: sv.inventory }));
  verifie("E. « Ech sinn e Stéck Dreck ! » affiché à sa défaite", await texteVu("Ech sinn e Stéck Dreck !"));
  await ferme();
}

// --- Console propre ------------------------------------------------------------
await b.close();
verifie("Console et réseau sans erreur", erreurs.length === 0, erreurs.slice(0, 5).join(" | "));
console.log(`\n${nOk} vérifications réussies, ${echecs} échec(s).`);
process.exit(echecs > 0 ? 1 : 0);
