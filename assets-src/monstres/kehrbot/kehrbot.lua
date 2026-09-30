-- Kehrbot : aspirobot de labo emballe, monstre de DLR (GAME_DESIGN.md,
-- section 2). Poursuite simple, lent mais tenace ; chatouille, il « se met
-- en veille » avec un petit bip triste.
--
--   .\ase.ps1 lua assets-src\monstres\kehrbot\kehrbot.lua --out assets-src\monstres\kehrbot
--   (ECRASE monster_kehrbot.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (30/09/2026), pas de fiche modele. Un disque plat
-- d'aspirobot vu de trois-quarts : dessus gris clair (#d5dadd, la teinte du
-- placeholder : le test de fumee la compte a l'ecran) cercle d'un anneau
-- vert menthe, petite tourelle de lidar posee un peu en arriere, voyant vert
-- (#43d15e) ; tranche gris fonce avec une visiere sombre ou brillent deux
-- yeux ronds vert menthe, un peu trop ecartes et tournes vers le haut (l'air
-- un peu bete) ; deux brosses laterales orange securite qui depassent aux
-- coins avant et tournent.
--
-- Une seule direction : de face, legerement tourne vers la droite (le moteur
-- fait le miroir quand il va a gauche). 4 frames de glisse
-- (Monster.drawSprite : frameAt(t, 4, 8), frame 1 a l'arret) : les brosses
-- tournent de 30 degres par frame (3 bras : la boucle de 120 degres se
-- referme), le corps vibre d'un pixel natif une frame sur deux.
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_kehrbot.png", 4, 144, 144, 48, 48)). Coordonnees en unites
-- d'affichage (0..48), peintes x3 par px.tracer. Cercle de collision :
-- MONSTER_KINDS.kehrbot 22x22, centre 24, rayon 11 : bas de la tranche sur
-- la ligne 35.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Kehrbot : palette locale (redefinit des lettres pour CE fichier seulement)",
  "z #1f2530    # contour (ardoise tres sombre)",
  "1 #f3f5f4    # coque : lumiere",
  "2 #d5dadd    # coque : base (couleur du placeholder)",
  "3 #a6afb6    # coque : ombre",
  "4 #7a848d    # coque : ombre profonde",
  "5 #5c6670    # tranche : base",
  "6 #454d57    # tranche : ombre",
  "7 #7c8791    # tranche : lumiere",
  "g #5fd3a8    # anneau vert menthe",
  "G #3a9f80    # anneau : ombre",
  "h #a5f0d2    # anneau : lumiere",
  "v #232b36    # visiere",
  "V #3f4d5e    # visiere : reflet",
  "e #8ff5cf    # yeux vert menthe",
  "L #43d15e    # voyant vert (couleur du placeholder)",
  "l #b8f5c2    # voyant : reflet",
  "b #f08a24    # brosses orange securite",
  "B #b85e14    # brosses : ombre",
  "c #3b3f47    # moyeu des brosses",
  "",
}, "\n")

local CX, CY, RX, RY, H = 24, 20, 16, 7.5, 7.5    -- dessus : ellipse ; tranche de H unites

-- points d'un arc d'ellipse (liste plate), angles en degres (0 = droite, 90 = bas)
local function arc(cx, cy, rx, ry, a0, a1, n, list)
  list = list or {}
  for i = 0, n do
    local a = math.rad(a0 + (a1 - a0) * i / n)
    list[#list + 1] = cx + math.cos(a) * rx
    list[#list + 1] = cy + math.sin(a) * ry
  end
  return list
end

local function buildFrame(f)
  local T = px.tracer(FW, FH, K)
  local dy = f.dy
  local body = function(x, y) return x, y + dy end

  -- ---- brosses laterales (au sol, derriere la coque) : 3 bras qui tournent
  local function brush(hx, hy, a0, dir)
    for k = 0, 2 do
      local a = math.rad(a0 * dir + k * 120)
      local ex, ey = hx + math.cos(a) * 6.2, hy + math.sin(a) * 3.2
      local mx, my = hx + math.cos(a + 0.35 * dir) * 3.4, hy + math.sin(a + 0.35 * dir) * 1.8
      T:stroke({ hx, hy, mx, my, ex, ey }, { 1.5, 1.0 }, "b", { line = "B", t = 1 })
    end
    T:fill({ ell = { hx, hy, 1.4, 0.9 } }, "c")
  end
  brush(12.6, 32.4, f.a, 1)
  brush(35.4, 32.4, f.a, -1)

  T.xf = body
  -- ---- tranche (bumper) : du bord gauche du dessus, par l'arc bas, au bord droit
  local rimPts = { CX - RX, CY }
  arc(CX, CY + H, RX, RY, 180, 0, 36, rimPts)
  rimPts[#rimPts + 1] = CX + RX; rimPts[#rimPts + 1] = CY
  local rim = T:fill({ poly = rimPts, sharp = true }, "5", { line = "z", t = 2 })
  -- lumiere a gauche, ombre a droite
  T:fill({ poly = { 0, 20, 14.5, 20, 12.5, 40, 0, 40 }, sharp = true }, "7", { clip = rim, on = on("5") })
  T:fill({ poly = { 33.5, 20, 48, 20, 48, 40, 35.5, 40 }, sharp = true }, "6", { clip = rim, on = on("5") })

  -- ---- visiere sombre sur l'avant de la tranche
  local visPts = arc(CX, CY + 0.9, RX - 0.4, RY, 150, 30, 24)
  arc(CX, CY + H - 1.0, RX - 0.4, RY, 32, 148, 24, visPts)
  local vis = T:fill({ poly = visPts, sharp = true }, "v", { clip = rim })
  T:stroke(arc(CX, CY + 1.5, RX - 0.8, RY, 142, 120, 6), 0.8, "V", { clip = vis })

  -- ---- dessus : coque gris clair
  T:fill({ ell = { CX, CY, RX, RY } }, "2", { line = "z", t = 2 })
  -- anneau vert menthe pres du bord
  T:fill({ ell = { CX, CY, RX - 1.1, RY - 0.75 } }, "g", { on = on("2") })
  T:fill({ ell = { CX, CY, RX - 2.7, RY - 1.8 } }, "2", { on = on("g") })
  -- lumiere en haut a gauche, ombre en bas a droite
  T:fill({ ell = { CX - 4.6, CY - 2.4, 7.2, 3.2, -8 } }, "1", { on = on("2") })
  T:fill({ ell = { CX + 3.5, CY + 2.6, 11.4, 4.6 } }, "2", { on = on("1") })
  T:fill({ poly = { 26, 28.5, 36.5, 24.5, 40, 20, 40, 30, 26, 30 }, sharp = true }, "3", { on = on("2") })
  T:fill({ poly = { 27, 28.5, 36.5, 25.2, 40, 21.2, 40, 30, 27, 30 }, sharp = true }, "G", { on = on("g") })
  T:stroke(arc(CX, CY, RX - 1.9, RY - 1.3, 196, 244, 8), 0.7, "h", { on = on("g") })

  -- ---- tourelle de lidar, un peu en arriere du centre
  local tx, ty, trx, try, th = 22.6, 16.8, 4.2, 2.1, 2.6
  local turPts = { tx - trx, ty - th }
  arc(tx, ty, trx, try, 180, 0, 18, turPts)
  turPts[#turPts + 1] = tx + trx; turPts[#turPts + 1] = ty - th
  T:fill({ ell = { tx + 0.8, ty + 0.9, trx + 0.6, try + 0.4 } }, "3", { on = on("12") })   -- ombre portee
  local tur = T:fill({ poly = turPts, sharp = true }, "3", { line = "z", t = 2 })
  T:fill({ poly = { tx - trx - 1, ty - th - 1, tx - 1.2, ty - th - 1, tx - 1.8, ty + 3, tx - trx - 1, ty + 3 }, sharp = true }, "2", { clip = tur, on = on("3") })
  T:fill({ poly = { tx + 1.6, ty - th - 1, tx + trx + 1, ty - th - 1, tx + trx + 1, ty + 3, tx + 2.4, ty + 3 }, sharp = true }, "4", { clip = tur, on = on("3") })
  -- fente du lidar (bande sombre sur le flanc)
  T:stroke(arc(tx, ty - 1.3, trx - 0.6, try, 160, 20, 10), 0.9, "v", { clip = tur, on = on("234") })
  T:fill({ ell = { tx, ty - th, trx, try } }, "2", { line = "z", t = 2 })
  T:fill({ ell = { tx - 1.1, ty - th - 0.5, 2.0, 0.9 } }, "1", { on = on("2") })

  -- ---- voyant vert, devant la tourelle a droite
  T:fill({ ell = { 30.2, 19.0, 1.35, 0.95 } }, "L", { line = "z", t = 1 })
  T:fill({ poly = { 29.4, 18.3, 30.2, 18.3, 30.2, 19.0, 29.4, 19.0 }, sharp = true }, "l", { on = on("L") })

  -- ---- visage a diodes dans la visiere : deux yeux ronds vert menthe cales
  -- sur la grille des unites (bloc 3x4, reflet 1x1 en haut a gauche), un peu
  -- trop ecartes, et un petit sourire
  T.xf = nil
  local ey0 = 29 + dy
  for _, ex0 in ipairs({ 18, 27 }) do
    local eye = T:fill({ ell = { ex0 + 1.5, ey0 + 2, 1.55, 2.05 } }, "e")
    T:fill({ poly = { ex0 + 0.5, ey0 + 0.5, ex0 + 1.5, ey0 + 0.5, ex0 + 1.5, ey0 + 1.5, ex0 + 0.5, ey0 + 1.5 }, sharp = true }, "W", { clip = eye })
  end
  T:stroke({ 22.7, ey0 + 2.5, 23.6, ey0 + 3.3, 25.4, ey0 + 3.3, 26.3, ey0 + 2.5 }, 0.85, "e")

  return T.cv
end

local FRAMES = {
  { name = "glisse1", a = 0,  dy = 0 },
  { name = "glisse2", a = 30, dy = -1 / 3 },
  { name = "glisse3", a = 60, dy = 0 },
  { name = "glisse4", a = 90, dy = -1 / 3 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 125, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_kehrbot.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Kehrbot (DLR) : glisse, brosses qui tournent, genere par kehrbot.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight), bas de la tranche ligne 35 (centre 24 + rayon 11).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "glisse", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_kehrbot.pxs")

end)
