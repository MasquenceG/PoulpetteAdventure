-- chatChoux : PNJ du grand salon de la maison de la Moselle (derniere carte).
-- Une humaine, en couple avec Choupisson : les deux amis que Poulpette
-- cherche depuis le debut du jeu. Ils sont « super contents » de la voir et
-- « enfin heureux dans leur foyer » (GAME_DESIGN.md, sections 1 et 2).
-- Portrait chibi d'apres une photo d'ete de l'utilisateur et de sa compagne
-- (jardin a la francaise, coucher de soleil) : on en garde les traits
-- distinctifs, aucun pixel n'est copie. Choisi par l'utilisateur le
-- 09/10/2026 parmi deux propositions (variante A « Sortie d'ete au jardin »,
-- expression de la frame 2 : yeux rieurs). La premiere version livree (natte,
-- gilet mauve) et les autres propositions sont gardees hors depot.
--
--   .\ase.ps1 lua assets-src\personnages\chatchoux\chatchoux.lua --out assets-src\personnages\chatchoux
--   (ECRASE npc_chatchoux.pxs : ne plus le relancer apres retouche manuelle)
--
-- Traits retenus : cheveux chatain clair tires en chignon bas (il depasse
-- derriere la nuque, cote droit du cadre, pour se lire de face), meches
-- echappees aux tempes, puces d'oreilles, fin collier dore a pendentif,
-- joues rosies, grand sourire, yeux rieurs ; robe d'ete sans manches a
-- bretelles fines et boutons blancs, imprime de feuilles-eventails bleu
-- ardoise et taupe sur fond gris-bleu clair (#c3d1db, la teinte que les
-- tests comptent a l'ecran), sac rond rouge facon croco en bandouliere
-- (#dc3a30), la main droite posee dessus ; sandales.
-- Attente : 4 frames a 4 images/s (Npc.draw : frameAt(t, 4, 4)), toutes avec
-- l'expression de reference (yeux rieurs) : respiration et meches qui
-- bougent ; sa main gauche tient celle de Choupisson (pose une case a droite :
-- SalonMoselleInterior.chatchouxSpot / choupissonSpot, 32 unites d'ecart),
-- main fixe d'une frame a l'autre, les deux planches respirent en phase.
-- Le code de la variante B (« A la maison » : gilet mauve, pantalon a
-- l'imprime de la robe) reste ici, inutilise (VARIANT = "A").
--
-- Unites monde du cadre 64x96, natif x3 (192x288, px.tracer k = 3).
-- Sprites.ts : S("npc_chatchoux.png", 4, 192, 288, 64, 96). Cercle de
-- collision Npc (rayon 12) centre sur le cadre (32, 48) : bas des pieds
-- ligne 60. Elle est plus petite que Choupisson (DROP : haut du corps
-- descendu de 2 unites ; NPC_MARKER 45 dans Npc.ts).
-- Lecons : les bras chevauchent le corps (sinon fente transparente cernee
-- par la silhouette) ; un point deja decale par U(y) se trace en xf = fix.
local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH, K = 192, 288, 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PAL_COMMON = {
  "include ../../palette.pxs",
  "palette",
  "# chatChoux : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b9705c    # peau : ombre profonde",
  "s #da9880    # peau : ombre",
  "C #f3c8aa    # peau : base",
  "L #fde0c9    # peau : lumiere",
  "1 #f08478    # joues rosies par le soleil",
  "i #7a2430    # interieur de la bouche",
  "6 #e46f7c    # langue",
  "r #d0505a    # levres",
  "B #48291b    # cheveux chatain clair : ombre profonde",
  "b #6e4428    # cheveux : ombre",
  "N #966038    # cheveux : base",
  "n #c48c54    # cheveux : lumiere (soleil couchant)",
  "8 #8f93a8    # puces d'oreilles : ombre",
  "9 #e4e6ee    # puces d'oreilles",
  "y #d9a83e    # collier dore",
  "0 #566a7e    # imprime gris-bleu : ombre profonde (trait)",
  "2 #93a6b6    # imprime : ombre",
  "3 #c3d1db    # imprime : fond",
  "4 #e6edf1    # imprime : lumiere",
  "v #6a86a0    # feuilles bleu ardoise",
  "V #48627c    # feuilles bleu ardoise a l'ombre",
  "m #a48c6c    # feuilles taupe",
  "M #78634c    # feuilles taupe a l'ombre",
}
local PAL = {
  A = {
    "Q #7a1418    # sac rouge : ombre profonde",
    "q #b0241e    # sac : ombre",
    "R #dc3a30    # sac : base",
    "j #ff7a5c    # sac : lumiere",
    "f #b9814e    # sandales",
    "F #84552f    # sandales : ombre",
  },
  B = {
    "P #7a3f72    # gilet mauve-rose : ombre profonde",
    "p #a35f99    # gilet : ombre",
    "K #c77dba    # gilet : base (couleur du placeholder)",
    "k #e2a6d6    # gilet : lumiere",
    "T #cdbfa8    # t-shirt creme : ombre",
    "t #efe6d4    # t-shirt : base",
    "u #fbf6ea    # t-shirt : lumiere",
    "f #f1dcc8    # chaussons : base",
    "F #c9ad96    # chaussons : ombre",
  },
}

local HS = 0.9
local DROP = 2          -- elle est plus petite que Choupisson

-- imprime de feuilles-eventails : demi-disques a nervures, en quinconce
local function fanPrint(T, mask, x0, y0, x1, y1, xf, seed)
  local row = 0
  for gy = y0, y1, 3.0 do
    local gx = x0 + (row % 2) * 1.7
    while gx <= x1 do
      local h = px.hash(math.floor(gx * 10), math.floor(gy * 10), seed)
      local shade = gx > 32.6
      local c = (h > 0.5) and (shade and "V" or "v") or (shade and "M" or "m")
      local a = h * 2 * math.pi
      local pts = { gx, gy }
      for i = 0, 6 do
        local t = a + math.pi * i / 6
        pts[#pts + 1] = gx + math.cos(t) * 1.55; pts[#pts + 1] = gy + math.sin(t) * 1.55
      end
      local leaf = T:fill({ poly = pts, sharp = true }, c, { clip = mask, on = on("234"), xf = xf })
      for i = 1, 5, 2 do
        local t = a + math.pi * i / 6
        T:stroke({ gx, gy, gx + math.cos(t) * 1.5, gy + math.sin(t) * 1.5 }, 0.3, shade and "2" or "3",
          { clip = leaf, xf = xf })
      end
      gx = gx + 3.4
    end
    row = row + 1
  end
end

local function buildFrame(v, couple, f)
  local d = DROP + f.dy
  local up = function(x, y) return x, y + d end
  local fix = function(x, y) return x, y end
  local hd = function(x, y) return 32 + (x - 32) * HS, 16 + (y - 16) * HS + d end
  local T = px.tracer(FW, FH, K, { xf = up })
  local function H(o) o = o or {}; o.xf = hd; return o end
  local function U(y) return y + d end

  -- ======== chignon bas : il depasse derriere la nuque, cote droit du cadre
  local bun = T:fill({ ell = { 41.2, 24.4, 2.9, 2.5, -15 } }, "b", { line = "B", t = 2 })
  T:stroke({ 39.8, 23.0, 41.4, 22.4, 42.8, 23.4 }, 0.6, "N", { clip = bun, on = on("b") })
  T:stroke({ 39.6, 25.2, 41.6, 25.6, 43.0, 24.8 }, 0.5, "B", { clip = bun, on = on("b") })

  -- ======== jambes et pieds (fixes)
  if v == "A" then
    T:fill({ ell = { 28.8, 58.4, 2.8, 1.6 } }, "f", { line = "F", t = 2, xf = fix })
    T:fill({ ell = { 35.2, 58.4, 2.8, 1.6 } }, "F", { line = "S", t = 2, xf = fix })
    T:fill({ poly = { 27.4,47, 31.0,47, 30.6,57.4, 27.8,57.4 }, sharp = true }, "C", { line = "S", t = 2, xf = fix })
    T:fill({ poly = { 33.0,47, 36.6,47, 36.2,57.4, 33.4,57.4 }, sharp = true }, "s", { line = "S", t = 2, xf = fix })
    T:stroke({ 28.4, 49, 28.4, 56 }, 0.7, "L", { on = on("C"), xf = fix })
    -- brides des sandales
    T:stroke({ 27.0, 57.4, 30.8, 57.4 }, 0.6, "F", { on = on("CSs"), xf = fix })
    T:stroke({ 33.2, 57.4, 37.0, 57.4 }, 0.6, "F", { on = on("CSs"), xf = fix })
  else
    T:fill({ ell = { 28.6, 58.5, 3.4, 1.8 } }, "f", { line = "F", t = 2, xf = fix })
    T:fill({ ell = { 35.4, 58.5, 3.4, 1.8 } }, "F", { line = "S", t = 2, xf = fix })
    T:fill({ ell = { 27.8, 57.7, 1.6, 0.6 } }, "u", { on = on("f"), xf = fix })
    local pl = T:fill({ poly = { 25.8,42.5, 31.6,42.5, 31.4,56.8, 26.0,56.8 }, sharp = true }, "3", { line = "0", t = 2, xf = fix })
    local pr = T:fill({ poly = { 32.4,42.5, 38.2,42.5, 38.0,56.8, 32.6,56.8 }, sharp = true }, "2", { line = "0", t = 2, xf = fix })
    fanPrint(T, pl, 26.6, 44.4, 31.2, 55.6, fix, 3)
    fanPrint(T, pr, 33.2, 44.4, 37.6, 55.6, fix, 5)
    -- revers du bas
    T:stroke({ 26.0, 56.0, 31.4, 56.0 }, 1.0, "2", { on = on("34vmVM"), xf = fix })
    T:stroke({ 32.6, 56.0, 38.0, 56.0 }, 1.0, "0", { on = on("234vmVM"), xf = fix })
  end

  if v == "A" then
    -- ======== epaules et haut du buste nus
    T:fill({ 28,27.6, 25.2,28.4, 23.8,30.2, 24.0,33.0, "c", 40.0,33.0, "c", 40.2,30.2, 38.8,28.4, 36,27.6 }, "C", { line = "S", t = 2 })
    T:fill({ poly = { 33.6,26, 42,26, 42,34, 33.6,34 }, sharp = true }, "s", { on = on("C") })
    -- ======== robe d'ete : corsage ajuste, jupe evasee jusqu'au genou
    local dress = T:fill({ 24.4,31.2, "c", 28,31.8, 32,32.6, 36,31.8, 39.6,31.2, "c", 39.8,34.4, 39.0,37.2,
      40.8,42, 42.0,48.4, "c", 32,49.2, 22.0,48.4, "c", 23.2,42, 25.0,37.2, 24.2,34.4 }, "3", { line = "0", t = 2 })
    T:fill({ poly = { 32.8,30, 44,30, 44,50, 32.8,50 }, sharp = true }, "2", { clip = dress, on = on("3") })
    T:stroke({ 25.4,33.4, 25.8,36.6, 24.4,42, 23.4,47.0 }, 0.8, "4", { clip = dress, on = on("3") })
    fanPrint(T, dress, 23.6, 33.6, 41.0, 48.0, nil, 11)
    -- couture de la taille, boutons blancs
    T:stroke({ 25.0, 37.3, 32, 37.7, 39.0, 37.3 }, 0.4, "0", { clip = dress })
    for _, by in ipairs({ 34.2, 36.2, 39.6, 42.2, 44.8 }) do
      T:fill({ ell = { 32.0, by, 0.55, 0.55 } }, "W", { line = "2", t = 1, clip = dress })
    end
    -- bretelles fines
    T:stroke({ 27.2, 31.6, 27.6, 28.2 }, 0.6, "0", {})
    T:stroke({ 36.8, 31.6, 36.4, 28.2 }, 0.6, "0", {})
  else
    -- ======== t-shirt creme et gilet en maille ouvert
    T:fill({ 30,28, 27.4,28.6, 25.4,30, 24.8,32.4, 25.2,36.4, 25.0,43.0, "c", 32,43.4, 39.0,43.0, "c",
      38.8,36.4, 39.2,32.4, 38.6,30, 36.6,28.6, 34,28 }, "t", { line = "T", t = 2 })
    T:fill({ poly = { 33.2,28, 42,28, 42,46, 33.2,46 } }, "T", { on = on("t") })
    local cardL = T:fill({ poly = { 30.2,28.4, 27.4,28.6, 25.0,29.8, 24.0,32.4, 24.0,37, 23.4,44.2,
      29.4,44.4, 29.6,38, 29.8,32.6 }, sharp = true }, "K", { line = "P", t = 2 })
    local cardR = T:fill({ poly = { 33.8,28.4, 36.6,28.6, 39.0,29.8, 40.0,32.4, 40.0,37, 40.6,44.2,
      34.6,44.4, 34.4,38, 34.2,32.6 }, sharp = true }, "p", { line = "P", t = 2 })
    T:stroke({ 25.2,31, 25.0,37, 24.7,43 }, 1.0, "k", { clip = cardL, on = on("K") })
    T:stroke({ 28.8,33, 28.7,38, 28.5,43.4 }, 0.8, "p", { clip = cardL, on = on("K") })
    T:stroke({ 35.2,33, 35.3,38, 35.5,43.4 }, 0.8, "K", { clip = cardR, on = on("p") })
    T:stroke({ 23.8,43.0, 29.4,43.1 }, 1.1, "p", { clip = cardL, on = on("Kk") })
    T:stroke({ 34.6,43.1, 40.2,43.0 }, 1.1, "P", { clip = cardR, on = on("pK") })
    -- petits boutons du gilet
    for _, by in ipairs({ 34.0, 37.4, 40.6 }) do
      T:fill({ ell = { 28.9, by, 0.45, 0.45 } }, "u", { clip = cardL })
    end
  end

  -- ======== cou et collier
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,29.4, 29.8,29.4 }, sharp = true }, "s", { line = "S", t = 2 })
  T:fill({ poly = { 29.8,22.5, 34.2,22.5, 34.2,26.6, 29.8,26.6 }, sharp = true }, "S", { on = on("s") })
  if v == "A" then
    T:fill({ poly = { 29.8,27.4, 31.6,27.4, 31.6,29.4, 29.8,29.4 }, sharp = true }, "C", { on = on("s") })
    T:stroke({ 29.6, 27.6, 32, 30.0, 34.4, 27.6 }, 0.34, "y", {})
    T:fill({ ell = { 32.0, 30.5, 0.5, 0.6 } }, "y", { line = "8", t = 1 })
  else
    T:stroke({ 29.4,28.6, 32,30.0, 34.6,28.6 }, 0.9, "T", { on = on("sSC") })
  end

  -- ======== bras exterieur (cote lumiere, sa main droite)
  if v == "A" then
    -- la main posee sur le sac
    T:stroke({ 24.8, U(29.6), 23.9, U(35.4), 24.8, 41.4 }, { 3.0, 2.6 }, "C", { line = "S", t = 2, xf = fix })
    T:stroke({ 24.0, U(30.6), 23.4, U(34.6) }, 0.7, "L", { on = on("C"), xf = fix })
  else
    local hx, hy = 19.4 - f.wx, U(24.0) + f.wy
    T:fill({ ell = { hx, hy, 2.0, 2.6, -f.wx * 7 } }, "C", { line = "S", t = 2, xf = fix })
    T:stroke({ hx + 1.6, hy + 1.0, hx + 2.9, hy - 0.2 }, 1.2, "C", { line = "S", t = 1, xf = fix })
    T:fill({ ell = { hx - 0.8, hy - 0.4, 0.9, 1.4, -f.wx * 7 } }, "L", { on = on("C"), xf = fix })
    T:stroke({ hx + 0.3, hy - 2.0, hx + 0.3, hy - 0.6 }, 0.6, "s", { on = on("CL"), xf = fix })
    T:stroke({ hx - 0.8, hy - 1.8, hx - 0.8, hy - 0.6 }, 0.6, "s", { on = on("CL"), xf = fix })
    local wx, wy = hx + 0.4, hy + 2.4
    T:stroke({ 25.0, U(30.4), 21.6, U(33.6), 20.6 - f.wx * 0.4, U(31.0), wx, wy }, { 4.4, 3.8 }, "K", { line = "P", t = 2, xf = fix })
    T:stroke({ 23.6, U(31.0), 21.8, U(32.6) }, 0.9, "k", { on = on("K"), xf = fix })
    T:stroke({ wx - 2.0, wy + 0.6, wx + 2.0, wy + 0.0 }, 1.2, "p", { on = on("K"), xf = fix })
  end

  -- ======== bras interieur (cote ombre, sa main gauche)
  local hand = { 46.0, 40.0 }
  if v == "A" then
    if couple then
      T:stroke({ 39.2, U(29.6), 41.8, U(34.6), 44.4, 38.6 }, { 2.9, 2.5 }, "s", { line = "S", t = 2, xf = fix })
    else
      T:stroke({ 39.2, U(29.6), 40.6, U(35.4), 41.2, 41.2 }, { 2.9, 2.5 }, "s", { line = "S", t = 2, xf = fix })
      hand = { 41.4, 42.4 }
    end
  else
    if couple then
      T:stroke({ 39.4, U(30.6), 42.0, U(34.8), 44.2, 38.6 }, { 4.4, 3.6 }, "p", { line = "P", t = 2, xf = fix })
      T:stroke({ 42.6, 37.0, 45.0, 38.8 }, 1.2, "P", { on = on("p"), xf = fix })
    else
      T:stroke({ 39.4, U(30.6), 41.8, U(36.0), 42.6, 41.8 }, { 4.4, 3.8 }, "p", { line = "P", t = 2, xf = fix })
      T:stroke({ 40.8, 41.2, 44.2, 41.6 }, 1.2, "P", { on = on("p"), xf = fix })
      hand = { 42.8, 43.4 }
    end
  end
  T:fill({ ell = { hand[1], hand[2], 1.8, 1.7, 30 } }, "s", { line = "S", t = 2, xf = fix })
  T:fill({ ell = { hand[1] - 0.4, hand[2] - 0.6, 0.7, 0.45 } }, "C", { on = on("s"), xf = fix })

  -- ======== A : sac rond rouge facon croco, en bandouliere
  if v == "A" then
    T:stroke({ 37.0, 28.4, 33.0, 33.6, 29.6, 38.6, 27.6, 41.2 }, 0.55, "q", {})
    local bag = T:fill({ ell = { 27.4, 44.2, 3.1, 3.0 } }, "R", { line = "Q", t = 2, xf = fix })
    T:fill({ ell = { 28.6, 45.4, 2.6, 2.4 } }, "q", { clip = bag, on = on("R"), xf = fix })
    T:fill({ ell = { 26.4, 43.0, 1.3, 1.1 } }, "j", { clip = bag, on = on("R"), xf = fix })
    -- ecailles : petite trame de traits sombres
    for gy = 41.8, 46.6, 1.2 do
      for gx = 25.0 + ((gy * 10) % 2) * 0.6, 30.0, 1.4 do
        T:stroke({ gx, gy, gx + 0.7, gy }, 0.28, "q", { clip = bag, on = on("Rj"), xf = fix })
        T:stroke({ gx, gy, gx + 0.7, gy }, 0.28, "Q", { clip = bag, on = on("q"), xf = fix })
      end
    end
    -- fermoir dore et la main posee dessus
    T:fill({ poly = { 26.8, 41.0, 28.0, 41.0, 28.0, 42.0, 26.8, 42.0 }, sharp = true }, "y", { line = "M", t = 1, xf = fix })
    T:fill({ ell = { 25.2, 42.0, 1.7, 1.6, -20 } }, "C", { line = "S", t = 2, xf = fix })
    T:fill({ ell = { 24.8, 41.5, 0.7, 0.45 } }, "L", { on = on("C"), xf = fix })
  end

  -- ======== oreilles et puces, tete
  T:fill({ ell = { 22.2, 18.6, 1.5, 2.2 } }, "C", H({ line = "S", t = 2 }))
  T:fill({ ell = { 41.8, 18.6, 1.5, 2.2 } }, "s", H({ line = "S", t = 2 }))
  T:fill({ 22.4,16, 23.2,11, 27,7.6, 32,6.8, 37,7.6, 40.8,11, 41.6,16, 41.2,21, 39.2,25,
    36,27.2, 32,28.0, 28,27.2, 24.8,25, 22.8,21 }, "C", H({ line = "S", t = 2 }))
  T:fill({ 38.6,12, 43,12, 43,24, 39,27.6, 35,28.8, 38.8,24.4, 39.9,19.4, 39.6,15 }, "s", H({ on = on("C") }))
  T:stroke({ 23.6,17.5, 23.8,21, 25.2,24.2 }, 0.9, "L", H({ on = on("C") }))
  -- cheveux tires en arriere vers le chignon, raie de cote
  T:fill({ 21.8,17.6, 21.4,12.6, 23.4,8.4, 27.4,5.4, 32,4.6, 36.8,5.4, 40.6,8.4, 42.6,12.6, 42.2,17.6,
    40.8,14.0, 38.6,11.2, 35.6,10.0, 32.6,10.6, 29.4,11.8, 26.6,12.4, 24.4,14.0, 23.2,17.6 }, "N", H({ line = "B", t = 2 }))
  T:stroke({ 35.4, 5.4, 35.0, 8.8, 33.6, 10.4 }, 0.7, "b", H({ on = on("N") }))
  T:stroke({ 24.2, 11.0, 27.4, 7.8, 31.4, 6.4 }, 1.0, "n", H({ on = on("N") }))
  T:stroke({ 25.6, 12.6, 28.6, 10.8, 32.0, 10.0 }, 0.7, "n", H({ on = on("N") }))
  T:fill({ 37, 5, 44, 9, 44, 18, 41.6, 16, 39.8, 11.6, 36.8, 9.6 }, "b", H({ on = on("Nn") }))

  -- ======== contour de silhouette
  T:silhouette("O", 2)

  -- ======== meches echappees (fines, sans contour) et puces d'oreilles
  local w = f.wisp or 0
  T:stroke({ 23.0, 12.6, 22.2 - w, 15.6, 22.8 - w, 18.6, 22.0 - 2 * w, 21.4 }, 0.45, "b", H({}))
  T:stroke({ 41.0, 12.6, 41.8 + w, 15.6, 41.2 + 2 * w, 18.2 }, 0.45, "B", H({}))
  T:fill({ ell = { 22.1, 21.0, 0.7, 0.7 } }, "9", H({ line = "8", t = 1 }))
  T:fill({ ell = { 41.9, 21.0, 0.7, 0.7 } }, "8", H({}))

  -- ======== visage
  T.xf = nil
  local ey = 18 + math.floor(d + 0.5)
  for i, ex in ipairs({ 27, 35 }) do
    if f.laugh then
      T:stroke({ ex - 0.4, ey + 1.8, ex + 1, ey + 0.6, ex + 2.4, ey + 1.8 }, 0.9, "E", {})
    else
      local eye = T:fill({ ell = { ex + 1, ey + 1.5, 1.05, 1.55 } }, "E", {})
      T:fill({ poly = { ex, ey, ex + 1, ey, ex + 1, ey + 1, ex, ey + 1 }, sharp = true }, "W", { clip = eye })
      local ox = (i == 1) and -1 or 1
      T:stroke({ ex + 1 + ox * 0.9, ey + 0.4, ex + 1 + ox * 1.5, ey + 0.1 }, 0.6, "E", {})
    end
  end
  T:stroke({ 25.8, ey - 2.2, 27.8, ey - 3.0, 29.6, ey - 2.4 }, 0.6, "b", { on = on("CsL") })
  T:stroke({ 34.4, ey - 2.4, 36.2, ey - 3.0, 38.2, ey - 2.2 }, 0.6, "b", { on = on("CsL") })
  T:fill({ ell = { 25.2, ey + 4.2, 1.6, 0.9 } }, "1", { on = on("CL") })
  T:fill({ ell = { 38.8, ey + 4.2, 1.5, 0.9 } }, "1", { on = on("Cs") })
  T:stroke({ 32.6, ey + 2.4, 33.0, ey + 3.4 }, 0.7, "s", { on = on("C") })
  -- grand sourire lumineux
  local lips = T:fill({ poly = { 29.2, ey + 4.7, 34.8, ey + 4.7, 34.2, ey + 6.0, 33.1, ey + 6.9, 32, ey + 7.2,
    30.9, ey + 6.9, 29.8, ey + 6.0 } }, "r", { on = on("Cs1L") })
  local mouth = T:fill({ poly = { 29.9, ey + 5.0, 34.1, ey + 5.0, 33.5, ey + 5.9, 32.6, ey + 6.5, 31.4, ey + 6.5,
    30.5, ey + 5.9 } }, "i", { clip = lips })
  T:fill({ ell = { 32.0, ey + 6.4, 1.2, 0.55 } }, "6", { clip = mouth })

  return T.cv
end

-- Attente : l'expression de reference (yeux rieurs) sur les 4 frames ;
-- respiration (1 pixel natif par cran) et meches qui bougent
local VARIANT = "A"
local FRAMES = {
  { name = "attente1", dy = 0,    wisp = 0,    laugh = true },
  { name = "attente2", dy = -1/3, wisp = 0.35, laugh = true },
  { name = "attente3", dy = -2/3, wisp = 0.7,  laugh = true },
  { name = "attente4", dy = -1/3, wisp = 0.2,  laugh = true },
}
for _, f in ipairs(FRAMES) do f.wx, f.wy = 0, 0 end

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(VARIANT, true, f) } } }
end
local pal = {}
for _, l in ipairs(PAL_COMMON) do pal[#pal + 1] = l end
for _, l in ipairs(PAL[VARIANT]) do pal[#pal + 1] = l end
pal[#pal + 1] = ""

px.writePxs(app.params.out .. "/npc_chatchoux.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "chatChoux (salon de la maison de la Moselle) : attente (respiration, yeux rieurs, main dans celle de Choupisson), genere par chatchoux.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x288, affiche 64x96 (Sprites.ts drawWidth/drawHeight), bas des pieds ligne 60 (centre 48 + rayon 12).",
  },
  palette = table.concat(pal, "\n"),
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_chatchoux.pxs")

end)