/**
 * Décodeur PNG minimal, sans dépendance (comme le reste du projet).
 * Couvre ce que produit le générateur : 8 bits par canal, non entrelacé,
 * niveaux de gris / RGB / palette / avec ou sans alpha.
 */
import { inflateSync } from "node:zlib";

const SIGNATURE = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);

/** Nombre de canaux par type de couleur PNG. */
const CHANNELS = { 0: 1, 2: 3, 3: 1, 4: 2, 6: 4 };

export class PngError extends Error {}

/**
 * Décode un PNG en { width, height, pixels } où `pixels` est un Uint8Array
 * RGBA (4 octets par pixel).
 */
export function decodePng(buffer) {
  if (!buffer.subarray(0, 8).equals(SIGNATURE)) {
    throw new PngError("ce n'est pas un fichier PNG");
  }

  let width = 0;
  let height = 0;
  let bitDepth = 0;
  let colorType = 0;
  let interlace = 0;
  let palette = null;
  let paletteAlpha = null;
  const idat = [];

  let offset = 8;
  while (offset < buffer.length) {
    const length = buffer.readUInt32BE(offset);
    const type = buffer.toString("ascii", offset + 4, offset + 8);
    const data = buffer.subarray(offset + 8, offset + 8 + length);
    offset += 12 + length; // longueur + type + données + CRC

    if (type === "IHDR") {
      width = data.readUInt32BE(0);
      height = data.readUInt32BE(4);
      bitDepth = data[8];
      colorType = data[9];
      interlace = data[12];
    } else if (type === "PLTE") {
      palette = data;
    } else if (type === "tRNS") {
      paletteAlpha = data;
    } else if (type === "IDAT") {
      idat.push(data);
    } else if (type === "IEND") {
      break;
    }
  }

  if (interlace !== 0) throw new PngError("PNG entrelacé (Adam7) non pris en charge");
  if (bitDepth !== 8) throw new PngError(`profondeur ${bitDepth} bits non prise en charge (8 attendu)`);
  const channels = CHANNELS[colorType];
  if (!channels) throw new PngError(`type de couleur ${colorType} inconnu`);

  const raw = inflateSync(Buffer.concat(idat));
  const stride = width * channels;
  const bpp = channels; // 8 bits par canal : 1 octet par canal
  const lines = Buffer.alloc(height * stride);

  // Défiltrage ligne par ligne (filtres PNG 0 à 4)
  for (let y = 0; y < height; y++) {
    const filter = raw[y * (stride + 1)];
    const src = raw.subarray(y * (stride + 1) + 1, y * (stride + 1) + 1 + stride);
    const cur = lines.subarray(y * stride, (y + 1) * stride);
    const prev = y > 0 ? lines.subarray((y - 1) * stride, y * stride) : null;

    for (let i = 0; i < stride; i++) {
      const a = i >= bpp ? cur[i - bpp] : 0; // pixel de gauche
      const b = prev ? prev[i] : 0; // pixel du dessus
      const c = prev && i >= bpp ? prev[i - bpp] : 0; // diagonale
      let value = src[i];
      switch (filter) {
        case 0:
          break;
        case 1:
          value += a;
          break;
        case 2:
          value += b;
          break;
        case 3:
          value += (a + b) >> 1;
          break;
        case 4: {
          // Prédicteur de Paeth
          const p = a + b - c;
          const pa = Math.abs(p - a);
          const pb = Math.abs(p - b);
          const pc = Math.abs(p - c);
          value += pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
          break;
        }
        default:
          throw new PngError(`filtre de ligne ${filter} inconnu`);
      }
      cur[i] = value & 0xff;
    }
  }

  // Conversion vers RGBA
  const pixels = new Uint8Array(width * height * 4);
  for (let i = 0, p = 0; i < width * height; i++, p += 4) {
    const s = i * channels;
    if (colorType === 6) {
      pixels[p] = lines[s];
      pixels[p + 1] = lines[s + 1];
      pixels[p + 2] = lines[s + 2];
      pixels[p + 3] = lines[s + 3];
    } else if (colorType === 2) {
      pixels[p] = lines[s];
      pixels[p + 1] = lines[s + 1];
      pixels[p + 2] = lines[s + 2];
      pixels[p + 3] = 255;
    } else if (colorType === 0) {
      pixels[p] = pixels[p + 1] = pixels[p + 2] = lines[s];
      pixels[p + 3] = 255;
    } else if (colorType === 4) {
      pixels[p] = pixels[p + 1] = pixels[p + 2] = lines[s];
      pixels[p + 3] = lines[s + 1];
    } else {
      // Palette
      const idx = lines[s];
      if (!palette) throw new PngError("PNG à palette sans chunk PLTE");
      pixels[p] = palette[idx * 3];
      pixels[p + 1] = palette[idx * 3 + 1];
      pixels[p + 2] = palette[idx * 3 + 2];
      pixels[p + 3] = paletteAlpha && idx < paletteAlpha.length ? paletteAlpha[idx] : 255;
    }
  }

  return { width, height, pixels };
}
