-- Cle de l'AirBnb humide (DLR) : icone du Sac, objet de quete unique (PAS
-- legendaire : pas d'etincelles dorees) -> item_cle_airbnb.png.
--
--   .\ase.ps1 lua assets-src\objets\cle_airbnb\cle_airbnb.lua --out assets-src\objets\cle_airbnb
--   (ECRASE item_cle_airbnb.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\ase.ps1 build assets-src\objets\cle_airbnb\item_cle_airbnb.pxs --out assets-src\objets\cle_airbnb\build
--
-- Creation originale (aucune fiche modele). Une cle moderne en laiton (tete
-- plate arrondie percee d'un trou, lame a gorge et a dents), aux teintes de
-- prop_pique_nique_cle (la cle posee sur la table de DLR : le joueur
-- reconnait l'objet qu'il prend), en diagonale comme la cle de l'Appartement
-- miteux. Ce qui l'en distingue : la forme moderne (contre la vieille cle a
-- anneau rond et panneton) et le porte-cle « humide », un ovale de plastique
-- vert-de-gris orne d'une goutte d'eau, accroche par un anneau brise d'acier
-- (contre le carton rose et la ficelle). Lumiere en haut a gauche.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_cle_airbnb.png", 1, 68, 68, 26, 26)) : a densite 2,625,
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
  { "a", "#5c4214" }, -- laiton : ombre profonde (traits internes) -- teintes de prop_pique_nique_cle
  { "b", "#8f6c22" }, -- laiton : ombre
  { "c", "#c49a34" }, -- laiton : base
  { "d", "#e4c565" }, -- laiton : lumiere
  { "e", "#fff1bd" }, -- laiton : reflet
  { "n", "#8a8f98" }, -- anneau d'acier (prop_pique_nique_cle)
  { "p", "#c3c8cf" }, -- anneau : lumiere
  { "q", "#5d626b" }, -- anneau : ombre
  { "f", "#2d4f4c" }, -- porte-cle vert-de-gris : ombre profonde
  { "g", "#3f6e6a" }, -- porte-cle : ombre (teintes de prop_pique_nique_cle)
  { "h", "#5f9a92" }, -- porte-cle : base
  { "i", "#8cc4b8" }, -- porte-cle : lumiere
  { "j", "#4f8fbf" }, -- goutte : bleu (prop_pique_nique_cle)
  { "k", "#86bde0" }, -- goutte : clair
  { "m", "#cde8f2" }, -- goutte : reflet
}

-- repere de la cle : origine au centre de la tete, axe s le long de la
-- diagonale (vers le bas a droite), t en travers (t < 0 = cote haut-droit ;
-- t > 0 = cote bas-gauche, celui des dents)
local R2 = math.sqrt(0.5)
local OX, OY = 23, 20.5
local function st(s, t) return OX + (s - t) * R2, OY + (s + t) * R2 end
local function local_(x, y) local dx, dy = x - OX, y - OY; return (dx + dy) * R2, (dy - dx) * R2 end
local function polyST(list)
  local out = {}
  for i = 1, #list, 2 do local x, y = st(list[i], list[i + 1]); out[#out + 1] = x; out[#out + 1] = y end
  return { poly = out, sharp = true }
end

-- trou de la tete de cle, anneau brise qui y passe, pastille qui pend dessous
local HS, HT = -7.2, -0.4                       -- trou, en coordonnees (s, t)
local HX, HY = st(HS, HT)
local RCX, RCY = OX - 13.2, OY + 2.2
local RR = 6.4   -- anneau
local TX, TY = RCX + 0.6, RCY + RR - 0.2       -- trou de la pastille (sur l'anneau)

-- ------------------------------------------------------------ porte-cle (derriere la cle)
local TC = { x = TX + 1.6, y = TY + 10.2 }
local TRX, TRY = 9.4, 11.4
local tag = T:fill({ ell = { TC.x, TC.y, TRX, TRY, -14 } }, "h", {})
for key in pairs(tag) do
  local x, y = key % FW + 0.5, key // FW + 0.5
  -- volume d'une pastille bombee : lumiere en haut a gauche
  local dx, dy = (x - TC.x) / TRX, (y - TC.y) / TRY
  local I = -0.7 * dx - 0.7 * dy
  if I > 0.6 then P[key] = "i" elseif I < -0.5 then P[key] = "g" end
end
-- goutte d'eau au centre de la pastille
local gx, gy = TC.x + 0.4, TC.y + 1.6
local drop = T:fill({ gx,gy - 7.4, "c", gx + 3.8,gy - 1.2, gx + 3.6,gy + 2.2, gx,gy + 4.4, gx - 3.6,gy + 2.2, gx - 3.8,gy - 1.2 }, "j", {})
T:fill({ gx,gy - 5.0, "c", gx + 2.4,gy - 0.8, gx + 2.2,gy + 1.8, gx,gy + 3.0, gx - 1.8,gy + 1.4, gx - 2.0,gy - 0.8 }, "k", { clip = drop })
T:fill({ poly = { gx - 2,gy - 1, gx,gy - 1, gx,gy + 1, gx - 2,gy + 1 }, sharp = true }, "m", { clip = drop })
-- trou de l'anneau
T:fill({ ell = { TX, TY, 1.7, 1.7 } }, "f", { on = on("hig") })

-- ------------------------------------------------------------ cle : tete plate + lame
-- tete : ovale plat, plus large que la lame (s de -14 a 6, t de -12,5 a 12,5)
local HCS, HRS, HRT = -4.6, 10.4, 13.6
local headPts = {}
for i = 0, 47 do
  local a = 2 * math.pi * i / 48
  local c, sn = math.cos(a), math.sin(a)
  local function sp(v) return (v < 0 and -1 or 1) * math.abs(v) ^ 0.72 end   -- superellipse : ovale un peu carre
  local s, t = HCS + sp(c) * HRS, sp(sn) * HRT
  headPts[#headPts + 1] = s; headPts[#headPts + 1] = t
end
local head = T:fill(polyST(headPts), "c", {})
local blade = T:fill(polyST({ 4,-5.4, 46,-5.4, 51.6,-1.4, 51.6,1.8, 48.4,5.4,
  45.6,5.4, 43.8,8.6, 41.6,5.4, 39.4,5.4, 37.2,9.0, 34.8,5.4, 32.8,5.4, 30.8,7.8, 28.6,5.4, 25.6,5.4, 23.4,8.8, 21.2,5.4, 4,5.4 }), "c", {})
local shoulder = T:fill(polyST({ 5.4,-7.2, 9.8,-7.2, 9.8,7.2, 5.4,7.2 }), "c", {})
-- trou de la tete (on y voit le fond)
local hole = T:mask({ ell = { HX, HY, 3.2, 3.2 } })

local metal = {}
for _, m in ipairs({ head, blade, shoulder }) do for k in pairs(m) do metal[k] = true end end
for key in pairs(metal) do
  local x, y = key % FW + 0.5, key // FW + 0.5
  local s, t = local_(x, y)
  local v
  if head[key] and s < 5 then
    -- tete : plaque plate legerement bombee, bord haut eclaire, bord bas a l'ombre
    -- (la lumiere du haut-gauche arrive du cote des s negatifs)
    local u, w = (s - HCS) / HRS, t / HRT
    local r = math.sqrt(u * u + w * w)
    v = "c"
    if r > 0.74 then
      if u < -0.25 then v = "d" elseif u > 0.3 then v = "b" end
    end
    if ((u + 0.42) / 0.2) ^ 2 + ((w + 0.28) / 0.34) ^ 2 < 1 then v = "e" end
  elseif shoulder[key] and s < 9.8 then
    if t < -3.8 then v = "d" elseif t > 3.8 then v = "b" else v = "c" end
  else
    -- lame : plate, bande claire en haut, gorge sombre au milieu, dents a l'ombre
    if t < -3.2 then v = "d" elseif t < -1.8 then v = "e" elseif t < 0.4 then v = "c" elseif t < 1.8 then v = "a" elseif t < 5.2 then v = "c" else v = "b" end
    if s > 48.4 then v = (t < 0) and "c" or "b" end
  end
  P[key] = v
end
for key in pairs(hole) do P[key] = nil end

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
-- zone de la cle (metal et son contour) : l'anneau passe derriere, sauf dans le trou
local keyArea = {}
for k in pairs(metal) do if not hole[k] then keyArea[k] = true end end
for key in pairs(dist) do
  local x, y = key % FW, key // FW
  for _, d in ipairs(N4) do
    local nk = (y + d[2]) * FW + x + d[1]
    if metal[nk] and not hole[nk] then keyArea[key] = true end
  end
end

-- ------------------------------------------------------------ anneau brise
-- (acier, passe dans le trou de la tete et dans celui de la pastille), pose
-- apres la silhouette avec son propre contour de 1 px
do
  local cx, cy, rr = RCX, RCY, RR
  local ringM = {}
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local d = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
      if math.abs(d - rr) <= 1.1 then ringM[y * FW + x] = true end
    end
  end
  -- sur la tete, le fil passe devant d'un cote du trou et derriere de l'autre
  local holeAng = math.atan(HY - cy, HX - cx)
  for key in pairs(ringM) do
    local x, y = key % FW + 0.5, key // FW + 0.5
    if keyArea[key] then
      local da = math.atan(y - cy, x - cx) - holeAng
      da = (da + math.pi) % (2 * math.pi) - math.pi
      ringM[key] = nil   -- le fil passe derriere la tete : seul le tour exterieur se voit
    end
  end
  for key in pairs(ringM) do
    local x, y = key % FW + 0.5, key // FW + 0.5
    local ang = math.atan(y - cy, x - cx)
    -- lumiere en haut a gauche du fil
    P[key] = (ang < -math.pi / 4 and ang > -math.pi) and "p" or ((ang > math.pi / 4 and ang < math.pi) and "q" or "n")
  end
  for key in pairs(ringM) do
    local x, y = key % FW, key // FW
    for _, d in ipairs(N4) do
      local nx, ny = x + d[1], y + d[2]
      local nk = ny * FW + nx
      if nx >= 0 and ny >= 0 and nx < FW and ny < FH and not ringM[nk] and (P[nk] == nil or P[nk] == "h" or P[nk] == "i" or P[nk] == "g" or (keyArea[nk] and P[nk] ~= "O" and keyArea[key])) then P[nk] = (keyArea[nk] and P[nk] ~= nil) and "a" or "O" end
    end
  end
end

-- ------------------------------------------------------------ sortie
for key, v in pairs(P) do
  if #v ~= 1 then error("valeur interne non convertie : " .. v .. " en " .. (key % FW) .. "," .. (key // FW), 0) end
end
local pal = { "include ../../palette.pxs", "palette" }
for _, e in ipairs(LOCAL) do pal[#pal + 1] = e[1] .. " " .. e[2] end
px.writePxs(app.params.out .. "/item_cle_airbnb.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Cle de l'AirBnb humide : icone du Sac (objet de quete), genere par cle_airbnb.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..q redefinis ici (laiton, anneau d'acier, porte-cle vert-de-gris, goutte), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_cle_airbnb", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_cle_airbnb.pxs")

end)
