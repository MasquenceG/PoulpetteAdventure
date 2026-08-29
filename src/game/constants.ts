export const TILE = 32; // taille d'une tuile en unités monde
export const VISIBLE_TILES_Y = 10; // hauteur visible cible (en tuiles)

export const GAME_VERSION = "0.2.0-alpha1";

// Types de tuiles
export enum Tile {
  Water = 0,
  Sand = 1,
  Grass = 2,
  Flower = 3,
  House = 4,
  Pontoon = 5,
  Rock = 6
}

export const TILE_COLORS: Record<Tile, string> = {
  [Tile.Water]: "#2a6db5",
  [Tile.Sand]: "#e8d28a",
  [Tile.Grass]: "#5aa84e",
  [Tile.Flower]: "#6cb85e",
  [Tile.House]: "#8a5a33",
  [Tile.Pontoon]: "#a3763f",
  [Tile.Rock]: "#8d9299"
};

export const SOLID_TILES: ReadonlySet<Tile> = new Set([Tile.Water, Tile.House, Tile.Rock]);
