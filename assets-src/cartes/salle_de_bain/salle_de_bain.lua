-- @livrable
-- Salle de bain de la maison de ChatChoux et Choupisson (Est de la Moselle
-- frontaliere). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre salle_de_bain
--
-- 384x288 : 12x9 cases de 32. « Super moderne », mais chaude : un spa de
-- famille ou tout est range... sauf un canard en caoutchouc (brief de decor
-- n°2 du narrative-designer, §1 : BA01..BA26). Marbre creme veine de gris-bleu
-- et de miel a joints de laiton, zellige turquoise sombre au mur nord, chene
-- miel, laiton brosse. Lumiere de 17 h par la fenetre depolie au-dessus de la
-- baignoire. Ce que la grille rend solide est peint sur ses cases exactes :
--   * baignoire (1..3, 1) : tablier de zellige, mousse, planche-pont ;
--   * meuble a deux vasques (5..7, 1) ;
--   * douche a l'italienne (9..10, 1..2) : paroi de verre, galets, etoile de mer.
-- Restent degages : depart (6, 7) et sortie (6, 8), et le couloir de 2 cases
-- devant (sol calme). Oeufs retenus : le bateau en papier (Oe2) et l'etoile de
-- mer (Oe3) ; la troisieme brosse a dents et le mini peignoir (Oe1, Oe4) sont
-- ecartes (« la chambre n'est pas preparee pour aujourd'hui »).
--
-- Grille recalculee comme SalleDeBainInterior (MoselleInterieurs.ts),
-- comparee a grille_salle_de_bain.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts salleDeBain > assets-src/cartes/salle_de_bain/grille_salle_de_bain.json"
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
local R = I.room(px, { id = "salleDeBain", file = "salle_de_bain", TW = 12, TH = 9, dir = DIR })
local TW, TH, T, W = R.TW, R.TH, R.T, R.W
R:fillBorder(function() return Tl.WallWhite end, Tl.MarbleFloor)
R:set(6, TH - 1, Tl.Exit)
for x = 1, 3 do R:set(x, 1, Tl.Bathtub) end
for x = 5, 7 do R:set(x, 1, Tl.KitchenUnit) end
for y = 1, 2 do for x = 9, 10 do R:set(x, y, Tl.Shower) end end
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({ spawn = c(6, 7), from_couloirMoselle = c(6, 7) })

local d = I.pen(R)
local function obj(x0, y0, x1, y1, fn, line) local ln = LINE; if line == false then ln = nil end; return I.objAt(R, x0, y0, x1, y1, ln, fn) end

-- ------------------------------------------------------------------ palette de la piece
local MARBLE = { C("d6cdbd"), C("e3dccf"), C("efe9de"), C("f7f3eb") }   -- creme (jamais #ece6da)
local VEIN_B, VEIN_H = C("bcc4c8"), C("dcc49a")                         -- veines gris-bleu et miel
local JOINT = C("c8a65a")                                               -- joints de laiton
local ZEL = { C("173f45"), C("1f5359"), C("2a6a70"), C("3a8487"), C("6fb3ae") }   -- zellige turquoise sombre
local ZJ = C("d9cfb8")                                                  -- joint du zellige
local OAK = { C("8a5d33"), C("a87745"), C("c08d52"), C("d6a466") }       -- chene miel
local PORC = { C("c9ced0"), C("dfe4e5"), C("f1f3f2"), C("fbfcfb") }     -- porcelaine (jamais #eef5f7)
local FOAM = { C("bcd3dc"), C("d8e8ee"), C("ebf3f5"), C("fafdfd") }
local WATER = { C("6aa9b8"), C("8cc3cf"), C("b2dbe2") }
local FRAME = { C("3a2430"), C("4e3340"), C("6a4a58") }                  -- cadre de la douche, brun-prune
local GLASS = { C("cfe2e4"), C("e4f0f0"), C("f6fbfa") }
local DUCK = { C("d99a1c"), C("f2c22e"), C("fbe27a") }
local BRASS = P.brass

-- ------------------------------------------------------------------ murs : blanc casse, cimaise de laiton, plinthes de marbre
H.walls(R, {
  paint = { C("dccfb2"), C("e8dec6"), C("f2eadb"), C("f8f3e8") },
  rail = { BRASS[1], BRASS[2], BRASS[3] },
  plinth = { MARBLE[1], MARBLE[3], MARBLE[4] },
  side = { C("e2d7bf"), C("ece3d0") }, sideLower = { C("dacfb6"), C("e5dbc6") },
  bottom = { C("cfc3a8"), C("e1d7c2"), C("ece4d3") },
})

-- BA23 reflet de la fenetre sur le mur est (parallelogramme clair), pas sur le sol
do
  local map = {}
  for y = 52, 134 do
    for x = W - 31, W - 1 do
      local i = y * W + x
      local dd = W - 1 - x
      if R.reg[i] == "right" and dd > 3 and dd < 28 then
        local band = y - 52 - (31 - dd) * 0.8
        if band >= 0 and band < 46 then
          local cc = R.sol[i]
          if cc then
            if not map[cc] then map[cc] = I.lighten(px, cc, 1.05) end
            R.sol[i] = map[cc]
          end
        end
      end
    end
  end
end

-- ------------------------------------------------------------------ BA01 sol : grandes dalles de marbre 64x64, joints de laiton
local function marble(x, y)
  local u, v = (x - 32) % 64, (y - 32) % 64
  if u == 0 or v == 0 then return JOINT end
  local slab = ((x - 32) // 64) * 7 + ((y - 32) // 64) * 13
  local cc = (hash(slab, 1, 8801) < 0.5) and MARBLE[3] or MARBLE[4]
  if u == 1 or v == 1 then cc = MARBLE[4] end
  if u == 63 or v == 63 then cc = MARBLE[2] end
  -- veines douces : une ou deux lignes ondulees en biais par dalle, gris-bleu
  -- ou miel, bordees d'un halo a peine plus sombre
  for k = 1, 2 do
    if k == 1 or hash(slab, 9, 8805) < 0.45 then
      local v0 = 8 + hash(slab, k, 8802) * 48
      local sl = (hash(slab, k + 2, 8803) - 0.5) * 1.1
      local dv = math.abs(v - (v0 + sl * u + 3.2 * math.sin(u * 0.11 + slab + k)))
      if dv < 0.55 then cc = (hash(slab, k, 8804) < 0.6) and VEIN_B or VEIN_H
      elseif dv < 1.6 and hash(x, y, 8806) < 0.45 then cc = MARBLE[2] end
    end
  end
  return cc
end
R:paintFloor(marble)

-- ================================================================== MUR NORD
R.cur = "wall_decor"
-- BA02 zellige turquoise sombre derriere baignoire, vasques et douche :
-- carreaux irreguliers de 8x8, emailles (reflets), pas de grille parfaite
local function zellige(x0, x1, y0, y1)
  for y = y0, y1 do
    for x = x0, x1 do
      local row = (y - y0) // 8
      local off = (row % 2) * 3
      local u, v = (x - x0 + off) % 8, (y - y0) % 8
      local tile = (x - x0 + off) // 8 * 17 + row * 31
      local cc
      if u == 7 or v == 7 then cc = ZJ
      else
        local r = hash(tile, row, 8811)
        cc = (r < 0.22) and ZEL[2] or ((r < 0.78) and ZEL[3] or ZEL[4])
        if u == 0 and v <= 2 then cc = ZEL[5] end            -- reflet d'email en haut a gauche
        if v == 6 or u == 6 then cc = (r < 0.5) and ZEL[1] or ZEL[2] end
        if hash(x, y, 8812) < 0.04 then cc = ZEL[2] end
      end
      d.p(x, y, cc)
    end
  end
end
zellige(32, 127, 4, 27)
zellige(160, 255, 22, 27)
zellige(288, 351, 4, 27)
d.h(32, 127, 3, BRASS[2]); d.h(288, 351, 3, BRASS[2]); d.h(160, 255, 21, BRASS[2])
for _, z in ipairs({ { 32, 127 }, { 288, 351 } }) do d.h(z[1], z[2], 2, LINE) end

-- BA05 fenetre depolie au-dessus de la baignoire : croisillons blancs, silhouette
-- floue d'un arbre fruitier, store roule en haut ; tache de soleil au sol
I.windowTop(R, 52, 106, 5, 16, {
  line = LINE, frame = { C("cfc8b8"), C("f3efe4"), C("fdfbf5") }, panes = 3,
  view = function(o, x0, y0, x1, y1)
    for y = y0, y1 do for x = x0, x1 do
      local t = (y - y0) / math.max(1, y1 - y0)
      local cc = (t < 0.4) and C("eef0e6") or C("e4ebe2")
      -- arbre flou derriere le verre : grandes taches vert-gris, quelques pommes pales
      local blob = ((x - (x0 + 38)) / 14) ^ 2 + ((y - (y0 + 9)) / 7) ^ 2
      if blob < 1 then cc = (blob < 0.45) and C("c3d2bd") or C("cfdcc9") end
      if blob < 1 and hash(x // 2, y // 2, 8821) < 0.06 then cc = C("e6c4b8") end
      if hash(x, y, 8822) < 0.05 then cc = C("f6f7f1") end
      o.p(x, y, cc)
    end end
  end,
  sill = { MARBLE[1], MARBLE[3], MARBLE[4] },
  sun = { len = 108, slope = 0.62 },
})
-- store roule (lin) en haut du cadre
d.r(51, 2, 107, 4, C("d9cdb0")); d.h(51, 107, 2, C("ece3cc")); d.h(51, 107, 4, C("b9ab8c"))
d.p(79, 5, C("b9ab8c")); d.p(79, 6, P.mustard[2])
-- BA25 mini-bougies sur le rebord (3 pastilles ambrees)
for _, bx in ipairs({ 62, 78, 94 }) do
  d.r(bx, 15, bx + 2, 17, C("f5ecd2")); d.p(bx + 1, 14, C("f6b445")); d.p(bx + 1, 13, C("fde49a"))
end

-- BA08 deux miroirs ronds a cadre de laiton fin, halo LED chaud ; dans la buee
-- du second, un trait de doigt en courbe sinusoidale (ChatChoux)
for k, mx in ipairs({ 184, 232 }) do
  local my = 11
  d.e(mx, my, 12, 10, C("fbf0d4"))                 -- halo chaud sur le mur
  d.e(mx, my, 10.5, 9.5, LINE)
  d.e(mx, my, 9.5, 8.5, BRASS[3])
  d.e(mx, my, 8.5, 7.5, (k == 1) and C("c9d8dc") or C("dfe8ea"))
  if k == 1 then
    for j = 0, 4 do d.p(mx - 4 + j, my - 3 + j, C("eef5f5")); d.p(mx - 1 + j, my - 4 + j, C("eef5f5")) end
    d.e(mx + 3, my + 3, 3, 2, C("b6c8cc"))
  else
    for x = mx - 6, mx + 6 do d.p(x, my + math.floor(2.4 * math.sin((x - mx) * 0.6) + 0.5), C("b9ccd2")) end
  end
  d.p(mx - 6, my - 4, P.white)
  R:shade(R.wallShadow, mx + 11, my - 5, mx + 12, my + 7)
end
-- BA09 appliques (abat-jour creme) ; BA19 fougere suspendue en macrame (case (4, 1))
for _, ax in ipairs({ 152, 270 }) do
  d.r(ax - 1, 15, ax + 1, 18, BRASS[1])
  d.r(ax - 4, 8, ax + 4, 14, LINE); d.r(ax - 3, 9, ax + 3, 13, C("f4ead0")); d.h(ax - 3, ax + 3, 9, C("fbf5e4")); d.v(ax + 3, 10, 13, C("e0d2b0"))
  d.p(ax, 14, C("fde49a"))
end
I.hangingPlant(R, 138, 1, { line = LINE, cord = C("e2d4b4"), pot = { C("b8a88a"), C("d6c8a8"), C("ece2c8") }, potW = 4,
  leaf = { P.green[2], P.green[3], P.green[4] }, trail = 16, bottom = 31, cordLen = 7 })

-- ================================================================== BA14 seche-serviettes et BA15 patere (mur ouest)
do
  -- echelle de laiton, serviette rouge pomme et serviette creme
  for _, sx in ipairs({ 7, 24 }) do d.v(sx, 94, 158, LINE); d.v(sx - 1, 95, 157, BRASS[2]); d.v(sx - 2, 95, 157, BRASS[3]) end
  for y = 98, 154, 8 do d.h(6, 24, y, BRASS[2]); d.h(6, 24, y + 1, BRASS[1]) end
  obj(8, 102, 22, 126, function(o)
    o.r(8, 102, 22, 126, P.apple[3]); o.v(8, 102, 126, P.apple[4]); o.v(22, 104, 126, P.apple[1])
    o.h(8, 22, 102, P.apple[4]); for y = 106, 124, 4 do o.h(9, 21, y, P.apple[2]) end
    o.h(9, 21, 122, P.cream[4]); o.h(9, 21, 123, P.cream[3])
  end)
  obj(9, 132, 21, 150, function(o)
    o.r(9, 132, 21, 150, P.cream[3]); o.v(9, 132, 150, P.cream[4]); o.v(21, 134, 150, P.cream[1])
    for y = 135, 148, 3 do o.h(10, 20, y, P.cream[2]) end
  end)
  R:shade(R.wallShadow, 23, 103, 25, 151)
  -- patere double et grand peignoir blanc a ceinture rouge pomme
  d.r(10, 172, 20, 174, LINE); d.r(11, 172, 19, 173, BRASS[3]); d.p(12, 175, BRASS[2]); d.p(18, 175, BRASS[2])
  obj(6, 176, 24, 218, function(o)
    -- epaules, manches tombantes, corps en lisiere eponge
    o.r(9, 177, 21, 216, P.cream[4]); o.r(6, 182, 9, 206, P.cream[3]); o.r(21, 182, 24, 206, P.cream[2])
    o.l(15, 177, 12, 190, P.cream[2]); o.l(15, 177, 18, 190, P.cream[2])
    for y = 194, 214, 3 do o.h(10, 20, y, P.cream[3]) end
    o.h(8, 22, 196, P.apple[3]); o.h(8, 22, 197, P.apple[2]); o.v(13, 197, 206, P.apple[3]); o.v(16, 197, 204, P.apple[2])
    o.v(9, 177, 216, P.white)
  end)
  R:shade(R.wallShadow, 25, 180, 26, 218)
end

-- ================================================================== BA16 etageres murales (mur est)
do
  for _, sy in ipairs({ 100, 140, 180 }) do d.h(357, 379, sy, LINE); d.h(358, 379, sy - 1, OAK[3]); d.h(358, 379, sy - 2, OAK[4]) end
  -- serviettes roulees dans un panier, bocaux de sels de bain, galet, plante retombante
  obj(360, 84, 377, 97, function(o)
    o.r(360, 90, 377, 97, C("b88c56")); for x = 361, 376, 3 do o.v(x, 90, 97, C("9a7040")) end
    for k = 0, 2 do local cx = 364 + k * 5; o.e(cx, 87, 2.5, 2.5, (k == 1) and ZEL[4] or P.cream[4]); o.p(cx, 87, (k == 1) and ZEL[2] or P.cream[2]) end
  end)
  for k, col in ipairs({ C("b9d8e4"), C("e8c0c8"), C("f2e2b0") }) do
    obj(358 + (k - 1) * 7, 126, 363 + (k - 1) * 7, 138, function(o)
      o.r(358 + (k - 1) * 7, 129, 363 + (k - 1) * 7, 138, P.glass[2]); o.r(359 + (k - 1) * 7, 132, 362 + (k - 1) * 7, 138, col)
      o.r(358 + (k - 1) * 7, 126, 363 + (k - 1) * 7, 128, OAK[2])
    end)
  end
  obj(360, 172, 368, 178, function(o) o.e(364, 175, 4, 3, C("9aa0a4")); o.h(361, 365, 173, C("c4c8ca")) end)
  -- plante retombante sur la derniere etagere
  obj(368, 164, 378, 178, function(o)
    o.r(369, 172, 377, 178, C("d6c8a8")); o.h(369, 377, 172, C("ece2c8"))
    for k = 0, 8 do o.p(369 + k, 170 - (k % 3), P.green[3]) end
    for j = 0, 12 do o.p(370 + (j % 2), 178 + j, P.green[2]); if j % 3 == 1 then o.p(372, 178 + j, P.green[4]) end end
  end, false)
  R:shade(R.wallShadow, 356, 101, 356, 182)
end

-- ================================================================== A PLAT : tapis, pese-personne, tabouret
R.cur = "flat"
-- BA24 tabouret de bain en bois, vu de dessus, rentre sous la baignoire (dessine avant elle)
do
  d.e(107, 66, 8, 7, LINE); d.e(107, 66, 7, 6, OAK[3]); d.e(106, 65, 5, 4, OAK[4])
  for x = 101, 113, 3 do d.v(x, 61, 71, OAK[2]) end
end
-- BA12 tapis de bain coton creme a rayures turquoise, franges
I.rug(R, 38, 70, 94, 90, {
  base = P.cream[4], border = { P.cream[1], P.cream[3] }, fringe = P.cream[2], fringeSide = "x",
  motif = function(x, y, u, v, w, h)
    if v % 6 == 3 then return ZEL[3] end
    if v % 6 == 4 then return ZEL[4] end
    if (u + v) % 7 == 0 then return P.cream[3] end
    return nil
  end,
})
-- BA13 tapis eponge turquoise devant la douche
I.rug(R, 290, 102, 346, 120, {
  base = ZEL[3], border = { ZEL[1], ZEL[2] },
  motif = function(x, y, u, v) if (x + y) % 3 == 0 then return ZEL[4] elseif (x * 7 + y * 3) % 11 == 0 then return ZEL[2] end end,
})
-- BA17 pese-personne de verre, un galet pose dessus (« je ne bouge pas »)
obj(40, 204, 54, 218, function(o)
  o.r(40, 204, 54, 218, C("c4dcdc")); o.r(41, 205, 53, 217, C("dceaea")); o.h(41, 53, 205, P.white); o.v(41, 205, 217, P.white)
  o.r(45, 207, 49, 209, C("7a8a8c")); o.p(46, 208, C("e8f2f2")); o.p(48, 208, C("e8f2f2"))
  o.e(47, 213, 3, 2, C("8e9296")); o.h(45, 48, 212, C("b4b8ba"))
end)

-- ================================================================== BAIGNOIRE (1..3, 1)
R.cur = "tub"
do
  obj(32, 18, 127, 64, function(o)
    -- robinet mural de laiton au-dessus
    o.r(82, 19, 88, 22, BRASS[2]); o.h(82, 88, 19, BRASS[4]); o.r(84, 23, 86, 27, BRASS[2]); o.p(84, 23, BRASS[3])
    o.r(78, 20, 80, 22, BRASS[3]); o.r(90, 20, 92, 22, BRASS[3])
    -- corps de la baignoire : rebord blanc brillant, cuve, tablier de zellige
    o.r(33, 28, 126, 55, PORC[3])
    o.h(33, 126, 28, PORC[4]); o.v(33, 28, 55, PORC[4]); o.v(126, 29, 55, PORC[2]); o.h(34, 126, 55, PORC[2])
    o.r(38, 32, 121, 51, PORC[1])
    o.r(39, 33, 120, 50, WATER[2])
    -- tablier carrele (zellige en plus petit)
    for y = 56, 64 do for x = 33, 126 do
      local u, v = (x - 33 + ((y - 56) // 4 % 2) * 2) % 5, (y - 56) % 4
      local cc = (u == 4 or v == 3) and ZJ or ((hash((x + ((y - 56) // 4 % 2) * 2) // 5, y // 4, 8831) < 0.6) and ZEL[3] or ZEL[2])
      if v == 0 and u == 0 then cc = ZEL[5] end
      o.p(x, y, cc)
    end end
    o.h(33, 126, 56, PORC[2])
    -- mousse : grosses bulles qui couvrent l'eau, eau visible sur les bords
    for k = 0, 34 do
      local bx = 42 + math.floor(hash(k, 1, 8832) * 76)
      local by = 35 + math.floor(hash(k, 2, 8833) * 14)
      local r = 2 + math.floor(hash(k, 3, 8834) * 3)
      o.e(bx, by, r, r * 0.8, FOAM[2]); o.e(bx - 1, by - 1, r - 1, (r - 1) * 0.7, FOAM[3]); o.p(bx - 1, by - 1, FOAM[4])
    end
    for k = 0, 12 do local bx = 44 + math.floor(hash(k, 4, 8835) * 70); o.p(bx, 34 + (k % 3) * 6, FOAM[1]) end
    for x = 39, 120 do if hash(x, 9, 8836) < 0.3 then o.p(x, 50, WATER[3]) end end
    -- BA04 planche-pont de chene : savon rond, eponge, bougie, fougere en pot
    o.r(44, 39, 114, 44, OAK[3]); o.h(44, 114, 39, OAK[4]); o.h(44, 114, 44, OAK[1]); for x = 52, 112, 12 do o.v(x, 40, 43, OAK[2]) end
    o.e(52, 41, 3, 2, C("f2d8c8")); o.p(51, 40, P.white)
    o.r(61, 39, 68, 43, C("f2d66a")); for x = 62, 67, 2 do o.p(x, 41, C("d8b440")) end
    o.r(79, 38, 82, 43, P.cream[4]); o.p(80, 37, C("f6b445")); o.p(80, 36, C("fde49a")); o.p(81, 38, P.cream[2])
    o.r(97, 39, 103, 43, P.cream[2]); o.h(97, 103, 39, P.cream[4])
    for j = 0, 6 do o.p(97 + j, 37 - (j % 3), P.green[3]); o.p(98 + j, 35 - ((j + 1) % 2), P.green[2]) end
    o.p(100, 33, P.green[4]); o.p(96, 36, P.green[2]); o.p(104, 36, P.green[2])
    -- Oe2 bateau en papier blanc et mini canard dans la mousse
    o.s(88, 46, { "..w...", ".ww...", "wwwwww", ".wwww." }, { w = P.white })
    o.h(89, 92, 48, C("d8dcd8"))
    o.r(106, 46, 108, 48, DUCK[2]); o.p(107, 45, DUCK[2]); o.p(108, 45, C("e07a2a")); o.p(106, 46, DUCK[3])
    -- BA18 canard en caoutchouc (grand) sur le rebord, enceinte portable
    o.e(39, 53, 3, 2, DUCK[2]); o.e(37, 50, 2, 2, DUCK[2]); o.p(36, 49, DUCK[3]); o.p(38, 50, LINE); o.r(34, 50, 35, 51, C("e07a2a")); o.h(38, 42, 55, DUCK[1])
    o.r(116, 47, 122, 54, P.anth[2]); o.h(116, 122, 47, P.anth[4]); o.v(122, 48, 54, P.anth[1])
    for y = 49, 53, 2 do o.h(117, 121, y, P.anth[3]) end
    -- BA03 bulles qui flottent au-dessus du rebord ; BA26 voile de vapeur
  end)
  -- vapeur : volutes claires sans contour, au-dessus de la mousse
  for k, v in ipairs({ { 64, 30 }, { 90, 29 }, { 108, 31 } }) do
    for j = 0, 6 do d.p(v[1] + math.floor(math.sin(j * 0.9 + k) * 1.5 + 0.5), v[2] - j, (j % 2 == 0) and C("f4f8f8") or C("e8f0f1")) end
  end
  R:castShadow(33, 28, 126, 64, 3)
end

-- ================================================================== MEUBLE A DEUX VASQUES (5..7, 1)
R.cur = "vanity"
do
  obj(160, 22, 255, 62, function(o)
    -- dosseret de marbre sur le mur
    o.r(160, 28, 255, 33, MARBLE[3]); o.h(160, 255, 28, MARBLE[4]); o.h(160, 255, 33, MARBLE[2])
    -- plan de marbre
    o.r(160, 34, 255, 43, MARBLE[3]); o.h(160, 255, 34, MARBLE[4]); o.h(160, 255, 43, MARBLE[1])
    for x = 160, 255 do if math.abs(vnoise(x, 1, 18, 8841) - 0.5) < 0.04 then o.p(x, 36 + (x % 5), VEIN_B) end end
    -- caisson de chene suspendu, deux tiroirs a poignees de laiton
    o.r(162, 44, 253, 59, OAK[3]); o.h(162, 253, 44, OAK[4]); o.v(253, 45, 59, OAK[1]); o.h(162, 253, 59, OAK[1])
    o.v(207, 45, 58, OAK[1]); o.v(208, 45, 58, OAK[4])
    for y = 46, 58, 4 do for x = 163, 252 do if hash(x // 9, y, 8842) < 0.4 then o.p(x, y, OAK[2]) end end end
    o.h(180, 190, 51, BRASS[3]); o.h(180, 190, 52, BRASS[1]); o.h(226, 236, 51, BRASS[3]); o.h(226, 236, 52, BRASS[1])
    -- deux vasques rondes en ceramique blanche
    for _, vx in ipairs({ 184, 232 }) do
      o.e(vx, 38, 10, 4.2, PORC[3]); o.e(vx, 38, 8, 3, PORC[1]); o.e(vx, 39, 6, 2, PORC[2]); o.p(vx, 39, C("8a9496"))
      o.h(vx - 9, vx - 4, 36, PORC[4])
      -- robinet haut de laiton
      o.v(vx, 27, 33, BRASS[2]); o.v(vx - 1, 27, 33, BRASS[3]); o.h(vx, vx + 4, 27, BRASS[2]); o.p(vx + 4, 28, BRASS[1])
      o.r(vx - 3, 31, vx - 2, 33, BRASS[3])
    end
    -- BA07 gobelet (deux brosses a dents), distributeur de savon, vase de fleurs
    o.r(198, 30, 202, 37, P.cream[3]); o.v(198, 30, 37, P.cream[4]); o.v(199, 26, 30, ZEL[4]); o.v(201, 25, 30, P.apple[3])
    o.p(199, 25, P.white); o.p(201, 24, P.white)
    o.r(206, 30, 209, 37, C("d8c8a4")); o.v(207, 26, 29, BRASS[2]); o.h(207, 210, 26, BRASS[2]); o.p(206, 31, C("ecdfc0"))
    o.r(213, 32, 217, 37, P.glass[2]); o.p(213, 33, P.white)
    for _, f in ipairs({ { 213, 27, P.apple[3] }, { 216, 26, P.mustard[3] }, { 218, 28, C("f4f0e8") }, { 214, 29, C("9a7ad0") } }) do
      o.p(f[1], f[2], f[3]); o.p(f[1], f[2] + 1, P.green[3])
    end
    o.v(215, 28, 31, P.green[2])
    -- panier de serviettes roulees (a gauche) et plante grasse (a droite)
    o.r(162, 30, 172, 37, C("b88c56")); for x = 163, 171, 2 do o.v(x, 33, 37, C("9a7040")) end
    o.e(165, 30, 2.4, 2.2, P.cream[4]); o.e(170, 30, 2.4, 2.2, ZEL[4]); o.p(165, 30, P.cream[2]); o.p(170, 30, ZEL[2])
    o.r(245, 32, 252, 37, C("c47a50")); o.h(245, 252, 32, C("e3a266"))
    for _, l in ipairs({ { 246, 29 }, { 248, 28 }, { 250, 29 }, { 249, 30 }, { 247, 30 }, { 251, 30 } }) do o.p(l[1], l[2], C("7aa86a")) end
    o.p(248, 27, C("9ac88a"))
  end)
  -- ombre douce sous le meuble suspendu
  R:shade(R.shadow2, 164, 60, 254, 62); R:shade(R.shadow, 166, 63, 255, 64); R:shade(R.shadow2, 256, 46, 258, 62)
end

-- ================================================================== DOUCHE A L'ITALIENNE (9..10, 1..2)
R.cur = "shower"
do
  obj(288, 0, 351, 95, function(o)
    -- niche carrelee avec trois flacons (rouge pomme, turquoise sombre, creme)
    o.r(324, 9, 346, 24, ZEL[1]); o.r(325, 10, 345, 23, C("efe6d2")); o.h(325, 345, 23, MARBLE[2])
    for k, col in ipairs({ P.apple[3], ZEL[3], P.cream[3] }) do
      local bx = 327 + (k - 1) * 6
      o.r(bx, 15, bx + 3, 22, col); o.v(bx, 15, 22, (k == 3) and P.cream[4] or P.white); o.r(bx + 1, 13, bx + 2, 14, P.anth[3])
    end
    -- pomme de pluie ronde de laiton au plafond du mur, et son bras
    o.v(304, 1, 4, BRASS[1]); o.e(304, 8, 7, 3, BRASS[2]); o.e(304, 7, 6, 2, BRASS[3]); o.h(299, 309, 10, BRASS[1])
    for x = 300, 308, 2 do o.p(x, 11, C("8aa8b4")) end
    -- douchette murale et son flexible
    o.r(294, 13, 296, 22, BRASS[2]); o.p(294, 13, BRASS[4]); o.l(295, 23, 292, 30, C("c8cccc")); o.l(292, 30, 297, 31, C("c8cccc"))
    -- sol de la douche : mosaique de galets ronds, etoile de mer (Oe3) au fond
    o.r(289, 32, 351, 89, C("cbbfa6"))
    for y = 33, 88 do for x = 290, 350 do
      local gx, gy = (x - 290) // 5, (y - 33) // 4
      local cx = gx * 5 + 292 + (gy % 2) * 2 + math.floor(hash(gx, gy, 8853) * 2)
      local cy = gy * 4 + 35 + math.floor(hash(gx, gy, 8854) * 2) - 1
      local dx, dy = x - cx, y - cy
      local rr = 2.6 + hash(gx, gy, 8855) * 2.2
      if dx * dx * 0.6 + dy * dy < rr then
        local r = hash(cx, cy, 8851)
        local cc = (r < 0.45) and C("e9e1cf") or ((r < 0.75) and C("ddd4bf") or ((r < 0.9) and C("c3d0ca") or C("a6c2bc")))
        if dx < 0 and dy < 0 then cc = C("f4efe2") end
        o.p(x, y, cc)
      end
    end end
    -- etoile de mer a cinq branches, en galets plus chauds (pas de carre)
    local sx, sy = 330, 62
    for a = 0, 4 do
      local t = -math.pi / 2 + a * 2 * math.pi / 5
      for rr = 0, 11 do
        local wdt = 2.6 - rr * 0.2
        local qx, qy = sx + math.cos(t) * rr, sy + math.sin(t) * rr
        o.e(qx, qy, wdt * 0.6, wdt * 0.6, (rr < 3) and C("e8a070") or C("f0b585"))
      end
    end
    o.e(sx, sy, 2.5, 2.5, C("d9895a")); o.p(sx - 1, sy - 1, C("f8d0a8"))
    -- caillebotis de bois (lattes) dans le coin bas gauche
    o.r(292, 70, 316, 87, OAK[2]); for x = 292, 316, 4 do o.v(x, 70, 87, OAK[1]) end; o.h(292, 316, 70, OAK[4])
    for x = 294, 316, 4 do o.v(x, 71, 86, OAK[3]) end
    -- BA11 caniveau lineaire inox
    o.h(290, 350, 89, C("eef1f0")); o.h(290, 350, 90, C("aab4b6"))
    -- BA10 paroi de verre a cadre brun-prune : panneau ouest (fixe) et panneau sud (a moitie)
    o.r(288, 30, 290, 95, FRAME[2]); o.v(288, 30, 95, FRAME[1]); o.v(290, 30, 95, FRAME[3])
    o.r(288, 91, 330, 95, FRAME[2]); o.h(288, 330, 91, FRAME[3]); o.h(288, 330, 95, FRAME[1])
    o.r(291, 92, 329, 94, GLASS[2]); for x = 296, 326, 9 do o.p(x, 92, GLASS[3]); o.p(x + 1, 93, GLASS[3]) end
    o.r(331, 92, 333, 95, FRAME[2])
    -- BA22 buee et reflets sur le verre, BA10 fine vapeur (volutes claires)
    for k = 0, 10 do o.p(291 + (k % 3), 36 + k * 5, GLASS[3]) end
    for k, v in ipairs({ { 300, 52 }, { 314, 40 }, { 340, 46 } }) do
      for j = 0, 7 do o.p(v[1] + math.floor(math.sin(j * 0.8 + k) * 1.6 + 0.5), v[2] - j, (j % 2 == 0) and C("f4f8f8") or C("e6eeef")) end
    end
  end)
  R:shade(R.shadow2, 288, 96, 331, 97); R:shade(R.shadow, 292, 98, 333, 98)
end

-- ------------------------------------------------------------------ ombres, porte de sortie
R:wallShadows()
R.cur = "door_decor"
R:southDoor({
  tx = 6, line = LINE, post = OAK[3], postLt = OAK[4], postDk = OAK[1],
  dark = C("3a3028"), dark2 = C("2c241e"),
  outside = function(x, y, k)                 -- le parquet du couloir, eclaire
    if k == 0 then return C("3a3028") end
    return ((y + (x // 24)) % 5 == 0) and C("9a6a3a") or C("c08d52")
  end,
})
-- BA20 petit crochet et serviette a cote de la porte, sur la bande du mur sud
d.r(230, 266, 232, 268, BRASS[2]); d.p(231, 269, BRASS[1])
d.h(196, 219, 257, BRASS[3])

R:finish({
  sunK = 1.06, shadeK = 0.9, shade2K = 0.8,
  furniture = {
    { name = "tub", kind = Tl.Bathtub, over = 14, overWall = true },
    { name = "vanity", kind = Tl.KitchenUnit, over = 14, overWall = true },
    { name = "shower", kind = Tl.Shower, over = 14, overWall = true },
  },
  wallDecor = { "wall_decor", "door_decor" },
  flat = { "flat" },
  free = { "spawn", "from_couloirMoselle" },
  forbid = H.forbid({ ece6da = "Tile.MarbleFloor", eef5f7 = "Tile.Bathtub", ["9ed0e0"] = "Tile.Shower" }),
  zooms = {
    { "baignoire", 20, 0, 130, 110 },
    { "vasques", 150, 0, 120, 80 },
    { "douche", 270, 0, 114, 130 },
    { "ouest", 0, 80, 110, 160 },
    { "sol", 100, 120, 220, 168 },
  },
})
end)
