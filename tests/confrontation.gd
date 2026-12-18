extends Node

const Scene := preload("res://scenes/gameplay/confrontation.tscn")
const Sequence := preload("res://scripts/gameplay/confrontation/performance.gd")
const Sheet := preload("res://scripts/gameplay/confrontation/cue_sheet.gd")
const LYRICS := "e88d1a267d2ca3c4734e565e12d954ceebb4a97c765ab16b053575db71b5e745"

var _failed := 0
var _destination := &""


func _ready() -> void:
	_dialogue_and_shots()
	_charts()
	_practice()
	# Allow the mixer to release stopped MP3 streams before engine shutdown.
	await get_tree().create_timer(0.7).timeout
	print("Confrontation: %d failure(s)." % _failed)
	get_tree().quit(int(_failed > 0))


func _expect(condition: bool, message: String) -> void:
	if not condition:
		push_error(message)
		_failed += 1


func _dialogue_and_shots() -> void:
	var game := Scene.instantiate() as RhythmGameController
	add_child(game)
	var seq := game._sequence as Sequence
	game.reveal_finished()
	var cast := seq._stage.company
	_expect(seq._cue == -20 and not cast.accuser.visible, "Open with the crew alone")
	var rest := cast.rabbit.global_position
	seq._next()
	_expect(seq._speaker.text == "Ruth" and seq._voice.playing, "Ruth asks about the batch")
	seq._next()
	var before := seq._work_time
	seq._process(1.0)
	_expect(seq._waiting and seq._work_time > before and cast.rabbit.global_position == rest,
		"Keep the bakery working while the player waits")
	for lane in [2, 3]:
		var button := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane])
		button.pressed = true
		seq._input(button)
		_expect(seq._waiting == (lane == 2), "Check the batch with the bound key")
	seq._process(1.51)
	_expect(cast.rabbit.global_position.y > rest.y + 0.2, "Lift the roll from the plate")
	for cue in range(-17, -12):
		_expect(seq._cue == cue and not cast.accuser.visible and seq._voice.playing,
			"Keep the conversation at the bench")
		seq._next()
	_expect(seq._waiting and GamePrefs.active_lane_label(2) in seq._action.text, "Offer the slide")
	seq._action.pressed.emit()
	seq._process(1.73)
	_expect(cast.rabbit.global_position.x < rest.x - 0.5, "Slide the roll toward Ruth")
	seq._process(3.0)
	_expect(seq._effect.stream == Sequence.BELL and not cast.accuser.visible, "Hear the door offscreen")
	seq._process(1.0)
	_expect(cast.accuser.visible and game._score.judged_notes() == 0, "No score for bench work")
	_expect(seq._cue == -1 and seq._voice.playing and not game._started, "Cut to recognition")
	game.pause_gameplay()
	seq._next()
	_expect(seq._cue == -1 and seq._voice.stream_paused, "Pause speech")
	game.resume_gameplay()
	for step in 4:
		seq._next()
	for lane in [0, 2, 3]:
		seq._process(2.05)
		_expect(seq._waiting and GamePrefs.active_lane_label(lane) in seq._action.text, "Show binding")
		var button := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane])
		button.pressed = true
		seq._input(button)
		_expect(not seq._waiting, "Accept controller in lane %d" % lane)
		seq._process(1.01)
	_expect(seq._cue == -8 and game._score.judged_notes() == 0, "Clear counter without scoring")
	var cleared := seq._stage.company.tray.transform
	seq._next()
	_expect(game._started and not seq._voice.playing and not seq._room.playing, "Only the master plays")
	_expect(absf(game._clock.duration() - Sheet.END) < 0.06 and not game.allow_collapse, "Full recording")
	seq.sync(0.4)
	_expect(game._highway._guide_lane == 0 and seq._lesson.visible, "Demonstrate tenor")
	seq.sync(1.8)
	_expect(game._highway._guide_lane == 2, "Demonstrate bass")
	var lines := PackedStringArray()
	var motion := GamePrefs.reduced_motion
	for reduced in [false, true]:
		GamePrefs.reduced_motion = reduced
		game._reset_chart()
		for q in range(1, 29):
			for line in 2:
				var t: float = Sheet.STARTS[q] if line == 0 else Sheet.SECOND[q]
				seq.sync(t + 0.001)
				_expect(seq._words.visible and seq._lyric.text == Sheet.LINES[q][line], "Q%02d caption" % q)
				_expect(("Tenor" in seq._singer.text) == (q % 2 == 1), "Singer Q%02d" % q)
				if not reduced:
					lines.append(seq._lyric.text)
				_expect(seq._stage.company.tray.transform.is_equal_approx(cleared), "Tray stays clear")
				_expect(seq._stage.shadows.visible == (q in range(20, 27)), "Silhouette Q%02d" % q)
				var storm := q in range(23, 27) or (q == 22 and line == 1)
				_expect(seq._stage.storm.visible == storm and seq._stage.company.bakery.room.visible != storm,
					"Only the intended set visible at Q%02d" % q)
		_expect(not game._rhythm_visible and not game._song_ended, "Unscored apology")
		var camera := cast.bakery.camera
		var apology := camera.transform
		seq.sync(Sheet.ACCUSER_REACTION - 0.01)
		_expect(camera.transform.is_equal_approx(apology), "Hold on Slenderman through the apology")
		seq.sync(Sheet.ACCUSER_REACTION)
		var reverse := camera.transform
		_expect(not reverse.is_equal_approx(apology) and camera.is_position_in_frustum(cast.accuser.head.global_position),
			"See the Accuser over Slenderman's shoulder")
		seq.sync(Sheet.ELI_REACTION - 0.01)
		_expect(camera.transform.is_equal_approx(reverse), "Hold the reverse angle")
		seq.sync(Sheet.ELI_REACTION)
		var coworkers := camera.transform
		_expect(not coworkers.is_equal_approx(reverse) and camera.is_position_in_frustum(cast.eli.head.global_position),
			"Cut to Eli at the counter")
		seq.sync(Sheet.END)
		_expect(camera.transform.is_equal_approx(coworkers), "Keep the last angle until the music ends")
		_expect(not seq._words.visible and not seq._room.playing, "Let the tail play alone")
		seq.sync(Sheet.SECOND[28])
		_expect(camera.transform.is_equal_approx(apology), "Seeking restores the apology shot")
	GamePrefs.reduced_motion = motion
	_expect("\n".join(lines).sha256_text() == LYRICS, "All 56 lines verbatim")
	game.restart_gameplay()
	_expect(seq._cue == -20 and cast.rabbit.global_position == rest and not cast.accuser.visible,
		"Reset the counter and cast on restart")
	seq._begin(-5)
	seq._process(6.1)
	_expect(seq._skip.visible and seq._skip.text == "Assist", "Assist after six seconds")
	seq._skip_scene()
	for step in 3:
		seq._process(1.1)
	_expect(seq._cue == -8, "Assist completes all remaining actions")
	game.stop_gameplay()
	game.free()


func _charts() -> void:
	var count := 0
	for level in RhythmDifficulty.LEVELS:
		var game := Scene.instantiate() as RhythmGameController
		game.chart_path = RhythmDifficulty.CONFRONTATION_CHARTS[level]
		game.requested.connect(func(destination: StringName) -> void: _destination = destination)
		add_child(game)
		var seq := game._sequence as Sequence
		var chart := game._chart
		_expect(chart != null, "Load " + game.chart_path)
		if chart == null:
			game.free()
			continue
		_expect(chart.size() > count, "Difficulty density")
		count = chart.size()
		_expect(chart.longest_hold == 0 and chart.times[-1] < Sheet.SECOND[28], "Only taps, no apology notes")
		_expect(is_equal_approx(game._judge.good_window, 0.17 if level < 2 else 0.11), "Timing windows")
		print("%s: %d notes" % [RhythmDifficulty.TITLES[level], count])
		game.reveal_finished()
		for perfect in [true, false]:
			_destination = &""
			seq._skip_scene()
			if perfect:
				for index in count:
					var lane := chart.lanes[index]
					var time := chart.times[index]
					game._judge.press(lane, time)
					game._judge.press(lane, time)
					game._judge.release(lane, time + 0.01)
			else:
				game._judge.advance(Sheet.END)
			game._transport.stop()
			game._song_finished()
			_expect(game.result.judged_notes() == count, "Judge each note exactly once")
			_expect(game.result.perfect == (count if perfect else 0), "Perfect run")
			_expect(game.result.misses == (0 if perfect else count), "All-miss run")
			_expect(seq._cue == 29 and _destination == &"" and not game.lost, "Same coda at any score")
			var wide := seq._stage.company.bakery.camera.transform
			for step in 7:
				seq._next()
				if seq._cue == 32 or seq._cue == 33:
					var framing := seq._stage.company.bakery.camera.transform
					_expect(framing.is_equal_approx(wide) == (seq._cue == 33), "Return to the wide after Eli speaks")
			_expect(seq._cue == 36 and seq._waiting, "Offer the last check")
			if perfect:
				seq._perform()
			else:
				seq._process(4.1)
			seq._process(1.2)
			_expect(seq._cue == 37 and not seq._stage.company.accuser.visible, "Hold the empty side")
			seq._next()
			_expect(_destination == &"results" and game.result.judged_notes() == count, "Continue")
			game.restart_gameplay()
		game.stop_gameplay()
		game.free()


func _practice() -> void:
	for movement in 4:
		var game := Scene.instantiate() as RhythmGameController
		game.practice = true
		game.practice_movement = movement
		game.playback_rate = 0.75
		add_child(game)
		game.reveal_finished()
		if game._chart:
			var start: float = Sheet.STARTS[Sequence.SECTIONS[movement]]
			var first := game._chart.times.bsearch(start)
			_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Skip earlier notes")
			var seq := game._sequence as Sequence
			seq.sync(maxf(0, start - 1.5))
			_expect(not seq._words.visible, "Keep preceding lyrics out of the practice count-in")
			_expect(not seq._stage.storm.visible, "Start the apology in the bakery")
			game._seek_debug(185 - game._clock.sample())
			game.pause_gameplay()
			_expect(not game._transport.is_playing(), "Pause music")
			game.resume_gameplay()
			game.restart_gameplay()
			_expect(game._transport.start_offset == maxf(0, start - 3), "Restart practice at its pickup")
			_expect(game._judge.states.count(InputJudge.NoteState.SKIPPED) == first, "Restore practice notes")
			_expect(is_equal_approx(game._judge.good_window, 0.0825), "Scale practice timing")
			_expect(game._score.judged_notes() == 0 and game._transport.is_playing(), "Restart cleanly")
		game.stop_gameplay()
		game.free()
