-- @livrable
-- Chambre de Poulpette (maison de ChatChoux et Choupisson, Est de la Moselle
-- frontaliere). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre chambre_poulpette
--
-- 448x320 : 14x10 cases de 32. « Et une chambre aux couleurs de la mer, pour
-- toi ! » : la place gardee, prete depuis longtemps (brief §4 : P01..P24 et
-- deux oeufs). Sol peint comme une mer calme (tout le plancher est la tuile
-- « tapis mer »), grande spirale de nautile, murs ecume et lambris bleu
-- marine a ligne de flottaison, hublot dore. Lit bas (11..12, 1..2, praticable)
-- a tete de bois flotte ; etagere (2..3, 1) des cadeaux d'etape, chacun noue
-- d'un ruban turquoise sombre, dans l'ordre du voyage. Pas de lampe-coquillage
-- copiee de la maison des Guilis (decision de l'utilisateur) : un petit phare
-- veilleuse a la place.
--
-- Grille recalculee comme ChambrePoulpetteInterior (MoselleInterieurs.ts),
-- comparee a grille_chambre_poulpette.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts chambrePoulpette > assets-src/cartes/chambre_poulpette/grille_chambre_poulpette.json"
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
local R = I.room(px, { id = "chambrePoulpette", file = "chambre_poulpette", TW = 14, TH = 10, dir = DIR })
local TW, TH, T, W = R.TW, R.TH, R.T, R.W
R:fillBorder(function() return Tl.WallWhite end, Tl.SeaRug)
R:set(7, TH - 1, Tl.Exit)
for y = 1, 2 do for x = 11, 12 do R:set(x, y, Tl.Bed) end end
for x = 2, 3 do R:set(x, 1, Tl.Shelf) end
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({ spawn = c(7, 8), bed = { 12 * T, 2 * T }, from_couloirMoselle = c(7, 8) })

local d = I.pen(R)
local function obj(x0, y0, x1, y1, fn, line) local ln = LINE; if line == false then ln = nil end; return I.objAt(R, x0, y0, x1, y1, ln, fn) end
local MAUVE = { C("6e5490"), C("8a6aac"), C("a88ac8"), C("c8b0e0") }
local DRIFT = { C("8a7a64"), C("a8987e"), C("c4b49a"), C("dccfb6") }     -- bois flotte

-- ------------------------------------------------------------------ P03 murs : ecume en haut, lambris bleu marine, ligne de flottaison
local FOAM = { C("a8cfca"), C("bcdcd6"), C("cfe8e2"), C("e2f2ee") }
H.walls(R, {
  paint = FOAM, lower = { C("2c4a6a"), C("355678") }, railY = 17,
  rail = { C("2c4a6a"), C("f2f0e6"), C("cfe8e2") },
  plinth = { DRIFT[1], DRIFT[2], DRIFT[3] },
  side = { C("c4e0da"), C("d4ebe6") }, sideLower = { C("2f4f70"), C("3a5d80") },
})
-- P04 frise de vagues blanches sur le lambris bleu, tout le long du mur du fond
for y = 20, 26 do
  for x = 0, W - 1 do
    if R.reg[y * W + x] == "top" and x > y and x < W - 1 - y then
      local u = x % 12
      local wave = 22 + math.floor(2.2 * math.sin(u / 12 * math.pi * 2) + 0.5)
      if y == wave then R:S(x, y, C("f2f0e6")) elseif y == wave + 1 then R:S(x, y, C("5a7ea0")) end
    end
  end
end

-- ------------------------------------------------------------------ P01 sol : une mer calme ; P02 grande spirale de nautile
local SEA = { C("1f5664"), C("26636f"), C("2b6c78"), C("3a8088") }
R:paintFloor(function(x, y)
  local fx, fy = x - R.FX0, y - R.FY0
  local edge = math.min(fx, fy, R.FX1 - x, R.FY1 - y)
  -- bordure de sable le long des plinthes, ourlet d'ecume
  local sand = 6 + math.floor(1.5 * math.sin(x * 0.19) + math.sin(y * 0.23))
  if edge < sand then return (hash(x, y, 8101) < 0.12) and C("d6c08e") or C("e4d2a2") end
  if edge == sand then return C("e8f2ec") end
  if edge == sand + 1 then return (x + y) % 3 == 0 and C("cfe8e2") or SEA[4] end
  local cc = SEA[3]
  -- spirale de nautile, deux tons de bleu, tres douce
  local sx, sy = x - 224, y - 160
  local r = math.sqrt(sx * sx + (sy * 1.15) ^ 2)
  if r < 66 then
    local a = math.atan(sy * 1.15, sx)
    local phase = (math.log(r + 1) / math.log(1.85) - a / (2 * math.pi)) % 1
    if phase < 0.12 then cc = SEA[4] elseif phase < 0.5 then cc = SEA[2] end
  end
  -- cretes de vagues : tirets clairs ondules
  local wy = (fy + math.floor(3 * math.sin(fx * 0.09))) % 22
  if wy == 0 and vnoise(x, y, 11, 8102) > 0.45 and r >= 66 then cc = C("6fb0b4") end
  if wy == 1 and vnoise(x, y, 11, 8102) > 0.7 and r >= 66 then cc = SEA[4] end
  return cc
end)

-- ================================================================== MUR NORD
R.cur = "wall_decor"
-- P12 guirlande de bulles (ampoules rondes bleu pale)
I.garland(R, 64, 224, 1, { wire = C("8a9aa0"), sag = 3, spans = 2, step = 12, first = 5, bulbs = { C("b8e4f0"), C("d6f0f6"), C("a8d8ea") }, glow = P.white })
I.garland(R, 262, 415, 1, { wire = C("8a9aa0"), sag = 3, spans = 2, step = 12, first = 5, bulbs = { C("b8e4f0"), C("d6f0f6"), C("a8d8ea") }, glow = P.white })
-- P05 hublot rond, cadre de laiton : ciel dore, cime d'un pommier, reflets de la riviere ; P16 rideau bleu
do
  local cx, cy, r = 240, 15, 11
  for y = cy - r - 3, cy + r + 3 do
    for x = cx - r - 3, cx + r + 3 do
      local dd = math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2)
      if dd <= r + 3.4 then
        local cc
        if dd > r + 2.4 then cc = LINE
        elseif dd > r then cc = (x + y < cx + cy) and P.brass[4] or P.brass[2]
        else
          local t = (y - (cy - r)) / (2 * r)
          cc = (t < 0.35) and P.sky[3] or ((t < 0.6) and P.sky[2] or P.sky[1])
          if t > 0.7 then cc = ((x + y) % 4 == 0) and C("bfe0ea") or C("6fb0d0") end
          if t > 0.5 and t <= 0.7 and x > cx - 2 then cc = P.green[3] end
          if t > 0.45 and t <= 0.6 and x > cx + 3 then cc = P.green[2] end
        end
        d.p(x, y, cc)
      end
    end
  end
  d.p(cx + 6, cy - 1, P.apple[3]); d.p(cx + 3, cy + 1, P.apple[3])
  for _, a in ipairs({ 0, 90, 180, 270 }) do local t = math.rad(a + 45); d.p(cx + math.floor(math.cos(t) * (r + 1.5) + 0.5), cy + math.floor(math.sin(t) * (r + 1.5) + 0.5), P.brass[1]) end
  -- rideau : deux pans fins sur les cotes
  for _, sx in ipairs({ cx - r - 8, cx + r + 4 }) do
    for y = 1, 29 do for x = sx, sx + 3 do d.p(x, y, ((x + (y // 3)) % 3 == 0) and C("3a6a9a") or C("4a80b0")) end end
    d.h(sx, sx + 3, 19, P.teal[2])
  end
  d.h(cx - r - 10, cx + r + 9, 1, C("8a6a4a"))
  -- P21 tache de soleil ronde au sol, qui glisse vers le bas-droite
  for y = R.FY0, R.FY0 + 84 do
    local ox = (y - R.FY0) * 0.45
    local ry = (y - R.FY0 - 42) / 42
    if math.abs(ry) <= 1 then
      local half = math.floor(28 * math.sqrt(1 - ry * ry))
      for x = math.floor(cx + 8 + ox - half), math.floor(cx + 8 + ox + half) do R.sun[y * W + x] = true end
    end
  end
end
-- Oe1 portemanteau a huit crochets (un par tentacule), un sac a bulles
do
  d.r(188, 9, 222, 13, LINE); d.r(189, 10, 221, 12, DRIFT[3]); d.h(189, 221, 10, DRIFT[4])
  for k = 0, 7 do local x = 191 + k * 4; d.p(x, 14, DRIFT[2]); d.p(x, 15, DRIFT[1]) end
  obj(200, 15, 208, 26, function(o)        -- sac a bulles : petit sac de toile bleu pale a bulles
    o.r(200, 18, 208, 26, C("bfdce8")); o.h(200, 208, 18, C("d8eef4"))
    o.l(202, 18, 203, 15, C("8aa0b0")); o.l(206, 18, 205, 15, C("8aa0b0"))
    o.e(203, 22, 1, 1, P.white); o.e(206, 24, 1, 1, C("9fc6e0")); o.p(204, 25, P.white)
  end)
  R:shade(R.wallShadow, 189, 14, 222, 14)
end
-- P13 algue suspendue, longues feuilles ondulantes
I.hangingPlant(R, 170, 1, { line = LINE, cord = C("e6dcc2"), pot = { DRIFT[1], DRIFT[2], DRIFT[3] },
  leaf = { C("2f5a4a"), C("3e7a5a"), C("5a9a6a"), C("8ac08a") }, potW = 4, cordLen = 5, trail = 22, bottom = 30, stems = { -5, -2, 1, 4 } })
-- P14 calendrier des marees : courbe de vagues et colonnes de petits traits
do
  d.r(132, 4, 152, 24, LINE); d.r(133, 5, 151, 23, C("f6f2e6")); d.r(133, 5, 151, 7, C("3a6a9a"))
  for x = 134, 150 do d.p(x, 12 + math.floor(2 * math.sin((x - 134) * 0.6) + 0.5), C("3a80b0")) end
  for col = 0, 3 do for row = 0, 2 do d.h(135 + col * 4, 136 + col * 4, 17 + row * 2, C("8a8478")) end end
  d.p(142, 4, P.apple[3])
end
-- P10 carte de la Mer des Bulles encadree : iles rondes, bulles dans la marge, aucun texte
I.frame(R, 276, 4, 324, 25, { line = LINE, frame = { DRIFT[1], DRIFT[3], DRIFT[4] }, border = 2, mat = C("f2e6c4"),
  paint = function(o, x0, y0, x1, y1)
    o.r(x0, y0, x1, y1, C("8ac4dc"))
    for _, isl in ipairs({ { 0.2, 0.4, 3 }, { 0.45, 0.65, 2 }, { 0.7, 0.35, 4 }, { 0.85, 0.75, 2 }, { 0.32, 0.8, 1 } }) do
      local ix, iy = x0 + math.floor((x1 - x0) * isl[1]), y0 + math.floor((y1 - y0) * isl[2])
      o.e(ix, iy, isl[3], math.max(1, isl[3] - 1), C("e8d6a0")); o.p(ix, iy, C("7fb25f"))
    end
    for k = 0, 4 do o.p(x0 + 1 + k * 9, y1 - 1, P.white); o.p(x0 + 5 + k * 9, y0 + 1, C("d6f0f6")) end
    o.l(x0 + 9, y0 + 7, x0 + 21, y0 + 12, C("c46a4a"))     -- un trajet pointille
  end })
-- P11 mobile d'etoiles de mer au-dessus du lit
do
  d.h(360, 408, 4, DRIFT[2]); d.p(384, 2, LINE); d.p(384, 3, DRIFT[1])
  local stars = { { 364, 11, C("f2a07a") }, { 376, 15, C("e8c86a") }, { 392, 12, C("e88a8a") }, { 404, 16, C("f2b48a") } }
  for _, s in ipairs(stars) do
    d.v(s[1], 5, s[2] - 3, C("cfc8b8"))
    d.s(s[1] - 2, s[2] - 2, { "..s..", "sssss", ".sss.", "s...s" }, { s = s[3] })
  end
end

-- ================================================================== MUR OUEST : P15 miroir rond « bulle »
do
  local cx, cy = 15, 144
  d.e(cx, cy, 11, 14, LINE); d.e(cx, cy, 10, 13, P.white); d.e(cx, cy, 8, 11, C("cfe8ee"))
  d.e(cx - 3, cy - 5, 2, 3, C("eef8fa")); d.e(cx + 3, cy + 6, 3, 2, C("b8d8e0"))
  for _, b in ipairs({ { cx + 9, cy - 13 }, { cx + 12, cy - 8 }, { cx - 9, cy + 13 } }) do d.e(b[1], b[2], 1, 1, C("bfe4ee")) end
end

-- ================================================================== A PLAT : coussin bulle, etoile de mer, coquillages, pantoufles
R.cur = "flat"
-- P17 coussin de sol rond « bulle » blanc casse et bleu
obj(100, 196, 124, 220, function(o)
  o.e(112, 209, 11, 9, C("4a80b0")); o.e(112, 207, 10, 8, C("f2efe4")); o.e(109, 204, 5, 3, P.white)
  for a = 0, 7 do local t = a / 8 * math.pi * 2; o.p(112 + math.floor(math.cos(t) * 6 + 0.5), 207 + math.floor(math.sin(t) * 4 + 0.5), C("8ab8d0")) end
  o.p(112, 207, C("4a80b0"))
end)
-- P18 etoile de mer et deux coquillages poses au sol
obj(292, 168, 302, 178, function(o) o.s(292, 168, { "....s....", "...sss...", "sssssssss", ".sssssss.", "..sssss..", ".ss...ss.", "ss.....ss" }, { s = C("f2a07a") }); o.p(296, 171, C("ffd0b0")) end)
obj(104, 104, 113, 112, function(o) o.s(104, 104, { "..sss..", ".sssss.", "sssssss", "s.s.s.s", ".sssss.", "..sss.." }, { s = C("f4d6c2") }); o.p(106, 106, C("fbeee2")) end)
obj(328, 230, 336, 238, function(o) o.e(332, 234, 3, 2, C("e8c8d8")); o.l(330, 235, 334, 232, C("c8a0b8")); o.p(331, 233, P.white) end)
-- P19 pantoufles mauves minuscules, quatre en cercle (pour une pieuvre)
for k, a in ipairs({ { 358, 104 }, { 368, 101 }, { 376, 107 }, { 364, 113 } }) do
  obj(a[1], a[2], a[1] + 5, a[2] + 4, function(o) o.r(a[1], a[2] + 1, a[1] + 5, a[2] + 4, MAUVE[3]); o.r(a[1] + 3, a[2], a[1] + 5, a[2] + 3, MAUVE[2]); o.p(a[1] + 1, a[2] + 2, MAUVE[4]) end)
end

-- ================================================================== ETAGERE DES CADEAUX D'ETAPE (2..3, 1)
R.cur = "shelf"
do
  obj(64, 31, 127, 63, function(o)
    o.r(64, 31, 127, 36, DRIFT[3]); o.h(64, 127, 31, DRIFT[4])
    o.r(64, 37, 127, 63, DRIFT[2])
    o.r(67, 39, 124, 49, C("5a6a6a")); o.r(67, 52, 124, 61, C("5a6a6a"))
    o.h(67, 124, 50, DRIFT[3]); o.h(67, 124, 51, DRIFT[1])
    o.v(64, 37, 63, DRIFT[4]); o.v(127, 37, 63, DRIFT[1]); o.h(64, 127, 63, DRIFT[1])
    for y = 38, 62, 5 do o.p(65, y, DRIFT[1]) end
  end)
  local RIB = P.teal[2]
  -- 1 Normandie : bocal de sable et coquillage, etiquette a petite bulle (Oe3)
  obj(69, 39, 77, 49, function(o)
    o.r(69, 41, 77, 49, P.glass[2]); o.r(70, 45, 76, 49, C("e4d2a2")); o.p(73, 44, C("f4d6c2")); o.p(74, 44, C("f4d6c2"))
    o.r(69, 39, 77, 40, DRIFT[2]); o.h(69, 77, 42, RIB)
    o.r(71, 46, 75, 48, P.white); o.p(72, 47, C("8ac4dc")); o.p(73, 46, P.white)
  end)
  -- 2 Luxembourg : bougeoir de cuivre
  obj(81, 39, 88, 49, function(o) o.r(83, 42, 86, 47, P.cream[4]); o.p(84, 40, C("f6c84a")); o.p(84, 39, C("fff0b0")); o.r(81, 47, 88, 49, P.copper[3]); o.h(81, 88, 47, P.copper[4]); o.h(82, 87, 46, RIB) end)
  -- 3 DLR : kit de robot a monter, boite ouverte
  obj(91, 41, 103, 49, function(o)
    o.r(91, 43, 103, 49, C("e8e4d8")); o.h(91, 103, 43, P.white); o.r(92, 41, 97, 42, C("cfc8b8"))
    o.r(93, 45, 96, 47, P.grey[3]); o.p(94, 45, C("4fc0d0")); o.r(98, 45, 101, 46, P.grey[2]); o.p(100, 47, P.apple[3])
    o.v(97, 43, 49, RIB)
  end)
  -- 4 Audun : bocal de mirabelles confites
  H.jar(d, 106, 49, C("e3b23a"), RIB)
  -- 5 Soller : barque miniature
  obj(114, 43, 125, 49, function(o)
    o.r(115, 46, 124, 48, C("c8402e")); o.h(114, 125, 45, C("f2f0e6")); o.h(116, 123, 49, C("8a4a2a"))
    o.v(119, 41, 45, DRIFT[1]); o.s(120, 41, { "s.", "ss", "s." }, { s = P.white }); o.h(115, 124, 47, RIB)
  end)
  -- niveau bas : livres et boite a biscuits (P23), coquillages
  H.books(d, 69, 61, { { 3, 8, C("3a6a9a"), P.cream[4] }, { 2, 7, MAUVE[2] }, { 3, 9, P.teal[2], P.gold[3] }, { 2, 6, C("e8c86a") } })
  obj(84, 54, 96, 61, function(o) o.r(84, 55, 96, 61, C("3a6a9a")); o.h(84, 96, 55, C("5a8ac0")); o.e(90, 58, 2, 1, C("e8c86a")); o.h(84, 96, 54, C("2a5480")) end)
  obj(100, 56, 112, 61, function(o) o.r(100, 57, 105, 61, P.white); o.r(106, 57, 112, 61, P.cream[4]); o.v(106, 56, 61, C("8a6a4a")); o.h(101, 104, 59, C("b8b0a0")) end)
  -- P09 petit phare-veilleuse, cote droit (dessus de l'etagere)
  obj(113, 13, 122, 32, function(o)
    o.r(115, 17, 120, 31, P.white); for y = 19, 31, 6 do o.h(115, 120, y, P.apple[3]); o.h(115, 120, y + 1, P.apple[3]) end
    o.r(114, 14, 121, 16, C("f6e08a")); o.p(116, 15, C("fff6c0")); o.r(115, 13, 120, 13, C("3a6a9a")); o.h(113, 122, 31, DRIFT[1])
  end)
  -- livre ouvert pose a plat sur le dessus
  obj(70, 27, 84, 33, function(o) o.r(70, 28, 76, 33, P.white); o.r(78, 28, 84, 33, P.cream[4]); o.v(77, 27, 33, C("8a6a4a")); o.h(71, 75, 30, C("b8b0a0")); o.h(79, 83, 30, C("b8b0a0")) end)
  R:castShadow(64, 37, 127, 63, 2)
end

-- ================================================================== LIT BAS (11..12, 1..2), tete de bois flotte arrondie
R.cur = "bed"
do
  local SEAQ = { C("2c5c8a"), C("3a74a6"), C("4a8ac0"), C("74aad6") }    -- couette bleu ocean
  obj(348, 16, 418, 98, function(o)
    -- tete de lit en bois flotte arrondi
    o.e(383, 30, 33, 12, DRIFT[2]); o.e(381, 27, 29, 8, DRIFT[3]); o.e(378, 24, 18, 3, DRIFT[4])
    o.r(350, 30, 416, 37, DRIFT[2])
    for x = 356, 412, 9 do o.p(x, 32, DRIFT[1]) end
    -- drap blanc et mauve
    o.r(352, 37, 414, 92, C("f4f2ec")); o.v(352, 37, 92, P.white)
    o.r(352, 37, 414, 41, MAUVE[3]); o.h(352, 414, 41, MAUVE[2])
    -- oreillers : un en forme de coquille, un petit rond (P24)
    o.e(370, 47, 10, 5, C("f4d6e0")); for k = -8, 8, 4 do o.l(370, 51, 370 + k, 43, C("e0b8c8")) end; o.h(366, 374, 52, C("e0b8c8"))
    o.e(398, 47, 5, 4, C("f6f2e6")); o.e(397, 46, 3, 2, P.white); o.p(400, 49, C("d8d0c0"))
    -- couette bleu ocean a vagues
    o.r(352, 55, 414, 92, SEAQ[3]); o.h(352, 414, 55, SEAQ[4]); o.v(414, 56, 92, SEAQ[1])
    for y = 60, 90, 6 do for x = 354, 412 do if ((x // 4) + (y // 6)) % 2 == 0 and (x % 4) < 2 then o.p(x, y + ((x // 2) % 2), SEAQ[4]) end end end
    -- P07 plaid mauve plie au pied du lit
    o.r(352, 82, 414, 90, MAUVE[3]); o.h(352, 414, 82, MAUVE[4]); o.h(352, 414, 90, MAUVE[1])
    for x = 356, 412, 5 do o.v(x, 83, 89, MAUVE[2]) end
    -- cadre bas
    o.r(350, 91, 416, 95, DRIFT[2]); o.h(350, 416, 91, DRIFT[3]); o.h(350, 416, 95, DRIFT[1])
    o.r(351, 96, 354, 97, DRIFT[1]); o.r(412, 96, 415, 97, DRIFT[1])
  end)
  -- P22 lampe de chevet en tissu bleu, sur la tete du lit (cote 11)
  obj(354, 14, 364, 30, function(o) o.r(354, 14, 364, 21, C("4a80b0")); o.h(354, 364, 14, C("74aad6")); o.v(364, 15, 21, C("2c5c8a")); o.h(355, 363, 21, C("f6e08a")); o.v(359, 22, 30, DRIFT[1]) end)
  -- P24 petit plaid roule a sa taille
  obj(388, 70, 404, 78, function(o) o.e(396, 74, 8, 3, P.cream[3]); o.e(395, 73, 6, 2, P.cream[4]); o.e(403, 74, 1, 2, MAUVE[2]) end)
  R:castShadow(350, 37, 416, 97, 3)
end

-- ------------------------------------------------------------------ ombres, porte
R:wallShadows()
R.cur = "door_decor"
R:southDoor({
  tx = 7, line = LINE, post = DRIFT[2], postLt = DRIFT[4], postDk = DRIFT[1],
  dark = C("3a3830"), dark2 = C("2e2c26"),
  outside = function(x, y, k)
    if k == 0 then return C("3a3830") end
    return ((x // 6) % 2 == 0) and C("2a5c6a") or C("22505e")
  end,
})
-- P20 poignee en coquille et petite plaque a pieuvre blanche, sur le montant de la porte
d.r(258, 292, 268, 300, LINE); d.r(259, 293, 267, 299, DRIFT[3])
d.s(260, 294, { ".www.", "wbwbw", "wwwww", "w.w.w" }, { w = P.white, b = C("2a1c24") })
d.s(219, 292, { ".s.", "sss", "s.s" }, { s = C("f4d6c2") })

R:finish({
  sunK = 1.1,
  furniture = {
    { name = "shelf", kind = Tl.Shelf, over = 14, overWall = true },
    { name = "bed", kind = Tl.Bed, over = 16, overWall = true },
  },
  wallDecor = { "wall_decor", "door_decor" },
  flat = { "flat" },
  taps = { { "bed", "bed" } },
  free = { "spawn", "from_couloirMoselle" },
  forbid = H.forbid(),
  zooms = {
    { "nord", 50, 0, 380, 110 },
    { "sol", 100, 90, 260, 180 },
    { "porte", 180, 250, 120, 70 },
  },
})
end)
