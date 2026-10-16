import { Tile, TILE } from "../constants";
import { GameMap, type MapLink } from "./GameMap";
import { MAP_NAME_BOULANGERIE } from "../text/audun";
import { BOULANGERIE_OUTSIDE, BOULANGERIE_ROOM } from "./Audun";

/**
 * Intérieur de la boulangerie « O PÉTRIN D'AUDUN », à Audun-le-Tiche (14×9,
 * comme les petits intérieurs) : comptoir, présentoir de tartes aux mirabelles,
 * four. La Boulangère se tient derrière le comptoir ; sa quête facultative
 * (3 mirabelles lâchées par les Guêpes) est gérée par `Game.ts::talkToBoulangere`.
 * Ouverte dès le début, hors histoire. La sortie renvoie sur le trottoir devant
 * la porte (`GameMap.links`, comme la maison de la Moselle).
 */
export class BoulangerieAudunInterior extends GameMap {
  readonly id = "boulangerieAudun";
  readonly displayName = MAP_NAME_BOULANGERIE;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Où se tient la Boulangère (derrière le comptoir). */
  readonly boulangereSpot: { x: number; y: number };
  /** Centre du comptoir, pour l'étiquette. */
  readonly counter: { x: number; y: number };
  /** Centre du présentoir de tartes (étagères du mur du haut), pour l'étiquette. */
  readonly display: { x: number; y: number };
  /** Centre du four (coin nord-est), pour l'étiquette. */
  readonly oven: { x: number; y: number };
  readonly links: ReadonlyArray<MapLink>;

  constructor() {
    super(BOULANGERIE_ROOM.width, BOULANGERIE_ROOM.height);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.boulangereSpot = { x: 6.5 * TILE, y: 2.5 * TILE };
    this.counter = { x: 5 * TILE, y: 3.5 * TILE };
    this.display = { x: 4 * TILE, y: 1.5 * TILE };
    this.oven = { x: 12 * TILE, y: 1.5 * TILE };
    this.links = [{ tx: doorX, ty: this.height - 1, to: "audun", arrive: { x: BOULANGERIE_OUTSIDE.x, y: BOULANGERIE_OUTSIDE.y } }];
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.WallWhite : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers la rue d'Audun-le-Tiche
    this.set(Math.floor(this.width / 2), this.height - 1, Tile.Exit);

    // Présentoir de tartes contre le mur du haut (4 tuiles)
    for (let x = 2; x <= 5; x++) this.set(x, 1, Tile.Shelf);
    // Four, coin nord-est (3 tuiles)
    for (let x = 10; x <= 12; x++) this.set(x, 1, Tile.KitchenUnit);
    // Comptoir : 8 tuiles ; la Boulangère est derrière (y 2), on lui parle de devant
    for (let x = 1; x <= 8; x++) this.set(x, 3, Tile.BarCounter);
    // Deux petites tables de dégustation côté rue
    for (const x of [3, 4, 9, 10]) this.set(x, 6, Tile.TableWhite);
  }
}
