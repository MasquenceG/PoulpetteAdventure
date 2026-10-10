import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_HOTEL_SOLLER } from "../text/soller";

/**
 * Hall de l'Hôtel 5 étoiles, à Port de Sóller : entrée très belle, marbre,
 * réception vide (pas de réceptionniste), canapé, bar. Sur le mur du haut,
 * plusieurs portes de chambres (décor, fermées) et **une seule** qui s'ouvre,
 * au centre, vers la chambre 44 (`Chambre44Interior`) : même principe
 * « en enfilade » que l'Appartement miteux. Ouvert dès l'arrivée.
 */
export class HotelSollerInterior extends GameMap {
  readonly id = "hotelSoller";
  readonly displayName = MAP_NAME_HOTEL_SOLLER;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Point de réapparition en revenant de la chambre 44 (juste sous la porte du mur du haut). */
  readonly returnFromChambre: { x: number; y: number };
  /** Centre de la réception vide, pour l'étiquette. */
  readonly reception: { x: number; y: number };
  /** Centre du bar, pour l'étiquette. */
  readonly bar: { x: number; y: number };

  constructor() {
    super(16, 11);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.returnFromChambre = { x: (doorX + 0.5) * TILE, y: 1.5 * TILE };
    this.reception = { x: 4.5 * TILE, y: 3.5 * TILE };
    this.bar = { x: 12.5 * TILE, y: 6.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.MarbleFloor);
      }
    }
    // Sortie au centre du mur du bas, vers Port de Sóller
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);
    // Mur du haut : l'unique porte qui s'ouvre (chambre 44), entourée de portes décoratives
    this.set(doorX, 0, Tile.DoorChambre44);
    for (const x of [3, 5, 11, 13]) this.set(x, 0, Tile.DoorClosed);

    // Réception vide (3 tuiles), côté gauche
    for (let x = 3; x <= 5; x++) this.set(x, 3, Tile.BarCounter);
    // Canapé et table basse, côté gauche en bas
    this.set(2, 7, Tile.Sofa);
    this.set(3, 7, Tile.Sofa);
    this.set(2, 8, Tile.LoungeTable);
    // Bar, côté droit (2 tuiles de comptoir)
    this.set(12, 6, Tile.BarCounter);
    this.set(13, 6, Tile.BarCounter);
    // Tapis d'honneur au centre
    for (let y = 3; y <= 8; y++) this.set(doorX, y, Tile.Rug);
  }
}
