-- @livrable
-- Hall d'entree d'ESIGELEC (Normandie), en vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre esigelec
--
-- 512x320 : 16x10 cases de 32. Murs de brique rouge et pierre claire, comme
-- la facade peinte sur la carte de Normandie ; mur du bas vitre
-- (Tile.GlassWall) : montants d'aluminium, vitres ou l'on voit le parvis ;
-- porte bleue de la salle de DST au milieu du mur du fond (Tile.DoorDst),
-- plaque "SALLE DST", horloge, panneau d'affichage, enseigne ESIGELEC,
-- extincteur ; dallage clair, liseres bleus de l'allee centrale, tapis
-- d'entree ; deux coins salon symetriques (table basse ronde et quatre
-- fauteuils bleu-gris tournes vers elle).
--
-- Grille recalculee comme EsigelecHallInterior.ts, comparee a
-- grille_esigelec_hall.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts esigelecHall > assets-src/cartes/esigelec_hall/grille_esigelec_hall.json"
-- a refaire si EsigelecHallInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "esigelecHall", file = "esigelec_hall", TW = 16, TH = 10, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
local doorX = TW // 2
R:fillBorder(function(x, y)
  if y == TH - 1 and x ~= doorX then return Tl.GlassWall end
  return Tl.Wall
end)
R:set(doorX, TH - 1, Tl.Exit)
R:set(doorX, 0, Tl.DoorDst)
local LOUNGES = { { 4, 5 }, { 12, 5 } }
for _, l in ipairs(LOUNGES) do
  local tx, ty = l[1], l[2]
  R:set(tx, ty, Tl.LoungeTable)
  R:set(tx - 1, ty, Tl.Chair); R:set(tx + 1, ty, Tl.Chair)
  R:set(tx, ty - 1, Tl.Chair); R:set(tx, ty + 1, Tl.Chair)
end
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  returnFromDst = { (doorX + 0.5) * T, 1.5 * T },
  geoffreySpot = { 6.5 * T, 7.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("2b1d18")
local LINE = C("241a1a")
local BRICK = { C("6e2e24"), C("8e3e2e"), C("a8503a"), C("c26a50") }
local STONE = { C("a89d86"), C("c4b797"), C("e6dcc2"), C("f3ecda") }
local GLASS = { C("6f9fb3"), C("86b6c8"), C("9ccbdc"), C("bfe2ee"), C("e6f6fb") }
local ALU = { C("5d6670"), C("8a939c"), C("b5bcc3"), C("dde2e6") }
local NAVY = { C("1b2848"), C("26386a"), C("34508f"), C("5174b8") }
local P = {
  miter = C("4a221b"),
  -- dallage granito clair
  flA = C("cdd0cc"), flB = C("c4c8c4"), flGrout = C("a3a8a4"), flLt = C("dde0dc"), flSp1 = C("b1b6b2"), flSp2 = C("e6e8e4"),
}

-- ------------------------------------------------------------------ murs
-- fond : 0 contour, 1..2 pierre (dessus du mur), 3 ombre, 4..26 brique,
-- 27 bandeau de pierre, 28 ombre, 29..31 plinthe de pierre grise.
local function brick(x, y, y0, row0)
  local row = (y - y0) // 4 + (row0 or 0)
  local yy = (y - y0) % 4
  local xx = (x + (row % 2) * 5) % 10
  local col = (hash((x + (row % 2) * 5) // 10, row, 390) < 0.25) and BRICK[2] or BRICK[3]
  if yy == 3 or xx == 0 then col = BRICK[1]
  elseif yy == 0 and xx > 1 then col = (col == BRICK[3]) and BRICK[4] or BRICK[3] end
  return col
end
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return STONE[4] elseif y == 2 then return STONE[3] elseif y == 3 then return STONE[1] end
    if y <= 26 then return brick(x, y, 4) end
    if y == 27 then return STONE[3] elseif y == 28 then return STONE[2] end
    return (y == 29) and ALU[3] or ALU[2]
  elseif g == "bottom" then
    -- mur vitre : chapeau d'aluminium, vitres, montants tous les 32 px
    if d == 31 then return ALU[4] elseif d == 30 then return ALU[3] elseif d == 29 then return ALU[1] end
    if d == 1 then return ALU[2] end
    local u = x % 32
    if u == 0 or u == 1 then return (u == 0) and ALU[3] or ALU[2] end
    if d == 15 then return ALU[3] elseif d == 14 then return ALU[2] end
    local k = (x + (H - 1 - d)) % 40
    if k < 3 or k == 6 then return GLASS[4] end
    if d <= 13 then
      -- dehors, a travers la vitre : paves du parvis
      local yy = H - 1 - d
      local uu = (x + ((yy // 4) % 2) * 3) % 6
      if yy % 4 == 3 or uu == 0 then return GLASS[1] end
      return GLASS[2]
    end
    return (d >= 26) and GLASS[4] or GLASS[3]
  else
    local left = (g == "left")
    if d <= 2 then return left and STONE[3] or STONE[4] end
    if d == 3 then return P.miter end
    if d >= T - 4 then return (d == T - 1) and ALU[1] or ALU[2] end
    -- brique vue d'en haut, en boutisses
    local col = brick(y, x, 0)
    if left and col == BRICK[4] then col = BRICK[3] end
    return col
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ dallage
R:paintFloor(function(x, y)
  local tx, ty = x // 32, y // 32
  local u, v = x % 32, y % 32
  if u == 31 or v == 31 then return P.flGrout end
  if u == 0 or v == 0 then return P.flLt end
  local col = ((tx + ty) % 2 == 0) and P.flA or P.flB
  local h = hash(x, y, 610)
  if h < 0.022 then col = P.flSp1 elseif h > 0.985 then col = P.flSp2 end
  return col
end)

-- ------------------------------------------------------------------ decor
-- porte de la salle de DST (case (8,0) : x 256..287) ----------------------
R.cur = "door_dst"
do
  local X0 = doorX * T
  R:drect(X0 + 1, 3, X0 + 30, 31, LINE)
  R:drect(X0 + 2, 3, X0 + 29, 31, STONE[3]); R:drect(X0 + 2, 3, X0 + 29, 3, STONE[4]); R:drect(X0 + 29, 4, X0 + 29, 31, STONE[1])
  -- deux battants bleus, hublots, poignees
  for leaf = 0, 1 do
    local lx0 = X0 + 5 + leaf * 11
    local lx1 = lx0 + 10
    for y = 6, 31 do
      for x = lx0, lx1 do
        local c = NAVY[3]
        if x == lx0 then c = NAVY[4] elseif x == lx1 then c = NAVY[2] end
        if y == 6 then c = NAVY[4] end
        R:dput(x, y, c)
        R.door[y * W + x] = true
      end
    end
    R:drect(lx0 + 3, 9, lx1 - 3, 16, LINE)
    R:drect(lx0 + 4, 10, lx1 - 4, 15, GLASS[3]); R:dput(lx0 + 4, 10, GLASS[5]); R:dput(lx0 + 5, 11, GLASS[4])
    R:drect(lx0 + 2, 21, lx1 - 2, 22, NAVY[2])
    R:drect(leaf == 0 and (lx1 - 2) or (lx0 + 1), 19, leaf == 0 and (lx1 - 1) or (lx0 + 2), 19, C("e8c24a"))
  end
  R:drect(X0 + 16, 6, X0 + 16, 31, NAVY[1])
  R:drect(X0 + 5, 30, X0 + 26, 31, NAVY[1])
  -- mur "sous" les battants : ce qu'on voit de la salle par l'entrebaillement
  R:shade(R.wallShadow, X0 + 31, 4, X0 + 32, 30)
end

-- elements accroches au mur du fond ----------------------------------------
R.cur = "wall_decor"
do
  -- plaque "SALLE DST" a droite de la porte
  local label = "SALLE DST"
  local tw = R.textWidth(label)
  local sx0 = doorX * T + 38
  R:drect(sx0 - 1, 8, sx0 + tw + 4, 18, LINE)
  R:drect(sx0, 9, sx0 + tw + 3, 17, NAVY[3]); R:drect(sx0, 17, sx0 + tw + 3, 17, NAVY[2]); R:drect(sx0 + tw + 3, 9, sx0 + tw + 3, 17, NAVY[2])
  R:text(sx0 + 2, 11, label, STONE[4])
  R:shade(R.wallShadow, sx0 + tw + 5, 10, sx0 + tw + 5, 19); R:shade(R.wallShadow, sx0 + 1, 19, sx0 + tw + 5, 19)

  -- horloge ronde a gauche de la porte
  local cx, cy = 232, 15
  for y = cy - 9, cy + 9 do
    for x = cx - 9, cx + 9 do
      local dx, dy = x + 0.5 - cx, y + 0.5 - cy
      local r = math.sqrt(dx * dx + dy * dy)
      if r <= 7.2 then R:dput(x, y, (r > 6.2) and C("3a3a44") or ((dx > 2 and dy > 2 and r > 4.5) and C("e2ddd0") or C("fbf8ef")))
      elseif r <= 8.3 then R:dput(x, y, LINE) end
    end
  end
  for _, t in ipairs({ { 0, -5 }, { 5, 0 }, { 0, 5 }, { -5, 0 } }) do R:dput(cx + t[1], cy + t[2], C("5a5a66")) end
  R:drect(cx, cy - 4, cx, cy, LINE); R:drect(cx, cy, cx + 3, cy, LINE); R:dput(cx - 1, cy + 3, C("c0392b"))
  R:shade(R.wallShadow, cx + 8, cy - 5, cx + 9, cy + 7); R:shade(R.wallShadow, cx - 4, cy + 9, cx + 7, cy + 9)

  -- panneau d'affichage en liege, feuilles punaisees
  local bx0, by0, bx1, by1 = 88, 6, 168, 25
  R:drect(bx0 - 1, by0 - 1, bx1 + 1, by1 + 1, LINE)
  R:drect(bx0, by0, bx1, by1, C("8a5a34"))
  R:drect(bx0 + 2, by0 + 2, bx1 - 2, by1 - 2, C("c99a5f"))
  for y = by0 + 2, by1 - 2 do for x = bx0 + 2, bx1 - 2 do if hash(x, y, 620) < 0.12 then R:dput(x, y, C("b3854e")) end end end
  R:drect(bx0, by0, bx1, by0, C("a8743f")); R:drect(bx0, by0, bx0, by1, C("a8743f"))
  local PAPERS = {
    { 93, 9, 104, 22, C("fbf8ef"), C("c0392b") }, { 108, 8, 117, 17, C("f6d86a"), C("e2523f") },
    { 121, 10, 134, 21, C("fbf8ef"), C("2f6fb0") }, { 138, 8, 147, 20, C("a9d6f0"), C("3f8a3b") },
    { 151, 11, 163, 21, C("f2b3c4"), C("2f6fb0") },
  }
  for _, p in ipairs(PAPERS) do
    R:drect(p[1], p[2], p[3], p[4], p[5])
    R:drect(p[1] + 1, p[4], p[3], p[4], C("d9d2c0"))
    for yy = p[2] + 3, p[4] - 2, 2 do R:drect(p[1] + 2, yy, p[1] + 2 + math.floor(hash(p[1], yy, 621) * (p[3] - p[1] - 4)), yy, C("8a8a96")) end
    R:dput((p[1] + p[3]) // 2, p[2] + 1, p[6])
  end
  R:shade(R.wallShadow, bx1 + 2, by0 + 1, bx1 + 3, by1 + 2); R:shade(R.wallShadow, bx0 + 1, by1 + 2, bx1 + 3, by1 + 3)

  -- enseigne ESIGELEC (bleu marine, lettres claires)
  local lab = "ESIGELEC"
  local lw = R.textWidth(lab)
  local ex0 = 384 - (lw + 8) // 2
  R:drect(ex0 - 1, 7, ex0 + lw + 8, 19, LINE)
  R:drect(ex0, 8, ex0 + lw + 7, 18, NAVY[2]); R:drect(ex0, 8, ex0 + lw + 7, 8, NAVY[4]); R:drect(ex0 + lw + 7, 9, ex0 + lw + 7, 18, NAVY[1])
  R:text(ex0 + 4, 11, lab, C("f3ecda"))
  R:shade(R.wallShadow, ex0 + lw + 9, 9, ex0 + lw + 10, 20); R:shade(R.wallShadow, ex0 + 1, 20, ex0 + lw + 10, 21)

  -- extincteur rouge pres du coin gauche
  R:stamp(44, 9, {
    "..ooo...",
    ".oGGGo..",
    "..oKo...",
    ".oRRRoo.",
    "oRrRRRoK",
    "oRrRRRo.",
    "oRrRRRo.",
    "oRrRRRo.",
    "oRrRRRo.",
    "oRrRRRo.",
    "oRWWWRo.",
    "oRWKWRo.",
    "oRRRRRo.",
    "oRrRRdo.",
    ".oRRdo..",
    "..ooo...",
  }, { o = LINE, G = C("5a5a66"), K = C("2a2a30"), R = C("c8392e"), r = C("e8645a"), d = C("8e2620"), W = C("f3ecda") })
  R:shade(R.wallShadow, 51, 12, 52, 25)

  -- affiche "FORUM" a droite
  local fx0 = 448
  R:drect(fx0 - 1, 6, fx0 + 22, 26, LINE)
  R:drect(fx0, 7, fx0 + 21, 25, C("fbf8ef"))
  R:drect(fx0 + 2, 9, fx0 + 19, 17, C("f6d86a")); R:drect(fx0 + 12, 9, fx0 + 19, 17, C("e2523f"))
  for k = 0, 5 do R:dput(fx0 + 4 + k, 15 - k // 2, C("2f6fb0")) end
  R:text(fx0 + 1, 19, "FORUM", NAVY[2])
  R:shade(R.wallShadow, fx0 + 23, 8, fx0 + 24, 27)
end

-- liseres bleus de l'allee centrale et tapis d'entree (a plat) ----------------
R.cur = "flat"
do
  -- medaillon incruste dans le dallage, dans l'axe des deux portes : anneau
  -- bleu marine, "E" d'ESIGELEC
  local mcx, mcy = doorX * T + 16, 5 * T + 16
  for y = mcy - 24, mcy + 24 do
    for x = mcx - 24, mcx + 24 do
      local dx, dy = x + 0.5 - mcx, y + 0.5 - mcy
      local r = math.sqrt(dx * dx + dy * dy)
      if r <= 22 then
        local c
        if r > 20.5 then c = NAVY[2]
        elseif r > 18 then c = NAVY[3]
        elseif r > 17 then c = NAVY[2]
        elseif r <= 15.5 then c = (((x // 4) + (y // 4)) % 2 == 0) and C("e3e5e1") or C("d6d9d5") end
        if c then R:dput(x, y, c) end
      end
    end
  end
  R:stamp(mcx - 7, mcy - 9, {
    "ooooooooooooooo",
    "oNNNNNNNNNNNNNo",
    "oNNNNNNNNNNNNNo",
    "oNNNooooooooooo",
    "oNNNo..........",
    "oNNNooooooooo..",
    "oNNNNNNNNNNNo..",
    "oNNNNNNNNNNNo..",
    "oNNNooooooooo..",
    "oNNNo..........",
    "oNNNooooooooooo",
    "oNNNNNNNNNNNNNo",
    "oNNNNNNNNNNNNNo",
    "ooooooooooooooo",
  }, { o = NAVY[1], N = NAVY[3] })
  -- tapis d'entree gris anthracite, bordure bleue
  local mx0, mx1, my0, my1 = doorX * T - 10, doorX * T + T + 9, R.FY1 - 22, R.FY1 - 2
  for y = my0, my1 do
    for x = mx0, mx1 do
      local c = C("4a4d55")
      if y == my0 or y == my1 or x == mx0 or x == mx1 then c = C("2e3036")
      elseif y == my0 + 1 or y == my1 - 1 or x == mx0 + 1 or x == mx1 - 1 then c = NAVY[3]
      elseif (x + y) % 4 == 0 then c = C("3e4148") end
      R:dput(x, y, c)
    end
  end
  R:shade(R.shadow, mx0 + 1, my1 + 1, mx1 + 1, my1 + 1)
end

-- coins salon -----------------------------------------------------------------
local TAB = { C("7a7364"), C("938b7b"), C("b8b0a0"), C("cfc8b9"), C("e4ded2") }
local CH = { C("26394a"), C("33495a"), C("4a6b7a"), C("5f8494"), C("7ea3b1") }
local LEG = C("3a3a40")

-- fauteuil vu de dessus, 26x26, tourne vers `face` ("s" = regarde vers le
-- bas : dossier en haut ; "n" ; "e" ; "w")
local function armchair(cx, cy, face)
  R.cur = "chair"
  local cv = px.canvas(26, 28)
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0, y0, x1, y1, c) end
  if face == "s" then
    Rc(1, 0, 24, 7, CH[3]); Rc(1, 0, 24, 0, CH[5]); Rc(1, 6, 24, 7, CH[2])         -- dossier
    Rc(0, 3, 4, 21, CH[3]); Rc(0, 3, 0, 21, CH[5]); Rc(4, 8, 4, 21, CH[2])           -- accoudoirs
    Rc(21, 3, 25, 21, CH[3]); Rc(21, 3, 21, 21, CH[4]); Rc(25, 3, 25, 21, CH[1])
    Rc(5, 8, 20, 18, CH[4]); Rc(5, 8, 20, 8, CH[5]); Rc(5, 17, 20, 18, CH[3])       -- assise
    Rc(5, 19, 20, 22, CH[2]); Rc(0, 19, 4, 22, CH[2]); Rc(21, 19, 25, 22, CH[1])      -- face avant
    Rc(2, 23, 3, 25, LEG); Rc(22, 23, 23, 25, LEG)
  elseif face == "n" then
    Rc(1, 1, 24, 10, CH[4]); Rc(1, 1, 24, 1, CH[5])                                  -- assise (derriere)
    Rc(0, 0, 4, 14, CH[3]); Rc(0, 0, 4, 0, CH[5]); Rc(21, 0, 25, 14, CH[3]); Rc(21, 0, 21, 14, CH[4]); Rc(25, 0, 25, 14, CH[1])
    Rc(0, 11, 25, 22, CH[3]); Rc(0, 11, 25, 12, CH[5]); Rc(0, 13, 0, 22, CH[4])      -- dos du dossier
    Rc(25, 13, 25, 22, CH[1]); Rc(1, 21, 25, 22, CH[2])
    for x = 4, 21, 5 do Rc(x, 15, x, 18, CH[2]) end
    Rc(2, 23, 3, 25, LEG); Rc(22, 23, 23, 25, LEG)
  else
    local e = (face == "e")          -- regarde vers la droite : dossier a gauche
    local function X(a, b) if e then return a, b else return 25 - b, 25 - a end end
    local a, b
    a, b = X(0, 7); Rc(a, 0, b, 22, CH[2])                                            -- dossier
    a, b = X(1, 6); Rc(a, 1, b, 1, CH[4])
    a, b = X(e and 1 or 6, e and 1 or 6); Rc(a, 1, b, 20, CH[4])
    a, b = X(8, 25); Rc(a, 0, b, 4, CH[3]); Rc(a, 0, b, 0, CH[5])                     -- accoudoir du fond
    a, b = X(8, 24); Rc(a, 5, b, 16, CH[4]); Rc(a, 5, b, 5, CH[5])                    -- assise
    a, b = X(8, 8); Rc(a, 5, b, 16, CH[3])
    a, b = X(8, 25); Rc(a, 17, b, 22, CH[3]); Rc(a, 17, b, 17, CH[4]); Rc(a, 21, b, 22, CH[2])   -- accoudoir avant
    a, b = X(0, 25); Rc(a, 22, b, 22, CH[1])
    a, b = X(1, 2); Rc(a, 23, b, 25, LEG); a, b = X(22, 23); Rc(a, 23, b, 25, LEG)
  end
  R:piece(cv, cx - 13, cy - 13, LINE)
  R:castShadow(cx - 13, cy - 11, cx + 12, cy + 12, 2)
end

local function loungeTable(cx, cy)
  R.cur = "table"
  local cv = px.canvas(30, 27)
  -- table basse ronde : plateau (ellipse) eclaire en haut a gauche, tranche
  -- epaisse, trois pieds courts
  for y = 0, 26 do
    for x = 0, 29 do
      local dx, dy = (x + 0.5 - 15) / 14.5, (y + 0.5 - 10) / 10
      local d = dx * dx + dy * dy
      local dyE = (y + 0.5 - 12) / 10                    -- bas de la tranche
      if d <= 1 then
        local c = TAB[3]
        if d > 0.72 and (dx > 0.2 or dy > 0.35) then c = TAB[2] end
        if d < 0.5 and dx < -0.1 and dy < -0.1 then c = TAB[4] end
        if d > 0.8 and dx < -0.3 and dy < 0 then c = TAB[5] end
        cv:set(x, y, c)
      elseif dy > 0 and dx * dx + dyE * dyE <= 1 then
        cv:set(x, y, (dx > 0.45) and TAB[1] or TAB[2])   -- tranche du plateau
      end
    end
  end
  for _, lx in ipairs({ 5, 14, 23 }) do for y = 21, 25 do cv:set(lx, y, LEG); cv:set(lx + 1, y, LEG) end end
  R:piece(cv, cx - 15, cy - 13, LINE)
  R:castShadow(cx - 10, cy - 6, cx + 12, cy + 12, 2)
  -- depliants ESIGELEC poses en eventail
  R:drect(cx - 9, cy - 9, cx - 1, cy - 2, LINE)
  R:drect(cx - 8, cy - 8, cx - 2, cy - 3, C("f6d86a")); R:drect(cx - 7, cy - 6, cx - 3, cy - 6, C("b8942f"))
  R:drect(cx - 3, cy - 7, cx + 6, cy + 1, LINE)
  R:drect(cx - 2, cy - 6, cx + 5, cy, C("fbf8ef")); R:drect(cx - 2, cy - 6, cx + 5, cy - 4, NAVY[3]); R:drect(cx - 1, cy - 2, cx + 4, cy - 2, C("8a8a96"))
end

for _, l in ipairs(LOUNGES) do
  local tx, ty = l[1], l[2]
  local cx, cy = tx * T + 16, ty * T + 16
  -- ordre de pose : du fond vers l'avant (les fauteuils du bas recouvrent la table)
  armchair(cx, cy - T, "s")
  armchair(cx - T, cy, "e")
  armchair(cx + T, cy, "w")
  loungeTable(cx, cy)
  armchair(cx, cy + T, "n")
end

-- ombres des murs, porte vitree du bas --------------------------------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = ALU[2], postLt = ALU[4], postDk = ALU[1],
  dark = GLASS[2], dark2 = GLASS[3], rows = 24,
  outside = function(x, y, k)                 -- portes coulissantes ouvertes : le parvis
    if k == 0 then return ALU[1] end
    local uu = (x + ((y // 4) % 2) * 3) % 6
    if y % 4 == 3 or uu == 0 then return C("7c7c88") end
    return (k < 4) and C("8f8f9c") or C("a3a3b0")
  end,
})

R:finish({
  portals = { [Tl.Exit] = true, [Tl.DoorDst] = true },
  furniture = {
    { name = "table", kind = Tl.LoungeTable, over = 4 },
    { name = "chair", kind = Tl.Chair, over = 4 },
  },
  wallDecor = { "wall_decor", "door_dst" },
  flat = { "flat" },
  free = { "spawn", "returnFromDst", "geoffreySpot" },
  zooms = {
    { "porte_dst", 170, 0, 200, 60 },
    { "affichage", 30, 0, 160, 60 },
    { "enseigne", 330, 0, 182, 60 },
    { "salon", 70, 110, 150, 130 },
    { "entree", 180, 230, 200, 90 },
    { "vitres", 0, 250, 170, 70 },
  },
})
end)
