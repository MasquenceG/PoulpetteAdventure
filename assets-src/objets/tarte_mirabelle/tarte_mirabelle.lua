-- Tarte aux mirabelles : icone du Sac (recompense de la Boulangere de « O
-- PÉTRIN D'AUDUN », soigne +3 PV) -> item_tarte_mirabelle.png.
--
--   .\ase.ps1 lua assets-src\objets\tarte_mirabelle\tarte_mirabelle.lua --out assets-src\objets\tarte_mirabelle
--   (ECRASE item_tarte_mirabelle.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale. Une tarte lorraine vue de trois-quarts dessus : pate
-- brisee doree a bord cannele (#d9a441, la teinte du placeholder, comptee par
-- les tests), garnie de demi-mirabelles en couronnes serrees, nappage
-- brillant. Lumiere en haut a gauche.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_tarte_mirabelle.png", 1, 68, 68, 26, 26)). Coordonnees en pixels
-- natifs (px.tracer k = 1).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 68, 68
local T = px.tracer(FW, FH, 1)
local P = T.cv.p
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local N4 = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }

local LOCAL = {
  { "a", "#7a4e1c" }, -- pate : ombre profonde
  { "b", "#a8742a" }, -- pate : ombre
  { "c", "#d9a441" }, -- pate : base (teinte du placeholder)
  { "d", "#eec674" }, -- pate : lumiere
  { "e", "#c88a1c" }, -- mirabelle : ombre
  { "f", "#eab22e" }, -- mirabelle : base
  { "g", "#f8d860" }, -- mirabelle : lumiere
  { "h", "#fff3b8" }, -- nappage : reflet
  { "i", "#d97a2a" }, -- mirabelle : coeur rose-orange
  { "j", "#f2e2b4" }, -- creme (coupe de la part)
}

local CX, CY = 34, 32
local RX, RY = 30, 21

-- ------------------------------------------------------------ pate : flanc puis dessus
local side = T:fill({ ell = { CX, CY + 5, RX, RY } }, "b", { line = "a", t = 1 })
T:fill({ ell = { CX - 10, CY + 12, 16, 6 } }, "c", { clip = side, on = on("b") })
-- cannelures du flanc
for i = 0, 20 do
  local a = math.pi * (0.05 + 0.9 * i / 20)
  local x = math.floor(CX - math.cos(a) * (RX - 1))
  for y = CY + 6, CY + 30 do
    local key = y * FW + x
    if side[key] and (P[key] == "b" or P[key] == "c") then P[key] = "a" end
  end
end
local top = T:fill({ ell = { CX, CY, RX, RY } }, "c", { line = "a", t = 1 })
T:fill({ ell = { CX - 8, CY - 9, 17, 6, -8 } }, "d", { clip = top, on = on("c") })
-- garniture (a l'interieur du rebord)
local fill = T:fill({ ell = { CX, CY + 0.6, RX - 5, RY - 4.2 } }, "e", { line = "b", t = 1 })

-- ------------------------------------------------------------ demi-mirabelles en couronnes
local function half(x, y, s)
  local m = T:fill({ ell = { x, y, 3.0 * s, 2.2 * s } }, "f", { clip = fill, line = "b", t = 1 })
  T:fill({ ell = { x - 0.7 * s, y - 0.5 * s, 1.5 * s, 0.9 * s } }, "g", { clip = m, on = on("f") })
  T:fill({ ell = { x + 0.7 * s, y + 0.5 * s, 0.8 * s, 0.6 * s } }, "i", { clip = m, on = on("f") })
  local hk = math.floor(y - 0.9 * s) * FW + math.floor(x - 1.2 * s)
  if m[hk] then P[hk] = "h" end
end
for _, ring in ipairs({ { 0.80, 13, 0 }, { 0.47, 8, 0.5 } }) do
  local rr, n, off = ring[1], ring[2], ring[3]
  for i = 0, n - 1 do
    local a = 2 * math.pi * (i + off) / n
    half(CX + math.cos(a) * (RX - 5) * rr, CY + 0.6 + math.sin(a) * (RY - 4.2) * rr, 1.55)
  end
end
half(CX, CY + 0.6, 1.55)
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
px.writePxs(app.params.out .. "/item_tarte_mirabelle.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Tarte aux mirabelles : icone du Sac, genere par tarte_mirabelle.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..j redefinis ici (pate, mirabelles, nappage), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_tarte_mirabelle", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_tarte_mirabelle.pxs")

end)
