-- @livrable
-- Ile du Dodo (PoulpetteAdventure) en vrai pixel art.
--
--   .\assets-src\build.ps1 -Filtre dodo
--   (ou : .\ase.ps1 lua assets-src\cartes\dodo\dodo.lua --out assets-src\cartes\dodo\build)
--
-- 1152x832 : 36x26 cases de 32, 1 pixel = 1 unite monde. Composition decalquee
-- de l'ancienne carte IA (reference\map_dodo_ia.png) : lagon de haut-fonds au
-- centre, barriere de recifs en diagonale (les "pas japonais", SOLIDES, avec
-- 3 passages), plateau de mousse du jardin de cassonade au nord-est, arbres
-- sur le pourtour, ponton et Bato au sud-ouest. Styles (eau, sable, herbe,
-- arbres, ponton, barque) repris de guilis.lua pour la coherence des iles.
--
-- La grille est recalculee exactement comme DodoIsland.ts / GameMap.ts
-- (lecture seule du jeu), puis comparee case par case a grille_dodo.json,
-- exportee du jeu par :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts dodo" > assets-src\cartes\dodo\grille_dodo.json
-- (a refaire si DodoIsland.ts change). Au moindre ecart, le build echoue. Un
-- second controle verifie au pixel que l'eau profonde peinte (infranchissable)
-- suit ses cases, et que chaque case solide (arbre, rocher, recif) porte bien
-- son objet.
--
-- Sortie : build\map_dodo.aseprite (calques sol / decor), build\map_dodo.png
-- (livre dans public/assets/), agrandissements de controle dans
-- assets-src\.apercu\. Avant-plan 2.5D : build\map_dodo_avant.png + .json
-- (cartes/avant.lua : cimes au-dessus de yb - 32), copies a la main dans
-- public/assets/.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local TW, TH, T = 36, 26, 32
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille
local Water, Sand, Grass, Pontoon, Rock, Boat, Shallow, Reef, Moss, Tree =
  0, 1, 2, 5, 6, 14, 15, 16, 17, 18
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
do -- fillIsland(0.66, 1.02, 0.46)
  local cx, cy = TW / 2, TH / 2
  for y = 0, TH - 1 do
    for x = 0, TW - 1 do
      local dx, dy = (x - cx) / (TW * 0.46), (y - cy) / (TH * 0.46)
      local d = dx * dx + dy * dy
      if d < 0.66 then set(x, y, Grass) elseif d < 1.02 then set(x, y, Sand) end
    end
  end
end
for i = 0, TW * TH - 1 do base[i] = tiles[i] end
-- lagune centrale de haut-fonds, coins arrondis
local lagoon = {}
for y = 10, 19 do
  for x = 12, 24 do
    local edge = (x == 12 or x == 24) and (y == 10 or y == 19)
    if not edge and get(x, y) ~= Water then set(x, y, Shallow); lagoon[y * TW + x] = true end
  end
end
-- barriere de recifs en diagonale, 3 passages de 2 cases
local REEFS = {}
local gaps = { [6] = true, [7] = true, [14] = true, [15] = true, [22] = true, [23] = true }
for i = 4, 29 do
  local x = 6 + math.floor(i * 0.9)
  local y = i - 1
  if not gaps[i] and get(x, y) ~= Water then set(x, y, Reef); REEFS[#REEFS + 1] = { x, y } end
end
-- plateau de mousse (jardin de Petite Chouette)
for y = 3, 11 do for x = 26, 34 do if get(x, y) ~= Water then set(x, y, Moss) end end end
-- ponton et Le Bato, petite plage autour
for y = 19, 23 do set(4, y, Pontoon) end
set(4, 23, Boat)
for y = 18, 22 do for x = 2, 7 do if get(x, y) == Water then set(x, y, Sand) end end end
-- rochers et arbres
local ROCKS = { { 10, 5 }, { 11, 5 }, { 20, 23 }, { 31, 18 } }
for _, p in ipairs(ROCKS) do set(p[1], p[2], Rock) end
local TREES = { { 7, 9 }, { 6, 13 }, { 8, 17 }, { 17, 5 }, { 24, 8 }, { 27, 14 }, { 29, 15 }, { 14, 21 }, { 21, 21 } }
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

-- controle 1 : grille identique a celle du jeu (grille_dodo.json, ou grille=<json>)
do
  local path = app.params.grille
  if not path then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    path = src:match("^(.*)/[^/]*$") .. "/grille_dodo.json"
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

-- niveau de terrain par case, pour la mer : 0 eau profonde, 1 peu profonde,
-- 2 sable, 3 terre. La lagune compte comme de la terre ici (elle a son
-- propre masque plus bas). Hors carte : la case du bord la plus proche (pas
-- d'eau profonde peinte sur une case praticable du bord).
local function level(x, y)
  x = math.max(0, math.min(TW - 1, x)); y = math.max(0, math.min(TH - 1, y))
  local i = y * TW + x
  if lagoon[i] then return 3 end
  local t = tiles[i]
  if t == Water then return 0 elseif t == Shallow then return 1 elseif t == Sand then return 2 end
  if t == Pontoon then return (y >= 22) and 1 or 2 end   -- le bout du ponton passe sur l'eau
  if t == Boat then return 1 end
  if t == Rock or t == Reef or t == Tree then return (base[i] == Sand) and 2 or 3 end
  return 3
end
local function mossAt(x, y)
  x = math.max(0, math.min(TW - 1, x)); y = math.max(0, math.min(TH - 1, y))
  return (tiles[y * TW + x] == Moss) and 1 or 0
end

-- ------------------------------------------------------------------ outils
local hash, vnoise, C = px.hash, px.vnoise, px.hex
local function deepAt(x, y)
  x = math.max(0, math.min(TW - 1, x)); y = math.max(0, math.min(TH - 1, y))
  return (tiles[y * TW + x] == Water) and 1 or 0
end
-- transition resserree autour de la frontiere de case (facteur 2,5) : la
-- limite de l'eau profonde suit ses cases, coins a peine arrondis (~3 px)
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
-- Eau, sable, herbe : celles de l'ile des Guilis (coherence entre les iles).
local P = {
  deep = C("1d3a86"), deepWave = C("2b52a6"), deepDark = C("172f6e"), star = C("9ec0ff"), starCore = C("f0f6ff"),
  sh = C("4cb3dd"), shDeep = C("3a98c8"), shWave = C("82d3ee"), foam = C("f2fbff"), foam2 = C("c4ecf8"),
  sand = C("f0d59c"), sandDk = C("e0c085"), sandLt = C("f9e8bf"), wet = C("dab97e"), lip1 = C("c29a62"), lip2 = C("d6b479"),
  grass = C("6cb64a"), grassMid = C("63ab44"), grassPale = C("78c052"), grassDk = C("58a03c"), grassLt = C("88cb5d"), rim = C("4a8a33"), grassSh = C("3f7a2d"),
  -- mousse du jardin : vert plus sombre et plus bleute que l'herbe
  moss = C("306e36"), mossDk = C("2a6231"), mossLt = C("387a3b"), mossRim = C("1f4a27"), mossSpeck = C("a7d65e"), mossSpeck2 = C("6fae4c"),
  -- berge de la lagune (terre humide sous l'herbe)
  bank1 = C("8a6a3e"), bank2 = C("a9844f"),
}
local SHADE = {
  [P.grass] = C("4f9239"), [P.grassMid] = C("4a8a36"), [P.grassPale] = C("58a03f"), [P.grassDk] = C("447f31"), [P.grassLt] = C("5aa03f"), [P.rim] = C("3d7129"), [P.grassSh] = C("356426"),
  [P.sand] = C("d7b77b"), [P.sandDk] = C("c7a56b"), [P.sandLt] = C("dfc28a"), [P.wet] = C("c3a068"), [P.lip1] = C("a98552"), [P.lip2] = C("bd9a62"),
  [P.sh] = C("3a97c2"), [P.shDeep] = C("2f82b0"), [P.shWave] = C("5fb7da"), [P.foam] = C("c4e6f2"), [P.foam2] = C("9fd6ea"),
  [P.deep] = C("16306f"), [P.deepWave] = C("1f408a"), [P.deepDark] = C("12275c"),
  [P.moss] = C("27592d"), [P.mossDk] = C("224f28"), [P.mossLt] = C("2e6332"), [P.mossRim] = C("193d20"), [P.mossSpeck] = C("86b64c"), [P.mossSpeck2] = C("578d3e"),
  [P.bank1] = C("735733"), [P.bank2] = C("8f6f42"),
}

-- ------------------------------------------------------------------ sol
-- cls : 0 eau profonde, 1 eau peu profonde (mer), 2 sable, 3 terre, 5 lagune
local field, cls, mossM, deepF = {}, {}, {}, {}
local LAG = { cx = (12 * T + 25 * T) / 2, cy = (10 * T + 20 * T) / 2, hx = (25 - 12) * T / 2, hy = (20 - 10) * T / 2, r = 34 }
for py = 0, H - 1 do
  for px_ = 0, W - 1 do
    local fx, fy = (px_ + 0.5) / T - 0.5, (py + 0.5) / T - 0.5
    local v = bilerp(level, fx, fy) + (vnoise(px_, py, 17, 101) - 0.5) * 0.22 + (vnoise(px_, py, 6, 102) - 0.5) * 0.06
    local i = py * W + px_
    field[i] = v
    local c = (v < 0.5) and 0 or (v < 1.5) and 1 or (v < 2.5) and 2 or 3
    -- eau profonde (infranchissable) : champ resserre sur ses cases
    local dv = bilerp(deepAt, fx, fy, true) + (vnoise(px_, py, 9, 106) - 0.5) * 0.22 + (vnoise(px_, py, 23, 108) - 0.5) * 0.30
    deepF[i] = dv
    if dv > 0.5 then c = 0 elseif c == 0 then c = 1 end
    if c == 3 then
      -- lagune : rectangle arrondi pose sur les limites de ses cases
      -- (x 12..24, y 10..19 ; coins de rayon ~1 case, comme la fiche)
      local qx = math.abs(px_ + 0.5 - LAG.cx) - (LAG.hx - LAG.r)
      local qy = math.abs(py + 0.5 - LAG.cy) - (LAG.hy - LAG.r)
      local sd = math.sqrt(math.max(qx, 0) ^ 2 + math.max(qy, 0) ^ 2) + math.min(math.max(qx, qy), 0) - LAG.r
      if sd + (vnoise(px_, py, 15, 103) - 0.5) * 3 < 0 then c = 5 end
      if c == 3 then
        local mv = bilerp(mossAt, fx, fy) + (vnoise(px_, py, 21, 104) - 0.5) * 0.30 + (vnoise(px_, py, 7, 107) - 0.5) * 0.06
        if mv > 0.5 then mossM[i] = true end
      end
    end
    cls[i] = c
  end
end
local function clsAt(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return 0 end
  return cls[y * W + x]
end
local function isMoss(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return false end
  return mossM[y * W + x] == true
end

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
      if h < 0.03 then col = P.sandDk elseif h < 0.055 then col = P.sandLt end
      if v < 1.64 then col = P.wet end
      if clsAt(px_, py - 1) == 3 then col = P.lip1 elseif clsAt(px_, py - 2) == 3 then col = P.lip2 end
    elseif c == 5 then
      -- lagune : eau claire ; berge de terre sous l'herbe au nord (vue 3/4),
      -- ombre de la berge sur l'eau, ecume le long des autres rives
      col = P.sh
      local up1, up2, up3, up4, up5 = clsAt(px_, py - 1), clsAt(px_, py - 2), clsAt(px_, py - 3), clsAt(px_, py - 4), clsAt(px_, py - 5)
      -- berge seulement sur la rive nord (bord le plus proche = le haut du
      -- rectangle arrondi), pas sur les bords verticaux
      local qx = math.abs(px_ + 0.5 - LAG.cx) - LAG.hx
      local qy = math.abs(py + 0.5 - LAG.cy) - LAG.hy
      local north = (py + 0.5 < LAG.cy) and (qy > qx - 4)
      if north and up1 == 3 then col = P.bank1
      elseif north and (up2 == 3 or up3 == 3) then col = P.bank2
      elseif north and (up4 == 3 or up5 == 3) then col = P.shDeep
      else
        local l, r, d = clsAt(px_ - 1, py), clsAt(px_ + 1, py), clsAt(px_, py + 1)
        if l == 3 or r == 3 or d == 3 then col = P.foam
        elseif clsAt(px_ - 2, py) == 3 or clsAt(px_ + 2, py) == 3 or clsAt(px_, py + 2) == 3 then
          col = (hash(px_, py, 105) < 0.5) and P.foam2 or P.shWave
        end
      end
    else
      if mossM[i] then
        col = P.moss
        local nv = vnoise(px_, py, 60, 111) + (vnoise(px_, py, 19, 112) - 0.5) * 0.25
        if nv > 0.68 then col = P.mossDk elseif vnoise(px_, py, 50, 113) + (vnoise(px_, py, 17, 114) - 0.5) * 0.25 > 0.70 then col = P.mossLt end
        -- liseré sombre au bord du plateau (contre l'herbe)
        if not isMoss(px_ + 1, py) or not isMoss(px_ - 1, py) or not isMoss(px_, py + 1) or not isMoss(px_, py - 1) then col = P.mossRim end
      else
        col = P.grass
        local nv = vnoise(px_, py, 70, 11) + (vnoise(px_, py, 23, 14) - 0.5) * 0.25
        if nv > 0.60 then col = P.grassMid elseif vnoise(px_, py, 55, 12) + (vnoise(px_, py, 19, 15) - 0.5) * 0.25 > 0.64 then col = P.grassPale end
      end
      local n1, n2, n3, n4 = clsAt(px_ + 1, py), clsAt(px_ - 1, py), clsAt(px_, py + 1), clsAt(px_, py - 1)
      if n1 ~= 3 or n2 ~= 3 or n3 ~= 3 or n4 ~= 3 then col = mossM[i] and P.mossRim or P.rim end
    end
    sol[i] = col
  end
end

-- petits motifs poses par cellules
local function put(x, y, col, onlyCls)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  local i = y * W + x
  if onlyCls and cls[i] ~= onlyCls then return end
  sol[i] = col
end
local function putGrass(x, y, col)   -- herbe hors mousse, hors liseré
  if x < 1 or y < 1 or x >= W - 1 or y >= H - 1 then return end
  local i = y * W + x
  if cls[i] ~= 3 or mossM[i] or sol[i] == P.rim then return end
  sol[i] = col
end
local function putMoss(x, y, col)
  if x < 1 or y < 1 or x >= W - 1 or y >= H - 1 then return end
  local i = y * W + x
  if not mossM[i] or sol[i] == P.mossRim or sol[i] == P.rim then return end
  sol[i] = col
end
-- vaguelettes (mer et lagune)
for cy = 0, H // 9 do
  for cx = 0, W // 22 do
    if hash(cx, cy, 120) < 0.40 then
      local x0 = cx * 22 + math.floor(hash(cx, cy, 121) * 16)
      local y0 = cy * 9 + math.floor(hash(cx, cy, 122) * 7)
      local len = 3 + math.floor(hash(cx, cy, 123) * 4)
      local c0 = clsAt(x0, y0)
      local ok = true
      for k = -1, len do if clsAt(x0 + k, y0) ~= c0 or clsAt(x0 + k, y0 + 3) ~= c0 or clsAt(x0 + k, y0 - 4) ~= c0 then ok = false end end
      if ok and (c0 == 0 or c0 == 1 or c0 == 5) then
        local wc = (c0 == 0) and P.deepWave or P.shWave
        for k = 0, len - 1 do put(x0 + k, y0, wc, c0) end
        if c0 ~= 0 then put(x0 + 1, y0 - 1, wc, c0); put(x0 + len - 2, y0 - 1, wc, c0) end
      end
    end
  end
end
-- etoiles dans l'eau profonde
for cy = 0, H // 40 do
  for cx = 0, W // 40 do
    if hash(cx, cy, 130) < 0.30 then
      local x0 = cx * 40 + 4 + math.floor(hash(cx, cy, 131) * 32)
      local y0 = cy * 40 + 4 + math.floor(hash(cx, cy, 132) * 32)
      if clsAt(x0, y0) == 0 and clsAt(x0 - 3, y0) == 0 and clsAt(x0 + 3, y0) == 0 and clsAt(x0, y0 - 3) == 0 and clsAt(x0, y0 + 3) == 0 then
        put(x0, y0, P.starCore, 0)
        if hash(cx, cy, 133) < 0.5 then
          put(x0 - 1, y0, P.star, 0); put(x0 + 1, y0, P.star, 0); put(x0, y0 - 1, P.star, 0); put(x0, y0 + 1, P.star, 0)
          if hash(cx, cy, 134) < 0.4 then put(x0 - 2, y0, P.star, 0); put(x0 + 2, y0, P.star, 0); put(x0, y0 - 2, P.star, 0); put(x0, y0 + 2, P.star, 0) end
        end
      end
    end
  end
end
-- touffes en "v" dans l'herbe
for cy = 0, H // 7 do
  for cx = 0, W // 7 do
    if hash(cx, cy, 140) < 0.40 then
      local x0 = cx * 7 + math.floor(hash(cx, cy, 141) * 5)
      local y0 = cy * 7 + math.floor(hash(cx, cy, 142) * 5)
      if clsAt(x0, y0) == 3 and clsAt(x0 + 2, y0 + 1) == 3 then
        if isMoss(x0, y0) then
          if hash(cx, cy, 146) < 0.5 then
            local c1 = (hash(cx, cy, 143) < 0.4) and P.mossLt or P.mossDk
            putMoss(x0, y0, c1); putMoss(x0 + 2, y0, c1); putMoss(x0 + 1, y0 + 1, c1)
          end
        else
          local light = hash(cx, cy, 143) < 0.35
          local c1 = light and P.grassLt or P.grassDk
          putGrass(x0, y0, c1); putGrass(x0 + 2, y0, c1); putGrass(x0 + 1, y0 + 1, c1)
          if hash(cx, cy, 144) < 0.3 then putGrass(x0 + 1, y0 - 1, c1) end
        end
      end
    end
  end
end
-- mottes d'herbe haute
for k = 1, 80 do
  local x = math.floor(hash(k, 5, 145) * W)
  local y = math.floor(hash(k, 6, 146) * H)
  if clsAt(x - 4, y) == 3 and clsAt(x + 4, y + 2) == 3 and clsAt(x, y - 6) == 3 and not isMoss(x - 4, y) and not isMoss(x + 4, y) then
    for b = -3, 3 do
      local hgt = 3 - math.abs(b) // 2 + math.floor(hash(k, b, 147) * 2)
      for yy = 0, hgt do
        local col = (yy == hgt) and P.grassLt or ((yy == 0) and P.grassSh or P.grassDk)
        putGrass(x + b, y - yy, col)
      end
    end
  end
end
-- mousse : petits points clairs clairsemes (le "pollen" de la fiche)
for cy = 0, H // 6 do
  for cx = 0, W // 6 do
    if hash(cx, cy, 150) < 0.16 then
      local x0 = cx * 6 + math.floor(hash(cx, cy, 151) * 5)
      local y0 = cy * 6 + math.floor(hash(cx, cy, 152) * 5)
      if isMoss(x0, y0) then
        local c1 = (hash(cx, cy, 153) < 0.45) and P.mossSpeck or P.mossSpeck2
        putMoss(x0, y0, c1)
        if hash(cx, cy, 154) < 0.35 then putMoss(x0 + 1, y0, c1) end
      end
    end
  end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
-- avant-plan 2.5D (cartes/avant.lua) : chaque arbre sous AV.obj
local AV = dofile(debug.getinfo(1, "S").source:gsub("^@", ""):match("^(.*)/[^/]*$") .. "/../avant.lua").new(px, decorCv)
local shadow = {}
local function dput(x, y, col) decorCv:set(x, y, col) end
local function shadowEllipse(cx, cy, rx, ry) px.shadowEllipse(shadow, W, H, cx, cy, rx, ry) end
local function rect(x0, y0, x1, y1, col) decorCv:rect(x0, y0, x1, y1, col) end
local LIGHT = px.light(-0.5, -0.75, 0.75)
local function blobs(ox, oy, list, ramp, lineCol, outCol, texSeed)
  px.blobs(decorCv, ox, oy, list, { ramp = ramp, line = lineCol, outline = outCol, tex = texSeed, light = LIGHT })
end
-- ride d'ecume autour d'un objet pose dans l'eau (sol, seulement sur l'eau)
local function ripple(cx, cy, rx, ry)
  for y = math.floor(cy - ry - 2), math.ceil(cy + ry + 2) do
    for x = math.floor(cx - rx - 2), math.ceil(cx + rx + 2) do
      local d = ((x + 0.5 - cx) / rx) ^ 2 + ((y + 0.5 - cy) / ry) ^ 2
      local c = clsAt(x, y)
      if (c == 5 or c == 1) and d <= 1.0 and d > 0.62 and y >= cy - 1 then
        put(x, y, (hash(x, y, 160) < 0.7) and P.foam or P.foam2, c)
      elseif (c == 5 or c == 1) and d <= 1.35 and d > 1.0 and y >= cy and hash(x, y, 161) < 0.35 then
        put(x, y, P.shWave, c)
      end
    end
  end
end

-- arbres (meme dessin que les Guilis) ------------------------------------
local LEAF = { C("2c6532"), C("3d8a3b"), C("59ab47"), C("8fd26b") }
local LEAF_LINE, LEAF_OUT = C("2a5a2f"), C("1b3d24")
local BARK = { C("3a2417"), C("5e3b22"), C("8a5a34"), C("a8743f") }
local TREE_S = 1.4
local function tree(tx, ty)
  local bx, by = tx * T + 16, ty * T + 29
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
  local s = TREE_S
  local list = {}
  for _, b in ipairs({
    { -4, -18, 8 }, { 7, -16, 8 }, { -12, -7, 9 }, { 12, -7, 9 }, { 0, -8, 14 },
    { -12, 4, 12 }, { 12, 4, 12 }, { 0, 8, 13 },
  }) do list[#list + 1] = { b[1] * s, b[2] * s, b[3] * s } end
  blobs(bx + jitter, by - 44, list, LEAF, LEAF_LINE, LEAF_OUT, 60 + tx)
  for k = 1, 4 do
    local fx = bx + jitter - 14 + math.floor(hash(tx, ty * 5 + k, 52) * 26)
    local fy = by - 62 + math.floor(hash(tx * 3 + k, ty, 53) * 26)
    if decorCv:get(fx, fy) == LEAF[3] and decorCv:get(fx + 1, fy) == LEAF[3] then
      dput(fx, fy, C("f28cb1")); dput(fx + 1, fy, C("d9689a"))
    end
  end
end

-- rochers gris (comme aux Guilis) ------------------------------------------
local STONE = { C("5c5d6e"), C("7f8193"), C("a3a6b5"), C("cdd0d9") }
local STONE_LINE, STONE_OUT = C("555666"), C("2e2f3b")
local function rock(tx, ty, big)
  local bx, by = tx * T + 16, ty * T + 24
  local s = big and 1.45 or 1.3
  shadowEllipse(bx + 5, by + 5, 14 * s, 4.5)
  blobs(bx, by, {
    { 3 * s, -2 * s, 7 * s }, { -5 * s, 0, 8 * s }, { 4 * s, 3 * s, 8 * s },
  }, STONE, STONE_LINE, STONE_OUT, 70 + tx)
  local mx, my = bx - math.floor(4 * s), by - math.floor(7 * s)
  dput(mx, my, C("6cb64a")); dput(mx + 1, my, C("88cb5d")); dput(mx + 1, my - 1, C("88cb5d")); dput(mx + 2, my, C("58a03c"))
end

-- recifs : gros galets de corail rose-gris (les "pas" de la fiche) -------
-- Un par case solide, qui remplit sa case : on lit une barriere, et les
-- trois passages (cases libres de la diagonale) restent bien degages.
local REEF_R = { C("6b4a57"), C("936b79"), C("b88f98"), C("dcb8b8") }
local REEF_LINE, REEF_OUT = C("7a5563"), C("3b2530")
local function reef(tx, ty)
  local bx, by = tx * T + 16, ty * T + 17
  local inWater = lagoon[ty * TW + tx]
  if inWater then ripple(bx + 1, by + 10, 17, 6) else shadowEllipse(bx + 5, by + 10, 16, 5) end
  -- trois formes de galet qui alternent, pour eviter la repetition
  local j = math.floor(hash(tx, ty, 170) * 3) - 1
  local shapes = {
    { { -3 + j, -2, 11 }, { 5, 2, 10 }, { -6, 5, 8 } },
    { { 2 + j, -3, 11 }, { -6, 1, 9 }, { 4, 5, 9 } },
    { { 0 + j, -1, 12 }, { -7, 5, 7 }, { 7, 5, 7 } },
  }
  local sh = shapes[1 + math.floor(hash(tx, ty, 174) * 3)]
  blobs(bx, by, sh, REEF_R, REEF_LINE, REEF_OUT, 170 + tx)
  -- quelques points de corail pale sur le haut eclaire
  for k = 1, 3 do
    local fx = bx - 9 + math.floor(hash(tx, ty * 3 + k, 171) * 14)
    local fy = by - 10 + math.floor(hash(tx * 5 + k, ty, 172) * 9)
    local v = decorCv:get(fx, fy)
    if v == REEF_R[3] or v == REEF_R[4] then dput(fx, fy, C("f2dcd6")) end
  end
  if inWater then
    -- ligne d'eau : le bas du galet est mouille
    for x = bx - 20, bx + 20 do
      for y = by + 7, by + 16 do
        local v = decorCv:get(x, y)
        if v and v ~= REEF_OUT and y >= by + 9 + math.floor(hash(x, 7, 173) * 2) then
          dput(x, y, (v == REEF_R[4] or v == REEF_R[3]) and REEF_R[2] or REEF_R[1])
        end
      end
    end
  end
end

-- ponton et bateau (comme aux Guilis, colonne 4) ---------------------------
local PX = 4
local function pontoon()
  local px0, px1 = PX * T + 3, (PX + 1) * T - 4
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
  for x = px0 - 1, px1 + 1 do dput(x, y0 - 1, PL_OUT) end
  for y = y0 + 2, y1, 6 do dput(px0 + 3, y, PL_DK); dput(px1 - 3, y, PL_DK) end
  for py = y0 + 10, y1, 32 do
    for _, x in ipairs({ px0 - 3, px1 + 1 }) do
      rect(x, py, x + 2, py + 7, C("5e3b22")); rect(x, py, x, py + 7, C("8a5a34"))
      for yy = py - 1, py + 8 do dput(x - 1, yy, PL_OUT); dput(x + 3, yy, PL_OUT) end
      rect(x - 1, py - 1, x + 3, py - 1, PL_OUT); rect(x - 1, py + 8, x + 3, py + 8, PL_OUT)
    end
  end
end
local function boat()
  local cx, cy = PX * T + 16, 23 * T + 15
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
  for k = 0, 5 do dput(cx + 14 - k // 2, cy - 8 - k, C("d8c08a")) end
end

-- fleurs (bouquets aux emplacements de la fiche) ---------------------------
local PETALS = { { C("f28cb1"), C("d9689a") }, { C("fbf7f0"), C("d8d2e6") }, { C("f6d34a"), C("d9a92c") },
                 { C("b98ce0"), C("9068c0") }, { C("f5a04a"), C("d97f2e") }, { C("8fb5f5"), C("6a8fd8") } }
local function flower(x, y, p)
  local c = PETALS[p]
  dput(x - 2, y + 2, C("4a8a33")); dput(x - 1, y + 2, C("58a03c")); dput(x + 1, y + 2, C("58a03c")); dput(x + 2, y + 2, C("4a8a33"))
  dput(x, y + 2, C("3f7a2d"))
  dput(x - 1, y - 1, c[1]); dput(x, y - 1, c[1]); dput(x + 1, y - 1, c[2])
  dput(x - 1, y, c[1]); dput(x + 1, y, c[2])
  dput(x - 1, y + 1, c[2]); dput(x, y + 1, c[2]); dput(x + 1, y + 1, c[2])
  dput(x, y, (p == 3) and C("c96a2a") or C("f6d34a"))
end
-- (x, y, couleur dominante) relevés sur la fiche (coordonnees fiche / 1,5)
local BOUQUETS = { { 683, 176, 1 }, { 735, 184, 2 }, { 282, 356, 6 }, { 207, 498, 1 }, { 328, 580, 5 },
                   { 848, 530, 2 }, { 928, 572, 6 }, { 548, 300, 4 }, { 420, 640, 3 } }
for b, f in ipairs(BOUQUETS) do
  local n = 5 + math.floor(hash(b, 1, 180) * 3)
  for k = 1, n do
    local fx = f[1] - 11 + math.floor(hash(b * 7 + k, 2, 181) * 22)
    local fy = f[2] - 7 + math.floor(hash(b, k * 7 + 3, 182) * 14)
    local q = (hash(b + k, 4, 183) < 0.3) and (1 + math.floor(hash(b, k + 5, 184) * #PETALS)) or f[3]
    if clsAt(fx, fy) == 3 and not isMoss(fx, fy) then flower(fx, fy, q) end
  end
end

-- jardin de mousse : fougeres basses, petites fleurs, loin des plants de
-- cassonade (dessines par le jeu) --------------------------------------------
local SUGAR = { { 880, 176 }, { 976, 240 }, { 944, 144 }, { 912, 304 }, { 1072, 272 } }
local FERN = { C("2f6b34"), C("4f9a3f"), C("7cc052"), C("a7d65e") }
local FERN_SH = C("214e28")   -- ombre de la plante sur la mousse
local function farFromSugar(x, y, d)
  for _, s in ipairs(SUGAR) do if (x - s[1]) ^ 2 + (y - s[2]) ^ 2 < d * d then return false end end
  return true
end
-- fougere a plat : 5 frondes qui rayonnent, folioles alternees, eclairees
-- en haut a gauche ; aucun contour : ca reste du sol, pas un obstacle
local function fern(x, y, seed)
  -- frondes arquees (elles retombent un peu), les plus hautes d'abord pour
  -- que celles de devant les recouvrent
  -- 5 frondes plumeuses en eventail : nervure sombre, folioles en plume
  -- (longues au milieu, courtes a la base et a la pointe), cote gauche
  -- eclaire ; les frondes de cote d'abord, celle du milieu devant
  local angs = { -150, -30, -122, -58, -92 }
  local pts = {}
  for k, a0 in ipairs(angs) do
    local a = math.rad(a0 + (hash(seed, k, 190) - 0.5) * 12)
    local len = ((k <= 2) and 14 or ((k == 5) and 21 or 18)) + math.floor(hash(seed, k, 191) * 3)
    local ux, uy = math.cos(a), math.sin(a)
    -- cote "plus" (normale (-uy, ux)) tourne vers la lumiere (haut-gauche) ?
    local plusLit = (-uy) * (-0.5) + ux * (-0.75) > 0
    for yy = math.floor(y - len - 5), math.ceil(y + 6) do
      for xx = math.floor(x - len - 5), math.ceil(x + len + 5) do
        local vx, vy = xx + 0.5 - x, yy + 0.5 - y
        local t = vx * ux + vy * uy
        local d = -vx * uy + vy * ux
        if t >= 0 and t <= len then
          local w = 3.6 * math.sin(math.pi * t / len) ^ 0.7
          if math.floor(t) % 3 == 2 then w = w - 1 end        -- dentelure des folioles
          local ad = math.abs(d)
          if ad <= w or ad < 0.6 then
            local lit = (d > 0) == plusLit
            local col
            if ad < 0.6 then col = (t < 3) and FERN[1] or FERN[2]
            elseif lit then col = (ad > w - 1.3) and FERN[4] or FERN[3]
            else col = (ad > w - 1.3) and FERN[1] or FERN[2] end
            pts[#pts + 1] = { xx, yy, col }
          end
        end
      end
    end
  end
  -- ombre douce sous la plante (sol assombri), puis la plante
  for _, p in ipairs(pts) do
    if not decorCv:get(p[1] + 1, p[2] + 1) then dput(p[1] + 1, p[2] + 1, FERN_SH) end
  end
  for _, p in ipairs(pts) do dput(p[1], p[2], p[3]) end
  dput(x, y, FERN[1]); dput(x + 1, y, FERN[1])
end
local ferns = {}
for k = 1, 400 do
  if #ferns >= 9 then break end
  local x = 845 + math.floor(hash(k, 1, 192) * 250)
  local y = 105 + math.floor(hash(k, 2, 193) * 250)
  local ok = isMoss(x - 18, y - 20) and isMoss(x + 18, y - 20) and isMoss(x, y + 7) and isMoss(x - 18, y + 5) and isMoss(x + 18, y + 5)
  ok = ok and farFromSugar(x, y, 42)
  for _, f in ipairs(ferns) do if (x - f[1]) ^ 2 + (y - f[2]) ^ 2 < 38 * 38 then ok = false end end
  if ok then ferns[#ferns + 1] = { x, y } end
end
-- petites fleurs dans la mousse (roses et bleues, comme la fiche)
local mossFlowers = {}
for k = 1, 600 do
  if #mossFlowers >= 10 then break end
  local x = 840 + math.floor(hash(k, 3, 194) * 260)
  local y = 100 + math.floor(hash(k, 4, 195) * 270)
  local ok = isMoss(x - 3, y - 3) and isMoss(x + 3, y + 3) and farFromSugar(x, y, 26)
  for _, f in ipairs(ferns) do if (x - f[1]) ^ 2 + (y - f[2]) ^ 2 < 18 * 18 then ok = false end end
  for _, f in ipairs(mossFlowers) do if (x - f[1]) ^ 2 + (y - f[2]) ^ 2 < 34 * 34 then ok = false end end
  if ok then mossFlowers[#mossFlowers + 1] = { x, y, (hash(k, 5, 196) < 0.55) and 1 or 6 } end
end

-- nenuphars et petites feuilles dans la lagune (a plat : praticable) ------
local LILY = { C("2f7a3a"), C("4c9a45"), C("6fbb55"), C("98d474") }
local function lily(cx, cy, rx, ry, withFlower, seed)
  for y = cy - ry - 1, cy + ry + 1 do
    for x = cx - rx - 1, cx + rx + 1 do
      local d = ((x + 0.5 - cx) / rx) ^ 2 + ((y + 0.5 - cy) / ry) ^ 2
      local notch = (x >= cx) and (x - cx) <= (y - cy + 1) * 1.3 and y >= cy - 1 and y <= cy
      if d <= 1 and not notch then
        local col = LILY[2]
        if d > 0.55 and (y > cy or x > cx + rx * 0.3) then col = LILY[1]
        elseif (x + 0.5 - cx) < -rx * 0.2 and (y + 0.5 - cy) < 0 then col = LILY[3] end
        dput(x, y, col)
      end
    end
  end
  dput(cx - math.floor(rx * 0.5), cy - 1, LILY[4])
  if withFlower then
    local fx, fy = cx - 1, cy - 2
    local PK, PK2, PK3 = C("f6b3c8"), C("e27fa3"), C("fbe0e8")
    dput(fx - 1, fy, PK2); dput(fx, fy - 1, PK3); dput(fx + 1, fy, PK2); dput(fx, fy + 1, PK2)
    dput(fx - 2, fy - 1, PK); dput(fx + 2, fy - 1, PK2); dput(fx - 1, fy - 2, PK3); dput(fx + 1, fy - 2, PK)
    dput(fx, fy, C("f6d34a"))
  end
  ripple(cx, cy + 1, rx + 3, ry + 2)
end

-- coquillages et galets sur le sable --------------------------------------
local SHELL = { C("f8e3d0"), C("e7b9a0"), C("c98f78") }
for k = 1, 70 do
  local x = math.floor(hash(k, 1, 200) * W)
  local y = math.floor(hash(k, 2, 201) * H)
  if clsAt(x, y) == 2 and clsAt(x + 5, y + 4) == 2 and clsAt(x - 2, y - 2) == 2 then
    if hash(k, 3, 202) < 0.45 then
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
lily(587, 367, 9, 5, true, 1)
lily(606, 378, 5, 3, false, 2)
lily(747, 468, 9, 5, true, 3)
lily(462, 520, 6, 3, false, 4)
lily(700, 598, 5, 3, false, 5)
for _, f in ipairs(ferns) do fern(f[1], f[2], f[1] + f[2]) end
for m, f in ipairs(mossFlowers) do
  -- petite touffe de 3 a 4 fleurs
  local n = 3 + math.floor(hash(m, 1, 197) * 2)
  for k = 1, n do
    local fx = f[1] - 5 + math.floor(hash(m * 5 + k, 2, 198) * 10)
    local fy = f[2] - 3 + math.floor(hash(m, k * 5, 199) * 7)
    if isMoss(fx - 2, fy) and isMoss(fx + 2, fy + 2) then flower(fx, fy, f[3]) end
  end
end
pontoon()
local objs = {}
for k, p in ipairs(TREES) do objs[#objs + 1] = { y = p[2] * T + 29, f = function() AV.obj("arbre" .. k, (p[2] + 1) * T, function() tree(p[1], p[2]) end) end } end
for k, p in ipairs(ROCKS) do objs[#objs + 1] = { y = p[2] * T + 24, f = function() rock(p[1], p[2], k % 2 == 1) end } end
for _, p in ipairs(REEFS) do objs[#objs + 1] = { y = p[2] * T + 27, f = function() reef(p[1], p[2]) end } end
objs[#objs + 1] = { y = 23 * T + 20, f = boat }
table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end

-- ombres portees sur le sol
local solCv = px.canvas(W, H)
solCv.p = sol
px.applyShadow(solCv, shadow, SHADE)

-- controle 2 : l'eau profonde peinte suit ses cases (marge de 6 px pour le
-- bruit des rivages), et chaque case solide porte son objet
do
  local M = 6
  local errs = {}
  for ty = 0, TH - 1 do
    for tx = 0, TW - 1 do
      local deep = tiles[ty * TW + tx] == Water
      local bad = 0
      for y = ty * T + M, ty * T + T - 1 - M do
        for x = tx * T + M, tx * T + T - 1 - M do
          if (cls[y * W + x] == 0) ~= deep then bad = bad + 1 end
        end
      end
      if bad > 0 then errs[#errs + 1] = string.format("(%d,%d) %s : %d px", tx, ty, deep and "eau profonde non peinte" or "eau profonde peinte sur case praticable", bad) end
      local t = tiles[ty * TW + tx]
      if t == Tree or t == Rock or t == Reef then
        local cy = (t == Tree) and ty * T + 20 or ty * T + 18
        if not decorCv:get(tx * T + 16, cy) then errs[#errs + 1] = string.format("(%d,%d) case solide sans objet", tx, ty) end
      end
    end
  end
  if #errs > 0 then error("carte non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
  print("[ok] eau profonde et obstacles alignes sur la grille")
end

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_dodo", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})
-- avant-plan : aucune porte ni prop pose par le moteur sous une cime
AV.export(out, "map_dodo_avant", { map = "dodo", fond = out .. "/map_dodo.png" })
local prev = app.params.preview or out
px.zoom(prev .. "/map_dodo_lagon_nord_x3.png", flat, 3, 380, 190, 320, 220)
px.zoom(prev .. "/map_dodo_lagon_sud_x3.png", flat, 3, 580, 420, 300, 260)
px.zoom(prev .. "/map_dodo_jardin_x3.png", flat, 3, 820, 70, 320, 320)
px.zoom(prev .. "/map_dodo_ponton_x3.png", flat, 3, 30, 540, 280, 292)
px.zoom(prev .. "/map_dodo_rochers_x3.png", flat, 3, 230, 50, 220, 200)
px.zoom(prev .. "/map_dodo_bord_ouest_x3.png", flat, 3, 0, 180, 260, 300)

local counts, ncol = {}, 0
for y = 0, H - 1 do for x = 0, W - 1 do local v = flat:getPixel(x, y); if not counts[v] then counts[v] = true; ncol = ncol + 1 end end end
print(string.format("[ok] map_dodo : %dx%d, %d couleurs, 2 calques (sol, decor)", W, H, ncol))
end)
