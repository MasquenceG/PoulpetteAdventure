import { Tile, TILE } from "../constants";
import { GameMap } from "./GameMap";

/** Largeur de la bande de mer (eau profonde) au nord, avant la plage. */
const SEA_ROWS = 8;

/**
 * Bâtiments posés en dur (bornes de tuiles incluses). Nom affiché au-dessus
 * du bâtiment en jeu (voir `Game.ts::drawMap`) — utile au joueur comme au
 * pixel-artist pour savoir quel bloc deviendra quel bâtiment.
 */
const BUILDINGS: ReadonlyArray<{ name: string; x0: number; y0: number; x1: number; y1: number }> = [
  { name: "Premier appartement", x0: 27, y0: 23, x1: 31, y1: 26 },
  { name: "ESIGELEC", x0: 25, y0: 13, x1: 31, y1: 16 },
  { name: "Rotomagus", x0: 46, y0: 12, x1: 51, y1: 15 },
  { name: "Boucherie de Yoann", x0: 6, y0: 33, x1: 10, y1: 36 }
];

/**
 * Normandie — troisième carte, très grande. Mer des Bulles au nord (même mer
 * que l'île des Guilis et l'île du Dodo), bocage normand sur les trois autres
 * bords. Les bâtiments (Premier appartement, ESIGELEC, Rotomagus, Boucherie
 * de Yoann) sont posés en dur, sans intérieur pour l'instant (voir
 * GAME_DESIGN.md, section 4) ; seules les Vaches (`Game.ts::populateNormandie`)
 * peuplent la carte de PNJ pour le moment.
 */
export class Normandie extends GameMap {
  readonly id = "normandie";
  readonly displayName = "Normandie";

  /** Point d'apparition par défaut : prairie ouverte au nord-ouest. */
  readonly spawn = { x: 14 * TILE, y: 12 * TILE };
  readonly respawn = { x: 14 * TILE, y: 12 * TILE };

  /** Bout du ponton, au nord : embarquement sur Le Bato vers les autres cartes. */
  readonly boatSpot = { x: 30.5 * TILE, y: SEA_ROWS * TILE };

  /**
   * Note sur la table de l'appartement vide de ChatChoux et Choupisson
   * (« Diplôme ESIGELEC »), juste au sud du bâtiment — il n'y a pas de
   * vraie pièce intérieure modélisée pour l'instant.
   */
  readonly appartementNote = { x: 29 * TILE, y: 27 * TILE };

  /**
   * Nom, étiquette (au-dessus du toit) et porte (mur sud) de chaque
   * bâtiment — dérivés des mêmes bornes que `generate()` pour ne jamais
   * dériver l'un de l'autre.
   */
  readonly buildings: ReadonlyArray<{ name: string; labelX: number; labelY: number; doorX: number; doorY: number }> =
    BUILDINGS.map((b) => {
      const doorCol = Math.floor((b.x0 + b.x1) / 2);
      return {
        name: b.name,
        labelX: ((b.x0 + b.x1) / 2) * TILE,
        labelY: b.y0 * TILE,
        doorX: (doorCol + 0.5) * TILE,
        doorY: (b.y1 + 0.5) * TILE
      };
    });

  /**
   * Pâture des Vaches : 3 points de départ, et la zone où elles errent sans
   * jamais en sortir. `Npc.update()` borne le *centre* du PNJ, pas son
   * contour : les bornes retranchent donc `Npc.radius` (12) et une petite
   * marge à la tuile intérieure la plus proche des haies (41-54, 33-40),
   * pour qu'aucune Vache ne se dessine jamais par-dessus la clôture.
   */
  readonly cowPasture = {
    wander: { x0: 41 * TILE + 16, y0: 33 * TILE + 16, x1: 55 * TILE - 16, y1: 41 * TILE - 16, speed: 14 },
    spots: [
      { x: 44 * TILE, y: 35 * TILE },
      { x: 50 * TILE, y: 37 * TILE },
      { x: 47 * TILE, y: 39 * TILE }
    ]
  };

  constructor() {
    super(60, 44);
    this.generate();
  }

  private generate(): void {
    // Terre partout sauf la bande de mer au nord (les lignes 0..SEA_ROWS-1
    // restent Tile.Water, valeur par défaut du constructeur de GameMap).
    for (let y = SEA_ROWS + 1; y < this.height; y++) {
      for (let x = 0; x < this.width; x++) this.set(x, y, Tile.Grass);
    }
    // Plage de transition entre la mer et le bocage
    for (let x = 0; x < this.width; x++) this.set(x, SEA_ROWS, Tile.Sand);

    // Ponton et Le Bato (dans la mer, au nord) : embarquement pour repartir
    // vers les autres cartes. Pas de carte peinte pour cette carte : la
    // seule tuile Tile.Boat suffit au portail, sans boatZone. Le Bato est
    // posé un cran plus loin dans l'eau que le ponton (SEA_ROWS - 4), pas
    // sur la plage (SEA_ROWS) : la plage n'est qu'une bande de transition,
    // pas un point d'amarrage.
    for (let y = SEA_ROWS - 3; y < SEA_ROWS; y++) this.set(30, y, Tile.Pontoon);
    this.set(30, SEA_ROWS - 4, Tile.Boat);

    // Haies de bocage : referment la carte sur ses trois bords non côtiers
    for (let y = SEA_ROWS; y < this.height; y++) {
      this.set(0, y, Tile.Hedge);
      this.set(this.width - 1, y, Tile.Hedge);
    }
    for (let x = 0; x < this.width; x++) this.set(x, this.height - 1, Tile.Hedge);

    // Bâtiments : posés en dur (aucune fonction de gameplay pour l'instant),
    // chacun avec une porte décorative au centre du mur sud (Tile.DoorClosed :
    // solide, pas de portail — pas d'intérieur modélisé pour ces bâtiments).
    for (const b of BUILDINGS) {
      this.fillRect(b.x0, b.y0, b.x1, b.y1, Tile.House);
      this.addDoor(b.x0, b.x1, b.y1);
    }

    // Champ à Vaches, sud-est : enclos de haies avec une entrée, assez grand
    // pour que les 3 Vaches (voir Game.ts::populateNormandie) puissent s'y
    // balader sans se marcher dessus, sans jamais en sortir.
    for (let x = 40; x <= 55; x++) {
      if (x < 46 || x > 48) this.set(x, 32, Tile.Hedge); // haut, avec une entrée
      this.set(x, 41, Tile.Hedge); // bas
    }
    for (let y = 32; y <= 41; y++) {
      this.set(40, y, Tile.Hedge); // gauche
      this.set(55, y, Tile.Hedge); // droite
    }

    // Petit verger de pommiers, à l'écart des bâtiments et des enclos
    for (const [x, y] of [
      [16, 32], [17, 32], [18, 32],
      [16, 33], [17, 33], [18, 33],
      [16, 34], [18, 34]
    ]) {
      this.set(x, y, Tile.Tree);
    }

    // Quelques rochers décoratifs dans le bocage
    this.set(37, 22, Tile.Rock);
    this.set(38, 22, Tile.Rock);
    this.set(20, 20, Tile.Rock);

    // Fleurs déterministes sur l'herbe, à l'échelle de la grande carte
    for (let i = 0; i < 70; i++) {
      const x = Math.floor((((i * 73) % 97) / 97) * this.width);
      const y = Math.floor((((i * 151) % 89) / 89) * this.height);
      if (this.get(x, y) === Tile.Grass) this.set(x, y, Tile.Flower);
    }

    // Bordure de la carte : plage puis eau peu profonde avant l'eau profonde
    this.addShallowShoreline();
  }

  /** Porte décorative au centre du mur sud d'un bâtiment (bornes x incluses). */
  private addDoor(x0: number, x1: number, southY: number): void {
    this.set(Math.floor((x0 + x1) / 2), southY, Tile.DoorClosed);
  }

  /** Remplit un rectangle de tuiles (bornes incluses). */
  private fillRect(x0: number, y0: number, x1: number, y1: number, t: Tile): void {
    for (let y = y0; y <= y1; y++) {
      for (let x = x0; x <= x1; x++) this.set(x, y, t);
    }
  }
}
