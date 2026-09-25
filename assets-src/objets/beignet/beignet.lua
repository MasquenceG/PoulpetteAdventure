-- Beignet de Guili : icone du Sac (item_beignet.png).
--
--   .\ase.ps1 lua assets-src\objets\beignet\beignet.lua --out assets-src\objets\beignet
--   (ECRASE item_beignet.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre beignet [-Livrer]
--
-- DECALQUE de la fiche modele (METIER.md, « Ressembler a une fiche modele ») :
-- reference/item_beignet_ia.png = le PNG IA d'origine (git ef3da69, 55x55,
-- jamais retouche). Beignet rond vu un peu du dessus, pate doree :
-- - glacage blanc qui couvre le dessus (sauf en bas a droite et en bas a
--   gauche, ou la pate apparait), zebre de bandes roses (liseré prune, coeur
--   rose vif) qui tournent autour du trou ; le blanc s'ombre en gris sur son
--   bord bas-droit ;
-- - paroi interieure du trou dans l'ombre au-dessus du trou, eclairee a sa
--   droite ; le trou est transparent ;
-- - flanc visible a droite et en bas : pli sombre sous le dessus, bande
--   doree eclairee, bord sombre ; contour brun-prune.
-- Chaque zone est relevee a la main sur la carte de pixels de la fiche
-- (coordonnees 0..55) et peinte a la resolution native avec px.tracer.
-- Aucun pixel de la fiche n'est copie.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_beignet.png", 1, 68, 68, 26, 26)) : sur le telephone vise
-- (densite 2,625), 26 px CSS = 68,25 pixels reels, soit 1 pixel natif = 1
-- pixel de l'ecran (meme methode que le coquillage).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local K = FW / 55
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

-- decale d'un pixel natif vers la gauche : la fiche touche son bord droit,
-- ici rien ne touche le bord du cadre
local T = px.tracer(FW, FH, K, { ox = -1 })
local P = T.cv.p

-- teintes (palette partagee)
local DK, BASE, SH, MID, LT = "}", "'", "N", "J", "r"      -- pate
local PK, PKD, PKL = "`", "\"", "V"                         -- glacage rose
local WH, WHM, WHS = "\\", "w", "T"                         -- glacage blanc

-- ------------------------------------------------------------ silhouette
local OUTER = {
  25.5,1, 30,1.8, 34,2.4, 37,3.1, 39.5,4.1, 41.6,5.1, 43.5,6.2, 45,7.3, 46.5,8.5, 48,9.8,
  49.1,11.2, 50,12.7, 50.8,14.4, 51.5,16.2, 52.2,18.1, 52.9,19.9, 53.7,21.7, 54.4,23.5,
  54.7,25.5, 54.3,27.6, 53.9,30.5, 53.7,33.5, 53.2,36, 52.6,38.4, 51.8,40, 50.7,41.6,
  49.4,43, 48.1,44.4, 46.9,45.7, 45.6,46.9, 44.3,48.1, 42.9,49.3, 41.1,50.5, 38.9,51.7,
  36.5,52.9, 33,53.8, 29,54.1, 24.5,53.8, 21,52.9, 18.2,51.7, 16.1,50.4, 14.3,49.2,
  12.5,47.8, 10.8,46.1, 9.2,44.3, 8,42.6, 6.9,40.8, 5.9,39, 5,37, 4.2,35, 3.6,32.5,
  3.2,30, 3.4,27.8, 4,25.5, 4.3,23, 4.8,20.6, 5.4,18.3, 6.2,16.2, 7.2,14.2, 8.3,12.4,
  9.5,10.8, 10.8,9.3, 12.2,7.9, 13.8,6.6, 15.8,5.4, 18,4.2, 20.5,3.1, 23,2,
}
local body = T:fill(OUTER, BASE)
local IN = { clip = body }

-- flanc (ce qui depasse du dessus) : sombre a droite et en bas
local top = T:mask({ ell = { 27.6, 25.4, 21.8, 22.6 } })
for key in pairs(body) do if not top[key] then P[key] = DK end end
-- milieu du flanc eclaire : dore en bas, ombre a droite ; le pli sous le
-- dessus et le bas du flanc restent sombres
local SIDE = { clip = body, on = on(DK) }
T:stroke({ 50.8,20.5, 51.2,26, 50.8,31.5, 49.8,36.5, 48.2,40.6, 46,43.8, 43.6,46.2 }, 2.2, SH, SIDE)
T:stroke({ 12.6,44.6, 15.4,47.2, 18.6,49, 22.4,50.2, 27,50.8, 31.4,50.8, 35.6,50.2, 39.4,48.8, 42.6,46.8, 44.4,45 }, 2.6, BASE, SIDE)
T:stroke({ 14.2,46, 17,48.2, 20.6,49.7, 25,50.5, 29.5,50.7, 34,50.3, 37.4,49.3 }, 1.4, LT, IN)
T:stroke({ 38.4,48.9, 41.4,47.2 }, 1.2, MID, IN)
-- dessus : pate plus claire en bas a gauche
T:fill({ ell = { 12, 39, 5, 5 } }, MID, { clip = top, on = on(BASE) })

-- ------------------------------------------------------------ glacage blanc
local ICE = {
  24,2.4, 27.2,3.2, 28.2,4.8, 30.4,4.3, 33.6,4, 36,4, 38.4,4.8, 40.4,6, 42.2,7.4, 43.4,8.9,
  45.8,9.6, 47.4,10.6, 46.8,12.2, 45.9,14, 45.3,15.8, 44.9,17.6, 45.2,19, 47.4,19.2, 49,19,
  50.8,19.4, 51.8,21.6, 51.4,23.6, 49.4,24.6, 47.6,25.4, 46.8,27.6, 46,30.2, 45.4,32.4,
  45.6,34, 44,35, 43.4,36.6, 42.4,38.2, 40.8,39.4, 38.6,40.2, 37.4,41.6, 35.8,42.8,
  34.4,44.2, 33,45.4, 31.6,46.8, 28.4,46.8, 26.8,45.2, 26,43.6, 24,42.8, 22,43, 20.4,43.6,
  18.6,44.8, 15,45, 13,44, 12.8,41.6, 13.4,38.6, 14.4,36, 15,34.4, 12,34.4, 8.4,34.8,
  5.2,34.2, 4,31.6, 4.2,28, 5.4,26.2, 7.4,25.4, 7.8,23.2, 7.4,21.8, 6.6,20.4, 7.8,18.8,
  8.8,17, 9.6,15, 10.4,13, 11.6,11.2, 13,9.4, 14.8,7.6, 17.4,5.6, 20.2,4.4, 22.4,3.2,
}
local ice = T:fill(ICE, WH, IN)
-- eclats de blanc sur la pate, a droite
T:stroke({ 46.2,15.8, 46.4,18.2 }, 1.4, WH, IN)
T:stroke({ 48.2,17.6, 48.6,18.6 }, 1.1, WH, IN)

-- pate a nu au-dessus du trou (le glacage s'arrete au bord de la paroi)
local BARE = { 26.2,12.8, 27.8,13.6, 29,14.8, 30.6,14.6, 31.2,17.2, 31.4,19.6, 30.6,22.6,
  27,22.6, 24.6,23.4, 22.8,25.6, 22.6,27, 20.6,26, 19.2,25, 19,23, 18,21.6, 17.8,19.4,
  19.8,18.6, 22.4,18.2, 24.4,17.4, 25.4,15, 25.8,13.8 }
T:fill(BARE, BASE, IN)
T:fill({ 17.8,19.2, 22,18.4, 24,19.6, 23.2,21.6, 20,22, 18.2,21.4 }, MID, IN)
T:fill({ 26.2,13.4, 28.6,14.8, 30.4,15, 30.4,16.8, 27.6,17, 25.8,16 }, MID, IN)

-- ------------------------------------------------------------ bandes roses
-- (liseré prune, coeur rose decale vers la lumiere)
local ON_ICE = { clip = body, on = on(WH .. BASE .. MID .. DK .. PKD .. PK) }
local pinks = {
  -- A : du haut vers la gauche, en suivant l'anneau
  { { 25,2.6, 23.4,4.6, 21.8,7, 20,9.6, 18.4,12, 16.2,14.6, 14.2,17.2, 12.4,19.4, 10.6,21.4,
      9,23.6, 7.4,25.8, 5.9,28.4, 5.6,31, 7,32.8 }, 4.6 },
  -- B : du haut vers la paroi du trou
  { { 35.6,4.4, 32.4,6, 29.8,8.4, 27.8,10.6, 25.8,12.8, 24.2,14.8, 22.2,16.6 }, 4 },
  { { 24,16.4, 20.4,17 }, 4 },
  -- C : du haut jusqu'au trou
  { { 38.2,5.4, 36.4,8.2, 34.6,11, 33.2,13.6, 32.6,16.4, 32.2,19.4, 31.8,22.2 }, { 3.6, 4.6 } },
  { { 32,15.8, 34.6,15.6, 37.2,15.4 }, 3 },
  -- D : bord en haut a droite
  { { 47,10.8, 43.6,10.8, 40.4,11.6, 38.2,12.8, 36.4,14.4 }, 3.2 },
  -- E : de la droite vers le trou, puis autour du blanc a droite du trou
  { { 45.2,12, 44.2,14.4, 43.2,16.6, 41.6,18.6, 40.8,21, 40.2,23, 42.4,24, 44.8,24.6, 46.4,26.2,
      44.8,28.6, 43.6,30.6, 42.6,32.4, 40.6,33.8, 38.4,33.4, 37.4,31.4, 37.4,29 }, 3.4 },
  { { 47.2,21.6, 49.2,21.4 }, 5 },
  -- M : de la paroi vers le bord gauche
  { { 18.4,21.8, 16,23.2, 13.8,25, 12.2,27, 11,29, 9.8,31, 7.6,32.4 }, 3.6 },
  -- N : le long du trou a gauche, puis vers le bas a gauche
  { { 19.6,24.4, 21,26.6, 21.2,28.6, 19.8,30.4, 18.4,32.6, 17,35.4, 15.8,38.2, 14.8,40.6, 14.6,42.6 }, 3.6 },
  { { 13.8,42.8, 16.6,43.2, 19.6,42.6 }, 3 },
  -- sous le trou : levre rose, deux coulures vers le bas
  { { 24.8,34.4, 27.6,34.6, 30.6,34.4 }, 1.8 },
  { { 24.6,35, 22.8,37.4, 21.2,39.4, 19.4,41.2 }, 3.2 },
  { { 29.8,35.2, 29.8,37.2, 28.8,39.2, 27.8,41.2, 27.4,43.2, 28.4,45.2, 30,46.2 }, 3.2 },
  { { 28.4,45.8, 31.8,45.8 }, 2.6 },
  -- J : a droite du blanc du bas
  { { 39,35, 38,37.2, 36.8,39.2, 35.4,41, 34,42.6, 32.8,44.2 }, 3.2 },
}
local PW = 0.82   -- largeur relevee (bord a bord) -> largeur peinte
for _, s in ipairs(pinks) do
  s[2] = type(s[2]) == "table" and { s[2][1] * PW, s[2][2] * PW } or s[2] * PW
end
for _, s in ipairs(pinks) do T:stroke(s[1], s[2], PKD, ON_ICE) end
-- flaque rose sur le bord gauche
T:fill({ 4.2,25.8, 6.6,25.2, 8.6,25.8, 8.8,27.6, 7.8,29.4, 8.6,30.8, 11.4,30.8, 12,32.4,
  10.6,34, 8,34.8, 5.6,34.4, 4,32.6, 3.6,29.4 }, PK, { clip = body, on = ON_ICE.on, line = PKD, t = 1 })
for _, s in ipairs(pinks) do
  local wd = s[2]
  local function core(v) return math.max(v - 1.7, 1) end
  local cw = type(wd) == "table" and { core(wd[1]), core(wd[2]) } or core(wd)
  local r = {}
  for i = 1, #s[1], 2 do r[#r + 1] = s[1][i] - 0.3; r[#r + 1] = s[1][i + 1] - 0.3 end
  T:stroke(r, cw, PK, { clip = body, on = on(PKD) })
end

local function at(x, y) if x < 0 or y < 0 or x >= FW or y >= FH then return nil end return P[y * FW + x] end
-- reflet rose clair sur le bord gauche du coeur de chaque bande (fiche : 'S')
local lit = {}
for key, v in pairs(P) do
  if v == PK then
    local x, y = key % FW, key // FW
    if at(x - 1, y) == PKD and at(x + 1, y) == PK then lit[key] = true end
  end
end
for key in pairs(lit) do P[key] = PKL end

-- ------------------------------------------------------------ ombre du blanc
-- le blanc s'assombrit sur son bord bas-droit : demi-teinte le long du bord,
-- gris dans les coins
local shade = {}
for key, v in pairs(P) do
  if v == WH then
    local x, y = key % FW, key // FW
    local r, d = at(x + 1, y) ~= WH, at(x, y + 1) ~= WH
    if r and d then shade[key] = WHS
    elseif r or d or at(x + 1, y + 1) ~= WH then shade[key] = WHM end
  end
end
for key, v in pairs(shade) do P[key] = v end
-- quelques grains gris dans le blanc (fiche : 'H', 'K' epars)
for _, g in ipairs({ { 41,9.6, 42.2,10.2 }, { 16.2,25.4, 17.2,25.8 }, { 14.2,27, 15,27.4 },
    { 12.6,13.4, 13.4,13.4 }, { 33.4,37.4, 34.2,37.4 }, { 19.4,36.6, 20.2,36.6 }, { 42.4,28.4, 43.2,28.4 } }) do
  T:stroke(g, 1, WHM, { on = on(WH) })
end

-- ------------------------------------------------------------ paroi et trou
local HOLE = { 28.6,23, 31,23.7, 33,25, 34,27.5, 33.8,30, 32.6,31.8, 30.5,33, 27.6,33,
  25.6,32, 24.3,30, 24,27.5, 24.6,25.2, 26.3,23.6 }
-- paroi interieure : dans l'ombre au-dessus du trou, mince sur les cotes
local WALL = { 24.6,17.6, 28,17.2, 30.8,17.8, 31.4,20.4, 33.2,22.8, 35.8,23.8, 37.6,26.4, 37,29.6,
  35.6,32.4, 32.6,34, 27,34.2, 24,33.6, 22.4,31.8, 21.8,28.6, 21.6,25.6, 20.6,23.4, 21.4,21, 22.8,19 }
local wall = T:fill(WALL, DK, IN)
-- la droite de la paroi, face au jour
T:fill({ 35.4,23.6, 37.6,26.2, 37.2,29.6, 35.8,29.4, 35,26.4, 34.4,24.4 }, MID, { clip = wall })
T:fill({ 36.4,24.6, 37.6,26.6, 36.8,27.8, 36,25.8 }, LT, { clip = wall })
-- levre rose sous le trou
T:stroke({ 25,34, 27.6,34.2, 30.4,34 }, 1.1, PKD, { clip = wall })

for key in pairs(T:mask(HOLE)) do P[key] = nil end

-- contour brun-prune (bord exterieur et bord du trou)
T:silhouette("O", 2)

px.writePxs(app.params.out .. "/item_beignet.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Beignet : icone du Sac, genere par beignet.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
  },
  palette = "include ../../palette.pxs\n",
  frames = { { name = "item_beignet", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\item_beignet.pxs")

end)
