-- Avant-plan 2.5D d'une carte peinte : les parties HAUTES des objets (cime des
-- arbres, toits, cheminees, haut des facades) decoupees du fond et rangees
-- dans un atlas, que le moteur redessine PAR-DESSUS les entites. Poulpette
-- passe ainsi derriere un arbre ou une maison quand elle est au nord de sa
-- base.
--
--   local AV = dofile(DIR .. "/../avant.lua").new(px, decorCv)
--   ...
--   AV.obj("arbre3", yb, function() dessin de l'arbre end)   -- autour de chaque objet haut
--   ...
--   AV.exclude("porte dernier", x0, y0, x1, y1)              -- zones jamais couvertes
--   AV.export(out, "map_audun_avant", { map = "audun", fond = out .. "/map_audun.png" })
--
-- Principe (regle de frontiere, METIER.md section 3) :
--   - le crochet remplace decorCv:set (dput, px.blobs, cv:rect... y passent
--     tous) et retient, pour chaque pixel du calque decor, l'objet qui l'a
--     peint EN DERNIER (ordre du peintre : c'est lui qu'on voit) ;
--   - yb = bas de l'emprise de l'objet sur la grille (unites monde) ; une
--     piece ne garde que les pixels de son objet au-dessus de Ycut = yb - 32.
--     Pied du tronc, rangee de contact, porte : dans le fond seul ;
--   - le fond reste peint en entier et inchange : la piece en est une copie
--     exacte (controle au pixel apres relecture des deux PNG sur le disque).
--
-- Contrat avec le moteur :
--   <nom>.png  atlas, transparence binaire, pieces en etageres, gouttiere 2 px
--   <nom>.json {"map":..,"width":..,"height":..,"pieces":[[sx,sy,w,h,dx,dy,yb],...]}
--              (sx,sy,w,h) dans l'atlas, (dx,dy) dans le monde, triees par yb.
--
-- Controles qui font echouer le build : piece differente du fond, pixel sous
-- Ycut, demi-transparence, zone exclue couverte (portes, case du bus), trou
-- (un pixel d'avant-plan repeint ensuite par un objet place devant mais sous
-- sa propre Ycut, ou par un decor sans objet : le moteur y montrerait une
-- entite qui devrait etre cachee), atlas >= 2 Mio, teinte interdite.

local M = {}

function M.new(px, cv)
  local AV = {}
  local W, H = cv.w, cv.h
  local owner = {}      -- y*W + x -> objet qui a peint le pixel en dernier
  local objs = {}
  local cur = nil
  local excl = {}
  local holes = {}
  local nholes = 0

  -- crochet : toute ecriture du calque decor passe ici
  cv.set = function(self, x, y, v)
    x, y = math.floor(x), math.floor(y)
    if x < 0 or y < 0 or x >= W or y >= H then return end
    local i = y * W + x
    local old = owner[i]
    local new = (v ~= nil) and cur or nil
    -- un pixel efface (v == nil) redevient du sol : jamais un trou
    if v ~= nil and old and old ~= new and y < old.ycut and not (new and y < new.ycut) then
      nholes = nholes + 1
      local k = old.id .. " <- " .. (new and new.id or "decor sans objet")
      if not holes[k] then holes[k] = { n = 0, x = x, y = y } end
      holes[k].n = holes[k].n + 1
    end
    owner[i] = new
    self.p[i] = v
  end

  --- Peint un objet haut : fn() dessine dans le calque decor ; yb = bas de
  --- son emprise sur la grille. Renvoie ce que renvoie fn.
  function AV.obj(id, yb, fn)
    local o = { id = id, yb = yb, ycut = yb - 32 }
    objs[#objs + 1] = o
    local prev = cur
    cur = o
    local r = table.pack(fn())
    cur = prev
    return table.unpack(r, 1, r.n)
  end

  --- Zone (bornes incluses) qu'aucune piece ne doit couvrir : porte, case
  --- d'un prop pose par le moteur. Ses pixels restent dans le fond seul.
  function AV.exclude(name, x0, y0, x1, y1)
    excl[#excl + 1] = { name = name, x0 = x0, y0 = y0, x1 = x1, y1 = y1, n = 0 }
  end

  local function excluded(x, y)
    for _, e in ipairs(excl) do
      if x >= e.x0 and x <= e.x1 and y >= e.y0 and y <= e.y1 then return e end
    end
  end

  --- Decoupe, range, ecrit et controle. o.map (nom de la carte), o.fond
  --- (chemin du PNG du fond deja ecrit), o.forbid (teinte -> libelle,
  --- facultatif), o.atlasWidth (defaut 1024), o.maxBytes (defaut 2 Mio).
  function AV.export(out, name, o)
    local G = 2
    local errs = {}
    if nholes > 0 then
      for k, h in pairs(holes) do errs[#errs + 1] = string.format("trou %s : %d px (ex. %d,%d)", k, h.n, h.x, h.y) end
    end
    -- 1. pixels de chaque piece
    local px_of = {}
    for _, ob in ipairs(objs) do px_of[ob] = {} end
    for i, ob in pairs(owner) do
      local x, y = i % W, i // W
      if y < ob.ycut then
        local e = excluded(x, y)
        if e then e.n = e.n + 1
        else local l = px_of[ob]; l[#l + 1] = i end
      end
    end
    local pieces = {}
    for _, ob in ipairs(objs) do
      local l = px_of[ob]
      if #l > 0 then
        local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
        for _, i in ipairs(l) do
          local x, y = i % W, i // W
          if x < x0 then x0 = x end; if x > x1 then x1 = x end
          if y < y0 then y0 = y end; if y > y1 then y1 = y end
        end
        pieces[#pieces + 1] = { ob = ob, list = l, dx = x0, dy = y0, w = x1 - x0 + 1, h = y1 - y0 + 1 }
      end
    end
    -- 2. etageres (les plus hautes d'abord), gouttiere G
    local AW = o.atlasWidth or 1024
    for _, p in ipairs(pieces) do if p.w > AW then AW = p.w end end
    local order = {}
    for k, p in ipairs(pieces) do order[k] = p end
    table.sort(order, function(a, b) if a.h ~= b.h then return a.h > b.h end return a.w > b.w end)
    local x, y, shelf = 0, 0, 0
    for _, p in ipairs(order) do
      if x > 0 and x + p.w > AW then y = y + shelf + G; x = 0; shelf = 0 end
      p.sx, p.sy = x, y
      x = x + p.w + G
      if p.h > shelf then shelf = p.h end
    end
    local AH = y + shelf
    local atlas = Image(AW, AH, ColorMode.RGB)
    atlas:clear(0)
    local opaque = 0
    for _, p in ipairs(pieces) do
      for _, i in ipairs(p.list) do
        local wx, wy = i % W, i // W
        atlas:drawPixel(p.sx + wx - p.dx, p.sy + wy - p.dy, cv.p[i])
        opaque = opaque + 1
      end
    end
    -- 3. ecriture : atlas puis json, pieces triees par yb
    table.sort(pieces, function(a, b)
      if a.ob.yb ~= b.ob.yb then return a.ob.yb < b.ob.yb end
      if a.dy ~= b.dy then return a.dy < b.dy end
      return a.dx < b.dx
    end)
    local pngPath = out .. "/" .. name .. ".png"
    px.savePng(pngPath, atlas)
    local rows = {}
    for _, p in ipairs(pieces) do
      rows[#rows + 1] = string.format("[%d,%d,%d,%d,%d,%d,%d]", p.sx, p.sy, p.w, p.h, p.dx, p.dy, p.ob.yb)
    end
    local f = io.open(out .. "/" .. name .. ".json", "w") or error("impossible d'ecrire " .. name .. ".json", 0)
    f:write(string.format('{"map":"%s","width":%d,"height":%d,"pieces":[\n%s\n]}\n', o.map, W, H, table.concat(rows, ",\n")))
    f:close()

    -- 4. controles, sur les fichiers relus du disque
    local A = px.loadImage(pngPath)
    local F = px.loadImage(o.fond)
    if F.width ~= W or F.height ~= H then errs[#errs + 1] = string.format("fond %dx%d au lieu de %dx%d", F.width, F.height, W, H) end
    if A.width ~= AW or A.height ~= AH then errs[#errs + 1] = "atlas relu a une autre taille" end
    local pc = px.pc
    local nA, bad = 0, 0
    for yy = 0, AH - 1 do for xx = 0, AW - 1 do
      local a = pc.rgbaA(A:getPixel(xx, yy))
      if a == 255 then nA = nA + 1 elseif a ~= 0 then bad = bad + 1 end
    end end
    if bad > 0 then errs[#errs + 1] = bad .. " px demi-transparents dans l'atlas" end
    if nA ~= opaque then errs[#errs + 1] = string.format("atlas : %d px opaques au lieu de %d", nA, opaque) end
    local diff, under, inEx, forb = 0, 0, 0, 0
    for _, p in ipairs(pieces) do
      local ycut = p.ob.ycut
      for v = 0, p.h - 1 do for u = 0, p.w - 1 do
        local c = A:getPixel(p.sx + u, p.sy + v)
        if pc.rgbaA(c) == 255 then
          local wx, wy = p.dx + u, p.dy + v
          if c ~= F:getPixel(wx, wy) then diff = diff + 1 end
          if wy >= ycut then under = under + 1 end
          if excluded(wx, wy) then inEx = inEx + 1 end
          if o.forbid and o.forbid[c] then forb = forb + 1 end
        end
      end end
      if p.dy + p.h > ycut then errs[#errs + 1] = p.ob.id .. " : piece sous Ycut" end
    end
    if diff > 0 then errs[#errs + 1] = diff .. " px de l'avant-plan differents du fond" end
    if under > 0 then errs[#errs + 1] = under .. " px sous Ycut (rangee de contact)" end
    if inEx > 0 then errs[#errs + 1] = inEx .. " px dans une zone exclue (porte, bus)" end
    if forb > 0 then errs[#errs + 1] = forb .. " px d'une teinte interdite" end
    local fh = io.open(pngPath, "rb")
    local bytes = fh:seek("end"); fh:close()
    if bytes >= (o.maxBytes or 2 * 1024 * 1024) then errs[#errs + 1] = "atlas trop lourd : " .. bytes .. " octets" end
    if #errs > 0 then error("avant-plan non conforme : " .. table.concat(errs, " ; "), 0) end

    for _, e in ipairs(excl) do
      print(string.format("[ok] zone exclue %s : %d px laisses au fond", e.name, e.n))
    end
    print(string.format("[ok] %s : %d pieces, atlas %dx%d, %d px opaques, %d octets ; identique au fond, rien sous Ycut, binaire, zones exclues libres, aucun trou",
      name, #pieces, AW, AH, opaque, bytes))
    return { pieces = pieces, atlas = atlas, width = AW, height = AH, bytes = bytes }
  end

  return AV
end

return M
