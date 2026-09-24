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

import numpy as np
from PIL import Image

import grille as grille_mod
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


# Personnages sans photo : décrits en texte, dessinés dans le style de
# Poulpette (image 1 = son concept validé) pour que toute la troupe aille
# ensemble. Descriptions tirées de GAME_DESIGN.md.
PERSOS = {
    "marmotte": "a big chubby cheerful marmot, the island's baker: round plump body with "
                "warm brown fur and a lighter cream belly, small round ears, rosy cheeks, "
                "a big happy smile with two little front teeth, a white baker's apron "
                "dusted with flour and a small white baker's hat, holding a wooden "
                "rolling pin",
    "chouette": "a small round pink owl who loves to sing: soft pink feathers with a "
                "lighter pink belly, two little tufts on top of the head, big gentle "
                "eyes half closed with joy, a tiny yellow beak open in a happy song, "
                "short little wings, two small musical notes floating next to her",
    "chat": "a small mischievous cat: chubby grey tabby cat with darker stripes, "
            "white paws and muzzle, big round eyes, a playful cheeky grin, tail up",
    "crabe": "a small round orange crab: chubby orange shell, two big raised pincers, "
             "cute eyes on short stalks, little legs, a determined but cute look",
}
PROMPT_PERSO = (
    "Create a small cute video game character sprite: {desc}. Cozy Stardew Valley "
    "pixel art with the warm colors of image 1: bold clean dark pixel outlines, soft "
    "simple shading, big round shiny black eyes with a white highlight, cute chibi "
    "proportions with a big head and a small round body, friendly and adorable. "
    "Full body, three-quarter top-down view, facing the viewer, centered, alone on a "
    "plain flat light grey background. No text, no shadow, no other objects."
)
NEGATIF_PERSO = (
    "octopus, tentacles, photo, photorealistic, 3d render, scary, creepy, sharp teeth, "
    "angry, text, watermark, multiple characters, scenery, background, blurry"
)


def concept_texte(nom: str, seeds: list[int]) -> None:
    """Concept d'un personnage décrit en texte, dans le style des cartes.

    Seule la carte sert de référence (image 1). Donner aussi le concept de
    Poulpette faisait recopier ses tentacules : la première marmotte était un
    poulpe coiffé d'une toque. Le style de Poulpette passe par le texte.
    """
    style_nom = envoie(DOSSIER / "style_perso.png")
    prompt = PROMPT_PERSO.format(desc=PERSOS[nom])
    for seed in seeds:
        debut = time.time()
        wf = graphe_concept(style_nom, style_nom, prompt, NEGATIF_PERSO, seed)
        for n in ("6", "7"):
            del wf[n]["inputs"]["image2"]
        del wf["5"]
        brut = execute(wf)
        sortie = DOSSIER / f"{nom}_concept_{seed}.png"
        Image.open(BytesIO(brut)).save(sortie)
        rgba = Image.open(sortie).convert("RGBA")
        fond = Image.new("RGBA", rgba.size, (95, 175, 75, 255))
        Image.alpha_composite(fond, rgba).convert("RGB").save(DOSSIER / f"{nom}_concept_{seed}_apercu.png")
        print(f"  {sortie.name}  ({time.time() - debut:.0f} s)")


# Objets : icônes du Sac (item_*) et ressources posées sur les cartes (node_*).
# Descriptions tirées de GAME_DESIGN.md et des dialogues (« la cassonade rose
# sent la barbe à papa »).
OBJETS = {
    "item_coquillage": "a pretty fan-shaped scallop seashell, cream and peach with soft pink "
                       "stripes and a little shine",
    "item_beignet": "a Guili doughnut: one round fluffy golden fried beignet dusted with white "
                    "powdered sugar, with a drizzle of pink sugar glaze on top",
    "item_cassonade": "a small heap of sparkling pink sugar crystals, like pink candy crystals "
                      "glittering, with a few tiny sparkles",
    "node_huitre": "a small oyster bank on wet sand: three closed grey-blue oysters with rough "
                   "ridged shells stacked together, a tiny glint of light, seen from above at a "
                   "three-quarter angle",
    "node_cassonade": "a small magical sugar plant growing from soft green moss: a little green "
                      "sprout with round leaves carrying sparkling pink crystal sugar buds, seen "
                      "from above at a three-quarter angle",
}
PROMPT_OBJET = (
    "Create one small video game item sprite: {desc}. Cozy Stardew Valley pixel art "
    "with the warm colors of image 1: bold clean dark pixel outlines, soft simple "
    "shading, a small bright highlight, chunky and readable at a very small size. "
    "Centered, alone, on a plain flat light grey background. No text, no shadow, no "
    "character, no other objects."
)
NEGATIF_OBJET = (
    "character, face, eyes, text, watermark, frame, border, scenery, background, "
    "multiple objects, photo, photorealistic, 3d render, blurry"
)


def concept_objet(nom: str, seeds: list[int]) -> None:
    """Concepts d'un objet, dans le style des cartes (carte seule en référence)."""
    style_nom = envoie(DOSSIER / "style_perso.png")
    prompt = PROMPT_OBJET.format(desc=OBJETS[nom])
    for seed in seeds:
        debut = time.time()
        wf = graphe_concept(style_nom, style_nom, prompt, NEGATIF_OBJET, seed)
        for n in ("6", "7"):
            del wf[n]["inputs"]["image2"]
        del wf["5"]
        brut = execute(wf)
        sortie = DOSSIER / f"{nom}_concept_{seed}.png"
        Image.open(BytesIO(brut)).save(sortie)
        print(f"  {sortie.name}  ({time.time() - debut:.0f} s)")


def icone_nette(nom: str, concept_png: Path) -> None:
    """Icône d'une seule frame à la résolution native du dessin, cadre carré.

    Le détourage ne voit pas les trous (celui d'un beignet garde le fond gris) :
    tout pixel de la couleur exacte du fond, lue dans un coin de l'image
    d'origine, devient transparent, même à l'intérieur du dessin.
    """
    nat = natif(concept_png)
    fond_rgb = np.asarray(Image.open(concept_png).convert("RGB"), np.int16)[4, 4]
    a = np.asarray(nat).copy()
    ecart = np.abs(a[:, :, :3].astype(np.int16) - fond_rgb).max(axis=2)
    # Seulement les zones d'au moins 12 pixels (un trou) : des grains de sucre
    # glace isolés ont presque la couleur du fond et doivent rester.
    from scipy import ndimage
    zones, n = ndimage.label(ecart <= 10)
    tailles = ndimage.sum(np.ones_like(zones), zones, index=np.arange(1, n + 1))
    for k, taille in enumerate(tailles, 1):
        if taille >= 12:
            a[zones == k, 3] = 0
    nat = Image.fromarray(a)
    cote = max(nat.size) + 2  # un pixel de marge autour
    carre = Image.new("RGBA", (cote, cote), (0, 0, 0, 0))
    carre.alpha_composite(nat, ((cote - nat.width) // 2, (cote - nat.height) // 2))
    palette = carre.convert("RGB").quantize(colors=32, method=Image.Quantize.FASTOCTREE, kmeans=4)
    rgb = carre.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB")
    rgb.putalpha(carre.getchannel("A"))
    rgb.save(DOSSIER / f"{nom}.png")
    fond = Image.new("RGBA", rgb.size, (40, 50, 90, 255))
    Image.alpha_composite(fond, rgb).resize((cote * 8, cote * 8), Image.Resampling.NEAREST) \
        .convert("RGB").save(DOSSIER / f"apercu_{nom}.png")
    print(f"  {nom}.png  {cote}x{cote}")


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


# Animations par transformation de la vue validée : (étirement x, étirement y,
# décalage vertical en fraction de hauteur, inclinaison en degrés[, décalage
# horizontal en fraction de taille]) par frame. Un poulpe qui avance en
# rebondissant : écrasé à l'appui, étiré en l'air.
ANIMS = {
    "walk": [(1.00, 1.00, 0.00, 0), (0.94, 1.08, -0.07, 0), (1.00, 1.00, 0.00, 0), (1.08, 0.92, 0.00, 0)],
    "idle": [(1.00, 1.00, 0.00, 0), (1.01, 0.985, 0.00, 0), (1.02, 0.97, 0.00, 0), (1.01, 0.985, 0.00, 0)],
    "attack": [(1.10, 0.88, 0.00, 0), (0.90, 1.12, -0.05, -12), (1.05, 0.97, 0.00, 8), (1.00, 1.00, 0.00, 0)],
    # Vers le haut (vue de dos) : ramassée, puis bond étiré vers l'avant
    "attack_up": [(1.10, 0.88, 0.00, 0), (0.88, 1.14, -0.10, 0), (1.04, 0.96, -0.03, 0), (1.00, 1.00, 0.00, 0)],
    # De côté (profil vers la droite) : recul, fente penchée vers l'avant, retour.
    # Étirement horizontal modéré : le cadre de 48 px doit contenir la fente.
    "attack_side": [(1.06, 0.92, 0.00, 0, -0.05), (1.10, 0.94, -0.02, -10, 0.07),
                    (1.04, 0.97, 0.00, -4, 0.03), (1.00, 1.00, 0.00, 0, 0.00)],
    "dash": [(0.86, 1.16, -0.03, 0), (0.80, 1.22, -0.06, 0), (0.86, 1.16, -0.03, 0), (0.95, 1.05, 0.00, 0)],
    # PNJ : la chouette se balance en chantant
    "chante": [(1.00, 1.00, 0.00, -5), (1.01, 0.99, -0.02, 0), (1.00, 1.00, 0.00, 5), (1.01, 0.99, -0.02, 0)],
}

# Poulpette : planche -> (vue, animation). Les autres personnages n'ont qu'une vue.
SORTIES_POULPETTE = {
    "walk_down": ("down", "walk"), "walk_up": ("up", "walk"), "walk_side": ("side", "walk"),
    "idle": ("down", "idle"), "attack": ("down", "attack"), "attack_up": ("up", "attack_up"),
    "attack_side": ("side", "attack_side"), "dash": ("down", "dash"),
}

# PNJ et monstres : (fichier du jeu, animation, cadre, taille, ligne du bas).
# Le moteur centre la frame sur le cercle de collision : bas = cadre/2 + rayon,
# et la taille ne doit pas dépasser `bas` (sinon le personnage est poussé vers
# le bas du cadre) : d'où des cadres larges pour les grands personnages.
PLANCHES_UNIQUES = {
    "marmotte": ("npc_marmotte", "idle", 80, 50, 52),    # « Grosse » : la plus grande (rayon 12)
    "chouette": ("npc_chouette", "chante", 64, 38, 44),  # « Petite » (rayon 12)
    "chat": ("monster_chat", "walk", 48, 32, 35),        # rayon 11
    "crabe": ("monster_crabe", "walk", 48, 30, 34),      # rayon 10
}


def natif(chemin: Path) -> Image.Image:
    """Vue à la résolution native de son dessin : une couleur par vrai pixel."""
    im = Image.open(chemin).convert("RGBA")
    nat = grille_mod.extrait(im, *grille_mod.grille(im, pmin=6, pmax=30))
    nat.putalpha(nat.getchannel("A").point(lambda a: 255 if a >= 128 else 0))
    return nat.crop(nat.getbbox())


def planche_nette(vues: dict[str, Path], cadre: int = 48, taille: int = 40, bas: int = 38,
                  couleurs: int = 32, prefixe: str = "poulpette_",
                  sorties: dict[str, tuple[str, str]] | None = None) -> int:
    """Comme `planche`, mais à la résolution native du dessin : nette.

    `cadre`, `taille` et `bas` restent en unités monde ; la planche sort à
    `r` pixels par unité, r = taille native de la vue de face / `taille`. Le
    jeu la dessine à `cadre` unités (drawWidth/drawHeight de Sprites.ts), et le
    canvas l'agrandit sans lissage. Toutes les déformations se font au plus
    proche voisin : aucune couleur mélangée, donc aucun flou. Renvoie le cadre
    natif en pixels.
    """
    sources = {nom: natif(chemin) for nom, chemin in vues.items()}
    r = max(sources["down"].size) / taille
    cible = max(sources["down"].size)
    for nom, im in sources.items():
        if nom != "down" and max(im.size) != cible:
            f = cible / max(im.size)
            sources[nom] = im.resize((round(im.width * f), round(im.height * f)), Image.Resampling.NEAREST)
    cadre_n, bas_n = round(cadre * r), round(bas * r)
    palette = sources["down"].convert("RGB").quantize(colors=couleurs, method=Image.Quantize.FASTOCTREE, kmeans=4)

    def frame(src: Image.Image, sx: float, sy: float, dy: float, angle: float,
              dx: float = 0.0) -> Image.Image:
        im = src.resize((max(1, round(src.width * sx)), max(1, round(src.height * sy))),
                        Image.Resampling.NEAREST)
        if angle:
            im = im.rotate(angle, resample=Image.Resampling.NEAREST, expand=True)
        m = cadre_n
        large = Image.new("RGBA", (cadre_n + 2 * m, cadre_n + 2 * m), (0, 0, 0, 0))
        x = (cadre_n - im.width) // 2 + round(dx * taille * r)
        y = round(bas_n - im.height + dy * taille * r)
        large.alpha_composite(im, (x + m, max(0, y) + m))
        toile = large.crop((m, m, m + cadre_n, m + cadre_n))
        alpha = toile.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
        rgb = toile.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB")
        rgb.putalpha(alpha)
        return rgb

    for nom, (vue_nom, anim) in (sorties or SORTIES_POULPETTE).items():
        feuille = Image.new("RGBA", (cadre_n * 4, cadre_n), (0, 0, 0, 0))
        for i, params in enumerate(ANIMS[anim]):
            feuille.alpha_composite(frame(sources[vue_nom], *params), (i * cadre_n, 0))
        chemin = DOSSIER / f"{prefixe}{nom}.png"
        feuille.save(chemin)
        fond = Image.new("RGBA", feuille.size, (95, 175, 75, 255))
        k = max(1, round(6 * cadre / cadre_n))
        Image.alpha_composite(fond, feuille).resize((feuille.width * k, feuille.height * k),
                                                   Image.Resampling.NEAREST) \
            .convert("RGB").save(DOSSIER / f"apercu_{prefixe}{nom}.png")
        print(f"  {chemin.name}  {feuille.width}x{feuille.height} (cadre natif {cadre_n}, dessiné à {cadre})")
    return cadre_n


def planche(vues: dict[str, Path], cadre: int = 48, taille: int = 40, bas: int = 38,
            couleurs: int = 24, prefixe: str = "poulpette_",
            sorties: dict[str, tuple[str, str]] | None = None) -> None:
    """Planches de sprites du jeu (4 frames horizontales) depuis les vues.

    `taille` : plus grande dimension du personnage en pixels ; `bas` : ligne du
    cadre où posent les tentacules. Le moteur centre la frame sur le cercle de
    collision (rayon 14) : bas = 24 + 14 met les tentacules au bas du cercle.
    Les transformations se font en grand (512 px) puis réduites : un pixel art
    déformé directement à 48 px se hacherait.
    """
    GRAND = 512
    k = GRAND / cadre
    sources = {}
    for nom, chemin in vues.items():
        im = Image.open(chemin).convert("RGBA")
        im = im.crop(im.getbbox())
        f = taille * k / max(im.size)
        sources[nom] = im.resize((round(im.width * f), round(im.height * f)), Image.Resampling.LANCZOS)
    # Palette commune, prise sur la vue de face : les planches restent assorties.
    face = sources["down"].resize((cadre, cadre), Image.Resampling.LANCZOS)
    palette = face.convert("RGB").quantize(colors=couleurs, method=Image.Quantize.FASTOCTREE, kmeans=4)

    def frame(src: Image.Image, sx: float, sy: float, dy: float, angle: float,
              dx: float = 0.0) -> Image.Image:
        im = src.resize((round(src.width * sx), round(src.height * sy)), Image.Resampling.LANCZOS)
        if angle:
            im = im.rotate(angle, resample=Image.Resampling.BICUBIC, expand=True)
        # Toile élargie d'une demi-toile de chaque côté : une fente qui déborde
        # du cadre est rognée au lieu de faire échouer alpha_composite.
        m = GRAND // 2
        large = Image.new("RGBA", (GRAND + 2 * m, GRAND + 2 * m), (0, 0, 0, 0))
        x = (GRAND - im.width) // 2 + round(dx * taille * k)
        y = round(bas * k - im.height + dy * taille * k)
        large.alpha_composite(im, (x + m, max(0, y) + m))
        toile = large.crop((m, m, m + GRAND, m + GRAND))
        petit = toile.resize((cadre, cadre), Image.Resampling.LANCZOS)
        # Alpha franc (pas de demi-transparence en pixel art) et palette commune
        alpha = petit.getchannel("A").point(lambda a: 255 if a >= 128 else 0)
        rgb = petit.convert("RGB").quantize(palette=palette, dither=Image.Dither.NONE).convert("RGB")
        rgb.putalpha(alpha)
        return rgb

    for nom, (vue_nom, anim) in (sorties or SORTIES_POULPETTE).items():
        feuille = Image.new("RGBA", (cadre * 4, cadre), (0, 0, 0, 0))
        for i, params in enumerate(ANIMS[anim]):
            feuille.alpha_composite(frame(sources[vue_nom], *params), (i * cadre, 0))
        chemin = DOSSIER / f"{prefixe}{nom}.png"
        feuille.save(chemin)
        # Aperçu x6 sur herbe, au plus proche voisin
        fond = Image.new("RGBA", feuille.size, (95, 175, 75, 255))
        Image.alpha_composite(fond, feuille).resize((cadre * 24, cadre * 6), Image.Resampling.NEAREST) \
            .convert("RGB").save(DOSSIER / f"apercu_{prefixe}{nom}.png")
        print(f"  {chemin.name}  {feuille.width}x{feuille.height}")


def planche_unique(perso: str, concept_png: Path) -> int:
    """Planche nette d'un PNJ ou d'un monstre, depuis sa seule vue de face."""
    fichier, anim, cadre, taille, bas = PLANCHES_UNIQUES[perso]
    return planche_nette({"down": concept_png}, cadre=cadre, taille=taille, bas=bas,
                         prefixe=fichier, sorties={"": ("down", anim)})


if __name__ == "__main__":
    if sys.argv[1] == "concept":
        concept(Path(sys.argv[2]), [int(s) for s in sys.argv[3:]] or [1])
    elif sys.argv[1] == "concept_objet":
        # concept_objet <item_coquillage|item_beignet|item_cassonade|node_huitre|node_cassonade> <graine>...
        concept_objet(sys.argv[2], [int(s) for s in sys.argv[3:]] or [1])
    elif sys.argv[1] == "icone_nette":
        # icone_nette <nom> <concept.png>
        icone_nette(sys.argv[2], Path(sys.argv[3]))
    elif sys.argv[1] == "concept_texte":
        # concept_texte <marmotte|chouette|chat|crabe> <graine>...
        concept_texte(sys.argv[2], [int(s) for s in sys.argv[3:]] or [1])
    elif sys.argv[1] == "vue":
        # vue <concept.png> <graine>...
        vue(Path(sys.argv[2]), [int(s) for s in sys.argv[3:]] or [1])
    elif sys.argv[1] == "planche_unique":
        # planche_unique <marmotte|chouette|chat|crabe> <concept.png>
        planche_unique(sys.argv[2], Path(sys.argv[3]))
    elif sys.argv[1] == "planche_nette":
        # planche_nette <face.png> <dos.png> <profil.png> [taille]  (Poulpette)
        planche_nette({"down": Path(sys.argv[2]), "up": Path(sys.argv[3]), "side": Path(sys.argv[4])},
                      taille=int(sys.argv[5]) if len(sys.argv) > 5 else 40)
    elif sys.argv[1] == "planche":
        # planche <face.png> <dos.png> <profil.png> [taille]
        planche({"down": Path(sys.argv[2]), "up": Path(sys.argv[3]), "side": Path(sys.argv[4])},
                taille=int(sys.argv[5]) if len(sys.argv) > 5 else 40)
