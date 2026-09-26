import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";

/**
 * Intérieur du Premier appartement, en Normandie : l'ancien appartement de
 * ChatChoux et Choupisson (pas celui de Poulpette), désormais vide. Murs
 * blancs, canapé anthracite, meuble télé gris avec petite télé noire, table
 * blanche — décor donné explicitement par l'utilisateur. La note ESIGELEC
 * est posée sur la table (voir `Game.ts::talkToTable`).
 */
export class ApartmentInterior extends GameMap {
  readonly id = "appartement";
  readonly displayName = "Premier appartement";

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  /** Centre de la table blanche : tap pour lire la note. */
  readonly table = { x: 5.5 * TILE, y: 4.5 * TILE };

  constructor() {
    super(10, 7);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers le Premier appartement (Normandie)
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Canapé anthracite, contre le mur nord-ouest
    this.set(2, 2, Tile.Sofa);
    this.set(3, 2, Tile.Sofa);
    // Meuble télé gris, face au canapé
    this.set(7, 2, Tile.TvStand);
    // Table blanche, au centre
    this.set(5, 4, Tile.TableWhite);
  }
}
