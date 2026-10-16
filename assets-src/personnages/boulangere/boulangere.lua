-- Boulangere : PNJ de la boulangerie « O PÉTRIN D'AUDUN » (Audun-le-Tiche).
-- Elle n'a plus de mirabelles a cause des Guepes (quete facultative,
-- GAME_DESIGN.md section 6). Creation originale, meme construction que la
-- Serveuse et le Proprietaire (assets-src/personnages/serveuse/serveuse.lua).
--
--   .\ase.ps1 lua assets-src\personnages\boulangere\boulangere.lua --out assets-src\personnages\boulangere
--   (ECRASE npc_boulangere.pxs : ne plus le relancer apres retouche manuelle)
--
-- Proposition : une boulangere lorraine ronde et joviale, la cinquantaine,
-- foulard rouge a pois blancs noue sur le dessus de la tete (boucles auburn
-- qui depassent), joues rondes et roses ;
-- robe bleu de travail a manches retroussees, grand tablier blanc a bavette ;
-- une baguette doree dans le bras gauche, le poing droit sur la hanche.
-- Attente : elle respire, la baguette suit, et elle rit les yeux plisses
-- une frame sur quatre.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_boulangere.png", 4, 192, 288, 64, 96). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 48) : bas des chaussures ligne 60.
-- Haut de la tete (noeud du foulard) vers la ligne 2 : le « ! » de
-- Npc.ts::NPC_MARKER (47) tombe juste au-dessus, comme pour la Serveuse.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Boulangere : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #a8664f    # peau : ombre profonde",
  "s #cf8c70    # peau : ombre",
  "C #ecb592    # peau : base",
  "L #f8d4b8    # peau : lumiere",
  "1 #e8807a    # joues roses",
  "i #8e3a34    # bouche",
  "B #4a2216    # boucles auburn : ombre profonde",
  "b #6e3420    # boucles : ombre",
  "N #96502e    # boucles : base",
  "n #b8703e    # boucles : lumiere",
  "R #c8433a    # foulard rouge",
  "r #e5675a    # foulard : lumiere",
  "5 #8f2a2a    # foulard : ombre",
  "w #fbfaf5    # tablier blanc, pois, farine",
  "T #cdc8ba    # tablier : ombre",
  "4 #948d7f    # tablier : ombre profonde",
  "V #2e4a6e    # robe bleue : ombre profonde",
  "v #3f6290    # robe : ombre",
  "D #5a80b0    # robe : base",
  "d #84a6cc    # robe : lumiere",
  "k #4a2f22    # chaussures",
  "z #8a5220    # baguette : croute sombre",
  "y #c98a3e    # baguette : croute",
  "Y #e8b86a    # baguette : croute doree",
  "x #f6dea6    # baguette : grigne",
  "",
}, "\n")

local HS = 0.9

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end

  -- ---- chaussures et mollets (fixes)
  T:fill({ ell = { 28.4, 58.6, 3.3, 1.7 } }, "k", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 35.6, 58.6, 3.3, 1.7 } }, "k", { line = "O", t = 2, xf = fix })
  T:fill({ poly = { 27.0,51, 30.6,51, 30.2,57.8, 27.4,57.8 }, sharp = true }, "C", { line = "S", t = 2, xf = fix })
  T:fill({ poly = { 33.4,51, 37.0,51, 36.6,57.8, 33.8,57.8 }, sharp = true }, "s", { line = "S", t = 2, xf = fix })

  -- ---- robe bleue : buste et jupe a mi-mollet (silhouette ronde)
  local dress = T:fill({ 30,27.8, 26.4,28.6, 23.8,30.6, 23.0,34, 23.0,38, 22.4,43, 21.6,48, 21.4,52.2, "c",
    32,53.2, 42.6,52.2, "c", 42.4,48, 41.6,43, 41.0,38, 41.0,34, 40.2,30.6, 37.6,28.6, 34,27.8 }, "D", { line = "V", t = 2 })
  T:fill({ 18, 27, 25.4, 27, 24.0, 54, 18, 54 }, "d", { clip = dress, on = on("D") })
  T:fill({ 38.8, 27, 46, 27, 46, 54, 39.6, 54 }, "v", { clip = dress, on = on("D") })

  -- ---- grand tablier blanc a bavette (bretelles, cordon, poche, farine)
  local bib = T:fill({ poly = { 27.4,30.8, 36.6,30.8, 37.2,38.6, 26.8,38.6 }, sharp = true }, "w", { line = "T", t = 2 })
  local apron = T:fill({ 25.6,37.8, 38.4,37.8, 39.6,44, 40.4,50.4, "c", 32,51.4, 23.6,50.4, "c", 24.4,44 }, "w", { line = "T", t = 2 })
  T:fill({ 35.6, 30, 42, 30, 42, 52, 36.8, 52 }, "T", { clip = apron, on = on("w") })
  T:fill({ 35.6, 30, 42, 30, 42, 40, 36.0, 40 }, "T", { clip = bib, on = on("w") })
  T:stroke({ 27.8, 31.0, 26.4, 28.8 }, 0.9, "w", { line = "T", t = 1 })                 -- bretelles
  T:stroke({ 36.2, 31.0, 37.6, 28.8 }, 0.9, "T", { line = "4", t = 1 })
  T:stroke({ 24.6, 38.4, 39.4, 38.4 }, 0.9, "T", { on = on("wTD") })                    -- cordon
  local pk = T:fill({ poly = { 28.6,42.6, 34.4,42.6, 34.0,46.6, 29.0,46.6 }, sharp = true }, "w", { line = "T", t = 1 })
  T:stroke({ 29.0, 43.4, 34.0, 43.4 }, 0.5, "4", { clip = pk })
  -- farine : traces de mains (beige tres pale) sur le tablier
  T:fill({ ell = { 36.2, 47.6, 1.2, 0.8, -20 } }, "T", { on = on("w") })
  T:fill({ ell = { 27.0, 48.4, 1.0, 0.7, 15 } }, "T", { on = on("w") })

  -- ---- cou
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.0, 29.8,29.0 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,26.6, 29.8,26.6 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 29.4,27.8, 34.6,27.8, 32,30.2 }, sharp = true }, "s", {})

  -- ---- bras droit (cote ombre) : manche retroussee, poing sur la hanche
  T:fill({ ell = { 39.6, 30.8, 3.0, 2.6 } }, "v", { line = "V", t = 2 })
  T:stroke({ 40.4, 32.6, 43.4, 36.2, 41.0, 39.8 }, { 3.0, 2.6 }, "s", { line = "S", t = 2 })
  T:stroke({ 40.8, 32.4, 42.6, 34.6 }, 1.0, "d", { on = on("s") })                      -- revers de manche
  T:fill({ ell = { 40.4, 40.0, 1.8, 1.6 } }, "s", { line = "S", t = 2 })

  -- ---- bras gauche (cote lumiere) : tient la baguette contre elle
  T:fill({ ell = { 24.4, 30.8, 3.0, 2.6 } }, "d", { line = "V", t = 2 })
  T:stroke({ 23.6, 32.6, 22.4, 37.0, 26.0, 39.4 }, { 3.0, 2.6 }, "C", { line = "S", t = 2 })
  T:stroke({ 23.2, 32.4, 22.6, 34.6 }, 1.0, "D", { on = on("C") })
  -- baguette en diagonale (du bas a gauche vers l'epaule), grignes claires
  local bx0, by0, bx1, by1 = 21.0, 46.6 + f.bg, 27.6, 25.4 + f.bg
  local bag = T:stroke({ bx0, by0, bx1, by1 }, 2.8, "y", { line = "z", t = 2 })
  T:stroke({ bx0 - 0.6, by0 - 0.4, bx1 - 0.7, by1 - 0.2 }, 0.9, "Y", { clip = bag, on = on("y") })
  for k = 1, 5 do
    local t = k / 6
    local cx, cy = bx0 + (bx1 - bx0) * t, by0 + (by1 - by0) * t
    T:stroke({ cx - 0.9, cy + 0.6, cx + 0.5, cy - 0.7 }, 0.6, "x", { clip = bag, on = on("yY") })
  end
  T:fill({ ell = { 25.6, 39.8, 1.9, 1.6 } }, "C", { line = "S", t = 2 })               -- main gauche

  -- ---- oreilles, tete ronde (echelle HS)
  T:fill({ ell = { 22.2, 18.8, 1.5, 2.2 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 41.8, 18.8, 1.5, 2.2 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.0,16, 22.8,11, 26.8,7.6, 32,6.8, 37.2,7.6, 41.2,11, 42.0,16, 41.8,21, 39.8,25.0,
    36.4,27.6, 32,28.4, 27.6,27.6, 24.2,25.0, 22.2,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 40.0,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  -- boucles auburn qui depassent du foulard (tempes et front)
  for _, c in ipairs({ { 22.4, 13.6, 2.2, 2.4 }, { 22.0, 17.2, 1.8, 2.0 }, { 41.6, 13.6, 2.2, 2.4 }, { 42.0, 17.2, 1.8, 2.0 } }) do
    T:fill({ ell = c }, "N", H({ line = "B", t = 2 }))
  end
  for _, c in ipairs({ { 25.4, 10.6, 2.6, 1.9, "N" }, { 29.6, 10.0, 2.2, 1.6, "N" }, { 37.8, 10.4, 2.6, 1.9, "b" } }) do
    T:fill({ ell = { c[1], c[2], c[3], c[4] } }, c[5], H({ line = "B", t = 2 }))
  end
  T:stroke({ 21.6, 12.4, 22.6, 14.4 }, 0.8, "n", H({ on = on("N") }))
  T:stroke({ 24.6, 10.0, 26.4, 9.8 }, 0.7, "n", H({ on = on("N") }))
  -- foulard rouge a pois, noue sur le dessus (noeud cote droit)
  local scarf = T:fill({ 21.2,12.6, 21.6,8.6, 24.2,5.2, 28.4,3.4, 32,2.8, 35.6,3.4, 39.8,5.2, 42.4,8.6, 42.8,12.6,
    40.6,10.4, 37.0,9.2, 32,8.8, 27.0,9.2, 23.4,10.4 }, "R", H({ line = "5", t = 2 }))
  T:fill({ 20, 2, 29, 2, 26, 12, 20, 12 }, "r", H({ clip = scarf, on = on("R") }))
  T:fill({ 37.6, 2, 44, 2, 44, 13, 39.4, 13 }, "5", H({ clip = scarf, on = on("R") }))
  for _, d in ipairs({ { 25.6, 6.6 }, { 30.4, 4.6 }, { 34.6, 5.8 }, { 38.8, 7.8 }, { 23.6, 9.6 }, { 29.2, 7.8 }, { 33.8, 8.2 } }) do
    T:fill({ ell = { d[1], d[2], 0.75, 0.75 } }, "w", H({ clip = scarf, on = on("Rr5") }))
  end
  -- noeud : deux petites oreilles de tissu
  T:fill({ ell = { 37.4, 2.6, 2.0, 1.5, -25 } }, "R", H({ line = "5", t = 2 }))
  T:fill({ ell = { 40.6, 3.4, 1.9, 1.4, 20 } }, "R", H({ line = "5", t = 2 }))
  T:fill({ ell = { 36.8, 2.2, 0.7, 0.5 } }, "r", H({ on = on("R") }))

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- visage : yeux ronds (bloc 2x3, reflet 1x1) ou plisses de rire,
  -- sourcils auburn, grosses joues roses, farine sur la joue, sourire
  T.xf = nil
  local ey = 18 + math.floor(f.dy + 0.5)
  for _, ex in ipairs({ 27, 35 }) do
    if f.laugh then
      T:stroke({ ex - 0.4, ey + 1.8, ex + 1, ey + 0.6, ex + 2.4, ey + 1.8 }, 0.9, "E", {})
    else
      local eye = T:fill({ ell = { ex + 1, ey + 1.5, 1.05, 1.55 } }, "E", {})
      T:fill({ poly = { ex, ey, ex + 1, ey, ex + 1, ey + 1, ex, ey + 1 }, sharp = true }, "W", { clip = eye })
    end
  end
  T:stroke({ 25.8, ey - 1.6, 27.8, ey - 2.6, 29.6, ey - 2.0 }, 0.8, "b", { on = on("CsL") })
  T:stroke({ 34.4, ey - 2.0, 36.2, ey - 2.6, 38.2, ey - 1.6 }, 0.8, "b", { on = on("CsL") })
  T:fill({ ell = { 25.2, ey + 4.6, 1.8, 1.1 } }, "1", { on = on("CL") })
  T:fill({ ell = { 38.8, ey + 4.6, 1.6, 1.1 } }, "1", { on = on("Cs") })
  T:stroke({ 32.6, ey + 2.4, 33.0, ey + 3.4 }, 0.7, "s", { on = on("C") })
  if f.laugh then
    T:fill({ poly = { 29.4, ey + 5.0, 34.6, ey + 5.0, 33.4, ey + 7.2, 30.6, ey + 7.2 } }, "i", { on = on("Cs1L") })
  else
    T:stroke({ 29.6, ey + 5.0, 31.0, ey + 6.4, 32.2, ey + 6.7, 33.4, ey + 6.4, 34.6, ey + 5.0 }, 0.9, "i", { on = on("Cs1L") })
  end

  return T.cv
end

-- Respiration (la baguette suit) ; frame 3 : elle rit, yeux plisses
local FRAMES = {
  { name = "attente1", dy = 0,    bg = 0,    laugh = false },
  { name = "attente2", dy = -1/3, bg = -1/3, laugh = false },
  { name = "attente3", dy = -2/3, bg = -2/3, laugh = true },
  { name = "attente4", dy = -1/3, bg = -1/3, laugh = false },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_boulangere.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Boulangere (O PETRIN D'AUDUN, Audun-le-Tiche) : attente (respiration, baguette, rire), genere par boulangere.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_boulangere.pxs")

end)
