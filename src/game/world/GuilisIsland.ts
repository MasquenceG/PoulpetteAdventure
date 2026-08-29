import { SOLID_TILES, Tile, TILE } from "../constants";

/**
 * L'île des Guilis — carte tutoriel puis hub du jeu.
 * Générée de façon déterministe (pas d'assets en pre-Alpha).
 */
export class GuilisIsland {
  readonly width = 40;
  readonly height = 24;
  readonly tiles: Tile[];

  /** Point d'apparition de Poulpette (en unités monde). */
  readonly spawn = { x: 20 * TILE, y: 14 * TILE };

  /** Point de réveil après une défaite : devant la maison. */
  readonly homeSpawn = { x: 18.5 * TILE, y: 9 * TILE };

  /** Touffes d'algues croquantes (positions fixes, repousse gérée par le jeu). */
  readonly algaeSpots: ReadonlyArray<{ x: number; y: number }> = [
    { x: 15.5 * TILE, y: 12.5 * TILE },
    { x: 23.5 * TILE, y: 10.5 * TILE },
    { x: 17.5 * TILE, y: 17.5 * TILE },
    { x: 26.5 * TILE, y: 13.5 * TILE },
    { x: 21.5 * TILE, y: 16.5 * TILE }
  ];

  constructor() {
    this.tiles = new Array<Tile>(this.width * this.height).fill(Tile.Water);
    this.generate();
  }

  private generate(): void {
    const cx = this.width / 2;
    const cy = this.height / 2;
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        // Île elliptique : eau -> sable -> herbe
        const dx = (x - cx) / (this.width * 0.42);
        const dy = (y - cy) / (this.height * 0.42);
        const d = dx * dx + dy * dy;
        if (d < 0.62) this.set(x, y, Tile.Grass);
        else if (d < 1) this.set(x, y, Tile.Sand);
      }
    }
    // Quelques fleurs déterministes sur l'herbe
    for (let i = 0; i < 40; i++) {
      const x = Math.floor(((i * 73) % 97) / 97 * this.width);
      const y = Math.floor(((i * 151) % 89) / 89 * this.height);
      if (this.get(x, y) === Tile.Grass) this.set(x, y, Tile.Flower);
    }
    // La maison de Poulpette (placeholder 3x2, future amélioration au hub)
    for (let y = 6; y < 8; y++) {
      for (let x = 17; x < 20; x++) this.set(x, y, Tile.House);
    }
    // Ponton vers le futur bateau (au sud)
    for (let y = 19; y < 23; y++) this.set(20, y, Tile.Pontoon);
    // Rochers : repaires des Piquotins
    this.set(11, 6, Tile.Rock);
    this.set(12, 6, Tile.Rock);
    this.set(29, 16, Tile.Rock);
    this.set(30, 17, Tile.Rock);
  }

  private set(x: number, y: number, t: Tile): void {
    this.tiles[y * this.width + x] = t;
  }

  get(x: number, y: number): Tile {
    if (x < 0 || y < 0 || x >= this.width || y >= this.height) return Tile.Water;
    return this.tiles[y * this.width + x];
  }

  /** Collision d'un cercle (position monde, rayon) avec les tuiles solides. */
  collides(x: number, y: number, radius: number): boolean {
    const minX = Math.floor((x - radius) / TILE);
    const maxX = Math.floor((x + radius) / TILE);
    const minY = Math.floor((y - radius) / TILE);
    const maxY = Math.floor((y + radius) / TILE);
    for (let ty = minY; ty <= maxY; ty++) {
      for (let tx = minX; tx <= maxX; tx++) {
        if (SOLID_TILES.has(this.get(tx, ty))) {
          // Test cercle / AABB de la tuile
          const nearestX = Math.max(tx * TILE, Math.min(x, (tx + 1) * TILE));
          const nearestY = Math.max(ty * TILE, Math.min(y, (ty + 1) * TILE));
          const ddx = x - nearestX;
          const ddy = y - nearestY;
          if (ddx * ddx + ddy * ddy < radius * radius) return true;
        }
      }
    }
    return false;
  }
}
