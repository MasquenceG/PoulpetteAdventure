-- Planche de revue : toutes les animations de Poulpette, une ligne chacune,
-- agrandies au plus proche voisin sur un fond d'herbe unie (pour juger le
-- contraste en situation). Lit les PNG construits par `ase.ps1 build`.
--
--   ..\..\ase.ps1 lua planche.lua dir=/host/c/.../output/aseprite/poulpette k=3
local ok, err = pcall(function()
  local pc = app.pixelColor
  local k = tonumber(app.params.k or "3")
  local names = { "idle", "walk_down", "walk_up", "walk_side", "attack", "attack_up", "attack_side", "dash" }
  local sheets = {}
  local w, h = 0, 0
  for _, n in ipairs(names) do
    local path = app.params.dir .. "/poulpette_" .. n .. ".png"
    if app.fs.isFile(path) then
      local spr = app.open(path)
      local img = Image(spr.width, spr.height, ColorMode.RGB)
      img:drawSprite(spr, 1)
      spr:close()
      sheets[#sheets + 1] = img
      w = math.max(w, img.width)
      h = h + img.height + 2
    end
  end
  local grass, grass2 = pc.rgba(104, 158, 70), pc.rgba(96, 148, 64)
  local out = Image(w * k, h * k, ColorMode.RGB)
  local y0 = 0
  for _, img in ipairs(sheets) do
    for y = 0, (img.height + 2) * k - 1 do
      for x = 0, w * k - 1 do
        local sx, sy = x // k, y // k
        local c = ((sx // 48 + (y0 // 50)) % 2 == 0) and grass or grass2
        if sy < img.height and sx < img.width then
          local v = img:getPixel(sx, sy)
          if pc.rgbaA(v) > 0 then c = v end
        end
        out:drawPixel(x, y0 * k + y, c)
      end
    end
    y0 = y0 + img.height + 2
  end
  local s = Sprite(out.width, out.height, ColorMode.RGB)
  s:newCel(s.layers[1], 1, out, Point(0, 0))
  s:saveAs(app.params.out .. "/poulpette_planche.png")
  print("[ok] poulpette_planche.png (" .. #sheets .. " animations)")
end)
if not ok then print("[erreur] " .. tostring(err)); error("", 0) end
