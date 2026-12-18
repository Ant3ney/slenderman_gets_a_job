extends SubViewport

const SKIN := Color("#eaab77")
const FLOUR := Color("#ffde9f")
const OAK := Color("#a96439")
const CLOTH := Color("#ffebcf")
const BLUE := Color("#4d669e")
const WOOD := preload("res://scripts/gameplay/tea/bench.gdshader")

var _arms: Array[Node3D] = []
var _dough: MeshInstance3D
var _tray := Node3D.new()
var _tag := Node3D.new()
var _towel := Node3D.new()
var _strikes := PackedFloat64Array([-1.0, -1.0, -1.0, -1.0])
var _slide_end := -1.0
var _cleaning := false
var _moving_until := -1.0


func _ready() -> void:
	size = Vector2i(480, 270)
	own_world_3d = true
	render_target_update_mode = SubViewport.UPDATE_ONCE
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.far = 12.0
	camera.size = 5.6
	camera.position = Vector3(0, 4.2, 3.8)
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("#e3d9ef")
	camera.environment.ambient_light_energy = 0.32
	add_child(camera)
	camera.look_at(Vector3(0, 0.18, 0))
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-57, -60, 0)
	sun.light_color = Color("#ffdeb1")
	sun.light_energy = 0.58
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 10.0
	sun.shadow_bias = 0.025
	sun.shadow_normal_bias = 0.4
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	add_child(sun)
	var table := _box(self, Vector3(0, -0.1, 0), Vector3(7, 0.2, 6), OAK)
	var grain := ShaderMaterial.new()
	grain.shader = WOOD
	table.material_override = grain
	_dough = _bun(self, Vector3(0, 0.05, 0.24), Vector3.ONE)
	_make_tray()
	_make_tag()
	add_child(_towel)
	_box(_towel, Vector3.ZERO, Vector3(1.6, 0.12, 1.0), CLOTH)
	for stripe in [-0.68, -0.54, 0.54, 0.68]:
		_box(_towel, Vector3(stripe, 0.062, 0), Vector3(0.07, 0.01, 1.0), Color("#a54433"))
	for side in [-1, 1]:
		_arms.append(_arm(side))
	reset()


func _box(parent: Node, at: Vector3, dimensions: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	return _part(parent, at, mesh, color)


func _bun(parent: Node, at: Vector3, dimensions: Vector3) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radial_segments = 10
	mesh.rings = 5
	var bun := _part(parent, at, mesh, FLOUR)
	bun.scale = dimensions
	return bun


func _part(parent: Node, at: Vector3, mesh: PrimitiveMesh, color: Color) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	var surface := StandardMaterial3D.new()
	surface.albedo_color = color
	surface.roughness = 1.0
	mesh.material = surface
	part.mesh = mesh
	part.position = at
	parent.add_child(part)
	return part


func _arm(side: int) -> Node3D:
	var arm := Node3D.new()
	add_child(arm)
	_box(arm, Vector3(0, 0, -1.62), Vector3(0.53, 0.52, 1.6), BLUE)
	_box(arm, Vector3(0, 0, -0.85), Vector3(0.59, 0.58, 0.27), Color("#c3c9df"))
	_box(arm, Vector3(0, 0, -0.46), Vector3(0.37, 0.36, 0.63), SKIN)
	_box(arm, Vector3.ZERO, Vector3(0.51, 0.32, 0.49), SKIN)
	for finger in 4:
		var knuckle := _box(arm, Vector3(0.123 * (finger - 1.5), -0.04, 0.28),
			Vector3(0.116, 0.25, 0.23), SKIN)
		knuckle.rotation.x = 0.4
	var thumb := _box(arm, Vector3(-side * 0.29, -0.05, 0.04), Vector3(0.16, 0.19, 0.34), SKIN)
	thumb.rotation.y = -side * 0.45
	return arm


func _make_tray() -> void:
	add_child(_tray)
	_box(_tray, Vector3.ZERO, Vector3(1.46, 0.09, 1.64), OAK.darkened(0.3))
	for side in [-1, 1]:
		_box(_tray, Vector3(0.7 * side, 0.1, 0), Vector3(0.08, 0.24, 1.64), OAK)
		_box(_tray, Vector3(0, 0.1, 0.79 * side), Vector3(1.46, 0.24, 0.08), OAK)
		for row in [-1, 1]:
			_bun(_tray, Vector3(side * 0.31, 0.09, row * 0.38), Vector3(0.61, 0.26, 0.64))


func _make_tag() -> void:
	add_child(_tag)
	_tag.rotation.y = 0.22
	_box(_tag, Vector3.ZERO, Vector3(1.1, 0.028, 1.45), CLOTH)
	for row in 4:
		_box(_tag, Vector3(0, 0.016, row * 0.19 - 0.42), Vector3(0.8, 0.005, 0.036), OAK)
	for side in [-1, 1]:
		var stroke := _box(
			_tag, Vector3(side * 0.1, 0.02, 0.4), Vector3(0.26, 0.01, 0.075), Color("#3c6337")
		)
		stroke.rotation.y = side * 0.6


func reset() -> void:
	_strikes.fill(-1.0)
	_slide_end = -1.0
	_moving_until = 0.0
	frame(0, false)


func strike(lane: int, time: float, end: float) -> void:
	_strikes[lane] = time
	if lane == 2:
		_slide_end = end
	_moving_until = maxf(_moving_until, maxf(time, end) + 0.35)


func _contact(elapsed: float) -> float:
	if GamePrefs.reduced_motion:
		return 0.65 if elapsed <= 0.18 else 0.0
	return smoothstep(0, 0.065, elapsed) * (1.0 - smoothstep(0.1, 0.34, elapsed))


func frame(time: float, cleaning: bool) -> void:
	if _moving_until < 0.0 and _cleaning == cleaning:
		return
	if time >= _moving_until:
		_moving_until = -1.0
	_cleaning = cleaning
	var press := _contact(time - _strikes[0])
	var fold := _contact(time - _strikes[1])
	var slide := _contact(time - _strikes[2])
	var check := _contact(time - _strikes[3])
	if _slide_end > _strikes[2] + 0.2:
		var release := smoothstep(_slide_end, _slide_end + 0.24, time)
		slide = smoothstep(_strikes[2], _slide_end, time) * (1.0 - release)
		if GamePrefs.reduced_motion:
			slide = 0.65 if time < _slide_end else 0.0
	_dough.visible = not cleaning
	_dough.scale = Vector3(
		1.79 + 0.3 * press - 0.32 * fold, 0.54 - 0.2 * press + 0.13 * fold, 1.33 + 0.22 * press
	)
	_towel.visible = cleaning
	_tray.visible = not cleaning
	_towel.position = Vector3(-1.1 * slide, 0.065, 0.22 - 0.24 * fold)
	_towel.scale.z = 1.0 - 0.43 * fold
	_tray.position = Vector3(-2.04, 0.055, 0.14 + slide * 0.93)
	_tag.position = Vector3(1.95, 0.02, 0.4 - check * 0.13)
	for index in 2:
		var side := index * 2 - 1
		var arm := _arms[index]
		var action := slide if index == 0 else check
		var height := 0.77 - 0.27 * press - 0.11 * fold
		if cleaning:
			height = 0.54 - 0.21 * maxf(fold, press)
		var ready := Vector3(side * (0.53 - 0.22 * fold), height, 0.1 + 0.14 * press - 0.16 * fold)
		var target := Vector3(-1.68, 0.47, _tray.position.z - 0.72)
		if cleaning:
			target = Vector3(-1.23, 0.31, _towel.position.z)
		if index == 1:
			target = Vector3(1.94, 0.24, 0.38)
		arm.position = ready.lerp(target, action)
		arm.rotation = Vector3(0.38, -side * (0.38 - 0.65 * action), side * fold * 0.52)
	render_target_update_mode = SubViewport.UPDATE_ONCE
