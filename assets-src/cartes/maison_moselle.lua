-- maison_moselle.lua : palette et souvenirs communs aux pieces peintes de la
-- maison de chatChoux et Choupisson (Est de la Moselle frontaliere) : salon,
-- couloir, chambre du couple, chambre de Poulpette, deuxieme chambre, bureau.
--
--   local H = dofile(DIR .. "/../maison_moselle.lua")(px, I)
--
-- Pas de marqueur @livrable : charge par les scripts des pieces.
-- Brief de decor : narrative-designer (08/10/2026). Fil rouge de la maison :
-- une touche de turquoise sombre (la mer, Poulpette) et une de rouge pomme (le
-- pommier du jardin) dans chaque piece ; lumiere de fin d'apres-midi, en haut
-- a gauche ; chene miel, ecru chaud, lin, laine, cuivre, ceramique.
--
-- Interdits (GAME_DESIGN, brief §7) : aucun motif de chat ni de chouette, aucun
-- cube, aucun nom propre lisible (sauf « DLR », « MOIEN », « 44 »), photos =
-- silhouettes humaines generiques (2 tetes rondes), Poulpette seulement sur
-- la photo sepia (decision de l'utilisateur, doute 1).

return function(px, I)
local C = px.hex
local H = {}

-- ------------------------------------------------------------------ palette
H.OUT = C("2a1c24")      -- bord exterieur des murs
H.LINE = C("33262a")     -- contour des objets (brun-prune, jamais noir)
local P = {
  -- parquet chene miel a grandes lames
  wood = { C("8a5d33"), C("a87745"), C("c08d52"), C("d6a466") },
  woodTones = { C("c08d52"), C("bb884e"), C("c69457"), C("b9854b") },
  woodJoint = C("845830"), woodGrain = C("ac7a46"), woodKnot = C("7a4f2a"), woodLt = C("cd9b5d"),
  -- murs ecru chaud
  paint = { C("d8c79f"), C("e4d6b3"), C("efe4c8"), C("f6eedb") },
  cap = C("b9a683"), capLt = C("c9b794"), miter = C("a9966f"),
  side = { C("dccdaa"), C("e7dbbd") },
  rail = { C("a0743f"), C("c4955a"), C("deb57c") },          -- cimaise bois clair
  plinth = { C("cfc5ae"), C("f1ebdc"), C("faf6ec") },         -- plinthes blanches
  bottom = { C("bdae8c"), C("d4c6a4"), C("e1d5b6") },
  -- fil rouge
  teal = { C("1d4f55"), C("2a6a70"), C("3a8487"), C("5aa5a2") },     -- turquoise sombre
  apple = { C("7e2018"), C("a52a20"), C("c63b2c"), C("e2654c") },    -- rouge pomme
  mustard = { C("8f6418"), C("b8861f"), C("d3a332"), C("e9c463") },
  copper = { C("7c4220"), C("a35c2c"), C("c47a3e"), C("e3a266") },
  cream = { C("c9bfa6"), C("e0d8c3"), C("efe9d9"), C("fbf8ef") },
  linen = { C("b8a98a"), C("cfc1a1"), C("e2d6ba"), C("eee6d0") },
  green = { C("2f4a2a"), C("3e6634"), C("568a45"), C("7fb25f") },   -- feuillage
  sage = { C("6f7f63"), C("8a9a7c"), C("a7b597"), C("c3cfb3") },
  grey = { C("4c5258"), C("6c737a"), C("969da3"), C("c0c6ca") },
  anth = { C("2b2e33"), C("3c4047"), C("4f545c"), C("666c75") },     -- anthracite doux
  brass = { C("8a6a24"), C("b38f3a"), C("d6b45a"), C("f0d98c") },
  gold = { C("8f6a1e"), C("b8902e"), C("dcb548"), C("f2d97a") },
  sepia = { C("5e4630"), C("8c6d48"), C("b89a6c"), C("e3cfa2") },
  skin = { C("eec09c"), C("c48b62"), C("dba57e") },
  sky = { C("f4cf86"), C("f8dea2"), C("fbe9bf"), C("cfe3e8") },     -- ciel dore de 17 h
  glass = { C("9fc2c9"), C("c4dcdd") },
  white = C("fbf8f0"),
}
H.P = P

-- teintes reservees : sprites que les tests de fumee comptent a l'ecran, et
-- couleurs du rendu par tuiles (placeholders) des pieces de la maison
H.FORBID = {
  -- PNJ (placeholders et sprites livres)
  c77dba = "placeholder chatChoux", ["2a1a2e"] = "placeholder chatChoux (yeux)",
  ["4a8fb8"] = "placeholder Choupisson", ["0f1f2a"] = "placeholder Choupisson (yeux)",
  -- sprites livres de chatChoux (robe, cheveux, peau, sac) et de Choupisson
  -- (t-shirt, cheveux, peau), comptes a l'ecran par smoke_pnj_moselle.mjs
  c3d1db = "chatChoux (robe)", ["93a6b6"] = "chatChoux (robe)", ["966038"] = "chatChoux (cheveux)",
  f3c8aa = "chatChoux (peau)", dc3a30 = "chatChoux (sac)",
  e89a32 = "Choupisson (t-shirt)", f6bd55 = "Choupisson (t-shirt)", ["59392a"] = "Choupisson (cheveux)",
  eebf9e = "Choupisson (peau)",
  f08a3c = "Bebe-Poulpette", ffb36e = "Bebe-Poulpette", d66c2c = "Bebe-Poulpette", b4501e = "Bebe-Poulpette",
  c47a78 = "Bebe-Poulpette", ["8a4650"] = "Bebe-Poulpette", ff8f9a = "Bebe-Poulpette",
  ["3fb3c4"] = "Bebe-Poulpette (noeud)", ["23808f"] = "Bebe-Poulpette (noeud)", ["9be3ea"] = "Bebe-Poulpette (noeud)",
  ["4a2a14"] = "placeholder Bebe-Poulpette (yeux)",
  d6a66c = "Petit-Choupisson", ["8a5c34"] = "Petit-Choupisson", f1d9b4 = "Petit-Choupisson", fcefd8 = "Petit-Choupisson",
  ["5a3820"] = "Petit-Choupisson", dcb88e = "Petit-Choupisson", b98451 = "Petit-Choupisson", a4675a = "Petit-Choupisson",
  b88f66 = "Petit-Choupisson", cc8b78 = "Petit-Choupisson", f0d8a8 = "Petit-Choupisson",
  c9915a = "placeholder Petit-Choupisson", ["3a2617"] = "placeholder Petit-Choupisson (yeux)",
  -- tuiles des pieces (rendu de repli)
  c8a878 = "Tile.Floor", e8e4da = "Tile.WallWhite", ["3a3d42"] = "Tile.Sofa", ["7a7f87"] = "Tile.TvStand",
  ["4a6b7a"] = "Tile.Chair", c9a06a = "Tile.DinerTable", ["8a9aa6"] = "Tile.Shelf", ["8a7a66"] = "Tile.DoorStairs",
  ["8a6a44"] = "Tile.DoorRoom", c4c9cf = "Tile.KitchenUnit", ["3f9fb8"] = "Tile.SeaRug", d96b8a = "Tile.Bed",
  ["5a4a38"] = "Tile.StudyDesk", ["5a3a20"] = "Tile.Exit",
  -- etiquettes placeholder des pieces (drawMoselleInteriorDecor)
  f2e6c8 = "photos placeholder", c8d8e8 = "photos placeholder", ["8a5a3a"] = "photos placeholder",
  ["4a7a5a"] = "photos placeholder", ["4a6a9a"] = "photos placeholder", b6bcc2 = "clavier placeholder",
}
--- Copie de H.FORBID sans les cles donnees (le bureau garde #15171a/#8a9096).
function H.forbid(extra)
  local t = {}
  for k, v in pairs(H.FORBID) do t[k] = v end
  for k, v in pairs(extra or {}) do t[k] = v end
  return t
end

-- ------------------------------------------------------------------ sol et murs
function H.parquet(R, o)
  o = o or {}
  return I.planks(px, {
    W = R.W, rowH = o.rowH or 9, minL = o.minL or 64, maxL = o.maxL or 150, seed = o.seed or 7101,
    tones = o.tones or P.woodTones, joint = o.joint or P.woodJoint, lt = o.lt or P.woodLt,
    grain = o.grain or P.woodGrain, knot = o.knot or P.woodKnot, oy = R.FY0,
  })
end

function H.walls(R, o)
  o = o or {}
  local w = {
    cap = P.cap, capLt = P.capLt, miter = P.miter, paint = o.paint or P.paint, lower = o.lower,
    rail = o.rail or P.rail, railY = o.railY, plinth = o.plinth or P.plinth, bottom = o.bottom or P.bottom,
    side = o.side or P.side, sideLower = o.sideLower, pattern = o.pattern,
  }
  R:paintWalls(I.wallPainter(px, R, w), H.OUT, P.miter)
end

-- ------------------------------------------------------------------ vues par la fenetre
--- Ciel dore de fin d'apres-midi + cime d'un pommier (pommes rouges) a droite.
function H.viewGarden(apples)
  return function(d, x0, y0, x1, y1)
    local h = y1 - y0
    for y = y0, y1 do
      local t = (y - y0) / math.max(1, h)
      local c = (t < 0.3) and P.sky[3] or ((t < 0.65) and P.sky[2] or P.sky[1])
      d.h(x0, x1, y, c)
    end
    -- collines lointaines bleutees puis cime de l'arbre fruitier
    for x = x0, x1 do
      local hh = math.floor(2 + 1.5 * math.sin((x - x0) * 0.21) + math.sin((x - x0) * 0.07))
      d.v(x, y1 - hh, y1, C("b6c39a"))
    end
    local w = x1 - x0
    local cx, cy = x0 + math.floor(w * 0.72), y0 + math.floor(h * 0.62)
    d.e(cx, cy, w * 0.24, h * 0.5, P.green[2])
    d.e(cx - 2, cy - 2, w * 0.17, h * 0.34, P.green[3])
    d.e(cx - 4, cy - 3, w * 0.07, h * 0.14, P.green[4])
    d.e(cx - math.floor(w * 0.22), cy + 2, w * 0.12, h * 0.3, P.green[2])
    if apples then
      for _, a in ipairs({ { 0.62, 0.55 }, { 0.8, 0.7 }, { 0.7, 0.85 }, { 0.88, 0.45 } }) do
        local ax, ay = x0 + math.floor(w * a[1]), y0 + math.floor(h * a[2])
        d.r(ax, ay, ax + 1, ay + 1, P.apple[3]); d.p(ax, ay, P.apple[4])
      end
    end
  end
end

-- ------------------------------------------------------------------ photos et tableaux
--- Paysages des etapes du voyage (cadres de la frise, de la chambre).
H.scenes = {}
function H.scenes.cliff(d, x0, y0, x1, y1)    -- Normandie : falaise blanche, mer, bocage
  local h = y1 - y0
  d.r(x0, y0, x1, y1, C("a9d0e0"))
  d.r(x0, y0 + math.floor(h * 0.45), x1, y1, C("4f8fb0"))
  for x = x0, x1, 3 do d.p(x, y0 + math.floor(h * 0.62) + (x % 2), C("8cc3d8")) end
  local w = x1 - x0
  for x = x0, x0 + math.floor(w * 0.45) do
    local top = y0 + math.floor(h * 0.25) + math.floor((x - x0) * 0.12)
    d.v(x, top, y1, C("ece6d6"))
    d.p(x, top, C("6f9a4a")); d.p(x, top + 1, C("6f9a4a"))
  end
  d.v(x0 + math.floor(w * 0.45), y0 + math.floor(h * 0.3), y1, C("c4bca8"))
end
function H.scenes.pave(d, x0, y0, x1, y1)     -- Luxembourg : rue pavee, facade claire
  local h = y1 - y0
  d.r(x0, y0, x1, y1, C("cfe0e8"))
  d.r(x0 + 1, y0 + 1, x1 - 1, y0 + math.floor(h * 0.62), C("efe4cc"))
  for x = x0 + 3, x1 - 3, 5 do d.r(x, y0 + 3, x + 1, y0 + 5, C("6d7f8c")); d.r(x, y0 + 8, x + 1, y0 + 10, C("6d7f8c")) end
  for y = y0 + math.floor(h * 0.62) + 1, y1 do
    for x = x0, x1 do d.p(x, y, ((x + (y % 2) * 2) % 4 == 0) and C("6e6a64") or C("9a958c")) end
  end
end
function H.scenes.dlr(d, x0, y0, x1, y1)      -- DLR : beton gris, bras robotique orange
  local h = y1 - y0
  d.r(x0, y0, x1, y1, C("b9bcbc"))
  d.r(x0, y0 + math.floor(h * 0.7), x1, y1, C("8d9192"))
  -- halls de beton a fenetres en bandeau
  local w = x1 - x0
  if w > 24 then
    for k = 0, 2 do
      local hx0 = x0 + 2 + k * math.floor(w * 0.18)
      local top = y0 + math.floor(h * (0.25 + 0.1 * k))
      d.r(hx0, top, hx0 + math.floor(w * 0.15), y0 + math.floor(h * 0.7), C("a3a7a8"))
      d.h(hx0 + 1, hx0 + math.floor(w * 0.15) - 1, top + 2, C("6f8ea0"))
      d.h(hx0, hx0 + math.floor(w * 0.15), top, C("cfd2d2"))
    end
    d.h(x0, x1, y0 + math.floor(h * 0.7) + 1, C("e0c12a"))
  end
  local bx = x0 + math.floor((x1 - x0) * 0.75)
  d.r(bx - 2, y0 + math.floor(h * 0.55), bx + 2, y0 + math.floor(h * 0.7), C("5a5f63"))
  d.l(bx, y0 + math.floor(h * 0.55), bx - 4, y0 + 3, C("d9692b"))
  d.l(bx + 1, y0 + math.floor(h * 0.55), bx - 3, y0 + 3, C("d9692b"))
  d.l(bx - 4, y0 + 3, bx + 3, y0 + 2, C("e8873e"))
  d.p(bx + 3, y0 + 3, C("5a5f63"))
end
function H.scenes.chevalement(d, x0, y0, x1, y1)   -- Audun : chevalement rouille, ciel gris
  local h = y1 - y0
  d.r(x0, y0, x1, y1, C("c9cfd2"))
  d.r(x0, y0 + math.floor(h * 0.75), x1, y1, C("9a5a3e"))
  local w = x1 - x0
  if w > 24 then
    -- terril au loin et rangee de maisons de brique
    for x = x0, x0 + math.floor(w * 0.35) do
      local hh = math.floor((math.floor(w * 0.35) - math.abs(x - x0 - math.floor(w * 0.17)) * 2) * 0.3)
      if hh > 0 then d.v(x, y0 + math.floor(h * 0.75) - hh, y0 + math.floor(h * 0.75) - 1, C("6e6660")) end
    end
    for k = 0, 3 do
      local hx = x0 + math.floor(w * 0.62) + k * 6
      d.r(hx, y0 + math.floor(h * 0.55), hx + 4, y0 + math.floor(h * 0.75), C("a8503a"))
      d.h(hx, hx + 4, y0 + math.floor(h * 0.55), C("6a3a2a")); d.p(hx + 2, y0 + math.floor(h * 0.62), C("f2d79a"))
    end
  end
  local cx = x0 + math.floor((x1 - x0) * 0.5)
  d.l(cx - 4, y0 + math.floor(h * 0.75), cx, y0 + 2, C("8a4a2e"))
  d.l(cx + 4, y0 + math.floor(h * 0.75), cx, y0 + 2, C("8a4a2e"))
  d.h(cx - 3, cx + 3, y0 + math.floor(h * 0.45), C("8a4a2e"))
  d.e(cx, y0 + 2, 2, 2, C("6e3a26")); d.p(cx, y0 + 2, C("c9cfd2"))
end
function H.scenes.baie(d, x0, y0, x1, y1)     -- Soller : baie bleue, palmier
  local h = y1 - y0
  d.r(x0, y0, x1, y1, C("f2d79a"))
  d.r(x0, y0 + math.floor(h * 0.45), x1, y1, C("3d8fc4"))
  for x = x0, x1 do
    local hh = math.floor(3 + 2 * math.sin((x - x0) * 0.3))
    d.v(x, y0 + math.floor(h * 0.45) - hh, y0 + math.floor(h * 0.45) - 1, C("8aa070"))
  end
  d.r(x0, y1 - 1, x1, y1, C("ecd29a"))
  local px0 = x0 + 3
  d.v(px0, y0 + 4, y1 - 1, C("7a5a34"))
  d.h(px0 - 3, px0 + 3, y0 + 3, C("3f7a3a")); d.p(px0 - 3, y0 + 4, C("3f7a3a")); d.p(px0 + 3, y0 + 4, C("3f7a3a"))
  d.p(px0, y0 + 2, C("3f7a3a"))
end
function H.scenes.prairie(d, x0, y0, x1, y1)  -- prairie verte (Moselle)
  local h = y1 - y0
  d.r(x0, y0, x1, y1, C("cfe6ea"))
  d.r(x0, y0 + math.floor(h * 0.55), x1, y1, C("7fb25f"))
  for x = x0, x1, 4 do d.p(x, y0 + math.floor(h * 0.75) + (x % 3), C("f2e6a0")) end
  d.e(x0 + 4, y0 + 3, 2, 2, C("f8e08a"))
end
function H.scenes.brique(d, x0, y0, x1, y1)   -- Audun : mur de brique rouge
  for y = y0, y1 do
    for x = x0, x1 do
      local mortar = (y - y0) % 3 == 2 or ((x + ((y - y0) // 3 % 2) * 2) % 5 == 0)
      d.p(x, y, mortar and C("c9b9a0") or C("a8503a"))
    end
  end
end
function H.scenes.mer(d, x0, y0, x1, y1)      -- mer et ciel (Mer des Bulles)
  local h = y1 - y0
  d.r(x0, y0, x1, y1, C("cfe6ea"))
  d.r(x0, y0 + math.floor(h * 0.5), x1, y1, C("3d7fa8"))
  for x = x0 + 1, x1 - 1, 4 do d.p(x, y0 + math.floor(h * 0.7), C("9fd0e0")) end
end
--- Couple sur fond colore (cadres de la chambre) : fond = couleur ou scene.
function H.couplePhoto(bg, o)
  o = o or {}
  return function(d, x0, y0, x1, y1)
    if type(bg) == "function" then bg(d, x0, y0, x1, y1) else d.r(x0, y0, x1, y1, bg) end
    I.couple(d, x0, y0 + (o.dy or 1), x1, y1, {
      skin1 = o.skin1 or P.skin[1], skin2 = o.skin2 or P.skin[2],
      shirt1 = o.shirt1 or P.teal[2], shirt2 = o.shirt2 or P.apple[2], lean = o.lean or 1,
    })
  end
end
--- Photo sepia (ecran de la maison des Guilis) : deux silhouettes serrees
--- devant une guirlande de points chauds, et une petite pieuvre blanche
--- devant elles (decision de l'utilisateur).
function H.sepiaPhoto(d, x0, y0, x1, y1)
  local S = P.sepia
  local w, h = x1 - x0, y1 - y0
  d.r(x0, y0, x1, y1, S[3])
  for y = y0, y0 + math.floor(h * 0.3) do d.h(x0, x1, y, S[4]) end
  -- guirlande de points chauds (le manege, derriere)
  for x = x0 + 1, x1 - 1, 3 do
    local yy = y0 + 2 + math.floor(1.5 * math.sin((x - x0) * 0.5) + 1.5)
    d.p(x, yy, C("f6e7bf"))
  end
  I.couple(d, x0 + 1, y0 + 3, x1 - 1, y1, { skin1 = S[4], skin2 = C("d9bf92"), shirt1 = S[1], shirt2 = S[2], lean = 1 })
  -- petite pieuvre blanche devant eux (dome creme, deux yeux)
  local px0 = x0 + math.floor(w * 0.5) - 2
  local py0 = y1 - 4
  d.s(px0, py0, { ".ccc.", "cecec", "ccccc", "c.c.c" }, { c = C("fbf6e8"), e = C("2a1c24") })
end

-- ------------------------------------------------------------------ petits objets (souvenirs)
--- Livres debout : rangee de dos de teintes distinctes, hauteurs variables,
--- (x0, ybase) = coin bas gauche ; renvoie x de fin.
function H.books(d, x0, yb, list)
  local x = x0
  for _, b in ipairs(list) do
    local w, h, c, band = b[1], b[2], b[3], b[4]
    d.r(x, yb - h + 1, x + w - 1, yb, c)
    d.v(x, yb - h + 1, yb, H.LINE)
    if band then d.h(x + 1, x + w - 1, yb - h + 3, band); d.h(x + 1, x + w - 1, yb - 2, band) end
    x = x + w
  end
  d.v(x, yb - 6, yb, H.LINE)
  return x
end

--- Plante en pot (feuillage en boules), base (cx, yb).
function H.pottedPlant(d, cx, yb, o)
  o = o or {}
  local pot = o.pot or P.apple
  local r = o.r or 3
  d.r(cx - r + 1, yb - 3, cx + r - 1, yb, pot[2]); d.h(cx - r + 1, cx + r - 1, yb - 3, pot[3]); d.p(cx + r - 1, yb - 1, pot[1])
  local L = o.leaf or P.green
  d.e(cx, yb - 3 - r, r, r, L[2]); d.e(cx - 1, yb - 4 - r, r - 1, r - 1, L[3]); d.p(cx - 1, yb - 5 - r, L[4])
  if o.tall then d.e(cx + 1, yb - 6 - r * 2, r - 1, r, L[2]); d.p(cx, yb - 7 - r * 2, L[3]) end
end

--- Mug (cx, yb) : corps, anse a droite, vapeur optionnelle.
function H.mug(d, x, yb, col, steam)
  d.r(x, yb - 4, x + 3, yb, col[2]); d.v(x, yb - 4, yb, col[3]); d.h(x, x + 3, yb - 4, col[3])
  d.p(x + 4, yb - 3, col[1]); d.p(x + 4, yb - 2, col[1])
  d.h(x + 1, x + 2, yb - 4, C("5a3a28"))
  if steam then d.p(x + 1, yb - 6, C("f4efe6")); d.p(x + 2, yb - 7, C("f4efe6")); d.p(x + 1, yb - 8, C("e6e0d6")) end
end

--- Robot gris imprime en 3D (souvenir de DLR), ~8x10, base (x, yb).
function H.robot(d, x, yb)
  local G = P.grey
  d.r(x + 1, yb - 9, x + 6, yb - 5, G[3])                 -- tete
  d.h(x + 1, x + 6, yb - 9, G[4])
  d.p(x + 2, yb - 7, C("4fc0d0")); d.p(x + 5, yb - 7, C("4fc0d0"))   -- yeux de diode
  d.p(x + 3, yb - 10, G[2]); d.p(x + 3, yb - 11, P.apple[3])       -- antenne
  d.r(x + 2, yb - 4, x + 5, yb - 1, G[2]); d.h(x + 2, x + 5, yb - 4, G[3])
  d.p(x + 1, yb - 3, G[2]); d.p(x + 6, yb - 3, G[2])
  d.h(x + 2, x + 2, yb, G[1]); d.h(x + 5, x + 5, yb, G[1])
end

--- Mini alambic en cuivre (Clausen), ~9x11, base (x, yb).
function H.alembic(d, x, yb)
  local Cu = P.copper
  d.e(x + 3, yb - 3, 3, 3, Cu[3]); d.p(x + 2, yb - 5, Cu[4]); d.p(x + 1, yb - 4, Cu[4])
  d.r(x + 2, yb - 9, x + 4, yb - 6, Cu[2]); d.p(x + 2, yb - 8, Cu[3])
  d.l(x + 4, yb - 9, x + 8, yb - 6, Cu[2]); d.v(x + 8, yb - 6, yb - 2, Cu[2])
  d.r(x + 7, yb - 2, x + 9, yb, Cu[1])
  d.h(x, x + 6, yb, Cu[1])
end

--- Fanion tricolore horizontal rouge / blanc / bleu ciel (Luxembourg), mat (x, yb).
function H.pennant(d, x, yb, h)
  h = h or 12
  d.v(x, yb - h, yb, C("6a4a2a"))
  for k = 0, 6 do
    local len = 7 - k
    local yy = yb - h + 1 + k
    local c = (k <= 1) and C("d63a34") or ((k <= 3) and P.white or C("5ab0e0"))
    d.h(x + 1, x + len, yy, c)
  end
end

--- Sifflet de terre blanche a points rouges et verts (Soller), ~8x6.
function H.whistle(d, x, yb)
  d.e(x + 3, yb - 3, 3, 3, P.cream[4]); d.r(x + 6, yb - 3, x + 8, yb - 2, P.cream[3])
  d.p(x + 2, yb - 4, C("cf3a2e")); d.p(x + 4, yb - 2, C("3a8a3a")); d.p(x + 3, yb - 5, C("3a8a3a")); d.p(x + 1, yb - 2, C("cf3a2e"))
  d.h(x + 1, x + 5, yb, P.cream[1])
end

--- Mini tram de bois (Soller), ~12x7.
function H.tram(d, x, yb)
  local Wd = { C("7a4f2a"), C("a87445"), C("cf9a5e") }
  d.r(x, yb - 6, x + 11, yb - 1, Wd[2]); d.h(x, x + 11, yb - 6, Wd[3])
  d.r(x + 1, yb - 5, x + 3, yb - 3, P.glass[2]); d.r(x + 5, yb - 5, x + 7, yb - 3, P.glass[2]); d.r(x + 9, yb - 5, x + 10, yb - 3, P.glass[2])
  d.h(x, x + 11, yb - 2, C("c8402e"))
  d.p(x + 2, yb, Wd[1]); d.p(x + 9, yb, Wd[1]); d.h(x, x + 11, yb - 1, Wd[1])
  d.v(x + 5, yb - 8, yb - 7, C("4a4a4a"))
end

--- Pierre rouille sur socle (Audun), ~8x8.
function H.rustStone(d, x, yb)
  d.r(x, yb - 2, x + 8, yb, C("5a4a3c")); d.h(x, x + 8, yb - 2, C("7a6a58"))
  d.e(x + 4, yb - 5, 3, 3, C("9a4a2e")); d.p(x + 3, yb - 7, C("c4703e")); d.p(x + 2, yb - 6, C("c4703e")); d.p(x + 6, yb - 4, C("6e3220"))
end

--- Toque de diplome posee de biais, ~11x6.
function H.mortarboard(d, x, yb)
  local K = { C("1e2228"), C("2e343c"), C("444c56") }
  d.r(x + 2, yb - 2, x + 7, yb, K[2])
  for k = 0, 3 do d.h(x + k, x + 9 - k + 1, yb - 3 - k, (k == 3) and K[3] or K[2]) end
  d.p(x + 5, yb - 5, P.gold[3]); d.v(x + 9, yb - 4, yb, P.gold[3]); d.p(x + 9, yb + 1, P.gold[2])
end

--- Galet (gris ou peint), ~6x4.
function H.pebble(d, x, yb, col)
  col = col or { C("6c7074"), C("8e9296"), C("b0b4b6") }
  d.e(x + 3, yb - 2, 3, 2, col[2]); d.h(x + 1, x + 3, yb - 3, col[3]); d.h(x + 2, x + 5, yb, col[1])
end

--- Bocal (etiquette sans texte), contenu col, ~6x8.
function H.jar(d, x, yb, col, lid)
  d.r(x, yb - 6, x + 5, yb, P.glass[2])
  d.r(x + 1, yb - 4, x + 4, yb, col)
  d.r(x, yb - 8, x + 5, yb - 7, lid or P.copper[2])
  d.r(x + 1, yb - 3, x + 4, yb - 2, P.cream[4])
  d.p(x, yb - 5, P.white)
end

return H
end
