extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const OAK := Color("#6b3d28")
const GOLD := Color("#ffbf66")
const BRICK := Color("#a65441")
const STONE := Color("#a48474")
const HINGE := Vector3(2.37, 0, -0.39)
const DOOR := 1.58

var door: Node3D
var spill := OmniLight3D.new()
var _random := RandomNumberGenerator.new()
var _with_interior: bool


func _init(with_interior := true) -> void:
	_with_interior = with_interior


func _ready() -> void:
	_random.seed = 33287
	var walls := Kit.new()
	walls.box(Vector3(0, -0.14, -1), Vector3(58, 0.19, 60), STONE, Kit.STONE)
	for row in 15:
		for col in range(-14, 16):
			var x := col * 0.81 + 0.405 * (row % 2)
			walls.box(Vector3(x, -0.039, -0.29 + row * 0.43), Vector3(0.797, 0.077, 0.416),
				STONE.darkened(_random.randf_range(0.0, 0.24)), Kit.STONE)
	for row in 34:
		var y := 0.077 + row * 0.154
		for col in range(-16, 13):
			var x := (col + (row % 2) * 0.5) * 0.344
			if (x > 0.67 and x < 2.49 and y < 2.92) or (x > -3.73 and x < 0.39 and y > 0.71 and y < 2.92):
				continue
			walls.box(Vector3(x, y, -0.61), Vector3(0.345, 0.156, _random.randf_range(0.241, 0.28)),
				BRICK.darkened(_random.randf_range(0.01, 0.23)), Kit.STONE)
	for x: float in [-3.65, 0.31, 0.74, 2.43]:
		walls.box(Vector3(x, 1.48, -0.48), Vector3(0.185, 2.94, 0.255), OAK, Kit.WOOD)
	for x in (4 if _with_interior else 0):
		walls.box(Vector3(-2.85 + x * 0.79, 1.82, -0.49), Vector3(0.049, 2.13, 0.08), OAK)
	for y: float in [0.8, 1.84, 2.91]:
		if not _with_interior and y == 1.84:
			continue
		var w := 0.064 if y == 1.84 else 0.16
		walls.box(Vector3(-1.65, y, -0.48), Vector3(4.12, w, 0.36), OAK, Kit.WOOD)
	for y: float in [2.96, 4.55]:
		walls.box(Vector3(-0.6, y, -0.53), Vector3(9.81, 0.17, 0.5), OAK, Kit.WOOD)
	for x: float in [-3.09, -1.14, 0.83, 2.65]:
		walls.box(Vector3(x, 3.73, -0.41), Vector3(0.94, 1.18, 0.14), OAK, Kit.WOOD)
		for i in 2:
			walls.box(Vector3(x - 0.19 + i * 0.38, 3.73, -0.329),
				Vector3(0.33, 0.99, 0.034), GOLD.darkened(0.33), Kit.GLOW)
		walls.box(Vector3(x, 3.72, -0.302), Vector3(0.84, 0.066, 0.05), OAK)
	if _with_interior:
		_interior(walls)
	_neighbors(walls)
	walls.build(self)
	var panel := Kit.new()
	panel.box(Vector3(-0.79, 1.424, 0), Vector3(1.58, 2.84, 0.079), OAK, Kit.WOOD)
	for y: float in [0.56, 1.46, 2.34]:
		panel.box(Vector3(-0.79, y, 0), Vector3(1.33, 0.72, 0.122), Color("#aa5d31"), Kit.WOOD)
	panel.oval(Vector3(-1.38, 0.98, 0.09), Vector3.ONE * 0.084, GOLD)
	door = panel.build(self, HINGE)
	spill.position = Vector3(-0.63, 2.66, -0.98)
	spill.light_color = GOLD
	spill.omni_range = 6.7
	spill.light_energy = 3.46
	add_child(spill)


func _neighbors(walls: Kit) -> void:
	for i in 6:
		var x := 5.94 + 3.12 * i
		var h := _random.randf_range(4.53, 6.64)
		walls.box(Vector3(x, h * 0.5, -1.73), Vector3(3.1, h, 2.25),
			Color("#bc7465").darkened(0.07 * i), Kit.STONE)
		for row in 3:
			for col in 3:
				var at := Vector3(x - 0.89 + col * 0.89, 1.06 + row * 1.39, -0.57)
				walls.box(at, Vector3(0.66, 1.01, 0.1), OAK, Kit.WOOD)
				walls.box(at + Vector3.BACK * 0.058, Vector3(0.5, 0.85, 0.01),
					Color("#ffad63").darkened(_random.randf_range(0.04, 0.52)), Kit.GLOW)
		for j in 10:
			var shade := Color("#db6447") if j % 2 else Color("#ffe7b9")
			walls.box(Vector3(x - 1.35 + 0.3 * j, 2.08, -0.096),
				Vector3(0.3, 0.081, 1.27), shade, Kit.CLOTH, Vector3(0.38, 0, 0))
		walls.box(Vector3(x, h, -1.73), Vector3(3.24, 0.22, 2.68), OAK, Kit.WOOD)
	for x: float in [-4.45, 5.26, 10.5]:
		var at := Vector3(x, 0, 2.51)
		walls.lathe(at, [Vector3(0, 0.17, 0.17), Vector3(0.65, 0.085, 0.085),
			Vector3(2.78, 0.047, 0.047)], 8, OAK)
		walls.lathe(at, [Vector3(2.76, 0.115, 0.115), Vector3(3.17, 0.188, 0.188)],
			6, GOLD, Kit.GLOW)
		walls.lathe(at, [Vector3(3.17, 0.234, 0.234), Vector3(3.37, 0.03, 0.03)], 6, OAK)
	for i in 16:
		var at := Vector3(_random.randf_range(-6.0, -3.8),
			_random.randf_range(2.65, 4.59), _random.randf_range(-0.88, 0.95))
		walls.oval(at, Vector3(0.73, 0.52, 0.63), Color("#b07a26").darkened(0.115 * (i % 4)), 5)


func _interior(walls: Kit) -> void:
	walls.box(Vector3(0, 2.21, -3.66), Vector3(10, 4.4, 0.32), Color("#b98362"), Kit.STONE)
	walls.box(Vector3(0, -0.02, -2.14), Vector3(10, 0.04, 4), OAK, Kit.WOOD)
	walls.box(Vector3(-1.86, 0.72, -1.0), Vector3(4.36, 0.39, 0.88), OAK, Kit.WOOD)
	for row in 4:
		var y := 1.08 + 0.46 * row
		walls.box(Vector3(-1.61, y, -3.04), Vector3(3.45, 0.078, 0.46), OAK, Kit.WOOD)
		for i in 7:
			walls.oval(Vector3(-3.02 + i * 0.47, y + 0.136, -3.02),
				Vector3(0.215, 0.103, 0.142), GOLD.darkened(_random.randf_range(0.08, 0.28)))
	for x: float in [-2.61, -0.57, 1.58]:
		walls.box(Vector3(x, 3.16, -1.66), Vector3(0.027, 1.38, 0.027), OAK)
		walls.lathe(Vector3(x, 2.4, -1.66), [Vector3(0, 0.29, 0.29), Vector3(0.224, 0.09, 0.09)],
			8, OAK)
		walls.oval(Vector3(x, 2.39, -1.66), Vector3(0.18, 0.079, 0.18), GOLD, 8)
