import { GameMap } from "../world/GameMap";
import { Player } from "./Player";
import type { ItemId } from "../items";
import { SPRITES, frameAt, type SpriteBank, type SpriteId } from "../render/Sprites";

export type MonsterKindId =
  | "chat"
  | "crabe"
  | "chat_sauvage"
  | "mouette"
  | "pigeon"
  | "renert"
  | "kehrbot"
  | "chariot_fou";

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
  chat: "monster_chat",
  crabe: "monster_crabe",
  chat_sauvage: "monster_chat_sauvage",
  mouette: "monster_mouette",
  pigeon: "monster_pigeon",
  renert: "monster_renert",
  kehrbot: "monster_kehrbot",
  chariot_fou: "monster_chariot_fou"
};

export const MONSTER_KINDS: Record<MonsterKindId, MonsterKindDef> = {
  chat: {
    id: "chat",
    name: "Chat",
    color: "#e04a6a",
    width: 22,
    height: 22,
    hp: 3,
    patrolSpeed: 30,
    chaseSpeed: 55,
    detectRange: 120,
    contactDamage: 1,
    xp: 1,
    respawn: 45
  },
  crabe: {
    id: "crabe",
    name: "Crabe",
    color: "#d9642a",
    width: 20,
    height: 20,
    hp: 2,
    patrolSpeed: 0,
    chaseSpeed: 150, // vitesse de charge
    detectRange: 70,
    contactDamage: 1, // 2 pendant la charge
    xp: 3,
    respawn: 120
  },
  // Normandie (voir GAME_DESIGN.md, section 2)
  chat_sauvage: {
    id: "chat_sauvage",
    name: "Chat sauvage",
    color: "#e04a6a", // même famille visuelle que le Chat
    width: 22,
    height: 22,
    hp: 5,
    patrolSpeed: 30,
    chaseSpeed: 65,
    detectRange: 130,
    contactDamage: 1,
    xp: 10,
    respawn: 55
  },
  mouette: {
    id: "mouette",
    name: "Mouette",
    color: "#c9d6de",
    width: 20,
    height: 20,
    hp: 2,
    patrolSpeed: 45, // vitesse de vol en patrouille
    chaseSpeed: 180, // vitesse de piqué
    detectRange: 100,
    contactDamage: 1, // 2 pendant le piqué
    xp: 10,
    respawn: 60
  },
  // Luxembourg-Ville (voir GAME_DESIGN.md, section 2)
  pigeon: {
    id: "pigeon",
    name: "Pigeon grand-ducal",
    color: "#7d8fa6", // gris-bleu ; collier et pattes dessinés par le placeholder
    width: 20,
    height: 20,
    hp: 4,
    patrolSpeed: 40, // picore en petit cercle
    chaseSpeed: 170, // vitesse du coup de bec
    detectRange: 90,
    contactDamage: 1, // 2 pendant la charge
    xp: 12,
    respawn: 50
  },
  renert: {
    id: "renert",
    name: "Renert",
    color: "#d9762b", // roux-orangé ; ventre et bout de queue crème dessinés par le placeholder
    width: 24,
    height: 22,
    hp: 7,
    patrolSpeed: 35,
    chaseSpeed: 80,
    detectRange: 150,
    contactDamage: 1,
    xp: 20,
    respawn: 75
  },
  // DLR (voir GAME_DESIGN.md, section 2). Valeurs indicatives, à équilibrer
  // avec le game-master.
  kehrbot: {
    id: "kehrbot",
    name: "Kehrbot",
    color: "#d5dadd", // gris clair ; voyant vert dessiné par le placeholder
    width: 22,
    height: 22,
    hp: 5,
    patrolSpeed: 30,
    chaseSpeed: 45, // lent mais tenace
    detectRange: 170,
    contactDamage: 1,
    xp: 12,
    respawn: 60
  },
  chariot_fou: {
    id: "chariot_fou",
    name: "Chariot fou",
    color: "#e0a92b", // jaune de véhicule d'essai ; feux dessinés par le placeholder
    width: 26,
    height: 40, // rectangle vertical : il ne roule que le long de la route (nord-sud)
    hp: 6,
    patrolSpeed: 0, // garé hors charge
    chaseSpeed: 190, // vitesse de charge
    detectRange: 140,
    contactDamage: 1, // 2 pendant la charge
    xp: 15,
    respawn: 70
  }
};

/** Tire le butin d'un monstre (spec game-master). */
export function rollLoot(_kind: MonsterKindId): ItemId {
  return "coquillage";
}

type MonsterState = "idle" | "telegraph" | "charge" | "rest";

const TELEGRAPH_TIME = 0.5;
const CHARGE_MAX_DIST = 60;

/**
 * Monstres « chargeurs » : machine à états idle -> télégraphe -> charge ->
 * repos, partagée par le Crabe, la Mouette et le Pigeon (voir `updateCharger`).
 * `patrolDuringIdle` distingue les deux : le Crabe reste planqué et immobile
 * tant qu'il n'a pas détecté Poulpette, la Mouette vole en cercle sans jamais
 * se poser. `restTime` règle la pause après la charge/le piqué.
 */
interface ChargerConfig {
  patrolDuringIdle: boolean;
  restTime: number;
  /** Durée du télégraphe (s), `TELEGRAPH_TIME` par défaut. */
  telegraphTime?: number;
  /** Distance de la charge avant le freinage (unités monde), `CHARGE_MAX_DIST` par défaut. */
  chargeDist?: number;
  /** Charge verrouillée sur l'axe nord-sud (vers le haut ou le bas selon où est Poulpette) : Chariot fou. */
  lockAxisY?: boolean;
}

const CHARGER_CONFIG: Partial<Record<MonsterKindId, ChargerConfig>> = {
  crabe: { patrolDuringIdle: false, restTime: 1.5 },
  mouette: { patrolDuringIdle: true, restTime: 0.6 },
  // Le Pigeon picore en petit cercle, gonfle son jabot puis coup de bec droit
  pigeon: { patrolDuringIdle: true, restTime: 1.0 },
  // Le Chariot fou reste garé, clignote 0,5 s puis fonce le long de la route
  // (nord-sud) sur 200 px, freine, et met 1,2 s à récupérer
  chariot_fou: { patrolDuringIdle: false, restTime: 1.2, telegraphTime: 0.5, chargeDist: 200, lockAxisY: true }
};

/** Monstre — placeholders : carré, losange ou triangle coloré. */
export class Monster {
  readonly def: MonsterKindDef;
  hp: number;
  alive = true;
  private hurtTimer = 0;
  private patrolAngle: number;
  private readonly originX: number;
  private readonly originY: number;
  private knockback = { x: 0, y: 0 };
  // État des monstres « chargeurs » (Crabe, Mouette, Pigeon)
  private state: MonsterState = "idle";
  private stateTimer = 0;
  private chargeDir = { x: 0, y: 1 };
  private chargeTraveled = 0;
  // Animation du sprite
  private moving = false;
  private faceLeft = false;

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

  update(dt: number, player: Player, map: GameMap): void {
    if (!this.alive) return;
    if (this.hurtTimer > 0) this.hurtTimer -= dt;

    const distToPlayer = Math.hypot(player.x - this.x, player.y - this.y);
    let vx = 0;
    let vy = 0;

    const chargerConfig = CHARGER_CONFIG[this.kind];
    if (chargerConfig) {
      vx = this.updateCharger(dt, player, distToPlayer, chargerConfig);
      vy = this.pendingVy;
    } else if (distToPlayer < this.def.detectRange) {
      // Poursuite du joueur. `|| 1` : si la distance est exactement nulle
      // (monstre et joueur superposés), évite une division par zéro qui
      // enverrait la position du monstre à NaN de façon permanente.
      const safeDist = distToPlayer || 1;
      vx = ((player.x - this.x) / safeDist) * this.def.chaseSpeed;
      vy = ((player.y - this.y) / safeDist) * this.def.chaseSpeed;
    } else {
      // Patrouille circulaire autour du point d'origine
      this.patrolAngle += dt * 0.8;
      const tx = this.originX + Math.cos(this.patrolAngle) * 40;
      const ty = this.originY + Math.sin(this.patrolAngle) * 40;
      vx = (tx - this.x) * (this.def.patrolSpeed / 15);
      vy = (ty - this.y) * (this.def.patrolSpeed / 15);
    }

    // Animation : trot tant qu'il avance, tourné vers où il va (le recul d'un
    // coup ne le fait pas se retourner)
    this.moving = Math.abs(vx) + Math.abs(vy) > 4;
    // Hystérésis : il ne se retourne que s'il va franchement de côté, sinon
    // une poursuite presque verticale le ferait clignoter gauche/droite.
    if (Math.abs(vx) > 12 && Math.abs(vx) > Math.abs(vy) * 0.4) this.faceLeft = vx < 0;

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
      this.stateTimer = chargerConfig?.restTime ?? 0;
    }

    if (this.state === "charge") this.chargeTraveled += Math.hypot(vx, vy) * dt;

    // Contact avec le joueur -> dégâts
    if (distToPlayer < half + player.radius) {
      const damage = this.state === "charge" ? 2 : this.def.contactDamage;
      player.takeHit(damage, this.x, this.y);
    }
  }

  private pendingVy = 0;

  /**
   * Machine à états des chargeurs : idle (immobile ou en vol de patrouille
   * selon `config.patrolDuringIdle`) -> télégraphe (immobile, le temps que
   * Poulpette lise l'attaque qui vient) -> charge -> récupération.
   */
  private updateCharger(
    dt: number,
    player: Player,
    distToPlayer: number,
    config: ChargerConfig
  ): number {
    this.stateTimer -= dt;
    let vx = 0;
    this.pendingVy = 0;
    switch (this.state) {
      case "idle":
        if (config.patrolDuringIdle) {
          // Vol en cercle autour du point d'origine (la Mouette ne se pose jamais)
          this.patrolAngle += dt * 1.2;
          const tx = this.originX + Math.cos(this.patrolAngle) * 40;
          const ty = this.originY + Math.sin(this.patrolAngle) * 40;
          vx = (tx - this.x) * (this.def.patrolSpeed / 15);
          this.pendingVy = (ty - this.y) * (this.def.patrolSpeed / 15);
        }
        if (distToPlayer < this.def.detectRange) {
          this.state = "telegraph";
          this.stateTimer = config.telegraphTime ?? TELEGRAPH_TIME;
        }
        break;
      case "telegraph":
        if (this.stateTimer <= 0) {
          if (distToPlayer < 1) {
            // Joueur pile sur le monstre : pas de direction fiable, on récupère
            this.state = "rest";
            this.stateTimer = config.restTime;
            break;
          }
          if (config.lockAxisY) {
            // Verrouillé sur la route : haut ou bas, jamais en biais
            this.chargeDir.x = 0;
            this.chargeDir.y = player.y >= this.y ? 1 : -1;
          } else {
            this.chargeDir.x = (player.x - this.x) / distToPlayer;
            this.chargeDir.y = (player.y - this.y) / distToPlayer;
          }
          this.chargeTraveled = 0;
          this.state = "charge";
        }
        break;
      case "charge":
        vx = this.chargeDir.x * this.def.chaseSpeed;
        this.pendingVy = this.chargeDir.y * this.def.chaseSpeed;
        if (this.chargeTraveled >= (config.chargeDist ?? CHARGE_MAX_DIST)) {
          this.state = "rest";
          this.stateTimer = config.restTime;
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

  draw(ctx: CanvasRenderingContext2D, sprites?: SpriteBank, time = 0): void {
    if (!this.alive) return;
    if (sprites && this.drawSprite(ctx, sprites, time)) {
      // Au-dessus du cadre du sprite, plus haut que le carré placeholder
      this.drawHealthBar(ctx, this.def.width, SPRITES[MONSTER_SPRITES[this.kind]].drawHeight - 12);
      return;
    }
    this.drawPlaceholder(ctx, time);
  }

  /** Le télégraphe (gonflement) est rejoué à l'identique avec les sprites. */
  private drawSprite(ctx: CanvasRenderingContext2D, sprites: SpriteBank, time: number): boolean {
    const id = MONSTER_SPRITES[this.kind];
    if (!sprites.has(id)) return false;
    // Trot quand il avance (plus vif en charge), première frame à l'arrêt
    const frame = this.moving ? frameAt(time, 4, this.state === "charge" ? 14 : 8) : 0;
    const flip = this.faceLeft;
    const telegraphing = this.state === "telegraph";
    if (telegraphing) {
      ctx.save();
      ctx.translate(this.x, this.y);
      ctx.scale(1.2, 1.2);
      ctx.translate(-this.x, -this.y);
    }
    const drawn = sprites.draw(ctx, id, frame, this.x, this.y, flip);
    if (telegraphing) ctx.restore();
    // Éclair blanc au moment du coup
    if (drawn && this.hurtTimer > 0) {
      ctx.save();
      ctx.globalCompositeOperation = "lighter";
      ctx.globalAlpha = 0.6;
      sprites.draw(ctx, id, frame, this.x, this.y, flip);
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
  private drawPlaceholder(ctx: CanvasRenderingContext2D, time: number): void {
    let w = this.def.width;
    let h = this.def.height;
    // Télégraphe des chargeurs : ils gonflent de 20 % (le Chariot fou, lui,
    // clignote des feux : voir drawChariotPlaceholder)
    if (this.state === "telegraph" && this.kind !== "chariot_fou") {
      w *= 1.2;
      h *= 1.2;
    }
    ctx.fillStyle = this.hurtTimer > 0 ? "#ffffff" : this.def.color;
    if (this.kind === "crabe") {
      // Losange
      ctx.beginPath();
      ctx.moveTo(this.x, this.y - h / 2);
      ctx.lineTo(this.x + w / 2, this.y);
      ctx.lineTo(this.x, this.y + h / 2);
      ctx.lineTo(this.x - w / 2, this.y);
      ctx.closePath();
      ctx.fill();
    } else if (this.kind === "mouette") {
      // Triangle (ailes) : silhouette bien distincte du Crabe et du Chat
      ctx.beginPath();
      ctx.moveTo(this.x, this.y - h / 2);
      ctx.lineTo(this.x + w / 2, this.y + h / 2);
      ctx.lineTo(this.x - w / 2, this.y + h / 2);
      ctx.closePath();
      ctx.fill();
    } else if (this.kind === "pigeon") {
      this.drawPigeonPlaceholder(ctx, w, h);
    } else if (this.kind === "renert") {
      this.drawRenertPlaceholder(ctx, w, h);
    } else if (this.kind === "kehrbot") {
      this.drawKehrbotPlaceholder(ctx, w, h);
    } else if (this.kind === "chariot_fou") {
      this.drawChariotPlaceholder(ctx, w, h, time);
    } else {
      ctx.fillRect(this.x - w / 2, this.y - h / 2, w, h);
    }
    this.drawHealthBar(ctx, w, h);
  }

  /** Pigeon : cercle gris-bleu, collier vert-violet, pattes roses (fillStyle déjà posé). */
  private drawPigeonPlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number): void {
    const white = this.hurtTimer > 0;
    // Pattes roses (sous le corps)
    ctx.fillStyle = white ? "#ffffff" : "#e88aa8";
    ctx.fillRect(this.x - w * 0.25, this.y + h * 0.4, 3, 4);
    ctx.fillRect(this.x + w * 0.25 - 3, this.y + h * 0.4, 3, 4);
    ctx.fillStyle = white ? "#ffffff" : this.def.color;
    ctx.beginPath();
    ctx.arc(this.x, this.y, w / 2, 0, Math.PI * 2);
    ctx.fill();
    // Collier vert-violet
    ctx.fillStyle = white ? "#ffffff" : "#6a5acd";
    ctx.fillRect(this.x - w * 0.32, this.y - h * 0.22, w * 0.64, h * 0.16);
  }

  /** Kehrbot : rond gris clair, liseré sombre et voyant vert (fillStyle déjà posé). */
  private drawKehrbotPlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number): void {
    const white = this.hurtTimer > 0;
    ctx.beginPath();
    ctx.arc(this.x, this.y, w / 2, 0, Math.PI * 2);
    ctx.fill();
    // Liseré du bas (le bord de l'aspirobot, par terre)
    ctx.fillStyle = white ? "#ffffff" : "#8f979c";
    ctx.fillRect(this.x - w * 0.36, this.y + h * 0.22, w * 0.72, h * 0.14);
    // Voyant vert
    ctx.fillStyle = white ? "#ffffff" : "#43d15e";
    ctx.beginPath();
    ctx.arc(this.x, this.y - h * 0.12, 3, 0, Math.PI * 2);
    ctx.fill();
  }

  /**
   * Chariot fou : rectangle vertical jaune, feux aux deux bouts (blancs devant,
   * rouges derrière). Au télégraphe, les quatre feux clignotent en orange
   * (fillStyle déjà posé).
   */
  private drawChariotPlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number, time: number): void {
    const white = this.hurtTimer > 0;
    ctx.fillRect(this.x - w / 2, this.y - h / 2, w, h);
    // Pare-brise, côté avant (le sens de la dernière charge, vers le bas au repos)
    const front = this.chargeDir.y >= 0 ? 1 : -1;
    ctx.fillStyle = white ? "#ffffff" : "#5b7a8c";
    ctx.fillRect(this.x - w * 0.34, this.y + front * h * 0.12 - h * 0.11, w * 0.68, h * 0.22);
    const blinkOn = this.state === "telegraph" && Math.floor(time * 10) % 2 === 0;
    for (let end = -1; end <= 1; end += 2) {
      const isFront = end === front;
      ctx.fillStyle = white
        ? "#ffffff"
        : this.state === "telegraph"
          ? blinkOn
            ? "#ff9d1a"
            : "#5a4a1a"
          : isFront
            ? "#fff6c2"
            : "#c92a2a";
      const ly = this.y + end * (h / 2 - 3);
      ctx.fillRect(this.x - w / 2 + 2, ly - 1.5, 5, 3);
      ctx.fillRect(this.x + w / 2 - 7, ly - 1.5, 5, 3);
    }
  }

  /** Renert : rectangle allongé roux, ventre et bout de queue crème (fillStyle déjà posé). */
  private drawRenertPlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number): void {
    const white = this.hurtTimer > 0;
    ctx.fillRect(this.x - w / 2, this.y - h / 2, w, h);
    ctx.fillStyle = white ? "#ffffff" : "#f3e3c3";
    // Ventre crème, bout de queue crème du côté opposé à la marche
    ctx.fillRect(this.x - w * 0.3, this.y + h * 0.12, w * 0.6, h * 0.3);
    const tailX = this.faceLeft ? this.x + w / 2 - 4 : this.x - w / 2;
    ctx.fillRect(tailX, this.y - h / 2, 4, 5);
  }
}
