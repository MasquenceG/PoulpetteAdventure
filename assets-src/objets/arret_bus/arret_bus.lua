-- Arret de bus (prop_bus) : genere prop_bus.pxs, 32x56, 1 pixel = 1 unite monde.
--
--   .\ase.ps1 lua assets-src\objets\arret_bus\arret_bus.lua --out assets-src\objets\arret_bus
--   puis .\assets-src\build.ps1 -Filtre arret_bus
--
-- PAS de marqueur @livrable : ce script ECRASE prop_bus.pxs. Une fois le .pxs
-- retouche a la main, ne plus le relancer.
--
-- Creation originale (aucune fiche modele), decision de l'utilisateur : un
-- arret de bus sur une seule case (poteau + petit abri), pas un vrai bus.
-- Pose par le moteur sur la case Tile.Bus (Normandie (48,24) une fois le bus
-- debloque, Gare centrale de Luxembourg-Ville (11,38) en permanence) : le bas
-- du cadre tombe sur le bas de la case (Game.ts::drawBus), le haut depasse de
-- 24 unites sur la case du dessus (vue 3/4).
--
-- Teintes : structure bleu-gris #4a5a78 (distincte de la coque brune du Bato),
-- vitres et pictogramme #a8d8e8 (comme Tile.GlassWall et le Hall d'ESIGELEC),
-- contour brun-prune O de la palette partagee, jamais de noir pur.

local px = dofile("/app/lib/pixel.lua")

px.run(function()
local W, H = 32, 56
local cv = px.canvas(W, H)
local function r(x0, y0, x1, y1, c) cv:rect(x0, y0, x1, y1, c) end
local function p(x, y, c) cv:set(x, y, c) end

-- dalle de beton au sol (le bas du cadre = le bas de la case)
r(1, 48, 30, 54, "O")
r(2, 49, 29, 50, "c")
r(2, 51, 29, 52, "b")
r(2, 53, 29, 53, "a")

-- paroi du fond : cadre bleu-gris, vitrage clair
r(3, 17, 24, 47, "O")
r(4, 18, 23, 46, "2")
r(5, 19, 22, 45, "6")
for y = 19, 45 do p(22, y, "5") end
for x = 5, 22 do p(x, 19, "7"); p(x, 45, "5") end
-- reflets en diagonale
for k = 0, 8 do p(6 + k // 2, 34 - k, "7"); p(7 + k // 2, 34 - k, "7") end
for k = 0, 5 do p(11 + k // 2, 44 - k, "7") end
-- traverse du vitrage
for x = 5, 22 do p(x, 32, "2") end
for x = 5, 22 do p(x, 33, "1") end

-- affiche : la Mer des Bulles (ciel, mer, vague blanche)
r(14, 21, 21, 31, "O")
r(15, 22, 20, 30, "g")
r(16, 23, 19, 25, "i")
r(16, 26, 19, 29, "h")
p(16, 26, "g"); p(17, 25, "g"); p(18, 26, "g")
p(19, 23, "y")
-- horaires : petite feuille lignee
r(6, 22, 11, 29, "O")
r(7, 23, 10, 28, "g")
for y = 24, 27, 1 do if y % 2 == 0 then p(8, y, "9"); p(9, y, "9") end end
p(7, 24, "9"); p(7, 26, "9")

-- banc en bois, pieds bleu-gris
r(6, 37, 20, 40, "O")
r(7, 38, 19, 38, "f")
r(7, 39, 19, 39, "e")
for x = 7, 19 do p(x, 40, "d") end
for _, lx in ipairs({ 8, 18 }) do r(lx - 1, 41, lx + 1, 47, "O"); r(lx, 41, lx, 46, "2") end

-- montants avant de l'abri
for _, mx in ipairs({ 3, 23 }) do
  r(mx - 1, 16, mx + 2, 48, "O")
  r(mx, 17, mx, 47, "3")
  r(mx + 1, 17, mx + 1, 47, "1")
end

-- toit : dalle plate vue un peu du dessus (dessus clair, chant sombre)
r(1, 11, 26, 17, "O")
r(2, 12, 25, 13, "4")
r(2, 14, 25, 15, "2")
r(2, 16, 25, 16, "1")
p(2, 12, "3"); p(25, 13, "3")

-- poteau et panneau BUS
r(25, 10, 28, 49, "O")
r(26, 11, 26, 48, "0")
r(27, 11, 27, 48, "8")
r(24, 45, 29, 49, "O")
r(25, 46, 28, 48, "9")
r(25, 46, 28, 46, "0")
-- panneau : fond bleu-gris, BUS en lettres claires
r(16, 1, 30, 10, "O")
r(17, 2, 29, 9, "2")
for x = 17, 29 do p(x, 2, "3") end
for y = 2, 9 do p(29, y, "1") end
for x = 17, 28 do p(x, 9, "1") end
local text = {
  "##..#.#..##",
  "#.#.#.#.#..",
  "##..#.#..#.",
  "#.#.#.#...#",
  "##..###.##.",
}
for j, row in ipairs(text) do
  for i = 1, #row do if row:sub(i, i) == "#" then p(17 + i, 2 + j, "7") end end
end

px.writePxs(app.params.out .. "/prop_bus.pxs", {
  w = W, h = H, scale = 8,
  comment = {
    "Arret de bus (prop_bus), 32x56, 1 pixel = 1 unite monde.",
    "Genere par arret_bus.lua, puis retouchable a la main (ne plus relancer le script ensuite).",
    "Le bas du cadre tombe sur le bas de la case Tile.Bus (Game.ts::drawBus).",
  },
  palette = table.concat({
    "include ../../palette.pxs",
    "palette",
    "1 #34405a    # structure : ombre",
    "2 #4a5a78    # structure : base (placeholder Tile.Bus)",
    "3 #6a7a98    # structure : lumiere",
    "4 #8e9cb8    # structure : dessus du toit",
    "5 #86b8cc    # vitre : ombre",
    "6 #a8d8e8    # vitre, pictogramme (Tile.GlassWall)",
    "7 #d2eef6    # vitre : reflet",
    "8 #5d626b    # poteau : ombre",
    "9 #8a8f98    # poteau, lignes des horaires",
    "0 #b8bcc4    # poteau : lumiere",
    "a #85827a    # dalle : chant",
    "b #a19d94    # dalle",
    "c #bcb8ae    # dalle : dessus",
    "d #8a5a34    # banc : ombre",
    "e #a8743f    # banc",
    "f #c48a50    # banc : lumiere",
    "g #f4f1e8    # papier",
    "h #2f5da0    # affiche : mer",
    "i #6fb6e0    # affiche : ciel",
    "y #f6d34a    # affiche : soleil",
  }, "\n"),
  frames = { { name = "arret", ms = 100, layers = { { name = "arret", cv = cv } } } },
})
print("[ok] prop_bus.pxs ecrit")
end)
