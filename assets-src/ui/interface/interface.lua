-- Generateur des sprites d'interface (socle de tout le HUD, voir
-- assets-src/ui/README.md pour les regles de style) :
--   ui_bag_button  48x48 x 4  bouton du Sac : normal / appuye / ouvert / ouvert appuye
--   ui_badge       14x15 x 1  pastille « nouveau » (!)
--   ui_frame       40x40 x 1  cadre de panneau en 9 tranches (coins 12, bords 16 repetables)
--   ui_tab         24x26 x 2  onglet en 3 tranches (bouts 8, milieu 8) : inactif / actif
--   ui_tab_icons   12x12 x 3  pictos d'onglet : sac / Poulpette / quetes
--   ui_divider     16x5  x 1  separateur : tige de laiton, colonnes identiques
--   ui_slot        20x20 x 2  case d'une rangee en 9 tranches (coins 6, milieu 8 uniforme) : normale / legendaire
--   ui_bar         12x10 x 2  barre en 3 tranches (bouts 4, milieu 4 uniforme) : cadre / remplissage
--   ui_toggle      36x18 x 2  interrupteur : coupe / active
--   ui_marks       11x11 x 4  puce bulle / coche / fleche / etincelle
--
--   .\ase.ps1 lua assets-src\ui\interface\interface.lua --out assets-src\ui\interface
--   puis .\assets-src\build.ps1 -Filtre ui\interface
--
-- ⚠️ Pas de marqueur @livrable : relancer ce script ECRASE les retouches
-- faites a la main dans les .pxs. Une fois un .pxs retouche, on retire son
-- sprite de la liste SORTIES (en bas) avant de relancer.
--
-- 1 pixel dessine = 1 pixel d'interface ; le jeu l'affiche a un nombre ENTIER
-- de pixels reels (3 sur le telephone vise, voir src/game/ui/UiPixels.ts).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local PALETTE = "include ../palette_ui.pxs\n"

-- ------------------------------------------------------------------ outils
local function cv(w, h) return px.canvas(w, h) end
local function stamp(c, x0, y0, rows)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local ch = row:sub(i, i)
      if ch ~= "." then c:set(x0 + i - 1, y0 + j - 1, ch) end
    end
  end
end
local function checkRows(name, rows, w)
  for j, r in ipairs(rows) do
    if #r ~= (w or #rows[1]) then error(string.format("%s : ligne %d de longueur %d (attendu %d)", name, j, #r, w or #rows[1]), 0) end
  end
end
local function over(dst, src, dx, dy)
  for key, v in pairs(src.p) do
    local x, y = key % src.w + (dx or 0), key // src.w + (dy or 0)
    if x >= 0 and y >= 0 and x < dst.w and y < dst.h then dst:set(x, y, v) end
  end
end
-- contour 4-voisinage autour de tout ce qui est pose
local function outline(c, ch)
  local add = {}
  for y = 0, c.h - 1 do
    for x = 0, c.w - 1 do
      if not c:get(x, y) and (c:get(x + 1, y) or c:get(x - 1, y) or c:get(x, y + 1) or c:get(x, y - 1)) then
        add[#add + 1] = { x, y }
      end
    end
  end
  for _, p in ipairs(add) do c:set(p[1], p[2], ch) end
end
-- disque ombre (lumiere en haut a gauche), ramp = 4 caracteres sombre -> clair
local function disc(c, cx, cy, r, ramp, th)
  for y = math.floor(cy - r - 1), math.ceil(cy + r + 1) do
    for x = math.floor(cx - r - 1), math.ceil(cx + r + 1) do
      local nx, ny = (x + 0.5 - cx) / r, (y + 0.5 - cy) / r
      local r2 = nx * nx + ny * ny
      if r2 <= 1 then
        local I = px.shade(nx, ny, math.sqrt(math.max(0, 1 - r2)), px.LIGHT)
        c:set(x, y, px.ramp(I, ramp, th))
      end
    end
  end
end
local function inDisc(x, y, cx, cy, r)
  local dx, dy = x + 0.5 - cx, y + 0.5 - cy
  return dx * dx + dy * dy <= r * r
end
-- rectangle a coins arrondis (x0..x1, y0..y1 inclus), rayon r
local function inRRect(x, y, x0, y0, x1, y1, r)
  if x < x0 or x > x1 or y < y0 or y > y1 then return false end
  local cx = (x < x0 + r) and (x0 + r) or ((x > x1 - r) and (x1 - r + 1) or nil)
  local cy = (y < y0 + r) and (y0 + r) or ((y > y1 - r) and (y1 - r + 1) or nil)
  if cx and cy then
    local dx, dy = x + 0.5 - cx, y + 0.5 - cy
    return dx * dx + dy * dy <= (r + 0.15) * (r + 0.15)
  end
  return true
end
-- bord du masque (pixel pose dont un 4-voisin ne l'est pas)
local function isEdge(c, x, y)
  return c:get(x, y) and (not c:get(x + 1, y) or not c:get(x - 1, y) or not c:get(x, y + 1) or not c:get(x, y - 1))
end

local out = app.params.out
local function write(name, w, h, frames, comment, tags)
  -- controle : rien sur le bord du cadre sauf pour les tranches repetables
  px.writePxs(out .. "/" .. name .. ".pxs", {
    w = w, h = h, scale = (w <= 16) and 16 or ((w <= 26) and 12 or 8),
    comment = comment, palette = PALETTE, frames = frames, tags = tags,
  })
  print("[ok] " .. name .. ".pxs")
end

-- ================================================================ medaillon
-- Meme langage que les marqueurs de la carte du monde : face creme, liseré
-- eclaire en haut a gauche, tranche (epaisseur du jeton, vue 3/4) dessous,
-- contour prune. Appuye : la face descend de 2 px, la tranche n'en fait plus
-- qu'1. Actif : anneau de laiton autour du contour.
local BW = 48
local FACE_R = 18.9
local function medallion(w, cx, cy, r, tranche, gold)
  local c = cv(w, w)
  for y = 0, w - 1 do
    for x = 0, w - 1 do
      if inDisc(x, y, cx, cy, r) then
        local dx, dy = x + 0.5 - cx, y + 0.5 - cy
        local d = math.sqrt(dx * dx + dy * dy)
        local ch = "C"
        if d > r - 1.6 then
          local lightDot = -(dx * 0.55 + dy * 0.83) / d
          if lightDot > 0.25 then ch = "L" elseif lightDot < -0.25 then ch = "s" end
        end
        c:set(x, y, ch)
      elseif tranche > 0 and inDisc(x, y - tranche, cx, cy, r) then
        c:set(x, y, "S")
      end
    end
  end
  outline(c, "O")
  if gold then outline(c, "y") end
  return c
end

-- ================================================================ sac a dos
-- Sac de cuir vu de face : poignee, rabat a piqure creme et boucle de laiton,
-- poche avant. Dessine dans une toile 48x48, centre sur (24, cy).
local function backpackClosed(cy)
  local c = cv(BW, BW)
  local top = cy - 11          -- haut du corps
  local x0, x1 = 14, 33
  local y0, y1 = top, cy + 11
  -- poignee (anse) au-dessus du corps
  for _, p in ipairs({ { 21, top - 3 }, { 22, top - 4 }, { 23, top - 4 }, { 24, top - 4 }, { 25, top - 4 }, { 26, top - 3 },
                        { 21, top - 2 }, { 26, top - 2 }, { 21, top - 1 }, { 26, top - 1 } }) do
    c:set(p[1], p[2], (p[2] == top - 4) and "n" or "b")
  end
  -- corps
  for y = y0, y1 do
    for x = x0, x1 do
      if inRRect(x, y, x0, y0, x1, y1, 5) then
        local ch = "N"
        if x <= x0 + 1 then ch = "n" end
        if x >= x1 - 1 or y >= y1 - 1 then ch = "b" end
        c:set(x, y, ch)
      end
    end
  end
  -- poche avant
  local pX0, pX1, pY0, pY1 = 17, 30, cy + 3, cy + 9
  for y = pY0, pY1 do
    for x = pX0, pX1 do
      if inRRect(x, y, pX0, pY0, pX1, pY1, 2) then
        local edge = not inRRect(x - 1, y, pX0, pY0, pX1, pY1, 2) or not inRRect(x + 1, y, pX0, pY0, pX1, pY1, 2)
          or not inRRect(x, y - 1, pX0, pY0, pX1, pY1, 2) or not inRRect(x, y + 1, pX0, pY0, pX1, pY1, 2)
        local ch = "N"
        if edge then ch = "B"
        elseif y == pY0 + 1 then ch = ((x % 2) == 0) and "I" or "N"
        elseif x == pX0 + 1 then ch = "n"
        elseif x >= pX1 - 1 or y >= pY1 - 1 then ch = "b" end
        c:set(x, y, ch)
      end
    end
  end
  -- rabat : couvre le haut du corps, bas arrondi (plus bas au milieu)
  for y = y0, cy + 1 do
    for x = x0, x1 do
      local u = (x + 0.5 - 24) / 10
      local bottom = cy + 1 - math.floor(3.2 * u * u + 0.5)
      if y <= bottom and c:get(x, y) then
        local ch = "N"
        if y == y0 or x <= x0 + 1 then ch = "n" end
        if x >= x1 - 1 then ch = "b" end
        if y == bottom then ch = "B"                     -- bord du rabat
        elseif y == bottom - 1 then ch = ((x % 2) == 1) and "I" or ((x >= x1 - 1) and "b" or "N") end   -- piqure
        c:set(x, y, ch)
        -- ombre portee du rabat sur le corps
        if y == bottom and c:get(x, y + 1) and y + 1 < pY0 then c:set(x, y + 1, "b") end
      end
    end
  end
  -- sangle et boucle de laiton
  for y = cy - 1, cy + 3 do c:set(23, y, "b"); c:set(24, y, "B") end
  stamp(c, 21, cy - 1, {
    "OOOOOO",
    "OYyyvO",
    "OyBBvO",
    "OvvvVO",
    "OOOOOO",
  })
  outline(c, "O")
  return c
end

-- Sac ouvert : rabat rabattu en arriere (on en voit le dessous, plus sombre),
-- ouverture bleu nuit, un beignet et un coquillage qui depassent.
local function backpackOpen(cy)
  local c = cv(BW, BW)
  local x0, x1 = 14, 33
  local y0, y1 = cy - 6, cy + 11
  -- rabat ouvert, derriere, qui monte au-dessus du sac
  local fX0, fX1, fY0, fY1 = 16, 31, cy - 15, cy - 5
  for y = fY0, fY1 do
    for x = fX0, fX1 do
      if inRRect(x, y, fX0, fY0, fX1, fY1, 3) then
        local ch = "b"
        if y <= fY0 + 1 then ch = "B" end
        if x >= fX1 - 1 then ch = "B" end
        if y == fY0 + 2 and x > fX0 + 1 and x < fX1 - 1 then ch = ((x % 2) == 1) and "i" or "b" end
        c:set(x, y, ch)
      end
    end
  end
  -- boucle qui pend au bout du rabat
  stamp(c, 21, fY0 - 3, {
    ".OOOO.",
    "OYyyvO",
    "OyOOvO",
    "OvvvVO",
    ".OOOO.",
  })
  outline(c, "O")
  -- corps
  local body = cv(BW, BW)
  for y = y0, y1 do
    for x = x0, x1 do
      if inRRect(x, y, x0, y0, x1, y1, 4) then
        local ch = "N"
        if x <= x0 + 1 then ch = "n" end
        if x >= x1 - 1 or y >= y1 - 1 then ch = "b" end
        body:set(x, y, ch)
      end
    end
  end
  -- ouverture (ellipse bleu nuit) avec son bord de cuir clair
  local ocx, ocy, orx, ory = 24, y0 + 2.5, 8.6, 2.6
  for y = y0 - 1, y0 + 5 do
    for x = x0, x1 do
      local nx, ny = (x + 0.5 - ocx) / orx, (y + 0.5 - ocy) / ory
      if nx * nx + ny * ny <= 1 then body:set(x, y, (ny < -0.2) and "E" or "K") end
    end
  end
  -- poche avant (comme ferme)
  local pX0, pX1, pY0, pY1 = 17, 30, cy + 3, cy + 9
  for y = pY0, pY1 do
    for x = pX0, pX1 do
      if inRRect(x, y, pX0, pY0, pX1, pY1, 2) then
        local edge = not inRRect(x - 1, y, pX0, pY0, pX1, pY1, 2) or not inRRect(x + 1, y, pX0, pY0, pX1, pY1, 2)
          or not inRRect(x, y - 1, pX0, pY0, pX1, pY1, 2) or not inRRect(x, y + 1, pX0, pY0, pX1, pY1, 2)
        local ch = "N"
        if edge then ch = "B"
        elseif y == pY0 + 1 then ch = ((x % 2) == 0) and "I" or "N"
        elseif x == pX0 + 1 then ch = "n"
        elseif x >= pX1 - 1 or y >= pY1 - 1 then ch = "b" end
        body:set(x, y, ch)
      end
    end
  end
  outline(body, "O")
  over(c, body)
  -- ce qui depasse : un beignet rose (anneau) et un coquillage creme
  local goods = cv(BW, BW)
  stamp(goods, 16, y0 - 3, {
    ".OOOOO.",
    "OppWppO",
    "OpOOOPO",
    "OPPPPPO",
    ".OOOOO.",
  })
  stamp(goods, 26, y0 - 3, {
    ".OOO.",
    "OLCsO",
    "OCsSO",
    ".OOO.",
  })
  over(c, goods)
  -- levre avant de l'ouverture, devant ce qui depasse
  for x = x0 + 2, x1 - 2 do
    local nx = (x + 0.5 - ocx) / orx
    if math.abs(nx) <= 1 then
      local yy = math.floor(ocy + ory * math.sqrt(1 - nx * nx) + 0.5)
      c:set(x, yy, (x <= 18) and "n" or ((x >= 30) and "N" or "n"))
    end
  end
  return c
end

local bagFrames = {}
do
  local defs = {
    { name = "normal", cy = 22, tr = 3, gold = false, open = false },
    { name = "appuye", cy = 24, tr = 1, gold = false, open = false },
    { name = "ouvert", cy = 22, tr = 3, gold = true, open = true },
    { name = "ouvert_appuye", cy = 24, tr = 1, gold = true, open = true },
  }
  for i, d in ipairs(defs) do
    local med = medallion(BW, 24, d.cy, FACE_R, d.tr, d.gold)
    local bag = d.open and backpackOpen(d.cy + 1) or backpackClosed(d.cy + 1)
    bagFrames[i] = { name = d.name, ms = 150, layers = { { name = "medaillon", cv = med }, { name = "sac", cv = bag } } }
  end
end
write("ui_bag_button", BW, BW, bagFrames, {
  "ui_bag_button -- construit par interface.lua, puis retouchable a la main.",
  "Bouton du Sac (HUD, en haut a droite), 48x48 pixels d'interface, centre sur",
  "la zone de tap (TouchControls.inventoryZone). Frames : normal / appuye (face",
  "descendue de 2 px) / ouvert (le bouton referme le Sac : sac ouvert, anneau",
  "de laiton) / ouvert appuye.",
})

-- ================================================================ pastille
local badge = cv(14, 15)
do
  for y = 0, 14 do
    for x = 0, 13 do
      if inDisc(x, y, 7, 7, 5.4) then
        local dx, dy = x + 0.5 - 7, y + 0.5 - 7
        local d = math.sqrt(dx * dx + dy * dy)
        local ch = "x"
        if d > 3.6 then
          local ld = -(dx * 0.55 + dy * 0.83) / math.max(d, 0.01)
          if ld > 0.3 then ch = "X" elseif ld < -0.3 then ch = "R" end
        end
        badge:set(x, y, ch)
      elseif inDisc(x, y - 1, 7, 7, 5.4) then
        badge:set(x, y, "r")
      end
    end
  end
  for y = 3, 7 do badge:set(6, y, "L"); badge:set(7, y, "C") end
  badge:set(6, 9, "L"); badge:set(7, 9, "C"); badge:set(6, 10, "C"); badge:set(7, 10, "s")
  outline(badge, "O")
end
write("ui_badge", 14, 15, { { name = "nouveau", ms = 250, layers = { { name = "pastille", cv = badge } } } }, {
  "ui_badge -- construit par interface.lua, puis retouchable a la main.",
  "Pastille « nouveau » (orange du Crabe, point d'exclamation creme), 14x15,",
  "posee sur le haut droit d'un bouton rond.",
})

-- ================================================================ cadre 9 tranches
-- 40x40 : coins 12x12, bords repetables de 16 (piqure de periode 4), centre
-- 16x16 uni. Epaisseurs : haut et gauche 7 (dont 1 liseré d'ombre bleu nuit
-- sur l'interieur), droite 7, bas 9 (tranche de cuir de 2 px : vue 3/4).
local FW = 40
local frame = cv(FW, FW)
do
  local mask = cv(FW, FW)
  for y = 0, FW - 1 do
    for x = 0, FW - 1 do
      if inRRect(x, y, 0, 0, FW - 1, FW - 1, 4) then mask:set(x, y, 1) end
    end
  end
  -- profil de chaque bord, de l'exterieur vers l'interieur ; "st" = piqure
  local LIT = { "O", "n", "N", "st", "N", "b", "O", "E" }          -- haut, gauche
  local RIGHT = { "O", "b", "b", "sd", "b", "B", "O" }             -- droite
  local BOTTOM = { "O", "B", "B", "b", "b", "sd", "b", "B", "O" }  -- bas (tranche 2 px)
  for y = 0, FW - 1 do
    for x = 0, FW - 1 do
      if mask:get(x, y) then
        local dT, dL, dR, dB = y, x, FW - 1 - x, FW - 1 - y
        -- cote le plus proche (le bas compte sa tranche : 2 px de plus)
        local best, prof, d, along = nil, nil, 99, 0
        local cands = { { dT, LIT, x }, { dL, LIT, y }, { dR, RIGHT, y }, { dB - 2, BOTTOM, x } }
        for i, cnd in ipairs(cands) do
          if cnd[1] < d then d = cnd[1]; best = i; prof = cnd[2]; along = cnd[3] end
        end
        local depth = (best == 4) and (dB) or d
        local ch = prof[depth + 1] or "K"
        if ch == "st" then ch = ((along % 4) < 2) and "I" or "N"
        elseif ch == "sd" then ch = ((along % 4) < 2) and "i" or "b" end
        if isEdge(mask, x, y) then ch = "O" end
        frame:set(x, y, ch)
      end
    end
  end
  -- coins de laiton : plaque triangulaire arrondie + rivet
  local function plate(ox, oy, fx, fy)
    -- (fx, fy) = +1/-1 : sens vers l'interieur
    local p = cv(FW, FW)
    for j = 0, 10 do
      for i = 0, 10 do
        if i + j <= 10 then
          local x, y = ox + fx * i, oy + fy * j
          if mask:get(x, y) and not isEdge(mask, x, y) then
            local ch = "y"
            -- face eclairee vers le haut-gauche
            local lit = (fx > 0 and i <= 1) or (fy > 0 and j <= 1)
            local dark = (fx < 0 and i <= 1) or (fy < 0 and j <= 1)
            if lit and not dark then ch = "Y" elseif dark and not lit then ch = "v" end
            if i + j >= 9 then ch = (fx < 0 or fy < 0) and "V" or "v" end
            p:set(x, y, ch)
          end
        end
      end
    end
    -- contour du biais (l'exterieur garde le contour du cadre)
    for j = 0, 11 do
      for i = 0, 11 do
        if i + j == 11 then
          local x, y = ox + fx * i, oy + fy * j
          if mask:get(x, y) and not isEdge(mask, x, y) then p:set(x, y, "O") end
        end
      end
    end
    -- rivet 2x2
    local rx, ry = ox + fx * 3, oy + fy * 3
    local x0, y0 = math.min(rx, rx + fx), math.min(ry, ry + fy)
    p:set(x0, y0, "Y"); p:set(x0 + 1, y0, "y"); p:set(x0, y0 + 1, "v"); p:set(x0 + 1, y0 + 1, "V")
    over(frame, p)
  end
  plate(0, 0, 1, 1)
  plate(FW - 1, 0, -1, 1)
  plate(0, FW - 1, 1, -1)
  plate(FW - 1, FW - 1, -1, -1)
end
write("ui_frame", FW, FW, { { name = "cadre", ms = 100, layers = { { name = "cadre", cv = frame } } } }, {
  "ui_frame -- construit par interface.lua, puis retouchable a la main.",
  "Cadre de panneau en 9 tranches : coins 12x12 (laiton), bords de 16 repetes",
  "au pixel pres (piqure de periode 4 : garder les longueurs multiples de 4),",
  "centre 16x16 uni (bleu nuit K). Bords : haut/gauche 7 px (dont liseré",
  "d'ombre E), droite 7, bas 9 (tranche de cuir 2 px).",
})

-- ================================================================ onglets
-- 24x26, 3 tranches (bouts 8, milieu 8 repetable, piqure periode 4). Les 3
-- dernieres lignes sont au niveau de la tige du separateur : l'onglet actif
-- les couvre de bleu nuit (il s'ouvre sur le contenu), l'inactif les laisse
-- vides (la tige passe dessous).
local TW, TH = 24, 26
local function tab(active)
  local c = cv(TW, TH)
  local top = active and 0 or 2
  local bottom = active and 25 or 22
  for y = top, bottom do
    for x = 0, TW - 1 do
      local inside = inRRect(x, y, 0, top, TW - 1, bottom + 6, 4)
      if inside then
        local ch
        if active then
          if y >= 23 and (x <= 1 or x >= TW - 2) then ch = nil
          elseif x == 0 or x == TW - 1 or not inRRect(x, y - 1, 0, top, TW - 1, bottom + 6, 4) then ch = "O"
          elseif x == 1 or y == top + 1 or not inRRect(x - 1, y - 1, 0, top, TW - 1, bottom + 6, 4) then ch = "Y"
          elseif x == TW - 2 then ch = "v"
          elseif y == top + 2 or x == 2 then ch = (y >= 23) and "K" or "E"
          else ch = "K" end
          if ch == "Y" and y >= 23 then ch = nil end
        else
          if x == 0 or x == TW - 1 or not inRRect(x, y - 1, 0, top, TW - 1, bottom + 6, 4) then ch = "O"
          elseif y == bottom then ch = "B"
          elseif y == top + 1 then ch = "n"
          elseif y == top + 2 then ch = ((x % 4) < 2) and "I" or "N"
          elseif x == 1 then ch = "n"
          elseif x == TW - 2 then ch = "b"
          elseif y >= bottom - 2 then ch = "b"
          else ch = "N" end
        end
        if ch then c:set(x, y, ch) end
      end
    end
  end
  return c
end
write("ui_tab", TW, TH, {
  { name = "inactif", ms = 100, layers = { { name = "onglet", cv = tab(false) } } },
  { name = "actif", ms = 100, layers = { { name = "onglet", cv = tab(true) } } },
}, {
  "ui_tab -- construit par interface.lua, puis retouchable a la main.",
  "Onglet en 3 tranches : bouts 8, milieu 8 repete (piqure periode 4).",
  "Inactif : languette de cuir piquee, lignes 2-22. Actif : bleu nuit borde",
  "de laiton, lignes 0-25, ouvert en bas sur le contenu (couvre la tige du",
  "separateur, lignes 23-25).",
})

-- ================================================================ pictos d'onglet
local ICON_SAC = {
  "............",
  "....OOOO....",
  "...Ob..bO...",
  "..OOOOOOOO..",
  ".OnnnnnnNbO.",
  ".OnNNNNNNbO.",
  ".OBBBOyOBBO.",
  ".OnNNOvONbO.",
  ".OnNBBBBNbO.",
  ".OnNBIIBNbO.",
  ".ObbBBBBbbO.",
  "..OOOOOOOO..",
}
local ICON_POULPETTE = {
  "....OOOO....",
  "..OOLLCCOO..",
  ".OLLCCCCCsO.",
  ".OLCCCCCCsO.",
  "OLCCOCCOCCsO",
  "OCCCOCCOCCsO",
  "OCCCCOOCCsSO",
  ".OsCCCCCsSO.",
  "OmOmmmmmmOmO",
  "OMmOMmmMOmMO",
  ".OOO.OO.OOO.",
  "............",
}
local ICON_QUETES = {
  "............",
  "..OOOOOOOO..",
  ".OsLCCCCCsO.",
  ".OSOOOOOOSO.",
  "..OCCCCCsO..",
  "..OCbbbCsO..",
  "..OCCCCCsO..",
  "..OCbbbbsO..",
  "..OCCCCCsO..",
  ".OOOOOOOOOO.",
  ".OsLCCCCCSO.",
  "..OOOOOOOO..",
}
checkRows("ICON_SAC", ICON_SAC, 12); checkRows("ICON_POULPETTE", ICON_POULPETTE, 12); checkRows("ICON_QUETES", ICON_QUETES, 12)
local function iconFrame(name, rows)
  local c = cv(12, 12); stamp(c, 0, 0, rows)
  return { name = name, ms = 100, layers = { { name = "picto", cv = c } } }
end
write("ui_tab_icons", 12, 12, {
  iconFrame("sac", ICON_SAC), iconFrame("poulpette", ICON_POULPETTE), iconFrame("quetes", ICON_QUETES),
}, {
  "ui_tab_icons -- construit par interface.lua, puis retouchable a la main.",
  "Pictos 12x12 des onglets du Sac : sac a dos / tete de Poulpette / parchemin.",
})

-- ================================================================ separateur
-- tige de laiton de 3 px (lignes 1-3), d'un bord interieur du cadre a l'autre ; colonnes identiques.
local divider = cv(16, 5)
do
  for x = 0, 15 do divider:set(x, 1, "Y"); divider:set(x, 2, "y"); divider:set(x, 3, "v") end

end
write("ui_divider", 16, 5, { { name = "separateur", ms = 100, layers = { { name = "tige", cv = divider } } } }, {
  "ui_divider -- construit par interface.lua, puis retouchable a la main.",
  "Separateur : tige de laiton de 3 px (lignes 1 a 3), posee d'un bord",
  "interieur du cadre a l'autre ; colonnes identiques (etirable).",
})

-- ================================================================ case de rangee
-- 20x20 en 9 tranches : coins 6, milieu 8 UNIFORME dans les deux sens (etire
-- par le code a la hauteur et a la largeur de la rangee). Creux dans la
-- toile : ombre en haut (le bord porte ombre), reflet en bas. Legendaire :
-- bord de laiton (clair en haut a gauche, ombre en bas a droite).
local SW = 20
local function slot(gold)
  local c = cv(SW, SW)
  local function inS(x, y) return inRRect(x, y, 0, 0, SW - 1, SW - 1, 4) end
  for y = 0, SW - 1 do
    for x = 0, SW - 1 do
      if inS(x, y) then
        local ch = "k"
        local edge = not inS(x - 1, y) or not inS(x + 1, y) or not inS(x, y - 1) or not inS(x, y + 1)
        if edge then
          if gold then
            local litSide = (y <= 1) or (x <= 1)
            local darkSide = (y >= SW - 2) or (x >= SW - 2)
            ch = (litSide and not darkSide) and "y" or "v"
            if (y <= 1 and x <= 6) or (x <= 1 and y <= 6) then ch = "Y" end
          else
            ch = "E"
          end
        elseif y == 1 then ch = "K"
        elseif y == SW - 2 then ch = "q" end
        c:set(x, y, ch)
      end
    end
  end
  return c
end
write("ui_slot", SW, SW, {
  { name = "normale", ms = 100, layers = { { name = "case", cv = slot(false) } } },
  { name = "legendaire", ms = 100, layers = { { name = "case", cv = slot(true) } } },
}, {
  "ui_slot -- construit par interface.lua, puis retouchable a la main.",
  "Case d'une rangee du Sac en 9 tranches : coins 6, milieu 8 aux lignes et",
  "colonnes identiques (etire). Normale : creux bleu nuit. Legendaire : bord de laiton.",
})

-- ================================================================ barre
-- 12x10 : bouts 4, milieu 4 UNIFORME. Frame 0 : cadre (contour, anneau de
-- laiton, creux bleu nuit). Frame 1 : remplissage (bleu XP) a poser par-dessus,
-- dessine avec la meme fonction 3 tranches sur la largeur remplie (>= 8).
local bar = cv(12, 10)
local fill = cv(12, 10)
do
  for y = 0, 9 do
    for x = 0, 11 do
      if inRRect(x, y, 0, 0, 11, 9, 2) then
        local ch
        if not inRRect(x - 1, y, 0, 0, 11, 9, 2) or not inRRect(x + 1, y, 0, 0, 11, 9, 2)
          or not inRRect(x, y - 1, 0, 0, 11, 9, 2) or not inRRect(x, y + 1, 0, 0, 11, 9, 2) then ch = "O"
        elseif y == 1 or x == 1 then ch = "y"
        elseif y == 8 or x == 10 then ch = "v"
        elseif y == 2 then ch = "E"
        else ch = "E" end
        if (x == 1 and y == 8) then ch = "v" end
        if (x == 10 and y == 1) then ch = "y" end
        bar:set(x, y, ch)
      end
    end
  end
  for y = 2, 7 do
    for x = 2, 9 do
      local corner = (x == 2 or x == 9) and (y == 2 or y == 7)
      if not corner then
        local ch = "3"
        if y == 2 then ch = "4" elseif y >= 6 then ch = "2" end
        if x == 9 and y > 2 then ch = "2" end
        fill:set(x, y, ch)
      end
    end
  end
  fill:set(3, 3, "W")
end
write("ui_bar", 12, 10, {
  { name = "cadre", ms = 100, layers = { { name = "barre", cv = bar } } },
  { name = "remplissage", ms = 100, layers = { { name = "barre", cv = fill } } },
}, {
  "ui_bar -- construit par interface.lua, puis retouchable a la main.",
  "Barre en 3 tranches (bouts 4, milieu 4 aux colonnes identiques, etire) :",
  "frame 0 cadre de laiton et creux bleu nuit, frame 1 remplissage bleu XP",
  "(meme decoupe, pose par-dessus sur la largeur remplie, 8 px minimum).",
})

-- ================================================================ interrupteur
-- 36x18 : piste en pilule (lignes 5-12, tranche d'1 px ligne 13) et gros
-- bouton creme a tranche (comme les medaillons). Active : piste verte, bouton
-- a droite, trait clair « | » ; coupe : piste grise, bouton a gauche, rond « o ».
local TGW, TGH = 36, 18
local function toggle(on)
  local c = cv(TGW, TGH)
  local track = cv(TGW, TGH)
  for y = 5, 13 do
    for x = 4, 31 do
      if inRRect(x, y, 4, 5, 31, 13, 4) then
        local ch
        if y == 13 then ch = on and "5" or "g"
        elseif on then ch = (y == 5) and "6" or ((y == 12) and "8" or "7")
        else ch = (y == 5) and "g" or ((y == 12) and "h" or "f") end
        track:set(x, y, ch)
      end
    end
  end
  if on then
    for y = 7, 10 do track:set(11, y, "8") end
  else
    stamp(track, 23, 7, { ".hh.", "h..h", "h..h", ".hh." })
  end
  outline(track, "O")
  over(c, track)
  local knob = cv(TGW, TGH)
  local kx, ky, kr = on and 25.5 or 10.5, 8.5, 6.4
  for y = 0, TGH - 1 do
    for x = 0, TGW - 1 do
      if inDisc(x, y, kx, ky, kr) then
        local dx, dy = x + 0.5 - kx, y + 0.5 - ky
        local d = math.sqrt(dx * dx + dy * dy)
        local ch = "C"
        if d > kr - 1.6 then
          local ld = -(dx * 0.55 + dy * 0.83) / math.max(d, 0.01)
          if ld > 0.25 then ch = "L" elseif ld < -0.25 then ch = "s" end
        end
        knob:set(x, y, ch)
      elseif inDisc(x, y - 1, kx, ky, kr) then
        knob:set(x, y, "S")
      end
    end
  end
  outline(knob, "O")
  over(c, knob)
  return c
end
write("ui_toggle", TGW, TGH, {
  { name = "coupe", ms = 100, layers = { { name = "interrupteur", cv = toggle(false) } } },
  { name = "active", ms = 100, layers = { { name = "interrupteur", cv = toggle(true) } } },
}, {
  "ui_toggle -- construit par interface.lua, puis retouchable a la main.",
  "Interrupteur 36x18 : coupe (piste grise, bouton a gauche) / active (piste",
  "verte, bouton a droite). Bouton creme a tranche, comme les medaillons.",
})

-- ================================================================ marques
local MARK_BULLE = {
  "...........",
  "...........",
  "....111....",
  "...14331...",
  "..14W3321..",
  "..1433321..",
  "..1333221..",
  "...13221...",
  "....111....",
  "...........",
  "...........",
}
local MARK_COCHE = {
  "...........",
  "........OO.",
  ".......O87O",
  "......O87O.",
  ".OO..O87O..",
  "O87OO87O...",
  "O6787876O..",
  ".O6787O....",
  "..O66O.....",
  "...OO......",
  "...........",
}
local MARK_FLECHE = {
  "...........",
  "...........",
  "......O....",
  "......OO...",
  ".OOOOOOyO..",
  ".OYYYYYyyO.",
  ".OvvvvvvO..",
  ".OOOOOOvO..",
  "......OO...",
  "......O....",
  "...........",
}
local MARK_ETINCELLE = {
  ".....O.....",
  "....OYO....",
  "....OyO....",
  "...OYyvO...",
  ".OOYyYyvOO.",
  "OYyyYWYyyvO",
  ".OOvyYyvOO.",
  "...OvyvO...",
  "....OvO....",
  "....OvO....",
  ".....O.....",
}
for n, r in pairs({ MARK_BULLE = MARK_BULLE, MARK_COCHE = MARK_COCHE, MARK_FLECHE = MARK_FLECHE, MARK_ETINCELLE = MARK_ETINCELLE }) do checkRows(n, r, 11) end
local function markFrame(name, rows)
  local c = cv(11, 11); stamp(c, 0, 0, rows)
  return { name = name, ms = 100, layers = { { name = "marque", cv = c } } }
end
write("ui_marks", 11, 11, {
  markFrame("puce", MARK_BULLE), markFrame("coche", MARK_COCHE), markFrame("fleche", MARK_FLECHE), markFrame("etincelle", MARK_ETINCELLE),
}, {
  "ui_marks -- construit par interface.lua, puis retouchable a la main.",
  "Marques 11x11 des listes : puce (bulle) / coche (vert) / fleche (laiton) /",
  "etincelle (laiton, signe des objets legendaires).",
})

end)
