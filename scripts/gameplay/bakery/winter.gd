extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const BARK := Color("#594841")
const SNOW := Color("#c5d4e0")
const PINE := Color("#304954")

var _shutter: Node3D
var _flakes: Node3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 6204
	var grove := Kit.new()
	grove.box(Vector3(0, -0.07, -7), Vector3(80, 0.12, 60), Color("#a0aec0"), Kit.STONE)
	for n in 120:
		var x := _rng.randf_range(-18, 18)
		var z := _rng.randf_range(-20, 2)
		if absf(x + 0.23 * z) < 3.2:
			continue
		_tree(grove, Vector3(x, 0, z), _rng.randf_range(3.6, 10.8))
		grove.oval(Vector3(x, -0.03, z), Vector3(1.28, 0.29, 0.99), SNOW, 6)
	_birch(grove, Vector3(-2.42, 0, -0.62), 1.26)
	_birch(grove, Vector3(2.98, 0, 0.29), 1.4)
	for i in 14:
		var edge := -1.0 if i % 2 else 1.0
		_birch(grove, Vector3(edge * (2.38 + sin(i * 8.0)) + 0.23 * i, 0, -2.7 - i),
			0.71 + 0.24 * sin(i))
	for i in 24:
		var x := sin(i * 0.31) * 0.33 + 0.21 * i
		for side: float in [-1.0, 1.0]:
			grove.oval(Vector3(x + 1.76 * side, -0.21, 0.79 - i), Vector3(
				_rng.randf_range(0.75, 1.26), _rng.randf_range(0.23, 0.39), 1.16), SNOW, 7)
	grove.lathe(Vector3(-1.67, 0, -0.27), [
		Vector3(0, 0.52, 0.58), Vector3(0.56, 0.44, 0.45)], 8, BARK, Kit.WOOD)
	for i in 9:
		_house(grove, Vector3(2.8 + 3.35 * (i - 4), -0.19, -17.5 - 1.27 * absf(i - 4)))
	for i in 9:
		var post := Vector3(1.59 + 0.22 * i, 0.45, -1.94 - 1.38 * i)
		grove.box(post, Vector3(0.116, 0.91, 0.118), BARK, Kit.WOOD)
		grove.oval(post + Vector3.UP * 0.46, Vector3(0.13, 0.054, 0.12), SNOW, 5)
		for y in [-0.17, 0.24]:
			grove.box(post + Vector3(0.11, y, -0.69), Vector3(0.085, 0.094, 1.42),
				BARK, Kit.WOOD, Vector3(0, -0.158, 0))
	for i in 32:
		var x := 3.75 * (i - 16)
		grove.lathe(Vector3(x, -1, -25 - _rng.randf_range(0, 6)), [
			Vector3(0, 7, 6), Vector3(_rng.randf_range(3, 7), 0.22, 0.11)],
			6, Color("#736d89"), Kit.STONE)
	grove.build(self)
	var shutter := Kit.new()
	shutter.box(Vector3(-0.53, 0, 0), Vector3(1.04, 1.12, 0.081), BARK, Kit.WOOD)
	_shutter = shutter.build(self, Vector3(3.31, 1.29, -17.33))
	var flakes := Kit.new()
	for i in 180:
		flakes.oval(Vector3(_rng.randf_range(-8, 8), _rng.randf_range(0, 12),
			_rng.randf_range(-11, 2.5)), Vector3.ONE * _rng.randf_range(0.007, 0.022), SNOW, 4)
	_flakes = flakes.build(self)


func _birch(grove: Kit, foot: Vector3, size: float) -> void:
	var bark := Color("#443747")
	grove.lathe(foot, [Vector3(0, 0.17, 0.163) * size, Vector3(4.63, 0.03, 0.035) * size], 6, bark)
	for j in 6:
		var side := 1.0 if j % 2 else -1.0
		var height := (1.61 + 0.39 * j) * size
		var branch := foot + Vector3.UP * height
		grove.lathe(branch, [Vector3(0, 0.084, 0.087) * size, Vector3(1.37, 0.018, 0.02) * size],
			5, bark, Kit.PLAIN, Vector3(0.23 * sin(j), 0, side * 0.94))
		grove.box(branch + Vector3(-0.64 * side, 0.78, 0) * size,
			Vector3(0.044, 0.68, 0.045) * size, bark, Kit.PLAIN, Vector3(0.1, 0, side * 0.28))


func _tree(grove: Kit, foot: Vector3, height: float) -> void:
	grove.lathe(foot, [Vector3(0, 0.057, 0.057) * height,
		Vector3(0.85, 0.014, 0.014) * height], 7, BARK, Kit.WOOD)
	for n in 4:
		var y := 0.32 + n * 0.117
		var r := 0.217 - n * 0.036
		var peak := Vector3(y + 0.341, 0.009, 0.009) * height
		grove.lathe(foot, [Vector3(y, r, r) * height, peak], 7,
			PINE.lightened(n * 0.036), Kit.STONE)
		grove.lathe(foot, [Vector3(y + 0.043, r * 0.93, r * 0.93) * height,
			peak + Vector3.UP * 0.09], 7, SNOW, Kit.STONE)


func _house(grove: Kit, at: Vector3) -> void:
	grove.box(at + Vector3(0, 1.44, -1.2), Vector3(2.96, 2.88, 2.4),
		Color("#825254"), Kit.STONE)
	for side: float in [-1.0, 1.0]:
		grove.box(at + Vector3(0.81 * side, 3.44, -1.2), Vector3(2.16, 0.21, 3.15),
			SNOW, Kit.STONE, Vector3(0, 0, -0.63 * side))
	grove.box(at + Vector3(0, 1.48, 0.01), Vector3(1.02, 1.09, 0.04), Color("#ffb358"), Kit.GLOW)
	grove.box(at + Vector3(0, 1.48, 0.049), Vector3(0.08, 1.1, 0.07), BARK)
	grove.box(at + Vector3(0, 1.48, 0.049), Vector3(1.1, 0.08, 0.07), BARK)
	grove.box(at + Vector3(0.95, 3.1, -1.44), Vector3(0.42, 1.96, 0.51), BARK, Kit.STONE)


func frame(shot: String, t: float) -> void:
	_shutter.rotation.y = -1.8 * (1.0 - smoothstep(3.6, 5.0, t)) if shot == "s06" else 0.0
	_flakes.visible = shot != "s06"
	_flakes.position = Vector3(0.53 * sin(1.4 * t), -0.6 * t, 0)
