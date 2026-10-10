-- Planches de revue de l'avant-plan 2.5D d'une carte (cartes/avant.lua).
--
--   .\ase.ps1 lua assets-src\cartes\avant_revue.lua --out <dossier> fond=<map_x.png> avant=<map_x_avant.png> json=<map_x_avant.json> sprite=public\assets\poulpette_idle.png
--
-- Ecrit dans --out :
--   <carte>_avant_seul.png        les pieces seules a leur place, sur damier de 8 px (x1)
--   <carte>_avant_masque.png      le fond, assombri hors de l'avant-plan (x1) : ce qui passera devant
--   <carte>_avant_seul_<zone>_x3.png  zooms x3 de l'avant seul
--   <carte>_poulpette_<pose>_x3.png   Poulpette (frame 1) posee a une position reelle de la
--                                 grille : a gauche le rendu actuel (fond puis entite), a droite
--                                 avec l'avant-plan (fond, entite, pieces), zoom x3
--   <carte>_poulpette_x3.png      toutes les poses empilees
-- Les poses et les zones de chaque carte sont dans POSES / ZONES (centre de
-- l'entite en unites monde, comme Player.x/y : cadre 48x48 centre dessus,
-- cercle de collision de rayon 12).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local pc = px.pc
local P = app.params
local out = P.out

local POSES = {
  audun = {
    -- mirabellier (9,9) : collee au nord de sa case (y = 9*32 - 12)
    { "derriere_arbre", 316, 276 },
    -- Dernier appartement (cases 20..28 x 12..17) : flanc est, rangee 15
    { "cote_facade", 940, 496 },
    -- devant sa facade, au sud de la rangee 17 (y = 18*32 + 12)
    { "devant_facade", 752, 590 },
    -- derriere lui, au nord de la rangee 12 (y = 12*32 - 12)
    { "derriere_facade", 784, 372 },
  },
}
local ZONES = {
  audun = {
    { "verger", 0, 40, 500, 420 },
    { "dernier", 600, 300, 380, 300 },
    { "carrefour", 1120, 130, 400, 240 },
    { "mine", 600, 700, 360, 260 },
  },
}

-- json : {"map":"x","width":W,"height":H,"pieces":[[sx,sy,w,h,dx,dy,yb],...]}
local f = io.open(P.json, "r") or error("json illisible : " .. tostring(P.json), 0)
local txt = f:read("a"); f:close()
local map = txt:match('"map"%s*:%s*"([^"]+)"')
local MW = tonumber(txt:match('"width"%s*:%s*(%d+)'))
local MH = tonumber(txt:match('"height"%s*:%s*(%d+)'))
local pieces = {}
for a in txt:match('"pieces"%s*:%s*%[(.*)%]'):gmatch("%[([%d,%s%-]+)%]") do
  local v = {}
  for n in a:gmatch("%-?%d+") do v[#v + 1] = tonumber(n) end
  pieces[#pieces + 1] = v
end

local fond = px.loadImage(P.fond)
local atlas = px.loadImage(P.avant)
local strip = px.loadImage(P.sprite)
assert(fond.width == MW and fond.height == MH, "fond et json de tailles differentes")

-- calque d'avant-plan reconstruit a la taille de la carte (transparent ailleurs)
local layer = Image(MW, MH, ColorMode.RGB)
for _, p in ipairs(pieces) do
  local sx, sy, w, h, dx, dy = p[1], p[2], p[3], p[4], p[5], p[6]
  for v = 0, h - 1 do for u = 0, w - 1 do
    local c = atlas:getPixel(sx + u, sy + v)
    if pc.rgbaA(c) == 255 then layer:drawPixel(dx + u, dy + v, c) end
  end end
end

-- 1. avant seul sur damier, et masque
local LT, DK = pc.rgba(214, 214, 214), pc.rgba(168, 168, 168)
local seul = Image(MW, MH, ColorMode.RGB)
local masque = Image(MW, MH, ColorMode.RGB)
for y = 0, MH - 1 do for x = 0, MW - 1 do
  local c = layer:getPixel(x, y)
  if pc.rgbaA(c) == 255 then
    seul:drawPixel(x, y, c); masque:drawPixel(x, y, c)
  else
    seul:drawPixel(x, y, ((x // 8 + y // 8) % 2 == 0) and LT or DK)
    local b = fond:getPixel(x, y)
    local function g(k) return math.floor(k * 0.35 + 30) end
    masque:drawPixel(x, y, pc.rgba(g(pc.rgbaR(b)), g(pc.rgbaG(b)), g(pc.rgbaB(b))))
  end
end end
px.savePng(out .. "/" .. map .. "_avant_seul.png", seul)
px.savePng(out .. "/" .. map .. "_avant_masque.png", masque)
for _, z in ipairs(ZONES[map] or {}) do
  px.zoom(out .. "/" .. map .. "_avant_seul_" .. z[1] .. "_x3.png", seul, 3, z[2], z[3], z[4], z[5])
end

-- 2. Poulpette aux positions reelles : sans / avec avant-plan
local CW, CH, K, SEP = 112, 96, 3, 6
local function crop(img, x0, y0)
  local o = Image(CW, CH, ColorMode.RGB)
  for y = 0, CH - 1 do for x = 0, CW - 1 do
    local xx, yy = x0 + x, y0 + y
    if xx >= 0 and yy >= 0 and xx < MW and yy < MH then o:drawPixel(x, y, img:getPixel(xx, yy)) end
  end end
  return o
end
local function over(dst, src, ox, oy, sx0, sy0, w, h)
  for y = 0, h - 1 do for x = 0, w - 1 do
    local c = src:getPixel(sx0 + x, sy0 + y)
    if pc.rgbaA(c) == 255 then
      local X, Y = ox + x, oy + y
      if X >= 0 and Y >= 0 and X < dst.width and Y < dst.height then dst:drawPixel(X, Y, c) end
    end
  end end
end
local rowsImg = {}
for _, pose in ipairs(POSES[map] or {}) do
  local name, ex, ey = pose[1], pose[2], pose[3]
  local x0, y0 = ex - CW // 2, ey - 10 - CH // 2
  local sans = crop(fond, x0, y0)
  over(sans, strip, ex - 24 - x0, ey - 24 - y0, 0, 0, 48, 48)      -- moteur actuel : fond, entite
  local avec = crop(fond, x0, y0)
  over(avec, strip, ex - 24 - x0, ey - 24 - y0, 0, 0, 48, 48)
  over(avec, layer, 0, 0, x0, y0, CW, CH)                            -- puis les pieces
  local row = Image(CW * 2 + SEP, CH, ColorMode.RGB)
  row:clear(pc.rgba(40, 32, 44))
  row:drawImage(sans, Point(0, 0)); row:drawImage(avec, Point(CW + SEP, 0))
  px.zoom(out .. "/" .. map .. "_poulpette_" .. name .. "_x3.png", row, K)
  rowsImg[#rowsImg + 1] = row
end
if #rowsImg > 0 then
  local all = Image(CW * 2 + SEP, #rowsImg * (CH + SEP) - SEP, ColorMode.RGB)
  all:clear(pc.rgba(40, 32, 44))
  for k, r in ipairs(rowsImg) do all:drawImage(r, Point(0, (k - 1) * (CH + SEP))) end
  px.zoom(out .. "/" .. map .. "_poulpette_x3.png", all, K)
end
print(string.format("[ok] %s : %d pieces, planches dans %s", map, #pieces, P.host_out or out))
end)
