-- @livrable
-- Chambre de l'Appartement miteux (Luxembourg-Ville), en vrai pixel art,
-- 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre miteux
--
-- 320x224 : 10x7 cases de 32 (volontairement minuscule). Memes murs et
-- parquet que l'entree (../appartement_miteux/miteux.lua) : platre jauni,
-- tache d'humidite dans le coin, peinture ecaillee, parquet use. Fenetre
-- crasseuse au store casse, radiateur. Lit sans drap contre le mur gauche
-- (Tile.BareBed, cadre de metal, matelas nu a rayures, une tache), bureau
-- de melamine contre le mur droit (Tile.StudyDesk) : lampe, tasse, tabouret
-- range dessous. La note "Stage termine !" n'est PAS peinte (demande de la
-- session du 28/09/2026). Carton aplati, boulette de papier, poussiere.
--
-- Grille recalculee comme AppartementMiteuxChambreInterior.ts, comparee a
-- grille_appartement_miteux_chambre.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts appartementMiteuxChambre > assets-src/cartes/appartement_miteux_chambre/grille_appartement_miteux_chambre.json"
-- a refaire si AppartementMiteuxChambreInterior.ts change), puis controle au
-- pixel (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, C = px.hash, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "appartementMiteuxChambre", file = "appartement_miteux_chambre", TW = 10, TH = 7, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.Wall end)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(1, 2, Tl.BareBed); R:set(2, 2, Tl.BareBed)
R:set(TW - 3, 2, Tl.StudyDesk)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  deskPickup = { (TW - 3 + 0.5) * T, 2.5 * T },
})

local K = dofile(DIR .. "/../appartement_miteux/miteux.lua").new(px, R)
local P, LINE = K.P, K.LINE

-- ------------------------------------------------------------------ murs, sol
K.paintWalls()
-- passage use : de la porte vers le bureau et le lit
K.paintFloor(1201, function(x, y)
  return (y > 112 and math.abs(x - 176) < 30) or (y > 104 and y < 124 and x > 64 and x < 248)
end)

-- humidite dans le coin haut droit (mur du fond et mur de droite), fissure,
-- peinture ecaillee
K.damp(281, 12, 15, 10, 1203)
K.damp(299, 26, 8, 16, 1204)
K.crack({ { 176, 6 }, { 179, 10 }, { 178, 13 }, { 182, 17 }, { 181, 20 } })
K.flake(58, 14, {
  "..ff...",
  ".fpppf.",
  "fppcppf",
  ".fpp...",
  "..f....",
})
K.flake(236, 20, {
  ".ff.",
  "fppf",
  ".pp.",
})

-- ------------------------------------------------------------------ decor
-- fenetre au store casse, au-dessus du lit et du bureau ------------------
K.window(144, 30)

-- radiateur en fonte, peint et rouille, a droite de la fenetre -----------
R.cur = "wall_decor"
do
  local RAD = { C("8e8674"), C("b1a994"), C("cfc8b4"), C("e2dcca") }
  local RUST = C("9a5d3c")
  local x0, x1, y0, y1 = 184, 214, 14, 28
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, RAD[2])
  for x = x0, x1 do
    local u = (x - x0) % 4
    if u == 0 then R:drect(x, y0, x, y1, RAD[4]) elseif u == 3 then R:drect(x, y0, x, y1, RAD[1]) else R:drect(x, y0, x, y0, RAD[3]) end
  end
  R:drect(x0, y1, x1, y1, RAD[1])
  R:dput(x0 + 9, y1 - 2, RUST); R:dput(x0 + 10, y1 - 1, RUST); R:dput(x0 + 22, y0 + 3, RUST)
  R:drect(x1 + 2, y1 - 3, x1 + 4, y1 - 2, LINE); R:dput(x1 + 3, y1 - 5, C("c9a24a"))     -- robinet
  R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 2)
end
-- restes de ruban adhesif d'une affiche arrachee, au-dessus du lit ------
do
  local TAPE = C("e4d9a8")
  for _, p in ipairs({ { 76, 7 }, { 99, 7 }, { 76, 24 }, { 99, 24 } }) do R:drect(p[1], p[2], p[1] + 2, p[2] + 1, TAPE) end
  R:drect(79, 7, 81, 8, C("f3efe4"))    -- coin de papier reste
  R:dput(79, 9, C("f3efe4"))
end
K.socket(262, 21)

-- lit sans drap (cases (1,2)-(2,2) : x 32..95, y 64..95) -----------------
local MET = { C("33373f"), C("4c515b"), C("6c727d"), C("8f96a1") }
local MAT = { C("a19b89"), C("bdb8a6"), C("d6d2c2"), C("e6e2d5") }
local STRIPE = C("97a2ad")
R.cur = "bed"
do
  local X0, Y0 = 33, 50
  local cv = px.canvas(64, 48)                   -- x 33..96, y 50..97
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- matelas nu : dessus (rayures de toile a matelas), bord epais
  Rc(39, 58, 90, 80, MAT[3])
  for y = 58, 80 do if (y - 58) % 6 == 4 then Rc(40, y, 89, y, STRIPE) end end
  Rc(39, 58, 90, 58, MAT[4]); Rc(39, 58, 39, 80, MAT[4])
  Rc(90, 59, 90, 80, MAT[2]); Rc(40, 80, 90, 80, MAT[2])
  -- boutons de capitonnage
  for _, b in ipairs({ { 50, 64 }, { 66, 64 }, { 82, 64 }, { 50, 74 }, { 66, 74 }, { 82, 74 } }) do Rc(b[1], b[2], b[1], b[2], MAT[1]) end
  -- tache jaunie
  local SP = { C("c7b98e"), C("b6a679") }
  for y = 66, 76 do
    for x = 56, 74 do
      local dx, dy = (x + 0.5 - 65) / 9, (y + 0.5 - 71) / 5
      local d = math.sqrt(dx * dx + dy * dy) + (px.vnoise(x, y, 3, 1210) - 0.5) * 0.5
      if d < 0.75 then Rc(x, y, x, y, SP[1]) elseif d < 0.95 then Rc(x, y, x, y, SP[2]) end
    end
  end
  -- chant du matelas (passepoil en haut)
  Rc(39, 81, 90, 87, MAT[2]); Rc(39, 81, 90, 81, MAT[3]); Rc(39, 87, 90, 87, MAT[1])
  for x = 41, 88, 6 do Rc(x, 83, x + 2, 83, STRIPE) end
  -- coins arrondis, creux au milieu (matelas fatigue)
  Rc(39, 58, 39, 58, nil); Rc(90, 58, 90, 58, nil); Rc(40, 58, 40, 58, MAT[4]); Rc(89, 58, 89, 58, MAT[3])
  Rc(60, 77, 72, 79, MAT[2])
  -- cadre de metal : longeron, pieds
  Rc(38, 88, 91, 90, MET[3]); Rc(38, 88, 91, 88, MET[4]); Rc(38, 90, 91, 90, MET[2])
  Rc(39, 91, 40, 96, MET[2]); Rc(88, 91, 89, 96, MET[1])
  -- tete de lit tubulaire contre le mur gauche (montants et barreaux)
  Rc(33, 53, 37, 95, MET[2]); Rc(33, 53, 34, 95, MET[3]); Rc(33, 53, 33, 95, MET[4])
  Rc(33, 51, 37, 52, MET[3]); Rc(34, 51, 36, 51, MET[4])
  -- pied de lit, plus bas
  Rc(91, 62, 94, 96, MET[2]); Rc(91, 62, 91, 96, MET[3]); Rc(94, 62, 94, 96, MET[1])
  Rc(91, 60, 94, 61, MET[3]); Rc(92, 60, 93, 60, MET[4])
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(38, 60, 94, 96, 3)
end

-- bureau de melamine (case (7,2) : x 224..255, y 64..95) -----------------
local DESK = { C("5e4a31"), C("7f6645"), C("9c8158"), C("b39868"), C("c8ae7e") }
R.cur = "desk"
do
  local X0, Y0 = 220, 50
  local cv = px.canvas(40, 48)                   -- x 220..259, y 50..97
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  -- plateau, chant
  Rc(220, 60, 259, 73, DESK[4]); Rc(220, 60, 259, 60, DESK[5]); Rc(220, 60, 220, 73, DESK[5]); Rc(259, 61, 259, 73, DESK[3])
  for _, y in ipairs({ 64, 69 }) do Rc(224, y, 236, y, DESK[3]) end    -- faux veinage du decor bois
  Rc(242, 66, 256, 66, DESK[3])
  Rc(220, 74, 259, 76, DESK[2]); Rc(220, 74, 259, 74, DESK[3])
  -- caisson a tiroirs a droite, pied a gauche, tabouret range dessous
  Rc(236, 77, 259, 94, DESK[3]); Rc(236, 77, 236, 94, DESK[4]); Rc(259, 77, 259, 94, DESK[2])
  Rc(237, 83, 258, 83, DESK[1]); Rc(237, 89, 258, 89, DESK[1])
  Rc(245, 79, 249, 80, DESK[1]); Rc(245, 85, 249, 86, DESK[1]); Rc(245, 91, 249, 92, DESK[1])   -- poignees
  Rc(238, 90, 243, 94, DESK[2])                   -- tiroir du bas mal ferme
  Rc(236, 95, 259, 96, DESK[1])
  Rc(221, 77, 223, 96, DESK[3]); Rc(223, 77, 223, 96, DESK[2])
  local STOOL = { C("4a3f36"), C("6a5a4a"), C("877360") }
  Rc(225, 84, 234, 87, STOOL[3]); Rc(225, 84, 234, 84, C("a28b73")); Rc(225, 87, 234, 87, STOOL[2])
  Rc(226, 88, 227, 96, STOOL[2]); Rc(232, 88, 233, 96, STOOL[1])
  -- lampe de bureau a bras articule (a gauche), tasse (a droite)
  local LAMP = { C("2c3a3a"), C("3f5452"), C("5a7572"), C("7e9a96") }
  Rc(223, 68, 230, 71, LAMP[2]); Rc(223, 68, 230, 68, LAMP[3])            -- socle
  Rc(226, 59, 227, 67, LAMP[1]); Rc(227, 59, 227, 67, LAMP[3])            -- bras
  Rc(228, 53, 229, 59, LAMP[1])
  Rc(229, 51, 236, 56, LAMP[3]); Rc(229, 51, 236, 51, LAMP[4]); Rc(230, 56, 236, 56, LAMP[1])   -- abat-jour
  Rc(232, 57, 235, 57, C("f2e6b0"))                                        -- ampoule
  Rc(250, 61, 254, 67, C("e9e3d2")); Rc(250, 61, 254, 61, C("f7f3ea")); Rc(254, 62, 254, 67, C("c9c2b0"))  -- tasse
  Rc(251, 62, 253, 62, C("4a3524")); Rc(255, 63, 256, 65, C("e9e3d2"))
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(220, 62, 259, 96, 3)
  -- cernes de tasse sur le plateau
  R:dput(243, 70, DESK[3]); R:dput(244, 71, DESK[3]); R:dput(246, 71, DESK[3]); R:dput(247, 70, DESK[3])
end

-- a plat : carton aplati, boulette de papier, poussiere --------------------
R.cur = "flat"
do
  local BOX = { C("7d5a35"), C("a27b4a"), C("bb925c"), C("cfaa72") }
  local x0, y0, x1, y1 = 234, 138, 276, 158
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, BOX[3]); R:drect(x0, y0, x1, y0, BOX[4]); R:drect(x1, y0, x1, y1, BOX[2]); R:drect(x0, y1, x1, y1, BOX[2])
  R:drect(x0 + 14, y0, x0 + 14, y1, BOX[2]); R:drect(x0 + 15, y0, x0 + 15, y1, BOX[4])     -- pli
  R:drect(x0, y0 + 9, x1, y0 + 9, BOX[2])
  R:drect(x0 + 20, y0 + 3, x0 + 28, y0 + 3, BOX[1]); R:drect(x0 + 20, y0 + 5, x0 + 25, y0 + 5, BOX[1])
  R:shade(R.shadow, x0 + 2, y1 + 2, x1 + 2, y1 + 2); R:shade(R.shadow, x1 + 2, y0 + 2, x1 + 2, y1 + 2)
  -- boulette de papier froisse
  R:stamp(118, 140, { ".ooo.", "oWwWo", "oWWwo", ".ooo." }, { o = C("8f887a"), W = C("f1ede2"), w = C("cfc9ba") })
  R:shade(R.shadow, 119, 144, 123, 144)
  K.dust({ { 40, 176 }, { 270, 110 }, { 110, 108 }, { 60, 140 } })
end

-- ombres des murs, porte (on apercoit le parquet de l'entree) -------------
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = C("d8d1bf"), postLt = C("e6e0d0"), postDk = C("aea694"),
  dark = C("2c2622"), dark2 = C("211c19"),
  outside = function(x, y, k)
    if k == 0 then return C("2c2622") end
    if y % 8 == 7 or (x + (y // 8) * 23) % 52 == 0 then return P.fSeam end
    return (k == 1) and P.fB or P.fA
  end,
})

R:finish({
  sunK = 1.05,
  furniture = {
    { name = "bed", kind = Tl.BareBed, tol = 6 },
    { name = "desk", kind = Tl.StudyDesk, tol = 6 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat" },
  taps = { { "deskPickup", "desk" } },
  free = { "spawn" },
  zooms = {
    { "lit", 20, 30, 110, 90 },
    { "bureau", 190, 30, 120, 90 },
    { "fenetre", 100, 0, 200, 60 },
    { "porte", 110, 120, 140, 104 },
  },
})
end)
