// Test de fumée des monstres de Luxembourg-Ville (Pigeon grand-ducal, Renert).
//
// Partie 1 (Node, vrai code du jeu compilé avec esbuild) :
//   - chaque point d'apparition : centre de tuile libre, cercle de patrouille
//     (40 px + rayon du monstre) sans aucune tuile solide, à 8 tuiles au moins
//     de la Gare/bus (11,38), de Belval (51,37) et des portes de Clausen
//     (26,9) et de l'Appartement miteux (46,26) ;
//   - simulation à 60 Hz du vrai `Monster.update` : patrouille sans blocage,
//     jamais dans une tuile solide, pigeon idle -> télégraphe (0,5 s) -> coup
//     de bec en ligne droite (<= 60 px), renard qui poursuit et glisse le long
//     des bâtiments sans les traverser.
// Partie 2 (Chromium, émulation téléphone 915×412, densité 2,625) : sur une
//   sauvegarde v9 existante, 7 monstres (4 pigeons + 3 renards) sont dessinés
//   à Luxembourg, aucun ailleurs (témoin négatif), un monstre mort dans
//   `spawnsKilled` (clé `luxembourg:0`) n'est pas recréé, un pigeon télégraphie
//   (il gonfle) puis charge vers Poulpette, un renard poursuit, aucune erreur.
//   Les teintes de base des sprites Aseprite reprennent exactement celles des
//   placeholders (#7d8fa6, #d9762b) : ces mesures valent pour les deux rendus.
// Partie 3 (sprites Aseprite) : planches chargées, monstres dessinés avec leurs
//   teintes propres (plus de placeholder) et animés. Captures dans SHOTS_DIR :
//   lux_sprite_pigeon.png, lux_sprite_renert.png, lux_pigeon_telegraphe.png.
//
// Depuis la racine :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_monstres_luxembourg.mjs"
import { build } from "esbuild";
import { chromium } from "playwright-core";
import { mkdtempSync, writeFileSync, mkdirSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, resolve } from "node:path";
import { pathToFileURL } from "node:url";
import { decodePng } from "./png.mjs";

const T = 32;
const echecs = [];
let nOk = 0;
function verifie(cond, msg) {
  if (cond) nOk++;
  else {
    echecs.push(msg);
    console.log("ECHEC:", msg);
  }
}

// ------------------------------------------------------------ partie 1 : Node
const tmp = mkdtempSync(join(tmpdir(), "lux-monstres-"));
const racine = resolve(import.meta.dirname, "..");
writeFileSync(
  join(tmp, "entry.ts"),
  `export { LuxembourgVille, LUXEMBOURG_MONSTER_SPAWNS } from ${JSON.stringify(join(racine, "src/game/world/LuxembourgVille.ts"))};
export { Monster, MONSTER_KINDS } from ${JSON.stringify(join(racine, "src/game/entities/Monster.ts"))};`
);
await build({
  entryPoints: [join(tmp, "entry.ts")], bundle: true, format: "esm", platform: "node",
  outfile: join(tmp, "out.mjs"), logLevel: "error", absWorkingDir: racine
});
const { LuxembourgVille, LUXEMBOURG_MONSTER_SPAWNS: SPAWNS, Monster, MONSTER_KINDS } = await import(pathToFileURL(join(tmp, "out.mjs")).href);
const map = new LuxembourgVille();

const ZONES = { "Gare/bus": [11, 38], Belval: [51, 37], "porte Clausen": [26, 9], "porte Appartement miteux": [46, 26] };
const PATROL = 40; // rayon du cercle de patrouille (Monster.update / updateCharger)

verifie(SPAWNS.filter((s) => s.kind === "pigeon").length === 4, "4 pigeons déclarés");
verifie(SPAWNS.filter((s) => s.kind === "renert").length === 3, "3 renards déclarés");
for (const s of SPAWNS) {
  const def = MONSTER_KINDS[s.kind];
  const half = Math.max(def.width, def.height) / 2; // même rayon que Monster.update
  const cx = (s.tx + 0.5) * T, cy = (s.ty + 0.5) * T;
  const nom = `${s.kind}(${s.tx},${s.ty})`;
  verifie(!map.collides(cx, cy, half), `${nom} : centre sur tuile libre`);
  verifie(!map.collides(cx, cy, half + PATROL), `${nom} : disque de patrouille (rayon ${half + PATROL}) sans tuile solide`);
  // Le cercle de patrouille échantillonné point par point (double contrôle)
  let cercleOk = true;
  for (let a = 0; a < 360; a += 5) {
    const px = cx + Math.cos((a * Math.PI) / 180) * PATROL, py = cy + Math.sin((a * Math.PI) / 180) * PATROL;
    if (map.collides(px, py, half)) cercleOk = false;
  }
  verifie(cercleOk, `${nom} : 72 points du cercle de patrouille libres`);
  for (const [zn, [zx, zy]] of Object.entries(ZONES)) {
    const d = Math.hypot(s.tx - zx, s.ty - zy);
    verifie(d >= 8, `${nom} : à ${d.toFixed(1)} tuiles de ${zn} (>= 8)`);
  }
}

const joueur = (x, y) => ({ x, y, radius: 12, hits: [], takeHit(d) { this.hits.push(d); return true; } });
const DT = 1 / 60;

// Patrouille seule (joueur très loin) : jamais dans un mur, et il bouge vraiment
for (const s of SPAWNS) {
  const m = new Monster(s.kind, (s.tx + 0.5) * T, (s.ty + 0.5) * T);
  const half = Math.max(m.def.width, m.def.height) / 2;
  const p = joueur(-9999, -9999);
  let minX = m.x, maxX = m.x, minY = m.y, maxY = m.y, mur = 0;
  for (let i = 0; i < 60 * 20; i++) {
    m.update(DT, p, map);
    if (map.collides(m.x, m.y, half)) mur++;
    minX = Math.min(minX, m.x); maxX = Math.max(maxX, m.x); minY = Math.min(minY, m.y); maxY = Math.max(maxY, m.y);
  }
  const nom = `${s.kind}(${s.tx},${s.ty})`;
  verifie(mur === 0, `${nom} : patrouille 20 s sans jamais toucher une tuile solide`);
  verifie(maxX - minX > 20 && maxY - minY > 20, `${nom} : patrouille non bloquée (étendue ${(maxX - minX).toFixed(0)}×${(maxY - minY).toFixed(0)})`);
}

// Pigeon : idle -> télégraphe 0,5 s immobile -> coup de bec droit <= 60 px
{
  const s = SPAWNS.find((q) => q.kind === "pigeon");
  const m = new Monster("pigeon", (s.tx + 0.5) * T, (s.ty + 0.5) * T);
  const p = joueur(m.x + 80, m.y); // dans detectRange 90
  const trace = [];
  for (let i = 0; i < 60 * 3; i++) {
    const x0 = m.x, y0 = m.y;
    m.update(DT, p, map);
    trace.push({ t: i * DT, v: Math.hypot(m.x - x0, m.y - y0) / DT, x: m.x, y: m.y, x0, y0, px: p.x, py: p.y });
    p.x = m.x + 80 * Math.sign(p.x - m.x || 1); // le joueur suit à 80 px sans être touché
  }
  const i0 = trace.findIndex((r) => r.v > 120);
  verifie(i0 >= 0, "pigeon : phase de charge (> 120 px/s) observée");
  let i1 = i0;
  while (i1 < trace.length && trace[i1].v > 120) i1++;
  const charge = trace.slice(i0, i1); // première charge seulement (il y en a d'autres ensuite)
  const t0 = charge[0]?.t ?? 0;
  const avant = trace.filter((r) => r.t < t0 && r.t > t0 - 0.4);
  verifie(avant.length > 10 && avant.every((r) => r.v < 1), "pigeon : immobile (télégraphe) juste avant la charge");
  const dist = charge.reduce((a, r) => a + r.v * DT, 0);
  verifie(dist <= 60 + 2 * 170 * DT + 1 && dist > 40, `pigeon : distance de charge ${dist.toFixed(1)} px (portée 60, + au plus 2 pas de 2,8 px de dépassement)`);
  // Ligne droite : le vecteur parcouru pointe vers Poulpette telle qu'elle était au début de la charge
  const c0 = charge[0], cN = charge[charge.length - 1];
  const dir = Math.atan2(c0.py - c0.y0, c0.px - c0.x0), mv = Math.atan2(cN.y - c0.y0, cN.x - c0.x0);
  verifie(Math.abs(dir - mv) < 0.05, `pigeon : coup de bec en ligne droite (écart ${Math.abs(dir - mv).toFixed(3)} rad)`);
}
// Pigeon : le joueur au contact reçoit 2 dégâts pendant la charge, 1 hors charge
{
  const m = new Monster("pigeon", 19.5 * T, 37.5 * T);
  const p = joueur(m.x + 45, m.y);
  for (let i = 0; i < 60 * 2; i++) m.update(DT, p, map);
  verifie(p.hits.includes(2), `pigeon : 2 dégâts en charge (dégâts vus : ${p.hits.join(",")})`);
}
// Une charge contre un bâtiment s'arrête net (pas de traversée)
{
  const m = new Monster("pigeon", 19.5 * T, 37.5 * T);
  const half = 10;
  const p = joueur(m.x, m.y);
  let mur = 0;
  for (let i = 0; i < 60 * 8; i++) {
    // Le joueur "derrière" le bâtiment au nord (bâtiment 20..26,30..34 non atteint : on vise le mur ouest du pavé)
    p.x = m.x - 60; p.y = m.y - 60;
    m.update(DT, p, map);
    if (map.collides(m.x, m.y, half)) mur++;
  }
  verifie(mur === 0, "pigeon : jamais dans une tuile solide en enchaînant les charges");
}
// Renard : poursuite, sans jamais traverser un bâtiment, y compris avec le joueur derrière un mur
for (const s of SPAWNS.filter((q) => q.kind === "renert")) {
  const m = new Monster("renert", (s.tx + 0.5) * T, (s.ty + 0.5) * T);
  const half = 12;
  const p = joueur(m.x + 100, m.y);
  const d0 = Math.hypot(p.x - m.x, p.y - m.y);
  let mur = 0;
  for (let i = 0; i < 60 * 1.2; i++) {
    m.update(DT, p, map);
    if (map.collides(m.x, m.y, half)) mur++;
  }
  const d1 = Math.hypot(p.x - m.x, p.y - m.y);
  const nom = `renert(${s.tx},${s.ty})`;
  verifie(d1 < d0 - 30 || d1 < 24, `${nom} : poursuit (distance ${d0.toFixed(0)} -> ${d1.toFixed(0)})`);
  verifie(mur === 0, `${nom} : poursuite sans toucher de tuile solide`);
}
// Renard poursuivant un joueur placé DERRIÈRE un bâtiment : glisse, ne traverse pas, ne diverge pas
{
  // Bâtiment décor 20..25 × 18..22 (unités : x 640..832, y 576..736) ; renard à l'ouest, joueur à l'est
  const m = new Monster("renert", 18.5 * T, 20.5 * T);
  const half = 12;
  const p = joueur(26.5 * T, 20.5 * T);
  let mur = 0;
  for (let i = 0; i < 60 * 10; i++) {
    m.update(DT, p, map);
    if (map.collides(m.x, m.y, half)) mur++;
  }
  verifie(mur === 0, "renert : ne traverse pas un bâtiment en poursuivant à travers");
  verifie(Number.isFinite(m.x) && Number.isFinite(m.y), "renert : position finie");
}

// --------------------------------------------------------- partie 2 : Chromium
const DPR = 2.625;
const VP = { width: 915, height: 412 };
const erreurs = [];
const launchOpts = process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {};
const b = await chromium.launch(launchOpts);
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });

function save(map_, x, y, overrides) {
  return {
    version: 9,
    currentMap: map_,
    player: { x, y, hp: 20, level: 6, xp: 999999 },
    inventory: {},
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "done", step: 6 },
      capLuxembourg: { stage: "active", step: 4 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival",
        "map:luxembourg", "luxembourg:arrival", "luxembourg:dlr_hint"]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString(),
    ...overrides
  };
}

async function ouvre(sv, debug, attente = 1200) {
  const ctx = await b.newContext({ viewport: VP, deviceScaleFactor: DPR, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([s, d]) => {
    localStorage.setItem("poulpette_save", JSON.stringify(s));
    localStorage.setItem("poulpette_debug", JSON.stringify(d));
  }, [sv, debug]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`pageerror: ${e.message}`));
  p.on("console", (m) => { if (m.type() === "error") erreurs.push(`console: ${m.text()}`); });
  p.on("response", (r) => { if (r.status() >= 400) erreurs.push(`${r.status()} ${r.url()}`); });
  await p.goto("http://127.0.0.1:4173/", { waitUntil: "networkidle" });
  if (attente) await p.waitForTimeout(attente);
  return { ctx, p };
}

// Couleurs exactes des placeholders (Monster.ts) ; le rendu est sans lissage
const CIBLES = { pigeon: [0x7d, 0x8f, 0xa6], renert: [0xd9, 0x76, 0x2b] };
async function mesure(p, kind, ) {
  const { width, pixels } = decodePng(await p.screenshot());
  const [r, g, bl] = CIBLES[kind];
  let n = 0, sx = 0, sy = 0;
  for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
    if (pixels[q] === r && pixels[q + 1] === g && pixels[q + 2] === bl) {
      n++; sx += i % width; sy += Math.floor(i / width);
    }
  }
  return { n, x: n ? sx / n / DPR : 0, y: n ? sy / n / DPR : 0 };
}

// Case libre à `dist` px d'un point, pour poser Poulpette (rayon 12) à côté d'un monstre
function posLibre(cx, cy, dist) {
  for (const [dx, dy] of [[0, 1], [0, -1], [1, 0], [-1, 0]]) {
    const x = cx + dx * dist, y = cy + dy * dist;
    if (!map.collides(x, y, 12)) return { x, y, dx, dy };
  }
  throw new Error("aucune position libre");
}

const FIGE = { god: true, freezeMonsters: true };
const spawnsPx = SPAWNS.map((s) => ({ ...s, x: (s.tx + 0.5) * T, y: (s.ty + 0.5) * T }));

// 2a. Présence : pour chaque point d'apparition, marquer le monstre « tué à l'instant »
// (spawnsKilled["luxembourg:i"], format v9 inchangé) retire ses pixels de l'écran :
// le point crée donc bien son monstre. Monstres figés, Poulpette à 60 px.
let vus = 0;
for (const [i, s] of spawnsPx.entries()) {
  const pos = posLibre(s.x, s.y, 60);
  const a = await ouvre(save("luxembourg", pos.x, pos.y), FIGE);
  const vivant = await mesure(a.p, s.kind);
  if (i === 0 || i === 4) await a.p.screenshot({ path: join(OUT, `lux_monstre_${s.kind}.png`) });
  await a.ctx.close();
  const k = await ouvre(save("luxembourg", pos.x, pos.y, { spawnsKilled: { [`luxembourg:${i}`]: Date.now() } }), FIGE);
  const tue = await mesure(k.p, s.kind);
  await k.ctx.close();
  const ok = vivant.n - tue.n > 500;
  if (ok) vus++;
  verifie(ok, `${s.kind}(${s.tx},${s.ty}) : point ${i} dessine son monstre (${vivant.n} px vivant, ${tue.n} px une fois tué : pas recréé avant son respawn)`);
}
verifie(vus === 7, `7 monstres présents à Luxembourg (${vus}/7)`);

// 2b. Témoin négatif : à Belval, à plus de 16 tuiles de tout point, aucune couleur de monstre à l'écran
{
  const { ctx, p } = await ouvre(save("luxembourg", 50.5 * T, 38.5 * T), FIGE);
  const a = await mesure(p, "pigeon"), c = await mesure(p, "renert");
  await p.screenshot({ path: join(OUT, "lux_belval_temoin.png") });
  // Avec le sprite (48 unités de large, deux fois le placeholder), le museau
  // ou la queue du renard de (34,33) peut dépasser de quelques pixels dans le
  // coin de l'écran ; un monstre réellement présent en montre des milliers.
  verifie(a.n < 100 && c.n < 100, `Belval : aucun monstre visible (pigeon ${a.n}, renard ${c.n} px)`);
  await ctx.close();
}
// 2c. Témoin négatif : aucun pigeon sur l'île des Guilis
{
  const { ctx, p } = await ouvre(save("guilis", 20 * T, 14 * T), FIGE);
  const a = await mesure(p, "pigeon");
  verifie(a.n === 0, `Guilis : aucun pigeon (${a.n} px)`);
  await ctx.close();
}

// 2e. Pigeon : télégraphe (il gonfle ~x1,44 en surface) puis charge vers Poulpette
{
  const s = spawnsPx[3]; // (32,37), espace dégagé
  const pos = { x: s.x + 75, y: s.y };
  verifie(!map.collides(pos.x, pos.y, 12), "pigeon actif : position de Poulpette libre");
  const { ctx, p } = await ouvre(save("luxembourg", pos.x, pos.y), { god: true });
  const mesures = [];
  for (let i = 0; i < 22; i++) {
    mesures.push({ ...(await mesure(p, "pigeon")), i });
    await p.waitForTimeout(60);
  }
  const valides = mesures.filter((m) => m.n > 0);
  const nMin = Math.min(...valides.map((m) => m.n)), nMax = Math.max(...valides.map((m) => m.n));
  // Les pixels de couleur exacte comptent la surface visible du corps (le collier en retire un peu) :
  // on compare la surface la plus grande (gonflée) à la plus petite (au repos).
  verifie(valides.length >= 8 && nMax / nMin > 1.25, `pigeon : télégraphe visible, surface x${(nMax / nMin).toFixed(2)}`);
  // La charge va vers Poulpette (à l'est de la position de départ) : le centroïde avance vers +x
  const xs = valides.map((m) => m.x);
  const avance = Math.max(...xs) - Math.min(...xs);
  verifie(avance > 15, `pigeon : charge vers Poulpette (déplacement écran ${avance.toFixed(0)} px)`);
  await p.screenshot({ path: join(OUT, "lux_pigeon_actif.png") });
  // Capture du télégraphe (jabot gonflé) : le pigeon récupère 1 s puis
  // recommence ; on garde l'image où sa surface est la plus grande.
  let best = { n: 0, buf: null };
  for (let i = 0; i < 30; i++) {
    const buf = await p.screenshot();
    const { width, pixels } = decodePng(buf);
    let n = 0;
    for (let q = 0; q < pixels.length; q += 4) if (pixels[q] === 0x7d && pixels[q + 1] === 0x8f && pixels[q + 2] === 0xa6) n++;
    if (n > best.n) best = { n, buf };
    await p.waitForTimeout(50);
  }
  if (best.buf) writeFileSync(join(OUT, "lux_pigeon_telegraphe.png"), best.buf);
  await ctx.close();
}

// 2f. Renard : poursuite (il se rapproche de Poulpette, à l'est, jusqu'à passer sous elle au contact)
{
  const s = spawnsPx[5]; // (34,33)
  const pos = { x: s.x + 145, y: s.y }; // juste dans detectRange 150
  verifie(!map.collides(pos.x, pos.y, 12), "renard actif : position de Poulpette libre");
  const { ctx, p } = await ouvre(save("luxembourg", pos.x, pos.y), { god: true }, 0);
  const ms = [];
  for (let i = 0; i < 8; i++) ms.push(await mesure(p, "renert"));
  const vis = ms.filter((m) => m.n > 100);
  verifie(vis.length >= 2, `renard actif : visible (${ms.map((m) => m.n).join(",")} px)`);
  const dx = vis.length ? vis[vis.length - 1].x - vis[0].x : 0;
  verifie(dx > 15, `renard : poursuit vers l'est (déplacement écran ${dx.toFixed(0)} px)`);
  await ctx.close();
}

// --------------------------------------------- partie 3 : sprites Aseprite
// Les planches monster_pigeon / monster_renert sont chargées, les monstres sont
// DESSINÉS avec elles (teintes propres au sprite, absentes des placeholders et
// de la carte) et ANIMÉS (les pixels de ces teintes bougent d'une capture à
// l'autre). Poulpette hors de portée de détection : ils patrouillent.
{
  const SUJETS = [
    { kind: "pigeon", png: "monster_pigeon.png", spawn: spawnsPx[3], d: 130,
      teintes: ["45a07c", "9b74c9", "a9b6c6", "ee93ad"], placeholder: ["6a5acd", "e88aa8"] },
    { kind: "renert", png: "monster_renert.png", spawn: spawnsPx[5], d: 190,
      teintes: ["3a2620", "f29d4f", "fdf6e6", "5b3b2c"], placeholder: [] }
  ];
  const compte = (buf, hexes) => {
    const { width, pixels } = decodePng(buf);
    const cibles = new Set(hexes.map((h) => parseInt(h, 16)));
    let n = 0, h = 0;
    for (let i = 0, q = 0; q < pixels.length; i++, q += 4) {
      const c = (pixels[q] << 16) | (pixels[q + 1] << 8) | pixels[q + 2];
      if (cibles.has(c)) { n++; h = (h * 31 + i + (i % width)) >>> 0; }
    }
    return { n, h };
  };
  for (const s of SUJETS) {
    let pos = null;
    for (const [dx, dy] of [[1, 0], [-1, 0], [0, 1], [0, -1]]) {
      const x = s.spawn.x + dx * s.d, y = s.spawn.y + dy * s.d;
      if (!map.collides(x, y, 12)) { pos = { x, y }; break; }
    }
    verifie(pos !== null, `${s.kind} : position libre hors de portée pour Poulpette`);
    if (!pos) continue;
    const { ctx, p } = await ouvre(save("luxembourg", pos.x, pos.y), { god: true });
    const charges = await p.evaluate(() => performance.getEntriesByType("resource").map((r) => r.name.split("/").pop()));
    verifie(charges.includes(s.png), `${s.kind} : planche ${s.png} chargée`);
    const vues = [];
    for (let k = 0; k < 5; k++) {
      const buf = await p.screenshot();
      if (k === 0) writeFileSync(join(OUT, `lux_sprite_${s.kind}.png`), buf);
      vues.push({ ...compte(buf, s.teintes), ph: s.placeholder.length ? compte(buf, s.placeholder).n : 0 });
      await p.waitForTimeout(140);
    }
    verifie(vues.every((v) => v.n > 150), `${s.kind} : sprite dessiné (pixels de ses teintes : ${vues.map((v) => v.n).join("/")})`);
    verifie(vues.every((v) => v.ph === 0), `${s.kind} : plus de placeholder (${vues.map((v) => v.ph).join("/")} px de ses couleurs)`);
    verifie(new Set(vues.map((v) => v.h)).size > 1, `${s.kind} : sprite animé`);
    await ctx.close();
  }
}

await b.close();
verifie(erreurs.length === 0, `aucune erreur console/réseau (${erreurs.join(" | ")})`);
console.log(`${nOk} vérifications OK, ${echecs.length} échec(s)`);
if (echecs.length) process.exit(1);
