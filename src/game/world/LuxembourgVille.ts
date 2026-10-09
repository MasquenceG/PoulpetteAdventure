import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import type { MonsterKindId } from "../entities/Monster";
import { BUILDING_NAME_APPARTEMENT_MITEUX, BUILDING_NAME_CLAUSEN, MAP_NAME_LUXEMBOURG } from "../text/luxembourg";

/** Ce que la porte d'un bâtiment fait quand Poulpette marche dessus. */
export type LuxembourgDoorKind = "clausen" | "appartementMiteux" | "closed";

/**
 * Tuile posée à la génération. Clausen est ouvert dès le début (pas de
 * verrou, voir GAME_DESIGN.md section 6) ; l'Appartement miteux reste
 * `Tile.DoorClosed` tant que la clé n'est pas récupérée (voir
 * `unlockAppartementMiteux`).
 */
const DOOR_TILE: Record<LuxembourgDoorKind, Tile> = {
  clausen: Tile.DoorClausen,
  appartementMiteux: Tile.DoorClosed,
  closed: Tile.DoorClosed
};

/**
 * Bâtiments accessibles, posés en dur (bornes de tuiles incluses). Voir
 * `Normandie.ts::BUILDINGS` pour le même principe. Les nombreux autres
 * bâtiments de la carte (voir `DECOR_BUILDINGS`) n'ont ni porte ni intérieur :
 * demande explicite de l'utilisateur (« beaucoup de bâtiments où Poulpette
 * ne peut pas aller »).
 */
const BUILDINGS: ReadonlyArray<{
  name: string;
  x0: number;
  y0: number;
  x1: number;
  y1: number;
  door: LuxembourgDoorKind;
  facade: Tile;
}> = [
  { name: BUILDING_NAME_CLAUSEN, x0: 24, y0: 6, x1: 29, y1: 9, door: "clausen", facade: Tile.House },
  { name: BUILDING_NAME_APPARTEMENT_MITEUX, x0: 44, y0: 23, x1: 49, y1: 26, door: "appartementMiteux", facade: Tile.HouseMiteux }
];

/** Bâtiments purement décoratifs : aucune porte, aucune étiquette (juste de la densité urbaine). */
const DECOR_BUILDINGS: ReadonlyArray<{ x0: number; y0: number; x1: number; y1: number }> = [
  { x0: 6, y0: 6, x1: 11, y1: 10 },
  { x0: 14, y0: 6, x1: 18, y1: 9 },
  { x0: 34, y0: 6, x1: 39, y1: 10 },
  { x0: 44, y0: 6, x1: 50, y1: 9 },
  { x0: 6, y0: 16, x1: 11, y1: 20 },
  { x0: 34, y0: 14, x1: 39, y1: 18 },
  { x0: 6, y0: 24, x1: 12, y1: 28 },
  { x0: 20, y0: 18, x1: 25, y1: 22 },
  { x0: 20, y0: 30, x1: 26, y1: 34 },
  { x0: 34, y0: 24, x1: 38, y1: 28 }
];

/**
 * Points d'apparition des monstres (coordonnées de tuiles, centre de tuile
 * ajouté par `Game.ts`). Chaque point est vérifié par
 * `scripts/smoke_monstres_luxembourg.mjs` : centre + cercle de patrouille de
 * 40 px sans tuile solide, et à 8 tuiles au moins de la Gare (bus), de Belval
 * et des portes de Clausen et de l'Appartement miteux (zones de quête).
 */
export const LUXEMBOURG_MONSTER_SPAWNS: ReadonlyArray<{ kind: MonsterKindId; tx: number; ty: number }> = [
  { kind: "pigeon", tx: 17, ty: 32 },
  { kind: "pigeon", tx: 19, ty: 37 },
  { kind: "pigeon", tx: 29, ty: 27 },
  { kind: "pigeon", tx: 32, ty: 37 },
  { kind: "renert", tx: 19, ty: 27 },
  { kind: "renert", tx: 34, ty: 33 },
  { kind: "renert", tx: 54, ty: 16 }
];

/**
 * Luxembourg-Ville — quatrième carte, aussi grande que Normandie (60×44).
 * Atteinte en bus depuis Normandie (voir `Normandie.ts::unlockBus`), et
 * depuis la carte du monde une fois débloquée. Ville dense et pavée, style
 * un peu haussmannien à la luxembourgeoise : beaucoup de bâtiments non
 * accessibles (`DECOR_BUILDINGS`), deux avec un vrai intérieur (Clausen,
 * l'Appartement miteux), et deux zones simples sans bâtiment ni porte —
 * la Gare centrale (arrivée/départ en bus, `busSpot`) et Belval (place où
 * apparaît Petit-Choupisson, `belvalSpot`) — voir GAME_DESIGN.md section 4.
 */
export class LuxembourgVille extends GameMap {
  readonly id = "luxembourg";
  readonly displayName = MAP_NAME_LUXEMBOURG;

  /** Gare centrale : point d'arrivée en bus, au sud-ouest de la carte. */
  readonly busSpot = { x: 11.5 * TILE, y: 38 * TILE };
  readonly spawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };
  readonly respawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };

  /** Belval : place au sud-est, où Petit-Choupisson apparaît (voir `Game.ts::populateBelval`). */
  readonly belvalSpot = { x: 51 * TILE, y: 37 * TILE };

  /**
   * Nom, étiquette (au-dessus du toit), porte (mur sud) et type de porte de
   * chaque bâtiment accessible — même principe que `Normandie.ts::buildings`.
   */
  readonly buildings: ReadonlyArray<{
    name: string;
    labelX: number;
    labelY: number;
    doorX: number;
    doorY: number;
    door: LuxembourgDoorKind;
    outsideSpawn: { x: number; y: number };
  }> = BUILDINGS.map((b) => {
    const doorCol = Math.floor((b.x0 + b.x1) / 2);
    const doorX = (doorCol + 0.5) * TILE;
    const doorY = (b.y1 + 0.5) * TILE;
    return {
      name: b.name,
      labelX: ((b.x0 + b.x1) / 2) * TILE,
      labelY: b.y0 * TILE,
      doorX,
      doorY,
      door: b.door,
      outsideSpawn: { x: doorX, y: doorY + TILE }
    };
  });

  /** Vrai une fois la clé de l'appartement récupérée : la porte devient un vrai portail. */
  private appartementMiteuxOpen = false;

  get appartementMiteuxUnlocked(): boolean {
    return this.appartementMiteuxOpen;
  }

  constructor() {
    super(60, 44);
    this.generate();
  }

  /**
   * Débloque la porte de l'Appartement miteux (`Game.ts` l'appelle dès que
   * `inventory.cle_appartement > 0`, au chargement comme au ramassage) : même
   * principe que `Normandie.ts::unlockBoucherie`.
   */
  unlockAppartementMiteux(): void {
    if (this.appartementMiteuxOpen) return;
    this.appartementMiteuxOpen = true;
    const b = BUILDINGS.find((x) => x.door === "appartementMiteux")!;
    this.set(Math.floor((b.x0 + b.x1) / 2), b.y1, Tile.DoorAppartementMiteux);
  }

  private generate(): void {
    // Pavé partout, puis façade continue en bordure (pas de hors-carte).
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) this.set(x, y, Tile.Pavement);
    }
    for (let x = 0; x < this.width; x++) {
      this.set(x, 0, Tile.House);
      this.set(x, this.height - 1, Tile.House);
    }
    for (let y = 0; y < this.height; y++) {
      this.set(0, y, Tile.House);
      this.set(this.width - 1, y, Tile.House);
    }

    // Bâtiments accessibles : Clausen et l'Appartement miteux, chacun avec une
    // porte au centre de son mur sud (Clausen ouverte dès le début).
    for (const b of BUILDINGS) {
      this.fillRect(b.x0, b.y0, b.x1, b.y1, b.facade);
      this.addDoor(b.x0, b.x1, b.y1, b.door);
    }

    // Bâtiments décoratifs : aucune porte, aucun intérieur — juste de la
    // densité urbaine (demande utilisateur, voir DECOR_BUILDINGS).
    for (const b of DECOR_BUILDINGS) this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.House);

    // Petits espaces verts urbains : pot de fleurs et arbres uniques,
    // quelques carrés d'herbe dispersés (contraste avec le pavé).
    for (const [gx, gy] of [
      [16, 24],
      [30, 30],
      [40, 34],
      [54, 12]
    ]) {
      for (let y = gy; y < gy + 3; y++) {
        for (let x = gx; x < gx + 3; x++) this.set(x, y, Tile.Grass);
      }
      this.set(gx + 1, gy + 1, Tile.Tree);
    }
    for (let i = 0; i < 24; i++) {
      const x = Math.floor((((i * 61) % 89) / 89) * this.width);
      const y = Math.floor((((i * 137) % 83) / 83) * this.height);
      if (this.get(x, y) === Tile.Pavement) this.set(x, y, Tile.Flower);
    }

    // Belval : ancienne zone industrielle rénovée, quelques blocs de béton
    // (tuile Rock réutilisée) autour de la place où Petit-Choupisson apparaît.
    this.set(48, 35, Tile.Rock);
    this.set(49, 39, Tile.Rock);
    this.set(54, 36, Tile.Tree);

    // Gare centrale : le bus est toujours là (zone de transport, pas de
    // verrou côté Luxembourg — le trajet retour est débloqué dès l'arrivée).
    this.set(11, 38, Tile.Bus);
  }

  /** Porte au centre du mur sud d'un bâtiment (bornes x incluses). */
  private addDoor(x0: number, x1: number, southY: number, door: LuxembourgDoorKind): void {
    this.set(Math.floor((x0 + x1) / 2), southY, DOOR_TILE[door]);
  }

  /** Remplit un rectangle de tuiles (bornes incluses). */
  private fillRect(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) this.set(x, y, t);
    }
  }
}
