import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_CHAMBRE_44 } from "../text/soller";

/**
 * Chambre 44 de l'Hôtel 5 étoiles, à Port de Sóller : deuxième pièce en
 * enfilade (l'entrée mène du hall à la chambre, la sortie remonte au hall).
 * Un grand lit, une baie vitrée sur la mer (dessinée par le jeu). **Bébé-
 * Poulpette** s'y trouve tant que `capMajorque.step < 4` (voir
 * `Game.ts::populateChambre44`). Ouverte dès l'arrivée.
 */
export class Chambre44Interior extends GameMap {
  readonly id = "chambre44";
  readonly displayName = MAP_NAME_CHAMBRE_44;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Position de Bébé-Poulpette, au pied du lit. */
  readonly bebeSpot: { x: number; y: number };

  constructor() {
    super(10, 7);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.bebeSpot = { x: (doorX + 0.5) * TILE, y: 3.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.Rug);
      }
    }
    // Sortie au centre du mur du bas, vers le hall de l'Hôtel
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Grand lit contre le mur de droite
    this.set(this.width - 3, 1, Tile.Bed);
    this.set(this.width - 2, 1, Tile.Bed);
  }
}
