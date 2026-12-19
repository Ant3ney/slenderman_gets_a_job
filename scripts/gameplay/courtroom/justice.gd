extends "res://scripts/gameplay/passage/baker.gd"

const Tools := preload("res://scripts/gameplay/tribunal/kit.gd")
const ROBE := Color("#252433")
const TRIM := Color("#423949")
const BENCH := Vector3(0, 0.72, -1.65)
const BLOCK := Vector3(-0.48, 1.816, -1.13)
const PEN := Vector3(0.24, 1.716, -1.14)
const SAUCER := Vector3(0.49, 1.78, -1.12)
const STEPS := Vector3(-2.25, 0.72, -1.65)
const LANDING := Vector3(-2.25, 0, 1.24)

var hem: Node3D
var gavel: Node3D
var pen: Node3D
var smile: Node3D
var brows: Array[Node3D] = []
var _seat := 0.0
var _dance := 0.0
var _spin := 0.0
var _stride := 0.0


func _init() -> void:
	super(false, false)
	var pleats := Kit.new()
	pleats.lathe(Vector3.ZERO, [Vector3(-0.745, 0.44, 0.32), Vector3(-0.705, 0.438, 0.32),
		Vector3(-0.085, 0.298, 0.22), Vector3(0.12, 0.27, 0.2)], 14, ROBE, CLOTH)
	for i in 14:
		var angle := i * TAU / 14
		var lower := Vector3(0.449 * sin(angle), -0.741, 0.338 * cos(angle))
		var upper := Vector3(0.27 * sin(angle), 0.09, 0.195 * cos(angle))
		var fold := Vector3(cos(angle), 0, -sin(angle)) * 0.06
		pleats.triangle(lower - fold, lower, upper, TRIM, CLOTH)
		pleats.triangle(lower, lower + fold, upper, ROBE.darkened(0.19), CLOTH)
	hem = pleats.build(self)
	var hammer := Tools.new()
	hammer.rod(Vector3(0, 0, -0.39), Vector3(0, 0, 0.045), 0.026, Color("#653525"), 0.02, Kit.WOOD)
	hammer.rod(Vector3.DOWN * 0.09, Vector3.UP * 0.09, 0.088, Color("#5b2b1d"), -1, Kit.WOOD, 10)
	for s in [-1, 1]:
		hammer.rod(Vector3.UP * (0.056 * s), Vector3.UP * (0.071 * s), 0.092, Color("#e5aa57"))
	gavel = hammer.build(self)
	var quill := Tools.new()
	quill.rod(Vector3.ZERO, Vector3.UP * 0.264, 0.009, Color("#251e23"), 0.018)
	quill.rod(Vector3.UP * 0.185, Vector3.UP * 0.2, 0.022, Color("#eabd61"))
	pen = quill.build(self)
	_cup = cup_mesh(self, true)


func _build_uniform(_working: bool) -> void:
	_skin = Color("#955535")
	var robe := Kit.new()
	robe.lathe(Vector3.ZERO, [Vector3(-0.098, 0.32, 0.231), Vector3(0.058, 0.307, 0.22),
		Vector3(0.47, 0.392, 0.239), Vector3(0.58, 0.184, 0.156)], 10, ROBE, CLOTH)
	robe.lathe(Vector3.UP * 0.55, [Vector3(-0.04, 0.138, 0.12),
		Vector3(0.14, 0.128, 0.117)], 8, _skin)
	for s in [-1, 1]:
		robe.triangle(Vector3(0, -0.014, 0.235), Vector3(s * 0.201, 0.57, 0.163),
			Vector3(s * 0.099, 0.581, 0.173), TRIM, CLOTH)
		robe.triangle(Vector3(0, 0.398, 0.242), Vector3(s * 0.167, 0.592, 0.145),
			Vector3(0, 0.543, 0.187), LINEN, CLOTH)
		robe.box(Vector3(s * 0.029, 0.426, 0.233), Vector3(0.052, 0.182, 0.028),
			LINEN, CLOTH, Vector3(-0.18, 0, 0.081 * s))
	_chest = robe.build(self)


func _build_head() -> void:
	var face := Tools.new()
	face.lathe(Vector3(0, 0.216, 0.006), [Vector3(-0.199, 0.135, 0.141),
		Vector3(-0.119, 0.209, 0.184), Vector3(-0.032, 0.221, 0.209),
		Vector3(0.093, 0.228, 0.213), Vector3(0.177, 0.176, 0.177),
		Vector3(0.222, 0.088, 0.084), Vector3(0.229, 0.031, 0.032)], 10, _skin)
	var gray := Color("#c4ad90")
	var eyes := Kit.new()
	var corners := Kit.new()
	for s in [-1, 1]:
		face.oval(Vector3(0.214 * s, 0.163, -0.017), Vector3(0.044, 0.063, 0.044), _skin, 6)
		face.rod(Vector3(0.05 * s, 0.161, 0.206), Vector3(0.129 * s, 0.154, 0.179),
			0.006, Color("#6b3625"))
		face.box(Vector3(0.198 * s, 0.248, 0.066), Vector3(0.024, 0.096, 0.046), gray,
			Kit.PLAIN, Vector3(-0.23, s * 0.31, 0))
		eyes.box(Vector3(s * 0.086, 0, 0), Vector3(0.032, 0.057, 0.019), Color("#21151b"))
		corners.box(Vector3(s * 0.061, 0.009, 0), Vector3(0.051, 0.014, 0.016),
			Color("#381720"), Kit.PLAIN, Vector3(0, 0.24 * s, 0.52 * s))
	face.oval(Vector3(0, 0.154, 0.205), Vector3(0.046, 0.037, 0.042), _skin, 6)
	_head = face.build(_chest, Vector3(0, 0.603, 0))
	_eyes = eyes.build(_head, Vector3(0, 0.206, 0.205))
	var lips := Kit.new()
	lips.oval(Vector3.ZERO, Vector3(0.064, 0.046, 0.009), Color("#321521"), 8)
	lips.box(Vector3(0, 0.024, 0.006), Vector3(0.079, 0.012, 0.005), LINEN)
	_mouth = lips.build(_head, Vector3(0, 0.093, 0.188))
	smile = corners.build(_head, _mouth.position)
	for s in [-1, 1]:
		var brow := Kit.new()
		brow.box(Vector3.ZERO, Vector3(0.108, 0.024, 0.014), gray)
		brows.append(brow.build(_head, Vector3(0.087 * s, 0.266, 0.206)))


func _build_limbs(side: int) -> Limb:
	var limb := super(side)
	limb.sleeve.free()
	limb.cuff.free()
	var sleeve := Kit.new()
	sleeve.lathe(Vector3.ZERO, [Vector3(-0.344, 0.18, 0.169), Vector3(-0.013, 0.142, 0.149),
		Vector3(0.087, 0.068, 0.079)], 8, ROBE, CLOTH)
	limb.sleeve = sleeve.build(self)
	var fold := Kit.new()
	fold.lathe(Vector3.ZERO, [Vector3(-0.297, 0.202, 0.199), Vector3(-0.266, 0.195, 0.195),
		Vector3(0.084, 0.149, 0.152)], 9, ROBE, CLOTH)
	fold.lathe(Vector3.ZERO, [Vector3(-0.294, 0.206, 0.206),
		Vector3(-0.267, 0.201, 0.202)], 9, TRIM, CLOTH)
	fold.box(Vector3(0, -0.312, 0), Vector3(0.147, 0.039, 0.144), LINEN)
	limb.cuff = fold.build(self)
	return limb


func _position(c: Dictionary) -> Vector3:
	_spin = 0
	_stride = 0
	_dance = 0
	_seat = 1
	var q: float = c.line + c.phase
	if c.act == "P08":
		_seat = smoothstep(3.56, 4, q)
		_stride = sin(PI * minf(q, 1))
		return Vector3(-2.27, 0.72, -2.48).lerp(BENCH, smoothstep(0.21, 0.98, q))
	if c.act == "M":
		_seat = smoothstep(0.42, 1.36, q)
		return LANDING.lerp(STEPS, smoothstep(0, 0.57, q)).lerp(BENCH, smoothstep(0.57, 1.31, q))
	if c.act not in ["J1", "J2"]:
		return BENCH
	var reprise: bool = c.act == "J2"
	var loss := 0.0 if reprise else smoothstep(6.67, 7, q) - smoothstep(8.18, 8.92, q)
	_dance = smoothstep(0.67, 5.81, q) * (1 - loss)
	_seat = 1 - smoothstep(3.58, 4.17, q)
	var exit := smoothstep(4.0, 5.13, q)
	var down := smoothstep(5.13, 6.84, q)
	if reprise:
		exit = smoothstep(5.33, 5.72, q)
		down = smoothstep(5.72, 6.54, q)
	var at := BENCH.lerp(STEPS, exit).lerp(LANDING, down)
	if down > 0.0 and down < 1.0:
		at.y = 0.72 * (1 - smoothstep(-0.49, 0.97, at.z))
	_stride = sin(PI * exit) + sin(PI * down)
	if reprise:
		at = at.lerp(Vector3(-0.44, 0, 1.93), smoothstep(6.52, 8.25, q))
		at = at.lerp(Vector3(1.14, 0, 1.14), smoothstep(8.49, 9.38, q))
		at = at.lerp(Vector3(0, 0, 4.67), smoothstep(9.78, 11.67, q))
		at = at.lerp(Vector3(-0.37, 0, 1.63), smoothstep(12.54, 14.97, q))
		_spin = smoothstep(13.1, 13.85, q) + smoothstep(16.01, 16.84, q)
	else:
		at = at.lerp(Vector3(-0.07, 0, 1.7), smoothstep(8.52, 10.37, q))
		at = at.lerp(Vector3(0.81, 0, 2.22), smoothstep(12.02, 13.66, q))
		at = at.lerp(LANDING, smoothstep(14.04, 15.91, q))
		_spin = smoothstep(10, 10.81, q) + smoothstep(15, 15.83, q)
	_stride += _dance * (1 - _seat) * 0.51
	return at


func play(c: Dictionary) -> void:
	var at := _position(c)
	var q: float = c.line + c.phase
	var swing := sin(PI * c.beat)
	var rock := cos(PI * c.beat)
	var pulse := sin(TAU * c.beat)
	var flare := absf(sin(_spin * PI))
	var yaw := _spin * 360.0
	var turn := 13 * swing * _dance
	var bow := 0.0
	if c.act == "P08":
		yaw = 57 * (1 - smoothstep(0.65, 0.96, q))
		turn -= 17 * smoothstep(4.63, 5.72, q)
	elif c.act == "J2":
		turn += 37 * (1 - smoothstep(3.71, 4, q))
		bow = 17 * sin(PI * clampf(q - 9, 0, 1))
		yaw += 64 * (smoothstep(8.24, 9.18, q) - smoothstep(9.81, 10.84, q))
	elif c.act == "J1":
		yaw -= 58 * (smoothstep(4.01, 4.41, q) - smoothstep(4.77, 5.38, q))
		yaw -= 32 * (smoothstep(10.92, 11.31, q) - smoothstep(11.66, 12, q))
		yaw += 73 * smoothstep(15.65, 16.07, q)
		turn += 22 * smoothstep(15.9, 16.17, q)
	elif c.act in ["M", "B"]:
		turn = 39
	var step := Vector2(swing, rock) * minf(1.0, _stride)
	if c.act == "P08":
		step = walk(minf(q, 1), 3)
	var amount := _dance * (0.53 if c.motion else 1.0)
	at.x += 0.115 * swing * amount
	pose(at, yaw, _seat, bow + 3.6 * amount, turn, pulse * amount * 5.5,
		Vector3.ZERO, 0, step, c.time)
	_chest.rotation.z = 0.115 * swing * amount
	_chest.rotation.y = -0.109 * rock * amount
	hem.position = _chest.position
	hem.rotation = Vector3(-0.07 * step.x, 0.32 * rock * amount - flare * 0.72, swing * amount * 0.07)
	hem.scale = Vector3(1 + 0.46 * flare, 1 - 0.46 * _seat, 1 + 0.33 * flare)
	var voice: float = c.jaw if c.role == "Judge" else 0.0
	_mouth.scale = Vector3(1 + voice * 0.18, 0.14 + voice, 1)
	smile.visible = (amount > 0.31 or c.act == "B") and voice < 0.42
	for i in 2:
		brows[i].rotation.z = (2 * i - 1) * (-0.18 + amount * 0.29) + 0.022 * pulse
	_props(c, q, amount, pulse)


func _props(c: Dictionary, q: float, amount: float, pulse: float) -> void:
	var bench := float((c.act in ["J1", "J2"] and q < 4.1) or c.act == "P08")
	var held := 0.0
	var writing := 0.0
	var tea := 0.0
	var tap := 0.0
	var reach := 0.0
	var sweep := 0.0
	if c.act == "P08":
		tea = smoothstep(7.35, 7.93, q) - smoothstep(8, 8.38, q)
		tap = 0.21 * (smoothstep(8, 8.24, q) - smoothstep(8.24, 8.408, q))
	elif c.act == "J1":
		held = smoothstep(1, 1.34, q) - smoothstep(2.31, 2.95, q) + smoothstep(4.02, 4.31, q)
		writing = smoothstep(1.98, 2.29, q) - smoothstep(3.23, 3.43, q)
		tea = smoothstep(3.46, 3.81, q) - smoothstep(3.93, 4.19, q)
		reach = smoothstep(4.29, 5.0, q) - smoothstep(6, 6.85, q)
		reach += smoothstep(8.95, 9.49, q) - smoothstep(9.74, 10.2, q)
		reach += smoothstep(11, 11.32, q) - smoothstep(12.02, 12.75, q)
		reach += smoothstep(13, 13.45, q)
		sweep = smoothstep(9.3, 9.66, q) - smoothstep(10.92, 11.21, q) + smoothstep(15.78, 16.18, q)
	elif c.act == "J2":
		held = smoothstep(0.48, 0.79, q) - smoothstep(1.5, 1.95, q) + smoothstep(5.12, 5.39, q)
		writing = smoothstep(2, 2.21, q) - smoothstep(2.79, 3.14, q)
		writing += smoothstep(4.64, 4.94, q) - smoothstep(5.14, 5.34, q)
		reach = smoothstep(6, 6.3, q) - smoothstep(6.81, 7.03, q)
		reach += smoothstep(8, 8.27, q) - smoothstep(9, 9.32, q) + smoothstep(10.63, 11.26, q)
		sweep = smoothstep(12.5, 12.93, q)
	elif c.act == "M":
		held = 1 - smoothstep(1.46, 2.19, q)
		sweep = 1 - smoothstep(0.45, 1.48, q)
	elif c.act == "F" and c.line == 1:
		reach = sin(PI * c.phase)
	var r := Vector3(-0.436 - 0.23 * sweep, 1.204 + pulse * 0.12 * amount + 0.41 * sweep, 0.317)
	var l := Vector3(0.313, 1.03, 0.391).lerp(Vector3(0.664, 1.37, 0.515), reach)
	l.y += 0.089 * pulse * amount
	var g_angle := -0.43 - 0.51 * sweep - 0.215 * pulse * amount
	gavel.rotation = Vector3(g_angle * held - 0.56 * tap, -rotation.y * (1 - held), 0.077 * held)
	gavel.position = (to_local(BLOCK) + Vector3.UP * tap).lerp(r + gavel.basis.z * 0.25, held)
	var grip := maxf(held, bench * (1 - _seat * 0.03))
	if c.act == "P08" and q < 3:
		grip = 0
	r = Vector3(-0.36, 1.0, 0.251).lerp(gavel.position - gavel.basis.z * 0.25, grip)
	var show_pen := writing * smoothstep(2.95, 3.23, q) if c.act == "J1" else 0.0
	var tip := Vector3(0.069 + 0.075 * sin(17 * c.time), 1.012 + pulse * 0.029, 0.56)
	tip = tip.lerp(Vector3(0.32, 1.327, 0.379), show_pen)
	pen.position = to_local(PEN).lerp(tip, writing)
	pen.rotation = Vector3(-1.57 + 1.24 * writing, -rotation.y * (1 - writing), -0.33 * writing)
	_cup.position = to_local(SAUCER).lerp(Vector3(0.227, 1.207, 0.335), tea)
	_cup.rotation = Vector3(0, -rotation.y * (1 - tea), 0)
	l = l.lerp(pen.position + Vector3(0.04, 0.081, -0.034), writing)
	l = l.lerp(_cup.position + Vector3.RIGHT * 0.133, tea)
	for i in 2:
		var side := i * 2 - 1
		var limb := _limbs[i]
		var hand := r if i == 0 else l
		var wrist := hand - Vector3(0.032 * side, 0.014, 0.071)
		var shoulder := _chest.transform * Vector3(side * 0.291, 0.491, 0)
		_bend(limb.sleeve, limb.cuff, shoulder, wrist, Vector3(side, -1, -0.71), 0.317)
		limb.palm.position = wrist
		limb.palm.rotation = Vector3(-1.51, 0.38 * side, -0.22 * side)
		limb.fingers.rotation.z = -side * (1.17 if i == 0 or tea + writing > 0.1 else 0.23)
