extends RefCounted

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")
const Poses := preload("res://scripts/gameplay/tea/poses.gd")
const Turn := preload("res://scripts/gameplay/camera_turn.gd")

var shop: Shop
var _glass := ShaderMaterial.new()
var _focus: Vector3
var _depth: float
var _turn := Turn.new()
var _distance: float
var _line_start := -INF
var _dialogue_turn := Turn.new()


func _init(bakery: Shop) -> void:
	shop = bakery
	var screen := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	screen.mesh = quad
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position.z = -1.0
	_glass.shader = preload("res://scripts/gameplay/tea/daylight.gdshader")
	_glass.render_priority = -100
	screen.material_override = _glass
	shop.camera.add_child(screen)


# Set the height of the frame at the mark, in metres. Changing the lens alone
# then moves the camera the opposite way and keeps the singer the same size.
func _frame(mark: Vector3, bearing: float, elevation: float, height: float, lens: float, roll: float) -> void:
	var angle := deg_to_rad(bearing)
	var pitch := deg_to_rad(elevation)
	var distance := height * 0.5 / tan(deg_to_rad(lens * 0.5))
	_distance = distance
	var offset := Vector3(sin(angle) * cos(pitch), sin(pitch), cos(angle) * cos(pitch))
	shop.aim(mark + offset * distance, mark, lens, deg_to_rad(roll))


func _expose(light: float) -> void:
	_distance = -shop.camera.to_local(_focus).z
	_glass.set_shader_parameter(&"distance_to_subject", _distance)
	_glass.set_shader_parameter(&"depth_of_field", _depth)
	_glass.set_shader_parameter(&"sunlight", light)


func begin_line(continuous: bool, time: float) -> void:
	_line_start = -INF
	if continuous and not GamePrefs.reduced_motion:
		_dialogue_turn.capture(shop.camera, _distance, _depth)
		_line_start = time


func dialogue(key: String, cue: int, time: float, fraction: float) -> void:
	var camera := shop.camera
	var t := 0.0 if GamePrefs.reduced_motion else time
	var u := 0.65 if GamePrefs.reduced_motion else smoothstep(0, 1, fraction)
	var tea := key.begins_with("post")
	var close := camera.position.z < 4.0
	_depth = 0.62 if close else 1.38
	_focus = camera.position - camera.basis.z * (camera.position.z - 0.14)
	if key == "pre02" and cue in [2, 3]:
		var x := -0.57 if cue == 2 else 1.57
		_focus = Vector3(x, 1.59, 0.18)
		_frame(Vector3(x, 1.51, 0.15), -x * 13, 3, 1.64 - 0.34 * u, 34, 6 * x)
	elif key == "pre04" and cue in [2, 3, 4, 5, 6]:
		var x: float = [1.01, -1.12, 0.0, 0.0, -1.12][cue - 2]
		_focus = Vector3(x, 1.65, 0.15)
		_frame(Vector3(x * 0.49, 1.52, 0.1), -x * 18 + 5 * u, 8, 2.97, 37, -4 * x)
	elif key == "pre05" and cue == 4:
		_focus = Vector3(-1.65, 1.12, 0.63)
		_depth = 0.21
		_frame(_focus, 12, 16, 0.68 - 0.16 * u, 33, -11 * u)
	elif key == "pre05" and cue == 5:
		_focus = Vector3(-1.22, 1.62, 0.19)
		_frame(_focus, 16, -10, 1.83 - 0.48 * u, 45, 12 - 7 * u)
	elif key == "pre06":
		var x := sin(t * 0.51) * (1.0 - smoothstep(0.0, 1.0, fraction) if cue == 5 else 1.0)
		_focus = Vector3(0, 1.58, 0.15)
		_frame(Vector3(0.22 + x * 0.16, 1.57, 0.19), x * 10, 10, 3.28, 36, -x * 2)
	elif key == "post01" and cue == 0:
		_focus = Vector3(-0.37 + 0.86 * u, 1.0, -0.18)
		_depth = 0.27
		_frame(_focus, -16 + 27 * u, 27 - 7 * u, 0.77, 32, -3 + 5 * u)
	elif key == "post04":
		var out := 1.0 if GamePrefs.reduced_motion else u
		_focus = Vector3(0.0, 1.05, -0.22)
		_frame(Vector3(0, 1.12, -0.24), 13 * (1 - out), 7 + 4 * out, 2.08 + 0.75 * out, 35, 0)
	else:
		var drift := sin(t * (0.41 if tea else 0.68))
		camera.position += camera.basis.x * drift * (0.045 if close else 0.13)
		if not GamePrefs.reduced_motion:
			camera.rotate_object_local(Vector3.BACK, drift * (0.014 if tea else 0.047))
			if close:
				camera.fov *= 1.0 - 0.08 * u
	var duration := 0.92 if tea else 0.73
	if (key == "pre05" and cue == 4) or (key == "pre06" and cue == 5):
		duration = 0.35
	if time - _line_start < duration and not GamePrefs.reduced_motion:
		var weight := smoothstep(0, duration, time - _line_start)
		var plane := _dialogue_turn.blend(camera, -camera.to_local(_focus).z, _depth, weight)
		_focus = camera.position - camera.basis.z * plane.x
		_depth = plane.y
	_expose(0.84 if tea else 0.54)


func intro(t: float) -> void:
	var book := smoothstep(0.0, 2.24, t)
	var rise := smoothstep(2.65, 6.58, t)
	var cross := smoothstep(3.15, 10.35, t)
	var return_pan := smoothstep(10.8, 16.98, t)
	var mark := Vector3(-1.48, 1.04, 0.58).lerp(Vector3(0.59, 1.64, 0.14), cross)
	mark.y += 0.46 * rise * (1.0 - cross)
	mark = mark.lerp(Vector3(Poses.MARKS.tomas, 1.49, 0.17), return_pan)
	mark = Vector3(0.22, 1.57, 0.19).lerp(mark, book)
	var size := 3.28 - 2.11 * book + 1.94 * rise - 1.63 * return_pan
	_frame(mark, 32 * book - 54 * cross + 39 * return_pan, 10 + 18 * book - 22 * rise + 14 * return_pan,
		size, 36 + 3 * book - 6 * rise + return_pan, -9 * book + 10 * rise + 2 * cross - 10 * return_pan)
	_focus = mark
	_depth = 1.38 - 1.14 * book + 0.74 * rise - 0.64 * return_pan
	_expose(0.64)


func song(n: int, t: float, first: int) -> void:
	var next := n + 1
	var boundary: float = Sheet.LINES[first][0]
	if n < 40 and t > boundary + 4.0:
		boundary = Sheet.LINES[first + 3][0]
	else:
		next = n
	var group := next % 10 in [0, 1]
	var across := not group and absf(Poses.MARKS[Poses.soloist(next - 1)] - Poses.MARKS[Poses.soloist(next)]) > 2
	var width := 1.05 if across else 0.84
	var center := boundary - (0.18 if across else 0.10)
	if next == 14:
		center = boundary - 0.11
	elif next == 11:
		center = boundary + 0.12
	if next > 1 and absf(t - center) < width and not GamePrefs.reduced_motion:
		var weight := smoothstep(center - width, center + width, t)
		_compose(next - 1, minf(t, boundary))
		_turn.capture(shop.camera, _distance, _depth)
		var offset := -shop.camera.to_local(_focus).z - _distance
		_compose(next, maxf(t, boundary))
		offset = lerpf(offset, -shop.camera.to_local(_focus).z - _distance, weight)
		# Leave headroom under the song timer as Slender enters above Tomas.
		var widen := 0.17 if group else (0.73 if across or next == 2 else 0.44)
		if next in [20, 30]:
			widen = 0.36
		elif next == 37:
			widen = 0.0
		var plane := _turn.blend(shop.camera, _distance, _depth, weight, widen)
		var lift := 0.03 if across else 0.055
		match next:
			10, 15, 17, 24, 32: lift = -0.13
			3, 11: lift = 0.23
			14, 38: lift = 0.0
		shop.camera.position.y += lift * sin(weight * PI)
		_focus = shop.camera.position - shop.camera.basis.z * (plane.x + offset)
		_depth = plane.y
	else:
		_compose(n, t)
	var sun := 0.61 + 0.22 * smoothstep(245, 318, t) + 0.57 * smoothstep(364, 388, t)
	if n == 12:
		var dark := smoothstep(119.73, 120.47, t) - smoothstep(122.915, 123.555, t)
		sun *= 1.0 - 0.94 * dark
	_expose(sun)


func _compose(n: int, t: float) -> void:
	var first := (n - 1) * 3
	var start: float = Sheet.LINES[first][0]
	var end: float = Sheet.LINES[first + 2][1]
	var u := smoothstep(start, end, t)
	var middle: float = Sheet.LINES[first + 1][0]
	var last: float = Sheet.LINES[first + 2][0]
	var span := 1.60 if n == 34 else 1.05
	var answer := smoothstep(middle - 0.32 * span, middle + 0.68 * span, t)
	var finish := smoothstep(last - 0.32 * span, last + 0.68 * span, t)
	var accent := answer - finish
	if n % 10 == 0:
		_refrain(n, t, u)
	else:
		_solo(n, Poses.soloist(n), t, u, accent, finish)


func _solo(n: int, singer: String, t: float, u: float, accent: float, finish: float) -> void:
	var baker := shop.actor(singer)
	var tall := baker.tall
	var face := baker.head.to_global(Vector3(0, 0.19, 0.15))
	_focus = face
	_depth = 0.54 if tall else 0.34
	var mark := Vector3(Poses.MARKS[singer], 1.88 if tall else 1.49, 0.17)
	if n in [4, 8, 14, 19]:
		mark.x -= 0.22
	var bearing := lerpf(-14, 16, u)
	var elevation := 6.0
	var size := 2.35 if tall else 1.48
	var lens := 34.0
	var roll := 0.0
	match n:
		1:
			bearing = 17 - 36 * u
			mark.x += 0.15 * accent
			elevation = 20 - 27 * u
			roll = -7 + 16 * u
			size -= 0.26 * accent + 0.16 * finish
		2, 22, 33:
			bearing = 23 - 32 * u
			elevation = -7 + 12 * u
			roll = (7 * accent - 8 * finish) if n == 33 else 3 - 6 * u
			lens = 41 - 14 * u
		3:
			elevation = 17 - 5 * accent - 11 * finish
			roll = 9 - 16 * accent
			size += 0.29 - 0.32 * accent
			mark.x += 0.12 * accent
			mark.y += 0.14 * accent - 0.07
			mark.z += 0.18 * (1 - accent)
		4:
			# The clock gets one beat of its own before the operatic appeal.
			var tick := smoothstep(47.03, 47.95, t) - smoothstep(48.47, 49.55, t)
			var clock := Vector3(Poses.MARKS.tomas + 0.46, 2.12, -1.1)
			_focus = face.lerp(clock, tick)
			mark = mark.lerp(Vector3(clock.x - 0.11, 2.02, -0.34), tick)
			bearing = -20 + 29 * u
			roll = -10 + 22 * u - 13 * tick
			elevation = -6 - 7 * finish
			size -= 0.54 * tick + 0.12 * finish
			lens = 40 + 9 * finish
		5, 6:
			bearing = (27 if tall else -25) * (1.0 - 1.67 * u)
			elevation = 14 - 22 * u
			roll = -9 * accent + 5 * finish
			mark.x += 0.19 * accent
			_focus = face.lerp(baker.right.global_position, 0.85 * accent)
			size -= 0.24 * accent
		7, 15, 29:
			bearing = 28 - 35 * u if tall else -24 + 42 * u
			elevation = 4 + 19 * accent
			size += 0.18 * accent
			roll = (8 if n != 15 else -5) * accent
			mark.z += 0.27 * accent
			mark.y -= 0.1 * accent
			_depth = 0.88
		8, 14, 19, 32:
			var shelf := smoothstep(0.02, 0.56, u) - 0.79 * smoothstep(0.71, 1, u)
			mark.x += shelf * 0.47
			bearing = lerpf(17, -19, shelf)
			elevation = -9 * shelf if n == 14 else 12 - 16 * u
			roll = -5 + 13 * shelf
			mark.y += shelf * (0.26 if n == 14 else -0.05)
			size += shelf * 0.32
			_depth = 0.65
		9, 36, 37:
			var side := -1 if n == 37 else 1
			elevation = 24 - 22 * u
			bearing = side * (23 - 35 * u)
			roll = side * (8 - 14 * u)
			mark.y -= 0.11 * (1.0 - u)
			size += 0.22 - 0.35 * u
			lens = 44
			_depth = 0.96
		11, 17:
			var prop := accent if n == 11 else finish
			mark.x += 0.14 * prop
			bearing = -12 + 30 * prop
			roll = -6 + 17 * prop
			size -= 0.26 * prop
			elevation = 13 - 15 * u
			_focus = face.lerp(baker.right.global_position, prop * 0.87)
		12:
			# A dolly zoom stretches the bakery on "the lights went out".
			var dim := smoothstep(0.12, 0.61, u)
			lens = 22 + 32 * dim
			bearing = 9 - 13 * dim
			elevation = 4 - 6 * dim
			roll = -10 * dim + 8 * finish
			size -= 0.37 * u
			mark.y += 0.12 * u
		13, 28, 35:
			bearing = -27 + 46 * u
			roll = 9 - 16 * u
			elevation = 7 - 14 * accent
			lens = 44 - 16 * u
			size += 0.16 * accent
			_depth = 0.54
		16:
			var snow := smoothstep(Sheet.PHONE_STATIC_AT - 0.74, Sheet.PHONE_STATIC_AT, t) - smoothstep(158.65, 159.55, t)
			mark.x += 0.165 * snow
			mark.y += 0.041 * snow
			bearing = -12 + 16 * snow
			roll = 4 - 18 * snow
			size -= 0.45 * snow
			_depth -= 0.25 * snow
			_focus = face.lerp(baker.right.global_position + Vector3(0, 0.08, 0.16), snow)
		18:
			bearing = 31 - 35 * u
			elevation = 13 - 14 * u
			mark.y -= 0.31 * (1.0 - u)
			size += 0.67 * (1.0 - u)
			roll = -7 + 9 * u
		21, 23, 26:
			bearing = (1 if n == 21 else -1) * (18 - 23 * u)
			elevation = 4 - 6 * u
			lens = 25
			size = 1.48 - 0.27 * u
			mark.y += 0.064 * u
		24:
			elevation = 9 + 18 * accent
			mark.z += 0.21 * accent
			mark.y -= 0.09 * accent
			size += 0.18 * accent
			_depth = 0.74
		25, 27:
			bearing = 8 + 20 * u
			size += 0.4 * u
			mark.x -= 0.26 * u
			roll = -4 * u
		31, 34:
			var turn := smoothstep(0, 0.12, u) if n == 31 else accent
			var side := -1 if n == 31 else 1
			bearing = side * (24 - 45 * turn)
			roll = side * (8 - 20 * turn + 10 * finish)
			mark.x += 0.32 * side * turn
			elevation = 15 - 24 * turn
			size += 0.17 * turn - 0.19 * finish
			lens = 43
		38, 39:
			bearing = -18 + 21 * u
			elevation = 7 - 9 * u
			size -= 0.19 * u + (0.15 * finish if n == 38 else 0.0)
			mark.y += 0.125 * u
			roll = 10 * finish if n == 38 else 0.0
			lens = 39 - 15 * u
	_frame(mark, bearing, elevation, size, lens, roll)


func _refrain(n: int, t: float, u: float) -> void:
	_focus = Vector3(0, 1.55, 0.14)
	_depth = 1.35
	match n:
		10:
			_frame(Vector3(-0.13, 1.45, 0.06), -15 + 24 * u, 9 - 9 * u, 3.15 + 0.17 * u, 34, 3 - 4 * u)
		20:
			_frame(Vector3(0, 1.54, 0.06), -28 + 52 * u, 4 - 9 * sin(u * PI), 2.79, 40, 7 - 14 * u)
		30:
			_frame(Vector3(-0.34, 1.55, 0.06), 31 - 47 * u, 18 - 15 * u, 3.42, 41 - 11 * u, -3 + 9 * u)
		40:
			var rise := smoothstep(374.065, 382.5, t)
			var chord := smoothstep(383.14, 389.85, t)
			var salute := smoothstep(391.175, 392.18, t)
			_frame(Vector3(0.32, 1.47 - 0.03 * chord + 0.14 * salute, 0.0),
				-18 + 35 * rise - 17 * chord, 12 - 20 * rise + 6 * chord,
				3.59 + 0.09 * chord - 0.17 * salute, 34 + 15 * rise - 19 * chord, 6 - 13 * rise + 7 * chord)


func toast(seconds: float) -> void:
	_refrain(40, seconds, 1.0)
	_expose(1.42)
