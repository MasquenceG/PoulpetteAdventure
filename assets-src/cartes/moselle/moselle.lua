-- @livrable
-- Est de la Moselle frontaliere (derniere carte du jeu) : carte peinte
-- `map_moselle`, 2304x1664, 1 pixel = 1 unite monde (72x52 cases de 32).
--
--   .\assets-src\build.ps1 -Filtre moselle\moselle
--   (ou : .\ase.ps1 lua assets-src\cartes\moselle\moselle.lua --out assets-src\cartes\moselle\build)
--
-- « Le pays qu'on merite apres tout ce voyage » (brief de decor n°2 du
-- narrative-designer, §3 : X01..X32, quatre oeufs) : prairie doree de 17 h,
-- riviere claire peu profonde, vergers, dix maisons voisines toutes
-- differentes (sans porte ni ecriture), et LA maison de chatChoux et
-- Choupisson, creme a volets turquoise, cinq fenetres allumees, deux voitures
-- devant. Lumiere en haut a gauche, ombres en bas a droite.
--
-- Grille recalculee comme Moselle.ts (memes formules : riviere, chemins, pont,
-- maisons, haie, 260 fleurs, 70 arbres), comparee case par case a
-- grille_moselle.json (export du jeu :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts moselle > assets-src/cartes/moselle/grille_moselle.json"
-- a refaire si Moselle.ts change). Controle au pixel : chaque case solide a
-- son objet en son centre, l'eau suit ses cases (a 6 px pres), les points
-- d'arrivee, la case du bus et les appuis des voitures sont degages, aucune
-- teinte reservee (#4a5a78 de l'arret de bus, tuiles de repli, PNJ).
--
-- Decisions de l'utilisateur (09/10/2026) : maisons voisines SANS porte,
-- potager invisible depuis l'exterieur, portillon ferme au bout du chemin,
-- eau claire bleu-vert naturelle, aucune case solide ajoutee.
--
-- Sorties : map_moselle.png (le fond) et l'avant-plan 2.5D
-- map_moselle_avant.png + .json (cartes/avant.lua : houppiers, toits, facades
-- et haut des voitures au-dessus de yb - 32), copies a la main dans
-- public/assets/.

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local src = debug.getinfo(1, "S").source:gsub("^@", "")
local DIR = src:match("^(.*)/[^/]*$")
local hash, vnoise, C = px.hash, px.vnoise, px.hex
local pc = px.pc

local T, TW, TH = 32, 72, 52
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille (Moselle.ts)
local Tile = { Grass = 2, Flower = 3, House = 4, Shallow = 15, Tree = 18, Hedge = 19, BrickWall = 67, OchreWall = 75,
  DoorMoselle = 84, HouseMoselle = 86, DirtPath = 92, CarGrey = 93, CarAnthracite = 94, Bridge = 102 }
local SOLID = { [4] = true, [18] = true, [19] = true, [67] = true, [75] = true, [86] = true, [93] = true, [94] = true }
local tiles = {}
local function tget(x, y) if x < 0 or y < 0 or x >= TW or y >= TH then return nil end return tiles[y * TW + x] end
local function tset(x, y, t) tiles[y * TW + x] = t end
local function fillRect(x0, y0, x1, y1, t) for y = y0, y1 do for x = x0, x1 do tset(x, y, t) end end end
local function fillGrass(x0, y0, x1, y1, t) for y = y0, y1 do for x = x0, x1 do if tget(x, y) == Tile.Grass then tset(x, y, t) end end end end
local function jsround(v) return math.floor(v + 0.5) end

local HOUSE = { x0 = 44, y0 = 16, x1 = 56, y1 = 26 }
local DOOR = { tx = 50, ty = 26 }
local DECOR = {
  { x0 = 12, y0 = 8, x1 = 19, y1 = 14 }, { x0 = 22, y0 = 8, x1 = 28, y1 = 13 }, { x0 = 12, y0 = 16, x1 = 18, y1 = 21 },
  { x0 = 24, y0 = 31, x1 = 30, y1 = 37 }, { x0 = 12, y0 = 36, x1 = 19, y1 = 41 }, { x0 = 44, y0 = 4, x1 = 52, y1 = 10 },
  { x0 = 60, y0 = 8, x1 = 68, y1 = 14 }, { x0 = 60, y0 = 16, x1 = 68, y1 = 22 }, { x0 = 60, y0 = 34, x1 = 67, y1 = 40 },
  { x0 = 44, y0 = 38, x1 = 52, y1 = 44 },
}
local DECOR_WALLS = { Tile.House, Tile.OchreWall, Tile.BrickWall }
local CARS = { { id = "captur", tile = Tile.CarGrey, tx = 46, ty = 29, w = 2 }, { id = "p208", tile = Tile.CarAnthracite, tx = 53, ty = 29, w = 2 } }
local BRIDGE = { x0 = 30, y0 = 26, x1 = 33, y1 = 27 }
local BUS = { x = 8, y = 42 }
local trees = {}
do
  fillRect(0, 0, TW - 1, TH - 1, Tile.Grass)
  for y = 1, TH - 2 do
    local cx = 35 + jsround(3 * math.sin(y / 5.5))
    fillRect(cx - 2, y, cx + 1, y, Tile.Shallow)
  end
  fillGrass(2, 26, 43, 27, Tile.DirtPath)
  fillGrass(43, 27, 57, 30, Tile.DirtPath)
  fillGrass(7, 28, 8, BUS.y, Tile.DirtPath)
  for y = BRIDGE.y0, BRIDGE.y1 do for x = BRIDGE.x0, BRIDGE.x1 do tset(x, y, Tile.Bridge) end end
  fillRect(HOUSE.x0, HOUSE.y0, HOUSE.x1, HOUSE.y1, Tile.HouseMoselle)
  tset(DOOR.tx, DOOR.ty, Tile.DoorMoselle)
  for _, car in ipairs(CARS) do fillRect(car.tx, car.ty, car.tx + car.w - 1, car.ty, car.tile) end
  for i, b in ipairs(DECOR) do fillRect(b.x0, b.y0, b.x1, b.y1, DECOR_WALLS[(i - 1) % 3 + 1]) end
  for x = 0, TW - 1 do tset(x, 0, Tile.Hedge); tset(x, TH - 1, Tile.Hedge) end
  for y = 0, TH - 1 do tset(0, y, Tile.Hedge); tset(TW - 1, y, Tile.Hedge) end
  for i = 0, 259 do
    local x, y = 1 + (i * 73) % 70, 1 + (i * 151) % 50
    if tget(x, y) == Tile.Grass then tset(x, y, Tile.Flower) end
  end
  local function isTreeSpot(x, y)
    local t = tget(x, y)
    if t ~= Tile.Grass and t ~= Tile.Flower then return false end
    for dy = -2, 2 do for dx = -2, 2 do
      local n = tget(x + dx, y + dy)
      if n == Tile.DirtPath or n == Tile.Tree or n == 14 or n == Tile.DoorMoselle then return false end
      if math.abs(dx) <= 1 and math.abs(dy) <= 1 and (dx ~= 0 or dy ~= 0) and n ~= Tile.Grass and n ~= Tile.Flower and n ~= Tile.Shallow then return false end
    end end
    return true
  end
  for i = 0, 399 do
    if #trees >= 70 then break end
    local x, y = 2 + (i * 53 + 7) % 68, 2 + (i * 97 + 11) % 48
    if isTreeSpot(x, y) then tset(x, y, Tile.Tree); trees[#trees + 1] = { x, y } end
  end
end
-- controle 1 : identique au jeu
do
  local path = app.params.grille or (DIR .. "/grille_moselle.json")
  local f = io.open(path, "r") or error("grille illisible : " .. path, 0)
  local txt = f:read("a"); f:close()
  local list = txt:match('"tiles":%[([%d,]+)%]') or error("grille : pas de tiles", 0)
  local i, ecarts = 0, {}
  for v in list:gmatch("%d+") do
    if tiles[i] ~= tonumber(v) then ecarts[#ecarts + 1] = string.format("(%d,%d) jeu=%s script=%s", i % TW, i // TW, v, tostring(tiles[i])) end
    i = i + 1
  end
  if i ~= TW * TH or #ecarts > 0 then error("grille differente du jeu : " .. table.concat(ecarts, " ; ", 1, math.min(#ecarts, 12)), 0) end
  print(string.format("[ok] grille identique au jeu (%d cases, %d arbres)", i, #trees))
end
local function tileAt(px_, py_) return tget(px_ // T, py_ // T) end

-- ------------------------------------------------------------------ palette
local LINE, OUT = C("33262a"), C("2a1c24")
local GR = { C("3c7044"), C("4a8648"), C("5c9c4c"), C("74b252"), C("98c85e"), C("b4d46e") }   -- ombre bleutee -> crete doree
local HEDGE = { C("1f4428"), C("2b5a31"), C("3a733b"), C("52914a"), C("74b05c") }
local WATER = { C("2e8a8a"), C("3fa39c"), C("5abbb0"), C("86d2c4"), C("c4ece2") }    -- eau claire bleu-vert (jamais #4a90d9)
local SAND = { C("c8aa74"), C("dcc290"), C("eadbb0") }
local PEB = { C("8e8a80"), C("b0aca0"), C("d0ccc0") }
local EARTH = { C("8e6a42"), C("ae8a5c"), C("c6a476"), C("d8bc92") }                -- chemin (jamais #c9a878)
local GRAVEL = { C("b8ad98"), C("cfc6b2"), C("e2dccc") }
local PLANK = { C("6e4626"), C("8e5e34"), C("ae7a46"), C("c8965c") }                -- pont (jamais #a8763e)
local LEAF = { C("2a5a2a"), C("3a7a36"), C("58a048"), C("86c464") }
local FL = {
  daisy = { C("f6f2e6"), C("f2c84a") }, poppy = { C("d8402e"), C("2a1c24") }, cornflower = { C("4a6ad0"), C("7a9ae8") },
  buttercup = { C("f2cc3a"), C("fbe68a") }, lavender = { C("7a62b0"), C("9a84d0") }, clover = { C("e6a8c8"), C("f6d0e0") },
}
local FORBID = {}
for _, h in ipairs({ "5aa84e", "6cb85e", "4a90d9", "c9a878", "eadfc2", "6a4a2e", "4a7a3a", "2f6b34", "8e9296", "3b3f44", "a8763e",
  "8a5a33", "d9a24e", "9a4e3c", "4a5a78", "c77dba", "4a8fb8", "f08a3c", "ffb36e", "d66c2c", "3fb3c4", "d6a66c", "8a5c34", "f1d9b4", "c3d1db", "e89a32" }) do FORBID[C(h)] = h end

-- ------------------------------------------------------------------ toiles
local sol = {}
local decor = px.canvas(W, H)
local owner = {}
local cur = "decor"
local function S(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then sol[y * W + x] = c end end
local function dput(x, y, c)
  x, y = math.floor(x), math.floor(y)
  if x < 0 or y < 0 or x >= W or y >= H or not c then return end
  decor:set(x, y, c); owner[y * W + x] = cur      -- set : crochet de l'avant-plan
end
-- avant-plan 2.5D (cartes/avant.lua) : arbres, maisons et voitures sous AV.obj
local AV = dofile(DIR .. "/../avant.lua").new(px, decor)
local shadow, shadow2, sun = {}, {}, {}
local function shade(mask, x0, y0, x1, y1) for y = y0, y1 do for x = x0, x1 do if x >= 0 and y >= 0 and x < W and y < H then mask[y * W + x] = true end end end end
local function ellMask(mask, cx, cy, rx, ry) px.shadowEllipse(mask, W, H, cx, cy, rx, ry) end

-- ================================================================== SOL
-- herbe : grandes plages calmes a bords nets, cretes dorees, touffes ; grandes
-- clairieres fleuries (une espece dominante) pour casser l'uniformite
local MEADOW_SP = { "daisy", "poppy", "buttercup", "cornflower", "clover", "lavender" }
local function grass(x, y)
  local v = vnoise(x, y, 190, 7101)
  local cc = (v < 0.22) and GR[2] or ((v < 0.64) and GR[3] or GR[4])
  if cc == GR[4] and vnoise(x, y + 900, 90, 7102) > 0.7 then cc = GR[5] end
  if cc == GR[5] and vnoise(x + 400, y, 40, 7103) > 0.8 then cc = GR[6] end
  local gx, gy = x // 9, y // 9
  if hash(gx, gy, 7104) < 0.4 then
    local tx, ty = gx * 9 + math.floor(hash(gx, gy, 7105) * 6), gy * 9 + math.floor(hash(gx, gy, 7106) * 6)
    local dx, dy = x - tx, y - ty
    if (dy == 0 and (dx == 0 or dx == 2)) or (dy == 1 and dx == 1) then cc = (cc == GR[2]) and GR[1] or GR[2] end
  end
  return cc
end
for y = 0, H - 1 do for x = 0, W - 1 do sol[y * W + x] = grass(x, y) end end
local function flower(x, y, sp, onSol)
  local F = FL[sp]
  local put = onSol and S or dput
  if sp == "lavender" then put(x, y - 1, F[1]); put(x, y, F[1]); put(x, y + 1, F[2]); put(x + 1, y, F[1]); return end
  put(x, y - 1, F[1]); put(x - 1, y, F[1]); put(x + 1, y, F[1]); put(x, y + 1, F[1]); put(x, y, F[2])
end
-- clairieres fleuries (sol), plus denses au centre
for gy = 0, H // 6 do for gx = 0, W // 6 do
  local x, y = gx * 6 + math.floor(hash(gx, gy, 7110) * 4), gy * 6 + math.floor(hash(gx, gy, 7111) * 4)
  local m = vnoise(x, y, 260, 7112)
  local t = tileAt(x, y)
  if m > 0.7 and (t == Tile.Grass or t == Tile.Flower) and hash(gx, gy, 7113) < (m - 0.7) * 2.2 then
    local sp = MEADOW_SP[1 + math.floor(vnoise(x, y, 400, 7114) * 5.99)]
    if hash(gx, gy, 7115) < 0.25 then sp = "daisy" end
    flower(x, y, sp, true)
  end
end end
-- les 260 cases de fleur du jeu : un bouquet de 4 a 7 fleurs sur leurs feuilles
for ty = 0, TH - 1 do for tx = 0, TW - 1 do
  if tget(tx, ty) == Tile.Flower then
    local k = ty * TW + tx
    local sp = MEADOW_SP[1 + math.floor(hash(tx, ty, 7120) * 6)]
    local cx, cy = tx * T + 8 + math.floor(hash(tx, ty, 7121) * 16), ty * T + 8 + math.floor(hash(tx, ty, 7122) * 16)
    for j = 0, 8 do S(cx - 5 + math.floor(hash(j, k, 7123) * 11), cy - 3 + math.floor(hash(j, k, 7124) * 7), (j % 2 == 0) and LEAF[2] or LEAF[3]) end
    for j = 0, 3 + k % 4 do flower(cx - 5 + math.floor(hash(j, k, 7125) * 11), cy - 3 + math.floor(hash(j, k, 7126) * 7), sp, true) end
  end
end end

-- riviere : champ « eau oui/non » interpole entre les centres des cases puis
-- resserre autour de la frontiere (METIER : jamais de bilineaire simple) ;
-- trois tons de profondeur sans bleu profond, lit de sable visible, reflets
-- dores, rives de sable et de galets
local function isWaterTile(tx, ty)
  local t = tget(tx, ty)
  if t == nil then
    -- au-dela du bord, la riviere continue sous la haie
    return tx >= 34 and tx <= 37
  end
  if t == Tile.Hedge then return tx >= 34 and tx <= 37 and (ty == 0 or ty == TH - 1) and tget(tx, (ty == 0) and 1 or TH - 2) == Tile.Shallow end
  return t == Tile.Shallow or t == Tile.Bridge
end
local wfield = {}
local function wf(x, y)
  local fx, fy = (x + 0.5) / T - 0.5, (y + 0.5) / T - 0.5
  local x0, y0 = math.floor(fx), math.floor(fy)
  local ax, ay = fx - x0, fy - y0
  local function v(tx, ty) return isWaterTile(tx, ty) and 1 or 0 end
  local f = v(x0, y0) * (1 - ax) * (1 - ay) + v(x0 + 1, y0) * ax * (1 - ay) + v(x0, y0 + 1) * (1 - ax) * ay + v(x0 + 1, y0 + 1) * ax * ay
  return f
end
local water = {}
for y = 0, H - 1 do
  for x = 960, 1279 do
    local f = wf(x, y)
    local a = (f - 0.5) * 2.5 + 0.5 + (vnoise(x, y, 17, 7130) - 0.5) * 0.12
    local i = y * W + x
    wfield[i] = f
    local near = false
    for _, dd in ipairs({ { 0, 0 }, { 6, 0 }, { -6, 0 }, { 0, 6 }, { 0, -6 }, { 4, 4 }, { -4, 4 }, { 4, -4 }, { -4, -4 } }) do
      if isWaterTile((x + dd[1]) // T, (y + dd[2]) // T) then near = true; break end
    end
    if a > 0.5 and not near then a = 0.45 end
    if a > 0.5 then
      water[i] = true
      local cc = (f > 0.97) and WATER[2] or ((f > 0.82) and WATER[3] or WATER[4])
      if vnoise(x, y, 24, 7131) > 0.68 and cc == WATER[2] then cc = WATER[3] end           -- lit de sable plus clair
      if hash(x // 3, y, 7132) < 0.004 then cc = WATER[5] end                              -- reflets
      if (x + y * 3) % 47 == 0 and f > 0.9 and hash(x, y, 7133) < 0.5 then cc = WATER[1] end
      S(x, y, cc)
    elseif a > 0.28 then
      S(x, y, (a > 0.4) and SAND[2] or ((hash(x, y, 7134) < 0.15) and PEB[2] or SAND[3]))
    elseif a > 0.2 and hash(x, y, 7135) < 0.5 then
      S(x, y, SAND[1])
    end
  end
end
-- vaguelettes : tirets clairs de 3 a 5 px, clairsemes
for gy = 0, H // 14 do for gx = 960 // 16, 1279 // 16 do
  local x, y = gx * 16 + math.floor(hash(gx, gy, 7140) * 10), gy * 14 + math.floor(hash(gx, gy, 7141) * 8)
  if water[y * W + x] and water[y * W + x + 5] and hash(gx, gy, 7142) < 0.45 then
    for k = 0, 2 + math.floor(hash(gx, gy, 7143) * 3) do S(x + k, y, WATER[4]) end
  end
end end

-- chemins : terre battue chaude, deux ornieres, herbe au milieu, galets en bordure
local function pathCol(x, y, axisY0, axisY1, vertical)
  local u = vertical and x or y
  local w = axisY1 - axisY0
  local t = (u - axisY0) / w
  local cc = EARTH[3]
  local r = hash(x, y, 7150)
  if r < 0.07 then cc = EARTH[2] elseif r < 0.11 then cc = EARTH[4] elseif r < 0.115 then cc = GRAVEL[2] end
  if math.abs(t - 0.28) < 0.04 or math.abs(t - 0.72) < 0.04 then cc = EARTH[2] end     -- ornieres
  if math.abs(t - 0.5) < 0.07 and hash(x // 5, y // 4, 7151) < 0.4 then cc = (hash(x, y, 7152) < 0.5) and GR[3] or GR[4] end
  return cc
end
for ty = 0, TH - 1 do for tx = 0, TW - 1 do
  if tget(tx, ty) == Tile.DirtPath or tget(tx, ty) == Tile.CarGrey or tget(tx, ty) == Tile.CarAnthracite then
    local main = (ty == 26 or ty == 27) and tx <= 43
    local cour = (tx >= 43 and ty >= 27 and ty <= 30) and not main
    local busPath = (tx == 7 or tx == 8) and ty >= 28
    for y = ty * T, ty * T + T - 1 do for x = tx * T, tx * T + T - 1 do
      if main then S(x, y, pathCol(x, y, 832, 895, false))
      elseif busPath then
        -- X18 dalles de pierre claire posees dans l'herbe fleurie
        local row = (y - 896) // 30
        local sy = (y - 896) % 30
        local sx = x - 224 - math.floor(hash(row, 1, 7162) * 16)
        local w2 = 20 + math.floor(hash(row, 2, 7163) * 14)
        local h2 = 14 + math.floor(hash(row, 3, 7164) * 8)
        local dxs, dys = (sx - 14 - w2 / 2) / (w2 / 2), (sy - 4 - h2 / 2) / (h2 / 2)
        if dxs * dxs + dys * dys * 0.9 < 1 then
          local e = (dxs * dxs + dys * dys * 0.9 > 0.7) and 0 or 1
          S(x, y, (e == 0) and PEB[1] or ((sy <= 6 or sx <= 16) and PEB[3] or PEB[2]))
        end
      elseif cour then
        -- X19 cour : gravier clair, paves de gres, joints d'herbe ; allee centrale de grandes dalles
        local r0 = hash(x, y, 7160)
        local cc = (r0 < 0.08) and GRAVEL[1] or ((r0 < 0.16) and GRAVEL[3] or GRAVEL[2])
        if x >= 1576 and x <= 1655 then
          local u, v = (x - 1576) % 40, (y - 864) % 26
          cc = (u == 0 or v == 0) and GR[3] or ((u <= 2 or v <= 2) and SAND[3] or SAND[2])
        elseif ((x // 12) + (y // 12)) % 5 == 0 and (x % 12 > 0) and (y % 12 > 0) then
          cc = SAND[2]
        end
        S(x, y, cc)
      end
    end end
  end
end end
-- bord herbu irregulier du chemin principal, bordure de galets et petales (X01, X32)
for x = 64, 1407 do
  for _, ey in ipairs({ 832, 895 }) do
    local dy = (ey == 832) and 1 or -1
    local k = math.floor(vnoise(x, ey, 9, 7170) * 4)
    for j = 0, k - 1 do if not water[(ey + dy * j) * W + x] and tileAt(x, ey + dy * j) == Tile.DirtPath then S(x, ey + dy * j, GR[3]) end end
    if hash(x, ey, 7171) < 0.06 and tileAt(x, ey - dy * 2) ~= Tile.DirtPath and not water[(ey - dy * 2) * W + x] then S(x, ey - dy * 2, PEB[3]); S(x + 1, ey - dy * 2, PEB[2]) end
  end
  if hash(x, 1, 7172) < 0.02 then S(x, 838 + math.floor(hash(x, 2, 7173) * 52), (hash(x, 3, 7174) < 0.5) and C("f2a8b8") or C("f6e6ea")) end
end
-- carte postale de l'arrivee (§3.10) : massif de coquelicots au premier plan
-- nord, bleuets et marguerites au sud du chemin, a l'ecart de l'arrivee (6, 26)
for _, m in ipairs({ { 300, 790, 70, 26, "poppy" }, { 470, 780, 50, 22, "daisy" }, { 120, 930, 46, 18, "cornflower" } }) do
  for gy = m[2] - m[4], m[2] + m[4], 4 do for gx = m[1] - m[3], m[1] + m[3], 4 do
    local x, y = gx + math.floor(hash(gx, gy, 7190) * 3), gy + math.floor(hash(gx, gy, 7191) * 3)
    local r = ((x - m[1]) / m[3]) ^ 2 + ((y - m[2]) / m[4]) ^ 2
    if r < 1 and hash(gx, gy, 7192) < 0.85 - r * 0.5 and tileAt(x, y) ~= Tile.DirtPath then
      S(x + 1, y + 2, LEAF[2]); flower(x, y, (hash(gx, gy, 7193) < 0.15) and "daisy" or m[5], true)
    end
  end end
end
-- X18 rond de gravier clair, vide, autour de la case du bus (8, 42)
for y = 1360 - 84, 1360 + 84 do for x = 272 - 84, 272 + 84 do
  local r = math.sqrt((x - 272) ^ 2 + (y - 1360) ^ 2) + (vnoise(x, y, 11, 7180) - 0.5) * 8
  if r < 70 and tileAt(x, y) ~= Tile.Hedge then S(x, y, GRAVEL[(hash(x, y, 7181) < 0.25) and 1 or ((r > 64) and 1 or ((hash(x, y, 7182) < 0.4) and 3 or 2))]) end
end end

-- ================================================================== OUTILS DE DESSIN
local I = dofile(DIR .. "/../interieur.lua")
local d = I.pen({ dput = function(_, x, y, c) dput(x, y, c) end })
--- Toile locale posee avec son contour 1 px (4-voisinage), proprietaire courant.
local function piece(cv, ox, oy, line)
  for y = -1, cv.h do for x = -1, cv.w do
    local v = cv:get(x, y)
    if v then dput(ox + x, oy + y, v)
    elseif line and (cv:get(x + 1, y) or cv:get(x - 1, y) or cv:get(x, y + 1) or cv:get(x, y - 1)) then dput(ox + x, oy + y, line) end
  end end
end
local function objAt(x0, y0, x1, y1, fn, line)
  local cv = px.canvas(x1 - x0 + 1, y1 - y0 + 1)
  fn(I.pen({ set = function(_, x, y, c) cv:set(x - x0, y - y0, c) end }))
  piece(cv, x0, y0, (line == false) and nil or (line or LINE))
end
local function blobs(x0, y0, x1, y1, list, ramp, line, out, tex)
  local cv = px.canvas(x1 - x0 + 1, y1 - y0 + 1)
  local rel = {}
  for k, b in ipairs(list) do rel[k] = { b[1] - x0, b[2] - y0, b[3] } end
  px.blobs(cv, 0, 0, rel, { ramp = ramp, line = line, outline = out, tex = tex })
  piece(cv, x0, y0, nil)
end
local function castBox(x0, y0, x1, y1, dep)
  dep = dep or 10
  shade(shadow2, x1 + 1, y0 + 8, x1 + math.floor(dep * 0.5), y1 + 3)
  shade(shadow, x1 + math.floor(dep * 0.5) + 1, y0 + 12, x1 + dep, y1 + 4)
  shade(shadow2, x0 + 6, y1 + 1, x1, y1 + 3)
end
local objs = {}
local function add(y, f) objs[#objs + 1] = { y = y, f = f } end

-- ================================================================== HAIE DE BORDURE (X12) ET PASSAGES DE LA RIVIERE (X02)
local function foliage(x, y, ramp, seed, cell)
  local ci, cj = x // cell, y // cell
  local best, bx, by = 1e9, 0, 0
  for j = cj - 1, cj + 1 do for i = ci - 1, ci + 1 do
    local sx, sy = i * cell + hash(i, j, seed) * cell, j * cell + hash(i, j, seed + 1) * cell
    local dd = (x - sx) ^ 2 + (y - sy) ^ 2
    if dd < best then best, bx, by = dd, sx, sy end
  end end
  local lit = -((x - bx) * 0.6 + (y - by) * 0.8)
  if best > (cell * 0.62) ^ 2 then return ramp[2] end
  if lit > 1.6 then return ramp[5] elseif lit > 0.2 then return ramp[4] elseif lit > -1.6 then return ramp[3] end
  return ramp[2]
end
local HFL = { C("f4f1e6"), C("e88a9a"), C("f2d27a"), C("c43a2e"), C("b8743a") }     -- aubepine, rosier, chevrefeuille, baies, noisettes
for y = 0, H - 1 do for x = 0, W - 1 do
  if tileAt(x, y) == Tile.Hedge then
    local inner = math.min(x < 32 and 31 - x or 99, y < 32 and 31 - y or 99, x >= W - 32 and x - (W - 32) or 99, y >= H - 32 and y - (H - 32) or 99)
    local cc = foliage(x, y, HEDGE, 7201, 9)
    if inner <= 1 then cc = HEDGE[1] elseif inner <= 4 and cc ~= HEDGE[5] then cc = (cc == HEDGE[4]) and HEDGE[3] or HEDGE[2] end
    local gi, gj = x // 7, y // 7
    if hash(gi, gj, 7202) < 0.22 and inner > 4 then
      local fx, fy = gi * 7 + 2 + math.floor(hash(gi, gj, 7203) * 3), gj * 7 + 2 + math.floor(hash(gi, gj, 7204) * 3)
      if (x == fx or x == fx + 1) and y == fy then cc = HFL[1 + math.floor(hash(gi, gj, 7205) * #HFL)] end
    end
    -- la riviere passe sous la haie : voute de feuillage, eau qui entre et sort
    if x >= 1088 and x <= 1215 and (y < 32 or y >= H - 32) then
      local edge = (y < 32) and y or (H - 1 - y)
      if edge >= 12 and x >= 1094 and x <= 1209 then
        cc = (edge >= 26) and WATER[3] or (((edge >= 20) and WATER[2]) or WATER[1])
        if (x + y) % 23 == 0 then cc = WATER[4] end
      end
      if edge >= 10 and edge <= 13 and x >= 1094 and x <= 1209 then cc = HEDGE[1] end
    end
    S(x, y, cc)
  end
end end
-- pierres plates ou l'eau entre et sort, sous la voute
for _, sy in ipairs({ 28, H - 29 }) do
  for _, sx in ipairs({ 1090, 1206 }) do d.r(sx - 4, sy - 2, sx + 4, sy + 2, PEB[2]); d.h(sx - 4, sx + 4, sy - 2, PEB[3]); d.h(sx - 3, sx + 4, sy + 2, PEB[1]) end
end
-- ombre de la haie nord sur l'herbe
shade(shadow2, 32, 32, W - 33, 34); shade(shadow, 32, 35, W - 33, 37); shade(shadow2, 32, 32, 34, H - 33)

-- X03 portillon ferme couvert de rosiers au bout du chemin, dans la haie ouest
cur = "hedge_gate"
objAt(2, 830, 30, 897, function(o)
  o.r(4, 834, 7, 894, PLANK[2]); o.r(24, 834, 27, 894, PLANK[2]); o.v(4, 834, 894, PLANK[3])
  for y = 842, 888, 3 do o.h(8, 23, y, PLANK[3]); o.h(8, 23, y + 1, PLANK[2]) end
  o.l(8, 888, 23, 844, PLANK[1]); o.r(20, 860, 22, 864, C("4a4a4a")); o.p(21, 861, C("b0b0b0"))
  for k = 0, 22 do
    local x, y = 3 + math.floor(hash(k, 1, 7210) * 26), 832 + math.floor(hash(k, 2, 7211) * 62)
    o.p(x, y, LEAF[2]); o.p(x + 1, y, LEAF[3])
    if k % 3 == 0 then o.p(x, y - 1, C("e46a8a")); o.p(x + 1, y - 1, C("f29ab0")) end
  end
end)

-- ================================================================== X05 PONT DE BOIS (praticable, a plat)
do
  for y = 832, 895 do for x = 960, 1087 do
    local u = (x - 960) % 9
    local cc = (u == 8) and PLANK[1] or ((u == 0) and PLANK[4] or PLANK[3])
    if u > 0 and u < 8 and hash(x // 9, y // 6, 7220) < 0.2 then cc = PLANK[2] end
    if y >= 852 and y <= 875 and (x - 960) % 9 > 1 and (x - 960) % 9 < 7 and hash(x, y, 7221) < 0.25 then cc = PLANK[4] end   -- usure au milieu
    S(x, y, cc)
  end end
  -- ombre du pont sur l'eau (sous le tablier, a droite)
  shade(shadow2, 960, 896, 1090, 899); shade(shadow, 1088, 836, 1092, 899)
  cur = "flat"
  -- rambardes de bois sur les bords nord et sud, poteaux aux coins avec lanternes, jardinieres
  for _, ry in ipairs({ 832, 886 }) do
    d.r(958, ry, 1089, ry + 4, LINE); d.r(959, ry + 1, 1088, ry + 3, PLANK[3]); d.h(959, 1088, ry + 1, PLANK[4])
    for x = 966, 1084, 16 do d.v(x, ry + 1, ry + 3, PLANK[1]) end
    for _, px0 in ipairs({ 956, 1087 }) do
      d.r(px0, ry - 3, px0 + 6, ry + 6, LINE); d.r(px0 + 1, ry - 2, px0 + 5, ry + 5, PLANK[2]); d.h(px0 + 1, px0 + 5, ry - 2, PLANK[4])
      d.r(px0 + 2, ry - 9, px0 + 4, ry - 4, C("3a2a24")); d.p(px0 + 3, ry - 7, C("ffd77a")); d.p(px0 + 3, ry - 6, C("f6b445"))
    end
    for _, jx in ipairs({ 990, 1040 }) do
      d.r(jx, ry + (ry == 832 and -5 or 5), jx + 14, ry + (ry == 832 and -1 or 9), C("8e5e34"))
      for k = 0, 6 do d.p(jx + 1 + k * 2, ry + (ry == 832 and -6 or 4), (k % 2 == 0) and C("e46a8a") or C("f6e6a0")); d.p(jx + 2 + k * 2, ry + (ry == 832 and -6 or 4), LEAF[3]) end
    end
  end
  -- Oe1 trois petites empreintes rondes pales en triangle sur les planches
  for _, e in ipairs({ { 1014, 860 }, { 1026, 866 }, { 1018, 874 } }) do d.e(e[1], e[2], 1.6, 1.6, C("d8b68a")); d.p(e[1] - 1, e[2] - 1, C("e8cca4")) end
end

-- ================================================================== RIVES ET EAU : roselieres, iris, gues, nenuphars, canards, ponton
cur = "flat"
-- X06 roselieres et iris jaunes sur l'herbe des rives (a plat, ≤ 16 px de haut)
for ty = 1, TH - 2 do
  for tx = 28, 42 do
    if tget(tx, ty) == Tile.Grass and (tget(tx - 1, ty) == Tile.Shallow or tget(tx + 1, ty) == Tile.Shallow) and hash(tx, ty, 7230) < 0.55 and not (ty >= 25 and ty <= 28) then
      local left = tget(tx + 1, ty) == Tile.Shallow
      local bx = left and (tx * T + 22) or (tx * T + 2)
      for k = 0, 7 do
        local x = bx + math.floor(hash(k, tx * 97 + ty, 7231) * 9)
        local hgt = 8 + math.floor(hash(k, ty, 7232) * 8)
        local y0 = ty * T + 6 + math.floor(hash(k, tx, 7233) * 18)
        d.v(x, y0, y0 + hgt, (k % 2 == 0) and C("6a8a3a") or C("86a44a"))
        if k % 3 == 0 then d.r(x, y0 - 2, x + 1, y0 + 1, C("7a5232")) end
      end
      if hash(tx, ty, 7234) < 0.4 then local ix, iy = bx + 4, ty * T + 20; d.p(ix, iy, C("f2d23a")); d.p(ix + 1, iy, C("f2d23a")); d.p(ix, iy + 1, C("d8b020")); d.v(ix, iy + 2, iy + 6, LEAF[3]) end
    end
  end
end
-- X07 trois gues : pierres plates en travers de l'eau
local function ford(y, x0, x1)
  for x = x0, x1, 22 do
    local cx = x + math.floor(hash(x, y, 7240) * 6)
    d.e(cx, y, 7, 4, PEB[1]); d.e(cx - 1, y - 1, 6, 3, PEB[2]); d.h(cx - 4, cx + 2, y - 3, PEB[3])
  end
end
ford(12 * T + 16, 35 * T + 8, 38 * T + 26); ford(21 * T + 16, 31 * T + 8, 34 * T + 26); ford(43 * T + 16, 36 * T + 8, 39 * T + 26)
-- X08 nenuphars et fleurs blanches dans les zones calmes
for k = 0, 26 do
  local ty = 2 + math.floor(hash(k, 1, 7250) * 47)
  if ty < 24 or ty > 29 then
    local x0 = nil
    for tx = 28, 42 do if tget(tx, ty) == Tile.Shallow then x0 = x0 or tx end end
    if x0 then
      local cx, cy = x0 * T + 10 + math.floor(hash(k, 2, 7251) * 100), ty * T + 8 + math.floor(hash(k, 3, 7252) * 16)
      if water[cy * W + cx] and water[cy * W + cx + 6] and water[cy * W + cx - 6] then
        d.e(cx, cy, 4, 3, C("4e8e3e")); d.e(cx - 1, cy - 1, 3, 2, C("6aaa4a")); d.l(cx, cy, cx + 3, cy - 1, WATER[2])
        if k % 3 == 0 then d.p(cx - 1, cy - 1, C("fbf6ee")); d.p(cx, cy - 2, C("fbf6ee")); d.p(cx - 2, cy - 2, C("fbf6ee")); d.p(cx - 1, cy - 2, C("f2c84a")) end
      end
    end
  end
end
-- X09 famille de canards (mere + 3 petits en file), vus de dessus, immobiles
do
  local function duck(x, y, big)
    if big then
      d.e(x, y, 4, 3, C("8a6a4a")); d.e(x - 1, y - 1, 3, 2, C("a8865c")); d.e(x + 4, y - 1, 2, 2, C("2a6a4a")); d.p(x + 6, y - 1, C("e0a02a")); d.p(x + 4, y - 2, C("4a8a6a"))
    else
      d.e(x, y, 2, 2, C("c8a85a")); d.p(x - 1, y - 1, C("e8d07a")); d.p(x + 2, y, C("e0a02a"))
    end
  end
  duck(1012, 1090, true); duck(1000, 1094); duck(990, 1098); duck(981, 1101)
  for k = 0, 4 do d.p(1022 + k * 2, 1088 + (k % 2), WATER[4]) end
end
-- ponton de bois de la maison n° 4 sur la riviere, barque amarree, canne a peche
do
  for y = 1020, 1046 do for x = 992, 1022 do S(x, y, ((x - 992) % 6 == 0) and PLANK[1] or PLANK[3]) end end
  for x = 992, 1022 do S(x, 1047, PLANK[1]) end
  d.e(1032, 1064, 16, 6, LINE); d.e(1032, 1064, 15, 5, C("8e5e34")); d.e(1032, 1064, 12, 3, C("ae7a46")); d.h(1022, 1042, 1064, C("6e4626"))
  d.l(1006, 1030, 1024, 1012, C("c8b090")); d.p(1024, 1012, C("e0e0e0"))
  shade(shadow, 1023, 1022, 1026, 1048)
end

-- ================================================================== ARBRES FRUITIERS (X13), SAULES (X10), SPECIAUX
local SPECIES = {}
local function sp(list, name) for _, p in ipairs(list) do SPECIES[p[1] * 100 + p[2]] = name end end
sp({ { 32, 16 }, { 31, 19 }, { 35, 43 }, { 32, 36 }, { 34, 6 }, { 39, 3 }, { 41, 41 }, { 34, 46 } }, "willow")
sp({ { 21, 5 }, { 26, 2 }, { 11, 3 }, { 14, 2 }, { 6, 6 }, { 2, 10 }, { 30, 10 }, { 42, 2 }, { 54, 2 }, { 57, 9 } }, "cherry")
sp({ { 66, 2 }, { 65, 5 }, { 62, 6 }, { 61, 25 }, { 64, 24 }, { 69, 29 }, { 64, 32 }, { 57, 37 }, { 66, 42 }, { 63, 43 } }, "mirabelle")
sp({ { 9, 13 }, { 25, 21 }, { 28, 20 }, { 10, 22 }, { 5, 17 }, { 8, 16 }, { 2, 18 }, { 40, 20 }, { 39, 23 }, { 23, 15 } }, "pear")
sp({ { 14, 30 }, { 11, 31 }, { 2, 30 }, { 39, 31 }, { 22, 34 }, { 27, 39 } }, "plum")
local LANTERN = {}
for _, p in ipairs({ { 10, 22 }, { 11, 31 }, { 14, 30 }, { 25, 21 }, { 28, 20 }, { 39, 23 }, { 39, 31 }, { 40, 20 } }) do LANTERN[p[1] * 100 + p[2]] = true end
local CROWN = {
  apple = { C("2a5a2a"), C("3a7a36"), C("58a048"), C("86c464") },
  cherry = { C("7a4a5a"), C("c88aa0"), C("eab8c8"), C("fbe2ea") },
  cherryFruit = { C("2a5a2a"), C("3e7c36"), C("5a9c46"), C("82be5e") },
  mirabelle = { C("34602c"), C("4a823a"), C("6aa24c"), C("9cc864") },
  pear = { C("2e5e30"), C("427e3c"), C("62a050"), C("94c46a") },
  plum = { C("2c5432"), C("3c6e3e"), C("5a8e4e"), C("86b266") },
  willow = { C("4c7c3e"), C("6a9a4a"), C("8eb860"), C("b8d888") },
}
local FRUIT = { apple = { C("c63b2c"), C("e2654c") }, cherry = { C("9a1e2a"), C("d23a44") }, mirabelle = { C("e0a820"), C("f8d860") },
  pear = { C("b8b040"), C("e0d878") }, plum = { C("5a2a6a"), C("8a4a9a") } }
local SPECIAL = { [5212] = "honneur", [2016] = "cabane", [1143] = "balancoire" }
local function treeAt(k, tx, ty)
  local key = tx * 100 + ty
  local kind = SPECIES[key] or "apple"
  local cx, by = tx * T + 16, ty * T + 28                 -- pied du tronc
  local big = (key == 5212)
  local rx = big and 58 or (34 + math.floor(hash(tx, ty, 7300) * 10))
  -- houppier a plus de 2 cases de la case du bus, de la porte et des voitures
  for _, p in ipairs({ { 272, 1360 }, { 1616, 848 }, { 1504, 944 }, { 1728, 944 } }) do
    local dist = math.sqrt((cx - p[1]) ^ 2 + (by - 40 - p[2]) ^ 2)
    if dist - rx < 72 then rx = math.max(20, math.floor(dist - 72)) end
  end
  local ry = big and 46 or (rx * ((kind == "cherry" or kind == "pear") and 0.95 or 0.8))
  local ccy = by - (big and 62 or 46) - ((kind == "pear" or kind == "cherry") and 8 or 0)
  add(by, function() AV.obj("tree_" .. k, (ty + 1) * T, function()
    cur = "tree_" .. k
    -- ombre portee du houppier, decalee en bas a droite
    ellMask(shadow, cx + 18, by + 4, rx * 0.95, ry * 0.42)
    ellMask(shadow2, cx + 8, by + 1, rx * 0.4, 5)
    -- tronc sur sa case
    objAt(cx - 6, ccy, cx + 6, by + 2, function(o)
      o.r(cx - 4, ccy + 10, cx + 4, by, C("5e3b22")); o.v(cx - 4, ccy + 10, by, C("7e5232")); o.v(cx + 4, ccy + 10, by, C("3e2416"))
      o.r(cx - 6, by - 2, cx + 6, by + 1, C("5e3b22")); o.p(cx - 6, by - 2, C("7e5232"))
    end)
    if kind == "willow" then
      -- saule pleureur : rideau vert pale qui tombe jusqu'au sol
      local list = {}
      for j = 0, 9 do local a = hash(j, key, 7301) * 2 * math.pi; list[#list + 1] = { cx + math.cos(a) * 26 * hash(j, 1, 7302), ccy + math.sin(a) * 14 * hash(j, 2, 7303), 18 + hash(j, 3, 7304) * 8 } end
      blobs(cx - 60, ccy - 50, cx + 60, ccy + 40, list, CROWN.willow, CROWN.willow[1], LINE, 7305 + k)
      for j = 0, 34 do
        local x = cx - 40 + math.floor(j * 80 / 34)
        local len = 20 + math.floor(hash(j, key, 7306) * 26)
        local y0 = ccy + 8 + math.floor(math.abs(x - cx) * 0.2)
        for yy = y0, math.min(y0 + len, by + 6) do dput(x + ((yy // 6) % 2), yy, ((j + yy // 4) % 3 == 0) and CROWN.willow[2] or CROWN.willow[3]) end
      end
      return
    end
    local ramp = CROWN[kind]
    local inBloom = (kind == "cherry" and hash(tx, ty, 7310) < 0.5)
    if kind == "cherry" and not inBloom then ramp = CROWN.cherryFruit end
    local list = {}
    local n = big and 18 or 11
    for j = 0, n do
      local a = hash(j, key, 7311) * 2 * math.pi
      local rr = hash(j, key, 7312) ^ 0.6
      list[#list + 1] = { cx - 4 + math.cos(a) * (rx - 14) * rr, ccy - 4 + math.sin(a) * (ry - 12) * rr, 13 + hash(j, key, 7313) * (big and 10 or 7) }
    end
    table.sort(list, function(a, b) return a[2] < b[2] end)
    blobs(cx - rx - 12, ccy - ry - 14, cx + rx + 12, ccy + ry + 12, list, ramp, ramp[1], LINE, 7314 + k)
    -- fruits (un arbre sur trois charge), fleurs pour les cerisiers en fleur
    local F = FRUIT[kind]
    local nf = big and 34 or ((k % 3 == 0) and 18 or 9)
    if F and not inBloom then
      for j = 0, nf do
        local a = hash(j, key, 7320) * 2 * math.pi
        local rr = math.sqrt(hash(j, key, 7321)) * 0.82
        local fx, fy = math.floor(cx + math.cos(a) * rx * 0.85 * rr), math.floor(ccy + math.sin(a) * ry * 0.8 * rr)
        if kind == "pear" then d.r(fx, fy, fx + 1, fy + 2, F[1]); d.p(fx, fy, F[2]); d.p(fx, fy - 1, C("6a4a2a"))
        elseif kind == "cherry" then d.p(fx, fy, F[1]); d.p(fx + 2, fy + 1, F[1]); d.p(fx + 1, fy - 1, C("4a6a2a"))
        else
          local col = (kind == "apple" and j % 4 == 3) and { C("7aa83a"), C("a8d060") } or F
          d.r(fx, fy, fx + 2, fy + 2, col[1]); d.p(fx, fy, col[2])
        end
      end
    elseif inBloom then
      for j = 0, 50 do
        local a = hash(j, key, 7322) * 2 * math.pi
        local rr = math.sqrt(hash(j, key, 7323)) * 0.9
        d.p(math.floor(cx + math.cos(a) * rx * rr), math.floor(ccy + math.sin(a) * ry * rr), (j % 3 == 0) and C("fbf2f4") or C("f2a8c0"))
      end
    end
    -- X04 lanternes accrochees aux branches des arbres du chemin
    if LANTERN[key] then
      local lx, ly = cx + 14, ccy + ry - 8
      d.v(lx, ly - 4, ly - 1, C("3a2a24")); d.r(lx - 1, ly, lx + 1, ly + 3, C("3a2a24")); d.p(lx, ly + 1, C("ffd77a")); d.p(lx, ly + 2, C("f6b445"))
    end
    if SPECIAL[key] == "honneur" then
      -- Oe2 nichoir : miniature de LA maison (creme, volets turquoise, toit terre cuite) et lanterne
      d.r(cx + 10, ccy + 14, cx + 19, ccy + 23, LINE); d.r(cx + 11, ccy + 15, cx + 18, ccy + 22, C("efe4c8"))
      d.p(cx + 12, ccy + 18, C("2a6a70")); d.p(cx + 17, ccy + 18, C("2a6a70")); d.p(cx + 14, ccy + 19, LINE); d.p(cx + 15, ccy + 19, LINE)
      for j = 0, 4 do d.h(cx + 9 + j, cx + 20 - j, ccy + 13 - j, C("c0603a")) end
      d.v(cx - 18, ccy + 20, ccy + 23, C("3a2a24")); d.r(cx - 19, ccy + 24, cx - 17, ccy + 27, C("3a2a24")); d.p(cx - 18, ccy + 25, C("ffd77a"))
    elseif SPECIAL[key] == "cabane" then
      -- X15 petite cabane dans la fourche, echelle de corde, fanion moutarde
      objAt(cx - 20, ccy - 14, cx + 20, ccy + 14, function(o)
        o.r(cx - 18, ccy - 2, cx + 18, ccy + 12, PLANK[3]); for y = ccy, ccy + 12, 4 do o.h(cx - 18, cx + 18, y, PLANK[2]) end
        for j = 0, 10 do o.h(cx - 20 + j * 2, cx + 20 - j * 2, ccy - 3 - j, (j % 2 == 0) and C("8e5e34") or C("ae7a46")) end
        o.r(cx - 4, ccy + 2, cx + 3, ccy + 8, C("3a2a24")); o.r(cx + 8, ccy + 1, cx + 13, ccy + 6, C("cfe0e2"))
        o.v(cx + 17, ccy - 22, ccy - 12, C("6a4a2a")); for j = 0, 3 do o.h(cx + 18, cx + 24 - j * 2, ccy - 22 + j, C("d3a332")) end
      end)
      for y = ccy + 14, by - 4 do d.p(cx - 9, y, C("c8b090")); d.p(cx - 3, y, C("c8b090")); if y % 5 == 0 then d.h(cx - 9, cx - 3, y, C("a88a60")) end end
    elseif SPECIAL[key] == "balancoire" then
      -- X16 balancoire (corde + planche), fleurs pietinees dessous
      for y = ccy + ry - 6, by + 10 do d.p(cx + 22, y, C("d8c8a0")); d.p(cx + 36, y, C("d8c8a0")) end
      d.r(cx + 20, by + 10, cx + 38, by + 13, PLANK[3]); d.h(cx + 20, cx + 38, by + 10, PLANK[4])
    end
  end) end)
end
for k, t in ipairs(trees) do treeAt(k, t[1], t[2]) end

-- ================================================================== X17 LINGE QUI SECHE (de l'arbre (9, 13) a la maison n° 1)
cur = "flat"
do
  for x = 304, 384 do d.p(x, 420 + math.floor(((x - 344) / 40) ^ 2 * -4 + 4 + 0.5), C("d8d0c0")) end
  local pieces = { { 314, 12, 13, C("efe8d8") }, { 330, 8, 10, C("2a6a70") }, { 344, 10, 9, C("c63b2c") }, { 358, 5, 6, C("e8c64a") }, { 366, 5, 6, C("6a8ac8") } }
  for _, p in ipairs(pieces) do
    local y0 = 421 + math.floor(((p[1] - 344) / 40) ^ 2 * -4 + 4 + 0.5)
    d.r(p[1], y0, p[1] + p[2], y0 + p[3], p[4]); d.h(p[1], p[1] + p[2], y0, C("b8b0a0")); d.p(p[1] + 1, y0, C("8a7a6a")); d.p(p[1] + p[2] - 1, y0, C("8a7a6a"))
  end
end
-- X20 plaid de pique-nique a carreaux turquoise et creme, panier d'osier ouvert, deux gobelets
do
  local x0, y0, x1, y1 = 1990, 905, 2050, 952
  for y = y0, y1 do for x = x0, x1 do d.p(x, y, ((((x - x0) // 6) + ((y - y0) // 6)) % 2 == 0) and C("3a8487") or C("efe9d9")) end end
  for x = x0, x1, 2 do d.p(x, y0 - 1, C("efe9d9")); d.p(x, y1 + 1, C("efe9d9")) end
  d.r(2010, 915, 2028, 930, LINE); d.r(2011, 916, 2027, 929, C("b88c56")); for x = 2012, 2026, 3 do d.v(x, 916, 929, C("9a7040")) end
  d.r(2013, 917, 2022, 921, C("d8a860")); d.r(2016, 922, 2019, 924, C("c63b2c")); d.r(2021, 922, 2023, 924, C("7aa83a"))
  for _, g in ipairs({ { 2036, 936 }, { 2042, 940 } }) do d.r(g[1], g[2], g[1] + 3, g[2] + 4, C("e8e4da")); d.h(g[1], g[1] + 3, g[2], C("fbf8f0")) end
  shade(shadow, 2029, 920, 2031, 932)
end
-- X27 papillons et X26 oiseaux, immobiles
for k, b in ipairs({ { 300, 600 }, { 700, 1210 }, { 1250, 300 }, { 1900, 700 }, { 520, 1500 }, { 1750, 1150 }, { 2150, 1550 }, { 860, 560 } }) do
  local cc = (k % 2 == 0) and C("f6ec7a") or C("f8f6ee")
  d.p(b[1], b[2], cc); d.p(b[1] + 2, b[2], cc); d.p(b[1], b[2] + 1, cc); d.p(b[1] + 2, b[2] + 1, cc); d.p(b[1] + 1, b[2], LINE)
end
for _, b in ipairs({ { 600, 20, "r" }, { 1500, 1645, "r" }, { 2286, 400, "m" }, { 14, 300, "m" }, { 1800, 12, "m" } }) do
  d.s(b[1], b[2], { ".bb.", "b" .. ((b[3] == "r") and "rr" or "yy") .. "o", ".bb." }, { b = (b[3] == "r") and C("8a6a4a") or C("2a3a6a"), r = C("e06a3a"), y = C("f2d24a"), o = LINE })
end

-- ================================================================== LES DIX MAISONS VOISINES (§3.8)
-- Bloc solide : toit sur ~58 % du haut (vue de dessus/3/4), facade dessous,
-- derniere rangee de cases = contact au sol (objets qui ont du volume).
-- Aucune porte, aucune ecriture : fenetres, baies, balcons.
local function ramp4(a, b, c2, e) return { C(a), C(b), C(c2), C(e) } end
local STYLES = {
  { wall = ramp4("b89a52", "d4b464", "e6c97a", "f2dc98"), joint = C("efe0b8"), roof = ramp4("4a2a1e", "62382a", "7a4836", "945a42"), roofKind = "tiles",
    shutter = ramp4("4e6a4a", "6a8a62", "8aa880", "a8c498"), dormers = 2, balcony = true, extra = "jaumont" },
  { wall = ramp4("c06a34", "d8843e", "e8a058", "f2bc78"), joint = C("f2ece0"), roof = ramp4("3a4250", "4c5666", "626e80", "7c8a9c"), roofKind = "slate",
    shutter = ramp4("8a3a24", "a84a2e", "c4603a", "dc8050"), chimney = true, oeil = true, extra = "ocre" },
  { wall = ramp4("8a3a2c", "a84a36", "c05a42", "d47a5a"), joint = C("e8c890"), roof = ramp4("1e1e24", "2c2c34", "3e3e48", "5a5a68"), roofKind = "tiles",
    shutter = ramp4("c8c4b8", "e0dcd0", "f2efe6", "fbfaf5"), awning = true, extra = "brique" },
  { wall = ramp4("cfc0a0", "e2d4b4", "eee4cc", "f8f2e2"), joint = C("4a2e1e"), roof = ramp4("5a1e1e", "762a26", "923a32", "ae5242"), roofKind = "tiles",
    shutter = ramp4("1e4a5a", "2a6274", "3a7c8e", "5a9cac"), extra = "colombages" },
  { wall = ramp4("c8c4b8", "dedad0", "eceae2", "f8f7f2"), joint = C("cfcbc0"), roof = ramp4("3c4048", "50565e", "666c76", "808690"), roofKind = "mansard",
    shutter = ramp4("c8c0b0", "dcd6c8", "ece8de", "f8f6f0"), balcony = true, extra = "maitre" },
  { wall = ramp4("c8806a", "dc9a82", "eab49c", "f4ccb8"), joint = C("e8d8c8"), roof = ramp4("8a3a1a", "a84e24", "c8662e", "e08a46"), roofKind = "tiles",
    shutter = ramp4("6a2a2a", "8a3a34", "a84a40", "c46a5a"), chimney = true, extra = "ferme" },
  { wall = ramp4("7a7c78", "959892", "aeb0aa", "c6c8c2"), joint = C("3a3c3e"), roof = ramp4("3a6a2e", "4e8a3a", "68a64a", "8ac460"), roofKind = "green",
    shutter = ramp4("2a2c2e", "3a3c40", "50545a", "6a6e74"), extra = "meleze" },
  { wall = ramp4("b08078", "c89a90", "dab4a8", "ecccc2"), joint = C("e8d4cc"), roof = ramp4("3a3050", "4c4268", "605680", "7a709a"), roofKind = "slate",
    shutter = ramp4("1e4a2e", "2a5e3c", "3a7a4e", "5a9a6a"), tower = true, extra = "tourelle" },
  { wall = ramp4("d8d4c8", "ecebe4", "f6f5f0", "fdfdfa"), joint = C("dcdad0"), roof = ramp4("8a6a2a", "b08c3a", "d0aa50", "e8c86e"), roofKind = "thatch",
    shutter = ramp4("1e4a2e", "2a5e3c", "3a7a4e", "5a9a6a"), extra = "chaume" },
  { wall = ramp4("8ab8a8", "a4ccbc", "bcdccf", "d4ece2"), joint = C("eef4f0"), roof = ramp4("a06a24", "c0862e", "d8a040", "ecbe62"), roofKind = "tiles",
    shutter = ramp4("6a8aa8", "86a4c0", "a4bed6", "c4d6e8"), awning = true, verriere = true, extra = "atelier" },
}
local function window(o, x, y, w, h, st, lit, flowers)
  o.r(x - 1, y - 1, x + w, y + h, LINE)
  o.r(x, y, x + w - 1, y + h - 1, lit and C("f6d27a") or C("a8c8d0"))
  o.v(x + w // 2, y, y + h - 1, C("f2eee4")); o.h(x, x + w - 1, y + h // 2, C("f2eee4"))
  if not lit then o.p(x + 1, y + 1, C("e4f2f4")); o.p(x + 2, y + 1, C("e4f2f4")) end
  if st then
    for _, sx in ipairs({ x - 5, x + w + 1 }) do
      o.r(sx, y - 1, sx + 3, y + h, LINE); o.r(sx, y, sx + 3, y + h - 1, st[3]); o.v(sx, y, y + h - 1, st[4])
      for yy = y + 2, y + h - 2, 3 do o.h(sx + 1, sx + 2, yy, st[2]) end
    end
  end
  if flowers then
    o.r(x - 1, y + h + 1, x + w, y + h + 3, C("8a5a34"))
    for k = 0, w, 2 do o.p(x + k, y + h, (k % 4 == 0) and flowers or LEAF[3]) end
  end
end
local function roofTex(kind, R4, x, y, u, v, rowH)
  if kind == "slate" then
    local row = v // 4
    local cc = ((x + (row % 2) * 3) % 7 == 0) and R4[1] or R4[2 + (row % 2)]
    if v % 4 == 0 then cc = R4[1] end
    return cc
  elseif kind == "thatch" then
    local cc = (hash(x, y // 3, 7401) < 0.3) and R4[2] or ((hash(x, y, 7402) < 0.6) and R4[3] or R4[4])
    if (x + y // 2) % 9 == 0 then cc = R4[1] end
    return cc
  elseif kind == "green" then
    local cc = (vnoise(x, y, 16, 7403) > 0.62) and R4[2] or R4[3]
    if v % 6 == 0 and hash(x // 4, v, 7408) < 0.5 then cc = R4[2] end
    if hash(x, y, 7404) < 0.012 then cc = (hash(x, y, 7405) < 0.5) and C("e8d84a") or C("f2f0e8") end
    if hash(x, y, 7406) < 0.012 then cc = C("d8402e") end
    return cc
  end
  -- tuiles canal : rangees de 5 px, ecailles alternees
  local row = v // 5
  local cc = R4[3]
  if v % 5 == 4 then cc = R4[1] elseif v % 5 == 0 then cc = R4[4]
  elseif ((x + (row % 2) * 4) % 8) == 0 then cc = R4[2] end
  if hash(x // 8, row, 7407) < 0.015 and v % 5 ~= 4 then cc = C("6a7a4a") end      -- mousse sur les tuiles
  return cc
end
local function decorHouse(k, b)
  local st = STYLES[k]
  local X0, Y0, X1, Y1 = b.x0 * T, b.y0 * T, (b.x1 + 1) * T - 1, (b.y1 + 1) * T - 1
  local h = Y1 - Y0 + 1
  local roofB = Y0 + math.floor(h * 0.56)
  add(Y1, function() AV.obj("house_" .. k, Y1 + 1, function()
    cur = "house_" .. k
    castBox(X0, Y0, X1, Y1, 12)
    objAt(X0 - 6, Y0 - 40, X1 + 6, Y1, function(o)
      -- facade : materiau, soubassement
      for y = roofB, Y1 do for x = X0, X1 do
        local u, v = x - X0, y - roofB
        local cc = st.wall[3]
        if st.extra == "jaumont" or st.extra == "maitre" then
          local row = v // 7
          local off = (row % 2) * 9
          cc = ((v % 7 == 6) or ((u + off) % 18 == 0)) and st.joint or ((hash((u + off) // 18, row, 7410 + k) < 0.4) and st.wall[2] or st.wall[3])
        elseif st.extra == "brique" then
          local row = v // 4
          cc = ((v % 4 == 3) or ((u + (row % 2) * 4) % 8 == 0)) and st.joint or ((hash((u + (row % 2) * 4) // 8, row, 7411) < 0.3) and st.wall[2] or st.wall[3])
          if row % 6 == 2 and v % 4 ~= 3 then cc = C("d8b060") end            -- frise de brique jaune
        elseif st.extra == "colombages" then
          cc = st.wall[3]
          if u % 24 < 3 or v % 22 < 3 or ((u % 24) - (v % 22) == 3) then cc = st.joint end
        elseif st.extra == "meleze" then
          cc = (u % 5 == 0) and st.wall[2] or st.wall[3]
          if hash(u // 5, v // 30, 7412) < 0.2 then cc = st.wall[4] end
        elseif st.extra == "tourelle" then
          local row = v // 6
          cc = ((v % 6 == 5) or ((u + (row % 2) * 7) % 14 == 0)) and st.joint or ((hash((u + (row % 2) * 7) // 14, row, 7413) < 0.35) and st.wall[2] or st.wall[3])
        else
          if hash(x // 3, y // 3, 7414 + k) < 0.06 then cc = st.wall[2] end
        end
        if u <= 1 then cc = st.wall[4] elseif u >= X1 - X0 - 1 then cc = st.wall[1] end
        if y >= Y1 - 5 then cc = (y == Y1 - 5) and st.wall[1] or C("9a9488") end       -- soubassement de pierre
        o.p(x, y, cc)
      end end
      -- toit : versant arriere (clair), faitage, versant avant, avant-toit qui deborde
      local ridge = Y0 + math.floor((roofB - Y0) * 0.32) - 6
      for y = Y0 - 10, roofB do
        local inset = (y < ridge) and math.min(10, math.floor((ridge - y) * 1.4)) or 0
        if st.roofKind == "mansard" and y > ridge + (roofB - ridge) * 0.55 then inset = -2 end
        for x = X0 - 4 + inset, X1 + 4 - inset do
          local u, v = x - X0, y - (Y0 - 10)
          local cc = roofTex(st.roofKind, st.roof, x, y, u, v)
          if y < ridge then cc = (cc == st.roof[1]) and st.roof[2] or st.roof[4] end          -- versant nord, au soleil
          if y == ridge or y == ridge + 1 then cc = st.roof[1] end
          if x - (X0 - 4 + inset) <= 2 then cc = st.roof[4] elseif (X1 + 4 - inset) - x <= 3 then cc = st.roof[1] end
          if y >= roofB - 2 then cc = st.roof[1] end
          if st.roofKind == "thatch" and y >= roofB - 4 then cc = (x % 3 == 0) and st.roof[2] or st.roof[3] end
          o.p(x, y, cc)
        end
      end
      -- lucarnes, cheminee, oeil-de-boeuf, tourelle, verriere, panneaux solaires, pigeonnier
      local cxm = (X0 + X1) // 2
      if st.dormers then
        for j = 1, st.dormers do
          local dx = X0 + math.floor((X1 - X0) * j / (st.dormers + 1)) - 9
          o.r(dx - 1, ridge + 6, dx + 18, ridge + 28, LINE); o.r(dx, ridge + 7, dx + 17, ridge + 27, st.wall[3])
          for jj = 0, 7 do o.h(dx - 2 + jj, dx + 19 - jj, ridge + 6 - jj, st.roof[(jj % 2 == 0) and 2 or 3]) end
          window(o, dx + 4, ridge + 12, 10, 12, nil, false)
          o.r(dx + 2, ridge + 25, dx + 15, ridge + 27, C("8a5a34")); for jj = 0, 6 do o.p(dx + 3 + jj * 2, ridge + 24, (jj % 2 == 0) and C("d8402e") or LEAF[3]) end
        end
      end
      if st.chimney then
        local chx = X1 - 40
        o.r(chx, Y0 - 12, chx + 12, ridge + 14, LINE); o.r(chx + 1, Y0 - 11, chx + 11, ridge + 13, C("b8a888")); o.v(chx + 1, Y0 - 11, ridge + 13, C("d8cbb0"))
        o.r(chx, Y0 - 12, chx + 12, Y0 - 9, C("8a7a64"))
      end
      if st.oeil then o.e(cxm, ridge + 18, 5, 5, LINE); o.e(cxm, ridge + 18, 4, 4, C("e8e4da")); o.e(cxm, ridge + 18, 2, 2, C("8ab0c0")) end
      if st.extra == "meleze" then
        for j = 0, 2 do local sx = X0 + 30 + j * 40; o.r(sx, ridge + 12, sx + 30, ridge + 34, C("2a3a5a")); for yy = ridge + 14, ridge + 33, 5 do o.h(sx + 1, sx + 29, yy, C("4a5a7a")) end; for xx = sx + 6, sx + 29, 8 do o.v(xx, ridge + 13, ridge + 33, C("4a5a7a")) end end
      end
      if st.verriere then
        o.r(X0 + 40, Y0 - 4, X1 - 40, ridge + 2, LINE)
        for y = Y0 - 3, ridge + 1 do for x = X0 + 41, X1 - 41 do o.p(x, y, ((x - X0) % 12 == 0 or (y - Y0) % 8 == 0) and C("3a4048") or C("a8d0dc")) end end
      end
      if st.tower then
        local tx0 = X0 - 2
        o.r(tx0, roofB - 30, tx0 + 40, Y1, LINE); o.r(tx0 + 1, roofB - 29, tx0 + 39, Y1 - 1, st.wall[3]); o.v(tx0 + 1, roofB - 29, Y1 - 1, st.wall[4]); o.v(tx0 + 39, roofB - 29, Y1 - 1, st.wall[1])
        for j = 0, 28 do o.h(tx0 + 20 - math.floor(j * 0.75), tx0 + 20 + math.floor(j * 0.75), roofB - 58 + j, (j < 3) and st.roof[1] or st.roof[(j % 3) + 2]) end
        o.v(tx0 + 20, roofB - 70, roofB - 58, C("4a4a4a")); for j = 0, 3 do o.h(tx0 + 21, tx0 + 27 - j, roofB - 70 + j, C("e0b030")) end
        window(o, tx0 + 14, roofB - 16, 12, 18, nil, false)
      end
      if st.extra == "ferme" then
        -- pigeonnier rond a l'angle ouest, girouette en coq (pictogramme)
        o.e(X0 + 10, Y0 + 2, 14, 12, LINE); o.e(X0 + 10, Y0 + 2, 13, 11, st.wall[3]); o.e(X0 + 10, Y0 - 4, 13, 7, st.roof[3])
        o.r(X0 + 6, Y0 + 2, X0 + 13, Y0 + 7, C("3a2a24"))
        o.v(X0 + 10, Y0 - 22, Y0 - 11, C("3a3a3a")); o.s(X0 + 7, Y0 - 28, { "..aa..", ".aaaa.", "aaaa..", ".aa.a." }, { a = C("3a3a3a") })
        -- vigne vierge rouge cerise sur la facade
        for j = 0, 40 do local vx, vy = X0 + 6 + math.floor(hash(j, 1, 7420) * 50), roofB + 4 + math.floor(hash(j, 2, 7421) * (Y1 - roofB - 10)); o.r(vx, vy, vx + 1, vy + 1, (j % 2 == 0) and C("a82a3a") or C("c8404a")) end
      end
      -- fenetres de la facade (aucune porte)
      local fh = Y1 - 6 - roofB
      local nw = math.max(2, (X1 - X0) // 56)
      for j = 1, nw do
        local wx = X0 + math.floor((X1 - X0) * j / (nw + 1)) - 8
        if not (st.tower and wx < X0 + 46) then
          local big = (st.extra == "meleze" and j == 1) or (st.extra == "maitre" and j == (nw + 1) // 2)
          if big then window(o, wx - 10, roofB + 6, 36, fh - 10, nil, false)
          else window(o, wx, roofB + math.max(6, fh // 2 - 12), 16, 18, st.shutter, false, (j % 2 == 0) and C("d8402e") or C("e46a9a")) end
        end
      end
      if st.balcony then
        local bx = (X0 + X1) // 2 - 22
        o.r(bx, roofB + 2, bx + 44, roofB + 4, C("2a2c30")); for x = bx, bx + 44, 4 do o.v(x, roofB - 6, roofB + 2, C("2a2c30")) end; o.h(bx, bx + 44, roofB - 6, C("2a2c30"))
      end
      if st.awning then
        local ax0, ax1 = X0 + 20, X1 - 20
        for y = roofB + 4, roofB + 10 do for x = ax0, ax1 do o.p(x, y, (((x - ax0) // 6) % 2 == 0) and C("a8c8e8") or C("f8f8f2")) end end
        for x = ax0, ax1, 6 do o.p(x + 3, roofB + 11, C("a8c8e8")) end
      end
      -- objets adosses a la base (X23 boite aux lettres sans nom, X24 lanterne, X25 banc, details de vie)
      local mb = { C("2a6a70"), C("c63b2c"), C("e8c64a"), C("3a5a9a"), C("8a6a4a") }
      local mx = X1 - 22
      o.r(mx, Y1 - 16, mx + 8, Y1 - 6, LINE); o.r(mx + 1, Y1 - 15, mx + 7, Y1 - 7, mb[1 + k % #mb]); o.h(mx + 1, mx + 7, Y1 - 15, C("f2eee4"))
      o.r(X0 + 8, roofB + 8, X0 + 11, roofB + 13, C("3a2a24")); o.p(X0 + 9, roofB + 10, C("ffd77a"))
      if k == 3 or k == 5 or k == 8 then
        local bx = X0 + 28
        o.r(bx, Y1 - 12, bx + 24, Y1 - 4, LINE); o.r(bx + 1, Y1 - 11, bx + 23, Y1 - 8, (k == 3) and PLANK[3] or C("b8b0a0")); o.r(bx + 2, Y1 - 7, bx + 3, Y1 - 4, PLANK[1]); o.r(bx + 21, Y1 - 7, bx + 22, Y1 - 4, PLANK[1])
      end
      if st.extra == "jaumont" then
        for j = 0, 3 do local lx = X0 + 60 + j * 14; o.r(lx, Y1 - 10, lx + 8, Y1 - 4, C("c47a50")); for jj = 0, 4 do o.p(lx + 1 + jj * 2, Y1 - 11 - (jj % 2), C("8a74c0")) end end
        o.r(X1 - 44, Y1 - 18, X1 - 32, Y1 - 4, C("6a4a2a")); o.h(X1 - 44, X1 - 32, Y1 - 12, C("3a3a3a"))
      elseif st.extra == "ocre" then
        o.l(X0 + 20, Y1 - 4, X0 + 30, roofB - 4, PLANK[2]); o.l(X0 + 26, Y1 - 4, X0 + 36, roofB - 4, PLANK[2])
        for j = 0, 5 do o.l(X0 + 21 + j * 2, Y1 - 10 - j * 8, X0 + 27 + j * 2, Y1 - 10 - j * 8, PLANK[3]) end
        local chx = X1 - 40
        o.e(chx + 6, Y0 - 14, 9, 4, C("8a6a4a")); o.e(chx + 6, Y0 - 15, 6, 2, C("b08a5a")); o.p(chx + 4, Y0 - 18, C("f2eee4")); o.p(chx + 7, Y0 - 19, C("f2eee4")); o.p(chx + 8, Y0 - 18, C("2a2a2a"))
      elseif st.extra == "brique" then
        for j = 0, 1 do local vx = X0 + 64 + j * 26; o.e(vx, Y1 - 8, 5, 5, C("2a2c30")); o.e(vx + 14, Y1 - 8, 5, 5, C("2a2c30")); o.l(vx, Y1 - 8, vx + 8, Y1 - 16, (j == 0) and C("c63b2c") or C("3a6aa8")); o.l(vx + 8, Y1 - 16, vx + 14, Y1 - 8, (j == 0) and C("c63b2c") or C("3a6aa8")) end
      elseif st.extra == "colombages" then
        for x = X0 + 10, X0 + 60, 3 do o.v(x, Y1 - 14, Y1 - 5, C("8a8a7a")) end; o.h(X0 + 10, X0 + 60, Y1 - 14, C("6a6a5a"))
      elseif st.extra == "maitre" then
        for j = 0, 6 do o.l(X1 - 60 + j * 6, Y1 - 6, X1 - 56 + j * 6, roofB + 4, LEAF[2]) end
        for j = 0, 8 do o.r(X1 - 58 + j * 5, roofB + 10 + (j * 7) % 30, X1 - 57 + j * 5, roofB + 11 + (j * 7) % 30, C("c8c040")) end
      elseif st.extra == "ferme" then
        o.r(X1 - 70, Y1 - 22, X1 - 30, Y1 - 4, LINE); o.r(X1 - 69, Y1 - 21, X1 - 31, Y1 - 10, PLANK[3]); o.r(X1 - 64, Y1 - 28, X1 - 52, Y1 - 20, C("e0c060")); o.r(X1 - 50, Y1 - 27, X1 - 38, Y1 - 20, C("d8b850"))
        o.e(X1 - 62, Y1 - 6, 5, 5, PLANK[1]); o.e(X1 - 38, Y1 - 6, 5, 5, PLANK[1])
        for x = X1 - 69, X1 - 31, 6 do o.p(x, Y1 - 30, C("f8d47a")) end
        for _, tx2 in ipairs({ X0 + 40, X0 + 56 }) do o.r(tx2, Y1 - 16, tx2 + 10, Y1 - 4, C("8e5e34")); o.h(tx2, tx2 + 10, Y1 - 12, C("3a3a3a")) end
      elseif st.extra == "meleze" then
        o.r(X0 + 8, Y1 - 10, X1 - 8, Y1 - 4, PLANK[3]); for x = X0 + 8, X1 - 8, 6 do o.v(x, Y1 - 10, Y1 - 4, PLANK[2]) end
        for j = 0, 1 do local tx2 = X0 + 40 + j * 30; o.l(tx2, Y1 - 6, tx2 + 16, Y1 - 14, C("efe9d9")); o.l(tx2 + 1, Y1 - 6, tx2 + 17, Y1 - 14, C("2a6a70")) end
      elseif st.extra == "tourelle" then
        for j = 0, 20 do local rx2, ry2 = X0 + 50 + math.floor(hash(j, 1, 7430) * 120), roofB + 4 + math.floor(hash(j, 2, 7431) * 40); o.p(rx2, ry2, LEAF[2]); if j % 2 == 0 then o.p(rx2 + 1, ry2, C("e46a8a")) end end
      elseif st.extra == "chaume" then
        o.e(X0 + 30, Y1 - 10, 10, 6, C("8e8a80")); o.e(X0 + 30, Y1 - 11, 7, 3, C("2a3a4a")); o.v(X0 + 22, Y1 - 26, Y1 - 10, PLANK[1]); o.v(X0 + 38, Y1 - 26, Y1 - 10, PLANK[1]); o.h(X0 + 22, X0 + 38, Y1 - 26, PLANK[2])
        for j = 0, 5 do local hx = X0 + 60 + j * 22; for yy = roofB + 10, Y1 - 6, 3 do o.p(hx, yy, LEAF[3]) end; for yy = roofB + 10, Y1 - 12, 6 do o.p(hx - 1, yy, C("e46a9a")); o.p(hx + 1, yy + 1, C("f29ac0")) end end
      elseif st.extra == "atelier" then
        o.l(X0 + 30, Y1 - 4, X0 + 36, Y1 - 30, PLANK[2]); o.l(X0 + 42, Y1 - 4, X0 + 36, Y1 - 30, PLANK[2])
        o.r(X0 + 28, Y1 - 34, X0 + 44, Y1 - 20, C("f8f6f0")); o.r(X0 + 29, Y1 - 28, X0 + 43, Y1 - 21, C("3d7fa8")); o.e(X0 + 36, Y1 - 25, 1, 1, C("fbf8f0"))
        for j = 0, 2 do o.r(X0 + 60 + j * 10, Y1 - 18, X0 + 67 + j * 10, Y1 - 4, ({ C("e8c64a"), C("c63b2c"), C("6a8ac8") })[j + 1]) end
      end
    end)
  end) end)
end
for k, b in ipairs(DECOR) do decorHouse(k, b) end

-- ================================================================== LA MAISON DE CHATCHOUX ET CHOUPISSON (§3.6)
do
  local X0, Y0, X1, Y1 = 1408, 512, 1823, 863
  local PAINT = { C("d8c79f"), C("e4d6b3"), C("efe4c8"), C("f6eedb") }
  local TEAL = { C("1d4f55"), C("2a6a70"), C("3a8487"), C("5aa5a2") }
  local TC = ramp4("8a3a20", "b0502a", "cc6a3a", "e08c56")                          -- tuile terre cuite chaude
  local DOORW = { C("8a5d33"), C("a87745"), C("c08d52"), C("d6a466") }
  add(Y1, function() AV.obj("maison", Y1 + 1, function()
    cur = "maison"
    castBox(X0, Y0, X1, Y1, 14)
    objAt(X0 - 6, Y0 - 30, X1 + 6, Y1, function(o)
      -- toit de tuiles terre cuite, deux pans, faitage
      local roofB, ridge = 703, 566
      for y = Y0 - 8, roofB do
        local inset = (y < ridge) and math.min(10, math.floor((ridge - y) * 1.2)) or 0
        for x = X0 - 6 + inset, X1 + 6 - inset do
          local cc = roofTex("tiles", TC, x, y, x - X0, y - Y0)
          if y < ridge then cc = (cc == TC[1]) and TC[2] or TC[4] end
          if y == ridge or y == ridge + 1 then cc = TC[1] end
          if x - (X0 - 6 + inset) <= 2 then cc = TC[4] elseif (X1 + 6 - inset) - x <= 3 then cc = TC[1] end
          if y >= roofB - 2 then cc = TC[1] end
          o.p(x, y, cc)
        end
      end
      -- deux lucarnes, cheminee qui fume (a droite), gouttieres
      for _, lx in ipairs({ 1480, 1700 }) do
        o.r(lx - 1, 600, lx + 30, 640, LINE); o.r(lx, 601, lx + 29, 639, PAINT[3])
        for j = 0, 10 do o.h(lx - 3 + j, lx + 32 - j, 600 - j, TC[(j % 2 == 0) and 2 or 3]) end
        window(o, lx + 6, 610, 18, 18, nil, true)
        o.r(lx + 4, 631, lx + 25, 634, C("8a5a34")); for j = 0, 9 do o.p(lx + 5 + j * 2, 630, (j % 2 == 0) and C("c63b2c") or LEAF[3]) end
      end
      o.r(1740, Y0 - 26, 1770, 590, LINE); o.r(1741, Y0 - 25, 1769, 589, C("c4b498")); o.v(1741, Y0 - 25, 589, C("dccfb4")); o.r(1740, Y0 - 26, 1770, Y0 - 20, C("8a7a64"))
      -- facade creme (etage et rez-de-chaussee)
      for y = roofB + 1, Y1 do for x = X0, X1 do
        local cc = PAINT[3]
        if (y - roofB) % 16 == 0 then cc = PAINT[2] end
        if x - X0 <= 1 then cc = PAINT[4] elseif X1 - x <= 1 then cc = PAINT[1] end
        if y >= Y1 - 4 then cc = (y == Y1 - 4) and PAINT[1] or C("b8a888") end
        o.p(x, y, cc)
      end end
      for y = roofB + 1, Y1 - 5 do o.p(X0 + 3, y, C("a8acb0")); o.p(X1 - 3, y, C("a8acb0")) end      -- descentes de gouttiere
      for y = roofB + 2, Y1 - 6, 3 do if hash(1, y, 7501) < 0.6 then o.p(X0 + 5, y, LEAF[2]); o.p(X0 + 6, y + 1, LEAF[3]) end end   -- lierre a l'angle ouest
      -- cinq fenetres de l'etage eclairees, une lueur par piece (ambre, turquoise clair, vert mousse, bleu-violet, cyan pale)
      local GLOW = { C("f6c86a"), C("8ad8d0"), C("a8d07a"), C("9a8ad8"), C("a8e4ec") }
      for j, wx in ipairs({ 1450, 1533, 1616, 1699, 1783 }) do
        local x0 = wx - 18
        o.r(x0 - 1, 711, x0 + 36, 752, LINE)
        o.r(x0, 712, x0 + 35, 751, GLOW[j]); o.r(x0 + 2, 714, x0 + 33, 720, I.lighten(px, GLOW[j], 1.08))
        o.v(x0 + 17, 712, 751, C("f2eee4")); o.v(x0 + 18, 712, 751, C("f2eee4")); o.h(x0, x0 + 35, 731, C("f2eee4"))
        for _, sx in ipairs({ x0 - 7, x0 + 37 }) do o.r(sx, 711, sx + 5, 752, LINE); o.r(sx + 1, 712, sx + 4, 751, TEAL[3]); o.v(sx + 1, 712, 751, TEAL[4]); for yy = 715, 750, 4 do o.h(sx + 1, sx + 4, yy, TEAL[2]) end end
        o.r(x0 - 1, 753, x0 + 36, 756, C("8a5a34")); for jj = 0, 17 do o.p(x0 + jj * 2, 752, (jj % 3 == 0) and C("c63b2c") or LEAF[3]) end
        if j == 2 then o.e(x0 + 9, 722, 5, 5, C("c8a040")); o.e(x0 + 9, 722, 4, 4, GLOW[j]); o.p(x0 + 9, 722, C("2a6a70")) end   -- hublot de la chambre de Poulpette
      end
      -- grande baie du salon (voilage creme, lampe), fenetre de cuisine, petite fenetre
      o.r(1423, 775, 1569, 829, LINE); o.r(1424, 776, 1568, 828, C("f2cc88"))
      for x = 1424, 1568 do if (x // 4) % 3 == 0 then o.v(x, 776, 828, C("f8e6c0")) end end
      for _, mx in ipairs({ 1472, 1520 }) do o.v(mx, 776, 828, C("f2eee4")) end
      o.r(1440, 806, 1446, 828, C("6a4a2a")); o.e(1443, 803, 6, 4, C("f8d890"))
      for j = 0, 30 do local gx, gy = 1426 + math.floor(hash(j, 1, 7510) * 140), 770 + math.floor(hash(j, 2, 7511) * 6); o.p(gx, gy, LEAF[3]); if j % 2 == 0 then o.p(gx, gy + 1, C("9a7ad0")) end end   -- glycine
      window(o, 1664, 780, 64, 32, TEAL, true, C("c63b2c"))
      window(o, 1760, 784, 32, 26, TEAL, false)
      -- auvent de la porte et guirlande d'ampoules chaudes (echo du manege)
      o.r(1580, 806, 1651, 812, LINE); o.r(1581, 807, 1650, 811, TC[3]); o.h(1581, 1650, 807, TC[4])
      for x = 1582, 1650 do local yy = 814 + math.floor(3 * math.sin((x - 1582) / 68 * math.pi) + 0.5); o.p(x, yy, C("5a4632")); if (x - 1582) % 8 == 4 then o.r(x, yy + 1, x + 1, yy + 2, ((x // 8) % 2 == 0) and C("f8d47a") or C("f6b45a")) end end
      -- porte de bois miel a hublot vitre, poignee de laiton, plaque d'ardoise a pictogrammes
      o.r(1599, 816, 1632, 863, LINE); o.r(1600, 817, 1631, 863, DOORW[3]); o.v(1600, 817, 863, DOORW[4]); o.v(1631, 817, 863, DOORW[1])
      for y = 822, 860, 6 do o.h(1603, 1628, y, DOORW[2]) end
      o.e(1615, 830, 5, 5, C("b38f3a")); o.e(1615, 830, 4, 4, C("f6d27a")); o.p(1614, 829, C("fff2c0"))
      o.r(1626, 842, 1628, 845, C("d6b45a"))
      o.r(1640, 836, 1656, 852, LINE); o.r(1641, 837, 1655, 851, C("3a4048")); o.r(1643, 839, 1646, 842, C("c63b2c")); o.p(1644, 838, LEAF[3])
      for x = 1648, 1654 do o.p(x, 846 + ((x % 4 < 2) and 0 or 1), TEAL[4]) end
      -- carillon de coquillages sous l'auvent
      o.h(1590, 1598, 813, C("8a6a4a")); for j = 0, 3 do o.v(1591 + j * 2, 814, 820 + j, C("c8b090")); o.p(1591 + j * 2, 821 + j, C("f2dcc8")) end
      -- derniere rangee : pots de geraniums et banc a gauche, cartons et boite aux lettres a droite
      for j = 0, 2 do local gx = 1478 + j * 14; o.r(gx, 850, gx + 9, 860, C("c47a50")); o.h(gx, gx + 9, 850, C("e3a266")); for jj = 0, 4 do o.p(gx + jj * 2, 848 - (jj % 2), (jj % 2 == 0) and C("c63b2c") or LEAF[3]) end end
      o.r(1530, 846, 1570, 856, LINE); o.r(1531, 847, 1569, 851, PLANK[3]); o.h(1531, 1569, 847, PLANK[4]); o.r(1533, 852, 1535, 856, PLANK[1]); o.r(1565, 852, 1567, 856, PLANK[1])
      for j, bx in ipairs({ 1690, 1712 }) do
        o.r(bx, 840 + j * 2, bx + 18, 860, LINE); o.r(bx + 1, 841 + j * 2, bx + 17, 859, C("c49a5e")); o.h(bx + 1, bx + 17, 841 + j * 2, C("dcb478")); o.v(bx + 9, 841 + j * 2, 859, C("a87a44"))
        if j == 2 then for jj = 0, 5 do o.p(bx + 6 + jj, 838 - (jj % 3), LEAF[3]) end end
      end
      -- Oe3 boite aux lettres adossee, un coin de carte postale (baie bleue, petit palmier) qui depasse
      o.r(1660, 836, 1676, 852, LINE); o.r(1661, 837, 1675, 851, TEAL[2]); o.h(1661, 1675, 837, TEAL[4]); o.r(1663, 842, 1673, 843, C("1a2a2e"))
      o.r(1665, 834, 1672, 841, C("f2e6d0")); o.r(1665, 838, 1672, 841, C("3d8fc4")); o.v(1669, 835, 838, C("7a5a34")); o.p(1668, 834, C("3f7a3a")); o.p(1670, 834, C("3f7a3a"))
      -- X29 fumee de cheminee (volutes blanc casse)
      for j = 0, 3 do
        local fx, fy = 1755 + j * 6, Y0 - 30 - j * 0
        o.e(fx + math.floor(math.sin(j) * 3), Y0 - 29 + j * 0 - j * 7 + 7, 4 - j * 0.5, 3, C("f2efe6")); o.p(fx, fy, C("e2ded4"))
      end
      -- poteaux du filet du trampoline qui depassent du faitage nord-est (le jardin est derriere)
      for j = 0, 2 do o.v(1770 + j * 12, Y0 - 18 - (j % 2) * 3, Y0 - 6, C("d8dcdc")) end
      o.h(1770, 1794, Y0 - 18, C("e8ecec"))
    end, LINE)
  end) end)
end
-- perron (a plat) : deux marches de pierre, dalle centrale claire ; Oe4 petites bottes jaunes citron sur la dalle ouest
cur = "flat"
do
  for y = 864, 895 do for x = 1568, 1663 do
    local cc = ((y - 864) < 6) and C("d8d0c0") or (((y - 864) < 8) and C("a89c88") or C("cfc6b2"))
    if x >= 1598 and x <= 1633 and y > 870 then cc = C("e6dfd0") end
    if x == 1568 or x == 1663 then cc = C("a89c88") end
    S(x, y, cc)
  end end
  d.r(1576, 874, 1579, 882, C("f2e24a")); d.r(1576, 882, 1581, 884, C("f2e24a")); d.p(1576, 874, C("fbf27a"))
  d.r(1584, 875, 1587, 883, C("f2e24a")); d.r(1584, 883, 1589, 885, C("f2e24a")); d.p(1584, 875, C("fbf27a"))
  d.v(1579, 875, 883, C("c8b020")); d.v(1587, 876, 884, C("c8b020"))
  -- parterre de facade (lavande, geraniums) le long de la maison, a plat, sauf devant la porte
  for x = 1412, 1820 do
    if x < 1566 or x > 1666 then
      if hash(x, 1, 7520) < 0.5 then S(x, 866, LEAF[2]) end
      if x % 3 == 0 then S(x, 867, (x % 9 == 0) and C("c63b2c") or ((x % 6 == 0) and C("9a84d0") or LEAF[3])) end
      if x % 7 == 0 then S(x, 869, PEB[2]); S(x + 1, 869, PEB[3]) end
    end
  end
end

-- ================================================================== X28 et §3.7 LES DEUX VOITURES (peintes, solides, tapables)
local function car(kind, X0, Y0)
  local captur = (kind == "captur")
  local body = captur and ramp4("6a6862", "8a8780", "a6a39a", "c4c0b6") or ramp4("2c3036", "3a4048", "4c535c", "68707a")
  local roofc = captur and ramp4("3a3a3c", "4a4a4e", "5a5a60", "707076") or body
  local nose = captur and 1 or -1                        -- museaux tournes vers l'allee centrale (x 1600..1631)
  add(Y0 + 32, function() AV.obj("car_" .. kind, Y0 + 32, function()
    cur = "car_" .. kind
    ellMask(shadow, X0 + 36, Y0 + 32, 34, 4); ellMask(shadow2, X0 + 32, Y0 + 30, 26, 2)
    objAt(X0, Y0 - 10, X0 + 63, Y0 + 31, function(o)
      local function fx(u) return (nose > 0) and (X0 + u) or (X0 + 63 - u) end
      -- carrosserie : bas de caisse, flancs, capot vers le museau
      for u = 2, 61 do
        local top = captur and 4 or 7
        if u > 44 then top = top + math.floor((u - 44) * (captur and 0.45 or 0.55)) end       -- capot qui descend vers l'avant
        if u < 8 then top = top + (8 - u) // 2 end
        for y = Y0 + top, Y0 + 25 do
          local cc = body[3]
          if y < Y0 + top + 2 then cc = body[4] elseif y > Y0 + 20 then cc = body[1] elseif y > Y0 + 16 then cc = body[2] end
          o.p(fx(u), y, cc)
        end
      end
      -- habitacle et vitres (toit plus sombre bi-ton pour le Captur, barres de toit)
      local cab0, cab1 = 10, captur and 42 or 40
      for u = cab0, cab1 do
        local rt = (captur and -8 or -5) + ((u < cab0 + 6) and (cab0 + 6 - u) or 0) + ((u > cab1 - 8) and (u - (cab1 - 8)) or 0)
        for y = Y0 + rt, Y0 + 6 do o.p(fx(u), y, (y < Y0 + rt + 2) and roofc[3] or C("9cbcc8")) end
      end
      for u = cab0 + 2, cab1 - 2 do o.p(fx(u), Y0 + (captur and -1 or 1), C("c8dce4")) end
      o.v(fx((cab0 + cab1) // 2), Y0 - 4, Y0 + 6, roofc[2])
      if captur then o.h(math.min(fx(14), fx(38)), math.max(fx(14), fx(38)), Y0 - 9, C("2a2a2c")) end
      -- roues
      for _, wu in ipairs({ 14, 50 }) do
        o.e(fx(wu), Y0 + 24, captur and 6 or 5.5, 6, C("1e1e22")); o.e(fx(wu), Y0 + 24, 3, 3, C("8a8e92")); o.p(fx(wu) - 1, Y0 + 23, C("c8ccd0"))
      end
      -- poignees, retroviseur, phares/feux
      o.h(math.min(fx(20), fx(24)), math.max(fx(20), fx(24)), Y0 + 12, body[1]); o.h(math.min(fx(32), fx(36)), math.max(fx(32), fx(36)), Y0 + 12, body[1])
      o.r(math.min(fx(42), fx(44)), Y0 + 4, math.max(fx(42), fx(44)), Y0 + 6, body[2])
      if captur then
        o.s(math.min(fx(2), fx(4)), Y0 + 9, { "rr.", "r..", "rr." }, { r = C("d83a2e") })         -- feux arriere en C
        o.r(math.min(fx(58), fx(61)), Y0 + 16, math.max(fx(58), fx(61)), Y0 + 18, C("f2eecc"))
        -- ce qu'elle raconte : cartons kraft par la lunette, tissu coince, empreintes rondes sur le pare-brise
        o.r(math.min(fx(12), fx(18)), Y0 - 2, math.max(fx(12), fx(18)), Y0 + 4, C("c49a5e")); o.h(math.min(fx(12), fx(18)), math.max(fx(12), fx(18)), Y0 + 1, C("a87a44"))
        o.r(math.min(fx(17), fx(19)), Y0 + 15, math.max(fx(17), fx(19)), Y0 + 17, C("c8a050"))
        o.p(fx(38), Y0 + 1, C("e8eef0")); o.p(fx(40), Y0 + 2, C("e8eef0"))
      else
        for j = 0, 2 do o.v(fx(57 + j), Y0 + 13, Y0 + 16, C("f2f2e0")) end                     -- trois griffes lumineuses
        o.r(math.min(fx(2), fx(3)), Y0 + 11, math.max(fx(2), fx(3)), Y0 + 15, C("c82a2a"))
        o.s(fx(22), Y0 - 9, { ".n", "nn", "n." }, { n = C("efe6d0") }); o.s(fx(28), Y0 - 12, { ".n", "nn", "n." }, { n = C("efe6d0") })   -- notes de musique
        o.v(fx(36), Y0 + 8, Y0 + 20, C("3a6aa8")); o.p(fx(36), Y0 + 7, C("2a4a7a"))                -- parapluie bleu ferme
        o.r(math.min(fx(41), fx(43)), Y0 - 1, math.max(fx(41), fx(43)), Y0 + 0, C("c63b2c")); o.p(fx(42), Y0 + 1, C("f8f8f2")); o.p(fx(43), Y0 + 1, C("5ab0e0"))   -- autocollant tricolore
        for u = cab0 + 4, cab1 - 4, 3 do o.p(fx(u), Y0 + 3, C("b8ccd4")) end                       -- vitres embuees
      end
      -- plaque sans caracteres
      o.r(math.min(fx(nose > 0 and 0 or 0), fx(1)), Y0 + 18, math.max(fx(0), fx(1)), Y0 + 21, C("f2f0e6"))
    end, LINE)
  end) end)
end
car("captur", 1472, 928)
car("p208", 1696, 928)

-- ================================================================== DESSIN DU DECOR (trie par la base), OMBRES
table.sort(objs, function(a, b) return a.y < b.y end)
for _, o in ipairs(objs) do o.f() end
local SH, SH2 = {}, {}
local function dark(c0, k)
  return pc.rgba(math.floor(pc.rgbaR(c0) * k + 0.5), math.floor(pc.rgbaG(c0) * k + 0.5), math.min(255, math.floor(pc.rgbaB(c0) * (k + 0.06) + 0.5)), 255)
end
for key in pairs(shadow) do local c0 = sol[key]; if c0 then SH[c0] = SH[c0] or dark(c0, 0.84); sol[key] = SH[c0] end end
for key in pairs(shadow2) do local c0 = sol[key]; if c0 then SH2[c0] = SH2[c0] or dark(c0, 0.9); sol[key] = SH2[c0] end end

-- ================================================================== CONTROLES AU PIXEL
do
  local errs = {}
  -- chaque case solide a son objet en son centre (haie : peinte au sol)
  local want = {}
  for k, t in ipairs(trees) do want[t[2] * TW + t[1]] = "tree_" .. k end
  for k, b in ipairs(DECOR) do for y = b.y0, b.y1 do for x = b.x0, b.x1 do want[y * TW + x] = "house_" .. k end end end
  for y = HOUSE.y0, HOUSE.y1 do for x = HOUSE.x0, HOUSE.x1 do want[y * TW + x] = "maison" end end
  for _, cr in ipairs(CARS) do for x = cr.tx, cr.tx + cr.w - 1 do want[cr.ty * TW + x] = "car_" .. cr.id end end
  for key, name in pairs(want) do
    local tx, ty = key % TW, key // TW
    local m = (ty * T + 16) * W + tx * T + 16
    local hidden = owner[m] and owner[m]:match("^tree_") and (name:match("^house_") or name == "maison")   -- houppier devant une facade (vue 3/4)
    if owner[m] ~= name and not hidden then errs[#errs + 1] = string.format("(%d,%d) %s absent du centre de sa case (%s)", tx, ty, name, tostring(owner[m])) end
  end
  -- eau : chaque case d'eau a de l'eau en son centre, et l'eau peinte reste a 6 px de ses cases
  for ty = 1, TH - 2 do for tx = 0, TW - 1 do
    if tget(tx, ty) == Tile.Shallow and not water[(ty * T + 16) * W + tx * T + 16] then errs[#errs + 1] = string.format("(%d,%d) eau absente", tx, ty) end
  end end
  local nbad = 0
  for key in pairs(water) do
    local x, y = key % W, key // W
    if y >= 32 and y < H - 32 then
      local ok = false
      for _, dd in ipairs({ { 0, 0 }, { 6, 0 }, { -6, 0 }, { 0, 6 }, { 0, -6 }, { 4, 4 }, { -4, 4 }, { 4, -4 }, { -4, -4 } }) do
        if isWaterTile((x + dd[1]) // T, (y + dd[2]) // T) then ok = true; break end
      end
      if not ok then nbad = nbad + 1 end
    end
  end
  if nbad > 0 then errs[#errs + 1] = nbad .. " px d'eau a plus de 6 px de leurs cases" end
  -- points degages : arrivee, sortie de la maison, case du bus (rayon 3 cases sans objet), appuis des voitures
  local function free(x, y, what)
    local o2 = owner[y * W + x]
    if o2 and o2 ~= "flat" then errs[#errs + 1] = what .. " encombre (" .. o2 .. ")" end
  end
  free(208, 848, "arrivee (6, 26)"); free(1616, 880, "sortie de la maison (50, 27)")
  free(1488, 912, "appui du Captur (46, 28)"); free(1712, 912, "appui de la 208 (53, 28)")
  for y = 1360 - 64, 1360 + 64, 2 do for x = 272 - 64, 272 + 64, 2 do
    if (x - 272) ^ 2 + (y - 1360) ^ 2 <= 64 * 64 and owner[y * W + x] and owner[y * W + x] ~= "flat" then errs[#errs + 1] = string.format("objet pres de la case du bus en (%d,%d) (%s)", x, y, owner[y * W + x]); break end
  end end
  if #errs > 0 then error("carte non conforme : " .. table.concat(errs, " ; ", 1, math.min(#errs, 15)), 0) end
  print("[ok] cases solides, eau, points degages")
end

-- ================================================================== SORTIE
local solCv = px.canvas(W, H); solCv.p = sol
local out = app.params.out
local flat = px.save(out .. "/map_moselle", W, H, { { name = "sol", img = px.toImage(solCv) }, { name = "decor", img = px.toImage(decor) } })
-- avant-plan : porte de la maison (50,26) et case du bus (prop_bus 32x56) jamais couvertes
AV.exclude("porte maison", DOOR.tx * T + 16 - 28, (DOOR.ty + 1) * T - 48, DOOR.tx * T + 16 + 28, (DOOR.ty + 1) * T - 1)
AV.exclude("bus", BUS.x * T, (BUS.y + 1) * T - 56, (BUS.x + 1) * T - 1, (BUS.y + 1) * T - 1)
AV.export(out, "map_moselle_avant", { map = "moselle", fond = out .. "/map_moselle.png", forbid = FORBID })
local prev = app.params.preview or out
for _, z in ipairs({
  { "arrivee", 0, 660, 820, 380 }, { "pont", 820, 700, 420, 320 }, { "maison", 1360, 380, 560, 640 }, { "bus", 120, 1180, 320, 340 },
  { "nord_ouest", 340, 200, 640, 560 }, { "est", 1880, 200, 420, 560 }, { "sud_est", 1380, 1020, 900, 460 }, { "sud_ouest", 340, 960, 760, 500 },
}) do px.zoom(prev .. "/map_moselle_" .. z[1] .. "_x2.png", flat, 2, z[2], z[3], z[4], z[5]) end
px.zoom(prev .. "/map_moselle_x1.png", flat, 1, 0, 0, W, H)
local counts, ncol = {}, 0
for y = 0, H - 1 do for x = 0, W - 1 do
  local v = flat:getPixel(x, y)
  if not counts[v] then counts[v] = true; ncol = ncol + 1 end
  if FORBID[v] then error(string.format("teinte reservee #%s en (%d,%d)", FORBID[v], x, y), 0) end
end end
print(string.format("[ok] map_moselle : %dx%d, %d couleurs, 2 calques (sol, decor)", W, H, ncol))
end)
