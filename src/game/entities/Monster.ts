import { GuilisIsland } from "../world/GuilisIsland";
import { Player } from "./Player";
import type { ItemId } from "../items";

export type MonsterKindId = "chatouilleux" | "pincefort" | "piquotin";

export interface MonsterKindDef {
  id: MonsterKindId;
  name: string;
  color: string;
  width: number;
  height: number;
  hp: number;
  patrolSpeed: number;
  chaseSpeed: number;
  detectRange: number;
  contactDamage: number;
  xp: number;
  /** Délai de réapparition (s). */
  respawn: number;
}

export const MONSTER_KINDS: Record<MonsterKindId, MonsterKindDef> = {
  chatouilleux: {
    id: "chatouilleux",
    name: "Chatouilleux",
    color: "#e04a6a",
    width: 22,
    height: 22,
    hp: 3,
    patrolSpeed: 30,
    chaseSpeed: 55,
    detectRange: 120,
    contactDamage: 1,
    xp: 5,
    respawn: 45
  },
  pincefort: {
    id: "pincefort",
    name: "Pincefort",
    color: "#e08a2e",
    width: 26,
    height: 18,
    hp: 5,
    patrolSpeed: 40,
    chaseSpeed: 75,
    detectRange: 90,
    contactDamage: 2,
    xp: 10,
    respawn: 90
  },
  piquotin: {
    id: "piquotin",
    name: "Piquotin",
    color: "#8a4ae0",
    width: 20,
    height: 20,
    hp: 2,
    patrolSpeed: 0,
    chaseSpeed: 150, // vitesse de charge
    detectRange: 70,
    contactDamage: 1, // 2 pendant la charge
    xp: 15,
    respawn: 120
  }
};

/** Tire le butin d'un monstre (spec game-master). */
export function rollLoot(kind: MonsterKindId): ItemId {
  const r = Math.random();
  if (kind === "pincefort") return r < 0.6 ? "algue" : "coquillage";
  if (kind === "piquotin") return r < 0.25 ? "perle" : "coquillage";
  return "coquillage";
}

type PiquotinState = "idle" | "telegraph" | "charge" | "rest";

const TELEGRAPH_TIME = 0.5;
const CHARGE_MAX_DIST = 60;
const REST_TIME = 1.5;

/** Monstre — placeholders : carré, rectangle ou losange coloré. */
export class Monster {
  readonly def: MonsterKindDef;
  hp: number;
  alive = true;
  private hurtTimer = 0;
  private patrolAngle: number;
  private readonly originX: number;
  private readonly originY: number;
  private knockback = { x: 0, y: 0 };
  // État du Piquotin (chargeur)
  private state: PiquotinState = "idle";
  private stateTimer = 0;
  private chargeDir = { x: 0, y: 1 };
  private chargeTraveled = 0;

  constructor(
    readonly kind: MonsterKindId,
    public x: number,
    public y: number
  ) {
    this.def = MONSTER_KINDS[kind];
    this.hp = this.def.hp;
    this.originX = x;
    this.originY = y;
    this.patrolAngle = (x * 7 + y * 13) % (Math.PI * 2);
  }

  update(dt: number, player: Player, map: GuilisIsland): void {
    if (!this.alive) return;
    if (this.hurtTimer > 0) this.hurtTimer -= dt;

    const distToPlayer = Math.hypot(player.x - this.x, player.y - this.y);
    let vx = 0;
    let vy = 0;

    if (this.kind === "piquotin") {
      vx = this.updatePiquotin(dt, player, distToPlayer);
      vy = this.pendingVy;
    } else if (distToPlayer < this.def.detectRange) {
      // Poursuite du joueur
      vx = ((player.x - this.x) / distToPlayer) * this.def.chaseSpeed;
      vy = ((player.y - this.y) / distToPlayer) * this.def.chaseSpeed;
    } else {
      // Patrouille circulaire autour du point d'origine
      this.patrolAngle += dt * 0.8;
      const tx = this.originX + Math.cos(this.patrolAngle) * 40;
      const ty = this.originY + Math.sin(this.patrolAngle) * 40;
      vx = (tx - this.x) * (this.def.patrolSpeed / 15);
      vy = (ty - this.y) * (this.def.patrolSpeed / 15);
    }

    vx += this.knockback.x;
    vy += this.knockback.y;
    this.knockback.x *= Math.pow(0.001, dt);
    this.knockback.y *= Math.pow(0.001, dt);

    const half = Math.max(this.def.width, this.def.height) / 2;
    const nx = this.x + vx * dt;
    const blockedX = map.collides(nx, this.y, half);
    if (!blockedX) this.x = nx;
    const ny = this.y + vy * dt;
    const blockedY = map.collides(this.x, ny, half);
    if (!blockedY) this.y = ny;
    // Une charge qui percute un obstacle s'arrête net
    if (this.state === "charge" && (blockedX || blockedY)) {
      this.state = "rest";
      this.stateTimer = REST_TIME;
    }

    if (this.state === "charge") this.chargeTraveled += Math.hypot(vx, vy) * dt;

    // Contact avec le joueur -> dégâts
    if (distToPlayer < half + player.radius) {
      const damage = this.state === "charge" ? 2 : this.def.contactDamage;
      player.takeHit(damage, this.x, this.y);
    }
  }

  private pendingVy = 0;

  /** Machine à états du Piquotin : repos -> télégraphe -> charge -> récupération. */
  private updatePiquotin(dt: number, player: Player, distToPlayer: number): number {
    this.stateTimer -= dt;
    let vx = 0;
    this.pendingVy = 0;
    switch (this.state) {
      case "idle":
        if (distToPlayer < this.def.detectRange) {
          this.state = "telegraph";
          this.stateTimer = TELEGRAPH_TIME;
        }
        break;
      case "telegraph":
        if (this.stateTimer <= 0) {
          if (distToPlayer < 1) {
            // Joueur pile sur le Piquotin : pas de direction fiable, on récupère
            this.state = "rest";
            this.stateTimer = REST_TIME;
            break;
          }
          this.chargeDir = { x: (player.x - this.x) / distToPlayer, y: (player.y - this.y) / distToPlayer };
          this.chargeTraveled = 0;
          this.state = "charge";
        }
        break;
      case "charge":
        vx = this.chargeDir.x * this.def.chaseSpeed;
        this.pendingVy = this.chargeDir.y * this.def.chaseSpeed;
        if (this.chargeTraveled >= CHARGE_MAX_DIST) {
          this.state = "rest";
          this.stateTimer = REST_TIME;
        }
        break;
      case "rest":
        if (this.stateTimer <= 0) this.state = "idle";
        break;
    }
    return vx;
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
    let w = this.def.width;
    let h = this.def.height;
    // Télégraphe du Piquotin : il gonfle de 20 %
    if (this.state === "telegraph") {
      w *= 1.2;
      h *= 1.2;
    }
    ctx.fillStyle = this.hurtTimer > 0 ? "#ffffff" : this.def.color;
    if (this.kind === "piquotin") {
      // Losange
      ctx.beginPath();
      ctx.moveTo(this.x, this.y - h / 2);
      ctx.lineTo(this.x + w / 2, this.y);
      ctx.lineTo(this.x, this.y + h / 2);
      ctx.lineTo(this.x - w / 2, this.y);
      ctx.closePath();
      ctx.fill();
    } else {
      ctx.fillRect(this.x - w / 2, this.y - h / 2, w, h);
    }
    // Barre de vie
    if (this.hp < this.def.hp) {
      ctx.fillStyle = "#00000088";
      ctx.fillRect(this.x - w / 2, this.y - h / 2 - 8, w, 4);
      ctx.fillStyle = "#4caf50";
      ctx.fillRect(this.x - w / 2, this.y - h / 2 - 8, (w * this.hp) / this.def.hp, 4);
    }
  }
}
