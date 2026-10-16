/**
 * DÉCORS D'AMBIANCE — une pensée de Poulpette par élément du décor peint.
 *
 * Quand : Poulpette tape sur l'élément (à portée, jamais à travers un PNJ, une
 * porte, un meuble de quête...) ; une boîte de dialogue d'UNE réplique
 * s'ouvre. Rien dans la sauvegarde, aucune quête. Les décors à plusieurs zones
 * (nénuphars, rochers, arbres jumeaux...) partagent la même entrée.
 * Zones et portée : `src/game/world/Decors.ts` (mêmes clés).
 *
 * Voix : pensée de Poulpette, une phrase de 120 caractères maximum, ton cozy
 * et drôle, sans spoiler ni nom nouveau.
 */

export interface AmbianceText {
  /** Nom affiché au-dessus de la réplique (nom du décor). */
  readonly title: string;
  /** La réplique (une phrase, pensée de Poulpette). */
  readonly line: string;
}

export const AMBIANCE_TEXT = {
  // --- Île des Guilis ---
  chene_est: { title: "Le grand chêne", line: "Même avec huit bras, je n'en ferais pas le tour. Il doit abriter plein de secrets." },

  // --- Île du Dodo ---
  nenuphars: { title: "Les nénuphars", line: "Ils flottent sans se presser. Je prendrais bien des cours." },
  rochers_nord_ouest: { title: "Les gros rochers", line: "Tout ronds, tout tièdes. Un Guili pourrait s'y confondre !" },
  arbres_jumeaux: { title: "Les arbres jumeaux", line: "Deux arbres serrés l'un contre l'autre. On dirait qu'ils chuchotent." },

  // --- Maison de Poulpette ---
  etagere_lit: { title: "L'étagère", line: "Mes petits trésors, rangés juste au-dessus de mes rêves." },

  // --- Normandie, extérieur ---
  verger_pommiers: { title: "Le verger", line: "Des pommiers en rang d'oignons. Je sens déjà la tarte !" },
  rochers_est: { title: "Les rochers de l'est", line: "Des rochers posés là, au milieu des prés. Les vaches les regardent de travers." },
  coquelicots: { title: "Les coquelicots", line: "Rouge vif dans l'herbe : on dirait des petits bonnets de fête." },

  // --- Normandie, appartement ---
  canape_anthracite: { title: "Le canapé", line: "Un canapé gris très sérieux. Mais je le soupçonne d'être tout mou." },
  meuble_tele: { title: "Le meuble télé", line: "Pas une poussière sur l'écran. Il doit être regardé de loin." },
  carton_appartement: { title: "Le carton", line: "Un carton à moitié déballé. Le déménagement, c'est pour demain." },

  // --- Normandie, hall d'ESIGELEC ---
  panneau_esigelec: { title: "Le panneau d'affichage", line: "Des tas de papiers épinglés. Je n'y comprends rien, mais c'est bien rangé." },
  coin_salon_esigelec: { title: "Le coin salon", line: "Les fauteuils ont l'air d'avoir écouté beaucoup de soupirs." },

  // --- Normandie, Rotomagus ---
  frigos_viande: { title: "Les frigos à viande", line: "Ils ronronnent fort. Je ne les dérange pas." },
  ardoise_menu: { title: "L'ardoise du menu", line: "Le menu à la craie : ça sent la bonne cuisine, mais pas trop pour les pieuvres." },
  etagere_bouteilles: { title: "Les bouteilles", line: "Étiquettes toutes alignées. Quelqu'un a un sacré sens du détail." },

  // --- Luxembourg-Ville ---
  marelle_luxembourg: { title: "La marelle", line: "Une marelle ! Avec huit bras, je triche forcément un peu." },
  carton_pizza: { title: "Le carton à pizza", line: "Un carton vide qui sent encore le fromage. Hmm, il en reste une miette ?" },
  lit_sans_drap: { title: "Le lit sans drap", line: "Juste un matelas nu. Le confort, c'est pour plus tard." },
  radiateur: { title: "Le radiateur", line: "Froid comme un galet de mer. Brrr." },
  carton_chambre: { title: "Le carton", line: "Fermé, scotché, mystérieux. Je résiste à l'envie de le secouer." },

  // --- DLR ---
  panneaux_solaires: { title: "Les panneaux solaires", line: "Ils attrapent le soleil comme moi les crevettes : sans en perdre une miette." },
  caisses_bleues: { title: "Les caisses bleues", line: "Bien empilées, avec un extincteur à côté. Ici, on ne rigole pas avec l'ordre." },
  panneau_achtung: { title: "Le panneau et l'horloge", line: "ACHTUNG ! Je ne sais pas ce que ça veut dire, mais ça sonne très important." },
  coffret_electrique: { title: "Le coffret électrique", line: "Il bourdonne comme une grosse abeille. Je garde mes tentacules pour moi." },
  commode_rose: { title: "La commode rose", line: "Rose passé, tiroir qui bâille. Elle a eu une vie bien remplie." },
  bibliotheque_airbnb: { title: "La bibliothèque", line: "Des livres qui sentent le mouillé. Même les pages ont pris l'eau." },
  flaque: { title: "La grande flaque", line: "Une flaque, enfin ! Elle est à ma taille." },

  // --- Audun-le-Tiche ---
  chevalement: { title: "Le chevalement", line: "Une grande tour de fer rouillé qui regarde le ciel. Elle se souvient de quand elle travaillait." },
  voie_ferree: { title: "La vieille voie ferrée", line: "Ces rails mènent nulle part. Ou alors ils attendent juste un train très en retard." },
  passage_pieton: { title: "Le passage piéton", line: "Je regarde à gauche, à droite, puis encore à gauche. Une pieuvre prudente en vaut deux." },
  panneau_hall: { title: "Le panneau d'affichage", line: "« Ascenseur en panne », encore. Les voisins ont des nerfs de poulpe." },
  tache_humidite: { title: "La tache d'humidité", line: "Elle a la forme d'un nuage. Ou d'un très grand Guili ?" },
  tapis_jonc: { title: "Le tapis d'entrée", line: "Je m'essuie les ventouses, par politesse." },
  fenetre_pluie: { title: "La fenêtre", line: "Plic, ploc. Les gouttes font la course sur la vitre." },
  cartons_haut_gauche: { title: "Les cartons", line: "Une pile de cartons au garde-à-vous. Pas un ne dépasse." },
  cartons_droite: { title: "Les cartons", line: "Encore des cartons ! Ici, on garde tout, juste au cas où." },
  rayon_epicerie: { title: "Le rayon épicerie", line: "Des boîtes à n'en plus finir. Laquelle contient un beignet ?" },
  rayon_boissons: { title: "Le rayon boissons", line: "Des bouteilles de toutes les couleurs. Moi, je reste fidèle à l'eau de mer." },
  rayon_frais: { title: "Le rayon frais", line: "Un souffle glacé sur mes tentacules. Les fromages font la tête." },
  ardoise_boulangerie: { title: "L'ardoise", line: "« PAIN, TARTES » à la craie. Mon ventre a tout compris avant moi." },
  four_a_bois: { title: "Le four à bois", line: "Ça crépite, ça sent bon. J'y resterais jusqu'à la fournée suivante." },
  table_degustation: { title: "La table de dégustation", line: "Quelques miettes sont tombées. Je les compte, pour la science." },

  // --- Port de Sóller ---
  parasol_plage: { title: "Le parasol", line: "Un parasol, une serviette, personne dessous. Je garde la place au frais." },
  marelle_soller: { title: "La marelle", line: "À moitié effacée par le sable. Un petit saut, et hop !" },
  canape_hotel: { title: "Le canapé vert", line: "Un canapé vert pomme. Il me fait de l'œil depuis tout à l'heure." },
  bar_hotel: { title: "Le bar", line: "Les verres brillent tellement que j'y vois mon reflet. Coucou !" },
  reception_hotel: { title: "La réception", line: "Un beau comptoir pour sonner la petite cloche. Je tape, ou je ne tape pas ?" },
  ardoise_paella: { title: "L'ardoise", line: "Un plat du jour en grosses lettres. Mon estomac se met au garde-à-vous." },
  poele_paella: { title: "La poêle à paëlla", line: "Une poêle immense, taillée pour un festin de géants." },
  table_clients: { title: "La table des clients", line: "Les assiettes sont vides et les ventres pleins. Un bon signe." },

  // --- Est de la Moselle frontalière, extérieur ---
  plaid_pique_nique: { title: "Le plaid de pique-nique", line: "Un plaid à carreaux dans l'herbe. Il ne manque que les sandwichs." },
  cabane_arbre: { title: "La cabane dans l'arbre", line: "Une cabane perchée. Je l'imagine pleine de secrets et de rires." },
  barque_ponton: { title: "La barque et le ponton", line: "Elle tangue doucement, amarrée à son ponton. Je connais ce balancement." },

  // --- Maison de la Moselle : salon ---
  etagere_salon: { title: "L'étagère à souvenirs", line: "Chaque bibelot a l'air d'avoir une histoire. J'écouterais bien chacune." },
  fauteuil_vert: { title: "Le fauteuil vert", line: "Un fauteuil si creusé qu'il a gardé la forme d'un câlin." },
  table_a_manger: { title: "La table à manger", line: "Une table de fête, avec plein de chaises. Ça sent les rires et les seconds services." },

  // --- Maison de la Moselle : jardin ---
  pommier_balancoire: { title: "Le pommier et sa balançoire", line: "Une balançoire sous un pommier. Je me balance, juste dans ma tête." },
  epouvantail: { title: "L'épouvantail", line: "Bonjour, monsieur l'épouvantail. Vous faites un travail remarquable." },
  plaid_raye: { title: "Le plaid rayé", line: "Un plaid rayé sur les dalles chaudes. Je dirais : sieste obligatoire." },

  // --- Maison de la Moselle : couloir ---
  dessins_enfant: { title: "Les dessins d'enfant", line: "Un soleil, une maison... et une pieuvre ? Elle me ressemble un peu !" },
  tableaux_paysages: { title: "Les tableaux", line: "Des montagnes, des mers, des champs. Je voyage rien qu'en les regardant." },
  fenetre_plante: { title: "La fenêtre", line: "La lumière passe à travers les feuilles. La plante a l'air ravie." },

  // --- Maison de la Moselle : chambre du couple ---
  etagere_couple: { title: "L'étagère à souvenirs", line: "Des souvenirs rangés tout près du lit. Je ne les touche qu'avec les yeux." },
  mur_photos: { title: "Le mur de photos", line: "Des sourires, des paysages, des instants. Quel album géant !" },

  // --- Maison de la Moselle : chambre de Poulpette ---
  etagere_maritime: { title: "L'étagère maritime", line: "Un petit bateau et des bibelots de mer. Ici, la décoration me comprend." },
  hublot: { title: "Le hublot", line: "Un hublot rond ! On se croirait à bord d'un bateau." },
  pouf_bouee: { title: "Le pouf-bouée", line: "Un pouf en forme de bouée. Je flotte rien qu'en l'imaginant." },

  // --- Maison de la Moselle : deuxième chambre ---
  toise_murale: { title: "La toise murale", line: "Des petits traits, des dates : ça grandit vite, un petit garçon !" },
  pile_livres: { title: "La pile de livres", line: "Elle penche comme la tour de Pise. Surtout, personne ne respire." },
  petites_voitures: { title: "Les petites voitures", line: "Vroum, vroum ! Je les gare toutes en rang, avec mes huit bras." },

  // --- Maison de la Moselle : bureau ---
  diplomes: { title: "Les diplômes", line: "Des diplômes au mur, tout encadrés. Quelqu'un a beaucoup, beaucoup étudié." },
  tableau_blanc: { title: "Le tableau blanc", line: "Des flèches, des cases, des schémas. Je n'efface pas, on ne sait jamais." },
  bibliotheque_bureau: { title: "La petite bibliothèque", line: "Des livres sérieux avec des marque-pages. Un lecteur sérieux, lui aussi." },

  // --- Maison de la Moselle : salle de bain ---
  baignoire_canards: { title: "La baignoire", line: "Une baignoire et des canards : je suis chez moi !" },
  peignoir: { title: "Le peignoir", line: "Un peignoir moelleux. Il faudrait un deuxième peignoir pour mes huit bras." },
  etagere_flacons: { title: "L'étagère à flacons", line: "Des flacons de toutes les formes. Ça sent la lavande et le calme." }
} as const satisfies Record<string, AmbianceText>;

/** Identifiant d'un décor d'ambiance : les clés de `AMBIANCE_TEXT`. */
export type AmbianceDecorId = keyof typeof AMBIANCE_TEXT;
