-- @livrable
-- Laboratoire mecatronique (DLR), en vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre labo_mecatronique
--
-- 640x416 : 20x13 cases de 32. "Labo de recherche allemand rigolo" : murs
-- de beton brut (panneaux de coffrage, trous de banche, le beton de la
-- facade), grande baie vitree sur le mur du fond et sa tache de lumiere ;
-- sol de beton lisse (joints scies), cadre de bandes jaunes et noires autour
-- du grand bras robotique (Tile.RobotArm, 2x2, il tient un bretzel), allee
-- jaune de la porte au cadre. Contre le mur du fond : tableau blanc mobile
-- (formules, dessins de robots), vitrine ou traine un Kehrbot demonte (disque
-- gris clair, voyant vert, brosses), imprimante 3D sur son etabli. Cafetiere
-- a filtre sur un petit meuble contre le mur de gauche. Caisses, extincteur,
-- affiche ACHTUNG, horloge, cables au sol, place de parking vide du Kehrbot.
-- Christof n'est PAS peint (sprite du moteur, a droite du bras).
--
-- Grille recalculee comme LaboMecatroniqueInterior.ts, comparee a
-- grille_labo_mecatronique.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts laboMecatronique > assets-src/cartes/labo_mecatronique/grille_labo_mecatronique.json"
-- a refaire si LaboMecatroniqueInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "laboMecatronique", file = "labo_mecatronique", TW = 20, TH = 13, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.ConcreteWall end, Tl.Concrete)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for x = 7, 12 do R:set(x, 3, Tl.SafetyStripe); R:set(x, 8, Tl.SafetyStripe) end
for y = 3, 8 do R:set(7, y, Tl.SafetyStripe); R:set(12, y, Tl.SafetyStripe) end
for y = 9, TH - 2 do R:set(doorX, y, Tl.SafetyStripe) end
for y = 5, 6 do for x = 9, 10 do R:set(x, y, Tl.RobotArm) end end
for x = 3, 6 do R:set(x, 1, Tl.Whiteboard) end
R:set(13, 1, Tl.DisplayCase); R:set(14, 1, Tl.DisplayCase)
R:set(17, 1, Tl.Printer3D); R:set(18, 1, Tl.Printer3D)
R:set(1, 9, Tl.CoffeeMaker)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  christofSpot = { 12.5 * T, 6.5 * T },
  robotArm = { 10 * T, 6 * T },
  tableau = { 5 * T, 1.5 * T },
  vitrine = { 14 * T, 1.5 * T },
  imprimante = { 18 * T, 1.5 * T },
  cafetiere = { 1.5 * T, 9.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("1e2125")
local LINE = C("24272c")
local WALL = { C("5d5f61"), C("717375"), C("848684"), C("959690"), C("a9a9a2"), C("bdbcb4") }
local FL = { seam = C("8c8d89"), dk = C("9d9e99"), A = C("b2b2ab"), B = C("abaca5"), lt = C("bfbfb8"), pale = C("c6c6bf") }
local YEL = { C("a5821a"), C("d6ae28"), C("ecc93e"), C("f6de6c") }
local BLK = C("2f2d29")
local STEEL = { C("3a3f45"), C("555c64"), C("78808a"), C("a0a8b1"), C("c8cfd5") }
local ORG = { C("6e2812"), C("a3431b"), C("d0602a"), C("ec8440"), C("f7ae70") }
local JNT = { C("26292e"), C("383c42"), C("50565e"), C("737a83") }
local ALU = { C("6c7279"), C("979ea5"), C("c2c7cc"), C("e2e5e8") }
local GLASS = { C("7fa3b4"), C("9dbfcc"), C("bcd8e0"), C("e6f3f5") }

-- eclairement (lumiere haut-gauche) -> indice de rampe 1..5
local L = px.LIGHT
local function lit(nx, ny, nz, n)
  local v = nx * L.x + ny * L.y + nz * L.z
  if n == 4 then
    if v > 0.8 then return 4 elseif v > 0.45 then return 3 elseif v > 0.1 then return 2 else return 1 end
  end
  if v > 0.86 then return 5 elseif v > 0.62 then return 4 elseif v > 0.3 then return 3 elseif v > 0.02 then return 2 else return 1 end
end

-- pose d'une piece dans une toile locale : ce qu'elle recouvre est detoure
-- d'un trait sombre (la separation entre deux pieces)
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
local function part(cv, x0, y0, x1, y1, fn, sep)
  local new = {}
  for y = y0, y1 do
    for x = x0, x1 do
      local c = fn(x, y)
      if c and cv:inside(x, y) then new[y * cv.w + x] = c end
    end
  end
  if sep then
    for k in pairs(new) do
      local x, y = k % cv.w, k // cv.w
      for _, d in ipairs(N4) do
        local nx, ny = x + d[1], y + d[2]
        local nk = ny * cv.w + nx
        if cv:inside(nx, ny) and not new[nk] and cv.p[nk] then cv.p[nk] = sep end
      end
    end
  end
  for k, c in pairs(new) do cv.p[k] = c end
end
-- tube (capsule) ombre comme un cylindre
local function capsule(cv, ax, ay, bx, by, r, ramp, sep)
  local vx, vy = bx - ax, by - ay
  local l2 = vx * vx + vy * vy
  part(cv, math.floor(math.min(ax, bx) - r - 1), math.floor(math.min(ay, by) - r - 1), math.ceil(math.max(ax, bx) + r + 1), math.ceil(math.max(ay, by) + r + 1), function(x, y)
    local px_, py_ = x + 0.5, y + 0.5
    local t = ((px_ - ax) * vx + (py_ - ay) * vy) / l2
    t = math.max(0, math.min(1, t))
    local dx, dy = px_ - (ax + vx * t), py_ - (ay + vy * t)
    local d2 = dx * dx + dy * dy
    if d2 > r * r then return nil end
    local nx, ny = dx / r, dy / r
    local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
    return ramp[lit(nx, ny, nz, #ramp)]
  end, sep)
end
local function ball(cv, cx, cy, r, ramp, sep)
  capsule(cv, cx, cy, cx + 0.001, cy, r, ramp, sep)
end

-- ------------------------------------------------------------------ murs
-- fond : 0 contour, 1..2 dessus, 3 ombre, 4..27 beton brut (panneaux de
-- coffrage de 60 x 12, trous de banche), 28..31 plinthe de beton peint.
local function panelTone(i, j) return hash(i, j, 3101) end
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return WALL[6] elseif y == 2 then return WALL[5] elseif y == 3 then return WALL[1] end
    if y == 28 then return WALL[5] elseif y >= 29 then return (y == 31) and WALL[1] or WALL[2] end
    local pi, pj = x // 60, (y - 4) // 12
    local u, v = x % 60, (y - 4) % 12
    if u == 0 or v == 11 then return WALL[2] end
    if u == 1 or v == 0 then return WALL[5] end
    -- trous de banche : 2x2, rebord clair en bas a droite
    if (u == 14 or u == 15 or u == 44 or u == 45) and (v == 5 or v == 6) then return WALL[1] end
    if (u == 16 or u == 46) and (v == 5 or v == 6) then return WALL[5] end
    local tone = panelTone(pi, pj)
    if hash(x, y, 3102) < 0.03 then return WALL[3] end
    return (tone < 0.5) and WALL[4] or WALL[3]
  elseif g == "bottom" then
    if d == 31 then return WALL[6] elseif d == 30 then return WALL[5] elseif d == 29 then return WALL[2] end
    return ((x % 60) == 0) and WALL[2] or WALL[4]
  else
    local left = (g == "left")
    if d <= 2 then return left and WALL[5] or WALL[6] end
    if d == 3 then return WALL[1] end
    if d == T - 1 then return WALL[2] end
    local v = (y - 4) % 60
    if v == 0 then return WALL[2] elseif v == 1 then return WALL[5] end
    if (v == 20 or v == 21 or v == 44 or v == 45) and (d == 17 or d == 18) then return WALL[1] end
    return left and WALL[4] or WALL[3]
  end
end, OUT, WALL[1])

-- ------------------------------------------------------------------ sol
-- beton lisse : grandes plages de ton a bords nets, joints scies tous les
-- 144 x 112, rares granulats ; bandes jaunes/noires du cadre, allee jaune.
local SX0, SX1, SY0, SY1 = 240, 400, 112, 272      -- axes du cadre (milieu des cases)
local function stripe(x, y)
  -- cadre : bande de 8 (axe - 4 .. axe + 3), hachures a 45 degres
  local onV = (x >= SX0 - 4 and x <= SX0 + 3) or (x >= SX1 - 4 and x <= SX1 + 3)
  local onH = (y >= SY0 - 4 and y <= SY0 + 3) or (y >= SY1 - 4 and y <= SY1 + 3)
  local inX = x >= SX0 - 4 and x <= SX1 + 3
  local inY = y >= SY0 - 4 and y <= SY1 + 3
  if (onV and inY) or (onH and inX) then
    if hash(x, y, 3201) < 0.04 then return nil end            -- peinture usee
    if ((x + y) // 5) % 2 == 0 then return YEL[3] end
    return BLK
  end
  -- allee : bande jaune unie de 6, de la porte au cadre
  local ax = doorX * T + 16
  if y > SY1 + 3 and x >= ax - 3 and x <= ax + 2 then
    if hash(x, y, 3202) < 0.05 then return nil end
    if x == ax - 3 then return YEL[4] elseif x == ax + 2 then return YEL[2] end
    return YEL[3]
  end
  return nil
end
R:paintFloor(function(x, y)
  local s = stripe(x, y)
  if s then return s end
  local u, v = (x - R.FX0) % 144, (y - R.FY0) % 112
  if u == 143 or v == 111 then return FL.seam end
  if u == 0 or v == 0 then return FL.lt end
  local n = vnoise(x, y, 64, 3203) + (vnoise(x, y, 17, 3204) - 0.5) * 0.12
  local col = FL.A
  if n > 0.72 then col = FL.B end
  local h = hash(x, y, 3205)
  if h < 0.010 then return FL.dk elseif h < 0.016 then return FL.pale end
  return col
end)

-- ------------------------------------------------------------------ decor a plat
R.cur = "flat"
-- place de parking du Kehrbot (vide : il s'est echappe) et sa base de charge
do
  local x0, y0, x1, y1 = 548, 184, 592, 226
  for x = x0, x1 do
    if ((x - x0) // 4) % 2 == 0 then R:dput(x, y0, YEL[3]); R:dput(x, y1, YEL[3]); R:dput(x, y0 + 1, YEL[2]); R:dput(x, y1 + 1, YEL[2]) end
  end
  for y = y0, y1 do
    if ((y - y0) // 4) % 2 == 0 then R:dput(x0, y, YEL[3]); R:dput(x0 + 1, y, YEL[2]) end
  end
  R:text(564, 199, "K", YEL[3])
  R:text(568, 199, "B", YEL[3])
  -- base de charge contre le mur de droite
  R:drect(593, 196, 606, 215, LINE)
  R:drect(594, 197, 606, 214, STEEL[2]); R:drect(594, 197, 606, 197, STEEL[3]); R:drect(594, 197, 594, 214, STEEL[3])
  R:drect(598, 201, 603, 210, STEEL[1])
  R:drect(595, 203, 596, 204, C("5ad06a")); R:dput(595, 203, C("b4f5b8"))   -- voyant vert
  R:drect(595, 209, 596, 210, STEEL[4])
  R:shade(R.shadow, 594, 216, 606, 217)
end
-- cable noir du bras robotique jusqu'a une boite de sol, protege-cable jaune
do
  local pts = { { 350, 214 }, { 380, 214 }, { 386, 218 }, { 386, 250 }, { 390, 256 }, { 460, 256 }, { 466, 262 }, { 466, 318 } }
  local CB = { C("1c1e22"), C("3a3d44") }
  for k = 1, #pts - 1 do
    local a, b = pts[k], pts[k + 1]
    local n = math.max(math.abs(b[1] - a[1]), math.abs(b[2] - a[2]))
    for s = 0, n do
      local x = math.floor(a[1] + (b[1] - a[1]) * s / n + 0.5)
      local y = math.floor(a[2] + (b[2] - a[2]) * s / n + 0.5)
      if b[2] == a[2] then R:dput(x, y, CB[2]); R:dput(x, y + 1, CB[1]) else R:dput(x, y, CB[2]); R:dput(x + 1, y, CB[1]) end
      R:shade(R.shadow, x + 1, y + 2, x + 2, y + 2)
    end
  end
  -- protege-cable a travers la bande jaune du cadre (x 396..403)
  R:drect(391, 250, 408, 262, LINE)
  for x = 392, 407 do
    for y = 251, 261 do
      local c = (((x - 392) // 3) % 2 == 0) and YEL[3] or BLK
      if y == 251 then c = (c == BLK) and C("4a4740") or YEL[4] end
      if y == 261 then c = (c == BLK) and C("1a1916") or YEL[1] end
      R:dput(x, y, c)
    end
  end
  R:shade(R.shadow2, 392, 263, 409, 264); R:shade(R.shadow2, 409, 252, 410, 264)
  -- boite de sol (trappe)
  R:drect(456, 318, 476, 334, LINE)
  R:drect(457, 319, 475, 333, STEEL[3]); R:drect(457, 319, 475, 319, STEEL[4]); R:drect(475, 320, 475, 333, STEEL[2])
  R:drect(460, 322, 472, 330, STEEL[2]); R:drect(461, 323, 471, 323, STEEL[1])
  for _, p in ipairs({ { 458, 320 }, { 474, 320 }, { 458, 332 }, { 474, 332 } }) do R:dput(p[1], p[2], STEEL[5]) end
end
-- traces de roues poussiereuses : le Kehrbot a quitte sa place et file vers
-- la porte (il s'est echappe)
do
  local TR = C("939490")
  local pts = { { 560, 212 }, { 520, 236 }, { 470, 290 }, { 420, 318 }, { 372, 330 }, { 348, 352 } }
  local function curve(t)
    local n = #pts - 1
    local k = math.min(n - 1, math.floor(t * n))
    local u = t * n - k
    local a, b = pts[k + 1], pts[k + 2]
    return a[1] + (b[1] - a[1]) * u, a[2] + (b[2] - a[2]) * u
  end
  for s = 0, 600 do
    local t = s / 600
    local x, y = curve(t)
    local x2, y2 = curve(math.min(1, t + 0.004))
    local dx, dy = x2 - x, y2 - y
    local l = math.max(0.001, math.sqrt(dx * dx + dy * dy))
    local nx, ny = -dy / l, dx / l
    for _, side in ipairs({ -6, 6 }) do
      local fx, fy = math.floor(x + nx * side + 0.5), math.floor(y + ny * side + 0.5)
      -- la trace s'efface en s'eloignant de la place de parking
      if hash(fx, fy, 3301) < 0.85 - t * 0.55 and ((s // 7) % 3 ~= 2) and not R.decor.p[fy * W + fx] then R:dput(fx, fy, TR) end
    end
  end
end
-- mires de calibration (damiers) collees au sol
do
  local function tag(x0, y0, rows)
    R:drect(x0, y0, x0 + 13, y0 + 13, C("f4f5f0"))
    R:drect(x0 + 13, y0 + 1, x0 + 13, y0 + 13, C("d6d8d2")); R:drect(x0 + 1, y0 + 13, x0 + 13, y0 + 13, C("d6d8d2"))
    R:drect(x0 + 2, y0 + 2, x0 + 11, y0 + 11, BLK)
    for j, row in ipairs(rows) do
      for i = 1, #row do
        if row:sub(i, i) == "#" then R:drect(x0 + 2 + i * 2, y0 + 2 + j * 2, x0 + 3 + i * 2, y0 + 3 + j * 2, C("f4f5f0")) end
      end
    end
    R:shade(R.shadow, x0 + 1, y0 + 14, x0 + 14, y0 + 14); R:shade(R.shadow, x0 + 14, y0 + 1, x0 + 14, y0 + 14)
  end
  tag(150, 236, { "#..", ".##", "#.#" })
  tag(486, 104, { ".#.", "#.#", "##." })
end
-- grille d'evacuation au sol
do
  local x0, y0 = 128, 322
  R:drect(x0, y0, x0 + 17, y0 + 11, STEEL[1])
  R:drect(x0 + 1, y0 + 1, x0 + 16, y0 + 10, STEEL[3])
  for x = x0 + 2, x0 + 15, 2 do R:drect(x, y0 + 2, x, y0 + 9, STEEL[1]) end
  R:drect(x0 + 1, y0 + 1, x0 + 16, y0 + 1, STEEL[4])
end
-- feuille tombee du tableau, deux vis, tache d'huile, croix de scotch
do
  R:stamp(236, 70, {
    "oooooooooo.",
    "oWWWWWWWWWo",
    "oWbbbWbbWWo",
    "oWWWWWWWWWo",
    "oWbbWbbbWWo",
    "oWWWWWWWWSo",
    "oWWbbbWWSSo",
    ".ooooooooo.",
  }, { o = C("8d8f94"), W = C("f4f5f0"), b = C("7e93c4"), S = C("d9dbd5") })
  R:shade(R.shadow, 238, 78, 247, 78); R:shade(R.shadow, 247, 72, 247, 77)
  R:stamp(180, 150, { "ow", "oo" }, { o = STEEL[2], w = STEEL[5] })
  R:stamp(510, 300, { "ow", "oo" }, { o = STEEL[2], w = STEEL[5] })
  for y = 336, 348 do
    for x = 520, 546 do
      local dx, dy = (x + 0.5 - 533) / 13, (y + 0.5 - 342) / 6
      local d = math.sqrt(dx * dx + dy * dy) + (vnoise(x, y, 4, 3206) - 0.5) * 0.5
      if d < 0.7 then R:dput(x, y, C("8e8e8a")) elseif d < 0.95 then R:dput(x, y, C("a2a29c")) end
    end
  end
  R:dput(527, 339, C("b6b7c2")); R:dput(528, 339, C("b8c2b2"))       -- reflet irise
  for k = -4, 4 do R:dput(96 + k, 200 + k, YEL[3]); R:dput(96 + k, 200 - k, YEL[3]) end
end

-- ------------------------------------------------------------------ mur du fond
R.cur = "wall_decor"
-- grande baie vitree (cases 7 a 12), paysage du campus
local BX0, BX1, BY0, BY1 = 232, 407, 5, 25
do
  R:drect(BX0 - 1, BY0 - 1, BX1 + 1, BY1 + 1, LINE)
  local mull = {}
  for k = 0, 4 do mull[BX0 + math.floor(k * (BX1 - BX0) / 4 + 0.5)] = true end
  for y = BY0, BY1 do
    for x = BX0, BX1 do
      local c
      if mull[x] or mull[x - 1] or y == BY0 or y == BY1 then
        c = (y == BY0) and JNT[4] or JNT[3]
        if mull[x - 1] and not mull[x] then c = JNT[2] end
      else
        -- ciel, nuage, lisiere d'arbres et pelouse du campus
        local sky = (y < BY0 + 7) and C("8fc0e0") or C("a9d2ea")
        c = sky
        local cl = (x - 300) / 16; local cy = (y - (BY0 + 5)) / 2.6
        if cl * cl + cy * cy < 1 or ((x - 314) / 10) ^ 2 + ((y - (BY0 + 4)) / 2.4) ^ 2 < 1 then c = C("eef6fa") end
        local tree = BY1 - 7 - math.floor(2.2 * (0.5 + 0.5 * math.sin(x * 0.21) * math.sin(x * 0.07 + 1)))
        if y >= tree then c = (y == tree) and C("5f9a4e") or C("477d3e") end
        if y >= BY1 - 3 then c = (y == BY1 - 3) and C("8ec067") or C("79ad58") end
        -- reflets en biais
        local dg = (x - BX0) - (y - BY0) * 1
        if dg % 44 == 6 or dg % 44 == 7 or dg % 44 == 10 then c = (c == C("477d3e") or c == C("5f9a4e")) and C("6fa85e") or C("d6ecf6") end
      end
      R:dput(x, y, c)
    end
  end
  -- appui de fenetre
  R:drect(BX0 - 3, BY1 + 1, BX1 + 3, BY1 + 2, LINE)
  R:drect(BX0 - 2, BY1 + 1, BX1 + 2, BY1 + 1, WALL[6])
  R:shade(R.wallShadow, BX1 + 2, BY0, BX1 + 3, BY1 + 3)
  -- tache de lumiere de la baie sur le sol, decalee vers la droite, coupee
  -- par les montants
  for y = R.FY0 + 1, R.FY0 + 44 do
    local s = (y - R.FY0) * 0.5
    for x = math.floor(BX0 + 2 + s), math.floor(BX1 - 2 + s) do
      local m = false
      for mx in pairs(mull) do if math.abs(x - s - mx) <= 1.5 then m = true end end
      if not m then R.sun[y * W + x] = true end
    end
  end
end
-- extincteur rouge (mur, a droite des caisses)
do
  R:stamp(80, 7, {
    "..oo...",
    ".oKKoo.",
    "..oKKKo",
    ".oooo.o",
    "oRRRRo.",
    "oWRRSo.",
    "oRRRSo.",
    "oRRRSo.",
    "oYYYYo.",
    "oRRRSo.",
    "oRRRSo.",
    "oRRRSo.",
    "oRRRSo.",
    "oRRRSo.",
    "oRRSSo.",
    ".oooo..",
  }, { o = LINE, K = JNT[2], R = C("c8302c"), W = C("f08878"), S = C("8e1e1e"), Y = C("f2e6c0") })
  R:shade(R.wallShadow, 86, 11, 87, 23)
end
-- affiche ACHTUNG (triangle jaune, bras robotique) et horloge
do
  local x0, y0, x1, y1 = 484, 5, 512, 26
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, C("f4f2e8")); R:drect(x1, y0 + 1, x1, y1, C("d8d5c8")); R:drect(x0 + 1, y1, x1, y1, C("d8d5c8"))
  -- triangle
  for j = 0, 11 do
    local half = j * 0.62
    for xx = math.floor(498 - half), math.floor(498 + half) do
      local edge = (xx <= math.floor(498 - half) + 1) or (xx >= math.floor(498 + half) - 1) or j >= 10
      R:dput(xx, y0 + 2 + j, edge and BLK or YEL[3])
    end
  end
  R:stamp(495, y0 + 6, { ".o..", ".oo.", "..o.", ".ooo" }, { o = BLK })   -- petit bras
  R:text(x0 + 1, y1 - 6, "ACHTUNG", C("c8302c"))
  R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 2)
  -- horloge
  R:stamp(522, 7, {
    "..ooooo..",
    ".oWWWWWo.",
    "oWWWkWWWo",
    "oWWWkWWWo",
    "oWWWkkkWo",
    "oWWWWWWWo",
    "oWWWWWWSo",
    ".oWWWWSo.",
    "..ooooo..",
  }, { o = LINE, W = C("f4f5f0"), k = BLK, S = C("cfd1cb") })
  R:shade(R.wallShadow, 531, 9, 532, 16)
  -- petit fanion allemand sur une ficelle
  R:dline(518, 20, 540, 20, C("7a746a"))
  for k, col in ipairs({ C("2a2826"), C("c8302c"), C("e8b92e") }) do
    local fx = 520 + (k - 1) * 7
    R:stamp(fx, 21, { "ccccc", ".ccc.", "..c.." }, { c = col })
  end
end

-- caisses de rangement empilees contre le mur (base 12 px dans la case)
R.cur = "contre_mur"
do
  local BOX = { C("2e4a5e"), C("3d627a"), C("51809c"), C("6f9db8") }
  local function crate(x0, y0, w, h, label)
    R:drect(x0 - 1, y0 - 1, x0 + w, y0 + h, LINE)
    R:drect(x0, y0, x0 + w - 1, y0 + 2, BOX[4])                   -- rebord
    R:drect(x0, y0 + 3, x0 + w - 1, y0 + h - 1, BOX[3])
    R:drect(x0 + w - 1, y0 + 3, x0 + w - 1, y0 + h - 1, BOX[2])
    R:drect(x0, y0 + h - 1, x0 + w - 1, y0 + h - 1, BOX[2])
    R:drect(x0, y0 + 3, x0 + w - 1, y0 + 3, BOX[1])
    R:drect(x0 + w // 2 - 4, y0 + 5, x0 + w // 2 + 3, y0 + 6, BOX[1])   -- poignee
    for x = x0 + 2, x0 + w - 3, 3 do R:dput(x, y0 + h - 3, BOX[2]) end
    if label then R:drect(x0 + 3, y0 + 8, x0 + 10, y0 + 10, C("f2eedd")); R:drect(x0 + 4, y0 + 9, x0 + 8, y0 + 9, C("8a8a8a")) end
  end
  crate(38, 30, 32, 14, true)
  crate(40, 17, 28, 13, false)
  crate(44, 8, 22, 9, false)
  R:castShadow(38, 20, 70, 44, 2)
end

-- ------------------------------------------------------------------ tableau blanc
R.cur = "whiteboard"
do
  local X0, Y0 = 97, 5
  local cv = px.canvas(126, 58)                   -- x 97..222, y 5..62
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- cadre alu, surface blanche
  Rc(99, 6, 220, 51, ALU[3]); Rc(99, 6, 220, 6, ALU[4]); Rc(99, 6, 99, 51, ALU[4]); Rc(220, 7, 220, 51, ALU[1]); Rc(100, 51, 220, 51, ALU[1])
  Rc(101, 8, 218, 48, C("f4f5f0"))
  Rc(218, 9, 218, 48, C("e1e3dd")); Rc(102, 48, 218, 48, C("e1e3dd"))
  -- auget a feutres
  Rc(100, 49, 219, 50, ALU[2]); Rc(100, 49, 219, 49, ALU[4])
  Rc(112, 47, 117, 48, C("2f55a4")); Rc(120, 47, 125, 48, C("c8343a")); Rc(128, 47, 131, 48, C("f4f5f0"))
  -- pieds a roulettes
  Rc(106, 52, 108, 58, ALU[2]); Rc(106, 52, 106, 58, ALU[3])
  Rc(211, 52, 213, 58, ALU[1]); Rc(211, 52, 211, 58, ALU[2])
  Rc(101, 58, 114, 59, ALU[2]); Rc(206, 58, 219, 59, ALU[1])
  Rc(102, 60, 103, 61, JNT[2]); Rc(112, 60, 113, 61, JNT[2]); Rc(207, 60, 208, 61, JNT[2]); Rc(217, 60, 218, 61, JNT[2])
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(99, 40, 220, 59, 2)
  -- formules (bleu), un point d'interrogation rouge
  local BLUE, RED, BK, GRN = C("2f55a4"), C("c8343a"), C("2b2d31"), C("2f8a4a")
  R:text(104, 11, "F=M*A", BLUE)
  R:text(104, 18, "T=J'F", BLUE)
  R:text(104, 25, "X=L1COS(Q)", BLUE)
  R:text(104, 32, "+L2COS(Q+P)", BLUE)
  R:text(104, 40, "=42?", RED)
  R:dline(103, 46, 122, 46, RED)
  -- robot dessine : tete carree, antenne, sourire, bras en l'air
  R:stamp(160, 11, {
    "....k.......",
    "...kgk......",
    "....k.......",
    ".kkkkkkk....",
    ".k.....k....",
    ".k.k.k.k....",
    ".k.....k....",
    ".k.kkk.k....",
    ".kkkkkkk....",
    "k..k.k..k...",
    ".kkkkkkkk...",
    "..k....k....",
    "..k....k....",
    ".kk....kk...",
  }, { k = BK, g = GRN })
  -- Kehrbot vu de dessus, qui fonce (fleches rouges), et un bras robotique
  R:stamp(178, 26, {
    "..kkkk..",
    ".k....k.",
    "k..gg..k",
    "k......k",
    ".k....k.",
    "..kkkk..",
  }, { k = BK, g = GRN })
  R:dline(187, 29, 197, 29, RED); R:dput(196, 28, RED); R:dput(196, 30, RED)
  R:dline(187, 32, 195, 35, RED)
  -- croquis de bras robotique : socle, deux segments, pince
  R:stamp(196, 10, {
    "....kk.....",
    "...k..k....",
    "..k....kkk.",
    ".k.k.....k.",
    "k...k...k.k",
    ".k...k.....",
    "..k...k....",
    "...k..k....",
    "....kkk....",
    "....k.k....",
    "...kkkkk...",
    "..kkkkkkk..",
  }, { k = BK })
  -- post-it jaune
  R:drect(203, 36, 214, 45, C("f2d94a")); R:drect(203, 36, 214, 36, C("f8e98a")); R:drect(214, 37, 214, 45, C("d8bc30"))
  R:drect(205, 39, 212, 39, C("7a6a20")); R:drect(205, 42, 210, 42, C("7a6a20"))
end

-- ------------------------------------------------------------------ vitrine (Kehrbot demonte)
R.cur = "vitrine"
do
  local X0, Y0 = 417, 3
  local cv = px.canvas(62, 60)                    -- x 417..478, y 3..62
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function P(x, y, c) cv:set(x - X0, y - Y0, c) end
  local FR = { JNT[1], JNT[2], JNT[3], JNT[4] }
  local KB = { C("7d858c"), C("a7aeb4"), C("d5dadd"), C("eef1f2") }
  -- chapeau, montants, socle
  Rc(418, 4, 477, 7, FR[3]); Rc(418, 4, 477, 4, FR[4])
  Rc(418, 8, 420, 49, FR[3]); Rc(418, 8, 418, 49, FR[4]); Rc(475, 8, 477, 49, FR[2])
  Rc(418, 50, 477, 61, FR[2]); Rc(418, 50, 477, 50, FR[3]); Rc(418, 61, 477, 61, FR[1])
  Rc(441, 53, 454, 57, C("c9a94a")); Rc(441, 53, 454, 53, C("e8cf7a"))       -- plaque de laiton
  Rc(443, 55, 452, 55, C("7a6424"))
  -- fond de la vitrine (gris bleute), etagere de verre
  Rc(421, 8, 474, 49, C("c9d3d8"))
  Rc(421, 8, 474, 9, C("aab6bd"))
  Rc(421, 27, 474, 28, GLASS[3]); Rc(421, 29, 474, 29, GLASS[1])
  Rc(421, 48, 474, 49, C("aab6bd"))
  -- en haut : le couvercle du Kehrbot, pose de chant, voyant vert
  for y = 10, 26 do
    for x = 430, 464 do
      local dx, dy = (x + 0.5 - 447) / 16.5, (y + 0.5 - 18) / 8.2
      local d = dx * dx + dy * dy
      if d <= 1 then
        local c = KB[3]
        if dy < -0.55 or dx < -0.8 then c = KB[4] elseif dy > 0.6 or dx > 0.8 then c = KB[2] end
        if d > 0.86 then c = KB[1] end
        P(x, y, c)
      end
    end
  end
  Rc(440, 15, 454, 15, KB[2])                         -- pare-chocs
  Rc(444, 18, 449, 20, C("2b2d31")); Rc(445, 18, 446, 19, C("5ad06a")); P(445, 18, C("b4f5b8"))   -- capteur
  Rc(438, 22, 441, 22, KB[1]); Rc(453, 22, 456, 22, KB[1])
  -- en bas : le chassis ouvert (carte verte, fils), une roue, une brosse
  for y = 34, 47 do
    for x = 424, 458 do
      local dx, dy = (x + 0.5 - 441) / 17, (y + 0.5 - 41) / 6.5
      local d = dx * dx + dy * dy
      if d <= 1 then
        local c = KB[2]
        if dy > 0.35 then c = KB[1] end
        if dy < -0.2 and d < 0.62 then c = C("3a3f45") end              -- interieur ouvert
        if d > 0.88 and dy < 0 then c = KB[4] end
        P(x, y, c)
      end
    end
  end
  Rc(435, 37, 446, 39, C("2f7a3e")); Rc(436, 37, 445, 37, C("4fa05a"))   -- carte electronique
  P(438, 38, C("e8cf7a")); P(442, 38, C("e8cf7a"))
  P(447, 38, C("c8302c")); P(448, 37, C("c8302c")); P(449, 36, C("c8302c")); P(450, 36, C("c8302c"))   -- fils
  P(447, 39, C("e8b92e")); P(448, 39, C("e8b92e")); P(449, 40, C("e8b92e"))
  -- roue et brosse laterale
  Rc(462, 39, 467, 46, C("2b2d31")); Rc(463, 40, 466, 45, C("50565e")); Rc(464, 42, 465, 43, KB[3])
  R:piece(cv, X0, Y0, LINE)
  for k, a in ipairs({ { 0, -3 }, { 3, 0 }, { -3, 1 }, { 2, 3 }, { -2, -2 } }) do
    R:dline(470, 44, 470 + a[1], 44 + a[2], (k % 2 == 0) and C("3a5ab0") or C("5a7ad0"))
  end
  R:dput(470, 44, C("2b2d31"))
  -- vis eparpillees
  R:dput(459, 46, KB[4]); R:dput(426, 46, KB[4]); R:dput(461, 25, KB[4])
  -- reflets sur la vitre
  for s = 0, 7 do R:dput(424 + s, 20 - s, GLASS[4]); R:dput(426 + s, 20 - s, GLASS[3]) end
  for s = 0, 5 do R:dput(462 + s, 45 - s, GLASS[4]) end
  R:castShadow(418, 40, 477, 61, 2)
end

-- ------------------------------------------------------------------ imprimante 3D sur son etabli
R.cur = "imprimante"
do
  local X0, Y0 = 545, 3
  local cv = px.canvas(62, 60)                    -- x 545..606, y 3..62
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local WOOD = { C("5a4028"), C("7a5a38"), C("9c7a4c"), C("b89660"), C("d0b07a") }
  -- etabli : plateau de hetre, facade a tiroirs gris
  Rc(546, 36, 605, 43, WOOD[4]); Rc(546, 36, 605, 36, WOOD[5]); Rc(605, 37, 605, 43, WOOD[3])
  Rc(546, 44, 605, 45, WOOD[2])
  Rc(547, 46, 604, 61, STEEL[3]); Rc(547, 46, 547, 61, STEEL[4]); Rc(604, 46, 604, 61, STEEL[2])
  Rc(548, 53, 603, 53, STEEL[1]); Rc(575, 47, 575, 61, STEEL[1])
  Rc(558, 49, 564, 50, STEEL[5]); Rc(586, 49, 592, 50, STEEL[5]); Rc(558, 56, 564, 57, STEEL[5]); Rc(586, 56, 592, 57, STEEL[5])
  Rc(547, 61, 604, 61, STEEL[1])
  -- l'imprimante : caisson noir a vitres fumees
  Rc(551, 6, 585, 39, JNT[2]); Rc(551, 6, 585, 6, JNT[4]); Rc(551, 6, 551, 39, JNT[3]); Rc(585, 7, 585, 39, JNT[1])
  Rc(554, 9, 582, 33, C("4a5a66")); Rc(554, 9, 582, 10, C("5d707d"))
  -- portique, buse, plateau, piece en cours (un petit robot orange)
  Rc(554, 15, 582, 16, STEEL[3]); Rc(554, 15, 582, 15, STEEL[4])
  Rc(566, 13, 571, 19, STEEL[4]); Rc(566, 13, 571, 13, STEEL[5]); Rc(571, 14, 571, 19, STEEL[2])
  Rc(568, 20, 569, 21, C("e8b92e"))
  Rc(557, 31, 580, 32, STEEL[4]); Rc(557, 33, 580, 33, STEEL[2])
  Rc(565, 25, 572, 30, ORG[3]); Rc(565, 25, 572, 25, ORG[4]); Rc(572, 26, 572, 30, ORG[2])
  Rc(567, 22, 570, 24, ORG[4]); Rc(568, 22, 568, 22, ORG[5])
  cv:set(567 - X0, 27 - Y0, ORG[1]); cv:set(570 - X0, 27 - Y0, ORG[1])
  -- reflet de la vitre
  for s = 0, 6 do cv:set(556 + s - X0, 22 - s - Y0, C("7f97a6")) end
  -- ecran de controle et bouton
  Rc(554, 35, 562, 38, C("1d2632")); Rc(555, 36, 561, 36, C("5ab0e0")); Rc(555, 37, 558, 37, C("5ad06a"))
  Rc(578, 36, 580, 38, STEEL[4])
  -- bobine de filament bleu canard sur son support
  Rc(590, 15, 591, 35, STEEL[2])
  for y = 16, 34 do
    for x = 588, 603 do
      local dx, dy = (x + 0.5 - 596) / 6, (y + 0.5 - 25) / 9
      local d = dx * dx + dy * dy
      if d <= 1 then
        local c = C("1f8a8a")
        if d > 0.7 then c = (dx < 0) and C("2fb0ae") or C("126262") end
        if d < 0.12 then c = STEEL[2] end
        cv:set(x - X0, y - Y0, c)
      end
    end
  end
  cv:set(593 - X0, 20 - Y0, C("8ae0dc"))
  -- fil vers l'imprimante
  for s = 0, 5 do cv:set(587 - s - X0, 12 - Y0 + (s // 3), C("1f8a8a")) end
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(546, 40, 605, 61, 2)
end

-- ------------------------------------------------------------------ cafetiere allemande
R.cur = "cafetiere"
do
  local X0, Y0 = 32, 264
  local cv = px.canvas(32, 56)                    -- x 32..63, y 264..319
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function P(x, y, c) cv:set(x - X0, y - Y0, c) end
  -- petit meuble bas : dessus stratifie, facade grise
  Rc(33, 287, 62, 294, C("d8d4c8")); Rc(33, 287, 62, 287, C("ebe7dc")); Rc(62, 288, 62, 294, C("bab6aa"))
  Rc(33, 295, 62, 296, C("9d998e"))
  Rc(34, 297, 61, 317, STEEL[3]); Rc(34, 297, 34, 317, STEEL[4]); Rc(61, 297, 61, 317, STEEL[2])
  Rc(47, 297, 47, 317, STEEL[1]); Rc(43, 305, 45, 306, STEEL[5]); Rc(49, 305, 51, 306, STEEL[5])
  Rc(34, 317, 61, 317, STEEL[1])
  -- la cafetiere a filtre : corps noir, reservoir, verseuse en verre
  Rc(36, 268, 50, 272, JNT[2]); Rc(36, 268, 50, 268, JNT[4])                 -- couvercle
  Rc(36, 273, 39, 292, JNT[2]); Rc(36, 273, 36, 292, JNT[3])                 -- colonne
  Rc(40, 273, 50, 276, JNT[3]); Rc(40, 276, 50, 276, JNT[1])                 -- porte-filtre
  Rc(36, 290, 51, 292, JNT[2]); Rc(36, 290, 51, 290, JNT[3])                 -- plaque chauffante
  Rc(37, 286, 38, 286, C("e84a3a"))                                          -- voyant rouge
  -- verseuse : verre, cafe, poignee
  Rc(41, 279, 49, 289, GLASS[3]); Rc(41, 279, 49, 279, GLASS[4])
  Rc(42, 284, 48, 289, C("4a2a18")); Rc(42, 284, 48, 284, C("6e4228"))
  P(42, 280, GLASS[4]); P(42, 281, GLASS[4])
  Rc(50, 281, 51, 287, JNT[2])
  -- deux tasses et une boite a sous
  Rc(53, 282, 57, 287, C("f4f5f0")); Rc(53, 282, 57, 282, C("fbfbf7")); Rc(57, 283, 57, 287, C("d0d2cc")); Rc(54, 283, 56, 283, C("4a2a18"))
  Rc(58, 283, 58, 285, C("f4f5f0"))
  Rc(54, 289, 58, 293, C("c8302c")); Rc(54, 289, 58, 289, C("e8625a")); Rc(58, 290, 58, 293, C("8e1e1e"))
  Rc(55, 291, 57, 291, C("2b2d31"))
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(33, 290, 62, 318, 3)
  -- vapeur figee au-dessus de la verseuse (sans contour)
  R.cur = "cafetiere"
  R:dput(44, 263, C("dfe3e4")); R:dput(45, 262, C("dfe3e4")); R:dput(44, 261, C("dfe3e4"))
end

-- ------------------------------------------------------------------ bras robotique
R.cur = "robot"
do
  local X0, Y0 = 272, 128
  local cv = px.canvas(96, 100)                   -- x 272..367, y 128..227
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function L_(x) return x - X0 end
  -- socle d'acier boulonne (dessus, puis face avant a hachures)
  Rc(290, 170, 349, 213, STEEL[3]); Rc(290, 170, 349, 170, STEEL[4]); Rc(290, 170, 290, 213, STEEL[4]); Rc(349, 171, 349, 213, STEEL[2])
  Rc(292, 172, 347, 172, STEEL[5])
  -- rainures du socle
  for y = 176, 210, 6 do Rc(292, y, 347, y, STEEL[2]) end
  for _, b in ipairs({ { 293, 174 }, { 345, 174 }, { 293, 209 }, { 345, 209 } }) do Rc(b[1], b[2], b[1] + 1, b[2] + 1, STEEL[5]); Rc(b[1] + 1, b[2] + 1, b[1] + 1, b[2] + 1, STEEL[1]) end
  for x = 290, 349 do
    for y = 214, 221 do
      local c = ((((x + y) // 4) % 2) == 0) and YEL[3] or BLK
      if y == 221 then c = (c == BLK) and C("1a1916") or YEL[1] end
      Rc(x, y, x, y, c)
    end
  end
  -- tourelle orange (cylindre)
  local tcx, tcy, trx, try, th = 320, 192, 15, 7, 11
  part(cv, L_(tcx - trx - 1), tcy - try - 1 - Y0, L_(tcx + trx + 1), tcy + th + try + 1 - Y0, function(x, y)
    local wx, wy = x + X0 + 0.5, y + Y0 + 0.5
    local u = (wx - tcx) / trx
    if math.abs(u) > 1 then return nil end
    local e = try * math.sqrt(1 - u * u)
    if wy >= tcy - e and wy <= tcy + e then
      -- dessus
      local v = (wy - tcy) / try
      if u * u + v * v > 0.72 then return (u + v < 0) and ORG[5] or ORG[3] end
      return ORG[4]
    elseif wy > tcy + e and wy <= tcy + th + e then
      local nz = math.sqrt(math.max(0, 1 - u * u))
      local c = ORG[lit(u, 0.1, nz, 5)]
      if wy > tcy + th + e - 2 then c = ORG[2] end
      return c
    end
    return nil
  end, JNT[1])
  -- epaule, bras, coude, avant-bras, poignet, pince
  ball(cv, L_(318), 184 - Y0, 11.5, ORG, JNT[1])
  capsule(cv, L_(316), 180 - Y0, L_(302), 148 - Y0, 8, ORG, JNT[1])
  capsule(cv, L_(302), 148 - Y0, L_(339), 159 - Y0, 6.5, ORG, JNT[1])
  ball(cv, L_(302), 148 - Y0, 8, JNT, JNT[1])
  ball(cv, L_(340), 161 - Y0, 5.5, JNT, JNT[1])
  capsule(cv, L_(341), 165 - Y0, L_(342), 171 - Y0, 3, STEEL, JNT[1])
  -- moyeu de l'epaule, disque du coude
  Rc(314, 180, 320, 186, JNT[3]); Rc(314, 180, 320, 180, JNT[4]); Rc(320, 181, 320, 186, JNT[2])
  Rc(300, 146, 304, 150, STEEL[4]); Rc(300, 146, 300, 146, STEEL[5]); Rc(304, 147, 304, 150, STEEL[2])
  -- cable noir le long du bras
  for s = 0, 22 do Rc(313 - s // 2 + 3, 175 - s, 313 - s // 2 + 3, 175 - s, JNT[1]) end
  -- pince (deux doigts) qui tient un bretzel
  Rc(337, 172, 339, 177, JNT[2]); Rc(337, 172, 337, 177, JNT[4])
  Rc(345, 172, 347, 177, JNT[2]); Rc(347, 172, 347, 177, JNT[1])
  Rc(337, 171, 347, 172, JNT[3]); Rc(337, 171, 347, 171, JNT[4])
  local BR = { C("6a3a16"), C("9a5a24"), C("c07a34"), C("dc9c52") }
  cv:stamp(L_(335), 176 - Y0, {
    ".bbbb.bbbb.",
    "bcddcbcddcb",
    "bc..cbc..cb",
    "bdc.bcb.cdb",
    ".bcccbcccb.",
    "..bcbbbcb..",
    "...b...b...",
  }, { b = BR[1], c = BR[3], d = BR[4] })
  cv:set(L_(337), 177 - Y0, C("f8f4ea")); cv:set(L_(343), 177 - Y0, C("f8f4ea")); cv:set(L_(340), 180 - Y0, C("f8f4ea"))
  -- pastille d'avertissement sur la tourelle
  cv:stamp(L_(324), 197 - Y0, { "..o..", ".oyo.", "oyoyo", "ooooo" }, { o = BLK, y = YEL[3] })
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(290, 186, 349, 221, 3)
  -- ombre du bras sur le socle et le sol, vers le bas a droite
  R:shade(R.shadow, 350, 170, 356, 185)
end

-- ------------------------------------------------------------------ ombres des murs, porte
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = WALL[4], postLt = WALL[6], postDk = WALL[2],
  dark = C("24272b"), dark2 = C("1b1d20"),
  outside = function(x, y, k)                 -- dalles de beton du campus
    if k == 0 then return C("24272b") end
    local u = (x + ((y // 3) % 2) * 5) % 10
    return (u == 0 or y % 3 == 2) and C("7e7f7a") or ((k == 1) and C("a3a49e") or C("b0b1ab"))
  end,
})

R:finish({
  sunK = 1.08,
  furniture = {
    { name = "robot", kind = Tl.RobotArm, tol = 12, over = 26 },
    { name = "whiteboard", kind = Tl.Whiteboard, tol = 16, over = 2, overWall = true },
    { name = "vitrine", kind = Tl.DisplayCase, tol = 16, over = 2, overWall = true },
    { name = "imprimante", kind = Tl.Printer3D, tol = 16, over = 2, overWall = true },
    { name = "cafetiere", kind = Tl.CoffeeMaker, tol = 18, over = 30 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat", "contre_mur" },
  taps = {
    { "tableau", "whiteboard" }, { "vitrine", "vitrine" }, { "imprimante", "imprimante" }, { "cafetiere", "cafetiere" },
    { "robotArm", "robot" },
  },
  free = { "spawn", "christofSpot" },
  zooms = {
    { "bras", 250, 100, 180, 140 },
    { "tableau", 90, 0, 140, 70 },
    { "vitrine", 400, 0, 220, 70 },
    { "cafe", 20, 240, 110, 100 },
    { "caisses", 20, 0, 90, 60 },
    { "parking", 500, 170, 140, 90 },
    { "porte", 260, 330, 150, 86 },
  },
})
end)
