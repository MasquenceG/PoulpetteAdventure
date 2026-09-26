-- Controle d'un monstre dessine en resolution native x3 (144x144, affiche
-- 48x48 unites), pose sur de vrais fonds de carte a cote d'un monstre deja
-- valide. Rien n'est livre.
--
--   .\ase.ps1 lua assets-src\monstres\controle.lua --out <dossier> mine=<planche.png> ref=<planche.png> map=<carte.png> "fonds=x1,y1;x2,y2" [name=controle]
--
-- Sorties : <name>.png (ligne par fond : reference frame 1, puis les 4 frames
-- du nouveau monstre, rendu du telephone vise : zoom entier 3, natif pixel
-- pour pixel sur la carte x3) et <name>_zoom.png (les 4 frames REDUITES a
-- 48x48 au plus proche voisin comme le moteur sur un ecran a zoom 1, x8 :
-- le pire cas, pour verifier qu'aucun detail essentiel ne disparait).
-- Affiche aussi les marges (premiere/derniere ligne et colonne non vides) de
-- chaque frame native : rien ne doit toucher le bord du cadre.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local P = app.params
  local mine = px.loadImage(P.mine, 1)
  local ref = px.loadImage(P.ref, 1)
  local map = px.loadImage(P.map, 1)
  local N, D, R = 144, 48, 3
  local Z = 3
  local fonds = {}
  for a, b in (P.fonds or "0,0"):gmatch("(%d+),(%d+)") do fonds[#fonds + 1] = { tonumber(a), tonumber(b) } end

  local function frame(img, i)
    local f = Image(N, N, ColorMode.RGB)
    for y = 0, N - 1 do for x = 0, N - 1 do f:drawPixel(x, y, img:getPixel(i * N + x, y)) end end
    return f
  end

  -- marges de chaque frame native
  for i = 0, 3 do
    local f = frame(mine, i)
    local x0, y0, x1, y1 = N, N, -1, -1
    for y = 0, N - 1 do for x = 0, N - 1 do
      if px.pc.rgbaA(f:getPixel(x, y)) > 0 then
        x0 = math.min(x0, x); x1 = math.max(x1, x); y0 = math.min(y0, y); y1 = math.max(y1, y)
      end
    end end
    print(string.format("[marges] frame %d : x %d..%d  y %d..%d  (natif %d)  -> unites x %.1f..%.1f y %.1f..%.1f",
      i + 1, x0, x1, y0, y1, N, x0 / R, (x1 + 1) / R, y0 / R, (y1 + 1) / R))
    if x0 == 0 or y0 == 0 or x1 == N - 1 or y1 == N - 1 then print("[!] frame " .. (i + 1) .. " touche le bord du cadre") end
  end

  local small = {}
  for i = 0, 3 do small[i] = px.downscale(frame(mine, i), R, D, D) end
  local pad = 8
  local cell = N
  local W = pad + 5 * (cell + pad)
  local H = pad + #fonds * (cell + pad)
  local out = Image(W, H, ColorMode.RGB)
  local bg = px.hex("3a3440")
  for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end
  -- Sur le telephone vise, le zoom entier du monde vaut 3 pixels d'ecran par
  -- unite (Game.resize) : la frame native 144x144 s'y affiche pixel pour
  -- pixel, sur la carte agrandie x3. C'est ce rendu-la qu'on pose ici.
  local function put(img, ox, oy, mx, my, i)
    for y = 0, cell - 1 do
      for x = 0, cell - 1 do
        local v = img:getPixel(i * N + x, y)
        if px.pc.rgbaA(v) == 0 then v = map:getPixel(mx + x // Z, my + y // Z) end
        out:drawPixel(ox + x, oy + y, v)
      end
    end
  end
  for r, f in ipairs(fonds) do
    local oy = pad + (r - 1) * (cell + pad)
    put(ref, pad, oy, f[1], f[2], 0)
    for i = 0, 3 do put(mine, pad + (i + 1) * (cell + pad), oy, f[1], f[2], i) end
  end
  local name = P.name or "controle"
  px.savePng(P.out .. "/" .. name .. ".png", out)

  -- zoom x8 des 4 frames reduites
  local strip = Image(4 * D, D, ColorMode.RGB)
  for i = 0, 3 do strip:drawImage(small[i], Point(i * D, 0)) end
  px.zoom(P.out .. "/" .. name .. "_zoom.png", strip, 8, 0, 0, 4 * D, D)
  print("[ok] " .. P.host_out .. "\\" .. name .. ".png")
end)
