extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Room := preload("res://scripts/gameplay/bakery/joinery.gd")
const STEEL := Color("#302838")
const WINE := Color("#80353c")
const GOLD := Color("#ffb54c")
const LAVENDER := Color("#ae9dff")
const ROSE := Color("#ff583b")
const SOCKETS := [&"inner_l", &"inner_r", &"outer_l", &"outer_r", &"side_l", &"side_r"]
const POOLS := [&"pool_l", &"pool_r"]

var _lamps: Array[Node3D] = []
var _beams: Array[MeshInstance3D] = []
var _spots: Array[SpotLight3D] = []
var _bulbs := SurfaceTool.new()
var _marquee := ShaderMaterial.new()


func build() -> void:
	_bulbs.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rail := Kit.new()
	for side: int in [-1, 1]:
		var pole := Vector3(side * 4.47, 0, 0)
		rail.box(pole + Vector3.UP * 2.9, Vector3(0.26, 2.17, 0.21), WINE, Kit.STONE)
		for edge in [-0.117, 0.117]:
			rail.box(pole + Vector3(edge, 2.9, 0.109), Vector3(0.03, 2.19, 0.046), Room.BRASS)
		for i in 7:
			_bulb(pole + Vector3(0, 2.61 + 0.188 * i, 0.132), i * 0.33)
		for x in [0.94, 2.88, 4.47]:
			rail.box(Vector3(x * side, 4.19, 0), Vector3(0.047, 2.24, 0.043), STEEL)
	for i in range(-22, 23):
		var mark := Vector3(i * 0.194, 3.78 + 0.113 * cos(i * PI / 22), 0)
		rail.box(mark, Vector3(0.199, 0.26, 0.195), WINE, Kit.CLOTH)
		for h in [-0.115, 0.115]:
			rail.box(mark + Vector3(0, h, 0.101), Vector3(0.199, 0.038, 0.034), Room.BRASS)
		_bulb(mark + Vector3.BACK * 0.13, 2.31 + (22 - abs(i)) * 0.33)
	rail.build(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var row := MeshInstance3D.new()
	row.mesh = _bulbs.commit()
	row.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marquee.shader = preload("res://scripts/gameplay/tribunal/marquee.gdshader")
	row.material_override = _marquee
	add_child(row)
	for x in [-0.94, 0.94, -2.88, 2.88, -4.47, 4.47]:
		_lamp(Vector3(x, 2.21 if absf(x) > 4 else 3.31, 0.1))


func _bulb(center: Vector3, order: float) -> void:
	for uv: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1),
			Vector2(-1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		_bulbs.set_uv(uv)
		_bulbs.set_uv2(Vector2(order, 0))
		_bulbs.add_vertex(center + Vector3(uv.x, uv.y, 0) * 0.204)


func _lamp(mark: Vector3) -> void:
	var mount := Kit.new()
	for x in [-0.27, 0.27]:
		mount.box(Vector3(x, 0.184, 0), Vector3(0.043, 0.466, 0.065), Room.BRASS)
		mount.box(Vector3(x, 0, 0), Vector3(0.114, 0.111, 0.084), Room.METAL)
	mount.box(Vector3(0, 0.41, 0), Vector3(0.57, 0.053, 0.067), Room.BRASS)
	mount.build(self, mark).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var can := Kit.new()
	can.lathe(Vector3.ZERO, [Vector3(-0.24, 0.226, 0.226), Vector3(0.1, 0.22, 0.22),
		Vector3(0.24, 0.156, 0.156)], 12, STEEL, Kit.STONE, Vector3(-PI / 2, 0, 0))
	for z in [-0.195, -0.054]:
		can.lathe(Vector3.ZERO, [Vector3(z, 0.238, 0.238), Vector3(z + 0.028, 0.238, 0.238)],
			12, Room.BRASS, Kit.PLAIN, Vector3(PI / 2, 0, 0))
	var head := can.build(self, mark)
	head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_lamps.append(head)
	var lens := Kit.new()
	lens.lathe(Vector3.ZERO, [Vector3(-0.258, 0.173, 0.173), Vector3(-0.24, 0.207, 0.207)],
		12, Room.LIGHT, Kit.GLOW, Vector3(PI / 2, 0, 0))
	lens.build(head).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var cone := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(3.2, 6.4)
	quad.center_offset = Vector3.DOWN * 3.2
	cone.mesh = quad
	cone.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var gel := ShaderMaterial.new()
	gel.shader = preload("res://scripts/gameplay/tribunal/beam.gdshader")
	gel.set_shader_parameter(&"focus", 0.84)
	cone.material_override = gel
	add_child(cone)
	_beams.append(cone)
	if absf(mark.x) > 4:
		var side := SpotLight3D.new()
		side.spot_range = 10.2
		side.spot_angle = 14
		side.spot_angle_attenuation = 0.89
		head.add_child(side)
		_spots.append(side)


func play(camera: Camera3D, glass: ShaderMaterial, q: float, rig: float, lift: float, beat: float) -> void:
	var drop := 2.32 * smoothstep(19.7, 21.7, q) + 1.16 * smoothstep(23.5, 24.4, q)
	drop -= 3.48 * smoothstep(37.69, 38.98, q)
	position = Vector3(0, 3.48 - drop, -1.84)
	visible = drop > 0.0
	glass.set_shader_parameter(&"lit", visible and not GamePrefs.reduced_effects)
	if not visible:
		return
	var still := GamePrefs.reduced_motion
	var quiet := GamePrefs.reduced_effects
	var crest := smoothstep(28.72, 30.36, q) - smoothstep(31.0, 31.21, q)
	var fan := smoothstep(34.94, 35.34, q) - smoothstep(37.23, 37.86, q)
	var direct := smoothstep(28.61, 29.44, q) - smoothstep(31, 31.49, q)
	var carry := smoothstep(31.24, 32.1, q)
	var phase := 0.0 if still else beat * PI / 4
	var cue := 2 * phase
	var star := 0.64 + phase * 0.5
	glass.set_shader_parameter(&"glint", Vector2(cos(star), sin(star)))
	_marquee.set_shader_parameter(&"power", (0.81 * rig + 0.3 * lift) * (0.66 if quiet else 1.0))
	_marquee.set_shader_parameter(&"chase", cue)
	_marquee.set_shader_parameter(&"fanfare", 0.0 if quiet else lift)
	var size := camera.get_viewport().get_visible_rect().size
	for i in _lamps.size():
		var lamp := _lamps[i]
		var side := signf(lamp.position.x)
		var edge := i >= 4
		# The two overhead pairs trade sides every four beats. The wings sweep
		# the floor in half that time, leaving the handshake clear downstage.
		var angle := phase if i < 2 else (phase + PI if i < 4 else cue + PI / 2)
		var swing := 0.0 if still else sin(angle)
		var reach := 0.0 if still else cos(angle)
		var accent := 0.0 if still else cos(2 * cue + 1.05 * i)
		var target := Vector3(side * (0.16 + 3.86 * swing) + 0.72 * sin(cue), 0, 1.36 + 0.97 * reach)
		target = target.lerp(Vector3(side * (2.32 + 1.0 * swing), 0, -0.12 + 0.51 * reach), carry)
		if edge:
			target = target.lerp(Vector3(side * (2.11 + 1.28 * swing), 0, 1.08 + 0.92 * reach), fan)
		else:
			var cross := Vector3(side * 3.44 * swing, 1.12 + 1.39 * reach, 6.3)
			var crown := Vector3(side * ((2.95 if i < 2 else 2.12) + 2.1 * swing), 5.42 + 0.67 * reach, 1.69)
			target = target.lerp(cross, direct).lerp(crown, fan)
		lamp.look_at(target)
		var tint := GOLD if i < 2 else (LAVENDER if i < 4 else ROSE)
		var highlight := Color("#ffe89a") if i < 2 else (Color("#66deff") if i < 4 else Color("#ffba61"))
		tint = tint.lerp(highlight, 0.43 + 0.43 * reach)
		var power := rig * (0.64 + 0.22 * lift) + crest * 0.31 + fan * 0.34
		power *= (1.0 + 0.095 * accent) * (1.0 - 0.24 * carry * (1.0 - fan))
		if not edge:
			power *= smoothstep(23.83, 24.28, q)
		else:
			power = maxf(power, 0.43 * (smoothstep(20.28, 21.78, q) - smoothstep(24, 25, q)))
		lamp.get_child(0).visible = power > 0.03
		if edge:
			_spots[i - 4].light_energy = power * (1.48 if quiet else 4.38)
			_spots[i - 4].light_color = tint
			glass.set_shader_parameter(POOLS[i - 4], Vector3(target.x, target.z, power))
		var beam := _beams[i]
		var toward := lamp.basis.z
		beam.position = lamp.position - toward * 0.26
		var eye := beam.global_position.direction_to(camera.global_position)
		var axis := toward.cross(eye).normalized()
		if axis.is_zero_approx():
			axis = camera.basis.x
		beam.basis = Basis(axis, toward, axis.cross(toward))
		var shaft := 0.14 if quiet else 0.59 - 0.14 * direct - 0.11 * fan
		beam.material_override.set_shader_parameter(&"power", power * shaft)
		beam.material_override.set_shader_parameter(&"tint", tint)
		if quiet:
			continue
		var uv := camera.unproject_position(beam.global_position) / size
		var alignment := smoothstep(0.922, 0.998, -toward.dot(eye))
		var glare := (0.31 + 0.32 * crest + alignment * (0.44 + 0.71 * crest) + 0.12 * fan) * power
		if still:
			glare *= 0.59
		if camera.is_position_behind(beam.global_position):
			glare = 0
		glass.set_shader_parameter(SOCKETS[i], Vector3(uv.x, uv.y, glare))
