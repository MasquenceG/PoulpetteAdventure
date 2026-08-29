import { GAME_VERSION, TILE, TILE_COLORS, Tile, VISIBLE_TILES_Y } from "./constants";
import { GuilisIsland } from "./world/GuilisIsland";
import { Player, DASH_COOLDOWN } from "./entities/Player";
import { Npc } from "./entities/Npc";
import { Monster, MONSTER_KINDS, rollLoot, type MonsterKindId } from "./entities/Monster";
import { TouchControls } from "./input/TouchControls";
import { DialogueBox } from "./ui/DialogueBox";
import { InventoryPanel } from "./ui/InventoryPanel";
import { SaveManager, type QuestSave } from "./save/SaveManager";
import { ITEMS, addItem, removeItem, type Inventory, type ItemId } from "./items";

const FIXED_DT = 1 / 60;
const AUTOSAVE_INTERVAL = 5; // secondes
const ALGAE_REGROW_MS = 120_000;
const QUEST_TARGET = 3;

interface SpawnPoint {
  kind: MonsterKindId;
  x: number;
  y: number;
  monster: Monster | null;
  /** Temps restant avant réapparition (s), une fois le monstre vaincu. */
  timer: number;
}

interface FloatingText {
  x: number;
  y: number;
  text: string;
  ttl: number;
}

/** Répliques de Guili selon l'avancement de la quête tutoriel. */
const GUILI_INTRO = [
  "Bonjour Poulpette ! Les Chatouilleux embêtent toute la plage…",
  "Tapote le bouton épée pour les chatouiller. Élimine-en 3, veux-tu ?",
  "Ramasse aussi 3 coquillages, ils en laissent tomber en partant.",
  "Si tu as bobo, mange une algue croquante depuis ton sac !"
];
const GUILI_IN_PROGRESS = ["Alors, ces Chatouilleux ? Il t'en reste à chatouiller sur la plage !"];
const GUILI_TURN_IN = [
  "Bravo Poulpette, tu es la fierté de l'île des Guilis !",
  "Tiens : deux beignets tout chauds, et plein d'expérience !"
];
const GUILI_DONE = ["Repose-toi bien. De nouvelles aventures arrivent bientôt !"];

export class Game {
  private ctx: CanvasRenderingContext2D;
  private width = 0; // taille CSS px
  private height = 0;
  private scale = 1; // zoom monde -> écran
  private camera = { x: 0, y: 0 };

  private map = new GuilisIsland();
  private player: Player;
  private npcs: Npc[] = [];
  private spawns: SpawnPoint[] = [];

  private controls: TouchControls;
  private dialogue = new DialogueBox();
  private inventoryPanel = new InventoryPanel();
  private saveManager = new SaveManager();

  private inventory: Inventory = {};
  private quest: QuestSave = { stage: "none", kills: 0, shells: 0 };
  private talkedTo = new Set<string>();
  private seenSkillToast = false;
  /** Index de touffe -> date de cueillette (epoch ms). */
  private algaeTaken: Record<string, number> = {};

  private accumulator = 0;
  private lastTime = 0;
  private elapsed = 0;
  private autosaveTimer = 0;
  private hint: { text: string; until: number } | null = null;
  private banner: { text: string; until: number } | null = null;
  private floatingTexts: FloatingText[] = [];
  /** Action à exécuter à la fermeture du dialogue en cours. */
  private onDialogueEnd: (() => void) | null = null;

  constructor(private canvas: HTMLCanvasElement) {
    const ctx = canvas.getContext("2d");
    if (!ctx) throw new Error("Canvas 2D non disponible");
    this.ctx = ctx;

    this.player = new Player(this.map.spawn.x, this.map.spawn.y);
    this.spawnWorld();
    this.loadSave();

    this.controls = new TouchControls(canvas);
    this.controls.onAttack = () => this.handleAttack();
    this.controls.onDash = () => this.handleDash();
    this.controls.onInventory = () => this.toggleInventory();
    this.controls.onTap = (tap) => this.handleTap(tap.x, tap.y);
    this.inventoryPanel.onConsume = (id) => this.consumeItem(id);

    window.addEventListener("resize", () => this.resize());
    this.resize();

    // Sauvegarde quand l'appli passe en arrière-plan
    document.addEventListener("visibilitychange", () => {
      if (document.visibilityState === "hidden") this.saveNow();
    });
  }

  private spawnWorld(): void {
    this.npcs.push(new Npc("guili", 22 * TILE, 9 * TILE, "Guili", GUILI_INTRO));
    const points: Array<[MonsterKindId, number, number]> = [
      // Chatouilleux : herbe et plage (zone tutoriel)
      ["chatouilleux", 13 * TILE, 16 * TILE],
      ["chatouilleux", 28 * TILE, 15 * TILE],
      ["chatouilleux", 12 * TILE, 9.5 * TILE],
      ["chatouilleux", 25 * TILE, 18 * TILE],
      // Pinceforts : la plage, plus risquée
      ["pincefort", 5.5 * TILE, 12 * TILE],
      ["pincefort", 34.5 * TILE, 12 * TILE],
      ["pincefort", 24 * TILE, 20.5 * TILE],
      // Piquotins : près des rochers
      ["piquotin", 13 * TILE, 7 * TILE],
      ["piquotin", 28.5 * TILE, 16.5 * TILE]
    ];
    for (const [kind, x, y] of points) {
      this.spawns.push({ kind, x, y, monster: new Monster(kind, x, y), timer: 0 });
    }
  }

  private loadSave(): void {
    const save = this.saveManager.load();
    if (!save) return;
    this.player.x = save.player.x;
    this.player.y = save.player.y;
    // Position corrompue ou incohérente avec la carte : retour au spawn
    if (this.map.collides(this.player.x, this.player.y, this.player.radius)) {
      this.player.x = this.map.spawn.x;
      this.player.y = this.map.spawn.y;
    }
    this.player.level = save.player.level;
    this.player.xp = save.player.xp;
    this.player.hp = Math.max(1, Math.min(save.player.hp, this.player.maxHp));
    this.inventory = save.inventory ?? {};
    this.quest = save.quest ?? { stage: "none", kills: 0, shells: 0 };
    this.talkedTo = new Set(save.flags?.talkedTo ?? []);
    this.seenSkillToast = save.flags?.seenSkillToast ?? false;
    this.algaeTaken = save.algaeTaken ?? {};
  }

  private saveNow(): void {
    this.saveManager.save({
      player: {
        x: this.player.x,
        y: this.player.y,
        hp: this.player.hp,
        level: this.player.level,
        xp: this.player.xp
      },
      inventory: this.inventory,
      quest: this.quest,
      flags: {
        talkedTo: [...this.talkedTo],
        seenSkillToast: this.seenSkillToast
      },
      algaeTaken: this.algaeTaken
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

  // ---------------------------------------------------------------- combat

  private handleAttack(): void {
    if (this.paused) return;
    if (!this.player.attack()) return;
    const range = this.player.radius + 26;
    for (const spawn of this.spawns) {
      const m = spawn.monster;
      if (!m || !m.alive) continue;
      const dx = m.x - this.player.x;
      const dy = m.y - this.player.y;
      const dist = Math.hypot(dx, dy);
      const half = Math.max(m.def.width, m.def.height) / 2;
      // À portée et grossièrement dans la direction du regard
      const facingDot = (dx * this.player.facing.x + dy * this.player.facing.y) / (dist || 1);
      if (dist < range + half && facingDot > -0.2) {
        m.takeHit(this.player.force, this.player.x, this.player.y);
        if (!m.alive) this.onMonsterKilled(spawn);
      }
    }
  }

  private handleDash(): void {
    if (this.paused) return;
    this.player.tryDash();
  }

  private onMonsterKilled(spawn: SpawnPoint): void {
    const m = spawn.monster;
    if (!m) return;
    const def = MONSTER_KINDS[spawn.kind];
    // XP flottante
    this.addFloatingText(m.x, m.y - 18, `+${def.xp} XP`);
    const gained = this.player.addXp(def.xp);
    // Butin (ramassé directement dans le sac)
    const loot = rollLoot(spawn.kind);
    this.gainItem(loot, 1);
    // Quête : compter les Chatouilleux
    if (this.quest.stage === "active" && spawn.kind === "chatouilleux" && this.quest.kills < QUEST_TARGET) {
      this.quest.kills++;
      this.showHint(`Chatouilleux ${this.quest.kills}/${QUEST_TARGET}`, 4);
      this.controls.inventoryBadge = true;
      this.saveNow();
    }
    if (gained > 0) this.onLevelUp();
    spawn.monster = null;
    spawn.timer = def.respawn;
  }

  private onLevelUp(): void {
    this.banner = { text: `Niveau ${this.player.level} !`, until: this.elapsed + 1.5 };
    this.controls.inventoryBadge = true;
    if (this.player.skillUnlocked && !this.seenSkillToast) {
      this.seenSkillToast = true;
      this.showHint("Nouvelle capacité : Propulsion ! Maintiens ⚔ puis relâche.", 5);
    }
    this.saveNow();
  }

  private gainItem(id: ItemId, n: number): void {
    addItem(this.inventory, id, n);
    this.controls.inventoryBadge = true;
    // Quête : compter les coquillages ramassés
    if (this.quest.stage === "active" && id === "coquillage" && this.quest.shells < QUEST_TARGET) {
      this.quest.shells += n;
      if (this.quest.shells > QUEST_TARGET) this.quest.shells = QUEST_TARGET;
      this.showHint(`Coquillages ${this.quest.shells}/${QUEST_TARGET}`, 4);
      this.saveNow();
    } else {
      this.showHint(`${ITEMS[id].name} +${n} 🎒`, 2.5);
    }
  }

  private consumeItem(id: ItemId): boolean {
    const def = ITEMS[id];
    if (def.heal === 0) return false;
    if (this.player.hp >= this.player.maxHp) return false;
    if (!removeItem(this.inventory, id, 1)) return false;
    this.player.hp = def.heal === -1 ? this.player.maxHp : Math.min(this.player.maxHp, this.player.hp + def.heal);
    this.saveNow();
    return true;
  }

  // ------------------------------------------------------------- interface

  private toggleInventory(): void {
    if (this.dialogue.open) return; // le dialogue garde la main
    this.inventoryPanel.toggle();
    if (this.inventoryPanel.open) this.controls.inventoryBadge = false;
  }

  private handleTap(sx: number, sy: number): void {
    // Le dialogue capte tous les taps
    if (this.dialogue.open) {
      this.dialogue.advance();
      if (!this.dialogue.open) {
        const action = this.onDialogueEnd;
        this.onDialogueEnd = null;
        action?.();
        this.saveNow();
      }
      return;
    }
    if (this.inventoryPanel.open) {
      this.inventoryPanel.handleTap(sx, sy);
      return;
    }

    // Tap écran -> coordonnées monde
    const wx = this.camera.x + sx / this.scale;
    const wy = this.camera.y + sy / this.scale;
    for (const npc of this.npcs) {
      if (npc.hitTest(wx, wy)) {
        const dist = Math.hypot(npc.x - this.player.x, npc.y - this.player.y);
        if (dist < TILE * 2.5) {
          this.talkToGuili(npc);
        } else {
          this.showHint(`Approche-toi de ${npc.name} pour lui parler`, 2.5);
        }
        return;
      }
    }
  }

  /** Dialogue de Guili selon l'état de la quête tutoriel. */
  private talkToGuili(npc: Npc): void {
    this.talkedTo.add(npc.id);
    if (this.quest.stage === "none") {
      this.dialogue.show(npc.name, GUILI_INTRO);
      this.onDialogueEnd = () => {
        this.quest.stage = "active";
        this.quest.kills = 0;
        this.quest.shells = Math.min(this.inventory.coquillage ?? 0, QUEST_TARGET);
        this.controls.inventoryBadge = true;
        this.showHint("Nouvelle quête : Bienvenue chez les Guilis (voir 🎒)", 4);
      };
    } else if (this.quest.stage === "active") {
      if (this.quest.kills >= QUEST_TARGET && this.quest.shells >= QUEST_TARGET) {
        this.dialogue.show(npc.name, GUILI_TURN_IN);
        this.onDialogueEnd = () => {
          this.quest.stage = "done";
          addItem(this.inventory, "beignet", 2);
          this.showHint("Récompense : 2 Beignets de Guili + 20 XP !", 4);
          this.controls.inventoryBadge = true;
          const gained = this.player.addXp(20);
          if (gained > 0) this.onLevelUp();
        };
      } else {
        this.dialogue.show(npc.name, GUILI_IN_PROGRESS);
      }
    } else {
      this.dialogue.show(npc.name, GUILI_DONE);
    }
  }

  private showHint(text: string, seconds: number): void {
    this.hint = { text, until: this.elapsed + seconds };
  }

  private addFloatingText(x: number, y: number, text: string): void {
    this.floatingTexts.push({ x, y, text, ttl: 0.8 });
  }

  // ----------------------------------------------------------------- boucle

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
    for (const spawn of this.spawns) {
      if (spawn.monster) {
        spawn.monster.update(dt, this.player, this.map);
        if (!spawn.monster.alive) this.onMonsterKilled(spawn);
      } else {
        this.updateRespawn(spawn, dt);
      }
    }
    this.updateAlgae();

    for (let i = this.floatingTexts.length - 1; i >= 0; i--) {
      const ft = this.floatingTexts[i];
      ft.ttl -= dt;
      ft.y -= 18 * dt;
      if (ft.ttl <= 0) this.floatingTexts.splice(i, 1);
    }

    // Défaite : Poulpette se réveille chez elle, sans aucune perte
    if (this.player.hp <= 0) {
      this.player.x = this.map.homeSpawn.x;
      this.player.y = this.map.homeSpawn.y;
      this.player.hp = this.player.maxHp;
      this.player.invulnTimer = 2;
      this.showHint("Poulpette se réveille chez elle…", 3);
      this.saveNow();
    }

    this.autosaveTimer += dt;
    if (this.autosaveTimer >= AUTOSAVE_INTERVAL) {
      this.autosaveTimer = 0;
      this.saveNow();
    }

    // États affichés par les contrôles
    this.controls.dashUnlocked = this.player.skillUnlocked;
    this.controls.dashCooldownFrac = Math.max(0, this.player.dashCooldown / DASH_COOLDOWN);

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

  /** Réapparition : délai écoulé, point hors écran et joueur à distance. */
  private updateRespawn(spawn: SpawnPoint, dt: number): void {
    spawn.timer -= dt;
    if (spawn.timer > 0) return;
    const viewW = this.width / this.scale;
    const viewH = this.height / this.scale;
    const onScreen =
      spawn.x > this.camera.x - TILE &&
      spawn.x < this.camera.x + viewW + TILE &&
      spawn.y > this.camera.y - TILE &&
      spawn.y < this.camera.y + viewH + TILE;
    const nearPlayer = Math.hypot(spawn.x - this.player.x, spawn.y - this.player.y) < 200;
    if (!onScreen && !nearPlayer) {
      spawn.monster = new Monster(spawn.kind, spawn.x, spawn.y);
    }
  }

  /** Cueillette des algues en marchant dessus + repousse après 120 s. */
  private updateAlgae(): void {
    const now = Date.now();
    for (let i = 0; i < this.map.algaeSpots.length; i++) {
      const takenAt = this.algaeTaken[i] ?? 0;
      if (takenAt !== 0) {
        if (now - takenAt >= ALGAE_REGROW_MS) delete this.algaeTaken[i];
        continue;
      }
      const spot = this.map.algaeSpots[i];
      if (Math.hypot(spot.x - this.player.x, spot.y - this.player.y) < this.player.radius + 8) {
        this.algaeTaken[i] = now;
        this.gainItem("algue", 1);
        this.saveNow();
      }
    }
  }

  // ------------------------------------------------------------------ rendu

  private render(): void {
    const ctx = this.ctx;
    ctx.fillStyle = TILE_COLORS[Tile.Water];
    ctx.fillRect(0, 0, this.width, this.height);

    ctx.save();
    ctx.scale(this.scale, this.scale);
    ctx.translate(-this.camera.x, -this.camera.y);

    this.drawMap(ctx);
    this.drawAlgae(ctx);
    for (const npc of this.npcs) npc.draw(ctx, this.elapsed);
    for (const spawn of this.spawns) spawn.monster?.draw(ctx);
    this.player.draw(ctx);
    this.drawFloatingTexts(ctx);

    ctx.restore();

    // Interface (coordonnées écran)
    this.drawHud(ctx);
    this.controls.draw(ctx);
    this.inventoryPanel.draw(ctx, this.width, this.height, this.inventory, this.player, this.quest);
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

  private drawAlgae(ctx: CanvasRenderingContext2D): void {
    for (let i = 0; i < this.map.algaeSpots.length; i++) {
      if ((this.algaeTaken[i] ?? 0) !== 0) continue;
      const spot = this.map.algaeSpots[i];
      const sway = Math.sin(this.elapsed * 2 + i) * 2;
      ctx.strokeStyle = "#2f8f3e";
      ctx.lineWidth = 3;
      ctx.beginPath();
      ctx.moveTo(spot.x - 4, spot.y + 8);
      ctx.quadraticCurveTo(spot.x - 6 + sway, spot.y - 4, spot.x - 2 + sway, spot.y - 10);
      ctx.moveTo(spot.x + 4, spot.y + 8);
      ctx.quadraticCurveTo(spot.x + 6 + sway, spot.y - 2, spot.x + 2 + sway, spot.y - 8);
      ctx.stroke();
    }
  }

  private drawFloatingTexts(ctx: CanvasRenderingContext2D): void {
    ctx.font = "bold 11px monospace";
    ctx.textAlign = "center";
    for (const ft of this.floatingTexts) {
      ctx.fillStyle = `rgba(255,240,150,${Math.min(1, ft.ttl / 0.4)})`;
      ctx.fillText(ft.text, ft.x, ft.y);
    }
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

    // Indication contextuelle (sous la ligne des cœurs pour ne pas la chevaucher)
    if (this.hint && this.elapsed < this.hint.until) {
      ctx.fillStyle = "rgba(20,25,50,0.85)";
      ctx.font = "14px monospace";
      const w = Math.min(ctx.measureText(this.hint.text).width + 28, this.width - 20);
      ctx.beginPath();
      ctx.roundRect((this.width - w) / 2, 44, w, 30, 8);
      ctx.fill();
      ctx.fillStyle = "#ffffff";
      ctx.textAlign = "center";
      ctx.fillText(this.hint.text, this.width / 2, 64);
    }

    // Bandeau de level-up
    if (this.banner && this.elapsed < this.banner.until) {
      ctx.fillStyle = "rgba(20,25,50,0.9)";
      ctx.font = "bold 26px monospace";
      const w = ctx.measureText(this.banner.text).width + 48;
      ctx.beginPath();
      ctx.roundRect((this.width - w) / 2, this.height / 2 - 60, w, 48, 10);
      ctx.fill();
      ctx.strokeStyle = "#ffd76a";
      ctx.lineWidth = 2;
      ctx.stroke();
      ctx.fillStyle = "#ffd76a";
      ctx.textAlign = "center";
      ctx.fillText(this.banner.text, this.width / 2, this.height / 2 - 27);
    }
  }
}
