-- Huitres : ressource ramassable de l'ile des Guilis (node_huitre.png).
--
--   .\ase.ps1 lua assets-src\objets\huitre\huitre.lua --out assets-src\objets\huitre
--   (ECRASE node_huitre.pxs : ne plus le relancer apres retouche manuelle)
--   puis .\assets-src\build.ps1 -Filtre huitre [-Livrer]
--
-- DECALQUE de la fiche modele (METIER.md, « Ressembler a une fiche modele ») :
-- reference/node_huitre_ia.png = le PNG IA d'origine (git ef3da69, 120x120,
-- jamais retouche). Trois huitres gris-vert empilees sur une flaque de sable :
-- - celle du haut vue un peu du dessus : plateau clair sous la charniere (en
--   haut, un peu a gauche), cotes rayonnantes, stries de croissance
--   concentriques, une etincelle creme, un filet clair au-dessus de la levre ;
-- - les deux du dessous vues de cote : valve du haut dans l'ombre de
--   l'huitre posee dessus, levre noire ondulee, valve du bas striee
--   parallelement a sa levre, plus claire a gauche ;
-- - tranche droite sombre (lumiere en haut a gauche), contour gris-noir fin ;
-- - sable : bord brun, liseres clairs sur les lobes, ombre portee brune a
--   droite et sous la pile.
-- Silhouettes, levres, tranches, reflets et liseres sont releves a la main
-- sur la fiche (coordonnees 0..120, plages de pixels lues par teinte) et
-- peints a la resolution native avec px.tracer. Les stries de croissance
-- (bandes gris-vert alternees) suivent la geometrie de chaque coquille :
-- anneaux autour de la charniere en haut, bandes paralleles a la levre en
-- dessous, ondulees par un bruit lisse, avec l'eclairage de la fiche.
-- Aucun pixel de la fiche n'est copie.
--
-- Cadre NATIF 90x90, AFFICHE 30x30 unites monde (Sprites.ts :
-- S("node_huitre.png", 1, 90, 90, 30, 30)). Le zoom entier du monde
-- (Game.resize) vaut 3 pixels reels par unite sur le telephone vise
-- (412 px CSS de haut, densite 2,625 comme 2) : 1 pixel natif = 1 pixel de
-- l'ecran. Le moteur centre l'image sur la position de la ressource.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 90, 90
local K = FW / 120
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local T = px.tracer(FW, FH, K)

-- ================================================================ sable
local SAND = {
  103,58, 105,59, 107,60, 108,61, 109.5,62, 110,64, 110,67, 109,68, 109,70, 111,70.5,
  112,71, 113,72, 115,73, 116,74, 117,75, 118,76, 119,78, 119,84.5, 118,85.5, 118,86.5,
  117,87.5, 116,88.5, 115,89.5, 113,90.5, 112,91.3, 109,92, 108,93, 107,94, 106,95,
  105,96.3, 106,97, 107,99, 107,103.5, 106,105, 105,106, 104,107, 102,108, 100,109,
  98,110, 95,111, 95,112, 88,112, 88,111, 79,111.5, 75,112, 73,113, 72,114, 67,115,
  63,116, 62,117, 48,117, 48,116, 44,115.3, 40,114.5, 38,113.3, 37,112.3, 36,111.3,
  33,110.3, 28,109.3, 18,108.5, 16,107.5, 15,106.5, 14,105.5, 13,104.5, 12,103.5, 12,99,
  13,97, 14,96, 13,95.3, 11,94.3, 8,93.3, 6,92.3, 4,91.3, 3,90.3, 2,89.5, 1,88.5, 1,82,
  2,81, 3,79.5, 5,78.3, 7,77.3, 9,76.3, 10,75.3, 12,74.5, 12,72.5, 11,71.5, 11,70.3,
  10,69, 10,66, 11,64.5, 12,63.3, 13,62.3, 14,61.3, 15,60.3, 17,59, 19,58.5, 60,57, 100,57,
}
local sand = T:fill({ poly = SAND }, "-", { line = ")", t = 1 })
T:fill({ poly = SAND }, "-", { on = on("-"), line = ",", t = 2 })
local SA = "-,)"
-- degrade d'ombre : sable ombre, bord brun, ombre portee (a droite et dessous)
T:fill({ 99,72, 104,74, 108,77, 109,81, 108.5,86, 106,89.5, 101,92.5, 98,95, 95,99, 88,101.5,
  81,103.5, 74,105.5, 62,107, 48,107, 40,106, 34,104, 29,101.5, 24,98, 20,94, 18,90, 40,80 }, ",", { clip = sand, on = on(SA) })
T:fill({ 100,73, 104,75.5, 107,78.5, 107.5,82, 107,86, 104.5,88.5, 101,90, 98,92.5, 95,96, 92,98.5,
  86,100.5, 80,102.5, 76,103.5, 80,90, 95,75 }, ")", { clip = sand, on = on(SA) })
local SHADOW = { 100,75.5, 103,77, 104.3,78.5, 105,80.5, 105,83, 104,84.3, 101.5,85, 100,86, 99,88,
  98,90, 96,91, 94,92, 92.5,93.5, 91.5,94.7, 90,95.7, 89,97, 88.5,98.5, 83,99.3, 79,100.3,
  77,101.5, 73,102.3, 70,103.5, 65,104.8, 47,105, 41,104, 39,103, 36,102, 34,101, 32,100,
  30,99, 29,98, 27,97, 26,96, 24,95, 22,94, 21,93, 20,92, 20,89, 60,85, 98,75 }
T:fill({ poly = SHADOW }, "(", { clip = sand, on = on(SA) })
-- ombre de contact sous l'huitre du bas
T:stroke({ 45.5,100.6, 50,100.8, 53,101 }, 1.3, "l", { clip = sand, on = on(SA .. "(") })
T:stroke({ 60,100.8, 66,100.8, 71.5,100.5 }, 1.3, "l", { clip = sand, on = on(SA .. "(") })

-- liseres clairs des lobes (plages claires relevees sur la fiche)
local function lit(pts, wd, c) T:stroke(pts, wd, c, { clip = sand, on = on("-,") }) end
lit({ 18.5,63.4, 16.5,64.3, 15,65.6, 14.6,67.5, 15.4,69.5, 16.4,70.6 }, 2.4, "/")
lit({ 17.5,63.6, 15.8,64.8, 15,66.4 }, 1.4, "|")
lit({ 10.2,79.3, 8,80.6, 6.2,82.3, 5.2,84.5, 5.4,86.6, 6.5,88.2, 8.4,89.4 }, 2.3, "/")
lit({ 5.5,82.8, 5,85.5, 5.8,87.3 }, 1.4, "|")
lit({ 15.4,79.3, 13.6,81.5, 12.2,84.5, 12.3,87.3, 13.8,89.8, 16.5,92.5, 19.5,94.8, 22.8,96.6,
  25.2,98.5, 26.3,100.4, 27.4,101.6 }, 1.6, "/")
lit({ 12.4,83, 12,86 }, 1.3, "|")
lit({ 16.4,96, 15.7,99, 16.2,101.8, 18,103.8, 21.2,105.4, 25.5,106.6, 30.5,107.5 }, 2, "/")
lit({ 16.2,100, 16.8,102.3, 18.5,104 }, 1.8, "|")
lit({ 44,107.5, 48,108.5, 53,109.8, 58,109.8, 62,108.6, 66.5,107.5 }, 1.8, "/")
lit({ 50,109.6, 55,110.3, 60,109.9 }, 1.4, "|")
lit({ 76,107.5, 85,108.1, 92,107.6, 96,106.5, 99,105.4, 101.4,104, 102.6,101.8, 102.7,99.2 }, 1.8, "/")
lit({ 82,107.6, 90,107.5, 95.5,106.4 }, 1.3, "|")
lit({ 96.4,96.2, 95.6,98.4, 93.4,100.2 }, 1.3, "/")
lit({ 84,102.4, 86.6,103.6 }, 1.4, "/")
lit({ 108.4,75.3, 109.4,77, 110.4,79.5, 110.8,82.4, 110.4,84.6 }, 1.6, "|")
lit({ 111,75.4, 113.5,76.8, 114.8,79.5, 115.3,82.5, 114.6,85.4, 113,86.8, 111,88.3, 108,89.6, 106.3,90.5 }, 1.4, "/")
lit({ 110.3,70.2, 110.6,70.8 }, 1.3, "/")

-- ================================================================ huitres
-- Teintes de coquille, du plus sombre au plus clair : ! $ : ; < > ? [ { ] _
local SHELL = "$:;<>?[{]"
local RAMP = { ":", ";", "<", ">", "?", "[" }          -- niveaux 2..7
local function tone(L)
  local i = math.floor(L + 0.5)
  if i < 2 then i = 2 elseif i > 7 then i = 7 end
  return RAMP[i - 1]
end
-- stries de croissance : chaque pixel de la coquille (hors contour) recoit
-- la teinte du niveau fn(x, y), en coordonnees de la fiche
local function striate(mask, fn)
  for key in pairs(mask) do
    if T.cv.p[key] ~= "!" then
      local x, y = key % FW, key // FW
      T.cv.p[key] = tone(fn((x + 0.5) / K, (y + 0.5) / K))
    end
  end
end
local TAU = 2 * math.pi

-- ---------------------------------------------------- huitre du bas
local BOT = { 28,67, 92,65.5, 96,67, 97,68, 98,69, 99,70, 99.5,71.5, 101,72, 101,75.5, 102,76,
  102,78.5, 101,79, 101,81.5, 100,82.5, 99,83.5, 97,84.5, 96,85.5, 96,86.5, 95,87.3, 94,88.3,
  93,89.3, 92,90.3, 90,91.3, 90,92.5, 88,93.3, 87,94.3, 86,95.3, 83,96.3, 82,97.3, 77,98.3,
  71,99.3, 70,100, 60,100, 59,101.8, 53,101.8, 52,100, 45,100, 45,99.3, 41,98.3, 36,97.3,
  33,96.3, 31,95.3, 29,94.3, 28,93.3, 26,92.3, 25,91.3, 23,90.3, 22,89.3, 20,88.3, 19,87.3,
  18,86.5, 18,83, 17,82.3, 16,81.5, 16,79, 17,78.5, 17,76, 18,75.5, 18,74, 19,73.3, 20,72.3,
  21,71.3, 22,70.3, 24,69.3, 25,68.3 }
local bot = T:fill(BOT, "<", { line = "!", t = 1 })
striate(bot, function(x, y)
  local lip = 99.5 - 0.009 * (x - 57) ^ 2
  local w = 5.0 * (px.vnoise(x, y, 11, 31) - 0.5) + 1.6 * (px.vnoise(x, y, 4, 32) - 0.5)
  local base = 6.3 - 0.045 * (x - 18) - 0.05 * math.max(0, y - 91) + 1.4 * (px.vnoise(x, y, 13, 33) - 0.5)
  return base + 1.3 * math.sin(TAU * (lip - y + w) / 6)
end)
local function B(c, shape, only) return T:fill(shape, c, { clip = bot, on = on(only or SHELL) }) end
local function Bs(c, pts, wd, only) return T:stroke(pts, wd, c, { clip = bot, on = on(only or SHELL) }) end
-- valve du haut dans l'ombre de l'huitre du milieu, et sa levre
B(";", { 24,64, 97,62, 94,66.5, 89,67, 87,69.5, 84,71.5, 79,73.5, 73,75.5, 65,77, 58,78.2,
  50,77.3, 43,76, 38,74, 33,72, 28,70, 25,69 })
Bs("$", { 44,72.5, 49,73.4, 53.5,73.4 }, 1.3)
Bs("$", { 63,72.5, 67,73, 71,73.5, 74,72.6 }, 1.3)
Bs("!", { 28,69.5, 31,70.5, 34,71.5, 36.5,72.5, 38.5,73.5, 41,74.5, 43.5,75.5, 47,76.3, 51,76.5,
  55,76.6, 58,77.5, 61,76.8, 65,76.5, 68.5,75.8, 72,75.5, 75,74.6, 78.5,73.6, 81.5,72.6,
  83.5,71.6, 85.5,70.6, 86.5,69.6, 87.5,68.6, 88.5,67.6, 91,66.6, 93.5,66 }, 1.4)
-- tranche droite
B(":", { 96,70, 99,70.5, 101,72, 102,76, 102,78.5, 101,81.5, 99,83.5, 97,84.5, 96,82, 97.5,78, 97,74 })
Bs("!", { 97.3,76, 97.8,78, 97.5,80.5, 96.5,82.5 }, 1.2)
Bs("$", { 89,87.5, 92,86.8, 95,85.5 }, 1.3)
-- levre de la valve du bas (filet noir au-dessus du bord)
Bs("!", { 24.5,88.8, 27,89.6, 29,90.5, 31,91.5, 34.5,92.5, 38.5,93.4, 42,93, 46,92.5, 50,93.5,
  51.5,94.5, 54.5,95.5, 59,96.5, 62,96, 63.5,95, 65,94, 66.5,93, 68,92.5, 72,91.5, 76,91.5,
  80,91.5, 82.5,92.3, 85,91.3, 87,90.3, 88.8,88.8 }, 1.3)
-- plage claire a gauche, reflets
B(">", { 17.5,75.5, 22,75.3, 27,75.5, 31,76.5, 34,79, 32,81.5, 27,82, 22,81.5, 18,80 })
B("[", { 24.5,75.8, 29.5,75.8, 31,78, 30.5,80.6, 26,80.6, 24.8,78 })
B("[", { ell = { 18.6, 77, 0.8, 1.4 } })
B("]", { ell = { 22.2, 77.6, 1.4, 1.5 } })
B("?", { ell = { 32.6, 78.8, 1, 1.2 } })
local function streak(pts, wd, c) Bs(c or "[", pts, wd or 1.4) end
streak({ 51,84.3, 53.5,84, 56.5,82.6 }, 1.3)
streak({ 66.5,84.5, 71.5,84.3 }, 1.3)
streak({ 65,85.5, 68.5,85.6 }, 1.2)
streak({ 88,84.4, 91.5,85.4 }, 1.3)
streak({ 86,86.4, 91,86.4 }, 1.2)
streak({ 39,86.5, 47.5,86.4 }, 1.5)
streak({ 41,85.4, 43,85.4 }, 1.2)
streak({ 64,86.4, 67,86.4 }, 1.3)
streak({ 25,88.4, 28,88.4 }, 1.3)
streak({ 38,88.5, 43,88.5 }, 1.3)
streak({ 31,90.4, 34,90.4 }, 1.2)
streak({ 64.6,89.4, 70,89.4 }, 1.2)
streak({ 63,91.4, 65,91.4 }, 1.2)
streak({ 81,91.3, 83,91.3 }, 1.1)
streak({ 61,92.5, 66,92.4 }, 1.3)
streak({ 57,95.4, 62,95.4 }, 1.4)
streak({ 53.5,83.4, 55.5,83.4 }, 1.3, "]")
streak({ 87.6,85.4, 88.4,85.4 }, 1.3, "]")
streak({ 65,90.5, 68,89.6 }, 1.4, "]")

-- ---------------------------------------------------- huitre du milieu
local MID = { 27,42.5, 88,40.5, 92,40, 93,41, 94,42, 95,43, 96,44, 97,45, 98,46, 99,47, 100,48,
  100.5,49.5, 101,50, 102,51, 102,59.5, 101,60.5, 100,61.5, 99,62.3, 98,63.2, 96,64, 93,64.8,
  89.5,65, 87,66, 84.5,67, 83,68, 81.5,69, 80,70, 79,71, 77,72, 72,72, 69.5,72, 66,71,
  61,72.4, 55,72.4, 52,71.5, 47,71.4, 41,71.3, 38,70.5, 35,70, 33,69.4, 30,68.5, 27,68.3,
  25.5,67.3, 24,66, 22.5,65, 21.5,64, 21,63, 19.5,62, 19,60, 18,58, 17,56.5, 17,55, 18,54,
  18,51, 19,49, 20,48, 22,47, 23,46, 24,45, 25,44 }
local mid = T:fill(MID, "<", { line = "!", t = 1 })
striate(mid, function(x, y)
  local lip = 71 - 0.008 * (x - 57) ^ 2
  local w = 5.0 * (px.vnoise(x, y, 11, 21) - 0.5) + 1.6 * (px.vnoise(x, y, 4, 22) - 0.5)
  local base = 6.3 - 0.045 * (x - 20) + 1.4 * (px.vnoise(x, y, 13, 23) - 0.5)
  return base + 1.3 * math.sin(TAU * (lip - y + w) / 6)
end)
local function M(c, shape, only) return T:fill(shape, c, { clip = mid, on = on(only or SHELL) }) end
local function Ms(c, pts, wd, only) return T:stroke(pts, wd, c, { clip = mid, on = on(only or SHELL) }) end
-- valve du haut dans l'ombre de l'huitre du haut, et sa levre
M(";", { 20,40, 95,38, 95,44, 85,44.5, 80,47.5, 75,48.7, 69,50.8, 63,52.2, 55,53.2, 46,53.2,
  41,52, 37,50.8, 34,49.5, 30,48, 25,47.2, 21,47.2 })
Ms("$", { 41,47.5, 48,47.6, 53,49.3, 58,49.5, 61.5,50.4 }, 1.3)
Ms("!", { 30,47.5, 33.5,48.8, 38.5,50.5, 43,51.5, 46,52.5, 50.5,52.6, 55,52.6, 60,52.6, 63,52,
  66,51.5, 70,50.7, 73,50.3, 75.5,49.3, 78,48.4, 80.5,47.3, 82.5,46.3, 84.5,45, 85.5,44 }, 1.4)
-- tranche droite
M(":", { 96,45, 99,47, 101,50, 102,52, 102,59.5, 100,61.5, 98,63, 96,63, 97,58, 98,54, 97.5,49 })
Ms("!", { 96.5,46, 97.5,49, 98,52, 98,55, 97,57.5 }, 1.2)
M("$", { 96,57, 102,57, 102,59.5, 100,61.5, 98,63, 96,64, 93,64.5, 92.5,62, 94,60 })
-- levre de la valve du bas
Ms("!", { 25,62.5, 26.5,63.5, 27.5,64.5, 29,65.5, 30.5,66.5, 32,67.5, 34,68.5, 38,69.4, 41,70.3,
  45,70.4, 49,70.5, 52,70.6, 55,71.4, 58,71.4, 61,71.4, 64,70.5, 67,70.4, 69.5,71.3,
  73,71.8, 77.5,71.4, 79,70.5, 80,69.5, 81.5,68.5, 83,67.5, 85,66.5, 87,65.5, 89.5,64.5, 93,64 }, 1.3)
-- rebord sombre de la levre, en bas a gauche
M(";", { 19.5,61, 22,61.5, 25,62.5, 28,65, 31,67.5, 34,69, 30,69, 26,68, 23,65.5, 21,63.5 })
-- plage claire a gauche, reflets
M(">", { 19,49.5, 24,49.5, 29,51, 32,54, 31,57.5, 27,59, 22,58.5, 19,56 })
M("[", { 20,50.5, 23.5,51.5, 28,51.5, 28.8,54, 28.5,56, 26.6,55.6, 25,55.5, 23.5,54.6, 21.5,53.4 })
M("?", { ell = { 25.4, 53.6, 0.9, 1.1 } })
M("]", { ell = { 23.6, 54.4, 0.9, 0.9 } })
local function mstreak(pts, wd, c) Ms(c or "[", pts, wd or 1.4) end
mstreak({ 32,54.5, 33,54.5 }, 1.3)
mstreak({ 29,57.4, 31,58.4 }, 1.3)
mstreak({ 53,58.4, 55,58.4 }, 1.3)
mstreak({ 50.5,61.5, 53,61.5 }, 1.3)
mstreak({ 83.5,61.5, 87,61.5 }, 1.3)
mstreak({ 82,62.5, 83.5,63.4 }, 1.2)
mstreak({ 47,63.5, 51,63.4 }, 1.4)
mstreak({ 48.5,62.4, 50,62.4 }, 1.2)
mstreak({ 65,62.5, 66.5,63.5, 65.5,64.5 }, 1.3)
mstreak({ 61,65.5, 66,65.4 }, 1.4)
mstreak({ 50,62.5, 52,62.5 }, 1.3, "]")
mstreak({ 84,62.5, 86,62.5 }, 1.3, "]")
mstreak({ 63.5,64, 65,64.2 }, 1.3, "]")

-- ---------------------------------------------------- huitre du haut
local TOP = { 69,3, 78,3, 79,4, 83,5, 85,6, 86,7, 88,8, 90,9, 93,10, 94,11, 95,12, 96,13,
  97,14.5, 98,16, 99,17.5, 100,19, 101,20.5, 102,22.5, 103,25, 104,26.5, 104,30.5, 103,31.5,
  102,32.5, 101,34, 98,35, 95.5,36, 94.5,37.5, 93,38.5, 90,39.2, 87,40.5, 85.5,42, 83.5,43.4,
  80,44.4, 76,43.4, 72,43.6, 68.5,44.4, 65.5,45.3, 63,46.3, 60.5,47.4, 57,48.3, 53,47.8,
  50,47.3, 47,46.4, 44,45.4, 40.5,44.5, 36,45.3, 31,45.3, 28.5,44.3, 27,43.2, 25.5,41.8,
  23.5,41.2, 21.5,40.5, 20,39.5, 19,38.5, 18,36.5, 17,35, 16.5,32.5, 16,30, 16.5,28, 17,25.5,
  17.8,24.5, 18.8,22.5, 20,21, 21,19.5, 22.5,18.5, 24.5,17, 26,15.5, 27.5,14.5, 28.5,13.5,
  30,12.3, 33,11.5, 36,11, 39,10.3, 41.5,9.4, 43.5,8.5, 46,7.8, 49,7, 51.5,6.2, 55,5.4,
  59,4.6, 63,4.1, 66,3.6 }
local top = T:fill(TOP, "<", { line = "!", t = 1 })
striate(top, function(x, y)
  local u = math.sqrt(((x - 57) / 1.15) ^ 2 + (y - 6) ^ 2)
  local w = 5.0 * (px.vnoise(x, y, 12, 11) - 0.5) + 1.6 * (px.vnoise(x, y, 4, 12) - 0.5)
  local base = 6.3 - 0.045 * u - 0.035 * math.max(0, x - 62) + 0.04 * math.max(0, 45 - x)
    + 1.4 * (px.vnoise(x, y, 13, 13) - 0.5)
  return base + 1.3 * math.sin(TAU * (u + w) / 6.5)
end)
local function Tf(c, shape, only) return T:fill(shape, c, { clip = top, on = on(only or SHELL) }) end
local function Ts(c, pts, wd, only) return T:stroke(pts, wd, c, { clip = top, on = on(only or SHELL) }) end
-- plateau clair sous la charniere, cotes rayonnantes
Tf("[", { 39,13, 43,12.5, 48,10.5, 53,8, 60,7.6, 66,7.8, 71,8.3, 76,9, 79,10.5, 79,14, 74,15,
  70,18, 61,19.4, 58,21, 52,22.5, 51.5,25, 45,25, 44,22.5, 42,21.3, 41,18.5, 36,18, 35,16, 39,15.5 })
Tf("{", { 44,12.2, 48,10.8, 53,9.2, 56,11, 56,15, 52,18, 47,18, 44,16 }, "[")
Ts("?", { 46.5,13, 46.6,15.5, 46.5,18.2 }, 1.1, "[{")
Ts("?", { 66.6,8.4, 66.8,12, 66.6,15, 66.4,18 }, 1.2, "[{")
Ts("?", { 71.2,9.4, 71,12, 70.8,14.6 }, 1.1, "[{")
Ts("?", { 75.2,11, 75,13.8 }, 1.1, "[{")
-- tranche droite
Tf(":", { 94.5,14, 97,14.5, 99,17.5, 101,20.5, 103,25, 104,27, 104,30.5, 102,33, 98,35, 96,34,
  97,31, 98.5,27, 98.5,24, 97,21, 95.5,18 })
Ts("!", { 94.6,15.5, 95.6,18, 96.6,20, 97.6,22, 98.5,24.5, 98.5,27, 97.6,29, 97,31.5 }, 1.2)
Tf("$", { 95,31, 100,31.5, 102,32.5, 101,34, 98,35.2, 95.5,35.5 })
-- filet clair au-dessus de la levre
Ts("[", { 29,42.6, 33,42.8, 37,42.6, 41,42.6, 44.5,43.5, 48,44.5 }, 1.3)
Ts("[", { 55,46.6, 58.5,46.6, 60.5,45.5, 62.5,44.6, 64.8,44.5 }, 1.3)
-- reflets (plages les plus claires de la fiche)
Ts("]", { 41.5,12.5, 44.5,11.3, 47,10, 50,8.7, 53.5,7.6, 58,6.8, 62.8,6.6 }, 1.6)
Ts("]", { 34.5,17.5, 32.6,18.8, 31.4,20.5, 30.4,22.3 }, 1.4)
Ts("]", { 27.6,22.2, 27.1,24.6 }, 1.6)
Ts("]", { 24.6,23.2, 22.5,25.6 }, 1.3)
Tf("]", { ell = { 38.5, 15, 0.7, 1.1 } })
Ts("]", { 72.6,25.3, 71.5,26.6 }, 1.3)
Ts("]", { 50.8,36.5, 47.5,37.4, 45.3,38.6 }, 1.4)
Ts("]", { 71.6,36.5, 69,37.5, 67.3,38.6 }, 1.4)
Ts("]", { 45.6,41.5, 41,41.6, 38.3,42.5, 35.5,43.4, 32.3,43.5 }, 1.2)
Ts("]", { 70.6,41.5, 67,42.3, 64.3,43.5 }, 1.3)
Tf("[", { ell = { 44, 40.5, 1.5, 0.7 } })
Tf("[", { ell = { 70.5, 40.5, 0.7, 0.7 } })
-- etincelle creme (croix), sous la charniere
Tf("]", { ell = { 54, 11, 1.4, 1.3 } })
Ts("]", { 57.6,9.5, 57.6,16.5 }, 1.3)
Ts("_", { 53.5,9.5, 62,9.5 }, 1.3)
Ts("_", { 57.6,6.2, 57.6,13 }, 1.3)
Tf("_", { ell = { 57.6, 9.5, 1.8, 1.6 } })

px.writePxs(app.params.out .. "/node_huitre.pxs", {
  w = FW, h = FH, scale = 6,
  comment = {
    "Huitres : ressource des Guilis, genere par huitre.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 90x90, affiche 30x30 unites monde (Sprites.ts drawWidth/drawHeight) = 90 pixels reels (zoom entier 3).",
  },
  palette = "include ../../palette.pxs\n",
  frames = { { name = "node_huitre", ms = 100, layers = { { name = "main", cv = T.cv } } } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\node_huitre.pxs")

end)
