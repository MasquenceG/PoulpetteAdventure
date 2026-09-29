-- Dede : PNJ du Rotomagus (Normandie). Humain, serveur grand et
-- degingande, gilet gris anthracite (GAME_DESIGN.md, section 2). Creation
-- originale, pas de fiche modele ; meme construction que Geoffrey et Yoann
-- (assets-src/personnages/geoffrey/geoffrey.lua).
--
--   .\ase.ps1 lua assets-src\personnages\dede\dede.lua --out assets-src\personnages\dede
--   (ECRASE npc_dede.pxs : ne plus le relancer apres retouche manuelle)
--
-- Un serveur tout en longueur : petite tete sur un long cou, oreilles un
-- peu decollees, cheveux chatains en bataille (un epi qui rebique), grand
-- sourire. Chemise blanche, noeud papillon, gilet anthracite a boutons
-- (bas en pointes), long pantalon noir. Un plateau rond leve a bout de bras
-- (verre de vin rouge dessus : "il pose son plateau", DEDE_INTRO), torchon
-- blanc plie sur l'autre avant-bras. Attente : il respire, l'epi rebondit,
-- le plateau suit l'epaule avec un temps de retard.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x120, peintes a la
-- resolution native x3 (192x360, px.tracer k = 3). Sprites.ts :
-- S("npc_dede.png", 4, 192, 360, 64, 120). Cercle de collision Npc (rayon
-- 12) centre sur le cadre (32, 60) : bas des chaussures ligne 72 (coordonnees\n-- du script + 4, decalage oy du tracer).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 360
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Dede : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b8715a    # peau : ombre profonde",
  "s #d9967a    # peau : ombre",
  "C #f0c29e    # peau : base",
  "L #fadbbd    # peau : lumiere",
  "1 #e98f84    # joues",
  "i #8e3f3c    # bouche",
  "B #4a2c1c    # cheveux chatains : ombre",
  "b #6e4429    # cheveux : base",
  "N #93603a    # cheveux : lumiere",
  "n #b07b4d    # cheveux : reflet",
  "t #f7f3e8    # chemise blanche",
  "T #d2ccc1    # chemise : ombre",
  "4 #a59e92    # chemise : ombre profonde",
  "G #1f2126    # gilet anthracite : ombre profonde",
  "g #2f3238    # gilet : ombre",
  "H #43464e    # gilet : base",
  "h #5d616b    # gilet : lumiere",
  "v #c9c3b5    # boutons du gilet",
  "Z #221e26    # noeud papillon",
  "z #3d3844    # noeud : lumiere",
  "m #37333d    # pantalon noir : base",
  "M #25222a    # pantalon : ombre",
  "k #4b4653    # pantalon : lumiere",
  "A #2e211d    # chaussures",
  "a #5a4038    # chaussures : reflet",
  "2 #5f6570    # plateau : ombre profonde",
  "R #8e949e    # plateau : ombre",
  "r #c3c8cf    # plateau : base",
  "5 #eef1f3    # plateau : reflet",
  "V #8a2436    # vin rouge",
  "8 #b8404f    # vin : reflet",
  "w #dbeef0    # verre",
  "",
}, "\n")

-- tete : plus petite (echelle HX x HY autour de 32, 16), relevee de OY
-- au-dessus d'un long cou
local HX, HY, OY = 0.86, 0.9, -3.4

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end                  -- haut du corps (respiration)
  local fix = function(x, y) return x, y end                        -- jambes, pieds
  local hd = function(x, y) return 32 + (x - 32) * HX, 16 + (y - 16) * HY + OY + f.dy end
  local tray = function(x, y) return x, y + f.tray end              -- bras leve, plateau
  local T = px.tracer(FW, FH, K, { xf = up, oy = 4 * K })   -- tout descend de 4 unites : cadre 120 de haut
  local function H(o) o = o or {}; o.xf = hd; return o end
  local function P(o) o = o or {}; o.xf = tray; return o end

  -- ---- chaussures et longues jambes (fixes)
  T:fill({ ell = { 28.4, 66.3, 3.7, 1.9 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 35.6, 66.3, 3.7, 1.9 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 27.2, 65.6, 1.3, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ ell = { 34.4, 65.6, 1.3, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ poly = { 26.6,43, 31.8,43, 31.4,65.6, 27.2,65.6 }, sharp = true }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ poly = { 32.2,43, 37.4,43, 36.8,65.6, 32.6,65.6 }, sharp = true }, "M", { line = "G", t = 2, xf = fix })
  -- pli du pantalon (lumiere sur la jambe gauche, ombre sur la droite)
  T:stroke({ 28.4,46, 28.6,55, 28.8,64.6 }, 0.9, "k", { on = on("m"), xf = fix })
  T:stroke({ 34.8,46, 34.8,55, 34.6,64.6 }, 0.8, "m", { on = on("M"), xf = fix })

  -- ---- bras gauche (cote lumiere) le long du corps, torchon plie sur l'avant-bras
  T:stroke({ 25,29.6, 23.6,35, 23,41.2 }, { 4.2, 3.6 }, "t", { line = "4", t = 2 })
  T:stroke({ 24.2,30.6, 22.8,35.4 }, 1.0, "T", { on = on("t") })
  T:fill({ ell = { 23.1, 43.6, 1.8, 1.9 } }, "C", { line = "S", t = 2 })
  T:fill({ ell = { 23.7, 44.3, 0.9, 0.8 } }, "s", { on = on("C") })
  -- torchon : pan qui retombe devant l'avant-bras
  T:fill({ poly = { 20.6,37.6, 25.6,37.6, 25.4,41.8, 24.4,42.8, 23,41.6, 21.6,42.8, 20.8,41.8 }, sharp = true }, "t", { line = "4", t = 2 })
  T:stroke({ 20.8,39.2, 25.4,39.2 }, 0.7, "T", { on = on("t") })
  T:stroke({ 24.6,39.8, 24.4,42 }, 0.7, "T", { on = on("t") })

  -- ---- chemise (torse etroit)
  T:fill({ 30,26.4, 27,26.9, 25,28.3, 24.4,31, 24.8,36, 25.4,41, 25.6,44.6, "c", 32,45.2, 38.4,44.6, "c",
    38.6,41, 39.2,36, 39.6,31, 39,28.3, 37,26.9, 34,26.4 }, "t", { line = "4", t = 2 })

  -- ---- gilet anthracite : deux pans, encolure en V, bas en pointes
  local vestL = T:fill({ poly = { 25.2,28.6, 28.4,27.2, 31.9,34.2, 31.9,46.8, 29.2,45.6, 25.6,45, 25.1,40, 24.6,33 } }, "H", { line = "G", t = 2 })
  local vestR = T:fill({ poly = { 38.8,28.6, 35.6,27.2, 32.1,34.2, 32.1,46.8, 34.8,45.6, 38.4,45, 38.9,40, 39.4,33 } }, "g", { line = "G", t = 2 })
  -- volumes : lumiere en haut a gauche, ombre sur le flanc droit
  T:stroke({ 26.2,30.2, 25.8,35, 26.2,40 }, 1.1, "h", { on = on("H") })
  T:fill({ poly = { 36.4,31, 40,31, 40,46, 35.4,46 } }, "G", { on = on("g") })
  -- poches passepoilees
  T:stroke({ 26.8,40.6, 29.8,40.4 }, 0.6, "G", { on = on("Hh") })
  T:stroke({ 34.2,40.4, 37.2,40.6 }, 0.6, "G", { on = on("gG") })
  -- boutons (1 unite pleine chacun : ils survivent a la reduction)
  for _, by in ipairs({ 36.5, 39.5, 42.5 }) do
    T:fill({ poly = { 30.4, by - 0.5, 31.4, by - 0.5, 31.4, by + 0.5, 30.4, by + 0.5 }, sharp = true }, "v", { on = on("HhG") })
  end

  -- ---- long cou, col de chemise, noeud papillon
  T:fill({ poly = { 30.1,20.4, 33.9,20.4, 33.9,28.4, 30.1,28.4 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 30.1,20.4, 33.9,20.4, 33.9,23, 30.1,23 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 28.6,26.6, 32,28.6, 30.2,30.6 }, sharp = true }, "t", { line = "T", t = 2 })
  T:fill({ poly = { 35.4,26.6, 32,28.6, 33.8,30.6 }, sharp = true }, "T", { line = "4", t = 2 })
  T:fill({ poly = { 32,29.4, 28.8,28, 28.7,31.2, 32,29.8 } }, "Z", { line = "Z", t = 2 })
  T:fill({ poly = { 32,29.4, 35.2,28, 35.3,31.2, 32,29.8 } }, "Z", { line = "Z", t = 2 })
  T:fill({ ell = { 32, 29.6, 1.0, 1.0 } }, "z", { line = "Z", t = 1 })
  T:fill({ ell = { 29.8, 29.1, 0.55, 0.5 } }, "z", { on = on("Z") })

  -- ---- oreilles un peu decollees, tete (echelle HX x HY)
  T:fill({ ell = { 21.2, 18.4, 2.1, 2.6 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 42.8, 18.4, 2.1, 2.6 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ ell = { 21.0, 18.6, 0.8, 1.3 } }, "s", H({ on = on("C") }))
  T:fill({ 22.2,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.8,16, 41.4,21, 39.6,25,
    36.2,27.8, 32,28.8, 27.8,27.8, 24.4,25, 22.6,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,28, 35,29.4, 38.8,24.6, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.4,17.5, 23.6,21, 25,24.2 }, 0.9, "L", H({ on = on("C") }))

  -- ---- cheveux chatains en bataille : raie a gauche, frange balayee vers
  -- la droite, epi qui rebique a l'arriere du crane
  local hairPts = { 21.2,18.6, 20.8,13.2, 22.4,8.4, 25.8,5.2, 30.6,3.8, 36,4.2, 40.2,6.4, 42.8,10, 43.4,14.6, 42.8,18.6,
    41.8,18.6, 41.2,15.2, 39.4,13.4, 36.4,12.8, 33,12.4, 29.6,11.4, 27.2,10.6, 25.8,12.2,
    24.4,14.8, 23,18.6 }
  local hairShadow = {}
  for i = 1, #hairPts, 2 do hairShadow[i] = hairPts[i]; hairShadow[i + 1] = hairPts[i + 1] + 1.2 end
  T:fill(hairShadow, "s", H({ on = on("CL") }))
  T:fill(hairPts, "b", H({ line = "B", t = 2 }))
  -- meches de frange qui pointent vers la droite
  T:fill({ poly = { 36,12, 40.6,12.6, 42,16.6, 39.6,14.4, 37,13.6 } }, "b", H({ line = "B", t = 2 }))
  -- epi qui rebique (rebondit d'une frame a l'autre)
  local tq = f.tuft
  T:fill({ 34.6,5, 36.4,2.6 + tq, 39.2,1.4 + tq, 40.4,2.2 + tq, 38.6,3.2 + tq, 37,5.4 }, "b", H({ line = "B", t = 2 }))
  -- volumes : reflets en haut a gauche, ombre a droite
  T:stroke({ 23.4,11.2, 25.6,7.6, 29.4,5.4, 33,5 }, 1.5, "N", H({ on = on("b") }))
  T:stroke({ 24.8,9, 27.4,7 }, 0.9, "n", H({ on = on("N") }))
  T:fill({ 39,6, 44,8, 44,19, 42,18.6, 41.4,14.2, 40,10.8 }, "B", H({ on = on("b") }))
  -- raie et meches (traits sombres)
  T:stroke({ 27.2,6.4, 27,10.4 }, 0.7, "B", H({ on = on("bN") }))
  T:stroke({ 30.4,7.4, 33.4,10.4, 36.4,12.2 }, 0.7, "B", H({ on = on("bN") }))
  T:stroke({ 34.4,6.4, 38,9.2, 40.6,12.6 }, 0.7, "B", H({ on = on("bN") }))

  -- ---- visage (yeux cales sur la grille des unites : bloc 2x3, reflet 1x1)
  local ey = 15.5 + f.dy
  for _, ex in ipairs({ 28, 36 }) do
    local eye = T:fill({ ell = { ex, ey, 1.05, 1.55 } }, "E", { xf = fix })
    T:fill({ poly = { ex - 1, ey - 1.5, ex, ey - 1.5, ex, ey - 0.5, ex - 1, ey - 0.5 }, sharp = true }, "W", { clip = eye, xf = fix })
  end
  -- sourcils hauts (air aimable)
  T:stroke({ 26.2,12.4, 28,11.8, 29.6,12.2 }, 0.8, "B", { on = on("CsLb"), xf = up })
  T:stroke({ 34.4,12.2, 36,11.8, 37.8,12.4 }, 0.8, "B", { on = on("CsLb"), xf = up })
  -- joues, nez, grand sourire
  T:fill({ ell = { 25.4, 19.8, 1.4, 0.8 } }, "1", { on = on("CL"), xf = up })
  T:fill({ ell = { 38.6, 19.8, 1.3, 0.8 } }, "1", { on = on("Cs"), xf = up })
  T:stroke({ 32.6,16.8, 32.9,18.4 }, 0.75, "s", { on = on("C"), xf = up })
  T:stroke({ 29.6,20.4, 32,21.9, 34.4,20.4 }, 0.9, "i", { on = on("CsL"), xf = up })

  -- ---- bras droit (cote ombre) leve, plateau rond a bout de bras
  T:stroke({ 39,29.2, 42.2,33.6, 44.2,36.6 }, { 4.2, 3.8 }, "T", { line = "4", t = 2 })
  T:stroke({ 44.2,36.6, 45.6,33.2, 46,29.6 }, { 3.8, 3.4 }, "T", P({ line = "4", t = 2 }))
  T:stroke({ 43.4,35.2, 45.2,34 }, 0.8, "4", P({ on = on("T") }))
  T:fill({ ell = { 46, 28.4, 1.8, 1.7 } }, "s", P({ line = "S", t = 2 }))
  -- plateau vu par la tranche, un peu incline vers nous
  T:fill({ ell = { 46.4, 26.4, 8.0, 1.9 } }, "r", P({ line = "2", t = 2 }))
  T:fill({ ell = { 46.4, 26.0, 6.6, 1.1 } }, "5", P({ on = on("r") }))
  T:fill({ poly = { 38,26.8, 55,26.8, 55,28.6, 38,28.6 }, sharp = true }, "R", P({ on = on("r5") }))
  -- verre a pied, vin rouge
  T:fill({ poly = { 45.4,25.8, 47.4,25.8, 47.4,26.4, 45.4,26.4 }, sharp = true }, "w", P({ line = "4", t = 1 }))
  T:stroke({ 46.4,25.6, 46.4,22.4 }, 0.8, "w", P({ line = "4", t = 1 }))
  T:fill({ 43.6,17.6, 49.2,17.6, "c", 48.8,20.6, 46.4,22.6, 44,20.6 }, "w", P({ line = "4", t = 2 }))
  T:fill({ 44.2,19.4, 48.6,19.4, "c", 48.2,20.8, 46.4,22, 44.6,20.8 }, "V", P({ on = on("w") }))
  T:fill({ poly = { 44.8,18.2, 45.8,18.2, 45.8,21, 44.8,21 }, sharp = true }, "5", P({ on = on("wV") }))

  -- ---- contour de silhouette
  T:silhouette("O", 2)
  return T.cv
end

-- ------------------------------------------------------------- frames
-- Respiration (haut du corps monte d'1 pixel natif puis de 2), epi en
-- retard, plateau qui suit l'epaule avec une frame de decalage.
local FRAMES = {
  { name = "attente1", dy = 0,     tuft = 0,    tray = 0 },
  { name = "attente2", dy = -1/3,  tuft = 0.3,  tray = 0 },
  { name = "attente3", dy = -2/3,  tuft = 0,    tray = -1/3 },
  { name = "attente4", dy = -1/3,  tuft = -0.3, tray = -1/3 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_dede.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Dede (Rotomagus) : attente (respiration, epi, plateau), genere par dede.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x360, affiche 64x120 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 72 (centre 60 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_dede.pxs")

end)
