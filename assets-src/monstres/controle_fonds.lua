-- Controle d'un monstre natif 144x144 (affiche 48x48) sur des fonds unis, pour
-- une carte encore rendue par tuiles (Audun-le-Tiche, Port de Sollér : pas de
-- map_*.png a poser dessous). Rien n'est livre.
--
--   .\ase.ps1 lua assets-src\monstres\controle_fonds.lua --out <dossier> mine=<planche.png> poulpette=public\assets\poulpette_idle.png "fonds=5aa84e,a8553a,9a9488" [name=controle]
--
-- Sorties : <name>.png (une ligne par fond : Poulpette idle agrandie x3, puis
-- les 4 frames natives pixel pour pixel = rendu du telephone vise, zoom
-- entier 3) et <name>_zoom.png (les 4 frames REDUITES a 48x48 au plus proche
-- voisin, x6, sur le premier fond : le pire cas d'un ecran a zoom 1).
-- Affiche les marges de chaque frame : rien ne doit toucher le bord du cadre.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local P = app.params
  local mine = px.loadImage(P.mine, 1)
  local poul = P.poulpette and px.loadImage(P.poulpette, 1) or nil
  local N, D, R = 144, 48, 3
  local fonds = {}
  for h in (P.fonds or "5aa84e"):gmatch("(%x%x%x%x%x%x)") do fonds[#fonds + 1] = px.hex(h) end

  local function frame(img, i)
    local f = Image(N, N, ColorMode.RGB)
    for y = 0, N - 1 do for x = 0, N - 1 do f:drawPixel(x, y, img:getPixel(i * N + x, y)) end end
    return f
  end

  for i = 0, 3 do
    local f = frame(mine, i)
    local x0, y0, x1, y1 = N, N, -1, -1
    for y = 0, N - 1 do for x = 0, N - 1 do
      if px.pc.rgbaA(f:getPixel(x, y)) > 0 then
        x0 = math.min(x0, x); x1 = math.max(x1, x); y0 = math.min(y0, y); y1 = math.max(y1, y)
      end
    end end
    print(string.format("[marges] frame %d : x %d..%d  y %d..%d  -> unites x %.1f..%.1f y %.1f..%.1f",
      i + 1, x0, x1, y0, y1, x0 / R, (x1 + 1) / R, y0 / R, (y1 + 1) / R))
    if x0 == 0 or y0 == 0 or x1 == N - 1 or y1 == N - 1 then print("[!] frame " .. (i + 1) .. " touche le bord du cadre") end
  end

  local pad, cell = 8, N
  local cols = poul and 5 or 4
  local W = pad + cols * (cell + pad)
  local H = pad + #fonds * (cell + pad)
  local out = Image(W, H, ColorMode.RGB)
  local bg = px.hex("3a3440")
  for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end
  local function put(src, ox, oy, sx, k, col)
    for y = 0, cell - 1 do
      for x = 0, cell - 1 do
        local v = src:getPixel(sx + x // k, y // k)
        if px.pc.rgbaA(v) == 0 then v = col end
        out:drawPixel(ox + x, oy + y, v)
      end
    end
  end
  for r, col in ipairs(fonds) do
    local oy = pad + (r - 1) * (cell + pad)
    local c0 = 0
    if poul then put(poul, pad, oy, 0, 3, col); c0 = 1 end
    for i = 0, 3 do put(mine, pad + (i + c0) * (cell + pad), oy, i * N, 1, col) end
  end
  local name = P.name or "controle"
  px.savePng(P.out .. "/" .. name .. ".png", out)

  local strip = Image(4 * D, D, ColorMode.RGB)
  for y = 0, D - 1 do for x = 0, 4 * D - 1 do strip:drawPixel(x, y, fonds[1]) end end
  for i = 0, 3 do
    local s = px.downscale(frame(mine, i), R, D, D)
    for y = 0, D - 1 do for x = 0, D - 1 do
      local v = s:getPixel(x, y)
      if px.pc.rgbaA(v) > 0 then strip:drawPixel(i * D + x, y, v) end
    end end
  end
  px.zoom(P.out .. "/" .. name .. "_zoom.png", strip, 6, 0, 0, 4 * D, D)
  print("[ok] " .. P.host_out .. "\\" .. name .. ".png")
end)
