-- Glace a l'orange : icone du Sac (recompense du Glacier de « Gelats
-- Sóller », soigne +2 PV) -> item_glace_orange.png.
--
--   .\ase.ps1 lua assets-src\objets\glace_orange\glace_orange.lua --out assets-src\objets\glace_orange
--   (ECRASE item_glace_orange.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale, memes cornet et glace que le stand (prop_stand_glace)
-- et le Glacier : un cornet gaufre penche, deux boules de sorbet a l'orange
-- (#f2a23a, la teinte du placeholder, comptee par les tests), une rondelle
-- d'orange de Soller et sa feuille plantees dessus.
-- Lumiere en haut a gauche.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_glace_orange.png", 1, 68, 68, 26, 26)). Coordonnees en pixels
-- natifs (px.tracer k = 1).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "a", "#a85414" }, -- sorbet : ombre profonde
  { "b", "#d07a20" }, -- sorbet : ombre
  { "c", "#f2a23a" }, -- sorbet : base (teinte du placeholder)
  { "d", "#f8c470" }, -- sorbet : lumiere
  { "e", "#fde4b0" }, -- reflet
  { "f", "#6e4018" }, -- gaufre : ombre profonde
  { "g", "#a8682a" }, -- gaufre : quadrillage
  { "h", "#c98a3e" }, -- gaufre : base
  { "i", "#e8b86a" }, -- gaufre : lumiere
  { "j", "#e8742a" }, -- ecorce d'orange
  { "k", "#f58a2a" }, -- pulpe
  { "l", "#fff4d8" }, -- ziste blanc
  { "m", "#2f5a24" }, -- feuille : ombre
  { "n", "#4f8a36" }, -- feuille : base
  { "p", "#7cb24e" }, -- feuille : lumiere
}

-- ------------------------------------------------------------ cornet (penche, pointe en bas)
local cone = T:fill({ poly = { 17, 34, 45, 32, 26, 65 }, sharp = true }, "h", { line = "f", t = 1 })
for i = -6, 10 do
  T:stroke({ 14 + i * 4, 30, 30 + i * 4, 66 }, 1.0, "g", { clip = cone, on = on("h") })
end
for i = -4, 12 do
  T:stroke({ 10 + i * 4, 66, 48 + i * 4 - 20, 26 }, 1.0, "g", { clip = cone, on = on("hi") })
end
T:fill({ poly = { 17, 34, 25, 33.6, 24.6, 60, 21, 50 }, sharp = true }, "i", { clip = cone, on = on("h") })
-- bord roule du cornet
T:stroke({ 17.4, 34.2, 31, 33.2, 43.6, 32.4 }, 4.0, "h", { line = "f", t = 1 })
T:stroke({ 16.6, 33.4, 28, 32.6 }, 1.0, "i", {})

-- ------------------------------------------------------------ deux boules
local function scoop(cx, cy, rx, ry)
  local m = T:fill({ ell = { cx, cy, rx, ry } }, "c", { line = "a", t = 1 })
  T:fill({ ell = { cx + rx * 0.3, cy + ry * 0.35, rx * 0.85, ry * 0.7 } }, "b", { clip = m, on = on("c") })
  T:fill({ ell = { cx + rx * 0.05, cy + ry * 0.05, rx * 0.8, ry * 0.75 } }, "c", { clip = m, on = on("b") })
  T:fill({ ell = { cx - rx * 0.32, cy - ry * 0.32, rx * 0.45, ry * 0.38, -25 } }, "d", { clip = m, on = on("c") })
  T:fill({ ell = { cx - rx * 0.42, cy - ry * 0.44, rx * 0.16, ry * 0.12, -25 } }, "e", { clip = m, on = on("cd") })
  return m
end
-- boule du bas : bord festonne qui deborde du cornet
local s1 = scoop(31, 30, 17, 9.5)
for i = 0, 5 do
  local x = 18 + i * 5
  T:fill({ ell = { x, 36.4 + ((i % 2 == 0) and 0.6 or 0), 3.0, 2.4 } }, "b", { line = "a", t = 1 })
end
T:fill({ ell = { 30, 31, 14, 5 } }, "c", { clip = s1, on = on("b") })
local s2 = scoop(34, 18.5, 13.5, 11)

-- ------------------------------------------------------------ rondelle d'orange et feuille
local leaf = T:fill({ 46, 9, 51, 3.4, 58, 2.4, 63, 6, 58, 10.4, 50, 11.6 }, "n", { line = "m", t = 1 })
T:fill({ 44, 0, 66, 0, 66, 5.6, 46, 8.6 }, "p", { clip = leaf, on = on("n") })
T:stroke({ 48, 9.4, 55, 7.0, 61, 5.8 }, 0.9, "m", { clip = leaf })
local sl = T:fill({ ell = { 44, 12, 8.6, 8.2 } }, "j", { line = "a", t = 1 })
T:fill({ ell = { 44, 12, 6.8, 6.4 } }, "l", { clip = sl })
local pulp = T:fill({ ell = { 44, 12, 5.8, 5.4 } }, "k", { clip = sl })
for i = 0, 5 do
  local a = i * math.pi / 3
  T:stroke({ 44, 12, 44 + math.cos(a) * 5.8, 12 + math.sin(a) * 5.4 }, 0.8, "l", { clip = pulp })
end
T:fill({ ell = { 44, 12, 0.9, 0.9 } }, "l", {})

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

-- ------------------------------------------------------------ sortie
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_glace_orange.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Glace a l'orange : icone du Sac, genere par glace_orange.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..p redefinis ici (sorbet, gaufre, orange, feuille), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_glace_orange", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_glace_orange.pxs")

end)
