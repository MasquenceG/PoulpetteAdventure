-- Guepe de mirabelle : monstre aerien du verger d'Audun-le-Tiche
-- (GAME_DESIGN.md, section 2). Meme grammaire que la Mouette : elle vole en
-- cercle pres de son mirabellier, se fige et gonfle 0,5 s (le moteur agrandit
-- la frame 1 de 20 %), puis pique en ligne droite. Chatouillee, elle
-- s'endort (« Bzzz... zzz... »).
--
--   .\ase.ps1 lua assets-src\monstres\guepe_mirabelle\guepe_mirabelle.lua --out assets-src\monstres\guepe_mirabelle
--   (ECRASE monster_guepe_mirabelle.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (02/10/2026), pas de fiche modele. Une guepe toute ronde
-- et gourmande, de profil tournee vers la droite (le moteur fait le miroir) :
-- grosse tete ronde jaune mirabelle (#e8b92b, la teinte du placeholder : le
-- test de fumee la compte a l'ecran), grand oeil noir brillant, joue rose,
-- petit sourire, deux antennes a boules ; abdomen dodu a rayures brun sombre
-- (#3a2a14, celle du placeholder) et dard minuscule ; deux ailes pales
-- bleutees sur le dos. Elle serre contre elle une mirabelle (orange dore a
-- points rouges) : c'est ce qui la distingue d'une guepe quelconque.
--
-- 4 frames de vol (Monster.drawSprite : frameAt(t, 4, 8), 14 images/s en
-- pique ; frame 1 seule a l'arret, donc au telegraphe, agrandie x1,2) :
--   1 ailes mi-hautes   2 ailes hautes   3 ailes mi-basses   4 ailes basses
-- Le corps flotte d'un pixel natif (monte quand les ailes battent vers le bas).
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_guepe_mirabelle.png", 4, 144, 144, 48, 48)). Coordonnees en
-- unites d'affichage (0..48), peintes x3 par px.tracer. Cercle de collision :
-- MONSTER_KINDS.guepe_mirabelle 20x20, centre 24, rayon 10 : le corps est
-- centre dessus, la mirabelle pend jusqu'a la ligne 35 environ.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local LINE = { line = "O", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Guepe de mirabelle : palette locale (redefinit des lettres pour CE fichier seulement)",
  "1 #f8e08a    # jaune mirabelle : lumiere",
  "2 #e8b92b    # jaune mirabelle : base (couleur du placeholder)",
  "3 #c48f1c    # jaune : ombre",
  "4 #8f6214    # jaune : ombre profonde",
  "5 #3a2a14    # rayures brun sombre (couleur du placeholder)",
  "6 #5e4628    # rayures : reflet",
  "a #eef6fd    # ailes : lumiere",
  "b #cfe1f2    # ailes : base",
  "c #9fbad6    # ailes : nervures, ombre",
  "e #ee8f8f    # joue rose",
  "m #f0a23a    # mirabelle : base",
  "n #fbd26a    # mirabelle : lumiere",
  "o #d26a2a    # mirabelle : ombre",
  "r #c2412e    # mirabelle : points rouges",
  "g #6a8a3a    # queue de la mirabelle",
  "",
}, "\n")

-- aile : ellipse inclinee attachee a l'epaule (sx, sy), longueur L, angle a
-- (degres, 0 = vers la droite, -90 = vers le haut), largeur l
local function wing(T, sx, sy, L, l, a, base, dark)
  local r = math.rad(a)
  local cx, cy = sx + math.cos(r) * L * 0.5, sy + math.sin(r) * L * 0.5
  local m = T:fill({ ell = { cx, cy, L * 0.5, l, a } }, base, LINE)
  -- nervure le long de l'aile, et bord arriere plus sombre
  local ex, ey = sx + math.cos(r) * L * 0.78, sy + math.sin(r) * L * 0.78
  T:stroke({ sx + math.cos(r) * 1.5, sy + math.sin(r) * 1.5, ex, ey }, 0.7, "c", { clip = m })
  if dark then
    local nx, ny = -math.sin(r), math.cos(r)
    T:fill({ ell = { cx + nx * l * 0.75, cy + ny * l * 0.75, L * 0.42, l * 0.45, a } }, "c", { clip = m, on = on("ab") })
  else
    T:fill({ ell = { cx - math.cos(r) * L * 0.1 - math.sin(r) * l * 0.35, cy - math.sin(r) * L * 0.1 + math.cos(r) * l * 0.35 - 0.6, L * 0.3, l * 0.38, a } }, "a", { clip = m, on = on("b") })
  end
  return m
end

local function buildFrame(f)
  local T = px.tracer(FW, FH, K)
  local dy = f.dy
  T.xf = function(x, y) return x, y + dy end

  -- ---- aile du fond (derriere le corps, plus sombre)
  wing(T, 23.0, 17.6, 15.0, 3.4, f.wb, "c", false)

  -- ---- dard minuscule au bout de l'abdomen (sous son contour)
  T:fill({ poly = { 6.6, 30.0, 3.6, 33.4, 8.0, 31.6 }, sharp = true }, "5", { line = "O", t = 1 })
  -- ---- abdomen en goutte (« taille de guepe ») a rayures fines, incline
  -- vers l'arriere-bas, pointe sombre
  local abd = T:fill({ 18.0, 23.4, 15.2, 19.8, 10.4, 19.8, 6.8, 23.4, 5.2, 30.6, "c", 9.6, 31.8, 14.6, 30.6, 17.8, 27.0 }, "2", LINE)
  for _, sx in ipairs({ 9.2, 12.8, 16.2 }) do
    T:stroke({ sx + 2.2, 17.0, sx + 0.4, 24.6, sx - 1.4, 33.0 }, 1.7, "5", { clip = abd })
  end
  T:fill({ 2, 26, 6.8, 26.4, 7.6, 30.4, 6.4, 34, 2, 34 }, "5", { clip = abd })
  -- lumiere en haut a gauche, ombre en bas a droite
  T:fill({ ell = { 11.8, 22.4, 4.4, 1.8, 18 } }, "1", { clip = abd, on = on("2") })
  T:fill({ ell = { 11.6, 22.4, 3.6, 1.3, 18 } }, "6", { clip = abd, on = on("5") })
  T:fill({ 8, 30.4, 13.4, 29.6, 18.6, 26.4, 20, 32, 8, 33 }, "3", { clip = abd, on = on("2") })
  T:fill({ 11, 31.6, 15.6, 30.2, 19, 28.6, 20, 32, 11, 33 }, "4", { clip = abd, on = on("3") })

  -- ---- taille fine et thorax brun entre l'abdomen et la tete
  T:stroke({ 17.0, 25.0, 20.4, 24.2 }, 2.0, "5", { line = "O", t = 2 })
  local tho = T:fill({ ell = { 23.6, 23.6, 4.2, 4.2 } }, "5", LINE)
  T:fill({ ell = { 22.6, 22.2, 2.0, 1.4 } }, "6", { clip = tho, on = on("5") })

  -- ---- pattes : deux pattes serrent la mirabelle, une pend a l'arriere
  T:stroke({ 21.2, 27.4, 20.4, 30.4, 21.4, 32.2 }, 1.0, "5", { line = "O", t = 1 })
  -- mirabelle tenue sous le corps
  local mx, my = 25.8, 31.4 + f.fy
  local fruit = T:fill({ ell = { mx, my, 3.6, 3.4 } }, "m", LINE)
  T:fill({ ell = { mx - 1.1, my - 1.0, 1.5, 1.2 } }, "n", { clip = fruit, on = on("m") })
  T:fill({ mx - 2.4, my + 2.2, mx + 1.2, my + 2.8, mx + 3.2, my + 0.4, mx + 3.6, my + 3.6, mx - 2, my + 3.6 }, "o", { clip = fruit, on = on("m") })
  T:fill({ poly = { mx + 0.6, my + 0.2, mx + 1.4, my + 0.2, mx + 1.4, my + 1.0, mx + 0.6, my + 1.0 }, sharp = true }, "r", { clip = fruit, on = on("mo") })
  T:fill({ poly = { mx - 1.8, my + 1.2, mx - 1.0, my + 1.2, mx - 1.0, my + 2.0, mx - 1.8, my + 2.0 }, sharp = true }, "r", { clip = fruit, on = on("mo") })
  T:stroke({ mx - 0.2, my - 3.0, mx + 0.6, my - 4.4 }, 0.8, "g", { line = "O", t = 1 })
  T:fill({ ell = { mx - 2.6, my - 3.4, 2.0, 1.0, 25 } }, "g", { line = "O", t = 1 })
  -- pattes avant par-dessus la mirabelle
  T:stroke({ 24.2, 27.6, 23.4, 29.6, 23.8, 31.2 }, 1.0, "5", { line = "O", t = 1 })
  T:stroke({ 26.8, 27.2, 28.2, 29.2, 28.4, 30.6 }, 1.0, "5", { line = "O", t = 1 })

  -- ---- tete ronde jaune mirabelle
  local hx, hy = 31.6, 20.6
  local head = T:fill({ ell = { hx, hy, 7.4, 7.0 } }, "2", LINE)
  T:fill({ ell = { hx - 2.4, hy - 2.6, 4.0, 3.0, -15 } }, "1", { clip = head, on = on("2") })
  T:fill({ hx - 6, hy + 4.0, hx, hy + 6.0, hx + 5.4, hy + 3.4, hx + 8, hy + 1, hx + 8, hy + 8, hx - 6, hy + 8 }, "3", { clip = head, on = on("21") })
  T:fill({ hx - 2, hy + 6.2, hx + 4, hy + 5.2, hx + 7, hy + 3.4, hx + 8, hy + 8, hx - 2, hy + 8 }, "4", { clip = head, on = on("3") })

  -- ---- antennes a boules (elles rebondissent avec le vol)
  local ab = f.ant
  T:stroke({ 31.0, 14.4, 30.2, 11.0 + ab, 31.6, 8.4 + ab }, 1.0, "5", { line = "O", t = 1 })
  T:fill({ ell = { 32.0, 8.0 + ab, 1.3, 1.3 } }, "5", { line = "O", t = 1 })
  T:stroke({ 34.4, 14.6, 35.8, 11.4 + ab, 38.0, 9.6 + ab }, 1.0, "5", { line = "O", t = 1 })
  T:fill({ ell = { 38.4, 9.4 + ab, 1.3, 1.3 } }, "5", { line = "O", t = 1 })

  -- ---- aile de devant (sur le dos, par-dessus le thorax)
  wing(T, 24.4, 18.2, 14.0, 3.2, f.wf, "b", false)

  -- ---- visage : grand oeil noir brillant cale sur la grille des unites
  -- (bloc 3x4, reflet 1x1 en haut a gauche), joue rose, petit sourire
  T.xf = nil
  local ey = math.floor(16.6 + dy + 0.5)
  local ex = 33
  local eye = T:fill({ ell = { ex + 1.5, ey + 2, 1.6, 2.05 } }, "E")
  T:fill({ poly = { ex + 0.5, ey + 0.5, ex + 1.5, ey + 0.5, ex + 1.5, ey + 1.5, ex + 0.5, ey + 1.5 }, sharp = true }, "W", { clip = eye })
  T:fill({ ell = { 34.6, ey + 6.2, 1.8, 1.0 } }, "e", { on = on("23") })
  T:stroke({ 36.4, ey + 5.0, 37.4, ey + 5.9, 38.4, ey + 5.4 }, 0.8, "O", { on = on("234e") })

  return T.cv
end

-- wb / wf : angle des ailes du fond / de devant (degres, -90 = vers le haut)
local FRAMES = {
  { name = "vol1", dy = 0,      wb = -128, wf = -112, ant = 0,    fy = 0 },
  { name = "vol2", dy = 1 / 3,  wb = -146, wf = -132, ant = 0.4,  fy = 0 },
  { name = "vol3", dy = 0,      wb = -110, wf = -96,  ant = 0,    fy = 1 / 3 },
  { name = "vol4", dy = -1 / 3, wb = -92,  wf = -76,  ant = -0.4, fy = 1 / 3 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 70, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_guepe_mirabelle.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Guepe de mirabelle (Audun-le-Tiche) : vol, genere par guepe_mirabelle.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight), corps centre sur le cercle (centre 24, rayon 10).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "vol", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_guepe_mirabelle.pxs")

end)
