import { GameMap } from "../world/GameMap";
import type { Player } from "./Player";
import type { SpriteBank } from "../render/Sprites";

const BUBBLE_SPEED = 90; // unités/s : esquivable même en haut-fond
const BUBBLE_LIFE = 3; // s
const BUBBLE_RADIUS = 7;
const POOL_SIZE = 24;

interface Bubble {
  active: boolean;
  x: number;
  y: number;
  vx: number;
  vy: number;
  ttl: number;
}

/**
 * Pool de bulles pré-alloué : aucune allocation pendant le jeu
 * (règle de performance mobile du projet).
 */
export class BubblePool {
  private readonly bubbles: Bubble[] = [];
  private next = 0;

  constructor() {
    for (let i = 0; i < POOL_SIZE; i++) {
      this.bubbles.push({ active: false, x: 0, y: 0, vx: 0, vy: 0, ttl: 0 });
    }
  }

  /** Tire une bulle depuis (x,y) vers une direction normalisée. */
  spawn(x: number, y: number, dirX: number, dirY: number): void {
    const b = this.bubbles[this.next];
    this.next = (this.next + 1) % POOL_SIZE;
    b.active = true;
    b.x = x;
    b.y = y;
    b.vx = dirX * BUBBLE_SPEED;
    b.vy = dirY * BUBBLE_SPEED;
    b.ttl = BUBBLE_LIFE;
  }

  /** Désactive toutes les bulles (changement de carte). */
  clear(): void {
    for (const b of this.bubbles) b.active = false;
  }

  /**
   * Avance les bulles ; renvoie true si le joueur vient d'être touché.
   * Une bulle éclate au contact du joueur, d'un mur, ou en fin de vie.
   */
  update(dt: number, player: Player, map: GameMap): boolean {
    let hit = false;
    for (const b of this.bubbles) {
      if (!b.active) continue;
      b.ttl -= dt;
      b.x += b.vx * dt;
      b.y += b.vy * dt;
      if (b.ttl <= 0 || map.collides(b.x, b.y, BUBBLE_RADIUS)) {
        b.active = false;
        continue;
      }
      if (Math.hypot(b.x - player.x, b.y - player.y) < BUBBLE_RADIUS + player.radius) {
        // La Propulsion traverse les bulles (invulnérabilité)
        if (player.takeHit(1, b.x, b.y)) hit = true;
        b.active = false;
      }
    }
    return hit;
  }

  /** Éclate les bulles à portée d'une attaque ; renvoie le nombre éclaté. */
  popNear(x: number, y: number, range: number): number {
    let popped = 0;
    for (const b of this.bubbles) {
      if (!b.active) continue;
      if (Math.hypot(b.x - x, b.y - y) < range) {
        b.active = false;
        popped++;
      }
    }
    return popped;
  }

  draw(ctx: CanvasRenderingContext2D, time: number, sprites?: SpriteBank): void {
    const hasSprite = sprites?.has("fx_bubble") === true;
    for (const b of this.bubbles) {
      if (!b.active) continue;
      if (hasSprite && sprites.draw(ctx, "fx_bubble", 0, b.x, b.y)) continue;
      const wobble = Math.sin(time * 8 + b.x) * 0.8;
      ctx.fillStyle = "rgba(191,230,224,0.75)";
      ctx.beginPath();
      ctx.arc(b.x, b.y, BUBBLE_RADIUS + wobble, 0, Math.PI * 2);
      ctx.fill();
      ctx.strokeStyle = "rgba(255,255,255,0.9)";
      ctx.lineWidth = 1.5;
      ctx.stroke();
    }
  }
}
