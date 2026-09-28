import type { MapId } from "../save/SaveManager";
import type { SpriteBank } from "../render/Sprites";

/** Comment on rejoint cette destination : détermine le style du marqueur et du trait de route. */
type Transport = "boat" | "bus";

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
  /** Mode de transport pour la rejoindre (Le Bato depuis l'île des Guilis, ou le bus depuis Normandie). */
  transport: Transport;
  /** Couleur de la pastille placeholder (repli si `markerSprite` n'est pas livré). */
  color: string;
}

const DESTINATIONS: Destination[] = [
  {
    id: "guilis",
    name: "Île des Guilis",
    fx: 0.28,
    fy: 0.58,
    stars: 1,
    info: "Ta maison, Guili et la plage.",
    transport: "boat",
    color: "#5aa84e"
  },
  {
    id: "dodo",
    name: "Île du Dodo",
    fx: 0.72,
    fy: 0.32,
    stars: 1,
    info: "Le jardin de cassonade de la Petite chouette.",
    transport: "boat",
    color: "#d9a3b8"
  },
  {
    id: "normandie",
    name: "Normandie",
    fx: 0.12,
    fy: 0.82,
    stars: 2,
    info: "Un bocage inconnu, et la piste de ChatChoux et Choupisson.",
    revealOnly: true,
    transport: "boat",
    color: "#8a9e5a"
  },
  {
    id: "luxembourg",
    name: "Luxembourg-Ville",
    fx: 0.88,
    fy: 0.86,
    stars: 3,
    info: "Un long trajet en bus depuis Normandie, sur la piste de Choupisson.",
    revealOnly: true,
    transport: "bus",
    color: "#c9a35a"
  }
];

const MARKER_R = 34;
const TAP_R = 46;
/** Échelle du pantin de Poulpette (dessiné à 48×48) au-dessus de la destination courante. */
const POULPETTE_SCALE = 0.58;

/**
 * Carte du monde : « La Mer des Bulles ». Met le jeu en pause.
 *
 * Fond peint en repli placeholder (`world_map_bg`, voir `Sprites.ts` — même
 * mécanisme sprite-ou-placeholder que le reste du jeu), marqueurs par
 * destination (repli placeholder géométrique selon `transport`), et Poulpette
 * elle-même (son sprite `poulpette_idle`, réduit, repli pastille + 🐙) posée
 * au-dessus de la destination courante plutôt qu'un anneau blanc générique.
 */
export class WorldMapPanel {
  open = false;
  /** Destination choisie par le joueur (null = aucune). */
  private selected: MapId | null = null;
  private currentMap: MapId = "guilis";
  /** Cartes accessibles (chacune se débloque avec sa propre quête). */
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

  draw(ctx: CanvasRenderingContext2D, width: number, height: number, sprites?: SpriteBank): void {
    if (!this.open) return;
    this.width = width;
    this.height = height;

    this.drawBackground(ctx, width, height, sprites);

    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 20px monospace";
    ctx.textAlign = "left";
    ctx.fillText("La Mer des Bulles", 20, 36);
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "13px monospace";
    ctx.fillText("Où va-t-on aujourd'hui ?", 20, 56);

    const visible = this.visibleDestinations();
    this.drawRoutes(ctx, visible);

    for (const d of visible) this.drawMarker(ctx, d, sprites);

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
      ctx.fillText(d.transport === "bus" ? "Voyage gratuit — en bus" : "Voyage gratuit — Le Bato", 32, y + 66);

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
        ctx.fillText(d.transport === "bus" ? "Monter dans le bus" : "Larguer les amarres", bx + bw / 2, by + 29);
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

  /** Fond de carte peint (`world_map_bg`), avec repli mer + damier léger. */
  private drawBackground(
    ctx: CanvasRenderingContext2D,
    width: number,
    height: number,
    sprites?: SpriteBank
  ): void {
    if (sprites?.drawFullscreen(ctx, "world_map_bg", width, height)) return;
    ctx.fillStyle = "#123a63";
    ctx.fillRect(0, 0, width, height);
    ctx.fillStyle = "#14406e";
    for (let y = 0; y < height; y += 48) {
      for (let x = 0; x < width; x += 48) ctx.fillRect(x, y, 24, 24);
    }
  }

  /**
   * Traits de route, un style par mode de transport : Le Bato (pointillés
   * blancs) part de l'île des Guilis vers chaque destination "boat" — le hub
   * historique — tandis que le bus (pointillés ambrés, plus serrés) part de
   * Normandie vers chaque destination "bus". Un futur mode de transport
   * ajoute juste son propre `transport` et son propre point de départ ici.
   */
  private drawRoutes(ctx: CanvasRenderingContext2D, visible: Destination[]): void {
    ctx.lineWidth = 2;

    const hub = visible.find((d) => d.id === "guilis");
    if (hub) {
      const hubPos = this.markerPos(hub);
      ctx.strokeStyle = "rgba(255,255,255,0.45)";
      ctx.setLineDash([6, 6]);
      for (const d of visible) {
        if (d.transport !== "boat" || d.id === hub.id) continue;
        const p = this.markerPos(d);
        ctx.beginPath();
        ctx.moveTo(hubPos.x, hubPos.y);
        ctx.lineTo(p.x, p.y);
        ctx.stroke();
      }
    }

    const busHub = visible.find((d) => d.id === "normandie");
    if (busHub) {
      const busHubPos = this.markerPos(busHub);
      ctx.strokeStyle = "rgba(255,196,90,0.55)";
      ctx.setLineDash([3, 5]);
      for (const d of visible) {
        if (d.transport !== "bus") continue;
        const p = this.markerPos(d);
        ctx.beginPath();
        ctx.moveTo(busHubPos.x, busHubPos.y);
        ctx.lineTo(p.x, p.y);
        ctx.stroke();
      }
    }
    ctx.setLineDash([]);
  }

  /** Un marqueur de destination : pastille placeholder selon `transport`, ou sa Poulpette si c'est ici. */
  private drawMarker(ctx: CanvasRenderingContext2D, d: Destination, sprites?: SpriteBank): void {
    const p = this.markerPos(d);
    const locked = !this.unlocked.has(d.id);

    const markerSprite = d.transport === "bus" ? "map_marker_city" : "map_marker_island";
    if (!sprites?.draw(ctx, markerSprite, 0, p.x, p.y)) {
      ctx.fillStyle = locked ? "#5a6470" : d.color;
      ctx.beginPath();
      // Île = pastille ronde (comme la terre vue de haut) ; ville = pastille
      // arrondie carrée (évoque un pâté de maisons) — repli géométrique en
      // attendant les marqueurs peints.
      if (d.transport === "bus") {
        ctx.roundRect(p.x - MARKER_R * 0.8, p.y - MARKER_R * 0.8, MARKER_R * 1.6, MARKER_R * 1.6, 10);
      } else {
        ctx.arc(p.x, p.y, MARKER_R, 0, Math.PI * 2);
      }
      ctx.fill();
    }
    if (this.selected === d.id) {
      ctx.strokeStyle = "#ffd76a";
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.arc(p.x, p.y, MARKER_R + 7, 0, Math.PI * 2);
      ctx.stroke();
    }
    if (locked) {
      ctx.fillStyle = "#ffffff";
      ctx.font = "bold 12px monospace";
      ctx.textAlign = "center";
      ctx.fillText("🔒", p.x, p.y + 5);
    }
    ctx.fillStyle = "#ffffff";
    ctx.font = "12px monospace";
    ctx.textAlign = "center";
    ctx.fillText(d.name, p.x, p.y + MARKER_R + 18);

    // Poulpette elle-même, posée au-dessus de la destination où elle se
    // trouve actuellement — remplace l'ancien anneau blanc + « ici ».
    if (d.id === this.currentMap) this.drawHereMarker(ctx, p, sprites);
  }

  /**
   * Anneau blanc (repère visuel de la destination courante) + Poulpette
   * posée dessus, à échelle réduite. Réutilise le sprite déjà chargé par le
   * banc de sprites (`poulpette_idle`, voir `Sprites.ts`) ; sans lui, une
   * pastille blanche et 🐙 (même registre que les autres émojis d'interface
   * du jeu : 🔒, 💤…).
   */
  private drawHereMarker(
    ctx: CanvasRenderingContext2D,
    p: { x: number; y: number },
    sprites?: SpriteBank
  ): void {
    ctx.strokeStyle = "#ffffff";
    ctx.lineWidth = 3;
    ctx.beginPath();
    ctx.arc(p.x, p.y, MARKER_R, 0, Math.PI * 2);
    ctx.stroke();

    const cy = p.y - MARKER_R * 0.55;
    ctx.save();
    ctx.translate(p.x, cy);
    ctx.scale(POULPETTE_SCALE, POULPETTE_SCALE);
    const drawn = sprites?.draw(ctx, "poulpette_idle", 0, 0, 0) ?? false;
    ctx.restore();

    if (!drawn) {
      const r = MARKER_R * POULPETTE_SCALE * 0.6;
      ctx.fillStyle = "#ffffff";
      ctx.beginPath();
      ctx.arc(p.x, cy, r, 0, Math.PI * 2);
      ctx.fill();
      ctx.font = `${Math.round(r * 1.6)}px monospace`;
      ctx.textAlign = "center";
      ctx.fillText("🐙", p.x, cy + r * 0.6);
    }
  }
}
