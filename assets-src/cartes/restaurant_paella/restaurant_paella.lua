-- @livrable
-- Restaurant de paella (Port de Soller). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre restaurant_paella
--
-- 512x352 : 16x11 cases de 32. Un restaurant de bord de mer majorquin :
-- sol de tomettes de terre cuite, murs blanchis a la chaux et frise
-- d'azulejos bleus, poutres de bois, ardoise du jour (Tile, point « slate »),
-- tresses d'ail et de piments, etagere d'assiettes peintes. Cuisine ouverte :
-- l'immense poele a paella sur son rechaud (Tile.PaellaPan, cases 11..13 de
-- la rangee 2), vapeur. Tables a nappes a carreaux (Tile.DinerTable) avec
-- assiettes, verres et carafes. La table de la paella de poulet
-- (Tile.PaellaTable, case 8,5) est peinte DRESSEE MAIS VIDE : la paella est
-- le sprite prop_paella (assets-src/objets/paella/), pose par le moteur tant
-- que paella_poulet n'est pas dans le Sac. La Serveuse (sprite du moteur) se
-- tient a cote (case 10,5, laissee degagee).
--
-- Teintes reservees (tests de fumee) : les teintes du sprite de la Serveuse
-- et de son placeholder n'apparaissent nulle part (controle dans R:finish).
--
-- Grille recalculee comme RestaurantPaellaInterior.ts, comparee a
-- grille_restaurant_paella.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts restaurantPaella > assets-src/cartes/restaurant_paella/grille_restaurant_paella.json"
-- a refaire si RestaurantPaellaInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "restaurantPaella", file = "restaurant_paella", TW = 16, TH = 11, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for x = 11, 13 do R:set(x, 2, Tl.PaellaPan) end
for _, c in ipairs({ { 2, 5 }, { 3, 5 }, { 2, 8 }, { 3, 8 }, { 12, 8 }, { 13, 8 } }) do R:set(c[1], c[2], Tl.DinerTable) end
R:set(8, 5, Tl.PaellaTable)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  serveuseSpot = { 10.5 * T, 5.5 * T },
  paellaTable = { 8.5 * T, 5.5 * T },
  pan = { 12.5 * T, 2.5 * T },
  slate = { 3 * T, 0.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("33282a")
local LINE = C("2e2426")
local P = {
  capDk = C("a89e8e"), cap = C("b8ae9e"), capLt = C("c9c0b0"), miter = C("b0a696"),
  wDeep = C("e2ddd2"), wDk = C("ece8de"), wBase = C("f6f3ea"), wLt = C("fdfbf4"),
  azB = C("2f5aa8"), azL = C("6a92d0"), azW = C("eef2f6"),
  beam = C("6a4a30"), beamLt = C("8a6644"), beamDk = C("4a3220"),
  plinthe = C("8a5a3a"), plintheDk = C("6a4228"), plintheLt = C("a8724a"),
  lBase = C("e8e3d8"), lDk = C("d8d3c8"), rBase = C("f0ece2"), rDk = C("e0dcd2"),
  bBase = C("e2ded2"), bSeam = C("c9c4b8"), bLt = C("ece8de"),
  -- tomettes
  tA = C("c0704a"), tB = C("b46644"), tC = C("c87c54"), tJ = C("94563a"), tLt = C("d28a62"),
  -- nappes a carreaux rouge et blanc
  nR = C("b8373a"), nRdk = C("8a2a2e"), nW = C("f6f1e6"), nWdk = C("d8d0c0"),
}

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y <= 5 then return (y == 3) and P.beamDk or P.beam end             -- poutre
    if y >= 28 then return (y == 28) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe) end
    if y >= 19 then
      -- frise d'azulejos : carreaux de 8 a motif en croix bleue
      local u, v = x % 8, (y - 19) % 8
      if y == 19 or y == 27 then return P.azB end
      if u == 0 or v == 7 then return P.azL end
      if (u == 4 and v ~= 0) or (v == 3 and u ~= 0) then return P.azB end
      return P.azW
    end
    return (y == 6) and P.wDk or P.wBase
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.wLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return P.plintheDk end
    if d == T - 2 or d == T - 3 then return P.plinthe end
    if d >= T - 10 and d <= T - 5 then return P.azB end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ sol de tomettes (hexagones simplifies : carreaux de 16 a coins coupes)
R:paintFloor(function(x, y)
  -- tomettes carrees de 16, posees droit (a joints decales, elles faisaient « briques »)
  local fx, fy = x - R.FX0, y - R.FY0
  local u, v = fx % 16, fy % 16
  if u == 15 or v == 15 then return P.tJ end
  local id = hash(fx // 16, fy // 16, 9201)
  local col = (id < 0.3) and P.tB or ((id > 0.82) and P.tC or P.tA)
  if v == 0 or u == 0 then col = P.tLt end
  if u == 14 or v == 14 then col = P.tB end
  return col
end)

-- ------------------------------------------------------------------ mur du fond : ardoise, etagere d'assiettes, tresses
R.cur = "wall_decor"
do
  -- ardoise du jour (point slate : 96,16)
  local x0, x1, y0, y1 = 70, 122, 6, 26
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, P.beamLt)
  R:drect(x0 + 2, y0 + 2, x1 - 2, y1 - 2, C("2e3632"))
  R:text(x0 + 5, y0 + 4, "PAELLA", C("eceae0"))
  R:text(x0 + 5, y0 + 11, "DEL DIA", C("f6d34a"))
  R:drect(x0 + 5, y0 + 17, x0 + 30, y0 + 17, C("9a9a92"))
  -- etagere d'assiettes peintes
  R:drect(148, 18, 212, 19, P.beamLt); R:drect(148, 20, 212, 20, P.beamDk)
  for k = 0, 4 do
    local cx = 154 + k * 13
    for y = 8, 17 do for x = cx - 5, cx + 5 do
      local d = math.sqrt((x + 0.5 - cx - 0.5) ^ 2 + ((y + 0.5 - 12.5) * 1.1) ^ 2)
      if d <= 5 then R:dput(x, y, (d > 4) and P.azB or ((d < 2) and C("f6d34a") or P.azW)) end
    end end
  end
  -- tresses d'ail et de piments suspendues a la poutre
  for _, tx in ipairs({ 236, 470 }) do
    for k = 0, 5 do
      local c = (tx == 236) and ((k % 2 == 0) and C("f2ecd8") or C("ddd4bc")) or ((k % 2 == 0) and C("c9302a") or C("a82622"))
      R:drect(tx - 2, 6 + k * 3, tx + 2, 8 + k * 3, c)
      R:dput(tx, 6 + k * 3, LINE)
    end
    R:drect(tx, 3, tx, 5, C("8a7a5a"))
  end
  -- fenetre sur la mer, a droite de la cuisine
  local fx0, fx1 = 450, 492
  R:drect(fx0 - 1, 7, fx1 + 1, 25, LINE); R:drect(fx0, 8, fx1, 24, C("f6f3ea"))
  R:drect(fx0 + 2, 10, fx1 - 2, 22, C("a8d6f2")); R:drect(fx0 + 2, 17, fx1 - 2, 22, C("3f8ec4"))
  R:drect((fx0 + fx1) // 2, 9, (fx0 + fx1) // 2, 23, C("d6d0c2"))
  R:shade(R.wallShadow, fx1 + 2, 9, fx1 + 3, 25)
end

-- ------------------------------------------------------------------ cuisine ouverte : l'immense poele (cases 11..13, rangee 2)
R.cur = "pan"
do
  local cx, cy = 400, 74
  local rx, ry = 44, 17
  -- rechaud en fonte (pieds) sous la poele
  for _, lx in ipairs({ cx - 34, cx - 10, cx + 12, cx + 32 }) do R:drect(lx, cy + 10, lx + 3, cy + 22, C("3a3638")); R:drect(lx, cy + 10, lx, cy + 22, C("5a5658")) end
  R:drect(cx - 36, cy + 20, cx + 36, cy + 22, C("3a3638"))
  -- flammes bleues sous la poele
  for x = cx - 30, cx + 30, 6 do R:dput(x, cy + 17, C("4a8ad8")); R:dput(x + 1, cy + 16, C("8ac0f0")) end
  -- poele : bord d'acier, riz au safran, garniture
  for y = cy - ry - 2, cy + ry + 3 do for x = cx - rx - 8, cx + rx + 8 do
    local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
    local d = dx * dx + dy * dy
    local dxi, dyi = (x + 0.5 - cx) / (rx - 4), (y + 0.5 - cy - 1) / (ry - 3)
    local di = dxi * dxi + dyi * dyi
    if d <= 1 then
      local c
      if di <= 1 then
        c = (hash(x, y, 9301) < 0.15) and C("d9a020") or C("ecb83a")
        if dy < -0.3 and di > 0.6 then c = C("c08a1c") end
        local h = hash(x // 3, y // 3, 9302)
        if h < 0.05 then c = C("a83228") elseif h < 0.09 then c = C("5a9a3a") elseif h < 0.12 then c = C("c8803a") elseif h < 0.135 then c = C("f2e0a0") end
      else
        c = (dx < 0) and C("8a8e96") or C("5a5e66")
        if dy > 0.5 then c = C("4a4e56") end
      end
      R:dput(x, y, c)
    elseif d <= 1.12 then R:dput(x, y, LINE) end
  end end
  -- anses
  for _, s in ipairs({ -1, 1 }) do
    local hx = cx + s * (rx + 5)
    for y = cy - 4, cy + 4 do for x = hx - 4, hx + 4 do
      local dd = math.sqrt((x + 0.5 - hx) ^ 2 + (y + 0.5 - cy) ^ 2)
      if dd > 2.4 and dd <= 4.4 then R:dput(x, y, (dd > 3.6) and LINE or C("6a6e76")) end
    end end
  end
  -- citrons sur le bord
  for _, l in ipairs({ { cx - 20, cy + 8 }, { cx + 16, cy - 8 } }) do R:drect(l[1], l[2], l[1] + 4, l[2] + 2, C("f6e04a")); R:dput(l[1], l[2], C("fff4a0")) end
  -- vapeur (sans contour)
  for k = 0, 5 do
    local sx = cx - 22 + k * 9
    for j = 0, 3 do R:drect(sx + (j % 2), cy - ry - 6 - j * 4, sx + 1 + (j % 2), cy - ry - 5 - j * 4, (j % 2 == 0) and C("f2f2ee") or C("e2e2de")) end
  end
  R:castShadow(cx - 40, cy + 8, cx + 40, cy + 22, 2)
end

-- ------------------------------------------------------------------ tables a nappes a carreaux
local function chair(x0, y0)
  -- dossier de chaise paillee derriere la table
  R:drect(x0 - 1, y0 - 1, x0 + 10, y0 + 9, LINE)
  R:drect(x0, y0, x0 + 9, y0 + 8, P.beamLt); R:drect(x0 + 2, y0 + 2, x0 + 7, y0 + 6, C("d8b878"))
  for x = x0 + 2, x0 + 7, 2 do R:drect(x, y0 + 2, x, y0 + 6, C("b8984a")) end
end
local function table(tx0, tx1, ty, name, dressed)
  R.cur = name
  local x0, x1 = tx0 * T + 3, (tx1 + 1) * T - 4
  local yTop, yHem, yBot = ty * T - 2, ty * T + 16, ty * T + 29
  for cx = x0 + 6, x1 - 14, 22 do chair(cx, yTop - 8) end
  R:drect(x0 - 1, yTop - 1, x1 + 1, yBot + 1, LINE)
  -- dessus de la nappe a carreaux de 4
  for y = yTop, yHem - 1 do for x = x0, x1 do
    local cr, cc = ((x - x0) // 4) % 2 == 0, ((y - yTop) // 4) % 2 == 0
    local c = (cr and cc) and P.nRdk or ((cr or cc) and P.nR or P.nW)
    if y == yTop then c = (c == P.nW) and C("fffcf4") or c end
    R:dput(x, y, c)
  end end
  -- retombee de la nappe (plus sombre), pieds
  for y = yHem, yBot do for x = x0, x1 do
    local cr = ((x - x0) // 4) % 2 == 0
    local c = cr and P.nRdk or P.nWdk
    if y >= yBot - 2 then c = (y == yBot) and C("6a5a4a") or c end
    R:dput(x, y, c)
  end end
  for x = x0, x1, 2 do R:dput(x, yBot - 1, P.nRdk) end
  if dressed ~= false then
    -- assiettes, couverts, verres, carafe
    for px0 = x0 + 6, x1 - 12, 24 do
      for y = yTop + 3, yTop + 10 do for x = px0, px0 + 10 do
        local d = ((x + 0.5 - px0 - 5.5) / 5.5) ^ 2 + ((y + 0.5 - yTop - 6.5) / 4) ^ 2
        if d <= 1 then R:dput(x, y, (d > 0.7) and C("c9c4b8") or C("fbfaf4")) end
      end end
      R:drect(px0 - 2, yTop + 4, px0 - 2, yTop + 10, C("a8aaae")); R:drect(px0 + 13, yTop + 4, px0 + 13, yTop + 10, C("a8aaae"))
    end
    R:drect(x1 - 8, yTop - 4, x1 - 4, yTop + 6, C("cfe6ee")); R:drect(x1 - 7, yTop + 1, x1 - 5, yTop + 6, C("d84a3a"))
  end
  R:castShadow(x0, yHem, x1, yBot + 1, 3)
end
table(2, 3, 5, "tables")
table(2, 3, 8, "tables")
table(12, 13, 8, "tables")
-- la table de la paella : dressee, avec la place du plat vide au centre
do
  R.cur = "paella_table"
  local x0, x1 = 8 * T + 2, 9 * T - 3
  local yTop, yHem, yBot = 5 * T - 2, 5 * T + 16, 5 * T + 29
  chair(x0 + 9, yTop - 8)
  R:drect(x0 - 1, yTop - 1, x1 + 1, yBot + 1, LINE)
  for y = yTop, yHem - 1 do for x = x0, x1 do
    local cr, cc = ((x - x0) // 4) % 2 == 0, ((y - yTop) // 4) % 2 == 0
    R:dput(x, y, (cr and cc) and P.nRdk or ((cr or cc) and P.nR or P.nW))
  end end
  for y = yHem, yBot do for x = x0, x1 do
    local c = (((x - x0) // 4) % 2 == 0) and P.nRdk or P.nWdk
    if y >= yBot - 2 then c = (y == yBot) and C("6a5a4a") or c end
    R:dput(x, y, c)
  end end
  -- dessous-de-plat de liege au centre (la poele du moteur s'y pose)
  for y = yTop + 4, yTop + 13 do for x = x0 + 5, x1 - 5 do
    local d = ((x + 0.5 - 272) / 10) ^ 2 + ((y + 0.5 - (yTop + 9)) / 5) ^ 2
    if d <= 1 then R:dput(x, y, (d > 0.7) and C("8a6a44") or C("b8945a")) end
  end end
  R:castShadow(x0, yHem, x1, yBot + 1, 3)
end

-- ------------------------------------------------------------------ a plat : paillasson, carreau casse
R.cur = "flat"
do
  local x0, x1, y0, y1 = 8 * T + 3, 9 * T - 4, 9 * T + 18, 9 * T + 28
  for y = y0, y1 do for x = x0, x1 do
    local c = C("3f6a4a")
    if y == y0 or y == y1 or x == x0 or x == x1 then c = C("2a4a34") elseif (x + y) % 3 == 0 then c = C("4e7a5a") end
    R:dput(x, y, c)
  end end
end

-- ------------------------------------------------------------------ ombres des murs, porte (verte, sur la plage)
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.plintheLt, postDk = P.plintheDk,
  dark = C("3a2a24"), dark2 = C("2a1e1a"),
  outside = function(x, y, k)                 -- sable de la plage au soleil
    if k == 0 then return C("3a2a24") end
    return ((x * 3 + y) % 11 == 0) and C("d8c07a") or ((k == 1) and C("ecd696") or C("f2dea2"))
  end,
})

R:finish({
  sunK = 1.06,
  furniture = {
    { name = "pan", kind = Tl.PaellaPan, tol = 14, over = 26, overWall = true },     -- la vapeur monte sur la rangee 1
    { name = "tables", kind = Tl.DinerTable, over = 14 },
    { name = "paella_table", kind = Tl.PaellaTable, tol = 10, over = 14 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  taps = { { "paellaTable", "paella_table" } },
  free = { "spawn", "serveuseSpot" },
  forbid = {
    d9d4c8 = "Serveuse (base)", c8433a = "Serveuse (jupe)", dc9c74 = "Serveuse (peau)", ["61392a"] = "Serveuse (cheveux)",
    fbfaf5 = "Serveuse (tablier)", ["3a2a1a"] = "placeholder de la Serveuse (yeux)",
    c8a878 = "placeholder Tile.Floor", e8e4da = "placeholder Tile.WallWhite", c9a06a = "placeholder Tile.DinerTable",
    e8d8a8 = "placeholder Tile.PaellaTable", ["6a6a6a"] = "placeholder Tile.PaellaPan",
  },
  zooms = {
    { "cuisine", 330, 20, 150, 90 },
    { "table_paella", 220, 120, 100, 80 },
    { "ardoise", 40, 0, 220, 40 },
    { "tables", 40, 130, 140, 160 },
  },
})
end)
