"""Test de rotation par instruction avec Qwen-Image-Edit-2511.

Le point bloquant du projet : SDXL ne sait pas produire une vue de profil d'un
personnage rond et symetrique (14 essais epuises, cf. CLAUDE.md du generateur).
L'approche testee ici est differente : au lieu de REGENERER Poulpette sous un
autre angle, on donne son image au modele et on lui demande de la TOURNER.

Usage (depuis le conteneur tools) :
    python rotate_test.py <image_de_reference.png>
"""

from __future__ import annotations

import json
import sys
import time
import urllib.parse
import urllib.request
import uuid
from pathlib import Path

COMFY = "http://comfyui:8188"

UNET = "qwen-image-edit-2511-Q4_K_M.gguf"
CLIP = "qwen_2.5_vl_7b_fp8_scaled.safetensors"
VAE = "qwen_image_vae.safetensors"

NEGATIF = "blurry, low quality, distorted, deformed, extra limbs, text, watermark"

# Chaque vue demandee au modele. On insiste sur la preservation de l'identite :
# c'est exactement ce qui manquait a une regeneration texte->image.
VUES = {
    "profil_gauche": (
        "Rotate the character to show an exact side profile view, facing left. "
        "Keep the same character, same colors, same paper craft style, same materials. "
        "Only one eye visible. Plain light background."
    ),
    "dos": (
        "Rotate the character to show it from directly behind, back view. "
        "Keep the same character, same colors, same paper craft style, same materials. "
        "No face or eyes visible. Plain light background."
    ),
    "trois_quarts": (
        "Rotate the character to a three-quarter view, turned 45 degrees to the left. "
        "Keep the same character, same colors, same paper craft style, same materials. "
        "Plain light background."
    ),
}


def upload(path: Path) -> str:
    """Envoie l'image de reference a ComfyUI et renvoie son nom cote serveur."""
    data = path.read_bytes()
    limite = uuid.uuid4().hex
    corps = b"".join([
        f"--{limite}\r\n".encode(),
        f'Content-Disposition: form-data; name="image"; filename="{path.name}"\r\n'.encode(),
        b"Content-Type: image/png\r\n\r\n",
        data,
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


def graphe(image: str, prompt: str, seed: int) -> dict:
    return {
        "1": {"class_type": "UnetLoaderGGUF", "inputs": {"unet_name": UNET}},
        "2": {"class_type": "CLIPLoader",
              "inputs": {"clip_name": CLIP, "type": "qwen_image"}},
        "3": {"class_type": "VAELoader", "inputs": {"vae_name": VAE}},
        "4": {"class_type": "LoadImage", "inputs": {"image": image}},
        # Le node Plus prend l'image ET le texte : c'est lui qui porte
        # l'instruction d'edition, et le VAE encode l'image de reference.
        "5": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": prompt,
                         "vae": ["3", 0], "image1": ["4", 0]}},
        "6": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": NEGATIF,
                         "vae": ["3", 0], "image1": ["4", 0]}},
        # Le latent part de l'image source, pas d'un bruit vide : on edite.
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
        "12": {"class_type": "SaveImage",
               "inputs": {"images": ["11", 0], "filename_prefix": "rotate"}},
    }


def lance(wf: dict) -> list[str]:
    cid = uuid.uuid4().hex
    req = urllib.request.Request(
        f"{COMFY}/prompt",
        data=json.dumps({"prompt": wf, "client_id": cid}).encode(),
        headers={"Content-Type": "application/json"},
    )
    with urllib.request.urlopen(req) as r:
        pid = json.loads(r.read())["prompt_id"]

    # Qwen-Image-Edit est lourd : le premier appel charge 12 Go en VRAM.
    # Le DNS du reseau Docker repond par intermittence pendant que le GPU
    # sature ; une resolution ratee n'est pas une erreur de generation, on
    # retente au tour suivant plutot que d'abandonner un travail en cours.
    for _ in range(600):
        time.sleep(2)
        try:
            with urllib.request.urlopen(f"{COMFY}/history/{pid}") as r:
                hist = json.loads(r.read())
        except urllib.error.URLError:
            continue
        if pid in hist:
            sorties = []
            for noeud in hist[pid]["outputs"].values():
                for img in noeud.get("images", []):
                    q = urllib.parse.urlencode(
                        {"filename": img["filename"], "subfolder": img["subfolder"],
                         "type": img["type"]})
                    sorties.append(f"{COMFY}/view?{q}")
            return sorties
    raise TimeoutError("ComfyUI n'a pas repondu dans le temps imparti")


def main() -> int:
    if len(sys.argv) < 2:
        print("usage: rotate_test.py <image.png>")
        return 2

    src = Path(sys.argv[1])
    if not src.exists():
        print(f"introuvable : {src}")
        return 1

    nom = upload(src)
    print(f"reference envoyee : {nom}\n")

    dest = Path("/data/output/rotate")
    dest.mkdir(parents=True, exist_ok=True)

    # Un 2e argument optionnel restreint aux vues nommees (separees par des
    # virgules) : relancer une seule vue evite de refaire 4 min de GPU.
    demandees = sys.argv[2].split(",") if len(sys.argv) > 2 else list(VUES)

    for vue, prompt in ((v, VUES[v]) for v in demandees):
        print(f"--- {vue} ---")
        debut = time.time()
        urls = lance(graphe(nom, prompt, seed=4242))
        for i, url in enumerate(urls):
            for essai in range(10):
                try:
                    with urllib.request.urlopen(url) as r:
                        out = dest / f"{vue}_{i}.png"
                        out.write_bytes(r.read())
                    break
                except urllib.error.URLError:
                    if essai == 9:
                        raise
                    time.sleep(3)
            print(f"  {out}  ({time.time() - debut:.0f} s)")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
