-- Controle de prop_pique_nique_cle pose sur la vraie carte de DLR, comme le
-- moteur le dessine (cadre 28x22 centre en (1072, 457)), avec Poulpette a
-- cote pour l'echelle. Sortie : assets-src\.apercu\.
--
--   .\ase.ps1 lua assets-src\objets\pique_nique_cle\controle.lua map=assets-src\cartes\dlr\build\map_dlr.png sprite=assets-src\objets\pique_nique_cle\build\prop_pique_nique_cle.png poulpette=public\assets\poulpette_idle.png

local px = dofile("/app/lib/pixel.lua")
px.run(function()
local sp = px.loadImage(app.params.sprite)
local pou = px.loadImage(app.params.poulpette)
local map = px.loadImage(app.params.map)
local FW, FH = 28, 22
local CX, CY = 1072, 457
local function scene(withKey)
  local out = Image(map.width, map.height, ColorMode.RGB)
  out:drawImage(map, Point(0, 0))
  local p = Image(48, 48, ColorMode.RGB)
  for y = 0, 47 do for x = 0, 47 do p:drawPixel(x, y, pou:getPixel(x, y)) end end
  -- Poulpette sous la table (case 33,15), la ou le joueur tape
  out:drawImage(p, Point(33 * 32 + 16 - 24 - 20, 15 * 32 + 16 - 24 + 4))
  if withKey then out:drawImage(sp, Point(CX - FW // 2, CY - FH // 2)) end
  return out
end
px.zoom(app.params.preview .. "/prop_pique_nique_cle_x8.png", scene(true), 8, 1040, 434, 64, 44)
px.zoom(app.params.preview .. "/prop_pique_nique_cle_x3.png", scene(true), 3, 960, 380, 240, 150)
px.zoom(app.params.preview .. "/prop_pique_nique_cle_vide_x3.png", scene(false), 3, 960, 380, 240, 150)
print("[ok] controle de prop_pique_nique_cle")
end)
