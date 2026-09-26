export const TILE = 32; // taille d'une tuile en unités monde
export const VISIBLE_TILES_Y = 10; // hauteur visible cible (en tuiles), arrondie au zoom entier le plus proche

export const GAME_VERSION = "0.3.0-alpha2";

// Types de tuiles
export enum Tile {
  Water = 0,
  Sand = 1,
  Grass = 2,
  Flower = 3,
  House = 4,
  Pontoon = 5,
  Rock = 6,
  // Intérieurs
  Floor = 7,
  Wall = 8,
  Bed = 9,
  Workbench = 10,
  Rug = 11,
  // Portails (non solides)
  Door = 12,
  Exit = 13,
  Boat = 14,
  // Île des Ronrons
  Shallow = 15,
  Reef = 16,
  Moss = 17,
  // Tronc d'arbre : solide. Sur une carte peinte en 2.5D, le feuillage déborde
  // au-dessus de la case, seul le tronc bloque.
  Tree = 18,
  // Normandie
  /** Haie de bocage : solide, comme un tronc d'arbre. */
  Hedge = 19,
  /**
   * Porte décorative, solide (pas de portail) : marque l'entrée d'un
   * bâtiment sans intérieur modélisé pour l'instant (Rotomagus, Boucherie
   * de Yoann). À ne pas confondre avec `Tile.Door`, qui est LE portail vers
   * l'intérieur de la maison de Poulpette.
   */
  DoorClosed = 20,
  /** Portail (non solide) vers l'intérieur du Premier appartement, en Normandie. */
  DoorApartment = 21,
  /** Portail (non solide) vers l'intérieur d'ESIGELEC (« Devoir surveillé »), en Normandie. */
  DoorEsigelec = 22,
  // Intérieur du Premier appartement
  /** Mur blanc : distingue l'appartement des murs bruns de la maison de Poulpette. */
  WallWhite = 23,
  /** Canapé anthracite. */
  Sofa = 24,
  /** Meuble télé gris (avec petite télé noire, dessinée par-dessus). */
  TvStand = 25,
  /** Table blanche : la note ESIGELEC y est posée (voir `Game.ts::handleTap`). */
  TableWhite = 26,
  // Intérieur d'ESIGELEC (« Devoir surveillé »)
  /** Pupitre d'élève, en rangées. */
  Desk = 27,
  /** Bureau du professeur, à l'avant de la salle. */
  TeacherDesk = 28,
  /** Portail (non solide), depuis le Hall d'entrée d'ESIGELEC, vers la salle de DST de math. */
  DoorDst = 29,
  // Hall d'entrée d'ESIGELEC
  /** Mur vitré : le mur du côté porte (au sud) est en verre, style hall d'école. */
  GlassWall = 30,
  /** Siège du coin salon (chaises autour des petites tables). */
  Chair = 31,
  /** Petite table du coin salon, style école d'ingénieurs. */
  LoungeTable = 32,
  // Intérieur de la Boucherie de Yoann
  /** Étale/présentoir de boucherie : solide, barre la pièce en horizontal (l'arrière-boutique n'est jamais accessible). */
  ButcherCounter = 33,
  /** Portail (non solide) vers l'intérieur de la Boucherie de Yoann, en Normandie. Débloqué une fois le DST de math récupéré (voir `Normandie.ts::unlockBoucherie`). */
  DoorBoucherie = 34,
  // Intérieur du Rotomagus
  /** Grand frigo à viande : solide, aligné contre le mur gauche du restaurant. */
  MeatFridge = 35,
  /** Table double pour les clients, style restaurant. */
  DinerTable = 36,
  /** Portail (non solide) vers l'intérieur du Rotomagus, en Normandie. Débloqué une fois la terrine de Yoann récupérée (voir `Normandie.ts::unlockRotomagus`). */
  DoorRotomagus = 37
}

export const TILE_COLORS: Record<Tile, string> = {
  [Tile.Water]: "#2a6db5",
  [Tile.Sand]: "#e8d28a",
  [Tile.Grass]: "#5aa84e",
  [Tile.Flower]: "#6cb85e",
  [Tile.House]: "#8a5a33",
  [Tile.Pontoon]: "#a3763f",
  [Tile.Rock]: "#8d9299",
  [Tile.Floor]: "#c8a878",
  [Tile.Wall]: "#6b4a2e",
  [Tile.Bed]: "#d96b8a",
  [Tile.Workbench]: "#8a6a3a",
  [Tile.Rug]: "#8a5f9e",
  [Tile.Door]: "#5a3a20",
  [Tile.Exit]: "#5a3a20",
  [Tile.Boat]: "#7a4f2a",
  [Tile.Shallow]: "#4a90d9",
  [Tile.Reef]: "#6f7f86",
  [Tile.Moss]: "#3f7a5a",
  [Tile.Tree]: "#2f6b34",
  [Tile.Hedge]: "#4a7a3a",
  [Tile.DoorClosed]: "#5a3a20",
  [Tile.DoorApartment]: "#5a3a20",
  [Tile.DoorEsigelec]: "#5a3a20",
  [Tile.WallWhite]: "#e8e4da",
  [Tile.Sofa]: "#3a3d42",
  [Tile.TvStand]: "#7a7f87",
  [Tile.TableWhite]: "#f5f0dc",
  [Tile.Desk]: "#8a6a3a",
  [Tile.TeacherDesk]: "#6b4a2e",
  [Tile.DoorDst]: "#5a3a20",
  [Tile.GlassWall]: "#a8d8e8",
  [Tile.Chair]: "#4a6b7a",
  [Tile.LoungeTable]: "#b8b0a0",
  [Tile.ButcherCounter]: "#c94f4f",
  [Tile.DoorBoucherie]: "#5a3a20",
  [Tile.MeatFridge]: "#9fb4c2",
  [Tile.DinerTable]: "#c9a06a",
  [Tile.DoorRotomagus]: "#5a3a20"
};

export const SOLID_TILES: ReadonlySet<Tile> = new Set([
  Tile.Water,
  Tile.House,
  Tile.Rock,
  Tile.Wall,
  Tile.Reef,
  Tile.Tree,
  Tile.Hedge,
  Tile.DoorClosed,
  Tile.WallWhite,
  Tile.Sofa,
  Tile.TvStand,
  Tile.TableWhite,
  Tile.Desk,
  Tile.TeacherDesk,
  Tile.GlassWall,
  Tile.Chair,
  Tile.LoungeTable,
  Tile.ButcherCounter,
  Tile.MeatFridge,
  Tile.DinerTable
]);

/** Tuiles qui déclenchent une transition quand Poulpette marche dessus. */
export const PORTAL_TILES: ReadonlySet<Tile> = new Set([
  Tile.Door,
  Tile.DoorApartment,
  Tile.DoorEsigelec,
  Tile.DoorDst,
  Tile.DoorBoucherie,
  Tile.DoorRotomagus,
  Tile.Exit,
  Tile.Boat
]);

/** Multiplicateur de vitesse du joueur selon la tuile (haut-fonds ralentissants). */
export const TILE_SPEED: Partial<Record<Tile, number>> = {
  [Tile.Shallow]: 0.72
};

/** Verrou après une transition, pour éviter les allers-retours en boucle (s). */
export const PORTAL_LOCK = 0.4;
