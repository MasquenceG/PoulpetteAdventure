-- Poulpette : construction des formes de base, pour toutes ses animations.
--
--   .\assets-src\personnages\poulpette\build.ps1 -Rig
--   (ECRASE les .pxs : ne plus le relancer une fois qu'on les retouche a la main)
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
-- (assets-src/reference/*.jpg) et la fiche modele choisie (concept 1).
--
-- Chaque tentacule est un trace : on avance pas a pas en tournant de plus en
-- plus (la spirale), en tamponnant un disque qui s'affine vers la pointe.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 48, 48
local LIGHT = px.light(-0.45, -0.7, 0.9)   -- lumiere en haut a gauche

-- Palette partagee du jeu (assets-src/palette.pxs) : O contour, E yeux,
-- W reflet, S s C L creme (ombre -> lumiere), D d dessous mauve.
local PALETTE = "include ../../palette.pxs\n"

local RAMP = { "S", "s", "C", "L" }
local DARKER = { L = "C", C = "s", s = "s", S = "S", d = "d", D = "D", O = "O" }

-- ---------------------------------------------------------------- pieces
-- Briques de lib/pixel.lua : px.sphere (la tete), px.tube (un tentacule :
-- tige puis spirale, dessous mauve dans la boucle), px.drawPart (contour +
-- remplissage), px.fillHoles (coeur des spirales).

local function head(p)
  -- bas de la tete dans l'ombre des tentacules
  return px.sphere(FW, FH, p.cx, p.cy, p.rx, p.ryTop, p.ryBot, { ramp = RAMP, light = LIGHT, bottom = { 0.75, 1.2 }, th = { 0.18, 0.40, 0.80 } })
end

local function tentacle(p)
  -- trait entre deux tours de spirale : mauve fonce plutot que contour noir
  -- (un trait noir dans une spirale de quelques pixels se lit comme un
  -- gribouillis, pas comme un enroulement)
  return px.tube(FW, FH, p, { ramp = RAMP, light = LIGHT, under = { "D", "d" },
                              darker = p.dark and DARKER or nil, sep = "D" })
end
-- ---------------------------------------------------------------- vues

-- Yeux agrandis (retour vers l'esprit de la fiche modele IA que
-- l'utilisateur aimait) : plus grands, plus ronds, plus rapproches, reflet
-- large en haut a gauche.
-- Yeux encore agrandis (retour utilisateur, ajustement post-2e-passe) :
-- masque 5x5 -> 7x7 (diametre +2px), coins toujours vides pour rester rond.
-- Retour utilisateur (3e passe, 1/3) : "grands yeux noirs, on dirait un
-- demon". Essai : disque E presque plein -> fond Y (blanc d'oeil) avec
-- petite pupille E centree. Rejete a la capture d'ecran (3e passe, 2/3) :
-- "pourquoi un demi-cercle et pas un cercle complet ? il fallait garder la
-- meme dimension du noir, mais augmenter le blanc A L'INTERIEUR de l'oeil
-- comme sur la peluche (assets-src/reference/peluche_face.jpg)". Le bug
-- venait du fond Y qui, combine a une pupille E mal centree dans le masque
-- 7x7, donnait un residu de Y en croissant sur un cote au lieu d'un disque
-- noir rond. Corrige : plus de fond Y (retire de ces masques), le disque
-- noir E redevient plein et rond (meme silhouette exterieure 7x7, coins
-- vides, que la 2e passe -- le noir ne retrecit pas). Deux reflets W poses
-- SUR le disque noir (pas un anneau de blanc autour d'une pupille) : un
-- gros rond en haut a gauche, un petit point distinct juste a cote/dessous,
-- comme les deux touches de lumiere sur l'oeil de la peluche. Les deux
-- reflets couvrent ~40-45% du disque (peluche : "elle ne fait pas peur car
-- 45% de l'oeil est blanc").
local EYE = { "..EEE..", ".WWEEE.", "WWWEEEE", "WWEEEEE", "EEWEEEE", ".EEEEE.", "..EEE.." }
local EYE_SHUT = { ".......", ".......", "..EEE..", "EEEEEEE", "..EEE..", ".......", "......." }
local EYE_SIDE = { ".EEEE..", "WWEEEE.", "WWEEEE.", "EWEEEE.", "EEEEEE.", ".EEEE..", "......." }
local EYE_SIDE_SHUT = { ".......", ".......", ".EEEE..", "EEEEEE.", ".EEEE..", ".......", "......." }

-- Disposition des tentacules, cote gauche ; le cote droit n'est PAS un pur
-- miroir (voir RIGHT_JITTER) : un vrai organisme n'a jamais deux moities
-- rigoureusement identiques, et la repetition mecanique est ce qui donnait
-- l'impression de tentacules "en plastique" mal raccordes au corps.
--
-- Racines reculees plus bas et plus loin sous le dome (y avance, x elargi) :
-- avec la tete agrandie (rx 13.5), les tentacules doivent clairement sortir
-- de SOUS le dome, pas naitre colles a mi-hauteur. Tige (len) allongee pour
-- une grande courbe ample avant que la spirale ne s'enroule (comme la fiche
-- modele) au lieu d'un enroulement immediat contre la tete. w0 elargi : base
-- charnue, raccord net au corps.
-- Retour utilisateur (3e passe) : "les 2 tentacules avant sont ENCORE trop
-- envahissantes" malgre la reduction precedente (10-20%). Cette fois on va
-- plus loin sur "cote" et "avant" (les deux qui debordent le plus devant le
-- visage en vue de face) : len rabote une nouvelle fois (~25-30% de plus),
-- ET la spirale s'enroule plus tot (curl un peu plus fort) pour que le
-- tentacule se replie sur lui-meme au lieu de s'etaler loin devant le corps.
-- Racines "cote"/"avant" avancees vers le centre de la tete (dx/dy calcules
-- contre l'ellipse reelle de px.sphere, marge ~1.5px) : au rayon w0/2
-- d'alors, leur disque de depart tombait hors du dome (gap mesure, pas
-- visuel) -- raccord manquant meme si peu visible de face. Voir point 3.
local FRONT_LEFT = {
  { name = "haut", x = 12, y = 23, angle = 205, len = 6, w0 = 6.2, w1 = 2.4, bend = -14, curl = 340, R0 = 4.2, R1 = 1.7, layer = "fond" },
  { name = "cote", x = 15.5, y = 25.3, angle = 158, len = 5.5, w0 = 6.0, w1 = 2.3, bend = -4, curl = 345, R0 = 4.0, R1 = 1.6, layer = "fond" },
  { name = "avant", x = 18.9, y = 26.9, angle = 122, len = 6, w0 = 6.4, w1 = 2.3, bend = 20, curl = -350, R0 = 4.3, R1 = 1.6, layer = "avant" },
}

-- Petites variations fixes (pas aleatoires : reproductible) qui cassent la
-- symetrie miroir sur le cote droit, membre par membre.
local RIGHT_JITTER = { haut = { dlen = 1, dangle = -4 }, cote = { dlen = -1, dangle = 3 }, avant = { dlen = 1, dangle = -3 } }

local function mirror(t)
  local m = {}
  for k, v in pairs(t) do m[k] = v end
  m.x = FW - t.x
  m.angle = 180 - t.angle
  m.bend = -(t.bend or 0)
  m.curl = -t.curl
  local j = RIGHT_JITTER[t.name]
  if j then
    m.len = m.len + (j.dlen or 0)
    m.angle = m.angle + (j.dangle or 0)
  end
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
  local m = { x = 24, y = 28, angle = 90, len = 4, w0 = 5.6, w1 = 2.2, bend = 0, curl = 260, R0 = 3.2, R1 = 1.6 }
  m.y = m.y + (fp.ty or 0)
  m.curl = m.curl + (fp.curl or 0)
  m.layer = "fond"
  m.dark = true
  table.insert(list, 1, m)
  return list
end

-- Profil : un tentacule qui traine derriere (a gauche), un qui avance devant
-- (a droite), deux dessous. Silhouette plus large que la tete, comme la
-- fiche modele de profil ; aucun ne remonte sur le visage.
--
-- BUG corrige (point 3, 3e passe) : sur walk_side, les 4 racines tombaient
-- hors de l'ellipse de tete (gap mesure de 0.6 a 2.5px selon le membre, en
-- comparant le disque de racine, rayon w0/2, au bord reel de px.sphere a cet
-- angle) -- un vide visible entre le dome et le tentacule. x/y avances vers
-- le centre de la tete (calcul par script, marge ~1.5px de recouvrement)
-- pour que chaque tentacule parte bien DU bord du dome, sur toutes les vues.
local SIDE = {
  { x = 15.1, y = 24.2, angle = 172, len = 10, w0 = 6.2, w1 = 2.4, bend = 8, curl = 320, R0 = 4.2, R1 = 1.7, layer = "fond", dark = true, ph = 0 },
  { x = 28.1, y = 24.5, angle = 22, len = 11, w0 = 6.2, w1 = 2.4, bend = -10, curl = -300, R0 = 4.2, R1 = 1.7, layer = "fond", dark = true, ph = 2 },
  { x = 17.1, y = 25.1, angle = 118, len = 7, w0 = 6.6, w1 = 2.4, bend = 10, curl = 320, R0 = 4.4, R1 = 1.7, layer = "avant", ph = 1 },
  { x = 25.9, y = 25.4, angle = 68, len = 7, w0 = 6.6, w1 = 2.4, bend = -10, curl = -320, R0 = 4.4, R1 = 1.7, layer = "avant", ph = 3 },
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
    cx = (view == "side" and 22 or 24) + (fp.hx or 0),
    -- tete haute (dome), agrandie vers l'esprit de la fiche modele IA
    -- (dome dominant, ~60% de la largeur du cadre) : son centre descend
    -- d'un cran pour que le sommet ne touche jamais la ligne 0, meme etiree
    -- (attaque, propulsion) ; de profil, la tete descend de 1 et les
    -- tentacules de 3, pour garder le sommet et le bas sur les memes lignes
    -- que de face
    cy = 15 + GY + (view == "side" and 1 or 0) + (fp.hy or 0),
    rx = 13.5 * sx, ryTop = 14 * sy, ryBot = 11 * sy,
  }
  local tents = (view == "side") and tentaclesSide(fp) or tentaclesFront(fp, view == "up")
  for _, t in ipairs(tents) do t.y = t.y + GY + (view == "side" and 3 or 0) end
  for _, t in ipairs(tents) do if t.layer == "fond" then px.drawPart(L.fond, tentacle(t), "O") end end
  for _, t in ipairs(tents) do if t.layer == "avant" then px.drawPart(L.avant, tentacle(t), "O") end end
  px.drawPart(L.tete, head(hd), "O")

  -- Coeur des spirales : un trou ferme laisserait voir le sol au milieu
  -- d'une boucle ; on le bouche avec la couleur du dessous des tentacules.
  px.fillHoles(L.fond, "d", { L.fond, L.avant, L.tete })

  local cx, cy = math.floor(hd.cx + 0.5), math.floor(hd.cy + 0.5)
  if view == "down" then
    -- yeux encore agrandis (7x7, ajustement post-2e-passe) : meme centrage
    -- que le masque 5x5 precedent, stamp recale de -1 en x/y (demi-delta de
    -- taille) pour garder les memes centres visuels.
    local ex = math.floor(5.5 * sx + 0.5)
    local eyes = fp.blink and EYE_SHUT or EYE
    L.visage:stamp(cx - ex - 3, cy - 1, eyes)
    L.visage:stamp(cx + ex - 4, cy - 1, eyes)
    L.visage:stamp(cx - 2, cy + 6, { "E..E", ".EE." })
  elseif view == "side" then
    -- face tournee vers la droite, donc cote ombre : yeux et bouche assez
    -- haut pour rester sur le creme, loin du bas assombri de la tete
    L.visage:stamp(cx + 4, cy - 4, fp.blink and EYE_SIDE_SHUT or EYE_SIDE)
    L.visage:stamp(cx + 9, cy + 3, { "E.", ".E" })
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
  -- Attaque plus dynamique (retour utilisateur, 2e passe) : anticipation
  -- (repli) plus marquee, impact plus explosif (etirement et ecartement
  -- plus amples, tentacules plus longs), retour plus visible avant le repos.
  { file = "poulpette_attack", view = "down", ms = 90, frames = {
    { hy = -2, sx = 0.88, sy = 1.14, spread = -16, len = -1, curl = 90 },
    { hy = 3, sx = 1.16, sy = 0.84, spread = 30, lenFront = 4, curl = -60 },
    { hy = 1, sx = 1.07, sy = 0.94, spread = 16, lenFront = 2, curl = -28 },
    { hy = 0, sx = 1.0, sy = 1.0, spread = 4 },
  } },
  { file = "poulpette_attack_up", view = "up", ms = 90, frames = {
    { hy = 3, sx = 0.88, sy = 1.14, spread = -16, len = -1, curl = 90 },
    { hy = -3, ty = -3, sx = 1.14, sy = 0.86, spread = 30, curl = -60 },
    { hy = -1, ty = -1, sx = 1.05, sy = 0.96, spread = 16, curl = -28 },
    { hy = 0, ty = 0, spread = 4 },
  } },
  { file = "poulpette_attack_side", view = "side", ms = 90, frames = {
    { hx = -3, tx = -2, lean = 16, curl = 90 },
    { hx = 5, tx = 4, lean = -20, reach = 5, curl = -60 },
    { hx = 3, tx = 2, lean = -9, reach = 3, curl = -28 },
    { hx = 0, tx = 0, lean = 2 },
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