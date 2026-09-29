-- Charel : PNJ de Clausen (Luxembourg-Ville). Humain, jeune barman aux
-- cheveux noirs bien coiffes (GAME_DESIGN.md, section 2). Creation
-- originale, pas de fiche modele ; meme construction que Geoffrey
-- (assets-src/personnages/geoffrey/geoffrey.lua).
--
--   .\ase.ps1 lua assets-src\personnages\charel\charel.lua --out assets-src\personnages\charel
--   (ECRASE npc_charel.pxs : ne plus le relancer apres retouche manuelle)
--
-- Un jeune barman soigne : cheveux noirs peignes sur le cote (raie a
-- gauche, reflets bleutes, petite houppe), chemise blanche manches
-- retroussees, long tablier de bistrot bordeaux noue a la taille, pantalon
-- sombre. Il essuie un verre avec un torchon bleu ciel (le bleu du drapeau
-- luxembourgeois) : c'est son animation d'attente, avec la respiration.
-- Il se tient derriere le comptoir (ClausenBarInterior.charelSpot).
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x96, peintes a la
-- resolution native x3 (192x288, px.tracer k = 3). Sprites.ts :
-- S("npc_charel.png", 4, 192, 288, 64, 96). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 48) : bas des chaussures ligne 60.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 288
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Charel : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b8715a    # peau : ombre profonde",
  "s #d9967a    # peau : ombre",
  "C #f0c29e    # peau : base",
  "L #fadbbd    # peau : lumiere",
  "1 #e98f84    # joues",
  "i #8e3f3c    # bouche",
  "B #121018    # cheveux noirs : ombre",
  "b #211e2a    # cheveux : base",
  "N #3a3a4e    # cheveux : lumiere (reflet bleute)",
  "n #62657e    # cheveux : reflet",
  "t #f7f3e8    # chemise blanche",
  "T #d2ccc1    # chemise : ombre",
  "4 #a59e92    # chemise : ombre profonde",
  "G #3a121c    # tablier bordeaux : ombre profonde",
  "g #561b29    # tablier : ombre",
  "H #74263a    # tablier : base",
  "h #93384c    # tablier : lumiere",
  "m #3a3740    # pantalon : base",
  "M #28262d    # pantalon : ombre",
  "A #221c20    # chaussures",
  "a #4a3c40    # chaussures : reflet",
  "w #d4ebf2    # verre",
  "R #93bccb    # verre : ombre",
  "5 #ffffff    # verre : reflet",
  "V #a8cce6    # torchon bleu ciel",
  "8 #7aa2c4    # torchon : ombre",
  "",
}, "\n")

local HS = 0.9          -- echelle de la tete (autour de 32, 16)

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end                  -- haut du corps (respiration)
  local fix = function(x, y) return x, y end                        -- jambes, pieds
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + f.dy end
  local rub = function(x, y) return x + f.rx, y + f.ry + f.dy end   -- main droite et torchon
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end
  local function Rb(o) o = o or {}; o.xf = rub; return o end

  -- ---- chaussures et jambes (fixes)
  T:fill({ ell = { 28.2, 58.3, 3.8, 2.0 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 35.8, 58.3, 3.8, 2.0 } }, "A", { line = "O", t = 2, xf = fix })
  T:fill({ ell = { 27.2, 57.6, 1.3, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ ell = { 34.8, 57.6, 1.3, 0.55 } }, "a", { on = on("A"), xf = fix })
  T:fill({ poly = { 25.4,41.6, 31.8,41.6, 31.4,57.4, 25.9,57.4 }, sharp = true }, "m", { line = "M", t = 2, xf = fix })
  T:fill({ poly = { 32.2,41.6, 38.6,41.6, 38.1,57.4, 32.6,57.4 }, sharp = true }, "M", { line = "G", t = 2, xf = fix })

  -- ---- chemise (torse)
  T:fill({ 30,28, 27,28.5, 24.8,29.8, 24,32, 24.2,37, 24.4,41.6, 24.6,43.4, "c", 32,43.8, 39.4,43.4, "c",
    39.6,41.6, 39.8,37, 40,32, 39.2,29.8, 37,28.5, 34,28 }, "t", { line = "4", t = 2 })
  T:fill({ poly = { 36.6,28.6, 42,28.6, 42,46, 34.6,46, 36.2,40, 37,34 } }, "T", { on = on("t") })
  -- patte de boutonnage
  T:stroke({ 32,31.4, 32,39 }, 0.6, "T", { on = on("tT") })

  -- ---- tablier a bavette bordeaux (bretelle autour du cou), droit, jusqu'a
  -- mi-cuisse : le pantalon reste bien visible dessous
  T:fill({ poly = { 28.4,31, 35.6,31, 36,38.4, 39.6,38.4, 39.4,48.6, 24.6,48.6, 24.4,38.4, 28,38.4 }, sharp = true }, "H", { line = "G", t = 2 })
  T:fill({ poly = { 34.2,30, 42,30, 42,50, 34.6,50 } }, "g", { on = on("H") })
  T:stroke({ 29.4,32.4, 29.4,37.4 }, 0.9, "h", { on = on("H") })
  T:stroke({ 25.8,39.8, 25.8,47.4 }, 1.0, "h", { on = on("H") })
  -- bretelles de la bavette
  T:stroke({ 28.8,31.2, 29.8,28.8 }, 0.9, "g", { on = on("tT4") })
  T:stroke({ 35.2,31.2, 34.2,28.8 }, 0.9, "G", { on = on("tT4") })
  -- cordon de taille
  T:stroke({ 24.6,39.2, 32,39.4, 39.6,39.2 }, 0.8, "g", { on = on("Hhg") })

  -- ---- cou, col de chemise ouvert (avant le verre, qui passe devant)
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.6, 29.8,29.6 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,27.2, 29.8,27.2 }, sharp = true }, "S", { on = on("s") })
  T:fill({ poly = { 28.6,27.6, 31.8,30.8, 30,32.4, 27.6,29.6 }, sharp = true }, "t", { line = "4", t = 2 })
  T:fill({ poly = { 35.4,27.6, 32.2,30.8, 34,32.4, 36.4,29.6 }, sharp = true }, "T", { line = "4", t = 2 })

  -- ---- bras : manches retroussees, avant-bras vers le verre
  -- bras gauche (cote lumiere) : tient le verre par le pied
  T:stroke({ 25,30.6, 23.8,34.4, 24.2,36.8 }, { 4.6, 4.2 }, "t", { line = "4", t = 2 })
  T:stroke({ 24.2,31.6, 23.4,34.6 }, 1.0, "T", { on = on("t") })
  T:stroke({ 24.4,36.6, 26.4,37.4, 28,37.4 }, { 3.6, 3.2 }, "C", { line = "S", t = 2 })
  T:stroke({ 22.2,35.6, 26,36.8 }, 1.3, "T", { on = on("tC") })   -- revers de manche
  -- bras droit (cote ombre)
  T:stroke({ 39,30.6, 40.2,34.4, 39.8,36.8 }, { 4.6, 4.2 }, "T", { line = "4", t = 2 })
  T:stroke({ 39.6,36.4, 38.8,36, 37.4 + f.rx,35.2 + f.ry }, { 3.6, 3.2 }, "s", { line = "S", t = 2 })
  T:stroke({ 38,36.8, 41.8,35.6 }, 1.3, "4", { on = on("Ts") })

  -- ---- verre a whisky (gobelet), tenu de la main gauche devant la poitrine
  T:fill({ poly = { 28.4,30.2, 34,30.2, 33.6,36.8, 28.8,36.8 }, sharp = true }, "w", { line = "R", t = 2 })
  T:fill({ poly = { 28.4,30, 34,30, 34,31, 28.4,31 }, sharp = true }, "5", { on = on("wR") })
  T:fill({ poly = { 29.6,31.6, 30.6,31.6, 30.6,35.4, 29.6,35.4 }, sharp = true }, "5", { on = on("w") })
  T:fill({ poly = { 28.8,35.2, 33.6,35.2, 33.6,36.8, 28.8,36.8 }, sharp = true }, "R", { on = on("w5") })
  T:fill({ ell = { 28.6, 36.8, 2.0, 1.6 } }, "C", { line = "S", t = 2 })       -- main gauche sous le verre
  T:fill({ ell = { 28.2, 36.3, 0.8, 0.5 } }, "L", { on = on("C") })

  -- ---- torchon bleu ciel dans la main droite, frotte le flanc du verre
  T:fill({ 32.4,31.8, 35.4,31, 37.4,32.8, 37.4,35.6, 35.4,37.2, 33,36.4 }, "V", Rb({ line = "8", t = 2 }))
  T:stroke({ 34,32.8, 35.8,35.6 }, 0.7, "8", Rb({ on = on("V") }))
  -- pan du torchon qui pend sous la main
  T:fill({ poly = { 36.4,36, 39,36, 38.8,40.6, 37.6,39.8, 36.6,40.8 }, sharp = true }, "V", Rb({ line = "8", t = 2 }))
  T:fill({ ell = { 37.2, 35.0, 1.9, 1.7 } }, "s", Rb({ line = "S", t = 2 }))   -- main droite

  -- ---- oreilles, tete (echelle HS)
  T:fill({ ell = { 22, 18.6, 1.6, 2.3 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 42, 18.6, 1.6, 2.3 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.2,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.8,16, 41.4,21, 39.4,25,
    36,27.4, 32,28.2, 28,27.4, 24.6,25, 22.6,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.4,17.5, 23.6,21, 25,24.2 }, 0.9, "L", H({ on = on("C") }))

  -- ---- cheveux noirs peignes : raie a gauche, masse lissee vers la
  -- droite, petite houppe sur le devant, tempes courtes
  local hairPts = { 21.6,17.6, 21,13, 22.4,8.4, 25.6,5.2, 29.6,3.8, 34.6,3.9, 39.6,5.8, 42.6,9.6, 43.2,14.2, 42.6,17.6,
    41.6,17.6, 41,14.2, 39.2,12.6, 36.2,12, 32.6,11.2, 29.6,9.8, 27.2,8.4, "c", 25.6,10.8, 24.2,13.8, 23,17.6 }
  -- ombre portee sur le front : la meme forme descendue de 1,2 (le "c"
  -- d'angle vif decale l'alternance x/y de la liste, d'ou le compteur)
  local hairShadow = {}
  do
    local idx = 0
    for _, v in ipairs(hairPts) do
      if v == "c" then hairShadow[#hairShadow + 1] = v
      else
        idx = idx + 1
        hairShadow[#hairShadow + 1] = (idx % 2 == 0) and (v + 1.2) or v
      end
    end
  end
  T:fill(hairShadow, "s", H({ on = on("CL") }))
  T:fill(hairPts, "b", H({ line = "B", t = 2 }))
  -- reflets bleutes : bandes peignees qui partent de la raie vers la droite
  T:stroke({ 23.2,11.4, 24.6,7.6, 26.6,5.6 }, 1.4, "N", H({ on = on("b") }))
  T:stroke({ 28.6,5.4, 32.6,5.2, 36.6,6.6 }, 1.1, "N", H({ on = on("b") }))
  T:stroke({ 29.4,8.2, 33.4,9, 37.4,9.8, 40.2,11.8 }, 0.8, "N", H({ on = on("b") }))
  T:stroke({ 24.4,8.8, 25.8,6.8 }, 0.9, "n", H({ on = on("N") }))
  T:stroke({ 30,5.2, 32.6,5 }, 0.8, "n", H({ on = on("N") }))
  T:fill({ 39,5, 44,8, 44,19, 41.6,17.6, 41,13.6, 39.4,10.6 }, "B", H({ on = on("bN") }))
  -- raie nette
  T:stroke({ 26.8,4.6, 27.2,8.2 }, 0.7, "B", H({ on = on("bNn") }))

  -- ---- visage (yeux cales sur la grille des unites : bloc 2x3, reflet 1x1)
  local ey = 18.5 + f.dy
  for _, ex in ipairs({ 28, 36 }) do
    local eye = T:fill({ ell = { ex, ey, 1.05, 1.55 } }, "E", { xf = fix })
    T:fill({ poly = { ex - 1, ey - 1.5, ex, ey - 1.5, ex, ey - 0.5, ex - 1, ey - 0.5 }, sharp = true }, "W", { clip = eye, xf = fix })
  end
  -- sourcils noirs, nets
  T:stroke({ 26.2,15.6, 28,15.1, 29.6,15.4 }, 0.8, "b", H({ on = on("Cs") }))
  T:stroke({ 34.4,15.4, 36,15.1, 37.8,15.6 }, 0.8, "b", H({ on = on("Cs") }))
  -- joues, nez, sourire en coin
  T:fill({ ell = { 25.4, 22.2, 1.4, 0.8 } }, "1", H({ on = on("CL") }))
  T:fill({ ell = { 38.6, 22.2, 1.3, 0.8 } }, "1", H({ on = on("Cs") }))
  T:stroke({ 32.6,20.2, 32.8,21.4 }, 0.75, "s", H({ on = on("C") }))
  T:stroke({ 30,23.4, 32.2,24.3, 34.4,23 }, 0.9, "i", H({ on = on("Cs") }))

  -- ---- contour de silhouette
  T:silhouette("O", 2)
  return T.cv
end

-- ------------------------------------------------------------- frames
-- Respiration, et la main droite qui frotte le verre en petits cercles.
local FRAMES = {
  { name = "attente1", dy = 0,     rx = 0,    ry = 0 },
  { name = "attente2", dy = -1/3,  rx = -2/3, ry = -2/3 },
  { name = "attente3", dy = -2/3,  rx = 0,    ry = -1 },
  { name = "attente4", dy = -1/3,  rx = 2/3,  ry = -1/3 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_charel.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Charel (Clausen) : attente (respiration, il essuie un verre), genere par charel.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des chaussures ligne 60 (centre 48 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_charel.pxs")

end)
