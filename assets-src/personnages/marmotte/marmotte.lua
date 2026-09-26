-- Grosse Marmotte : boulangere ronde de l'ile des Guilis.
--
--   .\ase.ps1 lua assets-src\personnages\marmotte\marmotte.lua --out assets-src\personnages\marmotte
--   (ECRASE npc_marmotte.pxs : ne plus le relancer apres retouche manuelle)
--
-- QUATRIEME essai (25/09/2026). Le 3e essai avait la bonne resolution mais
-- "ce n'est toujours pas ressemblant aux images IA". Cette version DECALQUE
-- la fiche modele stricte : le PNG IA d'origine (reference/npc_marmotte_ia.png,
-- git 96a0728, frames de 106x106). Chaque zone (queue, corps, tablier, bras,
-- rouleau, tete, oreilles, toque, yeux, museau, bouche...) a ete relevee a la
-- main sur la carte de pixels de la fiche, en coordonnees 0..106, puis est
-- peinte ici a la resolution native 240x240 (px.tracer : courbes lisses,
-- aplats de la palette, contours de 2 px natifs). Aucun pixel de la fiche
-- n'est copie : seules ses coordonnees et ses teintes sont reprises.
--
-- Cadre NATIF 240x240, affiche 80x80 unites monde (Sprites.ts :
-- S("npc_marmotte.png", 4, 240, 240, 80, 80)), meme placement que la fiche
-- (106 -> 80) : bas des pieds ligne 68/106 = 51,3 unites (Npc.radius 12,
-- centre 40 -> 52).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 240, 240
local K = FW / 106

-- Deformation d'une frame : ecrasement vertical autour de la ligne des pieds
-- (respiration) ; le rouleau et le bras droit peuvent pivoter un peu.
local function squash(sx, sy)
  return function(x, y) return 50 + (x - 50) * sx, 68 - (68 - y) * sy end
end
local function rotAbout(base, cx, cy, deg)
  local a = math.rad(deg)
  return function(x, y)
    local dx, dy = x - cx, y - cy
    x, y = cx + dx * math.cos(a) - dy * math.sin(a), cy + dx * math.sin(a) + dy * math.cos(a)
    return base(x, y)
  end
end

local LINE = { line = "O", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local function buildFrame(sx, sy, rollDeg)
  local base = squash(sx, sy)
  local T = px.tracer(FW, FH, K, { xf = base })
  local armXf = rotAbout(base, 64, 48, rollDeg)

  -- ---- queue (derriere, a gauche)
  T:fill({ 30.5,50.8, 27,51.2, 25.2,53.2, 25.3,56.3, 27.2,58.5, 30.5,59.3 }, "B", LINE)
  T:fill({ 27,53.5, 28.5,53, 28.8,56.5, 27.4,57.5 }, "b", { on = on("B") })

  -- ---- corps
  local body = T:fill({ 33,39, 30.8,42.5, 29.5,47, 29.3,53, 29.6,58.5, 30.4,61.5, 32.2,64, 35,66.3, 42,67.3,
    52,67.4, 60,66.6, 64.5,64.8, 67.8,62, 70.3,59.8, 72,56.5, 72.1,52, 71,47.5, 68.5,43, 65,40, 58,38.5, 45,38.8 }, "N", LINE)
  -- ombre du flanc gauche et du bas
  T:fill({ 28,48, 31,49, 31.1,55, 31.8,59.5, 34.5,63.2, 40,64.8, 46,65.6, 47,70, 28,70 }, "b", { on = on("N") })
  -- ombre du flanc droit
  T:fill({ 73,54, 70,58.8, 66.5,61, 62.8,62.6, 61,65, 60,70, 74,70 }, "b", { on = on("N") })
  -- ventre creme sous le tablier
  T:fill({ 42.3,61, 50,61.2, 62.8,61, 62.3,63.6, 58.5,65.3, 52.5,66, 46.5,65.6, 43.5,63.8 }, "Q", { on = on("Nb") })
  T:stroke({ 44,62.1, 52,62.4, 61.5,62 }, 1.0, "n", { on = on("Q") })
  T:stroke({ 46.5,65.4, 53,65.9, 58.5,65.2 }, 0.9, "r", { on = on("Q") })
  -- ombre du menton sur le poitrail
  T:fill({ 40,38.5, 63,38.5, 62,41.6, 55,42.8, 50,42.6, 44.5,42 }, "b", { on = on("N") })

  -- ---- pieds
  T:fill({ 34.6,65.2, 40,64.8, 45.2,65.3, 45.6,67.3, 44.3,69.1, 36,69.1, 34.8,67.8 }, "B", LINE)
  T:stroke({ 39.3,67.2, 39.3,69 }, 0.8, "O")
  T:stroke({ 42,67.2, 42,69 }, 0.8, "O")
  T:fill({ 59.6,64.4, 64,63.6, 68.5,63.8, 70.2,65.3, 70.2,68.2, 60,68.2, 59.4,66.5 }, "B", LINE)
  T:stroke({ 64.5,66.3, 64.5,68 }, 0.8, "O")
  T:stroke({ 67.3,66.3, 67.3,68 }, 0.8, "O")
  T:fill({ 36,65.8, 40,65.5, 43,65.8, 40,66.6 }, "b", { on = on("B") })
  T:fill({ 61,64.8, 64,64.4, 67,64.7, 64,65.6 }, "b", { on = on("B") })

  -- ---- tablier : bavette + jupe arrondie
  local apron = T:fill({ 48.3,43, 55,42.8, 62.2,42.9, 62.6,45.5, 61.8,48.5, 61.9,51.2, 63,52.3, 66.3,52.6, 67.5,54.3,
    67.4,57, 66.2,59, 64.5,60.3, 61.5,61.3, 57,61.9, 50,61.9, 46,61.4, 43.3,60.2, 41.4,57.8, 40.5,55,
    40.9,52.7, 43.6,51.8, 44.6,49.5, 44.6,46.5, 45.2,44.2 }, "T", LINE)
  T:fill({ 45.8,44.2, 61.4,44.2, 61,48, 61,51.8, 63,53, 66,53.6, 66.3,56, 64.8,58.4, 61,59.9, 55,60.3,
    48.5,60, 45.2,58.8, 43.4,56.5, 43.2,54, 44.8,52.4, 45.6,49 }, "t", { on = on("T") })
  -- pli sombre du bas
  T:stroke({ 49.5,61.2, 54,61.5, 58,61.2 }, 0.8, "2", { on = on("OT") })
  -- farine
  for _, s in ipairs({ { 50.5, 45.6, "r" }, { 50.6, 49.5, "4" }, { 48.5, 53.5, "4" }, { 48.3, 54.6, "4" },
      { 62.5, 55.5, "1" }, { 49.5, 56.5, "1" }, { 46.6, 57.5, "4" }, { 47.6, 57.4, "4" }, { 62.4, 57.6, "4" },
      { 56, 50.5, "4" }, { 53, 55.8, "4" } }) do
    T:fill({ ell = { s[1], s[2], 0.55, 0.5 } }, s[3], { on = on("tT") })
  end

  -- ---- bras gauche (repose, main sombre sur le bord du tablier)
  T:fill({ 32,40.8, 38.5,40.6, 40.8,42.6, 41.4,45.6, 40.4,47.8, 39,50.2, 37,51.7, 34.3,51.6, 32.4,49.6,
    31.3,46.5, 31.1,43.5 }, "N", LINE)
  T:fill({ 30,46, 33,45.5, 34.5,49.5, 36.5,51.5, 32,52 }, "b", { on = on("N") })
  T:fill({ 38.3,47.6, 42,47.1, 44.9,47.9, 45.5,49.9, 44.4,51.8, 41,52.4, 38.2,51.9, 37.6,49.8 }, "B", LINE)
  -- bretelle gauche
  T:stroke({ 40.2,39.6, 42,42, 44,45 }, 2.3, "t", { line = "O", t = 2 })
  T:stroke({ 39.8,40.5, 41.6,42.8 }, 0.9, "T", { on = on("t") })
  -- bretelle droite
  T:stroke({ 62.2,38.8, 63.6,41.3, 62.8,44 }, 1.9, "T", { line = "O", t = 2 })

  -- ---- bras droit leve, main sombre derriere le rouleau
  local ar = { xf = armXf }
  T:fill({ 62.5,42.5, 66,40.8, 69.5,42, 72.5,45, 73.3,47.8, 71.8,50, 68.5,50.8, 65,50.3, 62.6,47.5 },
    "N", { line = "O", t = 2, xf = armXf })
  T:fill({ 62,47, 66,48.5, 69,50.8, 64,52 }, "b", { on = on("N"), xf = armXf })
  T:fill({ 69.2,41.2, 72.8,40.6, 74.7,42.3, 74.6,46, 73.2,47.7, 69.6,47.3 }, "B", { line = "O", t = 2, xf = armXf })

  -- ---- rouleau a patisserie (diagonale bas-gauche -> haut-droite)
  local p0, p1 = { 63.3, 48.6 }, { 74.2, 33.6 }
  local dx, dy = p1[1] - p0[1], p1[2] - p0[2]
  local L = math.sqrt(dx * dx + dy * dy)
  local ux, uy = dx / L, dy / L          -- le long du rouleau
  local nx, ny = -uy, ux                 -- perpendiculaire (vers la droite/bas)
  local function P(t, s) return p0[1] + ux * t + nx * s, p0[2] + uy * t + ny * s end
  local function quad(t0, t1, s0, s1)
    local a1, a2 = P(t0, s0); local b1, b2 = P(t1, s0); local c1, c2 = P(t1, s1); local d1, d2 = P(t0, s1)
    return { poly = { a1, a2, b1, b2, c1, c2, d1, d2 }, sharp = true }
  end
  -- poignees
  T:stroke({ p0[1] - ux * 0.5, p0[2] - uy * 0.5, p0[1] - ux * 3.8, p0[2] - uy * 3.8 }, 2.5, "r", { line = "O", t = 2, xf = armXf })
  T:stroke({ p1[1] + ux * 0.2, p1[2] + uy * 0.2, p1[1] + ux * 3.4, p1[2] + uy * 3.4 }, 2.6, "r", { line = "O", t = 2, xf = armXf })
  T:fill({ ell = { p1[1] + ux * 3.9, p1[2] + uy * 3.9, 1.7, 1.6 } }, "r", { line = "O", t = 2, xf = armXf })
  T:fill({ ell = { p1[1] + ux * 3.6 - nx * 0.6, p1[2] + uy * 3.6 - ny * 0.6, 0.6, 0.6 } }, "Q", { on = on("r"), xf = armXf })
  T:stroke({ p0[1] - ux * 1.2 - nx * 0.5, p0[2] - uy * 1.2 - ny * 0.5, p0[1] - ux * 3.2 - nx * 0.5, p0[2] - uy * 3.2 - ny * 0.5 }, 0.7, "Q", { on = on("r"), xf = armXf })
  -- cylindre
  T:fill(quad(0, L, -2.7, 2.7), "r", { line = "O", t = 2, xf = armXf })
  T:fill(quad(0, L, -2.6, -1.1), "Q", { on = on("r"), xf = armXf })
  T:fill(quad(0, L, 0.9, 2.6), "5", { on = on("r"), xf = armXf })
  T:fill(quad(0, L, 1.9, 2.6), "N", { on = on("5"), xf = armXf })
  -- doigts de la main droite par-dessus le rouleau
  local function seg(t0, s0, t1, s1)
    local a1, a2 = P(t0, s0)
    local b1, b2 = P(t1, s1)
    return { a1, a2, b1, b2 }
  end
  T:stroke(seg(L * 0.62, 1.4, L * 0.62, 3.3), 1.0, "B", { xf = armXf })
  T:stroke(seg(L * 0.47, 1.6, L * 0.47, 3.3), 1.0, "B", { xf = armXf })

  -- ---- tete : oreilles derriere
  T:fill({ ell = { 34.4, 18.9, 3.9, 3.8 } }, "N", LINE)
  T:fill({ ell = { 34.4, 19.3, 2.1, 1.9 } }, "i", { line = "O", t = 1 })
  T:fill({ ell = { 35, 20.2, 0.8, 0.6 } }, "6", { on = on("i") })
  T:fill({ ell = { 62.2, 13.4, 3.8, 3.6 } }, "N", LINE)
  T:fill({ ell = { 62.0, 14.4, 1.7, 1.4 } }, "i", { line = "O", t = 1 })
  T:fill({ 59,12, 62,10.5, 64,11.5, 61,12.6 }, "b", { on = on("N") })

  local head = T:fill({ 50,13, 57,13.2, 63,14.2, 65.8,16.5, 66.4,19.5, 67.4,22, 69.4,24, 71,27, 71.4,30.5,
    70.8,33.8, 68.8,36.5, 65.5,38.6, 60,40.3, 52,41, 45,40.8, 39.5,40, 35.8,38.8, 33.4,36.8, 31.4,34, 30.3,30.5,
    31,27.3, 33,25, 33.1,21, 33.8,17.5, 36.5,14.8, 43,13.3 }, "N", LINE)
  -- liseres sombres : bord droit, bas du visage, bord gauche
  T:fill({ 66,17, 72,26, 72.2,34, 69.5,37.5, 68.2,36, 69.5,32, 69.4,27.5, 67.2,24, 65,20.5 }, "b", { on = on("N") })
  T:stroke({ 64.8,17, 66,20.5, 68,23.3, 70.2,26.5 }, 0.9, "B", { on = on("N") })
  T:stroke({ 35.2,38.1, 40,39.3, 46,39.6 }, 1.4, "b", { on = on("N") })
  T:stroke({ 55,39.4, 60.5,38.8, 64,37.6 }, 1.4, "b", { on = on("N") })
  T:stroke({ 34.3,22, 34.3,26.5, 32.8,28.5 }, 0.9, "b", { on = on("N") })
  T:fill({ 31,30, 33,31, 34.5,35, 36.5,38, 33,37.5 }, "b", { on = on("N") })

  -- museau creme
  T:fill({ 49,23.2, 53,22.8, 56.6,23.4, 58.6,25.2, 60.2,27.4, 61.6,30, 62,32.6, 61,35.2, 58.4,37, 55,38,
    51.2,38.2, 48.2,37, 46,35, 45,32.4, 45.5,29, 46.5,26, 47.6,24.2 }, "Q", { on = on("Nb") })
  T:fill({ 49,23.2, 51,22.9, 51,24.3, 48.2,25.2 }, "n", { on = on("Q") })

  -- joues
  T:fill({ ell = { 42, 28.3, 2.6, 1.35 } }, "1", { on = on("Nbn") })
  T:fill({ ell = { 63.1, 25.9, 2.2, 1.15 } }, "1", { on = on("Nbn") })

  -- yeux (grands ovales noirs, reflet en haut)
  T:fill({ ell = { 43.7, 23.7, 2.95, 3.15 } }, "E")
  T:fill({ ell = { 44.4, 22.5, 1.45, 0.75 } }, "W", { on = on("E") })
  T:fill({ ell = { 43.3, 23.4, 0.55, 0.65 } }, "W", { on = on("E") })
  T:fill({ ell = { 58.7, 21.8, 2.9, 3.05 } }, "E")
  T:fill({ ell = { 59.3, 20.6, 1.45, 0.75 } }, "W", { on = on("E") })
  T:fill({ ell = { 58.3, 21.5, 0.55, 0.65 } }, "W", { on = on("E") })
  T:fill({ ell = { 60.3, 23.4, 0.6, 0.45 } }, "T", { on = on("E") })

  -- truffe
  T:fill({ ell = { 53.2, 25.7, 3.0, 1.8 } }, "R", LINE)
  T:fill({ ell = { 52.8, 25.1, 1.3, 0.5 } }, "6", { on = on("R") })

  -- bouche ouverte : levre, interieur sombre, dent, langue
  local mouth = T:fill({ 48.6,30.4, 53,30.4, 57.6,30.4, 57.2,32.8, 56,35.6, 53.6,36, 51.6,35.6, 49.8,34.2, 49,32.4 }, "B", LINE)
  T:stroke({ 46.8,28.6, 47.8,30.2, 50,30.9, 53.2,30.6, 56.4,30.9, 58.4,30.2, 59.4,28.6 }, 1.05, "O")
  T:fill({ poly = { 52.3, 30.9, 56, 30.9, 56, 33.2, 52.3, 33.2 }, sharp = true }, "t", { clip = mouth })
  T:stroke({ 52.6,31, 52.6,33 }, 0.8, "2", { clip = mouth })
  T:fill({ ell = { 54.1, 34.3, 2.3, 1.3 } }, "R", { clip = mouth, on = on("B") })
  T:fill({ ell = { 53.4, 34.5, 1.1, 0.6 } }, "i", { on = on("R") })

  -- ---- toque : deux bouffants, bandeau incline
  -- ---- toque : bouffant gauche plus bas, grand bouffant haut, bandeau incline
  -- (un peu agrandie autour du bandeau : la fiche la montre plus haute que le releve)
  T.xf = function(x, y) return base(45 + (x - 45) * 1.06, 15.5 + (y - 15.5) * 1.12) end
  T:fill({ 36.3,16.2, 34.7,14.4, 33.9,11.5, 34.2,8.8, 35.4,7, 37.5,5.9, 40,5.9, 41.1,6.1, "c", 42,4.4, 44.8,3.1,
    48,2.9, 50.3,3.3, 51.2,4.0, "c", 53.5,4.2, 55.4,5.2, 56.2,7, 55.9,9.4, 55.1,10.8, 55.2,12.6, 52.5,13.8,
    48.5,14.8, 44,15.9, 40,16.4 }, "t", LINE)
  -- ombre : moitie basse du bouffant gauche, bandeau a gauche, creux du grand bouffant
  T:fill({ 33,8.6, 35.5,9.2, 37.4,10.4, 41.5,10.3, 43.8,10.9, 44.6,17, 33,17 }, "T", { on = on("t") })
  T:fill({ 43.8,10.2, 47.4,9.9, 47.6,11.4, 44,11.8 }, "T", { on = on("t") })
  T:fill({ 49.2,8.2, 50.8,7.6, 53.8,8.2, 54.6,10.4, 49.4,10.4 }, "T", { on = on("t") })
  T:fill({ 49.8,12.6, 55.5,11.8, 55.5,14.5, 49.8,14.5 }, "T", { on = on("t") })
  -- plis et bord superieur du bandeau
  T:stroke({ 35.4,12.9, 38.5,12.4, 42.5,11.3 }, 0.95, "O")
  T:stroke({ 42.5,11.3, 47.5,10.6, 53,10.3, 55.3,10.5 }, 0.8, "2")
  T:stroke({ 41.3,6.6, 41.9,8.8, 42.8,10.8 }, 0.9, "O")
  T:stroke({ 51,6.2, 51.2,9.8 }, 0.8, "O")
  T:stroke({ 44.5,11.5, 46.2,11.2 }, 0.8, "2")
  T.xf = base
  return T.cv
end

-- ------------------------------------------------------------- frames idle
-- La fiche respire : frames 1 et 3 identiques, 2 et 4 un peu tassees.
local FRAMES = {
  { name = "idle1", sx = 1.0,   sy = 1.0,   roll = 0 },
  { name = "idle2", sx = 1.015, sy = 0.975, roll = -2 },
  { name = "idle3", sx = 1.0,   sy = 1.0,   roll = 0 },
  { name = "idle4", sx = 1.015, sy = 0.975, roll = 2 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 320, layers = { { name = "main", cv = buildFrame(f.sx, f.sy, f.roll) } } }
end

px.writePxs(app.params.out .. "/npc_marmotte.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Grosse Marmotte : idle (respiration), genere par marmotte.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 240x240, affiche 80x80 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = "include ../../palette.pxs\n",
  frames = frames,
  tags = { { "idle", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_marmotte.pxs")

end)
