import { Game } from "./game/Game";

const canvas = document.getElementById("game") as HTMLCanvasElement;
const game = new Game(canvas);
game.start();

// Enregistrement du service worker (généré par vite-plugin-pwa)
import { registerSW } from "virtual:pwa-register";
registerSW({ immediate: true });
