-- Bebe-Poulpette : PNJ de la chambre 44 de l'Hotel 5 etoiles (Port de
-- Soller), la petite soeur de Poulpette (GAME_DESIGN.md, section 2 : « une
-- petite poulpette orange », tres enjouee, « bloup ! »).
--
--   .\ase.ps1 lua assets-src\personnages\bebe_poulpette\bebe_poulpette.lua --out assets-src\personnages\bebe_poulpette
--   (ECRASE npc_bebe_poulpette.pxs : ne plus le relancer apres retouche manuelle)
--
-- Meme famille que Poulpette, donc memes briques et meme grain : elle est
-- construite comme Poulpette (assets-src/personnages/poulpette/poulpette.lua :
-- px.sphere pour le dome, px.tube pour les tentacules qui s'enroulent, dessous
-- mauve dans les boucles, yeux noirs a deux reflets, sourire fin), a 1 pixel
-- par unite monde comme elle, puis chaque pixel est pose en bloc de 3x3 dans
-- le cadre natif 192x192 (agrandissement ENTIER, aucun reechantillonnage) :
-- a cote de sa grande soeur, les pixels ont exactement la meme taille.
--
-- Ce qui en fait un bebe : plus petite (dome de 21 unites de large contre 27),
-- tete plus grosse par rapport aux tentacules (courts et dodus, spirales
-- serrees), yeux aussi grands que ceux de Poulpette donc enormes sur sa
-- petite tete, joues roses, et un petit noeud turquoise sur le dome. Orange
-- (#f08a3c, la teinte du placeholder : smoke_audun_soller.mjs la compte a
-- l'ecran) ou Poulpette est creme.
--
-- 4 frames d'attente (Npc.draw : PNJ immobile, frameAt(t, 4, 4), jamais de
-- miroir) : repos, ecrasee, petit bond yeux plisses de joie, ecrasee.
--
-- Cadre NATIF 192x192, affiche 64x64 unites (Sprites.ts :
-- S("npc_bebe_poulpette.png", 4, 192, 192, 64, 64)). Cercle de collision Npc
-- (rayon 12) centre sur le cadre (32, 32) : bas des tentacules ligne 44.

local px = dofile("/app/lib/pixel.lua")

px.run(function()

local W, H, K = 64, 64, 3
local LIGHT = px.light(-0.45, -0.7, 0.9)

local PALETTE = table.concat({
  "include ../../palette.pxs",
  "palette",
  "# Bebe-Poulpette : palette locale (redefinit des lettres pour CE fichier seulement)",
  "S #b4501e    # orange : ombre profonde",
  "s #d66c2c    # orange : ombre",
  "C #f08a3c    # orange : base (couleur du placeholder)",
  "L #ffb36e    # orange : lumiere",
  "D #8a4650    # dessous des tentacules : fonce (mauve, comme Poulpette)",
  "d #c47a78    # dessous : base",
  "1 #ff8f9a    # joues",
  "t #3fb3c4    # noeud turquoise",
  "T #23808f    # noeud : ombre",
  "u #9be3ea    # noeud : lumiere",
  "",
}, "\n")

local RAMP = { "S", "s", "C", "L" }
local DARKER = { L = "C", C = "s", s = "s", S = "S", d = "d", D = "D", O = "O" }

local function tentacle(p)
  return px.tube(W, H, p, { ramp = RAMP, light = LIGHT, under = { "D", "d" }, darker = p.dark and DARKER or nil, sep = "D" })
end

-- Tentacules cote gauche, relatifs au centre de la tete ; le droit n'est pas
-- un pur miroir (RIGHT_JITTER), comme pour Poulpette
local LEFT = {
  { name = "haut",  dx = -9.0, dy = 5.6, angle = 200, len = 3.2, w0 = 5.2, w1 = 2.2, bend = -10, curl = 330, R0 = 3.4, R1 = 1.5, layer = "fond" },
  { name = "cote",  dx = -6.2, dy = 7.4, angle = 152, len = 3.0, w0 = 5.2, w1 = 2.2, bend = -4,  curl = 340, R0 = 3.3, R1 = 1.5, layer = "fond" },
  { name = "avant", dx = -3.4, dy = 8.6, angle = 116, len = 3.0, w0 = 5.4, w1 = 2.2, bend = 16,  curl = -340, R0 = 3.4, R1 = 1.5, layer = "avant" },
}
local RIGHT_JITTER = { haut = { dlen = 0.6, dangle = -4 }, cote = { dlen = -0.4, dangle = 3 }, avant = { dlen = 0.5, dangle = -3 } }

local EYE = { "..EEE..", ".WWEEE.", "WWWEEEE", "WWEEEEE", "EEWEEEE", ".EEEEE.", "..EEE.." }
local EYE_JOY = { ".......", ".......", "..EEE..", ".E...E.", "E.....E", ".......", "......." }

local function render(fp)
  local L = { fond = px.canvas(W, H), avant = px.canvas(W, H), tete = px.canvas(W, H), deco = px.canvas(W, H), visage = px.canvas(W, H) }
  local sx, sy = fp.sx or 1, fp.sy or 1
  local hx, hy = 32, 25 + (fp.hy or 0)
  local hd = { cx = hx, cy = hy, rx = 10.5 * sx, ryTop = 10.6 * sy, ryBot = 8.6 * sy }

  local tents = {}
  for _, t in ipairs(LEFT) do
    for side = -1, 1, 2 do
      local c = {}
      for k, v in pairs(t) do c[k] = v end
      c.angle = c.angle + (fp.spread or 0)
      c.curl = c.curl + (fp.curl or 0)
      c.x = hx + c.dx
      c.y = 25 + c.dy + (fp.ty or 0)
      if side > 0 then
        local j = RIGHT_JITTER[t.name]
        c.x = 2 * hx - c.x
        c.angle = 180 - c.angle + j.dangle
        c.bend = -c.bend
        c.curl = -c.curl
        c.len = c.len + j.dlen
      end
      c.dark = (c.layer == "fond")
      tents[#tents + 1] = c
    end
  end
  -- petit tentacule du milieu, a l'arriere (casse l'arche entre les deux de devant)
  table.insert(tents, 1, { x = hx, y = 25 + 8.6 + (fp.ty or 0), angle = 90, len = 2.2, w0 = 4.8, w1 = 2.0, bend = 0, curl = 250 + (fp.curl or 0), R0 = 2.8, R1 = 1.4, layer = "fond", dark = true })

  for _, t in ipairs(tents) do if t.layer == "fond" then px.drawPart(L.fond, tentacle(t), "O") end end
  for _, t in ipairs(tents) do if t.layer == "avant" then px.drawPart(L.avant, tentacle(t), "O") end end
  px.drawPart(L.tete, px.sphere(W, H, hd.cx, hd.cy, hd.rx, hd.ryTop, hd.ryBot, { ramp = RAMP, light = LIGHT, bottom = { 0.75, 1.2 }, th = { 0.18, 0.40, 0.80 } }), "O")
  px.fillHoles(L.fond, "d", { L.fond, L.avant, L.tete })

  -- noeud turquoise sur le dome, un peu a droite du sommet
  local bx, by = math.floor(hx + 4.5 + 0.5), math.floor(hy - 9.4 + 0.5)
  L.deco:stamp(bx - 4, by - 2, {
    ".OO...OO.",
    "OuuO.OttO",
    "OutTOTtTO",
    "OttTtTtTO",
    "OtTOOOTTO",
    ".OO...OO.",
  })

  -- visage : yeux de Poulpette (7x7, deux reflets), joues, petit sourire
  local cx, cy = math.floor(hd.cx + 0.5), math.floor(hd.cy + 0.5)
  local eyes = fp.joy and EYE_JOY or EYE
  local ex = 5
  L.visage:stamp(cx - ex - 3, cy - 2, eyes)
  L.visage:stamp(cx + ex - 4, cy - 2, eyes)
  L.visage:stamp(cx - ex - 4, cy + 5, { "111", "111" })
  L.visage:stamp(cx + ex + 1, cy + 5, { "111", "111" })
  if fp.joy then
    L.visage:stamp(cx - 2, cy + 5, { "EEEE", "E11E", ".EE." })
  else
    L.visage:stamp(cx - 2, cy + 5, { "E..E", ".EE." })
  end

  -- aplatir les calques (du fond vers l'avant) puis agrandir x3 en blocs
  local flat = px.canvas(W, H)
  for _, name in ipairs({ "fond", "avant", "tete", "deco", "visage" }) do
    for key, v in pairs(L[name].p) do flat.p[key] = v end
  end
  local big = px.canvas(W * K, H * K)
  for key, v in pairs(flat.p) do
    local x, y = key % W, key // W
    for yy = 0, K - 1 do for xx = 0, K - 1 do big:set(x * K + xx, y * K + yy, v) end end
  end
  -- controle des bords (en unites)
  local y0, y1 = H, -1
  for key in pairs(flat.p) do local y = key // W; y0 = math.min(y0, y); y1 = math.max(y1, y) end
  print(string.format("[bords] haut %d, bas %d (attendu ~44)", y0, y1 + 1))
  return big
end

local FRAMES = {
  { name = "joie1" },
  { name = "joie2", sx = 1.05, sy = 0.95, hy = 0.5, spread = 5, curl = 20 },
  { name = "joie3", sx = 0.97, sy = 1.04, hy = -2, ty = -2, spread = -6, curl = -30, joy = true },
  { name = "joie4", sx = 1.05, sy = 0.95, hy = 0.5, spread = 5, curl = 20 },
}

local frames = {}
for _, f in ipairs(FRAMES) do
  frames[#frames + 1] = { name = f.name, ms = 250, layers = { { name = "main", cv = render(f) } } }
end

px.writePxs(app.params.out .. "/npc_bebe_poulpette.pxs", {
  w = W * K, h = H * K, scale = 2,
  comment = {
    "Bebe-Poulpette (chambre 44, Port de Soller) : attente joyeuse, genere par bebe_poulpette.lua -- ne pas relancer apres retouche manuelle.",
    "Natif 192x192 (dessin a 1 pixel par unite pose en blocs 3x3), affiche 64x64, bas des tentacules ligne 44 (centre 32 + rayon 12).",
  },
  palette = PALETTE,
  frames = frames,
  tags = { { "joie", 1, 4, "forward" } },
})

print("[ok] ecrit " .. app.params.host_out .. "\\npc_bebe_poulpette.pxs")

end)
