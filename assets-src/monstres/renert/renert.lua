-- Renert : le renard du poeme luxembourgeois "De Renert", monstre de
-- Luxembourg-Ville (GAME_DESIGN.md, section 2). Poursuite simple comme le
-- Chat sauvage : il rode en cercle puis trotte vers Poulpette.
--
--   .\ase.ps1 lua assets-src\monstres\renert\renert.lua --out assets-src\monstres\renert
--   (ECRASE monster_renert.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (29/09/2026), pas de fiche modele. Renard roux en
-- version chibi, dans la famille du Chat sauvage (grosse tete de trois-quarts,
-- corps plus petit) mais sans confusion possible avec un chat :
--   * museau allonge et pointu, truffe noire au bout, joues creme ebouriffees ;
--   * grandes oreilles pointues a bout sombre ;
--   * corps allonge (vu de trois-quarts, de profil vers la droite) ;
--   * queue en panache enorme, relevee derriere, bout creme ;
--   * "chaussettes" sombres aux quatre pattes (le signe du renard roux) ;
--   * yeux ronds brillants, sourire en coin : un air malin, jamais mechant.
-- Roux de base = la teinte du placeholder (#d9762b) et creme = #f3e3c3 : le
-- test de fumee compte la teinte de base a l'ecran.
--
-- 4 frames de trot (Monster.drawSprite : frameAt(t, 4, 8) ; frame 1 seule a
-- l'arret) : 1 appui   2 diagonale avant-proche/arriere-loin levee
-- 3 appui   4 l'autre diagonale. Queue qui se balance, tete qui monte et
-- descend d'un pixel. Jamais de clignement (air endormi en jeu).
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_renert.png", 4, 144, 144, 48, 48)). Coordonnees en unites
-- d'affichage (0..48), peintes x3 par px.tracer. Cercle de collision :
-- MONSTER_KINDS.renert 24x22, rayon 12 (Monster.update : max(w, h) / 2) :
-- pattes sur la ligne 36.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local LINE = { line = "z", t = 2 }
local LOUT = { line = "z", t = 2, lineOuter = true }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "z #2b1a14    # contour (brun tres sombre)",
  "1 #f29d4f    # roux : lumiere",
  "2 #d9762b    # roux : base (couleur du placeholder)",
  "3 #b3591f    # roux : ombre",
  "4 #86401a    # roux : ombre profonde",
  "5 #fdf6e6    # creme : lumiere",
  "6 #f3e3c3    # creme : base (placeholder)",
  "7 #d6bf97    # creme : ombre",
  "8 #3a2620    # chaussettes, bout des oreilles",
  "9 #5b3b2c    # chaussettes : lumiere",
  "",
}, "\n")

local function buildFrame(f)
  -- tout decale d'une unite a gauche : museau et queue a egale distance des bords
  local T = px.tracer(FW, FH, K, { ox = -K })
  local bdy = f.bdy
  local bodyXf = function(x, y) return x, y + bdy end
  -- tete un peu agrandie autour du cou (chibi, comme le Chat sauvage)
  local HS = 1.1
  local headXf = function(x, y) return 31 + (x - 31) * HS, 24 + (y - 24) * HS + bdy + f.hdy end

  -- ---- une patte : fut arrondi, chaussette sombre en bas
  -- sw : balancement du pied (+ = vers l'avant)
  local function leg(x, top, lift, far, sw)
    T.xf = nil
    local y = 36 - lift
    local sx = sw or 0
    local col, sock = far and "3" or "2", far and "8" or "9"
    local m = T:fill({ x - 1.6, top + bdy, x + 1.6, top + bdy, x + 1.7 + sx, y - 2.0, x + 2.3 + sx, y - 0.6, "c",
      x + 1.8 + sx, y, "c", x - 1.6 + sx, y, "c", x - 1.8 + sx, y - 1.4 }, col, LINE)
    T:fill({ poly = { x - 4, y - 3.0, x + 4, y - 3.4, x + 4, y + 1, x - 4, y + 1 }, sharp = true }, sock, { clip = m, on = on("23") })
    if not far then T:stroke({ x - 0.6 + sx, y - 2.6, x - 0.4 + sx, y - 1.2 }, 0.8, "8", { clip = m, on = on("9") }) end
    -- orteils
    T:stroke({ x + 0.4 + sx, y - 0.9, x + 0.4 + sx, y }, 0.7, "z", { clip = m })
    return m
  end
  -- pattes du cote cache (plus sombres)
  leg(21.2, 29, f.lift.bf or 0, true, f.sw.bf)
  leg(31.2, 28, f.lift.ff or 0, true, f.sw.ff)

  -- ---- queue en panache, relevee derriere, bout creme
  T.xf = function(x, y)
    -- balancement : le bout bouge plus que la base
    local k = math.max(0, (27 - y) / 15)
    return x + f.tail * k, y + bdy
  end
  local tail = T:fill({ 17.6,24.0, 13.6,27.2, 9.2,27.8, 5.2,25.2, 3.2,20.4, 3.4,15.0, 5.6,10.4, "c",
    8.8,12.4, 10.8,16.2, 12.4,19.8, 14.8,21.8, 18.2,21.4 }, "2", LINE)
  T:fill({ 2,6, 12,6, 11.2,14.6, 8.4,16.0, 5.6,16.6, 2,16.4 }, "6", { clip = tail, on = on("2") })
  T:fill({ 6.4,15.6, 9.0,15.2, 10.8,14.8, 12,18, 7,19 }, "7", { clip = tail, on = on("6") })
  T:stroke({ 6.6,17.4, 6.4,21.2, 8.6,24.6 }, 1.3, "1", { clip = tail, on = on("2") })
  T:stroke({ 10.4,19.4, 12.4,22.4, 15.4,23.8 }, 1.3, "3", { clip = tail, on = on("2") })
  T:stroke({ 10.0,25.6, 13.6,25.4, 16.6,24.2 }, 1.2, "3", { clip = tail, on = on("21") })
  -- meches du panache (traits fins dans la teinte sombre)
  T:stroke({ 7.2,14.2, 8.2,12.8 }, 0.8, "7", { clip = tail, on = on("65") })

  -- ---- corps allonge
  T.xf = bodyXf
  local body = T:fill({ 15.0,26.4, 16.4,22.8, 20.4,21.4, 26.0,21.2, 31.0,21.6, 34.0,24.2, 34.4,28.2,
    32.4,31.0, 27.4,31.6, 21.0,31.4, 16.8,30.6 }, "2", LINE)
  T:fill({ ell = { 22.0, 23.4, 5.4, 1.6, -3 } }, "1", { on = on("2") })
  -- ventre creme
  T:fill({ 18.6,29.4, 23.0,28.2, 28.0,28.2, 32.6,28.6, 33.4,32, 18,32 }, "6", { clip = body, on = on("2") })
  T:fill({ 22,30.2, 28,30.0, 33,29.6, 33,32, 22,32 }, "7", { clip = body, on = on("6") })
  -- ombre de la croupe et sous le dos
  T:fill({ 14,27.4, 17.4,28.6, 19.6,31.6, 14,32 }, "3", { clip = body, on = on("2") })
  T:stroke({ 26.4,26.2, 28.4,27.2 }, 0.9, "3", { clip = body, on = on("2") })

  -- ---- pattes du cote visible
  leg(18.4, 28.6, f.lift.bn or 0, false, f.sw.bn)
  leg(28.4, 28.2, f.lift.fn or 0, false, f.sw.fn)

  -- ---- tete de trois-quarts, tournee vers la droite
  T.xf = headXf
  -- oreilles (derriere la tete)
  local function ear(pts, inner, tip)
    local m = T:fill(pts, "2", LINE)
    T:fill(inner, "8", { clip = m, on = on("2") })
    T:fill(tip, "8", { clip = m, on = on("2") })
    return m
  end
  ear({ 24.4,14.4, 24.6,9.4, 26.0,4.4, "c", 29.6,8.0, 31.6,12.2 },
      { 25.8,13.4, 26.2,8.8, 26.8,6.6, 29.0,9.6, 30.0,12.6 },
      { 22,2, 30,2, 27.8,7.0, 23,7.6 })
  local e2 = ear({ 33.6,11.6, 36.6,7.4, 39.8,4.2, "c", 40.6,9.0, 40.2,14.2 },
      { 35.4,11.8, 37.4,8.8, 39.2,7.0, 39.4,10.6, 39.0,13.6 },
      { 36,2, 44,2, 41,7.2, 37.6,6.4 })
  -- interieur d'oreille : fourrure creme a la base
  T:stroke({ 26.8,12.8, 27.8,10.6 }, 1.1, "7", { on = on("8") })
  T:stroke({ 36.8,12.2, 38.0,10.2 }, 1.1, "7", { on = on("8") })
  -- dos de l'oreille droite dans l'ombre
  T:stroke({ 40.0,8.6, 39.8,13.2 }, 0.9, "3", { clip = e2, on = on("2") })

  -- crane + joues ebouriffees + museau pointu vers la droite
  local hd = T:fill({ 23.8,16.8, 25.4,12.8, 29.2,10.8, 34.0,10.6, 38.4,11.8, 40.8,14.6, 42.4,17.0,
    45.2,18.6, "c", 45.4,20.2, 44.0,21.4, 40.2,22.6, 37.0,24.8, "c", 36.0,23.6, 34.2,26.0, "c", 32.8,24.8,
    30.6,26.4, "c", 29.6,24.6, 26.6,25.4, "c", 26.4,23.4, 23.6,22.8, "c", 24.2,20.6, 23.4,19.2 }, "2", LOUT)
  -- lumiere du front (haut-gauche)
  T:fill({ ell = { 30.0, 13.8, 4.6, 2.4, -6 } }, "1", { on = on("2") })
  -- ombre sous l'arcade du cote droit
  T:fill({ 38.2,13.0, 41.4,15.2, 42.0,17.6, 39.6,17.2 }, "3", { on = on("2") })
  -- joues et museau creme (masque du renard)
  T:fill({ 24.4,20.0, 27.2,19.2, 30.4,19.6, 33.0,18.6, 36.6,17.6, 40.0,17.6, 42.8,18.0, 45.6,19.0,
    45.6,21.6, 40,23.2, 37,25.2, 34,26.2, 30,26.6, 26,25.6, 23.4,23 }, "6", { clip = hd, on = on("23") })
  T:fill({ 28,23.4, 33,22.8, 38,21.8, 42,21.2, 45,20.6, 45.6,23, 36,26.4, 28,26.4 }, "7", { clip = hd, on = on("6") })
  T:fill({ ell = { 27.4, 21.4, 2.0, 1.1 } }, "5", { clip = hd, on = on("6") })
  -- arete du museau (du front vers la truffe) dans la demi-ombre
  T:stroke({ 38.4,15.6, 41.4,17.0, 43.6,18.0 }, 0.9, "3", { clip = hd, on = on("2") })

  -- truffe noire au bout du museau
  T:fill({ ell = { 44.6, 18.9, 1.35, 1.05 } }, "8", { line = "z", t = 1 })
  T:fill({ ell = { 44.2, 18.5, 0.45, 0.35 } }, "9")
  -- sourire en coin (air malin)
  T:stroke({ 38.6,21.6, 40.4,22.0, 42.6,21.2, 43.4,20.2 }, 0.8, "z", { on = on("67") })

  -- yeux : ronds, noirs, brillants, cales sur la grille d'affichage (2x3)
  local function eye(ex, ey)
    ex, ey = headXf(ex, ey)
    local bx, by = math.floor(ex - 1.0), math.floor(ey - 1.5)
    T.xf = nil
    -- bloc de 3x4 pixels d'affichage, reflet sur le pixel du haut a gauche
    T:fill({ ell = { bx + 1.5, by + 2.0, 1.55, 2.05 } }, "z")
    T:fill({ poly = { bx + 0.67, by + 0.67, bx + 1.67, by + 0.67, bx + 1.67, by + 1.67, bx + 0.67, by + 1.67 }, sharp = true }, "W")
    T.xf = headXf
  end
  eye(30.0, 16.6)
  eye(36.8, 16.0)
  -- sourcils : petite virgule sombre au-dessus, relevee vers l'exterieur
  T:stroke({ 28.6,13.6, 30.2,13.8, 31.6,14.4 }, 0.9, "3", { on = on("21") })
  T:stroke({ 35.6,13.8, 37.2,13.2, 38.6,13.4 }, 0.9, "3", { on = on("21") })

  T.xf = nil
  return T.cv
end

-- trot : diagonales levees tour a tour (bn/fn = patte arriere/avant du cote
-- visible, bf/ff = cote cache)
local FRAMES = {
  { name = "trot1", bdy = 0,    hdy = 0,    tail = 0,    lift = {}, sw = {} },
  { name = "trot2", bdy = -0.6, hdy = -0.4, tail = 1.0,  lift = { fn = 1.6, bf = 1.4 },
    sw = { fn = 1.4, bf = -1.2 } },
  { name = "trot3", bdy = 0,    hdy = 0.4,  tail = 0,    lift = {}, sw = {} },
  { name = "trot4", bdy = -0.6, hdy = -0.4, tail = -1.0, lift = { bn = 1.6, ff = 1.4 },
    sw = { bn = -1.2, ff = 1.4 } },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 125, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_renert.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Renert : trot, genere par renert.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "trot", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_renert.pxs")

end)
