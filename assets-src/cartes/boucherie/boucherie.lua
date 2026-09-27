-- @livrable
-- Boucherie de Yoann (Normandie), en vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre boucherie
--
-- 448x288 : 14x9 cases de 32 (ROOM_SIZE[1]). Murs de carreaux de faience
-- blanche, frise rouge (le rouge de la devanture peinte sur la carte de
-- Normandie), sol en damier creme et terre cuite. L'etale (Tile.
-- ButcherCounter, rangee 4) barre toute la piece : vitrine refrigeree ou
-- l'on voit les barquettes (steaks, saucisses, terrines, jambon, volaille),
-- soubassement rouge, balance et caisse sur le comptoir. Derriere,
-- l'arriere-boutique (jamais accessible) : rail de crochets avec jambons et
-- saucissons, barre aimantee et couteaux, porte de la chambre froide, billot
-- et son couperet, table de travail et hachoir, sciure au sol. La place de
-- Yoann (yoannSpot, dessine par le moteur) reste libre.
--
-- Grille recalculee comme BoucherieInterior.ts, comparee a
-- grille_boucherie.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts boucherie > assets-src/cartes/boucherie/grille_boucherie.json"
-- a refaire si BoucherieInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "boucherie", TW = 14, TH = 9, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.Wall end)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for x = 1, TW - 2 do R:set(x, 4, Tl.ButcherCounter) end
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  yoannSpot = { (doorX + 0.5) * T, 3.5 * T },
  counterFront = { (doorX + 0.5) * T, 5.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("2a1c1a")
local LINE = C("2a1b1b")
local TILEW = { C("b9bcb8"), C("d3d6d1"), C("eef0eb"), C("fafbf8") }     -- faience blanche
local RED = { C("6e1c1c"), C("9a2a28"), C("c23b34"), C("de5a4e"), C("f08878") }
local STEEL = { C("5d6573"), C("8d96a6"), C("b9c0cc"), C("dde2ea"), C("f4f7fb") }
local P = {
  cap = C("7d8288"), capLt = C("979ca2"), capDk = C("62666c"), miter = C("4a4e54"),
  -- damier creme / terre cuite
  flCream = C("dccdb0"), flCreamLt = C("e6d9bf"), flTerra = C("b86a4e"), flTerraLt = C("c77b5d"), flGrout = C("9c8f7b"),
}

-- ------------------------------------------------------------------ murs
-- faience en carreaux de 8 ; fond : 1..2 dessus inox, 3 ombre, 4..19
-- faience, 20..23 frise rouge, 24..27 faience, 28 joint, 29..31 plinthe
-- rouge sombre.
local function faience(x, y, lit)
  local u, v = x % 8, y % 8
  if u == 7 or v == 7 then return TILEW[2] end
  if (u == 0 or v == 0) and lit then return TILEW[4] end
  return TILEW[3]
end
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap elseif y == 3 then return TILEW[1] end
    if y >= 20 and y <= 23 then
      local u = x % 8
      if y == 23 or u == 7 then return RED[1] end
      return (y == 20) and RED[4] or RED[3]
    end
    if y == 28 then return TILEW[1] end
    if y >= 29 then return (y == 29) and RED[3] or ((y == 31) and RED[1] or RED[2]) end
    return faience(x, y - 4, true)
  elseif g == "bottom" then
    if d == 31 then return P.capLt elseif d == 30 then return P.cap elseif d == 29 then return P.capDk end
    return faience(x, d, false)
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d >= T - 3 then return (d == T - 3) and RED[3] or RED[2] end
    local c = faience(d, y, not left)
    if left and c == TILEW[3] then c = TILEW[2] end
    return c
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ sol
-- carreaux octogonaux creme et cabochons rouge sombre (sol de boucherie a
-- l'ancienne) : cellules de 16, cabochon en losange aux coins
R:paintFloor(function(x, y)
  local u, v = (x - 8) % 16, (y - 8) % 16
  local du, dv = math.min(u, 15 - u), math.min(v, 15 - v)
  local corner = du + dv
  if corner <= 3 then
    if corner == 3 then return P.flGrout end
    return (u < 8 and v < 8 and corner == 2) and C("a8413a") or C("7e2a26")
  end
  if u == 15 or v == 15 then return P.flGrout end
  if u == 0 or v == 0 then return P.flCreamLt end
  local c = P.flCream
  if hash(x, y, 801) < 0.02 then c = C("cfc0a2") end
  return c
end)

-- ------------------------------------------------------------------ decor
-- arriere-boutique : mur du fond -------------------------------------------
R.cur = "wall_decor"
local MEAT = { C("7a2226"), C("a8363a"), C("c8524e"), C("e28a80"), C("f5d2c8") }
local SAUS = { C("5a2a1a"), C("7e3e26"), C("a45a3a"), C("c27a55") }
local HAM = { C("7a3a26"), C("a4583a"), C("c9785a"), C("e8a080") }
do
  -- rail de crochets : saucissons, jambons, chapelet de saucisses
  local ry = 6
  R:drect(40, ry - 1, 200, ry + 1, LINE); R:drect(41, ry, 199, ry, STEEL[3])
  R:drect(282, ry - 1, 346, ry + 1, LINE); R:drect(283, ry, 345, ry, STEEL[3])
  local function hook(x) R:dput(x, ry + 1, STEEL[2]); R:dput(x, ry + 2, STEEL[2]); R:dput(x + 1, ry + 3, STEEL[2]) end
  local function saucisson(x, len)
    hook(x)
    R:drect(x - 2, ry + 4, x + 3, ry + 4 + len, LINE)
    R:drect(x - 1, ry + 5, x + 2, ry + 3 + len, SAUS[3]); R:drect(x - 1, ry + 5, x - 1, ry + 3 + len, SAUS[4]); R:drect(x + 2, ry + 5, x + 2, ry + 3 + len, SAUS[2])
    for yy = ry + 7, ry + 2 + len, 3 do R:dput(x, yy, C("e8dcc8")) end               -- ficelle / fleur blanche
    R:dput(x - 2, ry + 4, nil); R:dput(x + 3, ry + 4, nil); R:dput(x - 2, ry + 4 + len, nil); R:dput(x + 3, ry + 4 + len, nil)
  end
  local function jambon(x)
    hook(x)
    R:stamp(x - 5, ry + 3, {
      "....oo....",
      "...oWWo...",
      "..oHHHHo..",
      ".oHhHHHHo.",
      ".oHhHHHHo.",
      "oHhHHHHHdo",
      "oHhHHHHHdo",
      "oHHHHHHddo",
      "oHHHHHHddo",
      ".oHHHHddo.",
      ".oHHHddo..",
      "..ooooo...",
    }, { o = LINE, W = C("e8dcc8"), H = HAM[3], h = HAM[4], d = HAM[2] })
  end
  local function chapelet(x)
    hook(x)
    for k = 0, 3 do
      local yy = ry + 4 + k * 5
      R:stamp(x - 2, yy, { ".oo.", "oSso", "oSSo", ".oo." }, { o = LINE, S = MEAT[3], s = MEAT[4] })
    end
  end
  saucisson(54, 14); jambon(74); saucisson(94, 11); chapelet(112); saucisson(130, 15); jambon(152); chapelet(174); saucisson(192, 12)
  saucisson(292, 13); chapelet(310); jambon(332)

  -- porte de la chambre froide (inox, grosse poignee)
  local dx0, dx1 = 356, 404
  R:drect(dx0 - 1, 9, dx1 + 1, 31, LINE)
  R:drect(dx0, 10, dx1, 31, STEEL[3]); R:drect(dx0, 10, dx1, 10, STEEL[5]); R:drect(dx0, 10, dx0, 31, STEEL[4]); R:drect(dx1, 11, dx1, 31, STEEL[2])
  R:drect(dx0 + 3, 13, dx1 - 3, 28, STEEL[4]); R:drect(dx0 + 3, 28, dx1 - 3, 28, STEEL[2]); R:drect(dx1 - 3, 13, dx1 - 3, 28, STEEL[2])
  R:drect(dx1 - 12, 18, dx1 - 6, 21, LINE); R:drect(dx1 - 11, 19, dx1 - 7, 20, STEEL[1])
  R:drect(dx0 + 8, 15, dx0 + 20, 19, C("a9dcf4")); R:drect(dx0 + 8, 15, dx0 + 20, 15, C("e8f8ff")) -- hublot
  for x = dx0 + 7, dx0 + 21 do R:dput(x, 14, LINE); R:dput(x, 20, LINE) end
  R:dput(dx0 + 7, 15, LINE); R:dput(dx0 + 7, 19, LINE); R:dput(dx0 + 21, 15, LINE); R:dput(dx0 + 21, 19, LINE)
  for y = 15, 19 do R:dput(dx0 + 7, y, LINE); R:dput(dx0 + 21, y, LINE) end

  -- barre aimantee et couteaux
  R:drect(214, 5, 266, 7, LINE); R:drect(215, 6, 265, 6, C("3a3d44"))
  for k, x in ipairs({ 219, 227, 235, 245, 253, 261 }) do
    local len = 4 + (k % 3) * 2
    R:drect(x, 8, x + 1, 7 + len, STEEL[4]); R:dput(x + 1, 8 + len - 1, STEEL[2])
    R:drect(x, 4, x + 1, 5, C("2a2a30"))
  end
  -- ardoise des prix
  local lab = "TERRINE MAISON"
  local lw = R.textWidth(lab)
  local ax0 = 240 - (lw + 6) // 2
  R:drect(ax0 - 1, 17, ax0 + lw + 6, 28, LINE); R:drect(ax0, 18, ax0 + lw + 5, 27, C("2e3136"))
  R:drect(ax0, 18, ax0 + lw + 5, 18, C("4a4e56"))
  R:text(ax0 + 3, 21, lab, C("e8efe6"))
  R:shade(R.wallShadow, ax0 + lw + 7, 18, ax0 + lw + 8, 29)
end

-- sciure sur le sol de l'arriere-boutique -------------------------------------
R.cur = "flat"
for y = R.FY0 + 2, 126 do
  for x = R.FX0 + 2, R.FX1 - 2 do
    if hash(x, y, 810) < 0.018 then R:dput(x, y, C("e6c98a")) end
  end
end

-- billot et couperet (arriere-boutique, a gauche) ---------------------------
R.cur = "back"
do
  local X0, Y0 = 64, 58
  local cv = px.canvas(40, 42)                 -- x 64..103, y 58..99
  local WOOD = { C("5a3a20"), C("7a5230"), C("9a6c40"), C("b98a55"), C("d0a26a") }
  -- dessus du billot : bois de bout, cernes
  for y = 0, 17 do
    for x = 0, 39 do
      local c = WOOD[4]
      if ((x // 5) + (y // 5)) % 2 == 0 then c = WOOD[5] end
      if x % 5 == 4 or y % 5 == 4 then c = WOOD[3] end
      if y == 0 or x == 0 then c = WOOD[5] end
      cv:set(x, y, c)
    end
  end
  -- epaisseur et pieds
  for y = 18, 30 do for x = 0, 39 do cv:set(x, y, (x % 10 == 9) and WOOD[1] or WOOD[2]) end end
  for x = 0, 39 do cv:set(x, 18, WOOD[3]) end
  for y = 31, 41 do for _, lx in ipairs({ 2, 3, 4, 35, 36, 37 }) do cv:set(lx, y, (lx == 2 or lx == 35) and WOOD[2] or WOOD[1]) end end
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(X0, Y0 + 2, X0 + 39, Y0 + 41, 3)
  -- couperet plante dans le billot
  R:stamp(X0 + 20, Y0 - 3, {
    "oooooooo....",
    "oWWWWWWWo...",
    "oLLLLLLLo...",
    "oLLLLLLLooooo",
    "oLLLLLLLoKKKo",
    "oSSSSSSSooooo",
    ".ooooooo.....",
  }, { o = LINE, W = STEEL[5], L = STEEL[4], S = STEEL[2], K = C("3a2418") })
  -- un morceau de viande pose
  R:stamp(X0 + 5, Y0 + 5, {
    ".oooo...",
    "oMMmMoo.",
    "oMMMMMMo",
    "oMFMMMdo",
    ".oMMddo.",
    "..oooo..",
  }, { o = LINE, M = MEAT[3], m = MEAT[4], F = MEAT[5], d = MEAT[2] })
end

-- table de travail inox et hachoir (arriere-boutique, a droite) -------------
do
  local X0, Y0 = 312, 62
  local cv = px.canvas(64, 36)                  -- x 312..375, y 62..97
  for y = 0, 13 do for x = 0, 63 do cv:set(x, y, (y == 0 or x == 0) and STEEL[5] or ((x == 63) and STEEL[2] or STEEL[4])) end end
  for y = 14, 17 do for x = 0, 63 do cv:set(x, y, (y == 14) and STEEL[3] or STEEL[2]) end end
  for y = 18, 35 do for _, lx in ipairs({ 2, 3, 60, 61 }) do cv:set(lx, y, (lx == 2 or lx == 60) and STEEL[3] or STEEL[1]) end end
  for x = 4, 59 do cv:set(x, 29, STEEL[2]); cv:set(x, 30, STEEL[1]) end        -- etagere basse
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(X0, Y0 + 2, X0 + 63, Y0 + 35, 3)
  -- trancheuse rouge a lame ronde, et plaque de saucisses
  R:drect(X0 + 3, Y0 - 3, X0 + 24, Y0 + 9, LINE)
  R:drect(X0 + 4, Y0 - 2, X0 + 23, Y0 + 8, RED[3]); R:drect(X0 + 4, Y0 - 2, X0 + 23, Y0 - 2, RED[4])
  R:drect(X0 + 4, Y0 - 2, X0 + 4, Y0 + 8, RED[4]); R:drect(X0 + 23, Y0 - 1, X0 + 23, Y0 + 8, RED[2]); R:drect(X0 + 5, Y0 + 8, X0 + 23, Y0 + 8, RED[2])
  R:drect(X0 + 17, Y0 - 1, X0 + 22, Y0 + 6, STEEL[3]); R:drect(X0 + 17, Y0 - 1, X0 + 22, Y0 - 1, STEEL[5])   -- chariot
  local bcx, bcy = X0 + 10, Y0 - 3
  for y = bcy - 9, bcy + 9 do
    for x = bcx - 9, bcx + 9 do
      local dx, dy = x + 0.5 - bcx, y + 0.5 - bcy
      local r = math.sqrt(dx * dx + dy * dy)
      if r <= 7.5 then
        local c = STEEL[4]
        if r < 2 then c = STEEL[2] elseif dx + dy > 3 then c = STEEL[3] elseif dx + dy < -5 then c = STEEL[5] end
        R:dput(x, y, c)
      elseif r <= 8.6 then R:dput(x, y, LINE) end
    end
  end
  R:drect(X0 + 26, Y0 + 3, X0 + 56, Y0 + 11, LINE); R:drect(X0 + 27, Y0 + 4, X0 + 55, Y0 + 10, STEEL[5])
  for k = 0, 3 do R:stamp(X0 + 29 + k * 7, Y0 + 5, { "oSSo", "oSso", "oSSo" }, { o = SAUS[1], S = MEAT[3], s = MEAT[4] }) end
end

-- l'etale : vitrine refrigeree sur toute la largeur (rangee 4 : y 128..159) --
R.cur = "counter"
do
  local x0, x1 = R.FX0 + 1, R.FX1 - 1        -- 33..414 : le contour tombe sur le plancher
  local y0, y1 = 4 * T, 5 * T - 1          -- 128..159
  local GL = { C("7fa9b8"), C("a4cad6"), C("c8e3ec"), C("eef9fc") }
  local cv = px.canvas(x1 - x0 + 1, y1 - y0 + 1)
  local function Rc(a, b, c2, d, col) cv:rect(a - x0, b - y0, c2 - x0, d - y0, col) end
  -- rebord inox du cote de Yoann
  Rc(x0, y0, x1, y0 + 3, STEEL[4]); Rc(x0, y0, x1, y0, STEEL[5]); Rc(x0, y0 + 3, x1, y0 + 3, STEEL[3])
  -- fond clair de la vitrine (bac inox), barquettes posees dedans
  Rc(x0, y0 + 4, x1, y0 + 19, STEEL[4])
  Rc(x0, y0 + 4, x1, y0 + 4, STEEL[2])
  -- rail inox, soubassement rouge a liseres blancs
  Rc(x0, y0 + 20, x1, y0 + 21, STEEL[3]); Rc(x0, y0 + 21, x1, y0 + 21, STEEL[2])
  Rc(x0, y0 + 22, x1, y1, RED[3]); Rc(x0, y0 + 22, x1, y0 + 22, RED[4]); Rc(x0, y1, x1, y1, RED[1])
  for x = x0 + 8, x1 - 8, 24 do Rc(x, y0 + 24, x + 1, y1 - 2, C("f3ecda")); Rc(x + 1, y0 + 24, x + 1, y1 - 2, C("d9d2c0")) end
  Rc(x0, y0 + 22, x0, y1, RED[4]); Rc(x1, y0 + 22, x1, y1, RED[1])
  R:piece(cv, x0, y0, LINE)
  R:shade(R.shadow2, x0, y1 + 2, x1, y1 + 3)
  R:shade(R.shadow, x0 + 2, y1 + 4, x1, y1 + 4)
  -- barquettes : alternance de viandes, etiquettes de prix
  local kinds = { "steak", "saucisse", "terrine", "jambon", "volaille", "steak", "terrine", "saucisse", "roti", "jambon", "volaille", "steak", "roti" }
  local n = #kinds
  local slot = (x1 - x0 - 6) / n
  for k = 1, n do
    local sx0 = math.floor(x0 + 3 + (k - 1) * slot)
    local sx1 = math.floor(x0 + 3 + k * slot) - 3
    local ty0, ty1 = y0 + 6, y0 + 17
    R:drect(sx0, ty0, sx1, ty1, STEEL[2]); R:drect(sx0 + 1, ty0 + 1, sx1 - 1, ty1 - 1, STEEL[5])
    local kind = kinds[k]
    for y = ty0 + 2, ty1 - 2 do
      for x = sx0 + 2, sx1 - 2 do
        local c
        local u, v = x - sx0 - 2, y - ty0 - 2
        if kind == "steak" then
          c = ((u + v) % 7 == 0) and MEAT[5] or (((u // 7) % 2 == 0) and MEAT[3] or MEAT[2])
          if v == 0 then c = MEAT[4] end
        elseif kind == "saucisse" then
          c = (v % 3 == 2) and SAUS[1] or ((v % 3 == 0) and MEAT[4] or MEAT[3])
        elseif kind == "terrine" then
          c = (u % 6 == 5) and SAUS[1] or ((v < 2) and C("e0b070") or SAUS[3])
          if (u * 7 + v * 3) % 11 == 0 then c = SAUS[4] end
        elseif kind == "jambon" then
          c = (v == 0) and C("fbe8e0") or ((u % 5 == 0) and HAM[4] or C("e8908a"))
        elseif kind == "roti" then
          c = (v % 4 == 3) and C("e8dcc8") or ((v < 2) and SAUS[4] or SAUS[3])
        else -- volaille
          c = ((u + v) % 5 == 0) and C("c9954a") or ((v < 3) and C("f0cc88") or C("e0b070"))
        end
        R:dput(x, y, c)
      end
    end
    -- etiquette de prix piquee
    R:drect(sx0 + 3, ty1 - 3, sx0 + 8, ty1, LINE); R:drect(sx0 + 4, ty1 - 2, sx0 + 7, ty1 - 1, C("fbf8ef"))
  end
  -- reflets de la vitre (diagonales claires), par-dessus les barquettes
  for x = x0, x1 do
    for y = y0 + 5, y0 + 19 do
      local k = (x - (y - y0) + 400) % 46
      if k == 0 or k == 1 or k == 4 then R:dput(x, y, GL[4]) end
    end
  end
  -- balance et caisse posees sur le rebord
  R:stamp(292, y0 - 6, {
    "oooooooooooo",
    "oWWWWWWWWWWo",
    "oSSSSSSSSSSo",
    "oooooooooooo",
    ".oKGGGGGGKo.",
    ".oKGggggGKo.",
    ".oKKKKKKKKo.",
    ".oooooooooo.",
  }, { o = LINE, W = STEEL[5], S = STEEL[3], K = C("e8e4da"), G = C("2e3136"), g = C("7fd07a") })
  R:stamp(382, y0 - 10, {
    "..oooooooo..",
    "..oGGGGGGo..",
    "..oGggggGo..",
    "..oooooooo..",
    "oooooooooooo",
    "oCCCCCCCCCCo",
    "oCkCkCkCkCCo",
    "oCCkCkCkCCco",
    "occcccccccco",
    "oooooooooooo",
  }, { o = LINE, G = C("2e3136"), g = C("f6d34a"), C = C("6f737c"), c = C("4d5058"), k = C("c8ccd2") })
end

-- paillasson devant la porte --------------------------------------------------
R.cur = "flat"
do
  local MAT = { C("5a2a12"), C("7a3a18"), C("974b22"), C("b86a35") }
  local mx0, mx1, my0, my1 = 226, 253, 243, 253
  for y = my0, my1 do
    for x = mx0, mx1 do
      local c = MAT[3]
      if y == my0 or y == my1 or x == mx0 or x == mx1 then c = MAT[1]
      elseif (x - mx0) % 3 == 0 then c = MAT[2]
      elseif y == my0 + 1 then c = MAT[4] end
      R:dput(x, y, c)
    end
  end
  R:shade(R.shadow, mx0 + 1, my1 + 1, mx1 + 1, my1 + 1)
end

-- ombres des murs, porte ---------------------------------------------------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = RED[3], postLt = RED[4], postDk = RED[1],
  dark = C("2c2622"), dark2 = C("211c19"),
  outside = function(x, y, k)                 -- paves du parvis
    if k == 0 then return (hash(x, 1, 820) < 0.5) and C("2c2622") or C("7f7b73") end
    local u = (x + ((y % 2 == 0) and 0 or 3)) % 6
    return (u == 0) and C("6f6a62") or ((k == 1) and C("9d988e") or C("aaa59b"))
  end,
})

R:finish({
  furniture = {
    { name = "counter", kind = Tl.ButcherCounter, over = 12 },
  },
  -- l'arriere-boutique n'est jamais accessible : ses meubles sont libres
  flat = { "flat", "back" },
  wallDecor = { "wall_decor" },
  free = { "spawn", "yoannSpot", "counterFront" },
  zooms = {
    { "etale", 20, 100, 230, 70 },
    { "etale_droite", 230, 100, 200, 70 },
    { "arriere_gauche", 30, 0, 200, 110 },
    { "arriere_droite", 200, 0, 220, 110 },
    { "porte", 160, 190, 140, 98 },
  },
})
end)
