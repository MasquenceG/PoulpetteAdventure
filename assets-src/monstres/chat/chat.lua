-- Chat : premier monstre de l'ile des Guilis (a chatouiller, pas a faire peur).
--
--   .\ase.ps1 lua assets-src\monstres\chat\chat.lua --out assets-src\monstres\chat
--   (ECRASE monster_chat.pxs : ne plus le relancer apres retouche manuelle)
--
-- QUATRIEME essai (25/09/2026). Le 3e essai avait la bonne resolution mais
-- ne ressemblait pas a la fiche (chat assis, gris lavande, sans rayures
-- lisibles). Cette version DECALQUE la fiche modele stricte : le PNG IA
-- d'origine (reference/monster_chat_ia.png, git 96a0728, frames de 87x87,
-- design "Chat 2") : chat tigre GRIS NEUTRE debout de trois quarts, oreilles
-- droites a interieur rose, grands yeux noirs a reflet en etoile, museau et
-- plastron clairs, sourire en "w", moustaches, rayures en "M" sur le front,
-- rayures verticales sur le flanc, queue dressee enroulee au bout et
-- annelee, quatre pattes blanches. Chaque zone relevee a la main sur la
-- carte de pixels de la fiche (coordonnees 0..87), peinte a 144x144 avec
-- px.tracer. Aucun pixel de la fiche n'est copie.
--
-- Cadre NATIF 144x144, affiche 48x48 unites (Sprites.ts :
-- S("monster_chat.png", 4, 144, 144, 48, 48)), meme placement que la fiche :
-- bas des pattes ligne 62,5/87 = 34,5 unites (MONSTER_KINDS.chat : 35).

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local FW, FH = 144, 144
local K = FW / 87
local LINE = { line = "z", t = 2 }
local function on(s) local t = {} for c in s:gmatch(".") do t[c] = true end return t end
local ID = function(x, y) return x, y end

local function buildFrame(f)
  -- corps : leger etirement vertical autour de la ligne des pattes ; tete :
  -- meme mouvement plus un petit hochement
  local bodyXf = function(x, y) return x, 62 - (62 - y) * f.sy end
  local headXf = function(x, y)
    local a = math.rad(f.tilt)
    local cx, cy = 37, 40
    local dx, dy = x - cx, y - cy
    x, y = cx + dx * math.cos(a) - dy * math.sin(a), cy + dx * math.sin(a) + dy * math.cos(a)
    return bodyXf(x, y + f.hdy)
  end
  local T = px.tracer(FW, FH, K, { xf = bodyXf })

  -- ---- queue dressee, enroulee vers la droite au bout (derriere le corps)
  local tailPts = { 59.4,36, 60.9,30.5, 61.3,24.5, 61.1,19.2, 62,15.4, 64.2,13.2, 66.8,13.6 }
  if f.tail ~= 0 then
    for i = 1, #tailPts, 2 do
      local k = math.max(0, (36 - tailPts[i + 1]) / 24)
      tailPts[i] = tailPts[i] + f.tail * k
    end
  end
  local tail = T:stroke(tailPts, { 5.9, 8.0 }, "H", LINE)
  for _, band in ipairs({ { 11.5, 16.3 }, { 20.8, 23.6 }, { 26, 28.6 }, { 30.8, 32.6 } }) do
    T:fill({ poly = { 50, band[1], 75, band[1], 75, band[2], 50, band[2] }, sharp = true }, "M", { clip = tail, on = on("H") })
  end
  T:fill({ 64.4,15.4, 68,14.6, 69.6,16.6, 65.6,17.6 }, "G", { clip = tail, on = on("HM") })
  T:stroke({ 64.6,18.5, 64.8,25, 64.6,31, 63.4,34 }, 1.2, "G", { clip = tail, on = on("H") })
  T:stroke({ 60.4,17, 60.2,20.5 }, 1.0, "h", { clip = tail, on = on("H") })

  -- ---- corps + pattes (une seule silhouette)
  local lf = f.lift or {}
  local body = T:fill({ 26.2,39.6, 30,39.6, 44,39.4, 48,38.2, 51,34.2, 55,33, 58,35.2, 60.4,37.4, 61.9,40.2,
    61.8,48, 61.6,55, 61.4,59.6 - (lf.rh or 0), 60.4,60.9 - (lf.rh or 0), 57,61.2 - (lf.rh or 0), 54.2,60.9 - (lf.rh or 0),
    53.2,59.6 - (lf.rh or 0), 52.8,56.8, 50.5,56.6, 50,58.6, 46,58.8, 45.6,61.2 - (lf.rf or 0), 44.6,62.6 - (lf.rf or 0),
    41,63 - (lf.rf or 0), 38,62.7 - (lf.rf or 0), 37,61.4 - (lf.rf or 0), 36.4,58.6, 35.5,60.6 - (lf.lf or 0),
    34.5,61.9 - (lf.lf or 0), 31,62.1 - (lf.lf or 0), 28,61.8 - (lf.lf or 0), 27,60.6 - (lf.lf or 0), 26.8,56, 26.8,50, 26.4,44 }, "H", LINE)
  -- ombres : sous la tete, bas du ventre, flanc droit, patte arriere gauche
  T:fill({ 40,38, 49,37, 50,41.6, 46,42.2, 42,41.2 }, "G", { on = on("H") })
  T:fill({ 45,53, 53,52.8, 53,58.8, 45,58.8 }, "G", { on = on("H") })
  T:fill({ 53,52.6, 61,52.6, 61,61, 53,61 }, "g", { on = on("H") })
  T:fill({ 59.4,38, 62.4,38, 62.4,58, 59.8,58 }, "g", { on = on("H") })
  T:fill({ 35.5,53, 37.8,53, 37.8,59, 35.5,59 }, "g", { on = on("H") })
  T:fill({ 26,40, 29.5,40, 29,44, 26,44 }, "G", { on = on("H") })
  -- plastron clair en pointe entre les pattes avant
  T:fill({ 28.6,39.6, 42.4,39.4, 42,42.6, 29,42.8 }, "h", { on = on("HG") })
  T:fill({ 29,42.6, 35,42.2, 41.6,42.6, 40.6,45.6, 39,48.6, 38,51, 36.4,53.2, 34.6,51, 32.6,48.6, 30.4,45.6 }, "w", { on = on("Hh") })
  T:fill({ 36.8,48.6, 38.4,48.6, 37.6,52.6, 36.8,52.6 }, "u", { on = on("w") })
  -- separations des pattes
  T:stroke({ 32.2,49.6, 33.8,51.5, 35.1,53.6, 35.2,61.6 - (lf.lf or 0) }, 1.0, "z")
  T:stroke({ 38.4,49.6, 38.3,54, 37.8,58, 37.5,62.4 - (lf.rf or 0) }, 1.0, "z")
  T:stroke({ 45.4,53, 45.4,56, 45.3,62.2 - (lf.rf or 0) }, 1.0, "z")
  T:stroke({ 46,55.4, 50.3,55.3, 52.2,54.6 }, 1.0, "z")
  T:stroke({ 53.4,54.4, 53.3,57, 53.5,60.6 - (lf.rh or 0) }, 1.0, "z")
  T:stroke({ 49.6,55.8, 49.6,58.4 }, 0.9, "z")
  -- rayures du flanc, du dos et des pattes
  for _, s in ipairs({
      { { 51.4,36.6, 52.3,40.6, 52.6,44.6 }, 1.2 },
      { { 55.3,36.2, 55.6,41, 55.4,45.4 }, 1.2 },
      { { 58.6,37, 59.2,41.4, 59.2,46.4 }, 1.2 },
      { { 49.2,44.6, 50.2,48.4, 51.8,51.2 }, 1.0 },
      { { 56.6,47.6, 57.2,50.6, 58.8,52.4 }, 1.0 },
      { { 39.6,51.2, 43,50.8, 47.6,51 }, 1.5 },
      { { 39.6,55, 42.6,55.2, 45,55 }, 1.1 },
      { { 27.8,50.6, 30,50.2, 32,50.8 }, 1.3 },
      { { 28.4,54, 30.2,53.8, 31.6,54.2 }, 1.0 },
      { { 54.4,58.2 - (lf.rh or 0), 58,58.2 - (lf.rh or 0) }, 0.8 },
      { { 46.6,57.2, 49.4,57 }, 0.9 },
    }) do
    T:stroke(s[1], s[2], "M", { on = on("HgG") })
  end
  -- pattes blanches, doigts marques
  local function paw(cx, cy, rx, ry, toes)
    local m = T:fill({ ell = { cx, cy, rx, ry } }, "u", { clip = body, on = on("HgGM") })
    for _, x in ipairs(toes) do T:stroke({ x, cy - 0.2, x, cy + ry }, 0.9, "M", { clip = m }) end
  end
  paw(31, 60.8 - (lf.lf or 0), 4.3, 3.3, { 29.9, 32.3 })
  paw(41.3, 61.6 - (lf.rf or 0), 4.3, 3.2, { 40, 42.6 })
  paw(57.2, 59.8 - (lf.rh or 0), 4.1, 2.9, { 56, 58.6 })

  -- ---- tete (oreilles d'abord)
  T.xf = headXf

  local head = T:fill({ 22.2,20, 22.6,16.6, 25,14, 29,12.4, 33,11.4, 38,11.1, 42,11.4, 47,12.4, 51.6,13.6,
    53.6,16.4, 54,20.5, 54.4,25, 55,29.4, 55.2,32.6, 53,33.6, 50.2,34.2, 48.6,37, 46.6,39.3, 42,40.3,
    36,40.7, 31,40.5, 27.4,39.8, 25,38.3, 22.8,36.3, 21,34.3, 20.2,31.6, 19.2,29, 19.3,25.8, 20.2,23, 21.2,21 }, "H", { line = "z", t = 2, lineOuter = true })
  -- menton : trait net sous la tete a gauche, simple ombre vers l'epaule
  T:stroke({ 24.6,37.8, 27.6,39.8, 31,40.4, 36,40.6, 42,40.2, 46.4,39.2, 48.2,37.4 }, 1.15, "z")
  T:stroke({ 48.2,37.4, 50.2,34.6, 53.4,33.4 }, 1.0, "G")
  -- oreilles par-dessus le haut de la tete (contour seulement cote vide)
  T:fill({ 22,4.8, "c", 25,6.2, 28.8,8.2, 32.6,11.4, 30.6,14.6, 26.6,18, 22.3,20.6, "c" }, "H", { line = "z", t = 2, lineOuter = true })
  T:fill({ 23.1,7.2, 25.8,8.6, 28.4,11.2, 26.2,14.6, 23.3,18 }, "e", { on = on("H") })
  T:stroke({ 26.2,8.8, 28,11.4, 26,14.6, 24,17.4 }, 1.0, "c", { on = on("e") })
  T:stroke({ 29.4,10.2, 30.2,13.2, 27.4,16.8 }, 1.0, "G", { on = on("H") })
  T:fill({ 53.9,5.6, "c", 54.3,12, 54.4,18.6, "c", 50,15, 45.5,12.5, 41.8,11.2, 44.6,8.5, 48.8,6.2 }, "H", { line = "z", t = 2, lineOuter = true })
  T:fill({ 53,7.4, 53.3,16.2, 50,13.6, 48.8,9.2 }, "e", { on = on("H") })
  T:stroke({ 49.6,8.8, 50.4,13.4 }, 1.0, "c", { on = on("e") })
  T:fill({ 50.8,8.6, 51.9,9, 52.1,12, 51,11.8 }, "q", { on = on("e") })
  T:fill({ 45,9, 48.4,7.8, 48.8,11.6, 46,12 }, "G", { on = on("H") })
  -- ombre du cote droit de la tete
  T:fill({ 50.6,15, 55,15, 55.6,32, 50,34.4, 51.8,27, 51.4,20 }, "g", { on = on("H") })
  T:stroke({ 52.2,16.6, 52.6,22, 53,27 }, 1.0, "G", { on = on("Hg") })
  T:stroke({ 22,21.5, 21,24, 20.6,27 }, 0.9, "h", { on = on("H") })
  -- rayures du front (le "M" du chat tigre)
  for _, s in ipairs({
      { { 31,12.8, 30.3,16.4, 29.9,19.8 }, 1.3 },
      { { 35,12.4, 34.6,15.6, 32.8,17, 32.2,19.6 }, 1.3 },
      { { 37.8,12.2, 37.4,15.6, 37.5,19.6 }, 1.2 },
      { { 40,12.2, 39.4,15.6, 39.7,19.6 }, 1.2 },
      { { 30.8,16.2, 33,16.4, 35.4,16 }, 1.3 },
      { { 48,17.8, 50.4,18.6, 52.8,19.8 }, 1.1 },
      { { 42.6,14.2, 43.4,17.2 }, 1.0 },
      { { 24.6,21.4, 23.4,22.6 }, 1.0 },
      { { 44.8,13, 45.6,15.4, 46,17.4 }, 1.0 },
      -- joues
      { { 19.8,26.2, 21.8,26.6, 23.6,26.2 }, 1.1 },
      { { 20,27.8, 22,28.2 }, 1.0 },
      { { 20.8,32, 22.6,32.6 }, 1.0 },
      { { 47.4,26.2, 50.4,27.6, 54.4,28.8 }, 1.5 },
      { { 47,31, 49.4,31.8, 51.6,32.6 }, 1.2 },
      { { 47.6,21.8, 50.6,22.6, 53.4,24 }, 1.1 },
    }) do
    T:stroke(s[1], s[2], "M", { on = on("Hgh") })
  end

  -- museau et menton clairs
  T:fill({ 27.4,29.6, 31,30.5, 33.3,30.9, 35.6,30.5, 39.6,29.8, 41.4,31.6, 41.6,34, 40.6,36.6, 38.6,38.4, 35,39.4,
    31,39, 28,37.2, 25.8,35.2, 25.3,32.6 }, "w", { on = on("HgM") })
  T:fill({ 30,38.2, 38.6,38, 36,40.6, 31.6,40.6 }, "h", { on = on("w") })

  -- yeux : grands ovales noirs, reflet en etoile
  local function eye(cx, cy, rx, ry, sx, sy, lid)
    local m = T:fill({ ell = { cx, cy, rx, ry } }, "z")
    if lid > 0 then
      T:fill({ poly = { cx - rx - 1, cy - ry - 1, cx + rx + 1, cy - ry - 1, cx + rx + 1, cy - ry + 2 * ry * lid, cx - rx - 1, cy - ry + 2 * ry * lid }, sharp = true },
        "H", { clip = m })
      T:stroke({ cx - rx, cy - ry + 2 * ry * lid + 0.2, cx, cy - ry + 2 * ry * lid - 0.3, cx + rx, cy - ry + 2 * ry * lid + 0.2 }, 1.0, "z", { clip = m })
    end
    -- etoile : croix de 4 branches + coeur
    T:stroke({ sx - 1.6, sy, sx + 1.6, sy }, 0.8, "W", { clip = m, on = on("z") })
    T:stroke({ sx, sy - 1.8, sx, sy + 1.8 }, 0.8, "W", { clip = m, on = on("z") })
    T:fill({ ell = { sx, sy, 1.05, 1.05, 45 } }, "W", { clip = m, on = on("z") })
    T:fill({ ell = { cx + rx * 0.35, cy + ry * 0.55, 1.1, 0.7, -30 } }, "g", { clip = m, on = on("z") })
  end
  eye(27.8, 25.3, 4.1, 5.4, 26.3, 22.8, f.lid)
  eye(43.1, 25.8, 4.8, 5.4, 41.2, 23.4, f.lid)

  -- truffe rose, bouche en "w"
  T:fill({ 30.9,28.5, 36.3,28.5, 35.2,30.4, 33.6,31.5, 32.1,30.4 }, "e", { line = "M", t = 1 })
  T:fill({ 33.8,29.6, 35.4,29, 34.6,30.6 }, "q", { on = on("e") })
  T:stroke({ 33.4,31, 33.4,32.4 }, 0.8, "M")
  T:stroke({ 28.2,32.2, 29.4,33.8, 31.4,34.2, 33.4,32.6 }, 0.8, "M")
  T:stroke({ 33.4,32.6, 35.2,34.2, 37.2,33.9, 38.4,32.6 }, 0.8, "M")

  -- moustaches (depassent a gauche, comme la fiche)
  T.xf = headXf
  T:stroke({ 16.6,32.6, 21,31.6, 26.4,31.3 }, 0.9, "M")
  T:stroke({ 15.8,34, 20,34.1, 24.6,34.6 }, 0.9, "M")
  T:fill({ ell = { 19.4, 36, 0.6, 0.6 } }, "M")
  T:fill({ ell = { 15.2, 31.8, 0.55, 0.55 } }, "M")
  T:stroke({ 41.6,33.6, 45.6,35.1, 49.6,36.6 }, 0.9, "M", { on = on("Hgwh") })
  T:stroke({ 42.2,31.9, 45.4,32.2, 48.6,32.6 }, 0.8, "M", { on = on("HgwhM") })

  return T.cv
end

-- ------------------------------------------------------------- frames walk (trot)
-- Comme la fiche : la tete monte et descend (la fiche clignait a la 4e frame :
-- retire, a 8 images/s le chat avait l'air endormi en jeu), la
-- queue se balance, une patte se leve a chaque pas.
local FRAMES = {
  { name = "walk1", sy = 1.0,  hdy = 0,    tilt = 0,  lid = 0,    tail = 0,    lift = {} },
  { name = "walk2", sy = 1.02, hdy = -1.2, tilt = 0,  lid = 0,    tail = 0.8,  lift = { lf = 0.8, rh = 0.8 } },
  { name = "walk3", sy = 1.0,  hdy = 0,    tilt = 0,  lid = 0,    tail = 0,    lift = {} },
  { name = "walk4", sy = 0.98, hdy = 0.8,  tilt = -3, lid = 0, tail = -0.8, lift = { rf = 0.8 } },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 150, layers = { { name = "main", cv = buildFrame(f) } } }
end

px.writePxs(app.params.out .. "/monster_chat.pxs", {
  w = FW, h = FH, scale = 2,
  comment = {
    "Chat : trot (walk), genere par chat.lua (decalque de la fiche IA) -- ne pas relancer apres retouche manuelle.",
    "Natif 144x144, affiche 48x48 (Sprites.ts drawWidth/drawHeight).",
  },
  palette = "include ../../palette.pxs\n",
  frames = frames,
  tags = { { "walk", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\monster_chat.pxs")

end)
