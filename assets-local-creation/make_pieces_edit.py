"""Produit les pieces du pantin en les faisant ISOLER par Qwen-Image-Edit.

Pourquoi pas un simple recadrage : decouper des rectangles dans la photo donne
une tete carree et des yeux enormes. Le rig attend une cloche ronde et un
visage cadre, pas des morceaux de photo.

Pourquoi pas non plus une generation texte->image : SDXL ne sait pas dessiner
"une tentacule seule" (essaye, il produit une forme abstraite). L'edition par
instruction, elle, part de Poulpette et retire ce qui est en trop — c'est la
meme bascule qui a debloque la vue de profil.

Usage (depuis le conteneur tools) :
    python make_pieces_edit.py <reference_face.png>
"""

from __future__ import annotations

import json
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image

COMFY = "http://comfyui:8188"
SORTIE = Path("/data/output/pieces")

UNET = "qwen-image-edit-2511-Q4_K_M.gguf"
CLIP = "qwen_2.5_vl_7b_fp8_scaled.safetensors"
VAE = "qwen_image_vae.safetensors"

NEGATIF = "blurry, low quality, multiple objects, cluttered, text, watermark, shadow"

# Chaque piece est obtenue en demandant au modele de retirer le reste. Les
# tailles sont celles du rig (src/game/render/rigs/poulpette.ts).
PIECES = {
    "poulpette_body": (
        "Remove all the tentacles and the face. Keep only the smooth round white "
        "plush head and body dome, a simple rounded bell shape, no eyes, no mouth, "
        "no tentacles. Centered on a plain flat background.",
        (24, 22),
    ),
    "poulpette_tentacle": (
        "Show only one single isolated white plush octopus tentacle, thick and "
        "short, slightly curved, lying vertically, detached from the body. "
        "Remove the head and all the other tentacles. Plain flat background.",
        (8, 14),
    ),
    # Le visage est rendu sur un disque : detoure, il ne reste que les traits,
    # que le rig pose sur la cloche.
    "poulpette_face_down": (
        "Close up on the face only. Show just the two solid black round eyes and "
        "the tiny embroidered smile on a smooth white plush surface, filling the "
        "frame. Remove the tentacles and the body outline. Plain flat background.",
        (20, 14),
    ),
}


def _post(chemin: str, charge: dict) -> dict:
    req = urllib.request.Request(
        f"{COMFY}{chemin}",
        data=json.dumps(charge).encode(),
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req) as r:
        return json.loads(r.read())


def envoie(path: Path) -> str:
    limite = uuid.uuid4().hex
    corps = b"".join([
        f"--{limite}\r\n".encode(),
        f'Content-Disposition: form-data; name="image"; filename="{path.name}"\r\n'.encode(),
        b"Content-Type: image/png\r\n\r\n",
        path.read_bytes(),
        f"\r\n--{limite}\r\n".encode(),
        b'Content-Disposition: form-data; name="overwrite"\r\n\r\ntrue\r\n',
        f"--{limite}--\r\n".encode(),
    ])
    req = urllib.request.Request(
        f"{COMFY}/upload/image",
        data=corps,
        headers={"Content-Type": f"multipart/form-data; boundary={limite}"},
    )
    with urllib.request.urlopen(req) as r:
        return json.loads(r.read())["name"]


def graphe_edition(image: str, prompt: str, seed: int) -> dict:
    """Edite l'image, puis detoure le resultat dans la foulee."""
    return {
        "1": {"class_type": "UnetLoaderGGUF", "inputs": {"unet_name": UNET}},
        "2": {"class_type": "CLIPLoader",
              "inputs": {"clip_name": CLIP, "type": "qwen_image"}},
        "3": {"class_type": "VAELoader", "inputs": {"vae_name": VAE}},
        "4": {"class_type": "LoadImage", "inputs": {"image": image}},
        "5": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": prompt,
                         "vae": ["3", 0], "image1": ["4", 0]}},
        "6": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": NEGATIF,
                         "vae": ["3", 0], "image1": ["4", 0]}},
        "7": {"class_type": "VAEEncode",
              "inputs": {"pixels": ["4", 0], "vae": ["3", 0]}},
        "8": {"class_type": "ModelSamplingAuraFlow",
              "inputs": {"model": ["1", 0], "shift": 3.0}},
        "9": {"class_type": "CFGNorm",
              "inputs": {"model": ["8", 0], "strength": 1.0}},
        "10": {"class_type": "KSampler",
               "inputs": {"model": ["9", 0], "positive": ["5", 0],
                          "negative": ["6", 0], "latent_image": ["7", 0],
                          "seed": seed, "steps": 20, "cfg": 2.5,
                          "sampler_name": "euler", "scheduler": "simple",
                          "denoise": 1.0}},
        "11": {"class_type": "VAEDecode",
               "inputs": {"samples": ["10", 0], "vae": ["3", 0]}},
        # Detourage enchaine : le masque de RemoveBackground marque le FOND,
        # d'ou l'inversion avant de le poser en alpha.
        "12": {"class_type": "LoadBackgroundRemovalModel",
               "inputs": {"bg_removal_name": "BiRefNet.safetensors"}},
        "13": {"class_type": "RemoveBackground",
               "inputs": {"bg_removal_model": ["12", 0], "image": ["11", 0]}},
        "14": {"class_type": "InvertMask", "inputs": {"mask": ["13", 0]}},
        "15": {"class_type": "JoinImageWithAlpha",
               "inputs": {"image": ["11", 0], "alpha": ["14", 0]}},
        "16": {"class_type": "SaveImage",
               "inputs": {"images": ["15", 0], "filename_prefix": "piece"}},
    }


def execute(wf: dict) -> list[bytes]:
    pid = _post("/prompt", {"prompt": wf, "client_id": uuid.uuid4().hex})["prompt_id"]
    for _ in range(600):
        time.sleep(2)
        try:
            with urllib.request.urlopen(f"{COMFY}/history/{pid}") as r:
                hist = json.loads(r.read())
        except urllib.error.URLError:
            continue
        if pid not in hist:
            continue
        images = []
        for noeud in hist[pid]["outputs"].values():
            for img in noeud.get("images", []):
                q = urllib.parse.urlencode({
                    "filename": img["filename"],
                    "subfolder": img["subfolder"],
                    "type": img["type"],
                })
                for _essai in range(10):
                    try:
                        with urllib.request.urlopen(f"{COMFY}/view?{q}") as r:
                            images.append(r.read())
                        break
                    except urllib.error.URLError:
                        time.sleep(3)
        return images
    raise TimeoutError("ComfyUI n'a pas repondu")


def recadre(img: Image.Image) -> Image.Image:
    boite = img.getbbox()
    return img.crop(boite) if boite else img


def ajuste(img: Image.Image, taille: tuple[int, int]) -> Image.Image:
    """Met la piece a la taille du rig sans la deformer.

    Un redimensionnement direct ecraserait une piece dont les proportions ne
    collent pas exactement : on garde le rapport et on centre dans la case.
    """
    img = recadre(img)
    l, h = taille
    ratio = min(l / img.width, h / img.height)
    petit = img.resize(
        (max(1, round(img.width * ratio)), max(1, round(img.height * ratio))),
        Image.Resampling.LANCZOS,
    )
    case = Image.new("RGBA", taille, (0, 0, 0, 0))
    case.paste(petit, ((l - petit.width) // 2, (h - petit.height) // 2))
    return case


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: make_pieces_edit.py <face.png>")
        return 2

    src = Path(sys.argv[1])
    if not src.exists():
        print(f"introuvable : {src}")
        return 1

    SORTIE.mkdir(parents=True, exist_ok=True)
    nom = envoie(src)

    for cle, (prompt, taille) in PIECES.items():
        print(f"--- {cle} ---")
        debut = time.time()
        brut = execute(graphe_edition(nom, prompt, seed=2024))[0]
        img = Image.open(BytesIO(brut)).convert("RGBA")
        img.save(SORTIE / f"brut_{cle}.png")
        ajuste(img, taille).save(SORTIE / f"{cle}.png")
        print(f"  {cle}.png  {taille[0]}x{taille[1]}  ({time.time() - debut:.0f} s)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
