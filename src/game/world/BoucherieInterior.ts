import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { ROOM_SIZE } from "./HomeInterior";
import { MAP_NAME_BOUCHERIE } from "../text/normandie";

/**
 * Intérieur de la Boucherie de Yoann, en Normandie. Même taille que la
 * maison de Poulpette au niveau 1 (même principe que le Premier appartement).
 * L'étale (présentoir) barre toute la largeur de la pièce en horizontal :
 * l'arrière-boutique (côté nord, où se tient Yoann) n'est jamais accessible,
 * Poulpette lui parle par-dessus le comptoir, depuis l'entrée (côté sud).
 * Accessible seulement une fois le DST de math de ChatChoux récupéré (voir
 * `Normandie.ts::unlockBoucherie`, `Game.ts::checkPortals`).
 */
export class BoucherieInterior extends GameMap {
  readonly id = "boucherie";
  readonly displayName = MAP_NAME_BOUCHERIE;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  /** Position de Yoann, juste derrière l'étale (arrière-boutique, jamais accessible). */
  readonly yoannSpot: { x: number; y: number };
  /** Devant le comptoir, côté client : point d'approche accessible, en face de Yoann. */
  readonly counterFront: { x: number; y: number };

  constructor() {
    const size = ROOM_SIZE[1]; // niveau 1 — Cabane, même taille que la maison de Poulpette
    super(size.w, size.h);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.yoannSpot = { x: (doorX + 0.5) * TILE, y: 3.5 * TILE };
    this.counterFront = { x: (doorX + 0.5) * TILE, y: 5.5 * TILE };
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

    // Étale, en horizontal sur toute la largeur intérieure : sépare l'entrée
    // (bas, accessible) de l'arrière-boutique (haut, jamais accessible).
    for (let x = 1; x < this.width - 1; x++) this.set(x, 4, Tile.ButcherCounter);
  }
}
