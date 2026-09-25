-- Etude du PNG IA original (avant le 1er essai Aseprite), pour analyse fine.
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local img = px.loadImage(app.params.src, 1)
  print(string.format("IA original: %dx%d", img.width, img.height))
  local fw = img.width / 4
  local fh = img.height
  for i = 0, 3 do
    px.zoom(app.params.out .. string.format("/ia_frame%d.png", i), img, 6, i * fw, 0, fw, fh)
  end
end)
