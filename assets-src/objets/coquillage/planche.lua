-- Planche de revue de l'icone : x1 (taille reelle sur le telephone vise :
-- 1 pixel natif = 1 pixel de l'ecran), x2, x4, sur fond d'inventaire clair,
-- sur le fond du Sac (bleu nuit, InventoryPanel) et sur herbe.
--
--   .\ase.ps1 lua assets-src\objets\coquillage\planche.lua --out <dossier> src=assets-src\objets\coquillage\build\item_coquillage.png
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local img = px.loadImage(app.params.src, 1)
  px.review(app.params.out .. "/planche_coquillage.png", img, {
    backgrounds = {
      { px.hex("e8b673"), px.hex("f7d9a4"), px.hex("8a4a1f") },   -- inventaire clair
      { px.hex("161a33"), px.hex("161a33"), px.hex("5a5f7a") },   -- le Sac du jeu
      { px.hex("5f9e43"), px.hex("6cb64a"), px.hex("3f7a2d") },   -- herbe
    },
  })
end)
