import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { ROOM_SIZE } from "./HomeInterior";
import { MAP_NAME_AIRBNB } from "../text/dlr";

/**
 * Intérieur de l'AirBnb humide, à DLR : la location de chatChoux pendant son
 * stage. Une seule pièce, même taille que la maison de Poulpette au niveau 1
 * (comme le Premier appartement), au décor « humide » : sol détrempé, murs
 * moisis, flaques (dessinées par le jeu). Sur le bureau, l'ordinateur de
 * chatChoux : le **PC avec Minecraft**, objet unique légendaire (voir
 * `Game.ts::handleTap`, GAME_DESIGN.md sections 3 et 4). Accessible seulement
 * une fois la clé récupérée sur la table de pique-nique (voir
 * `Dlr.ts::unlockAirbnbHumide`).
 */
export class AirbnbHumideInterior extends GameMap {
  readonly id = "airbnbHumide";
  readonly displayName = MAP_NAME_AIRBNB;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Centre du bureau : tap pour prendre le PC avec Minecraft. */
  readonly deskPickup: { x: number; y: number };

  constructor() {
    const size = ROOM_SIZE[1]; // même taille que la maison de Poulpette au niveau 1
    super(size.w, size.h);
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
        this.set(x, y, border ? Tile.DampWall : Tile.DampFloor);
      }
    }
    // Sortie au centre du mur du bas, vers DLR
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Lit sans drap, contre le mur gauche
    this.set(1, 2, Tile.BareBed);
    this.set(2, 2, Tile.BareBed);
    // Bureau, contre le mur droit — le PC y est posé
    this.set(this.width - 3, 2, Tile.PcDesk);
  }
}
