import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";

/**
 * Hall d'entrée d'ESIGELEC : petite pièce de passage entre la porte de la
 * rue (Normandie) et la salle de DST de math (`DevoirSurveilleInterior`).
 */
export class EsigelecHallInterior extends GameMap {
  readonly id = "esigelecHall";
  readonly displayName = "Hall d'entrée";

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /**
   * Point de réapparition en revenant de la salle de DST (juste sous la
   * porte du mur nord, symétrique de `spawn` qui est juste au-dessus de la
   * sortie du mur sud).
   */
  readonly returnFromDst: { x: number; y: number };

  constructor() {
    super(8, 6);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.returnFromDst = { x: (doorX + 0.5) * TILE, y: 1.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.Wall : Tile.Floor);
      }
    }
    const doorX = Math.floor(this.width / 2);
    // Sortie au sud, vers ESIGELEC (Normandie)
    this.set(doorX, this.height - 1, Tile.Exit);
    // Porte au nord, vers la salle de DST de math
    this.set(doorX, 0, Tile.DoorDst);
  }
}
