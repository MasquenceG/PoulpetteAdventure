-- @livrable
-- Couloir de l'etage de la maison de chatChoux et Choupisson (Est de la
-- Moselle frontaliere). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre couloir_moselle
--
-- 704x192 : 22x6 cases de 32. Une galerie : on lit leur vie de gauche a
-- droite, de l'escalier jusqu'au dernier cadre... encore vide (brief §2 :
-- C01..C20 et trois oeufs). Parquet identique au salon, murs ecru a lambris de
-- bois clair, chemin de tapis bleu petrole. Cinq portes entrouvertes au mur
-- nord (3, 7, 11, 15, 19), chacune laisse passer la lueur de sa piece (ambre,
-- turquoise clair, vert mousse, bleu-violet d'ecran, cyan pale) ; l'escalier
-- qui descend au salon (2, 5) dans le mur sud. Cases d'arrivee degagees :
-- (2, 4) et (x, 1) sous chaque porte (lumiere a plat seulement).
--
-- Grille recalculee comme CouloirMoselleInterior (MoselleInterieurs.ts),
-- comparee a grille_couloir_moselle.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts couloirMoselle > assets-src/cartes/couloir_moselle/grille_couloir_moselle.json"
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
local R = I.room(px, { id = "couloirMoselle", file = "couloir_moselle", TW = 22, TH = 6, dir = DIR })
local TW, TH, T, W = R.TW, R.TH, R.T, R.W
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
R:set(2, 5, Tl.DoorStairs)
local DOORS = { 3, 7, 11, 15, 19 }
for _, tx in ipairs(DOORS) do R:set(tx, 0, Tl.DoorRoom) end
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({
  spawn = c(2, 4), stairs = c(2, 5), from_salonMoselle = c(2, 4),
  from_chambreCouple = c(3, 1), from_chambrePoulpette = c(7, 1), from_deuxiemeChambre = c(11, 1),
  from_bureauMoselle = c(15, 1), from_salleDeBain = c(19, 1),
})

local d = I.pen(R)
local function obj(x0, y0, x1, y1, fn) return I.objAt(R, x0, y0, x1, y1, LINE, fn) end

-- ------------------------------------------------------------------ murs : ecru, lambris de bois clair, plinthes
H.walls(R, { sideLower = { C("cf9f62"), C("d9ab6e") } })
-- C18 lambris a lames verticales sous la cimaise du mur nord
for y = 19, 27 do
  for x = 0, W - 1 do
    if R.reg[y * W + x] == "top" and x > y and x < W - 1 - y then
      local u = x % 9
      local cc = C("cf9f62")
      if u == 0 then cc = C("a8783e") elseif u == 1 then cc = C("e0b67a") elseif u == 8 then cc = C("bb8a50") end
      if y == 27 then cc = C("a8783e") end
      R:S(x, y, cc)
    end
  end
end

-- ------------------------------------------------------------------ C01 sol : parquet identique au salon
local floor = H.parquet(R, { seed = 7201 })
R:paintFloor(function(x, y) return floor(x, y) end)

-- ================================================================== PORTES (C03 lueurs, C04 taches de lumiere, C05 pictogrammes)
local ROOMS = {
  [3] = { inside = { C("e8b870"), C("c08d52"), C("f6d090"), C("d4a064") }, glow = "f2c070", side = -1 },   -- couple : ambre
  [7] = { inside = { C("8fd0cc"), C("2f7a80"), C("b8ece6"), C("4a9da0") }, glow = "9fe0dc", side = 1 },    -- Poulpette : turquoise clair
  [11] = { inside = { C("b7cf98"), C("9a6f52"), C("d6ebbe"), C("ad8262") }, glow = "b8d890", side = -1 },  -- deuxieme : vert mousse
  [15] = { inside = { C("5c5c92"), C("6a4a3a"), C("a496e0"), C("7a5a48") }, glow = "9a88e0", side = 1 },   -- bureau : bleu-violet d'ecran
  [19] = { inside = { C("cfeef0"), C("ebe7df"), C("e6fafa"), C("d6e8ea") }, glow = "c8f2f4", side = -1 },  -- salle de bain : cyan pale
}
R.cur = "doors"
for _, tx in ipairs(DOORS) do
  local o = ROOMS[tx]
  local x0, x1 = I.doorTop(R, tx, {
    line = LINE, top = 9, trim = { C("cfc5ae"), C("f1ebdc"), C("faf6ec") },
    leaf = { C("a8783e"), C("c99a5e"), C("e0b67a") }, leafSide = o.side, knob = P.brass[3],
    inside = o.inside, floorRows = 6,
  })
  -- ce qu'on devine de la piece par la porte entrouverte
  local X0 = tx * T
  if tx == 3 then        -- coin du lit, drap blanc et plaid moutarde
    d.r(X0 + 15, 21, X0 + 27, 27, P.cream[4]); d.h(X0 + 15, X0 + 27, 21, P.white); d.r(X0 + 15, 26, X0 + 27, 27, P.mustard[3]); d.v(X0 + 14, 21, 27, LINE)
  elseif tx == 7 then    -- hublot rond et frise de vagues
    d.e(X0 + 13, 15, 3, 3, P.brass[3]); d.e(X0 + 13, 15, 2, 2, P.sky[2])
    for x = X0 + 5, X0 + 22 do if (x % 4) < 2 then d.p(x, 21, P.white) end end
  elseif tx == 11 then   -- branche de pommier par la fenetre
    d.r(X0 + 8, 12, X0 + 20, 19, P.sky[2]); d.h(X0 + 8, X0 + 20, 16, P.green[3]); d.p(X0 + 12, 17, P.apple[3]); d.p(X0 + 17, 15, P.apple[3])
  elseif tx == 15 then   -- ecran allume sur le bureau
    d.r(X0 + 8, 15, X0 + 18, 21, C("2a2a44")); d.r(X0 + 9, 16, X0 + 17, 20, C("b0a0f0")); d.r(X0 + 6, 23, X0 + 22, 24, C("4a3428"))
  elseif tx == 19 then   -- carrelage et miroir
    for y = 11, 24, 4 do d.h(X0 + 9, X0 + 26, y, C("b8dadc")) end
    d.r(X0 + 14, 12, X0 + 21, 19, C("e6fafa")); d.p(X0 + 15, 13, P.white)
  end
  -- tache de lumiere de la piece, a plat devant la porte, qui s'etire
  local m = R:tintMask(function(p, cc) return I.mix(p, cc, o.glow, 0.32) end)
  for y = R.FY0, R.FY0 + 20 do
    local s = (y - R.FY0) // 4
    for x = x0 - s, x1 + s do m[y * W + x] = true end
  end
end

-- ================================================================== MUR NORD : frise, appliques, interrupteurs, pictogrammes
R.cur = "wall_decor"
-- C05 pictogrammes (sans texte), au-dessus des portes
do
  -- couple : petite couronne de fleurs sechees
  local cx, cy = 112, 4
  for a = 0, 11 do
    local t = a / 12 * math.pi * 2
    d.p(cx + math.floor(math.cos(t) * 4 + 0.5), cy + math.floor(math.sin(t) * 3 + 0.5), (a % 3 == 0) and C("c46a4a") or ((a % 3 == 1) and C("8a9a6a") or C("e0b06a")))
  end
  d.p(cx, cy + 4, P.apple[3]); d.p(cx + 1, cy + 4, P.apple[3])
  -- Poulpette : planchette de bois flotte et pieuvre blanche decoupee
  d.r(232, 1, 247, 8, LINE); d.r(233, 2, 246, 7, C("b8a890")); d.h(233, 246, 2, C("d0c4ae"))
  d.s(237, 2, { ".www.", "wbwbw", "wwwww", "w.w.w", "....." }, { w = P.white, b = C("2a1c24") })
  -- bureau : clavier et ecran
  d.r(489, 1, 502, 8, LINE); d.r(490, 2, 501, 7, P.anth[3])
  d.r(492, 2, 499, 5, C("8a80d0")); d.h(491, 500, 7, P.grey[4]); d.v(495, 6, 6, P.anth[2])
  -- salle de bain : trois bulles collees
  d.e(620, 4, 2, 2, C("a8e0ea")); d.e(625, 3, 2, 2, C("c8f0f4")); d.e(623, 7, 1, 1, C("a8e0ea"))
  d.p(619, 3, P.white); d.p(624, 2, P.white)
end
-- deuxieme chambre : planchette posee bas (a hauteur de Petit-Choupisson), silhouette de herisson
d.r(386, 20, 394, 27, LINE); d.r(387, 21, 393, 26, C("b8a890"))
d.s(387, 22, { ".k.k.", "kkkkk", "kkkkd", ".k.k." }, { k = C("6a5444"), d = C("2a1c24") })

-- C06 frise de cadres de paysages, dans l'ordre du voyage (sans personne)
local WOOD = { C("6a4a2a"), C("8a6238"), C("a8804e") }
I.frame(R, 40, 5, 88, 23, { line = LINE, frame = WOOD, border = 2, paint = H.scenes.cliff })
I.frame(R, 152, 5, 214, 23, { line = LINE, frame = { C("e6e0d2"), C("f6f2ea"), C("fdfbf6") }, border = 2, paint = H.scenes.pave })
I.frame(R, 278, 5, 340, 23, { line = LINE, frame = { P.anth[1], P.anth[2], P.anth[3] }, border = 2, paint = H.scenes.dlr })
I.frame(R, 406, 5, 468, 23, { line = LINE, frame = WOOD, border = 2, paint = H.scenes.chevalement })
I.frame(R, 534, 5, 596, 23, { line = LINE, frame = { C("e6e0d2"), C("f6f2ea"), C("fdfbf6") }, border = 2, paint = H.scenes.baie })
-- Oe2 le sixieme cadre est vide (carton creme), un post-it jaune dans le coin
I.frame(R, 642, 5, 661, 23, { line = LINE, frame = { P.gold[1], P.gold[3], P.gold[4] }, border = 2, mat = C("efe6cf"),
  paint = function(o, x0, y0, x1, y1) o.r(x0, y0, x1, y1, C("f4ecd6")); o.r(x1 - 4, y1 - 4, x1, y1, C("f4e27a")); o.h(x1 - 3, x1 - 1, y1 - 2, C("b8a84a")) end })

-- C07 appliques (abat-jour creme) au montant droit des portes (sauf la derniere), halo chaud au sol
for _, tx in ipairs({ 3, 7, 11, 15 }) do
  local ax = tx * T + T + 6
  d.r(ax, 8, ax + 1, 14, P.brass[2])
  obj(ax - 3, 3, ax + 4, 9, function(o) o.r(ax - 3, 3, ax + 4, 9, C("f6e6c0")); o.h(ax - 3, ax + 4, 3, C("fff6dc")); o.v(ax + 4, 4, 9, C("e0c890")); o.h(ax - 2, ax + 3, 9, C("ffe9a8")) end)
  local m = R:tintMask(function(p, cc) return I.mix(p, cc, "f8d48a", 0.16) end)
  R:ellipseMask(m, ax, R.FY0 + 6, 16, 9)
end
-- C08 interrupteurs et prises (3x5) a gauche de chaque porte ; C13 thermostat rond
for _, tx in ipairs(DOORS) do
  local sx = tx * T - 6
  d.r(sx, 12, sx + 2, 16, P.white); d.v(sx + 2, 12, 16, C("cfc8b8")); d.p(sx + 1, 14, C("b8b0a0"))
  d.r(sx, 24, sx + 2, 26, P.white); d.p(sx + 1, 25, C("8a8478"))
end
d.e(146, 17, 3, 3, LINE); d.e(146, 17, 2, 2, P.white); d.p(146, 16, P.apple[3]); d.p(147, 17, C("b8b0a0"))
-- Oe1 trois petites empreintes de ventouses autour de la porte du couple
for _, v in ipairs({ { 92, 14 }, { 93, 22 }, { 131, 18 } }) do
  d.e(v[1], v[2], 1.6, 1.6, C("f2e2dc")); d.p(v[1], v[2], C("e8d2cc"))
end

-- C12 petite plante suspendue pres de la fenetre
I.hangingPlant(R, 666, 1, { line = LINE, cord = C("e6dcc2"), pot = { C("2a6a70"), C("3a8487"), C("5aa5a2") },
  leaf = P.green, potW = 3, cordLen = 5, trail = 18, bottom = 30, stems = { -4, -1, 2 } })

-- ================================================================== MUR EST : C11 fenetre etroite (ciel dore, rideau, rebord et pot)
do
  local y0, y1, x0, x1 = 52, 136, 677, 700
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  d.r(x0, y0, x1, y1, C("f3efe4"))
  for y = y0 + 2, y1 - 2 do
    for x = x0 + 2, x1 - 2 do
      local h = x - x0
      local cc = (h >= 15) and P.sky[3] or ((h >= 8) and P.sky[2] or P.sky[1])
      if h <= 3 then cc = C("b6c39a") end                      -- collines au loin
      if h == 4 and (y // 5) % 3 == 0 then cc = C("b6c39a") end
      d.p(x, y, cc)
    end
  end
  d.h(x0 + 1, x1 - 1, 94, C("f3efe4")); d.h(x0 + 1, x1 - 1, 95, C("cfc8b8"))
  -- rideau de lin sur la moitie haute (cote nord), embrasse moutarde
  for y = y0 - 2, y0 + 22 do for x = x0 - 1, x1 + 1 do d.p(x, y, ((y % 3) == 0) and C("cbbd9a") or C("e6dabb")) end end
  d.h(x0 - 1, x1 + 1, y0 + 18, P.mustard[3])
  -- rebord et petit pot de fleurs
  d.r(x0 - 3, y1 + 2, x1 + 2, y1 + 4, C("ece5d4")); d.h(x0 - 3, x1 + 2, y1 + 4, C("bfb5a0"))
  obj(680, y1 - 6, 690, y1 + 2, function(o) o.r(682, y1 - 1, 688, y1 + 2, P.apple[3]); o.e(685, y1 - 4, 4, 3, P.green[3]); o.p(683, y1 - 5, C("f4b8c8")); o.p(687, y1 - 4, C("f2e6a0")) end)
end

-- ================================================================== MUR OUEST : C16 dessins d'enfant, C19 porte-courrier, C17 panier d'osier
do
  -- deux dessins punaises de travers : soleil + maison ; deux pieuvres
  local function drawing(y0, fn)
    obj(5, y0, 25, y0 + 15, function(o)
      for y = y0, y0 + 15 do for x = 5, 25 do o.p(x + (y - y0) // 8, y, P.white) end end
      fn(o)
    end)
    d.p(15, y0 + 1, P.apple[3])
  end
  drawing(40, function(o)
    o.e(9, 45, 2, 2, C("f2c84a")); o.p(9, 42, C("f2c84a")); o.p(12, 45, C("f2c84a"))
    o.r(14, 47, 21, 52, C("d4463a")); o.l(13, 47, 17, 43, C("4a6aa8")); o.l(18, 43, 22, 47, C("4a6aa8")); o.r(16, 49, 17, 52, C("6a4a2a"))
    o.h(6, 24, 54, C("6fa84e"))
  end)
  drawing(62, function(o)
    o.e(11, 68, 3, 3, C("f6a0b0")); o.p(10, 67, C("2a1c24")); o.p(12, 67, C("2a1c24")); o.h(8, 14, 72, C("f6a0b0"))
    o.e(19, 69, 2, 2, C("f4ecd8")); o.p(18, 69, C("2a1c24")); o.p(20, 69, C("2a1c24")); o.h(17, 21, 72, C("c8a0d8"))
    o.h(7, 23, 75, C("5ab0e0"))
  end)
  -- porte-courrier mural : trois enveloppes et une carte postale de la baie
  obj(6, 86, 26, 106, function(o)
    o.r(6, 92, 26, 106, C("a87445")); o.h(6, 26, 92, C("c8955c"))
    o.r(8, 86, 15, 97, P.cream[4]); o.l(8, 86, 11, 90, C("cfc8b8")); o.l(15, 86, 12, 90, C("cfc8b8"))
    o.r(13, 88, 20, 98, C("f2e2c0")); o.p(19, 89, P.apple[3])
    o.r(18, 87, 25, 97, C("3d8fc4")); o.r(18, 87, 25, 91, C("f2d79a")); o.p(20, 92, C("8aa070"))
    for x = 8, 24, 4 do o.v(x, 99, 104, C("8a5a2a")) end
  end)
  -- panier d'osier avec un plaid roule (peint dans la bande du mur)
  obj(5, 116, 27, 148, function(o)
    o.r(5, 120, 22, 148, C("b8884e"))
    for y = 120, 148, 3 do o.h(5, 22, y, C("9a6a36")) end
    for x = 7, 21, 4 do o.v(x, 121, 147, C("d0a066")) end
    o.e(20, 132, 6, 11, P.teal[2]); o.e(19, 130, 4, 8, P.teal[3]); o.e(20, 132, 2, 4, P.teal[1])
    for y = 123, 141, 4 do o.p(25, y, P.cream[3]) end
  end)
end

-- ================================================================== A PLAT : chemin de tapis, pantoufles, usure, lueur violette
R.cur = "flat"
-- C02 chemin de tapis long, bleu petrole et creme, franges aux deux bouts
I.rug(R, 112, 72, 600, 118, {
  base = C("2a5c6a"), border = { C("1c4250"), C("e9dfc4") }, fringe = C("e9dfc4"), fringeSide = "x",
  motif = function(x, y, u, v, w, h)
    if v <= 4 or v >= h - 4 then return (v == 3 or v == h - 3) and C("e9dfc4") or C("22505e") end
    local a = (u - 6) % 28
    if math.abs(a - 14) + math.abs(v - h // 2) == 8 then return C("e9dfc4") end
    if a == 14 and v == h // 2 then return P.apple[3] end
    if (u // 2 + v) % 14 == 0 then return C("336a78") end
    return nil
  end,
})
-- C14 pantoufles alignees au sommet de l'escalier : deux grandes, une petite paire
do
  local function slipper(x, y, col, n)
    obj(x, y, x + n, y + 4, function(o) o.r(x, y + 1, x + n, y + 4, col[3]); o.r(x + n - 3, y, x + n, y + 4, col[2]); o.h(x, x + n - 4, y + 1, col[4] or col[3]) end)
  end
  slipper(38, 140, P.apple, 8); slipper(38, 147, P.apple, 8)
  slipper(50, 139, { P.cream[1], P.cream[2], P.cream[3], P.cream[4] }, 8); slipper(50, 146, { P.cream[1], P.cream[2], P.cream[3], P.cream[4] }, 8)
  slipper(41, 154, P.teal, 5); slipper(49, 154, P.teal, 5)
end
-- C15 usure du plancher devant la porte du bureau : lames plus claires et rayees
do
  local m = R:tintMask(function(p, cc) return I.lighten(p, cc, 1.05) end)
  for y = R.FY0 + 2, R.FY0 + 36 do
    local s = math.floor(2 * math.sin(y * 0.4))
    for x = 485 + s, 507 - s do m[y * W + x] = true end
  end
  for k = 0, 3 do d.h(488 + (k * 5) % 14, 492 + (k * 5) % 14, 40 + k * 7, C("dcae72")) end
end

-- ================================================================== ESCALIER QUI DESCEND (2, 5), C10 halo chaud du salon
R.cur = "stairs"
I.stairsDown(R, 2, {
  line = LINE, inset = 3,
  steps = { C("7a5a38"), C("b89060"), C("cfa874"), C("e2c08a") },
  dark = C("5a4630"), wall = { C("8a7a5a"), C("a8987a") }, rail = { C("2a2a2e"), C("a8783e") },
})
do
  local m = R:tintMask(function(p, cc) return I.mix(p, cc, "f7c46e", 0.2) end)
  R:ellipseMask(m, 80, R.FY1 - 4, 22, 18)
end

-- Oe3 fine ligne violette sous la porte du bureau (LED de la tour de Choupisson)
do
  local m = R:tintMask(function(p, cc) return I.mix(p, cc, "9a6ad8", 0.45) end)
  for x = 484, 507 do for y = R.FY0, R.FY0 + 3 do m[y * W + x] = true end end
end

-- ------------------------------------------------------------------ ombres
R:wallShadows()

R:finish({
  sunK = 1.08,
  portals = { [Tl.DoorStairs] = true, [Tl.DoorRoom] = true },
  wallDecor = { "wall_decor", "doors", "stairs" },
  flat = { "flat" },
  free = { "spawn", "from_salonMoselle", "from_chambreCouple", "from_chambrePoulpette", "from_deuxiemeChambre", "from_bureauMoselle", "from_salleDeBain" },
  forbid = H.forbid(),
  zooms = {
    { "ouest", 0, 0, 260, 192 },
    { "milieu", 240, 0, 260, 192 },
    { "est", 444, 0, 260, 192 },
  },
})
end)
