extends Camera3D

const Company := preload("res://scripts/gameplay/creed/company.gd")
const Timeline := preload("res://scripts/gameplay/creed/timeline.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const Turn := preload("res://scripts/gameplay/camera_turn.gd")
const Sheet := preload("res://scripts/gameplay/creed/cue_sheet.gd")

enum { STREET, WHISPER, TRACK, LOW, FACE, PROFILE, RANK, HIGH, TRIO, TILT, GOLD, CRANE, CLOWN }

# Line within the verse, camera, vertical lens angle, then optional travel
# seconds and roll. A cut is instantaneous unless the shot specifies travel.
const SHOTS := {
	1: [[1, WHISPER, 28], [4, STREET, 48, 2.1]],
	2: [[1, TRACK, 32], [3, LOW, 52], [6, TRIO, 38]],
	3: [[1, PROFILE, 29], [2, LOW, 53], [3, PROFILE, 30], [6, STREET, 48, 0.18]],
	4: [[1, HIGH, 54], [2, RANK, 43, 0.79], [3, CLOWN, 28, 0.18], [4, RANK, 43, 0.25]],
	5: [[1, TRACK, 28], [2, WHISPER, 23, 0.16], [3, TRACK, 42, 0.18], [5, LOW, 54]],
	6: [[1, TRACK, 30], [3, FACE, 25], [4, PROFILE, 32]],
	7: [[1, RANK, 40], [3, TRIO, 31], [4, RANK, 40, 0.0, -5]],
	8: [[1, LOW, 55], [4, TRACK, 30, 1.3], [6, FACE, 23, 0.18]],
	9: [[1, TILT, 35, 0.0, 7], [3, TRACK, 48, 0.18], [4, TRACK, 27]],
	10: [[1, RANK, 43], [2, TRIO, 27, 0.17], [3, HIGH, 55, 0.22], [4, RANK, 42]],
	11: [[1, TRACK, 28], [2, LOW, 57], [4, PROFILE, 29], [6, FACE, 25]],
	12: [[1, FACE, 27], [3, TRACK, 32, 1.45], [4, TRACK, 25, 2.6]],
	13: [[1, HIGH, 54], [2, RANK, 39, 1.45], [4, TRIO, 26, 0.16], [5, RANK, 42, 0.22]],
	14: [[1, CRANE, 52], [3, FACE, 24, 0.16], [4, RANK, 42, 0.19, 6]],
	15: [[1, GOLD, 34], [2, FACE, 23, 0.16], [3, RANK, 45, 0.23], [4, TILT, 36, 0.0, 8], [6, WHISPER, 28]],
	16: [[1, CRANE, 52], [4, TRIO, 26, 0.18], [6, RANK, 38]],
	17: [[1, WHISPER, 27], [4, TRACK, 30, 1.73]],
	18: [[1, TRACK, 30], [4, LOW, 52]],
	19: [[1, PROFILE, 29], [4, LOW, 56], [6, TRACK, 33]],
	20: [[1, HIGH, 53], [3, RANK, 41, 0.96]],
	21: [[1, TRACK, 28], [2, WHISPER, 23, 0.17], [3, LOW, 49, 0.19], [5, TRACK, 29]],
	22: [[1, FACE, 24], [4, TRACK, 30]],
	23: [[1, RANK, 42], [3, TRIO, 32], [4, RANK, 42]],
	24: [[1, HIGH, 54], [2, RANK, 39, 1.3], [5, CLOWN, 28], [6, RANK, 42, 0.28]],
	25: [[1, TILT, 34, 0.0, -8], [3, LOW, 50], [4, TRACK, 29]],
	26: [[1, TRACK, 31], [3, TRIO, 42, 0.75], [5, LOW, 54]],
	27: [[1, PROFILE, 29], [3, FACE, 25], [4, LOW, 53], [6, WHISPER, 28]],
	28: [[1, HIGH, 58], [3, RANK, 43, 1.45], [6, GOLD, 34]],
	29: [[1, CRANE, 55], [4, RANK, 39], [6, GOLD, 31, 0.6]],
	30: [[1, TRACK, 26], [3, LOW, 54], [4, TRACK, 30], [6, TRIO, 38]],
	31: [[1, GOLD, 34], [2, TRIO, 26, 0.18], [3, RANK, 46, 0.18], [5, HIGH, 54]],
	32: [[1, CRANE, 52], [4, TRIO, 26, 0.16], [6, RANK, 38]],
}

var _turn := Turn.new()
var _distance := 0.0
var _steady := false


func _ready() -> void:
	near = 0.06
	far = 72.0


func _view(eye: Vector3, target: Vector3, lens: float, roll := 0.0) -> void:
	Lens.aim(self, eye, target, lens, 0.0 if _steady else deg_to_rad(roll))
	_distance = eye.distance_to(target)


func _close(face: Vector3, height: float, yaw: float, angle: float, offset: float) -> void:
	var axes := Basis(Vector3.UP, deg_to_rad(yaw))
	var target := face + axes.x * offset - Vector3.UP * (0.18 * height)
	var eye := target + axes.z * (height * 0.5 / tan(deg_to_rad(angle * 0.5)))
	_view(eye, target, angle)


func dialogue(cast: Company, closing: bool, p: float) -> void:
	_steady = GamePrefs.reduced_motion
	if closing:
		if p >= 0.36 and p < 0.54:
			_close(cast.bear_face(), 2.03, -29, 28, 0.11)
		elif p >= 0.16 and p < 0.36:
			_view(Vector3(-0.24, 1.8, 101), Vector3(-1.09, 1.55, 96), 36)
		else:
			_view(Vector3(-1.85, 1.23, 103.25), Vector3(-0.4, 1.28, 95.5), 40)
	elif p < 0.28:
		var push := 0.5 if _steady else smoothstep(0, 0.28, p)
		_view(Vector3(-2.7 + push, 2.86, 10.6 - 3.1 * push), Vector3(0, 1.93, -1.1), 48)
	elif p < 0.44:
		_close(cast.bear_face(), 3.76, 32, 33, 0.54)
	elif p < 0.55:
		_close(cast.clown_face(), 2.75, 23, 30, 0.24)
	elif p < 0.95:
		_close(cast.bear_face(), 2.88 if p < 0.8 else 2.1, -14, 28, 0.15)
	else:
		_view(Vector3(0, 1.02, 6.5), Vector3(0, 1.11, 0), 42)


func frame(cast: Company, cue: Timeline, seconds: float) -> void:
	_steady = GamePrefs.reduced_motion
	var q := cue.verse
	var p := cue.progress
	if q == Timeline.OVERTURE:
		var dolly := 0.48 if _steady else smoothstep(0, 1, p)
		_view(Vector3(-3.1 + 3.65 * dolly, 3.8 - 2.7 * dolly, 10 - 4.5 * dolly),
			Vector3(0, 1.32 - 0.46 * dolly, 0), 48 - 11 * dolly)
		return
	if q in [Timeline.INTERLUDE, Timeline.BOW]:
		_curtain(cast, p, q == Timeline.BOW)
		return
	var shots: Array = SHOTS[q]
	var index := 0
	while index + 1 < shots.size() and p >= Timeline.LINE_MARKS[shots[index + 1][0] - 1]:
		index += 1
	var shot: Array = shots[index]
	var start: float = Sheet.TIMES[(q - 1) * 6 + shot[0] - 1]
	var elapsed := seconds - start
	var duration: float = shot[3] if shot.size() >= 4 else 0.0
	var moving := not _steady and duration > 0 and elapsed < duration
	if moving:
		_compose(cast, cue, shots[index - 1])
		_turn.capture(self, _distance, 0.0)
	_compose(cast, cue, shot)
	if moving:
		_turn.blend(self, _distance, 0.0, smoothstep(0, duration, elapsed))
	if _steady or shot[0] == 6 and q in [16, 32] or q in [1, 17]:
		return
	var accent := 0.0
	if q in [4, 10, 20, 28] and index == 0:
		accent = 1.0 - smoothstep(0, 0.32, elapsed)
	translate_object_local(Vector3(0.024 * sin(seconds * 3.4),
		0.016 * sin(seconds * 4.3) + 0.059 * accent * sin(elapsed * 38), 0.0))
	rotate_object_local(Vector3.BACK, deg_to_rad(0.31 * cos(seconds * 2.6) + 1.63 * accent))


func _compose(cast: Company, cue: Timeline, shot: Array) -> void:
	var q := cue.verse
	var u := 0.5 if _steady else cue.progress
	var angle: float = shot[2]
	var roll: float = shot[4] if shot.size() >= 5 else 0.0
	var sign_x := -1.0 if q % 2 else 1.0
	var base := Vector3(0, 0, cue.z)
	# Keep the boots above the first descending note. Using the physical
	# frame height here preserves the shot when the long lens changes.
	match shot[1]:
		STREET:
			_view(base + Vector3(0.7, 2.66, 7.8), base + Vector3(0, 0.61, 0), angle)
		WHISPER, FACE, CLOWN:
			var mark := cast.clown_face() if shot[1] == CLOWN else cast.bear_face()
			var height := 2.22 if shot[1] == FACE else 2.89 - 0.42 * u
			var bearing := sign_x * (26 - 15 * u)
			_close(mark, height, bearing, angle, -sign_x * 0.21)
		PROFILE:
			var x := sign_x * (6.0 - 0.28 * u)
			var d := 2.67 / tan(deg_to_rad(angle * 0.5))
			_view(base + Vector3(x, 1.22, sqrt(d * d - x * x)), base + Vector3(0, 0.6, 0), angle)
		LOW:
			_view(base + Vector3(sign_x * (1.1 - 1.6 * u), 0.42, 5.32), base + Vector3(0, 0.51, 0), angle)
		TRACK, TILT:
			var x := (2.1 - 3.8 * u) * sign_x
			var d := (2.54 if shot[1] == TILT else 2.78) / tan(deg_to_rad(angle * 0.5))
			_view(base + Vector3(x, 1.36, sqrt(d * d - x * x)), base + Vector3(0, 0.57, 0), angle, roll)
		RANK, GOLD, TRIO:
			var group: bool = shot[1] != TRIO
			var d := (3.52 if group else 2.18) / tan(deg_to_rad(angle * 0.5))
			var slide := 0.0 if q in [16, 32] else (u - 0.5) * sign_x
			var x := slide * (3.6 if group else 7.9)
			var high := 0.83 if shot[1] == GOLD else 1.55
			_view(base + Vector3(x, high, d), base + Vector3(0, 0.83 if group else 1.02, 0), angle,
				roll * (1.0 - smoothstep(0.5, 0.8, u)))
		HIGH:
			_view(base + Vector3(-2.4 + 4.8 * u, 6.9, 7.35), base + Vector3(0, 0.37, -1.25), angle)
		CRANE:
			var drop := smoothstep(0, 0.36, u)
			_view(base + Vector3(1.7 * (1 - drop), 6.4 - drop * 5.37, 8.0 + drop * 1.8),
				base + Vector3(0, 0.7, -1.1 + drop), lerpf(angle, 38, drop))


func _curtain(cast: Company, p: float, ending: bool) -> void:
	var pull := smoothstep(0.19, 0.67, p)
	if _steady:
		pull = 0.0 if p < 0.38 else 1.0
	_close(cast.bear_face(), 2.45, -14, 28, 0.06)
	_turn.capture(self, _distance, 0)
	_view(Vector3(-1.85, 1.23, 103.25) if ending else Vector3(0.67, 3.85, 105.77),
		Vector3(-0.4, 1.28 if ending else 0.75, 95.5), 40 if ending else 48)
	_turn.blend(self, _distance, 0, pull)
