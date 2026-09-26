-- Coquillage : icone du Sac (item_coquillage.png).
--
--   .\ase.ps1 lua assets-src\objets\coquillage\coquillage.lua --out assets-src\objets\coquillage
--   (ECRASE item_coquillage.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre coquillage [-Livrer]
--
-- DECALQUE de la fiche modele (METIER.md, « Ressembler a une fiche modele ») :
-- reference/item_coquillage_ia.png = le PNG IA d'origine (git ef3da69, 74x74,
-- jamais retouche). Coquille Saint-Jacques en eventail, bord superieur festonne
-- (7 cotes : le lobe central plus haut, les autres en escalier de chaque cote),
-- nacre creme en haut, bande rose en arche parallele au feston de chaque lobe,
-- bas peche plus sombre vers la droite (lumiere en haut a gauche), stries
-- rayonnantes qui convergent vers la charniere rose-orange, deux oreilles
-- peche de part et d'autre, contour brun-prune epais. Reflet clair sur le
-- flanc gauche de chaque cote, ombre peche sur son flanc droit.
-- Chaque zone est relevee a la main sur la carte de pixels de la fiche
-- (coordonnees 0..74) et peinte a la resolution native avec px.tracer.
-- Aucun pixel de la fiche n'est copie.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_coquillage.png", 1, 68, 68, 26, 26)) : sur le telephone vise
-- (densite 2,625), 26 px CSS = 68,25 pixels reels, soit 1 pixel natif = 1
-- pixel de l'ecran.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local K = FW / 74
local LINE = { line = "%", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local T = px.tracer(FW, FH, K)

-- ------------------------------------------------------------ oreilles
-- (derriere l'eventail : son contour les detoure)
local earL = T:fill({ 19.5,55, 18.4,57, 18.2,60.4, "c", 15.4,61, "c", 14,62.4, 14,66.2, "c", 15.2,68, "c", 37,68, "c", 37,62, 26,55 }, "*", LINE)
T:fill({ poly = { 10,63.3, 34,63.3, 34,70, 10,70 }, sharp = true }, "=", { clip = earL, on = on("*") })
T:fill({ 15.5,61.4, 19,60.6, 21.5,61.4, 21,62.8, 16.5,63.2 }, "o", { clip = earL, on = on("*=") })
T:stroke({ 21.3,58, 24.2,61.2, 28.6,65.4 }, 3.1, "@", { clip = earL, on = on("*=o") })

local earR = T:fill({ 54.2,55, 56.8,56.8, 57.6,60.4, "c", 59.8,61, "c", 61,62.4, 61,66.2, "c", 59.6,68, "c", 37,68, "c", 37,62, 48.5,55 }, "*", LINE)
T:fill({ poly = { 40,64.4, 64,64.4, 64,70, 40,70 }, sharp = true }, "=", { clip = earR, on = on("*") })
T:fill({ poly = { 58.2,61, 64,61, 64,70, 58.2,70 }, sharp = true }, "=", { clip = earR, on = on("*") })
T:stroke({ 51.4,58.6, 48.8,61.4, 45.6,64.8 }, 3.1, "@", { clip = earR, on = on("*=") })

-- ------------------------------------------------------------ eventail
local fan = T:fill({
  37,5.9, 42.5,6.1, 45,7.6, 46.8,9.4, 48.3,10.3, "c",
  50.5,9.1, 54,9.1, 57.5,10.4, 60.5,12.3, 62.3,14.8, 63.2,17.5, 63.6,19.6, "c",
  66,20.3, 68.5,21.6, 70.6,23.6, 71.6,26, 71.8,29.5, 72.8,31.5, 73.1,35, 73.1,41,
  72.3,44, 70.5,46.2, 68.3,47.8, 66,49.2, 63.3,50.8, 61,52.3, 58.5,54, 56.2,55.6,
  52.2,57.2, "c", 48.5,59.6, 46.5,62, 44,64, 40.8,66.2, "c", 40.8,69, "c", 33.4,69, "c", 33,66.2, "c",
  30.6,64.6, 28,62.8, 25.8,60.8, 23.2,58.8, 22,57, "c",
  19.5,56.2, 17.8,55, 15.5,53.4, 13,51.8, 10.5,50, 8.5,48.2, 6,46.5, 4.2,45, 2.5,43.5,
  1.3,41, 0.9,37, 1.2,33, 2.2,31, 3,29.3, 3,26, 4.3,23.5, 6.2,21.4, 8.3,20.2, 10.3,19.6, "c",
  10.9,17, 12,14.5, 14,12.2, 16.5,10.5, 19,9.3, 22,9.1, 24.8,10.2, "c",
  27,9.3, 29.3,7.7, 32,6.2,
}, "I", LINE)
local IN = { clip = fan }
local function onFan(s) return { clip = fan, on = on(s) } end

-- bas peche (plus sombre vers le bas et la droite : lumiere en haut a gauche)
T:fill({ poly = { 0,48, 8,47.5, 14,46, 20,44.5, 26,42, 30,40.5, 33,38.5, 36.5,36.8, 40,37.8, 44,40.5,
  47,40, 50,39, 53,36, 56,33.5, 59,32, 62,30, 64,24.5, 66,22.5, 70,23, 75,23, 75,75, 0,75 } }, "+", onFan("I"))
T:fill({ poly = { 14,56, 22,52, 30,50, 37,49, 42,46.5, 47,44, 51,41.5, 55,38, 58,35, 60.5,32.5,
  62.5,28, 65,24, 75,24, 75,75, 14,75 } }, "*", onFan("+"))

-- liseres d'ombre du bas : bord bas-gauche (rose puis peche) et bas-droit (stries)
T:fill({ poly = { -1,39, 4.2,39.5, 5.5,42.3, 7.5,44.3, 10,46.3, 12.5,48.2, 15.5,50.2, 18.5,52.6, 21.5,54.8, 24,58, -1,60 } }, "3", onFan("I+*"))
T:fill({ poly = { -1,40, 3,40.5, 4,43, 6,45, 8.6,47, 11.3,49, 14.2,51, 17.3,53.4, 20,55.5, 22,58, -1,60 } }, "=", onFan("3"))
T:fill({ poly = { 75,37, 71,38.5, 69.2,42.5, 66.5,45.2, 63,47.8, 59,50.4, 55,53, 51.5,55.6, 48,58.5, 75,60 } }, "~", onFan("I+*"))

-- bande rose : une arche par cote, parallele a son feston (en escalier)
local bands = {
  -- lobe central
  { 28.6,15, 30,14, 31.5,12.9, 33,12, 37,11.9, 41,12.1, 43,13, 44.5,14, 45.4,15,
    45.4,19, 43,19, 41,18, 39.5,17, 35,17, 33,18, 31.5,19, 28.6,19 },
  -- centre gauche
  { 14.8,21, 16,19.8, 18,18, 20,17, 22,16, 28.6,15.8, 28.6,21, 24,22, 22,23, 20,24, 18,25.2, 16.6,25.6, 15.6,23.5 },
  -- centre droit
  { 45.4,16, 53,16, 55.5,17, 57.5,18.5, 58.8,20, 58.6,24.6, 56,24.6, 54,22.6, 51,21.6, 45.4,21 },
  -- gauche
  { 16.4,23.8, 13,23.6, 11,24.5, 9,26.4, 7,28, 6.5,30.2, 7.2,33, 8,34.6, 9.6,34.4, 10.8,32.8, 12.5,30.6, 14.5,28.6, 16.2,27 },
  -- droite
  { 57.8,24.2, 60,23.5, 62,24.5, 64,25.6, 66,27.5, 67.3,30, 68.2,32.2, 67.2,33.8, 65,32.8, 62.5,31.8, 61.4,30, 59.5,28.2, 57.4,27 },
  -- extreme gauche (le long du bord)
  { 3,34.2, 5,33.6, 7.6,35, 8.6,37.6, 8,40.6, 6.8,42.2, 4.6,43.2, 3,42, 1.5,39, 1.5,36 },
  -- extreme droite
  { 68.6,33.4, 71,34, 72.8,36, 72.8,40, 70.4,41.4, 67.4,42, 66,40.2, 65.8,37.6, 66.8,35.4 },
}
for _, b in ipairs(bands) do T:fill(b, "U", onFan("I+*")) end
-- bout gauche de chaque arche plus clair, bout droit plus sombre
T:fill({ ell = { 32.2, 13.4, 2.4, 2.2 } }, "V", onFan("U"))
T:fill({ ell = { 17.6, 19.8, 2.2, 1.6 } }, "V", onFan("U"))
T:fill({ ell = { 8.4, 27.6, 1.8, 2.2 } }, "V", onFan("U"))
T:fill({ ell = { 47, 17.4, 2.0, 1.6 } }, "V", onFan("U"))
T:fill({ poly = { 63,20, 75,20, 75,45, 61,45, 61,31 }, sharp = true }, "3", onFan("U"))
T:fill({ poly = { 55,20, 60,20, 60,26, 55,26 }, sharp = true }, "3", onFan("U"))

-- flanc droit de chaque cote dans l'ombre (juste a gauche de chaque strie)
local grooves = {
  { 3.5,29.5, 5.5,31.5, 7.5,33.5, 9.5,36, 12.5,40, 16.5,45, 20.5,50, 22.5,53.5, 24,57 },          -- G_l2
  { 12.8,18.5, 14.5,21.5, 16.3,25.5, 18,30, 20,35, 22,40, 24,45, 26,50, 27.5,54, 29,57.5 },      -- G_l1
  { 28.3,11.5, 28.7,20, 29.5,30, 30.5,38, 31.5,45, 32.5,51, 33.3,57 },                            -- G_c1
  { 45.4,11.5, 44.7,20, 43.5,30, 42.5,40, 42,45, 41.2,51, 40.4,57 },                              -- G_c2
  { 60.3,18.5, 59,21.5, 57.7,25, 55.5,30, 53.5,35, 51.8,40, 49,45, 47,50, 45.5,54, 44,57.5 },    -- G_r1
  { 69.5,29.5, 67.8,33, 66.5,35.5, 63.5,37.8, 61,40.5, 57,45, 53.5,50, 50.5,54, 48.5,57 },       -- G_r2
}
local function shifted(g, dx)
  local r = {}
  for i = 1, #g, 2 do r[#r + 1] = g[i] + dx; r[#r + 1] = g[i + 1] end
  return r
end
for _, g in ipairs(grooves) do
  T:stroke(shifted(g, -1.7), 1.9, "+", onFan("I"))
end

-- reflets : flanc gauche de chaque cote (creme -> blanc, rose -> rose clair)
local lights = {
  { { 31.8,9.8, 32.3,12.8 }, 2.3 },
  { { 33,17.2, 33.1,24, 33.8,31.2 }, { 2.3, 1.2 } },
  { { 17.3,14.8, 17.9,17.8 }, 2.5 },
  { { 20,24.2, 21.5,28.2, 23.4,33.6 }, { 1.9, 1.1 } },
  { { 7.4,25, 7.4,28.2 }, 2.1 },
  { { 11.6,32, 13.6,36.6, 16.3,41.6 }, { 1.9, 1.1 } },
  { { 50.6,13, 50.1,16.2 }, 2.4 },
  { { 48.8,21.2, 47.7,26, 46.6,31.6 }, { 1.9, 1.1 } },
  { { 59.8,29.2, 58.1,33.2, 56.6,37.6 }, { 1.9, 1.1 } },
}
for _, l in ipairs(lights) do
  T:stroke(l[1], l[2], "L", onFan("Io"))
  T:stroke(l[1], l[2], "V", onFan("U"))
  T:stroke(l[1], l[2], "I", onFan("+"))
end

-- stries rayonnantes
for _, g in ipairs(grooves) do
  -- dans le liseré bas-droit (deja "~"), la strie passe a la teinte plus sombre
  T:stroke(g, { 1.2, 1.5 }, "^", onFan("~"))
  T:stroke(g, { 1.2, 1.5 }, "~", onFan("Io+*=UV3"))
end
-- encoches du feston : le contour du lobe central (et des lobes voisins)
-- plonge un peu dans la coquille avant de devenir strie
T:stroke({ 24.8,10.3, 26.8,11, 28.3,12 }, 1.3, "%", IN)
T:stroke({ 48.3,10.4, 46.6,11, 45.4,12 }, 1.3, "%", IN)
T:stroke({ 10.4,19.7, 12,19, 12.9,19.2 }, 1.1, "%", IN)
T:stroke({ 63.5,19.7, 61.6,19, 60.4,19.2 }, 1.1, "%", IN)

-- charniere (umbo) rose-orange, pointe plus sombre
T:fill({ 36.5,57.1, 41,57.5, 44.5,58.8, 47.5,60.5, 47.5,70, "c", 26,70, "c", 26,60.5, 29.3,58.8, 32.5,57.5 }, "&", onFan("Io+*=UV3~^L"))
T:fill({ poly = { 28,65.6, 46,65.6, 46,70, 28,70 }, sharp = true }, "=", onFan("&"))

px.writePxs(app.params.out .. "/item_coquillage.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Coquillage : icone du Sac, genere par coquillage.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
  },
  palette = "include ../../palette.pxs\n",
  frames = { { name = "item_coquillage", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\item_coquillage.pxs")

end)
