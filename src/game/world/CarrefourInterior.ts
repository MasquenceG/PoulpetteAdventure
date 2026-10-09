import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_CARREFOUR } from "../text/audun";

/**
 * Intérieur du Carrefour (le magasin), à Audun-le-Tiche : rayons, caddies
 * (dessinés par le jeu), caisse sans caissier. Au rayon jardinerie (coin
 * nord-est), le **Plant de tomate cerise** se prend d'un tap, une seule fois
 * (objet légendaire, voir `Game.ts::handleTap`). Ouvert dès le début, hors quête.
 */
export class CarrefourInterior extends GameMap {
  readonly id = "carrefour";
  readonly displayName = MAP_NAME_CARREFOUR;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Centre du rayon jardinerie (2 tuiles) : tap pour prendre le Plant de tomate cerise. */
  readonly garden: { x: number; y: number };
  /** Centre de la caisse (sans caissier), pour l'étiquette. */
  readonly checkout: { x: number; y: number };

  constructor() {
    super(18, 12);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.garden = { x: (this.width - 3) * TILE, y: 1.5 * TILE };
    this.checkout = { x: 4.5 * TILE, y: (this.height - 3 + 0.5) * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.Concrete);
      }
    }
    // Sortie au centre du mur du bas, vers Audun-le-Tiche
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Deux rangées de rayons, avec des allées
    for (let x = 3; x <= 8; x++) {
      this.set(x, 3, Tile.Shelf);
      this.set(x, 5, Tile.Shelf);
    }
    for (let x = 10; x <= 13; x++) {
      this.set(x, 3, Tile.Shelf);
      this.set(x, 5, Tile.Shelf);
    }
    // Caisse sans caissier, près de la sortie (3 tuiles)
    for (let x = 3; x <= 5; x++) this.set(x, this.height - 3, Tile.BarCounter);
    // Rayon jardinerie, coin nord-est (2 tuiles)
    this.set(this.width - 4, 1, Tile.GardenRack);
    this.set(this.width - 3, 1, Tile.GardenRack);
  }
}
