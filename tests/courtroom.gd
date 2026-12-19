extends Node

const Scene := preload("res://scenes/gameplay/courtroom.tscn")
const Sequence := preload("res://scripts/gameplay/courtroom/performance.gd")
const Sheet := preload("res://scripts/gameplay/courtroom/courtroom_vocal_map.gd")
const Dialogue := preload("res://scripts/gameplay/courtroom/dialogue.gd")
const MASTER := "ab929ad61db8cb11d6691ae1bcdfa0a0161b9dd5320af68c043c145b6fd07c8c"
var _failed := 0
var _destination := &""


func _ready() -> void:
	_expect(FileAccess.get_sha256("res://assets/audio/music/courtroom_01.mp3") == MASTER, "Uncut master")
	_expect(preload("res://scripts/core/game.gd").NEXT_SHIFT.get(&"march") == &"courtroom", "Shift order")
	_expect(Sheet.IDS.size() == 97 and "J2.00" in Sheet.IDS, "Include the reprise pickup")
	_story()
	_charts()
	_practice()
	await get_tree().create_timer(0.5).timeout
	print("The Trial of Slenderman: %d failure(s)." % _failed)
	get_tree().quit(int(_failed > 0))


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failed += 1
		push_error(message)


func _game(level := RhythmDifficulty.Level.NORMAL, section := -1, speed := 1.0) -> RhythmGameController:
	var game := Scene.instantiate() as RhythmGameController
	game.chart_path = RhythmDifficulty.COURTROOM_CHARTS[level]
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
	_expect(seq._cue == 0 and seq._room.playing and not game._started, "Start at the bench")
	for q in Dialogue.DURATIONS.size():
		_expect(seq._cue == q and seq._subtitle.visible == Dialogue.LINES.has(q), "Opening cue %d" % q)
		if Dialogue.LINES.has(q):
			_expect(seq._voice.playing and seq._line.text == Dialogue.LINES[q][1], "Speech %d" % q)
			_expect(seq._voice.stream.get_length() <= Dialogue.DURATIONS[q], "Uncut line %d" % q)
		_expect(seq._stage._present.visible == (q >= Dialogue.COURT), "Court entrance")
		game.pause_gameplay()
		seq._next()
		_expect(not game._started and seq._cue == q, "Pause freezes the introduction")
		game.resume_gameplay()
		seq._next()
	_expect(game._started and not seq._room.playing and not seq._voice.playing, "Clean start")
	_expect(not game.allow_collapse and game._horror == null, "No collapse")
	_expect(absf(game._clock.duration() - Sheet.DURATION) < 0.05, "Full recording")
	_expect(game._highway.solid_backing and game._highway.visible, "Readable lanes")
	seq.sync(Sheet.TIMES[0])
	seq._cc.button_pressed = false
	_expect(not seq._words.visible, "Hide lyrics")
	var key := InputEventKey.new()
	key.keycode = KEY_C
	key.pressed = true
	seq._unhandled_input(key)
	_expect(seq._words.visible, "Show lyrics")
	_shots(seq)
	game._seek_debug(Sheet.ACTS[5] + 0.3 - game._clock.sample())
	_expect(_destination == &"" and not game._song_ended, "Wait for the orchestral tail")
	game._seek_debug(Sheet.ACTS[1] - 0.02 - game._clock.sample())
	seq.sync(Sheet.ACTS[1])
	_expect(seq._effect.stream == Sequence.DOORS and seq._effect.playing, "Military entrance")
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
	var motion := GamePrefs.reduced_motion
	var effects := GamePrefs.reduced_effects
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		GamePrefs.reduced_effects = reduced
		for i in Sheet.TIMES.size():
			var id: String = Sheet.IDS[i]
			seq.sync(lerpf(Sheet.TIMES[i], Sheet.ENDS[i], 0.4))
			_expect(seq._words.visible and seq._lyric.text == Sheet.LINES[i], id + " caption")
			_expect(seq._singer.text == Sheet.singer(i), id + " singer")
			_expect(stage.timeline.cue.id == id, id + " staging")
			_expect(stage._past.visible or stage._present.visible, id + " camera")
		for id in ["M.03", "B.02A", "B.03C", "F.05F"]:
			var t: float = Sheet.TIMES[Sheet.IDS.find(id)] + 0.2
			seq.sync(t)
			var camera := stage.court.camera.transform
			var composite: bool = id in ["M.03", "B.02A"]
			_expect(stage._past.visible == (composite or id == "B.03C"), id + " memory")
			_expect(stage._present.visible == (id != "B.03C"), id + " court")
			seq.sync(Sheet.DURATION)
			_expect(stage.timeline.cue.id == "O" and not seq._words.visible, "Last shot")
			seq.sync(t)
			if stage._present.visible:
				_expect(camera.is_equal_approx(stage.court.camera.transform), id + " after seek")
	GamePrefs.reduced_motion = motion
	GamePrefs.reduced_effects = effects


func _charts() -> void:
	var original := GamePrefs.physical_key(0)
	var dirty := GamePrefs._changed
	var key: int = KEY_Z
	while key in GamePrefs._keys:
		key -= 1
	_expect(GamePrefs.rebind(0, key).is_empty(), "Remap Press")
	var offset := GamePrefs.input_offset_ms
	GamePrefs.input_offset_ms = 71
	var previous := [0, 0, 0, 0, 0]
	for level in RhythmDifficulty.COURTROOM_CHARTS:
		var game := _game(level)
		var chart := game._chart
		var seq := game._sequence as Sequence
		_expect(chart != null, "Load " + game.chart_path)
		if not chart:
			game.stop_gameplay()
			game.free()
			continue
		_expect(chart.markers == PackedFloat64Array(Sheet.BEATS), "Shared beat grid")
		_expect(is_equal_approx(game._judge.good_window, 0.17 if level < 2 else 0.11), "Windows")
		_expect((chart.longest_hold > 0) == (level >= 2), "Sustain difficulty")
		for i in Sheet.TIMES.size():
			var start := chart.times.bsearch(Sheet.TIMES[i])
			_expect(start < chart.size() and chart.times[start] < Sheet.ENDS[i], "Play " + Sheet.IDS[i])
		for act in 5:
			var count := chart.times.bsearch(Sheet.ACTS[act + 1]) - chart.times.bsearch(Sheet.ACTS[act])
			_expect(count > previous[act] * 1.25, "Distinct density for act %d" % act)
			previous[act] = count
		_expect(chart.ends[-1] + game._judge.good_window < Sheet.DURATION, "Last judgment window")
		for run in ["perfect", "missed", "mixed"]:
			_destination = &""
			seq._skip_scene()
			if run != "missed":
				_play(game, run == "mixed")
			else:
				game._judge.advance(Sheet.DURATION)
			game._transport.stop()
			game._song_finished()
			_expect(game.result.judged_notes() == chart.size(), "Settle every note exactly once")
			if run == "mixed":
				_expect(game.result.misses > 0 and game.result.perfect > 0, "Mixed judgments")
			else:
				_expect(game.result.perfect == (chart.size() if run == "perfect" else 0), "Perfect count")
				_expect(game.result.misses == (chart.size() if run == "missed" else 0), "Miss count")
			_expect(not game.lost and _destination == &"results" and seq._stage.timeline.cue.id == "O",
				"Same ending for every score")
			game.restart_gameplay()
		print("%s: %d notes across %s and the tail" % [RhythmDifficulty.TITLES[level], chart.size(), previous])
		game.stop_gameplay()
		game.free()
	GamePrefs.input_offset_ms = offset
	_expect(GamePrefs.rebind(0, original).is_empty(), "Restore key")
	if not dirty:
		GamePrefs._save_timer.stop()
		GamePrefs._changed = false


func _play(game: RhythmGameController, mixed: bool) -> void:
	game._clock.pause()
	var chart := game._chart
	var events: Array[Array] = []
	var rng := RandomNumberGenerator.new()
	rng.seed = 861
	for i in chart.size():
		if mixed and rng.randf() < 0.43:
			continue
		events.append([chart.times[i], i, true])
		events.append([maxf(chart.ends[i], chart.times[i] + 0.03), i, false])
	events.sort_custom(func(a: Array, b: Array) -> bool: return a[0] < b[0])
	var last_frame := -1.0
	for event in events:
		var i: int = event[1]
		var lane := chart.lanes[i]
		game._clock.seek(event[0] + GamePrefs.input_offset_ms * 0.001)
		if event[0] > last_frame + 0.35:
			last_frame = event[0]
			game._process(0.0)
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
	for section in 5:
		var rate: float = [0.75, 0.9, 1.0][section % 3]
		var game := _game(RhythmDifficulty.Level.NORMAL, section, rate)
		var seq := game._sequence as Sequence
		var entrance: float = Sheet.ACTS[section]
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
		game.restart_gameplay()
		_expect(game._accepting_notes() and game._transport.start_offset == maxf(0, entrance - 3), "Restart pickup")
		_expect(is_equal_approx(game._judge.good_window, 0.11 * rate), "Practice speed")
		game._transport.stop()
		game._song_finished()
		_expect(_destination == &"results" and game.result.misses == game._chart.size() - first, "Practice results")
		game.stop_gameplay()
		game.free()
