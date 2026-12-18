extends RefCounted

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Turn := preload("res://scripts/gameplay/camera_turn.gd")

# Each mark gives the landing time, travel time, subject, view height in metres,
# bearing, elevation, vertical field of view and roll. Hold between moves.
const LESSON := [
	[0, 0, Vector3(0, 1.44, 0.1), 3.07, 0, 5, 28, 0],
	[10.8, 1.6, Vector3(0, 1.38, 0.17), 2.99, -4, 9, 32, 0],
]
const WINTER := [
	[23.8, 0, Vector3(0.15, 1.42, -0.33), 3.61, -4, 4, 34, -3],
	[33.6, 8.9, Vector3(0.14, 1.38, -0.33), 3.38, 3, 4, 32, 0],
	[39.74, 5.64, Vector3(-0.9, 1.1, -0.31), 2.7, 10, 4, 32, 2],
	[45.55, 3.6, Vector3(-0.22, 1.38, -0.61), 3.7, -4, 2, 34, 0],
	[53.26, 7.71, Vector3(0.62, 1.53, -4.7), 4.3, 5, 3, 32, -2],
]
const FIRST_DAY := [
	[86.44, 0, Vector3(-0.22, 1.4, 0), 3.42, -7, 6, 31, -2],
	[96.66, 1.5, Vector3(0, 1.52, 0), 3.65, 0, 3, 29, 0],
	[101.52, 1.8, Vector3(-0.15, 1.51, 0), 3.5, -6, 6, 31, -3],
	[106.4, 2.2, Vector3(0, 1.58, 0), 3.63, 5, 5, 34, 1],
	[110.83, 1.72, Vector3(0.05, 1.53, 0), 3.63, 0, 1, 30, 0],
	[115.74, 1.45, Vector3(0.09, 1.41, 0.2), 2.98, -5, 6, 32, -4],
	[117.96, 1.26, Vector3(0.39, 1.49, 0.32), 2.53, 11, 4, 32, 6],
	[120.56, 1.92, Vector3(0, 1.45, 0.1), 3.09, 0, 6, 29, 0],
	[134.88, 1.91, Vector3(-0.25, 1.32, 0.3), 3.19, -9, 15, 33, -3],
	[139.8, 2.9, Vector3(0.03, 1.35, 0.57), 3.12, 7, 15, 34, 2],
	# Stay above the highway through the roll's flight and the recount.
	[143.62, 1.45, Vector3(0.13, 0.78, 0.94), 1.74, 14, 16, 39, 7],
	[144.79, 1.0, Vector3(-0.76, -0.21, 1.61), 1.53, -5, 15, 34, -6],
	[146.87, 1.77, Vector3(-1.09, 0.25, 1.54), 2.2, 8, 10, 39, -4],
	[148.24, 1.05, Vector3(0.24, 1.46, 0.32), 2.99, 12, 9, 36, 6],
	[153.87, 2.02, Vector3(0, 0.89, 0.87), 1.5, 0, 65, 34, 0],
	[164.88, 1.94, Vector3(0.05, 1.49, 0.17), 2.95, -7, 3, 34, -4],
	[170.39, 2.54, Vector3(-0.55, 1.05, 0.65), 1.34, 12, 24, 32, 5],
	[172.89, 2.5, Vector3(0.21, 1.31, 0.52), 1.86, -8, 12, 30, -4],
	[176.42, 2.13, Vector3(0.27, 0.96, 0.79), 1.61, 4, 49, 37, 0],
	[180.75, 2.87, Vector3(0, 1.47, 0.21), 3.02, 8, 4, 29, 2],
	[193.24, 2.14, Vector3(0, 1.54, 0), 3.57, 0, 3, 30, 0],
	[197.98, 2.15, Vector3(0.16, 1.5, 0), 3.6, 5, 5, 31, 3],
	[202.96, 2.65, Vector3(-0.36, 1.52, 0), 3.95, -6, 5, 32, -4],
	[207.42, 1.98, Vector3(0, 1.53, 0), 3.53, 0, 2, 32, 0],
	[211.96, 2.08, Vector3(0.03, 0.89, 0.92), 1.54, 0, 66, 35, 0],
	[217.07, 1.29, Vector3(0.38, 1.04, 0.87), 1.94, -5, 48, 37, -2],
	[224.75, 2.34, Vector3(0.05, 1.5, 0), 3.82, 1, 4, 32, 1],
	[228.12, 1.57, Vector3(0.26, 1.47, 0.27), 3.85, 11, 7, 34, 3],
	[230.35, 1.52, Vector3(0, 1.52, 0), 3.85, 0, 3, 32, 0],
	[232.45, 1.55, Vector3(0, 1.57, 0), 3.85, 0, 0, 28, 0],
	[236.51, 1.86, Vector3(0, 1.53, 0.07), 3.02, -6, 5, 28, -2],
]
const MARKET := [
	[0, 0, Vector3(0, 1.5, 0), 3.62, 0, 4, 31, 0],
	[4.9, 1.7, Vector3(0, 1.45, 0), 3.34, -4, 7, 30, -2],
	[8.25, 2.0, Vector3(-0.18, 1.61, 0.26), 2.58, 17, -1, 36, -8],
	[12.25, 2.0, Vector3(0.32, 1.29, 0.25), 1.82, -13, 11, 34, 7],
	[16, 2, Vector3(0, 1.46, 0.12), 3.59, -2, 4, 32, 1],
	# Follow the bell to the open door, then turn back along the order rail.
	[22, 2.74, Vector3(1.19, 1.47, -0.35), 3.81, -16, 6, 34, 3],
	[25.25, 2.74, Vector3(4.4, 1.26, -0.42), 2.7, -54, 7, 35, -5],
	[27.25, 1.98, Vector3(4.55, 1.24, -0.33), 2.52, -64, 2, 32, -3],
	[30.25, 2.96, Vector3(0.85, 1.56, -0.12), 3.81, -7, 4, 31, 1],
	[34.25, 2.88, Vector3(-2.68, 1.32, -1.4), 1.84, 9, 8, 32, -7],
	[39.25, 2.9, Vector3(0, 1.53, 0), 3.59, 3, 4, 31, 2],
	[43.75, 2.25, Vector3(1.29, 1.27, 0.21), 1.99, -13, 8, 32, 8],
	[48.5, 2.57, Vector3(0.1, 1.49, 0), 3.54, -6, 9, 34, -2],
	[55.25, 1.95, Vector3(0.21, 1.31, 0.21), 2.33, -5, 10, 35, -6],
	[57, 1.51, Vector3(0.31, 1.26, 0.22), 1.9, 9, 14, 34, 7],
	[60.75, 1.94, Vector3(0, 1.46, 0.1), 3.41, 4, 5, 32, 1],
	[63.5, 2.37, Vector3(-1.22, 1.26, 0.25), 1.94, -4, 12, 33, -9],
	[67.5, 2, Vector3(-0.16, 1.66, 0.18), 2.62, 11, 3, 35, 6],
	[72, 2.32, Vector3(-0.34, 1.42, 0.16), 3.55, -9, 5, 32, 1],
	[78.5, 2.3, Vector3(-0.12, 1.29, 0.27), 2.88, -6, 17, 35, -5],
	[81, 1.86, Vector3(0, 1.55, 0.08), 3.73, 4, 4, 32, 2],
	[83.5, 2.05, Vector3(1.87, 1.28, -1.28), 2.08, -7, 22, 35, 8],
	[88.5, 2.97, Vector3(0, 1.45, 0), 3.59, -5, 5, 30, -1],
	[92.26, 1.96, Vector3(1.29, 1.24, 0.15), 2.11, -13, 9, 37, -6],
	[96.5, 2, Vector3(1.45, 1.48, -0.31), 3.87, -22, 7, 32, -3],
	[100.5, 2.8, Vector3(-0.1, 1.47, 0), 3.62, 4, 4, 31, 2],
	[105, 1.91, Vector3(0.02, 1.12, 0.4), 2.26, -4, 21, 35, 8],
	[109.5, 2.29, Vector3(0, 1.59, 0.06), 3.59, 4, 4, 31, 2],
	[111.5, 1.81, Vector3(0.445, 1.2, 0.27), 2.12, -12, 4, 36, -9],
	[115.5, 1.9, Vector3(0.43, 1.27, 0.29), 1.87, -20, 7, 36, 8],
	[120, 2.31, Vector3(0, 1.59, 0), 3.7, 5, 5, 33, 2],
	[125.5, 2.16, Vector3(-1.28, 1.24, 0.22), 1.89, -1, 10, 32, -7],
	[129, 2.28, Vector3(-0.07, 1.63, 0.29), 2.61, 19, 2, 34, 8],
	[133, 2.04, Vector3(0, 1.54, 0.15), 3.64, 3, 5, 31, 1],
	[138, 2.16, Vector3(0.4, 1.24, 0.29), 1.88, -18, 17, 34, -8],
	[143.5, 2.68, Vector3(0, 1.53, 0), 3.66, -5, 4, 30, 2],
	[148, 2.7, Vector3(3.56, 1.31, -1.4), 1.94, 6, 11, 32, 9],
	[153.5, 3, Vector3(1.56, 1.45, -0.33), 3.79, -26, 6, 33, 3],
	[157.5, 2.52, Vector3(-0.29, 1.5, 0.12), 3.54, 3, 4, 31, -2],
	[162, 2.3, Vector3(-0.04, 1.65, 0.24), 2.61, 11, -4, 35, -7],
	[165.75, 1.78, Vector3(0.32, 1.32, 0.26), 1.91, -16, 9, 34, 6],
	[170.5, 2.82, Vector3(0.08, 1.47, 0), 3.52, -4, 4, 32, -3],
	[176, 4.25, Vector3(0, 1.17, 0.22), 1.94, 0, 7.56, 37, 0],
]
const LAST_BATCH := [
	[220, 0, Vector3(0, 1.51, 0), 3.68, 0, 5, 29, 0],
	[224.25, 2.25, Vector3(0.36, 1.27, -1.25), 2.4, 0, 33, 37, -7],
	[227.5, 2.58, Vector3(2.54, 1.34, -1.59), 2.35, 12, 19, 34, 9],
	[231.5, 2.58, Vector3(1.15, 1.47, -0.1), 3.85, -18, 5, 33, 2],
	[236.5, 2.14, Vector3(1.5, 1.34, -1.1), 2.52, 0, 25, 36, -7],
	[241.5, 2.55, Vector3(0.05, 1.46, 0.21), 3.68, 5, 6, 30, 2],
	[248, 2.32, Vector3(0.63, 1.52, 0), 3.91, -11, 7, 34, -3],
	[251.32, 2.78, Vector3(4.41, 1.36, -0.3), 2.32, -36, 6, 36, 6],
	[252.81, 1.41, Vector3(4.6, 1.33, -0.32), 2.13, -43, 9, 34, 4],
	[255.75, 2.84, Vector3(0, 1.52, 0), 3.94, 0, 0, 29, 0],
]
var focus_distance := 0.0
var shop: Shop
var _turn := Turn.new()


func _init(bakery: Shop) -> void:
	shop = bakery


func follow(marks: Array, time: float) -> void:
	var index := 0
	while index < marks.size() - 1 and time >= marks[index + 1][0]:
		index += 1
	focus_distance = _compose(marks[index])
	if index + 1 == marks.size():
		return
	var next: Array = marks[index + 1]
	var start: float = next[0] - next[1]
	if time <= start:
		return
	_turn.capture(shop.camera, focus_distance, 0.0)
	focus_distance = _turn.blend(shop.camera, _compose(next), 0.0, smoothstep(start, next[0], time)).x


func _compose(mark: Array) -> float:
	var focus: Vector3 = mark[2]
	var pitch := deg_to_rad(mark[5])
	var bearing := deg_to_rad(mark[4])
	var distance: float = mark[3] * 0.5 / tan(deg_to_rad(mark[6]) * 0.5)
	var eye := Vector3(sin(bearing) * cos(pitch), sin(pitch), cos(bearing) * cos(pitch))
	shop.aim(focus + eye * distance, focus, mark[6], deg_to_rad(mark[7]))
	return distance


func dialogue(shot: String, line: int, progress: float) -> void:
	if line <= 0 or shot in ["s01", "rt01", "rt05", "rt06"] or (shot == "s30" and line > 5):
		return
	var lines: Array = BakeryScreenplay.OPENING if shot.begins_with("s") else MorningRushScreenplay.OPENING
	if shot in ["s30", "r15"]:
		lines = BakeryScreenplay.CODA if shot == "s30" else MorningRushScreenplay.CODA
	if line > lines.size() or lines[line - 1][0] != shot:
		return
	var row: Array = lines[line - 1]
	var who: String = "slender" if row[2] == "Slenderman" else row[2].to_lower()
	var actor := shop.actor(who)
	if not actor.visible:
		return
	var cue := 1.0 if GamePrefs.reduced_motion else smoothstep(0.0, 0.38, progress) - smoothstep(0.69, 1, progress)
	if shot == "s03" and line == 4:
		return
	# Begin and end at the two-shot so the pause between lines doesn't
	# change the framing when the recorded voice falls silent.
	var camera := shop.camera
	var side := signf(actor.position.x)
	var reach := 0.19
	if shot in ["s03", "rt03", "r15"]:
		reach = 0.34
	elif shot == "rt04":
		reach = 0.48
	var distance := camera.position.z + 0.02
	_turn.capture(camera, distance, 0)
	var target := Vector3(actor.position.x, 1.75 if actor.tall else 1.52, 0.1)
	var eye := target + Vector3(-side * 0.97, -0.42 if actor.tall else 0.27, 3.56)
	shop.aim(eye, target, 32, deg_to_rad(side * 10))
	_turn.blend(camera, eye.distance_to(target), 0, cue * reach)
