import { Tile, TILE } from "../constants";
import { GameMap, type Point } from "./GameMap";

/**
 * Maison de ChatChoux et Choupisson (bornes de tuiles incluses). La porte
 * d'entrée est au centre du mur sud (convention `addDoor` des autres cartes) :
 * la case (50, 26). Partagée avec `MoselleInterieurs.ts` (sortie du salon).
 */
export const MOSELLE_HOUSE = { name: "Maison de ChatChoux et Choupisson", x0: 44, y0: 16, x1: 56, y1: 26 } as const;

/** Case de la porte d'entrée, au centre du mur sud de la maison. */
export const MOSELLE_DOOR = { tx: Math.floor((MOSELLE_HOUSE.x0 + MOSELLE_HOUSE.x1) / 2), ty: MOSELLE_HOUSE.y1 } as const;

/** Point où Poulpette ressort de la maison : juste devant la porte, sur la cour. */
export const MOSELLE_OUTSIDE_SPAWN: Point = { x: (MOSELLE_DOOR.tx + 0.5) * TILE, y: (MOSELLE_DOOR.ty + 1.5) * TILE };

/**
 * Les autres maisons : pur décor, inaccessibles, sans porte ni écriture (comme
 * à Luxembourg-Ville et à DLR). Alternent trois façades.
 */
const DECOR_HOUSES: ReadonlyArray<{ x0: number; y0: number; x1: number; y1: number }> = [
  { x0: 12, y0: 8, x1: 19, y1: 14 },
  { x0: 22, y0: 8, x1: 28, y1: 13 },
  { x0: 12, y0: 16, x1: 18, y1: 21 },
  { x0: 24, y0: 31, x1: 30, y1: 37 },
  { x0: 12, y0: 36, x1: 19, y1: 41 },
  { x0: 44, y0: 4, x1: 52, y1: 10 },
  { x0: 60, y0: 8, x1: 68, y1: 14 },
  { x0: 60, y0: 16, x1: 68, y1: 22 },
  { x0: 60, y0: 34, x1: 67, y1: 40 },
  { x0: 44, y0: 38, x1: 52, y1: 44 }
];
const DECOR_WALLS: ReadonlyArray<Tile> = [Tile.House, Tile.OchreWall, Tile.BrickWall];

/** Les deux voitures garées devant la maison (2 tuiles chacune) : décor non tapable. */
export const MOSELLE_CARS: ReadonlyArray<{ name: string; tile: Tile; tx: number; ty: number; w: number }> = [
  { name: "Renault Captur", tile: Tile.CarGrey, tx: 46, ty: 29, w: 2 },
  { name: "Peugeot 208", tile: Tile.CarAnthracite, tx: 53, ty: 29, w: 2 }
];

/** Case de l'arrêt de bus, au sud-ouest, au bord du chemin d'arrivée. */
const BUS_TILE = { x: 8, y: 42 };

/**
 * Est de la Moselle frontalière — huitième et dernière carte (72×52, la plus
 * grande du jeu). Un « jardin d'Éden » : herbe, fleurs, arbres fruitiers, une
 * rivière peu profonde qui traverse la carte du nord au sud (ralentit Poulpette
 * sans jamais la bloquer, comme les haut-fonds du Dodo), de magnifiques maisons
 * décoratives, et la maison de ChatChoux et Choupisson vers l'est, avec ses deux
 * voitures devant. Aucun monstre, aucun objet. Poulpette arrive à l'ouest, sur
 * un chemin (case (6, 26)). L'arrêt de bus (case (8, 42)) n'existe qu'une fois
 * la fin vue (`unlockBus`, comme `Normandie.ts`). Rendu par tuiles
 * (placeholders) tant que `map_moselle.png` n'est pas livré.
 */
export class Moselle extends GameMap {
  readonly id = "moselle";
  readonly displayName = "Est de la Moselle frontalière";

  /** Arrivée par le fondu de Bébé-Poulpette : sur le chemin, à l'ouest. */
  readonly spawn: Point = { x: 6.5 * TILE, y: 26.5 * TILE };
  readonly respawn: Point = { x: 6.5 * TILE, y: 26.5 * TILE };

  /** Arrêt de bus : point d'arrivée en bus, au pied de la case `Tile.Bus` (jamais rejoué la quête). */
  readonly busSpot: Point = { x: (BUS_TILE.x + 0.5) * TILE, y: (BUS_TILE.y + 0.5) * TILE };

  /** Maison accessible : nom, étiquette (au-dessus du toit) et porte (mur sud). */
  readonly house = {
    name: MOSELLE_HOUSE.name,
    labelX: ((MOSELLE_HOUSE.x0 + MOSELLE_HOUSE.x1 + 1) / 2) * TILE,
    labelY: MOSELLE_HOUSE.y0 * TILE,
    doorX: (MOSELLE_DOOR.tx + 0.5) * TILE,
    doorY: (MOSELLE_DOOR.ty + 0.5) * TILE,
    outsideSpawn: MOSELLE_OUTSIDE_SPAWN
  };

  /** Troncs des arbres fruitiers (centre de tuile) : le houppier et les fruits sont dessinés par `Game.ts`. */
  readonly trees: Point[] = [];

  /** Vrai une fois la fin vue : l'arrêt de bus est posé. */
  private busOpen = false;

  get busUnlocked(): boolean {
    return this.busOpen;
  }

  constructor() {
    super(72, 52);
    this.generate();
  }

  /**
   * Fait apparaître l'arrêt de bus (`Game.ts` l'appelle au constructeur pour une
   * sauvegarde qui a déjà vu la fin, et à la fin de la scène du salon) : pose
   * `Tile.Bus` sur la case (8, 42), jusque-là simple chemin. Marcher dessus ouvre
   * la carte du monde (comme `Tile.Boat`), d'où Poulpette peut repartir.
   */
  unlockBus(): void {
    if (this.busOpen) return;
    this.busOpen = true;
    this.set(BUS_TILE.x, BUS_TILE.y, Tile.Bus);
  }

  private generate(): void {
    // Herbe partout, haie de bordure (aucune eau profonde sur cette carte)
    this.fillRect(0, 0, this.width - 1, this.height - 1, Tile.Grass);

    // Rivière peu profonde, du nord au sud, qui serpente autour de x = 35.
    // Praticable partout (ralentit, ne bloque jamais) : le chemin de la maison
    // la traverse à gué.
    for (let y = 1; y < this.height - 1; y++) {
      const cx = 35 + Math.round(3 * Math.sin(y / 5.5));
      this.fillRect(cx - 2, y, cx + 1, y, Tile.Shallow);
    }

    // Chemin d'arrivée (ouest -> maison) et cour devant la maison : posés sur l'herbe
    // seulement, la rivière reste continue et le chemin la traverse à gué.
    this.fillGrass(2, 26, 43, 27, Tile.DirtPath);
    this.fillGrass(43, 27, 57, 30, Tile.DirtPath);
    // Sentier vers l'arrêt de bus, au sud-ouest
    this.fillGrass(7, 28, 8, BUS_TILE.y, Tile.DirtPath);

    // Maison de ChatChoux et Choupisson : façade crème, porte au centre du mur sud
    const h = MOSELLE_HOUSE;
    this.fillRect(h.x0, h.y0, h.x1, h.y1, Tile.HouseMoselle);
    this.set(MOSELLE_DOOR.tx, MOSELLE_DOOR.ty, Tile.DoorMoselle);

    // Voitures garées devant la maison (solides, de part et d'autre de l'allée de la porte)
    for (const car of MOSELLE_CARS) this.fillRect(car.tx, car.ty, car.tx + car.w - 1, car.ty, car.tile);

    // Magnifiques maisons décoratives : aucune porte, aucune écriture
    DECOR_HOUSES.forEach((b, i) => this.fillRect(b.x0, b.y0, b.x1, b.y1, DECOR_WALLS[i % DECOR_WALLS.length]));

    // Haie de bordure (la rivière la traverse sous la haie : jamais un obstacle au chemin)
    for (let x = 0; x < this.width; x++) {
      this.set(x, 0, Tile.Hedge);
      this.set(x, this.height - 1, Tile.Hedge);
    }
    for (let y = 0; y < this.height; y++) {
      this.set(0, y, Tile.Hedge);
      this.set(this.width - 1, y, Tile.Hedge);
    }

    // Fleurs déterministes sur l'herbe
    for (let i = 0; i < 260; i++) {
      const x = 1 + ((i * 73) % 70);
      const y = 1 + ((i * 151) % 50);
      if (this.get(x, y) === Tile.Grass) this.set(x, y, Tile.Flower);
    }

    // Arbres fruitiers : un tronc isolé sur l'herbe dégagée (les huit voisines
    // sont praticables), donc jamais de poche fermée ni de passage coupé. Le
    // chemin, la cour, la rive et l'arrivée gardent une marge.
    for (let i = 0; i < 400 && this.trees.length < 70; i++) {
      const x = 2 + ((i * 53 + 7) % 68);
      const y = 2 + ((i * 97 + 11) % 48);
      if (!this.isTreeSpot(x, y)) continue;
      this.set(x, y, Tile.Tree);
      this.trees.push({ x: (x + 0.5) * TILE, y: (y + 0.5) * TILE });
    }
  }

  /** Case d'herbe ou de fleur, dont les huit voisines ne sont ni solides ni un portail, hors des marges du chemin. */
  private isTreeSpot(x: number, y: number): boolean {
    const t = this.get(x, y);
    if (t !== Tile.Grass && t !== Tile.Flower) return false;
    for (let dy = -2; dy <= 2; dy++) {
      for (let dx = -2; dx <= 2; dx++) {
        const n = this.get(x + dx, y + dy);
        if (n === Tile.DirtPath || n === Tile.Tree || n === Tile.Bus || n === Tile.DoorMoselle) return false;
        // Les huit voisines immédiates ne doivent pas être solides (maisons, haie, voitures, rive en eau : aucune)
        if (Math.abs(dx) <= 1 && Math.abs(dy) <= 1 && (dx !== 0 || dy !== 0) && n !== Tile.Grass && n !== Tile.Flower && n !== Tile.Shallow) return false;
      }
    }
    return true;
  }

  /** Remplit de 	 les seules cases d'herbe d'un rectangle (bornes incluses) : l'eau n'est jamais recouverte. */
  private fillGrass(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) if (this.get(x, y) === Tile.Grass) this.set(x, y, t);
    }
  }

  /** Remplit un rectangle de tuiles (bornes incluses). */
  private fillRect(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) this.set(x, y, t);
    }
  }
}
