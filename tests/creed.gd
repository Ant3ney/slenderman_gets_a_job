extends Node

const Scene := preload("res://scenes/gameplay/creed.tscn")
const Sequence := preload("res://scripts/gameplay/creed/performance.gd")
const Sheet := preload("res://scripts/gameplay/creed/cue_sheet.gd")
const Timeline := preload("res://scripts/gameplay/creed/timeline.gd")
const LYRICS := "f2e35ebf2ec5a0e6c27965b822f6500fe319d0d199bce93ec35e4f1265fa0df9"
const MASTER := "964693ae8be1f89b5242624c6d80b964b7b2c74dc4a97d67f85e6efc4ea1ae3d"
var _failed := 0
var _destination := &""


func _ready() -> void:
	_expect(FileAccess.get_sha256("res://assets/audio/music/creed.mp3") == MASTER, "Full master")
	_expect(Sheet.LINES.size() == 192 and "\n".join(Sheet.LINES).sha256_text() == LYRICS, "Both librettos")
	_expect(preload("res://scripts/core/game.gd").NEXT_SHIFT.get(&"night") == &"creed", "Shift order")
	var original := GamePrefs.physical_key(0)
	var dirty := GamePrefs._changed
	var key: int = KEY_Z
	while key in GamePrefs._keys:
		key -= 1
	_expect(GamePrefs.rebind(0, key).is_empty(), "Remap the low accent")
	_story()
	_charts()
	_expect(GamePrefs.rebind(0, original).is_empty(), "Restore the low accent")
	if not dirty:
		GamePrefs._save_timer.stop()
		GamePrefs._changed = false
	_practice()
	await get_tree().create_timer(0.8).timeout
	print("Freddy's Creed: %d failure(s)." % _failed)
	get_tree().quit(int(_failed > 0))


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failed += 1
		push_error(message)


func _game(level := RhythmDifficulty.Level.NORMAL, section := -1, speed := 1.0) -> RhythmGameController:
	var game := Scene.instantiate() as RhythmGameController
	game.chart_path = RhythmDifficulty.CREED_CHARTS[level]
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
	_expect(seq._cue == 0 and seq._room.playing and not game._started, "Quiet opening")
	for q in range(1, 6):
		seq._next()
		_expect(seq._voice.playing and seq._line.text == Sequence.Dialogue.LINES[q][1], "Spoken line %d" % q)
		game.pause_gameplay()
		seq._next()
		_expect(seq._cue == q and seq._voice.stream_paused, "Pause speech")
		game.resume_gameplay()
	seq._next()
	_expect(seq._waiting and seq._action.visible and not game._started, "Ready before music")
	for lane in 4:
		_expect(GamePrefs.active_lane_label(lane) in seq._action.text, "Display active binding")
	seq._process(2.4)
	_expect(game._started and not seq._room.playing and not seq._voice.playing, "Start after dialogue")
	_expect(not game.allow_collapse and game._horror == null, "No collapse")
	_expect(absf(game._clock.duration() - Sheet.DURATION) < 0.03, "Full recording")
	_expect(game._highway.solid_backing and game._highway._renderer.travel_rate == 1.5, "Lane presentation")
	seq.sync(Sheet.TIMES[0])
	seq._cc.button_pressed = false
	_expect(not seq._words.visible, "Hide lyrics")
	var key := InputEventKey.new()
	key.keycode = KEY_C
	key.pressed = true
	seq._unhandled_input(key)
	_expect(seq._words.visible, "Show lyrics with C")
	_shots(seq)
	game._seek_debug(368.0 - game._clock.sample())
	_expect(not game._rhythm_visible and not game._song_ended, "Wait for final laugh")
	game._seek_debug(190.0 - game._clock.sample())
	_expect(game._rhythm_visible and seq._lyric.text == "Hush now", "Seek to reprise")
	game.restart_gameplay()
	_expect(not game._started and seq._cue == 0 and game._score.judged_notes() == 0, "Restart at entrance")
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
			var verse := floori(i / 6.0) + 1
			seq.sync(Sheet.TIMES[i] + 0.012)
			_expect(seq._words.visible and seq._lyric.text == Sheet.LINES[i], "Line %d" % i)
			_expect(stage.timeline.verse == verse and seq._singer.text == Sheet.singer(i), "Cast %d" % i)
			var singer := cast.clown_face() if verse in Sheet.CHORUS else cast.bear_face()
			_expect(stage.camera.is_position_in_frustum(singer), "Frame singer %d" % i)
			if i in [95, 191]:
				seq.sync(Sheet.ENDS[i] - 0.02)
				_expect(seq._words.visible and cast.troupe.size() == 13, "Sustain final company")
				for actor in [cast.freddy, cast.clown, cast.troupe[1], cast.troupe[2], cast.troupe[3]]:
					_expect(stage.camera.is_position_in_frustum(actor.head.global_position), "Final rank")
		seq.sync(185.0)
		_expect(stage.timeline.verse == Timeline.INTERLUDE and not seq._words.visible, "First laugh")
		seq.sync(167.3)
		_expect(stage.town._rays.visible != reduced, "Flare respects reduced effects")
		var camera := stage.camera.transform
		var pose := cast.freddy.head.global_transform
		seq.sync(12.0)
		_expect(not stage.town._rays.visible and not stage.town._fragments.visible, "Reset street")
		seq.sync(167.3)
		_expect(stage.camera.transform.is_equal_approx(camera), "Restore camera after seek")
		_expect(cast.freddy.head.global_transform.is_equal_approx(pose), "Restore choreography after seek")
	GamePrefs.reduced_motion = motion
	GamePrefs.reduced_effects = effects


func _charts() -> void:
	var previous := 0
	var offset := GamePrefs.input_offset_ms
	GamePrefs.input_offset_ms = 71
	for level in RhythmDifficulty.LEVELS:
		var game := _game(level)
		var chart := game._chart
		var seq := game._sequence as Sequence
		_expect(chart != null, "Load " + game.chart_path)
		if not chart:
			game.stop_gameplay()
			game.free()
			continue
		_expect(chart.size() > previous and chart.longest_hold == 0, "Increasing tap counts")
		previous = chart.size()
		_expect(chart.markers == PackedFloat64Array(Sheet.BEATS), "Shared beat grid")
		_expect(is_equal_approx(game._judge.good_window, 0.17 if level < 2 else 0.11), "Windows")
		for i in Sheet.TIMES.size():
			var start := chart.times.bsearch(Sheet.TIMES[i])
			_expect(start < chart.size() and chart.times[start] < Sheet.ENDS[i], "Press during line %d" % i)
		_expect(chart.times[0] == Sheet.TIMES[0] and chart.times[-1] == 366.0, "First and last attacks")
		_expect(349.68 in chart.times, "Last sustained word")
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
			_expect(not game.lost and seq._cue == 7 and _destination == &"", "Same coda")
			seq._next()
			_expect(seq._voice.playing and seq._speaker.text == "Monster", "Question")
			seq._next()
			_expect(seq._voice.playing and seq._line.text == "Not us.", "Answer")
			seq._next()
			seq._process(5.5)
			_expect(not seq._stage.company.freddy.visible and _destination == &"", "Empty street")
			seq._process(3.1)
			_expect(_destination == &"results", "Results after coda")
			game.restart_gameplay()
		print("%s: %d taps" % [RhythmDifficulty.TITLES[level], chart.size()])
		game.stop_gameplay()
		game.free()
	GamePrefs.input_offset_ms = offset


# Hold the transport at each calibrated attack so simulated touches, button
# presses and keyboard events all exercise the normal controller input path.
func _play(game: RhythmGameController) -> void:
	game._clock.pause()
	var chart := game._chart
	var first := 0
	while first < chart.size():
		var at := chart.times[first]
		var after := chart.times.bsearch(at, false)
		game._clock.seek(at + GamePrefs.input_offset_ms * 0.001)
		for down in [true, false]:
			for i in range(first, after):
				var lane := chart.lanes[i]
				match first % 3:
					0:
						var touch := InputEventScreenTouch.new()
						touch.index = lane
						touch.position = NoteRenderer.project(NoteRenderer.lane_x(lane), 0.0)
						touch.pressed = down
						game._input(touch)
					1:
						var pad := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane], 0)
						pad.pressed = down
						game._input(pad)
					2:
						var key := InputEventKey.new()
						key.physical_keycode = GamePrefs.physical_key(lane)
						key.pressed = down
						game._input(key)
		first = after


func _practice() -> void:
	for section in Timeline.SECTIONS.size():
		var rate: float = [0.75, 0.9, 1.0][section % 3]
		var game := _game(RhythmDifficulty.Level.NORMAL, section, rate)
		var seq := game._sequence as Sequence
		var entrance := Timeline.entrance(section)
		var first := game._chart.times.bsearch(entrance)
		_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Practice notes")
		_expect(seq._lesson.visible == (section > 0) and not seq._words.visible, "Count in")
		game.pause_gameplay()
		_expect(not game._transport.is_playing(), "Pause")
		if section > 0:
			game._seek_debug(15.0)
			game._seek_debug(-30.0)
			_expect(is_equal_approx(game._clock.sample(), entrance - 3), "Keep the count in on rewind")
			_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Skip earlier notes on rewind")
		game.resume_gameplay()
		game.restart_gameplay()
		_expect(game._transport.start_offset == maxf(0, entrance - 3), "Practice pickup")
		_expect(is_equal_approx(game._judge.good_window, 0.11 * rate), "Practice speed")
		game._transport.stop()
		game._song_finished()
		_expect(_destination == &"results" and game.result.misses == game._chart.size() - first, "Practice results")
		game.stop_gameplay()
		game.free()
