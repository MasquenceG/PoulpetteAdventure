-- @livrable
-- Hall de l'Hotel 5 etoiles (Port de Soller). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre hotel_soller
--
-- 512x352 : 16x11 cases de 32. « Une entree tres belle » (GAME_DESIGN.md) :
-- dallage de marbre creme et gris perle a cabochons, frise de bordure, murs
-- creme a pilastres et corniche dores, cinq etoiles dorees au-dessus de la
-- porte de la chambre 44. Sur le mur du haut : quatre portes de chambres
-- decoratives, fermees (Tile.DoorClosed, numeros 41, 42, 45, 46) et l'unique
-- porte qui s'ouvre, au centre (Tile.DoorChambre44, portail : entrouverte sur
-- le couloir, plaque « 44 »). Tapis d'honneur rouge et or de la sortie a la
-- chambre (Tile.Rug, colonne 8). Reception vide (Tile.BarCounter, cases 3..5
-- de la rangee 3) : comptoir de bois verni, sonnette, registre, tableau des
-- cles au mur. Coin salon (Tile.Sofa, Tile.LoungeTable) : canape de velours
-- vert, table basse, bouquet. Bar (Tile.BarCounter, cases 12..13 de la
-- rangee 6) : comptoir de marbre, verres, citrons, bouteilles.
--
-- Grille recalculee comme HotelSollerInterior.ts, comparee a
-- grille_hotel_soller.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts hotelSoller > assets-src/cartes/hotel_soller/grille_hotel_soller.json"
-- a refaire si HotelSollerInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "hotelSoller", file = "hotel_soller", TW = 16, TH = 11, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end, Tl.MarbleFloor)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(doorX, 0, Tl.DoorChambre44)
for _, x in ipairs({ 3, 5, 11, 13 }) do R:set(x, 0, Tl.DoorClosed) end
for x = 3, 5 do R:set(x, 3, Tl.BarCounter) end
R:set(2, 7, Tl.Sofa); R:set(3, 7, Tl.Sofa)
R:set(2, 8, Tl.LoungeTable)
R:set(12, 6, Tl.BarCounter); R:set(13, 6, Tl.BarCounter)
for y = 3, 8 do R:set(doorX, y, Tl.Rug) end
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  returnFromChambre = { (doorX + 0.5) * T, 1.5 * T },
  reception = { 4.5 * T, 3.5 * T },
  bar = { 12.5 * T, 6.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("33282a")
local LINE = C("2e2426")
local P = {
  capDk = C("a89878"), cap = C("b8a888"), capLt = C("c9ba9a"), miter = C("b0a080"),
  wDeep = C("dccfb2"), wDk = C("e6dbc0"), wBase = C("f1e8d2"), wLt = C("faf4e4"),
  gold = C("c9a24a"), goldLt = C("ecd07a"), goldDk = C("9a7a30"),
  plinthe = C("8a6a44"), plintheDk = C("6a5034"), plintheLt = C("a8885a"),
  lBase = C("e4d8bc"), lDk = C("d4c8ac"), rBase = C("ece1c6"), rDk = C("dcd0b4"),
  bBase = C("dfd3b8"), bSeam = C("c6b99c"), bLt = C("eae0c8"),
  -- marbre
  mA = C("efe8da"), mB = C("e0dcd2"), mVein = C("cfc8ba"), mJ = C("bdb4a2"), mTag = C("8a7a5a"),
  mBorder = C("7a6a5a"), mBorderLt = C("9a8a72"),
  -- tapis rouge
  rug = C("a8323a"), rugDk = C("82262c"), rugLt = C("c4464a"),
  WOOD = { C("4a2c1c"), C("6a3e26"), C("8a5434"), C("a86c44") },
}

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y == 3 then return P.goldDk elseif y == 4 then return P.gold end
    if y >= 28 then return (y == 28) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe) end
    -- pilastres tous les 64 px
    local u = x % 64
    if u >= 30 and u <= 33 then return (u == 30) and P.wLt or ((u == 33) and P.wDk or P.wBase) end
    if y == 27 then return P.wDk end
    return (y == 5) and P.wDk or P.wBase
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.wLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return P.plintheDk end
    if d == T - 2 or d == T - 3 then return P.plinthe end
    if d == T - 6 then return P.gold end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ dallage de marbre
R:paintFloor(function(x, y)
  local fx, fy = x - R.FX0, y - R.FY0
  local Wf, Hf = R.FX1 - R.FX0 + 1, R.FY1 - R.FY0 + 1
  -- frise de bordure
  local e = math.min(fx, fy, Wf - 1 - fx, Hf - 1 - fy)
  if e < 8 then
    if e == 0 or e == 7 then return P.mBorder end
    if e == 1 or e == 6 then return P.mBorderLt end
    return (((fx + fy) // 4) % 2 == 0) and P.mB or P.mA
  end
  local u, v = fx % 32, fy % 32
  if u == 31 or v == 31 then return P.mJ end
  local light = ((fx // 32 + fy // 32) % 2 == 0)
  -- cabochon aux croisements
  if (u <= 2 or u >= 29) and (v <= 2 or v >= 29) then return P.mTag end
  local col = light and P.mA or P.mB
  -- veines fines
  local vv = (u + math.floor(math.sin((v + (fx // 32) * 7) * 0.4) * 3) + (fy // 32) * 5) % 23
  if vv == 0 and vnoise(x, y, 9, 9101) > 0.62 then col = P.mVein end
  return col
end)

-- ------------------------------------------------------------------ a plat : tapis d'honneur (colonne 8, rangees 3..10)
R.cur = "flat"
do
  local x0, x1, y0, y1 = 8 * T + 2, 9 * T - 3, 3 * T - 4, R.FY1
  for y = y0, y1 do for x = x0, x1 do
    local c = P.rug
    if x == x0 or x == x1 then c = P.goldDk elseif x == x0 + 1 or x == x1 - 1 then c = P.gold
    elseif x == x0 + 3 or x == x1 - 3 then c = P.rugDk
    elseif (y - y0) % 12 == 0 and x > x0 + 4 and x < x1 - 4 then c = P.rugLt end
    R:dput(x, y, c)
  end end
  -- franges en haut
  for x = x0 + 1, x1 - 1, 2 do R:dput(x, y0 - 1, P.goldLt) end
end

-- ------------------------------------------------------------------ portes du mur du haut
R.cur = "doors"
local function roomDoor(tx, num, open)
  local x0, x1 = tx * T + 4, tx * T + 27
  local W1 = P.WOOD
  R:drect(x0 - 2, 5, x1 + 2, 31, LINE)
  R:drect(x0 - 1, 6, x1 + 1, 31, P.gold)                       -- chambranle dore
  if open then
    -- entrouverte : on voit le couloir (lumiere chaude) et le battant pivote
    for y = 7, 31 do for x = x0, x1 do
      R:dput(x, y, (y < 12) and C("fbeab8") or ((y - 7) % 6 == 0 and C("d9a94e") or C("f3d58b")))
      R.door[y * W + x] = true
    end end
    R:drect(x0, 7, x0 + 7, 31, W1[3]); R:drect(x0, 7, x0, 31, W1[4]); R:drect(x0 + 7, 7, x0 + 7, 31, W1[1])
    R:dput(x0 + 5, 19, P.goldLt)
  else
    R:drect(x0, 7, x1, 31, W1[3])
    R:drect(x0 + 3, 10, x1 - 3, 18, W1[2]); R:drect(x0 + 3, 21, x1 - 3, 29, W1[2])
    R:drect(x0 + 4, 11, x1 - 4, 17, W1[3]); R:drect(x0 + 4, 22, x1 - 4, 28, W1[3])
    R:drect(x0, 7, x0, 31, W1[4]); R:drect(x1, 7, x1, 31, W1[1])
    R:drect(x1 - 4, 19, x1 - 3, 20, P.goldLt)                 -- poignee
  end
  -- plaque de numero
  R:drect(x0 + 7, 1, x1 - 7, 5, P.goldDk); R:drect(x0 + 8, 1, x1 - 8, 4, P.gold)
  R:text(x0 + 8, 0, num, LINE)
end
for _, d in ipairs({ { 3, "41" }, { 5, "42" }, { 11, "45" }, { 13, "46" } }) do roomDoor(d[1], d[2], false) end
roomDoor(doorX, "44", true)

-- ------------------------------------------------------------------ mur du haut : tableaux, appliques, etoiles
R.cur = "wall_decor"
do
  -- cinq etoiles dorees au-dessus des portes, de part et d'autre du 44
  local function star(cx, cy)
    R:stamp(cx - 3, cy - 3, { "...d...", "..dgd..", "ddgggdd", ".dgggd.", ".dgdgd.", ".d...d." }, { d = P.goldDk, g = P.goldLt })
  end
  for k, sx in ipairs({ 225, 239, 290, 304, 318 }) do star(sx, 13) end
  -- tableaux (une crique, un voilier) entre les portes
  local function frame(x0, x1, sea)
    R:drect(x0 - 1, 9, x1 + 1, 25, P.goldDk); R:drect(x0, 10, x1, 24, P.gold)
    R:drect(x0 + 2, 12, x1 - 2, 22, C("a8d6f2")); R:drect(x0 + 2, 17, x1 - 2, 22, C("3f8ec4"))
    if sea then R:drect(x0 + 4, 14, x0 + 9, 17, C("d9a24e")) else R:stamp(x0 + 6, 13, { ".w.", "ww.", "www", "ooo" }, { w = C("f8f8f4"), o = C("8a5a3a") }) end
  end
  frame(44, 84, true); frame(386, 412, false)
  -- tableau des cles derriere la reception
  R:drect(130, 8, 158, 24, LINE); R:drect(131, 9, 157, 23, P.WOOD[2])
  for k = 0, 4 do
    local kx = 134 + k * 5
    R:dput(kx, 12, P.goldLt); R:dput(kx, 13, P.gold); R:dput(kx, 14, P.gold)
    R:dput(kx, 19, P.goldLt); R:dput(kx, 20, P.gold)
  end
  -- appliques
  for _, ax in ipairs({ 200, 330 }) do
    R:drect(ax - 3, 10, ax + 3, 17, LINE); R:drect(ax - 2, 11, ax + 2, 16, C("fbeab8")); R:dput(ax - 2, 11, C("fff8e0"))
    R:drect(ax - 1, 18, ax + 1, 19, P.goldDk)
  end
end

-- ------------------------------------------------------------------ reception vide (cases 3..5, rangee 3)
R.cur = "counter"
do
  local X0, Y0 = 97, 88
  local cv = px.canvas(94, 40)               -- x 97..190, y 88..127
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function Pp(x, y, c) cv:set(x - X0, y - Y0, c) end
  local Wd = P.WOOD
  -- plateau de marbre
  Rc(97, 96, 190, 104, P.mA); Rc(97, 96, 190, 96, C("fbf8f0")); Rc(97, 104, 190, 104, P.mVein)
  -- facade de bois verni a panneaux, filet dore
  Rc(97, 105, 190, 126, Wd[3]); Rc(97, 105, 190, 106, P.gold)
  for x = 101, 186, 23 do Rc(x, 109, x + 18, 123, Wd[2]); Rc(x + 1, 110, x + 17, 122, Wd[3]); Rc(x + 1, 110, x + 17, 110, Wd[4]) end
  Rc(97, 105, 97, 126, Wd[4]); Rc(190, 105, 190, 126, Wd[1]); Rc(97, 126, 190, 126, Wd[1])
  -- sonnette doree, registre ouvert, porte-plume, petite plaque RECEPTION
  Rc(110, 92, 116, 95, P.gold); Rc(112, 90, 114, 91, P.goldLt); Pp(113, 89, P.goldDk)
  Rc(140, 97, 168, 103, C("f4f0e2")); Rc(154, 97, 154, 103, C("c9c0a8"))
  for y = 98, 102, 2 do Rc(142, y, 151, y, C("9a9488")); Rc(157, y, 166, y, C("9a9488")) end
  Rc(172, 93, 186, 98, LINE); Rc(173, 94, 185, 97, P.goldLt)
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(97, 104, 190, 127, 3)
end

-- ------------------------------------------------------------------ coin salon : canape (cases 2..3, rangee 7), table basse (2, 8)
R.cur = "sofa"
do
  local X0, Y0 = 65, 212
  local cv = px.canvas(62, 40)               -- x 65..126, y 212..251
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local V = { C("2a5040"), C("3a6a54"), C("4e866a"), C("6aa284") }
  Rc(66, 214, 125, 230, V[2]); Rc(66, 214, 125, 215, V[3])          -- dossier
  for x = 72, 120, 12 do Rc(x, 219, x + 1, 226, V[1]) end            -- capitons
  Rc(65, 222, 71, 246, V[2]); Rc(120, 222, 126, 246, V[1])            -- accoudoirs
  Rc(65, 222, 71, 222, V[4]); Rc(120, 222, 126, 222, V[3])
  Rc(72, 231, 119, 243, V[3]); Rc(72, 231, 119, 232, V[4]); Rc(95, 231, 96, 243, V[2])   -- assise
  Rc(66, 244, 125, 247, V[1])
  Rc(68, 248, 70, 251, P.goldDk); Rc(121, 248, 123, 251, P.goldDk)
  -- coussin dore
  Rc(76, 222, 86, 231, P.gold); Rc(76, 222, 86, 222, P.goldLt)
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(65, 230, 126, 251, 3)
end
R.cur = "lounge_table"
do
  local X0, Y0 = 67, 254
  local cv = px.canvas(28, 30)               -- x 67..94, y 254..283
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  Rc(67, 266, 94, 273, P.mA); Rc(67, 266, 94, 266, C("fbf8f0")); Rc(67, 273, 94, 273, P.mVein)
  Rc(70, 274, 72, 283, P.goldDk); Rc(89, 274, 91, 283, P.goldDk)
  -- bouquet dans un vase bleu, magazines
  Rc(76, 260 - 0, 81, 265, C("3a6aa8"))
  for _, f in ipairs({ { 74, 258, C("f28cb1") }, { 78, 256, C("f6d34a") }, { 82, 258, C("fbf7f0") }, { 77, 260, C("5aa040") }, { 81, 261, C("5aa040") } }) do
    Rc(f[1], f[2], f[1] + 1, f[2] + 1, f[3])
  end
  Rc(84, 268, 92, 271, C("d0463c")); Rc(85, 267, 91, 268, C("f4f0e2"))
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(67, 273, 94, 283, 2)
end

-- ------------------------------------------------------------------ bar (cases 12..13, rangee 6)
R.cur = "counter"
do
  local X0, Y0 = 385, 184
  local cv = px.canvas(62, 40)               -- x 385..446, y 184..223
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function Pp(x, y, c) cv:set(x - X0, y - Y0, c) end
  -- comptoir de marbre noir veine d'or, facade de bois
  Rc(385, 194, 446, 201, C("3a3638")); Rc(385, 194, 446, 194, C("5a5658")); Rc(392, 197, 410, 197, P.goldDk)
  Rc(385, 202, 446, 222, P.WOOD[3]); Rc(385, 202, 446, 203, P.gold)
  for x = 389, 442, 14 do Rc(x, 206, x + 10, 219, P.WOOD[2]); Rc(x + 1, 207, x + 9, 207, P.WOOD[4]) end
  Rc(385, 223, 446, 223, P.WOOD[1])
  -- verres a cocktail, citrons, bouteilles
  for _, gx in ipairs({ 392, 400 }) do Rc(gx, 189, gx + 3, 191, C("d8eef4")); Pp(gx + 1, 192, C("b8d0d8")); Pp(gx + 1, 193, C("b8d0d8")) end
  Rc(410, 190, 413, 193, C("f6e04a")); Pp(410, 190, C("fff4a0")); Rc(415, 191, 417, 193, C("f6e04a"))
  for k, c in ipairs({ C("4a8a4a"), C("a8323a"), C("c9a24a") }) do
    local bx = 424 + k * 6
    Rc(bx, 184, bx + 3, 193, c); Rc(bx + 1, 182, bx + 2, 183, LINE); Pp(bx, 185, C("f4f0e2"))
  end
  R:piece(cv, X0, Y0 + 1, LINE)
  R:castShadow(385, 202, 446, 224, 3)
end

-- ------------------------------------------------------------------ ombres des murs, porte (vitree, sur la promenade ensoleillee)
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.plintheLt, postDk = P.plintheDk,
  dark = C("6a8a9a"), dark2 = C("5a7888"),
  outside = function(x, y, k)                 -- pave chaud ensoleille
    if k == 0 then return C("5a7888") end
    return ((x + y) % 7 == 0) and C("c9b48a") or ((k == 1) and C("e2cfa6") or C("ead8b0"))
  end,
})

R:finish({
  sunK = 1.06,
  portals = { [Tl.Exit] = true, [Tl.DoorChambre44] = true },
  furniture = {
    { name = "counter", kind = Tl.BarCounter, over = 16 },
    { name = "sofa", kind = Tl.Sofa, tol = 10, over = 16 },
    { name = "lounge_table", kind = Tl.LoungeTable, tol = 12, over = 16 },
  },
  wallDecor = { "wall_decor", "doors" },
  flat = { "flat" },
  free = { "spawn", "returnFromChambre" },
  forbid = {
    ece6da = "placeholder Tile.MarbleFloor", e8e4da = "placeholder Tile.WallWhite", ["7a4a2a"] = "placeholder Tile.BarCounter",
    ["3a3d42"] = "placeholder Tile.Sofa", b8b0a0 = "placeholder Tile.LoungeTable", ["8a5f9e"] = "placeholder Tile.Rug", ["5a3a20"] = "placeholder des portes",
  },
  zooms = {
    { "portes", 60, 0, 400, 40 },
    { "reception", 80, 60, 140, 80 },
    { "salon", 40, 190, 120, 110 },
    { "bar", 360, 160, 130, 80 },
  },
})
end)
