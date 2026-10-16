import { TILE } from "../constants";
import type { MapId } from "../save/SaveManager";
import type { AmbianceDecorId } from "../text/ambiance";

/**
 * Décors tapables d'ambiance, pilotés par données, pour toute carte : un tap
 * sur l'élément du décor peint ouvre une boîte d'UNE réplique
 * (`AMBIANCE_TEXT`, mêmes clés). Aucune tuile n'est modifiée, rien n'est
 * sauvegardé. `Game.ts::tapAmbianceDecor` est testé EN DERNIER dans
 * `handleTap` : PNJ, portes, lit, établi, objets de quête, voitures, bus et
 * décors DLR (`DLR_DECORS`) gardent la priorité.
 *
 * Règle de portée (comme `tapDlrDecor`) : le tap doit tomber dans la zone de
 * tap (l'objet élargi de `pad` tuiles, et de `up` tuiles vers le haut pour un
 * feuillage), et Poulpette se trouver à moins de `reach` tuiles de l'objet
 * lui-même. Une cible solide (tronc, meuble, mur) se tape donc depuis la case
 * voisine. Un décor à plusieurs zones répète l'id (même réplique).
 */
export interface AmbianceDecor {
  readonly id: AmbianceDecorId;
  readonly map: MapId;
  /** Objet, en pixels monde (bornes x1/y1 exclues). */
  readonly x0: number;
  readonly y0: number;
  readonly x1: number;
  readonly y1: number;
  /** Zone de tap, en pixels monde (objet + marge). */
  readonly tx0: number;
  readonly ty0: number;
  readonly tx1: number;
  readonly ty1: number;
  /** Portée maximale (px) entre le centre de Poulpette et l'objet. */
  readonly reach: number;
}

interface Opts {
  /** Marge de tap autour de l'objet, en tuiles (défaut 0,5). */
  pad?: number;
  /** Tuiles de plus vers le haut (feuillage, objet haut), défaut 0. */
  up?: number;
  /** Portée en tuiles (défaut 1). */
  reach?: number;
}

/** Décor sur les tuiles (tx0..tx1, ty0..ty1) incluses. */
function d(id: AmbianceDecorId, map: MapId, tx0: number, ty0: number, tx1: number, ty1: number, o: Opts = {}): AmbianceDecor {
  const pad = o.pad ?? 0.5;
  const up = o.up ?? 0;
  return {
    id,
    map,
    x0: tx0 * TILE,
    y0: ty0 * TILE,
    x1: (tx1 + 1) * TILE,
    y1: (ty1 + 1) * TILE,
    tx0: (tx0 - pad) * TILE,
    ty0: (ty0 - pad - up) * TILE,
    tx1: (tx1 + 1 + pad) * TILE,
    ty1: (ty1 + 1 + pad) * TILE,
    reach: (o.reach ?? 1) * TILE
  };
}

/**
 * Tous les décors d'ambiance. Coordonnées en tuiles, vérifiées sur la grille
 * de chaque carte et sur le PNG peint (`scripts/smoke_decors_ambiance.mjs`).
 * Recalages par rapport à INTERACTIONS_PROPOSEES.md : cabane de la Moselle
 * (tronc en (20,16), objet 20-21 x 15-16) ; les nénuphars (18,11) et (23,14)
 * du Dodo étaient déjà justes.
 */
export const AMBIANCE_DECORS: ReadonlyArray<AmbianceDecor> = [
  // Île des Guilis
  d("chene_est", "guilis", 33, 13, 33, 13, { up: 2 }),
  // Île du Dodo
  d("nenuphars", "dodo", 18, 11, 18, 11),
  d("nenuphars", "dodo", 23, 14, 23, 14),
  d("rochers_nord_ouest", "dodo", 10, 5, 11, 5),
  d("arbres_jumeaux", "dodo", 27, 14, 27, 14, { up: 2 }),
  d("arbres_jumeaux", "dodo", 29, 15, 29, 15, { up: 2 }),
  // Maison de Poulpette
  d("etagere_lit", "maison", 4, 0, 5, 0),
  // Normandie
  d("verger_pommiers", "normandie", 16, 31, 18, 34),
  d("rochers_est", "normandie", 37, 22, 38, 22),
  d("coquelicots", "normandie", 31, 36, 36, 38),
  d("canape_anthracite", "appartement", 2, 2, 3, 2),
  d("meuble_tele", "appartement", 11, 2, 12, 2),
  d("carton_appartement", "appartement", 11, 6, 12, 6),
  d("panneau_esigelec", "esigelecHall", 3, 0, 5, 0),
  d("coin_salon_esigelec", "esigelecHall", 11, 4, 13, 6),
  d("frigos_viande", "rotomagus", 1, 1, 2, 5),
  d("ardoise_menu", "rotomagus", 14, 0, 15, 0),
  d("etagere_bouteilles", "rotomagus", 17, 0, 18, 0),
  // Luxembourg
  d("marelle_luxembourg", "luxembourg", 28, 34, 28, 37),
  d("carton_pizza", "appartementMiteux", 11, 6, 11, 6),
  d("lit_sans_drap", "appartementMiteuxChambre", 1, 2, 2, 2),
  d("radiateur", "appartementMiteuxChambre", 5, 0, 6, 0),
  d("carton_chambre", "appartementMiteuxChambre", 7, 4, 8, 4),
  // DLR : panneaux solaires, tap depuis le côté nord (y = 26), zone élargie d'une tuile
  d("panneaux_solaires", "dlr", 9, 27, 16, 28, { pad: 1 }),
  d("caisses_bleues", "laboMecatronique", 1, 0, 2, 1),
  // Zone serrée : la vitrine (tap existant) et l'imprimante 3D sont à côté
  d("panneau_achtung", "laboMecatronique", 15, 0, 16, 0, { pad: 0 }),
  d("coffret_electrique", "laboMecatronique", 14, 10, 14, 10),
  d("commode_rose", "airbnbHumide", 2, 4, 3, 5),
  d("bibliotheque_airbnb", "airbnbHumide", 9, 0, 10, 1, { pad: 0 }),
  d("flaque", "airbnbHumide", 4, 5, 5, 5),
  // Audun-le-Tiche
  d("chevalement", "audun", 22, 28, 22, 31),
  d("voie_ferree", "audun", 8, 28, 12, 28),
  d("passage_pieton", "audun", 39, 2, 41, 3),
  d("panneau_hall", "hallImmeuble", 5, 0, 6, 0),
  d("tache_humidite", "hallImmeuble", 8, 3, 10, 5),
  d("tapis_jonc", "hallImmeuble", 6, 6, 7, 6, { pad: 0.25 }),
  d("fenetre_pluie", "dernierAppartement", 9, 0, 10, 0),
  d("cartons_haut_gauche", "dernierAppartement", 1, 1, 2, 2),
  d("cartons_droite", "dernierAppartement", 12, 5, 12, 6),
  d("rayon_epicerie", "carrefour", 3, 3, 8, 3),
  d("rayon_boissons", "carrefour", 10, 3, 13, 3),
  d("rayon_frais", "carrefour", 3, 5, 8, 5),
  d("ardoise_boulangerie", "boulangerieAudun", 6, 0, 8, 0),
  d("four_a_bois", "boulangerieAudun", 10, 1, 12, 1),
  d("table_degustation", "boulangerieAudun", 3, 6, 4, 6),
  // Port de Sóller
  d("parasol_plage", "soller", 14, 13, 15, 13),
  d("marelle_soller", "soller", 28, 31, 28, 32),
  d("canape_hotel", "hotelSoller", 2, 7, 3, 8),
  d("bar_hotel", "hotelSoller", 12, 6, 13, 6),
  d("reception_hotel", "hotelSoller", 3, 3, 5, 3),
  d("ardoise_paella", "restaurantPaella", 2, 0, 3, 0),
  d("poele_paella", "restaurantPaella", 11, 2, 13, 2),
  d("table_clients", "restaurantPaella", 2, 8, 3, 8),
  // Est de la Moselle frontalière
  d("plaid_pique_nique", "moselle", 62, 28, 63, 29),
  d("cabane_arbre", "moselle", 20, 15, 21, 16),
  d("barque_ponton", "moselle", 31, 32, 32, 33),
  d("etagere_salon", "salonMoselle", 2, 0, 4, 1),
  d("fauteuil_vert", "salonMoselle", 3, 9, 3, 9),
  d("table_a_manger", "salonMoselle", 11, 9, 13, 10),
  d("pommier_balancoire", "jardinMoselle", 24, 6, 26, 7, { up: 2 }),
  d("epouvantail", "jardinMoselle", 22, 4, 22, 5),
  d("plaid_raye", "jardinMoselle", 9, 13, 11, 15),
  d("dessins_enfant", "couloirMoselle", 0, 1, 1, 2),
  d("tableaux_paysages", "couloirMoselle", 9, 0, 10, 0),
  d("fenetre_plante", "couloirMoselle", 20, 2, 21, 4),
  d("etagere_couple", "chambreCouple", 2, 0, 4, 1),
  d("mur_photos", "chambreCouple", 17, 2, 17, 6),
  d("etagere_maritime", "chambrePoulpette", 2, 0, 3, 1),
  d("hublot", "chambrePoulpette", 7, 0, 7, 0),
  d("pouf_bouee", "chambrePoulpette", 3, 6, 3, 6),
  d("toise_murale", "deuxiemeChambre", 13, 2, 13, 4),
  d("pile_livres", "deuxiemeChambre", 1, 4, 1, 4),
  d("petites_voitures", "deuxiemeChambre", 3, 6, 4, 6),
  // Zone serrée : le PC posé (objet de la maison) est à côté
  d("diplomes", "bureauMoselle", 9, 0, 10, 0, { pad: 0.25 }),
  d("tableau_blanc", "bureauMoselle", 11, 0, 12, 0),
  d("bibliotheque_bureau", "bureauMoselle", 1, 0, 2, 1),
  d("baignoire_canards", "salleDeBain", 1, 1, 3, 1),
  d("peignoir", "salleDeBain", 0, 5, 0, 6),
  d("etagere_flacons", "salleDeBain", 11, 3, 11, 5)
];
