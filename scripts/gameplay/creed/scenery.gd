extends "res://scripts/gameplay/tribunal/kit.gd"

# The finish byte doubles as a cue for the hinged scenery and light boxes.
const GLASS := 0.06
const SHUTTER := 0.65
const FLAG := 0.88
const BEAM := Color("#573535")
const WOODWORK := Color("#865037")
const SLATE := Color("#39334a")
const IRON := Color("#28273b")
const BRASS := Color("#c68841")
const LIME := Color("#cfad8b")
const WINE := Color("#a53641")
const WALL := [Color("#ad7963"), Color("#915758"), Color("#877a8b"), Color("#966c52")]
const PAINT := [Color("#427577"), Color("#823c3a"), Color("#4f5672"), Color("#7a523d")]


static func wall_x(z: float) -> float:
	return 8.24 + smoothstep(10.0, 24.0, z) + 2.1 * smoothstep(54.0, 74.0, z)


# Eight metres of shopfront, built facing +Z and turned inward on either side.
func frontage(style: int) -> void:
	var tint: Color = WALL[style]
	var paint: Color = PAINT[style]
	var height := 6.15 + (2.81 if style == 1 or style == 2 else 0.0)
	box(Vector3(0, height * 0.5, -2.82), Vector3(7.99, height, 5.64), tint, STONE)
	for h in [0.34, 3.04, 3.39, height]:
		box(Vector3(0, h, 0.065), Vector3(8, 0.18, 0.32), BEAM, WOOD)
	for x in [-3.87, 3.87]:
		box(Vector3(x, height * 0.5, 0.06), Vector3(0.21, height, 0.25), BEAM, WOOD)
		for i in 6:
			box(Vector3(x, 0.43 + 0.41 * i, 0.083), Vector3(0.36 + i % 2 * 0.14, 0.385, 0.28),
				LIME.darkened(0.27 + i % 2 * 0.08), STONE)
	for i in (1 if height < 7 else 2):
		var y := 4.72 + 2.82 * i
		for j in 3:
			var x := (j - 1) * 2.54
			_window(Vector3(x, y, 0.077), 1.13, 1.72, paint, (j + style + i) % 3 == 0)
			if (style + j + i) % 2 == 0:
				_balcony(Vector3(x, y - 0.94, 0.12))
		if i == 1:
			box(Vector3(0, 6.14, 0.07), Vector3(8, 0.17, 0.23), BEAM, WOOD)
	var door := Vector3(2.36, 1.62, 0.1)
	box(door, Vector3(1.76, 2.78, 0.15), IRON, WOOD)
	box(door, Vector3(1.55, 2.67, 0.18), BEAM, SHUTTER)
	for x in [-0.36, 0.36]:
		for y in [-0.56, 0.56]:
			box(door + Vector3(x, y, 0.11), Vector3(0.61, 0.97, 0.064), paint, SHUTTER)
	box(door + Vector3(0.56, -0.14, 0.171), Vector3(0.09, 0.22, 0.11), BRASS, SHUTTER)
	box(Vector3(2.36, 0.234, 0.36), Vector3(2.07, 0.18, 0.75), SLATE, STONE)
	_window(Vector3(-1.15, 1.66, 0.13), 4.28, 2.07, paint, style == 3)
	for i in 11:
		var cloth := paint if i % 2 == 0 else LIME
		var x := -1.15 + 0.442 * (i - 5)
		box(Vector3(x, 2.94, 0.71), Vector3(0.442, 0.09, 1.28), cloth, CLOTH, Vector3(0.42, 0, 0))
		box(Vector3(x, 2.553, 1.28), Vector3(0.44, 0.27, 0.082), cloth, CLOTH)
		triangle(Vector3(x - 0.22, 2.43, 1.321), Vector3(x, 2.27, 1.321),
			Vector3(x + 0.22, 2.43, 1.321), cloth, CLOTH)
	_sign(style, Vector3(3.42, 3.1, 1.15))
	_roof(height, style)
	_lamp(Vector3(-3.32, 0.17, 1.74))
	box(Vector3(0, 0.064, 0.93), Vector3(7.99, 0.19, 1.98), Color("#6e6570"), STONE)
	for i in 13:
		box(Vector3((i - 6) * 0.615, 0.083, 1.88), Vector3(0.599, 0.21, 0.32),
			Color("#988991").darkened(0.05 * (i % 4)), STONE)


func _window(p: Vector3, w: float, h: float, paint: Color, closed: bool) -> void:
	box(p, Vector3(w, h, 0.13), Color("#ffba62") if not closed else Color("#5f5790"), GLASS)
	var panes := 6 if w > 2 else 2
	for i in range(panes + 1):
		var x := w * (float(i) / panes - 0.5)
		box(p + Vector3(x, 0, 0.089), Vector3(0.062, h, 0.075), BEAM, WOOD)
	for i in 4:
		box(p + Vector3(0, h * (i / 3.0 - 0.5), 0.086), Vector3(w, 0.06, 0.076), BEAM, WOOD)
	for side: int in [-1, 1]:
		box(p + Vector3(0, side * h * 0.5, 0.06), Vector3(w + 0.35, 0.154, 0.39), LIME, STONE)
		var half := w * 0.5 if closed else 0.39
		var x := side * (w * 0.25 if closed else 0.5 * (w + half) + 0.045)
		var shutter := p + Vector3(x, 0, 0.173 if closed else 0.031)
		box(shutter, Vector3(half - 0.01, h - 0.17, 0.079), paint, SHUTTER)
		for y in [-0.29, 0.29]:
			box(shutter + Vector3(0, y * h, 0.052), Vector3(half, 0.096, 0.047), BEAM, SHUTTER)


func _balcony(p: Vector3) -> void:
	box(p + Vector3(0, 0, 0.32), Vector3(2.02, 0.097, 0.79), SLATE, STONE)
	for i in 9:
		box(p + Vector3((i - 4) * 0.236, 0.38, 0.68), Vector3(0.039, 0.76, 0.052), IRON)
	box(p + Vector3(0, 0.76, 0.68), Vector3(1.99, 0.063, 0.091), IRON)


func _sign(style: int, p: Vector3) -> void:
	box(p + Vector3(0, 0.83, -0.35), Vector3(0.1, 0.105, 1.92), IRON)
	for side: int in [-1, 1]:
		box(p + Vector3(0, 0.58, side * 0.34), Vector3(0.049, 0.52, 0.062), BRASS)
	box(p, Vector3(0.114, 0.94, 1.13), BRASS, WOOD)
	box(p, Vector3(0.139, 0.81, 1.02), PAINT[style], WOOD)
	for side: int in [-1, 1]:
		var center := p + Vector3(side * 0.078, 0, 0)
		if style % 2:
			lathe(center, [Vector3(-0.22, 0.037, 0.21), Vector3(0.17, 0.037, 0.31)], 6, LIME)
			box(center + Vector3(0, -0.26, 0), Vector3(0.073, 0.047, 0.84), LIME)
		else:
			for i in 4:
				box(center, Vector3(0.052, 0.69, 0.081), LIME, PLAIN, Vector3(i * PI / 4, 0, 0))


func _roof(height: float, style: int) -> void:
	var front := Vector3(0, height, 0.15)
	triangle(front + Vector3.LEFT * 4, front + Vector3.RIGHT * 4,
		front + Vector3.UP * 2.72, WALL[style], STONE)
	for side: int in [-1, 1]:
		box(front + Vector3(side * 2.01, 1.36, -2.71), Vector3(5.04, 0.23, 6.35),
			SLATE, STONE, Vector3(0, 0, -0.595 * side))
		box(front + Vector3(side * 2.01, 1.29, 0.36), Vector3(5.08, 0.19, 0.17),
			BEAM, WOOD, Vector3(0, 0, -0.595 * side))
	for i in 5:
		box(front + Vector3((i - 2) * 0.98, 0.6, 0.035), Vector3(0.115, 1.26, 0.14), BEAM, WOOD)
	var chimney := front + Vector3(2.79, 2.01, -2.46)
	box(chimney, Vector3(0.74, 3.07, 0.8), WALL[1], STONE)
	box(chimney + Vector3.UP * 1.52, Vector3(0.88, 0.23, 0.94), SLATE, STONE)


func _lamp(p: Vector3) -> void:
	lathe(p, [Vector3(0, 0.28, 0.28), Vector3(0.62, 0.185, 0.185),
		Vector3(0.84, 0.095, 0.095), Vector3(3.09, 0.062, 0.062),
		Vector3(3.19, 0.243, 0.243)], 6, IRON)
	lathe(p, [Vector3(3.18, 0.218, 0.218), Vector3(3.75, 0.317, 0.317)], 6, Color("#ffe09e"), GLOW)
	for i in 6:
		var a := (i + 0.5) * TAU / 6.0
		box(p + Vector3(cos(a) * 0.269, 3.46, sin(a) * 0.269), Vector3(0.043, 0.619, 0.043),
			IRON, PLAIN, Vector3(0, -a, -0.17))
	lathe(p, [Vector3(3.713, 0.396, 0.396), Vector3(3.809, 0.396, 0.396),
		Vector3(4.02, 0.067, 0.067), Vector3(4.15, 0.031, 0.031)], 6, IRON)


func skyline() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1936
	for i in range(-8, 9):
		var wall: Color = WALL[absi(i) % 4].darkened(0.46)
		var h := random.randf_range(4.1, 10.4)
		var p := Vector3(i * 4.7, 0, random.randf_range(-6, -2))
		box(p + Vector3.UP * h * 0.5, Vector3(4.76, h, 4), wall, STONE)
		triangle(p + Vector3(-2.43, h, 2), p + Vector3(2.43, h, 2), p + Vector3(0, h + 2.43, 2), wall)
		box(p + Vector3(1.42, h + 0.7, 0), Vector3(0.56, 3.74, 0.57), IRON)
		for floor_y in range(1, floori(h) - 1, 2):
			for lane in 4:
				var tint := Color("#ffb975") if random.randf() < 0.4 else Color("#1c193b")
				box(p + Vector3((lane - 1.5) * 1.13, floor_y, 2), Vector3(0.62, 1.25, 0.076), tint, GLASS)
	var clock := Vector3(2.8, 10.34, 1.1)
	box(clock + Vector3(0, -4.34, -2.41), Vector3(4.5, 13.35, 4.5), SLATE, STONE)
	for level in [-4.1, -2.3, 2.24, 5.44]:
		box(clock + Vector3(0, level, -2.41), Vector3(4.97, 0.31, 4.97), BEAM, WOOD)
	for side: int in [-1, 1]:
		box(clock + Vector3(1.99 * side, 3.74, -0.3), Vector3(0.31, 3.19, 0.31), BEAM)
	var bell := clock + Vector3(0, 2.97, -1.49)
	lathe(bell, [Vector3(0, 1.13, 1.13), Vector3(0.42, 0.78, 0.78),
		Vector3(1.41, 0.65, 0.65), Vector3(1.74, 0.15, 0.15)], 8, BRASS)
	rod(bell, bell + Vector3.UP * 2.77, 0.15, IRON)
	lathe(clock + Vector3(0, 5.5, -2.41), [Vector3(0, 3.64, 3.64),
		Vector3(2.7, 1.27, 1.27), Vector3(6.88, 0.05, 0.05)], 4, SLATE)
	rod(clock - Vector3.BACK * 0.2, clock, 1.83, Color("#ffcc77"), -1, GLOW, 16)
	for i in 12:
		var edge := Vector3.UP.rotated(Vector3.BACK, TAU * i / 12.0)
		rod(clock + edge * 1.35, clock + edge * 1.68, 0.092, IRON)
	rod(clock, clock + Vector3(-0.66, 0.74, 0.094), 0.11, IRON)
	rod(clock, clock + Vector3(0.36, 1.29, 0.094), 0.079, IRON)


func flags(width: float) -> void:
	var cord := Vector3(-width, 7.32, 0)
	for i in range(1, 29):
		var at := Vector3(width * (i / 14.0 - 1), 5.98 + 1.34 * pow((i - 14) / 14.0, 2), 0)
		box((cord + at) / 2.0, Vector3(cord.distance_to(at), 0.025, 0.027),
			IRON, PLAIN, Vector3(0, 0, (at - cord).signed_angle_to(Vector3.RIGHT, Vector3.FORWARD)))
		var tip := (cord + at) / 2.0 - Vector3.UP * 0.62
		triangle(cord, tip, at, [WINE, BRASS, PAINT[0]][i % 3], FLAG)
		cord = at


func hamper() -> void:
	var fiber := Color("#c38746")
	for i in 10:
		var angle := i * TAU / 10.0
		box(Vector3(0, 0.41 + 0.363 * cos(angle), 0.363 * sin(angle)),
			Vector3(0.79, 0.043, 0.205), fiber.darkened(0.18 * (i % 3)), WOOD, Vector3(angle, 0, 0))
	for side: int in [-1, 1]:
		rod(Vector3(side * 0.32, 0.41, 0), Vector3(side * 0.38, 0.41, 0), 0.419, BEAM, -1, WOOD, 10)
	var random := RandomNumberGenerator.new()
	random.seed = 1930
	for i in 9:
		var apple := Vector3(i * 0.182 + 0.44, 0.093, random.randf_range(-0.7, 0.71))
		oval(apple, Vector3(0.1, 0.098, 0.113), Color("#df3927").darkened(0.05 * i), 5)
		rod(apple, apple + Vector3(0.052, 0.14, 0), 0.013, BEAM)


func fragments() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 287
	for i in 156:
		var z := random.randf_range(-14, 99)
		var width := wall_x(z) - 2.07
		var side := 1 if i % 2 else -1
		var p := Vector3(side * (width - random.randf_range(0.0, 0.92)), 0.031, z)
		var turn := Vector3(0.11 * sin(i), float(i), 0.23 * cos(i))
		var size := Vector3(0.32, 0.19, 0.21) * random.randf_range(0.47, 1.17)
		box(p, size, WALL[i % 4], STONE, turn)
		if i % 7 == 0:
			box(p + Vector3.UP * 0.08, Vector3(1.43, 0.072, 0.16), WOODWORK, WOOD, turn)
	for z in [28.34, 47.7, 91.45]:
		var hat := Vector3(5.26, 0, z)
		lathe(hat, [Vector3(0, 0.316, 0.277), Vector3(0.045, 0.316, 0.277),
			Vector3(0.061, 0.182, 0.16), Vector3(0.247, 0.15, 0.13)], 8, LIME, CLOTH)
		lathe(hat, [Vector3(0.07, 0.184, 0.161), Vector3(0.126, 0.174, 0.155)], 8, WINE)


func resident(parent: Node3D, hat: bool) -> MeshInstance3D:
	var coat := Color("#201d34")
	lathe(Vector3.ZERO, [Vector3(0.54, 0.28, 0.21), Vector3(0.98, 0.18, 0.16),
		Vector3(1.34, 0.24, 0.17)], 6, coat, CLOTH, Vector3(0.29, 0, 0))
	oval(Vector3(0, 1.48, 0.49), Vector3(0.155, 0.189, 0.157), Color("#63414a"), 6)
	oval(Vector3(0, 1.54, 0.435), Vector3(0.177, 0.168, 0.154), IRON, 6)
	if hat:
		lathe(Vector3(0, 1.58, 0.47), [Vector3(0, 0.295, 0.27), Vector3(0.04, 0.295, 0.27),
			Vector3(0.13, 0.169, 0.16)], 7, coat)
	for side: int in [-1, 1]:
		var elbow := Vector3(0.29 * side, 1.04, 0.35 + side * 0.26)
		rod(Vector3(0.19 * side, 1.22, 0.34), elbow, 0.089, coat)
		rod(elbow, elbow + Vector3(0, side * 0.25, 0.19), 0.082, coat, 0.057)
	var person := build(parent)
	person.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for side: int in [-1, 1]:
		var leg := preload("res://scripts/gameplay/tribunal/kit.gd").new()
		leg.rod(Vector3.ZERO, Vector3.DOWN * 0.41, 0.106, coat, 0.072)
		leg.rod(Vector3.DOWN * 0.4, Vector3(0, -0.71, -0.19), 0.071, coat, 0.051)
		leg.box(Vector3(0, -0.73, -0.124), Vector3(0.13, 0.09, 0.22), IRON)
		var limb := leg.build(person, Vector3(side * 0.12, 0.755, 0.21))
		limb.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return person


func arcade() -> void:
	# Leave the whole arch clear. The chorus exits through it in the coda.
	var origin := Vector3(0, 2.61, 0.11)
	for side: int in [-1, 1]:
		box(Vector3(side * 3.24, 2.62, -2.46), Vector3(1.52, 5.34, 5.0), SLATE, STONE)
		for i in 7:
			box(Vector3(side * 2.78, i * 0.381 + 0.19, 0.086), Vector3(0.65, 0.366, 0.305),
				LIME.darkened(0.24 + (i % 3) * 0.077), STONE)
		_lamp(Vector3(side * 3.29, 0, 0.56))
	box(Vector3(0, 6.79, -2.56), Vector3(7.99, 3.41, 5.24), WALL[2], STONE)
	box(Vector3(0, 5.92, -4.96), Vector3(7.99, 11.95, 0.15), Color("#090817"))
	for i in 15:
		var a := Vector3.RIGHT.rotated(Vector3.BACK, PI * i / 15.0)
		var b := Vector3.RIGHT.rotated(Vector3.BACK, PI * (i + 1) / 15.0)
		var pa := origin + a * 2.48
		var pb := origin + b * 2.48
		quad(pa, Vector3(pa.x, 5.18, 0.11), Vector3(pb.x, 5.18, 0.11), pb, SLATE, STONE)
		quad(pa, pb, pb + Vector3.FORWARD * 4.99, pa + Vector3.FORWARD * 4.99, IRON, STONE)
		box(origin + (a + b) * 1.374, Vector3(0.59, 0.531, 0.35),
			LIME.darkened(0.27 + (i % 2) * 0.092), STONE, Vector3(0, 0, PI * (i + 0.5) / 15))
	for i in 3:
		_window(Vector3((i - 1) * 2.51, 7.0, 0.081), 1.17, 1.79, PAINT[0], i == 2)
	for h in [5.84, 8.29]:
		box(Vector3(0, h, 0.11), Vector3(8, 0.18, 0.48), BEAM, WOOD)
	_roof(8.44, 2)
