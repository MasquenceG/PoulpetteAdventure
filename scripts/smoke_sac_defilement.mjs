// Test de fumée du défilement des onglets Sac et Quêtes (InventoryPanel).
// En émulation téléphone (915×412, densité 2,625), petit écran (640×360,
// densité 2) et très bas (640×220), avec de VRAIS doigts (CDP
// Input.dispatchTouchEvent) et la molette :
//   1. Quêtes (sauvegarde complète, Luxembourg à l'étape 5) : barre de
//      défilement visible, pouce en haut ; un glissé fait défiler dans le bon
//      sens (le contenu suit le doigt), le pouce descend ; sans levée rapide
//      pas d'inertie ; un petit geste rapide file puis s'arrête ; bornes
//      strictes en bas (dernière ligne « Direction : DLR ? » atteignable,
//      rien dans le rappel de fermeture) et en haut (retour à l'identique) ;
//      la molette défile ; changer d'onglet remet à 0.
//   2. Sac : la barre n'existe que si ça déborde ; un glissé qui commence sur
//      la rangée du beignet ne consomme rien ; après un défilement, la zone de
//      tap suit la rangée (tap sur la rangée décalée = beignet consommé, tap
//      hors de la fenêtre = rien, tap sur le trou laissé = rien).
//   3. Très bas (640×220) : le Sac entier est atteignable (légendaires) ;
//      les quêtes aussi.
//   4. Aucune erreur console.
//
// Recette Docker (build + preview + Playwright dans le MÊME conteneur, voir
// CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_sac_defilement.mjs"
import { chromium } from "playwright-core";
import { mkdirSync } from "node:fs";
import { decodePng } from "./png.mjs";

const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });
const erreurs = [];
const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}

const CREME = 0xf7eecb; // pouce de la barre
const OR = 0xffd76a; // texte or (titres, indice « → »)

const QUETES_COMPLETES = {
  welcome: { stage: "done", kills: 3, shells: 3 },
  voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 },
  capNormandie: { stage: "active", step: 3 },
  capLuxembourg: { stage: "active", step: 5 }
};

function save(inventory, quests) {
  return {
    version: 9,
    currentMap: "guilis",
    player: { x: 784, y: 232, hp: 3, level: 5, xp: 250 },
    inventory,
    house: { level: 1 },
    quests,
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro", "dede:bus_unlocked"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "bus:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint", "normandie:arrival", "luxembourg:arrival"]
    },
    settings: { sound: false, vibration: false },
    savedAt: new Date().toISOString()
  };
}
const SAC_PLEIN = { beignet: 3, cassonade: 4, cle_appartement: 1, dst_math: 1, terrine: 1 };

const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

function geo(vp) {
  const pw = Math.min(460, vp.width - 60);
  const ph = Math.min(280, vp.height - 40);
  return { pw, ph, px: (vp.width - pw) / 2, py: (vp.height - ph) / 2, bx: vp.width - 46, by: 46, dpr: 1 };
}

/** Ouvre le jeu, le Sac et l'onglet demandé ; renvoie la page, les gestes et la géométrie. */
async function ouvrir(sv, vp, dpr, nom, onglet) {
  const ctx = await b.newContext({ viewport: vp, deviceScaleFactor: dpr, isMobile: true, hasTouch: true });
  await ctx.addInitScript(([s]) => {
    if (!sessionStorage.getItem("injecte")) {
      localStorage.setItem("poulpette_save", JSON.stringify(s));
      localStorage.setItem("poulpette_debug", JSON.stringify({ god: true, freezeMonsters: true }));
      sessionStorage.setItem("injecte", "1");
    }
  }, [sv]);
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
  const g = geo(vp);
  g.dpr = dpr;
  const cdp = await ctx.newCDPSession(p);
  const touch = (type, x, y) =>
    cdp.send("Input.dispatchTouchEvent", { type, touchPoints: type === "touchEnd" ? [] : [{ x, y, id: 1 }] });
  const A = {
    p,
    g,
    ctx,
    tap: async (x, y) => {
      await p.mouse.click(x, y);
      await p.waitForTimeout(250);
    },
    /** Glissé au doigt : `pas` déplacements de `dt` ms entre (x, y0) et (x, y1) ; `tenir` ms d'arrêt avant la levée. */
    glisse: async (x, y0, y1, { pas = 50, dt = 16, tenir = 0 } = {}) => {
      await touch("touchStart", x, y0);
      for (let i = 1; i <= pas; i++) {
        await touch("touchMove", x, y0 + ((y1 - y0) * i) / pas);
        if (dt) await p.waitForTimeout(dt);
      }
      if (tenir) await p.waitForTimeout(tenir);
      await touch("touchEnd");
    },
    molette: async (dy) => {
      await p.mouse.move(g.px + g.pw / 2, g.py + 120);
      await p.mouse.wheel(0, dy * dpr); // deltaY en pixels réels : dy px CSS
      await p.waitForTimeout(120);
    },
    shot: async (nomFichier) => decodePng(await p.screenshot({ path: nomFichier ? `${OUT}/${nomFichier}.png` : undefined })),
    // La sauvegarde ne part que Sac fermé (le jeu est en pause Sac ouvert) : fermer, lire, rouvrir
    stocks: async () => {
      await A.tap(g.bx, g.by);
      await p.waitForTimeout(400);
      const s = await p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "{}"));
      await A.tap(g.bx, g.by);
      return s;
    }
  };
  await A.tap(g.bx, g.by);
  const tabX = { sac: g.px + g.pw / 6, poulpette: g.px + g.pw / 2, quetes: g.px + (g.pw * 5) / 6 };
  A.onglet = async (o) => A.tap(tabX[o], g.py + 18);
  if (onglet !== "sac") await A.onglet(onglet);
  return A;
}

/** Empreinte de chaque rangée de pixels réels de la fenêtre de contenu (x, y en px CSS). */
function signature(img, dpr, x0, x1, y0, y1) {
  const ya = Math.round(y0 * dpr);
  const yb = Math.round(y1 * dpr);
  const xa = Math.round(x0 * dpr);
  const xb = Math.round(x1 * dpr);
  const sig = new Int32Array(yb - ya);
  for (let y = ya; y < yb; y++) {
    let h = 17;
    for (let x = xa; x < xb; x++) {
      const i = (y * img.width + x) * 4;
      h = (Math.imul(h, 31) + ((img.pixels[i] << 16) | (img.pixels[i + 1] << 8) | img.pixels[i + 2])) | 0;
    }
    sig[y - ya] = h;
  }
  return sig;
}
const zone = (g) => [g.px + 20, g.px + g.pw - 30, g.py + 43, g.py + g.ph - 30];
const sigDe = (img, g) => signature(img, g.dpr, ...zone(g));

/** Décalage vertical (px réels) du contenu entre deux signatures : d < 0 = le contenu est monté. */
function decale(a, c, maxD) {
  const freq = new Map();
  for (const h of a) freq.set(h, (freq.get(h) ?? 0) + 1);
  let fond = 0;
  let nf = -1;
  for (const [h, n] of freq) if (n > nf) [fond, nf] = [h, n];
  let best = { d: 0, n: -1 };
  for (let d = -maxD; d <= maxD; d++) {
    let n = 0;
    for (let i = 0; i < a.length; i++) {
      if (a[i] === fond) continue;
      const j = i + d;
      if (j >= 0 && j < c.length && c[j] === a[i]) n++;
    }
    if (n > best.n || (n === best.n && Math.abs(d) < Math.abs(best.d))) best = { d, n };
  }
  return best;
}
const identiques = (a, c) => a.length === c.length && a.every((h, i) => h === c[i]);

/** Pouce de la barre (rectangle crème contre le bord droit) : { top, bot, n } en px CSS, ou null. */
function pouce(img, g) {
  const dpr = g.dpr;
  let top = Infinity;
  let bot = -1;
  let n = 0;
  for (let y = Math.round((g.py + 40) * dpr); y < Math.round((g.py + g.ph - 26) * dpr); y++) {
    for (let x = Math.round((g.px + g.pw - 20) * dpr); x < Math.round((g.px + g.pw - 2) * dpr); x++) {
      const i = (y * img.width + x) * 4;
      if (((img.pixels[i] << 16) | (img.pixels[i + 1] << 8) | img.pixels[i + 2]) === CREME) {
        n++;
        if (y < top) top = y;
        if (y > bot) bot = y;
      }
    }
  }
  return n >= 30 ? { top: top / dpr, bot: (bot + 1) / dpr, n } : null;
}

/** Pixels d'une couleur exacte dans un rectangle CSS. */
function compte(img, dpr, rgb, x0, y0, x1, y1) {
  let n = 0;
  for (let y = Math.max(0, Math.round(y0 * dpr)); y < Math.min(img.height, Math.round(y1 * dpr)); y++) {
    for (let x = Math.max(0, Math.round(x0 * dpr)); x < Math.min(img.width, Math.round(x1 * dpr)); x++) {
      const i = (y * img.width + x) * 4;
      if (((img.pixels[i] << 16) | (img.pixels[i + 1] << 8) | img.pixels[i + 2]) === rgb) n++;
    }
  }
  return n;
}

const cssDe = (d, dpr) => d / dpr;

// ------------------------------------------------------------------ 1. Quêtes
for (const [nom, vp, dpr] of [
  ["telephone", { width: 915, height: 412 }, 2.625],
  ["petit-ecran", { width: 640, height: 360 }, 2]
]) {
  const A = await ouvrir(save(SAC_PLEIN, QUETES_COMPLETES), vp, dpr, `quetes-${nom}`, "quetes");
  const { g } = A;
  const fx = g.px + 140;
  const yMil = g.py + 150;

  let img0 = await A.shot(`defil-quetes-${nom}-haut`);
  const sig0 = sigDe(img0, g);
  const p0 = pouce(img0, g);
  verifie(`Quêtes ${nom} : barre de défilement visible, pouce en haut`, p0 !== null && p0.top < g.py + 60, JSON.stringify(p0));

  // Glissé lent (le doigt s'arrête avant la levée : pas d'inertie), 100 px vers le haut
  await A.glisse(fx, yMil, yMil - 100, { pas: 50, dt: 16, tenir: 150 });
  await A.p.waitForTimeout(150);
  const img1 = await A.shot(`defil-quetes-${nom}-milieu`);
  const sig1 = sigDe(img1, g);
  const d1 = decale(sig0, sig1, Math.round(160 * dpr));
  const css1 = cssDe(d1.d, dpr);
  verifie(`Quêtes ${nom} : glissé vers le haut = contenu vers le haut, suit le doigt`, d1.n > 15 && css1 < -80 && css1 > -100, `${css1.toFixed(1)} px CSS (${d1.n} rangées)`);
  const p1 = pouce(img1, g);
  verifie(`Quêtes ${nom} : le pouce descend`, p1 !== null && p0 !== null && p1.top > p0.top + 5, `${p0?.top} -> ${p1?.top}`);
  await A.p.waitForTimeout(700);
  const sig1b = sigDe(await A.shot(), g);
  verifie(`Quêtes ${nom} : pas d'inertie quand le doigt s'est arrêté avant la levée`, identiques(sig1, sig1b));

  // Petit geste rapide (levée immédiate) : 48 px de doigt dont 12 de zone morte (le glissé ne
  // suit le doigt qu'après 12 px : 36 px de contenu), puis le contenu continue et s'amortit
  await A.molette(-500); // retour en haut (la molette remonte aussi)
  const sigPre = sigDe(await A.shot(), g);
  await A.glisse(fx, yMil, yMil - 48, { pas: 4, dt: 16 });
  await A.p.waitForTimeout(1500);
  const sigB = sigDe(await A.shot(), g);
  await A.p.waitForTimeout(600);
  const imgC = await A.shot(`defil-quetes-${nom}-apres-inertie`);
  const sigC = sigDe(imgC, g);
  const dPre = decale(sigPre, sigB, Math.round(200 * dpr));
  const dBC = decale(sigB, sigC, Math.round(20 * dpr));
  verifie(`Quêtes ${nom} : l'inertie continue après la levée (bien plus que les 36 px suivis au doigt)`, dPre.d < 0 && cssDe(-dPre.d, dpr) > 56, `${cssDe(dPre.d, dpr).toFixed(1)} px CSS au total`);
  verifie(`Quêtes ${nom} : puis s'amortit et s'arrête`, dBC.d === 0 && identiques(sigB, sigC));

  // Borne du bas : plusieurs coups de pouce, puis un de plus (sans effet)
  for (let i = 0; i < 4; i++) await A.glisse(fx, g.py + 200, g.py + 70, { pas: 6, dt: 16 });
  await A.p.waitForTimeout(2200);
  const imgBas = await A.shot(`defil-quetes-${nom}-bas`);
  const sigBas = sigDe(imgBas, g);
  await A.glisse(fx, g.py + 200, g.py + 70, { pas: 6, dt: 16 });
  await A.p.waitForTimeout(1500);
  const sigBas2 = sigDe(await A.shot(), g);
  verifie(`Quêtes ${nom} : borne du bas (un coup de plus ne bouge rien)`, identiques(sigBas, sigBas2));
  const pBas = pouce(imgBas, g);
  verifie(`Quêtes ${nom} : pouce en bas de la barre`, pBas !== null && pBas.bot > g.py + g.ph - 60, JSON.stringify(pBas));
  const orBas = compte(imgBas, dpr, OR, g.px + 20, g.py + g.ph - 75, g.px + g.pw - 30, g.py + g.ph - 28);
  const orRappel = compte(imgBas, dpr, OR, g.px + 20, g.py + g.ph - 26, g.px + g.pw - 20, g.py + g.ph - 8);
  verifie(`Quêtes ${nom} : dernière ligne (« Direction : DLR ? ») atteignable, rien dans le rappel`, orBas > 100 && orRappel === 0, `${orBas} px or dans la fenêtre, ${orRappel} dans le rappel`);

  // Retour en haut : identique à l'ouverture
  for (let i = 0; i < 4; i++) await A.glisse(fx, g.py + 70, g.py + 200, { pas: 6, dt: 16 });
  await A.p.waitForTimeout(2200);
  const imgHaut = await A.shot();
  verifie(`Quêtes ${nom} : borne du haut (retour à l'identique)`, identiques(sig0, sigDe(imgHaut, g)));

  // Molette : 60 px
  await A.molette(60);
  const sigW = sigDe(await A.shot(), g);
  const dW = decale(sig0, sigW, Math.round(100 * dpr));
  verifie(`Quêtes ${nom} : la molette défile`, dW.n > 15 && cssDe(dW.d, dpr) < -57 && cssDe(dW.d, dpr) > -63, `${cssDe(dW.d, dpr).toFixed(1)} px CSS`);

  // Changement d'onglet : remise à 0
  await A.onglet("sac");
  await A.onglet("quetes");
  const sigR = sigDe(await A.shot(), g);
  verifie(`Quêtes ${nom} : changer d'onglet remet le défilement à 0`, identiques(sig0, sigR));
  // Poulpette (contenu fixe) : capture pour vérifier qu'il tient sur ce format
  await A.onglet("poulpette");
  await A.shot(`defil-poulpette-${nom}`);
  await A.ctx.close();
}

// ------------------------------------------------------------------ 2. Sac (téléphone)
{
  const vp = { width: 915, height: 412 };
  const dpr = 2.625;
  // Sac qui ne déborde pas : pas de barre
  {
    const A = await ouvrir(save({ beignet: 3, cassonade: 2 }, QUETES_COMPLETES), vp, dpr, "sac-court", "sac");
    const img = await A.shot("defil-sac-court");
    verifie("Sac court : pas de barre de défilement", pouce(img, A.g) === null);
    await A.ctx.close();
  }
  {
    // Quêtes courtes : pas de barre non plus
    const A = await ouvrir(save(SAC_PLEIN, { ...QUETES_COMPLETES, capNormandie: { stage: "none", step: 0 }, capLuxembourg: { stage: "none", step: 0 } }), vp, dpr, "quetes-courtes", "quetes");
    const img = await A.shot("defil-quetes-courtes");
    verifie("Quêtes courtes : pas de barre de défilement", pouce(img, A.g) === null);
    await A.ctx.close();
  }

  // Glissé qui commence sur la rangée du beignet : rien n'est consommé
  {
    const A = await ouvrir(save(SAC_PLEIN, QUETES_COMPLETES), vp, dpr, "sac-glisse", "sac");
    const { g } = A;
    const img0 = await A.shot("defil-sac-haut");
    const p0 = pouce(img0, g);
    verifie("Sac : barre de défilement visible (le Sac plein déborde)", p0 !== null, JSON.stringify(p0));
    const sig0 = sigDe(img0, g);
    await A.glisse(g.px + 140, g.py + 70, g.py + 40, { pas: 30, dt: 16, tenir: 150 });
    await A.p.waitForTimeout(300);
    const img1 = await A.shot("defil-sac-glisse");
    const st = await A.stocks();
    const d = decale(sig0, sigDe(img1, g), Math.round(60 * dpr));
    verifie("Sac : un glissé qui commence sur la rangée du beignet ne consomme rien", (st.inventory?.beignet ?? 3) === 3 && st.player?.hp === 3, `beignet ${st.inventory?.beignet}, PV ${st.player?.hp}`);
    verifie("Sac : ...mais fait défiler", d.n > 15 && cssDe(d.d, dpr) < -15, `${cssDe(d.d, dpr).toFixed(1)} px CSS`);
    // Un tap franc juste après (le contenu est décalé) : le tap suit la rangée
    await A.ctx.close();
  }

  // Zones de tap qui suivent le défilement
  {
    const A = await ouvrir(save(SAC_PLEIN, QUETES_COMPLETES), vp, dpr, "sac-tap", "sac");
    const { g } = A;
    const p0 = pouce(await A.shot(), g);
    await A.molette(20); // rangée du beignet : moitié haute sortie de la fenêtre
    await A.shot("defil-sac-20");
    // Tap franc sur la colonne de la barre de défilement, en face de la rangée du beignet : rien
    await A.tap(g.px + g.pw - 12, g.py + 50);
    let st0 = await A.stocks();
    verifie("Sac : un tap franc sur la barre de défilement ne consomme pas la rangée voisine", (st0.inventory?.beignet ?? 3) === 3 && st0.player?.hp === 3, `beignet ${st0.inventory?.beignet}, PV ${st0.player?.hp}`);
    // 39 px sous le haut du panneau : sur la rangée décalée mais au-dessus de la fenêtre (séparateur)
    await A.tap(g.px + 140, g.py + 39);
    let st = await A.stocks();
    verifie("Sac : un tap hors de la fenêtre de contenu ne consomme rien", (st.inventory?.beignet ?? 3) === 3, `beignet ${st.inventory?.beignet}`);
    // 50 px sous le haut du panneau : partie visible de la rangée du beignet (avant décalage, ce point n'était sur aucune rangée)
    await A.tap(g.px + 140, g.py + 50);
    st = await A.stocks();
    verifie("Sac : après défilement, tap sur la rangée décalée = beignet consommé", st.inventory?.beignet === 2 && st.player?.hp > 3, `beignet ${st.inventory?.beignet}, PV ${st.player?.hp}`);
    // Jusqu'en bas : la rangée sous le doigt est maintenant celle d'un objet non consommable
    await A.molette(500);
    const imgBas = await A.shot("defil-sac-bas");
    const pBas = pouce(imgBas, g);
    verifie("Sac : pouce en bas de la barre", pBas !== null && pBas.bot > g.py + g.ph - 60, JSON.stringify(pBas));
    const orBas = compte(imgBas, dpr, OR, g.px + 20, g.py + 41, g.px + g.pw - 30, g.py + g.ph - 28);
    verifie("Sac : la section « Objets légendaires » est atteignable", orBas > 100, `${orBas} px or`);
    await A.tap(g.px + 140, g.py + 60);
    st = await A.stocks();
    verifie("Sac : tap au même endroit en bas de liste = autre rangée, beignet intact", st.inventory?.beignet === 2 && st.inventory?.cassonade === 4, `beignet ${st.inventory?.beignet}, cassonade ${st.inventory?.cassonade}`);
    // Poulpette n'a pas de barre ; revenir au Sac remet à 0
    await A.onglet("poulpette");
    const imgP = await A.shot("defil-poulpette");
    verifie("Poulpette : pas de barre de défilement", pouce(imgP, g) === null);
    await A.onglet("sac");
    const imgR = await A.shot();
    verifie("Sac : changer d'onglet remet le défilement à 0", pouce(imgR, g)?.top === p0.top, JSON.stringify(pouce(imgR, g)));
    await A.ctx.close();
  }
}

// ------------------------------------------------------------------ 3. Très bas (640×220) : tout est atteignable
{
  const vp = { width: 640, height: 220 };
  const dpr = 2;
  const A = await ouvrir(save(SAC_PLEIN, QUETES_COMPLETES), vp, dpr, "tres-bas", "sac");
  const { g } = A;
  const haut = await A.shot("defil-tres-bas-sac-haut");
  const orHaut = compte(haut, dpr, OR, g.px + 20, g.py + 41, g.px + g.pw - 30, g.py + g.ph - 28);
  await A.molette(1000);
  const bas = await A.shot("defil-tres-bas-sac-bas");
  // Tout en bas, les trois rangées légendaires (DST, Terrine, Veste) remplissent
  // la fenêtre et l'en-tête est juste au-dessus : on remonte un peu pour le voir.
  await A.molette(-50);
  const milieu = await A.shot("defil-tres-bas-sac-milieu");
  const orMilieu = compte(milieu, dpr, OR, g.px + 20, g.py + 41, g.px + g.pw - 30, g.py + g.ph - 28);
  await A.molette(1000);
  verifie("Très bas : le Sac est atteignable (en-tête « Objets légendaires » invisible en haut, atteint en défilant)", orHaut === 0 && orMilieu > 100, `${orHaut} -> ${orMilieu} px or`);
  const ph = pouce(haut, g);
  const pb = pouce(bas, g);
  verifie("Très bas : pouce plus court (contenu plus grand que la fenêtre) et qui descend", ph !== null && pb !== null && ph.bot - ph.top < 90 && pb.top > ph.top + 20, `${JSON.stringify(ph)} -> ${JSON.stringify(pb)}`);
  await A.onglet("quetes");
  await A.molette(2000);
  const q = await A.shot("defil-tres-bas-quetes-bas");
  const orQ = compte(q, dpr, OR, g.px + 20, g.py + 41, g.px + g.pw - 30, g.py + g.ph - 28);
  verifie("Très bas : la dernière ligne des quêtes est atteignable", orQ > 100, `${orQ} px or`);
  await A.ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
