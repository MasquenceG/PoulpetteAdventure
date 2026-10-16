// Exporte la grille de tuiles d'une carte du jeu en JSON, pour que la carte
// peinte soit générée sur la disposition réelle (et donc alignée avec les
// collisions). Réutilise le code du jeu plutôt que de recopier la géométrie.
//
//   npx tsx assets-src/cartes/dump_map.ts guilis > guilis.json
//   npx tsx assets-src/cartes/dump_map.ts dodo > dodo.json
//   npx tsx assets-src/cartes/dump_map.ts maison > maison.json
//   npx tsx assets-src/cartes/dump_map.ts normandie > normandie.json
//   npx tsx assets-src/cartes/dump_map.ts luxembourg > luxembourg.json
//   npx tsx assets-src/cartes/dump_map.ts dlr > dlr.json
//   npx tsx assets-src/cartes/dump_map.ts appartement > appartement.json
//   npx tsx assets-src/cartes/dump_map.ts esigelecHall > esigelec_hall.json
//   npx tsx assets-src/cartes/dump_map.ts devoirSurveille > devoir_surveille.json
//   npx tsx assets-src/cartes/dump_map.ts boucherie > boucherie.json
//   npx tsx assets-src/cartes/dump_map.ts rotomagus > rotomagus.json
//   npx tsx assets-src/cartes/dump_map.ts clausenBar > clausen_bar.json
//   npx tsx assets-src/cartes/dump_map.ts appartementMiteux > appartement_miteux.json
//   npx tsx assets-src/cartes/dump_map.ts appartementMiteuxChambre > appartement_miteux_chambre.json
//   npx tsx assets-src/cartes/dump_map.ts laboMecatronique > labo_mecatronique.json
//   npx tsx assets-src/cartes/dump_map.ts airbnbHumide > airbnb_humide.json
//   npx tsx assets-src/cartes/dump_map.ts audun > audun.json
//   npx tsx assets-src/cartes/dump_map.ts hallImmeuble > hall_immeuble.json
//   npx tsx assets-src/cartes/dump_map.ts dernierAppartement > dernier_appartement.json
//   npx tsx assets-src/cartes/dump_map.ts carrefour > carrefour.json
//   npx tsx assets-src/cartes/dump_map.ts boulangerieAudun > boulangerie_audun.json
//   npx tsx assets-src/cartes/dump_map.ts soller > soller.json
//   npx tsx assets-src/cartes/dump_map.ts hotelSoller > hotel_soller.json
//   npx tsx assets-src/cartes/dump_map.ts chambre44 > chambre44.json
//   npx tsx assets-src/cartes/dump_map.ts restaurantPaella > restaurant_paella.json
//   npx tsx assets-src/cartes/dump_map.ts salonMoselle > salon_moselle.json
//   (de même couloirMoselle, chambreCouple, chambrePoulpette, deuxiemeChambre, bureauMoselle, jardinMoselle, salleDeBain)
//   npx tsx assets-src/cartes/dump_map.ts moselle > moselle.json
import { Tile, TILE } from "../../src/game/constants";
import { AirbnbHumideInterior } from "../../src/game/world/AirbnbHumideInterior";
import { Audun } from "../../src/game/world/Audun";
import { BoulangerieAudunInterior } from "../../src/game/world/BoulangerieAudunInterior";
import { CarrefourInterior } from "../../src/game/world/CarrefourInterior";
import { Chambre44Interior } from "../../src/game/world/Chambre44Interior";
import { HotelSollerInterior } from "../../src/game/world/HotelSollerInterior";
import { RestaurantPaellaInterior } from "../../src/game/world/RestaurantPaellaInterior";
import { Soller } from "../../src/game/world/Soller";
import { DernierAppartementInterior } from "../../src/game/world/DernierAppartementInterior";
import { ImmeubleAudunInterior } from "../../src/game/world/ImmeubleAudunInterior";
import { LaboMecatroniqueInterior } from "../../src/game/world/LaboMecatroniqueInterior";
import { AppartementMiteuxChambreInterior } from "../../src/game/world/AppartementMiteuxChambreInterior";
import { AppartementMiteuxInterior } from "../../src/game/world/AppartementMiteuxInterior";
import { ApartmentInterior } from "../../src/game/world/ApartmentInterior";
import { ClausenBarInterior } from "../../src/game/world/ClausenBarInterior";
import { BoucherieInterior } from "../../src/game/world/BoucherieInterior";
import { DevoirSurveilleInterior } from "../../src/game/world/DevoirSurveilleInterior";
import { Dlr } from "../../src/game/world/Dlr";
import { Moselle, MOSELLE_CAR_TAPS } from "../../src/game/world/Moselle";
import { DodoIsland } from "../../src/game/world/DodoIsland";
import { EsigelecHallInterior } from "../../src/game/world/EsigelecHallInterior";
import type { GameMap } from "../../src/game/world/GameMap";
import { GuilisIsland } from "../../src/game/world/GuilisIsland";
import { HomeInterior } from "../../src/game/world/HomeInterior";
import { LuxembourgVille } from "../../src/game/world/LuxembourgVille";
import { Normandie } from "../../src/game/world/Normandie";
import { RotomagusInterior } from "../../src/game/world/RotomagusInterior";
import {
  BureauMoselleInterior,
  ChambreCoupleInterior,
  ChambrePoulpetteInterior,
  CouloirMoselleInterior,
  DeuxiemeChambreInterior,
  JardinMoselleInterior,
  SalleDeBainInterior,
  SalonMoselleInterior
} from "../../src/game/world/MoselleInterieurs";

const id = process.argv[2] ?? "guilis";
/** Pièces peintes de la maison de la Moselle. */
const MOSELLE_ROOMS: Record<string, () => GameMap & { id: string }> = {
  salonMoselle: () => new SalonMoselleInterior(),
  jardinMoselle: () => new JardinMoselleInterior(),
  couloirMoselle: () => new CouloirMoselleInterior(),
  chambreCouple: () => new ChambreCoupleInterior(),
  chambrePoulpette: () => new ChambrePoulpetteInterior(),
  deuxiemeChambre: () => new DeuxiemeChambreInterior(),
  bureauMoselle: () => new BureauMoselleInterior(),
  salleDeBain: () => new SalleDeBainInterior()
};
const names = Object.fromEntries(
  Object.entries(Tile).filter(([, v]) => typeof v === "number").map(([k, v]) => [v, k])
);

let map: GameMap & { id: string };
let points: Record<string, unknown>;
if (id === "normandie") {
  // Portes posées fermées (Boucherie, Rotomagus) : état de la carte au
  // chargement, avant unlockBoucherie()/unlockRotomagus()
  const n = new Normandie();
  map = n;
  points = { spawn: n.spawn, boatSpot: n.boatSpot, buildings: n.buildings, cowPasture: n.cowPasture };
} else if (id === "luxembourg") {
  // Porte de l'Appartement miteux posée fermée (Tile.DoorClosed) : état de la
  // carte au chargement, avant unlockAppartementMiteux()
  const l = new LuxembourgVille();
  map = l;
  points = { spawn: l.spawn, busSpot: l.busSpot, belvalSpot: l.belvalSpot, buildings: l.buildings };
} else if (id === "dlr") {
  // Porte de l'AirBnb humide posée fermée (Tile.DoorClosed) : état de la
  // carte au chargement, avant unlockAirbnbHumide()
  const d = new Dlr();
  map = d;
  points = { spawn: d.spawn, busSpot: d.busSpot, picnicTable: d.picnicTable, buildings: d.buildings };
} else if (id === "maison") {
  // Niveau 1 : l'amélioration de la maison est désactivée (voir CLAUDE.md)
  const home = new HomeInterior(1);
  map = home;
  points = { spawn: home.spawn, bed: home.bed, workbench: home.workbench };
} else if (id === "appartement") {
  const a = new ApartmentInterior();
  map = a;
  points = { spawn: a.spawn, table: a.table };
} else if (id === "esigelecHall") {
  const h = new EsigelecHallInterior();
  map = h;
  points = { spawn: h.spawn, returnFromDst: h.returnFromDst, geoffreySpot: h.geoffreySpot };
} else if (id === "devoirSurveille") {
  const d = new DevoirSurveilleInterior();
  map = d;
  points = { spawn: d.spawn, deskPickup: d.deskPickup };
} else if (id === "boucherie") {
  const b = new BoucherieInterior();
  map = b;
  points = { spawn: b.spawn, yoannSpot: b.yoannSpot, counterFront: b.counterFront };
} else if (id === "rotomagus") {
  const r = new RotomagusInterior();
  map = r;
  points = { spawn: r.spawn };
} else if (id === "clausenBar") {
  const c = new ClausenBarInterior();
  map = c;
  points = { spawn: c.spawn, charelSpot: c.charelSpot, counterFront: c.counterFront, keyTable: c.keyTable };
} else if (id === "appartementMiteux") {
  const a = new AppartementMiteuxInterior();
  map = a;
  points = { spawn: a.spawn, returnFromChambre: a.returnFromChambre, kitchen: a.kitchen };
} else if (id === "appartementMiteuxChambre") {
  const c = new AppartementMiteuxChambreInterior();
  map = c;
  points = { spawn: c.spawn, deskPickup: c.deskPickup };
} else if (id === "laboMecatronique") {
  const l = new LaboMecatroniqueInterior();
  map = l;
  const props: Record<string, { x: number; y: number }> = {};
  for (const p of l.props) props[p.id] = { x: p.x, y: p.y };
  points = { spawn: l.spawn, christofSpot: l.christofSpot, robotArm: l.robotArm, ...props };
} else if (id === "airbnbHumide") {
  const a = new AirbnbHumideInterior();
  map = a;
  points = { spawn: a.spawn, deskPickup: a.deskPickup };
} else if (id === "audun") {
  const a = new Audun();
  map = a;
  points = { spawn: a.spawn, busSpot: a.busSpot, buildings: a.buildings, mirabelliers: a.mirabelliers };
} else if (id === "hallImmeuble") {
  const h = new ImmeubleAudunInterior();
  map = h;
  points = { spawn: h.spawn, returnFromStairs: h.returnFromStairs, mailboxes: h.mailboxes, elevator: h.elevator, stairs: h.stairs };
} else if (id === "dernierAppartement") {
  const d = new DernierAppartementInterior();
  map = d;
  points = { spawn: d.spawn, proprietaireSpot: d.proprietaireSpot, window: d.window };
} else if (id === "carrefour") {
  const c = new CarrefourInterior();
  map = c;
  points = { spawn: c.spawn, garden: c.garden, checkout: c.checkout };
} else if (id === "boulangerieAudun") {
  // Point d'arrivée de la porte d'Audun (`Audun.links`) compris : à garder dégagé
  const b = new BoulangerieAudunInterior();
  map = b;
  const fromAudun = new Audun().links.find((l) => l.to === "boulangerieAudun")?.arrive;
  points = { spawn: b.spawn, boulangereSpot: b.boulangereSpot, counter: b.counter, display: b.display, oven: b.oven, from_audun: fromAudun };
} else if (id === "soller") {
  // Porte de l'Hôtel posée fermée (Tile.DoorClosed) : état de la carte au
  // chargement, avant unlockHotel()
  const s = new Soller();
  map = s;
  points = { spawn: s.spawn, busSpot: s.busSpot, buildings: s.buildings, stand: s.stand, glacierSpot: s.glacierSpot };
} else if (id === "hotelSoller") {
  const h = new HotelSollerInterior();
  map = h;
  points = { spawn: h.spawn, returnFromChambre: h.returnFromChambre, reception: h.reception, bar: h.bar };
} else if (id === "chambre44") {
  const c = new Chambre44Interior();
  map = c;
  points = { spawn: c.spawn, bebeSpot: c.bebeSpot };
} else if (id === "restaurantPaella") {
  const r = new RestaurantPaellaInterior();
  map = r;
  points = { spawn: r.spawn, serveuseSpot: r.serveuseSpot, paellaTable: r.paellaTable, pan: r.pan, slate: r.slate };
} else if (id === "moselle") {
  // Arrêt de bus NON posé (état avant la fin : la case (8, 42) est un chemin)
  const m = new Moselle();
  map = m;
  points = { spawn: m.spawn, busSpot: m.busSpot, house: m.house, trees: m.trees, carTaps: MOSELLE_CAR_TAPS };
} else if (id in MOSELLE_ROOMS) {
  // Maison de la Moselle : points de la pièce, plus les points d'arrivée DANS
  // cette pièce déclarés par les liaisons des autres pièces (`from_<pièce>`),
  // qui doivent rester dégagés sur la carte peinte.
  const all = Object.fromEntries(Object.entries(MOSELLE_ROOMS).map(([k, make]) => [k, make()]));
  const m = all[id] as GameMap & { id: string } & Record<string, unknown>;
  map = m;
  points = { spawn: m.spawn };
  for (const k of ["chatchouxSpot", "choupissonSpot", "tv", "sofa", "armchair", "kitchen", "diningTable", "shelf", "stairs", "gardenDoor", "bed", "bebeSpot", "petitSpot", "towerPc", "laptop"]) {
    if (k in m) points[k] = m[k];
  }
  for (const [from, other] of Object.entries(all)) {
    for (const l of other.links) if (l.to === id) points[`from_${from}`] = l.arrive;
  }
} else if (id === "dodo") {
  const dodo = new DodoIsland();
  map = dodo;
  points = { spawn: dodo.spawn, boatSpot: dodo.boatSpot, sugar: dodo.sugarSpots };
} else {
  const guilis = new GuilisIsland();
  map = guilis;
  points = { spawn: guilis.spawn, boatSpot: guilis.boatSpot, oysters: guilis.oysterSpots };
}

console.log(
  JSON.stringify({
    id: map.id,
    width: map.width,
    height: map.height,
    tile: TILE,
    legend: names,
    tiles: map.tiles,
    points
  })
);
