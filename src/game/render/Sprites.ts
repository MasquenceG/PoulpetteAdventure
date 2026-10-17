/**
 * Banc de sprites : charge les planches livrées dans `public/assets/` et les
 * dessine, avec repli automatique sur les formes placeholder.
 *
 * Principe : le moteur ne charge **que** les fichiers déclarés dans
 * `public/assets/assets.json` (le registre de provenance rempli par la session
 * qui produit les assets). Tant qu'il est vide, aucune requête n'est émise et
 * le jeu tourne exactement comme en Alpha. Chaque livraison s'affiche donc sans
 * la moindre modification de code.
 *
 * Hors ligne : `assets.json` et les PNG sont servis depuis l'origine et
 * précachés par le service worker — aucun appel à un service externe.
 */

export interface SpriteDef {
  /** Nom du fichier dans `public/assets/`, identique à `assets-manifest.json`. */
  file: string;
  frames: number;
  frameWidth: number;
  frameHeight: number;
  /**
   * Taille dessinée, en unités monde. Un asset dessiné avec Aseprite l'est à
   * sa taille en jeu (1 pixel = 1 unité) : drawWidth = frameWidth, et le zoom
   * entier du canvas (`Game.resize`) le rend net, pixels réguliers. Les
   * assets encore issus de l'ancienne génération ont une résolution plus fine
   * que leur taille en jeu, d'où drawWidth < frameWidth pour eux.
   */
  drawWidth: number;
  drawHeight: number;
}

/**
 * Ce que le moteur sait dessiner. Les noms de fichiers doivent correspondre à
 * `public/assets/assets.json`. `dw`/`dh` : taille dessinée si elle diffère du
 * cadre de l'image.
 */
const S = (file: string, frames = 1, w = 32, h = 32, dw = w, dh = h): SpriteDef => ({
  file,
  frames,
  frameWidth: w,
  frameHeight: h,
  drawWidth: dw,
  drawHeight: dh
});

export const SPRITES = {
  // Personnages : planches horizontales de 4 frames (cadre en pixels), dessinées
  // à leur taille en jeu (cadre en unités monde, deux derniers nombres). Le
  // bas du personnage tombe au bas de son cercle de collision.
  // Poulpette : dessinée au pixel près avec Aseprite (assets-src/personnages/
  // poulpette/), cadre 48×48 = 48 unités, bas sur la ligne 36 (cercle de
  // collision : centre 24, rayon 12, voir Player.radius).
  poulpette_walk_down: S("poulpette_walk_down.png", 4, 48, 48, 48, 48),
  poulpette_walk_up: S("poulpette_walk_up.png", 4, 48, 48, 48, 48),
  poulpette_walk_side: S("poulpette_walk_side.png", 4, 48, 48, 48, 48),
  poulpette_idle: S("poulpette_idle.png", 4, 48, 48, 48, 48),
  poulpette_attack: S("poulpette_attack.png", 4, 48, 48, 48, 48), // vers le bas
  poulpette_attack_up: S("poulpette_attack_up.png", 4, 48, 48, 48, 48),
  poulpette_attack_side: S("poulpette_attack_side.png", 4, 48, 48, 48, 48), // vers la droite
  poulpette_dash: S("poulpette_dash.png", 4, 48, 48, 48, 48),
  // Monstres : 4 frames de trot (vue de face, miroir selon la direction).
  // Chat : dessine avec Aseprite (assets-src/monstres/chat/), native 144x144
  // (3x le detail, downscale plus-proche-voisin net), AFFICHE a 48x48 unites
  // inchangees, pattes sur la ligne 35 (MONSTER_KINDS.chat : centre 24,
  // rayon 11).
  monster_chat: S("monster_chat.png", 4, 144, 144, 48, 48),
  // Crabe : dessine avec Aseprite (assets-src/monstres/crabe/), native
  // 144x144 (3x le detail, downscale plus-proche-voisin net), AFFICHE a
  // 48x48 unites inchangees, pattes sur la ligne 34 (MONSTER_KINDS.crabe :
  // centre 24, rayon 10).
  monster_crabe: S("monster_crabe.png", 4, 144, 144, 48, 48),
  // Chat sauvage (Normandie) : dessine avec Aseprite (assets-src/monstres/
  // chat_sauvage/), meme construction que le Chat, natif 144x144, AFFICHE a
  // 48x48 unites, pattes sur la ligne 35 (MONSTER_KINDS.chat_sauvage : rayon 11).
  monster_chat_sauvage: S("monster_chat_sauvage.png", 4, 144, 144, 48, 48),
  // Mouette (Normandie) : dessinee avec Aseprite (assets-src/monstres/
  // mouette/), 4 frames de vol, natif 144x144, AFFICHEE a 48x48 unites, corps
  // centre sur le cercle de collision (MONSTER_KINDS.mouette : rayon 10).
  monster_mouette: S("monster_mouette.png", 4, 144, 144, 48, 48),
  // Pigeon grand-ducal et Renert (Luxembourg-Ville) : dessines avec Aseprite
  // (assets-src/monstres/pigeon/, renert/), natif 144x144 affiche a 48x48
  // unites ; pattes sur la ligne 34 (MONSTER_KINDS.pigeon : rayon 10) et 36
  // (renert : rayon 12).
  monster_pigeon: S("monster_pigeon.png", 4, 144, 144, 48, 48),
  monster_renert: S("monster_renert.png", 4, 144, 144, 48, 48),
  // Kehrbot et Chariot fou (DLR) : pas encore dessinés, planches non déclarées
  // dans assets.json (repli placeholder). Même gabarit que les autres monstres :
  // natif 144x144 affiché 48x48 unités, 4 frames.
  monster_kehrbot: S("monster_kehrbot.png", 4, 144, 144, 48, 48),
  monster_chariot_fou: S("monster_chariot_fou.png", 4, 144, 144, 48, 48),
  // Droguée, Guêpe de mirabelle (Audun-le-Tiche), Méduse et Touriste (Port de
  // Sóller) : dessinés avec Aseprite (assets-src/monstres/). Même gabarit :
  // natif 144x144 affiché 48x48, 4 frames.
  monster_droguee: S("monster_droguee.png", 4, 144, 144, 48, 48),
  monster_guepe_mirabelle: S("monster_guepe_mirabelle.png", 4, 144, 144, 48, 48),
  monster_meduse: S("monster_meduse.png", 4, 144, 144, 48, 48),
  monster_touriste: S("monster_touriste.png", 4, 144, 144, 48, 48),
  // Pas encore livré : planche non déclarée dans assets.json, repli placeholder
  fx_bubble: S("fx_bubble.png"),
  // PNJ : 4 frames d'attente (Grosse Marmotte respire, la chouette chante)
  // Grosse Marmotte : dessinee avec Aseprite (assets-src/personnages/marmotte/),
  // native 240x240 (3x le detail, downscale plus-proche-voisin net), AFFICHEE
  // a 80x80 unites inchangees, bas sur la ligne 52 (cercle de collision Npc :
  // centre 40, rayon 12).
  npc_marmotte: S("npc_marmotte.png", 4, 240, 240, 80, 80),
  // Petite chouette qui chante : dessinee avec Aseprite (assets-src/personnages/
  // chouette/), native 192x192 (3x le detail, downscale plus-proche-voisin
  // net), AFFICHEE a 64x64 unites inchangees, bas sur la ligne 44 (cercle de
  // collision Npc : centre 32, rayon 12).
  npc_chouette: S("npc_chouette.png", 4, 192, 192, 64, 64),
  // PNJ de Normandie : dessines avec Aseprite (assets-src/personnages/<pnj>/),
  // natif x3 (downscale plus-proche-voisin net), bas du personnage = centre du
  // cadre + rayon du Npc (12).
  // Geoffrey (Hall d'ESIGELEC) : natif 192x288, AFFICHE 64x96, bas ligne 60.
  npc_geoffrey: S("npc_geoffrey.png", 4, 192, 288, 64, 96),
  // Yoann (Boucherie) : natif 192x240, AFFICHE 64x80, bas ligne 52.
  npc_yoann: S("npc_yoann.png", 4, 192, 240, 64, 80),
  // Vache (pature) : 4 frames de marche de profil vers la droite (miroir par
  // Npc.draw), natif 192x192, AFFICHEE 64x64, sabots ligne 44.
  npc_vache: S("npc_vache.png", 4, 192, 192, 64, 64),
  // Dédé (Rotomagus) : serveur grand et dégingandé, natif 192x360, AFFICHE
  // 64x120, bas ligne 72.
  npc_dede: S("npc_dede.png", 4, 192, 360, 64, 120),
  // Charel (Clausen, derrière le comptoir) : jeune barman, natif 192x288,
  // AFFICHE 64x96, bas ligne 60.
  npc_charel: S("npc_charel.png", 4, 192, 288, 64, 96),
  // Petit-Choupisson (Belval) : jeune hérisson trapu, gabarit des PNJ
  // animaux (comme la chouette), natif 192x192, AFFICHE 64x64, bas ligne 44.
  npc_petit_choupisson: S("npc_petit_choupisson.png", 4, 192, 192, 64, 64),
  // Christof (Laboratoire mécatronique, DLR) : pas encore dessiné (repli
  // placeholder). Gabarit des PNJ humains (comme Geoffrey) : natif 192x288,
  // AFFICHE 64x96, bas ligne 60.
  npc_christof: S("npc_christof.png", 4, 192, 288, 64, 96),
  // Propriétaire (Dernier appartement) et Serveuse (Restaurant de paëlla) :
  // humains, gabarit de Christof ; Bébé-Poulpette (chambre 44) : petite
  // poulpette orange, gabarit des PNJ animaux (natif 192x192, AFFICHE 64x64).
  // Dessinés avec Aseprite (assets-src/personnages/).
  npc_proprietaire: S("npc_proprietaire.png", 4, 192, 288, 64, 96),
  npc_serveuse: S("npc_serveuse.png", 4, 192, 288, 64, 96),
  npc_bebe_poulpette: S("npc_bebe_poulpette.png", 4, 192, 192, 64, 64),
  // chatChoux et Choupisson (salon de la maison de la Moselle, dernière carte) :
  // humains, gabarit de Christof, dessinés avec Aseprite d'après la photo de
  // l'utilisateur (assets-src/personnages/chatchoux/, choupisson/) : ils se
  // tiennent la main d'une case à l'autre (chatchouxSpot / choupissonSpot).
  npc_chatchoux: S("npc_chatchoux.png", 4, 192, 288, 64, 96),
  npc_choupisson: S("npc_choupisson.png", 4, 192, 288, 64, 96),
  // Boulangère (« O PÉTRIN D'AUDUN », Audun-le-Tiche) et Glacier (stand
  // « Gelats Sóller », Port de Sóller) : dessinés avec Aseprite
  // (assets-src/personnages/boulangere/, glacier/), gabarit des PNJ humains :
  // natif 192x288, AFFICHE 64x96, bas ligne 60.
  npc_boulangere: S("npc_boulangere.png", 4, 192, 288, 64, 96),
  npc_glacier: S("npc_glacier.png", 4, 192, 288, 64, 96),
  // Tuiles
  // Cartes peintes : une image de fond par île, alignée sur sa grille de
  // tuiles et dessinée à la taille de la carte en unités monde (deux derniers
  // nombres). La grille garde les collisions.
  // Îles des Guilis et du Dodo, maison, Normandie et ses intérieurs :
  // dessinées avec Aseprite (assets-src/cartes/<carte>/), 1 pixel = 1 unité monde.
  map_guilis: S("map_guilis.png", 1, 1280, 768, 1280, 768),
  map_dodo: S("map_dodo.png", 1, 1152, 832, 1152, 832),
  map_maison: S("map_maison.png", 1, 448, 288, 448, 288), // pièce du niveau 1 (14×9)
  map_normandie: S("map_normandie.png", 1, 1920, 1408, 1920, 1408), // 60×44
  map_appartement: S("map_appartement.png", 1, 448, 288, 448, 288), // 14×9
  map_esigelec_hall: S("map_esigelec_hall.png", 1, 512, 320, 512, 320), // 16×10
  map_devoir_surveille: S("map_devoir_surveille.png", 1, 384, 288, 384, 288), // 12×9
  map_boucherie: S("map_boucherie.png", 1, 448, 288, 448, 288), // 14×9
  map_rotomagus: S("map_rotomagus.png", 1, 640, 416, 640, 416), // 20×13
  // Luxembourg-Ville et ses intérieurs (voir ROADMAP.md, Beta 1, fiche
  // « Luxembourg-Ville » pour les specs détaillées). La carte extérieure est
  // dessinée avec Aseprite (assets-src/cartes/luxembourg/) ; tant qu'un
  // intérieur n'est pas livré, son rendu par tuiles reste actif.
  map_luxembourg: S("map_luxembourg.png", 1, 1920, 1408, 1920, 1408), // 60×44
  // DLR (Allemagne) et ses intérieurs. La carte extérieure est dessinée avec
  // Aseprite (assets-src/cartes/dlr/) ; tant qu'un intérieur n'est pas livré,
  // son rendu par tuiles reste actif (`Game.ts::MAP_BACKGROUNDS`).
  map_dlr: S("map_dlr.png", 1, 1920, 1408, 1920, 1408), // 60×44
  map_labo_mecatronique: S("map_labo_mecatronique.png", 1, 640, 416, 640, 416), // 20×13
  map_airbnb_humide: S("map_airbnb_humide.png", 1, 448, 288, 448, 288), // 14×9
  map_clausen_bar: S("map_clausen_bar.png", 1, 512, 352, 512, 352), // 16×11
  map_appartement_miteux: S("map_appartement_miteux.png", 1, 448, 288, 448, 288), // 14×9
  map_appartement_miteux_chambre: S("map_appartement_miteux_chambre.png", 1, 320, 224, 320, 224), // 10×7
  // Audun-le-Tiche et ses trois intérieurs, dessinés avec Aseprite
  // (assets-src/cartes/audun/, hall_immeuble/, dernier_appartement/,
  // carrefour/) ; tant qu'une carte n'est pas livrée, son rendu par tuiles
  // reste actif (`Game.ts::MAP_BACKGROUNDS`).
  map_audun: S("map_audun.png", 1, 1536, 1152, 1536, 1152), // 48×36
  map_hall_immeuble: S("map_hall_immeuble.png", 1, 384, 256, 384, 256), // 12×8
  map_dernier_appartement: S("map_dernier_appartement.png", 1, 448, 288, 448, 288), // 14×9
  map_carrefour: S("map_carrefour.png", 1, 576, 384, 576, 384), // 18×12
  // Port de Sóller et ses trois intérieurs, dessinés avec Aseprite
  // (assets-src/cartes/soller/, hotel_soller/, chambre44/, restaurant_paella/).
  map_soller: S("map_soller.png", 1, 1920, 1408, 1920, 1408), // 60×44
  map_hotel_soller: S("map_hotel_soller.png", 1, 512, 352, 512, 352), // 16×11
  map_chambre44: S("map_chambre44.png", 1, 320, 224, 320, 224), // 10×7
  map_restaurant_paella: S("map_restaurant_paella.png", 1, 512, 352, 512, 352), // 16×11
  // Boulangerie d'Audun-le-Tiche (« O PÉTRIN D'AUDUN ») : dessinée avec Aseprite
  // (assets-src/cartes/boulangerie_audun/).
  map_boulangerie_audun: S("map_boulangerie_audun.png", 1, 448, 288, 448, 288), // 14×9
  // Est de la Moselle frontalière (dernière carte) et les huit pièces de la
  // maison : salon, couloir, chambre du couple, chambre de Poulpette, deuxième
  // chambre et bureau dessinés avec Aseprite (assets-src/cartes/<pièce>/) ;
  // la carte extérieure, le jardin et la salle de bain PAS encore (repli sur
  // le rendu par tuiles). Taille dessinée = taille de la carte en
  // unités monde (`Game.ts::MAP_BACKGROUNDS`). map_moselle est la plus grande
  // carte peinte du jeu (≈ 15 Mo décodée) : à vérifier sur Android milieu de gamme.
  map_moselle: S("map_moselle.png", 1, 2304, 1664, 2304, 1664), // 72×52
  map_salon_moselle: S("map_salon_moselle.png", 1, 768, 512, 768, 512), // 24×16
  map_jardin_moselle: S("map_jardin_moselle.png", 1, 1024, 768, 1024, 768), // 32×24
  map_couloir_moselle: S("map_couloir_moselle.png", 1, 704, 192, 704, 192), // 22×6
  map_chambre_couple: S("map_chambre_couple.png", 1, 576, 384, 576, 384), // 18×12
  map_chambre_poulpette: S("map_chambre_poulpette.png", 1, 448, 320, 448, 320), // 14×10
  map_deuxieme_chambre: S("map_deuxieme_chambre.png", 1, 448, 320, 448, 320), // 14×10
  map_bureau_moselle: S("map_bureau_moselle.png", 1, 448, 320, 448, 320), // 14×10
  map_salle_de_bain: S("map_salle_de_bain.png", 1, 384, 288, 384, 288), // 12×9

  tile_grass: S("tile_grass.png"),
  tile_flower: S("tile_flower.png"),
  tile_sand: S("tile_sand.png"),
  tile_water: S("tile_water.png"),
  tile_rock: S("tile_rock.png"),
  tile_pontoon: S("tile_pontoon.png"),
  tile_shallow: S("tile_shallow.png"),
  tile_reef: S("tile_reef.png"),
  tile_moss: S("tile_moss.png"),
  tile_floor: S("tile_floor.png"),
  tile_wall: S("tile_wall.png"),
  tile_rug: S("tile_rug.png"),
  // Décor
  prop_bed: S("prop_bed.png"),
  prop_workbench: S("prop_workbench.png"),
  prop_boat: S("prop_boat.png"),
  // Arrêt de bus (poteau + petit abri, sur une seule case) : dessiné avec
  // Aseprite (assets-src/objets/arret_bus/), 1 pixel = 1 unité. Le bas du
  // cadre tombe sur le bas de la case Tile.Bus (Game.ts::busDrawY), le haut
  // dépasse de 24 unités sur la case du dessus (vue 3/4).
  prop_bus: S("prop_bus.png", 1, 32, 56, 32, 56),
  // Veste de Choupisson sur la table du fond de Clausen (assets-src/objets/
  // table_cle/), 1 pixel = 1 unité : frame 0 avec la clé de l'Appartement
  // miteux, frame 1 sans (clé dans le Sac). Posée par le moteur sur la carte
  // peinte (Game.ts::drawPaintedMapOverlays).
  prop_table_cle: S("prop_table_cle.png", 2, 40, 32, 40, 32),
  // PC de chatChoux (Minecraft à l'écran) sur le bureau de l'AirBnb humide
  // (assets-src/objets/bureau_pc/), 1 pixel = 1 unité. Posé par le moteur sur
  // la carte peinte tant que pc_minecraft n'est pas dans le Sac
  // (Game.ts::drawPaintedMapOverlays).
  prop_bureau_pc: S("prop_bureau_pc.png", 1, 38, 32, 38, 32),
  // Clé de l'AirBnb humide sur la table de pique-nique de DLR (assets-src/
  // objets/pique_nique_cle/), 1 pixel = 1 unité. Posée par le moteur sur la
  // carte peinte tant que cle_airbnb n'est pas dans le Sac
  // (Game.ts::drawPaintedMapOverlays).
  prop_pique_nique_cle: S("prop_pique_nique_cle.png", 1, 28, 22, 28, 22),
  // Plant de tomate cerise sur l'étagère du rayon jardinerie du Carrefour
  // (assets-src/objets/plant_tomate/), 1 pixel = 1 unité. Posé par le moteur
  // sur la carte peinte tant que plant_tomate_cerise n'est pas dans le Sac
  // (Game.ts::drawPaintedMapOverlays).
  prop_plant_tomate: S("prop_plant_tomate.png", 1, 18, 20, 18, 20),
  // Paëlla de poulet sur la table du Restaurant de paella (assets-src/objets/
  // paella/), 1 pixel = 1 unité. Posée par le moteur sur la carte peinte tant
  // que paella_poulet n'est pas dans le Sac (Game.ts::drawPaintedMapOverlays).
  prop_paella: S("prop_paella.png", 1, 32, 22, 32, 22),
  // Stand de glace « Gelats Sóller » (Port de Sóller) : dessiné avec Aseprite
  // (assets-src/objets/stand_glace/). 1 pixel = 1 unité, emprise de 2 tuiles au sol
  // (64 de large) ; le bas du cadre tombe sur le bas des deux tuiles solides
  // (Soller.ts::stand), le haut (auvent) dépasse de 32 unités sur la rangée du
  // dessus (vue 3/4). Posé par le moteur sur la carte peinte, qui reste telle
  // quelle (Game.ts::drawGlaceStand).
  prop_stand_glace: S("prop_stand_glace.png", 1, 64, 64, 64, 64),
  prop_house: S("prop_house.png"),
  prop_door: S("prop_door.png"),
  // Ressources posées sur les cartes : résolution native, dessinées sur ~30 unités
  // Plant de cassonade : dessiné avec Aseprite
  // (assets-src/objets/node_cassonade/), natif
  // 90x90 = 3x les 30 unités affichées : avec le zoom entier du monde (3
  // pixels réels par unité sur le téléphone visé), 1 pixel natif = 1 pixel
  // de l'écran.
  node_cassonade: S("node_cassonade.png", 1, 90, 90, 30, 30),
  // Objets
  // Icônes du Sac : résolution native, dessinées sur 26 px d'écran (CSS)
  // Beignet et cassonade : dessinés avec Aseprite
  // (assets-src/objets/), natif 68x68 : 26 px CSS x densité 2,625
  // (téléphone visé) = 68 pixels réels, soit 1 pixel natif = 1 pixel de
  // l'écran.
  item_beignet: S("item_beignet.png", 1, 68, 68, 26, 26),
  item_cassonade: S("item_cassonade.png", 1, 68, 68, 26, 26),
  item_dst_math: S("item_dst_math.png", 1, 68, 68, 26, 26),
  item_terrine: S("item_terrine.png", 1, 68, 68, 26, 26),
  item_veste_choupisson: S("item_veste_choupisson.png", 1, 68, 68, 26, 26),
  item_cle_appartement: S("item_cle_appartement.png", 1, 68, 68, 26, 26),
  // Clé de l'AirBnb humide et PC avec Minecraft (DLR) : pas encore dessinés (repli pastille de couleur)
  item_cle_airbnb: S("item_cle_airbnb.png", 1, 68, 68, 26, 26),
  item_pc_minecraft: S("item_pc_minecraft.png", 1, 68, 68, 26, 26),
  // Audun-le-Tiche et Port de Sóller (dessinés avec Aseprite, assets-src/objets/)
  item_cle_boite_aux_lettres: S("item_cle_boite_aux_lettres.png", 1, 68, 68, 26, 26),
  item_lettre_hotel_soller: S("item_lettre_hotel_soller.png", 1, 68, 68, 26, 26),
  item_plant_tomate_cerise: S("item_plant_tomate_cerise.png", 1, 68, 68, 26, 26),
  item_paella_poulet: S("item_paella_poulet.png", 1, 68, 68, 26, 26),
  // Commerces facultatifs (Audun-le-Tiche, Port de Sóller) : dessinés avec Aseprite (assets-src/objets/)
  item_mirabelle: S("item_mirabelle.png", 1, 68, 68, 26, 26),
  item_tarte_mirabelle: S("item_tarte_mirabelle.png", 1, 68, 68, 26, 26),
  item_glace_orange: S("item_glace_orange.png", 1, 68, 68, 26, 26),
  // Interface pixel art (assets-src/ui/interface/, règles : assets-src/ui/
  // README.md) : dessinée en « pixels d'interface », affichés à un nombre
  // ENTIER de pixels réels (`src/game/ui/UiPixels.ts`, 3 sur le téléphone
  // visé) — jamais via `SpriteBank.draw` en unités monde. Taille dessinée =
  // taille de l'image : ces valeurs ne servent qu'au contrôle des dimensions.
  // Bouton du Sac : normal / appuyé / ouvert / ouvert appuyé.
  ui_bag_button: S("ui_bag_button.png", 4, 48, 48),
  ui_badge: S("ui_badge.png", 1, 14, 15), // pastille « nouveau »
  ui_frame: S("ui_frame.png", 1, 40, 40), // cadre 9 tranches (coins 12, bords 16)
  ui_tab: S("ui_tab.png", 2, 24, 26), // onglet 3 tranches : inactif / actif
  ui_tab_icons: S("ui_tab_icons.png", 3, 12, 12), // sac / Poulpette / quêtes
  ui_divider: S("ui_divider.png", 1, 16, 5), // séparateur : tige de laiton étirable
  ui_slot: S("ui_slot.png", 2, 20, 20), // case 9 tranches (coins 6) : normale / légendaire
  ui_bar: S("ui_bar.png", 2, 12, 10), // barre 3 tranches (bouts 4) : cadre / remplissage
  ui_toggle: S("ui_toggle.png", 2, 36, 18), // interrupteur : coupé / activé
  ui_marks: S("ui_marks.png", 4, 11, 11), // puce / coche / flèche / étincelle
  // HUD, deuxième passe (assets-src/ui/hud/) : mêmes règles.
  // Bouton d'attaque : normal / appuyé / maintien 1/3 / maintien 2/3 / chargé.
  ui_attack_button: S("ui_attack_button.png", 5, 72, 72),
  // Jauge de Propulsion autour du bouton (même cadre, même centre) : 0 à 12 perles / prête.
  ui_dash_ring: S("ui_dash_ring.png", 14, 72, 72),
  ui_stick_base: S("ui_stick_base.png", 1, 90, 90), // anneau du joystick
  ui_stick_knob: S("ui_stick_knob.png", 1, 24, 24), // pastille qui suit le pouce
  ui_heart: S("ui_heart.png", 2, 15, 14), // cœur de vie : plein / vide
  // Pictos : cadenas / zzz / étoile / étoile vide / flèche bas. Cadenas et zzz
  // sont aussi posés dans le monde (1 pixel = 1 unité, via SpriteBank.draw).
  ui_picto: S("ui_picto.png", 5, 12, 12),
  ui_hint: S("ui_hint.png", 1, 32, 26), // bandeau d'indice 3 tranches répétées (bouts 12)
  ui_nameplate: S("ui_nameplate.png", 1, 24, 19), // languette du nom, 3 tranches étirées (bouts 8)
  ui_close_button: S("ui_close_button.png", 2, 36, 36), // fermeture : normal / appuyé
  ui_button: S("ui_button.png", 2, 24, 40), // bouton vert 3 tranches étirées (bouts 10) : normal / appuyé
  // Carte du monde (voir ROADMAP.md, Beta 1, fiche « Carte du monde »,
  // section revue par pixel-artist le 28/09/2026) : dessinée dans l'espace du
  // monde, au zoom entier du jeu (`Game.scale`), pas étirée en plein écran —
  // 1 pixel = 1 unité, comme les cartes et Poulpette en jeu normal.
  // Fond : 960×432, 1 frame, dessiné à 1:1 centré (`WorldMapPanel.drawBackground`).
  world_map_bg: S("world_map_bg.png", 1, 960, 432, 960, 432),
  // Marqueurs PAR DESTINATION (choix de l'utilisateur) : 32×32 unités,
  // planche de 3 frames (normal/sélectionné/verrouillé), dessinés avec
  // Aseprite (assets-src/ui/carte_monde/).
  map_marker_guilis: S("map_marker_guilis.png", 3, 32, 32, 32, 32),
  map_marker_dodo: S("map_marker_dodo.png", 3, 32, 32, 32, 32),
  map_marker_normandie: S("map_marker_normandie.png", 3, 32, 32, 32, 32),
  map_marker_luxembourg: S("map_marker_luxembourg.png", 3, 32, 32, 32, 32),
  map_marker_dlr: S("map_marker_dlr.png", 3, 32, 32, 32, 32),
  // Audun-le-Tiche et Port de Sóller : pas encore dessinés (pastille placeholder)
  map_marker_audun: S("map_marker_audun.png", 3, 32, 32, 32, 32),
  map_marker_soller: S("map_marker_soller.png", 3, 32, 32, 32, 32),
  // Est de la Moselle frontalière : pas encore dessiné (pastille placeholder)
  map_marker_moselle: S("map_marker_moselle.png", 3, 32, 32, 32, 32),
  // Mini-Poulpette dédiée à la carte du monde (24×24, bas ligne 21, 4 frames
  // de respiration) ; sans elle, `WorldMapPanel` retombe sur `poulpette_idle`
  // à 1:1 (jamais réduite).
  map_poulpette: S("map_poulpette.png", 4, 24, 24, 24, 24),
  // Écran titre (assets-src/ui/titre/README.md) : pixels d'interface, posés
  // par `TitleScreen` (fond en « cover » à échelle entière, logo, étoiles).
  // Non livrés : l'écran titre garde ses placeholders.
  ui_titre_fond: S("ui_titre_fond.png", 1, 896, 416), // fond marin étoilé + île des Guilis
  ui_titre_logo: S("ui_titre_logo.png", 1, 320, 112), // logo « PoulpetteAdventure »
  ui_titre_etoile: S("ui_titre_etoile.png", 4, 7, 7) // étoile qui scintille (12 positions fixes)
} as const;

export type SpriteId = keyof typeof SPRITES;

/** Index de frame pour une animation en boucle. */
export function frameAt(elapsed: number, frames: number, fps = 8): number {
  if (frames <= 1) return 0;
  return Math.floor(elapsed * fps) % frames;
}

/** Index de frame pour une animation jouée une fois (attaque, dash). */
export function frameOnce(progress: number, frames: number): number {
  return Math.min(frames - 1, Math.max(0, Math.floor(progress * frames)));
}

interface LoadedSheet {
  def: SpriteDef;
  image: HTMLImageElement;
  ready: boolean;
}

export class SpriteBank {
  private sheets = new Map<SpriteId, LoadedSheet>();
  /** Vrai dès qu'au moins une planche est utilisable. */
  private anyReady = false;
  /** Fichiers présents dans le registre : partagé avec le banc de pantins. */
  readonly delivered = new Set<string>();

  /**
   * Lit le registre de provenance et précharge les planches qui y figurent.
   * Ne rejette jamais : sans assets, le jeu reste en mode placeholder.
   */
  async load(): Promise<void> {
    let delivered: string[];
    try {
      const res = await fetch("assets/assets.json", { cache: "no-cache" });
      if (!res.ok) return;
      const registry = (await res.json()) as { assets?: Record<string, unknown> };
      delivered = Object.keys(registry.assets ?? {});
    } catch {
      return; // registre absent ou illisible : mode placeholder
    }
    for (const file of delivered) this.delivered.add(file);
    if (delivered.length === 0) return;

    const byFile = new Map<string, SpriteId>();
    for (const id of Object.keys(SPRITES) as SpriteId[]) {
      byFile.set(SPRITES[id].file, id);
    }

    await Promise.all(
      delivered.map((file) => {
        const id = byFile.get(file);
        if (!id) return Promise.resolve(); // livré mais inconnu du moteur
        return this.loadOne(id);
      })
    );
  }

  private loadOne(id: SpriteId): Promise<void> {
    return new Promise((resolve) => {
      const def = SPRITES[id];
      const image = new Image();
      const sheet: LoadedSheet = { def, image, ready: false };
      image.onload = () => {
        // Une planche aux mauvaises dimensions serait dessinée de travers :
        // mieux vaut garder le placeholder (assets:check le signalera).
        if (image.width === def.frames * def.frameWidth && image.height === def.frameHeight) {
          sheet.ready = true;
          this.anyReady = true;
        }
        resolve();
      };
      image.onerror = () => resolve();
      image.src = `assets/${def.file}`;
      this.sheets.set(id, sheet);
    });
  }

  /** Une planche est-elle disponible ? */
  has(id: SpriteId): boolean {
    return this.sheets.get(id)?.ready === true;
  }

  /**
   * Image d'une planche prête (null sinon) : pour les découpes au pixel près
   * de l'interface (9 tranches, 3 tranches, voir `ui/UiPixels.ts`).
   */
  image(id: SpriteId): HTMLImageElement | null {
    const sheet = this.sheets.get(id);
    return sheet?.ready ? sheet.image : null;
  }

  get loaded(): boolean {
    return this.anyReady;
  }

  /**
   * Dessine une frame centrée sur (cx, cy) en unités monde.
   * Renvoie false si la planche n'est pas disponible : l'appelant dessine
   * alors son placeholder.
   */
  draw(
    ctx: CanvasRenderingContext2D,
    id: SpriteId,
    frame: number,
    cx: number,
    cy: number,
    flipX = false
  ): boolean {
    const sheet = this.sheets.get(id);
    if (!sheet?.ready) return false;
    const { frameWidth: w, frameHeight: h, frames, drawWidth: dw, drawHeight: dh } = sheet.def;
    const sx = (((frame % frames) + frames) % frames) * w;
    const dx = Math.round(cx - dw / 2);
    const dy = Math.round(cy - dh / 2);
    if (flipX) {
      ctx.save();
      ctx.translate(dx + dw, dy);
      ctx.scale(-1, 1);
      ctx.drawImage(sheet.image, sx, 0, w, h, 0, 0, dw, dh);
      ctx.restore();
    } else {
      ctx.drawImage(sheet.image, sx, 0, w, h, dx, dy, dw, dh);
    }
    return true;
  }

  /**
   * Dessine la partie visible d'une carte peinte étirée sur `worldW` x `worldH`.
   * Seul le rectangle vu par la caméra est échantillonné : sur mobile, faire
   * redimensionner l'image entière à chaque image coûterait pour rien.
   */
  drawBackground(
    ctx: CanvasRenderingContext2D,
    id: SpriteId,
    worldW: number,
    worldH: number,
    viewX: number,
    viewY: number,
    viewW: number,
    viewH: number
  ): boolean {
    const sheet = this.sheets.get(id);
    if (!sheet?.ready) return false;
    // Une carte peinte est faite pour une grille précise (sa taille dessinée =
    // la carte en unités monde) : une pièce agrandie par la maison serait
    // dessinée de travers. L'image elle-même peut être plus fine (1,5 à 3 px
    // par unité) : elle garde alors la résolution du dessin d'origine.
    if (sheet.def.drawWidth !== worldW || sheet.def.drawHeight !== worldH) return false;
    const kx = sheet.def.frameWidth / worldW;
    const ky = sheet.def.frameHeight / worldH;
    const x0 = Math.max(0, Math.floor(viewX * kx));
    const y0 = Math.max(0, Math.floor(viewY * ky));
    const x1 = Math.min(sheet.def.frameWidth, Math.ceil((viewX + viewW) * kx) + 1);
    const y1 = Math.min(sheet.def.frameHeight, Math.ceil((viewY + viewH) * ky) + 1);
    if (x1 <= x0 || y1 <= y0) return true;
    ctx.drawImage(sheet.image, x0, y0, x1 - x0, y1 - y0, x0 / kx, y0 / ky, (x1 - x0) / kx, (y1 - y0) / ky);
    return true;
  }

  /**
   * Dessine une tuile alignée sur la grille (coin haut-gauche).
   *
   * `variant` retourne la tuile horizontalement et/ou verticalement selon sa
   * position : une texture de sol répétée telle quelle sur toute la carte laisse
   * lire son motif en bandes, alors que quatre orientations tirées de la même
   * image suffisent à le casser — sans coûter un octet de plus.
   */
  drawTile(
    ctx: CanvasRenderingContext2D,
    id: SpriteId,
    x: number,
    y: number,
    size: number,
    variant = 0
  ): boolean {
    const sheet = this.sheets.get(id);
    if (!sheet?.ready) return false;
    const { frameWidth: w, frameHeight: h } = sheet.def;
    // +1 px comme les rectangles placeholder, pour ne pas laisser de liseré
    const d = size + 1;
    if (variant === 0) {
      ctx.drawImage(sheet.image, 0, 0, w, h, x, y, d, d);
      return true;
    }
    const flipX = (variant & 1) !== 0;
    const flipY = (variant & 2) !== 0;
    ctx.save();
    ctx.translate(flipX ? x + d : x, flipY ? y + d : y);
    ctx.scale(flipX ? -1 : 1, flipY ? -1 : 1);
    ctx.drawImage(sheet.image, 0, 0, w, h, 0, 0, d, d);
    ctx.restore();
    return true;
  }
}
