-- @livrable
-- Entree de l'immeuble du Dernier appartement (Audun-le-Tiche), rez-de-
-- chaussee. Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre hall_immeuble
--
-- 384x256 : 12x8 cases de 32. Une cage d'escalier de vieil immeuble lorrain,
-- un peu fatiguee mais pas sinistre : carreaux de ciment a motif au sol (usés
-- dans l'axe de la porte), lambris vert bouteille sous une peinture creme
-- jaunie, tableau d'affichage en liege, applique murale qui eclaire chaud.
-- Ce que le jeu rend tapable est peint a sa place exacte :
--   * l'ascenseur en panne (Tile.ElevatorDoor, cases 2..3 du mur du haut) :
--     portes d'acier, affichette « HORS SERVICE » scotchee de travers ;
--   * le pied de l'escalier (Tile.DoorStairs, case 9 du mur du haut) : la
--     volee de marches qui monte, rampe de bois (c'est un portail : on y
--     marche, l'ouverture est controlee comme une porte) ;
--   * les boites aux lettres (Tile.Mailboxes, cases 4..5 du mur du bas) :
--     six boites de metal brun a etiquettes, une a l'etiquette « CHATCHOUX ».
--
-- Grille recalculee comme ImmeubleAudunInterior.ts, comparee a
-- grille_hall_immeuble.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts hallImmeuble > assets-src/cartes/hall_immeuble/grille_hall_immeuble.json"
-- a refaire si ImmeubleAudunInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "hallImmeuble", file = "hall_immeuble", TW = 12, TH = 8, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(doorX - 2, TH - 1, Tl.Mailboxes); R:set(doorX - 1, TH - 1, Tl.Mailboxes)
R:set(2, 0, Tl.ElevatorDoor); R:set(3, 0, Tl.ElevatorDoor)
R:set(9, 0, Tl.DoorStairs)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  returnFromStairs = { 9.5 * T, 1.5 * T },
  mailboxes = { (doorX - 1) * T, (TH - 0.5) * T },
  elevator = { 3 * T, 0.5 * T },
  stairs = { 9.5 * T, 0.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("2a1c24")
local LINE = C("2c2226")
local P = {
  capLt = C("8c8270"), cap = C("776e5e"), miter = C("615a4c"),
  -- peinture creme jaunie (haut du mur), lambris vert bouteille (bas)
  pDeep = C("b9ad88"), pDk = C("cfc39d"), pBase = C("dfd4ae"), pLt = C("ebe2c0"),
  trim = C("8a6a42"), trimLt = C("a8865a"),
  lam = C("3f6a52"), lamDk = C("2f5240"), lamLt = C("5a8a6c"), lamGroove = C("27443a"),
  plinthe = C("5e4a36"), plintheDk = C("46382a"), plintheLt = C("7a634a"),
  lBase = C("cdc19b"), lDk = C("bdb18c"), rBase = C("c9bd97"), rDk = C("b8ac87"),
  bBase = C("b5aa86"), bSeam = C("9c9172"), bLt = C("c8bd98"),
  -- carreaux de ciment
  tBase = C("cdc4ae"), tAlt = C("c6bca4"), tJ = C("9e9682"), tMotif = C("b98a6e"), tMotifDk = C("a0705a"),
  tGrey = C("7d7a72"), tWorn = C("bdb39c"), tLt = C("d8d0bb"),
}

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y == 3 then return P.pDeep end
    if y <= 14 then
      if y == 4 then return P.pDk end
      -- traces d'humidite discretes, peinture plus claire en haut
      if vnoise(x, y, 9, 5101) > 0.72 then return P.pDk end
      return (y <= 6) and P.pLt or P.pBase
    end
    if y == 15 then return P.trimLt elseif y == 16 then return P.trim end
    if y <= 27 then
      -- lambris a lames verticales
      local u = x % 8
      if u == 0 then return P.lamGroove elseif u == 1 then return P.lamLt elseif u == 7 then return P.lamDk end
      return P.lam
    end
    return (y == 28) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe)
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.pLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return P.plintheDk end
    if d == T - 2 or d == T - 3 then return P.plinthe end
    if d >= T - 8 then return left and P.lam or P.lamDk end
    if (y % 12) == 0 then return left and P.lDk or P.rDk end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- ------------------------------------------------------------------ sol : carreaux de ciment
-- carreaux de 16 a motif de fleur en quatre quarts (motif complet sur 32),
-- bordure de carreaux gris le long des murs, use au milieu (passage)
R:paintFloor(function(x, y)
  local fx, fy = x - R.FX0, y - R.FY0
  local u, v = fx % 16, fy % 16
  if u == 15 or v == 15 then return P.tJ end
  local bx, by = fx // 16, fy // 16
  local nbx, nby = (R.FX1 - R.FX0 + 1) // 16, (R.FY1 - R.FY0 + 1) // 16
  if bx == 0 or by == 0 or bx == nbx - 1 or by == nby - 1 then
    return (hash(bx, by, 5201) < 0.3) and C("727068") or P.tGrey
  end
  -- quart de motif : centre de la fleur au coin commun de 4 carreaux
  local cx = (bx % 2 == 0) and 15 or 0
  local cy = (by % 2 == 0) and 15 or 0
  local dx, dy = math.abs(u - cx), math.abs(v - cy)
  local col = ((bx + by) % 2 == 0) and P.tBase or P.tAlt
  local r = math.sqrt(dx * dx + dy * dy)
  if r < 2.6 then col = P.tMotif
  elseif r < 3.6 then col = P.tMotifDk
  elseif (dx < 1 and dy < 7) or (dy < 1 and dx < 7) then col = P.tMotif
  elseif math.abs(dx - dy) < 0.8 and r > 5 and r < 8 then col = P.tMotifDk end
  -- usure dans l'axe porte -> escalier
  local wear = vnoise(x, y, 7, 5202)
  local inPath = (math.abs(x - 210) < 34 and y > 120) or (math.abs(x - 300) < 20 and y < 130) or (y > 110 and y < 150 and x > 200 and x < 310)
  if inPath and wear > 0.5 and col ~= P.tJ then
    if col == P.tMotif or col == P.tMotifDk then col = C("b07a62") else col = P.tWorn end
  end
  if u == 0 or v == 0 then col = (col == P.tBase or col == P.tAlt or col == P.tWorn) and P.tLt or col end
  return col
end)

-- ------------------------------------------------------------------ a plat : paillasson, prospectus, traces mouillees
R.cur = "flat"
do
  -- paillasson coco devant la sortie
  local x0, x1, y0, y1 = 197, 238, 214, 223
  for y = y0, y1 do for x = x0, x1 do
    local c = C("8a6a3e")
    if y == y0 or y == y1 or x == x0 or x == x1 then c = C("5c4428")
    elseif (x + y) % 3 == 0 then c = C("7a5c34") elseif hash(x, y, 5301) < 0.1 then c = C("a07c4a") end
    R:dput(x, y, c)
  end end
  -- prospectus tombes au pied des boites aux lettres
  local function flyer(x0, y0, w, h, col, stripe)
    R:drect(x0, y0, x0 + w, y0 + h, LINE)
    R:drect(x0 + 1, y0 + 1, x0 + w - 1, y0 + h - 1, col)
    R:drect(x0 + 2, y0 + 2, x0 + w - 2, y0 + 3, stripe)
    R:drect(x0 + 2, y0 + 5, x0 + w - 4, y0 + 5, C("9a9488"))
  end
  flyer(140, 205, 13, 9, C("f2efe2"), C("d0463c"))
  flyer(158, 211, 11, 8, C("f6e3a0"), C("3a6aa8"))
  -- traces de pas mouillees (on vient de la pluie)
  for k = 0, 5 do
    local x, y = 214 + ((k % 2 == 0) and -4 or 4), 200 - k * 15
    R:drect(x, y, x + 3, y + 5, C("b2a88f")); R:drect(x + 1, y - 2, x + 2, y - 1, C("b2a88f"))
  end
end

-- ------------------------------------------------------------------ ascenseur en panne (mur du haut, cases 2..3)
R.cur = "elevator"
do
  local x0, x1 = 68, 123
  local ST = { C("4c545b"), C("6a737b"), C("8d969e"), C("b0b8bf") }
  -- encadrement
  R:drect(x0 - 2, 3, x1 + 2, 28, LINE)
  R:drect(x0 - 1, 4, x1 + 1, 28, ST[2]); R:drect(x0 - 1, 4, x1 + 1, 5, ST[3])
  -- deux vantaux d'acier brosse
  local mid = (x0 + x1) // 2
  for y = 6, 28 do for x = x0 + 2, x1 - 2 do
    local c = ST[3]
    if (x + y * 3) % 7 == 0 then c = ST[4] end
    if x == mid or x == mid + 1 then c = ST[1] end
    if x == x0 + 2 or x == mid + 2 then c = ST[4] end
    if x == mid - 1 or x == x1 - 2 then c = ST[2] end
    R:dput(x, y, c)
  end end
  R:drect(x0 + 2, 6, x1 - 2, 6, ST[4])
  -- voyant d'etage eteint au-dessus
  R:drect(mid - 4, 0, mid + 5, 3, LINE); R:drect(mid - 3, 1, mid + 4, 2, C("3a2a2a"))
  -- affichette « HORS SERVICE » scotchee de travers
  local paper = px.canvas(44, 15)
  for y = 0, 14 do for x = 0, 43 do paper:set(x, y, C("f4f0e2")) end end
  for x = 0, 43 do paper:set(x, 14, C("d6d0bd")) end
  local function textOn(cv, x0t, y0t, str, col)
    local x = x0t
    for k = 1, #str do
      local ch = str:sub(k, k)
      if ch == " " then x = x + 3 else
        local g = I.GLYPH[ch]
        for j = 1, 5 do for i = 1, #g[j] do if g[j]:sub(i, i) == "#" then cv:set(x + i - 1, y0t + j - 1, col) end end end
        x = x + #g[1] + 1
      end
    end
  end
  textOn(paper, 3, 2, "HORS", C("c0392b"))
  textOn(paper, 3, 8, "SERVICE", C("c0392b"))
  -- posee de travers : chaque colonne de lettres descend d'un cran (cisaillement
  -- par paliers de 12 px tombant entre deux lettres : elles restent lisibles)
  local px0, py0 = 73, 8
  for y = 0, 14 do for x = 0, 43 do R:dput(px0 + x, py0 + y + (x + 2) // 12, paper:get(x, y)) end end
  for x = 0, 43 do R:dput(px0 + x, py0 - 1 + (x + 2) // 12, C("c9c2ad")) end  for _, s in ipairs({ { 72, 7 }, { 112, 10 } }) do R:drect(s[1], s[2], s[1] + 4, s[2] + 1, C("e6d98a")) end
  R:shade(R.wallShadow, x1 + 3, 5, x1 + 4, 28)
end
-- bouton d'appel (eteint), a droite de l'ascenseur
R.cur = "wall_decor"
R:drect(128, 13, 134, 22, LINE); R:drect(129, 14, 133, 21, C("a9b1b8")); R:drect(130, 16, 132, 18, C("6a5050")); R:dput(130, 16, C("8a7070"))

-- ------------------------------------------------------------------ tableau d'affichage en liege
do
  local x0, x1, y0, y1 = 162, 222, 4, 24
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, C("8a6438"))
  for y = y0 + 2, y1 - 2 do for x = x0 + 2, x1 - 2 do
    R:dput(x, y, (hash(x, y, 5401) < 0.25) and C("b98c5a") or C("c79c68"))
  end end
  -- affiches punaisees
  local function note(nx, ny, w, h, col, lines, pin)
    R:drect(nx, ny, nx + w, ny + h, col)
    R:drect(nx + w, ny + 1, nx + w, ny + h, C("bdb6a2"))
    for k, ly in ipairs(lines) do R:drect(nx + 2, ny + ly, nx + w - 2 - (k % 2) * 3, ny + ly, C("8a8478")) end
    R:dput(nx + w // 2, ny + 1, pin)
  end
  note(166, 7, 13, 14, C("f4f0e2"), { 4, 6, 8, 10 }, C("d0463c"))
  note(183, 6, 11, 9, C("f6e3a0"), { 4, 6 }, C("3a6aa8"))
  note(197, 8, 9, 13, C("e8f0f4"), { 4, 6, 8 }, C("4a9a5a"))
  note(209, 6, 10, 10, C("f2d0d6"), { 4, 6 }, C("d0463c"))
  R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 2)
end
-- applique murale (lumiere chaude), entre le tableau et l'escalier
do
  R:drect(250, 5, 258, 13, LINE)
  R:drect(251, 6, 257, 12, C("f3d58b")); R:drect(251, 6, 254, 8, C("fbeab8")); R:drect(256, 9, 257, 12, C("d9a94e"))
  R:drect(253, 13, 255, 15, C("6a5a40"))
end

-- ------------------------------------------------------------------ pied de l'escalier (case 9 du mur du haut)
R.cur = "stairs"
do
  local x0, x1 = 290, 317
  local ST = { C("6e5f4e"), C("8a7a64"), C("a8977c"), C("c2b294") }
  -- ouverture : cage sombre, marches qui montent en s'eloignant (plus petites, plus sombres)
  R:drect(x0 - 2, 2, x1 + 2, 31, LINE)
  for y = 3, 31 do
    for x = x0, x1 do
      local k = (31 - y) // 5               -- numero de marche (0 = la plus proche)
      local r = (31 - y) % 5
      local c
      if r == 4 then c = ST[4] elseif r == 3 then c = ST[3] else c = ST[2] end
      if k >= 3 then c = (r >= 3) and ST[2] or ST[1] end
      if k >= 5 then c = C("3e352c") end
      R:dput(x, y, c)
      R.door[y * W + x] = true
    end
  end
  -- mur de la cage a gauche, rampe de bois
  for y = 3, 31 do R:dput(x0, y, C("4a3f33")); R:dput(x0 + 1, y, C("5a4d3e")) end
  for y = 6, 31 do
    local hx = x0 + 3 + (31 - y) // 6
    R:dput(hx, y - 6, C("8a5a34")); R:dput(hx, y - 5, C("5e3b22"))
  end
  for _, by in ipairs({ 20, 26 }) do for y = by, by + 5 do R:dput(x0 + 4 + (31 - by) // 6, y, C("5e3b22")) end end
end
-- autour de l'escalier, le mur garde sa peinture : rien a faire

-- ------------------------------------------------------------------ boites aux lettres (mur du bas, cases 4..5)
R.cur = "mailboxes"
do
  local x0, x1, y0, y1 = 131, 188, 226, 253
  local M = { C("4e3a2a"), C("6a5038"), C("86684a"), C("a08260") }
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, M[2])
  -- 3 x 2 boites
  local bw, bh = 18, 13
  for j = 0, 1 do
    for i = 0, 2 do
      local bx, by = x0 + 1 + i * (bw + 1), y0 + 1 + j * (bh + 1)
      R:drect(bx, by, bx + bw - 1, by + bh - 1, M[3])
      R:drect(bx, by, bx + bw - 1, by, M[4]); R:drect(bx, by, bx, by + bh - 1, M[4])
      R:drect(bx + bw - 1, by + 1, bx + bw - 1, by + bh - 1, M[1])
      R:drect(bx + 3, by + 3, bx + bw - 4, by + 4, M[1])                   -- fente
      R:drect(bx + 3, by + 7, bx + 11, by + 10, C("efe8d4"))               -- etiquette
      R:dput(bx + bw - 4, by + 8, C("d9c27a")); R:dput(bx + bw - 4, by + 9, C("8f6c22"))   -- serrure
      for k = 0, 2 do R:dput(bx + 4 + k * 2, by + 8, C("8a8478")); R:dput(bx + 5 + k * 2, by + 9, C("8a8478")) end
    end
  end
  -- l'etiquette de ChatChoux (boite du milieu, en haut) : un petit chat dessine
  local bx, by = x0 + 1 + (bw + 1), y0 + 1
  R:drect(bx + 3, by + 7, bx + 11, by + 10, C("f6e3a0"))
  R:stamp(bx + 5, by + 7, { "o.o", "ooo", ".o." }, { o = C("3a3434") })
end

-- ------------------------------------------------------------------ ombres des murs, porte
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.plintheLt, postDk = P.plintheDk,
  dark = C("2c2a2a"), dark2 = C("201e1f"),
  outside = function(x, y, k)                 -- pave gris mouille d'Audun-le-Tiche
    if k == 0 then return C("2c2a2a") end
    local u = (x + ((y // 4) % 2) * 4) % 8
    return (u == 0 or y % 4 == 3) and C("5e5b56") or ((k == 1) and C("7d7a74") or C("8a8780"))
  end,
})

R:finish({
  shadeK = 0.86,
  portals = { [Tl.Exit] = true, [Tl.DoorStairs] = true },
  wallDecor = { "wall_decor", "elevator", "mailboxes", "stairs" },
  flat = { "flat" },
  taps = { { "mailboxes", "mailboxes" }, { "elevator", "elevator" } },
  free = { "spawn", "returnFromStairs" },
  zooms = {
    { "ascenseur", 40, 0, 140, 60 },
    { "escalier", 230, 0, 140, 70 },
    { "boites", 100, 180, 160, 76 },
    { "sol", 60, 60, 260, 120 },
  },
})
end)
