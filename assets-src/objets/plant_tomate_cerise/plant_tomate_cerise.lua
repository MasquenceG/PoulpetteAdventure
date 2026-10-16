-- Plant de tomate cerise : icone du Sac, objet legendaire unique d'Audun-le-
-- Tiche (pris au rayon jardinerie du Carrefour) -> item_plant_tomate_cerise.png.
--
--   .\ase.ps1 lua assets-src\objets\plant_tomate_cerise\plant_tomate_cerise.lua --out assets-src\objets\plant_tomate_cerise
--   (ECRASE item_plant_tomate_cerise.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (aucune fiche modele). Un jeune plant dans un pot en
-- terre cuite : tige tuteuree par un bambou, feuilles dentelees vertes, et
-- une grappe de tomates cerises rouges (#d94a3a, la teinte du placeholder)
-- avec leur collerette verte et un reflet, plus une petite tomate encore
-- verte. Legendaire : trois etincelles dorees, le meme langage que la
-- Terrine et le DST de math. Lumiere en haut a gauche.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_plant_tomate_cerise.png", 1, 68, 68, 26, 26)) : a densite 2,625,
-- 1 pixel natif = 1 pixel de l'ecran. Coordonnees en pixels natifs
-- (px.tracer k = 1). Palette LOCALE (palette partagee pleine, METIER.md).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "a", "#7a3a22" }, -- terre cuite : ombre profonde
  { "b", "#a8552f" }, -- terre cuite : ombre
  { "c", "#c8703f" }, -- terre cuite : base
  { "d", "#e3955f" }, -- terre cuite : lumiere
  { "e", "#3a2418" }, -- terreau
  { "f", "#2d5a22" }, -- feuille : ombre profonde (nervures, liseré)
  { "g", "#3f7a2e" }, -- feuille : ombre
  { "h", "#5aa040" }, -- feuille : base
  { "i", "#8fcc5c" }, -- feuille : lumiere
  { "j", "#8a1f1f" }, -- tomate : ombre profonde
  { "k", "#b8302a" }, -- tomate : ombre
  { "l", "#d94a3a" }, -- tomate : base (teinte du placeholder)
  { "m", "#f27d64" }, -- tomate : lumiere
  { "n", "#c9a466" }, -- tuteur en bambou
  { "p", "#9a7a44" }, -- bambou : ombre, noeuds
  { "q", "#b6d36a" }, -- tomate verte
  { "t", "#c68a1c" }, -- or : ombre
  { "u", "#f1c232" }, -- or : base
  { "v", "#fde88c" }, -- or : lumiere
  { "w", "#fffbe8" }, -- etincelle : coeur
}

-- ------------------------------------------------------------ tuteur en bambou (derriere)
T:stroke({ 22.6, 46, 22.0, 26, 22.6, 5.0 }, 5.2, "n", { line = "p", t = 1 })
for _, y in ipairs({ 14, 27 }) do T:stroke({ 20.4, y, 24.6, y - 0.4 }, 1.0, "p", {}) end

-- ------------------------------------------------------------ pot en terre cuite
local pot = T:fill({ poly = { 21.5,48, 46.5,48, 44,64, 24,64 }, sharp = true }, "c", { line = "a", t = 1 })
T:fill({ poly = { 21,48, 27.5,48, 28,64, 23,64 }, sharp = true }, "d", { clip = pot, on = on("c") })
T:fill({ poly = { 39,48, 47,48, 45,64, 39.6,64 }, sharp = true }, "b", { clip = pot, on = on("c") })
local rim = T:fill({ poly = { 19,43.5, 49,43.5, 49,49, 19,49 }, sharp = true }, "c", { line = "a", t = 1 })
T:fill({ poly = { 19,43, 49,43, 49,45.5, 19,45.5 }, sharp = true }, "d", { clip = rim, on = on("c") })
T:fill({ poly = { 41,43, 50,43, 50,50, 41,50 }, sharp = true }, "b", { clip = rim, on = on("cd") })
T:fill({ ell = { 34, 44.2, 13.4, 1.6 } }, "e", { clip = rim })                      -- terreau

-- ------------------------------------------------------------ tige et feuilles
T:stroke({ 34, 44.6, 32.8, 34, 35, 22, 33, 11 }, { 4.6, 3.2 }, "g", { line = "f", t = 1 })
T:stroke({ 23.4, 27.6, 33.4, 28.6 }, 1.0, "p", {})                                  -- lien au tuteur
local function leaf(x, y, ang, L, Wd)
  local r = math.rad(ang)
  local cx, cy = x + math.cos(r) * L * 0.5, y + math.sin(r) * L * 0.5
  local nx, ny = -math.sin(r), math.cos(r)
  -- feuille dentelee : trois lobes de chaque cote le long de la nervure
  local m = {}
  for i = 0, 3 do
    local u = (i / 3) * 0.9 + 0.1
    local lx, ly = x + math.cos(r) * L * u, y + math.sin(r) * L * u
    local rr = Wd * (1 - 0.3 * u)
    for key in pairs(T:mask({ ell = { lx, ly, rr + 0.6, rr } })) do m[key] = true end
  end
  T:paint(m, "h", { line = "f", t = 1 })
  T:fill({ ell = { cx - nx * Wd * 0.5 - math.cos(r) * 1, cy - ny * Wd * 0.5 - math.sin(r) * 1, L * 0.36, Wd * 0.4, ang } }, "i", { clip = m, on = on("h") })
  T:fill({ ell = { cx + nx * Wd * 0.55, cy + ny * Wd * 0.55, L * 0.42, Wd * 0.42, ang } }, "g", { clip = m, on = on("h") })
  T:stroke({ x + math.cos(r) * 1.5, y + math.sin(r) * 1.5, x + math.cos(r) * L * 0.9, y + math.sin(r) * L * 0.9 }, 0.9, "f", { clip = m })
end
leaf(33.0, 37.6, 196, 14, 5.4)
leaf(34.0, 31.0, 340, 12, 5.0)
leaf(34.4, 24.0, 204, 13, 5.0)
leaf(34.4, 17.6, 330, 11, 4.6)
leaf(33.2, 12.6, 250, 7, 4.2)

-- ------------------------------------------------------------ tomates cerises
local function tomato(x, y, r, green)
  local base = green and "q" or "l"
  local m = T:fill({ ell = { x, y, r, r * 0.94 } }, base, { line = green and "g" or "j", t = 1 })
  if not green then
    T:fill({ ell = { x + r * 0.4, y + r * 0.45, r * 0.8, r * 0.6 } }, "k", { clip = m, on = on("l") })
    T:fill({ ell = { x - r * 0.3, y - r * 0.3, r * 0.5, r * 0.4 } }, "m", { clip = m, on = on("l") })
    local hx, hy = math.floor(x - r * 0.5 + 0.5), math.floor(y - r * 0.45 + 0.5)
    T:fill({ poly = { hx, hy, hx + 2, hy, hx + 2, hy + 2, hx, hy + 2 }, sharp = true }, "W", { clip = m })
  end
  -- collerette verte
  T:fill({ x - 2.6, y - r + 0.4, x, y - r - 1.4, x + 2.6, y - r + 0.4, x, y - r + 2.0 }, "h", { line = "f", t = 1 })
end
-- pedoncules
T:stroke({ 35, 27, 41, 26.4, 46.8, 27.6 }, 1.4, "g", { line = "f", t = 1 })
T:stroke({ 46.8, 27.6, 52.6, 33.4 }, 1.2, "g", {})
T:stroke({ 32.6, 36, 26, 38, 22.4, 40.4 }, 1.3, "g", { line = "f", t = 1 })
tomato(46.6, 33.0, 5.6)
tomato(54.6, 40.4, 5.2)
tomato(44.8, 43.6, 5.2)
tomato(53.0, 26.4, 3.8, true)
tomato(19.6, 45.6, 5.0)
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

-- ------------------------------------------------------------ etincelles dorees (comme la Terrine)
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
sparkle(10, 12, 3)
sparkle(58, 12, 3)
sparkle(9, 52, 3)

-- ------------------------------------------------------------ sortie
for key, v in pairs(P) do
  if #v ~= 1 then error("valeur interne non convertie : " .. v .. " en " .. (key % FW) .. "," .. (key // FW), 0) end
end
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_plant_tomate_cerise.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Plant de tomate cerise : icone du Sac (objet legendaire), genere par plant_tomate_cerise.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..w redefinis ici (terre cuite, feuilles, tomates, bambou, or), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_plant_tomate_cerise", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_plant_tomate_cerise.pxs")

end)
