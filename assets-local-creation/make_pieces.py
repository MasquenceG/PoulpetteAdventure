"""Produit les pieces du pantin de Poulpette a partir d'une image de reference.

Le moteur du jeu n'attend pas une illustration mais quatre PNG transparents aux
dimensions exactes du rig (src/game/render/rigs/poulpette.ts) :

    poulpette_body.png       24x22
    poulpette_tentacle.png    8x14   (reutilise pour les 4 tentacules)
    poulpette_face_down.png  20x14
    poulpette_face_side.png  20x14

Le detourage passe par BiRefNet (segmentation) et non par la couleur des coins :
sur un sujet en tissu photographie sur fond texture, la detection par couleur
ampute les tentacules — c'est exactement ce qui avait casse les premiers essais.

Usage (depuis le conteneur tools) :
    python make_pieces.py <reference_face.png> <reference_profil.png>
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

# Dimensions imposees par le rig. Les changer ici ne suffit pas : il faut aussi
# les changer dans poulpette.ts, sinon les pieces seront etirees.
TAILLES = {
    "poulpette_body": (24, 22),
    "poulpette_tentacle": (8, 14),
    "poulpette_face_down": (20, 14),
    "poulpette_face_side": (20, 14),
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


def graphe_detourage(image: str) -> dict:
    return {
        "1": {"class_type": "LoadImage", "inputs": {"image": image}},
        "2": {"class_type": "LoadBackgroundRemovalModel",
              "inputs": {"bg_removal_name": "BiRefNet.safetensors"}},
        # RemoveBackground ne rend qu'un MASK, pas une image detouree : c'est a
        # l'appelant de le poser en couche alpha sur l'image d'origine. Et son
        # masque marque le FOND, pas le sujet — sans l'inversion, on garde le
        # decor et on jette Poulpette.
        "3": {"class_type": "RemoveBackground",
              "inputs": {"bg_removal_model": ["2", 0], "image": ["1", 0]}},
        "4": {"class_type": "InvertMask", "inputs": {"mask": ["3", 0]}},
        "5": {"class_type": "JoinImageWithAlpha",
              "inputs": {"image": ["1", 0], "alpha": ["4", 0]}},
        "6": {"class_type": "SaveImage",
              "inputs": {"images": ["5", 0], "filename_prefix": "detoure"}},
    }


def execute(wf: dict) -> list[bytes]:
    pid = _post("/prompt", {"prompt": wf, "client_id": uuid.uuid4().hex})["prompt_id"]
    for _ in range(300):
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
                with urllib.request.urlopen(f"{COMFY}/view?{q}") as r:
                    images.append(r.read())
        return images
    raise TimeoutError("ComfyUI n'a pas repondu")


def recadre(img: Image.Image) -> Image.Image:
    """Recadre sur les pixels non transparents."""
    boite = img.getbbox()
    return img.crop(boite) if boite else img


def reperes(img: Image.Image) -> tuple[float, tuple[float, float, float, float]]:
    """Mesure le col (tete/tentacules) et la boite des yeux, en fractions.

    Poser ces reperes a vue donne une tete carree et un visage decentre des que
    la reference change de cadrage : mieux vaut les mesurer sur l'image.
    """
    a = np.asarray(img)
    alpha = a[:, :, 3] > 128
    h, w = alpha.shape

    # Le col est le creux de largeur entre la cloche et les tentacules.
    largeurs = alpha.sum(axis=1)
    haut, bas = int(h * 0.25), int(h * 0.75)
    col = (haut + int(np.argmin(largeurs[haut:bas]))) / h

    # Les yeux sont les pixels sombres — mais les ombres entre les tentacules le
    # sont aussi, d'ou la restriction a la zone au-dessus du col.
    sombre = alpha & (a[:, :, :3].mean(axis=2) < 90)
    sombre[int(h * col):, :] = False
    ys, xs = np.nonzero(sombre)
    if not len(ys):
        return col, (0.2, 0.1, 0.8, col)
    return col, (xs.min() / w, ys.min() / h, xs.max() / w, ys.max() / h)


def cadre_visage(yeux: tuple[float, float, float, float], col: float
                 ) -> tuple[float, float, float, float]:
    """Cadre le visage autour des yeux, en gardant de la place pour la bouche."""
    x0, y0, x1, y1 = yeux
    marge_x = (x1 - x0) * 0.35
    return (
        max(0.0, x0 - marge_x),
        max(0.0, y0 - (y1 - y0) * 0.6),
        min(1.0, x1 + marge_x),
        min(col, y1 + (y1 - y0) * 1.5),
    )


def piece(img: Image.Image, boite: tuple[float, float, float, float],
          taille: tuple[int, int]) -> Image.Image:
    """Decoupe une region (en fractions de l'image) et la met a la taille du rig.

    LANCZOS plutot que NEAREST : on ne fait plus du pixel art, on veut garder le
    duvet du tissu. A ces tailles le sujet est deja minuscule, un
    reechantillonnage dur le rendrait cassant.
    """
    l, h = img.size
    x0, y0, x1, y1 = boite
    zone = img.crop((int(x0 * l), int(y0 * h), int(x1 * l), int(y1 * h)))
    zone = recadre(zone)
    return zone.resize(taille, Image.Resampling.LANCZOS)


def main() -> int:
    if len(sys.argv) < 3:
        print("usage: make_pieces.py <face.png> <profil.png>")
        return 2

    SORTIE.mkdir(parents=True, exist_ok=True)

    for etiquette, chemin in (("face", sys.argv[1]), ("profil", sys.argv[2])):
        src = Path(chemin)
        if not src.exists():
            print(f"introuvable : {src}")
            return 1

        print(f"--- {etiquette} : detourage ---")
        brut = execute(graphe_detourage(envoie(src)))[0]
        img = Image.open(BytesIO(brut)).convert("RGBA")
        img = recadre(img)
        img.save(SORTIE / f"detoure_{etiquette}.png")
        print(f"  {SORTIE}/detoure_{etiquette}.png  ({img.size[0]}x{img.size[1]})")

        col, yeux = reperes(img)

        if etiquette == "face":
            # La cloche va du sommet au col ; le visage est centre sur les yeux.
            piece(img, (0.10, 0.00, 0.90, col), TAILLES["poulpette_body"]).save(
                SORTIE / "poulpette_body.png")
            piece(img, cadre_visage(yeux, col), TAILLES["poulpette_face_down"]).save(
                SORTIE / "poulpette_face_down.png")
            # Une tentacule isolee : la plus a gauche, sous le col.
            piece(img, (0.00, col, 0.26, 1.00), TAILLES["poulpette_tentacle"]).save(
                SORTIE / "poulpette_tentacle.png")
        else:
            piece(img, cadre_visage(yeux, col), TAILLES["poulpette_face_side"]).save(
                SORTIE / "poulpette_face_side.png")

    print("\npieces produites :")
    for f in sorted(SORTIE.glob("poulpette_*.png")):
        im = Image.open(f)
        print(f"  {f.name:28} {im.size[0]}x{im.size[1]}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
