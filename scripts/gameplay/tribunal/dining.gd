extends Node3D

const Craft := preload("res://scripts/gameplay/tribunal/craft.gd")
const IRON := Color("292932")
const PAPER := Color("d4bc97")
const RUSSET := Color("8c4133")
const BRASS := Color("c09253")
const PINE := Color("36605d")
const GLASS := Color("172834")
const VIOLET := Color("664063")

var aisle: Node3D


func _ready() -> void:
	for side: float in [-1.0, 1.0]:
		_party_table(Vector3(3.66 * side, 0, 8.13), 0.08 * side)
		_party_table(Vector3(3.42 * side, 0, 12.76), -0.14 * side)
		_chair(Vector3(side * 3.05, 0, 6.42), 0.11 * side)
		_chair(Vector3(side * 4.57, 0, 6.64), 0.34 * side)
		_chair(Vector3(side * 3.8, 0, 9.19), 0.35 * side)
		_chair(Vector3(side * 2.32, 0, 11.6), 0.55 * side)
		_chair(Vector3(side * 4.45, 0, 11.45), -0.23 * side)
	_chair(Vector3(-1.6, 0.36, 10.14), -0.53, true)
	aisle = Craft.joint(self, Vector3.ZERO)
	_decorations()
	_cabinet()
	_service_bay()
	_litter()
	Craft.batch(aisle)


func _chair(at: Vector3, yaw: float, fallen := false) -> void:
	var chair := Craft.joint(self, at)
	chair.rotation.y = yaw
	if fallen:
		chair.rotate_object_local(Vector3.RIGHT, -PI / 2.0)
	for side: float in [-1.0, 1.0]:
		for edge in [-1.0, 1.0]:
			var foot := Vector3(0.3 * side, 0.0, edge * 0.28)
			Craft.rod(chair, foot, foot * 0.86 + Vector3.UP * 0.49, 0.045, IRON, 6)
		Craft.rod(chair, Vector3(side * 0.25, 0.48, 0.28), Vector3(side * 0.25, 1.1, 0.37), 0.048, IRON)
	Craft.box(chair, Vector3(0, 0.5, 0), Vector3(0.69, 0.12, 0.64), RUSSET)
	Craft.box(chair, Vector3(0, 0.99, 0.35), Vector3(0.69, 0.28, 0.09), RUSSET).rotation.x = 0.15
	Craft.batch(chair)


func _party_table(at: Vector3, yaw: float) -> void:
	var table := Craft.joint(self, at)
	table.rotation.y = yaw
	for side: float in [-1.0, 1.0]:
		var leg := Vector3(0.92 * side, 0.43, 0)
		Craft.taper(table, leg, 0.09, 0.11, 0.86, IRON)
		Craft.taper(table, leg + Vector3.DOWN * 0.37, 0.44, 0.29, 0.1, IRON)
	Craft.box(table, Vector3(0, 0.88, 0), Vector3(3.48, 0.17, 1.58), PINE)
	Craft.box(table, Vector3(0, 0.936, 0), Vector3(3.49, 0.033, 1.59), BRASS)
	Craft.box(table, Vector3(0, 0.97, 0), Vector3(3.5, 0.013, 0.4), RUSSET)
	for i in 5:
		var plate := Vector3((i % 3 - 1) * 1.12, 1, 0.45 if i < 3 else -0.42)
		Craft.taper(table, plate, 0.159, 0.227, 0.047, PAPER, 11)
		Craft.taper(table, plate + Vector3.UP * 0.025, 0.17, 0.17, 0.009, BRASS, 11)
		Craft.taper(table, plate + Vector3.UP * 0.03, 0.15, 0.15, 0.009, PAPER, 11)
		if i == 2:
			continue
		var cup := plate + Vector3(-0.34, 0.084, -0.12)
		Craft.taper(table, cup, 0.075, 0.1, 0.214, RUSSET, 8)
		Craft.taper(table, cup + Vector3.UP * 0.09, 0.103, 0.105, 0.03, PAPER, 8)
		Craft.taper(table, cup + Vector3.UP * 0.11, 0.088, 0.088, 0.01, IRON, 8)
	for i in [-1, 1]:
		var hat := Vector3(i * 0.73, 1.16, 0.02)
		Craft.taper(table, hat, 0.16, 0.007, 0.37, BRASS, 8)
		Craft.taper(table, hat + Vector3.DOWN * 0.075, 0.127, 0.09, 0.08, VIOLET, 8)
		Craft.ball(table, hat + Vector3.UP * 0.2, Vector3.ONE * 0.085, PAPER)
	Craft.batch(table)


func _litter() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 5219
	for piece in 62:
		var at := Vector3(rng.randf_range(-5.0, 4.3), 0.005, rng.randf_range(4.6, 12.5))
		var paper: Color = [RUSSET, BRASS, VIOLET, PAPER][piece % 4]
		var scrap := Craft.box(aisle, at, Vector3(0.06, 0.008, rng.randf_range(0.09, 0.23)), paper)
		scrap.rotation.y = rng.randf_range(0, TAU)
	for i in 3:
		var cup := Vector3(-1.23 + i * 1.78, 0.103, 6.3 + i * 1.61)
		Craft.taper(aisle, cup, 0.075, 0.106, 0.22, RUSSET).rotation.z = 1.42
		Craft.taper(aisle, cup + Vector3.LEFT * 0.098, 0.108, 0.111, 0.032, PAPER).rotation.z = 1.42
	Craft.taper(aisle, Vector3(0.63, 0.025, 9.68), 0.17, 0.23, 0.05, PAPER)


func _decorations() -> void:
	var previous := Vector3(-9.8, 4.51, 7.17)
	for i in 22:
		var t := (i + 1.0) / 22.0
		var point := Vector3(-9.8 + 15.32 * t, 4.51 - 1.61 * sin(t * PI) - 0.4 * t, 7.17 + t)
		Craft.rod(aisle, previous, point, 0.022, IRON, 5)
		if i not in [4, 12, 13]:
			var tint: Color = [BRASS, PINE, VIOLET, RUSSET][i % 4]
			var flag := Craft.taper(aisle, (previous + point) / 2.0 + Vector3.DOWN * 0.218, 0.002, 0.32, 0.46, tint, 4)
			flag.scale.z = 0.11
			flag.rotation.z = atan2(point.y - previous.y, point.x - previous.x)
		previous = point
	# A party garland has snagged on the table.
	var snag := Vector3(-2.95, 3.0, 7.6)
	for i in 5:
		var point := snag + Vector3(-0.13, -0.33, -0.02)
		Craft.rod(aisle, snag, point, 0.026, PAPER, 5)
		Craft.box(aisle, point, Vector3(0.2, 0.2, 0.023), BRASS if i % 2 else RUSSET).rotation.z = PI / 4
		snag = point
	for bay in 3:
		var center := Vector3(-10.32, 3.44, 3 + 4 * bay)
		Craft.box(aisle, center, Vector3(0.15, 2.85, 3.2), IRON)
		for col in [-1, 1]:
			for row in [-1, 1]:
				var pane := center + Vector3(0.043, row * 0.682, col * 0.75)
				Craft.box(aisle, pane, Vector3(0.109, 1.27, 1.39), Color("7ea4bd"), 0.34)
		var slat := Craft.box(aisle, center + Vector3(0.19, -0.36, 0), Vector3(0.12, 0.31, 3.6), Color("674838"))
		slat.rotation.x = 0.31
	var fill := OmniLight3D.new()
	fill.position = Vector3(-6.65, 3.66, 8.9)
	fill.light_color = Color("99bcf5")
	fill.light_energy = 2.43
	fill.omni_range = 10.5
	fill.omni_attenuation = 0.4
	aisle.add_child(fill)


func _cabinet() -> void:
	var cabinet := Craft.joint(aisle, Vector3(-4.13, 0, 3.26))
	cabinet.rotation.y = 0.32
	Craft.box(cabinet, Vector3(0, 1.13, 0), Vector3(1.49, 2.26, 1.12), PINE)
	Craft.box(cabinet, Vector3(0, 2.41, 0.15), Vector3(1.61, 0.49, 1.56), RUSSET)
	Craft.box(cabinet, Vector3(0, 2.41, 0.95), Vector3(1.4, 0.33, 0.04), BRASS)
	for i in range(-2, 3):
		var tile := Vector3(0.266 * i, 2.41, 0.987)
		Craft.box(cabinet, tile, Vector3(0.17, 0.17, 0.04), PINE).rotation.z = PI / 4
	Craft.box(cabinet, Vector3(0, 1.56, 0.58), Vector3(1.32, 1.06, 0.16), IRON)
	Craft.box(cabinet, Vector3(0, 1.56, 0.63), Vector3(1.15, 0.85, 0.12), GLASS)
	Craft.box(cabinet, Vector3(0, 1.01, 0.62), Vector3(1.5, 0.2, 0.85), RUSSET)
	Craft.taper(cabinet, Vector3(-0.3, 1.2, 0.87), 0.04, 0.04, 0.24, IRON)
	Craft.ball(cabinet, Vector3(-0.3, 1.34, 0.87), Vector3.ONE * 0.17, RUSSET)
	for i in 3:
		Craft.taper(cabinet, Vector3(i * 0.18 + 0.11, 1.12, 0.87), 0.069, 0.069, 0.07, BRASS)
	Craft.batch(cabinet)


func add_poster(wall: Node3D) -> void:
	# Faded birthday poster with a cake and three candles.
	var poster := Craft.joint(wall, Vector3(-7.71, 2.7, -0.02))
	poster.rotation.z = -0.14
	Craft.box(poster, Vector3.ZERO, Vector3(2.98, 4.03, 0.04), PAPER)
	Craft.box(poster, Vector3.BACK * 0.03, Vector3(2.77, 3.8, 0.04), PINE)
	for i in 3:
		var tier := Vector3(0, -0.98 + 0.46 * i, 0.085)
		Craft.box(poster, tier, Vector3(2.24 - i * 0.47, 0.41, 0.035), RUSSET)
		Craft.box(poster, tier + Vector3.UP * 0.16, Vector3(2.24 - i * 0.47, 0.12, 0.05), PAPER)
		var candle := Vector3((i - 1) * 0.41, 0.53, 0.078)
		Craft.box(poster, candle, Vector3(0.16, 0.63, 0.04), VIOLET)
		Craft.box(poster, candle + Vector3.UP * 0.59, Vector3(0.23, 0.23, 0.04), BRASS).rotation.z = PI / 4
	Craft.batch(poster)


func _service_bay() -> void:
	var desk := Craft.joint(aisle, Vector3(9.8, 0, 6.6))
	desk.rotation.y = -PI / 2.0
	Craft.box(desk, Vector3(0, 1.04, 0.12), Vector3(4.6, 0.13, 1.52), RUSSET)
	Craft.box(desk, Vector3(0, 0.49, 0.08), Vector3(4.4, 0.98, 1.27), IRON)
	for side: float in [-1.0, 1.0]:
		Craft.box(desk, Vector3(side * 2.16, 1.81, 0.08), Vector3(0.15, 3.62, 1.38), BRASS)
		Craft.box(desk, Vector3(side * 1.62, 1.79, 0.18), Vector3(0.87, 1.4, 0.86), IRON)
		for i in 6:
			Craft.box(desk, Vector3(side * 1.62, 1.26 + i * 0.19, 0.63), Vector3(0.6, 0.054, 0.03), PINE)
	for i in 2:
		var tv := Vector3(i - 0.53, 1.58, 0.13)
		Craft.box(desk, tv, Vector3(0.96, 0.96, 0.95), Color("87776c"))
		Craft.box(desk, tv + Vector3(0, 0.068, 0.46), Vector3(0.83, 0.66, 0.12), IRON)
		Craft.box(desk, tv + Vector3(0, 0.068, 0.52), Vector3(0.75, 0.58, 0.066), GLASS)
		for key in 4:
			Craft.box(desk, tv + Vector3(0.115 * key - 0.32, -0.35, 0.48), Vector3(0.08, 0.06, 0.04), IRON)
	Craft.box(desk, Vector3(0, 2.61, 0.06), Vector3(4.42, 0.11, 1.35), RUSSET)
	for i in 3:
		var spool := Vector3(0.59 * i - 0.57, 2.95, 0.34)
		Craft.taper(desk, spool, 0.283, 0.283, 0.46, IRON).rotation.x = PI / 2
		Craft.taper(desk, spool + Vector3.BACK * 0.226, 0.311, 0.311, 0.048, BRASS).rotation.x = PI / 2
		Craft.taper(desk, spool + Vector3.BACK * 0.261, 0.115, 0.115, 0.028, IRON).rotation.x = PI / 2
	for i in 4:
		var previous := Vector3(-1.21 + 0.57 * i, 1.16, 0.63)
		for j in 12:
			var t := (j + 1.0) / 12
			var at := Vector3(-1.21 + 0.57 * i + t * 0.89, 1.163 - sin(PI * t) * (0.58 + i * 0.12), 1.02 + i * 0.03)
			Craft.rod(desk, previous, at, 0.029, IRON if i % 2 == 0 else RUSSET, 5)
			previous = at
	Craft.batch(desk)
	for i in 8:
		var fold := Vector3(7.89 + i * 0.29, 2.98, 2.33)
		Craft.taper(aisle, fold, 0.21, 0.24, 5.7, Color("41172d") if i % 2 == 0 else Color("30182c"), 6)
