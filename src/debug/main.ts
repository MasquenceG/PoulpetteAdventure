/**
 * Page /debug : outil de développement, pensé pour le téléphone.
 *
 * Travaille sur une copie de la sauvegarde (même localStorage que le jeu) :
 * rien n'est écrit tant qu'on n'appuie pas sur « Sauver ». Les triches, elles,
 * sont enregistrées immédiatement sous leur propre clé (voir game/debug.ts).
 * Le jeu se recharge tout seul quand cette page modifie la partie depuis un
 * autre onglet, pour que son autosave n'écrase rien.
 *
 * Accès en jeu (PWA plein écran, sans barre d'adresse) : 5 taps sur le numéro
 * de version en bas à gauche.
 */

import { GAME_VERSION, TILE } from "../game/constants";
import {
  BOULANGERIE_MIRABELLES,
  DLR_CHARIOTS,
  DLR_KEHRBOTS,
  GLACIER_TOURISTES,
  SAVE_STORAGE_KEY,
  SAVE_VERSION,
  SaveManager,
  newGameSave,
  type MapId,
  type QuestStage,
  type SaveData
} from "../game/save/SaveManager";
import { ITEMS, STACK_MAX, type ItemId } from "../game/items";
import {
  HOUSE_HP_BONUS,
  HOUSE_MAX_LEVEL,
  LEVEL_CAP,
  SKILL_UNLOCK_LEVEL,
  statsForLevel,
  xpForLevel
} from "../game/stats";
import {
  DEBUG_DEFAULTS,
  DEBUG_STORAGE_KEY,
  clearDebugFlags,
  loadDebugFlags,
  saveDebugFlags,
  signalSaveChanged,
  type DebugFlags,
  type TitreMode
} from "../game/debug";
import { Audio, type SoundId } from "../game/audio";
import type { ThemeId } from "../game/audio/themes";
import { GuilisIsland } from "../game/world/GuilisIsland";
import { DodoIsland } from "../game/world/DodoIsland";
import { HomeInterior } from "../game/world/HomeInterior";
import { Normandie } from "../game/world/Normandie";
import { ApartmentInterior } from "../game/world/ApartmentInterior";
import { EsigelecHallInterior } from "../game/world/EsigelecHallInterior";
import { DevoirSurveilleInterior } from "../game/world/DevoirSurveilleInterior";
import { BoucherieInterior } from "../game/world/BoucherieInterior";
import { RotomagusInterior } from "../game/world/RotomagusInterior";
import { LuxembourgVille } from "../game/world/LuxembourgVille";
import { ClausenBarInterior } from "../game/world/ClausenBarInterior";
import { AppartementMiteuxInterior } from "../game/world/AppartementMiteuxInterior";
import { AppartementMiteuxChambreInterior } from "../game/world/AppartementMiteuxChambreInterior";
import { Dlr } from "../game/world/Dlr";
import { LaboMecatroniqueInterior } from "../game/world/LaboMecatroniqueInterior";
import { AirbnbHumideInterior } from "../game/world/AirbnbHumideInterior";
import { Audun } from "../game/world/Audun";
import { BoulangerieAudunInterior } from "../game/world/BoulangerieAudunInterior";
import { ImmeubleAudunInterior } from "../game/world/ImmeubleAudunInterior";
import { DernierAppartementInterior } from "../game/world/DernierAppartementInterior";
import { CarrefourInterior } from "../game/world/CarrefourInterior";
import { Soller } from "../game/world/Soller";
import { HotelSollerInterior } from "../game/world/HotelSollerInterior";
import { Chambre44Interior } from "../game/world/Chambre44Interior";
import { RestaurantPaellaInterior } from "../game/world/RestaurantPaellaInterior";
import { Moselle } from "../game/world/Moselle";
import { MAISON_OBJET_IDS } from "../game/world/MaisonObjets";
import {
  BureauMoselleInterior,
  ChambreCoupleInterior,
  ChambrePoulpetteInterior,
  CouloirMoselleInterior,
  DeuxiemeChambreInterior,
  JardinMoselleInterior,
  SalleDeBainInterior,
  SalonMoselleInterior
} from "../game/world/MoselleInterieurs";

// ------------------------------------------------------------------ données

const BACKUP_PREFIX = `${SAVE_STORAGE_KEY}_backup_`;
/** Copie de la vraie partie, refaite avant chaque écriture depuis /debug. */
const DEBUG_BACKUP_KEY = `${BACKUP_PREFIX}debug`;

/** Met la sauvegarde actuelle de côté avant que /debug ne la remplace. */
function backupBeforeWrite(): void {
  const raw = readStorage(SAVE_STORAGE_KEY);
  if (!raw) return;
  try {
    localStorage.setItem(DEBUG_BACKUP_KEY, raw);
  } catch {
    // Faute de place, tant pis pour la copie.
  }
}

const MAP_NAMES: Record<MapId, string> = {
  guilis: "Île des Guilis",
  dodo: "Île du Dodo",
  maison: "Maison de Poulpette",
  normandie: "Normandie",
  appartement: "Premier appartement",
  esigelecHall: "Hall d'entrée (ESIGELEC)",
  devoirSurveille: "Devoir surveillé",
  boucherie: "Boucherie de Yoann",
  rotomagus: "Rotomagus",
  luxembourg: "Luxembourg-Ville",
  clausenBar: "Clausen",
  appartementMiteux: "Appartement miteux",
  appartementMiteuxChambre: "Chambre (Appartement miteux)",
  dlr: "DLR (Allemagne)",
  laboMecatronique: "Laboratoire mécatronique",
  airbnbHumide: "AirBnb humide",
  audun: "Audun-le-Tiche",
  hallImmeuble: "Entrée de l'immeuble",
  dernierAppartement: "Dernier appartement",
  carrefour: "Carrefour",
  soller: "Port de Sóller",
  hotelSoller: "Hôtel 5 étoiles",
  chambre44: "Chambre 44",
  restaurantPaella: "Restaurant de paëlla",
  boulangerieAudun: "Boulangerie « O PÉTRIN D'AUDUN »",
  moselle: "Est de la Moselle frontalière",
  salonMoselle: "Grand salon (Moselle)",
  jardinMoselle: "Jardin (Moselle)",
  couloirMoselle: "Couloir de l'étage (Moselle)",
  chambreCouple: "Chambre de chatChoux et Choupisson",
  chambrePoulpette: "Chambre de Poulpette",
  deuxiemeChambre: "Deuxième chambre",
  bureauMoselle: "Bureau (Moselle)",
  salleDeBain: "Salle de bain (Moselle)"
};

const STAGE_NAMES: Record<QuestStage, string> = {
  none: "Pas commencée",
  active: "En cours",
  done: "Terminée"
};

/** Étapes de « Cap sur l'île du Dodo » (VoyageQuest.step), telles que Game.ts les lit. */
const VOYAGE_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, "1 — prendre Le Bato au ponton"],
  [2, "2 — sur l'île du Dodo : chouette + cassonade"],
  [3, "3 — (inutilisée)"],
  [4, "4 — rapporter la cassonade à Grosse Marmotte"]
];

/** Étapes de « Cap sur la Normandie » (NormandyQuest.step), telles que Game.ts les lit. */
const CAP_NORMANDIE_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, "1 — souvenir déclenché par la photo, retour voir Grosse Marmotte"],
  [2, "2 — Marmotte a révélé la Normandie, Bato débloqué"],
  [3, "3 — note lue à l'appartement, en route pour l'ESIGELEC"],
  [4, "4 — Geoffrey rencontré, chatChoux et Choupisson viennent de partir"]
];

/** Étapes de « Cap sur le Luxembourg » (LuxembourgQuest.step), telles que Game.ts les lit. */
const CAP_LUXEMBOURG_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, "1 — bus pris, arrivée Gare centrale"],
  [2, "2 — clé de l'appartement trouvée à Clausen"],
  [3, "3 — note « Stage terminé ! » lue dans la chambre"],
  [4, "4 — Petit-Choupisson rencontré à Belval"],
  [5, "5 — de retour à la Gare centrale, choix DLR ouvert"]
];

/** Étapes de « Cap sur DLR » (DlrQuest.step), telles que Game.ts les lit. */
const CAP_DLR_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, "1 — arrivée à DLR (bus)"],
  [2, "2 — Christof rencontré, il veut la carte nettoyée"],
  [3, "3 — carte nettoyée (4 Kehrbots + 2 Chariots fous), retour à Christof"],
  [4, "4 — Christof a révélé Audun-le-Tiche"],
  [5, "5 — de retour au bus, direction Audun-le-Tiche (Audun apparaît sur la carte du monde)"]
];

/** Étapes de « Cap sur Audun-le-Tiche » (AudunQuest.step), telles que Game.ts les lit. */
const CAP_AUDUN_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, "1 — arrivée à Audun-le-Tiche"],
  [2, "2 — Propriétaire rencontré, clé de la boîte aux lettres donnée"],
  [3, "3 — boîte ouverte, lettre lue (Port de Sóller apparaît sur la carte du monde)"],
  [4, "4 — de retour au bus, direction Majorque"]
];

/** Étapes de « Cap sur Majorque » (MajorqueQuest.step), telles que Game.ts les lit. */
const CAP_MAJORQUE_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, "1 — arrivée à Port de Sóller"],
  [2, "2 — paëlla prise / scène de la Serveuse vue"],
  [3, "3 — chambre 44 atteinte"],
  [4, "4 — Bébé-Poulpette rencontrée (elle disparaît de la chambre)"],
  [5, "5 — proposition acceptée, fondu lancé (arrivée en Moselle)"]
];

/** Étapes de « Cap sur la Moselle » (MoselleQuest.step), telles que Game.ts les lit. */
const CAP_MOSELLE_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, "1 — arrivée dans l'Est de la Moselle frontalière"],
  [2, "2 — scène du salon vue, écran « Fin » : l'arrêt de bus est actif"]
];

/** Étapes de la quête facultative de la Boulangère (BoulangerieQuest.step), telles que Game.ts les lit. */
const BOULANGERIE_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, `1 — acceptée : rapporter ${BOULANGERIE_MIRABELLES} mirabelles (lâchées par les Guêpes)`],
  [2, "2 — rendue : Tarte aux mirabelles reçue"]
];

/** Étapes de la quête facultative du Glacier (GlacierQuest.step), telles que Game.ts les lit. */
const GLACIER_STEPS: Array<[number, string]> = [
  [0, "0 — pas commencée"],
  [1, `1 — acceptée : chasser ${GLACIER_TOURISTES} Touristes (compteur ci-dessous)`],
  [2, "2 — rendue : Glace à l'orange reçue"]
];

/** PNJ (et étapes de dialogue) mémorisés dans flags.talkedTo. */
const TALKED_TO: Array<[string, string]> = [
  ["marmotte", "Grosse Marmotte"],
  ["chouette", "Petite chouette qui chante"],
  ["chouette_intro", "Intro de la chouette (jardin indiqué)"],
  ["dede:bus_unlocked", "Dédé rencontré (bus apparu en Normandie)"],
  ["christof:met", "Christof rencontré (DLR)"],
  ["christof:audun", "Christof a révélé Audun-le-Tiche (DLR)"],
  ["proprietaire", "Propriétaire rencontré (Audun-le-Tiche)"],
  ["bebe_poulpette", "Bébé-Poulpette retrouvée (Port de Sóller)"]
];

/** Messages à usage unique connus (flags.seen). */
const SEEN_KEYS: Array<[string, string]> = [
  ["map:guilis", "Titre « Île des Guilis »"],
  ["map:dodo", "Titre « Île du Dodo »"],
  ["map:maison", "Titre « Maison de Poulpette »"],
  ["map:normandie", "Titre « Normandie »"],
  ["map:luxembourg", "Titre « Luxembourg-Ville »"],
  ["home:first", "Ambiance de la maison"],
  ["home:upgraded", "Ambiance maison améliorée"],
  ["boat:depart", "Premier embarquement sur Le Bato"],
  ["bus:depart", "Premier embarquement sur le bus"],
  ["normandie:arrival", "Arrivée en Normandie"],
  ["luxembourg:arrival", "Arrivée à Luxembourg-Ville"],
  ["luxembourg:dlr_hint", "Panneau des départs (indice DLR)"],
  ["map:dlr", "Titre « DLR (Allemagne) »"],
  ["dlr:arrival", "Arrivée à DLR"],
  ["map:audun", "Titre « Audun-le-Tiche »"],
  ["audun_arrivee", "Arrivée à Audun-le-Tiche"],
  ["map:soller", "Titre « Port de Sóller »"],
  ["soller_arrivee", "Arrivée à Port de Sóller"],
  ["map:moselle", "Titre « Est de la Moselle frontalière »"]
];

const SOUNDS: SoundId[] = [
  "hit",
  "kill",
  "pop",
  "hurt",
  "pickup",
  "levelUp",
  "quest",
  "dash",
  "dialogue",
  "ui",
  "portal",
  "travel",
  "upgrade",
  "sleep",
  "defeat",
  "sad",
  "charge"
];

/** Un thème par carte, plus l'écran de fin : pour les écouter sans traverser le jeu. */
const MUSIC_THEMES: [ThemeId, string][] = [
  ["guilis", "Guilis"],
  ["dodo", "Dodo"],
  ["normandie", "Normandie"],
  ["luxembourg", "Luxembourg"],
  ["dlr", "DLR"],
  ["audun", "Audun"],
  ["soller", "Sóller"],
  ["moselle", "Moselle"],
  ["titre", "Écran titre"],
  ["fin", "Fin"]
];
let musicInterior = false;
let musicSleeping = false;
let musicTheme: ThemeId | null = null;

const SPEEDS = [0.5, 1, 1.5, 2, 3];

interface Teleport {
  label: string;
  map: MapId;
  point: () => { x: number; y: number };
  /** Donne la paëlla : l'Hôtel et la chambre 44 ne s'ouvrent qu'avec elle (voir `Soller.ts::unlockHotel`). */
  paella?: boolean;
}

const guilis = new GuilisIsland();
const dodo = new DodoIsland();
const normandie = new Normandie();
const apartment = new ApartmentInterior();
const esigelecHall = new EsigelecHallInterior();
const devoirSurveille = new DevoirSurveilleInterior();
const boucherie = new BoucherieInterior();
const rotomagus = new RotomagusInterior();
const luxembourg = new LuxembourgVille();
const clausenBar = new ClausenBarInterior();
const appartementMiteux = new AppartementMiteuxInterior();
const appartementMiteuxChambre = new AppartementMiteuxChambreInterior();
const dlr = new Dlr();
const laboMecatronique = new LaboMecatroniqueInterior();
const airbnbHumide = new AirbnbHumideInterior();
const audun = new Audun();
const hallImmeuble = new ImmeubleAudunInterior();
const dernierAppartement = new DernierAppartementInterior();
const carrefour = new CarrefourInterior();
const boulangerie = new BoulangerieAudunInterior();
const soller = new Soller();
const hotelSoller = new HotelSollerInterior();
const chambre44 = new Chambre44Interior();
const restaurantPaella = new RestaurantPaellaInterior();
const moselle = new Moselle();
const salonMoselle = new SalonMoselleInterior();
const jardinMoselle = new JardinMoselleInterior();
const couloirMoselle = new CouloirMoselleInterior();
const chambreCouple = new ChambreCoupleInterior();
const chambrePoulpette = new ChambrePoulpetteInterior();
const deuxiemeChambre = new DeuxiemeChambreInterior();
const bureauMoselle = new BureauMoselleInterior();
const salleDeBain = new SalleDeBainInterior();

const TELEPORTS: Teleport[] = [
  { label: "Guilis — départ", map: "guilis", point: () => guilis.spawn },
  { label: "Guilis — devant la maison", map: "guilis", point: () => guilis.doorSpawn },
  { label: "Guilis — ponton du Bato", map: "guilis", point: () => ({ x: guilis.boatSpot.x, y: guilis.boatSpot.y - TILE }) },
  { label: "Maison — entrée", map: "maison", point: () => new HomeInterior(data.house.level).spawn },
  { label: "Dodo — ponton", map: "dodo", point: () => dodo.spawn },
  { label: "Dodo — jardin de cassonade", map: "dodo", point: () => ({ x: 29 * TILE, y: 6.5 * TILE }) },
  { label: "Normandie — arrivée", map: "normandie", point: () => normandie.spawn },
  // -TILE : table/bureau sont des tuiles solides (Tile.TableWhite/TeacherDesk),
  // se téléporter pile dessus ferait renvoyer Poulpette au spawn (collides()).
  { label: "Premier appartement — table", map: "appartement", point: () => ({ x: apartment.table.x, y: apartment.table.y + TILE }) },
  { label: "Hall d'entrée ESIGELEC — entrée", map: "esigelecHall", point: () => esigelecHall.spawn },
  {
    label: "Hall d'entrée ESIGELEC — près de Geoffrey",
    map: "esigelecHall",
    point: () => ({ x: esigelecHall.geoffreySpot.x, y: esigelecHall.geoffreySpot.y + TILE })
  },
  { label: "Devoir surveillé — bureau du prof (DST)", map: "devoirSurveille", point: () => ({ x: devoirSurveille.deskPickup.x, y: devoirSurveille.deskPickup.y + TILE }) },
  { label: "Boucherie de Yoann — devant l'étale", map: "boucherie", point: () => boucherie.counterFront },
  { label: "Rotomagus — entrée", map: "rotomagus", point: () => rotomagus.spawn },
  { label: "Rotomagus — près de Dédé", map: "rotomagus", point: () => ({ x: rotomagus.dedeSpot.x, y: rotomagus.dedeSpot.y + TILE }) },
  { label: "Normandie — devant le bus", map: "normandie", point: () => ({ x: 48 * TILE + 16, y: 25 * TILE }) },
  { label: "Luxembourg-Ville — Gare centrale", map: "luxembourg", point: () => luxembourg.spawn },
  { label: "Luxembourg-Ville — Belval (Petit-Choupisson)", map: "luxembourg", point: () => ({ x: luxembourg.belvalSpot.x, y: luxembourg.belvalSpot.y + TILE }) },
  { label: "Clausen — devant le comptoir", map: "clausenBar", point: () => clausenBar.counterFront },
  { label: "Clausen — table du fond (clé)", map: "clausenBar", point: () => ({ x: clausenBar.keyTable.x, y: clausenBar.keyTable.y + TILE }) },
  { label: "Appartement miteux — entrée", map: "appartementMiteux", point: () => appartementMiteux.spawn },
  { label: "Chambre — bureau (note)", map: "appartementMiteuxChambre", point: () => ({ x: appartementMiteuxChambre.deskPickup.x, y: appartementMiteuxChambre.deskPickup.y + TILE }) },
  { label: "DLR — arrêt de bus (arrivée)", map: "dlr", point: () => dlr.spawn },
  { label: "DLR — devant le labo", map: "dlr", point: () => dlr.buildings.find((b) => b.door === "labo")!.outsideSpawn },
  { label: "DLR — table de pique-nique (clé)", map: "dlr", point: () => ({ x: dlr.picnicTable.x - TILE, y: dlr.picnicTable.y + TILE }) },
  { label: "DLR — devant l'AirBnb humide", map: "dlr", point: () => dlr.buildings.find((b) => b.door === "airbnb")!.outsideSpawn },
  { label: "DLR — route de l'ouest", map: "dlr", point: () => ({ x: 2.5 * TILE, y: 20.5 * TILE }) },
  { label: "Labo mécatronique — entrée", map: "laboMecatronique", point: () => laboMecatronique.spawn },
  { label: "Labo mécatronique — près de Christof", map: "laboMecatronique", point: () => ({ x: laboMecatronique.christofSpot.x + TILE, y: laboMecatronique.christofSpot.y }) },
  { label: "AirBnb humide — entrée", map: "airbnbHumide", point: () => airbnbHumide.spawn },
  { label: "AirBnb humide — bureau (PC)", map: "airbnbHumide", point: () => ({ x: airbnbHumide.deskPickup.x, y: airbnbHumide.deskPickup.y + TILE }) },
  { label: "Audun — arrêt de bus (arrivée)", map: "audun", point: () => audun.spawn },
  { label: "Audun — devant le Dernier appartement", map: "audun", point: () => audun.buildings.find((b) => b.door === "dernierAppartement")!.outsideSpawn },
  { label: "Audun — devant le Carrefour", map: "audun", point: () => audun.buildings.find((b) => b.door === "carrefour")!.outsideSpawn },
  { label: "Audun — verger de mirabelliers", map: "audun", point: () => ({ x: 7.5 * TILE, y: 14.5 * TILE }) },
  { label: "Entrée de l'immeuble — hall", map: "hallImmeuble", point: () => hallImmeuble.spawn },
  { label: "Entrée de l'immeuble — boîtes aux lettres", map: "hallImmeuble", point: () => ({ x: hallImmeuble.mailboxes.x, y: hallImmeuble.mailboxes.y - TILE }) },
  { label: "Entrée de l'immeuble — ascenseur en panne", map: "hallImmeuble", point: () => ({ x: hallImmeuble.elevator.x, y: hallImmeuble.elevator.y + TILE }) },
  { label: "Dernier appartement — entrée", map: "dernierAppartement", point: () => dernierAppartement.spawn },
  { label: "Dernier appartement — près du Propriétaire", map: "dernierAppartement", point: () => ({ x: dernierAppartement.proprietaireSpot.x, y: dernierAppartement.proprietaireSpot.y + 2 * TILE }) },
  { label: "Carrefour — entrée", map: "carrefour", point: () => carrefour.spawn },
  { label: "Carrefour — rayon jardinerie", map: "carrefour", point: () => ({ x: carrefour.garden.x, y: carrefour.garden.y + TILE }) },
  { label: "Audun — devant la boulangerie", map: "audun", point: () => audun.buildings.find((b) => b.door === "boulangerie")!.outsideSpawn },
  { label: "Boulangerie — devant le comptoir", map: "boulangerieAudun", point: () => ({ x: boulangerie.boulangereSpot.x, y: boulangerie.boulangereSpot.y + 2 * TILE }) },
  { label: "Sóller — arrêt de bus (arrivée)", map: "soller", point: () => soller.spawn },
  { label: "Sóller — terrasse du Glacier (stand de glace)", map: "soller", point: () => ({ x: soller.stand.x, y: soller.stand.bottom + 0.6 * TILE }) },
  { label: "Sóller — devant l'Hôtel", map: "soller", point: () => soller.buildings.find((b) => b.door === "hotel")!.outsideSpawn, paella: true },
  { label: "Sóller — devant le Restaurant", map: "soller", point: () => soller.buildings.find((b) => b.door === "restaurant")!.outsideSpawn },
  { label: "Sóller — plage (près des Méduses)", map: "soller", point: () => ({ x: 16.5 * TILE, y: 22.5 * TILE }) },
  { label: "Hôtel — hall (entrée)", map: "hotelSoller", point: () => hotelSoller.spawn, paella: true },
  { label: "Chambre 44 — entrée", map: "chambre44", point: () => chambre44.spawn, paella: true },
  { label: "Restaurant — près de la paëlla", map: "restaurantPaella", point: () => ({ x: restaurantPaella.paellaTable.x, y: restaurantPaella.paellaTable.y + 2 * TILE }) },
  { label: "Moselle — arrivée (chemin de l'ouest)", map: "moselle", point: () => moselle.spawn },
  { label: "Moselle — devant la maison", map: "moselle", point: () => moselle.house.outsideSpawn },
  { label: "Moselle — arrêt de bus", map: "moselle", point: () => ({ x: moselle.busSpot.x, y: moselle.busSpot.y - TILE }) },
  { label: "Salon — entrée", map: "salonMoselle", point: () => salonMoselle.spawn },
  { label: "Salon — près de chatChoux et Choupisson", map: "salonMoselle", point: () => ({ x: salonMoselle.chatchouxSpot.x + TILE / 2, y: salonMoselle.chatchouxSpot.y + TILE }) },
  { label: "Jardin — entrée", map: "jardinMoselle", point: () => jardinMoselle.spawn },
  { label: "Couloir de l'étage — escalier", map: "couloirMoselle", point: () => couloirMoselle.spawn },
  { label: "Chambre du couple — près de Bébé-Poulpette", map: "chambreCouple", point: () => ({ x: chambreCouple.bebeSpot.x, y: chambreCouple.bebeSpot.y + 2 * TILE }) },
  { label: "Chambre de Poulpette — entrée", map: "chambrePoulpette", point: () => chambrePoulpette.spawn },
  { label: "Deuxième chambre — près de Petit-Choupisson", map: "deuxiemeChambre", point: () => ({ x: deuxiemeChambre.petitSpot.x, y: deuxiemeChambre.petitSpot.y + 2 * TILE }) },
  { label: "Bureau — entrée", map: "bureauMoselle", point: () => bureauMoselle.spawn },
  { label: "Salle de bain — entrée", map: "salleDeBain", point: () => salleDeBain.spawn }
];

// ------------------------------------------------------------------- état

const saveManager = new SaveManager();
const audio = new Audio();

/** Copie de travail de la sauvegarde, écrite seulement sur « Sauver ». */
let data: SaveData;
/** Une sauvegarde existe dans le stockage. */
let hasSave = false;
/** Contenu brut présent mais illisible par le jeu (corrompu, version inconnue…). */
let unreadableRaw: string | null = null;
let dirty = false;
/** Déjà prévenu que le jeu a écrit pendant qu'on modifiait. */
let warnedStale = false;
let flags: DebugFlags = loadDebugFlags();
/** Sections repliées par l'utilisateur, conservées entre deux rendus. */
const closed = new Set<string>(readClosed());

function readClosed(): string[] {
  try {
    const raw = sessionStorage.getItem("poulpette_debug_closed");
    const list = raw ? (JSON.parse(raw) as unknown) : [];
    return Array.isArray(list) ? list.filter((s): s is string => typeof s === "string") : [];
  } catch {
    return [];
  }
}

function writeClosed(): void {
  try {
    sessionStorage.setItem("poulpette_debug_closed", JSON.stringify([...closed]));
  } catch {
    // Sans importance.
  }
}

function readStorage(key: string): string | null {
  try {
    return localStorage.getItem(key);
  } catch {
    return null;
  }
}

/** (Re)lit la sauvegarde depuis le stockage et oublie les modifications. */
function reloadFromStorage(): void {
  warnedStale = false;
  const raw = readStorage(SAVE_STORAGE_KEY);
  const loaded = raw ? saveManager.load() : null;
  hasSave = loaded !== null;
  unreadableRaw = raw && !loaded ? raw : null;
  data = loaded ?? newGameSave();
  dirty = false;
}

function markDirty(): void {
  dirty = true;
  render();
}

// ---------------------------------------------------------------- helpers DOM

type Child = Node | string | null | undefined | false;

function h<K extends keyof HTMLElementTagNameMap>(
  tag: K,
  props: Partial<Record<string, unknown>> = {},
  ...children: Child[]
): HTMLElementTagNameMap[K] {
  const el = document.createElement(tag);
  for (const [key, value] of Object.entries(props)) {
    if (value === undefined || value === null || value === false) continue;
    if (key.startsWith("on") && typeof value === "function") {
      el.addEventListener(key.slice(2).toLowerCase(), value as EventListener);
    } else if (key === "className") {
      el.className = String(value);
    } else if (key in el && typeof value !== "string") {
      (el as unknown as Record<string, unknown>)[key] = value;
    } else {
      el.setAttribute(key, value === true ? "" : String(value));
    }
  }
  for (const c of children) {
    if (c === null || c === undefined || c === false) continue;
    el.append(c);
  }
  return el;
}

function card(id: string, title: string, ...children: Child[]): HTMLDetailsElement {
  const el = h("details", { className: "card", open: !closed.has(id) }, h("summary", {}, title), h("div", { className: "body" }, ...children));
  el.dataset.id = id;
  el.addEventListener("toggle", () => {
    if (el.open) closed.delete(id);
    else closed.add(id);
    writeClosed();
  });
  return el;
}

function labelEl(text: string, hint?: string): HTMLElement {
  return h("span", { className: "label" }, text, hint ? h("span", { className: "hint" }, hint) : null);
}

function clamp(v: number, min: number, max: number): number {
  return Math.min(max, Math.max(min, v));
}

/** Ligne « libellé  [−] [valeur] [+]  (boutons rapides) ». */
function numberRow(
  label: string,
  value: number,
  min: number,
  max: number,
  onChange: (v: number) => void,
  opts: { hint?: string; step?: number; quick?: Array<[string, number]> } = {}
): HTMLElement {
  const step = opts.step ?? 1;
  const set = (v: number) => {
    const next = clamp(Math.round(v / step) * step, min, max);
    if (next !== value) onChange(next);
    else render();
  };
  const input = h("input", {
    type: "number",
    inputMode: step < 1 ? "decimal" : "numeric",
    min: String(min),
    max: String(max),
    step: String(step),
    value: String(value),
    onChange: () => {
      const v = Number(input.value);
      if (Number.isFinite(v)) set(v);
      else render();
    }
  });
  return h(
    "div",
    { className: "row" },
    labelEl(label, opts.hint),
    h(
      "div",
      { className: "stepper" },
      h("button", { type: "button", onClick: () => set(value - step), disabled: value <= min }, "−"),
      input,
      h("button", { type: "button", onClick: () => set(value + step), disabled: value >= max }, "+"),
      ...(opts.quick ?? []).map(([text, v]) =>
        h("button", { type: "button", className: "small", onClick: () => set(v) }, text)
      )
    )
  );
}

function selectRow<T extends string | number>(
  label: string,
  options: Array<[T, string]>,
  value: T,
  onChange: (v: T) => void,
  hint?: string
): HTMLElement {
  const select = h(
    "select",
    {
      onChange: () => {
        const picked = options[select.selectedIndex];
        if (picked) onChange(picked[0]);
      }
    },
    ...options.map(([v, text]) => h("option", { selected: v === value }, text))
  );
  return h("div", { className: "row" }, labelEl(label, hint), select);
}

function toggleRow(label: string, checked: boolean, onChange: (v: boolean) => void, hint?: string): HTMLElement {
  const input = h("input", { type: "checkbox", checked, onChange: () => onChange(input.checked) });
  return h("label", { className: "row" }, labelEl(label, hint), h("span", { className: "switch" }, input, h("span")));
}

function buttons(...list: Child[]): HTMLElement {
  return h("div", { className: "buttons" }, ...list);
}

function btn(text: string, onClick: () => void, className = ""): HTMLButtonElement {
  return h("button", { type: "button", className, onClick }, text);
}

function stat(label: string, value: string): HTMLElement {
  return h("div", { className: "stat" }, h("b", {}, label), value);
}

let toastTimer = 0;
function toast(text: string, error = false): void {
  const el = document.getElementById("toast");
  if (!el) return;
  el.textContent = text;
  el.className = error ? "show error" : "show";
  window.clearTimeout(toastTimer);
  toastTimer = window.setTimeout(() => {
    el.className = "";
  }, 2600);
}

function formatDate(iso: string): string {
  const d = new Date(iso);
  return Number.isNaN(d.getTime())
    ? iso
    : d.toLocaleString("fr-FR", { dateStyle: "short", timeStyle: "medium" });
}

function formatBytes(n: number): string {
  return n < 1024 ? `${n} o` : `${(n / 1024).toFixed(1)} Ko`;
}

// ------------------------------------------------------- règles de cohérence

function maxHpOf(d: SaveData): number {
  return statsForLevel(d.player.level).maxHp + HOUSE_HP_BONUS[d.house.level];
}

/** Plage d'XP valide pour le niveau (le jeu gèle l'XP au cap). */
function xpRange(level: number): [number, number] {
  const min = xpForLevel(level);
  return level >= LEVEL_CAP ? [min, min] : [min, xpForLevel(level + 1) - 1];
}

function setLevel(level: number): void {
  data.player.level = level;
  data.player.xp = xpForLevel(level);
  data.player.hp = maxHpOf(data);
}

/** Le voyage démarré implique Le Bato débloqué, comme dans Game.talkToMarmotte. */
function syncVoyage(): void {
  const v = data.quests.voyage;
  if (v.stage === "none") v.step = 0;
  else if (v.stage === "done") v.step = 4;
  else if (v.step === 0) v.step = 1;
  if (v.stage !== "none") data.flags.boatUnlocked = true;
}

/**
 * Cohérence état/étape de « Cap sur la Normandie », comme Game.ts la lit.
 * La Normandie se débloque sur la carte du monde dès l'étape 2 (calculé au
 * chargement par Game.enterMap, rien à répliquer ici côté flags).
 */
function syncCapNormandie(): void {
  const cn = data.quests.capNormandie;
  if (cn.stage === "none") cn.step = 0;
  else if (cn.stage === "done") cn.step = 4;
  else if (cn.step === 0) cn.step = 1;
}

/**
 * Cohérence état/étape de « Cap sur le Luxembourg », comme Game.ts la lit.
 * Le Luxembourg apparaît sur la carte du monde une fois Dédé rencontré
 * (flags.talkedTo, pas une étape de cette quête — rien à répliquer ici).
 */
function syncCapLuxembourg(): void {
  const cl = data.quests.capLuxembourg;
  if (cl.stage === "none") cl.step = 0;
  else if (cl.stage === "done") cl.step = 5;
  else if (cl.step === 0) cl.step = 1;
}

/**
 * Cohérence état/étape de « Cap sur DLR », comme Game.ts la lit. DLR apparaît
 * sur la carte du monde dès que « Cap sur le Luxembourg » est à l'étape 5
 * (calculé au chargement par Game.enterMap) ; la carte nettoyée (étape 3 et
 * suivantes) a ses compteurs pleins, comme `sanitizeCapDlr`.
 */
function syncCapDlr(): void {
  const cd = data.quests.capDlr;
  if (cd.stage === "none") {
    cd.step = 0;
    cd.kehrbots = 0;
    cd.chariots = 0;
    return;
  }
  if (cd.stage === "done") cd.step = 5;
  else if (cd.step === 0) cd.step = 1;
  // Étape 2 avec compteurs pleins : la carte est nettoyée (étape 3), comme `sanitizeCapDlr`
  if (cd.step === 2 && cd.kehrbots >= DLR_KEHRBOTS && cd.chariots >= DLR_CHARIOTS) cd.step = 3;
  if (cd.step >= 3) {
    cd.kehrbots = DLR_KEHRBOTS;
    cd.chariots = DLR_CHARIOTS;
  }
}

/**
 * Cohérence état/étape de « Cap sur Audun-le-Tiche », comme `sanitizeCapAudun`
 * et Game.ts la lisent : la clé de la boîte aux lettres est dans le sac dès
 * l'étape 2, la lettre de l'hôtel dès l'étape 3 (Game.ts les redonne au
 * chargement). Port de Sóller apparaît sur la carte du monde à l'étape 3.
 */
function syncCapAudun(): void {
  const ca = data.quests.capAudun;
  if (ca.stage === "none") ca.step = 0;
  else if (ca.stage === "done") ca.step = 4;
  else if (ca.step === 0) ca.step = 1;
  if (ca.step >= 2) data.inventory.cle_boite_aux_lettres = 1;
  if (ca.step >= 3) data.inventory.lettre_hotel_soller = 1;
}

/** Cohérence état/étape de « Cap sur Majorque » (Bébé-Poulpette disparaît dès l'étape 4). */
function syncCapMajorque(): void {
  const cm = data.quests.capMajorque;
  if (cm.stage === "none") cm.step = 0;
  else if (cm.stage === "done") cm.step = 5;
  else if (cm.step === 0) cm.step = 1;
  // La paëlla ouvre l'Hôtel (Soller.ts::unlockHotel) : elle est dans le Sac dès l'étape 2.
  if (cm.stage === "done" || cm.step >= 2) data.inventory.paella_poulet = 1;
}

/**
 * Cohérence état/étape de « Cap sur la Moselle », comme `sanitizeCapMoselle` et
 * Game.ts la lisent : l'arrêt de bus et la destination de la carte du monde
 * n'existent qu'à l'étape 2 (calculé au chargement par Game.ts).
 */
function syncCapMoselle(): void {
  const cmo = data.quests.capMoselle;
  if (cmo.stage === "none") cmo.step = 0;
  else if (cmo.stage === "done") cmo.step = 2;
  else if (cmo.step === 0) cmo.step = 1;
  else if (cmo.step === 2) cmo.stage = "done";
}

/** Cohérence de la quête de la Boulangère, comme `sanitizeBoulangerie` : rendue = terminée (étape 2). */
function syncBoulangerie(): void {
  const q = data.quests.boulangerie;
  if (q.stage === "none") q.step = 0;
  else if (q.stage === "done") q.step = 2;
  else if (q.step === 0) q.step = 1;
  else if (q.step === 2) q.stage = "done";
}

/** Cohérence de la quête du Glacier, comme `sanitizeGlacier` : rendue = terminée, compteur plein. */
function syncGlacier(): void {
  const q = data.quests.glacier;
  if (q.stage === "none") {
    q.step = 0;
    q.touristes = 0;
    return;
  }
  if (q.stage === "done") q.step = 2;
  else if (q.step === 0) q.step = 1;
  else if (q.step === 2) q.stage = "done";
  if (q.step === 2) q.touristes = GLACIER_TOURISTES;
}

function addUnique(list: string[], ...keys: string[]): void {
  for (const k of keys) if (!list.includes(k)) list.push(k);
}

function teleport(t: Teleport): void {
  const p = t.point();
  data.currentMap = t.map;
  data.player.x = p.x;
  data.player.y = p.y;
  if (t.paella) data.inventory.paella_poulet = 1;
}

// ---------------------------------------------------------------- scénarios

interface Scenario {
  label: string;
  hint: string;
  build: () => SaveData;
}

/** Partie neuve qui garde les réglages son/vibration de l'utilisateur. */
function fresh(): SaveData {
  const d = newGameSave();
  d.settings = { ...data.settings };
  return d;
}

function tutorialDone(d: SaveData): void {
  d.quests.welcome = { stage: "done", kills: 3, shells: 3 };
  d.player.level = 3;
  d.player.xp = xpForLevel(3);
  addUnique(d.flags.talkedTo, "marmotte");
  addUnique(d.flags.seen, "map:guilis");
  d.inventory.beignet = 2;
  d.player.hp = maxHpOf(d);
}

function placeAt(d: SaveData, map: MapId, p: { x: number; y: number }): void {
  d.currentMap = map;
  d.player.x = p.x;
  d.player.y = p.y;
}

/**
 * Base commune aux scénarios « Cap sur le Luxembourg » : tout l'arc de
 * Normandie déjà bouclé (DST de math, terrine, Geoffrey, Dédé — donc le bus
 * débloqué), niveau 6. Chaque scénario ajoute ensuite sa propre étape.
 */
function luxembourgReady(d: SaveData): void {
  tutorialDone(d);
  d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
  d.quests.capNormandie = { stage: "active", step: 4 };
  d.player.level = 6;
  d.player.xp = xpForLevel(6);
  d.flags.boatUnlocked = true;
  d.inventory.dst_math = 1;
  d.inventory.terrine = 1;
  addUnique(d.flags.talkedTo, "chouette", "chouette_intro", "dede:bus_unlocked");
  addUnique(
    d.flags.seen,
    "boat:depart",
    "map:dodo",
    "map:maison",
    "home:first",
    "marmotte:photo_hint",
    "normandie:arrival"
  );
  d.player.hp = maxHpOf(d);
}

/**
 * Base commune aux scénarios « Cap sur DLR » : tout Luxembourg-Ville bouclé
 * (clé et veste, panneau des départs lu : « Cap sur le Luxembourg » à
 * l'étape 5, donc DLR débloquée sur la carte du monde), niveau 6.
 */
function dlrReady(d: SaveData): void {
  luxembourgReady(d);
  d.quests.capLuxembourg = { stage: "active", step: 5 };
  d.inventory.cle_appartement = 1;
  d.inventory.veste_choupisson = 1;
  addUnique(d.flags.seen, "luxembourg:arrival", "bus:depart", "luxembourg:dlr_hint", "map:luxembourg");
}

/**
 * Base commune aux scénarios Audun-le-Tiche / Port de Sóller : DLR bouclée
 * (« Cap sur DLR » terminée, donc Audun-le-Tiche débloquée sur la carte du monde).
 */
function audunReady(d: SaveData): void {
  dlrReady(d);
  d.quests.capDlr = { stage: "done", step: 5, kehrbots: DLR_KEHRBOTS, chariots: DLR_CHARIOTS };
  addUnique(d.flags.seen, "map:dlr", "dlr:arrival", "bus:depart");
  addUnique(d.flags.talkedTo, "christof:met", "christof:audun");
}

const SCENARIOS: Scenario[] = [
  {
    label: "🌱 Nouvelle partie",
    hint: "Comme une première ouverture du jeu (réglages conservés).",
    build: () => fresh()
  },
  {
    label: "🦫 Tutoriel prêt à rendre",
    hint: "Quête de Grosse Marmotte en cours, 3 Chats chatouillés : il n'y a plus qu'à lui parler.",
    build: () => {
      const d = fresh();
      d.quests.welcome = { stage: "active", kills: 3, shells: 3 };
      d.player.level = 2;
      d.player.xp = xpForLevel(2);
      d.player.hp = maxHpOf(d);
      addUnique(d.flags.talkedTo, "marmotte");
      addUnique(d.flags.seen, "map:guilis");
      placeAt(d, "guilis", guilis.respawn);
      return d;
    }
  },
  {
    label: "⛵ Voyage à lancer",
    hint: "Tutoriel terminé, niveau 3 : parler à Grosse Marmotte lance « Cap sur l'île du Dodo ».",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      placeAt(d, "guilis", guilis.respawn);
      return d;
    }
  },
  {
    label: "🦉 Arrivée sur l'île du Dodo",
    hint: "Voyage en cours, étape 2, au ponton du Dodo, chouette pas encore rencontrée.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.player.level = 4;
      d.player.xp = xpForLevel(4);
      d.player.hp = maxHpOf(d);
      d.quests.voyage = { stage: "active", step: 2, gloutonets: 0, cassonade: 0 };
      d.flags.boatUnlocked = true;
      addUnique(d.flags.seen, "boat:depart", "map:dodo");
      placeAt(d, "dodo", dodo.spawn);
      return d;
    }
  },
  {
    label: "🍬 Cassonade à rapporter",
    hint: "Chouette remerciée, 3 cassonades en poche, retour au ponton des Guilis.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.quests.voyage = { stage: "active", step: 4, gloutonets: 0, cassonade: 3 };
      d.inventory.cassonade = 3;
      d.inventory.beignet = 4;
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(d.flags.seen, "boat:depart", "map:dodo");
      placeAt(d, "guilis", { x: guilis.boatSpot.x, y: guilis.boatSpot.y - TILE });
      return d;
    }
  },
  {
    label: "🖼️ Photo à revoir",
    hint: "Cap sur l'île du Dodo terminée, indice de Grosse Marmotte déjà donné : taper la photo lance la quête.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(d.flags.seen, "boat:depart", "map:dodo", "map:maison", "home:first", "marmotte:photo_hint");
      placeAt(d, "maison", new HomeInterior(d.house.level).photo);
      return d;
    }
  },
  {
    label: "🌍 Cap sur la Normandie",
    hint: "Normandie débloquée sur la carte du monde, Poulpette au pied de l'appartement de chatChoux et Choupisson.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 2 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      const apartmentDoor = normandie.buildings.find((b) => b.door === "apartment")!;
      placeAt(d, "normandie", apartmentDoor.outsideSpawn);
      return d;
    }
  },
  {
    label: "🛋️ Dans l'appartement",
    hint: "Poulpette déjà dans le Premier appartement, juste devant la table (note pas encore lue).",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 2 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      // +TILE : la table est une tuile solide (Tile.TableWhite), se
      // téléporter pile dessus ferait renvoyer Poulpette au spawn (collides()).
      placeAt(d, "appartement", { x: apartment.table.x, y: apartment.table.y + TILE });
      return d;
    }
  },
  {
    label: "🚪 Hall d'entrée ESIGELEC",
    hint: "Poulpette dans le hall d'entrée d'ESIGELEC, près de Geoffrey (note déjà lue, pas encore rencontré).",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 3 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      placeAt(d, "esigelecHall", { x: esigelecHall.geoffreySpot.x, y: esigelecHall.geoffreySpot.y + TILE });
      return d;
    }
  },
  {
    label: "🧑‍🎓 Geoffrey déjà rencontré",
    hint: "Poulpette a déjà parlé à Geoffrey : chatChoux et Choupisson viennent de finir leurs études.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 4 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      placeAt(d, "esigelecHall", { x: esigelecHall.geoffreySpot.x, y: esigelecHall.geoffreySpot.y + TILE });
      return d;
    }
  },
  {
    label: "🏫 Devoir surveillé",
    hint: "Poulpette devant le bureau du prof, dans la salle de DST de math (DST pas encore récupéré).",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 3 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      // +TILE : le bureau est une tuile solide (Tile.TeacherDesk), se
      // téléporter pile dessus ferait renvoyer Poulpette au spawn (collides()).
      placeAt(d, "devoirSurveille", { x: devoirSurveille.deskPickup.x, y: devoirSurveille.deskPickup.y + TILE });
      return d;
    }
  },
  {
    label: "🥩 Devant la Boucherie (fermée)",
    hint: "Poulpette devant la porte de la Boucherie de Yoann, DST de math pas encore récupéré : la porte reste fermée.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 4 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      const boucherieDoor = normandie.buildings.find((b) => b.door === "boucherie")!;
      placeAt(d, "normandie", boucherieDoor.outsideSpawn);
      return d;
    }
  },
  {
    label: "🥩 Dans la Boucherie de Yoann",
    hint: "DST de math en poche, porte débloquée : Poulpette devant l'étale, terrine pas encore reçue.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 4 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      d.inventory.dst_math = 1;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      placeAt(d, "boucherie", boucherie.counterFront);
      return d;
    }
  },
  {
    label: "🥩 Terrine déjà reçue",
    hint: "Poulpette a déjà parlé à Yoann : la terrine est dans le Sac, il a maintenant des clients.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 4 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      d.inventory.dst_math = 1;
      d.inventory.terrine = 1;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      placeAt(d, "boucherie", boucherie.counterFront);
      return d;
    }
  },
  {
    label: "🍽️ Devant le Rotomagus (fermé)",
    hint: "Poulpette devant la porte du Rotomagus, terrine pas encore reçue : la porte reste fermée.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 4 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      d.inventory.dst_math = 1;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      const rotomagusDoor = normandie.buildings.find((b) => b.door === "rotomagus")!;
      placeAt(d, "normandie", rotomagusDoor.outsideSpawn);
      return d;
    }
  },
  {
    label: "🍽️ Dans le Rotomagus",
    hint: "Terrine en poche, porte débloquée : Poulpette à l'intérieur (serveur pas encore posé, WIP).",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      d.quests.capNormandie = { stage: "active", step: 4 };
      d.player.level = 5;
      d.player.xp = xpForLevel(5);
      d.player.hp = maxHpOf(d);
      d.flags.boatUnlocked = true;
      d.inventory.dst_math = 1;
      d.inventory.terrine = 1;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(
        d.flags.seen,
        "boat:depart",
        "map:dodo",
        "map:maison",
        "home:first",
        "marmotte:photo_hint",
        "normandie:arrival"
      );
      placeAt(d, "rotomagus", rotomagus.spawn);
      return d;
    }
  },
  {
    label: "🚌 Bus débloqué (Normandie)",
    hint: "Dédé rencontré, bus apparu près du Rotomagus : Luxembourg-Ville débloqué sur la carte du monde.",
    build: () => {
      const d = fresh();
      luxembourgReady(d);
      placeAt(d, "normandie", { x: 48 * TILE + 16, y: 25 * TILE });
      return d;
    }
  },
  {
    label: "🏙️ Arrivée à Luxembourg-Ville",
    hint: "Bus pris, étape 1 : Poulpette à la Gare centrale, dialogue d'arrivée pas encore vu.",
    build: () => {
      const d = fresh();
      luxembourgReady(d);
      d.quests.capLuxembourg = { stage: "active", step: 1 };
      placeAt(d, "luxembourg", luxembourg.spawn);
      return d;
    }
  },
  {
    label: "🔑 Clé trouvée (Clausen)",
    hint: "Étape 2 : la clé de l'appartement miteux est dans le sac, la porte est débloquée.",
    build: () => {
      const d = fresh();
      luxembourgReady(d);
      d.quests.capLuxembourg = { stage: "active", step: 2 };
      d.inventory.cle_appartement = 1;
      d.inventory.veste_choupisson = 1;
      addUnique(d.flags.seen, "luxembourg:arrival");
      placeAt(d, "clausenBar", clausenBar.counterFront);
      return d;
    }
  },
  {
    label: "📝 Note lue (Appartement miteux)",
    hint: "Étape 3 : la note « Stage terminé ! » est lue, Petit-Choupisson devrait apparaître à Belval.",
    build: () => {
      const d = fresh();
      luxembourgReady(d);
      d.quests.capLuxembourg = { stage: "active", step: 3 };
      d.inventory.cle_appartement = 1;
      d.inventory.veste_choupisson = 1;
      addUnique(d.flags.seen, "luxembourg:arrival");
      placeAt(d, "luxembourg", { x: luxembourg.belvalSpot.x, y: luxembourg.belvalSpot.y + TILE });
      return d;
    }
  },
  {
    label: "🦔 Choix DLR ouvert",
    hint: "Étape 5 : Petit-Choupisson rencontré, panneau des départs déjà vu — Luxembourg entièrement bouclé.",
    build: () => {
      const d = fresh();
      luxembourgReady(d);
      d.quests.capLuxembourg = { stage: "active", step: 5 };
      d.inventory.cle_appartement = 1;
      d.inventory.veste_choupisson = 1;
      addUnique(d.flags.seen, "luxembourg:arrival", "bus:depart", "luxembourg:dlr_hint");
      placeAt(d, "luxembourg", luxembourg.spawn);
      return d;
    }
  },
  {
    label: "🏭 Arrivée à DLR",
    hint: "« Cap sur DLR » étape 1, Poulpette à l'arrêt de bus, dialogue d'arrivée déjà vu.",
    build: () => {
      const d = fresh();
      dlrReady(d);
      d.quests.capDlr = { stage: "active", step: 1, kehrbots: 0, chariots: 0 };
      addUnique(d.flags.seen, "map:dlr", "dlr:arrival");
      placeAt(d, "dlr", dlr.spawn);
      return d;
    }
  },
  {
    label: "🔑 Clé de l'AirBnb en poche",
    hint: "DLR, clé de la table de pique-nique dans le sac (porte de l'AirBnb humide débloquée), devant l'AirBnb.",
    build: () => {
      const d = fresh();
      dlrReady(d);
      d.quests.capDlr = { stage: "active", step: 1, kehrbots: 0, chariots: 0 };
      d.inventory.cle_airbnb = 1;
      addUnique(d.flags.seen, "map:dlr", "dlr:arrival");
      placeAt(d, "dlr", dlr.buildings.find((b) => b.door === "airbnb")!.outsideSpawn);
      return d;
    }
  },
  {
    label: "🤖 Christof rencontré (2 Kehrbots, 1 Chariot)",
    hint: "« Cap sur DLR » étape 2 : compteurs à 2/4 et 1/2, dans le labo près de Christof.",
    build: () => {
      const d = fresh();
      dlrReady(d);
      d.quests.capDlr = { stage: "active", step: 2, kehrbots: 2, chariots: 1 };
      addUnique(d.flags.seen, "map:dlr", "dlr:arrival");
      addUnique(d.flags.talkedTo, "christof:met");
      placeAt(d, "laboMecatronique", { x: laboMecatronique.christofSpot.x + TILE, y: laboMecatronique.christofSpot.y });
      return d;
    }
  },
  {
    label: "🧹 DLR nettoyée",
    hint: "Étape 3 : 4 Kehrbots et 2 Chariots fous chatouillés, DLR sans monstres. Il ne reste qu'à parler à Christof.",
    build: () => {
      const d = fresh();
      dlrReady(d);
      d.quests.capDlr = { stage: "active", step: 3, kehrbots: DLR_KEHRBOTS, chariots: DLR_CHARIOTS };
      addUnique(d.flags.seen, "map:dlr", "dlr:arrival");
      addUnique(d.flags.talkedTo, "christof:met");
      placeAt(d, "laboMecatronique", { x: laboMecatronique.christofSpot.x + TILE, y: laboMecatronique.christofSpot.y });
      return d;
    }
  },
  {
    label: "🚍 Direction Audun-le-Tiche",
    hint: "Étape 4 : Christof a révélé Audun-le-Tiche, Poulpette à l'arrêt de bus de DLR (le bus annonce que la ligne n'est pas ouverte).",
    build: () => {
      const d = fresh();
      dlrReady(d);
      d.quests.capDlr = { stage: "active", step: 4, kehrbots: DLR_KEHRBOTS, chariots: DLR_CHARIOTS };
      addUnique(d.flags.seen, "map:dlr", "dlr:arrival", "bus:depart");
      addUnique(d.flags.talkedTo, "christof:met", "christof:audun");
      placeAt(d, "dlr", { x: dlr.busSpot.x, y: dlr.busSpot.y - 2 * TILE });
      return d;
    }
  },
  {
    label: "🌧️ Arrivée à Audun-le-Tiche",
    hint: "« Cap sur Audun-le-Tiche » étape 1, Poulpette à l'arrêt de bus, message d'arrivée déjà vu.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "active", step: 1 };
      addUnique(d.flags.seen, "map:audun", "audun_arrivee");
      placeAt(d, "audun", audun.spawn);
      return d;
    }
  },
  {
    label: "🔑 Clé de la boîte aux lettres",
    hint: "Étape 2 : Propriétaire rencontré, clé de la boîte aux lettres en poche, devant la boîte.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "active", step: 2 };
      d.inventory.cle_boite_aux_lettres = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee");
      addUnique(d.flags.talkedTo, "proprietaire");
      placeAt(d, "hallImmeuble", { x: hallImmeuble.mailboxes.x, y: hallImmeuble.mailboxes.y - TILE });
      return d;
    }
  },
  {
    label: "✉️ Lettre lue, direction Majorque",
    hint: "Étape 3 : lettre de l'hôtel dans le sac, Port de Sóller débloqué, Poulpette à l'arrêt de bus d'Audun.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "active", step: 3 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee");
      addUnique(d.flags.talkedTo, "proprietaire");
      placeAt(d, "audun", { x: audun.busSpot.x, y: audun.busSpot.y - 2 * TILE });
      return d;
    }
  },
  {
    label: "🏖️ À Port de Sóller",
    hint: "« Cap sur Audun-le-Tiche » terminée, « Cap sur Majorque » étape 1, Poulpette à l'arrêt de bus de Sóller.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "active", step: 1 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee");
      addUnique(d.flags.talkedTo, "proprietaire");
      placeAt(d, "soller", soller.spawn);
      return d;
    }
  },
  {
    label: "🛏️ Devant Bébé-Poulpette",
    hint: "« Cap sur Majorque » étape 3 : dans la chambre 44, Bébé-Poulpette est là.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "active", step: 3 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      d.inventory.paella_poulet = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee");
      addUnique(d.flags.talkedTo, "proprietaire");
      placeAt(d, "chambre44", chambre44.spawn);
      return d;
    }
  },
  {
    label: "🌿 Arrivée en Moselle",
    hint: "« Cap sur Majorque » terminée, « Cap sur la Moselle » étape 1 : sur le chemin de l'ouest, la maison à l'est, pas encore d'arrêt de bus.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "done", step: 5 };
      d.quests.capMoselle = { stage: "active", step: 1 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      d.inventory.paella_poulet = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee", "map:moselle");
      addUnique(d.flags.talkedTo, "proprietaire", "bebe_poulpette");
      placeAt(d, "moselle", moselle.spawn);
      return d;
    }
  },
  {
    label: "🛋️ Devant chatChoux et Choupisson",
    hint: "« Cap sur la Moselle » étape 1, dans le salon : un tap sur l'un des deux lance la scène finale puis l'écran « Fin ».",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "done", step: 5 };
      d.quests.capMoselle = { stage: "active", step: 1 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      d.inventory.paella_poulet = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee", "map:moselle");
      addUnique(d.flags.talkedTo, "proprietaire", "bebe_poulpette");
      placeAt(d, "salonMoselle", { x: salonMoselle.chatchouxSpot.x + TILE / 2, y: salonMoselle.chatchouxSpot.y + TILE });
      return d;
    }
  },
  {
    label: "🎬 Fin vue",
    hint: "« Cap sur la Moselle » terminée (étape 2) : l'arrêt de bus est posé, la Moselle est sur la carte du monde, répliques de boucle. Poulpette est dans le salon.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "done", step: 5 };
      d.quests.capMoselle = { stage: "done", step: 2 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      d.inventory.paella_poulet = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee", "map:moselle");
      addUnique(d.flags.talkedTo, "proprietaire", "bebe_poulpette");
      placeAt(d, "salonMoselle", salonMoselle.spawn);
      return d;
    }
  },
  {
    label: "🏠 Maison : objets à installer",
    hint: "Fin vue, dans le salon, les six objets légendaires dans le Sac : silhouettes + « ? » (salon, chambre du couple, bureau, jardin) à toucher.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "done", step: 5 };
      d.quests.capMoselle = { stage: "done", step: 2 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      for (const id of MAISON_OBJET_IDS) d.inventory[id] = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee", "map:moselle");
      addUnique(d.flags.talkedTo, "proprietaire", "bebe_poulpette");
      placeAt(d, "salonMoselle", salonMoselle.spawn);
      return d;
    }
  },
  {
    label: "🏠 Maison : objets déjà posés",
    hint: "Fin vue, dans le salon, les six objets déjà installés (absents du Sac) : à toucher pour entendre leur réplique.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "done", step: 5 };
      d.quests.capMoselle = { stage: "done", step: 2 };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      for (const id of MAISON_OBJET_IDS) delete d.inventory[id];
      d.maisonObjets = [...MAISON_OBJET_IDS];
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee", "map:moselle");
      addUnique(d.flags.talkedTo, "proprietaire", "bebe_poulpette");
      placeAt(d, "salonMoselle", salonMoselle.spawn);
      return d;
    }
  },
  {
    label: "🥧 Boulangerie : 3 mirabelles à rendre",
    hint: "Quête facultative de la Boulangère acceptée, 3 mirabelles dans le Sac, devant son comptoir (« O PÉTRIN D'AUDUN »). Un tap la rend : Tarte aux mirabelles.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.boulangerie = { stage: "active", step: 1 };
      d.inventory.mirabelle = BOULANGERIE_MIRABELLES;
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:boulangerieAudun");
      addUnique(d.flags.talkedTo, "proprietaire");
      placeAt(d, "boulangerieAudun", { x: boulangerie.boulangereSpot.x, y: boulangerie.boulangereSpot.y + 2 * TILE });
      return d;
    }
  },
  {
    label: "🍨 Glacier : terrasse libérée",
    hint: "Quête facultative du Glacier acceptée, 2 Touristes déjà chassés, devant le stand « Gelats Sóller ». Un tap la rend : Glace à l'orange.",
    build: () => {
      const d = fresh();
      audunReady(d);
      d.quests.capAudun = { stage: "done", step: 4 };
      d.quests.capMajorque = { stage: "active", step: 2 };
      d.quests.glacier = { stage: "active", step: 1, touristes: GLACIER_TOURISTES };
      d.inventory.cle_boite_aux_lettres = 1;
      d.inventory.lettre_hotel_soller = 1;
      d.inventory.paella_poulet = 1;
      addUnique(d.flags.seen, "map:audun", "audun_arrivee", "map:soller", "soller_arrivee");
      addUnique(d.flags.talkedTo, "proprietaire");
      placeAt(d, "soller", { x: soller.stand.x, y: soller.stand.bottom + 0.6 * TILE });
      return d;
    }
  },
  {
    label: "🏁 Fin de l'Alpha",
    hint: "Les deux quêtes terminées, niveau max, sac plein.",
    build: () => {
      const d = fresh();
      tutorialDone(d);
      d.player.level = LEVEL_CAP;
      d.player.xp = xpForLevel(LEVEL_CAP);
      d.quests.voyage = { stage: "done", step: 4, gloutonets: 0, cassonade: 3 };
      for (const id of Object.keys(ITEMS) as ItemId[]) d.inventory[id] = stackCapOf(id);
      d.flags.boatUnlocked = true;
      d.flags.seenSkillToast = true;
      addUnique(d.flags.talkedTo, "chouette", "chouette_intro");
      addUnique(d.flags.seen, "boat:depart", "map:dodo", "map:maison", "home:first");
      d.player.hp = maxHpOf(d);
      placeAt(d, "guilis", guilis.respawn);
      return d;
    }
  }
];

// ---------------------------------------------------------------- sections

function infoCard(): HTMLElement {
  const raw = readStorage(SAVE_STORAGE_KEY);
  return card(
    "info",
    "ℹ️ Build et sauvegarde",
    h(
      "div",
      { className: "stats" },
      stat("Jeu", GAME_VERSION),
      stat("Commit", __GIT_COMMIT__),
      stat("Build", formatDate(__BUILD_TIME__)),
      stat("Format de sauvegarde", `v${SAVE_VERSION}`),
      stat("Sauvegarde", hasSave ? `oui (${formatBytes(raw?.length ?? 0)})` : "aucune"),
      stat("Enregistrée le", hasSave ? formatDate(data.savedAt) : "—")
    ),
    unreadableRaw
      ? h(
          "div",
          { className: "warn" },
          "⚠️ Une sauvegarde est présente mais le jeu ne peut pas la lire (corrompue ou d'une version inconnue). " +
            "Le jeu repartira de zéro. Son contenu est dans « Sauvegarde brute »."
        )
      : null,
    !hasSave && !unreadableRaw
      ? h("div", { className: "note" }, "Pas de sauvegarde : les champs montrent une partie neuve. « Sauver » la crée.")
      : null
  );
}

function scenariosCard(): HTMLElement {
  return card(
    "scenarios",
    "🎬 Scénarios de test",
    h("div", { className: "note" }, "Remplace toute la partie par un état prêt à tester. Rien n'est écrit avant « Sauver »."),
    ...SCENARIOS.map((s) =>
      h(
        "div",
        { className: "row" },
        labelEl(s.label, s.hint),
        btn("Charger", () => {
          data = s.build();
          toast(`Scénario « ${s.label} » chargé — pense à sauver`);
          markDirty();
        })
      )
    )
  );
}

function poulpetteCard(): HTMLElement {
  const p = data.player;
  const s = statsForLevel(p.level);
  const maxHp = maxHpOf(data);
  const [xpMin, xpMax] = xpRange(p.level);
  return card(
    "poulpette",
    "🐙 Poulpette",
    numberRow("Niveau", p.level, 1, LEVEL_CAP, (v) => {
      setLevel(v);
      markDirty();
    }, { quick: [["Max", LEVEL_CAP]], hint: `Propulsion au niveau ${SKILL_UNLOCK_LEVEL}` }),
    numberRow("XP", p.xp, xpMin, xpMax, (v) => {
      p.xp = v;
      markDirty();
    }, {
      hint: p.level >= LEVEL_CAP ? "Gelée au niveau max" : `Niveau suivant à ${xpMax + 1} XP`,
      step: 1,
      quick: p.level >= LEVEL_CAP ? [] : [["Presque", xpMax]]
    }),
    numberRow("PV", p.hp, 1, maxHp, (v) => {
      p.hp = v;
      markDirty();
    }, { quick: [["1", 1], ["Pleins", maxHp]] }),
    h(
      "div",
      { className: "stats" },
      stat("PV max", `${maxHp} ♥`),
      stat("Force", String(s.force)),
      stat("Vitesse", String(s.speed)),
      stat("Propulsion", p.level >= SKILL_UNLOCK_LEVEL ? "débloquée" : "verrouillée")
    ),
    toggleRow("Astuce Propulsion déjà vue", data.flags.seenSkillToast, (v) => {
      data.flags.seenSkillToast = v;
      markDirty();
    }, "Décocher pour revoir le message au prochain niveau")
  );
}

/** Plafond d'un objet dans le Sac : 1 pour un objet unique (`ItemDef.unique`), STACK_MAX sinon (voir `items.ts::addItem`). */
function stackCapOf(id: ItemId): number {
  return ITEMS[id].unique ? 1 : STACK_MAX;
}

function bagCard(): HTMLElement {
  const ids = Object.keys(ITEMS) as ItemId[];
  return card(
    "sac",
    "🎒 Sac",
    ...ids.map((id) => {
      const cap = stackCapOf(id);
      return numberRow(ITEMS[id].name, data.inventory[id] ?? 0, 0, cap, (v) => {
        if (v > 0) data.inventory[id] = v;
        else delete data.inventory[id];
        markDirty();
      }, { quick: cap === 1 ? [["0", 0], ["1", 1]] : [["0", 0], ["10", 10], ["99", cap]] });
    }),
    buttons(
      btn("Tout à 99", () => {
        for (const id of ids) data.inventory[id] = stackCapOf(id);
        markDirty();
      }),
      btn("Vider le sac", () => {
        data.inventory = {};
        markDirty();
      })
    )
  );
}

function questsCard(): HTMLElement {
  const w = data.quests.welcome;
  const v = data.quests.voyage;
  const cn = data.quests.capNormandie;
  const cl = data.quests.capLuxembourg;
  const cd = data.quests.capDlr;
  const ca = data.quests.capAudun;
  const cm = data.quests.capMajorque;
  const cmo = data.quests.capMoselle;
  const qb = data.quests.boulangerie;
  const qg = data.quests.glacier;
  const stages = Object.entries(STAGE_NAMES) as Array<[QuestStage, string]>;
  return card(
    "quetes",
    "📜 Quêtes",
    h("div", { className: "label" }, h("b", {}, "Bienvenue chez les Guilis")),
    selectRow("État", stages, w.stage, (s) => {
      w.stage = s;
      if (s !== "none") addUnique(data.flags.talkedTo, "marmotte");
      markDirty();
    }),
    numberRow("Chats chatouillés", w.kills, 0, 3, (n) => {
      w.kills = n;
      markDirty();
    }),
    buttons(
      btn("Prête à rendre", () => {
        data.quests.welcome = { stage: "active", kills: 3, shells: 3 };
        addUnique(data.flags.talkedTo, "marmotte");
        markDirty();
      }),
      btn("Terminer", () => {
        data.quests.welcome = { stage: "done", kills: 3, shells: 3 };
        addUnique(data.flags.talkedTo, "marmotte");
        markDirty();
      })
    ),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Cap sur l'île du Dodo")),
    selectRow("État", stages, v.stage, (s) => {
      v.stage = s;
      syncVoyage();
      markDirty();
    }, "Démarrer le voyage débloque Le Bato"),
    selectRow("Étape", VOYAGE_STEPS, v.step, (n) => {
      v.step = n;
      if (n > 0 && v.stage === "none") v.stage = "active";
      syncVoyage();
      markDirty();
    }),
    numberRow("Cassonade (quête)", v.cassonade, 0, 3, (n) => {
      v.cassonade = n;
      markDirty();
    }, { hint: "Il en faut aussi 3 dans le Sac pour rendre la quête" }),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Cap sur la Normandie")),
    selectRow("État", stages, cn.stage, (s) => {
      cn.stage = s;
      syncCapNormandie();
      markDirty();
    }, "Nécessite « Cap sur l'île du Dodo » terminée pour apparaître en jeu"),
    selectRow("Étape", CAP_NORMANDIE_STEPS, cn.step, (n) => {
      cn.step = n as 0 | 1 | 2 | 3 | 4;
      if (n > 0 && cn.stage === "none") cn.stage = "active";
      syncCapNormandie();
      markDirty();
    }),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Cap sur le Luxembourg")),
    selectRow("État", stages, cl.stage, (s) => {
      cl.stage = s;
      syncCapLuxembourg();
      markDirty();
    }, "Nécessite d'avoir rencontré Dédé (bus débloqué) pour apparaître en jeu"),
    selectRow("Étape", CAP_LUXEMBOURG_STEPS, cl.step, (n) => {
      cl.step = n as 0 | 1 | 2 | 3 | 4 | 5;
      if (n > 0 && cl.stage === "none") cl.stage = "active";
      syncCapLuxembourg();
      markDirty();
    }, "L'étape 5 fait apparaître DLR sur la carte du monde (depuis Luxembourg-Ville)"),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Cap sur DLR")),
    selectRow("État", stages, cd.stage, (s) => {
      cd.stage = s;
      syncCapDlr();
      markDirty();
    }, "Se lance toute seule à l'arrivée à DLR (bus depuis Luxembourg-Ville)"),
    selectRow("Étape", CAP_DLR_STEPS, cd.step, (n) => {
      cd.step = n as 0 | 1 | 2 | 3 | 4 | 5;
      if (n > 0 && cd.stage === "none") cd.stage = "active";
      syncCapDlr();
      markDirty();
    }),
    numberRow("Kehrbots chatouillés", cd.kehrbots, 0, DLR_KEHRBOTS, (n) => {
      cd.kehrbots = n;
      markDirty();
    }, { hint: "Compteur de quête, de 0 à 4 (rempli d'office à l'étape 3)" }),
    numberRow("Chariots fous chatouillés", cd.chariots, 0, DLR_CHARIOTS, (n) => {
      cd.chariots = n;
      markDirty();
    }, { hint: "Compteur de quête, de 0 à 2 (rempli d'office à l'étape 3)" }),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Cap sur Audun-le-Tiche")),
    selectRow("État", stages, ca.stage, (s) => {
      ca.stage = s;
      syncCapAudun();
      markDirty();
    }, "Se lance toute seule à l'arrivée à Audun-le-Tiche (bus depuis DLR)"),
    selectRow("Étape", CAP_AUDUN_STEPS, ca.step, (n) => {
      ca.step = n as 0 | 1 | 2 | 3 | 4;
      if (n > 0 && ca.stage === "none") ca.stage = "active";
      syncCapAudun();
      markDirty();
    }, "L'étape 2 donne la clé de la boîte aux lettres, l'étape 3 la lettre et débloque Port de Sóller"),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Cap sur Majorque")),
    selectRow("État", stages, cm.stage, (s) => {
      cm.stage = s;
      syncCapMajorque();
      markDirty();
    }, "Se lance toute seule à l'arrivée au Port de Sóller (bus depuis Audun-le-Tiche)"),
    selectRow("Étape", CAP_MAJORQUE_STEPS, cm.step, (n) => {
      cm.step = n as 0 | 1 | 2 | 3 | 4 | 5;
      if (n > 0 && cm.stage === "none") cm.stage = "active";
      syncCapMajorque();
      markDirty();
    }, "Bébé-Poulpette disparaît de la chambre 44 dès l'étape 4 ; à l'étape 5, Petit-Choupisson quitte Belval"),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Cap sur la Moselle")),
    selectRow("État", stages, cmo.stage, (s) => {
      cmo.stage = s;
      syncCapMoselle();
      markDirty();
    }, "Se lance toute seule au fondu de Bébé-Poulpette (chambre 44) ; terminée = fin vue"),
    selectRow("Étape", CAP_MOSELLE_STEPS, cmo.step, (n) => {
      cmo.step = n as 0 | 1 | 2;
      if (n > 0 && cmo.stage === "none") cmo.stage = "active";
      syncCapMoselle();
      markDirty();
    }, "L'étape 2 pose l'arrêt de bus de la Moselle et le rend joignable depuis la carte du monde"),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Boulangère — O PÉTRIN D'AUDUN (facultatif)")),
    selectRow("État", stages, qb.stage, (s) => {
      qb.stage = s;
      syncBoulangerie();
      markDirty();
    }, "Démarre en parlant à la Boulangère (Audun-le-Tiche) ; les Guêpes de mirabelle lâchent les mirabelles"),
    selectRow("Étape", BOULANGERIE_STEPS, qb.step, (n) => {
      qb.step = n as 0 | 1 | 2;
      if (n > 0 && qb.stage === "none") qb.stage = "active";
      syncBoulangerie();
      markDirty();
    }, `L'étape 1 attend ${BOULANGERIE_MIRABELLES} mirabelles dans le Sac (objet « Mirabelle »)`),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Glacier — Gelats Sóller (facultatif)")),
    selectRow("État", stages, qg.stage, (s) => {
      qg.stage = s;
      syncGlacier();
      markDirty();
    }, "Démarre en parlant au Glacier (stand de glace, Port de Sóller)"),
    selectRow("Étape", GLACIER_STEPS, qg.step, (n) => {
      qg.step = n as 0 | 1 | 2;
      if (n > 0 && qg.stage === "none") qg.stage = "active";
      syncGlacier();
      markDirty();
    }),
    numberRow("Touristes chassés", qg.touristes, 0, GLACIER_TOURISTES, (n) => {
      qg.touristes = n;
      markDirty();
    }, { hint: `Compteur de quête, de 0 à ${GLACIER_TOURISTES} (compté seulement une fois la quête acceptée)` }),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Objets posés dans la maison de la Moselle")),
    ...MAISON_OBJET_IDS.map((id) =>
      toggleRow(ITEMS[id].name, data.maisonObjets.includes(id), (on) => {
        // Posé = hors du Sac ; retiré = de nouveau dans le Sac (jamais aux deux endroits).
        data.maisonObjets = data.maisonObjets.filter((k) => k !== id);
        if (on) {
          data.maisonObjets.push(id);
          delete data.inventory[id];
        } else {
          data.inventory[id] = 1;
        }
        markDirty();
      }, "Posé : visible dans la pièce, absent du Sac. Retiré : l'objet retourne dans le Sac")
    ),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Déjà rencontrés")),
    ...TALKED_TO.map(([key, label]) =>
      toggleRow(label, data.flags.talkedTo.includes(key), (on) => {
        data.flags.talkedTo = on
          ? [...data.flags.talkedTo.filter((k) => k !== key), key]
          : data.flags.talkedTo.filter((k) => k !== key);
        markDirty();
      })
    )
  );
}

function worldCard(): HTMLElement {
  const p = data.player;
  const mapOptions = Object.entries(MAP_NAMES) as Array<[MapId, string]>;
  const taken = Object.keys(data.nodesTaken).length;
  const killed = Object.keys(data.spawnsKilled).length;
  return card(
    "monde",
    "🗺️ Monde et position",
    selectRow("Carte", mapOptions, data.currentMap, (m) => {
      const t = TELEPORTS.find((tp) => tp.map === m);
      if (t) teleport(t);
      markDirty();
    }, "Place Poulpette au point d'arrivée de la carte"),
    h("div", { className: "label", style: "margin-top:6px" }, "Téléportation rapide"),
    buttons(
      ...TELEPORTS.map((t) =>
        btn(t.label, () => {
          teleport(t);
          toast(`→ ${t.label}`);
          markDirty();
        }, "small")
      )
    ),
    data.currentMap === "normandie"
      ? h("div", { className: "note" }, "La Normandie n'a encore aucune sortie en jeu : reviens ici pour en repartir.")
      : null,
    numberRow("Position X (tuiles)", Math.round((p.x / TILE) * 2) / 2, 0, 200, (v) => {
      p.x = v * TILE;
      markDirty();
    }, { step: 0.5 }),
    numberRow("Position Y (tuiles)", Math.round((p.y / TILE) * 2) / 2, 0, 200, (v) => {
      p.y = v * TILE;
      markDirty();
    }, { step: 0.5, hint: "Une position dans un mur renvoie au point d'arrivée" }),
    toggleRow("Le Bato débloqué", data.flags.boatUnlocked, (on) => {
      data.flags.boatUnlocked = on;
      markDirty();
    }, "Ouvre la carte du monde depuis le ponton"),
    selectRow(
      "Niveau de la maison",
      Array.from({ length: HOUSE_MAX_LEVEL }, (_, i) => [i + 1, `Niveau ${i + 1}`] as [number, string]),
      data.house.level,
      (n) => {
        data.house.level = n;
        data.player.hp = Math.min(data.player.hp, maxHpOf(data));
        markDirty();
      },
      "Amélioration désactivée en jeu ; la carte peinte ne couvre que le niveau 1"
    ),
    h(
      "div",
      { className: "row" },
      labelEl(`Ressources ramassées : ${taken}`, "Huîtres et cassonade ne repoussent jamais"),
      btn("Faire repousser", () => {
        data.nodesTaken = {};
        markDirty();
      }, "small")
    ),
    h(
      "div",
      { className: "row" },
      labelEl(`Monstres tués en attente : ${killed}`, "Ceux des Guilis ne reviennent jamais d'eux-mêmes"),
      btn("Faire réapparaître", () => {
        data.spawnsKilled = {};
        markDirty();
      }, "small")
    ),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Messages à usage unique déjà vus")),
    ...SEEN_KEYS.map(([key, label]) =>
      toggleRow(label, data.flags.seen.includes(key), (on) => {
        data.flags.seen = on ? [...data.flags.seen.filter((k) => k !== key), key] : data.flags.seen.filter((k) => k !== key);
        markDirty();
      })
    ),
    buttons(
      btn("Tout revoir", () => {
        data.flags.seen = [];
        markDirty();
      }, "small")
    )
  );
}

function settingsCard(): HTMLElement {
  return card(
    "reglages",
    "🔊 Réglages du joueur",
    toggleRow("Sons", data.settings.sound, (on) => {
      data.settings.sound = on;
      markDirty();
    }),
    toggleRow("Vibrations", data.settings.vibration, (on) => {
      data.settings.vibration = on;
      markDirty();
    })
  );
}

function setFlag<K extends keyof DebugFlags>(key: K, value: DebugFlags[K]): void {
  flags = { ...flags, [key]: value };
  saveDebugFlags(flags);
  toast("Triche enregistrée");
  render();
}

function cheatsCard(): HTMLElement {
  return card(
    "triches",
    "🧪 Triches en jeu",
    h(
      "div",
      { className: "note" },
      "Enregistrées tout de suite, actives au retour dans le jeu. Tant qu'une triche de gameplay est active, le jeu affiche « 🛠 triches actives » en bas à gauche."
    ),
    toggleRow("Invincible", flags.god, (v) => setFlag("god", v), "Aucun dégât, ni monstre ni bulle"),
    toggleRow("Un coup, un KO", flags.oneHit, (v) => setFlag("oneHit", v)),
    toggleRow("Traverser les murs", flags.noclip, (v) => setFlag("noclip", v), "Eau, rochers, maisons… sans quitter la carte"),
    toggleRow("Monstres figés", flags.freezeMonsters, (v) => setFlag("freezeMonsters", v)),
    toggleRow("Propulsion sans recharge", flags.noDashCooldown, (v) => setFlag("noDashCooldown", v), `Il faut quand même le niveau ${SKILL_UNLOCK_LEVEL}`),
    selectRow(
      "Vitesse de marche",
      SPEEDS.map((s) => [s, `× ${String(s).replace(".", ",")}`] as [number, string]),
      SPEEDS.includes(flags.speed) ? flags.speed : 1,
      (v) => setFlag("speed", v)
    ),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Affichage")),
    toggleRow("Hitbox et collisions", flags.hitboxes, (v) => setFlag("hitboxes", v), "Rouge : solide · jaune : portail · orange : monstres et leur détection · vert : ressources"),
    toggleRow("Infos à l'écran", flags.overlay, (v) => setFlag("overlay", v), "FPS, carte, tuile, position, monstres, densité d'écran"),
    selectRow(
      "Écran titre",
      [["auto", "Auto (caché si navigateur automatisé)"], ["force", "Toujours affiché"], ["skip", "Jamais affiché"]] as Array<[TitreMode, string]>,
      flags.titre,
      (v) => setFlag("titre", v),
      "L'adresse ?titre l'affiche aussi, même sous automatisation"
    ),
    buttons(
      btn("Tout désactiver", () => {
        flags = { ...DEBUG_DEFAULTS };
        clearDebugFlags();
        toast("Triches désactivées");
        render();
      })
    )
  );
}

function soundsCard(): HTMLElement {
  return card(
    "sons",
    "🎵 Sons et vibrations",
    h("div", { className: "note" }, "Joue chaque bip du jeu, vibration comprise quand elle existe."),
    buttons(
      ...SOUNDS.map((id) =>
        btn(id, () => {
          audio.unlock();
          audio.play(id);
        }, "small")
      )
    ),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, "Musique")),
    h("div", { className: "note" }, "Un thème par carte, synthétisé. Changer de thème se fait en fondu enchaîné."),
    buttons(
      ...MUSIC_THEMES.map(([id, label]) =>
        btn(label, () => {
          audio.unlock();
          audio.setSleeping(false);
          musicTheme = id;
          audio.setScene({ theme: id, interior: musicInterior });
        }, "small")
      ),
      btn("■ Silence", () => {
        musicTheme = null;
        audio.setScene({ theme: null, interior: false });
      }, "small")
    ),
    buttons(
      btn("🏠 Intérieur on/off", () => {
        musicInterior = !musicInterior;
        audio.unlock();
        audio.setScene({ theme: musicTheme, interior: musicInterior });
        toast(musicInterior ? "Version intérieur (une voix, filtrée)" : "Version plein air");
      }, "small"),
      btn("⚔ Combat (2,5 s)", () => {
        audio.unlock();
        audio.setCombat(true);
      }, "small"),
      btn("😴 Sieste on/off", () => {
        audio.unlock();
        musicSleeping = !musicSleeping;
        audio.setSleeping(musicSleeping);
      }, "small")
    ),
    buttons(
      btn("📳 Vibrer 200 ms", () => {
        try {
          const ok = navigator.vibrate?.(200);
          if (!ok) toast("Vibreur indisponible sur cet appareil", true);
        } catch {
          toast("Vibreur indisponible sur cet appareil", true);
        }
      })
    )
  );
}

function listBackups(): string[] {
  const keys: string[] = [];
  try {
    for (let i = 0; i < localStorage.length; i++) {
      const k = localStorage.key(i);
      if (k && k.startsWith(BACKUP_PREFIX)) keys.push(k);
    }
  } catch {
    // Stockage indisponible.
  }
  return keys.sort();
}

function prettyRaw(raw: string | null): string {
  if (!raw) return "";
  try {
    return JSON.stringify(JSON.parse(raw), null, 2);
  } catch {
    return raw;
  }
}

function rawCard(): HTMLElement {
  const stored = readStorage(SAVE_STORAGE_KEY);
  const area = h("textarea", { spellcheck: "false", autocapitalize: "off", autocomplete: "off" });
  area.value = dirty ? JSON.stringify(data, null, 2) : prettyRaw(stored);

  const backups = listBackups();
  return card(
    "brut",
    "🧾 Sauvegarde brute (JSON)",
    h(
      "div",
      { className: "note" },
      dirty
        ? "Montre la copie de travail (modifications non sauvées comprises)."
        : "Montre la sauvegarde telle qu'elle est stockée."
    ),
    area,
    buttons(
      btn("📋 Copier", () => {
        void navigator.clipboard
          ?.writeText(area.value)
          .then(() => toast("Copié dans le presse-papiers"))
          .catch(() => {
            area.select();
            toast("Copie refusée : texte sélectionné, copie-le à la main", true);
          });
      }),
      btn("⬇ Télécharger", () => {
        const blob = new Blob([area.value], { type: "application/json" });
        const a = h("a", { href: URL.createObjectURL(blob), download: `poulpette-save-${new Date().toISOString().slice(0, 19).replace(/:/g, "-")}.json` });
        a.click();
        URL.revokeObjectURL(a.href);
      }),
      btn("✅ Valider et importer", () => importRaw(area.value, true), "primary"),
      btn("⚠ Écrire tel quel", () => importRaw(area.value, false), "danger")
    ),
    h(
      "div",
      { className: "note" },
      "« Valider » passe par le chargement du jeu (migrations + nettoyage) et refuse ce qu'il ne sait pas lire. " +
        "« Tel quel » écrit le texte sans vérifier : utile pour tester une migration avec une ancienne sauvegarde."
    ),
    h("div", { className: "label", style: "margin-top:10px" }, h("b", {}, `Copies de secours (${backups.length})`)),
    backups.length === 0
      ? h("span", { className: "hint" }, "Aucune. Le jeu en crée une quand il met de côté une sauvegarde illisible ou trop récente ; /debug en garde une (« debug ») avant chaque écriture.")
      : null,
    ...backups.map((key) =>
      h(
        "div",
        { className: "row" },
        labelEl(key.slice(BACKUP_PREFIX.length), formatBytes(readStorage(key)?.length ?? 0)),
        btn("Restaurer", () => {
          if (!confirm(`Remplacer la sauvegarde par la copie « ${key} » ?`)) return;
          importRaw(readStorage(key) ?? "", true);
        }, "small"),
        btn("Voir", () => {
          area.value = prettyRaw(readStorage(key));
          toast("Copie affichée dans l'éditeur (non importée)");
        }, "small"),
        btn("Supprimer", () => {
          if (!confirm(`Supprimer la copie de secours « ${key} » ?`)) return;
          try {
            localStorage.removeItem(key);
          } catch {
            // Stockage indisponible.
          }
          render();
        }, "small danger")
      )
    )
  );
}

function importRaw(text: string, validate: boolean): void {
  let parsed: unknown;
  try {
    parsed = JSON.parse(text);
  } catch (e) {
    toast(`JSON invalide : ${(e as Error).message}`, true);
    return;
  }
  if (!parsed || typeof parsed !== "object" || Array.isArray(parsed)) {
    toast("Le JSON doit être un objet", true);
    return;
  }
  if (!validate && !confirm("Écrire ce texte tel quel, sans vérification ? La sauvegarde actuelle sera remplacée.")) return;
  backupBeforeWrite();
  const previous = readStorage(SAVE_STORAGE_KEY);
  const backupsBefore = new Set(listBackups());
  try {
    localStorage.setItem(SAVE_STORAGE_KEY, JSON.stringify(parsed));
  } catch {
    toast("Écriture impossible (stockage plein ou bloqué)", true);
    return;
  }
  if (validate) {
    const loaded = saveManager.load();
    if (!loaded) {
      restoreRaw(previous);
      // load() a mis le texte refusé de côté comme copie de secours : inutile ici
      for (const key of listBackups()) {
        if (!backupsBefore.has(key)) localStorage.removeItem(key);
      }
      toast("Refusé : le jeu ne sait pas lire cette sauvegarde", true);
      return;
    }
    saveManager.save(loaded);
  }
  signalSaveChanged();
  reloadFromStorage();
  toast(validate ? "Sauvegarde importée" : "Écrit tel quel");
  render();
}

function restoreRaw(raw: string | null): void {
  try {
    if (raw === null) localStorage.removeItem(SAVE_STORAGE_KEY);
    else localStorage.setItem(SAVE_STORAGE_KEY, raw);
  } catch {
    // Stockage indisponible.
  }
}

function dangerCard(): HTMLElement {
  return card(
    "danger",
    "🗑 Zone dangereuse",
    h(
      "div",
      { className: "row" },
      labelEl("Supprimer la sauvegarde", "Le jeu repartira d'une partie neuve. Les triches et les copies de secours restent."),
      btn("🗑 Supprimer", () => {
        if (!confirm("Supprimer définitivement la sauvegarde de Poulpette ?")) return;
        saveManager.clear();
        signalSaveChanged();
        reloadFromStorage();
        toast("Sauvegarde supprimée");
        render();
      }, "danger")
    ),
    h(
      "div",
      { className: "row" },
      labelEl("Tout effacer", "Sauvegarde, triches, copies de secours : tout ce que le jeu a stocké."),
      btn("💣 Tout effacer", () => {
        if (!confirm("Effacer TOUTES les données du jeu sur cet appareil ?")) return;
        try {
          const keys: string[] = [];
          for (let i = 0; i < localStorage.length; i++) {
            const k = localStorage.key(i);
            if (k && k.startsWith("poulpette_")) keys.push(k);
          }
          for (const k of keys) localStorage.removeItem(k);
        } catch {
          // Stockage indisponible.
        }
        signalSaveChanged();
        flags = loadDebugFlags();
        reloadFromStorage();
        toast("Tout est effacé");
        render();
      }, "danger")
    ),
    h(
      "div",
      { className: "row" },
      labelEl("Forcer la mise à jour", "Vide le cache hors ligne (service worker) puis relance le jeu : utile si le téléphone garde une vieille version. La sauvegarde n'est pas touchée."),
      btn("🔄 Mettre à jour", () => void forceUpdate())
    )
  );
}

async function forceUpdate(): Promise<void> {
  if (dirty && !confirm("Des modifications ne sont pas sauvées. Continuer quand même ?")) return;
  try {
    const regs = (await navigator.serviceWorker?.getRegistrations()) ?? [];
    await Promise.all(regs.map((r) => r.unregister()));
    const keys = (await window.caches?.keys()) ?? [];
    await Promise.all(keys.map((k) => caches.delete(k)));
    toast("Cache vidé, relance…");
  } catch {
    toast("Impossible de vider le cache", true);
    return;
  }
  window.setTimeout(() => location.replace("/"), 600);
}

function deviceCard(): HTMLElement {
  const standalone =
    matchMedia("(display-mode: fullscreen)").matches || matchMedia("(display-mode: standalone)").matches;
  let total = 0;
  try {
    for (let i = 0; i < localStorage.length; i++) {
      const k = localStorage.key(i) ?? "";
      total += k.length + (localStorage.getItem(k)?.length ?? 0);
    }
  } catch {
    // Stockage indisponible.
  }
  const quota = h("span", {}, "…");
  void navigator.storage
    ?.estimate()
    .then((e) => {
      quota.textContent = `${formatBytes(e.usage ?? 0)} / ${((e.quota ?? 0) / 1024 / 1024).toFixed(0)} Mo`;
    })
    .catch(() => {
      quota.textContent = "inconnu";
    });
  return card(
    "appareil",
    "📱 Appareil",
    h(
      "div",
      { className: "stats" },
      stat("Écran", `${window.innerWidth}×${window.innerHeight} (${screen.width}×${screen.height})`),
      stat("Densité (DPR)", String(window.devicePixelRatio)),
      stat("Mode", standalone ? "application installée" : "navigateur"),
      stat("Hors ligne", navigator.serviceWorker?.controller ? "service worker actif" : "pas de service worker"),
      stat("En ligne", navigator.onLine ? "oui" : "non"),
      stat("localStorage", formatBytes(total)),
      h("div", { className: "stat" }, h("b", {}, "Stockage du site"), quota)
    ),
    h("code", {}, navigator.userAgent)
  );
}

// ------------------------------------------------------------------- rendu

function render(): void {
  const app = document.getElementById("app");
  if (!app) return;
  const scrollY = window.scrollY;
  const wide = (el: HTMLElement) => {
    el.classList.add("wide");
    return el;
  };
  app.replaceChildren(
    infoCard(),
    scenariosCard(),
    poulpetteCard(),
    bagCard(),
    questsCard(),
    worldCard(),
    cheatsCard(),
    settingsCard(),
    soundsCard(),
    dangerCard(),
    wide(rawCard()),
    deviceCard()
  );
  window.scrollTo(0, scrollY);

  const status = document.getElementById("status");
  if (status) {
    status.textContent = dirty ? "● Non sauvé" : hasSave ? "À jour" : "Aucune sauvegarde";
    status.className = dirty ? "status dirty" : "status";
  }
  const save = document.getElementById("save") as HTMLButtonElement | null;
  const revert = document.getElementById("revert") as HTMLButtonElement | null;
  if (save) save.disabled = !dirty;
  if (revert) revert.disabled = !dirty;
}

function commit(): boolean {
  backupBeforeWrite();
  const before = readStorage(SAVE_STORAGE_KEY);
  saveManager.save(data);
  const after = readStorage(SAVE_STORAGE_KEY);
  signalSaveChanged();
  const loaded = saveManager.load();
  // SaveManager.save avale les erreurs : une sauvegarde inchangée = échec
  if (!loaded || after === null || after === before) {
    toast("Échec de l'enregistrement (stockage bloqué ?)", true);
    return false;
  }
  reloadFromStorage();
  toast("Sauvegarde enregistrée");
  render();
  return true;
}

function goToGame(): void {
  location.href = import.meta.env.BASE_URL;
}

// ------------------------------------------------------------------- démarrage

reloadFromStorage();
render();

const versionEl = document.getElementById("version");
if (versionEl) versionEl.textContent = `${GAME_VERSION} · ${__GIT_COMMIT__}`;

document.getElementById("save")?.addEventListener("click", () => {
  commit();
});
document.getElementById("save-play")?.addEventListener("click", () => {
  if (!dirty || commit()) goToGame();
});
document.getElementById("revert")?.addEventListener("click", () => {
  reloadFromStorage();
  toast("Modifications annulées");
  render();
});
document.getElementById("back")?.addEventListener("click", () => {
  if (dirty && !confirm("Revenir au jeu sans sauver les modifications ?")) return;
  goToGame();
});

// Le jeu, ouvert dans un autre onglet, autosauvegarde toutes les 5 s : on se
// resynchronise quand rien n'est en cours, sinon on prévient une seule fois.
window.addEventListener("storage", (e) => {
  if (e.key === DEBUG_STORAGE_KEY || e.key === null) flags = loadDebugFlags();
  if (e.key !== SAVE_STORAGE_KEY && e.key !== null) {
    if (e.key === DEBUG_STORAGE_KEY) render();
    return;
  }
  if (dirty) {
    if (!warnedStale) toast("Le jeu a sauvegardé entre-temps : « Sauver » écrasera sa version", true);
    warnedStale = true;
    return;
  }
  // Ne pas reconstruire la page sous les doigts de l'utilisateur
  const focused = document.activeElement;
  if (focused instanceof HTMLInputElement || focused instanceof HTMLTextAreaElement || focused instanceof HTMLSelectElement) return;
  reloadFromStorage();
  render();
});

window.addEventListener("beforeunload", (e) => {
  if (dirty) e.preventDefault();
});
