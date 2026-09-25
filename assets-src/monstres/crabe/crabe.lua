-- Crabe : monstre chargeur des iles Guilis et Dodo.
--
--   .\ase.ps1 lua assets-src\monstres\crabe\crabe.lua --out assets-src\monstres\crabe
--   (ECRASE monster_crabe.pxs : ne plus le relancer apres retouche manuelle)
--
-- TROISIEME essai (25/09/2026) : le 2e essai (git c844431) a ete REJETE --
-- pas assez de pixels/detail par rapport au PNG IA d'origine. Meme
-- diagnostic que les 3 autres : dessin au 1:1 (48x48 natif = 48x48 affiche).
-- Cette version dessine a 3x la taille d'affichage (144x144 natif, downscale
-- plus-proche-voisin exact /3 vers 48x48 en jeu) : meme construction/pose
-- que le 2e essai (SCALE * chaque coordonnee/rayon), plus de detail (reflet
-- d'oeil elargi a 2 caracteres, texture de carapace, doigts de pince plus
-- longs et distincts) permis par la resolution.
--
-- Fiche modele : "Crabe 3" (rond, orange, pinces levees). GAME_DESIGN.md :
-- "un petit crabe orange", chargeur telegraphie (pinces qui se dressent
-- avant la charge) -- pas d'autre identite a inventer.
--
-- Cadre NATIF 144x144 (3x), affiche a 48x48 unites monde (Sprites.ts :
-- S("monster_crabe.png", 4, 144, 144, 48, 48)). MONSTER_KINDS.crabe : rayon
-- 10 sur la taille AFFICHEE : pattes = centre(48,48 affiche) + 10 -> ligne 34
-- en unites affichees, ligne 102 en pixels natifs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local SCALE = 3
local FW, FH = 48 * SCALE, 48 * SCALE
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local SHELL = { "A", "a", "X", "x" }   -- carapace orange
local SHELL_TH = { 0.16, 0.42, 0.78 }
local INSIDE = { "Z", "Z", "Z", "Z" }  -- interieur clair des pinces

local function S(v) return v * SCALE end

local function shell(cx, cy, rx, ryTop, ryBot, extra)
  local o = { ramp = SHELL, light = LIGHT, th = SHELL_TH }
  if extra then for k, v in pairs(extra) do o[k] = v end end
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot, o)
end

local function leg(p)
  return px.tube(FW, FH, p, { ramp = SHELL, light = LIGHT, th = SHELL_TH })
end

local function fillEllipse(cv, cx, cy, rx, ry, col, skip)
  local unconditional = skip == nil
  for y = math.floor(cy - ry - 1), math.ceil(cy + ry + 1) do
    for x = math.floor(cx - rx - 1), math.ceil(cx + rx + 1) do
      local ox, oy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      if ox * ox + oy * oy <= 1 then
        if unconditional then
          cv:set(x, y, col)
        else
          local cur = cv:get(x, y)
          if cur and cur ~= skip then cv:set(x, y, col) end
        end
      end
    end
  end
end

-- Pince OUVERTE en V : un bras (tube), puis DEUX doigts au bout (tubes plus
-- fins qui divergent), avec un trait d'articulation sombre a leur base et un
-- interieur clair sur leur face en regard.
local function drawClaw(cv, baseX, baseY, armAngle, armLen, spreadOut, mirror)
  local arm = leg({ x = baseX, y = baseY, angle = armAngle, len = armLen, bend = mirror * 6, curl = 0, w0 = S(3.2), w1 = S(2.6) })
  px.drawPart(cv, arm, "O")
  local ra = math.rad(armAngle)
  local tipX, tipY = baseX + math.cos(ra) * armLen, baseY + math.sin(ra) * armLen

  local midAngle = armAngle - mirror * 6
  local ma = math.rad(midAngle)
  local palmX, palmY = tipX + math.cos(ma) * S(2.2), tipY + math.sin(ma) * S(2.2)
  fillEllipse(cv, palmX, palmY, S(2.6), S(2.2), "Z", nil)

  local outerAngle = armAngle - mirror * (28 + spreadOut)
  local outer = leg({ x = tipX, y = tipY, angle = outerAngle, len = S(5.5), bend = mirror * 26, curl = 0, w0 = S(2.1), w1 = S(1.0) })
  px.drawPart(cv, outer, "O")

  local innerAngle = armAngle + mirror * (46 + spreadOut)
  local inner = leg({ x = tipX, y = tipY, angle = innerAngle, len = S(3.2), bend = -mirror * 6, curl = 0, w0 = S(1.9), w1 = S(0.9) })
  px.drawPart(cv, inner, "O")

  fillEllipse(cv, tipX, tipY, S(1.0), S(1.0), "A", "O")
end

-- Reflet "WW" (2 caracteres, pas 1) : lecon de la Chouette/du Chat -- survit
-- au downscale plus-proche-voisin vers l'affichage.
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

local function buildFrame(dy, clawLift, legPhase)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = S(24), S(27)

  -- ---- pattes : plusieurs pattes COURTES mais ARTICULEES (deux segments
  -- visibles chacune) de chaque cote, sous la carapace.
  for i = -1, 1 do
    local baseAngL = 165 + i * 10 + legPhase
    local baseAngR = 15 - i * 10 - legPhase
    local legBaseL = { x = cxB - S(9), y = cyB + S(dy) + S(3) + S(i * 3) }
    local legBaseR = { x = cxB + S(9), y = cyB + S(dy) + S(3) + S(i * 3) }
    local seg1L = leg({ x = legBaseL.x, y = legBaseL.y, angle = baseAngL, len = S(3.2), bend = 0, curl = 0, w0 = S(2.0), w1 = S(1.5) })
    px.drawPart(cv, seg1L, "O")
    local a1 = math.rad(baseAngL)
    local jx, jy = legBaseL.x + math.cos(a1) * S(3.2), legBaseL.y + math.sin(a1) * S(3.2)
    local seg2L = leg({ x = jx, y = jy, angle = baseAngL + 25, len = S(2.6), bend = 0, curl = 0, w0 = S(1.5), w1 = S(0.7) })
    px.drawPart(cv, seg2L, "O")

    local seg1R = leg({ x = legBaseR.x, y = legBaseR.y, angle = baseAngR, len = S(3.2), bend = 0, curl = 0, w0 = S(2.0), w1 = S(1.5) })
    px.drawPart(cv, seg1R, "O")
    local a2 = math.rad(baseAngR)
    local jx2, jy2 = legBaseR.x + math.cos(a2) * S(3.2), legBaseR.y + math.sin(a2) * S(3.2)
    local seg2R = leg({ x = jx2, y = jy2, angle = baseAngR - 25, len = S(2.6), bend = 0, curl = 0, w0 = S(1.5), w1 = S(0.7) })
    px.drawPart(cv, seg2R, "O")
  end

  -- ---- carapace ronde, avec une joue rosee de chaque cote (blush)
  local torso = shell(cxB, cyB + S(dy), S(11.5), S(9.5), S(10.5), { bottom = { 0.68, 0.95 } })
  px.drawPart(cv, torso, "O")

  -- texture de carapace : legere granulosite deterministe, exploitant la
  -- resolution native (grain fin, jamais un tramage a gros pixels).
  for y = math.floor(cyB + S(dy) - S(10.5)), math.floor(cyB + S(dy) + S(10.5)) do
    for x = math.floor(cxB - S(11.5)), math.floor(cxB + S(11.5)) do
      local c = cv:get(x, y)
      if c == "X" and px.hash(x // SCALE, y // SCALE, 101) > 0.78 then cv:set(x, y, "x") end
      if c == "a" and px.hash(x // SCALE, y // SCALE, 102) > 0.80 then cv:set(x, y, "A") end
    end
  end

  fillEllipse(cv, cxB - S(8.5), cyB + S(dy) - S(2), S(2.0), S(1.5), "j", "O")
  fillEllipse(cv, cxB + S(8.5), cyB + S(dy) - S(2), S(2.0), S(1.5), "j", "O")

  -- ---- pinces OUVERTES levees en V de chaque cote
  local angL = 250 - clawLift
  local angR = -70 + clawLift
  drawClaw(cv, cxB - S(8), cyB + S(dy) - S(4), angL, S(7), clawLift * 0.3, -1)
  drawClaw(cv, cxB + S(8), cyB + S(dy) - S(4), angR, S(7), clawLift * 0.3, 1)

  -- ---- yeux : directement sur le bord superieur de la carapace
  local eyeY = cyB + S(dy) - S(7.5)
  local eyeball = { { cxB - S(5.5), eyeY, S(3.4) }, { cxB + S(5.5), eyeY, S(3.4) } }
  for _, e in ipairs(eyeball) do
    fillEllipse(cv, e[1], e[2], e[3], e[3], "Z", nil)
  end
  stampEye(cv, math.floor(cxB - S(5.5) - S(2)), math.floor(eyeY - S(2)))
  stampEye(cv, math.floor(cxB + S(5.5) - S(2)), math.floor(eyeY - S(2)))
  -- contour des yeux (4-voisinage simple, pose apres)
  for _, e in ipairs(eyeball) do
    for y = math.floor(e[2] - e[3] - 1), math.ceil(e[2] + e[3] + 1) do
      for x = math.floor(e[1] - e[3] - 1), math.ceil(e[1] + e[3] + 1) do
        local c = cv:get(x, y)
        if c == "Z" or c == "E" or c == "W" then
          for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
            local nx, ny = x + d[1], y + d[2]
            if not cv:get(nx, ny) then cv:set(nx, ny, "O") end
          end
        end
      end
    end
  end

  -- petit sourire (trait sombre, pas de dents)
  for w2 = 0, S(1) - 1 do
    cv:set(math.floor(cxB - S(1)) + w2, math.floor(cyB + S(dy) + S(1)), "a")
    cv:set(math.floor(cxB) + w2, math.floor(cyB + S(dy) + S(1)), "a")
  end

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
  w = FW, h = FH, scale = 2,
  comment = {
    "Crabe : trot (walk), genere par crabe.lua -- ne pas relancer apres retouche manuelle.",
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

print("[ok] ecrit " .. app.params.host_out .. "\\monster_crabe.pxs")

end)
