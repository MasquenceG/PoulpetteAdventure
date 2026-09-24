/**
 * Pantin de Poulpette — style papier découpé.
 *
 * Anatomie : un corps-cloche qui respire, une tête solidaire, et quatre
 * tentacules visibles (deux devant, deux sur les côtés). Une pieuvre n'a pas de
 * jambes : la « marche » est une ondulation, les tentacules balaient en
 * décalage de phase et le corps flotte de haut en bas — c'est ce décalage qui
 * fait lire le mouvement comme aquatique plutôt que comme un pas.
 *
 * Les angles sont en radians, les distances en unités monde (1 tuile = 32).
 */

import type { CutoutRigDef } from "../Cutout";

const D = Math.PI / 180;

export const POULPETTE_RIG: CutoutRigDef = {
  name: "poulpette",
  bones: [
    { name: "root", parent: null, x: 0, y: 0 },
    { name: "body", parent: "root", x: 0, y: -2 },
    { name: "head", parent: "body", x: 0, y: -6 },
    // Tentacules : pivot sur le bas de la cloche, ouverts en éventail
    { name: "tentacleFarL", parent: "body", x: -7, y: 5, rotation: 28 * D },
    { name: "tentacleFarR", parent: "body", x: 7, y: 5, rotation: -28 * D },
    { name: "tentacleL", parent: "body", x: -4, y: 7, rotation: 10 * D },
    { name: "tentacleR", parent: "body", x: 4, y: 7, rotation: -10 * D }
  ],
  pieces: [
    // Les tentacules éloignés passent derrière le corps (z < corps)
    { bone: "tentacleFarL", file: "poulpette_tentacle.png", width: 8, height: 14, pivotX: 0.5, pivotY: 0.08, z: 0 },
    { bone: "tentacleFarR", file: "poulpette_tentacle.png", width: 8, height: 14, pivotX: 0.5, pivotY: 0.08, z: 0 },
    { bone: "body", file: "poulpette_body.png", width: 24, height: 22, pivotX: 0.5, pivotY: 0.5, z: 1 },
    { bone: "tentacleL", file: "poulpette_tentacle.png", width: 8, height: 14, pivotX: 0.5, pivotY: 0.08, z: 2 },
    { bone: "tentacleR", file: "poulpette_tentacle.png", width: 8, height: 14, pivotX: 0.5, pivotY: 0.08, z: 2 },
    // Le visage n'existe que de face et de profil : de dos, la tête est nue
    {
      bone: "head",
      file: "poulpette_face_down.png",
      width: 20,
      height: 14,
      pivotX: 0.5,
      pivotY: 0.5,
      z: 3,
      views: ["down"]
    },
    {
      bone: "head",
      file: "poulpette_face_side.png",
      width: 20,
      height: 14,
      pivotX: 0.5,
      pivotY: 0.5,
      z: 3,
      views: ["side"]
    }
  ],
  animations: {
    /** Respiration : la cloche se gonfle et s'affaisse, les bras retombent. */
    idle: {
      duration: 2.4,
      loop: true,
      keyframes: [
        {
          time: 0,
          poses: [
            { bone: "body", y: 0, scaleX: 1, scaleY: 1 },
            { bone: "head", rotation: 0 },
            { bone: "tentacleFarL", rotation: 0 },
            { bone: "tentacleFarR", rotation: 0 },
            { bone: "tentacleL", rotation: 0 },
            { bone: "tentacleR", rotation: 0 }
          ]
        },
        {
          time: 1.2,
          poses: [
            { bone: "body", y: -1.5, scaleX: 1.05, scaleY: 0.95 },
            { bone: "head", rotation: 3 * D },
            { bone: "tentacleFarL", rotation: -7 * D },
            { bone: "tentacleFarR", rotation: 5 * D },
            { bone: "tentacleL", rotation: 6 * D },
            { bone: "tentacleR", rotation: -8 * D }
          ]
        },
        {
          time: 2.4,
          poses: [
            { bone: "body", y: 0, scaleX: 1, scaleY: 1 },
            { bone: "head", rotation: 0 },
            { bone: "tentacleFarL", rotation: 0 },
            { bone: "tentacleFarR", rotation: 0 },
            { bone: "tentacleL", rotation: 0 },
            { bone: "tentacleR", rotation: 0 }
          ]
        }
      ]
    },

    /**
     * Marche : ondulation. Les paires de tentacules sont en opposition de
     * phase et les tentacules arrière traînent d'un quart de cycle, ce qui
     * donne la vague qui court le long du corps.
     */
    walk: {
      duration: 0.72,
      loop: true,
      keyframes: [
        {
          time: 0,
          poses: [
            { bone: "body", y: 0, rotation: 0 },
            { bone: "tentacleL", rotation: -24 * D },
            { bone: "tentacleR", rotation: 24 * D },
            { bone: "tentacleFarL", rotation: 12 * D },
            { bone: "tentacleFarR", rotation: -12 * D }
          ]
        },
        {
          time: 0.18,
          poses: [
            { bone: "body", y: -2.5, rotation: -4 * D },
            { bone: "tentacleL", rotation: 0 },
            { bone: "tentacleR", rotation: 0 },
            { bone: "tentacleFarL", rotation: -22 * D },
            { bone: "tentacleFarR", rotation: 22 * D }
          ]
        },
        {
          time: 0.36,
          poses: [
            { bone: "body", y: 0, rotation: 0 },
            { bone: "tentacleL", rotation: 24 * D },
            { bone: "tentacleR", rotation: -24 * D },
            { bone: "tentacleFarL", rotation: -12 * D },
            { bone: "tentacleFarR", rotation: 12 * D }
          ]
        },
        {
          time: 0.54,
          poses: [
            { bone: "body", y: -2.5, rotation: 4 * D },
            { bone: "tentacleL", rotation: 0 },
            { bone: "tentacleR", rotation: 0 },
            { bone: "tentacleFarL", rotation: 22 * D },
            { bone: "tentacleFarR", rotation: -22 * D }
          ]
        },
        {
          time: 0.72,
          poses: [
            { bone: "body", y: 0, rotation: 0 },
            { bone: "tentacleL", rotation: -24 * D },
            { bone: "tentacleR", rotation: 24 * D },
            { bone: "tentacleFarL", rotation: 12 * D },
            { bone: "tentacleFarR", rotation: -12 * D }
          ]
        }
      ]
    },

    /**
     * Attaque (0,3 s, calé sur `Player.attackTimer`) : le corps s'écrase en
     * arrière pour l'élan, puis le tentacule droit claque vers l'avant et
     * revient. Le fouet passe par une déformation du corps, pas seulement par
     * le bras : c'est ce qui donne le poids du coup.
     */
    attack: {
      duration: 0.3,
      loop: false,
      keyframes: [
        {
          time: 0,
          poses: [
            { bone: "body", rotation: 0, scaleX: 1, scaleY: 1 },
            { bone: "tentacleR", rotation: 0 },
            { bone: "tentacleFarR", rotation: 0 },
            { bone: "tentacleL", rotation: 0 }
          ]
        },
        {
          time: 0.09,
          poses: [
            { bone: "body", rotation: 10 * D, scaleX: 1.08, scaleY: 0.92 },
            { bone: "tentacleR", rotation: 70 * D },
            { bone: "tentacleFarR", rotation: 50 * D },
            { bone: "tentacleL", rotation: 14 * D }
          ]
        },
        {
          time: 0.16,
          poses: [
            { bone: "body", rotation: -16 * D, scaleX: 0.92, scaleY: 1.1 },
            { bone: "tentacleR", rotation: -115 * D },
            { bone: "tentacleFarR", rotation: -80 * D },
            { bone: "tentacleL", rotation: -20 * D }
          ]
        },
        {
          time: 0.3,
          poses: [
            { bone: "body", rotation: 0, scaleX: 1, scaleY: 1 },
            { bone: "tentacleR", rotation: 0 },
            { bone: "tentacleFarR", rotation: 0 },
            { bone: "tentacleL", rotation: 0 }
          ]
        }
      ]
    },

    /** Propulsion : tentacules plaqués en arrière, corps étiré comme une fusée. */
    dash: {
      duration: 0.18,
      loop: false,
      keyframes: [
        {
          time: 0,
          poses: [
            { bone: "body", scaleX: 0.86, scaleY: 1.18, y: -2 },
            { bone: "tentacleL", rotation: 62 * D },
            { bone: "tentacleR", rotation: -62 * D },
            { bone: "tentacleFarL", rotation: 48 * D },
            { bone: "tentacleFarR", rotation: -48 * D }
          ]
        },
        {
          time: 0.18,
          poses: [
            { bone: "body", scaleX: 1, scaleY: 1, y: 0 },
            { bone: "tentacleL", rotation: 24 * D },
            { bone: "tentacleR", rotation: -24 * D },
            { bone: "tentacleFarL", rotation: 18 * D },
            { bone: "tentacleFarR", rotation: -18 * D }
          ]
        }
      ]
    }
  }
};

export const CUTOUT_RIGS = { poulpette: POULPETTE_RIG } as const;
