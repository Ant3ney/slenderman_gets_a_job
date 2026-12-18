extends "res://scripts/gameplay/creed/scenery.gd"

const CHARCOAL := Color("#42353c")
const MOSS := Color("#68765e")


func _window(p: Vector3, w: float, h: float, paint: Color, closed: bool) -> void:
	if w < 2.0:
		super(p, w, h, paint, closed)
		return
	box(p, Vector3(w, h, 0.15), IRON, WOOD)
	for side: int in [-1, 1]:
		box(p + Vector3(0.06, h * 0.5 * side, 0.13), Vector3(w + 0.21, 0.17, 0.36), BEAM, WOOD)
		box(p + Vector3(0.39 * w * side, 0, 0.14), Vector3(0.12, h, 0.2), CHARCOAL, WOOD)
		box(p + Vector3(0.27 * w * side, 0.38, 0.22), Vector3(1.92, 0.19, 0.12),
			WOODWORK, WOOD, Vector3(0, 0, -0.41 * side))
	for i in 10:
		var b := p + Vector3(-1.96 + 0.38 * i, -0.96, 0.19)
		triangle(b, b + Vector3(0.32, 0, 0), b + Vector3(0.067, 0.18 + 0.13 * sin(i), 0.14),
			Color("#8594ae"))


func _roof(height: float, _style: int) -> void:
	for i in 8:
		var p := Vector3(i - 3.62, height, 0.09)
		var h := 1.35 + 1.15 * cos(i * 1.07)
		box(p + Vector3.UP * h * 0.47, Vector3(0.21, h, 0.2), CHARCOAL, WOOD,
			Vector3(0, 0, 0.12 * sin(i)))
	for side: int in [-1, 1]:
		box(Vector3(side * 2.76, height + 1.94, -0.08), Vector3(3.01, 0.21, 0.43),
			BEAM, WOOD, Vector3(0, 0, -0.51 * side))
	box(Vector3(-2.5, height + 1.41, -2.11), Vector3(0.78, 3.12, 0.62), WALL[1], STONE)


func _lamp(p: Vector3) -> void:
	rod(p, p + Vector3.UP * 1.91, 0.14, IRON, 0.072)
	var joint := p + Vector3.UP * 1.91
	var end := joint + Vector3(0.93, 0.85, 0)
	rod(joint, end, 0.08, IRON)
	box(end + Vector3(0.28, 0.24, 0), Vector3(0.45, 0.64, 0.45), IRON, PLAIN, Vector3(0, 0, -0.78))
	rod(end + Vector3(0.51, 0.47, 0), end + Vector3(0.69, 0.63, 0), 0.41, IRON, 0.12, PLAIN, 5)


func handcart() -> void:
	for i in 6:
		box(Vector3(0, 0.66, (i - 2.5) * 0.19), Vector3(2.37, 0.13, 0.18), WOODWORK, WOOD)
	for side: int in [-1, 1]:
		for j in 3:
			box(Vector3(0, 0.88 + j * 0.18, side * 0.54), Vector3(2.49, 0.15, 0.076),
				WOODWORK.darkened(j * 0.11), WOOD, Vector3(0, 0, 0.021 * side * j))
		for x in [-1.04, 1.04]:
			box(Vector3(x, 0.99, side * 0.59), Vector3(0.096, 0.75, 0.08), BEAM, WOOD)
		var hub := Vector3(-0.24, 0.48, side * 0.68)
		rod(hub - Vector3.BACK * 0.14, hub + Vector3.BACK * 0.14, 0.12, IRON)
		for i in 10:
			var a := hub + Vector3.UP.rotated(Vector3.BACK, i * TAU / 10) * 0.45
			var b := hub + Vector3.UP.rotated(Vector3.BACK, (i + 1) * TAU / 10) * 0.45
			rod(a, b, 0.059, IRON, -1, PLAIN, 5)
			rod(hub, a, 0.025, WOODWORK, -1, WOOD, 4)
		rod(Vector3(0.91, 0.71, side * 0.32), Vector3(2.31, 0.03, side * 0.42),
			0.067, BEAM, -1, WOOD, 4)
	box(Vector3(-0.49, 1.24, 0), Vector3(1.01, 0.76, 0.87), MOSS, WOOD, Vector3(0, 0.04, 0.31))


func masonry() -> void:
	for i in 7:
		for j in 4 + roundi(2.4 * cos(i * 0.81)):
			var p := Vector3((i - 3) * 0.48 + (j % 2) * 0.19, j * 0.245 + 0.12, 0)
			box(p, Vector3(0.47, 0.237, 0.38), WALL[(i + j) % 4], STONE)


func marquee() -> void:
	box(Vector3.ZERO, Vector3(2.68, 1.01, 0.125), BRASS, WOOD)
	box(Vector3.ZERO, Vector3(2.53, 0.89, 0.149), WINE.darkened(0.26), WOOD)
	for side: int in [-1, 1]:
		for i in 3:
			box(Vector3(side * (0.63 + i * 0.21), 0, 0.078), Vector3(0.138, 0.51 - i * 0.13, 0.039),
				LIME, WOOD, Vector3(0, 0, side * 0.29))
	star(Vector3(0, 0, 0.081), 0.414, Color("#ffcb66"))


func refuge(bakery := false) -> void:
	for side: int in [-1, 1]:
		box(Vector3(side * 1.32, 1.53, 0), Vector3(0.26, 3.06, 0.32), BEAM, WOOD)
		box(Vector3(side * 1.63, 1.43, -0.58), Vector3(0.89, 2.8, 0.19), MOSS, WOOD,
			Vector3(0, side * 0.53, 0))
	box(Vector3(0, 1.41, -0.61), Vector3(2.46, 2.82, 0.12), Color("#d9a265"), GLOW)
	for ix in [-0.74, 0.65]:
		box(Vector3(ix, 1.29, -0.46), Vector3(0.077, 2.58, 0.08), WOODWORK, WOOD)
	for iy in [0.56, 1.86]:
		box(Vector3(0, iy, -0.46), Vector3(2.61, 0.097, 0.08), WOODWORK, WOOD)
	box(Vector3(0, 3.03, 0.23), Vector3(3.56, 0.22, 1.94), SLATE, WOOD, Vector3(0.21, 0, 0))
	if bakery:
		for i in 9:
			var x := (i - 4) * 0.39
			var shade := WINE if i % 2 == 0 else LIME
			box(Vector3(x, 2.78, 1.125), Vector3(0.39, 0.22, 0.076), shade, CLOTH)
			triangle(Vector3(x - 0.195, 2.67, 1.154), Vector3(x, 2.51, 1.154),
				Vector3(x + 0.195, 2.67, 1.154), shade)
		box(Vector3(-0.61, 2.63, 1.21), Vector3(1.55, 0.88, 0.113), BRASS, WOOD)
		box(Vector3(-0.61, 2.63, 1.28), Vector3(1.43, 0.76, 0.073), WINE.darkened(0.52), WOOD)
		oval(Vector3(-0.61, 2.65, 1.34), Vector3(0.57, 0.26, 0.082), Color("#db973c"))
		for i in [-1, 0, 1]:
			oval(Vector3(-0.61 + 0.236 * i, 2.73, 1.422), Vector3(0.043, 0.128, 0.021),
				Color("#ffe7b3"), 5, Vector3(0, 0, -0.49))
		return
	box(Vector3(0, 2.6, 0.36), Vector3(1.25, 1.04, 0.13), MOSS, WOOD)
	box(Vector3(0, 2.48, 0.45), Vector3(0.5, 0.41, 0.062), LIME)
	triangle(Vector3(-0.39, 2.65, 0.47), Vector3(0.39, 2.65, 0.47), Vector3(0, 2.98, 0.47), LIME)


func ledge() -> void:
	for side: int in [-1, 1]:
		for i in 5:
			box(Vector3(5.89 * side, 0.542, (i - 2) * 0.437),
				Vector3(2.24, 0.14, 0.425), WOODWORK, WOOD)
		for x in [4.96, 6.81]:
			box(Vector3(side * x, 0.241, 0), Vector3(0.183, 0.48, 1.98), BEAM, WOOD)


func bag() -> void:
	box(Vector3(0, 0.223, 0), Vector3(0.49, 0.441, 0.254), LIME, CLOTH)
	for side: int in [-1, 1]:
		rod(Vector3(side * 0.14, 0.44, 0), Vector3(side * 0.14, 0.59, 0), 0.012, BEAM)
	rod(Vector3(-0.14, 0.59, 0), Vector3(0.14, 0.59, 0), 0.012, BEAM)
