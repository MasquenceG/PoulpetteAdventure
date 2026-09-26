-- Mouette : monstre aerien de la facade nord de Normandie (GAME_DESIGN.md,
-- section 2). Vole en cercle sans jamais se poser, se fige et gonfle
-- (telegraphe), puis pique sur Poulpette.
--
--   .\ase.ps1 lua assets-src\monstres\mouette\mouette.lua --out assets-src\monstres\mouette
--   (ECRASE monster_mouette.pxs : ne plus le relancer apres retouche manuelle)
--
-- Premier essai (26/09/2026), creation originale (pas de fiche modele) :
-- goeland de la cote normande en version toute ronde. Tete ronde blanche,
-- petit oeil noir brillant, bec jaune a tache rouge, corps blanc dodu, dos et
-- ailes gris perle (la teinte du placeholder, #c9d6de, en lumiere), bouts
-- d'ailes noirs a "miroirs" blancs, bord de fuite blanc, pattes palmees roses
-- repliees sous le ventre. Vue de face trois-quarts tournee vers la droite
-- (le moteur fait le miroir), ailes deployees de part et d'autre : la
-- silhouette en "M" se lit meme en petit.
--
-- 4 frames de vol (Monster.drawSprite : frameAt(t, 4, 8), 14 images/s en
-- pique ; frame 1 seule a l'arret, donc pendant le telegraphe) :
--   1 plane (ailes en M)  2 ailes hautes  3 mi-course  4 ailes basses
-- Le corps monte quand les ailes battent vers le bas.
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_mouette.png", 4, 144, 144, 48, 48)). Les coordonnees ci-dessous
-- sont en unites d'affichage (0..48), peintes x3 par px.tracer. Cercle de
-- collision : MONSTER_KINDS.mouette 20x20, centre 24, rayon 10 : le corps est
-- centre dessus, les pattes pendantes finissent vers la ligne 34.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local LINE = { line = "z", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "1 #f7f8f3    # plumage blanc : lumiere",
  "2 #e2e8e8    # plumage blanc : base",
  "3 #b9c5cc    # plumage blanc : ombre",
  "4 #8f9daa    # plumage blanc : ombre profonde",
  "5 #d4dfe6    # gris perle : lumiere (bord d'attaque)",
  "6 #a9b8c4    # gris perle : base (dos, ailes)",
  "7 #8595a3    # gris perle : ombre",
  "8 #647483    # gris perle : ombre profonde",
  "9 #26292f    # bouts d'ailes noirs",
  "",
}, "\n")

local function lerp(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t } end
local function norm(x, y) local l = math.sqrt(x * x + y * y); return x / l, y / l end

-- Aile, decrite dans son propre repere (u, v) : u = 0 a l'epaule, 0,45 au
-- poignet, 1 a la pointe, le long de l'axe coude epaule -> poignet -> pointe ;
-- v = distance au bord d'attaque vers le bord de fuite, en "cordes" (chord
-- unites). out = true : le bord de fuite passe de l'autre cote de l'axe (ailes
-- hautes ou basses, vues par la tranche : la surface de l'aile s'ouvre vers
-- l'exterieur). Chaque zone de couleur est un polygone de ce repere.
local UW = 0.45
local function wingMap(S, Wr, Tp, chord, side, out)
  local sgn = side * (out and -1 or 1)
  local function nrm(a, b)
    local dx, dy = norm(b[1] - a[1], b[2] - a[2])
    return -dy * sgn, dx * sgn
  end
  local n1x, n1y = nrm(S, Wr)
  local n2x, n2y = nrm(Wr, Tp)
  return function(u, v)
    local bx, by
    if u <= UW then local p = lerp(S, Wr, u / UW); bx, by = p[1], p[2]
    else local p = lerp(Wr, Tp, (u - UW) / (1 - UW)); bx, by = p[1], p[2] end
    local w = math.max(0, math.min(1, (u - 0.28) / 0.34))
    local nx, ny = norm(n1x * (1 - w) + n2x * w, n1y * (1 - w) + n2y * w)
    return bx + nx * v * chord, by + ny * v * chord
  end
end

local function uvShape(map, list)
  local pts = {}
  local i = 1
  while i <= #list do
    local x, y = map(list[i], list[i + 1])
    pts[#pts + 1] = x; pts[#pts + 1] = y
    i = i + 2
    if list[i] == "c" then pts[#pts + 1] = "c"; i = i + 1 end
  end
  return pts
end

-- silhouette : bord d'attaque bombe au poignet, remiges en doigts au bout
local WING = {
  0.0,-0.10, 0.22,-0.26, 0.45,-0.30, 0.72,-0.18, 1.0,-0.02, "c",
  0.90,0.40, 0.80,0.70, "c", 0.77,0.60, "c", 0.66,0.98,
  0.46,1.08, 0.26,1.06, 0.08,0.92, -0.04,0.55,
}

local function paintWing(T, S, Wr, Tp, chord, side, o)
  local map = wingMap(S, Wr, Tp, chord, side, o.out)
  local base = o.under and "5" or "6"
  local wm = T:fill(uvShape(map, WING), base, LINE)
  local function zone(list, col, onset) T:fill(uvShape(map, list), col, { clip = wm, on = on(onset) }) end
  -- couvertures : bord d'attaque clair
  zone({ 0.04,-0.4, 0.45,-0.5, 0.72,-0.4, 0.70,0.02, 0.45,-0.02, 0.06,0.10 }, o.under and "1" or "5", base)
  -- rangee sombre entre couvertures et remiges secondaires
  zone({ 0.02,0.42, 0.30,0.50, 0.56,0.52, 0.66,0.60, 0.56,0.74, 0.30,0.72, 0.02,0.66 }, o.under and "6" or "7", base)
  -- racine de l'aile dans l'ombre du corps
  zone({ -0.1,-0.6, 0.14,-0.6, 0.16,1.2, -0.1,1.2 }, o.under and "6" or "7", base)
  -- bord de fuite blanc
  zone({ 0.04,0.84, 0.30,0.92, 0.50,0.94, 0.64,0.88, 0.66,1.3, 0.0,1.3 }, "2", "567")
  -- bouts noirs (en biais, les remiges exterieures)
  zone({ 0.68,-0.6, 1.2,-0.6, 1.2,1.4, 0.64,1.4, 0.64,0.5 }, "9", "1234567")
  -- (pas de "miroir" blanc dans le noir : a la taille du jeu, un point blanc
  -- sur fond noir au bout de chaque aile se lisait comme un oeil)
  return wm
end

local function buildFrame(f)
  local T = px.tracer(FW, FH, K)
  local dy = f.dy
  local function P(x, y) return { x, y + dy } end

  -- ---- ailes (derriere le corps)
  local ws = f.wings
  paintWing(T, P(ws.ls[1], ws.ls[2]), P(ws.lw[1], ws.lw[2]), P(ws.lt[1], ws.lt[2]), ws.chord, -1, ws)
  paintWing(T, P(ws.rs[1], ws.rs[2]), P(ws.rw[1], ws.rw[2]), P(ws.rt[1], ws.rt[2]), ws.chord * 1.04, 1, ws)

  T.xf = function(x, y) return x, y + dy end

  -- ---- queue blanche en eventail, derriere le corps (en bas a gauche)
  T:fill({ 18.6,26, 14.2,28.6, 13.6,30.4, "c", 15.6,30.6, 16.4,31.8, "c", 18.6,30.8, 20.8,29.6 }, "2", LINE)
  T:stroke({ 15.2,29.8, 18.4,29.2 }, 0.9, "3", { on = on("2") })

  -- ---- pattes palmees repliees sous le ventre
  local function foot(x, y)
    T:fill({ poly = { x - 1.3, y - 1.4, x + 1.3, y - 1.4, x + 2.1, y + 1.4, x, y + 0.8, x - 2.1, y + 1.4 }, sharp = true }, "e", { line = "z", t = 2 })
    T:stroke({ x - 1.0, y - 0.4, x + 1.0, y - 0.4 }, 0.8, "q", { on = on("e") })
  end
  foot(21.8 + f.feet, 32.6)
  foot(26.4 + f.feet, 32.8)

  -- ---- corps : goutte blanche dodue, de face
  local body = T:fill({ ell = { 24.0, 25.6, 8.2, 6.8, -4 } }, "2", LINE)
  T:fill({ ell = { 22.6, 23.8, 5.8, 4.2, -4 } }, "1", { on = on("2") })
  T:fill({ 17,28.4, 22,30.6, 27,30.6, 31.4,27, 31.8,33, 16,33 }, "3", { on = on("21") })
  T:fill({ 21,30.8, 26,31, 30,29, 31,33, 20,33 }, "4", { on = on("3") })
  -- epaules gris perle : le dos depasse de part et d'autre de la tete
  T:fill({ ell = { 18.8, 22.2, 3.4, 2.4, 20 } }, "6", { on = on("12") })
  T:fill({ ell = { 29.6, 22.0, 3.0, 2.2, -20 } }, "7", { on = on("123") })

  -- ---- tete ronde blanche, tournee vers la droite
  local hy = f.hdy
  local head = T:fill({ ell = { 25.4, 16.4 + hy, 5.8, 5.5 } }, "2", LINE)
  T:fill({ ell = { 24.2, 15.2 + hy, 4.2, 3.7 } }, "1", { on = on("2") })
  T:fill({ 20,20.4 + hy, 25.6,22 + hy, 30.4,18.4 + hy, 31.6,22.4 + hy, 20,22.4 + hy }, "3", { on = on("21") })
  -- cou : ombre sous la tete, sur le corps
  T:stroke({ 20.8,22.2 + hy, 24.4,23.2 + hy, 28.2,22 + hy }, 1.1, "3", { on = on("12") })

  -- ---- bec jaune a tache rouge (crochet au bout)
  T:fill({ 29.8,16.0 + hy, 33.4,16.7 + hy, 35.8,18.1 + hy, "c", 35.0,19.6 + hy, 32.6,20.0 + hy, 29.8,19.8 + hy }, "y", { line = "z", t = 2 })
  T:stroke({ 30.6,18.8 + hy, 33.8,18.7 + hy }, 0.9, "v", { on = on("y") })
  T:fill({ ell = { 33.4, 19.3 + hy, 0.95, 0.75 } }, "R", { on = on("yvz") })
  -- oeil : petit, noir, brillant, un peu en avant sur la tete
  -- Reflet cale sur un pixel d'affichage entier (3x3 natifs) : il survit a
  -- la reduction plus-proche-voisin (METIER.md, "detail fin").
  -- L'oeil couvre exactement un bloc de 2x3 pixels d'affichage, le reflet
  -- celui du haut a gauche.
  local r0 = math.floor(14.2 + hy + dy) - dy
  T:fill({ ell = { 27.9, r0 + 1.5, 1.25, 1.8 } }, "z")
  T:fill({ ell = { 27.6, r0 + 0.6, 0.6, 0.6 } }, "W")

  return T.cv
end

-- ------------------------------------------------------------- frames de vol
-- ailes : lw/lt = poignet/pointe gauches, rw/rt = droits (jamais un miroir
-- strict : l'aile droite, cote spectateur, est un peu plus longue).
local FRAMES = {
  { name = "fly1", dy = 0, hdy = 0, feet = 0,
    wings = { ls = { 18.4, 21.2 }, lw = { 11.0, 16.8 }, lt = { 3.4, 20.4 },
              rs = { 29.4, 21.0 }, rw = { 36.8, 16.4 }, rt = { 44.6, 20.0 }, chord = 5.2 } },
  { name = "fly2", dy = 0.6, hdy = 0.3, feet = 0,
    wings = { ls = { 19.0, 20.6 }, lw = { 14.0, 11.6 }, lt = { 10.4, 3.4 },
              rs = { 29.0, 20.4 }, rw = { 34.2, 11.2 }, rt = { 38.8, 3.0 }, chord = 4.6, out = true, under = true } },
  { name = "fly3", dy = 0, hdy = 0, feet = -0.2,
    wings = { ls = { 18.4, 21.6 }, lw = { 11.0, 19.6 }, lt = { 3.4, 24.0 },
              rs = { 29.4, 21.4 }, rw = { 36.8, 19.2 }, rt = { 44.6, 23.6 }, chord = 5.0 } },
  { name = "fly4", dy = -1.2, hdy = -0.2, feet = -0.4,
    wings = { ls = { 18.6, 22.2 }, lw = { 12.8, 26.2 }, lt = { 8.0, 34.2 },
              rs = { 29.4, 22.0 }, rw = { 35.4, 25.8 }, rt = { 40.2, 34.2 }, chord = 4.6, out = true } },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 125, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_mouette.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Mouette : vol (fly), genere par mouette.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "fly", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_mouette.pxs")

end)
