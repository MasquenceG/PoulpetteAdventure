import { GuilisIsland } from "../world/GuilisIsland";
import { Player } from "./Player";

/** Monstre — placeholder : carré rouge qui patrouille. */
export class Monster {
  readonly size = 22;
  maxHp = 3;
  hp = 3;
  alive = true;
  private hurtTimer = 0;
  private patrolAngle = 0;
  private readonly originX: number;
  private readonly originY: number;
  private knockback = { x: 0, y: 0 };

  constructor(
    readonly id: string,
    public x: number,
    public y: number
  ) {
    this.originX = x;
    this.originY = y;
    this.patrolAngle = (x * 7 + y * 13) % (Math.PI * 2);
  }

  update(dt: number, player: Player, map: GuilisIsland): void {
    if (!this.alive) return;
    if (this.hurtTimer > 0) this.hurtTimer -= dt;

    const distToPlayer = Math.hypot(player.x - this.x, player.y - this.y);
    let vx: number;
    let vy: number;
    if (distToPlayer < 120) {
      // Poursuite du joueur
      vx = ((player.x - this.x) / distToPlayer) * 55;
      vy = ((player.y - this.y) / distToPlayer) * 55;
    } else {
      // Patrouille circulaire autour du point d'origine
      this.patrolAngle += dt * 0.8;
      const tx = this.originX + Math.cos(this.patrolAngle) * 40;
      const ty = this.originY + Math.sin(this.patrolAngle) * 40;
      vx = (tx - this.x) * 2;
      vy = (ty - this.y) * 2;
    }
    vx += this.knockback.x;
    vy += this.knockback.y;
    this.knockback.x *= Math.pow(0.001, dt);
    this.knockback.y *= Math.pow(0.001, dt);

    const half = this.size / 2;
    const nx = this.x + vx * dt;
    if (!map.collides(nx, this.y, half)) this.x = nx;
    const ny = this.y + vy * dt;
    if (!map.collides(this.x, ny, half)) this.y = ny;

    // Contact avec le joueur -> dégâts
    if (distToPlayer < half + player.radius) {
      player.takeHit(1, this.x, this.y);
    }
  }

  takeHit(damage: number, fromX: number, fromY: number): void {
    if (!this.alive) return;
    this.hp -= damage;
    this.hurtTimer = 0.2;
    const dx = this.x - fromX;
    const dy = this.y - fromY;
    const len = Math.hypot(dx, dy) || 1;
    this.knockback.x = (dx / len) * 320;
    this.knockback.y = (dy / len) * 320;
    if (this.hp <= 0) this.alive = false;
  }

  draw(ctx: CanvasRenderingContext2D): void {
    if (!this.alive) return;
    const half = this.size / 2;
    ctx.fillStyle = this.hurtTimer > 0 ? "#ffffff" : "#d13b3b";
    ctx.fillRect(this.x - half, this.y - half, this.size, this.size);
    // Barre de vie
    if (this.hp < this.maxHp) {
      ctx.fillStyle = "#00000088";
      ctx.fillRect(this.x - half, this.y - half - 8, this.size, 4);
      ctx.fillStyle = "#4caf50";
      ctx.fillRect(this.x - half, this.y - half - 8, (this.size * this.hp) / this.maxHp, 4);
    }
  }
}
