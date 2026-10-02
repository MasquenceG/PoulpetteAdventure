-- Paella de poulet : icone du Sac, objet legendaire unique de Port de Soller
-- (prise sur une table du Restaurant de paella) -> item_paella_poulet.png.
--
--   .\ase.ps1 lua assets-src\objets\paella_poulet\paella_poulet.lua --out assets-src\objets\paella_poulet
--   (ECRASE item_paella_poulet.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (aucune fiche modele). Une poele a paella vue de trois-
-- quarts dessus, acier sombre a deux anses, pleine de riz au safran
-- (#e8b830, la teinte du placeholder), garnie de morceaux de poulet dores,
-- de lanieres de poivron rouge, de petits pois et de deux quartiers de
-- citron sur le bord. Legendaire : trois etincelles dorees, comme la Terrine
-- et le DST de math. Lumiere en haut a gauche : bord avant de la poele
-- eclaire a gauche, interieur du bord arriere dans l'ombre.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_paella_poulet.png", 1, 68, 68, 26, 26)) : a densite 2,625,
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
  { "a", "#2c2d33" }, -- acier : ombre profonde
  { "b", "#46484f" }, -- acier : base
  { "c", "#6c6f78" }, -- acier : lumiere
  { "d", "#a6abb5" }, -- acier : reflet
  { "e", "#c8901c" }, -- riz : ombre
  { "f", "#e8b830" }, -- riz : base (teinte du placeholder)
  { "g", "#f8d96a" }, -- riz : lumiere, grains
  { "h", "#7a3a16" }, -- poulet : ombre profonde
  { "i", "#b0602a" }, -- poulet : ombre
  { "j", "#dc9050" }, -- poulet : base doree
  { "k", "#f4c48a" }, -- poulet : lumiere
  { "l", "#c62a24" }, -- poivron rouge
  { "m", "#ee6a50" }, -- poivron : lumiere
  { "n", "#3f8a2c" }, -- petits pois : ombre
  { "p", "#6cc048" }, -- petits pois
  { "q", "#f4e04a" }, -- citron
  { "r", "#fff8c8" }, -- citron : peau claire, pulpe
  { "s", "#9a8a14" }, -- citron : ombre, liseré
  { "x", "#7e1614" }, -- poivron : liseré
  { "y", "#f6f1e4" }, -- os du pilon
  { "t", "#c68a1c" }, -- or : ombre
  { "u", "#f1c232" }, -- or : base
  { "v", "#fde88c" }, -- or : lumiere
  { "w", "#fffbe8" }, -- etincelle : coeur
}

local CX, CY = 34, 34

-- ------------------------------------------------------------ anses (derriere la poele)
for _, side in ipairs({ -1, 1 }) do
  local hx = CX + side * 29.5
  local ring = T:mask({ ell = { hx, CY - 1.0, 5.2, 3.8 } })
  for k in pairs(T:mask({ ell = { hx, CY - 1.0, 2.6, 1.6 } })) do ring[k] = nil end
  T:paint(ring, side < 0 and "c" or "b", { line = "a", t = 1 })
end

-- ------------------------------------------------------------ poele : tranche puis bord
local body = T:fill({ ell = { CX, CY + 2.6, 28.6, 20.6 } }, "b", { line = "a", t = 1 })
T:fill({ ell = { CX - 9, CY + 8, 14, 5 } }, "c", { clip = body, on = on("b") })
local rim = T:fill({ ell = { CX, CY, 28.6, 20.0 } }, "c", { line = "a", t = 1 })
T:fill({ ell = { CX - 10, CY - 9, 15, 4.6, -12 } }, "d", { clip = rim, on = on("c") })
-- interieur (riz), decale vers le bas : le bord arriere se voit plus epais
local rice = T:fill({ ell = { CX, CY + 1.2, 25.0, 16.8 } }, "f", { line = "e", t = 1 })
-- ombre du bord arriere sur le riz, lumiere vers l'avant gauche
T:fill({ ell = { CX + 2, CY - 12.4, 24, 6.4 } }, "e", { clip = rice, on = on("f") })
T:fill({ ell = { CX - 6, CY + 5, 13, 5.4 } }, "g", { clip = rice, on = on("f") })
-- grains : petites touches claires et sombres reparties (deterministe)
for i = 0, 70 do
  local x = CX - 24 + (px.hash(i, 3, 11) * 48)
  local y = CY - 12 + (px.hash(i, 7, 13) * 26)
  local xi, yi = math.floor(x), math.floor(y)
  local key = yi * FW + xi
  if rice[key] and (P[key] == "f" or P[key] == "g") then P[key] = (i % 3 == 0) and "e" or "g" end
end

-- ------------------------------------------------------------ garniture
local function chicken(x, y, ang)
  -- pilon dore : tete charnue + petit os
  local r = math.rad(ang)
  local bx, by = x + math.cos(r) * 8.6, y + math.sin(r) * 8.6
  T:stroke({ x + math.cos(r) * 3, y + math.sin(r) * 3, bx, by }, 3.0, "y", { line = "i", t = 1 })    -- os
  T:fill({ ell = { bx + math.cos(r) * 0.6 - math.sin(r) * 1.1, by + math.sin(r) * 0.6 + math.cos(r) * 1.1, 1.9, 1.9 } }, "y", { line = "i", t = 1 })
  T:fill({ ell = { bx + math.cos(r) * 0.6 + math.sin(r) * 1.1, by + math.sin(r) * 0.6 - math.cos(r) * 1.1, 1.9, 1.9 } }, "y", { line = "i", t = 1 })
  local m = T:fill({ x - math.cos(r) * 5.6, y - math.sin(r) * 5.6,
    x - math.sin(r) * 4.2, y + math.cos(r) * 4.2,
    x + math.cos(r) * 4.4, y + math.sin(r) * 4.4,
    x + math.sin(r) * 4.2, y - math.cos(r) * 4.2 }, "j", { line = "h", t = 1 })
  T:fill({ ell = { x - 1.4, y - 1.4, 2.8, 1.6, ang } }, "k", { clip = m, on = on("j") })
  T:fill({ ell = { x + 1.4, y + 1.8, 3.6, 1.8, ang } }, "i", { clip = m, on = on("j") })
  -- marques grillees
  T:stroke({ x - 2.4, y + 0.4, x - 0.6, y - 1.6 }, 0.9, "h", { clip = m })
  T:stroke({ x + 0.2, y + 1.8, x + 2.0, y - 0.2 }, 0.9, "h", { clip = m })
end
local function pepper(x, y, ang)
  local r = math.rad(ang)
  T:stroke({ x - math.cos(r) * 4.6, y - math.sin(r) * 4.6, x + math.cos(r) * 4.6, y + math.sin(r) * 4.6 }, 3.0, "l", { line = "x", t = 1 })
  T:stroke({ x - math.cos(r) * 3, y - math.sin(r) * 3 - 0.6, x + math.cos(r) * 2, y + math.sin(r) * 2 - 0.6 }, 0.8, "m", { on = on("l") })
end
local function pea(x, y)
  T:fill({ ell = { x, y, 1.6, 1.5 } }, "p", { line = "n", t = 1 })
end
pepper(CX - 13, CY - 5, 20)
pepper(CX + 5, CY + 9, -25)
pepper(CX + 16, CY - 7, 60)
chicken(CX - 9, CY + 5, -25)
chicken(CX + 9, CY + 1, 200)
chicken(CX - 2, CY - 9, 165)
for _, p in ipairs({ { -18, 3 }, { -1, 1 }, { 3, -2 }, { 17, 3 }, { 12, 9 }, { -14, -8 }, { 2, 9 }, { 20, -3 } }) do pea(CX + p[1], CY + p[2]) end
-- quartiers de citron sur le bord avant
local function lemon(x, y, flip)
  local m = T:fill({ x - 5 * flip, y - 1, x + 5 * flip, y - 1, x + 4 * flip, y + 2.6, x, y + 4.4, x - 4 * flip, y + 2.6 }, "q", { line = "s", t = 1 })
  T:stroke({ x - 4 * flip, y - 0.2, x + 4 * flip, y - 0.2 }, 1.0, "r", { clip = m })
  T:fill({ ell = { x - 1 * flip, y + 2, 1.6, 1.0 } }, "r", { clip = m, on = on("q") })
end
lemon(CX + 16, CY + 12, 1)
lemon(CX - 18, CY + 11, -1)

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
sparkle(7, 8, 3)
sparkle(60, 8, 3)
sparkle(58, 62, 3)

-- ------------------------------------------------------------ sortie
for key, v in pairs(P) do
  if #v ~= 1 then error("valeur interne non convertie : " .. v .. " en " .. (key % FW) .. "," .. (key // FW), 0) end
end
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_paella_poulet.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Paella de poulet : icone du Sac (objet legendaire), genere par paella_poulet.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..w redefinis ici (acier, riz, poulet, poivron, pois, citron, or), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_paella_poulet", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_paella_poulet.pxs")

end)
