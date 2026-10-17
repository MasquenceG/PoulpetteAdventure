import type { MapId } from "../save/SaveManager";
import type { ThemeId } from "./themes";

/** Ce qui joue sur une carte : un thème, en version dépouillée dans les intérieurs. */
export interface MusicScene {
  theme: ThemeId | null;
  interior: boolean;
}

const out = (theme: ThemeId): MusicScene => ({ theme, interior: false });
const inn = (theme: ThemeId): MusicScene => ({ theme, interior: true });

/** Une entrée par carte : `Record<MapId, …>` fait échouer le build si une carte n'a pas de musique. */
export const MAP_MUSIC: Record<MapId, MusicScene> = {
  guilis: out("guilis"),
  maison: inn("guilis"),
  dodo: out("dodo"),
  normandie: out("normandie"),
  appartement: inn("normandie"),
  esigelecHall: inn("normandie"),
  devoirSurveille: inn("normandie"),
  boucherie: inn("normandie"),
  rotomagus: inn("normandie"),
  luxembourg: out("luxembourg"),
  clausenBar: inn("luxembourg"),
  appartementMiteux: inn("luxembourg"),
  appartementMiteuxChambre: inn("luxembourg"),
  dlr: out("dlr"),
  laboMecatronique: inn("dlr"),
  airbnbHumide: inn("dlr"),
  audun: out("audun"),
  hallImmeuble: inn("audun"),
  dernierAppartement: inn("audun"),
  carrefour: inn("audun"),
  boulangerieAudun: inn("audun"),
  soller: out("soller"),
  hotelSoller: inn("soller"),
  chambre44: inn("soller"),
  restaurantPaella: inn("soller"),
  moselle: out("moselle"),
  jardinMoselle: out("moselle"),
  salonMoselle: inn("moselle"),
  couloirMoselle: inn("moselle"),
  chambreCouple: inn("moselle"),
  chambrePoulpette: inn("moselle"),
  deuxiemeChambre: inn("moselle"),
  bureauMoselle: inn("moselle"),
  salleDeBain: inn("moselle")
};

/** L'écran titre : mélodie des Guilis, lente et aux cloches. */
export const TITRE_SCENE: MusicScene = { theme: "titre", interior: false };

/** L'écran « Fin » : le thème des Guilis, complet et résolu. */
export const FIN_SCENE: MusicScene = { theme: "fin", interior: false };
