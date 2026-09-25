-- Planches de revue de l'icone (a lancer apres icone.lua, via build.ps1) :
--   icone_avant_apres.png  ancienne icone IA / nouvelle, a 512 puis a 192 (1:1)
--   icone_maskable.png     ancienne / nouvelle maskable : hors du cercle du
--                          lanceur assombri, cercle rouge = zone sure (80 %)
--   icone_zoom.png         la grille 64x64 agrandie x8 (pour juger les pixels)
local px = dofile("/app/lib/pixel.lua")
local C, pc = px.hex, px.pc

px.run(function()
  local here = debug.getinfo(1, "S").source:match("^@(.*)/[^/]*$")
  local build, ref = here .. "/build", here .. "/reference"
  local dst = app.params.preview or app.params.out
  local BG = C("1a2b45")   -- background_color du manifest (ecran de lancement)

  local function blank(w, h, v)
    local img = Image(w, h, ColorMode.RGB)
    for y = 0, h - 1 do for x = 0, w - 1 do img:drawPixel(x, y, v) end end
    return img
  end

  -- 1. avant / apres
  local old512, new512 = px.loadImage(ref .. "/icon-512_ia.png"), px.loadImage(build .. "/icon-512.png")
  local old192, new192 = px.loadImage(ref .. "/icon-192_ia.png"), px.loadImage(build .. "/icon-192.png")
  local G = 24
  local out = blank(G * 3 + 1024, G * 3 + 512 + 192, BG)
  out:drawImage(old512, Point(G, G))
  out:drawImage(new512, Point(G * 2 + 512, G))
  out:drawImage(old192, Point(G + 160, G * 2 + 512))
  out:drawImage(new192, Point(G * 2 + 512 + 160, G * 2 + 512))
  px.savePng(dst .. "/icone_avant_apres.png", out)

  -- 2. maskable : le lanceur decoupe un cercle (pire cas : la zone sure)
  local function masked(img)
    local o = Image(img.width, img.height, ColorMode.RGB)
    local c, R, safe = img.width / 2, img.width / 2, img.width * 0.4
    for y = 0, img.height - 1 do
      for x = 0, img.width - 1 do
        local v = img:getPixel(x, y)
        local d = math.sqrt((x + 0.5 - c) ^ 2 + (y + 0.5 - c) ^ 2)
        if d > R then
          v = pc.rgba(pc.rgbaR(v) // 4, pc.rgbaG(v) // 4, pc.rgbaB(v) // 4, 255)
        elseif math.abs(d - safe) < 1.5 then
          v = C("ff2a2a")
        end
        o:drawPixel(x, y, v)
      end
    end
    return o
  end
  local oldM, newM = px.loadImage(ref .. "/icon-maskable-512_ia.png"), px.loadImage(build .. "/icon-maskable-512.png")
  local m = blank(G * 3 + 1024, G * 2 + 512, BG)
  m:drawImage(masked(oldM), Point(G, G))
  m:drawImage(masked(newM), Point(G * 2 + 512, G))
  px.savePng(dst .. "/icone_maskable.png", m)

  -- 3. zoom de la grille logique
  px.zoom(dst .. "/icone_zoom.png", px.loadImage(build .. "/icone.png"), 8)
  print("[ok] " .. (app.params.host_preview or "") .. "\\icone_avant_apres.png, icone_maskable.png, icone_zoom.png")
end)
