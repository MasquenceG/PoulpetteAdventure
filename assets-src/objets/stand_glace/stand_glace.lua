-- Stand de glace « Gelats Sóller » (Port de Soller, exterieur) :
-- prop_stand_glace.png, 64x64, 1 pixel = 1 unite monde.
--
--   .\ase.ps1 lua assets-src\objets\stand_glace\stand_glace.lua --out assets-src\objets\stand_glace
--   (ECRASE prop_stand_glace.pxs : ne plus le relancer apres retouche manuelle)
--
-- Pose par le moteur sur la carte peinte (Game.ts::drawGlaceStand) : bas du
-- cadre = bas des deux cases Tile.IceStand (19,22)-(20,22) (y 736), centre
-- x 640 ; le cadre couvre x 608-671, y 672-735 (la rangee 21 au-dessus).
--
-- Le moteur dessine le stand AVANT les PNJ : le Glacier (64x96, centre
-- (640, 688), pieds en y 700 = rangee 28 du cadre) passe par-dessus. D'ou la
-- composition : le comptoir (vitrine des parfums, devanture rayee orange et
-- blanc, plaque « GELATS SÓLLER ») commence sous ses pieds (rangee 31) ;
-- au-dessus, rien au milieu (x 20-45 : c'est lui), seulement ce qui est
-- DERRIERE lui : l'ardoise des parfums a gauche, un grand cornet d'enseigne
-- a droite, plante sur le coin du comptoir. Orange et blanc : les oranges
-- de Soller. Aucune teinte du Touriste ni de Bebe-Poulpette (tests).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local W, H = 64, 64
local cv = px.canvas(W, H)
local function S(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then cv:set(x, y, c) end end
local function R(x0, y0, x1, y1, c) for y = y0, y1 do for x = x0, x1 do S(x, y, c) end end end

-- ------------------------------------------------------------ lettres 3x5
local GLYPH = {
  G = { ".##", "#..", "#.#", "#.#", ".##" }, E = { "###", "#..", "##.", "#..", "###" },
  L = { "#..", "#..", "#..", "#..", "###" }, A = { ".#.", "#.#", "###", "#.#", "#.#" },
  T = { "###", ".#.", ".#.", ".#.", ".#." }, S = { ".##", "#..", ".#.", "..#", "##." },
  O = { ".#.", "#.#", "#.#", "#.#", ".#." }, R = { "##.", "#.#", "##.", "#.#", "#.#" },
}
local function width(str, k) return (#str * 4 - 1) * k end
local function write(x0, y0, str, k, c)
  local gx = x0
  for i = 1, #str do
    local ch = str:sub(i, i)
    local acc = (ch == "o")                         -- "o" = Ó
    local g = GLYPH[acc and "O" or ch]
    for j = 1, 5 do for c2 = 1, 3 do
      if g[j]:sub(c2, c2) == "#" then R(gx + (c2 - 1) * k, y0 + (j - 1) * k, gx + c2 * k - 1, y0 + j * k - 1, c) end
    end end
    if acc then S(gx + 2 * k, y0 - 2, c); S(gx + k, y0 - 1, c) end   -- accent aigu
    gx = gx + 4 * k
  end
end

-- ------------------------------------------------------------ derriere le Glacier
-- ardoise des parfums (a gauche) : pieds, cadre de bois, pastilles colorees
do
  local x0, x1, y0, y1 = 2, 17, 6, 19
  for y = y1 + 1, 33 do S(x0 + 2, y, "4"); S(x1 - 2, y, "4"); S(x0 + 3, y, "3"); S(x1 - 1, y, "3") end
  R(x0, y0, x1, y1, "3")
  for y = y0, y1 do S(x0, y, "2") end
  for x = x0, x1 do S(x, y0, "2") end
  R(x0 + 2, y0 + 2, x1 - 2, y1 - 2, "k")
  local flav = { "a", "f", "v", "l", "c" }
  for i, fl in ipairs({ "a", "f", "v" }) do
    local y = y0 + 3 + (i - 1) * 3
    S(x0 + 3, y, fl); S(x0 + 4, y, fl)
    for x = x0 + 6, x1 - 3 - ((i == 2) and 2 or 0) do if (x + i) % 5 ~= 0 then S(x, y, "h") end end
  end
  S(x1 - 4, y1 - 3, "a"); S(x1 - 3, y1 - 3, "a")
end
-- grand cornet d'enseigne (a droite), plante sur le coin du comptoir
do
  local cx = 55
  -- cornet (pointe en bas, sur le comptoir)
  for y = 13, 33 do
    local hw = math.max(0, math.floor((33 - y) * 6.5 / 20 + 0.5))
    for x = cx - hw, cx + hw do
      local c = "y"
      if ((x - cx) + (y - 13)) % 4 == 0 or ((cx - x) + (y - 13)) % 4 == 0 then c = "z" end
      if x == cx - hw and c == "y" then c = "Y" end
      S(x, y, c)
    end
  end
  -- boule orange, coulure
  for y = 1, 15 do for x = cx - 8, cx + 8 do
    local d = ((x + 0.5 - cx - 0.5) / 7.5) ^ 2 + ((y + 0.5 - 8.5) / 6.8) ^ 2
    if d <= 1 then
      local c = "a"
      if d > 0.55 and (x > cx + 1 or y > 11) then c = "A" end
      if (x - cx) ^ 2 + (y - 5) ^ 2 < 7 and x < cx then c = "J" end
      S(x, y, c)
    end
  end end
  S(cx - 4, 15, "a"); S(cx - 4, 16, "a"); S(cx - 4, 17, "A"); S(cx + 3, 15, "A"); S(cx + 3, 16, "A")
  S(cx - 3, 4, "W"); S(cx - 2, 4, "W"); S(cx - 3, 5, "W")
end

-- ------------------------------------------------------------ comptoir
local X0, X1 = 1, 62
-- plateau : rebord de bois creme, vitrine des parfums sous verre
-- (plateau a partir de la rangee 34 : les pieds du Glacier, rangee 28, se
-- posent sur le pave derriere le comptoir, pas sur son rebord)
R(X0, 34, X1, 40, "2")
for x = X0, X1 do S(x, 34, "1"); S(x, 35, "1"); S(x, 40, "3") end
for y = 34, 40 do S(X0, y, "1"); S(X1, y, "3") end
R(4, 36, 59, 39, "G")
local TUBS = { { 5, "a", "A" }, { 16, "f", "F" }, { 27, "v", "V" }, { 38, "l", "L" }, { 49, "c", "C" } }
for _, t in ipairs(TUBS) do
  local x0 = t[1]
  R(x0, 36, x0 + 9, 39, "s")
  R(x0 + 1, 37, x0 + 8, 39, t[2])
  for x = x0 + 1, x0 + 8 do S(x, 39, t[3]) end
  for x = x0 + 2, x0 + 6 do S(x, 36, t[2]) end                   -- dome de glace qui depasse
  S(x0 + 2, 37, "W"); S(x0 + 3, 37, "W")
  S(x0 + 9, 37, "S"); S(x0 + 9, 38, "S"); S(x0 + 9, 39, "S")
end
-- reflets sur le verre
for k = 0, 2 do S(10 + k, 38 - k, "g"); S(40 + k, 38 - k, "g") end
-- devanture : rayures orange et blanc (4 px), ombre a droite
for y = 41, 62 do for x = X0, X1 do
  local orange = ((x - X0) // 4) % 2 == 0
  local c = orange and "R" or "w"
  if x >= X1 - 2 then c = orange and "5" or "T" elseif x == X0 then c = orange and "r" or "w" end
  if y == 41 then c = "3" end
  S(x, y, c)
end end
-- plinthe
for x = X0, X1 do S(x, 63, "4") end
for x = X0 + 2, X1 - 2, 6 do S(x, 63, "3") end
-- plaque « GELATS SÓLLER »
do
  local px0, px1, py0, py1 = 8, 55, 42, 62
  R(px0, py0, px1, py1, "5")
  R(px0 + 1, py0 + 1, px1 - 1, py1 - 1, "1")
  write((px0 + px1 + 1) // 2 - width("GELATS", 2) // 2, py0 + 2, "GELATS", 2, "n")
  write((px0 + px1 + 1) // 2 - width("SoLLER", 1) // 2, py0 + 15, "SoLLER", 1, "N")
end

-- ------------------------------------------------------------ contour 1 px
-- autour de tout ce qui est peint, a l'exterieur, sauf sous le bas du cadre
local out = {}
for y = 0, H - 1 do for x = 0, W - 1 do
  if not cv:get(x, y) then
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      if cv:get(x + d[1], y + d[2]) then out[#out + 1] = { x, y }; break end
    end
  end
end end
for _, p in ipairs(out) do S(p[1], p[2], "o") end

-- controles : le milieu au-dessus du comptoir reste vide (le Glacier), bas
-- du comptoir sur la derniere rangee
-- ombre de contact sous les pieds du Glacier (pieds en rangee 28), sans contour
for y = 27, 31 do for x = 20, 44 do
  local d = ((x + 0.5 - 32.5) / 12) ^ 2 + ((y + 0.5 - 29.5) / 2.6) ^ 2
  if d <= 1 then S(x, y, "q") end
end end
for y = 0, 25 do for x = 21, 44 do
  if cv:get(x, y) then error(string.format("stand : pixel en (%d,%d), place du Glacier", x, y), 0) end
end end
if not cv:get(32, 63) then error("stand : le comptoir ne touche pas le bas du cadre", 0) end

px.writePxs(app.params.out .. "/prop_stand_glace.pxs", {
  w = W, h = H, scale = 6,
  comment = {
    "Stand de glace Gelats Soller : genere par stand_glace.lua -- ne pas relancer apres retouche manuelle.",
    "64x64, 1 pixel = 1 unite ; bas du cadre sur le bas des cases (19,22)-(20,22), pose par le moteur.",
  },
  palette = table.concat({
    "palette",
    ". transparent",
    "o #2e2426    # contour (celui des meubles des cartes)",
    "1 #fbf3dc    # bois creme : lumiere",
    "2 #eedcb0    # bois creme : base",
    "3 #cdb486    # bois creme : ombre",
    "4 #8a7048    # bois : ombre profonde (plinthe, pieds)",
    "R #e8742a    # orange de Soller",
    "r #f59a4c    # orange : lumiere",
    "5 #b04e18    # orange : ombre, cadre de la plaque",
    "w #fbfaf5    # blanc",
    "T #d8d2c2    # blanc : ombre",
    "n #2c4c7a    # lettres bleu mediterranee",
    "N #3e6494    # lettres : petite ligne",
    "G #a8d2dc    # vitrine (verre)",
    "g #e6f4f6    # reflet du verre",
    "s #a9b0b8    # bacs inox",
    "S #6e757e    # inox : ombre",
    "W #ffffff    # reflets",
    "a #f7b25a    # glace a l'orange",
    "A #e07e2a    # orange : ombre",
    "J #fcd892    # orange : lumiere",
    "f #f4a0b4    # fraise",
    "F #d8708a    # fraise : ombre",
    "v #b6d68a    # pistache",
    "V #84a85a    # pistache : ombre",
    "l #f6e27a    # citron",
    "L #d9c04a    # citron : ombre",
    "c #8a5a3a    # chocolat",
    "C #5e3a24    # chocolat : ombre",
    "k #33383a    # ardoise",
    "h #d8dad4    # craie",
    "y #c98a3e    # cornet gaufre",
    "Y #e8b86a    # cornet : lumiere",
    "z #8a5220    # cornet : quadrillage",
    "q #cbbd9e    # ombre de contact du Glacier (joint de la promenade)",
    "",
  }, "\n"),
  frames = { { name = "prop_stand_glace", ms = 100, layers = { { name = "main", cv = cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\prop_stand_glace.pxs")
end)
