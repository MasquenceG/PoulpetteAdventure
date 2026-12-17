import {
  GAME_VERSION,
  PORTAL_LOCK,
  PORTAL_TILES,
  SOLID_TILES,
  TILE,
  TILE_COLORS,
  Tile,
  VISIBLE_TILES_Y
} from "./constants";
import { GameMap, type MapLink } from "./world/GameMap";
import { GuilisIsland } from "./world/GuilisIsland";
import { DodoIsland } from "./world/DodoIsland";
import { HomeInterior } from "./world/HomeInterior";
import { Normandie } from "./world/Normandie";
import { ApartmentInterior } from "./world/ApartmentInterior";
import { EsigelecHallInterior } from "./world/EsigelecHallInterior";
import { DevoirSurveilleInterior } from "./world/DevoirSurveilleInterior";
import { BoucherieInterior } from "./world/BoucherieInterior";
import { RotomagusInterior } from "./world/RotomagusInterior";
import { LuxembourgVille, LUXEMBOURG_MONSTER_SPAWNS } from "./world/LuxembourgVille";
import { ClausenBarInterior } from "./world/ClausenBarInterior";
import { AppartementMiteuxInterior } from "./world/AppartementMiteuxInterior";
import { AppartementMiteuxChambreInterior } from "./world/AppartementMiteuxChambreInterior";
import { AMBIANCE_DECORS } from "./world/Decors";
import { Dlr, DLR_DECORS, DLR_MONSTER_SPAWNS, type DlrDecorId } from "./world/Dlr";
import { LaboMecatroniqueInterior } from "./world/LaboMecatroniqueInterior";
import { AirbnbHumideInterior } from "./world/AirbnbHumideInterior";
import { Audun, AUDUN_MONSTER_SPAWNS } from "./world/Audun";
import { DernierAppartementInterior } from "./world/DernierAppartementInterior";
import { ImmeubleAudunInterior } from "./world/ImmeubleAudunInterior";
import { CarrefourInterior } from "./world/CarrefourInterior";
import { BoulangerieAudunInterior } from "./world/BoulangerieAudunInterior";
import { Soller, SOLLER_MONSTER_SPAWNS } from "./world/Soller";
import { HotelSollerInterior } from "./world/HotelSollerInterior";
import { Chambre44Interior } from "./world/Chambre44Interior";
import { RestaurantPaellaInterior } from "./world/RestaurantPaellaInterior";
import { Moselle, MOSELLE_CARS, MOSELLE_CAR_TAPS, type MoselleCarId } from "./world/Moselle";
import { MAISON_OBJETS } from "./world/MaisonObjets";
import {
  BureauMoselleInterior,
  ChambreCoupleInterior,
  ChambrePoulpetteInterior,
  CouloirMoselleInterior,
  DeuxiemeChambreInterior,
  JardinMoselleInterior,
  SalleDeBainInterior,
  SalonMoselleInterior
} from "./world/MoselleInterieurs";
import { ATTACK_MIN_DOT, ATTACK_REACH, Player } from "./entities/Player";
import { Npc } from "./entities/Npc";
import { Monster, MONSTER_KINDS, type MonsterKindId } from "./entities/Monster";
import { BubblePool } from "./entities/Bubble";
import { TouchControls } from "./input/TouchControls";
import { DialogueBox } from "./ui/DialogueBox";
import { InventoryPanel } from "./ui/InventoryPanel";
import { WorldMapPanel } from "./ui/WorldMapPanel";
import { HousePanel } from "./ui/HousePanel";
import {
  FRAME_CORNER,
  FRAME_PERIOD,
  UI_PX,
  UiSkinCache,
  setUiDensity,
  snapFrameLen,
  snapFrameLenUp,
  toDevice,
  uiBegin,
  uiBlit,
  uiEnd,
  uiLen
} from "./ui/UiPixels";
import { Audio } from "./audio";
import { FIN_SCENE, MAP_MUSIC, TITRE_SCENE } from "./audio/scenes";
import { TitleScreen } from "./ui/TitleScreen";
import { AvantPlan } from "./render/AvantPlan";
import { SPRITES, SpriteBank, type SpriteId } from "./render/Sprites";
import { CutoutBank } from "./render/CutoutBank";
import { CUTOUT_RIGS } from "./render/rigs/poulpette";
import { DEBUG, DEBUG_SIGNAL_KEY, DEBUG_STORAGE_KEY, cheatsActive } from "./debug";
import {
  BOULANGERIE_MIRABELLES,
  DLR_CHARIOTS,
  DLR_KEHRBOTS,
  GLACIER_TOURISTES,
  SaveManager,
  type AudunQuest,
  type BoulangerieQuest,
  type DlrQuest,
  type GlacierQuest,
  type LuxembourgQuest,
  type MajorqueQuest,
  type MapId,
  type MoselleQuest,
  type NormandyQuest,
  type SaveData,
  type VoyageQuest,
  type WelcomeQuest
} from "./save/SaveManager";
import { ITEMS, addItem, removeItem, type Inventory, type ItemId } from "./items";
import { HOUSE_MAX_LEVEL, HOUSE_UPGRADES } from "./stats";
// Tous les textes affichés vivent dans ./text (un fichier par carte, voir LISEZ-MOI.md)
import {
  // guilis.ts
  BOAT_DEPART,
  BOAT_LOCKED,
  HINT_ASK_MARMOTTE,
  HINT_NAP_DONE,
  HINT_NORMANDIE_UNLOCKED,
  HINT_QUEST_VOYAGE_REWARD,
  HINT_QUEST_VOYAGE_START,
  HINT_QUEST_WELCOME_REWARD,
  HINT_QUEST_WELCOME_START,
  HINT_WORKBENCH_PAUSED,
  HOME_AMBIANCE,
  HOME_AMBIANCE_UPGRADED,
  MARMOTTE_DONE,
  MARMOTTE_ESIGELEC_REMINDER,
  MARMOTTE_INTRO,
  MARMOTTE_IN_PROGRESS,
  MARMOTTE_MISSING_SUGAR,
  MARMOTTE_NORMANDIE_REMINDER,
  MARMOTTE_PHOTO_HINT,
  MARMOTTE_PHOTO_REMINDER,
  MARMOTTE_TURN_IN,
  MARMOTTE_VOYAGE_PROGRESS,
  MARMOTTE_VOYAGE_START,
  MARMOTTE_VOYAGE_TURN_IN,
  MARMOTTE_WHEREABOUTS,
  NAME_MARMOTTE,
  PHOTO_ACTIVE_LOOP,
  PHOTO_FLAVOR,
  PHOTO_MEMORY,
  TITLE_BATO,
  TITLE_MAISON,
  TITLE_PHOTO,
  hintCatsKilled,
  // dodo.ts
  CHOUETTE_DONE,
  CHOUETTE_INTRO,
  CHOUETTE_PROGRESS,
  CHOUETTE_TURN_IN,
  HINT_BRING_SUGAR_HOME,
  HINT_DEFEAT_DODO,
  HINT_FIND_CHOUETTE,
  HINT_SUGAR_GARDEN,
  NAME_CHOUETTE,
  hintSugarCount,
  // normandie.ts
  BUILDING_DOOR_LOCKED,
  BUS_DEPART,
  DEDE_INTRO,
  DEDE_REPEAT,
  DST_MATH_FOUND,
  DST_MATH_REPEAT,
  GEOFFREY_INTRO,
  GEOFFREY_REPEAT,
  HINT_NORMANDIE_BUS_APPEARED,
  HINT_NORMANDIE_GO_APARTMENT,
  HINT_NORMANDIE_GO_ESIGELEC,
  MAP_NAME_NORMANDIE,
  NAME_DEDE,
  NAME_GEOFFREY,
  NAME_VACHE,
  NAME_YOANN,
  NORMANDIE_ARRIVAL,
  NOTE_ESIGELEC,
  NOTE_ESIGELEC_REPEAT,
  TITLE_BUREAU_PROF,
  TITLE_NOTE_APPARTEMENT,
  VACHE_LINES,
  VACHE_MAIS_LINES,
  YOANN_INTRO,
  YOANN_REPEAT,
  // luxembourg.ts
  ALAMBIC_LINES,
  APPARTEMENT_LOCKED,
  CHAREL_LINES,
  DLR_HINT,
  HINT_BACK_TO_STATION,
  HINT_FIND_PETIT_CHOUPISSON,
  HINT_KEY_AND_JACKET_IN_BAG,
  HINT_LUXEMBOURG_GO_CLAUSEN,
  KEY_TABLE_FOUND,
  KEY_TABLE_REPEAT,
  KITCHEN_FLAVOR,
  LUXEMBOURG_ARRIVAL,
  MAP_NAME_LUXEMBOURG,
  NAME_CHAREL,
  NAME_PETIT_CHOUPISSON,
  PETIT_CHOUPISSON_INTRO,
  PETIT_CHOUPISSON_REPEAT,
  STUDY_NOTE_FOUND,
  STUDY_NOTE_REPEAT,
  TITLE_ALAMBIC,
  TITLE_CUISINE,
  TITLE_NOTE_CHAMBRE,
  TITLE_PANNEAU_DEPARTS,
  TITLE_TABLE_DU_FOND,
  // dlr.ts
  AIRBNB_DOOR_HINT,
  AIRBNB_LOCKED,
  AUDUN_DEPART,
  CHRISTOF_INTRO,
  CHRISTOF_REPEAT,
  CHRISTOF_TURN_IN,
  DLR_ARRIVAL,
  DLR_DECOR_TEXT,
  AMBIANCE_TEXT,
  HINT_AIRBNB_KEY_IN_BAG,
  HINT_DLR_ALREADY_CLEAN,
  HINT_DLR_CLEANED,
  HINT_DLR_CLEAN_UP,
  HINT_DLR_GO_LABO,
  HINT_DLR_GO_TO_BUS,
  LABO_PROP_TEXT,
  MAP_NAME_DLR,
  NAME_CHRISTOF,
  PC_FOUND,
  PC_REPEAT,
  PICNIC_FOUND,
  PICNIC_REPEAT,
  TITLE_BUREAU_AIRBNB,
  TITLE_TABLE_PIQUE_NIQUE,
  christofReminder,
  hintChariots,
  hintKehrbots,
  // audun.ts
  AUDUN_ARRIVAL,
  BOULANGERE_DONE,
  BOULANGERE_IN_PROGRESS,
  BOULANGERE_INTRO,
  BOULANGERE_TURN_IN,
  HINT_BOULANGERIE_START,
  HINT_GOT_TARTE,
  HINT_MIRABELLES_ENOUGH,
  HINT_MIRABELLES_NUDGE,
  NAME_BOULANGERE,
  CARREFOUR_CASH,
  CARREFOUR_FOUND,
  CARREFOUR_REPEAT,
  ELEVATOR_BROKEN,
  HINT_AUDUN_GO_APARTMENT,
  HINT_GOT_HOTEL_LETTER,
  HINT_GOT_MAILBOX_KEY,
  LETTER_LINES,
  MAILBOX_EMPTY,
  MAILBOX_LOCKED,
  MAILBOX_OPEN,
  MAJORQUE_DEPART,
  MAP_NAME_AUDUN,
  NAME_PROPRIETAIRE,
  PROPRIETAIRE_AFTER,
  PROPRIETAIRE_BEFORE,
  PROPRIETAIRE_DURING,
  TITLE_ASCENSEUR,
  TITLE_BOITE_AUX_LETTRES,
  TITLE_CAISSE,
  TITLE_LETTRE_HOTEL,
  TITLE_RAYON_JARDINERIE,
  // soller.ts
  BEBE_POULPETTE_LINES,
  GLACIER_DONE,
  GLACIER_IN_PROGRESS,
  GLACIER_INTRO,
  GLACIER_TURN_IN,
  HINT_GLACIER_DONE,
  HINT_GLACIER_START,
  HINT_GOT_GLACE,
  NAME_GLACIER,
  STAND_NAME_GELATS,
  hintTouristes,
  HINT_SOLLER_GO_HOTEL,
  MAP_NAME_SOLLER,
  NAME_BEBE_POULPETTE,
  NAME_SERVEUSE,
  PAELLA_FOUND,
  PAELLA_REPEAT,
  SERVEUSE_BACK,
  SERVEUSE_FIRST,
  SERVEUSE_HELLO,
  SOLLER_ARRIVAL,
  TITLE_RESTAURANT,
  TITLE_TABLE,
  // moselle.ts
  FIN_TAP_HINT,
  FIN_WORD,
  MOSELLE_ARRIVEE_INDICE,
  MAISON_OBJET_MANQUANT,
  MAISON_OBJET_POSE,
  MAISON_OBJET_REPLIQUES,
  MOSELLE_BEBE_BOUCLE,
  MOSELLE_BEBE_LINES,
  MOSELLE_BOUCLE_COUPLE,
  MOSELLE_CAR_TEXT,
  MOSELLE_PETIT_BOUCLE,
  MOSELLE_PETIT_LINES,
  MOSELLE_SCENE,
  MOSELLE_TITRE_SCENE,
  NAME_CHATCHOUX,
  NAME_CHOUPISSON,
  // monstres.ts
  DEFEAT_TEXT,
  // interface.ts
  HINT_DEFEAT,
  HINT_SKILL_UNLOCKED,
  TITLE_BUS,
  TITLE_DOOR_LOCKED,
  bannerLevelUp,
  floatXp,
  hintApproachNpc,
  hintHouseUpgraded,
  hintItemGained
} from "./text";

const FIXED_DT = 1 / 60;
/** Clé de sessionStorage : le prochain démarrage saute l'écran titre (nouvelle partie, rechargement technique). */
const SKIP_TITLE_KEY = "poulpette_skip_titre";
/** Durée totale d'un fondu de transition (s), moitié pour assombrir, moitié pour éclaircir. */
const FADE_DURATION = 0.9;
const FADE_HALF = FADE_DURATION / 2;
/** Durée totale de l'effet de sieste (s), moitié pour s'endormir, moitié pour se réveiller. */
const SLEEP_DURATION = 1.4;
const SLEEP_HALF = SLEEP_DURATION / 2;
const AUTOSAVE_INTERVAL = 5; // secondes
const QUEST_TARGET = 3;
/** Taps sur le numéro de version (en bas à gauche) pour ouvrir /debug. */
const DEBUG_TAPS = 5;
const DEBUG_TAP_WINDOW = 3; // s
const VOYAGE_CASSONADE = 3;
// HUD pixel art (assets-src/ui/hud/, pixels d'interface) : mesures des sprites.
/** `ui_heart` : 15×14. */
const HEART_W = 15;
const HEART_H = 14;
/** `ui_hint` : bouts 12, piqûre de période 4 ; intérieur bleu nuit centré sur la ligne 12,5. */
const HINT_CAP = 12;
const HINT_PERIOD = 4;
const HINT_TEXT_ROW = 12.5;
/** Picto du Sac (`ui_tab_icons` frame 0) au bout d'un indice : 12×12. */
const HINT_ICON = 12;
/** `ui_picto` : cadenas (frame 0) et zzz (frame 1), posés dans le monde. */
const PICTO_LOCK = 0;
const PICTO_ZZZ = 1;

/** Planche de sprites correspondant à chaque tuile (celles qui en ont une). */
const TILE_SPRITES: Partial<Record<Tile, SpriteId>> = {
  [Tile.Grass]: "tile_grass",
  [Tile.Flower]: "tile_flower",
  [Tile.Sand]: "tile_sand",
  [Tile.Water]: "tile_water",
  [Tile.Rock]: "tile_rock",
  [Tile.Pontoon]: "tile_pontoon",
  [Tile.Shallow]: "tile_shallow",
  [Tile.Reef]: "tile_reef",
  [Tile.Moss]: "tile_moss",
  [Tile.Floor]: "tile_floor",
  [Tile.Wall]: "tile_wall",
  [Tile.Rug]: "tile_rug"
};

/**
 * Orientation de la tuile en (x, y), parmi les quatre miroirs possibles.
 *
 * Purement déterministe : la même case garde toujours la même orientation d'une
 * image à l'autre, sinon le sol scintillerait. Le brassage évite que le motif
 * ne se lise en damier ou en bandes.
 */
function tileVariant(x: number, y: number): number {
  const h = (x * 73856093) ^ (y * 19349663);
  return (h >>> 3) & 3;
}

/**
 * Centre vertical où dessiner l'arrêt de bus (`prop_bus`, plus haut qu'une
 * case) : le bas de son cadre tombe sur le bas de la case `Tile.Bus`, le haut
 * dépasse sur la case du dessus (vue 3/4, comme les toits des cartes peintes).
 */
function busDrawY(ty: number): number {
  return (ty + 1) * TILE - SPRITES.prop_bus.drawHeight / 2;
}

/**
 * Décalage vertical du centre de `prop_table_cle` (40×32) par rapport à
 * `ClausenBarInterior.keyTable` : le cadre couvre la carte de y 276 à 307,
 * plateau de marbre compris (voir assets-src/objets/table_cle/table_cle.lua).
 */
const KEY_TABLE_PROP_DY = -12;

/**
 * Décalage vertical du centre de `prop_pique_nique_cle` (28×22) par rapport à
 * `Dlr.picnicTable` : le cadre couvre la carte de y 446 à 467, plateau de la
 * table peinte compris (voir assets-src/objets/pique_nique_cle/).
 */
const PICNIC_KEY_PROP_DY = -7;

/**
 * Décalage vertical du centre de `prop_bureau_pc` (38×32) par rapport à
 * `AirbnbHumideInterior.deskPickup` : le cadre couvre la carte de y 50 à 81,
 * écran au-dessus du plateau (voir assets-src/objets/bureau_pc/bureau_pc.lua).
 */
const PC_DESK_PROP_DY = -14;

/**
 * Décalage vertical du centre de `prop_plant_tomate` (18×20) par rapport à
 * `CarrefourInterior.garden` (y 48) : le cadre couvre la carte de y 30 à 49,
 * bas du pot posé sur l'étagère basse peinte du rayon jardinerie (voir
 * assets-src/objets/plant_tomate/plant_tomate.lua).
 */
const PLANT_TOMATE_PROP_DY = -8;

/**
 * Décalage vertical du centre de `prop_paella` (32×22) par rapport à
 * `RestaurantPaellaInterior.paellaTable` (y 176) : le cadre couvre la carte de
 * y 152 à 173, poêle posée sur le dessous-de-plat peint au milieu de la table
 * (voir assets-src/objets/paella/paella.lua).
 */
const PAELLA_PROP_DY = -13;

/** Barques de pêcheurs sur la baie de Port de Sóller (x, y en tuiles, sur l'eau). */
const SOLLER_BOATS: ReadonlyArray<readonly [number, number]> = [
  [5, 8],
  [9, 17],
  [6, 27],
  [10, 36]
];

/** Décor placeholder de l'AirBnb humide : flaques (x, y en tuiles, rayons en unités) et moisissures (x, y en tuiles). */
const AIRBNB_PUDDLES: ReadonlyArray<readonly [number, number, number, number]> = [
  [4.6, 5.2, 34, 16],
  [9.2, 4.2, 22, 10],
  [6.4, 7.0, 26, 11],
  [11.4, 6.3, 20, 9]
];
const AIRBNB_MOLD: ReadonlyArray<readonly [number, number]> = [
  [1.2, 5.4],
  [1.4, 6.1],
  [12.7, 3.6],
  [12.5, 5.9],
  [5.3, 1.3],
  [8.8, 1.2]
];

/** Carte peinte par île : remplace les tuiles au rendu, jamais les collisions. */
const MAP_BACKGROUNDS: Partial<Record<MapId, SpriteId>> = {
  guilis: "map_guilis",
  dodo: "map_dodo",
  maison: "map_maison",
  normandie: "map_normandie",
  appartement: "map_appartement",
  esigelecHall: "map_esigelec_hall",
  devoirSurveille: "map_devoir_surveille",
  boucherie: "map_boucherie",
  rotomagus: "map_rotomagus",
  luxembourg: "map_luxembourg",
  clausenBar: "map_clausen_bar",
  appartementMiteux: "map_appartement_miteux",
  appartementMiteuxChambre: "map_appartement_miteux_chambre",
  laboMecatronique: "map_labo_mecatronique",
  airbnbHumide: "map_airbnb_humide",
  dlr: "map_dlr",
  audun: "map_audun",
  hallImmeuble: "map_hall_immeuble",
  dernierAppartement: "map_dernier_appartement",
  carrefour: "map_carrefour",
  soller: "map_soller",
  hotelSoller: "map_hotel_soller",
  chambre44: "map_chambre44",
  restaurantPaella: "map_restaurant_paella",
  boulangerieAudun: "map_boulangerie_audun",
  moselle: "map_moselle",
  salonMoselle: "map_salon_moselle",
  jardinMoselle: "map_jardin_moselle",
  couloirMoselle: "map_couloir_moselle",
  chambreCouple: "map_chambre_couple",
  chambrePoulpette: "map_chambre_poulpette",
  deuxiemeChambre: "map_deuxieme_chambre",
  bureauMoselle: "map_bureau_moselle",
  salleDeBain: "map_salle_de_bain"
};

/**
 * Intérieurs sans carte peinte : fond sombre autour de la pièce (plus petite
 * que l'écran), comme la maison de Poulpette.
 */
const DARK_BACKDROP_MAPS: ReadonlySet<MapId> = new Set<MapId>([
  "laboMecatronique",
  "airbnbHumide",
  "hallImmeuble",
  "dernierAppartement",
  "carrefour",
  "hotelSoller",
  "chambre44",
  "restaurantPaella",
  "boulangerieAudun",
  "salonMoselle",
  "jardinMoselle",
  "couloirMoselle",
  "chambreCouple",
  "chambrePoulpette",
  "deuxiemeChambre",
  "bureauMoselle",
  "salleDeBain"
]);

/** Planche de sprites par type de ressource ramassable. */
const NODE_SPRITES: Record<GatherNode["kind"], SpriteId> = {
  cassonade: "node_cassonade"
};

interface SpawnPoint {
  key: string; // « carte:index », clé de sauvegarde
  kind: MonsterKindId;
  x: number;
  y: number;
  monster: Monster | null;
  timer: number;
}

interface GatherNode {
  key: string; // « carte:type:index »
  kind: "cassonade";
  x: number;
  y: number;
}

interface FloatingText {
  x: number;
  y: number;
  text: string;
  ttl: number;
}

/** Durée (s) avant laquelle l'écran « Fin » ignore les taps (le mot a le temps d'apparaître). */
const FIN_TAP_DELAY = 3;
/** Durée (s) du fondu au noir de l'écran « Fin ». */
const FIN_FADE = 1.4;

export class Game {
  private ctx: CanvasRenderingContext2D;
  private width = 0;
  private height = 0;
  private scale = 1;
  private camera = { x: 0, y: 0 };

  private maps: {
    guilis: GuilisIsland;
    dodo: DodoIsland;
    maison: HomeInterior;
    normandie: Normandie;
    appartement: ApartmentInterior;
    esigelecHall: EsigelecHallInterior;
    devoirSurveille: DevoirSurveilleInterior;
    boucherie: BoucherieInterior;
    rotomagus: RotomagusInterior;
    luxembourg: LuxembourgVille;
    clausenBar: ClausenBarInterior;
    appartementMiteux: AppartementMiteuxInterior;
    appartementMiteuxChambre: AppartementMiteuxChambreInterior;
    dlr: Dlr;
    laboMecatronique: LaboMecatroniqueInterior;
    airbnbHumide: AirbnbHumideInterior;
    audun: Audun;
    hallImmeuble: ImmeubleAudunInterior;
    dernierAppartement: DernierAppartementInterior;
    carrefour: CarrefourInterior;
    soller: Soller;
    hotelSoller: HotelSollerInterior;
    chambre44: Chambre44Interior;
    restaurantPaella: RestaurantPaellaInterior;
    boulangerieAudun: BoulangerieAudunInterior;
    moselle: Moselle;
    salonMoselle: SalonMoselleInterior;
    jardinMoselle: JardinMoselleInterior;
    couloirMoselle: CouloirMoselleInterior;
    chambreCouple: ChambreCoupleInterior;
    chambrePoulpette: ChambrePoulpetteInterior;
    deuxiemeChambre: DeuxiemeChambreInterior;
    bureauMoselle: BureauMoselleInterior;
    salleDeBain: SalleDeBainInterior;
  };
  private currentMapId: MapId = "guilis";
  private map: GameMap;
  private player: Player;
  private npcs: Npc[] = [];
  private spawns: SpawnPoint[] = [];
  private nodes: GatherNode[] = [];
  private bubbles = new BubblePool();

  private controls: TouchControls;
  private dialogue = new DialogueBox();
  private inventoryPanel = new InventoryPanel();
  private worldMap = new WorldMapPanel();
  private housePanel = new HousePanel();
  private saveManager = new SaveManager();
  private audio = new Audio();
  private sprites = new SpriteBank();
  private cutouts = new CutoutBank();

  private inventory: Inventory = {};
  private welcome: WelcomeQuest = { stage: "none", kills: 0, shells: 0 };
  private voyage: VoyageQuest = { stage: "none", step: 0, gloutonets: 0, cassonade: 0 };
  private capNormandie: NormandyQuest = { stage: "none", step: 0 };
  private capLuxembourg: LuxembourgQuest = { stage: "none", step: 0 };
  private capDlr: DlrQuest = { stage: "none", step: 0, kehrbots: 0, chariots: 0 };
  private capAudun: AudunQuest = { stage: "none", step: 0 };
  private capMajorque: MajorqueQuest = { stage: "none", step: 0 };
  private capMoselle: MoselleQuest = { stage: "none", step: 0 };
  /** Quêtes facultatives : mirabelles de la Boulangère (Audun-le-Tiche) et terrasse du Glacier (Port de Sóller). */
  private boulangerie: BoulangerieQuest = { stage: "none", step: 0 };
  private glacier: GlacierQuest = { stage: "none", step: 0, touristes: 0 };
  /**
   * Écran « Fin » plein écran (fin du jeu) : ouvert à la fin de la scène du
   * salon, fermé par un tap. En mémoire seulement : jamais rejoué à la reprise
   * d'une sauvegarde. `at` = instant (`elapsed`) de son ouverture.
   */
  private endScreen: { open: boolean; at: number } = { open: false, at: 0 };
  /** Écran titre : le jeu est en pause tant qu'il est ouvert (voir `titleWanted`). */
  private readonly title = new TitleScreen();
  /** Les planches déclarées sont chargées (ou ont échoué) : l'écran titre peut s'afficher. */
  private spritesLoaded = false;
  private houseLevel = 1;
  private talkedTo = new Set<string>();
  private seenSkillToast = false;
  private boatUnlocked = false;
  /** Messages d'ambiance déjà vus : ils ne se rejouent jamais. */
  private seen = new Set<string>();
  /**
   * Décors tapables de DLR déjà lus pendant cette session de jeu. Volontairement
   * en mémoire seulement (rien dans la sauvegarde, pas de `firstTime`) : ces
   * textes d'ambiance se rejouent en version complète à chaque rechargement.
   */
  private dlrDecorSeen = new Set<DlrDecorId>();
  /** Voitures de la Moselle déjà lues pendant cette session (mémoire seule, comme `dlrDecorSeen`). */
  private moselleCarSeen = new Set<MoselleCarId>();
  /** Objets légendaires installés dans la maison de la Moselle (sauvegardés ; ils ne sont plus dans le Sac). */
  private maisonObjets = new Set<ItemId>();
  private nodesTaken: Record<string, number> = {};
  private spawnsKilled: Record<string, number> = {};
  private settings = { sound: true, vibration: true };

  private accumulator = 0;
  private lastTime = 0;
  private elapsed = 0;
  private autosaveTimer = 0;
  private portalLock = 0;
  /**
   * Un portail ne se redéclenche qu'après être sorti de sa tuile : évite la
   * boucle « carte du monde qui se rouvre » quand on reste posé sur le bateau.
   */
  private portalArmed = true;
  /** Poulpette est déjà près de la porte verrouillée de l'Appartement miteux (dialogue déjà montré). */
  private lockedDoorNear = false;
  /** Une sauvegarde est en attente (écrite par l'autosave, pas dans la frame). */
  private saveDirty = false;
  /** Transition en cours : fondu au noir (s restantes). */
  private fade = 0;
  private fadeAction: (() => void) | null = null;
  /** Sieste en cours : fondu bleuté + 💤 au-dessus du lit (s restantes). */
  private sleep = 0;
  private hint: { text: string; until: number; bagIcon: boolean } | null = null;
  /** Habillages pixel art mis en cache (bandeau d'indice, bannière de niveau). */
  private readonly hintSkin = new UiSkinCache();
  private readonly bannerSkin = new UiSkinCache();
  private banner: { text: string; until: number } | null = null;
  private mapTitle: { text: string; until: number } | null = null;
  private floatingTexts: FloatingText[] = [];
  /** Photo du cadre de la maison, chargée à la demande (jamais bloquante). */
  private photoImage: HTMLImageElement | null = null;
  private onDialogueEnd: (() => void) | null = null;

  /** Rechargement en cours (/debug a modifié la partie) : ne plus rien écrire. */
  private reloading = false;
  /** Signal /debug vu au démarrage : s'il a changé, la partie en mémoire est périmée. */
  private readonly bootSignal = Game.readSignal();
  private debugTaps = 0;
  private debugTapStart = 0;
  /** Une triche de gameplay est active : rappel permanent dans le HUD. */
  private readonly cheating = cheatsActive(DEBUG);
  /** Texte de l'overlay /debug, recalculé 4 fois par seconde seulement. */
  private debugText = "";
  private debugTextAt = 0;
  private debugTextWidth = 0;

  constructor(private canvas: HTMLCanvasElement) {
    const ctx = canvas.getContext("2d");
    if (!ctx) throw new Error("Canvas 2D non disponible");
    this.ctx = ctx;

    this.maps = {
      guilis: new GuilisIsland(),
      dodo: new DodoIsland(),
      maison: new HomeInterior(1),
      normandie: new Normandie(),
      appartement: new ApartmentInterior(),
      esigelecHall: new EsigelecHallInterior(),
      devoirSurveille: new DevoirSurveilleInterior(),
      boucherie: new BoucherieInterior(),
      rotomagus: new RotomagusInterior(),
      luxembourg: new LuxembourgVille(),
      clausenBar: new ClausenBarInterior(),
      appartementMiteux: new AppartementMiteuxInterior(),
      appartementMiteuxChambre: new AppartementMiteuxChambreInterior(),
      dlr: new Dlr(),
      laboMecatronique: new LaboMecatroniqueInterior(),
      airbnbHumide: new AirbnbHumideInterior(),
      audun: new Audun(),
      hallImmeuble: new ImmeubleAudunInterior(),
      dernierAppartement: new DernierAppartementInterior(),
      carrefour: new CarrefourInterior(),
      soller: new Soller(),
      hotelSoller: new HotelSollerInterior(),
      chambre44: new Chambre44Interior(),
      restaurantPaella: new RestaurantPaellaInterior(),
      boulangerieAudun: new BoulangerieAudunInterior(),
      moselle: new Moselle(),
      salonMoselle: new SalonMoselleInterior(),
      jardinMoselle: new JardinMoselleInterior(),
      couloirMoselle: new CouloirMoselleInterior(),
      chambreCouple: new ChambreCoupleInterior(),
      chambrePoulpette: new ChambrePoulpetteInterior(),
      deuxiemeChambre: new DeuxiemeChambreInterior(),
      bureauMoselle: new BureauMoselleInterior(),
      salleDeBain: new SalleDeBainInterior()
    };
    this.map = this.maps.guilis;
    this.player = new Player(this.maps.guilis.spawn.x, this.maps.guilis.spawn.y);

    const save = this.saveManager.load();
    if (save) this.applySave(save);
    // Les portes de la Boucherie et du Rotomagus sont de vrais portails dès
    // que leur objet légendaire est en poche (y compris pour une sauvegarde
    // d'avant cette fonctionnalité).
    if (this.hasItem("dst_math")) this.maps.normandie.unlockBoucherie();
    if (this.hasItem("terrine")) this.maps.normandie.unlockRotomagus();
    // Même principe pour la porte de l'Hôtel de Port de Sóller : fermée, sans
    // message, tant que la paëlla n'est pas dans le Sac (ou posée dans la maison).
    if (this.hasItem("paella_poulet")) this.maps.soller.unlockHotel();
    // Le bus n'a pas d'objet associé : sa présence est dérivée du fait que
    // Poulpette a déjà rencontré Dédé (voir `talkToDede`), mémorisé dans
    // `talkedTo` comme n'importe quel autre PNJ, pas dans un nouveau champ.
    if (this.talkedTo.has("dede:bus_unlocked")) this.maps.normandie.unlockBus();
    // Même principe que la Boucherie/le Rotomagus pour la porte de
    // l'Appartement miteux, à Luxembourg-Ville.
    if ((this.inventory.cle_appartement ?? 0) > 0) this.maps.luxembourg.unlockAppartementMiteux();
    // La veste se ramasse avec la clé : une sauvegarde d'avant l'objet, qui a
    // déjà la clé, la reçoit sans repasser à Clausen.
    if ((this.inventory.cle_appartement ?? 0) > 0 && !this.hasItem("veste_choupisson")) {
      addItem(this.inventory, "veste_choupisson", 1);
    }
    // Même principe pour la porte de l'AirBnb humide, à DLR (clé de la table de pique-nique).
    if ((this.inventory.cle_airbnb ?? 0) > 0) this.maps.dlr.unlockAirbnbHumide();
    // La clé de la boîte aux lettres est donnée par le Propriétaire (étape 2) et
    // la lettre trouvée dans la boîte (étape 3) : une sauvegarde à ces étapes les
    // possède forcément (même principe que la veste de Choupisson).
    if (this.capAudun.step >= 2 && (this.inventory.cle_boite_aux_lettres ?? 0) === 0) {
      addItem(this.inventory, "cle_boite_aux_lettres", 1);
    }
    if (this.capAudun.step >= 3 && (this.inventory.lettre_hotel_soller ?? 0) === 0) {
      addItem(this.inventory, "lettre_hotel_soller", 1);
    }
    // L'arrêt de bus de la Moselle n'existe qu'une fois la fin vue (étape 2),
    // y compris pour une sauvegarde qui l'a déjà vue.
    if (this.capMoselle.step >= 2) this.maps.moselle.unlockBus();
    this.enterMap(this.currentMapId, null, false);
    // Écran titre : après enterMap (qui a réglé la musique de la carte). Le
    // thème du titre ne démarre qu'au premier geste (le contexte audio n'existe
    // pas avant : `Audio.setScene` retient la scène).
    if (Game.titleWanted()) {
      this.title.show(save !== null);
      this.audio.setScene(TITRE_SCENE);
    }

    this.controls = new TouchControls(canvas);
    this.controls.onAttack = () => this.handleAttack();
    this.controls.onDash = () => this.handleDash();
    this.controls.onInventory = () => this.toggleInventory();
    this.controls.onTap = (tap) => this.handleTap(tap.x, tap.y);
    // Glissés et molette du Sac (défilement) : le panneau décide tap ou glissé
    this.controls.onPanelPointer = (phase, x, y, time, id) => this.inventoryPanel.pointer(phase, x, y, time, id);
    this.controls.onPanelWheel = (dy, mode) => this.inventoryPanel.wheel(dy, mode);
    this.inventoryPanel.onConsume = (id) => this.consumeItem(id);
    this.inventoryPanel.onToggleSetting = (key) => this.toggleSetting(key);
    this.worldMap.onTravel = (to) => this.travelTo(to);
    this.worldMap.onClose = () => this.pushBackFromTravelSpot();
    this.housePanel.onUpgrade = () => this.upgradeHouse();

    // L'audio ne peut démarrer qu'après un geste utilisateur
    const unlockAudio = (): void => {
      this.audio.unlock();
      if (this.audio.running) {
        canvas.removeEventListener("pointerdown", unlockAudio);
        canvas.removeEventListener("pointerup", unlockAudio);
      }
    };
    // pointerup aussi : sur Chrome Android, seul le relâchement vaut activation utilisateur
    canvas.addEventListener("pointerdown", unlockAudio);
    canvas.addEventListener("pointerup", unlockAudio);

    // Précharge les planches livrées ; sans elles, le jeu reste en placeholders.
    // Les pantins réutilisent le registre déjà lu par le banc de sprites.
    void this.sprites.load().then(() => {
      this.spritesLoaded = true;
      void this.cutouts.load(CUTOUT_RIGS, this.sprites.delivered).then(() => {
        this.player.attachCutouts(this.cutouts);
      });
    });

    window.addEventListener("resize", () => this.resize());
    this.resize();

    document.addEventListener("visibilitychange", () => {
      this.audio.setHidden(document.visibilityState === "hidden");
      if (document.visibilityState === "hidden") this.saveNow();
    });

    // La page /debug a modifié la partie ou les triches dans un autre onglet :
    // on recharge sans sauvegarder, sinon l'autosave écraserait ses changements.
    window.addEventListener("storage", (e) => {
      if (e.key === DEBUG_STORAGE_KEY) {
        // Seules les triches ont changé : la partie en cours peut être gardée
        this.saveNow();
        this.reloadFromStorage();
      } else if (e.key === null || e.key === DEBUG_SIGNAL_KEY) {
        this.reloadFromStorage();
      }
    });
    // Retour arrière depuis /debug : la page ressort du cache du navigateur
    // avec un état périmé. Même remède.
    window.addEventListener("pageshow", (e) => {
      if (e.persisted) this.reloadFromStorage();
    });
  }

  private static readSignal(): string | null {
    try {
      return localStorage.getItem(DEBUG_SIGNAL_KEY);
    } catch {
      return null;
    }
  }

  private reloadFromStorage(): void {
    if (this.reloading) return;
    this.reloading = true;
    // Rechargement technique (/debug, retour arrière) : pas de retour au titre
    Game.setSkipTitle();
    location.reload();
  }

  private static setSkipTitle(): void {
    try {
      sessionStorage.setItem(SKIP_TITLE_KEY, "1");
    } catch {
      // Stockage de session indisponible : l'écran titre réapparaîtra, sans gravité.
    }
  }

  /**
   * Faut-il montrer l'écran titre ? Dans l'ordre : un rechargement voulu
   * (nouvelle partie, /debug) le saute une fois ; `?titre` l'impose ; le
   * réglage /debug « Toujours / Jamais » ; un navigateur automatisé
   * (`navigator.webdriver`, jamais un vrai joueur) le saute, ce qui laisse les
   * tests de fumée jouer tout de suite avec leur sauvegarde injectée.
   */
  private static titleWanted(): boolean {
    try {
      if (sessionStorage.getItem(SKIP_TITLE_KEY)) {
        sessionStorage.removeItem(SKIP_TITLE_KEY);
        return false;
      }
    } catch {
      // ignoré
    }
    if (new URLSearchParams(location.search).has("titre")) return true;
    if (DEBUG.titre === "force") return true;
    if (DEBUG.titre === "skip") return false;
    return !navigator.webdriver;
  }

  /** Tap sur l'écran titre : démarrer (fondu), ou effacer la partie (confirmée) et repartir à neuf. */
  private handleTitleTap(sx: number, sy: number): void {
    const action = this.title.tap(sx, sy);
    if (action === "play") {
      this.audio.play("ui");
      this.startFade(() => {
        this.title.open = false;
        this.audio.setScene(MAP_MUSIC[this.currentMapId]);
      });
    } else if (action === "newGame") {
      this.audio.play("ui");
      this.reloading = true; // plus aucune écriture : la partie est effacée
      this.saveManager.clear();
      Game.setSkipTitle();
      location.reload();
    } else if (this.title.confirmingNewGame) {
      this.audio.play("ui");
    }
  }

  /** Taps répétés sur le numéro de version : ouvre la page /debug. */
  private handleDebugTap(): void {
    if (this.elapsed - this.debugTapStart > DEBUG_TAP_WINDOW) {
      this.debugTaps = 0;
      this.debugTapStart = this.elapsed;
    }
    this.debugTaps++;
    const left = DEBUG_TAPS - this.debugTaps;
    if (left > 0) {
      if (this.debugTaps >= 3) this.showHint(`🛠 Debug : encore ${left}`, 1.5);
      return;
    }
    this.debugTaps = 0;
    this.saveNow();
    location.href = `${import.meta.env.BASE_URL}debug.html`;
  }

  // ------------------------------------------------------------- sauvegarde

  private applySave(save: SaveData): void {
    this.player.x = save.player.x;
    this.player.y = save.player.y;
    this.player.level = save.player.level;
    this.player.xp = save.player.xp;
    this.houseLevel = save.house.level;
    this.player.houseLevel = this.houseLevel;
    this.player.hp = Math.max(1, Math.min(save.player.hp, this.player.maxHp));
    this.inventory = save.inventory;
    this.maisonObjets = new Set(save.maisonObjets);
    this.welcome = save.quests.welcome;
    this.voyage = save.quests.voyage;
    this.capNormandie = save.quests.capNormandie;
    this.capLuxembourg = save.quests.capLuxembourg;
    this.capDlr = save.quests.capDlr;
    this.capAudun = save.quests.capAudun;
    this.capMajorque = save.quests.capMajorque;
    this.capMoselle = save.quests.capMoselle;
    this.boulangerie = save.quests.boulangerie;
    this.glacier = save.quests.glacier;
    this.talkedTo = new Set(save.flags.talkedTo);
    this.seenSkillToast = save.flags.seenSkillToast;
    this.boatUnlocked = save.flags.boatUnlocked;
    this.seen = new Set(save.flags.seen);
    this.nodesTaken = save.nodesTaken;
    this.spawnsKilled = save.spawnsKilled;
    this.settings = save.settings;
    this.currentMapId = save.currentMap;
    if (this.houseLevel > 1) this.maps.maison = new HomeInterior(this.houseLevel);
    this.applySettings();
  }

  /** Demande une sauvegarde : écrite par l'autosave, jamais dans la frame. */
  private requestSave(): void {
    this.saveDirty = true;
  }

  private saveNow(): void {
    // Écran titre : la partie en mémoire n'est que la sauvegarde relue, rien à écrire
    if (this.title.open) return;
    this.saveDirty = false;
    if (this.reloading) return;
    // /debug a écrit la sauvegarde et l'événement `storage` n'est pas encore
    // arrivé (ou l'onglet sort du gel) : ne surtout pas l'écraser.
    if (Game.readSignal() !== this.bootSignal) {
      this.reloadFromStorage();
      return;
    }
    this.saveManager.save({
      currentMap: this.currentMapId,
      player: {
        x: this.player.x,
        y: this.player.y,
        hp: this.player.hp,
        level: this.player.level,
        xp: this.player.xp
      },
      inventory: this.inventory,
      house: { level: this.houseLevel },
      quests: {
        welcome: this.welcome,
        voyage: this.voyage,
        capNormandie: this.capNormandie,
        capLuxembourg: this.capLuxembourg,
        capDlr: this.capDlr,
        capAudun: this.capAudun,
        capMajorque: this.capMajorque,
        capMoselle: this.capMoselle,
        boulangerie: this.boulangerie,
        glacier: this.glacier
      },
      maisonObjets: [...this.maisonObjets],
      nodesTaken: this.nodesTaken,
      spawnsKilled: this.spawnsKilled,
      flags: {
        talkedTo: [...this.talkedTo],
        seenSkillToast: this.seenSkillToast,
        boatUnlocked: this.boatUnlocked,
        seen: [...this.seen]
      },
      settings: this.settings
    });
  }

  private applySettings(): void {
    this.audio.muted = !this.settings.sound;
    this.audio.vibrationEnabled = this.settings.vibration;
    this.inventoryPanel.settings = this.settings;
  }

  private toggleSetting(key: "sound" | "vibration"): void {
    this.settings[key] = !this.settings[key];
    this.applySettings();
    this.audio.play("pickup");
    this.saveNow();
  }

  // ---------------------------------------------------------------- cartes

  /** Peuple la carte courante : PNJ, points d'apparition, ressources. */
  private enterMap(id: MapId, spawnAt: { x: number; y: number } | null, announce = true): void {
    this.currentMapId = id;
    this.map = this.maps[id];
    this.audio.setScene(MAP_MUSIC[id]);
    this.npcs.length = 0;
    this.spawns.length = 0;
    this.nodes.length = 0;
    this.bubbles.clear();
    this.floatingTexts.length = 0;
    this.portalLock = PORTAL_LOCK;
    this.lockedDoorNear = false;

    if (spawnAt) {
      this.player.x = spawnAt.x;
      this.player.y = spawnAt.y;
    }
    // Position incohérente avec la carte : retour au point d'apparition
    if (this.map.collides(this.player.x, this.player.y, this.player.radius)) {
      this.player.x = this.map.spawn.x;
      this.player.y = this.map.spawn.y;
    }

    if (id === "guilis") this.populateGuilis();
    else if (id === "dodo") this.populateDodo();
    else if (id === "normandie") this.populateNormandie();
    else if (id === "esigelecHall") this.populateEsigelecHall();
    else if (id === "boucherie") this.populateBoucherie();
    else if (id === "rotomagus") this.populateRotomagus();
    else if (id === "luxembourg") this.populateLuxembourg();
    else if (id === "clausenBar") this.populateClausenBar();
    else if (id === "dlr") this.populateDlr();
    else if (id === "laboMecatronique") this.populateLabo();
    else if (id === "audun") this.addSpawns("audun", this.spawnPoints(AUDUN_MONSTER_SPAWNS));
    else if (id === "dernierAppartement") this.populateDernierAppartement();
    else if (id === "boulangerieAudun") this.populateBoulangerie();
    else if (id === "soller") {
      this.addSpawns("soller", this.spawnPoints(SOLLER_MONSTER_SPAWNS));
      this.populateGlacier();
    } else if (id === "chambre44") this.populateChambre44();
    else if (id === "restaurantPaella") this.populateRestaurant();
    else if (id === "salonMoselle") this.populateSalonMoselle();
    else if (id === "chambreCouple") this.populateChambreCouple();
    else if (id === "deuxiemeChambre") this.populateDeuxiemeChambre();

    this.worldMap.unlocked = new Set<MapId>([
      "guilis",
      ...(this.boatUnlocked ? (["dodo"] as MapId[]) : []),
      ...(this.capNormandie.step >= 2 ? (["normandie"] as MapId[]) : []),
      ...(this.talkedTo.has("dede:bus_unlocked") ? (["luxembourg"] as MapId[]) : []),
      // DLR : dérivé de « Cap sur le Luxembourg » (panneau des départs lu), aucun champ de plus
      ...(this.capLuxembourg.step >= 5 ? (["dlr"] as MapId[]) : []),
      // Audun-le-Tiche : dérivé de « Cap sur DLR » (bus repris, étape 5) ; Port de
      // Sóller : dérivé de « Cap sur Audun-le-Tiche » (lettre lue, étape 3)
      ...(this.capDlr.step >= 5 ? (["audun"] as MapId[]) : []),
      ...(this.capAudun.step >= 3 ? (["soller"] as MapId[]) : []),
      // Est de la Moselle : joignable seulement une fois la fin vue (étape 2)
      ...(this.capMoselle.step >= 2 ? (["moselle"] as MapId[]) : [])
    ]);
    // ... mais visible (verrouillé) dès l'arrivée (étape 1)
    this.worldMap.revealed = new Set<MapId>(this.capMoselle.step >= 1 ? (["moselle"] as MapId[]) : []);

    // Le nom du lieu ne s'affiche qu'à la première visite
    if (announce && this.firstTime(`map:${id}`)) {
      this.mapTitle = { text: this.map.displayName, until: this.elapsed + 2.5 };
    }
  }

  private populateGuilis(): void {
    // Placeholder marron en attendant le sprite de marmotte
    this.npcs.push(
      new Npc("marmotte", 22 * TILE, 9 * TILE, NAME_MARMOTTE, MARMOTTE_INTRO, "#8a6242", "#3a2617")
    );
    const points: Array<[MonsterKindId, number, number]> = [
      ["chat", 13 * TILE, 16 * TILE],
      ["chat", 28 * TILE, 15 * TILE],
      ["chat", 12 * TILE, 9.5 * TILE],
      ["chat", 25 * TILE, 18 * TILE],
      ["crabe", 13 * TILE, 7 * TILE],
      ["crabe", 28.5 * TILE, 16.5 * TILE]
    ];
    this.addSpawns("guilis", points);
  }

  private populateDodo(): void {
    const m = this.maps.dodo;
    // Placeholder rose en attendant le sprite de chouette
    this.npcs.push(
      new Npc(
        "chouette",
        5.5 * TILE,
        20.5 * TILE,
        NAME_CHOUETTE,
        CHOUETTE_INTRO,
        "#e8a0c4",
        "#5a2a44"
      )
    );
    const points: Array<[MonsterKindId, number, number]> = [
      ["crabe", 10.5 * TILE, 6 * TILE],
      ["crabe", 30.5 * TILE, 18 * TILE],
      ["crabe", 22 * TILE, 6 * TILE]
    ];
    this.addSpawns("dodo", points);
    m.sugarSpots.forEach((s, i) =>
      this.nodes.push({ key: `dodo:cassonade:${i}`, kind: "cassonade", x: s.x, y: s.y })
    );
  }

  /**
   * Monstres extérieurs de Normandie (voir GAME_DESIGN.md, section 2) : des
   * Chats sauvages dans le bocage (est/sud/ouest), des Mouettes sur la façade
   * nord. Pas encore de ressources sur cette carte ; les seuls PNJ sont les
   * Vaches du champ, pur décor (pas de quête, pas de « ! »).
   */
  private populateNormandie(): void {
    const m = this.maps.normandie;
    m.cowPasture.spots.forEach((s, i) => {
      this.npcs.push(
        new Npc(`vache${i}`, s.x, s.y, NAME_VACHE, i === 1 ? VACHE_MAIS_LINES : VACHE_LINES, "#f5f0e6", "#2c2c2c", false, m.cowPasture.wander)
      );
    });
    const points: Array<[MonsterKindId, number, number]> = [
      ["chat_sauvage", 10 * TILE, 22 * TILE],
      ["chat_sauvage", 18 * TILE, 37 * TILE],
      ["chat_sauvage", 44 * TILE, 22 * TILE],
      ["chat_sauvage", 15 * TILE, 18 * TILE],
      ["chat_sauvage", 50 * TILE, 30 * TILE],
      ["mouette", 8 * TILE, 10 * TILE],
      ["mouette", 20 * TILE, 10 * TILE],
      ["mouette", 34 * TILE, 10 * TILE],
      ["mouette", 44 * TILE, 10 * TILE],
      ["mouette", 53 * TILE, 10 * TILE]
    ];
    this.addSpawns("normandie", points);
  }

  /**
   * Hall d'entrée d'ESIGELEC : Geoffrey n'y apparaît qu'une fois la note de
   * l'appartement lue (`capNormandie.step >= 3`) — avant ça, la salle reste vide.
   */
  private populateEsigelecHall(): void {
    if (this.capNormandie.step < 3) return;
    const spot = this.maps.esigelecHall.geoffreySpot;
    this.npcs.push(new Npc("geoffrey", spot.x, spot.y, NAME_GEOFFREY, GEOFFREY_INTRO, "#3a2e28", "#e0b48c"));
  }

  /**
   * Boucherie de Yoann : la porte elle-même n'est un vrai portail qu'une fois
   * débloquée (voir `Normandie.ts::unlockBoucherie`), donc Yoann est toujours
   * là dès qu'on peut entrer — pas de condition supplémentaire ici.
   */
  private populateBoucherie(): void {
    const spot = this.maps.boucherie.yoannSpot;
    this.npcs.push(new Npc("yoann", spot.x, spot.y, NAME_YOANN, YOANN_INTRO, "#2a2a2a", "#e8c49a"));
  }

  /**
   * Rotomagus : la porte elle-même n'est un vrai portail qu'une fois
   * débloquée (voir `Normandie.ts::unlockRotomagus`), donc Dédé est toujours
   * là dès qu'on peut entrer — même principe que Yoann dans la Boucherie.
   */
  private populateRotomagus(): void {
    const spot = this.maps.rotomagus.dedeSpot;
    this.npcs.push(new Npc("dede", spot.x, spot.y, NAME_DEDE, DEDE_INTRO, "#3a3a3a", "#e8c49a"));
  }

  /**
   * Luxembourg-Ville : Petit-Choupisson n'apparaît à Belval qu'une fois la
   * note « Stage terminé ! » lue dans la chambre de l'Appartement miteux
   * (`capLuxembourg.step >= 3`), même principe que Geoffrey à l'ESIGELEC.
   * Pigeons grand-ducaux et Renerts rôdent en ville, loin des zones de quête
   * (Gare, Belval, portes) ; ils gardent leur respawn.
   */
  private populateLuxembourg(): void {
    const points: Array<[MonsterKindId, number, number]> = LUXEMBOURG_MONSTER_SPAWNS.map((p) => [
      p.kind,
      (p.tx + 0.5) * TILE,
      (p.ty + 0.5) * TILE
    ]);
    this.addSpawns("luxembourg", points);
    this.populateBelval();
  }

  private populateBelval(): void {
    if (this.capLuxembourg.step < 3) return;
    // Il a déménagé dans la deuxième chambre de la maison de la Moselle dès que
    // « Cap sur Majorque » est close (le fondu vers la dernière carte l'a posé) :
    // Belval reste vide, même quand Poulpette revient en bus après la fin.
    if (this.capMajorque.step >= 5) return;
    const spot = this.maps.luxembourg.belvalSpot;
    this.npcs.push(
      new Npc("petit_choupisson", spot.x, spot.y, NAME_PETIT_CHOUPISSON, PETIT_CHOUPISSON_INTRO, "#c9915a", "#3a2617")
    );
  }

  /**
   * Clausen : ouvert dès le début (pas de verrou), Charel est donc toujours là.
   */
  private populateClausenBar(): void {
    const spot = this.maps.clausenBar.charelSpot;
    this.npcs.push(new Npc("charel", spot.x, spot.y, NAME_CHAREL, CHAREL_LINES, "#2a2a2a", "#e8c49a"));
  }

  /**
   * DLR : 4 Kehrbots autour du labo, 2 Chariots fous sur la route (points
   * dans `DLR_MONSTER_SPAWNS`). Ils gardent leur respawn tant que la carte
   * n'est pas « nettoyée » (`capDlr.step >= 3`, voir `addSpawns`).
   */
  private populateDlr(): void {
    const points: Array<[MonsterKindId, number, number]> = DLR_MONSTER_SPAWNS.map((p) => [
      p.kind,
      (p.tx + 0.5) * TILE,
      (p.ty + 0.5) * TILE
    ]);
    this.addSpawns("dlr", points);
  }

  /** Points `{ kind, tx, ty }` (tuiles) -> points d'apparition en unités monde, centre de tuile. */
  private spawnPoints(
    list: ReadonlyArray<{ kind: MonsterKindId; tx: number; ty: number }>
  ): Array<[MonsterKindId, number, number]> {
    return list.map((p) => [p.kind, (p.tx + 0.5) * TILE, (p.ty + 0.5) * TILE]);
  }

  /** Dernier appartement : ouvert dès le début, le Propriétaire est donc toujours là. */
  private populateDernierAppartement(): void {
    const spot = this.maps.dernierAppartement.proprietaireSpot;
    this.npcs.push(new Npc("proprietaire", spot.x, spot.y, NAME_PROPRIETAIRE, PROPRIETAIRE_BEFORE, "#6e5a46", "#e8c49a"));
  }

  /** Chambre 44 : Bébé-Poulpette y est tant que les retrouvailles n'ont pas eu lieu (`capMajorque.step < 4`). */
  private populateChambre44(): void {
    if (this.capMajorque.step >= 4) return;
    const spot = this.maps.chambre44.bebeSpot;
    this.npcs.push(new Npc("bebe_poulpette", spot.x, spot.y, NAME_BEBE_POULPETTE, BEBE_POULPETTE_LINES, "#f08a3c", "#4a2a14"));
  }

  /** Restaurant de paëlla : ouvert dès l'arrivée, la Serveuse est toujours là. */
  private populateRestaurant(): void {
    const spot = this.maps.restaurantPaella.serveuseSpot;
    this.npcs.push(new Npc("serveuse", spot.x, spot.y, NAME_SERVEUSE, SERVEUSE_HELLO, "#d9d4c8", "#3a2a1a"));
  }

  /** Boulangerie « O PÉTRIN D'AUDUN » : ouverte dès le début, la Boulangère est toujours là, derrière son comptoir. */
  private populateBoulangerie(): void {
    const spot = this.maps.boulangerieAudun.boulangereSpot;
    this.npcs.push(new Npc("boulangere", spot.x, spot.y, NAME_BOULANGERE, BOULANGERE_INTRO, "#f2ead2", "#3a2a1a"));
  }

  /** Port de Sóller : le Glacier se tient derrière son stand « Gelats Sóller », toujours là (quête facultative). */
  private populateGlacier(): void {
    const spot = this.maps.soller.glacierSpot;
    this.npcs.push(new Npc("glacier", spot.x, spot.y, NAME_GLACIER, GLACIER_INTRO, "#8fd4e0", "#1f3a44"));
  }

  /**
   * Salon de la maison de la Moselle : chatChoux et Choupisson, côte à côte,
   * toujours là (aucune condition d'apparition). Couleurs placeholder : yeux
   * sombres, lisibles sur le corps. Un tap sur l'un ou l'autre lance la même scène.
   */
  private populateSalonMoselle(): void {
    const m = this.maps.salonMoselle;
    this.npcs.push(
      new Npc("chatchoux", m.chatchouxSpot.x, m.chatchouxSpot.y, NAME_CHATCHOUX, MOSELLE_SCENE[0], "#c77dba", "#2a1a2e"),
      new Npc("choupisson", m.choupissonSpot.x, m.choupissonSpot.y, NAME_CHOUPISSON, MOSELLE_SCENE[0], "#4a8fb8", "#0f1f2a")
    );
  }

  /** Chambre de chatChoux et Choupisson : Bébé-Poulpette y est (aucune condition d'apparition). */
  private populateChambreCouple(): void {
    const spot = this.maps.chambreCouple.bebeSpot;
    this.npcs.push(new Npc("bebe_poulpette", spot.x, spot.y, NAME_BEBE_POULPETTE, MOSELLE_BEBE_LINES, "#f08a3c", "#4a2a14"));
  }

  /** Deuxième chambre : Petit-Choupisson y est (il a quitté Belval, voir `populateBelval`). */
  private populateDeuxiemeChambre(): void {
    const spot = this.maps.deuxiemeChambre.petitSpot;
    this.npcs.push(new Npc("petit_choupisson", spot.x, spot.y, NAME_PETIT_CHOUPISSON, MOSELLE_PETIT_LINES, "#c9915a", "#3a2617"));
  }

  /** Laboratoire mécatronique : ouvert dès le début, Christof est donc toujours là. */
  private populateLabo(): void {
    const spot = this.maps.laboMecatronique.christofSpot;
    this.npcs.push(new Npc("christof", spot.x, spot.y, NAME_CHRISTOF, CHRISTOF_INTRO, "#f2f2ee", "#2a2a2a"));
  }

  /** Crée les points d'apparition en tenant compte des morts déjà enregistrées. */
  private addSpawns(mapId: string, points: Array<[MonsterKindId, number, number]>): void {
    const now = Date.now();
    // DLR nettoyée (compteurs de « Cap sur DLR » pleins, étape 3 et suivantes) :
    // plus aucun monstre, plus aucun respawn.
    if (mapId === "dlr" && this.capDlr.step >= 3) {
      points.forEach(([kind, x, y], i) => {
        this.spawns.push({ key: `${mapId}:${i}`, kind, x, y, monster: null, timer: Infinity });
      });
      return;
    }
    // L'île des Guilis est le tutoriel : une fois nettoyée, elle ne réarme
    // plus ses monstres — contrairement à l'île du Dodo qui continue à respawn.
    const permanent = mapId === "guilis";
    points.forEach(([kind, x, y], i) => {
      const key = `${mapId}:${i}`;
      const killedAt = this.spawnsKilled[key] ?? 0;
      if (permanent && killedAt) {
        this.spawns.push({ key, kind, x, y, monster: null, timer: Infinity });
        return;
      }
      const remaining =
        killedAt && killedAt <= now ? MONSTER_KINDS[kind].respawn - (now - killedAt) / 1000 : 0;
      const spawn: SpawnPoint = {
        key,
        kind,
        x,
        y,
        monster: remaining > 0 ? null : this.makeMonster(kind, x, y),
        timer: Math.max(0, remaining)
      };
      if (remaining <= 0) delete this.spawnsKilled[key];
      this.spawns.push(spawn);
    });
  }

  private makeMonster(kind: MonsterKindId, x: number, y: number): Monster {
    return new Monster(kind, x, y);
  }

  /** Voyage en bateau : fondu au noir puis changement de carte. */
  private travelTo(to: MapId): void {
    this.audio.play("travel");
    this.startFade(() => {
      const targets: Record<MapId, { x: number; y: number }> = {
        guilis: this.maps.guilis.boatSpot,
        dodo: this.maps.dodo.spawn,
        normandie: this.maps.normandie.boatSpot,
        luxembourg: this.maps.luxembourg.busSpot,
        dlr: this.maps.dlr.busSpot,
        audun: this.maps.audun.busSpot,
        soller: this.maps.soller.busSpot,
        // Au pied de l'arrêt de bus de la Moselle (sans rejouer l'arrivée par fondu ni la quête)
        moselle: this.maps.moselle.busSpot,
        // Jamais atteints via le Bato/bus (intérieurs), juste pour satisfaire le type
        maison: this.maps.maison.spawn,
        appartement: this.maps.appartement.spawn,
        esigelecHall: this.maps.esigelecHall.spawn,
        devoirSurveille: this.maps.devoirSurveille.spawn,
        boucherie: this.maps.boucherie.spawn,
        rotomagus: this.maps.rotomagus.spawn,
        clausenBar: this.maps.clausenBar.spawn,
        appartementMiteux: this.maps.appartementMiteux.spawn,
        appartementMiteuxChambre: this.maps.appartementMiteuxChambre.spawn,
        laboMecatronique: this.maps.laboMecatronique.spawn,
        airbnbHumide: this.maps.airbnbHumide.spawn,
        hallImmeuble: this.maps.hallImmeuble.spawn,
        dernierAppartement: this.maps.dernierAppartement.spawn,
        carrefour: this.maps.carrefour.spawn,
        hotelSoller: this.maps.hotelSoller.spawn,
        chambre44: this.maps.chambre44.spawn,
        restaurantPaella: this.maps.restaurantPaella.spawn,
        boulangerieAudun: this.maps.boulangerieAudun.spawn,
        salonMoselle: this.maps.salonMoselle.spawn,
        jardinMoselle: this.maps.jardinMoselle.spawn,
        couloirMoselle: this.maps.couloirMoselle.spawn,
        chambreCouple: this.maps.chambreCouple.spawn,
        chambrePoulpette: this.maps.chambrePoulpette.spawn,
        deuxiemeChambre: this.maps.deuxiemeChambre.spawn,
        bureauMoselle: this.maps.bureauMoselle.spawn,
        salleDeBain: this.maps.salleDeBain.spawn
      };
      const target = targets[to];
      this.enterMap(to, { x: target.x, y: target.y - TILE });
      // Étape 2 : première arrivée chez les Ronrons
      if (to === "dodo" && this.voyage.stage === "active" && this.voyage.step === 1) {
        this.voyage.step = 2;
        this.showHint(HINT_FIND_CHOUETTE, 4);
      }
      if (to === "normandie" && this.firstTime("normandie:arrival")) {
        this.dialogue.show(MAP_NAME_NORMANDIE, NORMANDIE_ARRIVAL);
        this.onDialogueEnd = () => this.showHint(HINT_NORMANDIE_GO_APARTMENT, 4);
      }
      if (to === "luxembourg" && this.firstTime("luxembourg:arrival")) {
        this.capLuxembourg = { stage: "active", step: 1 };
        this.dialogue.show(MAP_NAME_LUXEMBOURG, LUXEMBOURG_ARRIVAL);
        this.onDialogueEnd = () => this.showHint(HINT_LUXEMBOURG_GO_CLAUSEN, 4);
      }
      // Arrivée à DLR : la quête « Cap sur DLR » se lance toute seule, comme
      // « Cap sur le Luxembourg » à Luxembourg-Ville.
      if (to === "dlr" && this.firstTime("dlr:arrival")) {
        if (this.capDlr.stage === "none") this.capDlr = { stage: "active", step: 1, kehrbots: 0, chariots: 0 };
        this.dialogue.show(MAP_NAME_DLR, DLR_ARRIVAL);
        this.onDialogueEnd = () => this.showHint(HINT_DLR_GO_LABO, 4);
      }
      // Arrivée à Audun-le-Tiche : « Cap sur Audun-le-Tiche » se lance toute seule
      // et « Cap sur DLR » est terminée (message d'arrivée à usage unique).
      if (to === "audun" && this.firstTime("audun_arrivee")) {
        if (this.capAudun.stage === "none") this.capAudun = { stage: "active", step: 1 };
        if (this.capDlr.stage === "active" && this.capDlr.step >= 5) this.capDlr.stage = "done";
        this.dialogue.show(MAP_NAME_AUDUN, AUDUN_ARRIVAL);
        this.onDialogueEnd = () => this.showHint(HINT_AUDUN_GO_APARTMENT, 4);
      }
      // Arrivée à Port de Sóller : « Cap sur Majorque » se lance toute seule.
      if (to === "soller" && this.firstTime("soller_arrivee")) {
        if (this.capMajorque.stage === "none") this.capMajorque = { stage: "active", step: 1 };
        this.dialogue.show(MAP_NAME_SOLLER, SOLLER_ARRIVAL);
        this.onDialogueEnd = () => this.showHint(HINT_SOLLER_GO_HOTEL, 4);
      }
      this.saveNow();
    });
  }

  private startFade(action: () => void): void {
    this.fade = FADE_DURATION;
    this.fadeAction = action;
  }

  // ---------------------------------------------------------------- combat

  private handleAttack(): void {
    if (this.paused) return;
    if (!this.player.attack()) return;
    // Même portée et même angle que la zone dessinée par Player.drawAttackZone
    const range = this.player.radius + ATTACK_REACH;
    // Une attaque fait aussi éclater les bulles à portée
    if (this.bubbles.popNear(this.player.x, this.player.y, range) > 0) {
      this.audio.play("pop");
    }
    for (const spawn of this.spawns) {
      const m = spawn.monster;
      if (!m || !m.alive) continue;
      const dx = m.x - this.player.x;
      const dy = m.y - this.player.y;
      const dist = Math.hypot(dx, dy);
      const half = Math.max(m.def.width, m.def.height) / 2;
      const facingDot = (dx * this.player.facing.x + dy * this.player.facing.y) / (dist || 1);
      if (dist < range + half && facingDot > ATTACK_MIN_DOT) {
        m.takeHit(DEBUG.oneHit ? m.hp : this.player.force, this.player.x, this.player.y);
        // Le Kehrbot « se met en veille » avec un bip triste, pas le bip de victoire
        this.audio.play(m.alive ? "hit" : m.kind === "kehrbot" ? "sad" : "kill");
        if (!m.alive) this.onMonsterKilled(spawn);
      }
    }
  }

  private handleDash(): void {
    if (this.paused) return;
    if (this.player.tryDash()) this.audio.play("dash");
  }

  private onMonsterKilled(spawn: SpawnPoint): void {
    const m = spawn.monster;
    if (!m) return;
    const def = MONSTER_KINDS[spawn.kind];
    this.addFloatingText(m.x, m.y - 18, floatXp(def.xp));
    const gained = this.player.addXp(def.xp);

    if (this.welcome.stage === "active" && spawn.kind === "chat" && this.welcome.kills < QUEST_TARGET) {
      this.welcome.kills++;
      this.showHint(hintCatsKilled(this.welcome.kills, QUEST_TARGET), 4);
      this.controls.inventoryBadge = true;
    }
    const defeatText = DEFEAT_TEXT[spawn.kind];
    if (defeatText) this.addFloatingText(m.x, m.y - 32, defeatText);
    this.countDlrKill(spawn.kind);
    this.countCommerceKill(spawn.kind);
    if (gained > 0) this.onLevelUp();
    spawn.monster = null;
    // L'île des Guilis (tutoriel) ne réarme plus ses monstres une fois tués.
    spawn.timer = this.currentMapId === "guilis" ? Infinity : def.respawn;
    this.spawnsKilled[spawn.key] = Date.now();
    // DLR nettoyée : les monstres qui auraient réapparu pendant la quête disparaissent aussi.
    if (this.currentMapId === "dlr" && this.capDlr.step >= 3) this.clearDlrMonsters();
    this.requestSave();
  }

  /**
   * Compte une chatouille de Kehrbot ou de Chariot fou dans « Cap sur DLR »
   * (étapes 1 et 2 : avant et après la rencontre de Christof). Quand les deux
   * compteurs sont pleins, la carte est « nettoyée » : étape 3, retour à
   * Christof. Si Poulpette n'a pas encore parlé à Christof (étape 1), l'étape
   * ne change qu'à sa rencontre (voir `talkToChristof`).
   */
  private countDlrKill(kind: MonsterKindId): void {
    const q = this.capDlr;
    if (q.stage !== "active" || q.step < 1 || q.step > 2) return;
    if (kind === "kehrbot" && q.kehrbots < DLR_KEHRBOTS) {
      q.kehrbots++;
      this.showHint(hintKehrbots(q.kehrbots, DLR_KEHRBOTS), 4);
    } else if (kind === "chariot_fou" && q.chariots < DLR_CHARIOTS) {
      q.chariots++;
      this.showHint(hintChariots(q.chariots, DLR_CHARIOTS), 4);
    } else {
      return;
    }
    this.controls.inventoryBadge = true;
    if (q.step === 2 && q.kehrbots >= DLR_KEHRBOTS && q.chariots >= DLR_CHARIOTS) {
      q.step = 3;
      this.audio.play("quest");
      this.showHint(HINT_DLR_CLEANED, 4);
    }
  }

  /**
   * Quêtes facultatives des commerces. Une Guêpe de mirabelle lâche TOUJOURS une
   * mirabelle (100 %), tant que la quête de la Boulangère n'est pas rendue et
   * que le Sac n'en tient pas déjà `BOULANGERIE_MIRABELLES` : on peut donc
   * chasser les Guêpes avant d'avoir rencontré la Boulangère. Un Touriste
   * chassé compte pour le Glacier seulement APRÈS l'acceptation de sa quête.
   */
  private countCommerceKill(kind: MonsterKindId): void {
    if (kind === "guepe_mirabelle") {
      const have = this.inventory.mirabelle ?? 0;
      if (this.boulangerie.stage === "done" || have >= BOULANGERIE_MIRABELLES) return;
      this.gainItem("mirabelle", 1);
      if (have + 1 >= BOULANGERIE_MIRABELLES) {
        this.showHint(this.boulangerie.stage === "active" ? HINT_MIRABELLES_ENOUGH : HINT_MIRABELLES_NUDGE, 4, true);
      }
    } else if (kind === "touriste") {
      const q = this.glacier;
      if (q.stage !== "active" || q.touristes >= GLACIER_TOURISTES) return;
      q.touristes++;
      this.controls.inventoryBadge = true;
      this.showHint(q.touristes >= GLACIER_TOURISTES ? HINT_GLACIER_DONE : hintTouristes(q.touristes, GLACIER_TOURISTES), 4);
    }
  }

  /** Vide DLR de ses monstres, sans respawn (carte nettoyée). */
  private clearDlrMonsters(): void {
    for (const s of this.spawns) {
      s.monster = null;
      s.timer = Infinity;
    }
  }

  private onLevelUp(): void {
    this.banner = { text: bannerLevelUp(this.player.level), until: this.elapsed + 1.5 };
    this.controls.inventoryBadge = true;
    this.audio.play("levelUp");
    this.requestSave();
    if (this.player.skillUnlocked && !this.seenSkillToast) {
      this.seenSkillToast = true;
      this.showHint(HINT_SKILL_UNLOCKED, 5);
    }
  }

  private gainItem(id: ItemId, n: number): void {
    addItem(this.inventory, id, n);
    this.controls.inventoryBadge = true;
    this.audio.play("pickup");
    if (this.voyage.stage === "active" && this.voyage.step === 2 && id === "cassonade" && this.voyage.cassonade < VOYAGE_CASSONADE) {
      this.voyage.cassonade = Math.min(VOYAGE_CASSONADE, this.voyage.cassonade + n);
      this.showHint(hintSugarCount(this.voyage.cassonade, VOYAGE_CASSONADE), 4);
    } else {
      // Mini-sac dessiné au bout du bandeau (les émojis dépendent de la police)
      this.showHint(hintItemGained(ITEMS[id].name, n), 2.5, true);
    }
  }

  private consumeItem(id: ItemId): boolean {
    // La lettre de l'hôtel se relit depuis le Sac : rejoue ses répliques
    if (id === "lettre_hotel_soller") {
      this.audio.play("dialogue");
      this.dialogue.show(TITLE_LETTRE_HOTEL, LETTER_LINES);
      return true;
    }
    const def = ITEMS[id];
    // Un objet légendaire ne se consomme jamais, même si un futur ajout lui
    // donne un jour un `heal` non nul (ItemDef.legendary est l'intention,
    // pas seulement une coïncidence avec dst_math.heal === 0).
    if (def.legendary || def.heal === 0) return false;
    if (this.player.hp >= this.player.maxHp) return false;
    if (!removeItem(this.inventory, id, 1)) return false;
    this.player.hp =
      def.heal === -1 ? this.player.maxHp : Math.min(this.player.maxHp, this.player.hp + def.heal);
    this.audio.play("pickup");
    this.requestSave();
    return true;
  }

  // ------------------------------------------------------------- interface

  get paused(): boolean {
    return (
      this.title.open ||
      this.dialogue.open ||
      this.inventoryPanel.open ||
      this.worldMap.open ||
      this.housePanel.open ||
      this.endScreen.open ||
      this.fade > 0 ||
      this.sleep > 0
    );
  }

  private toggleInventory(): void {
    if (this.title.open || this.dialogue.open || this.worldMap.open || this.housePanel.open || this.endScreen.open || this.fade > 0 || this.sleep > 0) return;
    this.inventoryPanel.toggle();
    this.audio.play("ui");
    if (this.inventoryPanel.open) this.controls.inventoryBadge = false;
  }

  private getPhoto(): HTMLImageElement {
    if (!this.photoImage) {
      this.photoImage = new Image();
      this.photoImage.src = "assets/photo_cadre.jpg";
    }
    return this.photoImage;
  }

  private handleTap(sx: number, sy: number): void {
    if (this.fade > 0 || this.sleep > 0) return;
    if (this.title.open) {
      this.handleTitleTap(sx, sy);
      return;
    }
    if (this.endScreen.open) {
      // L'écran « Fin » se ferme d'un tap, une fois le mot bien apparu : Poulpette reste libre dans le salon.
      if (this.elapsed - this.endScreen.at >= FIN_TAP_DELAY) {
        this.endScreen.open = false;
        this.audio.setScene(MAP_MUSIC[this.currentMapId]);
        this.audio.play("ui");
        this.saveNow();
      }
      return;
    }
    if (this.dialogue.open) {
      this.dialogue.advance();
      this.audio.play("dialogue");
      if (!this.dialogue.open) {
        const action = this.onDialogueEnd;
        this.onDialogueEnd = null;
        action?.();
        this.saveNow();
      }
      return;
    }
    if (this.worldMap.open) {
      this.worldMap.handleTap(sx, sy);
      return;
    }
    if (this.housePanel.open) {
      this.housePanel.handleTap(sx, sy);
      return;
    }
    if (this.inventoryPanel.open) {
      this.inventoryPanel.handleTap(sx, sy);
      return;
    }

    // Numéro de version, en bas à gauche : accès caché à la page /debug
    if (sx < 110 && sy > this.height - 32) {
      this.handleDebugTap();
      return;
    }

    const wx = this.camera.x + sx / this.scale;
    const wy = this.camera.y + sy / this.scale;

    // Meubles de la maison
    if (this.currentMapId === "maison") {
      const home = this.maps.maison;
      if (this.nearTap(wx, wy, home.bed)) {
        this.player.hp = this.player.maxHp;
        this.audio.play("sleep");
        this.sleep = SLEEP_DURATION;
        this.saveNow();
        return;
      }
      if (this.nearTap(wx, wy, home.workbench)) {
        // Amélioration de la maison désactivée pour l'instant : elle reviendra
        // avec de nouvelles cartes et de nouveaux objets.
        this.showHint(HINT_WORKBENCH_PAUSED, 3);
        this.audio.play("ui");
        return;
      }
      if (this.nearTap(wx, wy, home.photo)) {
        this.audio.play("dialogue");
        const photo = this.getPhoto();
        if (!this.seen.has("marmotte:photo_hint")) {
          this.dialogue.show(TITLE_PHOTO, PHOTO_FLAVOR, photo);
        } else if (this.capNormandie.stage === "none") {
          this.dialogue.show(TITLE_PHOTO, PHOTO_MEMORY, photo);
          this.onDialogueEnd = () => {
            this.capNormandie = { stage: "active", step: 1 };
            this.showHint(HINT_ASK_MARMOTTE, 4);
          };
        } else {
          this.dialogue.show(TITLE_PHOTO, PHOTO_ACTIVE_LOOP, photo);
        }
        return;
      }
    }

    if (this.currentMapId === "normandie") {
      // La Boucherie de Yoann et le Rotomagus restent fermés tant que leur
      // objet légendaire n'est pas récupéré (DST de math / terrine). Le
      // Premier appartement, ESIGELEC et les deux portes débloquées ont un
      // vrai portail : on y entre en marchant dessus, pas au tap.
      for (const b of this.maps.normandie.buildings) {
        const locked =
          b.door === "closed" ||
          (b.door === "boucherie" && !this.maps.normandie.boucherieUnlocked) ||
          (b.door === "rotomagus" && !this.maps.normandie.rotomagusUnlocked);
        if (locked && this.nearTap(wx, wy, { x: b.doorX, y: b.doorY })) {
          this.showHint(BUILDING_DOOR_LOCKED, 2.5);
          return;
        }
      }
    }

    if (this.currentMapId === "luxembourg") {
      // L'Appartement miteux reste fermé tant que la clé n'est pas trouvée à
      // Clausen ; Clausen lui-même est toujours ouvert (vrai portail direct).
      for (const b of this.maps.luxembourg.buildings) {
        const locked = b.door === "appartementMiteux" && !this.maps.luxembourg.appartementMiteuxUnlocked;
        if (locked && this.nearTap(wx, wy, { x: b.doorX, y: b.doorY })) {
          this.showHint(BUILDING_DOOR_LOCKED, 2.5);
          return;
        }
      }
    }

    if (this.currentMapId === "clausenBar") {
      if (this.nearTap(wx, wy, this.maps.clausenBar.still)) {
        this.audio.play("dialogue");
        this.dialogue.show(TITLE_ALAMBIC, ALAMBIC_LINES);
        return;
      }
      const table = this.maps.clausenBar.keyTable;
      if (this.nearTap(wx, wy, table)) {
        this.audio.play("dialogue");
        if ((this.inventory.cle_appartement ?? 0) > 0) {
          this.dialogue.show(TITLE_TABLE_DU_FOND, KEY_TABLE_REPEAT);
        } else {
          this.dialogue.show(TITLE_TABLE_DU_FOND, KEY_TABLE_FOUND);
          this.onDialogueEnd = () => {
            this.gainItem("veste_choupisson", 1);
            this.gainItem("cle_appartement", 1);
            this.maps.luxembourg.unlockAppartementMiteux();
            if (this.capLuxembourg.stage === "active" && this.capLuxembourg.step < 2) {
              this.capLuxembourg.step = 2;
            }
            this.showHint(HINT_KEY_AND_JACKET_IN_BAG, 4);
          };
        }
        return;
      }
    }

    if (this.currentMapId === "appartementMiteux") {
      const kitchen = this.maps.appartementMiteux.kitchen;
      if (this.nearTap(wx, wy, kitchen)) {
        this.audio.play("dialogue");
        this.dialogue.show(TITLE_CUISINE, KITCHEN_FLAVOR);
        return;
      }
    }

    if (this.currentMapId === "appartementMiteuxChambre") {
      const desk = this.maps.appartementMiteuxChambre.deskPickup;
      if (this.nearTap(wx, wy, desk)) {
        this.audio.play("dialogue");
        if (this.capLuxembourg.step >= 3) {
          this.dialogue.show(TITLE_NOTE_CHAMBRE, STUDY_NOTE_REPEAT);
        } else {
          this.dialogue.show(TITLE_NOTE_CHAMBRE, STUDY_NOTE_FOUND);
          this.onDialogueEnd = () => {
            if (this.capLuxembourg.stage === "active" && this.capLuxembourg.step < 3) {
              this.capLuxembourg.step = 3;
            }
            this.showHint(HINT_FIND_PETIT_CHOUPISSON, 4);
          };
        }
        return;
      }
    }

    if (this.currentMapId === "dlr") {
      const dlr = this.maps.dlr;
      // L'AirBnb humide reste fermé à clé tant que la clé de la table de
      // pique-nique n'est pas en poche ; le labo est toujours ouvert (vrai portail).
      for (const b of dlr.buildings) {
        if (b.door === "airbnb" && !dlr.airbnbUnlocked && this.nearTap(wx, wy, { x: b.doorX, y: b.doorY })) {
          this.showHint(AIRBNB_DOOR_HINT, 2.5);
          return;
        }
      }
      if (this.nearTap(wx, wy, dlr.picnicTable)) {
        this.audio.play("dialogue");
        if ((this.inventory.cle_airbnb ?? 0) > 0) {
          this.dialogue.show(TITLE_TABLE_PIQUE_NIQUE, PICNIC_REPEAT);
        } else {
          this.dialogue.show(TITLE_TABLE_PIQUE_NIQUE, PICNIC_FOUND);
          this.onDialogueEnd = () => {
            this.gainItem("cle_airbnb", 1);
            this.maps.dlr.unlockAirbnbHumide();
            this.showHint(HINT_AIRBNB_KEY_IN_BAG, 4);
          };
        }
        return;
      }
      if (this.tapDlrDecor(wx, wy)) return;
    }

    if (this.currentMapId === "moselle" && this.tapMoselleCar(wx, wy)) return;
    if (this.isMoselleInterior(this.currentMapId) && this.tapMaisonObjet(wx, wy)) return;

    if (this.currentMapId === "laboMecatronique") {
      for (const prop of this.maps.laboMecatronique.props) {
        if (this.nearTap(wx, wy, prop)) {
          this.audio.play("dialogue");
          const text = LABO_PROP_TEXT[prop.id];
          this.dialogue.show(text.title, text.lines);
          return;
        }
      }
    }

    if (this.currentMapId === "airbnbHumide") {
      const desk = this.maps.airbnbHumide.deskPickup;
      if (this.nearTap(wx, wy, desk)) {
        this.audio.play("dialogue");
        if (this.hasItem("pc_minecraft")) {
          this.dialogue.show(TITLE_BUREAU_AIRBNB, PC_REPEAT);
        } else {
          this.dialogue.show(TITLE_BUREAU_AIRBNB, PC_FOUND);
          this.onDialogueEnd = () => {
            this.gainItem("pc_minecraft", 1);
          };
        }
        return;
      }
    }

    if (this.currentMapId === "hallImmeuble") {
      if (this.nearTap(wx, wy, this.maps.hallImmeuble.mailboxes)) {
        this.audio.play("dialogue");
        this.openMailbox();
        return;
      }
      if (this.nearTap(wx, wy, this.maps.hallImmeuble.elevator)) {
        this.audio.play("dialogue");
        this.dialogue.show(TITLE_ASCENSEUR, ELEVATOR_BROKEN);
        return;
      }
    }

    if (this.currentMapId === "carrefour") {
      const carrefour = this.maps.carrefour;
      if (this.nearTap(wx, wy, carrefour.garden)) {
        this.audio.play("dialogue");
        if (this.hasItem("plant_tomate_cerise")) {
          this.dialogue.show(TITLE_RAYON_JARDINERIE, CARREFOUR_REPEAT);
        } else {
          this.dialogue.show(TITLE_RAYON_JARDINERIE, CARREFOUR_FOUND);
          this.onDialogueEnd = () => this.gainItem("plant_tomate_cerise", 1);
        }
        return;
      }
      if (this.nearTap(wx, wy, carrefour.checkout)) {
        this.audio.play("dialogue");
        this.dialogue.show(TITLE_CAISSE, CARREFOUR_CASH);
        return;
      }
    }

    if (this.currentMapId === "restaurantPaella") {
      const table = this.maps.restaurantPaella.paellaTable;
      if (this.nearTap(wx, wy, table)) {
        this.audio.play("dialogue");
        if (this.hasItem("paella_poulet")) {
          this.dialogue.show(TITLE_TABLE, PAELLA_REPEAT);
        } else {
          // Poulpette prend la paëlla, PUIS la Serveuse s'écrie et Poulpette s'enfuit,
          // paëlla en main (le gag n'empêche pas de récupérer l'objet).
          this.dialogue.show(TITLE_TABLE, PAELLA_FOUND);
          this.onDialogueEnd = () => {
            this.gainItem("paella_poulet", 1);
            this.maps.soller.unlockHotel();
            this.dialogue.show(TITLE_RESTAURANT, SERVEUSE_FIRST);
            this.onDialogueEnd = () => this.fleeRestaurant();
          };
        }
        return;
      }
    }

    if (this.currentMapId === "appartement") {
      const table = this.maps.appartement.table;
      if (this.nearTap(wx, wy, table)) {
        this.audio.play("dialogue");
        if (this.capNormandie.step < 3) {
          this.dialogue.show(TITLE_NOTE_APPARTEMENT, NOTE_ESIGELEC);
          this.onDialogueEnd = () => {
            this.capNormandie.step = 3;
            this.showHint(HINT_NORMANDIE_GO_ESIGELEC, 4);
          };
        } else {
          this.dialogue.show(TITLE_NOTE_APPARTEMENT, NOTE_ESIGELEC_REPEAT);
        }
        return;
      }
    }

    if (this.currentMapId === "devoirSurveille") {
      const desk = this.maps.devoirSurveille.deskPickup;
      if (this.nearTap(wx, wy, desk)) {
        this.audio.play("dialogue");
        if (this.hasItem("dst_math")) {
          this.dialogue.show(TITLE_BUREAU_PROF, DST_MATH_REPEAT);
        } else {
          this.dialogue.show(TITLE_BUREAU_PROF, DST_MATH_FOUND);
          this.onDialogueEnd = () => {
            this.gainItem("dst_math", 1);
            this.maps.normandie.unlockBoucherie();
          };
        }
        return;
      }
    }

    for (const npc of this.npcs) {
      if (npc.hitTest(wx, wy)) {
        const dist = Math.hypot(npc.x - this.player.x, npc.y - this.player.y);
        if (dist < TILE * 2.5) {
          if (npc.id === "marmotte") this.talkToMarmotte(npc);
          else if (npc.id === "chouette") this.talkToChouette(npc);
          else if (npc.id === "geoffrey") this.talkToGeoffrey(npc);
          else if (npc.id === "yoann") this.talkToYoann(npc);
          else if (npc.id === "dede") this.talkToDede(npc);
          else if (npc.id === "charel") this.talkToCharel(npc);
          else if (npc.id === "chatchoux" || npc.id === "choupisson") this.talkTochatChoux();
          else if (npc.id === "petit_choupisson") {
            // Même PNJ à Belval (piste DLR) et dans la deuxième chambre de la Moselle (fin)
            if (this.currentMapId === "deuxiemeChambre") this.talkToPetitChoupissonMoselle(npc);
            else this.talkToPetitChoupisson(npc);
          }
          else if (npc.id === "christof") this.talkToChristof(npc);
          else if (npc.id === "proprietaire") this.talkToProprietaire(npc);
          else if (npc.id === "serveuse") this.talkToServeuse(npc);
          else if (npc.id === "boulangere") this.talkToBoulangere(npc);
          else if (npc.id === "glacier") this.talkToGlacier(npc);
          else if (npc.id === "bebe_poulpette") {
            // Même PNJ dans la chambre 44 (retrouvailles) et dans la chambre de la Moselle (fin)
            if (this.currentMapId === "chambreCouple") this.talkToBebePoulpetteMoselle(npc);
            else this.talkToBebePoulpette(npc);
          } else this.talkToVache(npc);
        } else {
          this.showHint(hintApproachNpc(npc.name), 2.5);
        }
        return;
      }
    }

    // Décors d'ambiance : tout en dernier, rien ne préempte un tap existant.
    this.tapAmbianceDecor(wx, wy);
  }

  /**
   * Tap sur un décor d'ambiance générique (`world/Decors.ts`, toutes cartes) :
   * le tap tombe dans la zone de tap et Poulpette est à portée de l'objet.
   * Une seule réplique, aucune sauvegarde, aucune allocation (lecture du
   * tableau sans copie). Renvoie vrai si le tap est consommé.
   */
  private tapAmbianceDecor(wx: number, wy: number): boolean {
    for (let i = 0; i < AMBIANCE_DECORS.length; i++) {
      const a = AMBIANCE_DECORS[i];
      if (a.map !== this.currentMapId) continue;
      if (wx < a.tx0 || wx > a.tx1 || wy < a.ty0 || wy > a.ty1) continue;
      const dx = Math.max(a.x0 - this.player.x, 0, this.player.x - a.x1);
      const dy = Math.max(a.y0 - this.player.y, 0, this.player.y - a.y1);
      if (Math.hypot(dx, dy) > a.reach) continue;
      const text = AMBIANCE_TEXT[a.id];
      this.audio.play("dialogue");
      this.dialogue.show(text.title, [text.line]);
      return true;
    }
    return false;
  }

  /**
   * Tap sur un décor d'ambiance de DLR : le tap doit tomber dans la zone du
   * décor et Poulpette se trouver à moins d'une tuile de cette zone. Premier
   * tap : texte complet ; les suivants : variante courte. Aucun effet sur la
   * sauvegarde ni sur les quêtes. Renvoie vrai si le tap est consommé.
   */
  private tapDlrDecor(wx: number, wy: number): boolean {
    for (let i = 0; i < DLR_DECORS.length; i++) {
      const d = DLR_DECORS[i];
      if (wx < d.x0 || wx > d.x1 || wy < d.y0 || wy > d.y1) continue;
      const dx = Math.max(d.x0 - this.player.x, 0, this.player.x - d.x1);
      const dy = Math.max(d.y0 - this.player.y, 0, this.player.y - d.y1);
      if (Math.hypot(dx, dy) > TILE) continue;
      const text = DLR_DECOR_TEXT[d.id];
      this.audio.play("dialogue");
      const first = !this.dlrDecorSeen.has(d.id);
      this.dlrDecorSeen.add(d.id);
      this.dialogue.show(text.title, first ? text.first : text.repeat);
      return true;
    }
    return false;
  }

  /**
   * Tap sur une voiture devant la maison de la Moselle : même règle que
   * `tapDlrDecor` (tap dans la zone, Poulpette à moins d'une tuile de la zone),
   * premier tap = texte complet, retap = variante courte, rien dans la
   * sauvegarde. Renvoie vrai si le tap est consommé.
   */
  private tapMoselleCar(wx: number, wy: number): boolean {
    for (let i = 0; i < MOSELLE_CAR_TAPS.length; i++) {
      const c = MOSELLE_CAR_TAPS[i];
      if (wx < c.x0 || wx > c.x1 || wy < c.y0 || wy > c.y1) continue;
      const dx = Math.max(c.x0 - this.player.x, 0, this.player.x - c.x1);
      const dy = Math.max(c.y0 - this.player.y, 0, this.player.y - c.y1);
      if (Math.hypot(dx, dy) > TILE) continue;
      const text = MOSELLE_CAR_TEXT[c.id];
      this.audio.play("dialogue");
      const first = !this.moselleCarSeen.has(c.id);
      this.moselleCarSeen.add(c.id);
      this.dialogue.show(text.title, first ? text.first : text.repeat);
      return true;
    }
    return false;
  }

  /** L'objet est-il en la possession de Poulpette : dans le Sac, ou déjà posé dans la maison de la Moselle ? */
  private hasItem(id: ItemId): boolean {
    return (this.inventory[id] ?? 0) > 0 || this.maisonObjets.has(id);
  }

  /**
   * Tap sur un emplacement de la maison de la Moselle (silhouette, « ? » ou
   * objet posé), Poulpette à moins de trois tuiles. Objet posé : sa réplique.
   * Silhouette et objet dans le Sac : fondu au noir (même modèle que le fondu
   * de transition, jamais deux à la fois : `handleTap` ignore les taps pendant
   * un fondu), l'objet quitte le Sac et se pose au milieu du fondu. Silhouette
   * sans l'objet : un petit bandeau, rien de bloquant. Renvoie vrai si le tap
   * est consommé.
   */
  private tapMaisonObjet(wx: number, wy: number): boolean {
    for (let i = 0; i < MAISON_OBJETS.length; i++) {
      const o = MAISON_OBJETS[i];
      if (o.map !== this.currentMapId) continue;
      const posed = this.maisonObjets.has(o.id);
      const onObject = Math.hypot(wx - o.x, wy - o.y) <= TILE * 0.9;
      const onMark = !posed && Math.hypot(wx - o.x, wy - (o.y + o.qy)) <= TILE * 0.7;
      if (!onObject && !onMark) continue;
      if (Math.hypot(this.player.x - o.x, this.player.y - o.y) >= TILE * 3) continue;
      if (posed) {
        this.audio.play("dialogue");
        this.dialogue.show(ITEMS[o.id].name, MAISON_OBJET_REPLIQUES[o.id]);
        return true;
      }
      if ((this.inventory[o.id] ?? 0) <= 0) {
        this.audio.play("ui");
        this.showHint(MAISON_OBJET_MANQUANT, 2.5);
        return true;
      }
      this.audio.play("ui");
      this.startFade(() => {
        if (removeItem(this.inventory, o.id, 1)) {
          this.maisonObjets.add(o.id);
          delete this.inventory[o.id]; // pas de « 0 » : l'objet n'est plus du tout dans le Sac
        }
        this.audio.play("pickup");
        this.showHint(MAISON_OBJET_POSE, 3);
        this.saveNow();
      });
      return true;
    }
    return false;
  }

  /** Le tap vise-t-il un meuble proche de Poulpette ? */
  private nearTap(wx: number, wy: number, target: { x: number; y: number }): boolean {
    if (Math.hypot(wx - target.x, wy - target.y) > TILE) return false;
    return Math.hypot(this.player.x - target.x, this.player.y - target.y) < TILE * 2.5;
  }

  private talkToMarmotte(npc: Npc): void {
    this.talkedTo.add(npc.id);
    this.audio.play("dialogue");
    // Quête tutoriel
    if (this.welcome.stage === "none") {
      this.dialogue.show(npc.name, MARMOTTE_INTRO);
      this.onDialogueEnd = () => {
        this.welcome.stage = "active";
        // Rattrapage : les Chats de l'île des Guilis ne repoussant plus, un
        // joueur qui en aurait tué avant de parler à Grosse Marmotte doit quand
        // même voir sa quête progresser.
        this.welcome.kills = Math.min(
          this.spawns.filter((s) => s.kind === "chat" && s.monster === null).length,
          QUEST_TARGET
        );
        this.controls.inventoryBadge = true;
        this.showHint(HINT_QUEST_WELCOME_START, 4);
      };
      return;
    }
    if (this.welcome.stage === "active") {
      if (this.welcome.kills >= QUEST_TARGET) {
        this.dialogue.show(npc.name, MARMOTTE_TURN_IN);
        this.onDialogueEnd = () => {
          this.welcome.stage = "done";
          addItem(this.inventory, "beignet", 2);
          this.showHint(HINT_QUEST_WELCOME_REWARD, 4);
          this.controls.inventoryBadge = true;
          this.audio.play("quest");
          if (this.player.addXp(20) > 0) this.onLevelUp();
        };
      } else {
        this.dialogue.show(npc.name, MARMOTTE_IN_PROGRESS);
      }
      return;
    }

    // Quête du voyage
    if (this.voyage.stage === "none") {
      this.dialogue.show(npc.name, MARMOTTE_VOYAGE_START);
      this.onDialogueEnd = () => {
        this.voyage.stage = "active";
        this.voyage.step = 1;
        this.boatUnlocked = true;
        this.worldMap.unlocked = new Set<MapId>(["guilis", "dodo"]);
        this.controls.inventoryBadge = true;
        this.audio.play("quest");
        this.showHint(HINT_QUEST_VOYAGE_START, 4);
        if (this.player.addXp(5) > 0) this.onLevelUp();
      };
      return;
    }
    if (this.voyage.stage === "active") {
      // Il faut avoir vu Tonton Ronron (étape 4) ET avoir la cassonade en poche
      const hasSugar = (this.inventory.cassonade ?? 0) >= VOYAGE_CASSONADE;
      if (this.voyage.step >= 4 && !hasSugar) {
        this.dialogue.show(npc.name, MARMOTTE_MISSING_SUGAR);
        return;
      }
      if (this.voyage.step >= 4 && hasSugar) {
        this.dialogue.show(npc.name, MARMOTTE_VOYAGE_TURN_IN);
        this.onDialogueEnd = () => {
          this.voyage.stage = "done";
          this.voyage.step = 4;
          removeItem(this.inventory, "cassonade", VOYAGE_CASSONADE);
          this.controls.inventoryBadge = true;
          this.audio.play("quest");
          this.showHint(HINT_QUEST_VOYAGE_REWARD, 4);
          if (this.player.addXp(10) > 0) this.onLevelUp();
        };
      } else {
        this.dialogue.show(npc.name, MARMOTTE_VOYAGE_PROGRESS);
      }
      return;
    }

    // Quête « Cap sur la Normandie »
    if (this.voyage.stage === "done") {
      if (this.capNormandie.stage === "none") {
        if (this.firstTime("marmotte:photo_hint")) {
          this.dialogue.show(npc.name, MARMOTTE_PHOTO_HINT);
        } else {
          this.dialogue.show(npc.name, MARMOTTE_PHOTO_REMINDER);
        }
        return;
      }
      if (this.capNormandie.stage === "active" && this.capNormandie.step === 1) {
        this.dialogue.show(npc.name, MARMOTTE_WHEREABOUTS);
        this.onDialogueEnd = () => {
          this.capNormandie.step = 2;
          this.worldMap.unlocked.add("normandie");
          this.audio.play("quest");
          this.showHint(HINT_NORMANDIE_UNLOCKED, 4);
          if (this.player.addXp(5) > 0) this.onLevelUp();
        };
        return;
      }
      if (this.capNormandie.stage === "active") {
        this.dialogue.show(
          npc.name,
          this.capNormandie.step >= 3 ? MARMOTTE_ESIGELEC_REMINDER : MARMOTTE_NORMANDIE_REMINDER
        );
        return;
      }
    }
    this.dialogue.show(npc.name, MARMOTTE_DONE);
  }

  private talkToChouette(npc: Npc): void {
    this.talkedTo.add(npc.id);
    this.audio.play("dialogue");
    if (this.voyage.stage !== "active") {
      this.dialogue.show(npc.name, CHOUETTE_DONE);
      return;
    }
    if (this.voyage.step <= 2 && !this.talkedTo.has("chouette_intro")) {
      this.talkedTo.add("chouette_intro");
      this.voyage.step = 2;
      this.dialogue.show(npc.name, CHOUETTE_INTRO);
      this.onDialogueEnd = () => {
        this.showHint(HINT_SUGAR_GARDEN, 4);
        this.controls.inventoryBadge = true;
      };
      return;
    }
    if (this.voyage.cassonade >= VOYAGE_CASSONADE) {
      if (this.voyage.step < 3) {
        this.dialogue.show(npc.name, CHOUETTE_TURN_IN);
        this.onDialogueEnd = () => {
          this.voyage.step = 4;
          addItem(this.inventory, "beignet", 2);
          this.controls.inventoryBadge = true;
          this.audio.play("quest");
          this.showHint(HINT_BRING_SUGAR_HOME, 4);
          if (this.player.addXp(5) > 0) this.onLevelUp();
        };
      } else {
        this.dialogue.show(npc.name, CHOUETTE_DONE);
      }
      return;
    }
    this.dialogue.show(npc.name, CHOUETTE_PROGRESS);
  }

  /** Vaches du champ de Normandie : pur décor, toujours la même réponse (propre à chaque vache). */
  private talkToVache(npc: Npc): void {
    this.audio.play("dialogue");
    this.dialogue.show(npc.name, npc.dialogue);
  }

  private talkToGeoffrey(npc: Npc): void {
    this.audio.play("dialogue");
    if (this.capNormandie.step < 4) {
      this.dialogue.show(npc.name, GEOFFREY_INTRO);
      this.onDialogueEnd = () => {
        this.capNormandie.step = 4;
      };
    } else {
      this.dialogue.show(npc.name, GEOFFREY_REPEAT);
    }
  }

  private talkToYoann(npc: Npc): void {
    this.audio.play("dialogue");
    if (this.hasItem("terrine")) {
      this.dialogue.show(npc.name, YOANN_REPEAT);
    } else {
      this.dialogue.show(npc.name, YOANN_INTRO);
      this.onDialogueEnd = () => {
        this.gainItem("terrine", 1);
        this.maps.normandie.unlockRotomagus();
      };
    }
  }

  /**
   * Dédé, au Rotomagus : révèle la piste du Luxembourg et fait apparaître le
   * bus (voir `Normandie.ts::unlockBus`). Pas de nouvel état de quête suivi
   * (comme Yoann/la terrine) : dérivé de `talkedTo` (voir le constructeur).
   */
  private talkToDede(npc: Npc): void {
    this.audio.play("dialogue");
    if (this.talkedTo.has("dede:bus_unlocked")) {
      this.dialogue.show(npc.name, DEDE_REPEAT);
    } else {
      this.dialogue.show(npc.name, DEDE_INTRO);
      this.onDialogueEnd = () => {
        this.talkedTo.add("dede:bus_unlocked");
        this.maps.normandie.unlockBus();
        this.worldMap.unlocked.add("luxembourg");
        this.showHint(HINT_NORMANDIE_BUS_APPEARED, 4);
      };
    }
  }

  /** Charel, à Clausen : pur décor en luxembourgeois, aucune quête ni objet — la clé est sur la table du fond. */
  private talkToCharel(npc: Npc): void {
    this.audio.play("dialogue");
    this.dialogue.show(npc.name, CHAREL_LINES);
  }

  private talkToPetitChoupisson(npc: Npc): void {
    this.audio.play("dialogue");
    if (this.capLuxembourg.step < 4) {
      this.dialogue.show(npc.name, PETIT_CHOUPISSON_INTRO);
      this.onDialogueEnd = () => {
        if (this.capLuxembourg.stage === "active" && this.capLuxembourg.step < 4) {
          this.capLuxembourg.step = 4;
        }
        this.showHint(HINT_BACK_TO_STATION, 4);
      };
    } else {
      this.dialogue.show(npc.name, PETIT_CHOUPISSON_REPEAT);
    }
  }

  /**
   * Christof, au Laboratoire mécatronique (DLR) : pose sa condition (nettoyer
   * la carte des Kehrbots et des Chariots fous), la rappelle avec les
   * compteurs, puis révèle qu'Anaelle (chatChoux) est partie avec Choupisson à
   * Audun-le-Tiche (étapes 2 à 4 de « Cap sur DLR »). Ni commerce ni quête annexe.
   */
  private talkToChristof(npc: Npc): void {
    this.audio.play("dialogue");
    const q = this.capDlr;
    if (q.step >= 4) {
      this.dialogue.show(npc.name, CHRISTOF_REPEAT);
    } else if (q.step === 3) {
      this.dialogue.show(npc.name, CHRISTOF_TURN_IN);
      this.onDialogueEnd = () => {
        this.talkedTo.add("christof:audun");
        this.capDlr.step = 4;
        this.controls.inventoryBadge = true;
        this.audio.play("quest");
        this.showHint(HINT_DLR_GO_TO_BUS, 4);
        if (this.player.addXp(15) > 0) this.onLevelUp();
      };
    } else if (q.step === 2) {
      this.dialogue.show(npc.name, christofReminder(q.kehrbots, q.chariots, DLR_KEHRBOTS, DLR_CHARIOTS));
    } else {
      this.dialogue.show(npc.name, CHRISTOF_INTRO);
      this.onDialogueEnd = () => {
        this.talkedTo.add("christof:met");
        const cq = this.capDlr;
        // Arrivée « à la main » (débogage) sans quête lancée : on la lance ici.
        if (cq.stage === "none") this.capDlr = { stage: "active", step: 1, kehrbots: 0, chariots: 0 };
        const dq = this.capDlr;
        // Carte déjà nettoyée avant de le rencontrer : retour direct à l'étape 3.
        const cleaned = dq.kehrbots >= DLR_KEHRBOTS && dq.chariots >= DLR_CHARIOTS;
        dq.step = cleaned ? 3 : 2;
        this.controls.inventoryBadge = true;
        this.showHint(
          cleaned ? HINT_DLR_ALREADY_CLEAN : HINT_DLR_CLEAN_UP,
          4
        );
      };
    }
  }

  /**
   * Propriétaire, au Dernier appartement (Audun-le-Tiche) : avant, il apprend
   * à Poulpette que chatChoux et Choupisson ont rendu l'appartement et lui
   * donne la clé de la boîte aux lettres (étape 1 -> 2) ; pendant, il rappelle
   * où est la boîte ; après la lettre, une réplique d'encouragement en boucle.
   * Ni commerce ni quête annexe.
   */
  private talkToProprietaire(npc: Npc): void {
    this.audio.play("dialogue");
    const q = this.capAudun;
    if (q.step >= 3) {
      this.dialogue.show(npc.name, PROPRIETAIRE_AFTER);
    } else if (q.step === 2) {
      this.dialogue.show(npc.name, PROPRIETAIRE_DURING);
    } else {
      this.dialogue.show(npc.name, PROPRIETAIRE_BEFORE);
      this.onDialogueEnd = () => {
        this.talkedTo.add("proprietaire");
        // Arrivée « à la main » (débogage) sans quête lancée : on la lance ici.
        if (this.capAudun.stage === "none") this.capAudun = { stage: "active", step: 1 };
        this.capAudun.step = 2;
        this.gainItem("cle_boite_aux_lettres", 1);
        this.showHint(HINT_GOT_MAILBOX_KEY, 4, true);
        this.audio.play("quest");
      };
    }
  }

  /**
   * Boîtes aux lettres de l'entrée du Dernier appartement : fermées sans la
   * clé ; avec la clé, première ouverture = la lettre de l'hôtel de Port de
   * Sóller (étape 2 -> 3, Port de Sóller apparaît sur la carte du monde) ;
   * ensuite la boîte est vide. La lettre se relit depuis le Sac.
   */
  private openMailbox(): void {
    if (this.capAudun.step >= 3) {
      this.dialogue.show(TITLE_BOITE_AUX_LETTRES, MAILBOX_EMPTY);
    } else if ((this.inventory.cle_boite_aux_lettres ?? 0) === 0) {
      this.dialogue.show(TITLE_BOITE_AUX_LETTRES, MAILBOX_LOCKED);
    } else {
      this.dialogue.show(TITLE_BOITE_AUX_LETTRES, MAILBOX_OPEN);
      this.onDialogueEnd = () => {
        this.gainItem("lettre_hotel_soller", 1);
        this.showHint(HINT_GOT_HOTEL_LETTER, 4, true);
        if (this.capAudun.stage === "active" && this.capAudun.step < 3) this.capAudun.step = 3;
        this.worldMap.unlocked.add("soller");
        this.audio.play("quest");
        if (this.player.addXp(15) > 0) this.onLevelUp();
      };
    }
  }

  /** Gag de la Serveuse : Poulpette, paëlla en main, s'enfuit à la promenade (fondu, retour devant le restaurant). */
  private fleeRestaurant(): void {
    if (this.capMajorque.stage === "active" && this.capMajorque.step < 2) this.capMajorque.step = 2;
    this.startFade(() => {
      const door = this.maps.soller.buildings.find((b) => b.door === "restaurant")!;
      this.enterMap("soller", door.outsideSpawn);
      this.saveNow();
    });
  }

  /** Serveuse : la blague de serveuse gourmande, puis un clin d'œil rassurant si Poulpette revient. */
  private talkToServeuse(npc: Npc): void {
    this.audio.play("dialogue");
    this.dialogue.show(npc.name, this.hasItem("paella_poulet") ? SERVEUSE_BACK : SERVEUSE_HELLO);
  }

  /**
   * Boulangère (« O PÉTRIN D'AUDUN ») : quête facultative. Première fois : elle
   * raconte que les Guêpes ont pris ses mirabelles et la quête démarre ; avec 3
   * mirabelles dans le Sac, la remise donne la Tarte aux mirabelles (les
   * mirabelles quittent le Sac) ; ensuite, une réplique de boucle. Si Poulpette
   * a déjà les 3 mirabelles à la première visite, la remise suit tout de suite.
   */
  private talkToBoulangere(npc: Npc): void {
    this.audio.play("dialogue");
    const q = this.boulangerie;
    const enough = (this.inventory.mirabelle ?? 0) >= BOULANGERIE_MIRABELLES;
    if (q.stage === "done") {
      this.dialogue.show(npc.name, BOULANGERE_DONE);
    } else if (q.stage === "active") {
      if (enough) {
        this.dialogue.show(npc.name, BOULANGERE_TURN_IN);
        this.onDialogueEnd = () => this.finishBoulangerie();
      } else {
        this.dialogue.show(npc.name, BOULANGERE_IN_PROGRESS);
      }
    } else {
      this.dialogue.show(npc.name, BOULANGERE_INTRO);
      this.onDialogueEnd = () => {
        this.boulangerie = { stage: "active", step: 1 };
        this.controls.inventoryBadge = true;
        this.audio.play("quest");
        this.showHint(HINT_BOULANGERIE_START, 4);
        if ((this.inventory.mirabelle ?? 0) >= BOULANGERIE_MIRABELLES) {
          this.dialogue.show(npc.name, BOULANGERE_TURN_IN);
          this.onDialogueEnd = () => this.finishBoulangerie();
        }
      };
    }
  }

  /** Remise des mirabelles : elles quittent le Sac, la Tarte aux mirabelles y entre, la quête est rendue. */
  private finishBoulangerie(): void {
    if (this.boulangerie.stage === "done" || (this.inventory.mirabelle ?? 0) < BOULANGERIE_MIRABELLES) return;
    delete this.inventory.mirabelle; // pas de « 0 » : les mirabelles ne sont plus du tout dans le Sac
    this.boulangerie = { stage: "done", step: 2 };
    this.gainItem("tarte_mirabelle", 1);
    this.showHint(HINT_GOT_TARTE, 4, true);
    this.audio.play("quest");
    if (this.player.addXp(10) > 0) this.onLevelUp();
    this.requestSave();
  }

  /**
   * Glacier (stand « Gelats Sóller », Port de Sóller) : quête facultative.
   * Première fois : ses clients ont fui à cause des Touristes et la quête
   * démarre ; les Touristes chassés ensuite sont comptés (`countCommerceKill`) ;
   * la remise donne la Glace à l'orange ; ensuite, une réplique de boucle.
   */
  private talkToGlacier(npc: Npc): void {
    this.audio.play("dialogue");
    const q = this.glacier;
    if (q.stage === "done") {
      this.dialogue.show(npc.name, GLACIER_DONE);
    } else if (q.stage === "active") {
      if (q.touristes >= GLACIER_TOURISTES) {
        this.dialogue.show(npc.name, GLACIER_TURN_IN);
        this.onDialogueEnd = () => this.finishGlacier();
      } else {
        this.dialogue.show(npc.name, GLACIER_IN_PROGRESS);
      }
    } else {
      this.dialogue.show(npc.name, GLACIER_INTRO);
      this.onDialogueEnd = () => {
        this.glacier = { stage: "active", step: 1, touristes: 0 };
        this.controls.inventoryBadge = true;
        this.audio.play("quest");
        this.showHint(HINT_GLACIER_START, 4);
      };
    }
  }

  /** Remise de la terrasse libérée : la Glace à l'orange entre dans le Sac, la quête est rendue. */
  private finishGlacier(): void {
    if (this.glacier.stage === "done" || this.glacier.touristes < GLACIER_TOURISTES) return;
    this.glacier = { stage: "done", step: 2, touristes: GLACIER_TOURISTES };
    this.gainItem("glace_orange", 1);
    this.showHint(HINT_GOT_GLACE, 4, true);
    this.audio.play("quest");
    if (this.player.addXp(10) > 0) this.onLevelUp();
    this.requestSave();
  }

  /**
   * Bébé-Poulpette, chambre 44 : retrouvailles, puis elle propose de rentrer
   * ensemble ; Poulpette dit oui et le jeu fond au noir (étapes 4 et 5 de
   * « Cap sur Majorque »), puis enchaîne sur la dernière carte, l'Est de la
   * Moselle frontalière, dont la quête « Cap sur la Moselle » démarre.
   */
  private talkToBebePoulpette(npc: Npc): void {
    this.audio.play("dialogue");
    this.dialogue.show(npc.name, BEBE_POULPETTE_LINES);
    this.onDialogueEnd = () => {
      this.talkedTo.add("bebe_poulpette");
      // L'étape 4 n'est jamais sauvegardée seule : la quête passe directement à
      // done/5 dans le fondu (sinon quitter pendant le fondu perdrait la fin).
      this.controls.inventoryBadge = true;
      this.audio.play("quest");
      if (this.player.addXp(25) > 0) this.onLevelUp();
      this.startFade(() => {
        // Un seul état cohérent à chaque écriture : « Cap sur Majorque » close ET
        // « Cap sur la Moselle » démarrée dans la même sauvegarde (Petit-Choupisson
        // quitte alors Belval, `capMajorque.step >= 5`).
        this.capMajorque.step = 5;
        this.capMajorque.stage = "done";
        this.capMoselle = { stage: "active", step: 1 };
        this.enterMap("moselle", this.maps.moselle.spawn);
        this.showHint(MOSELLE_ARRIVEE_INDICE, 4);
        this.saveNow();
      });
    };
  }

  /**
   * chatChoux et Choupisson, dans le salon : la scène finale, trois échanges
   * courts qui s'enchaînent, puis la fin du jeu. Un tap sur l'un ou l'autre
   * lance la même scène. Une fois la fin vue, une réplique de boucle.
   */
  private talkTochatChoux(): void {
    this.audio.play("dialogue");
    if (this.capMoselle.step >= 2) {
      this.dialogue.show(MOSELLE_TITRE_SCENE, MOSELLE_BOUCLE_COUPLE);
      return;
    }
    this.dialogue.show(MOSELLE_TITRE_SCENE, MOSELLE_SCENE[0]);
    this.onDialogueEnd = () => {
      this.dialogue.show(MOSELLE_TITRE_SCENE, MOSELLE_SCENE[1]);
      this.onDialogueEnd = () => {
        this.dialogue.show(MOSELLE_TITRE_SCENE, MOSELLE_SCENE[2]);
        this.onDialogueEnd = () => this.finishGame();
      };
    };
  }

  /**
   * Fin du jeu : « Cap sur la Moselle » terminée (étape 2), l'arrêt de bus de la
   * carte extérieure apparaît et devient joignable depuis la carte du monde,
   * puis écran « Fin » plein écran. Rien n'est écrit entre deux : l'état est
   * sauvegardé d'un bloc. (Une cinématique de fin est prévue en v2.)
   */
  private finishGame(): void {
    this.capMoselle = { stage: "done", step: 2 };
    this.maps.moselle.unlockBus();
    this.worldMap.unlocked.add("moselle");
    this.worldMap.revealed.add("moselle");
    this.controls.inventoryBadge = true;
    this.audio.play("quest");
    this.endScreen = { open: true, at: this.elapsed };
    this.audio.setScene(FIN_SCENE);
    this.saveNow();
  }

  /** Bébé-Poulpette, chambre de chatChoux et Choupisson : elle espère que Poulpette restera longtemps (facultatif, ne déclenche rien). */
  private talkToBebePoulpetteMoselle(npc: Npc): void {
    this.audio.play("dialogue");
    this.dialogue.show(npc.name, this.capMoselle.step >= 2 ? MOSELLE_BEBE_BOUCLE : MOSELLE_BEBE_LINES);
  }

  /** Petit-Choupisson, deuxième chambre : il finit enfin sa phrase (facultatif, ne déclenche rien). */
  private talkToPetitChoupissonMoselle(npc: Npc): void {
    this.audio.play("dialogue");
    this.dialogue.show(npc.name, this.capMoselle.step >= 2 ? MOSELLE_PETIT_BOUCLE : MOSELLE_PETIT_LINES);
  }

  private upgradeHouse(): boolean {
    if (this.houseLevel >= HOUSE_MAX_LEVEL) return false;
    const next = HOUSE_UPGRADES.find((u) => u.level === this.houseLevel + 1);
    if (!next) return false;
    for (const c of next.cost) {
      if ((this.inventory[c.id as ItemId] ?? 0) < c.count) return false;
    }
    for (const c of next.cost) removeItem(this.inventory, c.id as ItemId, c.count);
    this.houseLevel = next.level;
    this.player.houseLevel = this.houseLevel;
    this.player.hp = this.player.maxHp;
    // La pièce s'agrandit : on régénère l'intérieur et on y replace Poulpette
    this.maps.maison = new HomeInterior(this.houseLevel);
    this.housePanel.open = false;
    this.audio.play("upgrade");
    this.startFade(() => {
      this.enterMap("maison", this.maps.maison.spawn, false);
      this.showHint(hintHouseUpgraded(next.name), 4);
      this.saveNow();
    });
    return true;
  }

  /**
   * Vrai une seule fois par clé, pour de bon : les messages d'ambiance
   * (nom du lieu, entrée dans la maison, embarquement) ne se répètent pas
   * à chaque passage. Mémorisé dans la sauvegarde.
   */
  private firstTime(key: string): boolean {
    if (this.seen.has(key)) return false;
    this.seen.add(key);
    this.requestSave();
    return true;
  }

  /** `bagIcon` : mini-sac dessiné au bout du bandeau (objet parti dans le Sac). */
  private showHint(text: string, seconds: number, bagIcon = false): void {
    this.hint = { text, until: this.elapsed + seconds, bagIcon };
  }

  private addFloatingText(x: number, y: number, text: string): void {
    this.floatingTexts.push({ x, y, text, ttl: 0.8 });
  }

  private resize(): void {
    // Résolution réelle de l'écran (jusqu'à 3x) : plafonné à 2, le navigateur
    // étirait le canvas avec lissage sur les téléphones à 2,6-3x, et tout le
    // pixel art devenait flou. Si le téléphone n'arrive pas à tenir 60 fps à
    // 3x, la boucle redescend le plafond à 2 (voir start()).
    const dpr = Math.min(window.devicePixelRatio || 1, this.dprCap);
    this.width = window.innerWidth;
    this.height = window.innerHeight;
    this.canvas.width = Math.round(this.width * dpr);
    this.canvas.height = Math.round(this.height * dpr);
    this.ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    // Pixel art : pas de lissage, sinon les sprites deviennent flous
    this.ctx.imageSmoothingEnabled = false;
    // Zoom entier : chaque pixel d'asset (1 unité monde) couvre un nombre
    // ENTIER de pixels réels de l'écran. Avec un facteur non entier (≈ 3,38
    // sur un téléphone 1080p), certaines rangées de pixels faisaient 3 pixels
    // d'écran et d'autres 4 : le pixel art paraissait irrégulier. On garde le
    // facteur entier le plus proche de « 10 cases de haut » ; la hauteur
    // visible varie donc un peu selon l'écran (≈ 11 cases sur un 1080p).
    const devicePerUnit = Math.max(1, Math.round((this.height * dpr) / (VISIBLE_TILES_Y * TILE)));
    this.scale = devicePerUnit / dpr;
    // Pixels d'interface (HUD, Sac) : un nombre entier de pixels réels chacun,
    // taille CSS stable d'un écran à l'autre (voir ui/UiPixels.ts).
    setUiDensity(dpr);
    this.controls.layout(this.width, this.height);
  }

  // ----------------------------------------------------------------- boucle

  /** Plafond de densité du canvas : 3, ramené à 2 si le téléphone rame. */
  private dprCap = 3;
  /** Durée moyenne d'une image (ms), lissée : juge si le plafond tient. */
  private frameMsAvg = 16.7;

  start(): void {
    this.lastTime = performance.now();
    const frame = (now: number) => {
      const frameMs = now - this.lastTime;
      const rawDt = Math.min(frameMs / 1000, 0.25);
      this.lastTime = now;
      // Repli de performance : après 4 s de jeu, si une image prend en moyenne
      // plus de 18 ms (moins de ~55 fps), on redescend à 2x, une fois pour
      // toutes. Les pauses d'onglet (> 250 ms) ne comptent pas.
      if (frameMs < 250) this.frameMsAvg = this.frameMsAvg * 0.95 + frameMs * 0.05;
      if (
        this.dprCap === 3 &&
        this.elapsed > 4 &&
        this.frameMsAvg > 18 &&
        (window.devicePixelRatio || 1) > 2
      ) {
        this.dprCap = 2;
        this.resize();
      }
      this.accumulator += rawDt;
      while (this.accumulator >= FIXED_DT) {
        this.update(FIXED_DT);
        this.accumulator -= FIXED_DT;
      }
      this.render();
      requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
  }

  private update(dt: number): void {
    // Écran titre : seul son horloge avance (le monde, l'horloge de jeu, les
    // minuteurs et l'autosave sont gelés). Pendant le fondu de démarrage
    // (`fade > 0`) on retombe dans le chemin normal, qui gère le fondu.
    if (this.title.open) {
      this.title.update(dt);
      if (this.fade <= 0) {
        this.controls.inputMode = "panel";
        return;
      }
    }
    this.elapsed += dt;
    // Renseigné à chaque tick, y compris en pause : un panneau ouvert doit
    // recevoir tous les taps, boutons du HUD compris.
    this.controls.inputMode = this.title.open || this.dialogue.open || this.worldMap.open || this.housePanel.open || this.endScreen.open || this.fade > 0 || this.sleep > 0
      ? "panel"
      : this.inventoryPanel.open
        ? "inventory"
        : "game";
    // Inertie du défilement du Sac (pas de temps du jeu, aucun timer à part)
    if (this.inventoryPanel.open) this.inventoryPanel.update(dt);
    this.audio.setSleeping(this.sleep > 0);

    // Transition en cours : la bascule se fait au milieu du fondu
    if (this.fade > 0) {
      const before = this.fade;
      this.fade -= dt;
      // La carte bascule pile au milieu, quand l'écran est entièrement noir
      if (before > FADE_HALF && this.fade <= FADE_HALF && this.fadeAction) {
        const action = this.fadeAction;
        this.fadeAction = null;
        action();
      }
      this.updateCamera();
      return;
    }
    // Sieste en cours : Poulpette ne bouge pas, seul l'effet visuel avance
    if (this.sleep > 0) {
      this.sleep = Math.max(0, this.sleep - dt);
      if (this.sleep === 0) this.showHint(HINT_NAP_DONE, 2.5);
      this.updateCamera();
      return;
    }
    if (this.paused) return;
    if (this.portalLock > 0) this.portalLock -= dt;

    this.player.update(dt, this.controls.direction, this.map);
    for (const npc of this.npcs) npc.update(dt);
    let threatened = false;
    for (const spawn of this.spawns) {
      const m = spawn.monster;
      if (m) {
        if (!DEBUG.freezeMonsters) m.update(dt, this.player, this.map);
        if (!m.alive) this.onMonsterKilled(spawn);
        else if (m.aggro && !DEBUG.freezeMonsters) threatened = true;
        if (m.telegraphStarted) {
          m.telegraphStarted = false;
          this.audio.play("charge");
        }
      } else {
        this.updateRespawn(spawn, dt);
      }
    }
    this.audio.setCombat(threatened);
    if (this.bubbles.update(dt, this.player, this.map)) this.audio.play("hurt");
    this.updateNodes();
    this.checkPortals();
    this.checkLockedDoor();

    for (let i = this.floatingTexts.length - 1; i >= 0; i--) {
      const ft = this.floatingTexts[i];
      ft.ttl -= dt;
      ft.y -= 18 * dt;
      if (ft.ttl <= 0) this.floatingTexts.splice(i, 1);
    }

    if (this.player.hp <= 0) {
      this.player.x = this.map.respawn.x;
      this.player.y = this.map.respawn.y;
      this.player.hp = this.player.maxHp;
      this.player.invulnTimer = 2;
      this.audio.play("defeat");
      this.showHint(
        this.currentMapId === "dodo" ? HINT_DEFEAT_DODO : HINT_DEFEAT,
        3
      );
      this.requestSave();
    }

    this.autosaveTimer += dt;
    if (this.autosaveTimer >= AUTOSAVE_INTERVAL || this.saveDirty) {
      this.autosaveTimer = 0;
      this.saveNow();
    }

    this.controls.dashUnlocked = this.player.skillUnlocked;
    this.controls.dashCooldownFrac = Math.max(
      0,
      this.player.dashCooldown / this.player.dashCooldownMax
    );
    this.updateCamera();
  }

  private updateCamera(): void {
    const viewW = this.width / this.scale;
    const viewH = this.height / this.scale;
    const worldW = this.map.width * TILE;
    const worldH = this.map.height * TILE;
    // Carte plus petite que l'écran (intérieurs) : on centre au lieu de borner
    this.camera.x =
      worldW < viewW ? (worldW - viewW) / 2 : Math.max(0, Math.min(this.player.x - viewW / 2, worldW - viewW));
    this.camera.y =
      worldH < viewH ? (worldH - viewH) / 2 : Math.max(0, Math.min(this.player.y - viewH / 2, worldH - viewH));
  }

  /**
   * Approche de la porte verrouillée de l'Appartement miteux sans la clé :
   * un dialogue prévient Poulpette, une seule fois à l'entrée de la zone. Le
   * détecteur se réarme quand elle s'éloigne. Aucune allocation.
   */
  private checkLockedDoor(): void {
    // La porte verrouillée de la carte courante : Appartement miteux (sans la
    // clé de Clausen) à Luxembourg-Ville, AirBnb humide (sans la clé de la
    // table de pique-nique) à DLR. Aucune allocation : on ne garde que des
    // nombres et une référence de texte.
    let doorX = 0;
    let doorY = 0;
    let lines: string[] | null = null;
    if (this.currentMapId === "luxembourg" && !this.maps.luxembourg.appartementMiteuxUnlocked) {
      for (const b of this.maps.luxembourg.buildings) {
        if (b.door !== "appartementMiteux") continue;
        doorX = b.doorX;
        doorY = b.doorY;
        lines = APPARTEMENT_LOCKED;
      }
    } else if (this.currentMapId === "dlr" && !this.maps.dlr.airbnbUnlocked) {
      for (const b of this.maps.dlr.buildings) {
        if (b.door !== "airbnb") continue;
        doorX = b.doorX;
        doorY = b.doorY;
        lines = AIRBNB_LOCKED;
      }
    }
    if (lines === null) {
      this.lockedDoorNear = false;
      return;
    }
    const dx = Math.abs(this.player.x - doorX);
    const dy = Math.abs(this.player.y - doorY);
    const near = dx < TILE * 1.6 && dy < TILE * 2;
    const far = dx > TILE * 3 || dy > TILE * 3.5;
    if (far) this.lockedDoorNear = false;
    if (!near || this.lockedDoorNear) return;
    // Un dialogue ou un panneau déjà ouvert, ou un fondu : on attend, sans armer.
    if (this.dialogue.open || this.worldMap.open || this.housePanel.open || this.inventoryPanel.open) return;
    if (this.fade > 0 || this.sleep > 0) return;
    this.lockedDoorNear = true;
    this.audio.play("dialogue");
    this.dialogue.show(TITLE_DOOR_LOCKED, lines);
  }

  /** Portails : portes (maison, Premier appartement, ESIGELEC), sorties, bateau. */
  private checkPortals(): void {
    if (this.portalLock > 0) return;
    const tile = this.map.get(Math.floor(this.player.x / TILE), Math.floor(this.player.y / TILE));
    // La zone élargie ne compte que depuis le ponton ou le Bato lui-même :
    // sans cette condition, une simple tuile de plage/eau peu profonde
    // voisine qui chevauche le rectangle (mesuré sur la carte peinte)
    // déclencherait le portail à tort.
    const onBoat = tile === Tile.Boat || (tile === Tile.Pontoon && this.inBoatZone());
    // Le bus n'a pas de zone élargie (pas de carte peinte à déborder pour
    // l'instant, voir `Normandie.ts::unlockBus`/`LuxembourgVille.ts`) : une
    // seule tuile suffit, comme pour les portes.
    const onBus = tile === Tile.Bus;
    const isDoor =
      tile === Tile.Door ||
      tile === Tile.DoorApartment ||
      tile === Tile.DoorEsigelec ||
      tile === Tile.DoorDst ||
      tile === Tile.DoorBoucherie ||
      tile === Tile.DoorRotomagus ||
      tile === Tile.DoorClausen ||
      tile === Tile.DoorAppartementMiteux ||
      tile === Tile.DoorChambre ||
      tile === Tile.DoorLabo ||
      tile === Tile.DoorAirbnb ||
      tile === Tile.DoorDernierApp ||
      tile === Tile.DoorCarrefour ||
      tile === Tile.DoorHotel ||
      tile === Tile.DoorRestaurant ||
      tile === Tile.DoorChambre44 ||
      tile === Tile.DoorStairs ||
      tile === Tile.DoorMoselle ||
      tile === Tile.DoorRoom;
    if (!isDoor && tile !== Tile.Exit && !onBoat && !onBus) {
      this.portalArmed = true; // sortie de la zone : le portail se réarme
      return;
    }
    if (!this.portalArmed) return;
    this.portalArmed = false;

    // Cartes à liaisons déclarées (maison de la Moselle : plusieurs sorties,
    // escaliers et portes intérieures du même type) : la destination est lue
    // dans `GameMap.links`, par case.
    const link = tile === Tile.Exit || tile === Tile.DoorRoom || tile === Tile.DoorStairs ? this.linkUnderPlayer() : null;
    if (link) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap(link.to, link.arrive);
        this.saveNow();
      });
      return;
    }

    if (tile === Tile.DoorMoselle) {
      // Porte d'entrée de la maison de chatChoux et Choupisson : on entre par le grand salon
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("salonMoselle", this.maps.salonMoselle.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.Door) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("maison", this.maps.maison.spawn);
        // Les lignes d'ambiance ne se rejouent pas à chaque entrée ; la
        // version « maison améliorée » a droit à son propre passage.
        const key = this.houseLevel > 1 ? "home:upgraded" : "home:first";
        if (this.firstTime(key)) {
          this.dialogue.show(
            TITLE_MAISON,
            this.houseLevel > 1 ? HOME_AMBIANCE_UPGRADED : HOME_AMBIANCE
          );
        }
        this.saveNow();
      });
    } else if (tile === Tile.DoorApartment) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("appartement", this.maps.appartement.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorEsigelec) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("esigelecHall", this.maps.esigelecHall.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorDst) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("devoirSurveille", this.maps.devoirSurveille.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorBoucherie) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("boucherie", this.maps.boucherie.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorRotomagus) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("rotomagus", this.maps.rotomagus.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorClausen) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("clausenBar", this.maps.clausenBar.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorAppartementMiteux) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("appartementMiteux", this.maps.appartementMiteux.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorChambre) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("appartementMiteuxChambre", this.maps.appartementMiteuxChambre.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorLabo) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("laboMecatronique", this.maps.laboMecatronique.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.DoorAirbnb) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("airbnbHumide", this.maps.airbnbHumide.spawn);
        this.saveNow();
      });
    } else if (
      tile === Tile.DoorDernierApp ||
      tile === Tile.DoorCarrefour ||
      tile === Tile.DoorHotel ||
      tile === Tile.DoorRestaurant ||
      tile === Tile.DoorChambre44
    ) {
      const target: MapId =
        tile === Tile.DoorDernierApp
          ? "hallImmeuble"
          : tile === Tile.DoorCarrefour
            ? "carrefour"
            : tile === Tile.DoorHotel
              ? "hotelSoller"
              : tile === Tile.DoorRestaurant
                ? "restaurantPaella"
                : "chambre44";
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap(target, this.maps[target].spawn);
        // Chambre 44 atteinte : étape 3 de « Cap sur Majorque » (Bébé-Poulpette pas encore rencontrée)
        if (target === "chambre44" && this.capMajorque.stage === "active" && this.capMajorque.step < 3) {
          this.capMajorque.step = 3;
          this.controls.inventoryBadge = true;
        }
        this.saveNow();
      });
    } else if (tile === Tile.DoorStairs) {
      // Pied de l'escalier du hall : on monte au Dernier appartement
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("dernierAppartement", this.maps.dernierAppartement.spawn);
        this.saveNow();
      });
    } else if (tile === Tile.Exit) {
      this.audio.play("portal");
      const from = this.currentMapId;
      this.startFade(() => {
        if (from === "dernierAppartement") {
          // On redescend l'escalier : arrivée au pied de l'escalier du hall
          this.enterMap("hallImmeuble", this.maps.hallImmeuble.returnFromStairs);
        } else if (from === "hallImmeuble" || from === "carrefour") {
          const doorKind = from === "hallImmeuble" ? "dernierAppartement" : "carrefour";
          const door = this.maps.audun.buildings.find((b) => b.door === doorKind)!;
          this.enterMap("audun", door.outsideSpawn);
        } else if (from === "hotelSoller" || from === "restaurantPaella") {
          const doorKind = from === "hotelSoller" ? "hotel" : "restaurant";
          const door = this.maps.soller.buildings.find((b) => b.door === doorKind)!;
          this.enterMap("soller", door.outsideSpawn);
        } else if (from === "chambre44") {
          this.enterMap("hotelSoller", this.maps.hotelSoller.returnFromChambre);
        } else if (from === "laboMecatronique" || from === "airbnbHumide") {
          const doorKind = from === "laboMecatronique" ? "labo" : "airbnb";
          const door = this.maps.dlr.buildings.find((b) => b.door === doorKind)!;
          this.enterMap("dlr", door.outsideSpawn);
        } else if (from === "appartement" || from === "esigelecHall" || from === "boucherie" || from === "rotomagus") {
          const doorKind =
            from === "appartement"
              ? "apartment"
              : from === "esigelecHall"
                ? "esigelec"
                : from === "boucherie"
                  ? "boucherie"
                  : "rotomagus";
          const door = this.maps.normandie.buildings.find((b) => b.door === doorKind)!;
          this.enterMap("normandie", door.outsideSpawn);
        } else if (from === "devoirSurveille") {
          this.enterMap("esigelecHall", this.maps.esigelecHall.returnFromDst);
        } else if (from === "clausenBar" || from === "appartementMiteux") {
          const doorKind = from === "clausenBar" ? "clausen" : "appartementMiteux";
          const door = this.maps.luxembourg.buildings.find((b) => b.door === doorKind)!;
          this.enterMap("luxembourg", door.outsideSpawn);
        } else if (from === "appartementMiteuxChambre") {
          this.enterMap("appartementMiteux", this.maps.appartementMiteux.returnFromChambre);
        } else {
          this.enterMap("guilis", this.maps.guilis.doorSpawn);
        }
        this.saveNow();
      });
    } else if (onBoat) {
      this.portalLock = PORTAL_LOCK * 3;
      this.pushBackFromTravelSpot();
      if (!this.boatUnlocked) {
        this.dialogue.show(TITLE_BATO, BOAT_LOCKED);
        return;
      }
      this.audio.play("portal");
      if (this.firstTime("boat:depart")) {
        this.dialogue.show(TITLE_BATO, BOAT_DEPART);
        this.onDialogueEnd = () => this.worldMap.show(this.currentMapId);
      } else {
        // Ensuite, on va droit à la carte du monde
        this.worldMap.show(this.currentMapId);
      }
    } else if (onBus) {
      this.portalLock = PORTAL_LOCK * 3;
      this.pushBackFromTravelSpot();
      this.audio.play("portal");
      if (this.firstTime("bus:depart")) {
        this.dialogue.show(TITLE_BUS, BUS_DEPART);
        this.onDialogueEnd = () => this.worldMap.show(this.currentMapId);
      } else if (
        this.currentMapId === "luxembourg" &&
        this.capLuxembourg.step === 4 &&
        this.firstTime("luxembourg:dlr_hint")
      ) {
        // Panneau des départs de la Gare centrale : indice DLR (voir
        // GAME_DESIGN.md section 6). DLR lui-même n'est pas implémenté —
        // juste le hint que la destination est désormais envisageable.
        this.dialogue.show(TITLE_PANNEAU_DEPARTS, DLR_HINT);
        this.onDialogueEnd = () => {
          if (this.capLuxembourg.stage === "active" && this.capLuxembourg.step < 5) {
            this.capLuxembourg.step = 5;
          }
          // DLR apparaît sur la carte du monde (dérivé de l'étape 5, recalculé à chaque entrée de carte)
          if (this.capLuxembourg.step >= 5) this.worldMap.unlocked.add("dlr");
          this.worldMap.show(this.currentMapId);
        };
      } else if (this.currentMapId === "dlr" && this.capDlr.stage === "active" && this.capDlr.step === 4) {
        // Bus de DLR, Christof a révélé qu'Anaelle est partie à Audun-le-Tiche :
        // étape 5. Audun-le-Tiche apparaît sur la carte du monde (dérivé de
        // l'étape 5, recalculé à chaque entrée de carte).
        this.dialogue.show(TITLE_BUS, AUDUN_DEPART);
        this.onDialogueEnd = () => {
          if (this.capDlr.step < 5) this.capDlr.step = 5;
          this.worldMap.unlocked.add("audun");
          this.controls.inventoryBadge = true;
          this.worldMap.show(this.currentMapId);
        };
      } else if (this.currentMapId === "audun" && this.capAudun.stage === "active" && this.capAudun.step === 3) {
        // Bus d'Audun-le-Tiche, lettre de l'hôtel lue : Majorque est proposé
        // (étape 4, fin de « Cap sur Audun-le-Tiche »).
        this.dialogue.show(TITLE_BUS, MAJORQUE_DEPART);
        this.onDialogueEnd = () => {
          this.capAudun.step = 4;
          this.capAudun.stage = "done";
          this.worldMap.unlocked.add("soller");
          this.controls.inventoryBadge = true;
          this.audio.play("quest");
          this.worldMap.show(this.currentMapId);
        };
      } else {
        this.worldMap.show(this.currentMapId);
      }
    }
  }

  /** Liaison déclarée (`GameMap.links`) de la tuile sous Poulpette, ou null. N'est appelée qu'au franchissement d'un portail. */
  private linkUnderPlayer(): MapLink | null {
    const links = this.map.links;
    if (!links) return null;
    const tx = Math.floor(this.player.x / TILE);
    const ty = Math.floor(this.player.y / TILE);
    for (let i = 0; i < links.length; i++) {
      if (links[i].tx === tx && links[i].ty === ty) return links[i];
    }
    return null;
  }

  /**
   * Le Bato peint déborde de sa tuile `Tile.Boat` : le portail se déclenche
   * dès que Poulpette entre dans la zone mesurée sur la carte (voir
   * `GameMap.boatZone`), pas seulement en marchant pile sur la tuile.
   */
  private inBoatZone(): boolean {
    const z = this.map.boatZone;
    if (!z) return false;
    return this.player.x >= z.x0 && this.player.x <= z.x1 && this.player.y >= z.y0 && this.player.y <= z.y1;
  }

  /**
   * Écarte Poulpette de la tuile du bateau ou du bus, sans la pousser dans un
   * mur. Avec `boatZone` (plus grande qu'une seule tuile), ce recul ne sort
   * pas toujours complètement de la zone : sans conséquence, `portalArmed`
   * reste simplement à `false` tant qu'elle y est, le portail ne se
   * redéclenche pas tout seul — il faut juste s'écarter pour le réarmer.
   */
  private pushBackFromTravelSpot(): void {
    const back = this.player.y - TILE * 0.8;
    if (!this.map.collides(this.player.x, back, this.player.radius)) this.player.y = back;
  }

  private updateRespawn(spawn: SpawnPoint, dt: number): void {
    spawn.timer -= dt;
    if (spawn.timer > 0) return;
    const viewW = this.width / this.scale;
    const viewH = this.height / this.scale;
    const onScreen =
      spawn.x > this.camera.x - TILE &&
      spawn.x < this.camera.x + viewW + TILE &&
      spawn.y > this.camera.y - TILE &&
      spawn.y < this.camera.y + viewH + TILE;
    const nearPlayer = Math.hypot(spawn.x - this.player.x, spawn.y - this.player.y) < 200;
    if (!onScreen && !nearPlayer) {
      spawn.monster = this.makeMonster(spawn.kind, spawn.x, spawn.y);
      delete this.spawnsKilled[spawn.key];
    }
  }

  /** Ramassage au contact des ressources : une fois prise, une ressource ne repousse plus. */
  private updateNodes(): void {
    for (const node of this.nodes) {
      if ((this.nodesTaken[node.key] ?? 0) !== 0) continue;
      if (Math.hypot(node.x - this.player.x, node.y - this.player.y) < this.player.radius + 8) {
        this.nodesTaken[node.key] = Date.now();
        this.gainItem("cassonade", Math.random() < 0.2 ? 2 : 1);
        this.saveNow();
      }
    }
  }

  // ------------------------------------------------------------------ rendu

  /** Avant-plan 2.5D de la carte courante (atlas chargé à la demande). */
  private readonly avantPlan = new AvantPlan();
  /** Le fond peint de la carte courante a été dessiné à cette image. */
  private paintedDrawn = false;

  /** Tri en Y de l'avant-plan : tableaux pré-alloués (agrandis seulement si besoin). */
  private sortRefs: (Npc | Monster | null)[] = [];
  private sortKeys = new Float64Array(64);
  private sortOrder = new Int32Array(64);

  /**
   * Dessine PNJ, monstres et Poulpette triés par clé de pieds, avec les pièces
   * d'avant-plan intercalées (voir AvantPlan.ts). Tri par insertion stable :
   * quelques dizaines d'entités, aucune allocation hors agrandissement.
   */
  private drawEntitiesSorted(ctx: CanvasRenderingContext2D): void {
    const cap = this.npcs.length + this.spawns.length + 1;
    if (cap > this.sortKeys.length) {
      this.sortKeys = new Float64Array(cap * 2);
      this.sortOrder = new Int32Array(cap * 2);
    }
    const refs = this.sortRefs;
    const keys = this.sortKeys;
    const order = this.sortOrder;
    let n = 0;
    for (const npc of this.npcs) {
      refs[n] = npc;
      keys[n] = npc.sortKey(this.sprites);
      n++;
    }
    for (const spawn of this.spawns) {
      const m = spawn.monster;
      if (!m || !m.alive) continue;
      refs[n] = m;
      keys[n] = m.sortKey(this.sprites);
      n++;
    }
    // Poulpette en dernier (null) : à clé égale, elle passe au-dessus
    refs[n] = null;
    keys[n] = this.player.y;
    n++;
    for (let i = 0; i < n; i++) {
      const k = keys[i];
      let j = i - 1;
      while (j >= 0 && keys[order[j]] > k) {
        order[j + 1] = order[j];
        j--;
      }
      order[j + 1] = i;
    }
    this.bubbles.draw(ctx, this.elapsed, this.sprites);
    for (let i = 0; i < n; i++) {
      const o = order[i];
      this.avantPlan.drawBefore(ctx, keys[o]);
      const e = refs[o];
      if (e === null) this.player.draw(ctx, this.sprites, true);
      else if (e instanceof Npc) e.draw(ctx, this.elapsed, this.sprites, true);
      else e.draw(ctx, this.sprites, this.elapsed, true);
    }
    for (let i = 0; i < n; i++) refs[i] = null; // ne retient pas d'entité d'une carte quittée
    this.avantPlan.flush(ctx);
  }

  private render(): void {
    const ctx = this.ctx;
    if (this.title.open) {
      // Écran titre : plein écran, le monde n'est pas dessiné (pause). `ready`
      // attend les planches (3 s au plus, si le réseau traîne).
      this.title.draw(ctx, this.width, this.height, this.sprites, this.spritesLoaded || this.title.t > 3, GAME_VERSION);
      this.drawFade(ctx);
      return;
    }
    // Fond uni seulement si la carte peinte ne couvre pas tout l'écran : une
    // passe plein écran de moins par image (compte à 3x sur mobile).
    if (!this.paintedMapCoversView()) {
      ctx.fillStyle =
        this.currentMapId === "maison" || DARK_BACKDROP_MAPS.has(this.currentMapId)
          ? "#0f1424"
          : TILE_COLORS[Tile.Water];
      ctx.fillRect(0, 0, this.width, this.height);
    }

    ctx.save();
    ctx.scale(this.scale, this.scale);
    ctx.translate(-this.camera.x, -this.camera.y);

    this.drawMap(ctx);
    this.drawNodes(ctx);
    // Avant-plan 2.5D : si la carte en a un de prêt, les « ! », barres de vie
    // et zone d'attaque sont différés derrière lui (dessinés juste après).
    // `begin` est appelé à chaque image : c'est lui qui suit les changements de carte.
    const avant = this.avantPlan.begin(
      this.currentMapId,
      this.paintedDrawn,
      this.sprites.delivered,
      this.map.width * TILE,
      this.map.height * TILE,
      this.camera.x,
      this.camera.y,
      this.width / this.scale,
      this.height / this.scale
    );
    if (avant) {
      // Tri en Y : pièces et entités intercalées (haut des arbres, toits)
      this.drawEntitiesSorted(ctx);
    } else {
      for (const npc of this.npcs) npc.draw(ctx, this.elapsed, this.sprites, false);
      for (const spawn of this.spawns) spawn.monster?.draw(ctx, this.sprites, this.elapsed, false);
      this.bubbles.draw(ctx, this.elapsed, this.sprites);
      this.player.draw(ctx, this.sprites, false);
    }
    if (avant) {
      for (const npc of this.npcs) npc.drawOverlay(ctx);
      for (const spawn of this.spawns) spawn.monster?.drawOverlay(ctx);
      this.player.drawOverlay(ctx);
    }
    this.drawFloatingTexts(ctx);
    if (this.sleep > 0) this.drawSleepFx(ctx);
    if (DEBUG.hitboxes) this.drawHitboxes(ctx);

    ctx.restore();

    this.drawHud(ctx);
    this.controls.draw(ctx, this.sprites);
    this.inventoryPanel.draw(
      ctx,
      this.width,
      this.height,
      this.inventory,
      this.player,
      this.welcome,
      this.voyage,
      this.capNormandie,
      this.capLuxembourg,
      this.capDlr,
      this.capAudun,
      this.capMajorque,
      this.capMoselle,
      this.boulangerie,
      this.glacier,
      this.sprites
    );
    this.housePanel.draw(ctx, this.width, this.height, this.houseLevel, this.inventory, this.sprites);
    this.worldMap.draw(ctx, this.width, this.height, this.scale, this.sprites);
    this.dialogue.draw(ctx, this.width, this.height, this.sprites);

    this.drawFade(ctx);

    // Sieste : fondu bleu nuit (jamais tout à fait opaque, Poulpette reste
    // visible) qui monte puis redescend, pour montrer qu'elle dort.
    if (this.sleep > 0) {
      const alpha = this.sleep > SLEEP_HALF
        ? (SLEEP_DURATION - this.sleep) / SLEEP_HALF
        : this.sleep / SLEEP_HALF;
      ctx.fillStyle = `rgba(10,16,42,${Math.min(0.75, alpha)})`;
      ctx.fillRect(0, 0, this.width, this.height);
    }

    if (this.endScreen.open) this.drawEndScreen(ctx);
  }

  /**
   * Fondu de transition : transparent -> noir (la carte bascule au plus
   * sombre) -> transparent. Un seul aller-retour, jamais deux.
   */
  private drawFade(ctx: CanvasRenderingContext2D): void {
    if (this.fade <= 0) return;
    const alpha = this.fade > FADE_HALF
      ? (FADE_DURATION - this.fade) / FADE_HALF // on assombrit
      : this.fade / FADE_HALF; // on éclaircit
    ctx.fillStyle = `rgba(0,0,0,${Math.min(1, alpha)})`;
    ctx.fillRect(0, 0, this.width, this.height);
  }

  /**
   * Écran « Fin » : fondu au noir, le mot « Fin » centré, puis « toucher pour
   * fermer » une fois le tap accepté. Plein écran, par-dessus tout le reste ;
   * aucune allocation (chaînes constantes, un seul `fillStyle` calculé).
   * Écran simple : une cinématique de fin le remplacera en v2.
   */
  private drawEndScreen(ctx: CanvasRenderingContext2D): void {
    const t = this.elapsed - this.endScreen.at;
    const alpha = Math.min(1, t / FIN_FADE);
    ctx.fillStyle = `rgba(6,8,18,${alpha})`;
    ctx.fillRect(0, 0, this.width, this.height);
    // Le mot apparaît quand l'écran est presque noir
    const word = Math.max(0, Math.min(1, (t - FIN_FADE * 0.6) / 0.8));
    if (word <= 0) return;
    ctx.textAlign = "center";
    ctx.font = "bold 56px monospace";
    ctx.fillStyle = `rgba(255,215,106,${word})`;
    ctx.fillText(FIN_WORD, this.width / 2, this.height / 2 + 14);
    if (t >= FIN_TAP_DELAY) {
      ctx.font = "13px monospace";
      ctx.fillStyle = `rgba(255,255,255,${0.55 + 0.25 * Math.sin(t * 3)})`;
      ctx.fillText(FIN_TAP_HINT, this.width / 2, this.height / 2 + 56);
    }
  }

  /**
   * Des « zzz » qui montent au-dessus de Poulpette pendant la sieste : picto
   * pixel art posé dans le monde (1 pixel = 1 unité), qui apparaît et
   * disparaît d'un coup (pas de transparence partielle en pixel art) ; repli :
   * l'ancien 💤 en fondu.
   */
  private drawSleepFx(ctx: CanvasRenderingContext2D): void {
    const progress = 1 - this.sleep / SLEEP_DURATION; // 0 -> 1
    if (this.sprites.has("ui_picto")) {
      if (progress < 0.1 || progress > 0.9) return;
      const bob = Math.round(Math.sin(progress * Math.PI * 3) * 2);
      const x = Math.round(this.player.x + 16);
      const y = Math.round(this.player.y - 28 - progress * 10) + bob;
      this.sprites.draw(ctx, "ui_picto", PICTO_ZZZ, x, y);
      return;
    }
    const alpha =
      progress < 0.15 ? progress / 0.15 : progress > 0.85 ? (1 - progress) / 0.15 : 1;
    const bob = Math.sin(progress * Math.PI * 3) * 3;
    ctx.save();
    ctx.globalAlpha = Math.max(0, Math.min(1, alpha));
    ctx.font = "20px monospace";
    ctx.textAlign = "center";
    ctx.fillText("💤", this.player.x + 16, this.player.y - 22 - progress * 10 + bob);
    ctx.restore();
  }

  /**
   * Potager du jardin de la Moselle (placeholders) : clôture basse, quatre
   * carrés surélevés (cadre de bois côté extérieur, cultures reconnaissables
   * par la couleur), brouette et arrosoir. Dessiné sur le fond déjà rempli par
   * `TILE_COLORS`. Aucune allocation (fillRect / lectures de tuiles seulement).
   */
  private drawPotagerTile(ctx: CanvasRenderingContext2D, tile: Tile, x: number, y: number): void {
    const px = x * TILE;
    const py = y * TILE;
    if (tile === Tile.GardenFence) {
      // Lisses vers les voisins qui sont aussi de la clôture, piquet au centre
      const horiz = this.map.get(x - 1, y) === Tile.GardenFence || this.map.get(x + 1, y) === Tile.GardenFence;
      const vert = this.map.get(x, y - 1) === Tile.GardenFence || this.map.get(x, y + 1) === Tile.GardenFence;
      ctx.fillStyle = "#a8763e";
      if (horiz) {
        ctx.fillRect(px, py + 11, TILE + 1, 3);
        ctx.fillRect(px, py + 19, TILE + 1, 3);
      }
      if (vert) ctx.fillRect(px + 14, py, 4, TILE + 1);
      ctx.fillStyle = "#7c5528";
      ctx.fillRect(px + 12, py + 8, 8, 16);
      return;
    }
    if (tile === Tile.Wheelbarrow) {
      ctx.fillStyle = "#7c5528"; // bras
      ctx.fillRect(px + 20, py + 9, 10, 3);
      ctx.fillStyle = "#8a6a3a"; // bac
      ctx.fillRect(px + 4, py + 10, 20, 11);
      ctx.fillStyle = "#5b3d27"; // terre dans le bac
      ctx.fillRect(px + 6, py + 10, 16, 4);
      ctx.fillStyle = "#2b2f36"; // roue
      ctx.beginPath();
      ctx.arc(px + 9, py + 24, 5, 0, Math.PI * 2);
      ctx.fill();
      return;
    }
    if (tile === Tile.WateringCan) {
      ctx.fillStyle = "#3d6b70"; // anse
      ctx.fillRect(px + 7, py + 8, 10, 3);
      ctx.fillStyle = "#5f9ea0"; // corps
      ctx.fillRect(px + 7, py + 12, 14, 12);
      ctx.fillStyle = "#5f9ea0"; // bec
      ctx.fillRect(px + 21, py + 14, 7, 3);
      ctx.fillStyle = "#3d6b70"; // pomme
      ctx.fillRect(px + 27, py + 12, 3, 7);
      return;
    }
    // Carrés surélevés : cadre de bois là où le voisin n'est pas le même carré
    ctx.fillStyle = "#a8763e";
    if (this.map.get(x, y - 1) !== tile) ctx.fillRect(px, py, TILE + 1, 3);
    if (this.map.get(x, y + 1) !== tile) ctx.fillRect(px, py + TILE - 3, TILE + 1, 4);
    if (this.map.get(x - 1, y) !== tile) ctx.fillRect(px, py, 3, TILE + 1);
    if (this.map.get(x + 1, y) !== tile) ctx.fillRect(px + TILE - 3, py, 4, TILE + 1);
    if (tile === Tile.VegTomato) {
      ctx.fillStyle = "#3f8a3c"; // feuillage
      ctx.fillRect(px + 6, py + 7, 20, 18);
      ctx.fillStyle = "#c9985a"; // tuteur
      ctx.fillRect(px + 15, py + 3, 2, 26);
      ctx.fillStyle = "#d63a2e"; // tomates
      ctx.fillRect(px + 8, py + 10, 6, 6);
      ctx.fillRect(px + 19, py + 16, 6, 6);
      ctx.fillRect(px + 19, py + 8, 5, 5);
    } else if (tile === Tile.VegSalad) {
      ctx.fillStyle = "#6fbf4e";
      ctx.beginPath();
      ctx.arc(px + 10, py + 11, 7, 0, Math.PI * 2);
      ctx.arc(px + 22, py + 21, 7, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "#a6e06a"; // coeurs clairs
      ctx.fillRect(px + 8, py + 9, 5, 5);
      ctx.fillRect(px + 20, py + 19, 5, 5);
    } else if (tile === Tile.VegCarrot) {
      ctx.fillStyle = "#4f9a3a"; // fanes
      ctx.fillRect(px + 7, py + 5, 4, 9);
      ctx.fillRect(px + 14, py + 5, 4, 9);
      ctx.fillRect(px + 21, py + 5, 4, 9);
      ctx.fillStyle = "#f08a3c"; // collets orange
      ctx.fillRect(px + 6, py + 14, 6, 6);
      ctx.fillRect(px + 13, py + 14, 6, 6);
      ctx.fillRect(px + 20, py + 14, 6, 6);
      ctx.fillRect(px + 9, py + 23, 6, 5);
      ctx.fillRect(px + 18, py + 23, 6, 5);
    } else {
      // VegBeans : deux piquets en V, haricots grimpants
      ctx.fillStyle = "#c9985a";
      ctx.fillRect(px + 8, py + 3, 2, 26);
      ctx.fillRect(px + 22, py + 3, 2, 26);
      ctx.fillStyle = "#4f9a3a";
      ctx.fillRect(px + 6, py + 8, 6, 16);
      ctx.fillRect(px + 20, py + 8, 6, 16);
      ctx.fillStyle = "#b9d65a"; // gousses
      ctx.fillRect(px + 12, py + 12, 3, 8);
      ctx.fillRect(px + 17, py + 16, 3, 8);
    }
  }

  private drawMap(ctx: CanvasRenderingContext2D): void {
    const startX = Math.max(0, Math.floor(this.camera.x / TILE));
    const startY = Math.max(0, Math.floor(this.camera.y / TILE));
    const endX = Math.min(this.map.width, Math.ceil((this.camera.x + this.width / this.scale) / TILE) + 1);
    const endY = Math.min(this.map.height, Math.ceil((this.camera.y + this.height / this.scale) / TILE) + 1);

    const background = MAP_BACKGROUNDS[this.currentMapId];
    this.paintedDrawn = false;
    if (
      background !== undefined &&
      this.sprites.drawBackground(
        ctx,
        background,
        this.map.width * TILE,
        this.map.height * TILE,
        this.camera.x,
        this.camera.y,
        this.width / this.scale,
        this.height / this.scale
      )
    ) {
      this.paintedDrawn = true;
      this.drawPaintedMapOverlays(ctx, startX, startY, endX, endY);
      return;
    }

    for (let y = startY; y < endY; y++) {
      for (let x = startX; x < endX; x++) {
        const tile = this.map.get(x, y);
        const tileSprite = TILE_SPRITES[tile];
        const drawn =
          tileSprite !== undefined &&
          this.sprites.drawTile(ctx, tileSprite, x * TILE, y * TILE, TILE, tileVariant(x, y));
        if (!drawn) {
          ctx.fillStyle = TILE_COLORS[tile];
          ctx.fillRect(x * TILE, y * TILE, TILE + 1, TILE + 1);
        }
        if (tile === Tile.Flower && !drawn) {
          ctx.fillStyle = "#e577b0";
          ctx.fillRect(x * TILE + 13, y * TILE + 13, 6, 6);
        } else if (tile === Tile.Shallow) {
          // Ondulation : signale le ralentissement sans texte
          ctx.fillStyle = "rgba(255,255,255,0.16)";
          const w = 10 + Math.sin(this.elapsed * 2 + x + y) * 4;
          ctx.fillRect(x * TILE + 6, y * TILE + 14, w, 3);
        } else if (tile === Tile.Moss) {
          ctx.fillStyle = "rgba(255,255,255,0.09)";
          ctx.fillRect(x * TILE + 8, y * TILE + 8, 5, 5);
        } else if (
          tile === Tile.Door ||
          tile === Tile.Exit ||
          tile === Tile.DoorApartment ||
          tile === Tile.DoorEsigelec ||
          tile === Tile.DoorDst ||
          tile === Tile.DoorMoselle ||
          tile === Tile.DoorRoom
        ) {
          if (!this.sprites.drawTile(ctx, "prop_door", x * TILE, y * TILE, TILE)) {
            ctx.fillStyle = "#e8c24a";
            ctx.fillRect(x * TILE + 22, y * TILE + 14, 4, 4);
          }
          // Flèche d'appel quand Poulpette est proche
          const near = Math.hypot(this.player.x - (x + 0.5) * TILE, this.player.y - (y + 0.5) * TILE) < TILE * 3;
          if (near && Math.floor(this.elapsed / 0.6) % 2 === 0) {
            ctx.fillStyle = "#ffffff";
            ctx.font = "bold 12px monospace";
            ctx.textAlign = "center";
            ctx.fillText("↑", (x + 0.5) * TILE, y * TILE - 4);
          }
        } else if (tile === Tile.Boat) {
          this.drawBoat(ctx, x, y);
        } else if (tile === Tile.Bus) {
          this.drawBus(ctx, x, y);
        } else if (tile === Tile.Road) {
          // Ligne médiane pointillée de la route de DLR
          if (y % 2 === 0 && x * TILE === this.maps.dlr.roadDividerX) {
            ctx.fillStyle = "#e8e6d8";
            ctx.fillRect(x * TILE - 1, y * TILE + 6, 3, 20);
          }
        } else if (tile === Tile.SafetyStripe) {
          // Bande jaune de sécurité du labo : dans le sens des bandes voisines
          ctx.fillStyle = "#e5c62b";
          const horiz = this.map.get(x - 1, y) === Tile.SafetyStripe || this.map.get(x + 1, y) === Tile.SafetyStripe;
          const vert = this.map.get(x, y - 1) === Tile.SafetyStripe || this.map.get(x, y + 1) === Tile.SafetyStripe;
          if (horiz || !vert) ctx.fillRect(x * TILE, y * TILE + 13, TILE + 1, 6);
          if (vert) ctx.fillRect(x * TILE + 13, y * TILE, 6, TILE + 1);
        } else if (tile === Tile.Mirabellier) {
          // Feuillage du mirabellier (le tronc est la tuile) avec quelques mirabelles
          ctx.fillStyle = "#4f8a3a";
          ctx.beginPath();
          ctx.arc((x + 0.5) * TILE, y * TILE + 6, 17, 0, Math.PI * 2);
          ctx.fill();
          ctx.fillStyle = "#e8b92b";
          ctx.fillRect(x * TILE + 5, y * TILE - 2, 4, 4);
          ctx.fillRect(x * TILE + 20, y * TILE + 2, 4, 4);
          ctx.fillRect(x * TILE + 12, y * TILE - 8, 4, 4);
        } else if (tile === Tile.Mailboxes) {
          // Petites boîtes grises avec leur fente
          ctx.fillStyle = "#4a525a";
          ctx.fillRect(x * TILE + 3, y * TILE + 4, TILE - 6, 3);
          ctx.fillRect(x * TILE + 3, y * TILE + 14, TILE - 6, 3);
          ctx.fillRect(x * TILE + 3, y * TILE + 24, TILE - 6, 3);
        } else if (tile === Tile.ElevatorDoor) {
          // Porte d'ascenseur métallique, bouton d'appel et panneau « hors service » de travers
          ctx.fillStyle = "#6f7b83";
          ctx.fillRect(x * TILE + 1, y * TILE + 2, TILE - 2, TILE - 4);
          ctx.fillStyle = "#2f363b";
          ctx.fillRect((x + 1) * TILE - 2, y * TILE + 2, 2, TILE - 4);
          if (this.map.get(x + 1, y) !== Tile.ElevatorDoor) {
            ctx.fillStyle = "#d8d2a0";
            ctx.fillRect(x * TILE + 4, y * TILE + 10, 12, 9);
            ctx.fillStyle = "#c0392b";
            ctx.fillRect(x * TILE + 6, y * TILE + 13, 8, 2);
            ctx.fillStyle = "#d94a3a";
            ctx.fillRect(x * TILE + 23, y * TILE + 12, 4, 4);
          }
        } else if (tile === Tile.DoorStairs) {
          // Marches de l'escalier qui monte, vues de face
          ctx.fillStyle = "#6e5f4e";
          ctx.fillRect(x * TILE, y * TILE, TILE, TILE);
          for (let i = 0; i < 4; i++) {
            ctx.fillStyle = i % 2 === 0 ? "#b5a58d" : "#9a8a72";
            ctx.fillRect(x * TILE + 3 + i, y * TILE + 3 + i * 7, TILE - 6 - i * 2, 6);
          }
          ctx.fillStyle = "#4a3f33";
          ctx.fillRect(x * TILE, y * TILE, 2, TILE);
          ctx.fillRect(x * TILE + TILE - 2, y * TILE, 2, TILE);
        } else if (tile === Tile.GardenRack) {
          // Petits plants rouges et verts en rayon
          ctx.fillStyle = "#d94a3a";
          ctx.fillRect(x * TILE + 6, y * TILE + 8, 6, 6);
          ctx.fillRect(x * TILE + 19, y * TILE + 14, 6, 6);
        } else if (tile === Tile.PaellaTable) {
          // Nappe à carreaux et paëlla dorée
          ctx.fillStyle = "#c94f4f";
          ctx.fillRect(x * TILE + 2, y * TILE + 2, TILE - 4, 4);
          ctx.fillStyle = "#e8b830";
          ctx.beginPath();
          ctx.arc((x + 0.5) * TILE, (y + 0.5) * TILE + 2, 11, 0, Math.PI * 2);
          ctx.fill();
        } else if (tile === Tile.PaellaPan) {
          ctx.fillStyle = "#e8b830";
          ctx.beginPath();
          ctx.arc((x + 0.5) * TILE, (y + 0.5) * TILE, 13, 0, Math.PI * 2);
          ctx.fill();
        } else if (tile === Tile.PicnicTable) {
          // Plateau et deux bancs
          ctx.fillStyle = "#7c5528";
          ctx.fillRect(x * TILE + 2, y * TILE + 4, TILE - 4, 3);
          ctx.fillRect(x * TILE + 2, y * TILE + TILE - 8, TILE - 4, 3);
          ctx.fillStyle = "#c9985a";
          ctx.fillRect(x * TILE + 3, y * TILE + 10, TILE - 6, 12);
        } else if (tile === Tile.Trampoline) {
          // Toile bleue tendue dans un cadre sombre
          ctx.fillStyle = "#3f7fd0";
          ctx.fillRect(x * TILE + 3, y * TILE + 3, TILE - 6, TILE - 6);
        } else if (tile >= Tile.GardenFence && tile <= Tile.WateringCan) {
          this.drawPotagerTile(ctx, tile, x, y);
        } else if (tile === Tile.Bridge) {
          // Planches (joint à chaque case, une ligne de fil au milieu) et rambardes
          // dessinées sur les bords nord/sud du tablier (non solides : on peut en descendre)
          ctx.fillStyle = "#7c5528";
          ctx.fillRect(x * TILE, y * TILE, 2, TILE + 1);
          ctx.fillRect(x * TILE + 15, y * TILE, 1, TILE + 1);
          if (this.map.get(x, y - 1) !== Tile.Bridge) {
            ctx.fillRect(x * TILE, y * TILE, TILE + 1, 5);
            ctx.fillStyle = "#c9985a";
            ctx.fillRect(x * TILE, y * TILE + 1, TILE + 1, 2);
          }
          if (this.map.get(x, y + 1) !== Tile.Bridge) {
            ctx.fillStyle = "#7c5528";
            ctx.fillRect(x * TILE, y * TILE + TILE - 4, TILE + 1, 5);
            ctx.fillStyle = "#c9985a";
            ctx.fillRect(x * TILE, y * TILE + TILE - 3, TILE + 1, 2);
          }
        } else if (tile === Tile.Bathtub) {
          // Cuve bleutée dans la porcelaine
          ctx.fillStyle = "#bfe0ea";
          ctx.fillRect(x * TILE + 3, y * TILE + 5, TILE - 6, TILE - 10);
        } else if (tile === Tile.Shower) {
          // Receveur et pommeau
          ctx.fillStyle = "#6fb4cc";
          ctx.fillRect(x * TILE + 4, y * TILE + 4, TILE - 8, TILE - 8);
          ctx.fillStyle = "#e8eef0";
          ctx.fillRect(x * TILE + 13, y * TILE + 3, 6, 4);
        }
      }
    }

    if (this.currentMapId === "guilis") {
      if (!this.sprites.draw(ctx, "prop_house", 0, 18.5 * TILE, 7 * TILE)) {
        ctx.fillStyle = "#c0392b";
        ctx.fillRect(17 * TILE - 4, 6 * TILE - 10, 3 * TILE + 8, 12);
      }
      ctx.fillStyle = "#ffffff";
      ctx.font = "10px monospace";
      ctx.textAlign = "center";
      ctx.fillText("Maison de Poulpette", 18.5 * TILE, 6 * TILE - 16);
    } else if (this.currentMapId === "maison") {
      this.drawHomeDecor(ctx);
    } else if (this.currentMapId === "normandie") {
      // Étiquette au-dessus de chaque bâtiment : utile au joueur comme au
      // pixel-artist tant que la carte n'est pas peinte (voir `buildings`).
      ctx.fillStyle = "#ffffff";
      ctx.font = "10px monospace";
      ctx.textAlign = "center";
      for (const b of this.maps.normandie.buildings) ctx.fillText(b.name, b.labelX, b.labelY - 8);
    } else if (this.currentMapId === "luxembourg") {
      // Même principe que Normandie : étiquette au-dessus des deux bâtiments
      // accessibles (les autres sont purement décoratifs, sans étiquette).
      ctx.fillStyle = "#ffffff";
      ctx.font = "10px monospace";
      ctx.textAlign = "center";
      for (const b of this.maps.luxembourg.buildings) ctx.fillText(b.name, b.labelX, b.labelY - 8);
    } else if (this.currentMapId === "appartement") {
      this.drawApartmentDecor(ctx);
    } else if (this.currentMapId === "devoirSurveille") {
      this.drawDevoirSurveilleDecor(ctx);
    } else if (this.currentMapId === "boucherie") {
      this.drawBoucherieDecor(ctx);
    } else if (this.currentMapId === "clausenBar") {
      this.drawClausenBarDecor(ctx);
    } else if (this.currentMapId === "appartementMiteux") {
      this.drawAppartementMiteuxDecor(ctx);
    } else if (this.currentMapId === "appartementMiteuxChambre") {
      this.drawAppartementMiteuxChambreDecor(ctx);
    } else if (this.currentMapId === "dlr") {
      this.drawDlrDecor(ctx);
    } else if (this.currentMapId === "laboMecatronique") {
      this.drawLaboDecor(ctx);
    } else if (this.currentMapId === "airbnbHumide") {
      this.drawAirbnbHumideDecor(ctx);
    } else if (this.currentMapId === "audun") {
      this.drawAudunDecor(ctx);
    } else if (this.currentMapId === "hallImmeuble") {
      this.drawHallImmeubleDecor(ctx);
    } else if (this.currentMapId === "dernierAppartement") {
      this.drawDernierAppartementDecor(ctx);
    } else if (this.currentMapId === "carrefour") {
      this.drawCarrefourDecor(ctx);
    } else if (this.currentMapId === "soller") {
      this.drawSollerDecor(ctx);
    } else if (this.currentMapId === "hotelSoller") {
      this.drawHotelSollerDecor(ctx);
    } else if (this.currentMapId === "chambre44") {
      this.drawChambre44Decor(ctx);
    } else if (this.currentMapId === "restaurantPaella") {
      this.drawRestaurantDecor(ctx);
    } else if (this.currentMapId === "boulangerieAudun") {
      this.drawBoulangerieDecor(ctx);
    } else if (this.currentMapId === "moselle") {
      this.drawMoselleDecor(ctx);
    } else if (this.isMoselleInterior(this.currentMapId)) {
      this.drawMoselleInteriorDecor(ctx);
    }
  }

  /** Étiquette lisible sur fond clair comme sur fond sombre (contour sombre). */
  private drawOutlinedLabel(ctx: CanvasRenderingContext2D, text: string, x: number, y: number): void {
    ctx.lineJoin = "round";
    ctx.lineWidth = 3;
    ctx.strokeStyle = "rgba(20,24,30,0.85)";
    ctx.strokeText(text, x, y);
    ctx.fillStyle = "#ffffff";
    ctx.fillText(text, x, y);
  }

  /**
   * DLR : l'enseigne du Laboratoire mécatronique (seul bâtiment du site à en
   * porter une) sur sa façade ; les autres bâtiments restent muets, et
   * l'AirBnb humide n'a ni enseigne ni étiquette. Placeholder en attendant la
   * carte peinte.
   */
  private drawDlrDecor(ctx: CanvasRenderingContext2D): void {
    ctx.font = "bold 11px monospace";
    ctx.textAlign = "center";
    for (const b of this.maps.dlr.buildings) {
      if (!b.sign) continue;
      const w = 176;
      ctx.fillStyle = "#1f2a33";
      ctx.fillRect(b.labelX - w / 2, b.labelY + 12, w, 22);
      ctx.strokeStyle = "#e5c62b";
      ctx.lineWidth = 2;
      ctx.strokeRect(b.labelX - w / 2 + 1, b.labelY + 13, w - 2, 20);
      ctx.fillStyle = "#ffffff";
      ctx.fillText(b.name, b.labelX, b.labelY + 27);
    }
    ctx.font = "10px monospace";
    this.drawOutlinedLabel(ctx, "table de pique-nique", this.maps.dlr.picnicTable.x, this.maps.dlr.picnicTable.y - 20);
    this.drawDlrDecorMarks(ctx);
  }

  /**
   * Repères placeholder des décors tapables de DLR (formes simples + étiquette),
   * uniquement quand la carte n'est pas peinte : `drawPaintedMapOverlays`
   * n'appelle pas cette fonction, pour ne pas faire doublon avec l'image.
   * Aucune allocation : on lit `DLR_DECORS` sans le copier.
   */
  private drawDlrDecorMarks(ctx: CanvasRenderingContext2D): void {
    for (let i = 0; i < DLR_DECORS.length; i++) {
      const d = DLR_DECORS[i];
      const cx = (d.x0 + d.x1) / 2;
      const cy = (d.y0 + d.y1) / 2;
      let label = "";
      let labelY = d.y0 - 4;
      if (d.id === "soufflerie") {
        // Bouche du tube sur la façade sud du bloc
        ctx.fillStyle = "#6f7378";
        ctx.beginPath();
        ctx.arc(cx, d.y1 - TILE - 28, 22, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "#2c2f33";
        ctx.beginPath();
        ctx.arc(cx, d.y1 - TILE - 28, 14, 0, Math.PI * 2);
        ctx.fill();
        label = "soufflerie";
        labelY = d.y1 - TILE - 60;
      } else if (d.id === "antenne") {
        // Mât et parabole
        ctx.fillStyle = "#8d949a";
        ctx.fillRect(cx - 1, cy - 14, 3, 24);
        ctx.beginPath();
        ctx.arc(cx, cy - 14, 9, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "#d8dce0";
        ctx.beginPath();
        ctx.arc(cx - 2, cy - 16, 4, 0, Math.PI * 2);
        ctx.fill();
        label = "antenne-relais";
        labelY = cy - 24;
      } else if (d.id === "velos") {
        // Auvent gris et trois roues
        ctx.fillStyle = "#7a8086";
        ctx.fillRect(d.x0 + 4, d.y0 + 4, d.x1 - d.x0 - 8, 8);
        ctx.fillStyle = "#2c2f33";
        for (let k = 0; k < 3; k++) {
          ctx.beginPath();
          ctx.arc(d.x0 + 20 + k * 32, d.y0 + 24, 6, 0, Math.PI * 2);
          ctx.fill();
        }
        label = "abri à vélos";
      } else {
        // Borne : boîtier avec un voyant vert
        ctx.fillStyle = "#4a5056";
        ctx.fillRect(cx - 6, cy - 12, 12, 24);
        ctx.fillStyle = "#4f9a5e";
        ctx.fillRect(cx - 3, cy - 8, 6, 5);
        label = "borne de recharge";
      }
      ctx.font = "10px monospace";
      ctx.textAlign = "center";
      this.drawOutlinedLabel(ctx, label, cx, labelY);
    }
  }

  /** Audun-le-Tiche : bruine grise (traits fixes) et étiquettes des deux bâtiments accessibles. */
  private drawAudunDecor(ctx: CanvasRenderingContext2D): void {
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    for (const b of this.maps.audun.buildings) this.drawOutlinedLabel(ctx, b.name, b.labelX, b.labelY - 8);
  }

  /** Entrée de l'immeuble : étiquettes des boîtes aux lettres, de l'ascenseur en panne et de l'escalier. */
  private drawHallImmeubleDecor(ctx: CanvasRenderingContext2D): void {
    const hall = this.maps.hallImmeuble;
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "boîtes aux lettres", hall.mailboxes.x, hall.mailboxes.y - 24);
    this.drawOutlinedLabel(ctx, "ascenseur", hall.elevator.x, hall.elevator.y + 34);
    this.drawOutlinedLabel(ctx, "escalier", hall.stairs.x, hall.stairs.y + 34);
  }

  /** Dernier appartement : fenêtre sur la pluie, étiquette du bureau. */
  private drawDernierAppartementDecor(ctx: CanvasRenderingContext2D): void {
    const room = this.maps.dernierAppartement;
    // Fenêtre sur le mur du haut, pluie fine derrière
    ctx.fillStyle = "#7f98a8";
    ctx.fillRect(room.window.x - 22, TILE * 0.2, 44, TILE * 0.6);
    ctx.fillStyle = "rgba(255,255,255,0.55)";
    for (let i = 0; i < 6; i++) ctx.fillRect(room.window.x - 18 + i * 7, TILE * 0.25 + (i % 2) * 5, 1, 7);
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "bureau", 6.5 * TILE, 3.5 * TILE + 20);
  }

  /** Carrefour : caddies, étiquettes de la caisse et du rayon jardinerie. */
  private drawCarrefourDecor(ctx: CanvasRenderingContext2D): void {
    const shop = this.maps.carrefour;
    ctx.fillStyle = "#9aa4ab";
    for (let i = 0; i < 3; i++) ctx.fillRect(12 * TILE + i * 12, 9 * TILE + 8, 10, 8);
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "caisse", shop.checkout.x, shop.checkout.y - 20);
    this.drawOutlinedLabel(ctx, "jardinerie", shop.garden.x, shop.garden.y + 28);
  }

  /** Port de Sóller : barques de pêcheurs sur la baie et étiquettes des deux bâtiments accessibles. */
  private drawSollerDecor(ctx: CanvasRenderingContext2D): void {
    ctx.fillStyle = "#8a5a33";
    for (let i = 0; i < SOLLER_BOATS.length; i++) {
      const b = SOLLER_BOATS[i];
      ctx.beginPath();
      ctx.ellipse(b[0] * TILE, b[1] * TILE, 14, 6, 0, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    for (const b of this.maps.soller.buildings) this.drawOutlinedLabel(ctx, b.name, b.labelX, b.labelY - 8);
    this.drawGlaceStand(ctx);
  }

  /**
   * Stand « Gelats Sóller » (extérieur, deux tuiles solides) : `prop_stand_glace`
   * posé par le moteur par-dessus la carte peinte comme par-dessus les tuiles
   * (la carte peinte ne le montre pas), sinon un placeholder (comptoir crème,
   * auvent rayé orange et blanc, deux boules) avec son enseigne. Le bas du
   * cadre tombe sur le bas des deux tuiles ; l'auvent dépasse sur la rangée du dessus.
   */
  private drawGlaceStand(ctx: CanvasRenderingContext2D): void {
    const s = this.maps.soller.stand;
    const sprite = SPRITES.prop_stand_glace;
    if (this.sprites.draw(ctx, "prop_stand_glace", 0, s.x, s.bottom - sprite.drawHeight / 2)) return;
    ctx.fillStyle = "#f3e2bd"; // comptoir
    ctx.fillRect(s.x0, s.bottom - 24, s.x1 - s.x0, 24);
    for (let i = 0; i < 8; i++) {
      ctx.fillStyle = i % 2 === 0 ? "#f08a3c" : "#ffffff"; // auvent rayé
      ctx.fillRect(s.x0 + i * 8, s.bottom - 54, 8, 14);
    }
    ctx.fillStyle = "#7c5528"; // montants
    ctx.fillRect(s.x0 + 2, s.bottom - 40, 3, 16);
    ctx.fillRect(s.x1 - 5, s.bottom - 40, 3, 16);
    ctx.fillStyle = "#f2a23a"; // boules : orange, fraise
    ctx.beginPath();
    ctx.arc(s.x - 10, s.bottom - 14, 6, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#f6a8c0";
    ctx.beginPath();
    ctx.arc(s.x + 10, s.bottom - 14, 6, 0, Math.PI * 2);
    ctx.fill();
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, STAND_NAME_GELATS, s.x, s.labelY);
    this.drawOutlinedLabel(ctx, "terrasse", s.x, s.bottom + 2 * TILE); // texte-technique
  }

  /** Boulangerie : tartes sur le présentoir, bouche du four, étiquettes du comptoir, du présentoir et du four. */
  private drawBoulangerieDecor(ctx: CanvasRenderingContext2D): void {
    const room = this.maps.boulangerieAudun;
    ctx.fillStyle = "#e8b92b"; // tartes aux mirabelles
    for (let i = 0; i < 4; i++) {
      ctx.beginPath();
      ctx.arc((2 + i + 0.5) * TILE, 1.5 * TILE, 9, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.fillStyle = "#2a1a12"; // bouche du four et braise
    ctx.fillRect(10 * TILE + 6, TILE + 8, 3 * TILE - 12, 16);
    ctx.fillStyle = "#f08a3c";
    ctx.fillRect(10 * TILE + 14, TILE + 16, 3 * TILE - 28, 6);
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "tartes aux mirabelles", room.display.x, room.display.y - 24);
    this.drawOutlinedLabel(ctx, "comptoir", room.counter.x, room.counter.y + 28);
    this.drawOutlinedLabel(ctx, "four", room.oven.x, room.oven.y - 24);
  }

  /** Hall de l'hôtel : étiquettes de la réception vide, du bar et de la porte de la chambre 44. */
  private drawHotelSollerDecor(ctx: CanvasRenderingContext2D): void {
    const hall = this.maps.hotelSoller;
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "réception (vide)", hall.reception.x, hall.reception.y - 22);
    this.drawOutlinedLabel(ctx, "bar", hall.bar.x, hall.bar.y - 22);
    this.drawOutlinedLabel(ctx, "44", (Math.floor(hall.width / 2) + 0.5) * TILE, 1.2 * TILE);
  }

  /** Chambre 44 : baie vitrée sur la mer (mur du haut). */
  private drawChambre44Decor(ctx: CanvasRenderingContext2D): void {
    ctx.fillStyle = "#4aa0d9";
    ctx.fillRect(2 * TILE, TILE * 0.2, 3 * TILE, TILE * 0.6);
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "lit", (this.maps.chambre44.width - 2) * TILE, 2 * TILE - 6);
  }

  /** Une des huit pièces de la maison de chatChoux et Choupisson (le jardin compris) ? */
  private isMoselleInterior(id: MapId): boolean {
    return (
      id === "salonMoselle" ||
      id === "jardinMoselle" ||
      id === "couloirMoselle" ||
      id === "chambreCouple" ||
      id === "chambrePoulpette" ||
      id === "deuxiemeChambre" ||
      id === "bureauMoselle" ||
      id === "salleDeBain"
    );
  }

  /**
   * Objets légendaires de la maison de la Moselle (pièce courante) : posé =
   * icône du Sac (repli : forme colorée + nom), pas posé = silhouette noire
   * et « ? » qui flotte. Appelé avec le fond peint comme sans lui. Aucune
   * allocation : on lit `MAISON_OBJETS` sans le copier.
   */
  private drawMaisonObjets(ctx: CanvasRenderingContext2D): void {
    for (let i = 0; i < MAISON_OBJETS.length; i++) {
      const o = MAISON_OBJETS[i];
      if (o.map !== this.currentMapId) continue;
      if (this.maisonObjets.has(o.id)) {
        if (this.sprites.draw(ctx, o.sprite, 0, o.x, o.y)) continue;
        ctx.fillStyle = o.color;
        ctx.beginPath();
        ctx.roundRect(o.x - o.w / 2, o.y - o.h / 2, o.w, o.h, 5);
        ctx.fill();
        ctx.font = "10px monospace";
        ctx.textAlign = "center";
        this.drawOutlinedLabel(ctx, ITEMS[o.id].name, o.x, o.y + o.h / 2 + 12);
      } else {
        ctx.fillStyle = "#000000";
        ctx.beginPath();
        ctx.roundRect(o.x - o.w / 2, o.y - o.h / 2, o.w, o.h, 5);
        ctx.fill();
        ctx.font = "bold 16px monospace";
        ctx.textAlign = "center";
        this.drawOutlinedLabel(ctx, "?", o.x, o.y + o.qy + Math.sin(this.elapsed * 3 + i) * 2); // texte-technique
      }
    }
  }

  /** Houppier et fruits d'un arbre fruitier (le tronc est la tuile `Tile.Tree`) : placeholder. */
  private drawFruitTree(ctx: CanvasRenderingContext2D, cx: number, cy: number, apples: boolean): void {
    ctx.fillStyle = "#3f8a3c";
    ctx.beginPath();
    ctx.arc(cx, cy - 8, 20, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#56a84c";
    ctx.beginPath();
    ctx.arc(cx - 6, cy - 12, 11, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = apples ? "#d63a2e" : "#f2c63a";
    ctx.fillRect(cx - 12, cy - 10, 4, 4);
    ctx.fillRect(cx + 6, cy - 16, 4, 4);
    ctx.fillRect(cx + 2, cy - 2, 4, 4);
    ctx.fillRect(cx - 4, cy - 22, 4, 4);
  }

  /**
   * Est de la Moselle frontalière (placeholders) : houppiers des arbres
   * fruitiers (seul le tronc est une tuile), façade, étiquette de la maison et
   * carrosserie des deux voitures (décor non tapable). Les arbres hors de la vue
   * ne sont pas dessinés (culling).
   */
  private drawMoselleDecor(ctx: CanvasRenderingContext2D): void {
    const m = this.maps.moselle;
    const x0 = this.camera.x - 40;
    const y0 = this.camera.y - 40;
    const x1 = this.camera.x + this.width / this.scale + 40;
    const y1 = this.camera.y + this.height / this.scale + 40;
    for (let i = 0; i < m.trees.length; i++) {
      const t = m.trees[i];
      if (t.x < x0 || t.x > x1 || t.y < y0 || t.y > y1) continue;
      this.drawFruitTree(ctx, t.x, t.y, i % 3 === 0);
    }
    // Voitures : carrosserie arrondie, vitres, roues
    for (let i = 0; i < MOSELLE_CARS.length; i++) {
      const car = MOSELLE_CARS[i];
      const cx = car.tx * TILE;
      const cy = car.ty * TILE;
      const w = car.w * TILE;
      ctx.fillStyle = TILE_COLORS[car.tile];
      ctx.beginPath();
      ctx.roundRect(cx + 1, cy + 3, w - 2, TILE - 6, 6);
      ctx.fill();
      ctx.fillStyle = "#a8c4d4";
      ctx.fillRect(cx + 10, cy + 7, w - 20, 8);
      ctx.fillStyle = "#16181b";
      ctx.fillRect(cx + 7, cy + TILE - 6, 8, 4);
      ctx.fillRect(cx + w - 15, cy + TILE - 6, 8, 4);
    }
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, m.house.name, m.house.labelX, m.house.labelY - 8);
    for (let i = 0; i < MOSELLE_CARS.length; i++) {
      const car = MOSELLE_CARS[i];
      this.drawOutlinedLabel(ctx, car.name, (car.tx + car.w / 2) * TILE, (car.ty + 1) * TILE + 12);
    }
  }

  /**
   * Les huit pièces de la maison (placeholders lisibles) : étiquettes des
   * meubles, écran de la télé, photos de la chambre, PC du bureau, houppier du
   * pommier. Aucune zone tapable, aucun objet à ramasser.
   */
  private drawMoselleInteriorDecor(ctx: CanvasRenderingContext2D): void {
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    const id = this.currentMapId;
    if (id === "salonMoselle") {
      const r = this.maps.salonMoselle;
      ctx.fillStyle = "#0e1114"; // grand écran de la télé, contre le mur
      ctx.fillRect(TILE + 2, 5 * TILE + 4, 6, 3 * TILE - 8);
      this.drawOutlinedLabel(ctx, "télé", r.tv.x + 6, 5 * TILE - 4);
      this.drawOutlinedLabel(ctx, "canapé", r.sofa.x, 5 * TILE - 4);
      this.drawOutlinedLabel(ctx, "fauteuil", r.armchair.x, r.armchair.y + 26);
      this.drawOutlinedLabel(ctx, "cuisine", r.kitchen.x, 2 * TILE + 12);
      this.drawOutlinedLabel(ctx, "table à manger", r.diningTable.x, r.diningTable.y - 38);
      this.drawOutlinedLabel(ctx, "souvenirs", r.shelf.x, 2 * TILE + 12);
      this.drawOutlinedLabel(ctx, "escalier", r.stairs.x, r.stairs.y + 40);
      this.drawOutlinedLabel(ctx, "jardin", r.gardenDoor.x - 10, r.gardenDoor.y - 22);
      this.drawOutlinedLabel(ctx, "sortie", (12 + 0.5) * TILE, (r.height - 1) * TILE - 6);
    } else if (id === "jardinMoselle") {
      const r = this.maps.jardinMoselle;
      this.drawFruitTree(ctx, r.appleTree.x, r.appleTree.y, true);
      this.drawOutlinedLabel(ctx, "pommier", r.appleTree.x, r.appleTree.y + 30);
      this.drawOutlinedLabel(ctx, "table de la terrasse", r.table.x, r.table.y - 52);
      this.drawOutlinedLabel(ctx, "cuisine d'extérieur", r.outdoorKitchen.x, r.outdoorKitchen.y - 22);
      this.drawOutlinedLabel(ctx, "trampoline", r.trampoline.x, r.trampoline.y + 52);
      this.drawOutlinedLabel(ctx, "potager", r.potagerLabel.x, r.potagerLabel.y);
      this.drawOutlinedLabel(ctx, "salon", TILE * 1.6, 12 * TILE - 22);
    } else if (id === "couloirMoselle") {
      const r = this.maps.couloirMoselle;
      for (let i = 0; i < r.doors.length; i++) {
        const d = r.doors[i];
        this.drawOutlinedLabel(ctx, d.label, (d.tx + 0.5) * TILE, 1.55 * TILE);
      }
      this.drawOutlinedLabel(ctx, "escalier", r.stairs.x, r.stairs.y - 18);
    } else if (id === "chambreCouple") {
      const r = this.maps.chambreCouple;
      // Photos partout : petits cadres sur les murs du haut et de gauche
      for (let i = 0; i < 9; i++) {
        ctx.fillStyle = i % 2 === 0 ? "#f2e6c8" : "#c8d8e8";
        ctx.fillRect((5.2 + i * 0.75) * TILE, 3, 18, 14);
        ctx.fillStyle = i % 3 === 0 ? "#8a5a3a" : "#4a7a5a";
        ctx.fillRect((5.2 + i * 0.75) * TILE + 3, 6, 12, 8);
      }
      for (let i = 0; i < 6; i++) {
        ctx.fillStyle = "#f2e6c8";
        ctx.fillRect(3, (2.3 + i * 1.4) * TILE, 10, 16);
        ctx.fillStyle = i % 2 === 0 ? "#8a5a3a" : "#4a6a9a";
        ctx.fillRect(5, (2.3 + i * 1.4) * TILE + 3, 6, 10);
      }
      this.drawOutlinedLabel(ctx, "lit king size", r.bed.x, 3 * TILE + 12);
      this.drawOutlinedLabel(ctx, "souvenirs", r.shelf.x, 2 * TILE + 12);
    } else if (id === "chambrePoulpette") {
      const r = this.maps.chambrePoulpette;
      // Vaguelettes sur le tapis bleu mer
      ctx.fillStyle = "rgba(255,255,255,0.28)";
      for (let i = 0; i < 12; i++) ctx.fillRect((2 + (i % 4) * 3) * TILE + (i % 2) * 14, (4 + Math.floor(i / 4) * 2) * TILE + 8, 18, 3);
      this.drawOutlinedLabel(ctx, "lit", r.bed.x, 3 * TILE + 12);
      this.drawOutlinedLabel(ctx, "chambre d'ami, couleurs de la mer", (r.width / 2) * TILE, (r.height - 3) * TILE);
    } else if (id === "deuxiemeChambre") {
      const r = this.maps.deuxiemeChambre;
      this.drawOutlinedLabel(ctx, "lit", r.bed.x, 3 * TILE + 12);
      this.drawOutlinedLabel(ctx, "bureau", 11 * TILE, 2 * TILE + 12);
    } else if (id === "bureauMoselle") {
      const r = this.maps.bureauMoselle;
      // PC fixe noir de Choupisson (tour + écran) et PC portable gris de chatChoux
      ctx.fillStyle = "#15171a";
      ctx.fillRect(r.towerPc.x - 22, r.towerPc.y - 14, 26, 18); // écran
      ctx.fillRect(r.towerPc.x + 8, r.towerPc.y - 16, 12, 24); // tour
      // Le PC portable gris est l'emplacement du PC de Poulpette (`MaisonObjets`) :
      // une fois posé, il prend sa place (aucun doublon).
      if (!this.maisonObjets.has("pc_minecraft")) {
        ctx.fillStyle = "#8a9096";
        ctx.fillRect(r.laptop.x - 16, r.laptop.y - 12, 32, 12); // écran du portable
        ctx.fillStyle = "#b6bcc2";
        ctx.fillRect(r.laptop.x - 18, r.laptop.y, 36, 6); // clavier
      }
      this.drawOutlinedLabel(ctx, "PC fixe noir", r.towerPc.x, 3 * TILE + 12);
      this.drawOutlinedLabel(ctx, "PC portable gris", r.laptop.x, 3 * TILE + 12);
    } else if (id === "salleDeBain") {
      this.drawOutlinedLabel(ctx, "baignoire", 2.5 * TILE, 2 * TILE + 12);
      this.drawOutlinedLabel(ctx, "vasques", 6.5 * TILE, 2 * TILE + 12);
      this.drawOutlinedLabel(ctx, "douche", 10 * TILE, 3 * TILE + 12);
    }
    this.drawMaisonObjets(ctx);
  }

  /** Restaurant : ardoise du jour et étiquettes de la poêle et de la table à la paëlla. */
  private drawRestaurantDecor(ctx: CanvasRenderingContext2D): void {
    const resto = this.maps.restaurantPaella;
    ctx.fillStyle = "#2f3a34";
    ctx.fillRect(resto.slate.x - 28, TILE * 0.15, 56, TILE * 0.7);
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillStyle = "#f2f0e4";
    ctx.fillText("paëlla", resto.slate.x, TILE * 0.62);
    this.drawOutlinedLabel(ctx, "poêle à paëlla", resto.pan.x, resto.pan.y - 22);
    this.drawOutlinedLabel(ctx, "paëlla de poulet", resto.paellaTable.x, resto.paellaTable.y - 20);
  }

  /** Étiquettes du bras robotique, du tableau, de la vitrine, de l'imprimante et de la cafetière. */
  private drawLaboDecor(ctx: CanvasRenderingContext2D): void {
    const labo = this.maps.laboMecatronique;
    // Bras robotique : deux articulations sur les 4 tuiles orange
    ctx.fillStyle = "#3a3f44";
    ctx.beginPath();
    ctx.arc(labo.robotArm.x, labo.robotArm.y, 12, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#e8e8e0";
    ctx.beginPath();
    ctx.arc(labo.robotArm.x, labo.robotArm.y, 5, 0, Math.PI * 2);
    ctx.fill();
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "bras robotique", labo.robotArm.x, labo.robotArm.y + 2 * TILE - 4);
    for (const prop of labo.props) {
      const label =
        prop.id === "tableau" ? "tableau" : prop.id === "vitrine" ? "vitrine" : prop.id === "imprimante" ? "imprimante 3D" : "cafetière";
      this.drawOutlinedLabel(ctx, label, prop.x, prop.y + TILE - 6);
    }
  }

  /** L'AirBnb humide : flaques, moisissures et étiquette du bureau (le PC). */
  private drawAirbnbHumideDecor(ctx: CanvasRenderingContext2D): void {
    const room = this.maps.airbnbHumide;
    // Flaques et moisissures au pied des murs (tables constantes : aucune allocation au rendu)
    ctx.fillStyle = "rgba(96,150,182,0.55)";
    for (let i = 0; i < AIRBNB_PUDDLES.length; i++) {
      const p = AIRBNB_PUDDLES[i];
      ctx.beginPath();
      ctx.ellipse(p[0] * TILE, p[1] * TILE, p[2], p[3], 0, 0, Math.PI * 2);
      ctx.fill();
    }
    ctx.fillStyle = "rgba(96,132,72,0.75)";
    for (let i = 0; i < AIRBNB_MOLD.length; i++) {
      ctx.fillRect(AIRBNB_MOLD[i][0] * TILE, AIRBNB_MOLD[i][1] * TILE, 6, 5);
    }
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    this.drawOutlinedLabel(ctx, "bureau (PC)", room.deskPickup.x, room.deskPickup.y - 22);
  }

  /** Étiquettes du canapé, du meuble télé et de la table du Premier appartement. */
  private drawApartmentDecor(ctx: CanvasRenderingContext2D): void {
    const home = this.maps.appartement;
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("canapé", 3 * TILE, 2 * TILE - 4); // canapé sur 2 tuiles (2,3), centre = 3*TILE
    ctx.fillText("télé", (home.width - 3 + 0.5) * TILE, 2 * TILE - 4);
    ctx.fillText("table", home.table.x, home.table.y - 12);
  }

  /** Étiquette du bureau du prof (DST de math) dans « Devoir surveillé » (intérieur d'ESIGELEC). */
  private drawDevoirSurveilleDecor(ctx: CanvasRenderingContext2D): void {
    const desk = this.maps.devoirSurveille.deskPickup;
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("bureau", desk.x, desk.y - 12);
  }

  /** Étiquette de l'étale, dans la Boucherie de Yoann. */
  private drawBoucherieDecor(ctx: CanvasRenderingContext2D): void {
    const front = this.maps.boucherie.counterFront;
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("étale", front.x, front.y - 20);
  }

  /** Étiquettes du comptoir, de l'alambic et de la table du fond, à Clausen. */
  private drawClausenBarDecor(ctx: CanvasRenderingContext2D): void {
    const bar = this.maps.clausenBar;
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("comptoir", bar.counterFront.x, bar.counterFront.y - 20);
    ctx.fillText("table", bar.keyTable.x, bar.keyTable.y - 12);
  }

  /** Étiquette du coin cuisine, dans l'entrée de l'Appartement miteux. */
  private drawAppartementMiteuxDecor(ctx: CanvasRenderingContext2D): void {
    const kitchen = this.maps.appartementMiteux.kitchen;
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("cuisine", kitchen.x, kitchen.y - 12);
  }

  /** Étiquette du bureau, dans la chambre de l'Appartement miteux. */
  private drawAppartementMiteuxChambreDecor(ctx: CanvasRenderingContext2D): void {
    const desk = this.maps.appartementMiteuxChambre.deskPickup;
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("bureau", desk.x, desk.y - 12);
  }

  /**
   * Sur une carte peinte, la maison, l'eau et le bateau sont dans l'image : on
   * ne garde que les indices de jeu qu'elle ne peut pas porter (flèche d'appel
   * de la porte, cadenas du Bato tant qu'il n'est pas débloqué).
   */
  /** La carte peinte est-elle livrée et remplit-elle toute la vue caméra ? */
  private paintedMapCoversView(): boolean {
    const background = MAP_BACKGROUNDS[this.currentMapId];
    if (background === undefined || !this.sprites.has(background)) return false;
    const def = SPRITES[background];
    if (def.drawWidth !== this.map.width * TILE || def.drawHeight !== this.map.height * TILE) return false;
    const viewW = this.width / this.scale;
    const viewH = this.height / this.scale;
    return (
      this.camera.x >= 0 &&
      this.camera.y >= 0 &&
      this.camera.x + viewW <= def.drawWidth &&
      this.camera.y + viewH <= def.drawHeight
    );
  }

  private drawPaintedMapOverlays(
    ctx: CanvasRenderingContext2D,
    startX: number,
    startY: number,
    endX: number,
    endY: number
  ): void {
    if (this.isMoselleInterior(this.currentMapId)) this.drawMaisonObjets(ctx);
    ctx.fillStyle = "#ffffff";
    ctx.textAlign = "center";
    for (let y = startY; y < endY; y++) {
      for (let x = startX; x < endX; x++) {
        const tile = this.map.get(x, y);
        // Mêmes portes que le rendu par tuiles (drawMap) : la flèche d'appel
        // reste un indice de jeu que l'image peinte ne porte pas.
        if (
          tile === Tile.Door ||
          tile === Tile.Exit ||
          tile === Tile.DoorApartment ||
          tile === Tile.DoorEsigelec ||
          tile === Tile.DoorDst ||
          tile === Tile.DoorMoselle ||
          tile === Tile.DoorRoom
        ) {
          const near = Math.hypot(this.player.x - (x + 0.5) * TILE, this.player.y - (y + 0.5) * TILE) < TILE * 3;
          if (near && Math.floor(this.elapsed / 0.6) % 2 === 0) {
            ctx.font = "bold 12px monospace";
            ctx.fillText("↑", (x + 0.5) * TILE, y * TILE - 4);
          }
        } else if (tile === Tile.Boat && !this.boatUnlocked) {
          // Cadenas pixel art (1 pixel = 1 unité), sinon l'ancien émoji
          if (!this.sprites.draw(ctx, "ui_picto", PICTO_LOCK, (x + 0.5) * TILE, y * TILE - 8)) {
            ctx.font = "10px monospace";
            ctx.fillText("🔒", (x + 0.5) * TILE, y * TILE - 2);
          }
        } else if (tile === Tile.Bus) {
          // L'arrêt de bus n'est pas peint dans les cartes (en Normandie il
          // n'apparaît qu'une fois débloqué) : le moteur pose `prop_bus` sur
          // la case, ou un simple repère tant que le sprite n'est pas livré.
          if (!this.sprites.draw(ctx, "prop_bus", 0, (x + 0.5) * TILE, busDrawY(y))) {
            ctx.font = "16px monospace";
            ctx.fillText("🚌", (x + 0.5) * TILE, (y + 0.5) * TILE + 6);
          }
        }
      }
    }

    if (this.currentMapId === "clausenBar") {
      // La veste de Choupisson et la clé ne sont pas peintes dans la carte :
      // le moteur pose `prop_table_cle` (frame 0, veste + clé) sur le plateau
      // de la table du fond tant que la clé n'est pas dans le Sac. Une fois
      // prises (ensemble, voir handleTap), la table est vide : rien n'est
      // dessiné (la frame 1, veste seule, n'est plus utilisée). Même condition
      // que le tap, déduite de l'inventaire : rien à sauvegarder. Sans le
      // sprite, rien de plus n'est dessiné (rendu d'avant).
      if ((this.inventory.cle_appartement ?? 0) === 0) {
        const table = this.maps.clausenBar.keyTable;
        this.sprites.draw(ctx, "prop_table_cle", 0, table.x, table.y + KEY_TABLE_PROP_DY);
      }
    } else if (this.currentMapId === "dlr") {
      // La table de pique-nique est peinte vide dans map_dlr : le moteur pose
      // la clé de l'AirBnb humide (`prop_pique_nique_cle`) sur le plateau tant
      // qu'elle n'est pas dans le Sac. Même condition que le tap, déduite de
      // l'inventaire : rien à sauvegarder. Sans le sprite, rien de plus.
      if ((this.inventory.cle_airbnb ?? 0) === 0) {
        const table = this.maps.dlr.picnicTable;
        this.sprites.draw(ctx, "prop_pique_nique_cle", 0, table.x, table.y + PICNIC_KEY_PROP_DY);
      }
    } else if (this.currentMapId === "airbnbHumide") {
      // Le bureau est peint vide : le moteur pose le PC de chatChoux dessus
      // tant qu'il n'est pas dans le Sac (même condition que le tap, déduite
      // de l'inventaire : rien à sauvegarder). Sans le sprite, rien de plus.
      if (!this.hasItem("pc_minecraft")) {
        const desk = this.maps.airbnbHumide.deskPickup;
        this.sprites.draw(ctx, "prop_bureau_pc", 0, desk.x, desk.y + PC_DESK_PROP_DY);
      }
    } else if (this.currentMapId === "carrefour") {
      // L'étagère du rayon jardinerie est peinte avec une place libre : le
      // moteur y pose le Plant de tomate cerise tant qu'il n'est pas dans le
      // Sac (même condition que le tap, déduite de l'inventaire : rien à
      // sauvegarder). Sans le sprite, rien de plus.
      if (!this.hasItem("plant_tomate_cerise")) {
        const garden = this.maps.carrefour.garden;
        this.sprites.draw(ctx, "prop_plant_tomate", 0, garden.x, garden.y + PLANT_TOMATE_PROP_DY);
      }
    } else if (this.currentMapId === "restaurantPaella") {
      // La table est dressée avec un dessous-de-plat vide : le moteur y pose
      // la paëlla de poulet tant qu'elle n'est pas dans le Sac (même
      // condition que le tap, déduite de l'inventaire : rien à sauvegarder).
      // Sans le sprite, rien de plus.
      if (!this.hasItem("paella_poulet")) {
        const table = this.maps.restaurantPaella.paellaTable;
        this.sprites.draw(ctx, "prop_paella", 0, table.x, table.y + PAELLA_PROP_DY);
      }
    } else if (this.currentMapId === "soller") {
      // Le stand de glace n'est pas dans map_soller (carte livrée avant lui) :
      // le moteur le pose (sprite ou placeholder) tant que la carte ne le peint pas.
      this.drawGlaceStand(ctx);
    }
  }

  private drawBoat(ctx: CanvasRenderingContext2D, tx: number, ty: number): void {
    const cx = (tx + 0.5) * TILE;
    const cy = (ty + 0.5) * TILE + Math.sin(this.elapsed * 2.6) * 2;
    if (this.sprites.draw(ctx, "prop_boat", 0, cx, cy)) {
      if (!this.boatUnlocked && !this.sprites.draw(ctx, "ui_picto", PICTO_LOCK, cx, Math.round(cy) - 22)) {
        ctx.fillStyle = "#ffffff";
        ctx.font = "10px monospace";
        ctx.textAlign = "center";
        ctx.fillText("🔒", cx, cy - 16);
      }
      return;
    }
    // Coque
    ctx.fillStyle = "#7a4f2a";
    ctx.beginPath();
    ctx.moveTo(cx - 13, cy + 2);
    ctx.lineTo(cx + 13, cy + 2);
    ctx.lineTo(cx + 8, cy + 11);
    ctx.lineTo(cx - 8, cy + 11);
    ctx.closePath();
    ctx.fill();
    // Voile
    ctx.fillStyle = this.boatUnlocked ? "#f0f0e0" : "#9aa0a6";
    ctx.beginPath();
    ctx.moveTo(cx, cy - 14);
    ctx.lineTo(cx + 10, cy);
    ctx.lineTo(cx, cy);
    ctx.closePath();
    ctx.fill();
    if (!this.boatUnlocked) {
      ctx.fillStyle = "#ffffff";
      ctx.font = "10px monospace";
      ctx.textAlign = "center";
      ctx.fillText("🔒", cx, cy - 16);
    }
  }

  /** Le bus (Normandie et Gare centrale de Luxembourg-Ville) : sprite ou repli rectangle + roues. */
  private drawBus(ctx: CanvasRenderingContext2D, tx: number, ty: number): void {
    const cx = (tx + 0.5) * TILE;
    const cy = (ty + 0.5) * TILE;
    if (this.sprites.draw(ctx, "prop_bus", 0, cx, busDrawY(ty))) return;
    ctx.fillStyle = "#4a5a78";
    ctx.beginPath();
    ctx.roundRect(cx - 14, cy - 9, 28, 16, 3);
    ctx.fill();
    ctx.fillStyle = "#a8d8e8";
    ctx.fillRect(cx - 10, cy - 6, 8, 6);
    ctx.fillRect(cx + 2, cy - 6, 8, 6);
    ctx.fillStyle = "#2a2a2a";
    ctx.beginPath();
    ctx.arc(cx - 8, cy + 8, 3, 0, Math.PI * 2);
    ctx.arc(cx + 8, cy + 8, 3, 0, Math.PI * 2);
    ctx.fill();
  }

  private drawHomeDecor(ctx: CanvasRenderingContext2D): void {
    const home = this.maps.maison;
    // Lit : sprite ou oreiller blanc sur la tuile rose
    if (!this.sprites.draw(ctx, "prop_bed", 0, 3 * TILE, 2.5 * TILE)) {
      ctx.fillStyle = "#ffffff";
      ctx.fillRect(2 * TILE + 4, 2 * TILE + 8, 10, 10);
    }
    // Établi : sprite ou petits outils gris
    if (!this.sprites.draw(ctx, "prop_workbench", 0, (home.width - 3) * TILE, 2.5 * TILE)) {
      ctx.fillStyle = "#b0b8c0";
      for (let i = 0; i < 3; i++) {
        ctx.fillRect((home.width - 4) * TILE + 6 + i * 10, 2 * TILE + 10, 6, 6);
      }
    }
    // Fenêtres selon le niveau de la maison
    for (let i = 0; i < home.windows; i++) {
      ctx.fillStyle = "#a8d8f0";
      ctx.fillRect((5 + i * 6) * TILE, 4, TILE, 18);
    }
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("lit", 2.5 * TILE + 16, 2 * TILE - 4);
    ctx.fillText("établi", (home.width - 3.5) * TILE, 2 * TILE - 4);
  }

  private drawNodes(ctx: CanvasRenderingContext2D): void {
    for (const node of this.nodes) {
      if ((this.nodesTaken[node.key] ?? 0) !== 0) continue;
      if (this.sprites.draw(ctx, NODE_SPRITES[node.kind], 0, node.x, node.y)) continue;
      const sway = Math.sin(this.elapsed * 2 + node.x) * 2;
      // Cassonade : petit corail rose pétillant
      ctx.fillStyle = "#f2a3c7";
      ctx.beginPath();
      ctx.arc(node.x, node.y, 7, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "rgba(255,255,255,0.85)";
      ctx.beginPath();
      ctx.arc(node.x + sway, node.y - 10, 2.5, 0, Math.PI * 2);
      ctx.fill();
    }
  }

  /**
   * Triche /debug : tuiles solides (rouge), portails (jaune), zone
   * d'embarquement élargie du Bato si la carte en a une (contour jaune),
   * corps de Poulpette et portée d'attaque (blanc), monstres (orange),
   * ressources (vert).
   */
  private drawHitboxes(ctx: CanvasRenderingContext2D): void {
    const startX = Math.max(0, Math.floor(this.camera.x / TILE));
    const startY = Math.max(0, Math.floor(this.camera.y / TILE));
    const endX = Math.min(this.map.width, Math.ceil((this.camera.x + this.width / this.scale) / TILE) + 1);
    const endY = Math.min(this.map.height, Math.ceil((this.camera.y + this.height / this.scale) / TILE) + 1);
    ctx.lineWidth = 1;
    for (let y = startY; y < endY; y++) {
      for (let x = startX; x < endX; x++) {
        const tile = this.map.get(x, y);
        if (SOLID_TILES.has(tile)) {
          ctx.fillStyle = "rgba(255,40,40,0.28)";
        } else if (PORTAL_TILES.has(tile)) {
          ctx.fillStyle = "rgba(255,220,40,0.45)";
        } else {
          continue;
        }
        ctx.fillRect(x * TILE, y * TILE, TILE, TILE);
      }
    }
    if (this.map.boatZone) {
      const z = this.map.boatZone;
      ctx.strokeStyle = "rgba(255,220,40,0.9)";
      ctx.lineWidth = 2;
      ctx.strokeRect(z.x0, z.y0, z.x1 - z.x0, z.y1 - z.y0);
      ctx.lineWidth = 1;
    }
    ctx.strokeStyle = "#ffffff";
    ctx.beginPath();
    ctx.arc(this.player.x, this.player.y, this.player.radius, 0, Math.PI * 2);
    ctx.stroke();
    ctx.strokeStyle = "rgba(255,255,255,0.35)";
    ctx.beginPath();
    ctx.arc(this.player.x, this.player.y, this.player.radius + ATTACK_REACH, 0, Math.PI * 2);
    ctx.stroke();
    ctx.strokeStyle = "#ff9f40";
    for (const spawn of this.spawns) {
      const m = spawn.monster;
      if (!m) {
        // Point d'apparition vide : petite croix
        ctx.strokeRect(spawn.x - 3, spawn.y - 3, 6, 6);
        continue;
      }
      ctx.strokeRect(m.x - m.def.width / 2, m.y - m.def.height / 2, m.def.width, m.def.height);
      ctx.beginPath();
      ctx.arc(m.x, m.y, m.def.detectRange, 0, Math.PI * 2);
      ctx.stroke();
    }
    ctx.strokeStyle = "#5dff8a";
    for (const node of this.nodes) {
      if ((this.nodesTaken[node.key] ?? 0) !== 0) continue;
      ctx.beginPath();
      ctx.arc(node.x, node.y, this.player.radius + 8, 0, Math.PI * 2);
      ctx.stroke();
    }
  }

  /** Triche /debug : FPS, carte, position, tuile sous Poulpette. */
  private drawDebugOverlay(ctx: CanvasRenderingContext2D): void {
    if (this.elapsed - this.debugTextAt > 0.25 || this.debugText === "") {
      this.debugTextAt = this.elapsed;
      const tx = Math.floor(this.player.x / TILE);
      const ty = Math.floor(this.player.y / TILE);
      let alive = 0;
      for (const s of this.spawns) if (s.monster) alive++;
      this.debugText =
        `${Math.round(1000 / this.frameMsAvg)} fps · ${this.currentMapId} · ` + // texte-technique : surimpression de debug
        `tuile ${tx},${ty} (${Tile[this.map.get(tx, ty)]}) · ` + // texte-technique
        `${Math.round(this.player.x)},${Math.round(this.player.y)} · ` +
        `monstres ${alive}/${this.spawns.length} · dpr ${Math.min(window.devicePixelRatio || 1, this.dprCap)}`; // texte-technique
      ctx.font = "11px monospace";
      this.debugTextWidth = ctx.measureText(this.debugText).width + 12;
    }
    // Sous la bulle d'astuce (y 44-74), pour ne jamais être masqué
    ctx.font = "11px monospace";
    ctx.textAlign = "left";
    ctx.fillStyle = "rgba(0,0,0,0.6)";
    ctx.fillRect(10, 80, this.debugTextWidth, 18);
    ctx.fillStyle = "#9dffb0";
    ctx.fillText(this.debugText, 16, 93);
  }

  private drawFloatingTexts(ctx: CanvasRenderingContext2D): void {
    ctx.font = "bold 11px monospace";
    ctx.textAlign = "center";
    for (const ft of this.floatingTexts) {
      ctx.fillStyle = `rgba(255,240,150,${Math.min(1, ft.ttl / 0.4)})`;
      ctx.fillText(ft.text, ft.x, ft.y);
    }
  }

  private drawHud(ctx: CanvasRenderingContext2D): void {
    if (this.worldMap.open) return;
    // Cœurs : l'espacement se resserre quand Poulpette a beaucoup de PV
    const maxHp = this.player.maxHp;
    const spacing = Math.max(14, Math.min(24, (this.width * 0.45) / maxHp));
    ctx.textAlign = "left";
    if (this.sprites.has("ui_heart")) {
      // Cœurs pixel art (pixels d'interface, voir ui/UiPixels.ts) : même
      // espacement, arrondi au pixel d'interface pour rester sur une grille ;
      // jamais plus serré que la largeur du cœur (pas de chevauchement).
      const k = UI_PX.k;
      const step = Math.max(HEART_W + 1, Math.round(spacing / UI_PX.css)) * k;
      const x0 = toDevice(22) - ((HEART_W * k) >> 1);
      const y0 = toDevice(24) - ((HEART_H * k) >> 1);
      uiBegin(ctx);
      for (let i = 0; i < maxHp; i++) {
        uiBlit(ctx, this.sprites, "ui_heart", i < this.player.hp ? 0 : 1, x0 + i * step, y0);
      }
      uiEnd(ctx);
    } else {
      ctx.font = `${Math.max(12, spacing - 4)}px monospace`;
      for (let i = 0; i < maxHp; i++) {
        ctx.fillStyle = i < this.player.hp ? "#e64a4a" : "rgba(255,255,255,0.25)";
        ctx.fillText("♥", 14 + i * spacing, 32);
      }
    }
    ctx.fillStyle = "rgba(255,255,255,0.4)";
    ctx.font = "10px monospace";
    ctx.fillText(GAME_VERSION, 14, this.height - 10);
    if (this.cheating) {
      ctx.fillStyle = "#ff6b6b";
      ctx.fillText("🛠 triches actives", 14, this.height - 24);
    }
    if (DEBUG.overlay) this.drawDebugOverlay(ctx);

    if (this.hint && this.elapsed < this.hint.until) this.drawHint(ctx, this.hint.text, this.hint.bagIcon);

    // Nom de la carte à l'arrivée
    if (this.mapTitle && this.elapsed < this.mapTitle.until) {
      const fade = Math.min(1, (this.mapTitle.until - this.elapsed) / 0.6);
      ctx.fillStyle = `rgba(255,215,106,${fade})`;
      ctx.font = "bold 22px monospace";
      ctx.textAlign = "center";
      ctx.fillText(this.mapTitle.text, this.width / 2, this.height / 2 - 70);
    }

    if (this.banner && this.elapsed < this.banner.until) {
      ctx.font = "bold 26px monospace";
      const w = ctx.measureText(this.banner.text).width + 48;
      // Cadre de cuir cousu (`ui_frame`, le même que le Sac), sinon l'ancien cartouche
      const k = UI_PX.k;
      const fw = snapFrameLenUp(uiLen(w), FRAME_CORNER, FRAME_PERIOD);
      const fh = snapFrameLenUp(uiLen(48), FRAME_CORNER, FRAME_PERIOD);
      const devX = Math.round((this.width / 2) * UI_PX.dpr - (fw * k) / 2);
      const devY = Math.round((this.height / 2 - 36) * UI_PX.dpr - (fh * k) / 2);
      if (!this.bannerSkin.frame(ctx, this.sprites, fw, fh, devX, devY)) {
        ctx.fillStyle = "rgba(20,25,50,0.9)";
        ctx.beginPath();
        ctx.roundRect((this.width - w) / 2, this.height / 2 - 60, w, 48, 10);
        ctx.fill();
        ctx.strokeStyle = "#ffd76a";
        ctx.lineWidth = 2;
        ctx.stroke();
      }
      ctx.fillStyle = "#ffd76a";
      ctx.textAlign = "center";
      ctx.fillText(this.banner.text, this.width / 2, this.height / 2 - 27);
    }
  }

  /**
   * Bandeau d'indice : cuir cousu à rivets (`ui_hint`, 3 tranches répétées,
   * pixels d'interface) autour du texte du code, mini-sac dessiné au bout
   * quand un objet part dans le Sac. Repli : l'ancien cartouche translucide.
   */
  private drawHint(ctx: CanvasRenderingContext2D, text: string, bagIcon: boolean): void {
    ctx.font = "14px monospace";
    const textW = ctx.measureText(text).width;
    const k = UI_PX.k;
    const css = UI_PX.css;
    const icon = bagIcon && this.sprites.has("ui_tab_icons");
    const iconW = icon ? (HINT_ICON + 4) * css : 0;
    const maxW = snapFrameLen(uiLen(this.width - 20), HINT_CAP, HINT_PERIOD);
    const w = Math.min(maxW, snapFrameLenUp(uiLen(textW + iconW + 28), HINT_CAP, HINT_PERIOD));
    const devX = Math.round((this.width / 2) * UI_PX.dpr - (w * k) / 2);
    const devY = toDevice(44);
    if (this.hintSkin.strip(ctx, this.sprites, "ui_hint", HINT_CAP, w, devX, devY)) {
      // Texte centré sur l'intérieur bleu nuit (lignes 6 à 18 du bandeau)
      const baseline = (devY + HINT_TEXT_ROW * k) / UI_PX.dpr + 5;
      const left = this.width / 2 - (textW + iconW) / 2;
      ctx.fillStyle = "#ffffff";
      ctx.textAlign = "left";
      ctx.fillText(text, left, baseline);
      if (icon) {
        const ix = toDevice(left + textW) + 4 * k;
        const iy = Math.round(devY + HINT_TEXT_ROW * k - (HINT_ICON * k) / 2);
        uiBegin(ctx);
        uiBlit(ctx, this.sprites, "ui_tab_icons", 0, ix, iy);
        uiEnd(ctx);
      }
      return;
    }
    ctx.fillStyle = "rgba(20,25,50,0.85)";
    const fw = Math.min(textW + 28, this.width - 20);
    ctx.beginPath();
    ctx.roundRect((this.width - fw) / 2, 44, fw, 30, 8);
    ctx.fill();
    ctx.fillStyle = "#ffffff";
    ctx.textAlign = "center";
    ctx.fillText(text, this.width / 2, 64);
  }
}
