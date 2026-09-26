-- @livrable
-- "Devoir surveille" : la salle de DST de math d'ESIGELEC (Normandie), en
-- vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre devoir
--
-- 384x288 : 12x9 cases de 32. Murs creme, grand tableau vert au mur du fond
-- (sujet du DST a la craie, triangle, courbe), horloge, carte du monde,
-- affiche de Pythagore ; sol en dalles de lino ; estrade de bois sous le
-- bureau du prof (case (6,2)) ; huit pupitres avec leur chaise, en deux
-- rangees de part et d'autre de l'allee centrale. Sur le bureau : une pile
-- de copies, un stylo rouge, un pot a crayons, une pomme. Le DST de math de
-- ChatChoux n'est pas peint a part : c'est un objet du Sac, ramasse au tap
-- sur le bureau (Game.ts::handleTap).
--
-- Grille recalculee comme DevoirSurveilleInterior.ts, comparee a
-- grille_devoir_surveille.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts devoirSurveille > assets-src/cartes/devoir_surveille/grille_devoir_surveille.json"
-- a refaire si DevoirSurveilleInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "devoirSurveille", file = "devoir_surveille", TW = 12, TH = 9, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.Wall end)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(doorX, 2, Tl.TeacherDesk)
for _, y in ipairs({ 4, 6 }) do for _, x in ipairs({ 3, 5, 7, 9 }) do R:set(x, y, Tl.Desk) end end
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  deskPickup = { (doorX + 0.5) * T, 2.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("2e2620")
local LINE = C("2a211c")
local P = {
  capDk = C("6b5d4a"), cap = C("7e6f59"), capLt = C("968670"), miter = C("4e4235"),
  wDk = C("cbbd96"), wBase = C("e6dab7"), wLt = C("f2e9cf"),
  lBase = C("d8cba6"), lDk = C("c6b890"), lLt = C("e2d6b4"),
  rBase = C("e6dab7"), rDk = C("d3c6a0"), rLt = C("f0e6c9"),
  board = C("8a6a48"), boardLt = C("a8845c"), boardDk = C("5e4630"),
  -- lino gris vert
  lnA = C("b9c1b3"), lnB = C("b1b9ab"), lnSeam = C("99a294"), lnLt = C("c6cdc0"), lnSp = C("a6ae9f"),
}
local WOOD = { C("5a3a20"), C("7a5230"), C("9a6c40"), C("b98a55"), C("d0a26a") }

-- ------------------------------------------------------------------ murs
-- fond : 0 contour, 1..2 dessus, 3 ombre, 4..27 platre creme, 28 cimaise,
-- 29..31 plinthe de bois.
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap elseif y == 3 then return P.wDk end
    if y == 28 then return P.wDk end
    if y >= 29 then return (y == 29) and P.boardLt or ((y == 31) and P.boardDk or P.board) end
    return P.wBase
  elseif g == "bottom" then
    if d == 31 then return P.capLt elseif d == 30 then return P.cap elseif d == 29 then return P.capDk end
    return ((x % 48) == 0) and P.wDk or P.wBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d >= T - 3 then return (d == T - 3) and P.boardLt or ((d == T - 1) and P.boardDk or P.board) end
    if (y % 48) == 30 then return left and P.lDk or P.rDk end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ lino
R:paintFloor(function(x, y)
  local u, v = x % 16, y % 16
  if u == 15 or v == 15 then return P.lnSeam end
  if u == 0 or v == 0 then return P.lnLt end
  local col = (((x // 16) + (y // 16)) % 2 == 0) and P.lnA or P.lnB
  if hash(x, y, 701) < 0.03 then col = P.lnSp end
  return col
end)

-- ------------------------------------------------------------------ decor
-- estrade de bois sous le bureau du prof (a plat : une marche de 3 px) ------
R.cur = "flat"
do
  local x0, x1, y0, y1 = 136, 279, R.FY0, 104
  for y = y0, y1 + 3 do
    for x = x0, x1 do
      local c
      if y > y1 then c = (y == y1 + 1) and WOOD[2] or WOOD[1]
      elseif x == x0 or x == x1 then c = (x == x0) and WOOD[5] or WOOD[2]
      else
        local r = (y - y0) % 12
        local off = math.floor(hash((y - y0) // 12, 1, 710) * 60)
        local u = (x + off) % 72
        c = (r == 11 or u == 0) and WOOD[2] or WOOD[4]
        if r == 0 then c = WOOD[5] end
        if c == WOOD[4] and hash((x + y * 5) // 9, y, 711) < 0.07 then c = WOOD[3] end
        if y == y1 then c = WOOD[5] end
      end
      R:S(x, y, c)
    end
  end
  R:shade(R.shadow2, x0 + 2, y1 + 4, x1 + 1, y1 + 5)
  R:shade(R.shadow2, x1 + 1, y0 + 2, x1 + 2, y1 + 5)
end

-- mur du fond : tableau, horloge, carte du monde, affiche -------------------
R.cur = "wall_decor"
local CHALK = C("e8efe6")
do
  -- tableau vert, cadre de bois, auget et craies
  local bx0, bx1, by0, by1 = 128, 287, 5, 25
  R:drect(bx0 - 1, by0 - 1, bx1 + 1, by1 + 1, LINE)
  R:drect(bx0, by0, bx1, by1, WOOD[3]); R:drect(bx0, by0, bx1, by0, WOOD[4]); R:drect(bx1, by0, bx1, by1, WOOD[2])
  local G = { C("26402f"), C("2f4d39"), C("3a5b45"), C("4d705a") }
  for y = by0 + 2, by1 - 2 do
    for x = bx0 + 2, bx1 - 2 do
      local c = G[2]
      local n = px.vnoise(x, y, 11, 712)
      if n > 0.72 then c = G[3] elseif n < 0.2 then c = G[1] end
      R:dput(x, y, c)
    end
  end
  -- le sujet a la craie
  R:text(bx0 + 5, by0 + 3, "DST DE MATHS", CHALK)
  R:drect(bx0 + 5, by0 + 9, bx0 + 50, by0 + 9, G[4])
  R:text(bx0 + 5, by0 + 11, "F(X)=X", CHALK)
  R:stamp(bx0 + 26, by0 + 10, { "##.", "..#", ".#.", "###" }, { ["#"] = CHALK })    -- exposant 2
  R:text(bx0 + 30, by0 + 11, "+1", CHALK)
  -- triangle rectangle
  local tx0, ty1 = bx0 + 66, by1 - 3
  R:dline(tx0, ty1, tx0 + 22, ty1, CHALK); R:dline(tx0, ty1, tx0, ty1 - 13, CHALK); R:dline(tx0, ty1 - 13, tx0 + 22, ty1, CHALK)
  R:drect(tx0 + 1, ty1 - 3, tx0 + 3, ty1 - 3, CHALK); R:drect(tx0 + 3, ty1 - 2, tx0 + 3, ty1 - 1, CHALK)
  -- courbe (parabole) et ses axes
  local ax, ay = bx0 + 108, by1 - 4
  R:dline(ax - 16, ay, ax + 18, ay, G[4]); R:dline(ax, ay + 2, ax, by0 + 3, G[4])
  for k = -14, 14 do
    local yy = math.floor(ay - (k * k) / 14 + 0.5)
    if yy >= by0 + 3 then R:dput(ax + k, yy, CHALK) end
  end
  R:text(bx1 - 16, by0 + 3, "?", CHALK); R:text(bx1 - 11, by0 + 3, "!", CHALK)
  -- traces d'effacement
  for x = bx0 + 60, bx0 + 95 do if hash(x, 1, 713) < 0.5 then R:dput(x, by0 + 4, G[3]) end end
  -- auget, craies et brosse
  R:drect(bx0 - 2, by1 + 1, bx1 + 2, by1 + 3, LINE)
  R:drect(bx0 - 1, by1 + 1, bx1 + 1, by1 + 2, WOOD[4]); R:drect(bx0 - 1, by1 + 2, bx1 + 1, by1 + 2, WOOD[2])
  R:drect(bx0 + 20, by1, bx0 + 24, by1, CHALK); R:drect(bx0 + 30, by1, bx0 + 33, by1, C("f2b3c4"))
  R:drect(bx1 - 30, by1 - 2, bx1 - 20, by1, LINE); R:drect(bx1 - 29, by1 - 1, bx1 - 21, by1 - 1, C("c99a5f")); R:drect(bx1 - 29, by1, bx1 - 21, by1, C("6f6f78"))
  R:shade(R.wallShadow, bx1 + 2, by0 + 1, bx1 + 3, by1 + 4); R:shade(R.wallShadow, bx0 + 1, by1 + 4, bx1 + 3, by1 + 4)

  -- horloge
  local cx, cy = 312, 13
  for y = cy - 8, cy + 8 do
    for x = cx - 8, cx + 8 do
      local dx, dy = x + 0.5 - cx, y + 0.5 - cy
      local r = math.sqrt(dx * dx + dy * dy)
      if r <= 6.4 then R:dput(x, y, (r > 5.4) and C("3a3a44") or ((dx > 2 and dy > 2 and r > 4) and C("e2ddd0") or C("fbf8ef")))
      elseif r <= 7.5 then R:dput(x, y, LINE) end
    end
  end
  R:drect(cx, cy - 4, cx, cy, LINE); R:drect(cx - 3, cy, cx, cy, LINE); R:dput(cx + 2, cy + 2, C("c0392b"))
  R:shade(R.wallShadow, cx + 7, cy - 4, cx + 8, cy + 6)

  -- affiche de Pythagore
  local ax0 = 330
  R:drect(ax0 - 1, 5, ax0 + 30, 25, LINE)
  R:drect(ax0, 6, ax0 + 29, 24, C("fbf8ef")); R:drect(ax0 + 29, 7, ax0 + 29, 24, C("d9d2c0"))
  R:dline(ax0 + 5, 19, ax0 + 17, 19, C("2f6fb0")); R:dline(ax0 + 5, 19, ax0 + 5, 10, C("2f6fb0")); R:dline(ax0 + 5, 10, ax0 + 17, 19, C("2f6fb0"))
  R:drect(ax0 + 19, 9, ax0 + 25, 11, C("e2523f")); R:drect(ax0 + 19, 13, ax0 + 25, 15, C("f6d86a")); R:drect(ax0 + 19, 17, ax0 + 25, 19, C("3f8a3b"))
  R:drect(ax0 + 3, 22, ax0 + 26, 22, C("8a8a96"))
  R:shade(R.wallShadow, ax0 + 31, 7, ax0 + 32, 26)

  -- carte du monde
  local mx0, mx1, my0, my1 = 44, 108, 6, 24
  R:drect(mx0 - 1, my0 - 1, mx1 + 1, my1 + 1, LINE)
  R:drect(mx0, my0, mx1, my1, C("7fb2d9")); R:drect(mx0, my0, mx1, my0, C("a3cbe8"))
  for y = my0 + 1, my1 - 1 do
    for x = mx0 + 1, mx1 - 1 do
      local n = px.vnoise(x, y * 1.4, 9, 714)
      if n > 0.6 then R:dput(x, y, (n > 0.78) and C("8fc27a") or C("6ea85a")) end
    end
  end
  R:drect(mx1 - 1, my0 + 1, mx1 - 1, my1, C("5a8fb8"))
  R:shade(R.wallShadow, mx1 + 2, my0 + 1, mx1 + 3, my1 + 2); R:shade(R.wallShadow, mx0 + 1, my1 + 2, mx1 + 3, my1 + 2)
end

-- bureau du prof (case (6,2) : x 192..223, y 64..95) -------------------------
R.cur = "desk"
do
  local X0, Y0 = 181, 52
  local cv = px.canvas(54, 46)                   -- x 181..234, y 52..97
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- dossier du fauteuil du prof, qui depasse derriere le bureau
  local CHAIR = { C("24262b"), C("33363d"), C("474b54") }
  Rc(199, 52, 216, 65, CHAIR[2]); Rc(199, 52, 216, 52, CHAIR[3]); Rc(199, 52, 199, 65, CHAIR[3]); Rc(216, 53, 216, 65, CHAIR[1])
  cv:set(199 - X0, 52 - Y0, nil); cv:set(216 - X0, 52 - Y0, nil)
  -- plateau
  Rc(181, 64, 234, 83, WOOD[4]); Rc(181, 64, 234, 64, WOOD[5]); Rc(181, 64, 181, 83, WOOD[5]); Rc(234, 65, 234, 83, WOOD[3])
  for y = 67, 81, 5 do for x = 184, 231 do if hash(x // 6, y, 720) < 0.3 then cv:set(x - X0, y - Y0, WOOD[3]) end end end
  -- face avant (voile de fond) et pieds
  Rc(181, 84, 234, 94, WOOD[2]); Rc(181, 84, 234, 84, WOOD[3]); Rc(181, 94, 234, 94, WOOD[1])
  for x = 186, 230, 8 do Rc(x, 86, x, 92, WOOD[1]) end
  Rc(182, 95, 185, 97, WOOD[1]); Rc(230, 95, 233, 97, WOOD[1])
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(181, 64, 234, 97, 3)
  -- pile de copies (feuilles decalees), stylo rouge, pot a crayons, pomme
  for k = 0, 3 do
    local ox, oy = 186 + (k % 2), 67 + k
    R:drect(ox - 1, oy - 1, ox + 15, oy + 10, LINE)
    R:drect(ox, oy, ox + 14, oy + 9, C("fbf8ef")); R:drect(ox, oy + 9, ox + 14, oy + 9, C("d9d2c0"))
  end
  for yy = 73, 78, 2 do R:drect(189, yy, 197, yy, C("8a8a96")) end
  R:drect(188, 72, 193, 72, C("3f5fa8"))
  R:dline(204, 77, 212, 73, C("c0392b")); R:dline(204, 78, 212, 74, C("8e2620"))
  R:stamp(219, 63, {
    ".r.y.b.",
    ".r.y.b.",
    "ooooooo",
    "oWWWWWo",
    "oWWWWWo",
    "oWWWWSo",
    ".ooooo.",
  }, { o = LINE, W = C("6f95c8"), S = C("4a6b9c"), r = C("c0392b"), y = C("f6d34a"), b = C("2f6fb0") })
  R:stamp(222, 73, {
    "..g.",
    ".oGo",
    "oRRRo",
    "oRrRo",
    "oRRdo",
    ".ooo.",
  }, { o = LINE, g = C("5a3a20"), G = C("3f8a3b"), R = C("c8392e"), r = C("f08070"), d = C("8e2620") })
end

-- pupitres d'eleves et leur chaise -------------------------------------------
local DESKTOP = { C("7a5a32"), C("9a7442"), C("b88f58"), C("d0aa70") }
local METAL = { C("4d5058"), C("6f737c") }
local SEAT = { C("2c4f7a"), C("3b679a"), C("5584ba") }
local function pupitre(tx, ty, k)
  R.cur = "pupitre"
  local x0, y0 = tx * T, ty * T
  local cv = px.canvas(30, 30)
  -- chaise (derriere le pupitre vu d'en haut : l'eleve regarde le tableau)
  cv:rect(7, 17, 22, 23, SEAT[2]); cv:rect(7, 17, 22, 17, SEAT[3])
  cv:rect(6, 24, 23, 28, SEAT[1]); cv:rect(6, 24, 23, 24, SEAT[3]); cv:rect(6, 25, 6, 28, SEAT[2])
  cv:rect(8, 29, 9, 29, METAL[1]); cv:rect(20, 29, 21, 29, METAL[1])
  -- pupitre : plateau et pieds de metal
  cv:rect(0, 1, 29, 12, DESKTOP[3]); cv:rect(0, 1, 29, 1, DESKTOP[4]); cv:rect(0, 1, 0, 12, DESKTOP[4]); cv:rect(29, 2, 29, 12, DESKTOP[2])
  cv:rect(0, 13, 29, 14, DESKTOP[1])
  cv:rect(1, 15, 2, 17, METAL[2]); cv:rect(27, 15, 28, 17, METAL[1])
  R:piece(cv, x0 + 1, y0 + 1, LINE)
  R:castShadow(x0 + 1, y0 + 2, x0 + 30, y0 + 30, 2)
  -- affaires sur le plateau, differentes d'un pupitre a l'autre
  local ox, oy = x0 + 1, y0 + 1
  local h = hash(tx, ty, 730)
  -- une copie
  R:drect(ox + 3, oy + 3, ox + 12, oy + 11, LINE); R:drect(ox + 4, oy + 4, ox + 11, oy + 10, C("fbf8ef"))
  R:drect(ox + 5, oy + 6, ox + 10, oy + 6, C("9a9aa8")); R:drect(ox + 5, oy + 8, ox + 9, oy + 8, C("9a9aa8"))
  if h < 0.5 then
    -- trousse
    R:drect(ox + 15, oy + 5, ox + 26, oy + 10, LINE)
    R:drect(ox + 16, oy + 6, ox + 25, oy + 9, (h < 0.25) and C("d9546a") or C("5aa652")); R:drect(ox + 16, oy + 6, ox + 25, oy + 6, C("f2b3c4"))
    R:drect(ox + 18, oy + 7, ox + 23, oy + 7, C("e8c24a"))
  else
    -- calculatrice et crayon
    R:drect(ox + 16, oy + 3, ox + 23, oy + 11, LINE); R:drect(ox + 17, oy + 4, ox + 22, oy + 10, C("3a3d44"))
    R:drect(ox + 18, oy + 5, ox + 21, oy + 6, C("a9c9a0"))
    for yy = oy + 8, oy + 9 do for xx = ox + 18, ox + 21, 2 do R:dput(xx, yy, C("aeb2b8")) end end
    R:dline(ox + 25, oy + 10, ox + 27, oy + 3, C("f6d34a")); R:dput(ox + 27, oy + 2, C("5a3a20"))
  end
end
for _, y in ipairs({ 4, 6 }) do for k, x in ipairs({ 3, 5, 7, 9 }) do pupitre(x, y, k) end end

-- petits riens au sol : crayon tombe, boulettes de brouillon -----------------
R.cur = "flat"
R:stamp(116, 236, {
  "oooooooooo..",
  "oPYYYYYYYWo.",
  "oPyyyyyyyWKo",
  "oooooooooo..",
}, { o = LINE, P = C("f2b3c4"), Y = C("f6d34a"), y = C("c9a02a"), W = C("e8d2a8"), K = C("3a3a44") })
R:stamp(300, 110, { ".oo.", "oWSo", "oSWo", ".oo." }, { o = C("9a9aa8"), W = C("fbf8ef"), S = C("d9d2c0") })
R:stamp(62, 180, { ".oo.", "oWWo", "oSWo", ".oo." }, { o = C("9a9aa8"), W = C("fbf8ef"), S = C("d9d2c0") })

-- ombres des murs, porte ---------------------------------------------------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = WOOD[3], postLt = WOOD[5], postDk = WOOD[2],
  dark = C("2c2622"), dark2 = C("211c19"),
  outside = function(x, y, k)                 -- le dallage clair du hall
    if k == 0 then return (hash(x, 1, 740) < 0.5) and C("2c2622") or C("8e928e") end
    return (x % 32 == 31) and C("a3a8a4") or ((k == 1) and C("bdc1bd") or C("cdd0cc"))
  end,
})

R:finish({
  furniture = {
    { name = "desk", kind = Tl.TeacherDesk, tol = 12 },
    { name = "pupitre", kind = Tl.Desk, over = 2 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  taps = { { "deskPickup", "desk" } },
  free = { "spawn" },
  zooms = {
    { "tableau", 110, 0, 200, 60 },
    { "bureau", 150, 30, 110, 90 },
    { "pupitres", 80, 110, 180, 120 },
    { "porte", 130, 200, 140, 88 },
    { "affiches", 0, 0, 130, 50 },
  },
})
end)
