import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_ESIGELEC_HALL } from "../text/normandie";

/**
 * Hall d'entrée d'ESIGELEC : entre la porte de la rue (Normandie, mur sud —
 * vitré, comme un vrai hall d'école) et la salle de DST de math (mur nord,
 * `DevoirSurveilleInterior`). Coin salon avec petites tables et chaises,
 * style école d'ingénieurs 2015. Geoffrey (`Game.ts::populateEsigelecHall`)
 * s'y trouve une fois que Poulpette a lu la note sur la table de
 * l'appartement (`capNormandie.step >= 3`).
 */
export class EsigelecHallInterior extends GameMap {
  readonly id = "esigelecHall";
  readonly displayName = MAP_NAME_ESIGELEC_HALL;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /**
   * Point de réapparition en revenant de la salle de DST (juste sous la
   * porte du mur nord, symétrique de `spawn` qui est juste au-dessus de la
   * sortie du mur sud).
   */
  readonly returnFromDst: { x: number; y: number };
  /** Où Geoffrey se tient, près du coin salon côté ouest. */
  readonly geoffreySpot: { x: number; y: number };

  constructor() {
    super(16, 10);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.returnFromDst = { x: (doorX + 0.5) * TILE, y: 1.5 * TILE };
    this.geoffreySpot = { x: 6.5 * TILE, y: 7.5 * TILE };
  }

  private generate(): void {
    const doorX = Math.floor(this.width / 2);
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        if (!border) {
          this.set(x, y, Tile.Floor);
        } else if (y === this.height - 1 && x !== doorX) {
          // Mur du bas (côté porte, vers Normandie) vitré, comme un vrai hall d'école.
          this.set(x, y, Tile.GlassWall);
        } else {
          this.set(x, y, Tile.Wall);
        }
      }
    }
    // Sortie au sud, vers ESIGELEC (Normandie)
    this.set(doorX, this.height - 1, Tile.Exit);
    // Porte au nord, vers la salle de DST de math
    this.set(doorX, 0, Tile.DoorDst);

    // Coin salon : deux petites tables avec chaises, de part et d'autre de
    // l'allée centrale (colonne de la porte), style école d'ingénieurs 2015.
    for (const [tx, ty] of [
      [4, 5],
      [12, 5]
    ]) {
      this.set(tx, ty, Tile.LoungeTable);
      this.set(tx - 1, ty, Tile.Chair);
      this.set(tx + 1, ty, Tile.Chair);
      this.set(tx, ty - 1, Tile.Chair);
      this.set(tx, ty + 1, Tile.Chair);
    }
  }
}
