import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";

/**
 * L'île des Guilis — carte tutoriel puis hub du jeu.
 * Générée de façon déterministe (pas d'assets en pre-Alpha).
 */
export class GuilisIsland extends GameMap {
  readonly id = "guilis";
  readonly displayName = "Île des Guilis";

  /** Point d'apparition de Poulpette (en unités monde). */
  readonly spawn = { x: 20 * TILE, y: 14 * TILE };

  /** Point de réveil après une défaite : devant la maison. */
  readonly respawn = { x: 18.5 * TILE, y: 9 * TILE };

  /** Devant la porte de la maison (retour depuis l'intérieur). */
  readonly doorSpawn = { x: 18.5 * TILE, y: 8.7 * TILE };

  /** Bout du ponton : embarquement sur La Coquillette. */
  readonly boatSpot = { x: 20.5 * TILE, y: 22 * TILE };

  /** Bancs d'huîtres : coquillages, parfois une perle (repousse 180 s). */
  readonly oysterSpots: ReadonlyArray<{ x: number; y: number }> = [
    { x: 7.5 * TILE, y: 15.5 * TILE },
    { x: 32.5 * TILE, y: 10.5 * TILE },
    { x: 14.5 * TILE, y: 20.5 * TILE },
    { x: 27.5 * TILE, y: 6.5 * TILE }
  ];

  /** Touffes d'algues croquantes (positions fixes, repousse gérée par le jeu). */
  readonly algaeSpots: ReadonlyArray<{ x: number; y: number }> = [
    { x: 15.5 * TILE, y: 12.5 * TILE },
    { x: 23.5 * TILE, y: 10.5 * TILE },
    { x: 17.5 * TILE, y: 17.5 * TILE },
    { x: 26.5 * TILE, y: 13.5 * TILE },
    { x: 21.5 * TILE, y: 16.5 * TILE }
  ];

  constructor() {
    super(40, 24);
    this.generate();
  }

  private generate(): void {
    this.fillIsland();
    // Quelques fleurs déterministes sur l'herbe
    for (let i = 0; i < 40; i++) {
      const x = Math.floor(((i * 73) % 97) / 97 * this.width);
      const y = Math.floor(((i * 151) % 89) / 89 * this.height);
      if (this.get(x, y) === Tile.Grass) this.set(x, y, Tile.Flower);
    }
    // La maison de Poulpette (3x2) avec sa porte au centre du mur sud
    for (let y = 6; y < 8; y++) {
      for (let x = 17; x < 20; x++) this.set(x, y, Tile.House);
    }
    this.set(18, 7, Tile.Door);
    // Ponton et La Coquillette (au sud)
    for (let y = 19; y < 23; y++) this.set(20, y, Tile.Pontoon);
    this.set(20, 23, Tile.Boat);
    // Rochers : repaires des Piquotins
    this.set(11, 6, Tile.Rock);
    this.set(12, 6, Tile.Rock);
    this.set(29, 16, Tile.Rock);
    this.set(30, 17, Tile.Rock);

    // Bordure de la carte : plage puis eau peu profonde avant l'eau profonde
    this.addShallowShoreline();
  }

}
