-- Comparaison fiche IA / nouvelle icone, a la taille REELLE du Sac.
--
--   .\ase.ps1 lua assets-src\objets\coquillage\compare.lua --out <dossier> ia=assets-src\objets\coquillage\reference\item_coquillage_ia.png mine=assets-src\objets\coquillage\build\item_coquillage.png [zoom=4]
--
-- L'icone est dessinee sur 26 px CSS dans le Sac (InventoryPanel, fond
-- rgba(20,25,50,0.94)). En pixels reels : 68 a densite 2,625 (telephone
-- vise), 52 a densite 2, 78 a densite 3. Chaque image est ramenee a ces
-- tailles au plus proche voisin, comme ctx.drawImage sans lissage.
-- Ligne 1 : fiche / nouvelle icone a 68, 52 et 78 pixels (taille reelle).
-- Ligne 2 : les deux rendus a 68 pixels, agrandis x zoom pour les inspecter.
-- Rien n'est livre.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local ia = px.loadImage(app.params.ia, 1)
  local mine = px.loadImage(app.params.mine, 1)
  local Z = tonumber(app.params.zoom or 4)
  local bg = px.hex("161a33")
  local pad = 10
  local sizes = { 68, 52, 78 }
  local row1 = pad
  for _, s in ipairs(sizes) do row1 = row1 + 2 * (s + pad) + pad end
  local W = math.max(row1, 2 * (68 * Z + pad) + pad)
  local H = pad + 78 + pad + 68 * Z + pad
  local out = Image(W, H, ColorMode.RGB)
  for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end
  -- img ramenee a d x d au plus proche voisin, chaque pixel agrandi z fois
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
  local x = pad
  for _, s in ipairs(sizes) do
    blit(ia, s, 1, x, pad); x = x + s + pad
    blit(mine, s, 1, x, pad); x = x + s + 2 * pad
  end
  blit(ia, 68, Z, pad, 2 * pad + 78)
  blit(mine, 68, Z, 2 * pad + 68 * Z, 2 * pad + 78)
  px.savePng(app.params.out .. "/" .. (app.params.name or "compare") .. ".png", out)
end)
