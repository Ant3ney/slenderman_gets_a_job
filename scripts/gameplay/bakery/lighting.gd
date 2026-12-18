extends RefCounted

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
var shop: Shop
var _glass := ShaderMaterial.new()
var _rim := DirectionalLight3D.new()
var _lamp := OmniLight3D.new()


func _init(bakery: Shop) -> void:
	shop = bakery
	var screen := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	screen.mesh = quad
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position.z = -1.0
	_glass.shader = preload("res://scripts/gameplay/bakery/sunrise.gdshader")
	_glass.render_priority = -100
	screen.material_override = _glass
	shop.camera.add_child(screen)
	shop.add_child(_rim)
	_rim.rotation_degrees = Vector3(-21, 128, 0)
	shop.add_child(_lamp)
	_lamp.omni_range = 5.4


func light(shot: String, t: float, beat: float, chorus: bool, focus := 0.0) -> void:
	var forest := shot in ["s06", "s07", "s08"]
	var outside := not shop.room.visible
	var quiet := shot.begins_with("r12-")
	var evening := shot in ["r13", "r14", "r14a", "r14b", "r15"]
	var solo := shot == "solo"
	var dawn := 1.0
	if shot in ["s02", "s03", "s10", "s11", "rt02", "rt03", "rt04"]:
		dawn = 0.15
	elif shot == "s04":
		dawn = 0.15 + 0.85 * smoothstep(0.0, 7.8, t)
	var blaze := 0.0
	if chorus and not quiet:
		var strength := 0.22 if shot in ["s27", "s27a", "s28", "s28a", "r14b"] else 0.12
		blaze = 0.4 + strength * cos(beat * PI)
		if shot in ["s28a", "r14b"]:
			blaze = 0.92
	if quiet:
		blaze = 1.21
	var key := shop.camera.environment
	_rim.light_color = Color("#ffbb64")
	_rim.light_energy = 0.39 + blaze * 0.39
	_rim.rotation_degrees.y = -128 if quiet else 128
	_lamp.light_color = Color("#ffd398")
	_lamp.position = Vector3(-0.83, 2.87, 1.43)
	_lamp.light_energy = 0.45 + 0.33 * (1.0 - dawn)
	if outside:
		_lamp.light_energy = 0.0
		_rim.light_color = Color("#adcfff") if forest else Color("#ffc28c")
		_rim.light_energy = 0.95
		if forest:
			shop.fill.light_energy = 0.62
			key.background_color = Color("#9e9cc8")
		elif shot in ["s01", "s09"]:
			shop.sun.light_energy = 0.51
			shop.fill.light_color = Color("#9191dd")
			key.ambient_light_energy = 0.32
	elif solo:
		_rim.light_color = Color("#ffb15b")
		_rim.light_energy = 1.24
		_lamp.position = Vector3(0.32, 2.16, 1.31)
		_lamp.light_energy = 0.9
		key.ambient_light_energy = 0.25
	else:
		shop.sun.light_color = Color("#a6b9f7").lerp(shop.sun.light_color, dawn)
		shop.sun.light_energy *= (0.35 + dawn * 0.3)
		shop.fill.light_energy = 0.22
		shop.fill.light_color = Color("#cbc7fb")
		key.ambient_light_color = Color("#c3b5ee")
		key.ambient_light_energy = 0.24 + 0.11 * dawn
		if evening:
			_lamp.light_color = Color("#ffb66f")
			key.ambient_light_energy = 0.23
		elif quiet:
			shop.sun.light_energy = 0.63
			_rim.light_energy = 1.17
			_lamp.light_energy = 0.31
			key.ambient_light_energy = 0.24
	var goal := Vector3(0, 1.44, 0.23)
	var depth := 1.68
	if outside:
		depth = 5.6
	elif shot in ["s19", "s20", "s22", "s26"]:
		goal = Vector3(0, 1.0, 0.75)
		depth = 0.57
	elif solo:
		goal = shop.actor("eli").head.to_global(Vector3(0, 0.19, 0.18))
		depth = 0.3
	elif quiet or shot in ["s02", "s03", "s10", "s21", "s23", "rt03", "rt08", "r15"]:
		depth = 0.72
	if focus > 0:
		depth = lerpf(0.46, 1.68, smoothstep(3.0, 6.0, focus))
	else:
		focus = -shop.camera.to_local(goal).z
	_glass.set_shader_parameter(&"focus", focus)
	_glass.set_shader_parameter(&"depth", depth)
	_glass.set_shader_parameter(&"time", t)
	_glass.set_shader_parameter(&"winter", float(forest))
	_glass.set_shader_parameter(&"dusk", float(evening))
	_glass.set_shader_parameter(&"sunshine", 0.0 if outside or solo else dawn * (0.58 + blaze))
