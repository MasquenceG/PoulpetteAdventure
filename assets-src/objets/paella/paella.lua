-- Paella de poulet posee sur la table du Restaurant de paella (Port de
-- Soller) : prop_paella.png, 32x22, 1 pixel = 1 unite monde.
--
--   .\ase.ps1 lua assets-src\objets\paella\paella.lua --out assets-src\objets\paella
--   (ECRASE prop_paella.pxs : ne plus le relancer apres retouche manuelle)
--
-- La carte peinte map_restaurant_paella dresse la table avec un dessous-de-
-- plat vide ; le moteur pose ce sprite (Game.ts::drawPaintedMapOverlays) tant
-- que la paella de poulet n'est pas dans le Sac, comme prop_bureau_pc a
-- l'AirBnb humide. Memes teintes que la grande poele de la cuisine et que
-- l'icone du Sac (item_paella_poulet) : riz au safran, pilons dores,
-- poivron, petits pois, citron, et un filet de vapeur. Centre de la poele sur
-- le dessous-de-plat (y 167 de la carte), voir PAELLA_PROP_DY.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local W, H = 32, 22
local cv = px.canvas(W, H)
local function S(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then cv:set(x, y, c) end end
local cx, cy, rx, ry = 15.5, 15, 12.5, 5.6
-- anses
for _, hx in ipairs({ 1, 29 }) do S(hx, 14, "m"); S(hx + 1, 14, "m"); S(hx, 15, "M"); S(hx + 1, 15, "M") end
-- poele : bord d'acier, riz
for y = 0, H - 1 do for x = 0, W - 1 do
  local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
  local d = dx * dx + dy * dy
  local dxi, dyi = (x + 0.5 - cx) / (rx - 2), (y + 0.5 - cy - 0.4) / (ry - 1.6)
  local di = dxi * dxi + dyi * dyi
  if d <= 1 then
    if di <= 1 then
      S(x, y, (dy < -0.35 and di > 0.55) and "Y" or ((px.hash(x, y, 9401) < 0.18) and "y" or "r"))
    else
      S(x, y, (dx < 0 and dy < 0.3) and "m" or "M")
    end
  end
end end
-- garniture : pilons, poivron, petits pois, citron
for _, p in ipairs({ { 9, 14, "c" }, { 10, 14, "c" }, { 9, 15, "C" }, { 18, 16, "c" }, { 19, 16, "c" }, { 19, 17, "C" }, { 14, 13, "c" }, { 15, 13, "C" } }) do S(p[1], p[2], p[3]) end
for _, p in ipairs({ { 12, 17 }, { 13, 17 }, { 21, 13 }, { 22, 14 } }) do S(p[1], p[2], "p") end
for _, p in ipairs({ { 7, 16 }, { 16, 15 }, { 23, 16 }, { 12, 12 } }) do S(p[1], p[2], "g") end
S(24, 12, "l"); S(25, 12, "l"); S(25, 13, "L")
-- vapeur (sans contour)
for k, sx in ipairs({ 10, 15, 20 }) do
  for j = 0, 2 do S(sx + ((j + k) % 2), 7 - j * 3, (j % 2 == 0) and "v" or "V"); S(sx + ((j + k) % 2), 8 - j * 3, "v") end
end
-- contour 1 px autour de la poele et des anses (pas de la vapeur)
local out = {}
for y = 0, H - 1 do for x = 0, W - 1 do
  if not cv:get(x, y) then
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local v = cv:get(x + d[1], y + d[2])
      if v and v ~= "v" and v ~= "V" then out[#out + 1] = { x, y }; break end
    end
  end
end end
for _, p in ipairs(out) do S(p[1], p[2], "o") end

px.writePxs(app.params.out .. "/prop_paella.pxs", {
  w = W, h = H, scale = 8,
  comment = {
    "Paella de poulet sur la table du restaurant : generee par paella.lua -- ne pas relancer apres retouche manuelle.",
    "32x22, 1 pixel = 1 unite ; posee par le moteur tant que paella_poulet n'est pas dans le Sac.",
  },
  palette = table.concat({
    "palette",
    ". transparent",
    "o #2e2426    # contour (celui des meubles de la carte)",
    "m #8a8e96    # acier : lumiere",
    "M #5a5e66    # acier : ombre",
    "r #ecb83a    # riz au safran",
    "y #d9a020    # riz : grains sombres",
    "Y #c08a1c    # riz : ombre du bord",
    "c #c8803a    # pilon dore",
    "C #f2e0a0    # os du pilon",
    "p #a83228    # poivron rouge",
    "g #5a9a3a    # petits pois",
    "l #f6e04a    # citron",
    "L #fff4a0    # citron : reflet",
    "v #f2f2ee    # vapeur",
    "V #e2e2de    # vapeur : ombre",
    "",
  }, "\n"),
  frames = { { name = "prop_paella", ms = 100, layers = { { name = "main", cv = cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\prop_paella.pxs")
end)
