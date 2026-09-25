-- Cassonade rose : icone du Sac (item_cassonade.png).
--
--   .\ase.ps1 lua assets-src\objets\cassonade\cassonade.lua --out assets-src\objets\cassonade
--   (ECRASE item_cassonade.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre objets\cassonade [-Livrer]
--
-- DECALQUE de la fiche modele (METIER.md, « Ressembler a une fiche modele ») :
-- reference/item_cassonade_ia.png = le PNG IA d'origine (git ef3da69, 77x77,
-- jamais retouche). Tas de sucre rose en cone evase, sommet un peu a droite
-- du centre, pente gauche plus longue que la droite, jupe bosselee en bas ;
-- grains serres de 10 roses : cote gauche clair, parseme de grains blancs
-- scintillants, cote droit et bas-droit rose soutenu ; une douzaine de grains
-- isoles autour de la base (plus a gauche et a droite qu'en bas), bosses
-- collees sur les flancs ; contour brun-prune.
-- Silhouette, bosses et grains releves a la main sur la carte de pixels de
-- la fiche (coordonnees 0..77), peints a la resolution native avec
-- px.tracer ; le grain du sucre est un bruit deterministe (px.hash) module
-- par l'eclairage d'un cone. Aucun pixel de la fiche n'est copie.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_cassonade.png", 1, 68, 68, 26, 26)) : sur le telephone vise
-- (densite 2,625), 26 px CSS = 68,25 pixels reels, soit 1 pixel natif = 1
-- pixel de l'ecran (meme methode que le coquillage et le beignet).
--
-- Palette LOCALE (palette partagee pleine, METIER.md) : les chiffres 1 a 9 et
-- 'z' sont redefinis dans item_cassonade.pxs, apres l'include.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local K = FW / 77
local T = px.tracer(FW, FH, K, { ox = 0.4 })
local P = T.cv.p

-- rampe du sucre, du plus sombre au plus clair (teintes relevees sur la fiche)
local LOCAL = {
  { "1", "#a9546b" }, { "2", "#bb5574" }, { "3", "#c45a7c" }, { "4", "#d2688a" },
  { "5", "#e3799b" }, { "6", "#ea87a7" }, { "7", "#f198b4" }, { "8", "#f2a4bb" },
  { "9", "#f3b6c8" }, { "z", "#f5e6ea" },
}
local RAMP = { "2", "3", "4", "5", "6", "7", "8", "9" }
local SPARK = "z"

-- ------------------------------------------------------------ silhouette
local PILE = {
  37.6,12.6, 41.4,12.8, 44.4,15.4, 46.2,18.2, 48.2,20.4, 50.2,22.4, 52.2,24.4, 54,26.4,
  55.4,28.4, 57.4,30.4, 59.6,32.4, 62,34.4, 64.6,36.4, 66.2,38.6, 68,40.6, 69.6,42.6,
  70.6,45, 71,47.6, 70,49.8, 67.4,51.4, 66,53.4, 64,55, 61,56.4, 56,57.4, 50,57.8,
  47.6,59, 40,59, 34,58.2, 29,57.2, 24,56.2, 18.4,55.6, 14.6,53.2, 12,51.6, 8.4,51,
  7,48.2, 6.2,45, 6.4,42, 7.6,39.4, 10.2,37, 12.8,35, 16.8,33, 19,31.8, 21,29.8,
  22.2,27.8, 24.1,25.8, 25.7,23.8, 27.3,22, 28.9,20.2, 30.7,18, 32.8,16, 34.8,14.2,
}
-- bosses collees aux flancs et grains isoles : { cx, cy, rx, ry }
local LUMPS = {
  { 14.8, 34.8, 2.4, 1.7 },   -- flanc gauche
  { 63.6, 34.8, 2.6, 1.8 },   -- flanc droit
  { 8.6, 39, 2.2, 2 },        -- base gauche
  { 68.4, 39.6, 3.2, 2.2 },   -- base droite
  { 21.6, 56.2, 2.3, 1.4 },   -- dessous gauche
  { 53.8, 57, 2.2, 1.3 },     -- dessous droit
  { 44, 58, 4.4, 1.4 },       -- dessous milieu
}
local GRAINS = {
  { 72.4, 45, 2.2, 2 },
  { 3.4, 48.8, 1.9, 1.9 },
  { 73.3, 50.2, 1.5, 1.6 },
  { 11.2, 56.1, 1.6, 1.5 },
  { 30.4, 58.1, 1.8, 1.4 },
  { 36.2, 61, 2.1, 1.8 },
  { 63.4, 58, 2.3, 1.5 },
}

-- ------------------------------------------------------------ grain du sucre
-- fiche (fx, fy) -> eclairement du cone : clair a gauche, sombre a droite,
-- plus sombre dans le bas de la jupe
local function light(fx, fy)
  local half = math.max(3, math.min(32, (fy - 11.5) * 1.02))
  local axis = 40 - (fy - 13) * 0.05
  local t = (fx - axis) / half
  local I = 0.6 - 0.52 * t + (38 - fy) * 0.004
  if fy > 50 then I = I - (fy - 50) * 0.025 end
  return I
end

local function tint(I)
  local i = math.floor(I * #RAMP) + 1
  return RAMP[math.max(1, math.min(#RAMP, i))]
end

local function texture(m, lightFn, seed)
  for key in pairs(m) do
    local x, y = key % FW, key // FW
    local fx, fy = (x + 0.5 - T.ox) / K, (y + 0.5 - T.oy) / K
    local I = lightFn(fx, fy)
    I = I + (px.hash(x, y, seed) - 0.5) * 0.6 + (px.vnoise(x, y, 4, seed + 7) - 0.5) * 0.28
    P[key] = tint(I)
  end
end

local pile = T:fill(PILE, "5")
texture(pile, light, 11)
T:silhouette("O", 2)

-- bosses et grains : eclaires en haut a gauche, contour d'1 px natif
local function blob(e, seed, full)
  local g = full and 0.4 or 0.5
  local m = T:mask({ ell = { e[1], e[2], e[3] + g, e[4] + g } })
  local function lf(fx, fy)
    local d = ((fx - e[1]) / e[3] + (fy - e[2]) / e[4]) * 0.5
    return light(fx, fy) * 0.55 + 0.24 - d * 0.35
  end
  local final = {}
  for key in pairs(m) do final[key] = true end
  texture(final, lf, seed)
  -- contour : bord du grain, sauf la ou il rejoint le tas (la bosse le
  -- recouvre, le contour du tas passe autour)
  for key in pairs(final) do
    local x, y = key % FW, key // FW
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local nx, ny = x + d[1], y + d[2]
      local nk = ny * FW + nx
      if nx < 0 or ny < 0 or nx >= FW or ny >= FH or (not final[nk] and (full or not pile[nk])) then P[key] = "O"; break end
    end
  end
end
for i, e in ipairs(LUMPS) do blob(e, 100 + i, true) end
for i, e in ipairs(GRAINS) do blob(e, 200 + i) end

-- ------------------------------------------------------------ scintillement
-- grains blancs sur la partie eclairee (souvent 2 px, pour rester visibles a
-- densite 2) ; quelques points sombres cote ombre
for key in pairs(pile) do
  local v = P[key]
  if v ~= "O" then
    local x, y = key % FW, key // FW
    local fx, fy = (x + 0.5 - T.ox) / K, (y + 0.5 - T.oy) / K
    local I = light(fx, fy)
    local h = px.hash(x, y, 31)
    if I > 0.35 and h < (I - 0.35) * 0.22 then
      P[key] = SPARK
      -- petit eclat : un voisin a droite ou en dessous, blanc ou rose tres clair
      local h2 = px.hash(x, y, 32)
      local n = h2 < 0.5 and key + 1 or key + FW
      if pile[n] and P[n] ~= "O" then P[n] = px.hash(x, y, 33) < 0.5 and SPARK or "9" end
    elseif I < 0.45 and h > 0.965 then
      P[key] = "1"
    end
  end
end

-- palette locale ecrite apres l'include
local pal = { "include ../../palette.pxs", "palette" }
for _, c in ipairs(LOCAL) do pal[#pal + 1] = c[1] .. " " .. c[2] end

px.writePxs(app.params.out .. "/item_cassonade.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Cassonade : icone du Sac, genere par cassonade.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : 1..9 et z redefinis ici (rampe du sucre rose), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_cassonade", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\item_cassonade.pxs")

end)
