-- Petite chouette qui chante : PNJ de l'ile du Dodo.
--
--   .\ase.ps1 lua assets-src\personnages\chouette\chouette.lua --out assets-src\personnages\chouette
--   (ECRASE npc_chouette.pxs : ne plus le relancer apres retouche manuelle)
--
-- REECRITURE COMPLETE (25/09/2026) : le premier essai (voir git 33766b4) a
-- ete REJETE par l'utilisateur -- aigrettes qui ressemblaient a des cornes,
-- yeux trop petits, ailes plates sans structure de plumes, pas de plage
-- claire distincte sur le ventre. Etudiee en detail avant cette reecriture
-- (public/assets/npc_chouette.png a l'origine, avant Aseprite) : grands
-- yeux en amande avec masque facial clair net, aigrettes fines et incurvees
-- (pas des triangles rigides), ailes repliees avec bord de plumes visible
-- (teinte plus sombre + liseré), ventre rose tres clair nettement plus pale
-- que le corps, bec jaune net, pattes jaunes avec griffes, notes de musique
-- flottantes (l'oiseau qui chante).
--
-- Fiche modele : "Petite chouette qui chante 2" (rose). GAME_DESIGN.md :
-- chante pour endormir l'ile ("hou-hou"), jardiniere de cassonade -- pas
-- d'autre identite a inventer.
--
-- Cadre 64x64 = 64 unites monde. Npc.radius = 12 (src/game/entities/Npc.ts) :
-- le bas du personnage tombe sur centre + 12. Corps centre en (32, 32) ->
-- pieds sur la ligne 44.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 64, 64
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FEATHER = { "P", "p", "K", "k" }      -- plumage rose
local FEATHER_TH = { 0.14, 0.40, 0.76 }
local BELLY = { "F", "F", "f", "f" }        -- ventre creme rose tres clair
local WING_EDGE = "P"                        -- bord d'aile plus sombre (plumes)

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

local EYE = { ".EEE.", "WEEEE", "WEEEE", ".EEE." }

local function buildFrame(dy, tiltDeg, wingSpread)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 32, 32 + dy

  -- corps : oeuf debout, plus large en bas (silhouette "songbird" ronde)
  local torso = px.sphere(FW, FH, cxB, cyB, 13.5, 12.5, 13.5,
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH, bottom = { 0.68, 0.9 } })
  px.drawPart(cv, torso, "O")

  -- ---- ailes repliees contre le corps : partent du haut du flanc, tombent
  -- vers le bas-arriere. Un LISERE plus sombre le long du bord exterieur
  -- (comme des plumes qui se chevauchent) : dessine apres le tube, une ligne
  -- de pixels a l'exterieur du contour.
  local wingL = px.tube(FW, FH,
    { x = cxB - 12.5, y = cyB - 3, angle = 105 + wingSpread, len = 13, bend = 18, curl = 0, w0 = 5.8, w1 = 2.2 },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  local wingR = px.tube(FW, FH,
    { x = cxB + 12.5, y = cyB - 3, angle = 75 - wingSpread, len = 13, bend = -18, curl = 0, w0 = 5.8, w1 = 2.2 },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  px.drawPart(cv, wingL, "O")
  px.drawPart(cv, wingR, "O")
  -- pointe d'aile assombrie (bout de plume) : petite touche sur le dernier
  -- tiers du tube, cote exterieur
  fillEllipse(cv, cxB - 20, cyB + 6, 1.6, 2.6, WING_EDGE, "O")
  fillEllipse(cv, cxB + 20, cyB + 6, 1.6, 2.6, WING_EDGE, "O")

  -- tete fusionnee au corps (pas de cou distinct, comme la fiche IA) : les
  -- aigrettes, le masque facial, les yeux, le bec sont poses par-dessus.
  local cxH, cyH = cxB, cyB - 7

  -- ---- aigrettes : fines et INCURVEES vers l'exterieur (pas des triangles
  -- rigides = des cornes). Partent DU BORD du corps (torso top ~= cyB-12.5)
  -- pour rester attachees a la silhouette, pas flottantes au-dessus.
  local torsoTopY = cyB - 12
  local tuftL = px.tube(FW, FH,
    { x = cxH - 6.5, y = torsoTopY + 1.5, angle = 245 + tiltDeg, len = 6, bend = 40, curl = 0, w0 = 2.3, w1 = 0.6 },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  local tuftR = px.tube(FW, FH,
    { x = cxH + 6.5, y = torsoTopY + 1.5, angle = 295 + tiltDeg, len = 6, bend = -40, curl = 0, w0 = 2.3, w1 = 0.6 },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  px.drawPart(cv, tuftL, "O")
  px.drawPart(cv, tuftR, "O")

  -- ---- masque facial clair autour des yeux (disque creme distinct, comme
  -- les vraies chouettes) : NETTEMENT plus petit que la tete et decale vers
  -- le bas, pour laisser un bandeau rose bien visible sur le front (erreur
  -- precedente : masque presque aussi large que la tete, front tout creme).
  fillEllipse(cv, cxH, cyH + 2.5, 7.2, 5.4, "f", "O")

  -- yeux ronds (esprit Poulpette/Marmotte), assez grands, bien ecartes pour
  -- laisser le masque clair visible tout autour
  cv:stamp(cxH - 7, cyH - 1, EYE, { E = "E", W = "W" })
  cv:stamp(cxH + 3, cyH - 1, EYE, { E = "E", W = "W" })

  -- bec : petit losange jaune net, entre et sous les yeux
  fillEllipse(cv, cxH, cyH + 3.2, 1.7, 2.0, "J", "O")
  fillEllipse(cv, cxH, cyH + 1.8, 1.2, 1.0, "F", "O")  -- pointe claire du bec (haut, cire)

  -- ---- ventre : plage ovale bien plus claire que le corps, sous le masque
  fillEllipse(cv, cxB, cyB + 7, 8.5, 9.5, "f", "O")
  -- petit degrade : bord inferieur du ventre un peu plus fonce (F)
  for y = math.floor(cyB + 11), math.floor(cyB + 16) do
    for x = math.floor(cxB - 8.5), math.floor(cxB + 8.5) do
      local ox, oy = (x + 0.5 - cxB) / 8.5, (y + 0.5 - (cyB + 7)) / 9.5
      if ox * ox + oy * oy <= 1 and cv:get(x, y) == "f" and oy > 0.55 then cv:set(x, y, "F") end
    end
  end

  -- pattes : petits traits jaunes avec griffe, tout en bas de la silhouette
  local footY = math.floor(cyB + 13)
  for _, fx in ipairs({ cxB - 4, cxB - 3, cxB + 2, cxB + 3 }) do
    cv:set(fx, footY, "J")
    cv:set(fx, footY + 1, "J")
  end
  cv:set(cxB - 5, footY + 1, "J")
  cv:set(cxB + 4, footY + 1, "J")

  px.fillHoles(cv, "O", { cv })

  return cv
end

-- ------------------------------------------------------------- frames chante

-- balancement : la chouette se penche d'un cote puis de l'autre en chantant,
-- les ailes s'ecartent legerement au rythme
local FRAMES = {
  { name = "sing1", dy = 0,  tilt = 0,  spread = 0 },
  { name = "sing2", dy = -1, tilt = 7,  spread = 3 },
  { name = "sing3", dy = 0,  tilt = 0,  spread = 0 },
  { name = "sing4", dy = -1, tilt = -7, spread = 3 },
}

local layers = {}
for _, f in ipairs(FRAMES) do
  layers[#layers + 1] = { name = f.name, cv = buildFrame(f.dy, f.tilt, f.spread) }
end

px.writePxs(app.params.out .. "/npc_chouette.pxs", {
  w = FW, h = FH, scale = 8,
  comment = { "Petite chouette qui chante : chante (balancement), genere par chouette.lua -- ne pas relancer apres retouche manuelle." },
  palette = PALETTE,
  frames = (function()
    local out = {}
    for _, l in ipairs(layers) do
      out[#out + 1] = { name = l.name, ms = 280, layers = { { name = "main", cv = l.cv } } }
    end
    return out
  end)(),
  tags = { { "sing", 1, 4, "pingpong" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_chouette.pxs")

end)
