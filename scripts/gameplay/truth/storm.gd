extends Node3D

const Pressure := preload("res://scripts/gameplay/truth/pressure.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const GUST := preload("res://scripts/gameplay/truth/gust.gdshader")
const DEBRIS := preload("res://scripts/gameplay/truth/debris.gdshader")
const BOUNDS := AABB(Vector3(-11, 0, -8), Vector3(22, 9, 26))
const COUNTS := [326, 108, 126, 15]
const MAJOR_COUNTS := [512, 176, 172, 22]

enum Particle { WIND, PAPER, WOOD, CHAIR }

var _fronts: Array[Array] = []
var _wind: MultiMeshInstance3D


func build() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 19461
	var extra := RandomNumberGenerator.new()
	extra.seed = 68021
	var streak := QuadMesh.new()
	var page := PlaneMesh.new()
	page.size = Vector2(0.47, 0.36)
	page.subdivide_width = 2
	page.subdivide_depth = 1
	var slat := BoxMesh.new()
	slat.size = Vector3(0.72, 0.057, 0.14)
	var shapes := [streak, page, slat, _chair_back()]
	for _i in Pressure.CAPACITY:
		var batches := []
		for kind in shapes.size():
			batches.append(_scatter(shapes[kind], kind, COUNTS[kind], random, false, extra))
		_fronts.append(batches)
	_wind = _scatter(streak, Particle.WIND, 236, random, true)


func _chair_back() -> Mesh:
	var wood := Kit.new()
	var color := Color("#6e4029")
	for side: int in [-1, 1]:
		wood.box(Vector3(side * 0.255, -0.025, 0), Vector3(0.077, 0.64, 0.091),
			color, Kit.WOOD, Vector3(0, 0.03 * side, 0.073 * side))
	wood.box(Vector3(0, 0.236, 0), Vector3(0.51, 0.089, 0.094), color, Kit.WOOD)
	wood.box(Vector3(-0.083, -0.226, 0), Vector3(0.36, 0.06, 0.077), color, Kit.WOOD)
	for i in 3:
		var x := -0.166 + i * 0.16
		wood.box(Vector3(x, 0.025, 0), Vector3(0.044, 0.43 - 0.071 * i, 0.049),
			color, Kit.WOOD, Vector3(0, 0, 0.087 * i))
	var model := wood.build(self)
	var mesh := model.mesh
	model.free()
	return mesh


func _scatter(mesh: Mesh, kind: Particle, count: int, random: RandomNumberGenerator,
		vortex := false, extra: RandomNumberGenerator = null) -> MultiMeshInstance3D:
	var particles := MultiMesh.new()
	particles.transform_format = MultiMesh.TRANSFORM_3D
	particles.use_custom_data = true
	particles.mesh = mesh
	particles.instance_count = MAJOR_COUNTS[kind] if extra else count
	for i in particles.instance_count:
		var source := random if i < count else extra
		var seed := Color(source.randf(), source.randf(), source.randf(), source.randf())
		var mark := _source(kind, i, seed)
		if vortex and i % 3 != 0:
			mark = Pressure.CENTER + Vector3(lerpf(-3.17, 2.95, seed.r),
				lerpf(-1.08, 3.52, seed.g), lerpf(-2.68, 4.08, seed.b))
		elif kind == Particle.WIND and i >= count and i % 3 != 0:
			mark = Pressure.CENTER + Vector3(lerpf(-3.36, 1.83, seed.r),
				lerpf(-0.88, 1.95, seed.g), lerpf(-2.10, 3.42, seed.b))
		particles.set_instance_transform(i, Transform3D(Basis.IDENTITY, mark))
		particles.set_instance_custom_data(i, seed)
	var batch := MultiMeshInstance3D.new()
	batch.multimesh = particles
	batch.custom_aabb = BOUNDS
	batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader := ShaderMaterial.new()
	shader.shader = GUST if kind == Particle.WIND else DEBRIS
	shader.set_shader_parameter(&"center", Pressure.CENTER)
	shader.set_shader_parameter(&"speed", Pressure.SPEED)
	if kind == Particle.WIND:
		shader.set_shader_parameter(&"vortex", vortex)
		shader.set_shader_parameter(&"wind_hold", Pressure.MAJOR_WIND_HOLD)
		shader.set_shader_parameter(&"wind_end", Pressure.MAJOR_WIND_END)
	else:
		shader.set_shader_parameter(&"paper", kind == Particle.PAPER)
		shader.set_shader_parameter(&"heavy", kind == Particle.CHAIR)
	batch.material_override = shader
	batch.hide()
	add_child(batch)
	return batch


func _source(kind: Particle, i: int, seed: Color) -> Vector3:
	var side := -1.0 if i % 2 == 0 else 1.0
	if kind == Particle.WIND:
		var y := lerpf(0.13, 4.94, pow(seed.g, 1.9))
		if i % 4 == 1:
			y = lerpf(2.08, 3.85, seed.g)
		return Vector3(lerpf(-5.9, 5.9, seed.r), y, lerpf(-2.9, 13.33, seed.b))
	if kind == Particle.CHAIR:
		return Vector3(side * lerpf(2.45, 4.91, seed.r), 0.90, 4.6 + 6.62 * seed.b)
	if i % 5 < 2:
		var row := floorf(seed.b * 4.0)
		return Vector3(side * lerpf(1.66, 5.94, seed.r), lerpf(0.83, 1.21, seed.g),
			6.76 + 1.48 * row + 0.38 * seed.a)
	if i % 5 < 4:
		return Vector3(side * lerpf(1.65, 5.0, seed.r), lerpf(0.62, 0.98, seed.g), 3.39 + 0.53 * seed.b)
	return Vector3(lerpf(-5.4, 5.55, seed.r), 0.03 + 0.20 * seed.g, lerpf(-2.67, 12.8, seed.b))


func play(c: Dictionary, recall: bool) -> void:
	var on_screen := is_visible_in_tree()
	var density := 0.31 if c.motion else (0.53 if c.effects else 1.0)
	for i in _fronts.size():
		var active: bool = on_screen and i < c.waves.size()
		var wave: Vector2 = c.waves[i] if active else Vector2.ZERO
		var major := wave.y >= Pressure.MAJOR_STRENGTH
		var count := density * (0.16 + 0.84 * smoothstep(0.2, 0.94, wave.y))
		for kind in _fronts[i].size():
			var batch: MultiMeshInstance3D = _fronts[i][kind]
			var life := 13.8 if kind == Particle.PAPER else 10.24
			batch.visible = active and (not major or kind == Particle.WIND or wave.x < life)
			if recall:
				batch.visible = active and major and kind == Particle.WIND
			if batch.visible:
				var weight := smoothstep(0.61, 0.94, wave.y) if kind == Particle.CHAIR else 1.0
				var total: int = MAJOR_COUNTS[kind] if major else COUNTS[kind]
				_movement(batch, c, wave.x, wave.y * (0.66 if recall else 1.0), total * count * weight, major)
	_wind.visible = on_screen and not recall and c.fold > 0.12
	if _wind.visible:
		_movement(_wind, c, c.time, smoothstep(0.12, 0.74, c.fold) * 0.79, _wind.multimesh.instance_count * density)


func _movement(batch: MultiMeshInstance3D, c: Dictionary, age: float, drive: float, count: float,
		major := false) -> void:
	batch.multimesh.visible_instance_count = roundi(count)
	var shader := batch.material_override as ShaderMaterial
	# The courtroom's screen-space lighting pass overwrites earlier transparent draws.
	var priority := 2 if major and shader.shader == GUST else 0
	if shader.render_priority != priority:
		shader.render_priority = priority
	var fold: float = c.fold
	if c.motion:
		fold = 0.64 if batch == _wind else 0.0
	shader.set_shader_parameter(&"age", age)
	shader.set_shader_parameter(&"drive", drive * (0.57 if c.effects else 1.0))
	shader.set_shader_parameter(&"major", major)
	shader.set_shader_parameter(&"fold", fold)
	shader.set_shader_parameter(&"still", c.motion)
