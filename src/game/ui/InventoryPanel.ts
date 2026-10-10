import { ITEMS, type Inventory, type ItemId } from "../items";
import { LEVEL_CAP, statsForLevel, xpForLevel } from "../stats";
import type { Player } from "../entities/Player";
import type { PanelPointerPhase } from "../input/TouchControls";
import {
  BOULANGERIE_MIRABELLES,
  DLR_CHARIOTS,
  DLR_KEHRBOTS,
  GLACIER_TOURISTES,
  type AudunQuest,
  type BoulangerieQuest,
  type DlrQuest,
  type GlacierQuest,
  type LuxembourgQuest,
  type MajorqueQuest,
  type MoselleQuest,
  type NormandyQuest,
  type QuestStage,
  type VoyageQuest,
  type WelcomeQuest
} from "../save/SaveManager";
import type { SpriteBank, SpriteId } from "../render/Sprites";
import {
  UI_PX,
  paintHTiled,
  paintNineTiled,
  snapFrameLen,
  uiBegin,
  uiBlit,
  uiEnd,
  uiLen,
  uiSlice
} from "./UiPixels";
// Tous les textes affichés vivent dans ../text (voir LISEZ-MOI.md) ; les libellés
// de quêtes sont dans ../text/quetes.ts
import {
  BAG_CLOSE_AFTER_ICON,
  BAG_CLOSE_BEFORE_ICON,
  BAG_CLOSE_FALLBACK,
  BAG_EMPTY,
  BAG_HEAL_ALL,
  BAG_SECTION_LEGENDARY,
  SETTING_OFF,
  SETTING_ON,
  SETTING_SOUND,
  SETTING_VIBRATION,
  STATS_LEVEL_MAX,
  TAB_LABELS,
  bagHealAmount,
  bagItemLine,
  statsForce,
  statsHouseBonus,
  statsLevel,
  statsMaxHpLabel,
  statsMaxHpLabelFallback,
  statsSpeed,
  statsXp
} from "../text/interface";
import * as Q from "../text/quetes";

type Tab = "sac" | "poulpette" | "quetes";

const TABS: Tab[] = ["sac", "poulpette", "quetes"];

// ---------------------------------------------------------------------------
// Contenu des onglets défilants (Sac et Quêtes) : des DONNÉES, pas du dessin.
// ---------------------------------------------------------------------------

/**
 * Section du Sac : un titre optionnel et les objets qu'elle regroupe, dans
 * l'ordre d'affichage. Une section sans objet possédé n'apparaît pas.
 *
 * AJOUTER UNE SECTION (par exemple « Objets de quête ») : ajouter UNE entrée
 * à `BAG_SECTIONS`, par exemple
 *   { title: "Objets de quête", legendary: false, items: ["cle_appartement"] }
 * (et retirer l'objet de la section où il figurait). La hauteur totale, les
 * bornes du défilement, la barre et les zones de tap suivent toutes seules.
 */
interface BagSection {
  /** En-tête (étincelle + texte or) ; `null` pour la première section, sans titre. */
  title: string | null;
  /** Case au bord de laiton (objets légendaires). */
  legendary: boolean;
  items: readonly ItemId[];
}

/**
 * NOUVEL OBJET (`ItemId` dans `items.ts`) : le placer dans une section
 * ci-dessous, sinon il n'apparaîtrait jamais dans le Sac. Un oubli fait
 * échouer `npm run build` (voir `BAG_LISTS_EVERY_ITEM`).
 */
const BAG_SECTIONS = [
  {
    title: null,
    legendary: false,
    items: [
      "beignet",
      "cassonade",
      "cle_appartement",
      "cle_airbnb",
      "cle_boite_aux_lettres",
      "lettre_hotel_soller",
      "mirabelle",
      "tarte_mirabelle",
      "glace_orange"
    ]
  },
  {
    title: BAG_SECTION_LEGENDARY,
    legendary: true,
    items: ["dst_math", "terrine", "veste_choupisson", "pc_minecraft", "plant_tomate_cerise", "paella_poulet"]
  }
] as const satisfies readonly BagSection[];

/** Garde-fou de compilation : `never` (donc erreur) si un `ItemId` ne figure dans aucune section. */
type UnlistedItem = Exclude<ItemId, (typeof BAG_SECTIONS)[number]["items"][number]>;
export const BAG_LISTS_EVERY_ITEM: [UnlistedItem] extends [never] ? true : never = true;

/** Icône de chaque objet ; sans planche livrée, la pastille de couleur reste. */
const ITEM_SPRITES: Record<ItemId, SpriteId> = {
  beignet: "item_beignet",
  cassonade: "item_cassonade",
  dst_math: "item_dst_math",
  terrine: "item_terrine",
  veste_choupisson: "item_veste_choupisson",
  cle_appartement: "item_cle_appartement",
  cle_airbnb: "item_cle_airbnb",
  pc_minecraft: "item_pc_minecraft",
  cle_boite_aux_lettres: "item_cle_boite_aux_lettres",
  lettre_hotel_soller: "item_lettre_hotel_soller",
  plant_tomate_cerise: "item_plant_tomate_cerise",
  paella_poulet: "item_paella_poulet",
  mirabelle: "item_mirabelle",
  tarte_mirabelle: "item_tarte_mirabelle",
  glace_orange: "item_glace_orange"
};

/** États de quêtes lus par les définitions (un objet unique muté à chaque image, sans allocation). */
interface QuestSources {
  welcome: WelcomeQuest;
  voyage: VoyageQuest;
  capNormandie: NormandyQuest;
  capLuxembourg: LuxembourgQuest;
  capDlr: DlrQuest;
  capAudun: AudunQuest;
  capMajorque: MajorqueQuest;
  capMoselle: MoselleQuest;
  boulangerie: BoulangerieQuest;
  glacier: GlacierQuest;
  /** Sac (les mirabelles se comptent dans le Sac) : référence, jamais copiée. */
  inventory: Inventory;
}

/** Une étape d'une quête : libellé (fixe, ou calculé avec un compteur) et état. */
interface QuestStepDef {
  label: string | ((s: QuestSources) => string);
  done: (s: QuestSources) => boolean;
}

/**
 * Une quête du journal. Présentation (inchangée) : une quête terminée tient
 * sur une ligne cochée au titre grisé ; une quête en cours montre son titre,
 * ses étapes ATTEINTES seulement (pas de spoiler : coche verte si faites,
 * puce sinon), puis éventuellement l'indice « → … » de la suite.
 *
 * AJOUTER UNE QUÊTE : ajouter UNE entrée à `QUEST_DEFS` (l'ordre du tableau
 * est l'ordre d'affichage). Exemple, pour une quête « Ramasser 2 fleurs » :
 *   {
 *     title: "Un bouquet pour Guili",
 *     visible: (s) => s.bouquet.stage !== "none",
 *     finished: (s) => s.bouquet.stage === "done",
 *     shown: () => 1,
 *     steps: [{ label: (s) => `Ramasser 2 fleurs (${s.bouquet.flowers}/2)`, done: (s) => s.bouquet.flowers >= 2 }],
 *     next: (s) => (s.bouquet.flowers >= 2 ? "Rapporte-les à Guili !" : null),
 *     key: (s) => stageCode(s.bouquet.stage) * 100 + Math.min(s.bouquet.flowers, 99)
 *   }
 * en ajoutant `bouquet` à `QuestSources` (et le passer à `draw` depuis
 * `Game.ts`). Les libellés longs se replient tout seuls sur plusieurs lignes ;
 * la hauteur, les bornes du défilement et la barre suivent.
 */
interface QuestDef {
  title: string;
  /** Vrai dès que la quête apparaît dans le journal. */
  visible: (s: QuestSources) => boolean;
  /** Vrai une fois terminée (elle se réduit alors à une ligne cochée). */
  finished: (s: QuestSources) => boolean;
  /** Nombre d'étapes montrées (les suivantes restent cachées : pas de spoiler). */
  shown: (s: QuestSources) => number;
  steps: QuestStepDef[];
  /** Indice « → … » de la prochaine chose à faire, ou null. */
  next?: (s: QuestSources) => string | null;
  /**
   * Empreinte numérique de l'état de CETTE quête : doit changer chaque fois
   * que son affichage change (étape, compteur, stage). Comparée à chaque
   * image sans allocation ; la liste n'est reconstruite que si elle bouge.
   */
  key: (s: QuestSources) => number;
}

function stageCode(stage: QuestStage): number {
  return stage === "none" ? 0 : stage === "active" ? 1 : 2;
}

const QUEST_DEFS: QuestDef[] = [
  {
    title: Q.QUEST_WELCOME_TITLE,
    visible: (s) => s.welcome.stage !== "none",
    finished: (s) => s.welcome.stage === "done",
    shown: () => 1,
    steps: [{ label: (s) => Q.questWelcomeStepKills(s.welcome.kills), done: (s) => s.welcome.kills >= 3 }],
    next: (s) => (s.welcome.kills >= 3 ? Q.QUEST_WELCOME_NEXT_TURN_IN : null),
    key: (s) => stageCode(s.welcome.stage) * 10000 + Math.min(s.welcome.kills, 99) * 100
  },
  {
    title: Q.QUEST_VOYAGE_TITLE,
    visible: (s) => s.welcome.stage === "done" && s.voyage.stage !== "none",
    finished: (s) => s.voyage.stage === "done",
    shown: (s) => s.voyage.step + 1,
    steps: [
      { label: Q.QUEST_VOYAGE_STEP_1, done: (s) => s.voyage.step > 1 },
      { label: Q.QUEST_VOYAGE_STEP_2, done: (s) => s.voyage.step > 2 },
      { label: (s) => Q.questVoyageStepSugar(s.voyage.cassonade), done: (s) => s.voyage.cassonade >= 3 },
      { label: Q.QUEST_VOYAGE_STEP_4, done: () => false }
    ],
    next: (s) => (s.voyage.step >= 4 ? Q.QUEST_VOYAGE_NEXT_TURN_IN : null),
    key: (s) => stageCode(s.voyage.stage) * 10000 + Math.min(s.voyage.step, 99) * 100 + Math.min(s.voyage.cassonade, 99)
  },
  {
    title: Q.QUEST_NORMANDIE_TITLE,
    visible: (s) => s.welcome.stage === "done" && s.voyage.stage === "done" && s.capNormandie.stage !== "none",
    finished: (s) => s.capNormandie.step >= 4,
    shown: (s) => s.capNormandie.step + 1,
    steps: [
      { label: Q.QUEST_NORMANDIE_STEP_1, done: (s) => s.capNormandie.step >= 1 },
      { label: Q.QUEST_NORMANDIE_STEP_2, done: (s) => s.capNormandie.step >= 2 },
      { label: Q.QUEST_NORMANDIE_STEP_3, done: (s) => s.capNormandie.step >= 3 },
      { label: Q.QUEST_NORMANDIE_STEP_4, done: () => false }
    ],
    next: (s) => (s.capNormandie.step === 3 ? Q.QUEST_NORMANDIE_NEXT_ESIGELEC : null),
    key: (s) => stageCode(s.capNormandie.stage) * 100 + s.capNormandie.step
  },
  {
    title: Q.QUEST_LUXEMBOURG_TITLE,
    visible: (s) =>
      s.welcome.stage === "done" && s.voyage.stage === "done" && s.capNormandie.stage !== "none" && s.capLuxembourg.stage !== "none",
    // Le jeu n'écrit pas encore le stage "done" de cette quête. Quand ce sera le cas, l'entrée
    // se réduira à une ligne cochée et perdra l'indice « Direction : DLR ? » (comme Normandie).
    finished: (s) => s.capLuxembourg.stage === "done",
    shown: (s) => s.capLuxembourg.step + 1,
    steps: [
      { label: Q.QUEST_LUXEMBOURG_STEP_1, done: (s) => s.capLuxembourg.step >= 1 },
      { label: Q.QUEST_LUXEMBOURG_STEP_2, done: (s) => s.capLuxembourg.step >= 2 },
      { label: Q.QUEST_LUXEMBOURG_STEP_3, done: (s) => s.capLuxembourg.step >= 3 },
      { label: Q.QUEST_LUXEMBOURG_STEP_4, done: (s) => s.capLuxembourg.step >= 4 },
      { label: Q.QUEST_LUXEMBOURG_STEP_5, done: (s) => s.capLuxembourg.step >= 5 }
    ],
    next: (s) => (s.capLuxembourg.step === 5 ? Q.QUEST_LUXEMBOURG_NEXT_DLR : null),
    key: (s) => stageCode(s.capLuxembourg.stage) * 100 + s.capLuxembourg.step
  },
  {
    // TODO(narrative) : titre et libellés des étapes provisoires, à réécrire (dans text/quetes.ts).
    title: Q.QUEST_DLR_TITLE,
    visible: (s) => s.capDlr.stage !== "none",
    // Le jeu passe le stage à "done" à la première arrivée à Audun-le-Tiche.
    finished: (s) => s.capDlr.stage === "done",
    shown: (s) => s.capDlr.step + 1,
    steps: [
      { label: Q.QUEST_DLR_STEP_1, done: (s) => s.capDlr.step >= 1 },
      { label: Q.QUEST_DLR_STEP_2, done: (s) => s.capDlr.step >= 2 },
      {
        label: (s) => Q.questDlrStepCleanUp(s.capDlr.kehrbots, s.capDlr.chariots, DLR_KEHRBOTS, DLR_CHARIOTS),
        done: (s) => s.capDlr.step >= 3
      },
      { label: Q.QUEST_DLR_STEP_4, done: (s) => s.capDlr.step >= 4 },
      { label: Q.QUEST_DLR_STEP_5, done: (s) => s.capDlr.step >= 5 }
    ],
    next: (s) =>
      s.capDlr.step === 3
        ? Q.QUEST_DLR_NEXT_CHRISTOF
        : s.capDlr.step === 4
          ? Q.QUEST_DLR_NEXT_BUS
          : null,
    key: (s) => stageCode(s.capDlr.stage) * 10000 + s.capDlr.step * 100 + s.capDlr.kehrbots * 10 + s.capDlr.chariots
  },
  {
    // TODO(narrative) : libellés des étapes provisoires, à relire (dans text/quetes.ts).
    title: Q.QUEST_AUDUN_TITLE,
    visible: (s) => s.capAudun.stage !== "none",
    finished: (s) => s.capAudun.stage === "done",
    shown: (s) => s.capAudun.step + 1,
    steps: [
      { label: Q.QUEST_AUDUN_STEP_1, done: (s) => s.capAudun.step >= 1 },
      { label: Q.QUEST_AUDUN_STEP_2, done: (s) => s.capAudun.step >= 2 },
      { label: Q.QUEST_AUDUN_STEP_3, done: (s) => s.capAudun.step >= 3 },
      { label: Q.QUEST_AUDUN_STEP_4, done: (s) => s.capAudun.step >= 4 }
    ],
    next: (s) =>
      s.capAudun.step === 2
        ? Q.QUEST_AUDUN_NEXT_MAILBOX
        : s.capAudun.step === 3
          ? Q.QUEST_AUDUN_NEXT_BUS
          : null,
    key: (s) => stageCode(s.capAudun.stage) * 100 + s.capAudun.step
  },
  {
    // TODO(narrative) : libellés des étapes provisoires, à relire (dans text/quetes.ts).
    title: Q.QUEST_MAJORQUE_TITLE,
    visible: (s) => s.capMajorque.stage !== "none",
    finished: (s) => s.capMajorque.stage === "done",
    shown: (s) => s.capMajorque.step + 1,
    steps: [
      { label: Q.QUEST_MAJORQUE_STEP_1, done: (s) => s.capMajorque.step >= 1 },
      { label: Q.QUEST_MAJORQUE_STEP_2, done: (s) => s.capMajorque.step >= 2 },
      { label: Q.QUEST_MAJORQUE_STEP_3, done: (s) => s.capMajorque.step >= 3 },
      { label: Q.QUEST_MAJORQUE_STEP_4, done: (s) => s.capMajorque.step >= 4 },
      { label: Q.QUEST_MAJORQUE_STEP_5, done: (s) => s.capMajorque.step >= 5 }
    ],
    next: (s) =>
      s.capMajorque.step >= 1 && s.capMajorque.step < 3
        ? Q.QUEST_MAJORQUE_NEXT_HOTEL
        : s.capMajorque.step === 3
          ? Q.QUEST_MAJORQUE_NEXT_BEBE
          : null,
    key: (s) => stageCode(s.capMajorque.stage) * 100 + s.capMajorque.step
  },
  {
    // Dernière quête du jeu : « Cap sur la Moselle » (voir GAME_DESIGN.md section 6).
    title: Q.QUEST_MOSELLE_TITLE,
    visible: (s) => s.capMoselle.stage !== "none",
    finished: (s) => s.capMoselle.stage === "done",
    shown: (s) => s.capMoselle.step + 1,
    steps: [
      { label: Q.QUEST_MOSELLE_STEP_1, done: (s) => s.capMoselle.step >= 1 },
      { label: Q.QUEST_MOSELLE_STEP_2, done: (s) => s.capMoselle.step >= 2 }
    ],
    next: (s) => (s.capMoselle.step === 1 ? Q.QUEST_MOSELLE_NEXT_HOUSE : null),
    key: (s) => stageCode(s.capMoselle.stage) * 100 + s.capMoselle.step
  },
  {
    // Quête facultative d'Audun-le-Tiche : 3 mirabelles lâchées par les Guêpes (voir text/quetes.ts).
    title: Q.QUEST_BOULANGERIE_TITLE,
    visible: (s) => s.boulangerie.stage !== "none",
    finished: (s) => s.boulangerie.stage === "done",
    shown: () => 1,
    steps: [
      {
        label: (s) => Q.questBoulangerieStepMirabelles(Math.min(s.inventory.mirabelle ?? 0, BOULANGERIE_MIRABELLES), BOULANGERIE_MIRABELLES),
        done: (s) => (s.inventory.mirabelle ?? 0) >= BOULANGERIE_MIRABELLES
      }
    ],
    next: (s) => ((s.inventory.mirabelle ?? 0) >= BOULANGERIE_MIRABELLES ? Q.QUEST_BOULANGERIE_NEXT_TURN_IN : null),
    key: (s) => stageCode(s.boulangerie.stage) * 1000 + Math.min(s.inventory.mirabelle ?? 0, 99)
  },
  {
    // Quête facultative de Port de Sóller : 2 Touristes chassés de la terrasse du Glacier.
    title: Q.QUEST_GLACIER_TITLE,
    visible: (s) => s.glacier.stage !== "none",
    finished: (s) => s.glacier.stage === "done",
    shown: () => 1,
    steps: [
      {
        label: (s) => Q.questGlacierStepTouristes(s.glacier.touristes, GLACIER_TOURISTES),
        done: (s) => s.glacier.touristes >= GLACIER_TOURISTES
      }
    ],
    next: (s) => (s.glacier.touristes >= GLACIER_TOURISTES ? Q.QUEST_GLACIER_NEXT_TURN_IN : null),
    key: (s) => stageCode(s.glacier.stage) * 1000 + Math.min(s.glacier.touristes, 99)
  }
];

/** Nombre maximal d'empreintes comparées à chaque image (objets du Sac ou quêtes). */
const SIG_MAX = 64;

// --- lignes de contenu (px CSS ; « haut » et « base » comptés depuis le haut de la fenêtre, avant défilement)
/** Une ligne dessinée : texte (marque + libellé) ou rangée d'objet. */
interface Row {
  kind: number;
  top: number;
  h: number;
  /** Ligne de base du texte sous `top`. */
  base: number;
  /** Abscisse (px CSS depuis le bord gauche du panneau). */
  x: number;
  text: string;
  /** Repli sans habillage : glyphe + texte (construit avec la ligne, pas à chaque image). */
  fallback: string;
  /** Marque de liste (`MARK_*`), ou -1. */
  mark: number;
  font: string;
  color: string;
  /** Rangée d'objet seulement. */
  id: ItemId | null;
  legendary: boolean;
  /** Bonus de soin affiché à droite (« +3 PV », « soigne tout »), ou "". */
  extra: string;
}
const ROW_TEXT = 0;
const ROW_ITEM = 1;

/** Marges de contenu (px CSS sous le haut de la fenêtre). */
const PAD_TOP_ITEMS = 11;
const PAD_BOTTOM = 12;
const Q_FIRST_BASE = 23;
/** Rangées d'objets : pas, hauteur tapable, blanc avant une section titrée, hauteur de son en-tête. */
const ITEM_STEP = 34;
const ITEM_TAP_H = 30;
const SECTION_GAP = 8;
const SECTION_HEADER_H = 24;
/** Quêtes : lignes de base suivantes après une ligne terminée, un titre, une étape ; blanc entre quêtes ; ligne repliée. */
const Q_DONE_STEP = 24;
const Q_HEAD_STEP = 22;
const Q_STEP = 20;
const Q_GAP = 4;
const Q_WRAP_STEP = 17;
/** Réserve à droite du texte des quêtes (barre de défilement comprise). */
const TEXT_RIGHT_MARGIN = 16;
const TEXT_LEFT = 24;

// --- défilement
/** Mouvement (px CSS) au-delà duquel un doigt qui glisse n'est plus un tap. */
const DRAG_SLOP = 8;
/** Inertie : amortissement (1/s), vitesse plafond, seuil d'arrêt et constante de lissage de la vitesse mesurée (px/s, ms). */
const FRICTION = 4.5;
const MAX_VEL = 4000;
const MIN_VEL = 12;
const VEL_TAU_MS = 40;
/** Doigt immobile depuis plus de ceci avant la levée : pas d'inertie. */
const STALE_MS = 90;
/** Molette : pixels par ligne (deltaMode 1). */
const WHEEL_LINE = 16;
/** Fenêtre de contenu : lignes d'interface sous la tige du séparateur, marge basse (px CSS) réservée au rappel de fermeture. */
const WIN_TOP_ROWS = 3;
const WIN_BOTTOM_MARGIN = 28;
/** Barre de défilement (pixels d'interface) : colonne depuis le bord droit du cadre, largeur, pouce minimal. */
const BAR_RIGHT = 12;
const BAR_W = 5;
const BAR_THUMB_MIN = 10;
/** Palette de la barre (assets-src/ui/palette_ui.pxs) : contour prune, rail de laiton, pouce crème et ses reflets, flèches. */
const BAR_OUTLINE = "#2a1c24";
const BAR_RAIL = "#8f5a17";
const BAR_THUMB = "#f7eecb";
const BAR_THUMB_LIGHT = "#fdf9e6";
const BAR_THUMB_SHADE = "#e3cfae";
const BAR_ARROW_ON = "#fbe7a0";

// Habillage pixel art (assets-src/ui/interface/, règles : assets-src/ui/README.md).
// Mesures en pixels d'interface (voir UiPixels.ts), tirées des sprites.
/** `ui_frame` : coins 12, bords répétés de 16, piqûre de période 4. */
const FRAME_CORNER = 12;
const FRAME_PERIOD = 4;
/** Bordures intérieures du cadre (gauche/droite) : le contenu commence après. */
const FRAME_INNER = 7;
/** Séparateur (d'un bord intérieur à l'autre) et rangée d'onglets : retrait gauche/droit (pixels d'interface). */
const DIVIDER_INSET = FRAME_INNER;
const TABS_INSET = 10;
/** `ui_tab` : 24×26, bouts 8 ; les 3 dernières lignes = tige du séparateur. */
const TAB_W = 24;
const TAB_H = 26;
const TAB_CAP = 8;
/** `ui_divider` : 16×5, tige lignes 1 à 3 (colonnes identiques, bouts de 4 répétés). */
const DIV_W = 16;
const DIV_H = 5;
const DIV_CAP = 4;
const ICON = 12;
/** `ui_toggle` : 36×18. */
const TOGGLE_W = 36;
const TOGGLE_H = 18;
/** `ui_marks` : puce, coche, flèche, étincelle (11×11). */
const MARK_BULLET = 0;
const MARK_CHECK = 1;
const MARK_ARROW = 2;
const MARK_SPARKLE = 3;
const MARK = 11;
/** Glyphes de repli (sans `ui_marks`) ; l'étincelle n'en a pas. */
const MARK_GLYPH = ["•", "✓", "→", ""];
/** Couleurs du texte sur l'habillage (onglet actif : or ; inactif, sur cuir : fil crème). */
const TEXT_GOLD = "#ffd76a";
const TEXT_ON_LEATHER = "#f4e6c3";
const TEXT_SUCCESS = "rgba(140,230,150,0.95)";
const TEXT_WHITE = "#ffffff";
const TEXT_DIM = "rgba(255,255,255,0.7)";
const TEXT_DONE = "rgba(255,255,255,0.55)";
const FONT_TAB = "bold 15px monospace";
const FONT_HINT = "11px monospace";
const FONT_TITLE = "bold 15px monospace";
const FONT_STEP = "13px monospace";
const FONT_HEADER = "bold 13px monospace";
const FONT_BODY = "15px monospace";
const HINT_A = BAG_CLOSE_BEFORE_ICON;
const HINT_B = BAG_CLOSE_AFTER_ICON;

/**
 * Panneau du sac : 3 onglets (Sac / Poulpette / Quêtes).
 * Met le jeu en pause quand ouvert. Tap sur un aliment = consommation.
 *
 * Géométrie et zones de tap en pixels CSS (inchangées). L'habillage pixel
 * art (cadre en cuir cousu, onglets, séparateur de laiton, cases, barre
 * d'XP, interrupteurs, puces) se dessine en pixels d'interface au pixel près
 * (`UiPixels.ts`), le cadre et les onglets étant peints une fois dans une
 * toile de travail tant que la taille et l'onglet ne changent pas. Sans les
 * planches `ui_*`, l'ancien rendu vectoriel reste en place.
 *
 * Défilement (onglets Sac et Quêtes) : l'en-tête (onglets) et le pied
 * (rappel de fermeture) sont fixes ; le contenu défile dans une fenêtre
 * coupée (un seul `clip`) sous le séparateur.
 * - Le contenu est une liste de lignes (`rows`) construite à partir de
 *   données (`BAG_SECTIONS`, `QUEST_DEFS`), mesurée une fois (`contentH`) puis
 *   mise en cache : reconstruite seulement à l'ouverture, au changement
 *   d'onglet, de taille, d'habillage, ou quand une empreinte (quantités du
 *   Sac, `QuestDef.key`) change. Rien n'est alloué dans la boucle de rendu.
 * - Le doigt (`pointer`) fait défiler avec inertie (`update`, au pas de
 *   temps du jeu) ; la molette aussi (`wheel`). Bornes strictes. Au-delà de
 *   `DRAG_SLOP` px, un geste est un glissé et ne déclenche JAMAIS de tap
 *   (`pointer("up")` renvoie true : `TouchControls` n'émet alors pas de tap).
 * - Le décalage dessiné est arrondi au pixel d'interface : texte, cases et
 *   icônes bougent ensemble, par pas entiers de pixels réels. Les zones de
 *   tap des rangées suivent ce décalage et ne dépassent pas la fenêtre.
 * - La barre (rail de laiton, pouce crème, flèches) n'apparaît que si le
 *   contenu dépasse.
 */
export class InventoryPanel {
  open = false;
  private tab: Tab = "sac"; // dernier onglet consulté mémorisé
  /** Tap sur un objet : renvoie true si consommé (sinon l'icône vibre). */
  onConsume: ((id: ItemId) => boolean) | null = null;
  /** Bascule d'un réglage (son / vibrations). */
  onToggleSetting: ((key: "sound" | "vibration") => void) | null = null;
  /** Réglages courants, fournis par le jeu pour l'affichage. */
  settings = { sound: true, vibration: true };

  private shakeItem: ItemId | null = null;
  private shakeUntil = 0;
  // Géométrie recalculée à chaque draw, réutilisée par handleTap
  private px = 0;
  private py = 0;
  private pw = 0;
  private ph = 0;

  // --- contenu défilant
  /** Lignes de l'onglet courant (Sac ou Quêtes), en px CSS depuis le haut de la fenêtre. */
  private readonly rows: Row[] = [];
  /** Hauteur totale du contenu (px CSS), mesurée à la construction. */
  private contentH = 0;
  private rowsTab: Tab | null = null;
  private rowsPw = 0;
  private rowsK = 0;
  private rowsSkinned = false;
  /** Force la reconstruction (ouverture, changement d'onglet). */
  private rowsDirty = true;
  /** Empreintes du contenu : dernière construction, et mesure de l'image courante. */
  private readonly sig: number[] = new Array<number>(SIG_MAX).fill(0);
  private readonly sigNow: number[] = new Array<number>(SIG_MAX).fill(0);
  private sigLen = 0;
  /** États de quêtes lus par les définitions (muté à chaque image). */
  private readonly qsrc: QuestSources = {
    welcome: { stage: "none", kills: 0, shells: 0 },
    voyage: { stage: "none", step: 0, gloutonets: 0, cassonade: 0 },
    capNormandie: { stage: "none", step: 0 },
    capLuxembourg: { stage: "none", step: 0 },
    capDlr: { stage: "none", step: 0, kehrbots: 0, chariots: 0 },
    capAudun: { stage: "none", step: 0 },
    capMajorque: { stage: "none", step: 0 },
    capMoselle: { stage: "none", step: 0 },
    boulangerie: { stage: "none", step: 0 },
    glacier: { stage: "none", step: 0, touristes: 0 },
    inventory: {}
  };
  /** Retrait du texte après chaque marque (repli sans habillage : largeur du glyphe, mesurée à la construction). */
  private readonly markIndent = [0, 0, 0, 0];

  /** Fenêtre de contenu à l'écran (px CSS) et, habillé, ses lignes/colonnes d'interface. */
  private winTop = 0;
  private winBottom = 0;
  private winH = 0;
  /** Bord gauche (px CSS) de la colonne de la barre de défilement : aucun tap d'objet à partir de là. */
  private barX = 0;
  private winTopRow = 0;
  private winBotRow = 0;
  /** Défilement (px CSS, 0 = haut), bornes, vitesse d'inertie (px/s), décalage arrondi réellement dessiné. */
  private scroll = 0;
  private maxScroll = 0;
  private vel = 0;
  private drawOff = 0;
  // Geste en cours
  private ptrId = -1;
  private ptrX0 = 0;
  private ptrY0 = 0;
  private ptrInWindow = false;
  private ptrVoid = false;
  private dragging = false;
  private anchorY = 0;
  private anchorScroll = 0;
  private lastY = 0;
  private lastT = 0;
  private velFresh = false;

  // --- habillage pixel art
  /** Vrai si le cadre pixel art est dessiné à cette image. */
  private skinned = false;
  /** Coin haut-gauche du cadre, en pixels réels ; taille en pixels d'interface. */
  private gx = 0;
  private gy = 0;
  private gw = 0;
  private gh = 0;
  /** Ligne (pixels d'interface) du haut de la tige du séparateur. */
  private sepY = 0;
  private skinCanvas: HTMLCanvasElement | null = null;
  private skinCtx: CanvasRenderingContext2D | null = null;
  private skinW = 0;
  private skinH = 0;
  private skinSep = 0;
  private skinTab = -1;
  /** Facteur d'agrandissement (`UI_PX.k`) de la dernière peinture : les colonnes des pictos en dépendent. */
  private skinK = 0;
  /** Libellés des onglets : largeur mesurée une fois, position CSS par image. */
  private readonly labelW = [0, 0, 0];
  private readonly tabTextX = [0, 0, 0];
  private readonly tabIconCol = [0, 0, 0];
  private tabBaseline = 0;
  private hintWA = 0;
  private hintWB = 0;

  toggle(): void {
    this.open = !this.open;
    // Ouverture comme fermeture : plus de geste ni d'inertie en cours. La
    // position de défilement est gardée (recadrée si le contenu a changé).
    this.ptrId = -1;
    this.dragging = false;
    this.ptrVoid = false;
    this.vel = 0;
    this.rowsDirty = true;
  }

  private setTab(t: Tab): void {
    if (t === this.tab) return;
    this.tab = t;
    this.scroll = 0;
    this.vel = 0;
    this.rowsDirty = true;
  }

  /** Vrai si l'onglet courant défile et que son contenu dépasse la fenêtre. */
  private get scrollable(): boolean {
    return this.tab !== "poulpette" && this.maxScroll > 0;
  }

  private inWindow(x: number, y: number): boolean {
    return this.tab !== "poulpette" && x >= this.px && x <= this.px + this.pw && y >= this.winTop && y < this.winBottom;
  }

  /**
   * Étapes d'un geste (relayées par `TouchControls` en mode `inventory`).
   * Renvoie true à la levée si le geste était un glissé (ou le toucher qui
   * arrête une inertie) : le tap ne doit alors pas être émis.
   */
  pointer(phase: PanelPointerPhase, x: number, y: number, time: number, id: number): boolean {
    if (!this.open) return false;
    if (phase === "down") {
      this.ptrId = id;
      this.ptrX0 = x;
      this.ptrY0 = y;
      this.ptrInWindow = this.inWindow(x, y);
      this.dragging = false;
      // Poser le doigt sur un contenu qui file l'arrête, sans rien toucher
      this.ptrVoid = Math.abs(this.vel) > MIN_VEL;
      this.vel = 0;
      return false;
    }
    if (id !== this.ptrId) return false;
    if (phase === "cancel") {
      this.ptrId = -1;
      this.dragging = false;
      this.ptrVoid = false;
      this.vel = 0;
      return false;
    }
    if (phase === "move") {
      if (!this.dragging) {
        if (Math.hypot(x - this.ptrX0, y - this.ptrY0) <= DRAG_SLOP) return false;
        // Le glissé suit le doigt depuis ce point (la zone morte ne saute pas)
        this.dragging = true;
        this.anchorY = y;
        this.anchorScroll = this.scroll;
        this.velFresh = true;
        this.lastY = y;
        this.lastT = time;
        return false;
      }
      if (this.ptrInWindow && this.scrollable) {
        const raw = this.anchorScroll - (y - this.anchorY);
        const clamped = Math.max(0, Math.min(this.maxScroll, raw));
        this.scroll = clamped;
        const dt = time - this.lastT;
        if (dt > 0) {
          const inst = (-(y - this.lastY) / dt) * 1000;
          // Première mesure : telle quelle (sinon la vitesse démarre de 0 et sous-estime un coup de pouce bref)
          this.vel = this.velFresh ? inst : this.vel + (inst - this.vel) * (dt / (dt + VEL_TAU_MS));
          this.velFresh = false;
          this.lastY = y;
          this.lastT = time;
        }
        if (clamped !== raw) {
          // Contre une borne : le doigt repart de là (pas de course morte au retour)
          this.anchorScroll = clamped;
          this.anchorY = y;
          this.vel = 0;
        }
      }
      return false;
    }
    // up
    const wasDrag = this.dragging || this.ptrVoid;
    if (this.dragging && this.ptrInWindow && this.scrollable && time - this.lastT <= STALE_MS) {
      this.vel = Math.max(-MAX_VEL, Math.min(MAX_VEL, this.vel));
    } else {
      this.vel = 0;
    }
    this.ptrId = -1;
    this.dragging = false;
    this.ptrVoid = false;
    return wasDrag;
  }

  /** Molette de la souris : défilement direct, sans inertie. */
  wheel(deltaY: number, deltaMode: number): void {
    if (!this.open || !this.scrollable) return;
    const d = deltaMode === 1 ? deltaY * WHEEL_LINE : deltaMode === 2 ? deltaY * this.winH : deltaY;
    this.scroll = Math.max(0, Math.min(this.maxScroll, this.scroll + d));
    this.vel = 0;
  }

  /** Inertie du défilement, au pas de temps du jeu (dt en secondes). */
  update(dt: number): void {
    if (this.vel === 0 || this.dragging) return;
    if (!this.scrollable) {
      this.vel = 0;
      return;
    }
    this.scroll += this.vel * dt;
    if (this.scroll <= 0) {
      this.scroll = 0;
      this.vel = 0;
    } else if (this.scroll >= this.maxScroll) {
      this.scroll = this.maxScroll;
      this.vel = 0;
    } else {
      this.vel *= Math.exp(-FRICTION * dt);
      if (Math.abs(this.vel) < MIN_VEL) this.vel = 0;
    }
  }

  /** Gère un tap écran quand le panneau est ouvert. */
  handleTap(x: number, y: number): void {
    if (!this.open) return;
    const tabH = 36;
    // Onglets
    if (y >= this.py && y <= this.py + tabH && x >= this.px && x <= this.px + this.pw) {
      const idx = Math.floor(((x - this.px) / this.pw) * TABS.length);
      this.setTab(TABS[Math.max(0, Math.min(TABS.length - 1, idx))]);
      return;
    }
    // Réglages en bas de l'onglet Poulpette
    if (this.tab === "poulpette") {
      const rowH = 30;
      const y0 = this.py + this.ph - 2 * rowH - 26;
      if (x >= this.px && x <= this.px + this.pw) {
        if (y >= y0 && y < y0 + rowH) this.onToggleSetting?.("sound");
        else if (y >= y0 + rowH && y < y0 + 2 * rowH) this.onToggleSetting?.("vibration");
      }
      return;
    }
    // Objets du Sac : la zone de tap d'une rangée suit son décalage à l'écran,
    // et rien hors de la fenêtre de contenu n'est tapable.
    // Sur la colonne de la barre de défilement (contenu qui défile), aucun tap d'objet.
    if (this.tab === "sac" && this.inWindow(x, y) && !(this.scrollable && x >= this.barX)) {
      const rel = y - this.winTop + this.drawOff;
      const rows = this.rows;
      for (let i = 0; i < rows.length; i++) {
        const r = rows[i];
        if (r.kind !== ROW_ITEM || rel < r.top || rel >= r.top + ITEM_TAP_H) continue;
        const id = r.id!;
        const consumed = this.onConsume?.(id) ?? false;
        if (!consumed) {
          this.shakeItem = id;
          this.shakeUntil = performance.now() + 300;
        }
        return;
      }
    }
  }

  draw(
    ctx: CanvasRenderingContext2D,
    width: number,
    height: number,
    inventory: Inventory,
    player: Player,
    welcome: WelcomeQuest,
    voyage: VoyageQuest,
    capNormandie: NormandyQuest,
    capLuxembourg: LuxembourgQuest,
    capDlr: DlrQuest,
    capAudun: AudunQuest,
    capMajorque: MajorqueQuest,
    capMoselle: MoselleQuest,
    boulangerie: BoulangerieQuest,
    glacier: GlacierQuest,
    sprites?: SpriteBank
  ): void {
    if (!this.open) return;
    this.pw = Math.min(460, width - 60);
    this.ph = Math.min(280, height - 40);
    this.px = (width - this.pw) / 2;
    this.py = (height - this.ph) / 2;
    const { px: x, py: y, pw: w, ph: h } = this;
    const tabH = 36;

    this.skinned = this.drawSkin(ctx, sprites);
    if (!this.skinned) {
      ctx.fillStyle = "rgba(20,25,50,0.94)";
      ctx.strokeStyle = "#ffffff";
      ctx.lineWidth = 2;
      ctx.beginPath();
      ctx.roundRect(x, y, w, h, 10);
      ctx.fill();
      ctx.stroke();
    }

    // Onglets (libellés : texte du code, sur l'onglet dessiné)
    ctx.font = FONT_TAB;
    for (let i = 0; i < TABS.length; i++) {
      const t = TABS[i];
      const active = t === this.tab;
      if (this.skinned) {
        ctx.fillStyle = active ? TEXT_GOLD : TEXT_ON_LEATHER;
        ctx.textAlign = "left";
        ctx.fillText(TAB_LABELS[t], this.tabTextX[i], this.tabBaseline);
        continue;
      }
      const tx = x + (w / TABS.length) * i;
      const tw = w / TABS.length;
      if (active) {
        ctx.fillStyle = "rgba(255,255,255,0.14)";
        ctx.beginPath();
        ctx.roundRect(tx + 3, y + 3, tw - 6, tabH - 4, 7);
        ctx.fill();
      }
      ctx.fillStyle = active ? TEXT_GOLD : "rgba(255,255,255,0.7)";
      ctx.textAlign = "center";
      ctx.fillText(TAB_LABELS[t], tx + tw / 2, y + 25);
    }
    if (!this.skinned) {
      ctx.strokeStyle = "rgba(255,255,255,0.3)";
      ctx.beginPath();
      ctx.moveTo(x + 8, y + tabH + 2);
      ctx.lineTo(x + w - 8, y + tabH + 2);
      ctx.stroke();
    }

    // Fenêtre de contenu, puis contenu (mesuré/mis en cache si besoin)
    this.layoutWindow();
    if (this.tab !== "poulpette") {
      this.ensureRows(ctx, inventory, welcome, voyage, capNormandie, capLuxembourg, capDlr, capAudun, capMajorque, capMoselle, boulangerie, glacier);
      this.maxScroll = Math.max(0, this.contentH - this.winH);
      if (this.scroll > this.maxScroll) this.scroll = this.maxScroll;
      if (this.scroll < 0) this.scroll = 0;
      // Décalage dessiné : entier de pixels d'interface (habillé) ou de pixels CSS
      this.drawOff = this.skinned
        ? (Math.round((this.scroll * UI_PX.dpr) / UI_PX.k) * UI_PX.k) / UI_PX.dpr
        : Math.round(this.scroll);
    } else {
      this.maxScroll = 0;
      this.drawOff = 0;
    }

    // Contenu : jamais par-dessus le cadre ni le rappel de fermeture. Un seul clip.
    ctx.save();
    ctx.beginPath();
    if (this.skinned) {
      const k = UI_PX.k;
      const d = UI_PX.dpr;
      const cx = (this.gx + FRAME_INNER * k) / d;
      const cw = ((this.gw - 2 * FRAME_INNER) * k) / d;
      if (this.tab === "poulpette") {
        // Contenu fixe : tout l'intérieur du cadre (les réglages descendent près du bas)
        ctx.rect(cx, (this.gy + (this.sepY + WIN_TOP_ROWS) * k) / d, cw, ((this.gh - this.sepY - WIN_TOP_ROWS - 9) * k) / d);
      } else {
        ctx.rect(cx, this.winTop, cw, this.winH);
      }
    } else if (this.tab === "poulpette") {
      ctx.rect(x + 4, this.winTop, w - 8, y + h - 4 - this.winTop);
    } else {
      ctx.rect(x + 4, this.winTop, w - 8, this.winH);
    }
    ctx.clip();
    if (this.tab === "poulpette") this.drawStats(ctx, player, sprites);
    else this.drawRows(ctx, sprites);
    ctx.restore();

    if (this.scrollable) this.drawScrollbar(ctx);
    this.drawCloseHint(ctx, sprites);
  }

  /** Fenêtre de contenu (écran, px CSS) : sous le séparateur, au-dessus du rappel de fermeture. */
  private layoutWindow(): void {
    if (this.skinned) {
      const k = UI_PX.k;
      const d = UI_PX.dpr;
      this.winTopRow = this.sepY + WIN_TOP_ROWS;
      this.winBotRow = this.rowOf(this.py + this.ph - WIN_BOTTOM_MARGIN);
      this.winTop = (this.gy + this.winTopRow * k) / d;
      this.winBottom = (this.gy + this.winBotRow * k) / d;
    } else {
      this.winTop = this.py + 42;
      this.winBottom = this.py + this.ph - WIN_BOTTOM_MARGIN;
    }
    this.winH = Math.max(0, this.winBottom - this.winTop);
    // Colonne de la barre (marge de 6 px CSS pour le pouce)
    this.barX = (this.skinned ? (this.gx + (this.gw - BAR_RIGHT) * UI_PX.k) / UI_PX.dpr : this.px + this.pw - 14) - 6;
  }

  // ------------------------------------------------------------ habillage

  /** Ligne / colonne (pixels d'interface, repère du cadre) d'une position CSS. */
  private rowOf(cssY: number): number {
    return Math.round((cssY * UI_PX.dpr - this.gy) / UI_PX.k);
  }

  private colOf(cssX: number): number {
    return Math.round((cssX * UI_PX.dpr - this.gx) / UI_PX.k);
  }

  /**
   * Cadre, séparateur et onglets : peints une fois à 1:1 dans une toile de
   * travail (bords à motif répété, pas étirables), repeints seulement si la
   * taille, la densité ou l'onglet actif changent ; puis agrandis d'un
   * facteur entier en un seul `drawImage`. Renvoie false sans les planches.
   */
  private drawSkin(ctx: CanvasRenderingContext2D, sprites?: SpriteBank): boolean {
    const frameImg = sprites?.image("ui_frame");
    const tabImg = sprites?.image("ui_tab");
    const divImg = sprites?.image("ui_divider");
    if (!frameImg || !tabImg || !divImg) return false;
    const { k, dpr, css } = UI_PX;

    const W = snapFrameLen(uiLen(this.pw), FRAME_CORNER, FRAME_PERIOD);
    const H = snapFrameLen(uiLen(this.ph), FRAME_CORNER, FRAME_PERIOD);
    this.gw = W;
    this.gh = H;
    this.gx = Math.round((this.px + this.pw / 2) * dpr - (W * k) / 2);
    this.gy = Math.round((this.py + this.ph / 2) * dpr - (H * k) / 2);
    // Tige du séparateur à l'ancienne ligne de séparation (38 px CSS sous le haut)
    this.sepY = this.rowOf(this.py + 38);

    // Libellés : mesurés une fois (police fixe)
    if (this.labelW[0] === 0) {
      ctx.font = FONT_TAB;
      for (let i = 0; i < TABS.length; i++) this.labelW[i] = ctx.measureText(TAB_LABELS[TABS[i]]).width;
    }
    // Onglets : trois parts égales de la largeur intérieure ; picto
    // et libellé centrés ensemble sur l'onglet.
    const span = W - 2 * TABS_INSET;
    for (let i = 0; i < TABS.length; i++) {
      const a = TABS_INSET + Math.round((i * span) / 3);
      const b = TABS_INSET + Math.round(((i + 1) * span) / 3);
      const centerCss = (this.gx + ((a + b) / 2) * k) / dpr;
      const groupW = ICON * css + 5 + this.labelW[i];
      const iconCol = Math.round(((centerCss - groupW / 2) * dpr - this.gx) / k);
      this.tabIconCol[i] = iconCol;
      this.tabTextX[i] = (this.gx + (iconCol + ICON) * k) / dpr + 5;
    }
    this.tabBaseline = (this.gy + (this.sepY - 11.5) * k) / dpr + 5.5;

    const tabIdx = TABS.indexOf(this.tab);
    if (
      !this.skinCanvas ||
      W !== this.skinW ||
      H !== this.skinH ||
      this.sepY !== this.skinSep ||
      tabIdx !== this.skinTab ||
      k !== this.skinK
    ) {
      this.paintSkin(frameImg, tabImg, divImg, sprites?.image("ui_tab_icons") ?? null, W, H, tabIdx);
    }
    uiBegin(ctx);
    ctx.drawImage(this.skinCanvas!, 0, 0, W, H, this.gx, this.gy, W * k, H * k);
    uiEnd(ctx);
    return true;
  }

  /** Repeint la toile de travail (hors de la boucle chaude : sur changement seulement). */
  private paintSkin(
    frameImg: HTMLImageElement,
    tabImg: HTMLImageElement,
    divImg: HTMLImageElement,
    iconImg: HTMLImageElement | null,
    W: number,
    H: number,
    tabIdx: number
  ): void {
    if (!this.skinCanvas) {
      this.skinCanvas = document.createElement("canvas");
      this.skinCtx = this.skinCanvas.getContext("2d");
    }
    const c = this.skinCtx!;
    this.skinCanvas.width = W;
    this.skinCanvas.height = H;
    c.imageSmoothingEnabled = false;
    c.clearRect(0, 0, W, H);
    this.skinW = W;
    this.skinH = H;
    this.skinSep = this.sepY;
    this.skinTab = tabIdx;
    this.skinK = UI_PX.k;

    paintNineTiled(c, frameImg, 40, 40, FRAME_CORNER, W, H);
    // Séparateur : tige de laiton (lignes 1-3 du sprite) sur `sepY`
    paintHTiled(c, divImg, 0, DIV_W, DIV_H, DIV_CAP, DIVIDER_INSET, this.sepY - 1, W - 2 * DIVIDER_INSET);
    // Onglets : les inactifs d'abord, l'actif par-dessus (il couvre la tige)
    const span = W - 2 * TABS_INSET;
    const top = this.sepY - (TAB_H - 3);
    for (let pass = 0; pass < 2; pass++) {
      for (let i = 0; i < TABS.length; i++) {
        const active = i === tabIdx;
        if (active !== (pass === 1)) continue;
        const a = TABS_INSET + Math.round((i * span) / 3) + (i === 0 ? 0 : 2);
        const b = TABS_INSET + Math.round(((i + 1) * span) / 3) - (i === TABS.length - 1 ? 0 : 1);
        paintHTiled(c, tabImg, active ? TAB_W : 0, TAB_W, TAB_H, TAB_CAP, a, top, b - a);
      }
    }
    if (iconImg) {
      for (let i = 0; i < TABS.length; i++) {
        c.drawImage(iconImg, i * ICON, 0, ICON, ICON, this.tabIconCol[i], this.sepY - 17, ICON, ICON);
      }
    }
  }

  /** Marque de liste (puce, coche…) centrée sur la hauteur d'un texte de 13 px. */
  private drawMark(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, mark: number, cssX: number, baseline: number): boolean {
    if (!this.skinned || !sprites?.image("ui_marks")) return false;
    const col = this.colOf(cssX);
    const row = this.rowOf(baseline - 4.5) - 5;
    uiBegin(ctx);
    uiBlit(ctx, sprites, "ui_marks", mark, this.gx + col * UI_PX.k, this.gy + row * UI_PX.k);
    uiEnd(ctx);
    return true;
  }


  /** « toucher [sac] pour fermer » : mini-sac dessiné (les émojis dépendent de la police). */
  private drawCloseHint(ctx: CanvasRenderingContext2D, sprites?: SpriteBank): void {
    const { px: x, py: y, pw: w, ph: h } = this;
    ctx.fillStyle = "rgba(255,255,255,0.5)";
    ctx.font = FONT_HINT;
    if (!this.skinned || !sprites?.image("ui_tab_icons")) {
      ctx.textAlign = "center";
      ctx.fillText(BAG_CLOSE_FALLBACK, x + w / 2, y + h - 10);
      return;
    }
    if (this.hintWA === 0) {
      this.hintWA = ctx.measureText(HINT_A).width;
      this.hintWB = ctx.measureText(HINT_B).width;
    }
    const gap = 5;
    const iconW = ICON * UI_PX.css;
    const baseline = y + h - 15;
    const x0 = x + w / 2 - (this.hintWA + gap + iconW + gap + this.hintWB) / 2;
    ctx.textAlign = "left";
    ctx.fillStyle = "rgba(244,230,195,0.7)";
    ctx.fillText(HINT_A, x0, baseline);
    const col = this.colOf(x0 + this.hintWA + gap);
    const row = this.rowOf(baseline - 4) - ICON / 2;
    uiBegin(ctx);
    uiBlit(ctx, sprites, "ui_tab_icons", 0, this.gx + col * UI_PX.k, this.gy + row * UI_PX.k);
    uiEnd(ctx);
    ctx.fillText(HINT_B, (this.gx + (col + ICON) * UI_PX.k) / UI_PX.dpr + gap, baseline);
  }

  // ------------------------------------------------------------ contenu défilant

  /**
   * Reconstruit la liste de lignes si quelque chose a changé (ouverture,
   * onglet, taille, habillage, quantités du Sac, état d'une quête) ; sinon ne
   * fait que comparer quelques nombres, sans allocation.
   */
  private ensureRows(
    ctx: CanvasRenderingContext2D,
    inventory: Inventory,
    welcome: WelcomeQuest,
    voyage: VoyageQuest,
    capNormandie: NormandyQuest,
    capLuxembourg: LuxembourgQuest,
    capDlr: DlrQuest,
    capAudun: AudunQuest,
    capMajorque: MajorqueQuest,
    capMoselle: MoselleQuest,
    boulangerie: BoulangerieQuest,
    glacier: GlacierQuest
  ): void {
    const q = this.qsrc;
    q.welcome = welcome;
    q.voyage = voyage;
    q.capNormandie = capNormandie;
    q.capLuxembourg = capLuxembourg;
    q.capDlr = capDlr;
    q.capAudun = capAudun;
    q.capMajorque = capMajorque;
    q.capMoselle = capMoselle;
    q.boulangerie = boulangerie;
    q.glacier = glacier;
    q.inventory = inventory;

    // Empreinte du contenu de l'onglet courant
    const now = this.sigNow;
    let n = 0;
    if (this.tab === "sac") {
      for (let s = 0; s < BAG_SECTIONS.length; s++) {
        const items = BAG_SECTIONS[s].items;
        for (let i = 0; i < items.length && n < SIG_MAX; i++) now[n++] = inventory[items[i]] ?? 0;
      }
    } else {
      for (let i = 0; i < QUEST_DEFS.length && n < SIG_MAX; i++) now[n++] = QUEST_DEFS[i].key(q);
    }
    let changed =
      this.rowsDirty ||
      this.rowsTab !== this.tab ||
      this.rowsPw !== this.pw ||
      this.rowsK !== UI_PX.k ||
      this.rowsSkinned !== this.skinned ||
      this.sigLen !== n;
    for (let i = 0; !changed && i < n; i++) changed = now[i] !== this.sig[i];
    if (!changed) return;

    for (let i = 0; i < n; i++) this.sig[i] = now[i];
    this.sigLen = n;
    this.rowsDirty = false;
    this.rowsTab = this.tab;
    this.rowsPw = this.pw;
    this.rowsK = UI_PX.k;
    this.rowsSkinned = this.skinned;
    this.rows.length = 0;
    if (this.tab === "sac") this.buildBag(inventory);
    else this.buildQuests(ctx);
  }

  private pushText(base: number, text: string, font: string, color: string, mark: number, x: number): void {
    const glyph = mark >= 0 ? MARK_GLYPH[mark] : "";
    this.rows.push({
      kind: ROW_TEXT,
      top: base - 15,
      h: 21,
      base: 15,
      x,
      text,
      fallback: glyph === "" ? text : `${glyph} ${text}`,
      mark,
      font,
      color,
      id: null,
      legendary: false,
      extra: ""
    });
  }

  /** Sac : sections de `BAG_SECTIONS` (en-tête éventuel, puis une rangée par objet possédé). */
  private buildBag(inventory: Inventory): void {
    let y = PAD_TOP_ITEMS;
    let any = false;
    for (let s = 0; s < BAG_SECTIONS.length; s++) {
      const sec = BAG_SECTIONS[s];
      let owned = 0;
      for (let i = 0; i < sec.items.length; i++) if ((inventory[sec.items[i]] ?? 0) > 0) owned++;
      if (owned === 0) continue;
      any = true;
      if (sec.title !== null) {
        y += SECTION_GAP;
        this.pushText(y + 12, sec.title, FONT_HEADER, TEXT_GOLD, MARK_SPARKLE, TEXT_LEFT);
        y += SECTION_HEADER_H;
      }
      for (let i = 0; i < sec.items.length; i++) {
        const id = sec.items[i];
        const qty = inventory[id] ?? 0;
        if (qty <= 0) continue;
        const def = ITEMS[id];
        this.rows.push({
          kind: ROW_ITEM,
          top: y,
          h: ITEM_STEP - 4,
          base: 19,
          x: 0,
          text: bagItemLine(def.name, qty),
          fallback: "",
          mark: -1,
          font: FONT_BODY,
          color: TEXT_WHITE,
          id,
          legendary: sec.legendary,
          extra: def.heal === 0 ? "" : def.heal === -1 ? BAG_HEAL_ALL : bagHealAmount(def.heal)
        });
        y += ITEM_STEP;
      }
    }
    if (!any) {
      // Sac vide : un simple message
      this.pushText(27, BAG_EMPTY, FONT_BODY, TEXT_DIM, -1, TEXT_LEFT);
      this.contentH = 0;
      return;
    }
    this.contentH = y + PAD_BOTTOM - (ITEM_STEP - ITEM_TAP_H);
  }

  /**
   * Journal : une entrée par quête visible de `QUEST_DEFS`. Les libellés trop
   * longs pour la largeur du panneau se replient sur plusieurs lignes.
   */
  private buildQuests(ctx: CanvasRenderingContext2D): void {
    const s = this.qsrc;
    // Retrait du texte après la marque : sprite (pixels d'interface) ou glyphe de repli
    ctx.font = FONT_STEP;
    for (let m = 0; m < MARK_GLYPH.length; m++) {
      this.markIndent[m] = this.skinned ? MARK * UI_PX.css + 3 : ctx.measureText(`${MARK_GLYPH[m]} `).width;
    }
    let b = Q_FIRST_BASE;
    let last = b;
    let any = false;
    for (let q = 0; q < QUEST_DEFS.length; q++) {
      const def = QUEST_DEFS[q];
      if (!def.visible(s)) continue;
      any = true;
      if (def.finished(s)) {
        this.pushText(b, def.title, FONT_TITLE, TEXT_DONE, MARK_CHECK, TEXT_LEFT);
        last = b;
        b += Q_DONE_STEP;
        continue;
      }
      this.pushText(b, def.title, FONT_TITLE, TEXT_GOLD, -1, TEXT_LEFT);
      last = b;
      b += Q_HEAD_STEP;
      // N'affiche que les étapes atteintes, pour ne pas spoiler
      const shown = Math.min(def.steps.length, def.shown(s));
      for (let i = 0; i < shown; i++) {
        const step = def.steps[i];
        const done = step.done(s);
        const label = typeof step.label === "string" ? step.label : step.label(s);
        b = this.pushWrapped(ctx, label, done ? TEXT_SUCCESS : TEXT_WHITE, done ? MARK_CHECK : MARK_BULLET, b);
        last = b;
        b += Q_STEP;
      }
      const hint = def.next ? def.next(s) : null;
      if (hint) {
        b = this.pushWrapped(ctx, hint, TEXT_GOLD, MARK_ARROW, b);
        last = b;
        b += Q_STEP;
      }
      b += Q_GAP;
    }
    if (!any) {
      this.pushText(Q_FIRST_BASE, Q.QUESTS_NONE, FONT_BODY, TEXT_DIM, -1, TEXT_LEFT);
      this.pushText(Q_FIRST_BASE + 26, Q.QUESTS_START_HINT, FONT_BODY, TEXT_DIM, -1, TEXT_LEFT);
      last = Q_FIRST_BASE + 26;
    }
    this.contentH = last + PAD_BOTTOM + 4;
  }

  /**
   * Ligne d'étape (marque puis texte) repliée sur `maxW` ; les lignes de suite
   * s'alignent sous le texte. Renvoie la ligne de base de la dernière ligne.
   */
  private pushWrapped(ctx: CanvasRenderingContext2D, text: string, color: string, mark: number, base: number): number {
    ctx.font = FONT_STEP;
    const indent = this.markIndent[mark];
    const maxW = this.pw - TEXT_LEFT - TEXT_RIGHT_MARGIN - indent;
    const words = text.split(" ");
    let line = "";
    let b = base;
    let first = true;
    for (let i = 0; i < words.length; i++) {
      const cand = line === "" ? words[i] : `${line} ${words[i]}`;
      if (line !== "" && ctx.measureText(cand).width > maxW) {
        this.pushStepLine(line, color, first ? mark : -1, b, indent);
        first = false;
        b += Q_WRAP_STEP;
        line = words[i];
      } else {
        line = cand;
      }
    }
    this.pushStepLine(line, color, first ? mark : -1, b, indent);
    return b;
  }

  private pushStepLine(text: string, color: string, mark: number, base: number, indent: number): void {
    this.pushText(base, text, FONT_STEP, color, mark, mark >= 0 ? TEXT_LEFT : TEXT_LEFT + indent);
  }

  /** Dessine les lignes visibles de la liste (culling), décalées du défilement. */
  private drawRows(ctx: CanvasRenderingContext2D, sprites?: SpriteBank): void {
    const rows = this.rows;
    const dpr = UI_PX.dpr;
    const origin = this.winTop - this.drawOff;
    const slotH = Math.min(26, Math.floor(ITEM_STEP / UI_PX.css) - 3);
    const markW = MARK * UI_PX.css + 3;
    ctx.textAlign = "left";
    for (let i = 0; i < rows.length; i++) {
      const r = rows[i];
      const top = origin + r.top;
      if (top + r.h < this.winTop || top > this.winBottom) continue;
      if (r.kind === ROW_ITEM) {
        this.drawItemRow(ctx, r, top, slotH, sprites);
        continue;
      }
      // Ligne de base calée sur un pixel réel : texte net au repos comme en défilement
      const base = Math.round((top + r.base) * dpr) / dpr;
      const x = this.px + r.x;
      ctx.font = r.font;
      ctx.fillStyle = r.color;
      ctx.textAlign = "left";
      if (r.mark < 0) ctx.fillText(r.text, x, base);
      else if (this.drawMark(ctx, sprites, r.mark, x, base)) ctx.fillText(r.text, x + markW, base);
      else ctx.fillText(r.fallback, x, base);
    }
  }

  /** Une rangée d'objet (case, icône, nom × quantité, soin éventuel), dont le haut est à `ry` (écran). */
  private drawItemRow(ctx: CanvasRenderingContext2D, r: Row, ry: number, slotH: number, sprites?: SpriteBank): void {
    const { px: x, pw: w } = this;
    const id = r.id!;
    // Case de la rangée (creux dans la toile ; bord de laiton si légendaire)
    if (this.skinned && sprites?.image("ui_slot")) {
      const k = UI_PX.k;
      const top = this.rowOf(ry + 14) - (slotH >> 1);
      // Avec la barre de défilement, la case s'arrête avant elle
      const slotW = this.gw - (this.scrollable ? 24 : 20);
      uiBegin(ctx);
      uiSlice(ctx, sprites, "ui_slot", r.legendary ? 1 : 0, this.gx + 10 * k, this.gy + top * k, slotW, slotH, 6, 6);
      uiEnd(ctx);
    }
    const now = performance.now();
    let shakeX = 0;
    if (this.shakeItem === id && now < this.shakeUntil) {
      shakeX = Math.sin(now / 18) * 3;
    }
    // Icône de l'objet (centrée sur la pastille), sinon pastille placeholder
    if (!sprites?.draw(ctx, ITEM_SPRITES[id], 0, x + 32 + shakeX, ry + 14)) {
      ctx.fillStyle = ITEMS[id].color;
      ctx.beginPath();
      ctx.roundRect(x + 22 + shakeX, ry + 4, 20, 20, 5);
      ctx.fill();
    }
    ctx.fillStyle = TEXT_WHITE;
    ctx.font = FONT_BODY;
    ctx.textAlign = "left";
    ctx.fillText(r.text, x + 54, ry + 19);
    if (r.extra !== "") {
      ctx.fillStyle = "rgba(140,230,150,0.9)";
      ctx.font = "12px monospace";
      ctx.textAlign = "right";
      ctx.fillText(r.extra, x + w - 22, ry + 19);
    }
  }

  /**
   * Barre de défilement, à droite de la fenêtre : rail de laiton, pouce crème
   * de hauteur proportionnelle, flèches (or s'il reste du contenu de ce côté,
   * laiton sombre sinon). Rectangles en pixels d'interface entiers, sans alpha
   * partiel. Repli vectoriel simple sans le cadre pixel art.
   */
  private drawScrollbar(ctx: CanvasRenderingContext2D): void {
    const frac = this.maxScroll > 0 ? this.scroll / this.maxScroll : 0;
    if (!this.skinned) {
      const bx = this.px + this.pw - 14;
      const by = this.winTop + 6;
      const bh = this.winH - 12;
      if (bh < 12) return;
      ctx.fillStyle = "rgba(255,255,255,0.2)";
      ctx.fillRect(bx, by, 6, bh);
      const th = Math.max(16, (bh * this.winH) / this.contentH);
      ctx.fillStyle = "rgba(255,255,255,0.65)";
      ctx.fillRect(bx, by + (bh - th) * frac, 6, th);
      return;
    }
    const k = UI_PX.k;
    const top = this.winTopRow;
    const bot = this.winBotRow;
    const railTop = top + 6;
    const railH = bot - 6 - railTop;
    if (railH < BAR_THUMB_MIN + 4) return;
    const x0 = this.gx + (this.gw - BAR_RIGHT) * k;
    const gy = this.gy;

    uiBegin(ctx);
    // Rail : contour prune, intérieur de laiton
    ctx.fillStyle = BAR_OUTLINE;
    ctx.fillRect(x0, (gy + (railTop) * k), BAR_W * k, railH * k);
    ctx.fillStyle = BAR_RAIL;
    ctx.fillRect(x0 + k, (gy + (railTop + 1) * k), (BAR_W - 2) * k, (railH - 2) * k);
    // Pouce : hauteur proportionnelle à la part visible, position à l'entier près
    const inner = railH - 2;
    const thumbH = Math.min(inner, Math.max(BAR_THUMB_MIN, Math.round((inner * this.winH) / this.contentH)));
    const thumbY = railTop + 1 + Math.round((inner - thumbH) * frac);
    const tx = x0 + k;
    ctx.fillStyle = BAR_THUMB;
    ctx.fillRect(tx, (gy + (thumbY) * k), 3 * k, thumbH * k);
    ctx.fillStyle = BAR_THUMB_LIGHT; // lumière en haut à gauche
    ctx.fillRect(tx, (gy + (thumbY) * k), 3 * k, k);
    ctx.fillRect(tx, (gy + (thumbY) * k), k, thumbH * k);
    ctx.fillStyle = BAR_THUMB_SHADE; // ombre en bas à droite
    ctx.fillRect(tx + 2 * k, (gy + (thumbY + 1) * k), k, (thumbH - 1) * k);
    ctx.fillRect(tx + k, (gy + (thumbY + thumbH - 1) * k), 2 * k, k);
    // Flèches : triangles de 3 lignes (1, 3, 5 colonnes)
    ctx.fillStyle = this.scroll > 0.5 ? BAR_ARROW_ON : BAR_RAIL;
    for (let i = 0; i < 3; i++) ctx.fillRect(x0 + (2 - i) * k, (gy + (top + 2 + i) * k), (1 + 2 * i) * k, k);
    ctx.fillStyle = this.scroll < this.maxScroll - 0.5 ? BAR_ARROW_ON : BAR_RAIL;
    for (let i = 0; i < 3; i++) ctx.fillRect(x0 + i * k, (gy + (bot - 5 + i) * k), (5 - 2 * i) * k, k);
    uiEnd(ctx);
  }

  // ------------------------------------------------------------ onglet Poulpette
  private drawStats(ctx: CanvasRenderingContext2D, player: Player, sprites?: SpriteBank): void {
    const { px: x, py: y, pw: w } = this;
    const s = statsForLevel(player.level);
    let ly = y + 36 + 30;
    ctx.textAlign = "left";
    ctx.fillStyle = TEXT_GOLD;
    ctx.font = "bold 17px monospace";
    ctx.fillText(statsLevel(player.level), x + 24, ly);

    // Barre d'XP
    ly += 16;
    const barW = w - 48;
    if (player.level >= LEVEL_CAP) {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "13px monospace";
      ctx.fillText(STATS_LEVEL_MAX, x + 24, ly + 12);
    } else {
      const prev = xpForLevel(player.level);
      const next = xpForLevel(player.level + 1);
      const frac = Math.max(0, Math.min(1, (player.xp - prev) / (next - prev)));
      if (this.skinned && sprites?.image("ui_bar")) {
        // Cadre de laiton, puis remplissage en 3 tranches sur la largeur
        // remplie (8 pixels minimum : les deux bouts arrondis).
        const k = UI_PX.k;
        const bw = Math.max(8, uiLen(barW));
        const bx = this.gx + this.colOf(x + 24) * k;
        const by = this.gy + this.rowOf(ly) * k;
        uiBegin(ctx);
        uiSlice(ctx, sprites, "ui_bar", 0, bx, by, bw, 10, 4, 0);
        if (frac > 0) uiSlice(ctx, sprites, "ui_bar", 1, bx, by, 8 + Math.round((bw - 8) * frac), 10, 4, 0);
        uiEnd(ctx);
      } else {
        ctx.fillStyle = "rgba(255,255,255,0.15)";
        ctx.beginPath();
        ctx.roundRect(x + 24, ly, barW, 12, 6);
        ctx.fill();
        ctx.fillStyle = "#78c8ff";
        ctx.beginPath();
        ctx.roundRect(x + 24, ly, Math.max(6, barW * frac), 12, 6);
        ctx.fill();
      }
      ctx.fillStyle = "rgba(255,255,255,0.8)";
      ctx.font = "12px monospace";
      ctx.fillText(statsXp(player.xp, next), x + 24, ly + 26);
    }

    ly += 46;
    ctx.fillStyle = "#ffffff";
    ctx.font = "15px monospace";
    const bonus = player.maxHp - s.maxHp;
    const bonusText = bonus > 0 ? statsHouseBonus(bonus) : "";
    if (this.skinned && sprites?.image("ui_heart")) {
      // Petit cœur pixel art (`ui_heart`, 15×14) à la place du glyphe ♥
      const head = statsMaxHpLabel(player.maxHp);
      const hx = x + 24 + ctx.measureText(head).width;
      ctx.fillText(head, x + 24, ly);
      const col = this.colOf(hx);
      const row = this.rowOf(ly - 5) - 7;
      uiBegin(ctx);
      uiBlit(ctx, sprites, "ui_heart", 0, this.gx + col * UI_PX.k, this.gy + row * UI_PX.k);
      uiEnd(ctx);
      if (bonusText) ctx.fillText(bonusText, (this.gx + (col + 15) * UI_PX.k) / UI_PX.dpr, ly);
    } else {
      ctx.fillText(statsMaxHpLabelFallback(player.maxHp, bonusText), x + 24, ly);
    }
    ctx.fillText(statsForce(s.force), x + 24, ly + 24);
    ctx.fillText(statsSpeed(s.speed), x + 24, ly + 48);

    // Réglages son / vibrations (tapables, aucun bouton permanent ajouté)
    const rowH = 30;
    const y0 = this.py + this.ph - 2 * rowH - 26;
    const toggles = this.skinned && !!sprites?.image("ui_toggle");
    ctx.font = "14px monospace";
    for (let i = 0; i < 2; i++) {
      const label = i === 0 ? SETTING_SOUND : SETTING_VIBRATION;
      const on = i === 0 ? this.settings.sound : this.settings.vibration;
      const ry = y0 + i * rowH;
      ctx.fillStyle = "rgba(255,255,255,0.85)";
      ctx.textAlign = "left";
      ctx.fillText(label, x + 24, ry + 20);
      if (toggles) {
        // Interrupteur : piste verte et bouton à droite = activé
        const k = UI_PX.k;
        const col = this.colOf(x + w - 24) - TOGGLE_W;
        const row = this.rowOf(ry + 15) - TOGGLE_H / 2;
        uiBegin(ctx);
        uiBlit(ctx, sprites, "ui_toggle", on ? 1 : 0, this.gx + col * k, this.gy + row * k);
        uiEnd(ctx);
      } else {
        ctx.fillStyle = on ? "rgba(140,230,150,0.95)" : "rgba(255,255,255,0.4)";
        ctx.textAlign = "right";
        ctx.fillText(on ? SETTING_ON : SETTING_OFF, x + w - 24, ry + 20);
      }
    }
  }
}
