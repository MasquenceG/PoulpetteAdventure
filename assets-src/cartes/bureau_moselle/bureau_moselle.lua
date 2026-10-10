-- @livrable
-- Bureau de la maison de chatChoux et Choupisson (Est de la Moselle
-- frontaliere). Vrai pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre bureau_moselle
--
-- 448x320 : 14x10 cases de 32. Le bureau partage de deux personnes tres
-- differentes (brief §6 : B01..B24 et trois oeufs) : a gauche le poste de
-- Choupisson (tour noire a LED violettes, post-its partout, cables emmeles),
-- a droite celui de chatChoux (portable gris, formules, cables etiquetes).
-- Plus sombre et plus froid que le reste de la maison : mur bleu-gris
-- profond, noyer, store a demi baisse a l'ouest, lueurs d'ecran au sol.
-- Grand bureau (3..10, 1..2). Aucun cube, aucun personnage vert : le PC de
-- DLR n'a aucun lien avec le portable gris.
--
-- Teintes comptees par scripts/smoke_moselle.mjs (bureau) : #15171a (tour et
-- ecran) et #8a9096 (portable) en aplats de base, plus de 100 px chacun
-- (controle au build). Le contour reste brun-prune.
--
-- Grille recalculee comme BureauMoselleInterior (MoselleInterieurs.ts),
-- comparee a grille_bureau_moselle.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts bureauMoselle > assets-src/cartes/bureau_moselle/grille_bureau_moselle.json"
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
local R = I.room(px, { id = "bureauMoselle", file = "bureau_moselle", TW = 14, TH = 10, dir = DIR })
local TW, TH, T, W = R.TW, R.TH, R.T, R.W
R:fillBorder(function() return Tl.WallWhite end, Tl.Floor)
R:set(7, TH - 1, Tl.Exit)
for y = 1, 2 do for x = 3, 10 do R:set(x, y, Tl.StudyDesk) end end
local function c(tx, ty) return { (tx + 0.5) * T, (ty + 0.5) * T } end
R:checkGrid({ spawn = c(7, 8), towerPc = { 4.5 * T, 1.5 * T }, laptop = { 8.5 * T, 1.5 * T }, from_couloirMoselle = c(7, 8) })

local d = I.pen(R)
local function obj(x0, y0, x1, y1, fn, line) local ln = LINE; if line == false then ln = nil end; return I.objAt(R, x0, y0, x1, y1, ln, fn) end
local BLACK, LAPTOP = C("15171a"), C("8a9096")          -- aplats comptes par les tests
local VIO = { C("4a2a7a"), C("6a3ab0"), C("9a6ae0"), C("c8a8f6") }

-- ------------------------------------------------------------------ B24 murs bleu-gris profond, plinthes et cimaise foncees
H.walls(R, {
  paint = { C("46525e"), C("505d6a"), C("5b6977"), C("687786") }, lower = { C("3e4955"), C("46525e") },
  rail = { C("2e2622"), C("4a3a2e"), C("6a5442") }, plinth = { C("2e2622"), C("4a3a2e"), C("5e4a3a") },
  side = { C("54616e"), C("5e6c7a") }, sideLower = { C("434e5a"), C("4b5763") },
  bottom = { C("3e4955"), C("54606c"), C("606c78") },
})

-- ------------------------------------------------------------------ sol : parquet de noyer
local floor = H.parquet(R, { seed = 7501, tones = { C("6e4a34"), C("684530"), C("74503a"), C("634230") },
  joint = C("48301f"), grain = C("5e3e2c"), lt = C("7c5640"), knot = C("402a1c") })
R:paintFloor(function(x, y) return floor(x, y) end)

-- ================================================================== MUR NORD
R.cur = "wall_decor"
-- B19 etageres flottantes : six livres, petite plante, mini fusee
do
  for _, sy in ipairs({ 13, 25 }) do d.h(36, 92, sy, LINE); d.h(36, 92, sy - 1, C("6a4a32")); R:shade(R.wallShadow, 37, sy + 1, 93, sy + 1) end
  H.books(d, 38, 11, { { 3, 8, P.apple[3], P.cream[4] }, { 2, 7, C("3a6a9a") }, { 3, 9, P.mustard[3] }, { 2, 6, P.teal[3] }, { 3, 8, VIO[3] }, { 2, 7, P.cream[3] } })
  H.pottedPlant(d, 62, 11, { pot = P.cream, r = 3 })
  obj(80, 2, 86, 11, function(o) o.r(82, 3, 84, 9, P.grey[4]); o.p(83, 2, P.apple[3]); o.p(81, 9, P.grey[2]); o.p(85, 9, P.grey[2]); o.p(83, 6, C("6fb0d0")); o.p(83, 10, C("f2a040")) end)
  -- deuxieme etagere : boites de rangement et un cadre
  obj(40, 17, 50, 23, function(o) o.r(40, 17, 50, 23, C("c8b896")); o.h(40, 50, 17, C("ddd0b0")); o.r(44, 19, 46, 20, C("8a8478")) end)
  obj(53, 18, 63, 23, function(o) o.r(53, 18, 63, 23, P.teal[2]); o.h(53, 63, 18, P.teal[3]) end)
  I.frame(R, 70, 15, 84, 23, { line = LINE, frame = { P.anth[1], P.anth[2], P.anth[3] }, border = 1, paint = H.scenes.mer })
end
-- B16 carte du voyage : aplats creme sur mer pale, six epingles reliees par un fil, la derniere est une etoile
do
  local x0, x1, y0, y1 = 112, 222, 3, 25
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE); d.r(x0, y0, x1, y1, C("bcd8e0"))
  -- continent (forme libre) et cotes
  for y = y0 + 1, y1 - 1 do for x = x0 + 1, x1 - 1 do
    local u, v = (x - x0) / (x1 - x0), (y - y0) / (y1 - y0)
    local land = (u > 0.12 and v > 0.18 and (u - 0.55) ^ 2 * 1.4 + (v - 0.55) ^ 2 < 0.2 + 0.05 * math.sin(u * 17) * math.cos(v * 11))
    if (u - 0.82) ^ 2 + (v - 0.9) ^ 2 < 0.02 then land = true end      -- une ile au sud
    if land then d.p(x, y, ((x + y) % 9 == 0) and C("e0d4b4") or C("ece2c6")) end
  end end
  -- six epingles reliees par un fil rouge, l'etoile = le foyer
  local pins = { { 138, 8 }, { 162, 12 }, { 176, 10 }, { 168, 15 }, { 196, 22 }, { 186, 13 } }
  for k = 1, #pins - 1 do d.l(pins[k][1], pins[k][2], pins[k + 1][1], pins[k + 1][2], C("c46a4a")) end
  for k = 1, #pins - 1 do d.p(pins[k][1], pins[k][2], C("d42a24")); d.p(pins[k][1], pins[k][2] - 1, C("f06a5a")) end
  local s = pins[#pins]
  d.s(s[1] - 2, s[2] - 2, { "..g..", ".ggg.", "ggggg", ".g.g." }, { g = P.gold[3] })
  R:shade(R.wallShadow, x1 + 2, y0, x1 + 2, y1 + 2)
end
-- B17 deux diplomes encadres (parchemin creme, sceau rouge, ruban bleu) ; Oe1 post-it jaune coche vert
do
  for k, fx in ipairs({ 290, 320 }) do
    I.frame(R, fx, 4, fx + 26, 24, { line = LINE, frame = { C("2e2622"), C("4a3a2e"), C("6a5442") }, border = 2,
      paint = function(o, a, b, cc, dd)
        o.r(a, b, cc, dd, C("f2e6c4")); o.h(a + 3, cc - 3, b + 2, C("8a7a5a")); o.h(a + 6, cc - 6, b + 4, C("b8a888"))
        for y = b + 7, dd - 6, 2 do o.h(a + 3, cc - 3, y, C("cfc0a0")) end
        o.e(cc - 4, dd - 3, 2, 2, C("c43a2e")); o.l(cc - 5, dd - 1, cc - 6, dd + 1, C("3a6aa8")); o.l(cc - 3, dd - 1, cc - 2, dd + 1, C("3a6aa8"))
      end })
  end
  d.r(311, 3, 317, 9, C("f4e27a")); d.p(312, 6, C("3a9a3a")); d.p(313, 7, C("3a9a3a")); d.p(314, 6, C("3a9a3a")); d.p(315, 5, C("3a9a3a")); d.p(316, 4, C("3a9a3a"))
end
-- B18 petit tableau blanc : formules, schema de bras robotique, petit robot dessine
do
  local x0, x1, y0, y1 = 356, 412, 4, 25
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE); d.r(x0, y0, x1, y1, C("b8bcc0")); d.r(x0 + 1, y0 + 1, x1 - 1, y1 - 2, C("eef0f0"))
  R:text(x0 + 3, y0 + 3, "X=2", C("3a5a9a"))
  d.h(x0 + 3, x0 + 18, y0 + 11, C("3a5a9a")); d.h(x0 + 3, x0 + 14, y0 + 14, C("6a7a9a"))
  -- bras robotique : socle, deux segments, pince
  d.r(x0 + 26, y1 - 5, x0 + 32, y1 - 3, C("c43a2e")); d.l(x0 + 29, y1 - 5, x0 + 33, y0 + 8, C("c43a2e")); d.l(x0 + 33, y0 + 8, x0 + 41, y0 + 5, C("c43a2e"))
  d.e(x0 + 33, y0 + 8, 1, 1, C("3a5a9a")); d.p(x0 + 42, y0 + 4, C("c43a2e")); d.p(x0 + 42, y0 + 6, C("c43a2e"))
  -- petit robot dessine
  d.r(x0 + 46, y0 + 9, x0 + 51, y0 + 13, C("3a8a4a")); d.p(x0 + 47, y0 + 11, C("3a8a4a")); d.r(x0 + 47, y0 + 14, x0 + 50, y0 + 17, C("3a8a4a"))
  d.r(x0 + 47, y0 + 10, x0 + 50, y0 + 12, C("eef0f0")); d.p(x0 + 47, y0 + 11, C("3a8a4a")); d.p(x0 + 50, y0 + 11, C("3a8a4a"))
  d.h(x0 + 2, x1 - 2, y1 - 1, C("7a8086"))
  d.r(x0 + 8, y1 - 1, x0 + 12, y1, C("3a5a9a")); d.r(x0 + 15, y1 - 1, x0 + 19, y1, C("c43a2e"))
end

-- ================================================================== MUR OUEST : B20 fenetre a store venitien a demi baisse
do
  local y0, y1, x0, x1 = 132, 251, 4, 21
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE); d.r(x0, y0, x1, y1, C("e6e2d6"))
  for y = y0 + 2, y1 - 2 do for x = x0 + 2, x1 - 2 do
    local h = x1 - 2 - x
    d.p(x, y, (h >= 9) and P.sky[3] or ((h >= 4) and P.sky[2] or P.sky[1]))
  end end
  -- store : lames horizontales sur le haut de la fenetre (cote haut du mur, a gauche)
  for y = y0 + 2, y1 - 2 do for x = x0 + 2, x0 + 10 do d.p(x, y, ((y % 3) == 0) and C("a8a498") or C("d6d2c6")) end end
  d.v(x0 + 11, y0 + 1, y1 - 1, C("8a867a"))
  d.v(x0 + 6, y0 + 1, y1 - 1, C("b8b4a8"))
  -- soleil dore qui rase le plancher en lames (le store decoupe la lumiere)
  for x = R.FX0, R.FX0 + 110 do
    local s = (x - R.FX0) * 0.5
    for y = math.floor(y0 + 6 + s), math.floor(y1 - 6 + s) do
      if (y - math.floor(s)) % 6 < 4 then R.sun[y * W + x] = true end
    end
  end
  -- radiateur sombre sous la fenetre
  obj(24, 150, 29, 232, function(o) o.r(24, 150, 29, 232, C("6c7884")); for y = 152, 230, 4 do o.h(24, 29, y, C("54606c")) end; o.v(24, 150, 232, C("808c98")) end)
end

-- ================================================================== A PLAT : tapis, cables et multiprise, mini Kehrbot
R.cur = "flat"
-- B21 tapis anthracite et gris-bleu sous la zone des chaises, loin du depart
I.rug(R, 128, 128, 319, 220, {
  base = C("3a4048"), border = { C("2a2e34"), C("6a7a8a") },
  motif = function(x, y, u, v, w, h)
    if (u >= 6 and u <= 8) or (u >= w - 8 and u <= w - 6) then return C("5a6a7a") end
    if u > 10 and u < w - 10 and v > 4 and v < h - 4 then
      -- tissage a chevrons gris-bleu
      local a = (u + math.abs((v % 16) - 8)) % 12
      if a == 0 then return C("4e5a68") end
      if a == 1 then return C("444c56") end
    end
    return nil
  end,
})
-- B22 cables au sol vers la multiprise (voyant rouge) ; B13 cables emmeles a gauche, etiquetes a droite
do
  d.l(150, 97, 146, 116, C("1e2024")); d.l(146, 116, 152, 126, C("1e2024")); d.l(158, 97, 154, 108, C("1e2024")); d.l(154, 108, 160, 118, C("1e2024")); d.l(160, 118, 152, 126, C("1e2024"))
  d.l(165, 97, 170, 110, C("2a2c30")); d.l(170, 110, 156, 124, C("2a2c30"))
  obj(140, 124, 168, 132, function(o) o.r(140, 125, 168, 131, C("e6e2d6")); o.h(140, 168, 125, P.white); for x = 146, 164, 6 do o.r(x, 127, x + 2, 129, C("3a3a3a")) end; o.p(142, 128, C("e83a2a")) end)
  -- cote chatChoux : deux cables bien ranges, pastilles de couleur
  d.l(300, 97, 300, 112, C("1e2024")); d.l(306, 97, 306, 112, C("1e2024"))
  d.p(300, 103, P.apple[3]); d.p(306, 103, C("4a8a4a")); d.p(300, 108, P.mustard[3]); d.p(306, 108, C("3a6aa8"))
end
-- Oe2 mini Kehrbot en veille sous le bureau, cote chatChoux : paupieres closes, petit « z »
obj(262, 99, 277, 112, function(o)
  o.e(269, 106, 7, 5, P.grey[3]); o.e(268, 105, 5, 3, P.grey[4]); o.h(263, 276, 109, P.grey[2])
  o.h(266, 267, 106, C("3a3a3e")); o.h(271, 272, 106, C("3a3a3e"))   -- yeux fermes
  o.p(275, 101, C("8a9aa8")); o.p(276, 100, C("8a9aa8")); o.p(275, 99, C("8a9aa8")); o.p(276, 99, C("8a9aa8"))
end)
-- lueurs d'ecran au sol : violet sous le poste de Choupisson, blanc froid sous celui de chatChoux
do
  local mv = R:tintMask(function(p, cc) return I.mix(p, cc, "8a5ad0", 0.22) end)
  R:ellipseMask(mv, 140, 106, 40, 14)
  local mc = R:tintMask(function(p, cc) return I.mix(p, cc, "c8dce8", 0.16) end)
  R:ellipseMask(mc, 272, 104, 30, 11)
end

-- ================================================================== GRAND BUREAU (3..10, 1..2), et ce qui est pose dessus
R.cur = "desk"
do
  local WN = { C("4e3424"), C("6a4630"), C("8a5c3c"), C("a8744c") }
  -- B15 chaises poussees sous le bureau : seuls les dossiers depassent (dessinees d'abord, derriere le plateau)
  obj(96, 30, 351, 98, function(o)
    -- plateau de noyer, bord avant use, deux passe-cables ronds
    o.r(96, 30, 351, 86, WN[3]); o.h(96, 351, 30, WN[4]); o.v(96, 30, 86, WN[4])
    for y = 36, 84, 7 do for x = 97, 350 do if hash(x // 13, y, 7601) < 0.3 then o.p(x, y, WN[2]) end end end
    o.h(96, 351, 86, C("b08058")); o.h(96, 351, 87, WN[1])
    for x = 98, 350, 11 do if hash(x, 1, 7602) < 0.5 then o.p(x, 86, WN[4]) end end
    o.e(132, 82, 2, 1, WN[1]); o.e(316, 82, 2, 1, WN[1])
    -- facade : deux caissons a tiroirs aux extremites, ouverture au milieu
    o.r(96, 88, 351, 96, WN[2])
    o.r(100, 88, 122, 96, WN[3]); o.r(325, 88, 347, 96, WN[3])
    o.h(108, 114, 91, C("c8b896")); o.h(333, 339, 91, C("c8b896"))
    o.r(124, 88, 323, 96, WN[1])
  end)
  -- dossiers des chaises : chaise gamer noire et violette, chaise de bois a assise grise
  obj(134, 84, 160, 104, function(o)
    o.r(136, 86, 158, 104, C("1e2026")); o.v(136, 86, 104, C("34363e")); o.r(140, 90, 154, 100, VIO[2]); o.h(140, 154, 90, VIO[3])
    o.r(142, 84, 152, 86, C("1e2026")); o.p(147, 95, VIO[4])
  end)
  obj(280, 86, 302, 102, function(o)
    o.r(281, 86, 301, 89, C("a8744c")); o.h(281, 301, 86, C("c08a5c"))
    for x = 283, 299, 4 do o.v(x, 90, 101, C("8a5c3c")) end
    o.v(281, 86, 102, C("8a5c3c")); o.v(301, 86, 102, C("6a4630")); o.r(283, 100, 299, 102, C("8a9aa4"))
  end)

  -- ---------- poste de Choupisson (moitie gauche)
  -- B03 grand ecran noir : fond d'ecran violet-bleu, fenetre de jeu generique (barre de statut, paysage a facettes)
  obj(114, 18, 150, 60, function(o)
    o.r(114, 18, 150, 50, BLACK)
    for y = 20, 48 do for x = 116, 148 do
      local t = (y - 20) / 28
      o.p(x, y, (t < 0.35) and C("3a2a7a") or ((t < 0.7) and C("4a3a9a") or C("5a4ab0")))
    end end
    -- fenetre de jeu : barre de statut, ciel, collines a facettes
    o.r(120, 24, 144, 44, C("2a2a3a")); o.r(121, 25, 143, 26, C("6ad0a0")); o.p(140, 25, P.apple[3]); o.p(142, 25, C("f2d24a"))
    o.r(121, 27, 143, 43, C("f2b880"))
    for x = 121, 143 do
      local hh = 35 + math.floor(math.abs(((x - 121) % 10) - 5) * 0.8)
      for y = hh, 43 do o.p(x, y, ((x // 5) % 2 == 0) and C("5a8a6a") or C("43704f")) end
    end
    o.e(138, 31, 2, 2, C("fff0c0"))
    o.r(129, 51, 135, 56, BLACK); o.r(124, 57, 140, 60, BLACK); o.h(124, 140, 57, C("2a2c30"))
    o.p(147, 48, C("6ad0e0"))
  end)
  -- B05 casque audio accroche au bord gauche de l'ecran, cable qui pend
  obj(106, 22, 118, 46, function(o)
    o.l(108, 30, 112, 22, C("2a2c30")); o.l(112, 22, 117, 24, C("2a2c30"))
    o.e(108, 34, 3, 4, C("2a2c30")); o.e(108, 34, 1, 2, VIO[2])
    o.l(108, 38, 110, 46, C("3a3c44"))
  end)
  -- B06 cinq post-its autour de l'ecran (jaune, rose, vert), un avec six points (le mot de passe oublie)
  local posts = { { 116, 14, C("f4e27a") }, { 145, 14, C("f2a9b8") }, { 108, 48, C("a8dca0") }, { 148, 40, C("f4e27a") }, { 125, 12, C("a8dca0") } }
  for k, pi in ipairs(posts) do
    d.r(pi[1], pi[2], pi[1] + 5, pi[2] + 5, pi[3]); d.v(pi[1] + 5, pi[2] + 1, pi[2] + 5, C("c8c0a0"))
    if k == 1 then for j = 0, 2 do d.p(pi[1] + 1 + j * 2, pi[2] + 2, LINE); d.p(pi[1] + 1 + j * 2, pi[2] + 4, LINE) end
    else d.h(pi[1] + 1, pi[1] + 4, pi[2] + 2, C("8a8478")) end
  end
  -- B02 tour PC noire : verre trempe, trois ventilateurs a LED violettes et cyan ; Oe3 autocollant tricolore
  obj(152, 14, 170, 66, function(o)
    o.r(152, 14, 170, 66, BLACK); o.h(152, 170, 14, C("2a2c32")); o.v(170, 15, 66, C("0c0d0f"))
    o.r(155, 18, 165, 62, C("1e1a2a"))
    for k, fy in ipairs({ 24, 37, 50 }) do
      local col = (k == 2) and C("4ad8e8") or VIO[3]
      for a = 0, 11 do local t = a / 12 * math.pi * 2; o.p(160 + math.floor(math.cos(t) * 4 + 0.5), fy + math.floor(math.sin(t) * 4 + 0.5), col) end
      o.e(160, fy, 1, 1, C("3a3450"))
    end
    o.v(155, 18, 62, VIO[2])
    o.p(167, 18, C("4ad8e8")); o.r(167, 21, 168, 22, C("3a3c44"))
    o.r(166, 56, 168, 56, C("d63a34")); o.r(166, 57, 168, 57, P.white); o.r(166, 58, 168, 58, C("5ab0e0"))
  end)
  -- B04 clavier mecanique retroeclaire et grand tapis de souris (trois teintes)
  obj(112, 62, 206, 82, function(o)
    o.r(112, 64, 206, 82, C("2a2a44")); o.h(112, 206, 64, C("3a3a5a")); o.r(116, 66, 202, 80, C("343454")); o.h(112, 206, 82, VIO[1])
    o.r(118, 68, 170, 78, BLACK)
    for y = 69, 77, 3 do for x = 119, 169, 3 do o.p(x, y, C("3a3c44")); o.p(x + 1, y, ((x + y) % 4 == 0) and VIO[3] or C("4ad8e8")) end end
    o.e(190, 72, 3, 4, C("2a2c30")); o.p(189, 70, VIO[3])
  end)
  -- B07 deux mugs depareilles et une canette (une tasse renversee)
  H.mug(d, 180, 60, P.apple, false)
  obj(188, 54, 193, 61, function(o) o.r(188, 54, 192, 61, C("4ad8e8")); o.r(188, 54, 192, 55, C("c8ced2")); o.v(188, 56, 61, C("8af0f8")) end)
  obj(198, 52, 210, 60, function(o) o.r(198, 55, 204, 59, P.cream[4]); o.p(205, 57, P.cream[2]); o.e(208, 58, 2, 1, C("6a3a1a")) end)

  -- ---------- poste de chatChoux (moitie droite)
  -- B08 portable gris ouvert : courbe sinus et lignes de code vert pale
  obj(254, 26, 290, 62, function(o)
    o.r(256, 26, 288, 48, LAPTOP); o.h(256, 288, 26, C("a8aeb4"))
    o.r(259, 29, 285, 46, C("1c2a2a"))
    for x = 260, 284 do o.p(x, 34 + math.floor(3 * math.sin((x - 260) * 0.35) + 0.5), C("6ad0e0")) end
    for k = 0, 3 do o.h(260, 266 + (k * 5) % 14, 39 + k * 2, C("a8e0a8")) end
    o.r(254, 49, 290, 60, LAPTOP); o.h(254, 290, 49, C("a8aeb4")); o.h(254, 290, 60, C("6a7076"))
    for y = 51, 56, 2 do for x = 258, 286, 3 do o.p(x, y, C("6a7076")) end end
    o.r(266, 57, 278, 59, C("7a8086"))
  end)
  -- B09 bloc-notes quadrille couvert de formules, crayon a papier, regle plate
  obj(294, 60, 326, 84, function(o)
    o.r(294, 62, 316, 84, C("f6f4ea")); for x = 296, 315, 3 do o.v(x, 63, 83, C("dce4ea")) end; for y = 64, 83, 3 do o.h(295, 315, y, C("dce4ea")) end
    o.h(297, 309, 66, C("3a5a9a")); o.h(297, 312, 70, C("3a5a9a")); o.h(297, 305, 74, C("3a5a9a")); o.e(310, 78, 3, 2, C("3a5a9a")); o.h(298, 304, 80, C("c43a2e"))
    o.l(318, 62, 322, 82, C("e8c64a")); o.p(322, 82, C("3a3a3a")); o.p(318, 62, C("e88a8a"))
    o.r(324, 60, 326, 84, C("c8ced2"))
  end)
  -- B10 pot a crayons ranges par couleur, lampe flexible ; B12 badge « DLR » au cordon bleu
  obj(220, 34, 232, 64, function(o)
    o.r(220, 52, 228, 64, P.anth[3]); o.h(220, 228, 52, P.anth[4])
    local cols = { P.apple[3], P.mustard[3], C("4a8a4a"), C("3a6aa8"), VIO[3] }
    for k, col in ipairs(cols) do o.v(220 + k + (k > 2 and 1 or 0), 45 + k % 2, 51, col) end
  end)
  obj(232, 10, 252, 64, function(o)
    o.r(234, 60, 242, 64, P.anth[2]); o.l(238, 60, 236, 34, P.anth[2]); o.l(236, 34, 246, 18, P.anth[2])
    o.e(247, 16, 5, 3, P.anth[3]); o.h(243, 251, 18, C("f6e8b8"))
  end)
  do -- badge : carte blanche, lettres « DLR » 3x5, cordon bleu
    d.l(237, 36, 241, 44, C("3a6aa8")); d.l(237, 36, 235, 44, C("3a6aa8"))
    d.r(232, 44, 246, 54, LINE); d.r(233, 45, 245, 53, P.white); d.h(233, 245, 45, C("3a6aa8"))
    R:text(234, 47, "DLR", C("2a3a5a"))
  end
  -- B11 petit robot gris imprime en 3D, a cote du portable
  H.robot(d, 245, 74)
  -- B14 gourde isotherme turquoise sombre et petit verre d'eau
  obj(296, 34, 304, 58, function(o) o.r(297, 38, 303, 58, P.teal[2]); o.v(297, 38, 58, P.teal[3]); o.r(298, 34, 302, 37, P.anth[2]); o.h(297, 303, 50, P.teal[1]) end)
  obj(307, 46, 312, 56, function(o) o.r(307, 46, 312, 56, P.glass[2]); o.r(307, 50, 312, 56, C("b8dce6")); o.v(307, 47, 55, P.white) end)
  -- B23 cadre photo sepia pose sur le bureau, a droite
  obj(330, 34, 346, 56, function(o)
    o.r(330, 34, 346, 54, P.gold[2]); o.h(330, 346, 34, P.gold[4]); o.v(346, 35, 54, P.gold[1])
    o.r(332, 36, 344, 52, P.sepia[3]); o.r(332, 36, 344, 39, P.sepia[4])
    I.couple(o, 332, 38, 344, 52, { skin1 = P.sepia[4], skin2 = C("d9bf92"), shirt1 = P.sepia[1], shirt2 = P.sepia[2], lean = 1 })
    o.l(340, 55, 343, 56, P.gold[1])
  end)
  R:castShadow(96, 30, 351, 98, 3)
end

-- ------------------------------------------------------------------ ombres, porte
R:wallShadows()
R.cur = "door_decor"
R:southDoor({
  tx = 7, line = LINE, post = C("4a3a2e"), postLt = C("6a5442"), postDk = C("2e2622"),
  dark = C("2a2628"), dark2 = C("201c1e"),
  outside = function(x, y, k)
    if k == 0 then return C("2a2628") end
    return ((x // 6) % 2 == 0) and C("2a5c6a") or C("22505e")
  end,
})

R:finish({
  sunK = 1.12, shadeK = 0.84, shade2K = 0.74,
  furniture = { { name = "desk", kind = Tl.StudyDesk, over = 14, overWall = true } },
  wallDecor = { "wall_decor", "door_decor" },
  flat = { "flat" },
  taps = { { "towerPc", "desk" }, { "laptop", "desk" } },
  free = { "spawn", "from_couloirMoselle" },
  forbid = H.forbid(),
  zooms = {
    { "choupisson", 90, 0, 140, 140 },
    { "chatchoux", 210, 0, 160, 120 },
    { "mur", 0, 0, 448, 40 },
    { "sol", 100, 90, 240, 150 },
  },
})
-- les deux aplats comptes par smoke_moselle.mjs
do
  local img = px.loadImage(app.params.out .. "/map_bureau_moselle.png")
  local nb, ng = 0, 0
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    local v = img:getPixel(x, y)
    if v == BLACK then nb = nb + 1 elseif v == LAPTOP then ng = ng + 1 end
  end end
  if nb <= 100 or ng <= 100 then error(string.format("aplats du bureau insuffisants : #15171a %d px, #8a9096 %d px", nb, ng), 0) end
  print(string.format("[ok] aplats comptes par les tests : #15171a %d px, #8a9096 %d px", nb, ng))
end
end)
