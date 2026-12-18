extends Node3D

const Craft := preload("res://scripts/gameplay/tribunal/craft.gd")
const TeaBreak := preload("res://scripts/gameplay/tribunal/tea_break.gd")
const TEA := preload("res://assets/art/screenplay/r15.webp")
const WOODS := preload("res://assets/art/screenplay/s06.webp")
const HANDOFF := preload("res://assets/art/screenplay/s15.webp")
const LOAF := preload("res://assets/art/screenplay/s22.webp")
const SIGN_FONT := preload("res://assets/fonts/CinzelDecorative-Bold.ttf")
const TRIM := Color("9e855f")
const IRON := Color("302e34")
const BRICK := Color("9a5844")
const PIZZA := 17.0
const BAKERY_VIEW := Vector3(0.0, 1.87, 2.98)
const STREET_VIEW := Vector3(-0.65, 1.72, 7.6)
const VENUE_VIEW := Vector3(PIZZA + 1.55, 1.45, 9.24)
const VENUE_AIM := Vector3(PIZZA, 2.72, 0.2)

var _street: Node3D
var _tea := TeaBreak.new()
var _memory: Node3D
var _picture: Sprite3D
var _woods: Node3D
var _reflection: Node3D
var _glint: StandardMaterial3D
var _steam: Array[MeshInstance3D] = []
var _bulb: MeshInstance3D
var _bulb_light: OmniLight3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 1907
	position.z = 38.0
	_street = Craft.joint(self, Vector3.ZERO)
	_street.name = "Morrow Street"
	add_child(_tea)
	_tea.position.z = 15.0
	_bakery()
	_neighbours()
	_party_house()
	_pavement()
	Craft.batch(_street)
	_memory = Craft.joint(self, Vector3.ZERO)
	_picture = _plate(_memory, WOODS, Vector3.ZERO, 6.4)
	_woods = Craft.joint(_memory, Vector3.ZERO)
	for side in [-1.0, 1.0]:
		var base := Vector3(side * 2.0, -1.6, 1.6)
		var fork := Vector3(side * 1.72, 0.75, 1.6)
		Craft.rod(_woods, base, fork, 0.19, Color("201f2d"), 6)
		Craft.rod(_woods, fork, fork + Vector3(-side, 0.48, 0.08), 0.075, Color("201f2d"), 6)
		Craft.rod(_woods, fork, fork + Vector3(-0.10, 1, 0), 0.14, Color("201f2d"), 6)
	Craft.batch(_woods)


func present(camera: Camera3D, shot: int, progress: float, reduced: bool) -> void:
	_memory.visible = shot >= 10
	_tea.visible = shot == 1 and not reduced and progress >= 0.3 and progress < 0.72
	_street.visible = not (_memory.visible or _tea.visible)
	if _tea.visible:
		_tea.present(camera, inverse_lerp(0.3, 0.72, progress))
		return
	var t := smoothstep(0.0, 1.0, progress)
	var eye := BAKERY_VIEW
	var target := Vector3(0, 1.87, 0)
	camera.fov = 42
	match shot:
		1:
			eye += Vector3(-0.038, 0.01, -0.083) * (1.0 - t if not reduced else 0.0)
		2:
			var pull := 0.94 if reduced else t
			eye = BAKERY_VIEW.lerp(STREET_VIEW, pull)
			target += Vector3(0.38, 0.3, 0.0) * pull
		3:
			var pan := 0.58 if reduced else t
			eye = STREET_VIEW.lerp(VENUE_VIEW, pan)
			eye.z += 0.85 * sin(pan * PI)
			target = Vector3(0.38, 2.17, 0).lerp(VENUE_AIM, pan)
			target.x += 0.94 * sin(pan * TAU)
		4:
			var push := 0.08 if reduced else t
			eye = VENUE_VIEW.lerp(Vector3(PIZZA + 2.31, 1.52, 0.82), push)
			target = VENUE_AIM.lerp(Vector3(PIZZA + 2.29, 1.52, 0.12), push)
		10, 11, 22:
			_picture.texture = {10: WOODS, 11: HANDOFF, 22: LOAF}[shot]
			_picture.pixel_size = 6.4 / _picture.texture.get_width()
			_woods.visible = shot == 10
			var drift := 0.5 if reduced else t
			eye = Vector3(0.0, 0.0, 4.56 - 0.38 * drift)
			target = Vector3.ZERO
			if _woods.visible:
				eye.x = 0.08 - 0.35 * drift
				target.x = -0.17 * drift
	camera.global_position = to_global(eye)
	camera.look_at(to_global(target))
	_reflection.visible = shot == 2 and not reduced
	if _reflection.visible:
		_reflection.position.x = lerpf(-1.39, 1.39, t)
		_glint.albedo_color.a = 0.12 * sin(t * PI)
	if shot <= 4:
		var heat := 1.0 - smoothstep(0.18, 0.45, progress) if shot == 4 else 1.0
		_bulb.visible = not reduced and heat > 0.35
		_bulb_light.light_energy = 0.0 if reduced else 0.48 * heat
		if shot <= 2:
			_tea_steam(5.0 * progress if shot == 1 else 5.0 + progress * 4.0, reduced)


func _plate(parent: Node3D, texture: Texture2D, at: Vector3, width: float) -> Sprite3D:
	var plate := Sprite3D.new()
	plate.texture = texture
	plate.pixel_size = width / texture.get_width()
	plate.position = at
	plate.transparent = false
	plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(plate)
	return plate


func _lamp(at: Vector3, tint: Color, reach: float, intensity: float) -> OmniLight3D:
	var source := OmniLight3D.new()
	source.position = at
	source.light_color = tint
	source.light_energy = intensity
	source.omni_range = reach
	source.omni_attenuation = 0.7
	_street.add_child(source)
	return source


func _bakery() -> void:
	_plate(_street, TEA, Vector3(0, 1.84, -0.18), 5.04)
	var vapour := StandardMaterial3D.new()
	vapour.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	vapour.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	vapour.albedo_color = Color(1.0, 0.85, 0.67, 0.094)
	for i in 21:
		var wisp := Craft.ball(_street, Vector3.ZERO, Vector3.ONE, Color.WHITE, 0.0, 6)
		wisp.material_override = vapour
		wisp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		wisp.set_meta("moving", true)
		_steam.append(wisp)
	_tea_steam(0.0, false)
	_reflection = Craft.joint(_street, Vector3(0.0, 1.87, -0.03))
	_glint = StandardMaterial3D.new()
	_glint.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_glint.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_glint.albedo_color = Color("bdd6fe")
	for i in 2:
		var size := Vector3(0.26 if i == 0 else 0.062, 2.64, 0.002)
		var stripe := Craft.box(_reflection, Vector3(i * 0.26, 0, 0), size, Color.WHITE)
		stripe.rotation.z = -0.39
		stripe.material_override = _glint
		stripe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Brick surrounds the opening, keeping the team's sunlit bench visible as the camera leaves.
	_bricks(-2.35, 2.35, 0.0, 0.66, BRICK)
	_bricks(-4.9, -2.35, 0.0, 3.1, BRICK)
	_bricks(2.35, 5.25, 0.0, 3.1, BRICK)
	_bricks(-4.9, 5.25, 3.1, 5.8, BRICK)
	Craft.box(_street, Vector3(0.2, 7.2, -0.4), Vector3(10.2, 3.0, 0.7), BRICK)
	for x in [-2.35, 2.35]:
		Craft.box(_street, Vector3(x, 1.88, 0.02), Vector3(0.14, 2.5, 0.25), Color("63391e"))
		Craft.box(_street, Vector3(x * 0.91, 1.88, 0.015), Vector3(0.055, 2.5, 0.08), Color("693d27"))
	for y in [0.64, 3.1]:
		Craft.box(_street, Vector3(0, y, 0.07), Vector3(4.99, 0.15, 0.3), Color("bf9676"))
	_shop_door(3.66, Color("65371f"), Color("c27432"), 0.63)
	for x in [-3.7, -1.07, 1.55, 3.8]:
		_window(x, 4.97, Color("56352a"), Color("b57550"), 0.26)
	_awning(0.0, 3.43, 5.28, Color("a85631"), Color("f2cc87"), false)
	_planter(-2.92, 0.52)
	_planter(4.73, 0.33)
	_lamp(Vector3(0, 1.6, 0.78), Color("ffa455"), 4.8, 1.46)
	_lamp(Vector3(3.6, 2.2, 0.82), Color("ffb453"), 3.4, 0.67)


func _tea_steam(time: float, reduced: bool) -> void:
	for i in _steam.size():
		var wisp := _steam[i]
		var cup := floori(i / 7.0)
		var phase := fposmod(time * 0.66 + i / 7.0 + cup * 0.21, 1.0)
		var x: float = [-0.317, 0.19, -1.35][cup]
		var y := 2.12 if cup != 2 else 2.07
		wisp.position = Vector3(x + 0.026 * sin(time * 3.3 - phase * 5.0), y + 0.26 * phase, -0.16)
		wisp.scale = Vector3(0.03, 0.06, 0.01) * (0.13 + sin(phase * PI))
		wisp.visible = not reduced


func _bricks(left: float, right: float, low: float, high: float, color: Color) -> void:
	var centre := Vector3((left + right) * 0.5, (low + high) * 0.5, -0.09)
	Craft.box(_street, centre, Vector3(right - left, high - low, 0.135), color.darkened(0.33))
	var rows := roundi((high - low) / 0.225)
	var height := (high - low) / rows
	for row in rows:
		var x := left
		while x < right - 0.024:
			var width := minf(0.255 if x == left and row % 2 else 0.51, right - x)
			var tint := color.darkened(_rng.randi_range(-3, 5) * 0.02)
			var brick := Vector3(x + width / 2.0, low + height * (row + 0.5), -0.011)
			Craft.box(_street, brick, Vector3(width - 0.013, height - 0.012, 0.037), tint)
			x += width


func _window(x: float, y: float, frame: Color, pane: Color, glow := 0.0) -> void:
	Craft.box(_street, Vector3(x, y, 0.045), Vector3(1.48, 1.95, 0.13), frame)
	Craft.box(_street, Vector3(x, y, 0.12), Vector3(1.3, 1.77, 0.04), pane, glow)
	Craft.box(_street, Vector3(x, y, 0.16), Vector3(0.064, 1.78, 0.06), frame)
	Craft.box(_street, Vector3(x, y + 0.3, 0.16), Vector3(1.3, 0.066, 0.06), frame)
	Craft.box(_street, Vector3(x, y - 1.01, 0.10), Vector3(1.68, 0.14, 0.34), TRIM)


func _shop_door(x: float, timber: Color, glass: Color, glow: float) -> void:
	Craft.box(_street, Vector3(x, 1.56, 0.07), Vector3(1.66, 3.05, 0.15), timber)
	Craft.box(_street, Vector3(x, 1.79, 0.155), Vector3(1.31, 1.67, 0.04), glass, glow)
	Craft.box(_street, Vector3(x, 2.87, 0.155), Vector3(1.31, 0.26, 0.04), glass, glow)
	Craft.box(_street, Vector3(x, 0.54, 0.16), Vector3(1.27, 0.55, 0.12), timber.darkened(0.2))
	Craft.box(_street, Vector3(x, 1.8, 0.18), Vector3(0.05, 1.69, 0.08), timber)
	Craft.box(_street, Vector3(x, 2.12, 0.18), Vector3(1.31, 0.05, 0.08), timber)
	Craft.box(_street, Vector3(x + 0.68, 1.15, 0.25), Vector3(0.08, 0.32, 0.12), TRIM)
	Craft.box(_street, Vector3(x, 0.02, 0.27), Vector3(1.82, 0.13, 0.76), TRIM)


func _awning(x: float, height: float, span: float, first: Color, second: Color, old: bool) -> void:
	var count := roundi(span / 0.46)
	var width := span / count
	for i in count:
		var centre := x - span * 0.5 + width * (i + 0.5)
		var tint := first if i % 2 == 0 else second
		var sag := _rng.randf_range(0.0, 0.1) if old else 0.0
		var cloth := Craft.box(_street, Vector3(centre, height - sag, 0.54), Vector3(width, 0.08, 1.2), tint)
		cloth.rotation.x = 0.41 + 0.2 * sag
		if old and (i == 2 or i == count - 1):
			continue
		Craft.box(_street, Vector3(centre, height - 0.35 - sag, 1.08), Vector3(width, 0.22, 0.07), tint)
		Craft.ball(_street, Vector3(centre, height - 0.45 - sag, 1.08), Vector3(width, 0.26, 0.066), tint, 0.0, 8)


func _planter(x: float, radius: float) -> void:
	var at := Vector3(x, 0.62 * radius, 0.42)
	Craft.taper(_street, at, radius * 0.6, radius * 0.87, radius * 1.3, Color("985233"))
	Craft.taper(_street, at + Vector3.UP * (0.55 * radius), radius, radius, 0.18 * radius, Color("c47b49"))
	for i in 17:
		var angle := i * 2.4
		var leaf := Vector3(cos(angle), _rng.randf_range(0.84, 2.2), sin(angle))
		var sprig := Craft.ball(_street, at + leaf * radius * 0.55, Vector3(0.45, 1.48, 0.41) * radius,
			Color("62712d").lightened(_rng.randf_range(0, 0.19)), 0.0, 5)
		sprig.rotation = Vector3(0.71 * sin(angle), 0, -0.71 * cos(angle))


func _neighbours() -> void:
	var wood := Color("4e392c")
	var slate := Color("3e4149")
	for x in [-7.3, 7.075, 10.9, 23.5]:
		var wall := Color("b08066") if x <= 8 else Color("585763")
		var width: float = {7.075: 3.65, 10.9: 4.0}.get(x, 4.8)
		Craft.box(_street, Vector3(x, 4.5, -0.43), Vector3(width, 9.0, 0.82), wall)
		Craft.box(_street, Vector3(x, 0.23, 0.08), Vector3(width, 0.46, 0.2), wall.darkened(0.4))
		for y in [3.32, 6.42]:
			Craft.box(_street, Vector3(x, y, 0.1), Vector3(width, 0.2, 0.32), wall.lightened(0.1))
		for dx in [-0.99, 0.99]:
			_window(x + dx, 4.97, wood, Color("444353"))
		Craft.rod(_street, Vector3(x - 1.77, 0, 0.19), Vector3(x - 1.77, 8, 0.19), 0.074, IRON)
		if x < 8:
			_window(x - 0.9, 1.86, wood, Color("a67051"), 0.25)
			_shop_door(x + 0.76, Color("4c5a52"), Color("674642"), 0.35)
			_awning(x - 0.86, 3.15, 1.9, Color("526355"), Color("c2a872"), false)
			_planter(x - 0.81, 0.41)
		else:
			_window(x + 0.79, 1.85, slate, Color("20212a"))
			_shop_door(x - 0.78, slate, Color("171926"), 0.0)
			_board(x + 0.8, 1.75, 1.8, -0.46)
			_board(x + 0.8, 2.13, 1.8, 0.3)
			for i in 24:
				var pos := Vector3(x + _rng.randf_range(-1.8, 1.8), _rng.randf_range(0.6, 3.3), 0.0)
				Craft.box(_street, pos, Vector3(_rng.randf_range(0.07, 0.37), 0.08, 0.048), wall.darkened(0.23))
	for x in [5.43, 9.06, 21.2]:
		var base := Vector3(x, 0.0, 2.03)
		Craft.taper(_street, base + Vector3.UP * 0.45, 0.16, 0.11, 0.90, IRON)
		Craft.taper(_street, base + Vector3.UP * 1.69, 0.068, 0.055, 3.38, IRON)
		Craft.taper(_street, base + Vector3.UP * 3.37, 0.12, 0.22, 0.18, IRON, 6)
		Craft.taper(_street, base + Vector3.UP * 3.62, 0.16, 0.22, 0.34, Color("f8c781") if x < 6 else slate, 6)
		Craft.taper(_street, base + Vector3.UP * 3.88, 0.3, 0.065, 0.25, IRON, 6)
		Craft.ball(_street, base + Vector3.UP * 4.06, Vector3.ONE * 0.15, IRON)


func _board(x: float, y: float, width: float, angle: float) -> void:
	var centre := Vector3(x, y, 0.34 + angle * 0.07)
	var plank := Craft.box(_street, centre, Vector3(width, 0.22, 0.044), Color("635046"))
	plank.rotation.z = angle
	for side: int in [-1, 1]:
		var end := Vector3(cos(angle), sin(angle), 0) * side * (width / 2.0 - 0.22)
		Craft.ball(_street, centre + end + Vector3.BACK * 0.025, Vector3.ONE * 0.04, IRON, 0.0, 5)


func _party_house() -> void:
	var stone := Color("716465")
	var trim := Color("817968")
	var ruby := Color("71312d")
	var pane := Color("111624")
	var glass_trim := Color("393544")
	Craft.box(_street, Vector3(PIZZA, 4.5, -0.43), Vector3(8.2, 9, 0.85), stone)
	for y in [0.30, 3.08, 5.54]:
		Craft.box(_street, Vector3(PIZZA, y, 0.1), Vector3(8.3, 0.29, 0.23), trim)
	for side: int in [-1, 1]:
		var door := PIZZA + side * 0.52
		Craft.box(_street, Vector3(door, 1.5, 0.18), Vector3(1.02, 2.95, 0.17), glass_trim)
		Craft.box(_street, Vector3(door, 1.76, 0.28), Vector3(0.84, 1.87, 0.04), pane)
		Craft.box(_street, Vector3(door, 0.45, 0.28), Vector3(0.84, 0.52, 0.05), IRON)
		var handle := Vector3(PIZZA + side * 0.16, 1.2, 0.36)
		Craft.rod(_street, handle - Vector3.UP * 0.23, handle + Vector3.UP * 0.23, 0.035, TRIM)
		for dy in [-0.22, 0.22]:
			Craft.box(_street, handle + Vector3.UP * dy, Vector3(0.06, 0.08, 0.16), TRIM)
		var x := PIZZA + side * 2.44
		Craft.box(_street, Vector3(x, 1.75, 0.12), Vector3(2.58, 2.43, 0.22), glass_trim)
		Craft.box(_street, Vector3(x, 1.75, 0.242), Vector3(2.39, 2.21, 0.036), pane)
		Craft.box(_street, Vector3(x, 2.41, 0.28), Vector3(2.36, 0.071, 0.07), glass_trim)
		for dx in [-0.7, 0.7]:
			Craft.box(_street, Vector3(x + dx, 1.75, 0.28), Vector3(0.065, 2.25, 0.07), glass_trim)
		for j in 5:
			var stripe := Vector3(x - 0.66 + j * 0.07, 2.02, 0.266)
			var sheen := Craft.box(_street, stripe, Vector3(0.038 + 0.012 * j, 1.64, 0.003), Color("1e2935"))
			sheen.rotation.z = -0.69
		Craft.box(_street, Vector3(x, 0.51, 0.25), Vector3(2.7, 0.145, 0.46), trim)
		var edge := PIZZA + 3.93 * side
		Craft.box(_street, Vector3(edge, 3.01, 0.19), Vector3(0.4, 6.02, 0.45), ruby)
		for j in range(3):
			Craft.box(_street, Vector3(edge + (j - 1) * 0.12, 2.85, 0.432), Vector3(0.057, 5.7, 0.08), TRIM)
		for y in [0.54, 3.07, 5.54]:
			Craft.box(_street, Vector3(edge, y, 0.24), Vector3(0.53, 0.23, 0.66), stone)
		for j in 4:
			var fan := Craft.box(_street, Vector3(PIZZA + side * (0.75 + j * 0.61), 5.44, 0.16),
				Vector3(0.52, 2.01 - 0.38 * j, 0.14), ruby)
			fan.rotation.z = -0.26 * side
	_awning(PIZZA, 3.44, 7.44, ruby, Color("a18c68"), true)
	_board(PIZZA - 2.48, 1.06, 2.61, -0.24)
	_board(PIZZA - 2.72, 1.56, 2.47, 0.51)
	_board(PIZZA + 3.29, 1.41, 1.4, -0.85)
	_marquee()
	_bunting(PIZZA - 3.65, PIZZA - 1.04, 2.52)
	_bunting(PIZZA + 1.0, PIZZA + 3.7, 2.6)
	_lamp(Vector3(PIZZA - 2.6, 3.4, 2.26), Color("87aabc"), 5.2, 0.95)


func _marquee() -> void:
	var board := Craft.joint(_street, Vector3(PIZZA, 4.35, 0.56))
	board.rotation.z = -0.085
	var brass := Color("be9358")
	var enamel := Color("30494a")
	for side: int in [-1, 1]:
		Craft.rod(_street, Vector3(PIZZA + side * 2.1, 5.69, 0.07), Vector3(PIZZA + side * 2.1, 5.05, 0.57), 0.037, IRON)
	Craft.box(board, Vector3.ZERO, Vector3(6.44, 1.69, 0.26), IRON)
	Craft.box(board, Vector3(0, 0, 0.14), Vector3(6.28, 1.55, 0.13), brass)
	Craft.box(board, Vector3(0, 0, 0.22), Vector3(6.16, 1.44, 0.08), enamel)
	_sign_text(board, Vector3(0.71, 0.236, 0.31), "PIZZA", 0.88)
	_sign_text(board, Vector3(0.71, -0.448, 0.31), "P A R T Y   S H O W", 0.26)
	# A clockwork sun holding a slice above the old ticket windows.
	var motif := Craft.joint(board, Vector3(-1.91, 0.11, 0.36))
	motif.rotation.z = 0.23
	for i in 12:
		var angle := i * TAU / 12
		var tooth := Craft.box(motif, Vector3(cos(angle), sin(angle), 0) * 0.86,
			Vector3(0.23, 0.24, 0.11), brass)
		tooth.rotation.z = angle
	_disk(motif, Vector3.ZERO, 0.85, brass)
	_disk(motif, Vector3(0, 0, 0.075), 0.755, Color("823933"))
	var slice := Craft.taper(motif, Vector3(0, -0.037, 0.16), 0.018, 0.60, 1.07, Color("e6ad57"), 6)
	slice.scale.z = 0.13
	Craft.ball(motif, Vector3(0, 0.46, 0.21), Vector3(1.19, 0.26, 0.12), Color("b66a39"))
	for spot in [Vector3(-0.19, 0.25, 0.25), Vector3(0.19, 0.22, 0.25), Vector3(-0.035, -0.102, 0.25)]:
		_disk(motif, spot, 0.107, Color("8b3125"))
	for i in 56:
		var x := _rng.randf_range(-2.95, 2.96)
		var y := _rng.randf_range(-0.71, 0.71)
		var chip := Vector3(_rng.randf_range(0.03, 0.14), _rng.randf_range(0.014, 0.044), 0.008)
		Craft.box(board, Vector3(x, y, 0.265), chip, Color("634f43"))
	for y in [-0.778, 0.778]:
		for i in range(-11, 12):
			var place := Vector3(i * 0.268, y, 0.266)
			_disk(board, place, 0.066, IRON)
			if i in [-8, -4, 3, 10]:
				continue
			Craft.ball(board, place + Vector3.BACK * 0.038, Vector3.ONE * 0.098, Color("918270"), 0.0, 6)
	_bulb = Craft.ball(board, Vector3(1.61, -0.778, 0.32), Vector3.ONE * 0.116, Color("ffbb60"), 1.3, 6)
	_bulb_light = _lamp(Vector3(PIZZA + 1.5, 3.46, 1.10), Color("ffa248"), 1.2, 0.5)
	Craft.batch(motif)
	Craft.batch(board)


func _disk(parent: Node3D, pos: Vector3, radius: float, paint: Color) -> void:
	var disk := Craft.taper(parent, pos, radius, radius, 0.075, paint, 16)
	disk.rotation.x = PI * 0.5


func _sign_text(board: Node3D, pos: Vector3, words: String, size: float) -> void:
	var letters := Label3D.new()
	letters.font = SIGN_FONT
	letters.font_size = 128
	letters.pixel_size = size / 128.0
	letters.outline_size = 0
	letters.modulate = Color("d6b575")
	letters.text = words
	letters.position = pos
	board.add_child(letters)


func _bunting(left: float, right: float, y: float) -> void:
	var anchor := Vector3(left, y, 0.48)
	for index in range(1, 9):
		var t := index / 8.0
		var pos := Vector3(lerpf(left, right, t), y - 0.45 * sin(t * PI), 0.48)
		Craft.rod(_street, anchor, pos, 0.013, Color("80755b"), 4)
		if index not in [2, 6]:
			var color := Color("9d4736") if index % 2 == 0 else Color("ba9956")
			var pennant := Craft.taper(_street, anchor.lerp(pos, 0.5) + Vector3.DOWN * 0.15, 0, 0.139, 0.31, color, 4)
			pennant.scale.z = 0.2
			pennant.rotation.z = (pos.y - anchor.y) * 1.75
		anchor = pos


func _pavement() -> void:
	Craft.box(_street, Vector3(9, -0.17, 6), Vector3(37, 0.15, 13), Color("383136"))
	for column in range(-8, 24):
		for row in 3:
			var at := Vector3(column * 1.13 + (row % 2) * 0.55, -0.072, row * 0.74 + 0.32)
			var tone := Color("857872") if column < 8 else Color("595764")
			Craft.box(_street, at, Vector3(1.118, 0.134, 0.732), tone.darkened(0.026 * (column % 4)))
		Craft.box(_street, Vector3(column * 1.13, -0.1, 2.29), Vector3(1.12, 0.2, 0.23), Color("746d6d"))
	for i in 114:
		var at := Vector3(_rng.randf_range(6.1, 22.0), 0.0, _rng.randf_range(0.65, 2.3))
		var chip := Craft.box(_street, at, Vector3(_rng.randf_range(0.03, 0.17), 0.012, 0.068),
			Color("785e4a") if i % 4 else Color("a39277"))
		chip.rotation.y = _rng.randf() * PI
