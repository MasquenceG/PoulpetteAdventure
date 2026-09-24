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
import os
import sys
import time
import urllib.error
import urllib.parse
import urllib.request
import uuid
from io import BytesIO
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

COMFY = "http://comfyui:8188"
# La carte traitée se choisit par variable d'environnement (CARTE=dodo) : les
# sorties de l'île des Guilis restent à la racine de map/, les autres dans un
# sous-dossier à leur nom, avec leur grille `<carte>.json`.
BASE = Path("/data/output/map")
CARTE = os.environ.get("CARTE", "guilis")
DOSSIER = BASE if CARTE == "guilis" else BASE / CARTE
GRILLE = DOSSIER / f"{CARTE}.json"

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
    "Moss": (52, 112, 80),
    "Reef": (150, 120, 128),
}

PROMPT = (
    "Redraw image 1 as a finished top-down video game map in the exact art style "
    "of image 2: cozy cute pixel art like Stardew Valley, three-quarter top-down "
    "view where buildings show their front wall and roof and trees have round "
    "leafy volume, warm saturated colors, soft shading, clean pixel outlines. "
    "Rich hand-made pixel detail everywhere like image 2: grass with tufts and "
    "several shades of green, sand with small pebbles and seashells, water with "
    "light sparkles and foam along the shore, a cottage with visible wood planks, "
    "stone base, flower boxes under the windows and a small path of stepping "
    "stones to its door. "
    "Keep the exact layout, scale and framing of image 1, do not zoom: a small "
    "round island seen whole, surrounded by sea on all sides. The green area is an "
    "open grassy meadow with tiny flowers. Each dark green round blob with a brown "
    "trunk is one round leafy tree standing exactly there; draw no other trees, no "
    "bushes and no rocks anywhere else. "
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

# Carte haute définition : chaque région est un morceau de maquette à 64 px par
# case. C'est l'échelle « naturelle » du modèle pour ce style — à 32 px par
# case il zoomait de lui-même et inventait un village autour de la maison.
PX_HD = 64
PROMPT_REGION_DEBUT = (
    "Redraw image 1 as one part of a finished top-down video game map in the exact "
    "art style of image 2: cozy cute pixel art like Stardew Valley, three-quarter "
    "top-down view, warm saturated colors, rich shading with highlights and "
    "shadows, clean dark pixel outlines, lots of small hand-made details. Image 1 "
    "is a soft colored layout sketch of a part of an island: its color patches only "
    "say WHERE things are; keep that exact placement, scale and framing, but paint "
    "every surface with rich texture instead of flat color. "
)
# Une phrase par élément, n'entrant dans le prompt que si la région le montre :
# annoncer un ponton à une région qui n'en a pas le fait apparaître.
ELEMENTS_REGION = {
    "Grass": "The green area is a grassy meadow with several shades of green, grass tufts and tiny flowers.",
    "Sand": "The beige area is a sandy beach with pebbles and seashells.",
    "Shallow": "The light blue band is shallow sparkling water with white foam along the shore.",
    "Water": "The dark blue is the deep sea with small light sparkles.",
    "Tree": "Each dark green round blob with a brown trunk is one big bushy leafy tree: a full canopy made of many clustered leaf clumps in several greens, light green highlights on top, a thick brown trunk and a soft round shadow on the ground, standing exactly there.",
    "House": "The red roof with cream walls is one small cozy cottage with a red tiled roof, wooden door, windows, flower boxes and a stone base.",
    "Rock": "Each grey rounded shape is one mossy grey boulder with shading and a small shadow.",
    "Pontoon": "The thin brown strip is a wooden pier made of planks.",
    "Boat": "The dark brown shape at the end of the pier is a small wooden rowing boat.",
    "Moss": "The dark green plateau is a soft mossy garden: thick velvety moss, small ferns and tiny mushrooms.",
    "Reef": "Each pinkish-grey lumpy shape is one low mound of coral rocks and barnacles; together they form a thin diagonal reef barrier, only where drawn.",
}
# Variantes propres à une carte : au Dodo, l'eau peu profonde est surtout un
# lagon, et une description de simple bande d'écume le laissait en aplat.
ELEMENTS_CARTE = {
    "dodo": {
        "Shallow": "The light blue areas are shallow sparkling turquoise water: a calm lagoon in the middle with a visible sandy bottom, ripples, small light reflections and a few water lilies, and a foamy shallow band along the outer shore.",
        "Moss": "The dark green block in the north-east is a raised mossy garden plateau: thick velvety moss in several deep greens, small ferns, clover and tiny mushrooms, with a low natural stone edge.",
    },
}
PROMPT_REGION_FIN = (
    " Draw nothing else: no other trees, rocks, piers, boats or buildings, no "
    "village, no roads, no text, no characters, no vehicles, no frame, no border."
)
NEGATIF_REGION = (
    "text, letters, logo, watermark, user interface, people, characters, truck, "
    "car, village, extra houses, extra trees, bushes, extra rocks, road, frame, "
    "border, blurry, photorealistic, "
    "3d render, monochrome, flat colors, flat shapes, simple"
)


def prompts_region(x0: int, y0: int, rw: int, rh: int) -> tuple[str, str]:
    """Prompt et négatif limités à ce que la région contient vraiment."""
    data = json.loads(GRILLE.read_text())
    w = data["width"]
    noms = {int(k): v for k, v in data["legend"].items()}
    presents = set()
    for y in range(y0, y0 + rh):
        for x in range(x0, x0 + rw):
            n = noms[data["tiles"][y * w + x]]
            presents.add({"Flower": "Grass", "Door": "House"}.get(n, n))
    elements = {**ELEMENTS_REGION, **ELEMENTS_CARTE.get(CARTE, {})}
    phrases = [elements[k] for k in ELEMENTS_REGION if k in presents]
    absents = [mot for k, mot in (("Pontoon", "pier"), ("Boat", "boat"),
                                   ("House", "house, cottage"), ("Tree", "trees"))
               if k not in presents]
    negatif = NEGATIF_REGION + (", " + ", ".join(absents) if absents else "")
    return PROMPT_REGION_DEBUT + " ".join(phrases) + PROMPT_REGION_FIN, negatif

# Régions en cases (x0, y0, largeur, hauteur), toutes de la même taille : une
# région plus petite que les autres était peinte à une autre échelle et dans
# une autre teinte. Chacune reçoit en plus MARGE cases de mer sur ses bords
# extérieurs.
REGIONS = [
    (0, 0, 24, 16),    # nord-ouest : maison, rochers, arbres ouest
    (16, 0, 24, 16),   # nord-est
    (0, 8, 24, 16),    # sud-ouest : ponton et bateau
    (16, 8, 24, 16),   # sud-est : rochers
]
MARGE = 1


# ------------------------------------------------------- intérieur de maison

PROMPT_INTERIEUR = (
    "Redraw image 1 as a finished top-down video game room in the exact art style of "
    "image 2: cozy cute pixel art like Stardew Valley, three-quarter top-down view, warm "
    "saturated colors, rich shading with highlights and shadows, clean dark pixel "
    "outlines, lots of small hand-made details. Image 1 is a soft colored layout sketch "
    "of the inside of a small cozy wooden cottage: its color patches only say WHERE "
    "things are; keep that exact placement, scale and framing. The dark brown border is "
    "the thick wooden wall of the room; along the top, the back wall shows its inner "
    "face made of wooden planks with a small shelf and a little framed picture. The "
    "light brown area is a warm wooden plank floor. The pink and white shape at the top "
    "left is a cozy single bed with a patchwork quilt and a white pillow. The brown "
    "table at the top right is a wooden workbench with a few small tools on it. The red "
    "shape in the middle is a round braided rug. The dark gap in the middle of the "
    "bottom wall is the doorway, with a small doormat in front of it. Draw nothing "
    "else: no people, no characters, no animals, no text, no other furniture."
)
NEGATIF_INTERIEUR = (
    "text, letters, logo, watermark, user interface, people, characters, animals, "
    "outdoors, grass, sea, trees, extra furniture, table and chairs, window, frame, "
    "border, blurry, photorealistic, 3d render, monochrome, flat colors, simple"
)


def plan_interieur() -> Path:
    """Maquette d'une pièce : pas de lissage (les murs sont droits), des
    meubles en 3/4 qui débordent un peu vers le haut, une marge sombre."""
    data = json.loads(GRILLE.read_text())
    w, h, t = data["width"], data["height"], data["tile"]
    noms = {int(k): v for k, v in data["legend"].items()}
    img = Image.new("RGB", (w * t, h * t), (205, 160, 110))
    d = ImageDraw.Draw(img)
    cases: dict[str, list[tuple[int, int]]] = {}
    for i, v in enumerate(data["tiles"]):
        cases.setdefault(noms[v], []).append((i % w, i // w))
    # Parquet : lattes horizontales, joints décalés
    for y in range(0, h * t, 8):
        d.line([(0, y), (w * t, y)], fill=(180, 136, 92))
        for x in range((y // 8 % 2) * 24, w * t, 48):
            d.line([(x, y), (x, y + 7)], fill=(180, 136, 92))
    for x, y in cases.get("Wall", []):
        if y == 0:
            # Face intérieure du mur du fond, en planches verticales
            d.rectangle([x * t, 0, x * t + t - 1, t - 1], fill=(150, 108, 74))
            for px in range(x * t, x * t + t, 8):
                d.line([(px, 0), (px, t - 1)], fill=(122, 86, 58))
            d.rectangle([x * t, 0, x * t + t - 1, 4], fill=(96, 64, 44))
        else:
            d.rectangle([x * t, y * t, x * t + t - 1, y * t + t - 1], fill=(104, 70, 48))
    if w > 8:
        # Étagère et petit tableau sur le mur du fond
        d.rectangle([4 * t + 4, 12, 6 * t - 4, 16], fill=(92, 60, 40))
        d.rectangle([8 * t + 6, 6, 9 * t - 6, 24], fill=(236, 212, 150))
        d.rectangle([8 * t + 9, 9, 9 * t - 9, 21], fill=(120, 170, 110))
    if os.environ.get("DECOR"):
        # Variante meublée : fenêtre au mur du fond, plantes en pot dans les
        # deux coins du bas (cases de sol, loin du passage vers la porte).
        d.rectangle([2 * t + 4, 4, 3 * t + 12, t - 6], fill=(150, 205, 235))
        d.line([(2 * t + 26, 4), (2 * t + 26, t - 6)], fill=(96, 64, 44), width=2)
        for px in (1, w - 2):
            py = h - 2
            d.rectangle([px * t + 8, py * t + 16, px * t + 24, py * t + 30], fill=(176, 96, 64))
            d.ellipse([px * t + 2, py * t - 6, px * t + 30, py * t + 20], fill=(70, 150, 80))
    for x, y in cases.get("Exit", []):
        d.rectangle([x * t + 2, y * t, x * t + t - 3, y * t + t - 1], fill=(44, 30, 22))
        d.rectangle([x * t + 3, y * t - 10, x * t + t - 4, y * t - 2], fill=(176, 110, 70))
    lit = cases.get("Bed", [])
    if lit:
        x0, x1 = min(p[0] for p in lit) * t, (max(p[0] for p in lit) + 1) * t
        y0, y1 = min(p[1] for p in lit) * t, (max(p[1] for p in lit) + 1) * t
        d.rectangle([x0 - 2, y0 - 10, x1 + 1, y1 + 2], fill=(128, 84, 54))
        d.rectangle([x0 + 2, y0 - 4, x0 + 18, y1 - 4], fill=(248, 244, 236))
        d.rectangle([x0 + 20, y0 - 6, x1 - 3, y1 - 1], fill=(232, 140, 170))
    etabli = cases.get("Workbench", [])
    if etabli:
        x0, x1 = min(p[0] for p in etabli) * t, (max(p[0] for p in etabli) + 1) * t
        y0, y1 = min(p[1] for p in etabli) * t, (max(p[1] for p in etabli) + 1) * t
        d.rectangle([x0 - 2, y0 - 8, x1 + 1, y1], fill=(126, 84, 52))
        d.rectangle([x0, y0 - 8, x1 - 1, y0 + 4], fill=(170, 122, 78))
        for k, c in enumerate([(150, 156, 164), (190, 70, 60), (150, 156, 164)]):
            d.rectangle([x0 + 8 + k * 18, y0 - 6, x0 + 16 + k * 18, y0], fill=c)
    tapis = cases.get("Rug", [])
    if tapis:
        x0, x1 = min(p[0] for p in tapis) * t, (max(p[0] for p in tapis) + 1) * t
        y0, y1 = min(p[1] for p in tapis) * t, (max(p[1] for p in tapis) + 1) * t
        d.ellipse([x0 - 6, y0 - 4, x1 + 5, y1 + 3], fill=(196, 84, 70))
        d.ellipse([x0 + 4, y0 + 4, x1 - 5, y1 - 5], fill=(226, 150, 96))

    sortie = DOSSIER / "plan.png"
    img.save(sortie)
    m = MARGE * PX_HD
    hd = Image.new("RGB", (w * PX_HD + 2 * m, h * PX_HD + 2 * m), (28, 20, 16))
    hd.paste(img.resize((w * PX_HD, h * PX_HD), Image.Resampling.NEAREST), (m, m))
    hd.save(DOSSIER / "plan_hd.png")
    ref = Image.open(BASE / "style_ref.png").convert("RGB")
    ref.crop((290, 130, 640, 420)).save(DOSSIER / f"style_crop_{CARTE}.png")
    print(f"plan : {sortie} ({img.width}x{img.height})")
    return sortie


# --------------------------------------------------------------- plan coloré

def plan() -> Path:
    if CARTE == "maison":
        return plan_interieur()
    data = json.loads(GRILLE.read_text())
    w, h, t = data["width"], data["height"], data["tile"]
    noms = {int(k): v for k, v in data["legend"].items()}
    img = Image.new("RGB", (w * t, h * t))
    dt = ImageDraw.Draw(img)
    # Les objets (maison, arbres, rochers, ponton, bateau, fleurs) vont sur un
    # calque à part : la maquette HD lisse le terrain dessous sans les déformer.
    calque = Image.new("RGBA", (w * t, h * t), (0, 0, 0, 0))
    d = ImageDraw.Draw(calque)
    maison: list[tuple[int, int]] = []
    arbres: list[tuple[int, int]] = []
    SOL = ("Water", "Shallow", "Sand", "Grass", "Moss")
    sol = np.full((h, w), -1, np.int8)

    def sol_voisin(ix: int, iy: int) -> str:
        """Sol le plus fréquent autour d'une case occupée (ponton, récif)."""
        vus = [noms[data["tiles"][j * w + i]] for i, j in
               ((ix - 1, iy), (ix + 1, iy), (ix, iy - 1), (ix, iy + 1)) if 0 <= i < w and 0 <= j < h]
        vus = [{"Flower": "Grass"}.get(n, n) for n in vus if {"Flower": "Grass"}.get(n, n) in SOL]
        return max(set(vus), key=vus.count) if vus else "Shallow"

    for i, v in enumerate(data["tiles"]):
        x, y = (i % w) * t, (i // w) * t
        nom = noms[v]
        if nom in ("House", "Door"):
            maison.append((i % w, i // w))
            nom = "Grass"
        elif nom == "Tree":
            arbres.append((x, y))
            nom = "Grass"
        elif nom == "Rock":
            # Bloc arrondi éclairé par le haut : un carré plat était recopié
            # tel quel en dalle grise.
            d.ellipse([x - 2, y + 2, x + t + 1, y + t], fill=(108, 112, 120))
            d.ellipse([x + 3, y + 3, x + t - 5, y + t - 9], fill=COULEURS["Rock"])
            d.ellipse([x + 8, y + 5, x + 17, y + 11], fill=(170, 174, 180))
            nom = "Grass"
        elif nom in ("Pontoon", "Boat"):
            # Sol sous le ponton : celui des voisins (plage ou eau).
            d.rectangle([x + (6 if nom == "Pontoon" else 0), y, x + t - 1 - (6 if nom == "Pontoon" else 0), y + t - 1],
                        fill=COULEURS[nom])
            nom = sol_voisin(i % w, i // w)
        elif nom == "Reef":
            # Récif : amas de roches coralliennes posé sur le sol voisin.
            d.ellipse([x - 3, y + 1, x + t + 2, y + t + 1], fill=(120, 96, 104))
            d.ellipse([x + 2, y + 2, x + t - 4, y + t - 8], fill=COULEURS["Reef"])
            d.ellipse([x + 7, y + 4, x + 15, y + 10], fill=(214, 150, 150))
            nom = sol_voisin(i % w, i // w)
        elif nom == "Flower":
            d.ellipse([x + 12, y + 12, x + 19, y + 19], fill=(236, 120, 170))
            nom = "Grass"
        dt.rectangle([x, y, x + t - 1, y + t - 1], fill=COULEURS.get(nom, (255, 0, 255)))
        if nom in SOL:
            sol[i // w, i % w] = SOL.index(nom)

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

    # Indices de matière sur les grands aplats (lagon, mousse) : à denoise 0,9
    # le modèle garde 10 % de la maquette, et un aplat y reste un aplat. Pas
    # aux Guilis, dont la carte livrée a été faite sans (reproductibilité).
    if CARTE != "guilis":
        rng = np.random.default_rng(7)
        for i, v in enumerate(data["tiles"]):
            ix, iy = i % w, i // w
            x, y = ix * t, iy * t
            nom = noms[v]
            voisins = [noms[data["tiles"][j * w + k]] for k, j in
                       ((ix - 1, iy), (ix + 1, iy), (ix, iy - 1), (ix, iy + 1)) if 0 <= k < w and 0 <= j < h]
            if nom == "Shallow" and "Water" not in voisins and rng.random() < 0.5:
                # Ride claire, et parfois un nénuphar — dans le lagon seulement,
                # à 3 cases au moins de l'eau profonde (pas dans l'écume du rivage).
                ox, oy = rng.integers(2, 18), rng.integers(4, 24)
                d.arc([x + ox, y + oy, x + ox + 12, y + oy + 5], 180, 360, fill=(170, 225, 240), width=2)
                lagon = all(noms[data["tiles"][j * w + k]] != "Water"
                            for j in range(max(0, iy - 3), min(h, iy + 4))
                            for k in range(max(0, ix - 3), min(w, ix + 4)))
                if lagon and rng.random() < 0.12:
                    d.ellipse([x + 10, y + 10, x + 19, y + 17], fill=(70, 150, 80))
            elif nom == "Moss" and rng.random() < 0.6:
                ox, oy = rng.integers(2, 24), rng.integers(2, 24)
                teinte = [(36, 88, 60), (80, 140, 90), (120, 160, 90)][int(rng.integers(0, 3))]
                d.ellipse([x + ox, y + oy, x + ox + 6, y + oy + 5], fill=teinte)

    # Arbres en 3/4 : le tronc sur la case solide, le houppier au-dessus.
    for x, y in arbres:
        d.rectangle([x + 12, y + 10, x + 19, y + t - 2], fill=(110, 70, 40))
        # Houppier large (~2 cases) : c'est la taille des arbres de la
        # référence. Il déborde sur des cases praticables, seul le tronc bloque.
        d.ellipse([x - 18, y - 46, x + t + 18, y + 14], fill=(38, 110, 48))
        d.ellipse([x - 8, y - 40, x + t - 2, y - 8], fill=(70, 150, 70))

    sortie = DOSSIER / "plan.png"
    Image.alpha_composite(img.convert("RGBA"), calque).convert("RGB").save(sortie)

    # Terrain HD lissé : chaque type de sol devient un masque flouté, et chaque
    # pixel prend le type le plus fort. Les marches de la grille deviennent des
    # courbes — sans ça le modèle peint une côte en escalier.
    W, H = w * PX_HD, h * PX_HD
    forces = []
    for k in range(len(SOL)):
        m = Image.fromarray(((sol == k) * 255).astype(np.uint8)).resize((W, H), Image.Resampling.NEAREST)
        forces.append(np.asarray(m.filter(ImageFilter.GaussianBlur(radius=PX_HD * 0.55)), np.float32))
    choix = np.argmax(np.stack(forces), axis=0)
    palette = np.array([COULEURS[n] for n in SOL], np.uint8)
    terrain = Image.fromarray(palette[choix]).convert("RGBA")
    objets = calque.resize((W, H), Image.Resampling.NEAREST)
    # Classe de sol de chaque pixel HD (-1 sous un objet) : sert à recaler les
    # teintes des régions entre elles à l'assemblage.
    classes = choix.astype(np.int8)
    classes[np.asarray(objets)[:, :, 3] > 0] = -1
    np.save(DOSSIER / "classes_hd.npy", classes)
    # Marge de mer tout autour : ce que le modèle invente contre le bord d'une
    # image (bande d'herbe, liseré) tombe dans la marge, rognée à l'assemblage.
    m = MARGE * PX_HD
    hd = Image.new("RGB", (W + 2 * m, H + 2 * m), COULEURS["Water"])
    hd.paste(Image.alpha_composite(terrain, objets).convert("RGB"), (m, m))
    hd.save(DOSSIER / "plan_hd.png")

    if os.environ.get("STYLE") == "brut11":
        # Le rendu que l'utilisateur a choisi (« c'est exactement ça qu'on
        # veut ») : sa moitié droite — maison, gros arbres, plage — sans le
        # village inventé du haut, qui serait recopié.
        ref = Image.open(BASE / "brut_11.png").convert("RGB")
        ref.crop((690, 140, 1280, 700)).save(DOSSIER / f"style_crop_{CARTE}.png")
    else:
        ref = Image.open(BASE / "style_ref.png").convert("RGB")
        # Seule la partie colorée de la vignette : le titre et le triangle en
        # niveaux de gris seraient recopiés comme « style ».
        ref.crop((290, 130, 640, 420)).save(DOSSIER / f"style_crop_{CARTE}.png")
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
           denoise: float, lightning: bool,
           prompt: str = PROMPT, negatif: str = NEGATIF) -> dict:
    wf = {
        "1": {"class_type": "UnetLoaderGGUF", "inputs": {"unet_name": UNET}},
        "2": {"class_type": "CLIPLoader", "inputs": {"clip_name": CLIP, "type": "qwen_image"}},
        "3": {"class_type": "VAELoader", "inputs": {"vae_name": VAE}},
        "4": {"class_type": "LoadImage", "inputs": {"image": plan_nom}},
        "5": {"class_type": "LoadImage", "inputs": {"image": style_nom}},
        "6": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": prompt, "vae": ["3", 0],
                         "image1": ["4", 0], "image2": ["5", 0]}},
        "7": {"class_type": "TextEncodeQwenImageEditPlus",
              "inputs": {"clip": ["2", 0], "prompt": negatif, "vae": ["3", 0],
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
    style_nom = envoie(DOSSIER / f"style_crop_{CARTE}.png")
    steps, cfg = (4, 1.0) if lightning else (24, 2.5)
    for seed in seeds:
        debut = time.time()
        brut = execute(graphe(plan_nom, style_nom, seed, steps, cfg, denoise, lightning))
        sortie = DOSSIER / f"brut_{tag}{seed}.png"
        sortie.write_bytes(brut)
        print(f"  {sortie.name}  ({time.time() - debut:.0f} s)")


# ------------------------------------------------------------- carte HD

def regions(seed: int, lightning: bool, quelles: list[int], cfg_q: float = 4.0,
            flou: float = 6.0) -> None:
    """Génère chaque région de la carte HD à partir de son bout de maquette.

    La maquette est floutée : en aplats nets, le modèle recopie les aplats (un
    houppier plat donne un arbre plat). Floue, elle ne dit plus que où sont
    les choses, et le modèle peint la matière lui-même.
    """
    plan()
    hd = Image.open(DOSSIER / "plan_hd.png")
    if flou > 0:
        hd = hd.filter(ImageFilter.GaussianBlur(radius=flou))
    style_nom = envoie(DOSSIER / f"style_crop_{CARTE}.png")
    steps, cfg = (4, 1.0) if lightning else (24, cfg_q)
    tag = f"{'L' if lightning else 'Q'}{seed}"
    for i in quelles:
        x0, y0, rw, rh = REGIONS[i]
        morceau = hd.crop(cadre_region(i))
        chemin = DOSSIER / f"plan_r{i}.png"
        morceau.save(chemin)
        prompt, negatif = prompts_region(x0, y0, rw, rh)
        debut = time.time()
        brut = execute(graphe(envoie(chemin), style_nom, seed, steps, cfg, 1.0, lightning,
                              prompt, negatif))
        (DOSSIER / f"reg_{tag}_{i}.png").write_bytes(brut)
        print(f"  reg_{tag}_{i}.png  {morceau.width}x{morceau.height}  ({time.time() - debut:.0f} s)")


def unique(seed: int, px_case: int = 48, cfg_q: float = 4.0, flou: float = 6.0,
           denoise: float = 1.0) -> None:
    """Toute la carte d'un seul coup, sans régions donc sans coutures.

    À 48 px par case, l'image (2016x1248 marge comprise) reste dans ce que le
    modèle sait peindre d'une traite, tout en gardant des objets assez gros
    pour le style détaillé recherché.
    """
    plan()
    data = json.loads(GRILLE.read_text())
    w, h = data["width"], data["height"]
    hd = Image.open(DOSSIER / "plan_hd.png").filter(ImageFilter.GaussianBlur(radius=flou))
    hd = hd.resize(((w + 2 * MARGE) * px_case, (h + 2 * MARGE) * px_case), Image.Resampling.LANCZOS)
    # Nom propre à la carte : ComfyUI lit le fichier au moment d'exécuter, un
    # travail d'une autre carte dans la file l'écraserait sinon.
    chemin = DOSSIER / f"plan_u{px_case}_{CARTE}.png"
    hd.save(chemin)
    if CARTE == "maison":
        prompt, negatif = PROMPT_INTERIEUR, NEGATIF_INTERIEUR
        if os.environ.get("DECOR"):
            prompt = prompt.replace(
                "Draw nothing else:",
                "The light blue rectangle on the back wall is a small window with a wooden "
                "frame and a curtain. The two green round shapes in the bottom corners are "
                "leafy potted plants in terracotta pots. Draw nothing else:")
            negatif = negatif.replace("window, ", "")
    else:
        prompt, negatif = prompts_region(0, 0, w, h)
        prompt = (prompt.replace("as one part of a finished", "as a finished")
                  .replace("of a part of an island", "of a whole small island"))
    debut = time.time()
    brut = execute(graphe(envoie(chemin), envoie(DOSSIER / f"style_crop_{CARTE}.png"), seed, 24, cfg_q,
                          denoise, False, prompt, negatif))
    tag = (f"U{px_case}_{seed}" + (f"_d{int(denoise * 100)}" if denoise < 1 else "")
           + ("_s11" if os.environ.get("STYLE") == "brut11" else "")
           + os.environ.get("VARIANTE", ""))
    (DOSSIER / f"reg_{tag}.png").write_bytes(brut)
    img = Image.open(DOSSIER / f"reg_{tag}.png").convert("RGB").resize(hd.size, Image.Resampling.LANCZOS)
    m = MARGE * px_case
    carte = img.crop((m, m, m + w * px_case, m + h * px_case))
    carte.resize((w * PX_HD, h * PX_HD), Image.Resampling.LANCZOS).save(DOSSIER / f"brut_hd_{tag}.png")
    carte.resize((w * data["tile"], h * data["tile"]), Image.Resampling.BOX).save(DOSSIER / f"brut_{tag}.png")
    print(f"  brut_{tag}.png  {hd.width}x{hd.height}  ({time.time() - debut:.0f} s)")


def cadre_region(i: int) -> tuple[int, int, int, int]:
    """Rectangle de la région i dans plan_hd.png (marge comprise), en pixels.

    La marge n'est ajoutée que côté bord de carte : toutes les régions gardent
    ainsi la même taille (24+1 x 16+1 cases).
    """
    x0, y0, rw, rh = REGIONS[i]
    data = json.loads(GRILLE.read_text())
    gx0 = x0 if x0 > 0 else x0 - MARGE
    gy0 = y0 if y0 > 0 else y0 - MARGE
    gx1 = x0 + rw if x0 + rw < data["width"] else x0 + rw + MARGE
    gy1 = y0 + rh if y0 + rh < data["height"] else y0 + rh + MARGE
    return tuple((v + MARGE) * PX_HD for v in (gx0, gy0, gx1, gy1))


def recale_teintes(a: np.ndarray, classes: np.ndarray, cibles: dict[int, np.ndarray],
                   moyennes: dict[int, np.ndarray]) -> np.ndarray:
    """Décale chaque type de sol de la région vers la teinte commune.

    Chaque région est peinte séparément et dérive un peu (une mer plus claire,
    une herbe plus jaune) : la couture se voit. Le décalage est lissé pour ne
    pas dessiner la frontière entre deux sols.
    """
    decalage = np.zeros(a.shape, np.float32)
    total = np.zeros(a.shape[:2] + (1,), np.float32)
    for k, cible in cibles.items():
        if k not in moyennes:
            continue
        masque = Image.fromarray(((classes == k) * 255).astype(np.uint8))
        masque = np.asarray(masque.filter(ImageFilter.GaussianBlur(PX_HD)), np.float32)[:, :, None] / 255
        decalage += masque * (cible - moyennes[k])
        total += masque
    return a + decalage / np.maximum(total, 1e-3) * np.minimum(total, 1)


def chemin_couture(cout: np.ndarray) -> np.ndarray:
    """Chemin vertical de coût minimal (une colonne par ligne, pas de ±1).

    Programmation dynamique classique du « image quilting » : la couture passe
    là où les deux régions se ressemblent le plus au lieu d'une ligne droite.
    """
    h, w = cout.shape
    cumul = cout.copy()
    for y in range(1, h):
        prec = cumul[y - 1]
        gauche = np.concatenate(([np.inf], prec[:-1]))
        droite = np.concatenate((prec[1:], [np.inf]))
        cumul[y] += np.minimum(prec, np.minimum(gauche, droite))
    chemin = np.zeros(h, np.int64)
    chemin[-1] = int(np.argmin(cumul[-1]))
    for y in range(h - 2, -1, -1):
        x = chemin[y + 1]
        lo, hi = max(0, x - 1), min(w, x + 2)
        chemin[y] = lo + int(np.argmin(cumul[y, lo:hi]))
    return chemin


def recoud(a: np.ndarray, b: np.ndarray, x0: int, x1: int, obstacles: np.ndarray,
           maquette: np.ndarray) -> np.ndarray:
    """Coud a (à gauche) et b (à droite) dans la bande de colonnes [x0, x1).

    Les objets de la maquette (et une case contre chaque bord de la bande, là
    où le modèle invente) sont interdits à la couture : elle les contourne, du
    côté qui garde la version la plus fidèle à la maquette de chaque objet.
    """
    from scipy import ndimage
    flou = lambda z, r=3: np.asarray(Image.fromarray(np.clip(z, 0, 255).astype(np.uint8))
                                     .filter(ImageFilter.GaussianBlur(r)), np.float32)
    ba, bb = a[:, x0:x1], b[:, x0:x1]
    cout = np.abs(flou(ba) - flou(bb)).sum(axis=2) + 1.0
    obs = obstacles[:, x0:x1]
    cout[obs] += 1e5
    lab, _ = ndimage.label(obs)
    fa, fb, fm = flou(ba, 8), flou(bb, 8), flou(maquette[:, x0:x1], 8)
    for k, (ys, xs) in enumerate(ndimage.find_objects(lab), 1):
        zone = lab[ys, xs] == k
        ea = np.abs(fa[ys, xs] - fm[ys, xs]).sum(axis=2)[zone].mean()
        eb = np.abs(fb[ys, xs] - fm[ys, xs]).sum(axis=2)[zone].mean()
        # Un objet coupé par le bord de la bande appartient au côté opposé.
        garde_a = xs.start == 0 or (xs.stop < cout.shape[1] and ea <= eb)
        if os.environ.get("DEBUG_COUTURE"):
            print(f"    objet x{(x0 + xs.start) / PX_HD:.1f}-{(x0 + xs.stop) / PX_HD:.1f} "
                  f"y{ys.start / PX_HD:.1f}-{ys.stop / PX_HD:.1f}  a={ea:.0f} b={eb:.0f} -> {'a' if garde_a else 'b'}")
        if garde_a:
            cout[ys, :xs.stop] += 1e5   # couture à droite de l'objet
        else:
            cout[ys, xs.start:] += 1e5  # couture à gauche de l'objet
    cout[:, :PX_HD] += 1e5
    cout[:, -PX_HD:] += 1e5
    chemin = x0 + chemin_couture(cout)
    f = 6  # fondu de ±6 px HD (±3 px sur la carte livrée)
    X = np.arange(a.shape[1], dtype=np.float32)[None, :]
    w = np.clip((X - chemin[:, None] + f) / (2 * f), 0, 1)[:, :, None]
    return a * (1 - w) + b * w


def assemble(tag: str, tags: list[str] | None = None) -> None:
    """Recolle les régions le long de coutures qui contournent les objets.

    `tags` choisit la graine de chaque région (ex. Q11 Q202 Q11 Q202) : on garde
    pour chaque région la version qui n'invente rien.
    """
    data = json.loads(GRILLE.read_text())
    W, H = data["width"] * PX_HD, data["height"] * PX_HD
    m = MARGE * PX_HD
    classes_hd = np.load(DOSSIER / "classes_hd.npy")
    tags = tags or [tag] * len(REGIONS)
    morceaux = []
    for i, (x0, y0, rw, rh) in enumerate(REGIONS):
        cx0, cy0, cx1, cy1 = cadre_region(i)
        img = Image.open(DOSSIER / f"reg_{tags[i]}_{i}.png").convert("RGB")
        img = img.resize((cx1 - cx0, cy1 - cy0), Image.Resampling.LANCZOS)
        # Rogne la marge : on ne garde que la partie de la région dans la carte.
        px, py = x0 * PX_HD, y0 * PX_HD
        a = np.asarray(img).astype(np.float32)[py + m - cy0:py + m - cy0 + rh * PX_HD,
                                               px + m - cx0:px + m - cx0 + rw * PX_HD]
        cl = classes_hd[py:py + rh * PX_HD, px:px + rw * PX_HD]
        moy = {k: a[cl == k].mean(axis=0) for k in range(4) if (cl == k).sum() > PX_HD * PX_HD}
        morceaux.append((px, py, a, cl, moy))
    # Teinte commune de chaque sol : moyenne des régions, pondérée par surface.
    cibles = {}
    for k in range(4):
        vals = [(mo[k], (cl == k).sum()) for _, _, _, cl, mo in morceaux if k in mo]
        cibles[k] = sum(v * n for v, n in vals) / sum(n for _, n in vals)

    # Chaque région recalée, posée sur une toile pleine carte.
    toiles = []
    for px, py, a, cl, moy in morceaux:
        ph, pw = a.shape[:2]
        t = np.zeros((H, W, 3), np.float32)
        t[py:py + ph, px:px + pw] = recale_teintes(a, cl, cibles, moy)
        toiles.append(t)
    # Coutures « image quilting » plutôt qu'un fondu : un fondu superpose deux
    # versions et laisse des objets fantômes à demi-opacité. Les objets de la
    # maquette (houppiers, toit, rochers) sont élargis de 8 px et évités.
    obstacles = np.asarray(Image.fromarray(((classes_hd < 0) * 255).astype(np.uint8))
                           .filter(ImageFilter.MaxFilter(17))) > 0
    bx0, bx1 = REGIONS[1][0] * PX_HD, (REGIONS[0][0] + REGIONS[0][2]) * PX_HD
    by0, by1 = REGIONS[2][1] * PX_HD, (REGIONS[0][1] + REGIONS[0][3]) * PX_HD
    maquette = np.asarray(Image.open(DOSSIER / "plan_hd.png").convert("RGB"),
                          np.float32)[m:m + H, m:m + W]
    haut = recoud(toiles[0], toiles[1], bx0, bx1, obstacles, maquette)
    bas = recoud(toiles[2], toiles[3], bx0, bx1, obstacles, maquette)
    # Couture horizontale : même calcul sur les images transposées.
    carte = recoud(haut.transpose(1, 0, 2), bas.transpose(1, 0, 2), by0, by1,
                   obstacles.T, maquette.transpose(1, 0, 2)).transpose(1, 0, 2)
    carte = Image.fromarray(np.clip(carte, 0, 255).astype(np.uint8))
    carte.save(DOSSIER / f"brut_hd_{tag}.png")
    # Version à l'échelle du plan (32 px/case) pour le contrôle d'alignement.
    carte.resize((data["width"] * data["tile"], data["height"] * data["tile"]),
                 Image.Resampling.BOX).save(DOSSIER / f"brut_{tag}.png")
    print(f"  brut_hd_{tag}.png  {W}x{H}")


# ---------------------------------------------------------------- contrôle

# Teintes de référence pour classer chaque case peinte (mesure grossière mais
# suffisante : on veut savoir si l'eau est peinte là où Poulpette ne peut pas
# aller, pas juger la couleur exacte).
TEINTES = {"Water": (30, 80, 180), "Shallow": (60, 190, 230),
           "Sand": (235, 205, 150), "Grass": (95, 175, 75), "Moss": (55, 118, 70)}
FAMILLE = {"Water": "Water", "Shallow": "Shallow", "Sand": "Sand", "Grass": "Grass",
           "Flower": "Grass", "Moss": "Moss", "Pontoon": None, "Boat": None, "House": None,
           "Door": None, "Rock": None, "Tree": None, "Reef": None}


def controle(nom: str) -> None:
    """Superpose la grille de collision et mesure l'accord case par case."""
    data = json.loads(GRILLE.read_text())
    w, h, t = data["width"], data["height"], data["tile"]
    noms = {int(k): v for k, v in data["legend"].items()}
    img = Image.open(DOSSIER / nom).convert("RGB").resize((w * t, h * t), Image.Resampling.BOX)
    a = np.asarray(img).astype(np.float32)

    bons: dict[str, list[int]] = {}
    for i, v in enumerate(data["tiles"]):
        attendu = FAMILLE.get(noms[v])
        if attendu is None:
            continue
        x, y = (i % w) * t, (i // w) * t
        moy = a[y + 4:y + t - 4, x + 4:x + t - 4].reshape(-1, 3).mean(axis=0)
        proche = min(TEINTES, key=lambda k: float(((moy - np.array(TEINTES[k])) ** 2).sum()))
        bons.setdefault(attendu, []).append(int(proche == attendu))

    if bons:
        total = sum(sum(v) for v in bons.values()) / sum(len(v) for v in bons.values())
        detail = "  ".join(f"{k} {100 * sum(v) / len(v):.0f}%" for k, v in bons.items())
        print(f"  {nom}  accord {100 * total:.0f}%   ({detail})")
    else:
        # Intérieur : pas de sols d'extérieur à mesurer, seul le calque compte.
        print(f"  {nom}  accord non mesuré (voir controle_{Path(nom).stem}.png)")

    # Calque : contour des cases solides (eau profonde, maison, rochers).
    calque = img.copy()
    d = ImageDraw.Draw(calque)
    for i, v in enumerate(data["tiles"]):
        n = noms[v]
        x, y = (i % w) * t, (i // w) * t
        if n in ("House", "Rock", "Tree", "Reef"):
            d.rectangle([x, y, x + t - 1, y + t - 1], outline=(255, 0, 0), width=2)
        elif n in ("Door", "Exit"):
            d.rectangle([x, y, x + t - 1, y + t - 1], outline=(255, 255, 0), width=2)
        elif n in ("Bed", "Workbench"):
            # Zones à toucher (sieste, établi), pas des obstacles
            d.rectangle([x, y, x + t - 1, y + t - 1], outline=(0, 220, 255), width=2)
        elif n == "Water":
            # Bord de l'eau profonde seulement, pour garder l'image lisible.
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                j = (i // w + dy) * w + (i % w + dx)
                if 0 <= i % w + dx < w and 0 <= i // w + dy < h and noms[data["tiles"][j]] != "Water":
                    d.rectangle([x, y, x + t - 1, y + t - 1], outline=(255, 60, 200), width=1)
                    break
    calque.save(DOSSIER / f"controle_{Path(nom).stem}.png")


# ------------------------------------------------------------------ retouche

RETOUCHES = {
    "herbe": "It is plain open grassy meadow: grass with tufts and a few tiny "
             "flowers, seamless, nothing standing on it. Change nothing else.",
    "sable": "It is plain sandy beach with a few small pebbles, seamless, nothing "
             "standing on it. Change nothing else.",
    "rivage": "It is the shoreline: sandy beach, white foam line and shallow "
              "turquoise water running continuously, seamless, nothing standing in "
              "it. Change nothing else.",
}
NEGATIF_RETOUCHE = ("tree, bush, rock, boulder, stone, house, cottage, hut, building, "
                    "object, shadow, text, blurry, flat colors")
# Ajouts : un objet de la grille que le modèle a oublié. Pas de pré-remplissage
# (l'indice de la maquette resté dans l'image guide la forme), denoise plus fort.
AJOUTS = {
    "bateau": ("At the end of the wooden pier, floating in the water, there is one small "
               "wooden rowing boat moored with a rope, planks and a little bench, seen "
               "from above. Change nothing else.",
               "text, people, characters, house, tree, rock, second pier, blurry, flat colors",
               0.85),
}


def retouche(tag: str, sorte: str, rects: list[tuple[int, int, int, int]], seed: int = 5) -> str:
    """Efface un objet inventé en ne régénérant que les cases désignées.

    `rects` : rectangles en cases (x0, y0, x1, y1, bornes exclues à droite et
    en bas), choisis en regardant l'image de contrôle. Chaque rectangle est
    d'abord rempli avec le morceau de sol voisin le plus uniforme (sinon le
    modèle, qui voit l'image, redessine l'objet ; et un aplat, il le prend
    pour un bâtiment à dessiner), puis raccordé par Qwen sous un masque de
    bruit à denoise modéré : hors du masque, l'image ressort inchangée.
    """
    data = json.loads(GRILLE.read_text())
    w, h, t = data["width"], data["height"], data["tile"]
    carte = np.asarray(Image.open(DOSSIER / f"brut_hd_{tag}.png").convert("RGB"), np.float32)
    style_nom = envoie(DOSSIER / f"style_crop_{CARTE}.png")
    marge = 3  # cases de contexte autour du rectangle
    for n, (x0, y0, x1, y1) in enumerate(rects):
        cx0, cy0 = max(0, x0 - marge), max(0, y0 - marge)
        cx1, cy1 = min(w, x1 + marge), min(h, y1 + marge)
        crop = carte[cy0 * PX_HD:cy1 * PX_HD, cx0 * PX_HD:cx1 * PX_HD].copy()
        rx0, ry0 = (x0 - cx0) * PX_HD, (y0 - cy0) * PX_HD
        rx1, ry1 = (x1 - cx0) * PX_HD, (y1 - cy0) * PX_HD
        # Morceau de sol voisin de même taille (à gauche, à droite, au-dessus,
        # en dessous) le plus uniforme : le moins de pixels sombres ou gris.
        rw_, rh_ = rx1 - rx0, ry1 - ry0
        voisins = [(ry0, rx0 - rw_), (ry0, rx1), (ry0 - rh_, rx0), (ry1, rx0)]
        voisins = [(y, x) for y, x in voisins
                   if 0 <= y and y + rh_ <= crop.shape[0] and 0 <= x and x + rw_ <= crop.shape[1]]

        def desordre(y: int, x: int) -> float:
            p = crop[y:y + rh_, x:x + rw_]
            lum = p @ np.array([0.299, 0.587, 0.114], np.float32)
            return float(lum.std() + 200 * (lum < 70).mean())
        plat = crop.copy()
        if sorte not in AJOUTS:
            vy, vx = min(voisins, key=lambda v: desordre(*v))
            plat[ry0:ry1, rx0:rx1] = crop[vy:vy + rh_, vx:vx + rw_]
        masque = np.zeros(crop.shape[:2], np.uint8)
        masque[ry0:ry1, rx0:rx1] = 255
        masque_flou = np.asarray(Image.fromarray(masque).filter(ImageFilter.GaussianBlur(PX_HD / 6)),
                                 np.float32)[:, :, None] / 255
        chemin = DOSSIER / f"retouche_{n}.png"
        Image.fromarray(plat.astype(np.uint8)).save(chemin)
        chemin_m = DOSSIER / f"retouche_{n}_masque.png"
        Image.fromarray(masque).convert("RGB").save(chemin_m)

        texte, negatif, denoise = AJOUTS.get(sorte, (RETOUCHES.get(sorte), NEGATIF_RETOUCHE, 0.55))
        prompt = ("Image 1 is a small part of a finished cozy pixel art video game map in "
                  "the style of image 2, Stardew Valley like, three-quarter top-down view. "
                  + texte)
        wf = graphe(envoie(chemin), style_nom, seed, 24, 4.0, denoise, False, prompt, negatif)
        wf["15"] = {"class_type": "LoadImageMask", "inputs": {"image": envoie(chemin_m), "channel": "red"}}
        wf["16"] = {"class_type": "SetLatentNoiseMask", "inputs": {"samples": ["8", 0], "mask": ["15", 0]}}
        wf["11"]["inputs"]["latent_image"] = ["16", 0]
        debut = time.time()
        sortie = Image.open(BytesIO(execute(wf))).convert("RGB").resize(
            (crop.shape[1], crop.shape[0]), Image.Resampling.LANCZOS)
        neuf = np.asarray(sortie, np.float32)
        carte[cy0 * PX_HD:cy1 * PX_HD, cx0 * PX_HD:cx1 * PX_HD] = crop * (1 - masque_flou) + neuf * masque_flou
        print(f"  retouche {sorte} ({x0},{y0})-({x1},{y1})  ({time.time() - debut:.0f} s)")

    nouveau = f"{tag}r"
    img = Image.fromarray(np.clip(carte, 0, 255).astype(np.uint8))
    img.save(DOSSIER / f"brut_hd_{nouveau}.png")
    img.resize((w * t, h * t), Image.Resampling.BOX).save(DOSSIER / f"brut_{nouveau}.png")
    print(f"  -> brut_hd_{nouveau}.png")
    return nouveau


# --------------------------------------------------------------- pixelisation

def carte_nette(chemin: Path, px_case: int, couleurs: int = 256) -> Path:
    """Carte livrée à la résolution du dessin d'origine (48 px/case pour une
    île, 96 pour la maison), au lieu de 32 px/case.

    Réduite à 32 px/case puis agrandie ~3,3 fois sur un téléphone, la carte
    montrait de gros blocs aux bords doux : un aspect pâteux. À sa résolution
    d'origine, le jeu l'agrandit moitié moins et les détails restent fins.
    Palette de 256 couleurs sans tramage : le PNG reste léger.
    """
    data = json.loads(GRILLE.read_text())
    img = Image.open(chemin).convert("RGB")
    img = img.resize((data["width"] * px_case, data["height"] * px_case), Image.Resampling.LANCZOS)
    q = img.quantize(colors=couleurs, method=Image.Quantize.FASTOCTREE, kmeans=4,
                     dither=Image.Dither.NONE)
    sortie = chemin.with_name(chemin.stem.replace("brut_hd", "net") + f"_{px_case}.png")
    q.save(sortie, optimize=True)
    print(f"  {sortie.name}  {q.width}x{q.height}, {sortie.stat().st_size // 1024} Ko")
    return sortie


def pixel(chemin: Path, facteur: int = 2, couleurs: int = 64) -> Path:
    """Donne une vraie grille de pixels à une sortie de diffusion.

    Réduction par moyenne de blocs (chaque pixel final = un bloc facteur x
    facteur), puis palette limitée sans tramage. Le jeu l'affichera agrandie
    au plus proche voisin : un pixel de la carte = `facteur` unités monde.
    """
    img = Image.open(chemin).convert("RGB")
    petit = img.resize((img.width // facteur, img.height // facteur), Image.Resampling.BOX)
    # Octree + affinage k-means, et non median cut : ce dernier répartit la
    # palette au prorata des surfaces, donc l'herbe, l'eau et le sable
    # raflent tout et le toit rouge ressort brun, les rochers beiges.
    q = petit.quantize(colors=couleurs, method=Image.Quantize.FASTOCTREE,
                       kmeans=4, dither=Image.Dither.NONE).convert("RGB")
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
    elif cmd == "regions":
        # regions <graine> <lightning 0|1> [indices...]
        regions(int(sys.argv[2]), sys.argv[3] == "1",
                [int(s) for s in sys.argv[4:]] or list(range(len(REGIONS))))
    elif cmd == "unique":
        # unique <graine> [px par case] [denoise]
        unique(int(sys.argv[2]), int(sys.argv[3]) if len(sys.argv) > 3 else 48,
               denoise=float(sys.argv[4]) if len(sys.argv) > 4 else 1.0)
    elif cmd == "carte_nette":
        # carte_nette <brut_hd.png> <px par case>   (48 pour une île, 96 pour la maison)
        carte_nette(DOSSIER / sys.argv[2], int(sys.argv[3]))
    elif cmd == "retouche":
        # retouche <tag> <herbe|sable|rivage|bateau> x0,y0,x1,y1 [...]
        #   ex. retouche U48_11 herbe 24,6,27,10   (CARTE=dodo pour une autre carte)
        retouche(sys.argv[2], sys.argv[3],
                 [tuple(int(v) for v in r.split(",")) for r in sys.argv[4:]])
    elif cmd == "assemble":
        # assemble <nom> [graine de chaque région, ex. Q11 Q202 Q11 Q202]
        assemble(sys.argv[2], sys.argv[3:] or None)
    elif cmd == "controle":
        for f in sys.argv[2:]:
            controle(f)
    elif cmd == "pixel":
        pixel(DOSSIER / sys.argv[2], *(int(a) for a in sys.argv[3:5]))
    else:
        raise SystemExit(__doc__)
