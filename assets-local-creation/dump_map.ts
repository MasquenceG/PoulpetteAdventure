// Exporte la grille de tuiles d'une carte du jeu en JSON, pour que la carte
// peinte soit générée sur la disposition réelle (et donc alignée avec les
// collisions). Réutilise le code du jeu plutôt que de recopier la géométrie.
//
//   npx tsx assets-local-creation/dump_map.ts guilis > guilis.json
//   npx tsx assets-local-creation/dump_map.ts dodo > dodo.json
import { Tile, TILE } from "../src/game/constants";
import { DodoIsland } from "../src/game/world/DodoIsland";
import { GuilisIsland } from "../src/game/world/GuilisIsland";

const id = process.argv[2] ?? "guilis";
const names = Object.fromEntries(
  Object.entries(Tile).filter(([, v]) => typeof v === "number").map(([k, v]) => [v, k])
);

let map: GuilisIsland | DodoIsland;
let points: Record<string, unknown>;
if (id === "dodo") {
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
