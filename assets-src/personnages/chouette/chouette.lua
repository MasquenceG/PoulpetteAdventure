-- Petite chouette qui chante : chouette rose du jardin de l'ile du Dodo.
--
--   .\ase.ps1 lua assets-src\personnages\chouette\chouette.lua --out assets-src\personnages\chouette
--   (ECRASE npc_chouette.pxs : ne plus le relancer apres retouche manuelle)
--
-- QUATRIEME essai (25/09/2026). Le 3e essai avait la bonne resolution mais
-- ne ressemblait pas a la fiche. Cette version DECALQUE la fiche modele
-- stricte : le PNG IA d'origine (reference/npc_chouette_ia.png, git 96a0728,
-- frames de 106x106, design "Petite chouette qui chante 2"). Chaque zone
-- (corps et aigrettes, ailes a bout sombre, disques creme du visage, grands
-- yeux bleu nuit a paupiere rose, bec jaune ouvert, ventre rose clair,
-- pattes orange, notes de musique) a ete relevee a la main sur la carte de
-- pixels de la fiche (coordonnees 0..106) puis est peinte ici a 192x192
-- avec px.tracer. Aucun pixel de la fiche n'est copie.
--
-- Cadre NATIF 192x192, affiche 64x64 unites (Sprites.ts :
-- S("npc_chouette.png", 4, 192, 192, 64, 64)), meme placement que la fiche.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 192
local K = FW / 106
local LINE = { line = "7", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

-- balancement autour des pattes + petit rebond
local function sway(deg, dy)
  local a = math.rad(deg)
  return function(x, y)
    local cx, cy = 50, 68
    local dx, ddy = x - cx, y - cy
    return cx + dx * math.cos(a) - ddy * math.sin(a), cy + dx * math.sin(a) + ddy * math.cos(a) + dy
  end
end

local function buildFrame(deg, dy, mouth, nx, ny)
  local base = sway(deg, dy)
  local T = px.tracer(FW, FH, K, { xf = base })

  -- ---- pattes (sous le corps)
  local feetXf = function(x, y) return x, y end
  T:fill({ 38.5,63.6, 45.5,63.6, 47.8,65.4, 47.6,67.3, 45.6,68.9, 38,68.9, 37.4,66.5 }, "J", { line = "7", t = 2, xf = feetXf })
  T:stroke({ 40.8,66.3, 40.6,69 }, 0.9, "7", { xf = feetXf })
  T:stroke({ 43.8,66.8, 43.8,69 }, 0.9, "7", { xf = feetXf })
  for _, c in ipairs({ { 40, 65.3 }, { 42.4, 65.3 }, { 45.2, 65.6 } }) do
    T:fill({ ell = { c[1], c[2], 0.8, 0.6 } }, "y", { on = on("J"), xf = feetXf })
  end
  T:fill({ 53.4,64.3, 61.8,64.3, 63.6,65.9, 63.4,67.8, 61.2,68.9, 56.2,69.6, 53.8,67.6 }, "J", { line = "7", t = 2, xf = feetXf })
  T:stroke({ 57.5,66.8, 57.3,69.3 }, 0.9, "7", { xf = feetXf })
  T:stroke({ 60.6,66.5, 60.8,68.8 }, 0.9, "7", { xf = feetXf })
  for _, c in ipairs({ { 56, 65.9 }, { 59, 66.2 }, { 59.8, 67.3 } }) do
    T:fill({ ell = { c[1], c[2], 0.8, 0.6 } }, "y", { on = on("J"), xf = feetXf })
  end

  -- ---- corps + aigrettes
  T:fill({ 32.6,11.2, "c", 35.6,12.6, 38.2,14.6, 40.6,16.3, 44,15.2, 51,14.9, 58,15.2, 60.2,16.8, 63.4,16.3,
    66.4,13.6, 68.4,11.6, "c", 69.8,14.8, 69.5,18.6, 67.9,21.3, "c", 69.6,24.2, 70.6,28.4, 71.7,32.5, 72,37,
    72.1,42, 72,48, 71.5,54, 69,57.4, 66,59.2, 63,61.6, 59.5,63.6, 52,64.4, 44,64.1, 38.6,63.8, 35.4,62,
    32.8,59.4, 30.4,56.2, 29.2,51.5, 28.9,46, 29.3,40, 30,34, 30.8,28.4, 32.3,24.2, 34,21.4, 36.3,19.8, "c",
    34,18.2, 32.6,16 }, "K", LINE)
  -- liseré sombre a gauche (aigrette comprise) et a droite
  T:fill({ 30,10, 33.4,12, 33.8,16, 35.4,18.6, 34.4,20.6, 33,23.5, 31.9,29, 31.5,36, 31.5,44, 31.6,50, 29,52, 27,20 }, "P", { on = on("K") })
  T:fill({ 64,17.5, 66.6,14.4, 67.4,16, 66,19 }, "p", { on = on("K") })
  T:fill({ 67.2,12, 69.6,11, 69.6,15, 67.6,14.6 }, "9", { on = on("K") })
  T:fill({ 66.8,40, 73,40, 73,52, 67.2,50, 66.6,46 }, "P", { on = on("K") })
  -- croissant d'ombre en bas
  T:fill({ 30,48, 32.6,52, 35,56, 39,59.6, 46,61.6, 53,62.4, 60,61.6, 64.5,59.6, 67,57.4, 70,58, 66,66, 28,66 }, "p", { on = on("KP") })
  T:fill({ 30,50, 32.4,53.5, 34.4,57, 33,60, 29,56 }, "P", { on = on("p") })
  -- sourcils : ombre au-dessus des disques
  T:stroke({ 38.4,22.4, 42,22.1, 46,22.1, 49.6,23.2 }, 1.0, "p", { on = on("K") })

  -- ---- ventre
  T:fill({ ell = { 53, 54.2, 11.6, 8.5 } }, "k", { on = on("Kp") })

  -- ---- disques creme du visage
  T:fill({ ell = { 44.2, 32.3, 9.1, 9.4 } }, "F", { on = on("KpP") })
  T:fill({ ell = { 62.6, 32.3, 7.4, 9.3 } }, "F", { on = on("KpP") })
  T:fill({ 38.2,24, 41,22.9, 46,22.8, 44,23.8, 40,24.8 }, "f", { on = on("F") })
  T:fill({ 59.6,23.5, 63,22.9, 66,24.2, 63,24 }, "f", { on = on("F") })
  T:fill({ 38.6,37.5, 41,40.6, 46,41.8, 42,41.8, 37.5,39 }, "f", { on = on("F") })
  T:fill({ 66.6,37, 69.6,36.5, 68.5,40, 64.5,41.8, 67,39.5 }, "f", { on = on("F") })

  -- ---- yeux : grands ovales bleu nuit a fond plat, large paupiere basse
  -- rose, reflet creme carre en haut a gauche
  local eyeL = T:fill({ 37.4,32, 38.4,28.2, 41,26.2, 44,25.7, 47,26.4, 49.5,28.6, 50.6,32, 50.2,35.6, 48.2,37.8,
    44.2,38.6, 40,37.9, 38,35.8 }, "7")
  T:fill({ 39.6,36.2, 44,35.9, 48.6,36.2, 47.6,38.6, 40.4,38.6 }, "P", { clip = eyeL })
  T:fill({ 40.8,28.2, 43.8,28, 44,30.8, 41,31 }, "F", { clip = eyeL })
  T:fill({ ell = { 48.3, 34.6, 0.6, 0.6 } }, "9", { clip = eyeL })
  T:fill({ ell = { 39.6, 34.8, 0.6, 0.6 } }, "9", { clip = eyeL })
  local eyeR = T:fill({ 56.8,32.2, 57.6,28.8, 60,26.8, 63,26.4, 66,27.6, 68.2,30.4, 68.6,33.4, 67.6,36.2, 65.6,37.8,
    63,38.4, 59.8,37.6, 57.6,35.6 }, "7")
  T:fill({ 59.4,36.2, 63,35.9, 66.8,36.2, 65.6,38.4, 60.2,38.4 }, "P", { clip = eyeR })
  T:fill({ 60.6,28.4, 63.6,28.2, 63.8,30.9, 60.8,31.1 }, "F", { clip = eyeR })
  T:fill({ ell = { 58.4, 34.8, 0.6, 0.6 } }, "9", { clip = eyeR })

  -- ---- bec ouvert (qui chante) : bec superieur jaune, gorge prune, bout jaune
  local mo = mouth
  local mouthM = T:fill({ 52.3,37.2, 58.9,37, 59.1,38 + 2 * mo, 57.9,38.6 + 3.8 * mo, 55.2,38.8 + 3.8 * mo,
    53,38.4 + 2.6 * mo, 52.2,37.8 + 1.2 * mo }, "m", LINE)
  T:fill({ 57,37, 60,37, 60,44, 57.2,44 }, "J", { on = on("m") })
  T:fill({ 53.5,37.8 + 3.4 * mo, 57.5,37.8 + 3.4 * mo, 57.3,39.8 + 3.4 * mo, 55.9,41.2 + 3.4 * mo,
    54.6,40.4 + 3.4 * mo, 53.8,39 + 3.4 * mo }, "y", LINE)
  T:fill({ 56.2,37 + 3.4 * mo, 58,37 + 3.4 * mo, 58,42 + 3.4 * mo, 56.2,42 + 3.4 * mo }, "v", { on = on("y") })
  T:fill({ 53.6,32.8, "c", 56.5,32.8, "c", 59,35.8, 59.3,37.9, 56,38.3, 52.4,37.9, 52.3,35.4 }, "y", LINE)
  T:fill({ 56.8,35.6, 60,35.6, 60,39, 55.4,39 }, "v", { on = on("y") })
  T:fill({ ell = { 54.5, 34.9, 0.7, 0.7 } }, "F", { on = on("y") })
  -- ---- aile gauche : rose, bout de plumes sombre
  T:fill({ 29.6,41.8, 27,43.2, 24.8,45, 23,47.6, 22.8,50.5, 21.6,53.4, 21,55, 22.5,56.6, 26,56.7, 30,56.3,
    32.6,55, 34.6,53, 36,51, 37.4,48, 37.7,44.6, 34,42 }, "K", { line = "7", t = 2, lineOuter = true })
  T:stroke({ 37.4,44.4, 36.8,47.5, 35.6,50.6 }, 1.0, "P", { on = on("K") })
  T:stroke({ 29,43.2, 26,45.6, 24.3,48.6, 24,50.5 }, 1.6, "P", { on = on("K") })
  T:fill({ 27,48.6, 29.6,48.2, 31,50, 28,50.4 }, "p", { on = on("K") })
  T:fill({ 19,52, 24.5,50.4, 29,50.6, 33,51, 36,51.2, 34.4,54, 31,57.5, 19,57.5 }, "9", { on = on("KP7p") })
  T:stroke({ 24.8,51.1, 27.5,51, 30,51.4 }, 0.9, "7")
  T:stroke({ 29.6,52.6, 32.4,52.2 }, 0.9, "7")
  T:stroke({ 27.2,55.4, 30.4,55.4 }, 0.9, "7")
  T:stroke({ 30.4,53.6, 31.2,54.6 }, 0.9, "7")

  -- ---- aile droite, collee au flanc
  T:fill({ 67.6,42.8, 70.6,42.6, 73.3,46, 74.2,50, 73.6,54, 72.2,56.6, 70,57.9, 68.2,57, 67.6,52, 67.3,47 }, "K", { line = "7", t = 2, lineOuter = true })
  T:stroke({ 68.8,44, 69,48, 69,52 }, 1.0, "P", { on = on("K") })
  T:stroke({ 68.2,47.8, 68.2,53 }, 0.9, "7")
  T:fill({ 66,49.5, 75,48.5, 75,59, 66,59 }, "9", { on = on("KP") })
  T:fill({ 70.6,47.4, 72.4,47.6, 72.2,50.5, 70.8,50.5 }, "p", { on = on("K9") })
  T:stroke({ 69.4,52.8, 71.4,52.6 }, 0.8, "7")

  -- ---- notes de musique (elles montent d'une frame a l'autre)
  local nt = { xf = function(x, y) return x + nx, y + ny end }
  local function nfill(shape, o2) o2 = o2 or {}; o2.xf = nt.xf; return T:fill(shape, "8", o2) end
  local function nstroke(list, w) return T:stroke(list, w, "8", { xf = nt.xf }) end
  nfill({ ell = { 76.2, 16.4, 1.9, 1.4, -20 } })
  nstroke({ 77.6, 16, 77.8, 9.8 }, 1.3)
  nstroke({ 77.9, 10.2, 80.2, 11.8, 80.9, 14.4 }, 1.3)
  nfill({ ell = { 75.9, 26, 1.8, 1.35, -20 } })
  nfill({ ell = { 80.3, 25, 1.7, 1.3, -20 } })
  nstroke({ 77.4, 25.8, 78.3, 20.4 }, 1.25)
  nstroke({ 81.7, 24.8, 82.4, 19.5 }, 1.25)
  nstroke({ 78.1, 20.7, 82.6, 19.7 }, 1.8)

  return T.cv
end

-- ------------------------------------------------------------- frames
-- Comme la fiche : la chouette se dandine, le bec s'ouvre et se referme a
-- moitie, les notes montent.
local FRAMES = {
  { name = "chante1", deg = 0,    dy = 0,    mouth = 1.0, nx = 0,   ny = 0 },
  { name = "chante2", deg = -2.5, dy = 0.4,  mouth = 0.3, nx = 0.6, ny = -1.2 },
  { name = "chante3", deg = 0,    dy = -0.6, mouth = 1.0, nx = 1.2, ny = -2.6 },
  { name = "chante4", deg = 2.5,  dy = 0.4,  mouth = 0.3, nx = 0.6, ny = -1.2 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 300, layers = { { name = "main", cv = buildFrame(f.deg, f.dy, f.mouth, f.nx, f.ny) } } }
end

px.writePxs(app.params.out .. "/npc_chouette.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Petite chouette qui chante : chant (dandinement, bec, notes), genere par chouette.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 192x192, affiche 64x64 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = "include ../../palette.pxs\n",
  frames = frames,
  tags = { { "chante", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_chouette.pxs")

end)
