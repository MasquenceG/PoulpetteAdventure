-- Zoom du PREMIER essai rejete (deja construit dans build/), pour comparaison.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local img = px.loadImage(app.params.src, 1)
  local fw = img.width / 4
  local fh = img.height
  px.zoom(app.params.out .. "/rejete_frame0.png", img, 8, 0, 0, fw, fh)
end)
