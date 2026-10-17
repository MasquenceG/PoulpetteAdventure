// Test de fumée de l'écran titre (src/game/ui/TitleScreen.ts) :
//   1. sans sauvegarde : l'écran s'affiche avec `?titre` (« Jouer », logo de repli,
//      version, fond de nuit, Poulpette), RIEN n'est écrit pendant 4 s, aucune
//      requête réseau de plus, aucun AudioContext ; le premier tap crée l'audio ;
//      « Jouer » lance un fondu puis la partie, qui sauvegarde ensuite ;
//   2. avec sauvegarde : « Continuer » + « Nouvelle partie », aucune écriture
//      pendant le titre, la sauvegarde reste intacte ; « Nouvelle partie » demande
//      confirmation (un tap ne supprime rien, la confirmation s'éteint seule ou
//      si on tape ailleurs) ; « Continuer » reprend au bon endroit, Poulpette se
//      déplace au joystick ;
//   3. confirmation à deux taps : la sauvegarde est vraiment effacée, partie neuve
//      (niveau 1, Sac vide), sans repasser par le titre ;
//   4. navigateur automatisé sans `?titre` : titre sauté (compatibilité des autres
//      tests) ; réglage /debug « Toujours affiché » : titre affiché quand même ;
//   5. chemin SPRITE : de fausses planches ui_titre_* (servies par le test seul)
//      sont posées en « cover » à échelle entière (bandes de 1 pixel = 3 pixels
//      réels), logo à ses dimensions exactes, plus de logo de repli, étoiles ;
//      5 bis : les VRAIES planches livrées (ciel, lune, fenêtre de la cabane,
//      logo or, étoiles) ; la partie 1 retire les ui_titre_* du registre pour
//      garder le contrôle du chemin placeholder ;
//   6. autres écrans : 1080p (densité 1) et repli densité 2 ;
//   7. aucune erreur console, aucun message AudioContext/vibrate.
//
// Depuis la racine (une seule invocation Docker, voir CLAUDE.md) :
//   docker run --rm -v "${PWD}:/app" -v "${PWD}\scripts\shots:/out" -e SHOTS_DIR=/out -w /app mcr.microsoft.com/playwright:v1.48.0-jammy sh -c "npm install --silent --no-save playwright-core@1.48.0 >/dev/null 2>&1; npm run build >/tmp/b.log 2>&1 || cat /tmp/b.log; npx vite preview --port 4173 --host 127.0.0.1 >/tmp/v.log 2>&1 & sleep 6; node scripts/smoke_ecran_titre.mjs"
import { chromium } from "playwright-core";
import { mkdirSync } from "node:fs";
import { deflateSync } from "node:zlib";
import { decodePng } from "./png.mjs";

const OUT = process.env.SHOTS_DIR || "/tmp/shots";
mkdirSync(OUT, { recursive: true });
const BASE = "http://127.0.0.1:4173";
const erreurs = [];
const resultats = [];
function verifie(nom, ok, detail) {
  resultats.push(`${ok ? "OK" : "ECHEC"} ${nom}${detail ? " — " + detail : ""}`);
  if (!ok) process.exitCode = 1;
}
const attendre = (ms) => new Promise((r) => setTimeout(r, ms));

// ------------------------------------------------------------ PNG factices
const CRC = new Uint32Array(256).map((_, n) => {
  let c = n;
  for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
  return c >>> 0;
});
function crc32(buf) {
  let c = 0xffffffff;
  for (const x of buf) c = CRC[(c ^ x) & 255] ^ (c >>> 8);
  return (c ^ 0xffffffff) >>> 0;
}
function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  const td = Buffer.concat([Buffer.from(type, "ascii"), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(td));
  return Buffer.concat([len, td, crc]);
}
/** PNG RGBA de w×h ; `colorAt(x, y)` renvoie [r, g, b, a]. */
function png(w, h, colorAt) {
  const raw = Buffer.alloc((w * 4 + 1) * h);
  for (let y = 0; y < h; y++) {
    raw[y * (w * 4 + 1)] = 0;
    for (let x = 0; x < w; x++) {
      const c = colorAt(x, y);
      raw.set(c, y * (w * 4 + 1) + 1 + x * 4);
    }
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(w, 0);
  ihdr.writeUInt32BE(h, 4);
  ihdr[8] = 8;
  ihdr[9] = 6;
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", ihdr),
    chunk("IDAT", deflateSync(raw)),
    chunk("IEND", Buffer.alloc(0))
  ]);
}
const BANDE_A = [255, 0, 255, 255]; // magenta
const BANDE_B = [170, 0, 170, 255]; // magenta sombre
const FAUX = {
  "ui_titre_fond.png": png(896, 416, (x) => (x % 2 ? BANDE_A : BANDE_B)),
  "ui_titre_logo.png": png(320, 112, () => [0, 255, 255, 255]), // cyan
  "ui_titre_etoile.png": png(28, 7, () => [255, 255, 0, 255]) // 4 images 7×7, jaune
};

// ------------------------------------------------------------------ outils
const b = await chromium.launch(process.env.PW_CHROMIUM_PATH ? { executablePath: process.env.PW_CHROMIUM_PATH } : {});

/** Instruments posés AVANT le jeu : textes dessinés, AudioContext créés, écritures de sauvegarde. */
function instruments() {
  window.__t = [];
  window.__ac = 0;
  window.__saves = [];
  window.__vibrate = 0;
  const ft = CanvasRenderingContext2D.prototype.fillText;
  CanvasRenderingContext2D.prototype.fillText = function (s, x, y, w) {
    window.__t.push({ s: String(s), x, y });
    return ft.call(this, s, x, y, w);
  };
  const AC = window.AudioContext;
  window.AudioContext = class extends AC {
    constructor(...a) {
      super(...a);
      window.__ac++;
    }
  };
  const si = Storage.prototype.setItem;
  Storage.prototype.setItem = function (k, v) {
    if (k === "poulpette_save") window.__saves.push(performance.now());
    return si.call(this, k, v);
  };
  const vib = navigator.vibrate;
  navigator.vibrate = function (...a) {
    window.__vibrate++;
    return vib ? vib.apply(this, a) : false;
  };
}

function sauvegarde(extra = {}) {
  return {
    version: 9,
    currentMap: "guilis",
    player: { x: 784, y: 232, hp: 3, level: 5, xp: 250 },
    inventory: { beignet: 3, cassonade: 4, dst_math: 1 },
    house: { level: 1 },
    quests: {
      welcome: { stage: "done", kills: 3, shells: 3 },
      voyage: { stage: "done", step: 4, gloutonets: 0, cassonade: 0 }
    },
    nodesTaken: {},
    spawnsKilled: {},
    flags: {
      talkedTo: ["marmotte", "chouette", "chouette_intro"],
      seenSkillToast: true,
      boatUnlocked: true,
      seen: ["boat:depart", "map:guilis", "map:dodo", "map:maison", "marmotte:photo_hint"]
    },
    settings: { sound: true, vibration: true },
    savedAt: new Date().toISOString(),
    ...extra
  };
}

async function ouvrir({ save = null, debug = { god: true, freezeMonsters: true }, url = "/?titre", vp = { width: 915, height: 412 }, dpr = 2.625, faux = false, sansTitre = false, nom = "t" }) {
  const ctx = await b.newContext({
    viewport: vp,
    deviceScaleFactor: dpr,
    isMobile: dpr > 1,
    hasTouch: dpr > 1,
    serviceWorkers: "block"
  });
  await ctx.addInitScript(instruments);
  await ctx.addInitScript(
    ([s, d]) => {
      if (!sessionStorage.getItem("injecte")) {
        if (s) localStorage.setItem("poulpette_save", JSON.stringify(s));
        if (d) localStorage.setItem("poulpette_debug", JSON.stringify(d));
        sessionStorage.setItem("injecte", "1");
        window.__saves.length = 0; // l'injection n'est pas une écriture du jeu
      }
    },
    [save, debug]
  );
  const p = await ctx.newPage();
  p.requetes = [];
  p.on("pageerror", (e) => erreurs.push(`${nom} pageerror: ${e.message}`));
  p.on("console", (m) => {
    if (m.type() === "error") erreurs.push(`${nom} console: ${m.text()}`);
    if (/AudioContext|vibrate/i.test(m.text())) erreurs.push(`${nom} message audio/vibrate: ${m.text()}`);
  });
  p.on("response", (r) => {
    if (r.status() >= 400) erreurs.push(`${nom} ${r.status()} ${r.url()}`);
  });
  p.on("request", (r) => p.requetes.push(r.url()));
  if (sansTitre) {
    // planches ui_titre_* livrées : on les retire du registre pour tester le chemin placeholder
    await p.route("**/assets/assets.json", async (route) => {
      const res = await route.fetch();
      const json = await res.json();
      for (const f of Object.keys(json.assets)) if (f.startsWith("ui_titre_")) delete json.assets[f];
      await route.fulfill({ response: res, json });
    });
  }
  if (faux) {
    await p.route("**/assets/assets.json", async (route) => {
      const res = await route.fetch();
      const json = await res.json();
      for (const f of Object.keys(FAUX)) json.assets[f] = { note: "faux sprite du test" };
      await route.fulfill({ response: res, json });
    });
    for (const [f, buf] of Object.entries(FAUX)) {
      await p.route(`**/assets/${f}`, (route) => route.fulfill({ status: 200, contentType: "image/png", body: buf }));
    }
  }
  await p.goto(BASE + url, { waitUntil: "networkidle" });
  await attendre(1200);
  return { ctx, p };
}

/** Textes dessinés depuis le dernier appel (vide la liste). */
async function textes(p) {
  await p.evaluate(() => {
    window.__t = [];
  });
  await attendre(200);
  const brut = await p.evaluate(() => window.__t);
  const parS = new Map();
  for (const t of brut) parS.set(t.s, t);
  return [...parS.values()];
}
const dernier = (liste, s) => [...liste].reverse().find((t) => t.s === s);
const compteSaves = (p) => p.evaluate(() => window.__saves.length);
const lireSave = (p) => p.evaluate(() => JSON.parse(localStorage.getItem("poulpette_save") || "null"));
const shot = async (p, nom) => decodePng(await p.screenshot({ path: `${OUT}/${nom}.png` }));
async function tapeSur(p, t) {
  await p.mouse.click(t.x, t.y - 5);
  await attendre(250);
}
function compte(img, pred, x0 = 0, y0 = 0, x1 = img.width, y1 = img.height) {
  let n = 0;
  for (let y = y0; y < y1; y++) {
    for (let x = x0; x < x1; x++) {
      const i = (y * img.width + x) * 4;
      if (pred(img.pixels[i], img.pixels[i + 1], img.pixels[i + 2])) n++;
    }
  }
  return n;
}
const px = (img, x, y) => {
  const i = (y * img.width + x) * 4;
  return [img.pixels[i], img.pixels[i + 1], img.pixels[i + 2]];
};
/** Glisse le doigt vers la droite (joystick dynamique) pendant `ms`. */
async function glisse(p, ms) {
  await p.mouse.move(300, 300);
  await p.mouse.down();
  await p.mouse.move(380, 300, { steps: 6 });
  await attendre(ms);
  await p.mouse.up();
}

const VP = { width: 915, height: 412 };
const DPR = 2.625;
const VERSION = /^\d+\.\d+\.\d+/;

// ============ 1. Sans sauvegarde : « Jouer », gel complet, audio au premier tap
{
  const { ctx, p } = await ouvrir({ save: null, nom: "neuf", sansTitre: true });
  const t0 = await textes(p);
  verifie("sans sauvegarde : « Jouer » affiché", !!dernier(t0, "Jouer"), t0.map((t) => t.s).join(" | "));
  verifie("sans sauvegarde : ni « Continuer » ni « Nouvelle partie »", !dernier(t0, "Continuer") && !dernier(t0, "Nouvelle partie"));
  verifie("logo de repli (texte du jeu) affiché", !!dernier(t0, "PoulpetteAdventure"));
  verifie("version affichée en bas", !!t0.find((t) => VERSION.test(t.s) && t.y > VP.height - 20));
  const img = await shot(p, "titre-neuf");
  verifie("fond de nuit en haut, mer plus bas", img.width === Math.round(VP.width * DPR) && px(img, 40, 10)[2] > px(img, 40, 10)[0] + 8 && px(img, 40, 10)[0] < 40, `${px(img, 40, 10)}`);
  const clair = compte(img, (r, g, bl) => r > 225 && g > 225 && bl > 225, Math.round(img.width * 0.4), Math.round(img.height * 0.4), Math.round(img.width * 0.6), Math.round(img.height * 0.78));
  verifie("Poulpette dessinée au centre", clair > 1500, `${clair} px clairs`);
  const vert = compte(img, (r, g, bl) => g > r + 25 && g > bl + 25, Math.round(300 * DPR), Math.round(320 * DPR), Math.round(620 * DPR), Math.round(380 * DPR));
  verifie("bouton vert dessiné", vert > 4000, `${vert} px verts`);

  const n0 = p.requetes.length;
  await attendre(4000);
  verifie("titre : aucune requête réseau de plus", p.requetes.length === n0, `${p.requetes.length - n0} nouvelles`);
  verifie("titre : aucune écriture de sauvegarde", (await compteSaves(p)) === 0);
  verifie("titre : pas de sauvegarde créée", (await lireSave(p)) === null);
  verifie("titre : aucun AudioContext avant le premier geste", (await p.evaluate(() => window.__ac)) === 0);

  await p.mouse.click(30, 200); // geste dans le vide : débloque l'audio, ne démarre pas
  await attendre(400);
  verifie("premier tap : l'audio est créé", (await p.evaluate(() => window.__ac)) === 1);
  const t1 = await textes(p);
  verifie("tap dans le vide : on reste sur le titre", !!dernier(t1, "Jouer"));

  const tTap = Date.now();
  await tapeSur(p, dernier(t1, "Jouer"));
  await attendre(1500);
  const t2 = await textes(p);
  verifie("« Jouer » : le titre disparaît (fondu puis partie)", !dernier(t2, "Jouer") && !dernier(t2, "PoulpetteAdventure"));
  verifie("la partie dessine son HUD (version de jeu)", !!t2.find((t) => VERSION.test(t.s)));
  await attendre(6500);
  const nSaves = await compteSaves(p);
  verifie("la partie sauvegarde après le démarrage", nSaves >= 1 && !!(await lireSave(p)), `${nSaves} écritures en ${Math.round((Date.now() - tTap) / 100) / 10} s`);
  await ctx.close();
}

// ============ 2. Avec sauvegarde : « Continuer », confirmation, reprise
{
  const sv = sauvegarde();
  const { ctx, p } = await ouvrir({ save: sv, nom: "partie" });
  const brut = await p.evaluate(() => localStorage.getItem("poulpette_save"));
  const t0 = await textes(p);
  verifie("avec sauvegarde : « Continuer » et « Nouvelle partie »", !!dernier(t0, "Continuer") && !!dernier(t0, "Nouvelle partie") && !dernier(t0, "Jouer"), t0.map((t) => t.s).join(" | "));
  await shot(p, "titre-partie");
  await attendre(6500);
  verifie("titre : aucune écriture pendant 6,5 s (autosave 5 s)", (await compteSaves(p)) === 0);
  verifie("titre : la sauvegarde est intacte à l'octet près", (await p.evaluate(() => localStorage.getItem("poulpette_save"))) === brut);

  // un tap : confirmation seulement, rien d'effacé
  let ts = await textes(p);
  await tapeSur(p, dernier(ts, "Nouvelle partie"));
  ts = await textes(p);
  verifie("1er tap : le bouton demande confirmation", !!dernier(ts, "Effacer la partie ? Touche encore") && !dernier(ts, "Nouvelle partie"));
  await shot(p, "titre-confirmation");
  verifie("1er tap : rien n'est supprimé", (await p.evaluate(() => localStorage.getItem("poulpette_save"))) === brut);
  // tap ailleurs : retour à la normale
  await p.mouse.click(30, 200);
  await attendre(300);
  ts = await textes(p);
  verifie("tap ailleurs : confirmation annulée", !!dernier(ts, "Nouvelle partie") && !dernier(ts, "Effacer la partie ? Touche encore"));
  // sans suite : s'éteint seule
  await tapeSur(p, dernier(ts, "Nouvelle partie"));
  await attendre(4600);
  ts = await textes(p);
  verifie("confirmation sans suite : s'éteint après ~4 s", !!dernier(ts, "Nouvelle partie") && !dernier(ts, "Effacer la partie ? Touche encore"));
  verifie("toujours rien de supprimé", (await p.evaluate(() => localStorage.getItem("poulpette_save"))) === brut);

  // double tap rapide : ne supprime rien (le second tap, trop tôt, est ignoré)
  const bn = dernier(ts, "Nouvelle partie");
  await p.mouse.click(bn.x, bn.y - 5);
  await p.mouse.click(bn.x, bn.y - 5);
  await attendre(300);
  ts = await textes(p);
  verifie("double tap rapide : la page n'a pas rechargé, rien n'est supprimé, confirmation toujours armée", (await p.evaluate(() => localStorage.getItem("poulpette_save"))) === brut && !!dernier(ts, "Effacer la partie ? Touche encore") && !!dernier(ts, "Continuer"));
  await attendre(4600);
  ts = await textes(p);
  verifie("après un double tap : extinction automatique, sauvegarde intacte", !!dernier(ts, "Nouvelle partie") && (await p.evaluate(() => localStorage.getItem("poulpette_save"))) === brut);
  // Continuer : reprise au même endroit
  const tTap = Date.now();
  await tapeSur(p, dernier(ts, "Continuer"));
  await attendre(1500);
  const t2 = await textes(p);
  verifie("« Continuer » : la partie démarre", !dernier(t2, "Continuer") && !!t2.find((t) => VERSION.test(t.s)));
  verifie("aucune écriture avant le démarrage", (await compteSaves(p)) === 0);
  await attendre(5200);
  const s0 = await lireSave(p);
  verifie("première autosave dans les 7 s après « Continuer »", (await compteSaves(p)) >= 1 && s0 && s0.player.level === 5, `${Math.round((Date.now() - tTap) / 100) / 10} s`);
  verifie("reprise : Poulpette au point sauvegardé, Sac conservé", Math.abs(s0.player.x - 784) < 3 && Math.abs(s0.player.y - 232) < 3 && s0.inventory.dst_math === 1, `${s0.player.x},${s0.player.y}`);
  await glisse(p, 1300);
  await attendre(5500);
  const s1 = await lireSave(p);
  verifie("démarrage normal : Poulpette se déplace au joystick", s1.player.x > s0.player.x + 20, `${Math.round(s0.player.x)} -> ${Math.round(s1.player.x)}`);
  await ctx.close();
}

// ============ 3. Confirmation à deux taps : la sauvegarde est vraiment effacée
{
  const { ctx, p } = await ouvrir({ save: sauvegarde(), nom: "effacer" });
  let ts = await textes(p);
  await tapeSur(p, dernier(ts, "Nouvelle partie"));
  ts = await textes(p);
  await attendre(800); // un second tap trop rapide serait ignoré (0,6 s)
  const nav = p.waitForNavigation({ timeout: 8000 }).catch(() => null);
  await tapeSur(p, dernier(ts, "Effacer la partie ? Touche encore"));
  const navigue = await nav;
  verifie("2e tap : la page repart à neuf", !!navigue);
  await p.waitForLoadState("networkidle");
  await attendre(1500);
  const tn = await textes(p);
  verifie("partie neuve : pas de retour au titre", !dernier(tn, "Jouer") && !dernier(tn, "Continuer") && !!tn.find((t) => VERSION.test(t.s)));
  await attendre(6500);
  const sn = await lireSave(p);
  verifie("partie neuve : niveau 1, Sac sans objet légendaire, SAVE_VERSION courante", sn && sn.player.level === 1 && !sn.inventory.dst_math && sn.version >= 14, JSON.stringify(sn && { v: sn.version, lvl: sn.player.level, inv: sn.inventory }));
  await ctx.close();
}

// ============ 4. Automatisation : titre sauté sans `?titre`, réglage /debug
{
  const { ctx, p } = await ouvrir({ save: sauvegarde(), url: "/", nom: "auto" });
  const t = await textes(p);
  verifie("navigateur automatisé sans ?titre : titre sauté", !dernier(t, "Continuer") && !!t.find((x) => VERSION.test(x.s)));
  await ctx.close();
}
{
  const { ctx, p } = await ouvrir({ save: sauvegarde(), url: "/", debug: { titre: "force" }, nom: "force" });
  const t = await textes(p);
  verifie("réglage /debug « Toujours affiché » : titre même sous automatisation", !!dernier(t, "Continuer"));
  await ctx.close();
}

// ============ 5. Chemin sprite : fausses planches ui_titre_*
{
  const { ctx, p } = await ouvrir({ save: null, faux: true, nom: "sprites" });
  const t = await textes(p);
  verifie("sprites livrés : plus de logo de repli en texte", !dernier(t, "PoulpetteAdventure") && !!dernier(t, "Jouer"));
  const img = await shot(p, "titre-sprites");
  // logo cyan : 320×112 pixels d'interface × 3 = 960×336 pixels réels
  const cyan = compte(img, (r, g, bl) => r === 0 && g === 255 && bl === 255);
  verifie("logo sprite : 960×336 pixels réels exactement (échelle entière)", cyan === 960 * 336, `${cyan}`);
  // à 2 pixels du bord : le canvas (2402×1082) est réduit de 0,1 pixel par le navigateur (915×2,625), le dernier pixel se mélange au fond de page
  const coins = [px(img, 2, 2), px(img, img.width - 3, 2), px(img, 2, img.height - 3), px(img, img.width - 3, img.height - 3)];
  verifie("fond sprite : coins couverts (cover)", coins.every(([r, g, bl]) => g === 0 && r >= 170 && bl >= 170), coins.join(" / "));
  // bandes de 1 pixel du fond = 3 pixels réels : toutes les séquences intérieures font 3
  const y = 1;
  const estBande = (c) => c[1] === 0 && c[2] === c[0] && (c[0] === 255 || c[0] === 170);
  const runs = [];
  let debut = 0;
  for (let x = 1; x <= img.width; x++) {
    if (x === img.width || px(img, x, y).join() !== px(img, debut, y).join()) {
      runs.push({ len: x - debut, bande: estBande(px(img, debut, y)) });
      debut = x;
    }
  }
  const verifies = runs.slice(1, -1).filter((r, i) => r.bande && runs[i].bande && runs[i + 2].bande);
  verifie("fond sprite : pixels réguliers (tous les pixels du fond = 3 pixels réels)", verifies.length > 100 && verifies.every((r) => r.len === 3), `${verifies.length} bandes contrôlées`);
  const jaune = compte(img, (r, g, bl) => r === 255 && g === 255 && bl === 0);
  verifie("étoiles qui scintillent (planche livrée)", jaune > 0, `${jaune} px jaunes`);
  await ctx.close();
}

// ============ 5 bis. Chemin sprite : vraies planches livrées (assets-src/ui/titre/)
{
  const { ctx, p } = await ouvrir({ save: null, nom: "vrais-sprites" });
  const t = await textes(p);
  verifie("vraies planches : plus de logo de repli en texte", !dernier(t, "PoulpetteAdventure") && !!dernier(t, "Jouer"));
  const img = await shot(p, "titre-vrais-sprites");
  // repère du fond (k = 3, cover m = 1) : pixel réel = 3 × pixel du fond - (143, 83) ; centre du bloc = +1
  const reel = (bx, by) => px(img, bx * 3 - 143 + 1, by * 3 - 83 + 1);
  const ciel = reel(48, 28);
  verifie("fond peint : ciel bleu nuit en haut à gauche", ciel[2] > ciel[0] + 8 && ciel[0] < 40, `${ciel}`);
  const lune = reel(776, 66);
  verifie("fond peint : lune crème à (780,70)", lune[0] > 200 && lune[1] > 190 && lune[2] > 140, `${lune}`);
  const fenetre = reel(232, 174);
  verifie("fond peint : fenêtre allumée de la cabane (#ffd76a)", fenetre.join() === "255,215,106", `${fenetre}`);
  const or = compte(img, (r, g, bl) => r === 255 && g === 215 && bl === 106, 0, 0, img.width, Math.round(img.height * 0.4));
  verifie("logo peint : lettres or #ffd76a en haut de l'écran", or > 20000, `${or} px`);
  const etoiles = compte(img, (r, g, bl) => (r === 255 && g === 246 && bl === 216) || (r === 185 && g === 196 && bl === 238));
  verifie("étoiles qui scintillent (planche livrée)", etoiles > 0, `${etoiles} px`);
  await ctx.close();
}

// ============ 6. Autres écrans : 1080p densité 1, repli densité 2, étroit
for (const [nom, vp, dpr] of [
  ["1080p", { width: 1920, height: 1080 }, 1],
  ["densite2", { width: 915, height: 412 }, 2],
  ["etroit", { width: 640, height: 360 }, 2]
]) {
  const { ctx, p } = await ouvrir({ save: sauvegarde(), vp, dpr, nom });
  const t = await textes(p);
  verifie(`${nom} : titre affiché avec ses deux boutons`, !!dernier(t, "Continuer") && !!dernier(t, "Nouvelle partie"));
  const hb = dernier(t, "Continuer");
  const hn = dernier(t, "Nouvelle partie");
  verifie(`${nom} : boutons dans l'écran`, hb.x > 0 && hn.x < vp.width && hb.y < vp.height && hn.y < vp.height, `Continuer ${Math.round(hb.x)},${Math.round(hb.y)} Nouvelle ${Math.round(hn.x)},${Math.round(hn.y)}`);
  await shot(p, `titre-${nom}`);
  await ctx.close();
}

for (const r of resultats) console.log(r);
console.log("ERREURS :", erreurs.length ? erreurs.join(" | ") : "aucune");
if (erreurs.length) process.exitCode = 1;
await b.close();
