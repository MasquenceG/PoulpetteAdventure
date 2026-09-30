-- Veste de Choupisson et cle de l'Appartement miteux, posees sur la table du
-- fond de Clausen (prop_table_cle) : genere prop_table_cle.pxs, 2 frames de
-- 40x32, 1 pixel = 1 unite monde.
--
--   .\ase.ps1 lua assets-src\objets\table_cle\table_cle.lua --out assets-src\objets\table_cle map=public\assets\map_clausen_bar.png
--   puis .\assets-src\build.ps1 -Filtre table_cle
--
-- PAS de marqueur @livrable : ce script ECRASE prop_table_cle.pxs. Une fois le
-- .pxs retouche a la main, ne plus le relancer.
--
-- 2e version (30/09/2026) : la veste ET la cle se prennent ensemble, et un
-- proche de l'utilisateur n'avait pas compris qu'il fallait taper la table.
-- Frame 0 (« veste_cle ») : la veste en jean etalee sur le plateau, les deux
-- manches ouvertes (la silhouette de l'icone du Sac item_veste_choupisson),
-- la gauche qui pend par-dessus le bord ; la cle en laiton posee en travers
-- de la manche droite, anneau sur le marbre, porte-cle rose qui pend devant
-- le chant d'acier sombre, petit eclat sur l'anneau. Frame 1 (« vide ») :
-- entierement transparente, la table peinte dans map_clausen_bar.png reste
-- telle quelle (le moteur ne la dessine plus, voir Game.ts).
--
-- Le cadre couvre la carte de x 92..131, y 276..307 : le moteur le centre en
-- (112, 292) = keyTable (3,5 x 32, 9,5 x 32) remonte de 12 unites
-- (Game.ts::drawPaintedMapOverlays, KEY_TABLE_PROP_DY). Plateau de marbre de
-- la table (clausen_bar.lua) : ellipse de centre (112, 289), 16,5 x 8,5, soit
-- dans le cadre x 4..35, y 5..19 ; bougie en x 27..30, y 5..8 (laissee
-- visible) ; pied central x 18..21 a partir de y 24 du cadre. L'ombre portee
-- (1 px vers le bas a droite) est calculee sur les vrais pixels de la carte
-- (param map=).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local W, H = 40, 32
local OX, OY = 92, 276
local pc = px.pc
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

-- ------------------------------------------------------------ palette locale
local PAL = {
  { "1", "#22325a", "jean : ombre profonde (coutures, interieur)" },
  { "2", "#33548e", "jean : ombre" },
  { "3", "#4872b4", "jean : base" },
  { "4", "#6e98d4", "jean : lumiere" },
  { "5", "#a8c6ec", "jean : reflet, boutons" },
  { "6", "#5a3a22", "col en velours : ombre" },
  { "7", "#8a5c32", "col en velours" },
  { "8", "#b07a45", "col en velours : lumiere" },
  { "a", "#5c4214", "laiton : ombre profonde (item_cle_appartement)" },
  { "b", "#8f6c22", "laiton : ombre" },
  { "c", "#c49a34", "laiton : base" },
  { "d", "#e4c565", "laiton : lumiere" },
  { "e", "#fff1bd", "laiton : reflet" },
  { "f", "#9c5a78", "carton rose : ombre profonde" },
  { "g", "#c07898", "carton rose : ombre" },
  { "h", "#d98fb0", "carton rose : base (facade de l'Appartement miteux)" },
  { "i", "#f0b8cf", "carton rose : lumiere" },
  { "n", "#7a4a5c", "ecriture du porte-cle" },
  { "j", "#e8d9b8", "ficelle du porte-cle" },
  { "p", "#bcb8b0", "ombre sur le marbre clair (marbre de clausen_bar.lua)" },
  { "q", "#9a968e", "ombre sur le marbre veine" },
  { "r", "#7e7a73", "ombre sur le marbre sombre" },
  { "s", "#2a2b31", "ombre sur le chant d'acier" },
  { "t", "#1d1e22", "ombre sur le chant d'acier sombre" },
}

-- ------------------------------------------------------------ carte (ombres)
local map = px.loadImage(app.params.map)
local function hexAt(x, y)
  local v = map:getPixel(OX + x, OY + y)
  return string.format("%02x%02x%02x", pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v))
end
-- teinte de la carte -> teinte ombree (palette fermee)
local SHADE = {
  efece6 = "p", dcd8d0 = "p", f4efe4 = "p", bcb8b0 = "q", ["9a968e"] = "r",
  ["3e3f46"] = "s", ["4a4b53"] = "s", ["2a2b31"] = "t",
}

-- ------------------------------------------------------------ la veste
-- Trace a 1 unite = 1 pixel : corps, puis manches (masques separes pour la
-- couture d'emmanchure).
local T = px.tracer(W, H, 1)
local body = T:mask({ poly = { 10,6, 19,6, 20.4,7.6, 20.4,17.4, 19.4,19, 9.6,19, 8.6,17.4, 8.6,7.6 }, sharp = true })
local sleeveL = T:strokeMask({ 9.8,7.8, 6.6,11.2, 4.9,15.2, 4.5,19.6, 4.6,24.4 }, 4.4)
local sleeveR = T:strokeMask({ 19.2,7.8, 22.4,11.4, 25.4,15.6 }, 4.4)

local J = px.canvas(W, H)
local owner = {}
for k in pairs(sleeveL) do J.p[k] = "3"; owner[k] = "L" end
for k in pairs(sleeveR) do J.p[k] = "3"; owner[k] = "R" end
for k in pairs(body) do J.p[k] = "3"; owner[k] = "B" end
-- modele : lisere clair en haut / a gauche, ombre en bas / a droite (par piece)
local shadeTab = {}
for k in pairs(J.p) do
  local x, y = k % W, k // W
  local function same(dx, dy) return owner[(y + dy) * W + x + dx] == owner[k] end
  local v = "3"
  if not same(-1, 0) or not same(0, -1) then v = "4" end
  if not same(1, 0) or not same(0, 1) then v = "2" end
  -- couture entre manche et corps : dans la teinte la plus sombre, cote manche
  if owner[k] ~= "B" then
    for _, d in ipairs(N4) do
      if owner[(y + d[2]) * W + x + d[1]] == "B" then v = "1" end
    end
  end
  shadeTab[k] = v
end
for k, v in pairs(shadeTab) do J.p[k] = v end
-- la manche droite est a l'ombre de la lumiere haut-gauche : un cran plus sombre
for k in pairs(sleeveR) do
  if owner[k] == "R" and J.p[k] == "4" then J.p[k] = "3" elseif owner[k] == "R" and J.p[k] == "3" then J.p[k] = "2" end
end
-- pan droit du corps plus sombre que le gauche (volume)
for y = 11, 18 do for x = 16, 20 do if owner[y * W + x] == "B" and J.p[y * W + x] == "3" then J.p[y * W + x] = "2" end end end

-- poignets (revers) : une couture, puis une bande claire
for x = 1, 9 do if owner[21 * W + x] == "L" then J:set(x, 21, "1") end end
for _, p in ipairs({ { 22, 16 }, { 23, 15 }, { 24, 14 }, { 25, 13 }, { 26, 12 } }) do if owner[p[2] * W + p[1]] == "R" then J:set(p[1], p[2], "1") end end

-- empiecement (couture en pointe sous le col) et ceinture
for x = 9, 13 do J:set(x, 10, "2") end
for x = 15, 19 do J:set(x, 10, "1") end
for x = 10, 19 do J:set(x, 16, "1") end
J:set(11, 17, "5"); J:set(18, 17, "5")
-- patte de boutonnage (au milieu, x 14) et boutons
for y = 9, 18 do J:set(14, y, "1") end
J:set(15, 12, "5"); J:set(15, 14, "5")
-- col en velours : bande au dos, grands revers en V, encolure sombre
J:stamp(9, 5, {
  ".887777766.",
  "88871117666",
  ".888717666.",
  "..8887666..",
  "....876....",
})
-- contour prune 1 px (4-voisinage) de la veste
local function outline(cv)
  local add = {}
  for key in pairs(cv.p) do
    local x, y = key % W, key // W
    for _, d in ipairs(N4) do
      local nx, ny = x + d[1], y + d[2]
      if nx >= 0 and ny >= 0 and nx < W and ny < H and cv.p[ny * W + nx] == nil then add[ny * W + nx] = true end
    end
  end
  for key in pairs(add) do cv.p[key] = "O" end
end
outline(J)

-- ------------------------------------------------------------ la cle
-- posee en travers du poignet droit : panneton sur le jean, anneau sur le
-- marbre ; eclat « e » en haut a gauche de l'anneau
local K = px.canvas(W, H)
local KX, KY = 19, 9
K:stamp(KX, KY, {
  "..........OOOOO..",
  ".........OddddcO.",
  "..OOOOOOOdeOOObcO",
  ".OddddddcdcO..OcO",
  ".ObbbbbbbbbO..ObO",
  ".OcbOcbOOabbOObaO",
  ".OO.OO.O.OObbbbO.",
  "..........OOOOO..",
})
-- ficelle et porte-cle rose qui pend devant le chant de la table
local TAG = {
  "..j...",
  ".OjO..",
  "OiihhO",
  "OihnhO",
  "OhnnhO",
  "OhhngO",
  "OgggfO",
  ".OOOO.",
}
K:stamp(KX + 11, KY + 8, TAG)
-- eclat : reflet de 2 px en haut a gauche de l'anneau (+ celui du stamp)
K:set(KX + 10, KY + 1, "e"); K:set(KX + 11, KY + 1, "e")

-- ------------------------------------------------------------ composition
local SH_JEAN = { ["5"] = "4", ["4"] = "3", ["3"] = "2", ["2"] = "1", ["1"] = "1" }
local function compose(withAll)
  local cv = px.canvas(W, H)
  if not withAll then return cv end
  for k, v in pairs(J.p) do cv.p[k] = v end
  for k, v in pairs(K.p) do cv.p[k] = v end
  -- ombre de la cle sur le jean
  for k in pairs(K.p) do
    local x, y = k % W + 1, k // W + 1
    local nk = y * W + x
    if x < W and y < H and not K.p[nk] and J.p[nk] and SH_JEAN[J.p[nk]] then cv.p[nk] = SH_JEAN[J.p[nk]] end
  end
  -- ombre portee sur la table (1 px vers le bas a droite), vraies teintes de la carte
  local cast = {}
  for k in pairs(cv.p) do
    local x, y = k % W + 1, k // W + 1
    if x < W and y < H and cv.p[y * W + x] == nil then cast[y * W + x] = true end
  end
  for k in pairs(cast) do
    local s = SHADE[hexAt(k % W, k // W)]
    if s then cv.p[k] = s end
  end
  return cv
end
local F0, F1 = compose(true), compose(false)

-- rien ne touche le bord du cadre
for k in pairs(F0.p) do
  local x, y = k % W, k // W
  if x == 0 or y == 0 or x == W - 1 or y == H - 1 then error("pixel sur le bord du cadre : " .. x .. "," .. y, 0) end
end

local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(PAL) do pal[#pal + 1] = string.format("%s %s    # %s", e[1], e[2], e[3]) end
px.writePxs(app.params.out .. "/prop_table_cle.pxs", {
  w = W, h = H, scale = 8,
  comment = {
    "Veste de Choupisson et cle de l'Appartement miteux sur la table du fond de Clausen (prop_table_cle).",
    "2 frames 40x32, 1 pixel = 1 unite monde : 0 = veste + cle, 1 = vide (tout est pris ensemble).",
    "Genere par table_cle.lua, puis retouchable a la main (ne plus relancer le script ensuite).",
    "Pose par le moteur en (112, 292) sur map_clausen_bar (Game.ts::drawPaintedMapOverlays).",
  },
  palette = table.concat(pal, "\n"),
  frames = {
    { name = "veste_cle", ms = 100, layers = { { name = "table", cv = F0 } } },
    { name = "vide", ms = 100, layers = { { name = "table", cv = F1 } } },
  },
})
print("[ok] prop_table_cle.pxs ecrit")
end)