-- Terrine de Yoann : icone du Sac, objet legendaire (item_terrine.png).
--
--   .\ase.ps1 lua assets-src\objets\terrine\terrine.lua --out assets-src\objets\terrine
--   (ECRASE item_terrine.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre objets\terrine [-Livrer]
--
-- Creation originale (aucune fiche modele) : un pot de terrine artisanale en
-- gres vernisse brun-roux (la teinte du placeholder, #a85a3a), pied de gres
-- nu beige, couvert d'un tissu vichy rouge (rappel de la devanture rouge de
-- la Boucherie de Yoann) dont trois pointes retombent sur le pot, noue d'une
-- ficelle de chanvre avec un noeud a boucles ; etiquette kraft « TERRINE »
-- (lettres 3x5) collee sur le ventre. Legendaire : trois etincelles dorees,
-- le meme langage que le DST de math. Lumiere en haut a gauche : reflet
-- vertical du vernis a gauche, flanc droit et bas du tissu dans l'ombre.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_terrine.png", 1, 68, 68, 26, 26)) : a densite 2,625, 1 pixel
-- natif = 1 pixel de l'ecran (meme convention que le coquillage).
--
-- Palette LOCALE (palette partagee pleine, METIER.md) : a..w redefinis dans
-- item_terrine.pxs apres l'include ; O (contour commun) vient de palette.pxs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local function get(x, y) return T.cv:get(x, y) end
local function set(x, y, v) T.cv:set(x, y, v) end
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "a", "#5a2618" }, -- gres vernisse : ombre profonde
  { "b", "#7f3a24" }, -- gres vernisse : ombre
  { "c", "#a85a3a" }, -- gres vernisse : base (teinte du placeholder)
  { "d", "#c6784c" }, -- gres vernisse : lumiere
  { "e", "#eab08a" }, -- reflet du vernis
  { "f", "#d9c29a" }, -- gres nu (pied) : base
  { "g", "#b09470" }, -- gres nu : ombre
  { "h", "#f7efe4" }, -- vichy : blanc
  { "i", "#dccbb8" }, -- vichy : blanc a l'ombre
  { "j", "#e27c6c" }, -- vichy : rouge clair (une rayure)
  { "k", "#b95a4e" }, -- vichy : rouge clair a l'ombre
  { "l", "#bd342d" }, -- vichy : rouge (croisement)
  { "m", "#86231f" }, -- vichy : rouge a l'ombre
  { "n", "#e4c287" }, -- ficelle : base
  { "p", "#a9824e" }, -- ficelle : ombre
  { "q", "#efdcae" }, -- etiquette kraft : base
  { "r", "#c9aa74" }, -- etiquette kraft : ombre, bord
  { "s", "#4a2a22" }, -- encre de l'etiquette
  { "t", "#c68a1c" }, -- or : ombre
  { "u", "#f1c232" }, -- or : base
  { "v", "#fde88c" }, -- or : lumiere
  { "w", "#fffbe8" }, -- etincelle : coeur
}

-- ------------------------------------------------------------ pot
local POT = {
  13,33, 55,33, 58.5,39, 60,47, 58.5,55, 55.5,60.5, 51,64.2, "c", 17,64.2, "c", 12.5,60.5, 9.5,55, 8,47, 9.5,39,
}
local pot = T:fill(POT, "POT")
local CX, RX = 34, 26
for key in pairs(pot) do
  local x, y = key % FW, key // FW
  local t = (x + 0.5 - CX) / RX
  local v
  if y >= 59 then
    v = (t > 0.35) and "g" or "f"
  else
    if t < -0.5 then v = "d" elseif t < 0.3 then v = "c" elseif t < 0.72 then v = "b" else v = "a" end
    if y >= 57 then v = (v == "d") and "c" or (v == "c" and "b" or "a") end -- bas assombri
    if t > -0.72 and t < -0.6 and y >= 38 and y <= 53 then v = "e" end   -- reflet du vernis
  end
  P[key] = v
end
-- joint entre vernis et gres nu
for x = 0, FW - 1 do if pot[58 * FW + x] then P[58 * FW + x] = "a" end end

-- ------------------------------------------------------------ etiquette kraft
local LX0, LY0, LX1, LY1 = 18, 46, 50, 56
for y = LY0, LY1 do
  for x = LX0, LX1 do
    local corner = (x == LX0 or x == LX1) and (y == LY0 or y == LY1)
    if not corner then
      local edge = x == LX0 or x == LX1 or y == LY0 or y == LY1
      local v = "q"
      if edge then v = "r" elseif x == LX1 - 1 or y == LY1 - 1 then v = "r" end
      set(x, y, v)
    end
  end
end
local GLYPH = {
  T = { "###", ".#.", ".#.", ".#.", ".#." },
  E = { "###", "#..", "##.", "#..", "###" },
  R = { "##.", "#.#", "##.", "#.#", "#.#" },
  I = { "###", ".#.", ".#.", ".#.", "###" },
  N = { "##.", "#.#", "#.#", "#.#", "#.#" },
}
local function write(x0, y0, s, v)
  local x = x0
  for ch in s:gmatch(".") do
    for j, row in ipairs(GLYPH[ch]) do
      for i = 1, 3 do if row:sub(i, i) == "#" then set(x + i - 1, y0 + j - 1, v) end end
    end
    x = x + 4
  end
end
write(21, 49, "TERRINE", "s")

-- ------------------------------------------------------------ tissu vichy
-- dome bombe au-dessus de la ficelle, jupe qui retombe en trois pointes
local DOME = { 10,33, 8.6,26, 12.5,17.5, 21,11.5, 34,9.5, 47,11.5, 55.5,17.5, 59.4,26, 58,33 }
local SKIRT = { poly = { 9,31, "c", 59,31, "c", 62,37, 62.5,43.5, "c", 56,40, 49,37.5, 42,39.5, 34.5,44, "c", 27,39.5, 20,37.5, 12,40, 5.5,43.5, "c", 6,37 } }
local cloth = {}
for k in pairs(T:fill(DOME, "CL")) do cloth[k] = true end
for k in pairs(T:fill(SKIRT, "CL")) do cloth[k] = true end
for key in pairs(cloth) do
  local x, y = key % FW, key // FW
  local cx, cy = (x // 4) % 2 == 0, (y // 4) % 2 == 0
  -- ombre qui suit le bombe du dome (normale d'un ellipsoide, lumiere haut-gauche) ; jupe : bas et flanc droit
  local nx, ny = (x + 0.5 - 34) / 27, (y + 0.5 - 31) / 22
  local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
  local I = -0.55 * nx - 0.5 * ny + 0.67 * nz
  local shade
  if y < 31 then shade = I < 0.5 else shade = y >= 38 or x >= 52 end
  local v
  if cx and cy then v = shade and "m" or "l"
  elseif cx or cy then v = shade and "k" or "j"
  else v = shade and "i" or "h" end
  P[key] = v
end
-- contour 1 px du tissu (contre le pot comme contre le vide)
for key in pairs(cloth) do
  local x, y = key % FW, key // FW
  for _, d in ipairs(N4) do
    local nx, ny = x + d[1], y + d[2]
    if nx < 0 or ny < 0 or nx >= FW or ny >= FH or not cloth[ny * FW + nx] then P[key] = "O"; break end
  end
end

-- ------------------------------------------------------------ ficelle et noeud
for x = 0, FW - 1 do
  if cloth[31 * FW + x] and P[31 * FW + x] ~= "O" then P[31 * FW + x] = "n" end
  if cloth[32 * FW + x] and P[32 * FW + x] ~= "O" then P[32 * FW + x] = "p" end
end
-- pans du noeud (derriere les boucles)
T:stroke({ 33,33, 32,37, 30.5,40.5 }, 2.2, "n", { line = "O", t = 1 })
T:stroke({ 36,33, 37,37, 38.5,41 }, 2.2, "n", { line = "O", t = 1 })
-- boucles
T:fill({ ell = { 29.3, 30.6, 4.4, 2.9, -12 } }, "n", { line = "O", t = 1 })
T:fill({ ell = { 39.7, 30.6, 4.4, 2.9, 12 } }, "n", { line = "O", t = 1 })
-- dessous des boucles et des pans dans l'ombre
for y = 31, 42 do for x = 24, 45 do
  if get(x, y) == "n" and (get(x, y + 1) == "O" or get(x + 1, y) == "O") and y >= 32 then set(x, y, "p") end
end end
set(29, 30, "O"); set(40, 30, "O")                           -- oeil des boucles
T:fill({ poly = { 32.5,29, 36.5,29, 36.5,33, 32.5,33 }, sharp = true }, "n", { line = "O", t = 1 })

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
sparkle(8, 10, 3)
sparkle(61, 17, 3)
sparkle(5, 57, 3)

-- ------------------------------------------------------------ sortie
for key, v in pairs(P) do
  if #v ~= 1 then error("valeur interne non convertie : " .. v .. " en " .. (key % FW) .. "," .. (key // FW), 0) end
end
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_terrine.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Terrine de Yoann : icone du Sac (objet legendaire), genere par terrine.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..w redefinis ici (gres, vichy, ficelle, kraft, or), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_terrine", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_terrine.pxs")

end)
