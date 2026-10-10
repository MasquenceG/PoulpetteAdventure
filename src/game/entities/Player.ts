import { GameMap } from "../world/GameMap";
import { frameAt, frameOnce, type SpriteBank } from "../render/Sprites";
import type { CutoutBank } from "../render/CutoutBank";
import type { CutoutPose, CutoutView } from "../render/Cutout";
import { TILE, TILE_SPEED } from "../constants";
import { DEBUG } from "../debug";
import {
  HOUSE_DASH_COOLDOWN,
  HOUSE_HP_BONUS,
  LEVEL_CAP,
  SKILL_UNLOCK_LEVEL,
  statsForLevel,
  xpForLevel
} from "../stats";

const DASH_DISTANCE = 96; // 3 tuiles
const DASH_DURATION = 0.18; // s

/** Durée d'un coup (s) : animation, zone dessinée et délai entre deux coups. */
export const ATTACK_DURATION = 0.3;
/** Portée du coup au-delà du corps de Poulpette (unités monde). */
export const ATTACK_REACH = 26;
/** Un monstre est touché si cos(angle avec l'orientation) dépasse ce seuil. */
export const ATTACK_MIN_DOT = -0.2;
/** Demi-angle de la zone touchée (≈ 101,5°), pour la dessiner. */
const ATTACK_HALF_ANGLE = Math.acos(ATTACK_MIN_DOT);

interface InkPuff {
  x: number;
  y: number;
  ttl: number;
}

/** Poulpette — placeholder : cercle blanc (pre-Alpha/Alpha, pas d'assets). */
export class Player {
  x: number;
  y: number;
  readonly radius = 12;
  level = 1;
  xp = 0;
  hp = 5;
  /** Niveau de la maison : donne des PV max et réduit le cooldown du dash. */
  houseLevel = 1;
  facing = { x: 0, y: 1 };
  /** Temps restant d'invulnérabilité après un coup reçu (s). */
  invulnTimer = 0;
  /** Temps restant de l'animation d'attaque (s). */
  attackTimer = 0;
  /** Temps restant de la Propulsion en cours (s). */
  dashTimer = 0;
  dashCooldown = 0;
  /** Anneau doré du level-up (s restantes). */
  levelFxTimer = 0;
  private dashDir = { x: 0, y: 1 };
  private knockback = { x: 0, y: 0 };
  private puffs: InkPuff[] = [];

  constructor(x: number, y: number) {
    this.x = x;
    this.y = y;
  }

  get maxHp(): number {
    return statsForLevel(this.level).maxHp + HOUSE_HP_BONUS[this.houseLevel];
  }

  /** Recharge de la Propulsion, raccourcie par la maison de niveau 3. */
  get dashCooldownMax(): number {
    return HOUSE_DASH_COOLDOWN[this.houseLevel];
  }

  get force(): number {
    return statsForLevel(this.level).force;
  }

  get speed(): number {
    return statsForLevel(this.level).speed * DEBUG.speed;
  }

  get dashing(): boolean {
    return this.dashTimer > 0;
  }

  get skillUnlocked(): boolean {
    return this.level >= SKILL_UNLOCK_LEVEL;
  }

  update(dt: number, dir: { x: number; y: number }, map: GameMap): void {
    this.animTime += dt;
    this.moving = dir.x !== 0 || dir.y !== 0;
    if (this.invulnTimer > 0) this.invulnTimer -= dt;
    if (this.attackTimer > 0) this.attackTimer -= dt;
    if (this.dashCooldown > 0) this.dashCooldown -= dt;
    if (this.levelFxTimer > 0) this.levelFxTimer -= dt;
    for (let i = this.puffs.length - 1; i >= 0; i--) {
      this.puffs[i].ttl -= dt;
      if (this.puffs[i].ttl <= 0) this.puffs.splice(i, 1);
    }

    let vx: number;
    let vy: number;
    if (this.dashing) {
      this.dashTimer -= dt;
      const dashSpeed = DASH_DISTANCE / DASH_DURATION;
      vx = this.dashDir.x * dashSpeed;
      vy = this.dashDir.y * dashSpeed;
    } else {
      const tile = map.get(Math.floor(this.x / TILE), Math.floor(this.y / TILE));
      const speed = this.speed * (TILE_SPEED[tile] ?? 1);
      vx = dir.x * speed + this.knockback.x;
      vy = dir.y * speed + this.knockback.y;
      if (dir.x !== 0 || dir.y !== 0) {
        // Muté en place : aucune allocation dans la boucle de jeu
        const len = Math.hypot(dir.x, dir.y);
        this.facing.x = dir.x / len;
        this.facing.y = dir.y / len;
      }
    }
    this.knockback.x *= Math.pow(0.001, dt);
    this.knockback.y *= Math.pow(0.001, dt);

    // Déplacement axe par axe pour glisser le long des murs
    const nx = this.x + vx * dt;
    const ny = this.y + vy * dt;
    if (DEBUG.noclip) {
      // Triche /debug : on traverse tout, mais sans quitter la carte
      this.x = Math.min(map.width * TILE - 1, Math.max(1, nx));
      this.y = Math.min(map.height * TILE - 1, Math.max(1, ny));
      return;
    }
    if (!map.collides(nx, this.y, this.radius)) this.x = nx;
    if (!map.collides(this.x, ny, this.radius)) this.y = ny;
  }

  attack(): boolean {
    if (this.attackTimer > 0 || this.dashing) return false;
    this.attackTimer = ATTACK_DURATION;
    // Orientation figée pour tout le coup : tourner le joystick pendant
    // l'attaque ne fait pas sauter l'image d'une planche à l'autre.
    this.attackFacingX = this.facing.x;
    this.attackFacingY = this.facing.y;
    return true;
  }

  private attackFacingX = 0;
  private attackFacingY = 1;

  /** Propulsion : dash de 3 tuiles, invulnérable pendant. */
  tryDash(): boolean {
    if (!this.skillUnlocked || this.dashing || this.dashCooldown > 0) return false;
    this.dashTimer = DASH_DURATION;
    this.dashCooldown = DEBUG.noDashCooldown ? 0 : this.dashCooldownMax;
    this.dashDir.x = this.facing.x;
    this.dashDir.y = this.facing.y;
    // Nuage d'encre placeholder : 3 cercles derrière Poulpette
    for (let i = 0; i < 3; i++) {
      this.puffs.push({
        x: this.x - this.dashDir.x * i * 8,
        y: this.y - this.dashDir.y * i * 8,
        ttl: 0.4
      });
    }
    return true;
  }

  /**
   * Ajoute de l'XP (gelée au cap) et applique les montées de niveau.
   * Renvoie le nombre de niveaux gagnés.
   */
  addXp(amount: number): number {
    if (this.level >= LEVEL_CAP) return 0;
    this.xp += amount;
    let gained = 0;
    while (this.level < LEVEL_CAP && this.xp >= xpForLevel(this.level + 1)) {
      this.level++;
      gained++;
    }
    if (gained > 0) {
      this.hp = this.maxHp; // PV restaurés au level-up
      this.levelFxTimer = 0.6;
    }
    if (this.level >= LEVEL_CAP) this.xp = xpForLevel(LEVEL_CAP);
    return gained;
  }

  /** Renvoie true si le coup a été pris (pas d'invulnérabilité ni de dash). */
  takeHit(damage: number, fromX: number, fromY: number): boolean {
    if (this.invulnTimer > 0 || this.dashing || DEBUG.god) return false;
    this.hp = Math.max(0, this.hp - damage);
    this.invulnTimer = 1;
    const dx = this.x - fromX;
    const dy = this.y - fromY;
    const len = Math.hypot(dx, dy) || 1;
    this.knockback.x = (dx / len) * 260;
    this.knockback.y = (dy / len) * 260;
    return true;
  }

  /** Temps de vie, pour cadencer les animations. */
  private animTime = 0;
  /** Vrai quand le joystick demande un déplacement (anime la marche). */
  private moving = false;
  /** Renseignés seulement si le pantin est entièrement livré. */
  private cutouts: CutoutBank | null = null;
  private cutoutPose: CutoutPose | null = null;

  /**
   * Dessine Poulpette : sprite si la planche est livrée, sinon le placeholder
   * géométrique. Les deux rendus partagent exactement la même position.
   */
  draw(ctx: CanvasRenderingContext2D, sprites?: SpriteBank, deferAttackZone = false): void {
    this.drawEffects(ctx);
    // Clignote pendant l'invulnérabilité
    if (this.invulnTimer > 0 && Math.floor(this.invulnTimer * 10) % 2 === 0) return;
    if (!this.drawCutout(ctx) && !(sprites && this.drawSprite(ctx, sprites))) {
      this.drawPlaceholder(ctx);
    }
    if (!deferAttackZone) this.drawAttackZone(ctx);
  }

  /**
   * Zone d'attaque différée : à dessiner après l'avant-plan 2.5D (elle reste
   * un indice de jeu, un houppier ne doit pas la cacher). Pendant
   * l'invulnérabilité clignotante elle n'est pas dessinée, comme avant.
   */
  drawOverlay(ctx: CanvasRenderingContext2D): void {
    if (this.invulnTimer > 0 && Math.floor(this.invulnTimer * 10) % 2 === 0) return;
    this.drawAttackZone(ctx);
  }

  /**
   * Zone d'attaque, par-dessus Poulpette quel que soit le rendu : montre la
   * portée réelle du coup (Game.handleAttack : rayon + ATTACK_REACH, et tout
   * ce qui n'est pas franchement derrière elle, cos > -0,2 ≈ ±100°),
   * orientée comme au début du coup, et s'estompe en 0,3 s.
   */
  private drawAttackZone(ctx: CanvasRenderingContext2D): void {
    if (this.attackTimer <= 0) return;
    const angle = Math.atan2(this.attackFacingY, this.attackFacingX);
    const reach = this.radius + ATTACK_REACH;
    ctx.save();
    ctx.globalAlpha = Math.min(1, this.attackTimer / ATTACK_DURATION);
    ctx.fillStyle = "rgba(255,255,255,0.18)";
    ctx.strokeStyle = "rgba(255,255,255,0.85)";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.moveTo(this.x, this.y);
    ctx.arc(this.x, this.y, reach, angle - ATTACK_HALF_ANGLE, angle + ATTACK_HALF_ANGLE);
    ctx.closePath();
    ctx.fill();
    ctx.beginPath();
    ctx.arc(this.x, this.y, reach, angle - ATTACK_HALF_ANGLE, angle + ATTACK_HALF_ANGLE);
    ctx.stroke();
    ctx.restore();
  }

  /**
   * Branche le banc de pantins une fois les pièces chargées. Le tampon de pose
   * est alloué ici, jamais dans la boucle de rendu.
   */
  attachCutouts(bank: CutoutBank): void {
    if (!bank.has("poulpette")) return;
    this.cutouts = bank;
    this.cutoutPose = bank.createPose("poulpette");
  }

  /** Rendu marionnette : prioritaire sur les planches de sprites. */
  private drawCutout(ctx: CanvasRenderingContext2D): boolean {
    if (!this.cutouts || !this.cutoutPose) return false;
    const horizontal = Math.abs(this.facing.x) > Math.abs(this.facing.y);
    const view: CutoutView = horizontal ? "side" : this.facing.y < 0 ? "up" : "down";
    const flip = horizontal && this.facing.x < 0;

    let animation: string;
    let time: number;
    if (this.dashing) {
      animation = "dash";
      time = DASH_DURATION - this.dashTimer;
    } else if (this.attackTimer > 0) {
      animation = "attack";
      time = ATTACK_DURATION - this.attackTimer;
    } else if (this.moving) {
      animation = "walk";
      time = this.animTime;
    } else {
      animation = "idle";
      time = this.animTime;
    }
    return this.cutouts.draw(ctx, "poulpette", this.cutoutPose, animation, time, this.x, this.y, view, flip);
  }

  /** Choisit la planche et la frame selon l'état courant. */
  private drawSprite(ctx: CanvasRenderingContext2D, sprites: SpriteBank): boolean {
    const horizontal = Math.abs(this.facing.x) > Math.abs(this.facing.y);
    const flip = horizontal && this.facing.x < 0;

    if (this.dashing && sprites.has("poulpette_dash")) {
      const progress = 1 - this.dashTimer / 0.18;
      return sprites.draw(ctx, "poulpette_dash", frameOnce(progress, 4), this.x, this.y, flip);
    }
    if (this.attackTimer > 0) {
      // Planche orientée (selon l'orientation au début du coup) si elle est
      // livrée, sinon l'attaque de face
      const attackSide = Math.abs(this.attackFacingX) > Math.abs(this.attackFacingY);
      const attackFlip = attackSide && this.attackFacingX < 0;
      const oriented = attackSide
        ? "poulpette_attack_side"
        : this.attackFacingY < 0
          ? "poulpette_attack_up"
          : "poulpette_attack";
      const attackId = sprites.has(oriented) ? oriented : "poulpette_attack";
      if (sprites.has(attackId)) {
        const progress = 1 - this.attackTimer / ATTACK_DURATION;
        return sprites.draw(ctx, attackId, frameOnce(progress, 4), this.x, this.y, attackFlip);
      }
    }

    const id = horizontal
      ? "poulpette_walk_side"
      : this.facing.y < 0
        ? "poulpette_walk_up"
        : "poulpette_walk_down";
    if (!this.moving && sprites.has("poulpette_idle")) {
      return sprites.draw(ctx, "poulpette_idle", frameAt(this.animTime, 4, 4), this.x, this.y, flip);
    }
    // Immobile sans planche « idle » : on fige la première frame de marche
    const frame = this.moving ? frameAt(this.animTime, 4, 8) : 0;
    return sprites.draw(ctx, id, frame, this.x, this.y, flip);
  }

  /** Nuage d'encre et anneau de level-up : communs aux deux rendus. */
  private drawEffects(ctx: CanvasRenderingContext2D): void {
    // Nuage d'encre de la Propulsion
    for (const p of this.puffs) {
      ctx.fillStyle = `rgba(90,90,110,${(p.ttl / 0.4) * 0.5})`;
      ctx.beginPath();
      ctx.arc(p.x, p.y, 7, 0, Math.PI * 2);
      ctx.fill();
    }

    // Anneau doré du level-up
    if (this.levelFxTimer > 0) {
      const t = 1 - this.levelFxTimer / 0.6;
      ctx.strokeStyle = `rgba(255,208,90,${1 - t})`;
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.arc(this.x, this.y, this.radius + 4 + t * 18, 0, Math.PI * 2);
      ctx.stroke();
    }
  }

  /** Rendu placeholder (pre-Alpha/Alpha) : cercle blanc et yeux. */
  private drawPlaceholder(ctx: CanvasRenderingContext2D): void {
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
  }
}
