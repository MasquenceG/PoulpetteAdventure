import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import type { MonsterKindId } from "../entities/Monster";
import { BUILDING_NAME_AIRBNB, BUILDING_NAME_LABO, MAP_NAME_DLR } from "../text/dlr";

/** Ce que la porte d'un bâtiment fait quand Poulpette marche dessus. */
export type DlrDoorKind = "labo" | "airbnb";

/**
 * Bâtiments accessibles, posés en dur (bornes de tuiles incluses). Même
 * principe que `LuxembourgVille.ts::BUILDINGS`. Le Laboratoire mécatronique
 * est ouvert dès le début, au centre-nord du site ; l'AirBnb humide, au
 * nord-est, reste `Tile.DoorClosed` tant que la clé n'est pas récupérée (voir
 * `unlockAirbnbHumide`). Les autres bâtiments (`DECOR_BUILDINGS`) n'ont ni porte
 * ni écriture.
 */
const BUILDINGS: ReadonlyArray<{
  name: string;
  x0: number;
  y0: number;
  x1: number;
  y1: number;
  door: DlrDoorKind;
  /** Vrai : seul bâtiment du site à porter une enseigne (le Laboratoire). */
  sign: boolean;
}> = [
  { name: BUILDING_NAME_LABO, x0: 24, y0: 6, x1: 35, y1: 12, door: "labo", sign: true },
  { name: BUILDING_NAME_AIRBNB, x0: 46, y0: 6, x1: 52, y1: 10, door: "airbnb", sign: false }
];

/** Bâtiments purement décoratifs : béton brut, aucune porte, aucune écriture. */
const DECOR_BUILDINGS: ReadonlyArray<{ x0: number; y0: number; x1: number; y1: number }> = [
  { x0: 9, y0: 14, x1: 17, y1: 19 },
  { x0: 40, y0: 15, x1: 50, y1: 20 },
  { x0: 9, y0: 27, x1: 17, y1: 32 },
  { x0: 26, y0: 27, x1: 33, y1: 31 },
  { x0: 41, y0: 27, x1: 49, y1: 32 },
  { x0: 8, y0: 37, x1: 14, y1: 41 },
  { x0: 20, y0: 36, x1: 28, y1: 41 }
];

/**
 * Points d'apparition des monstres (coordonnées de tuiles, centre de tuile
 * ajouté par `Game.ts`). **Ne jamais réordonner ni insérer au milieu** : les
 * morts sont sauvées sous `dlr:<indice>` ; ajouter seulement à la fin.
 * Chaque point est vérifié par `scripts/smoke_dlr.mjs` (centre et cercle de
 * patrouille sans tuile solide ; Kehrbots à 8 tuiles au moins de l'arrêt de
 * bus, de la porte du labo et de la table de pique-nique ; Chariots fous sur
 * la route, voie de charge libre).
 */
export const DLR_MONSTER_SPAWNS: ReadonlyArray<{ kind: MonsterKindId; tx: number; ty: number }> = [
  // Kehrbots : nord-ouest, nord-est, sud et sud-est du labo
  { kind: "kehrbot", tx: 16, ty: 4 },
  { kind: "kehrbot", tx: 40, ty: 4 },
  { kind: "kehrbot", tx: 29, ty: 22 },
  { kind: "kehrbot", tx: 40, ty: 23 },
  // Chariots fous : au nord et au sud de la route de l'ouest
  { kind: "chariot_fou", tx: 2, ty: 10 },
  { kind: "chariot_fou", tx: 3, ty: 33 }
];

/** Identifiants des décors tapables « pour l'immersion » (boîte de dialogue sans quête ni objet). */
export type DlrDecorId = "soufflerie" | "antenne" | "velos" | "borne";

/**
 * Décor tapable : une zone rectangulaire (pixels monde) où un tap ouvre une
 * boîte de dialogue d'ambiance, et un point d'appui (`stand`) atteignable à
 * pied qui satisfait la règle de portée de `Game.ts::tapDlrDecor` (Poulpette à
 * moins d'une tuile de la zone). Aucune tuile n'est modifiée : la grille reste
 * celle de la carte peinte (`grille_dlr.json`), un décor ne bloque donc aucun
 * passage.
 */
export interface DlrDecor {
  readonly id: DlrDecorId;
  readonly x0: number;
  readonly y0: number;
  readonly x1: number;
  readonly y1: number;
  readonly stand: { readonly x: number; readonly y: number };
}

/** Zone en pixels monde à partir de bornes de tuiles (incluses) élargies de `pad` tuiles. */
function zone(tx0: number, ty0: number, tx1: number, ty1: number, pad: number): Pick<DlrDecor, "x0" | "y0" | "x1" | "y1"> {
  return { x0: (tx0 - pad) * TILE, y0: (ty0 - pad) * TILE, x1: (tx1 + 1 + pad) * TILE, y1: (ty1 + 1 + pad) * TILE };
}

/**
 * Les quatre décors tapables de DLR. Positions choisies d'après la carte
 * peinte `map_dlr.png` et vérifiées par `scripts/smoke_dlr_decor.mjs`
 * (atteignables à pied, hors des points d'apparition, jamais sur la voie de
 * charge d'un Chariot fou).
 * - soufflerie : le grand bloc de l'est (`DECOR_BUILDINGS` x 40-50, y 15-20),
 *   zone élargie d'une tuile tout autour, accessible par la pelouse sud ;
 * - antenne : pelouse du nord-ouest, tuile (11, 8), à 6 tuiles du Kehrbot (16, 4) ;
 * - velos : devant (au sud de) le bloc de l'ouest (x 9-17, y 14-19), tuiles
 *   (9..11, 20), sur le béton entre le bloc et la pelouse ;
 * - borne : accotement à l'est de la route, tuile (5, 10), à 3 tuiles du
 *   Chariot fou (2, 10) dont la voie de charge reste sur la chaussée (x 1-4).
 */
export const DLR_DECORS: ReadonlyArray<DlrDecor> = [
  { id: "soufflerie", ...zone(40, 15, 50, 20, 1), stand: { x: 44.5 * TILE, y: 21.5 * TILE } },
  { id: "antenne", ...zone(11, 8, 11, 8, 0.5), stand: { x: 11.5 * TILE, y: 9.5 * TILE } },
  { id: "velos", ...zone(9, 20, 11, 20, 0.5), stand: { x: 10.5 * TILE, y: 21.5 * TILE } },
  { id: "borne", ...zone(5, 10, 5, 10, 0.5), stand: { x: 6.5 * TILE, y: 10.5 * TILE } }
];

/** Route pour voitures, à l'ouest : bande nord-sud de 4 tuiles sur toute la hauteur (bornes de colonnes incluses). */
const ROAD_X0 = 1;
const ROAD_X1 = 4;

/**
 * DLR (Allemagne) — cinquième carte, aussi grande que Normandie (60×44).
 * Centre de recherche allemand, béton et espace vert, style « site de
 * recherche industrielle » : route pour voitures à l'ouest (terrain des
 * Chariots fous), Laboratoire mécatronique au centre-nord (enseigne, porte au
 * milieu du mur sud, Christof à l'intérieur), AirBnb humide au nord-est (porte
 * fermée tant que la clé n'est pas prise), table de pique-nique devant le
 * labo, arrêt de bus au sud-est (à l'opposé de la route). Tous les autres
 * bâtiments sont décoratifs. Atteinte en bus depuis la Gare centrale de
 * Luxembourg-Ville (voir GAME_DESIGN.md sections 4 et 5). Rendu par tuiles
 * (placeholders) tant que `map_dlr.png` n'est pas livré.
 */
export class Dlr extends GameMap {
  readonly id = "dlr";
  readonly displayName = MAP_NAME_DLR;

  /** Arrêt de bus : point d'arrivée en bus, au sud-est de la carte (`Tile.Bus`, permanent). */
  readonly busSpot = { x: 54.5 * TILE, y: 38.5 * TILE };
  readonly spawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };
  readonly respawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };

  /** Table de pique-nique, devant le labo : tap pour trouver la clé de l'AirBnb humide. */
  readonly picnicTable = { x: 33.5 * TILE, y: 14.5 * TILE };
  /** Abscisse (monde) de la ligne médiane de la route, pour les pointillés du placeholder. */
  readonly roadDividerX = ((ROAD_X0 + ROAD_X1 + 1) / 2) * TILE;

  /** Nom, étiquette, porte (mur sud), type de porte et enseigne de chaque bâtiment accessible. */
  readonly buildings: ReadonlyArray<{
    name: string;
    labelX: number;
    labelY: number;
    doorX: number;
    doorY: number;
    door: DlrDoorKind;
    sign: boolean;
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
      sign: b.sign,
      outsideSpawn: { x: doorX, y: doorY + TILE }
    };
  });

  /** Vrai une fois la clé de l'AirBnb humide récupérée : la porte devient un vrai portail. */
  private airbnbOpen = false;

  get airbnbUnlocked(): boolean {
    return this.airbnbOpen;
  }

  constructor() {
    super(60, 44);
    this.generate();
  }

  /**
   * Débloque la porte de l'AirBnb humide (`Game.ts` l'appelle dès que
   * `inventory.cle_airbnb > 0`, au chargement comme au ramassage) : même
   * principe que `LuxembourgVille.ts::unlockAppartementMiteux`.
   */
  unlockAirbnbHumide(): void {
    if (this.airbnbOpen) return;
    this.airbnbOpen = true;
    const b = BUILDINGS.find((x) => x.door === "airbnb")!;
    this.set(Math.floor((b.x0 + b.x1) / 2), b.y1, Tile.DoorAirbnb);
  }

  private generate(): void {
    // Dalles de béton partout, puis mur de béton continu en bordure
    this.fillRect(0, 0, this.width - 1, this.height - 1, Tile.Concrete);
    for (let x = 0; x < this.width; x++) {
      this.set(x, 0, Tile.ConcreteWall);
      this.set(x, this.height - 1, Tile.ConcreteWall);
    }
    for (let y = 0; y < this.height; y++) {
      this.set(0, y, Tile.ConcreteWall);
      this.set(this.width - 1, y, Tile.ConcreteWall);
    }

    // Route pour voitures, à l'ouest, sur toute la hauteur
    this.fillRect(ROAD_X0, 1, ROAD_X1, this.height - 2, Tile.Road);

    // Espace vert : accotement le long de la route, pelouses autour du labo,
    // pelouses du sud et du sud-est (quelques arbres, jamais sur un point
    // d'apparition ni sur un chemin utile)
    this.fillRect(5, 1, 6, this.height - 2, Tile.Grass);
    this.fillRect(8, 1, 22, 12, Tile.Grass); // nord-ouest
    this.fillRect(37, 1, 44, 12, Tile.Grass); // nord-est
    this.fillRect(8, 21, 24, 25, Tile.Grass); // sud-ouest
    this.fillRect(36, 21, 47, 25, Tile.Grass); // sud-est
    this.fillRect(50, 20, 57, 30, Tile.Grass); // près de l'arrêt de bus
    for (const [tx, ty] of [
      [10, 3],
      [20, 9],
      [12, 11],
      [44, 2],
      [38, 10],
      [43, 11],
      [10, 23],
      [22, 22],
      [37, 24],
      [46, 22],
      [52, 22],
      [55, 27],
      [6, 6],
      [6, 17],
      [6, 26],
      [6, 38]
    ]) {
      this.set(tx, ty, Tile.Tree);
    }

    // Bâtiments accessibles : béton, porte au centre du mur sud (labo ouvert,
    // AirBnb humide fermé jusqu'à la clé)
    for (const b of BUILDINGS) {
      this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.ConcreteWall);
      this.set(Math.floor((b.x0 + b.x1) / 2), b.y1, b.door === "labo" ? Tile.DoorLabo : Tile.DoorClosed);
    }

    // Bâtiments décoratifs : béton brut, aucune porte, aucune écriture
    for (const b of DECOR_BUILDINGS) this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.ConcreteWall);

    // Table de pique-nique, devant le labo, à côté de la porte
    this.set(33, 14, Tile.PicnicTable);

    // Arrêt de bus : à demeure (zone de transport, comme la Gare centrale)
    this.set(54, 38, Tile.Bus);
  }

  /** Remplit un rectangle de tuiles (bornes incluses). */
  private fillRect(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) this.set(x, y, t);
    }
  }
}
