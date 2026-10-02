-- Cle de la boite aux lettres (Audun-le-Tiche) : icone du Sac, objet de
-- quete unique (PAS legendaire : pas d'etincelles dorees)
-- -> item_cle_boite_aux_lettres.png.
--
--   .\ase.ps1 lua assets-src\objets\cle_boite_aux_lettres\cle_boite_aux_lettres.lua --out assets-src\objets\cle_boite_aux_lettres
--   (ECRASE item_cle_boite_aux_lettres.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (aucune fiche modele), meme construction et memes
-- teintes de laiton que la cle de l'AirBnb (assets-src/objets/cle_airbnb/) :
-- en diagonale, anneau brise d'acier, lumiere en haut a gauche, contour 2 px.
-- Ce qui la distingue des deux autres cles : c'est une PETITE cle de boite
-- aux lettres (tete ronde, lame courte a trois dents) et son porte-cle est
-- un jeton rond en email bleu marque d'une enveloppe blanche (contre le
-- carton rose de l'Appartement miteux et la goutte vert-de-gris de
-- l'AirBnb) : on lit « courrier » au premier coup d'oeil.
--
-- Cadre NATIF 68x68, AFFICHE 26x26 px CSS dans le Sac (Sprites.ts :
-- S("item_cle_boite_aux_lettres.png", 1, 68, 68, 26, 26)) : a densite 2,625,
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
  { "f", "#1b3a73" }, -- jeton en email bleu : ombre profonde
  { "g", "#2a56a0" }, -- jeton : ombre
  { "h", "#3d78c8" }, -- jeton : base
  { "i", "#7fb0ec" }, -- jeton : lumiere
  { "k", "#f7f4ea" }, -- enveloppe blanche
  { "m", "#c6c2b4" }, -- enveloppe : rabat, ombre
}

-- repere de la cle : origine au centre de la tete, axe s le long de la
-- diagonale (vers le bas a droite), t en travers (t < 0 = cote haut-droit ;
-- t > 0 = cote bas-gauche, celui des dents)
local R2 = math.sqrt(0.5)
local OX, OY = 27, 22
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
local RCX, RCY = OX - 12.6, OY + 2.6
local RR = 6.4   -- anneau
local TX, TY = RCX + 0.6, RCY + RR - 0.2       -- trou de la pastille (sur l'anneau)

-- ------------------------------------------------------------ porte-cle (derriere la cle)
local TC = { x = TX + 1.6, y = TY + 10.2 }
local TRX, TRY = 10.8, 10.8
local tag = T:fill({ ell = { TC.x, TC.y, TRX, TRY } }, "h", {})
for key in pairs(tag) do
  local x, y = key % FW + 0.5, key // FW + 0.5
  -- volume d'une pastille bombee : lumiere en haut a gauche
  local dx, dy = (x - TC.x) / TRX, (y - TC.y) / TRY
  local I = -0.7 * dx - 0.7 * dy
  if I > 0.6 then P[key] = "i" elseif I < -0.5 then P[key] = "g" end
end
-- bord du jeton en email : liseré sombre de 1 px
for key in pairs(tag) do
  local x, y = key % FW, key // FW
  for _, d in ipairs(N4) do
    if not tag[(y + d[2]) * FW + x + d[1]] then P[key] = "f"; break end
  end
end
-- enveloppe blanche au centre du jeton
local gx, gy = math.floor(TC.x + 0.5), math.floor(TC.y + 1.5)
for y = gy - 4, gy + 4 do for x = gx - 6, gx + 6 do
  local edge = (y == gy - 4 or y == gy + 4 or x == gx - 6 or x == gx + 6)
  P[y * FW + x] = edge and "m" or "k"
end end
-- rabat en V
for i = 0, 5 do
  P[(gy - 3 + i) * FW + gx - 5 + i] = "m"
  P[(gy - 3 + i) * FW + gx + 5 - i] = "m"
end
P[(gy + 2) * FW + gx] = "m"
-- trou de l'anneau
T:fill({ ell = { TX, TY, 1.7, 1.7 } }, "f", { on = on("hig") })

-- ------------------------------------------------------------ cle : tete plate + lame
-- tete : ovale plat, plus large que la lame (s de -14 a 6, t de -12,5 a 12,5)
local HCS, HRS, HRT = -4.6, 10.6, 10.6
local headPts = {}
for i = 0, 47 do
  local a = 2 * math.pi * i / 48
  local c, sn = math.cos(a), math.sin(a)
  local function sp(v) return v end   -- tete ronde
  local s, t = HCS + sp(c) * HRS, sp(sn) * HRT
  headPts[#headPts + 1] = s; headPts[#headPts + 1] = t
end
local head = T:fill(polyST(headPts), "c", {})
local blade = T:fill(polyST({ 4,-5.0, 34,-5.0, 39.4,-1.0, 39.4,1.8, 36.6,5.0,
  34.6,5.0, 32.6,8.6, 30.4,5.0, 28.4,5.0, 26.4,8.0, 24.2,5.0, 22.4,5.0, 20.4,8.4, 18.2,5.0, 4,5.0 }), "c", {})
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
    if s > 36.6 then v = (t < 0) and "c" or "b" end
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
px.writePxs(app.params.out .. "/item_cle_boite_aux_lettres.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Cle de la boite aux lettres : icone du Sac (objet de quete), genere par cle_boite_aux_lettres.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 68x68, affiche 26x26 px CSS (Sprites.ts drawWidth/drawHeight) = 68 pixels reels a densite 2,625.",
    "Palette locale : a..q redefinis ici (laiton, anneau d'acier, jeton bleu, enveloppe), le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "item_cle_boite_aux_lettres", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})
print("[ok] ecrit " .. app.params.host_out .. "\\item_cle_boite_aux_lettres.pxs")

end)
