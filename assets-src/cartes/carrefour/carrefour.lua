-- @livrable
-- Carrefour (Audun-le-Tiche) : le supermarche du coin. Vrai pixel art,
-- 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre carrefour
--
-- 576x384 : 18x12 cases de 32. Grand carrelage blanc casse, murs blancs a
-- bandeau bleu, nom du magasin en lettres de pixels au-dessus des rayons
-- (« CARREFOUR » : nom garde tel quel par l'utilisateur, simple texte, aucun
-- logo), affiches « PROMO ». Deux rangees de gondoles (Tile.Shelf, rangees 3
-- et 5) pleines de produits colores ; caisse sans caissier (Tile.BarCounter,
-- cases 3..5 de la rangee 9) : tapis roulant, caisse enregistreuse, pile de
-- paniers rouges. Rayon jardinerie (Tile.GardenRack, cases 14..15 de la
-- rangee 1) sous l'enseigne « JARDIN » : etagere de pots, sachets de graines,
-- arrosoir. Le Plant de tomate cerise n'est PAS peint : le moteur pose
-- prop_plant_tomate (assets-src/objets/plant_tomate/) sur l'etagere tant
-- qu'il n'est pas dans le Sac ; sa place est laissee libre.
--
-- Grille recalculee comme CarrefourInterior.ts, comparee a
-- grille_carrefour.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts carrefour > assets-src/cartes/carrefour/grille_carrefour.json"
-- a refaire si CarrefourInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "carrefour", TW = 18, TH = 12, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end, Tl.Concrete)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for x = 3, 8 do R:set(x, 3, Tl.Shelf); R:set(x, 5, Tl.Shelf) end
for x = 10, 13 do R:set(x, 3, Tl.Shelf); R:set(x, 5, Tl.Shelf) end
for x = 3, 5 do R:set(x, TH - 3, Tl.BarCounter) end
R:set(TW - 4, 1, Tl.GardenRack); R:set(TW - 3, 1, Tl.GardenRack)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  garden = { (TW - 3) * T, 1.5 * T },
  checkout = { 4.5 * T, (TH - 3 + 0.5) * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("2a2a33")
local LINE = C("262630")
local P = {
  capDk = C("8a8c92"), cap = C("9a9ca2"), capLt = C("acaeb4"), miter = C("8e9096"),
  wDeep = C("cfd1d2"), wDk = C("dcdedd"), wBase = C("e9eae8"), wLt = C("f4f5f2"),
  band = C("2f5aa8"), bandLt = C("4a74c0"), bandDk = C("22468a"), bandRed = C("d0463c"),
  plinthe = C("7d8088"), plintheDk = C("5f626a"), plintheLt = C("9a9da4"),
  lBase = C("d8dad8"), lDk = C("c8cac9"), rBase = C("e2e4e2"), rDk = C("d2d4d2"),
  bBase = C("d0d2d0"), bSeam = C("b6b8b8"), bLt = C("dfe1df"),
  -- carrelage de magasin
  tBase = C("e2e0d8"), tAlt = C("dcdad1"), tJ = C("bebcb4"), tSpeck = C("cfccc3"), tLt = C("eceae3"),
}

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y == 3 then return P.wDeep end
    if y >= 28 then return (y == 28) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe) end
    if y == 18 then return P.bandLt end
    if y >= 19 and y <= 23 then return P.band end
    if y == 24 then return P.bandDk end
    if y == 25 then return P.bandRed end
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
    if d >= T - 9 and d <= T - 5 then return P.band end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ sol : grands carreaux
R:paintFloor(function(x, y)
  local fx, fy = x - R.FX0, y - R.FY0
  local u, v = fx % 32, fy % 32
  if u == 31 or v == 31 then return P.tJ end
  if u == 0 or v == 0 then return P.tLt end
  local col = ((fx // 32 + fy // 32) % 2 == 0) and P.tBase or P.tAlt
  if hash(x, y, 7101) < 0.04 then col = P.tSpeck end
  return col
end)

-- ------------------------------------------------------------------ texte 3x5 sur le decor
local function text(x0, y0, str, col, sh)
  if sh then R:text(x0 + 1, y0 + 1, str, sh) end
  return R:text(x0, y0, str, col)
end

-- ------------------------------------------------------------------ mur du fond : enseigne, affiches
R.cur = "wall_decor"
do
  -- nom du magasin, en grandes lettres (3x5 doublees) sur un panneau blanc
  local str = "CARREFOUR"
  local wtxt = R.textWidth(str) * 2
  local x0 = 96 + (192 - wtxt) // 2
  R:drect(x0 - 5, 4, x0 + wtxt + 4, 17, LINE)
  R:drect(x0 - 4, 5, x0 + wtxt + 3, 16, C("f8f8f4"))
  R:drect(x0 - 4, 16, x0 + wtxt + 3, 16, C("d6d6d2"))
  local x = x0
  for k = 1, #str do
    local gph = I.GLYPH[str:sub(k, k)]
    for j = 1, 5 do for i = 1, #gph[j] do
      if gph[j]:sub(i, i) == "#" then
        local col = (k <= 4) and P.band or P.bandRed
        R:drect(x + (i - 1) * 2, 6 + (j - 1) * 2, x + (i - 1) * 2 + 1, 6 + (j - 1) * 2 + 1, col)
      end
    end end
    x = x + (#gph[1] + 1) * 2
  end
  -- affiches PROMO
  for _, a in ipairs({ { 34, C("f6d34a") }, { 330, C("f6d34a") } }) do
    local ax = a[1]
    R:drect(ax - 1, 5, ax + 26, 17, LINE); R:drect(ax, 6, ax + 25, 16, a[2])
    text(ax + 3, 8, "PROMO", P.bandRed)
    R:drect(ax, 16, ax + 25, 16, C("d9b23a"))
  end
  -- enseigne JARDIN au-dessus du rayon jardinerie
  R:drect(453, 3, 508, 13, LINE); R:drect(454, 4, 507, 12, C("4a9a4a")); R:drect(454, 4, 507, 4, C("6aba5a"))
  text(463, 6, "JARDIN", C("f4f5f2"), C("2f6a2f"))
  -- horloge
  R:drect(395, 4, 405, 14, LINE); R:drect(396, 5, 404, 13, C("f8f8f4")); R:dput(400, 6, LINE); R:dput(400, 7, LINE); R:dput(400, 8, LINE); R:dput(401, 9, LINE); R:dput(402, 9, LINE)
end

-- ------------------------------------------------------------------ gondoles (rangees 3 et 5)
R.cur = "shelves"
local PROD = {
  { C("d0463c"), C("a8352e"), C("f08070") },   -- rouge
  { C("3a6aa8"), C("2a4f80"), C("6a9ad8") },   -- bleu
  { C("f6d34a"), C("c9a52a"), C("fbe88a") },   -- jaune
  { C("4a9a4a"), C("357035"), C("7aca6a") },   -- vert
  { C("f2efe6"), C("c9c5b8"), C("ffffff") },   -- blanc
  { C("e8843a"), C("b8622a"), C("f8b070") },   -- orange
  { C("8a5aa8"), C("6a4280"), C("b08ad0") },   -- violet
}
local SH = { C("5f626a"), C("7d8088"), C("9a9da4"), C("c2c5ca") }
local function gondola(tx0, tx1, ty, seed)
  local x0, x1 = tx0 * T + 1, (tx1 + 1) * T - 2
  local yTop, yFace, yBot = ty * T - 6, ty * T + 4, ty * T + 29
  -- dessus de la gondole (chapeau gris) et face
  R:drect(x0 - 1, yTop - 1, x1 + 1, yBot + 1, LINE)
  R:drect(x0, yTop, x1, yFace - 1, SH[3]); R:drect(x0, yTop, x1, yTop, SH[4]); R:drect(x0, yFace - 1, x1, yFace - 1, SH[2])
  R:drect(x0, yFace, x1, yBot, SH[1])
  -- trois etageres de produits
  for s = 0, 2 do
    local sy0 = yFace + 1 + s * 8
    local sy1 = sy0 + 5
    local x = x0 + 2
    local k = 0
    while x < x1 - 3 do
      k = k + 1
      local p = PROD[1 + math.floor(hash(x, sy0 + s, seed) * #PROD)]
      local w = 3 + math.floor(hash(k, s, seed + 1) * 3)
      local h = 3 + math.floor(hash(k, s, seed + 2) * 3)
      if x + w > x1 - 2 then w = x1 - 2 - x end
      for yy = sy1 - h + 1, sy1 do for xx = x, x + w - 1 do
        local c = p[1]
        if xx == x then c = p[3] elseif xx == x + w - 1 then c = p[2] end
        if yy == sy1 - h + 1 then c = p[3] end
        R:dput(xx, yy, c)
      end end
      x = x + w + ((hash(k, s, seed + 3) < 0.15) and 2 or 0)
    end
    -- tablette et etiquettes de prix
    R:drect(x0 + 1, sy1 + 1, x1 - 1, sy1 + 1, SH[4])
    R:drect(x0 + 1, sy1 + 2, x1 - 1, sy1 + 2, SH[2])
    for xx = x0 + 6, x1 - 6, 14 do R:drect(xx, sy1 + 1, xx + 3, sy1 + 2, C("f6d34a")) end
  end
  -- ombre portee sous la gondole
  R:shade(R.shadow2, x0 + 2, yBot + 2, x1 + 2, yBot + 3)
  R:shade(R.shadow2, x1 + 2, yTop + 3, x1 + 3, yBot + 3)
end
gondola(3, 8, 3, 7201)
gondola(10, 13, 3, 7202)
gondola(3, 8, 5, 7203)
gondola(10, 13, 5, 7204)
-- panneaux de rayon suspendus (au bout des gondoles, sur le dessus)
R.cur = "shelves"
for _, s in ipairs({ { 3 * T + 4, 3, "EPICERIE" }, { 10 * T + 4, 3, "BOISSONS" }, { 3 * T + 4, 5, "FRAIS" }, { 10 * T + 4, 5, "MAISON" } }) do
  local w = R.textWidth(s[3])
  local x0, y0 = s[1], s[2] * T - 5
  R:drect(x0 - 1, y0 - 1, x0 + w + 2, y0 + 7, LINE)
  R:drect(x0, y0, x0 + w + 1, y0 + 6, P.band)
  text(x0 + 1, y0 + 1, s[3], C("f4f5f2"))
end

-- ------------------------------------------------------------------ caisse sans caissier (cases 3..5, rangee 9)
R.cur = "checkout"
do
  local X0, Y0 = 97, 278
  local cv = px.canvas(94, 50)                -- x 97..190, y 278..327
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function Pp(x, y, c) cv:set(x - X0, y - Y0, c) end
  local CS = { C("4a4f58"), C("6a707a"), C("8d939c"), C("b8bec6") }
  -- meuble de caisse : dessus clair, tapis roulant noir, face grise
  Rc(97, 290, 190, 303, CS[4]); Rc(97, 290, 190, 290, C("dfe3e8"))
  Rc(101, 293, 160, 300, C("2a2a30")); for x = 104, 158, 6 do Rc(x, 293, x, 300, C("3a3a42")) end
  Rc(161, 293, 162, 300, CS[2])
  Rc(97, 304, 190, 326, CS[2]); Rc(97, 304, 97, 326, CS[3]); Rc(190, 304, 190, 326, CS[1])
  Rc(97, 304, 190, 305, CS[1])
  Rc(105, 310, 150, 314, P.band); Rc(105, 315, 150, 315, P.bandRed)
  -- caisse enregistreuse et ecran
  Rc(166, 284, 186, 302, CS[1]); Rc(167, 285, 185, 289, CS[2])
  Rc(169, 279, 183, 285, C("2a2a30")); Rc(170, 280, 182, 284, C("6ad0a0")); Rc(171, 281, 176, 281, C("b8f0d0"))
  for y = 291, 299, 3 do for x = 169, 183, 3 do Pp(x, y, CS[3]) end end
  -- petit panneau CAISSE pose sur le meuble
  Rc(128, 280, 156, 289, C("f4f5f2")); Rc(128, 289, 156, 289, C("c9cbc9"))
  R:piece(cv, X0, Y0, LINE)
  text(130, 282, "CAISSE", P.band)
  R:castShadow(97, 290, 190, 326, 3)
  -- pile de paniers rouges a l'entree du tapis (empiles, anses)
  local BK = { C("8a2a24"), C("b83a32"), C("e05a4a") }
  for k = 0, 2 do
    local by = 276 - k * 3
    R:drect(102, by, 124, by + 10, LINE)
    R:drect(103, by + 1, 123, by + 9, BK[2]); R:drect(103, by + 1, 123, by + 1, BK[3])
    for x = 105, 121, 3 do R:drect(x, by + 3, x, by + 8, BK[1]) end
  end
  R:drect(108, 266, 118, 267, C("2a2a30"))
end

-- ------------------------------------------------------------------ rayon jardinerie (cases 14..15, rangee 1)
R.cur = "garden"
do
  local x0, x1 = 449, 510
  local WD = { C("4e3a26"), C("6a5034"), C("8a6a44"), C("a8885a") }
  -- etagere en bois a deux niveaux, contre le mur du fond
  R:drect(x0 - 1, 15, x1 + 1, 62, LINE)
  R:drect(x0, 16, x0 + 2, 61, WD[3]); R:drect(x1 - 2, 16, x1, 61, WD[2])
  R:drect(x0 + 3, 16, x1 - 3, 61, C("c8c9c4"))                             -- fond (mur dans l'ombre)
  for _, sy in ipairs({ 33, 50 }) do
    R:drect(x0, sy, x1, sy + 2, WD[4]); R:drect(x0, sy + 2, x1, sy + 2, WD[1])
  end
  R:drect(x0, 59, x1, 61, WD[2])
  -- etage haut : sachets de graines colores
  for k = 0, 9 do
    local sx = x0 + 5 + k * 5
    local p = PROD[1 + (k * 3) % #PROD]
    R:drect(sx, 24, sx + 3, 32, p[1]); R:drect(sx, 24, sx + 3, 25, C("f4f5f2")); R:dput(sx + 1, 28, p[3])
  end
  -- etage bas : pots de fleurs et d'aromatiques (la place du milieu reste libre
  -- pour le plant de tomate pose par le moteur)
  local function pot(cx, by, leaf, flower)
    R:drect(cx - 4, by - 6, cx + 4, by, LINE)
    R:drect(cx - 3, by - 5, cx + 3, by - 1, C("c8703f")); R:drect(cx - 3, by - 5, cx + 3, by - 5, C("e3955f")); R:drect(cx + 2, by - 4, cx + 3, by - 1, C("a8552f"))
    for k = 0, 7 do
      local lx = cx - 4 + math.floor(hash(cx, k, 7301) * 9)
      local ly = by - 7 - math.floor(hash(k, cx, 7302) * 7)
      R:dput(lx, ly, leaf[1]); R:dput(lx + 1, ly, leaf[2]); R:dput(lx, ly + 1, leaf[2])
    end
    if flower then for k = 0, 2 do R:dput(cx - 2 + k * 2, by - 11 + (k % 2), flower) end end
  end
  local LEAF = { C("5aa040"), C("3f7a2e") }
  pot(x0 + 9, 49, LEAF, C("f28cb1"))
  pot(x0 + 21, 49, LEAF, nil)
  pot(x1 - 20, 49, LEAF, C("f6d34a"))
  pot(x1 - 8, 49, LEAF, nil)
  -- arrosoir vert au pied de l'etagere
  R:stamp(x1 - 18, 51, { "...ooooo.", "o.oGGGGGo", "ooGgGGGGo", ".oGGGGGGo", "..oooooo." }, { o = LINE, G = C("4a9a4a"), g = C("7aca6a") })
  R:castShadow(x0, 40, x1, 61, 2)
end

-- ------------------------------------------------------------------ a plat : marquage d'allee, tache de lumiere
R.cur = "flat"
do
  -- bande podotactile jaune devant l'entree
  for x = 9 * T + 2, 10 * T - 3 do for y = 10 * T + 18, 10 * T + 22 do R:dput(x, y, ((x + y) % 3 == 0) and C("d9b23a") or C("f0cf4a")) end end
end

-- ------------------------------------------------------------------ ombres des murs, porte (vitree, automatique)
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.plintheLt, postDk = P.plintheDk,
  dark = C("5f7a8a"), dark2 = C("4f6878"),
  outside = function(x, y, k)                 -- parking gris mouille, sous la pluie
    if k == 0 then return C("4f6878") end
    return ((x + y) % 7 == 0) and C("8a8c90") or ((k == 1) and C("6a6d72") or C("75787d"))
  end,
})

R:finish({
  sunK = 1.04,
  furniture = {
    { name = "shelves", kind = Tl.Shelf, over = 14 },
    { name = "checkout", kind = Tl.BarCounter, tol = 8, over = 22 },
    { name = "garden", kind = Tl.GardenRack, tol = 12, overWall = true, over = 31 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  taps = { { "garden", "garden" }, { "checkout", "checkout" } },
  free = { "spawn" },
  zooms = {
    { "jardin", 420, 0, 156, 80 },
    { "caisse", 80, 250, 140, 90 },
    { "rayons", 80, 60, 220, 140 },
    { "enseigne", 80, 0, 230, 40 },
  },
})
end)
