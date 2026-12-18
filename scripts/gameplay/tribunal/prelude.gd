extends Node3D

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Street := preload("res://scripts/gameplay/bakery/street.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Ruins := preload("res://scripts/gameplay/tribunal/ruins.gd")
const BAKERY := ["r15", "window", "s15", "s22"]

var shop := Shop.new()
var _shopfront := Street.new(false)
var _ruins := Ruins.new()
var _street := Node3D.new()


func _init() -> void:
	add_child(shop)
	shop.camera.current = false
	add_child(_street)
	_street.add_child(_shopfront)
	_shopfront.position = Vector3(2.39, -0.146, 6.53)
	_shopfront.scale = Vector3(1.48, 1.36, 1.0)
	_awning()
	add_child(_ruins)


func frame(camera: Camera3D, shot: String, t: float, u: float) -> void:
	shop.visible = shot in BAKERY
	_street.visible = shot == "window"
	_ruins.visible = not shop.visible
	if not shop.visible:
		_ruins.frame(camera, shot, t, u)
		return
	shop.reset()
	shop.camera.environment.ambient_light_energy = 0.46
	camera.environment = shop.camera.environment
	if shot in ["r15", "window"]:
		_tea(t, u, shot == "window")
	else:
		_gift(t, u, shot == "s15")
	camera.transform = shop.camera.transform
	camera.fov = shop.camera.fov


func _tea(t: float, u: float, outside: bool) -> void:
	var tap := 0.5 + 0.5 * sin(t * 3.15)
	var joke := 0.5 + 0.5 * sin(t * 2.1)
	var lean := smoothstep(0.37, 0.82, joke)
	shop.room.stock.hide()
	shop.dressing.hide()
	shop.pose("ruth", -2.41, -1.12, "pour", t, 21, 12, 14, 0.33 * tap)
	shop.pose("nora", -2.351, -2.91, "cup", t, 31, 16, 1)
	shop.pose("tomas", 0.177, -1.98, "laugh", t, -11, -6, 6, tap)
	shop.pose("ben", 2.145, -1.66, "drink", t, -14, -21, 6, 0, joke)
	shop.pose("june", 2.46, -0.591, "cup", t, -34, -17, 3, 0.3 * tap)
	var lead := shop.pose("slender", -0.86, 0.01, "talk", t, 14, 29, 17 + 8 * tap)
	lead.hands(Vector3(-0.198, 1.01, 0.497), Vector3(0.462 + 0.062 * tap, 1.606 + joke * 0.107, 0.327))
	var eli := shop.pose("eli", 0.929, 0.022, "cup", t, -18, -21, -19 + tap * 8, 0.62 * absf(sin(t * 11)) * lean)
	eli.hands(Vector3(-0.188, 1.124 + lean * 0.181, 0.441), Vector3(0.274, 0.994, 0.447))
	eli.mug.position = Vector3(-0.068, 1.113 + lean * 0.181, 0.445)
	shop.prop("bowl", "bowl", Vector3(-2.183, 0.91, 0.48))
	shop.prop("towel", "towel", Vector3(-1.703, 0.91, 1.09))
	shop.prop("shared", "spare", Vector3(0, 0.91, 0.83))
	shop.prop("pot", "kettle", Vector3(-1.293, 0.91, 0.754))
	shop.prop("untouched", "mug", Vector3(1.863, 0.91, 0.636))
	var start := Vector3(0, 1.794, 5.11)
	var focus := Vector3(0, 1.456, 0)
	if outside:
		_shopfront.door.rotation.y = -0.62
		_shopfront.spill.light_energy = 1.4
		shop.sun.light_energy = 1.1
		shop.aim(start.lerp(Vector3(0.88, 1.917, 12.61), u), focus.lerp(Vector3(0.48, 1.996, 6.0), u), 33.0 + u * 5)
	else:
		shop.aim(Vector3(-0.118, 1.922, 5.61).lerp(start, u), focus, 33)


func _gift(t: float, u: float, tray: bool) -> void:
	var handover := 0.24 * u - 0.12
	var x := 0.047 + handover
	var y := 1.209 + 0.078 * sin(PI * u)
	var p := Vector3(x, y, 0.517)
	shop.pose("ruth", -3.11, -1.632, "present", t, 22)
	shop.pose("nora", -2.02, -2.6, "cheer", t, 18)
	shop.pose("tomas", 0.112, -2.79, "cheer", t, -3)
	shop.pose("ben", 2.22, -2.44, "sweep", t, -26)
	shop.pose("june", 3.091, -1.637, "hold", t, -35)
	var a := shop.pose("slender", -0.848, 0.024, "hold", t, 41, 9, 22)
	var b := shop.pose("eli", 0.91, 0.029, "hold", t, -45, -14, 9)
	var dx := 0.407 if tray else 0.129
	var dz := 0.119 if tray else 0.067
	var grip := p + Vector3.DOWN * 0.018
	a.hands(a.to_local(grip + Vector3(-dx, 0, dz)), a.to_local(grip + Vector3(-dx, 0, -dz)))
	b.hands(b.to_local(grip + Vector3(dx, 0, -dz)), b.to_local(grip + Vector3(dx, 0, dz)))
	if tray:
		shop.prop("dozen", "dozen", p)
		shop.aim(Vector3(-0.11, 1.92, 5.609 - 0.475 * u), Vector3(0, 1.423, 0), 34)
	else:
		shop.prop("bread", "spare", p)
		shop.prop("waiting", "dozen", Vector3(-0.421, 0.91, 0.561))
		shop.prop("order", "bag", Vector3(1.101, 0.91, 0.623))
		shop.aim(Vector3(-0.21 + 0.642 * u, 1.626, 2.408), Vector3(0.284, 1.413, 0.313), 31.5)


func _awning() -> void:
	var pane := MeshInstance3D.new()
	var glass := QuadMesh.new()
	glass.size = Vector2(5.82, 2.779)
	pane.mesh = glass
	pane.position = Vector3(-0.083, 2.343, 6.065)
	var reflection := ShaderMaterial.new()
	reflection.shader = preload("res://scripts/gameplay/tribunal/glass.gdshader")
	pane.material_override = reflection
	pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_street.add_child(pane)
	var k := Kit.new()
	for i in 13:
		var x := -3.12 + 0.51 * i
		var stripe := Color("#c45247") if i % 2 else Color("#fbdbac")
		k.box(Vector3(x, 4.049, 6.347), Vector3(0.509, 0.081, 1.419), stripe, Kit.CLOTH, Vector3(0.507, 0, 0))
		k.oval(Vector3(x, 3.704, 6.962), Vector3(0.256, 0.173, 0.052), stripe)
	k.box(Vector3(0, 0.776, 6.266), Vector3(1.446, 0.29, 0.416), Color("#8d4b31"), Kit.WOOD)
	for i in 18:
		var p := Vector3(-0.731 + i * 0.089, 1 + 0.049 * sin(i * 4.31), 6.344)
		k.oval(p, Vector3(0.124, 0.103, 0.142), Color("#697436"), 5)
		k.oval(p + Vector3(0, 0.1, 0.062), Vector3(0.065, 0.06, 0.058), Color("#ffbf50") if i % 2 else Color("#ffead2"), 6)
	k.build(_street)
