-- @livrable
-- Carte du monde « La Mer des Bulles » (PoulpetteAdventure) : fond peint
-- `world_map_bg`, 960x432, 1 frame, 1 pixel = 1 unite monde (le panneau le
-- dessine a 1:1 au zoom entier du jeu, centre, voir WorldMapPanel.ts).
--
--   .\assets-src\build.ps1 -Filtre carte_monde
--   (ou : .\ase.ps1 lua assets-src\ui\carte_monde\world_map_bg.lua --out assets-src\ui\carte_monde\build)
--
-- Fiche : ROADMAP.md, Beta 1, etape 8, « Carte du monde ».
--   - Zone sure (toujours visible) : x 176-784, y 80-352. Au-dela : marge
--     perdue selon l'ecran (mer en haut et sur les cotes, continent en bas).
--   - Mer des Bulles au nord et au centre ; continent au sud, cote qui monte
--     d'environ y 248 (ouest) a y 218 (est) ; route de terre d'ouest en est.
--   - Iles recalculees depuis la grille du jeu a 3 px par case (meme code que
--     guilis.lua / dodo.lua, pas une reduction de leurs images) ; la grille du
--     Dodo est controlee contre cartes/dodo/grille_dodo.json.
--   - Les lieux du continent (Normandie, Luxembourg-Ville, DLR,
--     Audun-le-Tiche) restent generiques (pas de divulgachage : le fond est
--     le meme avant deblocage) : bocage, bois, collines, la route, et une
--     clairiere de prairie sous chaque marqueur.
--   - Majorque (Port de Soller) : petite ile dessinee d'apres la vraie, en
--     mer au nord-est (01/10/2026).
--   - Aucun texte (les noms sont dessines par le code), palette fermee, une
--     lumiere en haut a gauche.
--
-- Les ancres et la route du bus sont LUES dans DESTINATIONS
-- (WorldMapPanel.ts) : changer une ancre la-bas puis reconstruire. Les iles
-- sont placees pour que le marqueur et le pion de Poulpette ne cachent ni la
-- maison des Guilis ni le lagon du Dodo (si leur ancre bouge, recaler
-- GU.ox/DO.ox plus bas).
--
-- Sortie : build\world_map_bg.aseprite (calques sol / decor),
-- build\world_map_bg.png (livre dans public/assets/), agrandissements de
-- controle dans assets-src\.apercu\.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local W, H = 960, 432
local C, hash, vnoise = px.hex, px.hash, px.vnoise
local K = 3   -- pixels par case de jeu pour les iles

-- ------------------------------------------------------------------ reperes
-- Ancres et trace du bus LUS dans WorldMapPanel.ts (DESTINATIONS), la
-- source de verite : le build echoue si une destination attendue manque.
--   ANCHORS : { id, x, y } de chaque destination.
--   BUS : routeVia de Luxembourg-Ville puis de DLR, bout a bout ; la route
--     de terre peinte passe EXACTEMENT par ces points (centre de la route,
--     meme pas que drawPixelDashes), les points ambres du bus tombent dessus.
local function readDestinations()
  local src = debug.getinfo(1, "S").source:gsub("^@", "")
  local path = src:match("^(.*)/[^/]*$") .. "/../../../src/game/ui/WorldMapPanel.ts"
  local f = io.open(path, "r") or error("illisible : " .. path, 0)
  local txt = f:read("a"); f:close()
  local body = txt:match("const DESTINATIONS[^=]*=%s*(%b[])") or error("WorldMapPanel.ts : DESTINATIONS introuvable", 0)
  local list, starts = {}, {}
  for pos in body:gmatch('()id:%s*"') do starts[#starts + 1] = pos end
  for k, s in ipairs(starts) do
    local block = body:sub(s, (starts[k + 1] or #body + 1) - 1)
    local id = block:match('id:%s*"([%w_]+)"')
    local ax, ay = block:match("ax:%s*(%d+)"), block:match("ay:%s*(%d+)")
    local d = { id = id, x = tonumber(ax), y = tonumber(ay) }
    local via = block:match("routeVia:%s*(%b[])")
    if via then
      d.via = {}
      for x, y in via:gmatch("%[%s*(%d+)%s*,%s*(%d+)%s*%]") do d.via[#d.via + 1] = { tonumber(x), tonumber(y) } end
    end
    list[id] = d
  end
  return list
end
local DEST = readDestinations()
local ANCHORS = {}
for _, id in ipairs({ "guilis", "dodo", "normandie", "luxembourg", "dlr", "audun", "soller", "moselle" }) do
  local d = DEST[id] or error("WorldMapPanel.ts : destination " .. id .. " absente", 0)
  ANCHORS[#ANCHORS + 1] = { id, d.x, d.y }
end
local A = {}
for _, a in ipairs(ANCHORS) do A[a[1]] = { a[2], a[3] } end
-- la Mer des Bulles et le continent : quelles ancres sont a terre
local LAND = { "normandie", "luxembourg", "dlr", "audun", "moselle" }

local BUS = {}
do
  local lux, dlr = DEST.luxembourg.via, DEST.dlr.via
  if not lux or not dlr then error("WorldMapPanel.ts : routeVia de Luxembourg-Ville ou de DLR absent", 0) end
  if lux[#lux][1] ~= dlr[1][1] or lux[#lux][2] ~= dlr[1][2] then error("routeVia de DLR ne part pas du bout de celui de Luxembourg-Ville", 0) end
  for _, p in ipairs(lux) do BUS[#BUS + 1] = p end
  for k = 2, #dlr do BUS[#BUS + 1] = dlr[k] end
  local function on(id) local a = A[id]; for _, p in ipairs(BUS) do if p[1] == a[1] and p[2] == a[2] then return true end end end
  if not (on("normandie") and on("luxembourg") and on("dlr")) then error("routeVia ne passe pas par Normandie, Luxembourg-Ville et DLR", 0) end
  local s = {}
  for _, p in ipairs(BUS) do s[#s + 1] = string.format("[%d, %d]", p[1], p[2]) end
  print("[info] route du bus (routeVia) = [" .. table.concat(s, ", ") .. "]")
end
-- traits droits dessines par le code, a garder lisibles : Bato (Guilis ->
-- Dodo, Guilis -> Normandie, sur la mer) et bus DLR -> Audun-le-Tiche ->
-- Port de Soller (busFrom : lignes droites)
local BOAT = {
  { A.guilis[1], A.guilis[2], A.dodo[1], A.dodo[2] },
  { A.guilis[1], A.guilis[2], A.normandie[1], A.normandie[2] },
  { A.audun[1], A.audun[2], A.soller[1], A.soller[2] },
}
local DLR_AUDUN = { { A.dlr[1], A.dlr[2] }, { A.audun[1], A.audun[2] } }
local AUDUN_SOLLER = { { A.audun[1], A.audun[2] }, { A.soller[1], A.soller[2] } }
-- Points de passage lisses (Catmull-Rom), arrondis a l'unite.
local function smooth(ctrl, per)
  local out = {}
  for k = 1, #ctrl - 1 do
    local p0, p1, p2, p3 = ctrl[math.max(1, k - 1)], ctrl[k], ctrl[k + 1], ctrl[math.min(#ctrl, k + 2)]
    for s = 0, per - 1 do
      local t = s / per
      local t2, t3 = t * t, t * t * t
      local function cr(a, b, c, d) return 0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3) end
      out[#out + 1] = { math.floor(cr(p0[1], p1[1], p2[1], p3[1]) + 0.5), math.floor(cr(p0[2], p1[2], p2[2], p3[2]) + 0.5) }
    end
  end
  out[#out + 1] = { ctrl[#ctrl][1], ctrl[#ctrl][2] }
  return out
end
-- Route de terre d'un bord a l'autre du continent : ROAD_W (bord ouest ->
-- Normandie), BUS (Normandie -> Luxembourg-Ville -> DLR), puis tout droit
-- de DLR a Audun-le-Tiche, sous le trait droit du bus (DLR_AUDUN), et
-- ROAD_E (Audun-le-Tiche -> bord est).
local ROAD_W = smooth({ { -8, 286 }, { 90, 280 }, { 180, 272 }, { A.normandie[1], A.normandie[2] } }, 4)
local ROAD_E = smooth({ { A.audun[1], A.audun[2] }, { 796, 248 }, { 870, 252 }, { 968, 262 } }, 4)
-- Est de la Moselle frontaliere (09/10/2026) : chemin tout droit depuis
-- Luxembourg-Ville, sous le trait droit du bus (busFrom : "luxembourg"), et
-- la riviere (la Moselle) qui descend du sud a la mer a l'ouest de la
-- clairiere ; deux ponts de planches la ou les routes la traversent.
local LUX_MOSELLE = { { A.luxembourg[1], A.luxembourg[2] }, { A.moselle[1], A.moselle[2] } }
local RIVER = smooth({ { 552, 440 }, { 546, 410 }, { 538, 384 }, { 541, 356 }, { 552, 330 }, { 560, 306 },
  { 566, 284 }, { 561, 262 }, { 566, 240 }, { 570, 210 } }, 6)

-- ------------------------------------------------------------------ palette
-- Eau, sable, herbe, chemin : celles de guilis.lua / dodo.lua (les iles
-- lointaines ressemblent aux vraies).
local P = {
  deep = C("1d3a86"), deepWave = C("2b52a6"), deepDark = C("172f6e"),
  sh = C("4cb3dd"), shDeep = C("3a98c8"), shWave = C("82d3ee"), foam = C("f2fbff"), foam2 = C("c4ecf8"),
  sand = C("f0d59c"), sandDk = C("e0c085"), sandLt = C("f9e8bf"), wet = C("dab97e"), lip1 = C("c29a62"), lip2 = C("d6b479"),
  grass = C("6cb64a"), grassMid = C("63ab44"), grassPale = C("78c052"), grassDk = C("58a03c"), grassLt = C("88cb5d"), rim = C("4a8a33"), grassSh = C("3f7a2d"),
  path = C("d3ad73"), pathDk = C("b8905a"), pathDk2 = C("a07c4b"),
  moss = C("306e36"), mossLt = C("387a3b"), mossRim = C("1f4a27"),
  bank = C("8a6a3e"),
}
local SHADE = {
  [P.grass] = C("4f9239"), [P.grassMid] = C("4a8a36"), [P.grassPale] = C("58a03f"), [P.grassDk] = C("447f31"), [P.grassLt] = C("5aa03f"), [P.rim] = C("3d7129"), [P.grassSh] = C("356426"),
  [P.sand] = C("d7b77b"), [P.sandDk] = C("c7a56b"), [P.sandLt] = C("dfc28a"), [P.wet] = C("c3a068"), [P.lip1] = C("a98552"), [P.lip2] = C("bd9a62"),
  [P.sh] = C("3a97c2"), [P.shDeep] = C("2f82b0"), [P.shWave] = C("5fb7da"), [P.foam] = C("c4e6f2"), [P.foam2] = C("9fd6ea"),
  [P.deep] = C("16306f"), [P.deepWave] = C("1f408a"), [P.deepDark] = C("12275c"),
  [P.path] = C("b8925c"), [P.pathDk] = C("a07c4b"), [P.pathDk2] = C("8e6d40"),
  [P.moss] = C("27592d"), [P.mossLt] = C("2e6332"), [P.mossRim] = C("193d20"),
}

-- ------------------------------------------------------------------ grilles
-- Meme code que GuilisIsland.ts / DodoIsland.ts (via guilis.lua / dodo.lua).
local Water, Sand, Grass, Flower, House, Pontoon, Rock, Door, Boat, Shallow, Reef, Moss, Tree =
  0, 1, 2, 3, 4, 5, 6, 12, 14, 15, 16, 17, 18

local function newGrid(TW, TH)
  local g = { TW = TW, TH = TH, tiles = {}, base = {} }
  for i = 0, TW * TH - 1 do g.tiles[i] = Water end
  function g.get(x, y)
    if x < 0 or y < 0 or x >= TW or y >= TH then return Water end
    return g.tiles[y * TW + x]
  end
  function g.set(x, y, t)
    if x < 0 or y < 0 or x >= TW or y >= TH then return end
    g.tiles[y * TW + x] = t
  end
  function g.fill(inner, outer, spread)
    local cx, cy = TW / 2, TH / 2
    for y = 0, TH - 1 do
      for x = 0, TW - 1 do
        local dx, dy = (x - cx) / (TW * spread), (y - cy) / (TH * spread)
        local d = dx * dx + dy * dy
        if d < inner then g.set(x, y, Grass) elseif d < outer then g.set(x, y, Sand) end
      end
    end
    for i = 0, TW * TH - 1 do g.base[i] = g.tiles[i] end
  end
  function g.shoreline()
    local list = {}
    for y = 0, TH - 1 do
      for x = 0, TW - 1 do
        if g.get(x, y) == Water then
          local near = false
          for dy = -2, 2 do
            for dx = -2, 2 do
              if not near and dx * dx + dy * dy <= 4 then
                local t = g.get(x + dx, y + dy)
                if t ~= Water and t ~= Reef then near = true end
              end
            end
          end
          if near then list[#list + 1] = { x, y } end
        end
      end
    end
    for _, p in ipairs(list) do g.set(p[1], p[2], Shallow) end
  end
  return g
end

-- Ile des Guilis (40x24)
local GU = newGrid(40, 24)
GU.fill(0.62, 1, 0.42)
for i = 0, 39 do
  local x = math.floor(((i * 73) % 97) / 97 * 40)
  local y = math.floor(((i * 151) % 89) / 89 * 24)
  if GU.get(x, y) == Grass then GU.set(x, y, Flower) end
end
for y = 6, 7 do for x = 17, 19 do GU.set(x, y, House) end end
GU.set(18, 7, Door)
for y = 19, 22 do GU.set(20, y, Pontoon) end
GU.set(20, 23, Boat)
GU.ROCKS = { { 11, 6 }, { 12, 6 }, { 29, 16 }, { 30, 17 } }
for _, p in ipairs(GU.ROCKS) do GU.set(p[1], p[2], Rock) end
GU.TREES = { { 9, 9 }, { 8, 12 }, { 10, 17 }, { 15, 5 }, { 24, 5 }, { 31, 8 }, { 33, 13 }, { 16, 19 } }
for _, p in ipairs(GU.TREES) do GU.set(p[1], p[2], Tree) end
GU.shoreline()
function GU.level(x, y)
  local t = GU.get(x, y)
  if t == Water then return 0 elseif t == Shallow then return 1 elseif t == Sand then return 2 end
  if t == Pontoon or t == Boat then
    local b = GU.base[y * 40 + x]
    if b == Sand then return 2 elseif b == Water then return 1 else return 3 end
  end
  return 3
end

-- Ile du Dodo (36x26)
local DO = newGrid(36, 26)
DO.fill(0.66, 1.02, 0.46)
DO.lagoon = {}
for y = 10, 19 do
  for x = 12, 24 do
    local edge = (x == 12 or x == 24) and (y == 10 or y == 19)
    if not edge and DO.get(x, y) ~= Water then DO.set(x, y, Shallow); DO.lagoon[y * 36 + x] = true end
  end
end
DO.REEFS = {}
do
  local gaps = { [6] = true, [7] = true, [14] = true, [15] = true, [22] = true, [23] = true }
  for i = 4, 29 do
    local x = 6 + math.floor(i * 0.9)
    local y = i - 1
    if not gaps[i] and DO.get(x, y) ~= Water then DO.set(x, y, Reef); DO.REEFS[#DO.REEFS + 1] = { x, y } end
  end
end
for y = 3, 11 do for x = 26, 34 do if DO.get(x, y) ~= Water then DO.set(x, y, Moss) end end end
for y = 19, 23 do DO.set(4, y, Pontoon) end
DO.set(4, 23, Boat)
for y = 18, 22 do for x = 2, 7 do if DO.get(x, y) == Water then DO.set(x, y, Sand) end end end
DO.ROCKS = { { 10, 5 }, { 11, 5 }, { 20, 23 }, { 31, 18 } }
for _, p in ipairs(DO.ROCKS) do DO.set(p[1], p[2], Rock) end
DO.TREES = { { 7, 9 }, { 6, 13 }, { 8, 17 }, { 17, 5 }, { 24, 8 }, { 27, 14 }, { 29, 15 }, { 14, 21 }, { 21, 21 } }
for _, p in ipairs(DO.TREES) do DO.set(p[1], p[2], Tree) end
DO.shoreline()
function DO.level(x, y)
  if x < 0 or y < 0 or x >= 36 or y >= 26 then return 0 end
  local i = y * 36 + x
  if DO.lagoon[i] then return 3 end
  local t = DO.tiles[i]
  if t == Water then return 0 elseif t == Shallow then return 1 elseif t == Sand then return 2 end
  if t == Pontoon then return (y >= 22) and 1 or 2 end
  if t == Boat then return 1 end
  if t == Rock or t == Reef or t == Tree then return (DO.base[i] == Sand) and 2 or 3 end
  return 3
end
function DO.mossAt(x, y)
  x = math.max(0, math.min(35, x)); y = math.max(0, math.min(25, y))
  return (DO.tiles[y * 36 + x] == Moss) and 1 or 0
end

-- controle : la grille du Dodo recalculee = celle du jeu (dump_map.ts)
do
  local src = debug.getinfo(1, "S").source:gsub("^@", "")
  local path = src:match("^(.*)/[^/]*$") .. "/../../cartes/dodo/grille_dodo.json"
  local f = io.open(path, "r") or error("grille illisible : " .. path, 0)
  local txt = f:read("a"); f:close()
  local list = txt:match('"tiles":%[([%d,]+)%]') or error("grille : pas de \"tiles\"", 0)
  local i, bad = 0, 0
  for v in list:gmatch("%d+") do
    if DO.tiles[i] ~= tonumber(v) then bad = bad + 1 end
    i = i + 1
  end
  if i ~= 36 * 26 or bad > 0 then error("grille du Dodo differente du jeu (" .. bad .. " cases)", 0) end
  print("[ok] grille du Dodo identique au jeu")
end

-- placement des iles (coin haut-gauche, en pixels de l'image) : l'ancre du
-- marqueur tombe sur la case (26,15) des Guilis (herbe au sud-est de la
-- maison) et sur la case (8,14) du Dodo (herbe a l'ouest du lagon)
GU.ox, GU.oy = 360 - 26 * K - 1, 184 - 15 * K - 1
DO.ox, DO.oy = 608 - 8 * K - 1, 128 - 14 * K - 1

local function bilerp(fn, fx, fy)
  local x0, y0 = math.floor(fx), math.floor(fy)
  local ax, ay = fx - x0, fy - y0
  local a = fn(x0, y0) * (1 - ax) + fn(x0 + 1, y0) * ax
  local b = fn(x0, y0 + 1) * (1 - ax) + fn(x0 + 1, y0 + 1) * ax
  return a * (1 - ay) + b * ay
end
-- niveau adouci (moyenne ponderee avec les 4 voisines) : a 3 px par case,
-- les escaliers de la grille se liraient en creneaux
for _, g in ipairs({ GU, DO }) do
  local raw = g.level
  local memo = {}
  g.levelSm = function(x, y)
    local key = (y + 4) * 64 + x + 4
    local v = memo[key]
    if not v then
      v = 0.5 * raw(x, y) + 0.125 * (raw(x - 1, y) + raw(x + 1, y) + raw(x, y - 1) + raw(x, y + 1))
      memo[key] = v
    end
    return v
  end
end
local function islandV(g, x, y)
  local fx, fy = (x + 0.5 - g.ox) / K - 0.5, (y + 0.5 - g.oy) / K - 0.5
  if fx < -3 or fy < -3 or fx > g.TW + 2 or fy > g.TH + 2 then return nil end
  return bilerp(g.levelSm, fx, fy)
end

-- Majorque (Port de Soller) : pas de grille de jeu a recopier (la carte de
-- Soller est la baie, pas l'ile) ; une petite ile dessinee d'apres la
-- silhouette de la vraie (pointe ouest de Sant Elm, cote nord-ouest droite
-- de la Tramuntana ou se niche le port, cap de Formentor au nord-est, baie
-- de Palma au sud-ouest), centree sur l'ancre. Niveau = distance signee au
-- contour lisse : herbe a plus de 4 px dans les terres, sable sur 4 px,
-- haut-fond sur 6 px au large, comme les rivages des Guilis et du Dodo.
local MA = { cx = A.soller[1], cy = A.soller[2] }
do
  local ctrl = {
    { -27, 0 }, { -21, -6 }, { -12, -11 }, { -1, -15 }, { 10, -18 }, { 16, -20 }, { 19, -14 },
    { 25, -11 }, { 31, -6 }, { 31, 3 }, { 25, 11 }, { 15, 17 }, { 6, 16 }, { 0, 11 },
    { -8, 9 }, { -16, 10 }, { -23, 6 },
  }
  local pts, n = {}, #ctrl
  for k = 1, n do
    local p0, p1, p2, p3 = ctrl[(k - 2) % n + 1], ctrl[k], ctrl[k % n + 1], ctrl[(k + 1) % n + 1]
    for s = 0, 5 do
      local t = s / 6
      local t2, t3 = t * t, t * t * t
      local function cr(a, b, c, d) return 0.5 * (2 * b + (-a + c) * t + (2 * a - 5 * b + 4 * c - d) * t2 + (-a + 3 * b - 3 * c + d) * t3) end
      pts[#pts + 1] = { MA.cx + cr(p0[1], p1[1], p2[1], p3[1]), MA.cy + cr(p0[2], p1[2], p2[2], p3[2]) }
    end
  end
  MA.pts = pts
  local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
  for _, p in ipairs(pts) do x0, y0, x1, y1 = math.min(x0, p[1]), math.min(y0, p[2]), math.max(x1, p[1]), math.max(y1, p[2]) end
  MA.x0, MA.y0, MA.x1, MA.y1 = x0 - 9, y0 - 9, x1 + 9, y1 + 9
end
-- distance signee au contour (negative a l'interieur)
local function majSd(px_, py_)
  local pts, inside, best = MA.pts, false, 1e9
  local j = #pts
  for i = 1, #pts do
    local a, b = pts[i], pts[j]
    if (a[2] > py_) ~= (b[2] > py_) and px_ < (b[1] - a[1]) * (py_ - a[2]) / (b[2] - a[2]) + a[1] then inside = not inside end
    local dx, dy = b[1] - a[1], b[2] - a[2]
    local t = math.max(0, math.min(1, ((px_ - a[1]) * dx + (py_ - a[2]) * dy) / (dx * dx + dy * dy)))
    local qx, qy = a[1] + dx * t - px_, a[2] + dy * t - py_
    best = math.min(best, qx * qx + qy * qy)
    j = i
  end
  best = math.sqrt(best)
  return inside and -best or best
end
local function majV(x, y)
  if x < MA.x0 or x > MA.x1 or y < MA.y0 or y > MA.y1 then return nil end
  local s = majSd(x + 0.5, y + 0.5)
  if s < 0 then return 1.5 - s / 4 end
  return 1.5 - s / 6
end

-- ------------------------------------------------------------------ continent
local function coastY(x)
  local base = 248 + (218 - 248) * (x - 176) / (784 - 176)
  return base + (vnoise(x, 0, 64, 11) - 0.5) * 16 + (vnoise(x, 0, 19, 12) - 0.5) * 5
end
local COAST = {}
for x = -2, W + 2 do COAST[x] = coastY(x + 0.5) end
local function contV(x, y)
  local d = y + 0.5 - COAST[x]
  if d < 0 then return 1.5 + d / 8, d elseif d < 3 then return 1.5 + d / 3, d end
  return 2.5 + (d - 3) / 10, d
end

-- ------------------------------------------------------------------ classes
-- 0 eau profonde, 1 haut-fond, 2 sable, 3 herbe, 5 lagon du Dodo
local field, cls, isl, mossM = {}, {}, {}, {}
local LAG = { x0 = DO.ox + 12 * K, y0 = DO.oy + 10 * K, x1 = DO.ox + 25 * K, y1 = DO.oy + 20 * K, r = 3 }
for y = 0, H - 1 do
  for x = 0, W - 1 do
    local v, d = contV(x, y)
    local who = "c"
    for _, g in ipairs({ GU, DO }) do
      local iv = islandV(g, x, y)
      if iv then
        iv = iv + (vnoise(x, y, 9, 21) - 0.5) * 0.18
        if iv > v then v = iv; who = g end
      end
    end
    local mv = majV(x, y)
    if mv then
      mv = mv + (vnoise(x, y, 9, 22) - 0.5) * 0.18
      if mv > v then v = mv; who = MA end
    end
    local i = y * W + x
    field[i] = v
    local c = (v < 0.5) and 0 or (v < 1.5) and 1 or (v < 2.5) and 2 or 3
    if who == DO and c == 3 then
      local qx = math.abs(x + 0.5 - (LAG.x0 + LAG.x1) / 2) - ((LAG.x1 - LAG.x0) / 2 - LAG.r)
      local qy = math.abs(y + 0.5 - (LAG.y0 + LAG.y1) / 2) - ((LAG.y1 - LAG.y0) / 2 - LAG.r)
      local sd = math.sqrt(math.max(qx, 0) ^ 2 + math.max(qy, 0) ^ 2) + math.min(math.max(qx, qy), 0) - LAG.r
      if sd < 0 then c = 5 end
      if c == 3 then
        local fx, fy = (x + 0.5 - DO.ox) / K - 0.5, (y + 0.5 - DO.oy) / K - 0.5
        if bilerp(DO.mossAt, fx, fy) > 0.5 then mossM[i] = true end
      end
    end
    cls[i] = c
    isl[i] = who
  end
end
local function clsAt(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return 0 end
  return cls[y * W + x]
end
local function contD(x, y) return y + 0.5 - COAST[math.max(-2, math.min(W + 2, x))] end

-- ------------------------------------------------------------------ outils
local function segDist(x, y, ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay
  local t = math.max(0, math.min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy)))
  local qx, qy = ax + dx * t - x, ay + dy * t - y
  return math.sqrt(qx * qx + qy * qy)
end
local function polyDist(x, y, pts)
  local best = 1e9
  for k = 1, #pts - 1 do
    best = math.min(best, segDist(x, y, pts[k][1], pts[k][2], pts[k + 1][1], pts[k + 1][2]))
  end
  return best
end
local function boatDist(x, y)
  local best = 1e9
  for _, s in ipairs(BOAT) do best = math.min(best, segDist(x, y, s[1], s[2], s[3], s[4])) end
  return best
end
-- zone occupee par un marqueur, le pion de Poulpette et le nom
local function nearAnchor(x, y, m)
  for _, a in ipairs(ANCHORS) do
    if x > a[2] - 26 - m and x < a[2] + 26 + m and y > a[3] - 34 - m and y < a[3] + 34 + m then return true end
  end
  return false
end
-- Ancres a terre : une clairiere de prairie (ni parcelles ni haies) sous le
-- medaillon, et rien de haut (arbre, colline) dans le cadre du marqueur, du
-- pion de Poulpette au-dessus (pieds 8 px au-dessus du centre) et du debut
-- du nom en dessous.
local function inMeadow(x, y)
  for _, id in ipairs(LAND) do
    local a = A[id]
    local nx, ny = (x + 0.5 - a[1]) / 21, (y + 0.5 - a[2] - 2) / 17
    if nx * nx + ny * ny + (vnoise(x, y, 11, 91) - 0.5) * 0.35 <= 1 then return true end
  end
  return false
end
local function clearRect(x0, y0, x1, y1)
  for _, id in ipairs(LAND) do
    local a = A[id]
    if x1 >= a[1] - 20 and x0 <= a[1] + 20 and y1 >= a[2] - 24 and y0 <= a[2] + 30 then return true end
  end
  return false
end
-- le titre « La Mer des Bulles » (haut gauche, pixels CSS) : sur le
-- telephone vise, et au repli densite 2 (vue decalee de -175, -79, 1,5 px
-- CSS par unite) ou il descend jusqu'a x 430, y 120 de l'image
local function underTitle(x, y) return x < 440 and y < 122 end

-- ------------------------------------------------------------------ sol
-- champs du continent : un patchwork de parcelles aux bords ondules,
-- separees par des haies
local function fieldId(x, y)
  local wx = x + (vnoise(x, y, 52, 31) - 0.5) * 20
  local wy = y + (vnoise(x, y, 46, 32) - 0.5) * 10
  local row = math.floor(wy / 21)
  local col = math.floor((wx + row * 17) / 36)
  return col, row
end
local HILLS = {
  { 646, 246, 20, 9 }, { 692, 244, 16, 7 }, { 806, 266, 18, 8 }, { 592, 262, 13, 6 },
  { 176, 318, 22, 9 }, { 452, 326, 18, 8 }, { 842, 300, 22, 10 },
}
for _, h in ipairs(HILLS) do
  if clearRect(h[1] - h[3], h[2] - h[4] - 3, h[1] + h[3], h[2] + h[4]) then
    error(string.format("colline (%d, %d) dans le cadre d'un marqueur", h[1], h[2]), 0)
  end
end
-- colline en vue 3/4 : un dessus eclaire (ellipse remontee de 3 px) et un
-- flanc sud a l'ombre, borde d'un liseré sombre
local function hillColor(x, y)
  for _, h in ipairs(HILLS) do
    local bx, by = (x + 0.5 - h[1]) / h[3], (y + 0.5 - h[2]) / h[4]
    if bx * bx + by * by <= 1 then
      local tx, ty = (x + 0.5 - h[1]) / (h[3] - 1), (y + 0.5 - h[2] + 3) / (h[4] - 0.5)
      if tx * tx + ty * ty <= 1 then
        local nz = math.sqrt(math.max(0, 1 - tx * tx - ty * ty))
        local I = px.shade(tx, ty, nz, px.LIGHT)
        if I > 0.86 then return P.grassLt elseif I > 0.62 then return P.grassPale
        elseif I > 0.30 then return P.grass else return P.grassMid end
      end
      if y + 0.5 > h[2] - 3 then
        local bx2, by2 = (x + 0.5 - h[1]) / h[3], (y + 1.5 - h[2]) / h[4]
        if bx2 * bx2 + by2 * by2 > 1 then return P.rim end
        return P.grassDk
      end
      return P.grass
    end
  end
end

local sol = {}
for y = 0, H - 1 do
  for x = 0, W - 1 do
    local i = y * W + x
    local c, v = cls[i], field[i]
    local col
    if c == 0 then
      col = P.deep
      -- mer plus sombre aux bords de l'image (le panneau remplit l'exterieur
      -- en #172f6e : pas de couture si l'ecran deborde)
      local e = math.min(x, W - 1 - x, y) - (vnoise(x, y, 23, 41) - 0.5) * 12
      if e < 14 then col = P.deepDark end
    elseif c == 1 then
      col = (v < 0.70) and P.shDeep or P.sh
      if v >= 0.70 and v < 0.78 and (x + y) % 2 == 0 then col = P.shDeep end
      if v > 1.36 then col = (hash(x, y, 8) < 0.6) and P.foam or P.shWave
      elseif v > 1.24 and hash(x, y, 9) < 0.22 then col = P.foam2 end
    elseif c == 2 then
      col = P.sand
      local h = hash(x, y, 10)
      if h < 0.03 then col = P.sandDk elseif h < 0.055 then col = P.sandLt end
      if v < 1.64 then col = P.wet end
      if clsAt(x, y - 1) == 3 then col = P.lip1 end
    elseif c == 5 then
      col = P.sh
    else
      col = P.grass
      if mossM[i] then
        col = (vnoise(x, y, 11, 51) > 0.62) and P.mossLt or P.moss
      elseif isl[i] == "c" then
        local d = contD(x, y)
        local hc = hillColor(x, y)
        if hc then
          col = hc
        elseif d > 9 + (vnoise(x, y, 17, 33) - 0.5) * 6 and not inMeadow(x, y) then
          local cx_, cy_ = fieldId(x, y)
          local r = hash(cx_, cy_, 34)
          if r < 0.34 then col = P.grass
          elseif r < 0.56 then col = P.grassMid
          elseif r < 0.72 then col = P.grassPale
          elseif r < 0.86 then
            col = P.sandDk   -- ble : sillons
            if (y + math.floor(x * 0.5)) % 3 == 0 then col = P.lip2 end
          else col = P.grassLt end
          -- haie entre deux parcelles
          local rx, ry = fieldId(x + 1, y)
          local dx_, dy_ = fieldId(x, y + 1)
          if rx ~= cx_ or ry ~= cy_ or dx_ ~= cx_ or dy_ ~= cy_ then col = P.grassSh end
        else
          -- prairie du bord de mer : herbe, quelques plages plus claires
          if vnoise(x, y, 30, 35) > 0.64 then col = P.grassPale end
        end
      else
        -- herbe des iles : unie, quelques touffes
        local hh = hash(x, y, 36)
        if hh < 0.025 then col = P.grassDk elseif hh < 0.04 then col = P.grassLt end
      end
      local n1, n2, n3, n4 = clsAt(x + 1, y), clsAt(x - 1, y), clsAt(x, y + 1), clsAt(x, y - 1)
      if n1 ~= 3 or n2 ~= 3 or n3 ~= 3 or n4 ~= 3 then col = mossM[i] and P.mossRim or P.rim end
      if mossM[i] and not (mossM[i + 1] and mossM[i - 1] and mossM[i + W] and mossM[i - W]) then col = P.mossRim end
    end
    sol[i] = col
  end
end

-- lagon du Dodo : berge de terre au nord (vue 3/4), ecume sur les autres rives
for y = LAG.y0, LAG.y1 do
  for x = LAG.x0, LAG.x1 do
    local i = y * W + x
    if cls[i] == 5 then
      if clsAt(x, y - 1) == 3 then sol[i] = P.bank
      elseif clsAt(x, y - 2) == 3 then sol[i] = P.shDeep
      elseif clsAt(x - 1, y) == 3 or clsAt(x + 1, y) == 3 or clsAt(x, y + 1) == 3 then sol[i] = P.foam end
    end
  end
end

local function put(x, y, col, onlyCls)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  local i = y * W + x
  if onlyCls and cls[i] ~= onlyCls then return end
  sol[i] = col
end

-- route de terre (sol) : 3 px, tons de chemin sombres, centree sur les memes
-- pixels que les points du bus (meme pas que drawPixelDashes)
local road = {}
local function roadLine(pts)
  for k = 1, #pts - 1 do
    local a, b = pts[k], pts[k + 1]
    local steps = math.max(1, math.floor(math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2) + 0.5))
    for s = 0, steps do
      local t = s / steps
      local cx = math.floor(a[1] + (b[1] - a[1]) * t + 0.5)
      local cy = math.floor(a[2] + (b[2] - a[2]) * t + 0.5)
      for dy = -1, 1 do
        for dx = -1, 1 do
          local x, y = cx + dx, cy + dy
          if x >= 0 and x < W and y >= 0 and y < H then road[y * W + x] = true end
        end
      end
    end
  end
end
-- la riviere (sol), avant les routes : eau claire de 3 a 4 px, berge sombre
-- d'1 px, quelques reflets ; elle traverse la plage jusqu'a la mer
local river = {}
do
  local rx0, rx1 = 520, 590
  for y = 200, H - 1 do
    for x = rx0, rx1 do
      local i = y * W + x
      if (cls[i] == 3 or cls[i] == 2) and isl[i] == "c" then
        local d = polyDist(x + 0.5, y + 0.5, RIVER)
        local wd = 1.5 + (H - y) / 260
        if d < wd then
          river[i] = "w"
          sol[i] = (hash(x, y, 140) < 0.05) and P.shWave or ((d < 0.7 and hash(x, y, 141) < 0.12) and P.foam2 or P.sh)
        elseif d < wd + 1 and cls[i] == 3 then
          river[i] = "b"
          sol[i] = P.rim
        end
      end
    end
  end
end
roadLine(ROAD_W); roadLine(BUS); roadLine(DLR_AUDUN); roadLine(ROAD_E); roadLine(LUX_MOSELLE)
-- controle : chaque point ambre du bus (memes pas que drawPixelDashes, de
-- Normandie a DLR puis tout droit jusqu'a Audun-le-Tiche) tombe au centre
-- de la route, c'est-a-dire sur une case de route dont les 4 voisines sont
-- aussi de la route
do
  local bad = 0
  local function check(pts)
    for k = 1, #pts - 1 do
      local a, b = pts[k], pts[k + 1]
      local steps = math.max(1, math.floor(math.sqrt((b[1] - a[1]) ^ 2 + (b[2] - a[2]) ^ 2) + 0.5))
      for s = 0, steps do
        local t = s / steps
        local x = math.floor(a[1] + (b[1] - a[1]) * t + 0.5)
        local y = math.floor(a[2] + (b[2] - a[2]) * t + 0.5)
        local i = y * W + x
        if not (road[i] and road[i - 1] and road[i + 1] and road[i - W] and road[i + W]) then bad = bad + 1 end
      end
    end
  end
  check(BUS); check(DLR_AUDUN); check(LUX_MOSELLE)
  if bad > 0 then error("trait du bus hors du centre de la route peinte (" .. bad .. " points)", 0) end
  print("[ok] trait du bus Normandie -> Luxembourg-Ville -> DLR -> Audun-le-Tiche (et Luxembourg-Ville -> Est de la Moselle) au centre de la route")
end
for key in pairs(road) do
  if cls[key] == 3 and isl[key] == "c" then
    local edge = not (road[key - 1] and road[key + 1] and road[key - W] and road[key + W])
    sol[key] = edge and P.pathDk2 or P.pathDk
  end
end
-- ponts de planches : la route sur la riviere, garde-corps sombres de part
-- et d'autre (sur l'eau et la berge seulement)
do
  local PLANK, PLANK_LT, RAIL = C("a8703f"), C("c48a50"), C("3b2418")
  local nb = 0
  for key in pairs(road) do
    if river[key] then
      local x, y = key % W, key // W
      sol[key] = ((x + y) % 3 == 0) and PLANK_LT or PLANK
      nb = nb + 1
    end
  end
  for key, v in pairs(river) do
    if not road[key] then
      for _, d in ipairs({ 1, -1, W, -W, W + 1, W - 1, -W + 1, -W - 1 }) do
        if road[key + d] and river[key + d] then sol[key] = RAIL; break end
      end
    end
  end
  if nb == 0 then error("riviere : aucun pont (elle ne croise plus les routes ?)", 0) end
  print("[ok] riviere de l'Est de la Moselle : " .. nb .. " px de ponts")
end

-- bulles et vaguelettes de la Mer des Bulles : semees a la main (cellules),
-- espacees, jamais sous un marqueur, un nom, le titre ou un trajet du Bato
local function deepOk(x0, y0, x1, y1, m)
  for y = y0 - m, y1 + m do
    for x = x0 - m, x1 + m do
      if clsAt(x, y) ~= 0 then return false end
    end
  end
  for y = y0, y1 do
    for x = x0, x1 do
      if nearAnchor(x, y, 4) or underTitle(x, y) or boatDist(x + 0.5, y + 0.5) < 7 then return false end
      local e = math.min(x, W - 1 - x, y)
      if e < 26 then return false end
    end
  end
  return true
end
-- a : anneau cote lumiere, b : anneau cote ombre, W : reflet
local BUBBLES = {
  { ".aab.", "aW..b", "a...b", "b...b", ".bbb." },
  { ".ab.", "aW.b", "a..b", ".bb." },
  { ".a.", "a.b", ".b." },
}
local BUB_COL = { a = P.shWave, b = P.sh, W = P.foam }
local taken = {}
local function stamp(x0, y0, rows)
  for j, row in ipairs(rows) do
    for k = 1, #row do
      local ch = row:sub(k, k)
      if ch ~= "." then put(x0 + k - 1, y0 + j - 1, BUB_COL[ch], 0) end
    end
  end
end
local nb = 0
for cy = 0, H // 26 do
  for cx = 0, W // 30 do
    if hash(cx, cy, 60) < 0.42 then
      local x0 = cx * 30 + math.floor(hash(cx, cy, 61) * 22)
      local y0 = cy * 26 + math.floor(hash(cx, cy, 62) * 18)
      -- grappe : une grosse bulle, une moyenne en haut a droite, parfois une petite
      local big = BUBBLES[(hash(cx, cy, 63) < 0.6) and 1 or 2]
      local third = hash(cx, cy, 64) < 0.5
      if deepOk(x0 - 1, y0 - 5, x0 + 10, y0 + 5, 2) then
        stamp(x0, y0, big)
        stamp(x0 + #big[1] + 1, y0 - 3, BUBBLES[3])
        if third then stamp(x0 + #big[1] + 4, y0 - 5 + math.floor(hash(cx, cy, 65) * 2), { "a" }) end
        nb = nb + 1
      end
    end
  end
end
-- vaguelettes : petits arcs de 3 px
local nw = 0
for cy = 0, H // 13 do
  for cx = 0, W // 21 do
    if hash(cx, cy, 70) < 0.40 then
      local x0 = cx * 21 + math.floor(hash(cx, cy, 71) * 16)
      local y0 = cy * 13 + math.floor(hash(cx, cy, 72) * 9)
      if deepOk(x0 - 1, y0 - 1, x0 + 7, y0 + 1, 2) then
        local wc = P.deepWave
        put(x0, y0, wc, 0); put(x0 + 1, y0 - 1, wc, 0); put(x0 + 2, y0, wc, 0)
        if hash(cx, cy, 73) < 0.5 then put(x0 + 3, y0 + 0, wc, 0); put(x0 + 4, y0 - 1, wc, 0); put(x0 + 5, y0, wc, 0) end
        nw = nw + 1
      end
    end
  end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
local shadow = {}
local function dput(x, y, col) decorCv:set(x, y, col) end
local function shadowEllipse(cx, cy, rx, ry) px.shadowEllipse(shadow, W, H, cx, cy, rx, ry) end
local LIGHT = px.light(-0.5, -0.75, 0.75)
local function blobs(ox, oy, list, ramp, lineCol, outCol, tex)
  px.blobs(decorCv, ox, oy, list, { ramp = ramp, line = lineCol, outline = outCol, tex = tex, light = LIGHT })
end

local LEAF = { C("2c6532"), C("3d8a3b"), C("59ab47"), C("8fd26b") }
local LEAF_LINE, LEAF_OUT = C("2a5a2f"), C("1b3d24")
local BARK = { C("3a2417"), C("5e3b22"), C("8a5a34") }
-- arbre vu de loin : couronne ronde (~7 px, 2,3 cases comme sur les cartes),
-- tronc d'1 px, ombre portee en bas a droite. (x, y) = pied du tronc.
local function tree(x, y, seed)
  shadowEllipse(x + 3, y, 4.5, 1.6)
  dput(x, y, BARK[2]); dput(x, y - 1, BARK[3])
  dput(x - 1, y, BARK[1]); dput(x + 1, y, BARK[1]); dput(x - 1, y - 1, BARK[1]); dput(x + 1, y - 1, BARK[1]); dput(x, y + 1, BARK[1])
  blobs(x + 0.5, y - 5, { { -1.2, -0.6, 2.3 }, { 1.3, -1.0, 2.3 }, { 0, 0.7, 2.9 } }, LEAF, LEAF_LINE, LEAF_OUT, seed)
end

-- maison des Guilis (toit rouge, cases 17-19 x 6-7) : 9 x 9 px
local HOUSE = {
  "...ooo...",
  "..oRRro..",
  ".oRRRrro.",
  "oRRRrrrro",
  "oddddddDo",
  "owwwwwwso",
  "owqwbwqso",
  "owwwbwwso",
  "ooooooooo",
}
local HOUSE_COL = {
  o = C("5e1a1e"), R = C("e46a5c"), r = C("c9443a"), d = C("9a2f2c"), D = C("5e1a1e"),
  w = C("f3e4c2"), s = C("dcc79e"), q = C("6a8fd8"), b = C("5e3b22"),
}
local function house(x0, y0)
  shadowEllipse(x0 + 7, y0 + 8, 5, 1.6)
  for j, row in ipairs(HOUSE) do
    for k = 1, #row do
      local ch = row:sub(k, k)
      if ch ~= "." then dput(x0 + k - 1, y0 + j - 1, HOUSE_COL[ch]) end
    end
  end
end

local STONE = { C("5c5d6e"), C("7f8193"), C("a3a6b5"), C("cdd0d9") }
local STONE_OUT = C("2e2f3b")
local function rock(x, y) blobs(x, y, { { 0, 0, 1.7 } }, STONE, STONE[1], STONE_OUT, nil) end
local REEF_R = { C("6b4a57"), C("936b79"), C("b88f98"), C("dcb8b8") }
local REEF_OUT = C("3b2530")
local function reef(x, y) blobs(x, y, { { 0, 0, 1.6 } }, REEF_R, REEF_R[1], REEF_OUT, nil) end

-- ponton (colonne de cases) et barque
local PL, PL_LT, PL_DK, PL_OUT = C("a8703f"), C("c48a50"), C("7a4c2a"), C("3b2418")
local function pontoon(x0, y0, y1)
  for y = y0, y1 do
    dput(x0 - 1, y, PL_OUT); dput(x0 + 3, y, PL_OUT)
    for x = x0, x0 + 2 do
      local col = PL
      if x == x0 then col = PL_LT elseif x == x0 + 2 then col = PL_DK end
      if (y - y0) % 3 == 2 then col = PL_DK end
      dput(x, y, col)
    end
  end
  for x = x0 - 1, x0 + 3 do dput(x, y0 - 1, PL_OUT) end
end
local BOATROWS = { ".ooooooo.", "oLLiiiLHo", ".oHHHHHo.", "..ooooo.." }
local BOAT_COL = { o = C("2e1a10"), L = C("b57640"), H = C("8e5630"), i = C("5a331b") }
local function barque(cx, y0)
  for j, row in ipairs(BOATROWS) do
    for k = 1, #row do
      local ch = row:sub(k, k)
      if ch ~= "." then dput(cx - 4 + k - 1, y0 + j - 1, BOAT_COL[ch]) end
    end
  end
end

local objs = {}
local function add(y, f) objs[#objs + 1] = { y = y, f = f } end
local function tileFoot(g, tx, ty) return g.ox + tx * K + 1, g.oy + ty * K + 2 end

-- Guilis
for k, p in ipairs(GU.TREES) do local x, y = tileFoot(GU, p[1], p[2]); add(y, function() tree(x, y, 80 + k) end) end
for _, p in ipairs(GU.ROCKS) do local x, y = tileFoot(GU, p[1], p[2]); add(y, function() rock(x + 0.5, y - 0.5) end) end
add(GU.oy + 8 * K - 1, function() house(GU.ox + 17 * K, GU.oy + 8 * K - 9) end)
-- sentier de la maison au ponton (1 px, sur l'herbe)
do
  local ax, ay = GU.ox + 18 * K + 1, GU.oy + 8 * K
  local bx, by = GU.ox + 20 * K + 1, GU.oy + 19 * K
  for y = ay, by do
    local t = (y - ay) / (by - ay)
    local x = math.floor(ax + (bx - ax) * t + math.sin(t * 3.1) * 1.2 + 0.5)
    if cls[y * W + x] == 3 then sol[y * W + x] = P.path end
  end
end
add(GU.oy + 23 * K, function() pontoon(GU.ox + 20 * K, GU.oy + 19 * K, GU.oy + 23 * K) end)
add(GU.oy + 24 * K + 2, function() barque(GU.ox + 20 * K + 1, GU.oy + 23 * K + 1) end)

-- Dodo
for k, p in ipairs(DO.TREES) do local x, y = tileFoot(DO, p[1], p[2]); add(y, function() tree(x, y, 90 + k) end) end
for _, p in ipairs(DO.ROCKS) do local x, y = tileFoot(DO, p[1], p[2]); add(y, function() rock(x + 0.5, y - 0.5) end) end
for _, p in ipairs(DO.REEFS) do local x, y = tileFoot(DO, p[1], p[2]); add(y, function() reef(x + 0.5, y - 0.5) end) end
add(DO.oy + 23 * K, function() pontoon(DO.ox + 4 * K, DO.oy + 19 * K, DO.oy + 23 * K) end)
add(DO.oy + 24 * K + 2, function() barque(DO.ox + 4 * K + 1, DO.oy + 23 * K + 1) end)
-- plants de cassonade dans le jardin de mousse (taches roses)
local PINK, PINK_DK, PINK_LT = C("f28cb1"), C("d9689a"), C("f9c3d6")
for _, s in ipairs({ { 880, 176 }, { 976, 240 }, { 944, 144 }, { 912, 304 }, { 1072, 272 } }) do
  local x = DO.ox + math.floor(s[1] / 32 * K)
  local y = DO.oy + math.floor(s[2] / 32 * K)
  dput(x - 1, y + 1, LEAF[3]); dput(x + 2, y + 1, LEAF[2])
  dput(x, y, PINK_LT); dput(x + 1, y, PINK); dput(x, y + 1, PINK); dput(x + 1, y + 1, PINK_DK)
end

-- Majorque : le port de Soller sur la cote nord-ouest (jetee de bois, un
-- voilier amarre, une maison ocre a volets verts et toit de tuiles), des
-- pins sur l'est et sur le cap de Formentor ; le centre de l'ile est sous le
-- medaillon, on n'y pose rien.
local SOL_HOUSE = {
  "..oooo..",
  ".oRRRro.",
  "oRRRrrro",
  "oddddddo",
  "owgwwgso",
  "owwwbwso",
  "owwwbwso",
  "oooooooo",
}
local SOL_COL = {
  o = C("5e1a1e"), R = C("ec8a52"), r = C("d8693c"), d = C("a8492a"),
  w = C("eebe6a"), s = C("c99442"), g = C("3d8a3b"), b = C("5e3b22"),
}
local SAILBOAT = {
  "....o....",
  "...oWo...",
  "...oWWo..",
  "...oWWWo.",
  "...oWssWo",
  "..ooooooo",
  "oLLLLLLHo",
  ".oHHHHHo.",
  "..ooooo..",
}
local SAIL_COL = { o = C("2e1a10"), W = P.foam, s = P.foam2, L = C("c48a50"), H = C("8e5630") }
local function stampDecor(x0, y0, rows, cols)
  for j, row in ipairs(rows) do
    for k = 1, #row do
      local ch = row:sub(k, k)
      if ch ~= "." then dput(x0 + k - 1, y0 + j - 1, cols[ch]) end
    end
  end
end
do
  local cx, cy = MA.cx, MA.cy
  -- jetee : du haut de la plage vers le large, au nord (11 px dans l'eau),
  -- le voilier amarre a son bout, en pleine eau (hors du medaillon)
  local jx = cx - 17
  local top = cy - 40
  while clsAt(jx + 1, top) < 2 do top = top + 1 end
  add(top + 2, function() pontoon(jx, top - 11, top + 2) end)
  -- (haut du voilier sous la ligne 69 : premiere ligne visible sur un grand
  -- ecran au zoom 4, ou le fond est rogne)
  add(top - 6, function() stampDecor(jx + 4, top - 14, SAILBOAT, SAIL_COL) end)
  if top - 14 < 70 then error("voilier de Majorque trop haut (ligne " .. (top - 14) .. ")", 0) end
  add(cy + 2, function() shadowEllipse(cx - 17, cy + 3, 4, 1.4); stampDecor(cx - 24, cy - 4, SOL_HOUSE, SOL_COL) end)
  for k, p in ipairs({ { 15, -9 }, { 19, 1 }, { 25, -2 }, { 14, 10 } }) do
    local x, y = cx + p[1], cy + p[2]
    add(y, function() tree(x, y, 120 + k) end)
  end
end

-- continent : bois, arbres isoles le long des haies
local WOODS = {
  { 672, 234, 44, 10 }, { 618, 236, 22, 8 }, { 812, 236, 30, 9 },
  { 196, 290, 26, 10 }, { 404, 326, 42, 13 }, { 570, 338, 34, 12 },
  { 822, 318, 44, 14 }, { 120, 336, 34, 12 }, { 300, 360, 30, 10 }, { 700, 360, 40, 12 },
  { 470, 262, 16, 6 },
}
local function woodAt(x, y)
  for _, w in ipairs(WOODS) do
    local nx, ny = (x - w[1]) / w[3], (y - w[2]) / w[4]
    if nx * nx + ny * ny + (vnoise(x, y, 13, 81) - 0.5) * 0.7 <= 1 then return true end
  end
  return false
end
local ntrees = 0
for gy = 0, H // 4 do
  for gx = 0, W // 5 do
    local x = gx * 5 + math.floor(hash(gx, gy, 82) * 4)
    local y = gy * 4 + math.floor(hash(gx, gy, 83) * 3)
    if y > 8 and y < H - 1 and clsAt(x, y) == 3 and isl[y * W + x] == "c" and contD(x, y) > 12 then
      -- pied ET couronne (centre 5 px au-dessus) loin des routes et des traits
      local ok = not clearRect(x - 4, y - 10, x + 4, y + 1) and polyDist(x, y - 4, AUDUN_SOLLER) > 6
      if ok and (polyDist(x, y, RIVER) <= 5 or polyDist(x, y - 5, RIVER) <= 5) then ok = false end
      for _, r in ipairs({ BUS, ROAD_W, ROAD_E, DLR_AUDUN, LUX_MOSELLE }) do
        if ok and (polyDist(x, y, r) <= 5 or polyDist(x, y - 5, r) <= 6) then ok = false end
      end
      local inWood = woodAt(x, y)
      if ok and (inWood and hash(gx, gy, 84) < 0.8 or (not inWood and hash(gx, gy, 85) < 0.018)) then
        add(y, function() tree(x, y, 100 + gx + gy) end)
        ntrees = ntrees + 1
      end
    end
  end
end

table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end

-- ombres portees : sous le decor, et 1 px d'ombre des terres sur l'eau cote
-- sud-est (lumiere en haut a gauche)
for y = 1, H - 1 do
  for x = 1, W - 1 do
    local i = y * W + x
    if (cls[i] == 0 or cls[i] == 1) and (cls[i - W - 1] == 2 or cls[i - W - 1] == 3) and cls[i - W] ~= 0 then shadow[i] = true end
  end
end
local solCv = px.canvas(W, H)
solCv.p = sol
px.applyShadow(solCv, shadow, SHADE)

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/world_map_bg", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})
local prev = app.params.preview or out
px.zoom(prev .. "/world_map_bg_guilis_x4.png", flat, 4, GU.ox - 10, GU.oy - 10, 140, 92)
px.zoom(prev .. "/world_map_bg_dodo_x4.png", flat, 4, DO.ox - 10, DO.oy - 6, 128, 92)
px.zoom(prev .. "/world_map_bg_ouest_x3.png", flat, 3, 150, 200, 300, 150)
px.zoom(prev .. "/world_map_bg_est_x3.png", flat, 3, 470, 200, 340, 150)
px.zoom(prev .. "/world_map_bg_majorque_x4.png", flat, 4, MA.cx - 70, MA.cy - 40, 140, 80)
px.zoom(prev .. "/world_map_bg_moselle_x3.png", flat, 3, 470, 200, 200, 232)

local counts, ncol = {}, 0
for y = 0, H - 1 do for x = 0, W - 1 do local v = flat:getPixel(x, y); if not counts[v] then counts[v] = true; ncol = ncol + 1 end end end
print(string.format("[ok] world_map_bg : %dx%d, %d couleurs, %d grappes de bulles, %d vaguelettes, %d arbres", W, H, ncol, nb, nw, ntrees))
end)
