-- Vache : PNJ d'ambiance de la pature de Normandie (GAME_DESIGN.md, section
-- 2 : blanc et noir, pur decor, elles errent dans leur enclos). Un seul
-- sprite pour les trois (Npc vache0..vache2). Creation originale.
--
--   .\ase.ps1 lua assets-src\personnages\vache\vache.lua --out assets-src\personnages\vache
--   (ECRASE npc_vache.pxs : ne plus le relancer apres retouche manuelle)
--
-- Vue de profil vers la DROITE (Npc.draw fait le miroir quand elle va a
-- gauche) : corps en tonneau blanc a taches noires, tete blanche au museau
-- rose, petites cornes creme, oreille noire, clochette sur un collier rouge.
-- 4 frames de marche lente (pattes en diagonale, petit rebond, queue qui
-- balance) ; a l'arret, le moteur garde la frame 1.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x64, peintes a la
-- resolution native x3 (192x192, px.tracer k = 3). Sprites.ts :
-- S("npc_vache.png", 4, 192, 192, 64, 64). Cercle de collision Npc (rayon
-- 12) centre sur le cadre (32, 32) : bas des sabots ligne 44.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 192
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Vache : palette locale (redefinit des lettres pour CE fichier seulement)",
  "u #fffdf6    # robe blanche : lumiere",
  "w #f2eee6    # robe blanche : base",
  "h #cdc8c1    # robe blanche : ombre",
  "H #a39d98    # robe blanche : ombre profonde",
  "g #4a4850    # taches noires : lumiere",
  "M #2e2c33    # taches noires : base",
  "G #1f1d23    # taches noires : ombre",
  "e #efaca2    # museau, pis (rose)",
  "q #d38a82    # rose : ombre",
  "c #9c5d58    # naseau",
  "Y #f1e4c1    # cornes",
  "o #c9b88c    # cornes : ombre",
  "z #4b3c37    # sabots",
  "y #efc321    # clochette",
  "v #b0801c    # clochette : ombre",
  "R #c4463c    # collier",
  "",
}, "\n")

local SC = 1.22   -- echelle globale autour du milieu de la ligne des sabots (32, 44)
local function G(x, y) return 32 + (x - 32) * SC, 44 + (y - 44) * SC end

local function buildFrame(f)
  local bd = function(x, y) return G(x, y + f.dy) end
  local fix = function(x, y) return G(x, y) end
  local T = px.tracer(FW, FH, K, { xf = bd })

  -- une patte : de la hanche (hx, 32) au sabot (hx + sw, 43)
  local function leg(hx, sw, col, line, hoofCol)
    local pts = { hx, 31 + f.dy, hx + sw * 0.4, 37.4, hx + sw, 41.6 }
    T:stroke(pts, { 4.2, 3.6 }, col, { line = line, t = 2, xf = fix })
    T:stroke({ hx + sw * 0.95, 41.2, hx + sw, 42.3 }, 3.6, hoofCol, { line = "O", t = 2, xf = fix })
  end

  -- ---- pattes de l'autre cote (dans l'ombre, derriere le corps)
  leg(20.4, f.b, "h", "H", "z")
  leg(40.2, f.a, "h", "H", "z")

  -- ---- queue qui balance, touffe noire
  local tw = f.tail
  T:stroke({ 14.4,22.4, 12.8,26.4, 12.2 + tw,31.6 }, { 1.4, 1.1 }, "w", { line = "H", t = 1 })
  T:fill({ ell = { 12.2 + tw, 33, 1.3, 1.9 } }, "M", { line = "G", t = 1 })

  -- ---- corps en tonneau
  local body = T:fill({ 14,24, 17,20.2, 24,19, 32,19.2, 40,19.6, 45.4,22, 47,27, 45.8,32.4, 41,36, 32,37,
    22,36.8, 16,34.6, 13.4,30 }, "w", { line = "H", t = 2 })
  -- ombre du ventre et du cote droit, lumiere du dos
  T:fill({ 12,31, 18,34, 26,35.2, 36,35.2, 44,33, 48,30, 48,40, 12,40 }, "h", { on = on("w") })
  T:stroke({ 17.4,22.2, 24,20.4, 32,20.4, 39,21 }, 1.2, "u", { on = on("w") })
  -- taches noires (bords nets, formes irregulieres)
  T:fill({ 21,21.8, 25.4,19.6, 30.6,20.4, 32.4,24, 31.4,28.6, 27,30.4, 22.6,29.4, 20,26 }, "M", { on = on("whu") })
  T:fill({ 13.6,25, 15.6,21.6, 18,22.6, 18.6,27.4, 16.4,31.2, 13.8,30 }, "M", { on = on("whu") })
  T:fill({ 36.2,27.6, 39.6,25.8, 42.6,27.6, 42.2,31.4, 38.6,32.8, 36,30.8 }, "M", { on = on("whu") })
  T:fill({ 34,19.2, 38,19.4, 37.6,21.8, 34.8,22 }, "M", { on = on("whu") })
  -- les taches suivent l'ombre du corps
  T:fill({ 12,31, 18,34, 26,35.2, 36,35.2, 44,33, 48,30, 48,40, 12,40 }, "G", { on = on("M") })
  T:stroke({ 22.4,21.6, 25.6,20.6, 29.4,21.2 }, 0.9, "g", { on = on("M") })
  T:stroke({ 15,23.2, 16.8,23 }, 0.8, "g", { on = on("M") })
  -- pis rose
  T:fill({ ell = { 23.4, 36.6, 2.6, 1.5 } }, "e", { line = "q", t = 2 })

  -- ---- pattes de ce cote (devant le corps)
  leg(19.2, f.a, "w", "H", "z")
  leg(41.4, f.b, "w", "H", "z")

  -- ---- tete : oreille, cornes, crane, museau
  local hx = function(x, y) return G(x, y + f.dy + f.hy) end
  T:fill({ ell = { 42.6, 21.2, 3.1, 1.4, -18 } }, "M", { line = "G", t = 2, xf = hx })
  T:stroke({ 45.4,19.8, 44.8,17.2, 45.8,15.6 }, { 1.7, 1.0 }, "Y", { line = "o", t = 1, xf = hx })
  T:stroke({ 49.6,19.2, 50.4,16.6, 49.6,15.2 }, { 1.7, 1.0 }, "o", { line = "o", t = 1, xf = hx })
  T:fill({ 42.4,22, 44.4,19, 48,18.2, 51.8,19.6, 53.6,23.4, 53.2,27.4, 49.6,29.8, 45.2,29.4, 42.6,26.6 }, "w", { line = "H", t = 2, xf = hx })
  T:fill({ 50.8,19, 55,21, 55,30, 50,30, 52.2,25.4 }, "h", { on = on("w"), xf = hx })
  -- tache noire derriere l'oeil
  T:fill({ 42,20.6, 44.4,18.8, 46.8,19, 46.4,22.4, 45.4,26, 43.2,27.4, 42,24.6 }, "M", { on = on("wh"), xf = hx })
  T:stroke({ 44,19.8, 45.8,19.4 }, 0.7, "g", { on = on("M"), xf = hx })
  -- museau rose
  T:fill({ ell = { 52, 28.4, 4.4, 3.2, -8 } }, "e", { line = "q", t = 2, xf = hx })
  T:fill({ ell = { 50.8, 27.4, 1.4, 0.9 } }, "u", { on = on("e"), xf = hx })
  T:fill({ poly = { 54, 27.6, 55, 27.6, 55, 28.6, 54, 28.6 }, sharp = true }, "c", { xf = hx })
  T:stroke({ 50.4,30.6, 53.2,30.9 }, 0.7, "q", { on = on("e"), xf = hx })
  -- oeil (bloc 2x3 unites, reflet 1x1)
  local eye = T:fill({ ell = { 49, 23.5, 1.05, 1.55 } }, "E", { xf = hx })
  T:fill({ poly = { 48, 22, 49, 22, 49, 23, 48, 23 }, sharp = true }, "W", { clip = eye, xf = hx })

  -- ---- collier rouge et clochette
  T:stroke({ 44.6,27.8, 44,30.6, 43,33 }, 1.1, "R", { on = on("whHMGu") })
  T:fill({ ell = { 43.2, 34.4, 1.4, 1.5 } }, "y", { line = "v", t = 1 })
  T:fill({ poly = { 42.5, 33.6, 43.3, 33.6, 43.3, 34.4, 42.5, 34.4 }, sharp = true }, "u")

  T:silhouette("O", 2)
  return T.cv
end

-- ------------------------------------------------------------- frames
-- a : patte avant-gauche / arriere-droite, b : l'autre diagonale (decalage
-- du sabot en unites). Rebond sur les temps de passage.
local FRAMES = {
  { name = "marche1", a = 2.2,  b = -2.2, dy = 0,     hy = 0,    tail = 0 },
  { name = "marche2", a = 0,    b = 0,    dy = -1/3,  hy = -1/3, tail = 0.8 },
  { name = "marche3", a = -2.2, b = 2.2,  dy = 0,     hy = 1/3,  tail = 0 },
  { name = "marche4", a = 0,    b = 0,    dy = -1/3,  hy = 0,    tail = -0.8 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_vache.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Vache (pature de Normandie) : marche lente de profil vers la droite, generee par vache.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x192, affiche 64x64 (Sprites.ts drawWidth/drawHeight), bas des sabots ligne 44 (centre 32 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "marche", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_vache.pxs")

end)
