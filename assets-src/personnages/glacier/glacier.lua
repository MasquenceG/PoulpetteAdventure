-- Glacier : PNJ du stand « Gelats Sóller » (Port de Soller, exterieur). Des
-- Touristes squattent sa terrasse (quete facultative, GAME_DESIGN.md section
-- 6) ; il offre une Glace a l'orange. Creation originale, meme construction
-- que la Serveuse (assets-src/personnages/serveuse/serveuse.lua).
--
--   .\ase.ps1 lua assets-src\personnages\glacier\glacier.lua --out assets-src\personnages\glacier
--   (ECRASE npc_glacier.pxs : ne plus le relancer apres retouche manuelle)
--
-- Proposition : un jeune Majorquin souriant, peau halee, boucles brunes sous
-- un calot de papier blanc a liseré orange, fine moustache ; chemise blanche
-- a manches courtes, tablier raye orange et blanc (les oranges de Soller),
-- pantalon marine. Il tend un cornet surmonte d'une boule orange (main droite)
-- et tient sa cuillere a glace (main gauche). Attente : il respire, le
-- cornet se leve (« Una gelat ? ») une frame sur quatre, sourcils hauts.
-- Les teintes du Touriste (#7fb4d9...) et de Bebe-Poulpette (#f08a3c), que
-- les tests comptent a Soller, n'y sont pas.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_glacier.png", 4, 192, 288, 64, 96). Cercle de collision Npc (rayon
-- 12) centre sur le cadre (32, 48) : bas des chaussures ligne 60. Il se tient
-- derriere le stand (Soller.ts::glacierSpot), dessine par-dessus lui : rien
-- au-dessous de la taille ne doit compter pour la lecture.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Glacier : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #8e5236    # peau halee : ombre profonde",
  "s #b06c48    # peau : ombre",
  "C #cf8a62    # peau : base",
  "L #e6ad84    # peau : lumiere",
  "1 #dc6e5e    # joues",
  "i #7e2a2a    # bouche",
  "B #1e1412    # boucles, moustache : ombre profonde",
  "b #33221c    # boucles : ombre",
  "N #4a3328    # boucles : base",
  "n #6a4a3a    # boucles : lumiere",
  "w #fbfaf5    # chemise, calot, tablier : blanc",
  "T #cdc8ba    # blanc : ombre",
  "4 #948d7f    # blanc : ombre profonde",
  "R #e8742a    # orange (liseré, rayures)",
  "r #f59a4c    # orange : lumiere",
  "5 #b04e18    # orange : ombre",
  "m #2f3a52    # pantalon marine",
  "M #222a3c    # pantalon : ombre",
  "A #2e221d    # chaussures",
  "c #c98a3e    # cornet gaufre",
  "k #8a5220    # cornet : quadrillage",
  "K #e8b86a    # cornet : lumiere",
  "o #f7b25a    # glace a l'orange",
  "j #e07e2a    # glace : ombre",
  "J #fcd892    # glace : lumiere",
  "g #a9b0b8    # cuillere a glace (inox)",
  "G #6e757e    # inox : ombre",
  "",
}, "\n")

local HS = 0.9

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end

  -- ---- chaussures et jambes (fixes)
  T:fill({ ell = { 28.0, 58.3, 3.8, 1.9 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 36.0, 58.3, 3.8, 1.9 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ poly = { 25.2,43, 31.8,43, 31.4,57.4, 25.8,57.4 }, sharp = true }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ poly = { 32.2,43, 38.8,43, 38.2,57.4, 32.6,57.4 }, sharp = true }, "M", { line = "A", t = 2, xf = fix })

  -- ---- chemise blanche (torse droit, epaules carrees)
  local shirt = T:fill({ 30,27.8, 26.4,28.4, 23.8,30.0, 23.2,33, 23.6,38, 24.2,44.2, "c", 39.8,44.2, "c", 40.4,38, 40.8,33, 40.2,30.0, 37.6,28.4, 34,27.8 }, "w", { line = "T", t = 2 })
  T:fill({ 37.0, 27, 44, 27, 44, 46, 37.6, 46 }, "T", { clip = shirt, on = on("w") })

  -- ---- tablier raye orange et blanc (de la poitrine aux cuisses)
  local apron = T:fill({ poly = { 27.0,33.4, 37.0,33.4, 38.6,47.6, 32,48.2, 25.4,47.6 }, sharp = true }, "w", { line = "4", t = 2 })
  for k = 0, 4 do
    local x = 26.6 + k * 2.4
    T:stroke({ x, 33, x + (x - 32) * 0.12, 48.4 }, 1.1, (k == 4) and "5" or "R", { clip = apron, on = on("w") })
  end
  T:fill({ 35.0, 33, 40, 33, 40, 49, 35.6, 49 }, "T", { clip = apron, on = on("w") })
  T:fill({ 35.0, 33, 40, 33, 40, 49, 35.6, 49 }, "5", { clip = apron, on = on("R") })
  T:stroke({ 27.2, 33.6, 25.6, 30.0 }, 0.8, "4", {})                                    -- cordons au cou
  T:stroke({ 36.8, 33.6, 38.4, 30.0 }, 0.8, "4", {})
  T:stroke({ 24.6, 39.6, 39.4, 39.6 }, 0.8, "4", { on = on("wTR5") })                   -- cordon a la taille

  -- ---- cou, col ouvert
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.0, 29.8,29.0 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,26.6, 29.8,26.6 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 28.6,27.4, 32,31.6, 35.4,27.4, 34.4,26.6, 32,29.0, 29.6,26.6 }, sharp = true }, "w", { line = "T", t = 1 })

  -- ---- bras gauche (cote lumiere) : manche courte, cuillere a glace
  T:fill({ ell = { 24.6, 30.6, 3.0, 2.8 } }, "w", { line = "T", t = 2 })
  T:stroke({ 23.8, 33.0, 22.8, 37.6, 23.0, 41.6 }, { 2.8, 2.6 }, "C", { line = "S", t = 2 })
  T:stroke({ 23.4, 41.6, 22.4, 45.8 }, 0.9, "g", { line = "G", t = 1 })                 -- manche de la cuillere
  T:fill({ ell = { 22.2, 46.8, 1.7, 1.3 } }, "g", { line = "G", t = 1 })               -- cuilleron
  T:fill({ ell = { 21.6, 46.4, 0.6, 0.4 } }, "w", { on = on("g") })
  T:fill({ ell = { 23.2, 42.4, 1.8, 1.7 } }, "C", { line = "S", t = 2 })               -- main gauche

  -- ---- bras droit : tend le cornet, boule orange (se leve en frame 3)
  T:fill({ ell = { 39.4, 30.6, 3.0, 2.8 } }, "T", { line = "4", t = 2 })
  local hx, hy = 41.6, 35.6 + f.cone
  T:stroke({ 40.2, 33.0, 42.8, hy + 4.4, hx + 0.4, hy + 4.4 }, { 2.8, 2.6 }, "s", { line = "S", t = 2 })
  -- cornet (pointe en bas, tenu par la main), puis la boule
  local cone = T:fill({ poly = { hx - 2.5, hy - 1.8, hx + 2.5, hy - 1.8, hx + 0.1, hy + 4.6 }, sharp = true }, "c", { line = "k", t = 1 })
  T:stroke({ hx - 1.6, hy - 1.4, hx + 1.0, hy + 2.2 }, 0.45, "k", { clip = cone, on = on("c") })
  T:stroke({ hx + 1.6, hy - 1.4, hx - 0.8, hy + 2.2 }, 0.45, "k", { clip = cone, on = on("c") })
  T:fill({ ell = { hx - 1.0, hy - 1.4, 0.7, 0.4 } }, "K", { clip = cone })
  local sc = T:fill({ ell = { hx, hy - 3.6, 2.6, 2.3 } }, "o", { line = "j", t = 2 })
  T:fill({ ell = { hx - 0.8, hy - 4.4, 1.0, 0.8 } }, "J", { clip = sc, on = on("o") })
  T:fill({ ell = { hx + 0.4, hy + 4.4, 1.6, 1.4 } }, "s", { line = "S", t = 2 })        -- main droite

  -- ---- oreilles, tete (echelle HS)
  T:fill({ ell = { 22.2, 18.6, 1.5, 2.2 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 41.8, 18.6, 1.5, 2.2 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.4,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.6,16, 41.2,21, 39.4,25,
    36,27.4, 32,28.2, 28,27.4, 24.6,25, 22.8,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  -- boucles brunes (tempes, nuque, meche sur le front)
  for _, c in ipairs({ { 22.6, 12.6, 2.4, 2.6 }, { 22.2, 16.2, 1.7, 2.0 }, { 41.4, 12.6, 2.4, 2.6 }, { 41.8, 16.2, 1.7, 2.0 } }) do
    T:fill({ ell = c }, "N", H({ line = "B", t = 2 }))
  end
  T:fill({ 23.2,12.4, 24.6,8.8, 28.4,6.8, 32,6.4, 36,6.8, 39.6,8.8, 40.8,12.4, 37.8,11.0, 34.4,10.6, 31.4,11.8, 28.6,10.6, 25.6,11.4 }, "N", H({ line = "B", t = 2 }))
  T:stroke({ 26.2, 9.0, 29.4, 7.6 }, 0.9, "n", H({ on = on("N") }))
  T:stroke({ 22.0, 11.6, 22.8, 13.6 }, 0.7, "n", H({ on = on("N") }))
  T:fill({ 36, 5, 44, 9, 44, 18, 41.6, 16, 39.8, 11.6, 36.4, 9.6 }, "b", H({ on = on("Nn") }))
  -- calot de papier blanc, un peu de biais, liseré orange
  local cap = T:fill({ poly = { 23.8,9.4, 25.2,5.0, 31.0,3.2, 38.6,3.6, 41.0,8.0, 40.2,9.6, 32,8.6 } }, "w", H({ line = "T", t = 2 }))
  T:fill({ 35.6, 2, 44, 2, 44, 11, 37.2, 11 }, "T", H({ clip = cap, on = on("w") }))
  T:stroke({ 24.2, 8.8, 32, 7.8, 40.4, 8.8 }, 1.1, "R", H({ clip = cap }))
  T:stroke({ 31.2, 3.8, 32.0, 7.2 }, 0.5, "T", H({ clip = cap, on = on("w") }))         -- pli du calot

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- visage : yeux (bloc 2x3, reflet 1x1), sourcils (hauts en frame 3),
  -- fine moustache, grand sourire
  T.xf = nil
  local ey = 18 + math.floor(f.dy + 0.5)
  for _, ex in ipairs({ 27, 35 }) do
    local eye = T:fill({ ell = { ex + 1, ey + 1.5, 1.05, 1.55 } }, "E", {})
    T:fill({ poly = { ex, ey, ex + 1, ey, ex + 1, ey + 1, ex, ey + 1 }, sharp = true }, "W", { clip = eye })
  end
  local br = f.brow
  T:stroke({ 25.6, ey - 1.6 - br, 27.8, ey - 2.6 - br, 29.8, ey - 2.0 - br }, 0.9, "B", { on = on("CsL") })
  T:stroke({ 34.2, ey - 2.0 - br, 36.2, ey - 2.6 - br, 38.4, ey - 1.6 - br }, 0.9, "B", { on = on("CsL") })
  T:fill({ ell = { 25.4, ey + 4.4, 1.4, 0.8 } }, "1", { on = on("CL") })
  T:fill({ ell = { 38.6, ey + 4.4, 1.3, 0.8 } }, "1", { on = on("Cs") })
  T:stroke({ 32.6, ey + 2.4, 33.0, ey + 3.4 }, 0.7, "s", { on = on("C") })
  T:stroke({ 29.4, ey + 4.8, 31.0, ey + 4.2, 32.4, ey + 4.6, 33.8, ey + 4.2, 35.4, ey + 4.8 }, 0.8, "b", { on = on("Cs1L") })   -- moustache
  T:stroke({ 29.8, ey + 6.0, 31.0, ey + 7.0, 32.4, ey + 7.3, 33.8, ey + 7.0, 35.0, ey + 6.0 }, 0.9, "i", { on = on("Cs1L") })

  return T.cv
end

-- Respiration ; frame 3 : il leve le cornet, sourcils hauts
local FRAMES = {
  { name = "attente1", dy = 0,    cone = 0,    brow = 0 },
  { name = "attente2", dy = -1/3, cone = -1/3, brow = 0 },
  { name = "attente3", dy = -2/3, cone = -2.4, brow = 0.8 },
  { name = "attente4", dy = -1/3, cone = -1/3, brow = 0.2 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_glacier.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Glacier (stand Gelats Soller, Port de Soller) : attente (respiration, cornet tendu), genere par glacier.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_glacier.pxs")

end)
