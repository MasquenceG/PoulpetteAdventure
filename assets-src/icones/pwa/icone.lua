-- @livrable
-- Icone de l'application (PWA) : « La vague », dessinee au pixel pres.
--
-- Grille logique 64x64, agrandie d'un facteur ENTIER au plus proche voisin :
--   x3 -> icon-192.png, x8 -> icon-512.png et icon-maskable-512.png.
-- 64 est la seule grille qui divise exactement 192 et 512 (hors 32) : chaque
-- pixel logique devient un carre de 3x3 ou 8x8 pixels, jamais irregulier.
--
-- Poulpette n'est PAS redessinee : c'est la frame 1 de poulpette_idle validee
-- par l'utilisatrice (public/assets/poulpette_idle.png, source
-- assets-src/personnages/poulpette/poulpette_idle.pxs), posee pixel pour
-- pixel. Le fond reprend l'icone IA choisie (« La vague », reference/) : sable
-- en haut, mer turquoise en bas, bulles-cristaux et scintillements.
--
-- Zone sure de l'icone maskable : disque central de rayon 0,4 x 64 = 25,6
-- pixels logiques. Poulpette (48x39 utiles) y tient entiere ; bulles et
-- etincelles sont du decor, un lanceur peut les rogner.
--
-- Sorties (build\) : icone.aseprite (calques fond / decor / poulpette),
-- icone.png (64x64), icon-192.png, icon-512.png, icon-maskable-512.png.
-- Livrer : .\assets-src\icones\pwa\build.ps1 -Livrer

local px = dofile("/app/lib/pixel.lua")
local C, pc = px.hex, px.pc

px.run(function()
local N = 64
local OX, OY = 8, 11          -- coin haut-gauche de la frame 48x48 de Poulpette

-- Chemin du depot, deduit de celui du script (le disque est monte en lecture)
local here = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$")
local ROOT = here .. "/../../.."
local POULPETTE = app.params.poulpette or (ROOT .. "/public/assets/poulpette_idle.png")

-- ------------------------------------------------------------------ palette
-- Palette locale du fond (teintes relevees sur l'icone IA « La vague ») ;
-- celles de Poulpette viennent telles quelles de son PNG (assets-src/palette.pxs).
local P = {
  sand = C("e6d3a7"), sandLt = C("eadab0"), sandLt2 = C("eee0b9"), sandWet = C("d9c393"), grain = C("d3bb88"),
  foam = C("f4fbf6"), mint = C("a3dcc6"),
  cyan = C("22bdd0"), cyanDk = C("22a8bd"), teal = C("4bb1aa"), tealDk = C("3c9f9e"),
  waveLt = C("8fdcd4"),
  -- bulles-cristaux
  bOut = C("2a7f8c"), bBody = C("a8e3d2"), bShade = C("7cc9bd"), bRim = C("2bbfd0"), white = C("ffffff"),
  -- etincelles
  spark = C("fbf1cf"),
}

-- ------------------------------------------------------------------ fond
local fond = px.canvas(N, N)
local function waterline(x)
  -- ligne d'eau legerement ondulee (vague), autour de la ligne 40
  return 40 + math.floor(math.sin(x * 2 * math.pi / 22 + 0.6) * 1.0 + 0.5)
end

for y = 0, N - 1 do
  for x = 0, N - 1 do
    local H = waterline(x)
    local v
    if y < H - 2 then
      -- sable, plus clair vers la lumiere (haut-gauche)
      local d = math.sqrt((x + 6) ^ 2 + (y + 8) ^ 2)
      v = (d < 24) and P.sandLt2 or (d < 38) and P.sandLt or P.sand
    elseif y < H then
      v = P.sandWet
    else
      local depth = y - H
      local j = math.floor(px.vnoise(x, depth // 5, 9, 3) * 3) - 1   -- -1..1 : bords de bandes ondules
      local dd = depth + j
      if depth == 0 then v = (px.hash(x, 7, 2) < 0.8) and P.foam or P.mint
      elseif depth == 1 then v = P.mint
      elseif dd < 6 then v = P.cyan
      elseif dd < 11 then v = P.cyanDk
      elseif dd < 17 then v = P.teal
      else v = P.tealDk end
    end
    fond:set(x, y, v)
  end
end

-- quelques grains dans le sable (clairsemes, jamais en trame)
for _, g in ipairs({ { 3, 14 }, { 27, 5 }, { 44, 3 }, { 60, 30 }, { 6, 33 }, { 58, 36 }, { 19, 2 } }) do
  fond:set(g[1], g[2], P.grain)
end

-- vaguelettes : tirets clairs (x, y, longueur, couleur)
for _, w in ipairs({
  { 1, 45, 4, P.waveLt }, { 57, 44, 5, P.waveLt },
  { 2, 51, 5, P.foam }, { 54, 50, 6, P.foam },
  { 4, 57, 3, P.waveLt }, { 22, 59, 5, P.foam }, { 40, 60, 4, P.waveLt }, { 55, 57, 4, P.foam },
}) do
  for i = 0, w[3] - 1 do fond:set(w[1] + i, w[2], w[4]) end
end

-- remous d'ecume autour de Poulpette (derriere elle : on n'en voit que les cotes)
local function ring(cx, cy, rx, ry, v, gapFn)
  for a = 0, 359, 2 do
    local t = math.rad(a)
    local x, y = math.floor(cx + math.cos(t) * rx + 0.5), math.floor(cy + math.sin(t) * ry + 0.5)
    if y >= waterline(x) + 2 and (not gapFn or gapFn(a)) then fond:set(x, y, v) end
  end
end
ring(31.5, 50, 25, 4, P.foam)

-- ------------------------------------------------------------------ decor
local decor = px.canvas(N, N)
local BMAP = { o = P.bOut, W = P.white, m = P.bBody, s = P.bShade, c = P.bRim, S = P.spark }
local BIG = {
  "...ooo...",
  ".ooWmmoo.",
  ".oWWmmmo.",
  "oWWmmmmco",
  "oWmmmmmco",
  "ommmmmmco",
  ".ommmmso.",
  ".oosssoo.",
  "...ooo...",
}
local MED = {
  ".oooo.",
  "oWWmco",
  "oWmmco",
  "ommsco",
  ".oooo.",
}
local SMALL = {
  ".oo.",
  "oWco",
  "omso",
  ".oo.",
}
local STAR = {
  "..S..",
  "..S..",
  "SSWSS",
  "..S..",
  "..S..",
}
local PLUS = {
  ".S.",
  "SWS",
  ".S.",
}
decor:stamp(9, 10, BIG, BMAP)
decor:stamp(51, 15, MED, BMAP)
decor:stamp(47, 7, SMALL, BMAP)
decor:stamp(26, 4, STAR, BMAP)
decor:stamp(40, 5, PLUS, BMAP)
decor:stamp(3, 25, PLUS, BMAP)
decor:set(57, 9, P.spark)
decor:set(15, 3, P.spark)
decor:set(61, 22, P.spark)
decor:set(12, 36, P.spark)

-- ------------------------------------------------------------------ Poulpette
local sheet = px.loadImage(POULPETTE)
if sheet.width ~= 192 or sheet.height ~= 48 then
  error("poulpette_idle.png : 192x48 attendu, trouve " .. sheet.width .. "x" .. sheet.height, 0)
end
local poul = px.canvas(N, N)
for y = 0, 47 do
  for x = 0, 47 do
    local v = sheet:getPixel(x, y)
    local a = pc.rgbaA(v)
    if a == 255 then poul:set(OX + x, OY + y, v)
    elseif a ~= 0 then error("transparence partielle dans Poulpette", 0) end
  end
end

-- ------------------------------------------------------------------ sorties
local out = app.params.out
local flat = px.save(out .. "/icone", N, N, {
  { name = "fond", img = px.toImage(fond) },
  { name = "decor", img = px.toImage(decor) },
  { name = "poulpette", img = px.toImage(poul) },
})

-- controles : opaque partout, palette fermee
local colors, n = {}, 0
for y = 0, N - 1 do
  for x = 0, N - 1 do
    local v = flat:getPixel(x, y)
    if pc.rgbaA(v) ~= 255 then error(string.format("pixel non opaque en %d,%d", x, y), 0) end
    if not colors[v] then colors[v] = true; n = n + 1 end
  end
end

local function upscale(img, k)
  local o = Image(img.width * k, img.height * k, ColorMode.RGB)
  for y = 0, img.height - 1 do
    for x = 0, img.width - 1 do
      local v = img:getPixel(x, y)
      for j = 0, k - 1 do for i = 0, k - 1 do o:drawPixel(x * k + i, y * k + j, v) end end
    end
  end
  return o
end
px.savePng(out .. "/icon-192.png", upscale(flat, 3))
local big = upscale(flat, 8)
px.savePng(out .. "/icon-512.png", big)
px.savePng(out .. "/icon-maskable-512.png", big)

print(string.format("[ok] %s\\icon-192.png, icon-512.png, icon-maskable-512.png (grille 64x64, %d couleurs)",
  app.params.host_out, n))
end)
