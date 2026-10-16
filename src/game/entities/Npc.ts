import { SPRITES, frameAt, type SpriteBank, type SpriteId } from "../render/Sprites";
import { footKey } from "../render/AvantPlan";

/** Planche de sprites par PNJ. */
const NPC_SPRITES: Record<string, SpriteId> = {
  marmotte: "npc_marmotte",
  chouette: "npc_chouette",
  geoffrey: "npc_geoffrey",
  yoann: "npc_yoann",
  dede: "npc_dede",
  charel: "npc_charel",
  petit_choupisson: "npc_petit_choupisson",
  christof: "npc_christof",
  proprietaire: "npc_proprietaire",
  serveuse: "npc_serveuse",
  bebe_poulpette: "npc_bebe_poulpette",
  chatchoux: "npc_chatchoux",
  choupisson: "npc_choupisson",
  boulangere: "npc_boulangere",
  glacier: "npc_glacier",
  // Les trois Vaches de la pâture (Game.ts::populateNormandie) partagent un sprite
  vache0: "npc_vache",
  vache1: "npc_vache",
  vache2: "npc_vache"
};

/**
 * Hauteur du « ! » au-dessus du centre (unités monde) quand le sprite est
 * livré : juste au-dessus de la tête dessinée (toque de Grosse Marmotte, mèche de
 * Geoffrey, chapeau melon de Yoann, épi de Dédé et épis de Petit-Choupisson
 * compris).
 */
const NPC_MARKER: Record<string, number> = {
  marmotte: 40,
  chouette: 28,
  geoffrey: 47,
  yoann: 38,
  dede: 57,
  charel: 44,
  petit_choupisson: 26,
  christof: 47,
  proprietaire: 47,
  serveuse: 47,
  boulangere: 47,
  glacier: 47,
  // Couple de la Moselle : tête de chatChoux mesurée à 40-41 unités au-dessus du
  // centre (environ 4-5 de moins que Christof : plus petite que Choupisson),
  // Choupisson a le gabarit de Christof
  chatchoux: 43,
  choupisson: 47,
  // Petite et ronde : tête à 19-21 unités au-dessus du centre (saute de joie)
  bebe_poulpette: 21
};

/** Zone (unités monde) dans laquelle un PNJ erre sans jamais en sortir. */
export interface WanderBounds {
  x0: number;
  y0: number;
  x1: number;
  y1: number;
  /** Vitesse de déplacement, unités monde / seconde. */
  speed: number;
}

/** PNJ — placeholder : cercle vert. Cliquer dessus ouvre un dialogue. */
export class Npc {
  readonly radius = 12;

  private wanderDir = { x: 0, y: 0 };
  private wanderTimer = 0;
  /** Sprite de profil dessiné vers la droite : miroir quand le PNJ errant va à gauche. */
  private facingLeft = false;
  /** Vrai si le PNJ errant s'est déplacé à la dernière mise à jour. */
  private moving = false;

  constructor(
    readonly id: string,
    public x: number,
    public y: number,
    readonly name: string,
    readonly dialogue: string[],
    /** Couleur du placeholder, en attendant le sprite. */
    readonly color = "#7ed957",
    /** Couleur des yeux, choisie pour rester lisible sur le corps. */
    readonly eyeColor = "#2c4a1e",
    /** Faux : pas de « ! » au-dessus de la tête (ex. animal d'ambiance, sans quête). */
    readonly showMarker = true,
    /** Errance libre dans une zone bornée (ex. pâture). Absent = PNJ immobile. */
    readonly wander?: WanderBounds
  ) {}

  /** La position (monde) est-elle sur le PNJ (zone de tap élargie) ? */
  hitTest(wx: number, wy: number): boolean {
    return Math.hypot(wx - this.x, wy - this.y) < this.radius + 14;
  }

  /** Petite errance aléatoire, bornée à `wander` — jamais appelé si absent. */
  update(dt: number): void {
    if (!this.wander) return;
    this.wanderTimer -= dt;
    if (this.wanderTimer <= 0) {
      this.wanderTimer = 1.5 + Math.random() * 2.5;
      // Une chance sur trois de rester immobile un moment : ça ne trottine pas sans arrêt.
      const angle = Math.random() * Math.PI * 2;
      this.wanderDir = Math.random() < 0.33 ? { x: 0, y: 0 } : { x: Math.cos(angle), y: Math.sin(angle) };
      if (this.wanderDir.x !== 0) this.facingLeft = this.wanderDir.x < 0;
    }
    const { x0, y0, x1, y1, speed } = this.wander;
    const px = this.x;
    const py = this.y;
    this.x = Math.min(x1, Math.max(x0, this.x + this.wanderDir.x * speed * dt));
    this.y = Math.min(y1, Math.max(y0, this.y + this.wanderDir.y * speed * dt));
    // Arrêtée, ou bloquée contre le bord de sa zone : elle ne marche pas sur place
    this.moving = this.x !== px || this.y !== py;
  }

  /** Rayon du « ! » mémorisé quand il est différé (avant-plan 2.5D). */
  private markerR = 0;

  /**
   * `deferMarker` : le « ! » n'est pas dessiné ici mais par `drawOverlay`,
   * appelé après l'avant-plan pour qu'un houppier ne le recouvre pas.
   */
  draw(ctx: CanvasRenderingContext2D, time: number, sprites?: SpriteBank, deferMarker = false): void {
    const id = NPC_SPRITES[this.id];
    if (sprites && id && sprites.has(id)) {
      const def = SPRITES[id];
      // Un PNJ errant (planche de marche) garde sa première frame à l'arrêt
      const still = this.wander !== undefined && !this.moving;
      sprites.draw(ctx, id, still ? 0 : frameAt(time, def.frames, 4), this.x, this.y, this.facingLeft);
      // Le « ! » au-dessus de la tête : le sprite dépasse le cercle du PNJ
      this.markerR = NPC_MARKER[this.id] ?? def.drawHeight / 4 + 12;
      if (!deferMarker) this.drawMarker(ctx, this.markerR);
      return;
    }
    // Corps : cercle vert qui "respire" légèrement
    const r = this.radius + Math.sin(time * 2) * 1.2;
    ctx.fillStyle = this.color;
    ctx.beginPath();
    ctx.arc(this.x, this.y, r, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = this.eyeColor;
    ctx.beginPath();
    ctx.arc(this.x - 3, this.y - 3, 1.8, 0, Math.PI * 2);
    ctx.arc(this.x + 3, this.y - 3, 1.8, 0, Math.PI * 2);
    ctx.fill();
    this.markerR = r;
    if (!deferMarker) this.drawMarker(ctx, r);
  }

  /** Clé de tri en Y pour l'avant-plan 2.5D (pieds du sprite livré, sinon y). */
  sortKey(sprites: SpriteBank): number {
    const id = NPC_SPRITES[this.id];
    return id && sprites.has(id) ? footKey(this.y, SPRITES[id].drawHeight) : this.y;
  }

  /** Le « ! » différé : à dessiner après l'avant-plan (voir `draw`). */
  drawOverlay(ctx: CanvasRenderingContext2D): void {
    this.drawMarker(ctx, this.markerR);
  }

  /** Le « ! » qui signale qu'on peut parler : commun aux deux rendus. */
  private drawMarker(ctx: CanvasRenderingContext2D, r: number): void {
    if (!this.showMarker) return;
    ctx.fillStyle = "#ffffff";
    ctx.font = "bold 12px monospace";
    ctx.textAlign = "center";
    ctx.fillText("!", this.x, this.y - r - 6);
  }
}
