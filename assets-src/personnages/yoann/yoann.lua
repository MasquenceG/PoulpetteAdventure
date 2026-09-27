-- Yoann : PNJ de la Boucherie de Yoann (Normandie). Humain, chapeau melon
-- noir, un peu enrobe, "un homme vraiment adorable" (GAME_DESIGN.md,
-- section 2). Creation originale, pas de fiche modele ; meme construction
-- que Geoffrey (assets-src/personnages/geoffrey/geoffrey.lua).
--
--   .\ase.ps1 lua assets-src\personnages\yoann\yoann.lua --out assets-src\personnages\yoann
--   (ECRASE npc_yoann.pxs : ne plus le relancer apres retouche manuelle)
--
-- Un boucher jovial : chapeau melon, visage rond aux joues roses, petite
-- moustache et sourire, noeud papillon rouge (le rouge de sa devanture),
-- veste blanche manches retroussees, tablier de boucher raye bleu et blanc
-- sur un ventre rond, mains jointes. Attente : il respire (le ventre
-- s'arrondit, les epaules montent), la tete dodeline un peu.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x80, peintes a la
-- resolution native x3 (192x240, px.tracer k = 3). Sprites.ts :
-- S("npc_yoann.png", 4, 192, 240, 64, 80). Cercle de collision Npc (rayon
-- 12) centre sur le cadre (32, 40) : bas des chaussures ligne 52.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 240
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Yoann : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b8715a    # peau : ombre profonde",
  "s #d9967a    # peau : ombre",
  "C #f0c29e    # peau : base",
  "L #fadbbd    # peau : lumiere",
  "1 #ea8a80    # joues",
  "i #8e3f3c    # bouche",
  "B #3a251c    # moustache, cheveux : ombre",
  "b #5a3a2a    # moustache, cheveux : base",
  "N #7c5439    # moustache : lumiere",
  "Q #3b3540    # chapeau melon : base",
  "q #29242c    # chapeau : ombre",
  "V #5a5262    # chapeau : lumiere",
  "v #7d7389    # chapeau : reflet",
  "Z #17131a    # ruban du chapeau",
  "t #f6f2ea    # veste blanche",
  "T #d2ccc1    # veste : ombre",
  "4 #a59e92    # veste : ombre profonde",
  "G #2d3d6b    # tablier : rayure bleue",
  "g #1f2a4e    # tablier : rayure bleue a l'ombre",
  "w #e9eef2    # tablier : blanc",
  "h #c2c9d6    # tablier : blanc a l'ombre",
  "R #c93f3a    # noeud papillon",
  "r #e8665a    # noeud : lumiere",
  "5 #8a2a2c    # noeud : ombre",
  "m #45404a    # pantalon",
  "M #2c2830    # pantalon : ombre",
  "A #3d2923    # chaussures",
  "",
}, "\n")

local function buildFrame(f)
  -- haut du corps : les epaules montent de dy, le ventre s'elargit de b
  local body = function(x, y)
    local kb = math.max(0, math.min(1, (y - 31) / 12))
    local ku = math.max(0, math.min(1, (48 - y) / 17))
    return 32 + (x - 32) * (1 + f.b * kb), y + f.dy * ku
  end
  local head = function(x, y)
    local a = math.rad(f.tilt)
    local cx, cy = 32, 30
    local dx, dy = x - cx, y - cy
    return cx + dx * math.cos(a) - dy * math.sin(a), cy + dx * math.sin(a) + dy * math.cos(a) + f.dy
  end
  local fix = function(x, y) return x, y end
  local T = px.tracer(FW, FH, K, { xf = body })
  local function Hd(o) o = o or {}; o.xf = head; return o end

  -- ---- jambes courtes et chaussures (fixes)
  T:fill({ poly = { 25,45, 39,45, 38.6,50.6, 25.4,50.6 }, sharp = true }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ poly = { 31.4,46, 32.6,46, 32.6,50.6, 31.4,50.6 }, sharp = true }, "M", { on = on("m"), xf = fix })
  T:fill({ poly = { 34,45, 39,45, 38.6,50.6, 34,50.6 }, sharp = true }, "M", { on = on("m"), xf = fix })
  T:fill({ ell = { 27.8, 50.8, 3.9, 1.4 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 36.2, 50.8, 3.9, 1.4 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 26.6, 50.2, 1.3, 0.5 } }, "N", { on = on("A"), xf = fix })

  -- ---- veste blanche (torse rond)
  T:fill({ 32,29.2, 27.2,29.6, 24,31, 22.2,34, 20.2,38.5, 19.6,42.6, 21,46.2, 25.4,48.4, 32,48.9,
    38.6,48.4, 43,46.2, 44.4,42.6, 43.8,38.5, 41.8,34, 40,31, 36.8,29.6 }, "t", { line = "4", t = 2 })
  T:fill({ poly = { 37,29, 47,29, 47,50, 34,50, 38.6,44, 40,37 } }, "T", { on = on("t") })

  -- ---- tablier raye (bavette etroite, puis il s'arrondit sur le ventre)
  local apron = T:fill({ 25.4,31.4, "c", 38.6,31.4, "c", 39.4,34.4, 42.4,38.4, 43.2,42.8, 41.8,46.4, 38.4,48.3, 32,48.9,
    25.6,48.3, 22.2,46.4, 20.8,42.8, 21.6,38.4, 24.6,34.4 }, "w", { line = "g", t = 2 })
  -- rayures : 1 unite de bleu toutes les 3 unites, bombees par le ventre
  for sx = 20.5, 44.5, 3 do
    local bow = (sx - 32) * 0.16
    T:stroke({ sx, 28, sx + bow * 0.6, 36, sx + bow, 42, sx + bow * 0.6, 48, sx, 51 }, 1.0, "G", { clip = apron, on = on("w") })
  end
  -- ombre : cote droit et bas du ventre
  local shadeR = T:mask({ 37.2,30, 46,30, 46,50, 33,50, 38.4,45, 39.8,38 })
  local shadeB = T:mask({ 20,45.2, 26,47, 32,47.4, 38,47, 44,45.2, 44,50, 20,50 })
  local swap = { w = "h", G = "g" }
  for key in pairs(apron) do
    if shadeR[key] or shadeB[key] then
      local v = T.cv.p[key]
      if swap[v] then T.cv.p[key] = swap[v] end
    end
  end
  -- cordon de taille et bretelles de la bavette
  T:stroke({ 22.2,39.4, 32,40.2, 41.8,39.4 }, 0.9, "g", { on = on("wGhg") })
  T:stroke({ 25.8,31.8, 26.8,29.6 }, 0.9, "G", { on = on("tT4") })
  T:stroke({ 38.2,31.8, 37.2,29.6 }, 0.9, "g", { on = on("tT4") })

  -- ---- bras : manche blanche retroussee puis avant-bras, mains jointes
  T:stroke({ 23,31.6, 21.2,35.6 }, { 5.4, 5.0 }, "t", { line = "4", t = 2 })
  T:stroke({ 21.2,34.8, 22.2,38.2, 25.2,40.4, 28.6,41 }, { 4.2, 3.6 }, "C", { line = "S", t = 2 })
  T:stroke({ 41,31.6, 42.8,35.6 }, { 5.4, 5.0 }, "T", { line = "4", t = 2 })
  T:stroke({ 42.8,34.8, 41.8,38.2, 38.8,40.4, 35.4,41 }, { 4.2, 3.6 }, "s", { line = "S", t = 2 })
  -- revers des manches
  T:stroke({ 19.4,35.2, 23.2,36.2 }, 1.3, "T", { on = on("tC") })
  T:stroke({ 40.8,36.2, 44.6,35.2 }, 1.3, "4", { on = on("Ts") })
  -- mains
  T:fill({ ell = { 30.2, 40.8, 2.3, 2.0 } }, "C", { line = "S", t = 2 })
  T:fill({ ell = { 33.8, 40.8, 2.3, 2.0 } }, "s", { line = "S", t = 2 })
  T:fill({ ell = { 29.6, 40.2, 0.9, 0.7 } }, "L", { on = on("C") })

  -- ---- tete ronde (dodeline)
  T:fill({ ell = { 21.8, 21.4, 1.7, 2.3 } }, "C", Hd({ line = "S", t = 2 }))
  T:fill({ ell = { 42.2, 21.4, 1.7, 2.3 } }, "s", Hd({ line = "S", t = 2 }))
  T:fill({ 22.2,19, 24,14.4, 28,12.4, 32,12, 36,12.4, 40,14.4, 41.8,19, 42,23.6, 40.2,27.6,
    36.6,30.2, 32,30.9, 27.4,30.2, 23.8,27.6, 22,23.6 }, "C", Hd({ line = "S", t = 2 }))
  T:fill({ 38.8,15, 44,15, 44,27, 38,30.4, 33,31.6, 37.8,27.4, 39.9,23 }, "s", Hd({ on = on("C") }))
  T:stroke({ 23.4,19.4, 23.4,23.6, 25,27 }, 0.9, "L", Hd({ on = on("C") }))
  -- favoris sous le chapeau
  T:stroke({ 22.8,15.2, 22.6,19.6 }, 1.8, "b", Hd({ on = on("CLsS") }))
  T:stroke({ 41.2,15.2, 41.4,19.6 }, 1.8, "B", Hd({ on = on("CLsS") }))

  -- ---- chapeau melon : bord, calotte ronde, ruban
  T:fill({ ell = { 32, 14.4, 12.2, 2.3 } }, "Q", Hd({ line = "q", t = 2 }))
  T:fill({ ell = { 32, 10.8, 8.4, 6.4 } }, "Q", Hd({ line = "q", t = 2 }))
  T:fill({ poly = { 23.6,12.2, 40.4,12.2, 40.4,14.2, 23.6,14.2 }, sharp = true }, "Q", Hd())
  T:stroke({ 23.9,12.6, 32,13.1, 40.1,12.6 }, 1.5, "Z", Hd())
  T:fill({ 36.4,5.4, 42,8, 42,13, 38.6,12.4, 39.4,9 }, "q", Hd({ on = on("Q") }))
  T:stroke({ 26.2,10.4, 27.6,7.2, 30.8,5.4 }, 1.4, "V", Hd({ on = on("Q") }))
  T:stroke({ 27.4,8.4, 28.8,6.6 }, 0.8, "v", Hd({ on = on("V") }))
  T:stroke({ 20.6,14.6, 24,15.9, 28,16.4 }, 0.8, "V", Hd({ on = on("Qq") }))

  -- ---- visage (yeux : bloc 2x3 unites, reflet 1x1)
  local ex0 = { 28, 36 }
  for _, ex in ipairs(ex0) do
    local eye = T:fill({ ell = { ex, 20.5, 1.05, 1.5 } }, "E", Hd())
    T:fill({ poly = { ex - 1, 19, ex, 19, ex, 20, ex - 1, 20 }, sharp = true }, "W", Hd({ clip = eye }))
  end
  T:stroke({ 26.4,17.4, 28,16.9, 29.6,17.3 }, 0.8, "b", Hd({ on = on("Cs") }))
  T:stroke({ 34.4,17.3, 36,16.9, 37.6,17.4 }, 0.8, "b", Hd({ on = on("Cs") }))
  -- grosses joues roses, nez rond
  T:fill({ ell = { 25, 24.2, 2.0, 1.1 } }, "1", Hd({ on = on("CL") }))
  T:fill({ ell = { 39, 24.2, 1.9, 1.1 } }, "1", Hd({ on = on("Cs") }))
  T:fill({ ell = { 32.2, 22.8, 1.5, 1.2 } }, "s", Hd({ line = "S", t = 1 }))
  T:fill({ ell = { 31.7, 22.4, 0.6, 0.45 } }, "L", Hd({ on = on("s") }))
  -- moustache (bouts releves) et sourire
  T:fill({ 27.4,25.6, 29.6,24.4, 32,25, 34.4,24.4, 36.6,25.6, 37.8,24.4, "c", 37.4,26.4, 34.8,26.7, 32,26.2,
    29.2,26.7, 26.6,26.4, 26.2,24.4, "c" }, "b", Hd({ line = "B", t = 1 }))
  T:stroke({ 28.2,25.3, 30.4,24.9 }, 0.6, "N", Hd({ on = on("b") }))
  T:stroke({ 30.2,27.7, 32,28.6, 33.8,27.7 }, 0.9, "i", Hd({ on = on("Cs") }))

  -- ---- noeud papillon rouge
  T:fill({ poly = { 32,31.2, 28.4,29.6, 28.2,33, 32,31.6 } }, "R", { line = "5", t = 2 })
  T:fill({ poly = { 32,31.2, 35.6,29.6, 35.8,33, 32,31.6 } }, "5", { line = "5", t = 2 })
  T:fill({ ell = { 32, 31.3, 1.1, 1.1 } }, "R", { line = "5", t = 1 })
  T:fill({ ell = { 29.4, 30.6, 0.6, 0.5 } }, "r", { on = on("R") })

  -- ---- contour de silhouette
  T:silhouette("O", 2)
  return T.cv
end

-- ------------------------------------------------------------- frames
local FRAMES = {
  { name = "attente1", dy = 0,     b = 0,     tilt = 0 },
  { name = "attente2", dy = -1/3,  b = 0.02,  tilt = -1.2 },
  { name = "attente3", dy = -2/3,  b = 0.035, tilt = 0 },
  { name = "attente4", dy = -1/3,  b = 0.02,  tilt = 1.2 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_yoann.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Yoann (Boucherie de Yoann) : attente (respiration, ventre, tete qui dodeline), genere par yoann.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x240, affiche 64x80 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 52 (centre 40 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_yoann.pxs")

end)
