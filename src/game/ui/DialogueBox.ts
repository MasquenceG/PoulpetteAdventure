/** Boîte de dialogue plein-écran bas. Le jeu est en pause tant qu'elle est ouverte. */
export class DialogueBox {
  private lines: string[] = [];
  private index = 0;
  private speaker = "";
  open = false;

  show(speaker: string, lines: string[]): void {
    this.speaker = speaker;
    this.lines = lines;
    this.index = 0;
    this.open = true;
  }

  /** Avance d'une ligne ; ferme la boîte à la fin. */
  advance(): void {
    this.index++;
    if (this.index >= this.lines.length) {
      this.open = false;
    }
  }

  draw(ctx: CanvasRenderingContext2D, width: number, height: number): void {
    if (!this.open) return;
    const boxH = Math.min(130, height * 0.32);
    const y = height - boxH - 12;
    const x = 16;
    const w = width - 32;

    ctx.fillStyle = "rgba(20,25,50,0.92)";
    ctx.strokeStyle = "#ffffff";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.roundRect(x, y, w, boxH, 10);
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 16px monospace";
    ctx.textAlign = "left";
    ctx.fillText(this.speaker, x + 16, y + 26);

    ctx.fillStyle = "#ffffff";
    ctx.font = "15px monospace";
    this.wrapText(ctx, this.lines[this.index] ?? "", x + 16, y + 52, w - 32, 20);

    ctx.fillStyle = "rgba(255,255,255,0.6)";
    ctx.font = "12px monospace";
    ctx.textAlign = "right";
    ctx.fillText("▼ toucher pour continuer", x + w - 14, y + boxH - 12);
  }

  private wrapText(
    ctx: CanvasRenderingContext2D,
    text: string,
    x: number,
    y: number,
    maxWidth: number,
    lineHeight: number
  ): void {
    const words = text.split(" ");
    let line = "";
    for (const word of words) {
      const test = line ? line + " " + word : word;
      if (ctx.measureText(test).width > maxWidth && line) {
        ctx.fillText(line, x, y);
        line = word;
        y += lineHeight;
      } else {
        line = test;
      }
    }
    ctx.fillText(line, x, y);
  }
}
