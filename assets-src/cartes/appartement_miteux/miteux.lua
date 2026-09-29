-- miteux.lua : ce qui est commun aux deux pieces de l'Appartement miteux
-- (Luxembourg-Ville) : entree/cuisine (appartement_miteux.lua) et chambre
-- (../appartement_miteux_chambre/appartement_miteux_chambre.lua).
--
-- Pas de marqueur @livrable : charge par les deux scripts de carte.
--
--   local K = dofile(DIR .. "/../appartement_miteux/miteux.lua").new(px, R)
--
-- "Blanc avec parquet" (demande de l'utilisateur), mais en contrepoint du
-- Premier appartement de Normandie (blanc propre, chene clair a batons
-- rompus) : platre blanc jauni et grise, plinthes ternes, parquet a
-- l'anglaise plus sombre et use sur les passages, taches d'humidite,
-- peinture qui s'ecaille, fissures. Triste sans etre sinistre.

local M = {}

function M.new(px, R)
  local C, hash, vnoise = px.hex, px.hash, px.vnoise
  local W, T = R.W, R.T
  local K = {}
  K.OUT = C("3a332c")      -- contour de la piece
  K.LINE = C("2e2722")     -- contour des meubles
  local P = {
    -- platre blanc jauni
    cap = C("8c8476"), capLt = C("9f978a"), capDk = C("766e61"), miter = C("7f776a"),
    wDeep = C("b8b09e"), wDk = C("c8c1ae"), wBase = C("d6cfbd"), wLt = C("e2dccc"),
    lBase = C("c4bdab"), lDk = C("b3ab98"), lLt = C("cfc8b6"),
    rBase = C("d2cbb9"), rDk = C("c1b9a6"), rLt = C("ddd7c6"),
    plinthe = C("cbc3b0"), plintheDk = C("a69d89"), plintheLt = C("ddd6c5"),
    bBase = C("cbc4b2"), bSeam = C("aea694"), bLt = C("d8d2c1"),
    -- humidite, ecaillures, fissures
    damp = C("c4b996"), dampDk = C("ad9f7a"), plaster = C("aea797"), flake = C("ebe6d8"), crack = C("958c7a"),
    -- parquet a l'anglaise, chene fonce et terne
    fSeam = C("6f573b"), fDk = C("88704f"), fA = C("a38762"), fB = C("9b7f5a"), fC = C("a98e69"), fLt = C("b39873"),
    fWorn = C("a9926f"), fWornLt = C("b09a78"),
  }
  K.P = P

  --- Murs : platre jauni, dessus gris, plinthes ternes.
  function K.paintWalls()
    R:paintWalls(function(g, x, y, d)
      if g == "top" then
        if y == 1 then return P.capLt elseif y == 2 then return P.cap end
        if y == 3 then return P.wDeep end
        if y == 4 then return P.wDk end
        if y == 28 then return P.wDk end
        if y >= 29 then return (y == 29) and P.plintheLt or ((y == 31) and P.plintheDk or P.plinthe) end
        return P.wBase
      elseif g == "bottom" then
        if d == 31 then return P.bLt elseif d == 30 then return P.wLt elseif d == 29 then return P.bSeam end
        return ((x % 64) == 0) and P.bSeam or P.bBase
      else
        local left = (g == "left")
        if d <= 2 then return left and P.cap or P.capLt end
        if d == 3 then return P.miter end
        if d == T - 1 then return left and P.lDk or P.rDk end
        if d == T - 2 then return left and P.lBase or P.plinthe end
        if (y % 64) == 20 then return left and P.lDk or P.rDk end
        if (y % 64) == 21 then return left and P.lLt or P.rLt end
        return left and P.lBase or P.rBase
      end
    end, K.OUT, P.miter)
  end

  --- Parquet a l'anglaise : lames horizontales de 8, longueurs et teintes
  --- tirees, veinage clairseme ; worn(x, y) -> true sur les passages uses.
  function K.paintFloor(seed, worn)
    local PL = 8
    R:paintFloor(function(x, y)
      local p = (y - R.FY0) // PL
      local r = (y - R.FY0) % PL
      local off = math.floor(hash(p, 1, seed) * 90)
      local xx = x - R.FX0 + off
      local seg, start = 0, 0
      while true do
        local len = 44 + math.floor(hash(p, seg, seed + 1) * 60)
        if xx < start + len then break end
        start = start + len; seg = seg + 1
      end
      local u = xx - start
      local tone = hash(p, seg, seed + 2)
      local col = (tone < 0.34) and P.fA or ((tone < 0.67) and P.fB or P.fC)
      -- usure jugee au centre de la lame : ses bords suivent les joints
      local len = 44 + math.floor(hash(p, seg, seed + 1) * 60)
      if worn and worn(R.FX0 - off + start + len / 2, R.FY0 + p * PL + PL / 2) then col = (tone < 0.5) and P.fWorn or P.fWornLt end
      local stained = tone > 0.95
      if stained then col = P.fDk end
      if r == PL - 1 or u == 0 then return P.fSeam end
      if r == 0 then return stained and P.fB or P.fLt end
      if r >= 2 and r <= PL - 3 and hash((x + p * 29) // 9, y, seed + 3) < 0.04 then return stained and P.fSeam or P.fDk end
      return col
    end)
  end

  --- Tache d'humidite sur le platre (mur du fond ou de cote) : bord
  --- organique (bruit lent), aureole plus sombre. Ne touche que le platre.
  local PLASTER = {}
  for _, c in ipairs({ P.wBase, P.wLt, P.wDk, P.rBase, P.rLt, P.lBase, P.lLt }) do PLASTER[c] = true end
  function K.damp(cx, cy, rx, ry, seed)
    for y = math.floor(cy - ry - 3), math.ceil(cy + ry + 3) do
      for x = math.floor(cx - rx - 3), math.ceil(cx + rx + 3) do
        local c = R.sol[y * W + x]
        if c and PLASTER[c] then
          local dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
          local d = math.sqrt(dx * dx + dy * dy) + (vnoise(x, y, 5, seed) - 0.5) * 0.55
          if d < 0.78 then R:S(x, y, P.damp)
          elseif d < 1 then R:S(x, y, P.dampDk) end
        end
      end
    end
  end

  --- Plaque de peinture ecaillee : platre gris, levre claire en haut.
  function K.flake(x0, y0, rows)
    for j, row in ipairs(rows) do
      for i = 1, #row do
        local ch = row:sub(i, i)
        local x, y = x0 + i - 1, y0 + j - 1
        if ch == "p" then R:S(x, y, P.plaster) elseif ch == "f" then R:S(x, y, P.flake) elseif ch == "c" then R:S(x, y, P.crack) end
      end
    end
  end

  --- Fissure : ligne brisee de 1 px, pts = { {x, y}, ... }.
  function K.crack(pts)
    for k = 1, #pts - 1 do
      local x0, y0, x1, y1 = pts[k][1], pts[k][2], pts[k + 1][1], pts[k + 1][2]
      local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0))
      for s = 0, n do
        local t = (n == 0) and 0 or s / n
        R:S(math.floor(x0 + (x1 - x0) * t + 0.5), math.floor(y0 + (y1 - y0) * t + 0.5), P.crack)
      end
    end
  end

  --- Fenetre crasseuse du mur du fond, store venitien casse (lamelles
  --- tordues, une qui pend), tache de soleil terne sur le parquet.
  function K.window(cx, sunRows)
    local LINE = K.LINE
    local SKY = { C("8ea2ad"), C("a6b7bf"), C("c3cfd3"), C("e1e8e8") }
    local FRAME = { C("aba392"), C("cdc6b4"), C("e3ddcd") }
    local SLAT = { C("b3ab96"), C("d5cebb"), C("e6e0cf") }
    local GRIME = C("9d9c8c")
    local x0, x1, y0, y1 = cx - 15, cx + 14, 6, 25
    R.cur = "wall_decor"
    R:drect(x0 - 1, y0 - 1, x1 + 1, y1 + 2, LINE)
    R:drect(x0, y0, x1, y1, FRAME[3])
    R:drect(x1, y0 + 1, x1, y1, FRAME[1]); R:drect(x0 + 1, y1, x1, y1, FRAME[1])
    for _, pane in ipairs({ { x0 + 2, cx - 2 }, { cx + 1, x1 - 2 } }) do
      for y = y0 + 2, y1 - 2 do
        for x = pane[1], pane[2] do
          local c = (y < y0 + 8) and SKY[2] or SKY[1]
          local dgl = (x - pane[1]) + (y - y0)
          if dgl == 8 or dgl == 9 then c = SKY[3] end
          -- crasse dans les coins bas des vitres
          if (y >= y1 - 4 and hash(x, y, 1301) < 0.5) or hash(x, y, 1302) < 0.05 then c = GRIME end
          R:dput(x, y, c)
        end
      end
    end
    R:drect(cx - 1, y0 + 1, cx, y1 - 1, FRAME[2])
    R:drect(x0 + 2, (y0 + y1) // 2, x1 - 2, (y0 + y1) // 2, FRAME[2])
    -- store venitien : lamelles sur le haut, la moitie droite descend plus
    -- bas, une lamelle pend de travers
    R:drect(x0 - 2, y0 - 2, x1 + 2, y0, SLAT[1]); R:drect(x0 - 2, y0 - 2, x1 + 2, y0 - 2, SLAT[3])
    for k = 0, 3 do
      local yy = y0 + 2 + k * 2
      R:drect(x0 + 1, yy, x1 - 1, yy, SLAT[2])
    end
    for k = 4, 6 do
      local yy = y0 + 2 + k * 2
      R:drect(cx + 1, yy, x1 - 1, yy, SLAT[2])
    end
    for s = 0, 9 do R:dput(x0 + 3 + s, y0 + 11 + s // 3, SLAT[1]) end
    R:dput(x1 - 3, y0 + 16, SLAT[1]); R:drect(x1 - 3, y0 + 15, x1 - 3, y0 + 15, SLAT[1])   -- cordon
    R:drect(x0 - 3, y1 + 2, x1 + 3, y1 + 3, LINE)           -- appui
    R:drect(x0 - 2, y1 + 2, x1 + 2, y1 + 2, FRAME[2])
    R:shade(R.wallShadow, x1 + 2, y0 + 1, x1 + 3, y1 + 3)
    -- tache de soleil terne, coupee par le montant, le store et la traverse
    for y = R.FY0 + 2, R.FY0 + (sunRows or 34) do
      local s = (y - R.FY0) * 0.45
      local mid = math.floor(cx + s)
      for x = math.floor(x0 + 2 + s), math.floor(x1 - 2 + s) do
        local stripe = ((y - R.FY0) % 4 == 0) and x < mid
        if math.abs(x - mid) > 1 and math.abs(y - (R.FY0 + 18)) > 0 and not stripe then R.sun[y * W + x] = true end
      end
    end
  end

  --- Prise electrique jaunie (mur du fond), coin haut gauche (x0, y0).
  function K.socket(x0, y0)
    R:drect(x0, y0, x0 + 7, y0 + 6, K.LINE); R:drect(x0 + 1, y0 + 1, x0 + 6, y0 + 5, C("e6dfc9")); R:drect(x0 + 6, y0 + 2, x0 + 6, y0 + 5, C("c4bca4"))
    R:dput(x0 + 2, y0 + 3, C("5d554b")); R:dput(x0 + 4, y0 + 3, C("5d554b"))
  end

  --- Moutons de poussiere (a plat).
  function K.dust(list)
    for _, p in ipairs(list) do
      R:stamp(p[1], p[2], { ".oo.", "oOOo", ".oo." }, { o = C("968b78"), O = C("b3aa98") })
    end
  end

  return K
end

return M
