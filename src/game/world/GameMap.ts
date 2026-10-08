import { SOLID_TILES, Tile, TILE } from "../constants";
import type { MapId } from "../save/SaveManager";

/** Position en unités monde. */
export interface Point {
  x: number;
  y: number;
}

/**
 * Liaison d'une tuile-portail vers une autre carte (cartes à plusieurs portes
 * du même type : la maison de la Moselle). Quand Poulpette marche sur la tuile
 * (`tx`, `ty`) — `Tile.Exit`, `Tile.DoorRoom` ou `Tile.DoorStairs` —, `Game.ts`
 * l'envoie sur la carte `to` au point `arrive`.
 */
export interface MapLink {
  tx: number;
  ty: number;
  to: MapId;
  arrive: Point;
}

/** Rectangle en unités monde (bornes incluses). */
export interface Rect {
  x0: number;
  y0: number;
  x1: number;
  y1: number;
}

/**
 * Carte en tuiles : socle commun à toutes les cartes du jeu.
 * Les sous-classes remplissent `tiles` dans `generate()` et déclarent
 * leurs points d'intérêt (apparition, ressources, transitions).
 */
export abstract class GameMap {
  readonly tiles: Tile[];

  /** Identifiant stable, utilisé par la sauvegarde. */
  abstract readonly id: string;
  /** Nom affiché à l'arrivée sur la carte. */
  abstract readonly displayName: string;

  /** Point d'apparition par défaut (première venue). */
  abstract readonly spawn: Point;
  /** Point de réveil après une défaite sur cette carte. */
  abstract readonly respawn: Point;
  /**
   * Zone d'embarquement du Bato, en unités monde — plus grande que la seule
   * tuile `Tile.Boat` (qui reste la vérité pour le rendu et le point de
   * portail) car la coque peinte déborde de sa tuile de chaque côté. Quand
   * elle est définie, `Game.checkPortals()` déclenche le portail dès que
   * Poulpette entre dans ce rectangle **et** se trouve sur une tuile
   * Ponton/Bato (jamais depuis une simple tuile de plage voisine qui
   * chevauche le rectangle).
   */
  readonly boatZone?: Rect;
  /** Liaisons des portes/sorties/escaliers vers d'autres cartes (voir `MapLink`) ; absent = logique propre à `Game.ts`. */
  readonly links?: ReadonlyArray<MapLink>;

  constructor(
    readonly width: number,
    readonly height: number
  ) {
    this.tiles = new Array<Tile>(width * height).fill(Tile.Water);
  }

  protected set(x: number, y: number, t: Tile): void {
    if (x < 0 || y < 0 || x >= this.width || y >= this.height) return;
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

  /**
   * Vrai si un cercle (position monde, rayon) touche autre chose que de
   * l'eau : un monstre aquatique (Méduse) s'en sert comme « collision » et ne
   * quitte ainsi jamais son plan d'eau. Aucune allocation.
   */
  leavesWater(x: number, y: number, radius: number): boolean {
    const minX = Math.floor((x - radius) / TILE);
    const maxX = Math.floor((x + radius) / TILE);
    const minY = Math.floor((y - radius) / TILE);
    const maxY = Math.floor((y + radius) / TILE);
    // Hors carte, `get()` renvoie de l'eau : sans ce garde-fou, une Méduse
    // poussée au bord sortirait du monde et deviendrait inatteignable.
    if (minX < 0 || minY < 0 || maxX >= this.width || maxY >= this.height) return true;
    for (let ty = minY; ty <= maxY; ty++) {
      for (let tx = minX; tx <= maxX; tx++) {
        if (this.get(tx, ty) === Tile.Water) continue;
        const nearestX = Math.max(tx * TILE, Math.min(x, (tx + 1) * TILE));
        const nearestY = Math.max(ty * TILE, Math.min(y, (ty + 1) * TILE));
        const ddx = x - nearestX;
        const ddy = y - nearestY;
        if (ddx * ddx + ddy * ddy < radius * radius) return true;
      }
    }
    return false;
  }

  /** Île elliptique générique : herbe au centre, sable sur les bords. */
  protected fillIsland(grassRatio = 0.62, sandRatio = 1, radiusFactor = 0.42): void {
    const cx = this.width / 2;
    const cy = this.height / 2;
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const dx = (x - cx) / (this.width * radiusFactor);
        const dy = (y - cy) / (this.height * radiusFactor);
        const d = dx * dx + dy * dy;
        if (d < grassRatio) this.set(x, y, Tile.Grass);
        else if (d < sandRatio) this.set(x, y, Tile.Sand);
      }
    }
  }

  /**
   * Adoucit la bordure de la carte : transforme en eau peu profonde
   * (praticable, ralentissante) l'eau profonde située à `distance` tuiles
   * ou moins de la terre. L'eau profonde restante, plus loin du rivage,
   * reste la vraie limite infranchissable de la carte. Ne touche que des
   * tuiles `Water` : les récifs (`Reef`) ne sont jamais réécrits et ne
   * comptent pas non plus comme « terre » pour ce calcul, donc ils gardent
   * leur eau profonde adjacente et restent une barrière solide. À appeler
   * en dernier dans `generate()`, une fois tous les autres éléments posés.
   */
  protected addShallowShoreline(distance = 2): void {
    const toShallow: Point[] = [];
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        if (this.get(x, y) !== Tile.Water) continue;
        let nearLand = false;
        for (let dy = -distance; dy <= distance && !nearLand; dy++) {
          for (let dx = -distance; dx <= distance && !nearLand; dx++) {
            if (dx * dx + dy * dy > distance * distance) continue;
            const t = this.get(x + dx, y + dy);
            if (t !== Tile.Water && t !== Tile.Reef) nearLand = true;
          }
        }
        if (nearLand) toShallow.push({ x, y });
      }
    }
    for (const p of toShallow) this.set(p.x, p.y, Tile.Shallow);
  }
}
