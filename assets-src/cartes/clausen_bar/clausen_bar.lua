-- @livrable
-- Clausen (Luxembourg-Ville) : un bar moderne, en vrai pixel art,
-- 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre clausen
--
-- 512x352 : 16x11 cases de 32. Plus contemporain que le Rotomagus : murs
-- d'ardoise sombre a joints creux, dessus de beton ; enseigne CLAUSEN en
-- neon rose souligne d'une vague cyan, halo sur le mur ; etageres de
-- bouteilles retroeclairees (bandeau ambre). Sol de carreaux de ciment
-- hexagonaux anthracite. Le comptoir (Tile.BarCounter, rangee 5) barre la
-- piece : plateau de chene, liseré de laiton, bandeau LED ambre qui eclaire
-- le sol devant, facade de tasseaux sombres, repose-pieds de laiton ; tireuse
-- a trois becs, verres, citrons, shaker, terminal de paiement. Derriere
-- (jamais accessible) : meuble frigo vitre et machine a cafe contre le mur,
-- futs de biere, casiers de bouteilles, tapis antiderapant ; la place de
-- Charel (charelSpot, dessine par le moteur) reste libre. Dans la salle :
-- deux tabourets hauts (Tile.Chair) cuir sang-de-boeuf, l'alambic de cuivre
-- (Tile.CopperStill) et son serpentin au milieu, la table bistrot du fond au
-- plateau de marbre (Tile.BackTable). La veste de Choupisson et la cle ne
-- sont PAS peintes (demande de la session du 28/09/2026).
--
-- Grille recalculee comme ClausenBarInterior.ts, comparee a
-- grille_clausen_bar.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts clausenBar > assets-src/cartes/clausen_bar/grille_clausen_bar.json"
-- a refaire si ClausenBarInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "clausenBar", file = "clausen_bar", TW = 16, TH = 11, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.Wall end)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
for x = 1, TW - 2 do R:set(x, 5, Tl.BarCounter) end
R:set(doorX, 8, Tl.CopperStill)
R:set(3, 9, Tl.BackTable)
R:set(doorX - 2, 6, Tl.Chair); R:set(doorX + 2, 6, Tl.Chair)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  charelSpot = { (doorX + 0.5) * T, 4.5 * T },
  counterFront = { (doorX + 0.5) * T, 6.5 * T },
  keyTable = { 3.5 * T, 9.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("141419")
local LINE = C("17161c")
local SLATE = { C("1d1f28"), C("262934"), C("303442"), C("3c4151"), C("4b5163") }
local CONC = { C("505157"), C("67686e"), C("808187"), C("9a9b9f") }
local OAK = { C("6a4424"), C("8a5c32"), C("a8743f"), C("c08a50"), C("d8a468") }
local DARKW = { C("1f1a18"), C("2b2421"), C("382f2a"), C("463a33") }
local BRASS = { C("7a5a1c"), C("b08a30"), C("e0bc52"), C("fbe08a") }
local STEEL = { C("4d545f"), C("7a828e"), C("a7aeb8"), C("d0d5dc"), C("eef1f5") }
local CU = { C("4a2412"), C("7a3a1c"), C("a8582c"), C("cc7a44"), C("eaa56a"), C("ffd9a8") }
local PINK = { C("ff5fa2"), C("ffc4de") }
local CYAN = { C("4fdcec"), C("c8fbff") }
local AMBER = { C("ffb85a"), C("ffe2a8") }
local LEATHER = { C("3e1a17"), C("5e2721"), C("843a2e"), C("a85442") }
local P = {
  miter = C("121217"),
  grout = C("18191e"), hA = C("383b44"), hB = C("33363e"), hC = C("3e414b"), hLt = C("474b56"), hTeal = C("2f4447"), hTealLt = C("3a5255"),
}

-- ------------------------------------------------------------------ murs
-- fond : 0 contour, 1..2 dessus beton, 3 ombre, 4..27 panneaux d'ardoise a
-- joints creux tous les 32, 28 ombre, 29..31 plinthe d'acier noirci.
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return CONC[4] elseif y == 2 then return CONC[3] elseif y == 3 then return SLATE[1] end
    if y <= 27 then
      if x % 32 == 0 then return SLATE[1] end
      if x % 32 == 1 then return SLATE[4] end
      return (y == 4) and SLATE[2] or SLATE[3]
    end
    if y == 28 then return SLATE[1] end
    return (y == 29) and C("3e3f46") or C("2a2b31")
  elseif g == "bottom" then
    if d == 31 then return CONC[4] elseif d == 30 then return CONC[3] elseif d == 29 then return CONC[1] end
    if x % 32 == 0 then return SLATE[1] end
    return SLATE[3]
  else
    local left = (g == "left")
    if d <= 2 then return left and CONC[2] or CONC[3] end
    if d == 3 then return P.miter end
    if d >= T - 3 then return (d == T - 3) and C("3e3f46") or C("2a2b31") end
    if y % 32 == 0 then return SLATE[1] end
    return left and SLATE[2] or SLATE[3]
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ sol
-- carreaux de ciment hexagonaux (pointe en haut), 16 de large, 14 de haut ;
-- quelques carreaux vert-de-gris. Joint quand deux centres sont presque a
-- egale distance ; arete eclairee en haut a gauche.
local HW, HH = 16, 14
local function hexAt(x, y)
  local j0 = (y + 7) // HH
  local best, second, bi, bj = math.huge, math.huge, 0, 0
  for j = j0 - 1, j0 + 1 do
    local ox = (j % 2 == 0) and 0 or HW / 2
    local i0 = math.floor((x - ox) / HW + 0.5)
    for i = i0 - 1, i0 + 1 do
      local cx, cy = i * HW + ox, j * HH
      local dx, dy = x + 0.5 - cx, (y + 0.5 - cy) * 1.1
      local d = math.sqrt(dx * dx + dy * dy)
      if d < best then second = best; best, bi, bj = d, i, j elseif d < second then second = d end
    end
  end
  return bi, bj, second - best
end
local function isGrout(x, y) local _, _, gap = hexAt(x, y); return gap < 1.25 end
R:paintFloor(function(x, y)
  local i, j, gap = hexAt(x, y)
  if gap < 1.25 then return P.grout end
  local teal = hash(i, j, 1401) < 0.05
  if isGrout(x - 1, y) or isGrout(x, y - 1) then return teal and P.hTealLt or P.hLt end
  if teal then return P.hTeal end
  local t = hash(i, j, 1402)
  return (t < 0.4) and P.hA or ((t < 0.75) and P.hB or P.hC)
end)

-- ------------------------------------------------------------------ decor
-- mur du fond : enseigne neon, etageres a bouteilles ------------------------
R.cur = "wall_decor"
local glowSet = {}
local function glowAround(x, y, r)
  for dy = -r, r do for dx = -r, r do glowSet[(y + dy) * W + (x + dx)] = math.max(glowSet[(y + dy) * W + (x + dx)] or 0, r + 1 - math.max(math.abs(dx), math.abs(dy))) end end
end
do
  -- CLAUSEN en neon rose, lettres 3x5 agrandies x2 (tube de 2 px)
  local lab = "CLAUSEN"
  local lw = R.textWidth(lab) * 2 + 2
  local nx0 = 272 - lw // 2
  local x = nx0
  for k = 1, #lab do
    local g = I.GLYPH[lab:sub(k, k)]
    for jj = 1, 5 do
      for ii = 1, #g[jj] do
        if g[jj]:sub(ii, ii) == "#" then
          local bx, by = x + (ii - 1) * 2, 7 + (jj - 1) * 2
          R:drect(bx, by, bx + 1, by + 1, PINK[1])
          glowAround(bx, by, 2); glowAround(bx + 1, by + 1, 2)
        end
      end
    end
    x = x + (#g[1] + 1) * 2
  end
  -- vague cyan dessous
  for xx = nx0 - 2, nx0 + lw + 1 do
    local yy = 20 + math.floor(math.sin((xx - nx0) / 3.2) * 1.4 + 0.5)
    R:dput(xx, yy, CYAN[1])
    glowAround(xx, yy, 1)
  end
  -- fixations de l'enseigne
  R:dput(nx0 - 4, 12, CONC[3]); R:dput(nx0 + lw + 3, 12, CONC[3])

  -- etageres retroeclairees, a gauche et a droite de l'enseigne
  local BOT = { C("2f6a3a"), C("5a2a1a"), C("c9a040"), C("7a1e2e"), C("d8e6ea"), C("2a4a7a"), C("8a5a2a"), C("3f7a4a"), C("b8d0c8"), C("6a3a6a") }
  local function shelf(x0, x1, sy, seed)
    -- bandeau LED sous la planche : lumiere ambre sur le mur
    for yy = sy + 3, sy + 6 do
      for xx = x0 + 1, x1 - 1 do
        local c = R.sol[yy * W + xx]
        if c == SLATE[3] or c == SLATE[4] or c == SLATE[1] then R:S(xx, yy, (yy <= sy + 4) and C("5a4a3a") or C("463e38")) end
      end
    end
    -- lueur derriere les bouteilles
    for yy = sy - 9, sy - 1 do
      for xx = x0 + 1, x1 - 1 do
        local c = R.sol[yy * W + xx]
        if (c == SLATE[3] or c == SLATE[4] or c == SLATE[1]) and yy >= sy - 4 then R:S(xx, yy, C("3d3a3c")) end
      end
    end
    R:drect(x0 - 1, sy - 1, x1 + 1, sy + 2, LINE)
    R:drect(x0, sy, x1, sy, OAK[4]); R:drect(x0, sy + 1, x1, sy + 1, OAK[2])
    R:drect(x0 + 1, sy + 2, x1 - 1, sy + 2, AMBER[1])
    local bx = x0 + 2
    local k = 0
    while bx + 4 <= x1 - 1 do
      local h = 6 + math.floor(hash(bx, sy, seed) * 4)
      local col = BOT[1 + math.floor(hash(bx, sy, seed + 1) * #BOT)]
      if hash(bx, sy, seed + 2) < 0.82 then
        R:drect(bx, sy - h, bx + 3, sy - 1, LINE)
        R:drect(bx + 1, sy - h + 3, bx + 2, sy - 1, col)
        R:drect(bx + 1, sy - h + 1, bx + 2, sy - h + 2, col)
        R:dput(bx + 1, sy - h + 3, C("f4efe4"))                      -- reflet
        R:dput(bx + 1, sy - h, C("d9b458")); R:dput(bx + 2, sy - h, C("d9b458"))   -- capsule
        R:dput(bx, sy - h, nil); R:dput(bx + 3, sy - h, nil); R:dput(bx, sy - h + 1, nil); R:dput(bx + 3, sy - h + 1, nil)
        if hash(bx, sy, seed + 3) < 0.3 then R:drect(bx + 1, sy - 4, bx + 2, sy - 3, C("f0e6c8")) end   -- etiquette
      end
      bx = bx + 5 + ((hash(bx, sy, seed + 4) < 0.2) and 1 or 0)
      k = k + 1
    end
  end
  shelf(44, 222, 14, 1410); shelf(44, 222, 26, 1411)
  shelf(322, 468, 14, 1412); shelf(322, 468, 26, 1413)
end
-- halo des neons sur l'ardoise (tables de teintes fixes : palette fermee)
do
  local HALO = { [SLATE[3]] = { C("5e3c5a"), C("46324a") }, [SLATE[2]] = { C("553752"), C("3e2d42") }, [SLATE[1]] = { C("3e2a3c"), C("2e2434") }, [SLATE[4]] = { C("6a4666"), C("523a52") } }
  for key, lvl in pairs(glowSet) do
    local c = R.sol[key]
    if c and HALO[c] and not R.decor.p[key] and R.reg[key] == "top" then
      R.sol[key] = HALO[c][(lvl >= 2) and 1 or 2]
    end
  end
end

-- arriere-comptoir (jamais accessible) --------------------------------------
R.cur = "back"
do
  -- tapis antiderapant ou se tient Charel
  local x0, x1, y0, y1 = 150, 394, 128, 150
  for y = y0, y1 do
    for x = x0, x1 do
      -- caillebotis de bois : lattes de 3, jours sombres
      local v = (y - y0) % 4
      local c = (v == 3) and C("1d1e22") or ((v == 0) and OAK[3] or OAK[2])
      if x == x0 or x == x1 or y == y0 or y == y1 then c = OAK[1] end
      if (x - x0) % 61 == 30 and v ~= 3 then c = OAK[1] end
      R:dput(x, y, c)
    end
  end
  -- meuble frigo vitre contre le mur du fond, a gauche et a droite
  local function fridge(x0, x1)
    local y0, y1 = 36, 66
    local cv = px.canvas(x1 - x0 + 1, y1 - y0 + 1)
    local function Rc(a, b, c2, d, col) cv:rect(a - x0, b - y0, c2 - x0, d - y0, col) end
    Rc(x0, y0, x1, y0 + 7, STEEL[3]); Rc(x0, y0, x1, y0, STEEL[4]); Rc(x1, y0 + 1, x1, y0 + 7, STEEL[2])
    Rc(x0, y0 + 8, x1, y1, DARKW[2]); Rc(x0, y0 + 8, x1, y0 + 8, DARKW[4])
    local n = (x1 - x0 - 2) // 30
    for k = 0, n - 1 do
      local dx0 = x0 + 2 + k * 30
      local dx1 = dx0 + 27
      Rc(dx0, y0 + 10, dx1, y1 - 3, C("20303a"))
      Rc(dx0, y0 + 10, dx1, y0 + 10, C("8fd4ea"))                  -- reglette lumineuse
      for s = 0, 1 do
        local sy = y0 + 17 + s * 7
        Rc(dx0 + 1, sy, dx1 - 1, sy, STEEL[2])
        for b = dx0 + 2, dx1 - 3, 4 do
          local col = ({ C("c9a040"), C("2f6a3a"), C("d8e6ea"), C("7a1e2e") })[1 + ((b + s * 3) // 4) % 4]
          Rc(b, sy - 5, b + 1, sy - 1, col); Rc(b, sy - 5, b, sy - 5, C("f4efe4"))
        end
      end
      for t = 0, 4 do Rc(dx0 + 2 + t, y0 + 14 - t, dx0 + 2 + t, y0 + 14 - t, C("5a7a88")) end
      Rc(dx1 - 1, y0 + 12, dx1 - 1, y1 - 5, STEEL[4])
    end
    R:piece(cv, x0, y0, LINE)
    R:shade(R.shadow2, x0 + 2, y1 + 2, x1 + 2, y1 + 3)
  end
  fridge(40, 224); fridge(320, 472)
  -- machine a cafe et pile de tasses sur le meuble de gauche
  R:stamp(180, 30, {
    "oooooooooooooooo",
    "oSSSSSSSSSSSSSSo",
    "oSsssssssssssSSo",
    "oSKKKKKKKKKKKKSo",
    "oSKgKKKKKKKKKKSo",
    "oSKKKKKKKKKKKKSo",
    "oSSSSSSSSSSSSSSo",
    "oSSoSSoSSSSSSSSo",
    "oSSSSSSSSSSSSSSo",
    "oooooooooooooooo",
  }, { o = LINE, S = STEEL[3], s = STEEL[5], K = C("2a2b30"), g = C("7fd07a") })
  R:stamp(160, 33, {
    ".oooo.",
    "oWWWWo",
    "oWWWWo",
    "oooooo",
    "oWWWWo",
    "oWWWWo",
    "oooooo",
  }, { o = LINE, W = C("eeeae0") })
  -- futs de biere (a droite) et casiers de bouteilles (a gauche)
  local function keg(cx, cy, coupler)
    local cv = px.canvas(20, 24)
    for y = 0, 23 do
      for x = 0, 19 do
        local dx = (x + 0.5 - 10) / 10
        local dy = (y + 0.5 - 3.5) / 3.5
        if y <= 6 and dx * dx + dy * dy <= 1 then
          -- dessus : jupe eclairee, fond creux plus sombre
          local d = dx * dx + dy * dy
          cv:set(x, y, (d < 0.45) and STEEL[2] or ((dx < 0.2 and dy < 0.3) and STEEL[5] or STEEL[3]))
        elseif y > 3 and math.abs(dx) <= 1 then
          local c = (dx < -0.55) and STEEL[4] or ((dx < 0.35) and STEEL[3] or STEEL[2])
          if y == 9 or y == 17 then c = (dx < 0.35) and STEEL[5] or STEEL[3] end      -- bourrelets
          if y == 10 or y == 18 then c = STEEL[1] end
          if y == 23 then c = STEEL[1] end
          cv:set(x, y, c)
        end
      end
    end
    cv:rect(4, 2, 6, 2, C("2a2b30")); cv:rect(13, 2, 15, 2, C("2a2b30"))             -- poignees
    cv:rect(8, 2, 11, 4, C("2a2b30")); cv:rect(9, 2, 10, 3, coupler)                  -- tete de soutirage
    R:piece(cv, cx - 10, cy - 12, LINE)
    R:castShadow(cx - 10, cy - 9, cx + 9, cy + 11, 2)
  end
  keg(410, 92, C("c8392e")); keg(436, 96, C("3f8a3b")); keg(422, 124, C("2f6fb0"))
  local function crate(x0, y0, col, colDk)
    local cv = px.canvas(28, 20)
    cv:rect(0, 0, 27, 19, col); cv:rect(0, 0, 27, 0, C("f0d860")); cv:rect(0, 13, 27, 19, colDk)
    for b = 0, 5 do
      local bx = 2 + b * 4
      cv:rect(bx, 2, bx + 2, 11, C("2f5a2a")); cv:rect(bx + 1, 3, bx + 1, 4, C("d9b458"))
    end
    cv:rect(9, 15, 18, 16, C("8a6a14"))
    R:piece(cv, x0, y0, LINE)
    R:castShadow(x0, y0 + 2, x0 + 27, y0 + 19, 2)
  end
  crate(60, 88, C("d8b830"), C("a88a1c")); crate(92, 90, C("d8b830"), C("a88a1c")); crate(62, 74, C("d8b830"), C("a88a1c"))
end

-- le comptoir (rangee 5 : y 160..191) ----------------------------------------
R.cur = "counter"
do
  local x0, x1 = R.FX0 + 1, R.FX1 - 1        -- 33..478 : le contour tombe sur le plancher
  local y0, y1 = 155, 190
  local cv = px.canvas(x1 - x0 + 1, y1 - y0 + 1)
  local function Rc(a, b, c2, d, col) cv:rect(a - x0, b - y0, c2 - x0, d - y0, col) end
  -- plateau de chene huile, lames longues
  Rc(x0, y0, x1, 166, OAK[4])
  Rc(x0, y0, x1, y0, OAK[5])
  for y = y0 + 3, 165, 4 do
    for x = x0, x1 do
      local seg = (x + y * 7) // 70
      if (x + y * 7) % 70 == 0 then Rc(x, y - 3, x, y, OAK[2]) end
      if hash(seg, y, 1420) < 0.5 then Rc(x, y, x, y, OAK[3]) end
    end
  end
  Rc(x0, 166, x1, 166, OAK[2])
  -- liseré de laiton, bandeau LED
  Rc(x0, 167, x1, 167, BRASS[3]); Rc(x0, 168, x1, 168, BRASS[1])
  Rc(x0, 169, x1, 169, AMBER[2])
  -- facade de tasseaux sombres
  for x = x0, x1 do
    local u = (x - x0) % 6
    local c = (u == 5) and DARKW[1] or ((u == 0) and DARKW[4] or DARKW[3])
    Rc(x, 170, x, 187, c)
  end
  Rc(x0, 170, x1, 170, C("5a4a3a"))                           -- reflet de la LED
  -- repose-pieds de laiton sur supports
  Rc(x0, 181, x1, 182, BRASS[2]); Rc(x0, 181, x1, 181, BRASS[4]); Rc(x0, 183, x1, 183, BRASS[1])
  for x = x0 + 10, x1 - 10, 48 do Rc(x, 179, x + 1, 184, BRASS[1]) end
  Rc(x0, 188, x1, y1, C("141418"))                             -- socle
  Rc(x0, 188, x1, 188, C("24242a"))
  R:piece(cv, x0, y0, LINE)

  -- objets poses sur le plateau ------------------------------------------
  -- tireuse a trois becs (colonne chromee, poignees de couleur)
  R:stamp(196, 146, {
    "..oo.....oo.....oo..",
    ".oRRo...oYYo...oGGo.",
    ".oRRo...oYYo...oGGo.",
    ".oRro...oYyo...oGgo.",
    "..oo.....oo.....oo..",
    "..oo.....oo.....oo..",
    "ooSSooooooSSooooSSoo",
    "oWWWWWWWWWWWWWWWWWWo",
    "oSSSSSSSSSSSSSSSSSSo",
    "oooSooooooSoooooSooo",
    "...o......o.....o...",
    ".oooooooooooooooooo.",
    ".oKKKKKKKKKKKKKKKKo.",
    ".oooooooooooooooooo.",
  }, { o = LINE, R = C("c8392e"), r = C("8e2620"), Y = BRASS[3], y = BRASS[1], G = C("3f8a3b"), g = C("2a5a28"), S = STEEL[3], W = STEEL[5], K = STEEL[1] })
  -- verres a biere et a vin
  local function glass(gx, gy, beer)
    if beer then
      R:stamp(gx, gy, { "oooo", "oWWo", "oBBo", "oBBo", "oBbo", "oooo" }, { o = LINE, W = C("f4efe4"), B = C("e8a830"), b = C("b87a1c") })
    else
      R:stamp(gx, gy, { "oooo", "oGGo", "oGgo", ".oo.", ".oo.", "oooo" }, { o = LINE, G = C("c8e0e8"), g = C("8fb0bc") })
    end
  end
  glass(146, 156, true); glass(152, 157, true); glass(366, 156, false); glass(372, 157, false); glass(300, 156, true)
  -- bol de citrons
  R:stamp(90, 153, {
    "..oooooo..",
    ".oLLoLLLo.",
    "oLlLLoLlLo",
    "oWWWWWWWWo",
    ".oWWWWWWo.",
    "..oooooo..",
  }, { o = LINE, L = C("f2d64a"), l = C("fbef9a"), W = C("e6e2d8") })
  -- shaker et verre a cocktail
  R:stamp(118, 148, {
    ".oo.",
    "oSSo",
    "oSso",
    "oSSo",
    "oSso",
    "oSSo",
    "oSso",
    "oooo",
  }, { o = LINE, S = STEEL[4], s = STEEL[2] })
  R:stamp(128, 156, { "ooooo", "oPPPo", ".oPo.", "..o..", ".ooo." }, { o = LINE, P = C("ff8ab8") })
  -- terminal de paiement et sous-bocks
  R:stamp(420, 152, {
    "oooooooo",
    "oKKKKKKo",
    "oKggggKo",
    "oKKKKKKo",
    "oKwKwKKo",
    "oKKwKwKo",
    "oooooooo",
  }, { o = LINE, K = C("2a2b30"), g = C("7fd0e8"), w = C("9a9ea6") })
  R:stamp(440, 158, { ".ooo.", "oCCCo", "oCcCo", ".ooo." }, { o = LINE, C = C("e8e0cc"), c = C("c0392b") })
  R:stamp(56, 157, { ".ooo.", "oCCCo", "oCcCo", ".ooo." }, { o = LINE, C = C("e8e0cc"), c = C("3f8a3b") })
  -- lueur ambre de la LED sur le sol, devant le comptoir
  for y = 192, 199 do
    for x = x0, x1 do
      if y <= 196 then R.sun[y * W + x] = true end
    end
  end
end

-- tabourets hauts devant le comptoir -----------------------------------------
local function stool(cx)
  R.cur = "stool"
  local cv = px.canvas(22, 31)                    -- y 193..223
  -- assise ronde en cuir, vue de 3/4
  for y = 0, 11 do
    for x = 0, 21 do
      local dx = (x + 0.5 - 11) / 10.5
      local dy = (y + 0.5 - 4) / 4
      local dyS = (y + 0.5 - 7) / 4
      local d = dx * dx + dy * dy
      if d <= 1 then
        local c = LEATHER[3]
        if d > 0.7 and (dx > 0.3 or dy > 0.4) then c = LEATHER[2] end
        if d < 0.4 and dx < 0 and dy < 0 then c = LEATHER[4] end
        cv:set(x, y, c)
      elseif dy > 0 and dx * dx + dyS * dyS <= 1 then
        cv:set(x, y, (dx > 0.45 or y >= 10) and LEATHER[1] or LEATHER[2])      -- chant
      end
    end
  end
  -- pied chrome, repose-pieds en anneau, embase
  cv:rect(10, 11, 12, 26, STEEL[3]); cv:rect(10, 11, 10, 26, STEEL[5]); cv:rect(12, 11, 12, 26, STEEL[1])
  for x = 3, 18 do
    local dx = (x + 0.5 - 11) / 8
    local yy = 18 + math.floor(math.sqrt(math.max(0, 1 - dx * dx)) * 2 + 0.5)
    local yt = 18 - math.floor(math.sqrt(math.max(0, 1 - dx * dx)) * 2 + 0.5)
    cv:set(x, yy, STEEL[2]); if x < 10 or x > 12 then cv:set(x, yt, STEEL[4]) end
  end
  for y = 26, 30 do
    for x = 2, 19 do
      local dx, dy = (x + 0.5 - 11) / 8.5, (y + 0.5 - 28) / 2.6
      if dx * dx + dy * dy <= 1 then cv:set(x, y, (dy < -0.2) and STEEL[3] or STEEL[1]) end
    end
  end
  R:piece(cv, cx - 11, 193, LINE)
  R:castShadow(cx - 7, 212, cx + 9, 222, 2)
end
stool((doorX - 2) * T + 16); stool((doorX + 2) * T + 16)

-- l'alambic de cuivre (case (8,8) : x 256..287, y 256..287) ---------------
R.cur = "still"
do
  local X0, Y0 = 252, 244
  local cv = px.canvas(50, 48)                    -- x 252..301, y 244..291
  local function Pt(x, y, c) cv:set(x - X0, y - Y0, c) end
  local function Rc(a, b, c2, d, col) cv:rect(a - X0, b - Y0, c2 - X0, d - Y0, col) end
  local function copper(nx, ny)
    -- eclairement d'une normale (lumiere en haut a gauche) -> teinte
    local l = -0.6 * nx - 0.8 * ny
    if l > 0.62 then return CU[6] elseif l > 0.35 then return CU[5] elseif l > 0.0 then return CU[4] elseif l > -0.45 then return CU[3] end
    return CU[2]
  end
  -- pieds d'acier noirci
  Rc(258, 280, 260, 290, C("2a2b31")); Rc(277, 280, 279, 290, C("1d1e22")); Rc(258, 280, 258, 290, C("3e3f46"))
  Rc(266, 283, 270, 289, C("24242a")); Rc(267, 285, 269, 288, C("a8401e")); Rc(268, 286, 268, 287, C("ffb85a"))  -- braise du rechaud
  -- chaudiere : grosse panse
  for y = 259, 285 do
    for x = 254, 282 do
      local dx, dy = (x + 0.5 - 268) / 14, (y + 0.5 - 272) / 13
      local d = dx * dx + dy * dy
      if d <= 1 then
        local c = copper(dx, dy)
        if y == 273 then c = (c == CU[6] or c == CU[5]) and CU[4] or CU[2] end        -- cerclage
        if y == 272 and (x % 4 == 0) then c = CU[6] end                             -- rivets
        Pt(x, y, c)
      end
    end
  end
  -- chapiteau en oignon
  for y = 247, 262 do
    for x = 259, 277 do
      local dx, dy = (x + 0.5 - 268) / 8.5, (y + 0.5 - 256) / 7.5
      local w = dx * dx + dy * dy
      if w <= 1 then Pt(x, y, copper(dx, dy)) end
    end
  end
  Rc(262, 262, 274, 263, CU[2]); Rc(262, 262, 274, 262, CU[4])              -- collerette
  Rc(267, 245, 269, 248, CU[3]); Rc(267, 245, 267, 248, CU[5])              -- bouton
  -- col de cygne vers le serpentin
  local neck = { { 275, 251 }, { 279, 250 }, { 283, 250 }, { 287, 252 }, { 290, 255 }, { 292, 259 } }
  for k = 1, #neck - 1 do
    local ax, ay, bx, by = neck[k][1], neck[k][2], neck[k + 1][1], neck[k + 1][2]
    local n = math.max(math.abs(bx - ax), math.abs(by - ay))
    for s = 0, n do
      local x = math.floor(ax + (bx - ax) * s / n + 0.5)
      local y = math.floor(ay + (by - ay) * s / n + 0.5)
      Pt(x, y - 1, CU[5]); Pt(x, y, CU[4]); Pt(x, y + 1, CU[2])
    end
  end
  -- serpentin : cuve cylindrique cerclee, robinet
  for y = 259, 284 do
    for x = 286, 298 do
      local dx = (x + 0.5 - 292) / 6.5
      local c = (dx < -0.45) and CU[5] or ((dx < 0.1) and CU[4] or ((dx < 0.6) and CU[3] or CU[2]))
      if y == 259 then c = CU[5] end
      if y == 265 or y == 277 then c = CU[2] end
      if y == 266 or y == 278 then c = (dx < 0.1) and CU[6] or CU[4] end
      Pt(x, y, c)
    end
  end
  Rc(287, 260, 297, 260, CU[3])
  Rc(290, 285, 293, 288, C("2a2b31"))
  Rc(284, 281, 286, 282, BRASS[3]); Rc(284, 283, 284, 285, BRASS[2])      -- robinet
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(256, 262, 298, 290, 3)
end

-- table bistrot du fond (case (3,9) : x 96..127, y 288..319) ---------------
R.cur = "table"
do
  local X0, Y0 = 94, 280
  local cv = px.canvas(36, 38)                    -- x 94..129, y 280..317
  local MARB = { C("9a968e"), C("bcb8b0"), C("dcd8d0"), C("efece6") }
  for y = 281, 300 do
    for x = 95, 128 do
      local dx, dy = (x + 0.5 - 112) / 16.5, (y + 0.5 - 289) / 8.5
      local d = dx * dx + dy * dy
      local dyE = (y + 0.5 - 291) / 8.5
      if d <= 1 then
        local c = MARB[3]
        if d > 0.75 and (dx > 0.1 or dy > 0.3) then c = MARB[2] end
        if d < 0.45 and dx < -0.1 and dy < -0.1 then c = MARB[4] end
        -- veines grises
        local v = math.abs((x - 100) * 0.35 - (y - 283) + math.sin(x / 3) * 1.2)
        if v < 0.5 and c ~= MARB[2] then c = MARB[2] end
        cv:set(x - X0, y - Y0, c)
      elseif dy > 0 and dx * dx + dyE * dyE <= 1 then
        cv:set(x - X0, y - Y0, (dx > 0.4) and C("2a2b31") or C("3e3f46"))    -- chant d'acier
      end
    end
  end
  -- pied central et embase
  cv:rect(110 - X0, 300 - Y0, 113 - X0, 312 - Y0, C("2a2b31")); cv:rect(110 - X0, 300 - Y0, 110 - X0, 312 - Y0, C("4a4b53"))
  for y = 312, 316 do
    for x = 101, 123 do
      local dx, dy = (x + 0.5 - 112) / 11, (y + 0.5 - 314) / 2.6
      if dx * dx + dy * dy <= 1 then cv:set(x - X0, y - Y0, (dy < 0) and C("3e3f46") or C("1d1e22")) end
    end
  end
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(98, 290, 126, 316, 2)
  -- bougie dans un photophore
  R:stamp(119, 281, { ".y..", ".Y..", "oWWo", "oWSo", "oooo" }, { o = LINE, y = C("fff2a0"), Y = C("f6a23a"), W = C("f4efe4"), S = C("d9d2c0") })
end

-- a plat : paillasson d'entree ---------
R.cur = "flat"
do
  local mx0, mx1, my0, my1 = doorX * T - 6, doorX * T + T + 5, R.FY1 - 12, R.FY1 - 2
  for y = my0, my1 do
    for x = mx0, mx1 do
      local c = C("26262c")
      if y == my0 or y == my1 or x == mx0 or x == mx1 then c = C("121216")
      elseif y == my0 + 1 or y == my1 - 1 or x == mx0 + 1 or x == mx1 - 1 then c = C("b8457a")
      elseif (x + y) % 3 == 0 then c = C("2e2e35") end
      R:dput(x, y, c)
    end
  end
end

-- ombres des murs, porte ---------------------------------------------------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = C("2a2b31"), postLt = C("4a4b53"), postDk = C("17171b"),
  dark = C("18161a"), dark2 = C("111013"),
  outside = function(x, y, k)                 -- paves de la rue
    if k == 0 then return (hash(x, 1, 1440) < 0.5) and C("18161a") or C("77736b") end
    local u = (x + ((y % 2 == 0) and 0 or 3)) % 6
    return (u == 0) and C("66625a") or ((k == 1) and C("94908a") or C("a19d95"))
  end,
})

R:finish({
  sunK = 1.22,
  furniture = {
    { name = "counter", kind = Tl.BarCounter, over = 14 },
    { name = "stool", kind = Tl.Chair, over = 2 },
    { name = "still", kind = Tl.CopperStill, over = 14 },
    { name = "table", kind = Tl.BackTable, over = 8 },
  },
  -- l'arriere-comptoir n'est jamais accessible : ses meubles sont libres
  flat = { "flat", "back" },
  wallDecor = { "wall_decor" },
  taps = { { "keyTable", "table" } },
  free = { "spawn", "charelSpot", "counterFront" },
  zooms = {
    { "enseigne", 180, 0, 190, 60 },
    { "etagere", 20, 0, 220, 80 },
    { "comptoir", 20, 130, 240, 80 },
    { "comptoir_droite", 260, 130, 240, 80 },
    { "arriere", 280, 30, 220, 130 },
    { "alambic", 220, 220, 120, 100 },
    { "table", 60, 250, 120, 102 },
    { "tabouret", 170, 180, 200, 60 },
  },
})
end)
