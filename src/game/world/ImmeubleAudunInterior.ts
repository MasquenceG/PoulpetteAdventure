import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_HALL_IMMEUBLE } from "../text/audun";

/**
 * Entrée de l'immeuble du Dernier appartement, à Audun-le-Tiche (rez-de-chaussée,
 * 12×8) : on y arrive depuis la rue (sortie au centre du mur du bas). Sur le mur
 * du bas, à gauche de la sortie, une rangée de **boîtes aux lettres** (une seule
 * zone de tap, une seule boîte ouvrable, voir `Game.ts::handleTap`). Sur le mur
 * du haut, un **ascenseur en panne** (zone de tap : « Hors service ») et le pied
 * de l'**escalier** qui monte au Dernier appartement (`DernierAppartementInterior`),
 * même principe « en enfilade » que Hôtel → Chambre 44. Ouvert dès le début.
 */
export class ImmeubleAudunInterior extends GameMap {
  readonly id = "hallImmeuble";
  readonly displayName = MAP_NAME_HALL_IMMEUBLE;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Point de réapparition en redescendant de l'appartement (juste sous le pied de l'escalier). */
  readonly returnFromStairs: { x: number; y: number };
  /** Centre des boîtes aux lettres (2 tuiles, mur du bas à gauche de la sortie) : tap pour les ouvrir. */
  readonly mailboxes: { x: number; y: number };
  /** Centre de l'ascenseur en panne (2 tuiles, mur du haut) : tap pour lire le panneau. */
  readonly elevator: { x: number; y: number };
  /** Centre de la tuile de l'escalier (mur du haut). */
  readonly stairs: { x: number; y: number };

  constructor() {
    super(12, 8);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.mailboxes = { x: (doorX - 1) * TILE, y: (this.height - 0.5) * TILE };
    this.elevator = { x: 3 * TILE, y: 0.5 * TILE };
    this.stairs = { x: 9.5 * TILE, y: 0.5 * TILE };
    this.returnFromStairs = { x: 9.5 * TILE, y: 1.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers Audun-le-Tiche
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);
    // Boîtes aux lettres : mur du bas, juste à gauche de la sortie
    this.set(doorX - 2, this.height - 1, Tile.Mailboxes);
    this.set(doorX - 1, this.height - 1, Tile.Mailboxes);
    // Ascenseur en panne : mur du haut, à gauche
    this.set(2, 0, Tile.ElevatorDoor);
    this.set(3, 0, Tile.ElevatorDoor);
    // Pied de l'escalier vers le Dernier appartement : mur du haut, à droite
    this.set(9, 0, Tile.DoorStairs);
  }
}
