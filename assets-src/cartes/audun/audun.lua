-- @livrable
-- Audun-le-Tiche (Lorraine), sixieme carte de PoulpetteAdventure, en vrai
-- pixel art.
--
--   .\assets-src\build.ps1 -Filtre audun
--   (ou : .\ase.ps1 lua assets-src\cartes\audun\audun.lua --out assets-src\cartes\audun\build)
--
-- 1536x1152 : 48x36 cases de 32, 1 pixel = 1 unite monde. Creation originale
-- d'apres GAME_DESIGN.md (section 4) : « ville-village ancien, post-ere
-- miniere. Il ne fait pas beau. » Pave gris mouille et trottoirs, terre
-- rougeatre de l'ancien carreau de mine (la « minette ») traversee par une
-- vieille voie, verger de mirabelliers sous l'herbe humide, petites maisons
-- de brique et d'enduit sous des toits de tuiles, un chevalement rouille en
-- decor, flaques. Gris et un peu maussade mais jamais menacant : les
-- fenetres et les lanternes eclairent chaud.
--
-- La grille est recalculee exactement comme Audun.ts / GameMap.ts (lecture
-- seule du jeu), puis comparee case par case a grille_audun.json, exportee du
-- jeu par :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts audun > assets-src/cartes/audun/grille_audun.json"
-- (a refaire si Audun.ts change). Au moindre ecart, le build echoue.
--
-- Sorties : map_audun.png (le fond) et l'avant-plan 2.5D map_audun_avant.png
-- + .json (cartes/avant.lua : cimes et toits au-dessus de yb - 32), copies a
-- la main dans public/assets/.
--
-- Ce qui n'est PAS peint (le moteur le pose) : l'arret de bus (prop_bus, case
-- 45,24 laissee libre), les monstres. Les teintes des sprites que les tests
-- de fumee comptent a l'ecran (Guepe #e8b92b, Droguee #d62828 / #e8dcc0...)
-- n'apparaissent nulle part sur la carte : controle a la fin du script.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local TW, TH, T = 48, 36, 32
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille
local Grass, Bus, Pavement, Road, RedEarth, Mirabellier, BrickWall, DoorDernierApp, DoorCarrefour, DoorRoom =
  2, 38, 39, 50, 65, 66, 67, 68, 69, 85
local tiles = {}
local function get(x, y)
  if x < 0 or y < 0 or x >= TW or y >= TH then return BrickWall end
  return tiles[y * TW + x]
end
local function set(x, y, t)
  if x < 0 or y < 0 or x >= TW or y >= TH then return end
  tiles[y * TW + x] = t
end
local function fillRect(x0, y0, x1, y1, t) for y = y0, y1 do for x = x0, x1 do set(x, y, t) end end end
fillRect(0, 0, TW - 1, TH - 1, Pavement)
for x = 0, TW - 1 do set(x, 0, BrickWall); set(x, TH - 1, BrickWall) end
for y = 0, TH - 1 do set(0, y, BrickWall); set(TW - 1, y, BrickWall) end
fillRect(1, 1, 14, 14, Grass)
local MIRABELLIERS = { { 4, 4 }, { 9, 4 }, { 4, 9 }, { 9, 9 }, { 12, 8 }, { 12, 12 }, { 2, 12 } }
for _, m in ipairs(MIRABELLIERS) do set(m[1], m[2], Mirabellier) end
fillRect(1, 21, 18, 34, RedEarth)
fillRect(1, 15, 3, 20, RedEarth)
fillRect(16, 2, 46, 3, Road)
local BUILDINGS = {
  { id = "dernier", x0 = 20, y0 = 12, x1 = 28, y1 = 17, door = DoorDernierApp },
  { id = "carrefour", x0 = 36, y0 = 5, x1 = 45, y1 = 10, door = DoorCarrefour },
  -- boulangerie « O PÉTRIN D'AUDUN » (facultative) : porte Tile.DoorRoom (42,18)
  { id = "boulangerie", x0 = 40, y0 = 14, x1 = 45, y1 = 18, door = DoorRoom },
}
for _, b in ipairs(BUILDINGS) do
  fillRect(b.x0, b.y0, b.x1, b.y1, BrickWall)
  b.doorCol = (b.x0 + b.x1) // 2
  set(b.doorCol, b.y1, b.door)
end
local DECOR = {
  { x0 = 4, y0 = 16, x1 = 10, y1 = 19 },
  { x0 = 13, y0 = 16, x1 = 17, y1 = 19 },
  { x0 = 31, y0 = 15, x1 = 36, y1 = 19 },
  { x0 = 20, y0 = 24, x1 = 27, y1 = 28 },
  { x0 = 31, y0 = 25, x1 = 38, y1 = 28 },
  { x0 = 20, y0 = 31, x1 = 27, y1 = 34 },
  { x0 = 33, y0 = 31, x1 = 38, y1 = 34 },
}
for _, b in ipairs(DECOR) do fillRect(b.x0, b.y0, b.x1, b.y1, BrickWall) end
set(45, 24, Bus)

-- controle 1 : grille identique a celle du jeu (grille_audun.json, ou grille=<json>)
do
  local path = app.params.grille
  if not path then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    path = src:match("^(.*)/[^/]*$") .. "/grille_audun.json"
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
local DARK = {}
local function darker(c)
  local d = DARK[c]
  if d then return d end
  local r, g, b = px.pc.rgbaR(c), px.pc.rgbaG(c), px.pc.rgbaB(c)
  d = px.pc.rgba(math.floor(r * 0.78), math.floor(g * 0.80), math.floor(b * 0.86))
  DARK[c] = d
  return d
end

-- ------------------------------------------------------------------ palette
local P = {
  -- pave gris (petits pavés de granit, mouilles)
  cob = C("8c8880"), cobAlt = C("848078"), cobLt = C("99958d"), cobDk = C("77736c"), cobJ = C("605d57"), cobWet = C("7e7b75"),
  -- trottoir le long de la route : dalles, bordure de granit
  slab = C("a19d94"), slabAlt = C("9a968d"), slabJ = C("85817a"), curb = C("b9b5ab"), curbSh = C("6e6b66"),
  -- enrobe de la route
  asp = C("4f5156"), asp2 = C("484a4f"), aspLt = C("5a5c61"), paint = C("dcd8cc"),
  -- herbe humide du verger
  grass = C("4c8a3c"), grassAlt = C("528f40"), grassDk = C("3c7230"), grassLt = C("66a24c"), grassEdge = C("2f5a28"),
  -- terre rouge de la minette
  earth = C("9a4e36"), earthAlt = C("934a33"), earthDk = C("82412e"), earthLt = C("ab5c40"), earthPeb = C("7c6c62"), earthPebLt = C("968a80"),
  -- flaques
  pud = C("6f7a82"), pudLt = C("98a6ae"), pudDk = C("5a646c"), pudRust = C("7a4a38"),
  -- vieille voie
  rail = C("6a6c72"), railLt = C("8d9097"), rust = C("7a3e28"), sleeper = C("54402e"), sleeperLt = C("6a523c"),
}

-- ------------------------------------------------------------------ sol
local sol, zone = {}, {}
local ZP, ZS, ZR, ZG, ZE = 1, 2, 3, 4, 5      -- pave, trottoir, route, herbe, terre
local function cobble(x, y)
  local row = y // 6
  local off = (row % 2) * 4
  local u, w = (x + off) % 8, y % 6
  if u == 7 or w == 5 then return P.cobJ end
  local id = hash((x + off) // 8, row, 1101)
  local col = (id < 0.25) and P.cobAlt or ((id > 0.88) and P.cobLt or P.cob)
  if id > 0.6 and id < 0.66 then col = P.cobDk end
  if w == 0 and u > 0 and u < 6 then col = (col == P.cobDk) and P.cob or P.cobLt end
  if vnoise(x, y, 40, 1102) > 0.68 and col ~= P.cobLt then col = P.cobWet end
  return col
end
local function slab(x, y)
  local u, w = x % 24, y % 16
  if u == 23 or w == 15 then return P.slabJ end
  return (hash(x // 24, y // 16, 1103) < 0.3) and P.slabAlt or P.slab
end
local function asphalt(x, y)
  local h = hash(x, y, 1104)
  if h < 0.10 then return P.asp2 elseif h > 0.95 then return P.aspLt end
  return P.asp
end
local function isGrassT(t) return t == Grass or t == Mirabellier end
-- distance au bord d'une zone de cases (fn(tx, ty) -> appartient), bords bruites
local function edgeDist(x, y, fn)
  local tx, ty = x // T, y // T
  local lx, ly = x % T, y % T
  local e = 99
  if not fn(tx - 1, ty) and lx < e then e = lx end
  if not fn(tx, ty - 1) and ly < e then e = ly end
  if not fn(tx + 1, ty) and 31 - lx < e then e = 31 - lx end
  if not fn(tx, ty + 1) and 31 - ly < e then e = 31 - ly end
  return e
end
local function grassAt(tx, ty) return isGrassT(get(tx, ty)) end
local function earthAt(tx, ty) return get(tx, ty) == RedEarth end

for y = 0, H - 1 do
  local ty = y // T
  for x = 0, W - 1 do
    local tx = x // T
    local t = get(tx, ty)
    local i = y * W + x
    local z, col
    if t == Road then
      z = ZR; col = asphalt(x, y)
    elseif isGrassT(t) then
      z = ZG
      local e = edgeDist(x, y, grassAt) + (vnoise(x, y, 9, 1105) - 0.5) * 2
      if e < 1.5 then col = P.grassEdge
      elseif e < 3 then col = P.grassDk
      else
        -- grandes plages a bords nets, sans taches de camouflage
        local n = vnoise(x, y, 70, 1106)
        col = (n > 0.55) and P.grassAlt or P.grass
      end
    elseif t == RedEarth then
      z = ZE
      local e = edgeDist(x, y, earthAt) + (vnoise(x, y, 7, 1107) - 0.5) * 4
      if e < 2 then col = cobble(x, y); z = ZP
      else
        local n = vnoise(x, y, 64, 1108)
        col = (n > 0.6) and P.earthAlt or P.earth
        local h2 = hash(x, y, 1109)
        if h2 < 0.05 then col = P.earthDk elseif h2 > 0.97 then col = P.earthLt end
        local h = hash(x, y, 1110)
        if h < 0.012 then col = P.earthPeb elseif h < 0.016 then col = P.earthPebLt end
      end
    elseif (ty == 1 or ty == 4) and tx >= 16 and tx <= 46 then
      z = ZS; col = slab(x, y)
    else
      z = ZP; col = cobble(x, y)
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

-- bordures de granit de la route (des deux cotes), ligne mediane pointillee
for x = 16 * T, 47 * T - 1 do
  sput(x, 2 * T - 2, P.curb); sput(x, 2 * T - 1, P.curbSh)
  sput(x, 4 * T, P.curb); sput(x, 4 * T + 1, P.curbSh)
  if ((x - 16 * T) // 16) % 2 == 0 and x > 16 * T + 20 and x < 46 * T then sput(x, 3 * T - 1, P.paint); sput(x, 3 * T, P.paint) end
end
for y = 2 * T - 2, 4 * T + 1 do sput(16 * T, y, P.curb); sput(16 * T + 1, y, P.curbSh) end
-- passage pieton devant le Carrefour
for k = 0, 5 do
  local x0 = 40 * T - 22 + k * 10
  for y = 2 * T + 4, 4 * T - 5 do for x = x0, x0 + 5 do sput(x, y, P.paint) end end
end
-- ligne de stop a l'extremite est (la route s'arrete contre le mur)
for y = 2 * T + 2, 4 * T - 3 do sput(46 * T + 20, y, P.paint); sput(46 * T + 21, y, P.paint) end

-- touffes d'herbe, mirabelles tombees ; cailloux dans la terre rouge
for k = 1, 900 do
  local x = 40 + math.floor(hash(k, 1, 1120) * 440)
  local y = 40 + math.floor(hash(k, 2, 1121) * 440)
  if zoneAt(x, y) == ZG and zoneAt(x + 2, y + 2) == ZG and zoneAt(x - 2, y) == ZG then
    local c = (hash(k, 3, 1122) < 0.4) and P.grassLt or P.grassDk
    sput(x, y, c); sput(x + 2, y, c); sput(x + 1, y + 1, c)
  end
end
-- herbes folles dans la terre rouge
for k = 1, 500 do
  local x = 36 + math.floor(hash(k, 4, 1123) * 560)
  local y = 480 + math.floor(hash(k, 5, 1124) * 640)
  if zoneAt(x, y) == ZE and zoneAt(x + 2, y + 1) == ZE then
    local c = (hash(k, 6, 1125) < 0.5) and C("6a7a3a") or C("566a30")
    sput(x, y, c); sput(x + 2, y, c); sput(x + 1, y + 1, c)
    if hash(k, 7, 1126) < 0.3 then sput(x + 1, y - 1, C("8a9a4a")) end
  end
end

-- flaques (pave et terre), reflets du ciel gris
local function puddle(cx, cy, rx, ry, seed, rusty)
  for y = math.floor(cy - ry - 2), math.ceil(cy + ry + 2) do
    for x = math.floor(cx - rx - 2), math.ceil(cx + rx + 2) do
      local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      local d = math.sqrt(dx * dx + dy * dy) + (vnoise(x, y, 6, seed) - 0.5) * 0.35
      if d < 1 then
        local c = rusty and P.pudRust or P.pud
        if d > 0.8 and dy > 0 then c = rusty and C("5e3a2c") or P.pudDk end
        if d < 0.6 and dy < -0.15 then c = rusty and C("9a7468") or P.pudLt end
        sput(x, y, c)
      end
    end
  end
  for x = math.floor(cx - rx * 0.4), math.floor(cx) do sput(x, math.floor(cy - ry * 0.3), C("c4ced4")) end
end
local PUDDLES = {
  { 600, 230, 18, 6, 1131 }, { 980, 420, 22, 7, 1132 }, { 1210, 700, 16, 5, 1133 }, { 900, 690, 14, 5, 1134 },
  { 1330, 900, 20, 7, 1135 }, { 1050, 1020, 18, 6, 1136 }, { 700, 1010, 15, 5, 1137 }, { 1460, 600, 14, 5, 1138 },
  { 140, 760, 20, 7, 1139, true }, { 420, 960, 26, 8, 1140, true }, { 300, 1070, 16, 6, 1141, true }, { 520, 760, 14, 5, 1142, true },
  { 760, 120, 16, 4, 1143 }, { 1100, 104, 12, 3, 1144 },
}
for _, p in ipairs(PUDDLES) do puddle(p[1], p[2], p[3], p[4], p[5], p[6]) end

-- vieille voie de la mine, a plat dans la terre rouge (ouest -> est, rangee 28)
do
  local y0 = 28 * T + 8
  for x = 1 * T + 4, 18 * T + 20 do
    if zoneAt(x, y0 + 6) == ZE or zoneAt(x, y0 + 6) == ZP then
      if x % 12 < 5 then
        for y = y0 - 2, y0 + 13 do sput(x, y, (y == y0 - 2) and P.sleeperLt or P.sleeper) end
      end
      for _, ry in ipairs({ y0, y0 + 10 }) do
        local rusty = hash(x // 6, ry, 1150) < 0.35
        sput(x, ry, rusty and P.rust or P.railLt); sput(x, ry + 1, rusty and C("5e2e1e") or P.rail)
      end
    end
  end
end
-- plaques d'egout et grilles
local function manhole(cx, cy)
  for y = cy - 6, cy + 6 do for x = cx - 6, cx + 6 do
    local d = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
    if d <= 6 then sput(x, y, (d > 5) and C("3e3e40") or ((((x + y) % 4) == 0) and C("5a5a5c") or C("6a6a6c"))) end
  end end
end
manhole(30 * T, 3 * T - 8); manhole(42 * T + 10, 22 * T + 4); manhole(29 * T + 16, 30 * T)
local function grate(x0, y0)
  for y = y0, y0 + 5 do for x = x0, x0 + 13 do sput(x, y, ((x - x0) % 2 == 0) and C("2e2e30") or C("4a4a4c")) end end
end
grate(19 * T, 4 * T - 6); grate(34 * T, 4 * T - 6); grate(44 * T, 4 * T - 6)

-- quai de l'arret de bus (case 45,24 et voisines) : dalles claires, bande podotactile
do
  local x0, x1, y0, y1 = 43 * T + 4, 47 * T - 1, 23 * T + 4, 26 * T - 4
  for y = y0, y1 do for x = x0, x1 do
    local u, w = (x - x0) % 16, (y - y0) % 16
    local c = (u == 15 or w == 15) and P.slabJ or C("b2aea4")
    if x == x0 or y == y0 then c = P.curb elseif y == y1 then c = P.curbSh end
    sput(x, y, c)
  end end
  for y = y0 + 3, y1 - 3 do for x = x0 + 3, x0 + 7 do sput(x, y, ((x + y) % 2 == 0) and C("e0d8b0") or C("cfc69c")) end end
end

-- trottoirs de dalles devant chaque facade (bordure de granit, caniveau)
do
  local all = {}
  for _, b in ipairs(BUILDINGS) do all[#all + 1] = b end
  for _, b in ipairs(DECOR) do all[#all + 1] = b end
  for _, b in ipairs(all) do
    local y0 = (b.y1 + 1) * T
    for y = y0, y0 + 19 do
      for x = b.x0 * T - 10, (b.x1 + 1) * T + 9 do
        if zoneAt(x, y) == ZP then
          local col = slab(x, y)
          if y == y0 + 16 then col = P.curb elseif y == y0 + 17 then col = P.curbSh
          elseif y >= y0 + 18 then col = P.cobJ end
          sput(x, y, col)
          zone[y * W + x] = ZS
        end
      end
    end
  end
end
-- placette aux paves en eventail, entre le Dernier appartement et la maison grise
do
  local x0, y0, x1, y1 = 28 * T + 4, 19 * T + 6, 31 * T - 6, 23 * T + 26
  for y = y0, y1 do
    for x = x0, x1 do
      if zoneAt(x, y) == ZP then
        local col
        if x == x0 or y == y0 or x == x1 or y == y1 then col = P.curb
        elseif x == x0 + 1 or y == y0 + 1 then col = P.curbSh
        else
          -- arcs concentriques, centres tous les 32 px sur une rangee sur deux
          local cx = (x // 32) * 32 + 16
          local cy = ((y - y0) // 24) * 24 + y0 + 24
          local d = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
          local ring = math.floor(d / 6)
          local ang = math.atan(y + 0.5 - cy, x + 0.5 - cx)
          local seg = math.floor(ang * d / 8)
          col = ((d % 6) < 1 or (ang * d) % 8 < 1) and P.cobJ or ((hash(ring, seg, 1160) < 0.3) and P.cobLt or P.cob)
        end
        sput(x, y, col)
      end
    end
  end
end
-- feuilles mortes sur le pave, au bord du verger
for k = 1, 420 do
  local x = 14 * T + math.floor(hash(k, 1, 1170) * 5 * T)
  local y = 1 * T + math.floor(hash(k, 2, 1171) * 16 * T)
  if zoneAt(x, y) == ZP then
    local c = ({ C("b07a3a"), C("c9963e"), C("8a5a2e") })[1 + math.floor(hash(k, 3, 1172) * 3)]
    sput(x, y, c); sput(x + 1, y, c); if hash(k, 4, 1173) < 0.5 then sput(x, y + 1, darker(c)) end
  end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
-- avant-plan 2.5D (cartes/avant.lua) : chaque arbre et batiment est peint sous AV.obj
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
local BRICK = { C("5a2a20"), C("7a3a2a"), C("944a38"), C("ad5c46") }
local MORTAR = C("6e5048")
local BRICK2 = { C("5e3424"), C("7e4630"), C("9a5a3e"), C("b26e4e") }
local RENDERS = {
  gris = { C("85807a"), C("a29d95"), C("bdb8ae"), C("d2cdc2") },
  ocre = { C("947650"), C("b39468"), C("ccae80"), C("dfc69a") },
  rose = { C("8f7470"), C("ad928c"), C("c7aca4"), C("dbc4bc") },
  vert = { C("7a8574"), C("98a290"), C("b2bba8"), C("c8d0be") },
}
local STONE = { C("8a8478"), C("a8a294"), C("c4beb0"), C("dcd6c8") }
local ROOFS = {
  rouge = { C("4e2218"), C("6e3022"), C("8a402e"), C("a6523a") },
  brun = { C("40302a"), C("5a4234"), C("745640"), C("8e6c50") },
  ardoise = { C("2e3238"), C("41464e"), C("565c64"), C("6e747c") },
}
local GLASS, GLASS_LT, GLASS_DK, GLINT = C("6a8296"), C("8ea6b6"), C("546a7c"), C("d8e4ea")
local FRAME, FRAME_SH = C("ece6d8"), C("bdb6a6")
local WARM, WARM_LT, WARM_DK = C("f3d58b"), C("fbeab8"), C("d9a94e")
local WOOD = { C("3a2418"), C("5a3a24"), C("7a5232"), C("9a6a42") }
local SHUT = { { C("4e6a4a"), C("3a5238") }, { C("7a5a3a"), C("5a422a") }, { C("5a6e86"), C("44566c") }, { C("8a4a3a"), C("6a3a2e") } }

-- ------------------------------------------------------------ lettres 3x5
local GLYPH = {
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, C = { ".##", "#..", "#..", "#..", ".##" },
  E = { "###", "#..", "##.", "#..", "###" }, F = { "###", "#..", "##.", "#..", "#.." },
  L = { "#..", "#..", "#..", "#..", "###" }, O = { ".#.", "#.#", "#.#", "#.#", ".#." },
  R = { "##.", "#.#", "##.", "#.#", "#.#" }, U = { "#.#", "#.#", "#.#", "#.#", "###" },
  ["1"] = { ".#.", "##.", ".#.", ".#.", "###" }, ["2"] = { "##.", "..#", ".#.", "#..", "###" },
  [" "] = { "..", "..", "..", "..", ".." },
  -- enseigne de la boulangerie (« O PÉTRIN D'AUDUN ») ; l'accent de É est
  -- pose a part (writeText : ACCENT), au-dessus de la lettre
  P = { "##.", "#.#", "##.", "#..", "#.." }, T = { "###", ".#.", ".#.", ".#.", ".#." },
  I = { "###", ".#.", ".#.", ".#.", "###" }, N = { "#..#", "##.#", "#.##", "#..#", "#..#" },
  D = { "##.", "#.#", "#.#", "#.#", "##." }, ["'"] = { "#", "#", ".", ".", "." },
  ["\1"] = { "###", "#..", "##.", "#..", "###" },   -- E accent aigu (É)
}
local ACCENT = { ["\1"] = true }
local function textWidth(text, k)
  local w = 0
  for i = 1, #text do w = w + (#GLYPH[text:sub(i, i)][1] + 1) * k end
  return w - k
end
local function writeText(x0, y0, text, k, col, shCol)
  for pass = 1, 2 do
    local gx = x0
    for i = 1, #text do
      local gph = GLYPH[text:sub(i, i)]
      for j = 1, 5 do
        local row = gph[j]
        for c = 1, #row do
          if row:sub(c, c) == "#" then
            for a = 0, k - 1 do for b = 0, k - 1 do
              local xx, yy = gx + (c - 1) * k + a, y0 + (j - 1) * k + b
              if pass == 1 and shCol then dput(xx + 1, yy + 1, shCol) elseif pass == 2 then dput(xx, yy, col) end
            end end
          end
        end
      end
      if ACCENT[text:sub(i, i)] then
        -- accent aigu : trait de biais de 3 rangees au-dessus de la lettre
        -- (pixels fins, quelle que soit l'echelle k)
        for _, a in ipairs({ { 2 * k - 2, -2 }, { 2 * k - 1, -2 }, { 2 * k - 1, -3 }, { 2 * k, -3 }, { 2 * k, -4 }, { 2 * k + 1, -4 } }) do
          if pass == 1 and shCol then dput(gx + a[1] + 1, y0 + a[2] + 1, shCol) elseif pass == 2 then dput(gx + a[1], y0 + a[2], col) end
        end
      end
      gx = gx + (#gph[1] + 1) * k
    end
  end
end

-- ------------------------------------------------------------ batiments
local function geom(b, wallH)
  local g = {}
  g.X0, g.X1 = b.x0 * T, (b.x1 + 1) * T - 1
  g.Y0, g.Y1 = b.y0 * T, (b.y1 + 1) * T - 1
  g.wx0, g.wx1 = g.X0 + 3, g.X1 - 3
  g.ground = g.Y1 - 2
  g.top = g.ground - wallH
  if b.doorCol then g.dcx = b.doorCol * T + 16 end
  return g
end
local function buildingShadow(g, roofTop)
  for y = roofTop, g.ground + 4 do
    for x = g.X1 + 3, g.X1 + 3 + math.min(10, (y - roofTop) // 2 + 1) do if x < W then shadow[y * W + x] = true end end
  end
  for y = g.ground + 2, g.ground + 6 do for x = g.X0 + 6, g.X1 + 10 do if x < W then shadow[y * W + x] = true end end end
end
-- facade de brique : assises de 4 px, briques de 9 px a joints decales,
-- quelques briques plus sombres ; soubassement de gres
local function brickFace(g, br)
  for y = g.top, g.ground do
    local row = (y - g.top) // 4
    for x = g.wx0, g.wx1 do
      local r = (y - g.top) % 4
      local u = (x + (row % 2) * 4) % 9
      local col = br[3]
      if r == 3 or u == 8 then col = MORTAR
      else
        local h = hash((x + (row % 2) * 4) // 9, row, 1201)
        if h < 0.18 then col = br[2] elseif h > 0.9 then col = br[4] end
        if r == 0 and col == br[3] then col = br[4] end
      end
      dput(x, y, col)
    end
    dput(g.wx0, y, br[4]); dput(g.wx1, y, br[1]); dput(g.wx1 - 1, y, br[2])
  end
  for y = g.ground - 5, g.ground do for x = g.wx0, g.wx1 do dput(x, y, (y == g.ground - 5) and STONE[4] or ((y == g.ground) and STONE[1] or STONE[2])) end end
end
-- facade enduite : enduit a peine granuleux, chaines d'angle en pierre
local function renderFace(g, st)
  for y = g.top, g.ground do
    for x = g.wx0, g.wx1 do
      local col = st[3]
      if hash(x // 2, y // 2, 1202) < 0.06 then col = st[2] elseif hash(x // 2, y // 2, 1203) < 0.04 then col = st[4] end
      -- coulures de pluie sous la corniche
      if y < g.top + 14 and (x % 23 == 5) then col = st[2] end
      dput(x, y, col)
    end
    -- chaines d'angle (pierres alternees)
    local blk = ((y - g.top) // 8) % 2
    for k = 0, (blk == 0) and 9 or 5 do dput(g.wx0 + k, y, ((y - g.top) % 8 == 7) and STONE[1] or STONE[3]) end
    for k = 0, (blk == 0) and 5 or 9 do dput(g.wx1 - k, y, ((y - g.top) % 8 == 7) and STONE[1] or STONE[2]) end
    dput(g.wx0, y, STONE[4])
  end
  for y = g.ground - 5, g.ground do for x = g.wx0, g.wx1 do dput(x, y, (y == g.ground - 5) and STONE[4] or ((y == g.ground) and STONE[1] or STONE[2])) end end
end
local function outlineWalls(g)
  for y = g.top, g.ground + 1 do dput(g.wx0 - 1, y, BOUT); dput(g.wx1 + 1, y, BOUT) end
  for x = g.wx0 - 1, g.wx1 + 1 do dput(x, g.ground + 1, BOUT) end
end
-- fenetre : encadrement de pierre, carreaux, appui ; lit = eclairee chaud ;
-- shutters = volets battants ; roller = volet roulant baisse a moitie
local function window(cx, y0, w, h, o)
  o = o or {}
  local x0, x1 = cx - w // 2, cx - w // 2 + w - 1
  -- linteau et appui de pierre
  rect(x0 - 2, y0 - 3, x1 + 2, y0 - 1, STONE[3]); for x = x0 - 2, x1 + 2 do dput(x, y0 - 3, STONE[4]) end
  rect(x0 - 2, y0 + h, x1 + 2, y0 + h + 1, STONE[3]); for x = x0 - 2, x1 + 2 do dput(x, y0 + h + 1, STONE[1]); dput(x, y0 + h + 2, BOUT) end
  dput(x0 - 3, y0 - 3, BOUT); dput(x1 + 3, y0 - 3, BOUT); dput(x0 - 3, y0 + h, BOUT); dput(x1 + 3, y0 + h, BOUT)
  if o.shutters then
    local sc, sd = o.shutters[1], o.shutters[2]
    for _, sx in ipairs({ x0 - 7, x1 + 2 }) do
      rect(sx - 1, y0 - 1, sx + 5, y0 + h - 1, BOUT)
      rect(sx, y0, sx + 4, y0 + h - 2, sc)
      for y = y0, y0 + h - 2 do dput(sx + 4, y, sd) end
      for y = y0 + 2, y0 + h - 4, 3 do for x = sx + 1, sx + 3 do dput(x, y, sd) end end
    end
  end
  rect(x0 - 1, y0 - 1, x1 + 1, y0 + h - 1, BOUT)
  rect(x0, y0, x1, y0 + h - 2, FRAME)
  local lit = o.lit
  for y = y0 + 1, y0 + h - 3 do
    for x = x0 + 1, x1 - 1 do
      local c
      if lit then
        c = WARM
        if y < y0 + 3 then c = WARM_LT elseif (x + y) % 6 == 0 and y > y0 + h - 7 then c = WARM_DK end
      else
        c = GLASS
        if y < y0 + 3 then c = GLASS_LT elseif (x + y) % 5 == 0 and y > y0 + h - 7 then c = GLASS_DK end
      end
      dput(x, y, c)
    end
  end
  if o.roller then
    local rh = math.floor((h - 3) * o.roller)
    for y = y0 + 1, y0 + rh do for x = x0 + 1, x1 - 1 do dput(x, y, ((y - y0) % 2 == 0) and C("8a8c90") or C("a8aaae")) end end
    for x = x0 + 1, x1 - 1 do dput(x, y0 + rh + 1, C("5a5c60")) end
  end
  if not lit and not o.roller then dput(x0 + 2, y0 + 3, GLINT); dput(x0 + 3, y0 + 2, GLINT) end
  local mx = cx - ((w % 2 == 0) and 1 or 0)
  for y = y0 + 1, y0 + h - 3 do dput(mx, y, FRAME) end
  for x = x0 + 1, x1 - 1 do dput(x, y0 + (h - 2) // 2, FRAME) end
  for y = y0 + 1, y0 + h - 2 do dput(x1, y, FRAME_SH) end
end
local function lantern(x, y)
  rect(x - 1, y, x + 4, y + 8, BOUT)
  rect(x, y + 1, x + 3, y + 7, C("f6d34a"))
  dput(x, y + 1, C("fff4b8")); dput(x + 1, y + 1, C("fff4b8")); dput(x, y + 2, C("fff4b8"))
  rect(x + 3, y + 4, x + 3, y + 7, C("d9a92c"))
  dput(x + 1, y - 1, BOUT); dput(x + 2, y - 1, BOUT); dput(x + 2, y - 2, BOUT); dput(x + 3, y - 2, BOUT)
end

-- toit de tuiles a deux pans (vu de face) ou en croupe ; faitage a 20 px
-- au-dessus des cases, tuiles en rangs de 5 px a cotes verticales, lumiere a
-- gauche, gouttiere de zinc, souches de cheminee en brique
local function roof(g, rf, o)
  o = o or {}
  local ry0 = g.Y0 - 20
  local ry1 = g.top - 1
  local hip = o.hip
  for y = ry0, ry1 do
    local t = (y - ry0) / math.max(1, ry1 - ry0)
    local ins = 0
    if hip then ins = math.floor(math.max(0, 1 - t / 0.55) * 22) end
    local rx0, rx1 = g.X0 - 3 + ins, g.X1 + 3 - ins
    local row = (y - ry0) // 5
    local r = (y - ry0) % 5
    for x = rx0, rx1 do
      local u = (x + (row % 2) * 4) % 8
      local col = rf[3]
      if r == 4 then col = rf[1] elseif r == 0 then col = rf[4] elseif u == 0 then col = rf[2] end
      if hash((x + (row % 2) * 4) // 8, row, 1210) < 0.08 and r ~= 4 then col = rf[2] end
      local rel = (x - rx0) / math.max(1, rx1 - rx0)
      if rel < 0.08 and r ~= 4 then col = rf[4] elseif rel > 0.9 and r ~= 0 then col = (r == 4) and rf[1] or rf[2] end
      -- mousse sur les vieilles tuiles
      if o.moss and vnoise(x, y, 7, 1211) > 0.8 and hash(x, y, 1212) < 0.6 and r ~= 4 then col = C("5e6440") end
      dput(x, y, col)
    end
    dput(rx0 - 1, y, BOUT); dput(rx1 + 1, y, BOUT)
  end
  -- faitage
  local fx0, fx1 = g.X0 - 3 + (hip and 22 or 0), g.X1 + 3 - (hip and 22 or 0)
  for x = fx0, fx1 do dput(x, ry0 - 1, BOUT); dput(x, ry0, rf[4]); dput(x, ry0 + 1, rf[3]); dput(x, ry0 + 2, rf[2]) end
  -- gouttiere
  for x = g.X0 - 4, g.X1 + 4 do dput(x, ry1 + 1, C("8a9096")); dput(x, ry1 + 2, BOUT) end
  -- fenetres de toit
  for _, vx in ipairs(o.velux or {}) do
    local vy = ry0 + math.floor((ry1 - ry0) * 0.35)
    rect(vx - 1, vy - 1, vx + 12, vy + 9, BOUT)
    rect(vx, vy, vx + 11, vy + 8, C("4a4e54")); rect(vx + 1, vy + 1, vx + 10, vy + 7, GLASS)
    rect(vx + 1, vy + 1, vx + 10, vy + 2, GLASS_LT)
  end
  -- souches de cheminee
  for _, sx in ipairs(o.stacks or {}) do
    local x0, x1 = sx - 6, sx + 5
    local yT, yB = ry0 - 12, ry0 + 8
    rect(x0 - 1, yT - 1, x1 + 1, yB, BOUT)
    for y = yT, yB do
      for x = x0, x1 do
        local rr = (y - yT) // 4
        local col = BRICK[3]
        if (y - yT) % 4 == 3 or (x + (rr % 2) * 3) % 6 == 0 then col = BRICK[1] end
        if x == x0 then col = BRICK[4] elseif x >= x1 - 1 then col = BRICK[2] end
        dput(x, y, col)
      end
    end
    rect(x0 - 1, yT - 2, x1 + 1, yT, STONE[3]); for x = x0 - 1, x1 + 1 do dput(x, yT - 3, BOUT) end
    -- un filet de fumee grise (on chauffe : c'est cosy)
    if o.smoke then
      for k = 0, 5 do
        local sx2 = sx + math.floor(math.sin(k * 0.9) * 2) + k // 2
        local sy2 = yT - 6 - k * 4
        rect(sx2 - 2, sy2 - 1, sx2 + 1, sy2 + 1, (k % 2 == 0) and C("c4c6ca") or C("aeb0b6"))
      end
    end
  end
end

-- maison decorative (ni porte ni ecriture) : brique ou enduit, 2 etages,
-- fenetres a volets, une sur trois eclairee
local function house(b, o)
  local rows = b.y1 - b.y0 + 1
  local wallH = (rows >= 5) and 92 or 76
  local g = geom(b, wallH)
  buildingShadow(g, g.Y0 - 20)
  if o.mat == "brick" then brickFace(g, o.br or BRICK) else renderFace(g, RENDERS[o.mat]) end
  -- bandeau d'etage en pierre
  local mid = g.top + math.floor(wallH * 0.48)
  rect(g.wx0, mid, g.wx1, mid + 1, STONE[3]); for x = g.wx0, g.wx1 do dput(x, mid, STONE[4]); dput(x, mid + 2, STONE[1]) end
  local usable = g.wx1 - g.wx0 + 1
  local nb = math.max(2, math.floor(usable / 34))
  for k = 0, nb - 1 do
    local cx = math.floor(g.wx0 + usable * (k + 0.5) / nb)
    local seed = b.x0 * 7 + k
    local sh = SHUT[1 + (b.x0 + b.y0) % #SHUT]
    window(cx, g.top + 12, 12, mid - g.top - 18, { shutters = (o.shutters and sh) or nil, lit = hash(seed, 1, 1220) < 0.3, roller = (hash(seed, 2, 1221) < 0.25) and 0.5 or nil })
    window(cx, mid + 9, 12, g.ground - mid - 20, { shutters = (o.shutters and sh) or nil, lit = hash(seed, 3, 1222) < 0.3, roller = (hash(seed, 4, 1223) < 0.2) and 0.7 or nil })
  end
  outlineWalls(g)
  if o.lantern then lantern(g.wx0 + 14, mid + 8) end
  roof(g, ROOFS[o.roof or "rouge"], { hip = o.hip, stacks = o.stacks, moss = o.moss, smoke = o.smoke, velux = o.velux })
  return g
end

-- Dernier appartement : immeuble de brique de trois niveaux, porte au
-- centre (case 24,17), plaque « 12 », affichette « A LOUER » au 1er etage
local function dernier(b)
  local g = geom(b, 120)
  buildingShadow(g, g.Y0 - 20)
  brickFace(g, BRICK)
  local f1, f2 = g.top + 40, g.top + 80        -- bandeaux d'etage
  for _, fy in ipairs({ f1, f2 }) do
    rect(g.wx0, fy, g.wx1, fy + 1, STONE[3]); for x = g.wx0, g.wx1 do dput(x, fy, STONE[4]); dput(x, fy + 2, STONE[1]) end
  end
  local usable = g.wx1 - g.wx0 + 1
  local nb = 6
  local bays = {}
  for k = 0, nb - 1 do bays[#bays + 1] = math.floor(g.wx0 + usable * (k + 0.5) / nb) end
  local sh = SHUT[2]
  for k, cx in ipairs(bays) do
    window(cx, g.top + 10, 12, 24, { shutters = sh, lit = (k == 2 or k == 5) })
    window(cx, f1 + 9, 12, 24, { shutters = sh, lit = (k == 4), roller = (k == 1) and 0.6 or nil })
    if math.abs(cx - g.dcx) > 24 then window(cx, f2 + 10, 12, 22, { shutters = sh, lit = (k == 6) }) end
  end
  -- affichette A LOUER derriere la vitre de la 3e fenetre du 1er etage
  do
    local cx = bays[3]
    local y0 = f1 + 13
    -- panneau d'agence accroche a la facade, par-dessus la fenetre et ses volets
    rect(cx - 15, y0, cx + 15, y0 + 12, BOUT)
    rect(cx - 14, y0 + 1, cx + 14, y0 + 11, C("f4f0e2"))
    writeText(cx - 12, y0 + 3, "A LOUER", 1, C("c0392b"))
    rect(cx - 13, y0 + 10, cx + 13, y0 + 10, C("d6d0bd"))
  end
  -- porte d'entree : bois a deux battants, imposte vitree, encadrement de pierre, marche
  do
    local cx = g.dcx
    local x0, x1, y0, y1 = cx - 10, cx + 9, g.ground - 34, g.ground - 1
    rect(x0 - 4, y0 - 6, x1 + 4, y1 + 1, BOUT)
    rect(x0 - 3, y0 - 5, x1 + 3, y1, STONE[3])
    for y = y0 - 5, y1 do dput(x0 - 3, y, STONE[4]); dput(x1 + 3, y, STONE[1]) end
    rect(x0 - 1, y0 - 1, x1 + 1, y1, BOUT)
    -- imposte
    rect(x0, y0, x1, y0 + 6, GLASS); rect(x0, y0, x1, y0 + 1, GLASS_LT); for x = x0 + 4, x1 - 2, 5 do for y = y0, y0 + 6 do dput(x, y, WOOD[2]) end end
    rect(x0, y0 + 7, x1, y0 + 8, WOOD[1])
    -- battants
    for y = y0 + 9, y1 do for x = x0, x1 do
      local c = WOOD[3]
      if x == cx or x == cx - 1 then c = WOOD[1] end
      if x == x0 or x == cx + 1 then c = WOOD[4] end
      if (y - y0 - 9) % 10 == 9 then c = WOOD[2] end
      dput(x, y, c)
    end end
    dput(cx - 3, y0 + 20, C("d9c27a")); dput(cx + 2, y0 + 20, C("d9c27a"))
    -- marche de pierre
    rect(x0 - 5, y1 + 1, x1 + 5, y1 + 2, STONE[3]); for x = x0 - 5, x1 + 5 do dput(x, y1 + 2, STONE[1]) end
    -- plaque de numero bleue « 12 »
    rect(x1 + 6, y0 + 4, x1 + 16, y0 + 12, BOUT)
    rect(x1 + 7, y0 + 5, x1 + 15, y0 + 11, C("2f5aa8"))
    writeText(x1 + 8, y0 + 6, "12", 1, C("f4f0e2"))
    lantern(x0 - 10, y0 + 2)
  end
  outlineWalls(g)
  roof(g, ROOFS.ardoise, { stacks = { g.X0 + 40, g.X1 - 40 }, velux = { g.X0 + 90, g.X0 + 170 }, smoke = true })
  return g
end

-- Carrefour : boite commerciale a toit plat, vitrine et portes automatiques
-- au centre (case 40,10), bandeau d'enseigne « CARREFOUR » (simple texte)
local function carrefour(b)
  local g = geom(b, 92)
  buildingShadow(g, g.Y0 - 6)
  -- toit plat gravillonne vu de dessus, acrotere
  local GR = { C("a39d91"), C("b3ada1"), C("c4beb2"), C("8e887c") }
  local x0r, x1r, y0r, y1r = g.wx0, g.wx1, g.Y0 - 6, g.top - 1
  for y = y0r, y1r do for x = x0r, x1r do
    local h = hash(x, y, 1230)
    dput(x, y, (h < 0.18) and GR[1] or ((h > 0.92) and GR[3] or ((h > 0.88) and GR[4] or GR[2])))
  end end
  for x = x0r, x1r do
    dput(x, y0r, STONE[4]); dput(x, y0r + 1, STONE[4]); dput(x, y0r + 2, STONE[3]); dput(x, y0r + 3, STONE[2])
    dput(x, y1r, STONE[4]); dput(x, y1r - 1, STONE[3])
  end
  for y = y0r, y1r do dput(x0r, y, STONE[4]); dput(x0r + 1, y, STONE[3]); dput(x1r, y, STONE[1]); dput(x1r - 1, y, STONE[2]) end
  for y = y0r - 1, y1r + 1 do dput(x0r - 1, y, BOUT); dput(x1r + 1, y, BOUT) end
  for x = x0r - 1, x1r + 1 do dput(x, y0r - 1, BOUT) end
  -- climatiseurs sur le toit
  local ST = { C("50565e"), C("6b727b"), C("8c939c"), C("aeb4bb") }
  for _, hx in ipairs({ x0r + 30, x0r + 90, x1r - 70 }) do
    local hy = y0r + 30
    rect(hx - 1, hy - 1, hx + 30, hy + 18, BOUT)
    rect(hx, hy, hx + 29, hy + 10, ST[4]); for y = hy + 11, hy + 17 do for x = hx, hx + 29 do dput(x, y, ((x - hx) % 3 == 2) and ST[1] or ST[2]) end end
    for x = hx + 3, hx + 14, 2 do for y = hy + 2, hy + 8 do dput(x, y, ST[3]) end end
    for y = hy + 1, hy + 21 do for x = hx + 31, hx + 34 do if decorCv:get(x, y) then dput(x, y, darker(decorCv:get(x, y))) end end end
  end
  -- facade : enduit blanc, bandeau bleu d'enseigne, grande vitrine
  local WH = { C("a8aaae"), C("c8cacc"), C("e2e4e4"), C("f2f3f2") }
  for y = g.top, g.ground do for x = g.wx0, g.wx1 do
    local col = WH[3]
    if hash(x // 3, y // 3, 1231) < 0.04 then col = WH[2] end
    dput(x, y, col)
  end end
  for y = g.top, g.ground do dput(g.wx0, y, WH[4]); dput(g.wx1, y, WH[1]) end
  local by0, by1 = g.top + 6, g.top + 26
  rect(g.wx0, by0, g.wx1, by1, C("2f5aa8"))
  for x = g.wx0, g.wx1 do dput(x, by0, C("4a74c0")); dput(x, by1, C("22468a")); dput(x, by1 + 1, C("d0463c")); dput(x, by1 + 2, C("d0463c")) end
  local str = "CARREFOUR"
  local tw = textWidth(str, 3)
  writeText(g.dcx - tw // 2, by0 + 3, str, 3, C("f4f5f2"), C("1a3a70"))
  -- vitrine (de part et d'autre des portes automatiques)
  local gy0, gy1 = by1 + 10, g.ground - 6
  rect(g.wx0 + 8, gy0 - 1, g.wx1 - 8, gy1 + 1, C("3a3e44"))
  for y = gy0, gy1 do for x = g.wx0 + 9, g.wx1 - 9 do
    local col = GLASS
    if y - gy0 < 3 then col = GLASS_LT elseif (x + y) % 7 == 0 and gy1 - y < 14 then col = GLASS_DK end
    -- interieur eclaire, rayons colores devines
    if y > gy0 + 14 and y < gy0 + 24 and (x // 5) % 3 ~= 0 then col = ((x // 5) % 2 == 0) and C("d6c890") or C("c8b0a0") end
    if (x - g.wx0 - 9) % 26 == 25 then col = C("3a3e44") end
    dput(x, y, col)
  end end
  -- portes automatiques au centre
  local dx0, dx1 = g.dcx - 15, g.dcx + 14
  rect(dx0 - 2, gy0 - 3, dx1 + 2, gy1 + 1, C("2a2e34"))
  for y = gy0, gy1 do for x = dx0, dx1 do
    local c = (y < gy0 + 3) and GLASS_LT or C("7e98aa")
    if x == g.dcx or x == g.dcx - 1 then c = C("2a2e34") end
    dput(x, y, c)
  end end
  rect(dx0, gy0 - 3, dx1, gy0 - 1, C("5a5e66"))
  -- affiches PROMO collees sur la vitrine
  for _, ax in ipairs({ g.wx0 + 30, g.wx1 - 60 }) do
    rect(ax - 1, gy0 + 4, ax + 24, gy0 + 13, BOUT); rect(ax, gy0 + 5, ax + 23, gy0 + 12, C("f6d34a"))
    for x = ax + 3, ax + 20, 4 do dput(x, gy0 + 8, C("d0463c")); dput(x + 1, gy0 + 8, C("d0463c")); dput(x, gy0 + 9, C("d0463c")) end
  end
  -- soubassement, seuil
  rect(g.wx0, g.ground - 4, g.wx1, g.ground, WH[1])
  rect(dx0 - 4, g.ground - 4, dx1 + 4, g.ground, C("6a6c70"))
  outlineWalls(g)
  for x = g.wx0 - 1, g.wx1 + 1 do dput(x, g.top - 1, BOUT) end
  return g
end

-- Boulangerie « O PÉTRIN D'AUDUN » : maison de brique a etage (l'ancienne
-- maison decorative 40,14-45,18), devanture de bois vert bouteille au
-- rez-de-chaussee, enseigne en lettres dorees sur le bandeau, deux vitrines
-- eclairees (pains, baguettes, tartes aux mirabelles), porte vitree au
-- centre de la case (42,18), ardoise du jour ; la cheminee du four fume.
local SF = { C("1c3428"), C("284a3a"), C("36604b"), C("4f8466") }       -- bois vert bouteille
local GOLD, GOLD_LT, GOLD_SH = C("e3bf62"), C("f4dc96"), C("6e5020")
local BREAD = { C("7e4a22"), C("a4682c"), C("c98d44"), C("e6b872") }
local function boulangerie(b)
  local g = geom(b, 92)
  buildingShadow(g, g.Y0 - 20)
  brickFace(g, BRICK)
  -- etage : trois fenetres a volets lie-de-vin, une eclairee (on vit au-dessus du fournil)
  local usable = g.wx1 - g.wx0 + 1
  for k = 0, 2 do
    local cx = math.floor(g.wx0 + usable * (k + 0.5) / 3)
    window(cx, g.top + 8, 12, 20, { shutters = SHUT[4], lit = (k == 1) })
  end
  -- devanture : du bandeau d'enseigne au soubassement
  local fx0, fx1 = g.wx0 + 5, g.wx1 - 5
  local sy0, sy1 = g.top + 31, g.top + 47          -- bandeau d'enseigne (17 rangees)
  local gy0 = sy1 + 1
  rect(fx0 - 1, sy0 - 1, fx1 + 1, g.ground, BOUT)
  for y = sy0, g.ground - 1 do for x = fx0, fx1 do dput(x, y, SF[3]) end end
  -- corniche du bandeau (lumiere en haut), filet dore
  for x = fx0, fx1 do dput(x, sy0, SF[4]); dput(x, sy0 + 1, SF[4]); dput(x, sy1, SF[1]); dput(x, sy1 - 1, SF[2]) end
  for x = fx0 + 3, fx1 - 3 do dput(x, sy0 + 3, GOLD_SH); dput(x, sy1 - 3, GOLD_SH) end
  for y = sy0 + 3, sy1 - 3 do dput(fx0 + 3, y, GOLD_SH); dput(fx1 - 3, y, GOLD_SH) end
  for y = sy0, g.ground - 1 do dput(fx0, y, SF[4]); dput(fx1, y, SF[1]) end
  -- enseigne : nom exact, casse exacte (É = "\1", accent pose au-dessus)
  local str = "O P\1TRIN D'AUDUN"
  local tw = textWidth(str, 2)
  writeText((fx0 + fx1 + 1) // 2 - tw // 2, sy0 + 6, str, 2, GOLD, SF[1])
  -- pilastres de la devanture
  for _, px0 in ipairs({ fx0 + 1, fx1 - 5 }) do
    for y = gy0, g.ground - 1 do for x = px0, px0 + 4 do
      local c = SF[3]
      if x == px0 then c = SF[4] elseif x == px0 + 4 then c = SF[2] end
      if (y - gy0) % 12 == 0 then c = SF[2] end
      dput(x, y, c)
    end end
  end
  -- vitrine : verre chaud, deux etageres de pains, allege de bois a panneau
  local function vitrine(x0, x1, seed)
    local y0, y1 = gy0 + 5, g.ground - 12
    rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, SF[1])
    for y = y0, y1 do for x = x0, x1 do
      local c = WARM
      if y < y0 + 2 then c = WARM_LT elseif y > y1 - 4 then c = WARM_DK end
      dput(x, y, c)
    end end
    -- etageres
    local s1, s2 = y0 + 11, y1 - 3
    for x = x0, x1 do dput(x, s1, WOOD[2]); dput(x, s1 + 1, WOOD[1]); dput(x, s2, WOOD[2]); dput(x, s2 + 1, WOOD[1]) end
    -- haut : pains ronds et baguettes en corbeille
    local x = x0 + 2
    local k = 0
    while x + 9 <= x1 - 1 do
      if (k + seed) % 3 == 2 then
        -- baguettes dressees (trois, de biais)
        for j = 0, 2 do
          for t = 0, 8 do
            local bx, by = x + j * 3 + t // 3, s1 - 1 - t
            dput(bx, by, (t > 6) and BREAD[4] or BREAD[3]); dput(bx + 1, by, BREAD[2])
          end
        end
        x = x + 11
      else
        -- pain rond (miche), grigne claire
        for yy = 0, 5 do for xx = 0, 8 do
          local dx, dy = (xx - 4) / 4.5, (yy - 5) / 5.5
          if dx * dx + dy * dy <= 1 then
            local c = BREAD[3]
            if dy < -0.6 or dx < -0.6 then c = BREAD[4] elseif dx > 0.55 then c = BREAD[2] end
            dput(x + xx, s1 - 6 + yy, c)
          end
        end end
        dput(x + 3, s1 - 4, BREAD[1]); dput(x + 4, s1 - 3, BREAD[1]); dput(x + 5, s1 - 4, BREAD[1])
        x = x + 11
      end
      k = k + 1
    end
    -- bas : tartes aux mirabelles (vues de biais), croissants
    x = x0 + 2
    k = 0
    while x + 10 <= x1 - 1 do
      if (k + seed) % 2 == 0 then
        -- tarte : croute doree, garniture de mirabelles
        for xx = 0, 10 do dput(x + xx, s2 - 1, BREAD[2]) end
        for xx = 1, 9 do dput(x + xx, s2 - 2, BREAD[3]); dput(x + xx, s2 - 3, (xx % 2 == 0) and C("e9b43c") or C("f3d36a")) end
        for xx = 2, 8 do dput(x + xx, s2 - 4, BREAD[4]) end
        x = x + 13
      else
        -- croissant
        for _, p in ipairs({ { 0, -2 }, { 1, -3 }, { 2, -3 }, { 3, -4 }, { 4, -4 }, { 5, -3 }, { 6, -3 }, { 7, -2 } }) do
          dput(x + p[1], s2 + p[2] + 1, BREAD[3]); dput(x + p[1], s2 + p[2], (p[1] > 2 and p[1] < 5) and BREAD[4] or BREAD[3])
        end
        dput(x + 3, s2 - 1, BREAD[2]); dput(x + 4, s2 - 1, BREAD[2])
        x = x + 11
      end
      k = k + 1
    end
    -- reflet sur la vitre
    for t = 0, 5 do dput(x0 + 3 + t, y0 + 8 - t, WARM_LT) end
    -- allege
    for y = y1 + 2, g.ground - 2 do for xx = x0, x1 do
      local c = SF[3]
      if y == y1 + 3 or xx == x0 + 2 then c = SF[2] elseif y == g.ground - 3 or xx == x1 - 2 then c = SF[4] end
      dput(xx, y, c)
    end end
  end
  vitrine(g.dcx - 66, g.dcx - 12, 0)
  vitrine(g.dcx + 11, g.dcx + 62, 1)
  -- ardoise du jour (au pied du pilastre droit)
  do
    local x0, x1, y0, y1 = g.dcx + 70, g.dcx + 93, gy0 + 8, g.ground - 3
    rect(x0 - 1, y0 - 1, x1 + 1, y1, BOUT)
    rect(x0, y0, x1, y1 - 1, WOOD[3]); for y = y0, y1 - 1 do dput(x0, y, WOOD[4]) end
    rect(x0 + 2, y0 + 2, x1 - 2, y1 - 6, C("33383a"))
    for _, l in ipairs({ { 4, 5, 15 }, { 7, 4, 12 }, { 13, 4, 16 }, { 16, 5, 11 } }) do
      for xx = x0 + l[2], x0 + l[2] + l[3] - 1 do if hash(xx, l[1], 1235) < 0.8 then dput(xx, y0 + l[1], C("d8dad4")) end end
    end
    -- petite tarte dessinee a la craie
    for xx = x0 + 8, x0 + 15 do dput(xx, y0 + 10, C("e9b43c")) end
    dput(x0 + 7, y0 + 9, C("d8dad4")); dput(x0 + 16, y0 + 9, C("d8dad4"))
    -- pieds
    for y = y1 - 5, y1 do dput(x0 + 2, y, WOOD[1]); dput(x1 - 2, y, WOOD[1]) end
  end
  -- porte vitree : bois vert, imposte, verre chaud en haut, panneau en bas
  do
    local cx = g.dcx
    local x0, x1, y0, y1 = cx - 10, cx + 9, g.ground - 34, g.ground - 1
    rect(x0 - 2, y0 - 6, x1 + 2, y1, BOUT)
    rect(x0 - 1, y0 - 5, x1 + 1, y1, SF[2])
    -- imposte
    rect(x0, y0 - 4, x1, y0 - 1, WARM_LT); for x = x0 + 4, x1 - 2, 5 do for y = y0 - 4, y0 - 1 do dput(x, y, SF[1]) end end
    for y = y0, y1 do for x = x0, x1 do
      local c = SF[3]
      local rel = y - y0
      if x == x0 then c = SF[4] elseif x == x1 then c = SF[1] end
      if rel >= 2 and rel <= 18 and x >= x0 + 3 and x <= x1 - 3 then
        c = (rel <= 4) and WARM_LT or WARM
        if (x - x0 + rel) % 9 == 0 and rel > 6 then c = WARM_DK end
      end
      if rel >= 22 and rel <= 30 and x >= x0 + 3 and x <= x1 - 3 then
        c = (x == x0 + 3 or rel == 22) and SF[2] or ((x == x1 - 3 or rel == 30) and SF[4] or SF[3])
      end
      dput(x, y, c)
    end end
    -- petit ecriteau OUVERT pendu derriere la vitre
    rect(cx - 6, y0 + 7, cx + 5, y0 + 12, BOUT); rect(cx - 5, y0 + 8, cx + 4, y0 + 11, C("f4f0e2"))
    for x = cx - 4, cx + 3 do if x % 2 == 0 then dput(x, y0 + 9, C("3c6a52")); dput(x, y0 + 10, C("3c6a52")) end end
    -- poignee de laiton
    dput(x1 - 4, y0 + 20, GOLD_LT); dput(x1 - 4, y0 + 21, GOLD); dput(x1 - 3, y0 + 21, GOLD_SH)
    -- marche de pierre
    rect(x0 - 5, y1 + 1, x1 + 5, y1 + 2, STONE[3]); for x = x0 - 5, x1 + 5 do dput(x, y1 + 2, STONE[1]) end
  end
  outlineWalls(g)
  roof(g, ROOFS.rouge, { stacks = { g.X0 + 150 }, smoke = true })
  return g
end

-- batiment du carreau de mine : salle des machines en brique, et chevalement
-- de fer rouille avec sa molette, qui depasse du toit (le repere de la ville)
local function mineBuilding(b)
  local g = geom(b, 76)
  buildingShadow(g, g.Y0 - 70)
  brickFace(g, BRICK2)
  -- grandes baies cintrees (fenetres d'usine a petits carreaux)
  local usable = g.wx1 - g.wx0 + 1
  for k = 0, 3 do
    local cx = math.floor(g.wx0 + usable * (k + 0.5) / 4)
    local x0, x1, y0, y1 = cx - 12, cx + 11, g.top + 14, g.ground - 14
    rect(x0 - 2, y0 - 2, x1 + 2, y1 + 2, BOUT)
    rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, BRICK2[4])
    for y = y0, y1 do for x = x0, x1 do
      local c = ((x - x0) % 6 == 5 or (y - y0) % 7 == 6) and C("3a3a3e") or GLASS
      if y < y0 + 3 and c == GLASS then c = GLASS_LT end
      if hash(x // 6, y // 7, 1240 + k) < 0.12 and c == GLASS then c = C("3e4a52") end   -- carreau casse
      dput(x, y, c)
    end end
  end
  outlineWalls(g)
  roof(g, ROOFS.brun, { moss = true })
  -- chevalement : deux jambes en treillis, poutre, molette
  local RU = { C("3a2420"), C("5e3020"), C("7e4228"), C("a05a34") }
  local cx = g.X0 + 70
  local yTop, yBase = g.Y0 - 64, g.top + 10
  local function leg(xa, xb)
    local n = yBase - yTop
    for k = 0, n do
      local y = yTop + k
      local x = math.floor(xa + (xb - xa) * k / n)
      dput(x - 1, y, BOUT); dput(x, y, RU[3]); dput(x + 1, y, RU[2]); dput(x + 2, y, BOUT)
    end
    return n
  end
  leg(cx - 4, cx - 18); leg(cx + 6, cx + 22)
  for k = 0, 6 do
    local y = yTop + 10 + k * 10
    local t = (y - yTop) / (yBase - yTop)
    local xl, xr = math.floor(cx - 4 - 14 * t), math.floor(cx + 6 + 16 * t)
    for x = xl + 2, xr - 1 do dput(x, y, RU[2]) end
    for x = xl + 2, xr - 1 do if (x - xl) % 4 == 0 then dput(x, y + 1, RU[1]) end end
    if k < 6 then
      local y2 = y + 10
      for s = 0, 9 do dput(xl + 2 + math.floor((xr - xl - 3) * s / 9), y + s, RU[2]) end
    end
  end
  -- molette (roue) au sommet, et sa poutre
  rect(cx - 10, yTop - 2, cx + 13, yTop + 1, RU[2]); for x = cx - 10, cx + 13 do dput(x, yTop - 3, BOUT); dput(x, yTop - 2, RU[4]) end
  local wx, wy, r = cx + 1, yTop - 10, 9
  for y = wy - r - 1, wy + r + 1 do for x = wx - r - 1, wx + r + 1 do
    local d = math.sqrt((x + 0.5 - wx - 0.5) ^ 2 + (y + 0.5 - wy - 0.5) ^ 2)
    if d <= r + 1 and d > r - 1.5 then dput(x, y, (d > r) and BOUT or ((x < wx) and RU[4] or RU[3]))
    elseif d < r - 1.5 then
      local a = math.atan(y - wy, x - wx)
      if math.abs(math.sin(a * 3)) < 0.18 or d < 2 then dput(x, y, RU[3]) end
    end
  end end
  -- cable qui descend dans le toit
  for y = wy + 2, yBase - 6 do dput(wx + r - 1, y, C("4a4a4e")) end
  return g
end

-- ------------------------------------------------------------ mirabelliers
local LEAF = { C("2c5a2c"), C("3d7a38"), C("58994a"), C("86c066") }
local LEAF_LINE, LEAF_OUT = C("2a4e2a"), C("1b3520")
local BARK = { C("3a2417"), C("5e3b22"), C("7e5434"), C("9a6a40") }
local MIRA = { C("b98a2a"), C("e6b43a"), C("f4d468") }
local function mirabellier(tx, ty, k)
  local bx, by = tx * T + 16, ty * T + 29
  shadowEllipse(bx + 10, by, 32, 8)
  -- tronc tortueux
  for y = by - 16, by do
    local w = (y > by - 3) and 5 or 4
    local off = math.floor(math.sin((y - by) * 0.35 + k) * 1.5)
    for x = bx - w + off, bx + w - 1 + off do
      local rel = (x - (bx - w + off)) / (2 * w - 1)
      dput(x, y, (rel < 0.3) and BARK[4] or ((rel < 0.7) and BARK[3] or BARK[2]))
    end
    dput(bx - w - 1 + off, y, BARK[1]); dput(bx + w + off, y, BARK[1])
  end
  for x = bx - 6, bx + 5 do dput(x, by + 1, BARK[1]) end
  -- couronne ronde (2 cases environ)
  local s = 1.3 + hash(tx, ty, 1250) * 0.15
  local list = {}
  for _, b in ipairs({ { -6, -16, 10 }, { 8, -15, 10 }, { -15, -5, 10 }, { 15, -4, 10 }, { 0, -6, 14 }, { -10, 5, 10 }, { 11, 5, 10 }, { 0, 8, 11 } }) do
    list[#list + 1] = { b[1] * s, b[2] * s, b[3] * s }
  end
  blobs(bx, by - 36, list, LEAF, LEAF_LINE, LEAF_OUT, 1260 + tx + ty)
  -- mirabelles dans le feuillage
  local n = 0
  for j = 1, 120 do
    if n >= 20 then break end
    local fx = bx - 30 + math.floor(hash(tx * 31 + j, ty, 1270) * 60)
    local fy = by - 66 + math.floor(hash(tx, ty * 31 + j, 1271) * 52)
    local v = decorCv:get(fx, fy)
    if v and (v == LEAF[2] or v == LEAF[3] or v == LEAF[1]) and decorCv:get(fx + 1, fy + 1) and decorCv:get(fx + 1, fy + 1) ~= LEAF_OUT then
      dput(fx, fy, MIRA[3]); dput(fx + 1, fy, MIRA[2]); dput(fx, fy + 1, MIRA[2]); dput(fx + 1, fy + 1, MIRA[1])
      n = n + 1
    end
  end
  -- mirabelles tombees dans l'herbe
  for j = 1, 8 do
    local fx = bx - 26 + math.floor(hash(tx * 13 + j, ty, 1272) * 52)
    local fy = by - 6 + math.floor(hash(tx, ty * 13 + j, 1273) * 18)
    if zoneAt(fx, fy) == ZG then sput(fx, fy, MIRA[2]); sput(fx + 1, fy, MIRA[1]) end
  end
end

-- ------------------------------------------------------------ mur d'enceinte (cases du pourtour)
local COPE = { C("8a8478"), C("a8a294"), C("c4beb0"), C("d8d2c4") }
local IVY = { C("2f5228"), C("3f6a32"), C("5a8a42") }
-- mur horizontal (rangees 0 et 35) : chaperon de pierre puis face de brique
local function wallH(y0, x0, x1)
  for x = x0, x1 do
    for y = y0, y0 + 31 do
      local d = y - y0
      local col
      if d <= 1 then col = BOUT
      elseif d <= 3 then col = COPE[4]
      elseif d <= 6 then col = COPE[3]
      elseif d == 7 then col = COPE[1]
      elseif d >= 29 then col = BRICK[1]
      else
        local row = (d - 8) // 4
        local r = (d - 8) % 4
        local u = (x + (row % 2) * 4) % 9
        col = BRICK[3]
        if r == 3 or u == 8 then col = MORTAR
        elseif hash((x + (row % 2) * 4) // 9, row + y0, 1280) < 0.2 then col = BRICK[2] end
      end
      dput(x, y, col)
    end
  end
  -- lierre par plaques
  for k = 0, (x1 - x0) // 90 do
    local cx = x0 + 20 + k * 90 + math.floor(hash(k, y0, 1281) * 40)
    if cx < x1 - 12 and hash(k, y0, 1282) < 0.6 then
      for y = y0 + 6, y0 + 28 do
        for x = cx - 10, cx + 10 do
          local d = math.abs(x - cx) / 10 + (y - y0 - 6) / 30
          if d < 1 and hash(x, y, 1283) < 0.75 - d * 0.4 then dput(x, y, IVY[1 + math.floor(hash(x, y, 1284) * 3)]) end
        end
      end
    end
  end
end
-- mur vertical (colonnes 0 et 47) : vu de dessus, chaperon de pierre bombe
local function wallV(x0, y0, y1)
  for y = y0, y1 do
    for x = x0, x0 + 31 do
      local d = x - x0
      local col
      if d <= 1 or d >= 30 then col = BOUT
      elseif d <= 4 then col = COPE[4]
      elseif d <= 12 then col = COPE[3]
      elseif d <= 20 then col = COPE[2]
      elseif d <= 26 then col = COPE[1]
      else col = BRICK[2] end
      if (y % 24 == 0) and d > 1 and d < 30 then col = COPE[1] end
      dput(x, y, col)
    end
  end
  for k = 0, (y1 - y0) // 120 do
    local cy = y0 + 30 + k * 120 + math.floor(hash(k, x0, 1285) * 50)
    if cy < y1 - 20 and hash(k, x0, 1286) < 0.55 then
      for y = cy - 14, cy + 14 do for x = x0 + 2, x0 + 29 do
        local d = math.abs(y - cy) / 14 + math.abs(x - x0 - 16) / 30
        if d < 1 and hash(x, y, 1287) < 0.7 - d * 0.3 then dput(x, y, IVY[1 + math.floor(hash(x, y, 1288) * 3)]) end
      end end
    end
  end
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
  { mat = "ocre", roof = "rouge", shutters = true, stacks = { 4 * T + 40 }, lantern = true },
  { mat = "brick", roof = "brun", stacks = { 15 * T + 16 }, smoke = true },
  { mat = "gris", roof = "ardoise", shutters = true, hip = true, velux = { 32 * T + 20 } },
  { mat = "rose", roof = "rouge", shutters = true, stacks = { 21 * T + 10, 26 * T + 10 }, lantern = true },
  { mat = "brick", br = BRICK2, roof = "brun", hip = true, moss = true },
  "mine",
  { mat = "vert", roof = "ardoise", shutters = true, stacks = { 36 * T }, lantern = true },
}
for k, b in ipairs(DECOR) do
  b.id = "decor" .. k
  if DSTYLE[k] == "mine" then addBuilding(b, mineBuilding)
  else addBuilding(b, function(bb) return house(bb, DSTYLE[k]) end) end
end
addBuilding(BUILDINGS[1], dernier)
addBuilding(BUILDINGS[2], carrefour)
addBuilding(BUILDINGS[3], boulangerie)
for k, m in ipairs(MIRABELLIERS) do add(m[2] * T + 29, function() AV.obj("mirabellier" .. k, (m[2] + 1) * T, function() mirabellier(m[1], m[2], k) end) end) end
add(31, function() wallH(0, 0, W - 1) end)
add(H - 1, function() wallH(35 * T, 0, W - 1) end)
add(H - 33, function() wallV(0, 32, 35 * T - 1); wallV(47 * T, 32, 35 * T - 1) end)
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
        if n < 500 then errs[#errs + 1] = string.format("(%d,%d) pourtour presque vide (%d px)", tx, ty, n) end
      elseif t == Mirabellier or isB[ty * TW + tx] then
        local pts = { { 16, 20 } }
        if t ~= Mirabellier then pts = { { 8, 8 }, { 24, 8 }, { 8, 24 }, { 24, 24 }, { 16, 16 } } end
        for _, p in ipairs(pts) do
          local x, y = tx * T + p[1], ty * T + p[2]
          if not decorCv:get(x, y) then errs[#errs + 1] = string.format("(%d,%d) case solide sans objet en (%d,%d)", tx, ty, x, y); break end
        end
      elseif t == BrickWall then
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
  -- portes : a leur case, et ce n'est pas de la brique a l'endroit de la porte
  local WALLC = {}
  for _, c in ipairs(BRICK) do WALLC[c] = true end
  WALLC[MORTAR] = true
  for _, b in ipairs(BUILDINGS) do
    local g = boxes[b.id].g
    local v = decorCv:get(g.dcx, g.ground - 6)
    if not v or WALLC[v] then errs[#errs + 1] = b.id .. " : porte absente de sa case" end
    if g.dcx // T ~= b.doorCol or (g.ground - 6) // T ~= b.y1 then errs[#errs + 1] = b.id .. " : porte hors de sa case" end
  end
  -- case du bus libre (le moteur y pose prop_bus)
  for y = 24 * T, 25 * T - 1 do
    for x = 45 * T, 46 * T - 1 do
      if decorCv:get(x, y) then errs[#errs + 1] = string.format("case du bus (45,24) encombree en (%d,%d)", x, y); break end
    end
    if #errs > 0 then break end
  end
  if #errs > 0 then error("carte non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
  print("[ok] obstacles, batiments, portes et pourtour alignes sur la grille, case du bus libre")
end

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_audun", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})

-- teintes reservees par les tests de fumee (sprites des monstres d'Audun)
local forbid
do
  forbid = {
    [C("e8b92b")] = "Guepe (base)", [C("f8e08a")] = "Guepe", [C("c48f1c")] = "Guepe", [C("cfe1f2")] = "Guepe (ailes)", [C("f0a23a")] = "Guepe (mirabelle)",
    [C("d62828")] = "Droguee (yeux)", [C("e8dcc0")] = "Droguee (peau)", [C("d39a3a")] = "Droguee (manteau)", [C("7c9c66")] = "Droguee (bonnet)", [C("a3552e")] = "Droguee (cheveux)",
  }
  local counts, ncol, errs = {}, 0, {}
  for y = 0, H - 1 do for x = 0, W - 1 do
    local v = flat:getPixel(x, y)
    if not counts[v] then counts[v] = true; ncol = ncol + 1 end
    if forbid[v] then errs[#errs + 1] = string.format("teinte reservee (%s) en (%d,%d)", forbid[v], x, y); if #errs > 5 then break end end
  end if #errs > 5 then break end end
  if #errs > 0 then error(table.concat(errs, " ; "), 0) end
  print(string.format("[ok] map_audun : %dx%d, %d couleurs, 2 calques (sol, decor), teintes des tests respectees", W, H, ncol))
end

-- avant-plan : portes et case du bus (prop_bus 32x56, bas sur le bas de la case) jamais couvertes
local DOOR_H = { dernier = 44, carrefour = 63, boulangerie = 43 }   -- haut de la porte peinte (encadrement, lanterne, plaque) au-dessus de yb
for _, b in ipairs(BUILDINGS) do local yb, cx = (b.y1 + 1) * T, boxes[b.id].g.dcx; AV.exclude("porte " .. b.id, cx - 28, yb - DOOR_H[b.id], cx + 28, yb - 1) end
AV.exclude("bus", 45 * T, 25 * T - 56, 46 * T - 1, 25 * T - 1)
AV.export(out, "map_audun_avant", { map = "audun", fond = out .. "/map_audun.png", forbid = forbid })

local prev = app.params.preview or out
px.zoom(prev .. "/map_audun_x1.png", flat, 1, 0, 0, W, H)
px.zoom(prev .. "/map_audun_verger_x3.png", flat, 3, 0, 0, 500, 330)
px.zoom(prev .. "/map_audun_dernier_x3.png", flat, 3, 600, 330, 380, 300)
px.zoom(prev .. "/map_audun_carrefour_x3.png", flat, 3, 1120, 100, 400, 300)
px.zoom(prev .. "/map_audun_mine_x3.png", flat, 3, 560, 860, 360, 280)
px.zoom(prev .. "/map_audun_terre_x3.png", flat, 3, 0, 640, 600, 380)
px.zoom(prev .. "/map_audun_bus_x3.png", flat, 3, 1240, 620, 296, 260)
px.zoom(prev .. "/map_audun_boulangerie_x3.png", flat, 3, 1250, 400, 260, 240)
end)
