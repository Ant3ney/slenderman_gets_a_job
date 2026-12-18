extends Node

const Scene := preload("res://scenes/gameplay/night.tscn")
const Sequence := preload("res://scripts/gameplay/night/performance.gd")
const Sheet := preload("res://scripts/gameplay/night/cue_sheet.gd")
const LYRICS := "cc335a7a89f7ae690bb551c3d0120631c2a063c4b3878e5541af78f20cddac6f"

var _failed := 0
var _destination := &""


func _ready() -> void:
	_opening()
	_charts()
	_practice()
	# Allow the mixer to release stopped MP3 streams before engine shutdown.
	await get_tree().create_timer(0.7).timeout
	print("Let the Night Unfold: %d failure(s)." % _failed)
	get_tree().quit(int(_failed > 0))


func _expect(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failed += 1


func _walk_key(seq: Sequence) -> void:
	var old := GamePrefs.physical_key(2)
	var dirty := GamePrefs._changed
	var key: int = KEY_A
	while key in GamePrefs._keys:
		key += 1
	_expect(GamePrefs.rebind(2, key).is_empty(), "Remap the walk")
	var event := InputEventKey.new()
	event.pressed = true
	event.physical_keycode = old
	seq._input(event)
	_expect(seq._waiting and GamePrefs.active_lane_label(2) in seq._action.text, "Replace the old key")
	event.physical_keycode = key as Key
	seq._input(event)
	_expect(not seq._waiting, "Walk with the new binding")
	_expect(GamePrefs.rebind(2, old).is_empty(), "Restore the original key")
	if not dirty:
		GamePrefs._save_timer.stop()
		GamePrefs._changed = false


func _opening() -> void:
	var game := Scene.instantiate() as RhythmGameController
	add_child(game)
	game.reveal_finished()
	var seq := game._sequence as Sequence
	var cast := seq._stage.company
	var start := cast.accuser.position
	_expect(seq._cue == -1 and cast.accuser.visible and not cast.freddy.visible, "Enter alone")
	seq._process(2.5)
	_expect(seq._effect.stream == Sequence.TRAY and seq._waiting, "Hear the tray before walking")
	_walk_key(seq)
	seq._process(2.0)
	_expect(seq._effect.stream == Sequence.STEP and cast.accuser.position != start, "Walk to the lantern")
	seq._process(2.05)
	_expect(seq._cue == -3 and cast.freddy.visible, "Reveal Freddy")
	seq._next()
	_expect(seq._speaker.text == "Freddy" and seq._voice.playing, "Freddy speaks first")
	game.pause_gameplay()
	seq._next()
	_expect(seq._cue == -4 and seq._voice.stream_paused, "Pause speech")
	game.resume_gameplay()
	for step in 6:
		seq._next()
	_expect(seq._waiting and GamePrefs.active_lane_label(3) in seq._action.text, "Offer the look")
	var button := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[3])
	button.pressed = true
	seq._input(button)
	seq._process(1.6)
	_expect(seq._cue == -11 and not game._started, "Look at Freddy with the controller")
	for step in 3:
		seq._next()
	_expect(game._started and not seq._voice.playing and not seq._room.playing, "Only the master plays")
	_expect(absf(game._clock.duration() - Sheet.END) < 0.06 and not game.allow_collapse, "Full recording")
	for i in 7:
		seq.sync(Sheet.BEATS[i])
		_expect(game._highway._guide_lane == [2, 3, 3, 3, 2, 2, -1][i], "Two demonstration bars")
	_expect(game._score.judged_notes() == 0, "Unscored opening")
	_swarm(seq)
	_captions_and_shots(game, seq)
	game.restart_gameplay()
	_expect(seq._cue == -1 and cast.accuser.position == start and not cast.freddy.visible, "Reset entrance")
	seq._next()
	seq._process(5.1)
	seq._process(4.1)
	_expect(seq._cue == -3, "Assist the walk after five seconds")
	game.stop_gameplay()
	game.free()


func _swarm(seq: Sequence) -> void:
	var crowd := seq._stage.swarm
	var scout := crowd.pack[0]
	seq.sync(50.0)
	_expect(not crowd.visible, "Give the duet the alley first")
	seq.sync(70.0)
	var mark := scout.global_position.z
	seq.sync(73.5)
	_expect(scout.global_position.z < mark - 1.0, "The scout bolts")
	seq.sync(97.0)
	_expect(scout.global_position.z > mark + 1.0, "The scout creeps farther in")
	seq.sync(177.2)
	var heads: Array[Transform3D] = []
	var watching := 0
	var target := seq._stage.company.man_face()
	for actor in crowd.pack:
		_expect(actor.is_visible_in_tree(), "Present at the peak: " + actor.role)
		heads.append(actor.head.global_transform)
		var toward := actor.head.global_position.direction_to(target)
		if actor.head.global_basis.z.normalized().dot(toward) > 0.88:
			watching += 1
		if actor.role == "thorn":
			_expect(actor.global_basis.y.normalized().x > 0.95, "Grip the bakery wall")
	_expect(heads.size() == 13 and watching >= 6, "The company watches the Accuser")
	seq.sync(178.0)
	for i in heads.size():
		_expect(not heads[i].is_equal_approx(crowd.pack[i].head.global_transform), "Keep the crowd alive")
	seq.sync(187.0)
	_expect(not crowd.visible, "Clear the passage")
	seq.sync(177.2)
	for i in heads.size():
		_expect(heads[i].is_equal_approx(crowd.pack[i].head.global_transform), "Restore crowd on seek")


func _captions_and_shots(game: RhythmGameController, seq: Sequence) -> void:
	seq.sync(Sheet.STARTS[1])
	seq._cc.button_pressed = false
	_expect(not seq._words.visible, "Hide lyrics")
	var key := InputEventKey.new()
	key.keycode = KEY_C
	key.pressed = true
	seq._unhandled_input(key)
	_expect(seq._words.visible, "Restore lyrics with C")
	var lines := PackedStringArray()
	var motion := GamePrefs.reduced_motion
	var camera := seq._stage.camera
	var cast := seq._stage.company
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		game._reset_chart()
		for q in range(1, 14):
			for line in 6:
				seq.sync(Sheet.TIMES[q][line] + 0.001)
				var cue := "M%02d line %d" % [q, line + 1]
				_expect(seq._words.visible and seq._lyric.text == Sheet.LINES[q][line], "Caption " + cue)
				var bass := q % 2 == 1
				_expect(("Freddy" if bass else "Accuser") in seq._singer.text, "Singer " + cue)
				_expect(camera.is_position_in_frustum(cast.bear_face() if bass else cast.man_face()), "Frame " + cue)
				if not reduced:
					lines.append(seq._lyric.text)
			if q == 12:
				var still := camera.transform
				game._hud.judgment(ScoreManager.Judgment.MISS, Sheet.TIMES[12][5] - 0.17)
				seq.sync(Sheet.TIMES[12][5] + 0.01)
				_expect(not game._hud._feedback.visible, "No late feedback on the admission")
				seq.sync(Sheet.ENDS[12][5] - 0.01)
				_expect(camera.transform.is_equal_approx(still), "Hold still during the confession")
		seq.sync(Sheet.VOCAL_END - 0.1)
		_expect(seq._words.visible and cast.freddy.visible, "Stay with Freddy through the sustained word")
		seq.sync(Sheet.VOCAL_END + 0.1)
		_expect(not seq._words.visible and cast.freddy.visible, "Begin the exit after the singing")
		seq.sync(Sheet.END - 0.5)
		_expect(not cast.freddy.visible and cast.accuser.visible, "Leave the Accuser alone")
		_expect(not game._rhythm_visible and not game._song_ended and not seq._room.playing, "Quiet tail")
	GamePrefs.reduced_motion = motion
	_expect("\n".join(lines).sha256_text() == LYRICS, "All 78 lines verbatim")


func _charts() -> void:
	var count := 0
	var melody := PackedFloat64Array()
	for level in RhythmDifficulty.LEVELS:
		var game := Scene.instantiate() as RhythmGameController
		game.chart_path = RhythmDifficulty.NIGHT_CHARTS[level]
		game.requested.connect(func(destination: StringName) -> void: _destination = destination)
		add_child(game)
		var seq := game._sequence as Sequence
		var chart := game._chart
		_expect(chart != null, "Load " + game.chart_path)
		if not chart:
			game.free()
			continue
		_expect(chart.size() > count and chart.longest_hold == 0, "Increasing tap counts")
		count = chart.size()
		_expect(is_equal_approx(chart.times[0], Sheet.BEATS[6]) and chart.lanes[0] == 2, "First bass pulse")
		_expect(is_equal_approx(game._judge.good_window, 0.17 if level < 2 else 0.11), "Timing windows")
		var rest := chart.times.bsearch(Sheet.TIMES[12][5])
		_expect(chart.times[rest - 1] <= 148.665 and chart.times[rest] == 152.82, "Unscored confession")
		if level == RhythmDifficulty.Level.SUPER_EASY:
			melody = chart.times
		_check_pattern(chart, level, melody, game._judge.good_window)
		print("%s: %d notes" % [RhythmDifficulty.TITLES[level], count])
		game.reveal_finished()
		for perfect in [true, false]:
			_destination = &""
			seq._skip_scene()
			if perfect:
				_play_notes(game)
			else:
				game._judge.advance(Sheet.END)
			game._transport.stop()
			game._song_finished()
			_expect(game.result.judged_notes() == count, "Judge each note once")
			_expect(game.result.perfect == (count if perfect else 0), "Perfect run")
			_expect(game.result.misses == (0 if perfect else count), "All-miss run")
			_expect(seq._cue == 15 and not game.lost and _destination == &"", "Same coda at any score")
			_coda(seq, perfect)
			_expect(_destination == &"results" and game.result.judged_notes() == count, "Finish after the walk")
			game.restart_gameplay()
			_expect(seq._cue == -1 and game.result == null and game._score.judged_notes() == 0, "Replay")
		game.stop_gameplay()
		game.free()


func _check_pattern(chart: Beatmap, level: int, melody: PackedFloat64Array, window: float) -> void:
	_expect(chart.markers == PackedFloat64Array(Sheet.BEATS), "Preserve the recorded bars")
	_expect(chart.size() >= [200, 320, 500, 700, 900][level], "Late-game density")
	var reprise := chart.times.bsearch(167.0)
	_expect(chart.times[reprise - 1] == 164.095 and chart.times[reprise] == 167.0, "Orchestral pause")
	_expect(chart.times[-1] == 184.245, "Clear the lanes for the exit")
	var last := [-1.0, -1.0, -1.0, -1.0]
	var chords := 0
	for i in chart.size():
		var lane := chart.lanes[i]
		var at := chart.times[i]
		_expect(at - last[lane] > 2.0 * window, "Separate judgments on lane %s at %s" % [lane, at])
		last[lane] = at
		if level == RhythmDifficulty.Level.SUPER_EASY:
			_expect(lane == 0 or lane == 2, "Pulse keys only")
		if i > 0 and at == chart.times[i - 1]:
			chords += 1
			_expect(chart.lanes[i - 1] < 2 and lane >= 2, "One key per hand at %s" % at)
	_expect(chords == 0 if level < 2 else chords >= [0, 0, 40, 90, 160][level], "Two-hand accents")
	# Accompaniment can cross hands. The sung melody stays with its voice.
	for at in melody:
		var q := Sheet.phrase(at)
		if q == 0 or q == 14:
			continue
		var found := false
		for i in range(chart.times.bsearch(at), chart.times.bsearch(at, false)):
			if (chart.lanes[i] >= 2) == (q % 2 == 1):
				found = true
		_expect(found, "Voice lane at %s" % at)


func _play_notes(game: RhythmGameController) -> void:
	# Keep input live but pin the audio clock to each tap.
	game._clock.pause()
	var key := InputEventKey.new()
	var touch := InputEventScreenTouch.new()
	var chart := game._chart
	var first := 0
	while first < chart.size():
		var at := chart.times[first]
		var after := chart.times.bsearch(at, false)
		game._clock.seek(at + GamePrefs.input_offset_ms * 0.001)
		for down in [true, false]:
			for i in range(first, after):
				var lane := chart.lanes[i]
				if first % 3 == 0:
					touch.index = lane
					touch.position = NoteRenderer.project(NoteRenderer.lane_x(lane), 0.0)
					touch.pressed = down
					game._input(touch)
				else:
					key.physical_keycode = GamePrefs.physical_key(lane)
					key.pressed = down
					game._input(key)
					if down:
						game._input(key)
		first = after


func _coda(seq: Sequence, manual: bool) -> void:
	var cast := seq._stage.company
	seq._next()
	_expect(seq._line.text == "What have I done?" and seq._voice.playing, "First admission")
	seq._next()
	seq._next()
	_expect(seq._line.text == "I knew it was wrong." and seq._voice.playing, "Second admission")
	seq._next()
	seq._next()
	_expect(seq._cue == 20 and seq._waiting, "Offer the walk to the street")
	var start := cast.accuser.position
	if manual:
		seq._action.pressed.emit()
	else:
		seq._process(5.1)
	seq._process(5.0)
	_expect(cast.accuser.position != start and _destination == &"", "Walk before results")
	seq._process(5.41)
	_expect(seq._cue == 21 and not cast.accuser.visible and not cast.freddy.visible, "Hold the empty passage")
	seq._process(3.61)


func _practice() -> void:
	for movement in Sequence.SECTIONS.size():
		var game := Scene.instantiate() as RhythmGameController
		game.practice = true
		game.practice_movement = movement
		game.playback_rate = 0.75
		_destination = &""
		game.requested.connect(func(destination: StringName) -> void: _destination = destination)
		add_child(game)
		game.reveal_finished()
		if not game._chart:
			_expect(false, "Load the practice chart")
			game.stop_gameplay()
			game.free()
			continue
		var seq := game._sequence as Sequence
		var start: float = Sheet.STARTS[Sequence.SECTIONS[movement]]
		var first := game._chart.times.bsearch(start)
		_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Skip earlier notes")
		seq.sync(maxf(0, start - 1.5))
		_expect(not seq._words.visible and seq._lesson.visible == (movement > 0), "Practice count-in")
		game._seek_debug(190 - game._clock.sample())
		_expect(not seq._stage.company.freddy.visible and not game._rhythm_visible, "Seek to the exit")
		game._seek_debug(150 - game._clock.sample())
		_expect(seq._stage.company.freddy.visible and game._rhythm_visible and seq._lyric.text == Sheet.LINES[12][5],
			"Seek back to the confession")
		game.pause_gameplay()
		_expect(not game._transport.is_playing(), "Pause the music")
		game.resume_gameplay()
		game.restart_gameplay()
		_expect(game._transport.start_offset == maxf(0, start - 3), "Restart at the pickup")
		_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Restore practice notes")
		_expect(is_equal_approx(game._judge.good_window, 0.0825), "Scale practice timing")
		_expect(game._score.judged_notes() == 0 and game._transport.is_playing(), "Restart cleanly")
		game._transport.stop()
		game._song_finished()
		_expect(_destination == &"results" and game.result.judged_notes() == game._chart.size() - first,
			"Score only rehearsed notes and skip the coda")
		game.stop_gameplay()
		game.free()
