import { defineConfig } from "vite";
import { VitePWA } from "vite-plugin-pwa";

export default defineConfig({
  plugins: [
    VitePWA({
      registerType: "autoUpdate",
      manifest: {
        name: "Poulpette Adventure",
        short_name: "Poulpette",
        description:
          "RPG temps réel : les aventures de Poulpette, une petite pieuvre blanche.",
        lang: "fr",
        start_url: "/",
        display: "fullscreen",
        orientation: "landscape",
        background_color: "#1a2b45",
        theme_color: "#1a2b45",
        // Icône « La vague » (assets-local-creation/gen_icone.py). Android
        // découpe l'icône maskable selon la forme du lanceur ; Poulpette tient
        // dans le disque central de 80 % garanti visible.
        icons: [
          { src: "/icons/icon-192.png", sizes: "192x192", type: "image/png", purpose: "any" },
          { src: "/icons/icon-512.png", sizes: "512x512", type: "image/png", purpose: "any" },
          {
            src: "/icons/icon-maskable-512.png",
            sizes: "512x512",
            type: "image/png",
            purpose: "maskable"
          }
        ]
      },
      workbox: {
        // Les JSON sont précachés aussi : assets.json pilote le chargement des sprites
        globPatterns: ["**/*.{js,css,html,png,json,webmanifest}"]
      }
    })
  ]
});
