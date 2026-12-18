extends Node3D

const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Goods := preload("res://scripts/gameplay/bakery/goods.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Vowels := preload("res://scripts/gameplay/confrontation/vowels.gd")
const Duet := preload("res://scripts/gameplay/confrontation/duet.gd")

const PLATE := Vector3(-2.506, 0.913, 0.421)
const AT_TILL := Vector3(-3.116, 0.913, 0.421)
const TEA := Vector3(-3.84, 0.942, 0.086)
const LIFT := Vector3(-2.151, 1.277, 0.373)
const ROLL := Vector3.UP * 0.036

var rabbit := Node3D.new()
var saucer: Node3D
var _eli: Worker
var _ruth: Worker
var _baker: Worker
var _cloth: Node3D


func setup(eli: Worker, ruth: Worker, baker: Worker, cloth: Node3D) -> void:
	_eli = eli
	_ruth = ruth
	_baker = baker
	_cloth = cloth
	add_child(rabbit)
	_bun()
	saucer = Goods.make(self, "saucer")
	var shelf := Kit.new()
	shelf.box(Vector3(-3.737, 0.906, 0.086), Vector3(0.567, 0.068, 0.415), Goods.OAK, Kit.WOOD)
	shelf.build(self)
	Goods.make(self, "mug").position = Vector3(-3.54, 0.941, 0.1)


func _bun() -> void:
	var dough := Kit.new()
	var brown := Color("#c9752f")
	var gold := Color("#e79f48")
	var inside := Color("#ffda85")
	var raisin := Color("#53241d")
	dough.lathe(Vector3.ZERO, [Vector3(0, 0.095, 0.081), Vector3(0.054, 0.143, 0.134),
		Vector3(0.131, 0.132, 0.12), Vector3(0.188, 0.093, 0.078), Vector3(0.201, 0.041, 0.044)],
		10, brown, Kit.CLOTH)
	for side in [-1, 1]:
		dough.oval(Vector3(side * 0.058, 0.119, 0.109), Vector3(0.013, 0.016, 0.014), raisin, 6)
		dough.oval(Vector3(side * 0.024, 0.074, 0.119), Vector3(0.034, 0.025, 0.023), gold, 7)
		dough.oval(Vector3(side * 0.073, 0.026, 0.102), Vector3(0.042, 0.025, 0.039), gold, 6)
	dough.oval(Vector3(0, 0.092, 0.146), Vector3(0.014, 0.009, 0.009), raisin, 6)
	dough.oval(Vector3(-0.067, 0.26, -0.009), Vector3(0.044, 0.115, 0.053), brown, 7, Vector3(0, 0, 0.21))
	dough.oval(Vector3(-0.067, 0.265, 0.039), Vector3(0.022, 0.083, 0.011), inside, 6, Vector3(0, 0, 0.21))
	dough.oval(Vector3(0.069, 0.222, -0.005), Vector3(0.046, 0.073, 0.048), brown, 7, Vector3(0, 0, -0.31))
	dough.oval(Vector3(0.123, 0.234, 0.019), Vector3(0.046, 0.084, 0.043), gold, 7, Vector3(0, 0, 0.96))
	dough.oval(Vector3(0.124, 0.233, 0.056), Vector3(0.022, 0.059, 0.012), inside, 6, Vector3(0, 0, 0.96))
	dough.build(rabbit)


func rest() -> void:
	saucer.position = TEA
	rabbit.position = TEA + ROLL
	rabbit.rotation = Vector3.ZERO


func play(q: int, p: float, t: float) -> void:
	# Consecutive cue IDs let a single motion carry across the dialogue cuts.
	var beat := float(q) + p
	var lift := smoothstep(-17.69, -17.073, beat) - smoothstep(-12, -11.622, beat)
	var slide := smoothstep(-11.567, -11.06, beat)
	var receive := smoothstep(-10.933, -10.695, beat)
	var stow := smoothstep(-10.659, -10.278, beat)
	var bell := smoothstep(-10.229, -10.034, beat)
	var offer := Vector3(-3.178, 1.172, 0.346)
	saucer.position = PLATE.lerp(AT_TILL, slide).lerp(offer, receive).lerp(TEA, stow)
	saucer.position.y += 0.117 * sin(PI * stow)
	var turn := -0.31 * sin(PI * smoothstep(-17, -16.2, beat)) + 0.47 * sin(PI * smoothstep(-16.2, -14.13, beat))
	rabbit.position = (saucer.position + ROLL).lerp(LIFT, lift)
	var inspect := smoothstep(-17.363, -17, beat) - smoothstep(-16.211, -16, beat)
	rabbit.position += Vector3(-0.154, -0.055, 0) * inspect
	rabbit.rotation = Vector3(-0.14 + 0.076 * cos(4 * t), turn, 0.158 * sin(2 * t) + 0.184 * inspect) * lift
	_trainee(q, p, t, lift, slide, bell)
	_register(q, p, t, slide, stow, bell)
	_bench(beat, t, bell)


func _trainee(q: int, p: float, t: float, lift: float, slide: float, bell: float) -> void:
	var beat := q + p
	var lean_in := smoothstep(-18, -17.7, beat) - smoothstep(-17.7, -17.13, beat)
	var move := smoothstep(-18, -17.67, beat) - 0.57 * lift + 0.59 * slide - 1.59 * smoothstep(-11, -10.381, beat)
	var at := Vector3(-1.91 - 0.329 * move, 0, -0.103)
	var toward_ruth := smoothstep(-19, -18.68, beat) - smoothstep(-18.31, -18, beat)
	toward_ruth += smoothstep(-13, -12.62, beat) - smoothstep(-11, -10.51, beat)
	var toward_baker := smoothstep(-16.22, -15.69, beat) - smoothstep(-13.19, -12.903, beat)
	var yaw := 8 - 23 * move
	var turn := -9 - 44 * toward_ruth + 49 * toward_baker + 61 * bell
	var nod := 32 - 15 * lift - 26 * toward_ruth - 47 * toward_baker - 51 * bell
	if q == -17:
		nod -= 18 * sin(PI * p)
		turn += 21 * sin(PI * smoothstep(0.19, 1.0, p))
	elif q == -15:
		nod += 19 * sin(PI * p)
	_eli.pose(at, yaw, 0, 5 + 9 * lean_in, turn, nod, Vector3.ZERO, 0, Vector2.ZERO, t)
	_eli._smile.visible = bell < 0.26
	if q == -17 or q == -15:
		_eli._mouth.scale.y += 5.1 * Vowels.opening(q, p, t)
	var hold := smoothstep(-17.992, -17.7, beat) - smoothstep(-11.63, -11.52, beat)
	for i in 2:
		var side := 2 * i - 1
		var wrist := at + Vector3(side * 0.279, 1.026, 0.367)
		var grip := rabbit.to_global(Vector3(side * 0.154, 0.067, -0.057))
		wrist = wrist.lerp(grip, hold)
		if i == 0:
			var push := smoothstep(-11.641, -11.518, beat) - smoothstep(-11.126, -10.972, beat)
			wrist = wrist.lerp(PLATE.lerp(AT_TILL, slide) + Vector3(0.216, 0.067, -0.063), push)
			# Clear the ear as the hand comes around to the rim of the saucer.
			wrist.z -= 0.201 * sin(PI * smoothstep(-11.66, -11.489, beat))
		if i == 1 and q == -20:
			var tap := smoothstep(0.09, 0.26, p) - smoothstep(0.295, 0.387, p)
			wrist += Vector3(0, 0.188, -0.057) * tap
		Duet.reach(_eli, i, wrist, 0.184 + 0.303 * hold, 0.224, 0, -deg_to_rad(yaw) + rabbit.rotation.y)


func _register(q: int, p: float, t: float, slide: float, stow: float, bell: float) -> void:
	var beat := q + p
	var call := smoothstep(-19.1, -18.74, beat) - smoothstep(-11, -10.6, beat)
	var beckon := sin(PI * smoothstep(-13, -12, beat))
	var at := Vector3(-3.35, 0, -0.144)
	var yaw := 21 + 8 * call - 47 * stow + 47 * bell
	var turn := 26 * call - 13 * stow + 13 * bell
	var nod := 27 - 28 * call - 27 * bell + 4 * beckon
	_ruth.pose(at, yaw, 0, 4 * slide * (1 - bell), turn, nod, Vector3.ZERO, 0, Vector2.ZERO, t)
	_ruth.mug.hide()
	_ruth._smile.visible = bell < 0.362
	if q == -19 or q == -13:
		_ruth._mouth.scale.y += 4.9 * Vowels.opening(q, p, t)
	for i in 2:
		var take := smoothstep(-11.21 + 0.19 * i, -10.975 + 0.093 * i, beat) - smoothstep(-10.288, -10.09, beat)
		var side := 2 * i - 1
		var wrist := at + Vector3(side * 0.26 + 0.13, 1.068, 0.403)
		if i == 1:
			wrist += Vector3(0, 0.303, 0.037) * beckon
		wrist = wrist.lerp(saucer.position + Vector3(side * 0.173, 0.056, -0.077), take)
		Duet.reach(_ruth, i, wrist, 0.36, -0.51 * (take + beckon), 0.22 * beckon, -deg_to_rad(yaw))


func _bench(beat: float, t: float, bell: float) -> void:
	var wipe := 1 - smoothstep(-19.235, -18.28, beat)
	var lift := 1.0 - wipe
	var demonstrate := sin(PI * smoothstep(-16, -15, beat))
	var shrug := sin(PI * smoothstep(-14, -13, beat))
	var rub := sin(PI * smoothstep(-11, -10.239, beat))
	var yaw := -19.0 + 72 * bell
	var turn := -21.0 * wipe - 42.0 * lift + 61.0 * bell
	var lean := 7.0 + 12 * wipe
	var nod := 22.0 + 7 * demonstrate - 8 * shrug
	_baker.pose(Duet.BAKER, yaw, 0, lean, turn, nod, Vector3.ZERO, 0, Vector2.ZERO, t)
	_cloth.position = Vector3(-0.884 + 0.205 * sin(5.46 * beat), 0.917, 0.471)
	_cloth.position = _cloth.position.lerp(Vector3(-1.132, 1.42, 0.294), lift)
	_cloth.position.y += 0.129 * shrug + 0.068 * rub * sin(3 * PI * beat)
	_cloth.position = _cloth.position.lerp(Vector3(-0.59, 1.526, 0.095), bell)
	_cloth.rotation = Vector3(-0.927 * lift, -PI * 0.5 * (1 - bell), 0.182 * bell + 0.32 * shrug)
	for i in 2:
		var side := 2 * i - 1
		var grip := _cloth.to_global(Vector3(-0.061, 0.071, -side * 0.213))
		grip.y += 0.047 * wipe
		var palm := Vector3(-1.575, 1.468 + 0.18 * shrug, 0.308)
		var offer := demonstrate + 0.81 * shrug if i == 0 else 0.0
		Duet.reach(_baker, i, grip.lerp(palm, offer), 0.754 * (1 - offer),
			1.41 - 2.635 * offer, 0.247 * offer, 0.56 * bell - 0.621 * offer)
