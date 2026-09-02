/**
 * Contrôles tactiles :
 * - joystick dynamique : apparaît là où le pouce se pose ;
 * - bouton d'attaque en bas à droite (tap = attaque, maintien >= 300 ms
 *   puis relâche = Propulsion une fois débloquée) ;
 * - bouton d'inventaire en haut à droite (avec pastille de nouveauté) ;
 * - détection de tap (pour cliquer sur les PNJ et dans les panneaux).
 */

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

export class TouchControls {
  /** Direction normalisée du joystick (0,0 si inactif). */
  direction = { x: 0, y: 0 };

  onAttack: (() => void) | null = null;
  /** Relâche après maintien : déclenche la Propulsion. */
  onDash: (() => void) | null = null;
  onInventory: (() => void) | null = null;
  onTap: ((tap: TapEvent) => void) | null = null;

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

  private tapStart: { id: number; x: number; y: number; time: number } | null = null;
  private attackHold: { id: number; start: number } | null = null;

  private attackZone: ButtonZone = { cx: 0, cy: 0, r: 42 };
  private inventoryZone: ButtonZone = { cx: 0, cy: 0, r: 30 };
  private attackPressed = 0; // timestamp du dernier appui (pour le feedback visuel)

  constructor(private canvas: HTMLCanvasElement) {
    canvas.addEventListener("pointerdown", (e) => this.onPointerDown(e));
    canvas.addEventListener("pointermove", (e) => this.onPointerMove(e));
    canvas.addEventListener("pointerup", (e) => this.onPointerUp(e));
    canvas.addEventListener("pointercancel", (e) => this.onPointerCancel(e));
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
      this.onInventory?.();
      return;
    }
    // Candidat tap + joystick
    this.tapStart = { id: e.pointerId, x, y, time: performance.now() };
    if (this.inputMode === "game" && this.joystickPointerId === null) {
      this.joystickPointerId = e.pointerId;
      this.joystickOrigin = { x, y };
      this.joystickPos = { x, y };
    }
  }

  private onPointerMove(e: PointerEvent): void {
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
    if (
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
    if (this.tapStart?.id === e.pointerId) this.tapStart = null;
    if (e.pointerId === this.joystickPointerId) {
      this.joystickPointerId = null;
      this.direction = { x: 0, y: 0 };
    }
  }

  /** Dessine le joystick et les boutons (coordonnées écran). */
  draw(ctx: CanvasRenderingContext2D): void {
    // Un panneau couvre le jeu : aucun contrôle affiché ni actif
    if (this.inputMode === "panel") return;
    if (this.inputMode === "inventory") {
      this.drawBagButton(ctx);
      return;
    }
    // Joystick dynamique
    if (this.joystickPointerId !== null) {
      ctx.fillStyle = "rgba(255,255,255,0.15)";
      ctx.beginPath();
      ctx.arc(this.joystickOrigin.x, this.joystickOrigin.y, this.joystickRadius, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "rgba(255,255,255,0.45)";
      ctx.beginPath();
      ctx.arc(this.joystickPos.x, this.joystickPos.y, 22, 0, Math.PI * 2);
      ctx.fill();
    }

    // Bouton d'attaque
    const now = performance.now();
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

    this.drawBagButton(ctx);
    ctx.textBaseline = "alphabetic";
  }

  /** Bouton 🎒 : le seul qui reste actif quand le sac est ouvert. */
  private drawBagButton(ctx: CanvasRenderingContext2D): void {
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
    if (this.inventoryBadge) {
      ctx.fillStyle = "#ff8c2e";
      ctx.beginPath();
      ctx.arc(this.inventoryZone.cx + 20, this.inventoryZone.cy - 20, 9, 0, Math.PI * 2);
      ctx.fill();
      ctx.fillStyle = "#ffffff";
      ctx.font = "bold 13px monospace";
      ctx.fillText("!", this.inventoryZone.cx + 20, this.inventoryZone.cy - 19);
    }
    ctx.textBaseline = "alphabetic";
  }
}
