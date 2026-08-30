/**
 * Valide les sprites livrés dans public/assets/ contre la liste de courses
 * (assets-manifest.json) et le registre de provenance (public/assets/assets.json).
 *
 *   npm run assets:check
 *   npm run assets:check -- --batch poulpette-marche
 *   npm run assets:check -- --strict     (échoue aussi sur les assets manquants)
 *
 * Conçu pour la boucle de production locale : on génère un sprite, on lance
 * cette commande, elle dit immédiatement ce qui ne va pas et comment le corriger.
 */
import { readFileSync, existsSync } from "node:fs";
import { join } from "node:path";
import { decodePng, PngError } from "./png.mjs";

const ASSETS_DIR = "public/assets";
const MANIFEST = "assets-manifest.json";
const REGISTRY = join(ASSETS_DIR, "assets.json");

const args = process.argv.slice(2);
const strict = args.includes("--strict");
const batchFilter = args.includes("--batch") ? args[args.indexOf("--batch") + 1] : null;

/** Seuil de pixels semi-transparents toléré (anti-aliasing résiduel). */
const MAX_SEMI_TRANSPARENT_RATIO = 0.02;

const problems = [];
const warnings = [];
const missing = [];
let checked = 0;

const fail = (file, message, fix) => problems.push({ file, message, fix });
const warn = (file, message, fix) => warnings.push({ file, message, fix });

// ------------------------------------------------------------------ chargement

if (!existsSync(MANIFEST)) {
  console.error(`✗ ${MANIFEST} introuvable — c'est la liste de courses, elle est obligatoire.`);
  process.exit(1);
}
const manifest = JSON.parse(readFileSync(MANIFEST, "utf8"));
const registry = existsSync(REGISTRY) ? JSON.parse(readFileSync(REGISTRY, "utf8")) : { assets: {} };
const provenance = registry.assets ?? {};

const batches = manifest.batches.filter((b) => !batchFilter || b.id === batchFilter);
if (batchFilter && batches.length === 0) {
  console.error(`✗ Lot « ${batchFilter} » inconnu. Lots disponibles : ${manifest.batches.map((b) => b.id).join(", ")}`);
  process.exit(1);
}

// ------------------------------------------------------------------ vérifications

/** Compte les couleurs distinctes (canaux RGB des pixels opaques). */
function analyze(pixels) {
  const colors = new Set();
  let transparent = 0;
  let semiTransparent = 0;
  let opaque = 0;
  for (let p = 0; p < pixels.length; p += 4) {
    const a = pixels[p + 3];
    if (a === 0) {
      transparent++;
      continue;
    }
    if (a < 255) semiTransparent++;
    else opaque++;
    colors.add((pixels[p] << 16) | (pixels[p + 1] << 8) | pixels[p + 2]);
  }
  return { colors, transparent, semiTransparent, opaque };
}

function checkItem(item, batch) {
  const path = join(ASSETS_DIR, item.file);
  if (!existsSync(path)) {
    missing.push({ file: item.file, batch: batch.id });
    return;
  }
  checked++;

  let png;
  try {
    png = decodePng(readFileSync(path));
  } catch (e) {
    fail(item.file, e instanceof PngError ? e.message : String(e), "régénérer le sprite");
    return;
  }

  // Dimensions : une planche horizontale de `frames` images de taille fixe
  const frames = item.frames ?? 1;
  const expectedW = frames * item.frameWidth;
  const expectedH = item.frameHeight;
  if (png.width !== expectedW || png.height !== expectedH) {
    fail(
      item.file,
      `dimensions ${png.width}×${png.height}, attendu ${expectedW}×${expectedH} (${frames} frame(s) de ${item.frameWidth}×${item.frameHeight})`,
      frames > 1
        ? "assembler les frames avec « pixel.ps1 sheet », qui refuse les tailles inégales"
        : "vérifier qu'on n'a pas mis --no-trim sur un sujet à détourer"
    );
    return;
  }

  const { colors, transparent, semiTransparent, opaque } = analyze(png.pixels);
  const total = png.width * png.height;

  // Sprite vide
  if (opaque + semiTransparent === 0) {
    fail(item.file, "sprite entièrement transparent", "baisser --bg-tol (60 à 75) : la détection de fond a mangé le sujet");
    return;
  }

  // Transparence attendue ou non
  if (item.transparent === false) {
    if (transparent > 0) {
      fail(item.file, `${transparent} pixel(s) transparent(s) sur une tuile pleine`, "régénérer avec --background none --no-trim");
    }
  } else {
    if (transparent === 0) {
      fail(item.file, "aucun pixel transparent : le fond n'a pas été détouré", "monter --bg-tol (110 à 140)");
    } else if (transparent / total > 0.94) {
      warn(item.file, `sujet minuscule (${Math.round((1 - transparent / total) * 100)} % de la case occupée)`, "vérifier qu'on n'a pas mis --no-trim");
    }
  }

  // Anti-aliasing résiduel : le moteur rend en imageSmoothingEnabled = false
  if (semiTransparent / total > MAX_SEMI_TRANSPARENT_RATIO) {
    fail(
      item.file,
      `${semiTransparent} pixels semi-transparents (${((semiTransparent / total) * 100).toFixed(1)} %) : bords lissés`,
      "monter --opaque-cut (0.5 à 0.6)"
    );
  }

  // Discipline de palette
  const maxColors = item.maxColors ?? manifest.defaults?.maxColors ?? 24;
  if (colors.size > maxColors) {
    fail(item.file, `${colors.size} couleurs, maximum ${maxColors}`, `repixel --colors ${maxColors} --merge 12`);
  } else if (colors.size <= 2 && item.transparent !== false) {
    warn(item.file, `seulement ${colors.size} couleur(s) : rendu probablement plat`, "repixel --colors 16 --merge 8");
  }

  // Conformité à la palette verrouillée du projet
  const locked = registry.palette?.colors;
  if (Array.isArray(locked) && locked.length > 0) {
    const allowed = new Set(locked.map((c) => parseInt(c.replace("#", ""), 16)));
    const strays = [...colors].filter((c) => !allowed.has(c));
    if (strays.length > 0) {
      fail(
        item.file,
        `${strays.length} couleur(s) hors palette verrouillée (ex. #${strays[0].toString(16).padStart(6, "0")})`,
        "vérifier que la palette était bien verrouillée au moment de la génération"
      );
    }
  }

  // Provenance : sans elle, le sprite n'est pas reproductible
  const prov = provenance[item.file];
  if (!prov) {
    fail(item.file, "absent de public/assets/assets.json", "ajouter l'entrée de provenance (asset_ids, prompt, seed)");
  } else {
    if (prov.seed === undefined || prov.seed === null) {
      fail(item.file, "provenance sans graine", "renseigner « seed »");
    }
    if (!prov.prompt) {
      fail(item.file, "provenance sans prompt", "renseigner « prompt »");
    }
    if (Array.isArray(prov.asset_ids) && frames > 1 && prov.asset_ids.length !== frames) {
      warn(item.file, `${prov.asset_ids.length} asset_ids pour ${frames} frames`, "lister un identifiant par frame, dans l'ordre");
    }
  }
}

for (const batch of batches) {
  for (const item of batch.items) checkItem(item, batch);
}

// ------------------------------------------------------------------ rapport

const bold = (s) => `\x1b[1m${s}\x1b[0m`;
const red = (s) => `\x1b[31m${s}\x1b[0m`;
const green = (s) => `\x1b[32m${s}\x1b[0m`;
const yellow = (s) => `\x1b[33m${s}\x1b[0m`;
const dim = (s) => `\x1b[2m${s}\x1b[0m`;

console.log("");
console.log(bold(`Vérification des sprites${batchFilter ? ` — lot « ${batchFilter} »` : ""}`));
console.log("");

if (problems.length > 0) {
  console.log(red(bold(`✗ ${problems.length} problème(s)`)));
  for (const p of problems) {
    console.log(`  ${red("✗")} ${bold(p.file)} — ${p.message}`);
    console.log(`      ${dim("→ " + p.fix)}`);
  }
  console.log("");
}

if (warnings.length > 0) {
  console.log(yellow(bold(`⚠ ${warnings.length} avertissement(s)`)));
  for (const w of warnings) {
    console.log(`  ${yellow("⚠")} ${bold(w.file)} — ${w.message}`);
    console.log(`      ${dim("→ " + w.fix)}`);
  }
  console.log("");
}

if (missing.length > 0) {
  const byBatch = new Map();
  for (const m of missing) {
    if (!byBatch.has(m.batch)) byBatch.set(m.batch, []);
    byBatch.get(m.batch).push(m.file);
  }
  console.log(bold(`Reste à produire (${missing.length})`));
  for (const [batchId, files] of byBatch) {
    const batch = manifest.batches.find((b) => b.id === batchId);
    console.log(`  ${dim("•")} ${bold(batch.title)} ${dim(`(${batchId})`)}`);
    console.log(`      ${dim(files.join(", "))}`);
  }
  console.log("");
}

if (checked > 0 && problems.length === 0) {
  console.log(green(bold(`✓ ${checked} sprite(s) conforme(s)`)));
  console.log("");
}

const failed = problems.length > 0 || (strict && missing.length > 0);
if (failed) {
  console.log(red("Corrige les points ci-dessus, puis relance la vérification."));
  process.exit(1);
}
if (checked === 0) {
  console.log(dim("Aucun sprite livré pour l'instant — c'est normal en Alpha."));
}
process.exit(0);
