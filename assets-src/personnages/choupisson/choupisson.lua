-- Choupisson : PNJ du grand salon de la maison de la Moselle (derniere
-- carte). Un humain, en couple avec ChatChoux : les deux amis que Poulpette
-- cherche depuis le debut du jeu (GAME_DESIGN.md, sections 1 et 2).
-- Portrait chibi d'apres une photo d'ete de l'utilisateur et de sa compagne
-- (jardin a la francaise, coucher de soleil) : on en garde les traits
-- distinctifs, aucun pixel n'est copie. Choisi par l'utilisateur le
-- 09/10/2026 parmi deux propositions (variante A « Sortie d'ete au jardin »,
-- expression de la frame 1 : sourire en coin, regard calme, sans clin
-- d'oeil). La premiere version livree (barbe courte, t-shirt rouge) et les
-- autres propositions sont gardees hors depot.
--
--   .\ase.ps1 lua assets-src\personnages\choupisson\choupisson.lua --out assets-src\personnages\choupisson
--   (ECRASE npc_choupisson.pxs : ne plus le relancer apres retouche manuelle)
--
-- Traits retenus : cheveux bruns courts redresses en epis (pointes eclairees
-- par le soleil couchant), barbe de trois jours tres legere, sourire en coin
-- calme ; t-shirt « dip-dye » jaune-orange vers noir, en bandes de palette
-- a transitions tramees sur 3 lignes natives (jamais de degrade continu),
-- bande orange #e89a32 (la teinte que les tests comptent a l'ecran), petit
-- logo brode sur la poitrine ; jean sombre, baskets a semelle blanche.
-- Attente : 4 frames a 4 images/s (Npc.draw : frameAt(t, 4, 4)), toutes avec
-- l'expression de reference : respiration et main gauche (cote exterieur)
-- qui se balance doucement ; sa main droite tient celle de ChatChoux (posee
-- une case a gauche : SalonMoselleInterior.chatchouxSpot / choupissonSpot,
-- 32 unites d'ecart), main fixe, les deux planches respirent en phase.
-- Le code de la variante B (« A la maison » : sweat au degrade coucher de
-- soleil, jean #4a8fb8) reste ici, inutilise (VARIANT = "A").
--
-- Unites monde du cadre 64x96, natif x3 (192x288, px.tracer k = 3).
-- Sprites.ts : S("npc_choupisson.png", 4, 192, 288, 64, 96). Cercle de
-- collision Npc (rayon 12) centre sur le cadre (32, 48) : bas des pieds
-- ligne 60. Il est plus grand que ChatChoux (LIFT : haut du corps monte d'une
-- unite).
-- Lecons : les bras chevauchent le torse ; points en U(y) traces en xf = fix.
local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH, K = 192, 288, 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PAL_COMMON = {
  "include ../../palette.pxs",
  "palette",
  "# Choupisson : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b06c55    # peau : ombre profonde",
  "s #d49276    # peau : ombre",
  "C #eebf9e    # peau : base",
  "L #f9d9bd    # peau : lumiere",
  "1 #e88c7e    # joues",
  "i #6e2a2c    # bouche",
  "x #e0b296    # barbe tres legere (peau eclairee)",
  "z #c38a71    # barbe tres legere (peau a l'ombre)",
  "Z #a8765f    # barbe : grain",
  "B #24160f    # cheveux bruns : ombre profonde",
  "b #3a2418    # cheveux : ombre",
  "N #59392a    # cheveux : base",
  "n #8a6040    # cheveux : lumiere (soleil couchant sur les pointes)",
}
-- bandes du degrade, de haut en bas (index 1 = haut, le plus clair)
local BANDS = {
  A = { { "a", "#f6bd55" }, { "c", "#e89a32" }, { "d", "#c66c22" }, { "D", "#86401c" }, { "e", "#47291f" }, { "Y", "#2a1f22" }, { "y", "#1c1518" } },
  B = { { "a", "#f4e6ce" }, { "c", "#f2c29c" }, { "d", "#e8987e" }, { "D", "#c86e76" }, { "e", "#9a5276" }, { "Y", "#6e3c64" }, { "y", "#4e2c4e" } },
}
local CUTS = { 0.0, 0.24, 0.40, 0.55, 0.69, 0.83, 0.95 }   -- debut de chaque bande (t normalise)
local PAL = {
  A = {
    "0 #1d1f28    # jean sombre : ombre profonde",
    "2 #2c303c    # jean : ombre",
    "3 #3c4252    # jean : base",
    "4 #555d72    # jean : lumiere",
    "f #2a2629    # baskets",
    "F #e9e6e0    # semelle",
    "k #141114    # logo brode",
  },
  B = {
    "J #284e72    # jean : ombre profonde",
    "j #376f99    # jean : ombre",
    "M #4a8fb8    # jean : base (couleur du placeholder)",
    "m #70aad0    # jean : lumiere",
    "A #5a3e2e    # chaussons de cuir",
    "q #7c5944    # chaussons : reflet",
    "5 #3c281e    # chaussons : ombre",
  },
}

local HS = 0.9
local LIFT = -1

local function buildFrame(v, couple, f)
  local d = LIFT + f.dy
  local up = function(x, y) return x, y + d end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + d end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end
  local function U(y) return y + d end
  local bands = BANDS[v]

  -- ======== jambes (fixes)
  if v == "A" then
    T:fill({ ell = { 28.2, 58.2, 3.7, 2.0 } }, "f", { line = "O", t = 2, xf = fix })
    T:fill({ ell = { 35.8, 58.2, 3.7, 2.0 } }, "f", { line = "O", t = 2, xf = fix })
    T:stroke({ 25.0, 59.0, 31.4, 59.0 }, 0.6, "F", { on = on("f"), xf = fix })
    T:stroke({ 32.6, 59.0, 39.0, 59.0 }, 0.6, "F", { on = on("f"), xf = fix })
    T:fill({ poly = { 24.8,42.4, 31.8,42.4, 31.4,57.0, 25.8,57.0 }, sharp = true }, "3", { line = "2", t = 2, xf = fix })
    T:fill({ poly = { 32.2,42.4, 39.2,42.4, 38.2,57.0, 32.6,57.0 }, sharp = true }, "2", { line = "0", t = 2, xf = fix })
    T:stroke({ 26.6, 46, 26.6, 55.0 }, 0.8, "4", { on = on("3"), xf = fix })
    T:stroke({ 35.0, 47, 35.0, 55.0 }, 0.5, "0", { on = on("2"), xf = fix })
  else
    T:fill({ ell = { 28.2, 58.3, 3.8, 2.0 } }, "A", { line = "5", t = 2, xf = fix })
    T:fill({ ell = { 35.8, 58.3, 3.8, 2.0 } }, "5", { line = "O", t = 2, xf = fix })
    T:fill({ ell = { 27.2, 57.6, 1.3, 0.55 } }, "q", { on = on("A"), xf = fix })
    T:fill({ poly = { 24.8,42.4, 31.8,42.4, 31.4,57.0, 25.8,57.0 }, sharp = true }, "M", { line = "j", t = 2, xf = fix })
    T:fill({ poly = { 32.2,42.4, 39.2,42.4, 38.2,57.0, 32.6,57.0 }, sharp = true }, "j", { line = "J", t = 2, xf = fix })
    T:stroke({ 26.6, 46, 26.6, 54.8 }, 0.9, "m", { on = on("M"), xf = fix })
    T:stroke({ 29.6, 47, 29.6, 54.8 }, 0.5, "j", { on = on("M"), xf = fix })
    T:stroke({ 35.0, 47, 35.0, 54.8 }, 0.5, "J", { on = on("j"), xf = fix })
    T:fill({ poly = { 25.6,55.0, 31.6,55.0, 31.6,57.0, 25.6,57.0 }, sharp = true }, "m", { on = on("Mmj"), xf = fix })
    T:fill({ poly = { 32.4,55.0, 38.4,55.0, 38.4,57.0, 32.4,57.0 }, sharp = true }, "M", { on = on("jJ"), xf = fix })
  end

  -- ======== vetement du haut, peint en marqueurs : '%' = tissu, '&' = trait
  -- interieur ; '+' = tissu a l'ombre. Les bandes du degrade sont posees
  -- ensuite selon la hauteur (remap).
  local topY, botY = 28 + d, 45.2
  T:fill({ 30,28, 26.8,28.4, 24.4,29.6, 23.6,32, 23.8,37, 24.0,41.6, 24.0,45.0, "c", 32,45.4, 40.0,45.0, "c",
    40.0,41.6, 40.2,37, 40.4,32, 39.6,29.6, 37.2,28.4, 34,28 }, "%", { line = "&", t = 2 })
  T:fill({ poly = { 33.4,26, 44,26, 44,48, 33.4,48 }, sharp = true }, "+", { on = on("%") })

  -- manches : A courtes ; B longues (bras de coucou a droite)
  local function sleeveL()
    T:fill({ 27.0,28.6, 24.4,29.4, 22.8,31.0, 21.4,34.0, "c", 24.8,35.0, "c", 25.8,33.0, 26.6,31.4 }, "%", { line = "&", t = 2, lineOuter = true })
    T:stroke({ 21.6,34.0, 24.7,34.9 }, 0.8, "&", {})
  end
  local function sleeveR()
    T:fill({ 37.0,28.6, 39.6,29.4, 41.2,31.0, 42.6,34.0, "c", 39.2,35.0, "c", 38.2,33.0, 37.4,31.4 }, "+", { line = "&", t = 2, lineOuter = true })
    T:stroke({ 42.4,34.0, 39.3,34.9 }, 0.8, "&", {})
  end

  local function skinArm(pts, hand, wd)
    T:stroke(pts, wd or { 3.0, 2.6 }, "C", { line = "S", t = 2, xf = fix })
    T:fill({ ell = { hand[1], hand[2], 2.0, 1.8, hand[3] or 0 } }, "C", { line = "S", t = 2, xf = fix })
    T:fill({ ell = { hand[1] - 0.4, hand[2] - 0.6, 0.8, 0.5 } }, "L", { on = on("C"), xf = fix })
  end

  if v == "A" then
    -- bras gauche du cadre (sa main droite) : nu sous la manche courte
    if couple then
      skinArm({ 23.8, U(33.0), 21.2, 36.8, 18.6, 39.6 }, { 17.2, 40.2, -30 })
    else
      skinArm({ 24.0, U(33.0), 23.2, 37.4, 23.0, 41.8 }, { 23.0, 43.2 })
    end
    sleeveL()
    -- bras droit du cadre : il pend, decontracte
    local sw = f.sway or 0
    T:stroke({ 40.0, U(33.0), 40.8 + sw * 0.5, 37.4, 41.0 + sw, 41.8 }, { 3.0, 2.6 }, "s", { line = "S", t = 2, xf = fix })
    T:fill({ ell = { 41.0 + sw, 43.2, 1.9, 1.8 } }, "s", { line = "S", t = 2, xf = fix })
    sleeveR()
  else
    -- sweat a manches longues : bras gauche du cadre (main tenue ou pendante)
    if couple then
      T:fill({ ell = { 17.2, 40.2, 2.0, 1.8, -30 } }, "C", { line = "S", t = 2, xf = fix })
      T:fill({ ell = { 16.8, 39.6, 0.8, 0.5 } }, "L", { on = on("C"), xf = fix })
      T:stroke({ 25.4, U(29.6), 22.6, U(34.0), 19.2, 38.8 }, { 4.0, 3.4 }, "%", { line = "&", t = 2, xf = fix })
      T:stroke({ 18.2, 37.6, 20.6, 39.8 }, 1.1, "&", { xf = fix })
    else
      T:fill({ ell = { 23.0, 43.4, 1.9, 1.8 } }, "C", { line = "S", t = 2, xf = fix })
      T:stroke({ 25.2, U(29.6), 23.4, U(35.0), 23.0, 42.2 }, { 4.0, 3.6 }, "%", { line = "&", t = 2, xf = fix })
      T:stroke({ 21.2, 41.6, 24.8, 41.8 }, 1.1, "&", { xf = fix })
    end
    -- bras droit du cadre : coucou
    local hx, hy = 44.2 + f.wx, U(25.6) + f.wy
    T:fill({ ell = { hx, hy, 2.0, 2.6, f.wx * 6 } }, "C", { line = "S", t = 2, xf = fix })
    T:stroke({ hx - 1.6, hy + 1.0, hx - 2.9, hy - 0.2 }, 1.2, "C", { line = "S", t = 1, xf = fix })
    T:fill({ ell = { hx + 0.8, hy + 0.6, 1.0, 1.8, f.wx * 6 } }, "s", { on = on("C"), xf = fix })
    T:stroke({ hx - 0.3, hy - 2.0, hx - 0.3, hy - 0.6 }, 0.6, "s", { on = on("C"), xf = fix })
    T:stroke({ hx + 0.8, hy - 1.8, hx + 0.8, hy - 0.6 }, 0.6, "S", { on = on("Cs"), xf = fix })
    local wx, wy = hx - 0.4, hy + 2.8
    T:stroke({ 38.8, U(29.6), 42.0, U(33.6), 43.8 + f.wx * 0.3, U(31.2), wx, wy }, { 4.0, 3.4 }, "+", { line = "&", t = 2, xf = fix })
    T:stroke({ wx - 2.0, wy - 0.2, wx + 1.8, wy + 0.4 }, 1.1, "&", { xf = fix })
    -- bord-cote du bas du sweat
    T:stroke({ 24.2, 44.2, 32, 44.6, 39.8, 44.2 }, 1.2, "&", { on = on("%+") , xf = fix })
  end

  -- remap des marqueurs vers les bandes du degrade (transition tramee sur
  -- une seule ligne de pixels natifs, jamais de grande surface tramee)
  local nb = #bands
  for key, c in pairs(T.cv.p) do
    if c == "%" or c == "&" or c == "+" then
      local x, y = key % FW, key // FW
      local t = ((y + 0.5) / K - topY) / (botY - topY)
      t = math.max(0, math.min(0.999, t))
      local idx = 1
      for i = 1, nb do if t >= CUTS[i] then idx = i end end
      -- transition tramee sur une unite (3 lignes natives, Bayer 2x2) :
      -- 25 %, 50 %, 75 % de la bande suivante
      local nextCut = CUTS[idx + 1]
      if nextCut then
        local rows = (nextCut - t) * (botY - topY) * K      -- lignes natives avant la coupure
        if rows < 3 then
          local p = 1 - rows / 3
          local bayer = ({ 0.125, 0.625, 0.875, 0.375 })[(y % 2) * 2 + (x % 2) + 1]
          if p > bayer then idx = idx + 1 end
        end
      end
      if c == "+" then idx = idx + 1 elseif c == "&" then idx = idx + 2 end
      idx = math.min(nb, idx)
      T.cv.p[key] = bands[idx][1]
    end
  end

  if v == "A" then
    -- petit logo brode (un trait d'ecriture) sur la poitrine, cote lumiere
    T:stroke({ 26.0, 31.8, 26.8, 31.2, 27.6, 31.9, 28.4, 31.3, 29.2, 31.8 }, 0.34, "k", {})
  end

  -- ======== cou et encolure ronde
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.4, 29.8,29.4 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,27.0, 29.8,27.0 }, sharp = true }, "S", { on = on("s") })
  T:stroke({ 28.8,28.2, 32,29.8, 35.2,28.2 }, 1.0, bands[2][1], { on = on("sS") })
  T:stroke({ 28.8,28.6, 32,30.2, 35.2,28.6 }, 0.4, bands[3][1], {})

  -- ======== oreilles, tete
  T:fill({ ell = { 22, 18.6, 1.6, 2.3 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 42, 18.6, 1.6, 2.3 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.2,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.8,16, 41.4,21, 39.4,25,
    36,27.4, 32,28.2, 28,27.4, 24.6,25, 22.6,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.4,15.5, 23.6,18.5 }, 0.9, "L", H({ on = on("C") }))

  -- ======== barbe de trois jours tres legere (machoire, menton, levre)
  local stub = T:mask({ 23.8,19.2, "c", 24.2,21.6, 25.6,24.6, 28.0,27.3, 32,28.3, 36.0,27.3, 38.4,24.6,
    39.8,21.6, 40.2,19.2, "c", 39.2,20.0, 38.6,22.0, 37.0,23.2, 34.8,22.8, 32,22.4, 29.2,22.8,
    27.0,23.2, 25.4,22.0, 24.8,20.0 }, hd)
  for key in pairs(stub) do
    local c = T.cv.p[key]
    if c == "C" or c == "L" then T.cv.p[key] = "x" elseif c == "s" then T.cv.p[key] = "z" end
  end
  for key in pairs(stub) do
    local x, y = key % FW, key // FW
    local c = T.cv.p[key]
    if (c == "x" or c == "z") and px.hash(x // 2, y // 2, 7) > 0.72 and (x + y) % 2 == 0 then T.cv.p[key] = (c == "x") and "z" or "Z" end
  end

  -- ======== cheveux courts, redresses en epis sur le dessus
  local hairPts = { 21.8,17.2, 21.6,12.6, 22.6,9.2, 24.2,6.6, 25.6,6.2, 27.0,3.8, "c", 28.8,5.4,
    30.6,2.8, "c", 32.4,4.6, 34.6,2.6, "c", 36.0,4.8, 38.4,3.8, "c", 39.6,6.0, 41.2,7.0,
    42.4,9.6, 42.6,13.0, 42.6,17.2, 41.6,17.2, 41.0,13.6, 39.4,11.6, 37.2,10.4, "c",
    35.4,11.2, 33.0,10.2, "c", 30.8,11.0, 28.2,10.6, "c", 25.8,11.8, 24.0,13.4, 23.0,17.2 }
  T:fill(hairPts, "N", H({ line = "B", t = 2 }))
  T:fill({ 37,0, 46,4, 46,18, 41.8,17, 41,13, 38.4,10.6, 35.4,8.6 }, "b", H({ on = on("Nn") }))
  -- pointes eclairees par le soleil couchant
  T:stroke({ 24.0, 9.4, 24.8, 7.4 }, 0.8, "n", H({ on = on("N") }))
  T:stroke({ 26.2, 7.6, 26.9, 4.8 }, 0.8, "n", H({ on = on("N") }))
  T:stroke({ 29.2, 7.0, 30.4, 3.8 }, 0.8, "n", H({ on = on("N") }))
  T:stroke({ 32.8, 6.6, 34.4, 3.6 }, 0.7, "n", H({ on = on("N") }))
  T:stroke({ 31.2, 9.8, 32.0, 7.6 }, 0.6, "b", H({ on = on("Nn") }))
  T:stroke({ 35.4, 9.6, 36.2, 7.0 }, 0.6, "B", H({ on = on("Nnb") }))

  -- ======== contour de silhouette
  T:silhouette("O", 2)

  -- ======== visage
  local ey = 18.5 + d
  for i, ex in ipairs({ 28, 36 }) do
    if f.wink and i == 2 then
      T:stroke({ ex - 1.3, ey + 0.4, ex, ey - 0.2, ex + 1.3, ey + 0.4 }, 0.8, "E", { xf = fix })
    else
      local eye = T:fill({ ell = { ex, ey, 1.05, 1.55 } }, "E", { xf = fix })
      T:fill({ poly = { ex - 1, ey - 1.5, ex, ey - 1.5, ex, ey - 0.5, ex - 1, ey - 0.5 }, sharp = true }, "W", { clip = eye, xf = fix })
    end
  end
  T:stroke({ 25.6,14.8, 27.8,14.2, 30.0,14.6 }, 0.95, "b", H({ on = on("CsLx") }))
  T:stroke({ 34.0,14.6, 36.2,14.0, 38.4,14.6 }, 0.95, "b", H({ on = on("CsLxz") }))
  T:fill({ ell = { 25.8, 20.6, 1.1, 0.55 } }, "1", H({ on = on("CL") }))
  T:fill({ ell = { 38.2, 20.6, 1.0, 0.55 } }, "1", H({ on = on("Cs") }))
  T:stroke({ 32.6,19.6, 33,20.8 }, 0.75, "s", H({ on = on("C") }))
  -- sourire en coin calme (le coin droit remonte un peu)
  T:stroke({ 29.8,24.4, 31.6,24.8, 33.4,24.6, 34.8,23.9 }, 0.8, "i", H({ on = on("xzZCsL") }))

  return T.cv
end

-- Attente : l'expression de reference (regard calme, sourire en coin) sur
-- les 4 frames ; respiration et main exterieure qui se balance
local VARIANT = "A"
local FRAMES = {
  { name = "attente1", dy = 0,    sway = 0,   wink = false },
  { name = "attente2", dy = -1/3, sway = 0.4, wink = false },
  { name = "attente3", dy = -2/3, sway = 0.8, wink = false },
  { name = "attente4", dy = -1/3, sway = 0.2, wink = false },
}
for _, f in ipairs(FRAMES) do f.wx, f.wy = 0, 0 end

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(VARIANT, true, f) } } }
end
local pal = {}
for _, l in ipairs(PAL_COMMON) do pal[#pal + 1] = l end
for _, b in ipairs(BANDS[VARIANT]) do pal[#pal + 1] = b[1] .. " " .. b[2] .. "    # t-shirt dip-dye (du haut vers le bas)" end
for _, l in ipairs(PAL[VARIANT]) do pal[#pal + 1] = l end
pal[#pal + 1] = ""

px.writePxs(app.params.out .. "/npc_choupisson.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Choupisson (salon de la maison de la Moselle) : attente (respiration, main qui se balance, main dans celle de ChatChoux), genere par choupisson.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des pieds ligne 60 (centre 48 + rayon 12).",
  },
  palette = table.concat(pal, "\n"),
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_choupisson.pxs")

end)