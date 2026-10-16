import { Tile, TILE } from "../constants";
import { GameMap, type MapLink } from "./GameMap";
import type { MonsterKindId } from "../entities/Monster";
import { BUILDING_NAME_BOULANGERIE, BUILDING_NAME_CARREFOUR, BUILDING_NAME_DERNIER_APPARTEMENT, MAP_NAME_AUDUN } from "../text/audun";

/** Ce que la porte d'un bâtiment fait quand Poulpette marche dessus. */
export type AudunDoorKind = "dernierAppartement" | "carrefour" | "boulangerie";

/**
 * Bâtiments accessibles, posés en dur (bornes de tuiles incluses). Même
 * principe que `Dlr.ts::BUILDINGS` : porte au centre du mur sud, ouverte dès
 * le début (aucun verrou). Les autres bâtiments (`DECOR_BUILDINGS`) n'ont ni
 * porte ni écriture.
 */
const BUILDINGS: ReadonlyArray<{
  name: string;
  x0: number;
  y0: number;
  x1: number;
  y1: number;
  door: AudunDoorKind;
}> = [
  { name: BUILDING_NAME_DERNIER_APPARTEMENT, x0: 20, y0: 12, x1: 28, y1: 17, door: "dernierAppartement" },
  { name: BUILDING_NAME_CARREFOUR, x0: 36, y0: 5, x1: 45, y1: 10, door: "carrefour" },
  // Boulangerie (facultative) : ancienne maison décorative (40,14)-(45,18). Sa porte est
  // une `Tile.DoorRoom` dont la destination est lue dans `links` (voir plus bas) ; la
  // carte peinte montre la porte et l'enseigne (assets-src/cartes/audun/audun.lua).
  { name: BUILDING_NAME_BOULANGERIE, x0: 40, y0: 14, x1: 45, y1: 18, door: "boulangerie" }
];

/** Tuile-portail de chaque type de porte. */
const DOOR_TILES: Record<AudunDoorKind, Tile> = {
  dernierAppartement: Tile.DoorDernierApp,
  carrefour: Tile.DoorCarrefour,
  boulangerie: Tile.DoorRoom
};

/** Taille (tuiles) de la pièce de la boulangerie, et point où Poulpette y arrive (une tuile au-dessus de la sortie). */
export const BOULANGERIE_ROOM = { width: 14, height: 9 } as const;
export const BOULANGERIE_ARRIVE = {
  x: (Math.floor(BOULANGERIE_ROOM.width / 2) + 0.5) * TILE,
  y: (BOULANGERIE_ROOM.height - 2 + 0.5) * TILE
} as const;

/** Bâtiments purement décoratifs : brique, aucune porte, aucune écriture. */
const DECOR_BUILDINGS: ReadonlyArray<{ x0: number; y0: number; x1: number; y1: number }> = [
  { x0: 4, y0: 16, x1: 10, y1: 19 },
  { x0: 13, y0: 16, x1: 17, y1: 19 },
  { x0: 31, y0: 15, x1: 36, y1: 19 },
  { x0: 20, y0: 24, x1: 27, y1: 28 },
  { x0: 31, y0: 25, x1: 38, y1: 28 },
  { x0: 20, y0: 31, x1: 27, y1: 34 },
  { x0: 33, y0: 31, x1: 38, y1: 34 }
];

/** Pied de la porte de la boulangerie, côté rue : où Poulpette réapparaît en sortant (une tuile sous la porte). */
const BOULANGERIE_BUILDING = BUILDINGS.find((b) => b.door === "boulangerie")!;
export const BOULANGERIE_OUTSIDE = {
  x: (Math.floor((BOULANGERIE_BUILDING.x0 + BOULANGERIE_BUILDING.x1) / 2) + 0.5) * TILE,
  y: (BOULANGERIE_BUILDING.y1 + 1.5) * TILE
} as const;

/** Mirabelliers du verger (tuiles) : seul le tronc est solide. */
const MIRABELLIERS: ReadonlyArray<readonly [number, number]> = [
  [4, 4],
  [9, 4],
  [4, 9],
  [9, 9],
  [12, 8],
  [12, 12],
  [2, 12]
];

/**
 * Points d'apparition des monstres (coordonnées de tuiles, centre de tuile
 * ajouté par `Game.ts`). **Ne jamais réordonner ni insérer au milieu** : les
 * morts sont sauvées sous `audun:<indice>` ; ajouter seulement à la fin.
 * Chaque point est vérifié par `scripts/smoke_audun_soller.mjs` (centre et
 * cercle de patrouille sans tuile solide, à 8 tuiles au moins des deux
 * portes et du bus).
 */
export const AUDUN_MONSTER_SPAWNS: ReadonlyArray<{ kind: MonsterKindId; tx: number; ty: number }> = [
  // Guêpes de mirabelle : autour des mirabelliers du verger (nord-ouest)
  { kind: "guepe_mirabelle", tx: 6, ty: 6 },
  { kind: "guepe_mirabelle", tx: 11, ty: 5 },
  { kind: "guepe_mirabelle", tx: 6, ty: 11 },
  { kind: "guepe_mirabelle", tx: 10, ty: 11 },
  // Droguées : rues et placettes (terre rouge à l'ouest, pavé entre les maisons)
  { kind: "droguee", tx: 9, ty: 23 },
  { kind: "droguee", tx: 16, ty: 23 },
  { kind: "droguee", tx: 33, ty: 22 },
  { kind: "droguee", tx: 30, ty: 31 }
];

/**
 * Audun-le-Tiche (Lorraine) — sixième carte, 48×36 tuiles (plus petite que
 * Normandie). Ville-village ancien, post-ère minière : pavé gris, terre
 * rougeâtre (la « minette »), verger de mirabelliers au nord-ouest (terrain
 * des Guêpes), maisons de brique, route au nord. Dernier appartement au
 * centre, Carrefour au nord-est côté route, arrêt de bus à l'est (à
 * l'opposé du verger). La boulangerie « O PÉTRIN D'AUDUN » (facultative, à
 * l'est, au sud du Carrefour) est le troisième bâtiment visitable ; tous les
 * autres sont décoratifs. Atteinte
 * en bus depuis l'arrêt de DLR (voir GAME_DESIGN.md sections 4 et 5). Rendu
 * par tuiles (placeholders) tant que `map_audun.png` n'est pas livré.
 */
export class Audun extends GameMap {
  readonly id = "audun";
  readonly displayName = MAP_NAME_AUDUN;

  /** Arrêt de bus : point d'arrivée en bus, à l'est (`Tile.Bus`, permanent). */
  readonly busSpot = { x: 45.5 * TILE, y: 24.5 * TILE };
  readonly spawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };
  readonly respawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };

  /** Nom, étiquette, porte (mur sud) et point de sortie de chaque bâtiment accessible. */
  readonly buildings: ReadonlyArray<{
    name: string;
    labelX: number;
    labelY: number;
    doorX: number;
    doorY: number;
    door: AudunDoorKind;
    outsideSpawn: { x: number; y: number };
  }> = BUILDINGS.map((b) => {
    const doorCol = Math.floor((b.x0 + b.x1) / 2);
    const doorX = (doorCol + 0.5) * TILE;
    const doorY = (b.y1 + 0.5) * TILE;
    return {
      name: b.name,
      labelX: ((b.x0 + b.x1 + 1) / 2) * TILE,
      labelY: b.y0 * TILE,
      doorX,
      doorY,
      door: b.door,
      outsideSpawn: { x: doorX, y: doorY + TILE }
    };
  });

  /**
   * Liaison de la porte de la boulangerie (`Tile.DoorRoom`) vers son intérieur ;
   * la sortie du retour est déclarée par `BoulangerieAudunInterior.links`. Les
   * deux autres bâtiments gardent leur logique propre à `Game.ts` (une tuile-porte
   * par destination).
   */
  readonly links: ReadonlyArray<MapLink> = BUILDINGS.filter((b) => b.door === "boulangerie").map((b) => ({
    tx: Math.floor((b.x0 + b.x1) / 2),
    ty: b.y1,
    to: "boulangerieAudun" as const,
    arrive: { x: BOULANGERIE_ARRIVE.x, y: BOULANGERIE_ARRIVE.y }
  }));

  /** Mirabelliers (centre de la tuile du tronc), pour dessiner le feuillage. */
  readonly mirabelliers: ReadonlyArray<{ x: number; y: number }> = MIRABELLIERS.map(([tx, ty]) => ({
    x: (tx + 0.5) * TILE,
    y: (ty + 0.5) * TILE
  }));

  constructor() {
    super(48, 36);
    this.generate();
  }

  private generate(): void {
    // Pavé gris partout, ceinture de brique en bordure
    this.fillRect(0, 0, this.width - 1, this.height - 1, Tile.Pavement);
    for (let x = 0; x < this.width; x++) {
      this.set(x, 0, Tile.BrickWall);
      this.set(x, this.height - 1, Tile.BrickWall);
    }
    for (let y = 0; y < this.height; y++) {
      this.set(0, y, Tile.BrickWall);
      this.set(this.width - 1, y, Tile.BrickWall);
    }

    // Verger au nord-ouest : herbe humide et mirabelliers
    this.fillRect(1, 1, 14, 14, Tile.Grass);
    for (const [tx, ty] of MIRABELLIERS) this.set(tx, ty, Tile.Mirabellier);

    // Terre rougeâtre à l'ouest et au sud-ouest (ancien carreau de mine)
    this.fillRect(1, 21, 18, 34, Tile.RedEarth);
    this.fillRect(1, 15, 3, 20, Tile.RedEarth);

    // Route au nord, côté Carrefour
    this.fillRect(16, 2, 46, 3, Tile.Road);

    // Bâtiments accessibles : brique, porte au centre du mur sud (ouvertes)
    for (const b of BUILDINGS) {
      this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.BrickWall);
      this.set(Math.floor((b.x0 + b.x1) / 2), b.y1, DOOR_TILES[b.door]);
    }

    // Bâtiments décoratifs : brique, aucune porte, aucune écriture
    for (const b of DECOR_BUILDINGS) this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.BrickWall);

    // Arrêt de bus : à demeure (zone de transport, comme à DLR)
    this.set(45, 24, Tile.Bus);
  }

  /** Remplit un rectangle de tuiles (bornes incluses). */
  private fillRect(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) this.set(x, y, t);
    }
  }
}
