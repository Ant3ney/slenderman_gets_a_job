extends Node3D

const AIR := preload("res://scripts/gameplay/truth/pressure.gdshader")
const Witnesses := preload("res://scripts/gameplay/courtroom/witnesses.gd")
const CAPACITY := 2
const SPEED := 4.75
const MAX_AGE := 10.4
const MAJOR_WIND_HOLD := 10.5
const MAJOR_WIND_END := 12.2
const MAJOR_MAX_AGE := MAJOR_WIND_END + 4.1
# Separate the authored strengths of 0.90 and above from the next highest, 0.88.
const MAJOR_STRENGTH := 0.89
const CENTER := Witnesses.STAND + Vector3(0, 1.17, 0.08)
const HEIGHTS := [0.0, 0.23, 0.39, 0.50, 0.61, 0.78, 1.08]
const CURVE := [0.46, 0.28, 0.13, 0.0, 0.14, 0.39, 0.81]
const DENSITY := [0.0, 0.34, 0.69, 1.0, 0.72, 0.31, 0.0]

var _fronts: Array[MeshInstance3D] = []
var _layers: Array[ShaderMaterial] = []
var _standard_crest: ArrayMesh
var _major_crest: ArrayMesh


static func arrival_time(at: Vector3) -> float:
	return Vector2(at.x - CENTER.x, at.z - CENTER.z).length() / SPEED


static func wind_at(waves: Array, at: Vector3, delay := 0.0, rise := 0.87) -> float:
	var arrival := arrival_time(at) + delay
	var amount := 0.0
	for wave: Vector2 in waves:
		var elapsed := wave.x - arrival
		var major := wave.y >= MAJOR_STRENGTH
		var hold := MAJOR_WIND_HOLD if major else 2.95
		var end := MAJOR_WIND_END if major else 6.40
		var envelope := smoothstep(0.0, rise, elapsed) * (1.0 - smoothstep(hold, end, elapsed))
		amount = maxf(amount, wave.y * envelope)
	return amount


func build() -> void:
	_standard_crest = _make_crest(false)
	_major_crest = _make_crest(true)
	for i in CAPACITY:
		var front := MeshInstance3D.new()
		front.mesh = _standard_crest
		front.custom_aabb = AABB(Vector3(-21, -3, -21), Vector3(42, 9, 42))
		front.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var layer := ShaderMaterial.new()
		layer.shader = AIR
		layer.render_priority = 4 + CAPACITY - 1 - i
		front.material_override = layer
		front.hide()
		add_child(front)
		_fronts.append(front)
		_layers.append(layer)


func _make_crest(major: bool) -> ArrayMesh:
	var mesh := SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	_crest(mesh)
	if major:
		_crest_spray(mesh)
	return mesh.commit()


func _crest(mesh: SurfaceTool) -> void:
	const SECTIONS := 48
	for i in SECTIONS:
		var start := i * TAU / SECTIONS
		var finish := (i + 1) * TAU / SECTIONS
		for row in HEIGHTS.size() - 1:
			var tint := 0.58 + 0.38 * sin(i * 2.14 + row * 1.7)
			for corner: int in [0, 1, 2, 0, 2, 3]:
				var edge := row + int(corner > 1)
				var height: float = HEIGHTS[edge]
				var angle := start if corner in [0, 3] else finish
				var curl := 0.09 * sin(5.0 * angle + height * 3.0)
				var edge_tint := lerpf(tint, 1.0, 1.0 - smoothstep(0.0, 0.24, absf(height - 0.50)))
				_vertex(mesh, Vector3(angle + 0.38 * height, height + curl, CURVE[edge]), edge_tint,
					DENSITY[edge], 0.0)
	var random := RandomNumberGenerator.new()
	random.seed = 94201
	for i in 90:
		var angle := TAU * i / 90.0 + random.randf_range(-0.15, 0.15)
		var point := Vector3(angle, random.randf_range(0.22, 0.90), random.randf_range(0.0, 0.36))
		_ribbon(mesh, point, random.randf_range(0.31, 0.76), random.randf_range(0.12, 0.29),
			random.randf_range(0.27, 0.74), 1.0, 0.0)
	# The streaks peel away at different heights and continue after the bright crest leaves.
	for i in 138:
		var angle := TAU * i / 138.0 + random.randf_range(-0.24, 0.24)
		var height := random.randf_range(0.02, 0.24) if i % 3 != 0 else random.randf_range(0.35, 1.08)
		var point := Vector3(angle, height, random.randf_range(0.27, 4.65))
		_ribbon(mesh, point, random.randf_range(0.38, 0.83), random.randf_range(0.066, 0.19),
			random.randf_range(0.49, 1.15), random.randf_range(0.50, 0.96), 1.0)


func _crest_spray(mesh: SurfaceTool) -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 17391
	for i in 86:
		var angle := TAU * i / 86.0 + random.randf_range(-0.1, 0.1)
		var point := Vector3(angle, random.randf_range(0.31, 0.77), random.randf_range(-0.12, 0.35))
		_ribbon(mesh, point, random.randf_range(0.30, 0.63), random.randf_range(0.07, 0.19),
			random.randf_range(0.48, 1.12), random.randf_range(0.38, 0.76), 0.0, 1.0)
	for i in 48:
		var angle := TAU * i / 48.0 + random.randf_range(-0.14, 0.14)
		var point := Vector3(angle, random.randf_range(0.045, 0.27), random.randf_range(0.14, 1.36))
		_ribbon(mesh, point, random.randf_range(0.42, 0.91), random.randf_range(0.11, 0.23),
			random.randf_range(0.46, 1.25), random.randf_range(0.28, 0.66), 1.0, 1.0)


func _ribbon(mesh: SurfaceTool, point: Vector3, span: float, lift: float,
		length: float, strength: float, wake: float, detail := 0.0) -> void:
	var edges := [
		point + Vector3(-span * 0.58, -lift * 0.25, length),
		point + Vector3(-span * 0.21, lift * 0.42, length * 0.57),
		point + Vector3(span * 0.62, lift * 0.63, 0.0),
		point + Vector3(span * 0.19, -lift * 0.34, length * 0.46),
	]
	var seam := point + Vector3(span * -0.05, lift * 0.08, length * 0.32)
	for i in edges.size():
		_vertex(mesh, edges[i], 0.72, 0.0, wake, detail)
		_vertex(mesh, edges[(i + 1) % edges.size()], 0.88, 0.0, wake, detail)
		_vertex(mesh, seam, 0.83 if i % 2 else 1.0, strength, wake, detail)


func _vertex(mesh: SurfaceTool, mark: Vector3, tint: float, density: float, wake: float, detail := 0.0) -> void:
	mesh.set_uv(Vector2(mark.y, wake))
	mesh.set_uv2(Vector2(mark.z, mark.x))
	mesh.set_color(Color(tint, density, detail))
	mesh.add_vertex(Vector3(sin(mark.x), mark.y, cos(mark.x)))


func play(c: Dictionary, torso: Vector3) -> void:
	for i in CAPACITY:
		var front := _fronts[i]
		front.visible = i < c.waves.size()
		if not front.visible:
			continue
		var wave: Vector2 = c.waves[i]
		var age := wave.x
		var strength := wave.y
		var major := strength >= MAJOR_STRENGTH
		if c.effects:
			strength *= 0.54
		var fade := smoothstep(0.0, 0.21, age) * (1.0 - smoothstep(7.5, 8.73, age))
		if c.motion:
			fade = 0.65 * (smoothstep(0.0, 0.55, age) - smoothstep(2.65, 5.98, age))
		front.visible = strength * fade > 0.006
		if not front.visible:
			continue
		var shape := _major_crest if major else _standard_crest
		if front.mesh != shape:
			front.mesh = shape
		front.position = CENTER if c.motion else torso.lerp(CENTER, smoothstep(0.14, 0.72, age))
		var layer := _layers[i]
		layer.set_shader_parameter(&"power", strength * fade)
		layer.set_shader_parameter(&"intensity", wave.y)
		layer.set_shader_parameter(&"major", (0.55 if c.effects else 1.0) if major else 0.0)
		layer.set_shader_parameter(&"age", 1.72 if c.motion else age)
		layer.set_shader_parameter(&"speed", SPEED)
		layer.set_shader_parameter(&"wind_turn", 0.0 if c.motion else age * 0.33)
