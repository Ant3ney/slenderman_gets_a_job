extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Beam := preload("res://scripts/gameplay/tribunal/beam.gdshader")
const TEAL := Color("#456367")
const GOLD := Color("#ce8c3e")
const OXIDE := Color("#934234")
const BLACK := Color("#161421")
const STEEL := Color("#595262")
const CLOTH := Color("#771f2b")
const LIME := Color("#cfa789")
const BLUE := Color("#709cca")

var _street := Node3D.new()
var _party := Node3D.new()
var _service := Node3D.new()
var _bulb := OmniLight3D.new()
var _curtain: Node3D
var _balloon: Node3D
var _sun := DirectionalLight3D.new()
var _env := Environment.new()
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	_rng.seed = 1739
	for room: Node3D in [_street, _party, _service]:
		add_child(room)
	add_child(_sun)
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 26.0
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_env.background_mode = Environment.BG_COLOR
	_env.ambient_light_color = Color("#a0a2db")
	_facades()
	_party_room()
	_repair_bench()


func frame(camera: Camera3D, shot: String, t: float, u: float) -> void:
	camera.environment = _env
	_street.visible = shot in ["pizza", "street"]
	_party.visible = shot == "dining"
	_service.visible = shot == "monitors"
	var dusk := u if shot == "street" else 1.0
	_env.ambient_light_energy = lerpf(0.47, 0.135, dusk) if _street.visible else 0.093
	_env.background_color = Color("#efaf9d").lerp(Color("#36305b"), dusk) if _street.visible else BLACK
	_sun.rotation_degrees = Vector3(-27, -58, 0)
	_sun.light_color = Color("#ffb47b") if _street.visible else Color("#8cbcfb")
	_sun.light_energy = 0.21
	_bulb.light_energy = 0.0
	match shot:
		"street":
			var eye := Vector3(-11.008, 1.368, 5.737).lerp(Vector3(0.39, 1.071, 10.26), u)
			var aim := Vector3(-18.096, 1.86, 0.51).lerp(Vector3(0.0, 2.64, 0), u)
			_sun.light_energy = lerpf(1.08, 0.28, u)
			_view(camera, eye, aim, 46.0 - u * 13)
		"pizza":
			_bulb.light_energy = 0.37 + 1.84 * exp(-pow((u - 0.334) * 19.0, 2))
			_sun.light_energy = lerpf(0.28, 0.11, u)
			_view(camera, Vector3(0.39 - u * 0.247, 1.071 + u * 0.428, 10.26 - 9.83 * pow(u, 1.87)),
				Vector3(0.0, 2.64 - 1.166 * pow(u, 1.87), 0), 33.0 + 4.9 * u)
		"dining":
			_balloon.rotation.z = sin(t * 1.7) * 0.127
			_sun.rotation_degrees = Vector3(-24, -74, 0)
			_view(camera, Vector3(0.564 - 1.076 * u, 1.269, 5.006 - u * 4.431),
				Vector3(-0.334 + u * 0.8, 1.695, -5.32), 50 - 4 * u)
		"monitors":
			_sun.light_energy = 0.18
			_curtain.position.x = 2.601 - 1.008 * smoothstep(0.73, 1.0, u)
			_view(camera, Vector3(-1.449 + 3.653 * pow(u, 1.537), 1.356 + 0.185 * u, 2.637 - 0.87 * u),
				Vector3(-0.23 + 3.044 * u * u, 1.31 + u * 0.113, -0.38), 44.0)


func _view(camera: Camera3D, at: Vector3, focus: Vector3, fov: float) -> void:
	camera.position = at
	camera.basis = Basis.looking_at(focus - at)
	camera.fov = fov


func _light(room: Node3D, p: Vector3, color: Color, radius: float, power: float) -> void:
	var lamp := OmniLight3D.new()
	room.add_child(lamp)
	lamp.light_color = color
	lamp.light_energy = power
	lamp.omni_range = radius
	lamp.position = p


func _facades() -> void:
	var k := Kit.new()
	k.box(Vector3(-6, -0.22, 4), Vector3(65, 0.182, 19), STEEL, Kit.STONE)
	for i in range(-34, 11):
		k.box(Vector3(i, -0.085, 1.262), Vector3(0.992, 0.16, 2.519),
			Color("#89777a").darkened(_rng.randf() * 0.21), Kit.STONE)
	for i in 123:
		var p := Vector3(_rng.randf_range(-27, 5), -0.016, _rng.randf_range(0, 8))
		if p.z > 2.59:
			p.y = -0.123
		k.box(p, Vector3(0.145, 0.013, 0.094), LIME.darkened(0.334 * (i % 3)),
			Kit.CLOTH, Vector3(0, i * 2.42, 0))
	for i in range(-6, 3):
		if i == 0:
			continue
		var x := (i * 4.75) + signi(i) * 1.548
		var h := _rng.randf_range(5.411, 7.721)
		var tint: Color = [STEEL, OXIDE, LIME, TEAL][absi(i) % 4]
		k.box(Vector3(x, h * 0.5, -2.078), Vector3(4.754, h, 4.026), tint, Kit.STONE)
		for y in [0.136, 3.24, h]:
			k.box(Vector3(x, y, 0), Vector3(4.784, 0.186, 0.357), tint.lightened(0.163), Kit.STONE)
		for j in 3:
			for row in 2:
				var window := Vector3(x + (j - 1) * 1.356, 1.511 + row * 3.228, 0)
				var glass := Color("#d98842").darkened(0.22 * row + 0.06 * j) if i < -1 else BLACK
				k.box(window, Vector3(1.244, 2.148, 0.158), tint.darkened(0.49), Kit.WOOD)
				k.box(window + Vector3.BACK * 0.083, Vector3(1.035, 1.886, 0.012), glass, Kit.GLOW)
				k.box(window + Vector3.BACK * 0.098, Vector3(0.06, 1.93, 0.04), tint.darkened(0.55))
				k.box(window + Vector3(0, 0.337, 0.098), Vector3(1.158, 0.061, 0.042), tint.darkened(0.55))
		if i < -1:
			_canopy(k, Vector3(x, 2.898, 0.601), 12, 0.375)
		for j in 3:
			var planter := Vector3(x + 1.314 * (j - 1), 3.678, 0.22)
			k.box(planter, Vector3(0.843, 0.19, 0.422), OXIDE, Kit.WOOD)
			for n in 7:
				var pos := planter + Vector3(n * 0.104 - 0.318, 0.132 + 0.05 * sin(n * 4), 0.089)
				k.oval(pos, Vector3(0.123, 0.126, 0.138), TEAL.darkened(0.195), 5)
				k.oval(pos + Vector3(0, 0.1, 0.05), Vector3.ONE * 0.056, GOLD if n % 2 else CLOTH, 5)
		k.box(Vector3(x, 1.242, 0.175), Vector3(1.24, 2.487, 0.126), tint.darkened(0.597), Kit.WOOD)
		k.box(Vector3(x, 1.672, 0.247), Vector3(0.925, 1.216, 0.024), BLACK if i >= -1 else GOLD, Kit.STONE)
		k.oval(Vector3(x + 0.506, 1.12, 0.286), Vector3.ONE * 0.056, GOLD, 6)
	for x in [-19.34, -12.97, -6.14, 5.394]:
		var pole := Vector3(x, 0, 2.171)
		k.rod(pole + Vector3(-2.74, 0.0, 2.891), pole + Vector3(-2.74, 5.669, 2.891), 0.163, BLACK, 0.109)
		k.rod(pole, pole + Vector3.UP * 3.721, 0.082, BLACK, 0.042)
		k.rod(pole, pole + Vector3.UP * 0.453, 0.173, STEEL, 0.144)
		k.lathe(pole, [Vector3(3.5, 0.184, 0.184), Vector3(4.014, 0.258, 0.258)], 6, LIME, Kit.GLOW)
		k.lathe(pole, [Vector3(4.012, 0.327, 0.327), Vector3(4.286, 0.036, 0.036)], 6, BLACK)
		for i in 11:
			k.oval(pole + Vector3(-2.74 + 1.63 * sin(i * 7), 5.669 + 0.83 * cos(i * 3), 2.891 + sin(i)),
				Vector3(1.213, 0.75, 0.863), Color("#87612e").lightened((i % 4) * 0.039), 5)
	_marquee(k)
	k.build(_street)
	_bulb.position = Vector3(1.846, 3.65, 0.868)
	_bulb.light_color = Color("#ff9e31")
	_bulb.omni_range = 2.137
	_street.add_child(_bulb)


func _canopy(k: Kit, p: Vector3, stripes: int, width: float) -> void:
	for i in stripes:
		var tint := OXIDE if i % 2 else LIME
		var x := width * (i - 0.5 * (stripes - 1))
		k.box(p + Vector3(x, 0, 0), Vector3(width, 0.056, 1.417), tint, Kit.CLOTH, Vector3(0.429, 0, 0))
		k.box(p + Vector3(x, -0.371, 0.642), Vector3(width, 0.173, 0.046), tint, Kit.CLOTH)


func _marquee(k: Kit) -> void:
	k.box(Vector3(0, 2.551, -0.28), Vector3(7.994, 5.12, 0.416), TEAL, Kit.STONE)
	for i in 29:
		for j in 3:
			var c := BLACK if (i + j) % 2 else LIME.darkened(0.326)
			k.box(Vector3(-3.793 + i * 0.27, 0.19 + j * 0.245, -0.031), Vector3(0.266, 0.244, 0.137), c, Kit.STONE)
	for s in [-1.0, 1.0]:
		k.box(Vector3(s * 2.287, 1.638, 0), Vector3(2.334, 1.882, 0.151), BLACK, Kit.WOOD)
		k.box(Vector3(s * 2.26, 1.633, 0.087), Vector3(2.019, 1.654, 0.026), Color("#312738"), Kit.STONE)
		k.box(Vector3(s * 0.513, 1.29, 0), Vector3(1.019, 2.595, 0.196), Color("#30202a"), Kit.WOOD)
		k.box(Vector3(s * 0.522, 1.513, 0.107), Vector3(0.81, 1.602, 0.019), BLACK)
		k.box(Vector3(s * 0.126, 1.051, 0.196), Vector3(0.062, 0.454, 0.139), STEEL)
		k.box(Vector3(s * 3.761, 2.638, 0.051), Vector3(0.41, 5.292, 0.373), OXIDE, Kit.STONE)
		for j in 14:
			var x := 1.269 + j * 0.15
			k.box(Vector3(x * s, 2.254 + 0.092 * sin(j), 0.113), Vector3(0.139, 0.371, 0.016), CLOTH.darkened(0.49), Kit.CLOTH)
			k.box(Vector3(x * s, 3.785 + 0.441 * cos(j * 6.48), -0.047), Vector3(0.2, 0.114, 0.097), LIME.darkened(0.36), Kit.STONE)
	_canopy(k, Vector3(0, 2.937, 0.573), 20, 0.36)
	k.box(Vector3(0, 4.006, 0.184), Vector3(4.843, 1.401, 0.342), GOLD.darkened(0.3), Kit.STONE)
	k.box(Vector3(0, 4.006, 0.378), Vector3(4.631, 1.209, 0.099), OXIDE.darkened(0.242), Kit.STONE)
	for s in [-1.0, 1.0]:
		k.star(Vector3(1.427 * s, 4.069, 0.463), 0.312, GOLD)
		for j in 18:
			var bead := Vector3(-2.227 + j * 0.263, 4.006 + s * 0.565, 0.494)
			k.oval(bead, Vector3.ONE * 0.056, LIME if j % 7 else BLACK, 5)
	k.triangle(Vector3(-0.643, 3.441, 0.56), Vector3(0.941, 4.196, 0.56), Vector3(-0.252, 4.847, 0.56), GOLD)
	k.rod(Vector3(-0.288, 4.875, 0.555), Vector3(0.992, 4.212, 0.555), 0.14, LIME.darkened(0.163))
	for offset in [Vector2(-0.302, 3.815), Vector2(-0.106, 4.347), Vector2(0.401, 4.125)]:
		k.rod(Vector3(offset.x, offset.y, 0.555), Vector3(offset.x, offset.y, 0.625), 0.151, OXIDE)
	_hat(k, Vector3(-1.389, 0.152, 1.948), Vector3(0, 0.841, 1.917))


func _party_room() -> void:
	var k := Kit.new()
	for i in 19:
		for j in 17:
			var tint := LIME if (i + j) % 2 else STEEL.darkened(0.551)
			k.box(Vector3((i - 9) * 0.666, -0.046, (j - 8) * 0.701), Vector3(0.665, 0.09, 0.7), tint, Kit.STONE)
	k.box(Vector3(0, 2.816, -5.74), Vector3(12.741, 5.836, 0.428), TEAL, Kit.STONE)
	k.box(Vector3(6.136, 2.816, 0), Vector3(0.3, 5.836, 11.536), TEAL, Kit.STONE)
	k.box(Vector3(0, 5.639, 0), Vector3(12.625, 0.2, 11.684), BLACK)
	k.box(Vector3(-6.183, 2.816, 0), Vector3(0.161, 5.836, 11.536), BLUE, Kit.GLOW)
	for i in 10:
		k.box(Vector3(-5.993, 2.729, (i - 4) * 1.234), Vector3(0.177, 5.671, 0.112), STEEL, Kit.WOOD)
	for y in [0.62, 1.43, 2.54, 3.87, 4.872]:
		k.box(Vector3(-5.994, y, 0), Vector3(0.171, 0.091, 11.819), BLACK, Kit.WOOD)
	for i in 4:
		_beam(Vector3(-3.315, 2.851, 1.024 - i * 1.273), 0.937, Vector2(1.236, 7.047))
	k.box(Vector3(0, 0.268, -4.495), Vector3(7.62, 0.536, 1.996), OXIDE, Kit.WOOD)
	for i in 32:
		k.rod(Vector3(-3.471 + i * 0.224, 0.517, -4.836), Vector3(-3.471 + i * 0.224, 4.584, -4.87),
			0.177, CLOTH.darkened(0.09 * (i % 3)), 0.169, Kit.CLOTH)
	k.box(Vector3(0, 4.229, -4.461), Vector3(7.467, 0.892, 0.448), BLACK)
	for i in 9:
		k.star(Vector3((i - 4) * 0.744, 4.215, -4.222), 0.245 if i == 4 else 0.13, GOLD)
	for i in 2:
		var y := 0.11 + i * 0.226
		k.box(Vector3(0, y, -3.146 - 0.25 * i), Vector3(2.58, 0.222, 0.469), OXIDE.darkened(0.372), Kit.WOOD)
	for side in [-1.0, 1.0]:
		for j in 3:
			_table(k, Vector3(side * 2.461, 0, -1.92 + 2.229 * j))
		for z in [-2.636, 0.194, 3.118]:
			var p := Vector3(side * 2.724, 3.588, z)
			k.rod(p, p + Vector3.UP * 2, 0.023, BLACK)
			k.lathe(p, [Vector3(0, 0.362, 0.362), Vector3(0.279, 0.091, 0.091)], 10, STEEL)
			k.rod(p, p + Vector3.DOWN * 0.026, 0.286, Color("#f7c188"), 0.303, Kit.GLOW)
			_light(_party, p - Vector3.UP * 0.201, GOLD, 3.53, 0.36)
	for i in 3:
		var p := Vector3(5.094, 1.031, -2.31 + 1.215 * i)
		k.box(p, Vector3(0.874, 2.062, 1.104), [TEAL, OXIDE, BLACK][i], Kit.STONE)
		k.box(p + Vector3(-0.481, 0.361, 0), Vector3(0.091, 0.637, 0.851), BLACK, Kit.PLAIN, Vector3(0, 0, -0.208))
		k.box(p + Vector3(-0.451, -0.026, 0), Vector3(0.613, 0.129, 1.106), STEEL)
		k.oval(p + Vector3(-0.62, 0.141, 0.197), Vector3.ONE * 0.066, OXIDE)
	for i in 16:
		var p := Vector3(-5.623 + i * 0.716, 3.901 - 0.904 * sin(i * PI / 15), 0.053)
		k.triangle(p, p + Vector3(0.246, -0.4, 0), p + Vector3(0.481, -0.025, 0), [GOLD, CLOTH, BLUE][i % 3], Kit.CLOTH)
		k.rod(p, p + Vector3(0.725, -0.188 * cos(i * PI / 15), 0), 0.021, BLACK)
	var balloon := Kit.new()
	balloon.rod(Vector3.ZERO, Vector3(0.102, 1.38, 0), 0.006, LIME)
	balloon.oval(Vector3(0.102, 1.524, 0), Vector3(0.169, 0.221, 0.17), Color("#a13955"))
	_balloon = balloon.build(_party, Vector3(1.632, 0.903, 0.612))
	_light(_party, Vector3(0.815, 2.032, -3.996), Color("#ff8741"), 3.694, 0.69)
	_light(_party, Vector3(-3.698, 2.059, 1), BLUE, 5.85, 0.81)
	k.build(_party)


func _table(k: Kit, p: Vector3) -> void:
	k.box(p + Vector3.UP * 0.709, Vector3(1.908, 0.328, 1.328), LIME, Kit.CLOTH)
	for s in [-1.0, 1.0]:
		k.box(p + Vector3(s * 0.677, 0.342, 0), Vector3(0.127, 0.685, 1.153), OXIDE, Kit.WOOD)
		k.rod(p + Vector3(s * 0.438, 0.869, 0.357), p + Vector3(s * 0.438, 0.899, 0.357),
			0.144, Color("#ecdbb4"), 0.212)
		var c := p + Vector3(s * 1.138, 0.486, 0.293)
		k.box(c, Vector3(0.457, 0.062, 0.441), CLOTH, Kit.CLOTH)
		k.box(c + Vector3(s * 0.224, 0.381, 0), Vector3(0.093, 0.681, 0.482), STEEL)
		k.box(c + Vector3(s * 0.22, 0.381, 0), Vector3(0.109, 0.584, 0.379), OXIDE, Kit.CLOTH)
		for i in 4:
			k.box(c + Vector3(0.194 * (1 - 2 * (i % 2)), -0.232, 0.176 if i < 2 else -0.176), Vector3(0.042, 0.478, 0.042), STEEL)
	for i in 8:
		k.star(p + Vector3(-0.802 + i * 0.237, 0.724, 0.666), 0.126, GOLD if i % 2 else CLOTH)
	_hat(k, p + Vector3(-0.188, 0.877, -0.047), Vector3(0, 0, p.z * 0.076))


func _hat(k: Kit, p: Vector3, angles: Vector3) -> void:
	var delta := Basis.from_euler(angles).y * 0.086
	for i in 4:
		k.rod(p + delta * i, p + delta * (i + 1), (4 - i) * 0.041, OXIDE if i % 2 else LIME, (3 - i) * 0.041)


func _beam(at: Vector3, tilt: float, size: Vector2) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = Beam
	mat.set_shader_parameter(&"tint", Color("#819fd2"))
	mat.set_shader_parameter(&"power", 0.146)
	var quad := QuadMesh.new()
	quad.size = size
	var shaft := MeshInstance3D.new()
	shaft.mesh = quad
	shaft.material_override = mat
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaft.position = at
	shaft.rotation.z = tilt
	_party.add_child(shaft)


func _repair_bench() -> void:
	var k := Kit.new()
	k.box(Vector3(-0.965, 0.757, -0.526), Vector3(3.556, 0.164, 2.108), STEEL, Kit.WOOD)
	k.box(Vector3(0.973, 2.189, -1.634), Vector3(8.284, 4.387, 0.225), STEEL, Kit.STONE)
	k.box(Vector3(2.125, 1.344, -1.459), Vector3(1.588, 2.69, 0.211), BLACK)
	k.box(Vector3(-1.411, 2.168, -1.433), Vector3(2.179, 2.223, 0.136), BLUE, Kit.GLOW)
	for i in 15:
		k.box(Vector3(-1.411, 1.18 + 0.144 * i, -1.314), Vector3(2.197, 0.096, 0.109), BLACK, Kit.WOOD)
	for i in 10:
		for j in 9:
			k.box(Vector3(0.584 * i - 1.213, -0.047, 0.548 * j - 1.2), Vector3(0.581, 0.09, 0.545),
				BLACK if (i + j) % 2 else LIME.darkened(0.274), Kit.STONE)
	for i in 3:
		var p := [Vector3(-1.062, 1.188, -0.068), Vector3(-0.25, 1.121, -0.212), Vector3(-1.037, 1.797, -0.047)][i] as Vector3
		var plastic := Color("#92816e").darkened(i * 0.09)
		k.box(p, Vector3(0.769, 0.639, 0.558), plastic, Kit.STONE)
		k.box(p + Vector3(0, 0.025, 0.282), Vector3(0.665, 0.485, 0.044), BLACK)
		k.triangle(p + Vector3(-0.327, -0.171, 0.307), p + Vector3(-0.06, 0.26, 0.307),
			p + Vector3(0.046, 0.26, 0.307), Color("#312c38"))
		for j in 6:
			k.box(p + Vector3(0.061 + 0.048 * j, -0.268, 0.284), Vector3(0.034, 0.037, 0.013), STEEL)
		for j in 4:
			k.box(p + Vector3(-0.384, 0.03 + j * 0.04, -0.086), Vector3(0.013, 0.021, 0.218), BLACK)
	for i in 9:
		for j in 3:
			k.box(Vector3(-0.871 + 0.071 * i, 0.861, 0.242 + j * 0.073), Vector3(0.064, 0.041, 0.059), BLACK if j else OXIDE)
	for i in 6:
		var p := Vector3(0.392 - i * 0.057, 2.771, -1.236)
		k.tube([p, p + Vector3(-0.098, -0.23, 0), p + Vector3(-0.418, -0.416, 0),
			p + Vector3(-0.418, -1.673, 0), p + Vector3(0.078, -1.788, 0.849)], 0.027, BLACK)
	for i in 4:
		var loop := []
		for j in 22:
			var a := j * TAU / 18.0
			loop.append(Vector3(-1.741 + cos(a) * 0.26, 0.865 + i * 0.058, sin(a) * 0.273 + i * 0.037))
		k.tube(loop, 0.032, BLACK)
	k.rod(Vector3(0.355, 1.069, -0.585), Vector3(0.533, 1.066, 0.012), 0.112, STEEL, 0.224)
	k.rod(Vector3(0.533, 1.066, 0.012), Vector3(0.542, 1.066, 0.046), 0.183, BLACK)
	k.box(Vector3(0.64, 1.889, -1.317), Vector3(0.761, 1.568, 0.377), BLACK)
	for i in 4:
		k.box(Vector3(0.64, 1.24 + 0.351 * i, -1.14), Vector3(0.779, 0.053, 0.268), STEEL)
	k.build(_service)
	var velvet := Kit.new()
	for j in 19:
		velvet.rod(Vector3(j * 0.17, 0, 0), Vector3(j * 0.17, 3.658, 0), 0.102,
			CLOTH.darkened(0.14 * (j % 3)), 0.121, Kit.CLOTH)
	velvet.box(Vector3(1.611, 1.143, 0), Vector3(3.443, 0.142, 0.257), GOLD)
	_curtain = velvet.build(_service, Vector3(2.532, 0, 1.28))
	_light(_service, Vector3(-1.876, 2.253, -0.453), BLUE, 3.665, 1.003)
	_light(_service, Vector3(1.217, 2.091, 0.244), Color("#ffa961"), 3.693, 1.789)
