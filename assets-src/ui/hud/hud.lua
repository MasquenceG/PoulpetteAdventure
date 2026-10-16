-- Generateur des sprites du HUD, deuxieme passe de l'interface (memes regles
-- que la premiere : assets-src/ui/README.md, palette ../palette_ui.pxs) :
--   ui_attack_button  72x72 x 5  bouton d'attaque : normal / appuye / maintien 1/3 / maintien 2/3 / charge
--   ui_dash_ring      72x72 x 14 jauge de Propulsion (12 perles) : 0..12 perles bleues / prete (or)
--   ui_stick_base     90x90 x 1  anneau du joystick (laiton, contour prune, centre vide)
--   ui_stick_knob     24x24 x 1  pastille creme du joystick (suit le pouce)
--   ui_heart          15x14 x 2  coeur de vie : plein / vide (en creux)
--   ui_picto          12x12 x 5  cadenas / zzz / etoile / etoile vide / fleche vers le bas
--   ui_hint           32x26 x 1  bandeau d'indice en 3 tranches (bouts 12, milieu 8 repete)
--   ui_nameplate      24x19 x 1  languette du nom (dialogue) en 3 tranches (bouts 8, milieu 8 uniforme)
--   ui_close_button   36x36 x 2  bouton de fermeture : normal / appuye
--   ui_button         24x40 x 2  bouton vert en 3 tranches (bouts 10, milieu 4 uniforme) : normal / appuye
--
--   .\ase.ps1 lua assets-src\ui\hud\hud.lua --out assets-src\ui\hud
--   puis .\assets-src\build.ps1 -Filtre ui\hud
--
-- âš ï¸ Pas de marqueur @livrable : relancer ce script ECRASE les retouches
-- faites a la main dans les .pxs. Une fois un .pxs retouche, on retire son
-- sprite de la fin du script avant de relancer.
--
-- 1 pixel dessine = 1 pixel d'interface (src/game/ui/UiPixels.ts), sauf
-- ui_picto quand le jeu le pose dans le monde (cadenas du Bato, zzz de la
-- sieste) : 1 pixel = 1 unite, la taille des pixels des cartes.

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
local function inDisc(x, y, cx, cy, r)
  local dx, dy = x + 0.5 - cx, y + 0.5 - cy
  return dx * dx + dy * dy <= r * r
end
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
local function isEdge(c, x, y)
  return c:get(x, y) and (not c:get(x + 1, y) or not c:get(x - 1, y) or not c:get(x, y + 1) or not c:get(x, y - 1))
end
-- controle : rien sur le bord du cadre (sauf tranches repetables)
local function checkBorder(name, c)
  for x = 0, c.w - 1 do
    if c:get(x, 0) or c:get(x, c.h - 1) then error(name .. " : touche le bord haut/bas (colonne " .. x .. ")", 0) end
  end
  for y = 0, c.h - 1 do
    if c:get(0, y) or c:get(c.w - 1, y) then error(name .. " : touche le bord gauche/droit (ligne " .. y .. ")", 0) end
  end
end

local out = app.params.out
local function write(name, w, h, frames, comment)
  px.writePxs(out .. "/" .. name .. ".pxs", {
    w = w, h = h, scale = (w <= 16) and 16 or ((w <= 40) and 10 or 6),
    comment = comment, palette = PALETTE, frames = frames,
  })
  print("[ok] " .. name .. ".pxs")
end
local function one(name, c) return { name = name, ms = 100, layers = { { name = "dessin", cv = c } } } end

-- ================================================================ medaillon
-- Meme langage que ui_bag_button (interface.lua) : face creme, liserÃ© eclaire
-- en haut a gauche, tranche dessous, contour prune. `arc` (0..1) : part du
-- liserÃ© passee au laiton, dans le sens horaire depuis midi (maintien de
-- l'attaque). `gold` : anneau de laiton autour du contour (etat actif).
local function medallion(w, h, cx, cy, r, tranche, arc, gold)
  local c = cv(w, h)
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      if inDisc(x, y, cx, cy, r) then
        local dx, dy = x + 0.5 - cx, y + 0.5 - cy
        local d = math.sqrt(dx * dx + dy * dy)
        local ch = "C"
        if d > r - 1.6 then
          local lightDot = -(dx * 0.55 + dy * 0.83) / d
          local a = math.atan(dx, -dy)
          if a < 0 then a = a + 2 * math.pi end
          if arc and a <= arc * 2 * math.pi + 1e-6 then
            ch = "y"
            if lightDot > 0.25 then ch = "Y" elseif lightDot < -0.25 then ch = "v" end
          else
            if lightDot > 0.25 then ch = "L" elseif lightDot < -0.25 then ch = "s" end
          end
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

-- ================================================================ bouton d'attaque
-- 72x72 (82 px CSS sur le telephone vise, zone de tap de 84) : medaillon de
-- 47 px de diametre, epee de bois (une tentacule enroulee, essayee d'abord, se
-- lisait comme un serpent a cette taille).
local AW = 72
local ACX, ACY, AR = 36, 33, 23.2
-- Epee de bois (un jouet : on chatouille, on ne blesse pas), en diagonale du
-- bas-gauche vers le haut-droit : pommeau et garde de laiton, poignee de cuir
-- sombre, lame de bois claire a arete eclairee.
local function sword(dy)
  local c = cv(AW, AW)
  local ox, oy = 23.5, 46.5 + dy          -- centre du pommeau
  local ax, ay = 0.7071, -0.7071          -- axe de la lame
  local T_GRIP, T_GUARD, T_TIP = 3, 11, 36.5
  for y = 0, AW - 1 do
    for x = 0, AW - 1 do
      local px_, py_ = x + 0.5 - ox, y + 0.5 - oy
      local t = px_ * ax + py_ * ay        -- le long de l'epee
      local u = px_ * 0.7071 + py_ * 0.7071 -- perpendiculaire (< 0 : cote haut-gauche, eclaire)
      local ch
      if px_ * px_ + py_ * py_ <= 2.9 * 2.9 then
        ch = (u < -0.8) and "Y" or ((u > 1.0) and "v" or "y")             -- pommeau
      elseif t >= T_GRIP and t < T_GUARD - 1.6 and math.abs(u) <= 1.6 then
        ch = (u < -0.3) and "b" or "B"                                    -- poignee
      elseif t >= T_GUARD - 1.6 and t <= T_GUARD + 1.4 and math.abs(u) <= 7.2 then
        ch = (t < T_GUARD - 0.2) and "Y" or ((t > T_GUARD + 0.6) and "v" or "y")  -- garde
        if math.abs(u) > 6.2 then ch = "v" end
      elseif t > T_GUARD + 1.4 and t <= T_TIP then
        local hw = 3.1
        if t > T_TIP - 5 then hw = 3.1 * (T_TIP - t) / 5 end            -- pointe
        if math.abs(u) <= hw then
          if u < -1.2 then ch = "n" elseif u < 0.2 then ch = "L" elseif u < 1.6 then ch = "N" else ch = "b" end
          if t > T_TIP - 5 and u < 0.2 then ch = "n" end
        end
      end
      if ch then c:set(x, y, ch) end
    end
  end
  outline(c, "O")
  return c
end
local attackFrames = {}
do
  local defs = {
    { name = "normal", dy = 0, tr = 3 },
    { name = "appuye", dy = 2, tr = 1 },
    { name = "maintien1", dy = 2, tr = 1, arc = 1 / 3 },
    { name = "maintien2", dy = 2, tr = 1, arc = 2 / 3 },
    { name = "charge", dy = 2, tr = 1, arc = 1, gold = true },
  }
  for _, d in ipairs(defs) do
    local med = medallion(AW, AW, ACX, ACY + d.dy, AR, d.tr, d.arc, d.gold)
    checkBorder("ui_attack_button/" .. d.name, med)
    local ic = sword(d.dy)
    attackFrames[#attackFrames + 1] = { name = d.name, ms = 100, layers = { { name = "medaillon", cv = med }, { name = "epee", cv = ic } } }
  end
end
write("ui_attack_button", AW, AW, attackFrames, {
  "ui_attack_button -- construit par hud.lua, puis retouchable a la main.",
  "Bouton d'attaque (HUD, en bas a droite), 72x72 pixels d'interface centres",
  "sur la zone de tap (TouchControls.attackZone). Frames : normal / appuye",
  "(face descendue de 2 px) / maintien 1/3 et 2/3 (liserÃ© de laiton qui se",
  "remplit, Propulsion en charge) / charge (liserÃ© plein et anneau de laiton :",
  "relacher lance la Propulsion).",
})

-- ================================================================ jauge de Propulsion
-- 12 perles autour du medaillon (meme cadre 72x72, meme centre de dessin) :
-- frame n = n perles bleues allumees dans le sens horaire depuis midi,
-- frame 13 = prete (12 perles d'or). Perle eteinte = alveole bleu nuit.
local RING_CX, RING_CY, RING_R = 36, 34.5, 30.5
local PIPS = 12
local function pip(c, x0, y0, kind)
  local p = cv(7, 7)
  local ramp = (kind == "bleu") and { "1", "2", "3", "4" } or ((kind == "or") and { "V", "v", "y", "Y" } or { "q", "k", "K", "E" })
  disc(p, 3.5, 3.5, 2.7, ramp, { 0.30, 0.55, 0.80 })
  if kind ~= "vide" then p:set(2, 2, "W") end
  outline(p, "O")
  over(c, p, x0, y0)
end
local pipPos = {}
for i = 0, PIPS - 1 do
  local a = -math.pi / 2 + i * 2 * math.pi / PIPS
  local x = RING_CX + RING_R * math.cos(a)
  local y = RING_CY + RING_R * math.sin(a)
  pipPos[i + 1] = { math.floor(x - 3 + 1e-6), math.floor(y - 3 + 1e-6) }
end
local ringFrames = {}
for n = 0, PIPS + 1 do
  local c = cv(AW, AW)
  for i = 1, PIPS do
    local kind = (n == PIPS + 1) and "or" or ((i <= n) and "bleu" or "vide")
    pip(c, pipPos[i][1], pipPos[i][2], kind)
  end
  checkBorder("ui_dash_ring/" .. n, c)
  ringFrames[#ringFrames + 1] = one((n == PIPS + 1) and "prete" or ("perles" .. n), c)
end
write("ui_dash_ring", AW, AW, ringFrames, {
  "ui_dash_ring -- construit par hud.lua, puis retouchable a la main.",
  "Jauge de recharge de la Propulsion autour du bouton d'attaque (meme cadre",
  "72x72, meme centre) : frames 0 a 12 = nombre de perles bleues allumees",
  "(sens horaire depuis midi), frame 13 = prete (12 perles d'or).",
})

-- ================================================================ joystick
-- Anneau de laiton fin (la ou le pouce s'est pose) : rayon 42 pixels
-- d'interface = course du joystick (48 px CSS). Centre vide : on joue avec le
-- pouce dessus.
local SW = 90
local stickBase = cv(SW, SW)
do
  local cx, cy = SW / 2, SW / 2
  for y = 0, SW - 1 do
    for x = 0, SW - 1 do
      local dx, dy = x + 0.5 - cx, y + 0.5 - cy
      local d = math.sqrt(dx * dx + dy * dy)
      if d >= 40.6 and d <= 42.9 then
        local lightDot = -(dx * 0.55 + dy * 0.83) / d
        local ch = "y"
        if lightDot > 0.35 then ch = "Y" elseif lightDot < -0.35 then ch = "v" end
        stickBase:set(x, y, ch)
      end
    end
  end
  -- quatre reperes (rivets) aux points cardinaux, vers l'interieur
  for _, p in ipairs({ { 44, 4 }, { 44, 84 }, { 4, 44 }, { 84, 44 } }) do
    stickBase:set(p[1], p[2], "Y"); stickBase:set(p[1] + 1, p[2], "y")
    stickBase:set(p[1], p[2] + 1, "y"); stickBase:set(p[1] + 1, p[2] + 1, "v")
  end
  outline(stickBase, "O")
  checkBorder("ui_stick_base", stickBase)
end
write("ui_stick_base", SW, SW, { one("anneau", stickBase) }, {
  "ui_stick_base -- construit par hud.lua, puis retouchable a la main.",
  "Anneau du joystick dynamique, 90x90, centre la ou le pouce se pose :",
  "laiton de 2 px entre deux contours prune, rayon 42 (course du joystick).",
})

local KW = 24
local knob
do
  knob = medallion(KW, KW, 12, 11, 8.6, 2)
  -- tete de rivet de laiton au centre
  stamp(knob, 11, 10, { "Yy", "vV" })
  checkBorder("ui_stick_knob", knob)
end
write("ui_stick_knob", KW, KW, { one("pastille", knob) }, {
  "ui_stick_knob -- construit par hud.lua, puis retouchable a la main.",
  "Pastille du joystick (suit le pouce) : petit medaillon creme a tranche de",
  "2 px et rivet de laiton, 24x24.",
})

-- ================================================================ coeurs
local HEART = {
  "..xxx...xxx..",
  ".xxxxx.xxxxx.",
  "xxxxxxxxxxxxx",
  "xxxxxxxxxxxxx",
  "xxxxxxxxxxxxx",
  ".xxxxxxxxxxx.",
  "..xxxxxxxxx..",
  "...xxxxxxx...",
  "....xxxxx....",
  ".....xxx.....",
  "......x......",
}
checkRows("HEART", HEART, 13)
local function heart(full)
  local mask = cv(15, 14)
  stamp(mask, 1, 1, HEART)
  local c = cv(15, 14)
  for key in pairs(mask.p) do
    local x, y = key % 15, key // 15
    local up, left = mask:get(x, y - 1), mask:get(x - 1, y)
    local down, right = mask:get(x, y + 1), mask:get(x + 1, y)
    local ch
    if full then
      ch = "e"
      if not up or not left then ch = "Z" end
      if not down or not right then ch = "T" end
      if (not up or not left) and (not down or not right) then ch = (y < 6) and "Z" or "T" end
    else
      -- en creux : ombre en haut a gauche, reflet en bas a droite
      ch = "K"
      if not up or not left then ch = "E" end
      if not down or not right then ch = "q" end
      if (not up or not left) and (not down or not right) then ch = (y < 6) and "E" or "q" end
    end
    c:set(x, y, ch)
  end
  if full then
    -- reflet sur le lobe gauche
    c:set(3, 3, "W"); c:set(4, 3, "Z"); c:set(3, 4, "Z")
    -- tranche d'1 px sous la pointe et les flancs bas
    for key in pairs(mask.p) do
      local x, y = key % 15, key // 15
      if not mask:get(x, y + 1) and not c:get(x, y + 1) then c:set(x, y + 1, "Q") end
    end
  end
  outline(c, "O") -- cadre au plus juste : le contour occupe les bords (voulu)
  return c
end
write("ui_heart", 15, 14, { one("plein", heart(true)), one("vide", heart(false)) }, {
  "ui_heart -- construit par hud.lua, puis retouchable a la main.",
  "Coeur de vie du HUD, 15x14 pixels d'interface : plein (rouge, reflet,",
  "tranche d'1 px) / vide (en creux bleu nuit). Contour prune : lisible sur",
  "tous les decors.",
})

-- ================================================================ pictos
local P_CADENAS = {
  "....OOOO....",
  "...OhjjhO...",
  "..OhOOOOhO..",
  "..OjO..OfO..",
  "..OhO..OfO..",
  ".OOOOOOOOOO.",
  ".OYYYYYYYvO.",
  ".OYyyOOyyvO.",
  ".OYyyOOyyvO.",
  ".OyyyOOyyvO.",
  ".OvvvvvvvVO.",
  ".OOOOOOOOOO.",
}
checkRows("P_CADENAS", P_CADENAS, 12)
local function glyphs(parts)
  local c = cv(12, 12)
  for _, g in ipairs(parts) do
    for j, row in ipairs(g.rows) do
      for i = 1, #row do
        if row:sub(i, i) == "x" then c:set(g.x + i - 1, g.y + j - 1, (j == 1) and "L" or "C") end
      end
    end
  end
  -- ombre sur le bas-droit de chaque trait
  local shade = {}
  for key, v in pairs(c.p) do
    local x, y = key % 12, key // 12
    if not c:get(x + 1, y) and not c:get(x, y + 1) then shade[#shade + 1] = { x, y } end
  end
  for _, p in ipairs(shade) do c:set(p[1], p[2], "s") end
  outline(c, "O")
  return c
end
local zzz = glyphs({
  { x = 1, y = 1, rows = { "xxxxx", "...x.", "..x..", ".x...", "xxxxx" } },
  { x = 6, y = 6, rows = { "xxxx", "..x.", ".x..", "xxxx" } },
})
local function star(full)
  local c = cv(12, 12)
  local cx, cy, R, r = 6, 6.4, 5.4, 2.3
  local poly = {}
  for i = 0, 9 do
    local a = -math.pi / 2 + i * math.pi / 5
    local rr = (i % 2 == 0) and R or r
    poly[#poly + 1] = { cx + rr * math.cos(a), cy + rr * math.sin(a) }
  end
  local function inside(x, y)
    local ins = false
    local j = #poly
    for i = 1, #poly do
      local xi, yi, xj, yj = poly[i][1], poly[i][2], poly[j][1], poly[j][2]
      if ((yi > y) ~= (yj > y)) and (x < (xj - xi) * (y - yi) / (yj - yi) + xi) then ins = not ins end
      j = i
    end
    return ins
  end
  for y = 0, 11 do
    for x = 0, 11 do
      if inside(x + 0.5, y + 0.5) then c:set(x, y, full and "y" or "f") end
    end
  end
  local ed = {}
  for key in pairs(c.p) do
    local x, y = key % 12, key // 12
    local lit = not c:get(x, y - 1) or not c:get(x - 1, y)
    local dark = not c:get(x, y + 1) or not c:get(x + 1, y)
    if lit and not dark then ed[#ed + 1] = { x, y, full and "Y" or "h" }
    elseif dark and not lit then ed[#ed + 1] = { x, y, full and "v" or "g" } end
  end
  for _, p in ipairs(ed) do c:set(p[1], p[2], p[3]) end
  outline(c, "O")
  return c
end
local P_FLECHE = {
  "............",
  "............",
  ".OOOOOOOOOO.",
  ".OYYYYYYYyO.",
  "..OYyyyyvO..",
  "...OYyyvO...",
  "....OyvO....",
  ".....OO.....",
  "............",
  "............",
  "............",
  "............",
}
checkRows("P_FLECHE", P_FLECHE, 12)
local function rows(r) local c = cv(12, 12); stamp(c, 0, 0, r); return c end
write("ui_picto", 12, 12, {
  one("cadenas", rows(P_CADENAS)), one("zzz", zzz), one("etoile", star(true)),
  one("etoile_vide", star(false)), one("fleche_bas", rows(P_FLECHE)),
}, {
  "ui_picto -- construit par hud.lua, puis retouchable a la main.",
  "Pictos 12x12 : cadenas (Bato verrouille) / zzz (sieste) / etoile /",
  "etoile vide (difficulte d'une destination) / fleche vers le bas (suite",
  "du dialogue). Les deux premiers sont poses dans le monde (1 px = 1 unite).",
})

-- ================================================================ bandeau d'indice
-- 32x26 en 3 tranches : bouts 12, milieu 8 repete (piqure de periode 4).
-- Meme cuir cousu que ui_frame, en plus mince : bords haut/gauche/droite
-- 6 px, bas 7 (tranche de 2 px), interieur bleu nuit sur 13 lignes.
local HW, HH = 32, 26
local hint = cv(HW, HH)
do
  local mask = cv(HW, HH)
  for y = 0, HH - 1 do
    for x = 0, HW - 1 do
      if inRRect(x, y, 0, 0, HW - 1, HH - 1, 4) then mask:set(x, y, 1) end
    end
  end
  local LIT = { "O", "n", "st", "N", "b", "O", "E" }
  local RIGHT = { "O", "b", "sd", "b", "B", "O" }
  local BOTTOM = { "O", "B", "B", "b", "sd", "b", "O" }
  for y = 0, HH - 1 do
    for x = 0, HW - 1 do
      if mask:get(x, y) then
        local dT, dL, dR, dB = y, x, HW - 1 - x, HH - 1 - y
        local best, prof, d, along = nil, nil, 99, 0
        local cands = { { dT, LIT, x }, { dL, LIT, y }, { dR, RIGHT, y }, { dB - 1, BOTTOM, x } }
        for i, cnd in ipairs(cands) do
          if cnd[1] < d then d = cnd[1]; best = i; prof = cnd[2]; along = cnd[3] end
        end
        local depth = (best == 4) and dB or d
        local ch = prof[depth + 1] or "K"
        if ch == "st" then ch = ((along % 4) < 2) and "I" or "N"
        elseif ch == "sd" then ch = ((along % 4) < 2) and "i" or "b" end
        if isEdge(mask, x, y) then ch = "O" end
        hint:set(x, y, ch)
      end
    end
  end
  -- rivets de laiton au milieu des deux bouts
  stamp(hint, 2, 11, { "Yy", "vV" })
  stamp(hint, 28, 11, { "Yy", "vV" })
end
write("ui_hint", HW, HH, { one("bandeau", hint) }, {
  "ui_hint -- construit par hud.lua, puis retouchable a la main.",
  "Bandeau d'indice en 3 tranches : bouts 12, milieu 8 repete (piqure de",
  "periode 4 : largeur = 24 + n x 4). Cuir cousu, rivets de laiton,",
  "interieur bleu nuit (lignes 6 a 18) pour le texte blanc du code.",
})

-- ================================================================ languette du nom
-- 24x19 en 3 tranches (bouts 8, milieu 8 aux colonnes identiques) : plaque
-- bleu nuit bordee de laiton, tranche de laiton d'1 px ; posee a cheval sur
-- le bord haut de la boite de dialogue, nom en or.
local NW, NH = 24, 19
local plate = cv(NW, NH)
do
  local mask = cv(NW, NH)
  for y = 0, NH - 1 do
    for x = 0, NW - 1 do
      if inRRect(x, y, 0, 0, NW - 1, NH - 1, 3) then mask:set(x, y, 1) end
    end
  end
  for y = 0, NH - 1 do
    for x = 0, NW - 1 do
      if mask:get(x, y) then
        local ch = "K"
        if isEdge(mask, x, y) then ch = "O"
        elseif y == NH - 2 then ch = "V"
        elseif y == NH - 3 or x == NW - 2 then ch = "v"
        elseif y == 1 or x == 1 then ch = "Y"
        elseif y == 2 or x == 2 then ch = "E" end
        if not isEdge(mask, x, y) and x == 1 and y >= NH - 3 then ch = (y == NH - 2) and "V" or "v" end
        plate:set(x, y, ch)
      end
    end
  end
end
write("ui_nameplate", NW, NH, { one("languette", plate) }, {
  "ui_nameplate -- construit par hud.lua, puis retouchable a la main.",
  "Languette du nom dans la boite de dialogue, 3 tranches : bouts 8, milieu 8",
  "aux colonnes identiques (etire). Plaque bleu nuit bordee de laiton,",
  "tranche d'1 px (ligne 17).",
})

-- ================================================================ bouton de fermeture
local CW = 36
local function closeButton(pressed)
  local cy = pressed and 17 or 15
  local c = medallion(CW, CW, 18, cy, 13.2, pressed and 1 or 3)
  -- croix de cuir sombre, 3 px d'epaisseur
  for y = 0, CW - 1 do
    for x = 0, CW - 1 do
      local dx, dy = x + 0.5 - 18, y + 0.5 - cy
      if math.abs(dx) <= 5.2 and math.abs(dy) <= 5.2 and (math.abs(dx - dy) <= 1.5 or math.abs(dx + dy) <= 1.5) then
        c:set(x, y, (dx + dy < -1 and math.abs(dx - dy) > 0.5) and "b" or "B")
      end
    end
  end
  checkBorder("ui_close_button", c)
  return c
end
write("ui_close_button", CW, CW, { one("normal", closeButton(false)), one("appuye", closeButton(true)) }, {
  "ui_close_button -- construit par hud.lua, puis retouchable a la main.",
  "Bouton de fermeture (carte du monde) : medaillon creme a tranche, croix de",
  "cuir sombre. Frames : normal / appuye.",
})

-- ================================================================ bouton vert
-- 24x40 en 3 tranches (bouts 10, milieu 4 aux colonnes identiques, etire) :
-- face verte (le vert Â« active Â» de l'interrupteur), tranche de 3 px,
-- contour prune. Appuye : la face descend de 2 px, tranche d'1 px.
local BTW, BTH = 24, 40
local function button(pressed)
  local c = cv(BTW, BTH)
  local top = pressed and 3 or 1
  local t = pressed and 1 or 3
  local bottom = top + 33
  for y = 0, BTH - 1 do
    for x = 0, BTW - 1 do
      if inRRect(x, y, 1, top, BTW - 2, bottom, 6) then
        local ch = "7"
        local up = inRRect(x, y - 1, 1, top, BTW - 2, bottom, 6)
        local dn = inRRect(x, y + 1, 1, top, BTW - 2, bottom, 6)
        local lf = inRRect(x - 1, y, 1, top, BTW - 2, bottom, 6)
        local rt = inRRect(x + 1, y, 1, top, BTW - 2, bottom, 6)
        if not up or not lf then ch = "8" end
        if not dn or not rt then ch = "6" end
        if (not up or not lf) and (not dn or not rt) then ch = (y < top + 17) and "8" or "6" end
        c:set(x, y, ch)
      elseif t > 0 and inRRect(x, y - t, 1, top, BTW - 2, bottom, 6) then
        c:set(x, y, "5")
      end
    end
  end
  outline(c, "O")
  return c
end
write("ui_button", BTW, BTH, { one("normal", button(false)), one("appuye", button(true)) }, {
  "ui_button -- construit par hud.lua, puis retouchable a la main.",
  "Bouton d'action (Â« Larguer les amarres Â») en 3 tranches : bouts 10, milieu",
  "4 aux colonnes identiques (etire). Face verte, tranche de 3 px (1 appuye).",
})

end)
