-- Avant / apres, a la taille ou le jeu les dessine (48 unites), agrandis k fois
-- au plus proche voisin sur de l'herbe. Une ligne par animation : a gauche
-- les 4 frames de l'ancienne planche (ramenees a 48, comme le fait le
-- canvas), a droite les 4 frames de la nouvelle.
--
--   .\ase.ps1 lua assets-src\personnages\poulpette\compare.lua olddir=<dossier des anciens PNG> newdir=assets-src\personnages\poulpette\build k=3
--
-- (anciens PNG : par exemple `git archive <commit> public/assets | tar -x`)
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local pc = px.pc
  local k = tonumber(app.params.k or "3")
  local names = { "idle", "walk_down", "walk_up", "walk_side", "attack", "attack_up", "attack_side", "dash" }
  local S, GAP, SEP = 48, 2, 10
  local rowW = 4 * S + 3 * GAP
  local W, H = rowW * 2 + SEP + 8, #names * (S + GAP) + 6
  local out = Image(W * k, H * k, ColorMode.RGB)
  local grass = { pc.rgba(108, 182, 74), pc.rgba(99, 171, 68), pc.rgba(120, 192, 82) }
  local canvas = {}
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local h = px.hash(x, y, 7)
      canvas[y * W + x] = (h < 0.12) and grass[2] or ((h < 0.2) and grass[3] or grass[1])
    end
  end
  local function put(img, fw, f, ox, oy)
    for v = 0, S - 1 do
      for u = 0, S - 1 do
        local p = img:getPixel(f * fw + u * fw // S, v * fw // S)
        if pc.rgbaA(p) > 128 then canvas[(oy + v) * W + ox + u] = p end
      end
    end
  end
  for r, n in ipairs(names) do
    local oy = 3 + (r - 1) * (S + GAP)
    for side, dir in ipairs({ app.params.olddir, app.params.newdir }) do
      local img = px.loadImage(dir .. "/poulpette_" .. n .. ".png")
      local fw = img.height
      for f = 0, 3 do put(img, fw, f, 4 + (side - 1) * (rowW + SEP) + f * (S + GAP), oy) end
    end
  end
  for y = 0, H * k - 1 do
    for x = 0, W * k - 1 do out:drawPixel(x, y, canvas[(y // k) * W + x // k]) end
  end
  local name = app.params.name or "poulpette_avant_apres"
  px.savePng((app.params.preview or app.params.out) .. "/" .. name .. ".png", out)
  print("[ok] " .. name .. ".png")
end)
