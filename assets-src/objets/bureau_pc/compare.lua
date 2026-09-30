-- Controle : prop_bureau_pc pose sur la carte peinte, comme le moteur
-- (cadre centre en (368, 66)), agrandi x3 et x1, avec et sans le PC.
--
--   .\ase.ps1 lua assets-src\objets\bureau_pc\compare.lua --out assets-src\.apercu map=assets-src\cartes\airbnb_humide\build\map_airbnb_humide.png pc=assets-src\objets\bureau_pc\build\prop_bureau_pc.png

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local map = px.loadImage(app.params.map)
local pcImg = px.loadImage(app.params.pc)
local x0, y0 = 368 - pcImg.width // 2, 66 - pcImg.height // 2
local with = Image(map)
with:drawImage(pcImg, Point(x0, y0))
local zx, zy, zw, zh = 300, 20, 140, 100
local out = Image(zw * 2 + 8, zh, ColorMode.RGB)
out:clear(px.pc.rgba(40, 40, 40, 255))
for y = 0, zh - 1 do
  for x = 0, zw - 1 do
    out:drawPixel(x, y, map:getPixel(zx + x, zy + y))
    out:drawPixel(zw + 8 + x, y, with:getPixel(zx + x, zy + y))
  end
end
px.zoom(app.params.out .. "/prop_bureau_pc_carte_x3.png", out, 3, 0, 0, out.width, out.height)
px.zoom(app.params.out .. "/prop_bureau_pc_piece_x2.png", with, 2, 0, 0, with.width, with.height)
print("[ok] comparaison ecrite")
end)
