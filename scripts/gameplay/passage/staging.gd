extends Node3D

const Alley := preload("res://scripts/gameplay/passage/alley.gd")
const Baker := preload("res://scripts/gameplay/passage/baker.gd")
const Insert := preload("res://scripts/gameplay/passage/insert.gd")
const Dialogue := preload("res://scripts/gameplay/passage/dialogue.gd")
const Song := preload("res://scripts/gameplay/passage/aria.gd")
const Sheet := preload("res://scripts/gameplay/passage/cue_sheet.gd")
const Flashback := preload("res://scripts/gameplay/passage/flashback.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const Vow := preload("res://scripts/gameplay/passage/vow.gd")

const THRESHOLD := Vector3(-2.26, 0, -2.42)
const OUTSIDE := Vector3(-1.15, 0, -2.42)
const HOLD_DOOR := Vector3(-1.84, 0, -3.33)
const ELI_UP := Vector3(-1.52, 0, -0.68)
const LEAVE_BENCH := Vector3(-1.33, 0, 0.89)
const NEXT_BATCH := Vector3(-0.57, 0, -0.85)
const STILL := Vector3.ZERO

var alley := Alley.new()
var singer := Baker.new(true)
var eli := Baker.new(false)
var _camera := Camera3D.new()
var _bench := Insert.new()
var forest := Flashback.new()
var lens := Lens.new()
var vow := Vow.new()


func _ready() -> void:
	add_child(alley)
	alley.add_child(singer)
	alley.add_child(eli)
	alley.add_child(vow)
	_bench.position.x = 15
	add_child(_bench)
	add_child(forest)
	add_child(_camera)
	_camera.current = true
	add_child(lens)


func _wide() -> void:
	Lens.aim(_camera, Vector3(1.68, 1.52, 5.85), Vector3(-0.72, 1.33, 0.55))


func _two(standing := 0.0, approach := 1.0) -> void:
	var eye := Vector3(1.52 + 0.52 * standing, 1.46, 0.67)
	var aim := Vector3(-1.94, 1.22 + 0.38 * standing, 0.13)
	Lens.aim(_camera, Vector3(1.83, 1.66, 4.39).lerp(eye, approach),
		Vector3(-0.57, 1.64, 0.24).lerp(aim, approach), lerpf(44, 38 + 10 * standing, approach))


func _close() -> void:
	Lens.aim(_camera, Vector3(0.82, 1.55, -0.94), Vector3(-1.9, 1.34, 0.56), 32)


func _passage(breeze: float) -> void:
	_bench.hide()
	alley.show()
	alley.sway(0 if GamePrefs.reduced_motion else breeze)
	alley.open(0)
	eli.show()
	singer.show()


func aria(seconds: float) -> void:
	var finale := seconds >= 244.01 and seconds < 277.58
	if not finale:
		vow.clear()
	if forest.play(seconds, _camera, lens):
		alley.hide()
		_bench.hide()
		return
	lens.hide()
	_passage(sin(seconds * 0.87) * sin(seconds * 0.42))
	var section := Sheet.section(seconds)
	var t: float = Song.STILL[section] if GamePrefs.reduced_motion else seconds
	if finale and GamePrefs.reduced_motion:
		t = Vow.still(seconds)
	Song.frame(singer, eli, t)
	if finale:
		vow.frame(_camera, lens, singer, t)
		return
	match section:
		0:
			var drift := smoothstep(7, 23.77, t)
			Lens.aim(_camera, Vector3(1.68, 1.52, 5.85).lerp(Vector3(0.67, 1.87, 4.71), drift),
				Vector3(-0.72, 1.33, 0.55).lerp(Vector3(-0.59, 1.66, 0.66), drift))
		1:
			var push := smoothstep(23.77, 34, t)
			Lens.aim(_camera, Vector3(-1.13, 2.00, 3.64).lerp(Vector3(-0.56, 2.13, 2.79), push),
				Vector3(-0.14, 1.92 + 0.22 * push, 0.83), 41)
		3:
			Lens.aim(_camera, Vector3(1.94, 1.91, 3.14), Vector3(-0.09, 1.96, 0.83), 39)
		4:
			var pull := smoothstep(85.13, 97.77, t)
			Lens.aim(_camera, Vector3(1.81, 1.96, 3.24).lerp(Vector3(1.91, 1.62, 5.18), pull),
				Vector3(0.01, 2.02, 0.78).lerp(Vector3(-0.23, 1.62, 0.46), pull))
		5, 6:
			# The singer holds "mind" across the return to the bench.
			_two(1.0 - smoothstep(117.13, 118.5, t), smoothstep(113.1, 117.1, t))
		16, 17: _two(1.0 - smoothstep(277.55, 279.7, t))
		7: _close()
		8:
			Lens.aim(_camera, Vector3(0.13, 1.39, -1.48), Vector3(-1.94, 1.28, 0.61), 36)
		9:
			Lens.aim(_camera, Vector3(1.83, 1.7, 3.75), Vector3(-1.61, 1.55, 1.29), 45)
		10:
			var turn := smoothstep(169, 175, t)
			Lens.aim(_camera, Vector3(1.91, 1.88, 4.46), Vector3(-1.31, 1.83, 1.9).lerp(
				Vector3(-0.25, 1.83, 0.8), turn), 36)
		12:
			# Match the last forest portrait and pull away to reveal the apron.
			var pull := smoothstep(204.28, 213.85, t)
			Lens.aim(_camera, Vector3(-0.11, 2.32, 2.24).lerp(Vector3(1.64, 1.51, 5.41), pull),
				Vector3(-0.11, 2.39, 0.86).lerp(Vector3(-0.59, 1.57, 0.71), pull), 36 + 5 * pull)
			lens.expose(_camera, t, 0.63 * (1 - pull), Vector3(-2.01, 2.45, 0), 0.6)
		13:
			var bow := smoothstep(215.9, 219.9, t)
			Lens.aim(_camera, Vector3(-0.93, 1.59, 4.44), Vector3(-1.17, 1.86 - 0.44 * bow, 0.04), 45)


func dialogue(cue: int, fraction: float, time: float, speaking: bool) -> void:
	vow.clear()
	lens.hide()
	forest.hide()
	_camera.environment = null
	var u := fraction if not GamePrefs.reduced_motion else 0.85
	var t := time if not GamePrefs.reduced_motion else 0.0
	if cue == Dialogue.TRAY:
		alley.hide()
		_bench.show()
		_bench.frame(u * Dialogue.ACTION_TIME[cue])
		Lens.aim(_camera, Vector3(15, 0.94, 1.77), Vector3(14.89, 0.196, 0), 35)
		return
	_passage(sin(PI * u) * sin(t * 1.3))
	eli.cup_rest = Vector3.ZERO
	_wide()
	match cue:
		Dialogue.ARRIVAL, 0, 1, Dialogue.JOIN:
			_enter(cue, u, t, speaking)
		Dialogue.RISE:
			var rise := smoothstep(0.03, 0.34, u)
			var walk := smoothstep(0.34, 0.83, u)
			var at := Song.SEAT.lerp(Song.RISE, rise).lerp(Song.MARK, walk)
			singer.pose(at, 90 - 83 * smoothstep(0.65, 0.93, u), 1 - rise, 5 + 13 * sin(PI * rise),
				-18, 23, STILL, 0, Baker.walk(walk, 2), t)
			eli.pose(Song.ELI, 90, 1, 4, -29, -14 - 15 * rise, STILL, 0, Vector2.ZERO, t)
		Dialogue.SILENCE:
			Song.frame(singer, eli, Song.POSES[-1][0])
			_two()
		Dialogue.CLATTER, 34, 35, 36, 37, Dialogue.EXIT:
			_return(cue, u, t, speaking)
		_:
			_conversation(cue, u, t, speaking)


func _enter(cue: int, u: float, t: float, speaking: bool) -> void:
	var arrive := u if cue == Dialogue.ARRIVAL else 1.0
	var join := u if cue == Dialogue.JOIN else 0.0
	var open := smoothstep(0, 0.08, arrive) - smoothstep(0.24, 0.31, arrive)
	var again := smoothstep(0.81, 0.91, arrive) - smoothstep(0.27, 0.54, join)
	alley.open(open + again)
	var step := smoothstep(0.07, 0.25, arrive)
	var cross := smoothstep(0.23, 0.59, arrive)
	var sit := smoothstep(0.58, 0.79, arrive)
	var at := (THRESHOLD + Vector3.LEFT * 0.7).lerp(OUTSIDE, step).lerp(Song.RISE, cross).lerp(Song.SEAT, sit)
	singer.pose(at, 90 - 94 * smoothstep(0.17, 0.27, arrive) + 94 * smoothstep(0.52, 0.64, arrive),
		sit, 5 + sin(sit * PI) * 12, 38 * again, 9, STILL, 1 - smoothstep(0.78, 0.92, arrive),
		Baker.walk(step, 2) + Baker.walk(cross, 4), t)
	eli.visible = arrive > 0.84
	step = smoothstep(0.85, 1.0, arrive)
	cross = smoothstep(0, 0.64, join)
	sit = smoothstep(0.61, 1, join)
	at = (THRESHOLD + Vector3.LEFT * 0.66).lerp(THRESHOLD, step).lerp(ELI_UP, cross).lerp(Song.ELI, sit)
	eli.pose(at, 47 - 25 * cross + 68 * sit, sit, 4, -31, -8 * sit, STILL, 1,
		Baker.walk(step, 1) + Baker.walk(cross, 3), t, speaking)


func _gaze(cue: int) -> Vector4:
	var facing := 31.0 if cue < 12 or cue >= Dialogue.FIRST_CODA else 3.0
	var incline := 11.0
	if cue in [8, 9, 15, 16, 18, 19, 21, 22, 31]:
		incline = 20.0
	if cue in [25, 26, 27]:
		facing = -23.0
		incline = -6.0 if cue == 25 else 14.0
	var down := cue in [5, 6, 10, 13, 19, 20, 26, 27, 29, 30]
	return Vector4(facing, incline, -9 if down else -43, 21 if down else -18)


func _conversation(cue: int, u: float, t: float, speaking: bool) -> void:
	var post := cue >= Dialogue.FIRST_CODA
	var mug := 1.0 if post or (cue >= 3 and cue <= 10) else 0.0
	if cue == 2:
		mug = smoothstep(0.12, 0.79, u)
	if cue == 11:
		mug = 1.0 - smoothstep(0.55, 0.99, u)
	var gaze := _gaze(cue)
	if not GamePrefs.reduced_motion:
		var from := _gaze(cue - 1)
		if cue == 2:
			from = Vector4(0, 9, -31, -8)
		if cue == Dialogue.FIRST_CODA:
			from = Vector4(7, 20, -9, 20)
		gaze = from.lerp(gaze, smoothstep(0.02, 0.63, t))
	var study := Vector3(-0.7, 0.11, 0.81) * sin(PI * u) if cue == 22 else STILL
	singer.pose(Song.NEAR if post else Song.SEAT, 90, 1, 7, gaze.x, gaze.y, study, mug, Vector2.ZERO, t,
		false, 0, cue == 22)
	var set_down := smoothstep(0.37, 0.93, u) if cue == 26 else (1.0 if cue == 27 else 0.0)
	eli.pose(Song.ELI, 90, 1, 6, gaze.z, gaze.w, STILL, 1.0 - set_down, Vector2.ZERO, t, speaking)
	_two()
	if cue in [12, 13, 15, 16, 18, 19, 21, 22]:
		_close()
	if cue == 28 or (cue == 19 and u >= 1):
		Lens.aim(_camera, Vector3(0.03, 1.37, 0.25), Vector3(-1.91, 1.13, -0.64), 31)


func _return(cue: int, u: float, t: float, speaking: bool) -> void:
	var tea := u if cue == Dialogue.CLATTER else 1.0
	var rise := smoothstep(0.56, 1.0, tea)
	var follow := smoothstep(0.15, 1, u) if cue == 35 else (1.0 if cue in [36, 37, Dialogue.EXIT] else 0.0)
	var leave := u if cue == Dialogue.EXIT else 0.0
	var walk := smoothstep(0, 0.36, leave)
	var turn := smoothstep(0.22, 0.37, leave)
	var follow_to_door := smoothstep(0.12, 0.40, leave)
	var enter := smoothstep(0.40, 0.58, leave)
	var last := smoothstep(0.57, 0.74, leave)
	var inside := THRESHOLD + Vector3.LEFT * 1.02
	alley.open(smoothstep(0.31, 0.43, leave) - smoothstep(0.74, 0.82, leave))
	singer.visible = leave < 0.74
	eli.visible = leave < 0.58
	var at := Song.NEAR.lerp(LEAVE_BENCH, rise)
	at = at.lerp(HOLD_DOOR, walk).lerp(inside, last)
	var facing := 90 + rise * 53 + 44 * smoothstep(0, 0.09, leave) + 142 * turn - last * 44
	singer.pose(at, facing, 1 - rise, 6, 23 - walk * 28, 12 + 17 * follow, STILL, 1,
		Baker.walk(walk, 4) + Baker.walk(last, 2), t)
	if leave > 0.24 and leave < 0.63:
		singer.hold_door(alley.door, smoothstep(0.24, 0.34, leave) - smoothstep(0.55, 0.63, leave))
	at = Song.ELI.lerp(NEXT_BATCH, follow).lerp(OUTSIDE, follow_to_door).lerp(inside, enter)
	var sip := smoothstep(0.01, 0.24, tea) - smoothstep(0.31, 0.58, tea)
	facing = 90 - 109 * follow - 137 * smoothstep(0, 0.16, leave) + 66 * smoothstep(0.32, 0.44, leave)
	eli.pose(at, facing, 1 - follow, 6, -28 + 54 * follow - 26 * walk, -19, STILL, 1,
		Baker.walk(follow_to_door, 2) + Baker.walk(enter, 3), t, speaking, sip)
