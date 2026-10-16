-- DST de math de chatChoux : icone du Sac, objet legendaire (item_dst_math.png).
--
--   .\ase.ps1 lua assets-src\objets\dst_math\dst_math.lua --out assets-src\objets\dst_math
--   (ECRASE item_dst_math.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre objets\dst_math [-Livrer]
--
-- Creation originale (aucune fiche modele) : une copie double d'examen
-- francaise, ivoire, vue de face. Carreaux Seyes simplifies (une ligne bleu
-- pale toutes les 4 lignes de pixels), marge rouge a gauche, en-tete sans
-- lignes avec le nom « chatChoux » a l'encre bleue (lettres 3x5) souligne
-- deux fois au stylo rouge, note entouree en rouge, lignes d'ecriture
-- manuscrite, coin superieur droit corne. Legendaire : une gommette etoile
-- doree collee en bas a droite et trois etincelles dorees autour de la
-- feuille. La seconde feuille de la copie double depasse de 2 px en bas et a
-- droite (epaisseur). Lumiere en haut a gauche.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_dst_math.png", 1, 68, 68, 26, 26)) : a densite 2,625, 1 pixel
-- natif = 1 pixel de l'ecran (meme convention que le coquillage).
--
-- Palette LOCALE (palette partagee pleine, METIER.md) : a..p redefinis dans
-- item_dst_math.pxs apres l'include ; O (contour commun) vient de palette.pxs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local cv = px.canvas(FW, FH)
local P = cv.p
local function get(x, y) return cv:get(x, y) end
local function set(x, y, v) cv:set(x, y, v) end

local LOCAL = {
  { "a", "#fdf8e6" }, -- papier : lumiere
  { "b", "#f4eac6" }, -- papier : base (ivoire)
  { "c", "#e2d19c" }, -- papier : ombre (seconde feuille, rabat)
  { "d", "#c4a86c" }, -- papier : ombre profonde (tranche)
  { "e", "#a3b8df" }, -- lignes Seyes (bleu pale)
  { "g", "#e7848c" }, -- marge (rouge rose)
  { "h", "#2e3d8a" }, -- encre bleue
  { "i", "#cc3440" }, -- stylo rouge
  { "k", "#7a4f14" }, -- or : ombre profonde
  { "l", "#c68a1c" }, -- or : ombre
  { "m", "#f1c232" }, -- or : base
  { "n", "#fde88c" }, -- or : lumiere
  { "p", "#fffbe8" }, -- etincelle : coeur
}

-- ------------------------------------------------------------ feuilles
-- feuille avant x 11..54, y 4..61 ; seconde feuille decalee de (+4, +4) ;
-- coin corne : la diagonale x - y = 43 coupe les deux feuilles a la fois.
local FX0, FY0, FX1, FY1 = 9, 3, 56, 60
local D = 4
local CUT = FX1 - FY0 - 7
local function cut(x, y) return x - y > CUT end
local function inFront(x, y) return x >= FX0 and x <= FX1 and y >= FY0 and y <= FY1 and not cut(x, y) end
local function inBack(x, y) return x >= FX0 + D and x <= FX1 + D and y >= FY0 + D and y <= FY1 + D and not cut(x, y) end

for y = 0, FH - 1 do
  for x = 0, FW - 1 do
    if inFront(x, y) then set(x, y, "b")
    elseif inBack(x, y) then set(x, y, "c") end
  end
end
-- tranche de la feuille avant (la ou elle touche la seconde feuille)
for y = FY0, FY1 do
  for x = FX0, FX1 do
    if inFront(x, y) and ((inBack(x + 1, y) and not inFront(x + 1, y)) or (inBack(x, y + 1) and not inFront(x, y + 1))) then
      set(x, y, "d")
    end
  end
end

-- ------------------------------------------------------------ en-tete : nom
local GLYPH = {
  C = { ".##", "#..", "#..", "#..", ".##" },
  h = { "#..", "#..", "##.", "#.#", "#.#" },
  a = { "...", "...", ".##", "#.#", ".##" },
  t = { ".#.", "###", ".#.", ".#.", "..#" },
  o = { "...", "...", ".#.", "#.#", ".#." },
  u = { "...", "...", "#.#", "#.#", ".##" },
  x = { "...", "...", "#.#", ".#.", "#.#" },
  ["2"] = { "##.", "..#", ".#.", "#..", "###" },
  ["0"] = { ".#.", "#.#", "#.#", "#.#", ".#." },
}
local function write(x0, y0, s, v)
  local x = x0
  for ch in s:gmatch(".") do
    local g = GLYPH[ch]
    for j, row in ipairs(g) do
      for i = 1, 3 do if row:sub(i, i) == "#" then set(x + i - 1, y0 + j - 1, v) end end
    end
    x = x + 4
  end
end
local NX, NY = 13, 11
write(NX, NY, "chatChoux", "h")
-- souligne deux fois au stylo rouge (a la regle, un peu plus long que le nom)
for x = NX - 1, NX + 36 do set(x, NY + 7, "i"); set(x, NY + 9, "i") end

-- ------------------------------------------------------------ lignes Seyes + marge
local LINES = {}
for y = 24, 56, 4 do LINES[#LINES + 1] = y end
for _, y in ipairs(LINES) do
  for x = FX0 + 2, FX1 - 1 do if get(x, y) == "b" then set(x, y, "e") end end
end
local MX = 18
for y = 22, FY1 - 2 do if get(MX, y) == "b" or get(MX, y) == "e" then set(MX, y, "g") end end

-- ------------------------------------------------------------ note entouree
local GX, GY = 47, 29
for y = GY - 7, GY + 7 do
  for x = GX - 8, GX + 8 do
    local r = ((x - GX) / 6.6) ^ 2 + ((y - GY) / 5.6) ^ 2
    if r <= 1 and r >= 0.62 then set(x, y, "i") end
  end
end
write(GX - 3, GY - 2, "20", "i")

-- ------------------------------------------------------------ ecriture manuscrite
-- mots a l'encre sur les lignes (x-height 2 px, quelques hampes), graine fixe
local function busy(x, y)
  -- zones reservees : note (haut droit), gommette (bas droit)
  if x >= GX - 9 and y <= GY + 7 then return true end
  if x >= 38 and y >= 43 then return true end
  return false
end
local seed = 7
for li, ly in ipairs(LINES) do
  if li >= 2 then
    local x = MX + 2 + (li % 2)
    local stop = FX1 - 3
    while x < stop do
      local len = 4 + math.floor(px.hash(x, ly, seed) * 6)
      -- cursive : jambages en « n » (bas, haut, bas...) sur 2 px de haut,
      -- une hampe de temps en temps (l, d, t)
      for k = 0, len - 1 do
        local cx = x + k
        if cx > stop or busy(cx + 1, ly) then break end
        local r = px.hash(cx, ly, seed + 2)
        if k % 2 == 0 then set(cx, ly - 1, "h") else set(cx, ly - 2, "h") end
        if r > 0.86 and k % 2 == 0 then set(cx, ly - 2, "h"); set(cx, ly - 3, "h") end
      end
      x = x + len + 2
      if busy(x, ly) then break end
    end
  end
end
-- ------------------------------------------------------------ lumiere
-- liseré clair en haut et a gauche de la feuille avant (sous le contour)
for x = FX0 + 2, FX1 do if get(x, FY0 + 2) == "b" then set(x, FY0 + 2, "a") end end
for y = FY0 + 2, FY1 - 2 do if get(FX0 + 2, y) == "b" then set(FX0 + 2, y, "a") end end

-- ------------------------------------------------------------ coin corne
-- rabat (dos du papier) : triangle (47,4) (47,11) (54,11), ombre portee sous lui
local FL = FX1 - (FX1 - FY0 - CUT) -- = 47
for y = FY0, FY0 + (FX1 - FL) do
  for x = FL, FX1 do
    if x - y <= CUT then
      local edge = (x == FL) or (y == FY0 + (FX1 - FL))
      set(x, y, edge and "d" or "c")
    end
  end
end
for x = FL - 1, FX1 - 1 do if get(x, FY0 + (FX1 - FL) + 1) == "b" then set(x, FY0 + (FX1 - FL) + 1, "c") end end

-- ------------------------------------------------------------ contour de silhouette (2 px)
local sil = {}
for key in pairs(P) do sil[key] = true end
local function ring(mask, t, v)
  local W = FW
  local dist, front = {}, {}
  for key in pairs(mask) do
    local x, y = key % W, key // W
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local nx, ny = x + d[1], y + d[2]
      if nx < 0 or ny < 0 or nx >= FW or ny >= FH or not mask[ny * W + nx] then
        dist[key] = 1; front[#front + 1] = key; break
      end
    end
  end
  for s = 2, t do
    local nf = {}
    for _, key in ipairs(front) do
      local x, y = key % W, key // W
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local nk = (y + d[2]) * W + x + d[1]
        if mask[nk] and not dist[nk] then dist[nk] = s; nf[#nf + 1] = nk end
      end
    end
    front = nf
  end
  for key in pairs(dist) do P[key] = v end
end
ring(sil, 2, "O")

-- ------------------------------------------------------------ gommette etoile doree
local SX, SY, R1, R2 = 47, 51, 8.4, 3.7
local star = {}
local pts = {}
for i = 0, 9 do
  local ang = -math.pi / 2 + i * math.pi / 5
  local r = (i % 2 == 0) and R1 or R2
  pts[#pts + 1] = { SX + 0.5 + math.cos(ang) * r, SY + 0.5 + math.sin(ang) * r }
end
local function inPoly(cx, cy)
  local inside, n = false, #pts
  for i = 1, n do
    local a, b = pts[i], pts[i % n + 1]
    if (a[2] > cy) ~= (b[2] > cy) and cx < a[1] + (cy - a[2]) / (b[2] - a[2]) * (b[1] - a[1]) then inside = not inside end
  end
  return inside
end
for y = 0, FH - 1 do for x = 0, FW - 1 do
  if inPoly(x + 0.5, y + 0.5) then star[y * FW + x] = true end
end end
for key in pairs(star) do
  local x, y = key % FW, key // FW
  -- eclairage : haut-gauche clair, bas-droit sombre
  local dx, dy = x + 0.5 - (SX + 0.5), y + 0.5 - (SY + 0.5)
  local v = "m"
  if dx + dy < -3.5 then v = "n" elseif dx + dy > 3 then v = "l" end
  P[key] = v
end
-- contour 1 px autour de l'etoile
for key in pairs(star) do
  local x, y = key % FW, key // FW
  for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
    local nx, ny = x + d[1], y + d[2]
    local nk = ny * FW + nx
    if not star[nk] then P[nk] = "O" end
  end
end
set(45, 47, "p")

-- ------------------------------------------------------------ etincelles dorees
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
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local nk = (y + d[2]) * FW + x + d[1]
      if not m[nk] then P[nk] = "O" end
    end
  end
  for key, v in pairs(m) do P[key] = v end
end
sparkle(10, 5, 3)
sparkle(62, 27, 3)
sparkle(6, 50, 3)

-- ------------------------------------------------------------ sortie
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_dst_math.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "DST de math de chatChoux : icone du Sac (objet legendaire), genere par dst_math.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..p redefinis ici (papier, encres, or), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_dst_math", ms = 100, layers = { { name = "main", cv = cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_dst_math.pxs")

end)
