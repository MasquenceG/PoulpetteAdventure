-- Modele de script : un sprite construit avec lib/pixel.lua, ecrit en .pxs.
-- A copier et adapter. Montre le cycle conseille pour un sprite :
--
--   1. poser les formes avec les briques de la bibliotheque, en CARACTERES de
--      palette (pas en couleurs) ;
--   2. ecrire un .pxs : la source, lisible et retouchable au pixel pres ;
--   3. construire : ase.ps1 build -> .aseprite, .png, apercu agrandi ;
--   4. ouvrir l'apercu, corriger, recommencer.
--
--   <pixel-art>\ase.ps1 lua modele_sprite.lua --out <dossier>
--   <pixel-art>\ase.ps1 build <dossier>\champignon.pxs
--
-- Le sujet : un champignon 32x32 (chapeau = sphere, pied = tube droit, touffe
-- d'herbe = amas de boules).

local px = dofile("/app/lib/pixel.lua")

px.run(function()
  local W, H = 32, 32
  local LIGHT = px.light(-0.5, -0.75, 0.75)   -- une seule lumiere, en haut a gauche

  -- Palette fermee, une rampe de 4 teintes (sombre -> clair) par matiere.
  local PALETTE = [[
palette
. transparent
O #2e1f24    # contour
r #7e2430    # chapeau, ombre
R #b3383d    # chapeau
q #d9564f    # chapeau, clair
Q #f08a74    # chapeau, lumiere
w #f7f0e1    # pois
p #b8a58a    # pied, ombre
P #d8c9ae    # pied
k #ece2cc    # pied, clair
K #fbf6ea    # pied, lumiere
g #2c6532    # herbe, ombre
G #3d8a3b    # herbe
h #59ab47    # herbe, clair
H #8fd26b    # herbe, lumiere
]]

  local sol = px.canvas(W, H)
  local pied = px.canvas(W, H)
  local chapeau = px.canvas(W, H)

  -- touffe d'herbe au pied : amas de boules, contour et traits internes
  px.blobs(sol, 16, 27, { { -6, 0, 3.5 }, { 6, 0, 3.5 }, { -2, 1, 3.5 }, { 3, 1, 3.5 } },
    { ramp = { "g", "G", "h", "H" }, line = "g", outline = "O", light = LIGHT })

  -- pied : un tube droit (curl = 0), large en bas, plus fin en haut
  local stem = px.tube(W, H, { x = 16, y = 28, angle = -90, len = 11, w0 = 7, w1 = 6, curl = 0 },
    { ramp = { "p", "P", "k", "K" }, light = LIGHT })
  px.drawPart(pied, stem, "O")

  -- chapeau : un demi-oeuf ombre, plus plat en bas
  local cap = px.sphere(W, H, 16, 15, 12, 10, 4, { ramp = { "r", "R", "q", "Q" }, light = LIGHT, bottom = { 0.4, 1.0 } })
  px.drawPart(chapeau, cap, "O")
  -- pois blancs poses a la main : une grille de caracteres
  chapeau:stamp(10, 9, { "ww", "ww" })
  chapeau:stamp(18, 7, { ".w.", "www", ".w." })
  chapeau:stamp(22, 13, { "ww" })
  chapeau:stamp(13, 14, { "w" })

  px.writePxs(app.params.out .. "/champignon.pxs", {
    w = W, h = H, scale = 8, palette = PALETTE,
    comment = { "champignon — construit par modele_sprite.lua, retouchable a la main" },
    frames = { { name = "f1", ms = 100, layers = {
      { name = "herbe", cv = sol }, { name = "pied", cv = pied }, { name = "chapeau", cv = chapeau },
    } } },
  })
  print("[ok] " .. app.params.host_out .. "\\champignon.pxs")
end)
