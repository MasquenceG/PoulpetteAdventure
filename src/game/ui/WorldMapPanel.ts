import type { MapId } from "../save/SaveManager";
import { frameAt, type SpriteBank, type SpriteId } from "../render/Sprites";
import {
  UI_PX,
  UiSkinCache,
  toCss,
  toDevice,
  uiBegin,
  uiBlit,
  uiEnd,
  uiFitFrame,
  uiLen,
  uiSlice,
  uiSpriteCentered
} from "./UiPixels";
// Tous les textes affichés vivent dans ../text (voir LISEZ-MOI.md)
import {
  MAP_NAME_AUDUN,
  MAP_NAME_DLR,
  MAP_NAME_DODO,
  MAP_NAME_GUILIS,
  MAP_NAME_LUXEMBOURG,
  MAP_NAME_MOSELLE,
  MAP_NAME_NORMANDIE,
  MAP_NAME_SOLLER,
  WORLD_MAP_GO_BOAT,
  WORLD_MAP_GO_BUS,
  WORLD_MAP_INFO_AUDUN,
  WORLD_MAP_INFO_DLR,
  WORLD_MAP_INFO_DODO,
  WORLD_MAP_INFO_GUILIS,
  WORLD_MAP_INFO_LUXEMBOURG,
  WORLD_MAP_INFO_MOSELLE,
  WORLD_MAP_INFO_NORMANDIE,
  WORLD_MAP_INFO_SOLLER,
  WORLD_MAP_SUBTITLE,
  WORLD_MAP_TITLE,
  WORLD_MAP_TOO_FAR,
  WORLD_MAP_TRIP_BOAT,
  WORLD_MAP_TRIP_BUS
} from "../text";

// Habillage pixel art des éléments d'interface (assets-src/ui/hud/, pixels
// d'interface) : fond, routes et marqueurs gardent leur rendu au zoom du monde.
/** `ui_button` : 24×40, bouts 10 ; face centrée sur la ligne 17,5 (non appuyé). */
const BUTTON_H = 40;
const BUTTON_CAP = 10;
const BUTTON_TEXT_ROW = 17.5;
/** `ui_picto` : étoile (frame 2) et étoile vide (frame 3), 12×12. */
const PICTO_STAR = 2;
const PICTO_STAR_EMPTY = 3;
const PICTO = 12;

/** Comment on rejoint cette destination : détermine le style du marqueur et du trait de route. */
type Transport = "boat" | "bus";

interface Destination {
  id: MapId;
  name: string;
  /** Ancre du marqueur, en pixels de `world_map_bg` (voir ROADMAP.md étape 8). */
  ax: number;
  ay: number;
  stars: number;
  info: string;
  /** N'apparaît sur la carte qu'une fois débloquée (pas de pastille verrouillée). */
  revealOnly?: boolean;
  /** Mode de transport : style du marqueur et du trait (Le Bato depuis l'île des Guilis, ou le bus). Le voyage lui-même est possible de partout. */
  transport: Transport;
  /**
   * Marqueur dédié à cette destination (choix de l'utilisateur : une
   * vignette par lieu plutôt qu'un marqueur par mode de transport) —
   * planche de 3 frames : normal / sélectionné / verrouillé.
   */
  marker: SpriteId;
  /** Couleur de la pastille placeholder (repli si le sprite marqueur n'est pas livré). */
  color: string;
  /**
   * Points de passage du trait de route jusqu'à cette destination (pixels de
   * `world_map_bg`) : le bus suit la route de terre peinte plutôt qu'une
   * ligne droite à travers champs. Sans ce champ, la route est une ligne
   * droite hub -> destination (les trajets en Bato, toujours au-dessus de
   * l'eau).
   */
  routeVia?: [number, number][];
  /**
   * Destination d'où part le trait de bus (défaut : Normandie), purement
   * visuel. Le bus est une chaîne dessinée : DLR depuis Luxembourg-Ville,
   * Audun-le-Tiche depuis DLR, Port de Sóller depuis Audun-le-Tiche. Cela
   * n'empêche pas de voyager directement de n'importe où vers n'importe où.
   */
  busFrom?: MapId;
}


/** Taille de référence du fond peint, en unités monde (voir ROADMAP.md étape 8). */
const BG_W = 960;
const BG_H = 432;

const DESTINATIONS: Destination[] = [
  {
    id: "guilis",
    name: MAP_NAME_GUILIS,
    ax: 360,
    ay: 184,
    stars: 1,
    info: WORLD_MAP_INFO_GUILIS,
    transport: "boat",
    marker: "map_marker_guilis",
    color: "#5aa84e"
  },
  {
    id: "dodo",
    name: MAP_NAME_DODO,
    ax: 608,
    ay: 128,
    stars: 1,
    info: WORLD_MAP_INFO_DODO,
    transport: "boat",
    marker: "map_marker_dodo",
    color: "#d9a3b8"
  },
  {
    id: "normandie",
    name: MAP_NAME_NORMANDIE,
    ax: 256,
    ay: 262,
    stars: 2,
    info: WORLD_MAP_INFO_NORMANDIE,
    revealOnly: true,
    transport: "boat",
    marker: "map_marker_normandie",
    color: "#8a9e5a"
  },
  {
    id: "luxembourg",
    name: MAP_NAME_LUXEMBOURG,
    ax: 510,
    ay: 300,
    stars: 3,
    info: WORLD_MAP_INFO_LUXEMBOURG,
    revealOnly: true,
    transport: "bus",
    marker: "map_marker_luxembourg",
    color: "#c9a35a",
    // Relevé sur la route de terre peinte dans `world_map_bg` (courbe lissée,
    // imprimée par assets-src/ui/carte_monde/world_map_bg.lua au build) :
    // les points ambrés tombent au centre de la route. Luxembourg-Ville est
    // posée au milieu de la route ; DLR prolonge le trait jusqu'à (637, 288).
    routeVia: [
      [256, 262], [268, 267], [286, 275], [307, 282], [330, 288], [357, 291],
      [387, 293], [419, 295], [450, 296], [480, 298], [510, 300]
    ]
  },
  {
    id: "dlr",
    name: MAP_NAME_DLR,
    ax: 637,
    ay: 288,
    stars: 3,
    info: WORLD_MAP_INFO_DLR,
    revealOnly: true,
    transport: "bus",
    marker: "map_marker_dlr",
    color: "#9aa0a6",
    // Suite du relevé de la route peinte depuis Luxembourg-Ville.
    routeVia: [[510, 300], [540, 301], [570, 300], [602, 295], [637, 288]],
    busFrom: "luxembourg"
  },
  {
    id: "audun",
    name: MAP_NAME_AUDUN,
    ax: 740,
    ay: 254,
    stars: 3,
    info: WORLD_MAP_INFO_AUDUN,
    revealOnly: true,
    transport: "bus",
    marker: "map_marker_audun",
    color: "#a8553a",
    // Le bus est une chaîne Normandie > Luxembourg > DLR > Audun > Sóller :
    // le trait part de DLR (ligne droite, pas de route peinte jusqu'ici).
    busFrom: "dlr"
  },
  {
    id: "soller",
    name: MAP_NAME_SOLLER,
    ax: 720,
    ay: 95,
    stars: 3,
    info: WORLD_MAP_INFO_SOLLER,
    revealOnly: true,
    transport: "bus",
    marker: "map_marker_soller",
    color: "#e0a94a",
    busFrom: "audun"
  },
  {
    id: "moselle",
    name: MAP_NAME_MOSELLE,
    // Ancre validée (GAME_DESIGN.md section 6) : à plus de 100 unités de Luxembourg-Ville
    // (510, 300) et de DLR (637, 288), nom sous le marqueur avant le bord bas (432).
    ax: 580,
    ay: 372,
    stars: 1,
    info: WORLD_MAP_INFO_MOSELLE,
    revealOnly: true,
    transport: "bus",
    marker: "map_marker_moselle",
    color: "#8fbf6a",
    // Trait de bus purement visuel, depuis Luxembourg-Ville : ligne droite, au
    // centre du chemin peint dans `world_map_bg` (world_map_bg.lua le contrôle).
    busFrom: "luxembourg"
  }
];

/** Rayon du marqueur placeholder, en unités monde — même gabarit que le sprite livré (32×32). */
const MARKER_R = 16;
/** Rayon de la zone de tap d'un marqueur, en pixels CSS (indépendant du zoom entier). */
const TAP_R = 46;
/** Bas du personnage posé sur un marqueur, en unités monde au-dessus de son centre (pion de jeu de société). */
const HERE_LIFT = 8;
/** Décalage centre-cadre -> pieds sur `poulpette_idle` (48×48, pieds ligne 36 : 36 - 24, voir `Sprites.ts`). */
const POULPETTE_IDLE_FEET_OFFSET = 12;
/** Même décalage sur `map_poulpette` (24×24, pieds ligne 21 : 21 - 12). */
const MAP_POULPETTE_FEET_OFFSET = 9;

/**
 * Carte du monde : « La Mer des Bulles ». Met le jeu en pause.
 *
 * Fond peint, routes et marqueurs (repli placeholder géométrique) se
 * dessinent dans l'espace du monde, au **zoom entier du jeu** (`Game.scale`,
 * voir CLAUDE.md « Zoom entier ») : 1 pixel dessiné = 1 unité, exactement la
 * taille de pixel des cartes et de Poulpette en jeu normal — rien n'est
 * étiré ni réduit. Seuls les textes (titre, noms, fiche, bouton fermer)
 * restent en pixels CSS, comme le HUD ailleurs dans le jeu (voir
 * ROADMAP.md étape 8 pour le détail complet de cette refonte).
 */
export class WorldMapPanel {
  open = false;
  /** Destination choisie par le joueur (null = aucune). */
  private selected: MapId | null = null;
  private currentMap: MapId = "guilis";
  /** Cartes accessibles (chacune se débloque avec sa propre quête). */
  unlocked: Set<MapId> = new Set(["guilis"]);
  /**
   * Destinations « revealOnly » déjà atteintes mais pas encore joignables : le
   * marqueur est visible (verrouillé, « Trop loin pour aujourd'hui… ») sans
   * pouvoir être choisi. L'Est de la Moselle l'est dès l'arrivée (étape 1) et
   * ne devient joignable qu'une fois la fin vue (`unlocked`).
   */
  revealed: Set<MapId> = new Set();

  onTravel: ((to: MapId) => void) | null = null;
  onClose: (() => void) | null = null;

  private width = 0;
  private height = 0;
  /** Zoom entier du jeu (`Game.scale`, unités monde -> pixels CSS), mémorisé pour convertir les taps. */
  private scale = 1;
  /** Décalage entier (unités monde) du fond peint, recalculé à chaque `draw`. */
  private bgOffsetX = 0;
  private bgOffsetY = 0;
  /** Cadre de la fiche de destination, mis en cache (voir UiSkinCache). */
  private readonly cardSkin = new UiSkinCache();
  /** Segment de route à deux points, réutilisé à chaque image (pas d'allocation au rendu). */
  private readonly boatSegment: [number, number][] = [
    [0, 0],
    [0, 0]
  ];

  show(currentMap: MapId): void {
    this.open = true;
    this.currentMap = currentMap;
    this.selected = null;
  }

  /** Ancre d'une destination en unités monde (repère du fond peint + décalage courant). */
  private anchorWorld(d: Destination): { x: number; y: number } {
    return { x: this.bgOffsetX + d.ax, y: this.bgOffsetY + d.ay };
  }

  /** Même ancre, convertie en pixels CSS (zoom entier) — pour les taps et les textes hors-monde. */
  private anchorScreen(d: Destination): { x: number; y: number } {
    const a = this.anchorWorld(d);
    return { x: a.x * this.scale, y: a.y * this.scale };
  }

  /**
   * Destinations à afficher, depuis n'importe quelle carte : celles "reveal
   * only" restent cachées tant qu'elles ne sont pas débloquées.
   */
  private visibleDestinations(): Destination[] {
    return DESTINATIONS.filter((d) => !d.revealOnly || this.unlocked.has(d.id) || this.revealed.has(d.id));
  }

  handleTap(x: number, y: number): void {
    if (!this.open) return;
    // Marqueur le plus proche du doigt, dans son rayon de tap (position convertie
    // en pixels CSS, `TAP_R` reste en CSS)
    let hit: Destination | null = null;
    let hitDist = TAP_R + 1;
    for (const d of this.visibleDestinations()) {
      const p = this.anchorScreen(d);
      const dist = Math.hypot(x - p.x, y - p.y);
      if (dist <= TAP_R && dist < hitDist) {
        hit = d;
        hitDist = dist;
      }
    }
    // Bouton de fermeture (médaillon centré en (width - 36, 32)). À densité de
    // repli (zoom 3/2), Port de Sóller est près du coin haut droit : son rayon de
    // tap déborde sur la zone du bouton. Dans ce recouvrement, le plus proche
    // des deux centres l'emporte, pour qu'un tap sur le marqueur ne ferme pas la carte.
    const dClose = Math.hypot(x - (this.width - 36), y - 32);
    const closeWins = !hit || dClose <= hitDist;
    if (x > this.width - 56 && y < 56 && closeWins) {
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
    if (hit) this.selected = hit.id;
  }

  /**
   * @param scale Zoom entier du jeu (`Game.scale`) : fond, routes et
   * marqueurs se dessinent dans ce repère, textes en pixels CSS.
   */
  draw(
    ctx: CanvasRenderingContext2D,
    width: number,
    height: number,
    scale: number,
    sprites?: SpriteBank
  ): void {
    if (!this.open) return;
    this.width = width;
    this.height = height;
    this.scale = scale;

    const viewW = width / scale;
    const viewH = height / scale;
    // Centré, décalage arrondi à l'unité entière — jamais de sous-pixel.
    this.bgOffsetX = Math.round((viewW - BG_W) / 2);
    this.bgOffsetY = Math.round((viewH - BG_H) / 2);

    const visible = this.visibleDestinations();

    // Espace du monde, au zoom entier du jeu.
    ctx.save();
    ctx.scale(scale, scale);
    this.drawBackground(ctx, viewW, viewH, sprites);
    this.drawRoutes(ctx, visible);
    for (const d of visible) this.drawMarkerWorld(ctx, d, sprites);
    ctx.restore();

    // Interface : pixels CSS, comme le HUD ailleurs dans le jeu.
    ctx.fillStyle = "#ffd76a";
    ctx.font = "bold 20px monospace";
    ctx.textAlign = "left";
    ctx.fillText(WORLD_MAP_TITLE, 20, 36);
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "13px monospace";
    ctx.fillText(WORLD_MAP_SUBTITLE, 20, 56);

    for (const d of visible) this.drawMarkerLabel(ctx, d);

    // Fiche de la destination sélectionnée
    if (this.selected) {
      const d = DESTINATIONS.find((x) => x.id === this.selected)!;
      const locked = !this.unlocked.has(d.id);
      const h = 78;
      const y = height - h - 8;
      // Cadre de cuir cousu (`ui_frame`, comme le Sac), sinon l'ancien cartouche
      const box = uiFitFrame(16, y, width - 32, h);
      const skinned = this.cardSkin.frame(ctx, sprites, box.w, box.h, box.x, box.y);
      if (!skinned) {
        ctx.fillStyle = "rgba(20,25,50,0.94)";
        ctx.beginPath();
        ctx.roundRect(16, y, width - 32, h, 10);
        ctx.fill();
        ctx.strokeStyle = "rgba(255,255,255,0.5)";
        ctx.lineWidth = 2;
        ctx.stroke();
      }

      ctx.textAlign = "left";
      ctx.fillStyle = "#ffd76a";
      ctx.font = "bold 16px monospace";
      ctx.fillText(d.name, 32, y + 26);
      ctx.fillStyle = "rgba(255,255,255,0.85)";
      ctx.font = "13px monospace";
      if (skinned && sprites?.image("ui_picto")) {
        // Étoiles de laiton (pleines) et grises (vides), 12×12, au pas de 13
        const k = UI_PX.k;
        const sx = toDevice(32);
        const sy = toDevice(y + 44) - ((PICTO * k) >> 1);
        uiBegin(ctx);
        for (let i = 0; i < 3; i++) uiBlit(ctx, sprites, "ui_picto", i < d.stars ? PICTO_STAR : PICTO_STAR_EMPTY, sx + i * 13 * k, sy);
        uiEnd(ctx);
      } else {
        ctx.fillText("★".repeat(d.stars) + "☆".repeat(3 - d.stars), 32, y + 48);
      }
      ctx.fillText(locked ? WORLD_MAP_TOO_FAR : d.info, 90, y + 48);
      ctx.fillStyle = "rgba(255,255,255,0.6)";
      ctx.font = "11px monospace";
      ctx.fillText(d.transport === "bus" ? WORLD_MAP_TRIP_BUS : WORLD_MAP_TRIP_BOAT, 32, y + 66);

      // Bouton d'appareillage
      if (!locked && d.id !== this.currentMap) {
        const bw = 200;
        const bh = 46;
        const bx = width - bw - 20;
        const by = height - bh - 16;
        const label = d.transport === "bus" ? WORLD_MAP_GO_BUS : WORLD_MAP_GO_BOAT;
        ctx.font = "bold 15px monospace";
        ctx.textAlign = "center";
        if (sprites?.image("ui_button")) {
          // Bouton vert à tranche (`ui_button`, 3 tranches étirées) centré sur
          // sa zone de tap ; libellé blanc cerclé de prune, comme les noms des lieux
          const k = UI_PX.k;
          const bwu = uiLen(bw);
          const devX = Math.round((bx + bw / 2) * UI_PX.dpr - (bwu * k) / 2);
          const devY = Math.round((by + bh / 2) * UI_PX.dpr - (BUTTON_H * k) / 2);
          uiBegin(ctx);
          uiSlice(ctx, sprites, "ui_button", 0, devX, devY, bwu, BUTTON_H, BUTTON_CAP, 0);
          uiEnd(ctx);
          const baseline = toCss(devY + BUTTON_TEXT_ROW * k) + 5;
          ctx.save();
          ctx.lineJoin = "round";
          ctx.lineWidth = 3;
          ctx.strokeStyle = "#2a1c24";
          ctx.strokeText(label, bx + bw / 2, baseline);
          ctx.restore();
          ctx.fillStyle = "#ffffff";
          ctx.fillText(label, bx + bw / 2, baseline);
        } else {
          ctx.fillStyle = "rgba(90,168,78,0.9)";
          ctx.beginPath();
          ctx.roundRect(bx, by, bw, bh, 10);
          ctx.fill();
          ctx.strokeStyle = "#ffffff";
          ctx.lineWidth = 2;
          ctx.stroke();
          ctx.fillStyle = "#ffffff";
          ctx.fillText(label, bx + bw / 2, by + 29);
        }
      }
    }

    // Bouton de fermeture : médaillon crème à croix de cuir (`ui_close_button`)
    // centré sur l'ancien carré (zone de tap inchangée), sinon l'ancien carré
    if (uiSpriteCentered(ctx, sprites, "ui_close_button", 0, width - 36, 32)) return;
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

  /**
   * Fond de carte peint (`world_map_bg`), à 1:1, centré, décalage entier —
   * hors de l'image : couleur du bord de mer `#172f6e` (jamais le damier).
   * Repli sans sprite : damier léger, seulement dans le cadre du fond.
   */
  private drawBackground(
    ctx: CanvasRenderingContext2D,
    viewW: number,
    viewH: number,
    sprites?: SpriteBank
  ): void {
    ctx.fillStyle = "#172f6e";
    ctx.fillRect(0, 0, viewW, viewH);

    const cx = this.bgOffsetX + BG_W / 2;
    const cy = this.bgOffsetY + BG_H / 2;
    if (sprites?.draw(ctx, "world_map_bg", 0, cx, cy)) return;

    ctx.save();
    ctx.beginPath();
    ctx.rect(this.bgOffsetX, this.bgOffsetY, BG_W, BG_H);
    ctx.clip();
    ctx.fillStyle = "#14406e";
    for (let y = 0; y < BG_H; y += 48) {
      for (let x = 0; x < BG_W; x += 48) ctx.fillRect(this.bgOffsetX + x, this.bgOffsetY + y, 24, 24);
    }
    ctx.restore();
  }

  /**
   * Traits de route, pixelisés (`fillRect` 1×1 en unités, jamais de `stroke`
   * anti-aliasé sur du pixel art) : Le Bato (tirets blancs, 3 unités pleines
   * / 3 vides) part de l'île des Guilis vers chaque destination "boat", en
   * ligne droite sur la mer ; le bus (points ambrés d'1 unité tous les 3)
   * part de Normandie (chaîne de bus purement visuelle : `busFrom` donne le maillon
   * précédent, Luxembourg-Ville pour DLR, DLR pour Audun-le-Tiche…) et suit la
   * route de terre peinte (`routeVia`) plutôt qu'une ligne droite à travers champs. Les deux modes se distinguent par
   * la couleur et le rythme, pas l'épaisseur (une unité pour les deux).
   */
  private drawRoutes(ctx: CanvasRenderingContext2D, visible: Destination[]): void {
    const hub = this.findDestination(visible, "guilis");
    if (hub) {
      for (const d of visible) {
        if (d.transport !== "boat" || d.id === hub.id) continue;
        // Deux points réutilisés d'une image à l'autre : pas d'allocation dans la boucle de rendu
        const seg = this.boatSegment;
        seg[0][0] = hub.ax;
        seg[0][1] = hub.ay;
        seg[1][0] = d.ax;
        seg[1][1] = d.ay;
        this.drawPixelDashes(ctx, seg, "#f2fbff", 3, 6);
      }
    }

    for (const d of visible) {
      if (d.transport !== "bus") continue;
      // Le trait n'est tracé que si son point de départ est lui aussi visible
      const busHub = this.findDestination(visible, d.busFrom ?? "normandie");
      if (!busHub) continue;
      let points: ReadonlyArray<readonly [number, number]>;
      if (d.routeVia) {
        points = d.routeVia;
      } else {
        // Ligne droite depuis le point de départ du bus de cette destination
        const seg = this.boatSegment;
        seg[0][0] = busHub.ax;
        seg[0][1] = busHub.ay;
        seg[1][0] = d.ax;
        seg[1][1] = d.ay;
        points = seg;
      }
      this.drawPixelDashes(ctx, points, "#efc321", 1, 3);
    }
  }

  /** Destination `id` parmi `visible`, sans fermeture ni allocation (appelé à chaque image). */
  private findDestination(visible: Destination[], id: MapId): Destination | undefined {
    for (let i = 0; i < visible.length; i++) if (visible[i].id === id) return visible[i];
    return undefined;
  }

  /**
   * Polyligne `points` (coordonnées du fond peint, décalées ici de
   * `bgOffsetX/Y`), tracée unité par unité, pointillés opaques (`dashOn`
   * unités pleines sur `dashPeriod`).
   */
  private drawPixelDashes(
    ctx: CanvasRenderingContext2D,
    points: ReadonlyArray<readonly [number, number]>,
    color: string,
    dashOn: number,
    dashPeriod: number
  ): void {
    ctx.fillStyle = color;
    const ox = this.bgOffsetX;
    const oy = this.bgOffsetY;
    let cursor = 0;
    for (let i = 0; i < points.length - 1; i++) {
      const ax = ox + points[i][0];
      const ay = oy + points[i][1];
      const bx = ox + points[i + 1][0];
      const by = oy + points[i + 1][1];
      const steps = Math.max(1, Math.round(Math.hypot(bx - ax, by - ay)));
      for (let s = 0; s <= steps; s++) {
        if (cursor % dashPeriod < dashOn) {
          const t = s / steps;
          ctx.fillRect(Math.round(ax + (bx - ax) * t), Math.round(ay + (by - ay) * t), 1, 1);
        }
        cursor++;
      }
    }
  }

  /**
   * Marqueur (sprite 3 frames — normal/sélectionné/verrouillé — ou pastille
   * placeholder géométrique) et Poulpette au-dessus de la destination
   * courante, en unités monde.
   */
  private drawMarkerWorld(ctx: CanvasRenderingContext2D, d: Destination, sprites?: SpriteBank): void {
    const p = this.anchorWorld(d);
    const locked = !this.unlocked.has(d.id);
    const selected = this.selected === d.id;

    const frame = locked ? 2 : selected ? 1 : 0;
    if (!sprites?.draw(ctx, d.marker, frame, p.x, p.y)) {
      // Repli placeholder : île = pastille ronde (terre vue de haut), ville =
      // pastille arrondie carrée (pâté de maisons) — anneau doré + 🔒
      // uniquement en l'absence de sprite (voir ROADMAP.md étape 8, point 4).
      ctx.fillStyle = locked ? "#5a6470" : d.color;
      ctx.beginPath();
      if (d.transport === "bus") {
        ctx.roundRect(p.x - MARKER_R, p.y - MARKER_R, MARKER_R * 2, MARKER_R * 2, 5);
      } else {
        ctx.arc(p.x, p.y, MARKER_R, 0, Math.PI * 2);
      }
      ctx.fill();
      if (selected) {
        ctx.strokeStyle = "#ffd76a";
        ctx.lineWidth = 1;
        ctx.beginPath();
        ctx.arc(p.x, p.y, MARKER_R + 3, 0, Math.PI * 2);
        ctx.stroke();
      }
      if (locked) {
        ctx.fillStyle = "#ffffff";
        ctx.font = "bold 11px monospace";
        ctx.textAlign = "center";
        ctx.fillText("🔒", p.x, p.y + 4);
      }
    }

    if (d.id === this.currentMap) this.drawHereMarker(ctx, p, sprites);
  }

  /**
   * Poulpette elle-même, posée au-dessus de la destination où elle se
   * trouve actuellement — pieds à `HERE_LIFT` unités au-dessus du centre du
   * marqueur, comme un pion de jeu de société. `map_poulpette` (24×24,
   * dédié) une fois livré, sinon `poulpette_idle` **à 1:1** (jamais réduit :
   * réduire un dessin validé en fait sauter des pixels, voir ROADMAP.md
   * étape 8), sinon une pastille blanche + 🐙.
   */
  private drawHereMarker(
    ctx: CanvasRenderingContext2D,
    p: { x: number; y: number },
    sprites?: SpriteBank
  ): void {
    // Respiration au rythme de `poulpette_idle` (4 images/s). Le jeu est en
    // pause sous le panneau : horloge murale, sans allocation.
    const breath = frameAt(performance.now() / 1000, 4, 4);
    if (sprites?.draw(ctx, "map_poulpette", breath, p.x, p.y - HERE_LIFT - MAP_POULPETTE_FEET_OFFSET)) return;
    if (sprites?.draw(ctx, "poulpette_idle", 0, p.x, p.y - HERE_LIFT - POULPETTE_IDLE_FEET_OFFSET)) return;

    const r = 9;
    const cy = p.y - HERE_LIFT - r;
    ctx.fillStyle = "#ffffff";
    ctx.beginPath();
    ctx.arc(p.x, cy, r, 0, Math.PI * 2);
    ctx.fill();
    ctx.font = `${Math.round(r * 1.6)}px monospace`;
    ctx.textAlign = "center";
    ctx.fillText("🐙", p.x, cy + r * 0.6);
  }

  /** Nom de la destination, en pixels CSS : contour sombre pour rester lisible sur le fond peint. */
  private drawMarkerLabel(ctx: CanvasRenderingContext2D, d: Destination): void {
    const p = this.anchorScreen(d);
    let x = p.x;
    let y = p.y + MARKER_R * this.scale + 16;
    ctx.font = "12px monospace";
    ctx.textAlign = "center";
    // Écran trop court (le fond de 432 unités est rogné) : un marqueur très bas (l'Est
    // de la Moselle, y = 372) perdrait son nom sous le bord de l'écran. Le nom passe
    // alors à droite du marqueur, centré sur lui, au lieu d'être coupé.
    if (y > this.height - 6) {
      x = p.x + MARKER_R * this.scale + 8;
      y = p.y + 4;
      ctx.textAlign = "left";
    }
    ctx.save();
    ctx.lineJoin = "round";
    ctx.lineWidth = 3;
    ctx.strokeStyle = "#2a1c24";
    ctx.strokeText(d.name, x, y);
    ctx.restore();
    ctx.fillStyle = "#ffffff";
    ctx.fillText(d.name, x, y);
  }
}
