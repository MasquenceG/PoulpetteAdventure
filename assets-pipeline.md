# 🎨 Générer les assets pixel art en local (RTX 5080)

> **Ce document décrit l'INSTALLATION du générateur.**
> Une fois la pile en place, le mode d'emploi au quotidien est dans
> **[pixel-generator.md](pixel-generator.md)** : commandes, écriture des
> prompts, réglages de `repixel`, palette partagée, livraison dans le dépôt.

Guide de mise en place de la chaîne de génération d'assets pour PoulpetteAdventure :
**100 % local, 100 % gratuit**, piloté depuis **Claude Desktop**.

> ⚠️ **Ce guide prépare la Beta (itération 3).** En pre-Alpha et Alpha, le jeu
> reste en placeholders géométriques — ne remplace aucun carré par un sprite
> avant que la boucle de jeu soit figée.

## Vue d'ensemble

```
Claude Desktop ──(MCP)──► ComfyUI ──► image "style pixel art" (1024×1024)
                                            │
                                            ▼
                            post-traitement : quantification + grille
                                            │
                                            ▼
                          vrai sprite 32×32 ──► spritesheet ──► src/assets/
```

Le point clé, souvent raté : **une IA ne produit pas du vrai pixel art.** Elle
produit une image *qui ressemble* à du pixel art, avec des pixels flous et des
centaines de couleurs. L'étape de post-traitement n'est pas optionnelle, c'est
elle qui fabrique l'asset final.

---

## Étape 1 — Préparer la machine ⚠️ (l'étape qui fait échouer tout le monde)

Ta RTX 5080 est une **Blackwell**, identifiant de calcul `sm_120`. C'est le
piège n°1 : **les versions stables de PyTorch ne contiennent pas les noyaux
sm_120**. Tu obtiendrais une erreur du type « no kernel image is available for
execution on the device », ou un plantage silencieux.

Il te faut :

1. **Pilote NVIDIA récent** (les plus récents disponibles pour la série 50).
2. **Python 3.11 ou 3.12** (évite 3.13, plusieurs dépendances traînent encore).
3. **PyTorch avec CUDA 12.8 minimum** — en pratique une build *nightly* :
   ```powershell
   pip install --pre torch torchvision torchaudio --index-url https://download.pytorch.org/whl/nightly/cu128
   ```
   *(Vérifie sur le site de PyTorch quelle est la branche CUDA courante pour
   Blackwell au moment où tu installes : elle a bougé de cu128 vers cu130.)*
4. **N'installe PAS `xformers`.** Il est incompatible avec les builds nightly
   Blackwell et casse silencieusement l'environnement. ComfyUI fonctionne très
   bien sans, via l'attention native de PyTorch (SDPA).

**Vérification :**
```python
python -c "import torch; print(torch.__version__, torch.cuda.is_available(), torch.cuda.get_device_name(0))"
```
Tu dois voir ta 5080 et `True`. Si c'est `False`, inutile d'aller plus loin.

💡 Si l'installation manuelle te rebute, il existe des paquets Windows
préconfigurés pour Blackwell (cherche « ComfyUI Blackwell Windows ») — mais
lis toujours ce qu'un script installe avant de le lancer.

---

## Étape 2 — Installer ComfyUI

**ComfyUI** est l'interface node-based de référence pour Stable Diffusion en
local. On le préfère à Automatic1111 ici parce qu'un *workflow* ComfyUI est un
fichier JSON : reproductible, versionnable, et pilotable par une API — donc par
Claude Desktop.

1. Récupère ComfyUI (dépôt `comfyanonymous/ComfyUI`) et installe ses dépendances
   **après** avoir installé le bon PyTorch (étape 1), sinon il réinstallera une
   version stable par-dessus.
2. Lance-le : il écoute par défaut sur `http://127.0.0.1:8188`.
3. Installe **ComfyUI-Manager** : il te permettra d'ajouter des nodes
   personnalisés sans toucher au disque à la main.

Avec 16 Go de VRAM sur la 5080, tu es confortable : SDXL tourne largement, et
Flux passe en `fp8` sans difficulté.

---

## Étape 3 — Choisir modèle et LoRA

Deux familles, deux compromis. **Je recommande de commencer par SDXL.**

| | **SDXL + LoRA pixel art** ✅ recommandé | **Flux.1-dev + LoRA** |
| --- | --- | --- |
| VRAM | ~8 Go, très rapide | ~12-16 Go en fp8, plus lent |
| Qualité pixel | Excellente avec un bon LoRA | Souvent plus « propre » |
| Cohérence de style | Bonne avec seed fixe | Très bonne |
| **Licence** | permissive | **`dev` = non commercial** ⚠️ |

**La licence est un vrai sujet** : Flux.1-**dev** est sous licence non
commerciale. Tant que Poulpette Adventure reste un projet personnel gratuit, ce
n'est pas bloquant — mais si tu envisages un jour de le vendre ou de le publier
avec de la pub, reste sur SDXL et vérifie la licence de chaque LoRA (elles sont
indiquées sur Civitai, et elles varient d'un modèle à l'autre).

**LoRA à essayer** (sur [Civitai](https://civitai.com), gratuits) :

- **Pixel Art XL** — le classique SDXL, polyvalent, très bonne base.
- **Pixel Art Diffusion XL / Sprite Shaper** — checkpoint SDXL dédié aux sprites.
- **Top-Down Pixel Art** — pertinent pour nos tuiles et notre vue de dessus.
- **Pixel Art Spritesheet – 4-Walk Small** — 🎯 le plus intéressant pour nous :
  entraîné sur des personnages **32×32 avec frames de marche**, exactement notre
  grille.
- **16-bit Pixel Art SDXL** — palette limitée façon SNES, proche de l'esprit
  Stardew Valley.

Range-les dans `ComfyUI/models/loras/`, les checkpoints dans
`ComfyUI/models/checkpoints/`.

---

## Étape 4 — Brancher Claude Desktop sur ComfyUI (MCP)

C'est ce qui te permet de dire à Claude *« génère-moi Poulpette de face »* au
lieu de cliquer dans des nodes.

1. Choisis un **serveur MCP ComfyUI**. Plusieurs existent et sont maintenus :
   - `Nikolaibibo/claude-comfyui-mcp` — templates prêts (SDXL, Flux, img2img),
     suivi de progression, gestion des modèles et LoRA. Bon point de départ.
   - `Peleke/comfyui-mcp` — plus minimaliste.
   - Il existe aussi un MCP officiel côté Comfy, mais **orienté cloud** : ce
     n'est pas ce qu'on veut ici, on reste en local.
2. Ajoute-le dans la configuration de Claude Desktop
   (`Réglages → Développeur → Modifier la configuration`), qui ouvre
   `claude_desktop_config.json` :
   ```json
   {
     "mcpServers": {
       "comfyui": {
         "command": "python",
         "args": ["-m", "chemin_du_serveur_mcp"],
         "env": { "COMFYUI_URL": "http://127.0.0.1:8188" }
       }
     }
   }
   ```
   *(La commande exacte dépend du serveur choisi — suis son README, la clé est
   de lui indiquer l'URL locale de ComfyUI.)*
3. Redémarre Claude Desktop. ComfyUI doit tourner **avant** que tu demandes une
   génération.

⚠️ Un serveur MCP exécute du code sur ta machine : n'installe que des projets
dont tu as regardé le dépôt.

---

## Étape 4 bis — Travailler en local avec Claude Code

Les sessions Claude Code lancées depuis le web (comme celles qui ont construit
les itérations Alpha) tournent dans un **conteneur cloud éphémère** : elles
n'ont accès ni à ton GPU, ni à ton disque, ni à ton ComfyUI. Pour la phase
assets, il faut donc travailler **depuis ta machine**.

**Claude Code s'installe en local** — application desktop Windows, ou CLI dans
un terminal. Ensuite :

```bash
git clone https://github.com/MasquenceG/PoulpetteAdventure.git
cd PoulpetteAdventure
npm install
```

Une session locale **récupère automatiquement tout le contexte du projet**,
parce qu'il est versionné dans le dépôt : `CLAUDE.md` (règles et architecture),
`.claude/agents/` (dont `pixel-artist`), `ROADMAP.md`, et ce guide. Elle ne se
souviendra pas des conversations passées, mais elle connaîtra le projet.

**Répartition des rôles** pendant la phase assets :

| Outil | Ce qu'il fait bien |
| --- | --- |
| **Claude Desktop** + MCP ComfyUI | générer et itérer sur les images en conversant, voir le résultat |
| **Claude Code en local** | lancer le post-traitement, ranger les sprites, coder l'animation, committer |

En pratique, on utilise les deux : Desktop pour produire, Code pour intégrer.

---

## Étape 5 — Le post-traitement (l'étape qui fait le vrai pixel art)

C'est l'étape la plus importante, et la plus négligée.

**L'ordre des opérations compte** : il faut **quantifier la palette à la
résolution d'origine, PUIS réduire la taille**. Fait dans ce sens, le bruit de
rendu de l'IA se moyenne à l'intérieur de chaque bloc et les bords du sprite
sortent nets. Fait dans l'autre sens (réduire puis quantifier), on obtient des
contours sales et des pixels baveux.

Trois options, de la plus simple à la plus contrôlée :

1. **Outils web** (gratuits, traitement dans le navigateur, rien n'est envoyé
   sur un serveur) : pratiques pour tester rapidement. Cherche un convertisseur
   qui propose **taille de grille + nombre de couleurs + dithering**.
2. **Aseprite** : la référence du pixel art. Payant sur Steam, mais
   **compilable gratuitement depuis les sources** (sa licence l'autorise pour un
   usage personnel). Indispensable dès qu'il faut retoucher une frame à la main
   — et il en faudra.
3. **Un script local** (ma recommandation à terme) : reproductible, versionné
   dans le dépôt, applique toujours la **même palette** à tous les assets. C'est
   ce qui garantit l'unité visuelle du jeu.

> 💬 Dis-le-moi et je t'écris ce script (sans dépendance, comme
> `scripts/generate-icons.mjs`) : il prendra une image générée et sortira un PNG
> 32×32 aligné sur la grille, avec la palette partagée du projet.

---

## Étape 6 — Ce que le jeu attend

Contraintes techniques à respecter, sinon l'intégration coûtera cher (elles sont
détaillées dans `.claude/agents/pixel-artist.md`) :

- **Tuiles : 32×32 pixels** (constante `TILE` du moteur).
- **Personnages** : tenant dans ~32×32, marge admise pour les animations amples.
- **Animations en spritesheets horizontales**, frames de taille fixe :
  marche (4 directions), attaque, manger, repos. **4 à 6 frames** par animation.
- **PNG avec transparence**, sans anti-aliasing.
- **Palette limitée et partagée** entre tous les assets : c'est ce qui fait
  qu'un jeu « tient ensemble » visuellement, bien plus que la qualité d'un
  sprite isolé.
- **Poids** : le jeu est une PWA hors ligne — regrouper en atlas plutôt que
  multiplier les fichiers.

Ordre de remplacement conseillé, un lot à la fois (jamais tout d'un coup) :
1. Poulpette (marche 4 directions) — c'est elle qu'on regarde le plus.
2. Tileset de l'île des Guilis (herbe, sable, eau, fleurs).
3. Monstres, puis PNJ.
4. Décor (maison, ponton, bateau), puis interface.

---

## Plan de test rapide (30 minutes)

Avant d'investir des heures, valide la chaîne de bout en bout :

1. Installe PyTorch nightly + ComfyUI, vérifie que la 5080 est bien détectée.
2. Télécharge **un** LoRA pixel art SDXL.
3. Génère une seule image, prompt du type :
   *« top-down pixel art sprite of a cute white octopus character, 32x32,
   limited palette, transparent background, Stardew Valley style »*
   — avec une **seed fixe** (note-la : c'est ce qui rendra le style reproductible).
4. Passe-la dans un convertisseur pixel art : palette 16 couleurs, sortie 32×32.
5. Regarde le résultat **à taille réelle sur ton téléphone**, pas zoomé sur ton
   écran PC. C'est le seul test qui compte.

Si l'étape 5 est convaincante, la chaîne est bonne et on peut industrialiser.
Sinon, on ajuste le LoRA ou le prompt avant d'aller plus loin.

---

## Solutions de repli

- **Packs d'assets libres** (itch.io, OpenGameArt, licences CC0) retouchés pour
  coller au style : souvent plus rapide et plus cohérent qu'une génération, et
  c'est une base tout à fait honorable.
- **API en ligne à quota gratuit** si la génération locale déçoit.

La décision se prend au début de l'itération 3, avec l'agent `pixel-artist`.

---

## Sources

- [ComfyUI — support des GPU série 50 (Blackwell)](https://github.com/Comfy-Org/ComfyUI/discussions/6643)
- [ComfyUI sur GPU Blackwell : pourquoi sm_120 échoue](https://lilting.ch/en/articles/comfyui-blackwell-gpu-compatibility)
- [PyTorch Forums — compatibilité RTX 5080](https://discuss.pytorch.org/t/compatibility-issue-between-pytorch-and-nvidia-geforce-rtx-5080/222981)
- [Serveur MCP ComfyUI pour Claude Desktop](https://lobehub.com/mcp/nikolaibibo-claude-comfyui-mcp)
- [Civitai — Pixel Art Spritesheet 4-Walk Small (32×32)](https://civitai.com/models/2356302/pixel-art-spritesheet-4-walk-small)
- [Civitai — Top-Down Pixel Art LoRA](https://civitai.com/models/1154239/top-down-pixel-art-flux-lora)
- [Conversion en vrai pixel art : quantifier avant de réduire](https://sorceress.games/blog/how-to-convert-an-image-to-pixel-art-free-game-ready)
