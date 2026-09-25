-- Chat : premier monstre de l'ile des Guilis (a chatouiller, pas a faire peur).
--
--   .\ase.ps1 lua assets-src\monstres\chat\chat.lua --out assets-src\monstres\chat
--   (ECRASE monster_chat.pxs : ne plus le relancer apres retouche manuelle)
--
-- TROISIEME essai (25/09/2026) : le 2e essai (git 420fb18) a ete REJETE --
-- pas assez de pixels/detail par rapport au PNG IA d'origine. Meme
-- diagnostic que la Marmotte/Chouette : dessin au 1:1 (48x48 natif = 48x48
-- affiche). Cette version dessine a 3x la taille d'affichage (144x144
-- natif, downscale plus-proche-voisin exact /3 vers 48x48 en jeu) : meme
-- construction/pose que le 2e essai (SCALE * chaque coordonnee/rayon), plus
-- de detail (rayures plus nombreuses et fines, texture de fourrure, reflet
-- d'oeil elargi a 2 caracteres pour survivre au downscale -- lecon de la
-- Chouette).
--
-- Fiche modele : "Chat 2" (tigre gris, pattes blanches). GAME_DESIGN.md :
-- embete la plage, poursuite simple, contact faible -- ennemi d'introduction,
-- mignon jamais effrayant.
--
-- Cadre NATIF 144x144 (3x), affiche a 48x48 unites monde (Sprites.ts :
-- S("monster_chat.png", 4, 144, 144, 48, 48)). MONSTER_KINDS.chat : rayon 11
-- sur la taille AFFICHEE : pattes = centre(48,48 affiche) + 11 -> ligne 35 en
-- unites affichees, ligne 105 en pixels natifs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local SCALE = 3
local FW, FH = 48 * SCALE, 48 * SCALE
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FUR = { "G", "g", "H", "h" }   -- robe grise
local FUR_TH = { 0.16, 0.42, 0.78 }
local WHITE = { "w", "w", "w", "w" }

local function S(v) return v * SCALE end

local function body(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot, { ramp = FUR, light = LIGHT, th = FUR_TH, bottom = { 0.7, 0.9 } })
end

local function ear(cx, cy, r)
  return px.sphere(FW, FH, cx, cy, r, r, r, { ramp = FUR, light = LIGHT, th = FUR_TH })
end

local function leg(p)
  return px.tube(FW, FH, p, { ramp = FUR, light = LIGHT, th = FUR_TH })
end

-- Reflet "WW" (2 caracteres, pas 1) : lecon de la Chouette -- un reflet trop
-- fin ne survit pas au downscale plus-proche-voisin vers l'affichage.
local EYE = { ".EE.", "WWEE", "WWEE", ".EE." }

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

-- rayure : trait EPAIS de SCALE px (pas 1) sur des pixels DEJA fourrure
-- grise (jamais sur le contour ni le blanc), pour rester nette au downscale.
local function stripe(cv, x, y)
  for dy2 = 0, SCALE - 1 do
    for dx2 = 0, SCALE - 1 do
      local c = cv:get(x + dx2, y + dy2)
      if c == "G" or c == "g" or c == "H" or c == "h" then cv:set(x + dx2, y + dy2, "M") end
    end
  end
end

local function buildFrame(dy, legPhase, tailCurl)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = S(24), S(25)

  -- pattes arriere (derriere le corps), deux petits tubes courts, alternees
  local backL = leg({ x = cxB - S(6), y = cyB + S(6), angle = 90, len = S(5 + legPhase), bend = 0, curl = 0, w0 = S(3.4), w1 = S(3.0) })
  local backR = leg({ x = cxB + S(6), y = cyB + S(6), angle = 90, len = S(5 - legPhase), bend = 0, curl = 0, w0 = S(3.4), w1 = S(3.0) })
  px.drawPart(cv, backL, "O")
  px.drawPart(cv, backR, "O")

  -- ---- queue : tube qui s'enroule sur le cote, base charnue. Anneaux
  -- sombres alternes.
  local tailP = { x = cxB + S(9), y = cyB + S(5), angle = -55, len = S(9), bend = -18, curl = tailCurl,
                  w0 = S(3.4), w1 = S(1.3), R0 = S(2.6), R1 = S(1.2) }
  local tail = px.tube(FW, FH, tailP, { ramp = FUR, light = LIGHT, th = FUR_TH })
  px.drawPart(cv, tail, "O")
  do
    local pts = px.tubePath(tailP)
    for _, q in ipairs(pts) do
      local band = math.floor(q.s / S(2.6)) % 2
      if band == 1 then
        local nx, ny = -math.sin(q.th), math.cos(q.th)
        for t = -q.r, q.r do
          local x, y = math.floor(q.x + nx * t + 0.5), math.floor(q.y + ny * t + 0.5)
          local c = cv:get(x, y)
          if c == "G" or c == "g" or c == "H" or c == "h" then cv:set(x, y, "M") end
        end
      end
    end
  end

  -- corps : ovale plus large en bas
  local torso = body(cxB, cyB + S(dy), S(9.5), S(8.5), S(9.5))
  px.drawPart(cv, torso, "O")

  -- texture de fourrure : legere granulosite deterministe (grain fin) sur le
  -- dos, exploitant la resolution native.
  for y = math.floor(cyB - S(9)), math.floor(cyB + S(9)) do
    for x = math.floor(cxB - S(9.5)), math.floor(cxB + S(9.5)) do
      local c = cv:get(x, y)
      if c == "H" and px.hash(x // SCALE, y // SCALE, 91) > 0.76 then cv:set(x, y, "h") end
      if c == "g" and px.hash(x // SCALE, y // SCALE, 92) > 0.80 then cv:set(x, y, "G") end
    end
  end

  -- poitrail/ventre blanc
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxB) / S(5.5), (y + 0.5 - (cyB + S(dy) + S(4))) / S(6.5)
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "w")
      end
    end
  end

  -- rayures sur les flancs du corps (des deux cotes du poitrail blanc) :
  -- plus nombreuses, permises par la resolution.
  for _, s in ipairs({ { -8, -3 }, { -7.5, -1 }, { -7, 1 }, { -8, 3 }, { -7, 5 }, { -6, 6.5 } }) do
    stripe(cv, cxB + S(s[1]), cyB + S(dy) + S(s[2]))
  end
  for _, s in ipairs({ { 8, -3 }, { 7.5, -1 }, { 7, 1 }, { 8, 3 }, { 7, 5 }, { 6, 6.5 } }) do
    stripe(cv, cxB + S(s[1]), cyB + S(dy) + S(s[2]))
  end

  -- pattes avant (devant le corps), blanches, avec separation des doigts
  local frontL = px.tube(FW, FH, { x = cxB - S(5), y = cyB + S(dy) + S(7), angle = 90, len = S(4.5 - legPhase * 0.5), bend = 0, curl = 0, w0 = S(3.0), w1 = S(2.6) },
                          { ramp = WHITE, light = LIGHT, th = { 0.3, 0.55, 0.8 } })
  local frontR = px.tube(FW, FH, { x = cxB + S(5), y = cyB + S(dy) + S(7), angle = 90, len = S(4.5 + legPhase * 0.5), bend = 0, curl = 0, w0 = S(3.0), w1 = S(2.6) },
                          { ramp = WHITE, light = LIGHT, th = { 0.3, 0.55, 0.8 } })
  px.drawPart(cv, frontL, "O")
  px.drawPart(cv, frontR, "O")
  local footBaseY = math.floor(cyB + S(dy) + S(7) + S(4.5 - legPhase * 0.5))
  for w2 = 0, S(1) - 1 do
    cv:set(cxB - S(6) + w2, footBaseY, "G")
    cv:set(cxB + S(6) + w2, footBaseY, "G")
  end

  -- tete
  local cxH, cyH = cxB, cyB + S(dy) - S(9)

  -- oreilles : triangulaires grises avec interieur rose bien visible
  local earL = ear(cxH - S(6.5), cyH - S(6), S(3.2))
  local earR = ear(cxH + S(6.5), cyH - S(6), S(3.2))
  px.drawPart(cv, earL, "O")
  px.drawPart(cv, earR, "O")
  for _, e in ipairs({ { cxH - S(6.5), cyH - S(6) }, { cxH + S(6.5), cyH - S(6) } }) do
    for y = math.floor(e[2] - S(1.4)), math.ceil(e[2] + S(1.4)) do
      for x = math.floor(e[1] - S(1.2)), math.ceil(e[1] + S(1.2)) do
        local ox, oy = (x + 0.5 - e[1]) / S(1.2), (y + 0.5 - e[2]) / S(1.5)
        if ox * ox + oy * oy <= 1 then
          local c = cv:get(x, y)
          if c and c ~= "O" then cv:set(x, y, "e") end
        end
      end
    end
  end

  local hd = px.sphere(FW, FH, cxH, cyH, S(7.5), S(7), S(7.5), { ramp = FUR, light = LIGHT, th = FUR_TH })
  px.drawPart(cv, hd, "O")

  -- museau clair (blanc) sous les yeux
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxH) / S(3.2), (y + 0.5 - (cyH + S(2.5))) / S(2.4)
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "w")
      end
    end
  end

  -- ---- rayures tigrees : marque en "M" nette sur le front + rayures
  -- obliques sur les joues, plus nombreuses/epaisses que le 2e essai.
  stripe(cv, cxH, cyH - S(9)); stripe(cv, cxH, cyH - S(8))
  stripe(cv, cxH - S(1), cyH - S(8)); stripe(cv, cxH + S(1), cyH - S(8))
  stripe(cv, cxH - S(2), cyH - S(7)); stripe(cv, cxH + S(2), cyH - S(7))
  stripe(cv, cxH - S(3), cyH - S(6)); stripe(cv, cxH + S(3), cyH - S(6))
  stripe(cv, cxH - S(5), cyH - S(5)); stripe(cv, cxH - S(5), cyH - S(4))
  stripe(cv, cxH + S(5), cyH - S(5)); stripe(cv, cxH + S(5), cyH - S(4))
  stripe(cv, cxH - S(6), cyH - S(1)); stripe(cv, cxH - S(6), cyH)
  stripe(cv, cxH - S(5), cyH + S(1))
  stripe(cv, cxH + S(6), cyH - S(1)); stripe(cv, cxH + S(6), cyH)
  stripe(cv, cxH + S(5), cyH + S(1))

  -- yeux ronds
  stampEye(cv, math.floor(cxH - S(5)), math.floor(cyH - S(3)))
  stampEye(cv, math.floor(cxH + S(2)), math.floor(cyH - S(3)))

  -- petit nez rose (triangle net) et bouche en U tres discrete
  for w2 = 0, S(1) - 1 do
    cv:set(cxH + w2, cyH + S(1), "e")
    cv:set(cxH - S(1) + w2, cyH + S(1), "e")
  end
  for w2 = 0, S(1) - 1 do cv:set(cxH + w2, cyH + S(2), "M") end
  for w2 = 0, S(1) - 1 do
    cv:set(cxH - S(1) + w2, cyH + S(3), "M")
    cv:set(cxH + S(1) + w2, cyH + S(3), "M")
  end

  -- moustaches : 3 fines lignes droites BLANCHES de chaque cote du museau
  for _, ddy in ipairs({ -1, 0, 1 }) do
    for t = 1, S(4) do
      for w2 = 0, math.max(1, SCALE - 2) - 1 do
        cv:set(math.floor(cxH - S(4) - t), math.floor(cyH + S(1) + S(ddy)) + w2, "w")
        cv:set(math.floor(cxH + S(4) + t), math.floor(cyH + S(1) + S(ddy)) + w2, "w")
      end
    end
  end

  px.fillHoles(cv, "O", { cv })

  return cv
end

-- ------------------------------------------------------------- frames walk (trot)

local FRAMES = {
  { name = "walk1", dy = 0, legPhase = 1.2, curl = 20 },
  { name = "walk2", dy = -1, legPhase = 0, curl = 30 },
  { name = "walk3", dy = 0, legPhase = -1.2, curl = 20 },
  { name = "walk4", dy = -1, legPhase = 0, curl = 10 },
}

local layers = {}
for _, f in ipairs(FRAMES) do
  layers[#layers + 1] = { name = f.name, cv = buildFrame(f.dy, f.legPhase, f.curl) }
end

px.writePxs(app.params.out .. "/monster_chat.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Chat : trot (walk), genere par chat.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144 (3x), affiche 48x48 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = PALETTE,
  frames = (function()
    local out = {}
    for _, l in ipairs(layers) do
      out[#out + 1] = { name = l.name, ms = 150, layers = { { name = "main", cv = l.cv } } }
    end
    return out
  end)(),
  tags = { { "walk", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_chat.pxs")

end)
