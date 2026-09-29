-- Controle de prop_table_cle pose sur la vraie carte de Clausen, comme le
-- moteur le dessine (Game.ts::drawPaintedMapOverlays : cadre centre en
-- (112, 292)), avec Poulpette a cote pour l'echelle. Sortie : assets-src\.apercu\.
--
--   .\ase.ps1 lua assets-src\objets\table_cle\controle.lua map=public\assets\map_clausen_bar.png sprite=assets-src\objets\table_cle\build\prop_table_cle.png poulpette=public\assets\poulpette_idle.png

local px = dofile("/app/lib/pixel.lua")
px.run(function()
local sheet = px.loadImage(app.params.sprite)
local pou = px.loadImage(app.params.poulpette)
local map = px.loadImage(app.params.map)
local FW, FH = 40, 32
local CX, CY = 112, 292

local function scene(frame, withPou)
  local img = Image(map.width, map.height, ColorMode.RGB)
  img:drawImage(map, Point(0, 0))
  local f = Image(FW, FH, ColorMode.RGB)
  for y = 0, FH - 1 do for x = 0, FW - 1 do f:drawPixel(x, y, sheet:getPixel(frame * FW + x, y)) end end
  img:drawImage(f, Point(CX - FW // 2, CY - FH // 2))
  if withPou then
    local p = Image(48, 48, ColorMode.RGB)
    for y = 0, 47 do for x = 0, 47 do p:drawPixel(x, y, pou:getPixel(x, y)) end end
    -- Poulpette a droite de la table (case (5,9)), la ou le joueur tape
    img:drawImage(p, Point(5 * 32 + 16 - 24, 9 * 32 + 16 - 24))
  end
  return img
end
for frame = 0, 1 do
  local tag = (frame == 0) and "cle" or "veste"
  local s = scene(frame, true)
  px.zoom(app.params.preview .. "/prop_table_cle_" .. tag .. "_x8.png", scene(frame, false), 8, 84, 268, 56, 44)
  px.zoom(app.params.preview .. "/prop_table_cle_" .. tag .. "_x3.png", s, 3, 40, 200, 240, 150)
end
-- piece entiere, telephone (zoom 3 = 1 unite pour 3 pixels reels)
px.zoom(app.params.preview .. "/prop_table_cle_piece_x2.png", scene(0, true), 2)
print("[ok] controle de prop_table_cle")
end)
