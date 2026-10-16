/**
 * DÉCORS D'AMBIANCE — une pensée de Poulpette par élément du décor peint.
 *
 * Quand : Poulpette tape sur l'élément (à portée, jamais à travers un PNJ, une
 * porte, un meuble de quête...) ; une boîte de dialogue d'UNE réplique
 * s'ouvre. Rien dans la sauvegarde, aucune quête. Les décors à plusieurs zones
 * (nénuphars, rochers, arbres jumeaux...) partagent la même entrée.
 * Zones et portée : `src/game/world/Decors.ts` (mêmes clés).
 *
 * TODO(narrative) : TOUTES les répliques ci-dessous sont PROVISOIRES (écrites
 * par le développeur pour que le mécanisme soit jouable). Le narrative-designer
 * les réécrit, en gardant les mêmes clés. ≤ 120 caractères chacune.
 */

export interface AmbianceText {
  /** Nom affiché au-dessus de la réplique (nom du décor). */
  readonly title: string;
  /** La réplique (une phrase, pensée de Poulpette). */
  readonly line: string;
}

export const AMBIANCE_TEXT = {
  // --- Île des Guilis ---
  chene_est: { title: "Le grand chêne", line: "Un chêne si large que même une pieuvre n'en ferait pas le tour avec ses huit bras." },

  // --- Île du Dodo ---
  nenuphars: { title: "Les nénuphars", line: "Des nénuphars qui flottent tranquillement. Poulpette envie leur façon de ne rien faire." },
  rochers_nord_ouest: { title: "Les gros rochers", line: "De gros rochers gris, bien au chaud au soleil. Ils ne bougeront pas d'ici, ça se voit." },
  arbres_jumeaux: { title: "Les arbres jumeaux", line: "Deux arbres presque identiques, côte à côte. On dirait qu'ils se racontent des histoires." },

  // --- Maison de Poulpette ---
  etagere_lit: { title: "L'étagère", line: "Une petite étagère au-dessus du lit, pleine de petits trésors rangés avec amour." },

  // --- Normandie, extérieur ---
  verger_pommiers: { title: "Le verger", line: "Des pommiers bien alignés. Ça sent la tarte avant même qu'elle soit au four." },
  rochers_est: { title: "Les rochers de l'est", line: "Quelques rochers perdus au milieu de la prairie. Les vaches n'en font pas grand cas." },
  coquelicots: { title: "Les coquelicots", line: "Un parterre de coquelicots, rouge vif sur l'herbe verte. Poulpette sourit sans savoir pourquoi." },

  // --- Normandie, appartement ---
  canape_anthracite: { title: "Le canapé", line: "Un canapé anthracite très sérieux. Il a l'air confortable quand même." },
  meuble_tele: { title: "Le meuble télé", line: "Le meuble télé est tout rangé. La télé, elle, n'a pas l'air d'avoir beaucoup servi." },
  carton_appartement: { title: "Le carton", line: "Un carton de déménagement pas tout à fait déballé. Il attend peut-être qu'on ait le temps." },

  // --- Normandie, hall d'ESIGELEC ---
  panneau_esigelec: { title: "Le panneau d'affichage", line: "Des tas de petits papiers épinglés. Poulpette n'y comprend pas grand-chose, mais c'est joli." },
  coin_salon_esigelec: { title: "Le coin salon", line: "Des fauteuils autour d'une table basse. Les élèves doivent y rêver avant les examens." },

  // --- Normandie, Rotomagus ---
  frigos_viande: { title: "Les frigos à viande", line: "De gros frigos qui ronronnent. Mieux vaut ne pas regarder ce qu'il y a dedans." },
  ardoise_menu: { title: "L'ardoise du menu", line: "L'ardoise du jour, écrite à la craie. Tout a l'air délicieux, surtout si on aime la viande." },
  etagere_bouteilles: { title: "Les bouteilles", line: "Des bouteilles bien alignées, étiquettes tournées vers la salle. Du beau travail." },

  // --- Luxembourg-Ville ---
  marelle_luxembourg: { title: "La marelle", line: "Une marelle dessinée à la craie sur les pavés. Poulpette hésite : huit bras, ça compte double ?" },
  carton_pizza: { title: "Le carton à pizza", line: "Un vieux carton à pizza traîne sur le sol. La croûte est plus dure qu'une coquille." },
  lit_sans_drap: { title: "Le lit sans drap", line: "Un lit sans drap, juste un matelas. Petit-Choupisson devait dormir comme il pouvait." },
  radiateur: { title: "Le radiateur", line: "Un radiateur bien froid. Poulpette frissonne rien qu'à le regarder." },
  carton_chambre: { title: "Le carton", line: "Un carton de déménagement, jamais ouvert. Il garde ses secrets." },

  // --- DLR ---
  panneaux_solaires: { title: "Les panneaux solaires", line: "Des rangées de panneaux solaires bleu nuit. Ils boivent la lumière toute la journée." },
  caisses_bleues: { title: "Les caisses bleues", line: "Des caisses bleues bien empilées et un extincteur au cas où. Ici, on pense à tout." },
  panneau_achtung: { title: "Le panneau et l'horloge", line: "Un panneau « ACHTUNG » et une horloge ponctuelle. Poulpette comprend : il faut faire attention." },
  coffret_electrique: { title: "Le coffret électrique", line: "Un coffret électrique qui bourdonne doucement. Mieux vaut ne pas y mettre un tentacule." },
  commode_rose: { title: "La commode rose", line: "Une commode rose un peu passée. Le tiroir du haut ne ferme plus tout à fait." },
  bibliotheque_airbnb: { title: "La bibliothèque", line: "Une bibliothèque pleine de livres qui sentent l'humidité. Poulpette n'ose pas les ouvrir." },
  flaque: { title: "La grande flaque", line: "Une belle flaque au milieu de la pièce. Poulpette est la seule ici à ne pas s'en plaindre." },

  // --- Audun-le-Tiche ---
  chevalement: { title: "Le chevalement", line: "Une haute tour de métal rouillé. Autrefois, elle descendait des mineurs au fond de la terre." },
  voie_ferree: { title: "La vieille voie ferrée", line: "De vieux rails à moitié enfouis dans la terre rouge. Plus aucun train ne passe par ici." },
  passage_pieton: { title: "Le passage piéton", line: "Un passage piéton bien blanc sur la route. Poulpette regarde à gauche, puis à droite, puis encore à gauche." },
  panneau_hall: { title: "Le panneau d'affichage", line: "Des annonces jaunies et des mots d'excuse pour l'ascenseur. Les voisins ont de la patience." },
  tache_humidite: { title: "La tache d'humidité", line: "Une grande tache sombre sur le sol. Poulpette la contourne, on n'est jamais trop prudent." },
  tapis_jonc: { title: "Le tapis d'entrée", line: "Un tapis de jonc tout râpé pour s'essuyer les pieds. Poulpette n'a pas de pieds, mais elle essaie." },
  fenetre_pluie: { title: "La fenêtre", line: "Il pleut dehors, tout doucement. Poulpette regarde les gouttes courir sur la vitre." },
  cartons_haut_gauche: { title: "Les cartons", line: "Des cartons empilés dans le coin. Ça doit faire un moment qu'ils attendent d'être rangés." },
  cartons_droite: { title: "Les cartons", line: "Encore des cartons, collés au mur. Le Propriétaire ne jette décidément rien." },
  rayon_epicerie: { title: "Le rayon épicerie", line: "Des boîtes, des paquets, des bocaux à perte de vue. Poulpette se sent toute petite." },
  rayon_boissons: { title: "Le rayon boissons", line: "Des bouteilles de toutes les couleurs. Poulpette préfère l'eau de mer, mais merci." },
  rayon_frais: { title: "Le rayon frais", line: "Un rayon bien froid, plein de yaourts et de fromages. Poulpette garde ses tentacules dans ses poches." },
  ardoise_boulangerie: { title: "L'ardoise", line: "« PAIN / TARTES » écrit à la craie, avec de petites volutes autour. Ça donne faim." },
  four_a_bois: { title: "Le four à bois", line: "Un four à bois qui ronfle doucement. L'odeur de pain chaud fait presque tourner la tête." },
  table_degustation: { title: "La table de dégustation", line: "Une petite table pour goûter les tartes. Il ne reste que quelques miettes, hélas." },

  // --- Port de Sóller ---
  parasol_plage: { title: "Le parasol", line: "Un parasol et une serviette posés sur le sable. Leur propriétaire est parti se baigner." },
  marelle_soller: { title: "La marelle", line: "Une marelle à la craie qui commence à s'effacer. Un petit saut, un autre, et hop." },
  canape_hotel: { title: "Le canapé vert", line: "Un canapé vert et une table basse, dans le hall. Rien n'est jamais déplacé, ici." },
  bar_hotel: { title: "Le bar", line: "Le bar de l'hôtel, tout brillant. Poulpette n'ose pas toucher aux verres." },
  reception_hotel: { title: "La réception", line: "Un grand comptoir de réception, tout en marbre. Personne derrière, pour l'instant." },
  ardoise_paella: { title: "L'ardoise", line: "« PAËLLA DEL DÍA » écrit en gros. Poulpette se souvient de la paëlla et rougit un peu." },
  poele_paella: { title: "La poêle à paëlla", line: "Une poêle immense, assez grande pour nourrir toute une île. L'odeur est irrésistible." },
  table_clients: { title: "La table des clients", line: "Une table de clients, encore remplie de miettes. Ils sont partis sans faire de bruit." },

  // --- Est de la Moselle frontalière, extérieur ---
  plaid_pique_nique: { title: "Le plaid de pique-nique", line: "Un plaid à carreaux bleus et blancs, posé dans l'herbe. Quelqu'un a prévu un goûter." },
  cabane_arbre: { title: "La cabane dans l'arbre", line: "Une petite cabane dans les branches. Poulpette aimerait bien s'y cacher un après-midi." },
  barque_ponton: { title: "La barque et le ponton", line: "Une barque attachée à un petit ponton. Elle tangue doucement dans le courant." },

  // --- Maison de la Moselle : salon ---
  etagere_salon: { title: "L'étagère à souvenirs", line: "Une étagère pleine de souvenirs. Chaque petit objet a sûrement une belle histoire." },
  fauteuil_vert: { title: "Le fauteuil vert", line: "Un fauteuil vert bien creusé, juste à la forme de quelqu'un. Il ne demande qu'à servir." },
  table_a_manger: { title: "La table à manger", line: "Une grande table pour manger tous ensemble. Ça sent les repas qui durent longtemps." },

  // --- Maison de la Moselle : jardin ---
  pommier_balancoire: { title: "Le pommier et sa balançoire", line: "Un pommier avec une balançoire. Poulpette se balance un instant, juste dans sa tête." },
  epouvantail: { title: "L'épouvantail", line: "Un épouvantail en chapeau de paille. Il surveille le potager avec beaucoup de sérieux." },
  plaid_raye: { title: "Le plaid rayé", line: "Un plaid rayé étendu sur les dalles. Un bon endroit pour lire, ou pour ne rien faire." },

  // --- Maison de la Moselle : couloir ---
  dessins_enfant: { title: "Les dessins d'enfant", line: "Des dessins d'enfant punaisés au mur. Un soleil, une maison, et même une pieuvre." },
  tableaux_paysages: { title: "Les tableaux", line: "De grands tableaux de paysages. Poulpette voyage un peu sans bouger." },
  fenetre_plante: { title: "La fenêtre", line: "Une fenêtre où la lumière traverse les feuilles d'une plante. Elle a l'air de bien se plaire." },

  // --- Maison de la Moselle : chambre du couple ---
  etagere_couple: { title: "L'étagère à souvenirs", line: "Quelques souvenirs rangés ici, de ceux qu'on garde près de soi. Poulpette n'y touche pas." },
  mur_photos: { title: "Le mur de photos", line: "Un mur couvert de photos de voyage. Poulpette se reconnaît presque dans certaines." },

  // --- Maison de la Moselle : chambre de Poulpette ---
  etagere_maritime: { title: "L'étagère maritime", line: "Des coquillages et un petit bateau. Cette chambre est faite pour une pieuvre." },
  hublot: { title: "Le hublot", line: "Un hublot rond, comme sur un bateau. Dehors, la mer est peut-être juste derrière." },
  pouf_bouee: { title: "Le pouf-bouée", line: "Un pouf en forme de bouée blanche. Poulpette s'y laisserait bien flotter jusqu'au matin." },

  // --- Maison de la Moselle : deuxième chambre ---
  toise_murale: { title: "La toise murale", line: "Des petits traits sur le mur, avec des dates. Petit-Choupisson a bien grandi." },
  pile_livres: { title: "La pile de livres", line: "Une pile de livres un peu penchée. Elle tient debout par la force de l'habitude." },
  petites_voitures: { title: "Les petites voitures", line: "Des petites voitures garées en désordre sur le sol. Vroum, fait Poulpette tout bas." },

  // --- Maison de la Moselle : bureau ---
  diplomes: { title: "Les diplômes", line: "Des diplômes bien encadrés. Poulpette est impressionnée par tant de belles écritures." },
  tableau_blanc: { title: "Le tableau blanc", line: "Un tableau blanc couvert de petits schémas. Poulpette n'ose pas l'effacer." },
  bibliotheque_bureau: { title: "La petite bibliothèque", line: "Une petite bibliothèque, pleine de livres sérieux. Certains ont même des marque-pages." },

  // --- Maison de la Moselle : salle de bain ---
  baignoire_canards: { title: "La baignoire", line: "Une baignoire avec des canards en plastique. Poulpette se sent chez elle." },
  peignoir: { title: "Le peignoir", line: "Un peignoir moelleux accroché à la patère. Poulpette y enfouirait bien huit bras." },
  etagere_flacons: { title: "L'étagère à flacons", line: "Des flacons de toutes les formes et de toutes les odeurs. Ça sent bon la lavande." }
} as const satisfies Record<string, AmbianceText>;

/** Identifiant d'un décor d'ambiance : les clés de `AMBIANCE_TEXT`. */
export type AmbianceDecorId = keyof typeof AMBIANCE_TEXT;
