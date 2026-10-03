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
}
local SOLID = {
  [8] = true, [23] = true, [24] = true, [25] = true, [26] = true, [27] = true, [28] = true,
  [30] = true, [31] = true, [32] = true, [33] = true, [35] = true, [36] = true,
  [42] = true, [43] = true, [44] = true, [45] = true, [47] = true, [48] = true,
  [52] = true, [57] = true, [58] = true, [59] = true, [60] = true, [61] = true, [63] = true, [64] = true,
  [70] = true, [71] = true, [72] = true, [73] = true, [82] = true,
  [9] = true, [20] = true, [80] = true, [81] = true,
}
M.SOLID = SOLID
-- tuiles de mur (bordure de la piece) ; les boites aux lettres et la porte
-- d'ascenseur sont posees SUR la bordure (cases de mur tapables) : meme
-- controle qu'un mur (aucun pixel de plancher), leur decor est un decor mural
-- (de meme les portes decoratives fermees du hall de l'Hotel, Tile.DoorClosed)
local WALLS = { [8] = true, [23] = true, [30] = true, [52] = true, [63] = true, [70] = true, [82] = true, [20] = true }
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
  function R:dput(x, y, col)
    x, y = math.floor(x), math.floor(y)
    if x < 0 or y < 0 or x >= W or y >= H then return end
    decor.p[y * W + x] = col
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

return M
