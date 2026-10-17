// Contrôle statique des textes du jeu (aucun navigateur, aucune dépendance) :
//
//   1. src/game/text/ : aucune réplique ne dépasse 120 caractères (les phrases
//      déjà plus longues au moment du rangement par carte sont listées dans
//      LONGUES_CONNUES : elles sont signalées en avertissement, pas en erreur ;
//      toute NOUVELLE phrase trop longue fait échouer le contrôle) ;
//   2. hors de src/game/text/ (et hors de la page /debug, un outil de
//      développement) : aucune phrase de jeu ne doit traîner dans le code.
//      Heuristique : on repère les chaînes passées à `dialogue.show(...)`,
//      `showHint(...)`, `addFloatingText(...)`, les chaînes des propriétés
//      `text`/`title`/`name`/`info`/`label`/`description` qui commencent par une
//      majuscule suivie de minuscules, et toute chaîne de 4 mots ou plus.
//      Sont tolérés : les libellés de repère des décors « placeholder » (appels
//      `fillText`/`strokeText`/`drawOutlinedLabel`), les messages d'erreur
//      (`Error`, `console.*`), les textes de la page /debug et les chaînes
//      techniques (polices, couleurs, chemins, identifiants).
//
// Lancer depuis la racine du dépôt (aucun runtime n'est installé sur la
// machine : tout passe par Docker, une seule ligne) :
//   docker run --rm -v "${PWD}:/app" -w /app node:20-slim node scripts/verif_textes.mjs
// Code de sortie 0 si tout est bon, 1 sinon. Le contrôle lit les sources
// (src/), il n'a donc pas besoin du build.
import { existsSync, readdirSync, readFileSync, statSync } from "node:fs";
import { dirname, join, relative, resolve, sep } from "node:path";
import { fileURLToPath } from "node:url";

const racine = resolve(dirname(fileURLToPath(import.meta.url)), "..");
const SRC = join(racine, "src");
const DOSSIER_TEXTES = join(SRC, "game", "text");
const DOSSIER_DEBUG = join(SRC, "debug");
// Partitions de la musique : des suites de notes, pas des phrases du jeu
const DOSSIER_AUDIO = join(SRC, "game", "audio");
const LIMITE = 120;

/**
 * Phrases déjà plus longues que LIMITE au moment du rangement par carte (elles
 * viennent des premiers jets et s'affichent correctement : la boîte de dialogue
 * coupe les lignes toute seule). On les reconnaît à leur début. Les raccourcir
 * est bienvenu ; en ajouter ici ne l'est pas.
 */
const LONGUES_CONNUES = [
  "Un grand jeune homme aux cheveux foncés lève", // normandie.ts, GEOFFREY_INTRO
  "Un tableau blanc plein de formules", // dlr.ts, LABO_PROP_TEXT.tableau
  "Christof éclate de rire.", // dlr.ts, CHRISTOF_INTRO
  "Anaelle, c'est chatChoux !", // dlr.ts, CHRISTOF_TURN_IN
  "« Poulpette ?! Ça alors ! Je reviens tout juste de DLR" // luxembourg.ts, PETIT_CHOUPISSON_INTRO (retouché et validé par l'utilisateur le 17/10/2026)
];

// --- petit analyseur lexical : chaînes, modèles ${…}, commentaires, parenthèses ---
/**
 * Renvoie les littéraux de chaîne d'un fichier TypeScript, hors commentaires :
 * { valeur, ligne, appel (identifiant avant la parenthèse ouverte la plus
 * proche), cle (identifiant avant « : » juste avant la chaîne), importe }.
 * Dans un modèle, `${…}` est remplacé par « ${} » dans `valeur`.
 */
function chaines(src) {
  const out = [];
  const n = src.length;
  let i = 0;
  let ligne = 1;
  const pile = []; // identifiants avant chaque « ( » ouvrante
  let dernierMot = "";
  let avantDernierSigne = "";
  let dernierSigne = "";
  let vientDImport = false;

  function avance() {
    if (src[i] === "\n") ligne++;
    i++;
  }
  function lisModele(appel) {
    const debut = ligne;
    avance(); // `
    let valeur = "";
    while (i < n && src[i] !== "`") {
      if (src[i] === "\\") { valeur += src[i] + (src[i + 1] ?? ""); avance(); avance(); continue; }
      if (src[i] === "$" && src[i + 1] === "{") {
        avance(); avance();
        let prof = 1;
        valeur += "${}";
        while (i < n && prof > 0) {
          const c = src[i];
          if (c === "{") { prof++; avance(); }
          else if (c === "}") { prof--; avance(); }
          else if (c === '"' || c === "'") lisChaine(c, appel);
          else if (c === "`") lisModele(appel);
          else avance();
        }
        continue;
      }
      valeur += src[i];
      avance();
    }
    avance(); // `
    out.push({ valeur, ligne: debut, appel, cle: dernierSigne === ":" ? dernierMot : "", importe: false });
  }
  function lisChaine(q, appel) {
    const debut = ligne;
    avance();
    let valeur = "";
    while (i < n && src[i] !== q) {
      if (src[i] === "\\") { valeur += src[i] + (src[i + 1] ?? ""); avance(); avance(); continue; }
      if (src[i] === "\n") break;
      valeur += src[i];
      avance();
    }
    avance();
    out.push({ valeur, ligne: debut, appel, cle: dernierSigne === ":" ? dernierMot : "", importe: vientDImport });
  }

  while (i < n) {
    const c = src[i];
    if (c === "/" && src[i + 1] === "/") { while (i < n && src[i] !== "\n") i++; continue; }
    if (c === "/" && src[i + 1] === "*") { avance(); avance(); while (i < n && !(src[i] === "*" && src[i + 1] === "/")) avance(); avance(); avance(); continue; }
    const appel = pile.length ? pile[pile.length - 1] : "";
    if (c === '"' || c === "'") { lisChaine(c, appel); vientDImport = false; continue; }
    if (c === "`") { lisModele(appel); continue; }
    if (/[A-Za-z_$]/.test(c)) {
      let j = i;
      while (j < n && /[\w$]/.test(src[j])) j++;
      const mot = src.slice(i, j);
      dernierMot = mot;
      if (mot === "from") vientDImport = true;
      i = j;
      continue;
    }
    if (c === "(") pile.push(dernierMot);
    else if (c === ")") pile.pop();
    if (c !== " " && c !== "\n" && c !== "\r" && c !== "\t") { avantDernierSigne = dernierSigne; dernierSigne = c; }
    if (c === ";") vientDImport = false;
    avance();
  }
  void avantDernierSigne;
  return out;
}

function fichiersTs(dossier, sortie = []) {
  if (!existsSync(dossier)) return sortie;
  for (const nom of readdirSync(dossier)) {
    const p = join(dossier, nom);
    if (statSync(p).isDirectory()) fichiersTs(p, sortie);
    else if (p.endsWith(".ts")) sortie.push(p);
  }
  return sortie;
}

const erreurs = [];
const avertissements = [];
const rel = (p) => relative(racine, p).split(sep).join("/");

// --- 1. dossier des textes : longueur des répliques ---------------------------
let nbTextes = 0;
for (const f of fichiersTs(DOSSIER_TEXTES)) {
  for (const s of chaines(readFileSync(f, "utf8"))) {
    if (s.importe) continue; // chemin d'import
    if (!/[A-Za-zÀ-ÿ]/.test(s.valeur)) continue;
    nbTextes++;
    const longueur = [...s.valeur].length;
    if (longueur <= LIMITE) continue;
    const connue = LONGUES_CONNUES.some((d) => s.valeur.startsWith(d));
    const msg = `${rel(f)}:${s.ligne} : ${longueur} caractères (> ${LIMITE}) : « ${s.valeur.slice(0, 60)}… »`;
    (connue ? avertissements : erreurs).push(msg);
  }
}

// --- 2. hors du dossier des textes : aucune phrase de jeu ---------------------
const APPELS_TEXTE = new Set(["show", "showHint", "addFloatingText"]);
const APPELS_TOLERES = new Set(["fillText", "strokeText", "drawOutlinedLabel", "measureText", "Error", "warn", "error", "log", "info", "debug", "getItem", "setItem", "removeItem", "querySelector", "querySelectorAll", "getElementById", "createElement", "addEventListener", "removeEventListener", "includes", "startsWith", "endsWith", "indexOf", "has", "add", "delete", "get", "set", "createLinearGradient", "addColorStop", "matchMedia", "postMessage", "fetch", "require", "import", "resolve", "join"]);
const CLES_TEXTE = new Set(["text", "title", "name", "info", "label", "description", "message", "speaker"]);
const TECHNIQUE = /(?:\d+px|monospace|sans-serif|rgba?\(|hsla?\(|^#[0-9a-f]{3,8}$|^[\w./:-]+\.(?:png|json|ts|js|html|webmanifest)$|^https?:|^\/|^data:|^\d|^[a-z0-9_:.\-/]+$|\{\}|^\s*$)/i;
const MAJUSCULE_MINUSCULE = /^[A-ZÀ-ÖØ-Þ][a-zà-ÿ]/;
let nbTolerees = 0;
for (const f of fichiersTs(SRC)) {
  if (f.startsWith(DOSSIER_TEXTES + sep) || f.startsWith(DOSSIER_DEBUG + sep) || f.startsWith(DOSSIER_AUDIO + sep)) continue;
  const source = readFileSync(f, "utf8");
  const lignes = source.split("\n");
  for (const s of chaines(source)) {
    if (s.importe) continue;
    const v = s.valeur;
    if (!/[A-Za-zÀ-ÿ]/.test(v)) continue;
    // Marqueur explicite sur la ligne : « // texte-technique » (outil de développement)
    if (lignes[s.ligne - 1]?.includes("texte-technique")) continue;
    const mots = v.trim().split(/\s+/).length;
    const technique = TECHNIQUE.test(v) && !v.includes(" ");
    const policeOuCouleur = /(?:\d+px|monospace|rgba?\(|hsla?\()/.test(v);
    if (policeOuCouleur) continue;
    // outils de développement : triches, FPS, 🛠
    if (/🛠/u.test(v)) continue;
    if (s.appel && APPELS_TOLERES.has(s.appel)) { if (mots >= 1) nbTolerees++; continue; }
    const surAppelTexte = APPELS_TEXTE.has(s.appel) && (MAJUSCULE_MINUSCULE.test(v) || mots >= 2);
    const surCleTexte = CLES_TEXTE.has(s.cle) && MAJUSCULE_MINUSCULE.test(v) && v.length >= 4;
    const longuePhrase = mots >= 4 && !technique;
    if (surAppelTexte || surCleTexte || longuePhrase) {
      erreurs.push(`${rel(f)}:${s.ligne} : texte de jeu dans le code (à déplacer dans src/game/text/) : « ${v.slice(0, 70)} »`);
    }
  }
}

// --- bilan ---------------------------------------------------------------------
console.log(`verif_textes : ${nbTextes} textes lus dans src/game/text/, ${nbTolerees} libellés de repère tolérés dans le code.`);
for (const a of avertissements) console.log(`AVERTISSEMENT (phrase longue connue) ${a}`);
for (const e of erreurs) console.log(`ERREUR ${e}`);
if (erreurs.length) {
  console.log(`ECHEC : ${erreurs.length} problème(s).`);
  process.exit(1);
}
console.log(`OK : aucune phrase de jeu hors de src/game/text/, aucune nouvelle réplique de plus de ${LIMITE} caractères.`);
