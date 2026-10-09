-- Generateur des sprites de la carte du monde (PoulpetteAdventure) :
--   map_marker_guilis.pxs, map_marker_dodo.pxs, map_marker_normandie.pxs,
--   map_marker_luxembourg.pxs, map_marker_dlr.pxs, map_marker_audun.pxs,
--   map_marker_soller.pxs (32x32, 3 frames : normal / selectionne /
--   verrouille) et map_poulpette.pxs (24x24, 4 frames de respiration).
--
--   .\ase.ps1 lua assets-src\ui\carte_monde\marqueurs.lua --out assets-src\ui\carte_monde
--   puis .\assets-src\build.ps1 -Filtre carte_monde
--
-- ⚠️ Pas de marqueur @livrable : relancer ce script ECRASE les retouches
-- faites a la main dans les .pxs. Une fois un .pxs retouche, on ne le
-- relance plus (ou on retire son sprite de la liste SORTIES ci-dessous).
--
-- Marqueurs PAR DESTINATION (choix de l'utilisateur, 28/09/2026) : un
-- medaillon creme commun (fond #f7eecb, contour brun-prune, tranche en vue
-- 3/4), et une vignette propre a chaque lieu : la maison au toit rouge des
-- Guilis, un plant de cassonade du Dodo, une tete de Vache pour la
-- Normandie, les toits d'ardoise et le clocher de Luxembourg-Ville.
-- Frame 1 : liseré dore #efc321 et medaillon remonte d'1 px. Frame 2 :
-- medaillon dans les gris du Chat et petit cadenas a la place de la vignette.
-- Ancre = centre du cadre (16,16) ; bas du medaillon ligne 29.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local PALETTE = [[
include ../../palette.pxs

# Palette locale (redefinit, pour ces fichiers seulement, des lettres qui ne
# servent pas ici, voir METIER.md « Palette partagee pleine »)
palette
1 #82d3ee    # (reserve)
6 #88cb5d    # herbe : lumiere
7 #6cb64a    # herbe
8 #4a8a33    # herbe : liseré, tiges
9 #2c6532    # feuillage sombre
A #e46a5c    # toit rouge : lumiere
a #c9443a    # toit rouge
j #9a2f2c    # toit rouge : avant-toit
B #5e3b22    # porte
b #8a5a34    # porte : lumiere
Q #6a8fd8    # vitres
n #f28cb1    # cassonade : rose
N #d9689a    # cassonade : ombre
F #f9c3d6    # cassonade : lumiere
m #306e36    # mousse
l #387a3b    # mousse : lumiere
Z #6d7fa0    # ardoise : lumiere
x #4a5a78    # ardoise
X #37425a    # ardoise : ombre
I #f4e6c3    # facade
o #d9c49a    # facade : ombre
]]

-- ------------------------------------------------------------------ outils
local function cv32(w, h) return px.canvas(w or 32, h or 32) end
local function stamp(cv, x0, y0, rows)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local c = row:sub(i, i)
      if c ~= "." then cv:set(x0 + i - 1, y0 + j - 1, c) end
    end
  end
end
local function checkRows(name, rows)
  for j, r in ipairs(rows) do
    if #r ~= #rows[1] then error(string.format("%s : ligne %d de longueur %d (attendu %d)", name, j, #r, #rows[1]), 0) end
  end
end
-- pose dans cv les pixels non vides de src decales de (dx, dy)
local function over(cv, src, dx, dy)
  for key, v in pairs(src.p) do
    cv:set(key % src.w + (dx or 0), key // src.w + (dy or 0), v)
  end
end
-- contour 4-voisinage autour de tout ce qui est pose
local function outline(cv, ch)
  local add = {}
  for y = 0, cv.h - 1 do
    for x = 0, cv.w - 1 do
      if not cv:get(x, y) and (cv:get(x + 1, y) or cv:get(x - 1, y) or cv:get(x, y + 1) or cv:get(x, y - 1)) then
        add[#add + 1] = { x, y }
      end
    end
  end
  for _, p in ipairs(add) do cv:set(p[1], p[2], ch) end
end
-- disque / ellipse ombre (lumiere en haut a gauche), ramp = 4 caracteres sombre -> clair
local function ellipse(cv, cx, cy, rx, ry, ramp, th)
  for y = math.floor(cy - ry - 1), math.ceil(cy + ry + 1) do
    for x = math.floor(cx - rx - 1), math.ceil(cx + rx + 1) do
      local nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      local r2 = nx * nx + ny * ny
      if r2 <= 1 then
        local I = px.shade(nx, ny, math.sqrt(math.max(0, 1 - r2)), px.LIGHT)
        cv:set(x, y, px.ramp(I, ramp, th))
      end
    end
  end
end

-- ------------------------------------------------------------------ medaillon
-- 11,4 et pas 11,5 : un rayon demi-entier laisse un pixel isole au milieu
-- de chaque cote, et son contour fait une pointe
local FACE_CY, FACE_R = 15.5, 11.4
local function inFace(x, y, lift)
  local dx, dy = x + 0.5 - 16, y + 0.5 - (FACE_CY - lift)
  return dx * dx + dy * dy <= FACE_R * FACE_R
end
-- tons : face, bord eclaire, bord a l'ombre, tranche
local CREAM = { face = "C", lit = "L", dark = "s", side = "S" }
local GREY = { face = "H", lit = "h", dark = "g", side = "G" }
local function medallion(tones, lift, gold)
  local cv = cv32()
  for y = 0, 31 do
    for x = 0, 31 do
      if inFace(x, y, lift) then
        local dx, dy = x + 0.5 - 16, y + 0.5 - (FACE_CY - lift)
        local d = math.sqrt(dx * dx + dy * dy)
        local c = tones.face
        if d > FACE_R - 1.6 then
          local lightDot = -(dx * 0.55 + dy * 0.83) / d
          if lightDot > 0.25 then c = tones.lit elseif lightDot < -0.25 then c = tones.dark end
        end
        cv:set(x, y, c)
      elseif inFace(x, y - 2, lift) then
        cv:set(x, y, tones.side)   -- tranche (epaisseur du jeton, vue 3/4)
      end
    end
  end
  outline(cv, "O")
  if gold then outline(cv, "y") end
  return cv
end

-- ------------------------------------------------------------------ vignettes
-- Chaque vignette est dessinee dans une toile 32x32 a sa place (medaillon
-- normal) ; la frame selectionnee la remonte d'1 px avec le medaillon.

-- Guilis : la maison au toit rouge, sur sa motte d'herbe
local HOUSE = {
  ".........OOOO...",
  "....OOOOOOhgO...",
  "...OAAAAAAhgaO..",
  "..OAAAAAAaaaaaO.",
  ".OAAAAAAaaaaaaaO",
  ".OjjjjjjjjjjjjjO",
  "..OuuuuuuuuuusO.",
  "..OuWQuBBuWQusO.",
  "..OuQQuBbuQQusO.",
  "..OuuuuBbuuuusO.",
  "..OOOOOOOOOOOOO.",
}
checkRows("HOUSE", HOUSE)
local function pictoGuilis()
  local cv = cv32()
  local g = cv32()
  ellipse(g, 16, 20.5, 8.5, 3.2, { "8", "7", "7", "6" })
  outline(g, "O")
  over(cv, g)
  stamp(cv, 8, 8, HOUSE)
  return cv
end

-- Dodo : un plant de cassonade (trois bulbes roses, deux feuilles) sur sa
-- motte de mousse
local function pictoDodo()
  local cv = cv32()
  local g = cv32()
  ellipse(g, 16, 21, 8, 3.2, { "9", "m", "m", "l" })
  outline(g, "O")
  over(cv, g)
  local p = cv32()
  -- tiges
  for _, s in ipairs({ { 16, 20, 12, 13 }, { 16, 20, 20, 11 }, { 16, 20, 16, 15 } }) do
    local n = 12
    for k = 0, n do
      local t = k / n
      p:set(math.floor(s[1] + (s[3] - s[1]) * t + 0.5), math.floor(s[2] + (s[4] - s[2]) * t + 0.5), "8")
    end
  end
  -- feuilles : deux ellipses inclinees vers le haut, nervure sombre
  local leaf = cv32()
  local function leafAt(cx, cy, rx, ry, ang)
    local ca, sa = math.cos(math.rad(ang)), math.sin(math.rad(ang))
    for y = math.floor(cy - rx - 1), math.ceil(cy + rx + 1) do
      for x = math.floor(cx - rx - 1), math.ceil(cx + rx + 1) do
        local vx, vy = x + 0.5 - cx, y + 0.5 - cy
        local u, v = (vx * ca + vy * sa) / rx, (-vx * sa + vy * ca) / ry
        local r2 = u * u + v * v
        if r2 <= 1 then
          local nx, ny = u * ca - v * sa, u * sa + v * ca
          local I = px.shade(nx, ny, math.sqrt(math.max(0, 1 - r2)), px.LIGHT)
          local c = px.ramp(I, { "9", "8", "7", "6" })
          if math.abs(v) < 0.28 and math.abs(u) < 0.75 then c = "8" end
          leaf:set(x, y, c)
        end
      end
    end
  end
  leafAt(11.2, 17.6, 4.6, 1.9, 25)
  leafAt(20.8, 17.2, 4.6, 1.9, -25)
  over(p, leaf)
  -- bulbes
  local b = cv32()
  ellipse(b, 12, 12, 2.7, 2.7, { "N", "n", "n", "F" })
  ellipse(b, 20.3, 10.3, 2.7, 2.7, { "N", "n", "n", "F" })
  ellipse(b, 16.2, 14.6, 2.9, 2.9, { "N", "n", "n", "F" })
  over(p, b)
  p:set(11, 11, "W"); p:set(19, 9, "W"); p:set(15, 13, "W")
  outline(p, "O")
  over(cv, p)
  return cv
end

-- Normandie : une tete de Vache (blanche a taches noires, museau rose)
local function pictoNormandie()
  local cv = cv32()
  local p = cv32()
  -- oreilles
  ellipse(p, 9.3, 12.2, 3.0, 1.7, { "T", "u", "t", "t" })
  ellipse(p, 22.7, 12.2, 3.0, 1.7, { "T", "u", "t", "t" })
  p:set(8, 12, "e"); p:set(9, 12, "e"); p:set(22, 12, "e"); p:set(23, 12, "e")
  -- cornes
  for _, q in ipairs({ { 12, 8 }, { 11, 7 }, { 12, 7 }, { 19, 8 }, { 20, 7 }, { 19, 7 } }) do p:set(q[1], q[2], "o") end
  p:set(11, 7, "I"); p:set(19, 7, "I")
  -- tete
  ellipse(p, 16, 14.8, 5.6, 6.3, { "T", "u", "t", "t" }, { 0.10, 0.35, 0.80 })
  -- tache noire sur le front, cote droit
  for y = 8, 13 do
    for x = 16, 22 do
      local nx, ny = (x + 0.5 - 19.2) / 3.0, (y + 0.5 - 10.4) / 2.4
      if nx * nx + ny * ny <= 1 and p:get(x, y) and p:get(x, y) ~= "I" then p:set(x, y, "M") end
    end
  end
  -- museau
  ellipse(p, 16, 19.2, 5.0, 2.8, { "q", "e", "e", "k" })
  p:set(13, 19, "c"); p:set(18, 19, "c")
  -- yeux 2x2 pleins (un reflet blanc se perdrait dans la tete blanche)
  for _, e in ipairs({ { 12, 14 }, { 18, 14 } }) do
    p:set(e[1], e[2], "E"); p:set(e[1] + 1, e[2], "E"); p:set(e[1], e[2] + 1, "E"); p:set(e[1] + 1, e[2] + 1, "E")
  end
  outline(p, "O")
  over(cv, p)
  return cv
end

-- Luxembourg-Ville : trois maisons a toits d'ardoise (une tour au clocher
-- pointu)
local function building(p, x0, x1, roofTop, wallTop, bottom, windows)
  -- toit mansarde : trapeze d'ardoise, cote eclaire a gauche
  for y = roofTop, wallTop - 1 do
    local inset = wallTop - 1 - y   -- 0 en bas du toit
    inset = math.min(inset, 1)
    for x = x0 + (y == roofTop and 1 or 0), x1 - (y == roofTop and 1 or 0) do
      local c = "x"
      if x <= x0 + 1 then c = "Z" elseif x >= x1 - 1 then c = "X" end
      p:set(x, y, c)
    end
  end
  for y = wallTop, bottom do
    for x = x0, x1 do p:set(x, y, (x == x1) and "o" or "I") end
  end
  for _, w in ipairs(windows) do p:set(w[1], w[2], "Q") end
end
local function pictoLuxembourg()
  local cv = cv32()
  local p = cv32()
  -- maisons de cote
  building(p, 8, 12, 12, 15, 22, { { 9, 16 }, { 11, 16 }, { 9, 19 }, { 11, 19 } })
  building(p, 20, 24, 13, 16, 22, { { 21, 17 }, { 23, 17 }, { 21, 20 }, { 23, 20 } })
  -- tour centrale et clocher
  for y = 13, 22 do for x = 14, 18 do p:set(x, y, (x == 18) and "o" or "I") end end
  p:set(16, 15, "Q"); p:set(16, 16, "Q"); p:set(15, 19, "Q"); p:set(17, 19, "Q")
  p:set(16, 21, "B"); p:set(16, 22, "B")
  -- fleche du clocher, haute et pointue (pas de
  -- drapeau : il rappelait celui des Pays-Bas, retire a la demande de
  -- l'utilisateur le 29/09/2026)
  local spire = { { 7, 16, 16 }, { 8, 16, 16 }, { 9, 15, 17 }, { 10, 15, 17 }, { 11, 15, 17 }, { 12, 14, 18 } }
  for _, s in ipairs(spire) do
    for x = s[2], s[3] do
      local c = "x"
      if x < 16 then c = "Z" elseif x > 16 then c = "X" end
      if s[2] == s[3] then c = "Z" end
      p:set(x, s[1], c)
    end
  end
  outline(p, "O")
  over(cv, p)
  return cv
end

-- DLR (ajoute le 30/09/2026) : le Laboratoire mecatronique, un bloc de
-- beton a toit plat et bandeau de vitres, et un gros engrenage orange qui
-- depasse du toit. Pas de drapeau (retire de Luxembourg-Ville a la demande
-- de l'utilisateur). Teintes propres a ce marqueur : PALETTE_DLR.
local PALETTE_DLR = PALETTE .. [[
2 #ffb45c    # engrenage orange : lumiere
3 #f08a24    # engrenage orange
4 #b85e14    # engrenage orange : ombre
5 #e2e4e0    # beton : lumiere (toit)
0 #b3b8b5    # beton
Y #858b89    # beton : ombre
]]
local function pictoDlr()
  local cv = cv32()
  local p = cv32()
  -- engrenage a 8 dents dessine a la main (a cette taille une formule donne
  -- une croix ou une fleur), moyeu perce ; il se leve derriere le toit
  local GEAR = {
    "....232....",
    ".22.232.33.",
    ".222333333.",
    "..2233333..",
    "22233.33344",
    "2223...3344",
    "22333.33444",
    "..3333344..",
    ".333334444.",
    ".33.444.44.",
    "....444....",
  }
  checkRows("GEAR", GEAR)
  stamp(p, 8, 5, GEAR)
  -- batiment : toit plat vu de dessus (2 px), facade, cote droit a l'ombre
  local X0, X1, ROOF, WALL, BOT = 10, 22, 15, 17, 23
  for x = X0, X1 do if p:get(x, ROOF - 1) then p:set(x, ROOF - 1, "O") end end
  for y = ROOF, WALL - 1 do for x = X0, X1 do p:set(x, y, (x == X1) and "0" or "5") end end
  for y = WALL, BOT do for x = X0, X1 do p:set(x, y, (x >= X1 - 1) and "Y" or "0") end end
  for x = X0, X1 do p:set(x, WALL, "Y") end                     -- arete du toit
  -- deux vitres et la porte
  for _, wx in ipairs({ 11, 18 }) do
    p:set(wx, 19, "Q"); p:set(wx + 1, 19, "Q"); p:set(wx, 20, "Q"); p:set(wx + 1, 20, "Q")
  end
  for y = 20, BOT do p:set(15, y, "B"); p:set(16, y, "B") end
  p:set(15, 20, "b")
  outline(p, "O")
  over(cv, p)
  return cv
end

local function line(p, x0, y0, x1, y1, c)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
  for k = 0, n do
    local t = (n == 0) and 0 or k / n
    p:set(math.floor(x0 + (x1 - x0) * t + 0.5), math.floor(y0 + (y1 - y0) * t + 0.5), c)
  end
end

-- Audun-le-Tiche (ajoute le 01/10/2026) : ancien bassin minier de Lorraine.
-- Un chevalement de mine couleur rouille (la teinte #a8553a de la terre
-- rouge et de l'ancienne pastille), sa molette en haut et sa jambe de force,
-- devant deux maisons grises a toits d'ardoise.
local PALETTE_AUDUN = PALETTE .. [[
2 #c9714a    # rouille : lumiere
3 #a8553a    # rouille (terre rouge d'Audun-le-Tiche)
4 #7a3a2a    # rouille : ombre
5 #b9bab4    # facade grise : lumiere
0 #9a9b96    # facade grise
Y #74756f    # facade grise : ombre
]]
local function pictoAudun()
  local cv = cv32()
  local p = cv32()
  -- maison grise de Lorraine (a droite), pignon d'ardoise
  local HOUSE_A = {
    "...Z...",
    "..ZxX..",
    ".ZZxXX.",
    "ZZxxxXX",
    "50000YY",
    "5Q0Q0YY",
    "50000YY",
    "5B00QYY",
    "5B000YY",
  }
  checkRows("HOUSE_A", HOUSE_A)
  stamp(p, 18, 14, HOUSE_A)
  -- chevalement en A : deux montants qui se rejoignent sous la molette,
  -- traverses ; le creux reste creme (une charpente ouverte, pas un bloc)
  local TOWER = {
    "...333...",
    "..3...4..",
    "..2.4.4..",
    "..3...4..",
    "...444...",
    ".2333334.",
    "..2...4..",
    "..2...4..",
    "..2...4..",
    ".23...34.",
    ".2333334.",
    ".2.....4.",
    ".2.....4.",
    "23.....34",
    "2.......4",
    "2.......4",
    "233333334",
  }
  checkRows("TOWER", TOWER)
  stamp(p, 8, 6, TOWER)
  outline(p, "O")
  over(cv, p)
  return cv
end

-- Port de Soller (ajoute le 01/10/2026) : la baie ensoleillee de Majorque.
-- Une maison ocre (la teinte #e0a94a de l'ancienne pastille) a volets verts
-- et toit de tuiles, un palmier, sur une langue de sable au bord de l'eau
-- bleue.
local PALETTE_SOLLER = PALETTE .. [[
2 #f2c56e    # ocre : lumiere
3 #e0a94a    # ocre (facade, ancienne pastille de Port de Soller)
4 #b9822f    # ocre : ombre
5 #ec8a52    # tuiles : lumiere
0 #d8693c    # tuiles
Y #a8492a    # tuiles : ombre
D #f0d59c    # sable
d #d6b479    # sable : ombre
z #4cb3dd    # mer
w #82d3ee    # mer : reflet
]]
local function pictoSoller()
  local cv = cv32()
  local p = cv32()
  -- l'eau et la plage, en bas, dans le disque du medaillon (contour compris)
  local function inner(x, y)
    local dx, dy = x + 0.5 - 16, y + 0.5 - FACE_CY
    return dx * dx + dy * dy <= (FACE_R - 2.2) ^ 2
  end
  for y = 20, 25 do
    for x = 4, 28 do
      if inner(x, y) then p:set(x, y, (y >= 22) and "z" or ((y == 21 and x % 5 == 0) and "d" or "D")) end
    end
  end
  for _, q in ipairs({ { 9, 23 }, { 10, 23 }, { 16, 24 }, { 17, 24 }, { 22, 23 } }) do if inner(q[1], q[2]) then p:set(q[1], q[2], "w") end end
  -- maison ocre : toit de tuiles a deux pans, facade, volets verts, porte
  local ROOF = {
    "....5500....",
    "..55500000..",
    "5550000000YY",
  }
  checkRows("ROOF", ROOF)
  stamp(p, 13, 10, ROOF)
  for y = 13, 20 do
    for x = 14, 23 do p:set(x, y, (x == 14) and "2" or (x >= 22) and "4" or "3") end
  end
  for _, w in ipairs({ { 16, 15 }, { 20, 15 } }) do
    p:set(w[1] - 1, w[2], "7"); p:set(w[1], w[2], "Q"); p:set(w[1] + 1, w[2], "7")
    p:set(w[1] - 1, w[2] + 1, "7"); p:set(w[1], w[2] + 1, "Q"); p:set(w[1] + 1, w[2] + 1, "7")
  end
  p:set(18, 18, "B"); p:set(19, 18, "B"); p:set(18, 19, "B"); p:set(19, 19, "b"); p:set(18, 20, "B"); p:set(19, 20, "B")
  -- palmier a gauche : tronc courbe, palmes
  line(p, 9, 20, 10, 11, "b")
  p:set(10, 14, "B"); p:set(9, 18, "B")
  local FRONDS = {
    "..66.66..",
    ".6777776.",
    "67789877.",
    "7.89.98.7",
    "..8...8..",
  }
  checkRows("FRONDS", FRONDS)
  stamp(p, 6, 7, FRONDS)
  outline(p, "O")
  over(cv, p)
  return cv
end

-- Est de la Moselle frontaliere (ajoute le 09/10/2026) : la maison de
-- ChatChoux et Choupisson, facade creme et fenetres allumees, sur une motte
-- d'herbe verte (la teinte #8fbf6a de l'ancienne pastille), la riviere au
-- pied, et un coeur au-dessus du toit : ici, on les retrouve enfin.
local PALETTE_MOSELLE = PALETTE .. [[
2 #b8e08f    # herbe : lumiere
3 #8fbf6a    # herbe (ancienne pastille de l'Est de la Moselle)
4 #5f9445    # herbe : ombre
5 #b8774c    # tuiles brunes : lumiere
0 #8e5236    # tuiles brunes
Y #643624    # tuiles brunes : ombre
z #4cb3dd    # riviere
w #82d3ee    # riviere : reflet
e #e04a5a    # coeur
q #f6919a    # coeur : lumiere
c #a8303e    # coeur : ombre
v #ffd76a    # fenetres allumees
]]
local function pictoMoselle()
  local cv = cv32()
  local p = cv32()
  -- la riviere, en bas, dans le disque du medaillon
  local function inner(x, y)
    local dx, dy = x + 0.5 - 16, y + 0.5 - FACE_CY
    return dx * dx + dy * dy <= (FACE_R - 2.2) ^ 2
  end
  for y = 22, 25 do
    for x = 4, 28 do
      if inner(x, y) then p:set(x, y, "z") end
    end
  end
  for _, q in ipairs({ { 9, 23 }, { 10, 23 }, { 18, 24 }, { 19, 24 }, { 23, 23 } }) do if inner(q[1], q[2]) then p:set(q[1], q[2], "w") end end
  -- motte d'herbe
  ellipse(p, 16, 20.6, 9.6, 2.2, { "4", "3", "3", "3" })
  -- herbe surtout dans la teinte de l'ancienne pastille, ombre sur la seule rangee du bas
  for y = 17, 22 do for x = 4, 28 do if p:get(x, y) == "4" and not (y == 22 and (x + 1) % 4 == 0) then p:set(x, y, "3") end end end
  for _, q in ipairs({ { 8, 19 }, { 9, 19 }, { 7, 20 }, { 24, 19 } }) do if p:get(q[1], q[2]) == "3" then p:set(q[1], q[2], "2") end end
  -- maison : toit de tuiles a deux pans, facade creme, fenetres allumees
  local ROOF = {
    "......550......",
    "....5550000....",
    "..55500000000..",
    "5555000000000YY",
  }
  checkRows("ROOF", ROOF)
  stamp(p, 9, 11, ROOF)
  for y = 15, 21 do
    for x = 10, 22 do p:set(x, y, (x == 10) and "I" or (x >= 21) and "o" or "I") end
  end
  for x = 10, 22 do p:set(x, 15, "o") end                  -- ombre sous l'avant-toit
  for _, wx in ipairs({ 12, 19 }) do
    p:set(wx, 17, "v"); p:set(wx + 1, 17, "v"); p:set(wx, 18, "v"); p:set(wx + 1, 18, "y")
  end
  for y = 18, 21 do p:set(16, y, "B"); p:set(17, y, "B") end
  p:set(16, 18, "b")
  -- deux fleurs sur la motte
  p:set(8, 20, "n"); p:set(24, 21, "F")
  -- coeur au-dessus du toit
  local HEART = {
    ".ee.ee.",
    "eqeeeee",
    "eqeeeec",
    ".eeeec.",
    "..eec..",
    "...c...",
  }
  checkRows("HEART", HEART)
  stamp(p, 13, 4, HEART)
  outline(p, "O")
  over(cv, p)
  return cv
end

-- cadenas (frame verrouillee)
local LOCK = {
  "..OOO..",
  ".OMMMO.",
  ".OM.MO.",
  "OOOOOOO",
  "OhuuugO",
  "OuuEugO",
  "OuuEugO",
  "OgggggO",
  "OOOOOOO",
}
checkRows("LOCK", LOCK)

-- ------------------------------------------------------------------ planches
local function markerFrames(picto)
  local frames = {}
  -- normal
  local m0 = medallion(CREAM, 0, false)
  frames[1] = { name = "normal", ms = 250, layers = { { name = "medaillon", cv = m0 }, { name = "vignette", cv = picto } } }
  -- selectionne : remonte d'1 px, liseré dore
  local m1 = medallion(CREAM, 1, true)
  local p1 = cv32(); over(p1, picto, 0, -1)
  frames[2] = { name = "selectionne", ms = 250, layers = { { name = "medaillon", cv = m1 }, { name = "vignette", cv = p1 } } }
  -- verrouille : gris, cadenas
  local m2 = medallion(GREY, 0, false)
  local l = cv32(); stamp(l, 13, 11, LOCK)
  frames[3] = { name = "verrouille", ms = 250, layers = { { name = "medaillon", cv = m2 }, { name = "vignette", cv = l } } }
  return frames
end

local out = app.params.out
local MARKERS = {
  { "map_marker_guilis", pictoGuilis, "Ile des Guilis : la maison au toit rouge" },
  { "map_marker_dodo", pictoDodo, "Ile du Dodo : un plant de cassonade" },
  { "map_marker_normandie", pictoNormandie, "Normandie : une tete de Vache" },
  { "map_marker_luxembourg", pictoLuxembourg, "Luxembourg-Ville : toits d'ardoise et clocher" },
  { "map_marker_dlr", pictoDlr, "DLR : le Laboratoire mecatronique et son engrenage", PALETTE_DLR },
  { "map_marker_audun", pictoAudun, "Audun-le-Tiche : un chevalement de mine rouille et des maisons grises", PALETTE_AUDUN },
  { "map_marker_soller", pictoSoller, "Port de Soller : une maison ocre a volets verts, un palmier, la plage", PALETTE_SOLLER },
  { "map_marker_moselle", pictoMoselle, "Est de la Moselle frontaliere : la maison de ChatChoux et Choupisson, un coeur, la riviere", PALETTE_MOSELLE },
}
-- only=<nom> : n'ecrit que ce sprite (les autres .pxs, deja livres, ne sont
-- pas reecrits). Ex. : ... marqueurs.lua --out assets-src\ui\carte_monde only=map_marker_dlr
local ONLY = app.params.only
for _, mk in ipairs(MARKERS) do
  if ONLY and ONLY ~= "" and ONLY ~= mk[1] then goto continue end
  px.writePxs(out .. "/" .. mk[1] .. ".pxs", {
    w = 32, h = 32, scale = 8,
    comment = {
      mk[1] .. " -- construit par marqueurs.lua, puis retouchable a la main.",
      mk[3] .. ".",
      "Marqueur de la carte du monde, 32x32 unites monde, 3 frames : normal /",
      "selectionne (remonte d'1 px, liseré dore) / verrouille (gris, cadenas).",
    },
    palette = mk[4] or PALETTE,
    frames = markerFrames(mk[2]()),
  })
  print("[ok] " .. mk[1] .. ".pxs")
  ::continue::
end

-- ------------------------------------------------------------------ mini-Poulpette
-- 24x24, bas ligne 21, 20 px de large. Dessinee a la main pixel par pixel
-- (pas une reduction de poulpette_idle ; un essai avec px.sphere / px.tube
-- a cette taille donnait une bouillie de tentacules) : grand dome creme,
-- yeux bas et rapproches avec reflet, sourire de 2 px, deux spirales sur
-- les cotes, deux devant, dessous mauve, et le petit tentacule du milieu
-- (mauve) entre les deux spirales avant : pas de « jambes ».
-- Respiration : la tete descend d'1 px aux frames 2 et 3.
local MW = 24
local M_FOND = {   -- spirales de cote, tentacule du milieu (derriere la tete)
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  ".................OOOO...",
  "...OOOO.........OCCCsO..",
  "..OLCCsO........OCdDsO..",
  "..OCdDsO........OsDOSO..",
  "..OsdOSO........OsddSO..",
  "..OsddSO.........OSSO...",
  "...OSSO...OddO...OO.....",
  "....OO....ODdO..........",
  "..........ODDO..........",
  "..........ODDO..........",
  "...........OO...........",
  "........................",
  "........................",
}
local M_AVANT = {  -- spirales avant (devant la tete)
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "........................",
  "......OOO......OOO......",
  ".....OCCsO....OCCsO.....",
  "....OCCdDsO..OCDdCsO....",
  "....OCdOdSO..OSdOdsO....",
  "....OsDddSO..OSddDsO....",
  ".....OsSSO....OsSSO.....",
  "......OOO......OOO......",
  "........................",
  "........................",
}
checkRows("M_FOND", M_FOND); checkRows("M_AVANT", M_AVANT)
local MLIGHT = px.light(-0.45, -0.7, 0.9)
local function mcv(rows, dy)
  local cv = px.canvas(MW, MW)
  stamp(cv, 0, dy or 0, rows)
  return cv
end
-- dome : px.sphere (rond, eclaire en haut a gauche, bas assombri) ; visage
-- pose a la main : yeux 2x3 bas et rapproches, reflet en haut a gauche,
-- sourire de 2 px
local function mhead(hy)
  local cv = px.canvas(MW, MW)
  local m = px.sphere(MW, MW, 12, 11.5 + hy, 6.9, 7.2, 5.4,
    { ramp = { "S", "s", "C", "L" }, light = MLIGHT, bottom = { 0.75, 1.2 }, th = { 0.18, 0.40, 0.80 } })
  px.drawPart(cv, m, "O")
  local face = px.canvas(MW, MW)
  stamp(face, 8, 11 + hy, { "WE", "EE", "EE" })
  stamp(face, 14, 11 + hy, { "WE", "EE", "EE" })
  stamp(face, 11, 14 + hy, { "EE" })
  return cv, face
end
local mframes = {}
for i, hy in ipairs({ 0, 1, 1, 0 }) do
  local head, face = mhead(hy)
  mframes[i] = { name = "f" .. i, ms = 250, layers = {
    { name = "fond", cv = mcv(M_FOND) }, { name = "tete", cv = head }, { name = "avant", cv = mcv(M_AVANT) }, { name = "visage", cv = face },
  } }
end-- controle : bas ligne 21, rien sur les bords
for i, f in ipairs(mframes) do
  local minx, maxx, miny, maxy = 99, -1, 99, -1
  for _, l in ipairs(f.layers) do
    for key in pairs(l.cv.p) do
      local x, y = key % MW, key // MW
      minx, maxx, miny, maxy = math.min(minx, x), math.max(maxx, x), math.min(miny, y), math.max(maxy, y)
    end
  end
  print(string.format("[info] map_poulpette f%d : x %d-%d (largeur %d), y %d-%d", i, minx, maxx, maxx - minx + 1, miny, maxy))
  if minx < 1 or miny < 1 or maxx > MW - 2 or maxy > 21 then
    for _, l in ipairs(f.layers) do
      local a, b, c2, d2 = 99, -1, 99, -1
      for key in pairs(l.cv.p) do local x, y = key % MW, key // MW; a, b, c2, d2 = math.min(a, x), math.max(b, x), math.min(c2, y), math.max(d2, y) end
      print(string.format("   calque %s : x %d-%d, y %d-%d", l.name, a, b, c2, d2))
    end
    print("[!] map_poulpette : touche le bord du cadre ou depasse la ligne 21")
  end
end
if not (ONLY and ONLY ~= "") then px.writePxs(out .. "/map_poulpette.pxs", {
  w = MW, h = MW, scale = 10,
  comment = {
    "map_poulpette -- construit par marqueurs.lua, puis retouchable a la main.",
    "Mini-Poulpette de la carte du monde, 24x24 unites, bas ligne 21, 4 frames",
    "de respiration (rythme de poulpette_idle : 250 ms). Pion pose sur le haut",
    "du marqueur de la destination courante (WorldMapPanel.drawHereMarker).",
  },
  palette = "include ../../palette.pxs\n",
  frames = mframes,
  tags = { { "idle", 1, 4, "forward" } },
})
print("[ok] map_poulpette.pxs") end
end)
