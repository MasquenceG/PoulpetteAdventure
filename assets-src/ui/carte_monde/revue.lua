-- Planche de revue de la carte du monde : ce que montre WorldMapPanel sur le
-- telephone vise (915x412 CSS, densite 2,625 -> zoom entier 3, vue de
-- 800x360 unites, fond decale de (-80, -36)), en unites monde : fond,
-- trajets (memes pas que drawPixelDashes), marqueurs, mini-Poulpette.
--
--   .\ase.ps1 lua assets-src\ui\carte_monde\revue.lua --out assets-src\.apercu build=assets-src\ui\carte_monde\build
--
-- Sorties : carte_monde_telephone_x1.png (la vue entiere, 1 unite = 1 px),
-- carte_monde_telephone_x3.png (taille reelle a l'ecran : 3 pixels par unite)
-- et des zooms x3 sur chaque destination.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
local B = app.params.build
local bg = px.loadImage(B .. "/world_map_bg.png")
local function sheet(name) return px.loadImage(B .. "/" .. name .. ".png") end
local VW, VH, OX, OY = 800, 360, -80, -36
local img = Image(VW, VH, ColorMode.RGB)
local deepDark = px.hex("172f6e")
for y = 0, VH - 1 do for x = 0, VW - 1 do img:drawPixel(x, y, deepDark) end end
img:drawImage(bg, Point(OX, OY))
local function plot(x, y, c) if x >= 0 and y >= 0 and x < VW and y < VH then img:drawPixel(x, y, c) end end
local function dashes(pts, col, on, period)
  local cur = 0
  for i = 1, #pts - 1 do
    local a, b = pts[i], pts[i + 1]
    local steps = math.max(1, math.floor(math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2) + 0.5))
    for s = 0, steps do
      if cur % period < on then
        local t = s / steps
        plot(math.floor(OX + a[1] + (b[1] - a[1]) * t + 0.5), math.floor(OY + a[2] + (b[2] - a[2]) * t + 0.5), col)
      end
      cur = cur + 1
    end
  end
end
local A = { guilis = { 360, 184 }, dodo = { 608, 128 }, normandie = { 256, 262 }, luxembourg = { 688, 276 } }
local ROUTE = { { 256, 262 }, { 268, 267 }, { 286, 275 }, { 307, 282 }, { 330, 288 }, { 357, 291 }, { 387, 293 }, { 419, 295 }, { 450, 296 }, { 480, 298 }, { 510, 300 }, { 540, 301 }, { 570, 300 }, { 602, 295 }, { 637, 288 }, { 667, 281 }, { 688, 276 } }
local foam, amber = px.hex("f2fbff"), px.hex("efc321")
dashes({ A.guilis, A.dodo }, foam, 3, 6)
dashes({ A.guilis, A.normandie }, foam, 3, 6)
dashes(ROUTE, amber, 1, 3)
local function frame(s, i, fw, cx, cy)
  local fh = s.height
  local x0, y0 = math.floor(cx - fw / 2 + 0.5), math.floor(cy - fh / 2 + 0.5)
  for y = 0, fh - 1 do
    for x = 0, fw - 1 do
      local v = s:getPixel(i * fw + x, y)
      if px.pc.rgbaA(v) > 0 then plot(x0 + x, y0 + y, v) end
    end
  end
end
local st = { guilis = 0, dodo = tonumber(app.params.dodo or "0"), normandie = 1, luxembourg = 0 }
for _, k in ipairs({ "guilis", "dodo", "normandie", "luxembourg" }) do
  frame(sheet("map_marker_" .. k), st[k], 32, OX + A[k][1], OY + A[k][2])
end
frame(sheet("map_poulpette"), 0, 24, OX + A.guilis[1], OY + A.guilis[2] - 17)
local out = app.params.out
px.savePng(out .. "/carte_monde_telephone_x1.png", img)
px.zoom(out .. "/carte_monde_telephone_x3.png", img, 3)
px.zoom(out .. "/carte_monde_iles_x3.png", img, 3, 180, 50, 420, 150)
px.zoom(out .. "/carte_monde_continent_x3.png", img, 3, 130, 190, 560, 140)
print("[ok] revue carte du monde")
end)
