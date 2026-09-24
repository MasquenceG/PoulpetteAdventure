"""Icônes de l'application (PWA Android) : illustrations et compositions.

Illustrations : Qwen-Image-Edit dessine une icône d'app avec Poulpette
(image 1 = son concept validé), dans le style des cartes (image 2), sans
détourage (une icône a son propre fond).

Compositions : le sprite natif de Poulpette (net, au pixel près) agrandi par
un facteur entier sur un fond dessiné en pixel art, sujet dans la zone de
sécurité des icônes « maskable » (disque central de 80 %).

Usage (conteneur tools) :
    python gen_icone.py illustration <graine>...
    python gen_icone.py compositions
    python gen_icone.py livrer <image choisie> [brute]   # icônes de la PWA
"""

from __future__ import annotations

import math
import sys
import time
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw

import gen_perso as gp
from gen_map import envoie, execute

DOSSIER = Path("/data/output/icones")
TAILLE = 512

ILLUSTRATIONS = {
    "mer": (
        "Create a square mobile game app icon starring the exact same cute cream-white "
        "octopus of image 1 (same round head, same shiny black eyes, same little smile, "
        "same curled tentacles), in the cozy pixel art style of image 2. The octopus pops "
        "happily out of sparkling turquoise sea water, tentacles raised, with a few round "
        "bubbles around it and a soft warm sky behind. Big, centered, filling the middle "
        "of the icon, bold simple shapes readable at a very small size, clean dark pixel "
        "outlines. No text, no letters, no frame, no border."
    ),
    "ile": (
        "Create a square mobile game app icon starring the exact same cute cream-white "
        "octopus of image 1 (same round head, same shiny black eyes, same little smile, "
        "same curled tentacles), in the cozy pixel art style of image 2. The octopus sits "
        "in front of a tiny round grassy island with a small cottage with a red roof, "
        "surrounded by turquoise sea. The octopus is big, in the center, the island "
        "behind it. Bold simple shapes readable at a very small size, clean dark pixel "
        "outlines. No text, no letters, no frame, no border."
    ),
}
NEGATIF = ("text, letters, words, logo, watermark, frame, border, rounded corners, "
           "multiple octopuses, human, scary, teeth, photo, 3d render, blurry")


def illustration(seeds: list[int]) -> None:
    DOSSIER.mkdir(parents=True, exist_ok=True)
    ref = gp.DOSSIER / "ref_poulpette_icone.png"
    rgba = Image.open(gp.DOSSIER / "poulpette_concept_1.png").convert("RGBA")
    fond = Image.new("RGBA", rgba.size, (205, 205, 205, 255))
    Image.alpha_composite(fond, rgba).convert("RGB").save(ref)
    ref_nom, style_nom = envoie(ref), envoie(gp.DOSSIER / "style_perso.png")
    for nom, prompt in ILLUSTRATIONS.items():
        for seed in seeds:
            wf = gp.graphe_concept(ref_nom, style_nom, prompt, NEGATIF, seed)
            # Pas de détourage : l'icône garde son fond
            for n in ("13", "14", "15", "16"):
                del wf[n]
            wf["17"]["inputs"]["images"] = ["12", 0]
            debut = time.time()
            brut = execute(wf)
            sortie = DOSSIER / f"illustration_{nom}_{seed}.png"
            Image.open(BytesIO(brut)).convert("RGB").resize((TAILLE, TAILLE), Image.Resampling.LANCZOS).save(sortie)
            print(f"  {sortie.name}  ({time.time() - debut:.0f} s)")


def _poulpette(k: int) -> Image.Image:
    """Sprite natif de Poulpette (vue de face) agrandi x k, au plus proche voisin."""
    nat = gp.natif(gp.DOSSIER / "poulpette_concept_1.png")
    return nat.resize((nat.width * k, nat.height * k), Image.Resampling.NEAREST)


def _bulles(d: ImageDraw.ImageDraw, pts: list[tuple[int, int, int]], k: int) -> None:
    """Bulles en pixel art : anneau clair et reflet, sur une grille de k px."""
    for x, y, r in pts:
        for j in range(-r, r + 1):
            for i in range(-r, r + 1):
                dist = math.hypot(i, j)
                if r - 1 <= dist <= r:
                    d.rectangle([x + i * k, y + j * k, x + i * k + k - 1, y + j * k + k - 1], fill=(214, 240, 250))
        d.rectangle([x - (r // 2) * k, y - (r // 2) * k, x - (r // 2) * k + k - 1, y - (r // 2) * k + k - 1],
                    fill=(255, 255, 255))


def compositions() -> None:
    DOSSIER.mkdir(parents=True, exist_ok=True)
    k = 5
    poulpe = _poulpette(k)  # 62x58 natif -> 310x290
    px, py = (TAILLE - poulpe.width) // 2, (TAILLE - poulpe.height) // 2 + 6

    # 1. Mer profonde : dégradé en bandes (pixel art) + bulles
    im = Image.new("RGB", (TAILLE, TAILLE))
    d = ImageDraw.Draw(im)
    bandes = [(30, 72, 150), (34, 86, 168), (40, 102, 186), (48, 120, 200), (58, 140, 212)]
    h = TAILLE // len(bandes)
    for i, c in enumerate(bandes):
        d.rectangle([0, i * h, TAILLE, (i + 1) * h + 1], fill=c)
    _bulles(d, [(96, 120, 4), (420, 150, 3), (400, 400, 5), (110, 390, 3), (250, 70, 2)], k)
    im = im.convert("RGBA")
    im.alpha_composite(poulpe, (px, py))
    im.convert("RGB").save(DOSSIER / "composition_mer.png")

    # 2. Rose coucher de soleil : bandes pêche -> rose + petites étoiles
    im = Image.new("RGB", (TAILLE, TAILLE))
    d = ImageDraw.Draw(im)
    bandes = [(255, 214, 170), (255, 196, 170), (250, 176, 176), (240, 158, 184), (224, 140, 190)]
    for i, c in enumerate(bandes):
        d.rectangle([0, i * h, TAILLE, (i + 1) * h + 1], fill=c)
    for x, y in [(90, 96), (430, 120), (70, 330), (440, 380), (300, 60)]:
        d.rectangle([x, y - k, x + k - 1, y + 2 * k - 1], fill=(255, 250, 235))
        d.rectangle([x - k, y, x + 2 * k - 1, y + k - 1], fill=(255, 250, 235))
    im = im.convert("RGBA")
    im.alpha_composite(poulpe, (px, py))
    im.convert("RGB").save(DOSSIER / "composition_rose.png")

    # 3. Sur l'île : la vraie carte des Guilis, recadrée autour de la maison
    carte = Image.open("/data/output/map/net_U48_11_d90_48.png").convert("RGB")
    # Maison vers la case (18, 6) : 48 px par case
    cx, cy, cote = 18.5 * 48, 7.5 * 48, 9 * 48
    fond = carte.crop((int(cx - cote / 2), int(cy - cote / 2), int(cx + cote / 2), int(cy + cote / 2)))
    fond = fond.resize((TAILLE, TAILLE), Image.Resampling.NEAREST).convert("RGBA")
    voile = Image.new("RGBA", (TAILLE, TAILLE), (255, 255, 255, 40))
    fond.alpha_composite(voile)
    petit = _poulpette(4)
    fond.alpha_composite(petit, ((TAILLE - petit.width) // 2, TAILLE - petit.height - 70))
    fond.convert("RGB").save(DOSSIER / "composition_ile.png")
    print(sorted(p.name for p in DOSSIER.iterdir()))


def livrer(source: Path, nette: bool = True) -> None:
    """Icônes de la PWA depuis l'image choisie : 192, 512 et maskable 512.

    `nette` : retrouve la grille de pixels du dessin (grille.py) et la
    réagrandit au plus proche voisin, comme les personnages : des bords francs
    au lieu du léger flou de l'illustration.
    """
    im = Image.open(source).convert("RGB")
    nat = im
    if nette:
        g = gp.grille_mod.grille(im, pmin=4, pmax=24)
        nat = gp.grille_mod.extrait(im, *g)
        im = nat.resize((TAILLE, TAILLE), Image.Resampling.NEAREST)
        print(f"  grille {g[0]:.2f} x {g[2]:.2f} px -> natif {nat.size}")
    sortie = DOSSIER / "pwa"
    sortie.mkdir(parents=True, exist_ok=True)
    im.save(sortie / "icon-512.png", optimize=True)
    # Maskable : Android ne garantit visible que le disque central de 80 %
    # (rayon 205 px). L'illustration pleine page y déborde (tentacules à
    # ~220 px du centre) : on la réduit à 88 % et on prolonge ses bords (ciel
    # en haut, mer en bas) pour remplir le cadre.
    reduit = 450
    petit = np.asarray(nat.resize((reduit, reduit), Image.Resampling.NEAREST))
    marge = (TAILLE - reduit) // 2
    fond = np.pad(petit, ((marge, TAILLE - reduit - marge), (marge, TAILLE - reduit - marge), (0, 0)), mode="edge")
    Image.fromarray(fond).save(sortie / "icon-maskable-512.png", optimize=True)
    im.resize((192, 192), Image.Resampling.LANCZOS).save(sortie / "icon-192.png", optimize=True)
    print(sorted(p.name for p in sortie.iterdir()))


if __name__ == "__main__":
    if sys.argv[1] == "livrer":
        # livrer <image choisie> [brute]
        livrer(Path(sys.argv[2]), nette=len(sys.argv) < 4)
    elif sys.argv[1] == "illustration":
        illustration([int(s) for s in sys.argv[2:]] or [1])
    elif sys.argv[1] == "compositions":
        compositions()
