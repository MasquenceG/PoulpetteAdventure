-- @livrable
-- Normandie (PoulpetteAdventure) en vrai pixel art.
--
--   .\assets-src\build.ps1 -Filtre normandie
--   (ou : .\ase.ps1 lua assets-src\cartes\normandie\normandie.lua --out assets-src\cartes\normandie\build)
--
-- 1920x1408 : 60x44 cases de 32, 1 pixel = 1 unite monde. Creation originale
-- (aucune fiche modele) : facade nord sur la Mer des Bulles (meme mer, memes
-- teintes que les iles), plage normande (sable pale, galets, laisse de mer),
-- bocage (haies epaisses sur les trois autres bords, chenes plantes dans les
-- haies), prairie grasse, chemins de terre entre le ponton et les batiments,
-- verger de pommiers, pature a Vaches avec son entree. Batiments normands :
-- colombages et ardoise (Premier appartement, Boucherie de Yoann), brique et
-- pierre (ESIGELEC), chaumiere (Rotomagus), enseignes en lettres de pixels.
-- Styles de l'eau, des arbres, des rochers, du ponton et du Bato repris de
-- guilis.lua / dodo.lua pour la coherence du monde.
--
-- La grille est recalculee exactement comme Normandie.ts / GameMap.ts
-- (lecture seule du jeu), puis comparee case par case a grille_normandie.json,
-- exportee du jeu par :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts normandie" > assets-src\cartes\normandie\grille_normandie.json
-- (a refaire si Normandie.ts change). Au moindre ecart, le build echoue. Un
-- second controle verifie au pixel que l'eau profonde peinte suit ses cases,
-- que chaque case solide (haie, arbre, rocher, batiment) porte son objet, et
-- qu'aucun batiment ne deborde de ses cases (sauf toit et cheminee vers le
-- haut, vue 3/4).
--
-- Sortie : build\map_normandie.aseprite (calques sol / decor),
-- build\map_normandie.png (livre dans public/assets/), agrandissements de
-- controle dans assets-src\.apercu\. Avant-plan 2.5D : build\map_normandie_avant.png
-- + .json (cartes/avant.lua : toits, facades et cimes au-dessus de yb - 32),
-- copies a la main dans public/assets/.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local TW, TH, T = 60, 44, 32
local W, H = TW * T, TH * T
local SEA_ROWS = 8

-- ------------------------------------------------------------------ grille
local Water, Sand, Grass, Flower, House, Pontoon, Rock, Boat, Shallow, Reef, Tree, Hedge =
  0, 1, 2, 3, 4, 5, 6, 14, 15, 16, 18, 19
local DoorClosed, DoorApartment, DoorEsigelec = 20, 21, 22
local tiles = {}
local function get(x, y)
  if x < 0 or y < 0 or x >= TW or y >= TH then return Water end
  return tiles[y * TW + x]
end
local function set(x, y, t)
  if x < 0 or y < 0 or x >= TW or y >= TH then return end
  tiles[y * TW + x] = t
end
for i = 0, TW * TH - 1 do tiles[i] = Water end
for y = SEA_ROWS + 1, TH - 1 do for x = 0, TW - 1 do set(x, y, Grass) end end
for x = 0, TW - 1 do set(x, SEA_ROWS, Sand) end
for y = SEA_ROWS - 3, SEA_ROWS - 1 do set(30, y, Pontoon) end
set(30, SEA_ROWS - 4, Boat)
for y = SEA_ROWS, TH - 1 do set(0, y, Hedge); set(TW - 1, y, Hedge) end
for x = 0, TW - 1 do set(x, TH - 1, Hedge) end
local BUILDINGS = {
  { id = "appartement", x0 = 27, y0 = 23, x1 = 31, y1 = 26, door = DoorApartment },
  { id = "esigelec", x0 = 25, y0 = 13, x1 = 31, y1 = 16, door = DoorEsigelec },
  { id = "rotomagus", x0 = 46, y0 = 12, x1 = 51, y1 = 15, door = DoorClosed },
  { id = "boucherie", x0 = 6, y0 = 33, x1 = 10, y1 = 36, door = DoorClosed },
}
for _, b in ipairs(BUILDINGS) do
  for y = b.y0, b.y1 do for x = b.x0, b.x1 do set(x, y, House) end end
  b.doorCol = (b.x0 + b.x1) // 2
  set(b.doorCol, b.y1, b.door)
end
for x = 40, 55 do
  if x < 46 or x > 48 then set(x, 32, Hedge) end
  set(x, 41, Hedge)
end
for y = 32, 41 do set(40, y, Hedge); set(55, y, Hedge) end
local ORCHARD = { { 16, 32 }, { 17, 32 }, { 18, 32 }, { 16, 33 }, { 17, 33 }, { 18, 33 }, { 16, 34 }, { 18, 34 } }
for _, p in ipairs(ORCHARD) do set(p[1], p[2], Tree) end
local ROCKS = { { 37, 22 }, { 38, 22 }, { 20, 20 } }
for _, p in ipairs(ROCKS) do set(p[1], p[2], Rock) end
for i = 0, 69 do
  local x = math.floor(((i * 73) % 97) / 97 * TW)
  local y = math.floor(((i * 151) % 89) / 89 * TH)
  if get(x, y) == Grass then set(x, y, Flower) end
end
do -- addShallowShoreline(2)
  local list = {}
  for y = 0, TH - 1 do
    for x = 0, TW - 1 do
      if get(x, y) == Water then
        local near = false
        for dy = -2, 2 do
          for dx = -2, 2 do
            if not near and dx * dx + dy * dy <= 4 then
              local t = get(x + dx, y + dy)
              if t ~= Water and t ~= Reef then near = true end
            end
          end
        end
        if near then list[#list + 1] = { x, y } end
      end
    end
  end
  for _, p in ipairs(list) do set(p[1], p[2], Shallow) end
end

-- controle 1 : grille identique a celle du jeu (grille_normandie.json, ou grille=<json>)
do
  local path = app.params.grille
  if not path then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    path = src:match("^(.*)/[^/]*$") .. "/grille_normandie.json"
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

-- niveau de terrain par case : 0 eau profonde, 1 peu profonde, 2 sable,
-- 3 terre. Hors carte : la case du bord la plus proche.
local function level(x, y)
  x = math.max(0, math.min(TW - 1, x)); y = math.max(0, math.min(TH - 1, y))
  local t = tiles[y * TW + x]
  if t == Water then return 0 elseif t == Shallow or t == Pontoon or t == Boat then return 1 elseif t == Sand then return 2 end
  if t == Hedge and y == SEA_ROWS then return 2 end
  return 3
end
local function deepAt(x, y)
  x = math.max(0, math.min(TW - 1, x)); y = math.max(0, math.min(TH - 1, y))
  return (tiles[y * TW + x] == Water) and 1 or 0
end

-- ------------------------------------------------------------------ outils
local hash, vnoise, C = px.hash, px.vnoise, px.hex
local function sharp(a) return math.max(0, math.min(1, (a - 0.5) * 2.5 + 0.5)) end
local function bilerp(fn, fx, fy, sharpen)
  local x0, y0 = math.floor(fx), math.floor(fy)
  local ax, ay = fx - x0, fy - y0
  if sharpen then ax, ay = sharp(ax), sharp(ay) end
  local a = fn(x0, y0) * (1 - ax) + fn(x0 + 1, y0) * ax
  local b = fn(x0, y0 + 1) * (1 - ax) + fn(x0 + 1, y0 + 1) * ax
  return a * (1 - ay) + b * ay
end

-- ------------------------------------------------------------------ palette
-- Mer : celle des iles (c'est la meme Mer des Bulles). Sable plus pale et
-- plus gris (plage normande), prairie plus grasse et un peu plus froide que
-- l'herbe tropicale des iles.
local P = {
  deep = C("1d3a86"), deepWave = C("2b52a6"), star = C("9ec0ff"), starCore = C("f0f6ff"),
  sh = C("4cb3dd"), shDeep = C("3a98c8"), shWave = C("82d3ee"), foam = C("f2fbff"), foam2 = C("c4ecf8"),
  sand = C("eadbb4"), sandDk = C("d8c69c"), sandLt = C("f6ecd2"), wet = C("cfbb8e"), lip1 = C("a88d62"), lip2 = C("c2a97c"),
  grass = C("5eaa48"), grassMid = C("56a043"), grassPale = C("6cb652"), grassDk = C("4c933d"), grassLt = C("82c563"), rim = C("3f7d33"), grassSh = C("356b2b"),
  path = C("c9a46e"), pathDk = C("ad8756"), pathLt = C("dbbb88"),
}
local SHADE = {
  [P.grass] = C("4b8c3b"), [P.grassMid] = C("458336"), [P.grassPale] = C("54953f"), [P.grassDk] = C("3f7a32"), [P.grassLt] = C("5b9a45"), [P.rim] = C("33692a"), [P.grassSh] = C("2c5a25"),
  [P.sand] = C("cfbe95"), [P.sandDk] = C("bfad85"), [P.sandLt] = C("dacaa2"), [P.wet] = C("b5a179"), [P.lip1] = C("8f7651"), [P.lip2] = C("a88f67"),
  [P.sh] = C("3a97c2"), [P.shDeep] = C("2f82b0"), [P.shWave] = C("5fb7da"), [P.foam] = C("c4e6f2"), [P.foam2] = C("9fd6ea"),
  [P.deep] = C("16306f"), [P.deepWave] = C("1f408a"),
  [P.path] = C("ad8a5a"), [P.pathDk] = C("957349"), [P.pathLt] = C("bb9868"),
}

-- ------------------------------------------------------------------ sol
-- cls : 0 eau profonde, 1 eau peu profonde, 2 sable, 3 terre
local field, cls, deepF = {}, {}, {}
for py = 0, H - 1 do
  for px_ = 0, W - 1 do
    local fx, fy = (px_ + 0.5) / T - 0.5, (py + 0.5) / T - 0.5
    local i = py * W + px_
    local c, v
    if py > (SEA_ROWS + 2) * T then
      v, c = 3, 3
    else
      v = bilerp(level, fx, fy) + (vnoise(px_, py, 17, 301) - 0.5) * 0.22 + (vnoise(px_, py, 6, 302) - 0.5) * 0.06
      c = (v < 0.5) and 0 or (v < 1.5) and 1 or (v < 2.5) and 2 or 3
      -- eau profonde (infranchissable) : champ resserre sur ses cases
      local dv = bilerp(deepAt, fx, fy, true) + (vnoise(px_, py, 9, 306) - 0.5) * 0.22 + (vnoise(px_, py, 23, 308) - 0.5) * 0.30
      deepF[i] = dv
      if dv > 0.5 then c = 0 elseif c == 0 then c = 1 end
    end
    field[i] = v
    cls[i] = c
  end
end
local function clsAt(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return 0 end
  return cls[y * W + x]
end

-- chemins de terre (pur decor : l'herbe reste praticable partout)
local PATHS = {
  -- plage (pied du ponton) -> porte d'ESIGELEC, par l'est du batiment
  { { 976, 292 }, { 992, 330 }, { 1042, 370 }, { 1050, 440 }, { 1046, 520 }, { 1008, 566 }, { 912, 568 } },
  -- porte d'ESIGELEC -> carrefour, a l'ouest du Premier appartement
  { { 912, 568 }, { 890, 612 }, { 848, 660 }, { 838, 760 }, { 842, 860 }, { 866, 902 } },
  -- porte du Premier appartement -> grand chemin
  { { 944, 872 }, { 944, 900 } },
  -- grand chemin, ouest : carrefour -> Boucherie de Yoann
  { { 866, 902 }, { 944, 902 } },
  { { 866, 902 }, { 780, 930 }, { 704, 996 }, { 664, 1076 }, { 628, 1150 }, { 540, 1162 }, { 440, 1192 }, { 350, 1206 }, { 290, 1200 }, { 272, 1190 } },
  -- grand chemin, est : -> entree de la pature a Vaches
  { { 944, 902 }, { 1040, 908 }, { 1160, 896 }, { 1280, 880 }, { 1362, 900 }, { 1440, 950 }, { 1500, 1000 }, { 1520, 1046 } },
  -- embranchement nord-est -> Rotomagus
  { { 1280, 880 }, { 1330, 800 }, { 1400, 700 }, { 1478, 604 }, { 1536, 546 }, { 1552, 520 } },
}
local pathMask = {}
for _, pts in ipairs(PATHS) do
  for k = 1, #pts - 1 do
    local ax, ay, bx, by = pts[k][1], pts[k][2], pts[k + 1][1], pts[k + 1][2]
    local n = math.max(1, math.floor(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)))
    for s = 0, n do
      local t = s / n
      local cx, cy = ax + (bx - ax) * t, ay + (by - ay) * t
      local r = 6 + vnoise(cx, cy, 13, 309) * 2.5
      for yy = math.floor(cy - r), math.ceil(cy + r) do
        for xx = math.floor(cx - r), math.ceil(cx + r) do
          if (xx + 0.5 - cx) ^ 2 + (yy + 0.5 - cy) ^ 2 <= r * r and clsAt(xx, yy) == 3 then pathMask[yy * W + xx] = true end
        end
      end
    end
  end
end

-- parvis paves devant les batiments (sol praticable) : rectangles arrondis
local COURTS = {
  { 832, 546, 992, 592, 10 },    -- cour d'ESIGELEC
  { 1500, 514, 1640, 540, 8 },   -- terrasse du Rotomagus
  { 202, 1186, 342, 1206, 6 },   -- trottoir de la Boucherie
  { 912, 866, 976, 884, 6 },     -- seuil du Premier appartement
}
local cobble = {}
for _, r in ipairs(COURTS) do
  local cx, cy = (r[1] + r[3]) / 2, (r[2] + r[4]) / 2
  local hx, hy, rr = (r[3] - r[1]) / 2, (r[4] - r[2]) / 2, r[5]
  for y = r[2], r[4] do
    for x = r[1], r[3] do
      local qx = math.abs(x + 0.5 - cx) - (hx - rr)
      local qy = math.abs(y + 0.5 - cy) - (hy - rr)
      local sd = math.sqrt(math.max(qx, 0) ^ 2 + math.max(qy, 0) ^ 2) + math.min(math.max(qx, qy), 0) - rr
      if sd < 0 and clsAt(x, y) == 3 then cobble[y * W + x] = true end
    end
  end
end
P.cob, P.cobLt, P.cobSh, P.cobJ, P.cobAlt = C("aaa597"), C("c6c1b2"), C("8d897d"), C("6f6b62"), C("9e998b")
SHADE[P.cob], SHADE[P.cobLt], SHADE[P.cobSh], SHADE[P.cobJ], SHADE[P.cobAlt] = C("8f8a7d"), C("a6a193"), C("777367"), C("5c5951"), C("858174")

local sol = {}
for py = 0, H - 1 do
  for px_ = 0, W - 1 do
    local i = py * W + px_
    local c, v = cls[i], field[i]
    local col
    if c == 0 then
      col = P.deep
      if deepF[i] < 0.62 then col = ((px_ + py) % 2 == 0) and P.deepWave or P.deep end
    elseif c == 1 then
      col = (v < 0.70) and P.shDeep or P.sh
      if v >= 0.70 and v < 0.78 and (px_ + py) % 2 == 0 then col = P.shDeep end
      if v > 1.36 then col = (hash(px_, py, 8) < 0.6) and P.foam or P.shWave
      elseif v > 1.24 and hash(px_, py, 9) < 0.22 then col = P.foam2 end
    elseif c == 2 then
      col = P.sand
      local h = hash(px_, py, 10)
      if h < 0.035 then col = P.sandDk elseif h < 0.06 then col = P.sandLt end
      if v < 1.64 then col = P.wet end
      if clsAt(px_, py - 1) == 3 then col = P.lip1 elseif clsAt(px_, py - 2) == 3 then col = P.lip2 end
    else
      col = P.grass
      local nv = vnoise(px_, py, 80, 311) + (vnoise(px_, py, 23, 314) - 0.5) * 0.25
      if nv > 0.60 then col = P.grassMid elseif vnoise(px_, py, 64, 312) + (vnoise(px_, py, 19, 315) - 0.5) * 0.25 > 0.64 then col = P.grassPale end
      if pathMask[i] then
        col = P.path
        local h = hash(px_, py, 13)
        if h < 0.08 then col = P.pathDk elseif h < 0.14 then col = P.pathLt end
        if not pathMask[(py - 1) * W + px_] or not pathMask[py * W + px_ - 1] then col = P.pathLt end
        if not pathMask[(py + 1) * W + px_] or not pathMask[py * W + px_ + 1] then col = P.pathDk end
      end
      if cobble[i] then
        -- paves en rangs decales, eclaires en haut a gauche ; bordure sombre
        local row = py // 5
        local u, w = (px_ + (row % 2) * 3) % 6, py % 5
        col = (hash((px_ + (row % 2) * 3) // 6, row, 316) < 0.3) and P.cobAlt or P.cob
        if w == 4 or u == 0 then col = P.cobJ
        elseif w == 0 or u == 1 then col = P.cobLt
        elseif u == 5 or w == 3 then col = P.cobSh end
        if not cobble[i - 1] or not cobble[i + 1] or not cobble[i - W] or not cobble[i + W] then col = P.cobJ end
      end
      if py < (SEA_ROWS + 2) * T and (clsAt(px_ + 1, py) < 3 or clsAt(px_ - 1, py) < 3 or clsAt(px_, py + 1) < 3 or clsAt(px_, py - 1) < 3) then col = P.rim end
    end
    sol[i] = col
  end
end

local function put(x, y, col, onlyCls)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  local i = y * W + x
  if onlyCls and cls[i] ~= onlyCls then return end
  if onlyCls == 3 and (pathMask[i] or cobble[i] or sol[i] == P.rim) then return end
  sol[i] = col
end
-- vaguelettes
for cy = 0, (SEA_ROWS * T) // 9 do
  for cx = 0, W // 22 do
    if hash(cx, cy, 320) < 0.40 then
      local x0 = cx * 22 + math.floor(hash(cx, cy, 321) * 16)
      local y0 = cy * 9 + math.floor(hash(cx, cy, 322) * 7)
      local len = 3 + math.floor(hash(cx, cy, 323) * 4)
      local c0 = clsAt(x0, y0)
      local ok = true
      for k = -1, len do if clsAt(x0 + k, y0) ~= c0 or clsAt(x0 + k, y0 + 3) ~= c0 or clsAt(x0 + k, y0 - 4) ~= c0 then ok = false end end
      if ok and (c0 == 0 or c0 == 1) then
        local wc = (c0 == 0) and P.deepWave or P.shWave
        for k = 0, len - 1 do put(x0 + k, y0, wc, c0) end
        if c0 == 1 then put(x0 + 1, y0 - 1, wc, c0); put(x0 + len - 2, y0 - 1, wc, c0) end
      end
    end
  end
end
-- etoiles dans l'eau profonde
for cy = 0, (SEA_ROWS * T) // 40 do
  for cx = 0, W // 40 do
    if hash(cx, cy, 330) < 0.30 then
      local x0 = cx * 40 + 4 + math.floor(hash(cx, cy, 331) * 32)
      local y0 = cy * 40 + 4 + math.floor(hash(cx, cy, 332) * 32)
      if clsAt(x0, y0) == 0 and clsAt(x0 - 3, y0) == 0 and clsAt(x0 + 3, y0) == 0 and clsAt(x0, y0 - 3) == 0 and clsAt(x0, y0 + 3) == 0 then
        put(x0, y0, P.starCore, 0)
        if hash(cx, cy, 333) < 0.5 then
          put(x0 - 1, y0, P.star, 0); put(x0 + 1, y0, P.star, 0); put(x0, y0 - 1, P.star, 0); put(x0, y0 + 1, P.star, 0)
          if hash(cx, cy, 334) < 0.4 then put(x0 - 2, y0, P.star, 0); put(x0 + 2, y0, P.star, 0); put(x0, y0 - 2, P.star, 0); put(x0, y0 + 2, P.star, 0) end
        end
      end
    end
  end
end
-- touffes en "v" dans l'herbe
for cy = 0, H // 7 do
  for cx = 0, W // 7 do
    if hash(cx, cy, 340) < 0.40 then
      local x0 = cx * 7 + math.floor(hash(cx, cy, 341) * 5)
      local y0 = cy * 7 + math.floor(hash(cx, cy, 342) * 5)
      if clsAt(x0, y0) == 3 and clsAt(x0 + 2, y0 + 1) == 3 then
        local c1 = (hash(cx, cy, 343) < 0.35) and P.grassLt or P.grassDk
        put(x0, y0, c1, 3); put(x0 + 2, y0, c1, 3); put(x0 + 1, y0 + 1, c1, 3)
        if hash(cx, cy, 344) < 0.3 then put(x0 + 1, y0 - 1, c1, 3) end
      end
    end
  end
end
-- mottes d'herbe haute
for k = 1, 260 do
  local x = math.floor(hash(k, 5, 345) * W)
  local y = math.floor(hash(k, 6, 346) * H)
  if clsAt(x - 4, y) == 3 and clsAt(x + 4, y + 2) == 3 and clsAt(x, y - 6) == 3 and not pathMask[y * W + x] then
    for b = -3, 3 do
      local hgt = 3 - math.abs(b) // 2 + math.floor(hash(k, b, 347) * 2)
      for yy = 0, hgt do
        local col = (yy == hgt) and P.grassLt or ((yy == 0) and P.grassSh or P.grassDk)
        put(x + b, y - yy, col, 3)
      end
    end
  end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
-- avant-plan 2.5D (cartes/avant.lua) : batiments, chenes et pommiers sous AV.obj
local AV = dofile(debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/[^/]*$") .. "/../avant.lua").new(px, decorCv)
local shadow = {}
local track   -- boite englobante du batiment en cours (controle 2)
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
local LIGHT = px.light(-0.5, -0.75, 0.75)
local function blobs(ox, oy, list, ramp, lineCol, outCol, texSeed)
  px.blobs(decorCv, ox, oy, list, { ramp = ramp, line = lineCol, outline = outCol, tex = texSeed, light = LIGHT })
end
local function ripple(cx, cy, rx, ry)
  for y = math.floor(cy - ry - 2), math.ceil(cy + ry + 2) do
    for x = math.floor(cx - rx - 2), math.ceil(cx + rx + 2) do
      local d = ((x + 0.5 - cx) / rx) ^ 2 + ((y + 0.5 - cy) / ry) ^ 2
      local c = clsAt(x, y)
      if c == 1 and d <= 1.0 and d > 0.62 and y >= cy - 1 then
        put(x, y, (hash(x, y, 360) < 0.7) and P.foam or P.foam2, 1)
      elseif c == 1 and d <= 1.35 and d > 1.0 and y >= cy and hash(x, y, 361) < 0.35 then
        put(x, y, P.shWave, 1)
      end
    end
  end
end

-- plage normande : galets, coquillages, laisse de mer ---------------------
local SHELL = { C("f8e3d0"), C("e7b9a0"), C("c98f78") }
local PEBBLE = { C("7f8193"), C("a3a6b5"), C("cdd0d9"), C("908a82") }
local WRACK = { C("4d5a2e"), C("6b7a3a"), C("3a4424") }
for k = 1, 240 do
  local x = math.floor(hash(k, 1, 370) * W)
  local y = SEA_ROWS * T + math.floor(hash(k, 2, 371) * T)
  if clsAt(x, y) == 2 and clsAt(x + 5, y + 3) == 2 and clsAt(x - 2, y - 1) == 2 then
    local h = hash(k, 3, 372)
    if h < 0.18 then
      dput(x + 1, y, SHELL[1]); dput(x + 2, y, SHELL[1]); dput(x + 3, y, SHELL[2])
      dput(x, y + 1, SHELL[1]); dput(x + 1, y + 1, SHELL[3]); dput(x + 2, y + 1, SHELL[1]); dput(x + 3, y + 1, SHELL[3]); dput(x + 4, y + 1, SHELL[2])
      dput(x + 1, y + 2, SHELL[2]); dput(x + 2, y + 2, SHELL[3]); dput(x + 3, y + 2, SHELL[2])
    elseif h < 0.75 then
      -- galet ovale, eclaire en haut a gauche
      local big = hash(k, 4, 373) < 0.4
      local base = (hash(k, 5, 374) < 0.3) and PEBBLE[4] or PEBBLE[2]
      dput(x, y, PEBBLE[3]); dput(x + 1, y, base); dput(x, y + 1, base); dput(x + 1, y + 1, PEBBLE[1])
      if big then dput(x + 2, y, base); dput(x + 2, y + 1, PEBBLE[1]); dput(x + 1, y - 1, PEBBLE[3]) end
    end
  end
end
-- laisse de mer : brins d'algues sombres le long du sable mouille
for k = 1, 150 do
  local x = math.floor(hash(k, 7, 375) * W)
  for y = SEA_ROWS * T - 12, SEA_ROWS * T + 20 do
    local i = y * W + x
    if cls[i] == 2 and field[i] >= 1.64 and field[i] < 1.80 then
      local len = 3 + math.floor(hash(k, 8, 376) * 4)
      for j = 0, len - 1 do
        local yy = y + ((j % 3 == 1) and -1 or 0)
        if clsAt(x + j, yy) == 2 then dput(x + j, yy, WRACK[1 + (j + k) % 3]) end
      end
      break
    end
  end
end

-- haies de bocage ---------------------------------------------------------
-- Une case de haie = un massif de boules serrees qui remplit sa case et
-- deborde de quelques pixels vers le haut (volume, vue 3/4). Chaque groupe
-- de haies est pose en un seul px.blobs, boules triees par leur base : les
-- boules de devant recouvrent celles de derriere, sans couture entre cases.
local HEDGE = { C("1d4629"), C("2d6534"), C("47893d"), C("72b057") }
local HEDGE_LINE, HEDGE_OUT = C("22502c"), C("12301d")
local BLOSSOM, BLOSSOM2 = C("f6f1dc"), C("e9c9d3")
local function hedgeGroup(cells, seed, dxOut)
  local list = {}
  for _, c in ipairs(cells) do
    local tx, ty = c[1], c[2]
    local ox, oy = tx * T, ty * T
    local sx = dxOut and dxOut(tx, ty) or 0
    for k, b in ipairs({ { 8, 5, 11 }, { 23, 3, 11 }, { 16, 10, 12 }, { 7, 19, 11 }, { 24, 18, 11 } }) do
      local jx = math.floor(hash(tx * 5 + k, ty, seed) * 5) - 2
      local jy = math.floor(hash(tx, ty * 5 + k, seed + 1) * 3) - 1
      local r = b[3] + math.floor(hash(tx + k, ty + k, seed + 2) * 5) - 2
      list[#list + 1] = { ox + b[1] + jx + sx, oy + b[2] + jy, r }
    end
    -- bosses en plus sur le dessus : la ligne de la haie ne se repete pas
    local extra = math.floor(hash(tx, ty, seed + 7) * 3)
    for k = 1, extra do
      local ex = 4 + math.floor(hash(tx * 3 + k, ty, seed + 8) * 24)
      local ey = -1 + math.floor(hash(tx, ty * 3 + k, seed + 9) * 6)
      list[#list + 1] = { ox + ex + sx, oy + ey, 7 + math.floor(hash(tx + k, ty * 2, seed + 10) * 4) }
    end
    shadowEllipse(ox + 20 + sx, oy + 29, 17, 4)
  end
  table.sort(list, function(a, b) if a[2] + a[3] ~= b[2] + b[3] then return a[2] + a[3] < b[2] + b[3] end return a[1] < b[1] end)
  blobs(0, 0, list, HEDGE, HEDGE_LINE, HEDGE_OUT, seed)
  -- feuillage : petites feuilles claires sur le cote eclaire, creux sombres
  -- sur le cote ombre (motifs clairsemes, pas de trame)
  for _, c in ipairs(cells) do
    for k = 1, 9 do
      local fx = c[1] * T + math.floor(hash(c[1] * 9 + k, c[2], seed + 11) * 32)
      local fy = c[2] * T - 6 + math.floor(hash(c[1], c[2] * 9 + k, seed + 12) * 34)
      local v = decorCv:get(fx, fy)
      if v == HEDGE[3] and decorCv:get(fx + 1, fy) == HEDGE[3] and decorCv:get(fx, fy - 1) == HEDGE[3] then
        dput(fx, fy, HEDGE[4]); dput(fx + 1, fy - 1, HEDGE[4])
      elseif v == HEDGE[2] and decorCv:get(fx + 1, fy) == HEDGE[2] and decorCv:get(fx, fy + 1) == HEDGE[2] then
        dput(fx, fy, HEDGE[1]); dput(fx + 1, fy, HEDGE[1])
      end
    end
  end
  -- fleurs d'aubepine clairsemees sur le haut eclaire
  for _, c in ipairs(cells) do
    for k = 1, 2 do
      if hash(c[1], c[2] * 3 + k, seed + 3) < 0.55 then
        local fx = c[1] * T + 4 + math.floor(hash(c[1] * 3 + k, c[2], seed + 4) * 24)
        local fy = c[2] * T - 4 + math.floor(hash(c[1], c[2] * 7 + k, seed + 5) * 16)
        local v = decorCv:get(fx, fy)
        if (v == HEDGE[3] or v == HEDGE[4]) and decorCv:get(fx + 1, fy) == v then
          local col = (hash(c[1], c[2] + k, seed + 6) < 0.8) and BLOSSOM or BLOSSOM2
          dput(fx, fy, col); dput(fx + 1, fy, col); dput(fx, fy + 1, HEDGE[2])
        end
      end
    end
  end
end
local border, inner = {}, {}
for ty = SEA_ROWS, TH - 1 do
  for tx = 0, TW - 1 do
    if get(tx, ty) == Hedge then
      if tx == 0 or tx == TW - 1 or ty == TH - 1 then border[#border + 1] = { tx, ty } else inner[#inner + 1] = { tx, ty } end
    end
  end
end

-- chene de bocage (meme dessin que les arbres des iles) --------------------
local LEAF = { C("2c6532"), C("3d8a3b"), C("59ab47"), C("8fd26b") }
local LEAF_LINE, LEAF_OUT = C("2a5a2f"), C("1b3d24")
local BARK = { C("3a2417"), C("5e3b22"), C("8a5a34"), C("a8743f") }
local function oak(tx, ty, sx)
  local bx, by = tx * T + 16 + (sx or 0), ty * T + 29
  shadowEllipse(bx + 9, by - 1, 27, 8)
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
  local s = 1.4
  local list = {}
  for _, b in ipairs({
    { -4, -18, 8 }, { 7, -16, 8 }, { -12, -7, 9 }, { 12, -7, 9 }, { 0, -8, 14 },
    { -12, 4, 12 }, { 12, 4, 12 }, { 0, 8, 13 },
  }) do list[#list + 1] = { b[1] * s, b[2] * s, b[3] * s } end
  blobs(bx + jitter, by - 44, list, LEAF, LEAF_LINE, LEAF_OUT, 60 + tx + ty)
end

-- pommier du verger : plus petit, feuillage plus clair, pommes rouges -----
local APPLE_LEAF = { C("2f6a2e"), C("4a913b"), C("6fb34c"), C("a2d46e") }
local APPLE_LINE, APPLE_OUT = C("2e5f2d"), C("1b3d24")
local APPLE, APPLE_LT, APPLE_DK = C("d63a2c"), C("f2806a"), C("9c2620")
local function appleTree(tx, ty)
  local bx, by = tx * T + 16, ty * T + 28
  shadowEllipse(bx + 8, by, 20, 6)
  for y = by - 16, by do
    local w = (y > by - 2) and 4 or 3
    for x = bx - w, bx + w - 1 do
      local rel = (x - (bx - w)) / (2 * w - 1)
      dput(x, y, (rel < 0.34) and BARK[4] or (rel < 0.7) and BARK[3] or BARK[2])
    end
    dput(bx - w - 1, y, BARK[1]); dput(bx + w, y, BARK[1])
  end
  for x = bx - 4, bx + 3 do dput(x, by + 1, BARK[1]) end
  local j = math.floor(hash(tx, ty, 380) * 3) - 1
  blobs(bx + j, by - 30, { { -9, -7, 10 }, { 8, -8, 10 }, { 0, -13, 10 }, { -12, 3, 9 }, { 12, 3, 9 }, { 0, 3, 12 } },
    APPLE_LEAF, APPLE_LINE, APPLE_OUT, 380 + tx * 3 + ty)
  -- pommes : 2x2, reflet en haut a gauche
  local n = 0
  for k = 1, 30 do
    if n >= 6 then break end
    local ax = bx + j - 16 + math.floor(hash(tx * 7 + k, ty, 381) * 31)
    local ay = by - 46 + math.floor(hash(tx, ty * 7 + k, 382) * 26)
    local v = decorCv:get(ax, ay)
    if (v == APPLE_LEAF[2] or v == APPLE_LEAF[3]) and decorCv:get(ax + 1, ay + 1) and decorCv:get(ax + 1, ay + 1) ~= APPLE_OUT then
      dput(ax, ay, APPLE_LT); dput(ax + 1, ay, APPLE); dput(ax, ay + 1, APPLE); dput(ax + 1, ay + 1, APPLE_DK)
      n = n + 1
    end
  end
end

-- rochers gris (comme aux iles) --------------------------------------------
local STONE = { C("5c5d6e"), C("7f8193"), C("a3a6b5"), C("cdd0d9") }
local STONE_LINE, STONE_OUT = C("555666"), C("2e2f3b")
local function rock(tx, ty, big)
  local bx, by = tx * T + 16, ty * T + 24
  local s = big and 1.45 or 1.2
  shadowEllipse(bx + 5, by + 5, 14 * s, 4.5)
  blobs(bx, by, { { 3 * s, -2 * s, 7 * s }, { -5 * s, 0, 8 * s }, { 4 * s, 3 * s, 8 * s } }, STONE, STONE_LINE, STONE_OUT, 70 + tx)
  local mx, my = bx - math.floor(4 * s), by - math.floor(7 * s)
  dput(mx, my, P.grass); dput(mx + 1, my, P.grassLt); dput(mx + 1, my - 1, P.grassLt); dput(mx + 2, my, P.grassDk)
end

-- poteaux de l'entree de la pature ---------------------------------------
local function gatePost(x, y)
  local WOOD, WOOD_DK, WOOD_LT, OUT = C("8a5a34"), C("5e3b22"), C("a8743f"), C("2e1a10")
  shadowEllipse(x + 5, y + 1, 6, 2)
  rect(x - 1, y - 27, x + 5, y + 1, OUT)
  rect(x, y - 26, x + 4, y, WOOD)
  for yy = y - 26, y do dput(x, yy, WOOD_LT); dput(x + 4, yy, WOOD_DK) end
  rect(x, y - 26, x + 4, y - 25, WOOD_LT)
  dput(x + 2, y - 18, WOOD_DK); dput(x + 2, y - 8, WOOD_DK)
end

-- ------------------------------------------------------------ batiments
local BOUT = C("2b1d18")
local PLASTER, PLASTER_SH, PLASTER_LT = C("efe4c8"), C("d9caa6"), C("faf3e2")
local TIMBER, TIMBER_DK, TIMBER_LT = C("5c3a22"), C("3e2616"), C("7a4e2e")
local SLATE = { C("333b4b"), C("485366"), C("616e84"), C("8490a6") }
local SLATE_OUT = C("1c212c")
local THATCH = { C("6e5024"), C("967034"), C("bd964a"), C("dcc070") }
local THATCH_OUT = C("3e2c14")
local BRICK = { C("6e2e24"), C("8e3e2e"), C("a8503a"), C("c26a50") }
local QUOIN, QUOIN_SH = C("e6dcc2"), C("c4b797")
local STONEC, STONE_DK = C("9a9aa8"), C("6c6c7c")
local GLASS, GLASS_LT, GLINT = C("6fb6e0"), C("a9dcf4"), C("e8f8ff")
local FRAME, FRAME_SH = C("f4f1e8"), C("c3bcad")
local FLOWERS = { C("f28cb1"), C("fbf7f0"), C("f6d34a"), C("d63a2c") }

-- geometrie commune : cases -> pixels, sol (bas du mur) sur l'avant-derniere
-- ligne des cases, murs de 70 px (deux niveaux), toit qui deborde de 20 px
-- au-dessus des cases (vue 3/4).
local function geom(b)
  local g = {}
  g.X0, g.X1 = b.x0 * T, (b.x1 + 1) * T - 1
  g.Y0, g.Y1 = b.y0 * T, (b.y1 + 1) * T - 1
  g.wx0, g.wx1 = g.X0 + 3, g.X1 - 3
  g.ground = g.Y1 - 2
  g.top = g.ground - 70
  g.storey = g.ground - 35
  g.dcx = b.doorCol * T + 16
  return g
end
local function buildingShadow(g)
  local s0 = g.top - 6
  for y = s0, g.ground + 4 do
    for x = g.X1 + 3, g.X1 + 3 + math.min(9, (y - s0) // 2 + 1) do shadow[y * W + x] = true end
  end
  for y = g.ground + 2, g.ground + 6 do for x = g.X0 + 6, g.X1 + 10 do shadow[y * W + x] = true end end
end
local function plinth(g)
  rect(g.wx0 - 1, g.ground - 6, g.wx1 + 1, g.ground, STONEC)
  for y = g.ground - 6, g.ground do
    for x = g.wx0 - 1, g.wx1 + 1 do
      local row = (y - (g.ground - 6)) // 4
      if (y - (g.ground - 6)) % 4 == 3 or (x + row * 5) % 10 == 0 then dput(x, y, STONE_DK) end
    end
  end
  rect(g.wx0 - 1, g.ground - 7, g.wx1 + 1, g.ground - 7, C("b9b9c6"))
end
local function outlineWalls(g)
  for y = g.top, g.ground + 1 do dput(g.wx0 - 2, y, BOUT); dput(g.wx1 + 2, y, BOUT) end
  for x = g.wx0 - 2, g.wx1 + 2 do dput(x, g.ground + 1, BOUT) end
end
-- poutre horizontale et poteau de colombage
local function beam(x0, x1, y0, y1)
  rect(x0, y0, x1, y1, TIMBER)
  for x = x0, x1 do dput(x, y0, TIMBER_LT); dput(x, y1, TIMBER_DK) end
end
local function post(x, y0, y1)
  rect(x, y0, x + 2, y1, TIMBER)
  for y = y0, y1 do dput(x, y, TIMBER_LT); dput(x + 2, y, TIMBER_DK) end
end
local function brace(x0, y0, x1, y1)
  -- diagonale de 3 px d'epaisseur (echarpe), du bas (x0,y0) au haut (x1,y1)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
  for s = 0, n do
    local x = math.floor(x0 + (x1 - x0) * s / n + 0.5)
    local y = math.floor(y0 + (y1 - y0) * s / n + 0.5)
    dput(x, y, TIMBER_LT); dput(x + 1, y, TIMBER); dput(x + 2, y, TIMBER_DK)
  end
end
-- un niveau de colombage : poteaux aux angles et de part et d'autre de
-- chaque ouverture ({x0, x1}), poteaux intermediaires dans les grands
-- panneaux, croix de Saint-Andre ou echarpes dans certains.
local function timberFloor(g, y0, y1, openings, seed)
  table.sort(openings, function(a, b) return a[1] < b[1] end)
  local cuts = { { g.wx0 - 3, g.wx0 - 1 } }
  for _, o in ipairs(openings) do cuts[#cuts + 1] = { o[1] - 3, o[2] + 3 } end
  cuts[#cuts + 1] = { g.wx1 + 1, g.wx1 + 3 }
  post(g.wx0, y0, y1); post(g.wx1 - 2, y0, y1)
  for _, o in ipairs(openings) do post(o[1] - 3, y0, y1); post(o[2] + 1, y0, y1) end
  for k = 1, #cuts - 1 do
    local a, b = cuts[k][2] + 1, cuts[k + 1][1] - 1   -- panneau libre [a, b]
    if k == 1 then a = g.wx0 + 3 end
    if k == #cuts - 1 then b = g.wx1 - 3 end
    local w = b - a + 1
    if w >= 12 then
      local n = math.max(1, math.floor(w / 14 + 0.5))
      local step = w / n
      for m = 1, n - 1 do post(math.floor(a + m * step) - 1, y0, y1) end
      for m = 0, n - 1 do
        local pa, pb = math.floor(a + m * step) + ((m > 0) and 2 or 0), math.floor(a + (m + 1) * step) - ((m < n - 1) and 2 or 1)
        local h = hash(pa, y0, seed)
        if pb - pa >= 6 then
          if h < 0.35 then brace(pa, y1 - 1, pb - 2, y0 + 1); brace(pb - 2, y1 - 1, pa, y0 + 1)
          elseif h < 0.7 then brace(pa, y1 - 1, pb - 2, y0 + 1) end
        end
      end
    end
  end
end
local function plaster(g, y0, y1)
  rect(g.wx0, y0, g.wx1, y1, PLASTER)
  for y = y0, y1 do dput(g.wx0, y, PLASTER_LT); dput(g.wx1, y, PLASTER_SH); dput(g.wx1 - 1, y, PLASTER_SH) end
end
local function brickWall(g, y0, y1)
  for y = y0, y1 do
    for x = g.wx0, g.wx1 do
      local row = (y - y0) // 4
      local yy = (y - y0) % 4
      local xx = (x + (row % 2) * 5) % 10
      local col = (hash((x + (row % 2) * 5) // 10, row, 390) < 0.25) and BRICK[2] or BRICK[3]
      if yy == 3 or xx == 0 then col = BRICK[1]
      elseif yy == 0 and xx > 1 then col = (col == BRICK[3]) and BRICK[4] or BRICK[3] end
      dput(x, y, col)
    end
  end
  -- chaines d'angle en pierre (blocs alternes)
  for _, side in ipairs({ -1, 1 }) do
    for y = y0, y1 do
      local blk = (y - y0) // 6
      local w = (blk % 2 == 0) and 9 or 6
      for k = 0, w - 1 do
        local x = (side < 0) and (g.wx0 + k) or (g.wx1 - k)
        local col = QUOIN
        if (y - y0) % 6 == 5 or (side > 0 and k == 0) then col = QUOIN_SH end
        if side < 0 and k == w - 1 then col = QUOIN_SH end
        dput(x, y, col)
      end
    end
  end
end
-- fenetre : cadre blanc, carreaux, volets et jardiniere en option
local function window(cx, y0, w, h, o)
  o = o or {}
  local x0, x1 = cx - w // 2, cx - w // 2 + w - 1
  if o.shutters then
    local sc, sd = o.shutters[1], o.shutters[2]
    for _, sx in ipairs({ x0 - 6, x1 + 2 }) do
      rect(sx - 1, y0 - 1, sx + 5, y0 + h, BOUT)
      rect(sx, y0, sx + 4, y0 + h - 1, sc)
      for y = y0, y0 + h - 1 do dput(sx + 4, y, sd) end
      for y = y0 + 2, y0 + h - 3, 4 do for x = sx + 1, sx + 3 do dput(x, y, sd) end end
    end
  end
  rect(x0 - 1, y0 - 1, x1 + 1, y0 + h, BOUT)
  rect(x0, y0, x1, y0 + h - 1, FRAME)
  rect(x0 + 1, y0 + 1, x1 - 1, y0 + h - 2, GLASS)
  rect(x0 + 1, y0 + 1, x1 - 1, y0 + 2, GLASS_LT)
  dput(x0 + 2, y0 + 3, GLINT); dput(x0 + 3, y0 + 3, GLINT); dput(x0 + 2, y0 + 4, GLINT)
  local mx = cx - ((w % 2 == 0) and 1 or 0)
  for y = y0 + 1, y0 + h - 2 do dput(mx, y, FRAME) end
  for x = x0 + 1, x1 - 1 do dput(x, y0 + h // 2, FRAME) end
  for y = y0 + 1, y0 + h - 2 do dput(x1, y, FRAME_SH) end
  if o.box then
    rect(x0 - 2, y0 + h + 1, x1 + 2, y0 + h + 3, TIMBER)
    for x = x0 - 2, x1 + 2 do dput(x, y0 + h + 3, TIMBER_DK); dput(x, y0 + h + 4, BOUT) end
    dput(x0 - 3, y0 + h + 1, BOUT); dput(x0 - 3, y0 + h + 2, BOUT); dput(x0 - 3, y0 + h + 3, BOUT)
    dput(x1 + 3, y0 + h + 1, BOUT); dput(x1 + 3, y0 + h + 2, BOUT); dput(x1 + 3, y0 + h + 3, BOUT)
    for k = 0, (w + 2) // 2 do
      local fx = x0 - 1 + k * 2
      dput(fx, y0 + h, C("5aa03f")); dput(fx + 1, y0 + h, C("3f7a2d"))
      if k % 2 == 0 then dput(fx, y0 + h - 1, FLOWERS[(k // 2 + (o.seed or 0)) % #FLOWERS + 1]) end
    end
  elseif o.sill then
    rect(x0 - 2, y0 + h + 1, x1 + 2, y0 + h + 1, QUOIN)
    rect(x0 - 2, y0 + h + 2, x1 + 2, y0 + h + 2, QUOIN_SH)
  end
end
local function door(cx, ground, w, h, col, colDk, colLt, double)
  local x0, x1 = cx - w // 2, cx - w // 2 + w - 1
  rect(x0 - 1, ground - h - 1, x1 + 1, ground, BOUT)
  rect(x0, ground - h, x1, ground, col)
  for x = x0, x1 do if (x - x0) % 5 == 4 then for y = ground - h + 2, ground do dput(x, y, colDk) end end end
  rect(x0, ground - h, x1, ground - h + 1, colLt)
  if double then
    for y = ground - h + 2, ground do dput(cx - 1, y, BOUT) end
    dput(cx - 3, ground - h // 2, C("f6d34a")); dput(cx + 1, ground - h // 2, C("f6d34a"))
  else
    dput(x1 - 3, ground - h // 2, C("f6d34a")); dput(x1 - 3, ground - h // 2 + 1, C("c9a02c"))
  end
  -- marche de pierre devant la porte
  rect(x0 - 3, ground + 1, x1 + 3, ground + 3, STONEC)
  rect(x0 - 3, ground + 3, x1 + 3, ground + 3, STONE_DK)
  for x = x0 - 4, x1 + 4 do dput(x, ground + 4, BOUT) end
  for y = ground + 1, ground + 3 do dput(x0 - 4, y, BOUT); dput(x1 + 4, y, BOUT) end
end

-- lettres de pixels (3x5) pour les enseignes
local GLYPH = {
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, B = { "##.", "#.#", "##.", "#.#", "##." },
  C = { ".##", "#..", "#..", "#..", ".##" }, E = { "###", "#..", "##.", "#..", "###" },
  G = { ".##", "#..", "#.#", "#.#", ".##" }, H = { "#.#", "#.#", "###", "#.#", "#.#" },
  I = { "###", ".#.", ".#.", ".#.", "###" }, L = { "#..", "#..", "#..", "#..", "###" },
  M = { "#.#", "###", "###", "#.#", "#.#" }, O = { ".#.", "#.#", "#.#", "#.#", ".#." },
  R = { "##.", "#.#", "##.", "#.#", "#.#" }, S = { ".##", "#..", ".#.", "..#", "##." },
  T = { "###", ".#.", ".#.", ".#.", ".#." }, U = { "#.#", "#.#", "#.#", "#.#", "###" },
  ["1"] = { ".#.", "##.", ".#.", ".#.", "###" },
}
local function sign(cx, y0, text, bg, bgDk, fg)
  local tw = #text * 4 - 1
  local x0 = cx - (tw + 6) // 2
  local x1 = x0 + tw + 5
  rect(x0 - 1, y0 - 1, x1 + 1, y0 + 9, BOUT)
  rect(x0, y0, x1, y0 + 8, bg)
  for x = x0, x1 do dput(x, y0 + 8, bgDk) end
  for y = y0, y0 + 8 do dput(x1, y, bgDk) end
  for k = 1, #text do
    local gph = GLYPH[text:sub(k, k)]
    local gx = x0 + 3 + (k - 1) * 4
    for j = 1, 5 do
      for i = 1, 3 do if gph[j]:sub(i, i) == "#" then dput(gx + i - 1, y0 + 1 + j, fg) end end
    end
  end
end
-- toits : pan avant en trapeze (croupe), du faitage (ry0) a l'egout (ry1)
local function roofSlate(g, ry0, ry1, inset)
  for y = ry0, ry1 do
    local t = (y - ry0) / (ry1 - ry0)
    local ins = math.floor((1 - t) * inset)
    local rx0, rx1 = g.X0 - 3 + ins, g.X1 + 3 - ins
    local row = (y - ry0) // 5
    for x = rx0, rx1 do
      local yy = (y - ry0) % 5
      local xx = (x + (row % 2) * 4) % 8
      local col = (hash((x + (row % 2) * 4) // 8, row, 391) < 0.18) and SLATE[3] or SLATE[2]
      if yy == 4 then col = SLATE[1]
      elseif yy == 0 and xx > 0 and xx < 7 then col = SLATE[3]
      elseif xx == 0 and yy > 0 then col = SLATE[1] end
      if x - rx0 < 2 then col = SLATE[4] elseif rx1 - x < 3 then col = SLATE[1] end
      dput(x, y, col)
    end
    dput(rx0 - 1, y, SLATE_OUT); dput(rx1 + 1, y, SLATE_OUT)
  end
  for x = g.X0 - 3 + inset, g.X1 + 3 - inset do dput(x, ry0 - 1, SLATE_OUT) end
  rect(g.X0 - 3 + inset, ry0, g.X1 + 3 - inset, ry0 + 2, SLATE[4])   -- faitage
  for x = g.X0 - 4, g.X1 + 4 do dput(x, ry1 + 1, SLATE_OUT); dput(x, ry1 + 2, SLATE[1]) end
end
local function roofThatch(g, ry0, ry1, inset)
  for y = ry0, ry1 do
    local t = (y - ry0) / (ry1 - ry0)
    local ins = math.floor((1 - t) * inset)
    local rx0, rx1 = g.X0 - 5 + ins, g.X1 + 5 - ins
    for x = rx0, rx1 do
      -- rangs de bottes de paille : chaque botte (6 px) a son haut eclaire
      -- et son bas festonne dans l'ombre ; quelques brins sombres
      local row = (y - ry0) // 9
      local yy = (y - ry0) % 9
      local u = (x + row * 3) % 6
      local bi = (x + row * 3) // 6
      local edge = 7 - math.floor(hash(bi, row, 392) * 2) + ((u == 0 or u == 5) and -1 or 0)
      local col = THATCH[3]
      if yy >= edge then col = (yy == 8) and THATCH[1] or THATCH[2]
      elseif yy <= 1 and u >= 1 and u <= 4 then col = THATCH[4]
      elseif hash(x, row * 9 + yy // 3, 393) < 0.10 then col = THATCH[2] end
      if rx1 - x < 5 then col = (col == THATCH[4]) and THATCH[3] or ((col == THATCH[3]) and THATCH[2] or THATCH[1]) end
      if x - rx0 < 2 then col = THATCH[4] end
      -- egout epais et arrondi
      if ry1 - y < 5 then col = (ry1 - y < 2) and THATCH[1] or ((ry1 - y < 4) and THATCH[2] or THATCH[4]) end
      dput(x, y, col)
    end
    dput(rx0 - 1, y, THATCH_OUT); dput(rx1 + 1, y, THATCH_OUT)
  end
  for x = g.X0 - 6, g.X1 + 6 do dput(x, ry1 + 1, THATCH_OUT) end
  -- faitage de terre arrondi, plante d'iris (chaumiere normande)
  local fx0, fx1 = g.X0 - 5 + inset, g.X1 + 5 - inset
  local EARTH = { C("4a3a22"), C("6b5634"), C("8a7448"), C("a38d5c") }
  for y = ry0 - 6, ry0 + 2 do
    local k = y - (ry0 - 6)
    local col = (k <= 1) and EARTH[4] or ((k <= 4) and EARTH[3] or ((k <= 6) and EARTH[2] or EARTH[1]))
    for x = fx0, fx1 do dput(x, y, (hash(x, y, 397) < 0.12) and EARTH[2] or col) end
    dput(fx0 - 1, y, THATCH_OUT); dput(fx1 + 1, y, THATCH_OUT)
  end
  for x = fx0, fx1 do dput(x, ry0 - 7, THATCH_OUT) end
  local IR_DK, IR, IR_LT, IRIS, IRIS_LT = C("2f6a34"), C("4f9a3f"), C("7cc052"), C("7a5fd0"), C("b4a2f0")
  for x = fx0 + 4, fx1 - 4, 7 do
    local b = ry0 - 7
    local hgt = 4 + math.floor(hash(x, 1, 395) * 2)
    for k = 1, hgt do dput(x, b - k + 1, IR) end
    for k = 1, hgt - 2 do dput(x - 1, b - k + 1, IR_DK) end
    for k = 1, hgt - 1 do dput(x + 1, b - k + 1, IR_LT) end
    dput(x - 2, b, IR_DK); dput(x + 2, b, IR)
    if hash(x, 2, 396) < 0.6 then
      dput(x, b - hgt, IRIS); dput(x + 1, b - hgt, IRIS); dput(x, b - hgt - 1, IRIS_LT); dput(x - 1, b - hgt, C("5a44a8"))
    end
  end
end
local function dormer(cx, y0, roofCol)
  -- lucarne : fenetre blanche sous un petit toit a deux pans
  local lx = cx - 11
  rect(lx, y0 + 12, lx + 22, y0 + 32, BOUT)
  rect(lx + 1, y0 + 13, lx + 21, y0 + 32, PLASTER)
  for y = y0 + 13, y0 + 32 do dput(lx + 21, y, PLASTER_SH); dput(lx + 1, y, PLASTER_LT) end
  window(cx, y0 + 17, 11, 12)
  for x = lx - 1, lx + 23 do dput(x, y0 + 33, roofCol[1]) end
  for y = y0, y0 + 14 do
    local half = (y - y0) + 1
    for x = cx - half, cx + half do
      local col = (x < cx) and roofCol[3] or roofCol[2]
      if y == y0 + 14 or (y - y0) % 5 == 4 then col = roofCol[1] end
      dput(x, y, col)
    end
    dput(cx - half - 1, y, SLATE_OUT); dput(cx + half + 1, y, SLATE_OUT)
  end
  dput(cx, y0 - 1, SLATE_OUT)
  for x = cx - 16, cx + 16 do dput(x, y0 + 15, SLATE_OUT) end
end
local function chimney(cx, yTop, yBot)
  local x0, x1 = cx - 6, cx + 5
  rect(x0 - 1, yTop - 1, x1 + 1, yBot, BOUT)
  for y = yTop, yBot do
    for x = x0, x1 do
      local row = (y - yTop) // 4
      local col = BRICK[3]
      if (y - yTop) % 4 == 3 or (x + (row % 2) * 3) % 6 == 0 then col = BRICK[1] end
      if x == x0 then col = BRICK[4] elseif x >= x1 - 1 then col = BRICK[2] end
      dput(x, y, col)
    end
  end
  rect(x0 - 2, yTop - 2, x1 + 2, yTop, STONEC)
  for x = x0 - 2, x1 + 2 do dput(x, yTop - 3, BOUT); dput(x, yTop + 1, BOUT) end
  dput(x0 - 3, yTop - 2, BOUT); dput(x0 - 3, yTop - 1, BOUT); dput(x0 - 3, yTop, BOUT)
  dput(x1 + 3, yTop - 2, BOUT); dput(x1 + 3, yTop - 1, BOUT); dput(x1 + 3, yTop, BOUT)
end
local function awning(x0, x1, y0, c1, c2, c1dk, c2dk)
  -- store a rayures, bord festonne
  for y = y0, y0 + 6 do
    for x = x0, x1 do
      local stripe = ((x - x0) // 5) % 2 == 0
      local col = stripe and c1 or c2
      if y >= y0 + 5 then col = stripe and c1dk or c2dk end
      if y == y0 + 6 and (x - x0) % 5 == 2 then col = nil end
      if col then dput(x, y, col) end
    end
    dput(x0 - 1, y, BOUT); dput(x1 + 1, y, BOUT)
  end
  for x = x0 - 1, x1 + 1 do dput(x, y0 - 1, BOUT) end
  for x = x0, x1 do
    if (x - x0) % 5 == 2 then dput(x, y0 + 6, BOUT) else dput(x, y0 + 7, BOUT) end
  end
end
local function lantern(x, y)
  rect(x - 1, y, x + 4, y + 8, BOUT)
  rect(x, y + 1, x + 3, y + 7, C("f6d34a"))
  dput(x, y + 1, C("fff4b8")); dput(x + 1, y + 1, C("fff4b8")); dput(x, y + 2, C("fff4b8"))
  rect(x + 3, y + 4, x + 3, y + 7, C("d9a92c"))
  dput(x + 1, y - 1, BOUT); dput(x + 2, y - 1, BOUT)
end
local function smoke(x, y)
  local SMOKE = { C("b7b9c6"), C("d6d8e1"), C("eceef4"), C("fbfcff") }
  blobs(x, y, { { 0, 0, 4 }, { -3, -9, 5 }, { 1, -20, 6 } }, SMOKE, C("c4c6d2"), C("8f91a1"), nil)
end

-- Premier appartement : maison a colombages, ardoise, volets bleus
local function apartment(b)
  local g = geom(b)
  buildingShadow(g)
  local SH = { C("4a7fb0"), C("35618c") }
  plaster(g, g.top, g.ground - 7)
  local up = { { g.X0 + 32, g.X0 + 80, g.X1 - 31 }, 13, 16 }
  local openUp, openDn = {}, {}
  for _, cx in ipairs(up[1]) do openUp[#openUp + 1] = { cx - 6 - 7, cx + 6 + 7 } end
  for _, cx in ipairs({ g.X0 + 32, g.X1 - 31 }) do openDn[#openDn + 1] = { cx - 6 - 7, cx + 6 + 7 } end
  openDn[#openDn + 1] = { g.dcx - 9, g.dcx + 8 }
  timberFloor(g, g.top + 4, g.storey - 2, openUp, 400)
  timberFloor(g, g.storey + 2, g.ground - 8, openDn, 401)
  beam(g.wx0, g.wx1, g.top, g.top + 3)
  beam(g.wx0, g.wx1, g.storey - 1, g.storey + 1)
  plinth(g)
  outlineWalls(g)
  for k, cx in ipairs(up[1]) do window(cx, g.top + 10, 13, 15, { shutters = SH, box = true, seed = k }) end
  for k, cx in ipairs({ g.X0 + 32, g.X1 - 31 }) do window(cx, g.storey + 6, 13, 14, { shutters = SH, box = true, seed = k + 2 }) end
  door(g.dcx, g.ground, 18, 25, C("4a7fb0"), C("35618c"), C("6d9ccb"))
  -- plaque de numero (bleu emaille, chiffre blanc)
  rect(g.dcx + 13, g.ground - 22, g.dcx + 19, g.ground - 14, BOUT)
  rect(g.dcx + 14, g.ground - 21, g.dcx + 18, g.ground - 15, C("2f5da0"))
  for j, row in ipairs(GLYPH["1"]) do for i = 1, 3 do if row:sub(i, i) == "#" then dput(g.dcx + 14 + i, g.ground - 21 + j, FRAME) end end end
  lantern(g.dcx - 17, g.ground - 26)
  local ry0, ry1 = g.Y0 - 24, g.top + 5
  chimney(g.X1 - 36, g.Y0 - 34, g.Y0 - 10)
  roofSlate(g, ry0, ry1, 16)
  dormer(g.X0 + 44, g.Y0 + 14, SLATE)
  dormer(g.X1 - 43, g.Y0 + 14, SLATE)
  smoke(g.X1 - 36, g.Y0 - 41)
  return g
end

-- ESIGELEC : ecole en brique et pierre, fronton a horloge, enseigne bleue
local function esigelec(b)
  local g = geom(b)
  buildingShadow(g)
  brickWall(g, g.top, g.ground - 7)
  -- bandeau de pierre entre les niveaux, corniche sous le toit
  rect(g.wx0, g.storey - 1, g.wx1, g.storey + 1, QUOIN)
  for x = g.wx0, g.wx1 do dput(x, g.storey + 1, QUOIN_SH) end
  rect(g.wx0, g.top, g.wx1, g.top + 2, QUOIN)
  for x = g.wx0, g.wx1 do dput(x, g.top + 2, QUOIN_SH) end
  plinth(g)
  outlineWalls(g)
  local cols = { g.X0 + 30, g.X0 + 62, g.X1 - 61, g.X1 - 29 }
  for _, cx in ipairs(cols) do window(cx, g.top + 9, 14, 19, { sill = true }) end
  for _, cx in ipairs(cols) do window(cx, g.storey + 5, 14, 19, { sill = true }) end
  -- porte double sous un encadrement de pierre, enseigne au-dessus
  rect(g.dcx - 17, g.storey + 3, g.dcx + 16, g.ground - 7, QUOIN)
  for y = g.storey + 3, g.ground - 7 do dput(g.dcx + 16, y, QUOIN_SH) end
  door(g.dcx, g.ground, 26, 26, C("2f4a78"), C("223760"), C("4a6aa0"), true)
  rect(g.dcx - 14, g.ground - 26, g.dcx + 13, g.ground - 26, BOUT)
  sign(g.dcx, g.storey - 14, "ESIGELEC", C("1f4f9a"), C("163b75"), FRAME)
  -- fronton a horloge au-dessus de l'entree, contre le toit
  local ry0, ry1 = g.Y0 - 24, g.top + 5
  chimney(g.X0 + 26, g.Y0 - 32, g.Y0 - 8)
  chimney(g.X1 - 25, g.Y0 - 32, g.Y0 - 8)
  roofSlate(g, ry0, ry1, 18)
  dormer(g.X0 + 30, g.Y0 + 12, SLATE)
  dormer(g.X1 - 29, g.Y0 + 12, SLATE)
  local apex, baseY = g.Y0 - 6, g.top + 4
  for y = apex, baseY do
    local half = math.floor((y - apex) * 0.9) + 2
    for x = g.dcx - half, g.dcx + half - 1 do
      local row = (y - apex) // 4
      local col = ((y - apex) % 4 == 3 or (x + (row % 2) * 5) % 10 == 0) and BRICK[1] or BRICK[3]
      if x - (g.dcx - half) < 3 or (g.dcx + half - 1) - x < 3 then col = QUOIN end
      if (g.dcx + half - 1) - x < 1 then col = QUOIN_SH end
      dput(x, y, col)
    end
    dput(g.dcx - half - 1, y, BOUT); dput(g.dcx + half, y, BOUT)
  end
  dput(g.dcx - 1, apex - 1, BOUT); dput(g.dcx, apex - 1, BOUT)
  -- horloge
  local ccx, ccy = g.dcx, apex + 22
  for y = ccy - 9, ccy + 9 do
    for x = g.dcx - 10, g.dcx + 10 do
      local d = (x + 0.5 - ccx) ^ 2 + (y + 0.5 - ccy) ^ 2
      if d <= 7.5 * 7.5 then dput(x, y, (d > 6 * 6) and QUOIN_SH or FRAME)
      elseif d <= 8.6 * 8.6 then dput(x, y, BOUT) end
    end
  end
  for k = 0, 4 do dput(ccx, ccy - k, BOUT) end
  for k = 0, 3 do dput(ccx + k, ccy, BOUT) end
  dput(ccx, ccy - 6, C("c9443a")); dput(ccx + 6, ccy, C("c9443a")); dput(ccx, ccy + 6, C("c9443a")); dput(ccx - 6, ccy, C("c9443a"))
  return g
end

-- Rotomagus : chaumiere a colombages, stores verts, lanternes
local function rotomagus(b)
  local g = geom(b)
  buildingShadow(g)
  local SH = { C("4f8a4a"), C("3a6a37") }
  plaster(g, g.top, g.ground - 7)
  -- pas de fenetre a l'etage au-dessus de la porte : l'enseigne y est
  local upCols = { g.X0 + 28, g.X1 - 64, g.X1 - 26 }
  local openUp = {}
  for _, cx in ipairs(upCols) do openUp[#openUp + 1] = { cx - 13, cx + 13 } end
  local winL, winR = g.X0 + 36, g.X1 - 44
  timberFloor(g, g.top + 4, g.storey - 2, openUp, 410)
  timberFloor(g, g.storey + 2, g.ground - 8, { { winL - 13, winL + 12 }, { g.dcx - 9, g.dcx + 8 }, { winR - 13, winR + 12 } }, 411)
  beam(g.wx0, g.wx1, g.top, g.top + 3)
  beam(g.wx0, g.wx1, g.storey - 1, g.storey + 1)
  plinth(g)
  outlineWalls(g)
  for k, cx in ipairs(upCols) do window(cx, g.top + 10, 13, 15, { shutters = SH, box = true, seed = k }) end
  window(winL, g.storey + 9, 26, 15, { box = true, seed = 2 })
  window(winR, g.storey + 9, 26, 15, { box = true, seed = 3 })
  local G1, G2, G1D, G2D = C("4f8a4a"), C("f2ecd8"), C("3a6a37"), C("cfc7ae")
  awning(winL - 16, winL + 15, g.storey + 2, G1, G2, G1D, G2D)
  awning(winR - 16, winR + 15, g.storey + 2, G1, G2, G1D, G2D)
  door(g.dcx, g.ground, 18, 25, C("7a4a2a"), C("5a331b"), C("9a643a"))
  lantern(g.dcx - 17, g.ground - 26)
  lantern(g.dcx + 14, g.ground - 26)
  sign(g.dcx, g.storey - 14, "ROTOMAGUS", C("2f5a34"), C("22452a"), C("f2e6b0"))
  local ry0, ry1 = g.Y0 - 20, g.top + 6
  roofThatch(g, ry0, ry1, 14)
  chimney(g.X1 - 34, g.Y0 - 36, g.Y0 - 6)
  smoke(g.X1 - 34, g.Y0 - 43)
  return g
end

-- Boucherie de Yoann : devanture, store rouge et blanc, colombages et ardoise
local function boucherie(b)
  local g = geom(b)
  buildingShadow(g)
  plaster(g, g.top, g.storey + 1)
  local SH = { C("b0453a"), C("86322b") }
  local upCols = { g.X0 + 34, g.X1 - 33 }
  local openUp = {}
  for _, cx in ipairs(upCols) do openUp[#openUp + 1] = { cx - 13, cx + 13 } end
  timberFloor(g, g.top + 4, g.storey - 2, openUp, 420)
  beam(g.wx0, g.wx1, g.top, g.top + 3)
  -- rez-de-chaussee : devanture en bois peint (rouge sombre)
  local SHOP, SHOP_DK, SHOP_LT = C("8e2f2a"), C("6a211e"), C("b0453a")
  rect(g.wx0, g.storey + 2, g.wx1, g.ground - 7, SHOP)
  for y = g.storey + 2, g.ground - 7 do dput(g.wx0, y, SHOP_LT); dput(g.wx1, y, SHOP_DK); dput(g.wx1 - 1, y, SHOP_DK) end
  beam(g.wx0, g.wx1, g.storey - 1, g.storey + 1)
  plinth(g)
  outlineWalls(g)
  for k, cx in ipairs(upCols) do window(cx, g.top + 10, 13, 15, { shutters = SH, box = true, seed = k }) end
  -- vitrines : jambons et saucissons suspendus
  for _, vx in ipairs({ { g.wx0 + 6, g.dcx - 15 }, { g.dcx + 14, g.wx1 - 6 } }) do
    local x0, x1, y0, y1 = vx[1], vx[2], g.storey + 10, g.ground - 9
    rect(x0 - 1, y0 - 1, x1 + 1, y1 + 1, BOUT)
    rect(x0, y0, x1, y1, GLASS)
    rect(x0, y0, x1, y0 + 1, GLASS_LT)
    dput(x0 + 1, y0 + 2, GLINT); dput(x0 + 2, y0 + 2, GLINT); dput(x0 + 1, y0 + 3, GLINT)
    -- tringle, puis jambons (poire, os blanc en haut) et saucissons alternes
    for x = x0 + 1, x1 - 1 do dput(x, y0 + 2, C("8a8c99")) end
    local k = 0
    for x = x0 + 5, x1 - 4, 8 do
      k = k + 1
      dput(x + 1, y0 + 3, BOUT)
      if k % 2 == 1 then
        local HAM, HAM_LT, HAM_DK = C("c9705e"), C("eaa08c"), C("97483a")
        dput(x + 1, y0 + 4, FRAME)
        local widths = { 2, 3, 4, 5, 5, 4 }
        for j, w in ipairs(widths) do
          local xs = x + 1 - w // 2
          for i = 0, w - 1 do
            local col = HAM
            if i == 0 then col = HAM_LT elseif i == w - 1 then col = HAM_DK end
            dput(xs + i, y0 + 4 + j, col)
          end
        end
      else
        local SAU, SAU_LT = C("8e3228"), C("c0574a")
        for j = 4, 10 do dput(x + 1, y0 + j, SAU); dput(x + 2, y0 + j, SAU) end
        for j = 5, 9 do dput(x + 1, y0 + j, SAU_LT) end
        dput(x + 1, y0 + 11, C("5e1e18")); dput(x + 2, y0 + 11, C("5e1e18"))
      end
    end
    rect(x0, y1 - 2, x1, y1, FRAME)
    for x = x0, x1 do dput(x, y1, FRAME_SH) end
  end
  door(g.dcx, g.ground, 18, 24, C("5a331b"), C("452614"), C("7a4a2a"))
  awning(g.wx0 - 1, g.wx1 + 1, g.storey + 2, C("d63a2c"), C("f4efe4"), C("a52a20"), C("cfc6b4"))
  sign(g.dcx, g.storey - 14, "BOUCHERIE", C("8e2f2a"), C("6a211e"), C("f2e6b0"))
  local ry0, ry1 = g.Y0 - 24, g.top + 5
  chimney(g.X0 + 34, g.Y0 - 34, g.Y0 - 10)
  roofSlate(g, ry0, ry1, 16)
  dormer(g.X1 - 46, g.Y0 + 14, SLATE)
  smoke(g.X0 + 34, g.Y0 - 41)
  return g
end
local BUILDERS = { appartement = apartment, esigelec = esigelec, rotomagus = rotomagus, boucherie = boucherie }

-- ponton (vers le nord) et Le Bato -----------------------------------------
local PX = 30
local function pontoon()
  local px0, px1 = PX * T + 3, (PX + 1) * T - 4
  local y0, y1 = (SEA_ROWS - 3) * T - 4, SEA_ROWS * T + 6
  local PL, PL_LT, PL_DK, PL_OUT = C("a8703f"), C("c48a50"), C("7a4c2a"), C("3b2418")
  for y = y0, y1 + 3 do for x = px1 + 1, px1 + 4 do shadow[y * W + x] = true end end
  for y = y0, y1 do
    local r = (y - y0) % 6
    for x = px0, px1 do
      local col = PL
      if r == 0 then col = PL_LT elseif r == 5 then col = PL_DK end
      if x == px0 + 1 then col = PL_LT elseif x == px1 - 1 then col = PL_DK end
      dput(x, y, col)
    end
    dput(px0 - 1, y, PL_OUT); dput(px1 + 1, y, PL_OUT)
  end
  for x = px0 - 1, px1 + 1 do dput(x, y0 - 1, PL_OUT); dput(x, y1 + 1, PL_OUT) end
  for y = y0 + 2, y1, 6 do dput(px0 + 3, y, PL_DK); dput(px1 - 3, y, PL_DK) end
  for py = y0 + 2, y1 - 30, 32 do
    for _, x in ipairs({ px0 - 3, px1 + 1 }) do
      rect(x, py, x + 2, py + 7, C("5e3b22")); rect(x, py, x, py + 7, C("8a5a34"))
      for yy = py - 1, py + 8 do dput(x - 1, yy, PL_OUT); dput(x + 3, yy, PL_OUT) end
      rect(x - 1, py - 1, x + 3, py - 1, PL_OUT); rect(x - 1, py + 8, x + 3, py + 8, PL_OUT)
    end
  end
end
local function boat()
  local cx, cy = PX * T + 16, (SEA_ROWS - 4) * T + 15
  local HULL, HULL_LT, HULL_DK, HULL_DK2 = C("8e5630"), C("b57640"), C("6b3f22"), C("4f2d17")
  local IN, IN_DK, SEAT, SEAT_LT, OUT = C("5a331b"), C("452614"), C("a8703f"), C("c48a50"), C("2e1a10")
  local rx, ry, side = 31, 9, 4
  local function hull(x, y, oy)
    local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy - oy) / ry
    local k = (dx > 0) and (1 - dx * 0.55) or (1 - dx * dx * 0.15)
    return dx * dx + (dy / k) ^ 2
  end
  ripple(cx, cy + 9, 36, 8)
  shadowEllipse(cx + 5, cy + 8, 33, 7)
  local inside = {}
  for y = cy - ry - 2, cy + ry + side + 2 do
    for x = cx - rx - 2, cx + rx + 2 do
      local top, low = hull(x, y, 0), hull(x, y, side)
      if top <= 1 then
        local col = (y < cy) and HULL_LT or HULL
        if ((x + 0.5 - cx) / (rx - 4)) ^ 2 + ((y + 0.5 - cy - 1) / (ry - 3)) ^ 2 <= 1 then
          col = ((x - cx) % 6 == 0) and IN_DK or IN
          inside[y * W + x] = true
        end
        dput(x, y, col)
      elseif low <= 1 then
        dput(x, y, (y - cy - side > ry * 0.35) and HULL_DK2 or HULL_DK)
      end
    end
  end
  for y = cy - ry - 2, cy + ry + side + 2 do
    for x = cx - rx - 2, cx + rx + 2 do
      if hull(x, y, 0) > 1 and hull(x, y, side) > 1 then
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
          if hull(x + d[1], y + d[2], 0) <= 1 or hull(x + d[1], y + d[2], side) <= 1 then dput(x, y, OUT); break end
        end
      end
    end
  end
  for _, sx in ipairs({ cx - 12, cx + 8 }) do
    for y = cy - ry, cy + ry do
      if inside[y * W + sx] then dput(sx, y, SEAT_LT); dput(sx + 1, y, SEAT); dput(sx + 2, y, SEAT); dput(sx + 3, y, HULL_DK) end
    end
  end
  for k = 0, 22 do
    local x, y = cx - 14 + k, cy - 3 + k // 8
    dput(x, y, (k > 17) and SEAT_LT or C("d8c08a"))
  end
end

-- petits voiliers au large (eau profonde : pur decor, inaccessible) --------
local function sailboat(cx, cy, flip)
  local SAIL, SAIL_SH, HULLC, OUT = C("fbf7f0"), C("d8d2e6"), C("c9443a"), C("1c2440")
  for k = 0, 11 do
    local w = k // 2
    for x = 0, w do
      local xx = flip and (cx - x) or (cx + x)
      dput(xx, cy - 12 + k, (x == w) and SAIL_SH or SAIL)
    end
  end
  for y = cy - 13, cy do dput(cx - (flip and -1 or 1), y, OUT) end
  for x = cx - 7, cx + 7 do dput(x, cy + 1, HULLC); dput(x, cy + 3, OUT) end
  for x = cx - 6, cx + 6 do dput(x, cy + 2, C("9a2f2c")) end
  dput(cx - 8, cy + 1, OUT); dput(cx + 8, cy + 1, OUT); dput(cx - 7, cy + 2, OUT); dput(cx + 7, cy + 2, OUT)
  for x = cx - 9, cx + 9 do if hash(x, cy, 397) < 0.6 then put(x, cy + 4, P.deepWave, 0) end end
end

-- fleurs des champs : paquerettes, boutons d'or, coquelicots, bleuets -----
local PETALS = { { C("fbf7f0"), C("d8d2e6") }, { C("f6d34a"), C("d9a92c") }, { C("e8453a"), C("b52e27") },
                 { C("7fa6f0"), C("5a7fd0") }, { C("f28cb1"), C("d9689a") }, { C("c9a0ea"), C("9f78c8") } }
local function flower(x, y, p)
  local c = PETALS[p]
  local function f(xx, yy, col) if clsAt(xx, yy) == 3 and not pathMask[yy * W + xx] and not cobble[yy * W + xx] then dput(xx, yy, col) end end
  f(x - 2, y + 2, P.rim); f(x - 1, y + 2, P.grassDk); f(x + 1, y + 2, P.grassDk); f(x + 2, y + 2, P.rim)
  f(x, y + 2, P.grassSh)
  f(x - 1, y - 1, c[1]); f(x, y - 1, c[1]); f(x + 1, y - 1, c[2])
  f(x - 1, y, c[1]); f(x + 1, y, c[2])
  f(x - 1, y + 1, c[2]); f(x, y + 1, c[2]); f(x + 1, y + 1, c[2])
  f(x, y, (p == 2) and C("c96a2a") or ((p == 3) and C("2a1c24") or C("f6d34a")))
end
for ty = 0, TH - 1 do
  for tx = 0, TW - 1 do
    if get(tx, ty) == Flower then
      local n = 4 + math.floor(hash(tx, ty, 380) * 4)
      local p = 1 + math.floor(hash(tx, ty, 381) * #PETALS)
      for k = 1, n do
        local fx = tx * T + 4 + math.floor(hash(tx * 7 + k, ty, 382) * 24)
        local fy = ty * T + 4 + math.floor(hash(tx, ty * 7 + k, 383) * 22)
        local q = (hash(tx + k, ty, 384) < 0.3) and (1 + math.floor(hash(tx, ty + k, 385) * #PETALS)) or p
        flower(fx, fy, q)
      end
    end
  end
end

-- prairies fleuries : taches de fleurs d'une espece dominante, plus denses
-- au centre (coquelicots, boutons d'or, paquerettes...), a plat
local MEADOWS = {
  { 330, 560, 70, 40, 3 }, { 600, 420, 60, 34, 1 }, { 1240, 560, 80, 44, 2 }, { 1720, 720, 60, 40, 4 },
  { 420, 860, 70, 40, 2 }, { 1080, 1180, 90, 44, 3 }, { 760, 1310, 60, 30, 1 }, { 1560, 1180, 70, 40, 2 },
  { 1150, 350, 60, 30, 5 }, { 180, 700, 50, 40, 1 }, { 1700, 330, 55, 32, 3 }, { 300, 1080, 40, 30, 6 },
}
for m, md in ipairs(MEADOWS) do
  for y = md[2] - md[4], md[2] + md[4], 6 do
    for x = md[1] - md[3], md[1] + md[3], 6 do
      local jx = x + math.floor(hash(x, y, 420 + m) * 5) - 2
      local jy = y + math.floor(hash(y, x, 440 + m) * 5) - 2
      local d = ((jx - md[1]) / md[3]) ^ 2 + ((jy - md[2]) / md[4]) ^ 2 + (vnoise(jx, jy, 21, 460 + m) - 0.5) * 0.5
      if d < 1 and hash(jx, jy, 480 + m) < 0.62 * (1 - d * d) then
        local q = (hash(jx, jy, 500 + m) < 0.18) and (1 + math.floor(hash(jy, jx, 520 + m) * #PETALS)) or md[5]
        flower(jx, jy, q)
      end
    end
  end
end
-- talus fleuri : quelques fleurs au pied des haies, cote prairie
for ty = SEA_ROWS + 1, TH - 1 do
  for tx = 0, TW - 1 do
    if get(tx, ty) == Hedge then
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 } }) do
        local nx, ny = tx + d[1], ty + d[2]
        local nt = get(nx, ny)
        if (nt == Grass or nt == Flower) and hash(tx * 3 + d[1], ty * 3 + d[2], 540) < 0.22 then
          local n = 2 + math.floor(hash(tx, ty + d[1], 541) * 2)
          local p = 1 + math.floor(hash(tx + d[2], ty, 542) * #PETALS)
          for k = 1, n do
            local fx, fy
            if d[2] == 1 then fx, fy = nx * T + 4 + math.floor(hash(tx * 7 + k, ty, 543) * 24), ny * T + 3 + math.floor(hash(tx, ty * 7 + k, 544) * 4)
            else fx, fy = ((d[1] == 1) and (nx * T + 3) or (nx * T + 26)) + math.floor(hash(tx * 7 + k, ty, 545) * 4), ny * T + 4 + math.floor(hash(tx, ty * 7 + k, 546) * 22) end
            flower(fx, fy, p)
          end
        end
      end
    end
  end
end
-- ronds de sorciere : petits champignons (roses des pres), a plat
local function mushroom(x, y)
  if clsAt(x, y) ~= 3 or pathMask[y * W + x] then return end
  local CAP, CAP_SH, STEM, DK = C("f4efe4"), C("d6cbb8"), C("e6dccb"), C("8a7a66")
  dput(x - 1, y - 2, CAP); dput(x, y - 2, CAP); dput(x + 1, y - 2, CAP_SH)
  dput(x - 2, y - 1, CAP); dput(x - 1, y - 1, CAP); dput(x, y - 1, CAP_SH); dput(x + 1, y - 1, CAP_SH); dput(x + 2, y - 1, CAP_SH)
  dput(x - 1, y, DK); dput(x, y, STEM); dput(x + 1, y, DK)
  dput(x, y + 1, STEM)
end
for r, ring in ipairs({ { 620, 760, 16 }, { 1450, 1250, 14 }, { 250, 420, 15 } }) do
  local n = 8 + math.floor(hash(r, 1, 550) * 3)
  for k = 0, n - 1 do
    local a = k / n * math.pi * 2 + hash(r, k, 551) * 0.4
    mushroom(math.floor(ring[1] + math.cos(a) * ring[3]), math.floor(ring[2] + math.sin(a) * ring[3] * 0.6))
  end
end
-- pommes tombees au pied du verger
for k = 1, 26 do
  local x = 16 * T - 10 + math.floor(hash(k, 1, 560) * (3 * T + 20))
  local y = 32 * T + math.floor(hash(k, 2, 561) * (3 * T + 12))
  if clsAt(x, y) == 3 and not pathMask[y * W + x] then
    dput(x, y, APPLE_LT); dput(x + 1, y, APPLE); dput(x, y + 1, APPLE); dput(x + 1, y + 1, APPLE_DK)
  end
end

-- ------------------------------------------------------------ assemblage
sailboat(300, 70, false)
sailboat(1460, 118, true)
sailboat(1780, 40, false)
hedgeGroup(inner, 500)
hedgeGroup(border, 510, function(tx, ty)
  if tx == 0 then return -3 elseif tx == TW - 1 then return 3 end
  return 0
end)
local objs = {}
local function add(y, f) objs[#objs + 1] = { y = y, f = f } end
-- chenes dans les haies du pourtour (pas devant la pature)
local function avOak(tx, ty, sx) AV.obj("chene" .. tx .. "," .. ty, (ty + 1) * T, function() oak(tx, ty, sx) end) end
for _, ty in ipairs({ 13, 22, 30, 39 }) do add(ty * T + 29, function() avOak(0, ty, -6) end) end
for _, ty in ipairs({ 11, 19, 28, 37 }) do add(ty * T + 29, function() avOak(TW - 1, ty, 6) end) end
for _, tx in ipairs({ 4, 13, 22, 30, 36 }) do add((TH - 1) * T + 29, function() avOak(tx, TH - 1, 0) end) end
for _, p in ipairs(ORCHARD) do add(p[2] * T + 28, function() AV.obj("pommier" .. p[1] .. "," .. p[2], (p[2] + 1) * T, function() appleTree(p[1], p[2]) end) end) end
add(22 * T + 24, function() rock(37, 22, true) end)
add(22 * T + 24, function() rock(38, 22, false) end)
add(20 * T + 24, function() rock(20, 20, true) end)
add(32 * T + 29, function() gatePost(45 * T + 24, 32 * T + 29) end)
add(32 * T + 29, function() gatePost(49 * T + 3, 32 * T + 29) end)
local boxes = {}
for _, b in ipairs(BUILDINGS) do
  add((b.y1 + 1) * T, function()
    track = { 1e9, 1e9, -1e9, -1e9 }
    local g = AV.obj(b.id, (b.y1 + 1) * T, function() return BUILDERS[b.id](b) end)
    boxes[b.id] = { g = g, box = track }
    track = nil
  end)
end
add((SEA_ROWS - 4) * T + 20, boat)
add(SEA_ROWS * T, pontoon)
table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end

local solCv = px.canvas(W, H)
solCv.p = sol
px.applyShadow(solCv, shadow, SHADE)

-- controle 2 : eau profonde sur ses seules cases (marge 6 px pour le bruit
-- des rivages), un objet sur chaque case solide, batiments dans leurs cases
do
  local M = 6
  local errs = {}
  for ty = 0, TH - 1 do
    for tx = 0, TW - 1 do
      local t = tiles[ty * TW + tx]
      local deep = t == Water
      local bad = 0
      for y = ty * T + M, ty * T + T - 1 - M do
        for x = tx * T + M, tx * T + T - 1 - M do
          if (cls[y * W + x] == 0) ~= deep then bad = bad + 1 end
        end
      end
      if bad > 0 then errs[#errs + 1] = string.format("(%d,%d) %s : %d px", tx, ty, deep and "eau profonde non peinte" or "eau profonde peinte sur case praticable", bad) end
      if t == Tree or t == Rock or t == Hedge or t == House or t == DoorClosed or t == DoorApartment or t == DoorEsigelec then
        -- centre de la case, et pour une haie ou un batiment ses quatre quarts
        local pts = { { 16, 20 } }
        if t ~= Tree and t ~= Rock then pts = { { 8, 8 }, { 24, 8 }, { 8, 24 }, { 24, 24 }, { 16, 16 } } end
        for _, p in ipairs(pts) do
          local x, y = tx * T + p[1], ty * T + p[2]
          if x >= 0 and x < W and not decorCv:get(x, y) then errs[#errs + 1] = string.format("(%d,%d) case solide sans objet en (%d,%d)", tx, ty, x, y); break end
        end
      end
    end
  end
  for _, b in ipairs(BUILDINGS) do
    local bx = boxes[b.id].box
    local x0, x1, y1 = b.x0 * T, (b.x1 + 1) * T - 1, (b.y1 + 1) * T - 1
    if bx[1] < x0 - 6 or bx[3] > x1 + 6 or bx[4] > y1 + 5 then
      errs[#errs + 1] = string.format("%s deborde de ses cases : x %d..%d (cases %d..%d), bas %d (cases %d)", b.id, bx[1], bx[3], x0, x1, bx[4], y1)
    end
    print(string.format("[..] %s : peint x %d..%d, y %d..%d (cases x %d..%d, y %d..%d)", b.id, bx[1], bx[3], bx[2], bx[4], x0, x1, b.y0 * T, y1))
    -- la porte est peinte sur sa case (bas du mur, colonne de la porte)
    local g = boxes[b.id].g
    local v = decorCv:get(g.dcx, g.ground - 6)
    if not v or v == PLASTER or v == BRICK[3] then errs[#errs + 1] = b.id .. " : porte absente de sa case" end
  end
  if #errs > 0 then error("carte non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
  print("[ok] eau profonde, obstacles et batiments alignes sur la grille")
end

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_normandie", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})
-- avant-plan : portes jamais couvertes (aucun prop pose par le moteur sur cette carte)
for _, b in ipairs(BUILDINGS) do local yb, cx = (b.y1 + 1) * T, boxes[b.id].g.dcx; AV.exclude("porte " .. b.id, cx - 28, yb - 48, cx + 28, yb - 1) end
AV.export(out, "map_normandie_avant", { map = "normandie", fond = out .. "/map_normandie.png" })
local prev = app.params.preview or out
px.zoom(prev .. "/map_normandie_ponton_x3.png", flat, 3, 780, 90, 330, 250)
px.zoom(prev .. "/map_normandie_esigelec_x3.png", flat, 3, 770, 360, 320, 230)
px.zoom(prev .. "/map_normandie_appartement_x3.png", flat, 3, 810, 680, 280, 230)
px.zoom(prev .. "/map_normandie_rotomagus_x3.png", flat, 3, 1440, 330, 280, 230)
px.zoom(prev .. "/map_normandie_boucherie_x3.png", flat, 3, 150, 1000, 280, 230)
px.zoom(prev .. "/map_normandie_verger_x3.png", flat, 3, 460, 960, 220, 200)
px.zoom(prev .. "/map_normandie_pature_x3.png", flat, 3, 1380, 960, 300, 220)
px.zoom(prev .. "/map_normandie_bord_ouest_x3.png", flat, 3, 0, 250, 240, 240)
px.zoom(prev .. "/map_normandie_sud_x3.png", flat, 3, 0, 1220, 320, 188)

local counts, ncol = {}, 0
for y = 0, H - 1 do for x = 0, W - 1 do local v = flat:getPixel(x, y); if not counts[v] then counts[v] = true; ncol = ncol + 1 end end end
print(string.format("[ok] map_normandie : %dx%d, %d couleurs, 2 calques (sol, decor)", W, H, ncol))
end)
