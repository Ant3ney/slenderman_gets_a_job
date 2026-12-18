extends Node

const Scene := preload("res://scenes/gameplay/march.tscn")
const Sequence := preload("res://scripts/gameplay/march/performance.gd")
const Sheet := preload("res://scripts/gameplay/march/military_vocal_map.gd")
const Timeline := preload("res://scripts/gameplay/march/timeline.gd")
const LYRICS := "fd560e0e354b71f6aabec6c67ff5be1effdcfe7836c0d0443b653a2da0ade14a"
const MASTER := "eda1e4d58829fe0d973e3991979647752601d4a6c61b9381afae2f9da13afb33"
var _failed := 0
var _destination := &""


func _ready() -> void:
	_expect(FileAccess.get_sha256("res://assets/audio/music/march.mp3") == MASTER, "Uncut master")
	_expect(Sheet.LINES.size() == 104 and "\n".join(Sheet.LINES).sha256_text() == LYRICS, "Call and response order")
	_expect(preload("res://scripts/core/game.gd").NEXT_SHIFT.get(&"creed") == &"march", "Shift order")
	_story()
	_charts()
	_practice()
	await get_tree().create_timer(0.7).timeout
	print("We March Until It's Done: %d failure(s)." % _failed)
	get_tree().quit(int(_failed > 0))


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failed += 1
		push_error(message)


func _game(level := RhythmDifficulty.Level.NORMAL, section := -1, speed := 1.0) -> RhythmGameController:
	var game := Scene.instantiate() as RhythmGameController
	game.chart_path = RhythmDifficulty.MARCH_CHARTS[level]
	game.practice = section >= 0
	game.practice_movement = maxi(0, section)
	game.playback_rate = speed
	_destination = &""
	game.requested.connect(func(dest: StringName) -> void: _destination = dest)
	add_child(game)
	game.reveal_finished()
	return game


func _story() -> void:
	var game := _game()
	var seq := game._sequence as Sequence
	_expect(seq._cue == 0 and seq._room.playing and not game._started, "Start in the ruined street")
	for q in range(1, 13):
		seq._next()
		_expect(seq._voice.playing and seq._line.text == Sequence.Dialogue.LINES[q][1], "Speech %d" % q)
		game.pause_gameplay()
		seq._next()
		_expect(not game._started and seq._cue == q and seq._voice.stream_paused, "Pause speech")
		game.resume_gameplay()
	seq._next()
	_expect(game._started and not seq._room.playing and not seq._voice.playing, "Start after the ranks")
	_expect(not game.allow_collapse and game._horror == null, "No collapse")
	_expect(absf(game._clock.duration() - Sheet.DURATION) < 0.03, "Full recording")
	_expect(game._highway.solid_backing, "Opaque highway")
	seq.sync(Sheet.TIMES[0])
	seq._cc.button_pressed = false
	_expect(not seq._words.visible, "Hide lyrics")
	var key := InputEventKey.new()
	key.keycode = KEY_C
	key.pressed = true
	seq._unhandled_input(key)
	_expect(seq._words.visible, "Show lyrics")
	_shots(seq)
	game._seek_debug(281.91 - game._clock.sample())
	_expect(not game._rhythm_visible and not game._song_ended, "Music tail after last drum")
	game._seek_debug(170.0 - game._clock.sample())
	_expect(game._rhythm_visible and seq._stage.timeline.cue.exchange == 29, "Seek to lift")
	game.pause_gameplay()
	var at := game._clock.sample()
	game.resume_gameplay()
	game._process(2.2)
	_expect(not game._accepting_notes() and game._clock.sample() == at, "Count in with clock held")
	game._process(0.81)
	_expect(game._accepting_notes(), "Resume scoring")
	game.restart_gameplay()
	_expect(not game._started and seq._cue == 0 and game._score.judged_notes() == 0, "Opening restored")
	game.stop_gameplay()
	game.free()


func _shots(seq: Sequence) -> void:
	var stage := seq._stage
	var cast := stage.company
	var motion := GamePrefs.reduced_motion
	var effects := GamePrefs.reduced_effects
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		GamePrefs.reduced_effects = reduced
		for i in Sheet.TIMES.size():
			seq.sync(Sheet.TIMES[i] + 0.71)
			var c := stage.timeline.cue
			var id: String = Sheet.IDS[i]
			_expect(seq._words.visible and seq._lyric.text == Sheet.LINES[i], id + " lyrics")
			_expect(c.exchange == 1 + floori(i / 2.0), id + " blocking")
			_expect(seq._singer.text == ("Officer" if i % 2 == 0 else "Ranks"), id + " singer")
			_expect(c.officer == 0.0 if i % 2 else c.ranks == 0.0, id + " silent partner")
			_expect(stage.camera.position.z > c.z and stage.camera.is_position_in_frustum(cast.face()), id + " officer")
			if i % 2 == 1:
				_expect(stage.camera.is_position_in_frustum(cast.sergeant_face()), id + " sergeant")
				if c.exchange in [9, 37, 48, 52]:
					_expect(stage.camera.is_position_in_frustum(cast.flag_center()), id + " flag")
		seq.sync(170.0)
		var camera := stage.camera.transform
		var pose := cast.officer.head.global_transform
		seq.sync(240.0)
		seq.sync(170.0)
		_expect(stage.camera.transform.is_equal_approx(camera), "Camera after seek")
		_expect(cast.officer.head.global_transform.is_equal_approx(pose), "Pose after seek")
		seq.sync(277.25)
		_expect(seq._words.visible and seq._lyric.text == Sheet.LINES[-1], "Sustain final shout")
	GamePrefs.reduced_motion = motion
	GamePrefs.reduced_effects = effects


func _charts() -> void:
	var original := GamePrefs.physical_key(0)
	var dirty := GamePrefs._changed
	var key: int = KEY_Z
	while key in GamePrefs._keys:
		key -= 1
	_expect(GamePrefs.rebind(0, key).is_empty(), "Remap step")
	var offset := GamePrefs.input_offset_ms
	GamePrefs.input_offset_ms = 71
	var previous := 0
	for level in RhythmDifficulty.LEVELS:
		var game := _game(level)
		var chart := game._chart
		var seq := game._sequence as Sequence
		_expect(chart != null, "Load " + game.chart_path)
		if not chart:
			game.stop_gameplay()
			game.free()
			continue
		_expect(chart.size() > previous, "Increasing difficulty")
		previous = chart.size()
		_expect(chart.markers == PackedFloat64Array(Sheet.BEATS), "Shared beat grid")
		_expect(is_equal_approx(game._judge.good_window, 0.17 if level < 2 else 0.11), "Windows")
		_expect((chart.longest_hold > 0) == (level >= 2), "Sustain difficulty")
		for i in Sheet.TIMES.size():
			var start := chart.times.bsearch(Sheet.TIMES[i])
			_expect(start < chart.size() and chart.times[start] < Sheet.ENDS[i], "Press during " + Sheet.IDS[i])
		_expect(276.685 in chart.times and chart.times[-1] == 280.88, "Last shout and last drum")
		for perfect in [true, false]:
			_destination = &""
			seq._skip_scene()
			if perfect:
				_play(game)
			else:
				game._judge.advance(Sheet.DURATION)
			game._transport.stop()
			game._song_finished()
			_expect(game.result.judged_notes() == chart.size(), "One judgment per note")
			_expect(game.result.perfect == (chart.size() if perfect else 0), "All perfect")
			_expect(game.result.misses == (0 if perfect else chart.size()), "All misses")
			_expect(not game.lost and seq._cue == 13 and _destination == &"", "Same coda")
			for q in range(14, 23):
				seq._next()
				_expect(seq._voice.playing and seq._cue == q, "Dawn dialogue")
			seq._next()
			seq._process(8.9)
			_expect(_destination == &"", "Wait for departure")
			seq._process(0.2)
			_expect(_destination == &"results", "Timing after departure")
			game.restart_gameplay()
		print("%s: %d notes" % [RhythmDifficulty.TITLES[level], chart.size()])
		game.stop_gameplay()
		game.free()
	GamePrefs.input_offset_ms = offset
	_expect(GamePrefs.rebind(0, original).is_empty(), "Restore key")
	if not dirty:
		GamePrefs._save_timer.stop()
		GamePrefs._changed = false


func _play(game: RhythmGameController) -> void:
	game._clock.pause()
	var chart := game._chart
	var events: Array[Array] = []
	for i in chart.size():
		events.append([chart.times[i], i, true])
		events.append([maxf(chart.ends[i], chart.times[i] + 0.03), i, false])
	events.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	for event in events:
		var i: int = event[1]
		var lane := chart.lanes[i]
		game._clock.seek(event[0] + GamePrefs.input_offset_ms * 0.001)
		match i % 3:
			0:
				var touch := InputEventScreenTouch.new()
				touch.index = lane
				touch.position = NoteRenderer.project(NoteRenderer.lane_x(lane), 0.0)
				touch.pressed = event[2]
				game._input(touch)
			1:
				var pad := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane], 0)
				pad.pressed = event[2]
				game._input(pad)
			2:
				var key := InputEventKey.new()
				key.physical_keycode = GamePrefs.physical_key(lane)
				key.pressed = event[2]
				game._input(key)


func _practice() -> void:
	for section in Timeline.CYCLES.size():
		var rate: float = [0.75, 0.9, 1.0][section % 3]
		var game := _game(RhythmDifficulty.Level.NORMAL, section, rate)
		var seq := game._sequence as Sequence
		var entrance := Timeline.entrance(section)
		var first := game._chart.times.bsearch(entrance)
		_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Skip earlier notes")
		_expect(game._hud._feedback.visible == (section > 0) and not seq._words.visible, "Count in")
		game.pause_gameplay()
		game._seek_debug(15.0)
		game._seek_debug(-30.0)
		_expect(is_equal_approx(game._clock.sample(), maxf(0, entrance - 3)), "Keep practice pickup")
		game.resume_gameplay()
		if section > 0:
			game._process(0.05)
			_expect(game._resume_in == 0.0 and not seq._lesson.visible, "Single practice count after pause")
			_expect(game._hud._feedback.text == "3" and game._hud._feedback.visible, "Pickup countdown")
		game.restart_gameplay()
		_expect(game._accepting_notes() and game._transport.start_offset == maxf(0, entrance - 3), "Restart pickup")
		_expect(is_equal_approx(game._judge.good_window, 0.11 * rate), "Practice speed")
		game._transport.stop()
		game._song_finished()
		_expect(_destination == &"results" and game.result.misses == game._chart.size() - first, "Practice results")
		game.stop_gameplay()
		game.free()
