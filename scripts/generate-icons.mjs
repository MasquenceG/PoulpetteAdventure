/**
 * Génère les icônes PWA placeholder (Poulpette : cercle blanc sur fond bleu nuit)
 * sans dépendance : PNG écrit à la main (zlib + CRC), pixels dessinés en mémoire.
 * Usage : node scripts/generate-icons.mjs
 */
import { deflateSync } from "node:zlib";
import { writeFileSync, mkdirSync } from "node:fs";

function crc32(buf) {
  let c;
  const table = [];
  for (let n = 0; n < 256; n++) {
    c = n;
    for (let k = 0; k < 8; k++) c = c & 1 ? 0xedb88320 ^ (c >>> 1) : c >>> 1;
    table[n] = c >>> 0;
  }
  let crc = 0xffffffff;
  for (const b of buf) crc = table[(crc ^ b) & 0xff] ^ (crc >>> 8);
  return (crc ^ 0xffffffff) >>> 0;
}

function chunk(type, data) {
  const len = Buffer.alloc(4);
  len.writeUInt32BE(data.length);
  const body = Buffer.concat([Buffer.from(type, "ascii"), data]);
  const crc = Buffer.alloc(4);
  crc.writeUInt32BE(crc32(body));
  return Buffer.concat([len, body, crc]);
}

function makePng(size) {
  // Dessin en mémoire : fond bleu nuit, cercle blanc (Poulpette), deux yeux
  const px = Buffer.alloc(size * size * 4);
  const cx = size / 2;
  const cy = size / 2;
  const bodyR = size * 0.34;
  const setPx = (x, y, r, g, b) => {
    const i = (y * size + x) * 4;
    px[i] = r;
    px[i + 1] = g;
    px[i + 2] = b;
    px[i + 3] = 255;
  };
  for (let y = 0; y < size; y++) {
    for (let x = 0; x < size; x++) {
      setPx(x, y, 26, 43, 69); // #1a2b45
      const d = Math.hypot(x - cx, y - cy * 0.95);
      if (d < bodyR) setPx(x, y, 255, 255, 255);
      // Tentacules : petites bosses sous le corps
      for (let t = 0; t < 4; t++) {
        const tx = cx + (t - 1.5) * bodyR * 0.55;
        const ty = cy * 0.95 + bodyR * 0.95;
        if (Math.hypot(x - tx, y - ty) < bodyR * 0.22) setPx(x, y, 255, 255, 255);
      }
      // Yeux
      const eyeR = size * 0.045;
      if (
        Math.hypot(x - (cx - bodyR * 0.35), y - cy * 0.9) < eyeR ||
        Math.hypot(x - (cx + bodyR * 0.35), y - cy * 0.9) < eyeR
      ) {
        setPx(x, y, 51, 51, 102);
      }
    }
  }
  // Lignes PNG avec octet de filtre 0
  const raw = Buffer.alloc(size * (size * 4 + 1));
  for (let y = 0; y < size; y++) {
    raw[y * (size * 4 + 1)] = 0;
    px.copy(raw, y * (size * 4 + 1) + 1, y * size * 4, (y + 1) * size * 4);
  }
  const ihdr = Buffer.alloc(13);
  ihdr.writeUInt32BE(size, 0);
  ihdr.writeUInt32BE(size, 4);
  ihdr[8] = 8; // profondeur
  ihdr[9] = 6; // RGBA
  return Buffer.concat([
    Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]),
    chunk("IHDR", ihdr),
    chunk("IDAT", deflateSync(raw)),
    chunk("IEND", Buffer.alloc(0))
  ]);
}

mkdirSync("public/icons", { recursive: true });
for (const size of [192, 512]) {
  writeFileSync(`public/icons/icon-${size}.png`, makePng(size));
  console.log(`public/icons/icon-${size}.png généré`);
}
