# API Lua d'Aseprite en mode batch : aide-mémoire

Aseprite 1.3.18.6, API 41, Lua 5.4 (opérateurs entiers `//`, `&`, `~`, `>>`
disponibles). Variante compilée sans interface (`LAF_BACKEND=none`) : tout ce
qui suit a été vérifié dans ce contexte. Documentation officielle :
https://www.aseprite.org/api/

## Lancer

```powershell
.\ase.ps1 lua mon_script.lua --out sortie cle=valeur src=C:\chemin\image.png
```

Dans le script :

| Valeur | Contenu |
| --- | --- |
| `app.params.out` | dossier de sortie dans le conteneur (le seul, avec `preview`, où l'on peut écrire) |
| `app.params.host_out` | le même dossier côté Windows (pour l'afficher à l'utilisateur) |
| `app.params.preview` / `host_preview` | `assets-src\.apercu` |
| `app.params.<clé>` | tes paramètres ; les chemins Windows sont déjà traduits en `/host/c/...` |

Squelette :

```lua
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  -- ...
  print("[ok] " .. app.params.host_out .. "\\resultat.png")
end)
```

## Ce qui marche

```lua
local spr = Sprite(48, 48, ColorMode.RGB)        -- un calque et une frame
local img = Image(48, 48, ColorMode.RGB)
local c = app.pixelColor.rgba(255, 128, 0, 255)  -- valeur de pixel (entier)
img:drawPixel(x, y, c) ; img:getPixel(x, y)
app.pixelColor.rgbaR(c) / rgbaG / rgbaB / rgbaA
spr:newCel(spr.layers[1], 1, img, Point(0, 0))   -- remplace le contenu d'un calque
local l = spr:newLayer() ; l.name = "decor"
spr:newEmptyFrame(2) ; spr.frames[2].duration = 0.125   -- secondes
local tag = spr:newTag(1, 4) ; tag.name = "walk" ; tag.aniDir = AniDir.PING_PONG
local pal = Palette(n) ; pal:setColor(i, Color{ r=, g=, b=, a= }) ; spr:setPalette(pal)
spr:saveAs(chemin .. ".aseprite")                -- garde calques, frames, tags
spr:saveCopyAs(chemin .. ".png")                 -- aplati ; .gif = animé avec durées
spr:close()
local s2 = app.open(chemin)                      -- png, gif, aseprite
local flat = Image(spr.width, spr.height, ColorMode.RGB) ; flat:drawSprite(spr, frame)
dst:drawImage(src, Point(x, y))
for it in img:pixels() do local v = it() end
app.useTool{ tool = "filled_ellipse", color = Color{ r=80, g=160, b=60 },
             points = { Point(4, 4), Point(27, 27) } }  -- aussi "line", "paint_bucket"
io.open(chemin, "r" / "w")                       -- autorisé
app.fs.isFile(chemin)
```

## Ce qui piège

- **Erreurs muettes** : certaines erreurs Lua font sortir Aseprite en code 255
  sans message. Toujours `px.run(function() ... end)` (ou `pcall` + `print`).
- **`os.exit` est désactivé** : pour sortir en erreur, `error("", 0)`.
- **`pc` de la bibliothèque est local** : dans un script, `app.pixelColor` ou `px.pc` (sinon « attempt to index a nil value (global 'pc') »).
- **Écriture** : uniquement dans `app.params.out` et `app.params.preview`. Les
  disques de l'hôte sont montés en lecture seule sous `/host/<lettre>/`.
- **Un appel de fonction au milieu d'une liste d'arguments** ne garde que sa
  première valeur (utile avec `gsub`) ; en dernière position, il les garde
  toutes : `string.format("%s %d", s:gsub(a, b))` passe le compte de `gsub`.
- **Performances** : ~1 million de `drawPixel` par seconde. Une carte
  1280×768 à deux calques se construit en ~2 s. Travaille dans des tables Lua
  (`px.canvas`) et ne crée l'`Image` qu'à la fin.
- **Coordonnées** : x vers la droite, y vers le **bas**. Un angle de 90° pointe
  vers le bas. Centre d'un pixel = `x + 0.5`.
- Pour enregistrer une `Image` seule, passe par un `Sprite` (`px.savePng`) :
  c'est la méthode vérifiée ici.
