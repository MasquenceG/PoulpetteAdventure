import { Tile, TILE } from "../constants";
import { GameMap, type MapLink, type Point } from "./GameMap";
import { MOSELLE_OUTSIDE_SPAWN } from "./Moselle";
import { MAP_NAME_BUREAU_MOSELLE, MAP_NAME_CHAMBRE_COUPLE, MAP_NAME_CHAMBRE_POULPETTE, MAP_NAME_COULOIR_MOSELLE, MAP_NAME_DEUXIEME_CHAMBRE, MAP_NAME_JARDIN_MOSELLE, MAP_NAME_SALLE_DE_BAIN, MAP_NAME_SALON_MOSELLE } from "../text/moselle";

/**
 * Les huit pièces de la maison de ChatChoux et Choupisson (voir GAME_DESIGN.md
 * section 4) : le grand salon (où l'on entre), le jardin (accessible
 * uniquement depuis le salon), le couloir de l'étage (on y monte par
 * l'escalier du salon) et les cinq pièces de l'étage. **Rien n'est verrouillé,
 * rien n'est à ramasser.** Chaque pièce ressort sur la précédente : pièce ->
 * couloir -> salon -> devant la porte ; jardin -> salon. Les liaisons sont
 * lues par `Game.ts::checkPortals` dans `GameMap.links`.
 */

/** Centre d'une case, en unités monde. */
function centre(tx: number, ty: number): Point {
  return { x: (tx + 0.5) * TILE, y: (ty + 0.5) * TILE };
}

/** Colonne de la porte de chaque pièce dans le mur nord du couloir (couloirMoselle, 22×6). */
const COULOIR_PORTES = {
  chambreCouple: 3,
  chambrePoulpette: 7,
  deuxiemeChambre: 11,
  bureauMoselle: 15,
  salleDeBain: 19
} as const;

/** Tailles des cinq pièces de l'étage (cases) : la sortie est au centre du mur sud. */
const PIECES = {
  chambreCouple: { w: 18, h: 12 },
  chambrePoulpette: { w: 14, h: 10 },
  deuxiemeChambre: { w: 14, h: 10 },
  bureauMoselle: { w: 14, h: 10 },
  salleDeBain: { w: 12, h: 9 }
} as const;

type PieceId = keyof typeof PIECES;

/** Arrivée dans une pièce de l'étage : une case au-dessus de sa sortie. */
function arriveePiece(id: PieceId): Point {
  const { w, h } = PIECES[id];
  return centre(Math.floor(w / 2), h - 2);
}

/** Arrivée dans le couloir en sortant d'une pièce : une case sous sa porte. */
function arriveeCouloir(id: PieceId): Point {
  return centre(COULOIR_PORTES[id], 1);
}

/** Arrivée dans le couloir par l'escalier : une case au-dessus du pied d'escalier (mur sud). */
const COULOIR_ESCALIER = { tx: 2, ty: 5 } as const;
const COULOIR_ARRIVEE_ESCALIER = centre(COULOIR_ESCALIER.tx, COULOIR_ESCALIER.ty - 1);
/** Escalier du salon (mur nord) et arrivée en redescendant. */
const SALON_ESCALIER = { tx: 20, ty: 0 } as const;
const SALON_ARRIVEE_ESCALIER = centre(SALON_ESCALIER.tx, SALON_ESCALIER.ty + 1);
/** Porte-fenêtre du salon vers le jardin (mur est) et arrivée en revenant du jardin. */
const SALON_JARDIN = { tx: 23, ty: 8 } as const;
const SALON_ARRIVEE_JARDIN = centre(SALON_JARDIN.tx - 1, SALON_JARDIN.ty);
/** Sortie du salon = porte d'entrée de la maison, au centre du mur sud (colonne 12). */
const SALON_SORTIE_X = 12;
/** Sortie du jardin (mur ouest) et arrivée dans le jardin. */
const JARDIN_SORTIE = { tx: 0, ty: 12 } as const;
const JARDIN_ARRIVEE = centre(JARDIN_SORTIE.tx + 1, JARDIN_SORTIE.ty);
/** Potager du jardin : enclos (cases, bornes incluses), entrées, brouette et arrosoir (voir `JardinMoselleInterior.buildPotager`). */
export const POTAGER = { x0: 16, y0: 5, x1: 22, y1: 11 } as const;
export const POTAGER_PORTE_OUEST = { tx: 16, ty: 8 } as const;
export const POTAGER_PORTE_SUD = { tx: 19, ty: 11 } as const;
export const POTAGER_BROUETTE = { tx: 15, ty: 10 } as const;
export const POTAGER_ARROSOIR = { tx: 21, ty: 12 } as const;

/** Socle commun : murs blancs, sol uniforme, remplissage de rectangle. */
abstract class MoselleRoom extends GameMap {
  /** Mur de bordure puis sol. */
  protected frame(floor: Tile, wall: Tile = Tile.WallWhite): void {
    for (let y = 0; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) {
        const border = x === 0 || y === 0 || x === this.width - 1 || y === this.height - 1;
        this.set(x, y, border ? wall : floor);
      }
    }
  }

  protected fillRect(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) this.set(x, y, t);
    }
  }
}

/**
 * Grand salon (24×16) : on y entre par la porte d'entrée (mur sud, c'est aussi
 * la sortie de la maison). Grande télé, beau canapé, beau fauteuil, belle
 * cuisine ouverte sur le salon, belle table à manger, belle étagère à
 * souvenirs, escalier vers l'étage (mur nord) et porte-fenêtre sur le jardin
 * (mur est). **ChatChoux et Choupisson** s'y tiennent, côte à côte.
 */
export class SalonMoselleInterior extends MoselleRoom {
  readonly id = "salonMoselle";
  readonly displayName = MAP_NAME_SALON_MOSELLE;
  readonly spawn: Point = centre(12, 13);
  readonly respawn: Point = centre(12, 13);
  readonly links: ReadonlyArray<MapLink>;
  /** ChatChoux et Choupisson, côte à côte (un tap sur l'un ou l'autre lance la même scène). */
  readonly chatchouxSpot: Point = centre(7, 11);
  readonly choupissonSpot: Point = centre(8, 11);
  /** Centres des meubles (étiquettes placeholder). */
  readonly tv: Point = centre(1, 6);
  readonly sofa: Point = centre(5, 6);
  readonly armchair: Point = centre(3, 9);
  readonly kitchen: Point = { x: 14 * TILE, y: 1.5 * TILE };
  readonly diningTable: Point = { x: 12.5 * TILE, y: 10 * TILE };
  readonly shelf: Point = centre(3, 1);
  readonly stairs: Point = centre(SALON_ESCALIER.tx, SALON_ESCALIER.ty);
  readonly gardenDoor: Point = centre(SALON_JARDIN.tx, SALON_JARDIN.ty);

  constructor() {
    super(24, 16);
    this.frame(Tile.Floor);
    this.set(SALON_SORTIE_X, this.height - 1, Tile.Exit);
    this.set(SALON_ESCALIER.tx, SALON_ESCALIER.ty, Tile.DoorStairs);
    this.set(SALON_JARDIN.tx, SALON_JARDIN.ty, Tile.DoorRoom);
    // Salon : télé contre le mur ouest, canapé en face, fauteuil, étagère à souvenirs
    this.fillRect(1, 5, 1, 7, Tile.TvStand);
    this.fillRect(5, 5, 5, 7, Tile.Sofa);
    this.set(3, 9, Tile.Chair);
    this.fillRect(2, 1, 4, 1, Tile.Shelf);
    // Cuisine ouverte : plan de travail contre le mur nord, îlot qui la sépare de la salle à manger
    this.fillRect(10, 1, 17, 1, Tile.KitchenUnit);
    this.fillRect(11, 4, 14, 4, Tile.KitchenUnit);
    // Table à manger
    this.fillRect(11, 9, 13, 10, Tile.DinerTable);
    this.links = [
      { tx: SALON_SORTIE_X, ty: this.height - 1, to: "moselle", arrive: MOSELLE_OUTSIDE_SPAWN },
      { tx: SALON_ESCALIER.tx, ty: SALON_ESCALIER.ty, to: "couloirMoselle", arrive: COULOIR_ARRIVEE_ESCALIER },
      { tx: SALON_JARDIN.tx, ty: SALON_JARDIN.ty, to: "jardinMoselle", arrive: JARDIN_ARRIVEE }
    ];
  }
}



/**
 * Jardin (32×24) : accessible **uniquement** depuis le salon, aucune liaison
 * avec l'extérieur de la carte. Pommier, belle terrasse avec une table,
 * cuisine d'extérieur, trampoline, potager. Herbe, haie tout autour ; la sortie
 * (mur ouest) ramène au salon.
 */
export class JardinMoselleInterior extends MoselleRoom {
  readonly id = "jardinMoselle";
  readonly displayName = MAP_NAME_JARDIN_MOSELLE;
  readonly spawn: Point = JARDIN_ARRIVEE;
  readonly respawn: Point = JARDIN_ARRIVEE;
  readonly links: ReadonlyArray<MapLink>;
  /** Tronc du pommier (centre de tuile) : le houppier est dessiné par `Game.ts`. */
  readonly appleTree: Point = centre(25, 6);
  readonly table: Point = { x: 7 * TILE, y: 11.5 * TILE };
  readonly outdoorKitchen: Point = { x: 5 * TILE, y: 8.5 * TILE };
  readonly trampoline: Point = { x: 23 * TILE, y: 16 * TILE };
  /** Étiquette placeholder du potager, au-dessus de la clôture nord. */
  readonly potagerLabel: Point = { x: ((POTAGER.x0 + POTAGER.x1 + 1) / 2) * TILE, y: POTAGER.y0 * TILE - 8 };

  constructor() {
    super(32, 24);
    this.frame(Tile.Grass, Tile.Hedge);
    this.set(JARDIN_SORTIE.tx, JARDIN_SORTIE.ty, Tile.Exit);
    // Terrasse dallée, collée à la maison (côté ouest)
    this.fillRect(2, 7, 11, 16, Tile.WarmPavement);
    // Cuisine d'extérieur au nord de la terrasse, table et chaises au milieu
    this.fillRect(3, 8, 6, 8, Tile.KitchenUnit);
    this.fillRect(6, 11, 7, 11, Tile.TableWhite);
    this.fillRect(6, 10, 7, 10, Tile.Chair);
    this.fillRect(6, 12, 7, 12, Tile.Chair);
    // Pommier, trampoline (2×2)
    this.set(25, 6, Tile.Tree);
    this.fillRect(22, 15, 23, 16, Tile.Trampoline);
    // Quelques fleurs
    for (const [x, y] of [[14, 4], [17, 19], [28, 10], [13, 14], [20, 3], [27, 20], [10, 20], [15, 9]]) this.set(x, y, Tile.Flower);
    this.buildPotager();
    this.links = [{ tx: JARDIN_SORTIE.tx, ty: JARDIN_SORTIE.ty, to: "salonMoselle", arrive: SALON_ARRIVEE_JARDIN }];
  }

  /**
   * Potager (décor d'ambiance) : enclos de 7×7 cases (x 16-22, y 5-11) fermé
   * par une clôture basse, avec deux entrées (ouest (16, 8) et sud (19, 11))
   * qui donnent sur deux allées de terre battue en croix. Quatre carrés
   * surélevés de 2×2 : tomates (17-18, 6-7), salades (20-21, 6-7), carottes
   * (17-18, 9-10), haricots (20-21, 9-10). Brouette en (15, 10), arrosoir en
   * (21, 12). Rien à ramasser, rien de tapable.
   */
  private buildPotager(): void {
    const { x0, y0, x1, y1 } = POTAGER;
    // Allées (sol de l'enclos) puis clôture sur le pourtour
    this.fillRect(x0 + 1, y0 + 1, x1 - 1, y1 - 1, Tile.DirtPath);
    for (let x = x0; x <= x1; x++) {
      this.set(x, y0, Tile.GardenFence);
      this.set(x, y1, Tile.GardenFence);
    }
    for (let y = y0; y <= y1; y++) {
      this.set(x0, y, Tile.GardenFence);
      this.set(x1, y, Tile.GardenFence);
    }
    // Entrées : ouest sur l'allée horizontale, sud sur l'allée verticale
    this.set(POTAGER_PORTE_OUEST.tx, POTAGER_PORTE_OUEST.ty, Tile.DirtPath);
    this.set(POTAGER_PORTE_SUD.tx, POTAGER_PORTE_SUD.ty, Tile.DirtPath);
    // Quatre carrés surélevés
    this.fillRect(17, 6, 18, 7, Tile.VegTomato);
    this.fillRect(20, 6, 21, 7, Tile.VegSalad);
    this.fillRect(17, 9, 18, 10, Tile.VegCarrot);
    this.fillRect(20, 9, 21, 10, Tile.VegBeans);
    // Brouette et arrosoir, à l'extérieur de l'enclos
    this.set(POTAGER_BROUETTE.tx, POTAGER_BROUETTE.ty, Tile.Wheelbarrow);
    this.set(POTAGER_ARROSOIR.tx, POTAGER_ARROSOIR.ty, Tile.WateringCan);
  }
}

/**
 * Couloir de l'étage (22×6) : on y arrive par l'escalier du salon (mur sud,
 * à gauche). Cinq portes dans le mur nord : chambre de ChatChoux et
 * Choupisson, chambre de Poulpette, deuxième chambre, bureau, salle de bain.
 */
export class CouloirMoselleInterior extends MoselleRoom {
  readonly id = "couloirMoselle";
  readonly displayName = MAP_NAME_COULOIR_MOSELLE;
  readonly spawn: Point = COULOIR_ARRIVEE_ESCALIER;
  readonly respawn: Point = COULOIR_ARRIVEE_ESCALIER;
  readonly links: ReadonlyArray<MapLink>;
  /** Pied de l'escalier (centre de la tuile, mur sud). */
  readonly stairs: Point = centre(COULOIR_ESCALIER.tx, COULOIR_ESCALIER.ty);
  /** Les cinq portes (centre de tuile) et leur nom, pour les étiquettes placeholder. */
  readonly doors: ReadonlyArray<{ id: PieceId; label: string; tx: number; ty: number }> = [
    { id: "chambreCouple", label: "chambre", tx: COULOIR_PORTES.chambreCouple, ty: 0 },
    { id: "chambrePoulpette", label: "chambre d'ami", tx: COULOIR_PORTES.chambrePoulpette, ty: 0 },
    { id: "deuxiemeChambre", label: "2e chambre", tx: COULOIR_PORTES.deuxiemeChambre, ty: 0 },
    { id: "bureauMoselle", label: "bureau", tx: COULOIR_PORTES.bureauMoselle, ty: 0 },
    { id: "salleDeBain", label: "salle de bain", tx: COULOIR_PORTES.salleDeBain, ty: 0 }
  ];

  constructor() {
    super(22, 6);
    this.frame(Tile.Floor);
    this.set(COULOIR_ESCALIER.tx, COULOIR_ESCALIER.ty, Tile.DoorStairs);
    const links: MapLink[] = [
      { tx: COULOIR_ESCALIER.tx, ty: COULOIR_ESCALIER.ty, to: "salonMoselle", arrive: SALON_ARRIVEE_ESCALIER }
    ];
    for (const d of this.doors) {
      this.set(d.tx, d.ty, Tile.DoorRoom);
      links.push({ tx: d.tx, ty: d.ty, to: d.id, arrive: arriveePiece(d.id) });
    }
    this.links = links;
  }
}

/** Pièce de l'étage : sortie au centre du mur sud, qui ramène devant sa porte dans le couloir. */
abstract class PieceEtage extends MoselleRoom {
  readonly spawn: Point;
  readonly respawn: Point;
  readonly links: ReadonlyArray<MapLink>;

  constructor(pieceId: PieceId) {
    super(PIECES[pieceId].w, PIECES[pieceId].h);
    this.spawn = arriveePiece(pieceId);
    this.respawn = arriveePiece(pieceId);
    this.links = [
      { tx: Math.floor(this.width / 2), ty: this.height - 1, to: "couloirMoselle", arrive: arriveeCouloir(pieceId) }
    ];
  }

  /** Pose le sol, les murs et la sortie. */
  protected build(floor: Tile): void {
    this.frame(floor);
    this.set(Math.floor(this.width / 2), this.height - 1, Tile.Exit);
  }
}

/**
 * Chambre de ChatChoux et Choupisson (18×12) : grande chambre, étagère à
 * souvenirs (une autre que celle du salon), grand lit king size, photos
 * partout (dessinées par le jeu sur les murs). **Bébé-Poulpette** s'y tient.
 */
export class ChambreCoupleInterior extends PieceEtage {
  readonly id = "chambreCouple";
  readonly displayName = MAP_NAME_CHAMBRE_COUPLE;
  readonly bebeSpot: Point = centre(8, 5);
  readonly bed: Point = { x: 13.5 * TILE, y: 2 * TILE };
  readonly shelf: Point = centre(3, 1);

  constructor() {
    super("chambreCouple");
    this.build(Tile.Floor);
    this.fillRect(12, 1, 14, 2, Tile.Bed); // lit king size (3×2)
    this.fillRect(2, 1, 4, 1, Tile.Shelf);
  }
}

/** Chambre de Poulpette (14×10) : chambre d'ami aux couleurs de la mer. Aucun PNJ. */
export class ChambrePoulpetteInterior extends PieceEtage {
  readonly id = "chambrePoulpette";
  readonly displayName = MAP_NAME_CHAMBRE_POULPETTE;
  readonly bed: Point = { x: 12 * TILE, y: 2 * TILE };

  constructor() {
    super("chambrePoulpette");
    this.build(Tile.SeaRug);
    this.fillRect(11, 1, 12, 2, Tile.Bed);
    this.fillRect(2, 1, 3, 1, Tile.Shelf);
  }
}

/** Deuxième chambre (14×10) : un lit, un petit bureau. **Petit-Choupisson** s'y tient. */
export class DeuxiemeChambreInterior extends PieceEtage {
  readonly id = "deuxiemeChambre";
  readonly displayName = MAP_NAME_DEUXIEME_CHAMBRE;
  readonly petitSpot: Point = centre(7, 5);
  readonly bed: Point = { x: 3 * TILE, y: 2 * TILE };

  constructor() {
    super("deuxiemeChambre");
    this.build(Tile.Floor);
    this.fillRect(2, 1, 3, 2, Tile.Bed);
    this.fillRect(10, 1, 11, 1, Tile.StudyDesk);
  }
}

/**
 * Bureau (14×10) : grand bureau au fond, avec le PC fixe noir de Choupisson et
 * le PC portable gris de ChatChoux (dessinés par le jeu sur le plateau ; sans
 * lien avec le PC de DLR, rien à ramasser). Aucun PNJ.
 */
export class BureauMoselleInterior extends PieceEtage {
  readonly id = "bureauMoselle";
  readonly displayName = MAP_NAME_BUREAU_MOSELLE;
  /** Poste de Choupisson (PC fixe noir) et de ChatChoux (PC portable gris), sur le grand bureau. */
  readonly towerPc: Point = { x: 4.5 * TILE, y: 1.5 * TILE };
  readonly laptop: Point = { x: 8.5 * TILE, y: 1.5 * TILE };

  constructor() {
    super("bureauMoselle");
    this.build(Tile.Floor);
    this.fillRect(3, 1, 10, 2, Tile.StudyDesk); // grand bureau au fond (8×2)
  }
}

/** Salle de bain (12×9) : super moderne, avec douche, baignoire et vasques. Aucun PNJ. */
export class SalleDeBainInterior extends PieceEtage {
  readonly id = "salleDeBain";
  readonly displayName = MAP_NAME_SALLE_DE_BAIN;

  constructor() {
    super("salleDeBain");
    this.build(Tile.MarbleFloor);
    this.fillRect(1, 1, 3, 1, Tile.Bathtub);
    this.fillRect(5, 1, 7, 1, Tile.KitchenUnit);
    this.fillRect(9, 1, 10, 2, Tile.Shower);
  }
}
