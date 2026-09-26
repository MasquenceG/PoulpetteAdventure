-- Crabe : monstre chargeur des iles Guilis et Dodo.
--
--   .\ase.ps1 lua assets-src\monstres\crabe\crabe.lua --out assets-src\monstres\crabe
--   (ECRASE monster_crabe.pxs : ne plus le relancer apres retouche manuelle)
--
-- QUATRIEME essai (25/09/2026). Le 3e essai avait la bonne resolution mais
-- ne ressemblait pas a la fiche (petit corps, pinces fines en fourche). Cette
-- version DECALQUE la fiche modele stricte : le PNG IA d'origine
-- (reference/monster_crabe_ia.png, git 96a0728, frames de 117x117, design
-- "Crabe 3") : grosse boule orange a liseré clair en haut a gauche et ombre
-- en bas a droite, deux grosses pinces levees en moufle (un grand doigt
-- exterieur, un petit doigt interieur, encoche entre les deux), une petite
-- pince repliee sur le flanc droit, yeux noirs ronds a reflet en haut a
-- droite, petit sourire, joues orange fonce, six petites pattes segmentees.
-- Chaque zone relevee a la main sur la carte de pixels de la fiche
-- (coordonnees 0..117), peinte a 144x144 avec px.tracer. Aucun pixel de la
-- fiche n'est copie.
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_crabe.png", 4, 144, 144, 48, 48)), meme placement que la fiche :
-- bas des pattes ligne 82/117 = 33,6 unites (MONSTER_KINDS.crabe : 34).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = FW / 117
local LINE = { line = "0", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local function buildFrame(f)
  local bodyXf = function(x, y) return 57 + (x - 57) * f.sx, 74 - (74 - y) * f.sy + f.dy end
  local function clawXf(side)
    return function(x, y) return x + side * f.cspread, y + f.cdy end
  end
  local T = px.tracer(FW, FH, K, { xf = function(x, y) return x, y end })

  -- ---- pattes (derriere le corps), deux segments et une articulation
  local legs = {
    { { 43.6,67.6, 41.4,71.2, 41,74.6, 41.4,77.4 }, 5.0, 75.4 },
    { { 48.6,71.4, 47.4,75.4, 47.4,79.4 }, 5.0, 76.2 },
    { { 52.6,72, 52.6,74.6, 52.3,76 }, 4.6, 75.6 },
    { { 63.4,72, 63.4,74.6, 63.6,76 }, 4.6, 75.6 },
    { { 68.4,71.4, 69,75.4, 68.8,79.4 }, 5.0, 76.2 },
    { { 72.6,67.6, 74.8,71.2, 75.2,74.6, 74.8,77.4 }, 5.0, 75.4 },
  }
  for i, l in ipairs(legs) do
    local lift = (f.legs and f.legs[i]) or 0
    local pts = {}
    for k = 1, #l[1], 2 do pts[#pts + 1] = l[1][k]; pts[#pts + 1] = l[1][k + 1] - lift * ((k - 1) / (#l[1] - 2)) end
    local m = T:stroke(pts, { l[2], l[2] * 0.62 }, "a", { line = "0", t = 1 })
    local x0 = pts[#pts - 1]
    T:stroke({ x0 - 2.2, l[3] - lift * 0.6, x0 + 2.2, l[3] - lift * 0.6 }, 0.9, "0", { clip = m })
    T:stroke({ pts[1] - 0.7, pts[2], pts[#pts - 1] - 0.7, pts[#pts] }, 0.8, "X", { clip = m, on = on("a") })
    T:stroke({ pts[1] + 0.8, pts[2], pts[#pts - 1] + 0.8, pts[#pts] }, 0.8, "A", { clip = m, on = on("a") })
  end

  -- ---- petite pince repliee sur le flanc droit
  T.xf = bodyXf
  local small = T:fill({ 82.4,53.6, 86.6,54.4, 88.2,57.4, 88,61.4, 86.4,64.4, 82.6,66.2, 78.2,65.8, 77.2,60, 78.6,55.2 }, "A", LINE)
  T:fill({ ell = { 83.2, 59, 2.4, 3.8 } }, "a", { on = on("A") })
  T:fill({ ell = { 83.4, 58.4, 1.3, 2.6 } }, "X", { on = on("a") })
  T:fill({ 84,55, 87,56, 87,58, 85,57.4 }, "j", { on = on("Aa") })

  -- ---- bras (poignets) qui relient les pinces au corps
  T.xf = function(x, y) local a, b = clawXf(-1)(x, y); return bodyXf(a, b) end
  T:fill({ 32.5,47, 36.5,46.4, 40,48.4, 41.6,51.4, 39.6,53.2, 36.4,52.6, 33.6,50.4 }, "a", LINE)
  T:stroke({ 34.4,48.6, 37.4,48.8, 39.6,50.4 }, 1.1, "X", { on = on("a") })
  T:stroke({ 35.6,51.6, 38.6,52.2 }, 1.0, "A", { on = on("a") })
  T.xf = function(x, y) local a, b = clawXf(1)(x, y); return bodyXf(a, b) end
  T:fill({ 83.5,47, 79.6,46.4, 76.2,48.4, 74.4,51.4, 76.4,53.2, 79.8,52.6, 82.6,50.4 }, "a", LINE)
  T:stroke({ 81.6,48.4, 78.6,48.6, 76.6,50.2 }, 1.1, "X", { on = on("a") })
  T:stroke({ 80.6,51.6, 77.6,52.2 }, 1.0, "A", { on = on("a") })

  -- ---- corps : boule orange
  T.xf = bodyXf
  local body = T:fill({ ell = { 58, 56.2, 20.2, 18.2 } }, "a", LINE)
  -- zone eclairee (le reste du corps reste dans l'ombre "a", en bas a droite)
  T:fill({ ell = { 56.6, 53.8, 18.6, 15.8 } }, "x", { on = on("a") })
  -- base orange, decalee en bas a droite : il reste un croissant clair en haut a gauche
  T:fill({ ell = { 58.6, 56, 18.1, 15.2 } }, "X", { on = on("x") })
  T:fill({ ell = { 57.6, 55, 18.6, 15.6 } }, "Z", { on = on("x") })
  -- liseré d'ombre profonde en bas
  local inner = T:mask({ ell = { 57.2, 54.6, 19.4, 17.4 } })
  local p = T.cv.p
  for key in pairs(body) do
    if not inner[key] and p[key] == "a" and (key // FW) > 60 * K then p[key] = "A" end
  end
  -- joues, yeux, sourire
  T:fill({ ell = { 46.6, 55.9, 2.3, 1.15 } }, "a", { on = on("XxZ") })
  T:fill({ ell = { 70.6, 55.9, 2.3, 1.15 } }, "a", { on = on("XxZ") })
  local function eye(cx, cy, rx, ry, hx, hy)
    local m = T:fill({ ell = { cx, cy, rx, ry } }, "0")
    if f.lid > 0 then
      local yl = cy - ry + 2 * ry * f.lid
      T:fill({ poly = { cx - rx - 1, cy - ry - 1, cx + rx + 1, cy - ry - 1, cx + rx + 1, yl, cx - rx - 1, yl }, sharp = true }, "X", { clip = m })
      T:stroke({ cx - rx, yl + 0.3, cx, yl - 0.2, cx + rx, yl + 0.3 }, 1.0, "0", { clip = m })
    else
      T:fill({ ell = { hx, hy, 1.2, 0.95 } }, "W", { clip = m })
    end
  end
  eye(50.9, 51.1, 4.0, 3.9, 52.5, 49.5)
  eye(65.8, 51.2, 4.1, 3.9, 67.4, 49.6)
  -- petites ombres au-dessus des yeux (comme la fiche, sans froncer)
  T:stroke({ 46.8,46.8, 48.6,46.2, 50.2,46.4 }, 0.9, "a", { on = on("XZx") })
  T:stroke({ 65.2,46.2, 67,46.2, 68.4,46.9 }, 0.9, "a", { on = on("XZx") })
  T:stroke({ 55.8,53.9, 57.1,55.3, 59.9,55.3, 61.3,53.9 }, 0.95, "0")

  -- ---- grosses pinces levees (moufles : grand doigt exterieur, petit doigt
  -- interieur, encoche entre les deux)
  T.xf = function(x, y) local a, b = clawXf(-1)(x, y); return bodyXf(a, b) end
  local cl = T:fill({ 25.6,29.9, 29.6,30.1, 30.1,33, 30.3,36.9, "c", 31.4,37.3, 32,35.8, 32,33.2, 33.6,32.8, 35.8,33.2,
    37.3,35, 38.5,37.6, 38.7,42, 38.1,45.5, 36.6,47.6, 33.5,48.8, 29,49.2, 26,48.6, 23.8,46.5, 22.4,43, 22.2,38,
    22.9,33.6, 24.2,31 }, "a", LINE)
  T:stroke({ 25.2,32, 24.8,37, 25,42, 26.2,45.4 }, 2.4, "X", { clip = cl, on = on("a") })
  T:stroke({ 26,31.6, 25.6,35 }, 0.9, "x", { clip = cl, on = on("aX") })
  T:stroke({ 34,34.4, 35,36.2 }, 1.1, "X", { clip = cl, on = on("a") })
  T:stroke({ 28.2,31.6, 28.4,36.4, 29.6,38.6, 31,38.8 }, 1.0, "A", { clip = cl, on = on("a") })
  T:stroke({ 36.9,37.4, 37.3,41.6, 36.6,45.6, 34,47.6, 28,48.2, 25.4,47.2 }, 1.4, "A", { clip = cl, on = on("aX") })
  T:stroke({ 32.3,37.3, 33.6,40.6, 35,45.6 }, 0.9, "0", { clip = cl })
  T:stroke({ 29.4,38.4, 31,38.8 }, 0.9, "j", { clip = cl, on = on("aA") })

  T.xf = function(x, y) local a, b = clawXf(1)(x, y); return bodyXf(a, b) end
  local cr = T:fill({ 88.6,29.9, 92.5,30.2, 93.7,33, 94.3,37, 94.4,42, 93.6,44.6, 91.8,46.8, 89.6,48.5, 86,49.2,
    82.5,48.8, 79.4,47.8, 78,45.5, 77.8,41, 78.2,37, 79,34.6, 80.6,32.9, 84.2,32.9, 84.6,35.5, 85.4,37.4,
    86.8,37.4, "c", 87.3,34, 87.6,31.4 }, "a", LINE)
  T:stroke({ 88.8,31.6, 88.6,36, 88.4,40, 86.4,41.6, 84.4,41.4 }, 1.4, "X", { clip = cr, on = on("a") })
  T:stroke({ 79.6,35.6, 79.2,39.4, 79.4,42 }, 1.3, "X", { clip = cr, on = on("a") })
  T:stroke({ 89.6,31.4, 89.6,34.6 }, 0.9, "x", { clip = cr, on = on("aX") })
  T:stroke({ 92.8,33, 93.2,38, 93,43, 91,46.4, 87,48.4, 82.4,48 }, 1.5, "A", { clip = cr, on = on("aX") })
  T:stroke({ 82.2,34.2, 82.6,37.6, 82.6,40 }, 1.0, "A", { clip = cr, on = on("aX") })
  T:stroke({ 85.6,37.6, 83,40.6, 80.4,44.6 }, 0.9, "0", { clip = cr })

  return T.cv
end

-- ------------------------------------------------------------- frames walk
-- Comme la fiche : le crabe se dresse (pinces plus hautes), retombe, puis
-- s'ecrase, pinces ecartees (la fiche plissait les yeux a la 4e frame :
-- retire, a 8-14 images/s ca clignotait en jeu).
local FRAMES = {
  { name = "walk1", sx = 1.0,  sy = 1.0,  dy = 0,    cdy = 0,    cspread = 0,   lid = 0,    legs = {} },
  { name = "walk2", sx = 0.98, sy = 1.02, dy = -1.6, cdy = -3.6, cspread = 0,   lid = 0,    legs = { 1.2, 0, 1.2, 0, 1.2, 0 } },
  { name = "walk3", sx = 1.0,  sy = 1.0,  dy = 0,    cdy = 0,    cspread = 0,   lid = 0,    legs = {} },
  { name = "walk4", sx = 1.05, sy = 0.94, dy = 0,    cdy = 1.8,  cspread = 1.4, lid = 0, legs = { 0, 1.2, 0, 1.2, 0, 1.2 } },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 150, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_crabe.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Crabe : marche (walk), genere par crabe.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = "include ../../palette.pxs\n",
  frames = frames,
  tags = { { "walk", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_crabe.pxs")

end)
