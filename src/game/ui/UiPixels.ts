import { SPRITES, type SpriteBank, type SpriteId } from "../render/Sprites";

/**
 * Pixels d'interface : l'échelle des sprites du HUD et des panneaux
 * (assets-src/ui/, règles de style dans assets-src/ui/README.md).
 *
 * Le HUD est positionné en pixels CSS (zones de tap fixes : bouton du Sac,
 * onglets…), alors que le monde l'est en unités au zoom entier (`Game.scale`,
 * de 1,1 à 3 px CSS par unité selon l'écran). Dessiner l'interface au zoom du
 * monde triplerait sa taille à l'écran sur un 1080p de bureau par rapport au
 * téléphone, sans que ses zones de tap suivent. On garde donc une taille CSS
 * stable, mais au pixel près : **un pixel d'interface couvre toujours un
 * nombre ENTIER `k` de pixels réels**, choisi pour valoir au plus près
 * 3 / 2,625 px CSS — sur le téléphone visé (densité 2,625), `k` = 3, soit
 * exactement la taille d'une unité du monde : l'interface a les mêmes pixels
 * que les cartes et Poulpette. Au repli densité 2 : `k` = 2 ; densité 1 : 1.
 *
 * Tout se dessine dans le repère des pixels réels (`setTransform` identité),
 * à des positions entières : jamais de demi-pixel, jamais de mise à l'échelle
 * non entière. Aucune allocation : l'état est un objet unique muté par
 * `setUiDensity` (appelé par `Game.resize`).
 */
const CSS_PER_PIXEL_TARGET = 3 / 2.625;

export const UI_PX = {
  /** Densité du canvas (pixels réels par pixel CSS). */
  dpr: 1,
  /** Pixels réels par pixel d'interface (entier ≥ 1). */
  k: 1,
  /** Pixels CSS par pixel d'interface (= k / dpr). */
  css: 1
};

export function setUiDensity(dpr: number): void {
  UI_PX.dpr = dpr;
  UI_PX.k = Math.max(1, Math.round(dpr * CSS_PER_PIXEL_TARGET));
  UI_PX.css = UI_PX.k / dpr;
}

/** Longueur CSS -> nombre entier de pixels d'interface. */
export function uiLen(css: number): number {
  return Math.round(css / UI_PX.css);
}

/** Coordonnée CSS -> pixel réel entier. */
export function toDevice(css: number): number {
  return Math.round(css * UI_PX.dpr);
}

/** Passe dans le repère des pixels réels (à refermer par `uiEnd`). */
export function uiBegin(ctx: CanvasRenderingContext2D): void {
  ctx.save();
  ctx.setTransform(1, 0, 0, 1, 0, 0);
}

export function uiEnd(ctx: CanvasRenderingContext2D): void {
  ctx.restore();
}

/**
 * Une frame entière, coin haut-gauche en pixels réels (entre `uiBegin` et
 * `uiEnd`). Renvoie false si la planche n'est pas livrée.
 */
export function uiBlit(
  ctx: CanvasRenderingContext2D,
  sprites: SpriteBank | undefined,
  id: SpriteId,
  frame: number,
  devX: number,
  devY: number
): boolean {
  const img = sprites?.image(id);
  if (!img) return false;
  const def = SPRITES[id];
  const k = UI_PX.k;
  ctx.drawImage(img, frame * def.frameWidth, 0, def.frameWidth, def.frameHeight, devX, devY, def.frameWidth * k, def.frameHeight * k);
  return true;
}

/** Une frame entière centrée sur un point CSS (gère `uiBegin`/`uiEnd`). */
export function uiSpriteCentered(
  ctx: CanvasRenderingContext2D,
  sprites: SpriteBank | undefined,
  id: SpriteId,
  frame: number,
  cssX: number,
  cssY: number
): boolean {
  const img = sprites?.image(id);
  if (!img) return false;
  const def = SPRITES[id];
  const k = UI_PX.k;
  const devX = Math.round(cssX * UI_PX.dpr - (def.frameWidth * k) / 2);
  const devY = Math.round(cssY * UI_PX.dpr - (def.frameHeight * k) / 2);
  uiBegin(ctx);
  ctx.drawImage(img, frame * def.frameWidth, 0, def.frameWidth, def.frameHeight, devX, devY, def.frameWidth * k, def.frameHeight * k);
  uiEnd(ctx);
  return true;
}

/**
 * Découpe 9 tranches à coins fixes et milieux ÉTIRÉS : réservée aux sprites
 * dont les lignes et colonnes du milieu sont identiques (case, barre…), pour
 * qui étirer d'un nombre entier de pixels revient exactement à répéter.
 * `w`/`h` en pixels d'interface (≥ 2 × coin), position en pixels réels,
 * entre `uiBegin` et `uiEnd`. `cy = 0` : découpe en 3 tranches horizontales
 * (hauteur de l'image).
 */
export function uiSlice(
  ctx: CanvasRenderingContext2D,
  sprites: SpriteBank | undefined,
  id: SpriteId,
  frame: number,
  devX: number,
  devY: number,
  w: number,
  h: number,
  cx: number,
  cy: number
): boolean {
  const img = sprites?.image(id);
  if (!img) return false;
  const def = SPRITES[id];
  const k = UI_PX.k;
  const fw = def.frameWidth;
  const fh = def.frameHeight;
  const sx = frame * fw;
  const midSW = fw - 2 * cx;
  const midDW = w - 2 * cx;
  if (cy === 0) {
    ctx.drawImage(img, sx, 0, cx, fh, devX, devY, cx * k, fh * k);
    ctx.drawImage(img, sx + cx, 0, midSW, fh, devX + cx * k, devY, midDW * k, fh * k);
    ctx.drawImage(img, sx + fw - cx, 0, cx, fh, devX + (w - cx) * k, devY, cx * k, fh * k);
    return true;
  }
  const midSH = fh - 2 * cy;
  const midDH = h - 2 * cy;
  const x1 = devX + cx * k;
  const x2 = devX + (w - cx) * k;
  const y1 = devY + cy * k;
  const y2 = devY + (h - cy) * k;
  // rangée du haut, du milieu, du bas
  ctx.drawImage(img, sx, 0, cx, cy, devX, devY, cx * k, cy * k);
  ctx.drawImage(img, sx + cx, 0, midSW, cy, x1, devY, midDW * k, cy * k);
  ctx.drawImage(img, sx + fw - cx, 0, cx, cy, x2, devY, cx * k, cy * k);
  ctx.drawImage(img, sx, cy, cx, midSH, devX, y1, cx * k, midDH * k);
  ctx.drawImage(img, sx + cx, cy, midSW, midSH, x1, y1, midDW * k, midDH * k);
  ctx.drawImage(img, sx + fw - cx, cy, cx, midSH, x2, y1, cx * k, midDH * k);
  ctx.drawImage(img, sx, fh - cy, cx, cy, devX, y2, cx * k, cy * k);
  ctx.drawImage(img, sx + cx, fh - cy, midSW, cy, x1, y2, midDW * k, cy * k);
  ctx.drawImage(img, sx + fw - cx, fh - cy, cx, cy, x2, y2, cx * k, cy * k);
  return true;
}

/**
 * Découpe 3 tranches horizontales à milieu RÉPÉTÉ (motif : piqûre, rivets…),
 * peinte à 1:1 dans une toile de travail en pixels d'interface (cadre mis en
 * cache, voir `paintNineTiled`) — pas dans la boucle de rendu.
 */
export function paintHTiled(
  c: CanvasRenderingContext2D,
  img: HTMLImageElement,
  sx: number,
  fw: number,
  fh: number,
  cap: number,
  x: number,
  y: number,
  w: number
): void {
  c.drawImage(img, sx, 0, cap, fh, x, y, cap, fh);
  const tile = fw - 2 * cap;
  for (let t = cap; t < w - cap; t += tile) {
    const tw = Math.min(tile, w - cap - t);
    c.drawImage(img, sx + cap, 0, tw, fh, x + t, y, tw, fh);
  }
  c.drawImage(img, sx + fw - cap, 0, cap, fh, x + w - cap, y, cap, fh);
}

/**
 * Cadre 9 tranches à bords RÉPÉTÉS (le motif du bord — piqûre, rivets — n'est
 * pas étirable), peint à 1:1 dans une toile de travail en pixels d'interface.
 * Choisir `w - 2 × coin` et `h - 2 × coin` multiples de la période du motif
 * pour que le dernier morceau tombe juste (voir `snapFrameLen`).
 */
export function paintNineTiled(
  c: CanvasRenderingContext2D,
  img: HTMLImageElement,
  fw: number,
  fh: number,
  corner: number,
  w: number,
  h: number
): void {
  const tw = fw - 2 * corner;
  const th = fh - 2 * corner;
  for (let y = corner; y < h - corner; y += th) {
    const sh = Math.min(th, h - corner - y);
    for (let x = corner; x < w - corner; x += tw) {
      const sw = Math.min(tw, w - corner - x);
      c.drawImage(img, corner, corner, sw, sh, x, y, sw, sh); // centre
    }
    c.drawImage(img, 0, corner, corner, sh, 0, y, corner, sh); // gauche
    c.drawImage(img, fw - corner, corner, corner, sh, w - corner, y, corner, sh); // droite
  }
  for (let x = corner; x < w - corner; x += tw) {
    const sw = Math.min(tw, w - corner - x);
    c.drawImage(img, corner, 0, sw, corner, x, 0, sw, corner); // haut
    c.drawImage(img, corner, fh - corner, sw, corner, x, h - corner, sw, corner); // bas
  }
  c.drawImage(img, 0, 0, corner, corner, 0, 0, corner, corner);
  c.drawImage(img, fw - corner, 0, corner, corner, w - corner, 0, corner, corner);
  c.drawImage(img, 0, fh - corner, corner, corner, 0, h - corner, corner, corner);
  c.drawImage(img, fw - corner, fh - corner, corner, corner, w - corner, h - corner, corner, corner);
}

/** Longueur de cadre ramenée à `2 × coin + n × période` (motif qui tombe juste). */
export function snapFrameLen(len: number, corner: number, period: number): number {
  return 2 * corner + Math.max(0, Math.floor((len - 2 * corner) / period)) * period;
}

/** Comme `snapFrameLen`, mais arrondi au-dessus : le contenu tient toujours dedans. */
export function snapFrameLenUp(len: number, corner: number, period: number): number {
  return 2 * corner + Math.max(0, Math.ceil((len - 2 * corner) / period)) * period;
}

/** `ui_frame` : coins 12, bords répétés de 16, piqûre de période 4 (voir InventoryPanel). */
export const FRAME_CORNER = 12;
export const FRAME_PERIOD = 4;
export const FRAME_SIZE = 40;

/**
 * Habillage à motif répété (cadre 9 tranches `ui_frame`, bandeau 3 tranches
 * `ui_hint`) peint une fois à 1:1 dans une toile de travail, repeint
 * seulement quand sa taille change, puis agrandi ×k en un seul `drawImage` —
 * la méthode de `InventoryPanel.drawSkin`, pour la boîte de dialogue, les
 * indices, la bannière de niveau et la fiche de la carte du monde. Une
 * instance par élément (sinon deux tailles alternées repeindraient à chaque
 * image). Aucune allocation tant que la taille ne change pas.
 */
export class UiSkinCache {
  private canvas: HTMLCanvasElement | null = null;
  private c: CanvasRenderingContext2D | null = null;
  private w = 0;
  private h = 0;
  private src: HTMLImageElement | null = null;

  private prepare(w: number, h: number, img: HTMLImageElement): boolean {
    if (this.canvas && w === this.w && h === this.h && img === this.src) return false;
    if (!this.canvas) {
      this.canvas = document.createElement("canvas");
      this.c = this.canvas.getContext("2d");
    }
    this.canvas.width = w;
    this.canvas.height = h;
    this.c!.imageSmoothingEnabled = false;
    this.c!.clearRect(0, 0, w, h);
    this.w = w;
    this.h = h;
    this.src = img;
    return true;
  }

  private blit(ctx: CanvasRenderingContext2D, devX: number, devY: number): void {
    const k = UI_PX.k;
    uiBegin(ctx);
    ctx.drawImage(this.canvas!, 0, 0, this.w, this.h, devX, devY, this.w * k, this.h * k);
    uiEnd(ctx);
  }

  /**
   * Cadre `ui_frame` de `w`×`h` pixels d'interface (longueurs déjà arrondies
   * au motif), coin haut-gauche en pixels réels. False sans la planche.
   */
  frame(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, w: number, h: number, devX: number, devY: number): boolean {
    const img = sprites?.image("ui_frame");
    if (!img) return false;
    if (this.prepare(w, h, img)) paintNineTiled(this.c!, img, FRAME_SIZE, FRAME_SIZE, FRAME_CORNER, w, h);
    this.blit(ctx, devX, devY);
    return true;
  }

  /**
   * Bandeau 3 tranches répétées (frame 0 de `id`, bouts `cap`) de `w` pixels
   * d'interface de large, coin haut-gauche en pixels réels. False sans la planche.
   */
  strip(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, id: SpriteId, cap: number, w: number, devX: number, devY: number): boolean {
    const img = sprites?.image(id);
    if (!img) return false;
    const def = SPRITES[id];
    if (this.prepare(w, def.frameHeight, img)) paintHTiled(this.c!, img, 0, def.frameWidth, def.frameHeight, cap, 0, 0, w);
    this.blit(ctx, devX, devY);
    return true;
  }
}

/**
 * Rectangle CSS -> cadre au pixel près : taille en pixels d'interface
 * arrondie au motif du cadre (au-dessous), centré sur le rectangle, coin en
 * pixels réels. Résultat dans `UI_BOX` (objet unique muté : pas d'allocation).
 */
export const UI_BOX = { x: 0, y: 0, w: 0, h: 0 };
export function uiFitFrame(cssX: number, cssY: number, cssW: number, cssH: number): typeof UI_BOX {
  const k = UI_PX.k;
  UI_BOX.w = snapFrameLen(uiLen(cssW), FRAME_CORNER, FRAME_PERIOD);
  UI_BOX.h = snapFrameLen(uiLen(cssH), FRAME_CORNER, FRAME_PERIOD);
  UI_BOX.x = Math.round((cssX + cssW / 2) * UI_PX.dpr - (UI_BOX.w * k) / 2);
  UI_BOX.y = Math.round((cssY + cssH / 2) * UI_PX.dpr - (UI_BOX.h * k) / 2);
  return UI_BOX;
}

/** Pixel réel -> coordonnée CSS (pour poser du texte du code sur un habillage). */
export function toCss(dev: number): number {
  return dev / UI_PX.dpr;
}
