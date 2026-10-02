-- Plant de tomate cerise pose sur l'etagere du rayon jardinerie du Carrefour
-- (Audun-le-Tiche) : prop_plant_tomate.png, 18x20, 1 pixel = 1 unite monde.
--
--   .\ase.ps1 lua assets-src\objets\plant_tomate\plant_tomate.lua --out assets-src\objets\plant_tomate
--   (ECRASE prop_plant_tomate.pxs : ne plus le relancer apres retouche manuelle)
--
-- La carte peinte map_carrefour laisse la place libre au milieu de l'etagere
-- basse ; le moteur pose ce sprite (Game.ts::drawPaintedMapOverlays) tant que
-- le Plant de tomate cerise n'est pas dans le Sac, comme prop_bureau_pc a
-- l'AirBnb humide. Memes teintes que les pots peints autour (terre cuite,
-- feuillage) et que l'icone du Sac (item_plant_tomate_cerise : tomates
-- #d94a3a, tuteur de bambou), pour qu'on reconnaisse l'objet qu'on prend.
-- Bas du pot sur la derniere ligne : pose sur la tablette (y 49 de la carte),
-- centre en x 480 (CarrefourInterior.garden), voir PLANT_TOMATE_PROP_DY.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local W, H = 18, 20
local cv = px.canvas(W, H)
local function S(x, y, c) cv:set(x, y, c) end
local function Rc(x0, y0, x1, y1, c) for y = y0, y1 do for x = x0, x1 do S(x, y, c) end end end

-- tuteur de bambou
Rc(8, 0, 9, 13, "b"); for y = 0, 13 do S(9, y, "B") end; S(8, 4, "B"); S(8, 9, "B")
-- feuillage : petits lobes ronds (pas de feuilles pointues)
local LEAVES = { { 6, 3 }, { 11, 2 }, { 5, 6 }, { 12, 6 }, { 7, 8 }, { 10, 9 }, { 4, 9 }, { 13, 10 }, { 7, 11 } }
for _, l in ipairs(LEAVES) do
  local x, y = l[1], l[2]
  Rc(x - 1, y, x + 1, y + 1, "g"); S(x, y - 1, "g"); S(x - 1, y, "l"); S(x, y - 1, "l"); S(x + 1, y + 1, "G")
end
-- tomates cerises (3 rouges, 1 verte) : 3x3 arrondies, reflet en haut a gauche
local function tomato(x, y, green)
  local b = green and "q" or "r"
  Rc(x, y, x + 2, y + 2, b); S(x, y, nil); S(x + 2, y + 2, green and "G" or "R")
  if not green then S(x, y + 1, "h"); S(x + 1, y, "h") end
  S(x + 1, y - 1, "G")
end
tomato(12, 3)
tomato(13, 7)
tomato(3, 4)
tomato(2, 10, true)
-- pot de terre cuite : rebord, corps qui se resserre, ombre a droite
Rc(4, 13, 13, 14, "t"); Rc(4, 13, 13, 13, "T"); S(13, 14, "d")
Rc(5, 15, 12, 18, "t"); Rc(5, 15, 5, 18, "T"); Rc(11, 15, 12, 18, "d")
Rc(5, 15, 12, 15, "d")
Rc(6, 12, 11, 12, "s")
-- contour 1 px
local out = {}
for y = 0, H - 1 do for x = 0, W - 1 do
  if not cv:get(x, y) then
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local v = cv:get(x + d[1], y + d[2])
      if v then out[#out + 1] = { x, y }; break end
    end
  end
end end
for _, p in ipairs(out) do S(p[1], p[2], "o") end

px.writePxs(app.params.out .. "/prop_plant_tomate.pxs", {
  w = W, h = H, scale = 8,
  comment = {
    "Plant de tomate cerise sur l'etagere du Carrefour : genere par plant_tomate.lua -- ne pas relancer apres retouche manuelle.",
    "18x20, 1 pixel = 1 unite ; pose par le moteur tant que plant_tomate_cerise n'est pas dans le Sac.",
  },
  palette = table.concat({
    "palette",
    ". transparent",
    "o #262630    # contour (celui des pots de la carte)",
    "t #c8703f    # terre cuite",
    "T #e3955f    # terre cuite : lumiere",
    "d #a8552f    # terre cuite : ombre",
    "s #3a2418    # terreau",
    "g #5aa040    # feuille",
    "G #3f7a2e    # feuille : ombre, collerette",
    "l #8fcc5c    # feuille : lumiere",
    "r #d94a3a    # tomate cerise",
    "R #8a1f1f    # tomate : ombre",
    "h #f27d64    # tomate : reflet",
    "q #b6d36a    # tomate verte",
    "b #c9a466    # bambou",
    "B #9a7a44    # bambou : ombre",
    "",
  }, "\n"),
  frames = { { name = "prop_plant_tomate", ms = 100, layers = { { name = "main", cv = cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\prop_plant_tomate.pxs")
end)
