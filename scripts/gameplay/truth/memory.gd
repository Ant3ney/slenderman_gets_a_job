extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Goods := preload("res://scripts/gameplay/bakery/goods.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
var alley := preload("res://scripts/gameplay/night/staging.gd").new()
var room := Node3D.new()
var camera := Camera3D.new()
var sunset := DirectionalLight3D.new()
var panes := OmniLight3D.new()
var other := Node3D.new()


func build() -> void:
	add_child(alley)
	alley.build()
	add_child(room)
	for node: Node3D in [camera, sunset, panes, other]:
		room.add_child(node)
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("#a8afd7")
	camera.environment.ambient_light_energy = 0.27
	sunset.rotation_degrees = Vector3(-29, 147, 0)
	panes.position = Vector3(0.65, 1.69, -1.23)
	panes.omni_range = 3.46
	var k := Kit.new()
	var oak := Color("#703c28")
	var trim := Color("#ad7645")
	k.box(Vector3(0, 1, -1.96), Vector3(11, 6, 0.1), Color("#976653"), Kit.STONE)
	for i in 22:
		k.box(Vector3(i * 0.37 - 4, 0, 0), Vector3(0.36, 0.06, 5), oak, Kit.WOOD)
		k.box(Vector3(i * 0.37 - 4, 0.38, -1.86), Vector3(0.36, 0.72, 0.09), oak, Kit.WOOD)
	for x in 4:
		for y in 4:
			var glass := Color("#ecb97e").lerp(Color("#8994c5"), y / 3.0)
			k.box(Vector3(0.13 + x * 0.41, 1.41 + y * 0.44, -1.84), Vector3(0.37, 0.4, 0.04), glass, Kit.STONE)
	for side: float in [-1.0, 1.0]:
		k.box(Vector3(0.74 + side * 0.86, 1.99, -1.81), Vector3(0.12, 2.04, 0.23), trim, Kit.WOOD)
		for j in 5:
			var pleat := 1.32 + j * 0.15
			k.box(Vector3(0.75 + side * pleat, 1.88, -1.52 + 0.05 * (j % 2)),
				Vector3(0.21, 2.62, 0.11), Color("#984736"), Kit.CLOTH, Vector3(0, 0.31 * (j % 2), 0.06 * side))
	k.box(Vector3(0.75, 1.08, -1.65), Vector3(2.18, 0.13, 0.54), trim, Kit.WOOD)
	for j in 6:
		k.box(Vector3(0.65, 0.93, -0.71 + 0.22 * j), Vector3(2.46, 0.1, 0.216), trim, Kit.WOOD)
	for side: float in [-1.0, 1.0]:
		var x := 0.65 + side * 0.61
		for d: float in [-1.0, 1.0]:
			k.box(Vector3(0.65 + side, 0.46, 0.48 * d - 0.16), Vector3(0.16, 0.9, 0.16), oak, Kit.WOOD)
			k.box(Vector3(x + 0.31 * d, 0.84, -1.16), Vector3(0.062, 1.62, 0.072), oak, Kit.WOOD)
		k.box(Vector3(x, 1.51, -1.16), Vector3(0.62, 0.17, 0.07), oak, Kit.WOOD)
		for j in 4:
			k.box(Vector3(x + j * 0.13 - 0.19, 1.02, -1.16), Vector3(0.046, 0.86, 0.04), trim, Kit.WOOD)
		var setting := room if side < 0 else other
		Goods.make(setting, "spare").position = Vector3(x, 0.98, -0.32)
		Goods.make(setting, "mug").position = Vector3(x + side * 0.29, 0.98, -0.49)
	k.build(room)


func play(c: Dictionary, p: float) -> void:
	alley.visible = c.line >= 24
	room.visible = not alley.visible
	if alley.visible:
		alley.camera.make_current()
		alley.show_cue(-5 if c.line < 28 else -9, p, c.time, 0)
		alley.camera.rotate_y(0.18)
		return
	camera.make_current()
	var q: float = c.line + c.phase
	var warmth := smoothstep(3.74, 4.27, q) - smoothstep(6.86, 7.68, q)
	other.visible = c.line < 8
	sunset.light_energy = 0.26 + warmth * 0.72
	sunset.light_color = Color("#8fa4ee").lerp(Color("#ffbf7b"), warmth)
	panes.light_color = Color("#818be3").lerp(Color("#ffbc71"), warmth)
	panes.light_energy = 0.52 + 2.24 * warmth
	Lens.aim(camera, Vector3(1.04 - 0.44 * p, 1.97, 3.31), Vector3(-0.22, 1.16, -0.24), 37)
