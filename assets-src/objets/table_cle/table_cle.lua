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
-- Frame 0 (« cle ») : la veste en jean, la cle en laiton qui sort de la poche
-- de poitrine, anneau et porte-cle rose sur le marbre (memes teintes que
-- l'icone du Sac item_cle_appartement). Frame 1 (« veste ») : la meme veste,
-- sans la cle (Game.ts choisit la frame d'apres inventory.cle_appartement).
--
-- Le cadre couvre la carte de x 92..131, y 276..307 : le moteur le centre en
-- (112, 292) = keyTable (3,5 x 32, 9,5 x 32) remonte de 12 unites
-- (Game.ts::drawPaintedMapOverlays). Plateau de marbre de la table
-- (clausen_bar.lua) : ellipse de centre (112, 289), 16,5 x 8,5 ; bougie en
-- x 119..122, y 281..285 ; pied central x 110..113 a partir de y 300 : la
-- manche pendante reste a gauche du pied. L'ombre portee (1 px vers le bas a
-- droite) est calculee sur les vrais pixels de la carte (param map=).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local W, H = 40, 32
local OX, OY = 92, 276
local pc = px.pc

-- ------------------------------------------------------------ palette locale
local PAL = {
  { "1", "#1e2a48", "jean : ombre profonde (coutures, pli)" },
  { "2", "#2d4474", "jean : ombre" },
  { "3", "#3e5f98", "jean : base" },
  { "4", "#5c84bf", "jean : lumiere" },
  { "5", "#8fb0dc", "jean : reflet, boutons" },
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
  efece6 = "p", dcd8d0 = "p", bcb8b0 = "q", ["9a968e"] = "r",
  ["3e3f46"] = "s", ["4a4b53"] = "s", ["2a2b31"] = "t",
}

-- ------------------------------------------------------------ la veste
local J = px.canvas(W, H)
-- corps : pour chaque ligne, [x0, x1]
local BODY = {
  [8] = { 6, 18 }, [9] = { 5, 19 }, [10] = { 5, 19 }, [11] = { 5, 19 }, [12] = { 5, 19 },
  [13] = { 5, 19 }, [14] = { 5, 19 }, [15] = { 5, 19 }, [16] = { 6, 19 }, [17] = { 6, 18 }, [18] = { 6, 18 },
}
for y, r in pairs(BODY) do
  for x = r[1], r[2] do
    local c = "3"
    if x == r[1] or y == 8 then c = "4" end            -- bords eclaires (haut, gauche)
    if x == r[2] then c = "2" end                     -- bord a l'ombre
    if y >= 17 then c = (x == r[1]) and "3" or "2" end -- ceinture
    J:set(x, y, c)
  end
end
for x = 7, 17 do J:set(x, 17, "1") end                -- couture de la ceinture
-- pli en diagonale sur le pan gauche
J:set(8, 13, "2"); J:set(9, 14, "2")
-- ouverture du devant, boutons
for y = 10, 18 do J:set(12, y, "1") end
J:set(13, 11, "5"); J:set(11, 14, "5")
-- col en velours : bande du col au dos, revers le long du V, encolure sombre
J:stamp(7, 6, {
  ".887777776.",
  "88711111766",
  "..8711176..",
  "...87176...",
  "....7.6....",
})
-- poches de poitrine : rabat plus sombre, couture
J:rect(7, 10, 10, 10, "2"); J:rect(7, 11, 10, 11, "1")
J:rect(14, 10, 17, 10, "2"); J:rect(14, 11, 17, 11, "1")
-- manche gauche, qui pend par-dessus le bord du plateau
local SLEEVE = {
  [9] = { 3, 6 }, [10] = { 3, 6 }, [11] = { 3, 6 }, [12] = { 3, 6 }, [13] = { 3, 6 }, [14] = { 3, 6 },
  [15] = { 3, 6 }, [16] = { 3, 7 }, [17] = { 3, 7 }, [18] = { 3, 7 }, [19] = { 4, 7 }, [20] = { 4, 8 },
  [21] = { 4, 8 }, [22] = { 4, 8 }, [23] = { 4, 8 }, [24] = { 4, 8 },
}
for y, r in pairs(SLEEVE) do
  for x = r[1], r[2] do
    local c = (x == r[1]) and "4" or ((x == r[2]) and "2" or "3")
    if y >= 23 then c = (x == r[1]) and "4" or "3" end  -- revers du poignet
    if y == 22 then c = "1" end
    J:set(x, y, c)
  end
end
for y = 11, 19 do J:set(6, y, "1") end                -- couture d'epaule / emmanchure
J:set(4, 10, "5")                                     -- reflet sur l'epaule

-- ------------------------------------------------------------ la cle
local K = px.canvas(W, H)
local KX, KY = 10, 10          -- coin haut gauche de la grille de la cle
K:stamp(KX, KY, {
  "............OOOO..",
  ".......OO..OeddcO.",
  ".OOOOOOddOOdcOOcbO",
  "OddddddccdddO..ObO",
  "ObbbbbbbbbbcO..ObO",
  "OcccbOOaaOObbOObaO",
  "ObbObO.OO..ObaaaO.",
  ".OO.O.......OOOO..",
})
-- porte-cle rose pose a plat, accroche a l'anneau (contour commun)
K:stamp(KX + 17, KY + 2, {
  ".OOOO.",
  "OiihhO",
  "OhnnhO",
  "OhhngO",
  "OggggO",
  ".OOOO.",
})
local FLAP = {}

-- ------------------------------------------------------------ contour de la veste
local function outline(cv)
  local add = {}
  for key in pairs(cv.p) do
    local x, y = key % W, key // W
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local nx, ny = x + d[1], y + d[2]
      if nx >= 0 and ny >= 0 and nx < W and ny < H and cv.p[ny * W + nx] == nil then add[ny * W + nx] = true end
    end
  end
  for key in pairs(add) do cv.p[key] = "O" end
end
outline(J)

-- ------------------------------------------------------------ composition
local SH_JEAN = { ["5"] = "4", ["4"] = "3", ["3"] = "2", ["2"] = "1", ["1"] = "1" }
local function compose(withKey)
  local cv = px.canvas(W, H)
  for k, v in pairs(J.p) do cv.p[k] = v end
  if withKey then
    for k, v in pairs(K.p) do
      local x, y = k % W, k // W
      -- la cle passe SOUS le rabat de la poche
      local under = false
      for _, f in ipairs(FLAP) do if f[1] == x and f[2] == y then under = true end end
      if not under then cv.p[k] = v end
    end
    -- ombre de la cle sur le jean
    for k in pairs(K.p) do
      local x, y = k % W + 1, k // W + 1
      local nk = y * W + x
      if x < W and y < H and not K.p[nk] and J.p[nk] and SH_JEAN[J.p[nk]] then cv.p[nk] = SH_JEAN[J.p[nk]] end
    end
  end
  for _, f in ipairs(FLAP) do cv:set(f[1], f[2], f[3]) end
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

local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(PAL) do pal[#pal + 1] = string.format("%s %s    # %s", e[1], e[2], e[3]) end
px.writePxs(app.params.out .. "/prop_table_cle.pxs", {
  w = W, h = H, scale = 8,
  comment = {
    "Veste de Choupisson et cle de l'Appartement miteux sur la table du fond de Clausen (prop_table_cle).",
    "2 frames 40x32, 1 pixel = 1 unite monde : 0 = veste + cle, 1 = veste seule (cle prise).",
    "Genere par table_cle.lua, puis retouchable a la main (ne plus relancer le script ensuite).",
    "Pose par le moteur en (112, 292) sur map_clausen_bar (Game.ts::drawPaintedMapOverlays).",
  },
  palette = table.concat(pal, "\n"),
  frames = {
    { name = "cle", ms = 100, layers = { { name = "table", cv = F0 } } },
    { name = "veste", ms = 100, layers = { { name = "table", cv = F1 } } },
  },
})
print("[ok] prop_table_cle.pxs ecrit")
end)
