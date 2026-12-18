extends Node3D

const Craft := preload("res://scripts/gameplay/tribunal/craft.gd")
const Dining := preload("res://scripts/gameplay/tribunal/dining.gd")
const Cellar := preload("res://scripts/gameplay/tribunal/cellar.gd")
const BRASS := Color("b2884e")
const GILT := Color("dfb966")
const PLUM := Color("411f31")
const VELVET := Color("833143")
const IRON := Color("282732")
const BACKDROP := Color("304254")
const STAIRS_X := 7.5

var _dining := Dining.new()
var _cellar := Cellar.new()
var _key: SpotLight3D
var _wings: Array[SpotLight3D] = []
var _footlights: Array[OmniLight3D] = []
var _curtain: Node3D
var _bulbs: Array[StandardMaterial3D] = []


func _ready() -> void:
	_floor_and_walls()
	_stage()
	_proscenium()
	_wear()
	_practicals()
	_dining.add_poster(self)
	add_child(_dining)
	add_child(_cellar)
	Craft.batch(self)


func _floor_and_walls() -> void:
	var tile := 1.2
	for row in 16:
		for col in range(-9, 9):
			var at := Vector3((col + 0.5) * tile, -0.056, (row + 0.5) * tile)
			var glaze := Color("53535b") if (row + col) % 2 == 0 else Color("343541")
			Craft.box(self, at, Vector3(1.19, 0.11, 1.19), glaze)
	Craft.box(self, Vector3(0, -0.11, 9.6), Vector3(21.6, 0.1, 19.2), IRON)
	for side: float in [-1.0, 1.0]:
		Craft.box(self, Vector3(side * 10.55, 4.5, 9), Vector3(0.3, 9, 20), Color("63535a"))
		Craft.box(self, Vector3(side * 10.4, 0.82, 9), Vector3(0.1, 1.65, 20), BACKDROP)
		Craft.box(self, Vector3(side * 10.3, 1.64, 9), Vector3(0.2, 0.1, 20), BRASS)
		for z in [1, 5, 9, 13, 17]:
			Craft.box(self, Vector3(side * 10.2, 4.5, z), Vector3(0.36, 9, 0.3), PLUM)
	Craft.box(self, Vector3(0, 4.5, 19), Vector3(21, 9, 0.35), Color("443e4b"))
	Craft.box(self, Vector3(-8.2, 4.5, -0.35), Vector3(4.6, 9, 0.5), Color("5f4947"))
	Craft.box(self, Vector3(9.7, 4.5, -0.35), Vector3(1.4, 9, 0.5), Color("5f4947"))
	Craft.box(self, Vector3(STAIRS_X, 6.5, -0.35), Vector3(3.1, 5, 0.5), Color("514248"))
	for height in [7.16, 8.82]:
		Craft.box(self, Vector3(0, height, 0.02), Vector3(21, 0.26, 0.55), IRON)
	var ceiling := Craft.box(self, Vector3(0, 8.89, 6), Vector3(22, 0.2, 18), IRON)
	ceiling.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ceiling.set_meta("moving", true)
	for side: float in [-1.0, 1.0]:
		var cable := Vector3(side * 6, 8.6, 0.4)
		for segment in 8:
			var t := (segment + 1.0) / 8
			var next := Vector3(side * (6 - 5.2 * t), 8.6 - 1.49 * sin(PI * t), 0.4)
			Craft.rod(self, cable, next, 0.046, IRON, 5)
			cable = next


func _stage() -> void:
	Craft.box(self, Vector3(0, 0.51, -2.1), Vector3(12, 1.1, 4.1), PLUM)
	for i in 11:
		var wood := Color("774737") if i % 2 == 0 else Color("865642")
		Craft.box(self, Vector3(0, 1.12, -0.17 - i * 0.38), Vector3(12, 0.16, 0.373), wood)
	for y in [0.12, 0.94, 1.09]:
		Craft.box(self, Vector3(0, y, 0.01), Vector3(12, 0.07, 0.15), BRASS)
	for i in range(-4, 5):
		Craft.box(self, Vector3(i * 1.28, 0.52, -0.025), Vector3(1.2, 0.7, 0.08), VELVET)
		Craft.box(self, Vector3(i * 1.28, 0.52, 0.04), Vector3(0.21, 0.21, 0.08), BRASS).rotation.z = PI / 4.0
	Craft.box(self, Vector3(0, 4.8, -4.4), Vector3(12.2, 9.6, 0.32), BACKDROP)
	# Tarnished sunburst behind the conductor, framed by the side drapes.
	for i in range(-8, 9):
		var angle := i * PI / 16.0
		var ray := Vector3(sin(angle), cos(angle), 0)
		var center := Vector3(0, 1.12, -4.17)
		Craft.rod(self, center + ray, center + ray * 5.4, 0.034, BRASS, 5)
		Craft.box(self, center + ray * 4.35, Vector3(0.19, 0.19, 0.085), GILT).rotation.z = PI / 4.0 - angle
		if i % 2 == 0:
			Craft.taper(self, center + ray * 2.35, 0.018, 0.24, 2.55, Color("736148"), 4).rotation.z = -angle
	for side: float in [-1.0, 1.0]:
		Craft.box(self, Vector3(side * 6.04, 4.6, -2.17), Vector3(0.15, 9.2, 4.5), PLUM)
		for i in 10:
			var base := Vector3(side * (3.3 + 0.28 * i), 1.19, -3.95 + 0.05 * i)
			var crown := Vector3(side * (2.0 + 0.42 * i), 6.7, -3.84)
			Craft.rod(self, base, crown, 0.3, VELVET if i % 2 == 1 else PLUM, 6)
		# Old vertical speaker stacks in the wings.
		var stack := Vector3(side * 5.0, 2.27, -1.93)
		Craft.box(self, stack, Vector3(1.15, 2.1, 0.94), IRON)
		for elevation in [-0.46, 0.46]:
			var speaker := stack + Vector3(0, elevation, 0.5)
			_disc(speaker, 0.425, Color("635546"))
			_disc(speaker + Vector3.BACK * 0.04, 0.36, Color("181b25"))
			_disc(speaker + Vector3.BACK * 0.08, 0.16, Color("48383d"))


func _disc(at: Vector3, radius: float, color: Color) -> void:
	Craft.taper(self, at, radius, radius, 0.055, color, 12).rotation.x = PI / 2.0


func _wear() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 774
	for i in 43:
		var at := Vector3(rng.randf_range(-5.3, 5.3), rng.randf_range(0.2, 0.8), 0.021)
		var scar := Vector3(rng.randf_range(0.03, 0.17), rng.randf_range(0.02, 0.071), 0.011)
		Craft.box(self, at, scar, Color("67343e") if i % 3 else Color("975447"))
	for i in 15:
		var at := Vector3(rng.randf_range(-5.3, 5.3), 1.09, 0.091)
		Craft.box(self, at, Vector3(rng.randf_range(0.11, 0.43), 0.051, 0.017), Color("805737"))
	var cord := Vector3(-4.86, 5.6, 0.23)
	for point: Vector3 in [Vector3(-4.65, 4.43, 0.2), Vector3(-4.35, 4.16, 0.1),
			Vector3(-3.91, 4.32, 0.04), Vector3(-3.52, 5.54, -0.22)]:
		Craft.rod(self, cord, point, 0.025, IRON, 5)
		cord = point
	for side: float in [-1.0, 1.0]:
		for i in 7:
			var mark := Vector3(side * (4.84 + 0.11 * i), 1.28, 0.066)
			var length := rng.randf_range(0.09, 0.41)
			Craft.taper(self, mark, 0, 0.11, length, PLUM, 4)


func _proscenium() -> void:
	Craft.box(self, Vector3(0, 7.5, -0.35), Vector3(12.1, 4.45, 0.4), PLUM)
	for side: float in [-1.0, 1.0]:
		var post := Vector3(side * 5.76, 3.5, -0.14)
		Craft.box(self, post, Vector3(0.61, 7, 0.48), Color("512e33"))
		for y in [0.3, 1.04, 4.94, 5.83]:
			Craft.box(self, Vector3(post.x, y, post.z), Vector3(0.71, 0.18, 0.67), BRASS)
		for i in 6:
			var fold := side * (4.63 + i * 0.18)
			var tie := Vector3(side * 5.49 + i * side * 0.035, 2.64, -0.13)
			var cloth := VELVET if i % 2 == 0 else Color("632033")
			Craft.rod(self, Vector3(fold - side * 0.6, 5.84, -0.1), tie, 0.23, cloth, 6)
			Craft.rod(self, tie, Vector3(fold, 1.24, -0.1), 0.2, cloth, 6)
		Craft.taper(self, Vector3(side * 5.55, 2.66, -0.13), 0.34, 0.34, 0.18, GILT)
		Craft.rod(self, Vector3(side * 5.33, 2.68, 0.14), Vector3(side * 5.01, 2.19, 0.14), 0.036, BRASS)
		Craft.taper(self, Vector3(side * 5.01, 2.07, 0.14), 0.1, 0.03, 0.25, GILT)
	for i in 39:
		var x := (i - 19) * 0.295
		var hem := 5.17 + 0.34 * (1.0 - cos(x * TAU / 3.84))
		var pleat := Color("962e42") if i % 2 else VELVET
		Craft.taper(self, Vector3(x, (hem + 6.42) * 0.5, 0), 0.23, 0.22, 6.42 - hem, pleat, 6)
		Craft.taper(self, Vector3(x, hem, 0), 0.23, 0.23, 0.075, BRASS, 6)
	for y in [6.3, 6.75]:
		Craft.box(self, Vector3(0, y, 0.11), Vector3(12.1, 0.11, 0.48), BRASS)
	_curtain = Craft.joint(self, Vector3(0, 0, -0.29))
	for i in 34:
		var fold := Color("66273a") if i % 2 else Color("8e3641")
		Craft.taper(_curtain, Vector3((i - 16.5) * 0.326, 3.18, 0), 0.25, 0.24, 4.38, fold, 6)
	Craft.batch(_curtain)


func _practicals() -> void:
	for i in 3:
		var bulb := Craft.material(Color("70534a"), 0.5).duplicate() as StandardMaterial3D
		bulb.emission_enabled = true
		bulb.emission = Color("ffbd6b")
		_bulbs.append(bulb)
	for i in range(-14, 15):
		var point := Vector3(i * 0.41, 6.51, 0.17)
		var lamp := Craft.ball(self, point, Vector3(0.19, 0.19, 0.15), Color("76625a"), 0, 6)
		if i not in [-13, -7, -6, 1, 4, 11]:
			lamp.set_meta("moving", true)
			lamp.material_override = _bulbs[absi(i) % 3]
			lamp.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_key = _spot(Vector3(0.6, 6.45, 2.9), Vector3(0, 2.75, -1), Color("ffbf74"), 20)
	for side: float in [-1.0, 1.0]:
		var rim := _spot(Vector3(4.9 * side, 5.2, 2.5), Vector3(3.6 * side, 1.65, -1), Color("99bfe1"), 35)
		_wings.append(rim)
		var foot := OmniLight3D.new()
		foot.position = Vector3(side * 3.2, 1.05, 0.21)
		foot.light_color = Color("ff5236")
		foot.omni_range = 7.5
		foot.omni_attenuation = 0.45
		add_child(foot)
		_footlights.append(foot)
		for x in [1.96, 3.65]:
			var shell := Vector3(x * side, 5.12, -0.55)
			Craft.rod(self, shell, shell + Vector3.UP * 1.0, 0.06, IRON)
			Craft.taper(self, shell, 0.21, 0.15, 0.43, IRON, 8)
			Craft.taper(self, shell + Vector3.DOWN * 0.23, 0.17, 0.16, 0.05, Color("a8845c"), 8, 0.18)


func _spot(origin: Vector3, target: Vector3, tint: Color, radius: float) -> SpotLight3D:
	var light := SpotLight3D.new()
	add_child(light)
	light.position = origin
	light.look_at(target)
	light.light_color = tint
	light.spot_angle = radius
	light.spot_range = 11.0
	light.spot_attenuation = 0.4
	light.spot_angle_attenuation = 0.6
	return light


func light_stage(shot: int, progress: float, reduced: bool) -> void:
	_curtain.visible = shot < 7
	_dining.visible = shot <= 9 or shot == 13
	_dining.aisle.visible = shot <= 6
	_cellar.show_chamber(shot == 15 or shot == 16)
	var rise := 1.0 if shot >= 9 else 0.0
	if shot == 8:
		rise = smoothstep(0.12, 0.76, progress)
	_key.light_energy = 1.65 * rise
	_key.spot_angle = 22.0 if shot < 12 else 26.0
	var ensemble := 1.0 if shot > 21 else 0.0
	if shot == 21:
		ensemble = smoothstep(0.0, 0.08, progress)
	var finale := clampf((shot - 25 + progress) / 5.0, 0, 1)
	if shot == 31:
		finale = 1.0 - smoothstep(0.2, 1.0, progress) * 0.72
	for index in _wings.size():
		var wing := _wings[index]
		var side := -1.0 if index == 0 else 1.0
		var sweep := 0.0 if reduced else sin(PI * finale)
		wing.look_at(Vector3(side * (3.6 - 2.15 * sweep), 1.65, -1 + 3.5 * finale))
		wing.light_energy = 0.35 + 0.86 * ensemble + 1.13 * finale
		_footlights[index].light_energy = 0.34 * ensemble + 1.8 * finale
	for i in _bulbs.size():
		var fade := 1.0 if shot < 9 else 0.0
		if shot == 9:
			fade = 1.0 - smoothstep(i * 0.08, i * 0.08 + 0.14, progress)
		_bulbs[i].emission_energy_multiplier = 0.36 * fade + 0.96 * finale


func tour(camera: Camera3D, shot: int, progress: float, reduced: bool) -> void:
	var time := 0.5 if reduced else smoothstep(0.0, 1.0, progress)
	var start: Vector3
	var end: Vector3
	var target: Vector3
	match shot:
		5:
			start = Vector3(-0.22, 1.37, 15.56)
			end = Vector3(0.32, 1.62, 9.4)
			target = Vector3(-1.98, 1.92, 4.0)
			camera.fov = 52
		6:
			if reduced:
				time = 0.32
			start = Vector3(7.21, 1.54, 9.41)
			end = Vector3(8.82, 1.66, 2.77)
			var pan := smoothstep(0.17, 0.7, time)
			target = Vector3(9.6, 1.49, 6.63).lerp(Vector3(6.4, 1.97, 0), pan)
			target.x += 1.45 * smoothstep(0.76, 1.0, time)
			start.x -= 2.6 * pan
			camera.fov = 53
		15:
			if progress < 0.34:
				time = smoothstep(0.0, 0.34, progress)
				if reduced:
					time = 0.0 if progress < 0.19 else 1.0
				start = Vector3(2.17, 2.9, 5.6)
				end = Vector3(7.4, 2.36, 1.36)
				target = Vector3(2.05, 2.5, -1).lerp(Vector3(7.5, -1.65, -5), time)
				camera.fov = 53
			else:
				time = 0.5 if reduced else smoothstep(0.34, 1.0, progress)
				start = Vector3(7.55, -0.19, -4.7)
				end = Vector3(7.5, -0.73, -5.18)
				target = Vector3(7.5, -2.05, -11.74).lerp(Vector3(7.5, -1.9, -9.4), time)
				camera.fov = 62
		16:
			if progress < 0.41:
				time = 0.92 if reduced else smoothstep(0.0, 0.41, progress)
				start = Vector3(7.65, 1.46, 1.1)
				end = Vector3(7.28, 1.42, 4.07)
				target = Vector3(7.5, -0.35, -3.54).lerp(Vector3(7.5, 1.31, -1.51), time)
				camera.fov = 55
			else:
				time = 0.85 if reduced else smoothstep(0.41, 1.0, progress)
				start = Vector3(-2.43, 3.6, 10.9)
				end = Vector3(0.11, 3.3, 13.85)
				target = Vector3(3.72, 1.99, 0.38).lerp(Vector3(0.5, 2.22, 0.48), time)
				camera.fov = 39
	camera.position = start.lerp(end, time)
	camera.look_at(target)
