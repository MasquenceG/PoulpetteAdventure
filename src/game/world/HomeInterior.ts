import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { MAP_NAME_MAISON } from "../text/guilis";

/**
 * Taille de la pièce selon le niveau de la maison. Exporté : le Premier
 * appartement (Normandie) reprend explicitement la taille du niveau 1
 * (demande utilisateur), pour ne jamais dévier si cette table change.
 */
export const ROOM_SIZE = [
  { w: 14, h: 9 }, // (inutilisé : index 0)
  { w: 14, h: 9 }, // niveau 1 — Cabane
  { w: 18, h: 11 }, // niveau 2 — Maison douillette
  { w: 22, h: 12 } // niveau 3 — Maison de l'exploratrice
];

/**
 * Intérieur de la maison de Poulpette : lit (sieste), établi (améliorations).
 * La pièce s'agrandit à chaque niveau de maison.
 */
export class HomeInterior extends GameMap {
  readonly id = "maison";
  readonly displayName = MAP_NAME_MAISON;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  /** Centre du lit (tap pour une sieste : PV au max). */
  readonly bed: { x: number; y: number };
  /** Centre de l'établi (tap pour ouvrir le panneau Maison). */
  readonly workbench: { x: number; y: number };
  /**
   * Centre du cadre photo (tap : Poulpette et la photo de ChatChoux et
   * Choupisson). Position calée sur le cadre doré peint dans
   * `map_maison.png` — valide seulement au niveau 1 de la maison, seule
   * taille de pièce ayant un fond peint (l'amélioration est désactivée,
   * `houseLevel` reste toujours à 1 en pratique).
   */
  readonly photo = { x: 275, y: 16 };

  constructor(readonly houseLevel: number) {
    const size = ROOM_SIZE[Math.min(Math.max(houseLevel, 1), 3)];
    super(size.w, size.h);
    this.generate();
    // Arrivée juste au-dessus de la porte de sortie (mur du bas)
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.bed = { x: 2.5 * TILE, y: 2.5 * TILE };
    this.workbench = { x: (this.width - 4 + 0.5) * TILE, y: 2.5 * TILE };
  }

  private generate(): void {
    // Sol plein, puis mur périphérique
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.Wall : Tile.Floor);
      }
    }
    // Porte de sortie au centre du mur du bas
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Lit (2 tuiles) et établi (2 tuiles)
    this.set(2, 2, Tile.Bed);
    this.set(3, 2, Tile.Bed);
    this.set(this.width - 4, 2, Tile.Workbench);
    this.set(this.width - 3, 2, Tile.Workbench);

    // Tapis, dont la taille grandit avec la maison
    const rug = this.houseLevel >= 2 ? 3 : 2;
    const rx = Math.floor(this.width / 2) - 1;
    const ry = Math.floor(this.height / 2);
    for (let y = ry; y < ry + rug; y++) {
      for (let x = rx; x < rx + rug; x++) this.set(x, y, Tile.Rug);
    }
  }

  /** Fenêtres décoratives (dessinées par le jeu), selon le niveau. */
  get windows(): number {
    return this.houseLevel >= 3 ? 2 : this.houseLevel >= 2 ? 1 : 0;
  }
}
