import { ITEMS, type Inventory, type ItemId } from "../items";
import { LEVEL_CAP, statsForLevel, xpForLevel } from "../stats";
import type { Player } from "../entities/Player";
import type { QuestSave } from "../save/SaveManager";

type Tab = "sac" | "poulpette" | "quetes";

const TAB_LABELS: Record<Tab, string> = {
  sac: "Sac",
  poulpette: "Poulpette",
  quetes: "Quêtes"
};
const TABS: Tab[] = ["sac", "poulpette", "quetes"];

/** Ordre d'affichage des objets dans le Sac. */
const ITEM_ORDER: ItemId[] = ["algue", "beignet", "coquillage", "perle"];

/**
 * Panneau du sac : 3 onglets (Sac / Poulpette / Quêtes).
 * Met le jeu en pause quand ouvert. Tap sur un aliment = consommation.
 */
export class InventoryPanel {
  open = false;
  private tab: Tab = "sac"; // dernier onglet consulté mémorisé
  /** Tap sur un objet : renvoie true si consommé (sinon l'icône vibre). */
  onConsume: ((id: ItemId) => boolean) | null = null;

  private shakeItem: ItemId | null = null;
  private shakeUntil = 0;
  // Géométrie recalculée à chaque draw, réutilisée par handleTap
  private px = 0;
  private py = 0;
  private pw = 0;
  private ph = 0;
  private rowItems: ItemId[] = [];

  toggle(): void {
    this.open = !this.open;
  }

  /** Gère un tap écran quand le panneau est ouvert. */
  handleTap(x: number, y: number): void {
    if (!this.open) return;
    const tabH = 36;
    // Onglets
    if (y >= this.py && y <= this.py + tabH && x >= this.px && x <= this.px + this.pw) {
      const idx = Math.floor(((x - this.px) / this.pw) * TABS.length);
      this.tab = TABS[Math.max(0, Math.min(TABS.length - 1, idx))];
      return;
    }
    // Objets du Sac
    if (this.tab === "sac") {
      const rowY0 = this.py + tabH + 16;
      const idx = Math.floor((y - rowY0) / 34);
      if (idx >= 0 && idx < this.rowItems.length && x >= this.px && x <= this.px + this.pw) {
        const id = this.rowItems[idx];
        const consumed = this.onConsume?.(id) ?? false;
        if (!consumed) {
          this.shakeItem = id;
          this.shakeUntil = performance.now() + 300;
        }
      }
    }
  }

  draw(
    ctx: CanvasRenderingContext2D,
    width: number,
    height: number,
    inventory: Inventory,
    player: Player,
    quest: QuestSave
  ): void {
    if (!this.open) return;
    this.pw = Math.min(460, width - 60);
    this.ph = Math.min(280, height - 40);
    this.px = (width - this.pw) / 2;
    this.py = (height - this.ph) / 2;
    const { px: x, py: y, pw: w, ph: h } = this;
    const tabH = 36;

    ctx.fillStyle = "rgba(20,25,50,0.94)";
    ctx.strokeStyle = "#ffffff";
    ctx.lineWidth = 2;
    ctx.beginPath();
    ctx.roundRect(x, y, w, h, 10);
    ctx.fill();
    ctx.stroke();

    // Onglets
    for (let i = 0; i < TABS.length; i++) {
      const t = TABS[i];
      const tx = x + (w / TABS.length) * i;
      const tw = w / TABS.length;
      if (t === this.tab) {
        ctx.fillStyle = "rgba(255,255,255,0.14)";
        ctx.beginPath();
        ctx.roundRect(tx + 3, y + 3, tw - 6, tabH - 4, 7);
        ctx.fill();
      }
      ctx.fillStyle = t === this.tab ? "#ffd76a" : "rgba(255,255,255,0.7)";
      ctx.font = "bold 15px monospace";
      ctx.textAlign = "center";
      ctx.fillText(TAB_LABELS[t], tx + tw / 2, y + 25);
    }
    ctx.strokeStyle = "rgba(255,255,255,0.3)";
    ctx.beginPath();
    ctx.moveTo(x + 8, y + tabH + 2);
    ctx.lineTo(x + w - 8, y + tabH + 2);
    ctx.stroke();

    if (this.tab === "sac") this.drawBag(ctx, inventory);
    else if (this.tab === "poulpette") this.drawStats(ctx, player);
    else this.drawQuests(ctx, quest);

    ctx.fillStyle = "rgba(255,255,255,0.5)";
    ctx.font = "11px monospace";
    ctx.textAlign = "center";
    ctx.fillText("toucher 🎒 pour fermer", x + w / 2, y + h - 10);
  }

  private drawBag(ctx: CanvasRenderingContext2D, inventory: Inventory): void {
    const { px: x, py: y, pw: w } = this;
    this.rowItems.length = 0;
    for (const id of ITEM_ORDER) {
      if ((inventory[id] ?? 0) > 0) this.rowItems.push(id);
    }
    const rowY0 = y + 36 + 16;
    if (this.rowItems.length === 0) {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "15px monospace";
      ctx.textAlign = "left";
      ctx.fillText("(vide pour l'instant…)", x + 24, rowY0 + 16);
      return;
    }
    const now = performance.now();
    for (let i = 0; i < this.rowItems.length; i++) {
      const id = this.rowItems[i];
      const def = ITEMS[id];
      const ry = rowY0 + i * 34;
      let shakeX = 0;
      if (this.shakeItem === id && now < this.shakeUntil) {
        shakeX = Math.sin(now / 18) * 3;
      }
      // Pastille placeholder de l'objet
      ctx.fillStyle = def.color;
      ctx.beginPath();
      ctx.roundRect(x + 22 + shakeX, ry + 4, 20, 20, 5);
      ctx.fill();
      ctx.fillStyle = "#ffffff";
      ctx.font = "15px monospace";
      ctx.textAlign = "left";
      ctx.fillText(`${def.name} × ${inventory[id]}`, x + 54, ry + 19);
      if (def.heal !== 0) {
        ctx.fillStyle = "rgba(140,230,150,0.9)";
        ctx.font = "12px monospace";
        ctx.textAlign = "right";
        ctx.fillText(def.heal === -1 ? "soigne tout" : `+${def.heal} PV`, x + w - 22, ry + 19);
      }
    }
  }

  private drawStats(ctx: CanvasRenderingContext2D, player: Player): void {
    const { px: x, py: y, pw: w } = this;
    const s = statsForLevel(player.level);
    let ly = y + 36 + 30;
    ctx.textAlign = "left";
    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 17px monospace";
    ctx.fillText(`Niveau ${player.level}`, x + 24, ly);

    // Barre d'XP
    ly += 16;
    const barW = w - 48;
    if (player.level >= LEVEL_CAP) {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "13px monospace";
      ctx.fillText("Niveau max (Alpha)", x + 24, ly + 12);
    } else {
      const prev = xpForLevel(player.level);
      const next = xpForLevel(player.level + 1);
      const frac = Math.max(0, Math.min(1, (player.xp - prev) / (next - prev)));
      ctx.fillStyle = "rgba(255,255,255,0.15)";
      ctx.beginPath();
      ctx.roundRect(x + 24, ly, barW, 12, 6);
      ctx.fill();
      ctx.fillStyle = "#78c8ff";
      ctx.beginPath();
      ctx.roundRect(x + 24, ly, Math.max(6, barW * frac), 12, 6);
      ctx.fill();
      ctx.fillStyle = "rgba(255,255,255,0.8)";
      ctx.font = "12px monospace";
      ctx.fillText(`${player.xp} / ${next} XP`, x + 24, ly + 26);
    }

    ly += 46;
    ctx.fillStyle = "#ffffff";
    ctx.font = "15px monospace";
    ctx.fillText(`PV max  : ${s.maxHp} ♥`, x + 24, ly);
    ctx.fillText(`Force   : ${s.force}`, x + 24, ly + 24);
    ctx.fillText(`Vitesse : ${s.speed}`, x + 24, ly + 48);
  }

  private drawQuests(ctx: CanvasRenderingContext2D, quest: QuestSave): void {
    const { px: x, py: y } = this;
    let ly = y + 36 + 30;
    ctx.textAlign = "left";
    if (quest.stage === "none") {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "15px monospace";
      ctx.fillText("(aucune quête en cours)", x + 24, ly);
      ctx.fillText("Va donc saluer Guili !", x + 24, ly + 26);
      return;
    }
    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 16px monospace";
    ctx.fillText("Bienvenue chez les Guilis", x + 24, ly);
    ly += 28;
    ctx.font = "14px monospace";
    if (quest.stage === "done") {
      ctx.fillStyle = "rgba(140,230,150,0.95)";
      ctx.fillText("✓ Quête terminée, bravo !", x + 24, ly);
      return;
    }
    const steps: Array<{ done: boolean; label: string }> = [
      { done: quest.kills >= 3, label: `Chatouiller 3 Chatouilleux (${quest.kills}/3)` },
      { done: quest.shells >= 3, label: `Ramasser 3 coquillages (${quest.shells}/3)` }
    ];
    for (const step of steps) {
      ctx.fillStyle = step.done ? "rgba(140,230,150,0.95)" : "#ffffff";
      ctx.fillText(`${step.done ? "✓" : "•"} ${step.label}`, x + 24, ly);
      ly += 24;
    }
    if (quest.kills >= 3 && quest.shells >= 3) {
      ctx.fillStyle = "#ffd76a";
      ctx.fillText("→ Retourne voir Guili !", x + 24, ly);
    }
  }
}
