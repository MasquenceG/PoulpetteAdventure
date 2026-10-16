-- @livrable
-- Chambre 44 de l'Hotel 5 etoiles (Port de Soller) : la chambre ou attend
-- Bebe-Poulpette. Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre chambre44
--
-- 320x224 : 10x7 cases de 32. Une chambre d'hotel de luxe mediterraneenne,
-- lumineuse : murs creme a filet dore, moquette bleu de mer a motif discret
-- (Bebe-Poulpette, orange, y ressort), grande baie vitree sur la mer au mur du
-- fond (ciel, baie, voilier, rideaux en lin), soleil au sol. Grand lit
-- (Tile.Bed, cases 7..8 de la rangee 1) : tete de lit capitonnee, draps
-- blancs, cygne en serviettes, chocolat sur l'oreiller, table de nuit et
-- lampe. Tapis devant le lit, chaussons de l'hotel.
--
-- Teintes reservees (tests de fumee) : l'orange de Bebe-Poulpette (#f08a3c,
-- compte a l'ecran pour savoir si elle est la) et les teintes propres a son
-- sprite n'apparaissent nulle part (controle dans R:finish).
--
-- Grille recalculee comme Chambre44Interior.ts, comparee a
-- grille_chambre44.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts chambre44 > assets-src/cartes/chambre44/grille_chambre44.json"
-- a refaire si Chambre44Interior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "chambre44", TW = 10, TH = 7, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end, Tl.Rug)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(TW - 3, 1, Tl.Bed); R:set(TW - 2, 1, Tl.Bed)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  bebeSpot = { (doorX + 0.5) * T, 3.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("3a2e28")
local LINE = C("33282a")
local P = {
  capDk = C("9a8a70"), cap = C("ab9b80"), capLt = C("bcad92"), miter = C("a29276"),
  wDeep = C("d8ccb2"), wDk = C("e4d9c0"), wBase = C("efe6d0"), wLt = C("f8f2e2"),
  gold = C("c9a24a"), goldLt = C("e6c870"), goldDk = C("9a7a30"),
  plinthe = C("f4ecda"), plintheDk = C("c9bca0"),
  lBase = C("e2d8c0"), lDk = C("d2c8ae"), rBase = C("ebe2ca"), rDk = C("dad0b8"),
  bBase = C("ddd2b8"), bSeam = C("c4b89c"), bLt = C("e8dec6"),
  -- moquette bleu de mer
  cBase = C("5f8aa2"), cAlt = C("5a8499"), cMotif = C("6c97ae"), cDk = C("4e778c"), cLt = C("78a2b8"),
}

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y == 3 then return P.wDeep end
    if y >= 29 then return (y == 29) and P.plinthe or ((y == 31) and P.plintheDk or P.wLt) end
    if y == 28 then return P.goldDk end
    if y == 27 then return P.gold end
    if y == 8 then return P.gold end
    return (y == 4) and P.wDk or P.wBase
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.wLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return P.plintheDk end
    if d == T - 2 then return P.plinthe end
    if d == T - 5 then return P.gold end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ moquette
R:paintFloor(function(x, y)
  local fx, fy = x - R.FX0, y - R.FY0
  -- petit motif de losanges clairsemes (rangees decalees)
  local u, v = fx % 16, fy % 16
  local sh = ((fy // 16) % 2 == 0) and 0 or 8
  local uu = (fx + sh) % 16
  if (uu == 8 and (v == 7 or v == 9)) or ((uu == 7 or uu == 9) and v == 8) then return P.cMotif end
  if hash(x, y, 8101) < 0.05 then return P.cAlt end
  return P.cBase
end)

-- ------------------------------------------------------------------ baie vitree sur la mer (mur du fond, a gauche)
R.cur = "wall_decor"
do
  local x0, x1, y0, y1 = 40, 179, 4, 27
  local FR = { C("8a8478"), C("d6d0c2"), C("f6f2e8") }
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, FR[3])
  for y = y0 + 2, y1 - 2 do
    for x = x0 + 2, x1 - 2 do
      local c
      if y < y0 + 9 then c = (y < y0 + 5) and C("8ac4ea") or C("a8d6f2")       -- ciel
      elseif y < y0 + 11 then c = C("7a9a6a")                                     -- cote lointaine
      else c = ((x + y * 3) % 17 == 0) and C("8ed0ec") or C("3f8ec4") end          -- baie
      if y >= y0 + 11 and (y - y0) % 4 == 1 and (x // 7) % 3 == 0 then c = C("6ab4dc") end
      R:dput(x, y, c)
    end
  end
  -- montagne lointaine
  for x = x0 + 2, x1 - 2 do
    local hgt = math.floor(4 + 3 * math.sin((x - x0) * 0.07) + 2 * math.sin((x - x0) * 0.19))
    for y = y0 + 11 - hgt, y0 + 10 do R:dput(x, y, (y == y0 + 11 - hgt) and C("9ab08a") or C("7a9a6a")) end
  end
  -- voilier
  R:stamp(120, y0 + 9, { "...w..", "..ww..", ".www..", "wwww..", "oooooo", ".oooo." }, { w = C("f8f8f4"), o = C("8a5a3a") })
  -- montants de la baie (trois vantaux)
  for _, mx in ipairs({ x0 + 46, x0 + 93 }) do R:drect(mx, y0 + 1, mx + 1, y1 - 1, FR[2]) end
  R:drect(x0 + 2, y0 + 2, x0 + 4, y1 - 2, FR[2])
  -- rideaux de lin, attaches de part et d'autre
  for _, cx in ipairs({ x0 - 6, x1 - 2 }) do
    for y = y0 - 1, y1 + 2 do
      local w = (y > y0 + 12 and y < y0 + 16) and 4 or 7
      for x = cx, cx + w do R:dput(x, y, ((x - cx) % 3 == 0) and C("dcd2bc") or C("efe8d8")) end
      R:dput(cx + w + 1, y, LINE)
      R:dput(cx - 1, y, LINE)
    end
    R:drect(cx, y0 + 13, cx + 7, y0 + 14, P.gold)
  end
  -- tringle doree
  R:drect(x0 - 8, y0 - 3, x1 + 8, y0 - 2, P.gold); R:drect(x0 - 8, y0 - 3, x1 + 8, y0 - 3, P.goldLt)
  -- soleil de la baie sur la moquette
  for y = R.FY0 + 2, R.FY0 + 46 do
    local s = (y - R.FY0) * 0.5
    for x = math.floor(x0 + 4 + s), math.floor(x1 - 4 + s) do
      if (x - math.floor(x0 + 46 + s)) % 47 > 2 then R.sun[y * W + x] = true end
    end
  end
end
-- petit tableau (une crique) au-dessus de la porte, applique doree
do
  R:drect(196, 6, 213, 20, P.goldDk); R:drect(197, 7, 212, 19, P.gold)
  R:drect(199, 9, 210, 17, C("a8d6f2")); R:drect(199, 14, 210, 17, C("3f8ec4")); R:drect(199, 13, 204, 15, C("d9a24e"))
end

-- ------------------------------------------------------------------ a plat : tapis devant le lit, chaussons
R.cur = "flat"
do
  local x0, x1, y0, y1 = 212, 290, 72, 98
  for y = y0, y1 do for x = x0, x1 do
    local c = C("e6dcc4")
    if x == x0 or x == x1 or y == y0 or y == y1 then c = C("b9a982")
    elseif x == x0 + 2 or x == x1 - 2 or y == y0 + 2 or y == y1 - 2 then c = P.gold
    elseif ((x - x0) + (y - y0)) % 6 == 0 then c = C("ddd2b6") end
    R:dput(x, y, c)
  end end
  R:shade(R.shadow, x0 + 2, y1 + 1, x1 + 1, y1 + 1)
  -- chaussons blancs de l'hotel
  for _, sx in ipairs({ 228, 238 }) do
    R:stamp(sx, 104, { ".ooo.", "owwwo", "owwwo", "owgwo", ".ooo." }, { o = C("b9b2a2"), w = C("fbf8f0"), g = P.gold })
  end
end

-- ------------------------------------------------------------------ grand lit (cases 7..8, rangee 1)
R.cur = "bed"
do
  local X0, Y0 = 224, 18
  local cv = px.canvas(64, 62)               -- x 224..287, y 18..79
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function Pp(x, y, c) cv:set(x - X0, y - Y0, c) end
  -- tete de lit capitonnee (contre le mur du fond)
  local HB = { C("5a6e7e"), C("6e8494"), C("86a0b0") }
  Rc(226, 18, 285, 34, HB[2]); Rc(226, 18, 285, 18, HB[3])
  for y = 22, 32, 5 do for x = 230, 282, 7 do Pp(x, y, HB[1]); Pp(x + 1, y, HB[3]) end end
  Rc(225, 18, 225, 34, P.goldDk); Rc(286, 18, 286, 34, P.goldDk)
  -- matelas et draps blancs, couverture pliee au pied
  local SH = { C("c9c6be"), C("e2e0d8"), C("f4f2ec"), C("fdfcf8") }
  Rc(226, 35, 285, 70, SH[3]); Rc(226, 35, 226, 70, SH[4]); Rc(285, 35, 285, 70, SH[2])
  Rc(226, 60, 285, 70, C("4e778c")); Rc(226, 60, 285, 60, C("6c97ae")); Rc(226, 70, 285, 70, C("3e6578"))
  for x = 230, 282, 6 do Pp(x, 65, P.gold) end
  -- deux oreillers, chocolats
  for _, ox in ipairs({ 229, 257 }) do
    Rc(ox, 37, ox + 25, 47, SH[4]); Rc(ox, 47, ox + 25, 47, SH[2]); Rc(ox + 25, 38, ox + 25, 47, SH[2])
    Rc(ox + 18, 44, ox + 20, 45, P.gold); Pp(ox + 18, 44, P.goldLt)    -- chocolat dore
  end
  -- cygne en serviettes, au milieu du lit
  local sw = { "...oo....", "..owwo...", "..owo....", "..ow.....", ".oww.ooo.", "owwwwwwwo", "owwwwwwo.", ".ooooooo." }
  for j, row in ipairs(sw) do for i = 1, #row do
    local ch = row:sub(i, i)
    if ch == "o" then Pp(250 + i, 49 + j, SH[1]) elseif ch == "w" then Pp(250 + i, 49 + j, SH[4]) end
  end end
  Pp(254, 50, C("e8843a"))
  -- pied de lit et chant
  Rc(226, 71, 285, 75, C("8a6a44")); Rc(226, 71, 285, 71, C("a8885a")); Rc(226, 75, 285, 75, C("5a4428"))
  Rc(228, 76, 231, 79, C("5a4428")); Rc(280, 76, 283, 79, C("5a4428"))
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(226, 40, 286, 79, 3)
end
-- table de nuit et lampe, a gauche du lit (sur la case du lit, contre le mur)
R.cur = "bed"
do
  R:drect(206, 34, 222, 58, LINE)
  R:drect(207, 35, 221, 57, C("8a6a44")); R:drect(207, 35, 221, 37, C("a8885a")); R:drect(207, 46, 221, 46, C("5a4428"))
  R:dput(214, 41, P.goldLt); R:dput(214, 51, P.goldLt)
  -- lampe : pied dore, abat-jour creme eclaire
  R:drect(212, 27, 216, 34, P.goldDk); R:drect(213, 27, 215, 34, P.gold)
  R:drect(207, 17, 221, 26, LINE); R:drect(208, 18, 220, 25, C("fbeab8")); R:drect(208, 18, 213, 20, C("fff8e0")); R:drect(218, 21, 220, 25, C("e6c88a"))
  R:castShadow(207, 46, 221, 58, 2)
end

-- ------------------------------------------------------------------ ombres des murs, porte
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.wLt, postDk = P.plintheDk,
  dark = C("3a3230"), dark2 = C("2c2624"),
  outside = function(x, y, k)                 -- marbre du hall
    if k == 0 then return C("3a3230") end
    return ((x + y) % 9 == 0) and C("c9c0ae") or ((k == 1) and C("ddd5c4") or C("e8e1d2"))
  end,
})

R:finish({
  sunK = 1.08,
  furniture = { { name = "bed", kind = Tl.Bed, tol = 12, over = 18, overWall = true } },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  free = { "spawn", "bebeSpot" },
  forbid = {
    f08a3c = "Bebe-Poulpette (base)", ffb36e = "Bebe-Poulpette", d66c2c = "Bebe-Poulpette", c47a78 = "Bebe-Poulpette",
    ["3fb3c4"] = "Bebe-Poulpette (noeud)", ["4a2a14"] = "placeholder de Bebe-Poulpette (yeux)",
    ["8a5f9e"] = "placeholder Tile.Rug", e8e4da = "placeholder Tile.WallWhite", d96b8a = "placeholder Tile.Bed",
  },
  zooms = {
    { "baie", 20, 0, 190, 50 },
    { "lit", 190, 10, 130, 100 },
  },
})
end)
