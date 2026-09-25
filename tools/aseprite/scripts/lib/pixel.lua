-- lib/pixel.lua : briques de dessin pixel art pour les scripts Aseprite.
--
--   local px = dofile("/app/lib/pixel.lua")
--
-- (ase.ps1 monte aseprite/scripts sur /app : ce chemin marche pour tout
-- script lance par `ase.ps1 lua`, d'ou qu'il vienne.)
--
-- Tout ce qui est ici a servi et a ete valide sur les assets du projet :
-- sprites/poulpette/poulpette.lua (personnage anime) et sprites/iles/guilis.lua
-- (carte). Principes communs :
--
--   * une TOILE (px.canvas) est une grille de valeurs quelconques : des
--     couleurs Aseprite (pixelColor) ou des caracteres de palette .pxs. nil =
--     transparent. On ne convertit en Image qu'a la fin (px.toImage).
--   * l'ombrage vient d'UNE lumiere (haut-gauche par defaut) et tombe sur une
--     RAMPE de 4 teintes, sombre -> clair. Jamais de degrade continu : c'est ce
--     qui fait du pixel art et pas une image reduite.
--   * contours 1 px en 4-voisinage : pas de pixels en diagonale aux angles, un
--     trait net.
--   * aleatoire DETERMINISTE (px.hash, px.vnoise) : la meme graine redonne le
--     meme dessin, pixel pour pixel.
--
-- Sommaire : couleurs · bruit · lumiere · toile · formes (sphere, blobs,
-- tube) · contours et trous · ombres portees · sorties (Image, sprite,
-- apercu, planche de revue, .pxs).

local px = {}
local pc = app.pixelColor
--- Raccourci vers app.pixelColor (rgba, rgbaR, rgbaG, rgbaB, rgbaA), a
--- utiliser dans les scripts : px.pc.rgbaA(v).
px.pc = pc

-- ------------------------------------------------------------ couleurs

--- "1d3a86" ou "#1d3a86" -> valeur de pixel RGBA opaque.
function px.hex(h)
  h = h:gsub("^#", "")
  local a = (#h == 8) and tonumber(h:sub(7, 8), 16) or 255
  return pc.rgba(tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16), a)
end

--- Choisit dans une rampe de 4 teintes (sombre -> clair) selon l'eclairement
--- I. th = seuils croissants {t1, t2, t3} (defaut {0.27, 0.50, 0.78}).
function px.ramp(I, cols, th)
  th = th or { 0.27, 0.50, 0.78 }
  if I > th[3] then return cols[4] elseif I > th[2] then return cols[3]
  elseif I > th[1] then return cols[2] else return cols[1] end
end

-- ------------------------------------------------------------ bruit

--- Nombre pseudo-aleatoire dans [0,1), stable pour (x, y, graine) entiers.
function px.hash(x, y, s)
  local h = (x * 374761393 + y * 668265263 + (s or 0) * 1442695041) & 0xffffffff
  h = ((h ~ (h >> 13)) * 1274126177) & 0xffffffff
  h = h ~ (h >> 16)
  return (h & 0xffff) / 65536
end

--- Bruit de valeur lisse dans [0,1), periode p pixels. Pour des bords
--- organiques, des plages de couleur, des variations lentes.
function px.vnoise(x, y, p, s)
  local gx, gy = x / p, y / p
  local x0, y0 = math.floor(gx), math.floor(gy)
  local fx, fy = gx - x0, gy - y0
  fx, fy = fx * fx * (3 - 2 * fx), fy * fy * (3 - 2 * fy)
  local a = px.hash(x0, y0, s) * (1 - fx) + px.hash(x0 + 1, y0, s) * fx
  local b = px.hash(x0, y0 + 1, s) * (1 - fx) + px.hash(x0 + 1, y0 + 1, s) * fx
  return a * (1 - fy) + b * fy
end

-- ------------------------------------------------------------ lumiere

--- Vecteur lumiere normalise. Repere ecran : x vers la droite, y vers le BAS,
--- z vers le spectateur. Defaut : en haut a gauche, un peu de face.
function px.light(x, y, z)
  local l = math.sqrt(x * x + y * y + z * z)
  return { x = x / l, y = y / l, z = z / l }
end
px.LIGHT = px.light(-0.5, -0.75, 0.75)

--- Eclairement d'une normale (nx, ny, nz).
function px.shade(nx, ny, nz, L)
  L = L or px.LIGHT
  return nx * L.x + ny * L.y + nz * L.z
end

-- ------------------------------------------------------------ toile

local Canvas = {}
Canvas.__index = Canvas

--- Toile w x h. Valeurs quelconques (couleurs ou caracteres), nil = vide.
function px.canvas(w, h)
  return setmetatable({ w = w, h = h, p = {} }, Canvas)
end
function Canvas:inside(x, y) return x >= 0 and y >= 0 and x < self.w and y < self.h end
-- x/y sont arrondis a l'entier inferieur : la table p est indexee par
-- y*w+x, donc une coordonnee fractionnaire (frequente : cx/cy calcules en
-- flottant) alise sur une AUTRE cellule entiere au lieu d'echouer -- un pixel
-- peut apparaitre loin de l'endroit vise, sans aucune erreur. Vu sur la
-- Grosse Marmotte (25/09/2026) : des yeux stampes a cyH-3 (cyH fractionnaire)
-- atterrissaient a l'autre bout du sprite.
function Canvas:set(x, y, v)
  x, y = math.floor(x), math.floor(y)
  if self:inside(x, y) then self.p[y * self.w + x] = v end
end
function Canvas:get(x, y)
  x, y = math.floor(x), math.floor(y)
  if self:inside(x, y) then return self.p[y * self.w + x] end
end
function Canvas:rect(x0, y0, x1, y1, v) for y = y0, y1 do for x = x0, x1 do self:set(x, y, v) end end end
--- Pose une grille de caracteres (liste de chaines) ; '.' = rien.
--- map (optionnel) traduit chaque caractere en valeur (ex. couleur).
function Canvas:stamp(x0, y0, rows, map)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local c = row:sub(i, i)
      if c ~= "." then self:set(x0 + i - 1, y0 + j - 1, map and map[c] or c) end
    end
  end
end

-- ------------------------------------------------------------ formes
-- Une "piece" est un masque : table cle (y*w + x) -> { c = valeur, ... }.
-- On la pose ensuite avec px.drawPart (contour + remplissage).

--- Sphere (ou oeuf : ryTop / ryBot differents) ombree.
--- o.ramp (4 teintes), o.th, o.light ; o.bottom = { from, k } assombrit le
--- bas (ex. { 0.75, 1.2 } : une tete dans l'ombre de ses tentacules).
function px.sphere(w, h, cx, cy, rx, ryTop, ryBot, o)
  local m = {}
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local ox, oy = x + 0.5 - cx, y + 0.5 - cy
      local dx = ox / rx
      local dy = oy / (oy < 0 and ryTop or ryBot)
      local r2 = dx * dx + dy * dy
      if r2 <= 1 then
        local nz = math.sqrt(math.max(0, 1 - r2))
        local I = px.shade(dx, dy, nz, o.light)
        if o.bottom and dy > o.bottom[1] then I = I - (dy - o.bottom[1]) * o.bottom[2] end
        m[y * w + x] = { c = px.ramp(I, o.ramp, o.th), s = 0 }
      end
    end
  end
  return m
end

--- Amas de boules (feuillage, rochers, nuages) pose directement sur cv.
--- list = { {dx, dy, r}, ... } du fond vers l'avant, relatif a (ox, oy).
--- o.ramp (4 teintes), o.line (trait ou une boule avant recouvre une boule
--- arriere), o.outline (contour exterieur), o.tex (graine : grain de
--- feuillage, facultatif), o.th (defaut {0.30,0.55,0.80}), o.light.
function px.blobs(cv, ox, oy, list, o)
  local W = cv.w
  local owner = {}
  local minx, miny, maxx, maxy = 1e9, 1e9, -1e9, -1e9
  for k, b in ipairs(list) do
    local bx, by, r = ox + b[1], oy + b[2], b[3]
    for y = math.floor(by - r), math.ceil(by + r) do
      for x = math.floor(bx - r), math.ceil(bx + r) do
        local dx, dy = x + 0.5 - bx, y + 0.5 - by
        if dx * dx + dy * dy <= r * r then
          owner[y * W + x] = k
          if x < minx then minx = x end; if x > maxx then maxx = x end
          if y < miny then miny = y end; if y > maxy then maxy = y end
        end
      end
    end
  end
  local th = o.th or { 0.30, 0.55, 0.80 }
  for y = miny - 1, maxy + 1 do
    for x = minx - 1, maxx + 1 do
      local k = owner[y * W + x]
      if k then
        local b = list[k]
        local nx, ny = (x + 0.5 - ox - b[1]) / b[3], (y + 0.5 - oy - b[2]) / b[3]
        local nz = math.sqrt(math.max(0, 1 - nx * nx - ny * ny))
        local I = px.shade(nx, ny, nz, o.light)
        if o.tex then I = I + (px.hash(x, y, o.tex) - 0.5) * 0.22 end
        local col = px.ramp(I, o.ramp, th)
        local n = owner[(y - 1) * W + x]
        if n and n < k then col = o.line end
        cv:set(x, y, col)
      else
        for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
          if owner[(y + d[2]) * W + x + d[1]] then cv:set(x, y, o.outline); break end
        end
      end
    end
  end
end

--- Trace d'un tube qui s'affine et peut finir en spirale (tentacule, queue,
--- liane, tige). p :
---   x, y      racine ; angle (degres, 0 = droite, 90 = bas)
---   len       longueur de la tige droite ; bend : courbure totale de la tige
---   curl      rotation totale de la spirale finale (degres ; > 0 = sens
---             horaire a l'ecran), 0 = pas de spirale
---   R0, R1    rayon de la spirale au debut / a la pointe
---   w0, w1    largeur a la racine / a la pointe
--- Renvoie la liste des points { x, y, th, s, f, r } (f > 0 dans la spirale).
function px.tubePath(p)
  local ds = 0.2
  local pts = {}
  local x, y = p.x, p.y
  local th = math.rad(p.angle)
  local csign = (p.curl or 0) >= 0 and 1 or -1
  local target = math.rad(math.abs(p.curl or 0))
  local R0, R1 = p.R0 or 3.2, p.R1 or 1.2
  local s, turned = 0, 0
  while s <= p.len do
    pts[#pts + 1] = { x = x, y = y, th = th, s = s, f = 0 }
    th = th + math.rad(p.bend or 0) / p.len * ds
    x, y, s = x + math.cos(th) * ds, y + math.sin(th) * ds, s + ds
  end
  while turned < target do
    local f = turned / target
    local R = R0 + (R1 - R0) * f
    pts[#pts + 1] = { x = x, y = y, th = th, s = s, f = math.max(f, 0.001) }
    th, turned = th + csign * ds / R, turned + ds / R
    x, y, s = x + math.cos(th) * ds, y + math.sin(th) * ds, s + ds
  end
  local total = s
  for _, q in ipairs(pts) do
    local u = q.s / total
    q.r = (p.w1 + (p.w0 - p.w1) * (1 - u)) / 2
  end
  return pts, csign
end

--- Tube ombre comme un cylindre. o.ramp (4 teintes du dessus), o.under
--- ({fonce, moyen} : face interieure de la spirale, ex. ventouses), o.th,
--- o.light, o.darker (table teinte -> teinte plus sombre : piece a
--- l'arriere-plan), o.sep (valeur du trait entre deux tours de spirale qui se
--- recouvrent ; une teinte sombre de la rampe, pas le noir du contour : un
--- trait noir dans une petite spirale se lit comme un gribouillis).
function px.tube(w, h, p, o)
  local m = {}
  local pts, csign = px.tubePath(p)
  for _, q in ipairs(pts) do
    local r = q.r
    local nx, ny = -math.sin(q.th), math.cos(q.th)
    for yy = math.floor(q.y - r - 1), math.ceil(q.y + r + 1) do
      for xx = math.floor(q.x - r - 1), math.ceil(q.x + r + 1) do
        if xx >= 0 and xx < w and yy >= 0 and yy < h then
          local ex, ey = xx + 0.5 - q.x, yy + 0.5 - q.y
          local dist2 = ex * ex + ey * ey
          if dist2 <= r * r then
            local key = yy * w + xx
            local cur = m[key]
            -- meme tour : le point du trace le plus proche (ombrage regulier) ;
            -- tour suivant de la spirale : il passe dessus
            if not cur or (q.s - cur.s > 2 * r + 1) or (math.abs(q.s - cur.s) <= 2 * r + 1 and dist2 < cur.dist2) then
              m[key] = { s = q.s, d = (ex * nx + ey * ny) / r, th = q.th, f = q.f, w = 2 * r, dist2 = dist2 }
            end
          end
        end
      end
    end
  end
  for _, v in pairs(m) do
    local d = math.max(-1, math.min(1, v.d))
    local nx, ny = -math.sin(v.th) * d, math.cos(v.th) * d
    local nz = math.sqrt(math.max(0, 1 - d * d))
    local I = px.shade(nx, ny, nz, o.light)
    if o.under and v.f > 0.02 and d * csign > 0.3 then
      v.c = (I > 0.40) and o.under[2] or o.under[1]
    else
      v.c = px.ramp(I, o.ramp, o.th)
    end
    if o.darker then v.c = o.darker[v.c] or v.c end
  end
  if o.sep then
    local sep = {}
    for key, v in pairs(m) do
      local x0, y0 = key % w, key // w
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local n = m[(y0 + d[2]) * w + x0 + d[1]]
        if n and (x0 + d[1]) >= 0 and (x0 + d[1]) < w and n.s - v.s > v.w + 2.5 then sep[key] = true end
      end
    end
    for key in pairs(sep) do m[key].c = o.sep end
  end
  return m
end

-- ------------------------------------------------------------ calque trace
-- Decalquer une fiche modele (25/09/2026, 4e essai de la troupe) : on RELEVE
-- a la main, dans les coordonnees de la fiche (ex. la frame 106x106 du PNG
-- IA), les contours de chaque zone (tete, tablier, oeil, rayure...) sous
-- forme de points de controle, puis on les PEINT a la resolution native du
-- sprite (ex. 240x240) : courbes lisses, aplats de palette, contours d'une
-- epaisseur fixe en pixels natifs. Aucun pixel n'est copie ni reechantillonne
-- depuis la fiche : elle ne sert qu'a relever des coordonnees et des teintes.
--
--   local T = px.tracer(240, 240, 240 / 106)      -- toile, echelle fiche -> natif
--   local tete = T:fill({ 30,20, 50,12, 70,20, 72,40, 50,48, 30,40 }, "N", { line = "O", t = 2 })
--   T:fill({ ell = { 45, 28, 3, 4 } }, "E")                -- ellipse cx cy rx ry [angle]
--   T:fill({ 34,30, 40,26, 44,40 }, "b", { on = { N = true } })   -- ombre : ne repeint que le N
--   T:stroke({ 40,40, 45,42, 50,40 }, 1.2, "O")           -- trait courbe, largeur en unites fiche
--   T.cv                                                  -- la toile px.canvas resultante
--
-- Forme = liste plate x1,y1,x2,y2... (courbe de Catmull-Rom fermee passant
-- par les points ; un point suivi de "c" dans la liste = angle vif), ou
-- { ell = {cx, cy, rx, ry, angleDeg} }, ou { poly = {...}, sharp = true }
-- (polygone a bords droits). Options de fill/stroke :
--   on    = { lettre = true } : ne peint que par-dessus ces teintes (ombres,
--           reflets, motifs a l'interieur d'une zone deja posee) ;
--   clip  = masque renvoye par un fill precedent (reste dans cette zone) ;
--   line  = teinte du contour interieur, t = son epaisseur en pixels natifs
--           (defaut 2) ; lineOuter = true : contour seulement la ou la zone
--           touche le vide (silhouette), pas contre les zones deja peintes ;
--   xf    = function(x, y) -> x, y : deformation en coordonnees fiche
--           (animation : respiration, bras qui bouge), sinon T.xf.

--- Courbe de Catmull-Rom passant par les points { {x, y, sharp}, ... }.
--- closed : boucle. steps : points par segment. Un point sharp = angle vif.
function px.spline(pts, closed, steps)
  steps = steps or 10
  local n, out = #pts, {}
  local function P(i)
    if closed then return pts[(i - 1) % n + 1] end
    return pts[math.max(1, math.min(n, i))]
  end
  local last = closed and n or n - 1
  for i = 1, last do
    local p0, p1, p2, p3 = P(i - 1), P(i), P(i + 1), P(i + 2)
    if p1[3] then p0 = p1 end
    if p2[3] then p3 = p2 end
    for s = 0, steps - 1 do
      local t = s / steps
      local t2, t3 = t * t, t * t * t
      local function c(a0, a1, a2, a3)
        return 0.5 * ((2 * a1) + (-a0 + a2) * t + (2 * a0 - 5 * a1 + 4 * a2 - a3) * t2 + (-a0 + 3 * a1 - 3 * a2 + a3) * t3)
      end
      out[#out + 1] = { c(p0[1], p1[1], p2[1], p3[1]), c(p0[2], p1[2], p2[2], p3[2]) }
    end
  end
  if not closed then out[#out + 1] = { pts[n][1], pts[n][2] } end
  return out
end

-- liste plate {x1,y1,x2,y2,"c",...} -> { {x,y,sharp}, ... }
local function flatPoints(list)
  local pts, i = {}, 1
  while i <= #list do
    local p = { list[i], list[i + 1] }
    i = i + 2
    if list[i] == "c" then p[3] = true; i = i + 1 end
    pts[#pts + 1] = p
  end
  return pts
end

local Tracer = {}
Tracer.__index = Tracer

--- Toile de decalque w x h (pixels natifs) ; k = pixels natifs par unite de
--- la fiche ; o.ox, o.oy = decalage natif ; o.xf = deformation par defaut.
function px.tracer(w, h, k, o)
  o = o or {}
  return setmetatable({ w = w, h = h, k = k, ox = o.ox or 0, oy = o.oy or 0, xf = o.xf, cv = px.canvas(w, h) }, Tracer)
end

-- contour (liste de points natifs) d'une forme
function Tracer:outline(shape, xf)
  xf = xf or self.xf
  local pts
  if shape.ell then
    local e = shape.ell
    local a = math.rad(e[5] or 0)
    pts = {}
    local n = 72
    for i = 0, n - 1 do
      local t = 2 * math.pi * i / n
      local x, y = math.cos(t) * e[3], math.sin(t) * e[4]
      pts[#pts + 1] = { e[1] + x * math.cos(a) - y * math.sin(a), e[2] + x * math.sin(a) + y * math.cos(a) }
    end
  elseif shape.poly then
    pts = flatPoints(shape.poly)
    if not shape.sharp then pts = px.spline(pts, true) end
  else
    pts = px.spline(flatPoints(shape), true)
  end
  local out = {}
  for i, p in ipairs(pts) do
    local x, y = p[1], p[2]
    if xf then x, y = xf(x, y) end
    out[i] = { x * self.k + self.ox, y * self.k + self.oy }
  end
  return out
end

-- masque (cle -> true) des pixels dont le centre est dans le polygone
function Tracer:polyMask(poly)
  local m, w, h = {}, self.w, self.h
  local y0, y1 = math.huge, -math.huge
  for _, p in ipairs(poly) do y0 = math.min(y0, p[2]); y1 = math.max(y1, p[2]) end
  for y = math.max(0, math.floor(y0)), math.min(h - 1, math.ceil(y1)) do
    local cy = y + 0.5
    local xs = {}
    local n = #poly
    for i = 1, n do
      local a, b = poly[i], poly[i % n + 1]
      if (a[2] <= cy and b[2] > cy) or (b[2] <= cy and a[2] > cy) then
        xs[#xs + 1] = a[1] + (cy - a[2]) / (b[2] - a[2]) * (b[1] - a[1])
      end
    end
    table.sort(xs)
    for i = 1, #xs - 1, 2 do
      for x = math.max(0, math.ceil(xs[i] - 0.5)), math.min(w - 1, math.floor(xs[i + 1] - 0.5)) do
        m[y * w + x] = true
      end
    end
  end
  return m
end

--- Masque d'une forme (voir en-tete de section).
function Tracer:mask(shape, xf)
  return self:polyMask(self:outline(shape, xf))
end

--- Masque d'un trait : courbe ouverte (liste plate) de largeur wd (unites de
--- la fiche), ou wd = { debut, fin } pour un trait effile.
function Tracer:strokeMask(list, wd, xf)
  xf = xf or self.xf
  local pts = px.spline(flatPoints(list), false)
  for i, p in ipairs(pts) do
    local x, y = p[1], p[2]
    if xf then x, y = xf(x, y) end
    pts[i] = { x * self.k + self.ox, y * self.k + self.oy }
  end
  local w0 = (type(wd) == "table" and wd[1] or wd) * self.k / 2
  local w1 = (type(wd) == "table" and wd[2] or wd) * self.k / 2
  local total, acc = 0, { 0 }
  for i = 2, #pts do
    total = total + math.sqrt((pts[i][1] - pts[i - 1][1]) ^ 2 + (pts[i][2] - pts[i - 1][2]) ^ 2)
    acc[i] = total
  end
  local m, w, h = {}, self.w, self.h
  local r = math.max(w0, w1)
  local bx0, by0, bx1, by1 = math.huge, math.huge, -math.huge, -math.huge
  for _, p in ipairs(pts) do
    bx0 = math.min(bx0, p[1]); by0 = math.min(by0, p[2]); bx1 = math.max(bx1, p[1]); by1 = math.max(by1, p[2])
  end
  for y = math.max(0, math.floor(by0 - r - 1)), math.min(h - 1, math.ceil(by1 + r + 1)) do
    for x = math.max(0, math.floor(bx0 - r - 1)), math.min(w - 1, math.ceil(bx1 + r + 1)) do
      local cx, cy = x + 0.5, y + 0.5
      for i = 2, #pts do
        local a, b = pts[i - 1], pts[i]
        local dx, dy = b[1] - a[1], b[2] - a[2]
        local l2 = dx * dx + dy * dy
        local t = l2 > 0 and math.max(0, math.min(1, ((cx - a[1]) * dx + (cy - a[2]) * dy) / l2)) or 0
        local px_, py_ = a[1] + t * dx, a[2] + t * dy
        local s = total > 0 and (acc[i - 1] + t * math.sqrt(l2)) / total or 0
        local rr = w0 + (w1 - w0) * s
        if (cx - px_) ^ 2 + (cy - py_) ^ 2 <= rr * rr then m[y * w + x] = true; break end
      end
    end
  end
  return m
end

-- anneau interieur d'epaisseur t (4-voisinage) d'un masque
local function innerRing(m, w, h, t, onlyVoid, cv)
  local dist, frontier = {}, {}
  for key in pairs(m) do
    local x, y = key % w, key // w
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local nx, ny = x + d[1], y + d[2]
      local nk = ny * w + nx
      local out = nx < 0 or ny < 0 or nx >= w or ny >= h or not m[nk]
      if out and onlyVoid and nx >= 0 and ny >= 0 and nx < w and ny < h and cv.p[nk] ~= nil then out = false end
      if out then dist[key] = 1; frontier[#frontier + 1] = key; break end
    end
  end
  for step = 2, t do
    local nf = {}
    for _, key in ipairs(frontier) do
      local x, y = key % w, key // w
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local nx, ny = x + d[1], y + d[2]
        local nk = ny * w + nx
        if m[nk] and not dist[nk] and nx >= 0 and nx < w then dist[nk] = step; nf[#nf + 1] = nk end
      end
    end
    frontier = nf
  end
  return dist
end

-- peint le masque m (options : voir l'en-tete de section)
function Tracer:paint(m, col, o)
  o = o or {}
  local p = self.cv.p
  local final = {}
  for key in pairs(m) do
    if (not o.clip or o.clip[key]) and (not o.on or o.on[p[key]]) then final[key] = true end
  end
  local ring = o.line and innerRing(final, self.w, self.h, o.t or 2, o.lineOuter, self.cv) or {}
  for key in pairs(final) do p[key] = ring[key] and o.line or col end
  return final
end

--- Remplit une forme ; renvoie son masque (utilisable en clip).
function Tracer:fill(shape, col, o)
  return self:paint(self:mask(shape, o and o.xf), col, o)
end

--- Trace un trait (courbe ouverte) ; renvoie son masque.
function Tracer:stroke(list, wd, col, o)
  return self:paint(self:strokeMask(list, wd, o and o.xf), col, o)
end

--- Contour de silhouette : entoure tout ce qui est peint d'un trait de t
--- pixels (a l'interieur) dans la teinte v, la ou ca touche le vide.
function Tracer:silhouette(v, t)
  local all = {}
  for key in pairs(self.cv.p) do all[key] = true end
  local ring = innerRing(all, self.w, self.h, t or 2)
  for key in pairs(ring) do self.cv.p[key] = v end
end

-- ------------------------------------------------------------ contours, trous

--- Pose une piece : contour 1 px (4-voisinage) puis remplissage. Une piece
--- posee par-dessus une autre la detoure au passage : c'est ce qui separe
--- proprement un tentacule avant d'une tete, un arbre d'un autre.
function px.drawPart(cv, m, outline)
  local w, h = cv.w, cv.h
  for key in pairs(m) do
    local x, y = key % w, key // w
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local nx, ny = x + d[1], y + d[2]
      if nx >= 0 and nx < w and ny >= 0 and ny < h and not m[ny * w + nx] then cv:set(nx, ny, outline) end
    end
  end
  for key, v in pairs(m) do cv.p[key] = v.c end
end

--- Bouche les trous fermes : tout pixel vide des toiles `layers` qu'on ne
--- rejoint pas depuis le bord est rempli avec v dans `target`. Evite de voir
--- le sol au coeur d'une spirale ou entre deux pieces qui se touchent.
function px.fillHoles(target, v, layers)
  local w, h = target.w, target.h
  local function empty(x, y)
    for _, l in ipairs(layers) do if l.p[y * w + x] then return false end end
    return true
  end
  local seen, stack = {}, {}
  for i = 0, w - 1 do stack[#stack + 1] = { i, 0 }; stack[#stack + 1] = { i, h - 1 } end
  for i = 0, h - 1 do stack[#stack + 1] = { 0, i }; stack[#stack + 1] = { w - 1, i } end
  while #stack > 0 do
    local q = table.remove(stack)
    local x, y = q[1], q[2]
    local key = y * w + x
    if x >= 0 and x < w and y >= 0 and y < h and not seen[key] and empty(x, y) then
      seen[key] = true
      stack[#stack + 1] = { x + 1, y }; stack[#stack + 1] = { x - 1, y }
      stack[#stack + 1] = { x, y + 1 }; stack[#stack + 1] = { x, y - 1 }
    end
  end
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      if empty(x, y) and not seen[y * w + x] then target.p[y * w + x] = v end
    end
  end
end

-- ------------------------------------------------------------ ombres portees
-- Pas de transparence : une ombre remplace chaque teinte du sol par sa
-- version assombrie (table SHADE), la palette reste fermee.

--- Marque une ellipse dans le masque d'ombre `mask` (table cle -> true).
function px.shadowEllipse(mask, w, h, cx, cy, rx, ry)
  for y = math.floor(cy - ry), math.ceil(cy + ry) do
    for x = math.floor(cx - rx), math.ceil(cx + rx) do
      local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
      if dx * dx + dy * dy <= 1 and x >= 0 and y >= 0 and x < w and y < h then mask[y * w + x] = true end
    end
  end
end

--- Applique le masque d'ombre a la toile : v -> shadeMap[v] (inchange si
--- la teinte n'a pas de version ombree).
function px.applyShadow(cv, mask, shadeMap)
  for key in pairs(mask) do
    local s = shadeMap[cv.p[key]]
    if s then cv.p[key] = s end
  end
end

-- ------------------------------------------------------------ sorties

--- Toile -> Image RGB. map (optionnel) traduit les valeurs (caracteres de
--- palette) en couleurs.
function px.toImage(cv, map)
  local img = Image(cv.w, cv.h, ColorMode.RGB)
  for key, v in pairs(cv.p) do
    local c = map and map[v] or v
    if c then img:drawPixel(key % cv.w, key // cv.w, c) end
  end
  return img
end

--- Enregistre un sprite a calques : layers = { {name=, img=Image}, ... } du
--- fond vers l'avant. Ecrit base .. ".aseprite" et base .. ".png" (aplati).
function px.save(base, w, h, layers)
  local spr = Sprite(w, h, ColorMode.RGB)
  for i, l in ipairs(layers) do
    local layer = (i == 1) and spr.layers[1] or spr:newLayer()
    layer.name = l.name
    spr:newCel(layer, 1, l.img, Point(0, 0))
  end
  spr:saveAs(base .. ".aseprite")
  spr:saveCopyAs(base .. ".png")
  local flat = Image(w, h, ColorMode.RGB)
  flat:drawSprite(spr, 1)
  spr:close()
  return flat
end

--- Charge une image (png, gif, aseprite) et renvoie l'Image RGB aplatie de la
--- frame `frame` (defaut 1). Ferme le sprite.
function px.loadImage(path, frame)
  local spr = app.open(path) or error("impossible d'ouvrir " .. tostring(path), 0)
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, frame or 1)
  spr:close()
  return img
end

--- Enregistre une Image seule en PNG.
function px.savePng(path, img)
  local s = Sprite(img.width, img.height, ColorMode.RGB)
  s:newCel(s.layers[1], 1, img, Point(0, 0))
  s:saveAs(path)
  s:close()
end

--- Agrandissement de controle au plus proche voisin (x k), d'une zone
--- (x0, y0, w, h) d'une Image, sur damier gris si la zone a de la
--- transparence. C'est CA qu'on ouvre pour juger, pas l'image entiere.
function px.zoom(path, img, k, x0, y0, w, h)
  x0, y0, w, h = x0 or 0, y0 or 0, w or img.width, h or img.height
  local out = Image(w * k, h * k, ColorMode.RGB)
  local light, dark = pc.rgba(204, 204, 204), pc.rgba(153, 153, 153)
  local chk = math.max(1, k // 2)
  for y = 0, h * k - 1 do
    for x = 0, w * k - 1 do
      local v = img:getPixel(x0 + x // k, y0 + y // k)
      local a = pc.rgbaA(v) / 255
      local bg = ((x // chk + y // chk) % 2 == 0) and light or dark
      if a >= 1 then out:drawPixel(x, y, v)
      else
        local function m(s, d) return math.floor(s * a + d * (1 - a) + 0.5) end
        out:drawPixel(x, y, pc.rgba(m(pc.rgbaR(v), pc.rgbaR(bg)), m(pc.rgbaG(v), pc.rgbaG(bg)), m(pc.rgbaB(v), pc.rgbaB(bg))))
      end
    end
  end
  px.savePng(path, out)
end

--- Downscale plus-proche-voisin d'une Image, EXACTEMENT comme le moteur du
--- jeu (ctx.drawImage avec imageSmoothingEnabled = false) : chaque pixel de
--- sortie prend le pixel source dont le centre est le plus proche. A utiliser
--- pour verifier un personnage dessine a une resolution native plus fine que
--- sa taille d'affichage (drawWidth/drawHeight dans Sprites.ts) : ratio DOIT
--- etre un entier exact (2 ou 3), sinon des colonnes/lignes de pixels sources
--- disparaissent ou un moire apparait. w, h = taille de l'image reduite
--- (round(img.width/ratio), round(img.height/ratio)) ; regarde le resultat
--- avec px.zoom, pas seulement le dessin en haute resolution.
function px.downscale(img, ratio, w, h)
  w = w or math.floor(img.width / ratio + 0.5)
  h = h or math.floor(img.height / ratio + 0.5)
  local out = Image(w, h, ColorMode.RGB)
  for y = 0, h - 1 do
    for x = 0, w - 1 do
      local sx = math.floor((x + 0.5) * ratio)
      local sy = math.floor((y + 0.5) * ratio)
      out:drawPixel(x, y, img:getPixel(sx, sy))
    end
  end
  return out
end

--- Planche de revue : l'image posee sur plusieurs fonds (lignes) a plusieurs
--- echelles (colonnes), dans des cases bordees. C'est la question qui compte :
--- l'asset se lit-il A LA TAILLE DU JEU, sur les fonds ou il sera affiche ?
--- o.scales (defaut {1, 2, 4}) ; o.backgrounds = liste de { fond, case,
--- bordure } (defaut : inventaire clair type Stardew, fond sombre, herbe).
--- Pour une planche d'animation, passe une frame (px.loadImage puis crop) ou
--- la planche entiere.
function px.review(path, img, o)
  o = o or {}
  local scales = o.scales or { 1, 2, 4 }
  local bgs = o.backgrounds or {
    { px.hex("e8b673"), px.hex("f7d9a4"), px.hex("8a4a1f") },   -- inventaire clair
    { px.hex("1f1a2b"), px.hex("2e2840"), px.hex("0f0c16") },   -- fond sombre
    { px.hex("5f9e43"), px.hex("6cb64a"), px.hex("3f7a2d") },   -- herbe
  }
  local PAD = 4
  local iw, ih = img.width, img.height
  local W = PAD
  for _, s in ipairs(scales) do W = W + iw * s + PAD * 4 end
  local rowH = ih * scales[#scales] + PAD * 4
  local out = Image(W, rowH * #bgs + PAD, ColorMode.RGB)
  for bi, bg in ipairs(bgs) do
    local y0 = (bi - 1) * rowH
    for y = y0, y0 + rowH - 1 do for x = 0, W - 1 do out:drawPixel(x, y, bg[1]) end end
    local x0 = PAD
    for _, s in ipairs(scales) do
      local sw, sh = iw * s + PAD * 2, ih * s + PAD * 2
      local sy = y0 + PAD
      for y = 0, sh - 1 do
        for x = 0, sw - 1 do
          local edge = (x < s or y < s or x >= sw - s or y >= sh - s)
          out:drawPixel(x0 + x, sy + y, edge and bg[3] or bg[2])
        end
      end
      for y = 0, ih * s - 1 do
        for x = 0, iw * s - 1 do
          local v = img:getPixel(x // s, y // s)
          if pc.rgbaA(v) > 0 then out:drawPixel(x0 + PAD + x, sy + PAD + y, v) end
        end
      end
      x0 = x0 + sw + PAD * 2
    end
  end
  px.savePng(path, out)
  return out
end

--- Ecrit un fichier .pxs (format : aseprite/README.md) a partir de toiles
--- dont les valeurs sont des caracteres de palette. spec :
---   w, h, scale (apercu), comment (lignes d'en-tete), palette (texte du bloc
---   "palette" tel qu'il doit apparaitre), frames = { {name=, ms=,
---   layers = { {name=, cv=}, ... }}, ... }, tags = { {name, from, to, dir} }
function px.writePxs(path, spec)
  local out = {}
  for _, l in ipairs(spec.comment or {}) do out[#out + 1] = "# " .. l end
  out[#out + 1] = string.format("size %d %d", spec.w, spec.h)
  if spec.scale then out[#out + 1] = "scale " .. spec.scale end
  out[#out + 1] = ""
  out[#out + 1] = spec.palette
  for _, f in ipairs(spec.frames) do
    out[#out + 1] = string.format("frame %s %d", f.name, f.ms)
    for _, l in ipairs(f.layers) do
      out[#out + 1] = "layer " .. l.name
      for y = 0, spec.h - 1 do
        local row = {}
        for x = 0, spec.w - 1 do row[#row + 1] = l.cv.p[y * spec.w + x] or "." end
        out[#out + 1] = table.concat(row)
      end
    end
    out[#out + 1] = ""
  end
  for _, t in ipairs(spec.tags or {}) do
    out[#out + 1] = string.format("tag %s %d %d %s", t[1], t[2], t[3], t[4] or "forward")
  end
  local f = io.open(path, "w") or error("impossible d'ecrire " .. path, 0)
  f:write(table.concat(out, "\n") .. "\n")
  f:close()
end

--- Lance fn en attrapant ses erreurs : Aseprite en mode batch avale
--- certaines erreurs Lua sans rien afficher (code 255 muet). A utiliser pour
--- tout script : px.run(function() ... end)
function px.run(fn)
  local ok, err = pcall(fn)
  if not ok then
    print("[erreur] " .. tostring(err))
    error("", 0) -- os.exit est desactive : seule une erreur rend un code non nul
  end
end

return px
