import { ITEMS, type Inventory, type ItemId } from "../items";
import { LEVEL_CAP, statsForLevel, xpForLevel } from "../stats";
import type { Player } from "../entities/Player";
import type { LuxembourgQuest, NormandyQuest, VoyageQuest, WelcomeQuest } from "../save/SaveManager";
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

type Tab = "sac" | "poulpette" | "quetes";

const TAB_LABELS: Record<Tab, string> = {
  sac: "Sac",
  poulpette: "Poulpette",
  quetes: "Quêtes"
};
const TABS: Tab[] = ["sac", "poulpette", "quetes"];

/** Ordre d'affichage des objets courants dans le Sac. */
const ITEM_ORDER: ItemId[] = ["beignet", "coquillage", "cassonade", "cle_appartement"];

/** Ordre d'affichage des objets légendaires, dans leur propre section du Sac. */
const LEGENDARY_ORDER: ItemId[] = ["dst_math", "terrine"];

/** Icône de chaque objet ; sans planche livrée, la pastille de couleur reste. */
const ITEM_SPRITES: Record<ItemId, SpriteId> = {
  coquillage: "item_coquillage",
  beignet: "item_beignet",
  cassonade: "item_cassonade",
  dst_math: "item_dst_math",
  terrine: "item_terrine",
  cle_appartement: "item_cle_appartement"
};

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
/** Couleurs du texte sur l'habillage (onglet actif : or ; inactif, sur cuir : fil crème). */
const TEXT_GOLD = "#ffd76a";
const TEXT_ON_LEATHER = "#f4e6c3";
const TEXT_SUCCESS = "rgba(140,230,150,0.95)";
const FONT_TAB = "bold 15px monospace";
const FONT_HINT = "11px monospace";
const HINT_A = "toucher";
const HINT_B = "pour fermer";

/** Espacement des lignes de l'onglet Quêtes (px CSS) : normal, ou resserré si la liste toucherait le rappel de fermeture. */
interface QuestSpacing {
  /** Quête terminée (une ligne). */
  done: number;
  /** Titre de quête -> première étape. */
  head: number;
  /** Étape -> étape suivante. */
  step: number;
  /** Blanc après une quête en cours de Normandie. */
  gap: number;
}
const Q_NORMAL: QuestSpacing = { done: 24, head: 22, step: 20, gap: 4 };
const Q_COMPACT: QuestSpacing = { done: 20, head: 20, step: 18, gap: 2 };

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
  private rowItems: ItemId[] = [];
  /** Position Y (unités monde) de chaque ligne de `rowItems`, alignées entre elles. */
  private rowItemY: number[] = [];
  /** Hauteur tapable d'une rangée d'objet (30, moins si le Sac est plein). */
  private rowTapH = 30;
  /** Espacement courant de l'onglet Quêtes (choisi à chaque image, sans allocation). */
  private qSpacing: QuestSpacing = Q_NORMAL;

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
  }

  /** Gère un tap écran quand le panneau est ouvert. */
  handleTap(x: number, y: number): void {
    if (!this.open) return;
    const tabH = 36;
    // Onglets
    if (y >= this.py && y <= this.py + tabH && x >= this.px && x <= this.px + this.pw) {
      const idx = Math.floor(((x - this.px) / this.pw) * TABS.length);
      this.tab = TABS[Math.max(0, Math.min(TABS.length - 1, idx))];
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
    // Objets du Sac (rangées non uniformes : en-tête « Objets légendaires »
    // intercalé, donc recherche par position Y plutôt que par division fixe)
    if (this.tab === "sac") {
      const h = this.rowTapH;
      const idx = this.rowItemY.findIndex((ry) => y >= ry && y < ry + h);
      if (idx >= 0 && x >= this.px && x <= this.px + this.pw) {
        const id = this.rowItems[idx];
        const consumed = this.onConsume?.(id) ?? false;
        if (!consumed) {
          this.shakeItem = id;
          this.shakeUntil = performance.now() + 300;
        }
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

    // Contenu : jamais par-dessus le cadre, même si une liste déborde.
    ctx.save();
    if (this.skinned) {
      const k = UI_PX.k;
      const d = UI_PX.dpr;
      ctx.beginPath();
      ctx.rect(
        (this.gx + FRAME_INNER * k) / d,
        (this.gy + (this.sepY + 3) * k) / d,
        ((this.gw - 2 * FRAME_INNER) * k) / d,
        ((this.gh - this.sepY - 3 - 9) * k) / d
      );
      ctx.clip();
    }
    if (this.tab === "sac") this.drawBag(ctx, inventory, sprites);
    else if (this.tab === "poulpette") this.drawStats(ctx, player, sprites);
    else this.drawQuests(ctx, welcome, voyage, capNormandie, capLuxembourg, sprites);
    ctx.restore();

    this.drawCloseHint(ctx, sprites);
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

  /** Ligne de liste : marque dessinée puis texte, sinon glyphe + texte (repli). */
  private markLine(
    ctx: CanvasRenderingContext2D,
    sprites: SpriteBank | undefined,
    mark: number,
    glyph: string,
    text: string,
    x: number,
    y: number
  ): void {
    if (this.drawMark(ctx, sprites, mark, x, y)) ctx.fillText(text, x + MARK * UI_PX.css + 3, y);
    else ctx.fillText(`${glyph} ${text}`, x, y);
  }

  /** « toucher [sac] pour fermer » : mini-sac dessiné (les émojis dépendent de la police). */
  private drawCloseHint(ctx: CanvasRenderingContext2D, sprites?: SpriteBank): void {
    const { px: x, py: y, pw: w, ph: h } = this;
    ctx.fillStyle = "rgba(255,255,255,0.5)";
    ctx.font = FONT_HINT;
    if (!this.skinned || !sprites?.image("ui_tab_icons")) {
      ctx.textAlign = "center";
      ctx.fillText("toucher le sac pour fermer", x + w / 2, y + h - 10);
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

  // ------------------------------------------------------------ onglets

  private drawBag(ctx: CanvasRenderingContext2D, inventory: Inventory, sprites?: SpriteBank): void {
    const { px: x, py: y } = this;
    this.rowItems.length = 0;
    this.rowItemY.length = 0;
    const regular = ITEM_ORDER.filter((id) => (inventory[id] ?? 0) > 0);
    const legendary = LEGENDARY_ORDER.filter((id) => (inventory[id] ?? 0) > 0);

    let ry = y + 36 + 16;
    if (regular.length === 0 && legendary.length === 0) {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "15px monospace";
      ctx.textAlign = "left";
      ctx.fillText("(vide pour l'instant…)", x + 24, ry + 16);
      return;
    }

    // Sac bien rempli : rangées resserrées pour tout garder au-dessus du
    // rappel de fermeture (les zones de tap suivent les rangées dessinées).
    const n = regular.length + legendary.length;
    const bottom = y + this.ph - 26;
    let step = 34;
    let header = legendary.length > 0 ? 32 : 0;
    if (ry + n * step + header > bottom) {
      ry = y + 46;
      if (header > 0) header = 26;
      step = Math.max(26, Math.min(34, Math.floor((bottom - ry - header) / n)));
    }
    this.rowTapH = Math.min(30, step);
    const slotH = Math.min(26, Math.floor(step / UI_PX.css) - 3);

    for (const id of regular) {
      this.rowItems.push(id);
      this.rowItemY.push(ry);
      this.drawItemRow(ctx, id, inventory, ry, slotH, false, sprites);
      ry += step;
    }
    if (legendary.length > 0) {
      const compact = header < 32;
      ry += compact ? 4 : 8;
      const baseline = ry + (compact ? 11 : 12);
      ctx.fillStyle = TEXT_GOLD;
      ctx.font = "bold 13px monospace";
      ctx.textAlign = "left";
      if (this.drawMark(ctx, sprites, MARK_SPARKLE, x + 22, baseline)) {
        ctx.fillText("Objets légendaires", x + 22 + MARK * UI_PX.css + 4, baseline);
      } else {
        ctx.fillText("Objets légendaires", x + 24, baseline);
      }
      ry += compact ? 22 : 24;
      for (const id of legendary) {
        this.rowItems.push(id);
        this.rowItemY.push(ry);
        this.drawItemRow(ctx, id, inventory, ry, slotH, true, sprites);
        ry += step;
      }
    }
  }

  /** Une ligne d'objet (case, icône, nom × quantité, soin éventuel), à une position Y donnée. */
  private drawItemRow(
    ctx: CanvasRenderingContext2D,
    id: ItemId,
    inventory: Inventory,
    ry: number,
    slotH: number,
    legendary: boolean,
    sprites?: SpriteBank
  ): void {
    const { px: x, pw: w } = this;
    const def = ITEMS[id];
    // Case de la rangée (creux dans la toile ; bord de laiton si légendaire)
    if (this.skinned && sprites?.image("ui_slot")) {
      const k = UI_PX.k;
      const top = this.rowOf(ry + 14) - (slotH >> 1);
      uiBegin(ctx);
      uiSlice(ctx, sprites, "ui_slot", legendary ? 1 : 0, this.gx + 10 * k, this.gy + top * k, this.gw - 20, slotH, 6, 6);
      uiEnd(ctx);
    }
    const now = performance.now();
    let shakeX = 0;
    if (this.shakeItem === id && now < this.shakeUntil) {
      shakeX = Math.sin(now / 18) * 3;
    }
    // Icône de l'objet (centrée sur la pastille), sinon pastille placeholder
    if (!sprites?.draw(ctx, ITEM_SPRITES[id], 0, x + 32 + shakeX, ry + 14)) {
      ctx.fillStyle = def.color;
      ctx.beginPath();
      ctx.roundRect(x + 22 + shakeX, ry + 4, 20, 20, 5);
      ctx.fill();
    }
    ctx.fillStyle = "#ffffff";
    ctx.font = "15px monospace";
    ctx.textAlign = "left";
    ctx.fillText(`${def.name} × ${inventory[id]}`, x + 54, ry + 19);
    if (def.heal !== 0) {
      ctx.fillStyle = "rgba(140,230,150,0.9)";
      ctx.font = "12px monospace";
      ctx.textAlign = "right";
      ctx.fillText(def.heal === -1 ? "soigne tout" : `+${def.heal} PV`, x + w - 22, ry + 19);
    }
  }

  private drawStats(ctx: CanvasRenderingContext2D, player: Player, sprites?: SpriteBank): void {
    const { px: x, py: y, pw: w } = this;
    const s = statsForLevel(player.level);
    let ly = y + 36 + 30;
    ctx.textAlign = "left";
    ctx.fillStyle = TEXT_GOLD;
    ctx.font = "bold 17px monospace";
    ctx.fillText(`Niveau ${player.level}`, x + 24, ly);

    // Barre d'XP
    ly += 16;
    const barW = w - 48;
    if (player.level >= LEVEL_CAP) {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "13px monospace";
      ctx.fillText("Niveau max (Alpha)", x + 24, ly + 12);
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
      ctx.fillText(`${player.xp} / ${next} XP`, x + 24, ly + 26);
    }

    ly += 46;
    ctx.fillStyle = "#ffffff";
    ctx.font = "15px monospace";
    const bonus = player.maxHp - s.maxHp;
    const bonusText = bonus > 0 ? ` (+${bonus} maison)` : "";
    if (this.skinned && sprites?.image("ui_heart")) {
      // Petit cœur pixel art (`ui_heart`, 15×14) à la place du glyphe ♥
      const head = `PV max  : ${player.maxHp} `;
      const hx = x + 24 + ctx.measureText(head).width;
      ctx.fillText(head, x + 24, ly);
      const col = this.colOf(hx);
      const row = this.rowOf(ly - 5) - 7;
      uiBegin(ctx);
      uiBlit(ctx, sprites, "ui_heart", 0, this.gx + col * UI_PX.k, this.gy + row * UI_PX.k);
      uiEnd(ctx);
      if (bonusText) ctx.fillText(bonusText, (this.gx + (col + 15) * UI_PX.k) / UI_PX.dpr, ly);
    } else {
      ctx.fillText(`PV max  : ${player.maxHp} ♥${bonusText}`, x + 24, ly);
    }
    ctx.fillText(`Force   : ${s.force}`, x + 24, ly + 24);
    ctx.fillText(`Vitesse : ${s.speed}`, x + 24, ly + 48);

    // Réglages son / vibrations (tapables, aucun bouton permanent ajouté)
    const rowH = 30;
    const y0 = this.py + this.ph - 2 * rowH - 26;
    const toggles = this.skinned && !!sprites?.image("ui_toggle");
    ctx.font = "14px monospace";
    for (let i = 0; i < 2; i++) {
      const label = i === 0 ? "Sons" : "Vibrations";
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
        ctx.fillText(on ? "activé" : "coupé", x + w - 24, ry + 20);
      }
    }
  }

  /**
   * Quêtes suivies. Une quête terminée tient sur une seule ligne cochée
   * (titre grisé) : avec quatre quêtes, la liste dépassait du panneau.
   */
  private drawQuests(
    ctx: CanvasRenderingContext2D,
    welcome: WelcomeQuest,
    voyage: VoyageQuest,
    capNormandie: NormandyQuest,
    capLuxembourg: LuxembourgQuest,
    sprites?: SpriteBank
  ): void {
    const { px: x, py: y } = this;
    const lx = x + 24;
    let ly = y + 36 + 28;
    ctx.textAlign = "left";
    if (welcome.stage === "none") {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "15px monospace";
      ctx.fillText("(aucune quête en cours)", lx, ly);
      ctx.fillText("Va donc saluer Guili !", lx, ly + 26);
      return;
    }

    this.chooseQuestSpacing(welcome, voyage, capNormandie, capLuxembourg, ly);

    // Quête tutoriel
    if (welcome.stage === "done") {
      ly = this.doneLine(ctx, sprites, "Bienvenue chez les Guilis", lx, ly);
    } else {
      ctx.fillStyle = TEXT_GOLD;
      ctx.font = "bold 15px monospace";
      ctx.fillText("Bienvenue chez les Guilis", lx, ly);
      ly += this.qSpacing.head;
      ctx.font = "13px monospace";
      ly = this.stepLine(ctx, sprites, welcome.kills >= 3, `Chatouiller 3 Chats (${welcome.kills}/3)`, lx, ly);
      ly = this.stepLine(ctx, sprites, welcome.shells >= 3, `Ramasser 3 coquillages (${welcome.shells}/3)`, lx, ly);
      if (welcome.kills >= 3 && welcome.shells >= 3) ly = this.arrowLine(ctx, sprites, "Retourne voir Guili !", lx, ly);
      return;
    }

    // Quête du voyage
    if (voyage.stage === "none") return;
    if (voyage.stage === "done") {
      ly = this.doneLine(ctx, sprites, "Cap sur l'île du Dodo", lx, ly);
    } else {
      ctx.fillStyle = TEXT_GOLD;
      ctx.font = "bold 15px monospace";
      ctx.fillText("Cap sur l'île du Dodo", lx, ly);
      ly += this.qSpacing.head;
      ctx.font = "13px monospace";
      const steps: Array<[boolean, string]> = [
        [voyage.step > 1, "Aider Guili à préparer Le Bato"],
        [voyage.step > 2, "Saluer la Petite chouette qui chante"],
        [voyage.cassonade >= 3, `Récolter de la cassonade (${voyage.cassonade}/3)`],
        [false, "Rapporter la cassonade à Guili"]
      ];
      // N'affiche que les étapes atteintes, pour ne pas spoiler
      const visible = Math.min(steps.length, voyage.step + 1);
      for (let i = 0; i < visible; i++) ly = this.stepLine(ctx, sprites, steps[i][0], steps[i][1], lx, ly);
      if (voyage.step >= 4) ly = this.arrowLine(ctx, sprites, "Rentre voir Guili !", lx, ly);
      return;
    }

    // Quête « Cap sur la Normandie » (terminée une fois Geoffrey rencontré)
    if (capNormandie.stage === "none") return;
    if (capNormandie.step >= 4) {
      ly = this.doneLine(ctx, sprites, "Cap sur la Normandie", lx, ly);
    } else {
      ctx.fillStyle = TEXT_GOLD;
      ctx.font = "bold 15px monospace";
      ctx.fillText("Cap sur la Normandie", lx, ly);
      ly += this.qSpacing.head;
      ctx.font = "13px monospace";
      const cnSteps: Array<[boolean, string]> = [
        [capNormandie.step >= 1, "Repenser à ChatChoux et Choupisson (revoir la photo)"],
        [capNormandie.step >= 2, "Demander à la Grosse Marmotte si elle sait où ils sont"],
        [capNormandie.step >= 3, "Trouver leur appartement en Normandie"],
        [false, "Trouver quelqu'un qui les a connus à l'ESIGELEC"]
      ];
      // N'affiche que les étapes atteintes, pour ne pas spoiler
      const cnVisible = Math.min(cnSteps.length, capNormandie.step + 1);
      for (let i = 0; i < cnVisible; i++) ly = this.stepLine(ctx, sprites, cnSteps[i][0], cnSteps[i][1], lx, ly);
      if (capNormandie.step === 3) ly = this.arrowLine(ctx, sprites, "Direction : ESIGELEC !", lx, ly);
      ly += this.qSpacing.gap;
    }

    // Quête « Cap sur le Luxembourg »
    if (capLuxembourg.stage === "none") return;
    ctx.fillStyle = TEXT_GOLD;
    ctx.font = "bold 15px monospace";
    ctx.fillText("Cap sur le Luxembourg", lx, ly);
    ly += this.qSpacing.head;
    ctx.font = "13px monospace";
    const clSteps: Array<[boolean, string]> = [
      [capLuxembourg.step >= 1, "Prendre le bus à Normandie"],
      [capLuxembourg.step >= 2, "Trouver la clé de l'appartement, à Clausen"],
      [capLuxembourg.step >= 3, "Trouver l'Appartement miteux et la note de Choupisson"],
      [capLuxembourg.step >= 4, "Retrouver Petit-Choupisson à Belval"],
      [capLuxembourg.step >= 5, "Retourner à la Gare centrale"]
    ];
    const clVisible = Math.min(clSteps.length, capLuxembourg.step + 1);
    for (let i = 0; i < clVisible; i++) ly = this.stepLine(ctx, sprites, clSteps[i][0], clSteps[i][1], lx, ly);
    if (capLuxembourg.step === 5) this.arrowLine(ctx, sprites, "Direction : DLR ?", lx, ly);
  }

  /**
   * Choisit l'espacement des lignes de l'onglet Quêtes : normal, ou resserré
   * quand la dernière ligne viendrait toucher le rappel « toucher [sac] pour
   * fermer » (pire cas : trois quêtes finies + Luxembourg à l'étape 5 avec la
   * flèche). Même parcours que `drawQuests`, sans rien dessiner ni allouer.
   */
  private chooseQuestSpacing(
    welcome: WelcomeQuest,
    voyage: VoyageQuest,
    capNormandie: NormandyQuest,
    capLuxembourg: LuxembourgQuest,
    startY: number
  ): void {
    let done = 0;
    let heads = 0;
    let lines = 0;
    let gap = 0;
    if (welcome.stage === "done") {
      done++;
      if (voyage.stage === "done") {
        done++;
        if (capNormandie.stage !== "none") {
          if (capNormandie.step >= 4) done++;
          else {
            heads++;
            lines += Math.min(4, capNormandie.step + 1) + (capNormandie.step === 3 ? 1 : 0);
            gap = Q_NORMAL.gap;
          }
          if (capLuxembourg.stage !== "none") {
            heads++;
            lines += Math.min(5, capLuxembourg.step + 1) + (capLuxembourg.step === 5 ? 1 : 0);
          }
        }
      }
    }
    // Dernière ligne de texte, espacement normal, en pixels CSS sous le haut du panneau
    const last = startY - this.py + done * Q_NORMAL.done + heads * Q_NORMAL.head + Math.max(0, lines - 1) * Q_NORMAL.step + gap;
    // Le rappel occupe environ les 25 derniers pixels du panneau
    this.qSpacing = lines > 0 && last > this.ph - 30 ? Q_COMPACT : Q_NORMAL;
  }

  /** Quête terminée : une ligne cochée, titre grisé. Renvoie la ligne suivante. */
  private doneLine(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, title: string, x: number, y: number): number {
    ctx.fillStyle = "rgba(255,255,255,0.55)";
    ctx.font = "bold 15px monospace";
    this.markLine(ctx, sprites, MARK_CHECK, "✓", title, x, y);
    return y + this.qSpacing.done;
  }

  /** Étape d'une quête : puce (bulle) ou coche verte. */
  private stepLine(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, done: boolean, label: string, x: number, y: number): number {
    ctx.fillStyle = done ? TEXT_SUCCESS : "#ffffff";
    this.markLine(ctx, sprites, done ? MARK_CHECK : MARK_BULLET, done ? "✓" : "•", label, x, y);
    return y + this.qSpacing.step;
  }

  /** Prochaine chose à faire : flèche de laiton, texte or. */
  private arrowLine(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, text: string, x: number, y: number): number {
    ctx.fillStyle = TEXT_GOLD;
    this.markLine(ctx, sprites, MARK_ARROW, "→", text, x, y);
    return y + this.qSpacing.step;
  }
}
