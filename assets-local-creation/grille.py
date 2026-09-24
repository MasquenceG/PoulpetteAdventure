"""Retrouve la grille de « pixels » dessinée par le modèle, et l'extrait nette.

Le modèle dessine du pixel art avec de gros pixels (≈14 px sur un personnage
de 1024, 4 px sur une carte HD), mais ni alignés sur notre grille ni de taille
entière. Réduire l'image avec un filtre (BOX, LANCZOS) mélange les bords de
chaque vrai pixel : c'est ce qui rendait cartes et personnages flous. Ici on
mesure la période et le décalage de la grille, puis on prend UNE couleur au
centre de chaque vrai pixel : aucun mélange, l'image native est nette, et le
jeu l'agrandit sans lissage.
"""

from __future__ import annotations

import numpy as np
from PIL import Image


def _bords(a: np.ndarray, axe: int) -> np.ndarray:
    """Force des bords verticaux (axe 1) ou horizontaux (axe 0), par position."""
    g = np.abs(np.diff(a, axis=axe)).sum(axis=2)
    return g.sum(axis=0) if axe == 1 else g.sum(axis=1)


def _periode_phase(g: np.ndarray, pmin: float, pmax: float) -> tuple[float, float]:
    """Période et décalage qui alignent le mieux une grille sur les bords."""
    g = g - g.mean()
    spec = np.abs(np.fft.rfft(g))
    freqs = np.fft.rfftfreq(len(g))
    ok = (freqs > 1 / pmax) & (freqs < 1 / pmin)
    p0 = 1 / freqs[ok][np.argmax(spec[ok])]
    pos = np.arange(len(g)) + 1.0  # un bord en i sépare les pixels i et i+1
    poids = np.clip(g, 0, None)
    meilleur = (-1.0, p0, 0.0)
    for p in np.arange(p0 - 0.6, p0 + 0.6, 0.01):
        for phase in np.arange(0, p, 0.1):
            d = (pos - phase) % p
            d = np.minimum(d, p - d)
            score = float((poids * np.exp(-(d ** 2) / 0.5)).sum())
            if score > meilleur[0]:
                meilleur = (score, p, phase)
    return meilleur[1], meilleur[2]


def grille(im: Image.Image, pmin: float = 3, pmax: float = 40) -> tuple[float, float, float, float]:
    """(période x, décalage x, période y, décalage y) de la grille de l'image."""
    a = np.asarray(im.convert("RGB"), np.float32)
    px, ox = _periode_phase(_bords(a, 1), pmin, pmax)
    py, oy = _periode_phase(_bords(a, 0), pmin, pmax)
    return px, ox, py, oy


def extrait(im: Image.Image, px: float, ox: float, py: float, oy: float) -> Image.Image:
    """Image native : la couleur au centre de chaque vrai pixel (alpha compris)."""
    w = int((im.width - ox) // px)
    h = int((im.height - oy) // py)
    xs = np.clip((ox + (np.arange(w) + 0.5) * px).astype(int), 0, im.width - 1)
    ys = np.clip((oy + (np.arange(h) + 0.5) * py).astype(int), 0, im.height - 1)
    a = np.asarray(im)
    return Image.fromarray(a[np.ix_(ys, xs)])


if __name__ == "__main__":
    import sys
    # grille.py [--pmax N] images... : sur une carte, les touffes d'herbe
    # (période ~20) masquent les pixels (~3) : limiter la période cherchée.
    args = sys.argv[1:]
    pmax = 40.0
    if args[:1] == ["--pmax"]:
        pmax, args = float(args[1]), args[2:]
    for chemin in args:
        g = grille(Image.open(chemin), pmin=2.5, pmax=pmax)
        print(f"  {chemin.split('/')[-1]}: période x {g[0]:.2f} (décalage {g[1]:.1f}), "
              f"période y {g[2]:.2f} (décalage {g[3]:.1f})")
