-- Construit un sprite Aseprite a partir d'un fichier texte .pxs.
--
--   aseprite -b --script-param src=/host/.../poulpette.pxs
--               --script-param out=/out --script-param preview=/preview
--               --script /app/build.lua
--
-- Le format .pxs est decrit dans aseprite/README.md. En bref :
--
--   size 32 32
--   palette
--   . transparent
--   K #1a1c2c
--   frame idle1 150
--   layer corps
--   <32 lignes de 32 caracteres>
--   tag idle 1 2 pingpong
--
-- Produit dans `out` : <nom>.aseprite, <nom>.png (frame unique, ou planche
-- horizontale si plusieurs frames), <nom>.gif (si animee) ; et dans `preview` :
-- <nom>_apercu.png, agrandi au plus proche voisin sur damier.

local pc = app.pixelColor

local function fail(msg)
  error(msg, 0)
end

-- --------------------------------------------------------------------------
-- Lecture du fichier
-- --------------------------------------------------------------------------

local function dirname(path)
  return path:match("^(.*)/[^/]*$") or "."
end

local function basename_noext(path)
  local base = path:match("([^/]+)$") or path
  return base:gsub("%.[^.]*$", "")
end

local function read_lines(path, into, seen)
  into = into or {}
  seen = seen or {}
  if seen[path] then fail("include en boucle : " .. path) end
  seen[path] = true
  local f = io.open(path, "r")
  if not f then fail("fichier introuvable : " .. path) end
  local n = 0
  for line in f:lines() do
    n = n + 1
    line = line:gsub("\r$", "")
    if n == 1 then line = line:gsub("^\239\187\191", "") end -- BOM UTF-8
    local inc = line:match("^%s*include%s+(.-)%s*$")
    if inc then
      if not inc:match("^/") then inc = dirname(path) .. "/" .. inc end
      read_lines(inc, into, seen)
    else
      into[#into + 1] = { text = line, where = path:match("([^/]+)$") .. ":" .. n }
    end
  end
  f:close()
  seen[path] = nil
  return into
end

local function parse_color(s, where)
  if s == "transparent" or s == "none" then return pc.rgba(0, 0, 0, 0) end
  local hex = s:match("^#(%x+)$")
  if hex and (#hex == 6 or #hex == 8) then
    local r = tonumber(hex:sub(1, 2), 16)
    local g = tonumber(hex:sub(3, 4), 16)
    local b = tonumber(hex:sub(5, 6), 16)
    local a = #hex == 8 and tonumber(hex:sub(7, 8), 16) or 255
    return pc.rgba(r, g, b, a)
  end
  fail(where .. " : couleur invalide '" .. s .. "' (attendu #rrggbb, #rrggbbaa ou transparent)")
end

local ANIDIR = {
  forward = AniDir.FORWARD,
  reverse = AniDir.REVERSE,
  pingpong = AniDir.PING_PONG,
}

local function parse(lines)
  local doc = {
    width = nil, height = nil, scale = 8, name = nil,
    palette = {}, palette_order = {},
    frames = {}, layer_order = {}, layer_seen = {},
    tags = {},
  }
  local mode = nil          -- "palette" ou nil
  local frame = nil         -- frame en cours
  local grid = nil          -- { layer=..., rows={}, where=... } en cours de lecture

  local function close_grid()
    if not grid then return end
    if #grid.rows ~= doc.height then
      fail(grid.where .. " : calque '" .. grid.layer .. "' a " .. #grid.rows
        .. " lignes, " .. doc.height .. " attendues")
    end
    frame.layers[grid.layer] = grid.rows
    grid = nil
  end

  local function open_grid(layer, where)
    if not frame then fail(where .. " : 'layer' avant tout 'frame'") end
    if not doc.width then fail(where .. " : 'size' doit preceder la premiere frame") end
    close_grid()
    if not doc.layer_seen[layer] then
      doc.layer_seen[layer] = true
      doc.layer_order[#doc.layer_order + 1] = layer
    end
    grid = { layer = layer, rows = {}, where = where }
  end

  for _, l in ipairs(lines) do
    local text, where = l.text, l.where
    local trimmed = text:match("^%s*(.-)%s*$")

    if grid and #grid.rows < doc.height then
      -- Une ligne de grille : on la prend telle quelle, '#' compris.
      if #trimmed ~= doc.width then
        fail(where .. " : ligne de " .. #trimmed .. " caracteres, "
          .. doc.width .. " attendus (calque '" .. grid.layer .. "')")
      end
      for i = 1, #trimmed do
        local c = trimmed:sub(i, i)
        if doc.palette[c] == nil then
          fail(where .. " : caractere '" .. c .. "' absent de la palette")
        end
      end
      grid.rows[#grid.rows + 1] = trimmed
      if #grid.rows == doc.height then close_grid() end

    elseif trimmed == "" or trimmed:match("^#") then
      -- ligne vide ou commentaire (d'ou l'interdiction de '#' dans la palette)

    else
      local cmd, rest = trimmed:match("^(%S+)%s*(.-)$")
      if cmd == "size" then
        local w, h = rest:match("^(%d+)%s+(%d+)$")
        if not w then fail(where .. " : 'size <largeur> <hauteur>'") end
        doc.width, doc.height = tonumber(w), tonumber(h)
        mode = nil
      elseif cmd == "name" then
        doc.name = rest
        mode = nil
      elseif cmd == "scale" then
        doc.scale = tonumber(rest) or fail(where .. " : 'scale <n>'")
        mode = nil
      elseif cmd == "palette" then
        mode = "palette"
      elseif cmd == "frame" then
        close_grid()
        mode = nil
        local fname, dur, from = rest:match("^(%S+)%s*(%d*)%s*=?%s*(%S*)$")
        if not fname then fail(where .. " : 'frame <nom> [duree_ms] [= frame_source]'") end
        frame = { name = fname, duration = tonumber(dur) or 100, layers = {}, where = where }
        if from ~= "" then
          local src
          for _, f in ipairs(doc.frames) do if f.name == from then src = f end end
          if not src then fail(where .. " : frame source '" .. from .. "' inconnue") end
          for k, v in pairs(src.layers) do frame.layers[k] = v end
        end
        doc.frames[#doc.frames + 1] = frame
      elseif cmd == "layer" then
        mode = nil
        open_grid(rest, where)
      elseif cmd == "tag" then
        mode = nil
        local tname, a, b, dir = rest:match("^(%S+)%s+(%d+)%s+(%d+)%s*(%S*)$")
        if not tname then fail(where .. " : 'tag <nom> <de> <a> [forward|reverse|pingpong]'") end
        if dir ~= "" and not ANIDIR[dir] then fail(where .. " : sens d'animation '" .. dir .. "' inconnu") end
        doc.tags[#doc.tags + 1] = { name = tname, from = tonumber(a), to = tonumber(b), dir = dir, where = where }
      elseif mode == "palette" then
        -- '<car> <couleur>', suivi eventuellement d'un commentaire '# ...'
        local ch, col, tail = trimmed:match("^(%S)%s+(%S+)%s*(.*)$")
        if not ch or (tail ~= "" and not tail:match("^#")) then fail(where .. " : entree de palette attendue : '<caractere> <#rrggbb>'") end
        if doc.palette[ch] == nil then doc.palette_order[#doc.palette_order + 1] = ch end
        doc.palette[ch] = parse_color(col, where)
      elseif frame and doc.width and #trimmed == doc.width then
        -- Grille directement sous 'frame', sans ligne 'layer' : calque par defaut.
        open_grid("main", where)
        -- on retraite cette ligne comme premiere ligne de grille
        for i = 1, #trimmed do
          if doc.palette[trimmed:sub(i, i)] == nil then
            fail(where .. " : caractere '" .. trimmed:sub(i, i) .. "' absent de la palette")
          end
        end
        grid.rows[1] = trimmed
        if doc.height == 1 then close_grid() end
      else
        fail(where .. " : ligne incomprise : " .. trimmed)
      end
    end
  end
  if grid then close_grid() end

  if not doc.width then fail("'size' manquant") end
  if #doc.frames == 0 then fail("aucune frame") end
  for _, f in ipairs(doc.frames) do
    if next(f.layers) == nil then fail(f.where .. " : frame '" .. f.name .. "' vide") end
  end
  for _, t in ipairs(doc.tags) do
    if t.from < 1 or t.to > #doc.frames or t.from > t.to then
      fail(t.where .. " : tag '" .. t.name .. "' hors des frames 1.." .. #doc.frames)
    end
  end
  return doc
end

-- --------------------------------------------------------------------------
-- Construction du sprite
-- --------------------------------------------------------------------------

local function grid_image(doc, rows)
  local img = Image(doc.width, doc.height, ColorMode.RGB)
  for y = 1, doc.height do
    local row = rows[y]
    for x = 1, doc.width do
      local v = doc.palette[row:sub(x, x)]
      if pc.rgbaA(v) > 0 then img:drawPixel(x - 1, y - 1, v) end
    end
  end
  return img
end

local function build_sprite(doc)
  local spr = Sprite(doc.width, doc.height, ColorMode.RGB)

  -- Calques, du bas vers le haut dans l'ordre d'apparition. Le sprite neuf a
  -- deja un calque : on le recycle pour le premier.
  local layers = {}
  for i, lname in ipairs(doc.layer_order) do
    local layer = (i == 1) and spr.layers[1] or spr:newLayer()
    layer.name = lname
    layers[lname] = layer
  end

  for i, f in ipairs(doc.frames) do
    if i > 1 then spr:newEmptyFrame(i) end
    spr.frames[i].duration = f.duration / 1000
    for lname, rows in pairs(f.layers) do
      spr:newCel(layers[lname], i, grid_image(doc, rows), Point(0, 0))
    end
  end

  for _, t in ipairs(doc.tags) do
    local tag = spr:newTag(t.from, t.to)
    tag.name = t.name
    if t.dir ~= "" then tag.aniDir = ANIDIR[t.dir] end
  end

  -- Palette du document = celle du .pxs : a la reouverture dans Aseprite,
  -- l'artiste retrouve exactement les couleurs utilisees.
  local pal = Palette(#doc.palette_order)
  for i, ch in ipairs(doc.palette_order) do
    local v = doc.palette[ch]
    pal:setColor(i - 1, Color { r = pc.rgbaR(v), g = pc.rgbaG(v), b = pc.rgbaB(v), a = pc.rgbaA(v) })
  end
  spr:setPalette(pal)

  return spr
end

local function save_image(img, path)
  local s = Sprite(img.width, img.height, ColorMode.RGB)
  s:newCel(s.layers[1], 1, img, Point(0, 0))
  s:saveAs(path)
  s:close()
end

local function flat_frames(spr)
  local out = {}
  for i = 1, #spr.frames do
    local img = Image(spr.width, spr.height, ColorMode.RGB)
    img:drawSprite(spr, i)
    out[i] = img
  end
  return out
end

local function sheet(frames, w, h)
  local img = Image(w * #frames, h, ColorMode.RGB)
  for i, f in ipairs(frames) do img:drawImage(f, Point((i - 1) * w, 0)) end
  return img
end

-- Apercu : chaque frame agrandie au plus proche voisin sur un damier gris
-- (la transparence), frames cote a cote separees par une bande neutre.
local function preview(frames, w, h, scale)
  local gap = scale
  local n = #frames
  local img = Image(n * w * scale + (n - 1) * gap, h * scale, ColorMode.RGB)
  local light, dark, sep = pc.rgba(204, 204, 204, 255), pc.rgba(153, 153, 153, 255), pc.rgba(60, 60, 70, 255)
  local check = math.max(1, scale // 2)
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      img:drawPixel(x, y, ((x // check + y // check) % 2 == 0) and light or dark)
    end
  end
  for i, f in ipairs(frames) do
    local ox = (i - 1) * (w * scale + gap)
    if i > 1 then
      for y = 0, img.height - 1 do
        for x = ox - gap, ox - 1 do img:drawPixel(x, y, sep) end
      end
    end
    for py = 0, h - 1 do
      for px = 0, w - 1 do
        local v = f:getPixel(px, py)
        local a = pc.rgbaA(v)
        if a > 0 then
          for dy = 0, scale - 1 do
            for dx = 0, scale - 1 do
              local X, Y = ox + px * scale + dx, py * scale + dy
              local c = v
              if a < 255 then
                local bg = img:getPixel(X, Y)
                local t = a / 255
                local function mix(s, d) return math.floor(s * t + d * (1 - t) + 0.5) end
                c = pc.rgba(mix(pc.rgbaR(v), pc.rgbaR(bg)), mix(pc.rgbaG(v), pc.rgbaG(bg)),
                            mix(pc.rgbaB(v), pc.rgbaB(bg)), 255)
              end
              img:drawPixel(X, Y, c)
            end
          end
        end
      end
    end
  end
  return img
end

-- --------------------------------------------------------------------------

-- Chemins affiches cote Windows quand ase.ps1 les fournit.
local function join(dir, file)
  return dir .. (dir:find("\\", 1, true) and "\\" or "/") .. file
end

local function main()
local src = app.params["src"] or fail("parametre 'src' manquant")
local out = app.params["out"] or dirname(src)
local prev = app.params["preview"] or out
local host = app.params["host_out"] or out
local host_prev = app.params["host_preview"] or prev

local doc = parse(read_lines(src))
local name = doc.name or basename_noext(src)

local spr = build_sprite(doc)
spr:saveAs(out .. "/" .. name .. ".aseprite")

local frames = flat_frames(spr)
local n = #frames
save_image(n == 1 and frames[1] or sheet(frames, doc.width, doc.height), out .. "/" .. name .. ".png")
if n > 1 then spr:saveCopyAs(out .. "/" .. name .. ".gif") end
save_image(preview(frames, doc.width, doc.height, doc.scale), prev .. "/" .. name .. "_apercu.png")
spr:close()

-- Couleurs effectivement utilisees : un bon garde-fou contre la derive de palette.
local used = {}
for _, f in ipairs(doc.frames) do
  for _, rows in pairs(f.layers) do
    for _, row in ipairs(rows) do
      for i = 1, #row do used[row:sub(i, i)] = true end
    end
  end
end
local nused = 0
for ch in pairs(used) do
  if pc.rgbaA(doc.palette[ch]) > 0 then nused = nused + 1 end
end

print(string.format("[ok] %s : %dx%d, %d frame(s), %d calque(s), %d couleur(s) utilisee(s)",
  name, doc.width, doc.height, n, #doc.layer_order, nused))
print("  sprite   : " .. join(host, name .. ".png") .. (n > 1 and ("  (planche " .. n .. " x " .. doc.width .. "px)") or ""))
if n > 1 then print("  gif      : " .. join(host, name .. ".gif")) end
print("  aseprite : " .. join(host, name .. ".aseprite"))
print("  apercu   : " .. join(host_prev, name .. "_apercu.png"))
end

-- Aseprite en mode batch avale certaines erreurs Lua sans rien afficher (code
-- 255 muet) : on les attrape nous-memes pour toujours dire ce qui cloche.
local ok, err = pcall(main)
if not ok then
  print("[erreur] " .. tostring(err))
  error("", 0) -- os.exit est desactive : seule une erreur rend un code non nul
end
