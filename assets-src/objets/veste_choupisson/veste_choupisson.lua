-- Veste de Choupisson : icone du Sac, objet legendaire (item_veste_choupisson.png).
--
--   .\ase.ps1 lua assets-src\objets\veste_choupisson\veste_choupisson.lua --out assets-src\objets\veste_choupisson
--   (ECRASE item_veste_choupisson.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre veste_choupisson [-Livrer]
--
-- Creation originale (aucune fiche modele) : la veste en jean posee sur la
-- table du fond de Clausen (prop_table_cle, assets-src/objets/table_cle/),
-- memes teintes de jean et meme col en velours marron, etalee de face,
-- manches ouvertes (la silhouette du sprite de la table) : col ouvert en V,
-- patte de boutonnage, deux poches de poitrine a rabat pointu et bouton,
-- empiecement, pinces, ceinture boutonnee, poignets. Legendaire : trois
-- etincelles dorees, le meme langage que le DST de math et la Terrine. Le
-- porte-cle rose n'en fait PAS partie (la cle a sa propre icone). Lumiere
-- en haut a gauche : pan et manche gauches eclaires, droite a l'ombre.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_veste_choupisson.png", 1, 68, 68, 26, 26)) : a densite 2,625,
-- 1 pixel natif = 1 pixel de l'ecran (meme convention que le coquillage).
-- Coordonnees en pixels natifs (px.tracer k = 1).
--
-- Palette LOCALE (palette partagee pleine, METIER.md) : redefinie dans
-- item_veste_choupisson.pxs apres l'include ; O (contour commun) vient de
-- palette.pxs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local function get(x, y) return T.cv:get(x, y) end
local function set(x, y, v) T.cv:set(x, y, v) end
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "1", "#22325a" }, -- jean : ombre profonde (coutures, interieur) -- teintes de prop_table_cle
  { "2", "#33548e" }, -- jean : ombre
  { "3", "#4872b4" }, -- jean : base
  { "4", "#6e98d4" }, -- jean : lumiere
  { "5", "#a8c6ec" }, -- jean : reflet
  { "6", "#5a3a22" }, -- col en velours : ombre
  { "7", "#8a5c32" }, -- col en velours
  { "8", "#b07a45" }, -- col en velours : lumiere
  { "k", "#e3e7ee" }, -- bouton de metal : lumiere
  { "l", "#9aa3b5" }, -- bouton de metal : ombre
  { "t", "#c68a1c" }, -- or : ombre (etincelles, comme la Terrine)
  { "u", "#f1c232" }, -- or : base
  { "v", "#fde88c" }, -- or : lumiere
  { "w", "#fffbe8" }, -- etincelle : coeur
}

-- ------------------------------------------------------------ pieces
-- corps, manches : masques separes (couture d'emmanchure, modele par piece)
local bodyM = T:mask({ poly = { 27,11, 41,11, 49.6,15.5, 50,57, 48.4,61.6, 19.6,61.6, 18,57, 18.4,15.5 }, sharp = true })
local slL = T:strokeMask({ 21.5,17.5, 14,29, 10,43, 8.6,55 }, { 11.5, 10 })
local slR = T:strokeMask({ 46.5,17.5, 54.2,29.5, 58,43.5, 59.2,54.6 }, { 11.5, 10 })
local owner = {}
for k in pairs(slL) do owner[k] = "L" end
for k in pairs(slR) do owner[k] = "R" end
for k in pairs(bodyM) do owner[k] = "B" end

-- modele : corps (pan gauche clair, pan droit a l'ombre), manches
for k, o in pairs(owner) do
  local x, y = k % FW, k // FW
  local v
  if o == "B" then
    local t = (x + 0.5 - 34) / 16
    if t < -0.72 then v = "4" elseif t < 0.45 then v = "3" else v = "2" end
    if y <= 17 and t < 0.45 then v = "4" end
  elseif o == "L" then
    -- manche gauche : bord exterieur (gauche) eclaire, bord interieur a l'ombre
    v = "3"
    if not owner[k - 1] or not owner[k - 2] or not owner[k - 3] then v = "4" end
    if not owner[k - 1] and y > 20 then v = "5" end
    if owner[k + 1] ~= "L" or owner[k + 2] ~= "L" then v = "2" end
  else
    v = "3"
    if not owner[k - 1] or owner[k - 1] == "B" or owner[k - 2] ~= "R" then v = "4" end
    if owner[k + 1] ~= "R" or owner[k + 2] ~= "R" or owner[k + 3] ~= "R" then v = "2" end
  end
  P[k] = v
end
-- couture d'emmanchure : 1 px sombre cote manche, contre le corps
for k, o in pairs(owner) do
  if o ~= "B" then
    local x, y = k % FW, k // FW
    for _, d in ipairs(N4) do
      if owner[(y + d[2]) * FW + x + d[1]] == "B" then P[k] = "O" end
    end
  end
end

-- ------------------------------------------------------------ poignets
for k, o in pairs(owner) do
  local x, y = k % FW, k // FW
  if o ~= "B" and y == 50 then P[k] = "1" end
  if o ~= "B" and y == 51 and P[k] ~= "O" then P[k] = (P[k] == "4") and "5" or ((P[k] == "3") and "4" or "3") end
end
set(12, 55, "5"); set(12, 56, "l")           -- bouton du poignet gauche
set(56, 55, "k"); set(56, 56, "l")           -- bouton du poignet droit

-- ------------------------------------------------------------ empiecement, pinces, ceinture
-- empiecement : couture en pointe de l'epaule vers la patte
T:stroke({ 18.6,24.5, 26,26, 33,27.5 }, 1, "1", { on = on("234") })
T:stroke({ 35,27.5, 42,26, 49.4,24.5 }, 1, "1", { on = on("234") })
-- pinces verticales sous les poches
for y = 41, 52 do set(24, y, "2"); set(44, y, "1") end
-- ceinture
for x = 18, 50 do if owner[53 * FW + x] == "B" then set(x, 53, "1") end end
for x = 18, 50 do if owner[54 * FW + x] == "B" and get(x, 54) == "4" then set(x, 54, "5") end end
for y = 54, 61 do set(24, y, "1"); set(44, y, "1") end

-- ------------------------------------------------------------ poches de poitrine
local function pocket(x0, lit)
  -- rabat pointu, contour sombre, bouton a la pointe
  T:fill({ poly = { x0,30, x0 + 10,30, x0 + 10,34, x0 + 5,37.5, x0,34 }, sharp = true }, lit and "4" or "3", { line = "1", t = 1 })
  -- couture du rabat
  for x = x0 + 1, x0 + 9 do if get(x, 31) == (lit and "4" or "3") then set(x, 31, lit and "5" or "4") end end
  -- poche sous le rabat : liseré de couture
  for y = 37, 41 do set(x0 + 1, y, "1"); set(x0 + 9, y, "1") end
  for x = x0 + 1, x0 + 9 do set(x, 41, "1") end
  -- bouton
  set(x0 + 4, 34, "k"); set(x0 + 5, 34, "k"); set(x0 + 4, 35, "k"); set(x0 + 5, 35, "l")
end
pocket(20, true)
pocket(38, false)

-- ------------------------------------------------------------ patte de boutonnage
for y = 24, 61 do set(34, y, "1") end
for y = 26, 61 do if get(35, y) == "3" then set(35, y, "4") end end
for _, by in ipairs({ 32, 40, 48, 56 }) do
  set(35, by, "k"); set(36, by, "k"); set(35, by + 1, "k"); set(36, by + 1, "l")
end

-- ------------------------------------------------------------ col en velours
local collar = T:fill({ poly = { 25,9.2, 43,9.2, 47,13.6, 46.4,23, 40,20, 34,27.2, 28,20, 21.6,23, 21,13.6 }, sharp = true }, "7")
-- cotes du velours (verticales), eclairage : feuille gauche claire, droite a l'ombre
for k in pairs(collar) do
  local x, y = k % FW, k // FW
  local rib = (x % 2 == 0)
  local v
  if x < 34 then v = rib and "8" or "7" else v = rib and "7" or "6" end
  P[k] = v
end
-- encolure : l'interieur du dos de la veste, dans l'ombre
T:fill({ poly = { 28.5,12.4, 39.5,12.4, 34,21.6 }, sharp = true }, "1")
T:fill({ poly = { 29.5,12.4, 38.5,12.4, 38.5,13.8, 29.5,13.8 }, sharp = true }, "2")   -- etiquette / fond d'encolure
-- contour 1 px du col (contre le jean comme contre le vide) et du V
local cm = {}
for k in pairs(collar) do cm[k] = true end
for k in pairs(cm) do
  local x, y = k % FW, k // FW
  if P[k] ~= "1" and P[k] ~= "2" then
    for _, d in ipairs(N4) do
      local nk = (y + d[2]) * FW + x + d[1]
      if not cm[nk] or P[nk] == "1" or P[nk] == "2" then P[k] = "O"; break end
    end
  end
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

-- ------------------------------------------------------------ etincelles dorees
local function sparkle(cx, cy, L)
  local m = {}
  local function put(x, y, v) m[y * FW + x] = v end
  for k = 1, L do
    local v = (k == L) and "u" or "v"
    put(cx + k, cy, v); put(cx - k, cy, v); put(cx, cy + k, v); put(cx, cy - k, v)
  end
  if L >= 3 then
    put(cx + 1, cy + 1, "u"); put(cx - 1, cy - 1, "v"); put(cx + 1, cy - 1, "v"); put(cx - 1, cy + 1, "u")
  end
  put(cx, cy, "w")
  for key in pairs(m) do
    local x, y = key % FW, key // FW
    for _, d in ipairs(N4) do
      local nk = (y + d[2]) * FW + x + d[1]
      if not m[nk] then P[nk] = "O" end
    end
  end
  for key, v in pairs(m) do P[key] = v end
end
sparkle(8, 9, 3)
sparkle(60, 8, 3)
sparkle(62, 37, 2)

-- ------------------------------------------------------------ sortie
for key, v in pairs(P) do
  if #v ~= 1 then error("valeur interne non convertie : " .. v .. " en " .. (key % FW) .. "," .. (key // FW), 0) end
  local x, y = key % FW, key // FW
  if x == 0 or y == 0 or x == FW - 1 or y == FH - 1 then error("pixel sur le bord du cadre : " .. x .. "," .. y, 0) end
end
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_veste_choupisson.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Veste de Choupisson : icone du Sac (objet legendaire), genere par veste_choupisson.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : 1..8 (jean, velours), k l (boutons), t..w (or) redefinis ici, le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_veste_choupisson", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] item_veste_choupisson.pxs ecrit")

end)
