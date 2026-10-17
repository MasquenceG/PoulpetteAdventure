-- @livrable
-- Ile des Guilis (PoulpetteAdventure) en vrai pixel art.
--
--   .\assets-src\build.ps1 -Filtre guilis
--   (ou : .\ase.ps1 lua assets-src\cartes\guilis\guilis.lua --out assets-src\cartes\guilis\build)
--
-- 1280x768 : 40x24 cases de 32, 1 pixel = 1 unite monde. La grille est
-- recalculee exactement comme GuilisIsland.ts / GameMap.ts (lecture seule du
-- jeu) : chaque arbre, rocher, la maison, le ponton et le bateau tombent sur
-- leur case de collision ; l'eau profonde (infranchissable) suit ses cases.
-- Controle : `grille=<json>` (sortie de assets-src/cartes/dump_map.ts guilis)
-- compare la grille recalculee a celle du jeu, case par case, et echoue au
-- moindre ecart.
--
-- Sortie : build\map_guilis.aseprite (calques sol / decor), build\map_guilis.png
-- (livre dans public/assets/), agrandissements de controle dans
-- assets-src\.apercu\. Avant-plan 2.5D : build\map_guilis_avant.png + .json
-- (cartes/avant.lua : cimes, toit et cheminee au-dessus de yb - 32), copies
-- a la main dans public/assets/.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local pc = app.pixelColor
local TW, TH, T = 40, 24, 32
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille
local Water, Sand, Grass, Flower, House, Pontoon, Rock, Door, Boat, Shallow, Reef, Tree =
  0, 1, 2, 3, 4, 5, 6, 12, 14, 15, 16, 18
local tiles, base = {}, {}
local function get(x, y)
  if x < 0 or y < 0 or x >= TW or y >= TH then return Water end
  return tiles[y * TW + x]
end
local function set(x, y, t)
  if x < 0 or y < 0 or x >= TW or y >= TH then return end
  tiles[y * TW + x] = t
end
for i = 0, TW * TH - 1 do tiles[i] = Water end
do -- fillIsland(0.62, 1, 0.42)
  local cx, cy = TW / 2, TH / 2
  for y = 0, TH - 1 do
    for x = 0, TW - 1 do
      local dx, dy = (x - cx) / (TW * 0.42), (y - cy) / (TH * 0.42)
      local d = dx * dx + dy * dy
      if d < 0.62 then set(x, y, Grass) elseif d < 1 then set(x, y, Sand) end
    end
  end
end
for i = 0, TW * TH - 1 do base[i] = tiles[i] end
for i = 0, 39 do
  local x = math.floor(((i * 73) % 97) / 97 * TW)
  local y = math.floor(((i * 151) % 89) / 89 * TH)
  if get(x, y) == Grass then set(x, y, Flower) end
end
for y = 6, 7 do for x = 17, 19 do set(x, y, House) end end
set(18, 7, Door)
for y = 19, 22 do set(20, y, Pontoon) end
set(20, 23, Boat)
set(11, 6, Rock); set(12, 6, Rock); set(29, 16, Rock); set(30, 17, Rock)
local TREES = { { 9, 9 }, { 8, 12 }, { 10, 17 }, { 15, 5 }, { 24, 5 }, { 31, 8 }, { 33, 13 }, { 16, 19 } }
for _, p in ipairs(TREES) do set(p[1], p[2], Tree) end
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

-- controle contre la grille reelle du jeu (dump_map.ts), si fournie
if app.params.grille then
  local f = io.open(app.params.grille, "r") or error("grille illisible : " .. app.params.grille, 0)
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

-- niveau de terrain par case : 0 eau profonde, 1 peu profonde, 2 sable, 3 herbe
local function level(x, y)
  local t = get(x, y)
  if t == Water then return 0 elseif t == Shallow then return 1 elseif t == Sand then return 2 end
  if t == Pontoon or t == Boat then
    local b = base[y * TW + x]
    if b == Sand then return 2 elseif b == Water then return 1 else return 3 end
  end
  return 3
end

-- ------------------------------------------------------------------ outils
-- Bruit deterministe et couleurs : lib/pixel.lua
local hash, vnoise, C = px.hash, px.vnoise, px.hex

-- ------------------------------------------------------------------ palette
local P = {
  deep = C("1d3a86"), deepWave = C("2b52a6"), deepDark = C("172f6e"), star = C("9ec0ff"), starCore = C("f0f6ff"),
  sh = C("4cb3dd"), shDeep = C("3a98c8"), shWave = C("82d3ee"), foam = C("f2fbff"), foam2 = C("c4ecf8"),
  sand = C("f0d59c"), sandDk = C("e0c085"), sandLt = C("f9e8bf"), wet = C("dab97e"), lip1 = C("c29a62"), lip2 = C("d6b479"),
  grass = C("6cb64a"), grassMid = C("63ab44"), grassPale = C("78c052"), grassDk = C("58a03c"), grassLt = C("88cb5d"), rim = C("4a8a33"), grassSh = C("3f7a2d"),
  path = C("d3ad73"), pathDk = C("b8905a"), pathLt = C("e2c290"),
}
-- ombre portee : chaque couleur du sol a sa version assombrie (pas de
-- transparence : on reste dans une palette fermee)
local SHADE = {
  [P.grass] = C("4f9239"), [P.grassMid] = C("4a8a36"), [P.grassPale] = C("58a03f"), [P.grassDk] = C("447f31"), [P.grassLt] = C("5aa03f"), [P.rim] = C("3d7129"), [P.grassSh] = C("356426"),
  [P.sand] = C("d7b77b"), [P.sandDk] = C("c7a56b"), [P.sandLt] = C("dfc28a"), [P.wet] = C("c3a068"), [P.lip1] = C("a98552"), [P.lip2] = C("bd9a62"),
  [P.sh] = C("3a97c2"), [P.shDeep] = C("2f82b0"), [P.shWave] = C("5fb7da"), [P.foam] = C("c4e6f2"), [P.foam2] = C("9fd6ea"),
  [P.deep] = C("16306f"), [P.deepWave] = C("1f408a"), [P.deepDark] = C("12275c"),
  [P.path] = C("b8925c"), [P.pathDk] = C("a07c4b"), [P.pathLt] = C("c7a26d"),
}

-- ------------------------------------------------------------------ sol
local field, cls = {}, {}
for py = 0, H - 1 do
  for px = 0, W - 1 do
    local fx, fy = (px + 0.5) / T - 0.5, (py + 0.5) / T - 0.5
    local x0, y0 = math.floor(fx), math.floor(fy)
    local ax, ay = fx - x0, fy - y0
    local a = level(x0, y0) * (1 - ax) + level(x0 + 1, y0) * ax
    local b = level(x0, y0 + 1) * (1 - ax) + level(x0 + 1, y0 + 1) * ax
    local v = a * (1 - ay) + b * ay + (vnoise(px, py, 17, 1) - 0.5) * 0.22 + (vnoise(px, py, 6, 2) - 0.5) * 0.06
    local i = py * W + px
    field[i] = v
    cls[i] = (v < 0.5) and 0 or (v < 1.5) and 1 or (v < 2.5) and 2 or 3
  end
end
local function clsAt(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return 0 end
  return cls[y * W + x]
end

-- sentier de terre, de la porte de la maison au ponton (pur decor : l'herbe
-- reste praticable partout)
local pathMask = {}
do
  local pts = { { 592, 262 }, { 598, 330 }, { 626, 420 }, { 640, 500 }, { 656, 560 }, { 656, 612 } }
  for k = 1, #pts - 1 do
    local ax, ay, bx, by = pts[k][1], pts[k][2], pts[k + 1][1], pts[k + 1][2]
    local n = math.floor(math.sqrt((bx - ax) ^ 2 + (by - ay) ^ 2))
    for s = 0, n do
      local t = s / n
      local cx, cy = ax + (bx - ax) * t, ay + (by - ay) * t
      local r = 5.5 + vnoise(cx, cy, 13, 9) * 2.5
      for yy = math.floor(cy - r), math.ceil(cy + r) do
        for xx = math.floor(cx - r), math.ceil(cx + r) do
          if (xx - cx) ^ 2 + (yy - cy) ^ 2 <= r * r and clsAt(xx, yy) == 3 then pathMask[yy * W + xx] = true end
        end
      end
    end
  end
end

local sol = {}
for py = 0, H - 1 do
  for px = 0, W - 1 do
    local i = py * W + px
    local c, v = cls[i], field[i]
    local col
    if c == 0 then
      col = P.deep
      if v > 0.40 then col = ((px + py) % 2 == 0) and P.deepWave or P.deep end
    elseif c == 1 then
      col = (v < 0.70) and P.shDeep or P.sh
      if v >= 0.70 and v < 0.78 and (px + py) % 2 == 0 then col = P.shDeep end
      if v > 1.36 then col = (hash(px, py, 8) < 0.6) and P.foam or P.shWave
      elseif v > 1.24 and hash(px, py, 9) < 0.22 then col = P.foam2 end
    elseif c == 2 then
      col = P.sand
      local h = hash(px, py, 10)
      if h < 0.03 then col = P.sandDk elseif h < 0.055 then col = P.sandLt end
      if v < 1.64 then col = P.wet end
      if clsAt(px, py - 1) == 3 then col = P.lip1 elseif clsAt(px, py - 2) == 3 then col = P.lip2 end
    else
      col = P.grass
      -- grandes plages d'herbe plus sombre ou plus claire, a bords nets
      local nv = vnoise(px, py, 70, 11) + (vnoise(px, py, 23, 14) - 0.5) * 0.25
      if nv > 0.60 then col = P.grassMid elseif vnoise(px, py, 55, 12) + (vnoise(px, py, 19, 15) - 0.5) * 0.25 > 0.64 then col = P.grassPale end
      if pathMask[i] then
        col = P.path
        local h = hash(px, py, 13)
        if h < 0.08 then col = P.pathDk elseif h < 0.14 then col = P.pathLt end
        if not pathMask[(py - 1) * W + px] or not pathMask[py * W + px - 1] then col = P.pathLt end
        if not pathMask[(py + 1) * W + px] or not pathMask[py * W + px + 1] then col = P.pathDk end
      end
      if clsAt(px + 1, py) < 3 or clsAt(px - 1, py) < 3 or clsAt(px, py + 1) < 3 or clsAt(px, py - 1) < 3 then col = P.rim end
    end
    sol[i] = col
  end
end

-- vaguelettes, etoiles, touffes : petits motifs poses par cellules
local function put(x, y, col, onlyCls)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  local i = y * W + x
  if onlyCls and cls[i] ~= onlyCls then return end
  if onlyCls == 3 and pathMask[i] then return end
  sol[i] = col
end
for cy = 0, H // 9 do
  for cx = 0, W // 22 do
    if hash(cx, cy, 20) < 0.40 then
      local x0 = cx * 22 + math.floor(hash(cx, cy, 21) * 16)
      local y0 = cy * 9 + math.floor(hash(cx, cy, 22) * 7)
      local len = 3 + math.floor(hash(cx, cy, 23) * 4)
      local c0 = clsAt(x0, y0)
      if c0 == 0 or c0 == 1 then
        for k = 0, len - 1 do put(x0 + k, y0, c0 == 0 and P.deepWave or P.shWave, c0) end
        if c0 == 1 then put(x0 + 1, y0 - 1, P.shWave, 1); put(x0 + len - 2, y0 - 1, P.shWave, 1) end
      end
    end
  end
end
for cy = 0, H // 44 do
  for cx = 0, W // 44 do
    if hash(cx, cy, 30) < 0.22 then
      local x0 = cx * 44 + 4 + math.floor(hash(cx, cy, 31) * 36)
      local y0 = cy * 44 + 4 + math.floor(hash(cx, cy, 32) * 36)
      if clsAt(x0, y0) == 0 and clsAt(x0 - 3, y0) == 0 and clsAt(x0 + 3, y0) == 0 then
        put(x0, y0, P.starCore, 0)
        if hash(cx, cy, 33) < 0.5 then
          put(x0 - 1, y0, P.star, 0); put(x0 + 1, y0, P.star, 0); put(x0, y0 - 1, P.star, 0); put(x0, y0 + 1, P.star, 0)
          if hash(cx, cy, 34) < 0.4 then put(x0 - 2, y0, P.star, 0); put(x0 + 2, y0, P.star, 0); put(x0, y0 - 2, P.star, 0); put(x0, y0 + 2, P.star, 0) end
        end
      end
    end
  end
end
for cy = 0, H // 7 do
  for cx = 0, W // 7 do
    if hash(cx, cy, 40) < 0.40 then
      local x0 = cx * 7 + math.floor(hash(cx, cy, 41) * 5)
      local y0 = cy * 7 + math.floor(hash(cx, cy, 42) * 5)
      if clsAt(x0, y0) == 3 and clsAt(x0 + 2, y0 + 1) == 3 then
        local light = hash(cx, cy, 43) < 0.35
        local c1 = light and P.grassLt or P.grassDk
        put(x0, y0, c1, 3); put(x0 + 2, y0, c1, 3); put(x0 + 1, y0 + 1, c1, 3)
        if hash(cx, cy, 44) < 0.3 then put(x0 + 1, y0 - 1, c1, 3) end
      end
    end
  end
end

-- mottes d'herbe haute : quelques touffes serrees, plus sombres a la base
for k = 1, 90 do
  local x = math.floor(hash(k, 5, 45) * W)
  local y = math.floor(hash(k, 6, 46) * H)
  if clsAt(x - 4, y) == 3 and clsAt(x + 4, y + 2) == 3 and not pathMask[y * W + x] then
    for b = -3, 3 do
      local hgt = 3 - math.abs(b) // 2 + math.floor(hash(k, b, 47) * 2)
      for yy = 0, hgt do
        local col = (yy == hgt) and P.grassLt or ((yy == 0) and P.grassSh or P.grassDk)
        put(x + b, y - yy, col, 3)
      end
    end
  end
end
-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
-- avant-plan 2.5D (cartes/avant.lua) : arbres et maison sous AV.obj
local AV = dofile(debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/[^/]*$") .. "/../avant.lua").new(px, decorCv)
local shadow = {}
local function dput(x, y, col) decorCv:set(x, y, col) end
local function shadowEllipse(cx, cy, rx, ry) px.shadowEllipse(shadow, W, H, cx, cy, rx, ry) end
local function rect(x0, y0, x1, y1, col) decorCv:rect(x0, y0, x1, y1, col) end

-- Amas de boules (feuillage, rochers) : px.blobs de lib/pixel.lua
local LIGHT = px.light(-0.5, -0.75, 0.75)
local function blobs(ox, oy, list, ramp, lineCol, outCol, texSeed)
  px.blobs(decorCv, ox, oy, list, { ramp = ramp, line = lineCol, outline = outCol, tex = texSeed, light = LIGHT })
end
-- arbres ----------------------------------------------------------------
local LEAF = { C("2c6532"), C("3d8a3b"), C("59ab47"), C("8fd26b") }
local LEAF_LINE, LEAF_OUT = C("2a5a2f"), C("1b3d24")
local BARK = { C("3a2417"), C("5e3b22"), C("8a5a34"), C("a8743f") }
-- Gros arbre touffu (~2,2 cases de large, ~2,8 de haut) : seul le tronc est
-- sur la case solide, le feuillage deborde au-dessus (2.5D). Taille choisie
-- d'apres la carte precedente, que l'utilisatrice aimait pour ses gros arbres.
local TREE_S = 1.4
local function tree(tx, ty)
  local bx, by = tx * T + 16, ty * T + 29
  shadowEllipse(bx + 9, by - 1, 27, 8)
  -- tronc : colonne eclairee a gauche, racines evasees
  for y = by - 22, by do
    local w = (y > by - 3) and 6 or (y > by - 5) and 5 or 4
    for x = bx - w, bx + w - 1 do
      local rel = (x - (bx - w)) / (2 * w - 1)
      local col = (rel < 0.3) and BARK[4] or (rel < 0.7) and BARK[3] or BARK[2]
      -- ecorce : quelques traits sombres verticaux
      if col == BARK[3] and hash(x, y // 3, 51) < 0.18 then col = BARK[2] end
      dput(x, y, col)
    end
    dput(bx - w - 1, y, BARK[1]); dput(bx + w, y, BARK[1])
  end
  for x = bx - 6, bx + 5 do dput(x, by + 1, BARK[1]) end
  local jitter = math.floor(hash(tx, ty, 50) * 3) - 1
  local s = TREE_S
  local list = {}
  for _, b in ipairs({
    { -4, -18, 8 }, { 7, -16, 8 }, { -12, -7, 9 }, { 12, -7, 9 }, { 0, -8, 14 },
    { -12, 4, 12 }, { 12, 4, 12 }, { 0, 8, 13 },
  }) do list[#list + 1] = { b[1] * s, b[2] * s, b[3] * s } end
  blobs(bx + jitter, by - 44, list, LEAF, LEAF_LINE, LEAF_OUT, 60 + tx)
  -- quelques fleurs roses dans le feuillage : 2 px, sur la moitie eclairee
  for k = 1, 4 do
    local fx = bx + jitter - 14 + math.floor(hash(tx, ty * 5 + k, 52) * 26)
    local fy = by - 62 + math.floor(hash(tx * 3 + k, ty, 53) * 26)
    if decorCv:get(fx, fy) == LEAF[3] and decorCv:get(fx + 1, fy) == LEAF[3] then
      dput(fx, fy, C("f28cb1")); dput(fx + 1, fy, C("d9689a"))
    end
  end
end

-- rochers ---------------------------------------------------------------
local STONE = { C("5c5d6e"), C("7f8193"), C("a3a6b5"), C("cdd0d9") }
local STONE_LINE, STONE_OUT = C("555666"), C("2e2f3b")
local function rock(tx, ty, big)
  local bx, by = tx * T + 16, ty * T + 24
  local s = big and 1.45 or 1.15
  shadowEllipse(bx + 5, by + 5, 14 * s, 4.5)
  blobs(bx, by, {
    { 3 * s, -2 * s, 7 * s }, { -5 * s, 0, 8 * s }, { 4 * s, 3 * s, 8 * s },
  }, STONE, STONE_LINE, STONE_OUT, 70 + tx)
  -- touffe de mousse
  local mx, my = bx - math.floor(4 * s), by - math.floor(7 * s)
  dput(mx, my, C("6cb64a")); dput(mx + 1, my, C("88cb5d")); dput(mx + 1, my - 1, C("88cb5d")); dput(mx + 2, my, C("58a03c"))
end

-- maison ----------------------------------------------------------------
local function house()
  local x0, x1 = 17 * T, 20 * T - 1        -- 544..639
  local ground = 8 * T - 2                  -- 254
  local OUT = C("3b2418")
  local WALL, WALL_SH, WALL_LT = C("f3e4c2"), C("dcc79e"), C("fbf2dc")
  local WOOD, WOOD_DK, WOOD_LT = C("8a5a34"), C("5e3b22"), C("a8743f")
  local ROOF, ROOF_LT, ROOF_DK, ROOF_OUT = C("c9443a"), C("e46a5c"), C("9a2f2c"), C("5e1a1e")
  local STONEC, STONE_DK = C("9a9aa8"), C("6c6c7c")
  -- ombre portee a droite et en bas
  for y = 204, ground + 4 do for x = x1 + 1, x1 + math.min(9, (y - 204) // 2 + 2) do shadow[y * W + x] = true end end
  for y = ground + 1, ground + 5 do for x = x0 + 6, x1 + 8 do shadow[y * W + x] = true end end
  -- murs
  local wy0 = 206
  rect(x0 + 4, wy0, x1 - 4, ground, WALL)
  for y = wy0, ground do dput(x1 - 5, y, WALL_SH); dput(x1 - 6, y, WALL_SH); dput(x0 + 5, y, WALL_LT) end
  -- poutres
  for _, bx in ipairs({ x0 + 4, x0 + 47, x1 - 8 }) do
    rect(bx, wy0, bx + 3, ground - 8, WOOD)
    for y = wy0, ground - 8 do dput(bx, y, WOOD_LT); dput(bx + 3, y, WOOD_DK) end
  end
  rect(x0 + 4, wy0, x1 - 4, wy0 + 2, WOOD); rect(x0 + 4, wy0 + 3, x1 - 4, wy0 + 3, WOOD_DK)
  -- soubassement de pierres
  rect(x0 + 3, ground - 7, x1 - 3, ground, STONEC)
  for y = ground - 7, ground do
    for x = x0 + 3, x1 - 3 do
      local row = (y - (ground - 7)) // 4
      if (y - (ground - 7)) % 4 == 3 or (x + row * 5) % 10 == 0 then dput(x, y, STONE_DK) end
    end
  end
  -- contour des murs
  for y = wy0, ground do dput(x0 + 3, y, OUT); dput(x1 - 3, y, OUT) end
  for x = x0 + 3, x1 - 3 do dput(x, ground + 1, OUT) end
  -- fenetres
  local function window(wx, wy)
    rect(wx - 1, wy - 1, wx + 16, wy + 14, OUT)
    rect(wx, wy, wx + 15, wy + 13, WOOD)
    rect(wx + 2, wy + 2, wx + 13, wy + 11, C("6fb6e0"))
    rect(wx + 2, wy + 2, wx + 13, wy + 3, C("a9dcf4"))
    dput(wx + 3, wy + 4, C("e8f8ff")); dput(wx + 4, wy + 4, C("e8f8ff")); dput(wx + 3, wy + 5, C("e8f8ff"))
    rect(wx + 7, wy + 2, wx + 8, wy + 11, WOOD); rect(wx + 2, wy + 6, wx + 13, wy + 7, WOOD)
    -- jardiniere fleurie
    rect(wx - 1, wy + 15, wx + 16, wy + 18, WOOD_DK); rect(wx, wy + 15, wx + 15, wy + 16, WOOD)
    local FL = { C("f28cb1"), C("fbf7f0"), C("f6d34a"), C("b98ce0") }
    for k = 0, 7 do
      local fx = wx + k * 2
      dput(fx, wy + 14, C("5aa03f"))
      if k % 2 == 0 then dput(fx, wy + 13, FL[(k // 2) % 4 + 1]); dput(fx + 1, wy + 13, FL[(k // 2 + 1) % 4 + 1]) end
    end
  end
  window(x0 + 16, 218)
  window(x1 - 32, 218)
  -- porte (case 18,7)
  local dx0, dx1 = 18 * T + 6, 19 * T - 7   -- 582..601
  rect(dx0 - 1, 219, dx1 + 1, ground, OUT)
  rect(dx0, 221, dx1, ground, WOOD)
  for x = dx0, dx1 do if (x - dx0) % 5 == 4 then for y = 221, ground do dput(x, y, WOOD_DK) end end end
  rect(dx0, 221, dx1, 222, WOOD_LT)
  dput(dx1 - 4, 238, C("f6d34a")); dput(dx1 - 4, 239, C("c9a02c"))
  -- marche devant la porte
  rect(dx0 - 3, ground + 1, dx1 + 3, ground + 4, STONEC)
  rect(dx0 - 3, ground + 4, dx1 + 3, ground + 4, STONE_DK)
  for x = dx0 - 4, dx1 + 4 do dput(x, ground + 5, OUT) end
  dput(dx0 - 4, ground + 2, OUT); dput(dx0 - 4, ground + 3, OUT); dput(dx0 - 4, ground + 4, OUT)
  dput(dx1 + 4, ground + 2, OUT); dput(dx1 + 4, ground + 3, OUT); dput(dx1 + 4, ground + 4, OUT)
  -- toit : tuiles en ecailles, rangees decalees, bord avant qui deborde
  local ry0, ry1 = 150, 209
  for y = ry0, ry1 do
    local t = (y - ry0) / (ry1 - ry0)
    local inset = math.floor((1 - t) * 14)
    local rx0, rx1 = x0 - 4 + inset, x1 + 4 - inset
    for x = rx0, rx1 do
      local row = (y - ry0) // 6
      local yy = (y - ry0) % 6
      local xx = (x + (row % 2) * 5) % 10
      local col = ROOF
      if yy == 5 then col = ROOF_DK
      elseif yy == 0 and xx > 1 and xx < 8 then col = ROOF_LT
      elseif xx == 0 and yy > 1 then col = ROOF_DK end
      if x - rx0 < 2 then col = ROOF_LT elseif rx1 - x < 3 then col = ROOF_DK end
      dput(x, y, col)
    end
    dput(rx0 - 1, y, ROOF_OUT); dput(rx1 + 1, y, ROOF_OUT)
  end
  for x = x0 - 4 + 14, x1 + 4 - 14 do dput(x, ry0 - 1, ROOF_OUT) end
  for x = x0 - 5, x1 + 5 do dput(x, ry1 + 1, ROOF_OUT); dput(x, ry1 + 2, ROOF_DK) end
  -- faitage
  rect(x0 + 10, ry0, x1 - 10, ry0 + 2, ROOF_LT)
  -- cheminee
  rect(x1 - 30, 128, x1 - 20, 158, C("a3a6b5"))
  for y = 128, 158 do dput(x1 - 31, y, OUT); dput(x1 - 19, y, OUT); dput(x1 - 21, y, C("7f8193")); dput(x1 - 20, y, C("7f8193")) end
  for x = x1 - 32, x1 - 18 do dput(x, 127, OUT); dput(x, 128, C("6c6c7c")) end
  for y = 128, 158 do if (y % 5) == 0 then for x = x1 - 30, x1 - 22 do dput(x, y, C("7f8193")) end end end

  -- Details de la maison (la carte precedente plaisait pour sa maison
  -- detaillee) : lucarne, auvent sur la porte, lanterne, fumee.
  -- lucarne au milieu du toit
  local lx = (x0 + x1) // 2 - 12            -- 579
  rect(lx, 172, lx + 22, 194, OUT)
  rect(lx + 1, 173, lx + 21, 194, WALL)
  for y = 173, 194 do dput(lx + 21, y, WALL_SH); dput(lx + 1, y, WALL_LT) end
  rect(lx + 5, 177, lx + 17, 190, OUT)
  rect(lx + 6, 178, lx + 16, 189, C("6fb6e0"))
  rect(lx + 6, 178, lx + 16, 179, C("a9dcf4"))
  dput(lx + 7, 180, C("e8f8ff")); dput(lx + 8, 180, C("e8f8ff")); dput(lx + 7, 181, C("e8f8ff"))
  rect(lx + 11, 178, lx + 11, 189, WOOD); rect(lx + 6, 183, lx + 16, 183, WOOD)
  for x = lx - 1, lx + 23 do dput(x, 195, ROOF_DK) end
  -- son petit toit a deux pans
  for y = 160, 175 do
    local half = (y - 160) + 1
    local mx = lx + 11
    for x = mx - half, mx + half do
      local col = (x < mx) and ROOF_LT or ROOF
      if y == 175 or (y - 160) % 5 == 4 then col = ROOF_DK end
      dput(x, y, col)
    end
    dput(mx - half - 1, y, ROOF_OUT); dput(mx + half + 1, y, ROOF_OUT)
  end
  dput(lx + 11, 159, ROOF_OUT)
  for x = lx - 5, lx + 27 do dput(x, 176, ROOF_OUT) end
  -- auvent a rayures au-dessus de la porte
  local ax0, ax1 = dx0 - 5, dx1 + 5
  for y = 212, 217 do
    for x = ax0, ax1 do
      local col = (((x - ax0) // 4) % 2 == 0) and ROOF or C("fbf2dc")
      if y == 217 then col = (((x - ax0) // 4) % 2 == 0) and ROOF_DK or WALL_SH end
      dput(x, y, col)
    end
    dput(ax0 - 1, y, OUT); dput(ax1 + 1, y, OUT)
  end
  for x = ax0 - 1, ax1 + 1 do dput(x, 211, OUT); dput(x, 218, OUT) end
  -- lanterne accrochee a la poutre d'angle gauche
  local lnx = x0 + 6
  rect(lnx - 1, 225, lnx + 4, 233, OUT)
  rect(lnx, 226, lnx + 3, 232, C("f6d34a"))
  dput(lnx, 226, C("fff4b8")); dput(lnx + 1, 226, C("fff4b8")); dput(lnx, 227, C("fff4b8"))
  rect(lnx + 3, 229, lnx + 3, 232, C("d9a92c"))
  dput(lnx + 1, 224, OUT); dput(lnx + 2, 224, OUT)
  -- fumee de la cheminee : trois volutes qui s'eloignent
  local SMOKE = { C("b7b9c6"), C("d6d8e1"), C("eceef4"), C("fbfcff") }
  blobs(x1 - 25, 121, { { 0, 0, 4 }, { -3, -9, 5 }, { 1, -20, 6 } }, SMOKE, C("c4c6d2"), C("8f91a1"), nil)
end

-- ponton et bateau ------------------------------------------------------
local function pontoon()
  local px0, px1 = 20 * T + 3, 21 * T - 4   -- 643..668
  local y0, y1 = 19 * T + 2, 23 * T + 6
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
  -- clous
  for y = y0 + 2, y1, 6 do dput(px0 + 3, y, PL_DK); dput(px1 - 3, y, PL_DK) end
  -- poteaux
  for py = y0 + 10, y1, 32 do
    for _, x in ipairs({ px0 - 3, px1 + 1 }) do
      rect(x, py, x + 2, py + 7, C("5e3b22")); rect(x, py, x, py + 7, C("8a5a34"))
      for yy = py - 1, py + 8 do dput(x - 1, yy, PL_OUT); dput(x + 3, yy, PL_OUT) end
      rect(x - 1, py - 1, x + 3, py - 1, PL_OUT); rect(x - 1, py + 8, x + 3, py + 8, PL_OUT)
    end
  end
end

-- Le Bato : barque en travers, amarree au bout du ponton (case 20,23 ; la
-- case est un portail, pas un obstacle). Vue 3/4 : le plat-bord et
-- l'interieur vus d'en haut, le flanc visible en dessous. Proue a droite.
local function boat()
  local cx, cy = 20 * T + 16, 23 * T + 15   -- 656, 751
  local HULL, HULL_LT, HULL_DK, HULL_DK2 = C("8e5630"), C("b57640"), C("6b3f22"), C("4f2d17")
  local IN, IN_DK, SEAT, SEAT_LT, OUT = C("5a331b"), C("452614"), C("a8703f"), C("c48a50"), C("2e1a10")
  local rx, ry, side = 31, 9, 4
  local function hull(x, y, oy)
    local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy - oy) / ry
    local k = (dx > 0) and (1 - dx * 0.55) or (1 - dx * dx * 0.15)   -- proue effilee a droite
    return dx * dx + (dy / k) ^ 2
  end
  shadowEllipse(cx + 5, cy + 8, 33, 7)
  local inside = {}
  for y = cy - ry - 2, cy + ry + side + 2 do
    for x = cx - rx - 2, cx + rx + 2 do
      local top, low = hull(x, y, 0), hull(x, y, side)
      if top <= 1 then
        local col = (y < cy) and HULL_LT or HULL                       -- plat-bord
        if hull(x, y, 0) <= 1 and ((x + 0.5 - cx) / (rx - 4)) ^ 2 + ((y + 0.5 - cy - 1) / (ry - 3)) ^ 2 <= 1 then
          col = ((x - cx) % 6 == 0) and IN_DK or IN                     -- fond de la barque, planches
          inside[y * W + x] = true
        end
        dput(x, y, col)
      elseif low <= 1 then
        dput(x, y, (y - cy - side > ry * 0.35) and HULL_DK2 or HULL_DK)  -- flanc
      end
    end
  end
  -- contour 1 px autour de l'ensemble
  for y = cy - ry - 2, cy + ry + side + 2 do
    for x = cx - rx - 2, cx + rx + 2 do
      if hull(x, y, 0) > 1 and hull(x, y, side) > 1 then
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
          if hull(x + d[1], y + d[2], 0) <= 1 or hull(x + d[1], y + d[2], side) <= 1 then dput(x, y, OUT); break end
        end
      end
    end
  end
  -- deux bancs en travers
  for _, sx in ipairs({ cx - 12, cx + 8 }) do
    for y = cy - ry, cy + ry do
      if inside[y * W + sx] then dput(sx, y, SEAT_LT); dput(sx + 1, y, SEAT); dput(sx + 2, y, SEAT); dput(sx + 3, y, HULL_DK) end
    end
  end
  -- rame posee en travers des bancs
  for k = 0, 22 do
    local x, y = cx - 14 + k, cy - 3 + k // 8
    dput(x, y, (k > 17) and SEAT_LT or C("d8c08a"))
  end
  -- amarre : de la proue au poteau du ponton
  for k = 0, 5 do dput(cx + 14 - k // 2, cy - 8 - k, C("d8c08a")) end
end

-- fleurs ------------------------------------------------------------------
local PETALS = { { C("f28cb1"), C("d9689a") }, { C("fbf7f0"), C("d8d2e6") }, { C("f6d34a"), C("d9a92c") },
                 { C("b98ce0"), C("9068c0") }, { C("f5a04a"), C("d97f2e") }, { C("8fb5f5"), C("6a8fd8") } }
-- fleur a cinq petales (3x3) sur deux feuilles, eclairee en haut a gauche
local function flower(x, y, p)
  local c = PETALS[p]
  dput(x - 2, y + 2, C("4a8a33")); dput(x - 1, y + 2, C("58a03c")); dput(x + 1, y + 2, C("58a03c")); dput(x + 2, y + 2, C("4a8a33"))
  dput(x, y + 2, C("3f7a2d"))
  dput(x - 1, y - 1, c[1]); dput(x, y - 1, c[1]); dput(x + 1, y - 1, c[2])
  dput(x - 1, y, c[1]); dput(x + 1, y, c[2])
  dput(x - 1, y + 1, c[2]); dput(x, y + 1, c[2]); dput(x + 1, y + 1, c[2])
  dput(x, y, (p == 3) and C("c96a2a") or C("f6d34a"))
end
for ty = 0, TH - 1 do
  for tx = 0, TW - 1 do
    if get(tx, ty) == Flower then
      local n = 4 + math.floor(hash(tx, ty, 80) * 4)
      local p = 1 + math.floor(hash(tx, ty, 81) * #PETALS)
      for k = 1, n do
        local fx = tx * T + 4 + math.floor(hash(tx * 7 + k, ty, 82) * 24)
        local fy = ty * T + 4 + math.floor(hash(tx, ty * 7 + k, 83) * 22)
        local q = (hash(tx + k, ty, 84) < 0.3) and (1 + math.floor(hash(tx, ty + k, 85) * #PETALS)) or p
        flower(fx, fy, q)
      end
    end
  end
end
-- massifs de fleurs de part et d'autre de la maison (decor praticable)
for k, f in ipairs({ { 525, 244, 1 }, { 531, 249, 4 }, { 537, 244, 2 }, { 528, 254, 3 }, { 536, 253, 1 },
                     { 648, 244, 3 }, { 654, 249, 1 }, { 660, 244, 4 }, { 651, 254, 2 }, { 659, 253, 3 } }) do
  flower(f[1], f[2], f[3])
end

-- coquillages et galets sur le sable -------------------------------------
local SHELL = { C("f8e3d0"), C("e7b9a0"), C("c98f78") }
for k = 1, 70 do
  local x = math.floor(hash(k, 1, 90) * W)
  local y = math.floor(hash(k, 2, 91) * H)
  if clsAt(x, y) == 2 and clsAt(x + 5, y + 4) == 2 and clsAt(x - 2, y - 2) == 2 then
    if hash(k, 3, 92) < 0.45 then
      -- coquillage en eventail
      dput(x + 1, y, SHELL[1]); dput(x + 2, y, SHELL[1]); dput(x + 3, y, SHELL[2])
      dput(x, y + 1, SHELL[1]); dput(x + 1, y + 1, SHELL[3]); dput(x + 2, y + 1, SHELL[1]); dput(x + 3, y + 1, SHELL[3]); dput(x + 4, y + 1, SHELL[2])
      dput(x + 1, y + 2, SHELL[2]); dput(x + 2, y + 2, SHELL[3]); dput(x + 3, y + 2, SHELL[2])
      dput(x + 2, y + 3, SHELL[3])
    else
      dput(x, y, C("a3a6b5")); dput(x + 1, y, C("cdd0d9")); dput(x, y + 1, C("7f8193")); dput(x + 1, y + 1, C("a3a6b5"))
    end
  end
end

-- ordre de dessin : du fond vers l'avant (par le bas de chaque objet)
pontoon()
local objs = {}
for k, p in ipairs(TREES) do objs[#objs + 1] = { y = p[2] * T + 29, f = function() AV.obj("arbre" .. k, (p[2] + 1) * T, function() tree(p[1], p[2]) end) end } end
objs[#objs + 1] = { y = 6 * T + 24, f = function() rock(11, 6, true) end }
objs[#objs + 1] = { y = 6 * T + 24, f = function() rock(12, 6, false) end }
objs[#objs + 1] = { y = 16 * T + 24, f = function() rock(29, 16, false) end }
objs[#objs + 1] = { y = 17 * T + 24, f = function() rock(30, 17, true) end }
objs[#objs + 1] = { y = 8 * T, f = function() AV.obj("maison", 8 * T, house) end }
objs[#objs + 1] = { y = 23 * T + 20, f = boat }
table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end

-- ombres portees sur le sol
local solCv = px.canvas(W, H)
solCv.p = sol
px.applyShadow(solCv, shadow, SHADE)

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_guilis", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})
-- avant-plan : porte de la maison (case 18,7 : encadrement et auvent) jamais couverte
AV.exclude("porte maison", 18 * T + 16 - 28, 8 * T - 48, 18 * T + 16 + 28, 8 * T - 1)
AV.export(out, "map_guilis_avant", { map = "guilis", fond = out .. "/map_guilis.png" })
-- agrandissements de controle : c'est eux qu'on ouvre pour juger
local prev = app.params.preview or out
px.zoom(prev .. "/map_guilis_maison_x3.png", flat, 3, 440, 110, 300, 190)
px.zoom(prev .. "/map_guilis_ponton_x3.png", flat, 3, 540, 560, 260, 208)
px.zoom(prev .. "/map_guilis_ouest_x3.png", flat, 3, 180, 250, 300, 250)

local counts = {}
local ncol = 0
for y = 0, H - 1, 1 do for x = 0, W - 1 do local v = flat:getPixel(x, y); if not counts[v] then counts[v] = true; ncol = ncol + 1 end end end
print(string.format("[ok] map_guilis : %dx%d, %d couleurs, 2 calques (sol, decor)", W, H, ncol))
end)
