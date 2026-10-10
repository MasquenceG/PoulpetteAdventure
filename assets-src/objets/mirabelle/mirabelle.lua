-- Mirabelle : icone du Sac (lachee par les Guepes de mirabelle d'Audun-le-
-- Tiche, rendue a la Boulangere) -> item_mirabelle.png.
--
--   .\ase.ps1 lua assets-src\objets\mirabelle\mirabelle.lua --out assets-src\objets\mirabelle
--   (ECRASE item_mirabelle.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale. Deux mirabelles de Lorraine sur leur rameau : petites
-- prunes rondes jaune d'or (#e8b92b, la teinte du placeholder, comptee par
-- les tests), constellees de taches rosees cote soleil, pruine claire, une
-- queue brune et une feuille ovale (lobe rond : une feuille pointue et
-- dentelee se lit comme autre chose, METIER.md). Lumiere en haut a gauche.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_mirabelle.png", 1, 68, 68, 26, 26)) : a densite 2,625, 1 pixel
-- natif = 1 pixel de l'ecran. Coordonnees en pixels natifs (px.tracer k = 1).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "a", "#9a6a12" }, -- mirabelle : ombre profonde
  { "b", "#c8941c" }, -- mirabelle : ombre
  { "c", "#e8b92b" }, -- mirabelle : base (teinte du placeholder)
  { "d", "#f6d866" }, -- mirabelle : lumiere
  { "e", "#fff2bc" }, -- reflet, pruine
  { "f", "#e0883a" }, -- taches rosees
  { "g", "#c8642e" }, -- taches : coeur
  { "h", "#3e2414" }, -- queue : ombre
  { "i", "#6e4628" }, -- queue
  { "j", "#2f5a24" }, -- feuille : ombre
  { "k", "#4f8a36" }, -- feuille : base
  { "l", "#7cb24e" }, -- feuille : lumiere
}

-- ------------------------------------------------------------ rameau et feuille
T:stroke({ 22, 9, 30, 12, 38, 9, 46, 7 }, { 3.2, 2.4 }, "i", { line = "h", t = 1 })
local leaf = T:fill({ 40, 8, 47, 3.5, 56, 3.2, 62, 7.5, 57, 13, 48, 14.5 }, "k", { line = "j", t = 1 })
T:fill({ 38, 0, 66, 0, 66, 7.4, 40, 9.4 }, "l", { clip = leaf, on = on("k") })
T:stroke({ 42, 9.6, 50, 8.4, 60, 7.4 }, 1.0, "j", { clip = leaf })
-- queues des deux fruits
T:stroke({ 29, 12, 26, 18, 24, 24 }, 2.0, "i", { line = "h", t = 1 })
T:stroke({ 31, 12, 36, 20, 40, 30 }, 2.0, "i", { line = "h", t = 1 })

-- ------------------------------------------------------------ fruits (arriere, puis avant)
local function plum(cx, cy, r, back)
  local m = T:fill({ ell = { cx, cy, r, r * 0.96 } }, "c", { line = "a", t = 2 })
  -- ombre propre (bas droite), lumiere (haut gauche), reflet
  T:fill({ ell = { cx + r * 0.34, cy + r * 0.36, r * 0.86, r * 0.78 } }, "b", { clip = m, on = on("c"), })
  T:fill({ ell = { cx + r * 0.10, cy + r * 0.10, r * 0.74, r * 0.70 } }, "c", { clip = m, on = on("b") })
  T:fill({ ell = { cx - r * 0.30, cy - r * 0.30, r * 0.52, r * 0.46, -30 } }, "d", { clip = m, on = on("c") })
  T:fill({ ell = { cx - r * 0.40, cy - r * 0.42, r * 0.20, r * 0.14, -30 } }, "e", { clip = m, on = on("cd") })
  -- sillon (suture) de la prune, en arc
  T:stroke({ cx - r * 0.05, cy - r * 0.86, cx + r * 0.32, cy - r * 0.2, cx + r * 0.22, cy + r * 0.6 }, 1.0, "b", { clip = m, on = on("cd") })
  -- taches rosees cote soleil (deterministes)
  for i = 1, back and 4 or 7 do
    local a = px.hash(i, cx, 71) * 2 * math.pi
    local d = px.hash(i, cy, 73) * r * 0.62
    local x, y = math.floor(cx - r * 0.12 + math.cos(a) * d), math.floor(cy - r * 0.08 + math.sin(a) * d)
    local key = y * FW + x
    if m[key] and (P[key] == "c" or P[key] == "d") then
      P[key] = "f"
      if i % 2 == 0 and m[key + 1] and P[key + 1] ~= "e" then P[key + 1] = "f" end
      if i % 3 == 0 then P[key] = "g" end
    end
  end
  return m
end
plum(42, 40, 15.2, true)
plum(24, 45, 17.0, false)
-- petit bout de queue visible sur le fruit avant
T:fill({ ell = { 24.6, 28.8, 1.6, 1.2 } }, "h", {})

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
px.writePxs(app.params.out .. "/item_mirabelle.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Mirabelle : icone du Sac, genere par mirabelle.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..l redefinis ici (fruit, taches, queue, feuille), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_mirabelle", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_mirabelle.pxs")

end)
