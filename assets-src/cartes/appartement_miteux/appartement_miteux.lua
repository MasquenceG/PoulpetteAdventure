-- @livrable
-- Appartement miteux (Luxembourg-Ville), entree/cuisine, en vrai pixel art,
-- 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre miteux
--
-- 448x288 : 14x9 cases de 32 (ROOM_SIZE[1], meme grille que le Premier
-- appartement de Normandie). "Blanc avec parquet" (demande de l'utilisateur),
-- en contrepoint du Premier appartement : platre jauni, parquet a l'anglaise
-- terne et use (miteux.lua, partage avec la chambre). Pas de salon : un
-- chemin de couloir elime de la porte d'entree a la porte de la chambre
-- (Tile.DoorChambre, mur du fond, porte peinte ecaillee). Coin cuisine
-- minuscule et sale (Tile.DirtyKitchen, cases (2,2)-(3,2)) : evier plein de
-- vaisselle, plaque electrique poussiereuse et sa casserole, credence aux
-- carreaux manquants, placard dont une porte pend ; etagere, petite fenetre
-- au store casse, porte-manteau vide, compteur electrique, humidite,
-- fissure. Au sol : prospectus sous la porte, boite de pizza, tache de gras.
--
-- Grille recalculee comme AppartementMiteuxInterior.ts, comparee a
-- grille_appartement_miteux.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts appartementMiteux > assets-src/cartes/appartement_miteux/grille_appartement_miteux.json"
-- a refaire si AppartementMiteuxInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "appartementMiteux", file = "appartement_miteux", TW = 14, TH = 9, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.Wall end)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(doorX, 0, Tl.DoorChambre)
R:set(2, 2, Tl.DirtyKitchen); R:set(3, 2, Tl.DirtyKitchen)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  returnFromChambre = { (doorX + 0.5) * T, 1.5 * T },
  kitchen = { 3 * T, 2.5 * T },
})

local K = dofile(DIR .. "/miteux.lua").new(px, R)
local P, LINE = K.P, K.LINE

-- ------------------------------------------------------------------ murs, sol
K.paintWalls()
-- passages uses : devant la cuisine, et de la porte d'entree vers la droite
K.paintFloor(1101, function(x, y)
  return (y > 96 and y < 136 and x > 56 and x < 216) or (y > 200 and x > 264 and x < 330)
end)

K.damp(408, 12, 14, 9, 1102)
K.damp(425, 30, 7, 14, 1103)
K.crack({ { 200, 5 }, { 203, 9 }, { 201, 12 }, { 206, 17 }, { 205, 22 }, { 208, 25 } })
K.flake(128, 22, {
  ".ff..",
  "fpppf",
  ".fcp.",
  "..f..",
})
K.flake(346, 8, {
  "..f.",
  ".fpf",
  "fppf",
  ".ff.",
})

-- ------------------------------------------------------------------ decor
-- porte de la chambre (case (7,0) : x 224..255), peinture ecaillee -------
R.cur = "door_chambre"
do
  local X0 = doorX * T
  local FR = { C("a79f8c"), C("c6bfac"), C("ddd7c6") }
  local LEAF = { C("b3ab97"), C("cbc4b1"), C("dcd5c3"), C("e8e2d3") }
  local WOOD = C("8a6a48")
  R:drect(X0 + 1, 3, X0 + 30, 31, LINE)
  R:drect(X0 + 2, 3, X0 + 29, 31, FR[2]); R:drect(X0 + 2, 3, X0 + 29, 3, FR[3]); R:drect(X0 + 2, 4, X0 + 2, 31, FR[3]); R:drect(X0 + 29, 4, X0 + 29, 31, FR[1])
  -- battant entrouvert : fente sombre a droite
  for y = 6, 31 do
    for x = X0 + 5, X0 + 26 do
      local c = LEAF[3]
      if x == X0 + 5 then c = LEAF[4] elseif x >= X0 + 25 then c = (x == X0 + 26) and C("231d18") or LEAF[1] end
      if y == 6 then c = (x >= X0 + 25) and C("231d18") or LEAF[4] end
      R:dput(x, y, c)
      R.door[y * W + x] = true
    end
  end
  -- deux panneaux moulures
  for _, pn in ipairs({ { 9, 17 }, { 20, 29 } }) do
    R:drect(X0 + 8, pn[1], X0 + 22, pn[1], LEAF[1]); R:drect(X0 + 8, pn[1], X0 + 8, pn[2], LEAF[1])
    R:drect(X0 + 9, pn[2], X0 + 22, pn[2], LEAF[4]); R:drect(X0 + 22, pn[1] + 1, X0 + 22, pn[2], LEAF[4])
    R:drect(X0 + 9, pn[1] + 1, X0 + 21, pn[2] - 1, LEAF[2])
  end
  -- ecaillures (le bois dessous), poignee de laiton terni
  R:drect(X0 + 11, 13, X0 + 13, 14, WOOD); R:dput(X0 + 12, 12, LEAF[4])
  R:drect(X0 + 17, 25, X0 + 18, 27, WOOD); R:dput(X0 + 16, 25, LEAF[4])
  R:dput(X0 + 6, 22, WOOD)
  R:drect(X0 + 22, 18, X0 + 23, 19, C("8a7338")); R:dput(X0 + 22, 18, C("c9a95a"))
  R:shade(R.wallShadow, X0 + 31, 4, X0 + 32, 30)
end

-- elements accroches au mur du fond -----------------------------------------
R.cur = "wall_decor"
do
  -- etagere au-dessus de la cuisine : bocaux, casserole, torchon pendu
  local SH = { C("6e5638"), C("8e7250"), C("a88c66") }
  R:drect(68, 16, 124, 19, LINE); R:drect(69, 17, 123, 17, SH[3]); R:drect(69, 18, 123, 18, SH[1])
  R:drect(72, 20, 73, 22, LINE); R:drect(118, 20, 119, 22, LINE)                   -- equerres
  R:stamp(76, 8, {
    ".oooo.",
    "oLLLLo",
    "oJJJjo",
    "oJJJjo",
    "oJJJjo",
    "oooooo",
  }, { o = LINE, L = C("8d8f96"), J = C("c9b8a0"), j = C("a8977e") })        -- bocal presque vide
  R:stamp(86, 10, {
    ".ooo.",
    "oRRRo",
    "oRWRo",
    "oRRro",
    "ooooo",
  }, { o = LINE, R = C("b34a3a"), r = C("86352b"), W = C("e8e0cc") })        -- boite de conserve
  R:stamp(98, 9, {
    "ooooooooo...",
    "oSSSSSSSoooo",
    "oSsSSSSSo...",
    "oSssssSSo...",
    ".ooooooo....",
  }, { o = LINE, S = C("9ea3aa"), s = C("777c84") })                          -- casserole sans couvercle
  R:drect(111, 20, 117, 28, LINE); R:drect(112, 20, 116, 27, C("ddd6c2"))       -- torchon a carreaux
  R:drect(112, 22, 116, 22, C("6f8fb3")); R:drect(112, 25, 116, 25, C("6f8fb3")); R:drect(114, 20, 114, 27, C("9fb2c8"))
  R:drect(112, 27, 116, 27, C("b9b19b"))
  R:shade(R.wallShadow, 69, 20, 125, 21)

  -- interrupteur a cote de la porte de la chambre
  R:drect(261, 14, 266, 21, LINE); R:drect(262, 15, 265, 20, C("e6dfc9")); R:drect(263, 17, 264, 18, C("b9b19b"))
  R:dput(263, 12, P.dampDk); R:dput(264, 11, P.dampDk); R:dput(263, 10, P.dampDk)     -- trace de doigts

  -- porte-manteau vide, un cintre oublie
  local WD = { C("5a4630"), C("7a6040"), C("987a52") }
  R:drect(288, 9, 338, 13, LINE); R:drect(289, 10, 337, 12, WD[2]); R:drect(289, 10, 337, 10, WD[3]); R:drect(289, 12, 337, 12, WD[1])
  for _, hx in ipairs({ 295, 307, 319, 331 }) do R:drect(hx, 13, hx + 1, 15, C("6d6a64")); R:dput(hx + 2, 16, C("6d6a64")) end
  R:stamp(314, 15, {
    "....o....",
    "...o.o...",
    "..o...o..",
    ".o.....o.",
    "ooooooooo",
  }, { o = C("7c7a74") })
  R:shade(R.wallShadow, 290, 14, 339, 14)

  -- compteur electrique, fils qui pendent
  local BX = { C("8f9189"), C("abada5"), C("c6c8c0") }
  R:drect(366, 5, 390, 25, LINE); R:drect(367, 6, 389, 24, BX[2]); R:drect(367, 6, 389, 6, BX[3]); R:drect(389, 7, 389, 24, BX[1])
  R:drect(370, 9, 385, 15, LINE); R:drect(371, 10, 384, 14, C("dfe3d8"))
  for k = 0, 4 do R:dput(373 + k * 2, 12, C("3a3a3a")) end
  R:drect(371, 18, 385, 21, BX[1]); for x = 372, 384, 3 do R:drect(x, 19, x + 1, 20, C("f0eee6")) end
  R:dline(376, 26, 374, 29, C("3a3530")); R:dline(381, 26, 384, 29, C("a8352b"))
  R:shade(R.wallShadow, 391, 6, 392, 26)
  K.socket(188, 22)
end
K.window(160, 28)

-- coin cuisine (cases (2,2)-(3,2) : x 64..127, y 64..95) ------------------
local STEEL = { C("5d6168"), C("80858c"), C("a4a9af"), C("c7cbcf"), C("e6e9eb") }
local TOP = { C("8d8676"), C("a69f8d"), C("bcb5a2"), C("cec8b6") }
local CAB = { C("8b7650"), C("a89066"), C("c1a97b"), C("d3bd90") }
R.cur = "kitchen"
do
  local X0, Y0 = 60, 50
  local cv = px.canvas(72, 48)                   -- x 60..131, y 50..97
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- credence : carreaux blancs de 4, joints encrasses, deux carreaux tombes
  for y = 51, 57 do
    for x = 62, 129 do
      local u, v = (x - 62) % 5, (y - 51) % 4
      local c = C("e2ddd0")
      if u == 4 or v == 3 then c = C("a9a291") elseif u == 0 and v == 0 then c = C("f1eee6") end
      if (x - 62) // 5 == 9 and (y - 51) // 4 == 0 then c = C("9b9382") end
      if (x - 62) // 5 == 3 and (y - 51) // 4 == 1 then c = (u == 4 or v == 3) and C("a9a291") or C("9b9382") end
      Rc(x, y, x, y, c)
    end
  end
  -- plan de travail stratifie, taches
  Rc(60, 58, 131, 71, TOP[3]); Rc(60, 58, 131, 58, TOP[4]); Rc(60, 58, 60, 71, TOP[4]); Rc(131, 59, 131, 71, TOP[2])
  for _, s in ipairs({ { 95, 64 }, { 96, 65 }, { 128, 68 }, { 62, 69 }, { 63, 68 } }) do Rc(s[1], s[2], s[1], s[2], TOP[2]) end
  -- evier inox a gauche, plein de vaisselle ; robinet sur la credence
  Rc(65, 59, 92, 70, STEEL[3]); Rc(65, 59, 92, 59, STEEL[4]); Rc(92, 60, 92, 70, STEEL[2])
  Rc(67, 61, 90, 69, STEEL[1]); Rc(67, 61, 90, 61, C("3e4146"))
  Rc(77, 53, 80, 55, STEEL[2]); Rc(78, 55, 79, 60, STEEL[3]); Rc(78, 53, 79, 53, STEEL[5])
  Rc(78, 61, 78, 62, C("9fc3d3"))                                  -- goutte
  -- pile d'assiettes, bol, poele au manche qui depasse
  for k = 0, 2 do
    local yy = 64 - k * 2
    Rc(69, yy, 79, yy + 3, C("e8e4da")); Rc(69, yy + 3, 79, yy + 3, C("b9b3a4")); Rc(70, yy, 78, yy, C("f7f5ef"))
  end
  Rc(72, 61, 76, 61, C("c9a35a"))                                  -- reste de sauce
  Rc(82, 63, 89, 68, C("6b6f76")); Rc(83, 64, 88, 67, C("4d5157")); Rc(84, 65, 86, 66, C("8a6a3a"))  -- poele
  Rc(89, 65, 97, 66, C("2e2b28"))                                  -- manche
  Rc(81, 62, 84, 64, C("dcd3bf")); Rc(82, 62, 83, 62, C("a8352b")) -- tasse et sa marque
  -- plaque electrique a deux feux, poussiereuse, casserole
  Rc(99, 59, 127, 70, C("e0dccf")); Rc(99, 59, 127, 59, C("f0ede4")); Rc(127, 60, 127, 70, C("b8b2a2"))
  local function burner(bx, by)
    for yy = by - 4, by + 4 do
      for xx = bx - 5, bx + 5 do
        local dx, dy = (xx + 0.5 - bx) / 5.2, (yy + 0.5 - by) / 4.2
        local d = dx * dx + dy * dy
        if d <= 1 then Rc(xx, yy, xx, yy, (d < 0.25) and C("4a4744") or ((d > 0.7) and C("2e2c2a") or C("3b3936"))) end
      end
    end
  end
  burner(107, 65); burner(120, 65)
  for _, s in ipairs({ { 102, 61 }, { 110, 69 }, { 116, 60 }, { 124, 68 }, { 125, 61 }, { 113, 64 } }) do Rc(s[1], s[2], s[1], s[2], C("b5ae9c")) end  -- poussiere
  -- casserole sur le feu de droite
  Rc(115, 59, 126, 67, STEEL[2]); Rc(116, 60, 125, 66, STEEL[1]); Rc(116, 60, 125, 60, STEEL[3])
  Rc(118, 62, 123, 64, C("6e5a3a")); Rc(119, 62, 121, 62, C("8a7650"))
  Rc(124, 57, 130, 58, C("2e2b28"))
  -- facade : deux portes de placard, celle de droite pend, ouverte
  Rc(60, 72, 131, 94, CAB[2]); Rc(60, 72, 131, 72, CAB[1])
  Rc(61, 73, 94, 93, CAB[3]); Rc(61, 73, 94, 73, CAB[4]); Rc(61, 73, 61, 93, CAB[4]); Rc(94, 74, 94, 93, CAB[1])
  Rc(88, 80, 89, 85, C("5a4630"))                                  -- poignee
  Rc(96, 73, 130, 93, C("2a241e"))                                 -- placard ouvert, sombre
  Rc(98, 84, 128, 84, C("4a3f34"))                                 -- etagere interieure
  Rc(101, 76, 107, 83, C("3f5a3a")); Rc(102, 76, 106, 76, C("5a7a52"))   -- sac poubelle plein
  Rc(114, 79, 120, 83, C("8a3a2a")); Rc(114, 79, 120, 79, C("aa5a42"))   -- produit vaisselle
  -- porte ouverte qui pend (vue de biais), gond casse en bas
  Rc(125, 73, 131, 92, CAB[3]); Rc(125, 73, 125, 92, CAB[4]); Rc(131, 74, 131, 94, CAB[1])
  Rc(130, 93, 131, 94, CAB[1])
  Rc(60, 95, 131, 96, C("4a3e2e"))                                 -- socle
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(60, 60, 131, 96, 3)
end

-- a plat : chemin de couloir elime, paillasson, prospectus, pizza, taches ---
R.cur = "flat"
do
  -- chemin de couloir rouge passe, frange, trous
  local RUN = { C("5a2a26"), C("7a3a32"), C("944a3e"), C("a95c4c"), C("c9a276") }
  local x0, x1, y0, y1 = 216, 263, 58, 222
  for y = y0, y1 do
    for x = x0, x1 do
      local u, v = math.min(x - x0, x1 - x), math.min(y - y0, y1 - y)
      local m = math.min(u, v)
      local c
      if m == 0 then c = RUN[1]
      elseif m <= 2 then c = (m == 1) and RUN[5] or RUN[2]
      else
        c = RUN[3]
        -- motif de losanges passe, efface au milieu par les pas
        local a, b = (x - x0 + y - y0) % 12, (x - x0 - (y - y0) + 480) % 12
        local worn = math.abs(x - 239.5) < 8 + (px.vnoise(x, y, 24, 1110) - 0.5) * 6 and y > y0 + 10 and y < y1 - 8
        if m == 3 then c = RUN[2]
        elseif a == 0 or b == 0 then c = worn and C("8a4438") or RUN[2]
        elseif worn then c = C("9d5244") end
      end
      R:dput(x, y, c)
    end
  end
  for x = x0 + 2, x1 - 2, 2 do R:dput(x, y0 - 1, RUN[5]); R:dput(x, y1 + 1, RUN[5]) end
  R:shade(R.shadow, x0 + 1, y1 + 2, x1 + 1, y1 + 2); R:shade(R.shadow, x1 + 1, y0 + 1, x1 + 1, y1 + 1)

  -- paillasson rape devant la porte
  local MAT = { C("4a2a14"), C("6a3a1a"), C("845030"), C("9e6a44") }
  local mx0, mx1, my0, my1 = 226, 253, 241, 252
  for y = my0, my1 do
    for x = mx0, mx1 do
      local c = MAT[3]
      if y == my0 or y == my1 or x == mx0 or x == mx1 then c = MAT[1]
      elseif (x - mx0) % 3 == 0 then c = MAT[2]
      elseif y == my0 + 1 then c = MAT[4] end
      if x >= mx1 - 5 and y >= my1 - 3 and x - (mx1 - 5) + y - (my1 - 3) >= 3 then c = nil end   -- coin mange
      if c then R:dput(x, y, c) end
    end
  end
  R:shade(R.shadow, mx0 + 1, my1 + 1, mx1 - 4, my1 + 1)

  -- prospectus glisses sous la porte, en eventail
  local FLY = {
    { 262, 236, 274, 244, C("f0ece0"), C("c0392b") },
    { 268, 240, 281, 248, C("f6d86a"), C("5a4a3a") },
    { 259, 243, 270, 251, C("a9d0e8"), C("2f5fa0") },
  }
  for _, f in ipairs(FLY) do
    R:drect(f[1] - 1, f[2] - 1, f[3] + 1, f[4] + 1, LINE)
    R:drect(f[1], f[2], f[3], f[4], f[5])
    R:drect(f[1] + 2, f[2] + 2, f[3] - 3, f[2] + 3, f[6]); R:drect(f[1] + 2, f[2] + 5, f[3] - 5, f[2] + 5, C("8a8a8a"))
  end
  R:shade(R.shadow, 260, 253, 283, 253)

  -- boite de pizza vide, tachee de gras
  local PZ = { C("9a7a4a"), C("bf9d66"), C("d6b882"), C("e6cc98") }
  local bx0, by0, bx1, by1 = 346, 196, 379, 222
  R:drect(bx0 - 1, by0 - 1, bx1 + 1, by1 + 1, LINE)
  R:drect(bx0, by0, bx1, by1, PZ[3]); R:drect(bx0, by0, bx1, by0, PZ[4]); R:drect(bx1, by0, bx1, by1, PZ[2]); R:drect(bx0, by1, bx1, by1, PZ[2])
  R:drect(bx0 + 3, by0 + 3, bx1 - 3, by0 + 3, PZ[2])
  local cx, cy = bx0 + 17, by0 + 13
  for y = cy - 6, cy + 6 do for x = cx - 8, cx + 8 do
    local dx, dy = (x + 0.5 - cx) / 8, (y + 0.5 - cy) / 6
    if dx * dx + dy * dy <= 1 and dx * dx + dy * dy > 0.55 then R:dput(x, y, C("c0392b")) end
  end end
  R:stamp(cx - 3, cy - 3, {       -- part de pizza au centre du logo
    "RRRRRRR",
    ".RYpYR.",
    "..RYR..",
    "...R...",
  }, { R = C("c0392b"), Y = C("e8b84a"), p = C("c0392b") })
  R:dput(bx0 + 5, by1 - 4, PZ[1]); R:dput(bx0 + 6, by1 - 4, PZ[1]); R:dput(bx0 + 6, by1 - 5, PZ[1])
  R:shade(R.shadow, bx0 + 2, by1 + 2, bx1 + 2, by1 + 2); R:shade(R.shadow, bx1 + 2, by0 + 2, bx1 + 2, by1 + 2)

  -- tache de gras devant la cuisine
  for y = 104, 114 do
    for x = 84, 104 do
      local dx, dy = (x + 0.5 - 94) / 10, (y + 0.5 - 109) / 5
      local d = math.sqrt(dx * dx + dy * dy) + (px.vnoise(x, y, 4, 1120) - 0.5) * 0.5
      if d < 0.9 then R.shadow[y * W + x] = true end
    end
  end
  K.dust({ { 40, 236 }, { 398, 60 }, { 140, 110 }, { 330, 150 }, { 44, 140 } })
  -- vieilles baskets laissees pres de la porte
  local SHOE = { o = LINE, G = C("8e8a82"), g = C("6e6a63"), W = C("e6e1d6"), L = C("c9463a") }
  R:stamp(300, 238, { ".oooo..", "oGGGGoo", "oGLGGGo", "oWWWWWo", ".ooooo." }, SHOE)
  R:stamp(308, 242, { "..oooo.", "ooGGGGo", "oGGGLGo", "oWWWWWo", ".ooooo." }, SHOE)
  R:shade(R.shadow, 301, 243, 314, 247)
end

-- ombres des murs, porte d'entree (le palier : carrelage gris) ------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = C("d8d1bf"), postLt = C("e6e0d0"), postDk = C("aea694"),
  dark = C("2c2622"), dark2 = C("211c19"),
  outside = function(x, y, k)                 -- paves de la rue
    if k == 0 then return (hash(x, 1, 1130) < 0.5) and C("2c2622") or C("77736b") end
    local u = (x + ((y % 2 == 0) and 0 or 3)) % 6
    return (u == 0) and C("66625a") or ((k == 1) and C("94908a") or C("a19d95"))
  end,
})

R:finish({
  sunK = 1.05,
  portals = { [Tl.Exit] = true, [Tl.DoorChambre] = true },
  furniture = {
    { name = "kitchen", kind = Tl.DirtyKitchen, tol = 6 },
  },
  wallDecor = { "wall_decor", "door_chambre" },
  flat = { "flat" },
  taps = { { "kitchen", "kitchen" } },
  free = { "spawn", "returnFromChambre" },
  zooms = {
    { "cuisine", 40, 0, 130, 110 },
    { "porte_chambre", 180, 0, 150, 70 },
    { "mur_droite", 280, 0, 168, 60 },
    { "entree", 180, 180, 220, 108 },
  },
})
end)
