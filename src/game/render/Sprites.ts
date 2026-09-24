/**
 * Banc de sprites : charge les planches livrées dans `public/assets/` et les
 * dessine, avec repli automatique sur les formes placeholder.
 *
 * Principe : le moteur ne charge **que** les fichiers déclarés dans
 * `public/assets/assets.json` (le registre de provenance rempli par la session
 * qui produit les assets). Tant qu'il est vide, aucune requête n'est émise et
 * le jeu tourne exactement comme en Alpha. Chaque livraison s'affiche donc sans
 * la moindre modification de code.
 *
 * Hors ligne : `assets.json` et les PNG sont servis depuis l'origine et
 * précachés par le service worker — aucun appel à un service externe.
 */

export interface SpriteDef {
  /** Nom du fichier dans `public/assets/`, identique à `assets-manifest.json`. */
  file: string;
  frames: number;
  frameWidth: number;
  frameHeight: number;
}

/**
 * Ce que le moteur sait dessiner. Les noms de fichiers doivent correspondre à
 * `assets-manifest.json` — c'est la liste de courses qui fait foi.
 */
const S = (file: string, frames = 1, w = 32, h = 32): SpriteDef => ({
  file,
  frames,
  frameWidth: w,
  frameHeight: h
});

export const SPRITES = {
  // Poulpette : cadres de 48 px, plus grands que son cercle de collision
  // (rayon 14) ; ses tentacules posent en bas du cercle (ligne 38 du cadre).
  poulpette_walk_down: S("poulpette_walk_down.png", 4, 48, 48),
  poulpette_walk_up: S("poulpette_walk_up.png", 4, 48, 48),
  poulpette_walk_side: S("poulpette_walk_side.png", 4, 48, 48),
  poulpette_idle: S("poulpette_idle.png", 4, 48, 48),
  poulpette_attack: S("poulpette_attack.png", 4, 48, 48), // vers le bas
  poulpette_attack_up: S("poulpette_attack_up.png", 4, 48, 48),
  poulpette_attack_side: S("poulpette_attack_side.png", 4, 48, 48), // vers la droite
  poulpette_dash: S("poulpette_dash.png", 4, 48, 48),
  // Monstres
  // Monstres : 4 frames de trot (vue de face, miroir selon la direction)
  // Cadres plus grands que les personnages : leurs pieds tombent au bas de
  // leur cercle de collision (voir PLANCHES_UNIQUES dans gen_perso.py).
  monster_chat: S("monster_chat.png", 4, 48, 48),
  monster_crabe: S("monster_crabe.png", 4, 48, 48),
  fx_bubble: S("fx_bubble.png"),
  // PNJ : 4 frames d'attente (la Grosse Marmotte respire, la chouette chante)
  npc_marmotte: S("npc_marmotte.png", 4, 80, 80),
  npc_chouette: S("npc_chouette.png", 4, 64, 64),
  // Tuiles
  // Cartes peintes : une image de fond par île, alignée sur sa grille de
  // tuiles (1 pixel de carte = 1 unité monde). La grille garde les collisions.
  map_guilis: S("map_guilis.png", 1, 1280, 768),
  map_dodo: S("map_dodo.png", 1, 1152, 832),
  map_maison: S("map_maison.png", 1, 448, 288), // pièce du niveau 1 (14×9)

  tile_grass: S("tile_grass.png"),
  tile_flower: S("tile_flower.png"),
  tile_sand: S("tile_sand.png"),
  tile_water: S("tile_water.png"),
  tile_rock: S("tile_rock.png"),
  tile_pontoon: S("tile_pontoon.png"),
  tile_shallow: S("tile_shallow.png"),
  tile_reef: S("tile_reef.png"),
  tile_moss: S("tile_moss.png"),
  tile_floor: S("tile_floor.png"),
  tile_wall: S("tile_wall.png"),
  tile_rug: S("tile_rug.png"),
  // Décor
  prop_bed: S("prop_bed.png"),
  prop_workbench: S("prop_workbench.png"),
  prop_boat: S("prop_boat.png"),
  prop_house: S("prop_house.png"),
  prop_door: S("prop_door.png"),
  node_huitre: S("node_huitre.png"),
  node_cassonade: S("node_cassonade.png"),
  // Objets
  item_coquillage: S("item_coquillage.png"),
  item_beignet: S("item_beignet.png"),
  item_cassonade: S("item_cassonade.png"),
  // Interface
  ui_heart: S("ui_heart.png", 2, 16, 16)
} as const;

export type SpriteId = keyof typeof SPRITES;

/** Index de frame pour une animation en boucle. */
export function frameAt(elapsed: number, frames: number, fps = 8): number {
  if (frames <= 1) return 0;
  return Math.floor(elapsed * fps) % frames;
}

/** Index de frame pour une animation jouée une fois (attaque, dash). */
export function frameOnce(progress: number, frames: number): number {
  return Math.min(frames - 1, Math.max(0, Math.floor(progress * frames)));
}

interface LoadedSheet {
  def: SpriteDef;
  image: HTMLImageElement;
  ready: boolean;
}

export class SpriteBank {
  private sheets = new Map<SpriteId, LoadedSheet>();
  /** Vrai dès qu'au moins une planche est utilisable. */
  private anyReady = false;
  /** Fichiers présents dans le registre : partagé avec le banc de pantins. */
  readonly delivered = new Set<string>();

  /**
   * Lit le registre de provenance et précharge les planches qui y figurent.
   * Ne rejette jamais : sans assets, le jeu reste en mode placeholder.
   */
  async load(): Promise<void> {
    let delivered: string[];
    try {
      const res = await fetch("assets/assets.json", { cache: "no-cache" });
      if (!res.ok) return;
      const registry = (await res.json()) as { assets?: Record<string, unknown> };
      delivered = Object.keys(registry.assets ?? {});
    } catch {
      return; // registre absent ou illisible : mode placeholder
    }
    for (const file of delivered) this.delivered.add(file);
    if (delivered.length === 0) return;

    const byFile = new Map<string, SpriteId>();
    for (const id of Object.keys(SPRITES) as SpriteId[]) {
      byFile.set(SPRITES[id].file, id);
    }

    await Promise.all(
      delivered.map((file) => {
        const id = byFile.get(file);
        if (!id) return Promise.resolve(); // livré mais inconnu du moteur
        return this.loadOne(id);
      })
    );
  }

  private loadOne(id: SpriteId): Promise<void> {
    return new Promise((resolve) => {
      const def = SPRITES[id];
      const image = new Image();
      const sheet: LoadedSheet = { def, image, ready: false };
      image.onload = () => {
        // Une planche aux mauvaises dimensions serait dessinée de travers :
        // mieux vaut garder le placeholder (assets:check le signalera).
        if (image.width === def.frames * def.frameWidth && image.height === def.frameHeight) {
          sheet.ready = true;
          this.anyReady = true;
        }
        resolve();
      };
      image.onerror = () => resolve();
      image.src = `assets/${def.file}`;
      this.sheets.set(id, sheet);
    });
  }

  /** Une planche est-elle disponible ? */
  has(id: SpriteId): boolean {
    return this.sheets.get(id)?.ready === true;
  }

  get loaded(): boolean {
    return this.anyReady;
  }

  /**
   * Dessine une frame centrée sur (cx, cy) en unités monde.
   * Renvoie false si la planche n'est pas disponible : l'appelant dessine
   * alors son placeholder.
   */
  draw(
    ctx: CanvasRenderingContext2D,
    id: SpriteId,
    frame: number,
    cx: number,
    cy: number,
    flipX = false
  ): boolean {
    const sheet = this.sheets.get(id);
    if (!sheet?.ready) return false;
    const { frameWidth: w, frameHeight: h, frames } = sheet.def;
    const sx = (((frame % frames) + frames) % frames) * w;
    const dx = Math.round(cx - w / 2);
    const dy = Math.round(cy - h / 2);
    if (flipX) {
      ctx.save();
      ctx.translate(dx + w, dy);
      ctx.scale(-1, 1);
      ctx.drawImage(sheet.image, sx, 0, w, h, 0, 0, w, h);
      ctx.restore();
    } else {
      ctx.drawImage(sheet.image, sx, 0, w, h, dx, dy, w, h);
    }
    return true;
  }

  /**
   * Dessine la partie visible d'une carte peinte étirée sur `worldW` x `worldH`.
   * Seul le rectangle vu par la caméra est échantillonné : sur mobile, faire
   * redimensionner l'image entière à chaque image coûterait pour rien.
   */
  drawBackground(
    ctx: CanvasRenderingContext2D,
    id: SpriteId,
    worldW: number,
    worldH: number,
    viewX: number,
    viewY: number,
    viewW: number,
    viewH: number
  ): boolean {
    const sheet = this.sheets.get(id);
    if (!sheet?.ready) return false;
    // Une carte peinte est faite pour une grille précise (1 pixel = 1 unité
    // monde) : une pièce agrandie par la maison serait dessinée de travers.
    if (sheet.def.frameWidth !== worldW || sheet.def.frameHeight !== worldH) return false;
    const kx = sheet.def.frameWidth / worldW;
    const ky = sheet.def.frameHeight / worldH;
    const x0 = Math.max(0, Math.floor(viewX * kx));
    const y0 = Math.max(0, Math.floor(viewY * ky));
    const x1 = Math.min(sheet.def.frameWidth, Math.ceil((viewX + viewW) * kx) + 1);
    const y1 = Math.min(sheet.def.frameHeight, Math.ceil((viewY + viewH) * ky) + 1);
    if (x1 <= x0 || y1 <= y0) return true;
    ctx.drawImage(sheet.image, x0, y0, x1 - x0, y1 - y0, x0 / kx, y0 / ky, (x1 - x0) / kx, (y1 - y0) / ky);
    return true;
  }

  /**
   * Dessine une tuile alignée sur la grille (coin haut-gauche).
   *
   * `variant` retourne la tuile horizontalement et/ou verticalement selon sa
   * position : une texture de sol répétée telle quelle sur toute la carte laisse
   * lire son motif en bandes, alors que quatre orientations tirées de la même
   * image suffisent à le casser — sans coûter un octet de plus.
   */
  drawTile(
    ctx: CanvasRenderingContext2D,
    id: SpriteId,
    x: number,
    y: number,
    size: number,
    variant = 0
  ): boolean {
    const sheet = this.sheets.get(id);
    if (!sheet?.ready) return false;
    const { frameWidth: w, frameHeight: h } = sheet.def;
    // +1 px comme les rectangles placeholder, pour ne pas laisser de liseré
    const d = size + 1;
    if (variant === 0) {
      ctx.drawImage(sheet.image, 0, 0, w, h, x, y, d, d);
      return true;
    }
    const flipX = (variant & 1) !== 0;
    const flipY = (variant & 2) !== 0;
    ctx.save();
    ctx.translate(flipX ? x + d : x, flipY ? y + d : y);
    ctx.scale(flipX ? -1 : 1, flipY ? -1 : 1);
    ctx.drawImage(sheet.image, 0, 0, w, h, 0, 0, d, d);
    ctx.restore();
    return true;
  }
}
