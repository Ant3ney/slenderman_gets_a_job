extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Beam := preload("res://scripts/gameplay/tribunal/beam.gdshader")
const GOLD := Color("#c08641")
const WINE := Color("#97132b")
const BRASS := Color("#8f5731")
const WOOD := Color("#884535")
const IRON := Color("#2e2936")
const AMBER := Color("#ffb354")
const ICE := Color("#75baff")
const VELVET := Color("#263353")
const PORTAL := Vector3(5.85, 0, 0.4)

var atmosphere := Environment.new()
var podium := Node3D.new()
var _seats := Node3D.new()
var _bulbs := SurfaceTool.new()
var _marquee: MeshInstance3D
var _main := SpotLight3D.new()
var _foot := OmniLight3D.new()
var _side := SpotLight3D.new()
var _visitor := SpotLight3D.new()
var _rim := DirectionalLight3D.new()
var _fill := DirectionalLight3D.new()
var _curtain := DirectionalLight3D.new()
var _wings: Array[SpotLight3D] = []
var _beams: Array[MeshInstance3D] = []
var _fan: Array[MeshInstance3D] = []
var _crosslights: Array[MeshInstance3D] = []
var _globs: Array[MeshInstance3D] = []
var _stairs: Array[OmniLight3D] = []
var _rand := RandomNumberGenerator.new()


func _ready() -> void:
	_rand.seed = 44138
	_scene()
	_stone()
	_gallery()
	_lights()


func _scene() -> void:
	var set_mesh := Kit.new()
	_bulbs.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in range(-11, 32):
		for col in range(-11, 12):
			if col > 6 and row < 0:
				continue
			var tint := Color("#a78b7c") if (col + row) % 2 == 0 else Color("#332e43")
			var p := Vector3(0.72 * col, 0, 0.72 * row)
			var edge := Vector3.RIGHT * 0.36
			var depth := Vector3.BACK * 0.36
			set_mesh.quad(p - edge + depth, p + edge + depth, p + edge - depth, p - edge - depth,
				tint.darkened(_rand.randf_range(0, 0.24)), Kit.STONE)
	for i in range(20):
		var color := WOOD.lightened(_rand.randf_range(0, 0.19))
		set_mesh.box(Vector3(0, 0.565, 0.27 - i * 0.21), Vector3(9.18, 0.114, 0.201), color, Kit.WOOD)
	for i in range(-11, 12):
		set_mesh.box(Vector3(i * 0.396, 0.283, 0.231), Vector3(0.398, 0.566, 0.23),
			BRASS if i % 2 else WINE, Kit.CLOTH)
	set_mesh.box(Vector3(0, 0.531, 0.362), Vector3(9.18, 0.054, 0.064), GOLD)
	_velvet(set_mesh, Vector3(-5.13, 0, -3.31), 56, 0.181, VELVET)
	for i in 18:
		var p := Vector3(_rand.randf_range(-4.88, 4.88), _rand.randf_range(1.1, 5.04), -3.076)
		set_mesh.star(p, _rand.randf_range(0.086, 0.247), GOLD)
	var cord := Vector3(-4.51, 5.11, -1.43)
	for i in range(1, 26):
		var edge := Vector3(-4.51 + 0.36 * i, 5.11 - absf(sin(i * PI / 12.5)) * 0.52, -1.43)
		set_mesh.rod(cord, edge, 0.014, BRASS)
		var flag := (cord + edge) * 0.5 - Vector3.UP * 0.339
		set_mesh.triangle(cord, flag, edge, WINE if i % 2 == 0 else GOLD, Kit.CLOTH)
		cord = edge
	for side: int in [-1, 1]:
		_velvet(set_mesh, Vector3(side * 3.838, 0.36, 0.19), 9, side * 0.125, WINE)
		set_mesh.box(Vector3(4.746 * side, 2.75, 0.31), Vector3(0.284, 5.5, 0.451), WOOD, Kit.WOOD)
		set_mesh.box(Vector3(4.239 * side, 2.466, 0.442), Vector3(0.806, 0.232, 0.147), GOLD, Kit.STONE)
		for i in 18:
			_bulb(Vector3(4.746 * side, 0.25 + 0.29 * i, 0.591), 0.39, i)
		for i in 3:
			var height := 5.357 - i * 0.178
			set_mesh.rod(Vector3(4.31 * side, 3.3, 0.198), Vector3((2.39 + i * 0.448) * side, height, 0.06),
				0.15, WINE.darkened(i * 0.144), 0.388, Kit.CLOTH)
		set_mesh.box(Vector3(side * 3.418, 0.821, 0.095), Vector3(0.711, 0.442, 0.46),
			IRON, Kit.STONE, Vector3(-0.241, 0, 0))
		for n in 7:
			set_mesh.box(Vector3(side * 3.418, 0.678 + n * 0.047, 0.344),
				Vector3(0.64, 0.013, 0.029), Color("#5e4b47"))
		set_mesh.tube([Vector3(side * 3.46, 0.652, -0.032), Vector3(side * 2.81, 0.65, -0.223),
			Vector3(side * 2.54, 0.65, 0.092), Vector3(side * 2.83, 0.65, 0.14),
			Vector3(side * 2.97, 0.65, -0.31)], 0.024, IRON)
	for i in range(-4, 5):
		var p := Vector3(i * 0.976, 0.66, 0.302)
		set_mesh.rod(p, p + Vector3.UP * 0.084, 0.153, IRON, 0.113)
		_bulb(p + Vector3.UP * 0.13, 0.56, absi(i) - 4)
	for i in range(-16, 17):
		var h := 5.748 - i * i * 0.00188
		var p := Vector3(i * 0.292, h, 0.302)
		set_mesh.box(p, Vector3(0.305, 0.452, 0.325), WOOD, Kit.WOOD)
		_bulb(p + Vector3.BACK * 0.227, 0.43, 34 - absi(i))
	set_mesh.box(Vector3(0, 9.593, -0.41), Vector3(13, 0.353, 15), IRON, Kit.STONE)
	set_mesh.box(Vector3(-6.983, 2.82, 1.4), Vector3(0.349, 7, 14), VELVET, Kit.STONE)
	set_mesh.build(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marquee = MeshInstance3D.new()
	_marquee.mesh = _bulbs.commit()
	var bulbs := ShaderMaterial.new()
	bulbs.shader = preload("res://scripts/gameplay/tribunal/marquee.gdshader")
	_marquee.material_override = bulbs
	_marquee.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_marquee)
	add_child(podium)
	var dais := Kit.new()
	dais.rod(Vector3.DOWN * 0.86, Vector3.ZERO, 1.144, WINE, -1, Kit.CLOTH, 24)
	for y in [-0.39, -0.11]:
		dais.rod(Vector3.UP * y, Vector3.UP * (y + 0.079), 1.159, GOLD, -1, Kit.STONE, 24)
	dais.rod(Vector3.DOWN * 0.032, Vector3.ZERO, 1.171, WOOD, -1, Kit.WOOD, 24)
	dais.build(podium)


func _bulb(center: Vector3, size: float, order: int) -> void:
	# Batch the whole arch. UV2 follows the chase from the footlights up both sides.
	for corner: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1),
			Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_bulbs.set_uv(corner)
		_bulbs.set_uv2(Vector2(order * TAU / 7.0, 0))
		_bulbs.add_vertex(center + Vector3(corner.x, corner.y, 0) * size)


func _velvet(m: Kit, base: Vector3, count: int, width: float, color: Color) -> void:
	var previous := base
	for i in range(1, count + 1):
		var p := base + Vector3(width * i, 0, 0.153 if i % 2 == 1 else 0.0)
		var up := Vector3.UP * 6.58
		var tone := color.darkened(_rand.randf_range(0, 0.28))
		if width > 0:
			m.quad(previous, p, p + up, previous + up, tone, Kit.CLOTH)
		else:
			m.quad(p, previous, previous + up, p + up, tone, Kit.CLOTH)
		previous = p


func _window_light(window: Vector3, side: int) -> void:
	var glass := ShaderMaterial.new()
	glass.shader = Beam
	glass.set_shader_parameter(&"power", 0.208)
	glass.set_shader_parameter(&"tint", ICE)
	var pane := QuadMesh.new()
	pane.size = Vector2(2.51, 6.21)
	pane.center_offset = Vector3.DOWN * 3.105
	var shaft := MeshInstance3D.new()
	shaft.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaft.position = window
	shaft.rotation.z = -side * 0.961
	shaft.mesh = pane
	shaft.material_override = glass
	_seats.add_child(shaft)


func _gallery() -> void:
	add_child(_seats)
	var m := Kit.new()
	for side: int in [-1, 1]:
		m.box(Vector3(side * 7.432, 3.211, 6.681), Vector3(0.116, 6.471, 12.647),
			Color("#171927"), Kit.STONE)
		for j in 3:
			var center := Vector3(side * 6.642, 3.611, 3.058 + 3.49 * j)
			for i in 15:
				var glass := center + Vector3(0, 0.406 * (i % 3 - 1.0), 0.435 * (floorf(i / 3.0) - 2))
				m.box(glass, Vector3(0.087, 0.381, 0.401),
					Color("#4a7bb1").darkened(_rand.randf_range(0, 0.271)), Kit.GLOW)
			_window_light(center, side)
			var ledge := center - Vector3.UP * 0.68
			m.box(ledge, Vector3(0.511, 0.12, 2.601), IRON, Kit.WOOD)
			var fixture := Vector3(side * 3.796, 3.676, 3.885 + 3.61 * j)
			m.rod(fixture, fixture + Vector3.UP * 5.91, 0.016, IRON)
			m.rod(fixture, fixture + Vector3.UP * 0.229, 0.396, IRON, 0.121)
			var flood := OmniLight3D.new()
			flood.position = center - Vector3(side * 0.562, 0.17, 0.212)
			flood.light_color = ICE
			flood.light_energy = 1.138
			flood.omni_range = 6.213
			_seats.add_child(flood)
			var table := Vector3(side * 4.321, 0.823, 5.293 + j * 2.776)
			m.box(table, Vector3(2.363, 0.294, 1.491), Color("#ae9c88"), Kit.CLOTH)
			for k in range(-1, 2):
				for back: int in [-1, 1]:
					var plate := table + Vector3(k * 0.676, 0.15, back * 0.422)
					m.rod(plate, plate + Vector3.UP * 0.036, 0.131, Color("#d3bd98"), 0.175)
					var seat := plate + Vector3(0, -0.47, back * 0.51)
					m.box(seat, Vector3(0.468, 0.053, 0.462), WINE, Kit.CLOTH)
					m.box(seat + Vector3(0, 0.297, back * 0.238), Vector3(0.446, 0.625, 0.064), WOOD, Kit.WOOD)
					for x in [-0.211, 0.211]:
						m.rod(seat + Vector3(x, -0.508, back * 0.158), seat + Vector3(x, 0, back * 0.158), 0.042, IRON)
			for dx in [-0.841, 0.841]:
				m.box(table + Vector3(dx, -0.441, 0), Vector3(0.099, 0.853, 1.201), IRON)
	m.box(Vector3(0, 3.2, 13.059), Vector3(15.4, 6.42, 0.17), VELVET, Kit.STONE)
	m.build(_seats).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _stone() -> void:
	var m := Kit.new()
	for row in range(18):
		for col in range(-2, 5):
			var x := col * 0.725
			var y := 0.208 + row * 0.416
			if absf(x) < 1.08 and (y < 2.53 or Vector2(x, y - 2.53).length() < 1.02):
				continue
			m.box(PORTAL + Vector3(x, y, -0.217), Vector3(0.716, 0.404, 0.38), _stone_color(), Kit.STONE)
	for row in 16:
		var h := -0.194 * row
		var z := -0.553 * row
		m.box(PORTAL + Vector3(0, h - 0.111, z - 0.274), Vector3(4.21, 0.221, 0.551), _stone_color(), Kit.STONE)
	for s: int in [-1, 1]:
		m.box(PORTAL + Vector3(s * 2.12, 1.3, -5), Vector3(0.283, 10.64, 10), VELVET, Kit.STONE)
		for i in 4:
			var base := PORTAL + Vector3(s * 1.65, -0.781 * i, -0.8 - i * 2.16)
			m.rod(base - Vector3.UP, base + Vector3.UP * 6.8, 0.274, _stone_color(), -1, Kit.STONE)
			m.rod(base + Vector3.UP * 2.481, base + Vector3.UP * 2.69, 0.366, BRASS, -1, Kit.STONE)
			var lamp := base + Vector3(0, 2.189, 0.31)
			m.rod(lamp, lamp + Vector3.UP * 0.37, 0.115, AMBER, -1, Kit.GLOW)
			m.rod(lamp + Vector3.UP * 0.358, lamp + Vector3.UP * 0.524, 0.172, IRON, 0.047)
		for i in 7:
			m.box(PORTAL + Vector3(s * 1.196, 0.176 + 0.352 * i, 0), Vector3(0.331, 0.347, 0.314),
				_stone_color().lightened(0.149), Kit.STONE)
	for i in range(-6, 7):
		var a := i * PI / 13
		var p := PORTAL + Vector3(sin(a) * 1.178, 2.445 + cos(a) * 1.178, 0.012)
		m.box(p, Vector3(0.288, 0.342, 0.314), _stone_color().lightened(0.099), Kit.STONE, Vector3(0, 0, -a))
	m.box(PORTAL + Vector3(0, 0, -10), Vector3(5.3, 13, 0.28), IRON)
	m.build(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _stone_color() -> Color:
	return Color("#877672").darkened(_rand.randf_range(0, 0.38))


func _lights() -> void:
	atmosphere.background_mode = Environment.BG_COLOR
	atmosphere.background_color = Color("#0a0b1e")
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color = Color("#a4b3ee")
	_rim.rotation_degrees = Vector3(-18, 149, 0)
	_rim.light_color = ICE
	_rim.shadow_enabled = true
	_rim.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_rim.directional_shadow_max_distance = 34.0
	_fill.rotation_degrees = Vector3(-29, -23, 0)
	_fill.light_color = Color("#f8ba94")
	_curtain.rotation_degrees = Vector3(-19, 24, 0)
	_curtain.light_color = Color("#ff3524")
	add_child(_rim)
	add_child(_fill)
	add_child(_curtain)
	for x in [-0.53, -2.76, 2.53]:
		var light := _main
		if x != -0.53:
			light = SpotLight3D.new()
			_wings.append(light)
		light.position = Vector3(x, 5.141, 0.842)
		light.spot_range = 7.91
		light.spot_angle = 31
		light.spot_angle_attenuation = 1.56
		light.light_color = AMBER
		add_child(light)
		var lamp := Kit.new()
		lamp.rod(Vector3.UP * 0.223, Vector3.UP * 1.436, 0.036, IRON)
		lamp.lathe(Vector3.ZERO, [Vector3(0, 0.32, 0.32), Vector3(0.135, 0.276, 0.276),
			Vector3(0.259, 0.091, 0.091)], 12, BRASS, Kit.STONE)
		lamp.build(self, light.position)
		var bulb := Kit.new()
		bulb.rod(Vector3.DOWN * 0.04, Vector3.DOWN * 0.005, 0.273, AMBER, -1, Kit.GLOW, 12)
		_globs.append(bulb.build(self, light.position))
		_beams.append(_shaft(light.position - Vector3.BACK * 0.434, Vector2(3.95, 5.4), 0.31))
	for i in 4:
		for side: int in [-1, 1]:
			var source := Vector3(side * (0.49 + i * 0.86), 0.66, -2.36)
			_fan.append(_shaft(source, Vector2(1.26, 7.45), 0.94))
	for side: int in [-1, 1]:
		_crosslights.append(_shaft(Vector3(side * 7.47, 7.2, 1.31), Vector2(3.62, 9.54), 0.57))
	_main.shadow_enabled = true
	for key: SpotLight3D in [_side, _visitor]:
		add_child(key)
		key.spot_range = 12
		key.spot_angle = 35
		key.spot_angle_attenuation = 0.84
	_side.shadow_enabled = true
	_foot.light_color = Color("#ff8625")
	_foot.omni_range = 4.687
	add_child(_foot)
	for i in 4:
		var torch := OmniLight3D.new()
		torch.position = PORTAL + Vector3(-0.63 if i % 2 else 0.63, 2.471 - i * 1.038, -0.185 - i * 2.44)
		torch.light_color = AMBER if i < 3 else ICE
		torch.omni_range = 4.37
		add_child(torch)
		_stairs.append(torch)


func _shaft(source: Vector3, size: Vector2, focus: float) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = size
	quad.center_offset = Vector3.DOWN * size.y * 0.5
	mesh.mesh = quad
	mesh.position = source
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material := ShaderMaterial.new()
	material.shader = Beam
	material.set_shader_parameter(&"focus", focus)
	mesh.material_override = material
	add_child(mesh)
	return mesh


func frame(t: float, lead: Vector3, hero: Vector3, open: float, awake: float, crescendo: float,
		red: float, fade: float, count: float) -> void:
	_seats.visible = t < 85.81
	var verse := smoothstep(23.55, 74.79, t)
	var guest := smoothstep(85.81, 87.36, t)
	var wide := smoothstep(151.91, 152.623, t)
	var rush := smoothstep(174.305, 178.9, t)
	var across := smoothstep(190.78, 193.655, t) - smoothstep(196.825, 199.23, t)
	var close := smoothstep(197.62, 199.23, t) - smoothstep(203.245, 206.0, t)
	var title := smoothstep(205.65, 206.25, t)
	var encore := smoothstep(218.485, 225.855, t)
	var swell := 0.5 + 0.5 * cos(count * PI)
	var sweep := sin(count * TAU / 12.0) * (1.0 - smoothstep(226.352, 227.835, t))
	var blackout := smoothstep(171.38, 173.84, t) - smoothstep(174.15, 174.6, t)
	var brightness := (1.0 - fade * 0.9) * (1.0 - 0.65 * blackout)
	var gold := AMBER.lerp(Color("#ffda88"), title).lerp(Color("#fff4cd"), encore)
	var gel := Color("#3983ff").lerp(Color("#fc2591"), crescendo).lerp(Color("#ff2e0a"), red)
	gel = gel.lerp(Color("#ff922d"), encore)
	_rim.rotation_degrees = Vector3(-18 + 8.6 * across, 149 - 47 * across + 22 * close, 0)
	atmosphere.ambient_light_energy = (0.062 + open * 0.051 + verse * 0.048 + awake * 0.074
		+ crescendo * 0.092) * (1.0 - fade * 0.63)
	_rim.light_energy = (0.35 + open * 0.56 + guest * 0.51 + crescendo * 1.43) * brightness
	_rim.light_color = Color("#527eff").lerp(ICE, awake).lerp(Color("#ff9947"), red * 0.49)
	_fill.light_energy = (0.015 + 0.084 * open + 0.088 * verse + 0.12 * guest
		+ 0.2 * crescendo) * brightness
	_curtain.light_color = gel
	_curtain.light_energy = (0.12 * verse + 0.3 * awake + 0.22 * crescendo) * brightness
	_main.look_at(lead + Vector3.UP * 1.246)
	_main.light_color = gold
	_main.light_energy = (2.42 + 0.5 * verse + 0.44 * crescendo * swell) * open * brightness
	_main.spot_angle = 19.0 + 4.0 * verse + wide * 11.0
	var flank := Vector3(3.85 + 1.48 * sweep, 1.32, 2.21)
	_side.position = Vector3(-3.81 + across, 3.947 + rush * 0.9, 2.625 + rush * 3.42)
	_side.look_at((lead + Vector3.UP * 1.87).lerp(flank * Vector3(-1, 1, 1), rush))
	_side.spot_angle = 16 + 12 * awake
	_side.light_color = Color("#ff8633").lerp(gold, rush)
	_side.light_energy = (1.39 + crescendo * 1.16) * open * brightness
	_visitor.position = Vector3(3.41, 4.098 + rush * 0.85, 5.107 + rush)
	_visitor.look_at((hero + Vector3.UP * 1.22).lerp(flank, rush))
	_visitor.spot_angle = 18 + 11 * wide
	_visitor.light_color = Color("#ffb984").lerp(Color("#aaceff"), rush).lerp(gold, encore)
	_visitor.light_energy = guest * (1.84 + crescendo * 2.15) * brightness
	_foot.position = Vector3(-0.46, 1.04, 1.863)
	_foot.light_energy = (0.104 * open + 0.42 * wide) * brightness
	for i in _stairs.size():
		_stairs[i].light_energy = guest * (1.321 if i < 3 else 2.316) * brightness
	for beam in _crosslights:
		var side := signf(beam.position.x)
		var spot := _side if side < 0 else _visitor
		beam.visible = wide > 0
		beam.rotation.z = side * atan2(flank.x - absf(beam.position.x), beam.position.y - flank.y)
		beam.material_override.set_shader_parameter(&"power", (wide * 0.13 + rush * 0.31 + title * 0.13) * brightness)
		beam.material_override.set_shader_parameter(&"tint", spot.light_color)
	for i in _wings.size():
		var wing := _wings[i]
		var shift := rush * (0.66 + 0.62 * sweep) + red * 0.256 + close * 0.351
		var aim := Vector3(wing.position.x * (1 - shift) - 1.487 * across, 0.54, -0.924 + rush * 2.14)
		wing.look_at(aim)
		wing.light_energy = awake * (3.25 + crescendo * (1.37 + 0.93 * swell)) * brightness
		wing.light_color = gold.lerp(gel, 0.31 + 0.38 * red)
	for i in _beams.size():
		var power := open if i == 0 else awake
		_globs[i].visible = power > 0.082 and fade < 0.859
		var beam := _beams[i]
		var spot := _main if i == 0 else _wings[i - 1]
		var aim := -spot.basis.z
		beam.rotation.z = atan2(aim.x, -aim.y)
		beam.visible = power > 0.001 and t >= 17.47
		beam.material_override.set_shader_parameter(&"power", power * (0.51 + 0.18 * crescendo) * brightness)
		beam.material_override.set_shader_parameter(&"tint", spot.light_color)
	_marquee.visible = wide > 0.0 and fade < 0.89
	_marquee.material_override.set_shader_parameter(&"power", wide * brightness)
	_marquee.material_override.set_shader_parameter(&"chase", count * PI * 0.5)
	_marquee.material_override.set_shader_parameter(&"fanfare", crescendo + title * 0.52)
	var fan := (0.32 + 0.14 * crescendo + 0.083 * swell + 0.13 * title) * brightness
	var swing := sweep * (0.08 + 0.22 * rush)
	_fan_pair(0, -0.47 + swing, gel, (verse * 0.23 + 0.28 * guest) * fan)
	_fan_pair(1, 0.80 - swing, gold, awake * 0.58 * fan)
	_fan_pair(2, -0.32 + swing, Color("#408cff"), wide * 0.65 * fan)
	_fan_pair(3, 0.97 + swing, gel.lerp(gold, 0.49), rush * fan)


func _fan_pair(pair: int, angle: float, tint: Color, power: float) -> void:
	for i in 2:
		var beam := _fan[pair * 2 + i]
		beam.visible = power > 0.001
		if not beam.visible:
			continue
		beam.rotation.z = PI + signf(beam.position.x) * angle
		beam.material_override.set_shader_parameter(&"power", power)
		beam.material_override.set_shader_parameter(&"tint", tint)
