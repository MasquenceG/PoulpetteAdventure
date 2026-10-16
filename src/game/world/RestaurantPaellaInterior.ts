import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_RESTAURANT_PAELLA } from "../text/soller";

/**
 * Intérieur du Restaurant de paëlla, à Port de Sóller : nappes à carreaux,
 * ardoise du jour, immense poêle à paëlla en cuisine ouverte. Une **paëlla de
 * poulet** (objet légendaire) sur une table, et la **Serveuse** : prendre la
 * paëlla déclenche le gag (voir `Game.ts::handleTap`/`talkToServeuse`).
 * Ouvert dès l'arrivée.
 */
export class RestaurantPaellaInterior extends GameMap {
  readonly id = "restaurantPaella";
  readonly displayName = MAP_NAME_RESTAURANT_PAELLA;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Position de la Serveuse, près de la table à la paëlla. */
  readonly serveuseSpot: { x: number; y: number };
  /** Centre de la table à la paëlla de poulet : tap pour la prendre. */
  readonly paellaTable: { x: number; y: number };
  /** Centre de l'immense poêle (cuisine ouverte), pour l'étiquette. */
  readonly pan: { x: number; y: number };
  /** Centre de l'ardoise du jour (décor). */
  readonly slate: { x: number; y: number };

  constructor() {
    super(16, 11);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.paellaTable = { x: 8.5 * TILE, y: 5.5 * TILE };
    this.serveuseSpot = { x: 10.5 * TILE, y: 5.5 * TILE };
    this.pan = { x: 12.5 * TILE, y: 2.5 * TILE };
    this.slate = { x: 3 * TILE, y: 0.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers Port de Sóller
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Cuisine ouverte : l'immense poêle à paëlla (3 tuiles), contre le mur du haut
    for (let x = 11; x <= 13; x++) this.set(x, 2, Tile.PaellaPan);
    // Tables à nappes à carreaux pour les clients
    this.set(2, 5, Tile.DinerTable);
    this.set(3, 5, Tile.DinerTable);
    this.set(2, 8, Tile.DinerTable);
    this.set(3, 8, Tile.DinerTable);
    this.set(12, 8, Tile.DinerTable);
    this.set(13, 8, Tile.DinerTable);
    // La table à la paëlla de poulet, au centre
    this.set(8, 5, Tile.PaellaTable);
  }
}
