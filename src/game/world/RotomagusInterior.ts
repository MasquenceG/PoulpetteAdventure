import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_ROTOMAGUS } from "../text/normandie";

/**
 * Intérieur du Rotomagus, en Normandie : un restaurant chaleureux, plus
 * grand que la maison de Poulpette. De grands frigos à viande occupent le
 * mur gauche, plusieurs tables doubles accueillent les clients au centre.
 * Accessible seulement une fois la terrine de Yoann récupérée (voir
 * `Normandie.ts::unlockRotomagus`, `Game.ts::checkPortals`). C'est là que
 * Poulpette retrouve la piste de ChatChoux et Choupisson : **Dédé**, le
 * serveur, lui apprend que Choupisson est parti au Luxembourg (de ChatChoux,
 * en revanche, aucune nouvelle)
 * (`Game.ts::populateRotomagus`/`talkToDede`, voir GAME_DESIGN.md section 6).
 */
export class RotomagusInterior extends GameMap {
  readonly id = "rotomagus";
  readonly displayName = MAP_NAME_ROTOMAGUS;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  /** Position de Dédé, entre les tables du fond. */
  readonly dedeSpot: { x: number; y: number };

  constructor() {
    super(20, 13);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.dedeSpot = { x: doorX * TILE, y: 6.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.Wall : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers Normandie
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Grands frigos à viande, contre le mur gauche
    for (let y = 1; y <= 5; y++) {
      this.set(1, y, Tile.MeatFridge);
      this.set(2, y, Tile.MeatFridge);
    }

    // Tables doubles (table + une chaise de chaque côté), pour les clients
    for (const [tx, ty] of [
      [7, 3],
      [13, 3],
      [7, 8],
      [13, 8]
    ]) {
      this.set(tx, ty, Tile.DinerTable);
      this.set(tx - 1, ty, Tile.Chair);
      this.set(tx + 1, ty, Tile.Chair);
    }
  }
}
