-- @livrable
-- Grand salon de la maison de ChatChoux et Choupisson (Est de la Moselle
-- frontaliere, derniere carte du jeu). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre salon_moselle
--
-- 768x512 : 24x16 cases de 32. Le coeur de la maison, « enfin heureux dans
-- leur foyer » : parquet chene miel a grandes lames, murs ecru a cimaise de
-- bois clair, soleil dore de 17 h par la grande fenetre nord. Tout est beau,
-- mais vecu (brief du narrative-designer, §1 : S01..S26 et trois oeufs).
-- Ce que la grille rend solide est peint sur ses cases exactes :
--   * meuble tele (1, 5..7) et grande tele au mur ouest ; canape anthracite
--     (5, 5..7) face a la tele ; fauteuil velours (3, 9) ;
--   * etagere a souvenirs (2..4, 1) en trois baies (etudes, stages, voyages) ;
--   * cuisine ouverte (10..17, 1) : frigo creme a aimants, plaque sous la
--     hotte, evier sous la petite fenetre, plan de travail ; ilot (11..14, 4) ;
--   * table a manger (11..13, 9..10) et six chaises depareillees ;
--   * escalier (20, 0) qui monte, porte-fenetre du jardin (23, 8) au mur est,
--     porte d'entree (12, 15) au mur sud (portails, ouverture controlee).
-- Restent degages : depart (12, 13), arrivees (20, 1) et (22, 8), et la zone
-- de ChatChoux et Choupisson (7..8, 11) : sol calme.
--
-- Teintes reservees (tests de fumee) : celles des PNJ et des tuiles de repli
-- (maison_moselle.lua, H.FORBID), refusees au build.
--
-- Grille recalculee comme SalonMoselleInterior (MoselleInterieurs.ts),
-- comparee a grille_salon_moselle.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts salonMoselle > assets-src/cartes/salon_moselle/grille_salon_moselle.json"
-- a refaire si MoselleInterieurs.ts change), puis controle au pixel.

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
local R = I.room(px, { id = "salonMoselle", file = "salon_moselle", TW = 24, TH = 16, dir = DIR })
local TW, TH, T, W = R.TW, R.TH, R.T, R.W
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
R:set(12, TH - 1, Tl.Exit)
R:set(20, 0, Tl.DoorStairs)
R:set(23, 8, Tl.DoorRoom)
for y = 5, 7 do R:set(1, y, Tl.TvStand); R:set(5, y, Tl.Sofa) end
R:set(3, 9, Tl.Chair)
for x = 2, 4 do R:set(x, 1, Tl.Shelf) end
for x = 10, 17 do R:set(x, 1, Tl.KitchenUnit) end
for x = 11, 14 do R:set(x, 4, Tl.KitchenUnit) end
for y = 9, 10 do for x = 11, 13 do R:set(x, y, Tl.DinerTable) end end
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({
  spawn = c(12, 13), chatchouxSpot = c(7, 11), choupissonSpot = c(8, 11),
  tv = c(1, 6), sofa = c(5, 6), armchair = c(3, 9), kitchen = { 14 * T, 1.5 * T },
  diningTable = { 12.5 * T, 10 * T }, shelf = c(3, 1), stairs = c(20, 0), gardenDoor = c(23, 8),
  from_jardinMoselle = c(22, 8), from_couloirMoselle = c(20, 1),
})

local d = I.pen(R)
local function obj(x0, y0, x1, y1, fn, line) local ln = LINE; if line == false then ln = nil end; return I.objAt(R, x0, y0, x1, y1, ln, fn) end

-- ------------------------------------------------------------------ murs : ecru, cimaise de bois clair, plinthes blanches
H.walls(R, {
  lower = { C("dccca6"), C("e7dbbc") },
  sideLower = { C("d6c7a2"), C("e2d5b6") },
})

-- ------------------------------------------------------------------ sol : parquet chene miel a grandes lames
local floor = H.parquet(R, { seed = 7101 })
R:paintFloor(function(x, y) return floor(x, y) end)

-- ================================================================== MURS : decor mural
R.cur = "wall_decor"

-- S09 guirlande d'ampoules chaudes au-dessus de la grande fenetre
I.garland(R, 166, 314, 1, { wire = C("5a4632"), sag = 3, spans = 2, step = 13, first = 6,
  bulbs = { C("f8d47a"), C("f6b45a"), C("fbe3a0") }, glow = C("fff4cf") })

-- S08 grande fenetre nord : croisillons blancs, rideau de lin, ciel dore, cime d'un pommier
I.windowTop(R, 196, 283, 7, 27, {
  line = LINE, frame = { C("cfc8b8"), C("f3efe4"), C("fdfbf5") },
  panes = 3, hbar = 0.45, view = H.viewGarden(true), glint = C("fdf6dc"),
  sill = { C("bfb5a0"), C("ece5d4"), C("faf6ec") },
  curtain = { C("cbbd9a"), C("e6dabb"), C("f3ead2") }, cw = 7, cDrop = 3, tie = P.mustard[3],
  rod = { C("6a4a2a"), C("a07a46") },
  sun = { len = 150, slope = 0.55 },
})

-- S07 cadre dore a photo sepia (le couple et une petite pieuvre blanche),
-- entre deux petits paysages (falaise et mer ; chevalement rouille)
I.frame(R, 99, 3, 122, 21, { line = LINE, frame = { P.gold[1], P.gold[3], P.gold[4] }, border = 2, mat = C("f4ecd6"), paint = H.sepiaPhoto })
I.frame(R, 72, 6, 91, 19, { line = LINE, frame = { C("6a4a2a"), C("8a6238"), C("a8804e") }, border = 2, paint = H.scenes.cliff })
I.frame(R, 130, 6, 149, 19, { line = LINE, frame = { C("6a4a2a"), C("8a6238"), C("a8804e") }, border = 2, paint = H.scenes.chevalement })

-- horloge murale ronde (entre la fenetre et la cuisine)
do
  local cx, cy = 303, 14
  d.e(cx, cy, 7, 7, LINE); d.e(cx, cy, 6, 6, P.copper[2]); d.e(cx, cy, 5, 5, P.cream[4])
  for _, a in ipairs({ { 0, -4 }, { 4, 0 }, { 0, 4 }, { -4, 0 } }) do d.p(cx + a[1], cy + a[2], P.anth[2]) end
  d.v(cx, cy - 3, cy, P.anth[1]); d.h(cx, cx + 3, cy, P.anth[1]); d.p(cx, cy, P.apple[2])
  R:shade(R.wallShadow, cx + 7, cy - 4, cx + 8, cy + 6)
end

-- S11 hotte et rail de casseroles de cuivre ; credence en zellige turquoise sombre
do
  -- credence : carreaux 6x4 en quinconce, emailles (reflets), derriere le plan de travail
  for y = 18, 31 do
    for x = 384, 575 do
      local row = (y - 18) // 4
      local u = (x - 384 + ((row % 2) * 3)) % 6
      local v = (y - 18) % 4
      local cc = P.teal[2]
      if v == 3 or u == 5 then cc = C("d9cfb4")
      elseif hash((x - 384 + (row % 2) * 3) // 6, row, 7301) < 0.35 then cc = P.teal[3]
      elseif hash((x - 384 + (row % 2) * 3) // 6, row, 7302) < 0.2 then cc = P.teal[1] end
      if v == 0 and u == 0 and cc ~= C("d9cfb4") then cc = P.teal[4] end
      d.p(x, y, cc)
    end
  end
  d.h(384, 575, 17, C("c7b994"))
  -- hotte cheminee (inox creme) au-dessus de la plaque
  local hx0, hx1 = 400, 432
  obj(hx0, 0, hx1, 16, function(o)
    o.r(410, 0, 422, 6, C("d5d2c8")); o.v(410, 0, 6, C("eeebe2")); o.v(422, 0, 6, C("aeaaa0"))
    for k = 0, 9 do o.h(hx0 + math.max(0, 9 - k), hx1 - math.max(0, 9 - k), 7 + k, (k == 9) and C("8e8a80") or C("d5d2c8")) end
    o.h(hx0 + 2, hx1 - 2, 15, C("aeaaa0"))
    for k = 0, 8 do o.p(hx0 + 9 - k, 7 + k, C("eeebe2")) end
    o.r(414, 13, 418, 14, C("6c6a64"))
  end)
  -- rail et casseroles de cuivre (deux a gauche, une a droite + louche)
  d.h(386, 398, 16, P.brass[2]); d.h(434, 446, 16, P.brass[2])
  local function pan(x, r, handleUp)
    local Cu = P.copper
    d.v(x, 17, 19, P.brass[1])
    obj(x - r, 20, x + r, 20 + r * 2 - 1, function(o)
      o.e(x, 20 + r - 1, r - 0.5, r - 0.5, Cu[3])
      o.e(x - 1, 20 + r - 2, r - 2, r - 2, Cu[4])
      o.e(x + 1, 20 + r, r - 2.5, r - 2.5, Cu[2])
      o.p(x - r + 2, 20 + r - 3, C("f6cf9c"))
    end)
    d.p(x, 19, Cu[1])
  end
  pan(390, 5); pan(398, 3); pan(440, 4)
  d.v(445, 17, 26, P.grey[3]); d.r(444, 26, 446, 28, P.grey[2])   -- louche
end

-- S12 petite fenetre au-dessus de l'evier, pot d'herbes, torchon a carreaux
I.windowTop(R, 460, 499, 3, 16, {
  line = LINE, frame = { C("cfc8b8"), C("f3efe4"), C("fdfbf5") }, panes = 2,
  view = H.viewGarden(true), sill = { C("bfb5a0"), C("ece5d4"), C("faf6ec") },
  sun = { len = 80, slope = 0.55 },
})
H.pottedPlant(d, 466, 16, { pot = P.apple, r = 3, leaf = P.green, tall = false })
H.pottedPlant(d, 492, 16, { pot = P.teal, r = 2, leaf = { P.green[1], P.green[2], P.sage[3], P.sage[4] } })

-- S14 etagere murale a bocaux (6 bocaux : pates, epices, confiture doree)
do
  d.h(518, 569, 14, LINE); d.h(519, 568, 13, C("a87a46")); d.h(519, 568, 12, C("c99a5e"))
  d.p(522, 15, C("6a4a2a")); d.p(565, 15, C("6a4a2a"))
  local fills = { C("efd9a0"), C("c8643a"), C("e8b43a"), C("7a4a2a"), C("d9c27a"), C("b8402e") }
  for k = 0, 5 do H.jar(d, 520 + k * 8, 11, fills[k + 1], (k % 2 == 0) and P.copper[2] or P.teal[2]) end
  R:shade(R.wallShadow, 520, 15, 569, 15)
end

-- S26 plante suspendue (macrame) dont les feuilles retombent sur le mur
I.hangingPlant(R, 607, 1, { line = LINE, cord = C("e6dcc2"), pot = { C("9a5a36"), C("c47a4a"), C("de9a66") },
  leaf = P.green, potW = 6, cordLen = 7, trail = 20, bottom = 30, stems = { -7, -3, 2, 6 } })

-- S20 trois petits cadres en escalier qui suivent la montee
I.frame(R, 677, 15, 692, 27, { line = LINE, frame = { C("e6e0d2"), C("f6f2ea"), C("fdfbf6") }, border = 2, paint = H.scenes.prairie })
I.frame(R, 697, 10, 712, 22, { line = LINE, frame = { P.anth[1], P.anth[2], P.anth[3] }, border = 2, paint = H.couplePhoto(C("d9e8ea"), { dy = 1 }) })
I.frame(R, 717, 4, 732, 16, { line = LINE, frame = { C("6a4a2a"), C("8a6238"), C("a8804e") }, border = 2, paint = H.scenes.mer })

-- S21 toise au mur est (bande du mur : la hauteur va vers le haut du mur, a
-- droite) : regle de bois clair, 4 traits de crayon, une petite etoile en bas
do
  local y0 = 120
  d.r(739, y0, 763, y0 + 3, C("d9b57a")); d.h(739, 763, y0, C("ecd09a")); d.h(739, 763, y0 + 3, C("a8804e"))
  for x = 741, 762, 3 do d.p(x, y0 + 1, C("8a6238")) end
  local marks = { { 744, C("e8dc8a") }, { 749, C("b98a5a") }, { 754, C("e8dc8a") }, { 758, C("b98a5a") } }
  for _, m in ipairs(marks) do d.v(m[1], y0 + 5, y0 + 10, m[2]) end
  d.s(739, y0 + 6, { ".y.", "yyy", ".y." }, { y = C("f2d24a") })
  R:shade(R.wallShadow, 739, y0 + 4, 763, y0 + 4)
end

-- Oe1 patere vide (veste perdue de Choupisson) et S24 tableau a cles, au mur
-- ouest pres de l'entree (la bande du mur sud est trop fine : doute 12)
do
  -- patere : planchette, deux crochets ; echarpe rayee sur l'un, post-it jaune sur l'autre
  local y0 = 404
  d.r(14, y0, 18, y0 + 30, LINE); d.r(15, y0 + 1, 17, y0 + 29, C("b88a52")); d.v(15, y0 + 1, y0 + 29, C("d4a86a"))
  d.r(19, y0 + 6, 21, y0 + 7, P.brass[3]); d.r(19, y0 + 22, 21, y0 + 23, P.brass[3])
  -- echarpe qui pend (rayures turquoise et rouge pomme) vers le sol (a droite)
  for x = 19, 28 do
    for y = y0 + 3, y0 + 11 do
      local cc = (((x + y) // 2) % 2 == 0) and P.teal[3] or P.apple[3]
      if y == y0 + 3 or y == y0 + 11 then cc = LINE end
      d.p(x, y, cc)
    end
  end
  for y = y0 + 4, y0 + 10, 2 do d.p(29, y, P.cream[3]) end
  -- crochet vide, post-it jaune avec une petite veste dessinee
  d.r(20, y0 + 16, 29, y0 + 26, LINE); d.r(21, y0 + 17, 28, y0 + 25, C("f4e27a"))
  d.s(21, y0 + 18, { ".bb.bb.", "bbbbbbb", ".bbbbb.", ".bb.bb.", ".bbbbb.", ".bbbbb." }, { b = C("5a6a8a") })
  -- tableau a cles : planchette, 6 crochets, cles a pastilles de couleur
  local ky = 440
  d.r(9, ky, 26, ky + 28, LINE); d.r(10, ky + 1, 25, ky + 27, C("c99a5e")); d.h(10, 25, ky + 1, C("deb57c")); d.v(25, ky + 2, ky + 27, C("a87a46"))
  local tags = { P.apple[3], P.teal[3], P.mustard[3], C("7aa65a"), C("8a6ab0"), P.cream[4] }
  for k = 0, 5 do
    local yy = ky + 3 + k * 4
    d.p(13, yy, P.brass[2])
    d.h(14, 19, yy, C("a9afb4")); d.p(20, yy, C("6c737a"))
    d.r(21, yy - 1, 23, yy + 1, tags[k + 1])
  end
  R:shade(R.wallShadow, 27, ky + 1, 27, ky + 28)
end

-- ================================================================== ESCALIER (20, 0)
R.cur = "stairs"
I.stairsUp(R, 20, {
  line = LINE, inset = 3,
  steps = { C("86643f"), C("c79e66"), C("ddb87e"), C("efd29e") },
  wall = { C("b8a882"), C("cdbf9c") }, rail = { C("2a2a2e"), C("3e3e44") },
  glow = C("f6dca0"), glow2 = C("fbe8bc"),
})
-- lumiere chaude de l'etage qui descend l'escalier, sur le palier
do
  local warm = R:tintMask(function(p, c) return I.mix(p, c, "f7c46e", 0.2) end)
  R:ellipseMask(warm, 656, 36, 24, 16)
end

-- ================================================================== PORTE-FENETRE DU JARDIN (23, 8), mur est
-- Dans la bande du mur est, la hauteur du mur va de la plinthe (x 736) vers
-- le haut du mur (x 767) : terrasse et herbe pres du sol, feuillage du pommier
-- au milieu, ciel dore en haut. Trois carreaux, poignee de laiton, voilage.
R.cur = "garden_door"
do
  local y0, y1 = 257, 286
  local x0, x1 = 737, 765
  d.r(x0, y0 - 1, x1 + 1, y1 + 1, LINE)
  d.r(x0, y0, x1, y1, C("f1ece0"))
  for y = y0 + 2, y1 - 2 do
    for x = x0 + 2, x1 - 2 do
      local h = x - x0          -- 0 = pres du sol, 28 = haut de la porte
      local cc
      if h <= 5 then cc = ((x + y) % 5 == 0) and C("c9a878") or C("dcc49a")            -- terrasse
      elseif h <= 9 then cc = ((y * 7 + x) % 6 == 0) and C("8fc062") or C("6fa84e")     -- herbe
      elseif h <= 19 then
        cc = (vnoise(x, y, 4, 7401) > 0.5) and P.green[3] or P.green[2]
        if h >= 17 and vnoise(x, y, 5, 7402) > 0.6 then cc = P.sky[1] end
      else cc = (h >= 25) and P.sky[3] or P.sky[2] end
      d.p(x, y, cc)
      R.door[y * W + x] = true
    end
  end
  -- pommes du pommier
  for _, a in ipairs({ { 750, 262 }, { 753, 271 }, { 748, 278 }, { 755, 281 } }) do d.p(a[1], a[2], P.apple[3]); d.p(a[1], a[2] + 1, P.apple[2]) end
  -- montants : trois carreaux (deux traverses), cadre blanc
  for _, bx in ipairs({ 746, 756 }) do d.v(bx, y0 + 1, y1 - 1, C("f1ece0")); d.v(bx + 1, y0 + 1, y1 - 1, C("cfc8b8")) end
  d.h(x0 + 1, x1 - 1, y0 + 1, C("fdfbf5")); d.h(x0 + 1, x1 - 1, y1 - 1, C("cfc8b8"))
  d.v(x0 + 1, y0 + 1, y1 - 1, C("cfc8b8"))
  -- voilage blanc tire sur le bas de la porte (cote sud), plis
  for y = y1 - 7, y1 - 2 do for x = x0 + 2, x1 - 2 do if (y + x // 3) % 3 ~= 0 then d.p(x, y, C("f6f2e6")) else d.p(x, y, C("e2dccc")) end end end
  -- poignee de laiton
  d.r(744, y0 + 2, 745, y0 + 4, P.brass[3]); d.p(744, y0 + 2, P.brass[4])
end
-- S22 petit paillasson devant (a plat)
R.cur = "flat"
do
  local x0, x1, y0, y1 = 712, 729, 262, 282
  for y = y0, y1 do for x = x0, x1 do
    local cc = C("9a7448")
    if x == x0 or x == x1 or y == y0 or y == y1 then cc = C("6e5232") elseif (x + y) % 3 == 0 then cc = C("86643c") end
    d.p(x, y, cc)
  end end
end

-- ================================================================== A PLAT : tapis, paillasson, chaussures
R.cur = "flat"
-- S05 tapis de salon bleu canard et creme, motif geometrique doux, franges
I.rug(R, 72, 146, 200, 272, {
  base = C("2e6a74"), border = { C("1f4c54"), C("e9dfc4") }, fringe = C("e9dfc4"), fringeSide = "x",
  motif = function(x, y, u, v, w, h)
    if u <= 5 or v <= 5 or u >= w - 5 or v >= h - 5 then
      if u == 3 or v == 3 or u == w - 3 or v == h - 3 then return C("e9dfc4") end
      return C("265e67")
    end
    -- losanges creme sur fond canard
    local a, b = (u - 6) % 24, (v - 6) % 24
    local m = math.abs(a - 12) + math.abs(b - 12)
    if m == 9 or m == 10 then return C("e9dfc4") end
    if m <= 2 then return C("d3a332") end
    if (a == 0 or b == 0) and m > 12 then return C("3a7c86") end
    return nil
  end,
})
-- S18 tapis de jute sous la table, deux tons, tres discret
I.rug(R, 330, 266, 470, 378, {
  base = C("c8ad7c"), border = { C("a88c5c"), C("bca06e") },
  motif = function(x, y, u, v) if (u + v * 2) % 6 == 0 then return C("bfa371") end; if v % 8 == 4 then return C("c2a674") end; return nil end,
})
-- Oe2 paillasson « MOIEN » devant la porte d'entree (bonjour en luxembourgeois)
do
  local x0, x1, y0, y1 = 386, 413, 458, 477
  for y = y0, y1 do for x = x0, x1 do
    local cc = C("a07a48")
    if x == x0 or x == x1 or y == y0 or y == y1 then cc = C("5e4428")
    elseif x == x0 + 1 or x == x1 - 1 or y == y0 + 1 or y == y1 - 1 then cc = C("7a5a34")
    elseif (x + y) % 3 == 0 then cc = C("946e40") end
    d.p(x, y, cc)
  end end
  R:text(390, 465, "MOIEN", C("4a3420"))
end
-- S25 chaussures en vrac : deux paires de baskets (une renversee), bottes de pluie jaunes
do
  local function sneaker(x, y, body, sole, flip)
    obj(x, y, x + 11, y + 5, function(o)
      if flip then
        o.r(x, y + 1, x + 10, y + 4, sole); o.h(x + 1, x + 9, y + 2, C("cfc6b4"))
        for k = x + 1, x + 9, 2 do o.p(k, y + 3, C("bdb4a2")) end
      else
        o.r(x, y + 2, x + 10, y + 4, body); o.r(x + 5, y, x + 10, y + 3, body)
        o.h(x, x + 11, y + 5, sole); o.p(x + 7, y + 1, P.white); o.p(x + 8, y + 2, P.white); o.h(x + 1, x + 4, y + 2, P.white)
      end
    end)
  end
  sneaker(452, 456, P.apple[3], P.cream[4], false)
  sneaker(458, 464, P.apple[3], P.cream[4], true)
  sneaker(474, 458, P.teal[3], P.cream[4], false)
  sneaker(478, 467, P.teal[3], P.cream[4], false)
  -- petites bottes de pluie jaunes
  for k, bx in ipairs({ 496, 503 }) do
    obj(bx, 455 + k, bx + 5, 469 + k, function(o)
      o.r(bx, 455 + k, bx + 4, 466 + k, C("e8c64a")); o.v(bx, 455 + k, 466 + k, C("f4dc7a"))
      o.r(bx, 466 + k, bx + 5, 469 + k, C("c9a232")); o.h(bx, bx + 5, 469 + k, C("8a6a20"))
    end)
  end
end

-- ================================================================== MEUBLE TELE (1, 5..7) et S01 grande tele au mur ouest
R.cur = "tv"
do
  -- meuble bas, bois clair : plateau, chant est avec deux tiroirs, face sud
  obj(33, 162, 62, 255, function(o)
    o.r(33, 162, 59, 248, C("d6b07a"))
    o.h(33, 59, 162, C("e8c896")); o.v(33, 162, 248, C("e8c896"))
    for y = 166, 246, 6 do o.h(35, 58, y, C("cfa872")) end
    o.r(60, 163, 62, 248, C("b08652"))               -- chant est (tiroirs)
    o.h(60, 62, 204, C("8a6238")); o.p(61, 184, P.brass[3]); o.p(61, 226, P.brass[3])
    o.r(33, 249, 62, 255, C("b08652")); o.h(33, 62, 249, C("c99a62"))   -- face sud
    o.h(35, 60, 252, C("8a6238")); o.p(47, 251, P.brass[3])
  end)
  -- console plate et ses deux manettes (une noire, une grise)
  obj(37, 196, 54, 214, function(o)
    o.r(38, 197, 53, 213, C("e9e6de")); o.h(38, 53, 197, P.white); o.v(53, 198, 213, C("bdb8ae"))
    o.h(41, 50, 205, C("cfcac0")); o.p(51, 210, C("6ad0e0"))
  end)
  obj(39, 219, 47, 224, function(o) o.r(39, 220, 47, 223, C("2a2c30")); o.r(40, 219, 41, 220, C("2a2c30")); o.r(45, 219, 46, 220, C("2a2c30")); o.p(41, 221, C("5a5e66")); o.p(45, 222, C("c84a3a")) end)
  obj(48, 228, 56, 233, function(o) o.r(48, 229, 56, 232, C("9aa0a6")); o.r(49, 228, 50, 229, C("9aa0a6")); o.r(54, 228, 55, 229, C("9aa0a6")); o.p(50, 230, C("e6eaec")); o.p(54, 231, C("4a7ab0")) end)
  -- petite plante grasse
  obj(40, 168, 50, 180, function(o)
    o.r(41, 175, 49, 180, C("e6e0d0")); o.h(41, 49, 175, P.white)
    o.e(45, 172, 4, 3, C("6a9a6a")); o.e(44, 171, 2, 2, C("8ab886")); o.p(47, 173, C("4a7a50")); o.p(45, 169, C("a8cf9a"))
  end)
  -- enceinte (cone rond)
  obj(41, 236, 52, 245, function(o) o.r(41, 236, 52, 245, P.anth[2]); o.h(41, 52, 236, P.anth[3]); o.e(46, 241, 3, 3, P.anth[1]); o.p(45, 240, P.anth[4]) end)
  R:castShadow(33, 162, 62, 255, 3)
end
R.cur = "wall_decor"
do
  -- tele murale vue en biais : face (ecran) dans la bande du mur ouest ; le
  -- haut du mur est a gauche (x 0), le sol a droite (x 31). Paysage paisible :
  -- ciel dore pres du haut, colline, riviere, pre pres du bas.
  local y0, y1, x0, x1 = 170, 246, 5, 27
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  d.r(x0, y0, x1, y1, C("26282c"))
  for y = y0 + 2, y1 - 2 do
    for x = x0 + 2, x1 - 2 do
      local h = x1 - 2 - x       -- 0 = bas de l'ecran, croit vers le haut
      local cc
      local hill = 9 + math.floor(3 * math.sin((y - y0) * 0.08) + 2 * math.sin((y - y0) * 0.21))
      if h > hill + 4 then cc = (h > hill + 9) and C("f6dfa4") or C("f3c97e")
      elseif h > hill then cc = C("8aa96a")
      elseif h > 5 then cc = (vnoise(x, y, 5, 7501) > 0.55) and C("6f9a52") or C("7aa85c")
      else cc = C("7aa85c") end
      -- riviere qui serpente au pied de la colline
      local rv = 4 + math.floor(2 * math.sin((y - y0) * 0.12))
      if h >= rv - 1 and h <= rv + 1 and h <= hill then cc = (h == rv + 1) and C("bfe0ea") or C("6fb0d0") end
      d.p(x, y, cc)
    end
  end
  d.e(x0 + 6, y0 + 22, 2, 2, C("fff2c8"))      -- soleil bas
  d.v(x1, y0, y1, C("3a3d44")); d.h(x0, x1, y1, C("3a3d44"))
  d.p(x1 - 1, y1 - 3, C("e04a3a"))             -- voyant
  R:shade(R.wallShadow, x0, y1 + 2, x1, y1 + 3)
end

-- ================================================================== CANAPE (5, 5..7), face a la tele
R.cur = "sofa"
do
  local A = P.anth
  obj(160, 154, 194, 262, function(o)
    -- dossier (cote est), assise, accoudoirs nord et sud
    o.r(183, 158, 193, 256, A[2]); o.v(183, 158, 256, A[3]); o.v(193, 159, 256, A[1])
    o.r(162, 165, 182, 248, A[3])
    for _, sy in ipairs({ 192, 220 }) do o.h(163, 181, sy, A[2]) end
    o.v(162, 165, 248, A[4])
    for _, ay in ipairs({ 155, 249 }) do
      o.r(160, ay, 193, ay + 9, A[3]); o.h(161, 192, ay, A[4]); o.h(160, 193, ay + 9, A[1])
      o.e(161, ay + 4, 2, 4, A[4])
    end
    -- face sud de l'accoudoir et pieds
    o.r(160, 259, 193, 261, A[1]); o.p(162, 262, C("5a3a22")); o.p(191, 262, C("5a3a22"))
    -- coutures de l'assise
    for y = 168, 246, 9 do o.p(172, y, A[2]) end
  end)
  -- trois coussins : turquoise sombre, rouge pomme, creme brode d'une petite vague
  local function cushion(y, col, wave)
    obj(173, y, 186, y + 15, function(o)
      o.e(179, y + 7, 6, 7, col[2]); o.e(178, y + 6, 4, 5, col[3]); o.p(176, y + 3, col[4] or col[3])
      if wave then o.s(175, y + 6, { "..ww.", ".w..w", "w...." }, { w = P.teal[2] }) end
    end)
  end
  cushion(170, P.teal, false)
  cushion(196, P.apple, false)
  cushion(222, { P.cream[2], P.cream[3], P.cream[4], P.white }, true)
  -- plaid moutarde plie sur l'accoudoir sud, franges
  obj(162, 240, 192, 253, function(o)
    local M = P.mustard
    o.r(163, 241, 191, 251, M[3]); o.h(163, 191, 241, M[4])
    for x = 165, 189, 4 do o.v(x, 242, 251, M[2]) end
    o.h(163, 191, 251, M[1])
    for x = 164, 190, 2 do o.p(x, 252, M[2]) end
  end)
  R:castShadow(160, 158, 194, 262, 3)
end

-- ================================================================== FAUTEUIL (3, 9), velours vert sapin
R.cur = "armchair"
do
  local V = { C("1f3d33"), C("2c5446"), C("3b6b59"), C("55876f") }
  obj(94, 278, 129, 326, function(o)
    -- dossier au nord, assise, accoudoirs, face avant au sud
    o.r(98, 279, 125, 290, V[2]); o.h(99, 124, 279, V[4]); o.r(100, 281, 123, 288, V[3])
    o.r(95, 286, 101, 318, V[2]); o.r(122, 286, 128, 318, V[1]); o.v(95, 286, 318, V[4]); o.h(95, 101, 286, V[4]); o.h(122, 128, 286, V[3])
    o.r(102, 291, 121, 312, V[3]); o.h(102, 121, 291, V[4]); o.h(102, 121, 312, V[2])
    o.r(95, 313, 128, 322, V[1]); o.h(95, 128, 313, V[2])
    o.p(97, 324, C("5a3a22")); o.p(126, 324, C("5a3a22")); o.h(95, 128, 323, V[1])
    -- capitons du dossier
    for x = 104, 120, 5 do o.p(x, 284, V[2]) end
  end)
  -- plaid tricote creme sur l'accoudoir gauche (mailles en V)
  obj(94, 290, 104, 312, function(o)
    -- plaid tricote rouge pomme et creme, plie sur l'accoudoir (torsades en V)
    o.r(94, 290, 104, 312, P.apple[3]); o.v(94, 290, 312, P.apple[4])
    for y = 291, 311, 4 do for x = 96, 102, 4 do o.p(x, y, P.apple[2]); o.p(x + 1, y + 1, P.apple[2]); o.p(x + 2, y, P.apple[2]) end end
    o.h(94, 104, 297, P.cream[4]); o.h(94, 104, 305, P.cream[4])
    for y = 291, 311, 2 do o.p(104, y, P.apple[1]) end
    for x = 95, 103, 2 do o.p(x, 312, P.cream[3]) end
  end)
  -- livre ouvert pose a plat sur l'assise
  obj(106, 296, 119, 305, function(o)
    o.r(106, 297, 112, 304, P.white); o.r(113, 297, 119, 304, P.cream[4]); o.v(112, 296, 305, C("8a6a4a"))
    for y = 299, 303, 2 do o.h(107, 111, y, C("b8b0a0")); o.h(114, 118, y, C("b8b0a0")) end
    o.h(106, 119, 305, P.apple[2])
  end)
  R:castShadow(94, 279, 129, 326, 3)
end

-- ================================================================== ETAGERE A SOUVENIRS (2..4, 1) : trois baies, trois epoques
R.cur = "shelf"
do
  local Wd = { C("7a5232"), C("9e7046"), C("c0905a"), C("d8ac74") }
  obj(64, 31, 159, 63, function(o)
    o.r(64, 31, 159, 36, Wd[3]); o.h(64, 159, 31, Wd[4])          -- dessus
    o.r(64, 37, 159, 63, Wd[2])
    -- trois baies, deux niveaux : fonds sombres (profondeur)
    for b = 0, 2 do
      local bx = 64 + b * 32
      o.r(bx + 3, 39, bx + 29, 49, Wd[1]); o.r(bx + 3, 52, bx + 29, 61, Wd[1])
      o.h(bx + 3, bx + 29, 50, Wd[3]); o.h(bx + 3, bx + 29, 51, Wd[2])
      o.h(bx + 3, bx + 29, 61, Wd[2])
    end
    for _, sx in ipairs({ 64, 95, 96, 127, 128, 159 }) do o.v(sx, 37, 63, Wd[2]) end
    o.v(64, 37, 63, Wd[3]); o.v(159, 37, 63, Wd[1]); o.h(64, 159, 63, Wd[1])
  end)
  -- baie gauche « etudes » : toque posee de biais (dessus), photo de promo, galet
  H.mortarboard(d, 70, 30)
  do -- petite photo de promo : rangees de tetes rondes
    local x0, y0 = 70, 41
    d.r(x0, y0, x0 + 13, y0 + 8, LINE); d.r(x0 + 1, y0 + 1, x0 + 12, y0 + 7, C("d9cfb8"))
    for k = 0, 4 do d.p(x0 + 2 + k * 2, y0 + 3, P.skin[(k % 2) + 1]); d.p(x0 + 3 + k * 2, y0 + 5, P.skin[((k + 1) % 2) + 1]) end
    d.h(x0 + 1, x0 + 12, y0 + 7, P.anth[2])
  end
  H.pebble(d, 86, 49)
  H.books(d, 70, 60, { { 3, 7, P.apple[2], P.apple[4] }, { 2, 6, P.teal[2] }, { 3, 8, P.mustard[3], P.mustard[1] }, { 2, 6, C("6a7aa0") } })
  H.pottedPlant(d, 88, 60, { pot = P.cream, r = 3 })
  -- baie centrale « stages » : fanion tricolore (dessus), mini alambic, robot gris
  H.pennant(d, 104, 30, 13)
  H.alembic(d, 100, 49)
  H.robot(d, 114, 49)
  H.mug(d, 102, 60, P.teal, false)
  H.books(d, 110, 60, { { 3, 8, C("3a4a6a"), P.gold[3] }, { 2, 7, P.cream[3] }, { 3, 6, P.apple[3] }, { 2, 8, C("5a7a4a") }, { 3, 7, C("8a6ab0") } })
  -- baie droite « voyages » : mini tram de bois (dessus), pierre rouille sur socle, sifflet
  H.tram(d, 134, 30)
  H.rustStone(d, 133, 49)
  H.whistle(d, 147, 49)
  H.jar(d, 134, 60, C("e3b23a"), P.copper[2])   -- bocal de mirabelles
  H.books(d, 144, 60, { { 3, 7, C("c8643a") }, { 2, 8, P.teal[3], P.cream[4] }, { 3, 6, P.sage[3] } })
  R:castShadow(64, 37, 159, 63, 2)
end

-- ================================================================== CUISINE (10..17, 1) et ILOT (11..14, 4)
R.cur = "kitchen"
do
  -- plan de travail et facades (cases 12..17) : bois clair sur caissons creme
  local Wt = { C("a87a46"), C("c89a5e"), C("dcb47a"), C("eccb94") }
  local Fc = { C("b9b19c"), C("d9d1ba"), C("e9e2cd"), C("f6f1e2") }
  obj(384, 31, 575, 63, function(o)
    o.r(384, 31, 575, 39, Wt[3]); o.h(384, 575, 31, Wt[4]); o.h(384, 575, 39, Wt[1])
    for x = 390, 575, 23 do o.p(x, 34, Wt[2]); o.p(x + 9, 36, Wt[2]) end
    o.r(384, 40, 575, 60, Fc[3])
    o.r(384, 61, 575, 63, C("6a5a48"))        -- plinthe de cuisine
    -- portes et tiroirs (une case = deux portes), poignees de laiton
    for x = 384, 575, 16 do
      o.v(x, 40, 60, Fc[1]); o.v(x + 1, 40, 60, Fc[4])
    end
    for x = 384, 575, 16 do o.r(x + 6, 43, x + 9, 43, P.brass[2]); o.p(x + 6, 43, P.brass[3]) end
    o.h(384, 575, 40, Fc[4]); o.h(384, 575, 60, Fc[1])
  end)
  -- plaque de cuisson (sous la hotte) et four encastre
  obj(396, 32, 436, 38, function(o)
    o.r(396, 32, 436, 38, C("2a2c30")); o.h(396, 436, 32, C("4a4e56"))
    for _, bx in ipairs({ 403, 416, 429 }) do o.e(bx, 35, 4, 2, C("3c4048")); o.e(bx, 35, 2, 1, C("1c1e22")) end
  end)
  obj(392, 42, 440, 59, function(o)
    o.r(392, 42, 440, 59, C("c9c4b6")); o.r(395, 47, 437, 57, C("2c2e34")); o.h(395, 437, 47, C("4a4e58"))
    o.h(398, 434, 44, P.brass[3]); o.r(399, 50, 405, 53, C("e8a04a")); o.p(400, 50, C("f6c870"))   -- lueur du four
    for k = 0, 3 do o.p(410 + k * 6, 54, C("5a5e66")) end
  end)
  -- evier sous la petite fenetre (cases 14..15) : cuve d'inox, robinet, torchon
  obj(458, 31, 492, 39, function(o)
    o.r(458, 31, 492, 39, C("b9bec2")); o.r(460, 33, 490, 38, C("8e959a")); o.h(460, 490, 33, C("6c737a"))
    o.p(475, 36, C("4c5258")); o.h(462, 470, 37, C("a9b1b6"))
  end)
  obj(472, 22, 480, 32, function(o) o.v(476, 23, 31, C("c8ced2")); o.h(474, 479, 23, C("c8ced2")); o.p(479, 24, C("8e959a")); o.p(476, 32, C("8e959a")); o.p(474, 23, P.white) end)
  obj(468, 41, 478, 54, function(o)          -- torchon a carreaux rouge et blanc
    for y = 41, 54 do for x = 468, 478 do o.p(x, y, ((((x - 468) // 2) + ((y - 41) // 2)) % 2 == 0) and C("d4463a") or P.cream[4]) end end
    o.h(468, 478, 41, P.brass[2])
  end)
  -- liquide vaisselle et eponge
  obj(495, 26, 499, 37, function(o) o.r(495, 28, 499, 37, C("7ac0a8")); o.r(496, 26, 498, 27, P.cream[4]); o.v(495, 29, 36, C("a8dcc6")) end)
  obj(501, 33, 507, 37, function(o) o.r(501, 33, 507, 35, C("e8c64a")); o.r(501, 36, 507, 37, C("4a8a4a")) end)
  -- S13 plan de travail : cafetiere a filtre, bouilloire turquoise, miche coupee, bol de mirabelles
  obj(514, 16, 526, 38, function(o)       -- cafetiere a filtre
    o.r(514, 16, 526, 22, P.anth[2]); o.h(514, 526, 16, P.anth[3])
    o.r(523, 23, 526, 37, P.anth[2])
    o.r(515, 26, 522, 36, P.glass[2]); o.r(516, 31, 521, 36, C("4a2a1a")); o.p(516, 27, P.white)
    o.h(514, 526, 37, P.anth[1]); o.p(525, 20, C("e04a3a"))
  end)
  obj(531, 22, 546, 38, function(o)       -- bouilloire turquoise
    o.e(538, 31, 6, 6, P.teal[3]); o.e(536, 29, 3, 3, P.teal[4]); o.e(540, 33, 4, 3, P.teal[2])
    o.h(535, 541, 24, P.anth[2]); o.v(535, 24, 26, P.anth[2]); o.v(541, 24, 26, P.anth[2])
    o.l(544, 28, 546, 25, P.teal[2]); o.h(533, 543, 37, P.teal[1])
  end)
  obj(549, 26, 565, 38, function(o)       -- planche et miche coupee
    o.r(549, 34, 565, 38, C("b8884e")); o.h(549, 565, 34, C("d6a466"))
    o.e(556, 30, 6, 4, C("b8783a")); o.e(555, 29, 4, 2, C("d69a52")); o.r(561, 27, 562, 33, C("f2e2b8"))
    o.l(552, 28, 554, 27, C("8a5428")); o.l(556, 28, 558, 27, C("8a5428"))
  end)
  obj(565, 29, 575, 38, function(o)       -- bol de mirabelles
    o.e(570, 35, 5, 3, C("e9e4d8")); o.h(565, 575, 34, C("cfc8b8"))
    for _, m in ipairs({ { 567, 32 }, { 570, 31 }, { 573, 32 }, { 569, 33 }, { 572, 33 } }) do o.p(m[1], m[2], C("e3b23a")); o.p(m[1] + 1, m[2], C("f2d06a")) end
  end)

  -- S10 frigo double porte creme (cases 10..11), monte sur le mur
  obj(321, 2, 382, 63, function(o)
    local F = { C("c4bca6"), C("ddd6c2"), C("ece6d6"), C("f8f4ea") }
    o.r(321, 2, 382, 7, F[4]); o.h(321, 382, 7, F[2])                 -- dessus
    o.r(321, 8, 382, 61, F[3]); o.v(321, 8, 61, F[4]); o.v(382, 8, 61, F[1])
    o.v(351, 8, 61, F[1]); o.v(352, 8, 61, F[4])                       -- deux portes
    o.r(347, 14, 348, 36, C("b9b2a0")); o.r(355, 14, 356, 36, C("b9b2a0"))   -- poignees
    o.h(321, 382, 61, F[1]); o.r(323, 62, 380, 63, C("6a5a48"))
    o.r(322, 52, 381, 54, F[2]); o.h(322, 381, 53, F[1])                -- grille du bas
  end)
  -- aimants : 5 etoiles dorees en ligne (l'hotel de Soller), une bulle,
  -- photomaton (4 vignettes), 3 post-its de 3 couleurs, aimant vache
  for k = 0, 4 do d.s(325 + k * 4, 12, { ".s.", "sss", ".s." }, { s = P.gold[3] }) end
  d.e(343, 22, 2, 2, C("a8d8ea")); d.p(342, 21, P.white)
  do
    local bx, by = 327, 19
    d.r(bx, by, bx + 6, by + 22, P.white); d.v(bx + 6, by, by + 22, C("cfc8b8"))
    for k = 0, 3 do
      local vy = by + 1 + k * 5
      d.r(bx + 1, vy, bx + 5, vy + 3, C("8a7a6a"))
      d.p(bx + 2, vy + 1, P.skin[1]); d.p(bx + 4, vy + 1, P.skin[2]); d.h(bx + 2, bx + 4, vy + 3, (k % 2 == 0) and P.teal[3] or P.apple[3])
    end
  end
  for k, col in ipairs({ C("f4e27a"), C("f2a9b8"), C("a8dca0") }) do
    local x0, y0 = 358 + (k - 1) * 7, 12 + ((k == 2) and 2 or 0)
    d.r(x0, y0, x0 + 5, y0 + 5, col); d.h(x0 + 1, x0 + 4, y0 + 2, C("8a8478")); d.h(x0 + 1, x0 + 3, y0 + 4, C("8a8478"))
  end
  d.s(361, 26, { ".ooooo.", "owwbwwo", "owbbwwo", "owwwbwo", ".o...o." }, { o = C("5a5054"), w = P.white, b = C("2e2a2c") })
  d.r(365, 36, 371, 44, P.white); d.r(366, 37, 370, 41, C("6fa8c8")); d.r(366, 41, 370, 42, C("7aa85c"))   -- carte postale

  -- S15 ilot (cases 11..14, rangee 4) : plateau de bois clair, caissons
  -- turquoise sombre ; deux tabourets ronds rentres cote sud
  obj(352, 124, 479, 160, function(o)
    o.r(352, 124, 479, 141, Wt[3]); o.h(352, 479, 124, Wt[4]); o.v(352, 124, 141, Wt[4])
    for y = 128, 140, 4 do for x = 352, 479 do if hash(x // 9, y, 7601) < 0.25 then o.p(x, y, Wt[2]) end end end
    o.h(352, 479, 141, Wt[1])
    o.r(354, 142, 477, 158, P.teal[2]); o.v(354, 142, 158, P.teal[3]); o.v(477, 142, 158, P.teal[1])
    for x = 384, 448, 32 do o.v(x, 143, 157, P.teal[1]); o.v(x + 1, 143, 157, P.teal[3]) end
    for x = 366, 470, 32 do o.r(x, 146, x + 3, 146, P.brass[3]) end
    o.r(354, 158, 477, 160, C("4a3a2e"))
  end)
  -- tabourets (assises rondes seulement, devant les caissons)
  for _, sx in ipairs({ 378, 452 }) do
    obj(sx - 8, 150, sx + 8, 161, function(o)
      o.e(sx, 154, 7, 3, C("b8884e")); o.e(sx - 1, 153, 5, 2, C("d6a466")); o.h(sx - 6, sx + 6, 157, C("8a5d33"))
      o.v(sx - 5, 158, 161, C("6a4a2a")); o.v(sx + 5, 158, 161, C("6a4a2a"))
    end)
  end
  -- corbeille de pommes rouges et vertes
  obj(358, 116, 380, 138, function(o)
    o.r(359, 128, 379, 137, C("a8763e")); o.h(359, 379, 128, C("c8965a"))
    for x = 360, 378, 3 do o.v(x, 129, 137, C("8a5a2a")) end
    local apples = { { 362, 124, P.apple }, { 368, 122, { C("4a7a2a"), C("6a9a3a"), C("8aba4a"), C("b8d86a") } }, { 374, 124, P.apple }, { 365, 126, { C("4a7a2a"), C("6a9a3a"), C("8aba4a"), C("b8d86a") } }, { 371, 126, P.apple } }
    for _, a in ipairs(apples) do o.e(a[1], a[2], 3, 3, a[3][3]); o.p(a[1] - 1, a[2] - 1, a[3][4]); o.p(a[1] + 1, a[2] + 2, a[3][2]); o.p(a[1], a[2] - 3, C("5a3a1a")) end
  end)
  -- vase de fleurs du jardin
  obj(398, 112, 414, 137, function(o)
    o.r(402, 126, 409, 137, P.glass[2]); o.v(402, 127, 136, P.white); o.r(403, 131, 408, 137, C("9ac4c8"))
    for _, s in ipairs({ { 405, 114 }, { 400, 117 }, { 410, 116 }, { 403, 120 }, { 408, 121 } }) do o.l(405, 126, s[1], s[2] + 3, P.green[2]) end
    local fl = { { 405, 114 }, { 400, 117, P.apple[3] }, { 410, 116, C("f4b8c8") }, { 403, 120, C("f6f2e6") }, { 408, 121, C("8a7ad0") } }
    fl[1][3] = C("f2e6a0")
    for _, f in ipairs(fl) do o.s(f[1] - 1, f[2] - 1, { ".f.", "fyf", ".f." }, { f = f[3], y = C("f2c84a") }) end
  end)
  -- planche a decouper et couteau
  obj(432, 128, 462, 139, function(o)
    o.r(432, 129, 458, 138, C("c8965a")); o.h(432, 458, 129, C("e0b47a")); o.h(432, 458, 138, C("8a5d33")); o.e(460, 133, 2, 2, C("c8965a"))
    o.r(438, 132, 450, 133, C("d4d8da")); o.h(438, 450, 132, P.white); o.r(451, 132, 455, 133, C("3a2a22"))
    o.e(445, 136, 2, 1, P.apple[3])
  end)
  R:castShadow(352, 124, 479, 160, 3)
  R:castShadow(384, 31, 575, 63, 2)
end

-- ================================================================== TABLE A MANGER (11..13, 9..10) et six chaises depareillees
R.cur = "table"
do
  local Oak = { C("8a5c30"), C("a8743e"), C("c48e52"), C("d8a868") }
  -- chaises cote nord (derriere la table) : dossiers seuls visibles
  local function chairBack(cx, y0, model)
    if model == 1 then      -- chaise de bois clair a barreaux horizontaux
      obj(cx - 7, y0, cx + 7, y0 + 16, function(o)
        o.v(cx - 7, y0, y0 + 16, C("b8884e")); o.v(cx + 7, y0, y0 + 16, C("8a6238"))
        o.r(cx - 6, y0, cx + 6, y0 + 3, C("d6a466")); o.h(cx - 6, cx + 6, y0, C("e8c48a"))
        o.h(cx - 6, cx + 6, y0 + 7, C("c49660")); o.h(cx - 6, cx + 6, y0 + 11, C("c49660"))
      end)
    else                    -- chaise peinte vert sauge a fuseaux
      obj(cx - 7, y0, cx + 7, y0 + 16, function(o)
        o.r(cx - 7, y0, cx + 7, y0 + 3, P.sage[3]); o.h(cx - 7, cx + 7, y0, P.sage[4])
        for k = -6, 6, 3 do o.v(cx + k, y0 + 4, y0 + 16, (k < 0) and P.sage[3] or P.sage[2]) end
      end)
    end
  end
  for k, cx in ipairs({ 368, 400, 432 }) do chairBack(cx, 275, (k % 2 == 1) and 1 or 2) end
  -- table de chene : plateau, ceinture, pieds
  obj(350, 284, 449, 354, function(o)
    o.r(350, 284, 449, 340, Oak[3]); o.h(350, 449, 284, Oak[4]); o.v(350, 284, 340, Oak[4])
    for y = 292, 338, 8 do o.h(351, 448, y, Oak[2]) end
    for y = 288, 336, 8 do for x = 352, 446 do if vnoise(x, y, 19, 7701) > 0.68 then o.p(x, y, Oak[2]) end end end
    o.r(350, 341, 449, 347, Oak[2]); o.h(350, 449, 341, Oak[1]); o.h(350, 449, 347, Oak[1])
    o.r(352, 348, 355, 354, Oak[1]); o.r(444, 348, 447, 354, Oak[1])
  end)
  -- chemin de table turquoise, pichet d'eau, panier de pain, bougie
  d.r(356, 306, 443, 316, P.teal[2]); d.h(356, 443, 306, P.teal[3]); d.h(356, 443, 316, P.teal[1])
  for x = 358, 442, 4 do d.p(x, 311, P.teal[3]) end
  obj(392, 296, 401, 312, function(o)       -- pichet d'eau en verre
    o.r(393, 299, 400, 311, P.glass[2]); o.r(394, 304, 399, 311, C("a9d4de")); o.v(393, 300, 310, P.white)
    o.h(392, 396, 298, P.glass[1]); o.v(401, 301, 306, P.glass[1])
  end)
  obj(406, 300, 424, 314, function(o)       -- panier de pain
    o.e(415, 309, 8, 4, C("a8763e")); for x = 408, 422, 3 do o.v(x, 307, 312, C("8a5a2a")) end
    o.l(408, 305, 421, 302, C("d69a52")); o.l(408, 306, 421, 303, C("b8783a")); o.p(412, 304, C("f2d29a")); o.p(417, 303, C("f2d29a"))
  end)
  obj(381, 302, 386, 314, function(o)       -- petite bougie
    o.r(382, 306, 385, 313, P.cream[4]); o.v(382, 306, 313, P.white); o.p(383, 304, C("f6c84a")); o.p(383, 303, C("fff0b0")); o.h(381, 386, 313, P.brass[2])
  end)
  -- quatre couverts neutres + le cinquieme, serviette mauve et petit coquillage (Oe3)
  local function cover(cx, cy, napkin, shell)
    obj(cx - 7, cy - 4, cx + 7, cy + 4, function(o)
      o.e(cx, cy, 5, 3, P.white); o.e(cx, cy, 3, 1, P.cream[3])
      o.v(cx - 7, cy - 3, cy + 3, C("c8ced2")); o.v(cx + 7, cy - 3, cy + 3, C("c8ced2"))
      if napkin then o.r(cx + 5, cy - 4, cx + 7, cy + 1, napkin) end
    end, false)
    if shell then d.s(cx - 2, cy - 2, { ".sss.", "sssss", ".s.s." }, { s = C("f4d6c2") }); d.p(cx - 1, cy - 2, C("fbeee2")) end
  end
  cover(368, 296, nil); cover(430, 296, nil); cover(368, 328, nil); cover(430, 328, nil)
  cover(440, 312, C("a07ac0"), true)
  -- chaises cote sud (devant la table) : dossiers seuls visibles
  for k, cx in ipairs({ 368, 400, 432 }) do chairBack(cx, 338, (k % 2 == 0) and 1 or 2) end
  R:castShadow(350, 284, 449, 356, 3)
end

-- ================================================================== OMBRES, PORTE D'ENTREE
R:wallShadows()
R.cur = "door_decor"
R:southDoor({
  tx = 12, line = LINE, post = C("c08d52"), postLt = C("dcae6e"), postDk = C("9a6a3a"),
  dark = C("3a3028"), dark2 = C("2c241e"),
  outside = function(x, y, k)                 -- allee de terre et d'herbe, au soleil
    if k == 0 then return C("3a3028") end
    if x < 392 or x > 407 then return ((x + y) % 4 == 0) and C("6f9a46") or C("82ad52") end
    return ((x * 3 + y) % 5 == 0) and C("b89466") or C("cfab7a")
  end,
})
-- seuil de laiton et poignee, sur la bande du mur sud
d.h(388, 411, 481, P.brass[3]); d.h(388, 411, 482, P.brass[2])

R:finish({
  sunK = 1.09,
  furniture = {
    { name = "tv", kind = Tl.TvStand, tol = 10, over = 14 },
    { name = "sofa", kind = Tl.Sofa, tol = 10, over = 14 },
    { name = "armchair", kind = Tl.Chair, tol = 10, over = 14 },
    { name = "shelf", kind = Tl.Shelf, over = 14, overWall = true },
    { name = "kitchen", kind = Tl.KitchenUnit, over = 16, overWall = true },
    { name = "table", kind = Tl.DinerTable, tol = 10, over = 14 },
  },
  portals = { [Tl.Exit] = true, [Tl.DoorStairs] = true, [Tl.DoorRoom] = true },
  wallDecor = { "wall_decor", "stairs", "garden_door", "door_decor" },
  flat = { "flat" },
  taps = { { "tv", "tv" }, { "sofa", "sofa" }, { "armchair", "armchair" }, { "kitchen", "kitchen" }, { "diningTable", "table" }, { "shelf", "shelf" } },
  free = { "spawn", "chatchouxSpot", "choupissonSpot", "from_jardinMoselle", "from_couloirMoselle" },
  forbid = H.forbid(),
  zooms = {
    { "salon", 0, 120, 220, 220 },
    { "etagere", 50, 0, 270, 70 },
    { "cuisine", 310, 0, 280, 170 },
    { "table", 300, 250, 200, 140 },
    { "escalier", 570, 0, 198, 80 },
    { "jardin", 680, 220, 88, 110 },
    { "entree", 0, 380, 540, 132 },
  },
})
end)
