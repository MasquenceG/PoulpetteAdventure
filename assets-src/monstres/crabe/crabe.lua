-- Crabe : monstre chargeur des iles Guilis et Dodo.
--
--   .\assets-src\monstres\crabe\build.ps1 -Rig
--   (ECRASE les .pxs : ne plus le relancer une fois qu'on les retouche a la main)
--
-- Fiche modele choisie par l'utilisateur : "Crabe 3" (rond, orange, pinces
-- levees). GAME_DESIGN.md : "un petit crabe orange", chargeur telegraphie
-- (pinces qui se dressent avant la charge) -- pas d'autre identite a inventer.
--
-- Cadre 48x48 = 48 unites monde. MONSTER_KINDS.crabe : width/height 20 donc
-- rayon 10 (src/game/entities/Monster.ts, moitie de width). Corps centre en
-- (24, 26) -> pattes sur la ligne 34 (centre bas du corps).
--
-- Anatomie : carapace ronde orange, deux pinces levees de chaque cote (pas
-- baissees : la fiche modele et le telegraphe visuel du jeu les montrent
-- dressees), petites pattes courtes sous la carapace, gros yeux ronds sur
-- pedoncules courts (esprit Poulpette, mignon jamais agressif malgre les
-- pinces).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 48, 48
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local SHELL = { "A", "a", "X", "x" }   -- carapace orange
local INSIDE = { "Z", "Z", "Z", "Z" }  -- interieur clair des pinces

local function shell(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot,
    { ramp = SHELL, light = LIGHT, th = { 0.16, 0.42, 0.78 }, bottom = { 0.68, 0.95 } })
end

local function leg(p)
  return px.tube(FW, FH, p, { ramp = SHELL, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
end

-- pince : bras (tube) + pince fermee (petite sphere ovale avec un cote clair)
local function claw(p)
  return px.tube(FW, FH, p, { ramp = SHELL, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
end

local EYE = { ".EE.", "WEEE", "WEEE", ".EE." }

local function buildFrame(dy, clawLift, legPhase)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 24, 27

  -- pattes : 3 petites pointes courtes de chaque cote, sous la carapace
  for i = -1, 1 do
    local legL = leg({ x = cxB - 9, y = cyB + dy + 2 + i * 3, angle = 165 + i * 8 + legPhase, len = 4.5, bend = 0, curl = 0, w0 = 1.8, w1 = 0.8 })
    local legR = leg({ x = cxB + 9, y = cyB + dy + 2 + i * 3, angle = 15 - i * 8 - legPhase, len = 4.5, bend = 0, curl = 0, w0 = 1.8, w1 = 0.8 })
    px.drawPart(cv, legL, "O")
    px.drawPart(cv, legR, "O")
  end

  -- carapace ronde
  local torso = shell(cxB, cyB + dy, 11.5, 9.5, 10.5)
  px.drawPart(cv, torso, "O")

  -- pinces LEVEES de chaque cote, au-dessus de la carapace (fiche modele :
  -- V dresse, pas des bras tendus a l'horizontale) : angle proche de la
  -- verticale, vers le haut et legerement vers l'exterieur.
  local angL = 250 - clawLift
  local angR = -70 + clawLift
  local armL = claw({ x = cxB - 8, y = cyB + dy - 4, angle = angL, len = 7, bend = -10, curl = 0, w0 = 3.0, w1 = 2.4 })
  local armR = claw({ x = cxB + 8, y = cyB + dy - 4, angle = angR, len = 7, bend = 10, curl = 0, w0 = 3.0, w1 = 2.4 })
  px.drawPart(cv, armL, "O")
  px.drawPart(cv, armR, "O")

  -- pince fermee (petite sphere) au bout de chaque bras
  local tipLx = cxB - 8 + math.cos(math.rad(angL)) * 7
  local tipLy = cyB + dy - 4 + math.sin(math.rad(angL)) * 7
  local tipRx = cxB + 8 + math.cos(math.rad(angR)) * 7
  local tipRy = cyB + dy - 4 + math.sin(math.rad(angR)) * 7
  local clawL = shell(tipLx, tipLy, 3.6, 3.0, 3.2)
  local clawR = shell(tipRx, tipRy, 3.6, 3.0, 3.2)
  px.drawPart(cv, clawL, "O")
  px.drawPart(cv, clawR, "O")
  -- face interieure claire de chaque pince (le cote qui regarde le corps)
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local dxL, dyL = (x + 0.5 - tipLx) / 2.2, (y + 0.5 - tipLy) / 1.8
      if dxL * dxL + dyL * dyL <= 1 and x > cxB - 11 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "Z")
      end
      local dxR, dyR = (x + 0.5 - tipRx) / 2.2, (y + 0.5 - tipRy) / 1.8
      if dxR * dxR + dyR * dyR <= 1 and x < cxB + 11 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "Z")
      end
    end
  end

  -- yeux sur pedoncules courts, au-dessus de la carapace
  local eyeY = cyB + dy - 8
  cv:rect(cxB - 5, eyeY + 2, cxB - 4, cyB + dy - 6, "X") -- pedoncule gauche
  cv:rect(cxB + 3, eyeY + 2, cxB + 4, cyB + dy - 6, "X") -- pedoncule droit
  local eyeball = { {cxB - 6, eyeY, 2.6}, {cxB + 5, eyeY, 2.6} }
  for _, e in ipairs(eyeball) do
    local sp = shell(e[1], e[2], e[3], e[3], e[3])
    -- yeux blancs (pas de la carapace) : sphere claire puis pupille
  end
  -- yeux : disque blanc casse avec pupille noire (mignon, pas globuleux-effrayant)
  for _, e in ipairs(eyeball) do
    for y = 0, FH - 1 do
      for x = 0, FW - 1 do
        local ox, oy = (x + 0.5 - e[1]) / e[3], (y + 0.5 - e[2]) / e[3]
        if ox * ox + oy * oy <= 1 then cv:set(x, y, "Z") end
      end
    end
  end
  cv:stamp(cxB - 8, eyeY - 2, EYE, { E = "E", W = "W" })
  cv:stamp(cxB + 3, eyeY - 2, EYE, { E = "E", W = "W" })
  -- contour des yeux (poser apres, 4-voisinage simple)
  for _, e in ipairs(eyeball) do
    for y = math.floor(e[2] - e[3] - 1), math.ceil(e[2] + e[3] + 1) do
      for x = math.floor(e[1] - e[3] - 1), math.ceil(e[1] + e[3] + 1) do
        if cv:get(x, y) == "Z" or cv:get(x, y) == "E" or cv:get(x, y) == "W" then
          for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            local nx, ny = x + d[1], y + d[2]
            if not cv:get(nx, ny) then cv:set(nx, ny, "O") end
          end
        end
      end
    end
  end

  -- petite bouche (trait sombre, pas de dents)
  cv:set(cxB - 1, cyB + dy + 1, "a")
  cv:set(cxB, cyB + dy + 1, "a")

  px.fillHoles(cv, "O", { cv })

  return cv
end

-- ------------------------------------------------------------- frames walk (trot lateral)

local FRAMES = {
  { name = "walk1", dy = 0, lift = 2, phase = 3 },
  { name = "walk2", dy = -1, lift = 0, phase = 0 },
  { name = "walk3", dy = 0, lift = 2, phase = -3 },
  { name = "walk4", dy = -1, lift = 4, phase = 0 },
}

local layers = {}
for _, f in ipairs(FRAMES) do
  layers[#layers + 1] = { name = f.name, cv = buildFrame(f.dy, f.lift, f.phase) }
end

px.writePxs(app.params.out .. "/monster_crabe.pxs", {
  w = FW, h = FH, scale = 10,
  comment = { "Crabe : trot (walk), genere par crabe.lua -- ne pas relancer apres retouche manuelle." },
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

print("[ok] ecrit " .. app.params.host_out .. "\\monster_crabe.pxs")

end)
