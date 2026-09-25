-- Chat : premier monstre de l'ile des Guilis (a chatouiller, pas a faire peur).
--
--   .\assets-src\monstres\chat\build.ps1 -Rig
--   (ECRASE les .pxs : ne plus le relancer une fois qu'on les retouche a la main)
--
-- Fiche modele choisie par l'utilisateur : "Chat 2" (tigre gris, pattes
-- blanches). GAME_DESIGN.md : embete la plage, poursuite simple, contact
-- faible -- ennemi d'introduction, mignon jamais effrayant.
--
-- Cadre 48x48 = 48 unites monde. MONSTER_KINDS.chat : width/height 22 donc
-- rayon ~11 (src/game/entities/Monster.ts, moitie de width). Corps centre en
-- (24, 24) -> pattes sur la ligne 35 (centre + rayon).
--
-- Anatomie : petit chat assis/debout de face, robe grise tigree (rayures plus
-- sombres sur le dos/la tete), pattes et poitrail blancs, oreilles triangulaires,
-- queue enroulee sur le cote, gros yeux ronds (esprit Poulpette).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 48, 48
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FUR = { "G", "g", "H", "h" }   -- robe grise
local DARKER = { h = "H", H = "g", g = "G", G = "G" }

local function body(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot,
    { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 }, bottom = { 0.7, 0.9 } })
end

local function ear(cx, cy, r)
  return px.sphere(FW, FH, cx, cy, r, r, r, { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
end

local function leg(p)
  return px.tube(FW, FH, p, { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
end

local EYE = { ".EE.", "WEEE", "WEEE", ".EE." }

local function buildFrame(dy, legPhase, tailCurl)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 24, 25

  -- pattes arriere (derriere le corps), deux petits tubes courts, alternees
  local backL = leg({ x = cxB - 6, y = cyB + 6, angle = 90, len = 5 + legPhase, bend = 0, curl = 0, w0 = 3.4, w1 = 3.0 })
  local backR = leg({ x = cxB + 6, y = cyB + 6, angle = 90, len = 5 - legPhase, bend = 0, curl = 0, w0 = 3.4, w1 = 3.0 })
  px.drawPart(cv, backL, "O")
  px.drawPart(cv, backR, "O")

  -- queue : tube qui s'enroule legerement sur le cote, base bien charnue
  -- pour ne pas se perdre a cote du corps
  local tail = px.tube(FW, FH, { x = cxB + 9, y = cyB + 5, angle = -55, len = 8, bend = -18, curl = tailCurl,
                                   w0 = 3.4, w1 = 1.4, R0 = 2.6, R1 = 1.2 },
                        { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
  px.drawPart(cv, tail, "O")

  -- corps : ovale plus large en bas
  local torso = body(cxB, cyB + dy, 9.5, 8.5, 9.5)
  px.drawPart(cv, torso, "O")

  -- poitrail/ventre blanc
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxB) / 5.5, (y + 0.5 - (cyB + dy + 4)) / 6.5
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "w")
      end
    end
  end

  -- pattes avant (devant le corps), blanches
  local frontL = px.tube(FW, FH, { x = cxB - 5, y = cyB + dy + 7, angle = 90, len = 4.5 - legPhase * 0.5, bend = 0, curl = 0, w0 = 3.0, w1 = 2.6 },
                          { ramp = { "w", "w", "w", "w" }, light = LIGHT, th = { 0.3, 0.55, 0.8 } })
  local frontR = px.tube(FW, FH, { x = cxB + 5, y = cyB + dy + 7, angle = 90, len = 4.5 + legPhase * 0.5, bend = 0, curl = 0, w0 = 3.0, w1 = 2.6 },
                          { ramp = { "w", "w", "w", "w" }, light = LIGHT, th = { 0.3, 0.55, 0.8 } })
  px.drawPart(cv, frontL, "O")
  px.drawPart(cv, frontR, "O")

  -- tete
  local cxH, cyH = cxB, cyB + dy - 9
  local earL = ear(cxH - 6.5, cyH - 6, 3.2)
  local earR = ear(cxH + 6.5, cyH - 6, 3.2)
  px.drawPart(cv, earL, "O")
  px.drawPart(cv, earR, "O")
  local hd = head_sphere(cxH, cyH)
  px.drawPart(cv, hd, "O")

  -- museau clair (blanc) sous les yeux
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxH) / 3.2, (y + 0.5 - (cyH + 2.5)) / 2.4
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "w")
      end
    end
  end

  -- rayures tigrees : uniquement sur les pixels DEJA fourrure grise (jamais
  -- sur le contour ni le blanc du poitrail), sinon un trait tombe sur le
  -- ventre blanc et se lit comme une tache/un bouton.
  local function stripe(x, y)
    local c = cv:get(x, y)
    if c == "G" or c == "g" or c == "H" or c == "h" then cv:set(x, y, "M") end
  end
  -- front/dessus de la tete
  stripe(cxH - 1, cyH - 8); stripe(cxH, cyH - 8)
  stripe(cxH - 3, cyH - 7); stripe(cxH + 3, cyH - 7)
  stripe(cxH - 4, cyH - 5); stripe(cxH + 4, cyH - 5)
  -- dos du corps (cote gauche/droit du poitrail blanc, pas dessus)
  stripe(cxB - 7, cyB + dy - 1); stripe(cxB - 6, cyB + dy + 2)
  stripe(cxB + 7, cyB + dy - 1); stripe(cxB + 6, cyB + dy + 2)

  -- yeux ronds
  cv:stamp(cxH - 5, cyH - 3, EYE, { E = "E", W = "W" })
  cv:stamp(cxH + 2, cyH - 3, EYE, { E = "E", W = "W" })

  -- petit nez et bouche en U (pas de dents, ferme)
  cv:set(cxH, cyH + 1, "P")
  cv:set(cxH - 1, cyH + 2, "O")
  cv:set(cxH + 1, cyH + 2, "O")

  px.fillHoles(cv, "O", { cv })

  return cv
end

function head_sphere(cxH, cyH)
  return px.sphere(FW, FH, cxH, cyH, 7.5, 7, 7.5, { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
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
  w = FW, h = FH, scale = 10,
  comment = { "Chat : trot (walk), genere par chat.lua -- ne pas relancer apres retouche manuelle." },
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
