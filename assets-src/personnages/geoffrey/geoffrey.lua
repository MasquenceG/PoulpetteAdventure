-- Geoffrey : PNJ du Hall d'entree d'ESIGELEC (Normandie). Humain, cheveux
-- fonces, assez grand, ami de ChatChoux et Choupisson (GAME_DESIGN.md,
-- section 2). Premier humain dessine pour le jeu : creation originale, pas de
-- fiche modele.
--
--   .\ase.ps1 lua assets-src\personnages\geoffrey\geoffrey.lua --out assets-src\personnages\geoffrey
--   (ECRASE npc_geoffrey.pxs : ne plus le relancer apres retouche manuelle)
--
-- Style : meme famille que la troupe (grosse tete de chibi, grands yeux
-- sombres a reflet, contour prune 2 px natifs), en plus sobre : un etudiant
-- ingenieur detendu, pull moutarde sur col de chemise, jean, une tasse
-- rouge a la main dont la vapeur monte (c'est son animation d'attente, avec
-- la respiration et la meche du dessus qui rebondit). "Assez grand" : tete
-- un peu plus petite que la troupe, torse etroit, jambes longues.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_geoffrey.png", 4, 192, 288, 64, 96). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 48) : bas des chaussures ligne 60.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Geoffrey : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b8715a    # peau : ombre profonde",
  "s #d9967a    # peau : ombre",
  "C #f0c29e    # peau : base",
  "L #fadbbd    # peau : lumiere",
  "1 #e98f84    # joues",
  "i #8e3f3c    # bouche",
  "B #2a1b1a    # cheveux : ombre",
  "b #3f2a25    # cheveux : base",
  "N #5e4034    # cheveux : lumiere",
  "n #7c5745    # cheveux : reflet",
  "j #7a4f16    # pull moutarde : ombre profonde",
  "A #a86f1f    # pull : ombre",
  "X #d29b34    # pull : base",
  "x #eabd5a    # pull : lumiere",
  "t #f7f3e8    # col de chemise",
  "T #c8c1b2    # col : ombre",
  "G #222d4a    # jean : ombre profonde",
  "g #32436a    # jean : ombre",
  "H #455b8b    # jean : base",
  "h #5d76a6    # jean : lumiere",
  "M #3a2520    # chaussures : ombre",
  "m #5e3d2e    # chaussures : base",
  "R #c4463c    # tasse rouge",
  "r #e26b55    # tasse : lumiere",
  "5 #8a2c2c    # tasse : ombre",
  "2 #4f2c1e    # cafe",
  "u #fbfbf5    # vapeur",
  "",
}, "\n")

local HS = 0.9          -- echelle de la tete (autour de 32, 16)

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end                  -- haut du corps (respiration)
  local fix = function(x, y) return x, y end                        -- jambes, pieds
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end

  -- ---- chaussures et jambes (fixes)
  T:fill({ ell = { 28.2, 58.3, 3.9, 2.0 } }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ ell = { 35.8, 58.3, 3.9, 2.0 } }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ ell = { 27.2, 57.5, 1.3, 0.6 } }, "N", { on = on("m"), xf = fix })
  T:fill({ ell = { 34.8, 57.5, 1.3, 0.6 } }, "N", { on = on("m"), xf = fix })
  T:fill({ poly = { 25,41.6, 31.8,41.6, 31.6,57.4, 25.6,57.4, 25.2,50 }, sharp = true }, "H", { line = "G", t = 2, xf = fix })
  T:fill({ poly = { 32.2,41.6, 39,41.6, 38.8,50, 38.4,57.4, 32.4,57.4 }, sharp = true }, "g", { line = "G", t = 2, xf = fix })
  T:stroke({ 26.6,45, 26.8,51, 27.2,56.4 }, 1.0, "h", { on = on("H"), xf = fix })
  T:fill({ poly = { 30,41.6, 32,41.6, 32,57.4, 30.6,57.4 }, sharp = true }, "g", { on = on("H"), xf = fix })
  T:stroke({ 36.4,45, 36.4,51, 36.2,56.4 }, 0.9, "H", { on = on("g"), xf = fix })
  -- ourlet du jean
  T:stroke({ 25.8,56, 31.4,56 }, 0.7, "g", { on = on("Hh"), xf = fix })
  T:stroke({ 32.8,56, 38.2,56 }, 0.7, "G", { on = on("gH"), xf = fix })

  -- ---- bras gauche (cote lumiere), le long du corps
  T:stroke({ 25,30.8, 23.6,36, 23.2,40.8 }, { 4.6, 4.0 }, "X", { line = "j", t = 2 })
  T:stroke({ 24.2,31.8, 22.8,36.6 }, 1.1, "x", { on = on("X") })
  T:stroke({ 23.2,40.2, 23.2,41.8 }, 4.2, "A", { line = "j", t = 2 })
  T:fill({ ell = { 23.3, 43.8, 1.9, 2.0 } }, "C", { line = "S", t = 2 })
  T:fill({ ell = { 23.9, 44.5, 1.0, 0.9 } }, "s", { on = on("C") })

  -- ---- pull (torse)
  T:fill({ 30,28, 27,28.5, 24.8,29.8, 24,32, 24.2,37, 24.4,41.6, 24.6,43.8, "c", 32,44.4, 39.4,43.8, "c",
    39.6,41.6, 39.8,37, 40,32, 39.2,29.8, 37,28.5, 34,28 }, "X", { line = "j", t = 2 })
  T:fill({ poly = { 36.6,28.6, 42,28.6, 42,46, 34.6,46, 36.2,40, 37,34 } }, "A", { on = on("X") })
  T:stroke({ 25.4,31, 27.6,29.4, 30,28.8 }, 1.2, "x", { on = on("X") })
  -- bord cotes en bas
  T:stroke({ 25,42.8, 32,43.3, 39.2,42.8 }, 1.4, "j", { on = on("XA") })
  T:stroke({ 25.2,42.4, 32,42.9, 39,42.4 }, 0.5, "A", { on = on("j") })

  -- ---- cou, col de chemise
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.6, 29.8,29.6 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,27.2, 29.8,27.2 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 28.8,27.9, 32,29.8, 30.4,31.8 }, sharp = true }, "t", { line = "T", t = 2 })
  T:fill({ poly = { 35.2,27.9, 32,29.8, 33.6,31.8 }, sharp = true }, "T", { line = "A", t = 2 })

  -- ---- oreilles, tete (echelle HS)
  T:fill({ ell = { 22, 18.6, 1.6, 2.3 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 42, 18.6, 1.6, 2.3 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.2,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.8,16, 41.4,21, 39.4,25,
    36,27.4, 32,28.2, 28,27.4, 24.6,25, 22.6,21 }, "C", H({ line = "S", t = 2 }))
  -- ombre du cote droit et du menton, lumiere a gauche
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.4,17.5, 23.6,21, 25,24.2 }, 0.9, "L", H({ on = on("C") }))

  -- ---- cheveux : ombre portee sur le front, puis la chevelure
  local hairPts = { 21,19.6, 20.6,13.5, 22.2,8.6, 25.6,5.4, 30.4,4, 35.8,4.3, 40.2,6.6, 42.8,10.2, 43.4,15, 43,19.6,
    41.8,19.6, 41.6,15.6, 40.2,12.8, 37.4,12.2, 34.8,13.6, 32.6,12.4, 30,13.4, 27.4,15.2, 25.4,13.6,
    23.6,15, 22.6,19.6 }
  local hairShadow = {}
  for i = 1, #hairPts, 2 do hairShadow[i] = hairPts[i]; hairShadow[i + 1] = hairPts[i + 1] + 1.2 end
  T:fill(hairShadow, "s", H({ on = on("CL") }))
  T:fill(hairPts, "b", H({ line = "B", t = 2 }))
  -- meche du dessus qui rebondit (se decale d'une frame a l'autre)
  local tq = f.tuft
  T:fill({ 29.6,5.2, 30.6,2.8 + tq, 32.8,1.6 + tq, 34.6,2.2 + tq, 33.6,3.4 + tq, 32.6,5.4 }, "b", H({ line = "B", t = 2 }))
  -- volumes : reflets en haut a gauche, ombre a droite
  T:stroke({ 23.4,11.2, 25.6,7.8, 29.4,5.8, 32.6,5.4 }, 1.5, "N", H({ on = on("b") }))
  T:stroke({ 24.8,9, 27.4,7.2 }, 0.9, "n", H({ on = on("N") }))
  T:stroke({ 31.2,4.6, 32.8,3.2 + tq }, 0.8, "N", H({ on = on("b") }))
  T:fill({ 38,6, 44,8, 44,20, 41.6,19.6, 41.2,14.6, 39.4,11.4 }, "B", H({ on = on("b") }))
  -- meches de la frange (traits sombres)
  T:stroke({ 29.4,8.4, 28.2,11.4, 27.4,14.2 }, 0.7, "B", H({ on = on("bN") }))
  T:stroke({ 34.4,8.2, 34.2,11, 34.6,13 }, 0.7, "B", H({ on = on("bN") }))

  -- ---- visage (yeux cales sur la grille des unites : bloc 2x3, reflet 1x1)
  local ey = 18.5 + f.dy
  for _, ex in ipairs({ 28, 36 }) do
    local eye = T:fill({ ell = { ex, ey, 1.05, 1.55 } }, "E", { xf = fix })
    T:fill({ poly = { ex - 1, ey - 1.5, ex, ey - 1.5, ex, ey - 0.5, ex - 1, ey - 0.5 }, sharp = true }, "W", { clip = eye, xf = fix })
  end
  -- sourcils
  T:stroke({ 26.4,15.6, 28.2,15.2, 29.6,15.5 }, 0.8, "b", H({ on = on("Cs") }))
  T:stroke({ 34.4,15.5, 35.8,15.2, 37.6,15.6 }, 0.8, "b", H({ on = on("Cs") }))
  -- joues, nez, sourire
  T:fill({ ell = { 25.4, 22.2, 1.5, 0.8 } }, "1", H({ on = on("CL") }))
  T:fill({ ell = { 38.6, 22.2, 1.4, 0.8 } }, "1", H({ on = on("Cs") }))
  T:stroke({ 32.6,20.2, 32.8,21.4 }, 0.75, "s", H({ on = on("C") }))
  T:stroke({ 30,23.2, 32,24.5, 34,23.2 }, 0.9, "i", H({ on = on("Cs") }))

  -- ---- bras droit (cote ombre) plie, tasse rouge a la main
  T:stroke({ 39,30.8, 40.8,35, 41.6,38.6 }, { 4.6, 4.2 }, "A", { line = "j", t = 2 })
  T:stroke({ 38.2,31.4, 39.6,35 }, 1.0, "X", { on = on("A") })
  T:stroke({ 41.6,38, 41.8,39.6 }, 4.2, "j", { line = "j", t = 2 })
  T:fill({ poly = { 42.4,34.8, 47.6,34.8, 47.3,40.6, 42.7,40.6 }, sharp = true }, "R", { line = "5", t = 2 })
  T:stroke({ 47.6,36, 49.3,37, 49.3,38.8, 47.6,39.6 }, 1.0, "R", { line = "5", t = 1 })
  T:fill({ poly = { 43.4,36, 44.4,36, 44.4,39.8, 43.4,39.8 }, sharp = true }, "r", { on = on("R") })
  T:fill({ ell = { 45, 35, 2.2, 0.7 } }, "2", { on = on("R5") })
  T:fill({ ell = { 42.6, 39.8, 1.9, 1.8 } }, "s", { line = "S", t = 2 })
  T:stroke({ 41.6,38.7, 43.6,38.9 }, 0.6, "C", { on = on("s") })

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- vapeur (sans contour, par-dessus le fond) : deux volutes qui montent
  for _, w in ipairs(f.steam) do
    local sx, sy, sz = w[1], w[2], w[3]
    T:stroke({ sx, sy, sx - 0.9 * sz, sy - 1.6 * sz, sx, sy - 3.2 * sz, sx + 0.8 * sz, sy - 4.6 * sz }, { 1.1 * sz, 0.7 * sz }, "u")
  end

  return T.cv
end

-- ------------------------------------------------------------- frames
-- Respiration (haut du corps monte d'1 pixel natif puis de 2), meche du
-- dessus en retard, vapeur qui monte et s'amenuise.
local FRAMES = {
  { name = "attente1", dy = 0,     tuft = 0,    steam = { { 44.6, 32.8, 1.0 }, { 45.8, 27.6, 0.75 } } },
  { name = "attente2", dy = -1/3,  tuft = 0.3,  steam = { { 44.8, 32, 1.0 }, { 45.4, 26.4, 0.6 } } },
  { name = "attente3", dy = -2/3,  tuft = 0,    steam = { { 45.4, 32.8, 0.9 }, { 44.8, 29, 0.85 } } },
  { name = "attente4", dy = -1/3,  tuft = -0.3, steam = { { 45.6, 31.8, 0.8 }, { 44.4, 28, 0.9 } } },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_geoffrey.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Geoffrey (Hall d'ESIGELEC) : attente (respiration, meche, vapeur de la tasse), genere par geoffrey.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_geoffrey.pxs")

end)
