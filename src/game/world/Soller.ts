import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";
import type { MonsterKindId } from "../entities/Monster";
import { BUILDING_NAME_HOTEL_SOLLER, BUILDING_NAME_RESTAURANT_PAELLA, MAP_NAME_SOLLER } from "../text/soller";

/** Ce que la porte d'un bâtiment fait quand Poulpette marche dessus. */
export type SollerDoorKind = "hotel" | "restaurant";

/**
 * Bâtiments accessibles, posés en dur (bornes de tuiles incluses). Porte au
 * centre du mur sud. Le Restaurant est ouvert dès l'arrivée ; la porte de
 * l'Hôtel est posée en `Tile.DoorClosed` (solide, aucun message) et ne devient
 * un vrai portail (`Tile.DoorHotel`) qu'une fois la paëlla en poche (voir
 * `unlockHotel`), comme le Rotomagus avec la terrine de Yoann.
 */
const BUILDINGS: ReadonlyArray<{
  name: string;
  x0: number;
  y0: number;
  x1: number;
  y1: number;
  door: SollerDoorKind;
}> = [
  { name: BUILDING_NAME_HOTEL_SOLLER, x0: 30, y0: 12, x1: 41, y1: 19, door: "hotel" },
  { name: BUILDING_NAME_RESTAURANT_PAELLA, x0: 19, y0: 28, x1: 26, y1: 33, door: "restaurant" }
];

/**
 * Largeur (en tuiles) de la bande d'eau peu profonde le long du sable. 2 (et
 * non 3) : les points d'apparition des Méduses, qui ne bougent pas, laissent
 * ainsi leur cercle de patrouille entièrement en eau profonde.
 */
const SHALLOW_DISTANCE = 2;

/** Façades ocre décoratives : aucune porte, aucune écriture. */
const DECOR_BUILDINGS: ReadonlyArray<{ x0: number; y0: number; x1: number; y1: number }> = [
  { x0: 24, y0: 4, x1: 31, y1: 9 },
  { x0: 34, y0: 4, x1: 42, y1: 9 },
  { x0: 46, y0: 4, x1: 56, y1: 9 },
  { x0: 46, y0: 12, x1: 56, y1: 17 },
  { x0: 24, y0: 12, x1: 27, y1: 17 },
  { x0: 46, y0: 21, x1: 55, y1: 26 },
  { x0: 30, y0: 24, x1: 40, y1: 28 },
  { x0: 30, y0: 34, x1: 40, y1: 38 },
  { x0: 44, y0: 29, x1: 52, y1: 33 },
  { x0: 24, y0: 36, x1: 28, y1: 41 }
];

/**
 * Largeur de la mer à la ligne `y` (colonnes 0 à `shoreX(y)` incluses) : une
 * baie en fer à cheval, plus profonde au milieu de la carte.
 */
function shoreX(y: number): number {
  const t = (y - 22) / 21;
  return 7 + Math.round(7 * (1 - t * t));
}

/**
 * Points d'apparition des monstres (coordonnées de tuiles, centre de tuile
 * ajouté par `Game.ts`). **Ne jamais réordonner ni insérer au milieu** : les
 * morts sont sauvées sous `soller:<indice>` ; ajouter seulement à la fin.
 * Méduses dans l'eau profonde (`Tile.Water` : elles ne franchissent pas les
 * hauts-fonds `Tile.Shallow`, voir `GameMap.leavesWater`), Touristes sur la
 * promenade pavée, à 8 tuiles au moins des portes et du bus (vérifié par
 * `scripts/smoke_audun_soller.mjs`).
 */
export const SOLLER_MONSTER_SPAWNS: ReadonlyArray<{ kind: MonsterKindId; tx: number; ty: number }> = [
  // Méduses : dans la baie, à gauche de la carte
  { kind: "meduse", tx: 4, ty: 12 },
  { kind: "meduse", tx: 7, ty: 22 },
  { kind: "meduse", tx: 4, ty: 32 },
  { kind: "meduse", tx: 4, ty: 3 },
  // Touristes : promenade pavée
  { kind: "touriste", tx: 21, ty: 8 },
  { kind: "touriste", tx: 24, ty: 22 },
  { kind: "touriste", tx: 35, ty: 31 },
  { kind: "touriste", tx: 13, ty: 40 },
  // Touristes de la terrasse du Glacier (stand « Gelats Sóller », voir `STAND`) :
  // ajoutés À LA FIN (indices 8 et 9), jamais avant
  { kind: "touriste", tx: 18, ty: 25 },
  { kind: "touriste", tx: 23, ty: 23 }
];

/**
 * Stand de glace « Gelats Sóller » (extérieur : ni porte, ni intérieur) : deux
 * tuiles solides côte à côte sur la promenade pavée, à une tuile du sable et à
 * 5 de l'eau, avec la terrasse (quelques tuiles de pavé) au sud. Le Glacier se
 * tient juste derrière (au nord). Hors de tout point d'apparition, du chemin du
 * bus et des portes (vérifié par `scripts/smoke_commerces.mjs`).
 */
const STAND = { tx: 19, ty: 22, w: 2 } as const;

/**
 * Port de Sóller (Majorque) — septième carte, aussi grande que Normandie
 * (60×44). Une crique : mer à gauche (terrain des Méduses), petite plage de
 * sable, promenade et pavé chaud partout ailleurs, palmiers, façades ocre.
 * Hôtel 5 étoiles face à la baie au centre-est, Restaurant de paëlla au bord
 * de l'eau côté plage, arrêt de bus côté terre (sud-est). Le Restaurant est ouvert
 * dès l'arrivée, l'Hôtel s'ouvre (sans message) quand la paëlla est en poche ;
 * les monstres sont facultatifs. Atteinte en bus depuis Audun-le-
 * Tiche une fois la lettre de l'hôtel lue (voir GAME_DESIGN.md sections 4 et
 * 5). Rendu par tuiles (placeholders) tant que `map_soller.png` n'est pas livré.
 */
export class Soller extends GameMap {
  readonly id = "soller";
  readonly displayName = MAP_NAME_SOLLER;

  /** Vrai une fois la paëlla récupérée : la porte de l'Hôtel devient un vrai portail. */
  private hotelOpen = false;

  get hotelUnlocked(): boolean {
    return this.hotelOpen;
  }

  /** Arrêt de bus : point d'arrivée en bus, côté terre (sud-est, `Tile.Bus`, permanent). */
  readonly busSpot = { x: 55.5 * TILE, y: 38.5 * TILE };
  readonly spawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };
  readonly respawn = { x: this.busSpot.x, y: this.busSpot.y - TILE };

  /** Nom, étiquette, porte (mur sud) et point de sortie de chaque bâtiment accessible. */
  readonly buildings: ReadonlyArray<{
    name: string;
    labelX: number;
    labelY: number;
    doorX: number;
    doorY: number;
    door: SollerDoorKind;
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
   * Stand « Gelats Sóller » : `x` = milieu des deux tuiles, `bottom` = bas des
   * tuiles (là où tombe le bas du sprite `prop_stand_glace`, 64×64), `labelY` =
   * ordonnée de l'étiquette (au-dessus de l'auvent).
   */
  readonly stand = {
    x: (STAND.tx + STAND.w / 2) * TILE,
    bottom: (STAND.ty + 1) * TILE,
    x0: STAND.tx * TILE,
    x1: (STAND.tx + STAND.w) * TILE,
    labelY: (STAND.ty - 1) * TILE - 6
  };
  /** Où se tient le Glacier : derrière le stand (au nord), à portée de tap depuis la terrasse. */
  readonly glacierSpot = { x: (STAND.tx + STAND.w / 2) * TILE, y: (STAND.ty - 0.5) * TILE };

  constructor() {
    super(60, 44);
    this.generate();
  }

  private generate(): void {
    // Pavé chaud partout, mer à gauche (baie), sable le long de l'eau
    this.fillRect(0, 0, this.width - 1, this.height - 1, Tile.WarmPavement);
    for (let y = 1; y < this.height - 1; y++) {
      const w = shoreX(y);
      this.fillRect(0, y, w, y, Tile.Water);
      this.fillRect(w + 1, y, w + 3, y, Tile.Sand);
    }
    // Ceinture : façades ocre en haut, en bas et à droite ; la mer ferme la gauche
    for (let x = 0; x < this.width; x++) {
      this.set(x, 0, x <= shoreX(1) ? Tile.Water : Tile.OchreWall);
      this.set(x, this.height - 1, x <= shoreX(this.height - 2) ? Tile.Water : Tile.OchreWall);
    }
    for (let y = 0; y < this.height; y++) this.set(this.width - 1, y, Tile.OchreWall);

    // Palmiers en pots le long de la promenade (jamais sur un point d'apparition)
    for (let y = 5; y < this.height - 3; y += 5) this.set(shoreX(y) + 7, y, Tile.Tree);

    // Bâtiments accessibles : ocre, porte au centre du mur sud (celle de
    // l'Hôtel est posée fermée, sans message, jusqu'à unlockHotel())
    for (const b of BUILDINGS) {
      this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.OchreWall);
      this.set(Math.floor((b.x0 + b.x1) / 2), b.y1, b.door === "hotel" ? Tile.DoorClosed : Tile.DoorRestaurant);
    }

    // Façades décoratives : ocre, aucune porte, aucune écriture
    for (const b of DECOR_BUILDINGS) this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.OchreWall);

    // Stand de glace extérieur : deux tuiles solides sur la promenade
    for (let i = 0; i < STAND.w; i++) this.set(STAND.tx + i, STAND.ty, Tile.IceStand);

    // Arrêt de bus : à demeure (zone de transport, comme à DLR)
    this.set(55, 38, Tile.Bus);

    // Hauts-fonds : l'eau à 2 tuiles ou moins d'une tuile non-eau (le sable,
    // surtout) devient `Tile.Shallow` (praticable, ralentit : comme les Guilis
    // et le Dodo). Plus au large, l'eau reste `Tile.Water`, solide. Correspond
    // à la bande claire de `map_soller` (turquoise puis bleu clair, ~64 px du
    // sable, voir `soller.lua`). À poser en dernier, une fois le reste en place.
    this.addShallowShoreline(SHALLOW_DISTANCE);
  }

  /**
   * Débloque la porte de l'Hôtel (`Game.ts` l'appelle dès que
   * `inventory.paella_poulet > 0`, au chargement comme au ramassage) : bascule
   * sa tuile de `Tile.DoorClosed` (solide, sans message) vers `Tile.DoorHotel`
   * (vrai portail). Idempotente. Même principe que `Normandie.ts::unlockRotomagus`.
   */
  unlockHotel(): void {
    if (this.hotelOpen) return;
    this.hotelOpen = true;
    const b = BUILDINGS.find((x) => x.door === "hotel")!;
    this.set(Math.floor((b.x0 + b.x1) / 2), b.y1, Tile.DoorHotel);
  }

  /** Remplit un rectangle de tuiles (bornes incluses). */
  private fillRect(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) this.set(x, y, t);
    }
  }
}
