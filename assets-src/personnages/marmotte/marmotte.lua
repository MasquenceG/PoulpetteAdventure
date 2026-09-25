-- Grosse Marmotte : boulangere ronde de l'ile des Guilis.
--
--   .\assets-src\personnages\marmotte\build.ps1 -Rig
--   (ECRASE les .pxs : ne plus le relancer une fois qu'on les retouche a la main)
--
-- Fiche modele choisie par l'utilisateur : "Grosse Marmotte 1" (boulangere
-- ronde, toque, tablier, rouleau a patisserie). GAME_DESIGN.md : c'est une
-- Guili (le peuple de l'ile), boulangere, voix enjouee -- pas d'autre
-- identite a inventer.
--
-- Cadre 80x80 = 80 unites monde (1 pixel = 1 unite). Npc.radius = 12
-- (src/game/entities/Npc.ts) : le bas du personnage tombe sur centre + 12.
-- Corps centre en (40, 40) -> pieds sur la ligne 52.
--
-- Anatomie : silhouette ronde (grosse marmotte/loutre debout), museau clair,
-- petites oreilles rondes, bras courts. Toque de boulangere (dome blanc
-- casse), tablier bordeaux nou avec une bavette, rouleau a patisserie tenu
-- dans une main. Une seule animation demandee (idle/respiration, 4 frames).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 80, 80
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FUR = { "B", "b", "N", "n" }        -- fourrure brune
local WHITE = { "T", "T", "t", "t" }      -- toque / tablier blanc casse (2 teintes seulement -> table repetee)
local DARKER_FUR = { n = "N", N = "b", b = "B", B = "B" }

local function body(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot,
    { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 }, bottom = { 0.72, 0.9 } })
end

local function head(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot,
    { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
end

-- oreille : petite demi-sphere brune
local function ear(cx, cy, r)
  return px.sphere(FW, FH, cx, cy, r, r, r, { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
end

-- toque : dome blanc casse pose sur la tete
local function toque(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot,
    { ramp = WHITE, light = LIGHT, th = { 0.30, 0.55, 0.80 } })
end

-- bras : petit tube trapu, pas de spirale (curl = 0)
local function arm(p)
  return px.tube(FW, FH, p, { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 }, darker = p.dark and DARKER_FUR or nil })
end

-- Yeux ronds (meme esprit que Poulpette) : disque noir plein, un gros
-- reflet blanc en haut a gauche + un petit point distinct (~30% de blanc).
local EYE = { ".EEE.", "WWEEE", "WEEEE", ".EEE." }
local MUZZLE = { ".ttt.", "ttttt", "ttttt", "ttttt", ".ttt." }

local function buildFrame(dy, armSpread, legLift)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 40, 39

  -- corps rond, legerement ovale (plus large que haut). Bas du corps a
  -- cyB + 10 : les pattes, dessinees APRES, depassent dessous.
  local torso = body(cxB, cyB + dy, 15.5, 13.5, 11)
  px.drawPart(cv, torso, "O")

  -- bras : deux petits moignons ronds de part et d'autre du corps
  local armL = arm({ x = cxB - 14, y = cyB + dy + 2, angle = 200 + armSpread, len = 3.5, bend = 0, curl = 0,
                      w0 = 6.5, w1 = 6.0, R0 = 0, R1 = 0 })
  px.drawPart(cv, armL, "O")

  -- tablier bordeaux : plage ovale sur le bas du ventre
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxB) / 11, (y + 0.5 - (cyB + dy + 5)) / 10
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "R")
      end
    end
  end
  -- bavette du tablier (bande plus haute, etroite)
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxB) / 4, (y + 0.5 - (cyB + dy - 3)) / 5
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "R")
      end
    end
  end
  -- rouleau a patisserie tenu devant elle, en diagonale, PAR-DESSUS le
  -- tablier (dessine apres, donc visible) : manche clair, silhouette nette.
  local roll = px.tube(FW, FH, { x = cxB - 10, y = cyB + dy + 10, angle = -35, len = 15, bend = 0, curl = 0,
                                   w0 = 3.4, w1 = 3.4, R0 = 0, R1 = 0 },
                        { ramp = { "r", "r", "r", "r" }, light = LIGHT, th = { 0.30, 0.55, 0.80 } })
  px.drawPart(cv, roll, "O")

  -- bras droit PAR-DESSUS le rouleau, pour qu'elle ait l'air de le tenir
  local armR = arm({ x = cxB + 14, y = cyB + dy + 2, angle = -20 - armSpread, len = 3.5, bend = 0, curl = 0,
                      w0 = 6.5, w1 = 6.0, R0 = 0, R1 = 0 })
  px.drawPart(cv, armR, "O")

  -- pattes : deux petits pieds ronds sous le corps, dessinees EN DERNIER
  -- (par-dessus tablier/rouleau) pour rester visibles ; posent la
  -- silhouette au sol (Npc.radius = 12, centre 40 -> ligne 52)
  local footL = px.sphere(FW, FH, cxB - 7, 47.5 + dy, 4.6, 3.5, 4.5 - legLift,
    { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
  local footR = px.sphere(FW, FH, cxB + 7, 47.5 + dy, 4.6, 3.5, 4.5 + legLift,
    { ramp = FUR, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
  px.drawPart(cv, footL, "O")
  px.drawPart(cv, footR, "O")

  -- tete
  local cxH, cyH = cxB, cyB + dy - 15
  local earL = ear(cxH - 10, cyH - 9.5, 4.2)
  local earR = ear(cxH + 10, cyH - 9.5, 4.2)
  px.drawPart(cv, earL, "O")
  px.drawPart(cv, earR, "O")
  local hd = head(cxH, cyH, 11.5, 10.5, 11.5)
  px.drawPart(cv, hd, "O")

  -- museau clair (blanc casse) sous les yeux : petite ellipse nette
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxH) / 4.2, (y + 0.5 - (cyH + 3)) / 3.2
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "t")
      end
    end
  end

  -- yeux ronds
  cv:stamp(cxH - 7, cyH - 4, EYE, { E = "E", W = "W" })
  cv:stamp(cxH + 3, cyH - 4, EYE, { E = "E", W = "W" })

  -- toque de boulangere : dome au-dessus de la tete
  local tq = toque(cxH, cyH - 12, 9.5, 7, 6)
  px.drawPart(cv, tq, "O")
  -- bande basse de la toque (bandeau), 1 px net
  for x = cxH - 9, cxH + 9 do
    if cv:get(x, cyH - 6) and cv:get(x, cyH - 6) ~= "O" then cv:set(x, cyH - 6, "T") end
  end

  px.fillHoles(cv, "O", { cv })

  return cv
end

-- ------------------------------------------------------------- frames idle

-- respiration : leger mouvement vertical + bras qui s'ecartent un peu
local FRAMES = {
  { name = "idle1", ms = 300, dy = 0, spread = 0, lift = 0 },
  { name = "idle2", ms = 300, dy = -1, spread = 2, lift = 0.3 },
  { name = "idle3", ms = 300, dy = -1, spread = 0, lift = 0 },
  { name = "idle4", ms = 300, dy = 0, spread = -1, lift = -0.3 },
}

local layers = {}
for _, f in ipairs(FRAMES) do
  layers[#layers + 1] = { name = f.name, cv = buildFrame(f.dy, f.spread, f.lift) }
end

px.writePxs(app.params.out .. "/npc_marmotte.pxs", {
  w = FW, h = FH, scale = 6,
  comment = { "Grosse Marmotte : idle (respiration), genere par marmotte.lua -- ne pas relancer apres retouche manuelle." },
  palette = PALETTE,
  frames = (function()
    local out = {}
    for _, l in ipairs(layers) do
      out[#out + 1] = { name = l.name, ms = 300, layers = { { name = "main", cv = l.cv } } }
    end
    return out
  end)(),
  tags = { { "idle", 1, 4, "pingpong" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_marmotte.pxs")

end)
