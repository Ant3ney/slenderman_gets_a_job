extends Node3D

const MeshKit := preload("res://scripts/gameplay/passage/facets.gd")
const WOOD := MeshKit.WOOD
const STONE := MeshKit.STONE
const GLOW := MeshKit.GLOW
const OAK := Color("#895538")
const BEAM := Color("#482f29")
const IRON := Color("#332e38")
const SEAT := Vector3(-2.06, 0.46, 0)
const DOOR := Vector3(-2.5, 0, -2.42)

var door: Node3D
var spill := OmniLight3D.new()
var bakery := Node3D.new()
var neighbor := Node3D.new()
var env := Environment.new()
var sky := ProceduralSkyMaterial.new()
var moon := DirectionalLight3D.new()
var key := OmniLight3D.new()
var window := OmniLight3D.new()
var _random := RandomNumberGenerator.new()
var _set := MeshKit.new()
var _outdoors: ShaderMaterial


func _ready() -> void:
	_random.seed = 1830
	bakery.position.x = -2.5
	neighbor.position.x = 2.5
	add_child(bakery)
	add_child(neighbor)
	_bakery()
	var storefront := _set
	_set = MeshKit.new()
	_neighbor()
	_set.build(neighbor, -neighbor.position).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_set = MeshKit.new()
	_ground()
	_distance()
	_hedge()
	var yard := _set
	_set = storefront
	_ivy()
	_set.build(bakery, -bakery.position).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Only the actors, bench, lantern and door cast into the passage.
	var backdrop := yard.build(self)
	backdrop.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_outdoors = backdrop.get_active_material(0).duplicate()
	backdrop.material_override = _outdoors
	_set = MeshKit.new()
	_bench()
	_set.build(self)
	_set = MeshKit.new()
	_lantern()
	_set.build(bakery, -bakery.position)
	_set = null
	_lighting()


func sway(amount: float) -> void:
	_outdoors.set_shader_parameter(&"breeze", amount)


func open(amount: float) -> void:
	door.rotation.y = -amount * 1.52
	spill.light_energy = amount * 1.48


func _bakery() -> void:
	for row in 29:
		var y := 0.09 + row * 0.18
		for column in range(-16, 13):
			var z := (column + 0.5 * (row % 2)) * 0.48
			if absf(z - DOOR.z) < 0.73 and y < 2.87:
				continue
			var brick := Color("#8e5647").darkened(_random.randf_range(0.0, 0.32))
			var center := Vector3(-2.5 + _random.randf_range(-0.009, 0.009), y, z)
			_set.quad(center + Vector3(0, -0.084, -0.234), center + Vector3(0, 0.084, -0.234),
				center + Vector3(0, 0.084, 0.234), center + Vector3(0, -0.084, 0.234), brick, STONE)
	for z in [-5.89, 1.62]:
		_set.box(Vector3(-2.74, 3.0, z), Vector3(0.2, 6.0, 5.64 if z < 0 else 6.82), Color("#886861"), STONE)
	_set.box(Vector3(-2.74, 4.4, DOOR.z), Vector3(0.2, 3.1, 1.48), BEAM)
	for z in [-6.6, -3.19, -1.65, 1.51, 3.7]:
		_set.box(Vector3(-2.45, 2.6, z), Vector3(0.19, 5.2, 0.18), BEAM, WOOD)
		_set.box(Vector3(-2.42, 0.2, z), Vector3(0.25, 0.4, 0.24), Color("#695758"), STONE)
	for h in [3.0, 3.18, 4.75]:
		_set.box(Vector3(-2.43, h, 0), Vector3(0.28, 0.16, 14), BEAM, WOOD)
	for z in [-4.8, 2.60]:
		_window(z)
	_set.box(DOOR + Vector3(-1.55, 1.43, 0), Vector3(0.1, 2.9, 2.1), Color("#ffbd67"), GLOW)
	for side in [-1, 1]:
		_set.box(DOOR + Vector3(-0.76, 1.43, side * 0.72), Vector3(1.65, 2.9, 0.16), OAK, WOOD)
	_set.box(DOOR + Vector3(-0.68, -0.03, 0), Vector3(1.89, 0.09, 1.6), OAK, WOOD)
	_set.box(DOOR + Vector3(0.04, 2.82, 0), Vector3(0.23, 0.21, 1.61), OAK, WOOD)
	_set.box(DOOR + Vector3(-0.44, 3.57, 0), Vector3(1.15, 1.5, 1.76), BEAM)
	var leaf := MeshKit.new()
	for board in 8:
		leaf.box(Vector3(0, 1.39, 0.085 + 0.17 * board), Vector3(0.08, 2.78, 0.166),
			OAK.darkened(0.06 * (board % 3)), WOOD)
	for h in [0.36, 1.49, 2.49]:
		leaf.box(Vector3(0.07, h, 0.68), Vector3(0.08, 0.12, 1.34), BEAM, WOOD)
		for z in [0.1, 1.24]:
			leaf.oval(Vector3(0.115, h, z), Vector3.ONE * 0.023, IRON)
	leaf.box(Vector3(0.06, 1.18, 1.2), Vector3(0.06, 0.26, 0.1), IRON)
	leaf.oval(Vector3(0.14, 1.19, 1.2), Vector3.ONE * 0.062, Color("#cca267"))
	door = leaf.build(bakery, DOOR - bakery.position + Vector3(-0.02, 0, -0.68))


func _window(z: float) -> void:
	var center := Vector3(-2.43, 1.73, z)
	_set.box(center, Vector3(0.1, 1.83, 1.86), BEAM, WOOD)
	for column in 4:
		for row in 3:
			var warm := Color("#ffc576").lerp(Color("#ff9637"), 0.18 * row + 0.1 * column)
			_set.box(center + Vector3(0.07, 0.52 * (row - 1), 0.422 * (column - 1.5)),
				Vector3(0.045, 0.47, 0.373), warm, GLOW)
	for post in [-0.422, 0.0, 0.422]:
		_set.box(center + Vector3(0.106, 0, post), Vector3(0.059, 1.68, 0.049), BEAM, WOOD)
	for rail in [-0.26, 0.26]:
		_set.box(center + Vector3(0.107, rail, 0), Vector3(0.051, 0.05, 1.74), BEAM, WOOD)
	for h in [-0.88, 0.88]:
		_set.box(center + Vector3(0.09, h, 0), Vector3(0.28, 0.13, 2.0), OAK, WOOD)
	for side in [-1, 1]:
		_set.box(center + Vector3(0.09, 0, side * 0.89), Vector3(0.19, 1.76, 0.11), OAK, WOOD)


func _lantern() -> void:
	var p := Vector3(-2.01, 2.45, 0)
	_set.box(p + Vector3(-0.45, 0.18, 0), Vector3(0.12, 0.51, 0.21), IRON)
	_set.box(p + Vector3(-0.21, 0.38, 0), Vector3(0.54, 0.06, 0.06), IRON)
	_set.box(p + Vector3(-0.28, 0.24, 0), Vector3(0.4, 0.045, 0.05), IRON, STONE, Vector3(0, 0, 0.72))
	_set.lathe(p, [Vector3(0.16, 0.265, 0.265), Vector3(0.2, 0.265, 0.265),
		Vector3(0.3, 0.08, 0.08), Vector3(0.38, 0.045, 0.045)], 6, IRON)
	_set.lathe(p, [Vector3(-0.28, 0.045, 0.045), Vector3(-0.21, 0.18, 0.18),
		Vector3(-0.17, 0.18, 0.18)], 6, IRON)
	_set.lathe(p, [Vector3(-0.17, 0.12, 0.12), Vector3(0.16, 0.19, 0.19)], 6, Color("#ffdf8b"), GLOW)
	for i in 6:
		var a := (i + 0.5) * TAU / 6
		_set.box(p + Vector3(cos(a), 0, sin(a)) * 0.16, Vector3(0.025, 0.36, 0.025),
			IRON, MeshKit.PLAIN, Vector3(0, -a, -0.2))


func _neighbor() -> void:
	_set.box(Vector3(2.73, 2.66, -0.9), Vector3(0.36, 5.4, 14.8), Color("#956e79"), STONE)
	for level in [0.22, 2.92, 4.77]:
		_set.box(Vector3(2.47, level, -1), Vector3(0.22, 0.18, 14.4), BEAM, WOOD)
	for z in [-6.7, -3.35, 0.0, 3.35]:
		_set.box(Vector3(2.46, 2.4, z - 1.63), Vector3(0.21, 4.8, 0.18), BEAM, WOOD)
		_set.box(Vector3(2.47, 1.65, z), Vector3(0.16, 1.94, 1.81), BEAM, WOOD)
		_set.box(Vector3(2.34, 0.7, z), Vector3(0.44, 0.13, 2.0), Color("#756062"), STONE)
		for side in [-1, 1]:
			var center := Vector3(2.37, 1.65, z + 0.42 * side)
			for i in 5:
				_set.box(center + Vector3(0, 0, (i - 2) * 0.158), Vector3(0.09, 1.69, 0.148),
					Color("#69504b").darkened(0.07 * (i % 3)), WOOD)
			for h in [-0.6, 0.6]:
				_set.box(center + Vector3(-0.08, h, 0), Vector3(0.08, 0.1, 0.8), BEAM, WOOD)
			_set.box(center + Vector3(-0.08, 0, 0), Vector3(0.06, 1.34, 0.09),
				BEAM, WOOD, Vector3(side * 0.5, 0, 0))
	for row in 3:
		for column in 26:
			_set.box(Vector3(2.5, 0.086 + row * 0.172, -8 + column * 0.55 + row * 0.21),
				Vector3(0.2, 0.161, 0.534), Color("#805345").darkened(_random.randf() * 0.3), STONE)


func _bench() -> void:
	for z in [-1.22, 1.22]:
		for x in [-0.18, 0.18]:
			_set.box(SEAT + Vector3(x, -0.24, z), Vector3(0.105, 0.46, 0.135), BEAM, WOOD)
		_set.box(SEAT + Vector3(0, -0.101, z), Vector3(0.54, 0.09, 0.15), OAK, WOOD)
	for x in [-0.19, 0.0, 0.19]:
		_set.box(SEAT + Vector3(x, -0.038, 0), Vector3(0.181, 0.076, 2.96), OAK, WOOD)
	_set.box(SEAT + Vector3(0.2, -0.134, 0), Vector3(0.09, 0.14, 2.69), Color("#78422b"), WOOD)
	_set.box(SEAT + Vector3(0, -0.31, 0), Vector3(0.12, 0.1, 2.5), BEAM, WOOD)


func _ground() -> void:
	_set.box(Vector3(0, -0.068, -1), Vector3(5.3, 0.12, 15), Color("#675544"), STONE)
	for i in 6:
		var stone := Vector3(-1.28 + _random.randf_range(-0.12, 0.12), 0, -2.52 + i * 0.81)
		_set.lathe(stone, [Vector3(-0.03, 0.43, 0.34), Vector3(0.022, 0.39, 0.3)],
			7, Color("#968274").darkened(0.24 * _random.randf()), STONE, Vector3(0, i, 0))
	for i in 2300:
		var z := _random.randf_range(-8.3, 5.4)
		var x := _random.randf_range(-2.47, 2.44)
		var distance := absf(x - 0.36 * sin(z))
		var height := clampf((distance - 0.29) * 0.22, 0.0, 0.38)
		if x < -0.7 and z > -2.99 and z < 1.65:
			height *= 0.25 if x < -1.73 else 0.42
		var base := Vector3(x, 0, z)
		if height < 0.03:
			if i % 4 == 0:
				_set.box(base, Vector3(0.07, 0.014, 0.043), Color("#91806d"), STONE, Vector3(0, i, 0))
			continue
		var green := Color("#486347").lerp(Color("#99a551"), _random.randf())
		_set.triangle(base + Vector3(-0.19, 0, -0.15), base + Vector3(-0.08, 0.01, 0.21),
			base + Vector3(0.21, 0.003, -0.01), green.darkened(0.41), STONE)
		for j in 5:
			var angle := i + j * 1.28
			var reach := Vector3(cos(angle), 0, sin(angle))
			var root := base + reach * 0.06
			var edge := reach.cross(Vector3.UP) * _random.randf_range(0.014, 0.047)
			var tip := root + (Vector3.UP + reach * 0.51) * height * _random.randf_range(0.35, 1.14)
			_set.triangle(root - edge, root + edge, tip, green.darkened(j * 0.065), MeshKit.GRASS)


func _ivy() -> void:
	for z in [-5.4, -4.9, -3.49, -1.52, 1.32, 1.58, 1.84, 2.97, 3.34]:
		var count := _random.randi_range(5, 16)
		for i in count:
			var tip := Vector3(-2.215 + _random.randf_range(-0.035, 0.035),
				3.24 - i * 0.069, z + sin(i * 0.82 + z) * 0.061)
			var leaf := Color("#697633").darkened(_random.randf() * 0.48)
			var s := 1.0 if i % 2 == 0 else -1.0
			var base := tip + Vector3(0, 0.158, 0.073 * s)
			var middle := tip.lerp(base, 0.5) + Vector3(0.03, 0, 0)
			for side in [-1, 1]:
				var corner := middle + Vector3(-0.046, 0.022, side * 0.079)
				_set.triangle(tip, corner, base, leaf)


func _hedge() -> void:
	for i in 54:
		var x := _random.randf_range(-3.4, 3.4)
		var height := _random.randf_range(0.18, 0.42) + 0.19 * absf(x)
		var shrub := Color("#405536").darkened(_random.randf_range(0.14, 0.54))
		_set.oval(Vector3(x, 0, -8.65 + _random.randf()), Vector3(0.57, height, 0.56), shrub, 6)


func _distance() -> void:
	for i in 13:
		var x := -11.0 + i * 1.89
		var h := _random.randf_range(0.92, 2.0)
		var wall := Color("#283056").lerp(Color("#49467a"), _random.randf())
		_set.box(Vector3(x, 0, -12), Vector3(1.91, 2 * h, 3), wall, GLOW)
		_set.triangle(Vector3(x - 1, h, -10.4), Vector3(x + 1, h, -10.4),
			Vector3(x, h + 0.7, -10.4), wall, GLOW)
		_set.box(Vector3(x + 0.48, h + 0.32, -10.58), Vector3(0.23, 1.0, 0.22), wall, GLOW)
		for floor_height in [0.56, 1.02]:
			for offset in [-0.51, -0.33, 0.37, 0.55]:
				if floor_height + 0.28 < h:
					var pane := wall.lightened(0.07) if i % 3 == 1 else wall.darkened(0.3)
					_set.box(Vector3(x + offset, floor_height, -10.46), Vector3(0.13, 0.21, 0.01), pane, GLOW)
	for i in 165:
		var p := Vector3(_random.randf_range(-16, 10), _random.randf_range(1.6, 15), -22)
		_set.triangle(p + Vector3.LEFT * 0.018, p + Vector3.RIGHT * 0.018,
			p + Vector3.UP * 0.043, Color("#c4ceeb"), GLOW)
	for i in 28:
		var p := Vector3(_random.randf_range(0.35, 4.8), _random.randf_range(2.8, 5.0), -8.9)
		_set.oval(p, Vector3(1.01, 0.81, 0.76), Color("#233347").lightened(_random.randf() * 0.13), 6)
	_set.box(Vector3(1.56, 1.8, -8.93), Vector3(0.26, 3.6, 0.26), BEAM, WOOD)
	for side in [-1, 1]:
		_set.box(Vector3(1.56 + 0.46 * side, 2.05, -8.92), Vector3(0.13, 1.58, 0.14),
			BEAM, WOOD, Vector3(0, 0, -side * 0.77))


func _lighting() -> void:
	var world := WorldEnvironment.new()
	world.environment = env
	env.background_mode = Environment.BG_SKY
	env.sky = Sky.new()
	sky.ground_bottom_color = Color("#333563")
	sky.sky_curve = 0.24
	sky.sun_angle_max = 0.0
	env.sky.sky_material = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#bcbde9")
	add_child(world)
	moon.rotation_degrees = Vector3(-49, 155, 0)
	add_child(moon)
	key.position = Vector3(-1.49, 2.66, 0.12) - bakery.position
	key.light_color = Color("#ffbf75")
	key.omni_range = 5.3
	key.omni_attenuation = 1.28
	key.shadow_enabled = true
	key.shadow_bias = 0.035
	key.shadow_normal_bias = 0.44
	bakery.add_child(key)
	window.position = Vector3(-1.96, 1.7, 2.38) - bakery.position
	window.light_color = Color("#ffb768")
	window.omni_range = 3.5
	bakery.add_child(window)
	spill.position = DOOR + Vector3(0.28, 1.3, 0)
	spill.light_color = Color("#ffb956")
	spill.omni_range = 3.7
	add_child(spill)
	open(0.0)
	light(0, 0, 0)


func light(shadow: float, sunrise: float, wings: float) -> void:
	bakery.rotation.z = wings
	neighbor.rotation.z = -wings
	key.light_energy = 1.42 - 1.22 * shadow + sunrise
	window.light_energy = 1.25 - shadow
	env.ambient_light_energy = 0.50 - 0.37 * shadow + 0.12 * sunrise
	moon.light_color = Color("#94b6ff").lerp(Color("#ffe2b8"), sunrise)
	moon.light_energy = 0.48 + sunrise * 0.88 - shadow * 0.29
	sky.sky_top_color = Color("#111539").lerp(Color("#9082cc"), sunrise)
	sky.sky_horizon_color = Color("#6773b7").darkened(0.71 * shadow).lerp(Color("#ffbc85"), sunrise)
	sky.ground_horizon_color = sky.sky_horizon_color
