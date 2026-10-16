import { ITEMS, type Inventory, type ItemId } from "../items";
import { HOUSE_MAX_LEVEL, HOUSE_UPGRADES } from "../stats";
import type { SpriteBank } from "../render/Sprites";
import { UiSkinCache, uiFitFrame } from "./UiPixels";
import {
  HOUSE_NAMES,
  HOUSE_PANEL_MAX,
  HOUSE_PANEL_UPGRADE,
  housePanelCost,
  housePanelEffect,
  housePanelNext,
  housePanelTitle
} from "../text/interface";

/** Panneau d'amélioration de la maison (ouvert en tapant l'établi). */
export class HousePanel {
  open = false;
  /** Renvoie true si l'amélioration a été payée et appliquée. */
  onUpgrade: (() => boolean) | null = null;

  private px = 0;
  private py = 0;
  private pw = 0;
  private ph = 0;
  private canUpgrade = false;
  private readonly skin = new UiSkinCache();

  show(): void {
    this.open = true;
  }

  handleTap(x: number, y: number): void {
    if (!this.open) return;
    // Fermeture
    if (x > this.px + this.pw - 48 && y < this.py + 48) {
      this.open = false;
      return;
    }
    // Bouton « Améliorer »
    const bw = 220;
    const bh = 46;
    const bx = this.px + (this.pw - bw) / 2;
    const by = this.py + this.ph - bh - 16;
    if (this.canUpgrade && x >= bx && x <= bx + bw && y >= by && y <= by + bh) {
      this.onUpgrade?.();
    }
  }

  draw(
    ctx: CanvasRenderingContext2D,
    width: number,
    height: number,
    houseLevel: number,
    inventory: Inventory,
    sprites?: SpriteBank
  ): void {
    if (!this.open) return;
    this.pw = Math.min(460, width - 60);
    this.ph = Math.min(300, height - 30);
    this.px = (width - this.pw) / 2;
    this.py = (height - this.ph) / 2;
    const { px: x, py: y, pw: w, ph: h } = this;

    // Panneau désactivé en jeu (voir CLAUDE.md « Contenu retiré ») : seul son
    // cadre reprend le cuir cousu du Sac ; boutons encore vectoriels.
    const box = uiFitFrame(x, y, w, h);
    if (!this.skin.frame(ctx, sprites, box.w, box.h, box.x, box.y)) {
      ctx.fillStyle = "rgba(20,25,50,0.94)";
      ctx.beginPath();
      ctx.roundRect(x, y, w, h, 10);
      ctx.fill();
      ctx.strokeStyle = "#ffffff";
      ctx.lineWidth = 2;
      ctx.stroke();
    }

    ctx.textAlign = "left";
    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 17px monospace";
    ctx.fillText(housePanelTitle(HOUSE_NAMES[houseLevel]), x + 22, y + 32);

    const next = HOUSE_UPGRADES.find((u) => u.level === houseLevel + 1);
    if (!next || houseLevel >= HOUSE_MAX_LEVEL) {
      ctx.fillStyle = "rgba(140,230,150,0.95)";
      ctx.font = "15px monospace";
      ctx.fillText(HOUSE_PANEL_MAX, x + 22, y + 70);
      this.canUpgrade = false;
    } else {
      ctx.fillStyle = "#ffffff";
      ctx.font = "15px monospace";
      ctx.fillText(housePanelNext(next.name), x + 22, y + 60);

      // Coûts, en vert si le compte y est
      let ly = y + 92;
      let affordable = true;
      ctx.font = "14px monospace";
      for (const c of next.cost) {
        const have = inventory[c.id as ItemId] ?? 0;
        const ok = have >= c.count;
        if (!ok) affordable = false;
        const def = ITEMS[c.id as ItemId];
        ctx.fillStyle = def.color;
        ctx.beginPath();
        ctx.roundRect(x + 22, ly - 13, 16, 16, 4);
        ctx.fill();
        ctx.fillStyle = ok ? "rgba(140,230,150,0.95)" : "#ff9a9a";
        ctx.fillText(housePanelCost(def.name, have, c.count), x + 46, ly);
        ly += 24;
      }

      // Effets
      ly += 6;
      ctx.fillStyle = "rgba(255,255,255,0.8)";
      ctx.font = "13px monospace";
      for (const e of next.effects) {
        ctx.fillText(housePanelEffect(e), x + 22, ly);
        ly += 20;
      }

      // Bouton
      this.canUpgrade = affordable;
      const bw = 220;
      const bh = 46;
      const bx = x + (w - bw) / 2;
      const by = y + h - bh - 16;
      ctx.fillStyle = affordable ? "rgba(90,168,78,0.9)" : "rgba(255,255,255,0.15)";
      ctx.beginPath();
      ctx.roundRect(bx, by, bw, bh, 10);
      ctx.fill();
      ctx.strokeStyle = affordable ? "#ffffff" : "rgba(255,255,255,0.35)";
      ctx.lineWidth = 2;
      ctx.stroke();
      ctx.fillStyle = affordable ? "#ffffff" : "rgba(255,255,255,0.5)";
      ctx.font = "bold 15px monospace";
      ctx.textAlign = "center";
      ctx.fillText(HOUSE_PANEL_UPGRADE, bx + bw / 2, by + 29);
    }

    // Bouton de fermeture
    ctx.fillStyle = "rgba(255,255,255,0.2)";
    ctx.beginPath();
    ctx.roundRect(x + w - 48, y + 8, 40, 40, 8);
    ctx.fill();
    ctx.fillStyle = "#ffffff";
    ctx.font = "bold 18px monospace";
    ctx.textAlign = "center";
    ctx.fillText("✕", x + w - 28, y + 35);
  }
}
