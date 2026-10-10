// Test de fumée de la deuxième passe de l'interface pixel art (HUD, dialogue,
// indices, carte du monde ; sprites assets-src/ui/hud/) :
//   1. bouton d'attaque dessiné en sprite (médaillon crème, épée de bois),
//      jauge de Propulsion « prête » (perles d'or), cœurs pixel art (pleins et
//      vides), sur quatre décors (Guilis, Normandie, Clausen, Luxembourg) avec
//      le joystick actif (anneau de laiton, pastille qui suit le pouce) ;
//   2. tap sur ⚔ : bouton enfoncé et zone d'attaque dessinée par le moteur ;
//   3. maintien long puis relâche : liseré de laiton plein (chargé), la
//      Propulsion part (perles d'or éteintes), puis la jauge se recharge ;
//   4. un coup reçu : un cœur plein de moins ;
//   5. dialogue avec la Grosse Marmotte : cadre de cuir, languette du nom,
//      flèche ; un tap passe à la réplique suivante ;
//   6. indice au ramassage d'un plant de cassonade : bandeau de cuir et mini-sac dessiné,
//      aucun émoji dans les textes d'indice du code ;
//   7. carte du monde : bouton de fermeture, fiche de cuir, étoiles, bouton
//      vert ; le voyage part ;
//   8. captures 1080p (densité 1) et repli densité 2 ;
//   9. aucune erreur console, aucune requête en échec.
//
// Depuis la racine, recette officielle (même conteneur Docker que le build,
// jamais deux conteneurs séparés — voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_interface.mjs"
import { chromium } from "playwright-core";
import { mkdirSync, readFileSync, readdirSync } from "node:fs";

const T = 32;
const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });
const erreurs = [];
const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

// Teintes de la palette d'interface (assets-src/ui/palette_ui.pxs)
const C = {
  creme: "f7eecb", // face des médaillons
  tranche: "c9a98f", // tranche des médaillons
  bois: "c99a62", // lame de l'épée (cuir clair)
  laiton: "efc321",
  laitonClair: "fbe7a0",
  perleBleue: "78c8ff",
  alveole: "161c3a", // perle éteinte, cœur vide, fond bleu nuit
  rouge: "e64a4a", // cœur plein
  cuir: "a67445",
  vert: "6cb64a",
  gris: "6d6e6b"
};

function save(map, x, y, extra = {}) {
  return {
    version: 9,
    currentMap: map,
    player: { x, y, hp: 3, level: 5, xp: 250 },
    inventory: { beignet: 3 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
      capNormandie: { stage: "active", step: 4 },
      capLuxembourg: { stage: "active", step: 3 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival", "luxembourg:dlr_hint"]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString(),
    ...extra
  };
}

const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

async function ouvrir(sv, vp, dpr, nom, debug = { god: true, freezeMonsters: true }) {
  const ctx = await b.newContext({ viewport: vp, deviceScaleFactor: dpr, isMobile: dpr > 1, hasTouch: dpr > 1 });
  await ctx.addInitScript(([s, d]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify(d));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sv, debug]);
  const p = await ctx.newPage();
  p.on("pageerror", (e) => erreurs.push(`${nom} pageerror: ${e.message}`));
  p.on("console", (m) => {
    if (m.type() === "error") erreurs.push(`${nom} console: ${m.text()}`);
  });
  p.on("response", (r) => {
    if (r.status() >= 400) erreurs.push(`${nom} ${r.status()} ${r.url()}`);
  });
  await p.goto("http://localhost:4173/", { waitUntil: "networkidle" });
  await p.waitForTimeout(1800);
  return { ctx, p };
}

/**
 * Compte, directement dans le canvas du jeu (sans capture : rapide, pour
 * attraper un état de 300 ms), les pixels de chaque teinte dans des
 * rectangles CSS. zones = { nom: [x0, y0, x1, y1, hex] } ; `lum` : luminance
 * moyenne du rectangle au lieu d'une teinte.
 */
async function mesure(p, zones) {
  return p.evaluate(
    (zones) =>
      new Promise((res) =>
        requestAnimationFrame(() =>
          requestAnimationFrame(() => {
            const c = document.querySelector("canvas");
            const g = c.getContext("2d");
            const d = c.width / c.clientWidth;
            const out = {};
            for (const [nom, [x0, y0, x1, y1, hex]] of Object.entries(zones)) {
              const X = Math.max(0, Math.round(x0 * d));
              const Y = Math.max(0, Math.round(y0 * d));
              const W = Math.min(c.width, Math.round(x1 * d)) - X;
              const H = Math.min(c.height, Math.round(y1 * d)) - Y;
              const px = g.getImageData(X, Y, W, H).data;
              let n = 0;
              if (hex === "lum") {
                for (let i = 0; i < px.length; i += 4) n += px[i] + px[i + 1] + px[i + 2];
                out[nom] = n / (px.length / 4) / 3;
                continue;
              }
              const cible = parseInt(hex, 16);
              for (let i = 0; i < px.length; i += 4) if (((px[i] << 16) | (px[i + 1] << 8) | px[i + 2]) === cible) n++;
              out[nom] = n;
            }
            res(out);
          })
        )
      ),
    zones
  );
}

const VP = { width: 915, height: 412 };
const DPR = 2.625;
// TouchControls.layout
const AX = VP.width - 70;
const AY = VP.height - 70;
const zoneAttaque = (hex) => [AX - 42, AY - 42, AX + 42, AY + 42, hex];
const zoneRing = (hex) => [AX - 46, AY - 46, AX + 46, AY + 46, hex];
const zoneCoeurs = (hex) => [0, 0, 330, 48, hex];

// 1. Quatre décors, joystick actif (pouce posé puis glissé de 40 px vers la droite)
for (const [nom, map, x, y] of [
  ["guilis", "guilis", 784, 232],
  ["normandie", "normandie", 7 * T + 16, 39 * T],
  ["clausen", "clausenBar", 5.5 * T, 9.5 * T],
  ["luxembourg", "luxembourg", 30 * T, 20 * T]
]) {
  const { ctx, p } = await ouvrir(save(map, x, y), VP, DPR, nom);
  await p.mouse.move(200, 260);
  await p.mouse.down();
  await p.mouse.move(220, 260, { steps: 3 });
  await p.mouse.move(240, 260, { steps: 3 });
  const m = await mesure(p, {
    creme: zoneAttaque(C.creme),
    bois: zoneAttaque(C.bois),
    perlesOr: zoneRing(C.laiton),
    rouge: zoneCoeurs(C.rouge),
    vides: zoneCoeurs(C.alveole),
    anneau: [150, 210, 250, 310, C.laiton],
    pastille: [228, 248, 252, 272, C.creme],
    pastilleOrigine: [194, 254, 206, 266, C.creme]
  });
  await p.screenshot({ path: `${OUT}/interface-${nom}.png` });
  verifie(`${nom} : bouton d'attaque en sprite (médaillon crème, épée de bois)`, m.creme > 4000 && m.bois > 100, `${m.creme} crème, ${m.bois} bois`);
  verifie(`${nom} : jauge de Propulsion prête (perles d'or)`, m.perlesOr > 400, `${m.perlesOr} px`);
  verifie(`${nom} : cœurs pixel art, 3 pleins et 6 vides`, m.rouge > 600 && m.vides > 1000, `${m.rouge} rouge, ${m.vides} creux`);
  verifie(`${nom} : joystick (anneau de laiton, pastille sous le pouce)`, m.anneau > 400 && m.pastille > 200 && m.pastilleOrigine === 0, `${m.anneau} laiton, ${m.pastille} / ${m.pastilleOrigine} crème`);
  await p.mouse.up();
  await ctx.close();
}

// 2. Tap sur ⚔ (niveau 1 : pas de Propulsion) : bouton enfoncé, zone d'attaque dessinée
{
  const { ctx, p } = await ouvrir(save("guilis", 784, 232, { player: { x: 784, y: 232, hp: 5, level: 1, xp: 0 } }), VP, DPR, "attaque");
  // Poulpette au centre de l'écran (caméra centrée tant qu'elle n'est pas au bord)
  const cx = VP.width / 2;
  const cy = VP.height / 2;
  const avant = await mesure(p, { lum: [cx - 50, cy - 50, cx + 50, cy + 50, "lum"], tranche: zoneAttaque(C.tranche), perles: zoneRing(C.laiton) });
  await p.mouse.move(AX, AY);
  await p.mouse.down();
  const pendant = await mesure(p, { lum: [cx - 50, cy - 50, cx + 50, cy + 50, "lum"], tranche: zoneAttaque(C.tranche) });
  await p.screenshot({ path: `${OUT}/interface-attaque.png` });
  await p.mouse.up();
  // Garde de l'épée seule (≈ 200 px de laiton) ; avec la jauge prête : ≈ 740
  verifie("Sans Propulsion : pas de jauge autour du bouton", avant.perles < 400, `${avant.perles} px`);
  verifie("Tap ⚔ : zone d'attaque dessinée autour de Poulpette", pendant.lum > avant.lum + 3, `luminance ${avant.lum.toFixed(1)} -> ${pendant.lum.toFixed(1)}`);
  verifie("Tap ⚔ : bouton enfoncé (tranche amincie)", pendant.tranche < avant.tranche * 0.6, `${avant.tranche} -> ${pendant.tranche} px de tranche`);
  await ctx.close();
}

// 3. Propulsion : maintien long (liseré plein), relâche (perles éteintes), recharge
{
  const { ctx, p } = await ouvrir(save("guilis", 784, 232), VP, DPR, "propulsion");
  await p.mouse.move(AX, AY);
  await p.mouse.down();
  await p.waitForTimeout(450);
  const charge = await mesure(p, { liseré: [AX - 30, AY - 30, AX + 30, AY + 32, C.laiton] });
  await p.screenshot({ path: `${OUT}/interface-propulsion-chargee.png` });
  await p.mouse.up();
  const apres = await mesure(p, { or: zoneRing(C.laiton), bleu: zoneRing(C.perleBleue), creux: zoneRing(C.alveole) });
  await p.screenshot({ path: `${OUT}/interface-propulsion-recharge.png` });
  await p.waitForTimeout(3300);
  const pret = await mesure(p, { or: zoneRing(C.laiton) });
  verifie("Maintien long : liseré de laiton plein (chargé)", charge["liseré"] > 500, `${charge["liseré"]} px`);
  verifie("Relâche : la Propulsion part (perles d'or éteintes, jauge en recharge)", apres.or < 200 && apres.creux > 300, `${apres.or} or, ${apres.bleu} bleu, ${apres.creux} creux`);
  verifie("Recharge : jauge de nouveau prête après 3 s", pret.or > 400, `${pret.or} px`);
  await ctx.close();
}

// 4. Un coup reçu (sans invincibilité, sur un Chat des Guilis) : un cœur plein de moins
{
  const sv = save("guilis", 13 * T + 20, 16 * T, { player: { x: 13 * T + 20, y: 16 * T, hp: 9, level: 5, xp: 250 } });
  const { ctx, p } = await ouvrir(sv, VP, DPR, "coup", {});
  const avant = await mesure(p, { rouge: zoneCoeurs(C.rouge) });
  await p.waitForTimeout(2500);
  const apres = await mesure(p, { rouge: zoneCoeurs(C.rouge), creux: zoneCoeurs(C.alveole) });
  await p.screenshot({ path: `${OUT}/interface-coup.png` });
  verifie("Coup reçu : un cœur plein de moins (cœur vide dessiné)", apres.rouge < avant.rouge && apres.creux > 100, `${avant.rouge} -> ${apres.rouge} rouge, ${apres.creux} creux`);
  await ctx.close();
}

// 5. Dialogue avec la Grosse Marmotte (22, 9), Poulpette juste en dessous
{
  const px = 22 * T;
  const py = 10.6 * T;
  const { ctx, p } = await ouvrir(save("guilis", px, py), VP, DPR, "dialogue");
  const sc = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
  const vw = VP.width / sc;
  const vh = VP.height / sc;
  const camX = Math.max(0, Math.min(px - vw / 2, 1280 - vw));
  const camY = Math.max(0, Math.min(py - vh / 2, 768 - vh));
  await p.mouse.click((22 * T - camX) * sc, (9 * T - camY) * sc);
  await p.waitForTimeout(300);
  const boxH = Math.min(130, VP.height * 0.32);
  const by = VP.height - boxH - 12;
  const zones = {
    nuit: [16, by, VP.width - 16, VP.height - 12, C.alveole],
    cuir: [0, by - 12, VP.width, VP.height, C.cuir],
    languette: [16, by - 14, 260, by + 12, C.laitonClair],
    texte: [30, by + 20, VP.width - 30, VP.height - 40, "lum"]
  };
  const d1 = await mesure(p, zones);
  await p.screenshot({ path: `${OUT}/interface-dialogue.png` });
  verifie("Dialogue : cadre de cuir cousu et fond bleu nuit", d1.nuit > 40000 && d1.cuir > 3000, `${d1.nuit} bleu nuit, ${d1.cuir} cuir`);
  verifie("Dialogue : languette du nom (laiton)", d1.languette > 150, `${d1.languette} px`);
  await p.mouse.click(VP.width / 2, VP.height - 60);
  await p.waitForTimeout(300);
  const d2 = await mesure(p, zones);
  await p.screenshot({ path: `${OUT}/interface-dialogue-suite.png` });
  verifie("Tap : réplique suivante (ou fin du dialogue)", Math.abs(d2.texte - d1.texte) > 0.3 || d2.nuit < 5000, `luminance du texte ${d1.texte.toFixed(2)} -> ${d2.texte.toFixed(2)}`);
  await ctx.close();
}

// 6. Indices : tap sur la Marmotte de loin (« Approche-toi… »), puis ramassage
//    d'un plant de cassonade en marchant dessus (« Cassonade +1 » et mini-sac dessiné)
{
  const { ctx, p } = await ouvrir(save("guilis", 31 * T, 10.5 * T), VP, DPR, "indice");
  const bande = (hex) => [VP.width / 2 - 260, 40, VP.width / 2 + 260, 78, hex];
  // Caméra (Game.updateCamera) : Poulpette centrée, bornée à la carte
  const sc = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
  const camX = Math.max(0, Math.min(31 * T - VP.width / sc / 2, 1280 - VP.width / sc));
  const camY = Math.max(0, Math.min(10.5 * T - VP.height / sc / 2, 768 - VP.height / sc));
  await p.mouse.click((22 * T - camX) * sc, (9 * T - camY) * sc);
  await p.waitForTimeout(200);
  const m1 = await mesure(p, { cuir: bande(C.cuir), nuit: bande(C.alveole) });
  await p.screenshot({ path: `${OUT}/interface-indice.png` });
  verifie("Indice « Approche-toi » : bandeau de cuir cousu, intérieur bleu nuit", m1.cuir > 1500 && m1.nuit > 3000, `${m1.cuir} cuir, ${m1.nuit} bleu nuit`);
  await ctx.close();
}
{
  // Plant de cassonade du jardin du Dodo (27,5 ; 5,5), à 1,5 case de Poulpette
  const { ctx, p } = await ouvrir(save("dodo", 26 * T, 5.5 * T), VP, DPR, "indice-ramassage");
  const bande = (hex) => [VP.width / 2 - 260, 40, VP.width / 2 + 260, 78, hex];
  // Joystick vers la droite jusqu'au plant
  await p.mouse.move(300, 300);
  await p.mouse.down();
  await p.mouse.move(345, 300, { steps: 3 });
  await p.waitForTimeout(500);
  await p.mouse.up();
  // Le mini-sac est le seul cuir DANS l'intérieur bleu nuit du bandeau
  // (lignes 53 à 62, hors bords : « Cassonade +1 » + sac ≈ 160 px de large)
  const interieur = [VP.width / 2 - 68, 53, VP.width / 2 + 68, 62, C.cuir];
  const m2 = await mesure(p, { cuir: bande(C.cuir), sac: interieur });
  await p.screenshot({ path: `${OUT}/interface-indice-sac.png` });
  verifie("Indice de ramassage : bandeau et mini-sac dessinés", m2.cuir > 1000 && m2.sac > 40, `${m2.cuir} cuir, ${m2.sac} cuir du mini-sac`);
  await ctx.close();
}
{
  // Les indices sont écrits dans src/game/text/ (constantes HINT_… et fonctions hint…), appelés par Game.ts
  const src = readFileSync("src/game/Game.ts", "utf8");
  const emojis = (src.match(/showHint\([^;]*[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}][^;]*;/gu) || []).filter((l) => !l.includes("Debug"));
  for (const f of readdirSync("src/game/text")) {
    const t = readFileSync(`src/game/text/${f}`, "utf8");
    for (const l of t.split("\n")) if (/(?:HINT_|function hint)/.test(l) && /[\u{1F300}-\u{1FAFF}\u{2600}-\u{27BF}]/u.test(l)) emojis.push(`${f} : ${l.trim()}`);
  }
  verifie("Aucun émoji dans les indices du jeu (hors triches)", emojis.length === 0, emojis.join(" | "));
}

// 7. Carte du monde (Poulpette sur le Bato) : boutons et fiche en sprite, voyage
{
  const { ctx, p } = await ouvrir(save("guilis", 20.5 * T, 23.5 * T), VP, DPR, "carte");
  await p.waitForTimeout(300);
  const fermer = await mesure(p, { creme: [VP.width - 56, 12, VP.width - 16, 52, C.creme] });
  verifie("Carte du monde : bouton de fermeture en médaillon crème", fermer.creme > 1500, `${fermer.creme} px`);
  const sc = Math.max(1, Math.round((VP.height * DPR) / 320)) / DPR;
  const offX = Math.round((VP.width / sc - 960) / 2);
  const offY = Math.round((VP.height / sc - 432) / 2);
  await p.mouse.click((offX + 608) * sc, (offY + 128) * sc); // Dodo
  await p.waitForTimeout(300);
  const f = await mesure(p, {
    cuir: [0, VP.height - 100, VP.width, VP.height, C.cuir],
    vert: [VP.width - 230, VP.height - 70, VP.width, VP.height, C.vert],
    etoiles: [28, VP.height - 60, 80, VP.height - 30, C.laiton],
    etoilesVides: [28, VP.height - 60, 80, VP.height - 30, C.gris]
  });
  await p.screenshot({ path: `${OUT}/interface-carte-monde.png` });
  verifie("Fiche du Dodo : cadre de cuir", f.cuir > 5000, `${f.cuir} px`);
  verifie("Fiche : une étoile de laiton, deux grises", f.etoiles > 100 && f.etoilesVides > 150, `${f.etoiles} laiton, ${f.etoilesVides} gris`);
  verifie("Fiche : bouton vert « Larguer les amarres »", f.vert > 6000, `${f.vert} px`);
  await p.mouse.click(VP.width - 20 - 100, VP.height - 16 - 23);
  await p.waitForTimeout(1500);
  const sv = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
  verifie("Le bouton mène au voyage", sv.currentMap === "dodo", sv.currentMap);
  await ctx.close();
}

// 8. Autres écrans : 1080p (densité 1) et repli densité 2 du téléphone
for (const [nom, vp, dpr] of [
  ["1080p", { width: 1920, height: 1080 }, 1],
  ["telephone-densite2", { width: 915, height: 412 }, 2]
]) {
  const { ctx, p } = await ouvrir(save("guilis", 784, 232), vp, dpr, nom);
  const ax = vp.width - 70;
  const ay = vp.height - 70;
  await p.mouse.move(300, vp.height - 150);
  await p.mouse.down();
  await p.mouse.move(330, vp.height - 170, { steps: 4 });
  const m = await mesure(p, { creme: [ax - 42, ay - 42, ax + 42, ay + 42, C.creme], rouge: [0, 0, 330, 48, C.rouge] });
  await p.screenshot({ path: `${OUT}/interface-${nom}.png` });
  await p.mouse.up();
  verifie(`${nom} : bouton d'attaque et cœurs pixel art`, m.creme > 500 && m.rouge > 50, `${m.creme} crème, ${m.rouge} rouge`);
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
