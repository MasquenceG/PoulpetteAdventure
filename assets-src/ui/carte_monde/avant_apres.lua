-- Avant / apres du fond de la carte du monde, a 1:1 (l'un au-dessus de
-- l'autre, 4 px de separation), pour la revue avec l'utilisateur.
--
--   .\ase.ps1 lua assets-src\ui\carte_monde\avant_apres.lua --out assets-src\.apercu avant=<ancien.png> apres=assets-src\ui\carte_monde\build\world_map_bg.png
local px = dofile("/app/lib/pixel.lua")
px.run(function()
local a = px.loadImage(app.params.avant)
local b = px.loadImage(app.params.apres)
local img = Image(a.width, a.height + b.height + 4, ColorMode.RGB)
local sep = px.hex("2a1c24")
for y = 0, img.height - 1 do for x = 0, img.width - 1 do img:drawPixel(x, y, sep) end end
img:drawImage(a, Point(0, 0))
img:drawImage(b, Point(0, a.height + 4))
px.savePng(app.params.out .. "/carte_monde_avant_apres.png", img)
print("[ok] avant/apres")
end)
