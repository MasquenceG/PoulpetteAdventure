-- Meduse : monstre aquatique de la baie de Port de Soller (GAME_DESIGN.md,
-- section 2). Poursuite tres lente, elle ne quitte jamais l'eau ;
-- chatouillee, elle rosit et s'eloigne en flottant.
--
--   .\ase.ps1 lua assets-src\monstres\meduse\meduse.lua --out assets-src\monstres\meduse
--   (ECRASE monster_meduse.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (02/10/2026), pas de fiche modele. Une petite meduse
-- ronde qui affleure, vue de face : ombrelle mauve clair (#c8a8e8, la teinte
-- du placeholder : le test de fumee la compte a l'ecran) a bord festonne,
-- petit visage doux (deux yeux brillants, joues roses, sourire), quatre
-- points clairs sur le dessus. Sous la ligne d'eau (anneau d'ecume autour de
-- l'ombrelle), les bras ondulants mauve pale (#e8d8f5, celle des tentacules
-- du placeholder) sont cernes de bleu d'eau profonde, pas de prune : on les
-- devine sous la surface. Une meduse n'a pas de pinces ni de dents : rien
-- d'inquietant.
--
-- 4 frames de nage (Monster.drawSprite : frameAt(t, 4, 8) quand elle bouge,
-- frame 1 a l'arret) : l'ombrelle se contracte et s'etale (pulsation), les
-- bras ondulent d'un quart de periode par frame, l'anneau d'ecume s'elargit.
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_meduse.png", 4, 144, 144, 48, 48)). Coordonnees en unites
-- d'affichage (0..48), peintes x3 par px.tracer. Cercle de collision :
-- MONSTER_KINDS.meduse 24x24, centre 24, rayon 12 : ligne d'eau (bord de
-- l'ombrelle) vers la ligne 27, bras jusqu'a la ligne 40.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local LINE = { line = "O", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Meduse : palette locale (redefinit des lettres pour CE fichier seulement)",
  "O #2e1c3a    # contour (prune violace)",
  "1 #f3eafc    # ombrelle : lumiere",
  "2 #c8a8e8    # ombrelle : base (couleur du placeholder)",
  "3 #a487cf    # ombrelle : ombre",
  "4 #7b62a8    # ombrelle : ombre profonde, dessous",
  "5 #e8d8f5    # bras : base (couleur des tentacules du placeholder)",
  "6 #b9a6e2    # bras : ombre",
  "7 #f5bfe0    # feston rose du bord",
  "u #1b467e    # contour sous l'eau (bleu profond)",
  "v #3f86cc    # reflet d'eau sur les bras",
  "f #dff1ff    # ecume",
  "g #8cc4ee    # ecume : ombre",
  "e #f08cbe    # joues roses",
  "",
}, "\n")

local CX = 24

local function buildFrame(f)
  local T = px.tracer(FW, FH, K)
  local dy = f.dy
  local WL = 26.6 + dy           -- ligne d'eau (bas de l'ombrelle)

  -- ---- bras sous l'eau : rubans ondulants, contour bleu profond
  local function arm(x0, len, amp, ph, w0, w1)
    local pts = {}
    for i = 0, 6 do
      local t = i / 6
      local y = WL - 1.2 + t * len
      local x = x0 + math.sin(ph + t * 4.2) * amp * (0.3 + t)
      pts[#pts + 1] = x; pts[#pts + 1] = y
    end
    local m = T:stroke(pts, { w0, w1 }, "5", { line = "u", t = 2 })
    return m, pts
  end
  local ph = f.ph
  -- bras du fond (plus courts, dans l'ombre)
  for _, a in ipairs({ { 17.6, 10.6, 1.6, ph + 1.2 }, { 30.4, 10.2, 1.6, ph + 2.6 } }) do
    local m = arm(a[1], a[2], a[3], a[4], 2.2, 1.0)
    T:fill({ poly = { 0, 0, 48, 0, 48, 48, 0, 48 }, sharp = true }, "6", { clip = m, on = on("5") })
  end
  -- bras de devant : deux longs rubans et deux fins filaments
  for _, a in ipairs({ { 21.0, 13.4, 2.0, ph }, { 27.4, 12.8, 2.0, ph + 1.9 } }) do
    local m, pts = arm(a[1], a[2], a[3], a[4], 3.0, 1.4)
    -- ombre a droite du ruban, reflet d'eau en travers
    local sh = {}
    for i = 1, #pts, 2 do sh[#sh + 1] = pts[i] + 0.9; sh[#sh + 1] = pts[i + 1] end
    T:stroke(sh, { 1.4, 0.6 }, "6", { clip = m, on = on("5") })
  end
  for _, a in ipairs({ { 14.6, 9.0, 1.4, ph + 0.6 }, { 33.6, 9.4, 1.4, ph + 3.2 } }) do
    arm(a[1], a[2], a[3], a[4], 1.2, 0.8)
  end
  -- reflets d'eau horizontaux qui traversent les bras (on les voit sous la surface)
  for i, yy in ipairs({ WL + 4.4, WL + 8.6 }) do
    local o = (i == 1) and f.rip or -f.rip
    T:stroke({ 15 + o, yy, 33 + o, yy }, 0.7, "v", { on = on("56") })
  end

  -- ---- anneau d'ecume autour de l'ombrelle, sur la ligne d'eau
  local rr = f.ring
  local ring = T:mask({ ell = { CX, WL + 0.6, 15.6 + rr, 4.4 + rr * 0.35 } })
  local hole = T:mask({ ell = { CX, WL + 0.6, 14.0 + rr, 3.1 + rr * 0.35 } })
  for key in pairs(hole) do ring[key] = nil end
  -- l'ecume ne passe que devant l'eau et les bras, en tirets
  local ringOk = {}
  for key in pairs(ring) do
    local x = (key % FW) / K
    if math.floor((x + f.dash) / 3.4) % 4 ~= 0 then ringOk[key] = true end
  end
  local p = T.cv.p
  for key in pairs(ringOk) do
    if p[key] == nil or p[key] == "5" or p[key] == "6" or p[key] == "u" or p[key] == "v" then
      local y = key // FW
      p[key] = (y / K > WL + 0.8) and "g" or "f"
    end
  end

  -- ---- ombrelle : dome aplati, bord festonne
  local rx, ryt, ryb = f.rx, f.ry, 2.2
  local top = WL - ryt
  local pts = {}
  -- dessus (demi-ellipse), de gauche a droite
  for i = 0, 16 do
    local a = math.pi + math.pi * i / 16
    pts[#pts + 1] = CX + math.cos(a) * rx
    pts[#pts + 1] = WL - 1.6 + math.sin(a) * (ryt - 1.6)
  end
  -- bord festonne, de droite a gauche : 5 festons
  local nf = 5
  for i = nf, 1, -1 do
    local xa = CX - rx + (2 * rx) * i / nf
    local xm = CX - rx + (2 * rx) * (i - 0.5) / nf
    pts[#pts + 1] = xa; pts[#pts + 1] = WL - 1.0; pts[#pts + 1] = "c"
    pts[#pts + 1] = xm; pts[#pts + 1] = WL + 0.9
  end
  pts[#pts + 1] = CX - rx; pts[#pts + 1] = WL - 1.0; pts[#pts + 1] = "c"
  local bell = T:fill(pts, "2", LINE)
  -- dessous de l'ombrelle (sombre) le long du bord, puis feston rose
  T:fill({ poly = { 0, WL - 2.2, 48, WL - 2.2, 48, 48, 0, 48 }, sharp = true }, "4", { clip = bell, on = on("2") })
  T:stroke({ CX - rx + 1.2, WL - 3.4, CX, WL - 3.0, CX + rx - 1.2, WL - 3.4 }, 0.9, "7", { clip = bell, on = on("2") })
  -- lumiere en haut a gauche, ombre a droite
  T:fill({ ell = { CX - 3.6, top + 4.2, rx * 0.52, ryt * 0.36, -12 } }, "1", { clip = bell, on = on("2") })
  T:fill({ CX + rx * 0.45, top, CX + rx + 2, top, CX + rx + 2, WL - 2.4, CX + 2, WL - 2.4, CX + rx * 0.62, WL - 5.8 }, "3", { clip = bell, on = on("2") })
  T:fill({ CX + rx * 0.78, top + 2, CX + rx + 2, top + 2, CX + rx + 2, WL - 2.8, CX + rx * 0.7, WL - 2.8 }, "4", { clip = bell, on = on("3") })
  -- quatre points clairs sur le dessus (comme une meduse lune)
  T:fill({ ell = { CX - 6.4, top + 5.8, 1.1, 0.8 } }, "1", { clip = bell, on = on("23") })
  T:fill({ ell = { CX + 1.0, top + 2.6, 1.0, 0.7 } }, "1", { clip = bell, on = on("23") })
  T:fill({ ell = { CX + 7.0, top + 5.0, 0.9, 0.7 } }, "2", { clip = bell, on = on("3") })

  -- ---- visage doux : yeux cales sur la grille (bloc 2x3, reflet 1x1)
  T.xf = nil
  local ey = math.floor(WL - 9.6 + 0.5)
  for _, ex in ipairs({ 19, 27 }) do
    local eye = T:fill({ ell = { ex + 1, ey + 1.5, 1.05, 1.55 } }, "E")
    T:fill({ poly = { ex, ey, ex + 1, ey, ex + 1, ey + 1, ex, ey + 1 }, sharp = true }, "W", { clip = eye })
  end
  T:fill({ ell = { 17.6, ey + 4.0, 1.6, 0.8 } }, "e", { on = on("123") })
  T:fill({ ell = { 30.4, ey + 4.0, 1.6, 0.8 } }, "e", { on = on("123") })
  T:stroke({ 22.6, ey + 3.6, 23.4, ey + 4.4, 24.6, ey + 4.4, 25.4, ey + 3.6 }, 0.8, "O", { on = on("123") })

  return T.cv
end

-- rx / ry : demi-largeur et hauteur de l'ombrelle (pulsation) ; ph : phase
-- des bras ; ring : elargissement de l'anneau d'ecume ; dash : decalage des
-- tirets ; rip : decalage des reflets
local FRAMES = {
  { name = "nage1", dy = 0,      rx = 13.8, ry = 14.0, ph = 0,             ring = 0,   dash = 0,   rip = 0 },
  { name = "nage2", dy = -1 / 3, rx = 12.8, ry = 14.8, ph = math.pi / 2,   ring = 0.6, dash = 1.7, rip = 1 },
  { name = "nage3", dy = -2 / 3, rx = 13.6, ry = 14.2, ph = math.pi,       ring = 1.2, dash = 3.4, rip = 2 },
  { name = "nage4", dy = -1 / 3, rx = 14.6, ry = 13.4, ph = math.pi * 1.5, ring = 1.8, dash = 5.1, rip = 1 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 125, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_meduse.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Meduse (Port de Soller) : nage, genere par meduse.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight), ligne d'eau vers la ligne 27 (centre 24 + rayon 12 : bas des bras).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "nage", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_meduse.pxs")

end)
