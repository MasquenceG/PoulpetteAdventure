/**
 * TEXTES — INTERFACE ET MESSAGES COMMUNS À TOUTES LES CARTES
 *
 * Tout ce que le jeu affiche et qui n'appartient pas à une carte précise :
 * onglets et rubriques du Sac, fiche de Poulpette, réglages, bandeaux
 * génériques (niveau, objet ramassé, défaite), titres des boîtes de dialogue
 * partagées, panneau d'amélioration de la maison (en pause).
 * Les textes propres à une carte sont dans le fichier de la carte (guilis.ts,
 * dodo.ts, normandie.ts…), le journal de quêtes dans quetes.ts, les noms
 * d'objets dans objets.ts, l'écran « Fin » dans moselle.ts.
 *
 * RÈGLES (voir LISEZ-MOI.md) : ne jamais toucher aux noms des constantes (en
 * MAJUSCULES) ni aux ${…} des petites fonctions ; garder les apostrophes et
 * points de suspension typographiques.
 *
 * Rangement : boîte de dialogue -> bandeaux et messages génériques -> Sac
 * -> fiche de Poulpette et réglages -> maison (en pause).
 */

// ###########################################################################
// BOÎTE DE DIALOGUE ET TITRES PARTAGÉS
// ###########################################################################

/** Rappel affiché en bas à droite de chaque boîte de dialogue. */
export const DIALOGUE_CONTINUE = "toucher pour continuer";
/** Titre de la boîte quand Poulpette approche d'une porte fermée à clé (Appartement miteux, AirBnb humide). */
export const TITLE_DOOR_LOCKED = "Porte fermée";
/** Titre de la boîte de dialogue des départs en bus (Normandie, DLR, Audun-le-Tiche). */
export const TITLE_BUS = "Le Bus";

// ###########################################################################
// BANDEAUX ET MESSAGES GÉNÉRIQUES
// ###########################################################################

/** Quand : Poulpette tombe à 0 PV (partout sauf sur l'île du Dodo, voir dodo.ts). Bandeau. */
export const HINT_DEFEAT = "Poulpette se réveille chez elle…";
/** Quand : à chaque montée de niveau. Grand bandeau central. `level` = le nouveau niveau. */
export function bannerLevelUp(level: number): string {
  return `Niveau ${level} !`;
}
/** Quand : le premier niveau qui débloque la Propulsion est atteint. Bandeau. */
export const HINT_SKILL_UNLOCKED = "Nouvelle capacité : Propulsion ! Maintiens l'épée puis relâche.";
/** Quand : un monstre est vaincu. Texte flottant. `xp` = l'expérience gagnée. */
export function floatXp(xp: number): string {
  return `+${xp} XP`;
}
/** Quand : un objet est ramassé ou reçu (mini-sac dessiné au bout du bandeau). `name` = nom de l'objet, `count` = combien. */
export function hintItemGained(name: string, count: number): string {
  return `${name} +${count}`;
}
/** Quand : Poulpette tape un PNJ trop éloigné. Bandeau. `name` = le nom du PNJ. */
export function hintApproachNpc(name: string): string {
  return `Approche-toi de ${name} pour lui parler`;
}

// ###########################################################################
// SAC (onglets, rubriques, lignes)
// ###########################################################################

/** Noms des trois onglets du Sac. */
export const TAB_LABELS: Record<"sac" | "poulpette" | "quetes", string> = {
  sac: "Sac",
  poulpette: "Poulpette",
  quetes: "Quêtes"
};
/** Titre de la rubrique des objets légendaires. */
export const BAG_SECTION_LEGENDARY = "Objets légendaires";
/** Quand : le Sac est vide. */
export const BAG_EMPTY = "(vide pour l'instant…)";
/** Ligne d'un objet du Sac. `name` = nom de l'objet, `qty` = combien. */
export function bagItemLine(name: string, qty: number): string {
  return `${name} × ${qty}`;
}
/** Petite mention à droite d'un objet qui soigne tout (beignet). */
export const BAG_HEAL_ALL = "soigne tout";
/** Petite mention à droite d'un objet qui rend des PV. `heal` = nombre de PV. */
export function bagHealAmount(heal: number): string {
  return `+${heal} PV`;
}
/** Rappel en bas du Sac (version sans icône dessinée). */
export const BAG_CLOSE_FALLBACK = "toucher le sac pour fermer";
/** Rappel en bas du Sac, en deux morceaux autour de l'icône du sac : « toucher [sac] pour fermer ». */
export const BAG_CLOSE_BEFORE_ICON = "toucher";
export const BAG_CLOSE_AFTER_ICON = "pour fermer";

// ###########################################################################
// FICHE DE POULPETTE ET RÉGLAGES
// ###########################################################################

/** Niveau actuel. `level` = le niveau. */
export function statsLevel(level: number): string {
  return `Niveau ${level}`;
}
/** Quand : niveau maximum atteint (à la place de la barre d'expérience). */
export const STATS_LEVEL_MAX = "Niveau max (Alpha)";
/** Texte sous la barre d'expérience. `xp` = expérience actuelle, `next` = expérience du niveau suivant. */
export function statsXp(xp: number, next: number): string {
  return `${xp} / ${next} XP`;
}
/** Bonus de PV de la maison, après les PV max. `bonus` = PV gagnés grâce à la maison. */
export function statsHouseBonus(bonus: number): string {
  return ` (+${bonus} maison)`;
}
/** Ligne « PV max » (le cœur dessiné suit). `maxHp` = PV max. Conserver les espaces. */
export function statsMaxHpLabel(maxHp: number): string {
  return `PV max  : ${maxHp} `;
}
/** Ligne « PV max » en version texte seul (sans cœur dessiné). `bonusText` = la fin déjà composée (voir statsHouseBonus). */
export function statsMaxHpLabelFallback(maxHp: number, bonusText: string): string {
  return `PV max  : ${maxHp} ♥${bonusText}`;
}
/** Ligne « Force ». Conserver les espaces. */
export function statsForce(force: number): string {
  return `Force   : ${force}`;
}
/** Ligne « Vitesse ». */
export function statsSpeed(speed: number): string {
  return `Vitesse : ${speed}`;
}
/** Réglage du son. */
export const SETTING_SOUND = "Sons";
/** Réglage des vibrations. */
export const SETTING_VIBRATION = "Vibrations";
/** État d'un réglage (version sans interrupteur dessiné). */
export const SETTING_ON = "activé";
export const SETTING_OFF = "coupé";

// ###########################################################################
// MAISON DE POULPETTE : AMÉLIORATIONS (EN PAUSE)
// Le panneau n'est plus ouvert dans le jeu pour l'instant (l'établi affiche
// HINT_WORKBENCH_PAUSED, voir guilis.ts) ; ces textes attendent la réactivation.
// ###########################################################################

/** Nom de la maison selon son niveau (index = niveau ; le niveau 0 n'existe pas). */
export const HOUSE_NAMES = ["", "Cabane", "Maison douillette", "Maison de l'exploratrice"];
/** Nom et effets de l'amélioration vers le niveau 2. */
export const HOUSE_UPGRADE_2_NAME = "Maison douillette";
export const HOUSE_UPGRADE_2_EFFECTS = ["PV max +1", "Pièce agrandie et fenêtre"];
/** Nom et effets de l'amélioration vers le niveau 3. */
export const HOUSE_UPGRADE_3_NAME = "Maison de l'exploratrice";
export const HOUSE_UPGRADE_3_EFFECTS = ["PV max +2 (cumul +3)", "Propulsion rechargée en 2,2 s"];
/** Titre du panneau. `name` = nom de la maison actuelle. */
export function housePanelTitle(name: string): string {
  return `Maison — ${name}`;
}
/** Quand : la maison est au niveau maximum. */
export const HOUSE_PANEL_MAX = "Ta maison est au top ! ✓";
/** Prochaine amélioration. `name` = son nom. */
export function housePanelNext(name: string): string {
  return `Prochaine : ${name}`;
}
/** Un objet du coût de l'amélioration. `name` = nom de l'objet, `have` = en poche, `need` = nécessaires. */
export function housePanelCost(name: string, have: number, need: number): string {
  return `${name} ${have}/${need}`;
}
/** Un effet de l'amélioration (puce). `effect` = le texte de l'effet. */
export function housePanelEffect(effect: string): string {
  return `• ${effect}`;
}
/** Bouton d'amélioration. */
export const HOUSE_PANEL_UPGRADE = "Améliorer";
/** Quand : l'amélioration vient d'être faite. Bandeau. `name` = nom de la nouvelle maison. */
export function hintHouseUpgraded(name: string): string {
  return `Maison améliorée : ${name} !`;
}

// ###########################################################################
// ÉCRAN TITRE
// ###########################################################################

/** Quand : écran titre, repli du logo peint (titre du jeu en grandes lettres). */
export const TITLE_GAME_NAME = "PoulpetteAdventure";
/** Quand : écran titre, aucune sauvegarde. Bouton principal. */
export const TITLE_PLAY = "Jouer";
/** Quand : écran titre, une sauvegarde existe. Bouton principal. */
export const TITLE_CONTINUE = "Continuer";
/** Quand : écran titre, une sauvegarde existe. Second bouton : repartir de zéro. */
export const TITLE_NEW_GAME = "Nouvelle partie";
/** Quand : après un premier tap sur « Nouvelle partie ». Le bouton change de libellé ; un second tap efface la partie. */
export const TITLE_NEW_GAME_CONFIRM = "Effacer la partie ? Touche encore";
