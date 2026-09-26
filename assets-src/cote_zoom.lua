-- Zoom cote a cote d'une ZONE : fiche modele a gauche, sprite a droite, la
-- zone etant donnee en coordonnees de la fiche (x0 y0 w h). Sert a comparer un
-- detail (oeil, oreille, main...) ; rien n'est livre.
--
--   .\ase.ps1 lua assets-src\cote_zoom.lua --out <dossier> ia=<fiche.png> iafw=106 mine=<planche.png> minefw=240 x0=30 y0=10 w=40 h=30 [px=600] [frame=0] [name=zoom]
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local ia = px.loadImage(app.params.ia, 1)
  local mine = px.loadImage(app.params.mine, 1)
  local iafw, minefw = tonumber(app.params.iafw), tonumber(app.params.minefw)
  local x0, y0, w, h = tonumber(app.params.x0), tonumber(app.params.y0), tonumber(app.params.w), tonumber(app.params.h)
  local fr = tonumber(app.params.frame or 0)
  local W = tonumber(app.params.px or 600)
  local H = math.floor(W * h / w)
  local pad = 10
  local out = Image(2 * W + 3 * pad, H + 2 * pad, ColorMode.RGB)
  local bg = px.hex("d9c49a")
  for y = 0, out.height - 1 do for x = 0, out.width - 1 do out:drawPixel(x, y, bg) end end
  local function blit(img, fw, dx)
    local k = fw / iafw
    for y = 0, H - 1 do
      for x = 0, W - 1 do
        local rx = x0 + (x + 0.5) * w / W
        local ry = y0 + (y + 0.5) * h / H
        local sx, sy = fr * fw + math.floor(rx * k), math.floor(ry * k)
        if sx >= fr * fw and sx < (fr + 1) * fw and sy >= 0 and sy < img.height then
          local v = img:getPixel(sx, sy)
          if px.pc.rgbaA(v) >= 128 then out:drawPixel(dx + x, pad + y, v) end
        end
      end
    end
  end
  blit(ia, iafw, pad)
  blit(mine, minefw, 2 * pad + W)
  px.savePng(app.params.out .. "/" .. (app.params.name or "zoom") .. ".png", out)
end)
