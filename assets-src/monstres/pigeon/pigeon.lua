-- Pigeon grand-ducal : monstre des paves de Luxembourg-Ville (GAME_DESIGN.md,
-- section 2). Chargeur telegraphie comme la Mouette : il picore en petit
-- cercle, gonfle son jabot (le moteur agrandit la frame 1 de 20 %) puis donne
-- un coup de bec en ligne droite.
--
--   .\ase.ps1 lua assets-src\monstres\pigeon\pigeon.lua --out assets-src\monstres\pigeon
--   (ECRASE monster_pigeon.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (29/09/2026), pas de fiche modele : pigeon biset de
-- ville en version toute ronde, dans la famille de la Mouette. Corps gris-bleu
-- dodu (la teinte du placeholder, #7d8fa6, en base : le test de fumee la
-- compte a l'ecran), jabot bombe en avant, collier irise vert (haut) et violet
-- (bas), aile repliee plus claire a deux barres sombres, queue a bande
-- sombre, pattes roses, bec court sombre a cere blanche, oeil noir brillant
-- cerne d'orange. Air digne et un peu vexe : poitrail en avant, tete haute,
-- petit sourcil incline vers le bec.
--
-- Vue de trois-quarts tournee vers la droite (le moteur fait le miroir).
-- 4 frames (Monster.drawSprite : frameAt(t, 4, 8), 14 images/s en charge ;
-- frame 1 seule a l'arret, donc pendant le telegraphe, agrandie x1,2) :
--   1 debout, poitrail gonfle   2 pas (tete en avant, patte levee)
--   3 picore (bascule, bec au sol)   4 pas (l'autre patte)
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_pigeon.png", 4, 144, 144, 48, 48)). Coordonnees ci-dessous en
-- unites d'affichage (0..48), peintes x3 par px.tracer. Cercle de collision :
-- MONSTER_KINDS.pigeon 20x20, centre 24, rayon 10 : pattes sur la ligne 34.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local LINE = { line = "z", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "z #1d2130    # contour (ardoise tres sombre)",
  "1 #aebdce    # gris-bleu : lumiere",
  "2 #7d8fa6    # gris-bleu : base (couleur du placeholder)",
  "3 #63728b    # gris-bleu : ombre",
  "4 #4b5670    # gris-bleu : ombre profonde",
  "5 #d0d9e3    # aile : lumiere",
  "6 #a9b6c6    # aile : base",
  "7 #2e3346    # barres de l'aile, bande de la queue",
  "G #8fd6a8    # collier vert : reflet",
  "g #45a07c    # collier vert",
  "p #9b74c9    # collier violet",
  "P #6b4c99    # collier violet : ombre",
  "e #ee93ad    # pattes roses",
  "q #bd6784    # pattes : ombre",
  "k #3d4050    # bec",
  "K #eceae2    # cere (bosse blanche du bec)",
  "o #e58a36    # iris orange",
  "",
}, "\n")

local function rot(cx, cy, a)
  local c, s = math.cos(math.rad(a)), math.sin(math.rad(a))
  return function(x, y)
    local dx, dy = x - cx, y - cy
    return cx + dx * c - dy * s, cy + dx * s + dy * c
  end
end

local function buildFrame(f)
  local T = px.tracer(FW, FH, K)
  -- tout le corps bascule autour des pattes (picorage)
  local body = rot(24, 33, f.tilt)
  local function head(x, y)
    local hx, hy = 29, 17
    local r = rot(hx, hy, f.htilt)
    x, y = r(x, y)
    x, y = body(x + f.hx, y + f.hy)
    return x, y
  end

  -- ---- pattes roses (sous le corps) : la patte levee remonte et avance
  local function foot(x, lift, col, sh)
    local y = 34 - lift
    T.xf = nil
    local m = T:fill({ poly = { x - 0.9, 29.5, x + 0.9, 29.5, x + 1.0, y - 1.7, x + 3.0, y - 1.0, x + 2.8, y,
      x - 2.3, y, x - 2.3, y - 1.0, x - 1.0, y - 1.7 }, sharp = true }, col, { line = "z", t = 2 })
    T:stroke({ x - 1.4, y - 1.0, x + 2.0, y - 1.0 }, 0.7, sh, { clip = m, on = on(col) })
    return m
  end
  foot(26.2 + (f.l2 > 0 and 0.8 or 0), f.l2, "q", "q")   -- patte arriere-plan, dans l'ombre
  foot(21.4 + (f.l1 > 0 and 0.8 or 0), f.l1, "e", "q")

  T.xf = body

  -- ---- queue courte en eventail derriere, bande sombre au bout
  local tail = T:fill({ 17.0,23.6, 12.4,25.8, 9.0,27.6, "c", 9.8,30.2, "c", 13.6,30.2, 18.0,29.4 }, "3", LINE)
  T:fill({ 6,26, 11.8,25.6, 12.2,32, 6,32 }, "7", { clip = tail, on = on("3") })
  T:stroke({ 12.8,27.4, 16.8,26.2 }, 0.9, "2", { clip = tail, on = on("3") })

  -- ---- corps : boule dodue, jabot bombe en avant
  T:fill({ 14.2,25.6, 15.6,21.0, 19.6,17.8, 25.0,16.6, 30.0,17.4, 33.4,20.6, 34.4,24.6,
    33.2,28.6, 29.6,31.2, 24.0,32.0, 18.6,31.2, 15.4,28.8 }, "2", LINE)
  -- lumiere sur le jabot (haut-gauche de la bosse) et le dos
  T:fill({ ell = { 28.0, 22.4, 4.4, 3.0, -10 } }, "1", { on = on("2") })
  T:fill({ ell = { 19.4, 20.6, 3.4, 1.7, -24 } }, "1", { on = on("2") })
  -- ombre du ventre (bas-droite)
  T:fill({ 15,28.6, 20,30.0, 26,30.0, 31.4,27.4, 34.6,25.4, 35,34, 14,34 }, "3", { on = on("21") })
  T:fill({ 19,30.8, 25,31.2, 30.6,29.4, 33,34, 18,34 }, "4", { on = on("3") })

  -- ---- aile repliee, plus claire, deux barres sombres a l'arriere
  local wing = T:fill({ 14.6,22.8, 17.8,20.4, 22.2,20.0, 25.6,21.8, 26.2,25.0, 23.8,27.8, 19.4,29.0, "c",
    13.8,29.2, "c", 12.0,28.6, 13.0,25.8 }, "6", { line = "z", t = 2, lineOuter = true })
  T:stroke({ 16.4,21.6, 20.4,20.9, 24.0,21.8 }, 1.2, "5", { clip = wing, on = on("6") })
  -- barres : courtes, en biais vers l'arriere, dans la moitie arriere de l'aile
  T:stroke({ 18.0,24.0, 17.2,25.6, 16.2,26.6 }, 1.0, "7", { clip = wing, on = on("65") })
  T:stroke({ 21.2,24.6, 20.4,26.4, 19.4,27.4 }, 1.0, "7", { clip = wing, on = on("65") })
  -- remiges plus sombres sur la queue
  T:fill({ 11,27.4, 15.2,27.2, 18.4,28.0, 17,30.4, 11,30.4 }, "3", { clip = wing, on = on("65") })

  -- ---- cou epais + collier irise tout autour (vert en haut, violet en bas)
  T.xf = head
  local neck = T:fill({ 23.0,16.4, 27.0,15.0, 32.0,15.2, 34.6,18.2, 34.4,21.6, 31.4,23.4, 26.4,23.2, 22.4,21.0 }, "2", { line = "z", t = 2, lineOuter = true })
  -- l'irise couvre le devant et le cote du cou ; la nuque reste grise
  local sheen = T:mask({ 26.2,14.6, 35.4,14.6, 35.4,23.6, 29.4,23.4, 26.4,21.4, 25.4,18.0 })
  T:fill({ 22,18.6, 28,18.2, 35,19.0, 35,24, 22,24 }, "p", { clip = sheen, on = on("2") })
  T:fill({ 31.2,19.2, 35,19.2, 35,24, 30.8,24 }, "P", { clip = sheen, on = on("p") })
  T:fill({ 22,14, 35,14, 35,19.0, 28,18.2, 22,18.6 }, "g", { clip = sheen, on = on("2") })
  T:stroke({ 27.6,16.8, 30.0,16.4 }, 0.9, "G", { clip = sheen, on = on("g") })
  T:stroke({ 27.8,19.8, 29.6,19.6 }, 0.9, "G", { clip = sheen, on = on("p") })

  -- ---- tete ronde (un peu grosse : mignon)
  T:fill({ ell = { 29.4, 11.8, 5.6, 5.2 } }, "2", { line = "z", t = 2, lineOuter = true })
  T:fill({ ell = { 28.0, 10.4, 3.6, 2.9 } }, "1", { on = on("2") })
  T:fill({ 24.4,14.4, 29,16.2, 33.6,14.0, 35.4,17, 24,17 }, "3", { on = on("21") })

  -- ---- bec court sombre, cere blanche
  T:fill({ 33.8,11.6, 36.4,12.4, 38.4,13.6, "c", 36.6,14.4, 34.0,14.4 }, "k", { line = "z", t = 1 })
  T:fill({ ell = { 34.8, 11.8, 1.2, 0.8 } }, "K", { line = "z", t = 1 })

  -- ---- oeil : cale sur un bloc de 2x3 pixels d'affichage, fin cerne orange
  -- (position calculee apres la bascule de la tete, puis arrondie a la grille
  -- d'affichage : sinon, reduit a x1, l'oeil se dechire en "+")
  -- sourcil : petit trait incline vers le bec (air digne, un peu vexe)
  T:stroke({ 29.2,7.2, 31.2,7.4, 33.0,8.4 }, 1.0, "4", { on = on("21") })
  local ex, ey = head(31.2, 10.6)
  T.xf = nil
  local bx, by = math.floor(ex - 0.5), math.floor(ey - 1.0)
  T:fill({ ell = { bx + 1.05, by + 1.5, 1.5, 1.95 } }, "o")
  T:fill({ ell = { bx + 1.1, by + 1.5, 1.15, 1.6 } }, "z")
  T:fill({ ell = { bx + 0.5, by + 0.5, 0.6, 0.6 } }, "W")

  T.xf = nil
  return T.cv
end

local FRAMES = {
  { name = "walk1", tilt = 0,  hx = 0,   hy = 0,   htilt = 0,  l1 = 0,   l2 = 0 },
  { name = "walk2", tilt = 2,  hx = 1.4, hy = 0.4, htilt = 0,  l1 = 1.2, l2 = 0 },
  { name = "walk3", tilt = 14, hx = 1.6, hy = 2.4, htilt = 22, l1 = 0,   l2 = 0 },
  { name = "walk4", tilt = 2,  hx = 1.2, hy = 0.4, htilt = 0,  l1 = 0,   l2 = 1.2 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 125, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_pigeon.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Pigeon grand-ducal : marche et picorage (walk), genere par pigeon.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "walk", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_pigeon.pxs")

end)
