/**
 * Avant-plan 2.5D : le haut des arbres et des toits recouvre Poulpette, les
 * PNJ et les monstres quand ils passent derrière.
 *
 * Données (une paire de fichiers par carte extérieure peinte `X`, dans
 * `public/assets/`) :
 *   - `map_X_avant.png`  : atlas, transparence binaire, pièces en étagères ;
 *   - `map_X_avant.json` : `{"map":"X","width":W,"height":H,
 *     "pieces":[[sx,sy,w,h,dx,dy,yb],...]}` où (sx,sy,w,h) est la sous-région
 *     de l'atlas, (dx,dy) sa position dans le MONDE (1 px = 1 unité, comme le
 *     fond peint) et yb le bas de l'emprise sur la grille. Pièces triées par
 *     yb croissant.
 *
 * Règle de rendu : les pièces visibles sont dessinées APRÈS les entités,
 * statiquement (aucun tri en Y). Les données sont découpées à `yb - 32` : un
 * joueur devant l'objet n'est jamais recouvert. `yb` est gardé en mémoire
 * pour un tri en Y futur.
 *
 * Repli : fichier non déclaré dans `assets.json`, absent, illisible, ou pièce
 * hors de l'atlas = pas d'avant-plan, rendu strictement inchangé. Aucune
 * requête n'est faite pour une carte dont l'atlas n'est pas déclaré.
 *
 * Mémoire : un seul atlas est gardé à la fois (celui de la carte courante),
 * chargé au premier rendu de la carte et lâché quand on la quitte.
 */

/**
 * Clé de tri en Y d'une entité : ordonnée de ses pieds ramenée à celle d'une
 * entité de 48 px (y + max(0, drawHeight/2 - 24)). Une entité de 48 px ou
 * moins garde y (la découpe yb - 32 des données y est calée) ; un PNJ de 96 px
 * est classé 24 unités plus bas, car ses pieds le sont. Une pièce (yb) ne
 * recouvre que les entités de clé < yb.
 */
export function footKey(y: number, drawHeight: number): number {
  return drawHeight > 48 ? y + drawHeight / 2 - 24 : y;
}

/** Nombre d'entiers par pièce dans le tableau à plat. */
const STRIDE = 7;
const SX = 0;
const SY = 1;
const SW = 2;
const SH = 3;
const DX = 4;
const DY = 5;
/** Bas de l'emprise : clé de tri en Y des pièces. */
const YB = 6;

interface AvantFile {
  map?: unknown;
  pieces?: unknown;
}

export class AvantPlan {
  private mapId = "";
  /** Image décodée de la carte courante (null tant que non prête). */
  private image: HTMLImageElement | null = null;
  /** Pièces à plat [sx,sy,w,h,dx,dy,yb]*n, allouées une fois au chargement. */
  private data: Int32Array | null = null;
  private count = 0;
  /** Jeton : une réponse tardive d'une carte quittée est ignorée. */
  private token = 0;
  /** Noms de fichiers de la carte courante ; waiting : pas encore demandé. */
  private pngName = "";
  private jsonName = "";
  private waiting = false;

  /** Nombre de pièces prêtes pour la carte courante (tests, debug). */
  get pieces(): number {
    return this.image && this.data ? this.count : 0;
  }

  /**
   * À appeler à chaque image. `painted` : le fond peint de la carte a été
   * dessiné à cette image (sinon rien n'est dessiné). `delivered` : registre
   * des fichiers livrés (`SpriteBank.delivered`). Renvoie vrai si des pièces
   * ont été dessinées.
   */
  draw(
    ctx: CanvasRenderingContext2D,
    mapId: string,
    painted: boolean,
    delivered: ReadonlySet<string>,
    worldW: number,
    worldH: number,
    viewX: number,
    viewY: number,
    viewW: number,
    viewH: number
  ): boolean {
    if (mapId !== this.mapId) this.switchTo(mapId);
    // Le registre des assets arrive après le premier rendu : on attend qu'il
    // déclare l'atlas (un Set.has par image, sans allocation).
    if (this.waiting && delivered.has(this.pngName)) {
      this.waiting = false;
      void this.load(mapId, this.pngName, this.jsonName, this.token, worldW, worldH);
    }
    if (!painted || !this.image || !this.data) return false;

    const d = this.data;
    const n = this.count * STRIDE;
    const right = viewX + viewW;
    const bottom = viewY + viewH;
    const img = this.image;
    let any = false;
    for (let i = 0; i < n; i += STRIDE) {
      const dx = d[i + DX];
      const dy = d[i + DY];
      const w = d[i + SW];
      const h = d[i + SH];
      if (dx >= right || dy >= bottom || dx + w <= viewX || dy + h <= viewY) continue;
      // Coordonnées monde entières, 1:1 avec le fond : même échantillonnage
      ctx.drawImage(img, d[i + SX], d[i + SY], w, h, dx, dy, w, h);
      any = true;
    }
    return any;
  }

  /** Change de carte : lâche l'atlas précédent et lance le chargement du nouveau. */
  private switchTo(mapId: string): void {
    this.mapId = mapId;
    this.image = null;
    this.data = null;
    this.count = 0;
    this.token++;
    this.pngName = `map_${mapId}_avant.png`;
    this.jsonName = `map_${mapId}_avant.json`;
    this.waiting = true;
  }

  private async load(
    mapId: string,
    png: string,
    json: string,
    token: number,
    worldW: number,
    worldH: number
  ): Promise<void> {
    try {
      const res = await fetch(`assets/${json}`);
      if (!res.ok || token !== this.token) return;
      const file = (await res.json()) as AvantFile;
      if (file.map !== mapId || !Array.isArray(file.pieces)) return;

      const image = await new Promise<HTMLImageElement | null>((resolve) => {
        const img = new Image();
        img.onload = () => resolve(img);
        img.onerror = () => resolve(null);
        img.src = `assets/${png}`;
      });
      if (!image || token !== this.token) return;

      // Ne garde que les pièces valides : entiers, dans l'atlas, dans le monde
      const raw = file.pieces as unknown[];
      const out = new Int32Array(raw.length * STRIDE);
      let k = 0;
      for (const p of raw) {
        if (!Array.isArray(p) || p.length < STRIDE) continue;
        const [sx, sy, w, h, dx, dy, yb] = p as number[];
        if (![sx, sy, w, h, dx, dy, yb].every((v) => Number.isInteger(v))) continue;
        if (w <= 0 || h <= 0 || sx < 0 || sy < 0) continue;
        if (sx + w > image.width || sy + h > image.height) continue;
        if (dx + w <= 0 || dy + h <= 0 || dx >= worldW || dy >= worldH) continue;
        const o = k * STRIDE;
        out[o + SX] = sx;
        out[o + SY] = sy;
        out[o + SW] = w;
        out[o + SH] = h;
        out[o + DX] = dx;
        out[o + DY] = dy;
        out[o + YB] = yb;
        k++;
      }
      if (k === 0) return;
      this.data = out;
      this.count = k;
      this.image = image;
    } catch {
      // Réseau coupé, JSON illisible : pas d'avant-plan
    }
  }
}
