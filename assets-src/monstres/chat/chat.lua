-- Chat : premier monstre de l'ile des Guilis (a chatouiller, pas a faire peur).
--
--   .\ase.ps1 lua assets-src\monstres\chat\chat.lua --out assets-src\monstres\chat
--   (ECRASE monster_chat.pxs : ne plus le relancer apres retouche manuelle)
--
-- REECRITURE COMPLETE (25/09/2026) : le premier essai (voir git aaa6343) a
-- ete REJETE par l'utilisateur -- rayures trop discretes (presque invisibles
-- a la taille du jeu), pas d'oreilles roses, pas de moustaches, queue sans
-- anneaux visibles. Etudiee en detail avant cette reecriture
-- (public/assets/monster_chat.png a l'origine, avant Aseprite) : marque en
-- "M" nette sur le front, plusieurs rayures obliques sur les joues et les
-- flancs, interieur d'oreille rose distinct, queue à anneaux clairement
-- alternes, moustaches fines, pattes blanches avec separation des doigts.
--
-- Fiche modele : "Chat 2" (tigre gris, pattes blanches). GAME_DESIGN.md :
-- embete la plage, poursuite simple, contact faible -- ennemi d'introduction,
-- mignon jamais effrayant.
--
-- Cadre 48x48 = 48 unites monde. MONSTER_KINDS.chat : width/height 22 donc
-- rayon 11 (src/game/entities/Monster.ts, moitie de width). Corps centre en
-- (24, 24) -> pattes sur la ligne 35 (centre + rayon).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 48, 48
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = "include ../../palette.pxs\n"

local FUR = { "G", "g", "H", "h" }   -- robe grise
local FUR_TH = { 0.16, 0.42, 0.78 }
local WHITE = { "w", "w", "w", "w" }

local function body(cx, cy, rx, ryTop, ryBot)
  return px.sphere(FW, FH, cx, cy, rx, ryTop, ryBot, { ramp = FUR, light = LIGHT, th = FUR_TH, bottom = { 0.7, 0.9 } })
end

local function ear(cx, cy, r)
  return px.sphere(FW, FH, cx, cy, r, r, r, { ramp = FUR, light = LIGHT, th = FUR_TH })
end

local function leg(p)
  return px.tube(FW, FH, p, { ramp = FUR, light = LIGHT, th = FUR_TH })
end

local EYE = { ".EE.", "WEEE", "WEEE", ".EE." }

-- rayure : trait de 1-2 px uniquement sur des pixels DEJA fourrure grise
-- (jamais sur le contour ni le blanc), pour ne jamais tomber en tache sur
-- le poitrail.
local function stripe(cv, x, y)
  local c = cv:get(x, y)
  if c == "G" or c == "g" or c == "H" or c == "h" then cv:set(x, y, "M") end
end

local function buildFrame(dy, legPhase, tailCurl)
  local cv = px.canvas(FW, FH)
  local cxB, cyB = 24, 25

  -- pattes arriere (derriere le corps), deux petits tubes courts, alternees
  local backL = leg({ x = cxB - 6, y = cyB + 6, angle = 90, len = 5 + legPhase, bend = 0, curl = 0, w0 = 3.4, w1 = 3.0 })
  local backR = leg({ x = cxB + 6, y = cyB + 6, angle = 90, len = 5 - legPhase, bend = 0, curl = 0, w0 = 3.4, w1 = 3.0 })
  px.drawPart(cv, backL, "O")
  px.drawPart(cv, backR, "O")

  -- ---- queue : tube qui s'enroule sur le cote, base charnue. Anneaux
  -- sombres alternes dessines APRES (par-dessus la fourrure de base) pour
  -- bien se lire, comme la fiche IA -- pas juste 1-2 rayures eparses.
  local tailP = { x = cxB + 9, y = cyB + 5, angle = -55, len = 9, bend = -18, curl = tailCurl,
                  w0 = 3.4, w1 = 1.3, R0 = 2.6, R1 = 1.2 }
  local tail = px.tube(FW, FH, tailP, { ramp = FUR, light = LIGHT, th = FUR_TH })
  px.drawPart(cv, tail, "O")
  -- anneaux : on reparcourt le trace du tube et on assombrit des tranches
  -- regulieres (tous les ~2.6 px de longueur d'arc)
  do
    local pts = px.tubePath(tailP)
    for _, q in ipairs(pts) do
      local band = math.floor(q.s / 2.6) % 2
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

  -- rayures sur les flancs du corps (des deux cotes du poitrail blanc) :
  -- plusieurs traits obliques courts, pas juste 2 points epars.
  for _, s in ipairs({ { -8, -2 }, { -7, 0 }, { -6, 2 }, { -8, 4 }, { -6, 5 } }) do
    stripe(cv, cxB + s[1], cyB + dy + s[2])
  end
  for _, s in ipairs({ { 8, -2 }, { 7, 0 }, { 6, 2 }, { 8, 4 }, { 6, 5 } }) do
    stripe(cv, cxB + s[1], cyB + dy + s[2])
  end

  -- pattes avant (devant le corps), blanches, avec une petite separation de
  -- doigts (2 traits sombres courts au bout)
  local frontL = px.tube(FW, FH, { x = cxB - 5, y = cyB + dy + 7, angle = 90, len = 4.5 - legPhase * 0.5, bend = 0, curl = 0, w0 = 3.0, w1 = 2.6 },
                          { ramp = WHITE, light = LIGHT, th = { 0.3, 0.55, 0.8 } })
  local frontR = px.tube(FW, FH, { x = cxB + 5, y = cyB + dy + 7, angle = 90, len = 4.5 + legPhase * 0.5, bend = 0, curl = 0, w0 = 3.0, w1 = 2.6 },
                          { ramp = WHITE, light = LIGHT, th = { 0.3, 0.55, 0.8 } })
  px.drawPart(cv, frontL, "O")
  px.drawPart(cv, frontR, "O")
  local footBaseY = math.floor(cyB + dy + 7 + (4.5 - legPhase * 0.5))
  cv:set(cxB - 6, footBaseY, "G")
  cv:set(cxB + 6, footBaseY, "G")

  -- tete
  local cxH, cyH = cxB, cyB + dy - 9

  -- oreilles : triangulaires grises avec interieur rose bien visible
  local earL = ear(cxH - 6.5, cyH - 6, 3.2)
  local earR = ear(cxH + 6.5, cyH - 6, 3.2)
  px.drawPart(cv, earL, "O")
  px.drawPart(cv, earR, "O")
  -- interieur rose : petite ellipse au centre de chaque oreille
  for _, e in ipairs({ { cxH - 6.5, cyH - 6 }, { cxH + 6.5, cyH - 6 } }) do
    for y = math.floor(e[2] - 1.4), math.ceil(e[2] + 1.4) do
      for x = math.floor(e[1] - 1.2), math.ceil(e[1] + 1.2) do
        local ox, oy = (x + 0.5 - e[1]) / 1.2, (y + 0.5 - e[2]) / 1.5
        if ox * ox + oy * oy <= 1 then
          local c = cv:get(x, y)
          if c and c ~= "O" then cv:set(x, y, "e") end
        end
      end
    end
  end

  local hd = px.sphere(FW, FH, cxH, cyH, 7.5, 7, 7.5, { ramp = FUR, light = LIGHT, th = FUR_TH })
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

  -- ---- rayures tigrees : marque en "M" nette sur le front + plusieurs
  -- rayures obliques sur les joues (erreur precedente : 6 points epars,
  -- presque invisibles a la taille du jeu -- ici une vraie marque continue).
  -- front : "M" fait de segments qui se touchent
  stripe(cv, cxH, cyH - 9); stripe(cv, cxH, cyH - 8)
  stripe(cv, cxH - 1, cyH - 8); stripe(cv, cxH + 1, cyH - 8)
  stripe(cv, cxH - 2, cyH - 7); stripe(cv, cxH + 2, cyH - 7)
  stripe(cv, cxH - 3, cyH - 6); stripe(cv, cxH + 3, cyH - 6)
  -- rayures obliques sur le sommet/derriere de la tete
  stripe(cv, cxH - 5, cyH - 5); stripe(cv, cxH - 5, cyH - 4)
  stripe(cv, cxH + 5, cyH - 5); stripe(cv, cxH + 5, cyH - 4)
  -- rayures sur les joues (sous et a cote des yeux, plusieurs traits courts)
  stripe(cv, cxH - 6, cyH - 1); stripe(cv, cxH - 6, cyH)
  stripe(cv, cxH - 5, cyH + 1)
  stripe(cv, cxH + 6, cyH - 1); stripe(cv, cxH + 6, cyH)
  stripe(cv, cxH + 5, cyH + 1)

  -- yeux ronds
  cv:stamp(cxH - 5, cyH - 3, EYE, { E = "E", W = "W" })
  cv:stamp(cxH + 2, cyH - 3, EYE, { E = "E", W = "W" })

  -- petit nez rose (triangle net) et bouche en U tres discrete (pas de
  -- dents, fermee) -- la bouche precedente (2 points "O") se lisait comme
  -- deux taches noires disjointes plutot qu'un sourire.
  cv:set(cxH, cyH + 1, "e")
  cv:set(cxH - 1, cyH + 1, "e")
  cv:set(cxH, cyH + 2, "M")
  cv:set(cxH - 1, cyH + 3, "M"); cv:set(cxH + 1, cyH + 3, "M")

  -- moustaches : 3 fines lignes droites BLANCHES (contraste net requis, "u"
  -- gris clair se perdait sur fond gris/transparent) de chaque cote du
  -- museau, qui depassent dans le vide hors de la silhouette (fiche IA).
  for _, ddy in ipairs({ -1, 0, 1 }) do
    for t = 1, 4 do
      cv:set(math.floor(cxH - 4 - t), math.floor(cyH + 1 + ddy), "w")
      cv:set(math.floor(cxH + 4 + t), math.floor(cyH + 1 + ddy), "w")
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
