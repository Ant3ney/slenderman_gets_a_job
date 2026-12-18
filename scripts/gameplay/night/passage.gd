extends "res://scripts/gameplay/passage/alley.gd"

const WICK := Vector3(-2.01, 2.45, 0)

var _glow := OmniLight3D.new()
var _foot := SpotLight3D.new()
var _rim := SpotLight3D.new()
var _fill := OmniLight3D.new()
var _bounce := OmniLight3D.new()


func _neighbor() -> void:
	super()
	# The shuttered shop projects just far enough into the alley for the
	# visitor to step out of sight behind its corner.
	var plaster := Color("#785a66")
	_set.box(Vector3(1.73, 2.66, -1.75), Vector3(1.52, 5.32, 0.23), plaster, STONE)
	for z in [-1.62, -1.87]:
		_set.box(Vector3(1.018, 2.45, z), Vector3(0.16, 4.9, 0.14), BEAM, WOOD)
		for h in [0.12, 3.01, 4.83]:
			_set.box(Vector3(1.734, h, z), Vector3(1.45, 0.164, 0.168), BEAM, WOOD)
	for i in 8:
		_set.box(Vector3(1.734, 0.21 + i * 0.341, -1.619), Vector3(1.25, 0.016, 0.014),
			plaster.darkened(0.16), STONE)
	_set.box(Vector3(1.735, 3.45, -1.49), Vector3(1.66, 0.09, 0.69), BEAM, WOOD, Vector3(0.35, 0, 0))
	for side in [-1, 1]:
		_set.box(Vector3(1.725 + 0.54 * side, 3.09, -1.461), Vector3(0.084, 0.088, 0.56),
			BEAM, WOOD, Vector3(-0.84, 0, 0))


func _hedge() -> void:
	# Leave a path through the hedge and out to the street.
	for i in 30:
		var side := 1 if i % 2 == 0 else -1
		var at := Vector3(side * _random.randf_range(1.27, 3.54), 0, _random.randf_range(-8.12, -7.45))
		_set.oval(at, Vector3(0.49, _random.randf_range(0.46, 0.81), 0.51),
			Color("#476551").darkened(_random.randf() * 0.45), 6)
	_set.box(Vector3(0, -0.086, -9.4), Vector3(17, 0.15, 2.63), Color("#6f6c82"), STONE)
	for i in range(-8, 9):
		_set.box(Vector3(i * 0.52, 0.014, -8.41), Vector3(0.51, 0.051, 0.24), Color("#968692"), STONE)
	var house := Vector3(-0.57, 0, -10.28)
	_set.box(house + Vector3.UP * 0.98, Vector3(2.65, 1.99, 0.2), Color("#3f3654"), STONE)
	_set.triangle(house + Vector3(-1.55, 1.96, 0.09), house + Vector3(1.55, 1.96, 0.09),
		house + Vector3(0, 2.88, 0.09), Color("#363356"), GLOW)
	_set.box(house + Vector3(0.55, 0.79, 0.11), Vector3(0.87, 1.58, 0.07), Color("#202036"), WOOD)
	for i in 3:
		for j in 2:
			_set.box(house + Vector3(-0.93 + 0.22 * i, 1.02 + 0.31 * j, 0.11),
				Vector3(0.18, 0.271, 0.065), Color("#cb9061").darkened(i * 0.14), GLOW)
	for i in 2:
		_set.box(house + Vector3(-0.71, 0.79 + 0.76 * i, 0.15),
			Vector3(0.81, 0.071, 0.12), BEAM, WOOD)
	_set.lathe(Vector3(-1.86, 0, -8.2), [Vector3(0, 0.085, 0.085), Vector3(2.28, 0.041, 0.041),
		Vector3(2.33, 0.14, 0.14)], 6, IRON)
	_set.lathe(Vector3(-1.86, 2.33, -8.2), [Vector3(0, 0.095, 0.095),
		Vector3(0.27, 0.135, 0.135)], 6, Color("#d3aa73"), GLOW)
	_set.lathe(Vector3(-1.86, 2.6, -8.2), [Vector3(0, 0.18, 0.18), Vector3(0.16, 0.021, 0.021)], 6, IRON)


func _lighting() -> void:
	super()
	_glow.position = Vector3(-1.68, 1.86, -6.79)
	_glow.light_color = Color("#dc9a64")
	_glow.omni_range = 3.95
	_glow.light_energy = 0.98
	add_child(_glow)
	_fill.position = Vector3(0.31, 1.52, 1.53)
	_fill.light_color = Color("#93b8f7")
	_fill.omni_range = 3.52
	_fill.light_cull_mask = 1
	add_child(_fill)
	_bounce.position = Vector3(-0.86, 2.02, 1.51)
	_bounce.light_color = Color("#ffba7d")
	_bounce.omni_range = 2.24
	_bounce.light_cull_mask = 1
	add_child(_bounce)
	# The low key projects a long diagonal silhouette onto the shutters.
	add_child(_foot)
	_foot.position = Vector3(-0.49, 1.18, -0.19)
	_foot.look_at(Vector3(1.1, 1.91, -0.04))
	_foot.light_color = Color("#ffad5c")
	_foot.spot_range = 6.52
	_foot.spot_angle = 33.0
	_foot.spot_attenuation = 0.72
	_foot.shadow_enabled = true
	_foot.shadow_bias = 0.034
	add_child(_rim)
	_rim.position = Vector3(1.86, 3.08, -1.39)
	_rim.look_at(Vector3(0.85, 2.02, 0.21))
	_rim.light_color = Color("#8bb8fc")
	_rim.spot_range = 3.85
	_rim.spot_angle = 38.0


func illuminate(q: int, p: float, t: float) -> void:
	var breath := 0.0 if GamePrefs.reduced_motion else sin(t * 1.8) + 0.38 * sin(t * 3.7)
	var scene := q + p
	var presence := smoothstep(2.72, 7.15, scene) - smoothstep(13.43, 14.42, scene)
	var authority := 0.0
	for peak in [5, 7, 11]:
		authority += smoothstep(peak - 0.33, peak + 0.24, scene) - smoothstep(peak + 0.81, peak + 1.24, scene)
	var shame := smoothstep(12.42, 12.93, scene) - smoothstep(13.0, 13.46, scene)
	var fade := 1.0 - smoothstep(14.0, 14.42, scene)
	var tension := smoothstep(7.86, 8.61, scene) - smoothstep(8.93, 9.26, scene)
	sway(0.13 * breath)
	light(0.76, 0, 0)
	key.light_energy = 1.36 + 0.026 * breath - 0.24 * tension - 0.19 * shame
	window.light_energy = 0.82
	env.ambient_light_energy = 0.195 - 0.02 * shame
	moon.light_energy = 0.365 - 0.05 * shame
	_fill.light_energy = 0.64 + 0.12 * shame
	_bounce.light_energy = 0.85 - 0.17 * tension - 0.13 * shame
	_foot.light_energy = (0.17 + presence * 0.18 + authority * 0.23) * fade
	_rim.light_energy = (0.73 + 0.81 * presence + 0.51 * authority) * fade
