-- Cle de l'appartement miteux : icone du Sac, objet de quete unique (PAS
-- legendaire : pas d'etincelles dorees) -> item_cle_appartement.png.
--
--   .\ase.ps1 lua assets-src\objets\cle_appartement\cle_appartement.lua --out assets-src\objets\cle_appartement
--   (ECRASE item_cle_appartement.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre cle_appartement [-Livrer]
--
-- Creation originale (aucune fiche modele) : une vieille cle en laiton
-- (la teinte du placeholder, #c9c04a), posee en diagonale pour occuper le
-- cadre comme ses voisines du Sac : anneau rond en haut a gauche, bague,
-- tige, panneton a deux dents en bas a droite. Un porte-cle en carton rose
-- (le rose de la facade de l'Appartement miteux, Tile.HouseMiteux #d98fb0)
-- pend a l'anneau par une ficelle, dans le coin vide en bas a gauche.
-- Lumiere en haut a gauche : liseres clairs cote haut, ombre cote bas.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_cle_appartement.png", 1, 68, 68, 26, 26)) : a densite 2,625,
-- 1 pixel natif = 1 pixel de l'ecran (meme convention que le coquillage).
-- Coordonnees en pixels natifs (px.tracer k = 1).
--
-- Palette LOCALE (palette partagee pleine, METIER.md) : a..n redefinis dans
-- item_cle_appartement.pxs apres l'include ; O (contour commun) vient de
-- palette.pxs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "a", "#5c4214" }, -- laiton : ombre profonde (traits internes)
  { "b", "#8f6c22" }, -- laiton : ombre
  { "c", "#c49a34" }, -- laiton : base
  { "d", "#e4c565" }, -- laiton : lumiere
  { "e", "#fff1bd" }, -- laiton : reflet
  { "f", "#9c5a78" }, -- carton rose : ombre profonde
  { "g", "#c07898" }, -- carton rose : ombre
  { "h", "#d98fb0" }, -- carton rose : base (facade de l'Appartement miteux)
  { "i", "#f0b8cf" }, -- carton rose : lumiere
  { "j", "#e8d9b8" }, -- ficelle
  { "k", "#b09c78" }, -- ficelle : ombre
  { "m", "#fbe3ee" }, -- oeillet du porte-cle
  { "n", "#7a4a5c" }, -- ecriture du porte-cle
}

-- repere de la tige : origine au pied de l'anneau, axe d le long de la
-- diagonale, n perpendiculaire (vers le bas a gauche)
local R2 = math.sqrt(0.5)
local OX, OY = 28, 28
local function st(s, t) return OX + (s - t) * R2, OY + (s + t) * R2 end
local function local_(x, y) local dx, dy = x - OX, y - OY; return (dx + dy) * R2, (dy - dx) * R2 end
local function polyST(list)
  local out = {}
  for i = 1, #list, 2 do local x, y = st(list[i], list[i + 1]); out[#out + 1] = x; out[#out + 1] = y end
  return { poly = out, sharp = true }
end

-- ------------------------------------------------------------ porte-cle rose (derriere la cle)
local TAG = { 3.5,46, 16,39.5, 24.5,54, 12,60.5 }            -- carton incline
local tag = T:fill({ poly = TAG, sharp = true }, "h", { line = "f", t = 1 })
for key in pairs(tag) do
  local x, y = key % FW, key // FW
  if P[key] == "h" then
    -- lumiere sur le bord haut du carton, ombre sur le bas
    local u = (x - 3.5) * 0.45 + (y - 46) * 0.9            -- distance vers le bas du carton
    if u > 13.2 then P[key] = "g" elseif u < 2.4 then P[key] = "i" end
  end
end
-- trois lignes d'ecriture (adresse griffonnee)
T:stroke({ 11.6,48.4, 17.6,45.4 }, 1.0, "n", { on = on("hig") })
T:stroke({ 13.4,51.8, 20.2,48.4 }, 1.0, "n", { on = on("hig") })
T:stroke({ 15.4,55.2, 19.6,53.1 }, 1.0, "n", { on = on("hig") })
-- oeillet
T:fill({ ell = { 7.6, 46.2, 1.9, 1.9 } }, "m", { line = "f", t = 1 })

-- ------------------------------------------------------------ anneau (tore)
local RC = { x = 18.6, y = 18.6 }
local RO, RI = 15.2, 5.6
local ring = T:fill({ ell = { RC.x, RC.y, RO, RO } }, "c", {})
for key in pairs(ring) do
  local x, y = key % FW + 0.5, key // FW + 0.5
  local dx, dy = x - RC.x, y - RC.y
  local r = math.sqrt(dx * dx + dy * dy)
  if r < RI then
    P[key] = nil                                           -- le trou de l'anneau
  else
    -- normale du tore : vers l'exterieur sur la moitie externe, vers le
    -- trou sur la moitie interne ; lumiere venant du haut-gauche
    local mid = (RO + RI) / 2
    local sgn = (r > mid) and 1 or -1
    local w = math.min(1, math.abs(r - mid) / ((RO - RI) / 2))
    local nx, ny = sgn * dx / r * w, sgn * dy / r * w
    local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
    local I = -0.62 * nx - 0.62 * ny + 0.48 * nz
    local v
    if I > 0.7 then v = "e" elseif I > 0.42 then v = "d" elseif I > 0.05 then v = "c" elseif I > -0.4 then v = "b" else v = "a" end
    P[key] = v
  end
end

-- ------------------------------------------------------------ tige, bague, panneton
-- (s : le long de la tige, t : en travers ; t < 0 = cote haut, eclaire)
local shaft = T:fill(polyST({ -3,-4.4, 34,-4.4, 36,-2.4, 36,4.4, -3,4.4 }), "c", {})
local bit = T:fill(polyST({ 22.4,4, 36,4, 36,13.4, 32.6,13.4, 32.6,9.4, 29.8,9.4, 29.8,13.4, 25.6,13.4, 25.6,10.4, 22.4,10.4 }), "c", {})
local collar = T:fill(polyST({ 1.4,-6.6, 5.4,-6.6, 5.4,6.6, 1.4,6.6 }), "c", {})
local collar2 = T:fill(polyST({ 7.4,-5.6, 9.6,-5.6, 9.6,5.6, 7.4,5.6 }), "c", {})
local metal = {}
for _, m in ipairs({ shaft, bit, collar, collar2 }) do for k in pairs(m) do metal[k] = true end end
for key in pairs(metal) do
  local x, y = key % FW + 0.5, key // FW + 0.5
  local s, t = local_(x, y)
  local v
  if collar[key] or collar2[key] then
    -- bague : petit cylindre en travers, reflet sur sa face haute
    if t < -2.6 then v = "d" elseif t < 1.8 then v = "c" elseif t < 4.4 then v = "b" else v = "a" end
    if t < -4.4 then v = "e" end
  elseif bit[key] and t > 4.2 then
    -- panneton : plaque plate, bord gauche eclaire, bout a l'ombre
    v = (s < 23.8) and "d" or "c"
    if t > 11.8 or s > 34.8 then v = "b" end
  else
    -- tige : cylindre, liseres clairs cote haut, ombre cote bas
    if t < -2.8 then v = "d" elseif t < -1.2 then v = "e" elseif t < 1.6 then v = "c" elseif t < 3.2 then v = "b" else v = "a" end
    if s > 34.4 then v = (t < 0) and "c" or "b" end
  end
  P[key] = v
end
-- separation nette entre tige et panneton
do
  local x0, y0 = st(22.6, 4.1)
  local x1, y1 = st(35.8, 4.1)
  T:stroke({ x0, y0, x1, y1 }, 0.9, "a", { on = on("bcde") })
end

-- ------------------------------------------------------------ silhouette 2 px
local all = {}
for key in pairs(P) do all[key] = true end
local dist, front = {}, {}
for key in pairs(all) do
  local x, y = key % FW, key // FW
  for _, d in ipairs(N4) do
    local nx, ny = x + d[1], y + d[2]
    if nx < 0 or ny < 0 or nx >= FW or ny >= FH or not all[ny * FW + nx] then dist[key] = 1; front[#front + 1] = key; break end
  end
end
for _, key in ipairs(front) do
  local x, y = key % FW, key // FW
  for _, d in ipairs(N4) do
    local nk = (y + d[2]) * FW + x + d[1]
    if all[nk] and not dist[nk] then dist[nk] = 2 end
  end
end
for key in pairs(dist) do P[key] = "O" end

-- ------------------------------------------------------------ ficelle
-- de l'oeillet du porte-cle a l'anneau, posee apres la silhouette : trop
-- fine pour un contour de 2 px, elle n'en a qu'un de 1 px contre le vide
local string_ = T:strokeMask({ 7.6,45, 7.2,39.6, 8.6,35.2, 11.4,31.4 }, 1.8)
for key in pairs(string_) do
  if P[key] == nil or P[key] == "O" then P[key] = "j" end
end
for key in pairs(string_) do
  local x, y = key % FW, key // FW
  if P[key] == "j" and x >= 8 then P[key] = "k" end        -- cote ombre
  for _, d in ipairs(N4) do
    local nx, ny = x + d[1], y + d[2]
    local nk = ny * FW + nx
    if nx >= 0 and ny >= 0 and nx < FW and ny < FH and P[nk] == nil then P[nk] = "O" end
  end
end

-- ------------------------------------------------------------ sortie
for key, v in pairs(P) do
  if #v ~= 1 then error("valeur interne non convertie : " .. v .. " en " .. (key % FW) .. "," .. (key // FW), 0) end
end
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_cle_appartement.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Cle de l'appartement miteux : icone du Sac (objet de quete), genere par cle_appartement.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..n redefinis ici (laiton, carton rose, ficelle), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_cle_appartement", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_cle_appartement.pxs")

end)
