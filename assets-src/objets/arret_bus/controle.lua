-- Controle de l'arret de bus pose sur les vraies cartes, comme le moteur le
-- dessine (Game.ts::drawBus : bas du cadre sur le bas de la case Tile.Bus),
-- avec Poulpette a cote pour l'echelle. Sortie : assets-src\.apercu\.
--
--   .\ase.ps1 lua assets-src\objets\arret_bus\controle.lua lux=assets-src\cartes\luxembourg\build\map_luxembourg.png norm=public\assets\map_normandie.png bus=assets-src\objets\arret_bus\build\prop_bus.png poulpette=public\assets\poulpette_idle.png

local px = dofile("/app/lib/pixel.lua")
px.run(function()
local T = 32
local bus = px.loadImage(app.params.bus)
local pou = px.loadImage(app.params.poulpette)
local frame = Image(48, 48, ColorMode.RGB)
frame:drawImage(pou, Point(0, 0))
local function scene(mapPath, tx, ty, pouX, pouY, name)
  local map = px.loadImage(mapPath)
  local x0, y0 = tx * T - 112, ty * T - 104
  local w, h = 256, 200
  local img = Image(w, h, ColorMode.RGB)
  for y = 0, h - 1 do for x = 0, w - 1 do img:drawPixel(x, y, map:getPixel(x0 + x, y0 + y)) end end
  -- l'arret, puis Poulpette (dessinee apres le decor, comme dans le jeu)
  img:drawImage(bus, Point(tx * T - x0, (ty + 1) * T - bus.height - y0))
  img:drawImage(frame, Point(pouX - 24 - x0, pouY - 24 - y0))
  px.zoom(app.params.preview .. "/prop_bus_" .. name .. "_x3.png", img, 3)
  px.zoom(app.params.preview .. "/prop_bus_" .. name .. "_x1.png", img, 1)
end
-- Luxembourg : Poulpette a cote de l'arret (le point d'arrivee est juste au-dessus)
scene(app.params.lux, 11, 38, 11 * T - 24, 38 * T + 20, "luxembourg")
scene(app.params.norm, 48, 24, 48 * T - 24, 24 * T + 20, "normandie")
print("[ok] controle de l'arret de bus")
end)
