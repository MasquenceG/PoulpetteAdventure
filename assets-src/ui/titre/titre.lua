-- @livrable
-- Ecran titre (PoulpetteAdventure) : fond `ui_titre_fond` 896x416 et logo
-- `ui_titre_logo` 320x112, en pixels d'interface (brief : README.md de ce
-- dossier ; code : src/game/ui/TitleScreen.ts). L'etoile qui scintille est
-- dessinee a la main : ui_titre_etoile.pxs.
--
--   .\assets-src\build.ps1 -Filtre ui\titre
--   (ou : .\ase.ps1 lua assets-src\ui\titre\titre.lua --out assets-src\ui\titre\build poul=public\assets\poulpette_idle.png)
--
-- Le fond : nuit calme sur la mer juste apres le crepuscule. Ciel en bandes
-- (bleu nuit -> violet -> fine bande orangee), transitions tramees sur 3
-- lignes seulement ; etoiles fixes pales ; lune creme (780,70) r 15 ; mer en
-- bandes qui fonce vers le bas (sombre sous y 330 : boutons et version),
-- reflets en tirets de 1 px, colonne de reflets sous la lune ; silhouette de
-- l'ile des Guilis a l'horizon (x 110-344) : colline, palmier, cabane de
-- Poulpette a la fenetre allumee, ponton et Le Bato. Les 12 places des etoiles
-- qui scintillent (TITLE_TWINKLES, lues dans TitleScreen.ts) restent libres :
-- le build echoue si une etoile fixe, la lune ou l'ile y tombe.
--
-- Le logo : « POULPETTE » sur « ADVENTURE », lettres or (#ffd76a, rampe
-- laiton Y G y), tranche de 2 px vers le bas (v, V), contour prune O de 1 px,
-- fond transparent ; « POULPETTE » ondule comme une vague, deux vaguelettes
-- bleues encadrent « ADVENTURE ». Palette : palette_ui.pxs.
--
-- Sortie : build\ui_titre_fond.(png|aseprite) (calques ciel / mer / ile),
-- build\ui_titre_logo.(png|aseprite) ; controles dans assets-src\.apercu\ :
-- titre_maquette.png (zone visible du telephone 915x412 a densite 2,625, avec
-- logo, etoiles et Poulpette aux positions du moteur), agrandissements x3.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local C, hash = px.hex, px.hash
local W, H, HZ = 896, 416, 208
local out = app.params.out
local prev = app.params.preview or out

-- --------------------------------------------------------- places libres
-- Lues dans TitleScreen.ts (source de verite) : coin haut-gauche des 12
-- etoiles 7x7 qui scintillent.
local TWINK = {}
do
  local src = debug.getinfo(1, "S").source:gsub("^@", "")
  local path = src:match("^(.*)/[^/]*$") .. "/../../../src/game/ui/TitleScreen.ts"
  local f = io.open(path, "r") or error("illisible : " .. path, 0)
  local txt = f:read("a"); f:close()
  local body = txt:match("TITLE_TWINKLES[^=]*=%s*(%b[])") or error("TitleScreen.ts : TITLE_TWINKLES introuvable", 0)
  for x, y in body:gmatch("%[%s*(%d+)%s*,%s*(%d+)%s*%]") do TWINK[#TWINK + 1] = { tonumber(x), tonumber(y) } end
  if #TWINK ~= 12 then error("TITLE_TWINKLES : " .. #TWINK .. " places au lieu de 12", 0) end
  local hz = tonumber(txt:match("const HORIZON%s*=%s*(%d+)"))
  if hz ~= HZ then error("TitleScreen.ts : HORIZON = " .. tostring(hz) .. ", le fond est peint pour " .. HZ, 0) end
end
local function nearTwinkle(x, y, m)
  for _, t in ipairs(TWINK) do
    if x >= t[1] - m and x <= t[1] + 6 + m and y >= t[2] - m and y <= t[2] + 6 + m then return true end
  end
  return false
end

-- ---------------------------------------------------------------- palette
local P = {
  -- ciel, du zenith a l'horizon
  sky = { C("0e1336"), C("131a44"), C("19225a"), C("222a66"), C("2e2f72"), C("41387c"), C("5a4386"), C("7d4f88"), C("a85e7e"), C("d0786c"), C("ec9a6a") },
  -- mer, de l'horizon vers le bas
  sea = { C("5a4386"), C("2f3474"), C("283070"), C("222a62"), C("1c2454"), C("161e48"), C("111839"), C("0c1230") },
  glint = { C("6a5fa6"), C("4a55a0"), C("3b4890"), C("313d7c"), C("273268"), C("1d2754"), C("172046") },
  glintWarm = C("a0688a"),
  star = { C("4f5c9c"), C("7482c4"), C("a8b0e0"), C("e8dfc0") },
  moon = { C("d9c79c"), C("e8d8b0"), C("f4e6c3"), C("fdf6dc") },
  crater = C("e3d2a8"),
  halo = { C("26326e"), C("1b2554") },
  moonRefl = { C("f4e6c3"), C("d9c79c"), C("b8ac96"), C("8f8cae") },
  cloud = { C("4a3e80"), C("5e4a8c"), C("7a5a96") },
  -- ile en contre-jour
  isle = C("1a1838"), isleRim = C("30285a"), isleRim2 = C("463870"),
  bush = C("211e44"),
  beach = C("2a2650"),
  foam = C("6a6aa6"),
  wall = C("231d42"), roof = C("2b1f48"), roofRim = C("44365f"), door = C("110e24"),
  win = C("ffd76a"), winFrame = C("e9893e"), winGlow = C("3c2c4a"), spill = C("2e2446"),
  smoke = { C("3c3870"), C("4c4680") },
  isleRefl = C("181b44"),
  winRefl = { C("ffd76a"), C("c98a3a"), C("8a5a4a") },
  wood = C("1e1a3a"), woodRim = C("3a3064"),
  lantern = C("ffd76a"),
}

-- ------------------------------------------------------------------ ciel
-- bandes : { derniere ligne de la bande } ; transition tramee sur 3 lignes
-- (25 % / 50 % / 75 %) centree sur la frontiere.
local SKY_END = { 56, 96, 128, 152, 170, 184, 194, 200, 204, 206, 207 }
local SEA_END = { 208, 214, 230, 255, 285, 315, 345, 415 }
local function bandAt(ends, y)
  for i, e in ipairs(ends) do if y <= e then return i end end
  return #ends
end
local function dith(ends, cols, x, y, y0)
  local i = bandAt(ends, y)
  -- frontiere au-dessus (bande i-1 -> i) et au-dessous (i -> i+1)
  local lo = (i > 1) and ends[i - 1] or (y0 - 10)
  local hi = ends[i]
  local wide = (hi - lo) >= 5
  if wide and i < #ends and y == hi then
    if (x + y) % 2 == 0 then return cols[i + 1] end            -- 50 %
  elseif wide and i < #ends and y == hi - 1 then
    if (x + 2 * y) % 4 == 0 then return cols[i + 1] end        -- 25 %
  elseif wide and i > 1 and y == lo + 1 then
    if (x + 2 * y) % 4 ~= 0 then return cols[i] else return cols[i - 1] end   -- 75 %
  end
  return cols[i]
end

local sky = px.canvas(W, H)
for y = 0, HZ - 1 do
  for x = 0, W - 1 do sky:set(x, y, dith(SKY_END, P.sky, x, y, 0)) end
end

-- lune et halo
local MX, MY, MR = 780, 70, 15
for y = MY - 22, MY + 22 do
  for x = MX - 22, MX + 22 do
    local dx, dy = x + 0.5 - MX, y + 0.5 - MY
    local d = math.sqrt(dx * dx + dy * dy)
    if d <= MR then
      local nx, ny = dx / MR, dy / MR
      local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
      local I = px.shade(nx, ny, nz)
      sky:set(x, y, px.ramp(I, P.moon, { 0.05, 0.38, 0.72 }))
    elseif d <= MR + 2.2 then sky:set(x, y, P.halo[1])
    elseif d <= MR + 4.6 and not nearTwinkle(x, y, 0) then sky:set(x, y, P.halo[2]) end
  end
end
-- cratères (petites taches de la demi-teinte, cote ombre)
for _, c in ipairs({ { 776, 64, 3, 2 }, { 784, 73, 2, 2 }, { 779, 77, 3, 1 }, { 787, 65, 1, 1 }, { 772, 72, 2, 1 } }) do
  for yy = 0, c[4] - 1 do for xx = 0, c[3] - 1 do sky:set(c[1] + xx, c[2] + yy, P.crater) end end
end

-- nuages en lanieres fines dans la bande violette (lumiere en haut a gauche :
-- liseré clair sur le dessus, corps de la teinte du ciel d'un cran plus clair)
local function cloud(x0, x1, yTop, thick, seed)
  for x = x0, x1 do
    local t = (x - x0) / (x1 - x0)
    local env = math.sin(t * math.pi)
    local th = math.floor(thick * env + px.vnoise(x, 0, 9, seed) * 1.6 + 0.3)
    if th >= 1 then
      local top = yTop + math.floor((1 - env) * 2 + 0.5)
      for y = top, top + th - 1 do
        if not nearTwinkle(x, y, 1) then
          local col = (y == top) and P.cloud[3] or (y == top + th - 1 and th > 2) and P.cloud[1] or P.cloud[2]
          sky:set(x, y, col)
        end
      end
    end
  end
end
cloud(372, 476, 172, 4, 11)
cloud(500, 560, 181, 2, 12)
cloud(612, 742, 162, 3, 13)
cloud(20, 100, 186, 3, 14)
cloud(808, 880, 178, 2, 15)

-- etoiles fixes : pales, surtout de 1 px, quelques petites croix, raréfiees
-- vers l'horizon ; jamais dans une place d'etoile qui scintille ni pres de la
-- lune ou d'un nuage.
local fixed = {}
do
  local n = 0
  for cy = 0, 13 do
    for cx = 0, 37 do
      local x = cx * 24 + math.floor(hash(cx, cy, 3) * 22)
      local y = cy * 14 + math.floor(hash(cx, cy, 4) * 12) + 3
      local keep = hash(cx, cy, 5) < (y < 120 and 0.42 or y < 160 and 0.26 or 0.12)
      if keep and y < 192 and x > 1 and x < W - 2 and not nearTwinkle(x, y, 3) then
        local dx, dy = x - MX, y - MY
        if dx * dx + dy * dy > 26 * 26 and sky:get(x, y) == P.sky[bandAt(SKY_END, y)] then
          local r = hash(cx, cy, 6)
          local kind = (r < 0.07 and y < 150) and "croix" or "point"
          local col = (r > 0.9) and P.star[4] or (r > 0.6) and P.star[3] or (r > 0.3) and P.star[2] or P.star[1]
          if kind == "croix" then
            sky:set(x, y, P.star[3]); sky:set(x - 1, y, P.star[1]); sky:set(x + 1, y, P.star[1]); sky:set(x, y - 1, P.star[1]); sky:set(x, y + 1, P.star[1])
          else
            sky:set(x, y, col)
          end
          fixed[#fixed + 1] = { x, y }
          n = n + 1
        end
      end
    end
  end
  print("[info] etoiles fixes : " .. n)
end

-- ------------------------------------------------------------------- mer
local sea = px.canvas(W, H)
for y = HZ, H - 1 do
  for x = 0, W - 1 do sea:set(x, y, dith(SEA_END, P.sea, x, y, HZ)) end
end
-- reflets : tirets de 1 px, plus longs vers le bas, plus sombres sous y 330
local function glintCol(y)
  if y < 222 then return P.glint[1] elseif y < 245 then return P.glint[2] elseif y < 270 then return P.glint[3]
  elseif y < 300 then return P.glint[4] elseif y < 330 then return P.glint[5] elseif y < 365 then return P.glint[6] end
  return P.glint[7]
end
do
  local row = 0
  local y = HZ + 3
  while y < H - 2 do
    local cell = 30 + math.floor((y - HZ) / 6)
    for cx = 0, W // cell + 1 do
      local hh = hash(cx, row, 21)
      local prob = (y < 330) and 0.42 or 0.22
      if hh < prob then
        local x = cx * cell + math.floor(hash(cx, row, 22) * (cell - 6))
        local len = 2 + math.floor((y - HZ) / 16) + math.floor(hash(cx, row, 23) * 4)
        local col = glintCol(y)
        if y < 216 and hash(cx, row, 24) < 0.4 then col = P.glintWarm end
        for k = 0, len - 1 do sea:set(x + k, y, col) end
        -- un bout plus clair sur les longs tirets proches (lumiere en haut a gauche : a gauche)
        if len >= 6 and y < 300 then sea:set(x, y, P.glint[math.max(1, (y < 245) and 1 or 2)]) end
      end
    end
    y = y + 3 + math.floor((y - HZ) / 60)
    row = row + 1
  end
end
-- colonne de reflets sous la lune
do
  local y, k = HZ + 2, 0
  while y < 312 do
    if hash(k, 0, 31) > 0.18 then
      local w = 3 + math.floor((y - HZ) * 0.16 + hash(k, 0, 32) * 4)
      local cx = MX + math.floor(math.sin(y * 0.9) * 2 + 0.5)
      local col = (y < 236) and P.moonRefl[1] or (y < 262) and P.moonRefl[2] or (y < 288) and P.moonRefl[3] or P.moonRefl[4]
      local gap = (w >= 8) and math.floor(hash(k, 0, 33) * (w - 4)) + 2 or -1
      for xx = 0, w - 1 do
        if xx ~= gap and xx ~= gap + 1 then sea:set(cx - w // 2 + xx, y, col) end
      end
    end
    y = y + 2 + math.floor((y - HZ) / 40)
    k = k + 1
  end
end

-- --------------------------------------------------------------------- ile
local isle = px.canvas(W, H)
-- profil de la colline (haut de la silhouette), interpolation cosinus
local PROF = { { 108, 208 }, { 124, 204 }, { 148, 197 }, { 172, 190 }, { 194, 185 }, { 214, 182 }, { 236, 181 },
  { 258, 182 }, { 278, 188 }, { 298, 196 }, { 316, 203 }, { 332, 208 } }
local function profile(x)
  for i = 1, #PROF - 1 do
    local a, b = PROF[i], PROF[i + 1]
    if x >= a[1] and x <= b[1] then
      local t = (x - a[1]) / (b[1] - a[1])
      t = (1 - math.cos(t * math.pi)) / 2
      return a[2] + (b[2] - a[2]) * t
    end
  end
end
local top = {}
for x = 108, 332 do
  local yt = math.floor(profile(x) + px.vnoise(x, 0, 7, 41) * 1.4 + 0.5)
  top[x] = yt
  for y = yt, HZ - 1 do isle:set(x, y, P.isle) end
end
-- buissons : petites bosses sur le dessus
for _, b in ipairs({ { 132, 3.5 }, { 158, 4.5 }, { 168, 3 }, { 268, 4 }, { 284, 3.5 }, { 304, 3 } }) do
  local bx, r = b[1], b[2]
  local by = top[bx] + 1
  for y = math.floor(by - r), math.floor(by + r) do
    for x = math.floor(bx - r), math.floor(bx + r) do
      local dx, dy = x + 0.5 - bx, y + 0.5 - by
      if dx * dx + dy * dy <= r * r then isle:set(x, y, P.isle) end
    end
  end
end
-- plage : 2 lignes plus claires au pied, et galets
for x = 112, 328 do
  if isle:get(x, HZ - 2) then isle:set(x, HZ - 1, P.beach); if x > 118 and x < 322 then isle:set(x, HZ - 2, P.beach) end end
end

-- palmier : tronc courbe de 2 px, palmes retombantes
local function stroke(cv, pts, w, col)
  for i = 1, #pts - 1 do
    local a, b = pts[i], pts[i + 1]
    local n = math.ceil(math.max(math.abs(b[1] - a[1]), math.abs(b[2] - a[2])) * 2) + 1
    for s = 0, n do
      local t = s / n
      local x, y = a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t
      local ww = type(w) == "table" and (w[1] + (w[2] - w[1]) * ((i - 1 + t) / (#pts - 1))) or w
      for yy = math.floor(y - ww / 2 + 0.5), math.floor(y + ww / 2 - 0.5 + 0.5) do
        for xx = math.floor(x - ww / 2 + 0.5), math.floor(x + ww / 2 - 0.5 + 0.5) do cv:set(xx, yy, col) end
      end
    end
  end
end
local PALM = { 192, top[192] }
stroke(isle, { { 193, PALM[2] + 1 }, { 192, 176 }, { 190, 168 }, { 190, 161 } }, 2, P.isle)
local CROWN = { 190, 159 }
local fronds = {
  { { 190, 159 }, { 183, 156 }, { 177, 158 }, { 174, 162 } },
  { { 190, 159 }, { 184, 160 }, { 180, 165 } },
  { { 190, 159 }, { 197, 155 }, { 203, 157 }, { 206, 161 } },
  { { 190, 159 }, { 196, 161 }, { 199, 166 } },
  { { 190, 159 }, { 187, 153 }, { 182, 151 } },
  { { 190, 159 }, { 194, 153 }, { 199, 152 } },
}
for _, f in ipairs(fronds) do stroke(isle, f, { 3, 1 }, P.isle) end
isle:rect(189, 158, 191, 160, P.isle)

-- cabane de Poulpette : murs, toit a deux pans, cheminee, fenetre allumee, porte
local CB = { x0 = 226, x1 = 249, yTop = 170, yBot = 182 }
isle:rect(CB.x0, CB.yTop, CB.x1, math.max(CB.yBot, top[CB.x0]), P.wall)
for x = CB.x0, CB.x1 do for y = CB.yBot, top[x] do isle:set(x, y, P.wall) end end
-- toit : de y 159 (faitage) a 169, debord de 3 px
local roofTop, roofBot = 160, 169
for y = roofTop, roofBot do
  local t = (y - roofTop) / (roofBot - roofTop)
  local half = 4 + math.floor(t * 12.5 + 0.5)
  local cx = (CB.x0 + CB.x1) / 2
  for x = math.floor(cx - half), math.floor(cx + half) do isle:set(x, y, P.roof) end
end
-- cheminee
isle:rect(242, 157, 244, 163, P.roof)
-- fenetre 5x5 et sa lueur
isle:rect(230, 172, 236, 178, P.winGlow)
isle:rect(231, 173, 235, 177, P.win)
isle:set(233, 173, P.winFrame); isle:set(233, 174, P.winFrame); isle:set(233, 176, P.winFrame); isle:set(233, 177, P.winFrame)
isle:set(231, 175, P.winFrame); isle:set(232, 175, P.winFrame); isle:set(233, 175, P.winFrame); isle:set(234, 175, P.winFrame); isle:set(235, 175, P.winFrame)
-- porte et lanterne
isle:rect(240, 175, 244, 183, P.door)
isle:set(246, 174, P.lantern); isle:set(246, 175, P.winFrame)
-- lumiere au sol devant la porte
for x = 238, 248 do for y = 184, 185 do if isle:get(x, y) == P.isle and (x + y) % 2 == 0 then isle:set(x, y, P.spill) end end end
-- fumee : trois volutes qui montent vers la droite
for i, s in ipairs({ { 245, 153, 1.6 }, { 248, 148, 2.1 }, { 252, 142, 2.5 } }) do
  local col = P.smoke[(i == 3) and 2 or 1]
  for y = math.floor(s[2] - s[3]), math.floor(s[2] + s[3]) do
    for x = math.floor(s[1] - s[3]), math.floor(s[1] + s[3]) do
      local dx, dy = x + 0.5 - s[1], y + 0.5 - s[2]
      if dx * dx + dy * dy <= s[3] * s[3] then isle:set(x, y, col) end
    end
  end
end

-- ponton et Le Bato, a droite de l'ile
isle:rect(310, 202, 346, 203, P.wood)
for _, pxx in ipairs({ 318, 328, 338, 345 }) do isle:rect(pxx, 204, pxx, 207, P.wood) end
-- Le Bato : coque, mat, voile ferlee
local function hull(x0, x1, yTop, yBot)
  for y = yTop, yBot do
    local inset = (y - yTop)
    for x = x0 + inset, x1 - math.floor(inset * 0.6) do isle:set(x, y, P.wood) end
  end
end
hull(350, 368, 203, 207)
isle:rect(358, 186, 358, 202, P.wood)
isle:rect(352, 199, 364, 200, P.wood)
isle:set(358, 185, P.lantern)

-- liserés (lumiere en haut a gauche + lueur du couchant) : tout pixel d'ile
-- dont le voisin du dessus est du ciel prend le liseré, le voisin de gauche
-- aussi sur les pentes montantes.
do
  local rim = {}
  for key, v in pairs(isle.p) do
    local x, y = key % W, key // W
    if v ~= P.win and v ~= P.winFrame and v ~= P.lantern and v ~= P.winGlow and v ~= P.door and v ~= P.smoke[1] and v ~= P.smoke[2] then
      local up = isle:get(x, y - 1)
      local left = isle:get(x - 1, y)
      if not up then rim[#rim + 1] = { x, y, (v == P.roof) and P.roofRim or P.isleRim }
      elseif not left and y < HZ - 2 then rim[#rim + 1] = { x, y, P.isleRim } end
    end
  end
  for _, r in ipairs(rim) do isle:set(r[1], r[2], r[3]) end
  -- deuxieme liseré, plus clair, seulement sur le versant gauche (face a la lumiere)
  for x = 110, 200 do
    local yt = nil
    for y = 150, HZ - 1 do if isle:get(x, y) then yt = y break end end
    if yt and isle:get(x, yt) == P.isleRim and x % 3 ~= 0 then isle:set(x, yt, P.isleRim2) end
  end
end
-- ecume au pied de l'ile (sur la mer)
for x = 104, 372 do
  local onIsle = isle:get(x, HZ - 1)
  if onIsle and hash(x // 3, 0, 51) < 0.55 then sea:set(x, HZ + 1, P.foam) end
end
-- reflets de l'ile et de la fenetre dans l'eau
for y = HZ + 2, HZ + 14 do
  local src = HZ - 1 - math.floor((y - HZ) * 1.6)
  for x = 108, 370 do
    if isle:get(x, src) and not ((y % 2 == 1) and hash(x // 4, y, 52) < 0.45) then
      if sea:get(x, y) ~= P.foam then sea:set(x, y, P.isleRefl) end
    end
  end
end
do
  local y, k = HZ + 3, 0
  while y < HZ + 30 do
    local w = 2 + math.floor(hash(k, 1, 53) * 3)
    local col = (y < HZ + 12) and P.winRefl[1] or (y < HZ + 22) and P.winRefl[2] or P.winRefl[3]
    local x0 = 233 - w // 2 + math.floor(hash(k, 2, 53) * 3) - 1
    for xx = 0, w - 1 do sea:set(x0 + xx, y, col) end
    y = y + 2 + k // 3
    k = k + 1
  end
end

-- ------------------------------------------------------------ controles
do
  local bad = {}
  for _, t in ipairs(TWINK) do
    for y = t[2], t[2] + 6 do
      for x = t[1], t[1] + 6 do
        local v = sky:get(x, y)
        local base = (y < HZ) and P.sky[bandAt(SKY_END, y)] or nil
        local ok = (v == base) or (y < HZ and (v == P.sky[bandAt(SKY_END, y) + 1] or v == P.sky[math.max(1, bandAt(SKY_END, y) - 1)])) or v == P.halo[1] or v == P.halo[2]
        if isle:get(x, y) or not ok then bad[#bad + 1] = string.format("(%d,%d)", x, y) end
      end
    end
  end
  if #bad > 0 then error("places des etoiles qui scintillent encombrees : " .. table.concat(bad, " "), 0) end
  print("[ok] 12 places des etoiles qui scintillent libres (ciel seul)")
  for key in pairs(isle.p) do
    local x, y = key % W, key // W
    if y >= HZ then error(string.format("ile sous l'horizon (%d,%d)", x, y), 0) end
    if x >= 288 and x < 608 and y < 160 then error(string.format("ile dans la zone du logo (%d,%d)", x, y), 0) end
  end
  print("[ok] ile au-dessus de l'horizon, hors de la zone du logo")
end

-- ----------------------------------------------------------------- logo
local LW, LH = 320, 112
local GOLD = { rimTL = C("fbe7a0"), face = C("ffd76a"), low = C("efc321"), t1 = C("da9926"), t2 = C("8f5a17") }
local CREAM = { rimTL = C("fdf9e6"), face = C("f7eecb"), low = C("e3cfae"), t1 = C("c9a98f"), t2 = C("7e5560"), inner = C("a77a73") }
local O = C("2a1c24")
local WHITE = C("ffffff")

local function arc(cu, cv, ru, rv, a0, a1, n)
  local pts = {}
  n = n or 18
  for i = 0, n do
    local a = math.rad(a0 + (a1 - a0) * i / n)
    pts[#pts + 1] = { cu + ru * math.cos(a), cv + rv * math.sin(a) }
  end
  return pts
end
local function cat(...)
  local r = {}
  for _, l in ipairs({ ... }) do for _, p in ipairs(l) do r[#r + 1] = p end end
  return r
end
-- glyphes : traits (polylignes) en coordonnees normalisees de la ligne
-- mediane, 0..1 dans la boite (y vers le bas) ; wf = largeur / hauteur
local GL = {
  P = { wf = 0.64, s = { cat({ { 0, 1 }, { 0, 0 }, { 0.42, 0 } }, arc(0.42, 0.3, 0.58, 0.3, -90, 90), { { 0.42, 0.6 }, { 0, 0.6 } }) } },
  O = { wf = 0.80, s = { arc(0.5, 0.5, 0.5, 0.5, 0, 360, 40) } },
  U = { wf = 0.70, s = { cat({ { 0, 0 } }, arc(0.5, 0.5, 0.5, 0.5, 180, 0), { { 1, 0 } }) } },
  L = { wf = 0.56, s = { { { 0, 0 }, { 0, 1 }, { 1, 1 } } } },
  E = { wf = 0.58, s = { { { 1, 0 }, { 0, 0 }, { 0, 1 }, { 1, 1 } }, { { 0, 0.5 }, { 0.8, 0.5 } } } },
  T = { wf = 0.70, s = { { { 0, 0 }, { 1, 0 } }, { { 0.5, 0 }, { 0.5, 1 } } } },
  A = { wf = 0.74, s = { { { 0, 1 }, { 0.36, 0 }, { 0.64, 0 }, { 1, 1 } }, { { 0.16, 0.64 }, { 0.84, 0.64 } } } },
  D = { wf = 0.70, s = { cat({ { 0.4, 0 }, { 0, 0 }, { 0, 1 }, { 0.4, 1 } }, arc(0.4, 0.5, 0.6, 0.5, 90, -90)) } },
  V = { wf = 0.74, s = { { { 0, 0 }, { 0.5, 1 }, { 1, 0 } } } },
  N = { wf = 0.70, s = { { { 0, 1 }, { 0, 0 }, { 1, 1 }, { 1, 0 } } } },
  R = { wf = 0.68, s = { cat({ { 0, 1 }, { 0, 0 }, { 0.42, 0 } }, arc(0.42, 0.3, 0.58, 0.3, -90, 90), { { 0.42, 0.6 }, { 0, 0.6 } }), { { 0.4, 0.6 }, { 1, 1 } } } },
}
local function segDist(px_, py_, ax, ay, bx, by)
  local dx, dy = bx - ax, by - ay
  local l2 = dx * dx + dy * dy
  local t = (l2 > 0) and math.max(0, math.min(1, ((px_ - ax) * dx + (py_ - ay) * dy) / l2)) or 0
  local qx, qy = ax + t * dx - px_, ay + t * dy - py_
  return math.sqrt(qx * qx + qy * qy)
end
-- face : table key -> { mat = GOLD|BLUE, rel = position verticale 0..1 dans la ligne }
local face = {}
local function rasterGlyph(ch, x0, y0, h, r, mat)
  local g = GL[ch] or error("glyphe absent : " .. ch, 0)
  local w = math.floor(h * g.wf + 0.5)
  local segs = {}
  for _, s in ipairs(g.s) do
    for i = 1, #s - 1 do
      local a, b = s[i], s[i + 1]
      segs[#segs + 1] = { x0 + r + a[1] * (w - 2 * r), y0 + r + a[2] * (h - 2 * r), x0 + r + b[1] * (w - 2 * r), y0 + r + b[2] * (h - 2 * r) }
    end
  end
  for y = y0 - 1, y0 + h do
    for x = x0 - 1, x0 + w do
      local best = 1e9
      for _, sg in ipairs(segs) do
        local d = segDist(x + 0.5, y + 0.5, sg[1], sg[2], sg[3], sg[4])
        if d < best then best = d end
      end
      if best <= r and x >= 0 and y >= 0 and x < LW and y < LH then
        face[y * LW + x] = { mat = mat, rel = (y - y0) / h }
      end
    end
  end
  return w
end
local function lineWidth(txt, h, gap)
  local w = 0
  for i = 1, #txt do w = w + math.floor(h * GL[txt:sub(i, i)].wf + 0.5) + ((i < #txt) and gap or 0) end
  return w
end
local L1, L1H, L1R, L1GAP, L1Y = "POULPETTE", 46, 5.7, 4, 5
local L2, L2H, L2R, L2GAP, L2Y = "ADVENTURE", 30, 4.4, 3, 66
local BOUNCE = { 1, -1, -2, -1, 1, 2, 1, -1, -1 }   -- « POULPETTE » ondule
do
  local w1 = lineWidth(L1, L1H, L1GAP)
  local x = math.floor((LW - w1) / 2)
  for i = 1, #L1 do
    x = x + rasterGlyph(L1:sub(i, i), x, L1Y + 2 + BOUNCE[i], L1H, L1R, GOLD) + L1GAP
  end
  local w2 = lineWidth(L2, L2H, L2GAP)
  x = math.floor((LW - w2) / 2)
  local l2x0 = x
  for i = 1, #L2 do
    x = x + rasterGlyph(L2:sub(i, i), x, L2Y, L2H, L2R, GOLD) + L2GAP
  end
  print(string.format("[info] logo : POULPETTE %d px, ADVENTURE %d px de large", w1, w2))
  -- deux petits tentacules de Poulpette encadrent « ADVENTURE » : tige qui
  -- part du mot, puis spirale qui s'enroule vers le haut (face interieure
  -- mauve, comme les tentacules du sprite) ; miroir a gauche.
  local function tentacle(xb, yb, dir)
    local pts = {}   -- { x, y, rayon du trait, centre de spirale ou nil, rayon de spirale }
    local stem = { { 0, -1 }, { 5, 1.4 }, { 10, 2.4 } }
    for i, p in ipairs(stem) do pts[#pts + 1] = { p[1], p[2], 3.1 - 0.15 * (i - 1) } end
    local scx, scy = 14, -6.6
    local N = 36
    for i = 1, N do
      local t = i / N
      local th = math.rad(104 - 470 * t)
      local R = 9.2 - 6.4 * t
      pts[#pts + 1] = { scx + R * math.cos(th), scy + R * math.sin(th), 2.8 - 1.7 * t, R }
    end
    local segs = {}
    for i = 1, #pts - 1 do
      local a, b = pts[i], pts[i + 1]
      segs[#segs + 1] = { xb + dir * a[1], yb + a[2], xb + dir * b[1], yb + b[2], (a[3] + b[3]) / 2, b[4] }
    end
    local cx, cy = xb + dir * scx, yb + scy
    local ys, ye = math.floor(yb - 20), math.floor(yb + 6)
    for y = ys, ye do
      for xx = math.floor(math.min(xb, xb + dir * 30)) - 1, math.floor(math.max(xb, xb + dir * 30)) + 1 do
        local best, bs = 1e9, nil
        for _, sg in ipairs(segs) do
          local d = segDist(xx + 0.5, y + 0.5, sg[1], sg[2], sg[3], sg[4]) - sg[5]
          if d < best then best, bs = d, sg end
        end
        if best <= 0 and xx >= 0 and xx < LW then
          local inner = false
          if bs[6] then
            local dx, dy = xx + 0.5 - cx, y + 0.5 - cy
            inner = math.sqrt(dx * dx + dy * dy) < bs[6] - 0.6
          end
          face[y * LW + xx] = { mat = CREAM, rel = (y - ys) / (ye - ys), inner = inner }
        end
      end
    end
  end
  tentacle(l2x0 - 11, L2Y + L2H * 0.78, -1)
  tentacle(l2x0 + w2 + 10, L2Y + L2H * 0.78, 1)
end
-- bouche les trous d'1 px laisses par l'echantillonnage des arcs
-- rendu : face (liseré clair en haut a gauche, bas plus fonce), tranche 2 px, contour O
local logo = px.canvas(LW, LH)
local function isFace(x, y) return face[y * LW + x] ~= nil and x >= 0 and y >= 0 and x < LW and y < LH end
for key, f in pairs(face) do
  local x, y = key % LW, key // LW
  local m = f.mat
  local col
  if f.inner then col = m.inner
  elseif not isFace(x, y - 1) or not isFace(x - 1, y) then col = m.rimTL
  elseif f.rel > 0.64 then col = m.low
  else col = m.face end
  logo:set(x, y, col)
end
-- tranche
for key, f in pairs(face) do
  local x, y = key % LW, key // LW
  for d = 1, 2 do
    if not isFace(x, y + d) and y + d < LH then
      local cur = logo:get(x, y + d)
      if cur == nil or cur == f.mat.t2 then logo:set(x, y + d, (d == 1) and f.mat.t1 or f.mat.t2) end
    else break end
  end
end
-- petits reflets blancs (2 px) dans le haut-gauche de quelques lettres de POULPETTE
-- contour
do
  local ol = {}
  for y = 0, LH - 1 do
    for x = 0, LW - 1 do
      if logo:get(x, y) == nil then
        if logo:get(x - 1, y) or logo:get(x + 1, y) or logo:get(x, y - 1) or logo:get(x, y + 1) then ol[#ol + 1] = { x, y } end
      end
    end
  end
  for _, p in ipairs(ol) do logo:set(p[1], p[2], O) end
  -- bords du cadre libres
  for x = 0, LW - 1 do if logo:get(x, 0) or logo:get(x, LH - 1) then error("logo : touche le bord haut/bas", 0) end end
  for y = 0, LH - 1 do if logo:get(0, y) or logo:get(LW - 1, y) then error("logo : touche le bord gauche/droit", 0) end end
  local y0, y1 = LH, 0
  for key in pairs(logo.p) do local y = key // LW; if y < y0 then y0 = y end; if y > y1 then y1 = y end end
  print(string.format("[ok] logo dans son cadre (lignes %d a %d)", y0, y1))
end

-- --------------------------------------------------------------- sorties
local fond = px.save(out .. "/ui_titre_fond", W, H, {
  { name = "ciel", img = px.toImage(sky) },
  { name = "mer", img = px.toImage(sea) },
  { name = "ile", img = px.toImage(isle) },
})
local logoImg = px.save(out .. "/ui_titre_logo", LW, LH, { { name = "logo", img = px.toImage(logo) } })

-- palette fermee : nombre de teintes
local function ncolors(img)
  local seen, n = {}, 0
  for y = 0, img.height - 1 do for x = 0, img.width - 1 do
    local v = img:getPixel(x, y)
    if px.pc.rgbaA(v) ~= 0 and px.pc.rgbaA(v) ~= 255 then error("alpha partiel", 0) end
    if not seen[v] then seen[v] = true; n = n + 1 end
  end end
  return n
end
print(string.format("[info] fond : %d teintes, logo : %d teintes", ncolors(fond), ncolors(logoImg)))

-- maquette : la zone visible du telephone vise (915x412, densite 2,625 :
-- canvas 2402x1082, k = 3, fond a l'echelle 3, decale de -143,-83 pixels
-- reels), ramenee a 1 pixel de fond = 1 pixel : x 48..847, y 28..387 ; logo
-- a (288,46), Poulpette x2 centree (448) haut a 179, etoiles image « pleine ».
do
  local VX, VY, VW, VH = 48, 28, 800, 360
  local m = Image(VW, VH, ColorMode.RGB)
  for y = 0, VH - 1 do for x = 0, VW - 1 do m:drawPixel(x, y, fond:getPixel(VX + x, VY + y)) end end
  local function blit(img, sx, sy, sw, sh, dx, dy, k)
    for y = 0, sh * k - 1 do for x = 0, sw * k - 1 do
      local v = img:getPixel(sx + x // k, sy + y // k)
      if px.pc.rgbaA(v) > 0 then
        local X, Y = dx + x - VX, dy + y - VY
        if X >= 0 and Y >= 0 and X < VW and Y < VH then m:drawPixel(X, Y, v) end
      end
    end end
  end
  if app.fs.isFile(out .. "/../ui_titre_etoile.pxs") or true then
    local starImg = Image(7, 7, ColorMode.RGB)
    local Sx = { "......." , "...a...", "...A...", ".aAAAa.", "...A...", "...a...", "......." }
    for y = 1, 7 do for x = 1, 7 do
      local c = Sx[y]:sub(x, x)
      if c == "A" then starImg:drawPixel(x - 1, y - 1, C("fff6d8")) elseif c == "a" then starImg:drawPixel(x - 1, y - 1, C("b9c4ee")) end
    end end
    for _, t in ipairs(TWINK) do blit(starImg, 0, 0, 7, 7, t[1], t[2], 1) end
  end
  local poul = app.params.poul
  if not poul then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    poul = src:match("^(.*)/[^/]*$") .. "/../../../public/assets/poulpette_idle.png"
  end
  if app.fs.isFile(poul) then
    local pimg = px.loadImage(poul)
    blit(pimg, 0, 0, 48, 48, 448 - 48, 179, 2)
  end
  blit(logoImg, 0, 0, LW, LH, 288, 46, 1)
  px.savePng(prev .. "/titre_maquette.png", m)
  px.zoom(prev .. "/titre_maquette_x2.png", m, 2, 0, 0, VW, VH)
  px.zoom(prev .. "/titre_ile_x4.png", fond, 4, 100, 140, 280, 80)
  px.zoom(prev .. "/titre_lune_x4.png", fond, 4, 730, 30, 110, 90)
  px.zoom(prev .. "/titre_mer_x3.png", fond, 3, 560, 200, 300, 200)
  px.zoom(prev .. "/titre_logo_x3.png", logoImg, 3)
end
print("[ok] " .. (app.params.host_out or out) .. "\\ui_titre_fond.png, ui_titre_logo.png")
end)
