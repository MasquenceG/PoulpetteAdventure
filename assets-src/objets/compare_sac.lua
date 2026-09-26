-- Icones du Sac cote a cote, a la taille REELLE du Sac.
--
--   .\ase.ps1 lua assets-src\objets\compare_sac.lua --out <dossier> i1=<png> i2=<png> ... (jusqu'a i9) [zoom=4] [zoomed=<n premiers a agrandir>] [name=compare]
--
-- InventoryPanel dessine chaque icone sur 26 px CSS, sur le fond du panneau
-- rgba(20,25,50,0.94). En pixels reels : 68 a densite 2,625 (telephone
-- vise), 52 a densite 2, 78 a densite 3. Chaque icone est ramenee a ces
-- tailles au plus proche voisin (ctx.drawImage sans lissage).
-- Ligne 1 : toutes les icones a 68 px (taille reelle du telephone vise).
-- Ligne 2 : les memes a 52 px (densite 2, pire cas).
-- Ligne 3 : les `zoomed` premieres a 68 px, agrandies x zoom.
-- Rien n'est livre.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local list = {}
  for i = 1, 9 do
    local p = app.params["i" .. i]
    if p and p ~= "" then list[#list + 1] = px.loadImage(p, 1) end
  end
  local Z = tonumber(app.params.zoom or 4)
  local NZ = math.min(#list, tonumber(app.params.zoomed or 2))
  local bg = px.hex("161a33")
  local pad = 12
  local W = math.max(pad + #list * (68 + pad), pad + NZ * (68 * Z + pad))
  local H = pad + 68 + pad + 52 + pad + 68 * Z + pad
  local out = Image(W, H, ColorMode.RGB)
  for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end
  local function blit(img, d, z, dx, dy)
    for y = 0, d - 1 do
      for x = 0, d - 1 do
        local v = img:getPixel(math.floor((x + 0.5) * img.width / d), math.floor((y + 0.5) * img.height / d))
        if px.pc.rgbaA(v) >= 128 then
          for yy = 0, z - 1 do for xx = 0, z - 1 do out:drawPixel(dx + x * z + xx, dy + y * z + yy, v) end end
        end
      end
    end
  end
  for i, img in ipairs(list) do
    blit(img, 68, 1, pad + (i - 1) * (68 + pad), pad)
    blit(img, 52, 1, pad + (i - 1) * (68 + pad) + 8, 2 * pad + 68)
  end
  for i = 1, NZ do blit(list[i], 68, Z, pad + (i - 1) * (68 * Z + pad), 3 * pad + 68 + 52) end
  px.savePng(app.params.out .. "/" .. (app.params.name or "compare") .. ".png", out)
end)
