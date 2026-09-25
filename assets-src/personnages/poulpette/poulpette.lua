-- Poulpette : construction des formes de base, pour toutes ses animations.
--
--   cd sprites\poulpette ; ..\..\ase.ps1 lua poulpette.lua
--
-- Ecrit un fichier .pxs par animation du jeu (poulpette_idle.pxs, ...), en
-- vrai pixel art : cadre natif 48x48 affiche sur 48 unites monde (1 pixel =
-- 1 unite, comme les tuiles de 32), palette de 9 couleurs, contours 1 px sans
-- anti-aliasing. Les .pxs sont ensuite la source : on les retouche au pixel
-- pres, puis `ase.ps1 build`.
--
-- Anatomie : une pieuvre n'a pas de jambes. Une tete ronde, et des tentacules
-- effiles qui partent de sous la tete et s'enroulent en spirale au bout, le
-- dessous (ventouses) plus sombre et mauve. Reference : la peluche
-- (muses/*.jpg) et les planches actuelles du jeu.
--
-- Chaque tentacule est un trace : on avance pas a pas en tournant de plus en
-- plus (la spirale), en tamponnant un disque qui s'affine vers la pointe.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 48, 48
local LIGHT = px.light(-0.45, -0.7, 0.9)   -- lumiere en haut a gauche

local PALETTE = [[
palette
. transparent
O #2a1c24    # contour
D #7e5560    # dessous des tentacules, fonce
d #a77a73    # dessous des tentacules
S #c9a98f    # ombre
s #e3cfae    # demi-ombre
C #f7eecb    # creme
L #fdf9e6    # lumiere
E #1a1216    # yeux, bouche
W #ffffff    # reflet des yeux
]]

local RAMP = { "S", "s", "C", "L" }
local DARKER = { L = "C", C = "s", s = "s", S = "S", d = "d", D = "D", O = "O" }

-- ---------------------------------------------------------------- pieces
-- Briques de lib/pixel.lua : px.sphere (la tete), px.tube (un tentacule :
-- tige puis spirale, dessous mauve dans la boucle), px.drawPart (contour +
-- remplissage), px.fillHoles (coeur des spirales).

local function head(p)
  -- bas de la tete dans l'ombre des tentacules
  return px.sphere(FW, FH, p.cx, p.cy, p.rx, p.ryTop, p.ryBot, { ramp = RAMP, light = LIGHT, bottom = { 0.75, 1.2 } })
end

local function tentacle(p)
  -- trait entre deux tours de spirale : mauve fonce plutot que contour noir
  -- (un trait noir dans une spirale de quelques pixels se lit comme un
  -- gribouillis, pas comme un enroulement)
  return px.tube(FW, FH, p, { ramp = RAMP, light = LIGHT, under = { "D", "d" },
                              darker = p.dark and DARKER or nil, sep = "D" })
end
-- ---------------------------------------------------------------- vues

local EYE = { ".EE.", "EWEE", "EEEE", ".EE." }
local EYE_SHUT = { "....", "....", "EEEE", "...." }
local EYE_SIDE = { ".EE", "EWE", "EEE", ".EE" }
local EYE_SIDE_SHUT = { "...", "...", "EEE", "..." }

-- Disposition des tentacules, cote gauche ; le cote droit est son miroir.
-- angle : 0 = droite, 90 = bas. curl > 0 : la pointe s'enroule dans le sens
-- horaire (vers l'exterieur et le haut pour le cote gauche).
local FRONT_LEFT = {
  { name = "haut", x = 15, y = 18, angle = 198, len = 4, w0 = 5.0, w1 = 2.2, bend = -10, curl = 330, R0 = 3.8, R1 = 1.6, layer = "fond" },
  { name = "cote", x = 17, y = 21, angle = 150, len = 6, w0 = 5.0, w1 = 2.2, bend = 0, curl = 320, R0 = 3.8, R1 = 1.6, layer = "fond" },
-- { name = "milieu", x = 22, y = 23, angle = 96, len = 7, w0 = 5.0, w1 = 2.2, bend = -12, curl = 300, R0 = 3.4, R1 = 1.6, layer = "fond" },
  { name = "avant", x = 20, y = 22, angle = 125, len = 8, w0 = 5.5, w1 = 2.2, bend = 25, curl = -330, R0 = 4.2, R1 = 1.6, layer = "avant" },
}

local function mirror(t)
  local m = {}
  for k, v in pairs(t) do m[k] = v end
  m.x = FW - t.x
  m.angle = 180 - t.angle
  m.bend = -(t.bend or 0)
  m.curl = -t.curl
  return m
end

local function copy(t) local m = {} for k, v in pairs(t) do m[k] = v end return m end

-- fp : parametres de la frame (voir ANIMS)
local function tentaclesFront(fp, back)
  local list = {}
  for _, t in ipairs(FRONT_LEFT) do
    for side = -1, 1, 2 do
      local c = copy(t)
      local spread = (fp.spread or 0) + (side < 0 and (fp.spreadL or 0) or (fp.spreadR or 0))
      c.angle = c.angle + spread
      c.curl = c.curl + (fp.curl or 0)
      c.len = c.len + (fp.len or 0) + ((c.name == "avant") and (fp.lenFront or 0) or 0)
      c.y = c.y + (fp.ty or 0)
      if side > 0 then c = mirror(c) end
      if back then
        -- de dos : les tentacules avant sont caches derriere la tete, les
        -- autres passent devant ; tous un cran plus sombres cote ombre
        c.layer = (c.name == "avant") and "fond" or "avant"
        c.dark = (c.name == "avant")
      else
        c.dark = (c.layer == "fond")
      end
      list[#list + 1] = c
    end
  end
  -- petit tentacule du milieu, a l'arriere : casse l'arche entre les deux
  -- tentacules avant (sinon on croirait deux jambes)
  local m = { x = 24, y = 24, angle = 90, len = 3, w0 = 5.0, w1 = 2.2, bend = 0, curl = 260, R0 = 3.0, R1 = 1.6 }
  m.y = m.y + (fp.ty or 0)
  m.curl = m.curl + (fp.curl or 0)
  m.layer = "fond"
  m.dark = true
  table.insert(list, 1, m)
  return list
end

local SIDE = {
  { x = 17, y = 19, angle = 190, len = 3, w0 = 5.0, w1 = 2.2, bend = -10, curl = 320, R0 = 3.6, R1 = 1.6, layer = "fond", dark = true, ph = 0 },
  { x = 27, y = 22, angle = 25, len = 4, w0 = 5.0, w1 = 2.2, bend = 10, curl = -300, R0 = 3.6, R1 = 1.6, layer = "fond", dark = true, ph = 2 },
  { x = 18, y = 22, angle = 130, len = 5, w0 = 5.5, w1 = 2.2, bend = 10, curl = 320, R0 = 4.0, R1 = 1.6, layer = "avant", ph = 1 },
  { x = 23, y = 23, angle = 100, len = 5, w0 = 5.5, w1 = 2.2, bend = -10, curl = -320, R0 = 4.0, R1 = 1.6, layer = "avant", ph = 3 },
  { x = 28, y = 23, angle = 40, len = 5, w0 = 5.5, w1 = 2.2, bend = 10, curl = 300, R0 = 4.0, R1 = 1.6, layer = "avant", ph = 2 },
}

local function tentaclesSide(fp)
  local list = {}
  for _, t in ipairs(SIDE) do
    local c = copy(t)
    local wave = fp.wave and fp.wave[t.ph + 1] or 0
    c.angle = c.angle + wave * (c.x < 23 and 1 or -1) + (fp.lean or 0)
    c.curl = c.curl + (fp.curl or 0) * (c.curl > 0 and 1 or -1)
    c.len = c.len + (fp.len or 0)
    if c.angle < 70 and fp.reach then c.len = c.len + fp.reach; c.angle = c.angle - fp.reach * 3 end
    c.x = c.x + (fp.tx or 0)
    c.y = c.y + (fp.ty or 0)
    list[#list + 1] = c
  end
  return list
end

-- Decalage vertical global : le bas des tentacules tombe vers la ligne 38,
-- bas du cercle de collision du jeu (centre 24, rayon 14).
local GY = 2

local function render(view, fp)
  local L = { fond = px.canvas(FW, FH), avant = px.canvas(FW, FH), tete = px.canvas(FW, FH), visage = px.canvas(FW, FH) }
  local sx, sy = fp.sx or 1, fp.sy or 1
  local hd = {
    cx = (view == "side" and 23 or 24) + (fp.hx or 0),
    cy = 13 + GY + (fp.hy or 0),
    rx = 11.5 * sx, ryTop = 10.5 * sy, ryBot = 9.5 * sy,
  }
  local tents = (view == "side") and tentaclesSide(fp) or tentaclesFront(fp, view == "up")
  for _, t in ipairs(tents) do t.y = t.y + GY end
  for _, t in ipairs(tents) do if t.layer == "fond" then px.drawPart(L.fond, tentacle(t), "O") end end
  for _, t in ipairs(tents) do if t.layer == "avant" then px.drawPart(L.avant, tentacle(t), "O") end end
  px.drawPart(L.tete, head(hd), "O")

  -- Coeur des spirales : un trou ferme laisserait voir le sol au milieu
  -- d'une boucle ; on le bouche avec la couleur du dessous des tentacules.
  px.fillHoles(L.fond, "D", { L.fond, L.avant, L.tete })

  local cx, cy = math.floor(hd.cx + 0.5), math.floor(hd.cy + 0.5)
  if view == "down" then
    local ex = math.floor(6.5 * sx + 0.5)
    local eyes = fp.blink and EYE_SHUT or EYE
    L.visage:stamp(cx - ex - 1, cy + 1, eyes)
    L.visage:stamp(cx + ex - 3, cy + 1, eyes)
    L.visage:stamp(cx - 2, cy + 5, { "E..E", ".EE." })
  elseif view == "side" then
    L.visage:stamp(cx + 5, cy + 1, fp.blink and EYE_SIDE_SHUT or EYE_SIDE)
    L.visage:stamp(cx + 6, cy + 5, { "..E", "EE." })
  end
  return L
end

-- ---------------------------------------------------------------- animations

local ANIMS = {
  { file = "poulpette_idle", view = "down", ms = 250, frames = {
    { },
    { sx = 1.02, sy = 0.98, spread = 3 },
    { sx = 1.04, sy = 0.96, hy = 1, spread = 5, blink = true },
    { sx = 1.02, sy = 0.98, spread = 3 },
  } },
  { file = "poulpette_walk_down", view = "down", ms = 125, frames = {
    { spreadL = 10, spreadR = -4, curl = 30 },
    { hy = -1, ty = -1, curl = -30 },
    { spreadL = -4, spreadR = 10, curl = 30 },
    { hy = -1, ty = -1, curl = -30 },
  } },
  { file = "poulpette_walk_up", view = "up", ms = 125, frames = {
    { spreadL = 10, spreadR = -4, curl = 30 },
    { hy = -1, ty = -1, curl = -30 },
    { spreadL = -4, spreadR = 10, curl = 30 },
    { hy = -1, ty = -1, curl = -30 },
  } },
  { file = "poulpette_walk_side", view = "side", ms = 125, frames = {
    { wave = { 12, 0, -12, 0 } },
    { hy = -1, ty = -1, wave = { 0, 12, 0, -12 } },
    { wave = { -12, 0, 12, 0 } },
    { hy = -1, ty = -1, wave = { 0, -12, 0, 12 } },
  } },
  { file = "poulpette_attack", view = "down", ms = 90, frames = {
    { hy = -1, sx = 0.95, sy = 1.05, spread = -8, curl = 60 },
    { hy = 2, sx = 1.08, sy = 0.92, spread = 18, lenFront = 2, curl = -40 },
    { hy = 1, sx = 1.04, sy = 0.96, spread = 10, lenFront = 1, curl = -20 },
    { },
  } },
  { file = "poulpette_attack_up", view = "up", ms = 90, frames = {
    { hy = 2, sx = 0.95, sy = 1.05, spread = -8, curl = 60 },
    { hy = -1, ty = -2, sx = 0.94, sy = 1.06, spread = 18, curl = -40 },
    { hy = 0, ty = -1, sx = 0.97, sy = 1.03, spread = 10, curl = -20 },
    { },
  } },
  { file = "poulpette_attack_side", view = "side", ms = 90, frames = {
    { hx = -2, tx = -1, lean = 10, curl = 60 },
    { hx = 3, tx = 2, lean = -12, reach = 3, curl = -40 },
    { hx = 2, tx = 1, lean = -6, reach = 2, curl = -20 },
    { },
  } },
  -- dash : ramassee en boule, tentacules replies sous la tete
  { file = "poulpette_dash", view = "down", ms = 80, frames = {
    { sx = 0.94, sy = 1.06, hy = 0, spread = 8, len = -3, curl = 90 },
    { sx = 0.92, sy = 1.08, hy = -1, ty = -1, spread = 10, len = -3, curl = 110 },
    { sx = 0.94, sy = 1.06, hy = 0, spread = 8, len = -3, curl = 90 },
    { sx = 0.97, sy = 1.03, hy = 0, spread = 4, len = -1, curl = 40 },
  } },
}

local ORDER = { "fond", "avant", "tete", "visage" }
local names = {}
for _, a in ipairs(ANIMS) do
  local frames = {}
  for i, fp in ipairs(a.frames) do
    local L = render(a.view, fp)
    local layers = {}
    for _, lname in ipairs(ORDER) do layers[#layers + 1] = { name = lname, cv = L[lname] } end
    frames[#frames + 1] = { name = "f" .. i, ms = a.ms, layers = layers }
  end
  px.writePxs(app.params.out .. "/" .. a.file .. ".pxs", {
    w = FW, h = FH, scale = 6, palette = PALETTE, frames = frames,
    comment = { a.file .. " — construit par poulpette.lua, puis retouchable a la main.",
                "Cadre natif 48x48 = 48 unites monde (voir src/game/render/Sprites.ts du jeu)." },
    tags = { { (a.file:gsub("^poulpette_", "")), 1, #a.frames } },
  })
  names[#names + 1] = a.file
end
print("[ok] " .. #names .. " animations : " .. table.concat(names, ", "))

end)