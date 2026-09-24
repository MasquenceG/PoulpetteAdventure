"""Personnages en pixel art cozy, à partir d'une photo de référence.

Poulpette vient de la vraie peluche (reference/) : Qwen-Image-Edit la
redessine en personnage de jeu dans le style de la carte (image 2), puis
BiRefNet la détoure. Premier étape : des concepts, à faire valider avant
toute animation.

Usage (conteneur tools, après docker cp des photos dans /data/output/perso) :
    python gen_perso.py concept <photo> <graine>...
"""

from __future__ import annotations

import sys
import time
from io import BytesIO
from pathlib import Path

from PIL import Image

from gen_map import BASE, CLIP, UNET, VAE, envoie, execute

DOSSIER = Path("/data/output/perso")

PROMPT_POULPETTE = (
    "Turn the plush octopus of image 1 into a small cute video game character in the "
    "exact pixel art style of image 2: cozy Stardew Valley pixel art, clean dark pixel "
    "outlines, soft shading, warm colors. Keep its identity: a fluffy cream-white round "
    "head, two shiny black round eyes with small white highlights, a tiny gentle black "
    "smile, soft ribbed tentacles. Its short tentacles are curled and raised up "
    "playfully around it. Full body, three-quarter top-down view, facing the viewer, "
    "centered, alone on a plain flat light grey background. No text, no shadow, no "
    "hand, no other objects."
)
NEGATIF_POULPETTE = (
    "hand, fingers, photo, photorealistic, 3d render, scary, creepy, teeth, open mouth, "
    "angry, sharp, text, watermark, multiple characters, scenery, background, blurry"
)


def graphe_concept(photo: str, style: str, prompt: str, negatif: str, seed: int) -> dict:
    """Édition photo -> personnage pixel art, puis détourage BiRefNet."""
    return {
        "1": {"class_type": "UnetLoaderGGUF", "inputs": {"unet_name": UNET}},
        "2": {"class_type": "CLIPLoader", "inputs": {"clip_name": CLIP, "type": "qwen_image"}},
        "3": {"class_type": "VAELoader", "inputs": {"vae_name": VAE}},
        "4": {"class_type": "LoadImage", "inputs": {"image": photo}},
        "5": {"class_type": "LoadImage", "inputs": {"image": style}},
        "6": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": prompt, "vae": ["3", 0],
                         "image1": ["4", 0], "image2": ["5", 0]}},
        "7": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": negatif, "vae": ["3", 0],
                         "image1": ["4", 0], "image2": ["5", 0]}},
        "8": {"class_type": "EmptySD3LatentImage",
              "inputs": {"width": 1024, "height": 1024, "batch_size": 1}},
        "9": {"class_type": "ModelSamplingAuraFlow", "inputs": {"model": ["1", 0], "shift": 3.0}},
        "10": {"class_type": "CFGNorm", "inputs": {"model": ["9", 0], "strength": 1.0}},
        "11": {"class_type": "KSampler",
               "inputs": {"model": ["10", 0], "positive": ["6", 0], "negative": ["7", 0],
                          "latent_image": ["8", 0], "seed": seed, "steps": 24, "cfg": 4.0,
                          "sampler_name": "euler", "scheduler": "simple", "denoise": 1.0}},
        "12": {"class_type": "VAEDecode", "inputs": {"samples": ["11", 0], "vae": ["3", 0]}},
        # Le masque de RemoveBackground marque le FOND : inversion avant l'alpha.
        "13": {"class_type": "LoadBackgroundRemovalModel",
               "inputs": {"bg_removal_name": "BiRefNet.safetensors"}},
        "14": {"class_type": "RemoveBackground",
               "inputs": {"bg_removal_model": ["13", 0], "image": ["12", 0]}},
        "15": {"class_type": "InvertMask", "inputs": {"mask": ["14", 0]}},
        "16": {"class_type": "JoinImageWithAlpha", "inputs": {"image": ["12", 0], "alpha": ["15", 0]}},
        "17": {"class_type": "SaveImage", "inputs": {"images": ["16", 0], "filename_prefix": "perso"}},
    }


def concept(photo: Path, seeds: list[int]) -> None:
    DOSSIER.mkdir(parents=True, exist_ok=True)
    # Photo carrée 1024 : la peluche est centrée sur les photos de référence.
    img = Image.open(photo).convert("RGB")
    cote = min(img.size)
    img = img.crop(((img.width - cote) // 2, (img.height - cote) // 2,
                    (img.width + cote) // 2, (img.height + cote) // 2)).resize((1024, 1024))
    chemin = DOSSIER / "ref_poulpette.png"
    img.save(chemin)
    style = DOSSIER / "style_perso.png"
    Image.open(BASE / "style_ref.png").convert("RGB").crop((290, 130, 640, 420)).save(style)
    photo_nom, style_nom = envoie(chemin), envoie(style)
    for seed in seeds:
        debut = time.time()
        brut = execute(graphe_concept(photo_nom, style_nom, PROMPT_POULPETTE, NEGATIF_POULPETTE, seed))
        sortie = DOSSIER / f"poulpette_concept_{seed}.png"
        Image.open(BytesIO(brut)).save(sortie)
        # Aperçu sur fond de carte (herbe) pour juger le détourage et la lisibilité
        rgba = Image.open(sortie).convert("RGBA")
        fond = Image.new("RGBA", rgba.size, (95, 175, 75, 255))
        Image.alpha_composite(fond, rgba).convert("RGB").save(DOSSIER / f"poulpette_concept_{seed}_apercu.png")
        print(f"  {sortie.name}  ({time.time() - debut:.0f} s)")


VUES = {
    "dos": "Show the exact same character seen from behind: three-quarter top-down view "
           "from the back, we see the back of its round head and its tentacles, no face "
           "visible. Same colors, same proportions, same pixel art style. Alone, centered, "
           "on a plain flat light grey background.",
    "profil": "Show the exact same character in side view, facing right, moving to the "
              "right: one eye visible, the round head in profile, tentacles trailing behind. "
              "Same colors, same proportions, same pixel art style. Alone, centered, on a "
              "plain flat light grey background.",
}
NEGATIF_VUE = ("different character, human, hand, text, watermark, scenery, background, "
               "scary, teeth, open mouth, blurry, photorealistic, 3d render")


def vue(concept_png: Path, seeds: list[int]) -> None:
    """Autres orientations d'un concept validé : même personnage, autre vue."""
    rgba = Image.open(concept_png).convert("RGBA")
    fond = Image.new("RGBA", rgba.size, (205, 205, 205, 255))
    ref = DOSSIER / f"ref_{concept_png.stem}.png"
    Image.alpha_composite(fond, rgba).convert("RGB").save(ref)
    style = DOSSIER / "style_perso.png"
    ref_nom, style_nom = envoie(ref), envoie(style)
    for nom, prompt in VUES.items():
        for seed in seeds:
            debut = time.time()
            brut = execute(graphe_concept(ref_nom, style_nom, prompt, NEGATIF_VUE, seed))
            sortie = DOSSIER / f"{concept_png.stem}_{nom}_{seed}.png"
            Image.open(BytesIO(brut)).save(sortie)
            print(f"  {sortie.name}  ({time.time() - debut:.0f} s)")


if __name__ == "__main__":
    if sys.argv[1] == "concept":
        concept(Path(sys.argv[2]), [int(s) for s in sys.argv[3:]] or [1])
    elif sys.argv[1] == "vue":
        # vue <concept.png> <graine>...
        vue(Path(sys.argv[2]), [int(s) for s in sys.argv[3:]] or [1])
