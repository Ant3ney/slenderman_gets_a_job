extends "res://scripts/gameplay/bakery/bakery.gd"

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Rig := preload("res://scripts/gameplay/ruth/footlights.gd")
const Score := preload("res://scripts/gameplay/ruth/ruth_score.gd")
const CLOCK := Vector3(-2.175, 3.24, -3.259)

var _hands: Array[Node3D] = []
var _rig := Rig.new()
var _pool := SpotLight3D.new()
var _rim := DirectionalLight3D.new()
var _glass := ShaderMaterial.new()


func _init() -> void:
	super(true)


func build() -> void:
	_clock()
	_shopfront()
	# Keep all the table dressing anchored in its original coordinates.
	for item: Node3D in dressing.get_children():
		item.reparent(room.leaves[0 if item.position.x < 0 else 1], false)
	add_child(_pool)
	_pool.light_color = Color("#ffda90")
	_pool.spot_range = 6.6
	_pool.spot_angle_attenuation = 0.84
	add_child(_rim)
	_rim.rotation_degrees = Vector3(-27, 137, 0)
	add_child(_rig)
	_rig.build()
	var screen := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * 2.0
	screen.mesh = quad
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position.z = -1.0
	_glass.shader = preload("res://scripts/gameplay/ruth/limelight.gdshader")
	_glass.render_priority = -100
	screen.material_override = _glass
	camera.add_child(screen)


func _shopfront() -> void:
	var wall := Kit.new()
	for i in range(24, 31):
		wall.box(Vector3(0, -0.076, -3.89 + 0.381 * i), Vector3(11.39, 0.15, 0.378),
			Joinery.WOOD.darkened(0.066 * (i % 4)), Kit.WOOD)
	wall.box(Vector3(0, 2.52, 7.65), Vector3(11.6, 5.18, 0.2), Joinery.PLASTER, Kit.STONE)
	wall.box(Vector3(0, 5.06, 1.78), Vector3(11.6, 0.12, 11.64), Joinery.BEAM, Kit.WOOD)
	for side: int in [-1, 1]:
		wall.box(Vector3(side * 5.72, 2.53, 6), Vector3(0.21, 5.4, 3.32), Joinery.PLASTER, Kit.STONE)
		for z in [4.47, 6.9]:
			wall.box(Vector3(side * 5.49, 2.35, z), Vector3(0.217, 4.7, 0.191), Joinery.BEAM, Kit.WOOD)
	for y in [0.16, 0.82, 3.63, 4.38]:
		wall.box(Vector3(0, y, 7.49), Vector3(11.46, 0.14, 0.12), Joinery.WOOD, Kit.WOOD)
	for i in range(-2, 3):
		wall.box(Vector3(2.74 * i, 2.5, 7.47), Vector3(0.22, 5, 0.22), Joinery.BEAM, Kit.WOOD)
		if i == 2:
			break
		var x := 2.74 * i + 1.37
		for j in 4:
			var color := Color("#ffbb81").lerp(Color("#aa99cf"), j / 3.0)
			wall.box(Vector3(x, 1.38 + j * 0.568, 7.49), Vector3(2.1, 0.571, 0.07), color, Kit.GLOW)
		for j in 5:
			wall.box(Vector3(x - 1.05 + j * 0.525, 2.24, 7.41), Vector3(0.068, 2.31, 0.08), Joinery.BEAM, Kit.WOOD)
			wall.box(Vector3(x, 1.1 + j * 0.568, 7.41), Vector3(2.16, 0.069, 0.08), Joinery.BEAM, Kit.WOOD)
	wall.build(self)


func _clock() -> void:
	var face := Kit.new()
	for i in 3:
		var r := 0.303 - i * 0.022
		var tint: Color = [Joinery.BEAM, Joinery.BRASS, Joinery.LIGHT][i]
		face.lathe(Vector3(0, 0, i * 0.028), [Vector3(-0.021, r, r), Vector3(0.015, r, r)],
			24, tint, Kit.PLAIN, Vector3(PI / 2, 0, 0))
	for i in 60:
		var a := TAU * i / 60
		var major := i % 5 == 0
		face.box(Vector3(0.22 * sin(a), 0.22 * cos(a), 0.076),
			Vector3(0.019 if major else 0.006, 0.052 if major else 0.017, 0.011),
			Joinery.BEAM, Kit.PLAIN, Vector3(0, 0, -a))
	face.oval(Vector3(0, 0, 0.108), Vector3.ONE * 0.024, Joinery.BRASS)
	face.build(self, CLOCK)
	for i in 3:
		var hand := Kit.new()
		var reach := 0.13 + i * 0.046
		hand.box(Vector3(0, reach * 0.42, 0.085 + i * 0.01),
			Vector3(0.028 - 0.009 * i, reach * 1.16, 0.009),
			Joinery.METAL if i < 2 else Color("#af2b24"))
		_hands.append(hand.build(self, CLOCK))


static func slide(q: float) -> float:
	return 0.45 * smoothstep(16.2, 17.1, q) + 0.67 * smoothstep(19.15, 20.3, q) \
		+ 1.38 * smoothstep(21.1, 23.78, q) - 2.5 * smoothstep(38.05, 39.4, q)


func _set_marks(q: float, t: float) -> void:
	var sec := 10 * 3600 + 8 * 60 + floorf(t + 0.5)
	for i in 3:
		_hands[i].rotation.z = -TAU * sec / [43200.0, 3600.0, 60.0][i]
	var opening := slide(q)
	room.leaves[0].position.x = -opening
	room.leaves[1].position.x = opening
	# The shelf first clears the window frame, then travels behind the jars.
	room.shelf.position = Vector3(-3.16 * (smoothstep(22.65, 24.6, q) - smoothstep(37.72, 39, q)),
		0, 0.445 * (smoothstep(22.25, 22.65, q) - smoothstep(39, 39.38, q)))
	room.stock.position = room.shelf.position


func light(q: float, t: float, beat: float) -> void:
	_set_marks(q, t)
	var focus := actor("ruth").position.lerp(actor("slender").position,
		smoothstep(32.36, 33, q) - smoothstep(37, 38, q))
	var warmth := 0.41 * smoothstep(5.6, 10, q) + 0.59 * smoothstep(13.9, 19.9, q)
	var first := smoothstep(-0.45, -0.04, q)
	var rig := smoothstep(20, 25, q) - smoothstep(37.13, 37.93, q)
	var lift := smoothstep(25.67, 29, q) - smoothstep(37, 37.91, q)
	var quiet := GamePrefs.reduced_effects
	var strength := 0.46 if quiet else 1.0
	_pool.position = focus + Vector3(-0.27, 3.92, 1.67)
	_pool.look_at(focus + Vector3.UP * 1.15)
	_pool.spot_angle = 13 + 9 * warmth + 9 * rig
	_pool.light_energy = first * (2.33 - 0.95 * warmth) * (1 - smoothstep(37, 37.79, q))
	sun.light_color = Color("#b5cbf5").lerp(Color("#ffd38d"), warmth)
	sun.light_energy = 0.45 + 0.27 * warmth
	fill.light_color = Color("#9caddb").lerp(Color("#ffcfba"), warmth)
	fill.light_energy = 0.29 + 0.12 * warmth
	camera.environment.ambient_light_energy = 0.19 + 0.18 * warmth
	_rim.light_color = Color("#a4b7db").lerp(Color("#ffac60"), warmth)
	_rim.light_energy = 0.34 + 0.36 * warmth + strength * (0.54 * rig + 0.59 * lift)
	_glass.set_shader_parameter(&"principal", focus)
	_glass.set_shader_parameter(&"pool", first)
	_glass.set_shader_parameter(&"warmth", warmth)
	_glass.set_shader_parameter(&"dawn", smoothstep(6.96, 8.1, q) - smoothstep(10, 15, q))
	_glass.set_shader_parameter(&"saturation", (0.2 * rig + 0.26 * lift) * strength)
	# The last strike rings out beyond the beat map. Coast to a stop before
	# the speech clock takes over so the beams hold their angles on the cut.
	if t > Score.LAST_CHORD:
		var tail := clampf(inverse_lerp(Score.LAST_CHORD, Score.DURATION, t), 0, 1)
		beat = Score.BEATS.size() - 1 + 4 * (1.0 - pow(1.0 - tail, 3))
	_rig.play(camera, _glass, q, rig, lift, beat)
