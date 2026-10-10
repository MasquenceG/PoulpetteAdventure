import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_DODO } from "../text/dodo";

/**
 * L'île du Dodo — deuxième carte, plus vaste. Lagune de haut-fonds
 * (ralentissants), barrière de récifs, et au nord-est le jardin de cassonade
 * de la Petite chouette qui chante.
 */
export class DodoIsland extends GameMap {
  readonly id = "dodo";
  readonly displayName = MAP_NAME_DODO;

  /** Arrivée sur le ponton, au sud-ouest. */
  readonly spawn = { x: 4.5 * TILE, y: 20.5 * TILE };
  readonly respawn = { x: 4.5 * TILE, y: 20.5 * TILE };

  /** Le Bato, pour rentrer chez les Guilis. */
  readonly boatSpot = { x: 4.5 * TILE, y: 23.5 * TILE };

  /**
   * Zone d'embarquement (unités monde), mesurée sur la carte peinte
   * (`map_dodo.png`, Aseprite) : même coque de Bato que sur les Guilis, même
   * débordement d'une quinzaine d'unités de chaque côté de sa tuile
   * `Tile.Boat` (4, 23). Voir `GameMap.boatZone`.
   */
  readonly boatZone = { x0: 110, y0: 734, x1: 178, y1: 768 };

  /** Plants de cassonade du jardin, à usage unique (ne repoussent pas). */
  readonly sugarSpots: ReadonlyArray<{ x: number; y: number }> = [
    { x: 27.5 * TILE, y: 5.5 * TILE },
    { x: 30.5 * TILE, y: 7.5 * TILE },
    // Repositionné : (32.5, 4.5) tombait sur de l'eau profonde (tuile solide),
    // rendant ce plant inatteignable — signalé par l'utilisateur en test.
    { x: 29.5 * TILE, y: 4.5 * TILE },
    { x: 28.5 * TILE, y: 9.5 * TILE },
    { x: 33.5 * TILE, y: 8.5 * TILE }
  ];

  constructor() {
    super(36, 26);
    this.generate();
  }

  private generate(): void {
    // Terre : sable en bordure, herbe au centre
    this.fillIsland(0.66, 1.02, 0.46);

    // Lagune centrale de haut-fonds (signature de la carte : on y est ralenti)
    for (let y = 10; y <= 19; y++) {
      for (let x = 12; x <= 24; x++) {
        // Bords arrondis pour éviter un rectangle trop net
        const edge = (x === 12 || x === 24) && (y === 10 || y === 19);
        if (!edge && this.get(x, y) !== Tile.Water) this.set(x, y, Tile.Shallow);
      }
    }

    // Barrière de récifs en diagonale, avec 3 passages de 2 tuiles
    const gaps = new Set([6, 7, 14, 15, 22, 23]);
    for (let i = 4; i < 30; i++) {
      const x = 6 + Math.floor(i * 0.9);
      const y = i - 1;
      if (gaps.has(i)) continue;
      if (this.get(x, y) !== Tile.Water) this.set(x, y, Tile.Reef);
    }

    // Plateau de mousse au nord-est : le jardin de la Petite chouette
    for (let y = 3; y <= 11; y++) {
      for (let x = 26; x <= 34; x++) {
        if (this.get(x, y) !== Tile.Water) this.set(x, y, Tile.Moss);
      }
    }

    // Ponton d'arrivée au sud-ouest, avec Le Bato au bout
    for (let y = 19; y <= 23; y++) this.set(4, y, Tile.Pontoon);
    this.set(4, 23, Tile.Boat);
    // Petite plage autour du ponton pour ne jamais arriver dans l'eau
    for (let y = 18; y <= 22; y++) {
      for (let x = 2; x <= 7; x++) {
        if (this.get(x, y) === Tile.Water) this.set(x, y, Tile.Sand);
      }
    }

    // Quelques rochers décoratifs (et abris à Crabes)
    this.set(10, 5, Tile.Rock);
    this.set(11, 5, Tile.Rock);
    this.set(20, 23, Tile.Rock);
    this.set(31, 18, Tile.Rock);

    // Arbres (seul le tronc bloque ; le houppier peint déborde au-dessus),
    // sur l'herbe dégagée, loin des Crabes, de la chouette et du jardin
    for (const [x, y] of [[7, 9], [6, 13], [8, 17], [17, 5], [24, 8], [27, 14], [29, 15], [14, 21], [21, 21]]) {
      this.set(x, y, Tile.Tree);
    }

    // Bordure de la carte : plage puis eau peu profonde avant l'eau profonde
    this.addShallowShoreline();
  }
}
