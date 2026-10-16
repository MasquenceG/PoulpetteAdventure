-- Cle de l'AirBnb humide posee sur la table de pique-nique de DLR
-- (prop_pique_nique_cle) : genere prop_pique_nique_cle.pxs, 1 frame 28x22,
-- 1 pixel = 1 unite monde.
--
--   .\ase.ps1 lua assets-src\objets\pique_nique_cle\pique_nique_cle.lua --out assets-src\objets\pique_nique_cle map=assets-src\cartes\dlr\build\map_dlr.png
--   puis .\ase.ps1 build assets-src\objets\pique_nique_cle\prop_pique_nique_cle.pxs --out assets-src\objets\pique_nique_cle\build
--
-- PAS de marqueur @livrable : ce script ECRASE prop_pique_nique_cle.pxs. Une
-- fois le .pxs retouche a la main, ne plus le relancer.
--
-- Vieille cle en laiton (teintes de item_cle_appartement) posee en travers du
-- plateau, porte-cle « humide » vert-de-gris frappe d'une goutte d'eau qui
-- pend par-dessus le chant avant de la table, petite etincelle en haut a
-- droite : on doit comprendre qu'il y a quelque chose a prendre (lecon de
-- prop_table_cle). Dessinee tant que cle_airbnb n'est pas dans le Sac.
--
-- Le moteur centre le cadre sur Dlr.picnicTable (1072, 464) remonte de 7
-- unites (Game.ts, PICNIC_KEY_PROP_DY) : le cadre couvre la carte de
-- x 1058..1085, y 446..467. Plateau de la table (dlr.lua, picnicTable) :
-- planches y 450..460 (lignes 4..14 du cadre), chant 461..462, contour 463.
-- L'ombre portee (1 px vers le bas a droite) est calculee sur les vrais
-- pixels de la carte (param map=) : seules les planches sont assombries.

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local W, H = 28, 22
local OX, OY = 1058, 446
local pc = px.pc

local PAL = {
  { "a", "#5c4214", "laiton : ombre profonde (item_cle_appartement)" },
  { "b", "#8f6c22", "laiton : ombre" },
  { "c", "#c49a34", "laiton : base" },
  { "d", "#e4c565", "laiton : lumiere" },
  { "e", "#fff1bd", "laiton : reflet, etincelle" },
  { "g", "#3f6e6a", "porte-cle vert-de-gris : ombre" },
  { "h", "#5f9a92", "porte-cle : base" },
  { "i", "#8cc4b8", "porte-cle : lumiere" },
  { "j", "#bfe3da", "porte-cle : reflet" },
  { "k", "#4f8fbf", "goutte d'eau" },
  { "l", "#cde8f2", "goutte : reflet" },
  { "m", "#8a8f98", "anneau d'acier" },
  -- ombres sur les planches (teintes de dlr.lua, WOOD)
  { "p", "#a8763e", "ombre sur planche claire" },
  { "q", "#86592c", "ombre sur planche" },
  { "r", "#5e3b1f", "ombre sur planche sombre" },
}

local cv = px.canvas(W, H)
-- porte-cle (ovale, goutte d'eau), accroche a l'anneau de la cle
cv:stamp(1, 11, {
  "..OOO..",
  ".OjiiO.",
  "OjikihO",
  "OikkkhO",
  "OhklkgO",
  "OhhkhgO",
  ".OhhgO.",
  "..OOO..",
})
cv:set(5, 10, "m"); cv:set(6, 10, "m"); cv:set(7, 10, "m")
-- cle : anneau a gauche, tige, panneton en bas a droite
cv:stamp(8, 5, {
  "..OOOOO...........",
  ".OddddcO..........",
  "OdeOOOcbO.........",
  "OdO...ObbOOOOOOOO.",
  "OcO...OcddddddddcO",
  "ObO...ObbbbbbbbbbO",
  ".ObOOObbaOOObbbabO",
  "..ObbbaaO..ObOabO.",
  "...OOOOO...OOOOO..",
})
-- etincelle (4 branches) et petit eclat
cv:stamp(21, 1, {
  "..d..",
  "..e..",
  "deeed",
  "..e..",
  "..d..",
})
cv:set(18, 3, "e")

-- ombre portee sur les planches (vraies teintes de la carte)
local map = px.loadImage(app.params.map)
local SHADE = { d6a563 = "p", c4904f = "p", a8763e = "q", ["86592c"] = "r", ["5e3b1f"] = "r" }
local add = {}
for key in pairs(cv.p) do
  local x, y = key % W + 1, key // W + 1
  if x < W and y < H and cv.p[y * W + x] == nil then
    local v = map:getPixel(OX + x, OY + y)
    local s = SHADE[string.format("%02x%02x%02x", pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v))]
    if s then add[y * W + x] = s end
  end
end
for k, v in pairs(add) do cv.p[k] = v end

for k in pairs(cv.p) do
  local x, y = k % W, k // W
  if x == 0 or y == 0 or x == W - 1 or y == H - 1 then error("pixel sur le bord du cadre : " .. x .. "," .. y, 0) end
end

local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(PAL) do pal[#pal + 1] = string.format("%s %s    # %s", e[1], e[2], e[3]) end
px.writePxs(app.params.out .. "/prop_pique_nique_cle.pxs", {
  w = W, h = H, scale = 8,
  comment = {
    "Cle de l'AirBnb humide sur la table de pique-nique de DLR (prop_pique_nique_cle).",
    "1 frame 28x22, 1 pixel = 1 unite monde. Dessinee tant que cle_airbnb n'est pas dans le Sac.",
    "Genere par pique_nique_cle.lua, puis retouchable a la main (ne plus relancer le script ensuite).",
    "Pose par le moteur en (1072, 457) sur map_dlr (Game.ts::drawPaintedMapOverlays).",
  },
  palette = table.concat(pal, "\n"),
  frames = { { name = "cle", ms = 100, layers = { { name = "table", cv = cv } } } },
})
print("[ok] prop_pique_nique_cle.pxs ecrit")
end)
