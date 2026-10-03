-- @livrable
-- AirBnb humide (DLR) : la location de ChatChoux pendant son stage. Vrai
-- pixel art, 1 pixel = 1 unite.
--
--   .\assets-src\build.ps1 -Filtre airbnb_humide
--
-- 448x288 : 14x9 cases de 32. Tout est humide, drole et un peu pitoyable
-- (le cousin allemand de l'Appartement miteux, dans d'autres teintes :
-- verts-de-gris, bleus pales, bois gonfle). Papier peint bleu-vert qui
-- cloque, coulures brunes qui descendent du plafond, moisissure noire dans
-- les coins, fenetre embuee ou quelqu'un a dessine un smiley du doigt,
-- affiche de montagne gondolee, deshumidificateur plein (voyant rouge) qui n'y suffit pas, etagere aux
-- livres gondoles ou pousse un champignon, calendrier du stage. Parquet
-- gonfle (lames bombees, une lame soulevee), flaques sous les fuites. Lit
-- une place sans drap (Tile.BareBed) : la fuite tombe dessus, un seau est
-- pose sur le matelas. Bureau (Tile.PcDesk) VIDE et sa chaise : le PC avec
-- Minecraft est un sprite du moteur (prop_bureau_pc, assets-src/objets/
-- bureau_pc/), dessine tant qu'il n'est pas dans le Sac. Valise ouverte,
-- chaussons, champignons dans un coin. Aucun motif de chat (retires le
-- 03/10/2026 : ChatChoux n'est plus une chouette, l'utilisateur ne veut plus
-- de chats dans cette piece).
--
-- Grille recalculee comme AirbnbHumideInterior.ts, comparee a
-- grille_airbnb_humide.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts airbnbHumide > assets-src/cartes/airbnb_humide/grille_airbnb_humide.json"
-- a refaire si AirbnbHumideInterior.ts change), puis controle au pixel
-- (interieur.lua).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local I = dofile(DIR .. "/../interieur.lua")
local Tl = I.Tile
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ grille
local R = I.room(px, { id = "airbnbHumide", file = "airbnb_humide", TW = 14, TH = 9, dir = DIR })
local TW, TH, T, W, H = R.TW, R.TH, R.T, R.W, R.H
R:fillBorder(function() return Tl.DampWall end, Tl.DampFloor)
local doorX = TW // 2
R:set(doorX, TH - 1, Tl.Exit)
R:set(1, 2, Tl.BareBed); R:set(2, 2, Tl.BareBed)
R:set(TW - 3, 2, Tl.PcDesk)
R:checkGrid({
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  deskPickup = { (TW - 3 + 0.5) * T, 2.5 * T },
})

-- ------------------------------------------------------------------ palette
local OUT = C("1d2422")
local LINE = C("212927")
local P = {
  capLt = C("71857f"), cap = C("60736e"), miter = C("4a5a56"),
  -- papier peint bleu-vert passe
  wDeep = C("7c9390"), wDk = C("8fa6a2"), wBase = C("a3b8b3"), wLt = C("b6c9c3"), motif = C("97aca8"),
  lBase = C("93a9a4"), lDk = C("849a95"), lLt = C("a1b6b1"),
  rBase = C("9fb4af"), rDk = C("8ea39e"), rLt = C("adc1bb"),
  bBase = C("8b9e99"), bSeam = C("73857f"), bLt = C("9db0aa"),
  -- plinthe de bois gonfle
  plinthe = C("857a62"), plintheDk = C("655c48"), plintheLt = C("9a8f75"),
  -- taches : coulures, aureoles, moisissure
  stain = C("b3ae8e"), stainDk = C("99937a"), streak = C("8f8a70"),
  mold1 = C("2c3a30"), mold2 = C("435545"), mold3 = C("5e6f5c"),
  -- parquet gonfle, gris-vert
  fSeam = C("554e40"), fDk = C("6b6352"), fA = C("857b64"), fB = C("7e745e"), fC = C("8c826b"), fLt = C("9a9079"),
  wet = C("6e6755"), wetDk = C("625b4b"),
}
local WATER = { C("56808c"), C("7199a5"), C("8fb6bf"), C("c1dee2") }

-- ------------------------------------------------------------------ murs
R:paintWalls(function(g, x, y, d)
  if g == "top" then
    if y == 1 then return P.capLt elseif y == 2 then return P.cap end
    if y == 3 then return P.wDeep end
    if y == 4 then return P.wDk end
    if y == 27 then return P.wDk end
    if y >= 28 then return (y == 28) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe) end
    -- motif du papier peint : petits losanges en quinconce, rayures fines
    local u, v = x % 12, (y - 5) % 10
    local sh = ((y - 5) // 10) % 2 == 0 and 0 or 6
    local uu = (x + sh) % 12
    if (uu == 6 and (v == 3 or v == 5)) or ((uu == 5 or uu == 7) and v == 4) then return P.motif end
    if u == 0 then return P.wDk end
    return P.wBase
  elseif g == "bottom" then
    if d == 31 then return P.bLt elseif d == 30 then return P.wLt elseif d == 29 then return P.bSeam end
    return ((x % 64) == 0) and P.bSeam or P.bBase
  else
    local left = (g == "left")
    if d <= 2 then return left and P.cap or P.capLt end
    if d == 3 then return P.miter end
    if d == T - 1 then return P.plintheDk end
    if d == T - 2 or d == T - 3 then return P.plinthe end
    if (y % 12) == 0 then return left and P.lDk or P.rDk end
    return left and P.lBase or P.rBase
  end
end, OUT, P.miter)

-- taches sur le papier peint (sol R.sol, zones de mur seulement)
local PAPER = {}
for _, c in ipairs({ P.wBase, P.wLt, P.wDk, P.motif, P.lBase, P.lDk, P.rBase, P.rDk }) do PAPER[c] = true end
local function paint(x, y, c) local k = y * W + x; if R.sol[k] and PAPER[R.sol[k]] then R.sol[k] = c end end
--- aureole d'humidite : bord organique, cerne plus sombre
local function damp(cx, cy, rx, ry, seed)
  for y = math.floor(cy - ry - 3), math.ceil(cy + ry + 3) do
    for x = math.floor(cx - rx - 3), math.ceil(cx + rx + 3) do
      local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      local d = math.sqrt(dx * dx + dy * dy) + (vnoise(x, y, 5, seed) - 0.5) * 0.5
      if d < 0.8 then paint(x, y, P.stain) elseif d < 1 then paint(x, y, P.stainDk) end
    end
  end
end
--- coulure depuis le plafond (haut du mur du fond)
local function streak(x, len, seed)
  for y = 3, 3 + len do
    local xx = x + ((y + seed) % 9 == 0 and 1 or 0)
    paint(xx, y, (y > 3 + len - 2) and P.stainDk or P.streak)
    if y < 3 + len * 0.6 then paint(xx + 1, y, P.stain) end
  end
end
--- moisissure : amas de points sombres, plus denses vers (cx, cy)
local function mold(cx, cy, r, seed, dens)
  for y = math.floor(cy - r), math.ceil(cy + r) do
    for x = math.floor(cx - r), math.ceil(cx + r) do
      local dx, dy = (x + 0.5 - cx) / r, (y + 0.5 - cy) / r
      local d = math.sqrt(dx * dx + dy * dy)
      local h = hash(x, y, seed)
      local n = vnoise(x, y, 4, seed + 1)
      if d < 1 and n > 0.35 + d * 0.45 then
        paint(x, y, (d < 0.45 and h < 0.7) and P.mold1 or ((h < (dens or 0.6)) and P.mold2 or P.mold3))
      end
    end
  end
end
--- cloque du papier peint : bulle eclairee en haut a gauche
local function blister(cx, cy, rx, ry)
  for y = cy - ry, cy + ry do
    for x = cx - rx, cx + rx do
      local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      local d = dx * dx + dy * dy
      if d <= 1 then
        local c = P.wBase
        if d > 0.45 then c = (dx + dy < 0) and P.wLt or P.wDk end
        if d > 0.45 and dx > 0.3 and dy > 0.3 then c = P.wDeep end
        local k = y * W + x
        if R.sol[k] and PAPER[R.sol[k]] then R.sol[k] = c end
      end
    end
  end
end

-- coin haut gauche (au-dessus du lit) : moisissure, aureoles, coulures
mold(33, 6, 11, 4101); mold(40, 26, 7, 4102, 0.4)
damp(66, 9, 16, 6, 4103)
streak(58, 14, 1); streak(71, 18, 4); streak(80, 9, 2)
-- mur gauche : moisissure pres du lit
mold(24, 76, 9, 4104); mold(20, 110, 6, 4105, 0.4)
-- au-dessus de la fuite du milieu, et coin haut droit
damp(300, 7, 12, 4, 4106); streak(296, 16, 3); streak(304, 12, 5)
mold(414, 6, 12, 4107); mold(425, 40, 8, 4108); mold(424, 180, 7, 4109, 0.4)
damp(392, 12, 10, 7, 4110)
-- cloques
blister(120, 14, 4, 3); blister(128, 20, 3, 2); blister(186, 10, 5, 3); blister(372, 20, 4, 3); blister(262, 17, 3, 2)
-- moisissure le long de la plinthe
for _, m in ipairs({ { 170, 27 }, { 200, 27 }, { 350, 27 } }) do mold(m[1], m[2], 5, 4110 + m[1], 0.4) end

-- ------------------------------------------------------------------ sol
-- lames horizontales de 10, bombees (bord haut clair, creux sombre), joints
-- de bout decales ; plus sombres et mouillees autour des flaques
local PUDDLES = {
  { 300, 150, 24, 10, 4201 },    -- sous la fuite du milieu
  { 150, 178, 30, 12, 4202 },
  { 372, 206, 17, 7, 4203 },
  { 170, 50, 11, 4, 4204 },      -- debordement du deshumidificateur
}
local function wetness(x, y)
  local w = 0
  for _, p in ipairs(PUDDLES) do
    local dx, dy = (x - p[1]) / (p[3] + 14), (y - p[2]) / (p[4] + 9)
    w = math.max(w, 1 - math.sqrt(dx * dx + dy * dy))
  end
  return w
end
local PL = 10
R:paintFloor(function(x, y)
  local p = (y - R.FY0) // PL
  local r = (y - R.FY0) % PL
  local off = math.floor(hash(p, 1, 4301) * 80)
  local xx = x - R.FX0 + off
  local seg, start = 0, 0
  while true do
    local len = 50 + math.floor(hash(p, seg, 4302) * 70)
    if xx < start + len then break end
    start = start + len; seg = seg + 1
  end
  local u = xx - start
  local tone = hash(p, seg, 4303)
  local col = (tone < 0.34) and P.fA or ((tone < 0.67) and P.fB or P.fC)
  local wv = wetness(x, y) + (vnoise(x, y, 6, 4304) - 0.5) * 0.3
  if wv > 0.25 then col = (wv > 0.5) and P.wetDk or P.wet end
  if r == PL - 1 or u == 0 then return P.fSeam end
  if r == 0 then return (wv > 0.25) and P.fA or P.fLt end        -- bord bombe
  if r == PL - 2 then return P.fDk end                              -- creux
  if r >= 2 and r <= PL - 4 and hash((x + p * 31) // 8, y, 4305) < 0.05 then return P.fDk end
  return col
end)
-- une lame soulevee (gonflee) au milieu de la piece
do
  local y0, x0, x1 = R.FY0 + 11 * PL, 196, 236
  for x = x0, x1 do
    local t = (x - x0) / (x1 - x0)
    local lift = math.floor(math.sin(t * math.pi) * 3 + 0.5)
    for k = 1, lift do R:S(x, y0 - k, (k == lift) and P.fLt or P.fC) end
    R:S(x, y0 + PL - 1, (lift > 0) and P.fSeam or R.sol[(y0 + PL - 1) * W + x])
    if lift > 0 then R.shadow2[(y0 + PL) * W + x] = true end
  end
end

-- ------------------------------------------------------------------ flaques (a plat)
R.cur = "flat"
local function puddle(cx, cy, rx, ry, seed)
  for y = math.floor(cy - ry - 2), math.ceil(cy + ry + 2) do
    for x = math.floor(cx - rx - 2), math.ceil(cx + rx + 2) do
      local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      local d = math.sqrt(dx * dx + dy * dy) + (vnoise(x, y, 7, seed) - 0.5) * 0.35
      if d < 1 then
        local c = WATER[2]
        if d > 0.8 and (dy > 0.1 or dx > 0.5) then c = WATER[1] end
        if d < 0.55 and dy < -0.1 then c = WATER[3] end
        R:dput(x, y, c)
      end
    end
  end
  -- reflets
  R:dline(math.floor(cx - rx * 0.5), math.floor(cy - ry * 0.35), math.floor(cx - rx * 0.1), math.floor(cy - ry * 0.35), WATER[4])
  R:dput(math.floor(cx + rx * 0.3), math.floor(cy + ry * 0.15), WATER[4])
end
for _, p in ipairs(PUDDLES) do puddle(p[1], p[2], p[3], p[4], p[5]) end
-- la fuite du milieu : gouttes figees en chute, ronds dans l'eau
do
  local cx, cy = 300, 150
  for _, g in ipairs({ { 0, -34 }, { 0, -58 }, { 0, -84 } }) do
    R:stamp(cx - 1 + g[1], cy + g[2], { ".w.", "wWw", "wWw", ".w." }, { w = WATER[2], W = WATER[4] })
  end
  for x = cx - 7, cx + 7 do
    local dx = (x - cx) / 7
    local e = math.floor(3 * math.sqrt(math.max(0, 1 - dx * dx)) + 0.5)
    R:dput(x, cy - e, WATER[4]); R:dput(x, cy + e, WATER[3])
  end
  R:dput(cx - 1, cy - 3, WATER[4]); R:dput(cx + 2, cy - 5, WATER[4])   -- eclaboussure
end
-- valise ouverte : couvercle a plat derriere, vetements de ChatChoux
do
  local SK = { C("5d3346"), C("7e4a62"), C("a06684"), C("bf86a3") }
  -- couvercle
  R:drect(63, 128, 111, 149, LINE)
  R:drect(64, 129, 110, 148, SK[2]); R:drect(64, 129, 110, 129, SK[3]); R:drect(66, 131, 108, 146, SK[1])
  R:drect(68, 133, 106, 144, C("d9c9a8"))                         -- doublure
  R:drect(70, 135, 104, 135, C("c4b492")); R:drect(70, 142, 104, 142, C("c4b492"))
  -- fond de la valise
  R:drect(63, 150, 111, 175, LINE)
  R:drect(64, 151, 110, 174, SK[3]); R:drect(64, 151, 110, 151, SK[4]); R:drect(110, 152, 110, 174, SK[2]); R:drect(64, 174, 110, 174, SK[1])
  R:drect(67, 153, 107, 171, SK[1])
  -- vetements : pull raye, t-shirt, chaussettes
  local ST = { C("e6e1d2"), C("3f6a9a"), C("f0a8b8"), C("f4d06a") }
  for y = 154, 166 do for x = 69, 88 do R:dput(x, y, (((y - 154) // 2) % 2 == 0) and ST[1] or ST[2]) end end
  R:drect(69, 154, 88, 154, C("f6f3ea"))
  R:drect(90, 156, 105, 170, ST[3]); R:drect(90, 156, 105, 156, C("f8c8d2")); R:drect(96, 156, 99, 158, C("d88898"))
  R:drect(71, 167, 76, 170, ST[4]); R:drect(78, 167, 83, 170, ST[4]); R:dput(76, 170, C("c8a040")); R:dput(83, 170, C("c8a040"))
  R:drect(64, 150, 110, 150, SK[1])                               -- charniere
  R:shade(R.shadow2, 66, 176, 112, 177); R:shade(R.shadow, 112, 131, 113, 177)
end
-- chaussons simples (mules de feutre bleu), au pied du lit : bout ferme en
-- haut, semelle claire a l'arriere
do
  local rows = {
    ".oooo.",
    "oLLBBo",
    "oLBBDo",
    "oDDDDo",
    "oPPPPo",
    "oPPPSo",
    "oPPSSo",
    ".oooo.",
  }
  local map = { o = C("3e3a40"), L = C("8aa6c4"), B = C("6a86a8"), D = C("4e6a8a"), P = C("ece6dc"), S = C("cfc8bb") }
  R:stamp(105, 104, rows, map); R:stamp(113, 106, rows, map)
  R:shade(R.shadow, 106, 112, 110, 112); R:shade(R.shadow, 114, 114, 118, 114)
end
-- champignons dans le coin bas gauche, paillasson detrempe
do
  local map = { o = C("4a3a2a"), r = C("b8603a"), R = C("d88458"), w = C("efe2c8"), s = C("d8cdb4") }
  R:stamp(38, 238, { ".ooo.", "orRro", "ooooo", "..s..", "..s.." }, map)
  R:stamp(45, 243, { ".oo.", "oRro", "oooo", ".s..", ".s.." }, map)
  R:stamp(35, 247, { ".o.", "oRo", ".s." }, map)
  local x0, x1, y0, y1 = 220, 259, 240, 254
  for y = y0, y1 do
    for x = x0, x1 do
      local c = C("5c6a52")
      if y == y0 or y == y1 or x == x0 or x == x1 then c = C("3e4a38")
      elseif (x - x0) % 3 == 0 then c = C("4e5c46")
      elseif y == y0 + 1 then c = C("6e7c62") end
      R:dput(x, y, c)
    end
  end
end

-- ------------------------------------------------------------------ mur du fond
R.cur = "wall_decor"
-- affiche de montagne (sommets enneiges, soleil, collines), gondolee, un coin
-- qui se decolle ; legende en traits sous l'image
do
  local x0, y0, x1, y1 = 100, 6, 121, 25
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, C("f2d9a8")); R:drect(x1, y0 + 1, x1, y1, C("d8bc88"))
  R:drect(x0 + 1, y0 + 10, x1 - 1, y0 + 11, C("e8c890"))            -- ondulation
  R:stamp(x0 + 3, y0 + 2, {
    "llllllllllllllll",
    "lllllllllllyylll",
    "bbbbbbbbbbbyybbb",
    "bbbbbbsbbbbbbbbb",
    "bbbbbssMbbbbbbbb",
    "bbbbsmsMMbbbsbbb",
    "bbbmmmMMMbbsMMbb",
    "bbmmmmMMMMmmMMMb",
    "bmmmmmMMMMmmMMMM",
    "ggggggggmMMMMMMM",
    "gggggggggggGGGGG",
    "ggggGGGGGGGGGGGG",
    "GGGGGGGGGGGGGGGG",
  }, { l = C("c4dfe8"), b = C("9cc4d8"), y = C("f4d06a"), s = C("f6f6ee"),
       m = C("7e8a9a"), M = C("5e6878"), g = C("6a9a5a"), G = C("4e7a46") })
  R:drect(x0 + 5, y0 + 16, x0 + 16, y0 + 16, C("8a7a5a"))             -- legende
  R:drect(x0 + 7, y0 + 18, x0 + 14, y0 + 18, C("b09a70"))
  R:dput(x1, y1, nil); R:dput(x1 - 1, y1, C("c4a878")); R:dput(x1, y1 - 1, C("c4a878")); R:dput(x1 - 1, y1 - 1, C("f8ecd0"))
  R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 2)
end
-- fenetre embuee : un smiley dessine du doigt dans la buee
do
  local x0, x1, y0, y1 = 216, 263, 5, 24
  local FR = { C("b9b6a8"), C("d8d5c8"), C("ecebe2") }
  local FOG = { C("aebcc0"), C("bfcbcd"), C("cfd9da") }
  local CLEAR = C("6d8a98")
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 2, LINE)
  R:drect(x0, y0, x1, y1, FR[3]); R:drect(x1, y0 + 1, x1, y1, FR[1]); R:drect(x0 + 1, y1, x1, y1, FR[1])
  local mid = (x0 + x1) // 2
  for y = y0 + 2, y1 - 2 do
    for x = x0 + 2, x1 - 2 do
      if x ~= mid and x ~= mid + 1 then
        local c = (vnoise(x, y, 5, 4401) > 0.5) and FOG[2] or FOG[1]
        if y <= y0 + 4 then c = FOG[3] end
        R:dput(x, y, c)
      end
    end
  end
  R:drect(mid, y0 + 1, mid + 1, y1 - 1, FR[2])
  -- coulures de condensation
  for _, dx in ipairs({ 3, 9, 17, 29, 35, 41 }) do
    local len = 4 + (dx * 7) % 7
    for y = y1 - 2 - len, y1 - 2 do R:dput(x0 + dx, y, CLEAR) end
    R:dput(x0 + dx, y1 - 2 - len - 1, FOG[3])
  end
  -- smiley dessine dans la buee (vitre de droite)
  R:stamp(mid + 5, y0 + 4, {
    "..ccccc..",
    ".c.....c.",
    "c..c.c..c",
    "c.......c",
    "c.c...c.c",
    "c..ccc..c",
    ".c.....c.",
    "..ccccc..",
  }, { c = CLEAR })
  -- appui, moisissure sur l'appui
  R:drect(x0 - 3, y1 + 2, x1 + 3, y1 + 3, LINE)
  R:drect(x0 - 2, y1 + 2, x1 + 2, y1 + 2, FR[2])
  for _, mx in ipairs({ x0 - 1, x0 + 1, x1 - 2, x1 }) do R:dput(mx, y1 + 2, P.mold2) end
  R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 3)
  -- lumiere grise de la fenetre sur le parquet
  for y = R.FY0 + 2, R.FY0 + 26 do
    local s = (y - R.FY0) * 0.45
    for x = math.floor(x0 + 2 + s), math.floor(x1 - 2 + s) do
      if math.abs(x - (mid + s)) > 1 then R.sun[y * W + x] = true end
    end
  end
end
-- calendrier du stage, jours barres
do
  local x0, y0 = 326, 6
  R:drect(x0 - 1, y0 - 1, x0 + 19, y0 + 20, LINE)
  R:drect(x0, y0, x0 + 18, y0 + 19, C("f2f0e6")); R:drect(x0, y0, x0 + 18, y0 + 4, C("c8343a"))
  R:dput(x0 + 5, y0 - 1, C("8a8a8a")); R:dput(x0 + 13, y0 - 1, C("8a8a8a"))
  for j = 0, 3 do
    for i = 0, 4 do
      local cx, cy = x0 + 2 + i * 3, y0 + 7 + j * 3
      if j * 5 + i < 17 then R:dput(cx, cy, C("c8343a")); R:dput(cx + 1, cy + 1, C("c8343a")) else R:dput(cx, cy, C("9a9a92")) end
    end
  end
  R:drect(x0 + 18, y0 + 1, x0 + 18, y0 + 19, C("d4d1c4"))
  R:shade(R.wallShadow, x0 + 20, y0 + 1, x0 + 21, y0 + 21)
end
-- prise et multiprise au-dessus du bureau
do
  R:drect(370, 18, 377, 24, LINE); R:drect(371, 19, 376, 23, C("e6e2d4")); R:dput(373, 21, C("5a5550")); R:dput(375, 21, C("5a5550"))
  R:dline(374, 25, 374, 30, C("2a2a2a"))
end

-- ------------------------------------------------------------------ contre le mur (base 12 px dans la case)
R.cur = "contre_mur"
-- deshumidificateur plein : voyant rouge, bac bleu a ras bord
do
  local x0, x1, y0, y1 = 150, 167, 14, 44
  R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, LINE)
  R:drect(x0, y0, x1, y1, C("e4e2d8")); R:drect(x0, y0, x1, y0 + 1, C("f4f2ea")); R:drect(x1, y0 + 2, x1, y1, C("bdbab0"))
  R:drect(x0, y1 - 1, x1, y1, C("a9a69c"))
  for y = y0 + 3, y0 + 9, 2 do R:drect(x0 + 2, y, x1 - 2, y, C("b3b0a6")) end        -- grille
  R:drect(x0 + 2, y0 + 13, x1 - 2, y1 - 3, C("2f5f8a"))                            -- bac
  R:drect(x0 + 2, y0 + 13, x1 - 2, y0 + 13, C("7fb0d6"))
  R:drect(x0 + 3, y0 + 15, x0 + 3, y1 - 5, C("5a8ab4"))
  R:drect(x1 - 4, y0 + 11, x1 - 3, y0 + 11, C("f0402a")); R:dput(x1 - 4, y0 + 11, C("ffb0a0"))   -- voyant PLEIN
  R:castShadow(x0, y0 + 20, x1, y1, 2)
end
-- etagere : livres gondoles, bocal, champignon qui y pousse
do
  local WOOD = { C("5a4c36"), C("75644a"), C("8f7d5e"), C("a89574") }
  local x0, x1 = 282, 322
  R:drect(x0 - 1, 3, x1 + 1, 45, LINE)
  R:drect(x0, 4, x0 + 2, 44, WOOD[3]); R:drect(x1 - 2, 4, x1, 44, WOOD[2])
  R:drect(x0 + 3, 4, x1 - 3, 44, C("5d6e6a"))                                 -- fond (papier peint a l'ombre)
  for _, sy in ipairs({ 16, 30, 43 }) do
    R:drect(x0, sy, x1, sy + 1, WOOD[4]); R:drect(x0, sy + 1, x1, sy + 1, WOOD[1])
  end
  R:drect(x0, 4, x1, 5, WOOD[4])
  -- livres (gondoles : hauts de travers)
  local BK = { C("8a3a3a"), C("3a5a8a"), C("c9a040"), C("4a7a4a"), C("7a5a8a") }
  local bx = x0 + 4
  for k = 1, 6 do
    local w = 3 + (k % 2)
    local top = 7 + ((k * 3) % 3)
    local c = BK[(k - 1) % 5 + 1]
    R:drect(bx, top, bx + w - 1, 15, c); R:drect(bx, top, bx, 15, C("e8e0cc"))
    R:dput(bx + w - 1, top, nil)
    bx = bx + w + ((k == 3) and 2 or 0)
  end
  -- bocal et champignon (etagere du milieu)
  R:drect(x0 + 5, 21, x0 + 12, 29, C("b8d0d0")); R:drect(x0 + 5, 20, x0 + 12, 20, C("6a6a6a")); R:drect(x0 + 6, 24, x0 + 11, 29, C("c07a3a"))
  R:dput(x0 + 6, 22, C("eef8f8"))
  R:stamp(x0 + 22, 23, { ".ooooo.", "orRwRro", "ooooooo", "...s...", "...s...", "..sss.." },
    { o = C("4a3a2a"), r = C("b8603a"), R = C("d88458"), w = C("efe2c8"), s = C("d8cdb4") })
  R:stamp(x0 + 30, 26, { ".oo.", "oRro", "oooo", ".s..", ".s.." }, { o = C("4a3a2a"), r = C("b8603a"), R = C("d88458"), s = C("d8cdb4") })
  -- en bas : une boite et une plante tombante
  R:drect(x0 + 4, 34, x0 + 16, 42, C("b89a6a")); R:drect(x0 + 4, 34, x0 + 16, 34, C("d4b888")); R:drect(x0 + 16, 35, x0 + 16, 42, C("8a7048"))
  R:drect(x0 + 24, 36, x0 + 31, 42, C("b86a4a")); R:drect(x0 + 24, 36, x0 + 31, 36, C("d88a6a"))
  for _, l in ipairs({ { 25, 33 }, { 27, 32 }, { 30, 33 }, { 23, 35 }, { 32, 36 }, { 33, 38 } }) do R:dput(x0 + l[1], l[2], C("6a8a4a")) end
  R:castShadow(x0, 30, x1, 44, 2)
end

-- ------------------------------------------------------------------ lit une place, sans drap
R.cur = "bed"
do
  local X0, Y0 = 33, 52
  local cv = px.canvas(64, 46)                   -- x 33..96, y 52..97
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local function Pp(x, y, c) cv:set(x - X0, y - Y0, c) end
  local WD = { C("4e4636"), C("6a5e48"), C("857760"), C("9c8e74") }
  local MAT = { C("8c9c9e"), C("a6b4b4"), C("bfcbca"), C("d3dcda") }
  local TICK = C("98a8b0")
  -- matelas nu (toile a rayures bleu-gris)
  Rc(40, 60, 91, 80, MAT[3])
  for y = 60, 80 do if (y - 60) % 5 == 3 then Rc(41, y, 90, y, TICK) end end
  Rc(40, 60, 91, 60, MAT[4]); Rc(40, 60, 40, 80, MAT[4]); Rc(91, 61, 91, 80, MAT[2])
  -- aureole d'eau sous le seau
  for y = 63, 79 do
    for x = 62, 88 do
      local dx, dy = (x + 0.5 - 75) / 13, (y + 0.5 - 72) / 8
      local d = math.sqrt(dx * dx + dy * dy) + (px.vnoise(x, y, 3, 4501) - 0.5) * 0.4
      if d < 0.85 then Pp(x, y, MAT[1]) elseif d < 1 then Pp(x, y, C("9aa37f")) end
    end
  end
  -- chant du matelas
  Rc(40, 81, 91, 86, MAT[2]); Rc(40, 81, 91, 81, MAT[3]); Rc(40, 86, 91, 86, MAT[1])
  -- cadre de bois gonfle, pieds
  Rc(38, 87, 93, 89, WD[3]); Rc(38, 87, 93, 87, WD[4]); Rc(38, 89, 93, 89, WD[2])
  Rc(39, 90, 41, 96, WD[2]); Rc(90, 90, 92, 96, WD[1])
  -- tete de lit contre le mur gauche
  Rc(33, 54, 38, 95, WD[2]); Rc(33, 54, 34, 95, WD[3]); Rc(33, 54, 33, 95, WD[4])
  Rc(33, 52, 38, 53, WD[4])
  Rc(35, 62, 36, 62, P.mold2); Rc(34, 70, 35, 71, P.mold1)            -- moisissure
  -- le seau pose sur le matelas, sous la goutte
  local BU = { C("1f4270"), C("2f5f9a"), C("4a82c0"), C("7fb0e0") }
  Rc(68, 64, 82, 66, BU[4]); Rc(68, 64, 82, 64, C("b8d8f0"))            -- bord
  Rc(70, 65, 80, 66, C("3a6f8a")); Rc(71, 65, 75, 65, C("8fc8d8"))       -- eau dans le seau
  Rc(69, 67, 81, 77, BU[3]); Rc(69, 67, 70, 77, BU[4]); Rc(79, 67, 81, 77, BU[2]); Rc(70, 77, 80, 77, BU[1])
  Rc(69, 71, 81, 71, BU[2])
  Pp(68, 65, BU[1]); Pp(82, 65, BU[1])                                   -- anse
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(38, 62, 93, 96, 3)
  -- la goutte qui tombe du plafond dans le seau (figee)
  R.cur = "flat"
  R:stamp(74, 44, { ".w.", "wWw", ".w." }, { w = WATER[2], W = WATER[4] })
  R:stamp(74, 55, { ".w.", "wWw", "wWw", ".w." }, { w = WATER[2], W = WATER[4] })
end

-- ------------------------------------------------------------------ bureau (vide) et sa chaise
R.cur = "desk"
do
  local X0, Y0 = 344, 46
  local cv = px.canvas(48, 52)                    -- x 344..391, y 46..97
  local function Rc(x0, y0, x1, y1, c) cv:rect(x0 - X0, y0 - Y0, x1 - X0, y1 - Y0, c) end
  local WD = { C("4e4434"), C("6a5c44"), C("86765a"), C("a09074"), C("b6a688") }
  local CH = { C("1f2a3a"), C("2f3e54"), C("425670"), C("5a7090") }
  -- chaise de bureau derriere (dossier qui depasse)
  Rc(357, 50, 378, 66, CH[3]); Rc(357, 50, 378, 50, CH[4]); Rc(357, 50, 357, 66, CH[4]); Rc(378, 51, 378, 66, CH[2])
  Rc(360, 53, 375, 63, CH[2]); Rc(360, 53, 375, 53, CH[1])
  Rc(366, 47, 369, 49, CH[2])                                              -- appui-tete
  -- plateau (bois stratifie gonfle : chants qui cloquent)
  Rc(346, 66, 389, 79, WD[4]); Rc(346, 66, 389, 66, WD[5]); Rc(346, 66, 346, 79, WD[5]); Rc(389, 67, 389, 79, WD[3])
  Rc(350, 71, 362, 71, WD[3]); Rc(372, 75, 386, 75, WD[3])
  Rc(346, 80, 389, 82, WD[2]); Rc(346, 80, 389, 80, WD[3])
  Rc(355, 81, 358, 82, WD[4]); Rc(376, 81, 380, 82, WD[4])                -- chant gonfle
  -- caisson a gauche, pied a droite
  Rc(347, 83, 362, 95, WD[3]); Rc(347, 83, 347, 95, WD[4]); Rc(362, 83, 362, 95, WD[2])
  Rc(348, 89, 361, 89, WD[1]); Rc(353, 85, 356, 86, WD[1]); Rc(353, 91, 356, 92, WD[1])
  Rc(385, 83, 387, 95, WD[2]); Rc(387, 83, 387, 95, WD[1])
  Rc(347, 95, 362, 96, WD[1])
  -- tasse a pois rouges, dans le coin droit du plateau
  Rc(383, 68, 387, 73, C("f0ece2")); Rc(383, 68, 387, 68, C("fbf8f0")); Rc(387, 69, 387, 73, C("cfc8b8"))
  Rc(384, 69, 386, 69, C("4a3524")); Rc(388, 70, 388, 71, C("f0ece2"))
  cv:set(384 - X0, 71 - Y0, C("c8343a")); cv:set(386 - X0, 72 - Y0, C("c8343a"))
  R:piece(cv, X0, Y0, LINE)
  R:castShadow(346, 68, 389, 96, 3)
  -- aureoles de tasse sur le plateau
  R:dput(353, 76, WD[3]); R:dput(354, 77, WD[3]); R:dput(356, 77, WD[3]); R:dput(357, 76, WD[3])
end

-- ------------------------------------------------------------------ ombres des murs, porte
R:wallShadows()
R:southDoor({
  tx = doorX, line = LINE, post = P.plinthe, postLt = P.plintheLt, postDk = P.plintheDk,
  dark = C("262b29"), dark2 = C("1c201f"),
  outside = function(x, y, k)                 -- dalles de beton de DLR
    if k == 0 then return C("262b29") end
    local u = (x + ((y // 3) % 2) * 5) % 10
    return (u == 0 or y % 3 == 2) and C("7e7f7a") or ((k == 1) and C("a3a49e") or C("b0b1ab"))
  end,
})

R:finish({
  sunK = 1.05,
  furniture = {
    { name = "bed", kind = Tl.BareBed, tol = 8 },
    { name = "desk", kind = Tl.PcDesk, tol = 12, over = 20 },
  },
  wallDecor = { "wall_decor" },
  flat = { "flat", "contre_mur" },
  taps = { { "deskPickup", "desk" } },
  free = { "spawn" },
  zooms = {
    { "lit", 20, 30, 120, 90 },
    { "bureau", 300, 20, 140, 100 },
    { "fenetre", 130, 0, 200, 60 },
    { "sol", 50, 100, 300, 120 },
    { "porte", 160, 200, 140, 88 },
  },
})
end)
