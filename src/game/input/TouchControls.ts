/**
 * Contrôles tactiles :
 * - joystick dynamique : apparaît là où le pouce se pose ;
 * - bouton d'attaque en bas à droite ;
 * - bouton d'inventaire en haut à droite ;
 * - détection de tap (pour cliquer sur les PNJ).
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

export class TouchControls {
  /** Direction normalisée du joystick (0,0 si inactif). */
  direction = { x: 0, y: 0 };

  onAttack: (() => void) | null = null;
  onInventory: (() => void) | null = null;
  onTap: ((tap: TapEvent) => void) | null = null;

  private joystickPointerId: number | null = null;
  private joystickOrigin = { x: 0, y: 0 };
  private joystickPos = { x: 0, y: 0 };
  private readonly joystickRadius = 48;

  private tapStart: { id: number; x: number; y: number; time: number } | null = null;

  private attackZone: ButtonZone = { cx: 0, cy: 0, r: 42 };
  private inventoryZone: ButtonZone = { cx: 0, cy: 0, r: 30 };
  private attackPressed = 0; // timestamp du dernier appui (pour le feedback visuel)

  constructor(canvas: HTMLCanvasElement) {
    canvas.addEventListener("pointerdown", (e) => this.onPointerDown(e));
    canvas.addEventListener("pointermove", (e) => this.onPointerMove(e));
    canvas.addEventListener("pointerup", (e) => this.onPointerUp(e));
    canvas.addEventListener("pointercancel", (e) => this.onPointerUp(e));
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
    const x = e.offsetX;
    const y = e.offsetY;
    if (this.inZone(x, y, this.attackZone)) {
      this.attackPressed = performance.now();
      this.onAttack?.();
      return;
    }
    if (this.inZone(x, y, this.inventoryZone)) {
      this.onInventory?.();
      return;
    }
    // Candidat tap + joystick
    this.tapStart = { id: e.pointerId, x, y, time: performance.now() };
    if (this.joystickPointerId === null) {
      this.joystickPointerId = e.pointerId;
      this.joystickOrigin = { x, y };
      this.joystickPos = { x, y };
    }
  }

  private onPointerMove(e: PointerEvent): void {
    if (e.pointerId !== this.joystickPointerId) return;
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

  /** Dessine le joystick et les boutons (coordonnées écran). */
  draw(ctx: CanvasRenderingContext2D): void {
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
    const pressed = performance.now() - this.attackPressed < 150;
    ctx.fillStyle = pressed ? "rgba(255,120,120,0.8)" : "rgba(255,255,255,0.25)";
    ctx.beginPath();
    ctx.arc(this.attackZone.cx, this.attackZone.cy, this.attackZone.r, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(255,255,255,0.6)";
    ctx.lineWidth = 2;
    ctx.stroke();
    ctx.fillStyle = "#ffffff";
    ctx.font = "bold 20px monospace";
    ctx.textAlign = "center";
    ctx.textBaseline = "middle";
    ctx.fillText("⚔", this.attackZone.cx, this.attackZone.cy);

    // Bouton d'inventaire
    ctx.fillStyle = "rgba(255,255,255,0.25)";
    ctx.beginPath();
    ctx.arc(this.inventoryZone.cx, this.inventoryZone.cy, this.inventoryZone.r, 0, Math.PI * 2);
    ctx.fill();
    ctx.strokeStyle = "rgba(255,255,255,0.6)";
    ctx.stroke();
    ctx.fillStyle = "#ffffff";
    ctx.fillText("🎒", this.inventoryZone.cx, this.inventoryZone.cy);
    ctx.textBaseline = "alphabetic";
  }
}
