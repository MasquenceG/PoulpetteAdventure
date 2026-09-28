import { ITEMS, type Inventory, type ItemId } from "../items";
import { LEVEL_CAP, statsForLevel, xpForLevel } from "../stats";
import type { Player } from "../entities/Player";
import type { LuxembourgQuest, NormandyQuest, VoyageQuest, WelcomeQuest } from "../save/SaveManager";
import type { SpriteBank, SpriteId } from "../render/Sprites";

type Tab = "sac" | "poulpette" | "quetes";

const TAB_LABELS: Record<Tab, string> = {
  sac: "Sac",
  poulpette: "Poulpette",
  quetes: "Quêtes"
};
const TABS: Tab[] = ["sac", "poulpette", "quetes"];

/** Ordre d'affichage des objets courants dans le Sac. */
const ITEM_ORDER: ItemId[] = ["beignet", "coquillage", "cassonade", "cle_appartement"];

/** Ordre d'affichage des objets légendaires, dans leur propre section du Sac. */
const LEGENDARY_ORDER: ItemId[] = ["dst_math", "terrine"];

/** Icône de chaque objet ; sans planche livrée, la pastille de couleur reste. */
const ITEM_SPRITES: Record<ItemId, SpriteId> = {
  coquillage: "item_coquillage",
  beignet: "item_beignet",
  cassonade: "item_cassonade",
  dst_math: "item_dst_math",
  terrine: "item_terrine",
  cle_appartement: "item_cle_appartement"
};

/**
 * Panneau du sac : 3 onglets (Sac / Poulpette / Quêtes).
 * Met le jeu en pause quand ouvert. Tap sur un aliment = consommation.
 */
export class InventoryPanel {
  open = false;
  private tab: Tab = "sac"; // dernier onglet consulté mémorisé
  /** Tap sur un objet : renvoie true si consommé (sinon l'icône vibre). */
  onConsume: ((id: ItemId) => boolean) | null = null;
  /** Bascule d'un réglage (son / vibrations). */
  onToggleSetting: ((key: "sound" | "vibration") => void) | null = null;
  /** Réglages courants, fournis par le jeu pour l'affichage. */
  settings = { sound: true, vibration: true };

  private shakeItem: ItemId | null = null;
  private shakeUntil = 0;
  // Géométrie recalculée à chaque draw, réutilisée par handleTap
  private px = 0;
  private py = 0;
  private pw = 0;
  private ph = 0;
  private rowItems: ItemId[] = [];
  /** Position Y (unités monde) de chaque ligne de `rowItems`, alignées entre elles. */
  private rowItemY: number[] = [];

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
    // Réglages en bas de l'onglet Poulpette
    if (this.tab === "poulpette") {
      const rowH = 30;
      const y0 = this.py + this.ph - 2 * rowH - 26;
      if (x >= this.px && x <= this.px + this.pw) {
        if (y >= y0 && y < y0 + rowH) this.onToggleSetting?.("sound");
        else if (y >= y0 + rowH && y < y0 + 2 * rowH) this.onToggleSetting?.("vibration");
      }
      return;
    }
    // Objets du Sac (rangées non uniformes : en-tête « Objets légendaires »
    // intercalé, donc recherche par position Y plutôt que par division fixe)
    if (this.tab === "sac") {
      const idx = this.rowItemY.findIndex((ry) => y >= ry && y < ry + 30);
      if (idx >= 0 && x >= this.px && x <= this.px + this.pw) {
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
    welcome: WelcomeQuest,
    voyage: VoyageQuest,
    capNormandie: NormandyQuest,
    capLuxembourg: LuxembourgQuest,
    sprites?: SpriteBank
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

    if (this.tab === "sac") this.drawBag(ctx, inventory, sprites);
    else if (this.tab === "poulpette") this.drawStats(ctx, player);
    else this.drawQuests(ctx, welcome, voyage, capNormandie, capLuxembourg);

    ctx.fillStyle = "rgba(255,255,255,0.5)";
    ctx.font = "11px monospace";
    ctx.textAlign = "center";
    ctx.fillText("toucher 🎒 pour fermer", x + w / 2, y + h - 10);
  }

  private drawBag(ctx: CanvasRenderingContext2D, inventory: Inventory, sprites?: SpriteBank): void {
    const { px: x, py: y } = this;
    this.rowItems.length = 0;
    this.rowItemY.length = 0;
    const regular = ITEM_ORDER.filter((id) => (inventory[id] ?? 0) > 0);
    const legendary = LEGENDARY_ORDER.filter((id) => (inventory[id] ?? 0) > 0);

    const rowY0 = y + 36 + 16;
    if (regular.length === 0 && legendary.length === 0) {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "15px monospace";
      ctx.textAlign = "left";
      ctx.fillText("(vide pour l'instant…)", x + 24, rowY0 + 16);
      return;
    }

    let ry = rowY0;
    for (const id of regular) {
      this.rowItems.push(id);
      this.rowItemY.push(ry);
      this.drawItemRow(ctx, id, inventory, ry, sprites);
      ry += 34;
    }
    if (legendary.length > 0) {
      ry += 8;
      ctx.fillStyle = "#ffd76a";
      ctx.font = "bold 13px monospace";
      ctx.textAlign = "left";
      ctx.fillText("Objets légendaires", x + 24, ry + 12);
      ry += 24;
      for (const id of legendary) {
        this.rowItems.push(id);
        this.rowItemY.push(ry);
        this.drawItemRow(ctx, id, inventory, ry, sprites);
        ry += 34;
      }
    }
  }

  /** Une ligne d'objet (icône, nom × quantité, soin éventuel), à une position Y donnée. */
  private drawItemRow(
    ctx: CanvasRenderingContext2D,
    id: ItemId,
    inventory: Inventory,
    ry: number,
    sprites?: SpriteBank
  ): void {
    const { px: x, pw: w } = this;
    const def = ITEMS[id];
    const now = performance.now();
    let shakeX = 0;
    if (this.shakeItem === id && now < this.shakeUntil) {
      shakeX = Math.sin(now / 18) * 3;
    }
    // Icône de l'objet (centrée sur la pastille), sinon pastille placeholder
    if (!sprites?.draw(ctx, ITEM_SPRITES[id], 0, x + 32 + shakeX, ry + 14)) {
      ctx.fillStyle = def.color;
      ctx.beginPath();
      ctx.roundRect(x + 22 + shakeX, ry + 4, 20, 20, 5);
      ctx.fill();
    }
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
    const bonus = player.maxHp - s.maxHp;
    ctx.fillText(`PV max  : ${player.maxHp} ♥${bonus > 0 ? ` (+${bonus} maison)` : ""}`, x + 24, ly);
    ctx.fillText(`Force   : ${s.force}`, x + 24, ly + 24);
    ctx.fillText(`Vitesse : ${s.speed}`, x + 24, ly + 48);

    // Réglages son / vibrations (tapables, aucun bouton permanent ajouté)
    const rowH = 30;
    const y0 = this.py + this.ph - 2 * rowH - 26;
    const rows: Array<["sound" | "vibration", string, boolean]> = [
      ["sound", "Sons", this.settings.sound],
      ["vibration", "Vibrations", this.settings.vibration]
    ];
    ctx.font = "14px monospace";
    for (let i = 0; i < rows.length; i++) {
      const [, label, on] = rows[i];
      const ry = y0 + i * rowH;
      ctx.fillStyle = "rgba(255,255,255,0.85)";
      ctx.textAlign = "left";
      ctx.fillText(label, x + 24, ry + 20);
      ctx.fillStyle = on ? "rgba(140,230,150,0.95)" : "rgba(255,255,255,0.4)";
      ctx.textAlign = "right";
      ctx.fillText(on ? "activé" : "coupé", x + w - 24, ry + 20);
    }
  }

  private drawQuests(
    ctx: CanvasRenderingContext2D,
    welcome: WelcomeQuest,
    voyage: VoyageQuest,
    capNormandie: NormandyQuest,
    capLuxembourg: LuxembourgQuest
  ): void {
    const { px: x, py: y } = this;
    let ly = y + 36 + 28;
    ctx.textAlign = "left";
    if (welcome.stage === "none") {
      ctx.fillStyle = "rgba(255,255,255,0.7)";
      ctx.font = "15px monospace";
      ctx.fillText("(aucune quête en cours)", x + 24, ly);
      ctx.fillText("Va donc saluer Guili !", x + 24, ly + 26);
      return;
    }

    // Quête tutoriel
    ctx.fillStyle = welcome.stage === "done" ? "rgba(255,255,255,0.55)" : "#ffd76a";
    ctx.font = "bold 15px monospace";
    ctx.fillText("Bienvenue chez les Guilis", x + 24, ly);
    ly += 22;
    ctx.font = "13px monospace";
    if (welcome.stage === "done") {
      ctx.fillStyle = "rgba(140,230,150,0.8)";
      ctx.fillText("✓ Quête terminée, bravo !", x + 24, ly);
      ly += 24;
    } else {
      const steps: Array<[boolean, string]> = [
        [welcome.kills >= 3, `Chatouiller 3 Chats (${welcome.kills}/3)`],
        [welcome.shells >= 3, `Ramasser 3 coquillages (${welcome.shells}/3)`]
      ];
      for (const [done, label] of steps) {
        ctx.fillStyle = done ? "rgba(140,230,150,0.95)" : "#ffffff";
        ctx.fillText(`${done ? "✓" : "•"} ${label}`, x + 24, ly);
        ly += 20;
      }
      if (welcome.kills >= 3 && welcome.shells >= 3) {
        ctx.fillStyle = "#ffd76a";
        ctx.fillText("→ Retourne voir Guili !", x + 24, ly);
        ly += 20;
      }
      return;
    }

    // Quête du voyage
    if (voyage.stage === "none") return;
    ctx.fillStyle = voyage.stage === "done" ? "rgba(255,255,255,0.55)" : "#ffd76a";
    ctx.font = "bold 15px monospace";
    ctx.fillText("Cap sur l'île du Dodo", x + 24, ly);
    ly += 22;
    ctx.font = "13px monospace";
    if (voyage.stage === "done") {
      ctx.fillStyle = "rgba(140,230,150,0.8)";
      ctx.fillText("✓ Quête terminée, la Fête est sauvée !", x + 24, ly);
      ly += 24;
    } else {
      const steps: Array<[boolean, string]> = [
        [voyage.step > 1, "Aider Guili à préparer Le Bato"],
        [voyage.step > 2, "Saluer la Petite chouette qui chante"],
        [voyage.cassonade >= 3, `Récolter de la cassonade (${voyage.cassonade}/3)`],
        [false, "Rapporter la cassonade à Guili"]
      ];
      // N'affiche que les étapes atteintes, pour ne pas spoiler
      const visible = Math.min(steps.length, voyage.step + 1);
      for (let i = 0; i < visible; i++) {
        const [done, label] = steps[i];
        ctx.fillStyle = done ? "rgba(140,230,150,0.95)" : "#ffffff";
        ctx.fillText(`${done ? "✓" : "•"} ${label}`, x + 24, ly);
        ly += 20;
      }
      if (voyage.step >= 4) {
        ctx.fillStyle = "#ffd76a";
        ctx.fillText("→ Rentre voir Guili !", x + 24, ly);
        ly += 20;
      }
      return;
    }

    // Quête « Cap sur la Normandie »
    if (capNormandie.stage === "none") return;
    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 15px monospace";
    ctx.fillText("Cap sur la Normandie", x + 24, ly);
    ly += 22;
    ctx.font = "13px monospace";
    const cnSteps: Array<[boolean, string]> = [
      [capNormandie.step >= 1, "Repenser à ChatChoux et Choupisson (revoir la photo)"],
      [capNormandie.step >= 2, "Demander à la Grosse Marmotte si elle sait où ils sont"],
      [capNormandie.step >= 3, "Trouver leur appartement en Normandie"],
      [capNormandie.step >= 4, "Trouver quelqu'un qui les a connus à l'ESIGELEC"]
    ];
    // N'affiche que les étapes atteintes, pour ne pas spoiler
    const cnVisible = Math.min(cnSteps.length, capNormandie.step + 1);
    for (let i = 0; i < cnVisible; i++) {
      const [done, label] = cnSteps[i];
      ctx.fillStyle = done ? "rgba(140,230,150,0.95)" : "#ffffff";
      ctx.fillText(`${done ? "✓" : "•"} ${label}`, x + 24, ly);
      ly += 20;
    }
    if (capNormandie.step === 3) {
      ctx.fillStyle = "#ffd76a";
      ctx.fillText("→ Direction : ESIGELEC !", x + 24, ly);
    }
    ly += 24;

    // Quête « Cap sur le Luxembourg »
    if (capLuxembourg.stage === "none") return;
    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 15px monospace";
    ctx.fillText("Cap sur le Luxembourg", x + 24, ly);
    ly += 22;
    ctx.font = "13px monospace";
    const clSteps: Array<[boolean, string]> = [
      [capLuxembourg.step >= 1, "Prendre le bus à Normandie"],
      [capLuxembourg.step >= 2, "Trouver la clé de l'appartement, à Clausen"],
      [capLuxembourg.step >= 3, "Trouver l'Appartement miteux et la note de Choupisson"],
      [capLuxembourg.step >= 4, "Retrouver Petit-Choupisson à Belval"],
      [capLuxembourg.step >= 5, "Retourner à la Gare centrale"]
    ];
    const clVisible = Math.min(clSteps.length, capLuxembourg.step + 1);
    for (let i = 0; i < clVisible; i++) {
      const [done, label] = clSteps[i];
      ctx.fillStyle = done ? "rgba(140,230,150,0.95)" : "#ffffff";
      ctx.fillText(`${done ? "✓" : "•"} ${label}`, x + 24, ly);
      ly += 20;
    }
    if (capLuxembourg.step === 5) {
      ctx.fillStyle = "#ffd76a";
      ctx.fillText("→ Direction : DLR ?", x + 24, ly);
    }
  }
}
