extends RefCounted

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const INK := Color("#221929")
const RED := Color("#a42722")


# The eight witnesses drew the same figure differently. The bent corner catches
# the light when a sheet turns broadside on its flight out of the alley.
static func page(parent: Node3D, index: int) -> MeshInstance3D:
	var paper := Kit.new()
	var ivory := Color("#fff0c6").darkened((index % 3) * 0.041)
	var points := [Vector3(-0.155, 0.215, 0), Vector3(-0.154, -0.212, 0),
		Vector3(0.098, -0.216, 0), Vector3(0.151, -0.167, 0), Vector3(0.155, 0.218, 0)]
	for i in points.size():
		paper.triangle(points[i - 1], points[i], Vector3.ZERO, ivory, Kit.CLOTH)
	paper.triangle(points[2], Vector3(0.156, -0.212, 0.041), points[3], ivory.darkened(0.18))
	var lean := sin(8 * index + 2) * 0.018
	var neck := Vector2(lean, 0.041)
	var waist := Vector2(-lean, -0.058)
	var head := neck + Vector2(lean * 0.6, 0.037)
	for side: float in [-1.0, 1.0]:
		var shoulder := neck + Vector2(side * 0.026, -0.013)
		var hip := waist + Vector2(0.01 * side, 0)
		_stroke(paper, neck, shoulder)
		_stroke(paper, shoulder, hip, INK, 0.019)
		_stroke(paper, hip, Vector2(side * 0.048, -0.156))
		_stroke(paper, shoulder, Vector2(side * 0.057, -0.075))
		for i in 2 + index % 3:
			var elbow := Vector2(side * (0.058 + i * 0.009), 0.097 - 0.048 * i)
			_stroke(paper, shoulder, elbow, INK, 0.005)
			_stroke(paper, elbow, elbow + Vector2(side * 0.037, sin(i + index + side) * 0.048), INK, 0.004)
	for i in 9:
		_stroke(paper, head + Vector2.from_angle(i * TAU / 9) * Vector2(0.023, 0.033),
			head + Vector2.from_angle((i+1) * TAU / 9) * Vector2(0.023, 0.033), INK, 0.005)
	for i in 8:
		var start := Vector2(-0.112 + 0.031 * i, 0.143)
		_stroke(paper, start, start + Vector2(0.016, 0.021 + sin(index + 4 * i) * 0.012), RED, 0.007)
	if index % 2 == 0:
		_stroke(paper, Vector2(-0.125, -0.104), Vector2(0.115, 0.11), RED, 0.014)
	else:
		_stroke(paper, Vector2(-0.103, -0.186), Vector2(0.093, -0.166), RED)
	return paper.build(parent)


static func _stroke(kit: Kit, start: Vector2, end: Vector2, ink := INK, width := 0.009) -> void:
	var side := (end - start).normalized().orthogonal() * (width * 0.5)
	var edge := Vector3(side.x, side.y, 0)
	var a := Vector3(start.x, start.y, 0.003 if ink == INK else 0.005)
	var b := Vector3(end.x, end.y, a.z)
	kit.quad(a - edge, a + edge, b + edge, b - edge, ink)


static func bread(parent: Node3D) -> MeshInstance3D:
	var crust := Kit.new()
	crust.lathe(Vector3.ZERO, [Vector3(-0.104, 0.212, 0.104), Vector3(-0.04, 0.3, 0.155),
		Vector3(0.047, 0.279, 0.15), Vector3(0.109, 0.202, 0.105),
		Vector3(0.13, 0.087, 0.05)], 10, Color("#d0732a"), Kit.STONE)
	for i in [-1, 0, 1]:
		crust.oval(Vector3(0.124 * i, 0.118 - absf(i) * 0.019, 0), Vector3(0.04, 0.024, 0.128),
			Color("#ffcf75"), 6, Vector3(0, 0.33, -i * 0.22))
	return crust.build(parent)
