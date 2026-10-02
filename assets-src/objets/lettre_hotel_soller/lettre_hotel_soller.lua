-- Lettre de l'hotel de Port de Soller : icone du Sac, objet de quete unique
-- (PAS legendaire : pas d'etincelles) -> item_lettre_hotel_soller.png.
--
--   .\ase.ps1 lua assets-src\objets\lettre_hotel_soller\lettre_hotel_soller.lua --out assets-src\objets\lettre_hotel_soller
--   (ECRASE item_lettre_hotel_soller.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (aucune fiche modele). La « demande de satisfaction » de
-- l'Hotel 5 etoiles trouvee dans la boite aux lettres d'Audun-le-Tiche
-- (GAME_DESIGN.md, section 3) : une enveloppe creme (#f2ead2, la teinte du
-- placeholder) vue de dos, un peu penchee, rabat en V ferme par un cachet de
-- cire rouge marque d'une etoile doree, et la frise de cinq etoiles dorees du
-- papier a en-tete de l'hotel le long du bas. Lumiere en haut a gauche : bord
-- haut et cote gauche eclaires, rabat qui ombre le bas.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_lettre_hotel_soller.png", 1, 68, 68, 26, 26)) : a densite 2,625,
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
  { "a", "#fcf8ec" }, -- papier : lumiere
  { "b", "#f2ead2" }, -- papier : base (teinte du placeholder)
  { "c", "#d9ccaa" }, -- papier : ombre
  { "d", "#ab9b74" }, -- papier : ombre profonde, plis
  { "r", "#c8343a" }, -- cire rouge
  { "s", "#e8676a" }, -- cire : lumiere
  { "t", "#8a1f28" }, -- cire : ombre
  { "u", "#d9a521" }, -- or : base
  { "v", "#ffd75e" }, -- or : lumiere
  { "w", "#9a6f12" }, -- or : ombre
}

-- repere de l'enveloppe : centre (CX, CY), penchee de ANG degres
local CX, CY, ANG = 34, 35, -9
local ca, sa = math.cos(math.rad(ANG)), math.sin(math.rad(ANG))
local function R(u, v) return CX + u * ca - v * sa, CY + u * sa + v * ca end
local function poly(list)
  local out = {}
  for i = 1, #list, 2 do local x, y = R(list[i], list[i + 1]); out[#out + 1] = x; out[#out + 1] = y end
  return { poly = out, sharp = true }
end
local HW, HH = 28, 19         -- demi-largeur, demi-hauteur

-- ------------------------------------------------------------ papier
local env = T:fill(poly({ -HW, -HH, HW, -HH, HW, HH, -HW, HH }), "b", {})
-- lumiere : bande haute et cote gauche ; ombre : bas
T:fill(poly({ -HW, -HH, HW, -HH, HW, -HH + 3, -HW, -HH + 3 }), "a", { clip = env })
T:fill(poly({ -HW, -HH, -HW + 3, -HH, -HW + 3, HH, -HW, HH }), "a", { clip = env })
T:fill(poly({ -HW, HH - 4, HW, HH - 4, HW, HH, -HW, HH }), "c", { clip = env, on = on("ab") })
T:fill(poly({ HW - 3, -HH, HW, -HH, HW, HH, HW - 3, HH }), "c", { clip = env, on = on("ab") })
-- plis du dos : deux triangles lateraux qui remontent vers le centre
local lx0, ly0 = R(-HW + 1, HH - 1)
local mx, my = R(0, 3)
local rx1, ry1 = R(HW - 1, HH - 1)
T:stroke({ lx0, ly0, mx, my }, 1.2, "c", { clip = env })
T:stroke({ rx1, ry1, mx, my }, 1.2, "c", { clip = env })

-- ------------------------------------------------------------ rabat en V
local flap = T:fill(poly({ -HW, -HH, HW, -HH, 0, 5 }), "b", {})
T:fill(poly({ -HW, -HH, HW, -HH, HW, -HH + 2.5, -HW, -HH + 2.5 }), "a", { clip = flap })
-- ombre portee du rabat sur le papier, sous son bord droit
local f1x, f1y = R(0, 5)
local f2x, f2y = R(HW, -HH)
T:stroke({ f1x + 1, f1y + 1.5, f2x - 1, f2y + 2.5 }, 2.2, "c", { clip = env, on = on("ab") })
-- bord du rabat (trait sombre de 1 px)
local e1x, e1y = R(-HW, -HH)
T:stroke({ e1x, e1y, f1x, f1y, f2x, f2y }, 1.0, "d", {})

-- ------------------------------------------------------------ frise de cinq etoiles dorees en bas
local function star(x, y, r, col)
  local pts = {}
  for i = 0, 9 do
    local a = math.rad(-90 + i * 36)
    local rr = (i % 2 == 0) and r or r * 0.45
    pts[#pts + 1] = x + math.cos(a) * rr; pts[#pts + 1] = y + math.sin(a) * rr
  end
  return T:fill({ poly = pts, sharp = true }, col, {})
end
for i = -2, 2 do
  local x, y = R(i * 8.6, HH - 7.4)
  local m = star(x, y, 3.4, "u")
  T:fill({ ell = { x - 0.8, y - 0.6, 1.0, 1.0 } }, "v", { clip = m })
end

-- ------------------------------------------------------------ cachet de cire
local sx, sy = R(0, 3.6)
local seal = T:fill({ sx - 7.0, sy - 1, sx - 5.4, sy - 5.6, sx - 1, sy - 7.2, sx + 4.6, sy - 6.0, sx + 7.2, sy - 1.6,
  sx + 6.2, sy + 4.4, sx + 2.4, sy + 7.0, sx - 3.6, sy + 6.6, sx - 6.6, sy + 3.4 }, "r", {})
T:fill({ ell = { sx - 2.4, sy - 2.6, 3.0, 2.2, -20 } }, "s", { clip = seal, on = on("r") })
T:fill({ sx - 2, sy + 5.6, sx + 4.4, sy + 3.6, sx + 6.8, sy - 1.2, sx + 8, sy + 8, sx - 2, sy + 8 }, "t", { clip = seal, on = on("rs") })
-- etoile doree empreinte dans la cire
local ins = star(sx, sy, 3.6, "u")
T:fill({ poly = { sx - 1, sy - 2, sx, sy - 2, sx, sy, sx - 1, sy }, sharp = true }, "v", { clip = ins })
-- contour de la cire, 1 px, plus sombre
for key in pairs(seal) do
  local x, y = key % FW, key // FW
  for _, d in ipairs(N4) do
    local nk = (y + d[2]) * FW + x + d[1]
    if not seal[nk] then P[key] = "t"; break end
  end
end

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
for key, v in pairs(P) do
  if #v ~= 1 then error("valeur interne non convertie : " .. v .. " en " .. (key % FW) .. "," .. (key // FW), 0) end
end
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_lettre_hotel_soller.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Lettre de l'hotel de Port de Soller : icone du Sac (objet de quete), genere par lettre_hotel_soller.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..w redefinis ici (papier, cire, or), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_lettre_hotel_soller", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_lettre_hotel_soller.pxs")

end)
