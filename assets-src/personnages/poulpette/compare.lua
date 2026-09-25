-- Avant / apres, a la taille ou le jeu les dessine (48 unites), agrandis k fois
-- au plus proche voisin sur de l'herbe : a gauche la planche actuelle du jeu
-- (74 px ramenes a 48, comme le fait le canvas), a droite le vrai pixel art.
--
--   ..\..\ase.ps1 lua compare.lua old=/host/.../poulpette_idle.png new=/host/.../poulpette_idle.png k=4
local ok, err = pcall(function()
  local pc = app.pixelColor
  local k = tonumber(app.params.k or "4")
  local function frame1(path)
    local spr = app.open(path)
    local img = Image(spr.width, spr.height, ColorMode.RGB)
    img:drawSprite(spr, 1)
    spr:close()
    local fw = img.height -- planches carrees : largeur d'une frame = hauteur
    local f = Image(fw, fw, ColorMode.RGB)
    f:drawImage(img, Point(0, 0))
    return f
  end
  local old, new = frame1(app.params.old), frame1(app.params.new)
  local S = 48
  local W, H = S * 2 + 16, S + 8
  local out = Image(W * k, H * k, ColorMode.RGB)
  math.randomseed(3)
  local grass = { pc.rgba(104, 158, 70), pc.rgba(96, 148, 64), pc.rgba(114, 168, 76) }
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local r = math.random()
      local c = r < 0.15 and grass[2] or (r < 0.25 and grass[3] or grass[1])
      local function put(img, ox)
        local u, v = x - ox, y - 4
        if u >= 0 and u < S and v >= 0 and v < S then
          local p = img:getPixel(u * img.width // S, v * img.height // S)
          if pc.rgbaA(p) > 128 then c = p end
        end
      end
      put(old, 4)
      put(new, S + 12)
      for dy = 0, k - 1 do for dx = 0, k - 1 do out:drawPixel(x * k + dx, y * k + dy, c) end end
    end
  end
  local s = Sprite(out.width, out.height, ColorMode.RGB)
  s:newCel(s.layers[1], 1, out, Point(0, 0))
  s:saveAs(app.params.out .. "/" .. (app.params.name or "poulpette_avant_apres") .. ".png")
  print("[ok] " .. (app.params.name or "poulpette_avant_apres") .. ".png")
end)
if not ok then print("[erreur] " .. tostring(err)); error("", 0) end
