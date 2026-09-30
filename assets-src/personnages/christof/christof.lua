-- Christof : PNJ du Laboratoire mecatronique (DLR). Humain allemand
-- rigolo, ancien chef de stage de ChatChoux, qui parle anglais
-- (GAME_DESIGN.md, section 2). Aucune apparence fixee par l'utilisateur :
-- creation originale, meme construction que Geoffrey et Charel
-- (assets-src/personnages/charel/charel.lua).
--
--   .\ase.ps1 lua assets-src\personnages\christof\christof.lua --out assets-src\personnages\christof
--   (ECRASE npc_christof.pxs : ne plus le relancer apres retouche manuelle)
--
-- Proposition : un ingenieur jovial, cheveux blond paille en epis
-- ebouriffes, lunettes rondes, grand sourire, blouse de labo blanche
-- ouverte (#f2f2ee, la teinte du placeholder : le test de fumee la cherche
-- a l'ecran pour taper dessus) sur un t-shirt bleu canard, stylo dans la
-- poche de poitrine, pantalon gris, chaussures de securite. Il tient une
-- tablette contre lui (l'ecran montre la tete du Kehrbot) et fait « hello »
-- de l'autre main : c'est son animation d'attente, avec la respiration.
-- Il se tient pres du bras robotique (LaboMecatroniqueInterior.christofSpot).
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_christof.png", 4, 192, 288, 64, 96). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 48) : bas des chaussures ligne 60.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Christof : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b8715a    # peau : ombre profonde",
  "s #d9967a    # peau : ombre",
  "C #f0c29e    # peau : base",
  "L #fadbbd    # peau : lumiere",
  "1 #e98f84    # joues",
  "i #8e3f3c    # bouche",
  "B #a0742a    # cheveux blond paille : ombre profonde",
  "b #d3a445    # cheveux : ombre",
  "N #eccb6c    # cheveux : base",
  "n #f8e7a6    # cheveux : lumiere",
  "o #4a3530    # monture des lunettes",
  "t #f2f2ee    # blouse blanche (couleur du placeholder)",
  "T #cfd3d8    # blouse : ombre",
  "4 #9fa6b0    # blouse : ombre profonde",
  "u #ffffff    # blouse : lumiere",
  "c #2f7f8c    # t-shirt bleu canard",
  "Q #1f5a66    # t-shirt : ombre",
  "m #5b5d66    # pantalon gris",
  "M #3f4048    # pantalon : ombre",
  "A #3a2a24    # chaussures",
  "a #6a4c3c    # chaussures : reflet",
  "k #2c2f38    # tablette : coque",
  "K #4a4f5c    # tablette : bord",
  "v #7fd8e2    # tablette : ecran",
  "V #b9eff4    # ecran : lumiere",
  "g #2f9b78    # yeux du Kehrbot sur l'ecran",
  "p #3b6fd1    # stylo bleu",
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
  T:fill({ ell = { 28.2, 58.3, 3.8, 2.0 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 35.8, 58.3, 3.8, 2.0 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 27.2, 57.6, 1.3, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ ell = { 34.8, 57.6, 1.3, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ poly = { 25.4,41.6, 31.8,41.6, 31.4,57.4, 25.9,57.4 }, sharp = true }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ poly = { 32.2,41.6, 38.6,41.6, 38.1,57.4, 32.6,57.4 }, sharp = true }, "M", { line = "A", t = 2, xf = fix })

  -- ---- t-shirt bleu canard (visible dans l'ouverture de la blouse)
  T:fill({ 30,28, 27,28.5, 24.8,29.8, 24,32, 24.2,37, 24.4,41.6, 24.6,43.4, "c", 32,43.8, 39.4,43.4, "c",
    39.6,41.6, 39.8,37, 40,32, 39.2,29.8, 37,28.5, 34,28 }, "c", { line = "Q", t = 2 })
  T:fill({ poly = { 32.8,28, 42,28, 42,46, 32.8,46 } }, "Q", { on = on("c") })

  -- ---- blouse de labo ouverte : deux pans jusqu'a mi-cuisse
  local coatL = T:fill({ poly = { 30.6,28.2, 27.4,28.4, 24.8,29.6, 23.8,32.4, 23.5,38, 23.2,44, 22.8,50.4,
    30.4,50.6, 30.6,44, 30.8,37, 30.9,31.6 }, sharp = true }, "t", { line = "4", t = 2 })
  local coatR = T:fill({ poly = { 33.4,28.2, 36.6,28.4, 39.2,29.6, 40.2,32.4, 40.5,38, 40.8,44, 41.2,50.4,
    33.6,50.6, 33.4,44, 33.2,37, 33.1,31.6 }, sharp = true }, "T", { line = "4", t = 2 })
  -- lumiere sur le pan gauche, ombre sur son bord interieur
  T:stroke({ 25.2,31, 24.8,38, 24.6,48.8 }, 1.0, "u", { clip = coatL, on = on("t") })
  T:stroke({ 29.6,33, 29.5,40, 29.4,49.6 }, 0.9, "T", { clip = coatL, on = on("t") })
  T:stroke({ 34.4,33, 34.5,40, 34.6,49.6 }, 0.9, "t", { clip = coatR, on = on("T") })
  -- revers (col a cran) : triangles plus sombres pres du cou
  T:fill({ poly = { 30.8,28.6, 28.4,29, 28.8,33.4, 30.8,35.4 }, sharp = true }, "T", { clip = coatL, on = on("tu") })
  T:fill({ poly = { 33.2,28.6, 35.6,29, 35.2,33.4, 33.2,35.4 }, sharp = true }, "4", { clip = coatR, on = on("T") })
  -- poche de poitrine avec un stylo bleu, poches basses
  T:stroke({ 25.6,34.6, 28.6,34.6 }, 0.7, "T", { clip = coatL, on = on("tu") })
  T:fill({ poly = { 26.4,31.6, 27.2,31.6, 27.2,34.4, 26.4,34.4 }, sharp = true }, "p", { line = "O", t = 1 })
  T:stroke({ 35.4,44.2, 39.2,44.2 }, 0.7, "4", { clip = coatR, on = on("Tt") })
  T:stroke({ 24.6,44.2, 28.6,44.2 }, 0.7, "T", { clip = coatL, on = on("tu") })

  -- ---- cou
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.6, 29.8,29.6 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,27.2, 29.8,27.2 }, sharp = true }, "S", { on = on("s") })
  -- encolure du t-shirt
  T:stroke({ 29.6,28.8, 32,30.2, 34.4,28.8 }, 1.0, "Q", { on = on("sS") })

  -- ---- bras gauche (cote lumiere) : manche blanche, tient la tablette
  T:stroke({ 25,30.6, 23.6,34.6, 24,38.4 }, { 4.8, 4.4 }, "t", { line = "4", t = 2 })
  T:stroke({ 24.2,31.6, 23.2,35 }, 1.0, "u", { on = on("t") })
  T:stroke({ 22.4,37.6, 26,38.6 }, 1.3, "T", { on = on("tu") })   -- poignet de manche

  -- ---- tablette tenue contre le ventre, un peu penchee ; l'ecran montre
  -- la tete du Kehrbot (deux yeux menthe)
  local tab = T:fill({ poly = { 24.6,36.2, 31.6,35.2, 32.4,42.2, 25.4,43.2 }, sharp = true }, "k", { line = "O", t = 2 })
  local scr = T:fill({ poly = { 25.9,37.3, 30.6,36.6, 31.2,41.2, 26.5,41.9 }, sharp = true }, "v", { clip = tab })
  T:stroke({ 26.4,38.2, 28.4,37.9 }, 0.7, "V", { clip = scr })
  T:fill({ ell = { 27.6, 39.9, 0.55, 0.75 } }, "g", { clip = scr })
  T:fill({ ell = { 29.7, 39.6, 0.55, 0.75 } }, "g", { clip = scr })
  -- main gauche qui la tient par le bord
  T:fill({ ell = { 25.4, 39.2, 1.9, 1.8 } }, "C", { line = "S", t = 2 })
  T:fill({ ell = { 25.0, 38.7, 0.8, 0.5 } }, "L", { on = on("C") })

  -- ---- bras droit (cote ombre) : il fait « hello »
  local hx, hy = 44.6 + f.wx, 24.6 + f.wy
  -- main ouverte (dessinee avant la manche, qui recouvre le poignet) :
  -- paume, doigts serres et pouce ecarte
  T:fill({ ell = { hx, hy, 2.0, 2.6, f.wx * 7 } }, "C", { line = "S", t = 2 })
  T:stroke({ hx - 1.6, hy + 1.0, hx - 2.9, hy - 0.2 }, 1.2, "C", { line = "S", t = 1 })
  T:fill({ ell = { hx + 0.8, hy + 0.6, 1.0, 1.8, f.wx * 7 } }, "s", { on = on("C") })
  T:stroke({ hx - 0.3, hy - 2.0, hx - 0.3, hy - 0.6 }, 0.6, "s", { on = on("C") })
  T:stroke({ hx + 0.8, hy - 1.8, hx + 0.8, hy - 0.6 }, 0.6, "S", { on = on("Cs") })
  -- manche blanche jusqu'au poignet : epaule, coude, avant-bras leve
  local wx, wy = hx - 0.4, hy + 2.6
  T:stroke({ 39,30.4, 42.2,33.4, 43.2 + f.wx * 0.4,31.2, wx,wy }, { 4.6, 3.8 }, "T", { line = "4", t = 2 })
  T:stroke({ 40.4,31, 42.2,32.6 }, 0.9, "t", { on = on("T") })
  T:stroke({ wx - 2, wy + 0.2, wx + 2, wy + 0.8 }, 1.1, "4", { on = on("T") })    -- poignet de manche

  -- ---- oreilles, tete (echelle HS)
  T:fill({ ell = { 22, 18.6, 1.6, 2.3 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 42, 18.6, 1.6, 2.3 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.2,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.8,16, 41.4,21, 39.4,25,
    36,27.4, 32,28.2, 28,27.4, 24.6,25, 22.6,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.4,17.5, 23.6,21, 25,24.2 }, 0.9, "L", H({ on = on("C") }))

  -- ---- cheveux blond paille en epis ebouriffes, courts sur les tempes
  local hairPts = { 21.8,16.8, 21.2,12.6, "c", 20.2,10.8, 22.4,9.8, "c", 22.6,7.4, 25.4,6.2, "c", 25.2,3.2, 28.4,4.6, "c",
    30.6,1.8, 32.6,4.0, "c", 35.4,1.6, 36.6,4.6, "c", 40,3.8, 40.2,6.8, "c", 43.4,7.4, 42.6,10.2, "c", 44.2,12.2,
    42.8,14.6, 42.6,17.2, 41.6,17.2, 41,13.8, "c", 39.4,12.4, 37.6,11.4, "c", 36.4,12.6, 34.4,11.2, "c", 32.6,12.4,
    30.8,10.8, "c", 28.6,12.2, 27.2,10.6, "c", 25.8,12.6, 24.4,13.4, "c", 23.2,17.2 }
  local hairShadow = {}
  do
    local idx = 0
    for _, v in ipairs(hairPts) do
      if v == "c" then hairShadow[#hairShadow + 1] = v
      else
        idx = idx + 1
        hairShadow[#hairShadow + 1] = (idx % 2 == 0) and (v + 1.2) or v
      end
    end
  end
  T:fill(hairShadow, "s", H({ on = on("CL") }))
  T:fill(hairPts, "N", H({ line = "B", t = 2 }))
  -- meches claires (lumiere en haut a gauche) et ombre a droite
  T:stroke({ 23.4,10.4, 25.2,7.8, 27.4,6.4 }, 1.3, "n", H({ on = on("N") }))
  T:stroke({ 28.6,5.8, 30.6,4.2 }, 1.0, "n", H({ on = on("N") }))
  T:stroke({ 26.4,9.6, 29.2,8.2, 32.4,7.4 }, 0.8, "n", H({ on = on("N") }))
  T:fill({ 37,4, 45,7, 45,18, 41.8,17, 41,13, 38.4,10.6, 35.4,8.6 }, "b", H({ on = on("Nn") }))
  T:stroke({ 30.8,9.6, 31.6,7.2 }, 0.7, "b", H({ on = on("Nn") }))
  T:stroke({ 35.2,9.6, 36.2,7.4 }, 0.7, "B", H({ on = on("Nnb") }))

  -- ---- visage : yeux cales sur la grille des unites (bloc 2x3, reflet 1x1)
  local ey = 18.5 + f.dy
  for _, ex in ipairs({ 28, 36 }) do
    local eye = T:fill({ ell = { ex, ey, 1.05, 1.55 } }, "E", { xf = fix })
    T:fill({ poly = { ex - 1, ey - 1.5, ex, ey - 1.5, ex, ey - 0.5, ex - 1, ey - 0.5 }, sharp = true }, "W", { clip = eye, xf = fix })
  end
  -- lunettes rondes : monture fine autour des yeux, pont sur le nez, branches
  for _, ex in ipairs({ 28, 36 }) do
    local ring = T:mask({ ell = { ex, ey, 3.0, 2.9 } }, fix)
    local inner = T:mask({ ell = { ex, ey, 2.35, 2.25 } }, fix)
    for key in pairs(inner) do ring[key] = nil end
    T:paint(ring, "o", { on = on("CsLSNnb1") })
  end
  T:stroke({ 31, ey - 0.4, 32, ey - 0.9, 33, ey - 0.4 }, 0.7, "o", { xf = fix, on = on("CsL") })
  T:stroke({ 25, ey - 0.6, 23.2, ey - 1.2 }, 0.7, "o", { xf = fix, on = on("CsLN") })
  T:stroke({ 39, ey - 0.6, 40.8, ey - 1.2 }, 0.7, "o", { xf = fix, on = on("CsLNb") })
  -- sourcils blonds releves (air rigolo)
  T:stroke({ 25.8,14.4, 27.8,13.6, 29.8,14.2 }, 0.8, "b", H({ on = on("CsL") }))
  T:stroke({ 34.2,14.2, 36.2,13.6, 38.2,14.4 }, 0.8, "b", H({ on = on("CsL") }))
  -- joues, nez, grand sourire
  T:fill({ ell = { 25.2, 23.0, 1.4, 0.8 } }, "1", H({ on = on("CL") }))
  T:fill({ ell = { 38.8, 23.0, 1.3, 0.8 } }, "1", H({ on = on("Cs") }))
  T:stroke({ 32.6,20.4, 33,21.6 }, 0.75, "s", H({ on = on("C") }))
  T:stroke({ 28.8,23.2, 30.4,24.9, 32.2,25.4, 34,24.9, 35.6,23.2 }, 0.95, "i", H({ on = on("Cs1") }))

  -- ---- contour de silhouette
  T:silhouette("O", 2)
  return T.cv
end

-- ------------------------------------------------------------- frames
-- Respiration, et la main droite qui se balance de gauche a droite (hello).
local FRAMES = {
  { name = "attente1", dy = 0,     wx = 0,    wy = 0 },
  { name = "attente2", dy = -1/3,  wx = 1.0,  wy = 0.2 },
  { name = "attente3", dy = -2/3,  wx = 1.8,  wy = 0.6 },
  { name = "attente4", dy = -1/3,  wx = 1.0,  wy = 0.2 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_christof.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Christof (DLR) : attente (respiration, il fait hello), genere par christof.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_christof.pxs")

end)
