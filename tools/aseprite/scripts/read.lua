-- Convertit une image (PNG, GIF, .aseprite...) en fichier texte .pxs, pour
-- retoucher a la main un sprite existant — par exemple un sprite genere par
-- l'IA — puis le reconstruire avec build.lua.
--
--   aseprite -b --script-param src=/host/.../sprite.png
--               [--script-param out=/out/sprite.pxs] [--script-param frame_w=32]
--               --script /app/read.lua
--
-- Chaque couleur distincte recoit un caractere ; la transparence totale
-- devient '.'. Une image .aseprite animee donne une frame par frame (aplatie) ;
-- une planche PNG horizontale est decoupee si frame_w est fourni.

local pc = app.pixelColor
local CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789@$%&*+=-~^:;!?<>/|(){}[]"

local function main()

local src = app.params["src"] or error("parametre 'src' manquant", 0)
local out = app.params["out"]
local spr = app.open(src) or error("impossible d'ouvrir " .. src, 0)

-- Toujours travailler en RGB : une image indexee rendrait des indices.
if spr.colorMode ~= ColorMode.RGB then app.command.ChangePixelFormat { format = "rgb" } end

local images, durations = {}, {}
for i = 1, #spr.frames do
  local img = Image(spr.width, spr.height, ColorMode.RGB)
  img:drawSprite(spr, i)
  images[#images + 1] = img
  durations[#durations + 1] = math.floor(spr.frames[i].duration * 1000 + 0.5)
end
local fw, fh = spr.width, spr.height

local frame_w = tonumber(app.params["frame_w"] or "")
if frame_w and #images == 1 and frame_w < fw and fw % frame_w == 0 then
  local sheet = images[1]
  images, durations = {}, {}
  for k = 0, fw // frame_w - 1 do
    local img = Image(frame_w, fh, ColorMode.RGB)
    img:drawImage(sheet, Point(-k * frame_w, 0))
    images[#images + 1] = img
    durations[#durations + 1] = 100
  end
  fw = frame_w
end

-- Couleurs par ordre de frequence : les plus courantes recoivent A, B, C...
local count, order = {}, {}
for _, img in ipairs(images) do
  for it in img:pixels() do
    local v = it()
    if pc.rgbaA(v) > 0 then
      if not count[v] then count[v] = 0; order[#order + 1] = v end
      count[v] = count[v] + 1
    end
  end
end
table.sort(order, function(a, b) return count[a] > count[b] end)
if #order > #CHARS then
  error(#order .. " couleurs distinctes : trop pour un fichier .pxs (max " .. #CHARS
    .. "). Reduire d'abord le nombre de couleurs de l'image.", 0)
end
local char_of = {}
for i, v in ipairs(order) do char_of[v] = CHARS:sub(i, i) end

local lines = {}
local function w(s) lines[#lines + 1] = s end
local base = src:match("([^/]+)$"):gsub("%.[^.]*$", "")
w("# genere par read.lua depuis " .. src:match("([^/]+)$"))
w("size " .. fw .. " " .. fh)
w("")
w("palette")
w(". transparent")
for _, v in ipairs(order) do
  local a = pc.rgbaA(v)
  local hex = string.format("#%02x%02x%02x", pc.rgbaR(v), pc.rgbaG(v), pc.rgbaB(v))
  if a < 255 then hex = hex .. string.format("%02x", a) end
  w(char_of[v] .. " " .. hex .. "    # " .. count[v] .. " px")
end
for i, img in ipairs(images) do
  w("")
  w("frame " .. base .. (#images > 1 and ("_" .. i) or "") .. " " .. durations[i])
  w("layer main")
  for y = 0, fh - 1 do
    local row = {}
    for x = 0, fw - 1 do
      local v = img:getPixel(x, y)
      row[#row + 1] = pc.rgbaA(v) > 0 and char_of[v] or "."
    end
    w(table.concat(row))
  end
end
spr:close()

local text = table.concat(lines, "\n") .. "\n"
if out then
  local f = io.open(out, "w") or error("impossible d'ecrire " .. out, 0)
  f:write(text)
  f:close()
  print("[ok] " .. #images .. " frame(s), " .. #order .. " couleur(s) -> " .. (app.params["host_out"] or out))
else
  io.write(text)
end
end

-- Meme garde-fou que build.lua : Aseprite batch peut taire une erreur Lua.
local ok, err = pcall(main)
if not ok then
  print("[erreur] " .. tostring(err))
  error("", 0) -- os.exit est desactive : seule une erreur rend un code non nul
end
