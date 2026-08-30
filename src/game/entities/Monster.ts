import { GameMap } from "../world/GameMap";
import { Player } from "./Player";
import type { ItemId } from "../items";
import { frameAt, type SpriteBank, type SpriteId } from "../render/Sprites";

export type MonsterKindId = "chatouilleux" | "pincefort" | "piquotin" | "gloutonet";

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

/** Planche de sprites correspondant à chaque type de monstre. */
const MONSTER_SPRITES: Record<MonsterKindId, SpriteId> = {
  chatouilleux: "monster_chatouilleux",
  pincefort: "monster_pincefort",
  piquotin: "monster_piquotin",
  gloutonet: "monster_gloutonet"
};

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
  },
  gloutonet: {
    id: "gloutonet",
    name: "Gloutonet",
    color: "#6fa8c4",
    width: 26,
    height: 26,
    hp: 8,
    patrolSpeed: 18,
    chaseSpeed: 0, // ne poursuit jamais : il recule et crache des bulles
    detectRange: 200,
    contactDamage: 1,
    xp: 25,
    respawn: 100
  }
};

/** Tire le butin d'un monstre (spec game-master). */
export function rollLoot(kind: MonsterKindId): ItemId {
  const r = Math.random();
  if (kind === "pincefort") return r < 0.6 ? "algue" : "coquillage";
  if (kind === "piquotin") return r < 0.3 ? "perle" : "coquillage";
  if (kind === "gloutonet") {
    if (r < 0.4) return "perle";
    return r < 0.7 ? "sucrebulle" : "coquillage";
  }
  return "coquillage";
}

type MonsterState = "idle" | "telegraph" | "charge" | "rest" | "kite";

const TELEGRAPH_TIME = 0.5;
const CHARGE_MAX_DIST = 60;
const REST_TIME = 1.5;
const TILE_OFFSET = 32;

// Gloutonet (ennemi à distance)
const GLOUTONET_TELEGRAPH = 0.45;
const GLOUTONET_SHOT_COOLDOWN = 2.2;
const GLOUTONET_KITE_RANGE = 60; // en deçà, il recule
const GLOUTONET_KITE_SPEED = 45;
const GLOUTONET_KITE_TIME = 1;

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
  private state: MonsterState = "idle";
  private stateTimer = 0;
  private chargeDir = { x: 0, y: 1 };
  private chargeTraveled = 0;
  /** Gloutonet : temps restant avant de pouvoir recracher une bulle. */
  private shotTimer = 0;
  /** Appelé quand le Gloutonet tire (le jeu fournit le pool de bulles). */
  onShoot: ((x: number, y: number, dirX: number, dirY: number) => void) | null = null;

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
    // Désynchronise les tirs des Gloutonets voisins (0 / 0,55 / 1,1 / 1,65 s)
    if (kind === "gloutonet") this.shotTimer = ((x + y) / TILE_OFFSET) % 4 * 0.55;
  }

  update(dt: number, player: Player, map: GameMap): void {
    if (!this.alive) return;
    if (this.hurtTimer > 0) this.hurtTimer -= dt;

    const distToPlayer = Math.hypot(player.x - this.x, player.y - this.y);
    let vx = 0;
    let vy = 0;

    if (this.kind === "piquotin") {
      vx = this.updatePiquotin(dt, player, distToPlayer);
      vy = this.pendingVy;
    } else if (this.kind === "gloutonet") {
      vx = this.updateGloutonet(dt, player, distToPlayer);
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

  /**
   * Gloutonet : il ne poursuit jamais. Il recule si on l'approche,
   * et crache une bulle télégraphiée quand le joueur est à portée.
   */
  private updateGloutonet(dt: number, player: Player, distToPlayer: number): number {
    if (this.shotTimer > 0) this.shotTimer -= dt;
    this.stateTimer -= dt;
    let vx = 0;
    this.pendingVy = 0;

    switch (this.state) {
      case "telegraph":
        if (this.stateTimer <= 0) {
          const len = distToPlayer || 1;
          this.onShoot?.(this.x, this.y, (player.x - this.x) / len, (player.y - this.y) / len);
          this.shotTimer = GLOUTONET_SHOT_COOLDOWN;
          this.state = "idle";
        }
        break;
      case "kite": {
        // Recule en s'éloignant du joueur
        const len = distToPlayer || 1;
        vx = ((this.x - player.x) / len) * GLOUTONET_KITE_SPEED;
        this.pendingVy = ((this.y - player.y) / len) * GLOUTONET_KITE_SPEED;
        if (this.stateTimer <= 0) this.state = "idle";
        break;
      }
      default:
        if (distToPlayer < GLOUTONET_KITE_RANGE) {
          this.state = "kite";
          this.stateTimer = GLOUTONET_KITE_TIME;
        } else if (distToPlayer < this.def.detectRange && this.shotTimer <= 0) {
          this.state = "telegraph";
          this.stateTimer = GLOUTONET_TELEGRAPH;
        } else {
          // Dérive lente autour du point d'origine
          this.patrolAngle += dt * 0.5;
          const tx = this.originX + Math.cos(this.patrolAngle) * 24;
          const ty = this.originY + Math.sin(this.patrolAngle) * 24;
          vx = (tx - this.x) * (this.def.patrolSpeed / 15);
          this.pendingVy = (ty - this.y) * (this.def.patrolSpeed / 15);
        }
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

  draw(ctx: CanvasRenderingContext2D, sprites?: SpriteBank, time = 0): void {
    if (!this.alive) return;
    if (sprites && this.drawSprite(ctx, sprites, time)) {
      this.drawHealthBar(ctx, this.def.width, this.def.height);
      return;
    }
    this.drawPlaceholder(ctx);
  }

  /** Le télégraphe (gonflement) est rejoué à l'identique avec les sprites. */
  private drawSprite(ctx: CanvasRenderingContext2D, sprites: SpriteBank, time: number): boolean {
    const id = MONSTER_SPRITES[this.kind];
    if (!sprites.has(id)) return false;
    // Le Gloutonet a une frame de télégraphe dédiée
    const frame = this.kind === "gloutonet" ? (this.state === "telegraph" ? 1 : 0) : frameAt(time, 1);
    const telegraphing = this.state === "telegraph";
    if (telegraphing && this.kind !== "gloutonet") {
      ctx.save();
      ctx.translate(this.x, this.y);
      ctx.scale(1.2, 1.2);
      ctx.translate(-this.x, -this.y);
    }
    const drawn = sprites.draw(ctx, id, frame, this.x, this.y);
    if (telegraphing && this.kind !== "gloutonet") ctx.restore();
    // Éclair blanc au moment du coup
    if (drawn && this.hurtTimer > 0) {
      ctx.save();
      ctx.globalCompositeOperation = "lighter";
      ctx.globalAlpha = 0.6;
      sprites.draw(ctx, id, frame, this.x, this.y);
      ctx.restore();
    }
    return drawn;
  }

  private drawHealthBar(ctx: CanvasRenderingContext2D, w: number, h: number): void {
    if (this.hp >= this.def.hp) return;
    ctx.fillStyle = "#00000088";
    ctx.fillRect(this.x - w / 2, this.y - h / 2 - 8, w, 4);
    ctx.fillStyle = "#4caf50";
    ctx.fillRect(this.x - w / 2, this.y - h / 2 - 8, (w * this.hp) / this.def.hp, 4);
  }

  /** Rendu placeholder : carré, rectangle ou losange coloré. */
  private drawPlaceholder(ctx: CanvasRenderingContext2D): void {
    let w = this.def.width;
    let h = this.def.height;
    // Télégraphe du Piquotin : il gonfle de 20 %
    if (this.state === "telegraph") {
      w *= 1.2;
      h *= 1.2;
    }
    ctx.fillStyle = this.hurtTimer > 0 ? "#ffffff" : this.def.color;
    if (this.kind === "gloutonet") {
      ctx.beginPath();
      ctx.arc(this.x, this.y, w / 2, 0, Math.PI * 2);
      ctx.fill();
      ctx.strokeStyle = "#bfe6e0";
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.arc(this.x, this.y, w / 4, 0, Math.PI * 2);
      ctx.stroke();
    } else if (this.kind === "piquotin") {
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
    this.drawHealthBar(ctx, w, h);
  }
}
