-- @livrable
-- DLR (Allemagne), cinquieme carte de PoulpetteAdventure, en vrai pixel art.
--
--   .\assets-src\build.ps1 -Filtre dlr
--   (ou : .\ase.ps1 lua assets-src\cartes\dlr\dlr.lua --out assets-src\cartes\dlr\build)
--
-- 1920x1408 : 60x44 cases de 32, 1 pixel = 1 unite monde. Creation originale
-- (pas de fiche modele) : « site de recherche industrielle allemand », beton
-- brut et espace vert soigne, vue 3/4, lumiere en haut a gauche.
--
-- La grille est recalculee exactement comme Dlr.ts / GameMap.ts (lecture seule
-- du jeu), puis comparee case par case a grille_dlr.json, exportee du jeu par :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts dlr > assets-src/cartes/dlr/grille_dlr.json"
-- (a refaire si Dlr.ts change). Au moindre ecart, le build echoue.
--
-- Ce qui n'est PAS peint (le moteur le pose) : l'arret de bus (prop_bus, case
-- 54,38 laissee libre sur la dalle du quai), la cle sur la table de
-- pique-nique (prop_pique_nique_cle, assets-src/objets/pique_nique_cle/),
-- Christof et les monstres.
--
-- Contrainte des tests de fumee (scripts/smoke_dlr.mjs) : la teinte #a8763e
-- (placeholder Tile.PicnicTable) n'apparait QUE sur la table de pique-nique
-- (le test la tape) ; #d5dadd (Kehrbot), #f2f2ee (Christof), #e0a92b (Chariot
-- fou) n'apparaissent nulle part. Controle a la fin du script.
--
-- Sorties : map_dlr.png (le fond) et l'avant-plan 2.5D map_dlr_avant.png
-- + .json (cartes/avant.lua : toits, facades, cimes, antenne, abri a velos et
-- borne au-dessus de yb - 32), copies a la main dans public/assets/.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local TW, TH, T = 60, 44, 32
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille
local Grass, Tree, DoorClosed, Bus, Road, Concrete, ConcreteWall, DoorLabo, PicnicTable =
  2, 18, 20, 38, 50, 51, 52, 53, 55
local tiles = {}
local function get(x, y)
  if x < 0 or y < 0 or x >= TW or y >= TH then return ConcreteWall end
  return tiles[y * TW + x]
end
local function set(x, y, t)
  if x < 0 or y < 0 or x >= TW or y >= TH then return end
  tiles[y * TW + x] = t
end
local function fillRect(x0, y0, x1, y1, t) for y = y0, y1 do for x = x0, x1 do set(x, y, t) end end end
fillRect(0, 0, TW - 1, TH - 1, Concrete)
for x = 0, TW - 1 do set(x, 0, ConcreteWall); set(x, TH - 1, ConcreteWall) end
for y = 0, TH - 1 do set(0, y, ConcreteWall); set(TW - 1, y, ConcreteWall) end
fillRect(1, 1, 4, TH - 2, Road)
fillRect(5, 1, 6, TH - 2, Grass)
fillRect(8, 1, 22, 12, Grass)
fillRect(37, 1, 44, 12, Grass)
fillRect(8, 21, 24, 25, Grass)
fillRect(36, 21, 47, 25, Grass)
fillRect(50, 20, 57, 30, Grass)
local TREES = {
  { 10, 3 }, { 20, 9 }, { 12, 11 }, { 44, 2 }, { 38, 10 }, { 43, 11 }, { 10, 23 }, { 22, 22 },
  { 37, 24 }, { 46, 22 }, { 52, 22 }, { 55, 27 }, { 6, 6 }, { 6, 17 }, { 6, 26 }, { 6, 38 },
}
for _, t in ipairs(TREES) do set(t[1], t[2], Tree) end
local BUILDINGS = {
  { id = "labo", x0 = 24, y0 = 6, x1 = 35, y1 = 12, door = DoorLabo },
  { id = "airbnb", x0 = 46, y0 = 6, x1 = 52, y1 = 10, door = DoorClosed },
}
for _, b in ipairs(BUILDINGS) do
  fillRect(b.x0, b.y0, b.x1, b.y1, ConcreteWall)
  b.doorCol = (b.x0 + b.x1) // 2
  set(b.doorCol, b.y1, b.door)
end
local DECOR = {
  { x0 = 9, y0 = 14, x1 = 17, y1 = 19 },
  { x0 = 40, y0 = 15, x1 = 50, y1 = 20 },
  { x0 = 9, y0 = 27, x1 = 17, y1 = 32 },
  { x0 = 26, y0 = 27, x1 = 33, y1 = 31 },
  { x0 = 41, y0 = 27, x1 = 49, y1 = 32 },
  { x0 = 8, y0 = 37, x1 = 14, y1 = 41 },
  { x0 = 20, y0 = 36, x1 = 28, y1 = 41 },
}
for _, b in ipairs(DECOR) do fillRect(b.x0, b.y0, b.x1, b.y1, ConcreteWall) end
set(33, 14, PicnicTable)
set(54, 38, Bus)

-- controle 1 : grille identique a celle du jeu (grille_dlr.json, ou grille=<json>)
do
  local path = app.params.grille
  if not path then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    path = src:match("^(.*)/[^/]*$") .. "/grille_dlr.json"
  end
  local f = io.open(path, "r") or error("grille illisible : " .. path, 0)
  local txt = f:read("a"); f:close()
  local list = txt:match('"tiles":%[([%d,]+)%]') or error("grille : pas de \"tiles\"", 0)
  local i, ecarts = 0, {}
  for v in list:gmatch("%d+") do
    local t = tonumber(v)
    if tiles[i] ~= t then ecarts[#ecarts + 1] = string.format("(%d,%d) jeu=%d script=%d", i % TW, i // TW, t, tiles[i] or -1) end
    i = i + 1
  end
  if i ~= TW * TH then error("grille : " .. i .. " cases au lieu de " .. TW * TH, 0) end
  if #ecarts > 0 then error("grille differente du jeu : " .. table.concat(ecarts, " ; "), 0) end
  print("[ok] grille identique au jeu (" .. i .. " cases)")
end

-- ------------------------------------------------------------------ outils
local hash, vnoise, C = px.hash, px.vnoise, px.hex
local function isLawnT(t) return t == Grass or t == Tree end
local function lawnAt(tx, ty) return isLawnT(get(tx, ty)) end
local function inRect(x, y, r) return x >= r[1] and x <= r[3] and y >= r[2] and y <= r[4] end
-- rectangle arrondi : distance signee (< 0 dedans) ; r = { x0, y0, x1, y1, rayon }
local function rrect(x, y, r)
  local cx, cy = (r[1] + r[3] + 1) / 2, (r[2] + r[4] + 1) / 2
  local hx, hy, rr = (r[3] - r[1] + 1) / 2, (r[4] - r[2] + 1) / 2, r[5]
  local qx = math.abs(x + 0.5 - cx) - (hx - rr)
  local qy = math.abs(y + 0.5 - cy) - (hy - rr)
  return math.sqrt(math.max(qx, 0) ^ 2 + math.max(qy, 0) ^ 2) + math.min(math.max(qx, qy), 0) - rr
end
local DARK = {}
local function darker(c)
  local d = DARK[c]
  if d then return d end
  local r, g, b = px.pc.rgbaR(c), px.pc.rgbaG(c), px.pc.rgbaB(c)
  d = px.pc.rgba(math.floor(r * 0.80), math.floor(g * 0.82), math.floor(b * 0.88))
  DARK[c] = d
  return d
end

-- ------------------------------------------------------------------ zones
local ROAD_PX0, ROAD_PX1 = 32, 159                    -- route (cases 1..4)
local BIKE_NS = { 224, 32, 255, H - 33 }              -- piste cyclable, colonne 7
local BIKE_EW = { 224, 418, 735, 445 }                -- piste cyclable, rangee 13
local PLAZA = { 23 * T, 13 * T, 37 * T - 1, 21 * T - 1, 18 } -- parvis du labo
local LANE = { 30 * T, 39 * T, W - 1, 42 * T - 1 }    -- voie des bus et du parking (sud-est)
local PARK = { 31 * T, 36 * T + 8, 49 * T - 1, 39 * T - 1 } -- places de stationnement
local QUAI = { 52 * T, 36 * T + 8, 56 * T - 1, 39 * T - 1 } -- quai de l'arret de bus
local CROSS = { { 418, 445 }, { 1090, 1117 } }        -- passages pietons de la route (y)
local PATHS = { { 160, 418, 223, 445 }, { 160, 1090, 223, 1117 } } -- allees a travers l'accotement
local ZR, ZL, ZP, ZPL, ZB, ZA, ZQ, ZS = 1, 2, 3, 4, 5, 6, 7, 9

-- ------------------------------------------------------------------ palette
local P = {
  -- enrobe
  asp = C("55575c"), asp2 = C("4d4f54"), aspLt = C("616368"), aspPatch = C("4a4c51"),
  paint = C("ece8dc"), paintSh = C("c9c5ba"), yel = C("e8c440"), yelSh = C("c29f2e"),
  gutter = C("46474b"),
  -- paves de beton du site (rectangles 24x12 poses a joints decales)
  pave = C("bdb9b0"), paveAlt = C("b7b3a9"), paveWarm = C("c2bdb1"), paveLt = C("c6c2b9"), paveSh = C("b1ada3"), paveJ = C("a6a298"),
  -- parvis du labo : grandes dalles claires, bande de basalte
  plz = C("cfcabe"), plzAlt = C("c6c1b4"), plzLt = C("dad6cb"), plzJ = C("aea99d"),
  bas = C("7c7a75"), basLt = C("8f8d87"), basDk = C("66645f"),
  -- piste cyclable (enrobe rouge)
  bike = C("a65a48"), bikeDk = C("944e3e"), bikeLt = C("b56a56"),
  -- quai du bus
  quai = C("d6d1c6"), quaiLt = C("e2ded4"), quaiJ = C("b4afa4"), tact = C("eee9dc"), tactSh = C("cfc9ba"),
  curb = C("dedad1"), curbSh = C("bdb8ad"),
  -- pelouse tondue (herbe de la Normandie), bandes de tonte
  grass = C("5eaa48"), grassStripe = C("66b14f"), grassDk = C("4c933d"), grassLt = C("82c563"), grassSh = C("356b2b"),
  -- terre sous les haies
  soil = C("3e3226"), soilLt = C("4b3d2f"),
  -- fonte
  iron = C("6a6c72"), ironLt = C("888b92"), ironDk = C("4c4e54"),
  -- flaques
  puddle = C("8fa3ae"), puddleLt = C("b7c9d2"), puddleDk = C("76889a"), moss = C("6f8a4a"), mossDk = C("58703a"),
}

-- ------------------------------------------------------------------ sol
local sol, zone = {}, {}
local function asphalt(x, y)
  local h = hash(x, y, 901)
  if h < 0.10 then return P.asp2 elseif h > 0.95 then return P.aspLt end
  return P.asp
end
local function pave(x, y)
  local row = y // 16
  local off = (row % 2) * 16
  local u, w = (x + off) % 32, y % 16
  if u == 31 or w == 15 then return P.paveJ end
  if w == 14 and hash((x + off) // 32, row, 906) < 0.5 then return P.paveSh end
  local id = hash((x + off) // 32, row, 902)
  return (id < 0.22) and P.paveAlt or ((id > 0.9) and P.paveWarm or P.pave)
end
local function plaza(x, y)
  local u, w = x % 32, y % 32
  if u == 31 or w == 31 then return P.plzJ end
  if w == 0 or u == 0 then return P.plzLt end
  return (hash(x // 32, y // 32, 903) < 0.3) and P.plzAlt or P.plz
end
local function bikeCol(x, y)
  local h = hash(x, y, 904)
  if h < 0.12 then return P.bikeDk elseif h > 0.94 then return P.bikeLt end
  return P.bike
end
local function quaiCol(x, y)
  local u, w = (x - QUAI[1]) % 16, (y - QUAI[2]) % 16
  if u == 15 or w == 15 then return P.quaiJ end
  if u == 0 or w == 0 then return P.quaiLt end
  return P.quai
end
-- distance au bord de la pelouse (bordure de 3 px), cote eclaire (1) ou ombre (2)
local function lawnEdge(x, y)
  local tx, ty = x // T, y // T
  local lx, ly = x % T, y % T
  local e, side = 99, 1
  if not lawnAt(tx - 1, ty) and lx < e then e = lx; side = 1 end
  if not lawnAt(tx, ty - 1) and ly < e then e = ly; side = 1 end
  if not lawnAt(tx + 1, ty) and 31 - lx < e then e = 31 - lx; side = 2 end
  if not lawnAt(tx, ty + 1) and 31 - ly < e then e = 31 - ly; side = 2 end
  local function corner(dx, dy, ex, ey, s)
    if not lawnAt(tx + dx, ty + dy) and lawnAt(tx + dx, ty) and lawnAt(tx, ty + dy) then
      local d = math.max(ex, ey)
      if d < e then e = d; side = s end
    end
  end
  corner(-1, -1, lx, ly, 1); corner(1, -1, 31 - lx, ly, 2); corner(-1, 1, lx, 31 - ly, 1); corner(1, 1, 31 - lx, 31 - ly, 2)
  return e, side
end

for y = 0, H - 1 do
  local ty = y // T
  for x = 0, W - 1 do
    local tx = x // T
    local i = y * W + x
    local t = get(tx, ty)
    local border = (tx == 0 or ty == 0 or tx == TW - 1 or ty == TH - 1)
    local z, col
    if border then
      if (x >= ROAD_PX0 and x <= ROAD_PX1 and (ty == 0 or ty == TH - 1)) or (tx == TW - 1 and inRect(x, y, LANE)) then
        z = ZR; col = asphalt(x, y)
      elseif tx == 0 and (ty == 13 or ty == 34) then
        z = ZP; col = pave(x, y)
      else
        z = ZS; col = (hash(x, y, 905) < 0.2) and P.soilLt or P.soil
      end
    elseif t == Road then
      z = ZR; col = asphalt(x, y)
    elseif isLawnT(t) then
      z = ZL
      local e, side = lawnEdge(x, y)
      if e < 2 then col = (side == 1) and P.curb or P.curbSh
      elseif e == 2 then col = P.grassSh
      else
        col = ((y // 16) % 2 == 0) and P.grass or P.grassStripe
      end
    elseif inRect(x, y, QUAI) then
      z = ZQ; col = quaiCol(x, y)
    elseif inRect(x, y, LANE) or inRect(x, y, PARK) then
      z = ZA; col = asphalt(x, y)
    elseif inRect(x, y, BIKE_NS) or inRect(x, y, BIKE_EW) then
      z = ZB; col = bikeCol(x, y)
    elseif t == Concrete or t == PicnicTable or t == Bus then
      local d = rrect(x, y, PLAZA)
      if d < 0 then
        z = ZPL
        if d > -6 then col = (d > -1.5) and P.basDk or ((d > -5) and P.bas or P.basLt) else col = plaza(x, y) end
      else
        z = ZP; col = pave(x, y)
      end
    else
      z = ZP; col = pave(x, y)   -- sous un batiment (cache)
    end
    sol[i] = col
    zone[i] = z
  end
end
local function zoneAt(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return 0 end
  return zone[y * W + x]
end
local function sput(x, y, col, onlyZone)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  local i = y * W + x
  if onlyZone and zone[i] ~= onlyZone then return end
  sol[i] = col
end
local function srect(x0, y0, x1, y1, col, onlyZone) for y = y0, y1 do for x = x0, x1 do sput(x, y, col, onlyZone) end end end

-- touffes en « v », mottes et petites paquerettes dans les pelouses
for k = 1, 2600 do
  local x = 40 + math.floor(hash(k, 1, 910) * (W - 80))
  local y = 40 + math.floor(hash(k, 2, 911) * (H - 80))
  if zoneAt(x, y) == ZL and zoneAt(x + 3, y + 3) == ZL and zoneAt(x - 3, y - 3) == ZL then
    local e = lawnEdge(x, y)
    if e > 4 then
      if hash(k, 3, 912) < 0.78 then
        local c1 = (hash(k, 4, 913) < 0.35) and P.grassLt or P.grassDk
        sput(x, y, c1); sput(x + 2, y, c1); sput(x + 1, y + 1, c1)
      end
    end
  end
end
-- bouquets de paquerettes (fleurs 3x3 en bouquets de 4 a 7)
local DAISY, DAISY_C = C("f7f3e6"), C("f2c94a")
local function flower(fx, fy, petal, petalSh, heart)
  sput(fx - 1, fy + 2, P.grassDk, ZL); sput(fx + 1, fy + 2, P.grassDk, ZL)
  sput(fx, fy - 1, petal, ZL); sput(fx - 1, fy, petal, ZL); sput(fx + 1, fy, petalSh, ZL); sput(fx, fy + 1, petalSh, ZL)
  sput(fx, fy, heart, ZL)
end
for k = 1, 260 do
  local cx = 60 + math.floor(hash(k, 5, 914) * (W - 120))
  local cy = 60 + math.floor(hash(k, 6, 915) * (H - 120))
  if zoneAt(cx, cy) == ZL and lawnEdge(cx, cy) > 10 then
    local n = 4 + math.floor(hash(k, 7, 916) * 4)
    for j = 1, n do
      local fx = cx + math.floor(hash(k, j, 917) * 22) - 11
      local fy = cy + math.floor(hash(j, k, 918) * 14) - 7
      if zoneAt(fx, fy) == ZL and lawnEdge(fx, fy) > 5 then flower(fx, fy, DAISY, C("dcd6c4"), DAISY_C) end
    end
  end
end
-- bandes fleuries (Bluehstreifen) le long de quelques bords de pelouse
local WILD = { { C("d9423a"), C("a8302a"), C("2a1c24") }, { C("5a7ed8"), C("3f5eb0"), C("f2c94a") }, { C("f7f3e6"), C("dcd6c4"), C("f2c94a") }, { C("c98ad8"), C("9a64b0"), C("f2c94a") } }
local STRIPS = {
  { 37 * T + 6, 1 * T + 6, 37 * T + 30, 9 * T },        -- pelouse nord-est, bord ouest
  { 8 * T + 40, 25 * T + 6, 20 * T, 25 * T + 26 },       -- pelouse sud-ouest, bord sud
  { 50 * T + 6, 28 * T, 57 * T + 26, 30 * T + 26 },      -- pres de l'arret de bus
}
for si, s in ipairs(STRIPS) do
  for y = s[2], s[4] do for x = s[1], s[3] do
    if zoneAt(x, y) == ZL and lawnEdge(x, y) > 2 then sput(x, y, (hash(x, y, 920) < 0.3) and P.grassDk or P.grass) end
  end end
  local n = ((s[3] - s[1]) * (s[4] - s[2])) // 60
  for k = 1, n do
    local fx = s[1] + 2 + math.floor(hash(si * 100 + k, 1, 921) * (s[3] - s[1] - 4))
    local fy = s[2] + 2 + math.floor(hash(si * 100 + k, 2, 922) * (s[4] - s[2] - 4))
    if zoneAt(fx, fy) == ZL and lawnEdge(fx, fy) > 3 then
      local w = WILD[1 + math.floor(hash(k, si, 923) * #WILD)]
      flower(fx, fy, w[1], w[2], w[3])
    end
  end
end

-- allees a travers l'accotement (du passage pieton a la piste cyclable)
for _, p in ipairs(PATHS) do
  for y = p[2], p[4] do for x = p[1], p[3] do
    local col = pave(x, y)
    if y == p[2] then col = P.curb elseif y == p[4] then col = P.curbSh end
    sput(x, y, col)
    zone[y * W + x] = ZP
  end end
end

-- ------------------------------------------------------------ marquages
-- route : caniveaux, lignes de rive, ligne mediane discontinue
local function onCross(y) for _, c in ipairs(CROSS) do if y >= c[1] - 4 and y <= c[2] + 4 then return true end end return false end
for y = 0, H - 1 do
  if zoneAt(40, y) == ZR then
    sput(32, y, P.gutter); sput(33, y, P.asp2); sput(159, y, P.gutter); sput(158, y, P.asp2)
    if y >= 32 and y < H - 32 and not onCross(y) then
      sput(37, y, P.paint); sput(154, y, P.paint)
      if (y % 36) < 20 then sput(95, y, P.paint); sput(96, y, P.paintSh) end
    end
  end
end
-- passages pietons (bandes paralleles a la route)
for _, c in ipairs(CROSS) do
  for y = c[1], c[2] do
    for x = 40, 151 do
      local k = (x - 40) % 12
      if k < 7 then sput(x, y, (k == 6 or y == c[2]) and P.paintSh or P.paint, ZR) end
    end
  end
  -- lignes d'arret de part et d'autre
  for x = 97, 153 do sput(x, c[1] - 8, P.paint, ZR); sput(x, c[1] - 7, P.paintSh, ZR) end
  for x = 38, 94 do sput(x, c[2] + 7, P.paint, ZR); sput(x, c[2] + 8, P.paintSh, ZR) end
end
-- stationnement longitudinal le long de la route (bande de 20 px, cases de 52)
local function parkStrip(xa, xb, xl, y0, y1)
  for y = y0, y1 do sput(xl, y, P.paint, ZR) end
  for y = y0, y1, 52 do for x = xa, xb do sput(x, y, P.paint, ZR); sput(x, y + 1, P.paintSh, ZR) end end
end
parkStrip(38, 57, 58, 18 * T, 26 * T)
parkStrip(38, 57, 58, 36 * T, 41 * T)
parkStrip(134, 153, 133, 27 * T, 32 * T + 20)
-- fleches au sol
local function arrow(cx, y0, up)
  for k = 0, 17 do
    local y = up and (y0 + k) or (y0 + 17 - k)
    sput(cx, y, P.paint, ZR); sput(cx + 1, y, P.paintSh, ZR)
  end
  for k = 0, 5 do
    local y = up and (y0 + k) or (y0 + 17 - k)
    for dx = -k, k + 1 do sput(cx + dx, y, (dx == k + 1) and P.paintSh or P.paint, ZR) end
  end
end
arrow(76, 7 * T, false); arrow(114, 12 * T, true); arrow(76, 30 * T, false); arrow(114, 38 * T, true)
-- rustines d'enrobe (reparations plus sombres)
for k, r in ipairs({ { 62, 700, 88, 742 }, { 44, 1290, 70, 1306 }, { 1120, 1300, 1170, 1320 } }) do
  for y = r[2], r[4] do for x = r[1], r[3] do
    local z = zoneAt(x, y)
    if (z == ZR or z == ZA) and sol[y * W + x] ~= P.paint and sol[y * W + x] ~= P.paintSh then
      sput(x, y, (x == r[1] or y == r[2] or x == r[3] or y == r[4]) and P.gutter or ((hash(x, y, 930 + k) < 0.15) and P.asp2 or P.aspPatch))
    end
  end end
end

-- pistes cyclables : lisere blanc et pictogrammes velo
local BIKE_PIX = {}
do
  local function pt(x, y) BIKE_PIX[#BIKE_PIX + 1] = { x, y } end
  local function line(x0, y0, x1, y1)
    local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
    for s = 0, n do pt(math.floor(x0 + (x1 - x0) * s / n + 0.5), math.floor(y0 + (y1 - y0) * s / n + 0.5)) end
  end
  local function ring(cx, cy)
    for _, d in ipairs({ { -1, -3 }, { 0, -3 }, { 1, -3 }, { -2, -2 }, { 2, -2 }, { -3, -1 }, { 3, -1 }, { -3, 0 }, { 3, 0 }, { -3, 1 }, { 3, 1 }, { -2, 2 }, { 2, 2 }, { -1, 3 }, { 0, 3 }, { 1, 3 } }) do pt(cx + d[1], cy + d[2]) end
  end
  ring(3, 7); ring(14, 7)
  line(3, 7, 8, 7); line(3, 7, 6, 2); line(8, 7, 6, 2); line(6, 2, 12, 2); line(8, 7, 12, 2); line(12, 2, 14, 7)
  line(5, 1, 7, 1); line(12, 1, 13, 0)
end
local function bikeSymbol(x0, y0, vertical)
  for _, p in ipairs(BIKE_PIX) do
    local x, y = p[1], p[2]
    if vertical then x, y = 10 - p[2], p[1] end
    sput(x0 + x, y0 + y, P.paint, ZB)
  end
end
for y = BIKE_NS[2], BIKE_NS[4] do
  if zoneAt(240, y) == ZB then
    sput(224, y, P.paveJ); sput(255, y, P.paveJ)
    if (y % 24) < 14 then sput(227, y, P.paint, ZB); sput(252, y, P.paint, ZB) end
  end
end
for x = BIKE_EW[1], BIKE_EW[3] do
  if zoneAt(x, 430) == ZB then
    sput(x, BIKE_EW[2], P.paveJ); sput(x, BIKE_EW[4], P.paveJ)
    if (x % 24) < 14 and x > 256 then sput(x, BIKE_EW[2] + 3, P.paint, ZB); sput(x, BIKE_EW[4] - 3, P.paint, ZB) end
  end
end
for ty = 3, 41, 9 do if not (ty >= 12 and ty <= 14) then bikeSymbol(234, ty * T, true) end end
for tx = 10, 20, 8 do bikeSymbol(tx * T, 424, false) end

-- voie du sud-est : places de stationnement, zigzag jaune de l'arret, rives
for x = PARK[1], PARK[3], 42 do
  for y = PARK[2] + 10, PARK[4] - 4 do sput(x, y, P.paint, ZA); sput(x + 1, y, P.paintSh, ZA) end
end
for x = PARK[1], PARK[3] do sput(x, PARK[2] + 10, P.paint, ZA) end
-- places pour vehicules electriques (pastille verte peinte, pas de texte)
for _, bx in ipairs({ PARK[1] + 42 * 5, PARK[1] + 42 * 6 }) do
  for y = PARK[4] - 36, PARK[4] - 14 do for x = bx + 10, bx + 31 do
    local d = ((x - bx - 20.5) / 11) ^ 2 + ((y - PARK[4] + 24.5) / 11) ^ 2
    if d < 1 then sput(x, y, (d > 0.7) and C("3d7a4c") or C("4f9a5e"), ZA) end
  end end
  -- eclair
  for k, p in ipairs({ { 22, -32 }, { 21, -31 }, { 20, -30 }, { 19, -29 }, { 18, -28 }, { 19, -27 }, { 20, -27 }, { 21, -27 }, { 22, -26 }, { 21, -25 }, { 20, -24 }, { 19, -23 }, { 21, -28 }, { 20, -28 } }) do
    sput(bx + p[1], PARK[4] + p[2] + 4, P.paint, ZA)
  end
end
-- bords de la voie : rive blanche, ligne mediane
for x = LANE[1] + 6, LANE[3] do
  sput(x, LANE[4] - 3, P.paint, ZA)
  if (x % 36) < 20 then sput(x, (LANE[2] + LANE[4]) // 2, P.paint, ZA) end
end
-- zigzag jaune devant l'arret de bus (Bushaltestelle)
do
  local x0, x1 = QUAI[1] - 20, QUAI[3] + 20
  for x = x0, x1 do
    local u = (x - x0) % 16
    local dy = (u < 8) and u or (16 - u)
    sput(x, LANE[2] + 3 + dy, P.yel, ZA); sput(x, LANE[2] + 4 + dy, P.yelSh, ZA)
    sput(x, LANE[2] + 2, P.yel, ZA)
  end
end
-- passage pieton sur la voie, vers le trottoir du sud
for y = LANE[2] + 12, LANE[4] - 8 do for x = 50 * T + 2, 51 * T + 26 do
  local k = (y - LANE[2] - 12) % 12
  if k < 7 then sput(x, y, (k == 6) and P.paintSh or P.paint, ZA) end
end end
-- quai : bordure haute au sud, bande podotactile
for x = QUAI[1], QUAI[3] do
  sput(x, QUAI[4] - 3, P.curb); sput(x, QUAI[4] - 2, P.curb); sput(x, QUAI[4] - 1, P.curbSh); sput(x, QUAI[4], P.gutter)
  for y = QUAI[4] - 10, QUAI[4] - 5 do
    local col = P.tact
    if (x - QUAI[1]) % 4 == 3 then col = P.tactSh end
    sput(x, y, col, ZQ)
  end
end
for y = QUAI[2], QUAI[4] do sput(QUAI[1], y, P.curb); sput(QUAI[3], y, P.curbSh) end
for x = QUAI[1], QUAI[3] do sput(x, QUAI[2], P.quaiJ) end
-- bandes podotactiles au bord des passages pietons (cote accotement)
for _, c in ipairs(CROSS) do
  for y = c[1] + 2, c[2] - 2 do for x = 162, 167 do sput(x, y, ((y - c[1]) % 4 == 0) and P.tactSh or P.tact) end end
end

-- plaques d'egout et avaloirs
local function manhole(cx, cy)
  for y = cy - 5, cy + 5 do
    for x = cx - 5, cx + 5 do
      local d = math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2)
      if d <= 5.2 then
        local col = P.iron
        if d > 4.3 then col = P.ironDk elseif (x + y) % 3 == 0 then col = P.ironLt end
        sput(x, y, col)
      end
    end
  end
end
local function grate(x0, y0, vertical)
  local w, h = vertical and 5 or 10, vertical and 10 or 5
  for y = y0, y0 + h - 1 do for x = x0, x0 + w - 1 do
    local inner = vertical and ((y - y0) % 2 == 1 and x > x0 and x < x0 + 4) or ((x - x0) % 2 == 1 and y > y0 and y < y0 + 4)
    sput(x, y, inner and P.ironDk or P.iron)
  end end
end
for _, m in ipairs({ { 116, 250 }, { 76, 640 }, { 116, 980 }, { 76, 1270 }, { 1300, 1296 }, { 1760, 1300 } }) do manhole(m[1], m[2]) end
for ty = 2, 41, 5 do grate(34, ty * T + 8, true); grate(153, ty * T + 20, true) end
for k = 1, 90 do
  local x = 60 + math.floor(hash(k, 1, 940) * (W - 120))
  local y = 60 + math.floor(hash(k, 2, 941) * (H - 120))
  local nearDoor = math.abs(x - 944) + math.abs(y - 420) < 90 or math.abs(x - 1584) + math.abs(y - 356) < 90
  if not nearDoor and zoneAt(x - 7, y - 7) == ZP and zoneAt(x + 7, y + 7) == ZP and zoneAt(x + 7, y - 7) == ZP and zoneAt(x - 7, y + 7) == ZP and hash(k, 3, 942) < 0.3 then manhole(x, y) end
end

-- parvis : axe de dalles sombres depuis la porte du labo, cercle de basalte
do
  for y = 13 * T, 20 * T do for x = 29 * T + 8, 29 * T + 23 do
    if zoneAt(x, y) == ZPL then
      local col = ((y // 8) % 2 == 0) and P.bas or P.basLt
      if x == 29 * T + 8 then col = P.basDk end
      sput(x, y, col)
    end
  end end
  local cx, cy = 29 * T + 16, 18 * T
  for y = cy - 30, cy + 30 do for x = cx - 30, cx + 30 do
    local d = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
    if zoneAt(x, y) == ZPL then
      if d >= 25 and d < 29 then sput(x, y, (d < 26) and P.basLt or ((d >= 28) and P.basDk or P.bas))
      elseif d < 10 then sput(x, y, (d > 8.8) and P.basDk or (((x + y) % 5 == 0) and P.basLt or P.bas)) end
    end
  end end
end

-- flaques et mousse devant l'AirBnb humide
local function puddle(cx, cy, rx, ry, seed)
  for y = cy - ry - 2, cy + ry + 2 do
    for x = cx - rx - 3, cx + rx + 3 do
      local d = ((x + 0.5 - cx) / rx) ^ 2 + ((y + 0.5 - cy) / ry) ^ 2 + (vnoise(x, y, 7, seed) - 0.5) * 0.6
      local z = zoneAt(x, y)
      if d < 1 and (z == ZP or z == ZR or z == ZA) then
        local col = P.puddle
        if d > 0.72 then col = P.puddleDk
        elseif (x - cx) - (y - cy) * 2 > -rx * 0.5 and (x - cx) - (y - cy) * 2 < -rx * 0.5 + 3 then col = P.puddleLt end
        sput(x, y, col)
      end
    end
  end
end
puddle(1530, 372, 16, 6, 950)
puddle(1640, 364, 11, 5, 951)
puddle(1606, 390, 8, 3, 952)
puddle(1692, 360, 7, 4, 953)
puddle(90, 1180, 14, 5, 954)
puddle(1250, 1322, 12, 4, 955)
-- joints moussus autour de l'AirBnb
for y = 352, 440 do for x = 1450, 1720 do
  local v = sol[y * W + x]
  if zoneAt(x, y) == ZP and (v == P.paveJ or v == P.paveSh) then
    local dd = math.abs(x - 1584) / 150 + (y - 352) / 90
    if hash(x, y, 956) > dd * 0.9 then sput(x, y, (hash(x, y, 957) < 0.5) and P.moss or P.mossDk) end
  end
end end

-- feuilles tombees sous les arbres
local LEAVES = { C("7fb24e"), C("c9a33a"), C("5e9a3f") }
for ti, tr in ipairs(TREES) do
  for k = 1, 18 do
    local a = hash(ti, k, 960) * math.pi * 2
    local r = 26 + hash(k, ti, 961) * 40
    local x = math.floor(tr[1] * T + 16 + math.cos(a) * r)
    local y = math.floor(tr[2] * T + 22 + math.sin(a) * r * 0.7)
    local z = zoneAt(x, y)
    if (z == ZP or z == ZB or z == ZR or z == ZPL) and zoneAt(x + 1, y) == z then
      local c = LEAVES[1 + math.floor(hash(k, ti, 962) * 3)]
      sput(x, y, c); sput(x + 1, y, c)
      if hash(k, ti, 963) < 0.5 then sput(x, y - 1, c) end
    end
  end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
-- avant-plan 2.5D (cartes/avant.lua) : batiments, arbres et grands decors tapables sous AV.obj
local AV = dofile(debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/[^/]*$") .. "/../avant.lua").new(px, decorCv)
local shadow = {}
local track
local function dput(x, y, col)
  decorCv:set(x, y, col)
  if track then
    x, y = math.floor(x), math.floor(y)
    if x < track[1] then track[1] = x end; if y < track[2] then track[2] = y end
    if x > track[3] then track[3] = x end; if y > track[4] then track[4] = y end
  end
end
local function rect(x0, y0, x1, y1, col) for y = y0, y1 do for x = x0, x1 do dput(x, y, col) end end end
local function shadowEllipse(cx, cy, rx, ry) px.shadowEllipse(shadow, W, H, cx, cy, rx, ry) end
local function shadowRect(x0, y0, x1, y1) for y = y0, y1 do for x = x0, x1 do if x >= 0 and y >= 0 and x < W and y < H then shadow[y * W + x] = true end end end end
local LIGHT = px.light(-0.5, -0.75, 0.75)
local function blobs(ox, oy, list, ramp, lineCol, outCol, texSeed)
  px.blobs(decorCv, ox, oy, list, { ramp = ramp, line = lineCol, outline = outCol, tex = texSeed, light = LIGHT })
end

local BOUT = C("2a1c24")
local GLASS, GLASS_LT, GLASS_DK, GLINT = C("6a9cbd"), C("a3cfe3"), C("4f7ea3"), C("e6f4fa")
local FRAME_DK, FRAME = C("30353c"), C("4d535c")
local BLIND, BLIND_SH = C("d6d0bd"), C("b7b09c")
local WARM, WARM_LT, WARM_DK = C("f3d58b"), C("fbeab8"), C("d9a94e")
local STEEL = { C("50565e"), C("6b727b"), C("8c939c"), C("aeb4bb") }
local CONCS = {
  { C("6e6b65"), C("8a8780"), C("a6a29a"), C("c0bcb3") },
  { C("66696c"), C("83878a"), C("a0a4a6"), C("babebf") },
  { C("777266"), C("958f82"), C("b1ab9d"), C("cac4b6") },
}
-- materiaux de toiture (le « deck ») : ombres portees des equipements par table de teintes
local deckSet = {}
local function deck(col) deckSet[col] = true; return col end
local GRAVEL = { deck(C("b3ada1")), deck(C("a39d91")), deck(C("c4beb2")), deck(C("8e887c")) }
local SEDUM = { deck(C("5a7d3a")), deck(C("6d9448")), deck(C("86ab55")), deck(C("a3c46a")), deck(C("b0604a")), deck(C("d9c24e")) }
local function roofShade(x0, y0, x1, y1)
  for y = y0, y1 do for x = x0, x1 do
    local v = decorCv:get(x, y)
    if v and deckSet[v] then dput(x, y, darker(v)) end
  end end
end

-- ------------------------------------------------------------ lettres 3x5
local GLYPH = {
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, B = { "##.", "#.#", "##.", "#.#", "##." },
  C = { ".##", "#..", "#..", "#..", ".##" }, E = { "###", "#..", "##.", "#..", "###" },
  ["É"] = { "..#", "###", "#..", "##.", "#..", "###", top = 1 },
  I = { "###", ".#.", ".#.", ".#.", "###" }, L = { "#..", "#..", "#..", "#..", "###" },
  M = { "#...#", "##.##", "#.#.#", "#...#", "#...#" }, N = { "#..#", "##.#", "#.##", "#..#", "#..#" },
  O = { ".##.", "#..#", "#..#", "#..#", ".##." }, Q = { ".##.", "#..#", "#..#", "#.#.", ".#.#" },
  R = { "##.", "#.#", "##.", "#.#", "#.#" }, T = { "###", ".#.", ".#.", ".#.", ".#." },
  U = { "#..#", "#..#", "#..#", "#..#", ".##." }, [" "] = { "..", "..", "..", "..", ".." },
}
local function splitText(text)
  local out = {}
  for _, cp in utf8.codes(text) do out[#out + 1] = utf8.char(cp) end
  return out
end
local function textWidth(text, k)
  local w = 0
  for _, ch in ipairs(splitText(text)) do w = w + (#GLYPH[ch][#GLYPH[ch]] + 1) * k end
  return w - k
end
local function writeText(x0, y0, text, k, col, shCol)
  for pass = 1, 2 do
    local gx = x0
    for _, ch in ipairs(splitText(text)) do
      local gph = GLYPH[ch]
      local top = gph.top or 0
      for j = 1, #gph do
        local row = gph[j]
        for i = 1, #row do
          if row:sub(i, i) == "#" then
            for a = 0, k - 1 do for b = 0, k - 1 do
              local xx, yy = gx + (i - 1) * k + a, y0 + (j - 1 - top) * k + b
              if pass == 1 and shCol then dput(xx + 1, yy + 1, shCol) elseif pass == 2 then dput(xx, yy, col) end
            end end
          end
        end
      end
      gx = gx + (#gph[#gph] + 1) * k
    end
  end
end

-- ------------------------------------------------------------ batiments
local function geomB(b, wallH)
  local g = {}
  g.X0, g.X1 = b.x0 * T, (b.x1 + 1) * T - 1
  g.Y0, g.Y1 = b.y0 * T, (b.y1 + 1) * T - 1
  g.wx0, g.wx1 = g.X0 + 2, g.X1 - 2
  g.ground = g.Y1 - 2
  g.top = g.ground - wallH
  g.roofTop = g.Y0 - 6
  if b.doorCol then g.dcx = b.doorCol * T + 16 end
  return g
end
local function buildingShadow(g)
  local s0 = g.roofTop
  for y = s0, g.ground + 4 do
    for x = g.wx1 + 2, g.wx1 + 2 + math.min(10, (y - s0) // 2 + 1) do if x < W then shadow[y * W + x] = true end end
  end
  for y = g.ground + 2, g.ground + 6 do for x = g.wx0 + 6, g.wx1 + 10 do if x < W then shadow[y * W + x] = true end end end
end

-- toit-terrasse vu d'en haut : acrotere, puis materiau (gravier, sedum)
local function roofDeck(g, st, kind)
  local x0, x1, y0, y1 = g.wx0, g.wx1, g.roofTop, g.top - 1
  for y = y0, y1 do
    for x = x0, x1 do
      local col
      if kind == "green" then
        local n = vnoise(x, y, 15, 970)
        col = SEDUM[2]
        if n > 0.7 then col = SEDUM[3] end
        local h = hash(x, y, 971)
        if h < 0.02 then col = SEDUM[4] elseif h > 0.996 then col = SEDUM[5] elseif h > 0.99 then col = SEDUM[6] elseif h > 0.975 then col = SEDUM[1] end
        -- bande de gravier le long de l'acrotere
        if x - x0 < 9 or x1 - x < 9 or y - y0 < 12 or y1 - y < 6 then
          local hg = hash(x, y, 972)
          col = (hg < 0.2) and GRAVEL[2] or ((hg > 0.93) and GRAVEL[3] or GRAVEL[1])
        end
      else
        local hg = hash(x, y, 973)
        col = (hg < 0.18) and GRAVEL[2] or ((hg > 0.92) and GRAVEL[3] or ((hg > 0.88) and GRAVEL[4] or GRAVEL[1]))
      end
      dput(x, y, col)
    end
  end
  -- acrotere : couvertine au nord (dessus + face interieure), a l'ouest et a l'est
  for x = x0, x1 do
    dput(x, y0, st[4]); dput(x, y0 + 1, st[4]); dput(x, y0 + 2, st[3])
    dput(x, y0 + 3, st[2]); dput(x, y0 + 4, st[2]); dput(x, y0 + 5, st[1])
    dput(x, y1, st[4]); dput(x, y1 - 1, st[4])
  end
  for y = y0, y1 do
    dput(x0, y, st[4]); dput(x0 + 1, y, st[4]); dput(x0 + 2, y, st[3])
    dput(x1, y, st[2]); dput(x1 - 1, y, st[3]); dput(x1 - 2, y, st[3])
  end
  -- ombre de l'acrotere sur le toit (lumiere en haut a gauche)
  roofShade(x0 + 3, y0 + 6, x1 - 3, y0 + 8)
  roofShade(x0 + 3, y0 + 6, x0 + 5, y1 - 2)
end

-- equipements de toiture
local function hvac(x, y, w, h)
  roofShade(x + w + 1, y + 2, x + w + 4, y + h + 7)
  roofShade(x + 2, y + h + 7, x + w + 4, y + h + 9)
  rect(x - 1, y - 1, x + w, y + h + 6, BOUT)
  rect(x, y, x + w - 1, y + h - 1, STEEL[4])
  for yy = y, y + h - 1 do dput(x + w - 1, yy, STEEL[3]) end
  for yy = y + h, y + h + 5 do for xx = x, x + w - 1 do
    dput(xx, yy, ((xx - x) % 3 == 2) and STEEL[1] or STEEL[2])
  end end
  -- ventilateur rond
  local fcx, fcy, r = x + w - h // 2 - 3, y + h // 2, h // 2 - 1
  for yy = fcy - r, fcy + r do for xx = fcx - r, fcx + r do
    local d = math.sqrt((xx + 0.5 - fcx - 0.5) ^ 2 + (yy + 0.5 - fcy - 0.5) ^ 2)
    if d <= r then dput(xx, yy, (d > r - 1.2) and STEEL[1] or (((xx + yy) % 2 == 0) and STEEL[2] or STEEL[3])) end
  end end
  dput(fcx, fcy, STEEL[4])
  -- grille laterale
  for xx = x + 2, fcx - r - 3, 2 do for yy = y + 2, y + h - 3 do dput(xx, yy, STEEL[3]) end end
end
local function skylight(x, y, w, h)
  roofShade(x + w + 1, y + 1, x + w + 2, y + h + 3)
  roofShade(x + 1, y + h + 2, x + w + 2, y + h + 3)
  rect(x - 1, y - 1, x + w, y + h + 1, BOUT)
  rect(x, y, x + w - 1, y + h, STEEL[4])
  rect(x + 1, y + 1, x + w - 2, y + h - 2, GLASS)
  rect(x + 1, y + 1, x + w - 2, y + 2, GLASS_LT)
  for xx = x + 1, x + w - 2 do dput(xx, y + h - 1, STEEL[3]); dput(xx, y + h, STEEL[2]) end
  for xx = x + 8, x + w - 3, 8 do for yy = y + 1, y + h - 2 do dput(xx, yy, STEEL[3]) end end
  dput(x + 3, y + 3, GLINT); dput(x + 4, y + 3, GLINT)
end
local SOLAR, SOLAR_LN, SOLAR_LT, SOLAR_FR = C("2d4870"), C("3f5f8f"), C("7d9ccc"), C("1d2a40")
local function solarRow(x, y, n)
  for k = 0, n - 1 do
    local px0 = x + k * 22
    roofShade(px0 + 1, y + 13, px0 + 21, y + 15)
    rect(px0 - 1, y - 1, px0 + 20, y + 12, BOUT)
    for yy = y, y + 11 do for xx = px0, px0 + 19 do
      local col = SOLAR
      if (xx - px0) % 5 == 4 or (yy - y) % 4 == 3 then col = SOLAR_LN end
      if yy == y then col = SOLAR_LT end
      if yy >= y + 10 then col = SOLAR_FR end
      dput(xx, yy, col)
    end end
    dput(px0 + 2, y + 2, SOLAR_LT); dput(px0 + 3, y + 1, SOLAR_LT)
  end
end
local function hatch(x, y)
  roofShade(x + 11, y + 2, x + 13, y + 12)
  roofShade(x + 2, y + 11, x + 13, y + 13)
  rect(x - 1, y - 1, x + 10, y + 10, BOUT)
  rect(x, y, x + 9, y + 5, STEEL[3]); rect(x, y, x + 9, y, STEEL[4])
  rect(x, y + 6, x + 9, y + 9, STEEL[2])
end
local function mast(x, y, len)
  for k = 0, len do dput(x, y - k, STEEL[3]); dput(x + 1, y - k, STEEL[1]) end
  dput(x - 1, y - len, BOUT); dput(x + 2, y - len, BOUT); dput(x, y - len - 1, BOUT); dput(x + 1, y - len - 1, BOUT)
  for k = -4, 5 do dput(x + k, y - len + 6, STEEL[2]) end
  dput(x + 6, y - len + 6, C("d9423a"))
  roofShade(x + 2, y - 2, x + 5, y + 1)
end
local function dish(x, y)
  -- parabole vue de 3/4 : ellipse claire tournee vers le sud-ouest, pied
  roofShade(x + 4, y + 6, x + 14, y + 9)
  for yy = y - 7, y + 7 do for xx = x - 8, x + 8 do
    local d = ((xx + 0.5 - x) / 8) ^ 2 + ((yy + 0.5 - y) / 7) ^ 2
    if d <= 1 then dput(xx, yy, (d > 0.72) and STEEL[3] or ((xx - x < 1 and yy - y < 1) and C("e2e4e6") or STEEL[4])) end
    if d > 1 and d <= 1.35 then dput(xx, yy, BOUT) end
  end end
  for k = 0, 3 do dput(x + k, y + k - 1, STEEL[1]) end
  rect(x - 1, y + 7, x + 2, y + 9, STEEL[1])
end

-- facade de beton brut : banches, trous de banche, bandeaux d'etage, soubassement
local function concreteFace(g, st, floors)
  local PW = 40
  for y = g.top, g.ground do
    for x = g.wx0, g.wx1 do
      local col = st[3]
      local u = (x - g.wx0) % PW
      if u == PW - 1 then col = st[2] end
      if (u == 6 or u == PW - 8) and ((y - g.top) % 12 == 7) then col = st[1] end
      if hash(x // 4, y // 5, 980) < 0.035 then col = st[2] end
      dput(x, y, col)
    end
    dput(g.wx0, y, st[4]); dput(g.wx1, y, st[2]); dput(g.wx1 - 1, y, st[2])
  end
  -- couvertine
  for x = g.wx0, g.wx1 do dput(x, g.top, st[4]); dput(x, g.top + 1, st[4]); dput(x, g.top + 2, st[3]); dput(x, g.top + 3, st[1]) end
  -- bandeaux d'etage
  for f = 2, #floors do
    local yb = floors[f][1]
    for x = g.wx0, g.wx1 do dput(x, yb, st[4]); dput(x, yb + 1, st[3]); dput(x, yb + 2, st[2]) end
  end
  -- soubassement
  for y = g.ground - 6, g.ground do for x = g.wx0, g.wx1 do dput(x, y, (y == g.ground - 6) and st[1] or st[2]) end end
end
local function floorsOf(g, n)
  local yA, yB = g.top + 4, g.ground - 7
  local fh = (yB - yA + 1) // n
  local list = {}
  for k = 0, n - 1 do list[#list + 1] = { yA + k * fh, yA + (k + 1) * fh - 1 } end
  list[n][2] = yB
  return list
end
local function glassPane(x0, y0, x1, y1, seed, blinds)
  for y = y0, y1 do for x = x0, x1 do
    local col = GLASS
    if y - y0 < 2 then col = GLASS_LT
    elseif y1 - y < math.max(2, (y1 - y0 + 1) // 3) and (x + y) % 4 == 0 then col = GLASS_DK end
    dput(x, y, col)
  end end
  if blinds and hash(x0, y0, seed) < 0.35 then
    local bh = math.floor((y1 - y0) * (0.3 + hash(x0, y0, seed + 3) * 0.4))
    for y = y0, y0 + bh do for x = x0, x1 do dput(x, y, ((y - y0) % 2 == 1) and BLIND_SH or BLIND) end end
  elseif hash(x0, y0, seed + 1) < 0.55 and x1 - x0 >= 5 and y1 - y0 >= 6 then
    local gx = x0 + 1 + math.floor(hash(x0, y0, seed + 2) * (x1 - x0 - 4))
    dput(gx, y0 + 5, GLINT); dput(gx + 1, y0 + 4, GLINT); dput(gx + 2, y0 + 3, GLINT)
  end
end
local function ribbon(st, x0, x1, y0, h, pitch, seed)
  rect(x0 - 1, y0 - 1, x1 + 1, y0 + h, FRAME_DK)
  local nx = x0
  while nx <= x1 do
    local e = math.min(x1, nx + pitch - 2)
    if e - nx >= 2 then glassPane(nx, y0, e, y0 + h - 1, seed, true) end
    nx = nx + pitch
  end
  for x = x0 - 2, x1 + 2 do dput(x, y0 + h + 1, st[4]); dput(x, y0 + h + 2, st[1]) end
end
local function punched(st, cx, y0, w, h, seed)
  local x0, x1 = cx - w // 2, cx - w // 2 + w - 1
  rect(x0 - 1, y0 - 1, x1 + 1, y0 + h, FRAME_DK)
  glassPane(x0, y0, x1, y0 + h - 1, seed, true)
  for y = y0, y0 + h - 1 do dput(cx, y, FRAME) end
  -- embrasure (ombre du tableau a gauche/en haut)
  for x = x0 - 2, x1 + 2 do dput(x, y0 - 2, st[1]) end
  for x = x0 - 2, x1 + 2 do dput(x, y0 + h + 1, st[4]); dput(x, y0 + h + 2, st[1]) end
end
local function fins(g, st, y0, y1, pitch)
  for x = g.wx0 + 10, g.wx1 - 12, pitch do
    for y = y0, y1 do
      dput(x, y, st[4]); dput(x + 1, y, st[3]); dput(x + 2, y, st[3]); dput(x + 3, y, st[2])
      local v = decorCv:get(x + 4, y)
      if v == GLASS or v == GLASS_LT or v == BLIND or v == BLIND_SH then dput(x + 4, y, GLASS_DK) end
    end
    dput(x - 1, y0, BOUT); dput(x + 4, y0, BOUT)
    for k = 0, 3 do dput(x + k, y1 + 1, st[1]) end
  end
end
local function outlineB(g)
  for y = g.roofTop - 1, g.ground + 1 do dput(g.wx0 - 1, y, BOUT); dput(g.wx1 + 1, y, BOUT) end
  for x = g.wx0 - 1, g.wx1 + 1 do dput(x, g.roofTop - 1, BOUT); dput(x, g.ground + 1, BOUT) end
end
-- bardage metallique ondule (halle d'essais)
local CLAD = { C("6b727b"), C("838b94"), C("9ea6ae"), C("b9c0c6") }
local function cladFace(g, y0, y1)
  for y = y0, y1 do for x = g.wx0, g.wx1 do
    local u = (x - g.wx0) % 5
    local col = (u == 0) and CLAD[4] or ((u == 4) and CLAD[1] or ((u == 3) and CLAD[2] or CLAD[3]))
    dput(x, y, col)
  end end
end

-- immeuble decoratif : ni porte ni ecriture
local function decorBuilding(b, o)
  local g = geomB(b, o.wallH)
  local st = CONCS[o.conc or 1]
  buildingShadow(g)
  roofDeck(g, st, o.roof)
  local floors = floorsOf(g, o.floors)
  concreteFace(g, st, floors)
  if o.style == "clad" then cladFace(g, g.top + 4, floors[#floors][1] - 1) end
  for k, f in ipairs(floors) do
    local fy0, fy1 = f[1] + 5, f[2] - 5
    local h = fy1 - fy0 + 1
    if o.style == "punched" then
      local n = math.max(3, (g.wx1 - g.wx0 - 16) // 28)
      for j = 0, n - 1 do
        local cx = math.floor(g.wx0 + 8 + (g.wx1 - g.wx0 - 16) * (j + 0.5) / n)
        punched(st, cx, fy0, 16, h, 990 + k)
      end
    elseif o.style == "clad" and k < #floors then
      ribbon(st, g.wx0 + 10, g.wx1 - 10, fy0 + 2, 8, 20, 991)
    else
      -- bandeau vitre moins haut que l'etage : l'allege de beton reste visible
      ribbon(st, g.wx0 + 8, g.wx1 - 8, fy0 + 1, math.floor(h * 0.7), 16, 992 + k)
    end
  end
  if o.style == "fins" then fins(g, st, g.top + 4, g.ground - 8, 24) end
  outlineB(g)
  -- equipements de toiture
  local rx0, rx1, ry0, ry1 = g.wx0 + 10, g.wx1 - 10, g.roofTop + 14, g.top - 8
  if o.roof == "solar" then
    local n = (rx1 - rx0 - 30) // 22
    for yy = ry0, ry1 - 16, 20 do solarRow(rx0 + 2, yy, n) end
    hatch(rx1 - 14, ry0 + 2)
  elseif o.roof == "green" then
    skylight(rx0 + 10, ry0 + 6, 32, 14)
    hvac(rx1 - 44, ry1 - 22, 34, 12)
  elseif o.roof == "duct" then
    -- grosse gaine ronde (clin d'oeil aux souffleries) posee sur des chevalets
    local dy0, dy1 = ry0 + 10, ry0 + 30
    for x = rx0 + 6, rx1 - 30 do
      roofShade(x + 3, dy1 + 1, x + 5, dy1 + 5)
      for y = dy0, dy1 do
        local t = (y - dy0) / (dy1 - dy0)
        local col = (t < 0.18) and STEEL[4] or ((t < 0.55) and STEEL[3] or ((t < 0.85) and STEEL[2] or STEEL[1]))
        if (x - rx0) % 26 == 0 then col = STEEL[1] end
        dput(x, y, col)
      end
      dput(x, dy0 - 1, BOUT); dput(x, dy1 + 1, BOUT)
    end
    for y = dy0 - 1, dy1 + 1 do dput(rx0 + 5, y, BOUT); dput(rx1 - 29, y, BOUT) end
    -- coude qui plonge dans le toit
    rect(rx1 - 29, dy0 + 2, rx1 - 16, dy1 + 6, STEEL[2])
    rect(rx1 - 29, dy0 + 2, rx1 - 16, dy0 + 5, STEEL[4])
    for y = dy0 + 1, dy1 + 7 do dput(rx1 - 30, y, BOUT); dput(rx1 - 15, y, BOUT) end
    for x = rx1 - 30, rx1 - 15 do dput(x, dy1 + 7, BOUT); dput(x, dy0 + 1, BOUT) end
    hvac(rx0 + 8, ry1 - 22, 30, 12)
    mast(rx1 - 8, ry1 - 4, 22)
  elseif o.roof == "shed" then
    -- sheds en dents de scie : vitrage (face nord, vu par la tranche) et pan de tole
    local y0 = g.roofTop + 8
    for y = y0, g.top - 4 do
      local v = (y - y0) % 22
      for x = g.wx0 + 4, g.wx1 - 4 do
        local col
        if v < 4 then col = (v == 0) and FRAME_DK or ((v == 1) and GLASS_LT or GLASS)
        else
          local u = (x - g.wx0) % 4
          col = (v < 9) and CLAD[4] or ((v < 16) and CLAD[3] or CLAD[2])
          if u == 0 then col = (v < 9) and CLAD[3] or CLAD[1] end
          if v == 21 then col = FRAME_DK end
        end
        dput(x, y, col)
      end
    end
  else
    hvac(rx0 + 6, ry0 + 4, 34, 12)
    hvac(rx0 + 52, ry0 + 4, 26, 10)
    hatch(rx1 - 16, ry1 - 16)
  end
  return g
end

-- Laboratoire mecatronique : baies vitrees, brise-soleil, enseigne, auvent
local LABO_SIGN = "LABO MÉCATRONIQUE"
local function labo(b)
  local g = geomB(b, 118)
  local st = CONCS[3]
  buildingShadow(g)
  roofDeck(g, st, "gravel")
  local floors = { { g.top + 4, g.top + 34 }, { g.top + 35, g.top + 66 }, { g.top + 67, g.ground - 7 } }
  concreteFace(g, st, floors)
  -- etages : bandeaux vitres derriere des lames verticales de beton
  for k = 1, 2 do
    local f = floors[k]
    ribbon(st, g.wx0 + 6, g.wx1 - 6, f[1] + 5, f[2] - f[1] - 9, 12, 1000 + k)
  end
  fins(g, st, g.top + 4, floors[2][2], 24)
  -- rez-de-chaussee : grande facade vitree (mur-rideau), meneaux fins, imposte
  local gy0, gy1 = floors[3][1] + 4, g.ground - 7
  rect(g.wx0 + 5, gy0 - 1, g.wx1 - 5, gy1 + 1, FRAME_DK)
  for x = g.wx0 + 6, g.wx1 - 6 do
    for y = gy0, gy1 do
      local col = GLASS
      if y - gy0 < 2 then col = GLASS_LT
      elseif gy1 - y < 12 and (x + y) % 4 == 0 then col = GLASS_DK end
      if (x - g.wx0 - 6) % 20 == 19 then col = FRAME end
      if y == gy0 + 11 then col = FRAME end
      dput(x, y, col)
    end
  end
  -- interieur devine : paillasses, un bras robotique orange
  for x = g.wx0 + 20, g.wx1 - 20 do
    if math.abs(x - g.dcx) > 40 and (x - g.wx0) % 20 ~= 19 then dput(x, gy1 - 8, FRAME); dput(x, gy1 - 7, GLASS_DK) end
  end
  local ax = g.wx1 - 70
  for k = 0, 9 do dput(ax + k // 2, gy1 - 9 - k, C("d9622b")); dput(ax + 1 + k // 2, gy1 - 9 - k, C("b04e22")) end
  for k = 0, 7 do dput(ax + 5 + k, gy1 - 19 + k // 3, C("d9622b")) end
  rect(ax - 2, gy1 - 9, ax + 3, gy1 - 7, C("3a3f44"))
  for _, rx in ipairs({ g.wx0 + 30, g.wx0 + 90, g.wx1 - 130 }) do
    for x = rx, rx + 5 do for y = gy0 + 14, gy0 + 17 do dput(x, y, WARM) end end
  end
  -- reflets en diagonale
  for _, gx in ipairs({ g.wx0 + 16, g.wx0 + 74, g.wx0 + 250, g.wx1 - 60 }) do
    for k = 0, 5 do dput(gx + k, gy0 + 20 - k, GLINT); dput(gx + k + 3, gy0 + 20 - k, GLINT) end
  end
  -- porte vitree double (portail du jeu), eclairee de l'interieur
  local dx0, dx1 = g.dcx - 12, g.dcx + 12
  local dy0 = g.ground - 32
  rect(dx0 - 1, dy0 - 1, dx1 + 1, g.ground, BOUT)
  rect(dx0, dy0, dx1, g.ground, FRAME)
  rect(dx0 + 2, dy0 + 2, g.dcx - 2, g.ground - 1, WARM)
  rect(g.dcx + 2, dy0 + 2, dx1 - 2, g.ground - 1, WARM)
  for y = dy0 + 2, g.ground - 1 do dput(g.dcx, y, FRAME_DK); dput(g.dcx - 1, y, FRAME); dput(g.dcx + 1, y, FRAME) end
  for x = dx0 + 2, dx1 - 2 do if x ~= g.dcx and math.abs(x - g.dcx) > 1 then dput(x, dy0 + 2, WARM_LT); dput(x, dy0 + 3, WARM_LT) end end
  rect(dx0 + 2, g.ground - 7, g.dcx - 2, g.ground - 1, WARM_DK)
  rect(g.dcx + 2, g.ground - 7, dx1 - 2, g.ground - 1, WARM_DK)
  for y = dy0 + 12, dy0 + 20 do dput(g.dcx - 4, y, STEEL[4]); dput(g.dcx + 4, y, STEEL[4]) end
  -- auvent de beton sur deux poteaux d'acier
  local cx0, cx1 = g.dcx - 28, g.dcx + 28
  local cy0 = dy0 - 9
  for x = cx0 + 3, cx1 + 3 do for y = dy0 - 3, dy0 - 1 do
    local v = decorCv:get(x, y)
    if v and v ~= BOUT then dput(x, y, darker(v)) end
  end end
  rect(cx0 - 1, cy0 - 1, cx1 + 1, cy0 + 6, BOUT)
  for x = cx0, cx1 do
    dput(x, cy0, st[4]); dput(x, cy0 + 1, st[4]); dput(x, cy0 + 2, st[3])
    dput(x, cy0 + 3, st[3]); dput(x, cy0 + 4, st[2]); dput(x, cy0 + 5, st[1])
  end
  for _, px0 in ipairs({ cx0 + 2, cx1 - 3 }) do
    for y = cy0 + 6, g.ground do dput(px0, y, STEEL[3]); dput(px0 + 1, y, STEEL[1]) end
    dput(px0 - 1, g.ground, BOUT); dput(px0 + 2, g.ground, BOUT)
  end
  -- marche et seuil
  rect(dx0 - 5, g.ground + 1, dx1 + 5, g.ground + 2, C("c9c5ba"))
  for x = dx0 - 6, dx1 + 6 do dput(x, g.ground + 3, BOUT) end
  dput(dx0 - 6, g.ground + 1, BOUT); dput(dx0 - 6, g.ground + 2, BOUT); dput(dx1 + 6, g.ground + 1, BOUT); dput(dx1 + 6, g.ground + 2, BOUT)
  -- enseigne : lettres blanches sur panneau anthracite, liseré jaune, pictogramme de bras robotique
  local k = 2
  local tw = textWidth(LABO_SIGN, k)
  local logoW = 18
  local pw = tw + logoW + 16
  local sx0 = g.dcx - pw // 2
  local sx1 = sx0 + pw - 1
  local sy0, sy1 = cy0 - 25, cy0 - 5
  rect(sx0 - 1, sy0 - 1, sx1 + 1, sy1 + 1, BOUT)
  rect(sx0, sy0, sx1, sy1, C("26313b"))
  for x = sx0, sx1 do dput(x, sy0, C("3a4855")); dput(x, sy1 - 2, C("e5c62b")); dput(x, sy1 - 1, C("c9a91f")); dput(x, sy1, C("1b232b")) end
  writeText(sx0 + 6 + logoW, sy0 + 5, LABO_SIGN, k, C("f4f1e8"), C("0f151b"))
  -- pictogramme : bras robotique jaune
  local lx, ly = sx0 + 6, sy0 + 3
  rect(lx + 1, ly + 12, lx + 9, ly + 13, C("e5c62b"))
  for kk = 0, 5 do dput(lx + 4, ly + 11 - kk, C("e5c62b")); dput(lx + 5, ly + 11 - kk, C("e5c62b")) end
  for kk = 0, 6 do dput(lx + 5 + kk, ly + 5 - kk // 2, C("e5c62b")); dput(lx + 5 + kk, ly + 6 - kk // 2, C("e5c62b")) end
  dput(lx + 12, ly + 3, C("e5c62b")); dput(lx + 13, ly + 4, C("e5c62b")); dput(lx + 12, ly + 5, C("e5c62b")); dput(lx + 13, ly + 2, C("e5c62b"))
  dput(lx + 4, ly + 5, C("f4f1e8")); dput(lx + 5, ly + 5, C("f4f1e8"))
  -- appui-velos contre la facade, deux velos
  local bx = g.wx1 - 40
  for j = 0, 3 do
    local x = bx + j * 8
    for y = g.ground - 12, g.ground do dput(x, y, STEEL[3]); dput(x + 5, y, STEEL[2]) end
    for xx = x, x + 5 do dput(xx, g.ground - 12, STEEL[4]) end
  end
  for vi, v in ipairs({ { bx + 2, C("2f7fb8") }, { bx + 18, C("c0463a") } }) do
    local vx, col = v[1], v[2]
    for _, wx in ipairs({ vx - 1, vx + 11 }) do
      for yy = -4, 4 do for xx = -4, 4 do
        local d = math.sqrt(xx * xx + yy * yy)
        if d > 3 and d <= 4.2 then dput(wx + xx, g.ground - 4 + yy, BOUT) end
      end end
    end
    for kk = 0, 12 do dput(vx - 1 + kk, g.ground - 4 - ((kk > 3 and kk < 9) and 3 or 0), col) end
    for kk = 0, 5 do dput(vx + 3 + kk // 2, g.ground - 5 - kk, col) end
    dput(vx + 4, g.ground - 11, BOUT); dput(vx + 5, g.ground - 11, BOUT); dput(vx + 6, g.ground - 11, BOUT)
    dput(vx + 10, g.ground - 10, BOUT); dput(vx + 11, g.ground - 10, BOUT)
  end
  outlineB(g)
  -- toit : groupes de ventilation, verriere, local technique, parabole, antenne
  local rx0, rx1, ry0, ry1 = g.wx0 + 12, g.wx1 - 12, g.roofTop + 14, g.top - 8
  skylight(rx0 + 60, ry0 + 20, 120, 16)
  hvac(rx0 + 4, ry0 + 4, 40, 14)
  hvac(rx0 + 4, ry0 + 40, 40, 14)
  hvac(rx1 - 70, ry1 - 26, 36, 12)
  -- local technique (edicule d'acces au toit)
  local ex0, ey0 = rx1 - 64, ry0 + 2
  roofShade(ex0 + 42, ey0 + 3, ex0 + 48, ey0 + 42)
  roofShade(ex0 + 3, ey0 + 40, ex0 + 48, ey0 + 44)
  rect(ex0 - 1, ey0 - 1, ex0 + 40, ey0 + 39, BOUT)
  rect(ex0, ey0, ex0 + 39, ey0 + 20, st[4]); rect(ex0, ey0 + 3, ex0 + 39, ey0 + 20, st[3])
  for y = ey0 + 21, ey0 + 38 do for x = ex0, ex0 + 39 do dput(x, y, ((x - ex0) % 40 == 39) and st[1] or st[2]) end end
  rect(ex0 + 24, ey0 + 24, ex0 + 33, ey0 + 38, STEEL[2]); dput(ex0 + 31, ey0 + 31, STEEL[4])
  mast(ex0 + 8, ey0 + 2, 26)
  dish(rx0 + 200, ry1 - 14)
  return g
end

-- AirBnb humide : petite maison enduite, toit de tuiles mousseux, gouttiere
-- qui deborde, coulures, remontees d'humidite, volets gonfles
local PLAST = { C("8f8878"), C("aba391"), C("c7bfae"), C("dcd5c5") }
local DAMP = { C("7e8068"), C("93957c"), C("a8a88e") }
local TILES = { C("4e2a22"), C("6e3a2c"), C("8a4a36"), C("a65e44") }
local MOSS = { C("3f5a2c"), C("5a7a36"), C("7a9a48"), C("9ab860") }
local SHUT, SHUT_DK, SHUT_LT = C("5e8c8a"), C("45696a"), C("7eaaa6")
local WATER, WATER_LT = C("9cc8dc"), C("cde8f2")
local function airbnb(b)
  local g = {}
  g.X0, g.X1 = b.x0 * T, (b.x1 + 1) * T - 1
  g.Y0, g.Y1 = b.y0 * T, (b.y1 + 1) * T - 1
  g.wx0, g.wx1 = g.X0 + 6, g.X1 - 6
  g.ground = g.Y1 - 2
  g.top = g.ground - 64
  g.dcx = b.doorCol * T + 16
  buildingShadow({ roofTop = g.Y0 - 8, wx0 = g.wx0, wx1 = g.wx1, ground = g.ground })
  -- murs
  for y = g.top, g.ground do
    for x = g.wx0, g.wx1 do
      local col = PLAST[3]
      if hash(x // 3, y // 3, 1100) < 0.05 then col = PLAST[2] end
      -- remontees d'humidite : bande sombre au bas du mur, bord irregulier
      local lim = g.ground - 10 - math.floor(vnoise(x, 0, 14, 1101) * 12)
      if y > lim then col = (y == lim + 1) and DAMP[1] or ((hash(x, y, 1111) < 0.14) and DAMP[1] or DAMP[2]) end
      -- algues vertes pres des coins
      if (x - g.wx0 < 16 or g.wx1 - x < 22) and y > g.ground - 30 and vnoise(x, y, 6, 1102) > 0.6 then col = MOSS[2] end
      dput(x, y, col)
    end
    dput(g.wx0, y, PLAST[4]); dput(g.wx1, y, PLAST[2]); dput(g.wx1 - 1, y, PLAST[2])
  end
  for x = g.wx0, g.wx1 do dput(x, g.top, PLAST[1]); dput(x, g.top + 1, PLAST[1]); dput(x, g.top + 2, PLAST[2]) end
  -- coulures sous la gouttiere
  for k = 0, 11 do
    local x = g.wx0 + 8 + math.floor(hash(k, 1, 1103) * (g.wx1 - g.wx0 - 16))
    local len = 8 + math.floor(hash(k, 2, 1104) * 22)
    for j = 0, len do dput(x + ((j // 7) % 2), g.top + 3 + j, (j < len - 4) and PLAST[1] or PLAST[2]) end
  end
  -- fenetres a volets gonfles (deux de chaque cote de la porte)
  local wins = { g.wx0 + 26, g.wx0 + 70, g.wx1 - 69, g.wx1 - 25 }
  for wi, cx in ipairs(wins) do
    local w, h, y0 = 16, 22, g.top + 14
    local x0, x1 = cx - w // 2, cx + w // 2 - 1
    rect(x0 - 1, y0 - 1, x1 + 1, y0 + h, BOUT)
    rect(x0, y0, x1, y0 + h - 1, C("d8d4c6"))
    for y = y0 + 1, y0 + h - 2 do for x = x0 + 1, x1 - 1 do
      local col = C("4a5a62")
      if y < y0 + 5 then col = C("a9c3c9") elseif y < y0 + 8 and (x + y) % 2 == 0 then col = C("a9c3c9") end
      dput(x, y, col)
    end end
    for y = y0 + 1, y0 + h - 2 do dput(cx, y, C("d8d4c6")) end
    for x = x0 + 1, x1 - 1 do dput(x, y0 + h // 2, C("d8d4c6")) end
    -- buee (gouttes)
    dput(x0 + 3, y0 + 10, C("a9c3c9")); dput(x1 - 3, y0 + 13, C("a9c3c9")); dput(x0 + 2, y0 + 15, C("8aa4ab"))
    -- appui et coulure verte dessous
    for x = x0 - 2, x1 + 2 do dput(x, y0 + h + 1, PLAST[4]); dput(x, y0 + h + 2, PLAST[1]) end
    for j = 0, 12 do dput(cx - 3, y0 + h + 3 + j, DAMP[1]); if j < 8 then dput(cx + 3, y0 + h + 3 + j, DAMP[2]) end end
    -- volets : bombes au milieu (bois gonfle d'humidite)
    for side = 0, 1 do
      local sx = (side == 0) and (x0 - 8) or (x1 + 2)
      local askew = (wi == 3 and side == 1)
      for y = y0 - 1, y0 + h do
        local t = (y - y0) / h
        local bulge = (t > 0.25 and t < 0.75) and 1 or 0
        local shift = askew and ((y - y0) // 8) or 0
        local xa, xb = sx - ((side == 0) and bulge or 0) + shift, sx + 5 + ((side == 1) and bulge or 0) + shift
        dput(xa - 1, y, BOUT); dput(xb + 1, y, BOUT)
        for x = xa, xb do
          local col = SHUT
          if x == xa then col = SHUT_LT elseif x == xb then col = SHUT_DK end
          if (y - y0) % 4 == 3 then col = SHUT_DK end
          if y > y0 + h - 5 and hash(x, y, 1105) < 0.5 then col = MOSS[2] end
          dput(x, y, col)
        end
      end
      local shift = askew and ((h + 1) // 8) or 0
      for x = sx - 1 + shift, sx + 6 + shift do dput(x, y0 - 2, BOUT); dput(x, y0 + h + 1, BOUT) end
    end
  end
  -- porte de bois gonflee, peinture vert-de-gris ecaillee
  local dx0, dx1 = g.dcx - 11, g.dcx + 10
  local dy0 = g.ground - 36
  rect(dx0 - 3, dy0 - 3, dx1 + 3, g.ground, BOUT)
  rect(dx0 - 2, dy0 - 2, dx1 + 2, g.ground, C("b8b0a0"))
  rect(dx0 - 1, dy0 - 1, dx1 + 1, g.ground, BOUT)
  local DW, DWD, DWL = C("5a7068"), C("435650"), C("728a80")
  for y = dy0, g.ground do for x = dx0, dx1 do
    local col = DW
    if (x - dx0) % 5 == 4 then col = DWD end
    if x == dx0 then col = DWL end
    if y > g.ground - 8 then col = ((x + y) % 3 == 0) and C("32403b") or DWD end
    if hash(x, y, 1106) < 0.03 then col = C("8a7a5a") end
    dput(x, y, col)
  end end
  dput(dx1 - 4, dy0 + 18, C("c9a02c")); dput(dx1 - 4, dy0 + 19, C("8a6a1c")); dput(dx1 - 3, dy0 + 18, C("c9a02c"))
  rect(dx0 + 4, dy0 + 5, dx1 - 4, dy0 + 11, C("4a5a62")); for x = dx0 + 4, dx1 - 4 do dput(x, dy0 + 5, C("a9c3c9")) end
  -- lampe faiblarde et paillasson detrempe
  rect(dx1 + 6, dy0 - 2, dx1 + 10, dy0 + 4, BOUT); rect(dx1 + 7, dy0 - 1, dx1 + 9, dy0 + 3, C("d9c27a"))
  rect(dx0 - 2, g.ground + 1, dx1 + 2, g.ground + 2, C("6a5a3a")); for x = dx0 - 3, dx1 + 3 do dput(x, g.ground + 3, BOUT) end
  dput(dx0 - 3, g.ground + 1, BOUT); dput(dx0 - 3, g.ground + 2, BOUT); dput(dx1 + 3, g.ground + 1, BOUT); dput(dx1 + 3, g.ground + 2, BOUT)
  -- champignons au pied du mur
  for _, m in ipairs({ { g.wx0 + 10, g.ground - 2 }, { g.wx0 + 13, g.ground - 1 }, { g.wx1 - 30, g.ground - 2 } }) do
    dput(m[1], m[2], C("e8dcc0")); dput(m[1] + 1, m[2], C("c9b08a")); dput(m[1], m[2] - 1, C("b0704a")); dput(m[1] + 1, m[2] - 1, C("8a5034")); dput(m[1] - 1, m[2] - 1, C("c98a5a"))
  end
  -- contour des murs
  for y = g.top, g.ground + 1 do dput(g.wx0 - 1, y, BOUT); dput(g.wx1 + 1, y, BOUT) end
  for x = g.wx0 - 1, g.wx1 + 1 do dput(x, g.ground + 1, BOUT) end
  -- toit a quatre pans : tuiles, mousse, faitage
  local eaveY, ridgeY = g.top - 1, g.Y0 - 16
  local ex0, ex1 = g.wx0 - 5, g.wx1 + 5
  local rx0, rx1 = ex0 + 17, ex1 - 17
  for y = ridgeY, eaveY do
    local t = (y - ridgeY) / (eaveY - ridgeY)
    local th = math.min(1, t / 0.35)
    local xl = math.floor(rx0 - (rx0 - ex0) * th + 0.5)
    local xr = math.floor(rx1 + (ex1 - rx1) * th + 0.5)
    local row = (y - ridgeY) // 5
    for x = xl, xr do
      local xx = (x + (row % 2) * 4) % 8
      local yy = (y - ridgeY) % 5
      local col = TILES[3]
      if yy == 4 then col = TILES[1] elseif yy == 0 then col = TILES[4] elseif xx == 0 then col = TILES[2] end
      if x - xl < 4 then col = (yy == 4) and TILES[2] or TILES[4] elseif xr - x < 5 then col = (yy == 4) and TILES[1] or TILES[2] end
      -- mousse en plaques, plus dense vers le bas et a l'est
      -- mousse : quelques coussins, plus serres au bas du toit (humidite)
      local mv = vnoise(x, y, 7, 1107) + math.max(0, t - 0.72) * 0.9
      if mv > 0.86 then col = (yy == 4) and MOSS[1] or ((hash(x, y, 1108) < 0.3) and MOSS[4] or MOSS[3])
      elseif mv > 0.82 and yy ~= 4 then col = MOSS[2]
      elseif yy == 3 and hash(x // 2, y, 1112) < 0.025 then col = MOSS[3] end
      if t < 0.12 and col == TILES[3] then col = TILES[4] end
      dput(x, y, col)
    end
    dput(xl - 1, y, BOUT); dput(xr + 1, y, BOUT)
  end
  for x = rx0 - 1, rx1 + 1 do dput(x, ridgeY - 1, BOUT); dput(x, ridgeY, TILES[4]); dput(x, ridgeY + 1, TILES[2]) end
  -- lignes d'aretier
  for y = ridgeY, eaveY do
    local t = (y - ridgeY) / (eaveY - ridgeY)
    local th = math.min(1, t / 0.35)
    if th < 1 then
      dput(math.floor(rx0 - (rx0 - ex0) * th + 0.5) + 4, y, TILES[1])
      dput(math.floor(rx1 + (ex1 - rx1) * th + 0.5) - 5, y, TILES[1])
    end
  end
  -- cheminee moussue
  local chx, chy = rx1 - 30, ridgeY + 6
  rect(chx - 1, chy - 14, chx + 12, chy + 8, BOUT)
  for y = chy - 13, chy + 7 do for x = chx, chx + 11 do
    local col = ((y - chy) % 4 == 0 or (x + ((y - chy) // 4 % 2) * 3) % 6 == 0) and PLAST[1] or PLAST[2]
    if x == chx then col = PLAST[3] end
    if y > chy + 2 then col = (hash(x, y, 1109) < 0.5) and MOSS[2] or MOSS[3] end
    dput(x, y, col)
  end end
  rect(chx - 1, chy - 16, chx + 12, chy - 14, PLAST[1])
  -- gouttiere affaissee qui deborde : filet d'eau et eclaboussures
  for x = ex0, ex1 do
    local sag = (x > g.dcx + 20 and x < g.dcx + 50) and 1 or 0
    dput(x, eaveY + 1 + sag, STEEL[3]); dput(x, eaveY + 2 + sag, STEEL[1]); dput(x, eaveY + 3 + sag, BOUT)
    if hash(x, 1, 1110) < 0.1 then dput(x, eaveY + 1 + sag, MOSS[3]) end
  end
  local ox = g.dcx + 36
  for y = eaveY + 4, g.ground do
    if (y % 7) < 5 then dput(ox, y, WATER); if (y % 7) < 2 then dput(ox + 1, y, WATER_LT) end end
  end
  dput(ox - 2, g.ground - 1, WATER_LT); dput(ox + 3, g.ground - 2, WATER_LT); dput(ox + 2, g.ground, WATER)
  -- descente d'eaux pluviales decrochee, qui fuit
  local dpx = g.wx1 - 6
  for y = eaveY + 3, g.ground - 20 do dput(dpx, y, STEEL[3]); dput(dpx + 1, y, STEEL[2]); dput(dpx - 1, y, BOUT); dput(dpx + 2, y, BOUT) end
  for y = g.ground - 12, g.ground do dput(dpx + 1, y, STEEL[3]); dput(dpx + 2, y, STEEL[2]); dput(dpx, y, BOUT); dput(dpx + 3, y, BOUT) end
  for y = g.ground - 19, g.ground - 13 do if y % 2 == 0 then dput(dpx, y, WATER) end end
  return g
end

-- ------------------------------------------------------------ arbres, haies
local LEAF = { C("2c6532"), C("3d8a3b"), C("59ab47"), C("8fd26b") }
local LEAF2 = { C("2f5e2a"), C("467f34"), C("6aa24a"), C("9ccc6a") }
local LEAF_LINE, LEAF_OUT = C("2a5a2f"), C("1b3d24")
local BARK = { C("3a2417"), C("5e3b22"), C("8a5a34"), C("a8743f") }
local function oak(tx, ty, scale, ramp)
  local bx, by = tx * T + 16, ty * T + 29
  local s = scale or 1.4
  shadowEllipse(bx + 9, by - 1, 19 * s, 6)
  for y = by - 22, by do
    local w = (y > by - 3) and 6 or ((y > by - 5) and 5 or 4)
    for x = bx - w, bx + w - 1 do
      local rel = (x - (bx - w)) / (2 * w - 1)
      local col = (rel < 0.3) and BARK[4] or ((rel < 0.7) and BARK[3] or BARK[2])
      if col == BARK[3] and hash(x, y // 3, 51) < 0.18 then col = BARK[2] end
      dput(x, y, col)
    end
    dput(bx - w - 1, y, BARK[1]); dput(bx + w, y, BARK[1])
  end
  for x = bx - 6, bx + 5 do dput(x, by + 1, BARK[1]) end
  local jitter = math.floor(hash(tx, ty, 50) * 3) - 1
  local list = {}
  for _, b in ipairs({
    { -4, -18, 8 }, { 7, -16, 8 }, { -12, -7, 9 }, { 12, -7, 9 }, { 0, -8, 14 },
    { -12, 4, 12 }, { 12, 4, 12 }, { 0, 8, 13 },
  }) do list[#list + 1] = { b[1] * s, b[2] * s, b[3] * s } end
  blobs(bx + jitter, by - 22 - 16 * s, list, ramp or LEAF, LEAF_LINE, LEAF_OUT, 60 + tx + ty)
end

local THUJA = { C("1b3f2a"), C("285a37"), C("3b7a45"), C("5f9e58") }
local THUJA_LINE, THUJA_OUT = C("214a31"), C("12301d")
local function hedgeGroup(cells, seed)
  local list = {}
  for _, c in ipairs(cells) do
    local tx, ty = c[1], c[2]
    local ox, oy = tx * T, ty * T
    for k, b in ipairs({ { 8, 5, 11 }, { 23, 3, 11 }, { 16, 10, 12 }, { 7, 19, 11 }, { 24, 18, 11 } }) do
      local jx = math.floor(hash(tx * 5 + k, ty, seed) * 5) - 2
      local jy = math.floor(hash(tx, ty * 5 + k, seed + 1) * 3) - 1
      local r = b[3] + math.floor(hash(tx + k, ty + k, seed + 2) * 5) - 2
      list[#list + 1] = { ox + b[1] + jx, oy + b[2] + jy, r }
    end
    local extra = math.floor(hash(tx, ty, seed + 7) * 3)
    for k = 1, extra do
      local ex = 4 + math.floor(hash(tx * 3 + k, ty, seed + 8) * 24)
      local ey = -1 + math.floor(hash(tx, ty * 3 + k, seed + 9) * 6)
      list[#list + 1] = { ox + ex, oy + ey, 7 + math.floor(hash(tx + k, ty * 2, seed + 10) * 4) }
    end
    shadowEllipse(ox + 20, oy + 29, 17, 4)
  end
  table.sort(list, function(a, b) if a[2] + a[3] ~= b[2] + b[3] then return a[2] + a[3] < b[2] + b[3] end return a[1] < b[1] end)
  blobs(0, 0, list, THUJA, THUJA_LINE, THUJA_OUT, seed)
  for _, c in ipairs(cells) do
    for k = 1, 9 do
      local fx = c[1] * T + math.floor(hash(c[1] * 9 + k, c[2], seed + 11) * 32)
      local fy = c[2] * T - 6 + math.floor(hash(c[1], c[2] * 9 + k, seed + 12) * 34)
      local v = decorCv:get(fx, fy)
      if v == THUJA[3] and decorCv:get(fx + 1, fy) == THUJA[3] and decorCv:get(fx, fy - 1) == THUJA[3] then
        dput(fx, fy, THUJA[4]); dput(fx + 1, fy - 1, THUJA[4])
      elseif v == THUJA[2] and decorCv:get(fx + 1, fy) == THUJA[2] and decorCv:get(fx, fy + 1) == THUJA[2] then
        dput(fx, fy, THUJA[1]); dput(fx + 1, fy, THUJA[1])
      end
    end
  end
end
-- cloture en panneaux rigides devant la haie du nord
local FENCE, FENCE_LT = C("3f4d45"), C("627368")
local function fenceNorth(x0, x1)
  for x = x0, x1 do
    dput(x, 20, FENCE_LT); dput(x, 21, FENCE)
    dput(x, 28, FENCE_LT); dput(x, 29, FENCE)
    if (x - x0) % 4 == 0 then for y = 18, 30 do dput(x, y, (y < 20) and FENCE_LT or FENCE) end end
    if (x - x0) % 64 == 0 then for y = 15, 31 do dput(x, y, BOUT); dput(x + 1, y, FENCE_LT); dput(x + 2, y, BOUT) end end
  end
end

-- barriere levante (bras rouge et blanc)
local RED, WHITE = C("d0463c"), C("f4f1e8")
local function barrierH(x0, x1, y, postX)
  -- poteau
  rect(postX - 1, y - 8, postX + 5, y + 10, BOUT)
  rect(postX, y - 7, postX + 4, y + 9, C("e0b43a")); for yy = y - 7, y + 9 do dput(postX + 4, yy, C("b08a24")) end
  rect(postX, y - 7, postX + 4, y - 6, C("f0d070"))
  -- bras
  for x = x0, x1 do
    local seg = ((x - x0) // 10) % 2
    dput(x, y - 1, BOUT); dput(x, y + 3, BOUT)
    for yy = y, y + 2 do dput(x, yy, (seg == 0) and RED or WHITE) end
    dput(x, y + 2, (seg == 0) and C("a8352e") or C("cfcac0"))
  end
  for yy = y - 1, y + 3 do dput(x0 - 1, yy, BOUT) end
  shadowRect(x0 + 2, y + 6, x1 + 2, y + 7)
end
local function barrierV(x, y0, y1, postY)
  rect(x - 3, postY - 1, x + 5, postY + 8, BOUT)
  rect(x - 2, postY, x + 4, postY + 7, C("e0b43a")); rect(x - 2, postY, x + 4, postY + 1, C("f0d070"))
  for y = y0, y1 do
    local seg = ((y - y0) // 10) % 2
    dput(x - 1, y, BOUT); dput(x + 3, y, BOUT)
    dput(x, y, (seg == 0) and RED or WHITE); dput(x + 1, y, (seg == 0) and RED or WHITE); dput(x + 2, y, (seg == 0) and C("a8352e") or C("cfcac0"))
  end
  for x2 = x - 1, x + 3 do dput(x2, y0 - 1, BOUT) end
  shadowRect(x + 4, y0 + 2, x + 6, y1 + 2)
end
-- guerite du gardien, a l'entree nord de la route
local function gatehouse()
  local x0, x1 = 166, 216
  local st = CONCS[3]
  shadowRect(x1 + 2, 4, x1 + 8, 31)
  rect(x0 - 1, 0, x1 + 1, 31, BOUT)
  rect(x0, 0, x1, 3, st[4]); for x = x0, x1 do dput(x, 4, st[1]) end
  rect(x0, 5, x1, 30, st[3]); for y = 5, 30 do dput(x0, y, st[4]); dput(x1, y, st[2]) end
  -- fenetre en bandeau, eclairee
  rect(x0 + 4, 8, x1 - 4, 19, FRAME_DK)
  rect(x0 + 5, 9, x1 - 5, 18, GLASS); rect(x0 + 5, 9, x1 - 5, 10, GLASS_LT)
  rect(x0 + 20, 12, x0 + 28, 18, WARM)
  dput(x0 + 8, 13, GLINT); dput(x0 + 9, 12, GLINT)
  for x = x0 + 3, x1 - 3 do dput(x, 21, st[4]); dput(x, 22, st[1]) end
  rect(x0, 26, x1, 30, st[2])
end
-- portillon pieton dans la haie de l'ouest
local function footGate(ty)
  local y0 = ty * T
  for _, py in ipairs({ y0 + 1, y0 + 24 }) do
    rect(9, py - 8, 22, py + 6, BOUT)
    rect(10, py - 7, 21, py - 3, CONCS[3][4]); rect(10, py - 2, 21, py + 5, CONCS[3][2])
  end
  for y = y0 + 7, y0 + 22 do
    dput(14, y, FENCE); dput(15, y, FENCE_LT); dput(13, y, BOUT); dput(16, y, BOUT)
  end
  for y = y0 + 7, y0 + 22, 3 do dput(12, y, FENCE); dput(17, y, FENCE) end
  shadowRect(17, y0 + 8, 20, y0 + 24)
end

-- ------------------------------------------------------------ table de pique-nique
-- Placeholder Tile.PicnicTable = #a8763e : teinte de base des planches (le
-- test de fumee la tape), nulle part ailleurs sur la carte.
local WOOD = { C("5e3b1f"), C("86592c"), C("a8763e"), C("c4904f"), C("d6a563") }
local function picnicTable()
  local cx = 33 * T + 16          -- 1072
  local yT = 14 * T + 2           -- 450 : haut du plateau
  shadowEllipse(cx + 5, yT + 22, 25, 6)
  -- banc du fond (nord), separe du plateau par une fente ou l'on voit le sol
  rect(cx - 18, yT - 9, cx + 17, yT - 5, BOUT)
  for x = cx - 17, cx + 16 do dput(x, yT - 8, WOOD[5]); dput(x, yT - 7, WOOD[4]); dput(x, yT - 6, WOOD[2]) end
  for _, lx in ipairs({ cx - 14, cx + 12 }) do dput(lx, yT - 4, WOOD[1]); dput(lx + 1, yT - 4, WOOD[1]); dput(lx, yT - 3, WOOD[1]); dput(lx + 1, yT - 3, WOOD[1]) end
  -- pieds en A (de chaque cote), sous le plateau, vus entre le plateau et le banc de devant
  for _, lx in ipairs({ cx - 13, cx + 10 }) do
    for k = 0, 11 do
      local y = yT + 13 + k
      dput(lx - k // 3 - 1, y, BOUT); dput(lx - k // 3, y, WOOD[3]); dput(lx + 1 - k // 3, y, WOOD[2])
      dput(lx + 2 + k // 3, y, WOOD[2]); dput(lx + 3 + k // 3, y, WOOD[1]); dput(lx + 4 + k // 3, y, BOUT)
    end
  end
  -- plateau : trois planches dans la longueur, fentes sombres, chant avant
  rect(cx - 21, yT - 1, cx + 20, yT + 13, BOUT)
  for y = yT, yT + 10 do
    local r = (y - yT) % 4
    for x = cx - 20, cx + 19 do
      local col = WOOD[3]
      if r == 3 then col = WOOD[1] elseif r == 0 then col = WOOD[4] end
      if x == cx - 20 and r ~= 3 then col = WOOD[5] elseif x >= cx + 18 and r ~= 3 then col = WOOD[2] end
      if r == 2 and hash(x, y, 1200) < 0.07 then col = WOOD[2] end
      dput(x, y, col)
    end
  end
  for x = cx - 20, cx + 19 do dput(x, yT + 11, WOOD[2]); dput(x, yT + 12, WOOD[1]) end
  -- banc de devant (sud), plus bas que le plateau
  rect(cx - 19, yT + 16, cx + 18, yT + 21, BOUT)
  for x = cx - 18, cx + 17 do
    dput(x, yT + 17, WOOD[5]); dput(x, yT + 18, WOOD[4])
    dput(x, yT + 19, WOOD[2]); dput(x, yT + 20, WOOD[1])
  end
  for _, lx in ipairs({ cx - 16, cx + 14 }) do
    for y = yT + 22, yT + 25 do dput(lx, y, WOOD[2]); dput(lx + 1, y, WOOD[1]); dput(lx - 1, y, BOUT); dput(lx + 2, y, BOUT) end
  end
end

-- ------------------------------------------------------------ decors tapables
-- Trois des quatre decors tapables de Game.ts::tapDlrDecor (zones dans
-- Dlr.ts::DLR_DECORS) : peints DANS leur zone, sur des cases praticables
-- (rien n'est bloque, la grille ne change pas). Chacun a une teinte qui
-- n'existe nulle part ailleurs sur la carte (controle plus bas, et
-- scripts/smoke_dlr_decor.mjs la cherche dans la zone).
local DECOR_ZONES = {
  antenne = { 336, 240, 400, 304, C("c8ccd0") },   -- tuile (11,8) : cuvette de la parabole
  velos = { 272, 624, 400, 688, C("3a8a9a") },     -- tuiles (9..11,20) : cadres des velos
  borne = { 144, 304, 208, 368, C("2f5f7a") },     -- tuile (5,10) : colonne de la borne
}
-- Antenne-relais : « une grande parabole grise, tournee vers le ciel » sur
-- un mat en treillis, deux petits panneaux, balise rouge
local function antenna()
  local cx, base = 368, 292
  local DISH = DECOR_ZONES.antenne[5]
  shadowEllipse(cx + 10, base + 2, 18, 5)
  -- dalle de beton
  rect(cx - 15, base - 4, cx + 14, base + 3, BOUT)
  rect(cx - 14, base - 3, cx + 13, base + 2, CONCS[2][3]); rect(cx - 14, base - 3, cx + 13, base - 3, CONCS[2][4])
  for x = cx - 14, cx + 13 do dput(x, base + 2, CONCS[2][2]) end
  -- mat en treillis (pieds ecartes en bas), croisillons
  local top = base - 30
  for y = top, base - 3 do
    local t = (y - top) / (base - 3 - top)
    local hw = math.floor(3 + t * 4 + 0.5)
    dput(cx - hw - 1, y, BOUT); dput(cx - hw, y, STEEL[4]); dput(cx + hw, y, STEEL[2]); dput(cx + hw + 1, y, BOUT)
    local k = (y - top) % 8
    local u = math.floor(k / 8 * (2 * hw) + 0.5)
    if hw > 0 then dput(cx - hw + u, y, STEEL[3]); dput(cx + hw - u, y, STEEL[2]) end
    if k == 0 then for x = cx - hw, cx + hw do dput(x, y, STEEL[3]) end end
  end
  -- deux panneaux d'antenne de part et d'autre du mat
  for _, s in ipairs({ -1, 1 }) do
    local px0 = (s < 0) and (cx - 12) or (cx + 8)
    rect(px0 - 1, top + 5, px0 + 4, top + 16, BOUT)
    rect(px0, top + 6, px0 + 3, top + 15, STEEL[4]); rect(px0 + 3, top + 6, px0 + 3, top + 15, STEEL[3])
  end
  -- parabole : grande cuvette vue du dessus en biais, tournee vers le ciel
  local dx0, dy0, rx, ry = cx - 2, top - 8, 18, 10
  for y = dy0 - ry - 1, dy0 + ry + 1 do for x = dx0 - rx - 1, dx0 + rx + 1 do
    local d = ((x + 0.5 - dx0) / rx) ^ 2 + ((y + 0.5 - dy0) / ry) ^ 2
    if d <= 1 then
      -- cuvette : la paroi du haut-gauche (dos a la lumiere) est dans l'ombre,
      -- celle du bas-droite, tournee vers la lumiere, est claire
      local col = DISH
      local di = ((x + 0.5 - dx0 - 3) / (rx * 0.86)) ^ 2 + ((y + 0.5 - dy0 - 2) / (ry * 0.8)) ^ 2
      if d > 0.86 then col = (x > dx0 or y > dy0 + 3) and STEEL[3] or C("e2e4e6")        -- levre
      elseif di > 1 then col = STEEL[3]                                                  -- paroi a l'ombre
      elseif di > 0.55 and (x > dx0 + 2 or y > dy0 + 2) then col = C("e2e4e6") end       -- paroi eclairee
      dput(x, y, col)
    elseif d <= 1.28 then dput(x, y, BOUT) end
  end end
  -- bras et source au foyer, balise rouge
  for k = 0, 7 do dput(dx0 + 4 - k // 2, dy0 - k, STEEL[1]) end
  rect(dx0, dy0 - 10, dx0 + 2, dy0 - 8, STEEL[1]); dput(dx0 + 1, dy0 - 11, C("d9423a"))
  -- pied de la parabole sur le mat
  rect(cx - 2, dy0 + ry, cx + 1, top + 1, STEEL[1])
end
-- Abri a velos devant le bloc de l'ouest : toit sur poteaux, rail, quatre
-- velos identiques, lecteur de badge a diode verte
local function bikeShelter()
  local x0, x1 = 280, 392
  local FR = DECOR_ZONES.velos[5]
  local FR_LT, FR_DK = C("5aaabb"), C("2a6a78")
  local TYRE = C("30353c")
  shadowRect(x0 + 2, 642, x1 + 4, 651)
  -- toit en tole (bande vue de face), bordure sombre
  rect(x0 - 1, 629, x1 + 1, 641, BOUT)
  for y = 630, 640 do for x = x0, x1 do
    local col = ((x - x0) % 8 == 0) and STEEL[2] or STEEL[3]
    if y <= 631 then col = STEEL[4] elseif y >= 639 then col = STEEL[1] end
    dput(x, y, col)
  end end
  -- poteaux
  for _, px0 in ipairs({ x0 + 1, x1 - 3 }) do
    for y = 642, 668 do dput(px0 - 1, y, BOUT); dput(px0, y, STEEL[3]); dput(px0 + 1, y, STEEL[1]); dput(px0 + 2, y, BOUT) end
  end
  -- rail au sol
  for x = x0 + 4, x1 - 5 do dput(x, 667, STEEL[2]); dput(x, 668, STEEL[1]) end
  -- velos identiques, de profil
  local function wheel(wx, wy)
    for y = wy - 5, wy + 5 do for x = wx - 5, wx + 5 do
      local d = math.sqrt((x + 0.5 - wx - 0.5) ^ 2 + (y + 0.5 - wy - 0.5) ^ 2)
      if d <= 5.2 and d >= 3.6 then dput(x, y, TYRE) elseif d < 3.6 and d >= 2.8 then dput(x, y, STEEL[4]) end
    end end
    dput(wx, wy, STEEL[2])
  end
  for k = 0, 3 do
    local bx = x0 + 12 + k * 25
    wheel(bx + 4, 661); wheel(bx + 17, 661)
    -- cadre
    for i = 0, 7 do dput(bx + 8 + i, 653, FR_LT); dput(bx + 8 + i, 654, FR) end                      -- tube horizontal
    for i = 0, 7 do dput(bx + 8 + i // 4, 654 + i, FR) end                                            -- tube de selle
    for i = 0, 6 do dput(bx + 15 - i // 2 * 1 - i // 3, 655 + i, FR_DK) end                          -- tube oblique
    for i = 4, 10 do dput(bx + i, 661, FR_DK) end                                                     -- base
    for i = 0, 7 do dput(bx + 16 + i // 4, 654 + i, FR) end                                           -- fourche
    rect(bx + 6, 651, bx + 9, 652, BOUT)                                                              -- selle
    rect(bx + 15, 650, bx + 18, 651, STEEL[1])                                                        -- guidon
    dput(bx + 11, 660, STEEL[1]); dput(bx + 12, 660, STEEL[1])                                        -- pedalier
  end
  -- lecteur de badge (petite borne, ecran, diode verte qui clignote)
  local rx0 = x1 + 1
  for y = 652, 668 do dput(rx0 + 2, y, STEEL[1]); dput(rx0 + 3, y, STEEL[2]) end
  rect(rx0 - 1, 643, rx0 + 6, 653, BOUT)
  rect(rx0, 644, rx0 + 5, 652, STEEL[3]); rect(rx0, 644, rx0 + 5, 644, STEEL[4])
  rect(rx0 + 1, 646, rx0 + 4, 648, GLASS_DK); dput(rx0 + 1, 646, GLASS_LT)
  dput(rx0 + 2, 650, C("6ad04a")); dput(rx0 + 3, 650, C("6ad04a"))
end
-- Borne de recharge des chariots autonomes au bord de la route : colonne,
-- ecran, eclair, gros cable qui pend et traine dans l'herbe ; place de
-- recharge marquee sur la chaussee (a plat)
local function chargerPost()
  -- place de recharge peinte sur l'enrobe (a plat), le long du trottoir
  for y = 312, 358 do
    for x = 124, 152 do
      local edge = (y == 312 or y == 313 or y == 357 or y == 358 or x == 124 or x == 125)
      if edge then sput(x, y, (y == 313 or y == 358 or x == 125) and P.paintSh or P.paint, ZR) end
    end
  end
  -- eclair peint au milieu de la place
  local BOLT = { { 140, 322 }, { 139, 324 }, { 138, 326 }, { 137, 328 }, { 136, 330 }, { 137, 331 }, { 138, 331 }, { 139, 331 }, { 140, 331 },
    { 139, 333 }, { 138, 335 }, { 137, 337 }, { 136, 339 } }
  for _, b in ipairs(BOLT) do sput(b[1], b[2], P.paint, ZR); sput(b[1] + 1, b[2], P.paint, ZR); sput(b[1], b[2] + 1, P.paint, ZR); sput(b[1] + 1, b[2] + 1, P.paint, ZR) end
  local cx = 178
  local BODY = DECOR_ZONES.borne[5]
  local BODY_LT, BODY_DK = C("4a7fa0"), C("23485c")
  shadowEllipse(cx + 8, 351, 14, 4)
  -- socle
  rect(cx - 11, 343, cx + 10, 352, BOUT)
  rect(cx - 10, 344, cx + 9, 351, CONCS[2][3]); for x = cx - 10, cx + 9 do dput(x, 344, CONCS[2][4]); dput(x, 351, CONCS[2][2]) end
  -- colonne
  rect(cx - 7, 309, cx + 6, 345, BOUT)
  for y = 310, 344 do for x = cx - 6, cx + 5 do
    local col = BODY
    if x <= cx - 5 then col = BODY_LT elseif x >= cx + 4 then col = BODY_DK end
    if y <= 311 then col = BODY_LT end
    dput(x, y, col)
  end end
  dput(cx - 7, 309, nil); dput(cx + 6, 309, nil)
  -- ecran et diode verte
  rect(cx - 4, 314, cx + 3, 321, BOUT)
  rect(cx - 3, 315, cx + 2, 320, GLASS); rect(cx - 3, 315, cx + 2, 315, GLASS_LT)
  for x = cx - 2, cx + 1 do dput(x, 318, C("6ad04a")) end
  -- eclair jaune
  for _, b in ipairs({ { 1, 325 }, { 0, 326 }, { -1, 327 }, { 0, 327 }, { 1, 327 }, { 0, 328 }, { -1, 329 } }) do dput(cx + b[1], b[2], P.yel) end
  -- prise et gros cable qui pend puis traine dans l'herbe jusqu'a la fiche
  rect(cx + 6, 330, cx + 8, 333, STEEL[1])
  local CABLE, CABLE_LT = C("30353c"), C("50565e")
  local pts = {}
  for y = 333, 349 do pts[#pts + 1] = { cx + 9 + math.floor(math.sin((y - 333) / 5) * 2 + 0.5), y } end
  for x = cx + 10, cx + 24 do pts[#pts + 1] = { x, 350 - math.floor(math.sin((x - cx - 10) / 4) * 2 + 0.5) } end
  for _, q in ipairs(pts) do dput(q[1], q[2], CABLE); dput(q[1] + 1, q[2], CABLE_LT) end
  -- fiche posee dans l'herbe
  rect(cx + 24, 346, cx + 29, 351, BOUT); rect(cx + 25, 347, cx + 28, 350, STEEL[3]); dput(cx + 25, 347, STEEL[4])
end

-- ------------------------------------------------------------ assemblage
local objs = {}
local function add(y, f) objs[#objs + 1] = { y = y, f = f } end
local boxes = {}
local function addBuilding(b, fn)
  add((b.y1 + 1) * T, function()
    track = { 1e9, 1e9, -1e9, -1e9 }
    local g = AV.obj(b.id, (b.y1 + 1) * T, function() return fn(b) end)
    boxes[b.id] = { g = g, box = track, b = b }
    track = nil
  end)
end
local DSTYLE = {
  { floors = 2, wallH = 92, style = "ribbon", roof = "green", conc = 1 },
  { floors = 2, wallH = 100, style = "clad", roof = "shed", conc = 2 },
  { floors = 3, wallH = 104, style = "punched", roof = "solar", conc = 3 },
  { floors = 2, wallH = 84, style = "fins", roof = "gravel", conc = 1 },
  { floors = 2, wallH = 94, style = "clad", roof = "duct", conc = 2 },
  { floors = 2, wallH = 80, style = "punched", roof = "green", conc = 3 },
  { floors = 2, wallH = 92, style = "ribbon", roof = "solar", conc = 2 },
}
for k, b in ipairs(DECOR) do
  b.id = "decor" .. k
  addBuilding(b, function(bb) return decorBuilding(bb, DSTYLE[k]) end)
end
addBuilding(BUILDINGS[1], labo)
addBuilding(BUILDINGS[2], airbnb)
for k, tr in ipairs(TREES) do
  local s = (tr[1] == 6) and 1.2 or (1.25 + hash(k, 1, 1300) * 0.25)
  local ramp = (k % 3 == 0) and LEAF2 or LEAF
  add(tr[2] * T + 29, function() AV.obj("chene" .. k, (tr[2] + 1) * T, function() oak(tr[1], tr[2], s, ramp) end) end)
end
add(14 * T + 31, picnicTable)
-- decors tapables hauts, sur cases praticables : yb = leur ligne de pied (pas une case)
add(8 * T + 30, function() AV.obj("antenne", 296, antenna) end)
add(20 * T + 31, function() AV.obj("abri a velos", 669, bikeShelter) end)
add(10 * T + 31, function() AV.obj("borne", 353, chargerPost) end)
-- pourtour : haies de thuyas (cases de mur), guerite, barrieres, portillons
local function seg(cells, seed, base) add(base, function() hedgeGroup(cells, seed) end) end
do
  local north = {}
  for tx = 7, TW - 1 do north[#north + 1] = { tx, 0 } end
  seg(north, 1400, 31)
  add(31.5, function() fenceNorth(7 * T, (TW - 1) * T - 2) end)
  add(31.2, gatehouse)
  local west = {}
  for ty = 0, TH - 1 do
    if ty ~= 13 and ty ~= 34 then west[#west + 1] = { 0, ty } end
  end
  local runs, cur = {}, {}
  for _, c in ipairs(west) do
    if #cur > 0 and c[2] ~= cur[#cur][2] + 1 then runs[#runs + 1] = cur; cur = {} end
    cur[#cur + 1] = c
  end
  runs[#runs + 1] = cur
  for ri, r in ipairs(runs) do seg(r, 1410 + ri, r[#r][2] * T + 31) end
  local east = {}
  for ty = 0, TH - 1 do if ty < 39 or ty > 41 then east[#east + 1] = { TW - 1, ty } end end
  local e1, e2 = {}, {}
  for _, c in ipairs(east) do if c[2] < 39 then e1[#e1 + 1] = c else e2[#e2 + 1] = c end end
  seg(e1, 1420, 38 * T + 31); seg(e2, 1421, 43 * T + 31)
  local south = {}
  for tx = 5, TW - 2 do south[#south + 1] = { tx, TH - 1 } end
  seg(south, 1430, H - 1)
  add(31.8, function() barrierH(36, 158, 16, 160) end)
  add(H - 0.5, function() barrierH(36, 158, H - 18, 160) end)
  add(42 * T, function() barrierV(TW * T - 22, 39 * T + 4, 42 * T - 6, 42 * T - 3) end)
  add(13 * T + 31, function() footGate(13) end)
  add(34 * T + 31, function() footGate(34) end)
end
table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end

-- ombres portees (tables de teintes calculees, palette fermee)
local solCv = px.canvas(W, H)
solCv.p = sol
local SHADE = {}
for _, c in pairs(sol) do if not SHADE[c] then SHADE[c] = darker(c) end end
px.applyShadow(solCv, shadow, SHADE)

-- ------------------------------------------------------------ controles
do
  local errs = {}
  local isB = {}
  for _, b in ipairs(BUILDINGS) do for ty = b.y0, b.y1 do for tx = b.x0, b.x1 do isB[ty * TW + tx] = true end end end
  for _, b in ipairs(DECOR) do for ty = b.y0, b.y1 do for tx = b.x0, b.x1 do isB[ty * TW + tx] = true end end end
  for ty = 0, TH - 1 do
    for tx = 0, TW - 1 do
      local t = tiles[ty * TW + tx]
      local border = (tx == 0 or ty == 0 or tx == TW - 1 or ty == TH - 1)
      if border then
        local n = 0
        for y = ty * T, ty * T + 31 do for x = tx * T, tx * T + 31 do if decorCv:get(x, y) then n = n + 1 end end end
        local gateCell = (ty == 0 or ty == TH - 1) and tx >= 1 and tx <= 4 or (tx == 0 and (ty == 13 or ty == 34)) or (tx == TW - 1 and ty >= 39 and ty <= 41)
        local need = gateCell and 60 or 500
        if n < need then errs[#errs + 1] = string.format("(%d,%d) pourtour presque vide (%d px)", tx, ty, n) end
      elseif t == Tree or t == PicnicTable or isB[ty * TW + tx] then
        local pts = { { 16, 20 } }
        if t == PicnicTable then pts = { { 16, 8 }, { 16, 20 } }
        elseif t ~= Tree then pts = { { 8, 8 }, { 24, 8 }, { 8, 24 }, { 24, 24 }, { 16, 16 } } end
        for _, p in ipairs(pts) do
          local x, y = tx * T + p[1], ty * T + p[2]
          if not decorCv:get(x, y) then errs[#errs + 1] = string.format("(%d,%d) case solide sans objet en (%d,%d)", tx, ty, x, y); break end
        end
      elseif t ~= Tree and (t == ConcreteWall or t == DoorClosed) then
        errs[#errs + 1] = string.format("(%d,%d) mur inattendu", tx, ty)
      end
    end
  end
  for id, bx in pairs(boxes) do
    local b = bx.b
    local x0, x1, y1 = b.x0 * T, (b.x1 + 1) * T - 1, (b.y1 + 1) * T - 1
    if bx.box[1] < x0 - 6 or bx.box[3] > x1 + 6 or bx.box[4] > y1 + 5 then
      errs[#errs + 1] = string.format("%s deborde de ses cases : x %d..%d (cases %d..%d), bas %d (cases %d)", id, bx.box[1], bx.box[3], x0, x1, bx.box[4], y1)
    end
  end
  local WALLS = {}
  for _, st in ipairs(CONCS) do for _, c in ipairs(st) do WALLS[c] = true end end
  for _, c in ipairs(PLAST) do WALLS[c] = true end
  for _, c in ipairs(DAMP) do WALLS[c] = true end
  for _, b in ipairs(BUILDINGS) do
    local g = boxes[b.id].g
    local v = decorCv:get(g.dcx, g.ground - 6)
    if not v or WALLS[v] then errs[#errs + 1] = b.id .. " : porte absente de sa case" end
    if g.dcx // T ~= b.doorCol or (g.ground - 6) // T ~= b.y1 then errs[#errs + 1] = b.id .. " : porte hors de sa case" end
  end
  for y = 38 * T, 39 * T - 1 do
    for x = 54 * T, 55 * T - 1 do
      if decorCv:get(x, y) then errs[#errs + 1] = string.format("case du bus (54,38) encombree en (%d,%d)", x, y); break end
    end
    if #errs > 0 then break end
  end
  if #errs > 0 then error("carte non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
  print("[ok] obstacles, batiments, portes et pourtour alignes sur la grille, case du bus libre")
end

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_dlr", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})

-- teintes reservees par les tests de fumee
do
  local forbid = { [C("d5dadd")] = "Kehrbot", [C("f2f2ee")] = "Christof", [C("e0a92b")] = "Chariot fou", [C("9aa0a6")] = "carte du monde", [C("f7eecb")] = "carte du monde" }
  local table_c = C("a8763e")
  local counts, ncol, errs = {}, 0, {}
  for y = 0, H - 1 do for x = 0, W - 1 do
    local v = flat:getPixel(x, y)
    if not counts[v] then counts[v] = true; ncol = ncol + 1 end
    if forbid[v] then errs[#errs + 1] = string.format("teinte reservee (%s) en (%d,%d)", forbid[v], x, y); if #errs > 5 then break end end
    if v == table_c and (x < 33 * T - 8 or x > 34 * T + 8 or y < 14 * T - 8 or y > 15 * T + 8) then errs[#errs + 1] = string.format("#a8763e hors de la table en (%d,%d)", x, y); if #errs > 5 then break end end
  end if #errs > 5 then break end end
  -- decors tapables : leur teinte propre est dans leur zone, et nulle part ailleurs
  for id, z in pairs(DECOR_ZONES) do
    local inside, outside = 0, 0
    for y = 0, H - 1 do for x = 0, W - 1 do
      if flat:getPixel(x, y) == z[5] then
        if x >= z[1] and x < z[3] and y >= z[2] and y < z[4] then inside = inside + 1 else outside = outside + 1 end
      end
    end end
    if inside < 30 or outside > 0 then errs[#errs + 1] = string.format("decor %s : %d px de sa teinte dans la zone, %d dehors", id, inside, outside) end
  end
  if #errs > 0 then error(table.concat(errs, " ; "), 0) end
  print(string.format("[ok] map_dlr : %dx%d, %d couleurs, 2 calques (sol, decor), teintes des tests respectees", W, H, ncol))
  -- avant-plan : portes, case du bus (prop_bus 32x56) et table de pique-nique
  -- (prop_pique_nique_cle pose dessus par le moteur) jamais couvertes
  for _, b in ipairs(BUILDINGS) do local yb, cx = (b.y1 + 1) * T, boxes[b.id].g.dcx; AV.exclude("porte " .. b.id, cx - 28, yb - 48, cx + 28, yb - 1) end
  AV.exclude("bus", 54 * T, 39 * T - 56, 55 * T - 1, 39 * T - 1)
  AV.exclude("table de pique-nique", 33 * T - 8, 14 * T - 24, 34 * T + 7, 15 * T - 1)
  AV.export(out, "map_dlr_avant", { map = "dlr", fond = out .. "/map_dlr.png", forbid = forbid })
end

local prev = app.params.preview or out
px.zoom(prev .. "/map_dlr_labo_x3.png", flat, 3, 720, 150, 500, 420)
px.zoom(prev .. "/map_dlr_airbnb_x3.png", flat, 3, 1420, 150, 340, 300)
px.zoom(prev .. "/map_dlr_table_x6.png", flat, 6, 1030, 420, 90, 70)
px.zoom(prev .. "/map_dlr_route_nord_x3.png", flat, 3, 0, 0, 420, 320)
px.zoom(prev .. "/map_dlr_route_centre_x3.png", flat, 3, 0, 980, 420, 300)
px.zoom(prev .. "/map_dlr_bus_x3.png", flat, 3, 1280, 1080, 640, 328)
px.zoom(prev .. "/map_dlr_ouest_x3.png", flat, 3, 250, 400, 400, 330)
px.zoom(prev .. "/map_dlr_hall_x3.png", flat, 3, 1240, 440, 420, 260)
px.zoom(prev .. "/map_dlr_x1.png", flat, 1, 0, 0, W, H)
px.zoom(prev .. "/map_dlr_antenne_x4.png", flat, 4, 300, 170, 150, 150)
px.zoom(prev .. "/map_dlr_velos_x4.png", flat, 4, 250, 560, 180, 150)
px.zoom(prev .. "/map_dlr_borne_x4.png", flat, 4, 100, 250, 150, 150)
end)
