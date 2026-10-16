import { GameMap } from "../world/GameMap";
import { Player } from "./Player";
import { SPRITES, frameAt, type SpriteBank, type SpriteId } from "../render/Sprites";
import { footKey } from "../render/AvantPlan";
import {
  MONSTER_NAME_CHARIOT_FOU,
  MONSTER_NAME_CHAT,
  MONSTER_NAME_CHAT_SAUVAGE,
  MONSTER_NAME_CRABE,
  MONSTER_NAME_DROGUEE,
  MONSTER_NAME_GUEPE_MIRABELLE,
  MONSTER_NAME_KEHRBOT,
  MONSTER_NAME_MEDUSE,
  MONSTER_NAME_MOUETTE,
  MONSTER_NAME_PIGEON,
  MONSTER_NAME_RENERT,
  MONSTER_NAME_TOURISTE
} from "../text/monstres";

export type MonsterKindId =
  | "chat"
  | "crabe"
  | "chat_sauvage"
  | "mouette"
  | "pigeon"
  | "renert"
  | "kehrbot"
  | "chariot_fou"
  | "droguee"
  | "guepe_mirabelle"
  | "meduse"
  | "touriste";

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
  /** Monstre aquatique : ne se déplace que sur des tuiles d'eau et n'en sort jamais (Méduse). */
  aquatic?: boolean;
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
  chariot_fou: "monster_chariot_fou",
  droguee: "monster_droguee",
  guepe_mirabelle: "monster_guepe_mirabelle",
  meduse: "monster_meduse",
  touriste: "monster_touriste"
};

export const MONSTER_KINDS: Record<MonsterKindId, MonsterKindDef> = {
  chat: {
    id: "chat",
    name: MONSTER_NAME_CHAT,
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
    name: MONSTER_NAME_CRABE,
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
    name: MONSTER_NAME_CHAT_SAUVAGE,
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
    name: MONSTER_NAME_MOUETTE,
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
    name: MONSTER_NAME_PIGEON,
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
    name: MONSTER_NAME_RENERT,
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
    name: MONSTER_NAME_KEHRBOT,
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
    name: MONSTER_NAME_CHARIOT_FOU,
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
  },
  // Audun-le-Tiche et Port de Sóller (voir GAME_DESIGN.md section 2). Valeurs
  // indicatives, à équilibrer avec le game-master. Dégâts de contact toujours
  // à 1 : le ton « pas de danger réel » ne bouge pas.
  droguee: {
    id: "droguee",
    name: MONSTER_NAME_DROGUEE,
    color: "#e8dcc0", // beige ; yeux rouges et volutes vert-rose dessinés par le placeholder
    width: 22,
    height: 22,
    hp: 4,
    patrolSpeed: 20, // errent lentement
    chaseSpeed: 32,
    detectRange: 90,
    contactDamage: 1,
    xp: 10,
    respawn: 55
  },
  guepe_mirabelle: {
    id: "guepe_mirabelle",
    name: MONSTER_NAME_GUEPE_MIRABELLE,
    color: "#e8b92b", // jaune mirabelle ; rayures dessinées par le placeholder
    width: 20,
    height: 20,
    hp: 2,
    patrolSpeed: 45, // vol en cercle près de son arbre
    chaseSpeed: 175, // vitesse du piqué
    detectRange: 100,
    contactDamage: 1, // 2 pendant le piqué
    xp: 10,
    respawn: 60
  },
  meduse: {
    id: "meduse",
    name: MONSTER_NAME_MEDUSE,
    color: "#c8a8e8", // dôme mauve clair ; tentacules dessinés par le placeholder
    width: 24,
    height: 24,
    hp: 4,
    patrolSpeed: 15, // dérive très lente
    chaseSpeed: 22,
    detectRange: 110,
    contactDamage: 1,
    xp: 10,
    respawn: 50,
    aquatic: true
  },
  touriste: {
    id: "touriste",
    name: MONSTER_NAME_TOURISTE,
    color: "#7fb4d9", // chemise bleu ciel ; chapeau de paille et appareil dessinés par le placeholder
    width: 22,
    height: 26,
    hp: 4,
    patrolSpeed: 40, // se promène sur le pavé
    chaseSpeed: 150, // vitesse de la ruée vers le « meilleur angle »
    detectRange: 100,
    contactDamage: 1, // câlin-photo : 1 aussi pendant la ruée (`chargeDamage`)
    xp: 12,
    respawn: 55
  }
};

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
  /** Dégâts de contact pendant la charge (2 par défaut) : le Touriste ne fait que son câlin-photo. */
  chargeDamage?: number;
}

const CHARGER_CONFIG: Partial<Record<MonsterKindId, ChargerConfig>> = {
  crabe: { patrolDuringIdle: false, restTime: 1.5 },
  mouette: { patrolDuringIdle: true, restTime: 0.6 },
  // Le Pigeon picore en petit cercle, gonfle son jabot puis coup de bec droit
  pigeon: { patrolDuringIdle: true, restTime: 1.0 },
  // Le Chariot fou reste garé, clignote 0,5 s puis fonce le long de la route
  // (nord-sud) sur 200 px, freine, et met 1,2 s à récupérer
  chariot_fou: { patrolDuringIdle: false, restTime: 1.2, telegraphTime: 0.5, chargeDist: 200, lockAxisY: true },
  // La Guêpe de mirabelle vole en cercle près de son arbre puis pique (comme la Mouette)
  guepe_mirabelle: { patrolDuringIdle: true, restTime: 0.6 },
  // Le Touriste se promène, lève son appareil (flash de 0,5 s) puis fonce pour le selfie : 1 dégât, jamais méchant
  touriste: { patrolDuringIdle: true, restTime: 1.0, chargeDist: 90, chargeDamage: 1 }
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
  /** Le monstre a repéré Poulpette (poursuite, télégraphe ou charge) : sert à la couche de combat de la musique. */
  aggro = false;
  /** Passe à vrai quand un télégraphe commence ; le jeu le lit puis le remet à faux (son d'alerte). */
  telegraphStarted = false;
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
    this.aggro = distToPlayer < this.def.detectRange || this.state === "charge" || this.state === "telegraph";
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
    // Monstre aquatique : « bloqué » dès qu'il toucherait autre chose que de l'eau
    const aquatic = this.def.aquatic === true;
    const blockedX = aquatic ? map.leavesWater(nx, this.y, half) : map.collides(nx, this.y, half);
    if (!blockedX) this.x = nx;
    const ny = this.y + vy * dt;
    const blockedY = aquatic ? map.leavesWater(this.x, ny, half) : map.collides(this.x, ny, half);
    if (!blockedY) this.y = ny;
    // Une charge qui percute un obstacle s'arrête net
    if (this.state === "charge" && (blockedX || blockedY)) {
      this.state = "rest";
      this.stateTimer = chargerConfig?.restTime ?? 0;
    }

    if (this.state === "charge") this.chargeTraveled += Math.hypot(vx, vy) * dt;

    // Contact avec le joueur -> dégâts
    if (distToPlayer < half + player.radius) {
      const damage = this.state === "charge" ? (chargerConfig?.chargeDamage ?? 2) : this.def.contactDamage;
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
          this.telegraphStarted = true;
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

  /** Dimensions de la barre de vie mémorisées quand elle est différée. */
  private barW = 0;
  private barH = 0;
  private deferBar = false;

  /**
   * `deferBar` : la barre de vie n'est pas dessinée ici mais par
   * `drawOverlay`, appelé après l'avant-plan 2.5D.
   */
  draw(ctx: CanvasRenderingContext2D, sprites?: SpriteBank, time = 0, deferBar = false): void {
    if (!this.alive) return;
    this.deferBar = deferBar;
    if (sprites && this.drawSprite(ctx, sprites, time)) {
      // Au-dessus du cadre du sprite, plus haut que le carré placeholder
      this.drawHealthBar(ctx, this.def.width, SPRITES[MONSTER_SPRITES[this.kind]].drawHeight - 12);
      return;
    }
    this.drawPlaceholder(ctx, time);
  }

  /** Clé de tri en Y pour l'avant-plan 2.5D (pieds du sprite livré, sinon y). */
  sortKey(sprites: SpriteBank): number {
    const id = MONSTER_SPRITES[this.kind];
    return sprites.has(id) ? footKey(this.y, SPRITES[id].drawHeight) : this.y;
  }

  /** La barre de vie différée : à dessiner après l'avant-plan (voir `draw`). */
  drawOverlay(ctx: CanvasRenderingContext2D): void {
    if (!this.alive) return;
    this.paintHealthBar(ctx, this.barW, this.barH);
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
    if (this.deferBar) {
      this.barW = w;
      this.barH = h;
      return;
    }
    this.paintHealthBar(ctx, w, h);
  }

  private paintHealthBar(ctx: CanvasRenderingContext2D, w: number, h: number): void {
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
    } else if (this.kind === "droguee") {
      this.drawDrogueePlaceholder(ctx, w, h, time);
    } else if (this.kind === "guepe_mirabelle") {
      this.drawGuepePlaceholder(ctx, w, h, time);
    } else if (this.kind === "meduse") {
      this.drawMedusePlaceholder(ctx, w, h, time);
    } else if (this.kind === "touriste") {
      this.drawTouristePlaceholder(ctx, w, h, time);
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

  /** Droguée : cercle beige, yeux rouges, volutes de fumée vert et rose (fillStyle déjà posé). */
  private drawDrogueePlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number, time: number): void {
    const white = this.hurtTimer > 0;
    ctx.beginPath();
    ctx.arc(this.x, this.y, w / 2, 0, Math.PI * 2);
    ctx.fill();
    // Petit manteau d'automne
    ctx.fillStyle = white ? "#ffffff" : "#8a5a3a";
    ctx.fillRect(this.x - w * 0.35, this.y + h * 0.12, w * 0.7, h * 0.3);
    // Yeux rouges
    ctx.fillStyle = white ? "#ffffff" : "#d62828";
    ctx.fillRect(this.x - 5, this.y - 4, 3, 3);
    ctx.fillRect(this.x + 2, this.y - 4, 3, 3);
    // Volutes vert et rose qui montent doucement
    const drift = Math.sin(time * 2 + this.originX) * 2;
    ctx.fillStyle = white ? "#ffffff" : "#6fcf8a";
    ctx.beginPath();
    ctx.arc(this.x + w * 0.5 + drift, this.y - h * 0.5, 3, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = white ? "#ffffff" : "#e88aa8";
    ctx.beginPath();
    ctx.arc(this.x + w * 0.5 - drift, this.y - h * 0.5 - 6, 2.5, 0, Math.PI * 2);
    ctx.fill();
  }

  /** Guêpe de mirabelle : ellipse jaune à rayures sombres, ailes pâles (fillStyle déjà posé). */
  private drawGuepePlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number, time: number): void {
    const white = this.hurtTimer > 0;
    // Ailes qui battent
    ctx.fillStyle = white ? "#ffffff" : "rgba(230,240,255,0.8)";
    const flap = Math.sin(time * 40) > 0 ? 1 : 0.6;
    ctx.fillRect(this.x - w * 0.5, this.y - h * 0.55 * flap, w * 0.35, 4);
    ctx.fillRect(this.x + w * 0.15, this.y - h * 0.55 * flap, w * 0.35, 4);
    ctx.fillStyle = white ? "#ffffff" : this.def.color;
    ctx.beginPath();
    ctx.ellipse(this.x, this.y, w / 2, h * 0.38, 0, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = white ? "#ffffff" : "#3a2a14";
    ctx.fillRect(this.x - w * 0.12, this.y - h * 0.3, 3, h * 0.6);
    ctx.fillRect(this.x + w * 0.12, this.y - h * 0.3, 3, h * 0.6);
  }

  /** Méduse : dôme mauve clair et tentacules ondulants (fillStyle déjà posé). */
  private drawMedusePlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number, time: number): void {
    const white = this.hurtTimer > 0;
    ctx.beginPath();
    ctx.arc(this.x, this.y - h * 0.1, w / 2, Math.PI, 0);
    ctx.lineTo(this.x + w / 2, this.y + h * 0.1);
    ctx.lineTo(this.x - w / 2, this.y + h * 0.1);
    ctx.closePath();
    ctx.fill();
    ctx.fillStyle = white ? "#ffffff" : "#e8d8f5";
    for (let i = -1; i <= 1; i++) {
      const wave = Math.sin(time * 3 + i) * 2;
      ctx.fillRect(this.x + i * 7 - 1 + wave, this.y + h * 0.1, 2, h * 0.4);
    }
  }

  /** Touriste : carré bleu ciel, chapeau de paille, appareil photo (flash au télégraphe) (fillStyle déjà posé). */
  private drawTouristePlaceholder(ctx: CanvasRenderingContext2D, w: number, h: number, time: number): void {
    const white = this.hurtTimer > 0;
    ctx.fillRect(this.x - w / 2, this.y - h / 2 + 6, w, h - 6);
    // Chapeau de paille
    ctx.fillStyle = white ? "#ffffff" : "#e8cf7a";
    ctx.fillRect(this.x - w * 0.62, this.y - h / 2 + 3, w * 1.24, 4);
    ctx.fillRect(this.x - w * 0.3, this.y - h / 2 - 2, w * 0.6, 6);
    // Appareil photo en bandoulière
    const flash = this.state === "telegraph" && Math.floor(time * 12) % 2 === 0;
    ctx.fillStyle = white ? "#ffffff" : flash ? "#fffbe0" : "#2a2a2a";
    ctx.fillRect(this.x - 4, this.y + 2, 8, 6);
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
