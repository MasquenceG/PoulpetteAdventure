-- @livrable
-- Port de Soller (Majorque), septieme carte de PoulpetteAdventure, en vrai
-- pixel art.
--
--   .\assets-src\build.ps1 -Filtre cartes\soller
--   (ou : .\ase.ps1 lua assets-src\cartes\soller\soller.lua --out assets-src\cartes\soller\build)
--
-- 1920x1408 : 60x44 cases de 32, 1 pixel = 1 unite monde. Creation originale
-- d'apres GAME_DESIGN.md (section 4) : une crique, Â« mer a gauche, pave
-- partout ailleurs Â», baie en fer a cheval, petite plage, promenade pavee,
-- palmiers en pots, barques de pecheurs, facades ocre aux volets verts. Grand
-- soleil, couleurs vives : l'exact oppose d'Audun-le-Tiche.
--
-- La mer suit EXACTEMENT ses cases (la Meduse est aquatique : elle ne quitte
-- jamais les cases Tile.Water, GameMap.leavesWater) : le rivage reste en
-- escalier case par case, adouci seulement par l'ecume. Rien de solide n'est
-- peint sur une case praticable : le decor Â« vivant Â» (linge, stores, pots de
-- fleurs, bougainvilliers, terrasses) est accroche aux facades et au pourtour,
-- le reste est a plat (serviettes, mosaique de la promenade, petales,
-- marelle).
--
-- La grille est recalculee exactement comme Soller.ts / GameMap.ts (lecture
-- seule du jeu), puis comparee case par case a grille_soller.json, exportee du
-- jeu par :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts soller > assets-src/cartes/soller/grille_soller.json"
-- (a refaire si Soller.ts change). Au moindre ecart, le build echoue.
--
-- Sorties : map_soller.png (le fond) et l'avant-plan 2.5D map_soller_avant.png
-- + .json (cartes/avant.lua : toits, facades et palmes au-dessus de yb - 32),
-- copies a la main dans public/assets/.
--
-- Ce qui n'est PAS peint (le moteur le pose) : l'arret de bus (prop_bus, case
-- 55,38 laissee libre), les monstres. Les teintes des sprites que les tests
-- de fumee comptent a l'ecran (Meduse, Touriste) et les couleurs des tuiles
-- placeholder n'apparaissent nulle part sur la carte : controle a la fin.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local TW, TH, T = 60, 44, 32
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille
-- La porte de l'Hotel est posee fermee (DoorClosed = 20) : etat de la carte au
-- chargement, avant Soller.ts::unlockHotel() (paella en poche -> DoorHotel = 76).
local Water, Sand, Tree, Bus, WarmPavement, OchreWall, DoorClosed, DoorRestaurant = 0, 1, 18, 38, 74, 75, 20, 77
local tiles = {}
local function get(x, y)
  if x < 0 or y < 0 or x >= TW or y >= TH then return OchreWall end
  return tiles[y * TW + x]
end
local function set(x, y, t)
  if x < 0 or y < 0 or x >= TW or y >= TH then return end
  tiles[y * TW + x] = t
end
local function fillRect(x0, y0, x1, y1, t) for y = y0, y1 do for x = x0, x1 do set(x, y, t) end end end
local function round(v) return math.floor(v + 0.5) end
-- Math.round de JavaScript (demi vers +infini) : identique pour ces valeurs positives
local function shoreX(y)
  local t = (y - 22) / 21
  return 7 + round(7 * (1 - t * t))
end
fillRect(0, 0, TW - 1, TH - 1, WarmPavement)
for y = 1, TH - 2 do
  local w = shoreX(y)
  fillRect(0, y, w, y, Water)
  fillRect(w + 1, y, w + 3, y, Sand)
end
for x = 0, TW - 1 do
  set(x, 0, (x <= shoreX(1)) and Water or OchreWall)
  set(x, TH - 1, (x <= shoreX(TH - 2)) and Water or OchreWall)
end
for y = 0, TH - 1 do set(TW - 1, y, OchreWall) end
local PALMS = {}
for y = 5, TH - 4, 5 do set(shoreX(y) + 7, y, Tree); PALMS[#PALMS + 1] = { shoreX(y) + 7, y } end
local BUILDINGS = {
  { id = "hotel", x0 = 30, y0 = 12, x1 = 41, y1 = 19, door = DoorClosed },
  { id = "restaurant", x0 = 19, y0 = 28, x1 = 26, y1 = 33, door = DoorRestaurant },
}
for _, b in ipairs(BUILDINGS) do
  fillRect(b.x0, b.y0, b.x1, b.y1, OchreWall)
  b.doorCol = (b.x0 + b.x1) // 2
  set(b.doorCol, b.y1, b.door)
end
local DECOR = {
  { x0 = 24, y0 = 4, x1 = 31, y1 = 9 },
  { x0 = 34, y0 = 4, x1 = 42, y1 = 9 },
  { x0 = 46, y0 = 4, x1 = 56, y1 = 9 },
  { x0 = 46, y0 = 12, x1 = 56, y1 = 17 },
  { x0 = 24, y0 = 12, x1 = 27, y1 = 17 },
  { x0 = 46, y0 = 21, x1 = 55, y1 = 26 },
  { x0 = 30, y0 = 24, x1 = 40, y1 = 28 },
  { x0 = 30, y0 = 34, x1 = 40, y1 = 38 },
  { x0 = 44, y0 = 29, x1 = 52, y1 = 33 },
  { x0 = 24, y0 = 36, x1 = 28, y1 = 41 },
}
for _, b in ipairs(DECOR) do fillRect(b.x0, b.y0, b.x1, b.y1, OchreWall) end
set(55, 38, Bus)
-- Stand de glace « Gelats Sóller » (Soller.ts::STAND) : deux cases solides
-- Tile.IceStand sur la promenade. NON peint : le moteur y pose
-- prop_stand_glace (Game.ts::drawGlaceStand) ; le Glacier se tient derriere,
-- sur la case du dessus. Cases et emplacement du Glacier laisses libres
-- (controle plus bas).
local IceStand = 103
local STAND = { tx = 19, ty = 22, w = 2 }
for i = 0, STAND.w - 1 do set(STAND.tx + i, STAND.ty, IceStand) end

-- Hauts-fonds (Soller.ts : addShallowShoreline(2)) : l'eau a 2 cases ou moins
-- (distance euclidienne) d'une case non-eau devient Tile.Shallow (15) dans le
-- jeu. Ici `tiles` reste en Water pour le dessin de la mer (le degrade peint
-- couvre deja ces cases : turquoise puis bleu clair jusqu'a ~64 px du sable) ;
-- le controle 1 compare la grille du jeu avec Water -> Shallow applique.
-- Hors carte = pas de terre (comme GameMap.get cote jeu).
local Shallow = 15
local SHALLOW = {}
do
  local R = 2
  for y = 0, TH - 1 do
    for x = 0, TW - 1 do
      if tiles[y * TW + x] == Water then
        local near = false
        for dy = -R, R do
          for dx = -R, R do
            if dx * dx + dy * dy <= R * R then
              local nx, ny = x + dx, y + dy
              if nx >= 0 and ny >= 0 and nx < TW and ny < TH and tiles[ny * TW + nx] ~= Water then near = true end
            end
          end
        end
        if near then SHALLOW[y * TW + x] = true end
      end
    end
  end
end

-- controle 1 : grille identique a celle du jeu (grille_soller.json, ou grille=<json>)
do
  local path = app.params.grille
  if not path then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    path = src:match("^(.*)/[^/]*$") .. "/grille_soller.json"
  end
  local f = io.open(path, "r") or error("grille illisible : " .. path, 0)
  local txt = f:read("a"); f:close()
  local list = txt:match('"tiles":%[([%d,]+)%]') or error("grille : pas de \"tiles\"", 0)
  local i, ecarts = 0, {}
  for v in list:gmatch("%d+") do
    local t = tonumber(v)
    local attendu = SHALLOW[i] and Shallow or tiles[i]
    if attendu ~= t then ecarts[#ecarts + 1] = string.format("(%d,%d) jeu=%d script=%d", i % TW, i // TW, t, attendu or -1) end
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
  d = px.pc.rgba(math.floor(r * 0.76), math.floor(g * 0.78), math.floor(b * 0.86))
  DARK[c] = d
  return d
end

-- ------------------------------------------------------------------ palette
local P = {
  -- mer mediterraneenne : du turquoise du bord au bleu du large
  deep = C("1d5b98"), deep2 = C("2066a4"), mid = C("2878b4"), shallow = C("3594c0"), turq = C("4cb2c6"), turq2 = C("5ec0cc"),
  foam = C("e8f6f2"), foamSh = C("b6e0e2"), spark = C("f8fdfc"), ripple = C("6ec8d6"),
  -- sable
  sand = C("eed6a0"), sandAlt = C("e8cf96"), sandLt = C("f6e2b4"), sandDk = C("d8bc80"), wet = C("c8aa72"), wetDk = C("b0925e"),
  -- pave chaud : dalles de pierre doree
  flag = C("dcc49a"), flagAlt = C("d4bb90"), flagLt = C("e6d0a8"), flagJ = C("b89e74"), flagDk = C("c8ae84"),
  -- promenade : pierre claire et mosaique de vagues
  prom = C("ece0c8"), promAlt = C("e4d8be"), promJ = C("cbbd9e"), wave = C("3c78b4"), waveLt = C("6aa0d0"),
  curb = C("f4ecd8"), curbSh = C("b8a888"),
}

-- ------------------------------------------------------------------ sol
local sol, zone = {}, {}
local ZW, ZS, ZP, ZM = 1, 2, 3, 4                -- mer, sable, pave, promenade
local function isWater(tx, ty) return get(tx, ty) == Water end
local function isSand(tx, ty) return get(tx, ty) == Sand end
-- distance (px) au bord de la zone des cases fn, coins compris
local function edgeDist(x, y, fn)
  local tx, ty = x // T, y // T
  local lx, ly = x % T, y % T
  local e = 99
  if not fn(tx - 1, ty) and lx < e then e = lx end
  if not fn(tx, ty - 1) and ly < e then e = ly end
  if not fn(tx + 1, ty) and 31 - lx < e then e = 31 - lx end
  if not fn(tx, ty + 1) and 31 - ly < e then e = 31 - ly end
  for _, d in ipairs({ { -1, -1, lx, ly }, { 1, -1, 31 - lx, ly }, { -1, 1, lx, 31 - ly }, { 1, 1, 31 - lx, 31 - ly } }) do
    if not fn(tx + d[1], ty + d[2]) then
      local dd = math.sqrt(d[3] * d[3] + d[4] * d[4])
      if dd < e then e = dd end
    end
  end
  return e
end
local function waterIn(tx, ty) return tx < 0 or ty < 0 or ty >= TH or isWater(tx, ty) end
local function flag(x, y)
  local row = y // 16
  local off = (row % 2) * 12
  local u, w = (x + off) % 24, y % 16
  if u == 23 or w == 15 then return P.flagJ end
  local id = hash((x + off) // 24, row, 2101)
  local col = (id < 0.25) and P.flagAlt or ((id > 0.88) and P.flagLt or P.flag)
  if w == 0 and col ~= P.flagLt then col = P.flagLt end
  if w == 14 and id > 0.5 then col = P.flagDk end
  return col
end
-- rivage lisse (meme formule que shoreX, sans arrondi) : la promenade et le
-- degrade de la mer le suivent, seules les cases restent en escalier
local function shoreSmooth(y)
  local t = (y / T - 0.5 - 22) / 21
  return 7 + 7 * (1 - t * t)
end
-- promenade : larges dalles claires, frise de vagues en mosaique, bord
-- droit en courbe douce (purement visuel : ce sont des cases de pave)
local function promRight(y) return math.floor((shoreSmooth(y) + 7.3) * T) end
local function promenade(x, y, x0)
  local r = promRight(y)
  local fx = x - x0
  local wv = math.floor(math.sin(y / 44 * 2 * math.pi) * 5 + 0.5)
  local dx = x - (r - 34 + wv)
  if math.abs(dx) <= 1 then return P.wave end
  if math.abs(dx) == 2 then return P.waveLt end
  if r - x <= 2 then return (r - x == 0) and P.curbSh or P.curb end
  local u, w = x % 32, y % 32
  if u == 0 or w == 0 then return P.promJ end
  return (hash(x // 32, y // 32, 2102) < 0.3) and P.promAlt or P.prom
end

for y = 0, H - 1 do
  local ty = y // T
  local sx = (ty >= 1 and ty <= TH - 2) and shoreX(ty) or ((ty == 0) and shoreX(1) or shoreX(TH - 2))
  for x = 0, W - 1 do
    local tx = x // T
    local t = get(tx, ty)
    local i = y * W + x
    local z, col
    if t == Water then
      z = ZW
      -- profondeur : distance au rivage (cases non-eau)
      local e = edgeDist(x, y, waterIn)
      if e >= 99 then e = 1e9 end      -- 99 = aucune case de sable voisine
      -- profondeur : distance au rivage lisse (au moins 12 px dans l'eau),
      -- bornee par la distance aux cases de sable voisines (ecume)
      local hd = math.max((shoreSmooth(y) + 1) * T - x, 0) + 12
      local d = math.min(e, hd)
      local wob = (vnoise(x, y, 11, 2103) - 0.5) * 3
      local wob2 = math.sin(y / 41) * 5 + math.sin(y / 17) * 2
      if d + wob < 3 then col = P.foam
      elseif d + wob < 5 then col = P.foamSh
      elseif d + wob2 < 18 then col = P.turq2
      elseif d + wob2 < 44 then col = P.turq
      elseif d + wob2 < 96 then col = P.shallow
      elseif d + wob2 < 180 then col = P.mid
      else
        -- houle du large : longues lignes douces, pas de taches
        local sw = (y + math.floor(math.sin(x / 37) * 4 + 0.5)) % 22
        col = (sw == 0 and hash(x // 29, y // 22, 2104) < 0.6) and P.deep2 or P.deep
      end
    elseif t == Sand then
      z = ZS
      local e = edgeDist(x, y, function(a, b) return not waterIn(a, b) end)
      if e < 3 then col = P.wetDk
      elseif e < 8 then col = P.wet
      else
        local h = hash(x, y, 2105)
        col = (vnoise(x, y, 30, 2106) > 0.62) and P.sandAlt or P.sand
        if h < 0.04 then col = P.sandDk elseif h > 0.97 then col = P.sandLt end
      end
    elseif tx >= sx + 4 and x <= promRight(y) and ty >= 1 and ty <= TH - 2 then
      z = ZM; col = promenade(x, y, (sx + 4) * T)
      -- bordure de pierre cote plage
      if x - (sx + 4) * T < 3 then col = (x - (sx + 4) * T == 2) and P.curbSh or P.curb end
    else
      z = ZP; col = flag(x, y)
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

-- mer : vaguelettes, etincelles de soleil, ronds d'ecume
for k = 1, 1400 do
  local x = math.floor(hash(k, 1, 2110) * 500)
  local y = math.floor(hash(k, 2, 2111) * H)
  if zoneAt(x, y) == ZW and zoneAt(x + 8, y) == ZW then
    local c = sol[y * W + x]
    if c == P.mid or c == P.deep or c == P.deep2 or c == P.shallow then
      local len = 3 + math.floor(hash(k, 3, 2112) * 5)
      for j = 0, len - 1 do sput(x + j, y, P.ripple, ZW) end
      if hash(k, 4, 2113) < 0.3 then sput(x + 1, y - 1, P.spark, ZW); sput(x + 2, y - 1, P.spark, ZW) end
    end
  end
end
-- sable : coquillages, empreintes de pas, rateau de sable sec
for k = 1, 500 do
  local x = 200 + math.floor(hash(k, 5, 2114) * 400)
  local y = math.floor(hash(k, 6, 2115) * H)
  if zoneAt(x, y) == ZS and zoneAt(x + 3, y + 2) == ZS then
    local r = hash(k, 7, 2116)
    if r < 0.25 then sput(x, y, C("f6eee0")); sput(x + 1, y, C("e0b8a8"))          -- coquillage
    elseif r < 0.6 then sput(x, y, P.sandDk); sput(x + 1, y + 1, P.sandDk); sput(x + 3, y + 4, P.sandDk); sput(x + 4, y + 5, P.sandDk)  -- pas
    end
  end
end
-- serviettes de plage a plat (rayees), seaux et pelles
local function towel(x0, y0, w, h, c1, c2)
  for y = y0, y0 + h - 1 do for x = x0, x0 + w - 1 do
    if zoneAt(x, y) == ZS then
      local c = ((x - x0) // 4 % 2 == 0) and c1 or c2
      if y == y0 or y == y0 + h - 1 then c = darker(c1) end
      sput(x, y, c)
    end
  end end
end
local TOWELS = {
  { 9, 22, C("e85a5a"), C("f6f0e6") }, { 10, 30, C("3a8ac8"), C("f6e05a") }, { 8, 13, C("4ab07a"), C("f6f0e6") },
  { 7, 37, C("f08a40"), C("f6f0e6") },
}
for _, tw in ipairs(TOWELS) do
  local ty = tw[2]
  local sx = shoreX(ty)
  towel((sx + 1) * T + 18, ty * T + 4, 18, 26, tw[3], tw[4])
end
-- chateau de sable et seau
do
  local ty = 26
  local x0, y0 = (shoreX(ty) + 2) * T + 6, ty * T + 10
  for y = y0, y0 + 9 do for x = x0, x0 + 12 do
    local d = math.abs(x - x0 - 6) + (y0 + 9 - y) * 0.6
    if d < 7 then sput(x, y, (x < x0 + 6) and P.sandLt or P.sandDk) end
  end end
  for x = x0 + 1, x0 + 11, 4 do sput(x, y0 + 2, P.sandDk); sput(x, y0 + 3, P.sandDk) end
  for y = y0 + 4, y0 + 9 do for x = x0 + 16, x0 + 21 do sput(x, y, (x == x0 + 16) and C("f6d34a") or C("e0b030")) end end
end

-- dalles : petales de bougainvillier sous les facades, marelle a la craie, plaques
for _, b in ipairs(DECOR) do
  local y0 = (b.y1 + 1) * T
  for k = 1, 40 do
    local x = b.x0 * T + math.floor(hash(k, b.x0, 2120) * (b.x1 - b.x0 + 1) * T)
    local y = y0 + math.floor(hash(k, b.y0, 2121) * 22)
    if zoneAt(x, y) == ZP then sput(x, y, (hash(k, 3, 2122) < 0.5) and C("e04888") or C("c8306e")) end
  end
end
do  -- marelle a la craie devant le restaurant
  local x0, y0 = 28 * T + 4, 31 * T + 2
  local cells = { { 0, 0 }, { 0, 1 }, { -1, 2 }, { 1, 2 }, { 0, 3 }, { -1, 4 }, { 1, 4 }, { 0, 5 } }
  for _, c in ipairs(cells) do
    local cx, cy = x0 + c[1] * 12, y0 + c[2] * 10
    for x = cx, cx + 11 do sput(x, cy, C("f8f6f0"), ZP); sput(x, cy + 9, C("f8f6f0"), ZP) end
    for y = cy, cy + 9 do sput(cx, y, C("f8f6f0"), ZP); sput(cx + 11, y, C("f8f6f0"), ZP) end
  end
end
local function manhole(cx, cy)
  for y = cy - 6, cy + 6 do for x = cx - 6, cx + 6 do
    local d = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
    if d <= 6 then sput(x, y, (d > 5) and C("6a6250") or ((((x + y) % 4) == 0) and C("8a8270") or C("9a9280"))) end
  end end
end
manhole(29 * T, 21 * T); manhole(44 * T, 20 * T + 8); manhole(50 * T, 36 * T)
-- quai de l'arret de bus (case 55,38 et voisines) : dalles grises, bande podotactile
do
  local x0, x1, y0, y1 = 53 * T + 4, 59 * T - 1, 37 * T + 4, 40 * T - 4
  for y = y0, y1 do for x = x0, x1 do
    local u, w = (x - x0) % 16, (y - y0) % 16
    local c = (u == 15 or w == 15) and C("a8a090") or C("c8c0ae")
    if x == x0 or y == y0 then c = P.curb elseif y == y1 then c = P.curbSh end
    sput(x, y, c)
  end end
  for y = y0 + 3, y1 - 3 do for x = x0 + 3, x0 + 7 do sput(x, y, ((x + y) % 2 == 0) and C("e8d878") or C("d6c460")) end end
end

-- rails du tramway de Soller, noyes dans le pave (a plat), le long de la
-- rangee 20, de la promenade au mur d'enceinte ; paves gris entre les rails
local RAIL_Y = { 20 * T + 9, 20 * T + 22 }
local RAIL_X0 = promRight(20 * T + 16) + 8
do
  for y = RAIL_Y[1] - 3, RAIL_Y[2] + 3 do
    for x = RAIL_X0, (TW - 1) * T - 1 do
      if zoneAt(x, y) == ZP then
        local c
        if y == RAIL_Y[1] or y == RAIL_Y[2] then c = C("c4c8cc")
        elseif y == RAIL_Y[1] + 1 or y == RAIL_Y[2] + 1 then c = C("6e6c66")
        elseif y > RAIL_Y[1] + 1 and y < RAIL_Y[2] then
          local row = (y - RAIL_Y[1] - 2) // 5
          local u = (x + (row % 2) * 4) % 8
          c = (u == 0 or (y - RAIL_Y[1] - 2) % 5 == 4) and C("a89c84") or ((hash((x + (row % 2) * 4) // 8, row, 2130) < 0.4) and C("c4b898") or C("bcb090"))
        else
          c = ((y == RAIL_Y[1] - 1) or (y == RAIL_Y[2] + 2)) and C("a89c84") or nil
        end
        if c then sput(x, y, c) end
      end
    end
  end
end
-- trottoir de pierre claire au pied de chaque facade (a plat)
do
  local all = {}
  for _, b in ipairs(DECOR) do all[#all + 1] = b end
  for _, b in ipairs(BUILDINGS) do all[#all + 1] = b end
  for _, b in ipairs(all) do
    local y0 = (b.y1 + 1) * T
    for y = y0, y0 + 11 do for x = b.x0 * T - 6, (b.x1 + 1) * T + 5 do
      if zoneAt(x, y) == ZP then
        local c = ((x // 24) % 2 == 0 or x % 24 ~= 0) and P.promAlt or P.promJ
        if y == y0 + 10 then c = P.curb elseif y == y0 + 11 then c = P.curbSh end
        sput(x, y, c)
      end
    end end
  end
end
-- rose des vents en mosaique sur la placette (a plat)
do
  local cx, cy = 25 * T + 16, 24 * T + 16
  for y = cy - 48, cy + 48 do for x = cx - 48, cx + 48 do
    if zoneAt(x, y) == ZP then
      local dx, dy = x + 0.5 - cx, y + 0.5 - cy
      local r = math.sqrt(dx * dx + dy * dy)
      local c
      if r <= 46 then
        if r > 44 then c = P.promJ
        elseif r > 40 then c = ((math.floor(math.atan(dy, dx) * 40 / math.pi) % 2) == 0) and P.wave or P.waveLt
        elseif r > 39 then c = P.promJ
        else
          local a = math.atan(dy, dx)
          local ph = (a / (math.pi / 4)) % 1
          local tri = math.abs(ph - 0.5) * 2
          local rs = 12 + 26 * tri ^ 2
          if r < 4 then c = P.wave
          elseif r <= rs then c = (ph < 0.5) and C("c8703f") or C("e8b860")
          else c = P.prom end
        end
      end
      if c then sput(x, y, c) end
    end
  end end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
-- avant-plan 2.5D (cartes/avant.lua) : chaque maison et chaque palmier est peint sous AV.obj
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

local BOUT = C("2a1c24")
local STONE = { C("9a8a70"), C("b8a888"), C("d4c4a2"), C("eadcbc") }
local RENDERS = {
  ocre = { C("a8743a"), C("c8904a"), C("e0aa5e"), C("f0c47a") },
  jaune = { C("b08a3a"), C("d0a84e"), C("e8c466"), C("f6da88") },
  rose = { C("b0705e"), C("cc8c78"), C("e2a892"), C("f2c4b0") },
  blanc = { C("b8b0a0"), C("d8d0be"), C("eee8d8"), C("faf6ea") },
  saumon = { C("b8664a"), C("d4825e"), C("e8a078"), C("f6bc96") },
}
local ROOF = { C("6a2e1c"), C("8e3e24"), C("b0522e"), C("cc6a3e") }
local GREEN = { C("2e5a3a"), C("3e7a4a"), C("5a9a5e") }
local GLASS, GLASS_LT, GLASS_DK, GLINT = C("4a7aa0"), C("7aaacc"), C("3a6488"), C("e4f2f8")
local FRAME, FRAME_SH = C("f6f2e6"), C("c8bea8")
local IRON, IRON_LT = C("2e3238"), C("5a606a")
local WOOD = { C("4a2c1c"), C("6a3e26"), C("8a5434"), C("a86c44") }
local FLOWERS = { C("e04888"), C("f6d34a"), C("f8f6f0"), C("e85a3a"), C("b05ad0") }
local LAUNDRY = { C("f8f6f0"), C("e85a5a"), C("5aa0e0"), C("f6d34a"), C("6ac080") }

-- ------------------------------------------------------------ lettres 3x5
local GLYPH = {
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, E = { "###", "#..", "##.", "#..", "###" },
  H = { "#.#", "#.#", "###", "#.#", "#.#" }, L = { "#..", "#..", "#..", "#..", "###" },
  O = { ".#.", "#.#", "#.#", "#.#", ".#." }, P = { "##.", "#.#", "##.", "#..", "#.." },
  T = { "###", ".#.", ".#.", ".#.", ".#." }, [" "] = { "..", "..", "..", "..", ".." },
}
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
  -- grand soleil : ombre franche a droite et au pied
  for y = roofTop, g.ground + 5 do
    for x = g.X1 + 3, g.X1 + 3 + math.min(14, (y - roofTop) // 2 + 1) do if x < W then shadow[y * W + x] = true end end
  end
  for y = g.ground + 2, g.ground + 8 do for x = g.X0 + 8, g.X1 + 14 do if x < W then shadow[y * W + x] = true end end end
end
local function renderFace(g, st)
  for y = g.top, g.ground do
    for x = g.wx0, g.wx1 do
      local col = st[3]
      local h = hash(x // 2, y // 2, 2202)
      if h < 0.05 then col = st[2] elseif h > 0.965 then col = st[4] end
      dput(x, y, col)
    end
    dput(g.wx0, y, st[4]); dput(g.wx0 + 1, y, st[4]); dput(g.wx1, y, st[1]); dput(g.wx1 - 1, y, st[2])
  end
  -- soubassement de pierre
  for y = g.ground - 6, g.ground do for x = g.wx0, g.wx1 do dput(x, y, (y == g.ground - 6) and STONE[4] or ((y == g.ground) and STONE[1] or STONE[2])) end end
end
local function outlineWalls(g)
  for y = g.top, g.ground + 1 do dput(g.wx0 - 1, y, BOUT); dput(g.wx1 + 1, y, BOUT) end
  for x = g.wx0 - 1, g.wx1 + 1 do dput(x, g.ground + 1, BOUT) end
end
-- fenetre a volets verts (persiennes), ouverte ou fermee ; balcon de fer
-- forge et pots de fleurs ; linge tendu
local function window(cx, y0, w, h, o)
  o = o or {}
  local x0, x1 = cx - w // 2, cx - w // 2 + w - 1
  rect(x0 - 2, y0 - 2, x1 + 2, y0 - 1, STONE[4]); for x = x0 - 2, x1 + 2 do dput(x, y0 - 3, BOUT) end
  -- volets : ouverts (de chaque cote) ou fermes (sur la fenetre)
  if o.closed then
    rect(x0 - 1, y0 - 1, x1 + 1, y0 + h, BOUT)
    for y = y0, y0 + h - 1 do for x = x0, x1 do
      dput(x, y, ((y - y0) % 3 == 2) and GREEN[1] or GREEN[2])
    end end
    for y = y0, y0 + h - 1 do dput(cx, y, GREEN[1]) end
  else
    for _, sx in ipairs({ x0 - 7, x1 + 2 }) do
      rect(sx - 1, y0 - 1, sx + 5, y0 + h, BOUT)
      for y = y0, y0 + h - 1 do for x = sx, sx + 4 do dput(x, y, ((y - y0) % 3 == 2) and GREEN[1] or ((x == sx) and GREEN[3] or GREEN[2])) end end
    end
    rect(x0 - 1, y0 - 1, x1 + 1, y0 + h, BOUT)
    rect(x0, y0, x1, y0 + h - 1, FRAME)
    for y = y0 + 1, y0 + h - 2 do for x = x0 + 1, x1 - 1 do
      local c = (o.dark and C("3a3a44")) or GLASS
      if y < y0 + 3 and not o.dark then c = GLASS_LT end
      dput(x, y, c)
    end end
    if not o.dark then dput(x0 + 2, y0 + 3, GLINT); dput(x0 + 3, y0 + 2, GLINT) end
    for y = y0 + 1, y0 + h - 2 do dput(cx, y, FRAME) end
  end
  if o.balcony then
    local by = y0 + h
    rect(x0 - 5, by, x1 + 5, by + 2, STONE[3]); for x = x0 - 5, x1 + 5 do dput(x, by + 2, STONE[1]); dput(x, by + 3, BOUT) end
    for x = x0 - 5, x1 + 5 do dput(x, by - 6, IRON) end
    for x = x0 - 5, x1 + 5, 2 do for y = by - 6, by - 1 do dput(x, y, IRON) end end
    -- pots de fleurs sur le balcon
    for k = 0, 1 do
      local fx = (k == 0) and (x0 - 4) or (x1 + 1)
      rect(fx, by - 4, fx + 3, by - 1, C("c8703f")); dput(fx, by - 4, C("e3955f"))
      local fc = FLOWERS[1 + math.floor(hash(cx, k, 2210) * #FLOWERS)]
      dput(fx, by - 6, C("4a9a4a")); dput(fx + 1, by - 7, fc); dput(fx + 2, by - 6, fc); dput(fx + 3, by - 7, C("4a9a4a")); dput(fx + 1, by - 5, C("4a9a4a"))
    end
  else
    rect(x0 - 2, y0 + h, x1 + 2, y0 + h + 1, STONE[4]); for x = x0 - 2, x1 + 2 do dput(x, y0 + h + 2, STONE[1]) end
  end
end
-- corde a linge entre deux fenetres : draps et t-shirts colores
local function laundry(xa, xb, y, seed)
  for x = xa, xb do
    local sag = math.floor(math.sin((x - xa) / (xb - xa) * math.pi) * 3 + 0.5)
    dput(x, y + sag, C("6a6a6a"))
  end
  local x = xa + 6
  local k = 0
  while x < xb - 8 do
    k = k + 1
    local c = LAUNDRY[1 + math.floor(hash(seed, k, 2211) * #LAUNDRY)]
    local w = 5 + math.floor(hash(k, seed, 2212) * 6)
    local h = 6 + math.floor(hash(seed + k, 1, 2213) * 6)
    local sag = math.floor(math.sin((x + w / 2 - xa) / (xb - xa) * math.pi) * 3 + 0.5)
    rect(x - 1, y + sag, x + w, y + sag + h + 1, BOUT)
    rect(x, y + sag + 1, x + w - 1, y + sag + h, c)
    for yy = y + sag + 1, y + sag + h do dput(x + w - 1, yy, darker(c)) end
    x = x + w + 4
  end
end
-- store banne raye au rez-de-chaussee
local function awning(x0, x1, y0, c1, c2)
  for y = y0, y0 + 9 do
    local ins = (y - y0) // 3
    for x = x0 - ins, x1 + ins do
      local c = (((x - x0) // 6) % 2 == 0) and c1 or c2
      if y == y0 + 9 then c = darker(c) end
      dput(x, y, c)
    end
    dput(x0 - ins - 1, y, BOUT); dput(x1 + ins + 1, y, BOUT)
  end
  for x = x0 - 4, x1 + 4 do if (x - x0) % 6 < 3 then dput(x, y0 + 10, ((x - x0) // 6 % 2 == 0) and c1 or c2) end; dput(x, y0 - 1, BOUT) end
end
-- bougainvillier grimpant sur un angle de facade
local function bougainvillea(x, yTop, yBot)
  for y = yTop, yBot do
    local w = 4 + math.floor(math.sin(y * 0.3) * 2 + 0.5)
    for xx = x - w, x + w do
      local h = hash(xx, y, 2214)
      if h < 0.55 then dput(xx, y, (h < 0.2) and C("3a7a3a") or ((h < 0.4) and C("e04888") or C("c8306e"))) end
    end
  end
end
-- toit de tuiles canal (rangs de 5 px, cotes verticales), faitage, cheminee blanche
local function roof(g, o)
  o = o or {}
  local ry0 = g.Y0 - 20
  local ry1 = g.top - 1
  for y = ry0, ry1 do
    local t = (y - ry0) / math.max(1, ry1 - ry0)
    local ins = o.hip and math.floor(math.max(0, 1 - t / 0.5) * 20) or 0
    local rx0, rx1 = g.X0 - 3 + ins, g.X1 + 3 - ins
    local row = (y - ry0) // 5
    local r = (y - ry0) % 5
    for x = rx0, rx1 do
      local u = (x + (row % 2) * 3) % 6
      local col = ROOF[3]
      if r == 4 then col = ROOF[1] elseif u == 0 then col = ROOF[2] elseif u == 2 and r <= 1 then col = ROOF[4] end
      if hash(((x + (row % 2) * 3) // 6) * 7 + row * 131, row * 3 + 1, 2220) < 0.05 and r ~= 4 then col = ROOF[2] end
      local rel = (x - rx0) / math.max(1, rx1 - rx0)
      if rel < 0.07 and r ~= 4 then col = ROOF[4] elseif rel > 0.92 and r ~= 0 then col = (r == 4) and ROOF[1] or ROOF[2] end
      dput(x, y, col)
    end
    dput(rx0 - 1, y, BOUT); dput(rx1 + 1, y, BOUT)
  end
  local ins0 = o.hip and 20 or 0
  for x = g.X0 - 3 + ins0, g.X1 + 3 - ins0 do dput(x, ry0 - 1, BOUT); dput(x, ry0, ROOF[4]); dput(x, ry0 + 1, ROOF[3]) end
  for x = g.X0 - 4, g.X1 + 4 do dput(x, ry1 + 1, STONE[4]); dput(x, ry1 + 2, BOUT) end
  for _, sx in ipairs(o.stacks or {}) do
    local x0, x1 = sx - 5, sx + 5
    local yT, yB = ry0 - 10, ry0 + 8
    rect(x0 - 1, yT - 1, x1 + 1, yB, BOUT)
    rect(x0, yT, x1, yB - 1, RENDERS.blanc[3]); for y = yT, yB - 1 do dput(x0, y, RENDERS.blanc[4]); dput(x1, y, RENDERS.blanc[1]) end
    rect(x0 - 1, yT - 3, x1 + 1, yT - 1, ROOF[3]); for x = x0 - 1, x1 + 1 do dput(x, yT - 4, BOUT) end
  end
  -- terrasse sur le toit : un parasol
  if o.parasol then
    local px0, py0 = o.parasol, ry0 + 10
    for y = py0 - 7, py0 do for x = px0 - 9, px0 + 9 do
      local d = math.abs(x - px0) / 9 + (py0 - y) / 7
      if d <= 1 then dput(x, y, ((x - px0) // 3 % 2 == 0) and C("f8f6f0") or C("3a8ac8")) end
    end end
    for y = py0, py0 + 8 do dput(px0, y, C("e8e4d8")) end
  end
end

-- maison majorquine decorative : enduit chaud, volets verts, balcons fleuris,
-- linge, store banne au rez-de-chaussee, toit de tuiles
local function house(b, o)
  local rows = b.y1 - b.y0 + 1
  local wallH = (rows >= 6) and 110 or ((rows >= 5) and 96 or 84)
  local g = geom(b, wallH)
  buildingShadow(g, g.Y0 - 20)
  local st = RENDERS[o.mat]
  renderFace(g, st)
  local usable = g.wx1 - g.wx0 + 1
  local nb = math.max(2, math.floor(usable / 40))
  local mid = g.top + math.floor(wallH * 0.48)
  rect(g.wx0, mid, g.wx1, mid + 1, STONE[4]); for x = g.wx0, g.wx1 do dput(x, mid + 2, STONE[2]) end
  local bays = {}
  for k = 0, nb - 1 do bays[#bays + 1] = math.floor(g.wx0 + usable * (k + 0.5) / nb) end
  for k, cx in ipairs(bays) do
    local seed = b.x0 * 11 + k
    window(cx, g.top + 12, 12, mid - g.top - 22, { balcony = (k % 2 == 1), closed = hash(seed, 1, 2230) < 0.25 })
    window(cx, mid + 12, 12, g.ground - mid - 26, { closed = hash(seed, 2, 2231) < 0.2, dark = true })
  end
  -- linge entre deux fenetres de l'etage
  if o.laundry and #bays >= 2 then laundry(bays[1] + 8, bays[math.min(3, #bays)] - 8, g.top + 6, b.x0 + b.y0) end
  if o.awning then awning(g.wx0 + 8, g.wx1 - 8, mid + 4, o.awning[1], o.awning[2]) end
  if o.bougain then bougainvillea(g.wx0 + 6, g.top + 4, g.ground - 4) end
  outlineWalls(g)
  roof(g, { hip = o.hip, stacks = o.stacks, parasol = o.parasol })
  return g
end

-- Hotel 5 etoiles : grande facade blanche a balcons, portique en arcades,
-- enseigne Â« HOTEL Â» et cinq etoiles dorees, porte vitree (case 35,19),
-- palmiers en bacs et lanternes de part et d'autre
local function hotel(b)
  local g = geom(b, 168)
  buildingShadow(g, g.Y0 - 20)
  local st = RENDERS.blanc
  renderFace(g, st)
  local usable = g.wx1 - g.wx0 + 1
  local nb = 10
  local bays = {}
  for k = 0, nb - 1 do bays[#bays + 1] = math.floor(g.wx0 + usable * (k + 0.5) / nb) end
  -- trois etages de balcons
  for f = 0, 2 do
    local fy = g.top + 12 + f * 34
    for k, cx in ipairs(bays) do window(cx, fy, 12, 20, { balcony = true, closed = hash(k, f, 2240) < 0.2 }) end
    rect(g.wx0, fy + 27, g.wx1, fy + 28, STONE[3])
  end
  -- bandeau d'enseigne : HOTEL et cinq etoiles dorees
  local sy = g.top + 112
  rect(g.wx0 + 2, sy, g.wx1 - 2, sy + 15, C("f2ead2"))
  for x = g.wx0 + 2, g.wx1 - 2 do dput(x, sy, C("c9a24a")); dput(x, sy + 15, C("9a7a30")) end
  local str = "HOTEL"
  local tw = textWidth(str, 2)
  writeText(g.dcx - tw // 2, sy + 3, str, 2, C("9a7a30"), C("e6d8b0"))
  for k = -2, 2 do
    local cx, cy = g.dcx + k * 16 + ((k < 0) and -50 or ((k > 0) and 50 or 0)), sy + 7
    if k ~= 0 then
      for y = cy - 3, cy + 3 do for x = cx - 3, cx + 3 do
        local ax, ay = math.abs(x - cx), math.abs(y - cy)
        if ax + ay <= 3 or (ax <= 1 and ay <= 3) or (ay <= 1 and ax <= 3) then dput(x, y, (ax + ay <= 1) and C("fff0a0") or C("e6b830")) end
      end end
    end
  end
  -- etoile centrale au-dessus du mot
  for y = sy - 7, sy - 1 do for x = g.dcx - 3, g.dcx + 3 do
    local ax, ay = math.abs(x - g.dcx), math.abs(y - (sy - 4))
    if ax + ay <= 3 then dput(x, y, C("e6b830")) end
  end end
  -- portique : arcades sur toute la largeur, porte vitree au centre
  local ay0, ay1 = sy + 20, g.ground - 6
  for k, cx in ipairs(bays) do
    local x0, x1 = cx - 11, cx + 11
    for y = ay0, ay1 do for x = x0, x1 do
      local top = ay0 + 8
      local inArch = (y >= top) or ((x + 0.5 - cx) ^ 2 + ((y + 0.5 - top) * 1.4) ^ 2 <= 121)
      if inArch then dput(x, y, (math.abs(cx - g.dcx) < 20) and C("f3d58b") or C("8a6a54")) end
    end end
  end
  -- porte vitree a tambour (au centre)
  do
    local x0, x1, y0, y1 = g.dcx - 12, g.dcx + 11, ay0 + 6, g.ground - 1
    rect(x0 - 1, y0 - 1, x1 + 1, y1, C("9a7a30"))
    for y = y0, y1 - 1 do for x = x0, x1 do
      local c = (y < y0 + 3) and C("d8eef6") or C("8ec8e0")
      if x == g.dcx or x == g.dcx - 1 or x == x0 or x == x1 then c = C("c9a24a") end
      dput(x, y, c)
    end end
    -- tapis rouge sur la marche
    rect(x0 - 2, y1, x1 + 2, y1 + 2, C("a8323a")); for x = x0 - 2, x1 + 2 do dput(x, y1 + 2, C("82262c")) end
  end
  -- palmiers en bacs de part et d'autre de la porte
  for _, s in ipairs({ -1, 1 }) do
    local bx = g.dcx + s * 34
    local by = g.ground - 1
    rect(bx - 6, by - 9, bx + 6, by, BOUT); rect(bx - 5, by - 8, bx + 5, by - 1, C("eae2d0")); rect(bx - 5, by - 8, bx + 5, by - 7, C("f8f2e4"))
    for k = 0, 6 do
      local a = math.rad(-160 + k * 23)
      for r = 2, 12 do dput(math.floor(bx + math.cos(a) * r), math.floor(by - 14 + math.sin(a) * r * 0.7), (r % 3 == 0) and C("2e6a32") or C("4a9a4a")) end
    end
    for y = by - 14, by - 9 do dput(bx, y, C("7a5a34")) end
  end
  outlineWalls(g)
  roof(g, { stacks = { g.X0 + 40, g.X1 - 40 } })
  return g
end

-- Restaurant de paella : maison ocre, porte verte (case 22,33), store raye
-- rouge et blanc, enseigne peinte Â« PAELLA Â», ardoise, pots de basilic
local function restaurant(b)
  local g = geom(b, 110)
  buildingShadow(g, g.Y0 - 20)
  renderFace(g, RENDERS.saumon)
  local usable = g.wx1 - g.wx0 + 1
  local bays = {}
  for k = 0, 3 do bays[#bays + 1] = math.floor(g.wx0 + usable * (k + 0.5) / 4) end
  for k, cx in ipairs(bays) do window(cx, g.top + 14, 12, 26, { balcony = true }) end
  laundry(bays[2] + 10, bays[3] - 10, g.top + 9, 77)
  -- enseigne peinte PAELLA sur le bandeau
  local sy = g.top + 52
  rect(g.wx0 + 20, sy, g.wx1 - 20, sy + 13, C("f6f0e2"))
  for x = g.wx0 + 20, g.wx1 - 20 do dput(x, sy, C("8a5434")); dput(x, sy + 13, C("6a3e26")) end
  local str = "PAELLA"
  local tw = textWidth(str, 2)
  writeText(g.dcx - tw // 2, sy + 2, str, 2, C("b8373a"), C("e6c8a8"))
  awning(g.wx0 + 6, g.wx1 - 6, sy + 18, C("b8373a"), C("f6f1e6"))
  -- vitrines eclairees et porte verte
  local gy0, gy1 = sy + 32, g.ground - 7
  for _, cx in ipairs({ bays[1], bays[2], bays[4] }) do
    if math.abs(cx - g.dcx) > 24 then
      rect(cx - 13, gy0 - 1, cx + 13, gy1 + 1, BOUT)
      for y = gy0, gy1 do for x = cx - 12, cx + 12 do dput(x, y, (y < gy0 + 3) and C("fbeab8") or C("f3d58b")) end end
      for x = cx - 12, cx + 12 do dput(x, gy0 + 9, C("b8373a")) end
    end
  end
  do
    local x0, x1, y0, y1 = g.dcx - 10, g.dcx + 9, gy0 - 4, g.ground - 1
    rect(x0 - 2, y0 - 2, x1 + 2, y1, BOUT)
    for y = y0, y1 - 1 do for x = x0, x1 do
      local c = GREEN[2]
      if x == x0 then c = GREEN[3] elseif x == x1 then c = GREEN[1] end
      if y < y0 + 8 and x > x0 + 2 and x < x1 - 2 then c = C("8ec8e0") end
      dput(x, y, c)
    end end
    dput(x1 - 4, y0 + 18, C("e6b830"))
  end
  -- ardoise sur pied et pots de basilic contre la facade
  rect(g.wx1 - 26, g.ground - 20, g.wx1 - 12, g.ground - 4, BOUT); rect(g.wx1 - 25, g.ground - 19, g.wx1 - 13, g.ground - 5, C("2e3632"))
  for y = g.ground - 16, g.ground - 8, 3 do for x = g.wx1 - 23, g.wx1 - 15 do if (x + y) % 2 == 0 then dput(x, y, C("eceae0")) end end end
  for _, fx in ipairs({ g.wx0 + 10, g.wx0 + 22 }) do
    rect(fx - 1, g.ground - 9, fx + 7, g.ground - 1, BOUT); rect(fx, g.ground - 8, fx + 6, g.ground - 2, C("c8703f"))
    for k = 0, 5 do dput(fx + k, g.ground - 10 - (k % 2), C("4a9a4a")); dput(fx + k, g.ground - 11 + (k % 2), C("6ab85a")) end
  end
  outlineWalls(g)
  roof(g, { stacks = { g.X0 + 30 } })
  return g
end

-- ------------------------------------------------------------ palmiers en pots (cases Tile.Tree)
local FROND = { C("1e4a26"), C("2e6a32"), C("4a9a4a"), C("7ac06a") }
local function palm(tx, ty, k)
  local bx, by = tx * T + 16, ty * T + 30
  shadowEllipse(bx + 14, by + 1, 22, 6)
  -- grand pot de terre cuite
  rect(bx - 11, by - 14, bx + 11, by, BOUT)
  for y = by - 13, by - 1 do for x = bx - 10, bx + 10 do
    local ins = (y > by - 4) and 2 or 0
    if x >= bx - 10 + ins and x <= bx + 10 - ins then dput(x, y, (x < bx - 5) and C("e3955f") or ((x > bx + 5) and C("a8552f") or C("c8703f"))) end
  end end
  rect(bx - 12, by - 16, bx + 12, by - 13, C("d48058")); for x = bx - 12, bx + 12 do dput(x, by - 17, BOUT); dput(x, by - 13, C("a8552f")) end
  -- tronc courbe a ecailles
  local lean = (k % 2 == 0) and 1 or -1
  for j = 0, 34 do
    local x = math.floor(bx + lean * (j * j) / 220)
    local y = by - 16 - j
    local c = (j % 4 == 0) and C("6a4a2a") or C("9a7448")
    dput(x - 2, y, BOUT); dput(x - 1, y, C("b08a58")); dput(x, y, c); dput(x + 1, y, c); dput(x + 2, y, BOUT)
  end
  local hx, hy = math.floor(bx + lean * (34 * 34) / 220), by - 50
  -- palmes : longues courbes qui retombent
  for f = 0, 8 do
    local a = math.rad(-180 + f * 22.5 + ((f % 2 == 0) and 6 or -6))
    local len = 26 + math.floor(hash(tx, f, 2250) * 6)
    for r = 0, len do
      local droop = (r / len) ^ 2 * 12
      local x = math.floor(hx + math.cos(a) * r)
      local y = math.floor(hy + math.sin(a) * r * 0.55 + droop)
      local w = (r < len * 0.7) and 2 or 1
      for dy2 = -w, w do
        local c = (dy2 < 0) and FROND[4] or ((dy2 == 0) and FROND[3] or FROND[2])
        dput(x, y + dy2, c)
      end
      dput(x, y - w - 1, FROND[1]); dput(x, y + w + 1, FROND[1])
      -- folioles
      if r % 3 == 0 and r > 4 then dput(x, y + w + 2, FROND[2]); dput(x + 1, y + w + 3, FROND[1]) end
    end
  end
  rect(hx - 2, hy - 2, hx + 2, hy + 2, C("8a6a3a"))
end

-- ------------------------------------------------------------ barques de pecheurs (llauts) et voilier
local function boat(cx, cy, hullC, stripe)
  shadowEllipse(cx + 4, cy + 5, 20, 4)
  -- coque vue de 3/4 : pointes relevees
  for y = cy - 6, cy + 6 do for x = cx - 22, cx + 22 do
    local dx, dy = (x + 0.5 - cx) / 22, (y + 0.5 - cy) / 6
    local d = dx * dx + dy * dy
    if d <= 1 then
      local c = hullC
      if dy < -0.3 then c = C("a87c4c") end                      -- pont de bois
      if dy < -0.3 and (x % 5 == 0) then c = C("8a6438") end
      if dy > 0.1 and dy < 0.45 then c = stripe end
      if dy >= 0.45 then c = darker(hullC) end
      dput(x, y, c)
    elseif d <= 1.18 then dput(x, y, BOUT) end
  end end
  -- petit mat et bout d'amarrage
  for y = cy - 22, cy - 4 do dput(cx - 4, y, C("6a4a2a")) end
  for y = cy - 20, cy - 9 do for x = cx - 3, cx - 3 + math.floor((y - cy + 20) * 0.7) do dput(x, y, C("f6f0e2")) end end
end
local BOATS = { { 5, 8, C("f2f0e8"), C("2f6ab0") }, { 9, 17, C("2f6ab0"), C("f2f0e8") }, { 6, 27, C("f2f0e8"), C("b8373a") }, { 10, 36, C("e8c040"), C("2f6ab0") } }

-- ------------------------------------------------------------ pourtour (cases de facade en bordure)
-- rangee du haut : rez-de-chaussee de maisons qui donnent sur la carte
local function northFronts(x0, x1)
  for x = x0, x1 do
    for y = 0, 31 do
      local col
      local seg = x // 96
      local st = RENDERS[({ "ocre", "jaune", "rose", "blanc", "saumon" })[1 + seg % 5]]
      if y <= 1 then col = BOUT
      elseif y >= 28 then col = STONE[2]
      else col = (x % 96 < 2) and st[1] or st[3] end
      if y == 27 then col = STONE[4] end
      dput(x, y, col)
    end
  end
  -- portes, vitrines et stores tous les 96 px
  for sx = x0 - (x0 % 96), x1, 96 do
    if sx + 10 >= x0 and sx + 86 <= x1 then
      -- porte en bois
      rect(sx + 14, 8, sx + 27, 27, BOUT); rect(sx + 15, 9, sx + 26, 27, WOOD[3]); rect(sx + 15, 9, sx + 15, 27, WOOD[4]); dput(sx + 23, 18, C("e6b830"))
      -- vitrine et store
      rect(sx + 40, 10, sx + 80, 26, BOUT); rect(sx + 41, 11, sx + 79, 25, C("f3d58b")); rect(sx + 41, 11, sx + 79, 13, C("fbeab8"))
      local c1 = ({ C("b8373a"), C("2f6ab0"), C("3e7a4a") })[1 + (sx // 96) % 3]
      for x = sx + 36, sx + 84 do for y = 3, 8 do dput(x, y, (((x - sx) // 6) % 2 == 0) and c1 or C("f6f1e6")) end; dput(x, 9, darker(c1)) end
      -- pots de fleurs au pied
      for _, fx in ipairs({ sx + 4, sx + 86 }) do
        rect(fx, 22, fx + 6, 28, C("c8703f")); dput(fx + 1, 20, FLOWERS[1]); dput(fx + 3, 19, FLOWERS[2]); dput(fx + 5, 20, FLOWERS[1]); dput(fx + 2, 21, C("4a9a4a")); dput(fx + 4, 21, C("4a9a4a"))
      end
    end
  end
end
-- rangee du bas : toits de tuiles des maisons d'en face (vues de dessus)
local function southRoofs(x0, x1)
  for x = x0, x1 do for y = (TH - 1) * T, H - 1 do
    local d = y - (TH - 1) * T
    local row = d // 5
    local col = (d % 5 == 4) and ROOF[1] or ((((x + (row % 2) * 3) % 6) == 0) and ROOF[2] or ROOF[3])
    if d <= 1 then col = BOUT elseif d == 2 then col = STONE[4] end
    dput(x, y, col)
  end end
  for cx = x0 + 60, x1 - 20, 170 do
    rect(cx - 5, (TH - 1) * T + 8, cx + 5, (TH - 1) * T + 22, RENDERS.blanc[3]); for y = (TH - 1) * T + 8, (TH - 1) * T + 22 do dput(cx - 6, y, BOUT); dput(cx + 6, y, BOUT) end
  end
end
-- colonne de droite : mur d'enceinte blanchi, coiffe de tuiles, bougainvilliers
local function eastWall(y0, y1)
  local x0 = (TW - 1) * T
  for y = y0, y1 do for x = x0, x0 + 31 do
    local d = x - x0
    local col
    if d <= 1 or d >= 30 then col = BOUT
    elseif d <= 9 then col = (y % 6 == 0) and ROOF[2] or ROOF[3]
    elseif d <= 11 then col = ROOF[1]
    else col = (hash(x // 2, y // 2, 2260) < 0.05) and RENDERS.blanc[2] or RENDERS.blanc[3] end
    dput(x, y, col)
  end end
  for k = 0, (y1 - y0) // 140 do
    local cy = y0 + 40 + k * 140
    if cy < y1 - 30 then bougainvillea(x0 + 12, cy - 18, cy + 18) end
  end
end

-- ------------------------------------------------------------ mobilier bas (cases praticables)
-- table de bistrot ronde et deux chaises de rotin (terrasse de cafe)
local function bistro(cx, cy)
  shadowEllipse(cx + 3, cy + 6, 13, 3)
  for _, s in ipairs({ -1, 1 }) do
    local x0 = cx + s * 10 - 3
    rect(x0 - 1, cy - 6, x0 + 6, cy + 5, BOUT)
    rect(x0, cy - 5, x0 + 5, cy + 4, C("b88a50"))
    for y = cy - 5, cy + 4, 3 do for x = x0, x0 + 5 do dput(x, y, C("8a6438")) end end
    rect(x0, cy - 1, x0 + 5, cy, C("d0a468"))
  end
  for y = cy - 2, cy + 5 do dput(cx, y, IRON) end
  for y = cy - 5, cy + 1 do for x = cx - 8, cx + 8 do
    local d = ((x + 0.5 - cx) / 8) ^ 2 + ((y + 0.5 - (cy - 2)) / 3.5) ^ 2
    if d <= 1 then dput(x, y, (d > 0.6 and y > cy - 2) and C("c8c2b0") or C("f2efe6"))
    elseif d <= 1.35 then dput(x, y, BOUT) end
  end end
  dput(cx - 2, cy - 3, C("b8373a")); dput(cx - 1, cy - 3, C("b8373a")); dput(cx + 3, cy - 2, C("f6d34a"))
end
-- banc de bois tourne vers la mer (le long de la promenade)
local function bench(cx, cy)
  shadowEllipse(cx + 4, cy + 2, 7, 13)
  rect(cx - 4, cy - 12, cx + 5, cy + 12, BOUT)
  for y = cy - 11, cy + 11 do for x = cx - 3, cx + 1 do dput(x, y, (x == cx - 1) and WOOD[3] or WOOD[4]) end end
  for y = cy - 11, cy + 11 do dput(cx + 2, y, IRON); dput(cx + 3, y, WOOD[2]); dput(cx + 4, y, WOOD[3]) end
  for _, y in ipairs({ cy - 10, cy + 10 }) do dput(cx - 4, y, IRON); dput(cx - 4, y + 1, IRON) end
end
-- parasol de plage plante dans le sable
local function parasol(cx, cy, c1, c2)
  shadowEllipse(cx + 6, cy + 2, 12, 4)
  for y = cy - 18, cy do dput(cx, y, C("e8e4d8")); dput(cx + 1, y, C("b8b2a0")) end
  local ty = cy - 20
  for y = ty - 7, ty + 3 do for x = cx - 14, cx + 15 do
    local dx, dy = (x + 0.5 - cx - 0.5) / 14, (y + 0.5 - ty) / 7
    local d = dx * dx + ((dy < 0) and dy * dy or (dy * 2.2) ^ 2)
    if d <= 1 then
      local seg = math.floor((math.atan(dy * 2, dx) + math.pi) / (math.pi / 4))
      local c = (seg % 2 == 0) and c1 or c2
      if dy > 0.1 then c = darker(c) end
      dput(x, y, c)
    elseif d <= 1.3 then dput(x, y, BOUT) end
  end end
  dput(cx, ty - 8, BOUT); dput(cx + 1, ty - 8, BOUT)
end
-- bouee de la zone de baignade
local function buoy(cx, cy)
  dput(cx - 1, cy + 2, P.foamSh); dput(cx, cy + 2, P.foam); dput(cx + 1, cy + 2, P.foamSh); dput(cx + 2, cy + 2, P.foamSh)
  rect(cx - 1, cy - 2, cx + 2, cy + 1, BOUT)
  dput(cx, cy - 1, C("f8f6f0")); dput(cx + 1, cy - 1, C("e04040")); dput(cx, cy, C("e04040")); dput(cx + 1, cy, C("a82828"))
end
-- heurtoir au bout des rails du tram
local function bufferStop(x0, yA, yB)
  rect(x0 - 1, yA - 8, x0 + 6, yB + 2, BOUT)
  for y = yA - 7, yB + 1 do for x = x0, x0 + 5 do
    local c = ((y // 4) % 2 == 0) and C("e04040") or C("f8f6f0")
    if x == x0 + 5 then c = darker(c) end
    dput(x, y, c)
  end end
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
  { mat = "ocre", laundry = true, awning = { C("2f6ab0"), C("f6f1e6") }, stacks = { 24 * T + 40 } },
  { mat = "jaune", bougain = true, awning = { C("3e7a4a"), C("f6f1e6") } },
  { mat = "rose", laundry = true, hip = true, stacks = { 50 * T } },
  { mat = "blanc", bougain = true, awning = { C("b8373a"), C("f6f1e6") }, stacks = { 54 * T } },
  { mat = "saumon", laundry = true },
  { mat = "ocre", bougain = true, hip = true },
  { mat = "jaune", laundry = true, awning = { C("2f6ab0"), C("f6f1e6") }, stacks = { 33 * T } },
  { mat = "rose", bougain = true, awning = { C("e8c040"), C("f6f1e6") } },
  { mat = "blanc", laundry = true, stacks = { 47 * T } },
  { mat = "ocre", bougain = true },
}
for k, b in ipairs(DECOR) do
  b.id = "decor" .. k
  addBuilding(b, function(bb) return house(bb, DSTYLE[k]) end)
end
addBuilding(BUILDINGS[1], hotel)
addBuilding(BUILDINGS[2], restaurant)
for k, p in ipairs(PALMS) do add(p[2] * T + 30, function() AV.obj("palmier" .. k, (p[2] + 1) * T, function() palm(p[1], p[2], k) end) end) end
for _, bt in ipairs(BOATS) do add(bt[2] * T + 6, function() boat(bt[1] * T, bt[2] * T, bt[3], bt[4]) end) end
for _, p in ipairs({ { 31, 29 }, { 34, 29 }, { 37, 29 }, { 48, 18 }, { 51, 18 }, { 54, 18 }, { 46, 34 }, { 49, 34 } }) do
  add(p[2] * T + 22, function() bistro(p[1] * T + 16, p[2] * T + 20) end)
end
-- (plus de banc en rangee 22 : c'est la case du stand de glace)
for _, ty in ipairs({ 2, 7, 12, 17, 37, 41 }) do
  local cy = ty * T + 16
  add(cy + 12, function() bench(promRight(cy) - 14, cy) end)
end
for k, tw in ipairs(TOWELS) do
  local ty = tw[2]
  local x0 = (shoreX(ty) + 1) * T + 18
  add(ty * T + 22, function() parasol(x0 + 24, ty * T + 24, ({ C("e85a5a"), C("3a8ac8"), C("4ab07a"), C("f08a40") })[k], C("f8f6f0")) end)
end
for ty = 15, 31, 2 do
  local cy = ty * T + 16
  add(cy, function() buoy(math.floor((shoreSmooth(cy) + 1) * T) - 96, cy) end)
end
add(RAIL_Y[2], function() bufferStop(RAIL_X0 + 2, RAIL_Y[1], RAIL_Y[2]) end)
add(31, function() northFronts((shoreX(1) + 1) * T, (TW - 1) * T - 1) end)
add(H - 1, function() southRoofs((shoreX(TH - 2) + 1) * T, (TW - 1) * T - 1) end)
add(H - 33, function() eastWall(0, H - 1) end)
table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end

-- ombres portees (tables de teintes calculees, palette fermee) : jamais sur l'eau
local solCv = px.canvas(W, H)
solCv.p = sol
for key in pairs(shadow) do if zone[key] == ZW then shadow[key] = nil end end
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
      if t == OchreWall and not isB[ty * TW + tx] then
        local n = 0
        for y = ty * T, ty * T + 31 do for x = tx * T, tx * T + 31 do if decorCv:get(x, y) then n = n + 1 end end end
        if n < 500 then errs[#errs + 1] = string.format("(%d,%d) pourtour presque vide (%d px)", tx, ty, n) end
      elseif t == Tree or isB[ty * TW + tx] then
        local pts = { { 16, 20 } }
        if t ~= Tree then pts = { { 8, 8 }, { 24, 8 }, { 8, 24 }, { 24, 24 }, { 16, 16 } } end
        for _, p in ipairs(pts) do
          local x, y = tx * T + p[1], ty * T + p[2]
          if not decorCv:get(x, y) then errs[#errs + 1] = string.format("(%d,%d) case solide sans objet en (%d,%d)", tx, ty, x, y); break end
        end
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
  -- portes : a leur case, pas de l'enduit a l'endroit de la porte
  local WALLC = {}
  for _, st in pairs(RENDERS) do for _, c in ipairs(st) do WALLC[c] = true end end
  for _, b in ipairs(BUILDINGS) do
    local g = boxes[b.id].g
    local v = decorCv:get(g.dcx - 4, g.ground - 6)
    if not v or WALLC[v] then errs[#errs + 1] = b.id .. " : porte absente de sa case" end
    if g.dcx // T ~= b.doorCol or (g.ground - 6) // T ~= b.y1 then errs[#errs + 1] = b.id .. " : porte hors de sa case" end
  end
  -- case du bus libre (le moteur y pose prop_bus)
  for y = 38 * T, 39 * T - 1 do
    for x = 55 * T, 56 * T - 1 do
      if decorCv:get(x, y) then errs[#errs + 1] = string.format("case du bus (55,38) encombree en (%d,%d)", x, y); break end
    end
    if #errs > 0 then break end
  end
  -- stand de glace (prop_stand_glace 64x64, auvent sur la rangee du dessus) et
  -- Glacier (64x96 centre sur la rangee du dessus) : rien de peint dessous
  for y = (STAND.ty - 2) * T, (STAND.ty + 1) * T - 1 do
    for x = STAND.tx * T, (STAND.tx + STAND.w) * T - 1 do
      if decorCv:get(x, y) then errs[#errs + 1] = string.format("stand de glace / Glacier encombre en (%d,%d)", x, y); break end
    end
    if #errs > 0 then break end
  end
  -- la mer reste lisible comme de la mer : au centre de chaque case d'eau,
  -- une teinte de la mer (le decor n'y pose que les barques)
  local SEA = { [P.deep] = true, [P.deep2] = true, [P.mid] = true, [P.shallow] = true, [P.turq] = true, [P.turq2] = true, [P.ripple] = true, [P.spark] = true, [P.foam] = true, [P.foamSh] = true }
  local wrong = 0
  for ty = 0, TH - 1 do for tx = 0, TW - 1 do
    if tiles[ty * TW + tx] == Water then
      local k = (ty * T + 16) * W + tx * T + 16
      if not SEA[sol[k]] and not SEA[SHADE[sol[k]] or 0] then wrong = wrong + 1 end
    end
  end end
  if wrong > 0 then errs[#errs + 1] = wrong .. " case(s) d'eau sans teinte de mer au centre" end
  if #errs > 0 then error("carte non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
  print("[ok] obstacles, batiments, portes, pourtour et mer alignes sur la grille, case du bus libre")
end

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_soller", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})

-- teintes reservees : sprites de la Meduse et du Touriste (tests de fumee),
-- couleurs du rendu par tuiles (le test de la carte peinte les cherche)
do
  local forbid = {}
  for hex, why in pairs({
    c8a8e8 = "Meduse (base)", e8d8f5 = "Meduse (bras)", f3eafc = "Meduse", a487cf = "Meduse", f5bfe0 = "Meduse", ["1b467e"] = "Meduse (contour)",
    ["3f86cc"] = "Meduse (reflet)", dff1ff = "Meduse (ecume)", ["8cc4ee"] = "Meduse (ecume)", ["7b62a8"] = "Meduse", b9a6e2 = "Meduse",
    ["7fb4d9"] = "Touriste (chemise)", e8cf7a = "Touriste (chapeau)", e0604a = "Touriste (ruban)", f2b08e = "Touriste (peau)",
    fbf7ec = "Touriste (fleurs)", e0704a = "Touriste (bermuda)", ["5b8fbc"] = "Touriste (chemise)",
    ["2a6db5"] = "placeholder Tile.Water", e8d28a = "placeholder Tile.Sand", dcc8a0 = "placeholder Tile.WarmPavement",
    d9a24e = "placeholder Tile.OchreWall", ["2f6b34"] = "placeholder Tile.Tree", ["8a5a33"] = "placeholder", ["6a3a2a"] = "placeholder",
    ["3f7a4a"] = "placeholder", d9d4c8 = "Serveuse (base)", f08a3c = "Bebe-Poulpette (base)", f08cbe = "PNJ", ["2e1c3a"] = "PNJ",
    f49a76 = "PNJ", b4523a = "PNJ",
  }) do forbid[C(hex)] = why end
  local counts, ncol, errs = {}, 0, {}
  for y = 0, H - 1 do for x = 0, W - 1 do
    local v = flat:getPixel(x, y)
    if not counts[v] then counts[v] = true; ncol = ncol + 1 end
    if forbid[v] then errs[#errs + 1] = string.format("teinte reservee (%s) en (%d,%d)", forbid[v], x, y); if #errs > 5 then break end end
  end if #errs > 5 then break end end
  if #errs > 0 then error(table.concat(errs, " ; "), 0) end
  print(string.format("[ok] map_soller : %dx%d, %d couleurs, 2 calques (sol, decor), teintes des tests respectees", W, H, ncol))
  -- avant-plan : portes (encadrement, arcade, tapis) et case du bus (prop_bus
  -- 32x56, bas sur le bas de la case) jamais couverts. Stand de glace : rien
  -- n'y est peint (controle plus haut) ; le Glacier (64x96, centre en
  -- y = 21,5 cases) commence a y = 640, sous la Ycut du palmier (21,20)
  for _, b in ipairs(BUILDINGS) do local yb, cx = (b.y1 + 1) * T, boxes[b.id].g.dcx; AV.exclude("porte " .. b.id, cx - 28, yb - 48, cx + 28, yb - 1) end
  AV.exclude("bus", 55 * T, 39 * T - 56, 56 * T - 1, 39 * T - 1)
  AV.export(out, "map_soller_avant", { map = "soller", fond = out .. "/map_soller.png", forbid = forbid })
end

local prev = app.params.preview or out
px.zoom(prev .. "/map_soller_x1.png", flat, 1, 0, 0, W, H)
px.zoom(prev .. "/map_soller_baie_x3.png", flat, 3, 0, 500, 560, 400)
px.zoom(prev .. "/map_soller_hotel_x3.png", flat, 3, 900, 330, 480, 330)
px.zoom(prev .. "/map_soller_restaurant_x3.png", flat, 3, 560, 840, 380, 300)
px.zoom(prev .. "/map_soller_nord_x3.png", flat, 3, 700, 0, 560, 340)
px.zoom(prev .. "/map_soller_bus_x3.png", flat, 3, 1600, 1100, 320, 308)
px.zoom(prev .. "/map_soller_stand_x3.png", flat, 3, 480, 560, 320, 260)
end)
