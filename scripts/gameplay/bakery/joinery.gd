extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Goods := preload("res://scripts/gameplay/bakery/goods.gd")
const WOOD := Color("#8f4b2a")
const BEAM := Color("#64351f")
const PLASTER := Color("#966e73")
const METAL := Color("#35303b")
const BRASS := Color("#ca8f46")
const STONE := Color("#724e48")
const LIGHT := Color("#ffe2ac")

var stock: Node3D
var shelf: Node3D
var leaves: Array[Node3D] = []
var right_wall: Node3D
var sack: Node3D
var _flames: Array[Node3D] = []
var _embers := OmniLight3D.new()
var _random := RandomNumberGenerator.new()


func furnish(bench: Node3D, dressing: Node3D, moving_set := false) -> void:
	_random.seed = 4512
	_table(bench, dressing, moving_set)
	var walls := Kit.new()
	_shell(walls)
	_window(walls)
	_oven(walls)
	var rack := Kit.new() if moving_set else walls
	_shelves(rack, walls)
	if moving_set:
		shelf = rack.build(self)
	_lamps(walls)
	walls.build(self)


func firelight(t: float) -> void:
	for i in _flames.size():
		var a := t * 7.0 + 4 * i
		_flames[i].scale.y = 0.87 + 0.218 * sin(a) + 0.247 * cos(a * 1.56)
		_flames[i].rotation.z = 0.17 * cos(a + i)
	_embers.light_energy = 1.32 + 0.19 * sin(t * 11.3) + 0.152 * cos(t * 7.4)


func _top(k: Kit, side: float) -> void:
	var width := 0.5 if side != 0 else 1.0
	for i in 5:
		k.box(Vector3(1.3625 * side, 0.847, 0.324 + 0.228 * i), Vector3(5.45 * width, 0.126, 0.227),
			WOOD.lightened(0.102 + 0.033 * (i % 2)), Kit.WOOD)
	k.box(Vector3(1.3 * side, 0.699, 0.78), Vector3(5.2 * width, 0.186, 0.99), WOOD, Kit.WOOD)
	k.box(Vector3(1.3275 * side, 0.76, 1.285), Vector3(5.31 * width, 0.055, 0.063), BEAM, Kit.WOOD)


func _table(bench: Node3D, dressing: Node3D, split: bool) -> void:
	var k := Kit.new()
	if not split:
		_top(k, 0)
	for s in [-1.0, 1.0]:
		if split:
			k = Kit.new()
			_top(k, s)
		for z in [0.432, 1.139]:
			if split:
				k.box(Vector3(0.217 * s, 0.367, z), Vector3(0.207, 0.754, 0.191), WOOD, Kit.WOOD)
			k.box(Vector3(2.337 * s, 0.367, z), Vector3(0.207, 0.754, 0.191), WOOD, Kit.WOOD)
			k.box(Vector3(2.123 * s, 0.477, z), Vector3(0.104, 0.572, 0.138),
				WOOD, Kit.WOOD, Vector3(0, 0, 0.805 * s))
		for i in 89:
			var x := _random.randfn(0.717, 0.34)
			var z := _random.randfn(0.66, 0.167)
			if absf(z - 0.78) > 0.534:
				continue
			if split:
				x = maxf(x, 0.072)
			k.box(Vector3(s * x, 0.9115, z), Vector3(0.024 + 0.113 * _random.randf(), 0.002, 0.021),
				Color("#e7bd89").lightened(0.38 * _random.randf()))
		if split:
			leaves.append(k.build(bench))
	if not split:
		k.build(bench)
	var scale_kit := Kit.new()
	scale_kit.lathe(Vector3.ZERO, [Vector3(0, 0.231, 0.164), Vector3(0.053, 0.221, 0.16),
		Vector3(0.298, 0.111, 0.113), Vector3(0.402, 0.063, 0.07)], 8, METAL, Kit.STONE)
	for i in 2:
		var r := 0.172 - 0.029 * i
		scale_kit.lathe(Vector3(0, 0.196, 0.132 + i * 0.023), [Vector3(-0.022, r, r), Vector3(0.021, r, r)],
			24, LIGHT if i else METAL, Kit.PLAIN, Vector3(PI / 2, 0, 0))
	for i in 20:
		var a := i * PI / 10
		scale_kit.box(Vector3(0.126 * sin(a), 0.196 + 0.126 * cos(a), 0.179), Vector3(0.008, 0.026, 0.006),
			METAL, Kit.PLAIN, Vector3(0, 0, -a))
	scale_kit.box(Vector3(-0.023, 0.237, 0.184), Vector3(0.014, 0.125, 0.01),
		Color("#952619"), Kit.PLAIN, Vector3(0, 0, 0.454))
	scale_kit.lathe(Vector3.UP * 0.383, [Vector3(0, 0.107, 0.093), Vector3(0.069, 0.267, 0.211),
		Vector3(0.093, 0.271, 0.216)], 12, BRASS, Kit.STONE)
	scale_kit.build(dressing, Vector3(-2.119, 0.91, 0.693))
	Goods.make(dressing, "bowl").position = Vector3(-1.654, 0.91, 0.757)
	sack = Goods.make(dressing, "sack")
	sack.position = Vector3(2.231, 0.91, 0.479)
	Goods.make(dressing, "towel").position = Vector3(1.929, 0.91, 1.02)


func _shell(k: Kit) -> void:
	for i in 24:
		k.box(Vector3(0, -0.076, -3.89 + 0.381 * i), Vector3(11.39, 0.15, 0.378),
			WOOD.darkened(_random.randf() * 0.28), Kit.WOOD)
	k.box(Vector3(0, 2.7, -4.021), Vector3(11.6, 5.4, 0.222), PLASTER, Kit.STONE)
	var side := Kit.new()
	side.box(Vector3(5.72, 2.7, 0), Vector3(0.194, 5.4, 8.7), PLASTER, Kit.STONE)
	for x in [-5.49, -4.52, -2.67, 1.528, 4.599, 5.49]:
		k.box(Vector3(x, 2.43, -3.84), Vector3(0.186, 4.86, 0.231), BEAM, Kit.WOOD)
	for y in [0.16, 0.82, 3.639, 4.34]:
		k.box(Vector3(0, y, -3.834), Vector3(11.25, 0.159, 0.195), BEAM, Kit.WOOD)
	for x in [-5.49, 5.49]:
		var frame := side if x > 0 else k
		for z in [-3.278, -1.494, 0.825, 3.03]:
			frame.box(Vector3(x, 2.336, z), Vector3(0.217, 4.671, 0.191), BEAM, Kit.WOOD)
			frame.box(Vector3(x * 0.898, 3.92, z), Vector3(0.188, 1.674, 0.164),
				BEAM, Kit.WOOD, Vector3(0, 0, signf(x) * 0.784))
			k.box(Vector3(0, 4.463, z), Vector3(11.4, 0.211, 0.205), BEAM, Kit.WOOD)
	right_wall = side.build(self)
	for y in [0.88, 3.58]:
		k.box(Vector3(-3.845, y, -3.473), Vector3(3.485, 0.18, 0.386), BEAM, Kit.WOOD)
	for i in 6:
		k.box(Vector3(-5.443 + i * 0.648, 2.22, -3.51), Vector3(0.081, 2.71, 0.111), BEAM, Kit.WOOD)
	for i in 3:
		k.box(Vector3(-3.835, 1.541 + i * 0.675, -3.499), Vector3(3.32, 0.076, 0.121), BEAM, Kit.WOOD)
	var sky := Kit.new()
	for i in 24:
		var shade := Color("#ffc071").lerp(Color("#e68b90"), smoothstep(1, 10, i))
		shade = shade.lerp(Color("#817dc4"), smoothstep(9, 24, i))
		sky.box(Vector3(-3.832, 0.945 + 0.115 * i, -3.678), Vector3(3.331, 0.116, 0.018), shade, Kit.GLOW)
	for i in 18:
		var x := -5.392 + i * 0.181
		var h := _random.randf_range(0.061, 0.45)
		sky.box(Vector3(x, 0.933 + h * 0.5, -3.634), Vector3(0.182, h, 0.028), Color("#885e77"), Kit.GLOW)
		sky.triangle(Vector3(x - 0.108, 0.933 + h, -3.62), Vector3(x + 0.11, 0.933 + h, -3.62),
			Vector3(x, 1.114 + h, -3.62), Color("#684960"), Kit.GLOW)
		sky.box(Vector3(x, 0.858 + h, -3.608), Vector3(0.058, 0.081, 0.013), LIGHT, Kit.GLOW)
	sky.oval(Vector3(-3.881, 1.503, -3.666), Vector3(0.288, 0.288, 0.02), Color("#ffe5b7"))
	sky.build(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.box(Vector3(-0.56, 0.85, -2.4), Vector3(7.419, 0.08, 0.618), WOOD, Kit.WOOD)
	for x in [-4.165, -1.842, 0.911, 2.99]:
		k.box(Vector3(x, 0.411, -2.4), Vector3(0.138, 0.828, 0.478), BEAM, Kit.WOOD)


func _window(k: Kit) -> void:
	for y in [0.367, 4.531]:
		k.box(Vector3(-5.63, y, 0), Vector3(0.21, 0.84, 9.112), PLASTER, Kit.STONE)
	for i in 6:
		k.box(Vector3(-5.569, 0.824 + 0.66 * i, 0), Vector3(0.123, 0.073, 8.783), BEAM, Kit.WOOD)
	for i in 13:
		k.box(Vector3(-5.514, 2.491, -3.79 + 0.72 * i), Vector3(0.112, 3.332, 0.065), BEAM, Kit.WOOD)
	k.box(Vector3(-5.463, 0.833, 0), Vector3(0.38, 0.108, 8.791), WOOD, Kit.WOOD)
	var dawn := Kit.new()
	for i in 25:
		var hue := Color("#ffc279").lerp(Color("#eb98a1"), minf(i / 7.0, 1.0))
		hue = hue.lerp(Color("#8d8cca"), smoothstep(6, 18, i))
		dawn.box(Vector3(-14.0, -0.09 + 0.415 * i, 0), Vector3(0.15, 0.416, 28), hue, Kit.GLOW)
	for i in 21:
		var h := _random.randf_range(1.06, 2.26)
		var p := Vector3(-9.63, h * 0.5, i * 0.87 - 9)
		dawn.box(p, Vector3(1, h, 0.883), Color("#976c83"), Kit.GLOW)
		dawn.lathe(p + Vector3.UP * h * 0.5, [Vector3(0, 0.79, 0.823), Vector3(0.632, 0.037, 0.039)],
			4, Color("#765674"), Kit.GLOW)
		for j in 3:
			dawn.box(p + Vector3(0.505, 0.126, j * 0.236 - 0.23), Vector3(0.012, 0.218, 0.109), LIGHT, Kit.GLOW)
	dawn.build(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _oven(k: Kit) -> void:
	var p := Vector3(3.024, 1.092, -3.114)
	k.box(p + Vector3(0, -0.65, 0), Vector3(2.821, 1.3, 1.432), STONE, Kit.STONE)
	k.box(p + Vector3(0, 0, 0.46), Vector3(2.976, 0.12, 1.067), STONE.lightened(0.14), Kit.STONE)
	k.oval(p, Vector3(1.293, 1.469, 0.674), STONE, 16)
	k.lathe(p + Vector3(0, 1.32, 0), [Vector3(0, 0.342, 0.32), Vector3(3.75, 0.342, 0.32)], 12, METAL)
	for h in [1.426, 1.632, 2.985]:
		k.lathe(p + Vector3.UP * h, [Vector3(0, 0.38, 0.349), Vector3(0.097, 0.38, 0.349)], 12, METAL.lightened(0.12))
	for i in 15:
		var a := (i + 0.5) * PI / 15
		k.box(p + Vector3(cos(a), sin(a), 0.561) * 1.09, Vector3(0.376, 0.253, 0.512),
			STONE.lightened(0.033 * (i % 4)), Kit.STONE, Vector3(0, 0, a))
		var o := p + Vector3(0, 0.044, 0.68)
		k.triangle(o, o + Vector3(cos(i * PI / 15), sin(i * PI / 15), 0),
			o + Vector3(cos((i + 1) * PI / 15), sin((i + 1) * PI / 15), 0), Color("#2a1220"), Kit.GLOW)
	for i in 11:
		var flame := Kit.new()
		var h := _random.randf_range(0.236, 0.512)
		for j in 2:
			flame.lathe(Vector3(0, 0, j * 0.056), [Vector3(0, 0.143, 0.059), Vector3(0.106, 0.116, 0.071),
				Vector3(h * (1.0 - j * 0.465), 0.003, 0.002)], 5, Color("#ff7b27") if j == 0 else LIGHT, Kit.GLOW)
		_flames.append(flame.build(self, p + Vector3((i - 5) * 0.132, 0.071, 0.774)))
		k.box(p + Vector3((i - 5) * 0.131, 0.079, 0.924), Vector3(0.129, 0.069, 0.18), Color("#692720"), Kit.WOOD)
	_embers.position = p + Vector3(0, 0.239, 1.167)
	_embers.light_color = Color("#ff7023")
	_embers.omni_range = 3.68
	add_child(_embers)


func _shelves(k: Kit, walls: Kit) -> void:
	var loaves := Kit.new()
	for x in [-1.771, 1.097]:
		k.box(Vector3(x, 1.464, -3.479), Vector3(0.133, 2.928, 0.421), BEAM, Kit.WOOD)
	for j in 5:
		var h := 0.172 + j * 0.546
		k.box(Vector3(-0.34, h, -3.49), Vector3(2.892, 0.089, 0.604), WOOD, Kit.WOOD)
		for i in 5:
			if j == 0 or (i == 3 and j == 2):
				continue
			Goods.bread(loaves, Vector3(-1.401 + i * 0.537, h + 0.044, -3.363), "loaf")
	stock = loaves.build(self)
	for x in [-2.343, -2.036, 1.296]:
		walls.lathe(Vector3(x, 0.891, -2.444), [Vector3(0, 0.123, 0.125), Vector3(0.326, 0.132, 0.137),
			Vector3(0.388, 0.085, 0.085)], 10, Color("#ce9861"), Kit.STONE)
		walls.oval(Vector3(x, 1.295, -2.44), Vector3(0.105, 0.038, 0.102), BEAM)


func _lamps(k: Kit) -> void:
	for p: Vector3 in [Vector3(-2.04, 2.99, -1.169), Vector3(1.03, 3.196, -2.426)]:
		k.box(p + Vector3.UP * 0.883, Vector3(0.035, 1.41, 0.036), METAL)
		k.lathe(p, [Vector3(0, 0.39, 0.39), Vector3(0.187, 0.177, 0.177), Vector3(0.211, 0.071, 0.071),
			Vector3(0.305, 0.063, 0.063)], 12, METAL, Kit.STONE)
		k.lathe(p, [Vector3(-0.023, 0.392, 0.392), Vector3(0.018, 0.391, 0.391)], 12, BRASS)
		k.oval(p - Vector3.UP * 0.023, Vector3(0.361, 0.05, 0.361), Color("#ffae47"), 12)
		k.lathe(p, [Vector3(-0.121, 0.043, 0.043), Vector3(-0.065, 0.099, 0.099)], 10, LIGHT, Kit.GLOW)
		var lamp := OmniLight3D.new()
		lamp.position = p - Vector3.UP * 0.23
		lamp.light_color = Color("#ffad53")
		lamp.light_energy = 0.69
		lamp.omni_range = 3.312
		add_child(lamp)
	var pot := Vector3(1.824, 2.945, -2.816)
	k.lathe(pot, [Vector3(0, 0.162, 0.162), Vector3(0.305, 0.242, 0.242)], 10, Color("#a14225"), Kit.STONE)
	for i in 7:
		var a := i * TAU / 7
		k.box(pot + Vector3(0.159 * cos(a), 0.849, 0.159 * sin(a)), Vector3(0.013, 1.279, 0.014), BEAM)
		for j in 6:
			var d := 0.134 + sqrt(float(j)) * 0.112
			k.oval(pot + Vector3(d * cos(a), 0.435 - 0.038 * j * j * (0.652 + 0.35 * sin(i)), d * sin(a)),
				Vector3(0.122, 0.119, 0.107), Color("#526320").lightened(_random.randf() * 0.177), 5)
