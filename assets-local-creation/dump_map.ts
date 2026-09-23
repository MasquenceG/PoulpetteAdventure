// Exporte la grille de tuiles d'une carte du jeu en JSON, pour que la carte
// peinte soit générée sur la disposition réelle (et donc alignée avec les
// collisions). Réutilise le code du jeu plutôt que de recopier la géométrie.
//
//   npx tsx assets-local-creation/dump_map.ts > guilis.json
import { Tile, TILE } from "../src/game/constants";
import { GuilisIsland } from "../src/game/world/GuilisIsland";

const map = new GuilisIsland();
const names = Object.fromEntries(
  Object.entries(Tile).filter(([, v]) => typeof v === "number").map(([k, v]) => [v, k])
);

console.log(
  JSON.stringify({
    id: map.id,
    width: map.width,
    height: map.height,
    tile: TILE,
    legend: names,
    tiles: map.tiles,
    points: {
      spawn: map.spawn,
      boatSpot: map.boatSpot,
      oysters: map.oysterSpots
    }
  })
);
