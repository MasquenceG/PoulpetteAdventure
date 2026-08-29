import { GAME_VERSION, TILE, TILE_COLORS, Tile, VISIBLE_TILES_Y } from "./constants";
import { GuilisIsland } from "./world/GuilisIsland";
import { Player } from "./entities/Player";
import { Npc } from "./entities/Npc";
import { Monster } from "./entities/Monster";
import { TouchControls } from "./input/TouchControls";
import { DialogueBox } from "./ui/DialogueBox";
import { InventoryPanel } from "./ui/InventoryPanel";
import { SaveManager } from "./save/SaveManager";

const FIXED_DT = 1 / 60;
const AUTOSAVE_INTERVAL = 5; // secondes

export class Game {
  private ctx: CanvasRenderingContext2D;
  private width = 0; // taille CSS px
  private height = 0;
  private scale = 1; // zoom monde -> écran
  private camera = { x: 0, y: 0 };

  private map = new GuilisIsland();
  private player: Player;
  private npcs: Npc[] = [];
  private monsters: Monster[] = [];

  private controls: TouchControls;
  private dialogue = new DialogueBox();
  private inventoryPanel = new InventoryPanel();
  private saveManager = new SaveManager();

  private inventory: Record<string, number> = {};
  private talkedTo = new Set<string>();
  private monstersKilled = new Set<string>();

  private accumulator = 0;
  private lastTime = 0;
  private elapsed = 0;
  private autosaveTimer = 0;
  private hint: { text: string; until: number } | null = null;

  constructor(private canvas: HTMLCanvasElement) {
    const ctx = canvas.getContext("2d");
    if (!ctx) throw new Error("Canvas 2D non disponible");
    this.ctx = ctx;

    this.player = new Player(this.map.spawn.x, this.map.spawn.y);
    this.spawnWorld();
    this.loadSave();

    this.controls = new TouchControls(canvas);
    this.controls.onAttack = () => this.handleAttack();
    this.controls.onInventory = () => this.inventoryPanel.toggle();
    this.controls.onTap = (tap) => this.handleTap(tap.x, tap.y);

    window.addEventListener("resize", () => this.resize());
    this.resize();

    // Sauvegarde quand l'appli passe en arrière-plan
    document.addEventListener("visibilitychange", () => {
      if (document.visibilityState === "hidden") this.saveNow();
    });
  }

  private spawnWorld(): void {
    this.npcs.push(
      new Npc("guili", 22 * TILE, 9 * TILE, "Guili", [
        "Bienvenue sur l'île des Guilis, Poulpette !",
        "Pose ton pouce sur l'écran pour faire apparaître le joystick et te déplacer.",
        "Le bouton ⚔ en bas à droite sert à attaquer. Méfie-toi des carrés rouges !",
        "Ton sac 🎒 est en haut à droite. Un jour, un bateau t'attendra au ponton…"
      ])
    );
    this.monsters.push(
      new Monster("slime-1", 13 * TILE, 16 * TILE),
      new Monster("slime-2", 28 * TILE, 15 * TILE)
    );
  }

  private loadSave(): void {
    const save = this.saveManager.load();
    if (!save) return;
    this.player.x = save.player.x;
    this.player.y = save.player.y;
    this.player.hp = save.player.hp;
    this.inventory = save.inventory ?? {};
    this.talkedTo = new Set(save.flags?.talkedTo ?? []);
    this.monstersKilled = new Set(save.flags?.monstersKilled ?? []);
    this.monsters = this.monsters.filter((m) => !this.monstersKilled.has(m.id));
  }

  private saveNow(): void {
    this.saveManager.save({
      player: { x: this.player.x, y: this.player.y, hp: this.player.hp },
      inventory: this.inventory,
      flags: {
        talkedTo: [...this.talkedTo],
        monstersKilled: [...this.monstersKilled]
      }
    });
  }

  private resize(): void {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    this.width = window.innerWidth;
    this.height = window.innerHeight;
    this.canvas.width = Math.round(this.width * dpr);
    this.canvas.height = Math.round(this.height * dpr);
    this.ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    this.scale = this.height / (VISIBLE_TILES_Y * TILE);
    this.controls.layout(this.width, this.height);
  }

  get paused(): boolean {
    return this.dialogue.open || this.inventoryPanel.open;
  }

  private handleAttack(): void {
    if (this.paused) return;
    if (!this.player.attack()) return;
    const range = this.player.radius + 26;
    for (const m of this.monsters) {
      if (!m.alive) continue;
      const dx = m.x - this.player.x;
      const dy = m.y - this.player.y;
      const dist = Math.hypot(dx, dy);
      // À portée et grossièrement dans la direction du regard
      const facingDot = (dx * this.player.facing.x + dy * this.player.facing.y) / (dist || 1);
      if (dist < range + m.size / 2 && facingDot > -0.2) {
        m.takeHit(1, this.player.x, this.player.y);
        if (!m.alive) {
          this.monstersKilled.add(m.id);
          this.inventory["Coquillage"] = (this.inventory["Coquillage"] ?? 0) + 1;
          this.showHint("Coquillage ramassé ! (+1 🎒)");
          this.saveNow();
        }
      }
    }
  }

  private handleTap(sx: number, sy: number): void {
    // Le dialogue capte tous les taps
    if (this.dialogue.open) {
      this.dialogue.advance();
      if (!this.dialogue.open) this.saveNow();
      return;
    }
    if (this.inventoryPanel.open) return;

    // Tap écran -> coordonnées monde
    const wx = this.camera.x + sx / this.scale;
    const wy = this.camera.y + sy / this.scale;
    for (const npc of this.npcs) {
      if (npc.hitTest(wx, wy)) {
        const dist = Math.hypot(npc.x - this.player.x, npc.y - this.player.y);
        if (dist < TILE * 2.5) {
          this.talkedTo.add(npc.id);
          this.dialogue.show(npc.name, npc.dialogue);
        } else {
          this.showHint(`Approche-toi de ${npc.name} pour lui parler`);
        }
        return;
      }
    }
  }

  private showHint(text: string): void {
    this.hint = { text, until: this.elapsed + 2.5 };
  }

  start(): void {
    this.lastTime = performance.now();
    const frame = (now: number) => {
      const rawDt = Math.min((now - this.lastTime) / 1000, 0.25);
      this.lastTime = now;
      this.accumulator += rawDt;
      while (this.accumulator >= FIXED_DT) {
        this.update(FIXED_DT);
        this.accumulator -= FIXED_DT;
      }
      this.render();
      requestAnimationFrame(frame);
    };
    requestAnimationFrame(frame);
  }

  private update(dt: number): void {
    this.elapsed += dt;
    if (this.paused) return;

    this.player.update(dt, this.controls.direction, this.map);
    for (const m of this.monsters) m.update(dt, this.player, this.map);

    // Mort de Poulpette : retour au point d'apparition (pre-Alpha)
    if (this.player.hp <= 0) {
      this.player.x = this.map.spawn.x;
      this.player.y = this.map.spawn.y;
      this.player.hp = this.player.maxHp;
      this.showHint("Ouille ! Poulpette retourne chez elle…");
      this.saveNow();
    }

    this.autosaveTimer += dt;
    if (this.autosaveTimer >= AUTOSAVE_INTERVAL) {
      this.autosaveTimer = 0;
      this.saveNow();
    }

    // Caméra centrée sur Poulpette, bornée à la carte
    const viewW = this.width / this.scale;
    const viewH = this.height / this.scale;
    this.camera.x = Math.max(
      0,
      Math.min(this.player.x - viewW / 2, this.map.width * TILE - viewW)
    );
    this.camera.y = Math.max(
      0,
      Math.min(this.player.y - viewH / 2, this.map.height * TILE - viewH)
    );
  }

  private render(): void {
    const ctx = this.ctx;
    ctx.fillStyle = TILE_COLORS[Tile.Water];
    ctx.fillRect(0, 0, this.width, this.height);

    ctx.save();
    ctx.scale(this.scale, this.scale);
    ctx.translate(-this.camera.x, -this.camera.y);

    this.drawMap(ctx);
    for (const npc of this.npcs) npc.draw(ctx, this.elapsed);
    for (const m of this.monsters) m.draw(ctx);
    this.player.draw(ctx);

    ctx.restore();

    // Interface (coordonnées écran)
    this.drawHud(ctx);
    this.controls.draw(ctx);
    this.inventoryPanel.draw(ctx, this.width, this.height, this.inventory);
    this.dialogue.draw(ctx, this.width, this.height);
  }

  private drawMap(ctx: CanvasRenderingContext2D): void {
    const startX = Math.max(0, Math.floor(this.camera.x / TILE));
    const startY = Math.max(0, Math.floor(this.camera.y / TILE));
    const endX = Math.min(this.map.width, Math.ceil((this.camera.x + this.width / this.scale) / TILE) + 1);
    const endY = Math.min(this.map.height, Math.ceil((this.camera.y + this.height / this.scale) / TILE) + 1);

    for (let y = startY; y < endY; y++) {
      for (let x = startX; x < endX; x++) {
        const tile = this.map.get(x, y);
        ctx.fillStyle = TILE_COLORS[tile];
        ctx.fillRect(x * TILE, y * TILE, TILE + 1, TILE + 1);
        if (tile === Tile.Flower) {
          ctx.fillStyle = "#e577b0";
          ctx.fillRect(x * TILE + 13, y * TILE + 13, 6, 6);
        }
      }
    }
    // Toit de la maison (placeholder)
    ctx.fillStyle = "#c0392b";
    ctx.fillRect(17 * TILE - 4, 6 * TILE - 10, 3 * TILE + 8, 12);
    ctx.fillStyle = "#ffffff";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("Maison de Poulpette", 18.5 * TILE, 6 * TILE - 16);
  }

  private drawHud(ctx: CanvasRenderingContext2D): void {
    // Cœurs de vie
    ctx.font = "20px monospace";
    ctx.textAlign = "left";
    for (let i = 0; i < this.player.maxHp; i++) {
      ctx.fillStyle = i < this.player.hp ? "#e64a4a" : "rgba(255,255,255,0.25)";
      ctx.fillText("♥", 14 + i * 24, 32);
    }
    // Version
    ctx.fillStyle = "rgba(255,255,255,0.4)";
    ctx.font = "10px monospace";
    ctx.fillText(GAME_VERSION, 14, this.height - 10);

    // Indication contextuelle
    if (this.hint && this.elapsed < this.hint.until) {
      ctx.fillStyle = "rgba(20,25,50,0.85)";
      ctx.font = "14px monospace";
      const w = ctx.measureText(this.hint.text).width + 28;
      ctx.beginPath();
      ctx.roundRect((this.width - w) / 2, 14, w, 30, 8);
      ctx.fill();
      ctx.fillStyle = "#ffffff";
      ctx.textAlign = "center";
      ctx.fillText(this.hint.text, this.width / 2, 34);
    }
  }
}
