-- @livrable
-- Premier appartement (Normandie) : l'ancien appartement de ChatChoux et
-- Choupisson, vide depuis leur demenagement. Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre appartement
--
-- 448x288 : 14x9 cases de 32 (ROOM_SIZE[1], meme piece que la maison de
-- Poulpette). Murs blancs (Tile.WallWhite), parquet a batons rompus, deux
-- fenetres au mur du fond (tringles sans rideaux, taches de soleil au sol),
-- traces plus claires la ou etaient les cadres et un meuble, canape
-- anthracite, meuble tele gris et petite tele noire, table blanche avec la
-- note ESIGELEC (tap), carton plie, rouleau d'adhesif. Un peu triste, pas
-- abandonne : ils viennent de partir.
--
-- Grille recalculee comme ApartmentInterior.ts, comparee a
-- grille_appartement.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts appartement > assets-src/cartes/appartement/grille_appartement.json"
-- a refaire si ApartmentInterior.ts change), puis controle au pixel
-- (interieur.lua) : murs sur leurs cases, porte sur la sortie, meubles sur
-- leurs cases, tap de la note sur la table, arrivee degagee.

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "appartement", TW = 14, TH = 9, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(2, 2, Tl.Sofa); R:set(3, 2, Tl.Sofa)
R:set(TW - 3, 2, Tl.TvStand)
R:set(doorX, 4, Tl.TableWhite)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  table = { (doorX + 0.5) * T, 4.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("3a3330")      -- contour de la piece
local LINE = C("2b2624")     -- contour des meubles
local P = {
  -- platre blanc
  capDk = C("857d71"), cap = C("978f82"), capLt = C("aaa295"),
  wDeep = C("cfc9bc"), wDk = C("dbd6ca"), wBase = C("e8e4da"), wLt = C("f3f0e8"), wClean = C("efece4"), wEdge = C("dcd7cc"),
  lBase = C("d2ccc0"), lDk = C("c2bcae"), lLt = C("dcd7cc"),
  rBase = C("e4e0d6"), rDk = C("d3cdc1"), rLt = C("eeebe3"),
  plinthe = C("f6f4ee"), plintheDk = C("c9c2b4"),
  bBase = C("d9d4c8"), bSeam = C("bdb6a8"), bLt = C("e6e2d8"),
  miter = C("948c80"),
  -- parquet de chene clair
  fSeam = C("a3845d"), fDk = C("b99a70"), fA = C("cfb286"), fB = C("c9ab7e"), fC = C("d5b98e"), fLt = C("dfc59c"),
}

-- ------------------------------------------------------------------ murs
-- mur du fond : 0 contour, 1..2 dessus du mur, 3..27 platre, 28 ombre de la
-- plinthe, 29..31 plinthe. Cotes : dessus 1..2, arete 3, platre (joints de
-- panneaux tous les 64), 31 angle. Bas : dessus eclaire, platre, contour.
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y == 3 then return P.wDeep end
    if y >= 29 then return (y == 29) and P.plinthe or ((y == 31) and P.plintheDk or P.wLt) end
    if y == 28 then return P.wDk end
    return (y == 4) and P.wDk or P.wBase
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.wLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return left and P.lDk or P.rDk end
    if d == T - 2 then return left and P.lBase or P.plinthe end
    if (y % 64) == 20 then return left and P.lDk or P.rDk end
    if (y % 64) == 21 then return left and P.lLt or P.rLt end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ parquet
local hb = I.herringbone(8, W, H, R.FX0 - 5, R.FY0 - 3)
R:paintFloor(function(x, y)
  local b, u, v, horiz, L, w = hb(x, y)
  local t = hash(b, 1, 501)
  local col = (t < 0.34) and P.fA or ((t < 0.68) and P.fB or P.fC)
  if v == w - 1 or u == L - 1 then return P.fSeam end
  if v == 0 then return P.fLt end
  -- veinage : un trait court le long de la lame, sur une lame sur trois
  if v == 3 + (b % 3) and hash(b, 7, 502) < 0.35 and u >= 3 and u <= 3 + math.floor(hash(b, 8, 502) * 8) then return P.fDk end
  return col
end)

-- ------------------------------------------------------------------ decor
-- fenetres au mur du fond, sans rideaux : tringle et anneaux restes -------
R.cur = "wall_decor"
local SKY = { C("7fb2d9"), C("a3cbe8"), C("cfe6f5"), C("f4fbff") }
local FRAME = { C("b9b3a7"), C("dedad1"), C("fbfaf6") }
local WINDOWS = { 168, 296 }       -- centre x
for _, cx in ipairs(WINDOWS) do
  local x0, x1, y0, y1 = cx - 15, cx + 14, 6, 25
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 2, LINE)
  R:drect(x0, y0, x1, y1, FRAME[3])
  R:drect(x1, y0 + 1, x1, y1, FRAME[1]); R:drect(x0 + 1, y1, x1, y1, FRAME[1])
  -- vitres : ciel, reflet en diagonale
  for _, pane in ipairs({ { x0 + 2, cx - 2 }, { cx + 1, x1 - 2 } }) do
    for y = y0 + 2, y1 - 2 do
      for x = pane[1], pane[2] do
        local c = (y < y0 + 8) and SKY[2] or SKY[1]
        if y == y0 + 2 then c = SKY[3] end
        local dgl = (x - pane[1]) + (y - y0)
        if dgl == 7 or dgl == 8 or dgl == 12 then c = SKY[4] end
        R:dput(x, y, c)
      end
    end
  end
  R:drect(cx - 1, y0 + 1, cx, y1 - 1, FRAME[2])            -- montant central
  R:drect(x0 + 2, (y0 + y1) // 2, x1 - 2, (y0 + y1) // 2, FRAME[2])
  R:drect(x0 - 3, y1 + 2, x1 + 3, y1 + 3, LINE)           -- appui
  R:drect(x0 - 2, y1 + 2, x1 + 2, y1 + 2, FRAME[3])
  -- tringle vide, trois anneaux oublies
  R:drect(x0 - 5, y0 - 3, x1 + 5, y0 - 3, C("6d655c"))
  R:dput(x0 - 6, y0 - 3, LINE); R:dput(x1 + 6, y0 - 3, LINE)
  for k = 0, 2 do R:dput(x0 - 3 + k * 3, y0 - 2, C("8e857a")) end
  R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 3)
  -- taches de soleil sur le parquet, decalees vers la droite (lumiere en
  -- haut a gauche), coupees par le montant et la traverse
  for y = R.FY0 + 2, R.FY0 + 46 do
    local s = (y - R.FY0) * 0.45
    local mid = math.floor(cx + s)
    for x = math.floor(x0 + 2 + s), math.floor(x1 - 2 + s) do
      if math.abs(x - mid) > 1 and math.abs(y - (R.FY0 + 22)) > 0 then R.sun[y * W + x] = true end
    end
  end
end

-- traces plus claires des cadres decroches, avec leur clou
local function trace(x0, y0, x1, y1)
  for y = y0, y1 do
    for x = x0, x1 do
      if R.sol[y * W + x] == P.wBase then
        R:S(x, y, (x == x0 or x == x1 or y == y0 or y == y1) and P.wEdge or P.wClean)
      end
    end
  end
  R:dput((x0 + x1) // 2, y0 + 2, C("5a524a"))
end
R.cur = "wall_decor"
trace(78, 8, 101, 23)
trace(108, 11, 119, 22)
trace(360, 8, 377, 20)
-- prise electrique au ras de la plinthe, pres de la tele
R:drect(329, 22, 336, 28, LINE); R:drect(330, 23, 335, 27, C("fbfaf6")); R:drect(335, 24, 335, 27, C("cdc9c0"))
R:dput(331, 25, C("6d655c")); R:dput(333, 25, C("6d655c"))

-- trace d'un meuble enleve (bibliotheque contre le mur du fond) : parquet
-- moins passe
local traceFloor = {}
for y = R.FY0, R.FY0 + 17 do for x = 218, 261 do traceFloor[y * W + x] = true end end

-- canape anthracite (cases (2,2)-(3,2) : x 64..127, y 64..95) -----------
local SOFA = { C("24262a"), C("32353a"), C("43474e"), C("585d65"), C("6c717a") }
R.cur = "sofa"
do
  local X0, Y0 = 60, 58
  local cv = px.canvas(72, 44)                 -- x 60..131, y 58..101
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- dossier
  Rc(62, 58, 129, 71, SOFA[3]); Rc(62, 58, 129, 59, SOFA[4]); Rc(62, 70, 129, 71, SOFA[2])
  for x = 64, 127, 4 do Rc(x, 61, x, 61, SOFA[4]) end            -- capitonnage
  -- assise : deux coussins
  Rc(70, 72, 121, 90, SOFA[3])
  Rc(70, 72, 121, 73, SOFA[4]); Rc(95, 72, 96, 90, SOFA[1]); Rc(97, 72, 97, 90, SOFA[4])
  Rc(70, 88, 121, 90, SOFA[2])
  -- accoudoirs (dessus eclaire, face avant)
  Rc(60, 62, 69, 97, SOFA[3]); Rc(60, 62, 69, 64, SOFA[5]); Rc(60, 62, 61, 97, SOFA[4]); Rc(69, 65, 69, 97, SOFA[2])
  Rc(122, 62, 131, 97, SOFA[3]); Rc(122, 62, 131, 64, SOFA[4]); Rc(122, 62, 122, 97, SOFA[4]); Rc(131, 62, 131, 97, SOFA[1])
  Rc(60, 90, 69, 97, SOFA[2]); Rc(122, 90, 131, 97, SOFA[1])
  -- face avant de l'assise
  Rc(70, 91, 121, 97, SOFA[2]); Rc(70, 91, 121, 91, SOFA[3]); Rc(70, 97, 121, 97, SOFA[1])
  -- pieds
  Rc(63, 98, 65, 100, SOFA[1]); Rc(126, 98, 128, 100, SOFA[1])
  cv:set(60 - X0, 62 - Y0, nil); cv:set(131 - X0, 62 - Y0, nil)
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(60, 62, 131, 100, 3)
end

-- meuble tele gris et petite tele noire (case (11,2) : x 352..383) -------
local GREY = { C("50555c"), C("6f747c"), C("8e939a"), C("aeb2b8"), C("c8cbd0") }
R.cur = "tv"
do
  local X0, Y0 = 342, 56
  local cv = px.canvas(52, 44)                  -- x 342..393, y 56..99
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- meuble : dessus, face avant a deux portes
  Rc(342, 76, 393, 83, GREY[4]); Rc(342, 76, 393, 76, GREY[5]); Rc(393, 77, 393, 83, GREY[3])
  Rc(342, 84, 393, 96, GREY[3]); Rc(342, 84, 393, 84, GREY[2])
  Rc(367, 85, 368, 96, GREY[2]); Rc(393, 84, 393, 96, GREY[2]); Rc(342, 96, 393, 96, GREY[2])
  Rc(362, 89, 364, 89, GREY[5]); Rc(371, 89, 373, 89, GREY[5])   -- poignees
  Rc(345, 97, 347, 99, GREY[1]); Rc(388, 97, 390, 99, GREY[1])  -- pieds
  -- tele : ecran noir sur son pied, reflet
  local TV = { C("121316"), C("1d1f23"), C("2e3137"), C("454952") }
  Rc(355, 56, 380, 73, TV[2]); Rc(355, 56, 380, 56, TV[3]); Rc(355, 56, 355, 73, TV[3])
  Rc(357, 58, 378, 71, TV[1])
  for k = 0, 5 do cv:set(360 + k - X0, 66 - k - Y0, TV[3]); cv:set(363 + k - X0, 68 - k - Y0, TV[3]) end
  cv:set(377 - X0, 70 - Y0, C("7fd07a"))       -- voyant de veille
  Rc(365, 74, 370, 75, TV[2]); Rc(362, 76, 373, 77, TV[3])
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(342, 76, 393, 99, 3)
end

-- table blanche et la note ESIGELEC (case (7,4) : x 224..255, y 128..159)
local WHITE = { C("aaa69d"), C("cdc9c0"), C("e9e6de"), C("f8f7f2"), C("ffffff") }
R.cur = "table"
do
  local X0, Y0 = 219, 125
  local cv = px.canvas(42, 38)                  -- x 219..260, y 125..162
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- pieds (arriere puis avant)
  Rc(222, 148, 224, 160, WHITE[2]); Rc(255, 148, 257, 160, WHITE[1])
  Rc(222, 148, 222, 160, WHITE[3])
  -- plateau et ceinture
  Rc(219, 125, 260, 146, WHITE[4]); Rc(219, 125, 260, 125, WHITE[5]); Rc(219, 125, 219, 146, WHITE[5])
  Rc(260, 126, 260, 146, WHITE[3])
  Rc(219, 147, 260, 150, WHITE[3]); Rc(219, 150, 260, 150, WHITE[2])
  Rc(221, 151, 224, 160, WHITE[3]); Rc(221, 151, 221, 160, WHITE[4]); Rc(224, 151, 224, 160, WHITE[2])
  Rc(255, 151, 258, 160, WHITE[2]); Rc(255, 151, 255, 160, WHITE[3]); Rc(258, 151, 258, 160, WHITE[1])
  cv:set(219 - X0, 125 - Y0, nil); cv:set(260 - X0, 125 - Y0, nil)
  for y = 151, 162 do for x = 225, 254 do cv:set(x - X0, y - Y0, nil) end end
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(219, 128, 260, 160, 2)
  -- la note : feuille pliee, trois lignes d'encre bleue, un coeur
  local PAPER = { C("cfc8b6"), C("efe9da"), C("fffdf6") }
  local INK = C("3f5fa8")
  R:drect(232, 136, 248, 148, LINE)
  R:drect(233, 137, 247, 147, PAPER[3]); R:drect(247, 138, 247, 147, PAPER[2]); R:drect(233, 147, 247, 147, PAPER[1])
  R:dput(247, 137, PAPER[1]); R:dput(248, 136, nil); R:dput(246, 137, LINE)
  R:drect(235, 139, 243, 139, INK); R:drect(235, 141, 245, 141, INK); R:drect(235, 143, 241, 143, INK)
  R:dput(243, 144, C("d9546a")); R:dput(245, 144, C("d9546a")); R:drect(243, 145, 245, 145, C("d9546a")); R:dput(244, 146, C("d9546a"))
end

-- carton plie et rouleau d'adhesif, a plat pres du mur de droite ---------
R.cur = "flat"
do
  local BOX = { C("8a6238"), C("b0844f"), C("c99c62"), C("dcb67d") }
  local x0, y0, x1, y1 = 358, 192, 399, 214
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, BOX[3]); R:drect(x0, y0, x1, y0, BOX[4]); R:drect(x1, y0, x1, y1, BOX[2]); R:drect(x0, y1, x1, y1, BOX[2])
  R:drect(x0, y0 + 10, x1, y0 + 10, BOX[2])                     -- pli
  R:drect(x0 + 16, y0, x0 + 22, y1, C("d8c9a4")); R:drect(x0 + 16, y0, x0 + 16, y1, C("c2b28a"))   -- adhesif
  R:drect(x0 + 4, y0 + 3, x0 + 10, y0 + 3, BOX[1]); R:drect(x0 + 4, y0 + 5, x0 + 8, y0 + 5, BOX[1])  -- "fragile" griffonne
  R:shade(R.shadow, x0 + 2, y1 + 2, x1 + 2, y1 + 2); R:shade(R.shadow, x1 + 2, y0 + 2, x1 + 2, y1 + 2)
  -- rouleau d'adhesif
  local rx, ry = 338, 226
  for y = ry - 5, ry + 5 do
    for x = rx - 6, rx + 6 do
      local dx, dy = (x + 0.5 - rx) / 6.2, (y + 0.5 - ry) / 5.2
      local d = dx * dx + dy * dy
      if d <= 1 then
        local c = C("d8c9a4")
        if d < 0.3 then c = nil elseif d < 0.45 then c = C("8a7a58") elseif dx > 0.2 and dy > 0 then c = C("b9a984") end
        R:dput(x, y, c)
      elseif d <= 1.4 then R:dput(x, y, LINE) end
    end
  end
  -- paillasson laisse devant la porte
  local MAT = { C("5a2a12"), C("7a3a18"), C("974b22"), C("b86a35") }
  R.cur = "mat"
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
  -- moutons de poussiere
  R.cur = "flat"
  for _, p in ipairs({ { 44, 236 }, { 400, 44 }, { 150, 104 }, { 302, 250 } }) do
    R:stamp(p[1], p[2], { ".oo.", "oOOo", ".oo." }, { o = C("b3aea4"), O = C("cbc6bc") })
  end
end

-- ombres des murs, porte ---------------------------------------------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = C("e3dfd5"), postLt = C("fbfaf6"), postDk = C("bdb6a8"),
  dark = C("2c2622"), dark2 = C("211c19"),
  outside = function(x, y, k)                 -- paves du parvis
    if k == 0 then return (hash(x, 1, 510) < 0.5) and C("2c2622") or C("7f7b73") end
    local u = (x + ((y % 2 == 0) and 0 or 3)) % 6
    return (u == 0) and C("6f6a62") or ((k == 1) and C("9d988e") or C("aaa59b"))
  end,
})

-- parquet moins passe sous l'ancienne bibliotheque (eclairci, puis l'ombre
-- du mur passe par-dessus)
for key in pairs(traceFloor) do R.sun[key] = true end

R:finish({
  furniture = {
    { name = "sofa", kind = Tl.Sofa, tol = 12 },
    { name = "tv", kind = Tl.TvStand, tol = 12 },
    { name = "table", kind = Tl.TableWhite, tol = 4 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat", "mat" },
  taps = { { "table", "table" } },
  free = { "spawn" },
  zooms = {
    { "canape", 30, 30, 150, 100 },
    { "tele", 300, 30, 148, 100 },
    { "fenetres", 130, 0, 200, 80 },
    { "table", 180, 110, 110, 70 },
    { "porte", 160, 190, 140, 98 },
    { "carton", 300, 170, 148, 80 },
  },
})
end)
