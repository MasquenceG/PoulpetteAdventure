-- Choupisson : PNJ du grand salon de la maison de la Moselle (derniere
-- carte). Un humain, en couple avec ChatChoux : les deux amis que Poulpette
-- cherche depuis le debut du jeu (GAME_DESIGN.md, sections 1 et 2).
-- Portrait chibi stylise d'apres la photo de l'utilisateur et de sa compagne
-- (public/assets/photo_cadre.jpg) : on en garde les traits distinctifs, rien
-- n'est copie. Meme construction que Christof
-- (assets-src/personnages/christof/christof.lua).
--
--   .\ase.ps1 lua assets-src\personnages\choupisson\choupisson.lua --out assets-src\personnages\choupisson
--   (ECRASE npc_choupisson.pxs : ne plus le relancer apres retouche manuelle)
--
-- Traits retenus : cheveux bruns courts, barbe courte et moustache, sourire
-- tranquille, t-shirt rouge sombre a col en V et manches courtes. Tenue de
-- maison : jean (#4a8fb8, la teinte du placeholder : les tests la comptent a
-- l'ecran), chaussons en cuir. Attente : il respire, fait un petit coucou
-- tranquille de la main droite (cote exterieur du couple) ; sa main gauche
-- tient celle de ChatChoux (posee une case a gauche :
-- SalonMoselleInterior.chatchouxSpot / choupissonSpot, 32 unites d'ecart).
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_choupisson.png", 4, 192, 288, 64, 96). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 48) : bas des chaussons ligne 60.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Choupisson : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b06c55    # peau : ombre profonde",
  "s #d49276    # peau : ombre",
  "C #eebf9e    # peau : base",
  "L #f9d9bd    # peau : lumiere",
  "1 #e48c80    # joues",
  "i #6e2a2c    # bouche",
  "B #24160f    # cheveux bruns : ombre profonde",
  "b #3a2418    # cheveux : ombre",
  "N #563624    # cheveux : base",
  "n #7a5236    # cheveux : lumiere",
  "Z #33201a    # barbe : ombre profonde",
  "z #4f3223    # barbe : ombre",
  "X #6b4630    # barbe : base",
  "x #8c6243    # barbe : lumiere",
  "R #4a1820    # t-shirt rouge sombre : ombre profonde",
  "r #6a2430    # t-shirt : ombre",
  "Q #8a3240    # t-shirt : base",
  "q #ab4b57    # t-shirt : lumiere",
  "J #284e72    # jean : ombre profonde",
  "j #376f99    # jean : ombre",
  "M #4a8fb8    # jean : base (couleur du placeholder)",
  "m #70aad0    # jean : lumiere",
  "A #5a3e2e    # chaussons de cuir",
  "a #7c5944    # chaussons : reflet",
  "5 #3c281e    # chaussons : ombre",
  "",
}, "\n")

local HS = 0.9          -- echelle de la tete (autour de 32, 16)

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end

  -- ---- chaussons et jambes de jean (fixes)
  T:fill({ ell = { 28.2, 58.3, 3.8, 2.0 } }, "A", { line = "5", t = 2, xf = fix })
  T:fill({ ell = { 35.8, 58.3, 3.8, 2.0 } }, "5", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 27.2, 57.6, 1.3, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ ell = { 34.8, 57.6, 1.3, 0.55 } }, "A", { on = on("5"), xf = fix })
  T:fill({ poly = { 25.2,41.6, 31.8,41.6, 31.4,57.0, 25.8,57.0 }, sharp = true }, "M", { line = "j", t = 2, xf = fix })
  T:fill({ poly = { 32.2,41.6, 38.8,41.6, 38.2,57.0, 32.6,57.0 }, sharp = true }, "j", { line = "J", t = 2, xf = fix })
  T:stroke({ 26.6, 44, 26.6, 54.8 }, 0.9, "m", { on = on("M"), xf = fix })
  T:stroke({ 29.6, 45, 29.6, 54.8 }, 0.5, "j", { on = on("M"), xf = fix })     -- couture
  T:stroke({ 35.0, 45, 35.0, 54.8 }, 0.5, "J", { on = on("j"), xf = fix })
  -- ourlet retrousse
  T:fill({ poly = { 25.6,55.0, 31.6,55.0, 31.6,57.0, 25.6,57.0 }, sharp = true }, "m", { on = on("Mmj"), xf = fix })
  T:fill({ poly = { 32.4,55.0, 38.4,55.0, 38.4,57.0, 32.4,57.0 }, sharp = true }, "M", { on = on("jJ"), xf = fix })

  -- ---- t-shirt rouge sombre
  local tee = T:fill({ 30,28, 26.8,28.4, 24.4,29.6, 23.6,32, 23.8,37, 24.0,41.6, 24.2,43.6, "c", 32,44.0, 39.8,43.6, "c",
    40.0,41.6, 40.2,37, 40.4,32, 39.6,29.6, 37.2,28.4, 34,28 }, "Q", { line = "R", t = 2 })
  T:fill({ poly = { 33.4,28, 42,28, 42,46, 33.4,46 } }, "r", { clip = tee, on = on("Q") })
  T:stroke({ 25.4,31.4, 25.2,37, 25.4,42.4 }, 1.0, "q", { clip = tee, on = on("Q") })
  T:stroke({ 26.6,40.2, 30.0,41.6 }, 0.6, "r", { clip = tee, on = on("Q") })        -- pli
  T:stroke({ 35.0,41.0, 38.0,39.6 }, 0.6, "R", { clip = tee, on = on("r") })

  -- ---- cou et col en V
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.6, 29.8,29.6 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,27.2, 29.8,27.2 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 29.2,28.2, 34.8,28.2, 32,32.8 }, sharp = true }, "s", {})
  T:stroke({ 28.8,28.2, 32,33.2, 35.2,28.2 }, 0.9, "R", {})

  -- ---- bras gauche (cote lumiere, interieur du couple) : manche courte,
  -- avant-bras nu qui descend vers la main de ChatChoux
  T:stroke({ 23.6,33.0, 21.2,36.8, 18.6,39.6 }, { 3.0, 2.6 }, "C", { line = "S", t = 2 })
  T:stroke({ 23.0,34.0, 21.0,37.0 }, 0.8, "L", { on = on("C") })
  T:fill({ 27.0,28.6, 24.4,29.4, 22.8,31.0, 21.4,34.0, "c", 24.8,35.0, "c", 25.8,33.0, 26.6,31.4 }, "Q", { line = "R", t = 2, lineOuter = true })   -- manche courte
  T:stroke({ 21.6,34.0, 24.7,34.9 }, 0.8, "R", {})                             -- ourlet
  T:stroke({ 24.0,30.4, 22.8,32.8 }, 0.8, "q", { on = on("Q") })
  T:fill({ ell = { 17.2, 40.2, 2.0, 1.8, -30 } }, "C", { line = "S", t = 2 })      -- main gauche
  T:fill({ ell = { 16.8, 39.6, 0.8, 0.5 } }, "L", { on = on("C") })

  -- ---- bras droit (cote ombre) : petit coucou tranquille
  local hx, hy = 44.2 + f.wx, 25.6 + f.wy
  T:fill({ ell = { hx, hy, 2.0, 2.6, f.wx * 6 } }, "C", { line = "S", t = 2 })
  T:stroke({ hx - 1.6, hy + 1.0, hx - 2.9, hy - 0.2 }, 1.2, "C", { line = "S", t = 1 })   -- pouce
  T:fill({ ell = { hx + 0.8, hy + 0.6, 1.0, 1.8, f.wx * 6 } }, "s", { on = on("C") })
  T:stroke({ hx - 0.3, hy - 2.0, hx - 0.3, hy - 0.6 }, 0.6, "s", { on = on("C") })
  T:stroke({ hx + 0.8, hy - 1.8, hx + 0.8, hy - 0.6 }, 0.6, "S", { on = on("Cs") })
  local wx, wy = hx - 0.4, hy + 2.6
  T:stroke({ 40.6,32.4, 42.6,34.0, 43.4 + f.wx * 0.3,31.6, wx,wy }, { 3.0, 2.6 }, "s", { line = "S", t = 2 })
  T:fill({ 37.0,28.6, 39.6,29.4, 41.2,31.0, 42.6,34.0, "c", 39.2,35.0, "c", 38.2,33.0, 37.4,31.4 }, "r", { line = "R", t = 2, lineOuter = true })   -- manche courte
  T:stroke({ 42.4,34.0, 39.3,34.9 }, 0.8, "R", {})                             -- ourlet

  -- ---- oreilles, tete (echelle HS)
  T:fill({ ell = { 22, 18.6, 1.6, 2.3 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 42, 18.6, 1.6, 2.3 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.2,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.8,16, 41.4,21, 39.4,25,
    36,27.4, 32,28.2, 28,27.4, 24.6,25, 22.6,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.4,15.5, 23.6,18.5 }, 0.9, "L", H({ on = on("C") }))

  -- ---- barbe courte et moustache : elle suit la machoire, depuis les
  -- favoris (devant l'oreille) jusqu'au menton ; la bouche s'y dessine
  local beard = T:fill({ 23.4,17.6, "c", 23.8,20.8, 25.2,24.4, 28.0,27.2, 32,28.3, 36.0,27.2, 38.8,24.4,
    40.2,20.8, 40.6,17.6, "c", 39.6,18.0, 39.0,20.8, 37.6,22.6, 35.2,22.8, 32,22.3, 28.8,22.8,
    26.4,22.6, 25.0,20.8, 24.4,18.0 }, "X", H({}))
  T:fill({ 36.4,17, 43,17, 43,30, 32,30, 33.6,26.8, 37.6,24.0 }, "z", H({ clip = beard, on = on("X") }))
  T:stroke({ 24.8,19.4, 25.6,22.6, 27.8,25.4 }, 0.8, "x", H({ clip = beard, on = on("X") }))
  T:stroke({ 29.0,22.8, 31.4,22.5 }, 0.7, "x", H({ clip = beard, on = on("X") }))
  T:stroke({ 26.2,24.4, 27.6,26.4 }, 0.5, "z", H({ clip = beard, on = on("X") }))
  T:stroke({ 30.0,26.8, 31.0,27.6 }, 0.5, "z", H({ clip = beard, on = on("X") }))

  -- ---- cheveux bruns courts, petites pointes sur le dessus
  local hairPts = { 21.8,17.2, 21.6,12.6, 23.0,9.0, 25.6,6.2, 28.4,4.6, 30.8,4.4, "c", 32.4,3.2, 34.0,4.2, "c",
    36.0,3.6, 37.4,5.2, 40.4,7.6, 42.4,11.4, 42.6,17.2, 41.6,17.2, 41.0,13.6, 39.4,11.6, 37.2,10.4, "c",
    35.4,11.2, 33.0,10.2, "c", 30.8,11.0, 28.2,10.6, "c", 25.8,11.8, 24.0,13.4, 23.0,17.2 }
  T:fill(hairPts, "N", H({ line = "B", t = 2 }))
  T:stroke({ 23.6,10.4, 25.6,7.6, 28.2,6.0 }, 1.2, "n", H({ on = on("N") }))
  T:stroke({ 26.6,9.4, 29.6,8.0, 32.0,7.6 }, 0.8, "n", H({ on = on("N") }))
  T:fill({ 37,4, 45,7, 45,18, 41.8,17, 41,13, 38.4,10.6, 35.4,8.6 }, "b", H({ on = on("Nn") }))
  T:stroke({ 31.2,9.8, 32.0,7.0 }, 0.6, "b", H({ on = on("Nn") }))
  T:stroke({ 35.0,9.6, 35.8,7.0 }, 0.6, "B", H({ on = on("Nnb") }))

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- visage : yeux cales sur la grille des unites (bloc 2x3, reflet 1x1)
  local ey = 18.5 + f.dy
  for _, ex in ipairs({ 28, 36 }) do
    local eye = T:fill({ ell = { ex, ey, 1.05, 1.55 } }, "E", { xf = fix })
    T:fill({ poly = { ex - 1, ey - 1.5, ex, ey - 1.5, ex, ey - 0.5, ex - 1, ey - 0.5 }, sharp = true }, "W", { clip = eye, xf = fix })
  end
  -- sourcils bruns, droits et detendus
  T:stroke({ 25.6,14.8, 27.8,14.0, 30.0,14.4 }, 0.95, "b", H({ on = on("CsL") }))
  T:stroke({ 34.0,14.4, 36.2,14.0, 38.4,14.8 }, 0.95, "b", H({ on = on("CsL") }))
  -- joues (au-dessus de la barbe), nez, sourire tranquille dans la barbe
  T:fill({ ell = { 25.6, 21.0, 1.2, 0.6 } }, "1", H({ on = on("CL") }))
  T:fill({ ell = { 38.4, 21.0, 1.1, 0.6 } }, "1", H({ on = on("Cs") }))
  T:stroke({ 32.6,19.6, 33,20.8 }, 0.75, "s", H({ on = on("C") }))
  T:stroke({ 29.4,23.6, 30.8,24.6, 32.2,24.9, 33.6,24.6, 35.0,23.6 }, 0.9, "i", H({ on = on("XxzZ") }))

  return T.cv
end

-- Respiration, et la main droite qui se balance doucement (coucou tranquille)
local FRAMES = {
  { name = "attente1", dy = 0,     wx = 0,   wy = 0 },
  { name = "attente2", dy = -1/3,  wx = 0.7, wy = 0.2 },
  { name = "attente3", dy = -2/3,  wx = 1.3, wy = 0.4 },
  { name = "attente4", dy = -1/3,  wx = 0.7, wy = 0.2 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_choupisson.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Choupisson (salon de la maison de la Moselle) : attente (respiration, coucou tranquille), genere par choupisson.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussons ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_choupisson.pxs")

end)
