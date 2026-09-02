import {
  GAME_VERSION,
  PORTAL_LOCK,
  TILE,
  TILE_COLORS,
  Tile,
  VISIBLE_TILES_Y
} from "./constants";
import { GameMap } from "./world/GameMap";
import { GuilisIsland } from "./world/GuilisIsland";
import { DodoIsland } from "./world/DodoIsland";
import { HomeInterior } from "./world/HomeInterior";
import { Player } from "./entities/Player";
import { Npc } from "./entities/Npc";
import { Monster, MONSTER_KINDS, rollLoot, type MonsterKindId } from "./entities/Monster";
import { BubblePool } from "./entities/Bubble";
import { TouchControls } from "./input/TouchControls";
import { DialogueBox } from "./ui/DialogueBox";
import { InventoryPanel } from "./ui/InventoryPanel";
import { WorldMapPanel } from "./ui/WorldMapPanel";
import { HousePanel } from "./ui/HousePanel";
import { Audio } from "./audio";
import { SpriteBank, type SpriteId } from "./render/Sprites";
import {
  SaveManager,
  type MapId,
  type SaveData,
  type VoyageQuest,
  type WelcomeQuest
} from "./save/SaveManager";
import { ITEMS, addItem, removeItem, type Inventory, type ItemId } from "./items";
import { HOUSE_MAX_LEVEL, HOUSE_UPGRADES } from "./stats";

const FIXED_DT = 1 / 60;
/** Durée totale d'un fondu de transition (s), moitié pour assombrir, moitié pour éclaircir. */
const FADE_DURATION = 0.9;
const FADE_HALF = FADE_DURATION / 2;
const AUTOSAVE_INTERVAL = 5; // secondes
const QUEST_TARGET = 3;
const VOYAGE_GLOUTONETS = 5;
const VOYAGE_SUCREBULLE = 3;

/** Planche de sprites correspondant à chaque tuile (celles qui en ont une). */
const TILE_SPRITES: Partial<Record<Tile, SpriteId>> = {
  [Tile.Grass]: "tile_grass",
  [Tile.Flower]: "tile_flower",
  [Tile.Sand]: "tile_sand",
  [Tile.Water]: "tile_water",
  [Tile.Rock]: "tile_rock",
  [Tile.Pontoon]: "tile_pontoon",
  [Tile.Shallow]: "tile_shallow",
  [Tile.Reef]: "tile_reef",
  [Tile.Moss]: "tile_moss",
  [Tile.Floor]: "tile_floor",
  [Tile.Wall]: "tile_wall",
  [Tile.Rug]: "tile_rug"
};

/** Planche de sprites par type de ressource ramassable. */
const NODE_SPRITES: Record<GatherNode["kind"], SpriteId> = {
  algue: "node_algue",
  huitre: "node_huitre",
  sucrebulle: "node_sucrebulle"
};

/** Repousse des ressources ramassables (ms). */
const REGROW_MS = { algue: 120_000, huitre: 180_000, sucrebulle: 240_000 };

interface SpawnPoint {
  key: string; // « carte:index », clé de sauvegarde
  kind: MonsterKindId;
  x: number;
  y: number;
  monster: Monster | null;
  timer: number;
}

interface GatherNode {
  key: string; // « carte:type:index »
  kind: "algue" | "huitre" | "sucrebulle";
  x: number;
  y: number;
}

interface FloatingText {
  x: number;
  y: number;
  text: string;
  ttl: number;
}

// ------------------------------------------------------------------ dialogues

const MARMOTTE_INTRO = [
  "Bonjour Poulpette ! Les Chatouilleux embêtent toute la plage…",
  "Tapote le bouton épée pour les chatouiller. Élimine-en 3, veux-tu ?",
  "Ramasse aussi 3 coquillages, ils en laissent tomber en partant.",
  "Si tu as bobo, mange une algue croquante depuis ton sac !"
];
const MARMOTTE_IN_PROGRESS = ["Alors, ces Chatouilleux ? Il t'en reste à chatouiller sur la plage !"];
const MARMOTTE_TURN_IN = [
  "Bravo Poulpette, tu es la fierté de l'île des Guilis !",
  "Tiens : deux beignets tout chauds, et plein d'expérience !"
];
const MARMOTTE_VOYAGE_START = [
  "Poulpette ! Grande nouvelle : la Fête des Bulles, c'est bientôt !",
  "Mais mon four fait la tête : je n'ai plus une miette de sucrebulle.",
  "Ça pousse en face, sur l'île du Dodo. Prends La Coquillette au ponton !",
  "Demande à la Petite chouette qui chante, elle en a tout un jardin !"
];
const MARMOTTE_VOYAGE_PROGRESS = [
  "Alors, ce sucrebulle ? Mon four ronronne déjà d'impatience !",
  "La Coquillette t'attend au ponton. Elle adore la traversée !"
];
const MARMOTTE_MISSING_SUGAR = [
  "Il me faut trois sucrebulles pour lancer la pâte, Poulpette !",
  "Retourne en cueillir dans le jardin de la Petite chouette."
];
const MARMOTTE_VOYAGE_TURN_IN = [
  "Oooh, du sucrebulle tout frais ! Il sent encore les embruns.",
  "Je lance la pâte tout de suite. La Fête des Bulles est sauvée !",
  "Tiens, prends ce coussin et ces planches : ta maison sera plus douillette."
];
const MARMOTTE_DONE = [
  "Ça sent le beignet chaud dans toute l'île. Merci Poulpette !",
  "Repasse quand tu veux, la marmite est toujours pleine."
];

const CHOUETTE_INTRO = [
  "Hou-hou… ? Oh, une petite bulle toute blanche. Bienvenue, bienvenue.",
  "Je chante pour endormir l'île. C'est pour ça qu'on l'appelle le Dodo.",
  "Du sucrebulle ? J'en ai un jardin entier… mais les Gloutonets s'en régalent.",
  "Chasse-les gentiment, petite bulle, et cueille tout ce que tu veux."
];
const CHOUETTE_PROGRESS = [
  "Les Gloutonets sont gourmands, pas méchants. Chatouille-les, ils filent.",
  "Le sucrebulle rose est le meilleur. Il sent la barbe à papa… hou-hou."
];
const CHOUETTE_TURN_IN = [
  "Ton panier déborde, petite bulle ! La Marmotte va en pleurer de joie.",
  "Prends aussi cette perle. Elle dormait sous mon nid depuis des lustres.",
  "Reviens quand tu veux. Je serai là, à chanter pour les endormis."
];
const CHOUETTE_DONE = [
  "Ah, ma petite bulle voyageuse ! Sers-toi au jardin, il repousse tout seul.",
  "Un jour tu me rapporteras un beignet, hein ? …Hou-hou."
];

const BOAT_LOCKED = ["La Coquillette dort au ponton. Elle attend une bonne raison de partir."];
const BOAT_DEPART = [
  "Poulpette grimpe dans La Coquillette. Le vent sent le sucre chaud !",
  "Cap sur la Mer des Bulles ! Les Guilis agitent leurs petites nageoires."
];
const HOME_AMBIANCE = [
  "Un lit d'algues, une lampe-coquillage, et ça sent bon le sel.",
  "C'est encore un peu vide… mais c'est déjà chez elle."
];
const HOME_AMBIANCE_UPGRADED = [
  "Un lit d'algues, une lampe-coquillage, et ça sent bon le sel.",
  "Poulpette range son butin : la maison a l'air toute contente."
];

export class Game {
  private ctx: CanvasRenderingContext2D;
  private width = 0;
  private height = 0;
  private scale = 1;
  private camera = { x: 0, y: 0 };

  private maps: { guilis: GuilisIsland; dodo: DodoIsland; maison: HomeInterior };
  private currentMapId: MapId = "guilis";
  private map: GameMap;
  private player: Player;
  private npcs: Npc[] = [];
  private spawns: SpawnPoint[] = [];
  private nodes: GatherNode[] = [];
  private bubbles = new BubblePool();

  private controls: TouchControls;
  private dialogue = new DialogueBox();
  private inventoryPanel = new InventoryPanel();
  private worldMap = new WorldMapPanel();
  private housePanel = new HousePanel();
  private saveManager = new SaveManager();
  private audio = new Audio();
  private sprites = new SpriteBank();

  private inventory: Inventory = {};
  private welcome: WelcomeQuest = { stage: "none", kills: 0, shells: 0 };
  private voyage: VoyageQuest = { stage: "none", step: 0, gloutonets: 0, sucrebulle: 0 };
  private houseLevel = 1;
  private talkedTo = new Set<string>();
  private seenSkillToast = false;
  private boatUnlocked = false;
  /** Messages d'ambiance déjà vus : ils ne se rejouent jamais. */
  private seen = new Set<string>();
  private nodesTaken: Record<string, number> = {};
  private spawnsKilled: Record<string, number> = {};
  private settings = { sound: true, vibration: true };

  private accumulator = 0;
  private lastTime = 0;
  private elapsed = 0;
  private autosaveTimer = 0;
  private portalLock = 0;
  /**
   * Un portail ne se redéclenche qu'après être sorti de sa tuile : évite la
   * boucle « carte du monde qui se rouvre » quand on reste posé sur le bateau.
   */
  private portalArmed = true;
  /** Une sauvegarde est en attente (écrite par l'autosave, pas dans la frame). */
  private saveDirty = false;
  /** Transition en cours : fondu au noir (s restantes). */
  private fade = 0;
  private fadeAction: (() => void) | null = null;
  private hint: { text: string; until: number } | null = null;
  private banner: { text: string; until: number } | null = null;
  private mapTitle: { text: string; until: number } | null = null;
  private floatingTexts: FloatingText[] = [];
  private onDialogueEnd: (() => void) | null = null;

  constructor(private canvas: HTMLCanvasElement) {
    const ctx = canvas.getContext("2d");
    if (!ctx) throw new Error("Canvas 2D non disponible");
    this.ctx = ctx;

    this.maps = {
      guilis: new GuilisIsland(),
      dodo: new DodoIsland(),
      maison: new HomeInterior(1)
    };
    this.map = this.maps.guilis;
    this.player = new Player(this.maps.guilis.spawn.x, this.maps.guilis.spawn.y);

    const save = this.saveManager.load();
    if (save) this.applySave(save);
    this.enterMap(this.currentMapId, null, false);

    this.controls = new TouchControls(canvas);
    this.controls.onAttack = () => this.handleAttack();
    this.controls.onDash = () => this.handleDash();
    this.controls.onInventory = () => this.toggleInventory();
    this.controls.onTap = (tap) => this.handleTap(tap.x, tap.y);
    this.inventoryPanel.onConsume = (id) => this.consumeItem(id);
    this.inventoryPanel.onToggleSetting = (key) => this.toggleSetting(key);
    this.worldMap.onTravel = (to) => this.travelTo(to);
    this.worldMap.onClose = () => this.pushBackFromBoat();
    this.housePanel.onUpgrade = () => this.upgradeHouse();

    // L'audio ne peut démarrer qu'après un geste utilisateur
    canvas.addEventListener("pointerdown", () => this.audio.unlock(), { once: true });

    // Précharge les planches livrées ; sans elles, le jeu reste en placeholders
    void this.sprites.load();

    window.addEventListener("resize", () => this.resize());
    this.resize();

    document.addEventListener("visibilitychange", () => {
      if (document.visibilityState === "hidden") this.saveNow();
    });
  }

  // ------------------------------------------------------------- sauvegarde

  private applySave(save: SaveData): void {
    this.player.x = save.player.x;
    this.player.y = save.player.y;
    this.player.level = save.player.level;
    this.player.xp = save.player.xp;
    this.houseLevel = save.house.level;
    this.player.houseLevel = this.houseLevel;
    this.player.hp = Math.max(1, Math.min(save.player.hp, this.player.maxHp));
    this.inventory = save.inventory;
    this.welcome = save.quests.welcome;
    this.voyage = save.quests.voyage;
    this.talkedTo = new Set(save.flags.talkedTo);
    this.seenSkillToast = save.flags.seenSkillToast;
    this.boatUnlocked = save.flags.boatUnlocked;
    this.seen = new Set(save.flags.seen);
    this.nodesTaken = save.nodesTaken;
    this.spawnsKilled = save.spawnsKilled;
    this.settings = save.settings;
    this.currentMapId = save.currentMap;
    if (this.houseLevel > 1) this.maps.maison = new HomeInterior(this.houseLevel);
    this.applySettings();
  }

  /** Demande une sauvegarde : écrite par l'autosave, jamais dans la frame. */
  private requestSave(): void {
    this.saveDirty = true;
  }

  private saveNow(): void {
    this.saveDirty = false;
    this.saveManager.save({
      currentMap: this.currentMapId,
      player: {
        x: this.player.x,
        y: this.player.y,
        hp: this.player.hp,
        level: this.player.level,
        xp: this.player.xp
      },
      inventory: this.inventory,
      house: { level: this.houseLevel },
      quests: { welcome: this.welcome, voyage: this.voyage },
      nodesTaken: this.nodesTaken,
      spawnsKilled: this.spawnsKilled,
      flags: {
        talkedTo: [...this.talkedTo],
        seenSkillToast: this.seenSkillToast,
        boatUnlocked: this.boatUnlocked,
        seen: [...this.seen]
      },
      settings: this.settings
    });
  }

  private applySettings(): void {
    this.audio.muted = !this.settings.sound;
    this.audio.vibrationEnabled = this.settings.vibration;
    this.inventoryPanel.settings = this.settings;
  }

  private toggleSetting(key: "sound" | "vibration"): void {
    this.settings[key] = !this.settings[key];
    this.applySettings();
    this.audio.play("pickup");
    this.saveNow();
  }

  // ---------------------------------------------------------------- cartes

  /** Peuple la carte courante : PNJ, points d'apparition, ressources. */
  private enterMap(id: MapId, spawnAt: { x: number; y: number } | null, announce = true): void {
    this.currentMapId = id;
    this.map = this.maps[id];
    this.npcs.length = 0;
    this.spawns.length = 0;
    this.nodes.length = 0;
    this.bubbles.clear();
    this.floatingTexts.length = 0;
    this.portalLock = PORTAL_LOCK;

    if (spawnAt) {
      this.player.x = spawnAt.x;
      this.player.y = spawnAt.y;
    }
    // Position incohérente avec la carte : retour au point d'apparition
    if (this.map.collides(this.player.x, this.player.y, this.player.radius)) {
      this.player.x = this.map.spawn.x;
      this.player.y = this.map.spawn.y;
    }

    if (id === "guilis") this.populateGuilis();
    else if (id === "dodo") this.populateDodo();

    this.worldMap.unlocked = new Set<MapId>(
      this.boatUnlocked ? ["guilis", "dodo"] : ["guilis"]
    );

    // Le nom du lieu ne s'affiche qu'à la première visite
    if (announce && this.firstTime(`map:${id}`)) {
      this.mapTitle = { text: this.map.displayName, until: this.elapsed + 2.5 };
    }
  }

  private populateGuilis(): void {
    const m = this.maps.guilis;
    // Placeholder marron en attendant le sprite de marmotte
    this.npcs.push(
      new Npc("marmotte", 22 * TILE, 9 * TILE, "Grosse Marmotte", MARMOTTE_INTRO, "#8a6242", "#3a2617")
    );
    const points: Array<[MonsterKindId, number, number]> = [
      ["chatouilleux", 13 * TILE, 16 * TILE],
      ["chatouilleux", 28 * TILE, 15 * TILE],
      ["chatouilleux", 12 * TILE, 9.5 * TILE],
      ["chatouilleux", 25 * TILE, 18 * TILE],
      ["pincefort", 5.5 * TILE, 12 * TILE],
      ["pincefort", 34.5 * TILE, 12 * TILE],
      ["pincefort", 24 * TILE, 20.5 * TILE],
      ["piquotin", 13 * TILE, 7 * TILE],
      ["piquotin", 28.5 * TILE, 16.5 * TILE]
    ];
    this.addSpawns("guilis", points);
    m.algaeSpots.forEach((s, i) =>
      this.nodes.push({ key: `guilis:algue:${i}`, kind: "algue", x: s.x, y: s.y })
    );
    m.oysterSpots.forEach((s, i) =>
      this.nodes.push({ key: `guilis:huitre:${i}`, kind: "huitre", x: s.x, y: s.y })
    );
  }

  private populateDodo(): void {
    const m = this.maps.dodo;
    // Placeholder rose en attendant le sprite de chouette
    this.npcs.push(
      new Npc(
        "chouette",
        5.5 * TILE,
        20.5 * TILE,
        "Petite chouette qui chante",
        CHOUETTE_INTRO,
        "#e8a0c4",
        "#5a2a44"
      )
    );
    const points: Array<[MonsterKindId, number, number]> = [
      ["pincefort", 9 * TILE, 14 * TILE],
      ["pincefort", 18 * TILE, 22 * TILE],
      ["pincefort", 30 * TILE, 14 * TILE],
      ["piquotin", 10.5 * TILE, 6 * TILE],
      ["piquotin", 30.5 * TILE, 18 * TILE],
      ["piquotin", 22 * TILE, 6 * TILE],
      // Gloutonets autour de la lagune, espacés d'au moins 6 tuiles
      ["gloutonet", 14 * TILE, 12 * TILE],
      ["gloutonet", 22 * TILE, 12 * TILE],
      ["gloutonet", 14 * TILE, 18 * TILE],
      ["gloutonet", 22 * TILE, 18 * TILE]
    ];
    this.addSpawns("dodo", points);
    m.sugarSpots.forEach((s, i) =>
      this.nodes.push({ key: `dodo:sucrebulle:${i}`, kind: "sucrebulle", x: s.x, y: s.y })
    );
  }

  /** Crée les points d'apparition en tenant compte des morts déjà enregistrées. */
  private addSpawns(mapId: string, points: Array<[MonsterKindId, number, number]>): void {
    const now = Date.now();
    points.forEach(([kind, x, y], i) => {
      const key = `${mapId}:${i}`;
      const killedAt = this.spawnsKilled[key] ?? 0;
      const remaining =
        killedAt && killedAt <= now ? MONSTER_KINDS[kind].respawn - (now - killedAt) / 1000 : 0;
      const spawn: SpawnPoint = {
        key,
        kind,
        x,
        y,
        monster: remaining > 0 ? null : this.makeMonster(kind, x, y),
        timer: Math.max(0, remaining)
      };
      if (remaining <= 0) delete this.spawnsKilled[key];
      this.spawns.push(spawn);
    });
  }

  private makeMonster(kind: MonsterKindId, x: number, y: number): Monster {
    const m = new Monster(kind, x, y);
    if (kind === "gloutonet") {
      m.onShoot = (sx, sy, dx, dy) => this.bubbles.spawn(sx, sy, dx, dy);
    }
    return m;
  }

  /** Voyage en bateau : fondu au noir puis changement de carte. */
  private travelTo(to: MapId): void {
    this.audio.play("travel");
    this.startFade(() => {
      const target = to === "dodo" ? this.maps.dodo.spawn : this.maps.guilis.boatSpot;
      this.enterMap(to, { x: target.x, y: target.y - TILE });
      // Étape 2 : première arrivée chez les Ronrons
      if (to === "dodo" && this.voyage.stage === "active" && this.voyage.step === 1) {
        this.voyage.step = 2;
        this.showHint("Trouve la Petite chouette sur le ponton !", 4);
      }
      this.saveNow();
    });
  }

  private startFade(action: () => void): void {
    this.fade = FADE_DURATION;
    this.fadeAction = action;
  }

  // ---------------------------------------------------------------- combat

  private handleAttack(): void {
    if (this.paused) return;
    if (!this.player.attack()) return;
    const range = this.player.radius + 26;
    // Une attaque fait aussi éclater les bulles à portée
    if (this.bubbles.popNear(this.player.x, this.player.y, range) > 0) {
      this.audio.play("pop");
    }
    for (const spawn of this.spawns) {
      const m = spawn.monster;
      if (!m || !m.alive) continue;
      const dx = m.x - this.player.x;
      const dy = m.y - this.player.y;
      const dist = Math.hypot(dx, dy);
      const half = Math.max(m.def.width, m.def.height) / 2;
      const facingDot = (dx * this.player.facing.x + dy * this.player.facing.y) / (dist || 1);
      if (dist < range + half && facingDot > -0.2) {
        m.takeHit(this.player.force, this.player.x, this.player.y);
        this.audio.play(m.alive ? "hit" : "kill");
        if (!m.alive) this.onMonsterKilled(spawn);
      }
    }
  }

  private handleDash(): void {
    if (this.paused) return;
    if (this.player.tryDash()) this.audio.play("dash");
  }

  private onMonsterKilled(spawn: SpawnPoint): void {
    const m = spawn.monster;
    if (!m) return;
    const def = MONSTER_KINDS[spawn.kind];
    this.addFloatingText(m.x, m.y - 18, `+${def.xp} XP`);
    const gained = this.player.addXp(def.xp);
    this.gainItem(rollLoot(spawn.kind), 1);

    if (this.welcome.stage === "active" && spawn.kind === "chatouilleux" && this.welcome.kills < QUEST_TARGET) {
      this.welcome.kills++;
      this.showHint(`Chatouilleux ${this.welcome.kills}/${QUEST_TARGET}`, 4);
      this.controls.inventoryBadge = true;
    }
    if (this.voyage.stage === "active" && this.voyage.step === 2 && spawn.kind === "gloutonet" && this.voyage.gloutonets < VOYAGE_GLOUTONETS) {
      this.voyage.gloutonets++;
      this.showHint(`Gloutonets ${this.voyage.gloutonets}/${VOYAGE_GLOUTONETS}`, 4);
      this.controls.inventoryBadge = true;
    }
    if (gained > 0) this.onLevelUp();
    spawn.monster = null;
    spawn.timer = def.respawn;
    this.spawnsKilled[spawn.key] = Date.now();
    this.requestSave();
  }

  private onLevelUp(): void {
    this.banner = { text: `Niveau ${this.player.level} !`, until: this.elapsed + 1.5 };
    this.controls.inventoryBadge = true;
    this.audio.play("levelUp");
    this.requestSave();
    if (this.player.skillUnlocked && !this.seenSkillToast) {
      this.seenSkillToast = true;
      this.showHint("Nouvelle capacité : Propulsion ! Maintiens ⚔ puis relâche.", 5);
    }
  }

  private gainItem(id: ItemId, n: number): void {
    addItem(this.inventory, id, n);
    this.controls.inventoryBadge = true;
    this.audio.play("pickup");
    if (this.welcome.stage === "active" && id === "coquillage" && this.welcome.shells < QUEST_TARGET) {
      this.welcome.shells = Math.min(QUEST_TARGET, this.welcome.shells + n);
      this.showHint(`Coquillages ${this.welcome.shells}/${QUEST_TARGET}`, 4);
    } else if (this.voyage.stage === "active" && this.voyage.step === 2 && id === "sucrebulle" && this.voyage.sucrebulle < VOYAGE_SUCREBULLE) {
      this.voyage.sucrebulle = Math.min(VOYAGE_SUCREBULLE, this.voyage.sucrebulle + n);
      this.showHint(`Sucrebulle ${this.voyage.sucrebulle}/${VOYAGE_SUCREBULLE}`, 4);
    } else {
      this.showHint(`${ITEMS[id].name} +${n} 🎒`, 2.5);
    }
  }

  private consumeItem(id: ItemId): boolean {
    const def = ITEMS[id];
    if (def.heal === 0) return false;
    if (this.player.hp >= this.player.maxHp) return false;
    if (!removeItem(this.inventory, id, 1)) return false;
    this.player.hp =
      def.heal === -1 ? this.player.maxHp : Math.min(this.player.maxHp, this.player.hp + def.heal);
    this.audio.play("pickup");
    this.requestSave();
    return true;
  }

  // ------------------------------------------------------------- interface

  get paused(): boolean {
    return (
      this.dialogue.open ||
      this.inventoryPanel.open ||
      this.worldMap.open ||
      this.housePanel.open ||
      this.fade > 0
    );
  }

  private toggleInventory(): void {
    if (this.dialogue.open || this.worldMap.open || this.housePanel.open || this.fade > 0) return;
    this.inventoryPanel.toggle();
    this.audio.play("ui");
    if (this.inventoryPanel.open) this.controls.inventoryBadge = false;
  }

  private handleTap(sx: number, sy: number): void {
    if (this.fade > 0) return;
    if (this.dialogue.open) {
      this.dialogue.advance();
      this.audio.play("dialogue");
      if (!this.dialogue.open) {
        const action = this.onDialogueEnd;
        this.onDialogueEnd = null;
        action?.();
        this.saveNow();
      }
      return;
    }
    if (this.worldMap.open) {
      this.worldMap.handleTap(sx, sy);
      return;
    }
    if (this.housePanel.open) {
      this.housePanel.handleTap(sx, sy);
      return;
    }
    if (this.inventoryPanel.open) {
      this.inventoryPanel.handleTap(sx, sy);
      return;
    }

    const wx = this.camera.x + sx / this.scale;
    const wy = this.camera.y + sy / this.scale;

    // Meubles de la maison
    if (this.currentMapId === "maison") {
      const home = this.maps.maison;
      if (this.nearTap(wx, wy, home.bed)) {
        this.player.hp = this.player.maxHp;
        this.audio.play("sleep");
        this.showHint("Poulpette a fait une bonne sieste 💤", 2.5);
        this.saveNow();
        return;
      }
      if (this.nearTap(wx, wy, home.workbench)) {
        this.housePanel.show();
        this.audio.play("ui");
        return;
      }
    }

    for (const npc of this.npcs) {
      if (npc.hitTest(wx, wy)) {
        const dist = Math.hypot(npc.x - this.player.x, npc.y - this.player.y);
        if (dist < TILE * 2.5) {
          if (npc.id === "marmotte") this.talkToMarmotte(npc);
          else this.talkToChouette(npc);
        } else {
          this.showHint(`Approche-toi de ${npc.name} pour lui parler`, 2.5);
        }
        return;
      }
    }
  }

  /** Le tap vise-t-il un meuble proche de Poulpette ? */
  private nearTap(wx: number, wy: number, target: { x: number; y: number }): boolean {
    if (Math.hypot(wx - target.x, wy - target.y) > TILE) return false;
    return Math.hypot(this.player.x - target.x, this.player.y - target.y) < TILE * 2.5;
  }

  private talkToMarmotte(npc: Npc): void {
    this.talkedTo.add(npc.id);
    this.audio.play("dialogue");
    // Quête tutoriel
    if (this.welcome.stage === "none") {
      this.dialogue.show(npc.name, MARMOTTE_INTRO);
      this.onDialogueEnd = () => {
        this.welcome.stage = "active";
        this.welcome.kills = 0;
        this.welcome.shells = Math.min(this.inventory.coquillage ?? 0, QUEST_TARGET);
        this.controls.inventoryBadge = true;
        this.showHint("Nouvelle quête : Bienvenue chez les Guilis (voir 🎒)", 4);
      };
      return;
    }
    if (this.welcome.stage === "active") {
      if (this.welcome.kills >= QUEST_TARGET && this.welcome.shells >= QUEST_TARGET) {
        this.dialogue.show(npc.name, MARMOTTE_TURN_IN);
        this.onDialogueEnd = () => {
          this.welcome.stage = "done";
          addItem(this.inventory, "beignet", 2);
          this.showHint("Récompense : 2 Beignets de Guili + 20 XP !", 4);
          this.controls.inventoryBadge = true;
          this.audio.play("quest");
          if (this.player.addXp(20) > 0) this.onLevelUp();
        };
      } else {
        this.dialogue.show(npc.name, MARMOTTE_IN_PROGRESS);
      }
      return;
    }

    // Quête du voyage
    if (this.voyage.stage === "none") {
      this.dialogue.show(npc.name, MARMOTTE_VOYAGE_START);
      this.onDialogueEnd = () => {
        this.voyage.stage = "active";
        this.voyage.step = 1;
        this.boatUnlocked = true;
        this.worldMap.unlocked = new Set<MapId>(["guilis", "dodo"]);
        this.controls.inventoryBadge = true;
        this.audio.play("quest");
        this.showHint("Nouvelle quête : Cap sur l'île des Ronrons (voir 🎒)", 4);
        if (this.player.addXp(25) > 0) this.onLevelUp();
      };
      return;
    }
    if (this.voyage.stage === "active") {
      // Il faut avoir vu Tonton Ronron (étape 4) ET avoir le sucrebulle en poche
      const hasSugar = (this.inventory.sucrebulle ?? 0) >= VOYAGE_SUCREBULLE;
      if (this.voyage.step >= 4 && !hasSugar) {
        this.dialogue.show(npc.name, MARMOTTE_MISSING_SUGAR);
        return;
      }
      if (this.voyage.step >= 4 && hasSugar) {
        this.dialogue.show(npc.name, MARMOTTE_VOYAGE_TURN_IN);
        this.onDialogueEnd = () => {
          this.voyage.stage = "done";
          this.voyage.step = 4;
          removeItem(this.inventory, "sucrebulle", VOYAGE_SUCREBULLE);
          addItem(this.inventory, "coquillage", 5);
          addItem(this.inventory, "perle", 3);
          this.controls.inventoryBadge = true;
          this.audio.play("quest");
          this.showHint("Récompense : 5 Coquillages, 3 Perles + 60 XP !", 4);
          if (this.player.addXp(60) > 0) this.onLevelUp();
        };
      } else {
        this.dialogue.show(npc.name, MARMOTTE_VOYAGE_PROGRESS);
      }
      return;
    }
    this.dialogue.show(npc.name, MARMOTTE_DONE);
  }

  private talkToChouette(npc: Npc): void {
    this.talkedTo.add(npc.id);
    this.audio.play("dialogue");
    if (this.voyage.stage !== "active") {
      this.dialogue.show(npc.name, CHOUETTE_DONE);
      return;
    }
    if (this.voyage.step <= 2 && !this.talkedTo.has("chouette_intro")) {
      this.talkedTo.add("chouette_intro");
      this.voyage.step = 2;
      this.dialogue.show(npc.name, CHOUETTE_INTRO);
      this.onDialogueEnd = () => {
        this.showHint("Le jardin de sucrebulle est au nord-est !", 4);
        this.controls.inventoryBadge = true;
      };
      return;
    }
    if (this.voyage.gloutonets >= VOYAGE_GLOUTONETS && this.voyage.sucrebulle >= VOYAGE_SUCREBULLE) {
      if (this.voyage.step < 3) {
        this.dialogue.show(npc.name, CHOUETTE_TURN_IN);
        this.onDialogueEnd = () => {
          this.voyage.step = 4;
          addItem(this.inventory, "perle", 1);
          addItem(this.inventory, "beignet", 2);
          this.controls.inventoryBadge = true;
          this.audio.play("quest");
          this.showHint("Rentre voir Guili avec le sucrebulle !", 4);
          if (this.player.addXp(40) > 0) this.onLevelUp();
        };
      } else {
        this.dialogue.show(npc.name, CHOUETTE_DONE);
      }
      return;
    }
    this.dialogue.show(npc.name, CHOUETTE_PROGRESS);
  }

  private upgradeHouse(): boolean {
    if (this.houseLevel >= HOUSE_MAX_LEVEL) return false;
    const next = HOUSE_UPGRADES.find((u) => u.level === this.houseLevel + 1);
    if (!next) return false;
    for (const c of next.cost) {
      if ((this.inventory[c.id as ItemId] ?? 0) < c.count) return false;
    }
    for (const c of next.cost) removeItem(this.inventory, c.id as ItemId, c.count);
    this.houseLevel = next.level;
    this.player.houseLevel = this.houseLevel;
    this.player.hp = this.player.maxHp;
    // La pièce s'agrandit : on régénère l'intérieur et on y replace Poulpette
    this.maps.maison = new HomeInterior(this.houseLevel);
    this.housePanel.open = false;
    this.audio.play("upgrade");
    this.startFade(() => {
      this.enterMap("maison", this.maps.maison.spawn, false);
      this.showHint(`Maison améliorée : ${next.name} !`, 4);
      this.saveNow();
    });
    return true;
  }

  /**
   * Vrai une seule fois par clé, pour de bon : les messages d'ambiance
   * (nom du lieu, entrée dans la maison, embarquement) ne se répètent pas
   * à chaque passage. Mémorisé dans la sauvegarde.
   */
  private firstTime(key: string): boolean {
    if (this.seen.has(key)) return false;
    this.seen.add(key);
    this.requestSave();
    return true;
  }

  private showHint(text: string, seconds: number): void {
    this.hint = { text, until: this.elapsed + seconds };
  }

  private addFloatingText(x: number, y: number, text: string): void {
    this.floatingTexts.push({ x, y, text, ttl: 0.8 });
  }

  private resize(): void {
    const dpr = Math.min(window.devicePixelRatio || 1, 2);
    this.width = window.innerWidth;
    this.height = window.innerHeight;
    this.canvas.width = Math.round(this.width * dpr);
    this.canvas.height = Math.round(this.height * dpr);
    this.ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
    // Pixel art : pas de lissage, sinon les sprites deviennent flous
    this.ctx.imageSmoothingEnabled = false;
    this.scale = this.height / (VISIBLE_TILES_Y * TILE);
    this.controls.layout(this.width, this.height);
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
    // Renseigné à chaque tick, y compris en pause : un panneau ouvert doit
    // recevoir tous les taps, boutons du HUD compris.
    this.controls.inputMode = this.dialogue.open || this.worldMap.open || this.housePanel.open || this.fade > 0
      ? "panel"
      : this.inventoryPanel.open
        ? "inventory"
        : "game";

    // Transition en cours : la bascule se fait au milieu du fondu
    if (this.fade > 0) {
      const before = this.fade;
      this.fade -= dt;
      // La carte bascule pile au milieu, quand l'écran est entièrement noir
      if (before > FADE_HALF && this.fade <= FADE_HALF && this.fadeAction) {
        const action = this.fadeAction;
        this.fadeAction = null;
        action();
      }
      this.updateCamera();
      return;
    }
    if (this.paused) return;
    if (this.portalLock > 0) this.portalLock -= dt;

    this.player.update(dt, this.controls.direction, this.map);
    for (const spawn of this.spawns) {
      if (spawn.monster) {
        spawn.monster.update(dt, this.player, this.map);
        if (!spawn.monster.alive) this.onMonsterKilled(spawn);
      } else {
        this.updateRespawn(spawn, dt);
      }
    }
    if (this.bubbles.update(dt, this.player, this.map)) this.audio.play("hurt");
    this.updateNodes();
    this.checkPortals();

    for (let i = this.floatingTexts.length - 1; i >= 0; i--) {
      const ft = this.floatingTexts[i];
      ft.ttl -= dt;
      ft.y -= 18 * dt;
      if (ft.ttl <= 0) this.floatingTexts.splice(i, 1);
    }

    if (this.player.hp <= 0) {
      this.player.x = this.map.respawn.x;
      this.player.y = this.map.respawn.y;
      this.player.hp = this.player.maxHp;
      this.player.invulnTimer = 2;
      this.audio.play("defeat");
      this.showHint(
        this.currentMapId === "dodo"
          ? "Poulpette reprend son souffle au ponton…"
          : "Poulpette se réveille chez elle…",
        3
      );
      this.requestSave();
    }

    this.autosaveTimer += dt;
    if (this.autosaveTimer >= AUTOSAVE_INTERVAL || this.saveDirty) {
      this.autosaveTimer = 0;
      this.saveNow();
    }

    this.controls.dashUnlocked = this.player.skillUnlocked;
    this.controls.dashCooldownFrac = Math.max(
      0,
      this.player.dashCooldown / this.player.dashCooldownMax
    );
    this.updateCamera();
  }

  private updateCamera(): void {
    const viewW = this.width / this.scale;
    const viewH = this.height / this.scale;
    const worldW = this.map.width * TILE;
    const worldH = this.map.height * TILE;
    // Carte plus petite que l'écran (intérieurs) : on centre au lieu de borner
    this.camera.x =
      worldW < viewW ? (worldW - viewW) / 2 : Math.max(0, Math.min(this.player.x - viewW / 2, worldW - viewW));
    this.camera.y =
      worldH < viewH ? (worldH - viewH) / 2 : Math.max(0, Math.min(this.player.y - viewH / 2, worldH - viewH));
  }

  /** Portails : porte de la maison, sortie, bateau. */
  private checkPortals(): void {
    if (this.portalLock > 0) return;
    const tile = this.map.get(Math.floor(this.player.x / TILE), Math.floor(this.player.y / TILE));
    if (tile !== Tile.Door && tile !== Tile.Exit && tile !== Tile.Boat) {
      this.portalArmed = true; // sortie de la tuile : le portail se réarme
      return;
    }
    if (!this.portalArmed) return;
    this.portalArmed = false;

    if (tile === Tile.Door) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("maison", this.maps.maison.spawn);
        // Les lignes d'ambiance ne se rejouent pas à chaque entrée ; la
        // version « maison améliorée » a droit à son propre passage.
        const key = this.houseLevel > 1 ? "home:upgraded" : "home:first";
        if (this.firstTime(key)) {
          this.dialogue.show(
            "Maison",
            this.houseLevel > 1 ? HOME_AMBIANCE_UPGRADED : HOME_AMBIANCE
          );
        }
        this.saveNow();
      });
    } else if (tile === Tile.Exit) {
      this.audio.play("portal");
      this.startFade(() => {
        this.enterMap("guilis", this.maps.guilis.doorSpawn);
        this.saveNow();
      });
    } else if (tile === Tile.Boat) {
      this.portalLock = PORTAL_LOCK * 3;
      this.pushBackFromBoat();
      if (!this.boatUnlocked) {
        this.dialogue.show("La Coquillette", BOAT_LOCKED);
        return;
      }
      this.audio.play("portal");
      if (this.firstTime("boat:depart")) {
        this.dialogue.show("La Coquillette", BOAT_DEPART);
        this.onDialogueEnd = () => this.worldMap.show(this.currentMapId);
      } else {
        // Ensuite, on va droit à la carte du monde
        this.worldMap.show(this.currentMapId);
      }
    }
  }

  /** Écarte Poulpette de la tuile du bateau, sans la pousser dans un mur. */
  private pushBackFromBoat(): void {
    const back = this.player.y - TILE * 0.8;
    if (!this.map.collides(this.player.x, back, this.player.radius)) this.player.y = back;
  }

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
      spawn.monster = this.makeMonster(spawn.kind, spawn.x, spawn.y);
      delete this.spawnsKilled[spawn.key];
    }
  }

  /** Ramassage au contact et repousse des ressources. */
  private updateNodes(): void {
    const now = Date.now();
    for (const node of this.nodes) {
      const takenAt = this.nodesTaken[node.key] ?? 0;
      if (takenAt !== 0) {
        // Date future = horloge de l'appareil reculée : on repousse tout de suite
        if (takenAt > now || now - takenAt >= REGROW_MS[node.kind]) {
          delete this.nodesTaken[node.key];
        }
        continue;
      }
      if (Math.hypot(node.x - this.player.x, node.y - this.player.y) < this.player.radius + 8) {
        this.nodesTaken[node.key] = now;
        if (node.kind === "algue") this.gainItem("algue", 1);
        else if (node.kind === "huitre") {
          this.gainItem(Math.random() < 0.3 ? "perle" : "coquillage", 1);
        } else {
          this.gainItem("sucrebulle", Math.random() < 0.2 ? 2 : 1);
        }
        this.saveNow();
      }
    }
  }

  // ------------------------------------------------------------------ rendu

  private render(): void {
    const ctx = this.ctx;
    ctx.fillStyle = this.currentMapId === "maison" ? "#0f1424" : TILE_COLORS[Tile.Water];
    ctx.fillRect(0, 0, this.width, this.height);

    ctx.save();
    ctx.scale(this.scale, this.scale);
    ctx.translate(-this.camera.x, -this.camera.y);

    this.drawMap(ctx);
    this.drawNodes(ctx);
    for (const npc of this.npcs) npc.draw(ctx, this.elapsed, this.sprites);
    for (const spawn of this.spawns) spawn.monster?.draw(ctx, this.sprites, this.elapsed);
    this.bubbles.draw(ctx, this.elapsed, this.sprites);
    this.player.draw(ctx, this.sprites);
    this.drawFloatingTexts(ctx);

    ctx.restore();

    this.drawHud(ctx);
    this.controls.draw(ctx);
    this.inventoryPanel.draw(
      ctx,
      this.width,
      this.height,
      this.inventory,
      this.player,
      this.welcome,
      this.voyage
    );
    this.housePanel.draw(ctx, this.width, this.height, this.houseLevel, this.inventory);
    this.worldMap.draw(ctx, this.width, this.height);
    this.dialogue.draw(ctx, this.width, this.height);

    // Fondu de transition : transparent -> noir (la carte bascule au plus
    // sombre) -> transparent. Un seul aller-retour, jamais deux.
    if (this.fade > 0) {
      const alpha = this.fade > FADE_HALF
        ? (FADE_DURATION - this.fade) / FADE_HALF // on assombrit
        : this.fade / FADE_HALF; // on éclaircit
      ctx.fillStyle = `rgba(0,0,0,${Math.min(1, alpha)})`;
      ctx.fillRect(0, 0, this.width, this.height);
    }
  }

  private drawMap(ctx: CanvasRenderingContext2D): void {
    const startX = Math.max(0, Math.floor(this.camera.x / TILE));
    const startY = Math.max(0, Math.floor(this.camera.y / TILE));
    const endX = Math.min(this.map.width, Math.ceil((this.camera.x + this.width / this.scale) / TILE) + 1);
    const endY = Math.min(this.map.height, Math.ceil((this.camera.y + this.height / this.scale) / TILE) + 1);

    for (let y = startY; y < endY; y++) {
      for (let x = startX; x < endX; x++) {
        const tile = this.map.get(x, y);
        const tileSprite = TILE_SPRITES[tile];
        const drawn =
          tileSprite !== undefined &&
          this.sprites.drawTile(ctx, tileSprite, x * TILE, y * TILE, TILE);
        if (!drawn) {
          ctx.fillStyle = TILE_COLORS[tile];
          ctx.fillRect(x * TILE, y * TILE, TILE + 1, TILE + 1);
        }
        if (tile === Tile.Flower && !drawn) {
          ctx.fillStyle = "#e577b0";
          ctx.fillRect(x * TILE + 13, y * TILE + 13, 6, 6);
        } else if (tile === Tile.Shallow) {
          // Ondulation : signale le ralentissement sans texte
          ctx.fillStyle = "rgba(255,255,255,0.16)";
          const w = 10 + Math.sin(this.elapsed * 2 + x + y) * 4;
          ctx.fillRect(x * TILE + 6, y * TILE + 14, w, 3);
        } else if (tile === Tile.Moss) {
          ctx.fillStyle = "rgba(255,255,255,0.09)";
          ctx.fillRect(x * TILE + 8, y * TILE + 8, 5, 5);
        } else if (tile === Tile.Door || tile === Tile.Exit) {
          if (!this.sprites.drawTile(ctx, "prop_door", x * TILE, y * TILE, TILE)) {
            ctx.fillStyle = "#e8c24a";
            ctx.fillRect(x * TILE + 22, y * TILE + 14, 4, 4);
          }
          // Flèche d'appel quand Poulpette est proche
          const near = Math.hypot(this.player.x - (x + 0.5) * TILE, this.player.y - (y + 0.5) * TILE) < TILE * 3;
          if (near && Math.floor(this.elapsed / 0.6) % 2 === 0) {
            ctx.fillStyle = "#ffffff";
            ctx.font = "bold 12px monospace";
            ctx.textAlign = "center";
            ctx.fillText("↑", (x + 0.5) * TILE, y * TILE - 4);
          }
        } else if (tile === Tile.Boat) {
          this.drawBoat(ctx, x, y);
        }
      }
    }

    if (this.currentMapId === "guilis") {
      if (!this.sprites.draw(ctx, "prop_house", 0, 18.5 * TILE, 7 * TILE)) {
        ctx.fillStyle = "#c0392b";
        ctx.fillRect(17 * TILE - 4, 6 * TILE - 10, 3 * TILE + 8, 12);
      }
      ctx.fillStyle = "#ffffff";
      ctx.font = "10px monospace";
      ctx.textAlign = "center";
      ctx.fillText("Maison de Poulpette", 18.5 * TILE, 6 * TILE - 16);
    } else if (this.currentMapId === "maison") {
      this.drawHomeDecor(ctx);
    }
  }

  private drawBoat(ctx: CanvasRenderingContext2D, tx: number, ty: number): void {
    const cx = (tx + 0.5) * TILE;
    const cy = (ty + 0.5) * TILE + Math.sin(this.elapsed * 2.6) * 2;
    if (this.sprites.draw(ctx, "prop_boat", 0, cx, cy)) {
      if (!this.boatUnlocked) {
        ctx.fillStyle = "#ffffff";
        ctx.font = "10px monospace";
        ctx.textAlign = "center";
        ctx.fillText("🔒", cx, cy - 16);
      }
      return;
    }
    // Coque
    ctx.fillStyle = "#7a4f2a";
    ctx.beginPath();
    ctx.moveTo(cx - 13, cy + 2);
    ctx.lineTo(cx + 13, cy + 2);
    ctx.lineTo(cx + 8, cy + 11);
    ctx.lineTo(cx - 8, cy + 11);
    ctx.closePath();
    ctx.fill();
    // Voile
    ctx.fillStyle = this.boatUnlocked ? "#f0f0e0" : "#9aa0a6";
    ctx.beginPath();
    ctx.moveTo(cx, cy - 14);
    ctx.lineTo(cx + 10, cy);
    ctx.lineTo(cx, cy);
    ctx.closePath();
    ctx.fill();
    if (!this.boatUnlocked) {
      ctx.fillStyle = "#ffffff";
      ctx.font = "10px monospace";
      ctx.textAlign = "center";
      ctx.fillText("🔒", cx, cy - 16);
    }
  }

  private drawHomeDecor(ctx: CanvasRenderingContext2D): void {
    const home = this.maps.maison;
    // Lit : sprite ou oreiller blanc sur la tuile rose
    if (!this.sprites.draw(ctx, "prop_bed", 0, 3 * TILE, 2.5 * TILE)) {
      ctx.fillStyle = "#ffffff";
      ctx.fillRect(2 * TILE + 4, 2 * TILE + 8, 10, 10);
    }
    // Établi : sprite ou petits outils gris
    if (!this.sprites.draw(ctx, "prop_workbench", 0, (home.width - 3) * TILE, 2.5 * TILE)) {
      ctx.fillStyle = "#b0b8c0";
      for (let i = 0; i < 3; i++) {
        ctx.fillRect((home.width - 4) * TILE + 6 + i * 10, 2 * TILE + 10, 6, 6);
      }
    }
    // Fenêtres selon le niveau de la maison
    for (let i = 0; i < home.windows; i++) {
      ctx.fillStyle = "#a8d8f0";
      ctx.fillRect((5 + i * 6) * TILE, 4, TILE, 18);
    }
    ctx.fillStyle = "rgba(255,255,255,0.75)";
    ctx.font = "10px monospace";
    ctx.textAlign = "center";
    ctx.fillText("lit", 2.5 * TILE + 16, 2 * TILE - 4);
    ctx.fillText("établi", (home.width - 3.5) * TILE, 2 * TILE - 4);
  }

  private drawNodes(ctx: CanvasRenderingContext2D): void {
    for (const node of this.nodes) {
      if ((this.nodesTaken[node.key] ?? 0) !== 0) continue;
      if (this.sprites.draw(ctx, NODE_SPRITES[node.kind], 0, node.x, node.y)) continue;
      const sway = Math.sin(this.elapsed * 2 + node.x) * 2;
      if (node.kind === "algue") {
        ctx.strokeStyle = "#2f8f3e";
        ctx.lineWidth = 3;
        ctx.beginPath();
        ctx.moveTo(node.x - 4, node.y + 8);
        ctx.quadraticCurveTo(node.x - 6 + sway, node.y - 4, node.x - 2 + sway, node.y - 10);
        ctx.moveTo(node.x + 4, node.y + 8);
        ctx.quadraticCurveTo(node.x + 6 + sway, node.y - 2, node.x + 2 + sway, node.y - 8);
        ctx.stroke();
      } else if (node.kind === "huitre") {
        ctx.fillStyle = "#cbb994";
        ctx.beginPath();
        ctx.ellipse(node.x, node.y, 9, 6, 0, 0, Math.PI * 2);
        ctx.fill();
        ctx.strokeStyle = "#8d7f66";
        ctx.lineWidth = 1.5;
        ctx.stroke();
      } else {
        // Sucrebulle : petit corail rose pétillant
        ctx.fillStyle = "#f2a3c7";
        ctx.beginPath();
        ctx.arc(node.x, node.y, 7, 0, Math.PI * 2);
        ctx.fill();
        ctx.fillStyle = "rgba(255,255,255,0.85)";
        ctx.beginPath();
        ctx.arc(node.x + sway, node.y - 10, 2.5, 0, Math.PI * 2);
        ctx.fill();
      }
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
    if (this.worldMap.open) return;
    // Cœurs : l'espacement se resserre quand Poulpette a beaucoup de PV
    const maxHp = this.player.maxHp;
    const spacing = Math.max(14, Math.min(24, (this.width * 0.45) / maxHp));
    ctx.font = `${Math.max(12, spacing - 4)}px monospace`;
    ctx.textAlign = "left";
    const heartSprite = this.sprites.has("ui_heart");
    for (let i = 0; i < maxHp; i++) {
      if (heartSprite) {
        this.sprites.draw(ctx, "ui_heart", i < this.player.hp ? 0 : 1, 22 + i * spacing, 24);
      } else {
        ctx.fillStyle = i < this.player.hp ? "#e64a4a" : "rgba(255,255,255,0.25)";
        ctx.fillText("♥", 14 + i * spacing, 32);
      }
    }
    ctx.fillStyle = "rgba(255,255,255,0.4)";
    ctx.font = "10px monospace";
    ctx.fillText(GAME_VERSION, 14, this.height - 10);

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

    // Nom de la carte à l'arrivée
    if (this.mapTitle && this.elapsed < this.mapTitle.until) {
      const fade = Math.min(1, (this.mapTitle.until - this.elapsed) / 0.6);
      ctx.fillStyle = `rgba(255,215,106,${fade})`;
      ctx.font = "bold 22px monospace";
      ctx.textAlign = "center";
      ctx.fillText(this.mapTitle.text, this.width / 2, this.height / 2 - 70);
    }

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
