-- @livrable
-- Chambre de ChatChoux et Choupisson (maison de l'Est de la Moselle
-- frontaliere). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre chambre_couple
--
-- 576x384 : 18x12 cases de 32. La piece la plus intime (brief §3 : K01..K24
-- et deux oeufs) : murs vert sauge pale, parquet chene clair, soleil par la
-- fenetre ouest, et des photos vraiment partout (« Regarde, il y a des
-- photos partout ! », dit Bebe-Poulpette). Grand lit king size (12..14, 1..2)
-- peint bas (Tile.Bed n'est pas solide : on peut marcher dessus), cote gauche
-- defait, cote droit borde au carre ; etagere du couple (2..4, 1). Le coin de
-- Bebe-Poulpette (coussin de sol, petite valise « 44 », jouets) entoure sa
-- place, laissee calme (x 224..320, y 130..220). Pas de peluche de pieuvre
-- (decision de l'utilisateur), photos = silhouettes humaines generiques.
--
-- Grille recalculee comme ChambreCoupleInterior (MoselleInterieurs.ts),
-- comparee a grille_chambre_couple.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts chambreCouple > assets-src/cartes/chambre_couple/grille_chambre_couple.json"
-- a refaire si MoselleInterieurs.ts change), puis controle au pixel.

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local H = dofile(DIR .. "/../maison_moselle.lua")(px, I)
local Tl = I.Tile
local hash, C = px.hash, px.hex
local P, LINE = H.P, H.LINE

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "chambreCouple", file = "chambre_couple", TW = 18, TH = 12, dir = DIR })
local TW, TH, T, W = R.TW, R.TH, R.T, R.W
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
R:set(9, TH - 1, Tl.Exit)
for y = 1, 2 do for x = 12, 14 do R:set(x, y, Tl.Bed) end end
for x = 2, 4 do R:set(x, 1, Tl.Shelf) end
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({ spawn = c(9, 10), shelf = c(3, 1), bed = { 13.5 * T, 2 * T }, bebeSpot = c(8, 5), from_couloirMoselle = c(9, 10) })

local d = I.pen(R)
local function obj(x0, y0, x1, y1, fn, line) local ln = LINE; if line == false then ln = nil end; return I.objAt(R, x0, y0, x1, y1, ln, fn) end

-- ------------------------------------------------------------------ K24 murs vert sauge pale, cimaise, plinthes blanches
local SAGE = { C("adb999"), C("bfcaab"), C("cfd8bc"), C("dee5cf") }
H.walls(R, {
  paint = SAGE, lower = { C("b3bf9e"), C("c2cdae") },
  side = { C("c3cdb0"), C("d0d9be") }, sideLower = { C("b6c2a2"), C("c4cfb0") },
})

-- ------------------------------------------------------------------ K23 parquet chene clair a lames longues
local floor = H.parquet(R, { seed = 7301, tones = { C("cfa36a"), C("c89c62"), C("d5aa71"), C("cb9f66") },
  joint = C("98703e"), grain = C("bb915a"), lt = C("dcb37b"), knot = C("8a6238") })
R:paintFloor(function(x, y) return floor(x, y) end)

-- ================================================================== MUR NORD
R.cur = "wall_decor"
-- K05 guirlande lumineuse au-dessus du lit
I.garland(R, 352, 512, 1, { wire = C("5a4632"), sag = 2, spans = 3, step = 10, first = 4,
  bulbs = { C("f8d47a"), C("fbe3a0"), C("f6b45a") }, glow = C("fff4cf") })
-- K04 grand cadre sepia au-dessus du lit (deux silhouettes serrees, guirlande de points)
I.frame(R, 400, 4, 463, 21, { line = LINE, frame = { P.gold[1], P.gold[3], P.gold[4] }, border = 2, mat = C("f4ecd6"),
  paint = function(o, x0, y0, x1, y1)
    local S = P.sepia
    o.r(x0, y0, x1, y1, S[3]); o.r(x0, y0, x1, y0 + 3, S[4])
    for x = x0 + 1, x1 - 1, 3 do o.p(x, y0 + 1 + ((x // 3) % 2), C("f6e7bf")) end
    I.couple(o, x0 + 14, y0 + 1, x1 - 14, y1, { skin1 = S[4], skin2 = C("d9bf92"), shirt1 = S[1], shirt2 = S[2], lean = 1 })
  end })
-- K06 tablettes de chevet murales
do
  local function tablet(x0)
    d.h(x0, x0 + 23, 22, LINE); d.h(x0, x0 + 23, 21, C("c49660")); d.h(x0, x0 + 23, 20, C("deb57c"))
    d.p(x0 + 3, 23, C("8a6238")); d.p(x0 + 20, 23, C("8a6238"))
    R:shade(R.wallShadow, x0, 23, x0 + 24, 24)
  end
  tablet(356); tablet(484)
  -- gauche : lampe de chevet, deux livres, verre d'eau
  obj(358, 8, 366, 19, function(o) o.r(358, 8, 366, 13, C("f4e2b0")); o.h(358, 366, 8, C("fff2d0")); o.v(366, 9, 13, C("dcc48a")); o.v(362, 14, 19, P.brass[2]); o.h(360, 364, 19, P.brass[1]) end)
  H.books(d, 368, 19, { { 2, 6, P.apple[2] }, { 3, 7, P.teal[2], P.cream[4] } })
  d.r(375, 14, 378, 19, P.glass[2]); d.r(375, 17, 378, 19, C("b8dce6")); d.p(375, 15, P.white)
  -- droite : reveil, petite plante, mug fumant, elastique ; K22 boite a bijoux et montre
  obj(486, 13, 492, 19, function(o) o.r(486, 13, 492, 19, P.apple[3]); o.e(489, 16, 2, 2, P.cream[4]); o.p(489, 15, LINE); o.p(490, 16, LINE); o.p(486, 12, P.brass[3]); o.p(492, 12, P.brass[3]) end)
  H.pottedPlant(d, 497, 19, { pot = P.cream, r = 2 })
  H.mug(d, 501, 19, P.teal, true)
  d.e(506, 19, 1, 0, C("c46a8a"))
  obj(489, 21, 496, 21, function(o) o.h(489, 496, 21, C("7a5236")); o.p(492, 21, P.gold[3]) end, false)
end
-- K08 tableau en liege couvert de billets (bus, train, tram, avion, cartes d'embarquement)
do
  local x0, x1, y0, y1 = 66, 157, 2, 17
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  d.r(x0, y0, x1, y1, C("8a6438"))
  for y = y0 + 1, y1 - 1 do for x = x0 + 1, x1 - 1 do d.p(x, y, (hash(x, y, 7401) < 0.22) and C("b98c5a") or C("c99c66")) end end
  local tickets = {
    { 70, 4, 12, 6, C("f4e27a") }, { 84, 7, 10, 7, C("e6f0f4") }, { 96, 3, 13, 6, C("f2a9b8") }, { 111, 6, 11, 8, C("a8dca0") },
    { 124, 3, 12, 6, C("e6f0f4") }, { 138, 7, 14, 6, C("f4e27a") }, { 74, 11, 13, 5, C("9fc6e8") },
  }
  for k, t in ipairs(tickets) do
    local tx0, ty0, tw, th, col = t[1], t[2], t[3], t[4], t[5]
    d.r(tx0, ty0, tx0 + tw, ty0 + th, col)
    d.v(tx0 + tw - 3, ty0, ty0 + th, C("b8b0a0"))
    d.h(tx0 + 1, tx0 + tw - 5, ty0 + 2, C("8a8478"))
    if k % 2 == 0 then d.h(tx0 + 1, tx0 + tw - 6, ty0 + 4, C("8a8478")) end
    d.p(tx0 + 1, ty0, P.apple[3])
  end
  -- petit avion et bus dessines sur deux billets
  d.s(98, 5, { ".a..", "aaaa", ".a.." }, { a = C("3a6aa8") })
  d.s(126, 5, { "bbb", "b.b" }, { b = C("3a8a4a") })
  R:shade(R.wallShadow, x1 + 2, y0, x1 + 2, y1 + 2)
end
-- K09 neuf cadres photo alignes (fond colore + deux tetes rondes, cheveux non types)
do
  local frames = {
    { 162, 6, 179, 25, H.scenes.cliff, WOODF },
    { 183, 3, 198, 18, H.scenes.pave },
    { 202, 8, 221, 26, H.scenes.dlr },
    { 225, 3, 240, 19, H.scenes.brique },
    { 244, 7, 263, 25, H.scenes.baie },
    { 267, 3, 282, 18, H.scenes.prairie },
    { 286, 8, 303, 26, C("f2c9a8") },
    { 307, 3, 322, 19, H.scenes.mer },
    { 326, 7, 345, 25, C("cfe0c0") },
  }
  local borders = {
    { C("6a4a2a"), C("8a6238"), C("a8804e") }, { C("e6e0d2"), C("f6f2ea"), C("fdfbf6") }, { P.anth[1], P.anth[2], P.anth[3] },
    { P.gold[1], P.gold[3], P.gold[4] },
  }
  local shirts = { { P.teal[2], P.apple[2] }, { P.mustard[2], P.teal[3] }, { P.apple[3], C("5a6a8a") }, { C("6a8a5a"), P.mustard[3] } }
  local skins = { { P.skin[1], P.skin[2] }, { P.skin[3], P.skin[1] }, { P.skin[2], P.skin[3] } }
  for k, f in ipairs(frames) do
    local sh, sk = shirts[(k % 4) + 1], skins[(k % 3) + 1]
    I.frame(R, f[1], f[2], f[3], f[4], { line = LINE, frame = borders[(k % 4) + 1], border = 2,
      paint = H.couplePhoto(f[5], { shirt1 = sh[1], shirt2 = sh[2], skin1 = sk[1], skin2 = sk[2], dy = 2 }) })
  end
end
-- K15 plante suspendue dans l'angle nord-est
I.hangingPlant(R, 528, 1, { line = LINE, cord = C("e6dcc2"), pot = { C("9a5a36"), C("c47a4a"), C("de9a66") },
  leaf = P.green, potW = 5, cordLen = 6, trail = 22, bottom = 30, stems = { -6, -2, 3, 6 } })

-- ================================================================== MUR OUEST : K12 fenetre, K13 radiateur, K10 photos, K21 crochets
do
  -- fenetre (bande du mur : le haut du mur a gauche) : ciel dore et cime
  -- d'un arbre, croisillon, rideau de lin et voilage
  local y0, y1, x0, x1 = 164, 251, 4, 20
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  d.r(x0, y0, x1, y1, C("f3efe4"))
  for y = y0 + 2, y1 - 2 do
    for x = x0 + 2, x1 - 2 do
      local h = x1 - 2 - x
      local cc = (h >= 10) and P.sky[3] or ((h >= 5) and P.sky[2] or P.sky[1])
      if h <= 4 and math.sin(y * 0.18) + math.sin(y * 0.41) > 0.4 then cc = P.green[3] end
      d.p(x, y, cc)
    end
  end
  d.h(x0 + 1, x1 - 1, 207, C("f3efe4")); d.h(x0 + 1, x1 - 1, 208, C("cfc8b8"))
  d.v(x0 + 1, y0 + 1, y1 - 1, C("cfc8b8"))
  for _, cy in ipairs({ y0 - 3, y1 - 6 }) do       -- rideaux de lin de part et d'autre
    for y = cy, cy + 9 do for x = x0 - 1, x1 + 1 do d.p(x, y, ((y + x // 4) % 3 == 0) and C("cbbd9a") or C("e6dabb")) end end
    d.h(x0 - 1, x1 + 1, cy + 4, P.mustard[3])
  end
  -- radiateur blanc sous la fenetre (vers le sol, a droite)
  obj(22, 170, 29, 246, function(o)
    o.r(22, 170, 29, 246, C("ece8de"))
    for y = 172, 244, 4 do o.h(22, 29, y, C("cfc8b8")) end
    o.v(22, 170, 246, P.white); o.p(28, 168, C("b8b0a0"))
  end)
  -- tache de soleil de la fenetre ouest, vers le bas-droite
  for x = R.FX0, R.FX0 + 150 do
    local s = (x - R.FX0) * 0.5
    for y = math.floor(y0 + 4 + s), math.floor(y1 - 4 + s) do
      if math.abs(y - math.floor(207 + s)) > 1 then R.sun[y * W + x] = true end
    end
  end
  -- K10 photos du mur ouest : deux au-dessus de la fenetre, deux en dessous
  local function sideFrame(ya, yb, bg, sh)
    I.frame(R, 7, ya, 25, yb, { line = LINE, frame = { C("e6e0d2"), C("f6f2ea"), C("fdfbf6") }, border = 2,
      paint = H.couplePhoto(bg, { shirt1 = sh[1], shirt2 = sh[2], dy = 1 }) })
  end
  sideFrame(64, 82, H.scenes.mer, { P.teal[2], P.apple[2] })
  sideFrame(88, 106, C("f2c9a8"), { P.mustard[2], C("5a6a8a") })
  sideFrame(290, 310, H.scenes.prairie, { P.apple[3], P.teal[3] })
  sideFrame(318, 340, H.scenes.baie, { C("6a8a5a"), P.mustard[3] })
  -- K21 double crochet : chapeau de paille et echarpe
  d.r(12, 258, 14, 282, LINE); d.r(13, 259, 13, 281, C("b88a52"))
  obj(15, 258, 28, 270, function(o)
    o.e(21, 264, 6, 5, C("e6c87a")); o.e(21, 264, 3, 3, C("d4b060")); o.h(16, 26, 266, P.apple[3]); o.p(19, 262, C("f4dc9a"))
  end)
  obj(15, 272, 29, 282, function(o)
    for y = 273, 281 do for x = 15, 29 do o.p(x, y, (((x - y) // 2) % 2 == 0) and P.mustard[3] or C("a8b894")) end end
  end)
end

-- ================================================================== MUR EST : K11 grappe de cinq photos, K14 miroir sur pied
do
  local function sideFrame(x0, ya, x1, yb, bg, sh, fr)
    I.frame(R, x0, ya, x1, yb, { line = LINE, frame = fr, border = 2,
      paint = H.couplePhoto(bg, { shirt1 = sh[1], shirt2 = sh[2], dy = 1 }) })
  end
  local G = { P.gold[1], P.gold[3], P.gold[4] }
  local Wh = { C("e6e0d2"), C("f6f2ea"), C("fdfbf6") }
  local Wd = { C("6a4a2a"), C("8a6238"), C("a8804e") }
  sideFrame(548, 66, 568, 88, H.scenes.cliff, { P.teal[2], P.apple[2] }, Wh)
  sideFrame(550, 96, 566, 112, C("f2c9a8"), { P.apple[3], C("5a6a8a") }, G)
  sideFrame(547, 120, 569, 146, H.scenes.chevalement, { P.mustard[2], P.teal[3] }, Wd)
  sideFrame(550, 154, 566, 172, H.scenes.prairie, { C("6a8a5a"), P.apple[2] }, Wh)
  sideFrame(548, 180, 568, 204, C("cfe0c0"), { P.teal[3], P.mustard[3] }, G)
  -- miroir sur pied appuye contre le mur : cadre de bois, reflet du plancher
  obj(549, 284, 570, 350, function(o)
    o.r(549, 284, 570, 350, C("8a6238")); o.h(549, 570, 284, C("a8804e")); o.v(549, 284, 350, C("a8804e"))
    o.r(552, 287, 567, 347, C("c9dcdc"))
    for y = 287, 347 do for x = 552, 567 do if x - 552 > (y - 287) * 0.25 + 9 then o.p(x, y, C("d6ab72")) end end end
    for k = 0, 6 do o.p(554 + k, 300 - k, C("eef6f4")) end
    o.r(551, 348, 553, 350, C("6a4a2a")); o.r(566, 348, 568, 350, C("6a4a2a"))
  end)
end

-- ================================================================== A PLAT : tapis, coin de Bebe-Poulpette, pantoufles
R.cur = "flat"
-- K16 tapis ovale moutarde et creme au pied du lit
do
  local cx, cy, rx, ry = 431, 140, 76, 40
  for y = cy - ry, cy + ry do
    for x = cx - rx, cx + rx do
      local u, v = (x - cx) / rx, (y - cy) / ry
      local r2 = u * u + v * v
      if r2 <= 1 then
        local r = math.sqrt(r2)
        local cc = P.cream[3]
        if r > 0.9 then cc = P.mustard[2]
        elseif r > 0.8 then cc = P.mustard[3]
        elseif r > 0.74 and r <= 0.77 then cc = P.mustard[3]
        elseif r < 0.5 and ((math.abs(x - cx) // 4 + math.abs(y - cy) // 2) % 4 == 0) then cc = P.cream[2] end
        if r > 0.8 and r <= 0.9 and ((x + y) % 6 == 0) then cc = P.mustard[4] end
        d.p(x, y, cc)
      end
    end
  end
end
-- Oe2 chaussette orpheline, rayee, cote Choupisson
obj(360, 126, 374, 134, function(o)
  for x = 360, 374 do for y = 128, 132 do o.p(x, y, ((x // 2) % 2 == 0) and P.apple[3] or P.cream[4]) end end
  o.r(371, 128, 374, 134, P.apple[3]); o.p(374, 134, P.apple[2])
end)
-- K20 grandes pantoufles de chaque cote du lit
do
  local function slipper(x, y, col)
    obj(x, y, x + 10, y + 5, function(o) o.r(x, y + 1, x + 10, y + 5, col[3]); o.r(x + 6, y, x + 10, y + 5, col[2]); o.h(x, x + 5, y + 1, col[4]) end)
  end
  slipper(352, 104, P.teal); slipper(358, 111, P.teal)
  slipper(492, 100, { C("6a6a8a"), C("7f7fa0"), C("9a9ab8"), C("b4b4cc") }); slipper(492, 108, { C("6a6a8a"), C("7f7fa0"), C("9a9ab8"), C("b4b4cc") })
end
-- K17 coussin de sol rond bleu mer et petit plaid roule : le coin de Bebe
obj(324, 196, 348, 220, function(o)
  -- galette de sol plate, capitonnee (vue de dessus : rebord plus sombre en bas)
  o.e(336, 209, 11, 8, C("24587c")); o.e(336, 207, 10, 7, C("2c6c96")); o.e(334, 206, 7, 4, C("3a82ae")); o.e(332, 204, 2, 1, C("5a9cc6"))
  for a = 0, 5 do local t = a / 6 * math.pi * 2; o.p(336 + math.floor(math.cos(t) * 5 + 0.5), 207 + math.floor(math.sin(t) * 3 + 0.5), C("24587c")) end
  o.p(336, 207, C("24587c"))
  o.e(345, 214, 4, 3, P.cream[3]); o.e(344, 213, 2, 1, P.cream[4]); o.p(347, 215, P.cream[1])
end)
-- K19 jouets de Bebe : anneaux empiles, petit canard jaune, pot a bulles et sa baguette
do
  obj(350, 216, 360, 232, function(o)
    o.v(355, 216, 230, P.cream[2]); o.r(351, 228, 359, 231, P.apple[3]); o.r(352, 224, 358, 227, P.mustard[3]); o.r(353, 220, 357, 223, C("5a9a6a")); o.e(355, 218, 1, 1, P.teal[3])
  end)
  obj(363, 222, 372, 230, function(o) o.e(367, 227, 4, 3, C("f2d24a")); o.e(369, 224, 2, 2, C("f2d24a")); o.p(372, 224, C("e8843a")); o.p(369, 223, LINE) end)
  obj(320, 226, 330, 236, function(o) o.r(321, 228, 326, 236, C("b8dcea")); o.r(321, 226, 326, 227, C("e86a8a")); o.l(327, 233, 330, 227, P.grey[3]); o.e(330, 226, 1, 1, P.grey[3]) end)
end
-- K18 petite valise turquoise foncee entrouverte (une tentacule de tissu depasse), etiquette « 44 » (Oe3)
obj(164, 232, 190, 250, function(o)
  o.r(165, 236, 187, 249, C("1f5a60")); o.h(165, 187, 236, C("2f7a80")); o.v(165, 236, 249, C("2f7a80"))
  o.r(165, 233, 187, 235, C("17474c"))         -- couvercle entrouvert
  o.h(172, 180, 232, C("6a4a2a"))              -- poignee
  for y = 237, 248, 4 do o.h(166, 186, y, C("17474c")) end
  -- tentacule de tissu mauve qui depasse
  o.s(183, 237, { ".mm", "m.m", "mm.", ".m.", "mm." }, { m = C("b896d0") })
end)
do -- etiquette de bagage « 44 »
  d.r(156, 238, 166, 246, LINE); d.r(157, 239, 165, 245, P.cream[4]); d.p(166, 241, C("8a6238"))
  R:text(158, 240, "44", C("3a2a2e"))
end

-- ================================================================== ETAGERE DU COUPLE (2..4, 1)
R.cur = "shelf"
do
  local Wd = { C("6e4a2e"), C("8e6440"), C("b08252"), C("caa06c") }
  obj(64, 30, 159, 63, function(o)
    o.r(64, 30, 159, 35, Wd[3]); o.h(64, 159, 30, Wd[4])
    o.r(64, 36, 159, 63, Wd[2])
    o.r(67, 38, 156, 48, Wd[1]); o.r(67, 51, 156, 61, Wd[1])
    o.h(67, 156, 49, Wd[3]); o.h(67, 156, 50, Wd[2])
    o.v(111, 36, 63, Wd[2]); o.v(112, 36, 63, Wd[3])
    o.v(64, 36, 63, Wd[3]); o.v(159, 36, 63, Wd[1]); o.h(64, 159, 63, Wd[1])
  end)
  -- dessus : boite a souvenirs ouverte (billets qui depassent), 3 polaroids penches, chapeau de paille au bord
  obj(68, 20, 86, 31, function(o)
    o.r(68, 24, 86, 31, P.apple[2]); o.h(68, 86, 24, P.apple[3])
    o.r(70, 20, 75, 26, C("f4e27a")); o.r(76, 21, 82, 26, C("9fc6e8")); o.r(80, 19, 84, 24, C("f2a9b8"))
  end)
  for k, pl in ipairs({ { 92, 21, -1 }, { 100, 20, 0 }, { 108, 21, 1 } }) do
    local x0, y0 = pl[1], pl[2]
    obj(x0, y0 - 1, x0 + 7, y0 + 9, function(o)
      for y = 0, 9 do local sx = (pl[3] * (y - 5)) // 5; o.h(x0 + sx, x0 + sx + 6, y0 + y, P.white) end
      o.r(x0 + 1, y0 + 1, x0 + 5, y0 + 5, ({ C("8ac0d8"), C("cfe0c0"), C("f2c9a8") })[k])
      o.p(x0 + 2, y0 + 3, P.skin[1]); o.p(x0 + 4, y0 + 3, P.skin[2])
    end)
  end
  obj(140, 21, 160, 33, function(o)        -- chapeau de paille accroche au bord
    o.e(150, 28, 9, 4, C("e6c87a")); o.e(150, 25, 5, 3, C("d4b060")); o.h(145, 155, 27, P.teal[2]); o.p(146, 24, C("f4dc9a"))
    for x = 142, 158, 3 do o.p(x, 30, C("c9a85a")) end
  end)
  -- niveau haut : carnet de voyage ouvert (petits dessins), deux tasses depareillees
  obj(70, 40, 92, 48, function(o)
    o.r(70, 41, 80, 48, P.cream[4]); o.r(82, 41, 92, 48, P.white); o.v(81, 40, 48, C("8a6238"))
    o.e(74, 44, 2, 1, C("3d8fc4")); o.h(72, 78, 46, C("8a8478")); o.l(84, 46, 88, 42, C("3a8a4a")); o.p(90, 44, P.apple[3])
  end)
  H.mug(d, 96, 48, P.mustard, false)
  H.mug(d, 103, 48, { C("6a7aa0"), C("8a9ac0"), C("aab8d8") }, false)
  -- niveau bas : galet peint bleu, petit robot en kit (DLR), livres
  H.pebble(d, 72, 61, { C("2c5c8a"), C("3d7fb0"), C("7ab0d8") })
  d.p(74, 58, P.white); d.p(76, 59, P.white)
  H.robot(d, 82, 61)
  H.books(d, 116, 61, { { 3, 9, P.apple[2], P.gold[3] }, { 2, 8, C("3a4a6a") }, { 3, 7, P.cream[3] }, { 3, 9, C("5a7a4a"), P.cream[4] }, { 2, 6, C("8a6ab0") }, { 3, 8, P.teal[2] } })
  -- niveau haut, a droite : bougie et petit bouquet seche
  obj(118, 40, 126, 48, function(o) o.r(119, 43, 124, 48, P.cream[4]); o.p(121, 41, C("f6c84a")); o.p(121, 40, C("fff0b0")) end)
  obj(132, 38, 144, 48, function(o) o.r(135, 43, 140, 48, P.sage[3]); o.l(137, 43, 134, 38, C("c46a4a")); o.l(138, 43, 141, 38, C("e0b06a")); o.l(137, 43, 137, 38, C("8a9a6a")) end)
  R:castShadow(64, 36, 159, 63, 2)
end

-- ================================================================== LIT KING SIZE (12..14, 1..2), peint bas
R.cur = "bed"
do
  local HB = { C("4f5e4a"), C("62735c"), C("788a70"), C("8fa086") }       -- tete de lit rembourree, sauge fonce
  local SH = { C("c9c3b2"), C("e0dbcd"), C("efebe0"), C("f8f6ef") }       -- linge blanc casse
  obj(380, 20, 483, 98, function(o)
    -- tete de lit arrondie, capitonnee
    o.r(382, 23, 481, 36, HB[2]); o.h(384, 479, 21, HB[3]); o.h(383, 480, 22, HB[3]); o.h(382, 481, 23, HB[4])
    for y = 26, 34, 4 do for x = 388, 476, 8 do o.p(x + ((y // 4) % 2) * 4, y, HB[1]) end end
    o.v(382, 23, 36, HB[3]); o.v(481, 23, 36, HB[1])
    -- matelas et drap
    o.r(382, 37, 481, 92, SH[3]); o.v(382, 37, 92, SH[4]); o.v(481, 37, 92, SH[2])
    -- oreillers : deux grands neutres, deux petits (turquoise sombre, rouge pomme)
    for _, ox in ipairs({ 386, 434 }) do
      o.r(ox, 38, ox + 42, 48, SH[4]); o.h(ox, ox + 42, 48, SH[2]); o.v(ox + 42, 39, 48, SH[2]); o.h(ox + 2, ox + 40, 38, P.white)
    end
    o.e(410, 49, 7, 4, P.teal[3]); o.e(409, 48, 4, 2, P.teal[4]); o.p(414, 51, P.teal[2])
    o.e(456, 49, 7, 4, P.apple[3]); o.e(455, 48, 4, 2, P.apple[4]); o.p(460, 51, P.apple[2])
    -- couette : cote droit (x = 14) borde au carre, cote gauche (x = 12) defait, en boule
    local Q = { C("b8c4ac"), C("cdd7c0"), C("dfe6d4"), C("eef2e6") }
    o.r(432, 55, 481, 92, Q[2]); o.h(432, 481, 55, Q[4]); o.h(432, 481, 56, Q[3]); o.v(481, 56, 92, Q[1])
    for x = 436, 478, 10 do o.v(x, 58, 90, Q[1]) end
    o.e(410, 70, 22, 13, Q[2]); o.e(404, 66, 14, 8, Q[3]); o.e(400, 63, 6, 3, Q[4])
    o.l(392, 72, 420, 64, Q[1]); o.l(396, 78, 426, 74, Q[1])
    o.p(386, 82, Q[1]); o.p(424, 80, Q[1])
    -- K02 plaid moutarde plie au pied du lit
    local M = P.mustard
    o.r(382, 82, 481, 92, M[3]); o.h(382, 481, 82, M[4]); o.h(382, 481, 92, M[1])
    for x = 386, 478, 6 do o.v(x, 83, 91, M[2]) end
    -- cadre de lit bas, bois clair, pieds
    o.r(381, 93, 482, 96, C("a8804e")); o.h(381, 482, 93, C("c99a62")); o.h(381, 482, 96, C("7a5a34"))
    o.r(382, 97, 385, 98, C("6a4a2a")); o.r(478, 97, 481, 98, C("6a4a2a"))
  end)
  -- K03 livre ouvert a plat et telephone qui charge, cote defait
  obj(388, 54, 399, 61, function(o) o.r(388, 54, 393, 61, P.white); o.r(394, 54, 399, 61, P.cream[4]); o.v(393, 54, 61, C("8a6a4a")); for y = 56, 60, 2 do o.h(389, 392, y, C("b8b0a0")); o.h(395, 398, y, C("b8b0a0")) end end)
  obj(420, 50, 425, 59, function(o) o.r(420, 50, 425, 59, P.anth[1]); o.r(421, 51, 424, 57, C("5a7ab0")); o.p(422, 58, P.anth[3]) end)
  d.l(422, 49, 418, 36, C("e6e0d2"))
  R:castShadow(381, 37, 483, 98, 3)
end
-- lumiere chaude de la lampe de chevet sur le plancher, et des tablettes
do
  local m = R:tintMask(function(p, cc) return I.mix(p, cc, "f6c470", 0.14) end)
  R:ellipseMask(m, 368, 40, 24, 10)
end

-- ------------------------------------------------------------------ ombres, porte
R:wallShadows()
R.cur = "door_decor"
R:southDoor({
  tx = 9, line = LINE, post = C("f1ebdc"), postLt = C("faf6ec"), postDk = C("cfc5ae"),
  dark = C("4a3a2c"), dark2 = C("3a2e24"),
  outside = function(x, y, k)                 -- le couloir : parquet et chemin de tapis
    if k == 0 then return C("4a3a2c") end
    return ((x // 6) % 2 == 0) and C("2a5c6a") or C("22505e")
  end,
})

R:finish({
  sunK = 1.08,
  furniture = {
    { name = "shelf", kind = Tl.Shelf, over = 14, overWall = true },
    { name = "bed", kind = Tl.Bed, over = 14, overWall = true },
  },
  wallDecor = { "wall_decor", "door_decor" },
  flat = { "flat" },
  taps = { { "shelf", "shelf" }, { "bed", "bed" } },
  free = { "spawn", "bebeSpot", "from_couloirMoselle" },
  forbid = H.forbid(),
  zooms = {
    { "lit", 340, 0, 236, 140 },
    { "etagere", 50, 0, 300, 70 },
    { "bebe", 140, 120, 250, 140 },
    { "ouest", 0, 150, 120, 220 },
    { "est", 470, 50, 106, 320 },
  },
})
end)
