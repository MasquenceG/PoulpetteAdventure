import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";

/**
 * Intérieur d'ESIGELEC : la salle « Devoir surveillé », où se déroulent les
 * contrôles (voir GAME_DESIGN.md, section 4). Encore une salle vide pour
 * l'instant : ni Geoffrey ni le DST de math ne sont posés ici — l'utilisateur
 * précisera leur fonction dans une prochaine session, comme prévu.
 */
export class DevoirSurveilleInterior extends GameMap {
  readonly id = "devoirSurveille";
  readonly displayName = "Devoir surveillé";

  readonly spawn: { x: number; y: number };
  readonly respawn: { x: number; y: number };

  constructor() {
    super(12, 9);
    this.generate();
    const doorX = Math.floor(this.width / 2);
    this.spawn = { x: (doorX + 0.5) * TILE, y: (this.height - 2 + 0.5) * TILE };
    this.respawn = { ...this.spawn };
  }

  private generate(): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? Tile.Wall : Tile.Floor);
      }
    }
    // Sortie au centre du mur du bas, vers ESIGELEC (Normandie)
    const doorX = Math.floor(this.width / 2);
    this.set(doorX, this.height - 1, Tile.Exit);

    // Bureau du prof, à l'avant de la salle (loin de l'entrée)
    this.set(doorX, 2, Tile.TeacherDesk);

    // Pupitres d'élèves, en deux rangées avec une allée centrale
    for (const y of [4, 6]) {
      for (const x of [3, 5, 7, 9]) this.set(x, y, Tile.Desk);
    }
  }
}
