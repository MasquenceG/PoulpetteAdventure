-- PC avec Minecraft : icone du Sac, objet LEGENDAIRE (trois etincelles
-- dorees, comme le DST de math, la Terrine et la Veste) -> item_pc_minecraft.png.
--
--   .\ase.ps1 lua assets-src\objets\pc_minecraft\pc_minecraft.lua --out assets-src\objets\pc_minecraft
--   (ECRASE item_pc_minecraft.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\ase.ps1 build assets-src\objets\pc_minecraft\item_pc_minecraft.pxs --out assets-src\objets\pc_minecraft\build
--
-- Creation originale (aucune fiche modele) : l'ordinateur portable de
-- chatChoux pendant son stage a DLR, ouvert, vu de face. L'ecran montre un
-- monde de cubes generique : ciel bleu, soleil carre, nuage en pave, relief
-- en escalier de blocs d'herbe (dessus vert, cote de terre brune tachetee),
-- un arbre cubique et une couche de pierre. Aucun logo ni typographie du
-- jeu. Coque gris anthracite, clavier en perspective, pave tactile ; une
-- petite chouette-autocollant rose sur le bord du clavier (clin d'oeil a
-- chatChoux). Lumiere en haut a gauche.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_pc_minecraft.png", 1, 68, 68, 26, 26)) : a densite 2,625,
-- 1 pixel natif = 1 pixel de l'ecran. Coordonnees en pixels natifs.
-- Palette LOCALE (palette partagee pleine, METIER.md).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "a", "#262830" }, -- coque : ombre profonde (bords d'ecran, touches)
  { "b", "#3e414b" }, -- coque : ombre
  { "c", "#595d6a" }, -- coque : base
  { "d", "#7d8291" }, -- coque : lumiere
  { "e", "#a6abb8" }, -- coque : reflet
  { "f", "#7fb6f2" }, -- ciel
  { "g", "#a9d2fb" }, -- ciel : haut clair
  { "h", "#ffe46a" }, -- soleil
  { "i", "#f4f8ff" }, -- nuage
  { "j", "#62b33d" }, -- herbe
  { "k", "#3f8a2c" }, -- herbe : ombre
  { "q", "#8d5b34" }, -- terre
  { "r", "#6a4225" }, -- terre : ombre
  { "s", "#b07a48" }, -- terre : clair
  { "t", "#8a8d93" }, -- pierre
  { "u", "#6c6f76" }, -- pierre : ombre
  { "v", "#2f6b22" }, -- feuillage
  { "w", "#e79ab8" }, -- autocollant rose
  { "x", "#e8484a" }, -- LED rouge de la tour
  { "y", "#4a8fe8" }, -- LED bleue de la tour
  { "l", "#c68a1c" }, -- or : ombre
  { "m", "#f1c232" }, -- or : base
  { "n", "#fde88c" }, -- or : lumiere
  { "p", "#fffbe8" }, -- etincelle : coeur
}

local function rect(x0, y0, x1, y1, v, only)
  for y = y0, y1 do for x = x0, x1 do
    local k = y * FW + x
    if not only or only[P[k]] then P[k] = v end
  end end
end
local function onset(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

-- ------------------------------------------------------------ tour (derriere, a gauche)
local TX0, TY0, TX1, TY1 = 4, 17, 17, 53
rect(TX0, TY0, TX1, TY1, "c")
rect(TX0, TY0, TX1, TY0 + 1, "d")               -- dessus eclaire
rect(TX0, TY0, TX0 + 1, TY1, "d")               -- arete gauche eclairee
rect(TX1 - 1, TY0 + 2, TX1, TY1, "b")           -- cote droit a l'ombre
rect(TX0 + 4, TY0 + 5, TX0 + 10, TY0 + 5, "a")  -- baies
rect(TX0 + 4, TY0 + 8, TX0 + 10, TY0 + 8, "a")
-- bande de LED arc-en-ciel et bouton vert (comme prop_bureau_pc)
local LED = { "x", "h", "j", "y" }
for i, v in ipairs(LED) do rect(TX0 + 4, TY0 + 11 + (i - 1) * 3, TX0 + 5, TY0 + 12 + (i - 1) * 3, v) end
rect(TX0 + 5, TY1 - 5, TX0 + 6, TY1 - 4, "j")

-- ------------------------------------------------------------ ecran (devant la tour)
local LX0, LY0, LX1, LY1 = 15, 7, 63, 42
rect(LX0, LY0, LX1, LY1, "c")
rect(LX0, LY0, LX1, LY0 + 1, "d")               -- arete haute eclairee
rect(LX0, LY0, LX0 + 1, LY1, "d")               -- arete gauche eclairee
rect(LX1 - 1, LY0 + 2, LX1, LY1, "b")           -- cote droit a l'ombre
rect(LX0, LY0, LX0, LY0, "e")
-- pied
rect(35, LY1 + 1, 42, LY1 + 4, "b")
rect(29, LY1 + 5, 48, LY1 + 6, "c")
rect(29, LY1 + 5, 48, LY1 + 5, "d")
-- dalle
local SX0, SY0, SX1, SY1 = 19, 11, 59, 38
rect(SX0 - 1, SY0 - 1, SX1 + 1, SY1 + 1, "a")

-- ------------------------------------------------------------ monde de cubes (6x6 par bloc)
rect(SX0, SY0, SX1, SY1, "f")
rect(SX0, SY0, SX1, SY0 + 5, "g")
-- soleil carre et nuage en pave
rect(SX0 + 15, SY0 + 2, SX0 + 20, SY0 + 7, "h")
rect(SX0 + 2, SY0 + 5, SX0 + 12, SY0 + 8, "i")
rect(SX0 + 5, SY0 + 3, SX0 + 10, SY0 + 4, "i")
-- relief : hauteur (en blocs) de chaque colonne de 6 px, depuis le bas
local B = 6
local cols = { 2, 3, 4, 3, 2, 2, 3 }
local base = SY1 + 1
for i, hgt in ipairs(cols) do
  local x0 = SX0 + (i - 1) * B
  local x1 = math.min(SX1, x0 + B - 1)
  for j = 1, hgt do
    local y1 = base - (j - 1) * B - 1
    local y0 = y1 - B + 1
    local top = (j == hgt)
    if j == 1 then
      -- pierre tout en bas
      rect(x0, y0, x1, y1, "t")
      rect(x0 + 1, y0 + 2, x0 + 2, y0 + 3, "u"); rect(x1 - 1, y1 - 1, x1, y1, "u")
    else
      rect(x0, y0, x1, y1, "q")
      rect(x0 + 1, y0 + 3, x0 + 1, y0 + 3, "r"); rect(x0 + 4, y0 + 1, x0 + 4, y0 + 1, "s"); rect(x0 + 3, y1, x0 + 3, y1, "r")
    end
    if top then
      -- dessus d'herbe (2 px) qui deborde sur le cote en franges
      rect(x0, y0, x1, y0 + 1, "j")
      rect(x0 + 1, y0 + 2, x0 + 1, y0 + 2, "j"); rect(x0 + 4, y0 + 2, x0 + 4, y0 + 2, "j")
      rect(x1, y0, x1, y0 + 1, "k")
    end
  end
end
-- arbre cubique sur la colonne 5
do
  local x0 = SX0 + 4 * B
  local gy = base - 2 * B            -- dessus de la colonne 5
  rect(x0 + 2, gy - 8, x0 + 3, gy - 1, "r")                -- tronc
  rect(x0 - 2, gy - 15, x0 + 7, gy - 8, "v")               -- feuillage
  rect(x0 - 2, gy - 15, x0 + 7, gy - 14, "j")
  rect(x0 + 5, gy - 13, x0 + 7, gy - 8, "k")
end
-- reflet de dalle en haut a gauche
rect(SX0, SY0, SX0 + 2, SY0, "i", onset("g"))
rect(SX0, SY0 + 1, SX0, SY0 + 2, "i", onset("g"))
-- voyant d'alimentation sous la dalle
rect(38, LY1 - 1, 39, LY1 - 1, "j")

-- ------------------------------------------------------------ clavier et souris (devant)
local KX0, KY0, KX1, KY1 = 12, 52, 53, 59
rect(KX0, KY0, KX1, KY1, "d")
rect(KX0, KY1 - 1, KX1, KY1, "b")               -- tranche avant
for r = 0, 1 do
  local y = KY0 + 1 + r * 3
  local x = KX0 + 2 + r
  while x + 2 <= KX1 - 2 do
    rect(x, y, x + 2, y + 1, "a")
    rect(x, y, x + 2, y, "b")
    x = x + 4
  end
end
-- souris
rect(56, 53, 61, 59, "d")
rect(56, 53, 61, 53, "e")
rect(58, 53, 58, 55, "a")
rect(56, 58, 61, 59, "b")
-- autocollant chouette rose sur la tour (clin d'oeil a chatChoux)
rect(TX0 + 8, TY1 - 9, TX0 + 11, TY1 - 7, "w")
rect(TX0 + 8, TY1 - 10, TX0 + 8, TY1 - 10, "w"); rect(TX0 + 11, TY1 - 10, TX0 + 11, TY1 - 10, "w")
rect(TX0 + 9, TY1 - 9, TX0 + 9, TY1 - 9, "a"); rect(TX0 + 10, TY1 - 9, TX0 + 10, TY1 - 9, "a")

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
for key in pairs(dist) do P[key] = "O" end
-- deuxieme pixel de contour : a l'exterieur (le dessin est deja au bord)
for _, key in ipairs(front) do
  local x, y = key % FW, key // FW
  for _, d in ipairs(N4) do
    local nx, ny = x + d[1], y + d[2]
    if nx >= 0 and ny >= 0 and nx < FW and ny < FH and not all[ny * FW + nx] then P[ny * FW + nx] = "O" end
  end
end

-- ------------------------------------------------------------ etincelles dorees (objet legendaire)
local function sparkle(cx, cy, L)
  local m = {}
  local function put(x, y, v) m[y * FW + x] = v end
  for k = 1, L do
    local v = (k == L) and "m" or "n"
    put(cx + k, cy, v); put(cx - k, cy, v); put(cx, cy + k, v); put(cx, cy - k, v)
  end
  if L >= 3 then
    put(cx + 1, cy + 1, "m"); put(cx - 1, cy - 1, "n"); put(cx + 1, cy - 1, "n"); put(cx - 1, cy + 1, "m")
  end
  put(cx, cy, "p")
  for key, v in pairs(m) do
    local x, y = key % FW, key // FW
    for _, d in ipairs(N4) do
      local nk = (y + d[2]) * FW + x + d[1]
      if not m[nk] then P[nk] = "O" end
    end
  end
  for key, v in pairs(m) do P[key] = v end
end
sparkle(5, 5, 3)
sparkle(63, 47, 3)
sparkle(6, 61, 3)

-- ------------------------------------------------------------ sortie
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_pc_minecraft.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "PC avec Minecraft : icone du Sac (objet legendaire), genere par pc_minecraft.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..w redefinis ici (coque, monde de cubes, or), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_pc_minecraft", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_pc_minecraft.pxs")

end)
