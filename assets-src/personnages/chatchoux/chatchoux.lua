-- ChatChoux : PNJ du grand salon de la maison de la Moselle (derniere carte).
-- Une humaine, en couple avec Choupisson : les deux amis que Poulpette
-- cherche depuis le debut du jeu. Ils sont « super contents » de la voir et
-- « enfin heureux dans leur foyer » (GAME_DESIGN.md, sections 1 et 2).
-- Portrait chibi stylise d'apres la photo de l'utilisateur et de sa compagne
-- (public/assets/photo_cadre.jpg) : on en garde les traits distinctifs, rien
-- n'est copie. Meme construction que la Serveuse
-- (assets-src/personnages/serveuse/serveuse.lua).
--
--   .\ase.ps1 lua assets-src\personnages\chatchoux\chatchoux.lua --out assets-src\personnages\chatchoux
--   (ECRASE npc_chatchoux.pxs : ne plus le relancer apres retouche manuelle)
--
-- Traits retenus : cheveux chatain tires en arriere, raie de cote, longue
-- natte qui tombe sur l'epaule (cote lumiere), petites puces d'oreilles
-- dorees, grand sourire. Tenue de maison : gilet en maille mauve-rose
-- (#c77dba, la teinte du placeholder : les tests la comptent a l'ecran)
-- ouvert sur un t-shirt creme, pantalon d'interieur gris chine, chaussons
-- moelleux. Attente : elle respire, fait coucou de sa main gauche (cote
-- exterieur du couple) et rit (yeux plisses) une frame sur quatre ; sa main
-- droite tient celle de Choupisson (il est pose une case a droite :
-- SalonMoselleInterior.chatchouxSpot / choupissonSpot, 32 unites d'ecart).
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_chatchoux.png", 4, 192, 288, 64, 96). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 48) : bas des chaussons ligne 60. PNJ
-- immobile : Npc.draw fait tourner les 4 frames (frameAt(t, 4, 4)), sans
-- miroir.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# ChatChoux : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b9705c    # peau : ombre profonde",
  "s #da9880    # peau : ombre",
  "C #f3c8aa    # peau : base",
  "L #fde0c9    # peau : lumiere",
  "1 #ec8a84    # joues",
  "i #8f2f3e    # bouche",
  "6 #e46f7c    # langue",
  "B #3f2418    # cheveux chatain : ombre profonde",
  "b #61391f    # cheveux : ombre",
  "N #8a5530    # cheveux : base",
  "n #b47c47    # cheveux : lumiere",
  "P #7a3f72    # gilet mauve-rose : ombre profonde",
  "p #a35f99    # gilet : ombre",
  "K #c77dba    # gilet : base (couleur du placeholder)",
  "k #e2a6d6    # gilet : lumiere",
  "T #cdbfa8    # t-shirt creme : ombre",
  "t #efe6d4    # t-shirt : base",
  "u #fbf6ea    # t-shirt : lumiere",
  "G #4c4654    # pantalon gris chine : ombre profonde",
  "g #6b6476    # pantalon : ombre",
  "H #8b8496    # pantalon : base",
  "h #aaa4b4    # pantalon : lumiere",
  "f #f1dcc8    # chaussons : base",
  "F #c9ad96    # chaussons : ombre",
  "y #f2c64e    # puces d'oreilles dorees",
  "",
}, "\n")

local HS = 0.9          -- echelle de la tete (autour de 32, 16)

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end

  -- ---- chaussons moelleux et jambes (fixes)
  T:fill({ ell = { 28.4, 58.5, 3.5, 1.8 } }, "f", { line = "F", t = 2, xf = fix })
  T:fill({ ell = { 35.6, 58.5, 3.5, 1.8 } }, "F", { line = "S", t = 2, xf = fix })
  T:fill({ ell = { 27.6, 57.7, 1.6, 0.6 } }, "u", { on = on("f"), xf = fix })
  T:fill({ poly = { 25.8,40.5, 31.7,40.5, 31.4,56.8, 26.0,56.8 }, sharp = true }, "H", { line = "g", t = 2, xf = fix })
  T:fill({ poly = { 32.3,40.5, 38.2,40.5, 38.0,56.8, 32.6,56.8 }, sharp = true }, "g", { line = "G", t = 2, xf = fix })
  T:stroke({ 27.0, 43, 26.9, 55.6 }, 0.8, "h", { on = on("H"), xf = fix })
  -- revers du bas de pantalon
  T:fill({ poly = { 25.9,55.2, 31.5,55.2, 31.5,57.0, 25.9,57.0 }, sharp = true }, "g", { on = on("Hhg"), xf = fix })
  T:fill({ poly = { 32.5,55.2, 38.1,55.2, 38.1,57.0, 32.5,57.0 }, sharp = true }, "G", { on = on("gG"), xf = fix })

  -- ---- t-shirt creme (visible dans l'ouverture du gilet)
  T:fill({ 30,28, 27.4,28.6, 25.4,30, 24.8,32.4, 25.2,36.4, 25.0,40.8, "c", 32,41.4, 39.0,40.8, "c",
    38.8,36.4, 39.2,32.4, 38.6,30, 36.6,28.6, 34,28 }, "t", { line = "T", t = 2 })
  T:fill({ poly = { 33.2,28, 42,28, 42,44, 33.2,44 } }, "T", { on = on("t") })

  -- ---- gilet en maille ouvert : deux pans jusqu'aux hanches
  local cardL = T:fill({ poly = { 30.2,28.4, 27.4,28.6, 25.0,29.8, 24.2,32.4, 24.2,37, 23.6,43.0,
    29.4,43.2, 29.6,38, 29.8,32.6 }, sharp = true }, "K", { line = "P", t = 2 })
  local cardR = T:fill({ poly = { 33.8,28.4, 36.6,28.6, 39.0,29.8, 39.8,32.4, 39.8,37, 40.4,43.0,
    34.6,43.2, 34.4,38, 34.2,32.6 }, sharp = true }, "p", { line = "P", t = 2 })
  -- lumiere sur le pan gauche, bord interieur des pans
  T:stroke({ 25.4,31, 25.2,37, 24.9,42 }, 1.0, "k", { clip = cardL, on = on("K") })
  T:stroke({ 28.8,33, 28.7,38, 28.5,42.2 }, 0.8, "p", { clip = cardL, on = on("K") })
  T:stroke({ 35.2,33, 35.3,38, 35.5,42.2 }, 0.8, "K", { clip = cardR, on = on("p") })
  -- bord-cote du bas (maille) : bande plus sombre
  T:stroke({ 24.0,41.8, 29.4,41.9 }, 1.1, "p", { clip = cardL, on = on("Kk") })
  T:stroke({ 34.6,41.9, 40.0,41.8 }, 1.1, "P", { clip = cardR, on = on("pK") })

  -- ---- cou et encolure ronde du t-shirt
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.4, 29.8,29.4 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,26.8, 29.8,26.8 }, sharp = true }, "S", { on = on("s") })
  T:stroke({ 29.4,28.6, 32,30.0, 34.6,28.6 }, 0.9, "T", { on = on("sS") })

  -- ---- bras droit (cote ombre, interieur du couple) : il descend vers la
  -- main de Choupisson ; manche du gilet jusqu'au poignet
  T:stroke({ 38.8,30.6, 41.4,34.8, 44.2,38.6 }, { 4.4, 3.6 }, "p", { line = "P", t = 2 })
  T:stroke({ 42.6,37.0, 45.0,38.8 }, 1.2, "P", { on = on("p") })            -- poignet de manche
  T:fill({ ell = { 46.0, 40.0, 1.9, 1.7, 30 } }, "s", { line = "S", t = 2 }) -- main droite
  T:fill({ ell = { 45.6, 39.4, 0.7, 0.45 } }, "C", { on = on("s") })

  -- ---- bras gauche (cote lumiere) : elle fait coucou
  local hx, hy = 19.4 - f.wx, 24.4 + f.wy
  T:fill({ ell = { hx, hy, 2.0, 2.6, -f.wx * 7 } }, "C", { line = "S", t = 2 })
  T:stroke({ hx + 1.6, hy + 1.0, hx + 2.9, hy - 0.2 }, 1.2, "C", { line = "S", t = 1 })   -- pouce
  T:fill({ ell = { hx - 0.8, hy - 0.4, 0.9, 1.4, -f.wx * 7 } }, "L", { on = on("C") })
  T:stroke({ hx + 0.3, hy - 2.0, hx + 0.3, hy - 0.6 }, 0.6, "s", { on = on("CL") })
  T:stroke({ hx - 0.8, hy - 1.8, hx - 0.8, hy - 0.6 }, 0.6, "s", { on = on("CL") })
  local wx, wy = hx + 0.4, hy + 2.6
  T:stroke({ 25,30.4, 21.8,33.4, 20.8 - f.wx * 0.4,31.2, wx,wy }, { 4.6, 3.8 }, "K", { line = "P", t = 2 })
  T:stroke({ 23.6,31, 21.8,32.6 }, 0.9, "k", { on = on("K") })
  T:stroke({ wx - 2, wy + 0.8, wx + 2, wy + 0.2 }, 1.1, "p", { on = on("K") })      -- poignet

  -- ---- la natte : elle part derriere l'oreille gauche et tombe devant
  -- l'epaule jusqu'a la taille (maillons alternes, lumiere en haut a gauche)
  local braid = {
    { 23.6, 23.2, -18 }, { 25.0, 25.2, 22 }, { 25.6, 27.4, -18 }, { 26.8, 29.5, 22 },
    { 26.8, 31.7, -18 }, { 27.6, 33.8, 22 }, { 27.4, 35.9, -18 }, { 28.0, 37.9, 22 },
  }
  for _, l in ipairs(braid) do
    local m = T:fill({ ell = { l[1], l[2], 1.75, 1.3, l[3] } }, "N", { line = "b", t = 2 })
    T:fill({ ell = { l[1] - 0.5, l[2] - 0.4, 0.9, 0.5, l[3] } }, "n", { clip = m, on = on("N") })
  end
  -- elastique et petite meche au bout
  T:fill({ ell = { 27.9, 39.6, 1.2, 0.7 } }, "P", { line = "P", t = 1 })
  T:fill({ 26.9,40.2, 29.0,40.2, 29.6,42.0, 28.2,43.2, 27.0,42.4, 26.5,41.6 }, "N", { line = "b", t = 2 })
  T:stroke({ 27.5,40.8, 27.5,42.2 }, 0.6, "n", { on = on("N") })

  -- ---- oreilles, tete (echelle HS)
  T:fill({ ell = { 22.2, 18.6, 1.5, 2.2 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 41.8, 18.6, 1.5, 2.2 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.4,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.6,16, 41.2,21, 39.2,25,
    36,27.2, 32,28.0, 28,27.2, 24.8,25, 22.8,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.6,17.5, 23.8,21, 25.2,24.2 }, 0.9, "L", H({ on = on("C") }))
  -- cheveux tires en arriere vers la natte, raie de cote, meche souple
  T:fill({ 21.8,17.6, 21.4,12.6, 23.4,8.4, 27.4,5.4, 32,4.6, 36.8,5.4, 40.6,8.4, 42.6,12.6, 42.2,17.6,
    40.8,14.0, 38.6,11.2, 35.6,10.0, 32.6,10.6, 29.4,11.8, 26.6,12.4, 24.4,14.0, 23.2,17.6 }, "N", H({ line = "B", t = 2 }))
  -- raie de cote (a droite du front) et meches
  T:stroke({ 35.4, 5.4, 35.0, 8.8, 33.6, 10.4 }, 0.7, "b", H({ on = on("N") }))
  T:stroke({ 24.2, 11.0, 27.4, 7.8, 31.4, 6.4 }, 1.0, "n", H({ on = on("N") }))
  T:stroke({ 25.6, 12.6, 28.6, 10.8, 32.0, 10.0 }, 0.7, "n", H({ on = on("N") }))
  T:fill({ 37, 5, 44, 9, 44, 18, 41.6, 16, 39.8, 11.6, 36.8, 9.6 }, "b", H({ on = on("Nn") }))
  -- meche folle sur la tempe gauche
  T:stroke({ 22.6, 13.2, 22.2, 16.4, 23.0, 19.0 }, 0.8, "N", H({ line = "b", t = 1 }))

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- puces d'oreilles dorees
  T:fill({ ell = { 22.0, 21.0, 0.7, 0.7 } }, "y", H({}))
  T:fill({ ell = { 42.0, 21.0, 0.7, 0.7 } }, "y", H({}))

  -- ---- visage : yeux cales sur la grille (bloc 2x3, reflet 1x1), petits
  -- cils, sourcils hauts et ronds ; frame « rire » : yeux plisses
  T.xf = nil
  local ey = 18 + math.floor(f.dy + 0.5)
  for i, ex in ipairs({ 27, 35 }) do
    if f.laugh then
      T:stroke({ ex - 0.4, ey + 1.8, ex + 1, ey + 0.6, ex + 2.4, ey + 1.8 }, 0.9, "E", {})
    else
      local eye = T:fill({ ell = { ex + 1, ey + 1.5, 1.05, 1.55 } }, "E", {})
      T:fill({ poly = { ex, ey, ex + 1, ey, ex + 1, ey + 1, ex, ey + 1 }, sharp = true }, "W", { clip = eye })
      local ox = (i == 1) and -1 or 1
      T:stroke({ ex + 1 + ox * 0.9, ey + 0.4, ex + 1 + ox * 1.5, ey + 0.1 }, 0.6, "E", {})
    end
  end
  T:stroke({ 25.8, ey - 2.2, 27.8, ey - 3.0, 29.6, ey - 2.4 }, 0.7, "b", { on = on("CsL") })
  T:stroke({ 34.4, ey - 2.4, 36.2, ey - 3.0, 38.2, ey - 2.2 }, 0.7, "b", { on = on("CsL") })
  T:fill({ ell = { 25.4, ey + 4.4, 1.4, 0.8 } }, "1", { on = on("CL") })
  T:fill({ ell = { 38.6, ey + 4.4, 1.3, 0.8 } }, "1", { on = on("Cs") })
  T:stroke({ 32.6, ey + 2.4, 33.0, ey + 3.4 }, 0.7, "s", { on = on("C") })
  -- grand sourire : bouche ouverte en demi-lune, langue rose
  local mouth = T:fill({ poly = { 29.4, ey + 4.9, 34.6, ey + 4.9, 34.0, ey + 6.1, 33.0, ey + 6.9, 32, ey + 7.1,
    31.0, ey + 6.9, 30.0, ey + 6.1 } }, "i", { on = on("Cs1L") })
  T:fill({ ell = { 32.0, ey + 6.8, 1.4, 0.7 } }, "6", { clip = mouth })

  return T.cv
end

-- Respiration ; la main gauche fait coucou ; frame 3 : elle rit (yeux plisses)
local FRAMES = {
  { name = "attente1", dy = 0,     wx = 0,   wy = 0,   laugh = false },
  { name = "attente2", dy = -1/3,  wx = 1.0, wy = 0.2, laugh = false },
  { name = "attente3", dy = -2/3,  wx = 1.8, wy = 0.6, laugh = true },
  { name = "attente4", dy = -1/3,  wx = 1.0, wy = 0.2, laugh = false },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_chatchoux.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "ChatChoux (salon de la maison de la Moselle) : attente (respiration, coucou, rire), genere par chatchoux.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussons ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_chatchoux.pxs")

end)
