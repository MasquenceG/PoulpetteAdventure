-- Plant de cassonade : ressource ramassable du jardin de l'ile du Dodo
-- (node_cassonade.png).
--
--   .\ase.ps1 lua assets-src\objets\node_cassonade\node_cassonade.lua --out assets-src\objets\node_cassonade
--   (ECRASE node_cassonade.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre node_cassonade [-Livrer]
--
-- DECALQUE de la fiche modele (METIER.md, « Ressembler a une fiche modele ») :
-- reference/node_cassonade_ia.png = le PNG IA d'origine (git ef3da69, 84x84,
-- jamais retouche). Une touffe de mousse olive en dome, posee au sol ; dessus,
-- un petit plant : quatre boutons roses ronds et mouchetes (clair au centre,
-- rose soutenu au bord bas-droit, reflets blancs), sur des tiges vert olive,
-- et trois grandes feuilles vert tendre a nervure sombre : une en haut a
-- gauche (pointe vers la gauche), une a droite (pointe en bas a droite), une
-- devant (pointe vers le bas). Les feuilles jettent une ombre olive sombre
-- sur la mousse, vers le bas et la droite (lumiere en haut a gauche).
-- Silhouettes, nervures, plages de teinte et reflets sont releves a la main
-- sur la carte de pixels de la fiche (coordonnees 0..84) et peints a la
-- resolution native avec px.tracer ; les mouchetures de la mousse et des
-- boutons sont un bruit deterministe (px.hash, px.vnoise) module par
-- l'eclairage relevé. Aucun pixel de la fiche n'est copie.
--
-- Cadre NATIF 90x90, AFFICHE 30x30 unites monde (Sprites.ts :
-- S("node_cassonade.png", 1, 90, 90, 30, 30)). Le zoom entier du monde
-- (Game.resize) vaut 3 pixels reels par unite sur le telephone vise
-- (412 px CSS de haut, densite 2,625 comme 2) : 1 pixel natif = 1 pixel de
-- l'ecran. Le moteur centre l'image sur la position de la ressource.
--
-- Palette LOCALE (palette partagee pleine, METIER.md) : les 30 teintes de la
-- fiche sont redefinies dans node_cassonade.pxs, apres l'include, sur des
-- lettres qui n'ont ici aucun lien avec leur sens dans palette.pxs.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 90, 90
local K = FW / 84
local T = px.tracer(FW, FH, K)
local P = T.cv.p
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local function fiche(key) return (key % FW + 0.5) / K, (key // FW + 0.5) / K end
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function pick(ramp, L) return ramp[clamp(math.floor(L + 0.5), 1, #ramp)] end

-- teintes relevees sur la fiche (histogramme de ase.ps1 read)
local LOCAL = {
  -- contours et creux sombres
  { "K", "#291b1d" }, { "G", "#2c1c21" }, { "T", "#331c26" }, { "S", "#322925" }, { "Z", "#443533" },
  -- boutons roses, du plus sombre au plus clair
  { "c", "#583746" }, { "b", "#925f75" }, { "d", "#b06b88" }, { "N", "#d1759f" }, { "W", "#dd8bae" },
  { "V", "#e696b7" }, { "L", "#eeabc9" }, { "Y", "#f1d4e0" },
  -- feuilles
  { "O", "#3c4e36" }, { "D", "#4b6646" }, { "a", "#53624b" }, { "H", "#56754b" }, { "M", "#597950" },
  { "A", "#668a4d" }, { "P", "#6a8e50" }, { "Q", "#8cad5b" },
  -- mousse et tiges
  { "J", "#484c29" }, { "F", "#4c5229" }, { "C", "#53582a" }, { "X", "#546333" }, { "B", "#64722e" },
  { "E", "#697831" }, { "U", "#748836" }, { "R", "#778d37" }, { "I", "#859f3d" },
}
local MOSS = { "J", "F", "C", "X", "B", "E", "U", "R", "I" }   -- 1..9
local LEAF = { "O", "D", "H", "M", "A", "P", "Q" }             -- 1..7
local PINK = { "c", "b", "N", "W", "V", "L", "Y" }             -- 1..7
local MOSSSET, LEAFSET, PINKSET = table.concat(MOSS), table.concat(LEAF) .. "a", table.concat(PINK) .. "d"

-- ================================================================ mousse
local MOUND = {
  20,44, 30,40.5, 44,39.5, 56,41.5, 63,44.5, 66,48.5, 68,52, 70,54.5, 72,57, 73,59.5,
  73.8,62.5, 74,65.5, 73.2,68, 72.4,70.5, 71.2,72.8, 69.5,74, 67.5,75.2, 65.5,76.5,
  62.5,77.6, 60,79.2, 58,80.6, 55.5,82.2, 53.5,83, 45,83, 42.5,82.2, 40.5,81.7, 38,82.2,
  35.6,83, 29,83, 27.5,82, 25,81, 22,80, 18.5,79, 16,78, 13.5,77, 12,75.5, 10.2,74,
  9.3,72, 8.4,70, 7.5,67.5, 7,64.5, 7.6,61.5, 8.3,59, 9,57, 10,55.2, 11,53.8, 12.2,52.3,
  13.6,51, 15,49.6, 17,47,
}
local mound = T:fill(MOUND, "B", { line = "K", t = 1 })

-- eclairement releve sur la fiche : plage claire au centre-bas et a gauche,
-- plus sombre vers le bas (jupe) et le bord droit
local function bump(u, v) return clamp(1.35 * (1 - (u * u + v * v)), 0, 1) end
local function mossLight(x, y)
  local L = 5.2
    + 3.9 * bump((x - 47) / 18, (y - 63) / 11)      -- plage claire du centre
    + 4.0 * bump((x - 14.5) / 10, (y - 59) / 11)      -- flanc gauche eclaire
  -- jupe : plus sombre pres du bord bas (bord bas de la fiche, en arc)
  local yb = 83 - 0.011 * (x - 42) ^ 2
  local e = yb - y
  if e < 8 then L = L - (8 - e) * 0.42 end
  if x > 62 then L = L - (x - 62) * 0.12 end
  return L
end
local function mottle(key, seed, a1, a2, per)
  local x, y = key % FW, key // FW
  return (px.hash(x, y, seed) - 0.5) * a1 + (px.vnoise(x, y, per or 3, seed + 1) - 0.5) * a2
end
for key in pairs(mound) do
  if P[key] ~= "K" then
    local fx, fy = fiche(key)
    local x, y = key % FW, key // FW
    P[key] = pick(MOSS, mossLight(fx, fy) + mottle(key, 7, 1.0, 2.2)
      + (px.vnoise(x, y, 7, 9) - 0.5) * 1.4)
  end
end

-- ombres des feuilles sur la mousse (vers le bas et la droite)
local function shadow(poly, seed)
  local m = T:mask(poly)
  for key in pairs(m) do
    if mound[key] and P[key] ~= "K" then
      local fx, fy = fiche(key)
      P[key] = pick(MOSS, 2.6 + mottle(key, seed, 1.6, 1.4))
    end
  end
end
shadow({ 38,40, 50,42, 60,45, 66,48, 71,54, 72.5,58.8, 66,58.6, 62,57.4, 58.5,56.2, 56.4,54.4,
  53,53.4, 49,53.6, 46,54.6, 44,56.6, 42.6,58.4, 38,58.8, 34,56, 36,48 }, 41)
shadow({ 32,59.5, 40,59.5, 39.6,62, 37.4,64.5, 35,66.5, 33.6,68.5, 31,69.6, 28,70.8, 24,71,
  21.5,69.6, 21,67, 20.5,65, 26,64, 30,61.5 }, 43)
-- ombre de contact sous la feuille de devant
T:stroke({ 23.5,66.3, 26,65.2, 28.5,63.2, 30.5,61.6, 33,60.3 }, 1.2, "Z", { clip = mound, on = on(MOSSSET) })

-- ================================================================ creux sombre
-- entre les feuilles, autour des tiges
T:fill({ 35,26, 40,24, 45,28, 47,33, 47,38, 50,41.5, 46,44, 41,42.5, 37,38, 34,33 }, "S")

-- ================================================================ feuille de droite
local RL = { 45,34.5, 48,30, 50.5,27.5, 53,26, 56,25, 61,24.8, 65.5,25.2, 68.5,26.2, 70.2,27.8,
  71.6,29.6, 73,31.5, 75,33.6, 76.6,35.6, 78,38, 79,40.3, 79.9,42.5, 79.6,44.2, 77.5,44.8,
  74.5,45.3, 70,46, 67,46.8, 63,47.6, 59,47.6, 55.5,46, 52.5,44.6, 50,42.8, 48,40.8, 45.5,39.2, 44.5,37 }
local rl = T:fill(RL, "A", { line = "K", t = 1 })
local function R(c, shape, only) return T:fill(shape, c, { clip = rl, on = on(only or LEAFSET) }) end
local function Rs(c, pts, wd, only) return T:stroke(pts, wd, c, { clip = rl, on = on(only or LEAFSET) }) end
-- moitie haute : bord superieur sombre, puis vert clair
R("M", { 50,26, 70,25, 71,29, 64,28.5, 58,28.2, 53,29.5, 50,31 })
R("D", { 53,25, 67,25, 67,27, 62,26.6, 58,26.8, 55,27.2, 53,27.5 })
R("P", { 58,28, 66,27.8, 70,29, 72,31.5, 71,32.2, 64,32.4, 58,32.5, 56,31 })
R("Q", { 58,29, 65.5,28.8, 64,30.4, 60,31, 58,31.5 })
R("Q", { 67.5,32, 72.5,31.6, 73.8,33, 69,33.2 })
-- moitie basse : pli clair sous la nervure, puis de plus en plus sombre
R("Q", { 57.5,34, 64,33.8, 66,35.4, 64,36.2, 57.5,36 })
R("P", { 57,36, 65,36, 66,38.3, 60,38.2, 56,37.8 })
R("H", { 50,41, 58,42, 64,41.5, 70,41.6, 78,41, 79.5,44, 70,46, 60,47.5, 52,45 })
R("D", { 52,43.5, 58,44.2, 62,45, 68,45, 74,44, 78,43.6, 78,45, 66,47, 58,47.5, 53,46 })
R("a", { 70,43.8, 79,43.2, 79,45, 70,46.2 })
-- cote tige : dans l'ombre
R("D", { 44,33, 50,33, 53,35, 52.5,40, 51,43, 48,41, 45,39 })
R("O", { 44,33.5, 48,33.8, 49,36.5, 47.5,38.5, 45,38 })
R("H", { 50,38.5, 52.5,38.5, 53,42, 51,42 })
-- nervure principale et nervures secondaires
Rs("O", { 45.5,35.4, 50,34.4, 55,33.2, 60,32.6, 63.5,33.3, 66.5,34.5, 69.5,35.5, 72,36.6,
  74,38.4, 76,40.4, 78.4,42.6 }, 1.15)
Rs("D", { 67.4,35, 67.6,37.2, 67.8,39.6, 68.6,40.8 }, 1.0)
Rs("D", { 60.5,37.8, 61.4,40, 61.5,42.8 }, 0.9)
Rs("D", { 73.6,37.6, 74.2,39.5 }, 0.9)

-- ================================================================ feuille du haut a gauche
local LL = { 3.2,21.6, 4.6,18.9, 7,17, 9,15.6, 11.2,14.4, 14,13.2, 17.4,12.4, 21,12.1,
  25,12.5, 28.4,13.2, 31.5,14.4, 34.5,16.5, 37,21, 37.5,28, 37,34, 36,36, 30,36.1, 24,36,
  20.4,35.8, 18.6,35, 17,33.8, 15.4,32.4, 13.2,30.9, 11,29.4, 9.2,28, 7.5,26.6, 6,25.4,
  4.6,24, 3.6,22.8 }
local ll = T:fill(LL, "A", { line = "K", t = 1 })
local function Lf(c, shape, only) return T:fill(shape, c, { clip = ll, on = on(only or LEAFSET) }) end
local function Ls(c, pts, wd, only) return T:stroke(pts, wd, c, { clip = ll, on = on(only or LEAFSET) }) end
-- moitie haute (au-dessus de la nervure) : vert clair, plage tres claire
Lf("P", { 5,18.6, 8,16.6, 11,14.8, 14,14, 18,13.8, 22,13.8, 26,14.2, 30,15, 33,17, 27,19.6,
  22,19.6, 14,19, 8,19 })
Lf("A", { 10,15.6, 12,14.8, 16,14.9, 13,16.6, 10,17.4 })
Lf("Q", { 17.4,15.2, 20,15.2, 22.6,15.6, 24,17, 23.8,18.6, 20,18.4, 17.6,17 })
Ls("D", { 17.2,16.2, 18,17.2, 19,18.2 }, 0.9)
-- moitie basse : clair au milieu, plus sombre a gauche et vers le bas
Lf("M", { 4,20, 12,19.5, 12.5,23, 11,25.6, 8,25.6, 5,23.6 })
Lf("H", { 5,23.6, 9,25, 12,25.8, 14,28, 16,30.5, 13,30.6, 9,28.4, 6,25.8 })
Ls("D", { 6,25, 8.6,27.2, 11.4,28.9, 14,30.4, 16.4,31.6 }, 1.4)
Lf("M", { 14,28.4, 20,28.3, 26,28, 31,27.8, 36,27, 37,32, 30,32.2, 24,32.4, 18,32 })
Lf("H", { 28,29, 32,28.4, 36.5,27.8, 37,31.6, 31,31.6, 28,31 })
Lf("D", { 17,32.4, 24,32.8, 30,32.2, 37,31.6, 37,36.5, 20,36.5 })
Ls("M", { 19.2,32.6, 24,32.8, 27.5,32.6 }, 0.9, "D")
Lf("D", { 31,28.6, 34,28.2, 37,28, 37,32, 33,32 })
-- nervures
Ls("O", { 5.6,18.9, 9,18.6, 14,18.5, 19,18.9, 23.4,19.7, 27,20.6 }, 1.15)
Ls("D", { 9,18.2, 13.4,18.2 }, 0.8, "O")
Ls("Q", { 22.4,20.4, 19.4,20.8, 16.6,21.8, 14.8,23, 13.4,24.6 }, 1.6)
Ls("D", { 20.6,26.6, 23.4,27.4 }, 1.0)

-- ================================================================ tiges
local STEM_IN = "XBEJ"
local function stem(pts, wd)
  local m = T:stroke(pts, wd, "B", { line = "K", t = 1 })
  -- flanc eclaire a gauche, flanc ombre a droite
  local lit, dim = {}, {}
  for i = 1, #pts, 2 do
    lit[#lit + 1] = pts[i] - wd * 0.3; lit[#lit + 1] = pts[i + 1]
    dim[#dim + 1] = pts[i] + wd * 0.3; dim[#dim + 1] = pts[i + 1]
  end
  T:stroke(dim, wd * 0.35, "X", { clip = m, on = on("B") })
  T:stroke(lit, wd * 0.35, "E", { clip = m, on = on("B") })
  return m
end
stem({ 48,18, 46,19.6, 43.6,21, 41,23 }, 2.6)                          -- vers le bouton de droite
stem({ 34.5,25, 36.5,26.2, 38.6,27.5 }, 2.2)                           -- vers le bouton de gauche
stem({ 40.6,14, 40.3,19, 39.7,23, 38.9,27, 38.5,31, 38.8,34, 40,37, 42,39.4, 44.5,41.4, 47,42.6 }, 3.3)
stem({ 46,32.5, 44,34.6, 42.6,37, 42.8,39.6, 44.4,41.6 }, 2.9)         -- vers le bouton du milieu
-- pied des tiges : petite motte eclairee
T:fill({ ell = { 47.4, 42.8, 4, 1.9 } }, "B", { line = "K", t = 1 })
T:fill({ ell = { 46.6, 42.1, 1.4, 0.7 } }, "R", { on = on("B") })
-- petit bouton tombe au pied
T:fill({ ell = { 46.5, 39.6, 0.95, 0.95 } }, "L")

-- ================================================================ feuille de devant
local FL = { 20.4,38.2, 22.4,37, 24.6,36.1, 30,35.9, 36.4,36.1, 38.6,37.4, 40.6,38.6, 42,40.2,
  43.2,42.2, 44,45, 44,48.5, 43.4,51, 42.2,53.4, 40.4,55.6, 38,57.4, 35,59.2, 32.2,60.7,
  29.6,62, 27,63.8, 24.8,65.4, 22.6,66.1, "c", 20.6,65.3, 19.6,63.6, 19,61.5, 18.2,59.4,
  17.3,57.2, 16.6,54.6, 16.2,51, 16.3,47.4, 16.7,44.6, 17.6,42, 18.8,40 }
local fl = T:fill(FL, "A", { line = "K", t = 1 })
local function Ff(c, shape, only) return T:fill(shape, c, { clip = fl, on = on(only or LEAFSET) }) end
local function Fs(c, pts, wd, only) return T:stroke(pts, wd, c, { clip = fl, on = on(only or LEAFSET) }) end
-- ombre de la feuille du haut en travers du haut, plus sombre cote tiges
Ff("D", { 24,35.5, 37,35.5, 41,38, 42,40.5, 36,39.8, 33,39.6, 30,38.4, 26,38.2, 23,38 })
Ff("M", { 19,38, 28,38.2, 31,39.8, 30,40, 21,40.2 })
Ff("H", { 33,39.2, 36,39.6, 41,40.5, 42,42, 38,41.8, 34,41.5 })
-- bord gauche eclaire
Ff("M", { 17,41, 21,40.2, 20,44, 18.6,48, 17.6,52, 16,52 })
Ff("Q", { 22,40.2, 29,40.2, 27,41.4, 23,42.4, 20.2,45, 19.8,43 })
Ff("P", { 20,41.2, 22,40.6, 21,43, 19.4,46, 19.4,43 })
-- pli clair le long de la nervure
Ff("Q", { 22,48, 25,47, 27.8,47.6, 29.8,48, 31.2,50.8, 31.6,53.4, 29.4,52.6, 26.8,49.8, 24,50.4, 21,51 })
Ff("P", { 22.6,46.6, 26,45.4, 29,45.4, 31,47.4, 28,47.8, 24,47.8 })
-- bord droit et bas dans l'ombre
Ff("H", { 38,41, 42.6,42, 43.6,46, 43.2,50.4, 41.2,54.4, 38.4,54.6, 39.6,50, 39.6,45 })
Ff("D", { 40.6,40.6, 43.4,43, 43.8,48, 43,51.6, 41.8,53.8, 40.6,52, 41.2,48, 41,44 })
Ff("H", { 17.6,54, 21,54.2, 30,54.8, 36,54.8, 40,55, 36,58.6, 30,61.4, 25,64.4, 21,65.6, 19,62, 17.6,58 })
Ff("M", { 18.6,57, 21,57, 28,57.4, 32,57.2, 27,60.2, 23,59.6, 19.4,60 })
Ff("D", { 18.6,60.6, 21,61.4, 25,62, 30,61.2, 26,64, 23,65.6, 20.6,65.6, 19.4,63 })
Ff("O", { 21,63.2, 24,63.2, 25.4,64.4, 22.4,66.2 })
-- nervure principale (du pied de la feuille vers la pointe) et secondaires
Fs("O", { 34.4,38.4, 33.2,40.2, 31.4,42.4, 29.6,44.6, 27.6,47, 25.8,49.8, 24.6,52.6, 23.6,55.6,
  22.6,58.6, 21.8,61.6, 21.6,63.8 }, 1.15)
Fs("O", { 31.8,42.6, 28,42.6, 25.4,42.4 }, 1.0)
Fs("D", { 33.6,43.8, 35.2,45.4, 36.2,47.6, 36.6,50, 37.4,51.6 }, 1.0)
Fs("D", { 20,45.2, 18.8,46.6, 18.2,48.6 }, 0.9)
Fs("D", { 23.4,55.4, 22.6,56.6 }, 1.1)

-- ================================================================ boutons roses
-- eclairement : clair au centre, bord droit et bas en rose soutenu,
-- mouchete (bruit lisse court) comme la fiche ; reflets blancs releves
local function bud(poly, cx, cy, rx, ry, seed, glints)
  local m = T:fill(poly, "L", { line = "T", t = 1 })
  for key in pairs(m) do
    if P[key] ~= "T" then
      local fx, fy = fiche(key)
      local lx, ly = (fx - cx) / rx, (fy - cy) / ry
      local L = 5.2 - 2.2 * (lx * lx + ly * ly) - 0.6 * lx - 0.4 * ly
      P[key] = pick(PINK, L + mottle(key, seed, 0.5, 3.0, 2.6))
    end
  end
  -- liseré sombre a l'interieur du contour, cote ombre (bas-droit)
  local rim = {}
  for key in pairs(m) do
    if P[key] ~= "T" then
      local x, y = key % FW, key // FW
      for _, d in ipairs({ { 1, 0 }, { 0, 1 }, { -1, 0 }, { 0, -1 } }) do
        if P[(y + d[2]) * FW + x + d[1]] == "T" then
          local fx, fy = fiche(key)
          if ((fx - cx) / rx + (fy - cy) / ry) > 0.3 then rim[key] = true end
          break
        end
      end
    end
  end
  for key in pairs(rim) do P[key] = "b" end
  for _, e in ipairs(glints) do T:fill({ ell = e }, "Y", { clip = m, on = on(PINKSET) }) end
  return m
end
bud({ 51.4,7, 55.6,7, 57.8,7.9, 59.6,9, 60.6,10.4, 61,12, 61,17, 60,18.6, 58.4,20.2, 56,21.8,
  50,21.8, 48.4,20.6, 47.4,19, 46.6,17.4, 46.6,11.2, 47.4,9.8, 48.6,8.6, 49.8,7.7 },
  53.8, 14.2, 7.2, 7.4, 51,
  { { 56, 10.3, 1.4, 0.7 }, { 50.3, 12.6, 1.4, 1.1 }, { 55.2, 11.2, 0.6, 0.6 }, { 56.2, 17.6, 0.6, 1.0 } })
bud({ 39.6,1, 43.6,1, 45.6,2.3, 47.2,3.6, 48,5, 48,11.6, 47,13.4, 45.4,15, 43.8,16, 37.2,16,
  35.6,14.6, 34.4,13.2, 34,11.6, 34,4.6, 35.6,3.2, 37.4,2 },
  41, 8.5, 7, 7.5, 52,
  { { 38.9, 5, 1.0, 2.3 }, { 40.9, 10.9, 1.1, 1.1 } })
bud({ 26,15, 32,15, 34,15.8, 35.4,17.2, 36.4,18.8, 37,20.6, 37,25.6, 35.6,27.4, 33.6,28.6,
  26,29, 24.8,28, 23.8,26.8, 23,25.2, 23,18.6, 24,17, 25,15.8 },
  30, 22, 7, 7, 53,
  { { 25.6, 19.6, 0.9, 0.9 }, { 30.2, 18.2, 0.6, 0.6 }, { 32.6, 22, 1.1, 1.3 } })
bud({ 43,20.5, 50,20.5, 51.4,21.6, 52.4,23, 53,24.4, 53,31, 51.6,32.2, 50,33.4, 48.8,34,
  43,34, 41.8,33, 40.6,32, 40,30.6, 40,24.4, 40.8,22.8, 41.8,21.4 },
  46.5, 27.3, 6.5, 6.8, 54,
  { { 42.6, 24.6, 1.1, 1.0 }, { 47.6, 22.6, 1.6, 1.0 }, { 47.2, 30, 1.6, 1.0 } })

-- ================================================================ controles
local used, bad = {}, {}
local known = {}
for _, c in ipairs(LOCAL) do known[c[1]] = true end
local x0, y0, x1, y1 = FW, FH, -1, -1
for key, v in pairs(P) do
  used[v] = true
  if not known[v] then bad[v] = true end
  local x, y = key % FW, key // FW
  x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
end
for v in pairs(bad) do error("teinte hors palette locale : " .. tostring(v), 0) end
if x0 < 1 or y0 < 1 or x1 > FW - 2 or y1 > FH - 2 then
  error(string.format("touche le bord du cadre : x %d..%d, y %d..%d", x0, x1, y0, y1), 0)
end
local n = 0
for _ in pairs(used) do n = n + 1 end
print(string.format("[info] boite x %d..%d, y %d..%d ; %d teintes", x0, x1, y0, y1, n))

-- palette locale ecrite apres l'include
local pal = { "include ../../palette.pxs", "palette" }
for _, c in ipairs(LOCAL) do pal[#pal + 1] = c[1] .. " " .. c[2] end

px.writePxs(app.params.out .. "/node_cassonade.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Plant de cassonade : ressource du jardin de l'ile du Dodo, genere par node_cassonade.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 90x90, affiche 30x30 unites monde (Sprites.ts drawWidth/drawHeight) = 90 pixels reels (zoom entier 3).",
    "Palette locale : les 30 teintes de la fiche sont redefinies ici, le reste vient de palette.pxs.",
  },
  palette = table.concat(pal, "\n") .. "\n",
  frames = { { name = "node_cassonade", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\node_cassonade.pxs")

end)
