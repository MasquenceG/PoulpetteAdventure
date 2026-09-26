-- Controle d'un PNJ dessine en resolution native (x3) : ses 4 frames posees
-- sur la vraie carte ou il apparait, comme le moteur les dessine, a cote
-- d'autres sprites deja valides (Poulpette...) pour juger l'echelle. Rien
-- n'est livre.
--
--   .\ase.ps1 lua assets-src\personnages\controle_pnj.lua --out <dossier> map=<carte.png> view=x,y,w,h s1=<planche.png> o1=<options> [s2=... o2=...] [name=controle]
--
--   view    : zone de la carte en unites monde (1 pixel de la carte = 1 unite)
--   options : "fw,fh,dw,dh,frame,cx,cy[,f]" : cadre natif, taille dessinee
--             (unites), frame (1..n, ou "a" = la frame du panneau), centre
--             monde (comme SpriteBank.draw), f = miroir
--
-- Sorties : <name>.png, 4 panneaux (un par frame) au zoom entier 3 du
-- telephone vise (un PNJ natif x3 s'y affiche pixel pour pixel), puis
-- <name>_x1.png : les memes au zoom 1 (le pire cas, reduction au plus proche
-- voisin), agrandis x3 pour les regarder. Affiche les marges de chaque frame
-- du premier sprite (rien ne doit toucher le bord du cadre).
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local P = app.params
  local map = px.loadImage(P.map, 1)
  local vx, vy, vw, vh = P.view:match("(%d+),(%d+),(%d+),(%d+)")
  vx, vy, vw, vh = tonumber(vx), tonumber(vy), tonumber(vw), tonumber(vh)

  local sprites = {}
  for i = 1, 8 do
    local s, o = P["s" .. i], P["o" .. i]
    if s and o then
      local f = {}
      for part in o:gmatch("[^,]+") do f[#f + 1] = part end
      local sp = {
        img = px.loadImage(s, 1),
        fw = tonumber(f[1]), fh = tonumber(f[2]), dw = tonumber(f[3]), dh = tonumber(f[4]),
        frame = f[5], cx = tonumber(f[6]), cy = tonumber(f[7]), flip = f[8] == "f",
      }
      sp.n = sp.img.width // sp.fw
      sprites[#sprites + 1] = sp
    end
  end
  table.sort(sprites, function(a, b) return a.cy < b.cy end)

  -- marges du premier sprite declare
  local first = px.loadImage(P.s1, 1)
  local fw, fh = tonumber(P.o1:match("^(%d+)")), tonumber(P.o1:match("^%d+,(%d+)"))
  for i = 0, first.width // fw - 1 do
    local x0, y0, x1, y1 = fw, fh, -1, -1
    for y = 0, fh - 1 do for x = 0, fw - 1 do
      if px.pc.rgbaA(first:getPixel(i * fw + x, y)) > 0 then
        x0 = math.min(x0, x); x1 = math.max(x1, x); y0 = math.min(y0, y); y1 = math.max(y1, y)
      end
    end end
    print(string.format("[marges] frame %d : x %d..%d  y %d..%d  (cadre %dx%d)", i + 1, x0, x1, y0, y1, fw, fh))
    if x0 == 0 or y0 == 0 or x1 == fw - 1 or y1 == fh - 1 then print("[!] frame " .. (i + 1) .. " touche le bord du cadre") end
  end

  local function panel(Z, f)
    local out = Image(vw * Z, vh * Z, ColorMode.RGB)
    for oy = 0, vh * Z - 1 do
      for ox = 0, vw * Z - 1 do
        local wx, wy = vx + (ox + 0.5) / Z, vy + (oy + 0.5) / Z
        local v = map:getPixel(math.floor(wx), math.floor(wy))
        for _, sp in ipairs(sprites) do
          local dx = math.floor(sp.cx - sp.dw / 2 + 0.5)
          local dy = math.floor(sp.cy - sp.dh / 2 + 0.5)
          local lx, ly = wx - dx, wy - dy
          if lx >= 0 and ly >= 0 and lx < sp.dw and ly < sp.dh then
            local sx = math.floor(lx * sp.fw / sp.dw)
            local sy = math.floor(ly * sp.fh / sp.dh)
            if sp.flip then sx = sp.fw - 1 - sx end
            local fr = (sp.frame == "a") and (f % sp.n) or (tonumber(sp.frame) - 1)
            local c = sp.img:getPixel(fr * sp.fw + sx, sy)
            if px.pc.rgbaA(c) > 0 then v = c end
          end
        end
        out:drawPixel(ox, oy, v)
      end
    end
    return out
  end

  local function sheet(Z, k)
    local pad = 6
    local W = pad + 4 * (vw * Z * k + pad)
    local H = vh * Z * k + 2 * pad
    local out = Image(W, H, ColorMode.RGB)
    local bg = px.hex("3a3440")
    for y = 0, H - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg) end end
    for f = 0, 3 do
      local p = panel(Z, f)
      local ox = pad + f * (vw * Z * k + pad)
      for y = 0, vh * Z * k - 1 do
        for x = 0, vw * Z * k - 1 do out:drawPixel(ox + x, pad + y, p:getPixel(x // k, y // k)) end
      end
    end
    return out
  end

  local name = P.name or "controle"
  px.savePng(P.out .. "/" .. name .. ".png", sheet(3, 1))
  px.savePng(P.out .. "/" .. name .. "_x1.png", sheet(1, 3))
  print("[ok] " .. P.host_out .. "\\" .. name .. ".png")
end)
