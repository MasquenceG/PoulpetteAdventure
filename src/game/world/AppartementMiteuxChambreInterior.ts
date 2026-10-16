import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_APPARTEMENT_MITEUX_CHAMBRE } from "../text/luxembourg";

/**
 * Chambre de l'Appartement miteux, à Luxembourg-Ville : vide et minuscule
 * (plus petite que le reste de l'appartement, voir GAME_DESIGN.md section 6).
 * Un lit sans drap, un bureau. Sur le bureau, la note « Stage terminé ! »
 * écrite par Choupisson (voir `Game.ts::handleTap`) — la lire fait apparaître
 * Petit-Choupisson à Belval (`Game.ts::populateBelval`).
 */
export class AppartementMiteuxChambreInterior extends GameMap {
  readonly id = "appartementMiteuxChambre";
  readonly displayName = MAP_NAME_APPARTEMENT_MITEUX_CHAMBRE;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Centre du bureau : tap pour lire la note « Stage terminé ! ». */
  readonly deskPickup: { x: number; y: number };

  constructor() {
    super(10, 7);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.deskPickup = { x: (this.width - 3 + 0.5) * TILE, y: 2.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.Wall : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers l'entrée de l'appartement
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Lit sans drap, contre le mur gauche
    this.set(1, 2, Tile.BareBed);
    this.set(2, 2, Tile.BareBed);
    // Bureau, contre le mur droit — la note y est posée
    this.set(this.width - 3, 2, Tile.StudyDesk);
  }
}
