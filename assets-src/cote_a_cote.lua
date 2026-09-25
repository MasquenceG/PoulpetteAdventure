-- Comparaison cote a cote : fiche modele (PNG IA d'origine) a gauche, sprite
-- Aseprite a droite, a la MEME taille d'affichage (celle du jeu, en unites
-- monde), sur fond sable. Sert uniquement a juger la ressemblance : rien de
-- ce qui est produit ici n'est livre.
--
--   .\ase.ps1 lua assets-src\cote_a_cote.lua --out <dossier> ia=<fiche.png> iafw=106 mine=<planche.png> minefw=240 disp=80 [z=3] [frame=0] [name=cote]
--
-- Chaque image est ramenee a disp x z pixels au plus proche voisin (z = 3 :
-- la taille reelle sur un telephone ou 1 unite = 3 pixels d'ecran). Une
-- deuxieme ligne montre les 4 frames de chacun, plus petites.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local ia = px.loadImage(app.params.ia, 1)
  local mine = px.loadImage(app.params.mine, 1)
  local iafw, minefw = tonumber(app.params.iafw), tonumber(app.params.minefw)
  local disp = tonumber(app.params.disp)
  local z = tonumber(app.params.z or 3)
  local fr = tonumber(app.params.frame or 0)
  local S = disp * z
  local pad = 12
  local small = disp * 2
  local W = math.max(2 * S + 3 * pad, 8 * small + 9 * 4 + pad)
  local H = S + 2 * pad + small + pad
  local out = Image(W, H, ColorMode.RGB)
  local bg = px.hex("d9c49a")
  for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end
  local function blit(img, fw, fi, dx, dy, size)
    local fh = img.height
    for y = 0, size - 1 do
      for x = 0, size - 1 do
        local sx = fi * fw + math.floor((x + 0.5) * fw / size)
        local sy = math.floor((y + 0.5) * fh / size)
        local v = img:getPixel(sx, sy)
        if px.pc.rgbaA(v) >= 128 then out:drawPixel(dx + x, dy + y, v) end
      end
    end
  end
  blit(ia, iafw, fr, pad, pad, S)
  blit(mine, minefw, fr, 2 * pad + S, pad, S)
  for i = 0, 3 do
    blit(ia, iafw, i, pad + i * (small + 4), S + 2 * pad, small)
    blit(mine, minefw, i, pad + (4 + i) * (small + 4) + 8, S + 2 * pad, small)
  end
  px.savePng(app.params.out .. "/" .. (app.params.name or "cote") .. ".png", out)
end)
