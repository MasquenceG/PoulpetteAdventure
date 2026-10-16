-- @livrable
-- Boulangerie « O PÉTRIN D'AUDUN » (Audun-le-Tiche). Vrai pixel art,
-- 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre boulangerie_audun
--
-- 448x288 : 14x9 cases de 32. Une boulangerie lorraine chaleureuse un jour de
-- pluie : sol de carreaux de ciment creme a cabochons terre cuite, murs
-- creme et soubassement de carreaux blancs, plinthe de bois. Contre le mur du
-- fond : le presentoir des tartes (Tile.Shelf, cases 2..5 de la rangee 1),
-- presque vide (une seule tarte aux mirabelles, des napperons vides et un
-- petit carton : les Guepes ont tout pris), et le four a pain de brique
-- (Tile.KitchenUnit, cases 10..12) dont la gueule rougeoie sur le carrelage.
-- Le comptoir de bois (Tile.BarCounter, cases 1..8 de la rangee 3) : vitrine
-- de viennoiseries, corbeille de baguettes, vieille caisse de laiton. La
-- Boulangere (sprite du moteur) se tient derriere, case (6,2), laissee
-- degagee. Deux tables de degustation de marbre (Tile.TableWhite) cote rue.
--
-- Teintes reservees : celles du sprite de la Boulangere, des placeholders
-- (PNJ et tuiles) et de la Guepe n'apparaissent nulle part (R:finish).
--
-- Grille recalculee comme BoulangerieAudunInterior.ts, comparee a
-- grille_boulangerie_audun.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts boulangerieAudun > assets-src/cartes/boulangerie_audun/grille_boulangerie_audun.json"
-- a refaire si BoulangerieAudunInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "boulangerieAudun", file = "boulangerie_audun", TW = 14, TH = 9, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for x = 2, 5 do R:set(x, 1, Tl.Shelf) end
for x = 10, 12 do R:set(x, 1, Tl.KitchenUnit) end
for x = 1, 8 do R:set(x, 3, Tl.BarCounter) end
for _, x in ipairs({ 3, 4, 9, 10 }) do R:set(x, 6, Tl.TableWhite) end
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  from_audun = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  boulangereSpot = { 6.5 * T, 2.5 * T },
  counter = { 5 * T, 3.5 * T },
  display = { 4 * T, 1.5 * T },
  oven = { 12 * T, 1.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("33282a")
local LINE = C("2e2426")
local P = {
  capDk = C("a89a86"), cap = C("b9ab96"), capLt = C("cabda8"), miter = C("b2a490"),
  -- enduit creme, carreaux blancs du soubassement
  pl = C("efe2c8"), plDk = C("e2d4b8"), plLt = C("f6ecd6"),
  tile = C("f4f2ea"), tileJ = C("c9c6bc"), tileSh = C("e2dfd4"),
  plinthe = C("7a5236"), plintheDk = C("5a3a24"), plintheLt = C("98683f"),
  lBase = C("e6d8bc"), rBase = C("ecdfc6"),
  bBase = C("e0d2b6"), bSeam = C("c4b69a"), bLt = C("ece0c8"),
  -- carreaux de ciment
  fA = C("e8dcc2"), fB = C("e0d3b8"), fJ = C("bfb092"), fLt = C("f0e6d0"), cab = C("a8583a"), cabDk = C("7e3e28"),
  -- bois du mobilier
  w1 = C("4a2c1a"), w2 = C("6e4428"), w3 = C("8e5c36"), w4 = C("ad7a4a"), w5 = C("c99a66"),
  -- vitrines
  glass = C("bfdbe0"), glassLt = C("e4f2f2"), glassDk = C("9cc0c8"),
  -- pains et viennoiseries
  b1 = C("7e4a22"), b2 = C("a4682c"), b3 = C("c98d44"), b4 = C("e6b872"),
  -- brique du four, braise
  br1 = C("5a2a20"), br2 = C("7a3a2a"), br3 = C("944a38"), br4 = C("b06048"), mortar = C("6e5048"),
  ember = C("ff9a3a"), emberLt = C("ffd27a"), emberDk = C("d0502a"), soot = C("2a1a16"),
  -- marbre des tables
  m1 = C("cfccc4"), m2 = C("e6e3dc"), m3 = C("f6f4ee"),
  brass = C("c9a446"), brassLt = C("ead07a"), brassDk = C("8a6a26"),
  napkin = C("f2ece0"), napkinDk = C("d6cdb8"),
  mira = C("eec24a"), miraDk = C("c8901c"), miraLt = C("f8dc78"),
}

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y >= 28 then return (y == 28) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe) end
    if y >= 17 then
      -- carreaux blancs biseautes (8x4, joints decales)
      local row = (y - 17) // 4
      local u, v = (x + (row % 2) * 4) % 8, (y - 17) % 4
      if v == 3 or u == 7 then return P.tileJ end
      if v == 2 then return P.tileSh end
      return P.tile
    end
    if y == 16 then return P.plDk end
    return (y == 3) and P.plDk or P.pl
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.plLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return P.plintheDk end
    if d == T - 2 or d == T - 3 then return P.plinthe end
    if d >= T - 12 and d <= T - 4 then return ((y % 8) == 0) and P.tileJ or P.tile end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ sol : carreaux de ciment a cabochons
R:paintFloor(function(x, y)
  local fx, fy = x - R.FX0, y - R.FY0
  local u, v = fx % 16, fy % 16
  -- cabochon terre cuite aux coins des carreaux (losange de 5 px)
  local du, dv = math.min(u, 16 - u), math.min(v, 16 - v)
  if du + dv <= 2 then return (du + dv == 2) and P.cabDk or P.cab end
  if u == 0 or v == 0 then return P.fJ end
  local id = hash(fx // 16, fy // 16, 9501)
  local col = (id < 0.3) and P.fB or P.fA
  if u == 1 or v == 1 then col = P.fLt end
  return col
end)

-- ------------------------------------------------------------------ mur du fond : ardoise, horloge, gerbe de ble
R.cur = "wall_decor"
do
  -- ardoise des pains (entre le presentoir et le four)
  local x0, x1, y0, y1 = 206, 262, 4, 24
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, P.w3)
  for y = y0, y1 do R:dput(x0, y, P.w4) end
  R:drect(x0 + 2, y0 + 2, x1 - 2, y1 - 2, C("2e3632"))
  R:text(x0 + 5, y0 + 4, "PAIN", C("eceae0"))
  R:text(x0 + 5, y0 + 11, "TARTES", C("f6d34a"))
  R:drect(x0 + 30, y0 + 6, x0 + 46, y0 + 6, C("9a9a92"))
  R:drect(x0 + 34, y0 + 13, x0 + 50, y0 + 13, C("9a9a92"))
  -- horloge ronde
  local cx, cy = 288, 12
  for y = cy - 8, cy + 8 do for x = cx - 8, cx + 8 do
    local dd = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
    if dd <= 8 then R:dput(x, y, (dd > 7) and LINE or ((dd > 6) and P.w3 or C("f6f2e6"))) end
  end end
  R:dline(cx, cy, cx, cy - 5, LINE); R:dline(cx, cy, cx + 3, cy + 2, LINE)
  -- gerbe de ble seche accrochee au mur (a gauche du presentoir)
  local gx = 44
  for k = -2, 2 do R:dline(gx + k * 2, 6, gx + k, 22, C("c9a456")) end
  for k = -2, 2 do R:drect(gx + k * 3 - 1, 4, gx + k * 3, 8, C("e0c070")) end
  R:drect(gx - 3, 15, gx + 3, 16, C("b8373a"))
  R:shade(R.wallShadow, gx + 4, 6, gx + 6, 22)
end

-- ------------------------------------------------------------------ presentoir des tartes (cases 2..5, rangee 1)
R.cur = "display"
do
  local x0, x1 = 2 * T + 2, 6 * T - 3
  -- dosseret d'etageres monte sur le mur
  R:drect(x0 - 1, 4, x1 + 1, 40, LINE)
  R:drect(x0, 5, x1, 39, P.w2)
  for y = 5, 39 do R:dput(x0, y, P.w3); R:dput(x1, y, P.w1) end
  for _, sy in ipairs({ 18, 32 }) do R:drect(x0 + 1, sy, x1 - 1, sy + 1, P.w4); R:drect(x0 + 1, sy + 2, x1 - 1, sy + 2, P.w1) end
  R:drect(x0 + 1, 5, x1 - 1, 6, P.w4)
  -- etagere du haut : pains de campagne et brioches
  for k = 0, 5 do
    local cx = x0 + 10 + k * 20
    local brioche = (k % 2 == 1)
    for y = 9, 17 do for x = cx - 7, cx + 7 do
      local dx, dy = (x + 0.5 - cx) / 7.5, (y + 0.5 - 17.5) / 8.5
      if dx * dx + dy * dy <= 1 then
        local c = brioche and P.b4 or P.b3
        if dx > 0.45 then c = brioche and P.b3 or P.b2 elseif dy < -0.6 or dx < -0.5 then c = brioche and C("f2d090") or P.b4 end
        R:dput(x, y, c)
      end
    end end
    if not brioche then R:dline(cx - 3, 12, cx + 2, 15, P.b2) else R:drect(cx - 2, 8, cx + 1, 10, P.b4); R:dput(cx - 1, 8, C("f2d090")) end
  end
  -- etagere du milieu : napperons vides, une seule tarte aux mirabelles, petit carton
  for k = 0, 3 do
    local cx = x0 + 16 + k * 30
    for y = 25, 31 do for x = cx - 11, cx + 11 do
      local d = ((x + 0.5 - cx) / 11) ^ 2 + ((y + 0.5 - 28.5) / 3.6) ^ 2
      if d <= 1 then R:dput(x, y, (d > 0.75 and ((x + y) % 2 == 0)) and P.napkinDk or P.napkin) end
    end end
    if k == 1 then
      -- la derniere tarte aux mirabelles
      for y = 22, 30 do for x = cx - 9, cx + 9 do
        local d = ((x + 0.5 - cx) / 9) ^ 2 + ((y + 0.5 - 26.5) / 3.8) ^ 2
        if d <= 1 then
          local c = (d > 0.6) and P.b3 or (((x + y) % 3 == 0) and P.miraDk or P.mira)
          if d > 0.6 and y > 27 then c = P.b2 end
          if d <= 0.6 and y < 25 then c = P.miraLt end
          R:dput(x, y, c)
        end
      end end
    end
  end
  -- carton « PLUS DE MIRABELLES » (un point d'interrogation suffit a 3x)
  R:drect(x0 + 95, 20, x0 + 107, 30, LINE); R:drect(x0 + 96, 21, x0 + 106, 29, C("f6f2e6"))
  R:text(x0 + 99, 23, "?", C("b8373a"))
  -- vitrine basse de la case (verre sur bois), au pied du dosseret
  R:drect(x0 - 1, 40, x1 + 1, 62, LINE)
  R:drect(x0, 41, x1, 61, P.w3)
  R:drect(x0, 41, x1, 42, P.w5)
  R:drect(x0 + 3, 44, x1 - 3, 56, P.glass)
  for x = x0 + 3, x1 - 3 do R:dput(x, 44, P.glassLt) end
  -- sur le plateau vitre : choux et eclairs
  for k = 0, 9 do
    local cx = x0 + 9 + k * 11
    if k % 3 ~= 2 then
      R:drect(cx - 3, 49, cx + 3, 53, P.b3); R:drect(cx - 2, 48, cx + 2, 48, P.b4)
      R:drect(cx - 3, 49, cx + 3, 49, (k % 2 == 0) and C("6a3a24") or C("f2ece0"))
    end
  end
  for k = 0, 4 do R:dput(x0 + 8 + k * 25, 46, P.glassLt); R:dput(x0 + 9 + k * 25, 45, P.glassLt) end
  R:drect(x0, 58, x1, 61, P.w2); for x = x0, x1 do R:dput(x, 61, P.w1) end
  R:castShadow(x0, 41, x1, 62, 2)
end

-- ------------------------------------------------------------------ four a pain de brique (cases 10..12, rangee 1)
R.cur = "oven"
do
  local x0, x1 = 10 * T + 2, 13 * T - 3
  local cx = (x0 + x1 + 1) // 2
  -- massif de brique qui monte sur le mur, voute arrondie en haut
  for y = 2, 62 do
    for x = x0, x1 do
      local top = 2 + math.floor(((x - cx) / ((x1 - x0) / 2)) ^ 2 * 10)
      if y >= top then
        local row = (y - 2) // 4
        local u = (x + (row % 2) * 4) % 9
        local c = P.br3
        if (y - 2) % 4 == 3 or u == 8 then c = P.mortar
        elseif hash((x + (row % 2) * 4) // 9, row, 9601) < 0.2 then c = P.br2
        elseif hash((x + (row % 2) * 4) // 9, row, 9602) > 0.88 then c = P.br4 end
        if x <= x0 + 1 then c = P.br4 elseif x >= x1 - 2 then c = (c == P.mortar) and P.br1 or P.br2 end
        -- suie au-dessus de la gueule
        if y < 30 and y > 18 and math.abs(x - cx) < 20 - (30 - y) * 0.9 and c ~= P.mortar then c = P.br2 end
        R:dput(x, y, c)
        if y == top then R:dput(x, y - 1, LINE) end
      end
    end
  end
  for y = 2, 62 do
    for _, x in ipairs({ x0 - 1, x1 + 1 }) do
      local top = 2 + math.floor(((x - cx) / ((x1 - x0) / 2)) ^ 2 * 10)
      if y >= top - 1 then R:dput(x, y, LINE) end
    end
  end
  -- tablette de pierre devant la gueule
  R:drect(x0 + 6, 52, x1 - 6, 56, C("b8ae9c")); R:drect(x0 + 6, 52, x1 - 6, 52, C("d6ccb8")); R:drect(x0 + 6, 57, x1 - 6, 57, LINE)
  -- gueule voutee, braises et lueur
  local mx0, mx1, my0, my1 = cx - 16, cx + 15, 30, 51
  for y = my0 - 3, my1 do for x = mx0 - 3, mx1 + 3 do
    local dx = (x + 0.5 - cx) / 19
    local arch = my0 - 3 + math.floor((1 - math.sqrt(math.max(0, 1 - dx * dx))) * 14)
    if y >= arch then
      local inner = (x >= mx0 and x <= mx1 and y >= arch + 3)
      if inner then
        local c = P.soot
        if y > my1 - 7 then
          c = ((x + y) % 3 == 0) and P.emberDk or (((x * 7 + y) % 5 == 0) and P.emberLt or P.ember)
        elseif y > my1 - 11 and hash(x, y, 9604) < 0.4 then c = P.emberDk end
        R:dput(x, y, c)
      else
        R:dput(x, y, (y <= arch + 1) and C("c8bca8") or C("a89c88"))      -- claveaux de pierre
      end
    end
  end end
  -- pelle a pain appuyee a gauche, fagot de bois a droite
  R:dline(x0 + 8, 24, x0 + 14, 58, P.w4); R:dline(x0 + 9, 24, x0 + 15, 58, P.w2)
  R:drect(x0 + 4, 16, x0 + 12, 25, P.w4); R:drect(x0 + 4, 16, x0 + 12, 16, P.w5); R:drect(x0 + 12, 17, x0 + 12, 25, P.w2)
  for k = 0, 3 do
    local ly = 46 + k * 4
    R:drect(x1 - 15, ly, x1 - 3, ly + 3, (k % 2 == 0) and P.w3 or P.w2)
    R:drect(x1 - 15, ly, x1 - 15, ly + 3, P.w5); R:drect(x1 - 3, ly + 1, x1 - 3, ly + 2, P.b4)
  end
  R:castShadow(x0, 30, x1, 62, 2)
  -- lueur des braises sur le carrelage devant le four (lumiere coloree)
  local glow = R:tintMask(function(p, c) return I.mix(p, c, "f0a050", 0.22) end)
  R:ellipseMask(glow, cx, 74, 40, 14)
end

-- ------------------------------------------------------------------ comptoir (cases 1..8, rangee 3)
R.cur = "counter"
do
  local x0, x1 = 1 * T, 9 * T - 4
  -- Le plateau commence SOUS les pieds de la Boulangere (centre (208,80),
  -- pieds en y 92 : le moteur la dessine apres la carte) : une bande de
  -- carrelage et son ombre de contact la posent au sol, derriere le comptoir.
  -- Peint plus haut (y 90), elle avait l'air debout sur le plateau.
  local yTop, yFace, yBot = 3 * T + 2, 3 * T + 10, 4 * T - 2
  R:drect(x0, yTop - 1, x1 + 1, yBot + 1, LINE)
  -- plateau de bois clair
  R:drect(x0, yTop, x1, yFace - 1, P.w4)
  for x = x0, x1 do R:dput(x, yTop, P.w5); R:dput(x, yFace - 1, P.w2) end
  for x = x0 + 30, x1, 46 do R:drect(x, yTop + 1, x, yFace - 2, P.w3) end
  -- facade : vitrine des viennoiseries (croissants, pains au chocolat)
  R:drect(x0, yFace, x1, yBot, P.w2)
  R:drect(x0 + 4, yFace + 3, x1 - 4, yBot - 6, P.glass)
  for x = x0 + 4, x1 - 4 do R:dput(x, yFace + 3, P.glassLt); R:dput(x, yBot - 6, P.glassDk) end
  for x = x0 + 4, x1 - 4, 58 do R:drect(x, yFace + 3, x + 1, yBot - 6, P.w3) end
  for k = 0, 21 do
    local cx = x0 + 12 + k * 11
    if cx < x1 - 8 then
      local cy = yFace + 9
      if k % 2 == 0 then
        -- croissant
        for _, p in ipairs({ { -4, 1 }, { -3, 0 }, { -2, -1 }, { -1, -1 }, { 0, -1 }, { 1, -1 }, { 2, 0 }, { 3, 1 } }) do
          R:dput(cx + p[1], cy + p[2], P.b3); R:dput(cx + p[1], cy + p[2] + 1, P.b2)
        end
        R:dput(cx - 1, cy - 1, P.b4); R:dput(cx, cy - 1, P.b4)
      else
        -- pain au chocolat
        R:drect(cx - 3, cy - 1, cx + 3, cy + 1, P.b3); R:drect(cx - 3, cy - 1, cx + 3, cy - 1, P.b4)
        R:dput(cx - 2, cy, C("4a2a1a")); R:dput(cx + 2, cy, C("4a2a1a"))
      end
    end
  end
  for k = 0, 4 do R:dput(x0 + 20 + k * 52, yFace + 6, P.glassLt); R:dput(x0 + 21 + k * 52, yFace + 5, P.glassLt) end
  R:drect(x0, yBot - 4, x1, yBot, P.w1); for x = x0, x1 do R:dput(x, yBot - 4, P.w3) end
  -- sur le plateau : baguettes couchees (gauche), cloche a gateau, caisse de laiton (droite)
  do
    -- trois baguettes couchees sur un papier, au bout du comptoir
    local bx = x0 + 8
    R:drect(bx, yTop + 2, bx + 50, yFace - 2, C("efe6d2")); R:drect(bx, yFace - 2, bx + 50, yFace - 2, C("cfc4ac"))
    for k = 0, 2 do
      local y = yTop + 3 + k * 3
      local xa, xb = bx + 3 + k * 2, bx + 47 - (2 - k) * 2
      R:drect(xa, y, xb, y + 1, P.b3); R:drect(xa + 1, y, xb - 1, y, P.b4)
      R:dput(xa - 1, y + 1, P.b2); R:dput(xb + 1, y + 1, P.b2); R:drect(xa, y + 2, xb, y + 2, P.b1)
      for gx = xa + 4, xb - 4, 7 do R:dput(gx, y, C("f6dea6")); R:dput(gx + 1, y, C("f6dea6")) end
    end
  end
  do
    local cx = x0 + 100
    for y = yTop - 6, yTop + 6 do for x = cx - 10, cx + 10 do
      local d = ((x + 0.5 - cx) / 10) ^ 2 + ((y + 0.5 - (yTop + 6)) / 12) ^ 2
      if d <= 1 and y <= yTop + 6 then
        local c = (d > 0.82) and C("a8c4ca") or C("d8eaec")
        if y >= yTop + 1 and math.abs(x - cx) < 7 then c = (y == yTop + 1) and P.b4 or P.b3 end   -- gateau
        R:dput(x, y, c)
      end
    end end
    R:dput(cx - 5, yTop - 1, P.glassLt); R:dput(cx - 4, yTop - 3, P.glassLt)
    R:drect(cx - 1, yTop - 8, cx + 1, yTop - 7, C("a8c4ca"))
  end
  do
    local rx = x0 + 214
    R:drect(rx - 1, yTop - 8, rx + 22, yTop + 5, LINE)
    R:drect(rx, yTop - 7, rx + 21, yTop + 4, P.brass)
    R:drect(rx, yTop - 7, rx + 21, yTop - 6, P.brassLt); R:drect(rx + 20, yTop - 6, rx + 21, yTop + 4, P.brassDk)
    R:drect(rx + 3, yTop - 7, rx + 18, yTop - 3, C("2e3632")); R:text(rx + 5, yTop - 7, "12", C("f6d34a"))
    for k = 0, 3 do R:drect(rx + 3 + k * 4, yTop - 2, rx + 5 + k * 4, yTop, C("f4f0e2")) end
  end
  R:castShadow(x0, yFace, x1, yBot + 1, 3)
end

-- ------------------------------------------------------------------ tables de degustation (marbre, cases (3..4,6) et (9..10,6))
local function bistroChair(x0, y0)
  -- chaise bistrot de bois courbe (dossier derriere la table)
  R:drect(x0 - 1, y0 - 1, x0 + 10, y0 + 9, LINE)
  R:drect(x0, y0, x0 + 9, y0 + 8, P.w3)
  R:drect(x0 + 2, y0 + 2, x0 + 7, y0 + 8, P.w2)
  R:drect(x0 + 2, y0 + 2, x0 + 7, y0 + 2, P.w4)
end
local function marbleTable(tx0, tx1, ty)
  R.cur = "tables"
  local x0, x1 = tx0 * T + 4, (tx1 + 1) * T - 5
  local yTop, yFace, yBot = ty * T + 2, ty * T + 16, ty * T + 28
  bistroChair(x0 + 8, yTop - 10); bistroChair(x1 - 18, yTop - 10)
  R:drect(x0 - 1, yTop - 1, x1 + 1, yFace, LINE)
  for y = yTop, yFace - 1 do for x = x0, x1 do
    local c = P.m3
    if y == yFace - 1 then c = P.m1 elseif ((x - x0) * 2 + (y - yTop) * 3) % 23 == 0 then c = P.m2 end
    R:dput(x, y, c)
  end end
  -- pied de fonte central
  R:drect((x0 + x1) // 2 - 2, yFace + 1, (x0 + x1) // 2 + 1, yBot - 2, C("3a3638"))
  R:drect((x0 + x1) // 2 - 7, yBot - 1, (x0 + x1) // 2 + 6, yBot, C("3a3638"))
  R:drect((x0 + x1) // 2 - 2, yFace + 1, (x0 + x1) // 2 - 2, yBot - 2, C("5a5658"))
  -- tasse de cafe et croissant sur une assiette
  R:drect(x0 + 8, yTop + 3, x0 + 14, yTop + 8, LINE); R:drect(x0 + 9, yTop + 4, x0 + 13, yTop + 7, C("fbfaf4")); R:drect(x0 + 10, yTop + 4, x0 + 12, yTop + 5, C("5a3020"))
  for y = yTop + 4, yTop + 10 do for x = x1 - 22, x1 - 8 do
    local d = ((x + 0.5 - (x1 - 15)) / 7) ^ 2 + ((y + 0.5 - (yTop + 7)) / 3.5) ^ 2
    if d <= 1 then R:dput(x, y, (d > 0.7) and C("d6d0c2") or C("fbfaf4")) end
  end end
  for _, p in ipairs({ { -4, 1 }, { -3, 0 }, { -2, -1 }, { -1, -1 }, { 0, -1 }, { 1, -1 }, { 2, 0 }, { 3, 1 } }) do
    R:dput(x1 - 15 + p[1], yTop + 7 + p[2], P.b3); R:dput(x1 - 15 + p[1], yTop + 8 + p[2], P.b2)
  end
  R:castShadow(x0, yFace - 2, x1, yBot, 2)
end
marbleTable(3, 4, 6)
marbleTable(9, 10, 6)

-- ------------------------------------------------------------------ a plat : paillasson devant la sortie
R.cur = "flat"
do
  local x0, x1, y0, y1 = doorX * T + 3, (doorX + 1) * T - 4, (TH - 2) * T + 18, (TH - 2) * T + 28
  for y = y0, y1 do for x = x0, x1 do
    local c = C("8a6a3a")
    if y == y0 or y == y1 or x == x0 or x == x1 then c = C("6a4e2a") elseif (x + y) % 3 == 0 then c = C("9e7c48") end
    R:dput(x, y, c)
  end end
end

-- ------------------------------------------------------------------ ombres des murs, lumiere grise de la vitrine, porte sur la rue
R:wallShadows()
-- le jour gris de la rue entre par les vitrines (mur du bas) : deux plages claires
for _, sx in ipairs({ 3 * T, 10 * T }) do R:shade(R.sun, sx, H - T - 22, sx + 2 * T, H - T - 1) end
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.plintheLt, postDk = P.plintheDk,
  dark = C("3a3436"), dark2 = C("2a2628"),
  outside = function(x, y, k)                 -- paves gris mouilles d'Audun
    if k == 0 then return C("3a3436") end
    local u = (x + ((y // 3) % 2) * 3) % 6
    if u == 5 or y % 3 == 2 then return C("605d57") end
    return ((x * 5 + y) % 7 == 0) and C("99958d") or C("8c8880")
  end,
})

-- ombre de contact sous les pieds de la Boulangere (sprite du moteur, pieds
-- en y 92), et controle : rien de peint entre ses pieds et le bord du comptoir
R:ellipseMask(R.shadow2, 6.5 * T, 92, 10, 2.6)
R:ellipseMask(R.shadow, 6.5 * T + 2, 93, 13, 3.4)
for y = 84, 96 do for x = 6 * T + 6, 7 * T - 6 do
  if R.owner[y * W + x] then error(string.format("pieds de la Boulangere encombres en (%d,%d) par %s", x, y, R.owner[y * W + x]), 0) end
end end

R:finish({
  sunK = 1.05,
  furniture = {
    { name = "display", kind = Tl.Shelf, tol = 18, over = 14, overWall = true },     -- monte sur le mur
    { name = "oven", kind = Tl.KitchenUnit, tol = 18, over = 14, overWall = true },     -- monte sur le mur
    { name = "counter", kind = Tl.BarCounter, tol = 16, over = 14 },
    { name = "tables", kind = Tl.TableWhite, over = 14 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  taps = { { "counter", "counter" }, { "display", "display" }, { "oven", "oven" } },
  free = { "spawn", "from_audun", "boulangereSpot" },
  forbid = {
    ["5a80b0"] = "Boulangere (robe)", c8433a = "Boulangere (foulard)", fbfaf5 = "Boulangere (tablier)", ecb592 = "Boulangere (peau)",
    ["96502e"] = "Boulangere (boucles)", f2ead2 = "placeholder de la Boulangere", ["3a2a1a"] = "placeholder de la Boulangere (yeux)",
    c8a878 = "placeholder Tile.Floor", e8e4da = "placeholder Tile.WallWhite", f5f0dc = "placeholder Tile.TableWhite",
    ["7a4a2a"] = "placeholder Tile.BarCounter", ["8a9aa6"] = "placeholder Tile.Shelf", c4c9cf = "placeholder Tile.KitchenUnit",
    ["5a3a20"] = "placeholder Tile.Exit", e8b92b = "Guepe / mirabelle (repere des tests)", f08a3c = "Bebe-Poulpette (base)",
  },
  zooms = {
    { "four", 300, 0, 148, 110 },
    { "presentoir", 40, 0, 180, 80 },
    { "comptoir", 20, 60, 280, 80 },
    { "tables", 80, 160, 300, 100 },
  },
})
end)
