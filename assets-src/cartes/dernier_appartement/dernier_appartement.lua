-- @livrable
-- Dernier appartement (Audun-le-Tiche) : la piece a l'etage, que chatChoux et
-- Choupisson viennent de rendre. Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre dernier_appartement
--
-- 448x288 : 14x9 cases de 32 (ROOM_SIZE[1], comme le Premier appartement de
-- Normandie : meme methode, autre ambiance). Papier peint ancien a rayures
-- fanees, traces plus claires la ou etaient les cadres (un clou reste),
-- parquet a batons rompus plus fonce, fenetre du mur du fond sur la pluie
-- (vitre striee de gouttes, toits de brique d'en face sous un ciel gris),
-- rayon de lumiere grise au sol. Le bureau du Proprietaire (Tile.TeacherDesk,
-- cases 5..7 de la rangee 3) : sous-main, vieux telephone a cadran, registre
-- ouvert, boite a cles ; le Proprietaire (sprite du moteur) se tient derriere.
-- Cartons de demenagement empiles (Tile.Cardboard), scotches, marques au
-- feutre. Vide, un peu gris, jamais lugubre.
--
-- Grille recalculee comme DernierAppartementInterior.ts, comparee a
-- grille_dernier_appartement.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts dernierAppartement > assets-src/cartes/dernier_appartement/grille_dernier_appartement.json"
-- a refaire si DernierAppartementInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "dernierAppartement", file = "dernier_appartement", TW = 14, TH = 9, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for x = 5, 7 do R:set(x, 3, Tl.TeacherDesk) end
R:set(1, 1, Tl.Cardboard); R:set(2, 1, Tl.Cardboard); R:set(1, 2, Tl.Cardboard)
R:set(TW - 2, 5, Tl.Cardboard); R:set(TW - 2, 6, Tl.Cardboard)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  proprietaireSpot = { 6.5 * T, 2.5 * T },
  window = { 10 * T, 0.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("2e2724")
local LINE = C("2b2421")
local P = {
  capDk = C("7d7466"), cap = C("8c8374"), capLt = C("9e9584"), miter = C("857c6e"),
  -- papier peint ancien : fond beige, rayures vieux rose fanees
  wDeep = C("bfb39a"), wDk = C("cfc3a8"), wBase = C("ddd1b5"), wLt = C("e8dec4"),
  stripe = C("d4bfa8"), stripeDk = C("c7ae96"), ghost = C("e9e0c8"), ghostEdge = C("d6caae"),
  plinthe = C("8a6a4a"), plintheDk = C("6a4e36"), plintheLt = C("a8865e"),
  lBase = C("cbbfa3"), lDk = C("bcb095"), rBase = C("d6caae"), rDk = C("c5b99d"),
  bBase = C("c4b89c"), bSeam = C("a99d82"), bLt = C("d3c7ab"),
  -- parquet de chene fonce, un peu use
  fSeam = C("82623f"), fDk = C("8c6a48"), fA = C("9c7852"), fB = C("977450"), fC = C("a17e57"), fLt = C("aa875e"),
  dust = C("a99a80"),
}

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y == 3 then return P.wDeep end
    if y >= 28 then return (y == 28) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe) end
    if y == 27 then return P.wDk end
    local u = x % 16
    if u == 3 or u == 4 then return P.stripe end
    if u == 5 then return P.stripeDk end
    if u == 11 and (y % 6 == 2) then return P.stripe end
    return (y == 4) and P.wDk or P.wBase
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.wLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return P.plintheDk end
    if d == T - 2 or d == T - 3 then return P.plinthe end
    if (y % 16) == 3 or (y % 16) == 4 then return left and P.lDk or P.rDk end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- traces claires des cadres decroches (papier moins passe), un clou reste
local function ghost(x0, y0, x1, y1, nail)
  for y = y0, y1 do for x = x0, x1 do
    local k = y * W + x
    local edge = (x == x0 or x == x1 or y == y0 or y == y1)
    R.sol[k] = edge and P.ghostEdge or P.ghost
  end end
  if nail then R.sol[(y0 - 2) * W + (x0 + x1) // 2] = C("5a5048"); R.sol[(y0 - 3) * W + (x0 + x1) // 2] = C("5a5048") end
end
ghost(60, 8, 84, 24, true)
ghost(96, 11, 110, 22, true)
ghost(372, 7, 398, 25, true)

-- ------------------------------------------------------------------ parquet
local hb = I.herringbone(8, W, H, R.FX0 - 3, R.FY0 - 5)
R:paintFloor(function(x, y)
  local b, u, v, horiz, L, w = hb(x, y)
  local t = hash(b, 1, 6101)
  local col = (t < 0.34) and P.fA or ((t < 0.68) and P.fB or P.fC)
  if v == w - 1 or u == L - 1 then return P.fSeam end
  if v == 0 then return P.fLt end
  if v == 3 + (b % 3) and hash(b, 7, 6102) < 0.35 and u >= 3 and u <= 3 + math.floor(hash(b, 8, 6102) * 8) then return P.fDk end
  return col
end)

-- ------------------------------------------------------------------ a plat : traces de meubles, poussiere
R.cur = "flat"
do
  -- rectangle plus clair ou etait un lit (le parquet a moins fonce)
  local function trace(x0, y0, x1, y1)
    for y = y0, y1 do for x = x0, x1 do
      local k = y * W + x
      if R.sol[k] == P.fA or R.sol[k] == P.fB or R.sol[k] == P.fC then R.sol[k] = P.fLt end
    end end
  end
  trace(300, 120, 380, 168)
  trace(70, 190, 118, 214)
  -- moutons de poussiere dans les coins
  for _, d in ipairs({ { 40, 216 }, { 404, 108 }, { 160, 216 }, { 44, 120 } }) do
    R:stamp(d[1], d[2], { ".dd.", "dddd", ".dd." }, { d = P.dust })
  end
  -- rouleau d'adhesif et etiquettes tombees
  R:stamp(250, 190, { ".ooo.", "otttO", "ot.tO", "otttO", ".ooo." }, { o = LINE, t = C("c9a86a"), O = C("a8884a") })
end

-- ------------------------------------------------------------------ fenetre sur la pluie (mur du fond, centre x 320)
R.cur = "wall_decor"
do
  local cx = 320
  local x0, x1, y0, y1 = cx - 22, cx + 21, 5, 25
  local FR = { C("8a8478"), C("c9c3b5"), C("eae6dc") }
  local SKY = { C("8c99a3"), C("a2adb5"), C("b6c0c6") }
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 2, LINE)
  R:drect(x0, y0, x1, y1, FR[3]); R:drect(x1, y0 + 1, x1, y1, FR[1]); R:drect(x0 + 1, y1, x1, y1, FR[1])
  local mid = cx
  for y = y0 + 2, y1 - 2 do
    for x = x0 + 2, x1 - 2 do
      if x ~= mid and x ~= mid - 1 then
        local c = (y < y0 + 8) and SKY[3] or SKY[2]
        -- toits de brique d'en face, en bas de la vitre
        local roof = y1 - 7 + ((x // 9) % 2)
        if y >= roof then c = (y == roof) and C("6a3a2e") or C("8a4a38") end
        if y >= y1 - 3 then c = C("7e4535") end
        -- gouttes et coulures de pluie
        if (x * 7 + y) % 11 == 0 and hash(x, y, 6201) < 0.6 then c = C("d4dde2") end
        if (x % 6 == 2) and y > y0 + 3 and (y + x) % 5 ~= 0 then
          if hash(x, 1, 6202) < 0.5 then c = (y < roof) and SKY[1] or c end
        end
        R:dput(x, y, c)
      end
    end
  end
  R:drect(mid - 1, y0 + 1, mid, y1 - 1, FR[2])
  -- appui
  R:drect(x0 - 3, y1 + 2, x1 + 3, y1 + 3, LINE)
  R:drect(x0 - 2, y1 + 2, x1 + 2, y1 + 2, FR[2])
  R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 3)
  -- lumiere grise de la fenetre sur le parquet
  for y = R.FY0 + 2, R.FY0 + 30 do
    local s = (y - R.FY0) * 0.4
    for x = math.floor(x0 + 3 + s), math.floor(x1 - 3 + s) do
      if math.abs(x - (mid + s)) > 1 then R.sun[y * W + x] = true end
    end
  end
end
-- interrupteur et prise
R:drect(250, 14, 255, 21, LINE); R:drect(251, 15, 254, 20, C("ece6d6")); R:drect(252, 16, 253, 18, C("c9c2ad"))
R:drect(140, 20, 146, 25, LINE); R:drect(141, 21, 145, 24, C("ece6d6")); R:dput(142, 22, C("5a5550")); R:dput(144, 22, C("5a5550"))

-- ------------------------------------------------------------------ cartons de demenagement
R.cur = "cartons"
local KR = { C("7a5a34"), C("9a7446"), C("b58a55"), C("c9a06a"), C("dcb882") }
local function box(x0, y0, w, h, d, label)
  -- boite vue de 3/4 : dessus (profondeur d) puis face ; scotch au milieu
  local cv = px.canvas(w, h + d)
  for y = 0, d - 1 do for x = 0, w - 1 do cv:set(x, y, (y == 0 or x == 0) and KR[5] or KR[4]) end end
  for y = d, d + h - 1 do for x = 0, w - 1 do
    local c = KR[3]
    if x >= w - 2 then c = KR[2] end
    if y == d then c = KR[2] end
    cv:set(x, y, c)
  end end
  local m = w // 2
  for y = 0, d - 1 do cv:set(m, y, C("cfc09a")); cv:set(m - 1, y, C("e2d6b4")) end
  for y = d, d + 4 do cv:set(m, y, C("cfc09a")); cv:set(m - 1, y, C("e2d6b4")) end
  if label then
    for k = 0, 5 do cv:set(3 + k, d + 7, KR[1]); if k % 2 == 0 then cv:set(3 + k, d + 9, KR[1]) end end
  end
  R:piece(cv, x0, y0, LINE)
  R:castShadow(x0, y0 + d, x0 + w - 1, y0 + d + h - 1, 2)
end
-- coin haut gauche : trois cartons (cases (1,1), (2,1), (1,2))
box(34, 38, 28, 18, 9, true)
box(66, 40, 26, 16, 8, true)
box(36, 70, 26, 20, 9, true)
box(39, 26, 22, 12, 7, false)        -- empile sur le premier
-- coin droit : deux cartons l'un sur l'autre (cases (12,5), (12,6))
box(386, 186, 28, 18, 9, true)
box(388, 160, 25, 14, 8, false)

-- ------------------------------------------------------------------ bureau du Proprietaire
R.cur = "desk"
do
  local X0, Y0 = 162, 98
  local cv = px.canvas(92, 30)                   -- x 162..253, y 98..127
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function Pp(x, y, c) cv:set(x - X0, y - Y0, c) end
  local WD = { C("3e2a1c"), C("5a3c26"), C("74502f"), C("8e663c"), C("a87c4a") }
  -- plateau
  Rc(162, 98, 253, 109, WD[4]); Rc(162, 98, 253, 98, WD[5]); Rc(162, 98, 162, 109, WD[5]); Rc(253, 99, 253, 109, WD[3])
  for x = 166, 250, 13 do Rc(x, 101, x + 6, 101, WD[3]) end          -- veinage
  -- chant et facade a tiroirs
  Rc(162, 110, 253, 112, WD[2]); Rc(162, 110, 253, 110, WD[3])
  Rc(164, 113, 251, 126, WD[3]); Rc(164, 113, 164, 126, WD[4]); Rc(251, 113, 251, 126, WD[2])
  for _, dx in ipairs({ 168, 216 }) do
    Rc(dx, 115, dx + 30, 124, WD[2]); Rc(dx + 1, 116, dx + 29, 123, WD[3]); Rc(dx + 13, 119, dx + 16, 120, C("c9a86a"))
  end
  Rc(162, 127, 253, 127, WD[1])
  -- sous-main vert, registre ouvert, stylo
  Rc(190, 100, 222, 107, C("3f6a52")); Rc(190, 100, 222, 100, C("5a8a6c"))
  Rc(194, 101, 218, 106, C("efe8d4")); Rc(206, 101, 206, 106, C("c9c0a8"))
  for y = 102, 105, 1 do if y % 2 == 0 then Rc(196, y, 204, y, C("9a9488")); Rc(208, y, 216, y, C("9a9488")) end end
  Rc(219, 102, 224, 102, C("2f3e7a"))
  -- vieux telephone a cadran (noir)
  Rc(168, 100, 182, 107, C("2a2628")); Rc(168, 100, 182, 100, C("4a4448")); Rc(170, 99, 180, 99, C("2a2628"))
  for _, p in ipairs({ { 173, 103 }, { 177, 103 }, { 175, 105 }, { 175, 101 } }) do Pp(p[1], p[2], C("8a8488")) end
  Rc(171, 97, 179, 98, C("3a3438"))
  -- boite a cles en fer (couvercle ouvert, cles de laiton)
  Rc(232, 99, 247, 107, C("6a737b")); Rc(232, 99, 247, 99, C("8d969e")); Rc(234, 101, 245, 105, C("3e444a"))
  for _, kx in ipairs({ 236, 240, 243 }) do Pp(kx, 102, C("c49a34")); Pp(kx, 103, C("e4c565")); Pp(kx, 104, C("8f6c22")) end
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(162, 104, 253, 127, 3)
end

-- ------------------------------------------------------------------ ombres des murs, porte
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.plintheLt, postDk = P.plintheDk,
  dark = C("2a2422"), dark2 = C("1e1a19"),
  outside = function(x, y, k)                 -- palier de bois, marches qui descendent
    if k == 0 then return C("2a2422") end
    return ((y % 3) == 0) and C("5e4a36") or ((k == 1) and C("7a634a") or C("6a5640"))
  end,
})

R:finish({
  sunK = 1.03,
  furniture = {
    { name = "desk", kind = Tl.TeacherDesk, tol = 6 },
    { name = "cartons", kind = Tl.Cardboard, over = 16, overWall = true },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  free = { "spawn", "proprietaireSpot" },
  zooms = {
    { "bureau", 140, 60, 140, 80 },
    { "fenetre", 260, 0, 130, 60 },
    { "cartons", 20, 20, 110, 90 },
    { "cartons_droite", 360, 140, 88, 90 },
  },
})
end)
