-- Grosse Marmotte : boulangere ronde de l'ile des Guilis.
--
--   .\ase.ps1 lua assets-src\personnages\marmotte\marmotte.lua --out assets-src\personnages\marmotte
--   (ECRASE npc_marmotte.pxs : ne plus le relancer apres retouche manuelle)
--
-- TROISIEME essai (25/09/2026) : le 2e essai (git 11d33f7) a ete REJETE --
-- pas assez de pixels/detail par rapport aux PNG IA d'origine ("tu dessines
-- sur une trop petite zone"). Diagnostic : le moteur separe frameWidth/
-- frameHeight (resolution native du PNG) de drawWidth/drawHeight (taille
-- affichee en jeu, inchangee) -- rien n'oblige a dessiner au 1:1. Cette
-- version dessine a 3x la taille d'affichage (240x240 natif, downscale plus-
-- proche-voisin exact /3 vers 80x80 en jeu) : meme construction geometrique
-- que le 2e essai (SCALE * chaque coordonnee/rayon), avec plus de teintes
-- d'ombrage et de details fins que permet la resolution (plis de toque,
-- doigts distincts, texture de fourrure, pois de farine plus nombreux).
--
-- Fiche modele : "Grosse Marmotte 1" (boulangere ronde, toque, tablier,
-- rouleau a patisserie tenu a deux mains). GAME_DESIGN.md : une Guili,
-- boulangere, voix enjouee -- pas d'autre identite a inventer.
--
-- Cadre NATIF 240x240 (3x), affiche a 80x80 unites monde (Sprites.ts :
-- S("npc_marmotte.png", 4, 240, 240, 80, 80)). Npc.radius = 12, cercle de
-- collision calcule sur la taille AFFICHEE (inchangee) : bas du personnage =
-- centre(80,80 affiche) + 12 -> ligne 52 en unites affichees, ligne 156 en
-- pixels natifs (52 * 3).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local SCALE = 3
local FW, FH = 80 * SCALE, 80 * SCALE
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FUR = { "B", "b", "N", "n" }        -- fourrure brune
local FUR_TH = { 0.14, 0.40, 0.76 }
local WHITE = { "T", "T", "t", "t" }      -- toque / tablier blanc casse
local WOOD = { "r", "r", "r", "r" }

-- Toutes les coordonnees/rayons du 2e essai (a l'echelle 80x80) sont
-- multiplies par SCALE. Les epaisseurs de trait fin (1 px) deviennent
-- SCALE px pour rester visibles et nettes au downscale.
local function S(v) return v * SCALE end

local function sphere(cx, cy, rx, ryTop, ryBot, ramp, th, extra)
  local o = { ramp = ramp, light = LIGHT, th = th or FUR_TH }
  if extra then for k, v in pairs(extra) do o[k] = v end end
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot, o)
end

local function fillEllipse(cv, cx, cy, rx, ry, col, skip)
  for y = math.floor(cy - ry - 1), math.ceil(cy + ry + 1) do
    for x = math.floor(cx - rx - 1), math.ceil(cx + rx + 1) do
      local ox, oy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      if ox * ox + oy * oy <= 1 then
        local cur = cv:get(x, y)
        if cur and cur ~= skip then cv:set(x, y, col) end
      end
    end
  end
end

-- Doigts : petits arcs courts autour du bout d'une patte, pour lire une
-- "main" plutot qu'un moignon rond. Rayon des traits mis a l'echelle.
local function fingers(cv, cx, cy, r, angle0, spread, count, col)
  for i = 0, count - 1 do
    local a = math.rad(angle0 + spread * (i / (count - 1) - 0.5))
    local fx, fy = cx + math.cos(a) * r * 0.92, cy + math.sin(a) * r * 0.92
    for dyi = 0, S(1) - 1 do
      for dxi = 0, S(1) - 1 do
        local x, y = math.floor(fx) + dxi, math.floor(fy) + dyi
        if cv:get(x, y) then cv:set(x, y, col) end
      end
    end
  end
end

local EYE = { ".EEE.", "WWEEE", "WEEEE", ".EEE." }

-- Stamp l'oeil agrandi SCALE x (chaque caractere devient un bloc SCALE x
-- SCALE) : garde le meme dessin que le 2e essai, en plus haute resolution.
local function stampEye(cv, x0, y0)
  for j, row in ipairs(EYE) do
    for i = 1, #row do
      local c = row:sub(i, i)
      if c ~= "." then
        local v = (c == "W") and "W" or "E"
        for dy2 = 0, SCALE - 1 do
          for dx2 = 0, SCALE - 1 do
            cv:set(x0 + (i - 1) * SCALE + dx2, y0 + (j - 1) * SCALE + dy2, v)
          end
        end
      end
    end
  end
end

local function buildFrame(dy, armSwing, rollTurn, legLift)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = S(40), S(40 + dy)

  -- ---- corps : silhouette ronde, un peu ovale, plus large que haute
  local torso = sphere(cxB, cyB, S(16), S(14), S(11.5), FUR, FUR_TH, { bottom = { 0.70, 0.85 } })
  px.drawPart(cv, torso, "O")

  -- texture de fourrure : legere granulosite deterministe sur le torse,
  -- alternant entre les deux teintes voisines de la rampe (pas un bruit
  -- fort : la resolution native permet ce grain sans le voir "tramer" au
  -- downscale x3, car chaque touche fait au moins SCALE px).
  for y = math.floor(cyB - S(14)), math.floor(cyB + S(12)) do
    for x = math.floor(cxB - S(16)), math.floor(cxB + S(16)) do
      local c = cv:get(x, y)
      if c == "N" and px.hash(x // SCALE, y // SCALE, 71) > 0.72 then cv:set(x, y, "n") end
      if c == "b" and px.hash(x // SCALE, y // SCALE, 72) > 0.78 then cv:set(x, y, "B") end
    end
  end

  -- pieds : deux boules claires (teinte museau) sous le corps, qui depassent
  -- nettement de la silhouette du corps.
  local footY = cyB + S(12.5)
  local footL = sphere(cxB - S(7.5), footY, S(4.6), S(3.4), S(4.2 - legLift), WHITE, { 0.10, 0.35, 0.65 })
  local footR = sphere(cxB + S(7.5), footY, S(4.6), S(3.4), S(4.2 + legLift), WHITE, { 0.10, 0.35, 0.65 })
  px.drawPart(cv, footL, "O")
  px.drawPart(cv, footR, "O")
  -- griffes : petits traits sombres au bout de chaque pied (3-4 par pied,
  -- plus lisibles qu'au 2e essai)
  for _, fx in ipairs({ cxB - S(9.5), cxB - S(7.5), cxB - S(5.5), cxB + S(5.5), cxB + S(7.5), cxB + S(9.5) }) do
    for t = 0, S(1.4) do
      for w2 = 0, SCALE - 1 do
        cv:set(fx + w2, footY + S(3) + t, "B")
      end
    end
  end

  -- ---- tablier : une seule grande bavette arrondie qui couvre tout le
  -- devant du buste jusqu'au ventre, liens noues visibles sur les hanches.
  fillEllipse(cv, cxB, cyB + S(2.5), S(9.2), S(11.5), "t", "O")
  fillEllipse(cv, cxB - S(10.5), cyB + S(1), S(2.0), S(2.4), "t", "O")
  fillEllipse(cv, cxB + S(10.5), cyB + S(1), S(2.0), S(2.4), "t", "O")
  -- pois de farine sur le tablier : plus nombreux et plus petits (proportion
  -- de la surface), grace a la resolution
  local specks = {
    { -4, -2 }, { 4, 3 }, { 0, 7 }, { -3, 8 }, { 5, -1 }, { -5.5, 2 }, { 2, -4 },
    { 6, 6 }, { -2, 4 }, { 3.5, 8.5 }, { -6, 6.5 }, { 1, -6 },
  }
  for _, s in ipairs(specks) do
    local x, y = math.floor(cxB + S(s[1])), math.floor(cyB + S(2.5) + S(s[2]))
    for dy2 = 0, SCALE - 2 do
      for dx2 = 0, SCALE - 2 do
        if cv:get(x + dx2, y + dy2) == "t" then cv:set(x + dx2, y + dy2, "T") end
      end
    end
  end

  -- ---- bras gauche : pose sur le cote du tablier (repos).
  local armL = px.tube(FW, FH,
    { x = cxB - S(13), y = cyB + S(1), angle = 200 + armSwing, len = S(8.5), bend = 0, curl = 0, w0 = S(6.2), w1 = S(5.4) },
    { ramp = FUR, light = LIGHT, th = FUR_TH })
  px.drawPart(cv, armL, "O")
  fingers(cv, cxB - S(18), cyB + S(3), S(4.2), 60, 80, 4, "B")

  -- ---- bras droit : leve, plie vers le haut -- tient le bas du rouleau.
  local armR = px.tube(FW, FH,
    { x = cxB + S(13), y = cyB + S(2), angle = -70 - armSwing, len = S(9), bend = 0, curl = 0, w0 = S(6.2), w1 = S(5.4) },
    { ramp = FUR, light = LIGHT, th = FUR_TH })
  px.drawPart(cv, armR, "O")

  -- ---- rouleau a patisserie : parti de la main levee, incline vers le
  -- haut-droite, depassant nettement au-dessus de l'epaule. Manche + deux
  -- poignees, doigts visibles autour.
  local rollAngle = -55 + rollTurn
  local handleLen = S(15)
  local rx0, ry0 = cxB + S(18), cyB - S(6.5)
  local roll = px.tube(FW, FH,
    { x = rx0, y = ry0, angle = rollAngle, len = handleLen, bend = 0, curl = 0, w0 = S(2.8), w1 = S(2.8) },
    { ramp = WOOD, light = LIGHT, th = { 0.30, 0.55, 0.80 } })
  px.drawPart(cv, roll, "O")
  local ra = math.rad(rollAngle)
  local rx1, ry1 = rx0 + math.cos(ra) * handleLen, ry0 + math.sin(ra) * handleLen
  fillEllipse(cv, rx0 - math.cos(ra) * S(1.4), ry0 - math.sin(ra) * S(1.4), S(1.7), S(1.7), "r", "O")
  fillEllipse(cv, rx1 + math.cos(ra) * S(1.4), ry1 + math.sin(ra) * S(1.4), S(1.7), S(1.7), "r", "O")
  fingers(cv, rx0 - math.cos(ra) * S(3), ry0 - math.sin(ra) * S(3), S(4.2), 150, 80, 4, "B")

  -- ---- tete
  local cxH, cyH = cxB, cyB - S(16.5)

  -- oreilles : depassent sous le bord de la toque, interieur clair visible
  local earL = sphere(cxH - S(10.5), cyH - S(8), S(4.3), S(4.3), S(4.3), FUR, FUR_TH)
  local earR = sphere(cxH + S(10.5), cyH - S(8), S(4.3), S(4.3), S(4.3), FUR, FUR_TH)
  px.drawPart(cv, earL, "O")
  px.drawPart(cv, earR, "O")
  fillEllipse(cv, cxH - S(10.5), cyH - S(7), S(2.0), S(2.2), "Q", "O")
  fillEllipse(cv, cxH + S(10.5), cyH - S(7), S(2.0), S(2.2), "Q", "O")

  local hd = sphere(cxH, cyH, S(12), S(11), S(12), FUR, FUR_TH)
  px.drawPart(cv, hd, "O")

  -- museau clair : ellipse nette sous les yeux, jusqu'au menton
  fillEllipse(cv, cxH, cyH + S(3.5), S(6.6), S(5.4), "t", "O")

  -- truffe/nez rose, petite, au centre du museau
  fillEllipse(cv, cxH, cyH + S(1.2), S(1.5), S(1.1), "i", "O")

  -- bouche ouverte souriante : arc sombre + un peu de langue/interieur rose
  fillEllipse(cv, cxH, cyH + S(5.2), S(3.0), S(2.0), "E", "O")
  fillEllipse(cv, cxH, cyH + S(6.0), S(2.0), S(1.1), "i", "O")

  -- joues : deux petites touches roses de part et d'autre du museau
  fillEllipse(cv, cxH - S(7.5), cyH + S(4), S(1.6), S(1.2), "i", "O")
  fillEllipse(cv, cxH + S(7.5), cyH + S(4), S(1.6), S(1.2), "i", "O")

  -- yeux ronds, ecartes (stampe agrandie SCALE x, memes proportions)
  stampEye(cv, math.floor(cxH - S(8)), math.floor(cyH - S(3)))
  stampEye(cv, math.floor(cxH + S(4)), math.floor(cyH - S(3)))

  -- ---- toque de boulangere : dome + bandeau bas + plis verticaux
  local tq = sphere(cxH, cyH - S(13.5), S(10), S(8.5), S(7), WHITE, { 0.28, 0.55, 0.80 })
  px.drawPart(cv, tq, "O")
  for x = cxH - S(9), cxH + S(9) do
    for t = 0, S(1) - 1 do
      cv:set(math.floor(x), math.floor(cyH - S(6.5)) + t, "T")
    end
  end
  -- plis : quatre traits verticaux courts dans la teinte ombre du blanc
  -- casse (plus nombreux que le 2e essai, la resolution le permet)
  for _, ox in ipairs({ -6, -2, 2, 6 }) do
    for dy2 = -S(3), S(2) do
      for w2 = 0, S(0.8) do
        local x, y = math.floor(cxH + S(ox)) + w2, math.floor(cyH - S(12) + dy2)
        if cv:get(x, y) == "t" then cv:set(x, y, "T") end
      end
    end
  end

  px.fillHoles(cv, "O", { cv })
  return cv
end

-- ------------------------------------------------------------- frames idle

local FRAMES = {
  { name = "idle1", ms = 320, dy = 0,    swing = 0,  roll = 0,  lift = 0 },
  { name = "idle2", ms = 320, dy = -1,   swing = 1.5, roll = 4, lift = 0.3 },
  { name = "idle3", ms = 320, dy = -1,   swing = 0,  roll = 0,  lift = 0 },
  { name = "idle4", ms = 320, dy = 0,    swing = -1.5, roll = -4, lift = -0.3 },
}

local layers = {}
for _, f in ipairs(FRAMES) do
  layers[#layers + 1] = { name = f.name, cv = buildFrame(f.dy, f.swing, f.roll, f.lift) }
end

px.writePxs(app.params.out .. "/npc_marmotte.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Grosse Marmotte : idle (respiration + roulage), genere par marmotte.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 240x240 (3x), affiche 80x80 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = PALETTE,
  frames = (function()
    local out = {}
    for _, l in ipairs(layers) do
      out[#out + 1] = { name = l.name, ms = 320, layers = { { name = "main", cv = l.cv } } }
    end
    return out
  end)(),
  tags = { { "idle", 1, 4, "pingpong" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_marmotte.pxs")

end)
