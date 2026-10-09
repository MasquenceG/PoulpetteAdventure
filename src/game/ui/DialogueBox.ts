import type { SpriteBank } from "../render/Sprites";
import { UI_PX, UiSkinCache, toCss, uiBegin, uiBlit, uiEnd, uiFitFrame, uiLen, uiSlice } from "./UiPixels";
import { DIALOGUE_CONTINUE } from "../text/interface";

/** `ui_nameplate` : 24×19, bouts 8 ; intérieur bleu nuit centré sur la ligne 8,5. */
const PLATE_CAP = 8;
const PLATE_H = 19;
const PLATE_TEXT_ROW = 8.5;
/** Marge de la languette de part et d'autre du nom (pixels d'interface). */
const PLATE_PAD = 9;
/** `ui_picto` frame 4 : flèche vers le bas (12×12). */
const PICTO_ARROW = 4;
const PICTO = 12;
const FONT_SPEAKER = "bold 16px monospace";
const FONT_CONTINUE = "12px monospace";
const CONTINUE = DIALOGUE_CONTINUE;

/**
 * Boîte de dialogue plein-écran bas. Le jeu est en pause tant qu'elle est ouverte.
 *
 * Habillage pixel art (assets-src/ui/, règles : assets-src/ui/README.md) :
 * cadre de cuir cousu `ui_frame` mis en cache (comme le Sac), nom du
 * personnage en or sur une languette de laiton `ui_nameplate` à cheval sur
 * le bord haut, flèche de laiton qui sautille pour « toucher pour
 * continuer ». Le texte reste celui du code ; la photo du cadre (dialogue de
 * la Grosse Marmotte) se pose au-dessus, inchangée. Sans les planches :
 * ancien rendu vectoriel.
 */
export class DialogueBox {
  private lines: string[] = [];
  private index = 0;
  private speaker = "";
  open = false;
  /** Image affichée au-dessus de la boîte pendant tout le dialogue (photo du cadre). */
  private picture: HTMLImageElement | null = null;

  private readonly skin = new UiSkinCache();
  /** Largeur mesurée du nom (police fixe) : remesurée seulement quand il change. */
  private speakerMeasured: string | null = null;
  private speakerW = 0;
  /** Largeur du rappel « toucher pour continuer » ; -1 tant que non mesurée. */
  private continueW = -1;

  show(speaker: string, lines: string[], picture: HTMLImageElement | null = null): void {
    this.speaker = speaker;
    this.lines = lines;
    this.index = 0;
    this.open = true;
    this.picture = picture;
  }

  /** Avance d'une ligne ; ferme la boîte à la fin. */
  advance(): void {
    this.index++;
    if (this.index >= this.lines.length) {
      this.open = false;
    }
  }

  draw(ctx: CanvasRenderingContext2D, width: number, height: number, sprites?: SpriteBank): void {
    if (!this.open) return;
    const boxH = Math.min(130, height * 0.32);
    const y = height - boxH - 12;
    const x = 16;
    const w = width - 32;

    if (this.picture?.complete && this.picture.naturalWidth > 0) {
      this.drawPicture(ctx, this.picture, width, y);
    }

    const box = uiFitFrame(x, y, w, boxH);
    // Toutes les planches doivent être là avant de peindre le cadre : sinon
    // il serait peint puis recouvert par le repli vectoriel.
    if (
      sprites?.image("ui_nameplate") &&
      sprites.image("ui_picto") &&
      this.skin.frame(ctx, sprites, box.w, box.h, box.x, box.y)
    ) {
      this.drawSkinned(ctx, sprites, x, y, w, boxH, box.x, box.y);
      return;
    }

    ctx.fillStyle = "rgba(20,25,50,0.92)";
    ctx.strokeStyle = "#ffffff";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.roundRect(x, y, w, boxH, 10);
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = "#ffd76a";
    ctx.font = FONT_SPEAKER;
    ctx.textAlign = "left";
    ctx.fillText(this.speaker, x + 16, y + 26);

    ctx.fillStyle = "#ffffff";
    ctx.font = "15px monospace";
    this.wrapText(ctx, this.lines[this.index] ?? "", x + 16, y + 52, w - 32, 20);

    ctx.fillStyle = "rgba(255,255,255,0.6)";
    ctx.font = FONT_CONTINUE;
    ctx.textAlign = "right";
    ctx.fillText(`▼ ${CONTINUE}`, x + w - 14, y + boxH - 12);
  }

  /** Languette du nom, texte, flèche « continuer » (le cadre est déjà posé en `frameX/Y`). */
  private drawSkinned(
    ctx: CanvasRenderingContext2D,
    sprites: SpriteBank,
    x: number,
    y: number,
    w: number,
    boxH: number,
    frameX: number,
    frameY: number
  ): void {
    const k = UI_PX.k;
    if (this.speakerMeasured !== this.speaker) {
      ctx.font = FONT_SPEAKER;
      this.speakerW = ctx.measureText(this.speaker).width;
      this.speakerMeasured = this.speaker;
    }
    // Largeur du rappel : mesurée une seule fois, indépendamment du nom.
    if (this.continueW < 0) {
      ctx.font = FONT_CONTINUE;
      this.continueW = ctx.measureText(CONTINUE).width;
    }

    // Languette à cheval sur le bord haut du cadre (tranche de laiton dessous)
    const plateW = Math.max(2 * PLATE_CAP + 2, uiLen(this.speakerW) + 2 * PLATE_PAD);
    const plateX = frameX + 8 * k;
    const plateY = frameY - 9 * k;
    uiBegin(ctx);
    uiSlice(ctx, sprites, "ui_nameplate", 0, plateX, plateY, plateW, PLATE_H, PLATE_CAP, 0);
    uiEnd(ctx);
    ctx.fillStyle = "#ffd76a";
    ctx.font = FONT_SPEAKER;
    ctx.textAlign = "left";
    ctx.fillText(this.speaker, toCss(plateX + PLATE_PAD * k), toCss(plateY + PLATE_TEXT_ROW * k) + 5.5);

    ctx.fillStyle = "#ffffff";
    ctx.font = "15px monospace";
    this.wrapText(ctx, this.lines[this.index] ?? "", x + 16, y + 42, w - 32, 20);

    // « toucher pour continuer » : flèche de laiton qui sautille (1 pixel
    // d'interface, deux temps par seconde), texte fil crème à sa gauche.
    const baseline = y + boxH - 14;
    const bob = Math.floor(performance.now() / 350) % 2;
    const arrowX = Math.round((x + w - 14) * UI_PX.dpr) - PICTO * k;
    const arrowY = Math.round((baseline - 4) * UI_PX.dpr) - ((PICTO * k) >> 1) + (bob + 1) * k;
    uiBegin(ctx);
    uiBlit(ctx, sprites, "ui_picto", PICTO_ARROW, arrowX, arrowY);
    uiEnd(ctx);
    ctx.fillStyle = "rgba(244,230,195,0.7)";
    ctx.font = FONT_CONTINUE;
    ctx.textAlign = "left";
    ctx.fillText(CONTINUE, toCss(arrowX) - 4 - this.continueW, baseline);
  }

  /** Photo cadrée façon tirage, centrée dans l'espace libre au-dessus de la boîte. */
  private drawPicture(
    ctx: CanvasRenderingContext2D,
    img: HTMLImageElement,
    width: number,
    boxTop: number
  ): void {
    const margin = 10;
    const border = 8;
    const maxH = boxTop - margin * 2 - border * 2;
    const maxW = width - 32 - border * 2;
    if (maxH < 40) return;
    const ratio = img.naturalWidth / img.naturalHeight;
    let ph = maxH;
    let pw = ph * ratio;
    if (pw > maxW) {
      pw = maxW;
      ph = pw / ratio;
    }
    const px = (width - pw) / 2;
    const py = margin + border + (maxH - ph) / 2;
    ctx.save();
    ctx.shadowColor = "rgba(0,0,0,0.45)";
    ctx.shadowBlur = 12;
    ctx.fillStyle = "#f4ecd8";
    ctx.fillRect(px - border, py - border, pw + border * 2, ph + border * 2);
    ctx.restore();
    // La photo (pas du pixel art) est lissée ; le reste de l'image ne doit
    // pas l'être : on rend le réglage juste après (sinon cadre, HUD et monde
    // restaient lissés, donc flous, jusqu'au prochain redimensionnement).
    ctx.imageSmoothingEnabled = true;
    ctx.drawImage(img, px, py, pw, ph);
    ctx.imageSmoothingEnabled = false;
  }

  private wrapText(
    ctx: CanvasRenderingContext2D,
    text: string,
    x: number,
    y: number,
    maxWidth: number,
    lineHeight: number
  ): void {
    const words = text.split(" ");
    let line = "";
    for (const word of words) {
      const test = line ? line + " " + word : word;
      if (ctx.measureText(test).width > maxWidth && line) {
        ctx.fillText(line, x, y);
        line = word;
        y += lineHeight;
      } else {
        line = test;
      }
    }
    ctx.fillText(line, x, y);
  }
}
