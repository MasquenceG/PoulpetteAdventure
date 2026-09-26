-- Planche de comparaison a 3 colonnes : IA original / 1er essai rejete / nouveau essai.
-- Chaque colonne = frame 0 de chaque planche, zoom x6, memes dimensions de cadre (80x80).
local px = dofile("/app/lib/pixel.lua")
px.run(function()
  local ia = px.loadImage(app.params.ia, 1)
  local old = px.loadImage(app.params.old, 1)
  local neu = px.loadImage(app.params.neu, 1)

  local K = 5
  local iaFw, iaFh = ia.width / 4, ia.height
  local oldFw, oldFh = old.width / 4, old.height
  local neuFw, neuFh = neu.width / 4, neu.height

  local colW = math.max(iaFw, oldFw, neuFw) * K + 20
  local rowH = math.max(iaFh, oldFh, neuFh) * K + 20
  local out = Image(colW * 3, rowH, ColorMode.RGB)
  local bg = px.hex("cbb896")
  for y = 0, rowH - 1 do for x = 0, colW * 3 - 1 do out:drawPixel(x, y, bg) end end

  local function blit(img, fw, fh, colX)
    for y = 0, fh * K - 1 do
      for x = 0, fw * K - 1 do
        local v = img:getPixel(x // K, y // K)
        local a = px.pc.rgbaA(v)
        if a > 0 then
          local dx, dy = colX + x + 10, y + 10
          if a >= 255 then out:drawPixel(dx, dy, v)
          else
            local function m(s, d) return math.floor(s * (a/255) + d * (1 - a/255) + 0.5) end
            local bgv = bg
            out:drawPixel(dx, dy, px.pc.rgba(m(px.pc.rgbaR(v), px.pc.rgbaR(bgv)), m(px.pc.rgbaG(v), px.pc.rgbaG(bgv)), m(px.pc.rgbaB(v), px.pc.rgbaB(bgv))))
          end
        end
      end
    end
  end

  blit(ia, iaFw, iaFh, 0)
  blit(old, oldFw, oldFh, colW)
  blit(neu, neuFw, neuFh, colW * 2)

  px.savePng(app.params.out .. "/compare_3col.png", out)
end)
