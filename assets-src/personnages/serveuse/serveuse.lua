-- Serveuse : PNJ du Restaurant de paella (Port de Soller). Une serveuse
-- humaine ; son « Oh, mon prochain repas ! » fait fuir Poulpette, mais c'est
-- une blague de serveuse gourmande, pas une menace (GAME_DESIGN.md, section
-- 2 : ton valide, clin d'oeil rassurant). Creation originale, meme
-- construction que Christof (assets-src/personnages/christof/christof.lua).
--
--   .\ase.ps1 lua assets-src\personnages\serveuse\serveuse.lua --out assets-src\personnages\serveuse
--   (ECRASE npc_serveuse.pxs : ne plus le relancer apres retouche manuelle)
--
-- Proposition : une Majorquine souriante, peau halee, cheveux bruns en
-- chignon pique d'un oeillet rouge, petites creoles dorees ; chemisier blanc
-- casse a manches bouffantes (#d9d4c8, la teinte du placeholder), jupe rouge
-- aux genoux sous un petit tablier blanc a poche, ballerines. Elle tient son
-- carnet de commandes et un crayon. Attente : elle respire, note la
-- commande (le crayon bouge), et cligne de l'oeil (clin d'oeil rassurant)
-- une frame sur quatre.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_serveuse.png", 4, 192, 288, 64, 96). Cercle de collision Npc (rayon
-- 12) centre sur le cadre (32, 48) : bas des chaussures ligne 60. PNJ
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
  "# Serveuse : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #9a5a3c    # peau halee : ombre profonde",
  "s #bf7a56    # peau : ombre",
  "C #dc9c74    # peau : base",
  "L #efbf98    # peau : lumiere",
  "1 #e3746a    # joues",
  "i #8e2f34    # bouche",
  "B #2a1a16    # cheveux bruns : ombre profonde",
  "b #43281f    # cheveux : ombre",
  "N #61392a    # cheveux : base",
  "n #87553c    # cheveux : lumiere",
  "t #d9d4c8    # chemisier : base (couleur du placeholder)",
  "u #f4f1ea    # chemisier : lumiere",
  "T #b3ac9e    # chemisier : ombre",
  "4 #8a8275    # chemisier : ombre profonde",
  "R #c8433a    # jupe rouge, oeillet",
  "r #e5675a    # rouge : lumiere",
  "5 #8f2a2a    # rouge : ombre",
  "w #fbfaf5    # tablier blanc",
  "W #ffffff    # reflets",
  "k #2b2530    # ballerines",
  "y #e8b830    # creoles dorees",
  "p #f7f2e2    # carnet",
  "P #b9b1a0    # carnet : tranche, lignes",
  "g #4f7a3a    # tige de l'oeillet",
  "x #e0a050    # crayon",
  "",
}, "\n")

local HS = 0.9

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end

  -- ---- ballerines et jambes (fixes)
  T:fill({ ell = { 28.6, 58.6, 3.0, 1.6 } }, "k", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 35.4, 58.6, 3.0, 1.6 } }, "k", { line = "O", t = 2, xf = fix })
  T:fill({ poly = { 27.0,47, 30.4,47, 30.0,57.8, 27.6,57.8 }, sharp = true }, "C", { line = "S", t = 2, xf = fix })
  T:fill({ poly = { 33.6,47, 37.0,47, 36.4,57.8, 34.0,57.8 }, sharp = true }, "s", { line = "S", t = 2, xf = fix })

  -- ---- jupe rouge aux genoux (legerement evasee)
  local skirt = T:fill({ poly = { 25.0,38.4, 39.0,38.4, 41.6,50.0, 32,50.8, 22.4,50.0 }, sharp = true }, "R", { line = "5", t = 2 })
  T:fill({ 20, 38, 26.6, 38, 25.4, 52, 20, 52 }, "r", { clip = skirt, on = on("R") })
  T:fill({ 37.4, 38, 44, 38, 44, 52, 38.6, 52 }, "5", { clip = skirt, on = on("R") })
  T:stroke({ 29.0, 41, 28.2, 50.2 }, 0.6, "5", { clip = skirt, on = on("Rr") })     -- plis
  T:stroke({ 35.2, 41, 36.0, 50.2 }, 0.6, "5", { clip = skirt, on = on("R") })

  -- ---- chemisier blanc casse (taille marquee)
  local blouse = T:fill({ 30,28, 27.2,28.6, 25.0,30.2, 24.6,33, 25.4,36.6, 25.4,39.6, "c", 38.6,39.6, "c", 38.6,36.6, 39.4,33, 39.0,30.2, 36.8,28.6, 34,28 }, "t", { line = "T", t = 2 })
  T:fill({ 20, 27, 27.6, 27, 27.2, 41, 20, 41 }, "u", { clip = blouse, on = on("t") })
  T:fill({ 36.6, 27, 44, 27, 44, 41, 37, 41 }, "T", { clip = blouse, on = on("t") })
  T:stroke({ 32, 31.6, 32, 39.4 }, 0.6, "T", { clip = blouse, on = on("tu") })
  -- ceinture de la jupe
  T:fill({ poly = { 25.2,38.4, 38.8,38.4, 38.8,40.0, 25.2,40.0 }, sharp = true }, "5", {})

  -- ---- petit tablier blanc a poche, sur la jupe
  local apron = T:fill({ poly = { 27.0,39.4, 37.0,39.4, 37.8,47.4, 32,48.0, 26.2,47.4 }, sharp = true }, "w", { line = "T", t = 2 })
  T:fill({ 35, 39, 40, 39, 40, 49, 35.4, 49 }, "t", { clip = apron, on = on("w") })
  T:stroke({ 28.6, 43.2, 31.6, 43.2 }, 0.6, "T", { clip = apron, on = on("wt") })
  -- le crayon range dans la poche, quand il n'est pas en main ? (toujours en main ici)

  -- ---- cou et encolure en V
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.4, 29.8,29.4 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,26.8, 29.8,26.8 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 29.6,28.2, 34.4,28.2, 32,31.4 }, sharp = true }, "s", {})

  -- ---- bras gauche (cote lumiere) : manche bouffante, tient le carnet
  T:fill({ ell = { 25.0, 30.8, 3.0, 2.6 } }, "u", { line = "T", t = 2 })
  T:stroke({ 24.4, 32.8, 23.6, 35.8, 26.4, 36.8 }, { 2.8, 2.6 }, "C", { line = "S", t = 2 })
  -- carnet de commandes, un peu penche
  local pad = T:fill({ poly = { 25.6,32.6, 31.0,32.0, 31.6,37.8, 26.2,38.4 }, sharp = true }, "p", { line = "O", t = 2 })
  T:stroke({ 26.6, 34.4, 30.2, 34.0 }, 0.5, "P", { clip = pad })
  T:stroke({ 26.8, 35.8, 30.4, 35.4 }, 0.5, "P", { clip = pad })
  T:fill({ ell = { 26.4, 37.0, 1.6, 1.4 } }, "C", { line = "S", t = 2 })       -- main gauche

  -- ---- bras droit : manche bouffante, crayon qui note
  T:fill({ ell = { 39.0, 30.8, 3.0, 2.6 } }, "t", { line = "T", t = 2 })
  local wx, wy = 32.6 + f.px, 34.6 + f.py
  T:stroke({ 39.6, 32.8, 38.8, 36.0, wx + 1.4, wy + 0.8 }, { 2.8, 2.6 }, "s", { line = "S", t = 2 })
  T:stroke({ wx - 0.2, wy - 2.6, wx + 0.6, wy + 0.4 }, 0.8, "x", { line = "O", t = 1 })    -- crayon
  T:fill({ ell = { wx + 1.0, wy + 0.6, 1.5, 1.3 } }, "s", { line = "S", t = 2 })            -- main droite

  -- ---- chignon (derriere la tete) avec son oeillet rouge
  T:fill({ ell = { 32.6, 4.2, 4.6, 3.4 } }, "N", H({ line = "B", t = 2 }))
  T:stroke({ 30.0, 3.2, 33.4, 2.4 }, 0.9, "n", H({ on = on("N") }))

  -- ---- oreilles, tete (echelle HS)
  T:fill({ ell = { 22.2, 18.6, 1.5, 2.2 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 41.8, 18.6, 1.5, 2.2 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.4,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.6,16, 41.2,21, 39.2,25,
    36,27.2, 32,28.0, 28,27.2, 24.8,25, 22.8,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  -- cheveux tires en arriere, raie de cote, meche sur le front
  T:fill({ 21.8,17.4, 21.6,12.6, 23.6,8.6, 27.4,5.8, 32,5.0, 36.6,5.8, 40.4,8.6, 42.4,12.6, 42.2,17.4,
    40.8,14.0, 38.4,11.0, 34.6,10.2, 30.4,11.6, 26.8,12.0, 24.4,13.6, 23.2,17.4 }, "N", H({ line = "B", t = 2 }))
  T:stroke({ 24.4, 10.8, 27.6, 8.0, 31.0, 6.8 }, 1.0, "n", H({ on = on("N") }))
  T:fill({ 36, 5, 44, 9, 44, 18, 41.6, 16, 39.8, 11.6, 36.4, 9.6 }, "b", H({ on = on("Nn") }))
  -- oeillet rouge pique dans le chignon
  T:fill({ ell = { 37.8, 4.4, 2.2, 2.0 } }, "R", H({ line = "5", t = 2 }))
  T:fill({ ell = { 37.2, 3.8, 0.9, 0.7 } }, "r", H({ on = on("R") }))
  T:stroke({ 39.6, 5.8, 41.0, 7.4 }, 0.6, "g", H({}))

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- creoles dorees
  T:stroke({ 21.4, 21.4, 21.0, 23.0, 22.0, 23.8 }, 0.6, "y", H({}))
  T:stroke({ 42.6, 21.4, 43.0, 23.0, 42.0, 23.8 }, 0.6, "y", H({}))

  -- ---- visage : yeux (cales sur la grille : bloc 2x3, reflet 1x1), cils,
  -- clin d'oeil une frame sur quatre, grand sourire, joues
  T.xf = nil
  local ey = 18 + math.floor(f.dy + 0.5)
  for i, ex in ipairs({ 27, 35 }) do
    if f.wink and i == 2 then
      T:stroke({ ex - 0.4, ey + 1.6, ex + 1, ey + 0.8, ex + 2.4, ey + 1.6 }, 0.9, "E", {})
    else
      local eye = T:fill({ ell = { ex + 1, ey + 1.5, 1.05, 1.55 } }, "E", {})
      T:fill({ poly = { ex, ey, ex + 1, ey, ex + 1, ey + 1, ex, ey + 1 }, sharp = true }, "W", { clip = eye })
      -- cil vers l'exterieur
      local ox = (i == 1) and -1 or 1
      T:stroke({ ex + 1 + ox * 0.9, ey + 0.4, ex + 1 + ox * 1.6, ey + 0.0 }, 0.6, "E", {})
    end
  end
  T:stroke({ 25.8, ey - 2.0, 27.8, ey - 3.0, 29.6, ey - 2.4 }, 0.7, "b", { on = on("CsL") })
  T:stroke({ 34.4, ey - 2.4, 36.2, ey - 3.0, 38.2, ey - 2.0 }, 0.7, "b", { on = on("CsL") })
  T:fill({ ell = { 25.4, ey + 4.4, 1.4, 0.8 } }, "1", { on = on("CL") })
  T:fill({ ell = { 38.6, ey + 4.4, 1.3, 0.8 } }, "1", { on = on("Cs") })
  T:stroke({ 32.6, ey + 2.4, 33.0, ey + 3.4 }, 0.7, "s", { on = on("C") })
  T:stroke({ 30.0, ey + 5.0, 31.2, ey + 6.2, 32.4, ey + 6.5, 33.6, ey + 6.2, 34.8, ey + 5.0 }, 0.9, "i", { on = on("Cs1L") })

  return T.cv
end

-- Respiration ; le crayon note (va-et-vient) ; frame 3 : clin d'oeil
local FRAMES = {
  { name = "attente1", dy = 0,    px = 0,   py = 0,   wink = false },
  { name = "attente2", dy = -1/3, px = -1,  py = 0.6, wink = false },
  { name = "attente3", dy = -2/3, px = -2,  py = 0,   wink = true },
  { name = "attente4", dy = -1/3, px = -1,  py = 0.8, wink = false },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_serveuse.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Serveuse (Restaurant de paella, Port de Soller) : attente (respiration, elle note, clin d'oeil), genere par serveuse.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_serveuse.pxs")

end)
