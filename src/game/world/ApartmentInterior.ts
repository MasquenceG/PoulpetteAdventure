import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { ROOM_SIZE } from "./HomeInterior";
import { MAP_NAME_APPARTEMENT } from "../text/normandie";

/**
 * Intérieur du Premier appartement, en Normandie : l'ancien appartement de
 * ChatChoux et Choupisson (pas celui de Poulpette), désormais vide. Même
 * taille que la maison de Poulpette au niveau 1 (demande utilisateur).
 * Murs blancs, canapé anthracite, meuble télé gris avec petite télé noire,
 * table blanche — décor donné explicitement par l'utilisateur. La note
 * ESIGELEC est posée sur la table (voir `Game.ts::handleTap`).
 */
export class ApartmentInterior extends GameMap {
  readonly id = "appartement";
  readonly displayName = MAP_NAME_APPARTEMENT;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  /** Centre de la table blanche : tap pour lire la note. */
  readonly table: { x: number; y: number };

  constructor() {
    const size = ROOM_SIZE[1]; // niveau 1 — Cabane, même taille que la maison de Poulpette
    super(size.w, size.h);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.table = { x: (doorX + 0.5) * TILE, y: 4.5 * TILE };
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
    // Meuble télé gris, face au canapé, mur nord-est
    this.set(this.width - 3, 2, Tile.TvStand);
    // Table blanche, au centre
    this.set(doorX, 4, Tile.TableWhite);
  }
}
