-- Droguee : monstre des rues et placettes d'Audun-le-Tiche (GAME_DESIGN.md,
-- section 2, encadre « Les Droguees d'Audun-le-Tiche » ; nom fige).
-- Poursuite simple et lente ; chatouillee, elle a le fou rire et rentre chez
-- elle. Traitement leger, cartoon : la douceur et la lenteur, jamais l'exces.
--
--   .\ase.ps1 lua assets-src\monstres\droguee\droguee.lua --out assets-src\monstres\droguee
--   (ECRASE monster_droguee.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (02/10/2026), pas de fiche modele, d'apres la
-- description de l'utilisateur : « pixel art de femme qui fume du cannabis
-- medicinal, yeux rouges ». Une jeune femme chibi, de face legerement
-- tournee vers la droite (le moteur fait le miroir) : peau claire (#e8dcc0,
-- la teinte du placeholder), longs cheveux auburn ondules, bonnet tricote
-- vert sauge a pompon, petit manteau d'automne moutarde (pas brun comme le
-- placeholder : il disparaissait sur la terre rouge), jean, bottines. Les
-- paupieres a demi baissees laissent voir des yeux rouges (#d62828, celle du
-- placeholder : smoke_audun_soller.mjs la compte a l'ecran), sourire detendu,
-- joues roses. Elle tient une cigarette roulee a hauteur d'epaule ; de
-- petites volutes vertes et roses (#6fcf8a, #e88aa8, celles du placeholder)
-- montent en ondulant, sans contour prune (de la fumee, pas un objet).
--
-- 4 frames de marche lente (Monster.drawSprite : frameAt(t, 4, 8) quand elle
-- bouge, frame 1 a l'arret) : pas gauche, passage, pas droit, passage (le
-- corps monte d'un pixel natif au passage), bras qui balance un peu, volutes
-- qui montent d'un quart de pas par frame (la boucle se referme).
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_droguee.png", 4, 144, 144, 48, 48)). Coordonnees en unites
-- d'affichage (0..48), peintes x3 par px.tracer. Cercle de collision :
-- MONSTER_KINDS.droguee 22x22, centre 24, rayon 11 : semelles sur la ligne 35.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Droguee : palette locale (redefinit des lettres pour CE fichier seulement)",
  "L #f7efdd    # peau : lumiere",
  "C #e8dcc0    # peau : base (couleur du placeholder)",
  "s #cdb994    # peau : ombre",
  "S #a8916c    # peau : ombre profonde",
  "1 #eba29c    # joues",
  "i #8e3f3c    # bouche",
  "R #d62828    # yeux rouges : paupiere basse (couleur du placeholder)",
  "y #f6d4cc    # blanc des yeux, rose",
  "h #4e2418    # cheveux auburn : ombre profonde",
  "H #763a22    # cheveux : ombre",
  "n #a3552e    # cheveux : base",
  "N #c67844    # cheveux : lumiere",
  "g #4f6e45    # bonnet vert sauge : ombre",
  "G #7c9c66    # bonnet : base",
  "k #a6c48c    # bonnet : lumiere",
  "4 #7e521a    # manteau moutarde : ombre profonde",
  "3 #ac7826    # manteau : ombre",
  "2 #d39a3a    # manteau : base",
  "5 #ecc062    # manteau : lumiere",
  "o #5a3420    # boutons",
  "j #2c3552    # jean : ombre",
  "J #44527a    # jean : base",
  "b #3e2419    # bottines",
  "B #6e4330    # bottines : reflet",
  "w #f4f0e6    # cigarette roulee",
  "x #e0582a    # braise",
  "X #ffc04a    # braise : eclat",
  "v #6fcf8a    # volute verte (couleur du placeholder)",
  "V #3f9a64    # volute verte : ombre",
  "q #c6f2d2    # volute verte : lumiere",
  "p #e88aa8    # volute rose (couleur du placeholder)",
  "P #b55a80    # volute rose : ombre",
  "Q #f9d2e0    # volute rose : lumiere",
  "",
}, "\n")

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end      -- haut du corps (rebond de marche)
  local fix = function(x, y) return x, y end
  local T = px.tracer(FW, FH, K, { xf = up })

  -- ---- bottines et jambes (le pied leve monte d'une unite)
  local function leg(x0, x1, lift, shade)
    local col = shade and "j" or "J"
    T:fill({ poly = { x0, 29.0, x1, 29.0, x1 - 0.2, 33.2 - lift, x0 + 0.2, 33.2 - lift }, sharp = true }, col, { line = "j", t = 1, xf = fix })
    local cx = (x0 + x1) / 2 + 0.3
    T:fill({ ell = { cx, 33.9 - lift, 2.5, 1.3 } }, "b", { line = "O", t = 2, xf = fix })
    T:fill({ ell = { cx - 0.8, 33.5 - lift, 0.9, 0.45 } }, "B", { on = on("b"), xf = fix })
  end
  leg(19.8, 23.4, f.liftL, false)
  leg(24.8, 28.4, f.liftR, true)

  -- ---- cheveux du dos (longs, ondules, derriere les epaules)
  T:fill({ 16.6, 14, 15.4, 19, 15.8, 23, 15.0, 26.4, 17.6, 27.2, 19, 25, 29, 25, 30.6, 27.2, 33.2, 26.4,
    32.4, 23, 32.8, 19, 31.6, 14, 24, 9 }, "H", { line = "h", t = 2 })

  -- ---- manteau moutarde (trapeze aux coins arrondis, col, boutons)
  local coat = T:fill({ 18.6, 20.6, 29.4, 20.6, 31.4, 23.4, 32.0, 30.6, "c", 24, 31.2, 16.0, 30.6, "c", 16.6, 23.4 }, "2", { line = "4", t = 2 })
  T:fill({ 15, 20, 20.4, 20, 19.6, 31, 15, 31 }, "5", { clip = coat, on = on("2") })
  T:fill({ 28.6, 20, 33, 20, 33, 31, 28.8, 31 }, "3", { clip = coat, on = on("2") })
  T:stroke({ 24.4, 22.4, 24.6, 30.6 }, 0.8, "3", { clip = coat, on = on("25") })      -- fermeture
  for _, by in ipairs({ 24.2, 27.0 }) do
    T:fill({ ell = { 25.6, by, 0.6, 0.6 } }, "o", { clip = coat })
  end
  -- poches
  T:stroke({ 18.2, 27.4, 21.2, 27.4 }, 0.7, "3", { clip = coat, on = on("25") })
  T:stroke({ 27.6, 27.4, 30.2, 27.4 }, 0.7, "4", { clip = coat, on = on("23") })
  -- col
  T:fill({ 19.4, 20.4, 24.4, 22.8, 22.4, 24.4, 19.0, 22.6 }, "5", { line = "4", t = 1 })
  T:fill({ 28.6, 20.4, 24.4, 22.8, 26.2, 24.4, 29.4, 22.6 }, "3", { line = "4", t = 1 })

  -- ---- bras gauche (cote lumiere) : pend le long du corps, balance un peu
  local ax = f.arm
  T:stroke({ 18.0, 21.4, 16.6 + ax * 0.5, 25.0, 16.6 + ax, 28.0 }, { 3.2, 2.8 }, "2", { line = "4", t = 2 })
  T:stroke({ 17.4, 22.4, 16.4 + ax * 0.5, 25.4 }, 0.8, "5", { on = on("2") })
  T:fill({ ell = { 16.8 + ax, 29.0, 1.5, 1.4 } }, "C", { line = "S", t = 2 })

  -- ---- bras droit replie : la main tient la cigarette a hauteur d'epaule
  T:stroke({ 30.0, 21.6, 32.4, 25.6, 33.4, 24.0, 33.0, 22.6 }, { 3.2, 2.8 }, "3", { line = "4", t = 2 })
  T:stroke({ 30.8, 22.6, 32.2, 24.6 }, 0.8, "2", { on = on("3") })
  -- cigarette roulee (un peu conique) et sa braise
  T:stroke({ 33.6, 21.4, 36.6, 19.2 }, { 1.1, 1.4 }, "w", { line = "S", t = 1 })
  T:fill({ ell = { 36.8, 19.0, 0.9, 0.9 } }, "x", {})
  T:fill({ poly = { 36.6, 18.4, 37.4, 18.4, 37.4, 19.0, 36.6, 19.0 }, sharp = true }, "X", {})
  T:fill({ ell = { 33.2, 21.8, 1.5, 1.4 } }, "C", { line = "S", t = 2 })     -- main

  -- ---- tete (et cou)
  T:fill({ poly = { 22.6, 19.0, 25.4, 19.0, 25.4, 21.4, 22.6, 21.4 }, sharp = true }, "s", { line = "S", t = 1 })
  local head = T:fill({ 17.6, 14.6, 18.4, 10.6, 21, 8.4, 24.4, 8.0, 27.8, 8.6, 30.2, 10.8, 30.8, 14.6, 30.0, 17.8,
    27.8, 19.8, 24.4, 20.6, 21.0, 19.8, 18.6, 17.8 }, "C", { line = "S", t = 2 })
  T:fill({ 28.0, 9, 32, 9, 32, 20, 27, 20.6, 29.2, 17.4, 29.6, 13.6 }, "s", { clip = head, on = on("C") })
  T:stroke({ 18.8, 13.6, 19.0, 16.6, 20.4, 18.6 }, 0.8, "L", { clip = head, on = on("C") })

  -- ---- meches de devant : longues, de part et d'autre du visage, sur les epaules
  T:fill({ 18.6, 10.4, 17.0, 13.0, 16.4, 17.0, 16.8, 21.4, 16.0, 24.4, 18.2, 25.0, 18.8, 22.0, 18.8, 17.6, 19.4, 13.6, 20.6, 11.4 }, "n", { line = "h", t = 2 })
  T:fill({ 29.6, 10.4, 31.2, 13.0, 31.8, 17.0, 31.6, 21.4, 32.4, 24.2, 30.2, 24.8, 29.4, 22.0, 29.4, 17.6, 28.8, 13.6, 27.8, 11.4 }, "H", { line = "h", t = 2 })
  T:stroke({ 17.6, 13.4, 17.2, 17.0, 17.4, 20.6 }, 0.8, "N", { on = on("n") })
  -- frange qui depasse sous le bonnet
  T:fill({ 19.0, 11.0, 21.4, 10.6, 24.0, 11.0, 26.6, 10.6, 29.4, 11.0, 29.2, 12.4, 27.4, 12.0, 25.6, 13.0, 23.6, 12.2, 21.6, 13.0, 19.4, 12.6 }, "n", { line = "h", t = 1 })
  T:stroke({ 20.6, 11.6, 23.4, 11.4 }, 0.7, "N", { on = on("n") })

  -- ---- bonnet tricote vert sauge, un peu de travers, pompon
  local hat = T:fill({ 17.4, 11.6, 17.6, 8.4, 19.6, 5.6, 23.6, 4.4, 27.6, 5.0, 30.2, 7.2, 31.0, 10.8, 30.8, 12.0, "c", 24.2, 11.4, 17.6, 12.4, "c" }, "G", { line = "g", t = 2 })
  T:fill({ 16, 9.6, 32, 9.0, 32, 13, 16, 13 }, "g", { clip = hat, on = on("G") })         -- revers
  for i = 0, 6 do
    local xx = 18.6 + i * 2.0
    T:stroke({ xx, 9.8, xx, 12.2 }, 0.7, "G", { clip = hat, on = on("g") })                -- cotes du revers
  end
  T:fill({ ell = { 21.6, 6.8, 2.6, 1.2, -18 } }, "k", { clip = hat, on = on("G") })
  T:fill({ 27, 5, 31, 6, 31, 9.4, 27.4, 9.0 }, "g", { clip = hat, on = on("G") })
  T:fill({ ell = { 24.4, 3.6, 1.9, 1.7 } }, "k", { line = "g", t = 2 })                   -- pompon
  T:fill({ ell = { 23.9, 3.1, 0.7, 0.6 } }, "L", { on = on("k") })

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- visage : paupieres lourdes a demi baissees (cils a plat : en biais,
  -- l'air devenait mechant), dessous de l'oeil en demi-lune rose, pupille
  -- tournee vers la droite, paupiere basse rouge. « Yeux rouges » sans regard
  -- de demon : une pupille noire dans un oeil tout rouge faisait peur, et
  -- des aplats rouges cales sur la grille faisaient du maquillage de clown.
  T.xf = nil
  local ey = 14.4 + math.floor(f.dy + 0.5)
  for _, ex in ipairs({ 19.8, 26.0 }) do
    local w = 3.3
    local half = { ex, ey }
    for k = 0, 10 do
      local a = math.pi * k / 10
      half[#half + 1] = ex + w / 2 - math.cos(a) * w / 2
      half[#half + 1] = ey + math.sin(a) * 1.9
    end
    local eye = T:fill({ poly = half, sharp = true }, "y", {})
    T:fill({ ell = { ex + 2.0, ey + 0.5, 0.8, 0.85 } }, "E", { clip = eye })
    T:stroke({ ex + 0.1, ey + 0.9, ex + 0.6, ey + 1.7, ex + w / 2, ey + 2.1, ex + w - 0.6, ey + 1.7, ex + w - 0.1, ey + 0.9 }, 0.75, "R", {})
    T:stroke({ ex - 0.1, ey + 0.1, ex + w + 0.1, ey + 0.1 }, 0.85, "E", {})
  end
  T:fill({ ell = { 18.6, ey + 4.1, 1.2, 0.7 } }, "1", { on = on("CL") })
  T:fill({ ell = { 30.0, ey + 4.1, 1.0, 0.7 } }, "1", { on = on("Cs") })
  T:stroke({ 23.0, ey + 4.1, 24.4, ey + 4.9, 25.8, ey + 4.6, 26.4, ey + 4.0 }, 0.8, "i", { on = on("CsL") })

  -- ---- volutes : petits nuages bosseles verts et roses qui montent de la
  -- braise en ondulant et grossissent ; cernes de leur propre teinte
  -- sombre, pas de prune (de la fumee, pas un objet), ombre en bas a droite,
  -- pas de reflet rond (avec, ils se lisaient comme des bulles). Une
  -- demi-place par frame, deux places par cycle : les couleurs, qui alternent
  -- d'une volute a l'autre, se retrouvent a la boucle.
  local function path(t)       -- t de 0 (braise) a 1 (haut)
    return 37.6 + math.sin(t * 7.0 + 0.6) * 2.6 + t * 1.8, 17.4 - t * 14.4
  end
  for i = 0, 3 do
    local t = ((i + 2 * f.ph) % 4) / 4
    if t > 0.04 then
      local x, y = path(t)
      local r = 1.0 + t * 1.5
      local pink = (i % 2 == 1)
      local base, dark, light = pink and "p" or "v", pink and "P" or "V", pink and "Q" or "q"
      local m = {}
      for _, b in ipairs({ { 0, 0.1, 1.25, 0.85 }, { -0.4, -0.5, 0.6, 0.6 }, { 0.55, -0.3, 0.55, 0.55 } }) do
        for key in pairs(T:mask({ ell = { x + b[1] * r, y + b[2] * r, b[3] * r + 0.2, b[4] * r + 0.2 } })) do m[key] = true end
      end
      T:paint(m, base, { line = dark, t = 1 })
      T:fill({ ell = { x + 0.35 * r, y + 0.55 * r, 1.0 * r, 0.45 * r } }, dark, { clip = m, on = on(base) })
      if r > 1.5 then T:fill({ ell = { x - 0.55 * r, y - 0.45 * r, 0.35 * r, 0.22 * r, -20 } }, light, { clip = m, on = on(base) }) end
    end
  end
  return T.cv
end

-- liftL / liftR : pied leve ; arm : balancement du bras ; ph : avance des volutes
local FRAMES = {
  { name = "marche1", dy = 0,      liftL = 0,   liftR = 0,   arm = 0.4,  ph = 0 },
  { name = "marche2", dy = -1 / 3, liftL = 0.9, liftR = 0,   arm = 0,    ph = 0.25 },
  { name = "marche3", dy = 0,      liftL = 0,   liftR = 0,   arm = -0.4, ph = 0.5 },
  { name = "marche4", dy = -1 / 3, liftL = 0,   liftR = 0.9, arm = 0,    ph = 0.75 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 125, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_droguee.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Droguee (Audun-le-Tiche) : marche lente, volutes, genere par droguee.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight), semelles ligne 35 (centre 24 + rayon 11).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "marche", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_droguee.pxs")

end)
