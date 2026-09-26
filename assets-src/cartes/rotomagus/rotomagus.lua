-- @livrable
-- Le Rotomagus (Normandie) : restaurant chaleureux, bois moderne. Vrai pixel
-- art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre rotomagus
--
-- 640x416 : 20x13 cases de 32. Murs vert sapin (le vert des volets de la
-- facade peinte sur la carte de Normandie) au-dessus d'un lambris de
-- tasseaux de chene ; enseigne ROTOMAGUS en lettres de laiton, appliques et
-- leurs flaques de lumiere chaude, tableau d'une vache normande, ardoise du
-- menu, etagere a bouteilles ; parquet de chene en larges lames ; tapis
-- terre cuite sous les tables. Contre le mur de gauche, les grands frigos a
-- viande (Tile.MeatFridge, bloc 2x5) : portes vitrees, pieces de boeuf en
-- maturation. Quatre tables doubles de noyer (Tile.DinerTable), assiettes,
-- verres et bougie, une chaise a coussin vert de chaque cote (Tile.Chair).
-- Pas de serveur : son apparence n'est pas encore decidee.
--
-- Grille recalculee comme RotomagusInterior.ts, comparee a
-- grille_rotomagus.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts rotomagus > assets-src/cartes/rotomagus/grille_rotomagus.json"
-- a refaire si RotomagusInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "rotomagus", TW = 20, TH = 13, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.Wall end)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for y = 1, 5 do R:set(1, y, Tl.MeatFridge); R:set(2, y, Tl.MeatFridge) end
local TABLES = { { 7, 3 }, { 13, 3 }, { 7, 8 }, { 13, 8 } }
for _, t in ipairs(TABLES) do
  R:set(t[1], t[2], Tl.DinerTable)
  R:set(t[1] - 1, t[2], Tl.Chair); R:set(t[1] + 1, t[2], Tl.Chair)
end
R:checkGrid({ spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T } })

-- ------------------------------------------------------------------ palette
local OUT = C("22170f")
local LINE = C("241810")
local GREEN = { C("1f3a2a"), C("2a4a36"), C("355c43"), C("447253"), C("5a8c69") }
local OAK = { C("6a4424"), C("8a5c32"), C("a8743f"), C("c08a50"), C("d8a468") }
local WALNUT = { C("2e1c10"), C("452a18"), C("5e3a22"), C("7a4e2e"), C("94643c") }
local BRASS = { C("7a5a1c"), C("b08a30"), C("e0bc52"), C("fbe08a") }
local STEEL = { C("5d6573"), C("8d96a6"), C("b9c0cc"), C("dde2ea"), C("f4f7fb") }
local MEAT = { C("5e1418"), C("8a2226"), C("b0363a"), C("cf5a54"), C("f0d2c4") }
local P = {
  miter = C("1a120b"),
  -- parquet de chene clair, larges lames
  flSeam = C("8a6038"), flDk = C("a47a4c"), flA = C("c4965e"), flB = C("bd8f58"), flC = C("c99c64"), flLt = C("d5ab72"),
}

-- ------------------------------------------------------------------ murs
-- fond : 0 contour, 1..2 dessus noyer, 3 ombre, 4..19 vert sapin, 20..21
-- cimaise de noyer, 22..27 tasseaux de chene verticaux, 28..31 plinthe noyer.
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return WALNUT[4] elseif y == 2 then return WALNUT[3] elseif y == 3 then return GREEN[1] end
    if y <= 19 then return (y == 4) and GREEN[2] or GREEN[3] end
    if y == 20 then return WALNUT[5] elseif y == 21 then return WALNUT[2] end
    if y <= 27 then
      local u = x % 5
      if u == 4 then return WALNUT[1] end
      if y == 22 then return OAK[2] end
      return (u == 0) and OAK[5] or ((u == 3) and OAK[3] or OAK[4])
    end
    return (y == 28) and WALNUT[4] or ((y == 31) and WALNUT[1] or WALNUT[3])
  elseif g == "bottom" then
    if d == 31 then return WALNUT[5] elseif d == 30 then return WALNUT[4] elseif d == 29 then return WALNUT[2] end
    local u = x % 5
    if u == 4 then return WALNUT[1] end
    return (u == 0) and OAK[4] or OAK[3]
  else
    local left = (g == "left")
    if d <= 2 then return left and WALNUT[3] or WALNUT[4] end
    if d == 3 then return P.miter end
    if d >= T - 4 then
      if d == T - 4 then return WALNUT[4] end
      local u = y % 5
      if u == 4 then return WALNUT[1] end
      return left and OAK[3] or OAK[4]
    end
    if d == T - 5 then return WALNUT[2] end
    return left and GREEN[2] or GREEN[3]
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ parquet
-- lames horizontales de 12, joints de bout decales, veinage clairseme
local PL = 12
R:paintFloor(function(x, y)
  local p = (y - R.FY0) // PL
  local r = (y - R.FY0) % PL
  local off = math.floor(hash(p, 1, 900) * 120)
  local xx = x - R.FX0 + off
  local seg, start = 0, 0
  while true do
    local len = 120 + math.floor(hash(p, seg, 901) * 90)
    if xx < start + len then break end
    start = start + len; seg = seg + 1
  end
  local u = xx - start
  local tone = hash(p, seg, 902)
  local col = (tone < 0.34) and P.flA or ((tone < 0.67) and P.flB or P.flC)
  if r == PL - 1 or u == 0 then return P.flSeam end
  if r == 0 or u == 1 then return P.flLt end
  local gx = (x + p * 37) // 13
  if r >= 3 and r <= PL - 4 and hash(gx, y, 903) < 0.05 then return P.flDk end
  return col
end)

-- ------------------------------------------------------------------ decor
-- tapis terre cuite sous chaque table (a plat) ---------------------------------
R.cur = "flat"
local RUG = { C("6e2a1a"), C("9a4028"), C("b85a36"), C("d0784a"), C("e8b060") }
for _, t in ipairs(TABLES) do
  local x0, x1 = (t[1] - 1) * T - 6, (t[1] + 2) * T + 5
  local y0, y1 = t[2] * T - 10, t[2] * T + T + 9
  for y = y0, y1 do
    for x = x0, x1 do
      local u, v = math.min(x - x0, x1 - x), math.min(y - y0, y1 - y)
      local m = math.min(u, v)
      local c
      if m == 0 then c = RUG[1]
      elseif m <= 3 then c = (m == 2) and RUG[5] or RUG[2]
      else
        c = RUG[3]
        -- losanges ocre, frange de points
        local a, b = (x - x0 + y - y0) % 16, (x - x0 - (y - y0) + 256) % 16
        if a == 0 or b == 0 then c = RUG[4] end
        if m == 4 then c = RUG[2] end
      end
      R:dput(x, y, c)
    end
  end
  for x = x0 + 2, x1 - 2, 3 do R:dput(x, y0 - 1, RUG[5]); R:dput(x, y1 + 1, RUG[5]) end
  R:shade(R.shadow, x0 + 1, y1 + 1, x1 + 1, y1 + 1)
end

-- chemin de tapis de l'entree jusqu'entre les tables
do
  local x0, x1, y0, y1 = doorX * T - 10, doorX * T + T + 9, 5 * T + 8, R.FY1 - 18
  for y = y0, y1 do
    for x = x0, x1 do
      local u, v = math.min(x - x0, x1 - x), math.min(y - y0, y1 - y)
      local m = math.min(u, v)
      local c
      if m == 0 then c = RUG[1]
      elseif m <= 3 then c = (m == 2) and RUG[5] or RUG[2]
      else
        c = RUG[3]
        local a = (y - y0) % 16
        if a == 0 or (a == 8 and (x - x0) % 8 == 4) then c = RUG[4] end
        if m == 4 then c = RUG[2] end
      end
      R:dput(x, y, c)
    end
  end
  R:shade(R.shadow, x0 + 1, y1 + 1, x1 + 1, y1 + 1); R:shade(R.shadow, x1 + 1, y0 + 1, x1 + 1, y1)
end

-- paillasson d'entree
do
  local mx0, mx1, my0, my1 = doorX * T - 4, doorX * T + T + 3, R.FY1 - 14, R.FY1 - 2
  for y = my0, my1 do
    for x = mx0, mx1 do
      local c = WALNUT[3]
      if y == my0 or y == my1 or x == mx0 or x == mx1 then c = WALNUT[1]
      elseif (x - mx0) % 3 == 0 then c = WALNUT[2]
      elseif y == my0 + 1 then c = WALNUT[4] end
      R:dput(x, y, c)
    end
  end
  R:shade(R.shadow, mx0 + 1, my1 + 1, mx1 + 1, my1 + 1)
end

-- mur du fond ---------------------------------------------------------------------
R.cur = "wall_decor"
do
  -- enseigne ROTOMAGUS : planche de noyer, lettres de laiton
  local lab = "ROTOMAGUS"
  local lw = R.textWidth(lab)
  local sx0 = 336 - (lw + 10) // 2
  R:drect(sx0 - 1, 6, sx0 + lw + 10, 16, LINE)
  R:drect(sx0, 7, sx0 + lw + 9, 15, WALNUT[3]); R:drect(sx0, 7, sx0 + lw + 9, 7, WALNUT[5]); R:drect(sx0 + lw + 9, 8, sx0 + lw + 9, 15, WALNUT[1])
  R:text(sx0 + 5, 9, lab, BRASS[3])
  R:dput(sx0 + 2, 11, BRASS[2]); R:dput(sx0 + lw + 7, 11, BRASS[2])
  R:shade(R.wallShadow, sx0 + lw + 11, 8, sx0 + lw + 12, 17); R:shade(R.wallShadow, sx0 + 1, 17, sx0 + lw + 12, 17)

  -- appliques de laiton, halo de lumiere chaude sur le mur vert
  local SCONCES = { 150, 262, 410, 522 }
  for _, cx in ipairs(SCONCES) do
    for y = 4, 16 do
      for x = cx - 12, cx + 12 do
        local dx, dy = (x + 0.5 - cx) / 12, (y + 0.5 - 8) / 8
        local d = dx * dx + dy * dy
        local c = R.sol[y * W + x]
        if d < 1 and (c == GREEN[3] or c == GREEN[2]) then R:S(x, y, (d < 0.35) and GREEN[5] or GREEN[4]) end
      end
    end
    R:stamp(cx - 3, 4, {
      ".ooooo.",
      "oYYYYYo",
      "oYWWWYo",
      "oYYWYYo",
      ".oYYYo.",
      "..oBo..",
      ".oBBBo.",
      "..ooo..",
    }, { o = LINE, Y = BRASS[4], W = C("fffbe8"), B = BRASS[2] })
  end

  -- tableau : vache normande dans un pre
  local fx0, fy0, fx1, fy1 = 186, 5, 226, 17
  R:drect(fx0 - 1, fy0 - 1, fx1 + 1, fy1 + 1, LINE)
  R:drect(fx0, fy0, fx1, fy1, BRASS[2]); R:drect(fx0, fy0, fx1, fy0, BRASS[4]); R:drect(fx1, fy0 + 1, fx1, fy1, BRASS[1])
  R:drect(fx0 + 2, fy0 + 2, fx1 - 2, fy1 - 2, C("a9dcf4"))
  R:drect(fx0 + 2, fy1 - 4, fx1 - 2, fy1 - 2, C("6ea85a"))
  R:stamp(fx0 + 12, fy0 + 3, {
    ".o......o.",
    "oWWKWWWWWo",
    "oWKKWWKWWK",
    ".oWWWKKWW.",
    "..o.o.o.o.",
  }, { o = LINE, W = C("fbf8ef"), K = C("5a3a22") })
  R:shade(R.wallShadow, fx1 + 2, fy0 + 1, fx1 + 3, fy1 + 2)

  -- ardoise du menu
  local ax0, ax1 = 448, 496
  R:drect(ax0 - 1, 3, ax1 + 1, 27, LINE)
  R:drect(ax0, 4, ax1, 26, WALNUT[4]); R:drect(ax0 + 2, 6, ax1 - 2, 24, C("2e3136"))
  R:text(ax0 + 14, 8, "MENU", C("e8efe6"))
  for k, yy in ipairs({ 15, 18, 21 }) do
    R:drect(ax0 + 5, yy, ax0 + 5 + 16 + (k * 5) % 11, yy, C("9aa0a8"))
    R:drect(ax1 - 10, yy, ax1 - 6, yy, C("f6d34a"))
  end
  R:shade(R.wallShadow, ax1 + 2, 5, ax1 + 3, 28)

  -- etagere a bouteilles
  local ex0, ex1 = 548, 600
  for _, sy in ipairs({ 12, 24 }) do
    R:drect(ex0 - 1, sy - 1, ex1 + 1, sy + 2, LINE); R:drect(ex0, sy, ex1, sy + 1, OAK[4]); R:drect(ex0, sy + 1, ex1, sy + 1, OAK[2])
    for k = 0, 7 do
      local bx = ex0 + 3 + k * 6
      local col = ({ C("3a5a2a"), C("6e1a2a"), C("3a5a2a"), C("c9a040"), C("6e1a2a"), C("3a5a2a"), C("6e1a2a"), C("2a3a5a") })[k + 1]
      if not (sy == 24 and (k == 2 or k == 5)) then
        R:drect(bx, sy - 8, bx + 3, sy - 1, LINE)
        R:drect(bx + 1, sy - 6, bx + 2, sy - 1, col); R:dput(bx + 1, sy - 5, C("e8efe6"))
        R:drect(bx + 1, sy - 8, bx + 2, sy - 7, C("2a2a30"))
        R:dput(bx, sy - 8, nil); R:dput(bx + 3, sy - 8, nil); R:dput(bx, sy - 7, nil); R:dput(bx + 3, sy - 7, nil)
      end
    end
    R:shade(R.wallShadow, ex0 + 1, sy + 3, ex1 + 2, sy + 3)
  end
end

-- flaques de lumiere des appliques sur le parquet
for _, cx in ipairs({ 150, 262, 410, 522 }) do
  for y = R.FY0, R.FY0 + 16 do
    for x = cx - 22, cx + 22 do
      local dx, dy = (x + 0.5 - cx - 3) / 22, (y + 0.5 - R.FY0) / 16
      if dx * dx + dy * dy <= 1 then R.sun[y * W + x] = true end
    end
  end
end

-- frigos a viande (cases (1,1)-(2,5) : x 32..95, y 32..191) -----------------
R.cur = "fridge"
do
  local X0, Y0 = 34, 30
  local cv = px.canvas(60, 166)                  -- x 34..93, y 30..195
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local ICE = { C("1d2632"), C("27323f"), C("33414f"), C("cfe6f5"), C("f4fbff") }
  -- corps inox
  Rc(34, 30, 93, 187, STEEL[3]); Rc(34, 30, 34, 187, STEEL[4]); Rc(93, 30, 93, 187, STEEL[2])
  Rc(34, 30, 93, 33, STEEL[4]); Rc(34, 30, 93, 30, STEEL[5])
  -- socle (face sud du bloc) et grille de ventilation
  Rc(34, 188, 93, 195, STEEL[2]); Rc(34, 188, 93, 188, STEEL[3]); Rc(34, 195, 93, 195, STEEL[1])
  for x = 38, 89, 3 do Rc(x, 190, x, 193, STEEL[1]) end
  -- cinq portes vitrees
  for k = 0, 4 do
    local y0 = 34 + k * 31
    local y1 = y0 + 29
    Rc(37, y0, 90, y1, STEEL[2])
    Rc(39, y0 + 2, 86, y1 - 2, ICE[2])
    Rc(39, y0 + 2, 86, y0 + 2, ICE[4])                -- reglette lumineuse
    Rc(39, y0 + 3, 86, y0 + 3, ICE[3])
    local mid = y0 + 15
    Rc(39, mid, 86, mid, STEEL[3])                    -- clayette
    -- pieces de boeuf en maturation, posees sur les clayettes : morceaux
    -- arrondis, gras blanc sur le dessus, persille, os sur les cotes du haut
    local function meat(mcx, mcy, rx, ry, bone, seed)
      for yy = math.floor(mcy - ry), math.ceil(mcy + ry) do
        for xx = math.floor(mcx - rx), math.ceil(mcx + rx) do
          local dx, dy = (xx + 0.5 - mcx) / rx, (yy + 0.5 - mcy) / ry
          local d = dx * dx + dy * dy
          if d <= 1 then
            local c = MEAT[3]
            if dy < -0.45 then c = MEAT[5]                       -- gras
            elseif dy < -0.2 then c = MEAT[4]
            elseif d > 0.6 and (dx > 0.3 or dy > 0.4) then c = MEAT[2] end
            if c == MEAT[3] and hash(xx, yy, seed) < 0.12 then c = MEAT[4] end   -- persille
            Rc(xx, yy, xx, yy, c)
          elseif d <= 1.5 and dy > 0.2 then
            Rc(xx, yy, xx, yy, MEAT[1])
          end
        end
      end
      if bone then Rc(math.floor(mcx + rx) - 1, math.floor(mcy - ry) - 1, math.floor(mcx + rx) + 1, math.floor(mcy - ry) + 1, C("e8dcc8")) end
    end
    meat(50, mid - 6, 8, 5, true, 930 + k); meat(70, mid - 6, 8, 5, true, 940 + k)
    for j = 0, 2 do meat(47 + j * 16, y1 - 7, 6, 3.6, false, 950 + k * 3 + j) end
    -- un reflet court sur la vitre, en haut a gauche
    for s = 0, 5 do Rc(41 + s, y0 + 10 - s, 41 + s, y0 + 10 - s, ICE[4]) end
    -- poignee verticale
    Rc(88, y0 + 6, 89, y1 - 6, STEEL[5]); Rc(89, y0 + 6, 89, y1 - 6, STEEL[1])
    Rc(37, y1 + 1, 90, y1 + 1, STEEL[1])
  end
  R:piece(cv, X0, Y0, LINE)
  R:shade(R.shadow2, 95, 34, 97, 197)
  R:shade(R.shadow, 98, 36, 98, 197)
  R:shade(R.shadow2, 38, 197, 97, 198)
end

-- tables doubles et leurs chaises --------------------------------------------------
local CUSH = { C("22402c"), C("2f5a3c"), C("3f7450"), C("56906a") }
local function chair(cx, cy, faceEast)
  R.cur = "chair"
  local cv = px.canvas(24, 30)
  local function X(a, b) if faceEast then return a, b else return 23 - b, 23 - a end end
  local a, b
  -- dossier de noyer (haut, cote exterieur)
  a, b = X(0, 4); cv:rect(a, 0, b, 24, WALNUT[3])
  a, b = X(0, 0); cv:rect(a, 0, b, 24, faceEast and WALNUT[5] or WALNUT[2])
  a, b = X(0, 4); cv:rect(a, 0, b, 0, WALNUT[5])
  a, b = X(1, 3); cv:rect(a, 6, b, 6, WALNUT[2]); cv:rect(a, 12, b, 12, WALNUT[2])
  -- assise et coussin vert
  a, b = X(5, 22); cv:rect(a, 10, b, 22, WALNUT[4])
  a, b = X(6, 21); cv:rect(a, 11, b, 20, CUSH[3]); cv:rect(a, 11, b, 11, CUSH[4])
  a, b = X(6, 21); cv:rect(a, 20, b, 20, CUSH[2])
  a, b = X(5, 22); cv:rect(a, 23, b, 24, WALNUT[2])
  -- pieds
  a, b = X(1, 2); cv:rect(a, 25, b, 29, WALNUT[2]); a, b = X(20, 21); cv:rect(a, 25, b, 29, WALNUT[1])
  R:piece(cv, cx - 12, cy - 16, LINE)
  R:castShadow(cx - 12, cy - 6, cx + 11, cy + 13, 2)
end
local function dinerTable(cx, cy)
  R.cur = "table"
  local cv = px.canvas(30, 30)
  -- plateau de noyer vu de dessus, chant, pieds
  cv:rect(0, 0, 29, 19, WALNUT[4]); cv:rect(0, 0, 29, 0, WALNUT[5]); cv:rect(0, 0, 0, 19, WALNUT[5]); cv:rect(29, 1, 29, 19, WALNUT[3])
  for x = 3, 26, 6 do cv:rect(x, 2, x, 17, WALNUT[3]) end
  cv:rect(0, 20, 29, 23, WALNUT[2]); cv:rect(0, 20, 29, 20, WALNUT[3])
  cv:rect(1, 24, 3, 29, WALNUT[2]); cv:rect(26, 24, 28, 29, WALNUT[1])
  R:piece(cv, cx - 15, cy - 14, LINE)
  R:castShadow(cx - 15, cy - 10, cx + 14, cy + 15, 3)
  -- couverts : deux assiettes, verres, bougie au centre
  local function plate(px0, py0)
    R:stamp(px0, py0, {
      ".oooo.",
      "oWWWWo",
      "oWPPWo",
      "oWPPSo",
      "oWWSSo",
      ".oooo.",
    }, { o = C("8a8a96"), W = C("fbf8ef"), P = C("f0ece0"), S = C("d9d2c0") })
  end
  plate(cx - 13, cy - 11); plate(cx + 7, cy - 11)
  R:dline(cx - 13, cy - 3, cx - 8, cy - 3, STEEL[3]); R:dline(cx + 8, cy - 3, cx + 12, cy - 3, STEEL[3])
  R:stamp(cx - 5, cy - 13, { "oo", "Go" }, { o = LINE, G = C("a9dcf4") })
  R:stamp(cx + 3, cy - 13, { "oo", "Go" }, { o = LINE, G = C("a9dcf4") })
  R:stamp(cx - 2, cy - 12, {
    ".y..",
    ".Y..",
    "oWWo",
    "oWSo",
    "oooo",
  }, { o = LINE, y = C("fff2a0"), Y = C("f6a23a"), W = C("fbf8ef"), S = C("d9d2c0") })
end
for _, t in ipairs(TABLES) do
  local cx, cy = t[1] * T + 16, t[2] * T + 16
  chair(cx - T, cy, true)
  chair(cx + T, cy, false)
  dinerTable(cx, cy)
end

-- ombres des murs, porte ---------------------------------------------------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = WALNUT[4], postLt = WALNUT[5], postDk = WALNUT[2],
  dark = C("241a14"), dark2 = C("1a120e"),
  outside = function(x, y, k)                 -- paves du parvis
    if k == 0 then return (hash(x, 1, 920) < 0.5) and C("241a14") or C("7f7b73") end
    local u = (x + ((y % 2 == 0) and 0 or 3)) % 6
    return (u == 0) and C("6f6a62") or ((k == 1) and C("9d988e") or C("aaa59b"))
  end,
})

R:finish({
  sunK = 1.09,
  furniture = {
    { name = "fridge", kind = Tl.MeatFridge, tol = 6, over = 6, overWall = true },
    { name = "table", kind = Tl.DinerTable, over = 2 },
    { name = "chair", kind = Tl.Chair, over = 2 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  free = { "spawn" },
  zooms = {
    { "frigos", 20, 20, 120, 190 },
    { "table", 170, 60, 150, 90 },
    { "mur", 130, 0, 250, 50 },
    { "mur_droite", 380, 0, 250, 50 },
    { "porte", 260, 330, 140, 86 },
  },
})
end)
