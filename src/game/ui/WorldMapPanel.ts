import type { MapId } from "../save/SaveManager";

interface Destination {
  id: MapId;
  name: string;
  /** Position sur la carte, en fraction de la zone. */
  fx: number;
  fy: number;
  stars: number;
  info: string;
  /** N'apparaît sur la carte qu'une fois débloquée (pas de pastille verrouillée). */
  revealOnly?: boolean;
}

const DESTINATIONS: Destination[] = [
  { id: "guilis", name: "Île des Guilis", fx: 0.28, fy: 0.58, stars: 1, info: "Ta maison, Guili et la plage." },
  { id: "dodo", name: "Île du Dodo", fx: 0.72, fy: 0.32, stars: 1, info: "Le jardin de cassonade de la Petite chouette." },
  {
    id: "normandie",
    name: "Normandie",
    fx: 0.12,
    fy: 0.82,
    stars: 2,
    info: "Un bocage inconnu, et la piste de ChatChoux et Choupisson.",
    revealOnly: true
  }
];

const MARKER_R = 34;
const TAP_R = 46;

/** Carte du monde : « La Mer des Bulles ». Met le jeu en pause. */
export class WorldMapPanel {
  open = false;
  /** Destination choisie par le joueur (null = aucune). */
  private selected: MapId | null = null;
  private currentMap: MapId = "guilis";
  /** Cartes accessibles (l'île des Ronrons se débloque avec la quête). */
  unlocked: Set<MapId> = new Set(["guilis"]);

  onTravel: ((to: MapId) => void) | null = null;
  onClose: (() => void) | null = null;

  private width = 0;
  private height = 0;

  show(currentMap: MapId): void {
    this.open = true;
    this.currentMap = currentMap;
    this.selected = null;
  }

  private markerPos(d: Destination): { x: number; y: number } {
    return { x: 16 + d.fx * (this.width - 32), y: 16 + d.fy * (this.height - 120) };
  }

  /** Destinations à afficher : celles "reveal only" restent cachées tant qu'elles ne sont pas débloquées. */
  private visibleDestinations(): Destination[] {
    return DESTINATIONS.filter((d) => !d.revealOnly || this.unlocked.has(d.id));
  }

  handleTap(x: number, y: number): void {
    if (!this.open) return;
    // Bouton de fermeture
    if (x > this.width - 56 && y < 56) {
      this.open = false;
      this.onClose?.();
      return;
    }
    // Bouton « Larguer les amarres »
    if (this.selected && this.selected !== this.currentMap && this.unlocked.has(this.selected)) {
      const bw = 200;
      const bh = 46;
      const bx = this.width - bw - 20;
      const by = this.height - bh - 16;
      if (x >= bx && x <= bx + bw && y >= by && y <= by + bh) {
        const to = this.selected;
        this.open = false;
        this.onTravel?.(to);
        return;
      }
    }
    // Marqueurs
    for (const d of this.visibleDestinations()) {
      const p = this.markerPos(d);
      if (Math.hypot(x - p.x, y - p.y) <= TAP_R) {
        this.selected = d.id;
        return;
      }
    }
  }

  draw(ctx: CanvasRenderingContext2D, width: number, height: number): void {
    if (!this.open) return;
    this.width = width;
    this.height = height;

    // Mer et damier léger
    ctx.fillStyle = "#123a63";
    ctx.fillRect(0, 0, width, height);
    ctx.fillStyle = "#14406e";
    for (let y = 0; y < height; y += 48) {
      for (let x = 0; x < width; x += 48) ctx.fillRect(x, y, 24, 24);
    }

    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 20px monospace";
    ctx.textAlign = "left";
    ctx.fillText("La Mer des Bulles", 20, 36);
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "13px monospace";
    ctx.fillText("Où va-t-on aujourd'hui ?", 20, 56);

    const visible = this.visibleDestinations();

    // Traits pointillés reliant chaque île à l'île des Guilis (le hub : on
    // part toujours de là, jamais d'une île à l'autre) — route du Bato.
    ctx.strokeStyle = "rgba(255,255,255,0.45)";
    ctx.lineWidth = 2;
    ctx.setLineDash([6, 6]);
    const hub = visible.find((d) => d.id === "guilis");
    if (hub) {
      const hubPos = this.markerPos(hub);
      for (const d of visible) {
        if (d.id === hub.id) continue;
        const p = this.markerPos(d);
        ctx.beginPath();
        ctx.moveTo(hubPos.x, hubPos.y);
        ctx.lineTo(p.x, p.y);
        ctx.stroke();
      }
    }
    ctx.setLineDash([]);

    // Marqueurs
    for (const d of visible) {
      const p = this.markerPos(d);
      const locked = !this.unlocked.has(d.id);
      ctx.fillStyle = locked
        ? "#5a6470"
        : d.id === "dodo"
          ? "#d9a3b8"
          : d.id === "normandie"
            ? "#8a9e5a"
            : "#5aa84e";
      ctx.beginPath();
      ctx.arc(p.x, p.y, MARKER_R, 0, Math.PI * 2);
      ctx.fill();
      if (d.id === this.currentMap) {
        ctx.strokeStyle = "#ffffff";
        ctx.lineWidth = 3;
        ctx.stroke();
      }
      if (this.selected === d.id) {
        ctx.strokeStyle = "#ffd76a";
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.arc(p.x, p.y, MARKER_R + 7, 0, Math.PI * 2);
        ctx.stroke();
      }
      ctx.fillStyle = "#ffffff";
      ctx.font = "bold 12px monospace";
      ctx.textAlign = "center";
      if (locked) ctx.fillText("🔒", p.x, p.y + 5);
      else if (d.id === this.currentMap) ctx.fillText("ici", p.x, p.y + 5);
      ctx.font = "12px monospace";
      ctx.fillText(d.name, p.x, p.y + MARKER_R + 18);
    }

    // Fiche de la destination sélectionnée
    if (this.selected) {
      const d = DESTINATIONS.find((x) => x.id === this.selected)!;
      const locked = !this.unlocked.has(d.id);
      const h = 78;
      const y = height - h - 8;
      ctx.fillStyle = "rgba(20,25,50,0.94)";
      ctx.beginPath();
      ctx.roundRect(16, y, width - 32, h, 10);
      ctx.fill();
      ctx.strokeStyle = "rgba(255,255,255,0.5)";
      ctx.lineWidth = 2;
      ctx.stroke();

      ctx.textAlign = "left";
      ctx.fillStyle = "#ffd76a";
      ctx.font = "bold 16px monospace";
      ctx.fillText(d.name, 32, y + 26);
      ctx.fillStyle = "rgba(255,255,255,0.85)";
      ctx.font = "13px monospace";
      ctx.fillText("★".repeat(d.stars) + "☆".repeat(3 - d.stars), 32, y + 48);
      ctx.fillText(locked ? "Trop loin pour aujourd'hui…" : d.info, 90, y + 48);
      ctx.fillStyle = "rgba(255,255,255,0.6)";
      ctx.font = "11px monospace";
      ctx.fillText("Voyage gratuit", 32, y + 66);

      // Bouton d'appareillage
      if (!locked && d.id !== this.currentMap) {
        const bw = 200;
        const bh = 46;
        const bx = width - bw - 20;
        const by = height - bh - 16;
        ctx.fillStyle = "rgba(90,168,78,0.9)";
        ctx.beginPath();
        ctx.roundRect(bx, by, bw, bh, 10);
        ctx.fill();
        ctx.strokeStyle = "#ffffff";
        ctx.lineWidth = 2;
        ctx.stroke();
        ctx.fillStyle = "#ffffff";
        ctx.font = "bold 15px monospace";
        ctx.textAlign = "center";
        ctx.fillText("Larguer les amarres", bx + bw / 2, by + 29);
      }
    }

    // Bouton de fermeture
    ctx.fillStyle = "rgba(255,255,255,0.2)";
    ctx.beginPath();
    ctx.roundRect(width - 56, 12, 40, 40, 8);
    ctx.fill();
    ctx.strokeStyle = "rgba(255,255,255,0.6)";
    ctx.lineWidth = 2;
    ctx.stroke();
    ctx.fillStyle = "#ffffff";
    ctx.font = "bold 18px monospace";
    ctx.textAlign = "center";
    ctx.fillText("✕", width - 36, 39);
  }
}
