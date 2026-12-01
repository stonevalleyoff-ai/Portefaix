extends AnimatableBody3D
# Portefaix — la Sentinelle (scripts/sentinelle.gd)
# Au musée, des statues de pierre montent la garde, une par niveau. Elles ne bougent que lorsque personne ne les regarde : qu'un seul
# porteur en ait une sous les yeux, dans la lumière (une veilleuse allumée, sa torche braquée sur elle, ou de tout près), et elle se fige.
# Qu'il se détourne, qu'une veilleuse grésille, que le chat coupe le courant, et elle avance, plus vite qu'on ne marche.
# Elle n'entend rien et ne crie pas : on ne l'entend que racler. Chaque fois qu'on la revoit, elle a changé de pose.
# Si elle touche un porteur : la peur bleue (ou la mort, s'il l'avait déjà) ; puis elle reste figée un moment.
# Elle ne poursuit qu'un porteur de son niveau, assez près, et ne sort pas du musée.
# L'hôte seul la fait avancer ; les autres la voient où l'hôte dit qu'elle est.

const R = preload("res://scripts/regles.gd")
const Boites = preload("res://scripts/boites.gd")

const PIERRE := Color(0.58, 0.58, 0.55)
const FENTE := Color(0.24, 0.24, 0.23)
const MOUSSE := Color(0.28, 0.36, 0.2)
const CREUX := Color(0.03, 0.03, 0.03)

var principal
var maison
var eveillee := false
var figee := true                 # personne ne la regarde, mais elle ne bouge pas (rien à poursuivre, ou elle se repose)
var vue := false                  # quelqu'un la regarde
var pose := 0
var proie := -1
var cible_pos := Vector3.ZERO     # chez les invités
var cible_yaw := 0.0
var _route := PackedVector3Array()
var _i := 0
var _t_route := 0.0
var _repos := 0.0
var _poses: Array = []            # un maillage par pose ; on n'en montre qu'un
var _t_son := 0.0
var _entendue := Vector3.ZERO     # là où elle était au dernier raclement


func preparer(p, ou: Vector3, k: int) -> void:
	principal = p
	maison = p.maison
	name = "Sentinelle%d" % k
	sync_to_physics = false                   # (elle se déplace d'un bond, là où on la pose : la physique ne doit pas la ramener)
	position = ou
	cible_pos = ou
	_entendue = ou
	pose = k % 4
	rotation.y = k * 1.7
	cible_yaw = rotation.y
	collision_layer = R.COUCHE_DECOR          # (de la pierre : on ne passe pas au travers, et elle cache ce qui est derrière)
	collision_mask = 0
	var forme := CollisionShape3D.new()
	var c := CapsuleShape3D.new()
	c.radius = 0.32
	c.height = 1.8
	forme.shape = c
	forme.position.y = 0.95
	add_child(forme)
	for n in 4:
		var m := _sculpter(n).noeud("grain")
		m.visible = n == pose
		add_child(m)
		_poses.append(m)


# --- le corps : une silhouette voilée, en robe, aux orbites vides ; quatre poses ---

func _sculpter(n: int) -> Boites:
	var b := Boites.new()
	b.ajouter(Vector3(0, 0.07, 0), Vector3(0.72, 0.14, 0.6), PIERRE.darkened(0.08))          # l'ourlet
	b.ajouter(Vector3(0, 0.6, 0), Vector3(0.62, 1.0, 0.5), PIERRE)                            # la robe
	b.ajouter(Vector3(0, 0.6, -0.26), Vector3(0.12, 0.95, 0.04), PIERRE.darkened(0.12))        # un pli
	b.ajouter(Vector3(0, 1.3, 0), Vector3(0.52, 0.42, 0.34), PIERRE)                          # le buste
	b.ajouter(Vector3(0, 1.48, 0), Vector3(0.66, 0.12, 0.36), PIERRE.lightened(0.05))         # les épaules
	b.ajouter(Vector3(0, 1.58, 0), Vector3(0.14, 0.1, 0.14), PIERRE)                          # le cou
	b.ajouter(Vector3(0.12, 0.8, -0.252), Vector3(0.02, 0.5, 0.01), FENTE)                     # des fissures
	b.ajouter(Vector3(-0.18, 1.25, -0.172), Vector3(0.02, 0.25, 0.01), FENTE)
	b.ajouter(Vector3(0.2, 1.55, -0.1), Vector3(0.2, 0.04, 0.16), MOUSSE)                     # de la mousse
	b.ajouter(Vector3(-0.25, 0.15, -0.26), Vector3(0.25, 0.05, 0.1), MOUSSE)
	# la tête : penchée, droite, levée ; la bouche ouverte, dans la dernière pose
	var penche: float = [-0.35, 0.0, 0.15, 0.3][n]
	var hb := Basis(Vector3.RIGHT, penche)
	var cou := Vector3(0, 1.6, 0)
	var tete := func(local: Vector3, t: Vector3, c: Color):
		b.ajouter(cou + hb * local, t, c, hb)
	tete.call(Vector3(0, 0.17, 0), Vector3(0.27, 0.32, 0.29), PIERRE)
	tete.call(Vector3(0, 0.2, 0.04), Vector3(0.33, 0.36, 0.3), PIERRE.darkened(0.06))     # le voile
	tete.call(Vector3(0, -0.1, 0.16), Vector3(0.36, 0.4, 0.06), PIERRE.darkened(0.06))
	tete.call(Vector3(-0.065, 0.2, -0.146), Vector3(0.07, 0.05, 0.02), CREUX)            # les orbites
	tete.call(Vector3(0.065, 0.2, -0.146), Vector3(0.07, 0.05, 0.02), CREUX)
	tete.call(Vector3(0, 0.245, -0.146), Vector3(0.2, 0.025, 0.015), FENTE)
	tete.call(Vector3(0, 0.15, -0.155), Vector3(0.04, 0.07, 0.03), PIERRE)
	tete.call(Vector3(0, 0.07, -0.146), Vector3(0.1, 0.1 if n == 3 else 0.03, 0.02), CREUX)
	# les bras : pendants ; l'un tendu ; les deux tendus ; levés, les griffes en l'air
	for s: float in [-1.0, 1.0]:
		var ab := Basis()
		match n:
			1:
				if s > 0.0:
					ab = Basis(Vector3.RIGHT, PI * 0.5)
			2:
				ab = Basis(Vector3.RIGHT, PI * 0.5 + 0.25)
			3:
				ab = Basis(Vector3.BACK, s * 2.8)
		var epaule := Vector3(s * 0.36, 1.45, 0)
		b.ajouter(epaule + ab * Vector3(0, -0.19, 0), Vector3(0.12, 0.38, 0.12), PIERRE, ab)
		b.ajouter(epaule + ab * Vector3(0, -0.55, 0), Vector3(0.1, 0.36, 0.1), PIERRE.darkened(0.04), ab)
		b.ajouter(epaule + ab * Vector3(0, -0.78, 0), Vector3(0.12, 0.13, 0.08), PIERRE, ab)
		for f in 3:                                 # les doigts, longs
			b.ajouter(epaule + ab * Vector3((f - 1) * 0.04, -0.9, 0), Vector3(0.025, 0.13, 0.025), PIERRE.darkened(0.1), ab)
	return b


func _changer_pose(n: int) -> void:
	if n == pose:
		return
	pose = n
	for k in _poses.size():
		_poses[k].visible = k == pose


# --- chez l'hôte ---

# quelqu'un la regarde-t-il ? Dans son champ de vision, sans rien entre eux, et dans la lumière
func _regardee() -> bool:
	for j in principal.joueurs.values():
		if not j.vivant:
			continue
		var oeil: Vector3 = j.tete.global_position
		var loin: float = oeil.distance_to(global_position + Vector3(0, 1.3, 0))
		if loin > R.SENTINELLE_VUE:
			continue
		var vise: Vector3 = j.vise()
		var vu := false
		for hauteur: float in [1.3, 1.85, 0.6]:    # (le buste, la tête, la robe : qu'on en voie un bout suffit)
			var cible: Vector3 = global_position + Vector3(0, hauteur, 0)
			var d: Vector3 = cible - oeil
			if d.length() > 1.0 and vise.dot(d.normalized()) < R.SENTINELLE_CHAMP:
				continue
			var q := PhysicsRayQueryParameters3D.create(oeil, cible, R.COUCHE_DECOR | R.COUCHE_OBJETS)
			q.exclude = [get_rid()]
			if get_world_3d().direct_space_state.intersect_ray(q).is_empty():
				vu = true
				break
		if not vu:
			continue
		var torche: bool = j.torche_voulue and j.torche_ok and loin < 17.0 and vise.dot((global_position + Vector3(0, 1.3, 0) - oeil).normalized()) > 0.9
		if loin < R.SENTINELLE_PRES or torche or maison.eclaire(global_position):
			return true
	return false


# le porteur qu'elle poursuit : le plus proche des vivants de son niveau, dans le musée, assez près
func _choisir() -> Object:
	var mieux = null
	var pres: float = R.SENTINELLE_PORTEE
	var n: int = maison.niveau_de(global_position.y)
	for j in principal.joueurs.values():
		if not j.vivant or not maison.dedans(j.global_position) or maison.niveau_de(j.global_position.y) != n:
			continue
		var d: float = global_position.distance_to(j.global_position)
		if d < pres:
			pres = d
			mieux = j
	return mieux


func avancer(dt: float) -> void:
	_repos = maxf(_repos - dt, 0.0)
	if not eveillee:
		return
	vue = _regardee()
	if vue:
		figee = true
		return
	var j = _choisir()
	if j == null or _repos > 0.0:
		proie = -1
		figee = true
		return
	proie = j.id
	if figee:                              # elle repart : quand on la reverra, ce ne sera plus la même pose
		figee = false
		_changer_pose((pose + 1 + randi() % 3) % 4)
	_t_route -= dt
	if _t_route <= 0.0 or _i >= _route.size():
		_t_route = 0.4
		_route = maison.chemin(global_position, j.global_position)
		_i = 1 if _route.size() > 1 else 0
	var vers: Vector3 = j.global_position
	var p := global_position
	var pas: float = R.SENTINELLE_VITESSE * dt
	while pas > 0.0 and _i < _route.size():
		var d := Vector3(_route[_i].x - p.x, 0.0, _route[_i].z - p.z)
		if d.length() <= pas:
			p = Vector3(_route[_i].x, p.y, _route[_i].z)
			pas -= d.length()
			_i += 1
		else:
			p += d.normalized() * pas
			pas = 0.0
	if pas > 0.0:                          # au bout du chemin : droit sur lui
		var d := Vector3(vers.x - p.x, 0.0, vers.z - p.z)
		var reste: float = d.length() - R.SENTINELLE_ALLONGE * 0.8
		if reste > 0.0:
			p += d.normalized() * minf(pas, reste)
	p.y = maison.sol(p)
	var face := Vector3(vers.x - p.x, 0.0, vers.z - p.z)
	if face.length() > 0.05:
		rotation.y = atan2(-face.x, -face.z)
	global_position = p
	if Vector2(vers.x - p.x, vers.z - p.z).length() < R.SENTINELLE_ALLONGE and absf(vers.y - p.y) < 1.5:
		principal.frapper(j.id)
		_repos = R.SENTINELLE_REPOS
		figee = true


# ce que l'hôte en dit aux autres : où elle est, vers où elle regarde, sa pose
func etat() -> Array:
	return [global_position, rotation.y, pose]


func recevoir(ou: Vector3, yaw: float, p: int) -> void:
	cible_pos = ou
	cible_yaw = yaw
	_changer_pose(clampi(p, 0, 3))


# --- chez tout le monde : la voir, l'entendre ---

func _process(dt: float) -> void:
	if not principal.serveur:
		global_position = global_position.lerp(cible_pos, minf(1.0, dt * 20.0))
		rotation.y = lerp_angle(rotation.y, cible_yaw, minf(1.0, dt * 20.0))
	# elle racle : de près, on l'entend bouger (même dans son dos)
	_t_son = maxf(_t_son - dt, 0.0)
	var moi = principal.moi
	if global_position.distance_to(_entendue) > 0.7:
		if _t_son <= 0.0 and moi != null and moi.global_position.distance_to(global_position) < 14.0:
			principal.sons.jouer_a("pierre", global_position + Vector3(0, 0.5, 0), -2.0)
			_t_son = 0.45
		_entendue = global_position
