-- Controle de prop_table_cle pose sur la vraie carte de Clausen, comme le
-- moteur le dessine (Game.ts::drawPaintedMapOverlays : cadre centre en
-- (112, 292)), avec Poulpette a cote pour l'echelle. Sortie : assets-src\.apercu\.
--
--   .\ase.ps1 lua assets-src\objets\table_cle\controle.lua map=public\assets\map_clausen_bar.png sprite=assets-src\objets\table_cle\build\prop_table_cle.png poulpette=public\assets\poulpette_idle.png [avant=<ancien prop_table_cle.png>]
--
-- Frame 0 = veste + cle (« veste_cle »), frame 1 = table vide (« vide »).
-- avant= (optionnel) : ancienne planche, posee a gauche de la nouvelle
-- (prop_table_cle_avant_apres_x3.png, zoom 3 = le telephone vise).

local px = dofile("/app/lib/pixel.lua")
px.run(function()
local sheet = px.loadImage(app.params.sprite)
local pou = px.loadImage(app.params.poulpette)
local map = px.loadImage(app.params.map)
local FW, FH = 40, 32
local CX, CY = 112, 292

local function frameOf(img, frame)
  local f = Image(FW, FH, ColorMode.RGB)
  for y = 0, FH - 1 do for x = 0, FW - 1 do f:drawPixel(x, y, img:getPixel(frame * FW + x, y)) end end
  return f
end
local function scene(img, frame, withPou)
  local out = Image(map.width, map.height, ColorMode.RGB)
  out:drawImage(map, Point(0, 0))
  out:drawImage(frameOf(img, frame), Point(CX - FW // 2, CY - FH // 2))
  if withPou then
    local p = Image(48, 48, ColorMode.RGB)
    for y = 0, 47 do for x = 0, 47 do p:drawPixel(x, y, pou:getPixel(x, y)) end end
    -- Poulpette a droite de la table (case (5,9)), la ou le joueur tape
    out:drawImage(p, Point(5 * 32 + 16 - 24, 9 * 32 + 16 - 24))
  end
  return out
end
for frame = 0, 1 do
  local tag = (frame == 0) and "veste_cle" or "vide"
  px.zoom(app.params.preview .. "/prop_table_cle_" .. tag .. "_x8.png", scene(sheet, frame, false), 8, 84, 268, 56, 44)
  px.zoom(app.params.preview .. "/prop_table_cle_" .. tag .. "_x3.png", scene(sheet, frame, true), 3, 40, 200, 240, 150)
end
-- piece entiere, telephone (zoom 3 = 1 unite pour 3 pixels reels)
px.zoom(app.params.preview .. "/prop_table_cle_piece_x2.png", scene(sheet, 0, true), 2)

if app.params.avant and app.params.avant ~= "" then
  local old = px.loadImage(app.params.avant)
  local a, b = scene(old, 0, true), scene(sheet, 0, true)
  local w, h = 150, 90
  local both = Image(2 * w + 4, h, ColorMode.RGB)
  for y = 0, h - 1 do for x = 0, 2 * w + 3 do both:drawPixel(x, y, px.hex("101014")) end end
  for y = 0, h - 1 do for x = 0, w - 1 do
    both:drawPixel(x, y, a:getPixel(60 + x, 250 + y))
    both:drawPixel(w + 4 + x, y, b:getPixel(60 + x, 250 + y))
  end end
  px.zoom(app.params.preview .. "/prop_table_cle_avant_apres_x3.png", both, 3)
end
print("[ok] controle de prop_table_cle")
end)
