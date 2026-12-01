extends Node3D
# Portefaix — la maison (scripts/maison.gd)
# Chaque nuit a sa maison, inventée d'après la graine de la partie : tout le monde bâtit donc la même.
# Le plan est une grille de lettres, une case par mètre : # un mur, . le sol, D une porte du dedans (le chat peut la claquer), P la
# porte d'entrée. L'invention : un couloir en travers, une entrée qui donne sur la cour, et de part et d'autre des pièces de tailles
# inégales, certaines en enfilade. Chaque pièce ouvre sur le couloir ou sur une voisine, souvent sur les deux : des portes partout,
# et plus d'un chemin pour fuir. Puis chaque pièce reçoit son métier (salon, cuisine, chambre…), que scripts/amenagement.gd meuble.
# De ce plan sortent les murs, les linteaux, les portes, les sols, les lampes, la cour, le camion, et la grille où marche la chose.
# Une graine négative donne la maison d'essai, toujours la même : celle que jouent les essais sans écran.

const R = preload("res://scripts/regles.gd")
const Boites = preload("res://scripts/boites.gd")

const PLAN_ESSAI := [
	"###########################",
	"#.......#.........#.......#",
	"#.......#.........#.......#",
	"#.......#.........#.......#",
	"#.......#.........#.......#",
	"#.......#.........#.......#",
	"###DD######DD########DD####",
	"#.........................#",
	"#.........................#",
	"###DD#####....#######DD####",
	"#.......#......#..........#",
	"#.......#......#..........#",
	"#.......#......#..........#",
	"#.......#......#..........#",
	"#.......#......#..........#",
	"###########PP##############",
]
const PIECES_ESSAI := [
	["chambre", Rect2i(1, 1, 7, 5)], ["salon", Rect2i(9, 1, 9, 5)], ["bureau", Rect2i(19, 1, 7, 5)],
	["cuisine", Rect2i(1, 10, 7, 5)], ["manger", Rect2i(16, 10, 10, 5)], ["entree", Rect2i(9, 10, 6, 5)], ["couloir", Rect2i(1, 7, 25, 2)],
]
# la lampe d'une pièce bonus : sa couleur, sa force (les autres ont la lampe de tout le monde)
const LUEURS := {"cave": [Color(1.0, 0.18, 0.1), 0.9], "arcade": [Color(0.7, 0.3, 1.0), 1.5], "tresor": [Color(1.0, 0.9, 0.6), 2.0], "trone": [Color(1.0, 0.85, 0.5), 2.0],
	"nains": [Color(0.6, 1.0, 0.6), 1.1]}
const NOMS := {"cave": "la cave au rituel", "garage": "le garage", "tresor": "la chambre forte", "arcade": "la salle d'arcade",
	"nains": "le cercle des nains", "trone": "la salle du trône", "salon": "le salon", "manger": "la salle à manger", "cuisine": "la cuisine", "chambre": "une chambre", "bureau": "le bureau",
	"bain": "la salle de bain", "debarras": "le débarras", "entree": "l'entrée", "couloir": "le couloir",
	"palier": "l'escalier", "buanderie": "la buanderie", "chaufferie": "la chaufferie",
	"passerelle": "la passerelle", "garde": "le poste de garde", "vestiaire": "le vestiaire", "reserve": "une réserve", "dortoir": "un dortoir", "refectoire": "le réfectoire",
	"controle": "la salle de contrôle", "infirmerie": "l'infirmerie", "hall": "le hall des machines", "armurerie": "l'armurerie", "citerne": "les citernes",
	"dechets": "le dépôt de déchets", "reacteur": "le réacteur",
	"atrium": "le grand hall", "galerie": "une galerie de peinture", "egypte": "la salle égyptienne", "sculptures": "la salle des sculptures",
	"armures": "la salle d'armes", "mineraux": "la salle des minéraux", "boutique": "la boutique du musée", "joyaux": "la salle des joyaux",
	"horlogerie": "l'horlogerie", "cartes": "la salle des cartes", "orient": "la salle d'Orient", "reserve_musee": "une réserve",
	"atelier": "l'atelier de restauration", "coffres": "la salle des coffres", "archives": "les archives"}
# le sol de chaque métier : du parquet, du carrelage
const SOLS := {"cave": Color(0.15, 0.14, 0.15), "garage": Color(0.4, 0.4, 0.41), "tresor": Color(0.2, 0.22, 0.28), "arcade": Color(0.2, 0.1, 0.3),
	"nains": Color(0.16, 0.4, 0.16), "trone": Color(0.45, 0.07, 0.1), "salon": Color(0.36, 0.25, 0.16), "manger": Color(0.38, 0.27, 0.17), "chambre": Color(0.4, 0.3, 0.2), "bureau": Color(0.3, 0.21, 0.14),
	"cuisine": Color(0.5, 0.5, 0.46), "bain": Color(0.45, 0.52, 0.55), "debarras": Color(0.3, 0.29, 0.27), "entree": Color(0.3, 0.22, 0.15),
	"couloir": Color(0.28, 0.2, 0.14), "buanderie": Color(0.42, 0.44, 0.45), "chaufferie": Color(0.24, 0.23, 0.22), "palier": Color(0.22, 0.16, 0.11),
	"passerelle": Color(0.2, 0.2, 0.2), "garde": Color(0.36, 0.38, 0.36), "vestiaire": Color(0.34, 0.36, 0.4), "reserve": Color(0.36, 0.34, 0.3), "dortoir": Color(0.3, 0.36, 0.34),
	"refectoire": Color(0.4, 0.38, 0.33), "controle": Color(0.24, 0.3, 0.36), "infirmerie": Color(0.46, 0.5, 0.5), "hall": Color(0.26, 0.27, 0.28), "armurerie": Color(0.3, 0.32, 0.28),
	"citerne": Color(0.24, 0.28, 0.3), "dechets": Color(0.3, 0.36, 0.2), "reacteur": Color(0.22, 0.34, 0.24),
	"atrium": Color(0.85, 0.82, 0.76), "galerie": Color(0.42, 0.28, 0.17), "egypte": Color(0.8, 0.7, 0.5), "sculptures": Color(0.8, 0.78, 0.74),
	"armures": Color(0.36, 0.25, 0.16), "mineraux": Color(0.6, 0.6, 0.62), "boutique": Color(0.45, 0.32, 0.2), "joyaux": Color(0.25, 0.12, 0.2),
	"horlogerie": Color(0.4, 0.27, 0.16), "cartes": Color(0.44, 0.3, 0.18), "orient": Color(0.5, 0.18, 0.14), "reserve_musee": Color(0.38, 0.37, 0.36),
	"atelier": Color(0.42, 0.4, 0.37), "coffres": Color(0.3, 0.32, 0.36), "archives": Color(0.36, 0.26, 0.17)}
const MARBRE := ["atrium", "entree", "sculptures", "egypte", "mineraux", "joyaux"]      # au musée : ces sols-là sont de marbre
const PAS := R.HAUTEUR + 0.3      # d'un plancher au suivant
const CAGE := 10                  # la cage d'escalier, au bout du couloir : dix cases de long, quatre de large
const PLATEAU := 0.35             # la hauteur du plancher du camion
const COUR := 14                  # les lignes de cour devant la maison, clôturées
const PORTE_HAUT := 2.2

var lieu := "manoir"              # le manoir, ou le bunker
var socles: Array = []            # au musée : là où se tiennent les Sentinelles au début de la nuit
var nb_fantomes := 1
var _lits: Array = []             # tanières et socles, avant de savoir lesquels
var tanieres: Array = []          # là où dorment les créatures : une au manoir, une par niveau enterré au bunker
var puits: Array = []             # là où l'on voit d'un niveau à l'autre : la cage d'escalier, les halls à double hauteur (des Rect2)
var radios: Array = []            # les zones radioactives : {rect: Rect2, niveau}
var _antres: Array = []           # la pièce de chaque tanière : [Rect2i, niveau]
var _vu_puits := -1
var plan: Array = []              # les lignes du plan du rez-de-chaussée
var plans := {}                   # le plan de chaque niveau : -1 le sous-sol, 0 le rez-de-chaussée, 1 l'étage
var niveaux: Array = [0]
var etages_voulus := false        # pour les essais : la maison d'essai aussi a son étage et son sous-sol
var cage := Rect2i()              # la cage d'escalier (vide : une maison de plain-pied)
var escaliers: Array = []         # {de: le niveau du bas, bas: Vector3, haut: Vector3, rect: Rect2 (les marches), xb, xh}
var grilles := {}                 # la grille de chaque niveau
var pieces: Array = []            # {type, nom, rect: Rect2i, niveau} ; les couloirs, l'entrée et les paliers en sont
var bonus: Array = []             # les pièces bonus de cette maison (leur type) ; vide, c'est une maison ordinaire
var bonus_voulu: Array = []       # pour les essais : ces pièces bonus-là, sans tirer au sort
var largeur := 0
var profondeur := 0
var porte_x := 12.0               # le milieu de la porte d'entrée
var zone := Rect2()               # la zone de chargement, derrière le camion (x, z)
var camion := Rect2()
var taniere := Vector3.ZERO       # là où dort la chose : la pièce la plus loin de l'entrée
var seuil := Vector3.ZERO         # juste derrière la porte d'entrée : la chose ne va pas plus loin
var grille := AStarGrid2D.new()
var portes: Array = []            # {centre: Vector3, corps: StaticBody3D, forme: CollisionShape3D, verrou: bool}
var lampes: Array = []            # {lumiere: OmniLight3D, ampoule: MeshInstance3D}
var eclairee := true
var _decor: StaticBody3D
var _antre := Rect2i()            # la pièce de la tanière
var _antre_n := 0
var fixes: Array = []             # la place au sol de ce qui tient à la maison (une baignoire, un plan de travail)
var fixes_n: Array = []           # et le niveau de chacun
var _vu_n := 0                     # d'où le joueur regarde : son niveau, et s'il est près de la cage
var _vu_pres := false
var _pans := {}                    # les boîtes du décor, à fondre : par niveau et par carré de six mètres
var _matiere := "grain"            # la matière de ce qu'on bâtit (scripts/boites.gd)
var _couche := 1                  # la couche de ce qu'on bâtit : les lampes d'un niveau n'éclairent que lui
var _mats := {}


func construire(graine: int) -> void:
	if graine < 0:
		for l in PLAN_ESSAI:
			plan.append(l)
		for p in PIECES_ESSAI:
			pieces.append({"type": p[0], "nom": NOMS[p[0]], "rect": p[1], "niveau": 0})
		if etages_voulus:
			var h := RandomNumberGenerator.new()
			h.seed = 7
			_etager(h, plan[0].length(), plan.size(), 7)
		_primer(bonus_voulu)
	elif lieu == "bunker":
		_inventer_bunker(graine)
	elif lieu == "musee":
		_inventer_musee(graine)
	else:
		_inventer(graine)
	plans[0] = plan
	profondeur = plan.size()
	largeur = plan[0].length()
	var p0: int = plan[profondeur - 1].find("P")
	porte_x = p0 + plan[profondeur - 1].count("P") * 0.5
	zone = Rect2(porte_x - 1.95, profondeur + 5.0, 3.9, 5.9)      # le dedans de la caisse du camion : c'est là qu'on charge
	camion = Rect2(porte_x - 2.1, profondeur + 5.0, 4.2, 7.7)     # tout le camion : sa caisse, ouverte vers la porte, puis sa cabine
	seuil = Vector3(porte_x, 0.0, profondeur - 1.5)
	_decor = StaticBody3D.new()
	_decor.name = "Decor"
	_decor.collision_layer = 1
	_decor.collision_mask = 0
	add_child(_decor)
	_sol()
	for n in niveaux:
		_murs(n)
	_marches()
	if lieu == "bunker" or lieu == "musee":
		for n in niveaux:
			_caillebotis(n)
			_garde_corps(n)
		if lieu == "bunker":
			_dehors_bunker()
		else:
			_dehors_musee()
	else:
		_dehors()
	if cage.size.x > 0:
		puits.push_front(Rect2(cage))
	_lampes()
	_camion()
	for n in niveaux:
		_grille(n)
	grille = grilles[0]
	_tanier()
	_fondre()


# --- l'invention d'un plan ---

# Le bunker. Une entrée en surface (un poste de garde, un vestiaire), puis trois niveaux sous terre : la vie (dortoirs, réfectoire,
# salle de contrôle), les machines (un grand hall, des réserves, les déchets), et le fond (le réacteur, les citernes). Chaque niveau a
# son long couloir. Au bout, une grande cage d'escalier : deux volées qui alternent d'un niveau à l'autre, et une coursive entre elles.
# Le hall des machines monte sur deux niveaux : au niveau du dessus, à sa place, il n'y a que le vide, et une passerelle en caillebotis
# qui le traverse. Les déchets et le réacteur sont radioactifs.
func _inventer_bunker(graine: int) -> void:
	var h := RandomNumberGenerator.new()
	h.seed = graine * 31 + 7
	var L: int = [29, 31, 33, 35][h.randi_range(0, 3)]
	var P: int = [19, 21, 23][h.randi_range(0, 2)]
	var c := P / 2 - 1
	niveaux = [-3, -2, -1, 0]
	cage = Rect2i(L - 1, c - 2, CAGE, 6)
	var couloir := Rect2i(1, c, L - 2, 2)
	var grilles_ := {}                 # le plan de chaque niveau, en cases
	var chambres_ := {}
	for n: int in [0, -2, -1, -3]:          # (les machines avant la vie : le hall décide de ce qu'il y a au-dessus de lui)
		var g: Array = []
		for z in P:
			var ligne: Array = []
			for x in L + CAGE:
				ligne.append("#")
			g.append(ligne)
		_creuser(g, couloir)
		var chambres: Array = []
		if n == 0:                     # en surface : l'entrée, et de part et d'autre deux ou trois pièces
			var le := h.randi_range(4, 6)
			var ex := h.randi_range(6, L - le - 6)
			var entree := Rect2i(ex, c + 2, le, P - c - 3)
			_creuser(g, entree)
			g[P - 1][ex + le / 2 - 1] = "P"
			g[P - 1][ex + le / 2] = "P"
			_bande(g, h, chambres, 1, ex - 2, c + 3, P - 2, false)
			_bande(g, h, chambres, ex + le + 1, L - 2, c + 3, P - 2, false)
			var lieux: Array = [couloir, entree]
			lieux.append_array(chambres)
			_relier(g, h, lieux, true)
			pieces.append({"type": "entree", "nom": "le sas", "rect": entree, "niveau": 0})
		else:
			_bande(g, h, chambres, 1, L - 2, 1, c - 2, true)
			_bande(g, h, chambres, 1, L - 2, c + 3, P - 2, false)
			var lieux: Array = [couloir]
			lieux.append_array(chambres)
			_relier(g, h, lieux, false)
		grilles_[n] = g
		chambres_[n] = chambres
	# le hall : la plus grande pièce du niveau des machines qui touche le couloir par le fond ; au-dessus d'elle, le vide
	var hall := Rect2i()
	for r in chambres_[-2]:
		if r.end.y == c - 1 and r.size.x >= 5 and r.get_area() > hall.get_area():
			hall = r
	if hall.get_area() > 0:
		var g: Array = grilles_[-1]
		var garde: Array = []
		for r in chambres_[-1]:        # les pièces qui étaient là s'effacent devant lui
			if r.grow(1).intersects(hall.grow(1)):
				for z in range(r.position.y - 1, r.end.y + 1):
					for x in range(r.position.x - 1, r.end.x + 1):
						if z >= 1 and z < c - 1 and x >= 1 and x < L - 1:
							g[z][x] = "#"
			else:
				garde.append(r)
		chambres_[-1] = garde
		for z in range(hall.position.y, hall.end.y):
			for x in range(hall.position.x, hall.end.x):
				g[z][x] = "v"
		for x in range(hall.position.x - 1, hall.end.x + 1):      # ses murs montent jusqu'en haut
			g[hall.position.y - 1][x] = "#"
			g[hall.end.y][x] = "#"
		# la passerelle : du couloir, tout droit à travers le hall, jusqu'à une plate-forme au fond
		var px := hall.position.x + hall.size.x / 2 - 1
		for z in range(hall.position.y, hall.end.y):
			g[z][px] = "g"
			g[z][px + 1] = "g"
		for x in range(hall.position.x, hall.end.x):
			g[hall.position.y][x] = "g"
			g[hall.position.y + 1][x] = "g"
		g[c - 1][px] = "D"
		g[c - 1][px + 1] = "D"
		pieces.append({"type": "passerelle", "nom": NOMS["passerelle"], "rect": hall, "niveau": -1})
		puits.append(Rect2(hall))
		# (une pièce du niveau de la vie que le hall a coupée du couloir retrouve une porte)
		var lieux: Array = [couloir]
		lieux.append_array(garde)
		_relier(g, h, lieux, false)
	for n in niveaux:
		var g: Array = grilles_[n]
		_creuser_cage_bunker(g, n)
		var lignes: Array = []
		for ligne in g:
			lignes.append("".join(ligne))
		plans[n] = lignes
		pieces.append({"type": "couloir", "nom": "le couloir" if n == 0 else "le couloir du niveau %d" % n, "rect": couloir, "niveau": n})
		pieces.append({"type": "palier", "nom": NOMS["palier"], "rect": cage, "niveau": n})
		_metiers_bunker(chambres_[n], n, hall)
	plan = plans[0]
	# les volées : de chaque niveau à celui d'en dessous, tantôt au sud (du palier ouest, en descendant vers l'est), tantôt au nord
	var x := float(cage.position.x)
	var z := float(cage.position.y)
	for n: int in [0, -1, -2]:
		var sud: bool = n % 2 == 0
		var zc := z + (5.0 if sud else 1.0)
		var haut := Vector3(x + (1.0 if sud else 9.0), y_de(n), zc)
		var bas := Vector3(x + (9.0 if sud else 1.0), y_de(n - 1), zc)
		escaliers.append({"de": n - 1, "bas": bas, "haut": haut, "rect": Rect2(x + 2.0, z + (4.0 if sud else 0.0), 6.0, 2.0), "xb": x + (8.0 if sud else 2.0), "xh": x + (2.0 if sud else 8.0)})
	for piece in pieces:               # ce qui brûle : les déchets, le réacteur
		if piece.type in ["dechets", "reacteur"]:
			radios.append({"rect": Rect2(piece.rect), "niveau": piece.niveau})


# Le musée, la nuit : un rez-de-chaussée (le hall d'entrée, le grand hall au fond, les galeries), un étage (des galeries, les joyaux,
# l'horlogerie…) et un sous-sol (les réserves, l'atelier, les coffres, les archives). Le grand hall monte sur deux niveaux : à l'étage,
# une galerie en fait le tour, et une passerelle le traverse. Au bout du couloir, la même grande cage d'escalier qu'au bunker.
func _inventer_musee(graine: int) -> void:
	var h := RandomNumberGenerator.new()
	h.seed = graine * 53 + 11
	var L: int = [31, 33, 35][h.randi_range(0, 2)]
	var P: int = [19, 21, 23][h.randi_range(0, 2)]
	var c := P / 2 - 1
	niveaux = [-1, 0, 1]
	cage = Rect2i(L - 1, c - 2, CAGE, 6)
	var couloir := Rect2i(1, c, L - 2, 2)
	var aw: int = [10, 11, 12][h.randi_range(0, 2)]
	var ax := h.randi_range(6, L - 6 - aw)
	var atrium := Rect2i(ax, 1, aw, c - 2)          # le grand hall : au fond, au milieu, sur deux niveaux
	var grilles_ := {}
	var chambres_ := {}
	for n: int in [0, 1, -1]:
		var g: Array = []
		for z in P:
			var ligne: Array = []
			for x in L + CAGE:
				ligne.append("#")
			g.append(ligne)
		_creuser(g, couloir)
		var chambres: Array = []
		if n == -1:
			_bande(g, h, chambres, 1, L - 2, 1, c - 2, true)
			_bande(g, h, chambres, 1, L - 2, c + 3, P - 2, false)
			var lieux: Array = [couloir]
			lieux.append_array(chambres)
			_relier(g, h, lieux, false)
		else:
			_bande(g, h, chambres, 1, ax - 2, 1, c - 2, true)              # au fond, de part et d'autre du hall
			_bande(g, h, chambres, ax + aw + 1, L - 2, 1, c - 2, true)
			if n == 0:
				var le := h.randi_range(4, 6)
				var ex := h.randi_range(6, L - le - 6)
				var entree := Rect2i(ex, c + 2, le, P - c - 3)
				_creuser(g, entree)
				g[P - 1][ex + le / 2 - 1] = "P"
				g[P - 1][ex + le / 2] = "P"
				_bande(g, h, chambres, 1, ex - 2, c + 3, P - 2, false)
				_bande(g, h, chambres, ex + le + 1, L - 2, c + 3, P - 2, false)
				_creuser(g, atrium)
				var lieux: Array = [couloir, entree, atrium]
				lieux.append_array(chambres)
				_relier(g, h, lieux, true)
				for x in range(ax + 2, ax + aw - 2):                     # le hall s'ouvre en grand sur le couloir
					g[c - 1][x] = "."
				pieces.append({"type": "entree", "nom": "le hall d'entrée", "rect": entree, "niveau": 0})
				pieces.append({"type": "atrium", "nom": NOMS["atrium"], "rect": atrium, "niveau": 0})
			else:
				_bande(g, h, chambres, 1, L - 2, c + 3, P - 2, false)
				var lieux: Array = [couloir]
				lieux.append_array(chambres)
				_relier(g, h, lieux, false)
				# au-dessus du hall : le vide ; une galerie qui en fait le tour, une passerelle au milieu, une porte sur le couloir
				for z in range(atrium.position.y, atrium.end.y):
					for x in range(atrium.position.x, atrium.end.x):
						var bord := z == atrium.position.y or z == atrium.end.y - 1 or x == atrium.position.x or x == atrium.end.x - 1
						g[z][x] = "g" if bord else "v"
				var mx := atrium.position.x + atrium.size.x / 2 - 1
				for z in range(atrium.position.y, atrium.end.y):
					g[z][mx] = "g"
					g[z][mx + 1] = "g"
				g[c - 1][mx] = "D"
				g[c - 1][mx + 1] = "D"
				pieces.append({"type": "passerelle", "nom": "la galerie du grand hall", "rect": atrium, "niveau": 1})
				puits.append(Rect2(atrium))
		grilles_[n] = g
		chambres_[n] = chambres
	for n in niveaux:
		var g: Array = grilles_[n]
		_creuser_cage_bunker(g, n)
		var lignes: Array = []
		for ligne in g:
			lignes.append("".join(ligne))
		plans[n] = lignes
		pieces.append({"type": "couloir", "nom": "le couloir" if n == 0 else ("le couloir de l'étage" if n > 0 else "le couloir du sous-sol"), "rect": couloir, "niveau": n})
		pieces.append({"type": "palier", "nom": NOMS["palier"], "rect": cage, "niveau": n})
		_metiers_musee(chambres_[n], n)
	plan = plans[0]
	var x := float(cage.position.x)
	var z := float(cage.position.y)
	for n: int in [1, 0]:                  # de l'étage au rez-de-chaussée, du rez-de-chaussée au sous-sol
		var sud: bool = n % 2 == 0
		var zc := z + (5.0 if sud else 1.0)
		var haut := Vector3(x + (1.0 if sud else 9.0), y_de(n), zc)
		var bas := Vector3(x + (9.0 if sud else 1.0), y_de(n - 1), zc)
		escaliers.append({"de": n - 1, "bas": bas, "haut": haut, "rect": Rect2(x + 2.0, z + (4.0 if sud else 0.0), 6.0, 2.0), "xb": x + (8.0 if sud else 2.0), "xh": x + (2.0 if sud else 8.0)})


func _metiers_musee(chambres: Array, n: int) -> void:
	var ordre: Array = range(chambres.size())
	ordre.sort_custom(func(a, b): return chambres[a].get_area() > chambres[b].get_area() or (chambres[a].get_area() == chambres[b].get_area() and a < b))
	var suite: Array = ["galerie", "egypte", "sculptures", "armures", "mineraux", "boutique", "galerie"]
	if n == 1:
		suite = ["galerie", "joyaux", "horlogerie", "orient", "cartes", "galerie", "orient"]
	elif n < 0:
		suite = ["reserve_musee", "atelier", "coffres", "archives", "reserve_musee", "atelier"]
	var k := 0
	for i in ordre:
		var metier: String = suite[k % suite.size()]
		k += 1
		pieces.append({"type": metier, "nom": NOMS[metier], "rect": chambres[i], "niveau": n})


# la cage du bunker, à ce niveau : six cases de large. La volée qui descend d'ici (« v » : le vide au-dessus d'elle), celle qui arrive
# d'en dessous (« e »), la coursive du milieu et le palier est (aux niveaux impairs, où les volées se retournent)
func _creuser_cage_bunker(g: Array, n: int) -> void:
	var pair := n % 2 == 0
	var fond: bool = n == niveaux.min()
	for k in CAGE:
		for r in 6:
			var l := "#"
			if k < 2:
				l = "."
			elif k >= 8:
				l = "#" if pair else "."
			elif r == 2 or r == 3:
				l = "#" if pair else "."
			else:
				var sud := r >= 4
				if not fond and sud == pair:           # la volée qui descend d'ici
					l = "v"
				elif n < niveaux.max() and sud != pair:      # celle qui monte d'ici vers le niveau du dessus
					l = "e"
			g[cage.position.y + r][cage.position.x + k] = l


# les métiers du bunker, niveau par niveau
func _metiers_bunker(chambres: Array, n: int, hall: Rect2i) -> void:
	var ordre: Array = range(chambres.size())
	ordre.sort_custom(func(a, b): return chambres[a].get_area() > chambres[b].get_area() or (chambres[a].get_area() == chambres[b].get_area() and a < b))
	var metier := {}
	var suite := ["garde", "vestiaire", "reserve", "vestiaire"]
	if n == -1:
		suite = ["dortoir", "controle", "dortoir", "infirmerie", "reserve", "dortoir"]
		if not ordre.is_empty():
			metier[ordre[0]] = "refectoire"
	elif n == -2:
		suite = ["dechets", "reserve", "armurerie", "citerne", "reserve", "armurerie", "reserve", "citerne", "reserve", "armurerie", "reserve"]
		for i in chambres.size():
			if chambres[i] == hall:
				metier[i] = "hall"
	elif n == -3:
		suite = ["citerne", "reserve", "dortoir", "armurerie", "reserve", "citerne"]
		if not ordre.is_empty():
			metier[ordre[0]] = "reacteur"
	var k := 0
	for i in ordre:
		if not metier.has(i):
			metier[i] = suite[k % suite.size()]
			k += 1
	for i in chambres.size():
		pieces.append({"type": metier[i], "nom": NOMS[metier[i]], "rect": chambres[i], "niveau": n})


func _inventer(graine: int) -> void:
	var h := RandomNumberGenerator.new()
	h.seed = graine
	var L: int = [25, 27, 29, 31][h.randi_range(0, 3)]
	var P: int = [17, 19, 21, 23][h.randi_range(0, 3)]
	var g: Array = []
	for z in P:
		var ligne: Array = []
		for x in L:
			ligne.append("#")
		g.append(ligne)
	# le couloir, en travers, large de deux cases
	var c := h.randi_range(maxi(6, P / 2 - 3), P / 2)
	var couloir := Rect2i(1, c, L - 2, 2)
	_creuser(g, couloir)
	# l'entrée : du couloir à la porte, côté cour
	var le := h.randi_range(4, 6)
	var ex := h.randi_range(6, L - le - 6)
	var entree := Rect2i(ex, c + 2, le, P - c - 3)
	_creuser(g, entree)
	var px := ex + le / 2 - 1
	g[P - 1][px] = "P"
	g[P - 1][px + 1] = "P"
	# les pièces : au fond, toute la largeur ; devant, de part et d'autre de l'entrée
	var chambres: Array = []
	_bande(g, h, chambres, 1, L - 2, 1, c - 2, true)
	_bande(g, h, chambres, 1, ex - 2, c + 3, P - 2, false)
	_bande(g, h, chambres, ex + le + 1, L - 2, c + 3, P - 2, false)
	var lieux: Array = [couloir, entree]
	lieux.append_array(chambres)
	_relier(g, h, lieux, true)
	for ligne in g:
		plan.append("".join(ligne))
	pieces.append({"type": "couloir", "nom": NOMS["couloir"], "rect": couloir, "niveau": 0})
	pieces.append({"type": "entree", "nom": NOMS["entree"], "rect": entree, "niveau": 0})
	_metiers(chambres, 0)
	_etager(h, L, P, c)
	# la maison bonus : une chance sur quatre (un tirage à part : le plan d'une graine n'en dépend pas)
	if not bonus_voulu.is_empty():
		_primer(bonus_voulu)
	else:
		_primer(tirage_bonus(graine).slice(0, 3 if chambres.size() >= 8 else 2))


# les portes : chaque pièce qui touche le couloir y ouvre ; entre voisines, et sur l'entrée, une fois sur deux
func _relier(g: Array, h: RandomNumberGenerator, lieux: Array, entree: bool) -> void:
	var liens := {}                # « i-j » → vrai, pour deux lieux qu'une porte relie
	for i in lieux.size():
		for j in range(i + 1, lieux.size()):
			var mur := _mur_commun(lieux[i], lieux[j])
			if mur.is_empty():
				continue
			var chance := 0.5
			if i == 0:
				chance = 1.0
			elif i == 1 and entree:
				chance = 0.6
			if h.randf() < chance:
				_percer(g, h, mur, i == 0)
				liens["%d-%d" % [i, j]] = true
	# personne n'est enfermé : une pièce que rien ne relie encore au couloir reçoit une porte vers une voisine qui l'est
	var relies := {0: true}
	if entree:
		relies[1] = true
	var change := true
	while change:
		change = false
		for cle in liens:
			var a := int(cle.get_slice("-", 0))
			var b := int(cle.get_slice("-", 1))
			if relies.has(a) != relies.has(b):
				relies[a] = true
				relies[b] = true
				change = true
		if not change:
			for i in range(1, lieux.size()):
				if relies.has(i):
					continue
				for j in lieux.size():
					if relies.has(j) and not _mur_commun(lieux[mini(i, j)], lieux[maxi(i, j)]).is_empty():
						_percer(g, h, _mur_commun(lieux[mini(i, j)], lieux[maxi(i, j)]), false)
						liens["%d-%d" % [mini(i, j), maxi(i, j)]] = true
						change = true
						break
				if change:
					break


# l'étage et le sous-sol. Au bout du couloir, côté est, la maison s'allonge d'une cage d'escalier : un palier, deux volées côte à côte
# (celle du nord monte à l'étage, celle du sud descend au sous-sol), un palier au bout. Chaque niveau a son couloir, au-dessus de celui
# du rez-de-chaussée, et ses pièces : toute la maison à l'étage, le fond seulement au sous-sol (devant, c'est la terre).
#   L, P : la maison sans sa cage ; c : la ligne du couloir
func _etager(h: RandomNumberGenerator, L: int, P: int, c: int) -> void:
	niveaux = [-1, 0, 1]
	cage = Rect2i(L - 1, c - 1, CAGE, 4)
	var g0: Array = []
	for ligne in plan:
		var cases: Array = []
		for x in L + CAGE:
			cases.append(ligne[x] if x < ligne.length() else "#")
		g0.append(cases)
	_creuser_cage(g0, 0)
	plan = []
	for ligne in g0:
		plan.append("".join(ligne))
	pieces.append({"type": "palier", "nom": NOMS["palier"], "rect": cage, "niveau": 0})
	for n in [1, -1]:
		var g: Array = []
		for z in P:
			var ligne: Array = []
			for x in L + CAGE:
				ligne.append("#")
			g.append(ligne)
		var couloir := Rect2i(1, c, L - 2, 2)
		_creuser(g, couloir)
		var chambres: Array = []
		_bande(g, h, chambres, 1, L - 2, 1, c - 2, true)
		if n == 1:
			_bande(g, h, chambres, 1, L - 2, c + 3, P - 2, false)
		var lieux: Array = [couloir]
		lieux.append_array(chambres)
		_relier(g, h, lieux, false)
		_creuser_cage(g, n)
		var lignes: Array = []
		for ligne in g:
			lignes.append("".join(ligne))
		plans[n] = lignes
		pieces.append({"type": "couloir", "nom": "le couloir de l'étage" if n == 1 else "le couloir du sous-sol", "rect": couloir, "niveau": n})
		pieces.append({"type": "palier", "nom": NOMS["palier"], "rect": cage, "niveau": n})
		_metiers(chambres, n)
	# les deux escaliers : d'où l'on y entre en bas, où l'on en sort en haut, et leurs marches
	var x := float(cage.position.x)
	var z := float(cage.position.y)
	escaliers.append({"de": 0, "bas": Vector3(x + 1.0, 0.0, z + 1.0), "haut": Vector3(x + 9.0, PAS, z + 1.0), "rect": Rect2(x + 2.0, z, 6.0, 2.0), "xb": x + 2.0, "xh": x + 8.0})
	escaliers.append({"de": -1, "bas": Vector3(x + 9.0, -PAS, z + 3.0), "haut": Vector3(x + 1.0, 0.0, z + 3.0), "rect": Rect2(x + 2.0, z + 2.0, 6.0, 2.0), "xb": x + 8.0, "xh": x + 2.0})


# la cage, à ce niveau : « e » des marches qui montent d'ici, « v » le vide au-dessus de marches qui arrivent d'en dessous
func _creuser_cage(g: Array, n: int) -> void:
	for k in CAGE:
		for r in 4:
			var l := "."
			if k >= 2 and k < 8:
				if n == 0:
					l = "e" if r < 2 else "v"
				elif n == 1:
					l = "v" if r < 2 else "."
				else:
					l = "." if r < 2 else "e"
			elif k >= 8 and n == 0:
				l = "#"                  # (sous le palier de l'étage, au-dessus de celui du sous-sol)
			g[cage.position.y + r][cage.position.x + k] = l


func _creuser(g: Array, r: Rect2i) -> void:
	for z in range(r.position.y, r.end.y):
		for x in range(r.position.x, r.end.x):
			g[z][x] = "."


# une bande de pièces côte à côte, de x0 à x1 ; les plus profondes sont parfois coupées en deux, en enfilade
func _bande(g: Array, h: RandomNumberGenerator, sortie: Array, x0: int, x1: int, z0: int, z1: int, fond: bool) -> void:
	var x := x0
	while x <= x1:
		var reste := x1 - x + 1
		var l := reste
		if reste >= 9:                      # de quoi faire deux pièces de quatre, et leur mur
			l = h.randi_range(4, mini(8, reste - 5))
		var profond := z1 - z0 + 1
		if profond >= 9 and l >= 4 and h.randf() < 0.6:
			var p := h.randi_range(4, profond - 5)
			# (celle qui touche le couloir d'abord : au fond de la maison c'est la plus au sud, devant c'est la plus au nord)
			if fond:
				sortie.append(Rect2i(x, z1 - p + 1, l, p))
				sortie.append(Rect2i(x, z0, l, profond - p - 1))
			else:
				sortie.append(Rect2i(x, z0, l, p))
				sortie.append(Rect2i(x, z0 + p + 1, l, profond - p - 1))
		else:
			sortie.append(Rect2i(x, z0, l, profond))
		x += l + 1
	for r in sortie:
		_creuser(g, r)


# le mur que deux lieux ont en commun : ses cases, là où une porte peut s'ouvrir (vide s'ils ne se touchent pas par un mur)
func _mur_commun(a: Rect2i, b: Rect2i) -> Array:
	var cases: Array = []
	if a.end.x + 1 == b.position.x or b.end.x + 1 == a.position.x:          # côte à côte : un mur debout entre eux
		var x := a.end.x if a.end.x + 1 == b.position.x else b.end.x
		for z in range(maxi(a.position.y, b.position.y), mini(a.end.y, b.end.y)):
			cases.append(Vector2i(x, z))
	elif a.end.y + 1 == b.position.y or b.end.y + 1 == a.position.y:        # l'un devant l'autre : un mur couché
		var z := a.end.y if a.end.y + 1 == b.position.y else b.end.y
		for x in range(maxi(a.position.x, b.position.x), mini(a.end.x, b.end.x)):
			cases.append(Vector2i(x, z))
	return cases


# une porte dans ce mur : de deux cases si la place y est (un canapé y passe), sinon d'une
func _percer(g: Array, h: RandomNumberGenerator, mur: Array, grande: bool) -> void:
	var n := 2 if mur.size() >= 2 and (grande or mur.size() >= 3) else 1
	if n == 2 and not grande and h.randf() < 0.35:
		n = 1
	var d := h.randi_range(0, mur.size() - n)
	for i in n:
		g[mur[d + i].y][mur[d + i].x] = "D"


# à chaque pièce son métier. Au rez-de-chaussée : la plus grande est le salon, la suivante la salle à manger, la cuisine la touche si
# elle peut ; le reste : un bureau, une chambre, un débarras. À l'étage : des chambres, la salle de bain (la plus petite), un bureau.
# Au sous-sol : la buanderie, la chaufferie, des débarras. Une maison de plain-pied a tout au même niveau.
func _metiers(chambres: Array, n: int) -> void:
	var ordre: Array = range(chambres.size())
	ordre.sort_custom(func(a, b): return chambres[a].get_area() > chambres[b].get_area() or (chambres[a].get_area() == chambres[b].get_area() and a < b))
	var metier := {}
	var suite := ["bureau", "chambre", "debarras", "chambre", "bureau", "chambre"]
	if n == 0:
		metier[ordre[0]] = "salon"
		if ordre.size() >= 2:
			metier[ordre[1]] = "manger"
		if ordre.size() >= 3:
			var cuisine := -1
			for i in ordre:
				if not metier.has(i) and not _mur_commun(chambres[mini(i, ordre[1])], chambres[maxi(i, ordre[1])]).is_empty():
					cuisine = i
					break
			if cuisine < 0:
				for i in ordre:
					if not metier.has(i):
						cuisine = i
						break
			if cuisine >= 0:
				metier[cuisine] = "cuisine"
	elif n == 1:
		suite = ["chambre", "chambre", "bureau", "chambre", "debarras", "chambre"]
		if ordre.size() >= 2:
			metier[ordre[ordre.size() - 1]] = "bain"
	else:
		suite = ["buanderie", "debarras", "chaufferie", "debarras", "debarras"]
	var k := 0
	for i in ordre:
		if not metier.has(i):
			metier[i] = suite[k % suite.size()]
			k += 1
	for i in chambres.size():
		pieces.append({"type": metier[i], "nom": NOMS[metier[i]], "rect": chambres[i], "niveau": n})


# ce que la graine réserve : rien (trois fois sur quatre), ou les pièces bonus de la maison, dans l'ordre où elles viendront
static func tirage_bonus(graine: int) -> Array:
	var h := RandomNumberGenerator.new()
	h.seed = graine * 7919 + 13
	if h.randf() >= R.CHANCE_BONUS:
		return []
	var sortes: Array = R.BONUS.duplicate()
	for i in range(sortes.size() - 1, 0, -1):
		var k := h.randi_range(0, i)
		var x = sortes[i]
		sortes[i] = sortes[k]
		sortes[k] = x
	return sortes


# des pièces ordinaires deviennent des pièces bonus : les débarras d'abord, puis le bureau, puis les chambres en trop (il en reste une)
func _primer(sortes: Array) -> void:
	var candidates: Array = []
	var gardee := -1
	for metier in ["debarras", "bureau", "chambre"]:
		var du_metier: Array = []
		for i in pieces.size():
			if pieces[i].type == metier:
				du_metier.append(i)
		if metier == "chambre" and not du_metier.is_empty():
			gardee = du_metier.pop_front()
		candidates.append_array(du_metier)
	if not bonus_voulu.is_empty() and gardee >= 0:      # (aux essais, on prend aussi la dernière chambre)
		candidates.append(gardee)
	for k in mini(sortes.size(), candidates.size()):
		var voulu: int = {"cave": -1, "garage": 0}.get(sortes[k], 9)      # la cave au sous-sol, le garage de plain-pied, si la place y est
		for i in range(k, candidates.size()):
			if pieces[candidates[i]].niveau == voulu:
				var x = candidates[k]
				candidates[k] = candidates[i]
				candidates[i] = x
				break
		var p: Dictionary = pieces[candidates[k]]
		p.type = sortes[k]
		p.nom = NOMS[sortes[k]]
		bonus.append(sortes[k])


# --- où l'on est ---

func case_de(p: Vector3) -> Vector2i:
	return Vector2i(clampi(int(floor(p.x)), 0, largeur - 1), clampi(int(floor(p.z)), 0, profondeur + COUR - 1))


func y_de(n: int) -> float:
	return n * PAS


# à cette hauteur, à quel niveau est-on ? (dans un escalier : celui d'en bas, jusqu'aux dernières marches)
func niveau_de(y: float) -> int:
	return clampi(int(floor((y + 0.8) / PAS)), niveaux.min(), niveaux.max())


# ce que pèse un niveau dans le quota : en entier là où l'on entre (et au premier sous-sol du bunker), pour un tiers plus loin
func poids(n: int) -> float:
	return 1.0 if (n == 0 or (lieu == "bunker" and n == -1)) else R.PART_ETAGES


# la radioactivité en ce point : de 0 (rien) à 1 (au cœur d'une zone)
func radiation(p: Vector3) -> float:
	var n := niveau_de(p.y)
	var pire := 0.0
	for z in radios:
		if z.niveau == n:
			var d: float = 0.0 if z.rect.has_point(Vector2(p.x, p.z)) else Vector2(maxf(maxf(z.rect.position.x - p.x, p.x - z.rect.end.x), 0.0), maxf(maxf(z.rect.position.y - p.z, p.z - z.rect.end.y), 0.0)).length()
			pire = maxf(pire, clampf(1.0 - d / 2.0, 0.0, 1.0))      # (elle déborde de deux mètres, en s'éteignant)
	return pire


# la couche de ce qu'on voit à ce niveau. Une seule pour tous : séparer les niveaux par couches, chacune avec ses lampes, laissait l'écran
# noir sous Firefox (Windows). On n'en a plus besoin : seules les lampes du niveau où l'on est sont allumées (regarder_de).
func couche(_n: int) -> int:
	return 1


func centre(c: Vector2i, n: int = 0) -> Vector3:
	return Vector3(c.x + 0.5, y_de(n), c.y + 0.5)


func lettre(x: int, z: int, n: int = 0) -> String:
	if z < 0 or z >= profondeur or x < 0 or x >= largeur or not plans.has(n):
		return " "
	return plans[n][z][x]


# l'escalier où l'on est (sur ses marches), ou rien
func escalier_sous(p: Vector3):
	for e in escaliers:
		if e.rect.has_point(Vector2(p.x, p.z)) and p.y > y_de(e.de) - 0.6 and p.y < y_de(e.de) + PAS + 0.6:
			return e
	return null


# la hauteur du sol sous ce point : celle de son niveau, ou celle de la marche
func sol(p: Vector3) -> float:
	var e = escalier_sous(p)
	if e != null:
		return y_de(e.de) + clampf((p.x - e.xb) / (e.xh - e.xb), 0.0, 1.0) * PAS
	return y_de(niveau_de(p.y))


# pour aller du niveau a vers le niveau b : l'escalier à prendre, par où l'on y entre, par où l'on en sort
func escalier_entre(a: int, b: int) -> Dictionary:
	for e in escaliers:
		if b > a and e.de == a:
			return {"entree": e.bas, "sortie": e.haut}
		if b < a and e.de == a - 1:
			return {"entree": e.haut, "sortie": e.bas}
	return {}


func dedans(p: Vector3) -> bool:
	return p.x > 0.0 and p.x < largeur and p.z > 0.0 and p.z < profondeur


# chargé : dans la caisse du camion, sur son plancher
func dans_zone(p: Vector3) -> bool:
	return zone.has_point(Vector2(p.x, p.z)) and p.y > PLATEAU - 0.1 and p.y < PLATEAU + 2.9


# au camion, ou tout près : là où un porteur reprend ses esprits
func pres_du_camion(p: Vector3) -> bool:
	return camion.grow(2.5).has_point(Vector2(p.x, p.z)) and p.y > -1.0 and p.y < 4.0


func depart(k: int) -> Vector3:
	return Vector3(porte_x + [0.0, -1.5, 1.5][k % 3], 0.05, profondeur + 2.2 + float(k / 3) * 0.9)     # entre la porte et le camion, le premier face à la porte


# dans une pièce, ce qu'il faut laisser libre devant chacune de ses portes et de ses ouvertures (des rectangles, en mètres)
func devants_de_porte(r: Rect2i, n: int = 0) -> Array:
	var libres: Array = []
	for x in range(r.position.x, r.end.x):
		if lettre(x, r.position.y - 1, n) in ["D", "P", "."]:
			libres.append(Rect2(x, r.position.y, 1.0, 1.4))
		if lettre(x, r.end.y, n) in ["D", "P", "."]:
			libres.append(Rect2(x, r.end.y - 1.4, 1.0, 1.4))
	for z in range(r.position.y, r.end.y):
		if lettre(r.position.x - 1, z, n) in ["D", "P", "."]:
			libres.append(Rect2(r.position.x, z, 1.4, 1.0))
		if lettre(r.end.x, z, n) in ["D", "P", "."]:       # (le couloir s'ouvre sur le palier)
			libres.append(Rect2(r.end.x - 1.4, z, 1.4, 1.0))
	return libres


# le chemin de la chose, de case en case (vide s'il n'y en a pas) ; d'un niveau à l'autre, par les escaliers
func chemin(de: Vector3, vers: Vector3) -> PackedVector3Array:
	var sortie := PackedVector3Array()
	var n := niveau_de(de.y)
	var but := niveau_de(vers.y)
	var ici := de
	while n != but:
		var e := escalier_entre(n, but)
		if e.is_empty():
			return PackedVector3Array()
		var bout := _chemin_plat(ici, e.entree, n)
		if bout.is_empty():
			return PackedVector3Array()
		sortie.append_array(bout)
		ici = e.sortie
		n += 1 if but > n else -1
	var fin := _chemin_plat(ici, vers, n)
	if fin.is_empty():
		return PackedVector3Array()
	sortie.append_array(fin)
	return sortie


func _chemin_plat(de: Vector3, vers: Vector3, n: int) -> PackedVector3Array:
	var sortie := PackedVector3Array()
	var g: AStarGrid2D = grilles[n]
	var a := case_de(de)
	var b := case_de(vers)
	if not g.is_in_boundsv(a) or not g.is_in_boundsv(b):
		return sortie
	if g.is_point_solid(b):
		b = _case_libre_pres(g, b)
	if g.is_point_solid(a):
		a = _case_libre_pres(g, a)
	for c in g.get_id_path(a, b):
		sortie.append(centre(c, n))
	return sortie


func _case_libre_pres(g: AStarGrid2D, c: Vector2i) -> Vector2i:
	for r in range(1, 4):
		for dy in range(-r, r + 1):
			for dx in range(-r, r + 1):
				var v := Vector2i(c.x + dx, c.y + dy)
				if g.is_in_boundsv(v) and not g.is_point_solid(v):
					return v
	return c


# une case de sol dans la maison, au hasard, à n'importe quel niveau (là où va rôder la chose)
func case_au_hasard(h: RandomNumberGenerator) -> Vector3:
	for i in 50:
		var n: int = niveaux[h.randi_range(0, niveaux.size() - 1)]
		var c := Vector2i(h.randi_range(1, largeur - 2), h.randi_range(1, profondeur - 2))
		if not grilles[n].is_point_solid(c):
			return centre(c, n)
	return taniere


# voit-on d'un point à l'autre ? Les murs et les portes claquées cachent ; et les meubles, si on le demande.
func voit(de: Vector3, vers: Vector3, masque: int = 1) -> bool:
	var q := PhysicsRayQueryParameters3D.create(de, vers, masque)
	return get_world_3d().direct_space_state.intersect_ray(q).is_empty()


# --- ce que le chat peut faire à la maison ---

# près de la cage d'escalier (à moins de tant de mètres), on voit un peu des autres niveaux : leurs lampes et leurs meubles de là
const VUE_CAGE := 7.0
const AUTOUR_CAGE := 9.0

# voit-on ce point, d'où l'on est ? Ce qui est à son niveau, toujours ; d'un autre, seulement autour de la cage, quand on en est près
func en_vue(p: Vector3, n: int) -> bool:
	return n == _vu_n or (_vu_puits >= 0 and puits[_vu_puits].grow(AUTOUR_CAGE).has_point(Vector2(p.x, p.z)))


# le joueur est à ce niveau, à cet endroit : n'allumer que les lampes qu'il peut voir (le moteur n'en dessine qu'une trentaine à la fois,
# et un téléphone bien moins sans peine ; au-delà, l'écran s'éteint)
func regarder_de(p: Vector3) -> void:
	_vu_n = niveau_de(p.y)
	_vu_puits = -1
	for i in puits.size():                 # près de la cage, ou d'un hall : on voit ce qui l'entoure aux autres niveaux
		if puits[i].grow(VUE_CAGE if i == 0 else 2.0).has_point(Vector2(p.x, p.z)):
			_vu_puits = i
	_vu_pres = _vu_puits >= 0
	for l in lampes:
		l.lumiere.visible = eclairee and en_vue(l.lumiere.position, l.niveau)


# les lampes du manoir vacillent, comme des flammes
func _process(_dt: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0
	for l in lampes:
		if not l.lumiere.visible:
			continue
		if l.force == 0.0:
			l.force = l.lumiere.light_energy
		match l.genre:
			0:
				l.lumiere.light_energy = l.force * (0.9 + 0.07 * sin(t * 7.3 + l.phase) + 0.05 * sin(t * 17.9 + l.phase * 2.3))
			1:                       # un néon : il bourdonne
				l.lumiere.light_energy = l.force * (0.94 + 0.06 * sin(t * 50.0 + l.phase))
			2:                       # un néon qui grésille : il s'éteint par à-coups, parfois longtemps
				l.lumiere.light_energy = 0.0 if coupee(l.phase, t) else l.force * (0.8 + 0.2 * sin(t * 37.0 + l.phase))
			4:                       # une veilleuse : elle ne bouge pas
				l.lumiere.light_energy = l.force
			3:                       # un feu rouge : il tourne
				l.lumiere.light_color = Color(1.0, 0.12, 0.08)
				l.lumiere.light_energy = l.force * 1.3 * maxf(0.0, sin(t * 3.2 + l.phase))


# une lampe qui grésille est-elle coupée, à cet instant ?
static func coupee(phase: float, t: float) -> bool:
	return (sin(t * 1.7 + phase) > 0.55 and sin(t * 23.0 + phase * 3.0) > -0.2) or sin(t * 0.31 + phase * 1.7) > 0.86


# ce point est-il éclairé ? (une lampe de son niveau, allumée, assez près) ; au musée, les Sentinelles n'en demandent pas plus
func eclaire(p: Vector3) -> bool:
	if not eclairee:
		return false
	var n := niveau_de(p.y)
	var t := Time.get_ticks_msec() / 1000.0
	for l in lampes:
		if l.niveau != n or l.genre == 3:
			continue
		if l.genre == 2 and coupee(l.phase, t):
			continue
		if l.lumiere.position.distance_to(p + Vector3(0.0, 1.2, 0.0)) < l.lumiere.omni_range * 0.85:
			return true
	return false


func lumieres(oui: bool) -> void:
	eclairee = oui
	for l in lampes:
		l.lumiere.visible = oui and en_vue(l.lumiere.position, l.niveau)
		l.ampoule.material_override = mat(Color(1.0, 0.85, 0.55), 2.5) if oui else mat(Color(0.12, 0.11, 0.1))


func verrouiller(i: int, oui: bool) -> void:
	if i < 0 or i >= portes.size():
		return
	var p: Dictionary = portes[i]
	p.verrou = oui
	p.corps.visible = oui
	p.forme.disabled = not oui


# --- la construction ---

func mat(c: Color, lueur: float = 0.0) -> StandardMaterial3D:
	var cle := "%s/%s" % [c.to_html(), lueur]
	if not _mats.has(cle):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 0.9
		if lueur > 0.0:
			m.emission_enabled = true
			m.emission = c
			m.emission_energy_multiplier = lueur
		_mats[cle] = m
	return _mats[cle]


func _teinte_qui_luit(lueur: float) -> StandardMaterial3D:
	var cle := "teinte/%s" % lueur
	if not _mats.has(cle):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.9
		m.emission_enabled = true
		m.emission = Color(0.75, 0.05, 0.04)
		m.emission_energy_multiplier = lueur
		_mats[cle] = m
	return _mats[cle]


func _boite(parent: Node3D, c: Vector3, t: Vector3, m: Material, solide: bool = true) -> void:
	if parent == _decor and m is StandardMaterial3D and not m.emission_enabled:
		# une boîte du décor : on ne la dessine pas seule, on la fondra avec ses voisines (_fondre)
		var sorte := _matiere
		if lieu == "bunker":                 # tout y est de béton
			sorte = {"mur": "beton", "bois": "beton", "pierre": "beton"}.get(sorte, sorte)
		elif lieu == "musee":                # des murs tendus de couleur
			sorte = {"mur": "galerie"}.get(sorte, sorte)
		var cle := "%s/%d/%d/%d" % [sorte, int(floor(c.x / 6.0)), int(round(c.y / PAS)), int(floor(c.z / 6.0))]
		if not _pans.has(cle):
			_pans[cle] = Boites.new()
		_pans[cle].ajouter(c, t, m.albedo_color)
	else:
		var mesh := MeshInstance3D.new()
		var b := BoxMesh.new()
		b.size = t
		mesh.mesh = b
		mesh.material_override = m
		mesh.position = c
		parent.add_child(mesh)
	if solide and parent is CollisionObject3D:
		var forme := CollisionShape3D.new()
		var s := BoxShape3D.new()
		s.size = t
		forme.shape = s
		forme.position = c
		parent.add_child(forme)


# le décor, fondu : un maillage par carré de six mètres et par niveau (une lampe n'éclaire que ce qui est près d'elle, et chaque
# maillage n'en compte que peu), au lieu d'un par mur
func _fondre() -> void:
	for cle in _pans:
		var mesh: MeshInstance3D = _pans[cle].noeud(cle.get_slice("/", 0))
		mesh.name = "Pan_" + cle.replace("/", "_")
		add_child(mesh)
	_pans.clear()


# un meuble fixe (une baignoire, un plan de travail, un tapis) : des boîtes posées en un point, tournées ; solide ou non
func ajouter_decor(d: Dictionary) -> void:
	var corps := StaticBody3D.new()
	corps.collision_layer = 1 if d.get("solide", true) else 0
	corps.collision_mask = 0
	corps.position = d.pos
	corps.rotation.y = d.yaw
	add_child(corps)
	var fondu := Boites.new()        # ce qui ne luit pas : un seul maillage pour tout le meuble
	for b in d.boites:               # (une boîte : son milieu, sa taille, sa couleur ; et, si elle est tournée ou qu'elle luit, de combien)
		var tour: float = b[3] if b.size() > 3 else 0.0
		var lueur: float = b[4] if b.size() > 4 else 0.0
		if lueur > 0.0 and tour == 0.0:
			_boite(corps, b[0], b[1], mat(b[2], lueur), d.get("solide", true))
			continue
		fondu.ajouter(b[0], b[1], b[2], Basis(Vector3.UP, tour))
		if d.get("solide", true):
			var forme := CollisionShape3D.new()
			var s := BoxShape3D.new()
			s.size = b[1]
			forme.shape = s
			forme.position = b[0]
			forme.rotation.y = tour
			corps.add_child(forme)
	if not fondu.vide():
		var mesh := fondu.noeud()
		if d.boites[0].size() > 4 and d.boites[0][4] > 0.0:      # (un tracé qui luit, au sol : toutes ses boîtes luisent pareil)
			mesh.material_override = _teinte_qui_luit(d.boites[0][4])
		corps.add_child(mesh)


func _sol() -> void:
	var l := float(largeur)
	var p := float(profondeur)
	# la cour : un sol solide, devant la maison (dans la maison, chaque niveau a son plancher : il faut des trous pour les escaliers)
	var forme := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(160.0, 1.0, 120.0)
	forme.shape = s
	forme.position = Vector3(l * 0.5, -0.5, p + 60.0)
	_decor.add_child(forme)
	_matiere = "herbe"
	_boite(_decor, Vector3(l * 0.5, -0.06, p + 44.9), Vector3(110.0, 0.1, 90.0), mat({"bunker": Color(0.2, 0.19, 0.17), "musee": Color(0.16, 0.17, 0.15)}.get(lieu, Color(0.1, 0.15, 0.1))), false)          # l'herbe : devant la maison, pas dessous (elle bouchait l'escalier du sous-sol)
	_matiere = "pierre"
	_boite(_decor, Vector3(porte_x, -0.04, p + 1.0), Vector3(3.0, 0.1, 2.0), mat(Color(0.42, 0.42, 0.44)), false)            # le seuil
	_boite(_decor, Vector3(porte_x, -0.045, p + 2.6), Vector3(3.6, 0.1, 2.6), mat(Color(0.3, 0.3, 0.32)), false)             # l'allée
	for n in niveaux:
		_plancher(n, n == niveaux.min())
	_plancher(niveaux.max() + 1, false)        # le toit
	for piece in pieces:                   # le sol de chaque pièce, à sa couleur
		if piece.type == "palier":
			continue
		var r: Rect2i = piece.rect
		if piece.type == "passerelle":
			continue
		_matiere = "pierre" if piece.type in ["cuisine", "bain", "buanderie", "chaufferie", "cave", "garage", "tresor"] else "bois"      # du carrelage, de la dalle, ou du parquet
		if lieu == "musee" and piece.type in MARBRE:
			_matiere = "marbre"
		_boite(_decor, Vector3(r.position.x + r.size.x * 0.5, y_de(piece.niveau) - 0.045, r.position.y + r.size.y * 0.5), Vector3(r.size.x, 0.1, r.size.y), mat(SOLS[piece.type]), false)
	# la clôture de la cour : trois côtés
	_matiere = "grain"
	var bois := mat(Color(0.1, 0.1, 0.11))
	var fond := p + float(COUR)
	_boite(_decor, Vector3(0.5, 1.5, p + COUR * 0.5), Vector3(0.3, 3.0, COUR), bois)
	_boite(_decor, Vector3(l - 0.5, 1.5, p + COUR * 0.5), Vector3(0.3, 3.0, COUR), bois)
	_boite(_decor, Vector3(l * 0.5, 1.5, fond - 0.5), Vector3(l, 3.0, 0.3), bois)


# le plancher d'un niveau, qui est aussi le plafond de celui d'en dessous : par morceaux (une lampe n'éclaire que ce qui est près
# d'elle, et chaque morceau n'en compte que peu), et troué là où passe un escalier
func _plancher(n: int, fond: bool) -> void:
	for z0 in range(0, profondeur, 6):
		for x0 in range(0, largeur, 6):
			var t := Vector2i(mini(6, largeur - x0), mini(6, profondeur - z0))
			var troue := false
			for z in range(z0, z0 + t.y):
				for x in range(x0, x0 + t.x):
					troue = troue or lettre(x, z, n) in ["v", "g"]
			if not troue:
				_dalle(n, fond, Rect2(x0, z0, t.x, t.y))
				continue
			for z in range(z0, z0 + t.y):            # autour du trou : ligne à ligne
				var x := x0
				while x < x0 + t.x:
					var k := 0
					while x + k < x0 + t.x and not lettre(x + k, z, n) in ["v", "g"]:
						k += 1
					if k > 0:
						_dalle(n, fond, Rect2(x, z, k, 1))
					x += k + 1


func _dalle(n: int, fond: bool, r: Rect2) -> void:
	var y := y_de(n)
	var milieu := Vector3(r.position.x + r.size.x * 0.5, y, r.position.y + r.size.y * 0.5)
	var forme := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = Vector3(r.size.x, 0.3, r.size.y)
	forme.shape = s
	forme.position = milieu + Vector3(0, -0.15, 0)
	_decor.add_child(forme)
	if n <= niveaux.max():                 # le dessus, qu'éclairent les lampes de ce niveau
		_matiere = "bois" if n >= 0 else "pierre"
		_boite(_decor, milieu + Vector3(0, -0.085, 0), Vector3(r.size.x, 0.15, r.size.y), mat(Color(0.34, 0.35, 0.36) if lieu == "bunker" else (Color(0.3, 0.21, 0.14) if n >= 0 else Color(0.3, 0.3, 0.31))), false)
	if not fond:                           # le dessous : le plafond du niveau d'en dessous
		_matiere = "bois"                      # (un plafond à lattes, sombre)
		_boite(_decor, milieu + Vector3(0, -0.225, 0), Vector3(r.size.x, 0.15, r.size.y), mat(Color(0.3, 0.31, 0.32) if lieu == "bunker" else Color(0.2, 0.16, 0.13)), false)


func _murs(n: int) -> void:
	var mur := mat(Color(0.86, 0.84, 0.8) if n >= 0 else Color(0.5, 0.49, 0.48))      # (la couleur est dans la texture : le lambris, le papier peint)
	var battant := mat(Color(0.28, 0.17, 0.1))
	if lieu == "bunker":
		mur = mat(Color(0.62, 0.63, 0.62))
		battant = mat(Color(0.3, 0.33, 0.3))
	elif lieu == "musee":                  # un rouge profond en bas, un vert sombre à l'étage, la pierre au sous-sol
		mur = mat(Color(0.62, 0.27, 0.24) if n == 0 else (Color(0.3, 0.44, 0.38) if n > 0 else Color(0.6, 0.58, 0.55)))
		battant = mat(Color(0.32, 0.2, 0.12))
	var haut: float = R.HAUTEUR - PORTE_HAUT
	var y := y_de(n)
	var p: Array = plans[n]
	_matiere = "mur" if n >= 0 else "pierre"
	for z in profondeur:
		var x := 0
		while x < largeur:
			var l: String = p[z][x]
			var k := 1
			while x + k < largeur and p[z][x + k] == l and k < 8:      # (par morceaux de huit mètres au plus : les lampes)
				k += 1
			if l == "#":
				_boite(_decor, Vector3(x + k * 0.5, y + R.HAUTEUR * 0.5, z + 0.5), Vector3(k, R.HAUTEUR, 1.0), mur)
			elif l == "D" or l == "P":
				_boite(_decor, Vector3(x + k * 0.5, y + PORTE_HAUT + haut * 0.5, z + 0.5), Vector3(k, haut, 1.0), mur)
			x += k
	# les portes du dedans : un battant par porte, couché ou debout selon son mur
	var vues := {}
	for z in profondeur:
		for x in largeur:
			if p[z][x] != "D" or vues.has(Vector2i(x, z)):
				continue
			var nx := 1
			while lettre(x + nx, z, n) == "D":
				nx += 1
			var nz := 1
			while nx == 1 and lettre(x, z + nz, n) == "D":
				nz += 1
			var debout := nz > 1 or (nx == 1 and lettre(x, z - 1, n) == "#" and lettre(x, z + 1, n) == "#")    # le mur court du nord au sud
			for i in nx:
				for k in nz:
					vues[Vector2i(x + i, z + k)] = true
			_porte(Vector3(x + nx * 0.5, y + PORTE_HAUT * 0.5, z + nz * 0.5), Vector3(0.2 if debout else float(nx), PORTE_HAUT, float(nz) if debout else 0.2), battant, n)
	if cage.size.x == 0 or lieu == "bunker" or lieu == "musee":
		return
	# dans la cage : une cloison entre les deux volées ; à l'étage, un garde-corps au bord du vide ; au sous-sol, le dessous des marches est clos
	var cx := float(cage.position.x)
	var cz := float(cage.position.y)
	_boite(_decor, Vector3(cx + 5.0, y + R.HAUTEUR * 0.5, cz + 2.0), Vector3(6.0, R.HAUTEUR, 0.12), mur)
	_matiere = "grain"
	if n == 1:
		_boite(_decor, Vector3(cx + 2.06, y + 0.5, cz + 1.0), Vector3(0.12, 1.0, 2.0), mat(Color(0.28, 0.17, 0.1)))
	elif n == -1:
		_boite(_decor, Vector3(cx + 2.06, y + R.HAUTEUR * 0.5, cz + 3.0), Vector3(0.12, R.HAUTEUR, 2.0), mur)


# le manoir, vu de la cour : une façade de pierre et ses fenêtres, un toit d'ardoise et ses cheminées, un porche, une grille, des
# arbres morts, quelques tombes, la lune. Rien de tout cela n'arrête personne : c'est pour l'œil.
func _dehors() -> void:
	var l := float(largeur)
	var p := float(profondeur)
	var haut: float = y_de(niveaux.max()) + R.HAUTEUR + 0.3       # le haut des murs
	var h := RandomNumberGenerator.new()
	h.seed = largeur * 131 + profondeur * 17 + int(porte_x)
	var pierre := Boites.new()
	var deco := Boites.new()
	var gris := Color(0.36, 0.36, 0.39)
	# la façade : de la pierre devant le mur, de part et d'autre de la porte, et au-dessus
	var p0 := porte_x - 1.0
	var p1 := porte_x + 1.0
	pierre.ajouter(Vector3(p0 * 0.5, haut * 0.5, p + 0.04), Vector3(p0, haut, 0.08), gris)
	pierre.ajouter(Vector3((p1 + l) * 0.5, haut * 0.5, p + 0.04), Vector3(l - p1, haut, 0.08), gris)
	pierre.ajouter(Vector3(porte_x, (PORTE_HAUT + haut) * 0.5, p + 0.04), Vector3(2.0, haut - PORTE_HAUT, 0.08), gris)
	pierre.ajouter(Vector3(l * 0.5, 0.25, p + 0.12), Vector3(l, 0.5, 0.16), gris.darkened(0.25))                    # le soubassement
	pierre.ajouter(Vector3(l * 0.5, haut + 0.12, p + 0.1), Vector3(l + 0.4, 0.24, 0.5), gris.lightened(0.1))        # la corniche
	# les fenêtres : hautes, à croisillons ; quelques-unes éclairées, d'autres condamnées
	var lueurs := Node3D.new()
	add_child(lueurs)
	for n in niveaux:
		if n < 0:
			continue
		var x := 2.0
		while x < l - 2.0:
			if absf(x - porte_x) > 2.4:
				var y := y_de(n) + 1.55
				var sort := h.randf()
				deco.ajouter(Vector3(x, y, p + 0.1), Vector3(1.3, 1.9, 0.1), Color(0.14, 0.11, 0.09))                 # le cadre
				if sort < 0.2:                                           # condamnée : trois planches en travers
					for k in 3:
						deco.ajouter(Vector3(x, y - 0.6 + k * 0.6, p + 0.17), Vector3(1.4, 0.22, 0.04), Color(0.3, 0.21, 0.13), Basis(Vector3.BACK, h.randf_range(-0.12, 0.12)))
				else:
					var vitre := mat(Color(0.95, 0.75, 0.35), 0.9) if sort > 0.78 else mat(Color(0.05, 0.07, 0.12))
					_boite(lueurs, Vector3(x, y, p + 0.14), Vector3(1.06, 1.66, 0.04), vitre, false)
					deco.ajouter(Vector3(x, y, p + 0.17), Vector3(0.07, 1.66, 0.04), Color(0.14, 0.11, 0.09))
					deco.ajouter(Vector3(x, y + 0.25, p + 0.17), Vector3(1.06, 0.07, 0.04), Color(0.14, 0.11, 0.09))
				pierre.ajouter(Vector3(x, y - 1.02, p + 0.14), Vector3(1.5, 0.12, 0.2), gris.lightened(0.12))            # l'appui
			x += 3.0
	# le toit : deux pans d'ardoise, et deux cheminées
	var ardoise := Color(0.13, 0.14, 0.18)
	var pente := 0.6
	var rampant := (p * 0.5 + 0.8) / cos(pente)
	for cote: float in [-1.0, 1.0]:
		deco.ajouter(Vector3(l * 0.5, haut + sin(pente) * rampant * 0.5, p * 0.5 + cote * cos(pente) * rampant * 0.5), Vector3(l + 1.2, 0.2, rampant), ardoise, Basis(Vector3.RIGHT, cote * pente))
	for cx: float in [l * 0.22, l * 0.7]:
		pierre.ajouter(Vector3(cx, haut + 2.6, p * 0.5 + 3.0), Vector3(1.1, 5.0, 1.1), gris.darkened(0.2))
		pierre.ajouter(Vector3(cx, haut + 5.2, p * 0.5 + 3.0), Vector3(1.4, 0.3, 1.4), gris.darkened(0.35))
	# le porche : deux colonnes, un auvent
	for cote: float in [-1.0, 1.0]:
		pierre.ajouter(Vector3(porte_x + cote * 1.6, 1.4, p + 1.8), Vector3(0.36, 2.8, 0.36), gris.lightened(0.15))
		pierre.ajouter(Vector3(porte_x + cote * 1.6, 0.15, p + 1.8), Vector3(0.6, 0.3, 0.6), gris)
	deco.ajouter(Vector3(porte_x, 3.0, p + 1.0), Vector3(4.2, 0.25, 2.4), ardoise, Basis(Vector3.RIGHT, 0.12))
	# la grille de la cour, devant la palissade : des barreaux, des piliers
	var fer := Color(0.05, 0.05, 0.06)
	var fond := p + float(COUR) - 0.75
	var bx := 1.0
	while bx < l - 0.9:
		deco.ajouter(Vector3(bx, 1.3, fond), Vector3(0.07, 2.6, 0.07), fer)
		deco.ajouter(Vector3(bx, 2.68, fond), Vector3(0.14, 0.16, 0.14), fer, Basis(Vector3.UP, PI * 0.25))
		bx += 0.5
	deco.ajouter(Vector3(l * 0.5, 2.2, fond), Vector3(l - 2.0, 0.08, 0.06), fer)
	deco.ajouter(Vector3(l * 0.5, 0.5, fond), Vector3(l - 2.0, 0.08, 0.06), fer)
	# des arbres morts, le long des côtés ; et des tombes
	for k in 5:
		var gauche := k % 2 == 0
		var ax := h.randf_range(1.6, 3.2) if gauche else h.randf_range(l - 3.2, l - 1.6)
		if absf(ax - porte_x) < 5.0:
			continue
		var az := p + 2.5 + k * 1.9
		var tronc := h.randf_range(2.6, 3.8)
		var ecorce := Color(0.12, 0.1, 0.09)
		deco.ajouter(Vector3(ax, tronc * 0.5, az), Vector3(0.34, tronc, 0.34), ecorce, Basis(Vector3.BACK, h.randf_range(-0.1, 0.1)))
		for b in 4:                                       # ses branches, nues
			var tour := h.randf() * TAU
			var leve := h.randf_range(0.5, 1.0)
			var long := h.randf_range(1.0, 1.9)
			var base := Basis(Vector3.UP, tour) * Basis(Vector3.BACK, leve)
			deco.ajouter(Vector3(ax, tronc * h.randf_range(0.6, 1.0), az) + base * Vector3(long * 0.5, 0, 0), Vector3(long, 0.13, 0.13), ecorce, base)
	for k in 6:
		var tx := h.randf_range(1.8, 4.5) if k % 2 == 0 else h.randf_range(l - 4.5, l - 1.8)
		if absf(tx - porte_x) < 4.2:
			continue
		var tz := p + 3.0 + h.randf_range(0.0, 7.0)
		var penche := Basis(Vector3.UP, h.randf_range(-0.4, 0.4)) * Basis(Vector3.BACK, h.randf_range(-0.14, 0.14))
		pierre.ajouter(Vector3(tx, 0.45, tz), Vector3(0.6, 0.9, 0.16), gris.lightened(0.1), penche)
		pierre.ajouter(Vector3(tx, 0.95, tz), Vector3(0.4, 0.14, 0.16), gris.lightened(0.1), penche)
	add_child(pierre.noeud("pierre"))
	add_child(deco.noeud("grain"))
	# la lune, pâle, au-dessus du toit
	var lune := MeshInstance3D.new()
	var disque := SphereMesh.new()
	disque.radius = 5.0
	disque.height = 10.0
	lune.mesh = disque
	lune.position = Vector3(l * 0.5 - 30.0, 55.0, p * 0.5 - 70.0)
	var pale := StandardMaterial3D.new()
	pale.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	pale.albedo_color = Color(0.85, 0.88, 0.8)
	pale.disable_fog = true
	lune.material_override = pale
	add_child(lune)


# les passerelles et leurs plates-formes : du caillebotis, qu'on voit d'en dessous
func _caillebotis(n: int) -> void:
	var y := y_de(n)
	var grille_ := Boites.new()
	for z in profondeur:
		var x := 0
		while x < largeur:
			var k := 0
			while x + k < largeur and plans[n][z][x + k] == "g":
				k += 1
			if k > 0:
				var milieu := Vector3(x + k * 0.5, y - 0.04, z + 0.5)
				grille_.ajouter(milieu, Vector3(k, 0.08, 1.0), Color(0.5, 0.52, 0.5) if lieu == "bunker" else Color(0.42, 0.28, 0.17))
				var forme := CollisionShape3D.new()
				var b := BoxShape3D.new()
				b.size = Vector3(k, 0.08, 1.0)
				forme.shape = b
				forme.position = milieu
				_decor.add_child(forme)
				# (une poutrelle dessous, tous les deux mètres)
				if z % 2 == 0 and lieu == "bunker":
					_matiere = "metal"
					_boite(_decor, milieu + Vector3(0, -0.14, 0), Vector3(k, 0.2, 0.12), mat(Color(0.2, 0.21, 0.22)), false)
			x += k + 1
	if not grille_.vide():
		add_child(grille_.noeud("grille" if lieu == "bunker" else "bois"))      # (au musée, la galerie est un vrai plancher)


# les garde-corps : partout où le sol donne sur le vide ou sur le flanc d'une volée, sauf là où l'on s'engage dans l'escalier
func _garde_corps(n: int) -> void:
	var y := y_de(n)
	var fer := mat(Color(0.75, 0.6, 0.1) if lieu == "bunker" else Color(0.32, 0.22, 0.12))      # (au musée : du bois sombre, ciré)
	_matiere = "metal" if lieu == "bunker" else "grain"
	for z in profondeur:
		for x in largeur:
			if not plans[n][z][x] in [".", "g"]:
				continue
			for d: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var voisin := lettre(x + d.x, z + d.y, n)
				if voisin != "v" and voisin != "e":
					continue
				var libre := false                 # l'entrée d'une volée : en haut de celle qui descend, en bas de celle qui monte
				for e in escaliers:
					if not e.rect.has_point(Vector2(x + d.x + 0.5, z + d.y + 0.5)) or d.y != 0:
						continue
					if voisin == "v" and e.de == n - 1 and signf(e.xb - e.xh) == float(d.x):      # (on y entre par le haut, en allant vers le bas)
						libre = true
					if voisin == "e" and e.de == n and signf(e.xh - e.xb) == float(d.x):          # (et par le bas, en allant vers le haut)
						libre = true
				if libre:
					continue
				var bord := Vector3(x + 0.5 + d.x * 0.47, y, z + 0.5 + d.y * 0.47)
				var long := Vector3(0.05, 0.05, 1.0) if d.x != 0 else Vector3(1.0, 0.05, 0.05)
				_boite(_decor, bord + Vector3(0, 1.0, 0), long, fer, false)
				_boite(_decor, bord + Vector3(0, 0.55, 0), long, fer, false)
				_boite(_decor, bord + Vector3(0, 0.5, 0) + (Vector3(0, 0, 0.47) if d.x != 0 else Vector3(0.47, 0, 0)), Vector3(0.05, 1.0, 0.05), fer, false)
				var forme := CollisionShape3D.new()
				var b := BoxShape3D.new()
				b.size = Vector3(0.06, 1.05, 1.0) if d.x != 0 else Vector3(1.0, 1.05, 0.06)
				forme.shape = b
				forme.position = bord + Vector3(0, 0.525, 0)
				_decor.add_child(forme)


# le bunker, vu de la cour : un blockhaus de béton à demi enterré, sa porte blindée, des bandes de danger, une antenne, des barbelés
func _dehors_bunker() -> void:
	var l := float(largeur)
	var p := float(profondeur)
	var haut: float = R.HAUTEUR + 0.3
	var beton := Boites.new()
	var deco := Boites.new()
	var gris := Color(0.5, 0.5, 0.48)
	var p0 := porte_x - 1.0
	var p1 := porte_x + 1.0
	beton.ajouter(Vector3(p0 * 0.5, haut * 0.5, p + 0.06), Vector3(p0, haut, 0.12), gris)
	beton.ajouter(Vector3((p1 + l) * 0.5, haut * 0.5, p + 0.06), Vector3(l - p1, haut, 0.12), gris)
	beton.ajouter(Vector3(porte_x, (PORTE_HAUT + haut) * 0.5, p + 0.06), Vector3(2.0, haut - PORTE_HAUT, 0.12), gris)
	beton.ajouter(Vector3(l * 0.5, haut + 0.3, p - 0.4), Vector3(l + 1.0, 0.6, 2.0), gris.darkened(0.15))               # l'avancée du toit
	for cote: float in [-1.0, 1.0]:                # les contreforts de la porte, et leurs bandes jaunes et noires
		beton.ajouter(Vector3(porte_x + cote * 1.5, haut * 0.5, p + 0.5), Vector3(0.8, haut, 1.0), gris.darkened(0.1), Basis(Vector3.BACK, cote * -0.08))
		for k in 5:
			deco.ajouter(Vector3(porte_x + cote * 1.06, 0.3 + k * 0.45, p + 0.14), Vector3(0.14, 0.2, 0.04), Color(0.9, 0.75, 0.1) if k % 2 == 0 else Color(0.06, 0.06, 0.06), Basis(Vector3.BACK, 0.6))
	for k in 9:                                    # au-dessus de la porte
		deco.ajouter(Vector3(porte_x - 1.0 + k * 0.25, PORTE_HAUT + 0.2, p + 0.14), Vector3(0.14, 0.26, 0.04), Color(0.9, 0.75, 0.1) if k % 2 == 0 else Color(0.06, 0.06, 0.06), Basis(Vector3.BACK, 0.6))
	# des panneaux : le trèfle, en jaune
	for px: float in [porte_x - 4.0, porte_x + 4.0]:
		if px > 1.5 and px < l - 1.5:
			deco.ajouter(Vector3(px, 1.7, p + 0.14), Vector3(0.7, 0.7, 0.04), Color(0.9, 0.78, 0.1))
			deco.ajouter(Vector3(px, 1.7, p + 0.17), Vector3(0.16, 0.16, 0.04), Color(0.05, 0.05, 0.05))
			for a in 3:
				deco.ajouter(Vector3(px, 1.7, p + 0.17) + Vector3(cos(a * TAU / 3.0 + PI * 0.5), sin(a * TAU / 3.0 + PI * 0.5), 0) * 0.2, Vector3(0.2, 0.16, 0.04), Color(0.05, 0.05, 0.05), Basis(Vector3.BACK, a * TAU / 3.0))
	# l'antenne, sur le toit, et son feu rouge
	var ax := l * 0.75
	for k in 6:
		deco.ajouter(Vector3(ax, haut + 0.6 + k * 1.2, p - 3.0), Vector3(0.1, 1.2, 0.1), Color(0.2, 0.2, 0.22))
		deco.ajouter(Vector3(ax, haut + 1.2 + k * 1.2, p - 3.0), Vector3(0.9 - k * 0.12, 0.05, 0.05), Color(0.2, 0.2, 0.22))
	_boite(self, Vector3(ax, haut + 7.9, p - 3.0), Vector3(0.2, 0.2, 0.2), mat(Color(1.0, 0.1, 0.05), 3.0), false)
	# les barbelés : des poteaux penchés, trois fils
	var fer := Color(0.12, 0.12, 0.13)
	var fond := p + float(COUR) - 0.75
	var bx := 1.0
	while bx < l - 0.9:
		deco.ajouter(Vector3(bx, 1.4, fond), Vector3(0.1, 2.8, 0.1), fer)
		deco.ajouter(Vector3(bx, 2.9, fond - 0.2), Vector3(0.08, 0.6, 0.08), fer, Basis(Vector3.RIGHT, -0.7))
		bx += 2.5
	for k in 3:
		deco.ajouter(Vector3(l * 0.5, 1.0 + k * 0.8, fond), Vector3(l - 2.0, 0.03, 0.03), fer)
	# des fûts abandonnés, des blocs de béton
	var h := RandomNumberGenerator.new()
	h.seed = largeur * 77 + profondeur
	for k in 7:
		var fx := h.randf_range(1.6, 4.8) if k % 2 == 0 else h.randf_range(l - 4.8, l - 1.6)
		if absf(fx - porte_x) < 4.4:
			continue
		var fz := p + 2.0 + h.randf_range(0.0, 9.0)
		if k < 4:
			deco.ajouter(Vector3(fx, 0.45, fz), Vector3(0.6, 0.9, 0.6), Color(0.45, 0.4, 0.12), Basis(Vector3.UP, h.randf() * TAU))
			deco.ajouter(Vector3(fx, 0.6, fz), Vector3(0.63, 0.08, 0.63), Color(0.1, 0.1, 0.1), Basis(Vector3.UP, h.randf() * TAU))
		else:
			beton.ajouter(Vector3(fx, 0.4, fz), Vector3(1.4, 0.8, 0.6), gris.darkened(0.2), Basis(Vector3.UP, h.randf_range(-0.5, 0.5)))
	add_child(beton.noeud("beton"))
	add_child(deco.noeud("grain"))


# le musée, vu de la cour : une façade de pierre claire, un portique de colonnes et son fronton, de grandes fenêtres, deux bannières,
# deux lanternes ; une grille de fer autour de la place. Rien de tout cela n'arrête personne : c'est pour l'œil.
func _dehors_musee() -> void:
	var l := float(largeur)
	var p := float(profondeur)
	var haut: float = y_de(niveaux.max()) + R.HAUTEUR + 0.3
	var pierre := Boites.new()
	var deco := Boites.new()
	var clair := Color(0.82, 0.78, 0.7)
	var p0 := porte_x - 1.0
	var p1 := porte_x + 1.0
	pierre.ajouter(Vector3(p0 * 0.5, haut * 0.5, p + 0.05), Vector3(p0, haut, 0.1), clair)
	pierre.ajouter(Vector3((p1 + l) * 0.5, haut * 0.5, p + 0.05), Vector3(l - p1, haut, 0.1), clair)
	pierre.ajouter(Vector3(porte_x, (PORTE_HAUT + haut) * 0.5, p + 0.05), Vector3(2.0, haut - PORTE_HAUT, 0.1), clair)
	pierre.ajouter(Vector3(l * 0.5, 0.2, p + 0.15), Vector3(l, 0.4, 0.2), clair.darkened(0.2))                 # le soubassement
	pierre.ajouter(Vector3(l * 0.5, haut + 0.2, p + 0.1), Vector3(l + 0.4, 0.4, 0.5), clair.lightened(0.08))   # la corniche
	pierre.ajouter(Vector3(l * 0.5, y_de(1) - 0.1, p + 0.12), Vector3(l, 0.2, 0.16), clair.darkened(0.08))      # le bandeau entre les étages
	# les fenêtres, hautes, à petits bois ; quelques-unes laissent voir les veilleuses
	var h := RandomNumberGenerator.new()
	h.seed = largeur * 97 + profondeur * 3
	var lueurs := Node3D.new()
	add_child(lueurs)
	for n in [0, 1]:
		var x := 2.0
		while x < l - 2.0:
			if absf(x - porte_x) > 6.2:
				var y := y_de(n) + 1.5
				pierre.ajouter(Vector3(x, y, p + 0.11), Vector3(1.4, 2.1, 0.06), clair.darkened(0.15))
				_boite(lueurs, Vector3(x, y, p + 0.15), Vector3(1.1, 1.8, 0.04), mat(Color(0.75, 0.82, 1.0), 0.5) if h.randf() < 0.3 else mat(Color(0.05, 0.06, 0.09)), false)
				deco.ajouter(Vector3(x, y, p + 0.18), Vector3(0.06, 1.8, 0.04), clair.darkened(0.3))
				deco.ajouter(Vector3(x, y + 0.3, p + 0.18), Vector3(1.1, 0.06, 0.04), clair.darkened(0.3))
			x += 3.0
	# le portique : six colonnes devant l'entrée, l'entablement, le fronton en escalier
	var hc := minf(haut - 0.9, 5.4)
	for dx: float in [-5.2, -3.4, -1.8, 1.8, 3.4, 5.2]:
		var cx := porte_x + dx
		if cx < 1.0 or cx > l - 1.0:
			continue
		pierre.ajouter(Vector3(cx, 0.15, p + 1.9), Vector3(0.75, 0.3, 0.75), clair.darkened(0.1))
		pierre.ajouter(Vector3(cx, hc * 0.5, p + 1.9), Vector3(0.48, hc, 0.48), clair)
		for k in 4:                                 # ses cannelures
			deco.ajouter(Vector3(cx + (k - 1.5) * 0.11, hc * 0.5, p + 1.65), Vector3(0.03, hc - 0.4, 0.02), clair.darkened(0.25))
		pierre.ajouter(Vector3(cx, hc + 0.12, p + 1.9), Vector3(0.72, 0.24, 0.72), clair.lightened(0.05))
	pierre.ajouter(Vector3(porte_x, hc + 0.5, p + 1.2), Vector3(12.0, 0.55, 1.9), clair.lightened(0.05))
	for k in 6:                                     # le fronton : des marches de pierre qui se resserrent
		pierre.ajouter(Vector3(porte_x, hc + 0.9 + k * 0.28, p + 1.25), Vector3(12.0 - k * 2.0, 0.28, 1.6), clair.darkened(0.03 * k))
	deco.ajouter(Vector3(porte_x, hc + 1.2, p + 2.06), Vector3(3.2, 0.32, 0.03), Color(0.75, 0.6, 0.25))      # une plaque dorée
	# deux bannières, rouges, entre les colonnes
	for dx: float in [-2.6, 2.6]:
		deco.ajouter(Vector3(porte_x + dx, hc - 1.4, p + 1.7), Vector3(0.9, 2.4, 0.04), Color(0.55, 0.08, 0.1))
		deco.ajouter(Vector3(porte_x + dx, hc - 0.3, p + 1.68), Vector3(0.9, 0.14, 0.04), Color(0.85, 0.68, 0.25))
	# la grille de la place : des barreaux de fer à pointes, des piliers de pierre
	var fer := Color(0.06, 0.06, 0.07)
	var fond := p + float(COUR) - 0.75
	var bx := 1.0
	while bx < l - 0.9:
		deco.ajouter(Vector3(bx, 1.1, fond), Vector3(0.06, 2.2, 0.06), fer)
		deco.ajouter(Vector3(bx, 2.25, fond), Vector3(0.12, 0.14, 0.12), Color(0.7, 0.55, 0.2), Basis(Vector3.UP, PI * 0.25))
		bx += 0.4
	deco.ajouter(Vector3(l * 0.5, 1.9, fond), Vector3(l - 2.0, 0.06, 0.05), fer)
	deco.ajouter(Vector3(l * 0.5, 0.4, fond), Vector3(l - 2.0, 0.06, 0.05), fer)
	add_child(pierre.noeud("pierre"))
	add_child(deco.noeud("grain"))
	for dx: float in [-1.5, 1.5]:                 # deux lanternes, de part et d'autre de la porte
		_boite(self, Vector3(porte_x + dx, 2.3, p + 0.3), Vector3(0.24, 0.36, 0.24), mat(Color(1.0, 0.85, 0.55), 2.0), false)
	var lanterne := OmniLight3D.new()
	lanterne.position = Vector3(porte_x, 2.6, p + 1.0)
	lanterne.light_color = Color(1.0, 0.85, 0.6)
	lanterne.light_energy = 0.9
	lanterne.omni_range = 7.0
	add_child(lanterne)


# les escaliers : une pente solide (un meuble s'y traîne, et y glisse), et des marches par-dessus pour l'œil
func _marches() -> void:
	for e in escaliers:
		var yb := y_de(e.de)
		var z: float = e.rect.position.y + 1.0
		var long := Vector2(e.xh - e.xb, PAS)
		var angle := atan2(long.y, long.x)
		var normale := Vector2(-sin(angle), cos(angle))
		if normale.y < 0.0:
			normale = -normale
		var corps := StaticBody3D.new()
		corps.name = "Escalier%d" % e.de
		corps.collision_layer = 1
		corps.collision_mask = 0
		corps.position = Vector3((e.xb + e.xh) * 0.5 - normale.x * 0.15, yb + PAS * 0.5 - normale.y * 0.15, z)
		corps.rotation.z = angle
		add_child(corps)
		_boite(corps, Vector3.ZERO, Vector3(long.length(), 0.3, 2.0), mat(Color(0.2, 0.15, 0.1)))
		var bois := mat({"bunker": Color(0.32, 0.34, 0.36), "musee": Color(0.82, 0.8, 0.75)}.get(lieu, Color(0.42, 0.3, 0.19)))
		for i in 12:
			var f := (i + 0.5) / 12.0
			_boite(self, Vector3(lerpf(e.xb, e.xh, f), yb + PAS * f - 0.15, z), Vector3(0.5, 0.3, 1.96), bois, false)


func _porte(c: Vector3, t: Vector3, m: Material, n: int) -> void:
	var corps := StaticBody3D.new()
	corps.name = "Porte%d" % portes.size()
	corps.collision_layer = 1
	corps.collision_mask = 0
	add_child(corps)
	_boite(corps, c, t, m)
	var forme: CollisionShape3D = corps.get_child(1)
	forme.disabled = true
	corps.visible = false
	portes.append({"centre": c, "corps": corps, "forme": forme, "verrou": false, "niveau": n})


func _lampes() -> void:
	for piece in pieces:
		var r: Rect2i = piece.rect
		var n := maxi(1, int(ceil(maxi(r.size.x, r.size.y) / 11.0)))
		if piece.type == "passerelle":
			continue
		if (lieu == "bunker" or lieu == "musee") and piece.type == "palier":       # la cage : un néon sur le palier ouest, un feu rouge sur la coursive
			_lampe(Vector2(r.position.x + 1.0, r.position.y + 3.0), piece.niveau)
			if piece.niveau % 2 != 0:
				_lampe(Vector2(r.position.x + 5.0, r.position.y + 3.0), piece.niveau)
				if lieu == "bunker":
					lampes[lampes.size() - 1].genre = 3
				_lampe(Vector2(r.end.x - 1.0, r.position.y + 3.0), piece.niveau)
			continue
		if piece.type == "palier":             # une lampe à chaque palier
			_lampe(Vector2(r.position.x + 1.0, r.position.y + 2.0), piece.niveau)
			_lampe(Vector2(r.position.x + 5.0, r.position.y + (1.0 if piece.niveau < 0 else 3.0)), piece.niveau)      # (pas au-dessus des marches : on s'y cognerait)
			if piece.niveau != 0:
				_lampe(Vector2(r.end.x - 1.0, r.position.y + 2.0), piece.niveau)
			continue
		for i in n:
			var f := (i + 0.5) / n
			var ou := Vector2(r.position.x + r.size.x * (f if r.size.x >= r.size.y else 0.5), r.position.y + r.size.y * (0.5 if r.size.x >= r.size.y else f))
			_lampe(ou, piece.niveau)
			if LUEURS.has(piece.type):       # une pièce bonus a sa lumière à elle
				lampes[lampes.size() - 1].lumiere.light_color = LUEURS[piece.type][0]
				lampes[lampes.size() - 1].lumiere.light_energy = LUEURS[piece.type][1]
			elif lieu == "bunker":
				var lampe: Dictionary = lampes[lampes.size() - 1]
				if piece.type in ["dechets", "reacteur"]:      # ce qui brûle luit en vert
					lampe.lumiere.light_color = Color(0.45, 1.0, 0.35)
					lampe.lumiere.light_energy = 1.3
					lampe.genre = 1
				elif piece.type == "hall":       # le hall : sa lampe est tout en haut, et porte loin
					lampe.lumiere.position.y = y_de(piece.niveau + 1) + R.HAUTEUR - 0.6
					lampe.ampoule.position.y = lampe.lumiere.position.y + 0.3
					lampe.lumiere.omni_range = 12.0
					lampe.lumiere.light_energy = 2.2
			elif lieu == "musee" and piece.type == "atrium":      # le grand hall : sa lampe est tout en haut, sous la verrière
				var lampe: Dictionary = lampes[lampes.size() - 1]
				lampe.lumiere.position.y = y_de(piece.niveau + 1) + R.HAUTEUR - 0.6
				lampe.ampoule.position.y = lampe.lumiere.position.y + 0.3
				lampe.lumiere.omni_range = 13.0
				lampe.lumiere.light_energy = 1.8
				lampe.lumiere.light_color = Color(0.7, 0.8, 1.0)        # (la lune, par la verrière)
				lampe.genre = 4
			elif piece.niveau < 0:           # au sous-sol, on y voit moins
				lampes[lampes.size() - 1].lumiere.light_energy = 1.1


func _lampe(p: Vector2, n: int) -> void:
	var l := OmniLight3D.new()
	l.position = Vector3(p.x, y_de(n) + R.HAUTEUR - 0.45, p.y)
	l.light_color = Color(1.0, 0.82, 0.55)
	l.light_energy = 1.6
	l.omni_range = 7.5
	l.omni_attenuation = 1.2
	add_child(l)
	var a := MeshInstance3D.new()
	var s := SphereMesh.new()
	s.radius = 0.1
	s.height = 0.2
	a.mesh = s
	a.position = Vector3(p.x, y_de(n) + R.HAUTEUR - 0.15, p.y)
	a.material_override = mat(Color(1.0, 0.85, 0.55), 2.5)
	a.layers = couche(n)
	add_child(a)
	var genre := 0                     # 0 : une lampe qui vacille à peine ; au bunker, 1 : un néon ; 2 : un néon qui grésille ; 3 : un feu rouge qui tourne
	if lieu == "musee":                  # les veilleuses du musée : une lumière froide, qui ne bouge pas ; une sur quatre grésille
		var tire := (int(p.x * 7.0 + p.y * 13.0) + n * 5) % 8
		genre = 2 if tire < 2 else 4
		l.light_color = Color(0.85, 0.9, 1.0)
		l.light_energy = 1.4
	elif lieu == "bunker":
		var tire := (int(p.x * 7.0 + p.y * 13.0) + n * 5) % 10
		genre = 2 if tire < 3 else 1
		l.light_color = Color(0.8, 0.95, 1.0)
		var tube := BoxMesh.new()
		tube.size = Vector3(1.1, 0.07, 0.14)
		a.mesh = tube
		a.material_override = mat(Color(0.85, 0.97, 1.0), 2.5)
	lampes.append({"lumiere": l, "ampoule": a, "niveau": n, "force": 0.0, "phase": randf() * TAU, "genre": genre})


# le camion de déménagement : une grande caisse ouverte vers la porte du manoir, où l'on monte par une rampe ; on charge dedans.
# Sa cabine est au bout : c'est elle qu'on touche pour klaxonner.
func _camion() -> void:
	var k := camion
	var cx := k.position.x + k.size.x * 0.5
	var z0 := k.position.y                         # l'arrière de la caisse
	var long := zone.size.y + 0.1
	var blanc := mat(Color(0.78, 0.76, 0.7))
	var sombre := mat(Color(0.07, 0.07, 0.08))
	var jaune := mat(Color(0.95, 0.75, 0.15), 0.6)
	var caisse := StaticBody3D.new()
	caisse.name = "Camion"
	caisse.collision_layer = 1
	caisse.collision_mask = 0
	add_child(caisse)
	_boite(caisse, Vector3(cx, PLATEAU * 0.5, z0 + long * 0.5), Vector3(k.size.x, PLATEAU, long), mat(Color(0.3, 0.24, 0.18)))                  # le plancher
	for cote: float in [-1.0, 1.0]:                # les flancs
		_boite(caisse, Vector3(cx + cote * (k.size.x * 0.5 - 0.06), PLATEAU + 1.4, z0 + long * 0.5), Vector3(0.12, 2.8, long), blanc)
	_boite(caisse, Vector3(cx, PLATEAU + 1.4, z0 + long - 0.06), Vector3(k.size.x, 2.8, 0.12), blanc)                                           # le fond
	_boite(caisse, Vector3(cx, PLATEAU + 2.86, z0 + long * 0.5), Vector3(k.size.x, 0.12, long), blanc)                                          # le toit
	# la rampe : une pente douce, large, de la cour au plancher
	var pente := Vector2(1.6, PLATEAU)
	var angle := atan2(pente.y, pente.x)
	var rampe := StaticBody3D.new()
	rampe.name = "Rampe"
	rampe.collision_layer = 1
	rampe.collision_mask = 0
	rampe.position = Vector3(cx, PLATEAU * 0.5 - cos(angle) * 0.04, z0 - pente.x * 0.5 + sin(angle) * 0.04)
	rampe.rotation.x = -angle
	add_child(rampe)
	_boite(rampe, Vector3.ZERO, Vector3(3.5, 0.08, pente.length() + 0.05), mat(Color(0.34, 0.35, 0.37)))
	for i in 3:                                    # ses bandes jaunes
		_boite(rampe, Vector3(0, 0.045, -0.5 + i * 0.5), Vector3(3.5, 0.01, 0.1), jaune, false)
	# la zone : un liseré jaune tout autour du plancher
	var y := PLATEAU + 0.012
	_boite(self, Vector3(cx, y, z0 + 0.08), Vector3(zone.size.x, 0.02, 0.14), jaune, false)
	_boite(self, Vector3(cx, y, zone.end.y - 0.08), Vector3(zone.size.x, 0.02, 0.1), jaune, false)
	for cote: float in [-1.0, 1.0]:
		_boite(self, Vector3(cx + cote * (zone.size.x * 0.5 - 0.05), y, z0 + zone.size.y * 0.5), Vector3(0.1, 0.02, zone.size.y), jaune, false)
	# la cabine, au bout : on klaxonne en la touchant
	var cabine := StaticBody3D.new()
	cabine.name = "Cabine"
	cabine.collision_layer = 1
	cabine.collision_mask = 0
	cabine.set_meta("klaxon", true)
	add_child(cabine)
	var zc := z0 + long + 0.8
	_boite(cabine, Vector3(cx, 1.35, zc), Vector3(k.size.x - 0.3, 2.3, 1.6), mat(Color(0.62, 0.16, 0.1)))
	_boite(self, Vector3(cx, 1.9, zc + 0.81), Vector3(k.size.x - 0.9, 0.8, 0.03), mat(Color(0.1, 0.14, 0.2)), false)                           # le pare-brise
	for cote: float in [-1.0, 1.0]:                # les vitres, les roues, les phares
		_boite(self, Vector3(cx + cote * (k.size.x * 0.5 - 0.14), 1.9, zc), Vector3(0.03, 0.7, 0.9), mat(Color(0.1, 0.14, 0.2)), false)
		_boite(self, Vector3(cx + cote * (k.size.x * 0.5 - 0.25), 0.3, zc), Vector3(0.36, 0.7, 0.9), sombre, false)
		_boite(self, Vector3(cx + cote * (k.size.x * 0.5 + 0.02), 0.2, z0 + long - 1.3), Vector3(0.1, 0.5, 0.9), sombre, false)
		_boite(self, Vector3(cx + cote * (k.size.x * 0.5 + 0.02), 0.2, z0 + 1.3), Vector3(0.1, 0.5, 0.9), sombre, false)
		_boite(self, Vector3(cx + cote * 1.4, 0.75, zc + 0.82), Vector3(0.4, 0.22, 0.04), mat(Color(1.0, 0.95, 0.75), 1.5), false)
		_boite(self, Vector3(cx + cote * (k.size.x * 0.5 - 0.06), PLATEAU + 2.3, z0 - 0.02), Vector3(0.12, 0.3, 0.04), mat(Color(1.0, 0.15, 0.1), 2.0), false)      # les feux arrière
	# de la lumière : dans la caisse, et derrière, sur la rampe
	var plafonnier := OmniLight3D.new()
	plafonnier.position = Vector3(cx, PLATEAU + 2.4, z0 + long * 0.5)
	plafonnier.light_color = Color(0.9, 0.92, 1.0)
	plafonnier.light_energy = 1.3
	plafonnier.omni_range = 6.5
	add_child(plafonnier)
	_boite(self, Vector3(cx, PLATEAU + 2.78, z0 + long * 0.5), Vector3(0.5, 0.05, 0.16), mat(Color(0.9, 0.95, 1.0), 2.5), false)
	var phare := OmniLight3D.new()
	phare.position = Vector3(cx, 3.4, z0 - 1.0)
	phare.light_color = Color(0.8, 0.88, 1.0)
	phare.light_energy = 1.1
	phare.omni_range = 9.0
	add_child(phare)
	var porche := OmniLight3D.new()
	porche.position = Vector3(porte_x, 2.5, profondeur + 0.6)
	porche.light_color = Color(1.0, 0.8, 0.5)
	porche.light_energy = 0.6
	porche.omni_range = 5.0
	add_child(porche)


func _grille(n: int) -> void:
	var g := AStarGrid2D.new()
	var lignes := profondeur + (COUR if n == 0 else 0)
	g.region = Rect2i(0, 0, largeur, lignes)
	g.cell_size = Vector2.ONE
	g.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	g.update()
	for ligne in lignes:
		for c in largeur:
			var mur := false
			if ligne < profondeur:
				mur = not plans[n][ligne][c] in [".", "D", "P", "g"]
			else:
				mur = c == 0 or c == largeur - 1 or ligne == profondeur + COUR - 1 \
					or camion.grow(0.3).intersects(Rect2(c, ligne, 1.0, 1.0))
			if mur:
				g.set_point_solid(Vector2i(c, ligne), true)
	grilles[n] = g


# la tanière : le milieu de la pièce la plus loin de l'entrée, par le chemin
func _tanier() -> void:
	tanieres = []
	socles = []
	_lits = []
	_antres = []
	var fantomes: Array = [99]             # au manoir : une seule, n'importe où
	var statues: Array = []
	if lieu == "bunker":                   # au bunker : une par niveau enterré
		fantomes = [-1, -2, -3]
	elif lieu == "musee":                  # au musée : le fantôme aux réserves ; une Sentinelle à chaque niveau
		fantomes = [-1]
		statues = [1, 0, -1]
	nb_fantomes = fantomes.size()
	var prises := {}
	for etage in fantomes + statues:       # chacune dans la pièce la plus loin de l'entrée, et pas deux dans la même
		var loin := -1
		var ou := Vector3.ZERO
		var antre := [Rect2i(), 0]
		for piece in pieces:
			if piece.type in ["couloir", "entree", "palier", "passerelle"] or (etage != 99 and piece.niveau != etage):
				continue
			if prises.has("%s/%d" % [piece.rect, piece.niveau]):
				continue
			var r: Rect2i = piece.rect
			var milieu := Vector3(r.position.x + r.size.x * 0.5, y_de(piece.niveau), r.position.y + r.size.y * 0.5)
			var n := chemin(seuil, milieu).size()
			if n > loin:
				loin = n
				antre = [r, piece.niveau]
				ou = centre(case_de(milieu), piece.niveau)
		if loin >= 0:
			_lits.append(ou)
			_antres.append(antre)
			prises["%s/%d" % [antre[0], antre[1]]] = true
	_ranger()
	_antre = _antres[0][0]
	_antre_n = _antres[0][1]


# les lits : d'abord les tanières des fantômes, puis les socles des statues
func _ranger() -> void:
	tanieres = _lits.slice(0, nb_fantomes)
	socles = _lits.slice(nb_fantomes)
	taniere = tanieres[0]


# la maison meublée : là où pèsent des meubles, le fantôme passe mal. Ses chemins préfèrent les cases dégagées (il butera quand même
# sur ce qu'on aura déplacé), et sa tanière est une case libre de sa pièce : il ne se réveille pas coincé dans une table.
func encombrer(lourds: Array, tiennent: Array = [], lourds_n: Array = [], tiennent_n: Array = []) -> void:
	fixes = tiennent
	fixes_n = tiennent_n
	while fixes_n.size() < fixes.size():
		fixes_n.append(0)
	var prises := {}
	for i in lourds.size():
		var n: int = lourds_n[i] if i < lourds_n.size() else 0
		var g: AStarGrid2D = grilles[n]
		var large: Rect2 = lourds[i].grow(0.3)
		for z in range(int(floor(large.position.y)), int(floor(large.end.y)) + 1):
			for x in range(int(floor(large.position.x)), int(floor(large.end.x)) + 1):
				var c := Vector2i(x, z)
				if g.is_in_boundsv(c) and not g.is_point_solid(c) and large.has_point(Vector2(x + 0.5, z + 0.5)):
					prises[Vector3i(c.x, c.y, n)] = true
					g.set_point_weight_scale(c, 8.0)
	for k in _antres.size():               # chaque tanière : une case libre de sa pièce
		var antre: Rect2i = _antres[k][0]
		var niv: int = _antres[k][1]
		var milieu := Vector2(antre.position.x + antre.size.x * 0.5, antre.position.y + antre.size.y * 0.5)
		var mieux := 1e9
		for z in range(antre.position.y, antre.end.y):
			for x in range(antre.position.x, antre.end.x):
				var d := milieu.distance_to(Vector2(x + 0.5, z + 0.5))
				if not prises.has(Vector3i(x, z, niv)) and d < mieux:
					mieux = d
					_lits[k] = Vector3(x + 0.5, y_de(niv), z + 0.5)
	_ranger()
