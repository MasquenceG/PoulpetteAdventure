-- Comparaison fiche IA / nouveau plant de cassonade, a la taille REELLE en
-- jeu, pose sur la vraie carte de l'ile du Dodo (jardin de mousse).
--
--   .\ase.ps1 lua assets-src\objets\node_cassonade\compare.lua --out <dossier> ia=assets-src\objets\node_cassonade\reference\node_cassonade_ia.png mine=assets-src\objets\node_cassonade\build\node_cassonade.png carte=public\assets\map_dodo.png [zoom=4]
--
-- La ressource est dessinee sur 30x30 unites monde (Sprites.ts), centree sur
-- sa position. Zoom entier du monde (Game.resize) : 3 pixels reels par unite
-- sur le telephone vise (densite 2,625 ou 2), 4 sur un ecran plus haut.
-- Chaque image est ramenee a 30*z pixels au plus proche voisin, comme
-- ctx.drawImage sans lissage, sur un morceau de la carte agrandi z fois
-- autour d'un plant du jardin (30,5 ; 7,5 cases).
-- Ligne 1 : fiche / nouveau plant a z = 3 (telephone vise) puis z = 4.
-- Ligne 2 : les deux rendus a z = 3, agrandis x zoom pour les inspecter.
-- Rien n'est livre.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local ia = px.loadImage(app.params.ia, 1)
  local mine = px.loadImage(app.params.mine, 1)
  local map = px.loadImage(app.params.carte, 1)
  local Z = tonumber(app.params.zoom or 4)
  local cx, cy = math.floor(30.5 * 32), math.floor(7.5 * 32)
  local VW, VH = 44, 40            -- vue autour du plant, en unites monde
  local pad = 8
  local W = math.max(2 * (VW * 3 + pad) + 2 * (VW * 4 + pad) + pad, 2 * (VW * 3 * Z + pad) + pad)
  local H = pad + VH * 4 + pad + VH * 3 * Z + pad
  local out = Image(W, H, ColorMode.RGB)
  local bg = px.hex("161a33")
  for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end

  -- vue de la carte a z pixels par unite, sprite de 30 unites centre, le tout agrandi k fois
  local function scene(img, z, k, dx, dy)
    local vw, vh = VW * z, VH * z
    local x0, y0 = cx - VW // 2, cy - VH // 2
    local s = 30 * z
    local sx0, sy0 = (VW // 2 - 15) * z, (VH // 2 - 15) * z
    for y = 0, vh - 1 do
      for x = 0, vw - 1 do
        local v = map:getPixel(x0 + x // z, y0 + y // z)
        local lx, ly = x - sx0, y - sy0
        if lx >= 0 and ly >= 0 and lx < s and ly < s then
          local p = img:getPixel(math.floor((lx + 0.5) * img.width / s), math.floor((ly + 0.5) * img.height / s))
          if px.pc.rgbaA(p) >= 128 then v = p end
        end
        for yy = 0, k - 1 do for xx = 0, k - 1 do out:drawPixel(dx + x * k + xx, dy + y * k + yy, v) end end
      end
    end
  end
  local x = pad
  scene(ia, 3, 1, x, pad); x = x + VW * 3 + pad
  scene(mine, 3, 1, x, pad); x = x + VW * 3 + 2 * pad
  scene(ia, 4, 1, x, pad); x = x + VW * 4 + pad
  scene(mine, 4, 1, x, pad)
  local y2 = 2 * pad + VH * 4
  scene(ia, 3, Z, pad, y2)
  scene(mine, 3, Z, 2 * pad + VW * 3 * Z, y2)
  px.savePng(app.params.out .. "/" .. (app.params.name or "compare") .. ".png", out)
end)
