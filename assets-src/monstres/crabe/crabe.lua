-- Crabe : monstre chargeur des iles Guilis et Dodo.
--
--   .\ase.ps1 lua assets-src\monstres\crabe\crabe.lua --out assets-src\monstres\crabe
--   (ECRASE monster_crabe.pxs : ne plus le relancer apres retouche manuelle)
--
-- REECRITURE COMPLETE (25/09/2026) : le premier essai (voir git d03c7c1) a
-- ete REJETE par l'utilisateur -- pinces fermees en simples mitaines rondes
-- sans doigts ni articulation, pattes reduites a des moignons fins, pas de
-- joues roses, yeux places bizarrement (a l'endroit ou les pinces auraient
-- du s'attacher, comme des "pinces-yeux"). Etudiee en detail avant cette
-- reecriture (public/assets/monster_crabe.png a l'origine, avant Aseprite) :
-- pinces OUVERTES en V dresse, chacune avec deux doigts distincts (un court
-- interieur, un long exterieur courbe) separes par un trait d'articulation
-- sombre et un interieur clair, yeux directement sur le bord superieur de
-- la carapace (pas de pedoncules visibles), joues roses, plusieurs pattes
-- courtes mais nettement articulees sous la carapace.
--
-- Fiche modele : "Crabe 3" (rond, orange, pinces levees). GAME_DESIGN.md :
-- "un petit crabe orange", chargeur telegraphie (pinces qui se dressent
-- avant la charge) -- pas d'autre identite a inventer.
--
-- Cadre 48x48 = 48 unites monde. MONSTER_KINDS.crabe : width/height 20 donc
-- rayon 10 (src/game/entities/Monster.ts, moitie de width). Corps centre en
-- (24, 26) -> pattes sur la ligne 34 (centre bas du corps).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 48, 48
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local SHELL = { "A", "a", "X", "x" }   -- carapace orange
local SHELL_TH = { 0.16, 0.42, 0.78 }
local INSIDE = { "Z", "Z", "Z", "Z" }  -- interieur clair des pinces

local function shell(cx, cy, rx, ryTop, ryBot, extra)
  local o = { ramp = SHELL, light = LIGHT, th = SHELL_TH }
  if extra then for k, v in pairs(extra) do o[k] = v end end
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot, o)
end

local function leg(p)
  return px.tube(FW, FH, p, { ramp = SHELL, light = LIGHT, th = SHELL_TH })
end

-- Peint une ellipse pleine. Si `skip` est fourni (non nil), ne peint que sur
-- les pixels DEJA occupes (et differents de skip) -- pour teinter une forme
-- existante (joue sur la carapace). Si `skip` est omis, peint sans condition
-- (forme posee dans le vide, ex. les yeux qui debordent legerement au-dessus
-- de la silhouette de la carapace).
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
-- interieur clair sur leur face en regard -- c'est ce qui manquait
-- completement au 1er essai (une seule sphere fermee = "mitaine").
local function drawClaw(cv, baseX, baseY, armAngle, armLen, spreadOut, mirror)
  -- bras principal
  local arm = leg({ x = baseX, y = baseY, angle = armAngle, len = armLen, bend = mirror * 6, curl = 0, w0 = 3.2, w1 = 2.6 })
  px.drawPart(cv, arm, "O")
  local ra = math.rad(armAngle)
  local tipX, tipY = baseX + math.cos(ra) * armLen, baseY + math.sin(ra) * armLen

  -- interieur clair de la pince, dessine D'ABORD (les doigts viennent
  -- se poser par-dessus ses bords) : une plage ovale entre ou vont les
  -- deux doigts, qui lit "pince ouverte" plutot que "boule pleine".
  local midAngle = armAngle - mirror * 6
  local ma = math.rad(midAngle)
  local palmX, palmY = tipX + math.cos(ma) * 2.2, tipY + math.sin(ma) * 2.2
  fillEllipse(cv, palmX, palmY, 2.6, 2.2, "Z", nil)

  -- doigt exterieur : le plus long et le plus courbe, part du bout du bras
  -- et encercle le dessus de la paume claire
  local outerAngle = armAngle - mirror * (28 + spreadOut)
  local outer = leg({ x = tipX, y = tipY, angle = outerAngle, len = 5.5, bend = mirror * 26, curl = 0, w0 = 2.1, w1 = 1.0 })
  px.drawPart(cv, outer, "O")

  -- doigt interieur : plus court et moins courbe, ferme la pince par en
  -- dessous -- angle nettement different du doigt exterieur pour ne pas se
  -- croiser avec lui.
  local innerAngle = armAngle + mirror * (46 + spreadOut)
  local inner = leg({ x = tipX, y = tipY, angle = innerAngle, len = 3.2, bend = -mirror * 6, curl = 0, w0 = 1.9, w1 = 0.9 })
  px.drawPart(cv, inner, "O")

  -- articulation : petit point sombre a la base des doigts (separe bras et
  -- doigts, comme une jointure visible)
  fillEllipse(cv, tipX, tipY, 1.0, 1.0, "A", "O")
end

local EYE = { ".EE.", "WEEE", "WEEE", ".EE." }

local function buildFrame(dy, clawLift, legPhase)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 24, 27

  -- ---- pattes : plusieurs pattes COURTES mais ARTICULEES (deux segments
  -- visibles chacune, pas un seul moignon fin) de chaque cote, sous la
  -- carapace.
  for i = -1, 1 do
    local baseAngL = 165 + i * 10 + legPhase
    local baseAngR = 15 - i * 10 - legPhase
    local legBaseL = { x = cxB - 9, y = cyB + dy + 3 + i * 3 }
    local legBaseR = { x = cxB + 9, y = cyB + dy + 3 + i * 3 }
    local seg1L = leg({ x = legBaseL.x, y = legBaseL.y, angle = baseAngL, len = 3.2, bend = 0, curl = 0, w0 = 2.0, w1 = 1.5 })
    px.drawPart(cv, seg1L, "O")
    local a1 = math.rad(baseAngL)
    local jx, jy = legBaseL.x + math.cos(a1) * 3.2, legBaseL.y + math.sin(a1) * 3.2
    local seg2L = leg({ x = jx, y = jy, angle = baseAngL + 25, len = 2.6, bend = 0, curl = 0, w0 = 1.5, w1 = 0.7 })
    px.drawPart(cv, seg2L, "O")

    local seg1R = leg({ x = legBaseR.x, y = legBaseR.y, angle = baseAngR, len = 3.2, bend = 0, curl = 0, w0 = 2.0, w1 = 1.5 })
    px.drawPart(cv, seg1R, "O")
    local a2 = math.rad(baseAngR)
    local jx2, jy2 = legBaseR.x + math.cos(a2) * 3.2, legBaseR.y + math.sin(a2) * 3.2
    local seg2R = leg({ x = jx2, y = jy2, angle = baseAngR - 25, len = 2.6, bend = 0, curl = 0, w0 = 1.5, w1 = 0.7 })
    px.drawPart(cv, seg2R, "O")
  end

  -- ---- carapace ronde, avec une joue rosee de chaque cote (blush), a
  -- hauteur des yeux/sourire comme la fiche IA (pas plus bas sur le ventre).
  local torso = shell(cxB, cyB + dy, 11.5, 9.5, 10.5, { bottom = { 0.68, 0.95 } })
  px.drawPart(cv, torso, "O")
  fillEllipse(cv, cxB - 8.5, cyB + dy - 2, 2.0, 1.5, "j", "O")
  fillEllipse(cv, cxB + 8.5, cyB + dy - 2, 2.0, 1.5, "j", "O")

  -- ---- pinces OUVERTES levees en V de chaque cote, chacune avec deux
  -- doigts distincts (voir drawClaw). Dessinees APRES la carapace pour
  -- rester visibles.
  local angL = 250 - clawLift
  local angR = -70 + clawLift
  drawClaw(cv, cxB - 8, cyB + dy - 4, angL, 7, clawLift * 0.3, -1)
  drawClaw(cv, cxB + 8, cyB + dy - 4, angR, 7, clawLift * 0.3, 1)

  -- ---- yeux : DIRECTEMENT sur le bord superieur de la carapace (pas de
  -- pedoncule visible -- erreur precedente : les yeux semblaient etre des
  -- pinces mal attachees). Disque blanc casse + pupille, poses en haut de
  -- la sphere, legerement en saillie.
  local eyeY = cyB + dy - 7.5
  local eyeball = { { cxB - 5.5, eyeY, 3.4 }, { cxB + 5.5, eyeY, 3.4 } }
  for _, e in ipairs(eyeball) do
    fillEllipse(cv, e[1], e[2], e[3], e[3], "Z", nil)
  end
  -- pupille centree DANS le disque blanc (laisse un anneau clair visible
  -- tout autour -- erreur precedente : la pupille couvrait presque tout le
  -- disque, qui se lisait comme une tache noire).
  cv:stamp(math.floor(cxB - 5.5 - 2), math.floor(eyeY - 2), EYE, { E = "E", W = "W" })
  cv:stamp(math.floor(cxB + 5.5 - 2), math.floor(eyeY - 2), EYE, { E = "E", W = "W" })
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
  cv:set(math.floor(cxB - 1), math.floor(cyB + dy + 1), "a")
  cv:set(math.floor(cxB), math.floor(cyB + dy + 1), "a")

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
