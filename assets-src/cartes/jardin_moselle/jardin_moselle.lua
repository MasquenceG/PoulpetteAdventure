-- @livrable
-- Jardin de la maison de chatChoux et Choupisson (Est de la Moselle
-- frontaliere). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre jardin_moselle
--
-- 1024x768 : 32x24 cases de 32. « Une maison, un jardin, un pommier, un
-- trampoline ! » : un jardin ou l'on vit (brief de decor n°2 du
-- narrative-designer, §2 : J01..J30, trois oeufs). Soleil dore de 17 h en
-- haut a gauche, ombres en bas a droite. Ce que la grille rend solide est
-- peint sur ses cases exactes :
--   * haie de bordure (pourtour) et facade arriere de la maison (colonne 0,
--     cases 6..18), porte-fenetre ouverte sur la sortie (0, 12) ;
--   * cuisine d'exterieur (3..6, 8), table (6..7, 11), quatre chaises
--     (6..7, 10 et 12) sur la terrasse de travertin (2..11, 7..16) ;
--   * pommier (25, 6) et son grand houppier, balancoire, cerf-volant ;
--   * trampoline (22..23, 15..16) ;
--   * potager : cloture (16..22, 5..11) ouverte a l'ouest (16, 8) et au sud
--     (19, 11), quatre carres (tomates, salades, carottes, haricots), allees
--     de terre en croix ; brouette (15, 10), arrosoir (21, 12).
-- Restent degages : l'arrivee (1, 12) et ses voisines (paillasson a plat).
-- Teintes : #d63a2e, #a6e06a, #f08a3c et #b9d65a (tomates, salades,
-- carottes, haricots) sont comptees a l'ecran par smoke_moselle.mjs :
-- presentes ici, sur leur seule culture (controle au build) ; #f08a3c reste
-- bannie de toutes les autres cartes (Bebe-Poulpette).
--
-- Grille recalculee comme JardinMoselleInterior (MoselleInterieurs.ts),
-- comparee a grille_jardin_moselle.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts jardinMoselle > assets-src/cartes/jardin_moselle/grille_jardin_moselle.json"
-- a refaire si MoselleInterieurs.ts change), puis controle au pixel.
--
-- Avant-plan 2.5D (cartes/avant.lua) : map_jardinMoselle_avant.png + .json
-- (houppier du pommier et haut du trampoline au-dessus de yb - 32 ; nom =
-- id de carte du jeu), copies a la main dans public/assets/.

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local H = dofile(DIR .. "/../maison_moselle.lua")(px, I)
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex
local P, LINE = H.P, H.LINE

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "jardinMoselle", file = "jardin_moselle", TW = 32, TH = 24, dir = DIR })
local TW, TH, T, W, HH = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.Hedge end, Tl.Grass)
R:set(0, 12, Tl.Exit)
local function fill(x0, y0, x1, y1, t) for y = y0, y1 do for x = x0, x1 do R:set(x, y, t) end end end
fill(2, 7, 11, 16, Tl.WarmPavement)
fill(3, 8, 6, 8, Tl.KitchenUnit)
fill(6, 11, 7, 11, Tl.TableWhite)
fill(6, 10, 7, 10, Tl.Chair)
fill(6, 12, 7, 12, Tl.Chair)
R:set(25, 6, Tl.Tree)
fill(22, 15, 23, 16, Tl.Trampoline)
for _, f in ipairs({ { 14, 4 }, { 17, 19 }, { 28, 10 }, { 13, 14 }, { 20, 3 }, { 27, 20 }, { 10, 20 }, { 15, 9 } }) do R:set(f[1], f[2], Tl.Flower) end
-- potager (JardinMoselleInterior.buildPotager)
fill(17, 6, 21, 10, Tl.DirtPath)
for x = 16, 22 do R:set(x, 5, Tl.GardenFence); R:set(x, 11, Tl.GardenFence) end
for y = 5, 11 do R:set(16, y, Tl.GardenFence); R:set(22, y, Tl.GardenFence) end
R:set(16, 8, Tl.DirtPath); R:set(19, 11, Tl.DirtPath)
fill(17, 6, 18, 7, Tl.VegTomato)
fill(20, 6, 21, 7, Tl.VegSalad)
fill(17, 9, 18, 10, Tl.VegCarrot)
fill(20, 9, 21, 10, Tl.VegBeans)
R:set(15, 10, Tl.Wheelbarrow)
R:set(21, 12, Tl.WateringCan)
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({ spawn = c(1, 12), from_salonMoselle = c(1, 12) })

local d = I.pen(R)
-- avant-plan 2.5D (cartes/avant.lua) : le pommier et le trampoline sous AV.obj
local AV = dofile(DIR .. "/../avant.lua").new(px, R.decor)
local function obj(x0, y0, x1, y1, fn, line) local ln = LINE; if line == false then ln = nil end; return I.objAt(R, x0, y0, x1, y1, ln, fn) end
--- Amas de boules (feuillage) pose avec le proprietaire courant (R.cur).
local function blobs(x0, y0, x1, y1, list, ramp, line, out, tex)
  local cv = px.canvas(x1 - x0 + 1, y1 - y0 + 1)
  local rel = {}
  for k, b in ipairs(list) do rel[k] = { b[1] - x0, b[2] - y0, b[3] } end
  px.blobs(cv, 0, 0, rel, { ramp = ramp, line = line, outline = out, tex = tex })
  R:piece(cv, x0, y0, nil)
  return cv
end

-- ------------------------------------------------------------------ palette
local GR = { C("3a6e3e"), C("4a8646"), C("5c9c4e"), C("72b156"), C("94c662") }     -- herbe : ombre bleutee -> crete doree
local GR_DRY = C("a6c46c")
local HEDGE = { C("1f4428"), C("2b5a31"), C("3a733b"), C("52914a"), C("74b05c") }
local TRAV = { C("bba27e"), C("d3bc98"), C("e3d0ae"), C("efe2c6") }               -- travertin (jamais #dcc8a0)
local TJ = C("a69878")                                                          -- joint de travertin
local EARTH = { C("8e6c46"), C("ab8a60"), C("c4a47a"), C("d6bb94") }              -- terre battue (jamais #c9a878)
local SOIL = { C("3e2a1e"), C("543a2a"), C("684a34") }                          -- terre des carres (jamais #5b3d27)
local BLEACH = { C("8f8576"), C("b0a690"), C("cfc6b0"), C("e8e1cf") }              -- bois blanchi (jamais #f5f0dc)
local BRICK = { C("9a5a4e"), C("c07a68"), C("d89a84"), C("ecbaa2") }              -- brique rose du four
local OAK = { C("8a5d33"), C("a87745"), C("c08d52"), C("d6a466") }
local IRON = { C("2e3a36"), C("44524c"), C("5e6e66") }
local TOMATO, SALAD, CARROT, BEAN = C("d63a2e"), C("a6e06a"), C("f08a3c"), C("b9d65a")   -- comptees par les tests
local LEAF = { C("2a5a2a"), C("3a7a36"), C("58a048"), C("86c464") }
local FLOWERS = {
  lavender = { C("7a62b0"), C("9a84d0") }, daisy = { C("f6f2e6"), C("f2c84a") }, poppy = { C("d8402e"), C("2a1c24") },
  cornflower = { C("4a6ad0"), C("7a9ae8") }, buttercup = { C("f2cc3a"), C("fbe68a") },
}

-- ================================================================== SOL
-- herbe : grandes plages a bords nets (bruit lent), cretes dorees, touffes
local function grass(x, y)
  local v = vnoise(x, y, 150, 9101)
  local cc = (v < 0.26) and GR[2] or ((v < 0.66) and GR[3] or GR[4])
  if cc == GR[4] and vnoise(x, y + 500, 70, 9103) > 0.74 then cc = GR[5] end
  -- touffes en « v » de 3 px, clairsemees
  local gx, gy = x // 9, y // 9
  local tx, ty = gx * 9 + math.floor(hash(gx, gy, 9104) * 6), gy * 9 + math.floor(hash(gx, gy, 9105) * 6)
  if hash(gx, gy, 9106) < 0.42 then
    local dx, dy = x - tx, y - ty
    if (dy == 0 and (dx == 0 or dx == 2)) or (dy == 1 and dx == 1) then cc = (cc == GR[2]) and GR[1] or GR[2] end
    if dy == -1 and dx == 1 and hash(gx, gy, 9107) < 0.4 then cc = GR[5] end
  end
  return cc
end
R:paintFloor(grass)

-- J04 terrasse de travertin en opus incertum : dalles irregulieres (Voronoi
-- de points sur une grille de 11 px), joints d'herbe et de mousse, bordure claire
do
  local x0, y0, x1, y1 = 64, 224, 383, 543
  local CELL = 15
  local function site(i, j)
    return i * CELL + 2 + hash(i, j, 9111) * (CELL - 4), j * CELL + 2 + hash(i, j, 9112) * (CELL - 4)
  end
  for y = y0, y1 do
    for x = x0, x1 do
      local u, v = x - x0, y - y0
      local ci, cj = u // CELL, v // CELL
      local b1, b2, id = 1e9, 1e9, 0
      for j = cj - 1, cj + 1 do
        for i = ci - 1, ci + 1 do
          local sx, sy = site(i, j)
          local dd = (u - sx) ^ 2 + (v - sy) ^ 2
          if dd < b1 then b2 = b1; b1 = dd; id = i * 977 + j * 131 elseif dd < b2 then b2 = dd end
        end
      end
      local cc
      if math.sqrt(b2) - math.sqrt(b1) < 1.1 then
        cc = (hash(x // 5, y // 5, 9113) < 0.12) and GR[3] or TJ
      else
        local r = hash(id, 1, 9114)
        cc = (r < 0.25) and TRAV[2] or ((r < 0.8) and TRAV[3] or TRAV[4])
        if hash(x, y, 9115) < 0.018 then cc = TRAV[2] end
        if hash(x, y, 9116) < 0.012 then cc = TRAV[1] end
      end
      -- bordure plus claire (4 px), lisiere d'herbe
      local e = math.min(u, v, x1 - x, y1 - y)
      if e <= 3 then cc = (e == 0) and TRAV[1] or ((e == 1) and TRAV[4] or ((cc == TJ) and TJ or TRAV[4])) end
      R:S(x, y, cc)
    end
  end
end

-- J18 allees de terre battue en croix dans le potager, et ses deux entrees
local function earth(x, y)
  local cc = EARTH[3]
  local r = hash(x, y, 9121)
  if r < 0.08 then cc = EARTH[2] elseif r < 0.12 then cc = EARTH[4] elseif r < 0.13 then cc = EARTH[1] end
  if vnoise(x, y, 14, 9122) > 0.7 then cc = (cc == EARTH[3]) and EARTH[4] or cc end
  return cc
end
local function earthRect(x0, y0, x1, y1)
  for y = y0, y1 do for x = x0, x1 do
    local cc = earth(x, y)
    -- bord herbu irregulier
    local e = math.min(x - x0, y - y0, x1 - x, y1 - y)
    if e == 0 and hash(x, y, 9123) < 0.5 then cc = GR[3] end
    R:S(x, y, cc)
  end end
end
earthRect(544, 256, 703, 287)          -- rangee 8 (17..21)
earthRect(608, 192, 639, 351)          -- colonne 19 (6..10)
earthRect(512, 256, 543, 287)          -- entree ouest (16, 8)
earthRect(608, 352, 639, 383)          -- entree sud (19, 11)
-- sentier de pas japonais de la terrasse a l'entree ouest du potager (a plat)
for k, p in ipairs({ { 400, 268 }, { 428, 262 }, { 456, 270 }, { 484, 264 } }) do
  for y = p[2] - 4, p[2] + 4 do for x = p[1] - 7, p[1] + 7 do
    local dx, dy = (x - p[1]) / 7, (y - p[2]) / 4.5
    if dx * dx + dy * dy <= 1 then R:S(x, y, (dy < -0.3 and dx < 0.2) and TRAV[4] or TRAV[2]) end
  end end
end

-- J26 pelouse pietinee autour du trampoline (anneau plus clair et plus sec)
for y = 470, 600 do for x = 690, 800 do
  local dx, dy = (x - 736) / 62, (y - 520) / 52
  local r = dx * dx + dy * dy
  if r < 1 and R.tiles[(y // T) * TW + (x // T)] == Tl.Grass then
    local cur = R.sol[y * W + x]
    if hash(x, y, 9131) < 0.55 + (1 - r) * 0.4 then R:S(x, y, (cur == GR[2]) and GR[3] or GR_DRY) end
  end
end end

-- lumiere chaude du salon qui sort par la porte-fenetre (sur l'herbe et la terrasse)
do
  local m = R:tintMask(function(p, cc) return I.mix(p, cc, "f6c870", 0.16) end)
  R:ellipseMask(m, 40, 400, 46, 30)
end
-- J29 rayons de lumiere obliques sur la pelouse centrale (bandes claires douces)
for y = 260, 700 do for x = 192, 800 do
  if ((x - y * 0.7) % 150) < 12 and R.tiles[(y // T) * TW + (x // T)] == Tl.Grass then R.sun[y * W + x] = true end
end end

-- ================================================================== BORDURE : haie fleurie et facade de la maison
-- feuillage en grappes (Voronoi de petites boules eclairees en haut a gauche)
local function foliage(x, y, ramp, seed, cell)
  cell = cell or 6
  local ci, cj = x // cell, y // cell
  local best, bx, by = 1e9, 0, 0
  for j = cj - 1, cj + 1 do for i = ci - 1, ci + 1 do
    local sx, sy = i * cell + hash(i, j, seed) * cell, j * cell + hash(i, j, seed + 1) * cell
    local dd = (x - sx) ^ 2 + (y - sy) ^ 2
    if dd < best then best, bx, by = dd, sx, sy end
  end end
  local dx, dy = x - bx, y - by
  local lit = -(dx * 0.6 + dy * 0.8)
  if best > (cell * 0.62) ^ 2 then return ramp[2] end                -- creux entre les grappes
  if lit > 1.6 then return ramp[5] elseif lit > 0.2 then return ramp[4] elseif lit > -1.6 then return ramp[3] end
  return ramp[2]
end
local FL = { C("f4f1e6"), C("e88a9a"), C("f2d27a"), C("7a8ad8"), C("c43a2e") }     -- aubepine, rosier, chevrefeuille, clematite, baies
local function hedgeAt(x, y, side)
  local cc = foliage(x, y, HEDGE, 9201, 9)
  -- profondeur : la face tournee vers le jardin plus sombre (bord interieur)
  local inner = (side == "top") and (31 - y) or ((side == "bottom") and (y - (HH - 32)) or ((side == "left") and (31 - x) or (x - (W - 32))))
  if inner <= 1 then cc = HEDGE[1] elseif inner <= 4 and cc ~= HEDGE[5] then cc = (cc == HEDGE[4]) and HEDGE[3] or HEDGE[2] end
  local outer = 31 - inner
  if outer <= 1 then cc = HEDGE[2] end
  -- fleurs : petites taches de 2 px par grappe, clairsemees
  local gi, gj = x // 7, y // 7
  if hash(gi, gj, 9202) < 0.22 and inner > 4 then
    local fx, fy = gi * 7 + 2 + math.floor(hash(gi, gj, 9203) * 3), gj * 7 + 2 + math.floor(hash(gi, gj, 9204) * 3)
    if (x == fx or x == fx + 1) and y == fy then
      local k = 1 + math.floor(hash(gi, gj, 9205) * #FL)
      if side == "right" and k == 3 then k = 2 end
      cc = FL[k]
    end
  end
  return cc
end
for y = 0, HH - 1 do
  for x = 0, W - 1 do
    local g = R.reg[y * W + x]
    if g ~= "floor" then R:S(x, y, hedgeAt(x, y, g)) end
  end
end
-- ombre de la haie sur l'herbe (nord et ouest), et de la maison a l'est de sa facade
R:shade(R.shadow2, 32, 32, 991, 34); R:shade(R.shadow, 32, 35, 991, 37)
R:shade(R.shadow2, 32, 32, 34, 735); R:shade(R.shadow, 35, 32, 36, 735)
R:shade(R.shadow2, 32, 192, 41, 607); R:shade(R.shadow, 42, 196, 45, 607)

-- J01 tournesols dans la haie nord (tetes de 10 px), roses tremieres a l'est
local function sunflower(cx, cy)
  for a = 0, 11 do
    local t = a / 12 * 2 * math.pi
    for rr = 3, 5 do R:S(math.floor(cx + math.cos(t) * rr + 0.5), math.floor(cy + math.sin(t) * rr * 0.9 + 0.5), (rr == 5) and C("e0a020") or C("f6c832")) end
  end
  for y = cy - 2, cy + 2 do for x = cx - 2, cx + 2 do if (x - cx) ^ 2 + (y - cy) ^ 2 <= 5 then R:S(x, y, ((x + y) % 2 == 0) and C("6a3a1a") or C("8a5426")) end end end
  R:S(cx - 1, cy - 1, C("a86a32"))
end
for _, sx in ipairs({ 120, 236, 410, 548, 690, 790 }) do sunflower(sx, 12 + (sx % 3) * 2) end
for _, sy in ipairs({ 90, 150, 280, 420, 560, 680 }) do
  for k = 0, 4 do
    local fy = sy + k * 5
    local cc = (k % 2 == 0) and C("e46a9a") or C("f29ac0")
    R:S(W - 18, fy, cc); R:S(W - 17, fy, cc); R:S(W - 18, fy + 1, cc); R:S(W - 17, fy + 1, C("f2d27a"))
  end
  for k = 0, 22 do R:S(W - 19, sy - 2 + k, HEDGE[2]) end
end

-- J28 cabanon de jardin integre a la haie nord : bois vert sauge, toit de zinc, outils
do
  local x0, x1 = 866, 957
  for y = 2, 30 do for x = x0, x1 do
    local cc
    if y <= 9 then cc = ((x + y) % 5 == 0) and C("8a989c") or ((y == 2) and C("c4ced0") or C("a8b4b8"))      -- zinc patine
    elseif y == 10 then cc = C("6a7678")
    else cc = (((x - x0) % 6) == 0) and P.sage[1] or (((x - x0) % 6 == 1) and P.sage[3] or P.sage[2]) end
    if x == x0 or x == x1 then cc = LINE end
    R:S(x, y, cc)
  end end
  for x = x0, x1 do R:S(x, 31, LINE); R:S(x, 1, LINE) end
  -- outils suspendus : rateau et beche
  for y = 13, 28 do R:S(886, y, OAK[2]); R:S(930, y, OAK[2]) end
  for x = 881, 891 do R:S(x, 28, P.grey[2]) end; for x = 881, 891, 2 do R:S(x, 29, P.grey[2]) end
  for y = 26, 30 do for x = 927, 933 do R:S(x, y, P.grey[3]) end end; R:S(927, 26, P.grey[4])
  -- petite fenetre a croisillon
  for y = 14, 21 do for x = 904, 914 do R:S(x, y, (x == 909 or y == 17) and P.sage[4] or C("d8e4e0")) end end
end

-- J02 facade arriere de la maison (colonne 0, cases 6..18) : creme comme le
-- salon, porte-fenetre ouverte au centre (sortie (0, 12)), fenetres etroites
-- a rideau et geraniums, applique, glycine, descente de gouttiere
do
  local y0, y1 = 192, 607
  for y = y0, y1 do for x = 0, 31 do
    local cc = (x <= 1) and P.paint[1] or ((x >= 29) and P.paint[2] or P.paint[3])
    if (y - y0) % 14 == 0 and x > 1 and x < 29 then cc = P.paint[2] end      -- rangs d'enduit
    if x == 0 then cc = H.OUT end
    if y == y0 or y == y1 then cc = LINE end
    R:S(x, y, cc)
  end end
  -- soubassement de pierre et appui
  for y = y0, y1 do for x = 26, 31 do R:S(x, y, ((y // 6 + x) % 3 == 0) and C("b8a888") or C("cbbd9c")) end; R:S(25, y, C("a8987a")) end
  -- descente de gouttiere
  for y = y0 + 2, y1 - 2 do R:S(5, y, P.grey[3]); R:S(6, y, P.grey[2]) end
  -- fenetres etroites a rideau, pot de geraniums rouge pomme
  for _, wy in ipairs({ 248, 520 }) do
    for y = wy, wy + 36 do for x = 10, 22 do
      local cc = C("b8d0d6")
      if x == 10 or x == 22 or y == wy or y == wy + 36 then cc = LINE
      elseif x == 11 or y == wy + 1 then cc = P.white
      elseif x <= 14 then cc = P.cream[3]
      elseif x == 16 then cc = P.white end
      R:S(x, y, cc)
    end end
    for y = wy + 4, wy + 32 do R:S(14, y, P.cream[2]) end
    -- pot de geraniums sur l'appui (cote jardin)
    for y = wy + 12, wy + 24 do for x = 23, 28 do R:S(x, y, (x == 23) and C("d98a5c") or C("c47a50")) end end
    for k = 0, 9 do R:S(27 + (k % 3), wy + 11 + k * 1, LEAF[3]) end
    for _, f in ipairs({ { 26, 13 }, { 28, 16 }, { 27, 20 }, { 29, 23 } }) do R:S(f[1], wy + f[2], P.apple[3]); R:S(f[1] + 1, wy + f[2], P.apple[4]) end
  end
  -- porte-fenetre ouverte : battants rabattus vers l'interieur, voilage qui
  -- souffle, lueur ambree du salon (pixels d'ouverture marques pour le controle)
  local dy0, dy1 = 386, 413
  for y = dy0 - 6, dy1 + 6 do for x = 0, 31 do
    local cc
    if y < dy0 - 3 or y > dy1 + 3 then cc = LINE
    elseif y < dy0 or y > dy1 then cc = OAK[3]
    else
      cc = (x < 10) and C("8a5d33") or ((x < 20) and C("e0b070") or C("f2cc88"))     -- parquet du salon eclaire
      if x >= 26 then cc = TRAV[4] end
      R.door[y * W + x] = true
    end
    R:S(x, y, cc)
  end end
  -- battants rabattus (verre et bois) et voilage creme
  for y = dy0 - 14, dy0 - 4 do for x = 6, 27 do R:S(x, y, (x % 7 == 0) and OAK[2] or ((y == dy0 - 14) and OAK[4] or C("cfe0e2"))) end end
  for y = dy1 + 4, dy1 + 14 do for x = 6, 27 do R:S(x, y, (x % 7 == 0) and OAK[2] or ((y == dy1 + 14) and OAK[1] or C("bcd2d6"))) end end
  for y = dy0 - 22, dy0 - 15 do for x = 8, 26 do R:S(x, y, ((x + y) % 4 == 0) and P.cream[3] or P.cream[4]) end end
  for y = dy0 + 2, dy0 + 8 do R:S(14 + (y % 3), y, P.cream[4]) end
  -- applique murale au nord de la porte, glycine sur le montant
  for y = dy0 - 34, dy0 - 28 do for x = 18, 24 do R:S(x, y, (x == 18 or x == 24) and LINE or C("fbe6a8")) end end
  R:S(21, dy0 - 35, P.brass[2]); R:S(21, dy0 - 27, P.brass[1])
  for k = 0, 40 do
    local yy = dy0 - 30 + k
    if yy < dy0 - 6 or yy > dy1 + 6 then
      local xx = 27 + math.floor(math.sin(k * 0.5) * 1.5 + 0.5)
      R:S(xx, yy, LEAF[2])
      if k % 3 == 0 then R:S(xx - 1, yy, C("9a7ad0")); R:S(xx - 1, yy + 1, C("b8a0e6")) end
    end
  end
end

-- ================================================================== A PLAT : paillasson, massifs, tapis, marelle, pots, oiseaux
R.cur = "flat"
-- J03 paillasson coco devant la porte-fenetre, pictogramme de vague turquoise
do
  d.r(37, 389, 59, 409, C("8a6a3e")); d.r(38, 390, 58, 408, C("c49a5e"))
  for y = 391, 407, 2 do for x = 39, 57, 2 do d.p(x, y, C("b08a50")) end end
  for x = 42, 54 do d.p(x, 400 + math.floor(2 * math.sin((x - 42) * 0.55) + 0.5), P.teal[2]); d.p(x, 401 + math.floor(2 * math.sin((x - 42) * 0.55) + 0.5), P.teal[3]) end
end
-- talus fleuri au pied de la haie : bouquets de 4 a 6 fleurs 3x3 sur leurs
-- feuilles, tous les ~26 px, a 4..14 px de la haie (a plat)
do
  local function bouquet(cx, cy, k)
    local F = ({ FLOWERS.daisy, FLOWERS.poppy, FLOWERS.cornflower, FLOWERS.buttercup, FLOWERS.lavender })[1 + k % 5]
    for j = 0, 7 do d.p(cx - 4 + math.floor(hash(j, k, 9292) * 9), cy - 2 + math.floor(hash(j, k, 9293) * 5), (j % 2 == 0) and LEAF[2] or LEAF[3]) end
    for j = 0, 3 + k % 3 do
      local fx, fy = cx - 4 + math.floor(hash(j, k, 9294) * 9), cy - 3 + math.floor(hash(j, k, 9295) * 6)
      d.p(fx, fy - 1, F[1]); d.p(fx - 1, fy, F[1]); d.p(fx + 1, fy, F[1]); d.p(fx, fy + 1, F[1]); d.p(fx, fy, F[2])
    end
  end
  local k = 0
  for x = 50, 980, 26 do
    k = k + 1
    if hash(x, 1, 9290) < 0.7 then bouquet(x + math.floor(hash(x, 2, 9291) * 8), 41 + math.floor(hash(x, 3, 9291) * 6), k) end
    if hash(x, 4, 9290) < 0.7 then bouquet(x + math.floor(hash(x, 5, 9291) * 8), 724 - math.floor(hash(x, 6, 9291) * 6), k + 2) end
  end
  for y = 50, 720, 26 do
    k = k + 1
    if hash(y, 7, 9290) < 0.7 then bouquet(980 - math.floor(hash(y, 8, 9291) * 6), y, k) end
    if (y < 180 or y > 625) and hash(y, 9, 9290) < 0.7 then bouquet(42 + math.floor(hash(y, 10, 9291) * 6), y, k + 1) end
  end
end
-- J27 massifs de fleurs sur les huit cases-fleur, bordes de pierres plates
local MASSIFS = {
  { 14, 4, "lavender" }, { 20, 3, "daisy" }, { 15, 9, "poppy" }, { 28, 10, "cornflower" },
  { 13, 14, "buttercup" }, { 17, 19, "poppy" }, { 10, 20, "lavender" }, { 27, 20, "daisy" },
}
for k, m in ipairs(MASSIFS) do
  local cx, cy = m[1] * T + 16, m[2] * T + 16
  local F = FLOWERS[m[3]]
  -- pierres plates en couronne
  for a = 0, 9 do
    local t = a / 10 * 2 * math.pi
    local sx, sy = cx + math.floor(math.cos(t) * 13 + 0.5), cy + math.floor(math.sin(t) * 10 + 0.5)
    d.r(sx - 1, sy, sx + 1, sy + 1, C("b8b0a0")); d.p(sx - 1, sy, C("d8d2c4")); d.p(sx + 1, sy + 1, C("8e8678"))
  end
  -- feuillage puis fleurs 3x3 a cinq petales
  for y = cy - 8, cy + 8 do for x = cx - 11, cx + 11 do
    if ((x - cx) / 11) ^ 2 + ((y - cy) / 8) ^ 2 < 1 then d.p(x, y, (hash(x, y, 9300 + k) < 0.5) and LEAF[2] or LEAF[3]) end
  end end
  for j = 0, 9 do
    local fx = cx - 8 + math.floor(hash(j, k, 9310) * 16)
    local fy = cy - 6 + math.floor(hash(j, k, 9311) * 11)
    if m[3] == "lavender" then
      d.v(fx, fy - 2, fy + 1, F[1]); d.p(fx, fy - 2, F[2]); d.p(fx + 1, fy - 1, F[1])
    else
      d.p(fx, fy - 1, F[1]); d.p(fx - 1, fy, F[1]); d.p(fx + 1, fy, F[1]); d.p(fx, fy + 1, F[1]); d.p(fx, fy, F[2])
    end
  end
end
-- J09 tapis d'exterieur raye turquoise et creme, deux poufs, un plaid plie
I.rug(R, 290, 418, 381, 509, {
  base = P.cream[3], border = { P.teal[1], P.teal[3] },
  motif = function(x, y, u) local s = (u // 7) % 2; if s == 0 then return P.teal[2] end end,
})
for k, pc in ipairs({ { 312, 446, P.mustard }, { 356, 478, P.apple } }) do
  local cx, cy = pc[1], pc[2]
  d.e(cx, cy, 11, 9, LINE); d.e(cx, cy, 10, 8, C("b88c56"))
  for a = 0, 23 do local t = a / 24 * 2 * math.pi; d.p(cx + math.floor(math.cos(t) * 9 + 0.5), cy + math.floor(math.sin(t) * 7 + 0.5), C("9a7040")) end
  d.e(cx - 1, cy - 1, 7, 5, pc[3][3]); d.e(cx - 2, cy - 2, 4, 3, pc[3][4]); d.p(cx, cy, pc[3][2])
  R:shade(R.shadow, cx + 2, cy + 9, cx + 11, cy + 10)
end
obj(330, 486, 352, 500, function(o)
  o.r(330, 486, 352, 500, P.cream[4]); for x = 330, 352, 4 do o.v(x, 486, 500, P.teal[3]) end
  for y = 486, 500, 4 do o.h(330, 352, y, P.teal[3]) end; o.h(330, 352, 500, P.cream[2])
end)
-- J26 marelle a la craie sur le travertin (cinq cases, sans chiffres)
for k = 0, 4 do
  local y0 = 452 + k * 16
  for x = 80, 96 do d.p(x, y0, P.white); d.p(x, y0 + 14, P.white) end
  for y = y0, y0 + 14 do d.p(80, y, P.white); d.p(96, y, P.white) end
end
d.e(88, 444, 2, 1, C("f2a0b0"))     -- un caillou rose de marelle
-- J11 pots bas d'herbes aromatiques (terre cuite) sur le bord sud de la terrasse
for k = 0, 5 do
  local x = 104 + k * 34
  d.r(x, 532, x + 8, 540, C("8a4a2c")); d.r(x + 1, 532, x + 7, 539, C("c47a50")); d.h(x, x + 8, 532, C("e3a266"))
  for j = 0, 6 do d.p(x + 1 + j, 530 - (j % 3), (k % 2 == 0) and LEAF[3] or C("7ab070")); d.p(x + 2 + (j % 4), 528, LEAF[4]) end
end
-- J08 Oe3 la place de Poulpette : coussin de sol rond au bout de la table
do
  d.e(272, 368, 10, 9, LINE); d.e(272, 368, 9, 8, P.cream[4]); d.e(272, 368, 6, 5, C("7aa8d8")); d.e(271, 367, 3, 2, C("a8c8e8"))
  for a = 0, 7 do local t = a / 8 * 2 * math.pi; d.p(272 + math.floor(math.cos(t) * 8 + 0.5), 368 + math.floor(math.sin(t) * 7 + 0.5), P.cream[2]) end
end
-- J24 au pied du pommier : pommes tombees, cagette d'osier, pomme coupee et couteau
do
  for k, a in ipairs({ { 772, 236 }, { 790, 244 }, { 846, 238 }, { 862, 250 }, { 830, 256 }, { 812, 246 } }) do
    d.r(a[1], a[2], a[1] + 2, a[2] + 2, (k == 4) and C("8ab84a") or P.apple[3]); d.p(a[1], a[2], P.apple[4]); d.p(a[1] + 2, a[2] + 2, P.apple[1])
  end
end
obj(838, 228, 860, 244, function(o)
  o.r(838, 232, 860, 244, C("b88c56")); o.h(838, 860, 232, C("d4a870")); for x = 840, 858, 3 do o.v(x, 233, 244, C("9a7040")) end
  for _, a in ipairs({ { 842, 229 }, { 847, 228 }, { 852, 229 }, { 845, 231 }, { 850, 231 } }) do o.r(a[1], a[2], a[1] + 2, a[2] + 2, P.apple[3]); o.p(a[1], a[2], P.apple[4]) end
end)
d.e(800, 258, 3, 2, P.apple[3]); d.e(800, 258, 2, 1, C("f4ecc8")); d.l(806, 258, 812, 256, P.grey[3]); d.l(806, 259, 809, 258, OAK[1])
-- J21 flaque claire autour de l'arrosoir
for y = 412, 422 do for x = 670, 708 do
  if ((x - 690) / 19) ^ 2 + ((y - 417) / 5) ^ 2 < 1 then d.p(x, y, (hash(x, y, 9320) < 0.2) and C("cfe8ee") or C("9fcad4")) end
end end
-- J30 papillons (blancs et citron) sur la pelouse
for k, b in ipairs({ { 300, 640 }, { 520, 470 }, { 610, 610 }, { 900, 420 } }) do
  local cc = (k % 2 == 0) and C("f6ec7a") or C("f8f6ee")
  d.p(b[1], b[2], cc); d.p(b[1] + 2, b[2], cc); d.p(b[1], b[2] + 1, cc); d.p(b[1] + 2, b[2] + 1, cc); d.p(b[1] + 1, b[2], LINE)
end
-- J10 guirlande d'ampoules chaudes, de la gouttiere au-dessus de la
-- porte-fenetre jusqu'au bout est de la cuisine (deux festons)
do
  local pts = { { 30, 362 }, { 120, 330 }, { 224, 246 } }
  local k = 0
  for s = 1, #pts - 1 do
    local a, b = pts[s], pts[s + 1]
    local n = math.floor(math.abs(b[1] - a[1]))
    for i = 0, n do
      local t = i / n
      local x = math.floor(a[1] + (b[1] - a[1]) * t + 0.5)
      local y = math.floor(a[2] + (b[2] - a[2]) * t + 10 * 4 * t * (1 - t) + 0.5)
      d.p(x, y, C("5a4632"))
      if i % 16 == 8 then
        k = k + 1
        local cc = ({ C("f8d47a"), C("f6b45a"), C("fbe3a0") })[1 + k % 3]
        d.r(x, y + 1, x + 1, y + 2, cc); d.p(x, y + 1, C("fff4cf"))
      end
    end
  end
end
-- J30 oiseaux : rouge-gorge sur la haie sud, mesange sur la haie est
d.s(600, 728, { ".bb.", "bror", ".bb." }, { b = C("8a6a4a"), r = C("e06a3a"), o = LINE })
d.s(974, 300, { ".yy.", "ybyo", ".gg." }, { y = C("f2d24a"), b = C("2a3a6a"), g = C("6a8a4a"), o = LINE })

-- ================================================================== CUISINE D'EXTERIEUR (3..6, 8)
R.cur = "kitchen"
do
  AV.obj("cuisine", 9 * T, function() obj(96, 240, 223, 287, function(o)
    -- barre d'ustensiles accrochee derriere (au-dessus du plan)
    o.h(98, 222, 244, P.brass[2])
    for k, ux in ipairs({ 104, 112, 120, 146, 154, 206, 214 }) do
      o.v(ux, 245, 250, P.grey[3]); if k % 2 == 0 then o.r(ux - 1, 250, ux + 1, 252, P.copper[3]) else o.p(ux, 251, P.grey[4]) end
    end
    -- plan de travail de bois et caisson blanchi (facade)
    o.r(96, 254, 223, 266, OAK[3]); o.h(96, 223, 254, OAK[4]); o.h(96, 223, 266, OAK[1])
    for x = 98, 222, 9 do o.p(x, 260, OAK[2]) end
    o.r(96, 267, 223, 287, BLEACH[3]); o.h(96, 223, 267, BLEACH[4]); o.v(223, 267, 287, BLEACH[1])
    for _, mx in ipairs({ 127, 159, 191 }) do o.v(mx, 268, 287, BLEACH[1]); o.v(mx + 1, 268, 287, BLEACH[4]) end
    -- module 1 : evier et robinet de laiton, torchon a carreaux
    o.r(102, 256, 120, 264, P.grey[2]); o.r(103, 257, 119, 263, P.grey[3]); o.h(103, 119, 257, P.grey[4])
    o.v(111, 249, 256, P.brass[2]); o.h(111, 115, 249, P.brass[2]); o.p(115, 250, P.brass[1])
    for y = 270, 282 do for x = 104, 114 do o.p(x, y, (((x // 2) + (y // 2)) % 2 == 0) and P.apple[3] or P.white) end end
    -- module 2 : plancha et trois poeles, couvercle
    o.r(130, 256, 157, 265, P.anth[2]); o.h(130, 157, 256, P.anth[3])
    for k, pc in ipairs({ { 136, 260 }, { 146, 259 }, { 152, 262 } }) do o.e(pc[1], pc[2], 3, 2, P.anth[1]); o.p(pc[1] - 1, pc[2] - 1, P.anth[4]) end
    o.l(139, 260, 143, 263, P.anth[1])
    for y = 270, 284, 5 do o.h(132, 156, y, BLEACH[2]) end
    -- module 3 : four a pizza en dome de brique rose, pelle et pizza crue
    o.e(176, 255, 15, 11, BRICK[2])
    for y = 243, 266 do for x = 161, 191 do
      if ((x - 176) / 15) ^ 2 + ((y - 255) / 11) ^ 2 < 1 then
        local cc = (((x + (y // 3 % 2) * 3) % 6 == 0) or y % 3 == 0) and BRICK[1] or BRICK[2]
        if x < 172 and y < 252 then cc = (cc == BRICK[1]) and BRICK[2] or BRICK[3] end
        o.p(x, y, cc)
      end
    end end
    o.e(176, 259, 6, 5, C("2a1c1a")); o.e(176, 261, 4, 2, C("e2702e")); o.p(175, 262, C("fbd06a"))
    o.r(162, 268, 190, 287, BRICK[2]); for y = 270, 286, 4 do o.h(162, 190, y, BRICK[1]) end
    -- pelle a pizza appuyee, pizza crue posee dessus
    o.l(186, 252, 195, 244, OAK[2]); o.e(190, 268, 0, 0, OAK[2])
    -- module 4 : desserte, bocaux d'epices et pots d'herbes, pizza crue sur sa planche
    o.r(196, 255, 222, 265, OAK[2]); o.h(196, 222, 255, OAK[3])
    o.e(208, 260, 6, 4, C("f2dca8")); o.e(208, 260, 5, 3, C("d8503a")); o.p(205, 259, P.cream[4]); o.p(210, 261, P.cream[4]); o.p(207, 262, C("4a8a3a"))
    for k, jx in ipairs({ 198, 202, 218 }) do o.r(jx, 250, jx + 2, 255, P.glass[2]); o.r(jx, 252, jx + 2, 255, ({ C("c8502e"), C("d8b030"), C("6a8a3a") })[k]); o.h(jx, jx + 2, 250, P.copper[2]) end
    o.r(214, 249, 217, 254, C("c47a50")); o.p(214, 248, LEAF[3]); o.p(216, 247, LEAF[4]); o.p(215, 248, LEAF[2])
    -- bouteille d'huile
    o.r(122, 249, 124, 255, C("c8b040")); o.p(123, 247, C("c8b040")); o.p(123, 246, OAK[1])
    for y = 272, 284, 6 do o.h(200, 218, y, BLEACH[2]) end
    o.r(205, 276, 212, 279, P.brass[3])
  end) end)
  R:castShadow(96, 254, 223, 287, 3)
end

-- ================================================================== TABLE (6..7, 11) ET CHAISES (6..7, 10 / 12)
R.cur = "chairs"
do
  -- chaises du nord (vues de dos : dossier en haut) : fer forge et bois
  local function chairBack(x0, kind, cushion)
    obj(x0 + 3, 320, x0 + 28, 351, function(o)
      if kind == "iron" then
        o.r(x0 + 5, 322, x0 + 26, 336, IRON[2]); for x = x0 + 8, x0 + 24, 4 do o.v(x, 324, 335, IRON[1]) end
        o.h(x0 + 5, x0 + 26, 322, IRON[3]); o.e(x0 + 15, 329, 3, 3, IRON[1])
      else
        o.r(x0 + 5, 322, x0 + 26, 326, OAK[3]); o.h(x0 + 5, x0 + 26, 322, OAK[4])
        for x = x0 + 7, x0 + 24, 5 do o.v(x, 327, 336, OAK[2]) end; o.v(x0 + 5, 322, 350, OAK[2]); o.v(x0 + 26, 322, 350, OAK[1])
      end
      o.r(x0 + 4, 337, x0 + 27, 350, (kind == "iron") and IRON[2] or OAK[2])
      o.r(x0 + 6, 338, x0 + 25, 348, cushion[3]); o.h(x0 + 6, x0 + 25, 338, cushion[4]); o.h(x0 + 6, x0 + 25, 348, cushion[2])
    end)
  end
  chairBack(192, "iron", P.teal)
  chairBack(224, "wood", P.apple)
  -- J07 un gilet de laine vert sauge jete sur le dossier en bois
  obj(232, 320, 246, 334, function(o) o.r(233, 320, 245, 333, P.sage[3]); o.v(239, 320, 333, P.sage[1]); for y = 323, 332, 3 do o.h(233, 245, y, P.sage[2]) end; o.p(236, 327, P.cream[4]) end)
  -- chaises du sud (vues de face : assise puis dossier en bas)
  local function chairFront(x0, kind, cushion)
    obj(x0 + 3, 384, x0 + 28, 415, function(o)
      o.r(x0 + 4, 385, x0 + 27, 398, (kind == "iron") and IRON[2] or OAK[2])
      o.r(x0 + 6, 386, x0 + 25, 396, cushion[3]); o.h(x0 + 6, x0 + 25, 386, cushion[4]); o.h(x0 + 6, x0 + 25, 396, cushion[2])
      if kind == "iron" then
        o.r(x0 + 5, 399, x0 + 26, 413, IRON[2]); for x = x0 + 8, x0 + 24, 4 do o.v(x, 400, 412, IRON[1]) end; o.h(x0 + 5, x0 + 26, 413, IRON[1])
      else
        o.r(x0 + 5, 399, x0 + 26, 413, OAK[3]); for x = x0 + 7, x0 + 24, 5 do o.v(x, 400, 412, OAK[2]) end; o.h(x0 + 5, x0 + 26, 413, OAK[1])
      end
    end)
  end
  chairFront(192, "wood", P.mustard)
  chairFront(224, "iron", P.cream)
  R:castShadow(195, 384, 251, 413, 2)
end
R.cur = "table"
do
  obj(190, 350, 257, 384, function(o)
    -- plateau de bois blanchi, chemin de table turquoise, pieds
    o.r(190, 352, 257, 377, BLEACH[3]); o.h(190, 257, 352, BLEACH[4]); o.v(190, 352, 377, BLEACH[4]); o.v(257, 353, 377, BLEACH[1])
    for y = 356, 376, 5 do o.h(191, 256, y, BLEACH[2]) end
    o.r(190, 378, 257, 381, BLEACH[1]); o.r(192, 382, 195, 384, BLEACH[1]); o.r(252, 382, 255, 384, BLEACH[1])
    o.r(190, 362, 257, 367, P.teal[2]); o.h(190, 257, 362, P.teal[3]); o.h(190, 257, 367, P.teal[1])
    -- quatre assiettes, deux verres, pichet de citronnade, corbeille de pommes, lanterne, bouquet
    for _, pl in ipairs({ { 202, 357 }, { 238, 357 }, { 202, 372 }, { 238, 372 } }) do o.e(pl[1], pl[2], 4, 3, P.cream[4]); o.e(pl[1], pl[2], 2, 1, P.cream[3]) end
    o.r(212, 354, 214, 359, P.glass[2]); o.p(212, 354, P.white); o.r(226, 370, 228, 375, P.glass[2]); o.p(226, 370, P.white)
    o.r(216, 356, 222, 365, P.glass[2]); o.r(217, 359, 221, 365, C("f2e278")); o.p(218, 360, C("fbf3b0")); o.p(220, 362, P.cream[4]); o.v(216, 357, 364, P.white); o.p(223, 358, P.glass[1])
    o.e(232, 366, 6, 3, C("b88c56")); for _, a in ipairs({ { 229, 364 }, { 232, 363 }, { 235, 364 }, { 231, 366 }, { 234, 366 } }) do o.r(a[1], a[2], a[1] + 1, a[2] + 1, (a[1] == 232) and C("8ab84a") or P.apple[3]) end
    o.r(244, 362, 248, 368, P.anth[2]); o.r(245, 363, 247, 366, C("fbd06a")); o.p(246, 361, P.anth[3])
    o.r(206, 364, 208, 367, P.glass[2]); o.p(205, 362, P.apple[3]); o.p(207, 361, P.mustard[3]); o.p(209, 362, C("f4f0e8"))
    -- Oe3 un tout petit verre au bout de la table, a hauteur de pieuvre
    o.r(253, 368, 254, 370, P.glass[2]); o.p(253, 368, P.white)
  end)
  R:castShadow(190, 352, 257, 384, 3)
end

-- ================================================================== POTAGER (16..22, 5..11)
-- J12 cloture de bois blanchi : piquets au centre de chaque case (et entre),
-- deux lisses, liserons ; ouvertures ouest (16, 8) et sud (19, 11) libres
R.cur = "fence"
do
  local function post(cx, cy)
    d.r(cx - 2, cy - 7, cx + 2, cy + 4, LINE); d.r(cx - 1, cy - 6, cx + 1, cy + 3, BLEACH[3]); d.p(cx - 1, cy - 6, BLEACH[4]); d.v(cx + 1, cy - 5, cy + 3, BLEACH[2])
  end
  local function hrail(x0, x1, cy)
    for _, ry in ipairs({ cy - 4, cy }) do d.h(x0, x1, ry, BLEACH[3]); d.h(x0, x1, ry + 1, BLEACH[1]) end
    R:shade(R.shadow, x0 + 3, cy + 5, x1 + 2, cy + 6)
  end
  local function vrail(x, y0, y1)
    for _, rx in ipairs({ x - 2, x + 2 }) do d.v(rx, y0, y1, BLEACH[3]); d.v(rx + 1, y0, y1, BLEACH[1]) end
    R:shade(R.shadow, x + 4, y0 + 3, x + 5, y1 + 2)
  end
  -- cote nord (y 5) et cote sud (y 11, sauf l'entree (19, 11))
  hrail(512, 735, 5 * T + 16)
  hrail(512, 607, 11 * T + 16); hrail(640, 735, 11 * T + 16)
  -- cote ouest (x 16, sauf l'entree (16, 8)) et cote est (x 22)
  vrail(16 * T + 16, 5 * T + 16, 8 * T - 1); vrail(16 * T + 16, 9 * T, 11 * T + 16)
  vrail(22 * T + 16, 5 * T + 16, 11 * T + 16)
  for tx = 16, 22 do
    for _, ty in ipairs({ 5, 11 }) do
      if not (tx == 19 and ty == 11) then post(tx * T + 16, ty * T + 16) end
      if tx < 22 and not ((tx == 18 or tx == 19) and ty == 11) then post(tx * T + 32, ty * T + 16) end
    end
  end
  for ty = 6, 10 do
    if ty ~= 8 then post(16 * T + 16, ty * T + 16) end
    post(22 * T + 16, ty * T + 16)
  end
  -- liserons blancs sur les lisses
  for _, l in ipairs({ { 560, 172 }, { 662, 176 }, { 708, 300 }, { 580, 364 }, { 520, 330 } }) do d.p(l[1], l[2], P.white); d.p(l[1] + 1, l[2], C("f2c8d8")); d.p(l[1], l[2] + 1, LEAF[3]) end
  -- J13 rosiers grimpants sur les deux piquets qui encadrent l'entree ouest
  for _, ry in ipairs({ 7 * T + 16, 9 * T + 16 }) do
    for k = 0, 9 do
      local x = 16 * T + 12 + math.floor(hash(k, ry, 9401) * 9)
      local y = ry - 10 + math.floor(hash(k, ry, 9402) * 14)
      d.p(x, y, LEAF[2]); d.p(x + 1, y, LEAF[3])
      if k % 3 == 0 then d.p(x, y - 1, C("e46a8a")); d.p(x + 1, y - 1, C("f29ab0")) end
    end
  end
  -- J19 epouvantail amical sur le coin nord-est : croix de bois, chapeau de
  -- paille, foulard turquoise, sourire cousu, un rouge-gorge sur le bras
  AV.obj("epouvantail", 6 * T, function() obj(704, 146, 735, 191, function(o)
    o.v(719, 160, 190, OAK[2]); o.v(720, 160, 190, OAK[1]); o.h(706, 733, 166, OAK[2]); o.h(706, 733, 167, OAK[1])
    o.r(712, 166, 727, 182, C("6a7ab0")); for y = 168, 182, 3 do o.h(712, 727, y, C("5a6aa0")) end      -- chemise
    o.r(714, 175, 717, 178, C("c8a050"))                                                       -- piece cousue
    o.e(719, 156, 6, 6, C("e8d8a8")); o.p(717, 155, LINE); o.p(722, 155, LINE)
    for x = 716, 723 do o.p(x, 159 + ((x == 716 or x == 723) and -1 or 0), C("7a4a30")) end
    o.e(719, 151, 11, 3, C("e6c45a")); o.e(719, 149, 6, 3, C("d4ae44")); o.h(713, 725, 152, C("c43a2e"))
    o.r(714, 162, 725, 165, P.teal[3]); o.p(725, 166, P.teal[2]); o.p(726, 167, P.teal[2])
    for k = 0, 3 do o.p(707 + k, 168 + k, C("e6c45a")); o.p(732 - k, 168 + k, C("e6c45a")) end
    o.s(729, 161, { ".bb", "brr", ".bb" }, { b = C("8a6a4a"), r = C("e06a3a") })
  end) end)
end

-- carres surelevees : bordure de planches, terre, cultures
local function bed(name, x0, y0, crop)
  R.cur = name
  obj(x0 + 1, y0 + 1, x0 + 62, y0 + 62, function(o)
    o.r(x0 + 1, y0 + 1, x0 + 62, y0 + 62, OAK[2])
    o.h(x0 + 1, x0 + 62, y0 + 1, OAK[4]); o.v(x0 + 1, y0 + 1, y0 + 62, OAK[3])
    o.h(x0 + 1, x0 + 62, y0 + 62, OAK[1]); o.v(x0 + 62, y0 + 2, y0 + 62, OAK[1])
    for _, k in ipairs({ 14, 30, 46 }) do o.p(x0 + k, y0 + 1, OAK[1]); o.p(x0 + k, y0 + 62, C("6a4426")) end
    for y = y0 + 5, y0 + 58 do for x = x0 + 5, x0 + 58 do
      local r = hash(x, y, 9501)
      o.p(x, y, (r < 0.2) and SOIL[1] or ((r < 0.85) and SOIL[2] or SOIL[3]))
    end end
    crop(o, x0 + 5, y0 + 5, x0 + 58, y0 + 58)
  end)
  R:castShadow(x0 + 1, y0 + 1, x0 + 62, y0 + 62, 2)
end
-- J14 grosses tomates rondes sur tuteurs
bed("tomatoes", 544, 192, function(o, x0, y0, x1, y1)
  for _, sx in ipairs({ x0 + 10, x0 + 26, x0 + 42 }) do
    for _, sy in ipairs({ y0 + 12, y0 + 36 }) do
      o.v(sx, sy - 10, sy + 10, OAK[3]); o.v(sx + 1, sy - 10, sy + 10, OAK[1])
      for k = 0, 16 do
        local lx, ly = sx - 6 + math.floor(hash(k, sx + sy, 9511) * 13), sy - 9 + math.floor(hash(k, sx * sy, 9512) * 19)
        o.r(lx, ly, lx + 2, ly + 1, (k % 3 == 0) and LEAF[1] or LEAF[2]); o.p(lx, ly, LEAF[3])
      end
      for k = 0, 3 do
        local tx2, ty2 = sx - 5 + math.floor(hash(k, sx, 9513) * 9), sy - 6 + k * 4
        o.e(tx2, ty2, 1.6, 1.6, TOMATO); o.p(tx2 - 1, ty2 - 1, C("f0705a")); o.p(tx2 + 1, ty2 + 1, C("a42a22")); o.p(tx2, ty2 - 2, LEAF[3])
      end
    end
  end
end)
-- J15 rosettes de salade vert tendre (et quelques rouges), une cloche de verre
bed("salads", 640, 192, function(o, x0, y0, x1, y1)
  for j = 0, 2 do for i = 0, 2 do
    local cx, cy = x0 + 9 + i * 18, y0 + 9 + j * 18
    local red = (i + j) % 4 == 3
    for a = 0, 7 do
      local t = a / 8 * 2 * math.pi
      o.e(cx + math.cos(t) * 4, cy + math.sin(t) * 4, 3, 3, red and C("9a3a4a") or C("7cc24a"))
    end
    o.e(cx, cy, 4, 4, red and C("c45a6a") or SALAD); o.e(cx - 1, cy - 1, 2, 2, red and C("e88a9a") or C("d4f4a0"))
    o.p(cx, cy, red and C("7a2a3a") or C("6aa83a"))
    if i == 2 and j == 0 then
      for y = cy - 7, cy + 6 do for x = cx - 7, cx + 7 do
        local r2 = ((x - cx) / 7) ^ 2 + ((y - cy) / 7) ^ 2
        if r2 < 1 and r2 > 0.7 then o.p(x, y, C("d8ecf0")) end
      end end
      o.p(cx - 3, cy - 4, P.white); o.p(cx - 4, cy - 3, P.white); o.r(cx - 1, cy - 9, cx + 1, cy - 7, C("c8dce0"))
    end
  end end
end)
-- J16 carottes : collets orange qui depassent, fanes plumeuses
bed("carrots", 544, 288, function(o, x0, y0, x1, y1)
  for row = 0, 3 do
    local ry = y0 + 6 + row * 13
    for x = x0 + 4, x1 - 4, 6 do
      local xx = x + (row % 2) * 3
      o.r(xx - 1, ry + 3, xx + 1, ry + 4, CARROT); o.p(xx - 1, ry + 3, C("f8b070")); o.p(xx + 1, ry + 4, C("c86a24"))
      for k = 0, 4 do o.p(xx - 2 + k, ry + 1 - (k % 2), (k % 2 == 0) and LEAF[3] or LEAF[4]); o.p(xx - 1 + (k % 3), ry - 1 - (k % 2), LEAF[3]) end
      o.p(xx, ry - 3, LEAF[4])
    end
  end
end)
-- J17 haricots grimpants sur un tipi de trois tuteurs, gousses
bed("beans", 640, 288, function(o, x0, y0, x1, y1)
  local cx, top = (x0 + x1) // 2, y0 + 2
  for _, bx in ipairs({ x0 + 6, cx, x1 - 6 }) do o.l(bx, y1 - 2, cx, top, OAK[3]); o.l(bx + 1, y1 - 2, cx + 1, top, OAK[1]) end
  for k = 0, 40 do
    local t = hash(k, 1, 9521)
    local side = ({ x0 + 6, cx, x1 - 6 })[1 + k % 3]
    local lx = math.floor(side + (cx - side) * t + 0.5) + ((k % 2 == 0) and -2 or 2)
    local ly = math.floor(y1 - 2 + (top - (y1 - 2)) * t + 0.5)
    o.r(lx, ly, lx + 2, ly + 1, (k % 3 == 0) and LEAF[2] or LEAF[3]); o.p(lx, ly, LEAF[4])
    if k % 4 == 1 then o.v(lx + 3, ly + 1, ly + 4, BEAN); o.v(lx + 4, ly + 2, ly + 5, BEAN); o.p(lx + 3, ly + 1, C("dcf08a")) end
  end
end)
-- J18 petites pancartes a pictogramme (sans texte) devant chaque carre, planches de passage
R.cur = "flat"
do
  local signs = { { 584, 258, P.apple[3] }, { 662, 258, C("bce88a") }, { 584, 284, C("e8873e") }, { 662, 284, C("c8e07a") } }
  for _, s in ipairs(signs) do
    d.r(s[1] - 4, s[2] - 4, s[1] + 4, s[2] + 1, LINE); d.r(s[1] - 3, s[2] - 3, s[1] + 3, s[2], OAK[4])
    d.r(s[1] - 1, s[2] - 2, s[1] + 1, s[2] - 1, s[3]); d.v(s[1], s[2] + 2, s[2] + 4, OAK[1])
  end
  for k = 0, 2 do d.r(611, 296 + k * 14, 636, 301 + k * 14, OAK[3]); d.h(611, 636, 296 + k * 14, OAK[4]); d.h(611, 636, 301 + k * 14, OAK[1]) end
end

-- ================================================================== BROUETTE (15, 10) ET ARROSOIR (21, 12)
R.cur = "wheelbarrow"
obj(481, 318, 511, 350, function(o)
  -- caisse de metal rouge use pleine de terreau, roue, poignees
  o.r(484, 324, 506, 342, C("a83a2e")); o.h(484, 506, 324, C("d05a46")); o.v(506, 325, 342, C("7a2a22"))
  o.r(486, 326, 504, 334, SOIL[3]); for x = 487, 503, 3 do o.p(x, 328 + (x % 2), SOIL[1]) end
  o.e(495, 345, 4, 4, P.anth[2]); o.e(495, 345, 2, 2, P.anth[4])
  o.l(488, 342, 483, 349, OAK[2]); o.l(503, 342, 508, 349, OAK[2])
  -- beche plantee, gants rouge pomme sur la poignee, deux pommes
  o.v(500, 318, 330, OAK[2]); o.r(498, 330, 502, 334, P.grey[3]); o.h(497, 503, 318, OAK[1])
  o.r(486, 344, 490, 347, P.apple[3]); o.p(486, 344, P.apple[4])
  o.r(489, 327, 491, 329, P.apple[3]); o.r(493, 329, 495, 331, C("8ab84a"))
end)
R:castShadow(483, 324, 508, 349, 2)
R.cur = "wateringcan"
obj(676, 390, 702, 412, function(o)
  o.r(680, 396, 694, 410, P.teal[2]); o.h(680, 694, 396, P.teal[3]); o.v(680, 396, 410, P.teal[4]); o.v(694, 397, 410, P.teal[1])
  for x = 682, 692 do o.p(x, 393 + math.floor(((x - 687) / 5) ^ 2 * 2 + 0.5), P.teal[1]) end
  o.l(694, 404, 701, 396, P.teal[2]); o.e(701, 395, 2, 2, P.copper[3])
  o.v(687, 400, 408, P.teal[3])
end)
R:castShadow(680, 396, 701, 410, 2)

-- ================================================================== TRAMPOLINE (22..23, 15..16)
R.cur = "trampoline"
AV.obj("trampoline", 17 * T, function() obj(704, 466, 767, 543, function(o)
  local cx, cy = 736, 512
  -- poteaux du filet (ils depassent au nord), filet clair en pointilles
  for a = 0, 5 do
    local t = a / 6 * 2 * math.pi + 0.3
    local px0, py0 = cx + math.floor(math.cos(t) * 30 + 0.5), cy + math.floor(math.sin(t) * 26 + 0.5)
    o.v(px0, py0 - 14, py0, C("d8dcdc")); o.v(px0 + 1, py0 - 14, py0, C("9aa0a4"))
  end
  for a = 0, 89 do
    local t = a / 90 * 2 * math.pi
    if a % 2 == 0 then o.p(cx + math.floor(math.cos(t) * 30 + 0.5), cy - 12 + math.floor(math.sin(t) * 26 + 0.5), C("e8ecec")) end
  end
  -- cadre matelasse turquoise, ressorts, toile noir-bleute
  for y = cy - 30, cy + 30 do for x = cx - 32, cx + 32 do
    local r = ((x - cx) / 31) ^ 2 + ((y - cy) / 27) ^ 2
    if r < 1 then
      local cc
      if r > 0.8 then cc = (y < cy - 6 and x < cx) and P.teal[4] or P.teal[3]
      elseif r > 0.64 then cc = C("b8bcc0")
      else cc = (((x + y) % 9 == 0) and C("2e3446") or C("232838")) end
      o.p(x, y, cc)
    end
  end end
  for a = 0, 13 do
    local t = a / 14 * 2 * math.pi
    o.p(cx + math.floor(math.cos(t) * 25.5 + 0.5), cy + math.floor(math.sin(t) * 22 + 0.5), C("6a7078"))
  end
  o.e(cx - 8, cy - 8, 6, 3, C("3a4054"))                     -- reflet sur la toile
  -- Oe2 la chaussette rayee orpheline, sur le bord
  o.s(cx + 18, cy + 18, { "ab.", "ab.", "abab" }, { a = P.apple[3], b = P.cream[4] })
end) end)
px.shadowEllipse(R.shadow, W, HH, 742, 520, 32, 27); px.shadowEllipse(R.shadow2, W, HH, 740, 516, 30, 25)

-- ================================================================== LE POMMIER (25, 6)
R.cur = "appletree"
AV.obj("pommier", 7 * T, function()
  -- ombre du houppier, decalee vers le bas-droit
  px.shadowEllipse(R.shadow, W, HH, 836, 232, 84, 26)
  px.shadowEllipse(R.shadow2, W, HH, 830, 226, 40, 12)
  -- tronc noueux sur sa case, maitresse branche
  obj(800, 168, 831, 223, function(o)
    o.r(810, 176, 822, 222, P.copper[1]); o.v(810, 176, 222, P.copper[2]); o.v(812, 180, 220, P.copper[2]); o.v(821, 178, 222, C("4a2a18"))
    o.r(806, 216, 826, 222, P.copper[1]); o.p(806, 216, P.copper[2])
    o.p(815, 196, C("4a2a18")); o.p(816, 197, C("4a2a18"))
  end)
  -- J22 grand houppier (etendu vers le haut-gauche) : grappes de feuillage
  local list = {}
  for k = 0, 22 do
    local a = hash(k, 1, 9601) * 2 * math.pi
    local rr = hash(k, 2, 9602) ^ 0.6 * 1
    list[#list + 1] = { 806 + math.cos(a) * 70 * rr, 140 + math.sin(a) * 44 * rr, 20 + hash(k, 3, 9603) * 10 }
  end
  table.sort(list, function(a, b) return a[2] < b[2] end)
  local crown = blobs(700, 80, 910, 216, list, { LEAF[1], LEAF[2], LEAF[3], LEAF[4] }, LEAF[1], LINE, 9604)
  -- pommes rouges et quelques vertes ; Oe1 une pomme doree
  for k = 0, 29 do
    local a = hash(k, 4, 9605) * 2 * math.pi
    local rr = math.sqrt(hash(k, 5, 9606)) * 0.9
    local ax, ay = math.floor(806 + math.cos(a) * 78 * rr), math.floor(140 + math.sin(a) * 50 * rr)
    local cc = (k % 6 == 5) and C("8ab84a") or P.apple[3]
    if k == 7 then cc = C("f2d040") end
    d.r(ax, ay, ax + 2, ay + 2, cc); d.p(ax, ay, (k == 7) and C("fff2a0") or P.apple[4]); d.p(ax + 2, ay + 2, (k == 7) and C("c8a020") or P.apple[1])
  end
  -- nichoir en forme de petite maison (pas de chouette) sur le tronc
  obj(824, 170, 836, 186, function(o)
    o.r(826, 176, 834, 186, P.cream[4]); o.e(830, 180, 1.5, 1.5, LINE); o.p(830, 184, OAK[1])
    for k = 0, 4 do o.h(824 + k, 836 - k, 175 - k, P.apple[2]) end
  end)
  -- echelle de bois appuyee dans la fourche
  for y = 168, 222 do d.p(794 + math.floor((222 - y) * 0.12), y, OAK[2]); d.p(800 + math.floor((222 - y) * 0.12), y, OAK[1]) end
  for y = 172, 220, 7 do d.h(795 + math.floor((222 - y) * 0.12), 799 + math.floor((222 - y) * 0.12), y, OAK[3]) end
  -- J22 cerf-volant coince (losange turquoise et rouge pomme, queue en rubans)
  do
    local kx, ky = 880, 96
    for y = -8, 8 do for x = -6, 6 do
      if math.abs(x) / 6 + math.abs(y) / 8 <= 1 then d.p(kx + x, ky + y, ((x < 0) == (y < 0)) and P.teal[3] or P.apple[3]) end
    end end
    d.v(kx, ky - 8, ky + 8, P.cream[4]); d.h(kx - 6, kx + 6, ky, P.cream[4])
    for k = 0, 14 do d.p(kx + 1 + math.floor(math.sin(k * 0.7) * 2 + 0.5), ky + 9 + k, (k % 4 < 2) and P.mustard[3] or P.apple[3]) end
  end
  -- J23 balancoire : deux cordes et une planche a la maitresse branche
  for y = 200, 236 do d.p(772, y, C("d8c8a0")); d.p(788, y, C("d8c8a0")) end
  d.r(768, 236, 792, 239, OAK[3]); d.h(768, 792, 236, OAK[4]); d.h(768, 792, 239, OAK[1])
  R:shade(R.shadow, 770, 242, 794, 243)
end)

-- ------------------------------------------------------------------ sortie
R:finish({
  sunK = 1.04, shadeK = 0.84, shade2K = 0.74,
  furniture = {
    { name = "kitchen", kind = Tl.KitchenUnit, over = 16 },
    { name = "table", kind = Tl.TableWhite, over = 14 },
    { name = "chairs", kind = Tl.Chair, over = 14 },
    { name = "appletree", kind = Tl.Tree, over = 120 },
    { name = "trampoline", kind = Tl.Trampoline, over = 16 },
    { name = "fence", kind = Tl.GardenFence, over = 16 },
    { name = "tomatoes", kind = Tl.VegTomato, over = 4 },
    { name = "salads", kind = Tl.VegSalad, over = 4 },
    { name = "carrots", kind = Tl.VegCarrot, over = 4 },
    { name = "beans", kind = Tl.VegBeans, over = 4 },
    { name = "wheelbarrow", kind = Tl.Wheelbarrow, over = 14 },
    { name = "wateringcan", kind = Tl.WateringCan, over = 14 },
  },
  portals = { [Tl.Exit] = true },
  flat = { "flat" },
  free = { "spawn", "from_salonMoselle" },
  forbid = H.forbid({
    f08a3c = false,
    ["5aa84e"] = "Tile.Grass", ["6cb85e"] = "Tile.Flower", ["4a7a3a"] = "Tile.Hedge", ["2f6b34"] = "Tile.Tree",
    dcc8a0 = "Tile.WarmPavement", f5f0dc = "Tile.TableWhite", ["2b2f36"] = "Tile.Trampoline", ["5b3d27"] = "Tile.Veg*",
    a8763e = "Tile.Bridge",
  }),
  zooms = {
    { "arrivee", 0, 300, 220, 200 },
    { "terrasse", 60, 220, 330, 330 },
    { "potager", 480, 140, 280, 290 },
    { "pommier", 680, 60, 260, 210 },
    { "trampoline", 640, 440, 200, 180 },
    { "cabanon", 820, 0, 204, 80 },
  },
})
-- les quatre teintes des cultures comptees par smoke_moselle.mjs : presentes,
-- et seulement sur leur carre (le potager)
do
  local img = px.loadImage(app.params.out .. "/map_jardin_moselle.png")
  local want = { [TOMATO] = { "d63a2e", 544, 192 }, [SALAD] = { "a6e06a", 640, 192 }, [CARROT] = { "f08a3c", 544, 288 }, [BEAN] = { "b9d65a", 640, 288 } }
  local n, out = {}, {}
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    local v = img:getPixel(x, y)
    local w = want[v]
    if w then
      if x >= w[2] and x < w[2] + 64 and y >= w[3] and y < w[3] + 64 then n[v] = (n[v] or 0) + 1 else out[v] = (out[v] or 0) + 1 end
    end
  end end
  for v, w in pairs(want) do
    if (n[v] or 0) < 40 or (out[v] or 0) > 0 then error(string.format("culture #%s : %d px sur son carre, %d ailleurs", w[1], n[v] or 0, out[v] or 0), 0) end
    print(string.format("[ok] culture #%s : %d px sur son carre", w[1], n[v]))
  end
end
-- avant-plan (fichiers nommes d'apres l'id de carte du jeu : jardinMoselle)
AV.export(app.params.out, "map_jardinMoselle_avant", { map = "jardinMoselle", fond = app.params.out .. "/map_jardin_moselle.png" })
end)
