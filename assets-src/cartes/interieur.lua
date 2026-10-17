-- interieur.lua : briques communes aux cartes peintes des interieurs
-- (appartement, hall et salle d'ESIGELEC, boucherie, Rotomagus).
--
-- Meme methode que maison/maison.lua (la reference validee), mise en commun :
--
--   local src = debug.getinfo(1, "S").source:gsub("^@", "")
--   local DIR = src:match("^(.*)/[^/]*$")
--   local I = dofile(DIR .. "/../interieur.lua")
--   local R = I.room(px, { id = "boucherie", TW = 14, TH = 9, dir = DIR })
--
-- Ce fichier n'a PAS le marqueur @livrable : il n'est lance que par les
-- scripts des cartes.
--
-- Ce que fournit une piece R :
--   * la grille (R:set / R:get, R.tiles), a remplir comme la classe du jeu,
--     puis R:checkGrid(POINTS) : comparaison case par case (et points
--     d'interaction) avec grille_<id>.json, export du jeu par dump_map.ts.
--     Le build echoue au moindre ecart ;
--   * les zones de la "boite" vue de dessus (R.reg : floor / top / bottom /
--     left / right, onglets a 45 degres aux coins), le sol R.sol, les murs
--     (R:paintWalls), la porte du mur du bas (R:southDoor) ;
--   * le calque decor (R:dput, drect, dline, stamp, piece, text) avec le
--     proprietaire de chaque pixel (R.cur = nom du meuble en cours) ;
--   * les ombres portees sur le sol (R.shadow, R.shadow2, R.wallShadow, R:shade)
--     et les taches de soleil (R.sun), par tables de teintes calculees : la
--     palette reste fermee, aucune transparence ;
--   * R:finish(o) : controle au pixel (murs peints sur leurs seules cases,
--     portes sur leurs cases, chaque meuble sur ses cases, points de tap sur
--     leur meuble, points d'arrivee degages), puis sortie .aseprite (calques
--     sol / decor) + .png et agrandissements de controle.

local M = {}

M.Tile = {
  Floor = 7, Wall = 8, Exit = 13, WallWhite = 23, Sofa = 24, TvStand = 25, TableWhite = 26,
  Desk = 27, TeacherDesk = 28, DoorDst = 29, GlassWall = 30, Chair = 31, LoungeTable = 32,
  ButcherCounter = 33, MeatFridge = 35, DinerTable = 36,
  -- Luxembourg-Ville : Clausen, Appartement miteux (entree/cuisine, chambre)
  BarCounter = 42, CopperStill = 43, BackTable = 44, DirtyKitchen = 45, DoorChambre = 46,
  BareBed = 47, StudyDesk = 48,
  -- DLR : Laboratoire mecatronique, AirBnb humide
  Concrete = 51, ConcreteWall = 52, SafetyStripe = 56, RobotArm = 57, Printer3D = 58,
  Whiteboard = 59, DisplayCase = 60, CoffeeMaker = 61, DampFloor = 62, DampWall = 63, PcDesk = 64,
  -- Audun-le-Tiche : entree de l'immeuble, Dernier appartement, Carrefour
  Mailboxes = 70, Cardboard = 71, Shelf = 72, GardenRack = 73, ElevatorDoor = 82, DoorStairs = 83,
  -- Port de Soller : hall de l'Hotel, chambre 44, Restaurant de paella
  Bed = 9, Rug = 11, DoorClosed = 20, DoorChambre44 = 78, MarbleFloor = 79, PaellaTable = 80, PaellaPan = 81,
  -- Est de la Moselle : maison de chatChoux et Choupisson (portes interieures,
  -- cuisine, tapis bleu mer de la chambre de Poulpette)
  DoorRoom = 85, KitchenUnit = 87, SeaRug = 90,
  -- salle de bain et jardin de la maison de la Moselle (09/10/2026)
  Bathtub = 88, Shower = 89, Grass = 2, Flower = 3, Tree = 18, Hedge = 19, WarmPavement = 74,
  Trampoline = 91, DirtPath = 92, GardenFence = 95, VegTomato = 96, VegSalad = 97, VegCarrot = 98,
  VegBeans = 99, Wheelbarrow = 100, WateringCan = 101,
}
-- Bed (9) n'est PAS solide dans le jeu (absent de SOLID_TILES : Poulpette
-- marche sur les lits) ; il est compte ici comme un meuble pour que le
-- controle exige le lit peint sur ses cases.
local SOLID = {
  [8] = true, [23] = true, [24] = true, [25] = true, [26] = true, [27] = true, [28] = true,
  [30] = true, [31] = true, [32] = true, [33] = true, [35] = true, [36] = true,
  [42] = true, [43] = true, [44] = true, [45] = true, [47] = true, [48] = true,
  [52] = true, [57] = true, [58] = true, [59] = true, [60] = true, [61] = true, [63] = true, [64] = true,
  [70] = true, [71] = true, [72] = true, [73] = true, [82] = true,
  [9] = true, [20] = true, [80] = true, [81] = true,
  [87] = true,
  [88] = true, [89] = true, [18] = true, [19] = true, [91] = true, [95] = true, [96] = true, [97] = true,
  [98] = true, [99] = true, [100] = true, [101] = true,
}
M.SOLID = SOLID
-- tuiles de mur (bordure de la piece) ; les boites aux lettres et la porte
-- d'ascenseur sont posees SUR la bordure (cases de mur tapables) : meme
-- controle qu'un mur (aucun pixel de plancher), leur decor est un decor mural
-- (de meme les portes decoratives fermees du hall de l'Hotel, Tile.DoorClosed)
local WALLS = { [8] = true, [23] = true, [30] = true, [52] = true, [63] = true, [70] = true, [82] = true, [20] = true, [19] = true }
M.WALLS = WALLS

-- lettres de pixels 3x5 (enseignes, tableau, ardoises) ----------------------
M.GLYPH = {
  A = { ".#.", "#.#", "###", "#.#", "#.#" }, B = { "##.", "#.#", "##.", "#.#", "##." },
  C = { ".##", "#..", "#..", "#..", ".##" }, D = { "##.", "#.#", "#.#", "#.#", "##." },
  E = { "###", "#..", "##.", "#..", "###" }, F = { "###", "#..", "##.", "#..", "#.." },
  G = { ".##", "#..", "#.#", "#.#", ".##" }, H = { "#.#", "#.#", "###", "#.#", "#.#" },
  I = { "###", ".#.", ".#.", ".#.", "###" }, J = { "..#", "..#", "..#", "#.#", ".#." },
  K = { "#.#", "#.#", "##.", "#.#", "#.#" }, L = { "#..", "#..", "#..", "#..", "###" },
  M = { "#.#", "###", "###", "#.#", "#.#" }, N = { "##.", "#.#", "#.#", "#.#", "#.#" },
  O = { ".#.", "#.#", "#.#", "#.#", ".#." }, P = { "##.", "#.#", "##.", "#..", "#.." },
  Q = { ".#.", "#.#", "#.#", "##.", ".##" }, R = { "##.", "#.#", "##.", "#.#", "#.#" },
  S = { ".##", "#..", ".#.", "..#", "##." }, T = { "###", ".#.", ".#.", ".#.", ".#." },
  U = { "#.#", "#.#", "#.#", "#.#", "###" }, V = { "#.#", "#.#", "#.#", "#.#", ".#." },
  W = { "#.#", "#.#", "###", "###", "#.#" }, X = { "#.#", "#.#", ".#.", "#.#", "#.#" },
  Y = { "#.#", "#.#", ".#.", ".#.", ".#." }, Z = { "###", "..#", ".#.", "#..", "###" },
  ["0"] = { "###", "#.#", "#.#", "#.#", "###" }, ["1"] = { ".#.", "##.", ".#.", ".#.", "###" },
  ["2"] = { "##.", "..#", ".#.", "#..", "###" }, ["3"] = { "##.", "..#", ".#.", "..#", "##." },
  ["4"] = { "#.#", "#.#", "###", "..#", "..#" }, ["5"] = { "###", "#..", "##.", "..#", "##." },
  ["6"] = { ".##", "#..", "###", "#.#", "###" }, ["7"] = { "###", "..#", ".#.", ".#.", ".#." },
  ["8"] = { "###", "#.#", "###", "#.#", "###" }, ["9"] = { "###", "#.#", "###", "..#", "##." },
  ["="] = { "...", "###", "...", "###", "..." }, ["+"] = { "...", ".#.", "###", ".#.", "..." },
  ["-"] = { "...", "...", "###", "...", "..." }, ["("] = { ".#", "#.", "#.", "#.", ".#" },
  [")"] = { "#.", ".#", ".#", ".#", "#." }, ["'"] = { "#", "#", ".", ".", "." },
  ["."] = { ".", ".", ".", ".", "#" }, [":"] = { ".", "#", ".", "#", "." },
  ["/"] = { "..#", "..#", ".#.", "#..", "#.." }, ["?"] = { "##.", "..#", ".#.", "...", ".#." },
  ["!"] = { "#", "#", "#", ".", "#" }, ["^"] = { ".#.", "#.#", "...", "...", "..." },
  ["*"] = { "...", "#.#", ".#.", "#.#", "..." },
}

-- couleurs derivees (ombre, soleil) : table calculee une fois par teinte, la
-- palette reste fermee
local function clamp(v) return math.max(0, math.min(255, math.floor(v + 0.5))) end
function M.darken(px, c, k)
  local pc = px.pc
  return pc.rgba(clamp(pc.rgbaR(c) * k), clamp(pc.rgbaG(c) * k), clamp(pc.rgbaB(c) * (k + 0.05)), 255)
end
function M.lighten(px, c, k)
  local pc = px.pc
  return pc.rgba(clamp(pc.rgbaR(c) * k + 10), clamp(pc.rgbaG(c) * k + 7), clamp(pc.rgbaB(c) * (k - 0.03) + 2), 255)
end
--- Melange de c vers la teinte cible (hex ou couleur) d'une part t (0..1) :
--- lumiere coloree (lueur d'une porte, d'un ecran) par table de teintes.
function M.mix(px, c, target, t)
  local pc = px.pc
  if type(target) == "string" then target = px.hex(target) end
  local function m(a, b) return clamp(a + (b - a) * t) end
  return pc.rgba(m(pc.rgbaR(c), pc.rgbaR(target)), m(pc.rgbaG(c), pc.rgbaG(target)), m(pc.rgbaB(c), pc.rgbaB(target)), 255)
end

function M.room(px, o)
  local R = {}
  local T = o.T or 32
  local TW, TH = o.TW, o.TH
  local W, H = TW * T, TH * T
  R.px, R.id, R.T, R.TW, R.TH, R.W, R.H, R.dir = px, o.id, T, TW, TH, W, H, o.dir
  R.FX0, R.FY0, R.FX1, R.FY1 = T, T, W - T - 1, H - T - 1
  R.tiles = {}
  function R:set(x, y, t) self.tiles[y * TW + x] = t end
  function R:get(x, y) return self.tiles[y * TW + x] end
  function R:fillBorder(borderFn, floorTile)
    for y = 0, TH - 1 do
      for x = 0, TW - 1 do
        local border = x == 0 or y == 0 or x == TW - 1 or y == TH - 1
        self:set(x, y, border and borderFn(x, y) or (floorTile or M.Tile.Floor))
      end
    end
  end

  -- controle 1 : grille et points identiques a ceux du jeu ----------------
  function R:checkGrid(points)
    local path = app.params.grille or (self.dir .. "/grille_" .. (o.file or self.id) .. ".json")
    local f = io.open(path, "r") or error("grille illisible : " .. path, 0)
    local txt = f:read("a"); f:close()
    local w, h = txt:match('"width":(%d+),"height":(%d+)')
    if tonumber(w) ~= TW or tonumber(h) ~= TH then error(string.format("grille : %sx%s au lieu de %dx%d", w, h, TW, TH), 0) end
    local list = txt:match('"tiles":%[([%d,]+)%]') or error("grille : pas de \"tiles\"", 0)
    local i, ecarts = 0, {}
    for v in list:gmatch("%d+") do
      local t = tonumber(v)
      if self.tiles[i] ~= t then ecarts[#ecarts + 1] = string.format("(%d,%d) jeu=%d script=%d", i % TW, i // TW, t, self.tiles[i] or -1) end
      i = i + 1
    end
    if i ~= TW * TH then error("grille : " .. i .. " cases au lieu de " .. TW * TH, 0) end
    local names = {}
    for name, p in pairs(points) do
      names[#names + 1] = name
      local jx, jy = txt:match('"' .. name .. '":{"x":([%d%.]+),"y":([%d%.]+)}')
      if not jx then ecarts[#ecarts + 1] = "point " .. name .. " absent"
      elseif tonumber(jx) ~= p[1] or tonumber(jy) ~= p[2] then
        ecarts[#ecarts + 1] = string.format("point %s jeu=(%s,%s) script=(%g,%g)", name, jx, jy, p[1], p[2])
      end
    end
    if #ecarts > 0 then error("grille differente du jeu : " .. table.concat(ecarts, " ; "), 0) end
    table.sort(names)
    self.points = points
    print(string.format("[ok] grille identique au jeu (%d cases ; points %s)", i, table.concat(names, ", ")))
  end

  -- zones de la boite ------------------------------------------------------
  local FX0, FY0, FX1, FY1 = R.FX0, R.FY0, R.FX1, R.FY1
  local reg, sol = {}, {}
  R.reg, R.sol = reg, sol
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local g
      if x >= FX0 and x <= FX1 and y >= FY0 and y <= FY1 then g = "floor"
      elseif y < FY0 and x >= y and x <= W - 1 - y then g = "top"
      elseif y > FY1 and x >= (H - 1 - y) and x <= W - 1 - (H - 1 - y) then g = "bottom"
      elseif x < FX0 then g = "left"
      else g = "right" end
      reg[y * W + x] = g
    end
  end
  function R:S(x, y, c) if x >= 0 and y >= 0 and x < W and y < H then sol[y * W + x] = c end end

  --- Sol : fn(x, y) -> couleur, pour chaque pixel de la zone plancher.
  function R:paintFloor(fn)
    for y = FY0, FY1 do for x = FX0, FX1 do sol[y * W + x] = fn(x, y) end end
  end

  --- Murs : fn(zone, x, y, d) -> couleur, d = distance au bord exterieur
  --- (0 = contour, peint en OUT ici), puis onglets des coins en MITER.
  function R:paintWalls(fn, OUT, MITER)
    for y = 0, H - 1 do
      for x = 0, W - 1 do
        local g = reg[y * W + x]
        if g ~= "floor" then
          local d = (g == "top") and y or ((g == "bottom") and (H - 1 - y) or ((g == "left") and x or (W - 1 - x)))
          sol[y * W + x] = (d == 0) and OUT or fn(g, x, y, d)
        end
      end
    end
    for k = 1, T - 1 do
      sol[k * W + k] = MITER; sol[k * W + W - 1 - k] = MITER
      sol[(H - 1 - k) * W + k] = MITER; sol[(H - 1 - k) * W + W - 1 - k] = MITER
    end
  end

  -- decor --------------------------------------------------------------------
  local decor = px.canvas(W, H)
  local owner = {}
  R.decor, R.owner = decor, owner
  R.cur = "decor"
  R.shadow, R.shadow2, R.wallShadow, R.sun = {}, {}, {}, {}
  R.door = {}
  --- Lumieres colorees sur le sol (lueur d'une porte, halo d'une applique) :
  --- renvoie un masque ; fn(px, c) -> teinte eclairee, calculee une fois par
  --- teinte (palette fermee). Appliquees apres le soleil, avant les ombres.
  R.tints = {}
  function R:tintMask(fn)
    local t = { mask = {}, fn = fn, map = {} }
    self.tints[#self.tints + 1] = t
    return t.mask
  end
  --- Halo elliptique (cx, cy, rx, ry) dans un masque, borne au plancher.
  function R:ellipseMask(mask, cx, cy, rx, ry)
    for y = math.floor(cy - ry), math.ceil(cy + ry) do
      for x = math.floor(cx - rx), math.ceil(cx + rx) do
        local dx, dy = (x - cx) / rx, (y - cy) / ry
        if dx * dx + dy * dy <= 1 and x >= 0 and y >= 0 and x < W and y < H then mask[y * W + x] = true end
      end
    end
  end
  function R:dput(x, y, col)
    x, y = math.floor(x), math.floor(y)
    if x < 0 or y < 0 or x >= W or y >= H then return end
    decor:set(x, y, col)      -- set : crochet de l'avant-plan 2.5D (cartes/avant.lua), s'il y en a un
    owner[y * W + x] = col and self.cur or nil
  end
  function R:drect(x0, y0, x1, y1, col) for y = y0, y1 do for x = x0, x1 do self:dput(x, y, col) end end end
  function R:dline(x0, y0, x1, y1, col)
    local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
    for k = 0, n do
      local t = (n == 0) and 0 or k / n
      self:dput(math.floor(x0 + (x1 - x0) * t + 0.5), math.floor(y0 + (y1 - y0) * t + 0.5), col)
    end
  end
  --- Grille de caracteres ; '.' = rien, map traduit chaque caractere.
  function R:stamp(x0, y0, rows, map)
    for j, row in ipairs(rows) do
      for i = 1, #row do
        local ch = row:sub(i, i)
        if ch ~= "." then self:dput(x0 + i - 1, y0 + j - 1, map[ch]) end
      end
    end
  end
  --- Pose une petite toile locale avec son contour 1 px (4-voisinage).
  function R:piece(cv, ox, oy, outline)
    for y = -1, cv.h do
      for x = -1, cv.w do
        local v = cv:get(x, y)
        if v then self:dput(ox + x, oy + y, v)
        elseif outline then
          if cv:get(x + 1, y) or cv:get(x - 1, y) or cv:get(x, y + 1) or cv:get(x, y - 1) then self:dput(ox + x, oy + y, outline) end
        end
      end
    end
  end
  --- Texte en lettres 3x5 (M.GLYPH), coin haut gauche (x0, y0) ; renvoie la
  --- largeur. Ne peint que les '#'.
  function R:text(x0, y0, str, col)
    local x = x0
    for k = 1, #str do
      local ch = str:sub(k, k)
      if ch == " " then x = x + 3
      else
        local g = M.GLYPH[ch] or error("lettre absente : " .. ch, 0)
        for j = 1, 5 do
          for i = 1, #g[j] do if g[j]:sub(i, i) == "#" then self:dput(x + i - 1, y0 + j - 1, col) end end
        end
        x = x + #g[1] + 1
      end
    end
    return x - x0 - 1
  end
  function R.textWidth(str)
    local w = 0
    for k = 1, #str do
      local ch = str:sub(k, k)
      w = w + ((ch == " ") and 3 or (#M.GLYPH[ch][1] + 1))
    end
    return w - 1
  end
  function R:shade(mask, x0, y0, x1, y1)
    for y = y0, y1 do for x = x0, x1 do if x >= 0 and y >= 0 and x < W and y < H then mask[y * W + x] = true end end end
  end
  --- Ombre portee d'un meuble pose au sol, lumiere en haut a gauche : bande
  --- sous l'avant (profonde puis normale) et bande a droite.
  function R:castShadow(x0, y0, x1, y1, depth)
    depth = depth or 2
    self:shade(self.shadow2, x0 + 3, y1 + 1, x1 + 2, y1 + depth)
    self:shade(self.shadow, x0 + 5, y1 + depth + 1, x1 + 1, y1 + depth + 1)
    self:shade(self.shadow2, x1 + 1, y0 + 3, x1 + depth, y1 + depth)
    self:shade(self.shadow, x1 + depth + 1, y0 + 5, x1 + depth + 1, y1 + depth)
  end
  --- Ombre des murs sur le plancher (sous le mur du fond, contre le mur gauche).
  function R:wallShadows()
    self:shade(self.shadow2, FX0, FY0, FX1, FY0 + 1)
    self:shade(self.shadow, FX0, FY0 + 2, FX1, FY0 + 4)
    self:shade(self.shadow2, FX0, FY0, FX0 + 1, FY1)
    self:shade(self.shadow, FX0 + 2, FY0, FX0 + 4, FY1)
  end

  --- Porte du mur du bas (case de sortie), comme la maison : montants,
  --- seuil, ouverture sombre, et ce qu'on voit dehors sur les `rows`
  --- dernieres rangees (outside(x, y, k), k = 0 pour la rangee la plus haute).
  function R:southDoor(p)
    local DX0 = p.tx * T
    local ox0, ox1 = DX0 + (p.inset or 4), DX0 + T - 1 - (p.inset or 4)
    for y = FY1 + 1, H - 1 do
      for x = DX0 + 1, DX0 + T - 2 do
        local col
        if x < ox0 or x > ox1 then
          local d = (x < ox0) and (x - DX0 - 1) or (DX0 + T - 2 - x)
          col = (d == 0) and p.line or ((x < ox0) and ((d == 1) and p.postLt or p.post) or ((d == 1) and p.postDk or p.post))
        elseif y <= FY1 + 2 then
          col = (y == FY1 + 1) and p.postLt or p.post
        else
          col = (y <= FY1 + 5) and p.dark2 or p.dark
          self.door[y * W + x] = true
        end
        sol[y * W + x] = col
      end
    end
    local rows = p.rows or 4
    for x = ox0, ox1 do
      for y = H - rows, H - 1 do
        local c = p.outside(x, y, y - (H - rows))
        if c then sol[y * W + x] = c end
      end
    end
    return ox0, ox1
  end

  -- sortie -------------------------------------------------------------------
  --- o.furniture = { {name=, kind=, tol=, over=, overWall=}, ... } ;
  --- o.wallDecor = { noms poses sur les murs } ; o.flat = { noms a plat } ;
  --- o.taps = { {point, nom du meuble} } ; o.free = { points degages } ;
  --- o.portals = { [tile] = true } (portes : ouverture de o.minDoor px au moins) ;
  --- o.zooms = { {suffixe, x, y, w, h} }.
  function R:finish(p)
    local pcx = px.pc
    -- ombres et soleil sur le sol (jamais sur un meuble : le decor est au-dessus)
    local SH, SH2, SUN = {}, {}, {}
    local function apply(mask, map, k, fn)
      for key in pairs(mask) do
        local c = sol[key]
        if c and reg[key] == "floor" then
          if not map[c] then map[c] = fn(px, c, k) end
          sol[key] = map[c]
        end
      end
    end
    apply(self.sun, SUN, p.sunK or 1.07, M.lighten)
    for _, t in ipairs(self.tints) do
      for key in pairs(t.mask) do
        local c = sol[key]
        if c and reg[key] == "floor" then
          if not t.map[c] then t.map[c] = t.fn(px, c) end
          sol[key] = t.map[c]
        end
      end
    end
    apply(self.shadow, SH, p.shadeK or 0.87, M.darken)
    apply(self.shadow2, SH2, p.shade2K or 0.76, M.darken)
    local WSH = {}
    for key in pairs(self.wallShadow) do
      local c = sol[key]
      if c and not decor.p[key] then
        if not WSH[c] then WSH[c] = M.darken(px, c, p.shadeK or 0.87) end
        sol[key] = WSH[c]
      end
    end

    -- controle 2 : murs, portes et meubles alignes sur la grille
    local errs = {}
    local portals = p.portals or { [M.Tile.Exit] = true }
    local minDoor = p.minDoor or (20 * 24)
    local furn, known = {}, {}
    for _, f in ipairs(p.furniture or {}) do furn[f.kind] = furn[f.kind] or {}; table.insert(furn[f.kind], f); known[f.name] = "furniture" end
    for _, n in ipairs(p.wallDecor or {}) do known[n] = "wall" end
    for _, n in ipairs(p.flat or {}) do known[n] = "flat" end
    for ty = 0, TH - 1 do
      for tx = 0, TW - 1 do
        local t = self.tiles[ty * TW + tx]
        local wallPx, floorPx, doorPx = 0, 0, 0
        for y = ty * T, ty * T + T - 1 do
          for x = tx * T, tx * T + T - 1 do
            local i = y * W + x
            if reg[i] == "floor" then floorPx = floorPx + 1 else wallPx = wallPx + 1 end
            if self.door[i] then doorPx = doorPx + 1 end
          end
        end
        local isWall = WALLS[t] or false
        if isWall and (floorPx > 0 or doorPx > 0) then
          errs[#errs + 1] = string.format("(%d,%d) mur : %d px de plancher, %d px de porte", tx, ty, floorPx, doorPx)
        elseif portals[t] then
          if doorPx < minDoor then errs[#errs + 1] = string.format("(%d,%d) porte : ouverture de %d px seulement", tx, ty, doorPx) end
        elseif not isWall and wallPx > 0 then
          errs[#errs + 1] = string.format("(%d,%d) case praticable : %d px de mur", tx, ty, wallPx)
        end
        if SOLID[t] and not isWall and not furn[t] then
          errs[#errs + 1] = string.format("(%d,%d) case solide (%d) sans meuble declare", tx, ty, t)
        end
      end
    end
    -- chaque meuble : present au centre de chacune de ses cases, centre sur
    -- elles (tol), et ne deborde pas de plus de `over` px sur une case
    -- praticable (ni sur les murs, sauf overWall)
    local seen = {}
    for i, n in pairs(owner) do
      if not known[n] and not seen[n] then seen[n] = true; errs[#errs + 1] = "decor '" .. n .. "' non declare" end
    end
    local function tileOf(i) local x, y = i % W, i // W; return self.tiles[(y // T) * TW + (x // T)], x, y end
    for _, list in pairs(furn) do
      for _, f in ipairs(list) do
        local x0, y0, x1, y1 = math.huge, math.huge, -1, -1
        local cases = {}
        for ty = 0, TH - 1 do
          for tx = 0, TW - 1 do
            if self.tiles[ty * TW + tx] == f.kind then
              cases[#cases + 1] = { tx * T, ty * T }
              local mx, my = tx * T + 16, ty * T + 16
              if owner[my * W + mx] ~= f.name and not f.shared then
                errs[#errs + 1] = string.format("%s absent du centre de sa case (%d,%d) (%s)", f.name, tx, ty, tostring(owner[my * W + mx]))
              end
            end
          end
        end
        local cx0, cy0, cx1, cy1 = math.huge, math.huge, -1, -1
        for _, c in ipairs(cases) do cx0, cy0, cx1, cy1 = math.min(cx0, c[1]), math.min(cy0, c[2]), math.max(cx1, c[1] + T), math.max(cy1, c[2] + T) end
        local over, worst = f.over or 14, 0
        local reported = false
        for i, n in pairs(owner) do
          if n == f.name then
            local t, x, y = tileOf(i)
            x0, y0, x1, y1 = math.min(x0, x), math.min(y0, y), math.max(x1, x), math.max(y1, y)
            if reg[i] ~= "floor" and not f.overWall and not reported then
              errs[#errs + 1] = string.format("%s deborde sur le mur en (%d,%d)", f.name, x, y); reported = true
            elseif not SOLID[t] then
              local best = math.huge
              for _, c in ipairs(cases) do
                local dx = math.max(c[1] - x, 0, x - (c[1] + T - 1))
                local dy = math.max(c[2] - y, 0, y - (c[2] + T - 1))
                best = math.min(best, math.max(dx, dy))
              end
              worst = math.max(worst, best)
            end
          end
        end
        if worst > over then errs[#errs + 1] = string.format("%s deborde de %d px sur une case praticable (max %d)", f.name, worst, over) end
        if f.tol then
          local dx = (x0 + x1 + 1) / 2 - (cx0 + cx1) / 2
          local dy = (y0 + y1 + 1) / 2 - (cy0 + cy1) / 2
          if math.abs(dx) > f.tol or math.abs(dy) > f.tol then
            errs[#errs + 1] = string.format("%s decentre de (%g,%g) par rapport a ses cases", f.name, dx, dy)
          end
        end
        print(string.format("  %s : x %d..%d, y %d..%d (cases x %d..%d, y %d..%d), debord %d px", f.name, x0, x1, y0, y1, cx0, cx1 - 1, cy0, cy1 - 1, worst))
      end
    end
    for n, k in pairs(known) do
      if k == "wall" then
        for i, o2 in pairs(owner) do
          if o2 == n and reg[i] == "floor" then errs[#errs + 1] = string.format("%s (mur) sur le plancher en (%d,%d)", n, i % W, i // W); break end
        end
      end
    end
    local function at(pt) return math.floor(pt[2]) * W + math.floor(pt[1]) end
    for _, tp in ipairs(p.taps or {}) do
      local pt = self.points[tp[1]] or error("point inconnu : " .. tp[1], 0)
      if owner[at(pt)] ~= tp[2] then errs[#errs + 1] = string.format("point %s hors de %s (%s)", tp[1], tp[2], tostring(owner[at(pt)])) end
    end
    for _, name in ipairs(p.free or {}) do
      local pt = self.points[name] or error("point inconnu : " .. name, 0)
      local ow = owner[at(pt)]
      if reg[at(pt)] ~= "floor" or (ow and known[ow] ~= "flat") then errs[#errs + 1] = "point " .. name .. " encombre (" .. tostring(ow) .. ")" end
    end
    if #errs > 0 then error("piece non conforme a la grille : " .. table.concat(errs, " ; "), 0) end
    print("[ok] murs, portes et meubles alignes sur la grille")

    -- sortie
    local solCv = px.canvas(W, H)
    solCv.p = sol
    local out = app.params.out
    local base = "map_" .. (o.file or self.id)
    local flat = px.save(out .. "/" .. base, W, H, {
      { name = "sol", img = px.toImage(solCv) },
      { name = "decor", img = px.toImage(decor) },
    })
    local prev = app.params.preview or out
    for _, z in ipairs(p.zooms or {}) do
      px.zoom(prev .. "/" .. base .. "_" .. z[1] .. "_x3.png", flat, 3, z[2], z[3], z[4], z[5])
    end
    px.zoom(prev .. "/" .. base .. "_x2.png", flat, 2, 0, 0, W, H)
    -- p.forbid = { "rrggbb" = "raison" } : teintes reservees (sprites que les
    -- tests de fumee comptent a l'ecran), interdites sur la carte
    local forbid = {}
    for hex, why in pairs(p.forbid or {}) do forbid[px.hex(hex)] = why end
    local counts, ncol = {}, 0
    for y = 0, H - 1 do
      for x = 0, W - 1 do
        local v = flat:getPixel(x, y)
        if pcx.rgbaA(v) ~= 255 then error(string.format("pixel non opaque en (%d,%d)", x, y), 0) end
        if not counts[v] then counts[v] = true; ncol = ncol + 1 end
        if forbid[v] then error(string.format("teinte reservee (%s) en (%d,%d)", forbid[v], x, y), 0) end
      end
    end
    print(string.format("[ok] %s : %dx%d, %d couleurs, 2 calques (sol, decor)", base, W, H, ncol))
    return flat
  end

  return R
end

--- Parquet a batons rompus (chevrons a 90 degres) : lames de w x 2w.
--- Renvoie fn(x, y) -> id de lame (entier), u (position le long de la lame),
--- v (position en travers), horizontale ? ; origine (ox, oy).
function M.herringbone(w, W, H, ox, oy)
  local id = {}
  local info = {}
  local n = 0
  local L = 2 * w
  local span = (W + H) // w + 4
  for j = -span, span do
    for k = -span, span do
      local bx, by = ox + (k - j) * w, oy + (k + j) * w
      local horiz = (k % 2 == 0)
      local bw, bh = horiz and L or w, horiz and w or L
      if bx + bw > 0 and by + bh > 0 and bx < W and by < H then
        n = n + 1
        info[n] = { bx, by, horiz }
        for y = math.max(0, by), math.min(H - 1, by + bh - 1) do
          for x = math.max(0, bx), math.min(W - 1, bx + bw - 1) do id[y * W + x] = n end
        end
      end
    end
  end
  return function(x, y)
    local b = id[y * W + x]
    if not b then return nil end
    local bx, by, horiz = info[b][1], info[b][2], info[b][3]
    if horiz then return b, x - bx, y - by, true, L, w end
    return b, y - by, x - bx, false, L, w
  end
end

-- ============================================================================
-- Briques de decor reutilisables (maison de la Moselle, 08/10/2026). Toutes
-- dessinent avec R.cur courant : le controle sait a qui appartient chaque
-- pixel. Teintes passees en parametres : chaque carte garde sa palette.
-- ============================================================================

--- Crayon sur une cible : toile px.canvas (set) ou piece R (dput).
---   d.p(x,y,c)  d.r(x0,y0,x1,y1,c)  d.h(x0,x1,y,c)  d.v(x,y0,y1,c)
---   d.l(x0,y0,x1,y1,c)  d.e(cx,cy,rx,ry,c) (ellipse pleine)  d.s(x,y,rows,map)
function M.pen(target)
  local put
  if target.dput then put = function(x, y, c) target:dput(x, y, c) end
  else put = function(x, y, c) target:set(x, y, c) end end
  local d = { put = put }
  function d.p(x, y, c) put(math.floor(x), math.floor(y), c) end
  function d.r(x0, y0, x1, y1, c) for y = y0, y1 do for x = x0, x1 do put(x, y, c) end end end
  function d.h(x0, x1, y, c) for x = x0, x1 do put(x, y, c) end end
  function d.v(x, y0, y1, c) for y = y0, y1 do put(x, y, c) end end
  function d.l(x0, y0, x1, y1, c)
    local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
    for k = 0, n do
      local t = (n == 0) and 0 or k / n
      put(math.floor(x0 + (x1 - x0) * t + 0.5), math.floor(y0 + (y1 - y0) * t + 0.5), c)
    end
  end
  function d.e(cx, cy, rx, ry, c)
    for y = math.floor(cy - ry), math.ceil(cy + ry) do
      for x = math.floor(cx - rx), math.ceil(cx + rx) do
        local dx, dy = (x - cx) / (rx + 0.45), (y - cy) / (ry + 0.45)
        if dx * dx + dy * dy <= 1 then put(x, y, c) end
      end
    end
  end
  function d.s(x0, y0, rows, map)
    for j, row in ipairs(rows) do
      for i = 1, #row do
        local ch = row:sub(i, i)
        if ch ~= "." and map[ch] then put(x0 + i - 1, y0 + j - 1, map[ch]) end
      end
    end
  end
  return d
end

--- Objet pose avec son contour : fn(d, w, h) dessine sur une toile locale
--- w x h (crayon d), puis la toile est posee en (ox, oy) avec un contour 1 px
--- en 4-voisinage (line).
function M.obj(R, ox, oy, w, h, line, fn)
  local cv = R.px.canvas(w, h)
  fn(M.pen(cv), w, h)
  R:piece(cv, ox, oy, line)
  return cv
end
--- Meme chose en coordonnees de la carte : fn(d) dessine dans la boite
--- (x0..x1, y0..y1), posee avec son contour line (nil = sans contour).
function M.objAt(R, x0, y0, x1, y1, line, fn)
  local cv = R.px.canvas(x1 - x0 + 1, y1 - y0 + 1)
  fn(M.pen({ set = function(_, x, y, c) cv:set(x - x0, y - y0, c) end }))
  R:piece(cv, x0, y0, line)
  return cv
end

--- Parquet a grandes lames horizontales (vue de dessus) : o.rowH (hauteur
--- d'une lame, joint compris), o.minL / o.maxL (longueurs), o.tones (teintes
--- de lames, choisies par lame), o.joint, o.lt (arete claire en haut de lame),
--- o.grain (veinage), o.knot, o.seed. Renvoie fn(x, y) -> couleur, et
--- fn.plank(x, y) -> identifiant de lame (usure, taches).
function M.planks(px, o)
  local hash, vnoise = px.hash, px.vnoise
  local rowH, minL, maxL, seed = o.rowH or 9, o.minL or 56, o.maxL or 128, o.seed or 7001
  local rows = {}
  local function row(r)
    if rows[r] then return rows[r] end
    local cuts = {}
    local x = -math.floor(hash(r, 0, seed) * maxL)
    local k = 0
    while x < (o.W or 4000) do
      k = k + 1
      cuts[#cuts + 1] = x
      x = x + minL + math.floor(hash(r, k, seed + 1) * (maxL - minL))
    end
    cuts[#cuts + 1] = x
    rows[r] = cuts
    return cuts
  end
  local function find(x, y)
    local r = (y - (o.oy or 0)) // rowH
    local cuts = row(r)
    for i = 1, #cuts - 1 do
      if x >= cuts[i] and x < cuts[i + 1] then return r, i, x - cuts[i], cuts[i + 1] - cuts[i] end
    end
    return r, 0, 0, 1
  end
  local t = {}
  function t.plank(x, y) local r, i = find(x, y); return r * 1000 + i end
  setmetatable(t, { __call = function(_, x, y)
    local r, i, u, len = find(x, y)
    local v = (y - (o.oy or 0)) % rowH
    if v == rowH - 1 then return o.joint end
    if u == 0 then return o.joint end
    local tones = o.tones
    local c = tones[1 + math.floor(hash(r, i, seed + 2) * #tones)]
    if v == 0 and o.lt then c = o.lt end
    -- veinage : traits longs et fins, decales par lame
    if o.grain and v >= 2 and v <= rowH - 3 then
      local gv = 2 + math.floor(hash(r, i, seed + 3) * (rowH - 4))
      if v == gv and vnoise(x, r * 13, 23, seed + 4) > 0.55 then c = o.grain end
      if v == gv + 1 and vnoise(x, r * 13, 23, seed + 4) > 0.78 then c = o.grain end
    end
    -- noeud du bois, rare
    if o.knot and hash(r, i, seed + 5) < 0.18 then
      local kx = math.floor(len * (0.25 + 0.5 * hash(r, i, seed + 6)))
      local kv = 3 + math.floor(hash(r, i, seed + 7) * (rowH - 6))
      if (u == kx or u == kx + 1) and v == kv then c = o.knot end
      if u == kx - 1 and v == kv and o.grain then c = o.grain end
    end
    return c
  end })
  return t
end

--- Murs d'une piece habitee (vue de dessus a onglets) : peinture, moulure
--- (cimaise) et plinthes. o = { cap, capLt, miter, paint = {deep, dk, base,
--- lt}, lower = {dk, base} (soubassement, optionnel), rail = {dk, base, lt},
--- railY (rangee de la cimaise sur le mur du haut, defaut 17), plinth = {dk,
--- base, lt}, bottom = {seam, base, lt}, side = {dk, base}, sideLower,
--- pattern(x, y) -> couleur ou nil (papier peint du mur du haut) }.
function M.wallPainter(px, R, o)
  local T = R.T
  local railY = o.railY or 17
  return function(g, x, y, d)
    if g == "top" then
      if y == 1 then return o.capLt elseif y == 2 then return o.cap end
      if y == 3 then return o.paint[1] end
      if y >= 28 then return (y == 28) and o.plinth[3] or ((y == 31) and o.plinth[1] or o.plinth[2]) end
      if y == railY - 1 then return o.rail[3] elseif y == railY then return o.rail[2] elseif y == railY + 1 then return o.rail[1] end
      if y > railY + 1 then
        if o.lower then return (y == 27) and o.lower[1] or o.lower[2] end
        return (y == 27) and o.paint[2] or o.paint[3]
      end
      if o.pattern then local c = o.pattern(x, y); if c then return c end end
      return (y == 4) and o.paint[2] or ((y <= 6) and o.paint[4] or o.paint[3])
    elseif g == "bottom" then
      if d == 31 then return o.bottom[3] elseif d == 30 then return o.paint[4] elseif d == 29 then return o.bottom[1] end
      return ((x % 64) == 0) and o.bottom[1] or o.bottom[2]
    else
      local left = (g == "left")
      if d <= 2 then return left and o.cap or o.capLt end
      if d == 3 then return o.miter end
      if d == T - 1 then return o.plinth[1] end
      if d == T - 2 or d == T - 3 then return o.plinth[2] end
      if d == 17 then return o.rail[2] elseif d == 16 then return left and o.rail[3] or o.rail[2] elseif d == 18 then return o.rail[1] end
      if d > 18 and o.sideLower then return left and o.sideLower[2] or o.sideLower[1] end
      if (y % 16) == 0 and o.sideStripe then return left and o.side[1] or o.side[1] end
      return left and o.side[2] or o.side[1]
    end
  end
end

--- Cadre photo : bord (o.frame = {dk, base, lt}), passe-partout (o.mat) et
--- image o.paint(d, x0, y0, x1, y1) dans la fenetre. Ombre a droite sur le
--- mur si o.wall (masque R.wallShadow).
function M.frame(R, x0, y0, x1, y1, o)
  local d = M.pen(R)
  local F = o.frame
  d.r(x0, y0, x1, y1, o.line)
  d.r(x0 + 1, y0 + 1, x1 - 1, y1 - 1, F[2])
  d.h(x0 + 1, x1 - 1, y0 + 1, F[3]); d.v(x0 + 1, y0 + 1, y1 - 1, F[3])
  d.h(x0 + 2, x1 - 1, y1 - 1, F[1]); d.v(x1 - 1, y0 + 2, y1 - 1, F[1])
  local b = o.border or 2
  local ix0, iy0, ix1, iy1 = x0 + b, y0 + b, x1 - b, y1 - b
  if o.mat then
    d.r(ix0, iy0, ix1, iy1, o.mat)
    ix0, iy0, ix1, iy1 = ix0 + 1, iy0 + 1, ix1 - 1, iy1 - 1
  end
  if o.paint then o.paint(d, ix0, iy0, ix1, iy1) end
  if o.wall ~= false then R:shade(R.wallShadow, x1 + 1, y0 + 1, x1 + 1, y1 + 1); R:shade(R.wallShadow, x0 + 1, y1 + 1, x1, y1 + 1) end
  return ix0, iy0, ix1, iy1
end

--- Deux silhouettes serrees (photo de couple, sans visage) dans (x0..x1,
--- y0..y1) : tetes rondes de teintes chair differentes, epaules colorees.
--- o = { skin1, skin2, shirt1, shirt2, hair1, hair2 (optionnels), lean }.
function M.couple(d0, x0, y0, x1, y1, o)
  -- crayon borne a la fenetre de la photo (les epaules sortent par le bas)
  local d = M.pen({ set = function(_, x, y, c) if x >= x0 and x <= x1 and y >= y0 and y <= y1 then d0.p(x, y, c) end end })
  local w, h = x1 - x0 + 1, y1 - y0 + 1
  local r = math.max(1, math.floor(math.min(w / 5, h / 4.2)))
  local cx1, cx2 = x0 + math.floor(w * 0.34), x0 + math.floor(w * 0.66)
  local cy = y0 + math.floor(h * 0.42)
  -- epaules (demi-ellipses qui sortent du bas)
  d.e(cx1, y1 + r * 0.6, r * 1.7, r * 1.6, o.shirt1)
  d.e(cx2, y1 + r * 0.6, r * 1.7, r * 1.6, o.shirt2)
  d.e(cx1, cy, r, r, o.skin1)
  d.e(cx2, cy - (o.lean or 0), r, r, o.skin2)
  if o.hair1 then d.e(cx1, cy - r * 0.6, r, r * 0.5, o.hair1) end
  if o.hair2 then d.e(cx2, cy - (o.lean or 0) - r * 0.6, r, r * 0.5, o.hair2) end
end

--- Guirlande d'ampoules : fil qui pend en chainette entre (x0, y) et (x1, y),
--- creux o.sag, une ampoule 2x2 toutes les o.step px (teintes o.bulbs en
--- alternance), reflet o.glow au-dessus.
function M.garland(R, x0, x1, y, o)
  local d = M.pen(R)
  local sag, step = o.sag or 3, o.step or 14
  local function yy(x)
    local spans = o.spans or 1
    local L = (x1 - x0) / spans
    local u = ((x - x0) % L) / L
    return y + math.floor(sag * 4 * u * (1 - u) + 0.5)
  end
  for x = x0, x1 do d.p(x, yy(x), o.wire) end
  local k = 0
  for x = x0 + (o.first or 4), x1 - 2, step do
    k = k + 1
    local by = yy(x) + 1
    local c = o.bulbs[1 + (k - 1) % #o.bulbs]
    d.r(x, by, x + 1, by + 1, c)
    if o.glow then d.p(x, by, o.glow) end
    if o.halo then R:shade(o.halo, x - 2, by + 3, x + 3, by + 4) end
  end
end

--- Plante suspendue (macrame) au mur du haut, centree en cx : crochet, cordes,
--- pot, feuilles retombantes (o.leaf = {dk, base, lt}, o.pot = {dk, base, lt},
--- o.cord, o.line, o.trail = longueur max des tiges, o.bottom = y max).
function M.hangingPlant(R, cx, y0, o)
  local d = M.pen(R)
  local hash = R.px.hash
  local bottom = o.bottom or 30
  d.p(cx, y0, o.line); d.p(cx, y0 + 1, o.cord)
  -- cordes en V jusqu'au pot
  local py = y0 + (o.cordLen or 7)
  for k = 0, py - y0 - 2 do
    local s = math.floor(k * 0.6)
    d.p(cx - s, y0 + 2 + k, o.cord); d.p(cx + s, y0 + 2 + k, o.cord)
  end
  -- pot
  local pw = o.potW or 5
  d.r(cx - pw - 1, py, cx + pw + 1, py + 6, o.line)
  d.r(cx - pw, py + 1, cx + pw, py + 5, o.pot[2])
  d.h(cx - pw, cx + pw, py + 1, o.pot[3]); d.v(cx - pw, py + 1, py + 5, o.pot[3])
  d.v(cx + pw, py + 2, py + 5, o.pot[1]); d.h(cx - pw + 1, cx + pw, py + 5, o.pot[1])
  for x = cx - pw + 1, cx + pw - 1, 2 do d.p(x, py + 3, o.cord) end
  -- feuillage sur le pot puis tiges qui retombent (feuilles alternees)
  local L = o.leaf
  for k = -pw - 2, pw + 2 do
    local hgt = 2 + math.floor(hash(cx + k, 3, 9101) * 3)
    for j = 0, hgt do d.p(cx + k, py - j, (j == hgt) and L[3] or ((k < 0) and L[2] or L[1])) end
  end
  local stems = o.stems or { -pw - 1, -2, 2, pw + 1 }
  for si, sx in ipairs(stems) do
    local len = math.min(bottom - py - 4, math.floor((o.trail or 18) * (0.55 + 0.45 * hash(si, cx, 9102))))
    local x = cx + sx
    for j = 0, len do
      local yy = py + 4 + j
      local wob = math.floor(math.sin((j + si * 2) * 0.55) * 1.2 + 0.5)
      d.p(x + wob, yy, L[1])
      if j % 3 == 1 then
        local side = ((j // 3 + si) % 2 == 0) and -1 or 1
        d.p(x + wob + side, yy, L[2]); d.p(x + wob + side * 2, yy, L[3]); d.p(x + wob + side, yy + 1, L[2])
      end
    end
  end
end

--- Fenetre du mur du haut (x0..x1, y0..y1) : cadre o.frame = {dk, base, lt},
--- croisillons, vitre peinte par o.view(d, x0, y0, x1, y1) (ciel, arbre...),
--- appui o.sill, rideaux o.curtain = {dk, base, lt} de part et d'autre
--- (largeur o.cw), tringle o.rod. Pose la tache de soleil au sol si o.sun :
--- parallelogramme qui glisse vers le bas-droite, croisillons a l'ombre.
function M.windowTop(R, x0, x1, y0, y1, o)
  local d = M.pen(R)
  local F = o.frame
  d.r(x0 - 1, y0 - 1, x1 + 1, y1 + 1, o.line)
  d.r(x0, y0, x1, y1, F[2])
  local gx0, gy0, gx1, gy1 = x0 + 2, y0 + 2, x1 - 2, y1 - 2
  o.view(d, gx0, gy0, gx1, gy1)
  -- croisillons
  local mx = {}
  local n = o.panes or 2
  for k = 1, n - 1 do mx[#mx + 1] = gx0 + math.floor((gx1 - gx0) * k / n) end
  for _, x in ipairs(mx) do d.v(x, gy0, gy1, F[2]); d.v(x + 1, gy0, gy1, F[1]) end
  if o.hbar then local hy = gy0 + math.floor((gy1 - gy0) * o.hbar); d.h(gx0, gx1, hy, F[2]); d.h(gx0, gx1, hy + 1, F[1]) end
  d.h(x0, x1, y0, F[3]); d.v(x0, y0, y1, F[3]); d.v(x1, y0 + 1, y1, F[1])
  -- reflet de vitre (deux traits en biais)
  if o.glint then
    for k = 0, 3 do d.p(gx0 + 3 + k, gy0 + 5 - k, o.glint); d.p(gx0 + 6 + k, gy0 + 6 - k, o.glint) end
  end
  -- appui de fenetre
  if o.sill then d.r(x0 - 3, y1 + 1, x1 + 3, y1 + 2, o.sill[2]); d.h(x0 - 3, x1 + 3, y1 + 1, o.sill[3]); d.h(x0 - 3, x1 + 3, y1 + 3, o.line) end
  -- rideaux
  if o.curtain then
    local C, cw = o.curtain, o.cw or 6
    for _, side in ipairs({ -1, 1 }) do
      local cx0 = (side < 0) and (x0 - cw + 2) or (x1 - 1)
      for y = y0 - 2, y1 + (o.cDrop or 2) do
        local tie = (y >= y0 + math.floor((y1 - y0) * 0.55) and y <= y0 + math.floor((y1 - y0) * 0.55) + 2)
        local w = tie and (cw - 2) or cw
        for x = 0, w - 1 do
          local xx = (side < 0) and (cx0 + x) or (cx0 + cw - 1 - x)
          local c = ((x + (side < 0 and 0 or 1)) % 3 == 0) and C[1] or C[2]
          if x == 0 and side < 0 then c = C[3] end
          d.p(xx, y, c)
        end
        local edge = (side < 0) and (cx0 + w) or (cx0 + cw - 1 - w)
        d.p(edge, y, o.line)
        if tie and o.tie then d.p((side < 0) and (cx0 + 1) or (cx0 + cw - 2), y, o.tie) end
      end
    end
  end
  if o.rod then
    d.h(x0 - (o.cw or 6) - 1, x1 + (o.cw or 6) + 1, y0 - 3, o.rod[2]); d.p(x0 - (o.cw or 6) - 2, y0 - 3, o.rod[1]); d.p(x1 + (o.cw or 6) + 2, y0 - 3, o.rod[1])
  end
  if o.sun then
    local len, slope = o.sun.len or 70, o.sun.slope or 0.5
    for y = R.FY0, R.FY0 + len do
      local s = (y - R.FY0) * slope
      for x = math.floor(gx0 + s), math.floor(gx1 + s) do
        local onBar = false
        for _, bx in ipairs(mx) do if math.abs(x - math.floor(bx + s)) <= 1 then onBar = true end end
        if not onBar then R.sun[y * R.W + x] = true end
      end
    end
  end
  R:shade(R.wallShadow, x1 + 2, y0, x1 + 3, y1 + 1)
  return gx0, gy0, gx1, gy1
end

--- Porte entrouverte du mur du haut (case tx) : chambranle, vantail ouvert
--- contre le mur (o.leaf = {dk, base, lt}), ouverture sur la piece d'a cote
--- (o.inside = {fond, sol, lueur}), seuil. Marque les pixels d'ouverture dans
--- R.door (controle des portails). Renvoie x0, x1 de l'ouverture.
function M.doorTop(R, tx, o)
  local d = M.pen(R)
  local T = R.T
  local X0 = tx * T
  local x0, x1 = X0 + 4, X0 + T - 5
  local y0 = o.top or 4
  -- chambranle
  d.r(x0 - 3, y0 - 2, x1 + 3, 31, o.line)
  d.r(x0 - 2, y0 - 1, x1 + 2, 31, o.trim[2])
  d.v(x0 - 2, y0 - 1, 31, o.trim[3]); d.h(x0 - 2, x1 + 2, y0 - 1, o.trim[3])
  d.v(x1 + 2, y0, 31, o.trim[1])
  -- ouverture : la piece d'a cote, eclairee
  local I = o.inside
  for y = y0 + 1, 31 do
    for x = x0, x1 do
      local c = I[1]
      if y >= 31 - (o.floorRows or 7) then c = I[2] end
      if y >= 31 - (o.floorRows or 7) and ((x + y) % 7 == 0) then c = I[4] or I[2] end
      d.p(x, y, c)
      R.door[y * R.W + x] = true
    end
  end
  -- lueur qui deborde du chambranle sur le seuil
  d.h(x0, x1, 31, I[3])
  -- vantail ouvert, plaque contre le mur (a gauche ou a droite)
  local L = o.leaf
  local side = o.leafSide or 1
  local lx0 = (side > 0) and (x1 - 4) or x0
  for y = y0 + 1, 30 do
    for k = 0, 4 do
      local x = lx0 + k
      local c = L[2]
      if k == 0 then c = (side > 0) and L[3] or L[1] elseif k == 4 then c = (side > 0) and L[1] or L[3] end
      if (y - y0) % 9 == 0 then c = L[1] end
      d.p(x, y, c)
    end
  end
  d.v((side > 0) and (lx0 - 1) or (lx0 + 5), y0 + 1, 30, o.line)
  if o.knob then d.p((side > 0) and (lx0 + 1) or (lx0 + 3), y0 + 15, o.knob) end
  return x0, x1, y0
end

--- Escalier qui monte, dans le mur du haut (case tx) : marches de bois de
--- plus en plus petites et sombres vers le haut, rampe, lumiere en haut.
--- o.steps = {sombre, marche, nez, nez clair}, o.wall, o.rail, o.glow.
function M.stairsUp(R, tx, o)
  local d = M.pen(R)
  local X0 = tx * R.T
  local x0, x1 = X0 + (o.inset or 3), X0 + R.T - 1 - (o.inset or 3)
  local S = o.steps
  d.r(x0 - 2, 1, x1 + 2, 31, o.line)
  for y = 2, 31 do
    local k = (31 - y) // 5
    local r = (31 - y) % 5
    for x = x0, x1 do
      local c
      if r == 4 then c = S[4] elseif r == 3 then c = S[3] else c = S[2] end
      if k >= 3 then c = (r >= 3) and S[3] or S[1] end
      if k >= 5 then c = o.glow end
      d.p(x, y, c)
      R.door[y * R.W + x] = true
    end
  end
  -- palier eclaire en haut, mur de la cage a gauche
  d.r(x0, 2, x1, 4, o.glow2 or o.glow)
  for y = 2, 31 do d.p(x0, y, o.wall[1]); d.p(x0 + 1, y, o.wall[2]) end
  -- rampe fine (main courante + barreaux) sur la droite, qui monte
  for y = 4, 31 do
    local hx = x1 - 1 - (31 - y) // 8
    d.p(hx, y - 4, o.rail[1])
  end
  for _, by in ipairs({ 8, 16, 24 }) do
    local hx = x1 - 1 - (31 - by) // 8
    d.v(hx, by - 4, by + 2, o.rail[2])
  end
end

--- Escalier qui descend, dans le mur du bas (case tx) : tremie sombre,
--- marches qui s'enfoncent (de plus en plus sombres vers le bas de l'image),
--- rampe de bois et fer sur le cote. Marque R.door.
function M.stairsDown(R, tx, o)
  local d = M.pen(R)
  local X0 = tx * R.T
  local x0, x1 = X0 + (o.inset or 3), X0 + R.T - 1 - (o.inset or 3)
  local S = o.steps
  local Y0 = R.FY1 + 1
  d.r(x0 - 2, Y0, x1 + 2, R.H - 2, o.line)
  for y = Y0 + 1, R.H - 3 do
    local k = (y - Y0 - 1) // 6
    local r = (y - Y0 - 1) % 6
    for x = x0, x1 do
      local c = (r == 0) and S[4] or ((r == 1) and S[3] or S[2])
      if k >= 2 then c = (r == 0) and S[3] or S[1] end
      if k >= 4 then c = o.dark end
      d.p(x, y, c)
      R.door[y * R.W + x] = true
    end
  end
  -- mur de la tremie a droite (ombre), rampe a gauche
  for y = Y0 + 1, R.H - 3 do d.p(x1, y, o.wall[1]); d.p(x1 - 1, y, o.wall[2]) end
  d.v(x0 - 1, Y0, R.H - 2, o.rail[1])
  d.v(x0, Y0, R.H - 3, o.rail[2])
  for y = Y0 + 3, R.H - 4, 5 do d.p(x0 + 1, y, o.rail[1]) end
end

--- Tapis rectangulaire a plat : o.base, o.border = {sombre, clair}, o.motif(x,
--- y, u, v, w, h) -> couleur ou nil, franges o.fringe sur les petits cotes
--- (o.fringeSide = "x" ou "y").
function M.rug(R, x0, y0, x1, y1, o)
  local d = M.pen(R)
  local w, h = x1 - x0, y1 - y0
  for y = y0, y1 do
    for x = x0, x1 do
      local u, v = x - x0, y - y0
      local c = o.base
      if u == 0 or v == 0 or u == w or v == h then c = o.border[1]
      elseif u == 1 or v == 1 or u == w - 1 or v == h - 1 then c = o.border[2]
      elseif o.motif then c = o.motif(x, y, u, v, w, h) or c end
      d.p(x, y, c)
    end
  end
  if o.fringe then
    if o.fringeSide == "y" then
      for x = x0 + 1, x1 - 1, 2 do d.v(x, y0 - 2, y0 - 1, o.fringe); d.v(x, y1 + 1, y1 + 2, o.fringe) end
    else
      for y = y0 + 1, y1 - 1, 2 do d.h(x0 - 2, x0 - 1, y, o.fringe); d.h(x1 + 1, x1 + 2, y, o.fringe) end
    end
  end
end

return M
