extends RefCounted

const Vowels := preload("res://scripts/gameplay/confrontation/vowels.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Accuser := preload("res://scripts/gameplay/confrontation/accuser.gd")
const BAKER := Vector3(-1.05, 0, -0.23)
const GUEST := Vector3(1.07, 0, -0.23)
const CLOTH := Vector3(-0.273, 1.077, -0.225)

var _s: Worker
var _a: Accuser
var _towel: Node3D
var _door: Node3D


func setup(baker: Worker, customer: Accuser, towel: Node3D, door: Node3D) -> void:
	_s = baker
	_a = customer
	_towel = towel
	_door = door


func play(q: int, p: float, t: float) -> void:
	_towel.position = CLOTH
	_towel.rotation = Vector3.ZERO
	_towel.scale = Vector3.ONE
	_door.rotation.y = 0
	_tenor(q, p, t)
	_bass(q, p, t)


# The wrist targets are world marks. The arms follow the shoulders while
# fingers stay on their own side of the counter.
static func reach(actor: Worker, i: int, mark: Vector3, curl: float, palm: float,
		lift := 0.0, yaw := 0.0) -> void:
	var side := 2 * i - 1
	var arm := actor._limbs[i]
	var wrist := actor.to_local(mark)
	var pole := Vector3(0.764 * side, -0.854, -0.548)
	actor._bend(arm.sleeve, arm.cuff, arm.sleeve.position, wrist, pole, 0.512 if actor.tall else 0.317)
	arm.palm.position = wrist
	arm.palm.basis = Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, -PI * 0.5 - lift) * Basis(Vector3.DOWN, palm * side)
	arm.fingers.rotation.z = -side * curl


func _tenor(q: int, p: float, t: float) -> void:
	var at := GUEST
	var yaw := -54.0
	var turn := -13.0
	var lean := 3.0
	var nod := -18.0
	var strain := 0.13
	var grief := 0.26
	var grasp := 0.0
	var curl := 0.27
	var raise := 0.0
	var stride := Vector2.ZERO
	var voice := 0.0
	var line := smoothstep(0.45, 0.64, p)
	var arch := sin(PI * p)
	if q < 0:
		if q == -1:
			nod += 38 * (1.0 - smoothstep(0.11, 0.53, p))
		if q == -1 or q == -8:
			voice = 0.68 * Vowels.opening(q, p, t)
	elif q > 28:
		grief = 0.91
		var depart := 1.0 if q > 29 else smoothstep(0.59, 1, p)
		yaw += 144 * depart
		turn += 13 * depart
		lean += 6
		nod += 11 + 22 * (smoothstep(0.062, 0.339, p) if q == 29 else 1.0) - 9 * depart
		if q == 29:
			voice = 0.215 * sin(PI * smoothstep(0.24, 0.67, p))
		elif q == 30:
			at.x += 3.802 * p
			stride = Worker.walk(p, 3.1)
			_door.rotation.y = 1.49 * (smoothstep(0.52, 0.749, p) - smoothstep(0.88, 1, p))
	else:
		if q % 2 == 1:
			var strength := 0.61 + 0.46 * smoothstep(5, 21, q) if q != 27 else 0.46
			voice = strength * Vowels.opening(q, p, t)
			if q == 23:
				voice = maxf(voice, 0.292 * arch)
			nod += 3.2 * cos(t * 3.8) * arch - 4 * voice
		if q >= 3 and q <= 13:
			grasp = smoothstep(0.03, 0.37, p) if q == 3 else 1.0
		if q >= 7:
			grief += 0.53
		if q >= 13 and q <= 17:
			var retreat := smoothstep(0.09, 0.48, p) if q == 13 else 1.0
			if q == 17:
				retreat = 1 - smoothstep(0, 0.33, p)
			at.x += 0.161 * retreat
			if q == 13:
				grasp -= retreat
				stride = -Worker.walk(retreat, 0.5)
		match q:
			1:
				turn -= 6 * arch
				curl = 1.07
			5:
				lean -= 6 * smoothstep(0, 0.23, p)
				strain += 0.6 * line
				nod += 8 * sin(PI * smoothstep(0.34, 0.52, p))
			7:
				turn += line * 32
				nod += line * 27
				grief = 0.25 + 0.72 * line
				curl += 0.89 * line
			8:
				turn += 32 * (1.0 - line)
				nod += 27 * (1.0 - line)
			9:
				lean += 9 * arch
				strain += 0.35 * arch
				raise = sin(PI * smoothstep(0, 0.94, p))
			11:
				turn -= 7
				nod += 5 * line
				grief = 1
			13:
				lean += 6 * arch
				nod += 16 * line
			15:
				var bread := smoothstep(0.06, 0.43, p) - smoothstep(0.72, 0.985, p)
				turn += 32 * bread
				nod += 42 * bread
				raise = bread
			17, 18:
				grasp = smoothstep(0, 0.314, p) if q == 17 else 1.0
				strain = 0.95
				grief = 0.58
				lean += 11 * grasp
				nod -= 7
			19, 20:
				grasp = 1.0 - smoothstep(0.056, 0.359, p) if q == 19 else 0.0
				raise = smoothstep(0.327, 0.62, p) if q == 19 else 1 - line
				strain = 0.95
				grief = 0.43
				lean += 5 * (1.0 - raise)
				nod += 8 * raise
			21, 22:
				lean += 10 * arch
				grief = 0.48 + 0.52 * line
				strain = 0.87 - 0.32 * line
				raise = arch
			23, 24, 25:
				raise = smoothstep(0, 0.177, p) if q == 23 else 1.0
				if q == 25:
					raise = 1 - smoothstep(0.13, 0.72, p)
					nod += 14 * line
				grief = 1.0
				strain = 0.84 - 0.56 * (1.0 - raise)
				lean -= 5 * raise
			26, 27, 28:
				var sink := smoothstep(0, 0.49, p) if q == 27 else float(q == 28)
				lean += 6 * sink
				nod += 11 * sink
				grief = 0.932
	_a.visible = q < 31 and (q != 30 or p < 0.9)
	_a.pose(at, yaw, 0, lean, turn, nod, Vector3.ZERO, 0, stride, t)
	_a.express(strain, grief, voice, -1.0 + 2 * smoothstep(0, 20, nod))
	if q >= 29:
		return
	for i in 2:
		var s := 2 * i - 1
		var hand := _a.to_global(Vector3(s * 0.34, 0.771, 0.101))
		var touch := grasp if i == 1 or q >= 17 else 0.0
		hand = hand.lerp(Vector3(0.601, 1.134, -0.242 + 0.243 * s), touch)
		var open := raise if i == 1 or q >= 21 else 0.0
		var gesture := Vector3(0.601, 1.278, 0.108)
		var lift := 0.09
		if q == 15:
			gesture = Vector3(0.869, 1.128, 0.367)
		elif q == 19 or q == 20:
			gesture = Vector3(0.782, 1.424, 0.25)
			lift = 1.242
		elif q >= 21:
			gesture = _a.to_global(Vector3(s * 0.708, 1.46, 0.341))
			lift = 0.58
		hand = hand.lerp(gesture, open)
		var angle := lerpf(-1.46 * (1 - touch), lift, open)
		reach(_a, i, hand, curl * (1 - open), lerpf(1.39 * touch, -1.176, open), angle, -0.57)


func _bass(q: int, p: float, t: float) -> void:
	var lean := 7.0
	var turn := 19.0
	var nod := 14.0
	var yaw := 53.0
	var roll := 0.0
	var touch := float(q < 5 or q >= 27)
	var open := 0.0
	var spread := 0.0
	var apron := 0.0
	var curl := 0.16
	var lift := 0.0
	var line := smoothstep(0.447, 0.639, p)
	var arch := sin(PI * p)
	if q > 0 and q < 27 and q % 2 == 0:
		nod += 3 * arch * sin(t * 3.531)
		lean += 1.4 * arch * cos(t * 2.44)
	match q:
		-1: nod += 8 * (1 - smoothstep(0, 0.312, p))
		-2: nod += 4 * arch
		-3, -4:
			var gesture_cue := smoothstep(0, 0.842, p) if q == -3 else 1.0 - smoothstep(0.567, 1, p)
			turn -= 83 * gesture_cue
			yaw -= 40 * gesture_cue
			open = arch if q == -4 else 0.0
		2: nod += 8 * arch
		4:
			nod += 5 * sin(PI * smoothstep(0.01, 0.424, p)) + 12 * sin(PI * smoothstep(0.486, 0.992, p))
			touch = 1 - smoothstep(0.493, 0.912, p)
		6:
			open = sin(PI * smoothstep(0.04, 0.974, p))
			nod -= 8 * open
		8: lean -= 6 * line
		10:
			curl += 1.535 * arch
			nod += 17 * smoothstep(0.863, 1, p)
		12:
			nod += 11 * arch
			lean += 9 * line
		14:
			lean += 6 * line
			open = arch
		16, 17, 18:
			apron = smoothstep(0.032, 0.41, p) if q == 16 else 1.0
			if q == 18:
				apron = 1 - smoothstep(0.071, 0.619, p)
				nod += 19 * smoothstep(0, 0.398, p) - 26 * smoothstep(0.515, 0.623, p)
		20:
			var rise := smoothstep(0, 0.091, p)
			var release := rise - smoothstep(0.468, 0.756, p)
			lean -= 13 * rise
			yaw -= 20 * release
			nod -= 13 * release
			spread = 0.86 * release
			lift = 0.33 * release
			curl = 1.3 * (1 - release)
		22, 23, 24, 25, 26:
			spread = smoothstep(0.013, 0.235, p) if q == 22 else 1.0
			if q == 26:
				spread = 1 - smoothstep(0.288, 0.909, p)
				touch = 1 - spread
			lift = 0.38 * spread
			nod -= 29 * spread
			lean -= 11 * spread
			yaw -= 24 * spread
			if q == 24:
				roll = -11 * smoothstep(0.49, 0.551, p)
				nod += 12 * line
				if not GamePrefs.reduced_motion:
					roll += 1.62 * sin(t * 21)
					lean += 1.43 * sin(t * 15)
		28: nod += 17 * smoothstep(0.04, 0.5, p)
		29, 30, 31, 32: nod += 17
		33, 34, 35, 36, 37:
			var up := smoothstep(0.212, 0.823, p) if q == 33 else 1.0
			nod += 17 - 13 * up
			turn -= 72 * up
			yaw -= 28 * up
			if q == 34:
				nod += 5 * sin(PI * smoothstep(0.104, 0.368, p)) + 3 * sin(PI * smoothstep(0.4, 0.56, p))
			if q >= 35:
				var down := smoothstep(0, 0.206, p) if q == 35 else 1.0
				turn += 65 * down
				yaw += 28 * down
				nod += 18 * down
	_s.pose(BAKER, yaw, 0, lean, turn, nod, Vector3.ZERO, 0, Vector2.ZERO,
		0.0 if q == 28 and p >= 0.5 else t)
	_s.head.rotation.z += deg_to_rad(roll)
	var cloth := _fold(q, p)
	for i in 2:
		var s := 2 * i - 1
		var hand := _s.to_global(Vector3(s * 0.34, 1.141, 0.04))
		var ledge := Vector3(-0.528, 1.148, -0.248 - 0.301 * s)
		hand = hand.lerp(ledge, touch)
		var angle := -1.393 * (1 - touch)
		var palm := 1.41 * touch
		var offer := open if i == 0 or q == 14 else 0.0
		var gesture := _s.to_global(Vector3(s * 0.446, 1.434, 0.479))
		if q == -4:
			gesture = Vector3(-1.582, 1.594, 0.245)
		hand = hand.lerp(gesture, offer)
		if i == 0:
			hand = hand.lerp(_s.chest.to_global(Vector3(-0.111, 0.246, 0.288)), apron)
			angle += apron * 2.113
		hand = hand.lerp(_s.to_global(Vector3(s * 1.143, 2.186, -0.14)), spread)
		var extend := maxf(spread, offer)
		angle = lerpf(angle, lift, extend)
		palm = lerpf(palm, -1.156, extend)
		var grip := _towel.to_global(Vector3(-0.061, 0.071, -s * 0.213))
		hand = hand.lerp(grip, cloth)
		reach(_s, i, hand, lerpf(curl, 0.754, cloth), palm, angle, lerpf(0.56 * touch, s * 1.41, spread))


func _fold(q: int, p: float) -> float:
	var pickup := 0.0
	var fold := 0.0
	var grasp := 0.0
	if q == -1 or q == -2:
		pickup = 1.0 if q == -1 else 1 - smoothstep(0.035, 0.743, p)
		grasp = 1.0 if q == -1 else 1 - smoothstep(0.75, 1.0, p)
	elif q >= 35:
		if q == 35:
			pickup = smoothstep(0.211, 0.467, p) - smoothstep(0.642, 0.869, p)
			grasp = smoothstep(0.04, 0.218, p) - smoothstep(0.861, 0.997, p)
			fold = smoothstep(0.426, 0.68, p)
		else:
			fold = 1.0
	_towel.position = CLOTH.lerp(Vector3(-0.59, 1.526, 0.095), pickup)
	_towel.rotation.x = -0.927 * pickup
	if q == -1:
		_towel.rotation.z = 0.182 * (1.0 - smoothstep(0.03, 0.19, p))
		_towel.position.y += 0.041 * sin(PI * smoothstep(0.0, 0.182, p))
	_towel.scale = Vector3(1, 1 + fold, 1 - 0.486 * fold)
	return grasp
