/** PNJ — placeholder : cercle vert. Cliquer dessus ouvre un dialogue. */
export class Npc {
  readonly radius = 12;

  constructor(
    readonly id: string,
    public x: number,
    public y: number,
    readonly name: string,
    readonly dialogue: string[]
  ) {}

  /** La position (monde) est-elle sur le PNJ (zone de tap élargie) ? */
  hitTest(wx: number, wy: number): boolean {
    return Math.hypot(wx - this.x, wy - this.y) < this.radius + 14;
  }

  draw(ctx: CanvasRenderingContext2D, time: number): void {
    // Corps : cercle vert qui "respire" légèrement
    const r = this.radius + Math.sin(time * 2) * 1.2;
    ctx.fillStyle = "#7ed957";
    ctx.beginPath();
    ctx.arc(this.x, this.y, r, 0, Math.PI * 2);
    ctx.fill();
    ctx.fillStyle = "#2c4a1e";
    ctx.beginPath();
    ctx.arc(this.x - 3, this.y - 3, 1.8, 0, Math.PI * 2);
    ctx.arc(this.x + 3, this.y - 3, 1.8, 0, Math.PI * 2);
    ctx.fill();
    // Indicateur de discussion
    ctx.fillStyle = "#ffffff";
    ctx.font = "bold 12px monospace";
    ctx.textAlign = "center";
    ctx.fillText("!", this.x, this.y - r - 6);
  }
}
