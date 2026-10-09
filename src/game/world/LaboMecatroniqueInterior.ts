import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_LABO } from "../text/dlr";

/** Élément tapable du labo : texte d'ambiance seulement (voir `Game.ts::handleTap`). */
export type LaboPropId = "vitrine" | "cafetiere" | "tableau" | "imprimante";

/**
 * Intérieur du Laboratoire mécatronique, à DLR : même taille que le Rotomagus
 * (20×13). Sol de béton lisse avec des bandes jaunes de sécurité, un grand
 * bras robotique au milieu (2×2 tuiles, solide), une imprimante 3D, un
 * tableau blanc plein de formules et de petits dessins de robots, une vitrine
 * où traîne un Kehrbot démonté, une cafetière allemande. **Christof** se tient
 * près du bras robotique (`Game.ts::populateLabo`/`talkToChristof`, voir
 * GAME_DESIGN.md section 6). Ouvert dès le début.
 */
export class LaboMecatroniqueInterior extends GameMap {
  readonly id = "laboMecatronique";
  readonly displayName = MAP_NAME_LABO;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  /** Position de Christof, à droite du bras robotique. */
  readonly christofSpot: { x: number; y: number };
  /** Centre du bras robotique (2×2), pour l'étiquette du placeholder. */
  readonly robotArm: { x: number; y: number };
  /** Éléments tapables : centre de chacun (les deux tuiles de la vitrine, du tableau, de l'imprimante comptent pour un). */
  readonly props: ReadonlyArray<{ id: LaboPropId; x: number; y: number }>;

  constructor() {
    super(20, 13);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.christofSpot = { x: 12.5 * TILE, y: 6.5 * TILE };
    this.robotArm = { x: 10 * TILE, y: 6 * TILE };
    this.props = [
      { id: "tableau", x: 5 * TILE, y: 1.5 * TILE }, // tuiles 3 à 6
      { id: "vitrine", x: 14 * TILE, y: 1.5 * TILE }, // tuiles 13 et 14
      { id: "imprimante", x: 18 * TILE, y: 1.5 * TILE }, // tuiles 17 et 18
      { id: "cafetiere", x: 1.5 * TILE, y: 9.5 * TILE }
    ];
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.ConcreteWall : Tile.Concrete);
      }
    }
    // Sortie au centre du mur du bas, vers DLR
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Bandes jaunes de sécurité : un cadre autour du bras robotique et une
    // allée de la sortie jusqu'au cadre (non solides, purement visuelles)
    for (let x = 7; x <= 12; x++) {
      this.set(x, 3, Tile.SafetyStripe);
      this.set(x, 8, Tile.SafetyStripe);
    }
    for (let y = 3; y <= 8; y++) {
      this.set(7, y, Tile.SafetyStripe);
      this.set(12, y, Tile.SafetyStripe);
    }
    for (let y = 9; y <= this.height - 2; y++) this.set(doorX, y, Tile.SafetyStripe);

    // Grand bras robotique, au milieu (2×2)
    for (let y = 5; y <= 6; y++) {
      for (let x = 9; x <= 10; x++) this.set(x, y, Tile.RobotArm);
    }

    // Contre le mur du haut : tableau blanc, vitrine (Kehrbot démonté), imprimante 3D
    for (let x = 3; x <= 6; x++) this.set(x, 1, Tile.Whiteboard);
    this.set(13, 1, Tile.DisplayCase);
    this.set(14, 1, Tile.DisplayCase);
    this.set(17, 1, Tile.Printer3D);
    this.set(18, 1, Tile.Printer3D);

    // Cafetière allemande, contre le mur de gauche
    this.set(1, 9, Tile.CoffeeMaker);
  }
}
