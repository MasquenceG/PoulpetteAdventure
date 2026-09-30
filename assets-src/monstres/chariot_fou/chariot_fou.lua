-- Chariot fou : vehicule autonome de test sans conducteur, monstre de DLR
-- (GAME_DESIGN.md, section 2). Chargeur telegraphie verrouille nord-sud :
-- gare (immobile), il s'agrandit 0,5 s (le moteur agrandit la frame 1 de
-- 20 % pendant le telegraphe), puis fonce le long de la route et freine.
--
--   .\ase.ps1 lua assets-src\monstres\chariot_fou\chariot_fou.lua --out assets-src\monstres\chariot_fou
--   (ECRASE monster_chariot_fou.pxs : ne plus le relancer apres retouche manuelle)
--
-- Creation originale (30/09/2026), pas de fiche modele. Une petite navette
-- d'essai carree vue de trois-quarts face (dessus et face avant) : caisse
-- jaune de vehicule d'essai (#e0a92b, la teinte du placeholder : le test de
-- fumee la compte a l'ecran), toit avec un lidar et un gyrophare orange,
-- pare-brise sombre derriere lequel on devine un volant... et personne ;
-- deux gros phares ronds (l'air mignon d'une petite voiture), calandre,
-- pare-chocs a bandes jaunes et noires, quatre roues qui depassent.
--
-- Il ne roule que vers le haut ou le bas : Monster.faceLeft ne change donc
-- jamais, pas de miroir. 4 frames de roulage (Monster.drawSprite :
-- frameAt(t, 4, 14) en charge ; frame 1 a l'arret, au telegraphe et au
-- repos) : stries des pneus qui defilent, caisse qui vibre d'un pixel natif,
-- gyrophare allume une frame sur deux (clignote en charge).
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_chariot_fou.png", 4, 144, 144, 48, 48)). Coordonnees en unites
-- d'affichage (0..48), peintes x3 par px.tracer. Collision :
-- MONSTER_KINDS.chariot_fou 26x40, rayon max/2 = 20 autour du centre 24 :
-- bas des roues sur la ligne 44.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Chariot fou : palette locale (redefinit des lettres pour CE fichier seulement)",
  "z #2a1c24    # contour (prune commun)",
  "1 #f7d774    # caisse jaune : lumiere",
  "2 #e0a92b    # caisse : base (couleur du placeholder)",
  "3 #b47f1d    # caisse : ombre",
  "4 #7d5415    # caisse : ombre profonde",
  "k #2f2a33    # bandes noires, calandre, pneus",
  "K #4a4550    # pneus : flanc, stries",
  "j #686270    # jantes",
  "v #2c3b52    # pare-brise",
  "V #5a7896    # pare-brise : reflet",
  "u #8fb0cc    # pare-brise : reflet clair",
  "s #9aa0a8    # volant, lidar : metal",
  "S #666c76    # metal : ombre",
  "f #fff3c4    # phares",
  "F #f2cf6a    # phares : bord",
  "o #ff9a2a    # gyrophare allume",
  "O #ffd08a    # gyrophare : eclat",
  "q #b5652a    # gyrophare eteint",
  "c #5fe0e8    # lidar : bande lumineuse",
  "",
}, "\n")

local X0, X1 = 11, 37          -- largeur de la caisse
local ROOF0, ROOF1 = 8, 25.5   -- toit (vu de dessus)
local FACE1 = 41               -- bas de la face avant (pare-chocs)

local function buildFrame(f)
  local T = px.tracer(FW, FH, K)
  local body = function(x, y) return x, y + f.dy end

  -- ---- roues : quatre pneus qui depassent de chaque cote (fixes au sol)
  local function wheel(x0, y0, x1, y1)
    local w = T:fill({ poly = { x0, y0, x1, y0, x1, y1, x0, y1 }, sharp = true }, "K", { line = "z", t = 2 })
    -- stries du pneu, qui defilent vers le bas
    for i = -2, 6 do
      local yy = y0 + i * 8 / 3 + f.tread
      T:fill({ poly = { x0, yy, x1, yy, x1, yy + 2 / 3, x0, yy + 2 / 3 }, sharp = true }, "k", { clip = w, on = on("K") })
    end
    return w
  end
  wheel(8.4, 13.2, 12.2, 20.8)
  wheel(35.8, 13.2, 39.6, 20.8)
  wheel(8.4, 35.2, 12.6, 44)
  wheel(35.4, 35.2, 39.6, 44)

  T.xf = body
  -- ---- caisse : toit + face avant d'un seul bloc
  -- rectangle a coins arrondis (liste plate de points, polygone net)
  local function rrect(x0, y0, x1, y1, r)
    local p = {}
    local function corner(cx, cy, a0)
      for i = 0, 6 do
        local a = math.rad(a0 + 90 * i / 6)
        p[#p + 1] = cx + math.cos(a) * r; p[#p + 1] = cy + math.sin(a) * r
      end
    end
    corner(x1 - r, y0 + r, -90); corner(x1 - r, y1 - r, 0); corner(x0 + r, y1 - r, 90); corner(x0 + r, y0 + r, 180)
    return { poly = p, sharp = true }
  end
  local box = T:fill(rrect(X0, ROOF0, X1, FACE1, 3.2), "2", { line = "z", t = 2 })
  -- toit plus clair (face tournee vers la lumiere), bord du toit plus sombre
  -- a droite, arete entre le toit et la face avant
  T:fill(rrect(X0, ROOF0, X1, ROOF1 + 3, 3.2), "1", { clip = box, on = on("2") })
  T:fill({ poly = { X0, ROOF1, X1 + 1, ROOF1, X1 + 1, ROOF1 + 4, X0, ROOF1 + 4 }, sharp = true }, "2", { clip = box, on = on("1") })
  T:fill({ poly = { X1 - 2, ROOF0 + 2, X1 + 1, ROOF0 + 2, X1 + 1, ROOF1, X1 - 2, ROOF1 }, sharp = true }, "2", { clip = box, on = on("1") })
  T:stroke({ X0 + 2.4, ROOF0 + 2.4, X0 + 2.4, ROOF1 - 2, "c", X1 - 3.6, ROOF1 - 2 }, 0.7, "2", { clip = box, on = on("1") })
  T:stroke({ X0 + 0.4, ROOF1 + 0.2, X1 - 0.4, ROOF1 + 0.2 }, 0.8, "4", { clip = box })
  -- face avant : ombre a droite
  T:fill({ poly = { X1 - 3.2, ROOF1, X1 + 1, ROOF1, X1 + 1, FACE1 + 1, X1 - 3.2, FACE1 + 1 }, sharp = true }, "3", { clip = box, on = on("2") })

  -- ---- pare-brise : vitre sombre, un volant... et personne
  local glass = T:fill({ poly = { X0 + 2.2, ROOF1 + 1.2, X1 - 2.2, ROOF1 + 1.2, X1 - 2.6, ROOF1 + 7, X0 + 2.6, ROOF1 + 7 }, sharp = true }, "v", { line = "z", t = 1 })
  -- volant, cote gauche (et personne derriere)
  T:fill({ ell = { 18.3, ROOF1 + 4.9, 2.9, 1.7 } }, "s", { clip = glass })
  T:fill({ ell = { 18.3, ROOF1 + 4.9, 1.6, 0.7 } }, "v", { clip = glass })
  T:stroke({ 18.3, ROOF1 + 5.8, 18.3, ROOF1 + 7.4 }, 1.0, "S", { clip = glass })
  -- reflets en biais sur la droite de la vitre
  T:stroke({ 26.4, ROOF1 + 6.8, 29.6, ROOF1 + 1.6 }, 1.2, "V", { clip = glass, on = on("v") })
  T:stroke({ 29.4, ROOF1 + 6.8, 31.8, ROOF1 + 3.0 }, 0.7, "u", { clip = glass, on = on("v") })

  -- ---- phares ronds, calandre
  local FY = 35.4
  for _, hx in ipairs({ 15.6, 32.4 }) do
    T:fill({ ell = { hx, FY, 2.5, 2.5 } }, "F", { line = "z", t = 2 })
    T:fill({ ell = { hx + 0.2, FY + 0.2, 1.6, 1.6 } }, "f", { on = on("F") })
  end
  T.xf = nil
  for _, hx in ipairs({ 14, 31 }) do
    local by = math.floor(FY - 1 + f.dy + 0.5)
    T:fill({ poly = { hx, by - 0.6, hx + 1, by - 0.6, hx + 1, by + 0.4, hx, by + 0.4 }, sharp = true }, "W", { on = on("fF") })
  end
  T.xf = body
  local grille = T:fill({ poly = { 20.2, 33.6, 27.8, 33.6, 27.8, 37.4, 20.2, 37.4 }, sharp = true }, "k", { line = "z", t = 1 })
  T:stroke({ 21, 35.5, 27, 35.5 }, 0.7, "K", { clip = grille })

  -- ---- pare-chocs a bandes jaunes et noires
  local bump = T:fill({ poly = { X0 - 0.6, 38.4, X1 + 0.6, 38.4, X1 + 0.6, 42.2, X0 - 0.6, 42.2 }, sharp = true }, "2", { line = "z", t = 2 })
  for i = -1, 8 do
    local bx = X0 + i * 3.6
    T:fill({ poly = { bx, 42.4, bx + 1.8, 42.4, bx + 3.6, 38.2, bx + 1.8, 38.2 }, sharp = true }, "k", { clip = bump, on = on("2") })
  end
  T:stroke({ X0 + 0.4, 39.2, X1 - 0.4, 39.2 }, 0.6, "1", { clip = bump, on = on("2") })

  -- ---- « TEST » peint sur le toit, en lettres de 3x5 unites calees sur la grille
  T.xf = nil
  local GLYPH = {
    T = { "###", ".#.", ".#.", ".#.", ".#." },
    E = { "###", "#..", "##.", "#..", "###" },
    S = { ".##", "#..", ".#.", "..#", "##." },
  }
  local tx0, ty0 = 17, 17.6 + f.dy
  for i, ch in ipairs({ "T", "E", "S", "T" }) do
    local g = GLYPH[ch]
    for r = 1, 5 do
      for c = 1, 3 do
        if g[r]:sub(c, c) == "#" then
          local x, y = tx0 + (i - 1) * 4 + c - 1, ty0 + r - 1
          T:fill({ poly = { x, y, x + 1, y, x + 1, y + 1, x, y + 1 }, sharp = true }, "3", { on = on("12") })
        end
      end
    end
  end
  T.xf = body

  -- ---- lidar sur le toit (galet sombre, bande cyan) et gyrophare
  local lx, ly = 22, 13.8
  local lid = T:fill({ poly = { lx - 3.4, ly - 2.4, lx + 3.4, ly - 2.4, lx + 3.4, ly + 0.4, "c", lx, ly + 2.1, lx - 3.4, ly + 0.4 } }, "k", { line = "z", t = 2 })
  T:stroke({ lx - 3, ly - 0.3, lx, ly + 0.9, lx + 3, ly - 0.3 }, 0.8, "c", { clip = lid })
  T:fill({ ell = { lx, ly - 2.4, 3.4, 1.6 } }, "s", { line = "z", t = 2 })
  T:fill({ ell = { lx - 1, ly - 2.8, 1.5, 0.6 } }, "W", { on = on("s") })
  -- gyrophare
  local gx, gy = 30.6, 11.6
  local beacon = f.beacon and "o" or "q"
  T:fill({ ell = { gx, gy + 1.1, 2.1, 1.0 } }, "k", { line = "z", t = 1 })
  T:fill({ gx - 1.6, gy + 1, gx - 1.4, gy - 1, gx, gy - 2.1, gx + 1.4, gy - 1, gx + 1.6, gy + 1 }, beacon, { line = "z", t = 2 })
  if f.beacon then
    T:fill({ ell = { gx - 0.5, gy - 0.6, 0.7, 0.8 } }, "O", { on = on("o") })
  end

  T.xf = nil
  return T.cv
end

local FRAMES = {
  { name = "roule1", tread = 0,     dy = 0,      beacon = true },
  { name = "roule2", tread = 2 / 3, dy = -1 / 3, beacon = false },
  { name = "roule3", tread = 4 / 3, dy = 0,      beacon = true },
  { name = "roule4", tread = 2,     dy = -1 / 3, beacon = false },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 70, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_chariot_fou.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Chariot fou (DLR) : roulage, gyrophare qui clignote, genere par chariot_fou.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight), bas des roues ligne 44 (centre 24 + rayon 20).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "roule", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_chariot_fou.pxs")

end)
