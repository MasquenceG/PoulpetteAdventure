/** Panneau d'inventaire placeholder. Met le jeu en pause quand ouvert. */
export class InventoryPanel {
  open = false;

  toggle(): void {
    this.open = !this.open;
  }

  draw(
    ctx: CanvasRenderingContext2D,
    width: number,
    height: number,
    inventory: Record<string, number>
  ): void {
    if (!this.open) return;
    const w = Math.min(420, width - 60);
    const h = Math.min(260, height - 60);
    const x = (width - w) / 2;
    const y = (height - h) / 2;

    ctx.fillStyle = "rgba(20,25,50,0.94)";
    ctx.strokeStyle = "#ffffff";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.roundRect(x, y, w, h, 10);
    ctx.fill();
    ctx.stroke();

    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 18px monospace";
    ctx.textAlign = "center";
    ctx.fillText("Inventaire", x + w / 2, y + 30);

    const items = Object.entries(inventory).filter(([, n]) => n > 0);
    ctx.font = "15px monospace";
    ctx.textAlign = "left";
    if (items.length === 0) {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.fillText("(vide pour l'instant…)", x + 24, y + 70);
    } else {
      ctx.fillStyle = "#ffffff";
      items.forEach(([name, count], i) => {
        ctx.fillText(`• ${name} × ${count}`, x + 24, y + 70 + i * 26);
      });
    }

    ctx.fillStyle = "rgba(255,255,255,0.6)";
    ctx.font = "12px monospace";
    ctx.textAlign = "center";
    ctx.fillText("toucher 🎒 pour fermer", x + w / 2, y + h - 16);
  }
}
