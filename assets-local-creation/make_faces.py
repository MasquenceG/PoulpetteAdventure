"""Decoupe les visages depuis les references deja detourees.

Les visages ne peuvent pas passer par BiRefNet comme les autres pieces : sur un
visage blanc dont seuls les yeux et la bouche sont sombres, la segmentation ne
garde que les traits et jette la peluche autour (mesure : un oeil perdu sur
deux). On recadre donc la zone du visage dans l'image detouree du personnage,
ou la matiere est intacte.

Usage (depuis le conteneur tools) :
    python make_faces.py
"""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image

SORTIE = Path("/data/output/pieces")
TAILLE = (20, 14)


def reperes(img: Image.Image) -> tuple[float, tuple[float, float, float, float]]:
    a = np.asarray(img)
    alpha = a[:, :, 3] > 128
    h, w = alpha.shape

    largeurs = alpha.sum(axis=1)
    haut, bas = int(h * 0.25), int(h * 0.75)
    col = (haut + int(np.argmin(largeurs[haut:bas]))) / h

    sombre = alpha & (a[:, :, :3].mean(axis=2) < 90)
    sombre[int(h * col):, :] = False
    ys, xs = np.nonzero(sombre)
    if not len(ys):
        raise SystemExit("aucun trait de visage trouve")
    return col, (xs.min() / w, ys.min() / h, xs.max() / w, ys.max() / h)


def visage(chemin: Path, sortie: Path) -> None:
    img = Image.open(chemin).convert("RGBA")
    w, h = img.size
    col, (_, y0, _, y1) = reperes(img)

    # Le cadre se cale sur la LARGEUR DE LA TETE, pas sur l'ecart des yeux : de
    # profil il n'y a qu'un oeil, donc un cadre deduit des yeux serait deux fois
    # trop serre et transformerait l'oeil en grosse tache noire. Le rapport
    # 20x14 du rig est respecte pour que le redimensionnement n'ecrase rien.
    a = np.asarray(img)
    alpha = a[:, :, 3] > 128
    bande = alpha[int(h * 0.15):int(h * col), :]
    colonnes = np.nonzero(bande.any(axis=0))[0]
    tx0, tx1 = colonnes.min() / w, colonnes.max() / w

    cx = (tx0 + tx1) / 2
    cy = (y0 + y1) / 2
    larg = (tx1 - tx0) * 1.05
    haut = larg * (TAILLE[1] / TAILLE[0]) * (w / h)
    boite = (
        max(0.0, cx - larg / 2),
        max(0.0, cy - haut / 2),
        min(1.0, cx + larg / 2),
        min(1.0, cy + haut / 2),
    )
    zone = img.crop((int(boite[0] * w), int(boite[1] * h),
                     int(boite[2] * w), int(boite[3] * h)))
    zone.resize(TAILLE, Image.Resampling.LANCZOS).save(sortie)
    print(f"  {sortie.name}  {TAILLE[0]}x{TAILLE[1]}  "
          f"(col={col:.2f}, cadre {zone.size[0]}x{zone.size[1]})")


if __name__ == "__main__":
    print("--- visages ---")
    visage(SORTIE / "detoure_face.png", SORTIE / "poulpette_face_down.png")
    visage(SORTIE / "detoure_profil.png", SORTIE / "poulpette_face_side.png")
