-- @livrable
-- Deuxieme chambre de la maison de chatChoux et Choupisson : celle de
-- Petit-Choupisson (Est de la Moselle frontaliere). Vrai pixel art, 1 pixel =
-- 1 unite.
--
--   .\assets-src\build.ps1 -Filtre deuxieme_chambre
--
-- 448x320 : 14x10 cases de 32. Un vrai nid, un desordre presse, et un sac
-- deja boucle (« J'ai une chambre ici. Je ne bouge plus. Enfin... presque. ») :
-- brief §5, H01..H22 et trois oeufs. Murs ocre doux a frise de feuilles et de
-- glands, parquet chene blanchi (gris, loin des bruns de ses piquants pour
-- qu'il ressorte), fenetre nord sur une branche de pommier. Lit-nid
-- (2..3, 1..2, praticable) en osier tresse, bureau bas (10..11, 1). Sa place
-- (x 192..290, y 130..220) reste calme : un petit tapis rond vert mousse.
--
-- Grille recalculee comme DeuxiemeChambreInterior (MoselleInterieurs.ts),
-- comparee a grille_deuxieme_chambre.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts deuxiemeChambre > assets-src/cartes/deuxieme_chambre/grille_deuxieme_chambre.json"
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
local R = I.room(px, { id = "deuxiemeChambre", file = "deuxieme_chambre", TW = 14, TH = 10, dir = DIR })
local TW, TH, T, W = R.TW, R.TH, R.T, R.W
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
R:set(7, TH - 1, Tl.Exit)
for y = 1, 2 do for x = 2, 3 do R:set(x, y, Tl.Bed) end end
R:set(10, 1, Tl.StudyDesk); R:set(11, 1, Tl.StudyDesk)
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({ spawn = c(7, 8), bed = { 3 * T, 2 * T }, petitSpot = c(7, 5), from_couloirMoselle = c(7, 8) })

local d = I.pen(R)
local function obj(x0, y0, x1, y1, fn, line) local ln = LINE; if line == false then ln = nil end; return I.objAt(R, x0, y0, x1, y1, ln, fn) end
local MOSS = { C("3e5a2e"), C("557a3e"), C("6f9650"), C("94b86e") }
local WICK = { C("8a5a3e"), C("a8724e"), C("c48c62"), C("d8a87c") }     -- osier, plus rouge que ses piquants

-- ------------------------------------------------------------------ H01 murs ocre doux, H20 plinthes et cimaise
local OCHRE = { C("c99e5e"), C("d6ae70"), C("e2c086"), C("ecd2a2") }
H.walls(R, {
  paint = OCHRE, lower = { C("c39a62"), C("cfa86e") },
  rail = { C("7a6a52"), C("9a8a6e"), C("b4a688") }, plinth = { C("8a8070"), C("a69c8a"), C("bcb4a2") },
  side = { C("d8b880"), C("e2c48e") }, sideLower = { C("c9a26a"), C("d4ae76") },
})
R.cur = "wall_decor"
-- frise de feuilles et de glands peinte en haut du mur du fond
for x = 6, W - 7, 10 do
  if not (x > 150 and x < 266) then
    d.s(x, 4, { ".ll..", "lllg.", ".l.gg", "...gg" }, { l = MOSS[3], g = C("9a6a3e") })
    d.p(x + 3, 4, C("6a4a2a"))
  end
end

-- ------------------------------------------------------------------ H02 parquet chene blanchi a larges lames
local floor = H.parquet(R, { seed = 7401, rowH = 11, tones = { C("aaa08c"), C("a39984"), C("b0a692"), C("9e9480") },
  joint = C("7a7262"), grain = C("968c78"), lt = C("b8ae9a"), knot = C("6e6656") })
R:paintFloor(function(x, y) return floor(x, y) end)

-- ================================================================== MUR NORD
R.cur = "wall_decor"
-- H09 fenetre sur une branche de pommier, H21 rideau a rayures, H10 guirlande de feuilles
I.windowTop(R, 168, 247, 6, 26, {
  line = LINE, frame = { C("cfc8b8"), C("f3efe4"), C("fdfbf5") }, panes = 2,
  view = function(o, x0, y0, x1, y1)
    for y = y0, y1 do local t = (y - y0) / (y1 - y0); o.h(x0, x1, y, (t < 0.4) and P.sky[3] or ((t < 0.75) and P.sky[2] or P.sky[1])) end
    -- branche qui traverse la vitre, feuilles et pommes rouges au bord
    for x = x0, x1 do
      local by = y0 + 6 + math.floor((x - x0) * 0.12 + math.sin(x * 0.2))
      o.p(x, by, C("6a4a2e")); o.p(x, by + 1, C("4a3220"))
      if x % 5 == 0 then o.e(x + 1, by - 2, 2, 1, MOSS[3]); o.p(x, by - 3, MOSS[4]) end
      if x % 7 == 3 then o.e(x - 1, by + 3, 2, 1, MOSS[2]) end
    end
    for _, a in ipairs({ { 0.2, 12 }, { 0.47, 14 }, { 0.78, 15 }, { 0.92, 11 } }) do
      local ax = x0 + math.floor((x1 - x0) * a[1])
      o.e(ax, y0 + a[2], 2, 2, P.apple[3]); o.p(ax - 1, y0 + a[2] - 1, P.apple[4]); o.p(ax, y0 + a[2] - 3, C("4a3220"))
    end
  end,
  sill = { C("bfb5a0"), C("ece5d4"), C("faf6ec") },
  curtain = { C("e8e0c8"), C("6f9650"), C("f2ecd8") }, cw = 7, cDrop = 3,
  rod = { C("6a4a2a"), C("a07a46") },
  sun = { len = 110, slope = 0.5 },
})
do -- guirlande de petites feuilles autour de la fenetre
  for x = 152, 264, 4 do
    local y = 2 + math.floor(1.5 * math.sin((x - 152) * 0.12) + 1.5)
    d.p(x, y, MOSS[2]); d.p(x + 1, y, MOSS[3]); d.p(x + 1, y - 1, MOSS[4])
  end
  for y = 6, 26, 4 do d.p(152, y, MOSS[3]); d.p(153, y + 1, MOSS[2]); d.p(263, y, MOSS[3]); d.p(262, y + 1, MOSS[2]) end
end
-- H12 carte routiere froissee, epinglee, deux croix rouges
do
  local x0, x1, y0, y1 = 268, 304, 6, 24
  d.r(x0, y0, x1, y1, LINE)
  for y = y0 + 1, y1 - 1 do for x = x0 + 1, x1 - 1 do
    local fold = ((x - x0) % 9 == 0) or ((y - y0) % 7 == 0)
    d.p(x, y, fold and C("d6cfb6") or ((hash(x // 3, y // 3, 7501) < 0.5) and C("ece6cf") or C("e4dcc2")))
  end end
  d.l(x0 + 3, y1 - 4, x1 - 6, y0 + 4, C("d4a83a")); d.l(x0 + 2, y0 + 6, x1 - 2, y1 - 6, C("a8a090"))
  d.e(x0 + 8, y0 + 8, 3, 2, C("8ac4dc")); d.e(x1 - 9, y1 - 6, 2, 2, MOSS[3])
  for _, cx in ipairs({ { x0 + 6, y1 - 6 }, { x1 - 8, y0 + 6 } }) do d.p(cx[1], cx[2], P.apple[2]); d.p(cx[1] - 1, cx[2] - 1, P.apple[2]); d.p(cx[1] + 1, cx[2] + 1, P.apple[2]); d.p(cx[1] + 1, cx[2] - 1, P.apple[2]); d.p(cx[1] - 1, cx[2] + 1, P.apple[2]) end
  d.p(x0 + 2, y0 + 1, P.apple[3]); d.p(x1 - 2, y0 + 1, C("3a6aa8"))
end
-- H11 liege au-dessus du bureau : 4 polaroids et 3 post-its
do
  local x0, x1, y0, y1 = 322, 381, 3, 22
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE); d.r(x0, y0, x1, y1, C("8a6438"))
  for y = y0 + 1, y1 - 1 do for x = x0 + 1, x1 - 1 do d.p(x, y, (hash(x, y, 7502) < 0.22) and C("b98c5a") or C("c99c66")) end end
  local function polaroid(px0, py0, scene)
    d.r(px0, py0, px0 + 10, py0 + 12, P.white); d.v(px0 + 10, py0 + 1, py0 + 12, C("cfc8b8"))
    scene(d, px0 + 1, py0 + 1, px0 + 9, py0 + 8)
    d.p(px0 + 5, py0, P.apple[3])
  end
  polaroid(325, 5, H.scenes.dlr)
  polaroid(338, 7, function(o, a, b, cc, dd) o.r(a, b, cc, dd, C("c9cfd2")); o.r(a + 1, b + 3, a + 3, dd, C("8d9192")); o.r(a + 5, b + 2, cc - 1, dd, C("9a9e9f")); o.h(a, cc, dd, C("6e6a64")) end)   -- blocs gris d'une ancienne zone industrielle
  polaroid(351, 4, function(o, a, b, cc, dd) o.r(a, b, cc, dd, P.sky[2]); o.r(a, b + 4, cc, dd, MOSS[3]); o.l(a + 4, dd, a + 3, b + 4, C("5a5a60")); o.l(a + 5, dd, a + 4, b + 4, C("5a5a60")) end)   -- une route
  polaroid(364, 6, function(o, a, b, cc, dd) o.r(a, b, cc, dd, C("cfe3e8")); o.r(a + 3, b + 2, a + 5, dd, C("b8b8b0")); o.r(a + 2, b + 1, a + 6, b + 2, C("6f8ea0")); o.h(a, cc, dd, MOSS[3]) end)  -- tour de controle
  for k, col in ipairs({ C("f4e27a"), C("f2a9b8"), C("a8dca0") }) do
    local x = 330 + (k - 1) * 17
    d.r(x, 16, x + 5, 21, col); d.h(x + 1, x + 4, 18, C("8a8478"))
  end
  R:shade(R.wallShadow, x1 + 2, y0, x1 + 2, y1 + 2)
end

-- ================================================================== MUR OUEST : H13 pateres basses ; MUR EST : H14 affiche de ligne de bus
do
  d.r(20, 228, 22, 292, LINE); d.r(21, 229, 21, 291, C("9a8a6e"))
  -- casquette (verte), mini veste de pluie jaune, echarpe rouge pomme
  obj(22, 230, 30, 242, function(o) o.e(25, 236, 3, 5, MOSS[3]); o.r(28, 233, 30, 239, MOSS[2]); o.p(24, 234, MOSS[4]) end)
  obj(22, 248, 30, 268, function(o)
    o.r(22, 250, 30, 266, C("e8c64a")); o.v(22, 250, 266, C("f4dc7a")); o.h(22, 30, 258, C("c9a232"))
    for y = 252, 264, 4 do o.p(26, y, C("8a6a20")) end
  end)
  obj(22, 274, 30, 290, function(o)
    for y = 274, 290 do for x = 22, 30 do o.p(x, y, ((y // 3) % 2 == 0) and P.apple[3] or P.cream[3]) end end
  end)
  -- affiche de ligne de bus : un trait colore et des arrets ronds, aucun nom
  local y0, y1 = 68, 138
  d.r(419, y0, 441, y1, LINE); d.r(420, y0 + 1, 440, y1 - 1, P.cream[4])
  d.v(430, y0 + 6, y1 - 6, C("3a8a4a")); d.v(431, y0 + 6, y1 - 6, C("3a8a4a"))
  for y = y0 + 8, y1 - 8, 11 do d.e(430, y, 2, 2, LINE); d.e(430, y, 1, 1, P.white) end
  d.r(422, y0 + 2, 438, y0 + 4, C("3a8a4a")); d.e(430, y1 - 8, 2, 2, P.apple[3])
end

-- ================================================================== A PLAT : tapis, sac, livres, patins, panier, poussiere au soleil
R.cur = "flat"
-- H17 petit tapis rond vert mousse, tres discret, sous sa place
do
  local cx, cy, rx, ry = 240, 186, 58, 34
  for y = cy - ry, cy + ry do for x = cx - rx, cx + rx do
    local u, v = (x - cx) / rx, (y - cy) / ry
    local r = math.sqrt(u * u + v * v)
    if r <= 1 then d.p(x, y, (r > 0.92) and C("8aa070") or ((r > 0.86 and r < 0.89) and C("b0c49a") or C("9cb282"))) end
  end end
end
-- H06 sac a dos kaki rempli, deja boucle, carte pliee qui depasse
obj(100, 100, 124, 121, function(o)
  o.r(102, 104, 122, 120, C("6e7448")); o.e(112, 104, 10, 4, C("7e8452")); o.v(102, 104, 120, C("858c5a"))
  o.r(105, 111, 119, 119, C("5e6440")); o.h(105, 119, 111, C("7e8452"))
  o.r(110, 113, 113, 115, C("c9a24a"))                 -- boucle
  o.v(104, 100, 106, C("4e5236")); o.v(120, 100, 106, C("4e5236"))
  o.r(116, 101, 121, 106, C("ece6cf")); o.p(118, 103, C("3a8a4a")); o.p(119, 104, P.apple[3])
end)
-- H18 tour de quatre livres au sol pres de l'angle ouest
obj(40, 130, 60, 150, function(o)
  local books = { { 40, 146, 60, 150, P.apple[3] }, { 42, 141, 58, 145, C("3a6a9a") }, { 41, 136, 57, 140, P.mustard[3] }, { 43, 131, 59, 135, MOSS[3] } }
  for _, b in ipairs(books) do o.r(b[1], b[2], b[3], b[4], b[5]); o.h(b[1] + 1, b[3] - 1, b[2] + 1, P.cream[4]); o.v(b[3], b[2], b[4], LINE) end
end)
-- H16 patins a roulettes poses en desordre
do
  local function skate(x, y, flip)
    obj(x, y, x + 14, y + 9, function(o)
      if flip then
        o.r(x, y + 3, x + 13, y + 6, C("d4463a")); for _, wx in ipairs({ x + 1, x + 5, x + 9, x + 12 }) do o.e(wx, y + 2, 1, 1, C("e8c64a")) end
        o.h(x, x + 13, y + 7, P.cream[3])
      else
        o.r(x, y + 1, x + 9, y + 6, C("d4463a")); o.r(x + 6, y, x + 13, y + 4, C("e8705a")); o.h(x + 1, x + 6, y + 2, P.white)
        o.h(x, x + 13, y + 7, C("6a6a6a")); for _, wx in ipairs({ x + 2, x + 11 }) do o.e(wx, y + 8, 1, 1, C("e8c64a")) end
      end
    end)
  end
  skate(98, 196, false); skate(106, 210, true)
end
-- H15 panier de pommes et de noisettes
obj(388, 100, 412, 122, function(o)
  o.e(400, 114, 11, 7, WICK[2]); o.e(400, 111, 10, 4, WICK[1])
  for x = 391, 409, 3 do o.v(x, 113, 119, WICK[3]) end
  local fruits = { { 395, 108, P.apple }, { 401, 106, P.apple }, { 406, 109, P.apple } }
  for _, f in ipairs(fruits) do o.e(f[1], f[2], 2, 2, f[3][3]); o.p(f[1] - 1, f[2] - 1, f[3][4]) end
  for _, n in ipairs({ { 398, 111 }, { 403, 111 }, { 394, 112 }, { 407, 112 } }) do o.p(n[1], n[2], C("8a5a2e")); o.p(n[1] + 1, n[2], C("6a4220")) end
  o.l(392, 109, 400, 103, WICK[1]); o.l(400, 103, 408, 109, WICK[1])
end)
-- H19 poussiere doree dans le faisceau de la fenetre (trois points)
for _, pt in ipairs({ { 214, 58 }, { 236, 74 }, { 252, 92 } }) do d.p(pt[1], pt[2], C("f6e8b8")) end

-- ================================================================== LIT-NID (2..3, 1..2) : panier d'osier, couette patchwork
R.cur = "bed"
do
  obj(58, 22, 133, 99, function(o)
    -- panier rond en osier tresse (rebord haut a l'arriere)
    o.e(95, 60, 37, 37, WICK[1]); o.e(95, 59, 35, 35, WICK[2])
    for y = 24, 96, 3 do for x = 60, 130 do
      local dd = ((x - 95) / 35) ^ 2 + ((y - 59) / 35) ^ 2
      if dd <= 1 and dd > 0.72 and ((x + (y // 3) * 2) % 4 == 0) then o.p(x, y, WICK[3]) end
    end end
    -- matelas epais
    o.e(95, 61, 29, 29, C("efe8d8")); o.e(94, 60, 27, 27, C("f6f2e6"))
    -- couette patchwork a motifs de feuilles, qui deborde du panier
    local cols = { { MOSS[3], MOSS[4] }, { P.apple[3], P.apple[4] }, { P.mustard[3], P.mustard[4] }, { C("c9b28a"), C("e0cca4") }, { P.teal[3], P.teal[4] }, { MOSS[2], MOSS[3] } }
    for y = 56, 94 do for x = 64, 128 do
      local dd = ((x - 96) / 33) ^ 2 + ((y - 70) / 26) ^ 2
      if dd <= 1 and y >= 56 then
        local k = 1 + ((x - 64) // 11 + (y - 56) // 10 * 2) % #cols
        local pc = cols[k][1]
        local u, v = (x - 64) % 11, (y - 56) % 10
        if u == 0 or v == 0 then pc = C("e8dcc0")
        else
          -- une feuille en amande, nervure en biais, un patch sur deux
          local a, b = u - 5.5, v - 5
          local ra, rb = (a + b) * 0.7, (a - b) * 0.7
          if (k % 2 == 1) and (ra / 3.6) ^ 2 + (rb / 1.8) ^ 2 <= 1 then pc = (math.abs(rb) < 0.5) and cols[k][1] or cols[k][2] end
          if (k % 2 == 0) and ((u + v) % 4 == 0) then pc = cols[k][2] end
        end
        o.p(x, y, pc)
      end
    end end
    o.h(66, 126, 56, C("f2ecd8"))
    -- H04 oreiller epais et lisse, Oe2 deux pastilles cousues (ronde verte, carree jaune)
    o.e(95, 42, 17, 9, C("f6f2e6")); o.e(93, 40, 13, 6, P.white); o.h(80, 110, 50, C("d8d0bc"))
    o.e(86, 41, 2, 2, MOSS[3]); o.r(101, 39, 104, 42, C("f2d24a"))
    o.p(84, 39, C("e8dcc0")); o.p(103, 38, C("c9a232"))
  end)
  -- H05 lampe de chevet champignon (pied creme, chapeau rouge a points blancs), cote 3
  obj(118, 14, 134, 36, function(o)
    o.r(124, 26, 128, 35, P.cream[4]); o.v(124, 26, 35, P.white); o.h(122, 130, 35, P.cream[2])
    o.e(126, 22, 8, 6, P.apple[3]); o.r(118, 22, 134, 26, P.apple[3]); o.h(118, 134, 26, P.apple[2]); o.e(124, 19, 4, 2, P.apple[4])
    for _, s in ipairs({ { 122, 21 }, { 128, 19 }, { 131, 23 }, { 125, 24 } }) do o.p(s[1], s[2], P.white) end
    o.h(120, 132, 27, C("f6e08a"))
  end)
  R:castShadow(58, 40, 133, 99, 3)
end

-- ================================================================== BUREAU BAS (10..11, 1)
R.cur = "desk"
do
  obj(320, 30, 383, 63, function(o)
    o.r(320, 30, 383, 38, WICK[3]); o.h(320, 383, 30, WICK[4]); o.h(320, 383, 38, WICK[1])
    o.r(322, 39, 381, 60, WICK[2]); o.r(330, 41, 373, 47, WICK[1]); o.h(330, 373, 41, C("6a4430")); o.r(349, 43, 354, 44, P.brass[3])
    o.r(322, 48, 325, 62, WICK[1]); o.r(378, 48, 381, 62, WICK[1])
  end)
  -- lampe articulee verte, Oe3 post-it jaune : trois lignes et un gros point entoure de vert
  obj(372, 6, 383, 31, function(o)
    o.r(375, 28, 381, 31, MOSS[2]); o.l(378, 28, 375, 17, MOSS[1]); o.l(375, 17, 380, 9, MOSS[1])
    o.e(379, 9, 4, 3, MOSS[3]); o.h(375, 383, 11, MOSS[2]); o.h(376, 382, 12, C("f6e08a"))
  end)
  obj(363, 14, 371, 22, function(o)
    o.r(363, 14, 371, 22, C("f4e27a")); for k = 0, 2 do o.h(364, 369 - k, 15 + k * 2, C("8a8478")) end
    o.e(369, 20, 1.5, 1.5, C("3a8a3a")); o.p(369, 20, C("2a1c24"))
  end)
  -- Oe1 trois mini-reveils (rouge, jaune, vert), trois heures differentes
  local clocks = { { 323, P.apple[3], { 0, -2 }, { 2, 0 } }, { 333, C("e8c64a"), { 0, -2 }, { -2, 1 } }, { 343, MOSS[3], { 2, -1 }, { 0, 2 } } }
  for _, ck in ipairs(clocks) do
    local cx = ck[1] + 3
    obj(ck[1], 24, ck[1] + 7, 33, function(o)
      o.e(cx, 28, 3, 3, ck[2]); o.e(cx, 28, 2, 2, P.cream[4]); o.p(cx - 2, 24, ck[2]); o.p(cx + 2, 24, ck[2])
      o.p(cx + ck[3][1] // 2, 28 + ck[3][2] // 2, LINE); o.p(cx + ck[4][1] // 2, 28 + ck[4][2] // 2, LINE); o.p(cx, 28, LINE)
      o.p(cx - 2, 32, C("6a6a6a")); o.p(cx + 2, 32, C("6a6a6a"))
    end)
  end
  -- bol de mures, carnet et crayon, brosse ronde, tasse ebrechee
  obj(352, 30, 362, 37, function(o) o.e(357, 34, 5, 2, P.cream[4]); o.h(352, 362, 33, P.cream[2]); for _, m in ipairs({ 354, 357, 360 }) do o.p(m, 32, C("3a2a4a")); o.p(m + 1, 32, C("5a3a6a")) end end)
  obj(326, 34, 340, 38, function(o) o.r(326, 34, 335, 38, P.cream[4]); o.h(327, 333, 35, C("8a8478")); o.h(327, 331, 37, C("8a8478")); o.l(336, 38, 340, 34, C("e8c64a")); o.p(340, 34, C("6a6a6a")) end)
  obj(364, 32, 372, 37, function(o) o.r(364, 34, 368, 36, C("a8724e")); o.e(370, 35, 2, 2, C("6a6a6a")); o.p(369, 33, C("8a8a8a")); o.p(371, 37, C("8a8a8a")) end)
  H.mug(d, 344, 38, { C("6a7aa0"), C("8a9ac0"), C("aab8d8") }, false)
  d.p(347, 34, C("e8e0d0"))                        -- l'ebrechure
  R:castShadow(320, 39, 383, 63, 2)
end
-- H08 pile de trois coussins en guise de chaise (a sa taille), devant le bureau
R.cur = "flat"
obj(322, 66, 350, 88, function(o)
  o.e(336, 84, 13, 4, MOSS[2]); o.e(336, 83, 12, 3, MOSS[3])
  o.e(336, 78, 12, 4, P.apple[2]); o.e(336, 77, 11, 3, P.apple[3])
  o.e(336, 72, 11, 4, P.mustard[2]); o.e(336, 71, 10, 3, P.mustard[3]); o.p(336, 71, P.mustard[1])
end)

-- ------------------------------------------------------------------ ombres, porte, H22 porte-cle feuille
R:wallShadows()
R.cur = "door_decor"
R:southDoor({
  tx = 7, line = LINE, post = C("a69c8a"), postLt = C("bcb4a2"), postDk = C("8a8070"),
  dark = C("3a3428"), dark2 = C("2e2a22"),
  outside = function(x, y, k)
    if k == 0 then return C("3a3428") end
    return ((x // 6) % 2 == 0) and C("2a5c6a") or C("22505e")
  end,
})
d.p(210, 291, P.brass[2]); d.v(210, 292, 296, C("a9afb4")); d.s(207, 297, { ".l.", "lll", "lll", ".l." }, { l = MOSS[3] }); d.p(208, 297, MOSS[4])

R:finish({
  sunK = 1.1,
  furniture = {
    { name = "bed", kind = Tl.Bed, over = 14, overWall = true },
    { name = "desk", kind = Tl.StudyDesk, over = 14, overWall = true },
  },
  wallDecor = { "wall_decor", "door_decor" },
  flat = { "flat" },
  taps = { { "bed", "bed" } },
  free = { "spawn", "petitSpot", "from_couloirMoselle" },
  forbid = H.forbid(),
  zooms = {
    { "lit", 30, 0, 150, 130 },
    { "bureau", 260, 0, 188, 130 },
    { "sol", 80, 90, 260, 160 },
  },
})
end)
