extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const MOON := Vector3(0.079625, 0.225280, -0.971035)
const PINE := Color("#28403f")
const BARK := Color("#574743")
const LOOKOUT := Vector3(-6, 0, -39)

var atmosphere := Environment.new()
var _sky := ProceduralSkyMaterial.new()
var _disc := DirectionalLight3D.new()
var _key := DirectionalLight3D.new()
var _rays := ShaderMaterial.new()
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	_random.seed = 2209
	_trail()
	_groves()
	_lookout()
	_skyline()
	_moonlight()
	light(0, 0, 0)


func _moonlight() -> void:
	atmosphere.background_mode = Environment.BG_SKY
	atmosphere.sky = Sky.new()
	atmosphere.sky.sky_material = _sky
	_sky.sky_curve = 0.22
	_sky.sun_angle_max = 19
	_sky.sun_curve = 0.14
	atmosphere.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	atmosphere.ambient_light_color = Color("#abbbe6")
	atmosphere.fog_enabled = true
	atmosphere.fog_sky_affect = 0.0
	atmosphere.fog_mode = Environment.FOG_MODE_DEPTH
	atmosphere.fog_depth_begin = 0.72
	atmosphere.fog_depth_end = 52
	atmosphere.fog_depth_curve = 0.93
	atmosphere.fog_density = 0.87
	_disc.sky_mode = DirectionalLight3D.SKY_MODE_SKY_ONLY
	_disc.light_angular_distance = 2.71
	_disc.basis = Basis.looking_at(-MOON)
	_disc.light_energy = 1.35
	add_child(_disc)
	_key.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	_key.basis = Basis.looking_at(Vector3(-0.58, -0.72, 0.65))
	_key.shadow_enabled = true
	_key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	_key.directional_shadow_max_distance = 24
	add_child(_key)
	var rim := DirectionalLight3D.new()
	rim.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	rim.light_color = Color("#9fdcff")
	rim.light_energy = 0.24
	rim.basis = Basis.looking_at(Vector3(0.83, -0.14, -0.5))
	add_child(rim)
	var beams := Kit.new()
	for i in 20:
		var side := 1.0 if i % 2 == 0 else -1.0
		var foot := Vector3(side * _random.randf_range(1.4, 6.8), 0, i * 3.3 - 34)
		var apex := foot + Vector3(4.8, 6, -5.4)
		var edge := Vector3.RIGHT * _random.randf_range(0.4, 1.85)
		beams.quad(foot - edge, foot + edge, apex + edge * 0.45, apex - edge * 0.45,
			Color.WHITE)
	var shafts := beams.build(self)
	shafts.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rays.shader = preload("res://scripts/gameplay/passage/moonbeams.gdshader")
	shafts.material_override = _rays


func light(t: float, dawn: float, fire: float) -> void:
	var heat := fire * (0.88 + 0.07 * sin(t * 8.4) + 0.05 * sin(t * 13.8))
	var horizon := Color("#8bb5d7").lerp(Color("#ffcb8c"), dawn).lerp(Color("#f65b37"), fire)
	_sky.sky_horizon_color = horizon
	_sky.ground_horizon_color = horizon
	_sky.ground_bottom_color = horizon
	_sky.sky_top_color = Color("#080e2a").lerp(Color("#888abe"), dawn).lerp(Color("#28162d"), fire)
	_disc.light_color = Color("#d0edff").lerp(Color("#fff0ad"), dawn).lerp(Color("#ffa04a"), fire)
	atmosphere.ambient_light_energy = 0.32 + dawn * 0.22 - 0.15 * heat
	atmosphere.fog_light_color = Color("#547bac").lerp(Color("#ffbc86"), dawn).lerp(Color("#ba4241"), fire)
	_key.light_color = Color("#9edfff").lerp(Color("#ffcb79"), dawn).lerp(Color("#ff6430"), fire)
	_key.light_energy = 1.34 + dawn * 1.4 + heat * 1.35
	_rays.set_shader_parameter(&"tint", Color("#92dfff").lerp(Color("#ffe8a4"), dawn).lerp(Color("#ff6232"), heat))
	_rays.set_shader_parameter(&"strength", 0.19 + dawn * 0.19 + heat * 0.12)


func _trail() -> void:
	var ground := Kit.new()
	ground.quad(Vector3(-35, -0.01, -49), Vector3(-35, -0.01, 48),
		Vector3(35, -0.01, 48), Vector3(35, -0.01, -49), Color("#4b5342"), Kit.STONE)
	var previous: Array[Vector3] = []
	for i in 43:
		var z := -43.0 + 2.0 * i
		var x := sin(z * 0.32) * 0.64 + sin(z * 0.77) * 0.24
		var w := _random.randf_range(1.25, 1.93)
		var row: Array[Vector3] = []
		for lane in [-1.4, -1.0, 1.0, 1.4]:
			row.append(Vector3(x + lane * w, 0, z))
		if i:
			for j in 3:
				ground.quad(previous[j], row[j], row[j + 1], previous[j + 1],
					Color("#aa8d72") if j == 1 else Color("#766651"), Kit.STONE)
		previous = row
	for i in 560:
		var center := Vector3(_random.randf_range(-2.6, 2.6), 0.007, _random.randf_range(-34, 25))
		var half := Vector3.RIGHT.rotated(Vector3.UP, i * 2.4) * _random.randf_range(0.03, 0.16)
		var edge := half.cross(Vector3.UP) * 0.46
		ground.quad(center - half, center - edge, center + half * 0.58, center + edge,
			Color("#614d41").lerp(Color("#c99045"), _random.randf()))
	ground.build(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# Mirror two stands along the trail. Keep their meshes separate so the camera
# can cull whole sections of the forest as it passes them.
func _groves() -> void:
	for variant in 2:
		var trees := Kit.new()
		for i in 20:
			var x := _random.randf_range(3.15, 4.8) if i < 4 else _random.randf_range(5.7, 22.0)
			var z := 3.4 * i - 5.8 if i < 4 else _random.randf_range(-7, 7)
			var h := _random.randf_range(9, 17)
			_tree(trees, Vector3(x, 0, z), h, i < 4)
		for i in 26:
			var base := Vector3(_random.randf_range(2.86, 8), 0, _random.randf_range(-7, 7))
			_understory(trees, base, i)
		var stand := trees.build(self)
		var used := false
		for side in [-1, 1]:
			for strip in range(-2, 3):
				if posmod(strip + (1 if side < 0 else 0), 2) != variant:
					continue
				var grove := stand
				if used:
					grove = MeshInstance3D.new()
					grove.mesh = stand.mesh
					add_child(grove)
				used = true
				var margin := 2.6 if strip == 0 else 0.0
				if strip == -1:
					margin = 2.1 if side < 0 else 0.84
				elif strip == -2:
					margin = 5.88 if side < 0 else 3.6
				grove.position = Vector3(side * margin, 0, strip * 14)
				grove.rotation.y = PI if side < 0 else 0.0
				grove.scale.y = _random.randf_range(0.83, 1.14)


func _tree(mesh: Kit, p: Vector3, height: float, close: bool) -> void:
	var radius := _random.randf_range(0.19, 0.49)
	var bark := BARK.darkened(_random.randf_range(0, 0.45))
	mesh.lathe(p, [Vector3(-0.2, radius * 1.6, radius * 1.6),
		Vector3(0.95, radius, radius), Vector3(height, 0.045, 0.045)],
		7 if close else 4, bark, Kit.WOOD, Vector3(0, 0, _random.randf_range(-0.03, 0.03)))
	if close:
		for j in 6:
			var radial := Vector3.RIGHT.rotated(Vector3.UP, 1.047 * j)
			var edge := radial.cross(Vector3.UP) * 0.19
			var foot := p + radial * radius * 1.2
			mesh.quad(foot - edge, p + radial * 1.21, foot + edge,
				p + radial * radius * 0.88 + Vector3.UP * 0.96, bark, Kit.WOOD)
		for j in 6:
			var angle := j * 2.4
			var limb := p + Vector3.UP * (3.1 + j * 0.61)
			var size := _random.randf_range(0.65, 2.4)
			var rotation := Vector3(0, angle, -1.22)
			mesh.lathe(limb, [Vector3(0, 0.13, 0.13), Vector3(size, 0.018, 0.02)], 4,
				bark, Kit.WOOD, rotation)
			var fork := limb + Basis.from_euler(rotation).y * size * 0.62
			mesh.lathe(fork, [Vector3(0, 0.066, 0.066), Vector3(size * 0.55, 0.01, 0.01)], 3,
				bark, Kit.WOOD, Vector3(0, angle + 0.62, -0.58))
	var foliage := PINE.darkened(_random.randf() * 0.45)
	for tier in 3:
		var y := height * (0.48 + 0.13 * tier)
		var width := (2.8 - tier * 0.6) * _random.randf_range(0.8, 1.17)
		if close:
			width *= 0.64
		var tip := p + Vector3.UP * (y + height * 0.31)
		var last := p + Vector3(width, y, 0)
		var count := 13 if close else 7
		for j in range(1, count + 1):
			var point := p + Vector3(width, y, 0)
			if j != count:
				point = p + Vector3(width * _random.randf_range(0.71, 1.2),
					y + _random.randf_range(-1.1, 0.9), 0).rotated(Vector3.UP, j * TAU / count)
			mesh.triangle(last, point, tip, foliage)
			last = point


func _understory(mesh: Kit, p: Vector3, i: int) -> void:
	if i % 4 == 0:
		var scale_x := _random.randf_range(0.28, 1.27)
		mesh.lathe(p, [Vector3(-0.1, scale_x, 0.68), Vector3(scale_x * 0.64, 0.38, 0.39),
			Vector3(scale_x * 0.85, 0.17, 0.18)], 5, Color("#686275"), Kit.STONE)
	var fern := Color("#557138").lerp(Color("#308076"), _random.randf())
	var size := _random.randf_range(0.4, 1.2)
	for j in 9:
		var radial := Vector3.RIGHT.rotated(Vector3.UP, j * 2.4) * size
		var edge := radial.cross(Vector3.UP) * 0.095
		var stem := p + Vector3.UP * size * _random.randf_range(0.23, 0.68) + radial * 0.44
		var tip := stem + radial * 0.36 - Vector3.UP * 0.1
		mesh.quad(p, stem - edge, tip, stem + edge, fern.darkened(_random.randf() * 0.37))
	for j in 9:
		var base := p + Vector3(_random.randf_range(-1.1, 0.9), 0, _random.randf_range(-0.6, 0.6))
		mesh.triangle(base, base + Vector3(0.086, 0, 0.05),
			base + Vector3(0.13, _random.randf_range(0.18, 0.62), 0.13), fern)


func _lookout() -> void:
	var tower := Kit.new()
	var wood := Color("#443535")
	var roof := Color("#9d4839")
	for x in [-1, 1]:
		for z in [-1, 1]:
			tower.box(Vector3(x * 1.54, 5, z * 1.54), Vector3(0.28, 10, 0.28),
				wood, Kit.WOOD, Vector3(-0.05 * z, 0, 0.05 * x))
			for i in 3:
				tower.box(Vector3(0, 1.76 + i * 3.2, z * (1.65 - 0.15 * i)),
					Vector3(0.21, 4.63 - i * 0.17, 0.19), wood, Kit.WOOD, Vector3(0, 0, x * 0.76))
				tower.box(Vector3(x * (1.72 - 0.15 * i), 1.76 + i * 3.2, 0),
					Vector3(0.19, 4.63 - i * 0.17, 0.21), wood, Kit.WOOD, Vector3(z * 0.76, 0, 0))
			tower.box(Vector3(x * 1.54, 11, z * 1.54), Vector3(0.22, 2.3, 0.22), wood)
		tower.box(Vector3(x * 0.39, 5.15, 2.1), Vector3(0.087, 10.38, 0.095), wood)
		tower.box(Vector3(x * 2.23, 10.77, 0), Vector3(0.087, 0.09, 4.5), wood)
		tower.box(Vector3(0, 10.77, x * 2.23), Vector3(4.5, 0.09, 0.087), wood)
		for i in range(-2, 3):
			tower.box(Vector3(i * 1.1, 10.39, x * 2.23), Vector3(0.085, 0.82, 0.086), wood)
			tower.box(Vector3(x * 2.23, 10.39, i * 1.1), Vector3(0.085, 0.82, 0.086), wood)
	for i in 24:
		tower.box(Vector3(0, 0.42 + i * 0.4, 2.11), Vector3(0.87, 0.072, 0.09), wood)
	for y in [9.91, 11.9]:
		tower.box(Vector3.UP * y, Vector3(4.66, 0.28, 4.66), wood, Kit.WOOD)
	tower.box(Vector3.UP * 10.5, Vector3(3.24, 1.0, 3.24), roof, Kit.WOOD)
	tower.box(Vector3.UP * 11.35, Vector3(3.07, 0.72, 3.07), Color("#ffbf5c"), Kit.GLOW)
	for x in [-0.7, 0.0, 0.7]:
		for side in [-1, 1]:
			tower.box(Vector3(x, 11.34, side * 1.58), Vector3(0.11, 0.87, 0.16), wood)
			tower.box(Vector3(side * 1.58, 11.34, x), Vector3(0.16, 0.87, 0.11), wood)
	tower.lathe(Vector3.ZERO, [Vector3(12, 3.44, 3.44), Vector3(13.56, 0.08, 0.08)], 4, roof)
	tower.box(Vector3.UP * 13.94, Vector3(0.13, 2, 0.13), wood)
	tower.triangle(Vector3(0, 14.9, 0), Vector3(-1.6, 14.54, -0.25),
		Vector3(0, 14.01, 0), Color("#e5432f"))
	tower.build(self, LOOKOUT)


func _skyline() -> void:
	var far := Kit.new()
	for side in [-1, 1]:
		for along_path in [true, false]:
			for i in range(-25, 26):
				var depth := 44.0 if along_path else 26.0
				var right := Vector3.RIGHT if along_path else Vector3.BACK
				var outward := Vector3.BACK if along_path else Vector3.RIGHT
				var x := 1.9 * i + _random.randf_range(-0.79, 0.79)
				var p: Vector3 = outward * side * (depth + _random.randf_range(0, 6)) + right * x
				var low := 0.7 if along_path and absf(x) < 10 else 2.5
				far.triangle(p - right * 7, p + right * 7, p + Vector3.UP * low * 1.6, PINE)
				var h := _random.randf_range(4.2, 10.6)
				if along_path:
					h *= 0.48 + 0.52 * smoothstep(3, 16, absf(x))
				for j in 3:
					var base := p + Vector3.UP * (h * j * 0.22)
					var edge := right * h * (0.33 - j * 0.068)
					far.triangle(base - edge, base + edge, base + Vector3.UP * h * 0.48, PINE)
	# The tower shot climbs above the first tree line. Keep the saddle
	# low enough to see the moon from the ground at the start of the crane.
	for row in 3:
		_ridge(far, row)
	for i in range(-9, 10):
		var crag := Vector3(i * 7, 0, -53 - _random.randf_range(0, 9))
		var h := _random.randf_range(2.4, 5.8) + absf(i) * 1.32
		far.lathe(crag, [Vector3(-0.8, 12, 11), Vector3(h, 1, 2)], 5, Color("#445373"))
	far.build(self).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _ridge(mesh: Kit, row: int) -> void:
	var z := -51.0 - row * 11.0
	var spacing := 0.72 + row * 0.25
	var hue := Color("#262233").lerp(Color("#a55f7f"), 0.36 * row)
	var last := Vector3.ZERO
	for i in range(-66, 21):
		var x := i * spacing
		var h := 3.84 + row * 3.07 + 0.98 * sin(0.37 * x + row * 4.7)
		h += 0.87 * sin(0.72 * x + row * 10) + 2.4 * smoothstep(4.0, 14.0, absf(x))
		var crest := Vector3(x, h, z)
		if i > -66:
			mesh.quad(Vector3(last.x, -1, z), Vector3(x, -1, z), crest, last, hue, Kit.GLOW)
		last = crest
		var tree := crest - Vector3.UP * 0.89 + Vector3.BACK * 0.018
		var size := _random.randf_range(1.3, 3.55)
		for j in 3:
			var foot := tree + Vector3.UP * (size * j * 0.21 + j * 0.07)
			var edge := Vector3.RIGHT * size * (0.26 - j * 0.056)
			mesh.triangle(foot - edge, foot + edge, foot + Vector3.UP * size * 0.52, hue, Kit.GLOW)
