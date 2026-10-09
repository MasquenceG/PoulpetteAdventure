import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { ROOM_SIZE } from "./HomeInterior";
import { MAP_NAME_DERNIER_APPARTEMENT } from "../text/audun";

/**
 * Intérieur du Dernier appartement, à Audun-le-Tiche : la pièce à l'étage,
 * même taille que le Premier appartement (14×9), vide, avec des cartons
 * empilés, une fenêtre sur la pluie (dessinée par le jeu) et le bureau du
 * **Propriétaire**. On y monte par l'escalier de l'entrée de l'immeuble
 * (`ImmeubleAudunInterior`) ; la sortie (mur du bas) redescend au pied de
 * l'escalier. Les boîtes aux lettres sont au rez-de-chaussée. Ouvert dès le début.
 */
export class DernierAppartementInterior extends GameMap {
  readonly id = "dernierAppartement";
  readonly displayName = MAP_NAME_DERNIER_APPARTEMENT;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Position du Propriétaire, derrière son bureau. */
  readonly proprietaireSpot: { x: number; y: number };
  /** Centre de la fenêtre sur la pluie (décor). */
  readonly window: { x: number; y: number };

  constructor() {
    const size = ROOM_SIZE[1];
    super(size.w, size.h);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.proprietaireSpot = { x: 6.5 * TILE, y: 2.5 * TILE };
    this.window = { x: 10 * TILE, y: 0.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas : l'escalier qui redescend vers le hall
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Bureau du Propriétaire (3 tuiles), le Propriétaire se tient derrière
    for (let x = 5; x <= 7; x++) this.set(x, 3, Tile.TeacherDesk);
    // Cartons empilés dans les coins
    this.set(1, 1, Tile.Cardboard);
    this.set(2, 1, Tile.Cardboard);
    this.set(1, 2, Tile.Cardboard);
    this.set(this.width - 2, 5, Tile.Cardboard);
    this.set(this.width - 2, 6, Tile.Cardboard);
  }
}
