"""Génère la carte peinte d'une île à partir de sa grille de tuiles réelle.

Principe : la grille du jeu (exportée par dump_map.ts) est rendue en plan
coloré (image1), puis Qwen-Image-Edit la redessine dans le style de la
référence (image2). Le dessin suit donc la disposition des collisions : la
maison est là où Poulpette bute contre la maison, l'eau là où elle nage.

Usage (conteneur tools) :
    python gen_map.py plan              # rend seulement le plan coloré
    python gen_map.py gen 11 22 33      # une carte par graine
    python gen_map.py pixel <fichier>   # pixelise une carte brute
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
from PIL import Image, ImageDraw

COMFY = "http://comfyui:8188"
DOSSIER = Path("/data/output/map")

UNET = "qwen-image-edit-2511-Q4_K_M.gguf"
CLIP = "qwen_2.5_vl_7b_fp8_scaled.safetensors"
VAE = "qwen_image_vae.safetensors"

# Couleurs du plan : volontairement franches et sémantiques, c'est un croquis
# que le modèle lit, pas un rendu.
COULEURS = {
    "Water": (38, 92, 170),
    "Shallow": (96, 180, 214),
    "Sand": (232, 212, 150),
    "Grass": (92, 168, 78),
    "Flower": (92, 168, 78),
    "House": (150, 96, 58),
    "Door": (150, 96, 58),
    "Pontoon": (140, 100, 60),
    "Boat": (110, 70, 40),
    "Rock": (135, 138, 145),
}

PROMPT = (
    "Redraw image 1 as a finished top-down video game map in the exact art style "
    "of image 2: cozy cute pixel art like Stardew Valley, three-quarter top-down "
    "view where buildings show their front wall and roof and trees have round "
    "leafy volume, warm saturated colors, soft shading, clean pixel outlines. "
    "Keep the exact layout, scale and framing of image 1, do not zoom: a small "
    "round island seen whole, surrounded by sea on all sides. The green area is an "
    "open grassy meadow with only tiny flowers and a few low bushes, no big trees. "
    "The beige ring is a sandy beach, the light blue band is shallow sparkling "
    "water, the dark blue is the sea. The red and cream shape is the only building: "
    "one small cozy cottage with a red tiled roof, cream walls, two windows and a "
    "wooden door facing down. The grey squares are mossy boulders. The thin brown "
    "strip going down into the water is a wooden pier with a small rowing boat at "
    "its end. No other houses, no village, no roads, no text, no characters, no "
    "vehicles, no user interface."
)
NEGATIF = (
    "text, letters, logo, watermark, user interface, people, characters, truck, "
    "car, village, many houses, road, big trees, forest, cropped, zoomed in, "
    "blurry, photorealistic, 3d render, grey, monochrome"
)


# --------------------------------------------------------------- plan coloré

def plan() -> Path:
    data = json.loads((DOSSIER / "guilis.json").read_text())
    w, h, t = data["width"], data["height"], data["tile"]
    noms = {int(k): v for k, v in data["legend"].items()}
    img = Image.new("RGB", (w * t, h * t))
    d = ImageDraw.Draw(img)
    maison: list[tuple[int, int]] = []
    for i, v in enumerate(data["tiles"]):
        x, y = (i % w) * t, (i // w) * t
        nom = noms[v]
        if nom in ("House", "Door"):
            maison.append((i % w, i // w))
            nom = "Grass"
        d.rectangle([x, y, x + t - 1, y + t - 1], fill=COULEURS.get(nom, (255, 0, 255)))
        if nom == "Flower":
            d.ellipse([x + 12, y + 12, x + 19, y + 19], fill=(236, 120, 170))

    # La maison en 2.5D : sa façade occupe l'emprise de collision, et son toit
    # déborde au-dessus, sur des cases où Poulpette peut passer derrière. Un
    # simple aplat sur l'emprise pousserait le modèle à écraser la maison.
    if maison:
        x0 = min(p[0] for p in maison) * t
        x1 = (max(p[0] for p in maison) + 1) * t
        y0 = min(p[1] for p in maison) * t
        y1 = (max(p[1] for p in maison) + 1) * t
        haut_toit = y0 - int(t * 1.6)
        d.polygon([(x0 - 8, y0 + 6), (x1 + 8, y0 + 6), (x1 - 6, haut_toit), (x0 + 6, haut_toit)],
                  fill=(196, 64, 52))
        d.rectangle([x0, y0 + 6, x1 - 1, y1 - 1], fill=(236, 214, 170))
        porte = next(k for k, n in noms.items() if n == "Door")
        if porte in data["tiles"]:
            px = (data["tiles"].index(porte) % w) * t
            d.rectangle([px + 9, y1 - 22, px + 22, y1 - 1], fill=(110, 68, 36))
        for fx in (x0 + 8, x1 - 22):
            d.rectangle([fx, y0 + 16, fx + 13, y0 + 28], fill=(120, 170, 210))

    sortie = DOSSIER / "plan.png"
    img.save(sortie)

    ref = Image.open(DOSSIER / "style_ref.png").convert("RGB")
    # Seule la partie colorée de la vignette : le titre et le triangle en
    # niveaux de gris seraient recopiés comme « style ».
    ref.crop((290, 130, 640, 420)).save(DOSSIER / "style_crop.png")
    print(f"plan : {sortie} ({img.width}x{img.height})")
    return sortie


# ------------------------------------------------------------------ ComfyUI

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
        f"{COMFY}/upload/image", data=corps,
        headers={"Content-Type": f"multipart/form-data; boundary={limite}"},
    )
    with urllib.request.urlopen(req) as r:
        return json.loads(r.read())["name"]


LIGHTNING = "Qwen-Image-Edit-2511-Lightning-4steps-V1.0-bf16.safetensors"


def graphe(plan_nom: str, style_nom: str, seed: int, steps: int, cfg: float,
           denoise: float, lightning: bool) -> dict:
    wf = {
        "1": {"class_type": "UnetLoaderGGUF", "inputs": {"unet_name": UNET}},
        "2": {"class_type": "CLIPLoader", "inputs": {"clip_name": CLIP, "type": "qwen_image"}},
        "3": {"class_type": "VAELoader", "inputs": {"vae_name": VAE}},
        "4": {"class_type": "LoadImage", "inputs": {"image": plan_nom}},
        "5": {"class_type": "LoadImage", "inputs": {"image": style_nom}},
        "6": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": PROMPT, "vae": ["3", 0],
                         "image1": ["4", 0], "image2": ["5", 0]}},
        "7": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": NEGATIF, "vae": ["3", 0],
                         "image1": ["4", 0], "image2": ["5", 0]}},
        # Le latent part du plan : la sortie a sa taille exacte (1280x768).
        "8": {"class_type": "VAEEncode", "inputs": {"pixels": ["4", 0], "vae": ["3", 0]}},
        "9": {"class_type": "ModelSamplingAuraFlow", "inputs": {"model": ["1", 0], "shift": 3.0}},
        "10": {"class_type": "CFGNorm", "inputs": {"model": ["9", 0], "strength": 1.0}},
        "11": {"class_type": "KSampler",
               "inputs": {"model": ["10", 0], "positive": ["6", 0], "negative": ["7", 0],
                          "latent_image": ["8", 0], "seed": seed, "steps": steps,
                          "cfg": cfg, "sampler_name": "euler", "scheduler": "simple",
                          "denoise": denoise}},
        "12": {"class_type": "VAEDecode", "inputs": {"samples": ["11", 0], "vae": ["3", 0]}},
        "13": {"class_type": "SaveImage", "inputs": {"images": ["12", 0], "filename_prefix": "map"}},
    }
    if lightning:
        # Distillation 4 steps : ~6x plus rapide, pour itérer sur la disposition.
        wf["14"] = {"class_type": "LoraLoaderModelOnly",
                    "inputs": {"model": ["1", 0], "lora_name": LIGHTNING, "strength_model": 1.0}}
        wf["9"]["inputs"]["model"] = ["14", 0]
    return wf


def execute(wf: dict) -> bytes:
    req = urllib.request.Request(
        f"{COMFY}/prompt",
        data=json.dumps({"prompt": wf, "client_id": uuid.uuid4().hex}).encode(),
        headers={"Content-Type": "application/json"},
    )
    try:
        with urllib.request.urlopen(req) as r:
            pid = json.loads(r.read())["prompt_id"]
    except urllib.error.HTTPError as e:
        raise SystemExit(f"ComfyUI refuse le graphe : {e.read().decode()[:800]}")
    for _ in range(900):
        time.sleep(2)
        try:
            with urllib.request.urlopen(f"{COMFY}/history/{pid}") as r:
                hist = json.loads(r.read())
        except urllib.error.URLError:
            continue
        if pid not in hist:
            continue
        for noeud in hist[pid]["outputs"].values():
            for img in noeud.get("images", []):
                q = urllib.parse.urlencode({k: img[k] for k in ("filename", "subfolder", "type")})
                with urllib.request.urlopen(f"{COMFY}/view?{q}") as r:
                    return r.read()
        raise SystemExit(f"aucune image produite : {json.dumps(hist[pid].get('status'))[:600]}")
    raise TimeoutError("ComfyUI n'a pas répondu")


def gen(seeds: list[int], denoise: float, lightning: bool, tag: str) -> None:
    plan()
    plan_nom = envoie(DOSSIER / "plan.png")
    style_nom = envoie(DOSSIER / "style_crop.png")
    steps, cfg = (4, 1.0) if lightning else (24, 2.5)
    for seed in seeds:
        debut = time.time()
        brut = execute(graphe(plan_nom, style_nom, seed, steps, cfg, denoise, lightning))
        sortie = DOSSIER / f"brut_{tag}{seed}.png"
        sortie.write_bytes(brut)
        print(f"  {sortie.name}  ({time.time() - debut:.0f} s)")


# --------------------------------------------------------------- pixelisation

def pixel(chemin: Path, facteur: int = 2, couleurs: int = 64) -> Path:
    """Donne une vraie grille de pixels à une sortie de diffusion.

    Réduction par moyenne de blocs (chaque pixel final = un bloc facteur x
    facteur), puis palette limitée sans tramage. Le jeu l'affichera agrandie
    au plus proche voisin : un pixel de la carte = `facteur` unités monde.
    """
    img = Image.open(chemin).convert("RGB")
    petit = img.resize((img.width // facteur, img.height // facteur), Image.Resampling.BOX)
    q = petit.quantize(colors=couleurs, method=Image.Quantize.MEDIANCUT,
                       dither=Image.Dither.NONE).convert("RGB")
    sortie = chemin.with_name(chemin.stem.replace("brut", "pixel") + ".png")
    q.save(sortie)
    # Aperçu à l'échelle du jeu (x facteur, plus proche voisin).
    q.resize(img.size, Image.Resampling.NEAREST).save(sortie.with_name(sortie.stem + "_x2.png"))
    print(f"  {sortie.name}  {q.width}x{q.height}, {len(q.getcolors(1 << 16))} couleurs")
    return sortie


if __name__ == "__main__":
    DOSSIER.mkdir(parents=True, exist_ok=True)
    cmd = sys.argv[1] if len(sys.argv) > 1 else "plan"
    if cmd == "plan":
        plan()
    elif cmd == "gen":
        # gen <denoise> <lightning 0|1> <graine>...
        dn, li = float(sys.argv[2]), sys.argv[3] == "1"
        gen([int(s) for s in sys.argv[4:]] or [11], dn, li, f"d{int(dn * 100)}{'L' if li else ''}_")
    elif cmd == "pixel":
        pixel(DOSSIER / sys.argv[2], *(int(a) for a in sys.argv[3:5]))
    else:
        raise SystemExit(__doc__)
