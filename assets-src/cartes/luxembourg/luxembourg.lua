-- @livrable
-- Luxembourg-Ville (PoulpetteAdventure) en vrai pixel art.
--
--   .\assets-src\build.ps1 -Filtre luxembourg
--   (ou : .\ase.ps1 lua assets-src\cartes\luxembourg\luxembourg.lua --out assets-src\cartes\luxembourg\build)
--
-- 1920x1408 : 60x44 cases de 32, 1 pixel = 1 unite monde.
--
-- La grille est recalculee exactement comme LuxembourgVille.ts / GameMap.ts
-- (lecture seule du jeu), puis comparee case par case a grille_luxembourg.json,
-- exportee du jeu par :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts luxembourg" > assets-src\cartes\luxembourg\grille_luxembourg.json
-- (a refaire si LuxembourgVille.ts change). Au moindre ecart, le build echoue.
--
-- Sorties : map_luxembourg.png (le fond) et l'avant-plan 2.5D
-- map_luxembourg_avant.png + .json (cartes/avant.lua : toits, facades et cimes
-- au-dessus de yb - 32), copies a la main dans public/assets/.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local TW, TH, T = 60, 44, 32
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille
local Grass, Flower, House, Rock, Tree, DoorClosed, Bus, Pavement, DoorClausen, HouseMiteux =
  2, 3, 4, 6, 18, 20, 38, 39, 40, 49
local tiles = {}
local function get(x, y)
  if x < 0 or y < 0 or x >= TW or y >= TH then return House end
  return tiles[y * TW + x]
end
local function set(x, y, t)
  if x < 0 or y < 0 or x >= TW or y >= TH then return end
  tiles[y * TW + x] = t
end
local function fillRect(x0, y0, x1, y1, t) for y = y0, y1 do for x = x0, x1 do set(x, y, t) end end end
for y = 0, TH - 1 do for x = 0, TW - 1 do set(x, y, Pavement) end end
for x = 0, TW - 1 do set(x, 0, House); set(x, TH - 1, House) end
for y = 0, TH - 1 do set(0, y, House); set(TW - 1, y, House) end
local BUILDINGS = {
  { id = "clausen", x0 = 24, y0 = 6, x1 = 29, y1 = 9, door = DoorClausen, facade = House },
  { id = "miteux", x0 = 44, y0 = 23, x1 = 49, y1 = 26, door = DoorClosed, facade = HouseMiteux },
}
for _, b in ipairs(BUILDINGS) do
  fillRect(b.x0, b.y0, b.x1, b.y1, b.facade)
  b.doorCol = (b.x0 + b.x1) // 2
  set(b.doorCol, b.y1, b.door)
end
local DECOR = {
  { x0 = 6, y0 = 6, x1 = 11, y1 = 10 },
  { x0 = 14, y0 = 6, x1 = 18, y1 = 9 },
  { x0 = 34, y0 = 6, x1 = 39, y1 = 10 },
  { x0 = 44, y0 = 6, x1 = 50, y1 = 9 },
  { x0 = 6, y0 = 16, x1 = 11, y1 = 20 },
  { x0 = 34, y0 = 14, x1 = 39, y1 = 18 },
  { x0 = 6, y0 = 24, x1 = 12, y1 = 28 },
  { x0 = 20, y0 = 18, x1 = 25, y1 = 22 },
  { x0 = 20, y0 = 30, x1 = 26, y1 = 34 },
  { x0 = 34, y0 = 24, x1 = 38, y1 = 28 },
}
for _, b in ipairs(DECOR) do fillRect(b.x0, b.y0, b.x1, b.y1, House) end
local SQUARES = { { 16, 24 }, { 30, 30 }, { 40, 34 }, { 54, 12 } }
for _, s in ipairs(SQUARES) do
  fillRect(s[1], s[2], s[1] + 2, s[2] + 2, Grass)
  set(s[1] + 1, s[2] + 1, Tree)
end
for i = 0, 23 do
  local x = math.floor(((i * 61) % 89) / 89 * TW)
  local y = math.floor(((i * 137) % 83) / 83 * TH)
  if get(x, y) == Pavement then set(x, y, Flower) end
end
set(48, 35, Rock)
set(49, 39, Rock)
set(54, 36, Tree)
set(11, 38, Bus)

-- controle 1 : grille identique a celle du jeu (grille_luxembourg.json, ou grille=<json>)
do
  local path = app.params.grille
  if not path then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    path = src:match("^(.*)/[^/]*$") .. "/grille_luxembourg.json"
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

if app.params.ascii then
  local CH = { [Pavement] = ".", [House] = "#", [HouseMiteux] = "M", [DoorClausen] = "C", [DoorClosed] = "D", [Grass] = "g", [Tree] = "T", [Flower] = "f", [Rock] = "R", [Bus] = "B" }
  local hdr = "   "
  for x = 0, TW - 1 do hdr = hdr .. (x % 10) end
  print(hdr)
  for y = 0, TH - 1 do
    local row = string.format("%2d ", y)
    for x = 0, TW - 1 do row = row .. (CH[get(x, y)] or "?") end
    print(row)
  end
  return
end

-- ------------------------------------------------------------------ outils
local hash, vnoise, C = px.hash, px.vnoise, px.hex
local function isBld(t) return t == House or t == HouseMiteux or t == DoorClausen or t == DoorClosed end
local function cellT(x, y) return get(x // T, y // T) end
-- distance (px) du centre du pixel au batiment le plus proche (cases voisines)
local function bldDist(x, y)
  local cx, cy = x // T, y // T
  local best = 99
  for dy = -1, 1 do
    for dx = -1, 1 do
      if isBld(get(cx + dx, cy + dy)) then
        local rx0, ry0 = (cx + dx) * T, (cy + dy) * T
        local ex = math.max(rx0 - (x + 0.5), 0, (x + 0.5) - (rx0 + T))
        local ey = math.max(ry0 - (y + 0.5), 0, (y + 0.5) - (ry0 + T))
        local d = math.sqrt(ex * ex + ey * ey)
        if d < best then best = d end
      end
    end
  end
  return best
end
-- rectangle arrondi : distance signee (< 0 dedans)
local function rrect(x, y, r)
  local cx, cy = (r[1] + r[3] + 1) / 2, (r[2] + r[4] + 1) / 2
  local hx, hy, rr = (r[3] - r[1] + 1) / 2, (r[4] - r[2] + 1) / 2, r[5]
  local qx = math.abs(x + 0.5 - cx) - (hx - rr)
  local qy = math.abs(y + 0.5 - cy) - (hy - rr)
  return math.sqrt(math.max(qx, 0) ^ 2 + math.max(qy, 0) ^ 2) + math.min(math.max(qx, qy), 0) - rr
end
-- teinte assombrie pour les ombres portees (palette fermee : calculee une fois par teinte)
local function darker(c)
  local r, g, b = px.pc.rgbaR(c), px.pc.rgbaG(c), px.pc.rgbaB(c)
  return px.pc.rgba(math.floor(r * 0.80), math.floor(g * 0.82), math.floor(b * 0.88))
end

-- ------------------------------------------------------------------ zones
local SW = 12                                                  -- trottoir (px)
local PLAZAS = {
  { 640, 320, 1087, 447, 20 },     -- place devant Clausen
  { 864, 800, 1119, 1215, 28 },    -- place centrale (square du milieu)
  { 32, 1056, 639, 1247, 24 },     -- parvis de la Gare centrale
}
local BELVAL = { 1376, 960, 1875, 1363, 28 }
local LANE = { 224, 1250, 607, 1309, 6 }                        -- voie de bus de la gare
local function inPlaza(x, y)
  for _, r in ipairs(PLAZAS) do if rrect(x, y, r) < 0 then return true end end
  return false
end

-- ------------------------------------------------------------------ palette
local P = {
  -- paves de rue (gres gris-beige, rangs decales)
  cob = C("a39c8e"), cobAlt = C("989183"), cobWarm = C("a89c88"), cobLt = C("b6af9f"), cobSh = C("8e8779"), cobJ = C("7d776b"),
  -- trottoirs en dalles claires, bordure de granit
  slab = C("cbc4b4"), slabLt = C("dcd6c8"), slabSh = C("b9b2a2"), slabJ = C("a69f8f"),
  curb = C("dedad1"), curbSh = C("bdb8ad"), gutter = C("5f5a52"),
  -- places : paves en eventail (queue de paon), plus chauds
  fan = C("b3a790"), fanAlt = C("aa9e87"), fanLt = C("c3b8a1"), fanMid = C("a09480"), fanJ = C("8a7f6b"),
  -- Belval : dalles de beton clair, liseres d'acier Corten
  con = C("bcbcb6"), conAlt = C("b2b2ab"), conLt = C("cdcdc7"), conJ = C("9a9a94"),
  rust = C("8e4a2a"), rustLt = C("b4643a"), rustDk = C("6a3319"),
  -- voie de bus : enrobe
  asp = C("56585e"), asp2 = C("4e5055"), aspLt = C("64666c"), paint = C("ece8dc"), paintSh = C("c9c5ba"),
  -- herbe des squares (celle de la Normandie)
  grass = C("5eaa48"), grassMid = C("56a043"), grassPale = C("6cb652"), grassDk = C("4c933d"), grassLt = C("82c563"), grassSh = C("356b2b"),
  -- terre des parterres
  soil = C("6e4c33"), soilDk = C("553a27"), soilLt = C("86613f"),
  -- fonte (plaques d'egout, grilles)
  iron = C("6a6c72"), ironLt = C("888b92"), ironDk = C("4c4e54"),
  -- rails (tram du boulevard ; rouilles a Belval)
  rail = C("c9ccd2"), railDk = C("54565c"), railBed = C("b3aea2"),
  oldRail = C("a0674a"), oldRailDk = C("5e3622"),
  -- terrasse en bois de Belval
  wood = C("a8743f"), woodDk = C("8a5a34"), woodLt = C("c48a50"), woodJ = C("5e3b22"),
  -- flaques et craie
  puddle = C("8fa3ae"), puddleLt = C("b7c9d2"), puddleDk = C("76889a"), chalk = C("eeeae0"),
}

-- ------------------------------------------------------------------ sol
local sol = {}
local zone = {}   -- 1 rue, 2 trottoir, 3 place, 4 Belval, 5 voie de bus, 6 herbe, 7 sous batiment
for y = 0, H - 1 do
  for x = 0, W - 1 do
    local i = y * W + x
    local t = cellT(x, y)
    local col, z
    if t == Grass or (t == Tree and x // T ~= 54) then
      z = 6
      col = P.grass
      local nv = vnoise(x, y, 40, 311) + (vnoise(x, y, 13, 314) - 0.5) * 0.25
      if nv > 0.62 then col = P.grassMid elseif vnoise(x, y, 33, 312) > 0.66 then col = P.grassPale end
    elseif isBld(t) then
      z = 7
      col = P.slab
    else
      local d = bldDist(x, y)
      if rrect(x, y, LANE) < 0 then
        z = 5
      elseif rrect(x, y, BELVAL) < 0 then
        z = 4
      elseif inPlaza(x, y) and d >= 4 then
        z = 3
      elseif d < SW then
        z = 2
      else
        z = 1
      end
      if z == 1 then
        -- paves carres 5x5 (joint de 1), rangs decales d'un demi-pave, coins
        -- arrondis, eclaires en haut a gauche ; trois teintes de pierre
        local row = y // 6
        local off = (row % 2) * 3
        local u, w = (x + off) % 6, y % 6
        local id = hash((x + off) // 6, row, 316)
        local base = (id < 0.30) and P.cobAlt or ((id < 0.42) and P.cobWarm or P.cob)
        col = base
        if u == 5 or w == 5 or ((u == 0 or u == 4) and (w == 0 or w == 4)) then col = P.cobJ
        elseif w == 0 or u == 0 then col = (base == P.cobAlt) and P.cob or P.cobLt
        elseif u == 4 or w == 4 then col = P.cobSh end
      elseif z == 2 then
        if d >= SW - 1 then col = P.gutter
        elseif d >= SW - 3 then col = (d >= SW - 2) and P.curbSh or P.curb
        else
          -- dalles 16x10 decalees
          local row = y // 10
          local off = (row % 2) * 8
          local u, w = (x + off) % 16, y % 10
          col = (hash((x + off) // 16, row, 317) < 0.2) and P.slabSh or P.slab
          if u == 0 or w == 9 then col = P.slabJ elseif w == 0 or u == 1 then col = P.slabLt end
        end
      elseif z == 3 then
        -- eventails : cercles de rayon R centres sur (i*2R + (j%2)*R, j*R) ;
        -- le plus bas qui contient le point est dessus
        local R = 24
        local j0 = y // R
        col = P.fan
        for j = j0 + 1, j0 - 1, -1 do
          local ox = (j % 2) * R
          local ci = math.floor((x - ox + R) / (2 * R))
          local cx, cy = ci * 2 * R + ox, j * R
          local dx, dy = x + 0.5 - cx, y + 0.5 - cy
          local dd = math.sqrt(dx * dx + dy * dy)
          if dd < R then
            local ring = math.floor(dd / 5)
            local s = (math.atan(dy, dx) + math.pi) * dd
            local k = math.floor(s / 6 + ring * 0.5)
            col = (hash(k * 7 + ring, ci * 13 + j, 318) < 0.3) and P.fanAlt or P.fan
            if dd > R - 1.1 then col = P.fanJ
            elseif dd % 5 < 1 or (s / 6 + ring * 0.5) % 1 < 0.17 then col = P.fanMid
            elseif dd % 5 < 2 then col = P.fanLt end
            break
          end
        end
      elseif z == 4 then
        -- beton : dalles carrees de 24 posees a joints alignes, trois teintes ;
        -- une bande d'acier Corten toutes les 5 rangees et sur le pourtour
        local u, w = x % 24, (y - BELVAL[2]) % 24
        local h = hash(x // 24, (y - BELVAL[2]) // 24, 319)
        col = (h < 0.25) and P.conAlt or ((h < 0.38) and P.conLt or P.con)
        if u == 0 or w == 23 then col = P.conJ elseif (w == 0 or u == 1) and col ~= P.conLt then col = P.conLt end
        local band = (y - BELVAL[2]) % 120
        if band >= 58 and band < 62 then col = (band == 61) and P.rustDk or ((band == 58) and P.rustLt or P.rust) end
        local e = rrect(x, y, BELVAL)
        if e > -4 then col = (e > -1) and P.rustDk or ((e > -3) and P.rust or P.rustLt) end
      elseif z == 5 then
        col = (hash(x, y, 320) < 0.12) and P.asp2 or ((hash(x, y, 321) < 0.06) and P.aspLt or P.asp)
        local e = rrect(x, y, LANE)
        if e > -2 then col = P.curb end
        if e > -1 then col = P.gutter end
      end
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

-- bordure de granit autour des squares ----------------------------------
for _, s in ipairs(SQUARES) do
  local x0, y0, x1, y1 = s[1] * T, s[2] * T, (s[1] + 3) * T - 1, (s[2] + 3) * T - 1
  for y = y0, y1 do
    for x = x0, x1 do
      local e = math.min(x - x0, y - y0, x1 - x, y1 - y)
      if e < 3 then
        local col = P.curb
        if e == 2 then col = P.grassSh elseif (x - x0 == e and e < 2) or (y - y0 == e and e < 2) then col = P.curb else col = P.curbSh end
        sput(x, y, col)
      end
    end
  end
  -- touffes en "v" et mottes dans l'herbe
  for k = 1, 22 do
    local tx = x0 + 6 + math.floor(hash(s[1] * 31 + k, s[2], 340) * 84)
    local ty = y0 + 6 + math.floor(hash(s[1], s[2] * 31 + k, 341) * 84)
    local c1 = (hash(k, s[1], 343) < 0.35) and P.grassLt or P.grassDk
    sput(tx, ty, c1, 6); sput(tx + 2, ty, c1, 6); sput(tx + 1, ty + 1, c1, 6)
  end
end

-- voie de bus : lignes et marquage BUS ------------------------------------
local GLYPH = {
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, B = { "##.", "#.#", "##.", "#.#", "##." },
  C = { ".##", "#..", "#..", "#..", ".##" }, E = { "###", "#..", "##.", "#..", "###" },
  G = { ".##", "#..", "#.#", "#.#", ".##" }, L = { "#..", "#..", "#..", "#..", "###" },
  N = { "#..#", "##.#", "#.##", "#..#", "#..#" }, R = { "##.", "#.#", "##.", "#.#", "#.#" },
  S = { ".##", "#..", ".#.", "..#", "##." }, T = { "###", ".#.", ".#.", ".#.", ".#." },
  U = { "#.#", "#.#", "#.#", "#.#", "###" }, V = { "#.#", "#.#", "#.#", "#.#", ".#." },
  ["1"] = { ".#.", "##.", ".#.", ".#.", "###" }, ["3"] = { "##.", "..#", ".#.", "..#", "##." },
  [" "] = { "..", "..", "..", "..", ".." },
}
local function textWidth(text, k)
  local w = 0
  for n = 1, #text do w = w + (#GLYPH[text:sub(n, n)][1] + 1) * k end
  return w - k
end
-- ecrit un texte (lettres 3x5 agrandies k fois) ; put(x, y, col)
local function writeText(put, x0, y0, text, k, col, shCol)
  local gx = x0
  for n = 1, #text do
    local gph = GLYPH[text:sub(n, n)]
    for j = 1, 5 do
      for i = 1, #gph[j] do
        if gph[j]:sub(i, i) == "#" then
          for a = 0, k - 1 do
            for b = 0, k - 1 do
              if shCol then put(gx + (i - 1) * k + a + 1, y0 + (j - 1) * k + b + 1, shCol) end
            end
          end
        end
      end
    end
    for j = 1, 5 do
      for i = 1, #gph[j] do
        if gph[j]:sub(i, i) == "#" then
          for a = 0, k - 1 do for b = 0, k - 1 do put(gx + (i - 1) * k + a, y0 + (j - 1) * k + b, col) end end
        end
      end
    end
    gx = gx + (#gph[1] + 1) * k
  end
end
do
  -- ligne blanche discontinue au bord de la voie, BUS en grandes lettres
  for x = LANE[1] + 10, LANE[3] - 10 do
    if (x - LANE[1]) % 14 < 8 then sput(x, LANE[2] + 5, P.paint, 5); sput(x, LANE[4] - 5, P.paint, 5) end
  end
  local tw = textWidth("BUS", 3)
  writeText(function(x, y, c) sput(x, y, c, 5) end, 416 - tw // 2, 1272, "BUS", 3, P.paint, P.paintSh)
end

-- plaques d'egout et grilles d'avaloir ----------------------------------
local function manhole(cx, cy)
  for y = cy - 5, cy + 5 do
    for x = cx - 5, cx + 5 do
      local d = math.sqrt((x + 0.5 - cx - 0.5) ^ 2 + (y + 0.5 - cy - 0.5) ^ 2)
      if d <= 5.2 then
        local col = P.iron
        if d > 4.3 then col = P.ironDk
        elseif (x + y) % 3 == 0 then col = P.ironLt end
        if d > 4.3 and x < cx and y < cy then col = P.ironDk end
        sput(x, y, col)
      end
    end
  end
end
local function grate(x0, y0)
  for y = y0, y0 + 4 do for x = x0, x0 + 9 do sput(x, y, ((x - x0) % 2 == 1 and y > y0 and y < y0 + 4) and P.ironDk or P.iron) end end
end
for k = 1, 60 do
  local x = 40 + math.floor(hash(k, 1, 600) * (W - 80))
  local y = 40 + math.floor(hash(k, 2, 601) * (H - 80))
  if zoneAt(x - 6, y - 6) == 1 and zoneAt(x + 6, y + 6) == 1 and zoneAt(x + 6, y - 6) == 1 and zoneAt(x - 6, y + 6) == 1 then
    if hash(k, 3, 602) < 0.45 then manhole(x, y) end
  end
end
-- grilles le long des bordures (cote rue)
for k = 1, 220 do
  local x = 40 + math.floor(hash(k, 4, 603) * (W - 80))
  local y = 40 + math.floor(hash(k, 5, 604) * (H - 80))
  local i = y * W + x
  if zone[i] == 1 and sol[(y - 1) * W + x] == P.gutter and zoneAt(x + 10, y) == 1 and sol[(y - 1) * W + x + 9] == P.gutter and hash(k, 6, 605) < 0.35 then
    grate(x, y)
  end
end

-- passages pietons : bandes blanches sur la rue (jamais sur trottoir)
local CROSSINGS = {
  -- { x0, y0, x1, y1, vertical } : bandes perpendiculaires au sens de la traversee
  { 390, 36, 440, 186, false },     -- boulevard nord, au debouche de la rue entre les deux premiers immeubles
  { 1320, 36, 1370, 186, false },   -- boulevard nord, a l'est
  { 36, 700, 186, 750, true },      -- rue ouest
}
for _, c in ipairs(CROSSINGS) do
  for y = c[2], c[4] do
    for x = c[1], c[3] do
      local k = c[5] and (x - c[1]) or (y - c[2])
      if k % 12 < 6 then
        local edge = (k % 12 == 5)
        sput(x, y, edge and P.paintSh or P.paint, 1)
      end
    end
  end
end

-- rails a fleur du sol : tram sur le boulevard nord, voie industrielle a Belval
local function railPair(x0, x1, y, c, cDk, bed)
  for x = x0, x1 do
    for _, ry in ipairs({ y, y + 12 }) do
      local z = zoneAt(x, ry)
      if z == 1 or z == 3 or z == 4 then
        if bed then sput(x, ry - 1, bed); sput(x, ry + 2, bed) end
        sput(x, ry, c); sput(x, ry + 1, cDk)
      end
    end
  end
end
railPair(T, W - T - 1, 98, P.rail, P.railDk, P.railBed)
railPair(BELVAL[1] + 6, BELVAL[3], 1326, P.oldRail, P.oldRailDk, nil)
-- terrasse en bois a Belval (lames de 5 px, longueurs variees)
do
  local X0, Y0, X1, Y1 = 1590, 996, 1742, 1068
  for y = Y0, Y1 do
    local row = (y - Y0) // 5
    for x = X0, X1 do
      local off = math.floor(hash(row, 1, 620) * 40)
      local seg = (x - X0 + off) // 38
      local col = (hash(seg, row, 621) < 0.35) and P.woodDk or P.wood
      if (y - Y0) % 5 == 4 or (x - X0 + off) % 38 == 0 then col = P.woodJ
      elseif (y - Y0) % 5 == 0 then col = P.woodLt end
      if x == X0 or x == X1 or y == Y0 or y == Y1 then col = P.woodJ end
      sput(x, y, col, 4)
    end
  end
end
-- cercle d'acier Corten incruste autour du point de Belval (ou apparait Petit-Choupisson)
do
  local cx, cy = 1632, 1184
  for y = cy - 46, cy + 46 do
    for x = cx - 46, cx + 46 do
      local d = math.sqrt((x + 0.5 - cx) ^ 2 + (y + 0.5 - cy) ^ 2)
      if d >= 39 and d < 43 and zoneAt(x, y) == 4 then
        sput(x, y, (d < 40) and P.rustLt or ((d >= 42) and P.rustDk or P.rust))
      end
    end
  end
end
-- flaques (reflet du ciel) sur les paves de la rue
local function puddle(cx, cy, rx, ry, seed)
  for y = cy - ry - 2, cy + ry + 2 do
    for x = cx - rx - 3, cx + rx + 3 do
      local d = ((x + 0.5 - cx) / rx) ^ 2 + ((y + 0.5 - cy) / ry) ^ 2 + (vnoise(x, y, 7, seed) - 0.5) * 0.6
      if d < 1 and zoneAt(x, y) == 1 then
        local col = P.puddle
        if d > 0.72 then col = P.puddleDk
        elseif (x - cx) - (y - cy) * 2 > -rx * 0.5 and (x - cx) - (y - cy) * 2 < -rx * 0.5 + 3 then col = P.puddleLt end
        sput(x, y, col)
      end
    end
  end
end
puddle(440, 440, 14, 6, 630)
puddle(1290, 420, 18, 7, 631)
puddle(760, 1340, 12, 5, 632)
puddle(1600, 362, 10, 4, 633)
puddle(600, 880, 9, 4, 634)
-- marelle et soleil a la craie sur la place centrale
do
  local function chalkRect(x0, y0, x1, y1)
    for x = x0, x1 do sput(x, y0, P.chalk, 3); sput(x, y1, P.chalk, 3) end
    for y = y0, y1 do sput(x0, y, P.chalk, 3); sput(x1, y, P.chalk, 3) end
  end
  local cx, by = 904, 1196
  local cells = { { 0 }, { 0 }, { -1, 1 }, { 0 }, { -1, 1 }, { 0 } }
  for k, c in ipairs(cells) do
    local y1 = by - (k - 1) * 13
    for _, s in ipairs(c) do
      local x0 = cx - 7 + s * 7
      chalkRect(x0, y1 - 13, x0 + 14, y1)
    end
  end
  local top = by - #cells * 13
  for x = cx - 8, cx + 8 do
    local dy = math.floor(math.sqrt(math.max(0, 64 - (x - cx) ^ 2)) + 0.5)
    sput(x, top - dy, P.chalk, 3)
  end
  -- petit soleil
  local sx, sy = 950, 1170
  for a = 0, 15 do
    local ang = a / 16 * math.pi * 2
    sput(math.floor(sx + math.cos(ang) * 5 + 0.5), math.floor(sy + math.sin(ang) * 5 + 0.5), P.chalk, 3)
  end
  for a = 0, 7 do
    local ang = a / 8 * math.pi * 2
    for r = 8, 10 do sput(math.floor(sx + math.cos(ang) * r + 0.5), math.floor(sy + math.sin(ang) * r + 0.5), P.chalk, 3) end
  end
end

-- feuilles tombees autour des arbres, et quelques unes ailleurs
local LEAVES = { C("d9a13a"), C("c47a2c"), C("e8c25a") }
local TREES = { { 17, 25 }, { 31, 31 }, { 41, 35 }, { 55, 13 }, { 54, 36 } }
for ti, tr in ipairs(TREES) do
  for k = 1, 26 do
    local a = hash(ti, k, 610) * math.pi * 2
    local r = 30 + hash(k, ti, 611) * 46
    local x = math.floor(tr[1] * T + 16 + math.cos(a) * r)
    local y = math.floor(tr[2] * T + 22 + math.sin(a) * r * 0.7)
    local z = zoneAt(x, y)
    if z >= 1 and z <= 4 and zoneAt(x + 1, y) == z then
      local c = LEAVES[1 + math.floor(hash(k, ti, 612) * 3)]
      sput(x, y, c); sput(x + 1, y, c)
      if hash(k, ti, 613) < 0.5 then sput(x, y - 1, c) end
    end
  end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
-- avant-plan 2.5D (cartes/avant.lua) : chaque immeuble et chaque arbre est peint sous AV.obj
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

local BOUT = C("2b1d18")
local SLATE = { C("333b4b"), C("485366"), C("616e84"), C("8490a6") }
local SLATE_OUT = C("1c212c")
local ZINC = { C("5f6b7a"), C("7a8797"), C("95a2b1"), C("b9c4d0") }
local BRICK = { C("6e2e24"), C("8e3e2e"), C("a8503a"), C("c26a50") }
local POT, POT_DK = C("c9744f"), C("8e4a30")
local GLASS, GLASS_LT, GLINT = C("6fb6e0"), C("a9dcf4"), C("e8f8ff")
local GLASS_DK = C("4f8fbf")
local FRAME, FRAME_SH = C("f4f1e8"), C("c3bcad")
local IRON, IRON_LT = C("2f3440"), C("596070")
local FLOWERS = { C("e8453a"), C("f28cb1"), C("fbf7f0"), C("f6d34a") }
local LEAFC, LEAFC_DK = C("5aa03f"), C("3f7a2d")
local FLAG = { C("e0323a"), C("f4f1e8"), C("3fa9dc") }
local WARM, WARM_LT, WARM_DK = C("f3d58b"), C("fbeab8"), C("d9a94e")

local STYLES = {
  creme = { C("a8977a"), C("cfc0a0"), C("e8ddc2"), C("f6efdc") },
  jaune = { C("b39a5e"), C("d8be80"), C("eed9a0"), C("f8eac4") },
  sauge = { C("8f9e80"), C("b3c0a0"), C("cfd9bf"), C("e4ecd8") },
  bleu = { C("8a96a4"), C("afbac6"), C("ccd5de"), C("e4eaef") },
  saumon = { C("ae8870"), C("d0aa90"), C("e8c8b0"), C("f5e0ce") },
  gres = { C("8a7556"), C("ad9570"), C("c9b28a"), C("dfcda6") },
  rose = { C("995276"), C("bd6f94"), C("d98fb0"), C("efb6cd") },
}

-- geometrie commune d'un immeuble : sol (bas du mur) sur l'avant-derniere
-- ligne des cases, murs de 84 px (4 cases) ou 108 px (5 cases), toit a la
-- Mansart qui deborde de 20 px au-dessus des cases (vue 3/4).
local function geom(b)
  local g = {}
  g.X0, g.X1 = b.x0 * T, (b.x1 + 1) * T - 1
  g.Y0, g.Y1 = b.y0 * T, (b.y1 + 1) * T - 1
  g.wx0, g.wx1 = g.X0 + 3, g.X1 - 3
  g.ground = g.Y1 - 2
  local ht = b.y1 - b.y0 + 1
  g.nUp = (ht >= 5) and 3 or 2
  g.top = g.ground - ((ht >= 5) and 108 or 84)
  g.rdc0 = g.ground - 29                -- haut du rez-de-chaussee
  g.fh = (g.rdc0 - 4 - (g.top + 5)) // g.nUp
  -- travees (colonnes de fenetres)
  local usable = g.wx1 - g.wx0 + 1
  g.nb = math.max(3, math.floor(usable / 30))
  g.bays = {}
  for k = 0, g.nb - 1 do g.bays[#g.bays + 1] = math.floor(g.wx0 + usable * (k + 0.5) / g.nb) end
  if b.doorCol then g.dcx = b.doorCol * T + 16 end
  return g
end
local function buildingShadow(g)
  local s0 = g.top - 30
  for y = s0, g.ground + 4 do
    for x = g.X1 + 3, g.X1 + 3 + math.min(10, (y - s0) // 2 + 1) do if x < W then shadow[y * W + x] = true end end
  end
  for y = g.ground + 2, g.ground + 6 do for x = g.X0 + 6, g.X1 + 10 do if x < W then shadow[y * W + x] = true end end end
end

-- mur en pierre de taille ou enduit : assises fines, refends au rez-de-chaussee
local function wall(g, st, stucco, dirty)
  for y = g.top, g.ground do
    for x = g.wx0, g.wx1 do
      local col = st[3]
      if y >= g.rdc0 then
        -- refends : rainures horizontales tous les 5 px
        local r = (y - g.rdc0) % 5
        if r == 4 then col = st[2] elseif r == 0 then col = st[4] end
        if not stucco and ((x + ((y - g.rdc0) // 5 % 2) * 7) % 14 == 0) and r ~= 4 then col = st[2] end
      elseif not stucco then
        local r = (y - g.top) % 7
        if r == 6 and hash(x // 11, y // 7, 700) < 0.85 then col = st[2] end
        if r ~= 6 and (x + ((y - g.top) // 7 % 2) * 9) % 18 == 0 then col = st[2] end
      elseif dirty and hash(x // 3, y // 3, 701) < 0.04 then
        col = st[2]
      end
      dput(x, y, col)
    end
    dput(g.wx0, y, st[4]); dput(g.wx1, y, st[2]); dput(g.wx1 - 1, y, st[2])
  end
  -- soubassement
  rect(g.wx0, g.ground - 4, g.wx1, g.ground, st[2])
  for x = g.wx0, g.wx1 do dput(x, g.ground - 5, st[4]); dput(x, g.ground, st[1]) end
  -- bandeau entre rez-de-chaussee et etages
  rect(g.wx0 - 1, g.rdc0 - 3, g.wx1 + 1, g.rdc0 - 1, st[3])
  for x = g.wx0 - 1, g.wx1 + 1 do dput(x, g.rdc0 - 3, st[4]); dput(x, g.rdc0 - 1, st[2]); dput(x, g.rdc0, st[1]) end
  -- corniche sous le toit, a denticules
  rect(g.wx0 - 2, g.top, g.wx1 + 2, g.top + 4, st[3])
  for x = g.wx0 - 2, g.wx1 + 2 do
    dput(x, g.top, st[4]); dput(x, g.top + 4, st[1])
    if (x - g.wx0) % 3 == 0 then dput(x, g.top + 3, st[2]) end
  end
  dput(g.wx0 - 3, g.top, BOUT); dput(g.wx0 - 3, g.top + 1, BOUT); dput(g.wx0 - 3, g.top + 2, BOUT); dput(g.wx0 - 3, g.top + 3, BOUT); dput(g.wx0 - 3, g.top + 4, BOUT)
  dput(g.wx1 + 3, g.top, BOUT); dput(g.wx1 + 3, g.top + 1, BOUT); dput(g.wx1 + 3, g.top + 2, BOUT); dput(g.wx1 + 3, g.top + 3, BOUT); dput(g.wx1 + 3, g.top + 4, BOUT)
end
local function outlineWalls(g)
  for y = g.top + 5, g.ground + 1 do dput(g.wx0 - 1, y, BOUT); dput(g.wx1 + 1, y, BOUT) end
  for x = g.wx0 - 1, g.wx1 + 1 do dput(x, g.ground + 1, BOUT) end
end

-- fenetre : encadrement, carreaux, reflet ; options : arch (plein cintre),
-- surround (chambranle de pierre), shutters, box (jardiniere), rail (balconnet), lintel
local function window(cx, y0, w, h, st, o)
  o = o or {}
  local x0, x1 = cx - w // 2, cx - w // 2 + w - 1
  if o.surround then
    rect(x0 - 3, y0 - 3, x1 + 3, y0 + h + 1, BOUT)
    rect(x0 - 2, y0 - 2, x1 + 2, y0 + h, o.surround[1])
    for y = y0 - 2, y0 + h do dput(x1 + 2, y, o.surround[2]) end
    for x = x0 - 2, x1 + 2 do dput(x, y0 - 2, o.surround[3]) end
  end
  if o.lintel then
    -- corniche de fenetre en saillie : lumiere dessus, ombre dessous
    rect(x0 - 3, y0 - 4, x1 + 3, y0 - 3, st[3])
    for x = x0 - 3, x1 + 3 do dput(x, y0 - 4, st[4]); dput(x, y0 - 2, st[1]) end
  end
  if o.shutters then
    local sc, sd = o.shutters[1], o.shutters[2]
    for side, sx in ipairs({ x0 - 6, x1 + 2 }) do
      if not (o.brokenShutter and side == 2) then
        rect(sx - 1, y0 - 1, sx + 5, y0 + h, BOUT)
        rect(sx, y0, sx + 4, y0 + h - 1, sc)
        for y = y0, y0 + h - 1 do dput(sx + 4, y, sd) end
        for y = y0 + 2, y0 + h - 3, 3 do for x = sx + 1, sx + 3 do dput(x, y, sd) end end
      end
    end
  end
  rect(x0 - 1, y0 - 1, x1 + 1, y0 + h, BOUT)
  local fr, frs = o.frame or FRAME, o.frameSh or FRAME_SH
  rect(x0, y0, x1, y0 + h - 1, fr)
  rect(x0 + 1, y0 + 1, x1 - 1, y0 + h - 2, GLASS)
  rect(x0 + 1, y0 + 1, x1 - 1, y0 + 2, GLASS_LT)
  for y = y0 + h - 5, y0 + h - 2 do for x = x0 + 1, x1 - 1 do if (x + y) % 5 == 0 then dput(x, y, GLASS_DK) end end end
  dput(x0 + 2, y0 + 3, GLINT); dput(x0 + 2, y0 + 4, GLINT); dput(x0 + 3, y0 + 3, GLINT)
  local mx = cx - ((w % 2 == 0) and 1 or 0)
  for y = y0 + 1, y0 + h - 2 do dput(mx, y, fr) end
  for x = x0 + 1, x1 - 1 do dput(x, y0 + h // 2 - 1, fr) end
  for y = y0 + 1, y0 + h - 2 do dput(x1, y, frs) end
  if o.arch then
    -- plein cintre : on arrondit le haut, cle de voute au sommet
    local r = w // 2 + 1
    for y = y0 - r, y0 + 1 do
      for x = x0 - 1, x1 + 1 do
        local dx, dy = x + 0.5 - (cx - ((w % 2 == 0) and 0 or -0.5)), y + 0.5 - (y0 + 1)
        local d = math.sqrt(dx * dx + dy * dy)
        if dy <= 0 then
          if d <= r - 2 then dput(x, y, (y < y0 - r + 4) and GLASS_LT or GLASS)
          elseif d <= r - 1 then dput(x, y, fr)
          elseif d <= r then dput(x, y, BOUT) end
        end
      end
    end
    rect(cx - 2, y0 - r - 2, cx + 1, y0 - r + 1, st[4])
    rect(cx - 2, y0 - r + 1, cx + 1, y0 - r + 1, st[2])
    dput(cx - 3, y0 - r - 2, BOUT); dput(cx + 2, y0 - r - 2, BOUT)
    for x = cx - 3, cx + 2 do dput(x, y0 - r - 3, BOUT) end
  end
  if o.box then
    local by = y0 + h
    rect(x0 - 2, by + 1, x1 + 2, by + 3, o.box)
    for x = x0 - 2, x1 + 2 do dput(x, by + 3, BRICK[1]); dput(x, by + 4, BOUT) end
    dput(x0 - 3, by + 1, BOUT); dput(x0 - 3, by + 2, BOUT); dput(x0 - 3, by + 3, BOUT)
    dput(x1 + 3, by + 1, BOUT); dput(x1 + 3, by + 2, BOUT); dput(x1 + 3, by + 3, BOUT)
    for k = 0, (w + 2) // 2 do
      local fx = x0 - 1 + k * 2
      local dead = o.deadBox
      dput(fx, by, dead and C("8a6a3a") or LEAFC); dput(fx + 1, by, dead and C("6a4e2a") or LEAFC_DK)
      if k % 2 == 0 and not dead then dput(fx, by - 1, FLOWERS[(k // 2 + (o.seed or 0)) % #FLOWERS + 1]) end
    end
  elseif o.rail then
    -- balconnet en fer forge sur le bas de la fenetre
    local ry = y0 + h - 5
    for x = x0 - 2, x1 + 2 do dput(x, ry, IRON); dput(x, y0 + h, IRON) end
    for x = x0 - 2, x1 + 2, 2 do for y = ry, y0 + h do dput(x, y, IRON) end end
    for x = x0 - 1, x1 + 1, 4 do dput(x, ry + 2, IRON_LT) end
    for x = x0 - 2, x1 + 2 do dput(x, y0 + h + 1, st[1]) end
  else
    rect(x0 - 2, y0 + h + 1, x1 + 2, y0 + h + 1, st[4])
    rect(x0 - 2, y0 + h + 2, x1 + 2, y0 + h + 2, st[2])
  end
end
-- balcon filant : dalle de pierre, garde-corps en fer forge sur toute la largeur
local function balcony(g, yb, st)
  local x0, x1 = g.wx0 + 2, g.wx1 - 2
  for x = x0, x1 do
    for y = yb - 7, yb - 1 do
      local ry = y - (yb - 7)
      if ry == 0 or ry == 6 or (x - x0) % 2 == 0 then
        local col = IRON
        if ry > 0 and ry < 6 and (x - x0) % 8 == 4 then col = IRON_LT end
        dput(x, y, col)
      end
    end
    if (x - x0) % 8 == 2 then dput(x, yb - 4, IRON); dput(x + 1, yb - 5, IRON); dput(x + 1, yb - 3, IRON); dput(x + 2, yb - 4, IRON) end
  end
  rect(x0 - 1, yb, x1 + 1, yb + 1, st[4])
  for x = x0 - 1, x1 + 1 do dput(x, yb + 1, st[3]); dput(x, yb + 2, st[1]); dput(x, yb + 3, st[2]) end
  dput(x0 - 2, yb, BOUT); dput(x0 - 2, yb + 1, BOUT); dput(x1 + 2, yb, BOUT); dput(x1 + 2, yb + 1, BOUT)
end
-- drapeau luxembourgeois sur une hampe inclinee
local function flag(x, y)
  for k = 0, 9 do dput(x + k, y - k // 2, C("8a8c99")) end
  dput(x - 1, y, BOUT)
  local fx, fy = x + 9, y - 5
  for j = 0, 8 do
    for i = 0, 11 do
      local wave = ((i // 4) % 2 == 1) and 1 or 0
      local col = FLAG[1 + j // 3]
      if i == 11 or (j % 3 == 2 and i > 8) then col = darker(col) end
      dput(fx + i, fy + j + wave, col)
    end
  end
  for j = -1, 9 do dput(fx + 12, fy + j + 1, BOUT) end
  for i = 0, 11 do dput(fx + i, fy - 1 + (((i // 4) % 2 == 1) and 1 or 0), BOUT); dput(fx + i, fy + 9 + (((i // 4) % 2 == 1) and 1 or 0), BOUT) end
end
local function lantern(x, y)
  rect(x - 1, y, x + 4, y + 8, BOUT)
  rect(x, y + 1, x + 3, y + 7, C("f6d34a"))
  dput(x, y + 1, C("fff4b8")); dput(x + 1, y + 1, C("fff4b8")); dput(x, y + 2, C("fff4b8"))
  rect(x + 3, y + 4, x + 3, y + 7, C("d9a92c"))
  dput(x + 1, y - 1, BOUT); dput(x + 2, y - 1, BOUT); dput(x + 2, y - 2, BOUT); dput(x + 3, y - 2, BOUT)
end

-- toit a la Mansart : brisis d'ardoise (avec lucarnes) sous un terrasson de
-- zinc a joints debout, faitage a 20 px au-dessus des cases, souches de
-- cheminee en brique avec leurs pots.
local function mansard(g, o)
  o = o or {}
  local ry1 = g.top - 1
  local rb = ry1 - 22
  local ry0 = g.Y0 - 20
  -- terrasson
  for y = ry0, rb - 1 do
    local t = (y - ry0) / (rb - 1 - ry0)
    local ins = math.floor((1 - t) * 15) + 2
    local rx0, rx1 = g.X0 - 2 + ins, g.X1 + 2 - ins
    for x = rx0, rx1 do
      local u = (x - g.X0) % 7
      local col = ZINC[3]
      if u == 0 then col = ZINC[4] elseif u == 1 then col = ZINC[2] end
      if x - rx0 < 2 then col = ZINC[4] elseif rx1 - x < 3 then col = ZINC[1] end
      if o.missing and hash(x // 7, y // 5, 720) < 0.05 then col = ZINC[1] end
      dput(x, y, col)
    end
    dput(rx0 - 1, y, SLATE_OUT); dput(rx1 + 1, y, SLATE_OUT)
  end
  for x = g.X0 - 2 + 17, g.X1 + 2 - 17 do dput(x, ry0 - 1, SLATE_OUT); dput(x, ry0, ZINC[4]); dput(x, ry0 + 1, ZINC[4]) end
  -- ligne de bris (arete entre terrasson et brisis)
  for x = g.X0 - 2, g.X1 + 2 do dput(x, rb - 1, ZINC[4]); dput(x, rb, SLATE_OUT) end
  -- brisis
  for y = rb + 1, ry1 do
    local rx0, rx1 = g.X0 - 3, g.X1 + 3
    local row = (y - rb - 1) // 4
    for x = rx0, rx1 do
      local yy = (y - rb - 1) % 4
      local xx = (x + (row % 2) * 3) % 6
      local col = (hash((x + (row % 2) * 3) // 6, row, 391) < 0.18) and SLATE[3] or SLATE[2]
      if yy == 3 then col = SLATE[1] elseif yy == 0 and xx > 0 and xx < 5 then col = SLATE[3] elseif xx == 0 then col = SLATE[1] end
      if x - rx0 < 2 then col = SLATE[4] elseif rx1 - x < 3 then col = SLATE[1] end
      if o.missing and hash((x + (row % 2) * 3) // 6, row, 721) < 0.04 then col = C("241c1a") end
      dput(x, y, col)
    end
    dput(rx0 - 1, y, SLATE_OUT); dput(rx1 + 1, y, SLATE_OUT)
  end
  -- gouttiere
  for x = g.X0 - 4, g.X1 + 4 do dput(x, ry1 + 1, ZINC[4]); dput(x, ry1 + 2, SLATE_OUT) end
  -- lucarnes : une travee sur deux (toutes si peu nombreuses)
  for k, cx in ipairs(g.bays) do
    if g.nb <= 4 or k % 2 == 1 then
      local st = o.dormerStone or STYLES.creme
      local dx0, dx1 = cx - 7, cx + 6
      local dy0 = rb - 6
      rect(dx0 - 1, dy0 - 1, dx1 + 1, ry1, BOUT)
      rect(dx0, dy0, dx1, ry1, st[3])
      for y = dy0, ry1 do dput(dx0, y, st[4]); dput(dx1, y, st[2]) end
      window(cx, dy0 + 5, 8, ry1 - dy0 - 6, st, { frame = FRAME })
      -- fronton cintre en zinc
      for y = dy0 - 6, dy0 - 1 do
        for x = dx0 - 1, dx1 + 1 do
          local ddx, ddy = (x + 0.5 - (cx - 0.5)) / 8.5, (y + 0.5 - dy0) / 6.5
          local d = ddx * ddx + ddy * ddy
          if d <= 1 then dput(x, y, (d > 0.7) and BOUT or ((x < cx) and ZINC[4] or ZINC[2])) end
        end
      end
    end
  end
  -- souches de cheminee
  local stacks = o.stacks or { g.X0 + 30, g.X1 - 30 }
  for _, sx in ipairs(stacks) do
    local x0, x1 = sx - 7, sx + 6
    local yT, yB = ry0 - 12, ry0 + 8
    rect(x0 - 1, yT - 1, x1 + 1, yB, BOUT)
    for y = yT, yB do
      for x = x0, x1 do
        local row = (y - yT) // 4
        local col = BRICK[3]
        if (y - yT) % 4 == 3 or (x + (row % 2) * 3) % 6 == 0 then col = BRICK[1] end
        if x == x0 then col = BRICK[4] elseif x >= x1 - 1 then col = BRICK[2] end
        dput(x, y, col)
      end
    end
    rect(x0 - 1, yT - 2, x1 + 1, yT, STYLES.creme[3])
    for x = x0 - 1, x1 + 1 do dput(x, yT - 3, BOUT); dput(x, yT + 1, BOUT); dput(x, yT, STYLES.creme[2]) end
    dput(x0 - 2, yT - 2, BOUT); dput(x0 - 2, yT - 1, BOUT); dput(x0 - 2, yT, BOUT)
    dput(x1 + 2, yT - 2, BOUT); dput(x1 + 2, yT - 1, BOUT); dput(x1 + 2, yT, BOUT)
    -- pots de terre cuite
    for px_ = x0 + 1, x1 - 2, 4 do
      rect(px_ - 1, yT - 8, px_ + 3, yT - 3, BOUT)
      rect(px_, yT - 7, px_ + 2, yT - 4, POT)
      dput(px_ + 2, yT - 7, POT_DK); dput(px_ + 2, yT - 6, POT_DK); dput(px_ + 2, yT - 5, POT_DK); dput(px_ + 2, yT - 4, POT_DK)
      dput(px_, yT - 7, C("e39a74"))
    end
  end
  if o.antenna then
    local ax, ay = o.antenna, ry0 - 2
    for k = 0, 16 do dput(ax + k // 6, ay - k, C("8a8c99")) end
    for k = -5, 5 do dput(ax + 2 + k, ay - 14 + math.abs(k) // 3, C("8a8c99")) end
    for k = -3, 3 do dput(ax + 1 + k, ay - 9, C("8a8c99")) end
  end
end

-- immeuble decoratif (ni porte ni enseigne) ------------------------------
-- style : cle de STYLES ; stone = pierre de taille (balcons, fer forge),
-- sinon enduit pastel luxembourgeois (chambranles, volets, jardinieres).
local SHUTTERS = { { C("4f7a5a"), C("3a5c43") }, { C("5a7aa0"), C("425d80") }, { C("8a8f98"), C("6a6f78") }, { C("a85a4a"), C("80423a") } }
local function decorBuilding(b, di)
  local g = geom(b)
  local sname = b.style
  local st = STYLES[sname]
  local stone = (sname == "creme" or sname == "gres")
  buildingShadow(g)
  wall(g, st, not stone)
  local sh = SHUTTERS[1 + (di % #SHUTTERS)]
  local surround = { STYLES.creme[4], STYLES.creme[2], C("fbf8ee") }
  -- rez-de-chaussee : grandes baies cintrees (pierre) ou fenetres a grilles
  for k, cx in ipairs(g.bays) do
    if stone then
      window(cx, g.rdc0 + 10, 12, 14, st, { arch = true, frame = st[4], frameSh = st[2] })
    else
      window(cx, g.rdc0 + 8, 10, 15, st, { surround = surround, rail = true })
    end
  end
  -- etages
  for f = 1, g.nUp do
    local fy1 = g.rdc0 - 4 - (f - 1) * g.fh
    local fy0 = fy1 - g.fh + 1
    local wh = math.min(15, g.fh - 8)
    for k, cx in ipairs(g.bays) do
      if stone then
        window(cx, fy0 + 5, 10, wh, st, { lintel = true, rail = (f ~= 2), frame = FRAME })
      else
        window(cx, fy0 + 5, 10, wh, st, { surround = surround, shutters = (f < g.nUp or di % 2 == 0) and sh or nil, box = ((k + f + di) % 3 == 0) and BRICK[2] or nil, seed = k + f })
      end
    end
    if stone and f == 2 then balcony(g, fy1 - 2, st) end
  end
  outlineWalls(g)
  -- lanternes et drapeau pour animer quelques facades
  if di % 3 == 0 then lantern(g.bays[1] + 11, g.rdc0 + 6) end
  if b.flag then flag(g.bays[b.flag] + 8, g.rdc0 - 16) end
  mansard(g, { stacks = (g.nb >= 6) and { g.X0 + 28, (g.X0 + g.X1) // 2, g.X1 - 28 } or nil })
  return g
end

-- Clausen : bar moderne dans un vieil immeuble de gres (les Rives de Clausen)
local function clausen(b)
  local g = geom(b)
  local st = STYLES.gres
  buildingShadow(g)
  wall(g, st, false)
  -- devanture : acier noir, grandes vitres eclairees chaud, porte vitree double
  local STEEL, STEEL_LT = C("2c3036"), C("4a5058")
  local fy0, fy1 = g.rdc0 + 1, g.ground - 5
  rect(g.wx0 + 2, fy0, g.wx1 - 2, fy1, STEEL)
  for x = g.wx0 + 2, g.wx1 - 2 do dput(x, fy0, STEEL_LT) end
  local panes = { { g.wx0 + 6, g.dcx - 14 }, { g.dcx + 13, g.wx1 - 6 } }
  for _, p in ipairs(panes) do
    local x0, x1 = p[1], p[2]
    rect(x0, fy0 + 3, x1, fy1 - 2, WARM)
    rect(x0, fy0 + 3, x1, fy0 + 4, WARM_LT)
    for x = x0, x1 do dput(x, fy1 - 2, WARM_DK) end
    -- meneaux, etagere de bouteilles, ampoules suspendues
    for x = x0 + 14, x1 - 4, 15 do for y = fy0 + 3, fy1 - 2 do dput(x, y, STEEL) end end
    for x = x0 + 2, x1 - 2 do dput(x, fy0 + 12, WARM_DK) end
    for x = x0 + 3, x1 - 3, 3 do
      if hash(x, 1, 730) < 0.8 then
        local bc = ({ C("3f7a4a"), C("8e3e2e"), C("5a4a8a"), C("c9a02c") })[1 + math.floor(hash(x, 2, 731) * 4)]
        dput(x, fy0 + 10, bc); dput(x, fy0 + 11, bc); dput(x, fy0 + 9, bc)
      end
    end
    for x = x0 + 5, x1 - 3, 9 do dput(x, fy0 + 3, STEEL); dput(x, fy0 + 4, STEEL); dput(x, fy0 + 5, C("fff4b8")); dput(x + 1, fy0 + 5, C("fff4b8")) end
    dput(x0 + 1, fy0 + 14, GLINT); dput(x0 + 2, fy0 + 14, GLINT); dput(x0 + 1, fy0 + 15, GLINT)
  end
  -- porte vitree double, sur la case de la porte
  local dx0, dx1 = g.dcx - 9, g.dcx + 8
  rect(dx0 - 1, fy0 + 1, dx1 + 1, g.ground, BOUT)
  rect(dx0, fy0 + 2, dx1, g.ground, STEEL)
  rect(dx0 + 2, fy0 + 4, g.dcx - 2, g.ground - 2, WARM)
  rect(g.dcx + 1, fy0 + 4, dx1 - 2, g.ground - 2, WARM)
  for y = fy0 + 4, g.ground - 2 do dput(g.dcx - 3, y, WARM_DK); dput(dx1 - 3, y, WARM_DK) end
  dput(g.dcx - 3, fy0 + 15, C("c9c9c9")); dput(g.dcx + 1, fy0 + 15, C("c9c9c9"))
  -- marche
  rect(dx0 - 3, g.ground + 1, dx1 + 3, g.ground + 2, C("9a9aa8"))
  for x = dx0 - 4, dx1 + 4 do dput(x, g.ground + 3, BOUT) end
  dput(dx0 - 4, g.ground + 1, BOUT); dput(dx0 - 4, g.ground + 2, BOUT); dput(dx1 + 4, g.ground + 1, BOUT); dput(dx1 + 4, g.ground + 2, BOUT)
  -- enseigne CLAUSEN sur le bandeau, guirlande lumineuse dessous
  local text = "CLAUSEN"
  local tw = textWidth(text, 1)
  local sx0, sx1 = g.dcx - tw // 2 - 4, g.dcx - tw // 2 + tw + 3
  local sy0 = g.rdc0 - 15
  rect(sx0 - 1, sy0 - 1, sx1 + 1, sy0 + 9, BOUT)
  rect(sx0, sy0, sx1, sy0 + 8, C("2f4a3a"))
  for x = sx0, sx1 do dput(x, sy0 + 8, C("223628")) end
  writeText(dput, g.dcx - tw // 2, sy0 + 2, text, 1, C("f2e6b0"))
  for x = g.wx0 + 4, g.wx1 - 4 do
    local t = (x - g.wx0 - 4) % 32
    local sag = math.floor(math.sin(t / 32 * math.pi) * 3 + 0.5)
    dput(x, g.rdc0 + 1 + sag, C("3a3030"))
    if t % 6 == 3 then dput(x, g.rdc0 + 2 + sag, C("ffe38a")); dput(x, g.rdc0 + 3 + sag, C("f6c24a")) end
  end
  -- etages : fenetres a volets bordeaux, jardinieres
  for f = 1, g.nUp do
    local fy1f = g.rdc0 - 4 - (f - 1) * g.fh
    local fy0f = fy1f - g.fh + 1
    for k, cx in ipairs(g.bays) do
      if not (f == 1 and math.abs(cx - g.dcx) < 16) then
        window(cx, fy0f + 5, 10, math.min(15, g.fh - 8), st, { lintel = true, shutters = { C("7a2f3a"), C("5a2230") }, box = (f == 1) and BRICK[2] or nil, seed = k })
      end
    end
  end
  outlineWalls(g)
  lantern(dx0 - 10, g.rdc0 + 4)
  lantern(dx1 + 7, g.rdc0 + 4)
  flag(g.wx1 - 30, g.rdc0 - 18)
  mansard(g, { dormerStone = st })
  return g
end

-- Appartement miteux : facade rose defraichie (enduit tache et ecaille,
-- volet decroche, carreau fele, jardiniere morte, tuiles manquantes)
local function miteux(b)
  local g = geom(b)
  local st = STYLES.rose
  buildingShadow(g)
  wall(g, st, true, true)
  -- coulures sous les fenetres et le long des murs
  for k, cx in ipairs(g.bays) do
    for f = 0, g.nUp do
      local yb = (f == 0) and (g.rdc0 + 25) or (g.rdc0 - 4 - (f - 1) * g.fh - 2)
      local len = 6 + math.floor(hash(k, f, 740) * 8)
      for j = 0, len do
        local xx = cx - 3 + math.floor(hash(k, f * 7 + j // 3, 741) * 2)
        if yb + j <= g.ground - 6 then dput(xx, yb + j, st[2]) end
        if j < len - 3 and yb + j <= g.ground - 6 then dput(xx + 5, yb + j, st[2]) end
      end
    end
  end
  -- plaques d'enduit tombees (brique a nu)
  for k, p in ipairs({ { g.wx0 + 12, g.top + 14 }, { g.wx1 - 34, g.rdc0 - 10 }, { g.wx0 + 58, g.rdc0 + 14 }, { g.wx1 - 14, g.top + 30 } }) do
    local w, h = 9 + (k % 2) * 4, 6 + (k % 3)
    for y = 0, h - 1 do
      for x = 0, w - 1 do
        local edge = (x == 0 or y == 0 or x == w - 1 or y == h - 1)
        local cut = (x == 0 and y == 0) or (x == w - 1 and y == h - 1) or (x == w - 1 and y == 0 and k % 2 == 0)
        if not cut then
          local col = BRICK[3]
          if (y % 3 == 2) or ((x + (y // 3) * 3) % 6 == 0) then col = BRICK[1] end
          if edge then col = (y == 0 or x == 0) and st[1] or st[4] end
          dput(p[1] + x, p[2] + y, col)
        end
      end
    end
  end
  -- rez-de-chaussee : porte fatiguee, deux fenetres a barreaux
  for k, cx in ipairs(g.bays) do
    if math.abs(cx - g.dcx) >= 18 then window(cx, g.rdc0 + 8, 10, 15, st, { rail = true, frame = C("e6dccb"), frameSh = C("b8ac98") }) end
  end
  local DW, DWD, DWL = C("6f7f78"), C("56645e"), C("8a9a92")
  local dx0, dx1 = g.dcx - 8, g.dcx + 8
  rect(dx0 - 1, g.rdc0 + 2, dx1 + 1, g.ground, BOUT)
  rect(dx0, g.rdc0 + 3, dx1, g.ground, DW)
  for y = g.rdc0 + 3, g.ground do dput(dx0, y, DWL); dput(dx1, y, DWD); dput(g.dcx, y, DWD) end
  for x = dx0, dx1 do dput(x, g.rdc0 + 3, DWL) end
  -- peinture ecaillee (bois a nu) et poignee
  for _, p in ipairs({ { dx0 + 3, g.rdc0 + 9 }, { dx1 - 5, g.rdc0 + 17 }, { dx0 + 4, g.ground - 5 } }) do
    dput(p[1], p[2], C("9a7a52")); dput(p[1] + 1, p[2], C("9a7a52")); dput(p[1], p[2] + 1, C("7a5a3a"))
  end
  dput(g.dcx + 3, g.rdc0 + 15, C("c9a02c")); dput(g.dcx + 3, g.rdc0 + 16, C("8a6a1c"))
  -- numero 13 sur une plaque de travers
  rect(dx1 + 4, g.rdc0 + 5, dx1 + 14, g.rdc0 + 13, BOUT)
  rect(dx1 + 5, g.rdc0 + 6, dx1 + 13, g.rdc0 + 12, C("2f5da0"))
  writeText(dput, dx1 + 6, g.rdc0 + 7, "13", 1, FRAME)
  -- marche fendue
  rect(dx0 - 3, g.ground + 1, dx1 + 3, g.ground + 2, C("9a9aa8"))
  dput(g.dcx - 2, g.ground + 1, C("6c6c7c")); dput(g.dcx - 1, g.ground + 2, C("6c6c7c"))
  for x = dx0 - 4, dx1 + 4 do dput(x, g.ground + 3, BOUT) end
  dput(dx0 - 4, g.ground + 1, BOUT); dput(dx0 - 4, g.ground + 2, BOUT); dput(dx1 + 4, g.ground + 1, BOUT); dput(dx1 + 4, g.ground + 2, BOUT)
  -- etages
  local SH = { C("6f8a80"), C("566b62") }
  for f = 1, g.nUp do
    local fy1 = g.rdc0 - 4 - (f - 1) * g.fh
    local fy0 = fy1 - g.fh + 1
    for k, cx in ipairs(g.bays) do
      local broken = (f == 2 and k == 2)
      window(cx, fy0 + 5, 10, math.min(15, g.fh - 8), st, {
        surround = { C("e6dccb"), C("b8ac98"), C("f4eee0") }, shutters = SH, brokenShutter = broken,
        box = (f == 1 and k == 3) and C("7a5a3a") or nil, deadBox = true,
      })
      if broken then
        -- volet decroche, penche sous la fenetre
        local sx, sy = cx + 7, fy0 + 5
        for j = 0, 13 do
          local x = sx + j // 4
          dput(x - 1, sy + 4 + j, BOUT); dput(x, sy + 4 + j, SH[1]); dput(x + 1, sy + 4 + j, SH[1]); dput(x + 2, sy + 4 + j, SH[1]); dput(x + 3, sy + 4 + j, SH[2]); dput(x + 4, sy + 4 + j, BOUT)
          if j % 3 == 1 then dput(x + 1, sy + 4 + j, SH[2]); dput(x + 2, sy + 4 + j, SH[2]) end
        end
        -- carreau fele
        dput(cx - 3, fy0 + 8, GLINT); dput(cx - 2, fy0 + 9, GLINT); dput(cx - 3, fy0 + 10, GLINT); dput(cx - 2, fy0 + 11, GLINT)
      end
    end
  end
  outlineWalls(g)
  -- touffe d'herbe folle dans la gouttiere, au pied du mur
  for _, p in ipairs({ { g.wx0 + 6, g.ground - 5 }, { g.wx1 - 8, g.ground - 5 } }) do
    dput(p[1], p[2], LEAFC); dput(p[1] + 2, p[2], LEAFC); dput(p[1] + 1, p[2] + 1, LEAFC_DK); dput(p[1] + 1, p[2] - 1, C("82c563"))
  end
  mansard(g, { missing = true, antenna = g.X1 - 60, dormerStone = { C("b8ac98"), C("cfc4b0"), C("e6dccb"), C("f4eee0") } })
  return g
end

-- facades du pourtour ----------------------------------------------------
-- Rangee nord : on voit le rez-de-chaussee des immeubles (le reste est hors
-- carte). Colonnes ouest et est, rangee sud : on voit les toits d'en haut.
local BORDER_STYLES = { "creme", "jaune", "bleu", "saumon", "sauge", "creme", "jaune", "saumon" }
local function northFacades()
  local cuts = { 1, 6, 12, 17, 23, 28, 34, 40, 45, 51, 55, 59 }
  for s = 1, #cuts - 1 do
    local x0, x1 = cuts[s] * T, cuts[s + 1] * T - 1
    local st = STYLES[BORDER_STYLES[1 + (s - 1) % #BORDER_STYLES]]
    local stone = (BORDER_STYLES[1 + (s - 1) % #BORDER_STYLES] == "creme")
    local ground = 28
    for y = 0, ground do
      for x = x0, x1 do
        local col = st[3]
        if y >= 8 then
          local r = (y - 8) % 5
          if r == 4 then col = st[2] elseif r == 0 then col = st[4] end
        end
        dput(x, y, col)
      end
      dput(x0, y, st[4]); dput(x1, y, st[2]); dput(x1 - 1, y, st[2])
    end
    -- bas des fenetres de l'etage (coupe par le bord) et balcon filant
    local n = math.max(2, (x1 - x0 + 1) // 30)
    for k = 0, n - 1 do
      local cx = math.floor(x0 + (x1 - x0 + 1) * (k + 0.5) / n)
      rect(cx - 6, 0, cx + 5, 3, BOUT)
      rect(cx - 5, 0, cx + 4, 2, GLASS)
      rect(cx - 5, 0, cx + 4, 0, GLASS_DK)
      dput(cx - 1, 1, FRAME); dput(cx - 1, 2, FRAME)
    end
    for x = x0 + 2, x1 - 2 do
      dput(x, 0, IRON); if (x - x0) % 2 == 0 then dput(x, 1, IRON); dput(x, 2, IRON) end; dput(x, 3, IRON)
    end
    rect(x0, 4, x1, 5, st[4]); for x = x0, x1 do dput(x, 6, st[1]); dput(x, 7, st[2]) end
    -- rez-de-chaussee : fenetres cintrees ou a grilles (aucune porte)
    for k = 0, n - 1 do
      local cx = math.floor(x0 + (x1 - x0 + 1) * (k + 0.5) / n)
      if stone then window(cx, 14, 12, 10, st, { arch = true, frame = st[4], frameSh = st[2] })
      else window(cx, 11, 10, 13, st, { surround = { STYLES.creme[4], STYLES.creme[2], C("fbf8ee") }, rail = true }) end
    end
    rect(x0, ground - 3, x1, ground, st[2])
    for x = x0, x1 do dput(x, ground - 4, st[4]); dput(x, ground + 1, BOUT) end
    for y = 0, ground + 1 do dput(x0 - 1, y, BOUT) end
    if s % 3 == 1 then lantern(x0 + 22, 11) end
  end
  for y = 0, 29 do dput(59 * T, y, BOUT) end
  for x = T, 59 * T do shadow[30 * W + x] = true; shadow[31 * W + x] = true; shadow[32 * W + x] = true end
end
-- toit vu d'en haut, pour une bande d'une case (colonne ou rangee)
local function roofStrip(x0, y0, x1, y1, vertical, seed)
  for y = y0, y1 do
    for x = x0, x1 do
      local a, b = vertical and y or x, vertical and x or y     -- a : le long du toit, b : en travers
      local b0 = vertical and x0 or y0
      local rel = b - b0
      local row = rel // 4
      local col
      local u = (a + (row % 2) * 3) % 6
      col = (hash((a + (row % 2) * 3) // 6, row, seed) < 0.18) and SLATE[3] or SLATE[2]
      if rel % 4 == 3 then col = SLATE[1] elseif rel % 4 == 0 and u > 0 and u < 5 then col = SLATE[3] elseif u == 0 then col = SLATE[1] end
      dput(x, y, col)
    end
  end
end
local function sideRoofs()
  -- colonnes ouest et est : faitage au milieu, pan eclaire a gauche
  for _, side in ipairs({ 0, TW - 1 }) do
    local x0, x1 = side * T, side * T + T - 1
    roofStrip(x0, 0, x1, H - 1, true, 750 + side)
    for y = 0, H - 1 do
      dput(x0 + 15, y, SLATE[4]); dput(x0 + 16, y, SLATE[1])
      for x = x0, x0 + 14 do if (x - x0) < 2 then dput(x, y, SLATE[4]) end end
      if side == 0 then dput(x1, y, ZINC[4]); dput(x1 - 1, y, ZINC[3]); dput(x1 + 1, y, SLATE_OUT)
      else dput(x0, y, ZINC[3]); dput(x0 + 1, y, ZINC[4]); dput(x0 - 1, y, SLATE_OUT) end
    end
    -- murs coupe-feu et souches, tous les 5 a 7 cases
    for ty = 2, TH - 3, 6 do
      if side == TW - 1 and ty >= 27 then break end   -- Belval : halle industrielle (blastFurnace)
      local y = ty * T + math.floor(hash(ty, side, 751) * 20)
      rect(x0 + 2, y, x1 - 2, y + 3, STYLES.creme[3])
      for x = x0 + 2, x1 - 2 do dput(x, y, STYLES.creme[4]); dput(x, y + 3, STYLES.creme[1]); dput(x, y + 4, SLATE_OUT) end
      rect(x0 + 9, y - 10, x0 + 22, y + 2, BOUT)
      for yy = y - 9, y + 1 do for x = x0 + 10, x0 + 21 do
        local r = (yy - y + 9) // 4
        dput(x, yy, ((yy - y + 9) % 4 == 3 or (x + (r % 2) * 3) % 6 == 0) and BRICK[1] or ((x == x0 + 10) and BRICK[4] or BRICK[3]))
      end end
      for px_ = x0 + 11, x0 + 19, 4 do
        rect(px_ - 1, y - 15, px_ + 3, y - 10, BOUT); rect(px_, y - 14, px_ + 2, y - 11, POT); dput(px_ + 2, y - 14, POT_DK); dput(px_ + 2, y - 13, POT_DK); dput(px_ + 2, y - 12, POT_DK)
      end
      -- ombre de la souche sur le toit
      for yy = y + 3, y + 8 do for x = x0 + 23, x0 + 27 do if decorCv:get(x, yy) then dput(x, yy, SLATE[1]) end end end
    end
    -- fenetres de toit
    for ty = 4, TH - 4, 7 do
      if side == TW - 1 and ty >= 27 then break end
      local y = ty * T + 6
      local wx = (side == 0) and (x0 + 4) or (x0 + 18)
      rect(wx - 1, y - 1, wx + 9, y + 8, BOUT)
      rect(wx, y, wx + 8, y + 7, GLASS)
      rect(wx, y, wx + 8, y + 1, GLASS_LT)
      dput(wx + 1, y + 2, GLINT); dput(wx + 2, y + 2, GLINT)
    end
  end
  -- ombre portee de la colonne ouest sur le trottoir
  for y = T, H - T - 1 do for x = T, T + 5 do shadow[y * W + x] = true end end
end
-- rangee sud : toits vus d'en haut, verriere de la Gare centrale, sheds de Belval
local function southRoofs()
  local y0, y1 = (TH - 1) * T, H - 1
  roofStrip(T, y0, W - T - 1, y1, false, 760)
  for x = T, W - T - 1 do dput(x, y0, ZINC[4]); dput(x, y0 + 1, ZINC[3]); dput(x, y0 - 1, SLATE_OUT) end
  for x = T, W - T - 1 do dput(x, y0 + 16, SLATE[4]) end
  -- souches
  for tx = 3, TW - 4, 5 do
    if not (tx >= 3 and tx <= 19) and not (tx >= 42) then
      local x = tx * T + math.floor(hash(tx, 1, 761) * 16)
      rect(x - 1, y0 - 6, x + 13, y0 + 8, BOUT)
      for yy = y0 - 5, y0 + 7 do for xx = x, x + 12 do
        local r = (yy - y0 + 5) // 4
        dput(xx, yy, ((yy - y0 + 5) % 4 == 3 or (xx + (r % 2) * 3) % 6 == 0) and BRICK[1] or ((xx == x) and BRICK[4] or BRICK[3]))
      end end
      for px_ = x + 1, x + 9, 4 do
        rect(px_ - 1, y0 - 11, px_ + 3, y0 - 6, BOUT); rect(px_, y0 - 10, px_ + 2, y0 - 7, POT); dput(px_ + 2, y0 - 10, POT_DK); dput(px_ + 2, y0 - 9, POT_DK); dput(px_ + 2, y0 - 8, POT_DK)
      end
    end
  end
  -- verriere de la gare : vitrage bleu clair sur une charpente bleu-gris
  local GX0, GX1 = 3 * T + 8, 20 * T - 9
  local STRUCT, STRUCT_LT, STRUCT_DK = C("4a5a78"), C("6a7a98"), C("34405a")
  local VG, VG_LT, VG_DK = C("a8d8e8"), C("d2eef6"), C("86b8cc")
  rect(GX0 - 1, y0 - 2, GX1 + 1, y1, BOUT)
  for y = y0 - 1, y1 do
    for x = GX0, GX1 do
      local u, v = (x - GX0) % 16, (y - y0 + 1) % 8
      local col = (v < 3) and VG_LT or VG
      if (x - GX0 + y) % 23 == 0 or (x - GX0 + y + 1) % 23 == 0 then col = VG_LT end
      if v == 7 then col = VG_DK end
      if u == 0 or u == 1 then col = (u == 0) and STRUCT_LT or STRUCT end
      if y == y0 - 1 or y == y0 then col = STRUCT_LT end
      dput(x, y, col)
    end
  end
  -- enseigne GARE CENTRALE et horloge au bord de la verriere
  local text = "GARE CENTRALE"
  local tw = textWidth(text, 1)
  local cx = (GX0 + GX1) // 2
  local sx0, sx1 = cx - tw // 2 - 4, cx - tw // 2 + tw + 3
  local sy0 = y0 - 10
  rect(sx0 - 1, sy0 - 1, sx1 + 1, sy0 + 9, BOUT)
  rect(sx0, sy0, sx1, sy0 + 8, STRUCT)
  for x = sx0, sx1 do dput(x, sy0 + 8, STRUCT_DK) end
  writeText(dput, cx - tw // 2, sy0 + 2, text, 1, FRAME)
  local ccx, ccy = sx1 + 14, y0 - 4
  for y = ccy - 7, ccy + 7 do
    for x = ccx - 7, ccx + 7 do
      local d = (x + 0.5 - ccx) ^ 2 + (y + 0.5 - ccy) ^ 2
      if d <= 5 * 5 then dput(x, y, (d > 4 * 4) and FRAME_SH or FRAME)
      elseif d <= 6.2 * 6.2 then dput(x, y, BOUT) end
    end
  end
  for k = 0, 3 do dput(ccx, ccy - k, BOUT) end
  for k = 0, 2 do dput(ccx + k, ccy, BOUT) end
  -- Belval : sheds en dents de scie, tole rouillee et vitrages
  local BX0 = 42 * T
  for x = BX0, W - T - 1 do
    for y = y0 - 1, y1 do
      local u = (x - BX0) % 24
      local col
      if u < 5 then
        -- face vitree du shed (tournee vers le nord : on la voit par la tranche)
        col = (u == 0) and BOUT or (((y - y0) % 5 == 0) and C("3f5f72") or C("54798c"))
        if u == 1 then col = C("8fb8c8") end
      else
        -- pan de tole ondulee : clair pres du faitage, sombre vers le bas du pan
        local ramp = (u < 9) and 4 or ((u < 17) and 3 or 2)
        local R = { C("5e2a18"), C("7a3a20"), C("9a4a2a"), C("b8643a") }
        col = R[ramp]
        if (y - y0) % 3 == 0 then col = R[math.max(1, ramp - 1)] end
        if hash(x // 3, y // 4, 770) < 0.06 then col = R[1] end
      end
      dput(x, y, col)
    end
    dput(x, y0 - 2, BOUT)
  end
  local bt = "BELVAL"
  local btw = textWidth(bt, 1)
  local bcx = 50 * T
  rect(bcx - btw // 2 - 5, y0 - 12, bcx - btw // 2 + btw + 4, y0 - 2, BOUT)
  rect(bcx - btw // 2 - 4, y0 - 11, bcx - btw // 2 + btw + 3, y0 - 3, C("8e4a2a"))
  for x = bcx - btw // 2 - 4, bcx - btw // 2 + btw + 3 do dput(x, y0 - 3, C("6a3319")) end
  writeText(dput, bcx - btw // 2, y0 - 9, bt, 1, C("f2e6b0"))
  for x = T, W - T - 1 do shadow[(y0 - 1) * W + x] = shadow[(y0 - 1) * W + x] end
end
-- Belval : un haut fourneau conserve dans la colonne est (ne deborde pas de ses cases)
local function blastFurnace()
  local x0, x1 = (TW - 1) * T + 2, W - 3
  local base, topY = 42 * T + 26, 32 * T + 10
  local RUST = { C("5e2a18"), C("7a3a20"), C("9a4a2a"), C("b8643a") }
  local cx = (x0 + x1) // 2
  -- halle de tole ondulee rouillee sous le fourneau (cases 29 a 42 de la colonne est)
  local hx0, hx1 = (TW - 1) * T, W - 1
  local STEELG = { C("4a4e56"), C("5d626b"), C("737882"), C("8e939c") }
  for y = 29 * T, 43 * T - 1 do
    for x = hx0, hx1 do
      local col = ((y % 3) == 0) and STEELG[2] or STEELG[3]
      if (y % 3) == 1 then col = STEELG[4] end
      if x - hx0 < 2 then col = SLATE_OUT end
      if hx1 - x < 3 then col = STEELG[1] end
      if hash(x // 4, y // 3, 781) < 0.05 then col = STEELG[2] end
      dput(x, y, col)
    end
  end
  for x = hx0, hx1 do dput(x, 29 * T, BOUT); dput(x, 29 * T + 1, IRON_LT) end
  -- corps cylindrique, cone et gueulard
  for y = topY, base do
    local t = (y - topY) / (base - topY)
    local hw
    if t < 0.12 then hw = 5 elseif t < 0.30 then hw = 5 + (t - 0.12) / 0.18 * 7 else hw = 12 end
    hw = math.floor(hw)
    for x = cx - hw, cx + hw do
      local rel = (x - (cx - hw)) / (2 * hw)
      local col = (rel < 0.25) and RUST[4] or ((rel < 0.65) and RUST[3] or RUST[2])
      if (y - topY) % 18 == 0 then col = RUST[1] end
      if hash(x // 2, y // 3, 780) < 0.06 then col = RUST[1] end
      dput(x, y, col)
    end
    dput(cx - hw - 1, y, BOUT); dput(cx + hw + 1, y, BOUT)
  end
  for x = cx - 6, cx + 6 do dput(x, topY - 1, BOUT) end
  -- passerelles et escalier
  for _, yy in ipairs({ base - 70, base - 150, base - 230 }) do
    if yy > topY + 20 then
      for x = x0, x1 do dput(x, yy, IRON); dput(x, yy + 1, IRON_LT); if (x - x0) % 3 == 0 then dput(x, yy - 1, IRON); dput(x, yy - 2, IRON) end end
      for x = x0, x1 do dput(x, yy - 3, IRON) end
    end
  end
  -- chevalement du gueulard : petite charpente d'acier au sommet
  for y = topY - 18, topY - 1 do
    dput(cx - 6, y, IRON); dput(cx + 6, y, IRON)
    if (y - topY) % 6 == 0 then for x = cx - 6, cx + 6 do dput(x, y, IRON) end end
    local k = (y - (topY - 18)) % 6
    dput(cx - 6 + k * 2, y, IRON_LT)
  end
  for x = cx - 8, cx + 8 do dput(x, topY - 19, IRON) end
  -- socle de beton
  rect(x0, base - 10, x1, base + 3, P.con)
  for x = x0, x1 do dput(x, base - 10, P.conLt); dput(x, base + 3, P.conJ); dput(x, base + 4, BOUT) end
end

-- arbres (chene des squares, comme en Normandie) -------------------------
local LEAF = { C("2c6532"), C("3d8a3b"), C("59ab47"), C("8fd26b") }
local LEAF_LINE, LEAF_OUT = C("2a5a2f"), C("1b3d24")
local BARK = { C("3a2417"), C("5e3b22"), C("8a5a34"), C("a8743f") }
local function oak(tx, ty, scale)
  local bx, by = tx * T + 16, ty * T + 29
  local s = scale or 1.4
  shadowEllipse(bx + 9, by - 1, 19 * s, 6)
  for y = by - 22, by do
    local w = (y > by - 3) and 6 or (y > by - 5) and 5 or 4
    for x = bx - w, bx + w - 1 do
      local rel = (x - (bx - w)) / (2 * w - 1)
      local col = (rel < 0.3) and BARK[4] or (rel < 0.7) and BARK[3] or BARK[2]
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
  blobs(bx + jitter, by - 22 - 16 * s, list, LEAF, LEAF_LINE, LEAF_OUT, 60 + tx + ty)
end
-- jeune arbre de Belval, dans une grille d'acier ronde
local BIRCH = { C("6a6a64"), C("b8b8b0"), C("e6e4dc"), C("f8f6f0") }
local function youngTree(tx, ty)
  local bx, by = tx * T + 16, ty * T + 29
  -- grille ronde au sol
  for y = by - 7, by + 3 do
    for x = bx - 11, bx + 10 do
      local d = ((x + 0.5 - bx) / 11) ^ 2 + ((y + 0.5 - by + 2) / 5.5) ^ 2
      if d <= 1 then
        local col = (d > 0.75) and P.rustDk or (((x + y) % 2 == 0) and P.rust or P.rustLt)
        if d < 0.2 then col = P.soilDk end
        sput(x, y, col)
      end
    end
  end
  shadowEllipse(bx + 10, by, 22, 6)
  for y = by - 30, by do
    for x = bx - 3, bx + 2 do
      local col = (x == bx - 3) and BIRCH[4] or ((x == bx + 2) and BIRCH[2] or BIRCH[3])
      if (y * 7 + x) % 9 == 0 then col = BIRCH[1] end
      dput(x, y, col)
    end
    dput(bx - 4, y, BOUT); dput(bx + 3, y, BOUT)
  end
  blobs(bx, by - 52, { { -11, -8, 13 }, { 11, -9, 13 }, { 0, -19, 13 }, { -14, 6, 12 }, { 14, 6, 12 }, { 0, 3, 16 } },
    { C("3a7a36"), C("5a9e42"), C("86c25a"), C("b8e07a") }, C("356e32"), LEAF_OUT, 790)
end

-- blocs de beton de Belval (cases Rocher) ---------------------------------
local CONC = { C("66645e"), C("85827a"), C("a19d94"), C("bcb8ae") }
local function concreteBlock(tx, ty, k)
  local x0, x1 = tx * T + 1, tx * T + 30
  local top0, top1, y1 = ty * T + 1, ty * T + 14, ty * T + 29
  shadowRect(x1 + 1, top1, x1 + 6, y1 + 3)
  shadowRect(x0 + 4, y1 + 1, x1 + 6, y1 + 4)
  rect(x0 - 1, top0 - 1, x1 + 1, y1 + 1, BOUT)
  rect(x0, top0, x1, top1, CONC[4])
  for x = x0, x1 do dput(x, top1, CONC[3]) end
  rect(x0, top1 + 1, x1, y1, CONC[3])
  for y = top1 + 1, y1 do dput(x1, y, CONC[2]); dput(x1 - 1, y, CONC[2]); dput(x0, y, CONC[4]) end
  -- trous de banche et coulure de rouille
  for _, p in ipairs({ { x0 + 6, top1 + 6 }, { x1 - 7, top1 + 6 }, { x0 + 6, y1 - 5 }, { x1 - 7, y1 - 5 } }) do dput(p[1], p[2], CONC[1]) end
  for x = x0 + 1, x1 - 1 do dput(x, top1 + 10, CONC[2]) end
  local rx = x0 + 9 + (k % 2) * 6
  for y = top1 + 1, top1 + 7 + k * 2 do dput(rx, y, P.rust); if y < top1 + 5 then dput(rx + 1, y, P.rustLt) end end
  -- lisse d'acier Corten posee dessus, mousse au pied
  rect(x0 + 3, top0 + 4, x1 - 3, top0 + 7, P.rust)
  for x = x0 + 3, x1 - 3 do dput(x, top0 + 4, P.rustLt); dput(x, top0 + 8, P.rustDk) end
  for x = x0 + 1, x1 - 1 do if hash(x, ty, 795) < 0.3 then dput(x, y1, (hash(x, 1, 796) < 0.5) and LEAFC or LEAFC_DK) end end
end

-- parterres fleuris a ras du sol (cases Fleur : praticables) --------------
local PETALS = { { C("e8453a"), C("b52e27") }, { C("f6d34a"), C("d9a92c") }, { C("fbf7f0"), C("d8d2e6") },
                 { C("f28cb1"), C("d9689a") }, { C("c9a0ea"), C("9f78c8") } }
local function flowerBed(tx, ty)
  local x0, y0, x1, y1 = tx * T + 5, ty * T + 6, tx * T + 26, ty * T + 27
  for y = y0, y1 do
    for x = x0, x1 do
      local e = math.min(x - x0, y - y0, x1 - x, y1 - y)
      local col
      if e < 2 then
        col = ((x - x0 < 2) or (y - y0 < 2)) and P.curb or P.curbSh
        if e == 0 and (x == x0 or y == y0) then col = P.curbSh end
      else
        col = (hash(x, y, 800) < 0.2) and P.soilLt or P.soil
        if e == 2 and (y - y0 == 2 or x - x0 == 2) then col = P.soilDk end
      end
      dput(x, y, col)
    end
  end
  for x = x0, x1 + 1 do dput(x, y1 + 1, P.gutter) end
  for y = y0, y1 + 1 do dput(x1 + 1, y, P.gutter) end
  local p = 1 + math.floor(hash(tx, ty, 801) * #PETALS)
  for k = 1, 9 do
    local fx = x0 + 4 + math.floor(hash(tx * 7 + k, ty, 802) * 13)
    local fy = y0 + 4 + math.floor(hash(tx, ty * 7 + k, 803) * 13)
    local q = (hash(tx + k, ty, 804) < 0.25) and (1 + math.floor(hash(tx, ty + k, 805) * #PETALS)) or p
    local c = PETALS[q]
    dput(fx - 1, fy + 2, LEAFC_DK); dput(fx + 1, fy + 2, LEAFC); dput(fx, fy + 2, LEAFC)
    dput(fx - 1, fy - 1, c[1]); dput(fx, fy - 1, c[1]); dput(fx + 1, fy - 1, c[2])
    dput(fx - 1, fy, c[1]); dput(fx + 1, fy, c[2])
    dput(fx - 1, fy + 1, c[2]); dput(fx, fy + 1, c[2]); dput(fx + 1, fy + 1, c[2])
    dput(fx, fy, (q == 1) and C("2a1c24") or C("f6d34a"))
  end
end

-- ------------------------------------------------------------ assemblage
local STYLE_OF = { "creme", "jaune", "bleu", "creme", "saumon", "sauge", "creme", "jaune", "bleu", "saumon" }
local FLAG_OF = { [1] = 2, [4] = 3, [9] = 2 }
for k, b in ipairs(DECOR) do b.style = STYLE_OF[k]; b.flag = FLAG_OF[k]; b.id = "decor" .. k end

-- pourtour d'abord (tout au fond)
sideRoofs()
southRoofs()
northFacades()
blastFurnace()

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
for k, b in ipairs(DECOR) do addBuilding(b, function(bb) return decorBuilding(bb, k) end) end
addBuilding(BUILDINGS[1], clausen)
addBuilding(BUILDINGS[2], miteux)
for k, s in ipairs(SQUARES) do add((s[2] + 1) * T + 29, function() AV.obj("chene" .. k, (s[2] + 2) * T, function() oak(s[1] + 1, s[2] + 1) end) end) end
add(36 * T + 29, function() AV.obj("jeune arbre", 37 * T, function() youngTree(54, 36) end) end)
add(35 * T + 29, function() concreteBlock(48, 35, 0) end)
add(39 * T + 29, function() concreteBlock(49, 39, 1) end)
for ty = 0, TH - 1 do
  for tx = 0, TW - 1 do
    if get(tx, ty) == Flower then add(ty * T, function() flowerBed(tx, ty) end) end
  end
end
table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end

-- ombres portees (tables de teintes calculees, palette fermee)
local solCv = px.canvas(W, H)
solCv.p = sol
local SHADE = {}
for _, c in pairs(sol) do if not SHADE[c] then SHADE[c] = darker(c) end end
px.applyShadow(solCv, shadow, SHADE)

-- controle 2 : un objet sur chaque case solide, batiments dans leurs cases,
-- portes sur leur case, rien de peint sur la case du bus (le moteur y pose prop_bus)
do
  local errs = {}
  for ty = 0, TH - 1 do
    for tx = 0, TW - 1 do
      local t = tiles[ty * TW + tx]
      if t == Tree or t == Rock or isBld(t) then
        local pts = { { 16, 20 } }
        if t ~= Tree and t ~= Rock then pts = { { 8, 8 }, { 24, 8 }, { 8, 24 }, { 24, 24 }, { 16, 16 } } end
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
  for _, b in ipairs(BUILDINGS) do
    local g = boxes[b.id].g
    local v = decorCv:get(g.dcx, g.ground - 6)
    local st = (b.id == "clausen") and STYLES.gres or STYLES.rose
    if not v or v == st[3] or v == st[2] then errs[#errs + 1] = b.id .. " : porte absente de sa case" end
    if g.dcx // T ~= b.doorCol or (g.ground - 6) // T ~= b.y1 then errs[#errs + 1] = b.id .. " : porte hors de sa case" end
  end
  for y = 38 * T, 39 * T - 1 do
    for x = 11 * T, 12 * T - 1 do
      if decorCv:get(x, y) then errs[#errs + 1] = string.format("case du bus (11,38) encombree en (%d,%d)", x, y); break end
    end
    if #errs > 0 then break end
  end
  if #errs > 0 then error("carte non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
  print("[ok] obstacles, batiments et portes alignes sur la grille, case du bus libre")
end

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_luxembourg", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})
-- avant-plan : portes et case du bus (prop_bus 32x56, bas sur le bas de la case) jamais couvertes
for _, b in ipairs(BUILDINGS) do local yb, cx = (b.y1 + 1) * T, boxes[b.id].g.dcx; AV.exclude("porte " .. b.id, cx - 28, yb - 48, cx + 28, yb - 1) end
AV.exclude("bus", 11 * T, 39 * T - 56, 12 * T - 1, 39 * T - 1)
AV.export(out, "map_luxembourg_avant", { map = "luxembourg", fond = out .. "/map_luxembourg.png" })
local prev = app.params.preview or out
px.zoom(prev .. "/map_luxembourg_clausen_x3.png", flat, 3, 640, 110, 400, 360)
px.zoom(prev .. "/map_luxembourg_miteux_x3.png", flat, 3, 1370, 620, 300, 280)
px.zoom(prev .. "/map_luxembourg_gare_x3.png", flat, 3, 60, 1080, 620, 328)
px.zoom(prev .. "/map_luxembourg_belval_x3.png", flat, 3, 1400, 980, 520, 428)
px.zoom(prev .. "/map_luxembourg_nordouest_x3.png", flat, 3, 0, 0, 420, 360)
px.zoom(prev .. "/map_luxembourg_centre_x3.png", flat, 3, 620, 560, 520, 420)
px.zoom(prev .. "/map_luxembourg_est_x3.png", flat, 3, 1500, 120, 420, 420)
px.zoom(prev .. "/map_luxembourg_rue_ouest_x3.png", flat, 3, 0, 620, 320, 220)
px.zoom(prev .. "/map_luxembourg_x1.png", flat, 1, 0, 0, W, H)

local counts, ncol = {}, 0
for y = 0, H - 1 do for x = 0, W - 1 do local v = flat:getPixel(x, y); if not counts[v] then counts[v] = true; ncol = ncol + 1 end end end
print(string.format("[ok] map_luxembourg : %dx%d, %d couleurs, 2 calques (sol, decor)", W, H, ncol))
end)
