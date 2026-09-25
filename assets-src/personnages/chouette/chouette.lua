-- Petite chouette qui chante : PNJ de l'ile du Dodo.
--
--   .\assets-src\personnages\chouette\build.ps1 -Rig
--   (ECRASE les .pxs : ne plus le relancer une fois qu'on les retouche a la main)
--
-- Fiche modele choisie par l'utilisateur : "Petite chouette qui chante 2"
-- (rose). GAME_DESIGN.md : chante pour endormir l'ile ("hou-hou"), jardiniere
-- de cassonade -- pas d'autre identite a inventer.
--
-- Cadre 64x64 = 64 unites monde. Npc.radius = 12 (src/game/entities/Npc.ts) :
-- le bas du personnage tombe sur centre + 12. Corps centre en (32, 32) ->
-- pieds sur la ligne 44.
--
-- Anatomie : chouette ronde, plumage rose, gros yeux ronds (disque noir +
-- reflets, comme Poulpette/Marmotte), ventre creme, petites ailes repliees
-- sur les flancs, bec et pattes jaunes, aigrettes (deux petites touffes de
-- plumes sur la tete). Animation "chante" : balancement + notes de musique
-- optionnelles (pas dans le sprite, juste le mouvement du corps).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 64, 64
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FEATHER = { "P", "p", "K", "k" }      -- plumage rose
local BELLY = { "F", "F", "f", "f" }        -- ventre creme

local function body(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot,
    { ramp = FEATHER, light = LIGHT, th = { 0.16, 0.42, 0.78 }, bottom = { 0.7, 0.9 } })
end

local function wing(p)
  return px.tube(FW, FH, p, { ramp = FEATHER, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
end

local EYE = { ".EEE.", "WEEEE", "WEEEE", ".EEE." }

local function buildFrame(dy, tiltDeg, wingSpread)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 32, 30

  -- corps : oeuf debout, plus large en bas
  local torso = body(cxB, cyB + dy, 13.5, 12.5, 13.5)
  px.drawPart(cv, torso, "O")

  -- ventre creme : plage ovale devant, sous les yeux
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxB) / 7.5, (y + 0.5 - (cyB + dy + 6)) / 8.5
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        local I = 1 - (oy + 1) * 0.3
        cv:set(x, y, px.ramp(I, BELLY, { 0.3, 0.55, 0.8 }))
      end
    end
  end

  -- ailes repliees contre le corps : partent du haut du flanc et pointent
  -- vers le bas (silhouette "songbird" au repos), pas ecartees a l'horizontale
  local wingL = wing({ x = cxB - 12.5, y = cyB + dy - 2, angle = 100 + wingSpread, len = 12, bend = 22, curl = 0,
                        w0 = 5.5, w1 = 2.4, R0 = 0, R1 = 0 })
  local wingR = wing({ x = cxB + 12.5, y = cyB + dy - 2, angle = 80 - wingSpread, len = 12, bend = -22, curl = 0,
                        w0 = 5.5, w1 = 2.4, R0 = 0, R1 = 0 })
  px.drawPart(cv, wingL, "O")
  px.drawPart(cv, wingR, "O")

  -- tete (meme sphere que le corps, plus petite, en haut) -- ici la chouette
  -- n'a pas de cou distinct : tete et corps fusionnes en une seule silhouette
  -- ovale (deja couvert par torso), on pose juste les aigrettes, les yeux,
  -- le bec et les pattes par-dessus.

  local cxH, cyH = cxB, cyB + dy - 9

  -- aigrettes : deux petites pointes de plumes au-dessus de la tete
  local tuftL = px.tube(FW, FH, { x = cxH - 5, y = cyH - 9, angle = 250 + tiltDeg, len = 4.5, bend = 10, curl = 0,
                                    w0 = 2.6, w1 = 1.0, R0 = 0, R1 = 0 },
                          { ramp = FEATHER, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
  local tuftR = px.tube(FW, FH, { x = cxH + 5, y = cyH - 9, angle = 290 + tiltDeg, len = 4.5, bend = -10, curl = 0,
                                    w0 = 2.6, w1 = 1.0, R0 = 0, R1 = 0 },
                          { ramp = FEATHER, light = LIGHT, th = { 0.16, 0.42, 0.78 } })
  px.drawPart(cv, tuftL, "O")
  px.drawPart(cv, tuftR, "O")

  -- masque facial clair autour des yeux (disque creme, comme les chouettes)
  for y = 0, FH - 1 do
    for x = 0, FW - 1 do
      local ox, oy = (x + 0.5 - cxH) / 10, (y + 0.5 - cyH) / 8.5
      if ox * ox + oy * oy <= 1 and cv:get(x, y) and cv:get(x, y) ~= "O" then
        cv:set(x, y, "f")
      end
    end
  end

  -- yeux, ronds (esprit Poulpette), plus rapproches et moins larges
  cv:stamp(cxH - 7, cyH - 3, EYE, { E = "E", W = "W" })
  cv:stamp(cxH + 2, cyH - 3, EYE, { E = "E", W = "W" })

  -- bec : petit triangle jaune bien visible entre et sous les yeux
  cv:set(cxH - 1, cyH + 2, "J")
  cv:set(cxH, cyH + 2, "J")
  cv:set(cxH - 1, cyH + 3, "J")
  cv:set(cxH, cyH + 3, "J")
  cv:set(cxH - 1, cyH + 4, "J")

  -- pattes : deux petits traits jaunes tout en bas
  local footY = 30 + dy + 13
  cv:set(cxB - 3, footY, "J")
  cv:set(cxB - 3, footY + 1, "J")
  cv:set(cxB + 2, footY, "J")
  cv:set(cxB + 2, footY + 1, "J")

  px.fillHoles(cv, "O", { cv })

  return cv
end

-- ------------------------------------------------------------- frames chante

-- balancement : la chouette se penche d'un cote puis de l'autre en chantant
local FRAMES = {
  { name = "sing1", dy = 0, tilt = 0, spread = 0 },
  { name = "sing2", dy = -1, tilt = 6, spread = 2 },
  { name = "sing3", dy = 0, tilt = 0, spread = 0 },
  { name = "sing4", dy = -1, tilt = -6, spread = 2 },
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
