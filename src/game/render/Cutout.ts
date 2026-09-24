/**
 * Runtime de pantin 2D (« papier découpé »).
 *
 * Un personnage est une marionnette articulée : des pièces d'image découpées
 * (tête, corps, tentacules) accrochées à un arbre d'os. Une seule image source
 * par pièce suffit, les animations ne font que pivoter les os — c'est
 * l'esthétique stop-motion du style retenu, et ça évite de générer une planche
 * par direction.
 *
 * Contraintes respectées :
 * - aucune allocation pendant le rendu (matrices et poses pré-allouées) ;
 * - repli complet : sans pièces livrées, `CutoutBank.draw()` renvoie false et
 *   l'appelant garde son placeholder géométrique.
 */

/** Une vue du pantin. `side` est dessinée en miroir pour la gauche. */
export type CutoutView = "down" | "up" | "side";

export interface CutoutBoneDef {
  name: string;
  /** Os parent, ou null pour la racine. Un parent doit précéder son enfant. */
  parent: string | null;
  /** Position du pivot de l'os dans le repère du parent (unités monde). */
  x: number;
  y: number;
  /** Angle au repos (radians). */
  rotation?: number;
}

export interface CutoutPieceDef {
  /** Os porteur. */
  bone: string;
  /** Fichier PNG dans `public/assets/`. */
  file: string;
  /** Taille de dessin (unités monde). */
  width: number;
  height: number;
  /**
   * Pivot dans l'image, en fraction de sa taille (0,0 = coin haut-gauche).
   * C'est le point qui reste collé à l'os quand il tourne.
   */
  pivotX: number;
  pivotY: number;
  /** Décalage du pivot par rapport à l'os (unités monde). */
  offsetX?: number;
  offsetY?: number;
  /** Ordre de dessin, croissant. */
  z: number;
  /** Vues où la pièce est visible. Absent = toutes. */
  views?: CutoutView[];
}

/** Valeurs d'un os sur une keyframe. Tout est optionnel : absent = repos. */
export interface CutoutPoseDef {
  bone: string;
  /** Rotation additionnelle (radians). */
  rotation?: number;
  x?: number;
  y?: number;
  scaleX?: number;
  scaleY?: number;
}

export interface CutoutKeyframeDef {
  /** Instant de la keyframe (s), croissant. La première doit être à 0. */
  time: number;
  poses: CutoutPoseDef[];
}

export interface CutoutAnimationDef {
  /** Durée totale (s). Doit être >= au temps de la dernière keyframe. */
  duration: number;
  loop: boolean;
  keyframes: CutoutKeyframeDef[];
}

export interface CutoutRigDef {
  name: string;
  bones: CutoutBoneDef[];
  pieces: CutoutPieceDef[];
  animations: Record<string, CutoutAnimationDef>;
}

// --------------------------------------------------------------- compilation

interface CompiledBone {
  parent: number;
  x: number;
  y: number;
  rotation: number;
}

/** Piste d'un os pour une animation : valeurs par keyframe, à plat. */
interface CompiledTrack {
  bone: number;
  /** 5 canaux par keyframe : rotation, x, y, scaleX, scaleY. */
  values: Float32Array;
}

interface CompiledAnimation {
  duration: number;
  loop: boolean;
  times: Float32Array;
  tracks: CompiledTrack[];
}

interface CompiledPiece {
  bone: number;
  file: string;
  width: number;
  height: number;
  /** Décalage du coin haut-gauche par rapport au pivot (unités monde). */
  drawX: number;
  drawY: number;
  z: number;
  /** Masque de vues : bit 0 down, 1 up, 2 side. */
  viewMask: number;
}

const VIEW_BIT: Record<CutoutView, number> = { down: 1, up: 2, side: 4 };
const CHANNELS = 5;

/**
 * Rig prêt à animer : index d'os résolus, pistes à plat, pièces triées par z.
 * Toute l'allocation a lieu ici, une fois, au chargement.
 */
export class CutoutRig {
  readonly name: string;
  readonly bones: CompiledBone[] = [];
  readonly pieces: CompiledPiece[] = [];
  readonly animations = new Map<string, CompiledAnimation>();
  private readonly boneIndex = new Map<string, number>();

  constructor(def: CutoutRigDef) {
    this.name = def.name;
    for (const bone of def.bones) {
      const parent = bone.parent === null ? -1 : (this.boneIndex.get(bone.parent) ?? -1);
      this.boneIndex.set(bone.name, this.bones.length);
      this.bones.push({ parent, x: bone.x, y: bone.y, rotation: bone.rotation ?? 0 });
    }

    for (const piece of def.pieces) {
      const bone = this.boneIndex.get(piece.bone);
      if (bone === undefined) continue;
      let mask = 0;
      if (piece.views) {
        for (const view of piece.views) mask |= VIEW_BIT[view];
      } else {
        mask = VIEW_BIT.down | VIEW_BIT.up | VIEW_BIT.side;
      }
      this.pieces.push({
        bone,
        file: piece.file,
        width: piece.width,
        height: piece.height,
        drawX: (piece.offsetX ?? 0) - piece.pivotX * piece.width,
        drawY: (piece.offsetY ?? 0) - piece.pivotY * piece.height,
        z: piece.z,
        viewMask: mask
      });
    }
    this.pieces.sort((a, b) => a.z - b.z);

    for (const key of Object.keys(def.animations)) {
      this.animations.set(key, this.compileAnimation(def.animations[key]));
    }
  }

  /** Liste dédupliquée des fichiers à charger. */
  files(): string[] {
    const out: string[] = [];
    for (const piece of this.pieces) {
      if (!out.includes(piece.file)) out.push(piece.file);
    }
    return out;
  }

  private compileAnimation(def: CutoutAnimationDef): CompiledAnimation {
    const frames = def.keyframes.length;
    const times = new Float32Array(frames);
    for (let i = 0; i < frames; i++) times[i] = def.keyframes[i].time;

    // Une piste par os touché, remplie de sa valeur de repos partout où la
    // keyframe ne dit rien : l'interpolation devient un simple lerp linéaire.
    const tracks = new Map<number, CompiledTrack>();
    for (const frame of def.keyframes) {
      for (const pose of frame.poses) {
        const bone = this.boneIndex.get(pose.bone);
        if (bone === undefined || tracks.has(bone)) continue;
        const values = new Float32Array(frames * CHANNELS);
        for (let i = 0; i < frames; i++) {
          values[i * CHANNELS + 3] = 1;
          values[i * CHANNELS + 4] = 1;
        }
        tracks.set(bone, { bone, values });
      }
    }
    for (let i = 0; i < frames; i++) {
      for (const pose of def.keyframes[i].poses) {
        const bone = this.boneIndex.get(pose.bone);
        if (bone === undefined) continue;
        const track = tracks.get(bone);
        if (!track) continue;
        const base = i * CHANNELS;
        track.values[base] = pose.rotation ?? 0;
        track.values[base + 1] = pose.x ?? 0;
        track.values[base + 2] = pose.y ?? 0;
        track.values[base + 3] = pose.scaleX ?? 1;
        track.values[base + 4] = pose.scaleY ?? 1;
      }
    }
    return {
      duration: Math.max(def.duration, times[frames - 1] ?? 0),
      loop: def.loop,
      times,
      tracks: Array.from(tracks.values())
    };
  }

  createPose(): CutoutPose {
    return new CutoutPose(this.bones.length);
  }
}

// -------------------------------------------------------------------- pose

/**
 * Tampon de travail d'une instance animée : transformations locales puis
 * monde. Alloué une fois par entité, réécrit à chaque frame.
 */
export class CutoutPose {
  /** rotation, x, y, scaleX, scaleY par os. */
  readonly local: Float32Array;
  /** Matrice monde par os : a, b, c, d, e, f (comme setTransform). */
  readonly world: Float32Array;

  constructor(readonly boneCount: number) {
    this.local = new Float32Array(boneCount * CHANNELS);
    this.world = new Float32Array(boneCount * 6);
  }
}

/**
 * Échantillonne une animation dans `pose`, puis compose l'arbre en matrices
 * monde. `time` est en secondes depuis le début de l'animation.
 */
export function applyAnimation(
  rig: CutoutRig,
  pose: CutoutPose,
  animation: string,
  time: number
): void {
  const anim = rig.animations.get(animation);
  const bones = rig.bones;
  const local = pose.local;

  // Repos par défaut
  for (let i = 0; i < bones.length; i++) {
    const base = i * CHANNELS;
    local[base] = bones[i].rotation;
    local[base + 1] = bones[i].x;
    local[base + 2] = bones[i].y;
    local[base + 3] = 1;
    local[base + 4] = 1;
  }

  if (anim) {
    let t = time;
    if (anim.loop) {
      t = t % anim.duration;
      if (t < 0) t += anim.duration;
    } else {
      t = Math.min(Math.max(t, 0), anim.duration);
    }

    const times = anim.times;
    let k = times.length - 1;
    for (let i = 0; i < times.length - 1; i++) {
      if (t < times[i + 1]) {
        k = i;
        break;
      }
    }
    const next = k + 1 < times.length ? k + 1 : anim.loop ? 0 : k;
    const spanEnd = k + 1 < times.length ? times[k + 1] : anim.duration;
    const span = spanEnd - times[k];
    const u = span > 0 ? (t - times[k]) / span : 0;

    for (const track of anim.tracks) {
      const a = k * CHANNELS;
      const b = next * CHANNELS;
      const v = track.values;
      const base = track.bone * CHANNELS;
      const bone = bones[track.bone];
      local[base] = bone.rotation + v[a] + (v[b] - v[a]) * u;
      local[base + 1] = bone.x + v[a + 1] + (v[b + 1] - v[a + 1]) * u;
      local[base + 2] = bone.y + v[a + 2] + (v[b + 2] - v[a + 2]) * u;
      local[base + 3] = v[a + 3] + (v[b + 3] - v[a + 3]) * u;
      local[base + 4] = v[a + 4] + (v[b + 4] - v[a + 4]) * u;
    }
  }

  // Composition parent -> enfant. Les parents précèdent toujours leurs enfants
  // (garanti par CutoutRig), un seul passage suffit.
  const world = pose.world;
  for (let i = 0; i < bones.length; i++) {
    const base = i * CHANNELS;
    const cos = Math.cos(local[base]);
    const sin = Math.sin(local[base]);
    const sx = local[base + 3];
    const sy = local[base + 4];
    const a = cos * sx;
    const b = sin * sx;
    const c = -sin * sy;
    const d = cos * sy;
    const e = local[base + 1];
    const f = local[base + 2];

    const w = i * 6;
    const parent = bones[i].parent;
    if (parent < 0) {
      world[w] = a;
      world[w + 1] = b;
      world[w + 2] = c;
      world[w + 3] = d;
      world[w + 4] = e;
      world[w + 5] = f;
    } else {
      const p = parent * 6;
      const pa = world[p];
      const pb = world[p + 1];
      const pc = world[p + 2];
      const pd = world[p + 3];
      world[w] = pa * a + pc * b;
      world[w + 1] = pb * a + pd * b;
      world[w + 2] = pa * c + pc * d;
      world[w + 3] = pb * c + pd * d;
      world[w + 4] = pa * e + pc * f + world[p + 4];
      world[w + 5] = pb * e + pd * f + world[p + 5];
    }
  }
}

/**
 * Dessine le pantin posé, centré sur (cx, cy). `images` fournit l'image de
 * chaque pièce (undefined = pièce absente, on la saute).
 */
export function drawPose(
  ctx: CanvasRenderingContext2D,
  rig: CutoutRig,
  pose: CutoutPose,
  images: ReadonlyMap<string, CanvasImageSource>,
  cx: number,
  cy: number,
  view: CutoutView,
  flipX: boolean
): void {
  const mask = VIEW_BIT[view];
  const world = pose.world;
  const mirror = flipX ? -1 : 1;
  for (const piece of rig.pieces) {
    if ((piece.viewMask & mask) === 0) continue;
    const image = images.get(piece.file);
    if (!image) continue;
    const w = piece.bone * 6;
    // `transform` (et non `setTransform`) : la caméra de Game.render() est déjà
    // posée sur le contexte, on compose par-dessus. Le miroir s'applique au
    // repère du personnage, pas à chaque pièce, pour garder pivots et
    // rotations cohérents.
    ctx.save();
    ctx.transform(
      world[w] * mirror,
      world[w + 1],
      world[w + 2] * mirror,
      world[w + 3],
      cx + world[w + 4] * mirror,
      cy + world[w + 5]
    );
    ctx.drawImage(image, piece.drawX, piece.drawY, piece.width, piece.height);
    ctx.restore();
  }
}
