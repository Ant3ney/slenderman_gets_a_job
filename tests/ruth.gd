extends Node

const Scene := preload("res://scenes/gameplay/ruth.tscn")
const Sequence := preload("res://scripts/gameplay/ruth/performance.gd")
const Router := preload("res://scripts/core/game.gd")
const Score := Sequence.Score
const Audio := Sequence.Audio
const MASTER := "88f2b0a074f8c78950aaa1048e49568b9c970ccbed2d17ebdd1c6d6cf354965c"

var _failed := 0
var _destination := &""


func _ready() -> void:
	_expect(FileAccess.get_sha256("res://assets/audio/music/ruth.mp3") == MASTER, "Uncut recording")
	_expect(Router.NEXT_SHIFT.get(&"truth") == &"ruth", "Follow the trial")
	_expect(Router.SCREENS.get(&"ruth") == Scene, "Direct selection")
	_expect(Score.LINES.size() == 30 and Score.CODA.size() == 6, "Full number")
	var opening := 0.0
	for duration: float in Audio.PRE_TIMES:
		opening += duration
	_expect(opening >= 60 and Audio.ROOM.get_length() >= opening + 2.9, "A minute in the bakery before the pickup")
	var motion := GamePrefs.reduced_motion
	var effects := GamePrefs.reduced_effects
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		GamePrefs.reduced_effects = reduced
		_staging()
	GamePrefs.reduced_motion = motion
	GamePrefs.reduced_effects = effects
	_play_charts()
	_practice()
	await get_tree().create_timer(0.7).timeout
	print("We Shall Rise With Each New Dawn: %d failure(s)." % _failed)
	get_tree().quit(int(_failed > 0))


func _expect(ok: bool, label: String) -> void:
	if not ok:
		_failed += 1
		push_error(label)


func _game(level: RhythmDifficulty.Level, section := -1, speed := 1.0) -> RhythmGameController:
	var game := Scene.instantiate() as RhythmGameController
	game.chart_path = RhythmDifficulty.RUTH_CHARTS[level]
	game.practice = section >= 0
	game.practice_movement = maxi(0, section)
	game.playback_rate = speed
	_destination = &""
	game.requested.connect(func(dest: StringName) -> void: _destination = dest)
	add_child(game)
	game.reveal_finished()
	return game


func _staging() -> void:
	var game := _game(RhythmDifficulty.Level.NORMAL)
	var seq := game._sequence as Sequence
	var shop := seq._stage.shop
	var audience := seq._stage.audience
	var baker := shop.actor("slender")
	_expect(not game._started and seq._room.playing, "Start with only the bakery")
	for i in Audio.PRE_TIMES.size():
		_expect(seq._cue == i and not game._accepting_notes(), "Opening order")
		if Audio.PRE.has(i):
			_expect(seq._line.text == Audio.PRE[i][1] and seq._voice.playing, "Spoken opening %d" % i)
			game.pause_gameplay()
			seq._skip_scene()
			_expect(seq._voice.stream_paused and seq._room.stream_paused and i == seq._cue, "Pause dialogue")
			game.resume_gameplay()
		if i == 2:
			seq._process(7.0)
			_expect(seq._cue == 2 and not seq._subtitle.visible and not game._started, "No reply to the joke")
			seq._process(6.0)
			_expect(seq._cue == 2 and not shop.actor("ruth")._smile.visible, "Ruth lets the smile go")
		seq._next()
	_expect(game._started and game._highway.modulate.a == 1, "Visible pickup")
	for i in Score.LINES.size():
		var line: Array = Score.LINES[i]
		seq.sync(lerpf(line[0], line[1], 0.4))
		_expect(seq._words.visible and seq._lyric.text == line[2], "Caption %d" % i)
		_expect(seq._singer.text == ("Ruth" if i < 20 else "Bakery ensemble"), "Singer %d" % i)
		_expect(shop.actor("eli")._mouth.scale.y == 1.0, "Eli stays silent")
		seq.sync(line[1])
		_expect(not seq._words.visible, "Release %d" % i)
	_ensemble(seq)
	seq.sync(250.6)
	var palm := Vector3(0, -0.067, 0)
	_expect(baker.left.to_global(palm).distance_to(audience.residents[0].right.to_global(palm)) < 0.08,
		"Handshake before the lift")
	game.pause_gameplay()
	game._seek_debug(270.0 - game._clock.sample())
	_expect(seq._effect.stream_paused and seq._room.stream_paused, "Seek preserves paused mix")
	_expect(audience.contact == 1 and audience.lift == 1 and baker.position.y > 1.1, "Supported lift")
	var grip := audience.residents[0].left.global_position
	var pose := baker.global_transform
	game._seek_debug(-200.0)
	_expect(audience.contact == 0 and baker.position.y < 0.1 and not seq._effect.playing, "Return to work")
	game._seek_debug(200.0)
	_expect(pose.is_equal_approx(baker.global_transform) and grip.is_equal_approx(
		audience.residents[0].left.global_position), "Restore lift and grip")
	game.resume_gameplay()
	_expect(game._resume_in == 3.0, "Count back in")
	game._process(3.1)
	_expect(not seq._effect.stream_paused, "Applause resumes with playback")
	seq.sync(Score.LAST_CHORD + 2.0)
	_expect(not seq._words.visible and game._highway.visible and game._accepting_notes(), "Playable cadence")
	game.restart_gameplay()
	_expect(not game._started and audience.lift == 0 and seq._cue == 0, "Restart in the cold bakery")
	game.stop_gameplay()
	game.free()


func _ensemble(seq: Sequence) -> void:
	var shop := seq._stage.shop
	var nora := shop.actor("nora")
	var tomas := shop.actor("tomas")
	seq.sync(192.0)
	var start := tomas.position
	_expect(nora.position.x < tomas.position.x, "Tomas steps out to welcome the audience")
	seq.sync(200.0)
	_expect(nora.position.x > tomas.position.x and tomas.position.distance_to(start) > 1.8,
		"After the run, Nora and Tomas have exchanged places")
	var camera := shop.camera.global_transform
	var lamp := shop._rig._lamps[0].global_transform
	var spot := nora.global_transform
	var lanes := seq._highway.get_global_transform()
	seq.sync(201.3)
	_expect(camera.is_equal_approx(shop.camera.global_transform) == GamePrefs.reduced_motion,
		"Handheld camera settles in Reduced motion")
	_expect(lamp.is_equal_approx(shop._rig._lamps[0].global_transform) == GamePrefs.reduced_motion,
		"Moving spots hold in Reduced motion")
	_expect(lanes == seq._highway.get_global_transform(), "Camera movement stays behind the lanes")
	seq.sync(210.0)
	_expect(absf(nora.position.z - tomas.position.z) < 0.1, "The company forms a line")
	seq.sync(218.0)
	_expect(nora.position.x < tomas.position.x, "Return from the cross")
	seq.sync(200.0)
	_expect(camera.is_equal_approx(shop.camera.global_transform)
		and lamp.is_equal_approx(shop._rig._lamps[0].global_transform)
		and spot.is_equal_approx(nora.global_transform), "Seek restores the camera, beams and dancers")


func _play_charts() -> void:
	var original := GamePrefs.physical_key(0)
	var dirty := GamePrefs._changed
	var key: int = KEY_Z
	while key in GamePrefs._keys:
		key -= 1
	_expect(GamePrefs.rebind(0, key).is_empty(), "Rebind Press")
	var offset := GamePrefs.input_offset_ms
	GamePrefs.input_offset_ms = 71
	for level in RhythmDifficulty.RUTH_CHARTS:
		var game := _game(level)
		_expect(game._chart != null, game.chart_path)
		if game._chart:
			_coverage(game)
			for run in ["perfect", "missed"]:
				_play(game, run)
		game.stop_gameplay()
		game.free()
	GamePrefs.input_offset_ms = offset
	_expect(GamePrefs.rebind(0, original).is_empty(), "Restore Press")
	if not dirty:
		GamePrefs._save_timer.stop()
		GamePrefs._changed = false


func _coverage(game: RhythmGameController) -> void:
	var chart := game._chart
	_expect(chart.markers == PackedFloat64Array(Score.BEATS), "Beat map")
	_expect(chart.times[0] < Score.LINES[0][0], "Instrumental pickup")
	for line: Array in Score.LINES:
		_expect(chart.times.has(line[0]), "Sung entrance %s" % line[2])
	for at: float in Score.CODA:
		_expect(chart.times.has(at), "Orchestral cue %s" % at)
	_expect(chart.times[-1] == Score.LAST_CHORD, "Last chord")
	_expect(chart.ends[-1] + game._judge.good_window < Score.DURATION, "Final scoring window")


func _play(game: RhythmGameController, run: String) -> void:
	_destination = &""
	var seq := game._sequence as Sequence
	var chart := game._chart
	seq._skip_scene()
	game._clock.pause()
	if run == "perfect":
		var events: Array[Array] = []
		for i in chart.size():
			events.append([chart.times[i], i, true])
			events.append([maxf(chart.ends[i], chart.times[i] + 0.04), i, false])
		events.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
		for event in events:
			game._clock.seek(event[0] + GamePrefs.input_offset_ms * 0.001)
			var note: int = event[1]
			_send(game, chart.lanes[note], note % 3, event[2])
	game._transport.stop()
	game._song_finished()
	var hits := chart.size() if run == "perfect" else 0
	_expect(game.result.perfect == hits and game.result.misses == chart.size() - hits, run + " judgments")
	_expect(not game.lost and _destination == &"" and seq._phase == Sequence.Phase.CODA, run + " aftermath")
	_expect(not game._accepting_notes() and not game._highway.visible, "Unscored closing scene")
	for i in Audio.OUT_TIMES.size():
		_expect(seq._cue == i, "Closing order")
		if Audio.OUT.has(i):
			_expect(seq._line.text == Audio.OUT[i][1] and seq._voice.playing, "Same closing line %d" % i)
			_expect(seq._stage.audience.lift == 0, "Back on the ground before the order")
		seq._next()
	_expect(_destination == &"results", run + " results")
	game.restart_gameplay()


func _send(game: RhythmGameController, lane: int, source: int, pressed: bool) -> void:
	match source:
		0:
			var touch := InputEventScreenTouch.new()
			touch.index = lane
			touch.position = NoteRenderer.project(NoteRenderer.lane_x(lane), 0.0)
			touch.pressed = pressed
			game._input(touch)
		1:
			var pad := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane], 0)
			pad.pressed = pressed
			game._input(pad)
		2:
			var key := InputEventKey.new()
			key.physical_keycode = GamePrefs.physical_key(lane)
			key.pressed = pressed
			game._input(key)


func _practice() -> void:
	for section in Sequence.STARTS.size():
		var rate: float = [0.75, 0.9, 1.0][section % 3]
		var game := _game(RhythmDifficulty.Level.NORMAL, section, rate)
		var seq := game._sequence as Sequence
		var start: float = Sequence.STARTS[section]
		var first := game._chart.times.bsearch(start)
		_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Skip earlier notes")
		_expect(game._started and not seq._words.visible, "Rehearsal pickup")
		game.pause_gameplay()
		game._seek_debug(15.0)
		game._seek_debug(-30.0)
		_expect(game._clock.sample() == maxf(0, start - 3), "Practice seek limit")
		game.resume_gameplay()
		if section > 0:
			game._process(0.05)
			_expect(game._resume_in == 0.0, "Only one practice count")
		game.restart_gameplay()
		_expect(game._accepting_notes() and game._transport.start_offset == maxf(0, start - 3), "Restart pickup")
		_expect(is_equal_approx(game._judge.good_window, 0.11 * rate), "Practice speed")
		game._transport.stop()
		game._song_finished()
		_expect(_destination == &"results" and game.result.misses == game._chart.size() - first, "Practice results")
		game.stop_gameplay()
		game.free()
