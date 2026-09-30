-- PC de ChatChoux pose sur le bureau de l'AirBnb humide (prop_bureau_pc) :
-- genere prop_bureau_pc.pxs, 1 frame de 38x32, 1 pixel = 1 unite monde.
--
--   .\ase.ps1 lua assets-src\objets\bureau_pc\bureau_pc.lua --out assets-src\objets\bureau_pc map=assets-src\cartes\airbnb_humide\build\map_airbnb_humide.png
--   puis .\assets-src\build.ps1 -Filtre bureau_pc
--
-- PAS de marqueur @livrable : ce script ECRASE prop_bureau_pc.pxs. Une fois le
-- .pxs retouche a la main, ne plus le relancer.
--
-- Le bureau est peint VIDE dans map_airbnb_humide.png : le moteur pose ce
-- sprite dessus tant que pc_minecraft n'est pas dans le Sac
-- (Game.ts::drawPaintedMapOverlays, PC_DESK_PROP_DY). Sans indice visible,
-- un joueur ne comprend pas qu'il faut taper le bureau : l'ecran allume, un
-- monde de cubes facon Minecraft (ciel, soleil carre, nuage, herbe, terre,
-- pierre, un arbre, reticule au centre ; ni logo ni ecriture), attire l'oeil.
-- Petite tour a LED arc-en-ciel a gauche, clavier et souris devant.
--
-- Le cadre couvre la carte de x 349..386, y 50..81 : centre (368, 66) =
-- deskPickup (368, 80) remonte de 14. Plateau du bureau (airbnb_humide.lua) :
-- x 346..389, y 66..79 ; dossier de la chaise derriere, x 357..378, y 47..66.
-- L'ombre portee (1 px vers le bas a droite) est calculee sur les vrais
-- pixels du plateau (param map=).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local W, H = 38, 32
local OX, OY = 349, 50
local pc = px.pc

local PAL = {
  { "O", "#1a1d20", "contour" },
  { "1", "#1c1f24", "plastique noir : ombre" },
  { "2", "#2c3038", "plastique noir" },
  { "3", "#3e444e", "plastique noir : lumiere" },
  { "4", "#59616d", "plastique noir : reflet" },
  { "a", "#4f86d8", "ciel haut" },
  { "b", "#7aaaf0", "ciel" },
  { "c", "#a4c8f8", "ciel bas" },
  { "y", "#fff4a0", "soleil" },
  { "z", "#f0c840", "soleil : bord" },
  { "w", "#f4f8fc", "nuage, reticule" },
  { "g", "#3f8a2a", "herbe : ombre" },
  { "h", "#5cb838", "herbe" },
  { "i", "#8ada5a", "herbe : lumiere" },
  { "d", "#5a3a1e", "terre : ombre" },
  { "e", "#7a5230", "terre" },
  { "f", "#9a6c40", "terre : lumiere" },
  { "t", "#7c7c82", "pierre" },
  { "u", "#5e5e64", "pierre : ombre" },
  { "n", "#6a4a28", "tronc" },
  { "l", "#2f7a24", "feuilles : ombre" },
  { "m", "#48a034", "feuilles" },
  { "r", "#dcecff", "reflet de l'ecran" },
  { "5", "#f04a5a", "LED rouge" },
  { "6", "#f8c040", "LED jaune" },
  { "7", "#50d070", "LED verte" },
  { "8", "#50a0f0", "LED bleue" },
  { "v", "#c8ccd2", "touches" },
  { "x", "#9aa0a8", "touches : ombre" },
  { "p", "#86765a", "ombre sur le plateau clair" },
  { "q", "#6a5c44", "ombre sur le plateau sombre" },
}

local cv = px.canvas(W, H)
local function R(x0, y0, x1, y1, v) cv:rect(x0, y0, x1, y1, v) end

-- tour (x 2..8, y 8..27)
R(2, 8, 8, 27, "2"); R(2, 8, 8, 8, "4"); R(2, 9, 2, 27, "3"); R(8, 9, 8, 27, "1")
R(4, 11, 6, 11, "1"); R(4, 13, 6, 13, "1")                    -- lecteur, grilles
cv:set(4, 16, "5"); cv:set(4, 17, "6"); cv:set(4, 18, "7"); cv:set(4, 19, "8")   -- LED arc-en-ciel
cv:set(6, 24, "7")                                             -- bouton allume
-- moniteur : cadre noir, ecran x 12..32, y 3..16
R(10, 2, 34, 19, "2"); R(10, 2, 34, 2, "4"); R(10, 3, 10, 19, "3"); R(34, 3, 34, 19, "1"); R(11, 19, 34, 19, "1")
cv:set(22, 18, "7")                                            -- voyant
-- pied
R(21, 20, 23, 21, "2"); R(21, 20, 21, 21, "3")
R(17, 22, 27, 23, "2"); R(17, 22, 27, 22, "3"); R(27, 23, 27, 23, "1")
-- clavier et souris
R(11, 25, 28, 28, "2"); R(11, 25, 28, 25, "3")
for x = 12, 27 do
  for y = 26, 27 do if (x + y) % 2 == 0 then cv:set(x, y, "v") else cv:set(x, y, "x") end end
end
R(15, 27, 23, 27, "v")                                         -- barre d'espace
R(30, 25, 32, 27, "3"); cv:set(30, 25, "v"); cv:set(31, 25, "4")

-- l'ecran : monde de cubes (21 x 14, coin haut gauche 12, 3)
local SX, SY = 12, 3
local scr = {
  "aaaaaaaaaaaaaaaaaaaaa",
  "aaaaaaaaaaaaaaazzzaaa",
  "abwwwwwbbbbbbbbzyzbbb",
  "bbwwwwwwbbbbbbbzzzbbb",
  "bbbbbbbbbbbbbbbbbbbbb",
  "cmmmmmcccccccccccccii",
  "cmlmlmcccccccciiihhhh",
  "clmmmlccciiihhhhhhhhh",
  "ccnniiiiihhhhgfefefef",
  "iinnhhhhhgfeffefeefde",
  "hhnnhggfeefedefedfeed",
  "geeffeefedeeddeeduttu",
  "efedeedeedtuttdeutttu",
  "ddedtutdttuttuttuutuu",
}
for j, row in ipairs(scr) do
  for i = 1, #row do cv:set(SX + i - 1, SY + j - 1, row:sub(i, i)) end
end
-- reticule au centre, reflet en haut a gauche
cv:set(SX + 10, SY + 6, "w"); cv:set(SX + 9, SY + 7, "w"); cv:set(SX + 11, SY + 7, "w"); cv:set(SX + 10, SY + 8, "w")
cv:set(SX + 1, SY + 9, "r"); cv:set(SX, SY + 10, "r")
cv:set(SX + 3, SY + 0, "r"); cv:set(SX + 2, SY + 1, "r")

-- contour 1 px (4-voisinage) autour des pieces
local add = {}
for k in pairs(cv.p) do
  local x, y = k % W, k // W
  for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
    local nx, ny = x + d[1], y + d[2]
    if nx >= 0 and ny >= 0 and nx < W and ny < H and not cv.p[ny * W + nx] then add[ny * W + nx] = true end
  end
end
for k in pairs(add) do cv.p[k] = "O" end

-- ombre portee sur le plateau, 1 px vers le bas a droite, teintes reelles
local map = px.loadImage(app.params.map)
local SHADE = { a09074 = "p", b6a688 = "p", ["86765a"] = "q" }
local cast = {}
for k in pairs(cv.p) do
  local x, y = k % W + 1, k // W + 1
  if x < W and y < H and not cv.p[y * W + x] then cast[y * W + x] = true end
end
for k in pairs(cast) do
  local v = map:getPixel(OX + k % W, OY + k // W)
  local s = SHADE[string.format("%02x%02x%02x", pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v))]
  if s then cv.p[k] = s end
end

for k in pairs(cv.p) do
  local x, y = k % W, k // W
  if x == 0 or y == 0 or x == W - 1 or y == H - 1 then error("pixel sur le bord du cadre : " .. x .. "," .. y, 0) end
end

local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(PAL) do pal[#pal + 1] = string.format("%s %s    # %s", e[1], e[2], e[3]) end
px.writePxs(app.params.out .. "/prop_bureau_pc.pxs", {
  w = W, h = H, scale = 8,
  comment = {
    "PC de ChatChoux (Minecraft a l'ecran) pose sur le bureau de l'AirBnb humide (prop_bureau_pc).",
    "1 frame 38x32, 1 pixel = 1 unite monde. Dessine tant que pc_minecraft n'est pas dans le Sac.",
    "Genere par bureau_pc.lua, puis retouchable a la main (ne plus relancer le script ensuite).",
    "Pose par le moteur en (368, 66) sur map_airbnb_humide (Game.ts::drawPaintedMapOverlays).",
  },
  palette = table.concat(pal, "\n"),
  frames = { { name = "pc", ms = 100, layers = { { name = "pc", cv = cv } } } },
})
print("[ok] prop_bureau_pc.pxs ecrit")
end)
