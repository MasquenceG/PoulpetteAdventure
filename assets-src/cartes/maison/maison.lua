-- @livrable
-- Maison de Poulpette, piece du niveau 1 (PoulpetteAdventure), en vrai pixel art.
--
--   .\assets-src\build.ps1 -Filtre maison
--   (ou : .\ase.ps1 lua assets-src\cartes\maison\maison.lua --out assets-src\cartes\maison\build)
--
-- 448x288 : 14x9 cases de 32, 1 pixel = 1 unite monde. Composition decalquee
-- de l'ancienne carte IA (reference\map_maison_ia.png) : murs en "boite" vue
-- de dessus (onglets a 45 degres aux coins), plancher de planches claires,
-- lit a couette a losanges en haut a gauche, etagere et cadre au mur du fond,
-- etabli et ses outils en haut a droite, tapis rond de corde spiralee au
-- centre, porte et paillasson au milieu du mur du bas.
--
-- La grille est recalculee exactement comme HomeInterior.ts (niveau 1, le seul
-- utilise tant que l'amelioration de la maison est desactivee), puis comparee
-- case par case a grille_maison.json, exportee du jeu par :
--   docker run --rm -v "${PWD}:/app" -w /app node:20-slim sh -c "npx --yes tsx assets-src/cartes/dump_map.ts maison" > assets-src\cartes\maison\grille_maison.json
-- (a refaire si HomeInterior.ts change). Au moindre ecart (cases ou points
-- d'interaction : arrivee, lit, etabli), le build echoue. Un second controle
-- verifie au pixel que les murs peints couvrent exactement les cases de mur
-- (collision), que la porte tombe sur la case de sortie, et que lit, etabli et
-- tapis sont poses sur leurs cases (le tap sur le lit ou l'etabli vise le
-- centre de leur premiere case, dans un rayon de 32).
--
-- Sortie : build\map_maison.aseprite (calques sol / decor), build\map_maison.png
-- (livre dans public/assets/), agrandissements de controle dans
-- assets-src\.apercu\.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local TW, TH, T = 14, 9, 32
local W, H = TW * T, TH * T

-- ------------------------------------------------------------------ grille
-- Recopie de HomeInterior.generate() pour houseLevel = 1.
local Floor, Wall, Bed, Workbench, Rug, Exit = 7, 8, 9, 10, 11, 13
local tiles = {}
local function set(x, y, t) tiles[y * TW + x] = t end
for y = 0, TH - 1 do
  for x = 0, TW - 1 do
    local border = x == 0 or y == 0 or x == TW - 1 or y == TH - 1
    set(x, y, border and Wall or Floor)
  end
end
local doorX = TW // 2
set(doorX, TH - 1, Exit)
set(2, 2, Bed); set(3, 2, Bed)
set(TW - 4, 2, Workbench); set(TW - 3, 2, Workbench)
local rug, rx0, ry0 = 2, TW // 2 - 1, TH // 2
for y = ry0, ry0 + rug - 1 do for x = rx0, rx0 + rug - 1 do set(x, y, Rug) end end
local POINTS = {
  spawn = { (doorX + 0.5) * T, (TH - 2 + 0.5) * T },
  bed = { 2.5 * T, 2.5 * T },
  workbench = { (TW - 4 + 0.5) * T, 2.5 * T },
}

-- controle 1 : grille et points identiques a ceux du jeu
do
  local path = app.params.grille
  if not path then
    local src = debug.getinfo(1, "S").source:gsub("^@", "")
    path = src:match("^(.*)/[^/]*$") .. "/grille_maison.json"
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
  for name, p in pairs(POINTS) do
    local jx, jy = txt:match('"' .. name .. '":{"x":([%d%.]+),"y":([%d%.]+)}')
    if not jx then ecarts[#ecarts + 1] = "point " .. name .. " absent"
    elseif tonumber(jx) ~= p[1] or tonumber(jy) ~= p[2] then
      ecarts[#ecarts + 1] = string.format("point %s jeu=(%s,%s) script=(%g,%g)", name, jx, jy, p[1], p[2])
    end
  end
  if #ecarts > 0 then error("grille differente du jeu : " .. table.concat(ecarts, " ; "), 0) end
  print("[ok] grille identique au jeu (" .. i .. " cases, points arrivee/lit/etabli)")
end

-- ------------------------------------------------------------------ outils
local hash, C = px.hash, px.hex
local OUT = C("1d1512")       -- contour de la piece
local LINE = C("2e1a10")      -- contour des meubles

-- ------------------------------------------------------------------ palette
local P = {
  -- plancher : planches de bois clair
  flSeam = C("9a6238"), flDk = C("b37646"), flBase = C("cb935a"), flAlt = C("c58b54"), flAlt2 = C("d09a61"), flLt = C("dcaa6f"),
  -- mur du fond (face vers nous)
  twCap = C("4d2e1d"), twCapLt = C("6b4430"), twSeam = C("4a2a1b"), twDk = C("663e28"), twBase = C("7a4d31"), twLt = C("8e5c3b"),
  twBoard = C("4a2a1b"), twBoardLt = C("9c6a45"),
  -- murs de cote : gauche a l'ombre (face tournee a droite), droite eclaire
  lwBase = C("5d3825"), lwDk = C("4a2c1d"), lwLt = C("6b4430"),
  rwBase = C("74492f"), rwDk = C("5d3825"), rwLt = C("85573a"),
  capL = C("6b4430"), capR = C("85573a"),
  -- mur du bas (planches verticales)
  bwBase = C("5c3725"), bwSeam = C("3b2116"), bwLt = C("6f4630"), bwCap = C("8a5a3a"), bwCapLt = C("a06c47"),
  miter = C("2a1a12"),
  -- porte
  doorDark = C("241611"), doorDark2 = C("1a100c"), post = C("a8743f"), postLt = C("c48a50"), postDk = C("7a4c2a"),
}
local SHADE = {
  [P.flSeam] = C("84522d"), [P.flDk] = C("9c643a"), [P.flBase] = C("b07a48"), [P.flAlt] = C("aa7444"), [P.flAlt2] = C("b5804d"), [P.flLt] = C("c08d57"),
  [P.twSeam] = C("3b2116"), [P.twDk] = C("553321"), [P.twBase] = C("663e28"), [P.twLt] = C("774b31"),
}
-- ombre plus profonde (contre le mur, sous les meubles)
local SHADE2 = {
  [P.flSeam] = C("744726"), [P.flDk] = C("8a5733"), [P.flBase] = C("9c6a3e"), [P.flAlt] = C("98673c"), [P.flAlt2] = C("a06f42"), [P.flLt] = C("aa784a"),
}

-- ------------------------------------------------------------------ zones
-- Murs en "boite" vue de dessus : quatre trapezes separes par des onglets a
-- 45 degres dans les coins. Chaque zone reste dans les cases de mur.
local FX0, FY0, FX1, FY1 = T, T, W - T - 1, H - T - 1   -- plancher : 32..415 x 32..255
local function region(x, y)
  if x >= FX0 and x <= FX1 and y >= FY0 and y <= FY1 then return "floor" end
  if y < FY0 and x >= y and x <= W - 1 - y then return "top" end
  if y > FY1 and x >= (H - 1 - y) and x <= W - 1 - (H - 1 - y) then return "bottom" end
  if x < FX0 then return "left" end
  return "right"
end

local sol = {}
local reg = {}
local function S(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then sol[y * W + x] = c end end

-- plancher ----------------------------------------------------------------
-- planches horizontales de 16 (deux par case), joints decales, veinage
-- clairseme ; une planche = une teinte legerement differente.
local PLANK = 16
local function plankInfo(x, y)
  local p = (y - FY0) // PLANK
  local r = (y - FY0) % PLANK
  -- joints de bout : longueur 72 a 120, decalee par planche
  local off = math.floor(hash(p, 1, 300) * 90)
  local xx = x - FX0 + off
  local seg, start = 0, 0
  while true do
    local len = 104 + math.floor(hash(p, seg, 301) * 72)
    if xx < start + len then break end
    start = start + len; seg = seg + 1
  end
  return p, r, seg, xx - start
end
for y = 0, H - 1 do
  for x = 0, W - 1 do
    local g = region(x, y)
    reg[y * W + x] = g
    if g == "floor" then
      local p, r, seg, u = plankInfo(x, y)
      local tone = hash(p, seg, 302)
      local col = (tone < 0.34) and P.flAlt or ((tone < 0.67) and P.flBase or P.flAlt2)
      if r == PLANK - 1 then col = P.flSeam
      elseif r == 0 then col = P.flLt
      elseif u == 0 then col = P.flSeam
      elseif u == 1 then col = P.flLt
      else
        -- veinage : traits courts, un peu plus sombres
        local gx = (x + p * 37) // 11
        if r >= 3 and r <= PLANK - 4 and hash(gx, y, 303) < 0.05 then col = P.flDk end
      end
      S(x, y, col)
    end
  end
end
-- veinage : allonger les traits (un trait = 4 a 9 px)
for y = FY0, FY1 do
  for x = FX1, FX0, -1 do
    local i = y * W + x
    if sol[i] == P.flDk then
      local len = 3 + math.floor(hash(x, y, 304) * 6)
      for k = 1, len do
        local j = i + k
        local c = sol[j]
        if c == P.flBase or c == P.flAlt or c == P.flAlt2 then sol[j] = P.flDk else break end
      end
    end
  end
end
-- quelques noeuds du bois
for k = 1, 22 do
  local x = FX0 + 6 + math.floor(hash(k, 1, 305) * (FX1 - FX0 - 12))
  local y = FY0 + 4 + math.floor(hash(k, 2, 305) * (FY1 - FY0 - 8))
  local _, r = plankInfo(x, y)
  if r >= 4 and r <= PLANK - 5 then
    S(x, y, P.flSeam); S(x + 1, y, P.flSeam); S(x - 1, y, P.flDk); S(x + 2, y, P.flDk); S(x, y - 1, P.flDk); S(x + 1, y + 1, P.flDk)
  end
end

-- mur du fond -------------------------------------------------------------
-- rangee 0 : contour ; 1..2 : dessus du mur ; 3..28 : lambris horizontal ;
-- 29..31 : plinthe.
local TOP_PLANKS = { { 3, 9 }, { 10, 16 }, { 17, 23 }, { 24, 28 } }
for y = 0, FY0 - 1 do
  for x = 0, W - 1 do
    if reg[y * W + x] == "top" then
      local col
      if y == 0 then col = OUT
      elseif y <= 2 then col = (y == 1) and P.twCapLt or P.twCap
      elseif y >= 29 then col = (y == 29) and P.twBoardLt or P.twBoard
      else
        for k, pl in ipairs(TOP_PLANKS) do
          if y >= pl[1] and y <= pl[2] then
            local off = math.floor(hash(k, 1, 310) * 80)
            local u = (x + off) % 104
            if y == pl[2] then col = P.twSeam
            elseif y == pl[1] then col = P.twLt
            elseif u == 0 then col = P.twSeam
            elseif u == 1 then col = P.twLt
            else
              col = P.twBase
              if hash((x + k * 13) // 9, y, 311) < 0.10 then col = P.twDk end
            end
          end
        end
      end
      S(x, y, col)
    end
  end
end

-- murs de cote ------------------------------------------------------------
-- x 0 : contour ; 1..2 : dessus du mur ; 3 : arete ; 4..30 : lambris
-- (panneaux de 32 de haut) ; 31 : angle avec le plancher. Symetrique a droite.
for y = 0, H - 1 do
  for x = 0, W - 1 do
    local g = reg[y * W + x]
    if g == "left" or g == "right" then
      local d = (g == "left") and x or (W - 1 - x)   -- distance au bord exterieur
      local base, dk, lt, cap = P.lwBase, P.lwDk, P.lwLt, P.capL
      if g == "right" then base, dk, lt, cap = P.rwBase, P.rwDk, P.rwLt, P.capR end
      local col
      if d == 0 then col = OUT
      elseif d <= 2 then col = cap
      elseif d == 3 then col = P.miter
      elseif d == T - 1 then col = dk
      else
        local r = (y + 12) % 32
        if r == 0 then col = dk
        elseif r == 1 then col = lt
        else
          col = base
          if (d == 9 or d == 20) and hash(y // 5, d, 320) < 0.5 then col = dk end
        end
      end
      S(x, y, col)
    end
  end
end

-- mur du bas --------------------------------------------------------------
-- rangee 256 : dessus du mur (eclaire) ; planches verticales de 24 ; derniere
-- rangee : contour.
for y = FY1 + 1, H - 1 do
  for x = 0, W - 1 do
    if reg[y * W + x] == "bottom" then
      local col
      if y == H - 1 then col = OUT
      elseif y == FY1 + 1 then col = P.bwCapLt
      elseif y == FY1 + 2 then col = P.bwCap
      elseif y == FY1 + 3 then col = P.bwSeam
      else
        local u = (x - FX0) % 24
        if u == 0 or u == 23 then col = P.bwSeam
        elseif u == 1 then col = P.bwLt
        else col = P.bwBase end
      end
      S(x, y, col)
    end
  end
end

-- onglets des coins (aretes a 45 degres)
for k = 0, T - 1 do
  S(k, k, P.miter); S(W - 1 - k, k, P.miter)
  S(k, H - 1 - k, P.miter); S(W - 1 - k, H - 1 - k, P.miter)
end

-- porte (case de sortie : x 224..255, mur du bas) -------------------------
local DX0 = doorX * T
local door = {}
do
  local ox0, ox1 = DX0 + 4, DX0 + T - 5         -- ouverture 228..251
  for y = FY1 + 1, H - 1 do
    for x = DX0 + 1, DX0 + T - 2 do
      local col
      if x < ox0 or x > ox1 then
        -- montants : face eclairee a gauche
        local d = (x < ox0) and (x - DX0 - 1) or (DX0 + T - 2 - x)
        col = (d == 0) and LINE or ((x < ox0) and ((d == 1) and P.postLt or P.post) or ((d == 1) and P.postDk or P.post))
      elseif y <= FY1 + 2 then
        col = (y == FY1 + 1) and P.postLt or P.post        -- seuil
      else
        col = (y <= FY1 + 5) and P.doorDark2 or P.doorDark
        door[y * W + x] = true
      end
      S(x, y, col)
    end
  end
  -- lumiere du dehors, en bas de l'ouverture : un peu d'herbe des Guilis
  local GR, GR2 = C("4a8a33"), C("3f7a2d")
  for x = ox0, ox1 do
    for y = H - 4, H - 1 do
      local c = (y == H - 4) and GR2 or GR
      if y == H - 4 and hash(x, 1, 330) < 0.5 then c = P.doorDark end
      S(x, y, c)
    end
  end
end

-- ------------------------------------------------------------------ decor
local decorCv = px.canvas(W, H)
local owner = {}                -- pixel -> meuble (controle 2)
local shadow, shadow2 = {}, {}  -- ombres portees sur le plancher (normale, profonde)
local cur = "decor"
local function dput(x, y, col)
  x, y = math.floor(x), math.floor(y)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  decorCv.p[y * W + x] = col
  owner[y * W + x] = col and cur or nil
end
local function drect(x0, y0, x1, y1, col) for y = y0, y1 do for x = x0, x1 do dput(x, y, col) end end end
local function dline(x0, y0, x1, y1, col)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
  for k = 0, n do
    local t = (n == 0) and 0 or k / n
    dput(math.floor(x0 + (x1 - x0) * t + 0.5), math.floor(y0 + (y1 - y0) * t + 0.5), col)
  end
end
local function shadeRect(mask, x0, y0, x1, y1)
  for y = y0, y1 do for x = x0, x1 do if x >= 0 and y >= 0 and x < W and y < H then mask[y * W + x] = true end end end
end
-- pose une piece dessinee dans une petite toile locale, avec son contour 1 px
-- (4-voisinage) dans la teinte LINE
local function piece(cv, ox, oy, outline)
  local w, h = cv.w, cv.h
  for y = -1, h do
    for x = -1, w do
      local v = cv:get(x, y)
      if v then dput(ox + x, oy + y, v)
      elseif outline ~= false then
        if cv:get(x + 1, y) or cv:get(x - 1, y) or cv:get(x, y + 1) or cv:get(x, y - 1) then dput(ox + x, oy + y, outline or LINE) end
      end
    end
  end
end

-- ombre des murs sur le plancher (lumiere en haut a gauche) ----------------
shadeRect(shadow2, FX0, FY0, FX1, FY0 + 1)          -- sous le mur du fond
shadeRect(shadow, FX0, FY0 + 2, FX1, FY0 + 4)
shadeRect(shadow2, FX0, FY0, FX0 + 1, FY1)           -- contre le mur de gauche
shadeRect(shadow, FX0 + 2, FY0, FX0 + 4, FY1)

-- lit (cases (2,2) et (3,2) : x 64..127, y 64..95) -------------------------
-- tete de lit a gauche, oreiller blanc, drap replie, couette a losanges,
-- pied de lit a droite ; le cote avant (sud) montre le bois du cadre.
local WOOD = { C("4f2d17"), C("6b3f22"), C("8e5630"), C("b57640") }
local WOOD_LT = C("c9884c")
cur = "bed"
do
  local BX0, BY0 = 50, 51            -- coin haut gauche de la piece
  local w, h = 82, 56                -- x 50..131, y 51..106
  local cv = px.canvas(w, h)
  local function R(x0, y0, x1, y1, c) cv:rect(x0 - BX0, y0 - BY0, x1 - BX0, y1 - BY0, c) end
  local function Pt(x, y, c) cv:set(x - BX0, y - BY0, c) end
  -- caisse du lit (visible sur l'avant et le fond)
  R(58, 54, 127, 104, WOOD[3])
  R(58, 101, 127, 104, WOOD[2]); R(58, 104, 127, 104, WOOD[1])
  R(58, 99, 127, 100, WOOD[3]); R(58, 99, 127, 99, WOOD[4])
  R(58, 54, 127, 55, WOOD[2])
  -- matelas / drap du dessous (gris-blanc) sous l'oreiller
  local SH = { C("8f96a3"), C("aeb4be"), C("c9ced6"), C("e3e6eb") }
  R(58, 56, 84, 98, SH[3])
  -- oreiller : coussin blanc arrondi
  local PIL = { C("b9b5ae"), C("d9d6cf"), C("f2efe7"), C("fffdf7") }
  for y = 59, 95 do
    for x = 60, 74 do
      local corner = (x == 60 or x == 74) and (y == 59 or y == 95)
      if not corner then
        local c = PIL[3]
        if x == 60 or y == 59 then c = PIL[4] end
        if x >= 72 or y >= 92 then c = PIL[2] end
        if (x == 74 or y == 95) then c = PIL[1] end
        Pt(x, y, c)
      end
    end
  end
  Pt(61, 60, PIL[4]); Pt(62, 60, PIL[4])
  -- drap replie sur la couette
  for y = 56, 98 do
    for x = 75, 84 do
      local c = SH[3]
      if x == 75 then c = SH[4] elseif x >= 83 then c = SH[2] end
      if x == 84 then c = SH[1] end
      if y >= 96 then c = (x == 75) and SH[3] or SH[2] end
      Pt(x, y, c)
    end
  end
  for y = 60, 94, 6 do Pt(79, y, SH[2]); Pt(79, y + 1, SH[2]) end   -- points de couture
  -- couette a losanges (rose et rouge, fils clairs), retombe sur l'avant
  local Q = { dk = C("8e2f38"), red = C("b8454c"), rose = C("cf7075"), pale = C("e8a3a2"), line = C("f3c7bf"), drape = C("9c3a42"), drape2 = C("7a2830") }
  for y = 56, 98 do
    for x = 85, 124 do
      local a, b = (x + y) % 10, (x - y + 200) % 10
      local cell = ((x + y) // 10 + (x - y + 200) // 10) % 2
      local c = (cell == 0) and Q.rose or Q.red
      if a == 0 or b == 0 then c = Q.line end
      if y >= 95 then
        c = (a == 0 or b == 0) and Q.rose or Q.drape
        if y == 98 then c = Q.drape2 end
      elseif y == 56 then c = Q.pale
      elseif x == 124 then c = (c == Q.line) and Q.rose or Q.dk
      end
      Pt(x, y, c)
    end
  end
  -- ourlet de la couette cote drap
  for y = 56, 98 do Pt(85, y, (y >= 95) and Q.drape or Q.pale) end
  -- tete de lit (haute), montants arrondis
  local function post(x0, y0, x1, y1)
    for y = y0, y1 do
      for x = x0, x1 do
        local corner = (x == x0 or x == x1) and (y == y0 or y == y1)
        if not corner then
          local c = WOOD[3]
          if x == x0 or y == y0 then c = WOOD[4] end
          if x == x1 or y == y1 then c = WOOD[2] end
          Pt(x, y, c)
        end
      end
    end
    Pt(x0 + 1, y0 + 1, WOOD_LT)
  end
  R(51, 56, 57, 101, WOOD[3])
  R(51, 56, 52, 101, WOOD[4]); R(57, 56, 57, 101, WOOD[2])
  for y = 60, 98, 8 do R(53, y, 56, y, WOOD[2]) end
  post(50, 51, 58, 58); post(50, 99, 58, 106)
  -- pied de lit (plus bas)
  R(125, 56, 130, 101, WOOD[3])
  R(125, 56, 125, 101, WOOD[4]); R(130, 56, 130, 101, WOOD[2])
  post(124, 52, 131, 58); post(124, 99, 131, 105)
  piece(cv, BX0, BY0)
  -- ombre portee : sous l'avant du lit et a droite du pied
  shadeRect(shadow2, 54, 108, 133, 109)
  shadeRect(shadow, 56, 110, 131, 110)
  shadeRect(shadow2, 133, 56, 134, 107)
  shadeRect(shadow, 135, 58, 135, 106)
end

-- etabli (cases (10,2) et (11,2) : x 320..383, y 64..95) -------------------
-- plateau de planches vu de dessus, ceinture avant, quatre pieds (deux
-- visibles), outils poses : boite de clous, tournevis, cle plate, marteau,
-- ciseau a bois.
local BENCH = { C("4f2d17"), C("6b3f22"), C("8a5a34"), C("a8743f") }
local BENCH_LT = C("bf8a52")
cur = "workbench"
do
  local BX0, BY0 = 319, 57
  local cv = px.canvas(67, 44)          -- x 319..385, y 57..100
  local function R(x0, y0, x1, y1, c) cv:rect(x0 - BX0, y0 - BY0, x1 - BX0, y1 - BY0, c) end
  -- pieds (derriere la ceinture)
  R(322, 88, 328, 99, BENCH[2]); R(322, 88, 322, 99, BENCH[3]); R(328, 88, 328, 99, BENCH[1])
  R(376, 88, 382, 99, BENCH[2]); R(376, 88, 376, 99, BENCH[3]); R(382, 88, 382, 99, BENCH[1])
  -- ceinture avant
  R(319, 86, 385, 91, BENCH[2]); R(319, 86, 385, 86, BENCH[1]); R(319, 91, 385, 91, BENCH[1])
  R(319, 87, 385, 87, BENCH[3])
  -- plateau : trois planches
  for y = 57, 85 do
    for x = 319, 385 do
      local r = (y - 57) % 10
      local c = BENCH[3]
      if r == 9 then c = BENCH[2] elseif r == 0 then c = BENCH[4] end
      if x == 319 then c = BENCH[4] elseif x == 385 then c = BENCH[2] end
      if y == 57 and x < 360 then c = BENCH_LT end
      if c == BENCH[3] and hash((x + y * 7) // 7, y, 340) < 0.08 then c = BENCH[2] end
      R(x, y, x, y, c)
    end
  end
  piece(cv, BX0, BY0)
  shadeRect(shadow2, 322, 101, 388, 102)
  shadeRect(shadow, 324, 103, 386, 103)
  shadeRect(shadow2, 387, 60, 388, 100)
  shadeRect(shadow, 389, 62, 389, 100)
  -- outils (dans les coordonnees de la carte)
  local STEEL = { C("5d6573"), C("8d96a6"), C("c3cad6"), C("eef1f6") }
  local ORANGE = { C("a4501f"), C("d9772e"), C("f2a14f") }
  local REDH = { C("7a2226"), C("b8363a"), C("e0605a") }
  -- boite de clous (fer-blanc bleute), vue de dessus : cercle
  for y = 61, 69 do for x = 326, 335 do
    local d = ((x + 0.5 - 330.5) / 5) ^ 2 + ((y + 0.5 - 65) / 4.5) ^ 2
    if d <= 1 then
      local c = C("9fb3c8")
      if d > 0.55 and (x > 331 or y > 65) then c = C("7289a3") end
      if d <= 0.3 and x < 331 then c = C("d3e0ec") end
      dput(x, y, c)
    elseif d <= 1.45 then dput(x, y, LINE) end
  end end
  dput(329, 64, C("5d6573")); dput(331, 65, C("5d6573")); dput(330, 66, C("5d6573"))   -- clous
  -- tournevis (manche orange, tige d'acier) en diagonale
  dline(326, 84, 333, 77, LINE); dline(327, 85, 334, 78, LINE); dline(327, 83, 333, 77, ORANGE[3])
  dline(328, 84, 333, 79, ORANGE[2]); dline(328, 83, 333, 78, ORANGE[2])
  dline(326, 83, 326, 83, LINE)
  dline(334, 77, 339, 72, LINE); dline(335, 77, 340, 72, LINE); dline(334, 76, 339, 71, STEEL[3])
  dline(340, 71, 340, 71, STEEL[4]); dput(341, 71, LINE); dput(340, 70, LINE)
  -- cle plate : tige, tete ouverte en haut, anneau en bas
  local function stamp(x0, y0, rows, map)
    for j, row in ipairs(rows) do
      for i = 1, #row do
        local ch = row:sub(i, i)
        if ch ~= "." then dput(x0 + i - 1, y0 + j - 1, map[ch]) end
      end
    end
  end
  local SMAP = { o = LINE, W = STEEL[4], L = STEEL[3], S = STEEL[2], D = STEEL[1] }
  stamp(343, 61, {
    ".o...o......",
    "oWo.oLo.....",
    "oLo.oSo.....",
    "oLLoLSo.....",
    ".oLLSo......",
    "..oLSo......",
    "..oLSo......",
    "...oLSo.....",
    "...oLSo.....",
    "....oLSo....",
    "....oLSo....",
    ".....oLSo...",
    ".....oLSo...",
    "......oLSo..",
    ".....oLSSSo.",
    "....oLSooSDo",
    "....oSo..oDo",
    "....oSo..oDo",
    "....oSSooDDo",
    ".....oDDDDo.",
    "......oooo..",
  }, SMAP)
  -- marteau : tete rouge (masse), manche de bois
  dline(364, 70, 371, 84, LINE); dline(366, 70, 373, 84, LINE)
  dline(365, 70, 372, 84, BENCH[4]); dline(365, 71, 371, 83, BENCH_LT)
  drect(359, 63, 369, 70, LINE)
  drect(360, 64, 368, 69, REDH[2]); drect(360, 64, 367, 65, REDH[3]); drect(360, 69, 368, 69, REDH[1]); dput(368, 64, REDH[1])
  dput(359, 63, nil); dput(369, 63, nil); dput(359, 70, nil); dput(369, 70, nil)
  dput(372, 85, LINE); dput(373, 85, LINE)
  -- ciseau a bois : lame d'acier verticale, manche orange
  drect(375, 60, 379, 73, LINE)
  drect(376, 61, 378, 72, STEEL[3]); drect(376, 61, 376, 72, STEEL[4]); drect(378, 62, 378, 72, STEEL[2])
  dput(375, 60, nil); dput(379, 60, nil); dput(378, 61, STEEL[2])
  drect(375, 73, 379, 82, LINE)
  drect(376, 74, 378, 81, ORANGE[2]); drect(376, 74, 376, 81, ORANGE[3]); drect(378, 75, 378, 81, ORANGE[1])
  dput(375, 82, nil); dput(379, 82, nil)
end

-- tapis rond (cases (6,4)..(7,5) : centre 224, 160) ------------------------
-- bordure tressee rouge, corde spiralee au centre ; a plat, sans ombre.
cur = "rug"
do
  local cx, cy = 224, 160
  local R_OUT, R_RED, R_IN = 38.5, 37, 27
  local RED = { out = C("5a1a1e"), dk = C("852630"), base = C("b3333a"), lt = C("d6504e"), st = C("ea7a6e") }
  local ROPE = { groove = C("7d5530"), dk = C("a0703f"), base = C("bf9058"), lt = C("d6ad74"), knot = C("6a4526") }
  local LX, LY = -0.55, -0.83
  for y = cy - 40, cy + 40 do
    for x = cx - 40, cx + 40 do
      local dx, dy = x + 0.5 - cx, y + 0.5 - cy
      local r = math.sqrt(dx * dx + dy * dy)
      if r <= R_OUT then
        local nx, ny = dx / math.max(r, 0.001), dy / math.max(r, 0.001)
        local lit = nx * LX + ny * LY
        local c
        if r > R_RED then c = RED.out
        elseif r > R_IN then
          -- bordure : tresse en chevrons (points clairs obliques)
          local th = math.atan(dy, dx)
          local arc = (th + math.pi) * 32
          local rr = r - R_IN                      -- 0..10
          local k = (arc + ((rr < 5) and rr or (10 - rr)) * 1.2) % 6
          c = RED.base
          if k < 1.6 then c = RED.lt end
          if k < 1.6 and lit > 0.35 then c = RED.st end
          if rr < 1.2 or rr > 8.8 then c = RED.dk end
          if lit < -0.45 and c == RED.base then c = RED.dk end
        else
          -- corde spiralee (spirale d'Archimede) : sillon sombre entre deux
          -- tours, torsion en hachures obliques, relief eclaire en haut a
          -- gauche (bord exterieur du tour sur la moitie haut-gauche du
          -- tapis, bord interieur sur l'autre moitie)
          local th = math.atan(dy, dx)
          local pitch = 5.5
          local s = r - pitch * (th + math.pi) / (2 * math.pi)
          local ph = s % pitch
          if ph < 1.0 and r > 1.5 then c = ROPE.groove
          else
            local a = (ph - 1.0) / (pitch - 1.0)          -- 0 bord interieur .. 1 bord exterieur
            local tw = ((th + math.pi) * r - a * 3.2) % 3.6  -- torsion de la corde
            c = ROPE.base
            local litSide = (lit > 0) and (a > 0.5) or (lit <= 0 and a < 0.5)
            if litSide then c = ROPE.lt end
            if tw < 1.0 then c = litSide and ROPE.base or ROPE.dk end
          end
          if r > R_IN - 1 then c = RED.out end
        end
        dput(x, y, c)
      end
    end
  end
end

-- paillasson devant la porte (case (7,7)) ---------------------------------
cur = "mat"
do
  local MAT = { C("5a2a12"), C("7a3a18"), C("974b22"), C("b86a35") }
  local x0, x1, y0, y1 = 226, 253, 243, 253
  for y = y0, y1 do
    for x = x0, x1 do
      local c = MAT[3]
      if y == y0 or y == y1 or x == x0 or x == x1 then c = MAT[1]
      elseif (x - x0) % 3 == 0 then c = MAT[2]
      elseif y == y0 + 1 then c = MAT[4] end
      dput(x, y, c)
    end
  end
  shadeRect(shadow, x0 + 1, y1 + 1, x1 + 1, y1 + 1)
end

-- etagere et cadre au mur du fond -----------------------------------------
cur = "wall_decor"
local wallShadow = {}
do
  -- etagere (x 131..188) avec un pot, deux livres et une plante
  local SHELF_Y = 17
  drect(130, SHELF_Y - 1, 189, SHELF_Y + 4, LINE)
  drect(131, SHELF_Y, 188, SHELF_Y + 1, BENCH[4]); drect(131, SHELF_Y, 160, SHELF_Y, BENCH_LT)
  drect(131, SHELF_Y + 2, 188, SHELF_Y + 3, BENCH[3]); drect(131, SHELF_Y + 3, 188, SHELF_Y + 3, BENCH[2])
  for _, bx in ipairs({ 136, 182 }) do
    drect(bx, SHELF_Y + 5, bx + 2, SHELF_Y + 5, LINE); drect(bx + 1, SHELF_Y + 6, bx + 2, SHELF_Y + 6, LINE); dput(bx + 2, SHELF_Y + 7, LINE)
  end
  shadeRect(wallShadow, 132, SHELF_Y + 5, 191, SHELF_Y + 6)
  -- pot a confiture bleu
  drect(139, 8, 147, SHELF_Y - 1, LINE)
  drect(140, 10, 146, SHELF_Y - 2, C("6f95c8")); drect(140, 10, 141, SHELF_Y - 2, C("a9c6ea")); drect(146, 10, 146, SHELF_Y - 2, C("4a6b9c"))
  drect(140, 9, 146, 9, C("d9c28a")); dput(139, 8, nil); dput(147, 8, nil)
  drect(142, 12, 144, 13, C("f3ead8"))       -- etiquette
  -- deux livres couches
  drect(152, 9, 166, SHELF_Y - 1, LINE)
  drect(153, 10, 165, 12, C("5f9e57")); drect(153, 10, 165, 10, C("87c07a")); dput(165, 11, C("3f7338")); dput(165, 12, C("3f7338"))
  drect(153, 13, 165, 15, C("b8454c")); drect(153, 13, 165, 13, C("d9716f")); drect(163, 13, 165, 15, C("f0e2c8"))
  dput(152, 9, nil); dput(166, 9, nil)
  -- petite plante en pot
  drect(172, 10, 181, SHELF_Y - 1, LINE)
  drect(173, 11, 180, SHELF_Y - 2, C("c56a3c")); drect(173, 11, 180, 11, C("e08a55")); drect(180, 12, 180, SHELF_Y - 2, C("9a4c28"))
  dput(172, 10, nil); dput(181, 10, nil)
  local LEAF = { C("2c6532"), C("3d8a3b"), C("59ab47"), C("8fd26b") }
  local leaves = {
    "....oo..oo....",
    "...oLLooLLo...",
    "..oLlLooLlLo..",
    "..oLLDLLDLLo..",
    "...ooDLLDoo...",
    ".....oDDo.....",
  }
  local map = { o = LINE, L = LEAF[3], l = LEAF[4], D = LEAF[2] }
  for j, row in ipairs(leaves) do
    for i = 1, #row do
      local ch = row:sub(i, i)
      if ch ~= "." then dput(170 + i - 1, 4 + j - 1, map[ch]) end
    end
  end
  -- cadre : trefle vert dans un cadre dore (x 262..287)
  local GOLD = { C("8a5a2c"), C("c59561"), C("e0b070"), C("f3d493") }
  local FX, FY, FW, FH = 262, 6, 26, 21
  drect(FX, FY, FX + FW - 1, FY + FH - 1, LINE)
  drect(FX + 1, FY + 1, FX + FW - 2, FY + FH - 2, GOLD[2])
  drect(FX + 1, FY + 1, FX + FW - 2, FY + 1, GOLD[3]); drect(FX + 1, FY + 1, FX + 1, FY + FH - 2, GOLD[3])
  drect(FX + FW - 2, FY + 2, FX + FW - 2, FY + FH - 2, GOLD[1]); drect(FX + 2, FY + FH - 2, FX + FW - 2, FY + FH - 2, GOLD[1])
  dput(FX + 1, FY + 1, GOLD[4])
  drect(FX + 3, FY + 3, FX + FW - 4, FY + FH - 4, C("5a3a22"))
  drect(FX + 4, FY + 4, FX + FW - 5, FY + FH - 5, C("b8e0a0"))
  drect(FX + 4, FY + 4, FX + FW - 5, FY + 4, C("d4efc0"))
  local clover = {
    "...gg.gg...",
    "..gGGgGGg..",
    "..gGlGGGg..",
    "...gGGGg...",
    "..gGGgGGg..",
    "..gGGgGGg..",
    "...gg.gg...",
    ".....d.....",
    "......d....",
  }
  local cmap = { g = C("3d7a3a"), G = C("5aa652"), l = C("8fd26b"), d = C("3d7a3a") }
  for j, row in ipairs(clover) do
    for i = 1, #row do
      local ch = row:sub(i, i)
      if ch ~= "." then dput(FX + 7 + i - 1, FY + 4 + j - 1, cmap[ch]) end
    end
  end
  shadeRect(wallShadow, FX + FW, FY + 2, FX + FW + 1, FY + FH + 1)
  shadeRect(wallShadow, FX + 2, FY + FH, FX + FW + 1, FY + FH + 1)
end

-- ombres portees sur le sol (jamais sur un meuble : le decor est au-dessus)
local solCv = px.canvas(W, H)
solCv.p = sol
px.applyShadow(solCv, shadow, SHADE)
px.applyShadow(solCv, shadow2, SHADE2)
px.applyShadow(solCv, wallShadow, SHADE)

-- controle 2 : murs, porte et meubles alignes sur la grille ----------------
do
  local errs = {}
  for ty = 0, TH - 1 do
    for tx = 0, TW - 1 do
      local t = tiles[ty * TW + tx]
      local wallPx, floorPx, doorPx = 0, 0, 0
      for y = ty * T, ty * T + T - 1 do
        for x = tx * T, tx * T + T - 1 do
          local i = y * W + x
          if reg[i] == "floor" then floorPx = floorPx + 1 else wallPx = wallPx + 1 end
          if door[i] then doorPx = doorPx + 1 end
        end
      end
      if t == Wall and (floorPx > 0 or doorPx > 0) then
        errs[#errs + 1] = string.format("(%d,%d) mur : %d px de plancher, %d px de porte", tx, ty, floorPx, doorPx)
      elseif t == Exit and doorPx < 20 * 24 then
        errs[#errs + 1] = string.format("(%d,%d) sortie : ouverture de %d px seulement", tx, ty, doorPx)
      elseif t ~= Wall and t ~= Exit and wallPx > 0 then
        errs[#errs + 1] = string.format("(%d,%d) case praticable : %d px de mur", tx, ty, wallPx)
      end
    end
  end
  -- chaque meuble couvre le centre de chacune de ses cases, est centre sur
  -- elles (a 12 px pres), et ne deborde pas sur les murs
  local function check(name, kind, tol)
    local x0, y0, x1, y1 = math.huge, math.huge, -1, -1
    for i, o in pairs(owner) do
      if o == name then
        local x, y = i % W, i // W
        x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
        if reg[i] ~= "floor" then errs[#errs + 1] = string.format("%s deborde sur le mur en (%d,%d)", name, x, y); break end
      end
    end
    local cx0, cy0, cx1, cy1 = math.huge, math.huge, -1, -1
    for ty = 0, TH - 1 do
      for tx = 0, TW - 1 do
        if tiles[ty * TW + tx] == kind then
          local mx, my = tx * T + 16, ty * T + 16
          if owner[my * W + mx] ~= name then errs[#errs + 1] = string.format("%s absent du centre de sa case (%d,%d)", name, tx, ty) end
          cx0, cy0, cx1, cy1 = math.min(cx0, tx * T), math.min(cy0, ty * T), math.max(cx1, tx * T + T), math.max(cy1, ty * T + T)
        end
      end
    end
    local dx = (x0 + x1 + 1) / 2 - (cx0 + cx1) / 2
    local dy = (y0 + y1 + 1) / 2 - (cy0 + cy1) / 2
    if math.abs(dx) > tol or math.abs(dy) > tol then
      errs[#errs + 1] = string.format("%s decentre de (%g,%g) par rapport a ses cases", name, dx, dy)
    end
    print(string.format("  %s : x %d..%d, y %d..%d (cases x %d..%d, y %d..%d)", name, x0, x1, y0, y1, cx0, cx1 - 1, cy0, cy1 - 1))
  end
  check("bed", Bed, 12)
  check("workbench", Workbench, 12)
  check("rug", Rug, 1)
  -- points de tap (lit, etabli) sur le meuble ; arrivee sur le plancher libre
  local function at(p) return math.floor(p[2]) * W + math.floor(p[1]) end
  if owner[at(POINTS.bed)] ~= "bed" then errs[#errs + 1] = "point de tap du lit hors du lit" end
  if owner[at(POINTS.workbench)] ~= "workbench" then errs[#errs + 1] = "point de tap de l'etabli hors de l'etabli" end
  local o = owner[at(POINTS.spawn)]
  if reg[at(POINTS.spawn)] ~= "floor" or (o and o ~= "mat") then errs[#errs + 1] = "point d'arrivee encombre" end
  if #errs > 0 then error("piece non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
  print("[ok] murs, porte et meubles alignes sur la grille")
end

-- ------------------------------------------------------------------ sortie
local out = app.params.out
local flat = px.save(out .. "/map_maison", W, H, {
  { name = "sol", img = px.toImage(solCv) },
  { name = "decor", img = px.toImage(decorCv) },
})
local prev = app.params.preview or out
px.zoom(prev .. "/map_maison_lit_x3.png", flat, 3, 30, 30, 140, 100)
px.zoom(prev .. "/map_maison_etabli_x3.png", flat, 3, 300, 30, 148, 100)
px.zoom(prev .. "/map_maison_mur_x3.png", flat, 3, 110, 0, 200, 50)
px.zoom(prev .. "/map_maison_tapis_x3.png", flat, 3, 170, 110, 110, 100)
px.zoom(prev .. "/map_maison_porte_x3.png", flat, 3, 160, 200, 140, 88)
px.zoom(prev .. "/map_maison_coins_x3.png", flat, 3, 0, 200, 110, 88)
px.zoom(prev .. "/map_maison_x2.png", flat, 2, 0, 0, W, H)

local counts, ncol = {}, 0
for y = 0, H - 1 do for x = 0, W - 1 do local v = flat:getPixel(x, y); if not counts[v] then counts[v] = true; ncol = ncol + 1 end end end
print(string.format("[ok] map_maison : %dx%d, %d couleurs, 2 calques (sol, decor)", W, H, ncol))
end)
