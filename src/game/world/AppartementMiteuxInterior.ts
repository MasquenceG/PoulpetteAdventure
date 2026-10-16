import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import { ROOM_SIZE } from "./HomeInterior";
import { MAP_NAME_APPARTEMENT_MITEUX } from "../text/luxembourg";

/**
 * Intérieur de l'Appartement miteux, à Luxembourg-Ville : entrée/cuisine,
 * même taille que la maison de Poulpette au niveau 1 (même principe que le
 * Premier appartement en Normandie). Une simple entrée avec cuisine, sans
 * salon — minuscule et sale (voir `Game.ts::handleTap`, tap sur la cuisine).
 * Une porte au mur nord mène à la chambre
 * (`AppartementMiteuxChambreInterior`). Accessible seulement une fois la clé
 * de l'appartement récupérée à Clausen (voir
 * `LuxembourgVille.ts::unlockAppartementMiteux`).
 */
export class AppartementMiteuxInterior extends GameMap {
  readonly id = "appartementMiteux";
  readonly displayName = MAP_NAME_APPARTEMENT_MITEUX;

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };
  /** Point de réapparition en revenant de la chambre (juste sous la porte du mur nord). */
  readonly returnFromChambre: { x: number; y: number };
  /** Centre du coin cuisine : tap pour le texte d'ambiance (minuscule et sale). */
  readonly kitchen: { x: number; y: number };

  constructor() {
    const size = ROOM_SIZE[1]; // même taille que la maison de Poulpette au niveau 1
    super(size.w, size.h);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
    this.returnFromChambre = { x: (doorX + 0.5) * TILE, y: 1.5 * TILE };
    this.kitchen = { x: 3 * TILE, y: 2.5 * TILE };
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
    // Porte au mur du haut, vers la chambre
    this.set(doorX, 0, Tile.DoorChambre);

    // Coin cuisine, minuscule et sale (2 tuiles)
    this.set(2, 2, Tile.DirtyKitchen);
    this.set(3, 2, Tile.DirtyKitchen);
  }
}
