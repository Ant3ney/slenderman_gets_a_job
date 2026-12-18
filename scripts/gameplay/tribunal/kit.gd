extends "res://scripts/gameplay/passage/facets.gd"


func rod(start: Vector3, end: Vector3, radius: float, color: Color, tip := -1.0,
		finish := PLAIN, sides := 7) -> void:
	var length := start.distance_to(end)
	var r := radius if tip < 0 else tip
	lathe(start, [Vector3(0, radius, radius), Vector3(length, r, r)], sides, color,
		finish, Quaternion(Vector3.UP, (end - start).normalized()).get_euler())


func tube(points: Array, radius: float, color: Color, tip := -1.0) -> void:
	var r := radius if tip < 0 else tip
	for i in range(1, points.size()):
		var weight := 1.0 / (points.size() - 1)
		rod(points[i - 1], points[i], lerpf(radius, r, (i - 1) * weight), color,
			lerpf(radius, r, i * weight))


func star(center: Vector3, radius: float, color: Color) -> void:
	var top := center + Vector3.BACK * radius * 0.32
	var last := center + Vector3.UP * radius
	for i in range(1, 11):
		var point := center + Vector3.UP.rotated(Vector3.BACK, PI * i / 5.0) * radius * (1.0 if i % 2 == 0 else 0.48)
		triangle(last, point, top, color if i % 2 == 0 else color.darkened(0.18))
		last = point
