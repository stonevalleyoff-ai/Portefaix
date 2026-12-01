extends RefCounted
# Portefaix — les règles du jeu, en un seul endroit (scripts/regles.gd)
# Tout ce qui se règle quand on équilibre le jeu est ici : la nuit, le corps, le portage, le bruit, la casse, la chose, le chat, le mobilier.

# le portail StoneValley, où sont les autres jeux et le compte : le menu y ramène
const PORTAIL := "https://stonevalleyoff-ai.github.io/"

# le réseau : l'hôte ouvre ce port (UDP), les autres le rejoignent par son adresse
const PORT := 24680
const JOUEURS_MAX := 6
# en ligne : ce qui aide deux joueurs à se trouver à travers leurs box (un serveur STUN public ; il ne voit pas la partie)
const STUN := ["stun:stun.l.google.com:19302"]

# la nuit : dix minutes de 22 h à 6 h ; la chose dort pendant le répit du début
const DUREE_NUIT := 600.0
const REPIT := 60.0
const HAUTEUR := 2.8          # sous plafond ; les portes font 2,2 m

# qui se cogne à quoi : les murs et ce qui tient à la maison ; les meubles ; les porteurs ; ce qui est trop léger pour arrêter le fantôme
const COUCHE_DECOR := 1
const COUCHE_OBJETS := 2
const COUCHE_JOUEURS := 4
const COUCHE_LEGERS := 16
const OBJET_LEGER := 12.0     # en dessous de ce poids (kg), un objet n'arrête pas le fantôme : il passe au travers

# le corps (mètres, secondes)
const MARCHE := 3.4
const COURSE := 5.6
const ACCROUPI := 1.6
const SAUT := 4.3
const GRAVITE := 12.0
const YEUX := 1.6
const YEUX_ACCROUPI := 0.9
const TAILLE := 1.75           # debout
const TAILLE_ACCROUPI := 1.0   # baissé : de quoi passer sous un linteau, monté sur un meuble
const SOURIS := 0.0025
const FANTOME := 5.0          # la vitesse d'un mort
const FANTOME_MASSE := 12.0   # ce qu'un mort peut pousser, au plus (kg)

# porter : chaque porteur donne au plus cette force ; seul on soulève 45 kg, à deux 90, à trois 135. Le reste se traîne.
const PORTEE := 3.0
const FORCE_PORTEUR := 450.0
const PORT_RAIDEUR := 7.0
const PORT_VITESSE := 5.0
const PORT_GAIN := 10.0
const LANCER := 7.0           # la vitesse donnée à un objet lancé…
const LANCER_MAX := 70.0      # … tant que l'élan ne dépasse pas ça (les lourds tombent aux pieds)
const FREIN := 45.0           # les kilos portés qui divisent la marche par deux

# le bruit : le rayon, en mètres, où la chose l'entend
const BRUIT_ACCROUPI := 1.5
const BRUIT_PAS := 4.0
const BRUIT_COURSE := 11.0
const BRUIT_CRI := 17.0
const BRUIT_MICRO := 18.0     # le vrai micro, à pleine voix
const MICRO_SEUIL := -38.0    # dB : en dessous, le micro ne compte pas
const MICRO_PLEIN := -8.0
const BRUIT_KLAXON := 30.0
const BRUIT_SAUT := 6.0       # la réception d'un saut ; de plus haut, on l'entend de plus loin (BRUIT_CHUTE par m/s de trop)
const BRUIT_CHUTE := 1.6
const BRUIT_HEURT := 2.6      # se cogner à un mur ou à un meuble : par m/s perdu (en marchant : 9 m ; en courant : 14 m)
const HEURT_SEUIL := 2.0      # en dessous de cette vitesse perdue d'un coup, on ne s'est pas cogné
const BRUIT_TRAINE := 5.0     # un meuble qu'on traîne au sol : ce rayon, plus la racine de son poids (un canapé : 12 m)
const BRUIT_PORTE := 14.0     # une porte qui claque
const BRUIT_ARRACHE := 9.0    # un bras qui s'arrache

# la casse : un choc, c'est la vitesse perdue d'un coup (m/s)
const CHOC_BRUIT := 0.7       # à partir de ce choc (m/s), un meuble s'entend ; il ne s'abîme qu'à partir de CHOC_SEUIL
const CHOC_SEUIL := 2.2
const CHOC_PLEIN := 9.0

# la chose
# la chose : elle doit faire peur, pas tuer d'office. On peut passer dans son dos, on a le temps de fuir quand elle crie, on la sème
# en courant ou en sortant de la maison (elle ne passe pas le seuil), et son premier coup blesse sans tuer.
const CHOSE_RODE := 1.5
const CHOSE_ENQUETE := 2.5
const CHOSE_CHASSE := 4.0     # plus vite qu'on ne marche, moins qu'on ne court
# son ouïe : tout bruit lui parvient de moitié plus loin qu'il ne porte (le manoir est grand, il faut bien cela)
const CHOSE_OUIE := 1.5
const CHOSE_VUE := 4.5        # il n'y voit presque pas : quelques mètres, et un meuble haut suffit à cacher un porteur
const CHOSE_VUE_ACCROUPI := 0.5
# la torche : il n'y voit presque pas, mais une lumière, si. Torche allumée, on est vu de bien plus loin (toujours devant lui, et sans
# rien entre deux) ; et si le faisceau lui tombe dessus, il se retourne, d'où que ce soit. Éteinte (F), on redevient une ombre.
const CHOSE_TORCHE := 2.5     # torche allumée, il voit ce porteur d'autant plus loin (11 m au lieu de 4,5)
const TORCHE_FAISCEAU := 12.0 # jusqu'où le faisceau le dérange, même de dos
const TORCHE_ANGLE := 0.93    # dans l'axe de la torche : le cosinus du demi-angle (21°)
const CHOSE_CONE := 0.6       # droit devant lui : le cosinus du demi-angle (53° de chaque côté)…
const CHOSE_PRES := 1.5       # … et il sent ce qui est tout contre lui, même dans son dos
const CHOSE_ELAN := 7.0       # il prend sa vitesse peu à peu (m/s²)
const CHOSE_CARTE := 0.35     # tous les combien il regarde où sont les meubles, et refait son chemin autour
const CHOSE_BLOCAGE := 0.6    # s'il piétine tout ce temps, c'est qu'un meuble lui barre le passage : il bute
# Bloqué (un meuble lui barre le passage, on l'a enfermé), le fantôme laisse du temps : un quart de minute. Puis il s'énerve, et lâche
# une onde de choc qui pousse tout autour de lui, meubles et porteurs, et donne une peur bleue à ceux qu'elle atteint.
const CHOSE_PATIENCE := 15.0   # ce qu'il supporte d'être bloqué, en secondes
const CHOSE_PREVIENT := 10.0   # à partir de là, on entend qu'il s'énerve
const ONDE_RAYON := 6.0        # jusqu'où porte l'onde
const ONDE_RECUL := 9.0        # la vitesse qu'elle donne à un porteur, tout près
const CHOSE_PASSE := 2.5       # et, le temps de sortir de là, plus aucun meuble ne l'arrête
const CHOSE_BUTEES := 4       # à force de buter sans trouver d'autre passage, il renonce
const CHOSE_ALERTE := 1.8     # quand elle voit un porteur, elle crie tout ce temps avant de s'élancer
const CHOSE_SOUFFLE := 10.0   # elle ne chasse pas plus longtemps d'une traite
const CHOSE_PERTE := 2.5      # sans voir sa proie tout ce temps, elle renonce
const CHOSE_REPUE := 10.0     # après un coup, elle rentre à sa tanière sans rien regarder
const CHOSE_ALLONGE := 1.2
# la peur bleue : le premier coup du fantôme ne tue pas, il terrifie. On tremble, on voit trouble, on marche moins vite, et le coup
# suivant tue. Cela ne passe pas tout seul : il faut retourner au camion, et y rester le temps de reprendre ses esprits.
const PEUR_LENTEUR := 0.6     # ce qu'il reste de sa vitesse
const REPRISE := 3.0          # le temps à passer au camion

# le chat : un vote toutes les 40 secondes, 15 secondes pour voter (1, 2 ou 3)
const VOTE_PAUSE := 40.0
const VOTE_DUREE := 15.0
const SABOTAGES := {
	"noir": {"nom": "Couper le courant", "duree": 25.0},
	"porte": {"nom": "Claquer une porte", "duree": 25.0},
	"vacarme": {"nom": "Faire du vacarme", "duree": 0.0},
	"torches": {"nom": "Griller les torches", "duree": 15.0},
	"plume": {"nom": "Meubles en apesanteur", "duree": 15.0},
}

# le contrat : ce que l'agence demande de charger. Il se règle sur le lieu (plus il est dur, moins elle en demande, et plus sa prime est
# forte) et sur le nombre de porteurs (chacun de plus en ajoute les trois quarts), sans jamais dépasser une part de ce qu'il y a à prendre.
# Seul, en jouant parfaitement, on charge environ 5 000 € au manoir et 4 500 € au bunker en une nuit : le contrat en demande moins de la moitié.
const CONTRAT := {
	"manoir": {"base": 2000, "prime": 0.10, "dit": "une seule chose y dort"},
	"bunker": {"base": 1600, "prime": 0.30, "dit": "difficile : trois créatures, des radiations"},
	"musee": {"base": 1500, "prime": 0.40, "dit": "très difficile : un fantôme, et des statues qui bougent quand on ne les regarde pas"},
}
const LIEUX := ["manoir", "bunker", "musee"]      # dans l'ordre : le niveau 1, 2, 3
const CONTRAT_JOUEUR := 0.75     # chaque porteur de plus ajoute les trois quarts du contrat de base
const CONTRAT_MAX := 0.4         # jamais plus de cette part de ce qu'il y a à prendre

# les bras : élastiques. Ils s'accrochent à ce qu'on prend, s'étirent, et s'arrachent si l'on tire trop ; puis ils repoussent.
const BRAS_TENDU := 2.1       # au-delà, le bras rougit, et rappelle son porteur vers ce qu'il tient
const BRAS_MAX := 3.3         # au-delà, il s'arrache
const BRAS_REPOUSSE := 8.0    # le temps qu'il met à repousser
const BRAS_RAPPEL := 9.0      # la force du rappel (m/s² par mètre de trop)
const BRAS_ECART := 0.24      # de combien les deux mains s'écartent sur ce qu'elles tiennent

# la maison bonus : une nuit sur quatre, deux ou trois pièces de la maison ne sont pas ce qu'on attendait. Ce qu'on y trouve vaut très
# cher, et ne compte pas dans le quota : c'est de la prime.
# --- l'argent : ce que rapporte une nuit, et ce qu'il en reste ---
# Ce qu'on a chargé est la recette. L'agence prend sa commission, le camion se loue, les cotisations tombent sur ce qui reste, la casse
# est pour les porteurs, un quota manqué se paie, un porteur mort aussi ; et s'il reste quelque chose, l'impôt en prend sa part.
# Le reste se partage entre les porteurs. S'il ne reste rien, c'est une dette.
const COMMISSION := 0.20
const FRAIS := [["La location du camion", 250], ["L'essence", 60]]
const FRAIS_PORTEUR := 60     # l'assurance, par porteur
const COTISATIONS := 0.20
const IMPOT := 0.15
const PENALITE := 0.3         # de ce qui manque au contrat
const OBSEQUES := 300         # par porteur qui ne voit pas le jour
const INTERETS := 0.10        # d'une dette, à chaque nuit
const SAISIE := 5000          # passé cette dette, l'huissier saisit
const STOCK_MAX := 3          # de ce qui ne sert qu'une fois
# la boutique : ce qu'on garde, et ce qui ne sert qu'une fois
const BOUTIQUE := {
	"chaussons": {"nom": "des chaussons", "prix": 400, "une_fois": false, "dit": "Tes pas portent presque deux fois moins loin."},
	"lampe": {"nom": "une grosse torche", "prix": 600, "une_fois": false, "dit": "Elle éclaire plus loin et plus large."},
	"gants": {"nom": "des gants de cuir", "prix": 900, "une_fois": false, "dit": "Tes bras tiennent près d'un mètre de plus avant de s'arracher."},
	"sangles": {"nom": "des sangles de portage", "prix": 1500, "une_fois": false, "dit": "Tu portes moitié plus lourd."},
	"combinaison": {"nom": "une combinaison antiradiation", "prix": 1200, "une_fois": false, "dit": "Au bunker, la radioactivité t'atteint deux fois et demie moins vite."},
	"trousse": {"nom": "une trousse de secours", "prix": 300, "une_fois": true, "dit": "Le premier coup du fantôme ne te blesse pas. Sert une fois."},
	"leurre": {"nom": "un réveil à lancer", "prix": 250, "une_fois": true, "dit": "Touche G : il sonne là où tu regardes, et le fantôme y court. Sert une fois."},
}
# la Sentinelle (au musée) : une statue qui ne bouge que lorsque personne ne la regarde
const SENTINELLE_VITESSE := 3.8    # quand personne ne la regarde : plus vite qu'on ne marche (3,4), moins qu'on ne court (5,6)
const SENTINELLE_PORTEE := 16.0    # elle ne poursuit qu'un porteur de son niveau, à moins de tant de mètres
const SENTINELLE_VUE := 30.0       # au-delà, on ne la voit plus assez pour la figer
const SENTINELLE_CHAMP := 0.62     # dans le champ de vision : le cosinus du demi-angle (52°)
const SENTINELLE_ALLONGE := 1.1    # d'où elle frappe
const SENTINELLE_REPOS := 6.0      # après un coup, elle reste figée tant de secondes
const SENTINELLE_PRES := 2.5       # de si près, on la voit même dans le noir

# la radioactivité : dans une zone, la dose monte ; dehors, elle retombe lentement. Pleine, on en meurt.
const DOSE_MORTELLE := 16.0   # secondes au cœur d'une zone, d'une traite
const DOSE_REPOS := 60.0      # secondes pour qu'une dose pleine retombe
const COMBINAISON := 0.4      # ce qu'il reste de la dose, en combinaison
const CHAUSSONS := 0.6        # ce qu'il reste du bruit des pas
const GANTS := 0.9            # ce que les bras tiennent de plus, en mètres
const SANGLES := 1.5          # la force de qui en porte
const LEURRE_PORTEE := 15.0   # jusqu'où on le lance
const LEURRE_BRUIT := 24.0


# la facture d'une nuit : ses lignes ([quoi, combien]), et ce qu'il reste à partager (ou à devoir)
static func facture(recette: int, du: int, casse: int, morts: int, porteurs: int = 1, lieu: String = "manoir") -> Dictionary:
	var lignes: Array = [["Ce que vous avez chargé", recette]]
	var commission := int(recette * COMMISSION)
	lignes.append(["La commission de l'agence (%d %%)" % int(COMMISSION * 100), -commission])
	for f in FRAIS:
		lignes.append([f[0], -f[1]])
	lignes.append(["L'assurance (%d porteur%s)" % [maxi(porteurs, 1), "s" if porteurs > 1 else ""], -FRAIS_PORTEUR * maxi(porteurs, 1)])
	lignes.append(["Les cotisations (%d %%)" % int(COTISATIONS * 100), -int((recette - commission) * COTISATIONS)])
	if casse > 0:
		lignes.append(["La casse, à vos frais", -casse])
	if recette < du:
		lignes.append(["La pénalité : il manquait %d € au contrat" % (du - recette), -int((du - recette) * PENALITE)])
	elif du > 0:                         # le contrat rempli : la prime de l'agence, d'autant plus forte que le lieu est dur
		var prime := int(du * CONTRAT.get(lieu, CONTRAT["manoir"]).prime)
		lignes.append(["La prime de l'agence : contrat rempli", prime])
	if morts > 0:
		lignes.append(["Les obsèques (%d)" % morts, -morts * OBSEQUES])
	var net := 0
	for l in lignes:
		net += l[1]
	if net > 0:
		var impot := int(net * IMPOT)
		lignes.append(["L'impôt (%d %% de ce qui reste)" % int(IMPOT * 100), -impot])
		net -= impot
	return {"lignes": lignes, "net": net}


# l'étage et le sous-sol : ce qu'on y trouve compte pour un tiers dans le quota (il faut le descendre, ou le remonter, par l'escalier)
const PART_ETAGES := 0.33
# les objets précieux cachés : combien par lieu, et lesquels
const CACHES := {"manoir": 6, "bunker": 7, "musee": 8}
const PRECIEUX := {"manoir": ["montre_or", "collier", "liasse", "statuette_jade", "oeuf_precieux", "diamant", "bourse_or"],
	"bunker": ["plans_secrets", "medailles", "liasse", "montre_or", "diamant", "bourse_or", "lingot"],
	"musee": ["diamant", "collier", "oeuf_precieux", "statuette_jade", "montre_or", "bourse_or", "medailles"]}
const CHANCE_BONUS := 0.25
const BONUS := ["cave", "garage", "tresor", "arcade", "nains", "trone"]

# le mobilier : taille (m ; x le long du mur, y la hauteur, z la profondeur, le devant vers +z), masse (kg), valeur (€),
# fragile (la part de la valeur qu'un grand choc emporte)
const CATALOGUE := {
	"carton": {"nom": "un carton", "taille": Vector3(0.5, 0.4, 0.5), "masse": 5.0, "valeur": 40, "fragile": 0.2, "couleur": Color(0.6, 0.46, 0.28)},
	"panier": {"nom": "un panier à linge", "taille": Vector3(0.42, 0.5, 0.42), "masse": 2.0, "valeur": 20, "fragile": 0.0, "couleur": Color(0.72, 0.62, 0.42)},
	"coussin": {"nom": "un coussin", "taille": Vector3(0.42, 0.14, 0.42), "masse": 0.5, "valeur": 15, "fragile": 0.0, "couleur": Color(0.7, 0.35, 0.3)},
	"chaise": {"nom": "une chaise", "taille": Vector3(0.45, 0.9, 0.45), "masse": 6.0, "valeur": 60, "fragile": 0.3, "couleur": Color(0.45, 0.3, 0.18)},
	"lampe": {"nom": "un lampadaire", "taille": Vector3(0.35, 1.5, 0.35), "masse": 4.0, "valeur": 90, "fragile": 0.7, "couleur": Color(0.75, 0.7, 0.55)},
	"lampe_chevet": {"nom": "une lampe de chevet", "taille": Vector3(0.22, 0.38, 0.22), "masse": 1.5, "valeur": 45, "fragile": 0.8, "couleur": Color(0.8, 0.72, 0.5)},
	"reveil": {"nom": "un réveil", "taille": Vector3(0.14, 0.1, 0.08), "masse": 0.3, "valeur": 25, "fragile": 0.6, "couleur": Color(0.75, 0.2, 0.18)},
	"vase": {"nom": "un vase", "taille": Vector3(0.3, 0.5, 0.3), "masse": 2.0, "valeur": 150, "fragile": 0.95, "couleur": Color(0.55, 0.7, 0.85)},
	"plante": {"nom": "une plante verte", "taille": Vector3(0.4, 1.1, 0.4), "masse": 7.0, "valeur": 55, "fragile": 0.7, "couleur": Color(0.2, 0.45, 0.22)},
	"tableau": {"nom": "un tableau", "taille": Vector3(0.9, 0.7, 0.12), "masse": 4.0, "valeur": 220, "fragile": 0.6, "couleur": Color(0.7, 0.55, 0.2)},
	"miroir": {"nom": "un miroir", "taille": Vector3(0.6, 0.9, 0.08), "masse": 6.0, "valeur": 160, "fragile": 0.95, "couleur": Color(0.55, 0.45, 0.25)},
	"boite_bijoux": {"nom": "une boîte à bijoux", "taille": Vector3(0.24, 0.14, 0.18), "masse": 1.0, "valeur": 420, "fragile": 0.3, "couleur": Color(0.4, 0.12, 0.16)},
	"ordinateur": {"nom": "un ordinateur", "taille": Vector3(0.5, 0.42, 0.2), "masse": 5.0, "valeur": 480, "fragile": 0.85, "couleur": Color(0.12, 0.12, 0.14)},
	"tele": {"nom": "une télé", "taille": Vector3(1.0, 0.65, 0.25), "masse": 10.0, "valeur": 320, "fragile": 0.85, "couleur": Color(0.08, 0.08, 0.1)},
	"micro_ondes": {"nom": "un micro-ondes", "taille": Vector3(0.48, 0.3, 0.36), "masse": 11.0, "valeur": 110, "fragile": 0.6, "couleur": Color(0.82, 0.82, 0.8)},
	"grille_pain": {"nom": "un grille-pain", "taille": Vector3(0.28, 0.2, 0.18), "masse": 1.5, "valeur": 30, "fragile": 0.4, "couleur": Color(0.7, 0.7, 0.72)},
	"casserole": {"nom": "une casserole", "taille": Vector3(0.26, 0.14, 0.26), "masse": 1.2, "valeur": 25, "fragile": 0.1, "couleur": Color(0.5, 0.5, 0.52)},
	"assiettes": {"nom": "une pile d'assiettes", "taille": Vector3(0.26, 0.14, 0.26), "masse": 2.5, "valeur": 70, "fragile": 1.0, "couleur": Color(0.92, 0.9, 0.84)},
	"table_nuit": {"nom": "une table de nuit", "taille": Vector3(0.45, 0.5, 0.4), "masse": 9.0, "valeur": 60, "fragile": 0.3, "couleur": Color(0.42, 0.28, 0.17)},
	"table_basse": {"nom": "une table basse", "taille": Vector3(1.0, 0.4, 0.55), "masse": 14.0, "valeur": 90, "fragile": 0.3, "couleur": Color(0.36, 0.24, 0.15)},
	"meuble_tele": {"nom": "un meuble télé", "taille": Vector3(1.4, 0.5, 0.45), "masse": 28.0, "valeur": 140, "fragile": 0.2, "couleur": Color(0.3, 0.2, 0.13)},
	"table": {"nom": "une table", "taille": Vector3(1.4, 0.75, 0.8), "masse": 35.0, "valeur": 180, "fragile": 0.25, "couleur": Color(0.4, 0.27, 0.16)},
	"bureau": {"nom": "un bureau", "taille": Vector3(1.3, 0.76, 0.65), "masse": 32.0, "valeur": 210, "fragile": 0.25, "couleur": Color(0.33, 0.22, 0.14)},
	"fauteuil": {"nom": "un fauteuil", "taille": Vector3(0.9, 0.9, 0.85), "masse": 25.0, "valeur": 200, "fragile": 0.15, "couleur": Color(0.5, 0.2, 0.2)},
	"commode": {"nom": "une commode", "taille": Vector3(1.0, 0.85, 0.48), "masse": 38.0, "valeur": 230, "fragile": 0.25, "couleur": Color(0.38, 0.25, 0.15)},
	"horloge": {"nom": "une horloge comtoise", "taille": Vector3(0.5, 2.0, 0.4), "masse": 40.0, "valeur": 450, "fragile": 0.6, "couleur": Color(0.35, 0.22, 0.12)},
	"buffet": {"nom": "un buffet", "taille": Vector3(1.5, 0.95, 0.5), "masse": 50.0, "valeur": 320, "fragile": 0.3, "couleur": Color(0.34, 0.21, 0.12)},
	"cuisiniere": {"nom": "une cuisinière", "taille": Vector3(0.6, 0.9, 0.62), "masse": 50.0, "valeur": 280, "fragile": 0.3, "couleur": Color(0.85, 0.85, 0.83)},
	"bibliotheque": {"nom": "une bibliothèque", "taille": Vector3(1.0, 1.9, 0.35), "masse": 55.0, "valeur": 260, "fragile": 0.3, "couleur": Color(0.36, 0.23, 0.13)},
	"canape": {"nom": "un canapé", "taille": Vector3(2.0, 0.85, 0.9), "masse": 60.0, "valeur": 400, "fragile": 0.15, "couleur": Color(0.25, 0.38, 0.35)},
	"lit": {"nom": "un lit", "taille": Vector3(1.5, 0.55, 2.0), "masse": 65.0, "valeur": 380, "fragile": 0.1, "couleur": Color(0.4, 0.27, 0.17)},
	"machine_laver": {"nom": "une machine à laver", "taille": Vector3(0.6, 0.86, 0.6), "masse": 68.0, "valeur": 330, "fragile": 0.4, "couleur": Color(0.9, 0.9, 0.88)},
	"frigo": {"nom": "un frigo", "taille": Vector3(0.7, 1.8, 0.68), "masse": 75.0, "valeur": 420, "fragile": 0.4, "couleur": Color(0.88, 0.89, 0.9)},
	"armoire": {"nom": "une armoire", "taille": Vector3(1.2, 2.0, 0.6), "masse": 80.0, "valeur": 500, "fragile": 0.3, "couleur": Color(0.3, 0.19, 0.1)},
	"piano": {"nom": "un piano", "taille": Vector3(1.5, 1.2, 0.65), "masse": 120.0, "valeur": 900, "fragile": 0.5, "couleur": Color(0.06, 0.06, 0.07)},
	# --- les objets précieux, cachés : sur le haut d'une armoire, dans un coin sombre. Petits, légers, très chers ; en plus du quota. ---
	"montre_or": {"nom": "une montre en or", "taille": Vector3(0.12, 0.05, 0.12), "masse": 0.2, "valeur": 800, "fragile": 0.5, "couleur": Color(0.95, 0.75, 0.2)},
	"collier": {"nom": "un collier de perles", "taille": Vector3(0.22, 0.05, 0.22), "masse": 0.3, "valeur": 1200, "fragile": 0.3, "couleur": Color(0.95, 0.93, 0.88)},
	"liasse": {"nom": "une liasse de billets", "taille": Vector3(0.18, 0.08, 0.1), "masse": 0.4, "valeur": 1500, "fragile": 0.0, "couleur": Color(0.45, 0.65, 0.4)},
	"statuette_jade": {"nom": "une statuette de jade", "taille": Vector3(0.14, 0.3, 0.12), "masse": 1.5, "valeur": 2000, "fragile": 0.8, "couleur": Color(0.3, 0.7, 0.5)},
	"oeuf_precieux": {"nom": "un œuf d'orfèvre", "taille": Vector3(0.14, 0.22, 0.14), "masse": 0.8, "valeur": 3500, "fragile": 1.0, "couleur": Color(0.3, 0.4, 0.85)},
	"diamant": {"nom": "un diamant", "taille": Vector3(0.09, 0.08, 0.09), "masse": 0.1, "valeur": 5000, "fragile": 0.0, "couleur": Color(0.85, 0.95, 1.0)},
	"bourse_or": {"nom": "une bourse de pièces d'or", "taille": Vector3(0.16, 0.14, 0.16), "masse": 1.2, "valeur": 1000, "fragile": 0.0, "couleur": Color(0.45, 0.3, 0.18)},
	"plans_secrets": {"nom": "des plans secrets", "taille": Vector3(0.32, 0.04, 0.24), "masse": 0.3, "valeur": 1800, "fragile": 0.2, "couleur": Color(0.85, 0.82, 0.7)},
	"medailles": {"nom": "un écrin de médailles", "taille": Vector3(0.24, 0.06, 0.16), "masse": 0.6, "valeur": 900, "fragile": 0.1, "couleur": Color(0.25, 0.1, 0.12)},
	# --- le musée ---
	"sarcophage": {"nom": "un sarcophage", "taille": Vector3(0.7, 0.75, 2.0), "masse": 120.0, "valeur": 3000, "fragile": 0.3, "couleur": Color(0.78, 0.6, 0.22)},
	"masque_or": {"nom": "un masque funéraire en or", "taille": Vector3(0.3, 0.4, 0.16), "masse": 3.0, "valeur": 4000, "fragile": 0.2, "couleur": Color(0.95, 0.75, 0.2)},
	"canope": {"nom": "un vase canope", "taille": Vector3(0.18, 0.42, 0.18), "masse": 2.0, "valeur": 450, "fragile": 0.9, "couleur": Color(0.82, 0.77, 0.62)},
	"buste": {"nom": "un buste de marbre", "taille": Vector3(0.45, 0.7, 0.35), "masse": 35.0, "valeur": 900, "fragile": 0.5, "couleur": Color(0.9, 0.88, 0.84)},
	"statue_marbre": {"nom": "une statue de marbre", "taille": Vector3(0.6, 1.7, 0.5), "masse": 90.0, "valeur": 2500, "fragile": 0.5, "couleur": Color(0.92, 0.9, 0.86)},
	"amphore": {"nom": "une amphore", "taille": Vector3(0.4, 0.8, 0.4), "masse": 12.0, "valeur": 600, "fragile": 0.9, "couleur": Color(0.68, 0.36, 0.2)},
	"couronne": {"nom": "une couronne", "taille": Vector3(0.25, 0.18, 0.25), "masse": 1.5, "valeur": 6000, "fragile": 0.1, "couleur": Color(0.95, 0.75, 0.2)},
	"sceptre": {"nom": "un sceptre", "taille": Vector3(0.09, 0.6, 0.09), "masse": 1.0, "valeur": 2500, "fragile": 0.1, "couleur": Color(0.95, 0.75, 0.2)},
	"pendule": {"nom": "une pendule dorée", "taille": Vector3(0.4, 0.5, 0.2), "masse": 6.0, "valeur": 1200, "fragile": 0.6, "couleur": Color(0.85, 0.65, 0.25)},
	"globe": {"nom": "un globe ancien", "taille": Vector3(0.5, 1.1, 0.5), "masse": 14.0, "valeur": 700, "fragile": 0.5, "couleur": Color(0.6, 0.5, 0.3)},
	"carte_ancienne": {"nom": "une carte ancienne", "taille": Vector3(0.6, 0.1, 0.1), "masse": 0.5, "valeur": 500, "fragile": 0.3, "couleur": Color(0.85, 0.78, 0.6)},
	"epee": {"nom": "une épée ancienne", "taille": Vector3(1.0, 0.06, 0.16), "masse": 2.0, "valeur": 800, "fragile": 0.0, "couleur": Color(0.7, 0.72, 0.76)},
	"bouclier": {"nom": "un bouclier", "taille": Vector3(0.6, 0.6, 0.08), "masse": 6.0, "valeur": 500, "fragile": 0.1, "couleur": Color(0.5, 0.15, 0.12)},
	"meteorite": {"nom": "une météorite", "taille": Vector3(0.6, 0.45, 0.5), "masse": 60.0, "valeur": 2200, "fragile": 0.0, "couleur": Color(0.22, 0.2, 0.2)},
	"fossile": {"nom": "un crâne fossile", "taille": Vector3(0.7, 0.4, 0.4), "masse": 25.0, "valeur": 1500, "fragile": 0.6, "couleur": Color(0.78, 0.72, 0.58)},
	"geode": {"nom": "une géode d'améthyste", "taille": Vector3(0.35, 0.35, 0.35), "masse": 8.0, "valeur": 900, "fragile": 0.4, "couleur": Color(0.45, 0.42, 0.4)},
	"chevalet": {"nom": "un chevalet", "taille": Vector3(0.6, 1.6, 0.5), "masse": 8.0, "valeur": 150, "fragile": 0.3, "couleur": Color(0.55, 0.4, 0.25)},
	"caisse_transport": {"nom": "une caisse de transport", "taille": Vector3(1.0, 0.8, 0.7), "masse": 40.0, "valeur": 300, "fragile": 0.1, "couleur": Color(0.62, 0.48, 0.3)},
	"banc_musee": {"nom": "une banquette", "taille": Vector3(1.6, 0.45, 0.45), "masse": 30.0, "valeur": 200, "fragile": 0.2, "couleur": Color(0.45, 0.12, 0.14)},
	"estampe": {"nom": "une estampe", "taille": Vector3(0.6, 0.8, 0.06), "masse": 2.0, "valeur": 900, "fragile": 0.7, "couleur": Color(0.15, 0.12, 0.1)},
	# --- le bunker ---
	"lit_camp": {"nom": "un lit de camp", "taille": Vector3(0.9, 0.5, 1.9), "masse": 22.0, "valeur": 90, "fragile": 0.2, "couleur": Color(0.3, 0.36, 0.26)},
	"casier": {"nom": "un casier", "taille": Vector3(0.6, 1.8, 0.5), "masse": 35.0, "valeur": 150, "fragile": 0.2, "couleur": Color(0.35, 0.4, 0.42)},
	"pupitre": {"nom": "un pupitre de commande", "taille": Vector3(1.2, 1.1, 0.7), "masse": 55.0, "valeur": 900, "fragile": 0.6, "couleur": Color(0.4, 0.44, 0.42)},
	"radio": {"nom": "un poste radio", "taille": Vector3(0.5, 0.35, 0.3), "masse": 6.0, "valeur": 350, "fragile": 0.7, "couleur": Color(0.25, 0.3, 0.24)},
	"radar": {"nom": "un écran radar", "taille": Vector3(0.7, 0.7, 0.5), "masse": 14.0, "valeur": 800, "fragile": 0.8, "couleur": Color(0.3, 0.32, 0.3)},
	"masque_gaz": {"nom": "un masque à gaz", "taille": Vector3(0.25, 0.25, 0.25), "masse": 0.8, "valeur": 120, "fragile": 0.3, "couleur": Color(0.2, 0.22, 0.2)},
	"conserves": {"nom": "une caisse de conserves", "taille": Vector3(0.4, 0.3, 0.3), "masse": 6.0, "valeur": 60, "fragile": 0.1, "couleur": Color(0.45, 0.36, 0.22)},
	"caisse_munitions": {"nom": "une caisse de munitions", "taille": Vector3(0.7, 0.35, 0.4), "masse": 20.0, "valeur": 400, "fragile": 0.0, "couleur": Color(0.28, 0.33, 0.2)},
	"fut": {"nom": "un fût", "taille": Vector3(0.6, 0.9, 0.6), "masse": 40.0, "valeur": 120, "fragile": 0.1, "couleur": Color(0.2, 0.3, 0.45)},
	"fut_radioactif": {"nom": "un fût de déchets", "taille": Vector3(0.6, 0.9, 0.6), "masse": 45.0, "valeur": 600, "fragile": 0.1, "couleur": Color(0.8, 0.7, 0.1)},
	"generateur": {"nom": "un groupe électrogène", "taille": Vector3(1.2, 0.9, 0.7), "masse": 110.0, "valeur": 1800, "fragile": 0.4, "couleur": Color(0.6, 0.45, 0.1)},
	"pharmacie": {"nom": "une armoire à pharmacie", "taille": Vector3(0.5, 0.4, 0.2), "masse": 4.0, "valeur": 300, "fragile": 0.6, "couleur": Color(0.9, 0.9, 0.88)},
	"barre_uranium": {"nom": "une barre d'uranium", "taille": Vector3(0.16, 0.7, 0.16), "masse": 19.0, "valeur": 2500, "fragile": 0.0, "couleur": Color(0.4, 1.0, 0.35)},
	"caisse_plomb": {"nom": "une caisse plombée", "taille": Vector3(0.6, 0.5, 0.6), "masse": 80.0, "valeur": 1600, "fragile": 0.0, "couleur": Color(0.34, 0.36, 0.4)},
	# --- les trésors des pièces bonus ---
	# la cave au rituel (« maudit » : le prendre fait un bruit que le fantôme entend de partout)
	"bougie": {"nom": "une bougie noire", "taille": Vector3(0.08, 0.3, 0.08), "masse": 0.3, "valeur": 15, "fragile": 0.5, "couleur": Color(0.08, 0.07, 0.08)},
	"grimoire": {"nom": "un grimoire", "taille": Vector3(0.36, 0.1, 0.46), "masse": 3.0, "valeur": 1200, "fragile": 0.2, "couleur": Color(0.3, 0.06, 0.06), "maudit": true},
	"calice": {"nom": "un calice d'or", "taille": Vector3(0.16, 0.3, 0.16), "masse": 1.5, "valeur": 800, "fragile": 0.3, "couleur": Color(0.9, 0.7, 0.2)},
	"crane": {"nom": "un crâne", "taille": Vector3(0.2, 0.22, 0.26), "masse": 1.0, "valeur": 300, "fragile": 0.9, "couleur": Color(0.88, 0.85, 0.74)},
	"statue_bouc": {"nom": "une statue de bouc", "taille": Vector3(0.6, 1.5, 0.5), "masse": 45.0, "valeur": 900, "fragile": 0.5, "couleur": Color(0.16, 0.15, 0.17)},
	"tonneau": {"nom": "un tonneau", "taille": Vector3(0.6, 0.85, 0.6), "masse": 25.0, "valeur": 150, "fragile": 0.2, "couleur": Color(0.4, 0.26, 0.14)},
	"casier_vin": {"nom": "une caisse de grand cru", "taille": Vector3(0.5, 0.36, 0.34), "masse": 10.0, "valeur": 700, "fragile": 1.0, "couleur": Color(0.5, 0.36, 0.2)},
	# le garage (« roule » : ça glisse au sol bien mieux qu'un meuble)
	"moto": {"nom": "une moto", "taille": Vector3(2.1, 1.1, 0.75), "masse": 180.0, "valeur": 2500, "fragile": 0.35, "couleur": Color(0.7, 0.08, 0.08), "roule": true},
	"velo": {"nom": "un vélo", "taille": Vector3(1.7, 1.0, 0.45), "masse": 11.0, "valeur": 350, "fragile": 0.3, "couleur": Color(0.15, 0.4, 0.7), "roule": true},
	"caisse_outils": {"nom": "une caisse à outils", "taille": Vector3(0.5, 0.24, 0.24), "masse": 9.0, "valeur": 180, "fragile": 0.1, "couleur": Color(0.75, 0.15, 0.1)},
	"pneus": {"nom": "une pile de pneus", "taille": Vector3(0.62, 0.7, 0.62), "masse": 24.0, "valeur": 120, "fragile": 0.0, "couleur": Color(0.07, 0.07, 0.08)},
	"bidon": {"nom": "un bidon d'essence", "taille": Vector3(0.34, 0.45, 0.18), "masse": 8.0, "valeur": 40, "fragile": 0.1, "couleur": Color(0.7, 0.12, 0.1)},
	# la chambre forte
	"coffre_fort": {"nom": "un coffre-fort", "taille": Vector3(0.8, 1.2, 0.7), "masse": 160.0, "valeur": 5000, "fragile": 0.1, "couleur": Color(0.22, 0.25, 0.28)},
	"lingot": {"nom": "un lingot d'or", "taille": Vector3(0.2, 0.08, 0.09), "masse": 11.0, "valeur": 1500, "fragile": 0.0, "couleur": Color(0.95, 0.75, 0.2)},
	"tableau_maitre": {"nom": "un tableau de maître", "taille": Vector3(1.1, 0.85, 0.12), "masse": 6.0, "valeur": 2500, "fragile": 0.9, "couleur": Color(0.8, 0.62, 0.2)},
	"vase_ming": {"nom": "un vase Ming", "taille": Vector3(0.34, 0.6, 0.34), "masse": 3.0, "valeur": 3000, "fragile": 1.0, "couleur": Color(0.9, 0.92, 0.95)},
	"armure": {"nom": "une armure", "taille": Vector3(0.6, 1.9, 0.5), "masse": 55.0, "valeur": 1800, "fragile": 0.4, "couleur": Color(0.6, 0.62, 0.66)},
	# la salle d'arcade
	"borne_arcade": {"nom": "une borne d'arcade", "taille": Vector3(0.7, 1.8, 0.8), "masse": 90.0, "valeur": 1200, "fragile": 0.6, "couleur": Color(0.12, 0.1, 0.3)},
	"flipper": {"nom": "un flipper", "taille": Vector3(0.75, 1.3, 1.4), "masse": 100.0, "valeur": 1500, "fragile": 0.7, "couleur": Color(0.6, 0.1, 0.35)},
	"baby_foot": {"nom": "un baby-foot", "taille": Vector3(1.5, 0.9, 0.8), "masse": 60.0, "valeur": 600, "fragile": 0.3, "couleur": Color(0.15, 0.45, 0.2)},
	"jukebox": {"nom": "un juke-box", "taille": Vector3(0.8, 1.5, 0.6), "masse": 85.0, "valeur": 1400, "fragile": 0.7, "couleur": Color(0.75, 0.3, 0.1)},
	# le cercle des nains
	"nain": {"nom": "un nain de jardin", "taille": Vector3(0.24, 0.5, 0.24), "masse": 3.0, "valeur": 25, "fragile": 0.9, "couleur": Color(0.75, 0.12, 0.1)},
	"nain_dore": {"nom": "un nain de jardin en or", "taille": Vector3(0.24, 0.5, 0.24), "masse": 9.0, "valeur": 1500, "fragile": 0.0, "couleur": Color(0.95, 0.75, 0.2)},
	# la salle du trône
	"toilettes_or": {"nom": "des toilettes en or massif", "taille": Vector3(0.45, 0.85, 0.7), "masse": 70.0, "valeur": 4000, "fragile": 0.3, "couleur": Color(0.95, 0.75, 0.2)},
	"chandelier": {"nom": "un chandelier", "taille": Vector3(0.36, 1.4, 0.36), "masse": 9.0, "valeur": 400, "fragile": 0.4, "couleur": Color(0.85, 0.65, 0.2)},
	"rouleau_or": {"nom": "un rouleau de papier doré", "taille": Vector3(0.13, 0.12, 0.13), "masse": 0.4, "valeur": 500, "fragile": 0.0, "couleur": Color(0.95, 0.78, 0.25)},
}


static func quota(total: int, joueurs: int, lieu: String = "manoir") -> int:
	var base: float = CONTRAT.get(lieu, CONTRAT["manoir"]).base
	var voulu: float = base * (1.0 + CONTRAT_JOUEUR * float(maxi(joueurs, 1) - 1))
	return int(round(minf(voulu, float(total) * CONTRAT_MAX) / 10.0)) * 10


# la prime promise par le contrat, s'il est rempli
static func prime_contrat(du: int, lieu: String) -> int:
	return int(du * CONTRAT.get(lieu, CONTRAT["manoir"]).prime)
