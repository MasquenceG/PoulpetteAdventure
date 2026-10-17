import { SPRITES, frameAt, type SpriteBank } from "../render/Sprites";
import { TITLE_CONTINUE, TITLE_GAME_NAME, TITLE_NEW_GAME, TITLE_NEW_GAME_CONFIRM, TITLE_PLAY } from "../text";
import { UI_PX, toCss, toDevice, uiBegin, uiEnd, uiLen, uiSlice } from "./UiPixels";

/**
 * Écran titre : plein écran, avant la partie (spécification des assets à
 * dessiner : assets-src/ui/titre/README.md).
 *
 * Tout est composé en pixels d'interface (voir UiPixels.ts) :
 *  - le FOND `ui_titre_fond` (896×416 pixels d'interface) est posé en « cover »
 *    à échelle ENTIÈRE (k × m, m le plus petit entier qui couvre l'écran),
 *    centré : jamais d'étirement flou, la périphérie est rognée ;
 *  - le LOGO `ui_titre_logo` (320×112), Poulpette (`poulpette_idle`) et les
 *    boutons (`ui_button`, 3 tranches étirées) sont placés par rapport à
 *    l'ÉCRAN, pas au fond : ils ne dépendent pas de la zone rognée ;
 *  - sans planche livrée, chaque élément a son placeholder (dégradé de nuit,
 *    étoiles, île en polygone, titre en texte) dessiné dans le MÊME repère que
 *    le fond peint : le jour où le PNG arrive, rien ne bouge.
 *
 * Aucune allocation par image : tout est précalculé (positions des étoiles,
 * dégradés, mises en page) et la mise en page n'est refaite que si la taille
 * de l'écran ou l'échelle d'interface change.
 */

export type TitleAction = "none" | "play" | "newGame";

/** Taille native du fond en pixels d'interface. */
export const TITLE_BG_W = 896;
export const TITLE_BG_H = 416;
/** Taille native du logo en pixels d'interface. */
export const TITLE_LOGO_W = 320;
export const TITLE_LOGO_H = 112;
/** Ligne d'horizon du fond (haut de la mer), en pixels d'interface. */
const HORIZON = 208;
/** `ui_button` : 24×40, bouts 10, face centrée sur la ligne 17,5. */
const BUTTON_H = 40;
const BUTTON_CAP = 10;
const BUTTON_TEXT_ROW = 17.5;
/** Durée pendant laquelle « Nouvelle partie » attend sa confirmation (s). */
const CONFIRM_SECONDS = 4;
/** Délai minimal avant que le second tap confirme (s) : un double tap rapide n'efface rien. */
const CONFIRM_MIN_DELAY = 0.6;

/** Étoiles fixes du placeholder : x, y, taille (1 ou 2), teinte (0 pâle, 1 vive). Déterministes. */
const STAR_COUNT = 56;
const STARS = new Int16Array(STAR_COUNT * 4);
/**
 * Étoiles qui scintillent (`ui_titre_etoile`, 7×7 × 4 images) : 12 positions
 * FIXES, en pixels d'interface du fond. Le fond peint doit laisser ces places
 * libres (voir README du dossier titre).
 */
export const TITLE_TWINKLES: ReadonlyArray<readonly [number, number]> = [
  [60, 40], [150, 96], [236, 30], [330, 120], [404, 18], [520, 70],
  [610, 28], [700, 110], [780, 46], [840, 130], [96, 150], [470, 150]
];
/** Reflets sur l'eau du placeholder : x, y, longueur. */
const GLINT_COUNT = 34;
const GLINTS = new Int16Array(GLINT_COUNT * 3);
(function seed(): void {
  let s = 20261017;
  const rnd = (): number => {
    s = (Math.imul(s, 1664525) + 1013904223) >>> 0;
    return s / 4294967296;
  };
  for (let i = 0; i < STAR_COUNT; i++) {
    STARS[i * 4] = Math.floor(rnd() * TITLE_BG_W);
    STARS[i * 4 + 1] = Math.floor(rnd() * (HORIZON - 14));
    STARS[i * 4 + 2] = rnd() < 0.18 ? 2 : 1;
    STARS[i * 4 + 3] = rnd() < 0.4 ? 1 : 0;
  }
  for (let i = 0; i < GLINT_COUNT; i++) {
    const row = HORIZON + 8 + Math.floor(rnd() * (TITLE_BG_H - HORIZON - 16));
    GLINTS[i * 3] = Math.floor(rnd() * TITLE_BG_W);
    GLINTS[i * 3 + 1] = row;
    GLINTS[i * 3 + 2] = 6 + Math.floor(rnd() * 14) + Math.floor((row - HORIZON) / 20);
  }
})();

interface Rect {
  x: number;
  y: number;
  w: number;
  h: number;
}

const inRect = (r: Rect, x: number, y: number): boolean => x >= r.x && x <= r.x + r.w && y >= r.y && y <= r.y + r.h;

export class TitleScreen {
  open = false;
  /** Une sauvegarde existe : « Continuer » + « Nouvelle partie ». */
  hasSave = false;
  /** Temps écoulé sur l'écran titre (s), avancé par `update` (le monde, lui, ne bouge pas). */
  t = 0;
  private confirming = false;
  private confirmUntil = 0;

  // ---- mise en page (recalculée seulement si la clé change)
  private readonly layoutKey: number[] = [-1, -1, -1, -1, -1];
  private sf = 3; // pixels réels par pixel du fond
  private ox = 0;
  private oy = 0;
  private logoScale = 3;
  private logoX = 0;
  private logoY = 0;
  private logoFont = "bold 30px monospace";
  private poulScale = 6;
  private poulCx = 0;
  private poulTop = 0;
  private readonly playBtn: Rect = { x: 0, y: 0, w: 0, h: 0 };
  private readonly newBtn: Rect = { x: 0, y: 0, w: 0, h: 0 };
  private playBw = 0;
  private newBw = 0;
  private versionY = 0;

  private skyGradient: CanvasGradient | null = null;
  private seaGradient: CanvasGradient | null = null;

  show(hasSave: boolean): void {
    this.open = true;
    this.hasSave = hasSave;
    this.t = 0;
    this.confirming = false;
  }

  /** Avance l'horloge de l'écran (60 Hz) et annule une confirmation restée sans suite. */
  update(dt: number): void {
    this.t += dt;
    if (this.confirming && this.t >= this.confirmUntil) this.confirming = false;
  }

  /** La confirmation de « Nouvelle partie » est en attente (pour le dessin et les tests). */
  get confirmingNewGame(): boolean {
    return this.confirming;
  }

  /**
   * Un tap (pixels CSS). « Jouer/Continuer » démarre ; « Nouvelle partie » demande
   * d'abord confirmation (second tap sur le même bouton) ; tout autre tap
   * annule la confirmation.
   */
  tap(x: number, y: number): TitleAction {
    if (!this.open) return "none";
    if (inRect(this.playBtn, x, y)) {
      this.confirming = false;
      return "play";
    }
    if (this.hasSave && inRect(this.newBtn, x, y)) {
      if (!this.confirming) {
        this.confirming = true;
        this.confirmUntil = this.t + CONFIRM_SECONDS;
        return "none";
      }
      // Double tap involontaire : trop tôt après l'armement, le tap ne fait rien (ni effacer, ni annuler)
      if (this.t < this.confirmUntil - CONFIRM_SECONDS + CONFIRM_MIN_DELAY) return "none";
      this.confirming = false;
      return "newGame";
    }
    this.confirming = false;
    return "none";
  }

  // ----------------------------------------------------------------- dessin

  draw(ctx: CanvasRenderingContext2D, width: number, height: number, sprites: SpriteBank | undefined, ready: boolean, version: string): void {
    if (!ready) {
      // Planches pas encore chargées : fond de nuit uni, pour ne pas montrer un placeholder qui va changer.
      ctx.fillStyle = "#0b1230";
      ctx.fillRect(0, 0, width, height);
      return;
    }
    this.relayout(ctx, width, height);
    const t = this.t;

    // 1. fond (cover, échelle entière)
    uiBegin(ctx);
    if (sprites?.image("ui_titre_fond")) {
      ctx.drawImage(sprites.image("ui_titre_fond")!, 0, 0, TITLE_BG_W, TITLE_BG_H, this.ox, this.oy, TITLE_BG_W * this.sf, TITLE_BG_H * this.sf);
    } else {
      this.drawPlaceholderBackground(ctx, t);
    }
    // étoiles qui scintillent : sprite 7×7 × 4 images, ou croix de repli
    const star = sprites?.image("ui_titre_etoile") ?? null;
    ctx.setTransform(1, 0, 0, 1, 0, 0);
    for (let i = 0; i < TITLE_TWINKLES.length; i++) {
      const f = Math.floor(t * 2.5 + i * 1.7) % 4;
      const dx = this.ox + TITLE_TWINKLES[i][0] * this.sf;
      const dy = this.oy + TITLE_TWINKLES[i][1] * this.sf;
      if (star) {
        const def = SPRITES.ui_titre_etoile;
        ctx.drawImage(star, f * def.frameWidth, 0, def.frameWidth, def.frameHeight, dx, dy, def.frameWidth * this.sf, def.frameHeight * this.sf);
      } else if (f !== 3) {
        const s = this.sf;
        ctx.fillStyle = f === 1 ? "#fff6d8" : "#b9c4ee";
        ctx.fillRect(dx + 2 * s, dy, s, 5 * s);
        ctx.fillRect(dx, dy + 2 * s, 5 * s, s);
      }
    }
    uiEnd(ctx);

    // 2. Poulpette (sprite idle, léger balancement ; repli : disque blanc)
    this.drawPoulpette(ctx, sprites, t);

    // 3. logo
    if (sprites?.image("ui_titre_logo")) {
      uiBegin(ctx);
      ctx.drawImage(sprites.image("ui_titre_logo")!, 0, 0, TITLE_LOGO_W, TITLE_LOGO_H, this.logoX, this.logoY, TITLE_LOGO_W * this.logoScale, TITLE_LOGO_H * this.logoScale);
      uiEnd(ctx);
    } else {
      this.drawLogoFallback(ctx, width);
    }

    // 4. boutons
    this.drawButton(ctx, sprites, this.playBtn, this.playBw, this.hasSave ? TITLE_CONTINUE : TITLE_PLAY, false);
    if (this.hasSave) {
      this.drawButton(ctx, sprites, this.newBtn, this.newBw, this.confirming ? TITLE_NEW_GAME_CONFIRM : TITLE_NEW_GAME, this.confirming);
    }

    // 5. version, discrète
    ctx.textAlign = "left";
    ctx.font = "10px monospace";
    ctx.fillStyle = "rgba(255,255,255,0.4)";
    ctx.fillText(version, 14, this.versionY);
  }

  private relayout(ctx: CanvasRenderingContext2D, width: number, height: number): void {
    // Clé numérique (pas de chaîne construite à chaque image)
    const key = this.layoutKey;
    if (key[0] === width && key[1] === height && key[2] === UI_PX.k && key[3] === UI_PX.dpr && key[4] === (this.hasSave ? 1 : 0)) return;
    key[0] = width;
    key[1] = height;
    key[2] = UI_PX.k;
    key[3] = UI_PX.dpr;
    key[4] = this.hasSave ? 1 : 0;
    const k = UI_PX.k;
    const wDev = Math.round(width * UI_PX.dpr);
    const hDev = Math.round(height * UI_PX.dpr);

    // fond : plus petit multiple entier de k qui couvre l'écran, centré
    let m = 1;
    while ((TITLE_BG_W * k * m < wDev || TITLE_BG_H * k * m < hDev) && m < 12) m++;
    this.sf = k * m;
    this.ox = Math.round((wDev - TITLE_BG_W * this.sf) / 2);
    this.oy = Math.round((hDev - TITLE_BG_H * this.sf) / 2);

    // logo : le plus grand multiple entier de k qui tient dans 60 % de la largeur et 36 % de la hauteur
    let lm = 1;
    while (TITLE_LOGO_W * k * (lm + 1) <= wDev * 0.6 && TITLE_LOGO_H * k * (lm + 1) <= hDev * 0.36) lm++;
    this.logoScale = k * lm;
    this.logoX = Math.round((wDev - TITLE_LOGO_W * this.logoScale) / 2);
    this.logoY = Math.round(hDev * 0.05);
    const logoCssW = (TITLE_LOGO_W * this.logoScale) / UI_PX.dpr;
    this.logoFont = `bold ${Math.max(14, Math.floor(logoCssW / (TITLE_GAME_NAME.length * 0.61)))}px monospace`;

    // Poulpette : multiple entier de k, ~30 % de la hauteur, centrée, au-dessus des boutons
    let pm = 1;
    while (48 * k * (pm + 1) <= hDev * 0.3) pm++;
    this.poulScale = k * pm;
    this.poulCx = Math.round(wDev / 2);
    this.poulTop = Math.round(hDev * 0.42);

    // boutons : tailles en pixels d'interface, positions en pixels CSS (zones de tap)
    ctx.font = "bold 15px monospace";
    const pad = 40; // CSS, de part et d'autre du libellé
    const wPlay = Math.max(ctx.measureText(TITLE_PLAY).width, ctx.measureText(TITLE_CONTINUE).width) + pad;
    const wNew = Math.max(ctx.measureText(TITLE_NEW_GAME).width, ctx.measureText(TITLE_NEW_GAME_CONFIRM).width) + pad;
    this.playBw = Math.max(2 * BUTTON_CAP + 4, uiLen(wPlay));
    this.newBw = Math.max(2 * BUTTON_CAP + 4, uiLen(wNew));
    const bh = BUTTON_H * UI_PX.css;
    const playW = this.playBw * UI_PX.css;
    const newW = this.newBw * UI_PX.css;
    const gap = 28;
    this.versionY = height - 10;
    this.playBtn.h = bh;
    this.newBtn.h = bh;
    this.playBtn.w = playW;
    this.newBtn.w = newW;
    if (!this.hasSave) {
      this.playBtn.x = (width - playW) / 2;
      this.playBtn.y = height * 0.8;
    } else if (playW + gap + newW <= width * 0.94) {
      const x0 = (width - (playW + gap + newW)) / 2;
      this.playBtn.x = x0;
      this.newBtn.x = x0 + playW + gap;
      this.playBtn.y = this.newBtn.y = height * 0.8;
    } else {
      // écran étroit : l'un sous l'autre
      this.newBtn.y = height - 22 - bh;
      this.playBtn.y = this.newBtn.y - 8 - bh;
      this.playBtn.x = (width - playW) / 2;
      this.newBtn.x = (width - newW) / 2;
    }
    // positions de tap ramenées sur la grille des pixels réels (et donc du dessin)
    this.snap(this.playBtn);
    if (this.hasSave) this.snap(this.newBtn);
  }

  private snap(r: Rect): void {
    r.x = toCss(toDevice(r.x));
    r.y = toCss(toDevice(r.y));
  }

  private drawPlaceholderBackground(ctx: CanvasRenderingContext2D, t: number): void {
    if (!this.skyGradient) {
      this.skyGradient = ctx.createLinearGradient(0, 0, 0, HORIZON);
      this.skyGradient.addColorStop(0, "#080d28");
      this.skyGradient.addColorStop(0.6, "#1a2556");
      this.skyGradient.addColorStop(0.92, "#4a4584");
      this.skyGradient.addColorStop(1, "#c8786c");
      this.seaGradient = ctx.createLinearGradient(0, HORIZON, 0, TITLE_BG_H);
      this.seaGradient.addColorStop(0, "#2c3a78");
      this.seaGradient.addColorStop(0.35, "#1b2a60");
      this.seaGradient.addColorStop(1, "#0a1232");
    }
    const sf = this.sf;
    ctx.setTransform(sf, 0, 0, sf, this.ox, this.oy);
    // ciel et mer
    ctx.fillStyle = this.skyGradient;
    ctx.fillRect(0, 0, TITLE_BG_W, HORIZON);
    ctx.fillStyle = this.seaGradient!;
    ctx.fillRect(0, HORIZON, TITLE_BG_W, TITLE_BG_H - HORIZON);
    // étoiles fixes
    for (let i = 0; i < STAR_COUNT; i++) {
      ctx.fillStyle = STARS[i * 4 + 3] === 1 ? "#fff2c8" : "#8e9cd6";
      ctx.fillRect(STARS[i * 4], STARS[i * 4 + 1], STARS[i * 4 + 2], STARS[i * 4 + 2]);
    }
    // lune
    ctx.fillStyle = "#f4e6c3";
    ctx.beginPath();
    ctx.arc(780, 70, 15, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#d9c79c";
    ctx.fillRect(775, 66, 4, 3);
    ctx.fillRect(783, 74, 3, 3);
    // l'île des Guilis à l'horizon : silhouette et petite cabane éclairée
    ctx.fillStyle = "#0a1022";
    ctx.beginPath();
    ctx.moveTo(110, HORIZON);
    ctx.lineTo(150, 196);
    ctx.lineTo(188, 184);
    ctx.lineTo(214, 178);
    ctx.lineTo(240, 186);
    ctx.lineTo(268, 180);
    ctx.lineTo(300, 194);
    ctx.lineTo(344, HORIZON);
    ctx.closePath();
    ctx.fill();
    ctx.fillRect(228, 168, 18, 12); // cabane
    ctx.fillRect(224, 164, 26, 4); // toit
    ctx.fillRect(196, 168, 3, 14); // palmier
    ctx.beginPath();
    ctx.arc(197, 166, 7, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = Math.floor(t * 1.3) % 5 === 4 ? "#c98a3a" : "#ffd76a"; // fenêtre qui vacille
    ctx.fillRect(235, 172, 4, 4);
    // reflets sur l'eau : tirets qui glissent lentement
    for (let i = 0; i < GLINT_COUNT; i++) {
      const len = GLINTS[i * 3 + 2];
      const x = (GLINTS[i * 3] + Math.floor(t * (3 + (i % 3)))) % (TITLE_BG_W + len) - len;
      ctx.fillStyle = i % 4 === 0 ? "#6a7fc4" : "#3b4d92";
      ctx.fillRect(x, GLINTS[i * 3 + 1], len, 1);
    }
  }

  private drawPoulpette(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, t: number): void {
    const s = this.poulScale;
    // balancement : montée et descente de 2 pixels d'interface au plus, par pas entiers
    const bob = Math.round(Math.sin(t * 1.7) * 2) * UI_PX.k;
    const img = sprites?.image("poulpette_idle") ?? null;
    uiBegin(ctx);
    if (img) {
      const def = SPRITES.poulpette_idle;
      const f = frameAt(t, def.frames, 4);
      ctx.drawImage(img, f * def.frameWidth, 0, def.frameWidth, def.frameHeight, this.poulCx - 24 * s, this.poulTop + bob, 48 * s, 48 * s);
    } else {
      const cx = this.poulCx;
      const cy = this.poulTop + bob + 20 * s;
      ctx.fillStyle = "#f4f1ff";
      ctx.beginPath();
      ctx.arc(cx, cy, 13 * s, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillRect(cx - 12 * s, cy + 6 * s, 24 * s, 8 * s); // tentacules
      ctx.fillStyle = "#2a1c24";
      ctx.fillRect(cx - 6 * s, cy - 2 * s, 3 * s, 4 * s);
      ctx.fillRect(cx + 3 * s, cy - 2 * s, 3 * s, 4 * s);
    }
    uiEnd(ctx);
  }

  private drawLogoFallback(ctx: CanvasRenderingContext2D, width: number): void {
    const cx = width / 2;
    const base = toCss(this.logoY) + (TITLE_LOGO_H * this.logoScale) / UI_PX.dpr / 2 + 10;
    ctx.textAlign = "center";
    ctx.font = this.logoFont;
    ctx.save();
    ctx.lineJoin = "round";
    ctx.lineWidth = 6;
    ctx.strokeStyle = "#2a1c24";
    ctx.strokeText(TITLE_GAME_NAME, cx, base);
    ctx.restore();
    ctx.fillStyle = "#ffd76a";
    ctx.fillText(TITLE_GAME_NAME, cx, base);
  }

  private drawButton(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, r: Rect, bwu: number, label: string, danger: boolean): void {
    ctx.font = "bold 15px monospace";
    ctx.textAlign = "center";
    const cx = r.x + r.w / 2;
    if (sprites?.image("ui_button")) {
      const k = UI_PX.k;
      const devX = Math.round(cx * UI_PX.dpr - (bwu * k) / 2);
      const devY = Math.round((r.y + r.h / 2) * UI_PX.dpr - (BUTTON_H * k) / 2);
      uiBegin(ctx);
      uiSlice(ctx, sprites, "ui_button", 0, devX, devY, bwu, BUTTON_H, BUTTON_CAP, 0);
      uiEnd(ctx);
      const baseline = toCss(devY + BUTTON_TEXT_ROW * k) + 5;
      ctx.save();
      ctx.lineJoin = "round";
      ctx.lineWidth = 3;
      ctx.strokeStyle = "#2a1c24";
      ctx.strokeText(label, cx, baseline);
      ctx.restore();
      ctx.fillStyle = danger ? "#ffc9bd" : "#ffffff";
      ctx.fillText(label, cx, baseline);
    } else {
      ctx.fillStyle = danger ? "rgba(176,72,60,0.92)" : "rgba(90,168,78,0.92)";
      ctx.beginPath();
      ctx.roundRect(r.x, r.y, r.w, r.h, 10);
      ctx.fill();
      ctx.strokeStyle = "#ffffff";
      ctx.lineWidth = 2;
      ctx.stroke();
      ctx.fillStyle = "#ffffff";
      ctx.fillText(label, cx, r.y + r.h / 2 + 5);
    }
  }
}
