import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_CLAUSEN } from "../text/luxembourg";

/**
 * Intérieur de Clausen, à Luxembourg-Ville : un bar moderne, ouvert dès le
 * début (pas de verrou, voir `LuxembourgVille.ts`). Un alambic en cuivre
 * trône au milieu de la salle ; le comptoir barre le fond, avec **Charel**
 * derrière (arrière-comptoir jamais accessible, même principe que Yoann
 * derrière l'étale de sa Boucherie). Sur une table au fond, Poulpette trouve
 * la veste de Choupisson et la clé de l'Appartement miteux (voir
 * `Game.ts::populateClausenBar`/`talkToCharel`, GAME_DESIGN.md section 6).
 */
export class ClausenBarInterior extends GameMap {
  readonly id = "clausenBar";
  readonly displayName = MAP_NAME_CLAUSEN;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  /** Position de Charel, juste derrière le comptoir (arrière-comptoir, jamais accessible). */
  readonly charelSpot: { x: number; y: number };
  /** Devant le comptoir, côté client : point d'approche accessible, en face de Charel. */
  readonly counterFront: { x: number; y: number };
  /** Centre de la table du fond : tap pour trouver la clé de l'appartement. */
  readonly keyTable: { x: number; y: number };
  /** Centre de l'alambic en cuivre : tap pour le texte d'ambiance. */
  readonly still: { x: number; y: number };

  constructor() {
    super(16, 11);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    // Juste derrière le comptoir (comme Yoann derrière l'étale de sa
    // Boucherie) : assez proche de `counterFront` pour rester à portée de
    // parole (`Game.ts::handleTap`, distance < TILE * 2.5).
    this.charelSpot = { x: (doorX + 0.5) * TILE, y: 4.5 * TILE };
    this.counterFront = { x: (doorX + 0.5) * TILE, y: 6.5 * TILE };
    this.keyTable = { x: 3.5 * TILE, y: 9.5 * TILE };
    this.still = { x: (doorX + 0.5) * TILE, y: 8.5 * TILE };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.Wall : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers Luxembourg-Ville
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Comptoir, en horizontal sur toute la largeur intérieure : sépare
    // l'arrière-comptoir (haut, jamais accessible) de la salle (bas).
    for (let x = 1; x < this.width - 1; x++) this.set(x, 5, Tile.BarCounter);

    // Alambic en cuivre, au milieu de la salle
    this.set(doorX, 8, Tile.CopperStill);

    // Table du fond, dans un coin de la salle : la clé y est trouvée
    this.set(3, 9, Tile.BackTable);

    // Quelques tabourets devant le comptoir
    this.set(doorX - 2, 6, Tile.Chair);
    this.set(doorX + 2, 6, Tile.Chair);
  }
}
