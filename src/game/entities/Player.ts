import { GuilisIsland } from "../world/GuilisIsland";

/** Poulpette — placeholder : cercle blanc (pre-Alpha, pas d'assets). */
export class Player {
  x: number;
  y: number;
  readonly radius = 12;
  readonly speed = 130; // unités monde / seconde
  maxHp = 5;
  hp = 5;
  facing = { x: 0, y: 1 };
  /** Temps restant d'invulnérabilité après un coup reçu (s). */
  invulnTimer = 0;
  /** Temps restant de l'animation d'attaque (s). */
  attackTimer = 0;
  private knockback = { x: 0, y: 0 };

  constructor(x: number, y: number) {
    this.x = x;
    this.y = y;
  }

  update(dt: number, dir: { x: number; y: number }, map: GuilisIsland): void {
    if (this.invulnTimer > 0) this.invulnTimer -= dt;
    if (this.attackTimer > 0) this.attackTimer -= dt;

    let vx = dir.x * this.speed + this.knockback.x;
    let vy = dir.y * this.speed + this.knockback.y;
    this.knockback.x *= Math.pow(0.001, dt);
    this.knockback.y *= Math.pow(0.001, dt);

    if (dir.x !== 0 || dir.y !== 0) {
      const len = Math.hypot(dir.x, dir.y);
      this.facing = { x: dir.x / len, y: dir.y / len };
    }

    // Déplacement axe par axe pour glisser le long des murs
    const nx = this.x + vx * dt;
    if (!map.collides(nx, this.y, this.radius)) this.x = nx;
    const ny = this.y + vy * dt;
    if (!map.collides(this.x, ny, this.radius)) this.y = ny;
  }

  attack(): boolean {
    if (this.attackTimer > 0) return false;
    this.attackTimer = 0.3;
    return true;
  }

  /** Renvoie true si le coup a été pris (pas d'invulnérabilité). */
  takeHit(damage: number, fromX: number, fromY: number): boolean {
    if (this.invulnTimer > 0) return false;
    this.hp = Math.max(0, this.hp - damage);
    this.invulnTimer = 1;
    const dx = this.x - fromX;
    const dy = this.y - fromY;
    const len = Math.hypot(dx, dy) || 1;
    this.knockback.x = (dx / len) * 260;
    this.knockback.y = (dy / len) * 260;
    return true;
  }

  draw(ctx: CanvasRenderingContext2D): void {
    // Clignote pendant l'invulnérabilité
    if (this.invulnTimer > 0 && Math.floor(this.invulnTimer * 10) % 2 === 0) return;

    // Corps : cercle blanc
    ctx.fillStyle = "#ffffff";
    ctx.beginPath();
    ctx.arc(this.x, this.y, this.radius, 0, Math.PI * 2);
    ctx.fill();
    // Yeux : deux points sombres orientés vers la direction
    ctx.fillStyle = "#333366";
    const ex = this.facing.x * 4;
    const ey = this.facing.y * 4;
    ctx.beginPath();
    ctx.arc(this.x + ex - 3, this.y + ey - 2, 1.8, 0, Math.PI * 2);
    ctx.arc(this.x + ex + 3, this.y + ey - 2, 1.8, 0, Math.PI * 2);
    ctx.fill();

    // Arc d'attaque
    if (this.attackTimer > 0) {
      const angle = Math.atan2(this.facing.y, this.facing.x);
      ctx.strokeStyle = "rgba(255,255,255,0.8)";
      ctx.lineWidth = 4;
      ctx.beginPath();
      ctx.arc(this.x, this.y, this.radius + 12, angle - 0.9, angle + 0.9);
      ctx.stroke();
    }
  }
}
