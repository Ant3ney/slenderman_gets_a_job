extends Node3D

const Craft := preload("res://scripts/gameplay/tribunal/craft.gd")
const IRON := Color("231e29")
const SLATE := Color("4d4d55")
const STONE := [Color("605d63"), Color("686066"), Color("6a6467"), Color("535461")]
const MID := 7.5

var depths: Node3D
var _dark: MeshInstance3D


func _ready() -> void:
	_arch(self, Vector3(MID, 0, 0), 1.47, 2.63)
	_lantern(self, Vector3(9.46, 2.54, 0.24))
	Craft.box(self, Vector3(MID, -0.7, -16), Vector3(12, 6.6, 0.3), IRON)
	Craft.box(self, Vector3(MID, 3.99, -12.0), Vector3(13, 0.35, 10.0), IRON)
	Craft.box(self, Vector3(MID, 4.08, -3.5), Vector3(3, 0.35, 7.1), IRON)
	Craft.batch(self)
	_dark = Craft.box(self, Vector3(MID, 1, -1.29), Vector3(3.6, 7, 0.02), Color("161420"))
	depths = Craft.joint(self, Vector3.ZERO)
	_stairs()
	_chamber()
	Craft.batch(depths)


func show_chamber(active: bool) -> void:
	depths.visible = active
	_dark.visible = not active


func _arch(parent: Node3D, base: Vector3, radius: float, rise: float) -> void:
	for side: float in [-1.0, 1.0]:
		for level in 5:
			var at := Vector3(side * radius, (level + 0.5) * rise / 5, 0)
			Craft.box(parent, base + at, Vector3(0.42, rise / 5 - 0.018, 0.54), STONE[level % 4])
		for y in [0.15, rise]:
			Craft.box(parent, base + Vector3(radius * side, y, 0), Vector3(0.6, 0.22, 0.7), SLATE)
	for index in range(-5, 6):
		var angle := index * PI / 11
		var at := base + Vector3(sin(angle) * radius, rise + cos(angle) * radius, 0)
		var stone := Vector3(radius * 0.297, 0.44, 0.54)
		if index == 0:
			stone = Vector3(0.42, 0.65, 0.71)
		Craft.box(parent, at, stone, STONE[absi(index) % 4]).rotation.z = -angle


func _lantern(parent: Node3D, at: Vector3) -> void:
	for offset in [-0.24, 0.24]:
		Craft.taper(parent, at + Vector3.UP * offset, 0.21, 0.21, 0.09, IRON, 6)
	Craft.taper(parent, at, 0.14, 0.14, 0.42, Color("ffb455"), 6, 1.15)
	for i in 4:
		var angle := i * PI / 2.0
		var bar := at + Vector3(cos(angle), 0, sin(angle)) * 0.15
		Craft.taper(parent, bar, 0.019, 0.019, 0.47, IRON, 4)
	var pool := OmniLight3D.new()
	parent.add_child(pool)
	pool.position = at + Vector3(0, 0, 0.29)
	pool.light_color = Color("ffab57")
	pool.omni_range = 3.6
	pool.omni_attenuation = 0.68
	pool.light_energy = 1.55


func _stairs() -> void:
	for i in 20:
		var step := Vector3(MID, -(i + 1.0) * 0.175, -(i + 0.5) * 0.35)
		Craft.box(depths, step, Vector3(3.1, 0.34, 0.36), STONE[i % 4])
	for side: float in [-1.0, 1.0]:
		var x := MID + side * 1.68
		Craft.box(depths, Vector3(x, 0.1, -3.54), Vector3(0.31, 7.8, 7.15), IRON)
		for row in 10:
			for bay in 6:
				var block := Vector3(x, 3.62 - 0.76 * row, -0.61 - 1.25 * bay)
				Craft.box(depths, block, Vector3(0.38, 0.749, 1.23), STONE[(bay + 3 * row) % 4])
		var rail := Vector3(MID + side * 1.36, 0.86, 0)
		Craft.rod(depths, rail, rail + Vector3(0, -3.5, -7), 0.067, IRON)
		for step in 8:
			var at := rail + Vector3(0, -0.5 * step, -step)
			Craft.taper(depths, at + Vector3.DOWN * 0.45, 0.055, 0.055, 0.91, IRON, 5)
	_lantern(depths, Vector3(6.27, 0.38, -3.7))
	_arch(depths, Vector3(MID, -3.5, -7), 1.61, 2.75)


func _chamber() -> void:
	Craft.box(depths, Vector3(MID, -3.63, -12), Vector3(14, 0.26, 10), SLATE)
	for row in 8:
		for bay in 10:
			var x := MID + (bay - 4.5) * 1.45
			if absf(x - MID) < 2.6 and row < 6:
				continue
			var at := Vector3(x, row * 0.81 - 3.1, -15.65)
			Craft.box(depths, at, Vector3(1.42, 0.79, 0.54), STONE[(bay + row) % 4])
	for side: float in [-1.0, 1.0]:
		var x := MID + side * 6.56
		Craft.box(depths, Vector3(x, -0.5, -11.55), Vector3(0.5, 6.4, 9.1), SLATE)
		for bay in 3:
			var post := Vector3(MID + side * (3.62 + bay * 0.51), -0.35, -8.4 - 2.96 * bay)
			Craft.taper(depths, post, 0.49, 0.38, 6.3, Color("4c4856"), 8)
			for y in [-2.89, -2.58, 1.76, 2.22]:
				Craft.box(depths, post + Vector3.UP * y, Vector3(1.25, 0.32, 1.25), STONE[bay])
		_lantern(depths, Vector3(MID + side * 3.86, -0.25, -10.9))
	var gate := Vector3(MID, -3.5, -15.47)
	_arch(depths, gate, 2.7, 2.57)
	Craft.box(depths, gate + Vector3(0, 2.4, -0.24), Vector3(5.7, 4.8, 0.15), Color("6f2434"), 0.23)
	for side: float in [-1.0, 1.0]:
		var corner := gate + Vector3(side * 2.72, 4.82, -0.085)
		Craft.box(depths, corner, Vector3(1.53, 2.57, 0.24), SLATE).rotation.z = side * 0.71
	for i in range(-7, 8):
		Craft.taper(depths, gate + Vector3(i * 0.37, 2.5, -0.1), 0.056, 0.056, 5, IRON, 5)
	for y in [1.29, 2.74, 3.0]:
		Craft.box(depths, gate + Vector3(0, y, 0), Vector3(5.8, 0.12, 0.15), IRON)
	var spill := OmniLight3D.new()
	depths.add_child(spill)
	spill.position = Vector3(MID, -0.71, -14.71)
	spill.light_color = Color("ff4840")
	spill.light_energy = 2.15
	spill.omni_range = 6.8
	spill.omni_attenuation = 0.5
