import type { MapId } from "../save/SaveManager";
import type { SpriteId } from "../render/Sprites";
import type { ItemId } from "../items";
import { TILE } from "../constants";

/**
 * Les six objets légendaires de Poulpette peuvent être installés dans la
 * maison de chatChoux et Choupisson (voir GAME_DESIGN.md, section 4 « Est de
 * la Moselle frontalière »). Chaque objet a un emplacement fixe : tant qu'il
 * n'est pas posé, une silhouette noire surmontée d'un « ? » y est dessinée ;
 * Poulpette, objet dans le Sac, la touche : fondu au noir, l'objet est posé
 * (il quitte le Sac) puis reste tapable.
 *
 * Tous les emplacements sont des cases DÉJÀ solides (mur, îlot, bureau, carré
 * de potager) : poser un objet ne change aucune collision.
 */
export type MaisonObjetId =
  | "dst_math"
  | "terrine"
  | "paella_poulet"
  | "veste_choupisson"
  | "pc_minecraft"
  | "plant_tomate_cerise";

export interface MaisonObjet {
  readonly id: MaisonObjetId & ItemId;
  /** Pièce de la maison où l'objet se pose. */
  readonly map: MapId;
  /** Centre de l'emplacement, en unités monde. */
  readonly x: number;
  readonly y: number;
  /** Taille de la silhouette et du repli placeholder (unités monde). */
  readonly w: number;
  readonly h: number;
  /** Décalage vertical du « ? » par rapport au centre (négatif = au-dessus). */
  readonly qy: number;
  /** Planche de l'icône du Sac, réutilisée comme sprite posé (repli : forme colorée). */
  readonly sprite: SpriteId;
  /** Couleur du repli placeholder une fois posé. */
  readonly color: string;
}

const c = (t: number): number => (t + 0.5) * TILE;

export const MAISON_OBJETS: ReadonlyArray<MaisonObjet> = [
  // Chambre du couple : accroché au mur du haut (la bande de mur est trop
  // mince pour un « ? » au-dessus : il est dessiné dessous).
  { id: "dst_math", map: "chambreCouple", x: c(9), y: c(0), w: 24, h: 26, qy: 26, sprite: "item_dst_math", color: "#e8e2cc" },
  // Salon, cuisine ouverte : sur l'îlot (cases 11 et 14 de la rangée 4).
  { id: "paella_poulet", map: "salonMoselle", x: c(11), y: c(4), w: 26, h: 24, qy: -26, sprite: "item_paella_poulet", color: "#e8b830" },
  { id: "terrine", map: "salonMoselle", x: c(14), y: c(4), w: 26, h: 24, qy: -26, sprite: "item_terrine", color: "#b5654a" },
  // Salon, entrée : accrochée au mur sud, à gauche de la porte (colonne 12).
  { id: "veste_choupisson", map: "salonMoselle", x: c(10), y: c(15), w: 24, h: 26, qy: -28, sprite: "item_veste_choupisson", color: "#3a6ea5" },
  // Bureau : sur le PC portable gris de chatChoux (voir `BureauMoselleInterior.laptop`),
  // silhouette assez large pour recouvrir le PC peint.
  { id: "pc_minecraft", map: "bureauMoselle", x: 8.5 * TILE, y: 1.5 * TILE, w: 40, h: 34, qy: -30, sprite: "item_pc_minecraft", color: "#8a9096" },
  // Jardin : au milieu du carré de tomates du potager (cases 17-18, 6-7).
  { id: "plant_tomate_cerise", map: "jardinMoselle", x: 18 * TILE, y: 7 * TILE, w: 30, h: 30, qy: -30, sprite: "item_plant_tomate_cerise", color: "#d94a3a" }
];

/** Identifiants des objets posables, pour la sauvegarde (validation) et /debug. */
export const MAISON_OBJET_IDS: ReadonlyArray<ItemId> = MAISON_OBJETS.map((o) => o.id);
