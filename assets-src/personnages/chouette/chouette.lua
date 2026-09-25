-- Petite chouette qui chante : PNJ de l'ile du Dodo.
--
--   .\ase.ps1 lua assets-src\personnages\chouette\chouette.lua --out assets-src\personnages\chouette
--   (ECRASE npc_chouette.pxs : ne plus le relancer apres retouche manuelle)
--
-- TROISIEME essai (25/09/2026) : le 2e essai (git eaf6e26) a ete REJETE --
-- pas assez de pixels/detail par rapport au PNG IA d'origine. Meme
-- diagnostic que la Marmotte : dessin au 1:1 (64x64 natif = 64x64 affiche).
-- Cette version dessine a 3x la taille d'affichage (192x192 natif, downscale
-- plus-proche-voisin exact /3 vers 64x64 en jeu) : meme construction/pose que
-- le 2e essai (SCALE * chaque coordonnee/rayon), avec plus de detail permis
-- par la resolution (plumes du masque facial, degrade du ventre plus fin,
-- pattes avec orteils distincts).
--
-- Fiche modele : "Petite chouette qui chante 2" (rose). GAME_DESIGN.md :
-- chante pour endormir l'ile ("hou-hou"), jardiniere de cassonade -- pas
-- d'autre identite a inventer.
--
-- Cadre NATIF 192x192 (3x), affiche a 64x64 unites monde (Sprites.ts :
-- S("npc_chouette.png", 4, 192, 192, 64, 64)). Npc.radius = 12, cercle de
-- collision calcule sur la taille AFFICHEE : bas du personnage = centre(64,64
-- affiche) + 12 -> ligne 44 en unites affichees, ligne 132 en pixels natifs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local SCALE = 3
local FW, FH = 64 * SCALE, 64 * SCALE
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FEATHER = { "P", "p", "K", "k" }      -- plumage rose
local FEATHER_TH = { 0.14, 0.40, 0.76 }
local BELLY = { "F", "F", "f", "f" }        -- ventre creme rose tres clair
local WING_EDGE = "P"                        -- bord d'aile plus sombre (plumes)

local function S(v) return v * SCALE end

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

-- Reflet "W" large de 2 caracteres (pas 1) : a l'echelle native x3, un reflet
-- d'1 seul caractere (3 px) survit mal au downscale plus-proche-voisin vers
-- l'affichage (echantillon qui peut tomber juste a cote) -- vu sur la
-- Chouette (25/09/2026) : reflet invisible une fois reduit a 64x64.
local EYE = { ".EEE.", "WWEEE", "WWEEE", ".EEE." }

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

local function buildFrame(dy, tiltDeg, wingSpread)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = S(32), S(32 + dy)

  -- corps : oeuf debout, plus large en bas (silhouette "songbird" ronde)
  local torso = px.sphere(FW, FH, cxB, cyB, S(13.5), S(12.5), S(13.5),
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH, bottom = { 0.68, 0.9 } })
  px.drawPart(cv, torso, "O")

  -- texture de plumage : legere granulosite deterministe (grain fin, jamais
  -- un tramage a gros pixels) sur le dos, exploitant la resolution native.
  for y = math.floor(cyB - S(13)), math.floor(cyB + S(6)) do
    for x = math.floor(cxB - S(13)), math.floor(cxB + S(13)) do
      local c = cv:get(x, y)
      if c == "K" and px.hash(x // SCALE, y // SCALE, 81) > 0.74 then cv:set(x, y, "k") end
      if c == "p" and px.hash(x // SCALE, y // SCALE, 82) > 0.80 then cv:set(x, y, "P") end
    end
  end

  -- ---- ailes repliees contre le corps : partent du haut du flanc, tombent
  -- vers le bas-arriere. Un LISERE plus sombre le long du bord exterieur.
  local wingL = px.tube(FW, FH,
    { x = cxB - S(12.5), y = cyB - S(3), angle = 105 + wingSpread, len = S(13), bend = 18, curl = 0, w0 = S(5.8), w1 = S(2.2) },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  local wingR = px.tube(FW, FH,
    { x = cxB + S(12.5), y = cyB - S(3), angle = 75 - wingSpread, len = S(13), bend = -18, curl = 0, w0 = S(5.8), w1 = S(2.2) },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  px.drawPart(cv, wingL, "O")
  px.drawPart(cv, wingR, "O")
  -- pointe d'aile assombrie (bout de plume)
  fillEllipse(cv, cxB - S(20), cyB + S(6), S(1.6), S(2.6), WING_EDGE, "O")
  fillEllipse(cv, cxB + S(20), cyB + S(6), S(1.6), S(2.6), WING_EDGE, "O")
  -- liseres de plumes individuelles sur le bord de chaque aile (2-3 petits
  -- traits courbes, visibles seulement a cette resolution)
  for _, sgn in ipairs({ -1, 1 }) do
    for _, t in ipairs({ 0.35, 0.6, 0.85 }) do
      local ang = math.rad((sgn < 0 and (105 + wingSpread) or (75 - wingSpread)) + sgn * 18 * t)
      local len = S(13) * t
      local fx = cxB + sgn * S(12.5) + math.cos(ang) * len
      local fy = cyB - S(3) + math.sin(ang) * len
      fillEllipse(cv, fx, fy, S(0.6), S(1.1), "P", "K")
    end
  end

  -- tete fusionnee au corps
  local cxH, cyH = cxB, cyB - S(7)

  -- ---- aigrettes : fines et incurvees vers l'exterieur, partent DU BORD
  -- du corps.
  local torsoTopY = cyB - S(12)
  local tuftL = px.tube(FW, FH,
    { x = cxH - S(6.5), y = torsoTopY + S(1.5), angle = 245 + tiltDeg, len = S(6), bend = 40, curl = 0, w0 = S(2.3), w1 = S(0.6) },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  local tuftR = px.tube(FW, FH,
    { x = cxH + S(6.5), y = torsoTopY + S(1.5), angle = 295 + tiltDeg, len = S(6), bend = -40, curl = 0, w0 = S(2.3), w1 = S(0.6) },
    { ramp = FEATHER, light = LIGHT, th = FEATHER_TH })
  px.drawPart(cv, tuftL, "O")
  px.drawPart(cv, tuftR, "O")

  -- ---- masque facial clair autour des yeux
  fillEllipse(cv, cxH, cyH + S(2.5), S(7.2), S(5.4), "f", "O")

  -- yeux ronds, ecartes
  stampEye(cv, math.floor(cxH - S(7)), math.floor(cyH - S(1)))
  stampEye(cv, math.floor(cxH + S(3)), math.floor(cyH - S(1)))

  -- bec : petit losange jaune net, entre et sous les yeux
  fillEllipse(cv, cxH, cyH + S(3.2), S(1.7), S(2.0), "J", "O")
  fillEllipse(cv, cxH, cyH + S(1.8), S(1.2), S(1.0), "f", "O")

  -- ---- ventre : plage ovale bien plus claire que le corps, sous le masque
  fillEllipse(cv, cxB, cyB + S(7), S(8.5), S(9.5), "f", "O")
  -- degrade plus fin (3 anneaux de teinte au lieu d'un seuil unique), permis
  -- par la resolution native
  for y = math.floor(cyB), math.floor(cyB + S(17)) do
    for x = math.floor(cxB - S(8.5)), math.floor(cxB + S(8.5)) do
      local ox, oy = (x + 0.5 - cxB) / S(8.5), (y + 0.5 - (cyB + S(7))) / S(9.5)
      if ox * ox + oy * oy <= 1 and cv:get(x, y) == "f" then
        if oy > 0.7 then cv:set(x, y, "F")
        elseif oy > 0.45 and px.hash(x // SCALE, y // SCALE, 83) > 0.6 then cv:set(x, y, "F") end
      end
    end
  end

  -- pattes : orteils distincts avec griffe, tout en bas de la silhouette
  local footY = math.floor(cyB + S(13))
  for _, fx in ipairs({ cxB - S(5), cxB - S(3.7), cxB - S(2.4) }) do
    for t = 0, S(1.6) do cv:set(fx, footY + t, "J") end
  end
  for _, fx in ipairs({ cxB + S(2.4), cxB + S(3.7), cxB + S(5) }) do
    for t = 0, S(1.6) do cv:set(fx, footY + t, "J") end
  end
  cv:set(cxB - S(5.6), footY + S(1.6), "J")
  cv:set(cxB + S(5.6), footY + S(1.6), "J")

  px.fillHoles(cv, "O", { cv })

  return cv
end

-- ------------------------------------------------------------- frames chante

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
  w = FW, h = FH, scale = 2,
  comment = {
    "Petite chouette qui chante : chante (balancement), genere par chouette.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x192 (3x), affiche 64x64 (Sprites.ts drawWidth/drawHeight).",
  },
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
