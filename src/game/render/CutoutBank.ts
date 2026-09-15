/**
 * Banc de pantins : charge les pièces découpées déclarées dans
 * `public/assets/assets.json` et les anime via `Cutout.ts`.
 *
 * Même contrat que `SpriteBank` : seuls les fichiers présents dans le registre
 * sont chargés. Un pantin n'est jouable que si **toutes** ses pièces sont
 * livrées — sinon il reste indisponible et l'entité garde son placeholder
 * (une marionnette à qui il manque un bras serait pire que pas de marionnette).
 */

import {
  applyAnimation,
  CutoutRig,
  CutoutPose,
  drawPose,
  type CutoutRigDef,
  type CutoutView
} from "./Cutout";

export type CutoutRigId = "poulpette";

interface LoadedRig {
  rig: CutoutRig;
  images: Map<string, CanvasImageSource>;
  /** Vrai quand toutes les pièces du rig sont chargées. */
  ready: boolean;
}

export class CutoutBank {
  private rigs = new Map<CutoutRigId, LoadedRig>();

  /**
   * Enregistre les définitions puis charge les pièces effectivement livrées.
   * Ne rejette jamais : sans registre, aucun pantin n'est disponible.
   */
  async load(defs: Readonly<Record<CutoutRigId, CutoutRigDef>>, delivered: ReadonlySet<string>): Promise<void> {
    if (delivered.size === 0) return;
    const jobs: Promise<void>[] = [];
    for (const id of Object.keys(defs) as CutoutRigId[]) {
      const rig = new CutoutRig(defs[id]);
      const files = rig.files();
      if (files.length === 0 || !files.every((f) => delivered.has(f))) continue;
      const entry: LoadedRig = { rig, images: new Map(), ready: false };
      this.rigs.set(id, entry);
      jobs.push(
        Promise.all(files.map((file) => loadImage(file, entry.images))).then(() => {
          entry.ready = entry.images.size === files.length;
        })
      );
    }
    await Promise.all(jobs);
  }

  has(id: CutoutRigId): boolean {
    return this.rigs.get(id)?.ready === true;
  }

  /** Tampon de pose d'une entité, alloué une seule fois hors boucle. */
  createPose(id: CutoutRigId): CutoutPose | null {
    const entry = this.rigs.get(id);
    return entry ? entry.rig.createPose() : null;
  }

  /**
   * Anime et dessine le pantin centré sur (cx, cy).
   * Renvoie false si le pantin n'est pas disponible : l'appelant se replie sur
   * sa planche de sprites ou son placeholder.
   */
  draw(
    ctx: CanvasRenderingContext2D,
    id: CutoutRigId,
    pose: CutoutPose | null,
    animation: string,
    time: number,
    cx: number,
    cy: number,
    view: CutoutView,
    flipX = false
  ): boolean {
    const entry = this.rigs.get(id);
    if (!entry?.ready || !pose) return false;
    applyAnimation(entry.rig, pose, animation, time);
    drawPose(ctx, entry.rig, pose, entry.images, cx, cy, view, flipX);
    return true;
  }
}

function loadImage(file: string, into: Map<string, CanvasImageSource>): Promise<void> {
  return new Promise((resolve) => {
    const image = new Image();
    image.onload = () => {
      into.set(file, image);
      resolve();
    };
    image.onerror = () => resolve();
    image.src = `assets/${file}`;
  });
}
