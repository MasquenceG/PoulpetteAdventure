"""Prepare les tuiles 32x32 de l'ile des Guilis a partir des textures 256x256.

Les textures sont generees en grand (256) puis reduites : la reduction serre les
fibres et rend la matiere lisible a la taille d'une tuile, alors qu'une
generation directe en 32 donne une bouillie.

Les tuiles se repetent sur toute la carte, donc leurs bords doivent se raccorder
sans couture visible. Les textures ne sont pas parfaitement tuilables, d'ou le
fondu croise des bords (`raccorde`) avant reduction.

Usage (depuis le conteneur tools) :
    python make_tiles.py
"""

from __future__ import annotations

from pathlib import Path

import numpy as np
from PIL import Image, ImageFilter

SOURCES = Path("/data/output/tiles-src")
SORTIE = Path("/data/output/tiles")
TAILLE = 32

# Fichier source -> nom attendu par le moteur (voir src/game/render/Sprites.ts).
TUILES = {
    "tile-herbe.png": "tile_grass.png",
    "tile-sable.png": "tile_sand.png",
    "tile-eau.png": "tile_water.png",
    "tile-roche.png": "tile_rock.png",
    "tile-chemin.png": "tile_pontoon.png",
    "tile-shallow.png": "tile_shallow.png",
}


# Ajustements de teinte (gain, virage RVB) appliques apres generation. Corriger
# la couleur ici plutot que dans le prompt evite de perdre la structure : sur le
# ponton, demander "brun plus fonce" au modele a fait disparaitre les lattes.
TEINTES = {
    "tile_pontoon.png": (0.68, (1.0, 0.94, 0.86)),
}


def teinte(img: Image.Image, gain: float,
           virage: tuple[float, float, float]) -> Image.Image:
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    a *= gain
    a *= np.array(virage, dtype=np.float32)[None, None, :]
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def aplanit(img: Image.Image, force: float = 0.82) -> Image.Image:
    """Attenue les variations lentes de luminosite de la texture.

    Une texture generee a un cote plus clair que l'autre (l'eclairage du rendu).
    Repetee sur la carte, cette pente donne un damier tres visible : ce sont les
    grandes taches claires/sombres qui se repetent, pas les fibres. On soustrait
    donc la composante basse frequence et on remet la moyenne.
    """
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    flou = np.asarray(
        img.convert("RGB").filter(ImageFilter.GaussianBlur(radius=img.width / 6))
    ).astype(np.float32)
    moyenne = a.mean(axis=(0, 1), keepdims=True)
    corrige = a - (flou - moyenne) * force
    return Image.fromarray(np.clip(corrige, 0, 255).astype(np.uint8))


def raccorde(img: Image.Image, marge: float = 0.18) -> Image.Image:
    """Rend la texture tuilable par fondu croise de ses bords.

    On superpose l'image a elle-meme decalee d'une demi-largeur, avec un degrade
    sur la zone de recouvrement : la couture tombe alors au milieu, la ou les
    deux copies sont identiques.
    """
    a = np.asarray(img.convert("RGB")).astype(np.float32)
    h, w = a.shape[:2]
    m = int(w * marge)

    # Horizontal : le bord droit fond vers le bord gauche.
    fondu = np.linspace(0.0, 1.0, m, dtype=np.float32)[None, :, None]
    a[:, -m:] = a[:, -m:] * (1 - fondu) + a[:, :m][:, ::-1] * fondu

    # Vertical : meme chose sur le bas.
    fondu_v = np.linspace(0.0, 1.0, m, dtype=np.float32)[:, None, None]
    a[-m:, :] = a[-m:, :] * (1 - fondu_v) + a[:m, :][::-1, :] * fondu_v

    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))


def tuile_fleur() -> None:
    """Pose une fleur sur l'herbe deja validee.

    Demander la tuile fleurie au modele donne soit un tapis de fleurs (illisible
    une fois reduit a 32 px), soit un objet rond centre. La composer garantit en
    plus que le fond est exactement celui de `tile_grass`, donc aucune couture
    entre une tuile fleurie et l'herbe voisine.
    """
    herbe = aplanit(Image.open(SOURCES / "tile-herbe.png").convert("RGB"))
    herbe = raccorde(herbe).resize((TAILLE, TAILLE), Image.Resampling.LANCZOS)

    fleurs = Image.open(SOURCES / "tile-fleurs.png").convert("RGBA")
    l = fleurs.width
    # Une seule corolle prise dans la planche, mise a l'echelle d'un tiers de tuile.
    corolle = fleurs.crop((int(l * 0.30), int(l * 0.12), int(l * 0.52), int(l * 0.34)))
    corolle = corolle.resize((11, 11), Image.Resampling.LANCZOS)

    # Les petales sont roses/blancs, le fond vert : on ne garde que le non-vert
    # pour que la fleur se pose sans rapporter un carre d'herbe plus sombre.
    a = np.asarray(corolle).astype(np.int16)
    rose = (a[:, :, 0] - a[:, :, 1]) > 12
    masque = Image.fromarray((rose * 255).astype(np.uint8), mode="L")

    case = herbe.convert("RGBA")
    case.paste(corolle, (10, 10), masque)
    case.save(SORTIE / "tile_flower.png")
    print(f"  {'tile_flower.png':22} {TAILLE}x{TAILLE}   <- herbe + une corolle")


def main() -> int:
    SORTIE.mkdir(parents=True, exist_ok=True)
    for source, cible in TUILES.items():
        chemin = SOURCES / source
        if not chemin.exists():
            print(f"  ABSENT  {source}")
            continue
        img = aplanit(Image.open(chemin).convert("RGB"))
        if cible in TEINTES:
            img = teinte(img, *TEINTES[cible])
        petit = raccorde(img).resize((TAILLE, TAILLE), Image.Resampling.LANCZOS)
        petit.convert("RGBA").save(SORTIE / cible)
        print(f"  {cible:22} {TAILLE}x{TAILLE}   <- {source}")
    tuile_fleur()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
