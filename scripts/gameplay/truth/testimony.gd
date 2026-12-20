extends RefCounted

const Accuser := preload("res://scripts/gameplay/confrontation/accuser.gd")
const Duet := preload("res://scripts/gameplay/confrontation/duet.gd")
const Witnesses := preload("res://scripts/gameplay/courtroom/witnesses.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Dialogue := preload("res://scripts/gameplay/truth/dialogue.gd")
const STAND := Witnesses.STAND
const HALL := Vector3(3.1, 0, 17.05)
const STOP := Vector3(-0.25, 0, 1.35)

# Line + fractional progress, torso pitch, head pitch and gaze in degrees.
# The hand stays at the rail through the weight shifts unless deliberately lifted.
const POSES := [
	[-1.0, 4, 2, -22], [0.6, 2, 1, -13], [1.44, 6, 1, -40],
	[2.13, 8, 4, -40], [2.7, 12, 13, -16], [3.76, 14, 16, -8],
	[4.51, 4, -9, 14], [5.53, 0, -11, 22], [6.2, 3, -4, 19],
	[6.85, 8, 7, 3], [7.91, 13, 13, -17], [8.7, 9, 8, -28],
	[9.56, -4, -19, 6], [10.77, 10, 12, 0], [11.81, 14, 3, -18],
	[12.25, 18, -8, -41], [12.97, 9, -1, -26], [13.7, 6, -10, 8],
	[14.59, -6, -20, 14], [15.12, 14, -14, -15], [15.73, 2, -18, -6],
	[16.32, 11, 14, -19], [16.88, 7, 15, -27], [17.41, 2, 1, -52],
	[18.6, 1, 0, -26], [19.29, 5, 0, -42], [19.95, 7, 3, -9],
	[20.12, -3, -7, -12], [20.79, 3, -5, -23], [21.2, 7, -5, -41],
	[21.96, 6, -3, -39], [22.47, 2, -3, -5], [23.09, 12, -12, -4],
	[23.84, -4, -10, -7], [24.16, 4, 1, -6], [25.63, 12, 5, 8],
	[26.41, 5, -6, -47], [27.28, 11, -9, -29], [27.93, 4, -11, 3],
	[28.68, 10, -4, -31], [29.28, 4, 2, -4], [30.53, 3, 4, -27],
	[31.45, 8, -4, -42], [31.92, -2, -9, -26], [32.62, 13, 11, -9],
	[33.25, 8, -4, -6], [34.57, 12, -3, -6], [35.23, 6, -4, -42],
	[35.87, 3, -7, -13], [36.4, 6, 0, -18], [37.38, 0, -2, -43],
	[38.21, -4, -12, -8], [39.18, 5, -6, -37], [39.64, 4, -6, -8],
	[40.0, 1, -10, -6],
]

var actor: Accuser
var _smile: Node3D


func build(man: Accuser) -> void:
	actor = man
	actor.hide()
	# The Trial silhouettes this same rig with a single charcoal override.
	for part: MeshInstance3D in actor.find_children("*", "MeshInstance3D", true, false):
		part.material_override = null
	actor._eyes.position.z = 0.201
	var lip := Kit.new()
	for side: int in [-1, 1]:
		lip.box(Vector3(side * 0.052, 0, 0), Vector3(0.038, 0.009, 0.007),
			Color("#471e22"), Kit.PLAIN, Vector3(0, side * 0.09, side * 0.3))
	_smile = lip.build(actor.head, actor._mouth.position + Vector3.BACK * 0.003)


func play(c: Dictionary) -> void:
	var q: float = c.line + c.phase
	actor.visible = c.act != "pre" or c.line > 0
	if not actor.visible:
		return
	_smile.hide()
	match c.act:
		"pre": _entry(c, q)
		"song": _sing(c, q)
		"out": _leave(c, q)


static func aisle_mark(seconds: float) -> Vector3:
	var walk := clampf(inverse_lerp(Dialogue.WALK_START, Dialogue.WALK_END, seconds), 0, 1)
	var turn := smoothstep(Dialogue.WALK_START, Dialogue.WALK_START + 1.64, seconds)
	return Vector3(lerpf(HALL.x, STOP.x, turn), 0, lerpf(HALL.z, STOP.z, pow(walk, 1.30)))


func _entry(c: Dictionary, q: float) -> void:
	var walk := clampf(q - 1, 0, 1)
	var enter := clampf(q - 10, 0, 1)
	var look_back := smoothstep(3.66, 4.31, q) - smoothstep(4.54, 5, q)
	var recall := smoothstep(6.78, 7.52, q) - smoothstep(7.76, 8.14, q)
	var mark := aisle_mark(c.time)
	mark = mark.lerp(Witnesses.ENTRY, clampf(enter / 0.29, 0, 1))
	mark = mark.lerp(STAND, clampf((enter - 0.29) / 0.66, 0, 1))
	mark.y = STAND.y * smoothstep(1.04, 1.96, mark.x)
	var yaw := 179.0 - 105 * look_back + 98 * recall
	yaw += 64 * (1 - smoothstep(Dialogue.WALK_START + 0.46, Dialogue.WALK_START + 1.63, c.time))
	yaw -= 89 * smoothstep(0.16, 0.36, enter) + 99 * smoothstep(0.74, 0.96, enter)
	var turn := -56 * look_back + 48 * recall - 26 * smoothstep(0.75, 1, enter)
	var jaw: float = c.voice if c.role == "Accuser" else 0.0
	var stride := actor.walk(walk, Dialogue.WALK_END - Dialogue.WALK_START) + actor.walk(enter, 4.0)
	var nod := 8 - 17 * smoothstep(1.68, 2.11, q) + 12 * recall + 14 * sin(PI * enter)
	nod += 7 * sin(PI * smoothstep(5, 5.65, q)) + 10 * smoothstep(11.7, 12.8, q)
	actor.pose(mark, yaw, 0, 7 - 3 * enter, turn, nod, Vector3.ZERO, 0, stride, c.time)
	actor.express(0.13 + 0.31 * recall, 0.64, jaw, turn / 50)
	var grasp := smoothstep(10.82, 11, q)
	_rail(0, grasp, 0.57)
	_rail(1, grasp, 0.47)
	_oath(smoothstep(12, 12.59, q))


func _sing(c: Dictionary, q: float) -> void:
	var key := 1
	while key < POSES.size() - 1 and q > POSES[key][0]:
		key += 1
	var a: Array = POSES[key - 1]
	var b: Array = POSES[key]
	var t := smoothstep(a[0], b[0], q)
	var lean := lerpf(a[1], b[1], t)
	var nod := lerpf(a[2], b[2], t)
	var gaze := lerpf(a[3], b[3], t)
	var fond := smoothstep(4, 4.52, q) - smoothstep(6.25, 6.87, q)
	var grief := 0.75 - 0.63 * fond + 0.24 * smoothstep(7.9, 9, q)
	grief -= 0.76 * smoothstep(16, 18.6, q)
	grief += 0.53 * (_arch(q, 24.83, 26.28) + _arch(q, 31.86, 33.11))
	var force: float = c.pressure * 0.53 + c.voice * 0.16
	var release := smoothstep(0, 0.73, c.tail)
	var jaw: float = c.voice * (0.84 + 0.48 * c.pressure)
	var twist := clampf(gaze * 0.42, -19, 7)
	lean = lerpf(lean, 12, release)
	nod = lerpf(nod, 14, release) - 2 * jaw
	actor.pose(STAND, twist, 0, lean, gaze - twist, nod, Vector3.ZERO, 0, Vector2.ZERO, c.time)
	actor.chest.position.y += 0.012 * jaw + 0.014 * fond
	actor.head.rotation.z += deg_to_rad(-7 * fond + 5 * _arch(q, 8, 10))
	actor.express(force, grief, jaw, gaze / 43)
	actor._eyes.scale.y *= 1 - 0.91 * (_arch(q, 2.58, 3.11) + _arch(q, 14.87, 15.68))
	_smile.visible = fond > 0.36
	_smile.position.y = actor._mouth.position.y + 0.007 * fond - 0.002
	var grip := 0.38 + 0.76 * smoothstep(2.37, 3.63, q) - 0.71 * fond
	grip -= 0.92 * smoothstep(15.97, 16.52, q)
	grip += 0.57 * smoothstep(20, 20.4, q)
	_rail(0, 1, grip)
	_rail(1, 1, grip)
	_oath(1 - smoothstep(0.91, 1.63, q))
	_gesture(1, _arch(q, 4.89, 7.69), Vector3(0.51, 1.35, 0.49), 0.25)
	_gesture(0, _arch(q, 16, 17.68), Vector3(-0.22, 1.31, 0.46), 0.87)
	var point := smoothstep(22.04, 22.83, q) - smoothstep(23.55, 24.02, q)
	_gesture(0, point, Vector3(-0.42, 1.49, 0.68), 0.53)
	_gesture(1, _arch(q, 27.94, 28.69), Vector3(0.36, 1.41, 0.58), 0.35)
	var own := _arch(q, 28.57, 29.79) + _arch(q, 31.93, 33.16) + _arch(q, 36, 37)
	_gesture(1, own, actor.chest.transform * Vector3(0.091, 0.37, 0.291), 0.36)
	_gesture(0, _arch(q, 35, 35.92), Vector3(-0.63, 1.28, 0.41), 0.09)
	var offer := smoothstep(37, 37.44, q) - smoothstep(38.04, 38.57, q)
	var open := smoothstep(39.1, 39.58, q) * (1 - release)
	for i in 2:
		var side := 2 * i - 1
		_gesture(i, offer, Vector3(-0.15 + side * 0.27, 1.31, 0.61), 0.32)
		_gesture(i, open, Vector3(side * 0.65, 1.39 + side * 0.04, 0.39), 0.59, side * 0.74)


func _leave(c: Dictionary, q: float) -> void:
	var retreat := smoothstep(17, 18, q)
	var glance := _arch(q, 4.63, 5.33)
	var mark := STAND.lerp(Witnesses.ENTRY, clampf(retreat / 0.69, 0, 1))
	mark.y = STAND.y * smoothstep(1.04, 1.96, mark.x)
	mark.z += 1.27 * smoothstep(0.69, 1, retreat)
	var yaw := -22 - 68 * smoothstep(17.03, 17.24, q) + 94 * smoothstep(17.55, 17.87, q)
	var nod := 13 - 24 * smoothstep(2.66, 3.69, q) + 19 * smoothstep(5.53, 6.28, q)
	nod += 9 * _arch(q, 4, 4.62) + 7 * smoothstep(11.2, 13, q)
	var turn := (-32 + 46 * glance + 55 * smoothstep(14.57, 16.04, q)) * (1 - retreat)
	var lean := 12 - 7 * smoothstep(2.9, 4.1, q) + 4 * smoothstep(5, 6.13, q)
	actor.pose(mark, yaw, 0, lean, turn, nod, Vector3.ZERO, 0, actor.walk(retreat, 4.0), c.time)
	actor.express(0.2, 0.65, c.voice if c.role == "Accuser" else 0.0, turn / 42)
	for i in 2:
		_rail(i, 1 - smoothstep(17, 17.13, q), 0.42)


func _rail(i: int, weight: float, curl: float) -> void:
	if weight <= 0:
		return
	var wrist := actor._limbs[i].palm.global_position
	var target := STAND + Vector3((2 * i - 1) * 0.312, 1.069, 0.627)
	Duet.reach(actor, i, wrist.lerp(target, weight), curl, 1.55, 0, -actor.rotation.y)


func _oath(weight: float) -> void:
	_gesture(0, weight, Vector3(-0.42, 1.59, 0.24), 1.52)


func _gesture(i: int, weight: float, target: Vector3, lift: float, spread := 0.0) -> void:
	if weight <= 0:
		return
	var wrist := actor._limbs[i].palm.global_position
	var mark := wrist.lerp(actor.to_global(target), weight)
	mark.y += sin(PI * weight) * 0.081
	Duet.reach(actor, i, mark, lerpf(0.61, 0.1, weight), 1.55, lift * weight,
		lerpf(-actor.rotation.y, spread, weight))


func _arch(q: float, a: float, b: float) -> float:
	return sin(PI * smoothstep(a, b, q))
