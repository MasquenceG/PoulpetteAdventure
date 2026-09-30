/**
 * Contrôles tactiles :
 * - joystick dynamique : apparaît là où le pouce se pose ;
 * - bouton d'attaque en bas à droite (tap = attaque, maintien >= 300 ms
 *   puis relâche = Propulsion une fois débloquée) ;
 * - bouton d'inventaire en haut à droite (avec pastille de nouveauté) ;
 * - détection de tap (pour cliquer sur les PNJ et dans les panneaux).
 */

import type { SpriteBank } from "../render/Sprites";
import { UI_PX, uiSpriteCentered } from "../ui/UiPixels";

export interface TapEvent {
  x: number; // coordonnées écran (CSS px)
  y: number;
}

interface ButtonZone {
  cx: number;
  cy: number;
  r: number;
}

const HOLD_THRESHOLD_MS = 300;
/** Perles de la jauge de Propulsion (`ui_dash_ring` : frames 0..12, 13 = prête). */
const DASH_PIPS = 12;

/**
 * Ce qui est actif selon ce qui est ouvert par-dessus le jeu.
 * - `game` : joystick et boutons ⚔ / 🎒 répondent normalement.
 * - `inventory` : seul 🎒 reste actif, c'est lui qui referme le sac.
 * - `panel` : plus aucun bouton. Un panneau plein écran (carte du monde,
 *   maison) ou un dialogue occupe l'écran, et **tout tap doit lui parvenir** —
 *   sans quoi les boutons du HUD, invisibles mais toujours à l'écoute,
 *   avalent les taps qui tombent sur leur ancienne zone.
 */
export type InputMode = "game" | "inventory" | "panel";

/**
 * Étapes d'un geste transmis au panneau du Sac (mode `inventory`) : pose,
 * déplacement, levée, annulation système.
 */
export type PanelPointerPhase = "down" | "move" | "up" | "cancel";

export class TouchControls {
  /** Direction normalisée du joystick (0,0 si inactif). */
  direction = { x: 0, y: 0 };

  onAttack: (() => void) | null = null;
  /** Relâche après maintien : déclenche la Propulsion. */
  onDash: (() => void) | null = null;
  onInventory: (() => void) | null = null;
  onTap: ((tap: TapEvent) => void) | null = null;
  /**
   * Mode `inventory` seulement : chaque étape du geste d'un doigt posé hors
   * des boutons (coordonnées CSS, horloge des événements, identifiant du
   * pointeur). À la levée (`up`), renvoie true si le geste était un glissé :
   * le tap n'est alors PAS émis (un glissé ne consomme jamais un objet).
   */
  onPanelPointer: ((phase: PanelPointerPhase, x: number, y: number, time: number, id: number) => boolean) | null = null;
  /** Mode `inventory` seulement : molette de la souris (delta, mode : 0 pixels, 1 lignes, 2 pages). */
  onPanelWheel: ((deltaY: number, deltaMode: number) => void) | null = null;

  /** Renseigné par le jeu à chaque frame : voir InputMode. */
  inputMode: InputMode = "game";

  /** États alimentés par le jeu pour l'affichage (mutés, pas réalloués). */
  dashUnlocked = false;
  /** 0 = prête, 1 = vient d'être utilisée. */
  dashCooldownFrac = 0;
  inventoryBadge = false;

  private joystickPointerId: number | null = null;
  private joystickOrigin = { x: 0, y: 0 };
  private joystickPos = { x: 0, y: 0 };
  private readonly joystickRadius = 48;

  private tapStart: { id: number; x: number; y: number; time: number; mode: InputMode } | null = null;
  private attackHold: { id: number; start: number } | null = null;

  private attackZone: ButtonZone = { cx: 0, cy: 0, r: 42 };
  private inventoryZone: ButtonZone = { cx: 0, cy: 0, r: 30 };
  private attackPressed = 0; // timestamp du dernier appui (pour le feedback visuel)
  private inventoryPressed = 0; // idem pour le bouton du Sac (frame « appuyé » du sprite)

  constructor(private canvas: HTMLCanvasElement) {
    canvas.addEventListener("pointerdown", (e) => this.onPointerDown(e));
    canvas.addEventListener("pointermove", (e) => this.onPointerMove(e));
    canvas.addEventListener("pointerup", (e) => this.onPointerUp(e));
    canvas.addEventListener("pointercancel", (e) => this.onPointerCancel(e));
    // Non passif : le panneau du Sac ouvert garde la molette pour lui (pas de zoom de page)
    canvas.addEventListener("wheel", (e) => this.onWheel(e), { passive: false });
  }

  private onWheel(e: WheelEvent): void {
    if (this.inputMode !== "inventory" || !this.onPanelWheel) return;
    e.preventDefault();
    this.onPanelWheel(e.deltaY, e.deltaMode);
  }

  /** À appeler quand la taille du canvas change (CSS px). */
  layout(width: number, height: number): void {
    this.attackZone = { cx: width - 70, cy: height - 70, r: 42 };
    this.inventoryZone = { cx: width - 46, cy: 46, r: 30 };
  }

  private inZone(x: number, y: number, z: ButtonZone): boolean {
    return Math.hypot(x - z.cx, y - z.cy) <= z.r;
  }

  private onPointerDown(e: PointerEvent): void {
    // Garantit la réception du pointerup même si le doigt sort du canvas
    try {
      this.canvas.setPointerCapture(e.pointerId);
    } catch {
      // Pointeur déjà terminé : sans importance.
    }
    const x = e.offsetX;
    const y = e.offsetY;
    if (this.inputMode === "game" && this.inZone(x, y, this.attackZone)) {
      // L'attaque part à l'appui : le maintien n'ajoute aucune latence.
      this.attackPressed = performance.now();
      this.attackHold = { id: e.pointerId, start: this.attackPressed };
      this.onAttack?.();
      return;
    }
    if (this.inputMode !== "panel" && this.inZone(x, y, this.inventoryZone)) {
      this.inventoryPressed = performance.now();
      this.onInventory?.();
      return;
    }
    // Candidat tap + joystick
    this.tapStart = { id: e.pointerId, x, y, time: performance.now(), mode: this.inputMode };
    if (this.inputMode === "inventory") this.onPanelPointer?.("down", x, y, e.timeStamp, e.pointerId);
    if (this.inputMode === "game" && this.joystickPointerId === null) {
      this.joystickPointerId = e.pointerId;
      this.joystickOrigin = { x, y };
      this.joystickPos = { x, y };
    }
  }

  private onPointerMove(e: PointerEvent): void {
    if (this.inputMode === "inventory" && this.tapStart?.id === e.pointerId) {
      this.onPanelPointer?.("move", e.offsetX, e.offsetY, e.timeStamp, e.pointerId);
    }
    if (e.pointerId !== this.joystickPointerId || this.inputMode !== "game") return;
    const x = e.offsetX;
    const y = e.offsetY;
    let dx = x - this.joystickOrigin.x;
    let dy = y - this.joystickOrigin.y;
    const len = Math.hypot(dx, dy);
    if (len > this.joystickRadius) {
      dx = (dx / len) * this.joystickRadius;
      dy = (dy / len) * this.joystickRadius;
    }
    this.joystickPos = { x: this.joystickOrigin.x + dx, y: this.joystickOrigin.y + dy };
    // Zone morte de 20% pour éviter les micro-mouvements
    if (len > this.joystickRadius * 0.2) {
      this.direction = { x: dx / this.joystickRadius, y: dy / this.joystickRadius };
    } else {
      this.direction = { x: 0, y: 0 };
    }
  }

  private onPointerUp(e: PointerEvent): void {
    if (this.attackHold && this.attackHold.id === e.pointerId) {
      if (performance.now() - this.attackHold.start >= HOLD_THRESHOLD_MS) {
        this.onDash?.();
      }
      this.attackHold = null;
    }
    // Glissé dans le panneau du Sac : le panneau tranche, et un glissé n'est jamais un tap.
    // Un doigt posé en mode `game` puis relevé Sac ouvert (ouvert par un autre doigt) n'a jamais été
    // relayé au panneau : son tap ne doit pas tomber dans le panneau (`stale`).
    const stale = this.inputMode === "inventory" && this.tapStart?.id === e.pointerId && this.tapStart.mode !== "inventory";
    const dragged =
      stale ||
      (this.inputMode === "inventory" &&
        this.tapStart?.id === e.pointerId &&
        (this.onPanelPointer?.("up", e.offsetX, e.offsetY, e.timeStamp, e.pointerId) ?? false));
    if (
      !dragged &&
      this.tapStart &&
      this.tapStart.id === e.pointerId &&
      performance.now() - this.tapStart.time < 250 &&
      Math.hypot(e.offsetX - this.tapStart.x, e.offsetY - this.tapStart.y) < 12
    ) {
      this.onTap?.({ x: e.offsetX, y: e.offsetY });
    }
    if (this.tapStart?.id === e.pointerId) this.tapStart = null;
    if (e.pointerId === this.joystickPointerId) {
      this.joystickPointerId = null;
      this.direction = { x: 0, y: 0 };
    }
  }

  private onPointerCancel(e: PointerEvent): void {
    // Pas de dash sur une annulation système
    if (this.attackHold?.id === e.pointerId) this.attackHold = null;
    if (this.tapStart?.id === e.pointerId) {
      if (this.inputMode === "inventory") this.onPanelPointer?.("cancel", e.offsetX, e.offsetY, e.timeStamp, e.pointerId);
      this.tapStart = null;
    }
    if (e.pointerId === this.joystickPointerId) {
      this.joystickPointerId = null;
      this.direction = { x: 0, y: 0 };
    }
  }

  /** Dessine le joystick et les boutons (coordonnées écran). */
  draw(ctx: CanvasRenderingContext2D, sprites?: SpriteBank): void {
    // Un panneau couvre le jeu : aucun contrôle affiché ni actif
    if (this.inputMode === "panel") return;
    if (this.inputMode === "inventory") {
      this.drawBagButton(ctx, sprites);
      return;
    }
    // Joystick dynamique : anneau de laiton là où le pouce s'est posé,
    // pastille crème qui le suit (sprites) ; repli : disques translucides.
    if (this.joystickPointerId !== null) {
      const o = this.joystickOrigin;
      const p = this.joystickPos;
      // Les deux planches doivent être prêtes avant de peindre la base : sinon
      // le repli la redessinerait par-dessus.
      if (
        !sprites?.image("ui_stick_base") ||
        !sprites.image("ui_stick_knob") ||
        !uiSpriteCentered(ctx, sprites, "ui_stick_base", 0, o.x, o.y) ||
        !uiSpriteCentered(ctx, sprites, "ui_stick_knob", 0, p.x, p.y)
      ) {
        ctx.fillStyle = "rgba(255,255,255,0.15)";
        ctx.beginPath();
        ctx.arc(o.x, o.y, this.joystickRadius, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "rgba(255,255,255,0.45)";
        ctx.beginPath();
        ctx.arc(p.x, p.y, 22, 0, Math.PI * 2);
        ctx.fill();
      }
    }

    // Bouton d'attaque
    const now = performance.now();
    if (this.drawAttackButton(ctx, sprites, now)) {
      this.drawBagButton(ctx, sprites);
      return;
    }
    const pressed = now - this.attackPressed < 150;
    ctx.fillStyle = pressed ? "rgba(255,120,120,0.8)" : "rgba(255,255,255,0.25)";
    ctx.beginPath();
    ctx.arc(this.attackZone.cx, this.attackZone.cy, this.attackZone.r, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(255,255,255,0.6)";
    ctx.lineWidth = 2;
    ctx.stroke();

    if (this.dashUnlocked) {
      // Anneau extérieur : recharge de la Propulsion (plein = prête)
      const ready = 1 - this.dashCooldownFrac;
      ctx.strokeStyle = ready >= 1 ? "rgba(120,200,255,0.9)" : "rgba(120,200,255,0.35)";
      ctx.lineWidth = 4;
      ctx.beginPath();
      ctx.arc(
        this.attackZone.cx,
        this.attackZone.cy,
        this.attackZone.r + 6,
        -Math.PI / 2,
        -Math.PI / 2 + Math.PI * 2 * ready
      );
      ctx.stroke();
      // Maintien en cours : anneau intérieur qui se remplit
      if (this.attackHold) {
        const holdFrac = Math.min(1, (now - this.attackHold.start) / HOLD_THRESHOLD_MS);
        ctx.strokeStyle = holdFrac >= 1 ? "rgba(255,255,255,0.95)" : "rgba(255,255,255,0.5)";
        ctx.lineWidth = 5;
        ctx.beginPath();
        ctx.arc(
          this.attackZone.cx,
          this.attackZone.cy,
          this.attackZone.r - 8,
          -Math.PI / 2,
          -Math.PI / 2 + Math.PI * 2 * holdFrac
        );
        ctx.stroke();
      }
    }

    ctx.fillStyle = "#ffffff";
    ctx.font = "bold 20px monospace";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText("⚔", this.attackZone.cx, this.attackZone.cy);

    this.drawBagButton(ctx, sprites);
    ctx.textBaseline = "alphabetic";
  }

  /**
   * Bouton d'attaque en sprite (`ui_attack_button`, pixels d'interface)
   * centré sur sa zone de tap : enfoncé 150 ms après un appui et pendant tout
   * le maintien ; une fois la Propulsion débloquée, le liseré se remplit de
   * laiton pendant le maintien (1/3, 2/3, chargé = relâcher lance la
   * Propulsion) et la jauge `ui_dash_ring` (12 perles, même centre) montre
   * la recharge, toutes les perles d'or quand elle est prête. Renvoie false
   * sans les planches : le rendu vectoriel reprend.
   */
  private drawAttackButton(ctx: CanvasRenderingContext2D, sprites: SpriteBank | undefined, now: number): boolean {
    if (!sprites?.image("ui_attack_button") || (this.dashUnlocked && !sprites.image("ui_dash_ring"))) return false;
    const z = this.attackZone;
    const hold = this.attackHold;
    let frame = hold !== null || now - this.attackPressed < 150 ? 1 : 0;
    if (this.dashUnlocked) {
      if (hold !== null) {
        const holdFrac = (now - hold.start) / HOLD_THRESHOLD_MS;
        if (holdFrac >= 1) frame = 4;
        else if (holdFrac >= 2 / 3) frame = 3;
        else if (holdFrac >= 1 / 3) frame = 2;
      }
      const ready = 1 - this.dashCooldownFrac;
      const pips = ready >= 1 ? DASH_PIPS + 1 : Math.max(0, Math.min(DASH_PIPS, Math.floor(ready * DASH_PIPS)));
      uiSpriteCentered(ctx, sprites, "ui_dash_ring", pips, z.cx, z.cy);
    }
    return uiSpriteCentered(ctx, sprites, "ui_attack_button", frame, z.cx, z.cy);
  }

  /**
   * Bouton du Sac : le seul qui reste actif quand le sac est ouvert.
   * Sprite `ui_bag_button` (pixels d'interface, voir `ui/UiPixels.ts`)
   * centré sur la zone de tap — sac fermé, ou ouvert quand c'est lui qui
   * referme le Sac, et enfoncé 150 ms après un appui. Repli sans sprite :
   * cercle translucide et 🎒.
   */
  private drawBagButton(ctx: CanvasRenderingContext2D, sprites?: SpriteBank): void {
    const z = this.inventoryZone;
    const pressed = performance.now() - this.inventoryPressed < 150;
    const frame = (this.inputMode === "inventory" ? 2 : 0) + (pressed ? 1 : 0);
    if (uiSpriteCentered(ctx, sprites, "ui_bag_button", frame, z.cx, z.cy)) {
      // Pastille « nouveau » sur le haut droit du médaillon (face centrée
      // 2 px au-dessus du centre du cadre) : décalage en pixels d'interface.
      if (this.inventoryBadge) {
        const u = UI_PX.css;
        if (!uiSpriteCentered(ctx, sprites, "ui_badge", 0, z.cx + 14 * u, z.cy - 16 * u)) {
          this.drawBadgeFallback(ctx);
        }
      }
      return;
    }
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.font = "bold 20px monospace";
    ctx.fillStyle = "rgba(255,255,255,0.25)";
    ctx.beginPath();
    ctx.arc(this.inventoryZone.cx, this.inventoryZone.cy, this.inventoryZone.r, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(255,255,255,0.6)";
    ctx.lineWidth = 2;
    ctx.stroke();
    ctx.fillStyle = "#ffffff";
    ctx.fillText("🎒", this.inventoryZone.cx, this.inventoryZone.cy);

    // Pastille « quelque chose de nouveau »
    if (this.inventoryBadge) this.drawBadgeFallback(ctx);
    ctx.textBaseline = "alphabetic";
  }

  /** Pastille « nouveau » vectorielle (repli sans `ui_badge`). */
  private drawBadgeFallback(ctx: CanvasRenderingContext2D): void {
    ctx.fillStyle = "#ff8c2e";
    ctx.beginPath();
    ctx.arc(this.inventoryZone.cx + 20, this.inventoryZone.cy - 20, 9, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#ffffff";
    ctx.font = "bold 13px monospace";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText("!", this.inventoryZone.cx + 20, this.inventoryZone.cy - 19);
    ctx.textBaseline = "alphabetic";
  }
}
