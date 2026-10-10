export const TILE = 32; // taille d'une tuile en unités monde
export const VISIBLE_TILES_Y = 10; // hauteur visible cible (en tuiles), arrondie au zoom entier le plus proche

export const GAME_VERSION = "0.4.0-beta1";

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
  DoorRotomagus = 37,
  // Bus (fin de Normandie / Luxembourg-Ville)
  /**
   * Portail (non solide) vers la carte du monde, comme `Tile.Boat` mais pour
   * le trajet en bus. Posé en Normandie une fois Dédé rencontré au Rotomagus
   * (`Normandie.ts::unlockBus`) et à demeure à la Gare centrale de
   * Luxembourg-Ville (`LuxembourgVille.ts`), pour le retour.
   */
  Bus = 38,
  // Luxembourg-Ville
  /** Sol pavé de Luxembourg-Ville : équivalent de `Tile.Grass` pour cette carte. */
  Pavement = 39,
  /** Portail (non solide) vers l'intérieur de Clausen, en Luxembourg-Ville. Ouvert dès le début (pas de verrou). */
  DoorClausen = 40,
  /** Portail (non solide) vers l'intérieur de l'Appartement miteux, en Luxembourg-Ville. Débloqué une fois la clé de l'appartement récupérée (voir `LuxembourgVille.ts::unlockAppartementMiteux`). */
  DoorAppartementMiteux = 41,
  // Intérieur de Clausen
  /** Comptoir du bar : solide, barre la pièce (l'arrière-comptoir n'est jamais accessible, comme `Tile.ButcherCounter`). */
  BarCounter = 42,
  /** Alambic en cuivre, au milieu du bar : solide, décoratif. */
  CopperStill = 43,
  /** Table au fond du bar : solide, tapable (la clé de l'appartement y est trouvée). */
  BackTable = 44,
  // Intérieur de l'Appartement miteux (entrée/cuisine)
  /** Coin cuisine minuscule et sale : solide, tapable (texte d'ambiance seulement). */
  DirtyKitchen = 45,
  /** Portail (non solide) vers la chambre de l'Appartement miteux. */
  DoorChambre = 46,
  // Intérieur de l'Appartement miteux (chambre)
  /** Lit sans drap : solide, décoratif. */
  BareBed = 47,
  /** Bureau de la chambre : solide, tapable (la note « Stage terminé ! » y est trouvée). */
  StudyDesk = 48,
  /** Façade de l'Appartement miteux, rose vu de l'extérieur (demande explicite) : variante colorée de `Tile.House`. */
  HouseMiteux = 49,
  // DLR (Allemagne)
  /** Route pour voitures (bande nord-sud à l'ouest de DLR) : praticable, mais c'est le terrain du Chariot fou. */
  Road = 50,
  /** Dalles de béton : équivalent de `Tile.Grass` / `Tile.Pavement` pour DLR. */
  Concrete = 51,
  /** Mur de béton brut : façade des bâtiments de DLR et murs des intérieurs du labo. */
  ConcreteWall = 52,
  /** Portail (non solide) vers le Laboratoire mécatronique. Ouvert dès le début. */
  DoorLabo = 53,
  /** Portail (non solide) vers l'AirBnb humide. Débloqué une fois la clé récupérée (voir `Dlr.ts::unlockAirbnbHumide`). */
  DoorAirbnb = 54,
  /** Table de pique-nique : solide, tapable (la clé de l'AirBnb humide y est trouvée). */
  PicnicTable = 55,
  // Intérieur du Laboratoire mécatronique
  /** Bande jaune de sécurité peinte au sol : non solide, purement visuelle. */
  SafetyStripe = 56,
  /** Grand bras robotique (2×2 tuiles) : solide. */
  RobotArm = 57,
  /** Imprimante 3D : solide, contre le mur. */
  Printer3D = 58,
  /** Tableau blanc plein de formules : solide, contre le mur. */
  Whiteboard = 59,
  /** Vitrine avec un Kehrbot démonté : solide, tapable (texte d'ambiance). */
  DisplayCase = 60,
  /** Cafetière allemande : solide, tapable (texte d'ambiance). */
  CoffeeMaker = 61,
  // Intérieur de l'AirBnb humide
  /** Sol détrempé de l'AirBnb humide : non solide. */
  DampFloor = 62,
  /** Mur moisi de l'AirBnb humide : solide. */
  DampWall = 63,
  /** Bureau de l'AirBnb humide : solide, tapable (le PC avec Minecraft y est trouvé). */
  PcDesk = 64,
  // Audun-le-Tiche (Lorraine, post-ère minière)
  /** Terre rougeâtre (clin d'œil au minerai de fer de la « minette ») : praticable. */
  RedEarth = 65,
  /** Tronc de mirabellier du verger : solide, feuillage dessiné par le jeu. */
  Mirabellier = 66,
  /** Mur de brique : façade des bâtiments d'Audun-le-Tiche et ceinture de la ville. */
  BrickWall = 67,
  /** Portail (non solide) vers l'Entrée de l'immeuble du Dernier appartement. Ouvert dès le début. */
  DoorDernierApp = 68,
  /** Portail (non solide) vers le Carrefour (le magasin). Ouvert dès le début. */
  DoorCarrefour = 69,
  // Intérieur du Dernier appartement
  /** Rangée de boîtes aux lettres de l'entrée : solide, tapable (une seule boîte s'ouvre). */
  Mailboxes = 70,
  /** Cartons empilés : solide, décoratif. */
  Cardboard = 71,
  // Intérieur du Carrefour
  /** Rayon de magasin : solide, décoratif. */
  Shelf = 72,
  /** Rayon jardinerie : solide, tapable (le Plant de tomate cerise y est pris). */
  GardenRack = 73,
  // Port de Sóller (Majorque)
  /** Pavé chaud de la promenade : équivalent de `Tile.Pavement` pour Port de Sóller. */
  WarmPavement = 74,
  /** Façade ocre aux volets verts : bâtiments de Port de Sóller. */
  OchreWall = 75,
  /** Portail (non solide) vers l'Hôtel 5 étoiles. Posé à la place d'un `DoorClosed` une fois la paëlla récupérée (voir `Soller.ts::unlockHotel`). */
  DoorHotel = 76,
  /** Portail (non solide) vers le Restaurant de paëlla. Ouvert dès l'arrivée. */
  DoorRestaurant = 77,
  /** Portail (non solide), du hall de l'Hôtel vers la chambre 44 (l'unique porte qui s'ouvre). */
  DoorChambre44 = 78,
  /** Marbre du hall de l'Hôtel 5 étoiles : non solide. */
  MarbleFloor = 79,
  /** Table du restaurant avec la paëlla de poulet : solide, tapable. */
  PaellaTable = 80,
  /** Immense poêle à paëlla de la cuisine ouverte : solide, décoratif. */
  PaellaPan = 81,
  // Entrée de l'immeuble d'Audun-le-Tiche
  /** Porte d'ascenseur en panne : solide, tapable (« Hors service »). */
  ElevatorDoor = 82,
  /**
   * Départ d'un escalier : portail (non solide). Dans l'immeuble d'Audun-le-Tiche
   * il mène au Dernier appartement ; dans la maison de la Moselle, la
   * destination est lue dans `GameMap.links` (salon <-> couloir).
   */
  DoorStairs = 83,
  // Est de la Moselle frontalière (dernière carte)
  /** Porte d'entrée de la maison de chatChoux et Choupisson (mur sud) : portail (non solide) vers le salon. */
  DoorMoselle = 84,
  /** Porte intérieure de la maison (couloir -> pièces, salon -> jardin) : portail (non solide), destination dans `GameMap.links`. */
  DoorRoom = 85,
  /** Façade crème de la maison de chatChoux et Choupisson : solide. */
  HouseMoselle = 86,
  /** Éléments de cuisine (cuisine ouverte du salon, cuisine d'extérieur, vasques) : solide. */
  KitchenUnit = 87,
  /** Baignoire de la salle de bain : solide. */
  Bathtub = 88,
  /** Douche de la salle de bain : solide. */
  Shower = 89,
  /** Tapis bleu mer de la chambre de Poulpette : non solide. */
  SeaRug = 90,
  /** Trampoline du jardin : solide, décoratif. */
  Trampoline = 91,
  /** Chemin de terre battue de la Moselle : non solide. */
  DirtPath = 92,
  /** Renault Captur grise, garée devant la maison : solide, décor non tapable. */
  CarGrey = 93,
  /** Peugeot 208 anthracite, garée devant la maison : solide, décor non tapable. */
  CarAnthracite = 94,
  // Potager du jardin de la Moselle (décor d'ambiance, rien à ramasser)
  /** Clôture basse du potager (piquets et lisses de bois sur herbe) : solide, décor. */
  GardenFence = 95,
  /** Carré surélevé de tomates (rouges, avec tuteurs) : solide, décor. */
  VegTomato = 96,
  /** Carré surélevé de salades (pommes vert clair) : solide, décor. */
  VegSalad = 97,
  /** Carré surélevé de carottes (fanes vertes, collets orange) : solide, décor. */
  VegCarrot = 98,
  /** Carré surélevé de haricots grimpants (piquets en tipi) : solide, décor. */
  VegBeans = 99,
  /** Brouette posée près du potager : solide, décor. */
  Wheelbarrow = 100,
  /** Arrosoir posé près du potager : solide, décor. */
  WateringCan = 101,
  // Est de la Moselle : pont sur la rivière
  /** Tablier de planches du pont de la Moselle : non solide, sans ralentissement (contrairement à `Shallow`). */
  Bridge = 102,
  // Port de Sóller : stand de glace extérieur
  /** Stand de glace « Gelats Sóller » (2 tuiles, sur la promenade) : solide, auvent et vitrine posés par le moteur (sprite ou placeholder). */
  IceStand = 103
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
  [Tile.DoorRotomagus]: "#5a3a20",
  [Tile.Bus]: "#4a5a78",
  [Tile.Pavement]: "#9a9488",
  [Tile.DoorClausen]: "#5a3a20",
  [Tile.DoorAppartementMiteux]: "#5a3a20",
  [Tile.BarCounter]: "#7a4a2a",
  [Tile.CopperStill]: "#b8763f",
  [Tile.BackTable]: "#8a6a4a",
  [Tile.DirtyKitchen]: "#6a7a5a",
  [Tile.DoorChambre]: "#5a3a20",
  [Tile.BareBed]: "#7a7368",
  [Tile.StudyDesk]: "#5a4a38",
  [Tile.HouseMiteux]: "#d98fb0",
  [Tile.Road]: "#4a4d52",
  [Tile.Concrete]: "#b9b7ae",
  [Tile.ConcreteWall]: "#8c8e8f",
  [Tile.DoorLabo]: "#3d4a55",
  [Tile.DoorAirbnb]: "#3d4a55",
  [Tile.PicnicTable]: "#a8763e",
  [Tile.SafetyStripe]: "#b9b7ae", // socle béton ; la bande jaune est dessinée par-dessus (Game.drawMap)
  [Tile.RobotArm]: "#d9622b",
  [Tile.Printer3D]: "#5f6b75",
  [Tile.Whiteboard]: "#f4f4ef",
  [Tile.DisplayCase]: "#9fc6d6",
  [Tile.CoffeeMaker]: "#6b4a3a",
  [Tile.DampFloor]: "#7e968f",
  [Tile.DampWall]: "#4f6a64",
  [Tile.PcDesk]: "#6a5a48",
  [Tile.RedEarth]: "#a8553a",
  [Tile.Mirabellier]: "#6b4a2a",
  [Tile.BrickWall]: "#9a4e3c",
  [Tile.DoorDernierApp]: "#4a2e24",
  [Tile.DoorCarrefour]: "#3a5a8a",
  [Tile.Mailboxes]: "#7e8a94",
  [Tile.Cardboard]: "#b58a55",
  [Tile.Shelf]: "#8a9aa6",
  [Tile.GardenRack]: "#5aa05a",
  [Tile.WarmPavement]: "#dcc8a0",
  [Tile.OchreWall]: "#d9a24e",
  [Tile.DoorHotel]: "#6a3a2a",
  [Tile.DoorRestaurant]: "#3f7a4a",
  [Tile.DoorChambre44]: "#6a3a2a",
  [Tile.MarbleFloor]: "#ece6da",
  [Tile.PaellaTable]: "#e8d8a8",
  [Tile.PaellaPan]: "#6a6a6a",
  [Tile.ElevatorDoor]: "#8f9ba3",
  [Tile.DoorStairs]: "#8a7a66",
  [Tile.DoorMoselle]: "#6a4a2e",
  [Tile.DoorRoom]: "#8a6a44",
  [Tile.HouseMoselle]: "#eadfc2",
  [Tile.KitchenUnit]: "#c4c9cf",
  [Tile.Bathtub]: "#eef5f7",
  [Tile.Shower]: "#9ed0e0",
  [Tile.SeaRug]: "#3f9fb8",
  [Tile.Trampoline]: "#2b2f36",
  [Tile.DirtPath]: "#c9a878",
  [Tile.CarGrey]: "#8e9296",
  [Tile.CarAnthracite]: "#3b3f44",
  [Tile.GardenFence]: "#5aa84e", // herbe ; piquets et lisses dessinés par Game.drawMap
  [Tile.VegTomato]: "#5b3d27", // terre brune ; cadre de bois et cultures dessinés par Game.drawMap
  [Tile.VegSalad]: "#5b3d27",
  [Tile.VegCarrot]: "#5b3d27",
  [Tile.VegBeans]: "#5b3d27",
  [Tile.Wheelbarrow]: "#5aa84e", // herbe ; caisse et roue dessinées par Game.drawMap
  [Tile.WateringCan]: "#5aa84e",
  [Tile.Bridge]: "#a8763e", // planches ; joints et rambardes dessinés par Game.drawMap
  [Tile.IceStand]: "#f3e2bd" // socle crème ; auvent et vitrine dessinés par Game.drawGlaceStand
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
  Tile.DinerTable,
  Tile.BarCounter,
  Tile.CopperStill,
  Tile.BackTable,
  Tile.DirtyKitchen,
  Tile.BareBed,
  Tile.StudyDesk,
  Tile.HouseMiteux,
  Tile.ConcreteWall,
  Tile.PicnicTable,
  Tile.RobotArm,
  Tile.Printer3D,
  Tile.Whiteboard,
  Tile.DisplayCase,
  Tile.CoffeeMaker,
  Tile.DampWall,
  Tile.PcDesk,
  Tile.Mirabellier,
  Tile.BrickWall,
  Tile.Mailboxes,
  Tile.Cardboard,
  Tile.Shelf,
  Tile.GardenRack,
  Tile.OchreWall,
  Tile.PaellaTable,
  Tile.PaellaPan,
  Tile.ElevatorDoor,
  Tile.HouseMoselle,
  Tile.KitchenUnit,
  Tile.Bathtub,
  Tile.Shower,
  Tile.Trampoline,
  Tile.CarGrey,
  Tile.CarAnthracite,
  Tile.GardenFence,
  Tile.VegTomato,
  Tile.VegSalad,
  Tile.VegCarrot,
  Tile.VegBeans,
  Tile.Wheelbarrow,
  Tile.WateringCan,
  Tile.IceStand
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
  Tile.Boat,
  Tile.Bus,
  Tile.DoorClausen,
  Tile.DoorAppartementMiteux,
  Tile.DoorChambre,
  Tile.DoorLabo,
  Tile.DoorAirbnb,
  Tile.DoorDernierApp,
  Tile.DoorCarrefour,
  Tile.DoorHotel,
  Tile.DoorRestaurant,
  Tile.DoorChambre44,
  Tile.DoorStairs,
  Tile.DoorMoselle,
  Tile.DoorRoom
]);

/** Multiplicateur de vitesse du joueur selon la tuile (haut-fonds ralentissants). */
export const TILE_SPEED: Partial<Record<Tile, number>> = {
  [Tile.Shallow]: 0.72
};

/** Verrou après une transition, pour éviter les allers-retours en boucle (s). */
export const PORTAL_LOCK = 0.4;
