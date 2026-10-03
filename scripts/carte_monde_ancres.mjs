// Ancres de la carte du monde en pixels CSS, pour les tests de fumée.
//
// Le zoom du jeu dépend de la densité RÉELLE du canvas : sur une machine lente,
// `Game.start()` ramène cette densité de 2,625 à 2 (repli de performance) et le
// zoom entier passe de 3/2,625 à 3/2 pixel CSS par unité. Des ancres calculées
// une seule fois pour 2,625 tombent alors à côté des marqueurs. `calibreCarte`
// relit la densité effective (canvas.width / innerWidth) : à appeler juste avant
// chaque capture ou clic qui s'appuie sur une ancre.
//
// Mêmes formules que `Game.resize` et `WorldMapPanel.draw` (fond 960×432 centré,
// décalage arrondi à l'unité).

/**
 * @param p        page Playwright
 * @param vp       { width, height } du viewport (pixels CSS)
 * @param dprNominal densité d'émulation, si le canvas est introuvable
 * @param points   [[ax, ay], ...] ancres en pixels du fond peint
 * @returns { sc, dpr, ancres: [{x, y}, ...] } (sc : pixels CSS par unité monde)
 */
export async function calibreCarte(p, vp, dprNominal, points) {
  const lue = await p.evaluate(() => {
    const c = document.querySelector("canvas");
    return c ? c.width / window.innerWidth : 0;
  });
  const dpr = lue > 0 ? lue : dprNominal;
  const sc = Math.max(1, Math.round((vp.height * dpr) / 320)) / dpr;
  const offX = Math.round((vp.width / sc - 960) / 2);
  const offY = Math.round((vp.height / sc - 432) / 2);
  return { sc, dpr, ancres: points.map(([ax, ay]) => ({ x: (offX + ax) * sc, y: (offY + ay) * sc })) };
}
