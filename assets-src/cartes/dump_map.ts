// Exporte la grille de tuiles d'une carte du jeu en JSON, pour que la carte
// peinte soit générée sur la disposition réelle (et donc alignée avec les
// collisions). Réutilise le code du jeu plutôt que de recopier la géométrie.
//
//   npx tsx assets-src/cartes/dump_map.ts guilis > guilis.json
//   npx tsx assets-src/cartes/dump_map.ts dodo > dodo.json
//   npx tsx assets-src/cartes/dump_map.ts maison > maison.json
//   npx tsx assets-src/cartes/dump_map.ts normandie > normandie.json
//   npx tsx assets-src/cartes/dump_map.ts appartement > appartement.json
//   npx tsx assets-src/cartes/dump_map.ts esigelecHall > esigelec_hall.json
//   npx tsx assets-src/cartes/dump_map.ts devoirSurveille > devoir_surveille.json
//   npx tsx assets-src/cartes/dump_map.ts boucherie > boucherie.json
//   npx tsx assets-src/cartes/dump_map.ts rotomagus > rotomagus.json
import { Tile, TILE } from "../../src/game/constants";
import { ApartmentInterior } from "../../src/game/world/ApartmentInterior";
import { BoucherieInterior } from "../../src/game/world/BoucherieInterior";
import { DevoirSurveilleInterior } from "../../src/game/world/DevoirSurveilleInterior";
import { DodoIsland } from "../../src/game/world/DodoIsland";
import { EsigelecHallInterior } from "../../src/game/world/EsigelecHallInterior";
import type { GameMap } from "../../src/game/world/GameMap";
import { GuilisIsland } from "../../src/game/world/GuilisIsland";
import { HomeInterior } from "../../src/game/world/HomeInterior";
import { Normandie } from "../../src/game/world/Normandie";
import { RotomagusInterior } from "../../src/game/world/RotomagusInterior";

const id = process.argv[2] ?? "guilis";
const names = Object.fromEntries(
  Object.entries(Tile).filter(([, v]) => typeof v === "number").map(([k, v]) => [v, k])
);

let map: GameMap & { id: string };
let points: Record<string, unknown>;
if (id === "normandie") {
  // Portes posées fermées (Boucherie, Rotomagus) : état de la carte au
  // chargement, avant unlockBoucherie()/unlockRotomagus()
  const n = new Normandie();
  map = n;
  points = { spawn: n.spawn, boatSpot: n.boatSpot, buildings: n.buildings, cowPasture: n.cowPasture };
} else if (id === "maison") {
  // Niveau 1 : l'amélioration de la maison est désactivée (voir CLAUDE.md)
  const home = new HomeInterior(1);
  map = home;
  points = { spawn: home.spawn, bed: home.bed, workbench: home.workbench };
} else if (id === "appartement") {
  const a = new ApartmentInterior();
  map = a;
  points = { spawn: a.spawn, table: a.table };
} else if (id === "esigelecHall") {
  const h = new EsigelecHallInterior();
  map = h;
  points = { spawn: h.spawn, returnFromDst: h.returnFromDst, geoffreySpot: h.geoffreySpot };
} else if (id === "devoirSurveille") {
  const d = new DevoirSurveilleInterior();
  map = d;
  points = { spawn: d.spawn, deskPickup: d.deskPickup };
} else if (id === "boucherie") {
  const b = new BoucherieInterior();
  map = b;
  points = { spawn: b.spawn, yoannSpot: b.yoannSpot, counterFront: b.counterFront };
} else if (id === "rotomagus") {
  const r = new RotomagusInterior();
  map = r;
  points = { spawn: r.spawn };
} else if (id === "dodo") {
  const dodo = new DodoIsland();
  map = dodo;
  points = { spawn: dodo.spawn, boatSpot: dodo.boatSpot, sugar: dodo.sugarSpots };
} else {
  const guilis = new GuilisIsland();
  map = guilis;
  points = { spawn: guilis.spawn, boatSpot: guilis.boatSpot, oysters: guilis.oysterSpots };
}

console.log(
  JSON.stringify({
    id: map.id,
    width: map.width,
    height: map.height,
    tile: TILE,
    legend: names,
    tiles: map.tiles,
    points
  })
);
