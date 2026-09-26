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
   * bâtiment sans intérieur modélisé pour l'instant (bâtiments de
   * Normandie). À ne pas confondre avec `Tile.Door`, qui est LE portail
   * vers l'intérieur de la maison de Poulpette.
   */
  DoorClosed = 20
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
  [Tile.DoorClosed]: "#5a3a20"
};

export const SOLID_TILES: ReadonlySet<Tile> = new Set([
  Tile.Water,
  Tile.House,
  Tile.Rock,
  Tile.Wall,
  Tile.Reef,
  Tile.Tree,
  Tile.Hedge,
  Tile.DoorClosed
]);

/** Tuiles qui déclenchent une transition quand Poulpette marche dessus. */
export const PORTAL_TILES: ReadonlySet<Tile> = new Set([Tile.Door, Tile.Exit, Tile.Boat]);

/** Multiplicateur de vitesse du joueur selon la tuile (haut-fonds ralentissants). */
export const TILE_SPEED: Partial<Record<Tile, number>> = {
  [Tile.Shallow]: 0.72
};

/** Verrou après une transition, pour éviter les allers-retours en boucle (s). */
export const PORTAL_LOCK = 0.4;
