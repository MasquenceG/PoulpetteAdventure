-- Etude : zoom fort sur chaque frame du PNG IA actuel, pour analyse avant refonte.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local img = px.loadImage(app.params.src, 1)
  local fw = img.width / 4
  local fh = img.height
  for i = 0, 3 do
    px.zoom(app.params.out .. string.format("/frame%d.png", i), img, 8, i * fw, 0, fw, fh)
  end
end)
