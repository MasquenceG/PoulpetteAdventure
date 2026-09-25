-- Grosse Marmotte : boulangere ronde de l'ile des Guilis.
--
--   .\ase.ps1 lua assets-src\personnages\marmotte\marmotte.lua --out assets-src\personnages\marmotte
--   (ECRASE npc_marmotte.pxs : ne plus le relancer une fois qu'on le retouche a la main)
--
-- REECRITURE COMPLETE (25/09/2026) : le premier essai (voir git 967606f) a ete
-- REJETE par l'utilisateur -- trop schematique par rapport a la fiche IA
-- (public/assets/npc_marmotte.png a l'origine, avant Aseprite). Etudiee en
-- detail avant cette reecriture : toque a bandeau + plis, oreilles qui
-- depassent SOUS la toque (pas cachees dedans), museau clair distinct avec
-- petit nez/truffe rose, bouche ouverte souriante avec un peu de langue,
-- tablier a bavette ET liens noues sur les cotes (pas juste une ellipse),
-- rouleau a patisserie tenu a deux mains, une devant / une derriere le
-- rouleau, avec des doigts distincts (pas des moignons ronds), pattes/pieds
-- avec 2-3 griffes visibles.
--
-- Fiche modele : "Grosse Marmotte 1" (boulangere ronde, toque, tablier,
-- rouleau a patisserie tenu a deux mains). GAME_DESIGN.md : une Guili,
-- boulangere, voix enjouee -- pas d'autre identite a inventer.
--
-- Cadre 80x80 = 80 unites monde (1 pixel = 1 unite). Npc.radius = 12
-- (src/game/entities/Npc.ts) : le bas du personnage tombe sur centre + 12.
-- Corps centre en (40, 40) -> pieds sur la ligne 52.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 80, 80
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FUR = { "B", "b", "N", "n" }        -- fourrure brune
local FUR_TH = { 0.14, 0.40, 0.76 }
local WHITE = { "T", "T", "t", "t" }      -- toque / tablier blanc casse
local WOOD = { "r", "r", "r", "r" }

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
-- "main" plutot qu'un moignon rond (erreur du 1er essai).
local function fingers(cv, cx, cy, r, angle0, spread, count, col)
  for i = 0, count - 1 do
    local a = math.rad(angle0 + spread * (i / (count - 1) - 0.5))
    local fx, fy = cx + math.cos(a) * r * 0.92, cy + math.sin(a) * r * 0.92
    for _, d in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 } }) do
      local x, y = math.floor(fx) + d[1], math.floor(fy) + d[2]
      if cv:get(x, y) then cv:set(x, y, col) end
    end
  end
end

local EYE = { ".EEE.", "WWEEE", "WEEEE", ".EEE." }

local function buildFrame(dy, armSwing, rollTurn, legLift)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 40, 40 + dy

  -- ---- corps : silhouette ronde, un peu ovale, plus large que haute
  local torso = sphere(cxB, cyB, 16, 14, 11.5, FUR, FUR_TH, { bottom = { 0.70, 0.85 } })
  px.drawPart(cv, torso, "O")

  -- pieds : deux boules claires (teinte museau) sous le corps, qui depassent
  -- nettement de la silhouette du corps -- pas juste une variation de brun.
  local footY = cyB + 12.5
  local footL = sphere(cxB - 7.5, footY, 4.6, 3.4, 4.2 - legLift, WHITE, { 0.10, 0.35, 0.65 })
  local footR = sphere(cxB + 7.5, footY, 4.6, 3.4, 4.2 + legLift, WHITE, { 0.10, 0.35, 0.65 })
  px.drawPart(cv, footL, "O")
  px.drawPart(cv, footR, "O")
  -- griffes : 2 petits traits sombres au bout de chaque pied
  for _, fx in ipairs({ cxB - 9, cxB - 6, cxB + 6, cxB + 9 }) do
    cv:set(fx, footY + 3, "B")
  end

  -- ---- tablier : une seule grande bavette arrondie qui couvre tout le
  -- devant du buste jusqu'au ventre (comme la fiche IA), pas une bavette +
  -- jupe separees. Liens noues visibles sur les cotes des hanches.
  fillEllipse(cv, cxB, cyB + 2.5, 9.2, 11.5, "t", "O")
  -- liens du tablier : deux petits noeuds sur les hanches, teinte tablier
  fillEllipse(cv, cxB - 10.5, cyB + 1, 2.0, 2.4, "t", "O")
  fillEllipse(cv, cxB + 10.5, cyB + 1, 2.0, 2.4, "t", "O")
  -- pois de farine sur le tablier (details epars, pas un bruit fort)
  local specks = { { -4, -2 }, { 4, 3 }, { 0, 7 }, { -3, 8 }, { 5, -1 } }
  for _, s in ipairs(specks) do
    local x, y = math.floor(cxB + s[1]), math.floor(cyB + 2.5 + s[2])
    if cv:get(x, y) == "t" then cv:set(x, y, "T") end
  end

  -- ---- bras gauche : pose sur le cote du tablier (repos).
  local armL = px.tube(FW, FH,
    { x = cxB - 13, y = cyB + 1, angle = 200 + armSwing, len = 8.5, bend = 0, curl = 0, w0 = 6.2, w1 = 5.4 },
    { ramp = FUR, light = LIGHT, th = FUR_TH })
  px.drawPart(cv, armL, "O")
  fingers(cv, cxB - 18, cyB + 3, 4.2, 60, 80, 3, "B")

  -- ---- bras droit : leve, plie vers le haut -- tient le bas du rouleau.
  local armR = px.tube(FW, FH,
    { x = cxB + 13, y = cyB + 2, angle = -70 - armSwing, len = 9, bend = 0, curl = 0, w0 = 6.2, w1 = 5.4 },
    { ramp = FUR, light = LIGHT, th = FUR_TH })
  px.drawPart(cv, armR, "O")

  -- ---- rouleau a patisserie : parti de la main levee, incline vers le
  -- haut-droite, DEPASSANT nettement au-dessus de l'epaule (comme la fiche
  -- IA) -- dessine APRES le bras pour rester visible par-dessus. Manche +
  -- deux poignees ; angle qui varie un peu selon la frame (rollTurn) pour
  -- lire le roulage.
  local rollAngle = -55 + rollTurn
  local handleLen = 15
  local rx0, ry0 = cxB + 18, cyB - 6.5
  local roll = px.tube(FW, FH,
    { x = rx0, y = ry0, angle = rollAngle, len = handleLen, bend = 0, curl = 0, w0 = 2.8, w1 = 2.8 },
    { ramp = WOOD, light = LIGHT, th = { 0.30, 0.55, 0.80 } })
  px.drawPart(cv, roll, "O")
  local ra = math.rad(rollAngle)
  local rx1, ry1 = rx0 + math.cos(ra) * handleLen, ry0 + math.sin(ra) * handleLen
  -- poignees (bouts plus fins, teinte bois plus sombre) : petits disques
  fillEllipse(cv, rx0 - math.cos(ra) * 1.4, ry0 - math.sin(ra) * 1.4, 1.7, 1.7, "r", "O")
  fillEllipse(cv, rx1 + math.cos(ra) * 1.4, ry1 + math.sin(ra) * 1.4, 1.7, 1.7, "r", "O")
  -- doigts de la main droite autour de la poignee basse du rouleau
  fingers(cv, rx0 - math.cos(ra) * 3, ry0 - math.sin(ra) * 3, 4.2, 150, 80, 3, "B")

  -- ---- tete
  local cxH, cyH = cxB, cyB - 16.5

  -- oreilles : depassent SOUS le bord de la toque, interieur clair visible
  local earL = sphere(cxH - 10.5, cyH - 8, 4.3, 4.3, 4.3, FUR, FUR_TH)
  local earR = sphere(cxH + 10.5, cyH - 8, 4.3, 4.3, 4.3, FUR, FUR_TH)
  px.drawPart(cv, earL, "O")
  px.drawPart(cv, earR, "O")
  fillEllipse(cv, cxH - 10.5, cyH - 7, 2.0, 2.2, "Q", "O")
  fillEllipse(cv, cxH + 10.5, cyH - 7, 2.0, 2.2, "Q", "O")

  local hd = sphere(cxH, cyH, 12, 11, 12, FUR, FUR_TH)
  px.drawPart(cv, hd, "O")

  -- museau clair : ellipse nette sous les yeux, jusqu'au menton
  fillEllipse(cv, cxH, cyH + 3.5, 6.6, 5.4, "t", "O")

  -- truffe/nez rose, petite, au centre du museau
  fillEllipse(cv, cxH, cyH + 1.2, 1.5, 1.1, "i", "O")

  -- bouche ouverte souriante : arc sombre + un peu de langue/interieur rose
  fillEllipse(cv, cxH, cyH + 5.2, 3.0, 2.0, "E", "O")
  fillEllipse(cv, cxH, cyH + 6.0, 2.0, 1.1, "i", "O")

  -- joues : deux petites touches roses de part et d'autre du museau
  fillEllipse(cv, cxH - 7.5, cyH + 4, 1.6, 1.2, "i", "O")
  fillEllipse(cv, cxH + 7.5, cyH + 4, 1.6, 1.2, "i", "O")

  -- yeux ronds, ecartes
  cv:stamp(cxH - 8, cyH - 3, EYE, { E = "E", W = "W" })
  cv:stamp(cxH + 4, cyH - 3, EYE, { E = "E", W = "W" })

  -- ---- toque de boulangere : dome + bandeau bas + 2 plis verticaux legers
  local tq = sphere(cxH, cyH - 13.5, 10, 8.5, 7, WHITE, { 0.28, 0.55, 0.80 })
  px.drawPart(cv, tq, "O")
  for x = cxH - 9, cxH + 9 do
    if cv:get(x, cyH - 6.5) then cv:set(math.floor(x), math.floor(cyH - 6.5), "T") end
  end
  -- plis : deux traits verticaux courts dans la teinte ombre du blanc casse
  for _, ox in ipairs({ -4, 4 }) do
    for dy2 = -3, 2 do
      local x, y = math.floor(cxH + ox), math.floor(cyH - 12 + dy2)
      if cv:get(x, y) == "t" then cv:set(x, y, "T") end
    end
  end

  px.fillHoles(cv, "O", { cv })
  return cv
end

-- ------------------------------------------------------------- frames idle

-- respiration : leger mouvement vertical, bras qui accompagnent un petit
-- mouvement de roulage du rouleau (pas juste ecart/rapprochement).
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
  w = FW, h = FH, scale = 6,
  comment = { "Grosse Marmotte : idle (respiration + roulage), genere par marmotte.lua -- ne pas relancer apres retouche manuelle." },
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
