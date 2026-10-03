-- Touriste : monstre de la promenade pavee de Port de Soller (GAME_DESIGN.md,
-- section 2). Chargeur telegraphie : il se promene, leve son appareil (le
-- moteur agrandit la frame 1 de 20 % pendant le telegraphe), puis fonce pour
-- le selfie avec la « petite pieuvre mignonne » : calin-photo, jamais
-- mechant. Chatouille, il eclate de rire et repart bronzer.
--
--   .\ase.ps1 lua assets-src\monstres\touriste\touriste.lua --out assets-src\monstres\touriste
--   (ECRASE monster_touriste.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (02/10/2026), pas de fiche modele. Un touriste chibi
-- ravi, de face legerement tourne vers la droite (le moteur fait le
-- miroir) : grand chapeau de paille (#e8cf7a, la teinte du placeholder) a
-- ruban corail, coup de soleil sur le nez et les joues, yeux plisses de
-- bonheur, grand sourire bouche fermee ; chemise hawaienne bleu ciel
-- (#7fb4d9, celle du placeholder) a fleurs blanches, petit ventre ;
-- appareil photo en bandouliere (boitier sombre, objectif qui brille, flash) ;
-- bermuda corail, chaussettes blanches dans des sandales.
--
-- 4 frames de marche (Monster.drawSprite : frameAt(t, 4, 8), 14 images/s
-- pendant la ruee ; frame 1 a l'arret, donc au telegraphe) : pas gauche,
-- passage, pas droit, passage ; le corps rebondit, les bras balancent a
-- l'oppose des pieds, l'appareil ballotte sur le ventre.
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_touriste.png", 4, 144, 144, 48, 48)). Coordonnees en unites
-- d'affichage (0..48), peintes x3 par px.tracer. Cercle de collision :
-- MONSTER_KINDS.touriste 22x26, rayon max/2 = 13 autour du centre 24 :
-- semelles sur la ligne 37.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Touriste : palette locale (redefinit des lettres pour CE fichier seulement)",
  "L #fcd6bc    # peau : lumiere",
  "C #f2b08e    # peau : base",
  "s #d98a6c    # peau : ombre",
  "S #b46450    # peau : ombre profonde",
  "1 #e8665a    # coup de soleil (nez, joues)",
  "i #8e3f3c    # bouche",
  "a #8a6446    # cheveux (tempes)",
  "5 #f8e8b0    # chapeau de paille : lumiere",
  "4 #e8cf7a    # chapeau : base (couleur du placeholder)",
  "3 #c9a95a    # chapeau : ombre",
  "2 #977636    # chapeau : ombre profonde, tressage",
  "r #e0604a    # ruban corail",
  "b #c4e2f4    # chemise bleu ciel : lumiere",
  "B #7fb4d9    # chemise : base (couleur du placeholder)",
  "c #5b8fbc    # chemise : ombre",
  "d #3f6c96    # chemise : ombre profonde",
  "f #fbf7ec    # fleurs de la chemise",
  "F #ffd24a    # coeur des fleurs",
  "k #f49a76    # bermuda corail : lumiere",
  "K #e0704a    # bermuda : base",
  "j #b4523a    # bermuda : ombre",
  "u #f6f6f0    # chaussettes blanches",
  "U #cdd0d6    # chaussettes : ombre",
  "n #6e4229    # sandales",
  "N #a5703f    # sandales : reflet",
  "h #6a3a2a    # sangle de l'appareil",
  "g #2e2f36    # appareil photo : boitier",
  "G #545764    # boitier : lumiere",
  "m #a7adb5    # objectif : bague metal",
  "l #3f7fc4    # objectif : verre",
  "",
}, "\n")

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end      -- haut du corps (rebond)
  local fix = function(x, y) return x, y end
  local T = px.tracer(FW, FH, K, { xf = up })

  -- ---- sandales, chaussettes blanches, mollets (le pied leve monte)
  local function leg(cx, lift, shade)
    T:fill({ poly = { cx - 1.5, 30.4, cx + 1.5, 30.4, cx + 1.4, 33.4 - lift, cx - 1.4, 33.4 - lift }, sharp = true }, shade and "s" or "C", { line = "S", t = 1, xf = fix })
    T:fill({ poly = { cx - 1.6, 33.0 - lift, cx + 1.6, 33.0 - lift, cx + 1.6, 35.8 - lift, cx - 1.6, 35.8 - lift }, sharp = true }, shade and "U" or "u", { line = "U", t = 1, xf = fix })
    T:fill({ ell = { cx + 0.3, 36.1 - lift, 2.5, 1.05 } }, "n", { line = "O", t = 2, xf = fix })
    T:fill({ ell = { cx - 0.5, 35.8 - lift, 0.9, 0.4 } }, "N", { on = on("n"), xf = fix })
  end
  leg(20.8, f.liftL, false)
  leg(27.2, f.liftR, true)

  -- ---- bermuda corail
  local sh = T:fill({ poly = { 17.6, 26.4, 30.8, 26.4, 31.4, 31.6, 24.8, 31.6, 24.2, 29.8, 23.6, 31.6, 17.0, 31.6 }, sharp = true }, "K", { line = "j", t = 2 })
  T:fill({ 16, 26, 20, 26, 19.6, 32, 16, 32 }, "k", { clip = sh, on = on("K") })
  T:fill({ 28, 26, 32, 26, 32, 32, 28.4, 32 }, "j", { clip = sh, on = on("K") })

  -- ---- bras (derriere le torse) : manche courte bleue, avant-bras au soleil
  local function arm(x0, y0, x1, y1, shade)
    T:stroke({ x0, y0, (x0 + x1) / 2, (y0 + y1) / 2 + 0.2, x1, y1 }, { 3.0, 2.6 }, shade and "s" or "C", { line = "S", t = 2 })
    T:fill({ ell = { x1, y1 + 0.6, 1.5, 1.4 } }, shade and "s" or "C", { line = "S", t = 2 })
    -- manche courte
    T:stroke({ x0, y0 - 0.4, x0 + (x1 - x0) * 0.35, y0 + (y1 - y0) * 0.35 }, 3.6, shade and "c" or "B", { line = "d", t = 2 })
  end
  arm(18.4, 21.6, 16.4 + f.arm, 27.6, false)
  arm(30.0, 21.6, 32.0 - f.arm, 27.6, true)

  -- ---- chemise hawaienne : torse a petit ventre
  local shirt = T:fill({ 18.6, 20.4, 29.8, 20.4, 31.2, 22.6, 31.8, 25.6, 31.0, 28.0, "c", 24.2, 28.6, 17.4, 28.0, "c", 16.6, 25.6, 17.2, 22.6 }, "B", { line = "d", t = 2 })
  T:fill({ 15, 20, 20.2, 20, 19.4, 29, 15, 29 }, "b", { clip = shirt, on = on("B") })
  T:fill({ 28.4, 20, 33, 20, 33, 29, 28.8, 29 }, "c", { clip = shirt, on = on("B") })
  T:fill({ 18, 27.2, 24.2, 27.6, 30.6, 26.8, 31, 29, 18, 29 }, "c", { clip = shirt, on = on("Bb") })
  -- col ouvert en V (peau), boutonnage
  T:fill({ poly = { 22.2, 20.2, 26.2, 20.2, 24.2, 23.4 }, sharp = true }, "C", { clip = shirt })
  T:stroke({ 24.2, 23.6, 24.2, 27.6 }, 0.6, "c", { clip = shirt, on = on("Bb") })
  -- fleurs blanches a coeur jaune (motif clairseme, pas sur le col)
  local function flower(x, y)
    for _, d in ipairs({ { 0, -0.8 }, { 0.8, 0 }, { 0, 0.8 }, { -0.8, 0 } }) do
      T:fill({ ell = { x + d[1], y + d[2], 0.55, 0.55 } }, "f", { clip = shirt, on = on("Bbc") })
    end
    T:fill({ ell = { x, y, 0.45, 0.45 } }, "F", { clip = shirt, on = on("f") })
  end
  flower(19.8, 22.6 + 0)
  flower(29.0, 23.0)
  flower(21.4, 26.4)
  flower(27.4, 27.2)

  -- ---- sangle en bandouliere et appareil photo qui ballotte
  local cy = 24.6 + f.cam
  T:stroke({ 19.4, 20.6, 23.0, 22.6, 26.6, cy - 1.0 }, 0.8, "h", {})
  T:stroke({ 30.2, 21.0, 30.0, cy - 1.0 }, 0.8, "h", { on = on("Bbcd") })
  local cam = T:fill({ poly = { 25.0, cy - 1.4, 31.4, cy - 1.4, 31.4, cy + 2.4, 25.0, cy + 2.4 }, sharp = true }, "g", { line = "O", t = 2 })
  T:fill({ poly = { 25.6, cy - 2.4, 27.6, cy - 2.4, 27.6, cy - 1.2, 25.6, cy - 1.2 }, sharp = true }, f.flash and "W" or "m", { line = "O", t = 1 })   -- flash
  T:stroke({ 25.6, cy - 0.6, 30.6, cy - 0.6 }, 0.6, "G", { clip = cam, on = on("g") })
  T:fill({ ell = { 28.4, cy + 0.7, 1.7, 1.6 } }, "m", { line = "O", t = 1 })
  T:fill({ ell = { 28.4, cy + 0.7, 1.0, 0.95 } }, "l", {})
  T.xf = nil
  local gx, gy = 27, math.floor(cy + f.dy - 0.6 + 0.5)
  T:fill({ poly = { gx + 0.67, gy + 0.33, gx + 1.33, gy + 0.33, gx + 1.33, gy + 1.0, gx + 0.67, gy + 1.0 }, sharp = true }, "W", { on = on("l") })
  T.xf = up

  -- ---- tete ronde au soleil
  local head = T:fill({ ell = { 24.2, 15.4, 6.0, 5.6 } }, "C", { line = "S", t = 2 })
  T:fill({ 28.0, 10, 31, 10, 31, 21, 25.6, 21.2, 28.6, 18.4, 29.4, 14.6 }, "s", { clip = head, on = on("C") })
  T:stroke({ 18.9, 14.4, 19.2, 17.0, 20.6, 19.0 }, 0.8, "L", { clip = head, on = on("C") })
  -- petites tempes grises sous le chapeau
  T:fill({ ell = { 18.6, 13.6, 1.0, 1.6 } }, "a", { line = "O", t = 1 })
  T:fill({ ell = { 29.8, 13.6, 1.0, 1.6 } }, "a", { line = "O", t = 1 })

  -- ---- chapeau de paille : bord large (ellipse), calotte, ruban corail
  local brim = T:fill({ ell = { 24.2, 10.2, 12.2, 3.1 } }, "4", { line = "2", t = 2 })
  T:fill({ ell = { 21.0, 9.4, 7.4, 1.6 } }, "5", { clip = brim, on = on("4") })
  T:fill({ 26, 10.6, 36.8, 9.4, 37, 14, 26, 14 }, "3", { clip = brim, on = on("45") })
  -- tressage : quelques arcs sur le bord
  for _, xx in ipairs({ 15.4, 19.4, 29.0, 33.0 }) do
    T:stroke({ xx, 9.2, xx + 0.6, 10.6, xx + 0.2, 12.0 }, 0.5, "3", { clip = brim, on = on("45") })
  end
  local crown = T:fill({ 18.8, 9.6, 19.0, 6.6, 20.6, 4.4, 24.2, 3.6, 27.8, 4.4, 29.4, 6.6, 29.6, 9.6, "c", 24.2, 10.4, 18.8, 9.6, "c" }, "4", { line = "2", t = 2 })
  T:fill({ ell = { 22.2, 5.8, 2.2, 1.2, -15 } }, "5", { clip = crown, on = on("4") })
  T:fill({ 26.8, 4, 30, 5, 30, 10, 26.4, 10 }, "3", { clip = crown, on = on("45") })
  T:fill({ 18, 7.6, 30, 7.6, 30, 9.4, 24.2, 9.9, 18, 9.4 }, "r", { clip = crown })
  T:fill({ 27.0, 7.4, 30, 7.4, 30, 10, 27.0, 10 }, "j", { clip = crown, on = on("r") })

  -- ---- contour de silhouette
  T:silhouette("O", 2)

  -- ---- visage (cale sur la grille des unites) : yeux plisses de bonheur
  -- (arcs « ^ ^ »), coup de soleil sur le nez et les joues, grand sourire
  T.xf = nil
  local ey = 15 + math.floor(f.dy + 0.5)
  for _, ex in ipairs({ 20.4, 26.4 }) do
    T:stroke({ ex, ey + 1.4, ex + 0.7, ey + 0.35, ex + 1.5, ey + 0.1, ex + 2.3, ey + 0.35, ex + 3.0, ey + 1.4 }, 0.9, "E", {})
  end
  T:fill({ ell = { 19.6, ey + 3.0, 1.4, 0.8 } }, "1", { on = on("CL") })
  T:fill({ ell = { 29.2, ey + 3.0, 1.2, 0.8 } }, "1", { on = on("Cs") })
  T:fill({ ell = { 25.0, ey + 2.2, 1.0, 0.7 } }, "1", { on = on("Cs") })
  T:stroke({ 22.0, ey + 3.3, 23.4, ey + 4.4, 25.0, ey + 4.7, 26.6, ey + 4.4, 28.0, ey + 3.3 }, 0.9, "i", { on = on("Cs1L") })

  return T.cv
end

-- liftL / liftR : pied leve ; arm : balancement des bras (a l'oppose des
-- pieds) ; cam : l'appareil ballotte ; flash : petit eclat du flash
local FRAMES = {
  { name = "marche1", dy = 0,      liftL = 0,   liftR = 0,   arm = 0,    cam = 0,     flash = true },
  { name = "marche2", dy = -2 / 3, liftL = 1.2, liftR = 0,   arm = -0.8, cam = 0.34,  flash = false },
  { name = "marche3", dy = 0,      liftL = 0,   liftR = 0,   arm = 0,    cam = 0,     flash = false },
  { name = "marche4", dy = -2 / 3, liftL = 0,   liftR = 1.2, arm = 0.8,  cam = 0.34,  flash = false },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 125, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_touriste.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Touriste (Port de Soller) : marche, appareil photo, genere par touriste.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight), semelles ligne 37 (centre 24 + rayon 13).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "marche", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_touriste.pxs")

end)
