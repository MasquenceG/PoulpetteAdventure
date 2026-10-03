-- Petit-Choupisson : PNJ de Belval (Luxembourg-Ville). Un jeune herisson
-- trapu, ami de Poulpette et de Choupisson, piquants brun clair ebouriffes
-- (GAME_DESIGN.md, section 2). Creation originale, pas de fiche modele.
--
--   .\ase.ps1 lua assets-src\personnages\petit_choupisson\petit_choupisson.lua --out assets-src\personnages\petit_choupisson
--   (ECRASE npc_petit_choupisson.pxs : ne plus le relancer apres retouche manuelle)
--
-- Meme famille que les PNJ animaux (Petite chouette qui chante : debout,
-- tout rond, vu de face) : une boule de piquants brun clair a pointes
-- pales qui encadre un grand visage-ventre creme, museau pointu et truffe
-- noire brillante, petits yeux noirs, joues roses, petites pattes roses
-- devant le ventre. Ebouriffe : meches de piquants qui retombent en
-- desordre sur le front et trois epis dresses sur le crane. Attente :
-- petit rebond de quelqu'un "toujours un peu presse", les epis ondulent.
--
-- Coordonnees en UNITES MONDE du cadre affiche 64x64, peintes a la
-- resolution native x3 (192x192, px.tracer k = 3). Sprites.ts :
-- S("npc_petit_choupisson.png", 4, 192, 192, 64, 64). Cercle de collision
-- Npc (rayon 12) centre sur le cadre (32, 32) : bas des pattes ligne 44.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 192, 192
local K = 3
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Petit-Choupisson : palette locale (redefinit des lettres pour CE fichier seulement)",
  "j #5a3820    # piquants : ombre profonde (traits entre les piquants)",
  "A #8a5c34    # piquants : ombre",
  "X #b98451    # piquants : base (brun clair du placeholder #c9915a)",
  "x #d6a66c    # piquants : lumiere",
  "Z #f0d8a8    # piquants : pointes pales",
  "q #b88f66    # visage-ventre : ombre profonde",
  "f #dcb88e    # visage-ventre : ombre",
  "F #f1d9b4    # visage-ventre : base",
  "L #fcefd8    # visage-ventre : lumiere",
  "P #a4675a    # pattes, oreilles : ombre",
  "p #cc8b78    # pattes, oreilles : base",
  "k #e8b3a2    # pattes : lumiere, interieur d'oreille",
  "1 #ee9a8a    # joues",
  "i #8e3f3c    # bouche",
  "",
}, "\n")

local CX, CY = 32, 28          -- centre de la boule de piquants

local function buildFrame(f)
  local up = function(x, y) return x, y + f.dy end                  -- tout le corps rebondit
  local fix = function(x, y) return x, y end                        -- pieds au sol
  local T = px.tracer(FW, FH, K, { xf = up })

  -- ---- manteau de piquants : etoile en zigzag autour de la tete, les
  -- pointes s'arretent sur les flancs (le ventre reste lisse)
  -- deux rangs : un rang arriere (plus sombre, decale d'un demi-piquant)
  -- qui bouche les creux du rang avant, pour une boule bien fournie
  local function star(N, rv, len, phase, seed)
    local pts = {}
    for i = 0, N - 1 do
      local a = (i + phase) / N * 2 * math.pi - math.pi   -- 0 = en haut
      local side = math.abs(a)
      local rt = rv + len + 1.4 * math.sin(i * 2.7 + seed) + 0.8 * math.cos(i * 1.3 + seed)   -- longueurs irregulieres
      local rvi = rv
      if side > 2.2 then rt = rv + 0.8; rvi = rv - 0.4 end  -- bas : plus de piquants
      local am = a + math.pi / N                             -- creux entre la pointe i et la suivante
      local bend = 0.14 * math.sin(i * 1.9 + seed)           -- pointes un peu de travers (ebouriffe)
      pts[#pts + 1] = CX + math.sin(a + bend) * rt * 1.08
      pts[#pts + 1] = CY - math.cos(a + bend) * rt
      pts[#pts + 1] = CX + math.sin(am) * rvi * 1.08
      pts[#pts + 1] = CY - math.cos(am) * rvi
    end
    return pts
  end
  local back = T:fill({ poly = star(18, 15.2, 5.0, 0, 1.0), sharp = true }, "A", { line = "j", t = 2 })
  local mantle = T:fill({ poly = star(18, 14.4, 4.2, 0.5, 0.0), sharp = true }, "X", { line = "j", t = 2 })
  for key in pairs(back) do if T.cv.p[key] == "A" then mantle[key] = true end end
  -- ombrage des piquants : lumiere en haut a gauche, pointes pales
  for key in pairs(mantle) do
    local v = T.cv.p[key]
    if v == "X" or v == "A" then
      local x, y = (key % FW) / K, (key // FW) / K - f.dy
      local dx, dy = (x - CX) / 1.08, y - CY
      local r = math.sqrt(dx * dx + dy * dy)
      local lit = (-dx * 0.7 - dy * 0.7) / math.max(r, 0.01)   -- cote haut-gauche > 0
      if v == "X" then
        if r > 17.8 then v = (lit > -0.35) and "Z" or "x"
        elseif lit > 0.3 then v = "x"
        elseif lit < -0.5 then v = "A" end
      else
        if r > 19.4 then v = (lit > -0.35) and "x" or "X" end
      end
      T.cv.p[key] = v
    end
  end
  -- stries des piquants : un trait sombre dans chaque creux du rang avant,
  -- qui file vers le centre (lit comme des piquants couches, pas un casque)
  for i = 0, 17 do
    local am = (i + 1) / 18 * 2 * math.pi - math.pi
    if math.abs(am) < 2.3 then
      local function P(r) return CX + math.sin(am) * r * 1.08, CY - math.cos(am) * r end
      local x0, y0 = P(11.2)
      local x1, y1 = P(14.8)
      T:stroke({ x0, y0, x1, y1 }, 0.6, "A", { on = on("xXZ") })
      -- et une strie plus courte entre deux, pour la densite
      local am2 = am + math.pi / 18
      local x2, y2 = CX + math.sin(am2) * 12.4 * 1.08, CY - math.cos(am2) * 12.4
      local x3, y3 = CX + math.sin(am2) * 15.6 * 1.08, CY - math.cos(am2) * 15.6
      if math.abs(am2) < 2.2 then T:stroke({ x2, y2, x3, y3 }, 0.5, "x", { on = on("X") }) end
    end
  end

  -- ---- trois epis dresses sur le crane (ondulent d'une frame a l'autre)
  for n, e in ipairs({ { 28.6, -0.35 }, { 32.4, 0.05 }, { 36, 0.4 } }) do
    local bx, ang = e[1], e[2] + f.sway * (n == 2 and -1 or 1)
    local len = (n == 2) and 7.2 or 6.0
    local tx, ty = bx + math.sin(ang) * len, 14.6 - math.cos(ang) * len
    T:fill({ poly = { bx - 1.7, 15.2, tx, ty, bx + 1.7, 15.2 }, sharp = true }, "X", { line = "j", t = 2 })
    T:stroke({ bx - 0.3, 14.6, (bx + tx) / 2 - 0.4, (14.6 + ty) / 2 }, 0.7, "x", { on = on("X") })
    T:fill({ ell = { tx - math.sin(ang) * 0.9, ty + math.cos(ang) * 0.9, 0.9, 0.9 } }, "Z", { on = on("Xxj") })
  end

  -- ---- oreilles rondes, entre les piquants
  T:fill({ ell = { 20.8, 21.6, 2.5, 2.3 } }, "p", { line = "P", t = 2 })
  T:fill({ ell = { 43.2, 21.6, 2.5, 2.3 } }, "P", { line = "P", t = 2 })
  T:fill({ ell = { 20.9, 21.9, 1.1, 1.0 } }, "k", { on = on("p") })
  T:fill({ ell = { 43.1, 21.9, 1.1, 1.0 } }, "p", { on = on("P") })

  -- ---- grand visage-ventre creme
  local face = T:fill({ 32,19.4, 38.2,20.4, 41.8,24.4, 43,30, 42.4,35.6, 39.8,40.2, 32,42.4, 24.2,40.2, 21.6,35.6, 21,30, 22.2,24.4, 25.8,20.4 },
    "F", { line = "q", t = 2 })
  for key in pairs(face) do
    if T.cv.p[key] == "F" then
      local x, y = (key % FW) / K, (key // FW) / K - f.dy
      local nx, ny = (x - 32) / 11, (y - 31) / 11.6
      local I = -0.6 * nx - 0.55 * ny + 0.58 * math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
      if I < 0.02 then T.cv.p[key] = "f" elseif I > 0.62 then T.cv.p[key] = "L" end
    end
  end

  -- ---- meches de piquants qui retombent en desordre sur le front
  local fringe = {
    { 24.2, 19.4, 27.6, 19.6, 25.2, 24.4 },
    { 27.4, 19, 31, 19.2, 29.4, 23.4 },
    { 30.6, 18.8, 34.6, 19, 33.4, 24.8 },
    { 34.2, 19.2, 37.8, 19.6, 37.6, 23.6 },
    { 37.4, 19.6, 40.8, 20.6, 40.2, 24.8 },
  }
  for _, t in ipairs(fringe) do
    T:fill({ poly = t, sharp = true }, "X", { line = "j", t = 2 })
  end
  T:fill({ poly = { 24.6,19.8, 27,19.8, 25.4,22.6 }, sharp = true }, "x", { on = on("X") })
  T:fill({ poly = { 28,19.4, 30.4,19.4, 29.4,21.8 }, sharp = true }, "x", { on = on("X") })
  T:fill({ poly = { 37.8,20.4, 40.4,21.2, 40,23.2 }, sharp = true }, "A", { on = on("X") })

  -- ---- yeux (bloc 2x3 unites cale sur la grille, reflet 1x1)
  local ey = 27.5 + f.dy
  for _, ex in ipairs({ 27, 37 }) do
    local eye = T:fill({ ell = { ex, ey, 1.05, 1.55 } }, "E", { xf = fix })
    T:fill({ poly = { ex - 1, ey - 1.5, ex, ey - 1.5, ex, ey - 0.5, ex - 1, ey - 0.5 }, sharp = true }, "W", { clip = eye, xf = fix })
  end
  -- joues roses
  T:fill({ ell = { 24.2, 32, 2.0, 1.1 } }, "1", { on = on("FLf") })
  T:fill({ ell = { 39.8, 32, 1.9, 1.1 } }, "1", { on = on("FLf") })

  -- ---- museau pointu, truffe noire brillante, petit sourire
  T:fill({ ell = { 32, 31.4, 3.4, 2.6 } }, "L", { line = "f", t = 1 })
  T:fill({ ell = { 33.4, 32.4, 2.0, 1.4 } }, "F", { on = on("L") })
  T:fill({ ell = { 32, 30.6, 1.6, 1.2 } }, "E", {})
  T:fill({ poly = { 31, 29.6, 32, 29.6, 32, 30.6, 31, 30.6 }, sharp = true }, "W", { on = on("E") })
  T:stroke({ 29.8,34.8, 31,35.6, 32,35, 33,35.6, 34.2,34.8 }, 0.75, "i", { on = on("FLf") })

  -- ---- petites pattes jointes devant le ventre
  T:fill({ ell = { 27.4, 37.4, 2.3, 1.9 } }, "p", { line = "P", t = 2 })
  T:fill({ ell = { 36.6, 37.4, 2.3, 1.9 } }, "p", { line = "P", t = 2 })
  T:fill({ ell = { 26.8, 36.9, 0.9, 0.6 } }, "k", { on = on("p") })
  T:fill({ ell = { 36.0, 36.9, 0.9, 0.6 } }, "k", { on = on("p") })

  -- ---- pieds (fixes au sol)
  T:fill({ ell = { 27.2, 42.4, 3.2, 1.7 } }, "p", { line = "P", t = 2, xf = fix })
  T:fill({ ell = { 36.8, 42.4, 3.2, 1.7 } }, "P", { line = "P", t = 2, xf = fix })
  T:fill({ ell = { 26.4, 41.9, 1.2, 0.55 } }, "k", { on = on("p"), xf = fix })

  -- ---- contour de silhouette
  T:silhouette("O", 2)
  return T.cv
end

-- ------------------------------------------------------------- frames
-- Petit rebond (le corps monte de 1 puis 2 pixels natifs, les pieds
-- restent au sol), epis qui ondulent.
local FRAMES = {
  { name = "attente1", dy = 0,     sway = 0 },
  { name = "attente2", dy = -1/3,  sway = 0.1 },
  { name = "attente3", dy = -2/3,  sway = 0.18 },
  { name = "attente4", dy = -1/3,  sway = 0.06 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/npc_petit_choupisson.pxs", {
  w = FW, h = FH, scale = 3,
  comment = {
    "Petit-Choupisson (Belval) : attente (rebond, epis qui ondulent), genere par petit_choupisson.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x192, affiche 64x64 (Sprites.ts drawWidth/drawHeight), bas des pattes ligne 44 (centre 32 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "attente", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_petit_choupisson.pxs")

end)
