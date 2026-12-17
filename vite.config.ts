import { execSync } from "node:child_process";
import { defineConfig } from "vite";
import { VitePWA } from "vite-plugin-pwa";

/** Commit du build, affiché par la page /debug (« mon téléphone a-t-il la dernière version ? »). */
function gitCommit(): string {
  if (process.env.GITHUB_SHA) return process.env.GITHUB_SHA.slice(0, 7);
  try {
    return execSync("git rev-parse --short HEAD", { stdio: ["ignore", "pipe", "ignore"] }).toString().trim();
  } catch {
    return "inconnu";
  }
}

// Chemin de publication : « / » en local, « /PoulpetteAdventure/ » sur GitHub
// Pages (BASE_PATH posé par le workflow de déploiement).
const base = process.env.BASE_PATH ?? "/";
const escapedBase = base.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");

export default defineConfig({
  base,
  define: {
    __BUILD_TIME__: JSON.stringify(new Date().toISOString()),
    __GIT_COMMIT__: JSON.stringify(gitCommit())
  },
  build: {
    rollupOptions: {
      // Deux pages : le jeu et l'outil de développement /debug
      input: { main: "index.html", debug: "debug.html" }
    }
  },
  plugins: [
    VitePWA({
      registerType: "autoUpdate",
      manifest: {
        name: "Poulpette Adventure",
        short_name: "Poulpette",
        description:
          "RPG temps réel : les aventures de Poulpette, une petite pieuvre blanche.",
        lang: "fr",
        start_url: base,
        scope: base,
        display: "fullscreen",
        orientation: "landscape",
        background_color: "#1a2b45",
        theme_color: "#1a2b45",
        // Icône « La vague », dessinée avec Aseprite (assets-src/icones/pwa/).
        // Android découpe l'icône maskable selon la forme du lanceur ;
        // Poulpette tient dans le disque central de 80 % garanti visible.
        icons: [
          { src: `${base}icons/icon-192.png`, sizes: "192x192", type: "image/png", purpose: "any" },
          { src: `${base}icons/icon-512.png`, sizes: "512x512", type: "image/png", purpose: "any" },
          {
            src: `${base}icons/icon-maskable-512.png`,
            sizes: "512x512",
            type: "image/png",
            purpose: "maskable"
          }
        ]
      },
      workbox: {
        // Les JSON sont précachés aussi : assets.json pilote le chargement des sprites
        globPatterns: ["**/*.{js,css,html,png,jpg,json,webmanifest}"],
        // /debug est servi par debug.html (précaché, trouvé grâce aux URL
        // « propres » de Workbox) : jamais par le repli vers index.html.
        navigateFallbackDenylist: [new RegExp(`^${escapedBase}debug`)]
      }
    })
  ]
});
