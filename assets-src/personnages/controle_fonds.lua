-- Controle d'un PNJ dessine en natif x3 sur des fonds unis, a cote de
-- Poulpette, pour un interieur encore rendu par tuiles (pas de map_*.png a
-- poser dessous : Dernier appartement, Restaurant de paella, chambre 44).
-- Rien n'est livre.
--
--   .\ase.ps1 lua assets-src\personnages\controle_fonds.lua --out <dossier> mine=<planche.png> fw=192 fh=288 poulpette=public\assets\poulpette_idle.png "fonds=c8a878,8a5f9e" [name=controle]
--
-- Sorties : <name>.png (une ligne par fond : Poulpette idle agrandie x3, pieds
-- alignes sur ceux du PNJ, puis les 4 frames natives pixel pour pixel = rendu
-- du telephone vise, zoom entier 3) et <name>_zoom.png (les 4 frames REDUITES
-- par 3 au plus proche voisin, x4, sur le premier fond : le pire cas).
-- Affiche les marges de chaque frame : rien ne doit toucher le bord du cadre.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local P = app.params
  local mine = px.loadImage(P.mine, 1)
  local FWn, FHn = tonumber(P.fw), tonumber(P.fh)
  local poul = P.poulpette and px.loadImage(P.poulpette, 1) or nil
  local R = 3
  local fonds = {}
  for h in (P.fonds or "c8a878"):gmatch("(%x%x%x%x%x%x)") do fonds[#fonds + 1] = px.hex(h) end

  local function frame(i)
    local f = Image(FWn, FHn, ColorMode.RGB)
    for y = 0, FHn - 1 do for x = 0, FWn - 1 do f:drawPixel(x, y, mine:getPixel(i * FWn + x, y)) end end
    return f
  end
  for i = 0, 3 do
    local f = frame(i)
    local x0, y0, x1, y1 = FWn, FHn, -1, -1
    for y = 0, FHn - 1 do for x = 0, FWn - 1 do
      if px.pc.rgbaA(f:getPixel(x, y)) > 0 then
        x0 = math.min(x0, x); x1 = math.max(x1, x); y0 = math.min(y0, y); y1 = math.max(y1, y)
      end
    end end
    print(string.format("[marges] frame %d : x %d..%d  y %d..%d  -> unites x %.1f..%.1f y %.1f..%.1f",
      i + 1, x0, x1, y0, y1, x0 / R, (x1 + 1) / R, y0 / R, (y1 + 1) / R))
    if x0 == 0 or y0 == 0 or x1 == FWn - 1 or y1 == FHn - 1 then print("[!] frame " .. (i + 1) .. " touche le bord du cadre") end
  end

  -- Poulpette (cadre 48, bas ligne 38) : son bas sur celui du PNJ (centre + 12)
  local pad = 8
  local PW = 48 * 3
  local cols = 4
  local W = pad + (poul and (PW + pad) or 0) + cols * (FWn + pad)
  local H = pad + #fonds * (FHn + pad)
  local out = Image(W, H, ColorMode.RGB)
  local bg = px.hex("3a3440")
  for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end
  local feet = (FHn / 2 + 12 * R)       -- ligne des pieds du PNJ, en pixels natifs
  for r, col in ipairs(fonds) do
    local oy = pad + (r - 1) * (FHn + pad)
    local ox = pad
    if poul then
      local py0 = oy + math.floor(feet) - 38 * 3
      for y = 0, FHn - 1 do for x = 0, PW - 1 do out:drawPixel(ox + x, oy + y, col) end end
      for y = 0, 48 * 3 - 1 do for x = 0, PW - 1 do
        local v = poul:getPixel(x // 3, y // 3)
        local yy = py0 + y
        if px.pc.rgbaA(v) > 0 and yy >= oy and yy < oy + FHn then out:drawPixel(ox + x, yy, v) end
      end end
      ox = ox + PW + pad
    end
    for i = 0, 3 do
      for y = 0, FHn - 1 do for x = 0, FWn - 1 do
        local v = mine:getPixel(i * FWn + x, y)
        if px.pc.rgbaA(v) == 0 then v = col end
        out:drawPixel(ox + i * (FWn + pad) + x, oy + y, v)
      end end
    end
  end
  local name = P.name or "controle"
  px.savePng(P.out .. "/" .. name .. ".png", out)

  local dw, dh = FWn // R, FHn // R
  local strip = Image(4 * dw, dh, ColorMode.RGB)
  for y = 0, dh - 1 do for x = 0, 4 * dw - 1 do strip:drawPixel(x, y, fonds[1]) end end
  for i = 0, 3 do
    local s = px.downscale(frame(i), R, dw, dh)
    for y = 0, dh - 1 do for x = 0, dw - 1 do
      local v = s:getPixel(x, y)
      if px.pc.rgbaA(v) > 0 then strip:drawPixel(i * dw + x, y, v) end
    end end
  end
  px.zoom(P.out .. "/" .. name .. "_zoom.png", strip, 4, 0, 0, 4 * dw, dh)
  print("[ok] " .. P.host_out .. "\\" .. name .. ".png")
end)
