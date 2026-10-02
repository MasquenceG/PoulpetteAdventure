-- Proprietaire : PNJ du Dernier appartement (Audun-le-Tiche), derriere son
-- bureau. « Un homme d'un certain age, bourru mais attachant, gilet de laine
-- et trousseau de cles a la ceinture » (GAME_DESIGN.md, section 2 ; nom fige,
-- sans prenom). Tic : « Hmm, hmm. » Creation originale, meme construction
-- que Christof (assets-src/personnages/christof/christof.lua).
--
--   .\ase.ps1 lua assets-src\personnages\proprietaire\proprietaire.lua --out assets-src\personnages\proprietaire
--   (ECRASE npc_proprietaire.pxs : ne plus le relancer apres retouche manuelle)
--
-- Proposition : crane degarni et luisant, couronne de cheveux gris en fer a
-- cheval, gros sourcils gris broussailleux un peu fronces (bourru), petits
-- yeux doux, grosse moustache grise en brosse, nez rougeaud ; gilet de laine
-- taupe (#6e5a46, la teinte du placeholder) boutonne sur une chemise a
-- carreaux, bord cote, pantalon brun, chaussures. Il tient a la hanche le
-- trousseau de cles en laiton accroche a sa ceinture. Attente : il respire,
-- fait tinter ses cles, et au « Hmm, hmm » ses sourcils montent et sa
-- moustache remue.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_proprietaire.png", 4, 192, 288, 64, 96). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 48) : bas des chaussures ligne 60.
-- PNJ immobile : Npc.draw fait tourner les 4 frames (frameAt(t, 4, 4)), sans
-- miroir.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Proprietaire : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #a8664f    # peau : ombre profonde",
  "s #cf8c70    # peau : ombre",
  "C #ecb592    # peau : base",
  "L #f8d4b8    # peau : lumiere",
  "1 #e07a6c    # nez et joues rougeauds",
  "i #7a3a34    # bouche",
  "G #8d8c8a    # cheveux, sourcils, moustache gris : ombre",
  "g #b6b4ae    # gris : base",
  "h #dedbd2    # gris : lumiere",
  "4 #3e3029    # gilet de laine : ombre profonde",
  "3 #54443a    # gilet : ombre",
  "2 #6e5a46    # gilet : base (couleur du placeholder)",
  "5 #8e7760    # gilet : lumiere",
  "o #2a1f1a    # boutons",
  "c #c9cfb6    # chemise a carreaux : fond",
  "k #8a9a6a    # chemise : carreaux",
  "m #4f4239    # pantalon brun",
  "M #3a302a    # pantalon : ombre",
  "A #2e221d    # chaussures",
  "a #5a443a    # chaussures : reflet",
  "y #c49a34    # cles en laiton",
  "Y #e4c565    # laiton : lumiere",
  "z #8f6c22    # laiton : ombre",
  "n #8a8f98    # anneau d'acier",
  "",
}, "\n")

local HS = 0.9          -- echelle de la tete (autour de 32, 16)

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end

  -- ---- chaussures et jambes (fixes)
  T:fill({ ell = { 28.0, 58.3, 4.0, 2.0 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 36.0, 58.3, 4.0, 2.0 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 26.8, 57.6, 1.4, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ ell = { 34.8, 57.6, 1.4, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ poly = { 24.8,42, 31.8,42, 31.4,57.4, 25.4,57.4 }, sharp = true }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ poly = { 32.2,42, 39.2,42, 38.6,57.4, 32.6,57.4 }, sharp = true }, "M", { line = "A", t = 2, xf = fix })

  -- ---- chemise a carreaux (col et devant, sous le gilet)
  T:fill({ 30,27.6, 26.6,28.4, 24.4,30, 23.6,33, 23.8,38, 24.2,42.6, 32,43.6, 39.8,42.6, 40.2,38, 40.4,33, 39.6,30, 37.4,28.4, 34,27.6 }, "c", { line = "k", t = 2 })
  for i = 0, 5 do
    T:stroke({ 26 + i * 2.6, 27, 26 + i * 2.6, 45 }, 0.6, "k", { on = on("c") })
    T:stroke({ 22, 29 + i * 2.6, 42, 29 + i * 2.6 }, 0.6, "k", { on = on("c") })
  end

  -- ---- gilet de laine taupe, boutonne, petit ventre, bord cote
  local vest = T:fill({ 27.6,28.4, 24.6,29.6, 23.2,32.6, 22.8,38, 22.6,42.4, 23.0,45.6, "c", 32,46.4, 41.0,45.6, "c",
    41.4,42.4, 41.2,38, 40.8,32.6, 39.4,29.6, 36.4,28.4, 33.6,34.6, 32,36.4, 30.4,34.6 }, "2", { line = "4", t = 2 })
  T:fill({ 20, 28, 26.6, 28, 25.6, 47, 20, 47 }, "5", { clip = vest, on = on("2") })
  T:fill({ 37.2, 28, 44, 28, 44, 47, 37.6, 47 }, "3", { clip = vest, on = on("2") })
  T:stroke({ 32, 36.6, 32, 45.4 }, 0.8, "3", { clip = vest, on = on("25") })            -- fermeture
  for _, by in ipairs({ 38.0, 40.6, 43.2 }) do T:fill({ ell = { 32.9, by, 0.6, 0.6 } }, "o", { clip = vest }) end
  T:fill({ 22, 44.4, 32, 45.4, 42, 44.4, 42, 47, 22, 47 }, "3", { clip = vest, on = on("235") })   -- bord cote
  for i = 0, 8 do T:stroke({ 23.6 + i * 2.1, 44.6, 23.6 + i * 2.1, 46.2 }, 0.5, "4", { clip = vest, on = on("3") }) end
  T:stroke({ 25.0, 40.6, 28.4, 40.6 }, 0.7, "3", { clip = vest, on = on("25") })        -- poche

  -- ---- cou
  T:fill({ poly = { 29.6,22.5, 34.4,22.5, 34.4,29.2, 29.6,29.2 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.6,22.5, 34.4,22.5, 34.4,26.8, 29.6,26.8 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 29.0, 27.4, 32, 30.6, 35.0, 27.4, 34.0, 26.6, 32, 28.2, 30.0, 26.6 }, sharp = true }, "c", { line = "k", t = 1 })   -- col

  -- ---- bras gauche (cote lumiere) : pend le long du corps
  T:stroke({ 24.4, 30.4, 22.4, 36.0, 22.4, 42.0 }, { 4.8, 4.2 }, "2", { line = "4", t = 2 })
  T:stroke({ 23.4, 31.4, 21.8, 36.4 }, 1.0, "5", { on = on("2") })
  T:fill({ ell = { 22.4, 43.4, 1.9, 1.9 } }, "C", { line = "S", t = 2 })

  -- ---- trousseau de cles a la ceinture (cote droit), qui tinte
  local rx, ry = 40.2, 47.8
  T:stroke({ 39.6, 45.4, rx, ry - 1.6 }, 0.7, "n", { line = "O", t = 1 })        -- attache
  local ring = T:mask({ ell = { rx, ry, 1.7, 1.5 } })
  for k in pairs(T:mask({ ell = { rx, ry, 0.9, 0.7 } })) do ring[k] = nil end
  T:paint(ring, "n", {})
  local function key(a, len)
    local r = math.rad(a)
    local x1, y1 = rx + math.cos(r) * len, ry + math.sin(r) * len
    T:stroke({ rx + math.cos(r) * 1.2, ry + math.sin(r) * 1.2, x1, y1 }, 0.9, "y", { line = "z", t = 1 })
    T:fill({ ell = { rx + math.cos(r) * 2.0, ry + math.sin(r) * 2.0, 1.1, 1.1 } }, "y", { line = "z", t = 1 })
  end
  key(70 + f.keys, 4.6)
  key(100 + f.keys, 5.2)
  key(125 + f.keys * 0.6, 4.2)
  -- bras droit : la main tient le trousseau
  T:stroke({ 39.6, 30.4, 41.6, 36.0, 41.4, 42.4 }, { 4.8, 4.2 }, "3", { line = "4", t = 2 })
  T:stroke({ 40.4, 31.6, 41.8, 36.2 }, 0.9, "2", { on = on("3") })
  T:fill({ ell = { 41.2, 44.0, 1.9, 1.9 } }, "s", { line = "S", t = 2 })

  -- ---- oreilles, tete (echelle HS) : crane degarni
  T:fill({ ell = { 22, 18.4, 1.7, 2.4 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 42, 18.4, 1.7, 2.4 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.4,16, 23.2,10.6, 27,7.0, 32,6.2, 37,7.0, 40.8,10.6, 41.6,16, 41.2,21, 39.2,25,
    36,27.4, 32,28.2, 28,27.4, 24.8,25, 22.8,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.4,11, 43,11, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.8,19.4, 39.4,15 }, "s", H({ on = on("C") }))
  T:fill({ ell = { 28.0, 9.6, 3.2, 1.6, -20 } }, "L", H({ on = on("C") }))                 -- crane luisant
  T:fill({ ell = { 27.2, 9.2, 1.2, 0.6, -20 } }, "W", H({ on = on("L") }))
  -- couronne grise en fer a cheval (tempes et nuque)
  T:fill({ 21.4,18.6, 21.0,14.6, 22.2,11.4, 24.2,10.2, 24.6,12.6, 23.8,15.6, 24.0,18.8 }, "g", H({ line = "G", t = 2 }))
  T:fill({ 42.6,18.6, 43.0,14.6, 41.8,11.4, 39.8,10.2, 39.4,12.6, 40.2,15.6, 40.0,18.8 }, "G", H({ line = "G", t = 2 }))
  T:stroke({ 21.8, 13.0, 22.4, 16.6 }, 0.8, "h", H({ on = on("g") }))

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- visage : petits yeux doux (cales sur la grille : bloc 2x3, reflet
  -- 1x1), gros sourcils broussailleux un peu fronces, nez rougeaud,
  -- moustache en brosse
  T.xf = nil
  local ey = 18 + math.floor(f.dy + 0.5)
  for _, ex in ipairs({ 27, 35 }) do
    local eye = T:fill({ ell = { ex + 1, ey + 1.5, 1.05, 1.5 } }, "E", {})
    T:fill({ poly = { ex, ey, ex + 1, ey, ex + 1, ey + 1, ex, ey + 1 }, sharp = true }, "W", { clip = eye })
  end
  local br = f.brow
  T:stroke({ 24.6, ey - 1.0 - br, 27.0, ey - 2.2 - br, 30.2, ey - 1.4 - br * 0.6 }, 1.5, "g", { line = "G", t = 1, on = on("CsL") })
  T:stroke({ 33.8, ey - 1.4 - br * 0.6, 37.0, ey - 2.2 - br, 39.4, ey - 1.0 - br }, 1.5, "G", { line = "G", t = 1, on = on("CsL") })
  T:fill({ ell = { 32.4, ey + 3.4, 1.6, 1.4 } }, "1", { line = "S", t = 1 })               -- nez
  T:fill({ ell = { 25.8, ey + 4.2, 1.4, 0.8 } }, "1", { on = on("CL") })
  T:fill({ ell = { 38.6, ey + 4.2, 1.2, 0.8 } }, "1", { on = on("Cs") })
  -- moustache en brosse (remue au « Hmm, hmm »), petit sourire dessous
  local mw = f.mous
  T:fill({ 27.4 - mw, ey + 6.2, 29.2, ey + 4.8, 32.4, ey + 5.0, 35.6, ey + 4.8, 37.4 + mw, ey + 6.2,
    36.2, ey + 7.4, 32.4, ey + 6.8, 28.6, ey + 7.4 }, "g", { line = "G", t = 2 })
  T:stroke({ 29.0, ey + 5.8, 31.6, ey + 5.6 }, 0.6, "h", { on = on("g") })
  T:stroke({ 30.4, ey + 8.4, 32.4, ey + 9.0, 34.4, ey + 8.4 }, 0.7, "i", { on = on("CsL") })

  return T.cv
end

-- Respiration ; les cles tintent ; frame 3 : « Hmm, hmm » (sourcils
-- releves, moustache qui s'ecarte)
local FRAMES = {
  { name = "attente1", dy = 0,    keys = 0,  brow = 0,   mous = 0 },
  { name = "attente2", dy = -1/3, keys = 10, brow = 0,   mous = 0 },
  { name = "attente3", dy = -2/3, keys = -8, brow = 0.8, mous = 0.6 },
  { name = "attente4", dy = -1/3, keys = 6,  brow = 0.3, mous = 0 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_proprietaire.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Proprietaire (Dernier appartement, Audun-le-Tiche) : attente (respiration, cles qui tintent, « Hmm, hmm »), genere par proprietaire.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_proprietaire.pxs")

end)
