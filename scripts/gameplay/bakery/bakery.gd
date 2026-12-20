extends Node3D

const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Joinery := preload("res://scripts/gameplay/bakery/joinery.gd")
const Goods := preload("res://scripts/gameplay/bakery/goods.gd")

var camera := Camera3D.new()
var sun := DirectionalLight3D.new()
var fill := DirectionalLight3D.new()
var room := Joinery.new()
var bench := Node3D.new()
var dressing := Node3D.new()
var actors: Dictionary[String, Worker] = {}
var props: Dictionary[String, Node3D] = {}
var _time := -INF


func _init(moving_set := false) -> void:
	add_child(room)
	add_child(bench)
	add_child(dressing)
	room.furnish(bench, dressing, moving_set)
	add_child(camera)
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("#f9ab86")
	camera.near = 0.025
	camera.far = 110.0
	add_child(sun)
	sun.rotation_degrees = Vector3(-34, -69, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 16
	sun.shadow_bias = 0.05
	add_child(fill)
	fill.rotation_degrees = Vector3(-25, 43, 0)
	reset()


func screen(parent: Node) -> SubViewport:
	var view := SubViewport.new()
	view.size = Vector2i(1280, 720)
	view.own_world_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ONCE
	parent.add_child(view)
	view.add_child(self)
	var monitor := TextureRect.new()
	monitor.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	monitor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	monitor.size = view.size
	monitor.texture = view.get_texture()
	parent.add_child(monitor)
	return view


func reset() -> void:
	room.show()
	room.stock.show()
	bench.show()
	dressing.show()
	for player: Worker in actors.values():
		player.hide()
		player.seated = 0.0
	for item: Node3D in props.values():
		item.hide()
	sun.light_color = Color("#ffd699")
	sun.light_energy = 0.78
	fill.light_color = Color("#ffdbcb")
	fill.light_energy = 0.45
	camera.environment.ambient_light_color = Color("#cdc4ef")
	camera.environment.ambient_light_energy = 0.425


func aim(eye: Vector3, target: Vector3, fov := 36.0, roll := 0.0) -> void:
	camera.position = eye
	camera.basis = Basis.looking_at(target - eye, Vector3.UP).rotated((eye - target).normalized(), roll)
	camera.fov = fov


func actor(who: String) -> Worker:
	if not actors.has(who):
		var player := Worker.new(who)
		player.name = who
		add_child(player)
		actors[who] = player
	return actors[who]


func pose(who: String, x: float, z: float, action: String, t: float, yaw := 0.0,
		turn := 0.0, nod := 0.0, mouth := 0.0, strength := 1.0) -> Worker:
	if t != _time:
		room.firelight(t)
		_time = t
	var player := actor(who)
	player.act(Vector3(x, 0, z), action, t, yaw, turn, nod, mouth, strength)
	return player


func prop(id: String, kind: String, at: Vector3, angles := Vector3.ZERO, scale_factor := 1.0) -> Node3D:
	if not props.has(id):
		props[id] = Goods.make(self, kind)
	var item := props[id]
	item.position = at
	item.rotation_degrees = angles
	item.scale = Vector3.ONE * scale_factor
	item.show()
	return item
