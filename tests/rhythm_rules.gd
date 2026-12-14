extends Node

class ClockTransport extends SongTransport:
	var recorded_position := 0.0

	func start() -> void:
		recorded_position = 0.0

	func pause() -> void:
		pass

	func resume() -> void:
		pass

	func seek(to: float) -> void:
		recorded_position = to

	func position() -> float:
		return recorded_position

	func duration() -> float:
		return 240.039

	func uses_mixer_clock() -> bool:
		return false

var _failures := 0


func _ready() -> void:
	_check_bundled_chart()
	_check_difficulty_charts()
	_check_chart_during_cutaway()
	_check_windows_and_chords()
	_check_controller_chord()
	_check_pointer_chord()
	_check_practice_lesson()
	_check_sustains()
	_check_combo_and_zero_input()
	_check_clock_and_cinematics()
	_check_adaptive_music()
	_check_intermediate_recovery()
	await _check_stem_transport()
	print("Rhythm rules: %d failure(s)." % _failures)
	get_tree().quit(_failures)


func _check_bundled_chart() -> void:
	var loader := BeatmapLoader.new()
	var chart := loader.load_file("res://resources/charts/slenderman_standard_draft.chart.json", 240.039)
	_expect(chart != null and chart.size() > 500 and chart.longest_hold > 0.4, "Play the bundled chart with authored holds")
	_expect(chart != null and not chart.markers.is_empty(), "Read measured beat markers")
	chart = loader.read_chart({"notes": [
		{"time": 1.0, "lane": 0, "type": "hold", "duration": 0.5},
		{"time": 1.3, "lane": 0, "type": "tap"}
	]}, 2.0)
	_expect(chart == null and not loader.error.is_empty(), "Reject notes that overlap a hold in the same lane")


func _check_difficulty_charts() -> void:
	var loader := BeatmapLoader.new()
	var duration := preload("res://resources/audio/bakery_shift.tres").audio.get_length()
	var previous_count := 0
	for level in RhythmDifficulty.LEVELS:
		var chart := loader.load_file(RhythmDifficulty.CHARTS[level], duration)
		var label := RhythmDifficulty.TITLES[level]
		_expect(chart != null, "Load the %s chart against the bundled recording: %s" % [label, loader.error])
		if chart:
			_expect(chart.size() > previous_count, "%s has more playable notes than the preceding level" % label)
			previous_count = chart.size()


func _check_chart_during_cutaway() -> void:
	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	add_child(game)
	var authored := BeatmapLoader.new().load_file(game.chart_path, game.recording.audio.get_length())
	_expect(
		game._chart != null and authored != null and game._chart.times == authored.times
		and game._chart.ends == authored.ends and game._chart.lanes == authored.lanes,
		"Keep every authored note and sustain in the chart played by the gameplay scene"
	)
	var cutaway_midpoint := (BakeryScreenplay.ACCIDENT_START + BakeryScreenplay.ACCIDENT_END) * 0.5
	game._cinematic.sync(cutaway_midpoint)
	game._render(cutaway_midpoint)
	_expect(
		game._sequence._shot == "s19" and game._highway._renderer._slot_count > 0,
		"Project upcoming notes while the dropped-roll shot is on screen"
	)
	game.stop_gameplay()
	game.free()


func _check_windows_and_chords() -> void:
	var chart := Beatmap.new()
	chart.add_note(1.0, 1.0, 0)
	chart.add_note(1.0, 1.0, 1)
	chart.add_note(2.0, 2.0, 0)
	chart.add_note(3.0, 3.0, 2)
	var score := ScoreManager.new()
	var judge := _judge(chart, score)
	judge.press(0, 0.95)
	judge.press(0, 0.951)
	judge.press(1, 0.95)
	judge.release(0, 1.03)
	judge.release(1, 1.03)
	judge.press(0, 2.11)
	judge.release(0, 2.17)
	judge.advance(3.111)
	judge.press(2, 3.0)
	_expect(score.perfect == 2 and score.good == 1 and score.misses == 1, "Include exact timing windows, resolve chords, ignore repeat and expired hits")
	_expect(score.combo == 0 and score.highest_combo == 3 and score.score == 2700, "Misses reset combo and committed hits award points once")


func _check_controller_chord() -> void:
	var chart := Beatmap.new()
	for lane in Beatmap.LANE_COUNT:
		chart.add_note(1.0, 1.0, lane)
	for lane in Beatmap.LANE_COUNT:
		chart.add_note(2.0, 2.5, lane)

	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	add_child(game)
	var original_clock := game._clock
	var transport := ClockTransport.new()
	game._clock = SongClock.new(transport)
	game._clock.start()
	game._judge.setup(chart)
	game._started = true

	var offset := GamePrefs.input_offset_ms * 0.001
	transport.recorded_position = 1.0 + offset
	_send_controller_chord(true)
	_expect(game._score.perfect == 4 and game._held_mask == 15, "Accept all four note buttons on the same beat and controller")
	_send_controller_chord(false)
	_expect(game._held_mask == 0, "Release all four rhythm lanes")

	transport.recorded_position = 2.0 + offset
	_send_controller_chord(true)
	_expect(game._judge.states.count(InputJudge.NoteState.HOLDING) == 4, "Start four simultaneous controller sustains")
	transport.recorded_position = 2.5 + offset
	_send_controller_chord(false)
	_expect(game._score.perfect == 8 and game._held_mask == 0, "Score all four sustains and clear the held buttons")

	game._clock = original_clock
	game.stop_gameplay()
	game.free()
	transport.free()


func _send_controller_chord(pressed: bool) -> void:
	for button in ControllerInput.LANE_BUTTONS:
		var event := ControllerInput.button_event(button, 2)
		event.pressed = pressed
		get_viewport().push_input(event)


func _check_pointer_chord() -> void:
	var chart := Beatmap.new()
	for lane in Beatmap.LANE_COUNT:
		chart.add_note(1.0, 1.5, lane)

	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	game.practice = true
	add_child(game)
	var original_clock := game._clock
	var transport := ClockTransport.new()
	game._clock = SongClock.new(transport)
	game._chart = chart
	game._judge.setup(chart)
	game._highway.setup(chart, game._judge)
	game.reveal_finished()

	var offset := GamePrefs.input_offset_ms * 0.001
	transport.recorded_position = 1.0 + offset
	var outside := Vector2(60, 620)
	var mouse := InputEventMouseButton.new()
	mouse.button_index = MOUSE_BUTTON_LEFT
	mouse.position = outside
	mouse.pressed = true
	get_viewport().push_input(mouse, true)
	mouse.position = NoteRenderer.project(NoteRenderer.lane_x(0), 0.0)
	mouse.device = InputEvent.DEVICE_ID_EMULATION
	get_viewport().push_input(mouse, true)
	_expect(game._held_mask == 0, "Ignore clicks outside the bands and emulated mouse presses")
	mouse.device = InputEvent.DEVICE_ID_MOUSE
	get_viewport().push_input(mouse, true)

	var touches: Array[InputEventScreenTouch] = []
	for lane in range(1, Beatmap.LANE_COUNT):
		var touch := InputEventScreenTouch.new()
		touch.index = lane - 1
		touch.position = NoteRenderer.project(NoteRenderer.lane_x(lane), 0.9)
		touch.pressed = true
		get_viewport().push_input(touch, true)
		touches.append(touch)
	_expect(game._judge.states.count(InputJudge.NoteState.HOLDING) == 4, "Start a hold in each band with a click and three touches")

	transport.recorded_position = 1.5 + offset
	mouse.position = outside
	mouse.pressed = false
	get_viewport().push_input(mouse, true)
	for touch in touches:
		touch.position = outside
		touch.pressed = false
		get_viewport().push_input(touch, true)
	_expect(game._score.perfect == 4 and game._held_mask == 0, "Release each pointer's original lane outside the bands and score once")

	game._clock = original_clock
	game.stop_gameplay()
	game.free()
	transport.free()


func _check_practice_lesson() -> void:
	var game := preload("res://scenes/gameplay/rhythm_game.tscn").instantiate() as RhythmGameController
	game.practice = true
	game.teach_practice = true
	add_child(game)
	game.reveal_finished()
	var lesson := game._lesson
	_expect(lesson._voice.playing and not game._started, "Start Practice with Ruth's instruction before the song")
	lesson._finish_instruction()
	for lane in Beatmap.LANE_COUNT:
		lesson._finish_instruction()
		_expect(lesson._lane == lane and lesson._highway._guide_lane == lane, "Show each upcoming cue in its own highlighted lane")
		if lane == 0:
			_press_practice_lane(lane, true)
			_press_practice_lane(lane, false)
			_expect(lesson._early and lesson._phase == PracticeLesson.Phase.APPROACH, "Wait for a note to arrive before accepting a tap")
			game.pause_gameplay()
			lesson._process(2.0)
			_expect(is_zero_approx(lesson._time), "Freeze the lesson clock in Pause")
			game.resume_gameplay()
		lesson._process(PracticeLesson.HIT_TIME + 1.0)
		_press_practice_lane((lane + 1) % Beatmap.LANE_COUNT, true)
		_press_practice_lane((lane + 1) % Beatmap.LANE_COUNT, false)
		_expect(lesson._phase == PracticeLesson.Phase.APPROACH, "Keep the cue at the hit line after a wrong-lane press")
		_press_practice_lane(lane, true)
		_press_practice_lane(lane, false)
		_expect(lesson._phase == PracticeLesson.Phase.FEEDBACK and not lesson._retry, "Accept a correct controller tap")
		lesson._on_wait_finished()

	lesson._finish_instruction()
	lesson._process(PracticeLesson.HIT_TIME)
	_press_practice_lane(2, true)
	_press_practice_lane(2, false)
	_expect(lesson._retry, "Repeat a practice hold when released too soon")
	lesson._on_wait_finished()
	lesson._process(PracticeLesson.HIT_TIME)
	_press_practice_lane(2, true)
	lesson._process(2.0)
	_press_practice_lane(2, false)
	_expect(lesson._phase == PracticeLesson.Phase.FEEDBACK and not lesson._retry, "Complete a practice hold when its tail clears")
	lesson._on_wait_finished()

	lesson._finish_instruction()
	for lane in [3, 1, 0, 2]:
		lesson._process(PracticeLesson.HIT_TIME)
		_press_practice_lane(lane, true)
		_press_practice_lane(lane, false)
		lesson._on_wait_finished()
	lesson._finish_instruction()
	_expect(lesson._phase == PracticeLesson.Phase.COMPLETE and not game._started, "Finish the lesson before offering the song")
	lesson._play_song.pressed.emit()
	_expect(game._started and not lesson.visible, "Play the Normal practice song from the completed lesson")
	game.stop_gameplay()
	game.free()


func _press_practice_lane(lane: int, pressed: bool) -> void:
	var event := ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane], 2)
	event.pressed = pressed
	get_viewport().push_input(event)


func _check_sustains() -> void:
	var chart := Beatmap.new()
	chart.add_note(1.0, 1.7, 0)
	chart.add_note(2.0, 2.7, 0)
	chart.add_note(3.0, 4.0, 1)
	chart.add_note(5.0, 6.0, 1)
	var score := ScoreManager.new()
	var judge := _judge(chart, score)
	judge.press(0, 1.04)
	_expect(score.judged_notes() == 0, "A hold head does not award its completion points")
	judge.release(0, 1.651)
	judge.press(0, 2.06)
	judge.release(0, 2.4)
	judge.press(1, 3.03)
	judge.restore_held(3.4, 0)
	judge.press(1, 3.52)
	judge.advance(4.0)
	judge.release(1, 4.1)
	judge.press(1, 5.06)
	judge.advance(6.0)
	judge.release(1, 6.02)
	judge.finish(6.5)
	_expect(score.perfect == 2 and score.good == 1 and score.misses == 1, "Track hold timing, early release, regrip, and tail completion")


func _check_combo_and_zero_input() -> void:
	var chart := Beatmap.new()
	for index in 11:
		chart.add_note(index + 1.0, index + 1.0, index % Beatmap.LANE_COUNT)
	var score := ScoreManager.new()
	var judge := _judge(chart, score)
	for index in 10:
		judge.press(index % Beatmap.LANE_COUNT, index + 1.0)
		judge.release(index % Beatmap.LANE_COUNT, index + 1.05)
	_expect(score.combo == 10 and score.multiplier() == 2 and score.score == 11000, "Apply the multiplier at the ten-note combo")
	judge.finish(12.0)
	_expect(score.combo == 0 and score.highest_combo == 10, "Preserve highest combo when the last note is missed")

	score.reset()
	judge.setup(chart)
	judge.finish(12.0)
	_expect(score.misses == 11 and score.score == 0 and is_zero_approx(score.accuracy()), "Finish and report a zero-input playthrough")
	score.reset()
	judge.setup(chart, 10.0)
	judge.press(9 % Beatmap.LANE_COUNT, 10.0)
	judge.finish(12.0)
	_expect(score.perfect == 1 and score.misses == 1, "Score only the notes at or after a seek")


func _check_clock_and_cinematics() -> void:
	var transport := ClockTransport.new()
	var clock := SongClock.new(transport)
	clock.start()
	transport.recorded_position = 50.5
	_expect(is_equal_approx(clock.sample(), 50.5), "Read absolute audible playback time")
	clock.pause()
	transport.recorded_position = 95.0
	_expect(is_equal_approx(clock.sample(), 50.5), "Freeze song position while paused")
	clock.resume()
	_expect(is_equal_approx(clock.sample(), 95.0), "Resume from the transport without accumulating frame deltas")
	transport.recorded_position = 94.999
	_expect(is_equal_approx(clock.sample(), 95.0), "Reject small clock regressions")
	clock.seek(31.25)
	_expect(is_equal_approx(clock.sample(), 31.25), "Accept a deliberate backward seek")
	clock.pause()
	clock.seek(41.25)
	_expect(is_equal_approx(clock.sample(), 41.25), "Replace the held position when seeking during pause")
	clock.start()
	_expect(is_zero_approx(clock.sample()), "Reset the clock on restart")
	transport.free()

	var director := CinematicDirector.new()
	var first := CinematicCue.new()
	first.seconds = 1.0
	first.action = &"first"
	var second := CinematicCue.new()
	second.seconds = 91.0
	second.action = &"second"
	director.cues = [second, first]
	director.stage(null)
	var emitted: Array[StringName] = []
	director.cue_reached.connect(func(cue: CinematicCue) -> void: emitted.append(cue.action))
	director.sync(15.0)
	director.sync(15.0)
	director.sync(92.0)
	director.reset()
	director.sync(1.0)
	_expect(emitted == [&"first", &"second", &"first"], "Dispatch cinematic cues once in song order after each restart")
	director.free()


func _check_adaptive_music() -> void:
	_check_opening_forgiveness()
	var settings := AdaptiveMusicSettings.new()
	settings.opening_forgiveness_seconds = 0.0
	var music := AdaptiveMusic.new(settings)
	var miss := ScoreManager.Judgment.MISS
	var good := ScoreManager.Judgment.GOOD
	var perfect := ScoreManager.Judgment.PERFECT
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT and music.mix == Vector4(1, 1, 0, 0), "Start in the clean full mix")
	_record_music(music, miss, 0.8, settings.misses_before_deterioration - 1)
	music.advance(0.9)
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT and music.mix == Vector4(1, 1, 0, 0), "Hold the clean mix during the opening grace period")
	music.record(perfect, 0.92)
	music.record(miss, 0.95)
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT, "A hit can offset a miss during the grace period")
	music.record(miss, 1.0)
	music.advance(1.2)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS and music.mix.x < 1.0 and music.mix.x > settings.reduced_vocal_volume, "Start the vocal fade when misses exhaust the grace period")
	_expect(is_equal_approx(music.mix.y, 1.0) and is_zero_approx(music.mix.z), "The first fade changes vocal gain only")
	_record_music(music, miss, 1.3, settings.misses_per_stage)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "Cooldown holds closely spaced misses for the next transition")
	music.advance(2.0)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_DETERIORATION, "A run of misses adds vocal distortion after the first fade")
	_record_music(music, miss, 3.0, settings.misses_per_stage)
	music.advance(3.6)
	_expect(music.stage == AdaptiveMusic.Stage.MUSICAL_DETERIORATION and music.mix.w > 0.0 and music.mix.y == 1.0, "The next run distorts the accompaniment at normal volume")
	_record_music(music, miss, 4.0, settings.misses_per_stage)
	music.advance(4.2)
	_expect(music.stage == AdaptiveMusic.Stage.COLLAPSE and music.mix.y > 0.0 and music.mix.y < 1.0, "Collapse fades the accompaniment")
	music.advance(30.0)
	_expect(music.mix.y == 0.0 and music.mix.x > 0.0 and music.mix.z > 0.0, "The vocal remains audible and distorted through a rest in collapse")

	_record_music(music, good, 30.0, 5)
	_expect(music.stage == AdaptiveMusic.Stage.COLLAPSE, "Good judgments recover more slowly than Perfect judgments")
	music.record(good, 30.2)
	music.advance(31.5)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_CLARITY and music.mix.y == 0.0 and music.mix.z == 0.0 and music.mix.w == 0.0, "Clear the vocal before returning the accompaniment")
	_record_music(music, perfect, 32.0, 3)
	music.advance(33.0)
	_expect(music.stage == AdaptiveMusic.Stage.INSTRUMENTAL_RETURN and is_equal_approx(music.mix.y, settings.reduced_instrumental_volume) and music.mix.w == 0.0, "Bring the accompaniment back clean at a reduced gain")
	_record_music(music, perfect, 34.0, 3)
	music.advance(34.5)
	_expect(music.stage == AdaptiveMusic.Stage.FULL_RESTORATION and music.mix.z == 0.0 and music.mix.w == 0.0, "Restore both gains through a clean fade")
	_record_music(music, miss, 34.75, settings.misses_per_stage)
	_record_music(music, miss, 35.0, settings.misses_before_deterioration - 1)
	_expect(music.stage == AdaptiveMusic.Stage.PERFECT and music.mix == Vector4(1, 1, 0, 0), "Successful play can fully restore the original mix")
	music.record(miss, 35.1)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "Restoring the clean mix gives a fresh grace period")


func _check_opening_forgiveness() -> void:
	var settings := AdaptiveMusicSettings.new()
	var music := AdaptiveMusic.new(settings)
	var miss := ScoreManager.Judgment.MISS
	for example: Vector2 in [Vector2(5.0, 8), Vector2(40.0, 8), Vector2(44.0, 6), Vector2(48.0, 4)]:
		music.reset()
		_record_music(music, miss, 0.0, settings.misses_before_deterioration)
		_record_music(music, miss, example.x, int(example.y) - 1)
		_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "Stay below the miss threshold at %.0f song seconds" % example.x)
		music.record(miss, example.x)
		_expect(music.stage == AdaptiveMusic.Stage.VOCAL_DETERIORATION, "Advance after %.0f misses at %.0f song seconds" % [example.y, example.x])


func _check_intermediate_recovery() -> void:
	var settings := AdaptiveMusicSettings.new()
	settings.opening_forgiveness_seconds = 0.0
	var music := AdaptiveMusic.new(settings)
	var perfect := ScoreManager.Judgment.PERFECT
	var miss := ScoreManager.Judgment.MISS
	music.simulate(AdaptiveMusic.Stage.MUSICAL_DETERIORATION, 1.0)
	_record_music(music, perfect, 2.0, 12)
	_expect(music.stage == AdaptiveMusic.Stage.MUSICAL_DETERIORATION, "Manual previews hold over note judgments")
	music.use_judgments()
	_record_music(music, perfect, 2.0, 3)
	music.advance(2.35)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_CLARITY and music.mix.w > 0.0 and music.mix.z < settings.vocal_distortion, "Begin by cleaning the voice while the accompaniment keeps its texture")
	music.advance(2.65)
	_expect(music.mix.z == 0.0 and music.mix.w < settings.instrumental_distortion and music.mix.y == 1.0, "Clear the accompaniment after the voice and hold its gain")
	_record_music(music, perfect, 3.2, 3)
	_expect(music.stage == AdaptiveMusic.Stage.FULL_RESTORATION, "Skip the instrumental return when it is already at full gain")
	music.advance(3.5)
	var before_seek := music.mix
	music.shift_time(15.0)
	music.advance(18.5)
	_expect(music.mix.is_equal_approx(before_seek), "Keep an in-progress fade at the same point during a seek")

	music.reset()
	_record_music(music, miss, 1.0, settings.misses_before_deterioration)
	_record_music(music, miss, 2.0, 2)
	music.record(perfect, 2.1)
	music.record(miss, 2.2)
	_expect(music.stage == AdaptiveMusic.Stage.REDUCED_VOCALS, "A hit offsets one recent miss")
	_record_music(music, perfect, 3.0, 5)
	_expect(music.stage == AdaptiveMusic.Stage.FULL_RESTORATION and music.mix.z == 0.0, "Recover from reduced vocals directly through a clean volume fade")

	music.reset()
	_record_music(music, miss, 0.0, settings.misses_before_deterioration)
	for index in settings.misses_per_stage * 2:
		music.record(ScoreManager.Judgment.GOOD, 1.0 + index)
		music.record(miss, 1.1 + index)
	_expect(music.stage == AdaptiveMusic.Stage.VOCAL_DETERIORATION, "An alternating run of Good judgments and misses trends downward")


func _check_stem_transport() -> void:
	var recording := preload("res://resources/audio/bakery_shift.tres")
	var transport := preload("res://scenes/components/song_transport.tscn").instantiate() as SongTransport
	add_child(transport)
	transport.set_recording(recording)
	_expect(transport.uses_stems() and absf(transport.duration() - recording.audio.get_length()) < 0.025, "Load the aligned two-stem recording")
	transport.set_stem_mix(Vector4(0.46, 0.0, 0.56, 0.67))
	transport.start()
	await get_tree().create_timer(0.15).timeout
	var positions := transport.stem_positions()
	_expect(positions.x > 0.0 and is_equal_approx(positions.x, positions.y), "The silent accompaniment advances with the vocal")
	_expect(transport.get_node("Instrumental").volume_linear == 0.0, "Collapse sets instrumental gain to zero")
	transport.pause()
	var held := transport.position()
	await get_tree().create_timer(0.12).timeout
	_expect(held == transport.position() and held > 0.0, "Pause freezes the shared transport position")
	transport.seek(60.0)
	_expect(transport.stem_positions() == Vector2(60.0, 60.0), "Seek both paused streams")
	transport.resume()
	await get_tree().create_timer(0.15).timeout
	positions = transport.stem_positions()
	_expect(positions.x > 60.0 and is_equal_approx(positions.x, positions.y), "Resume both streams from the seek position")
	transport.seek(30.0)
	await get_tree().create_timer(0.15).timeout
	positions = transport.stem_positions()
	_expect(positions.x > 30.0 and positions.x < 31.0 and is_equal_approx(positions.x, positions.y), "Seek backward during synchronized playback")
	transport.start()
	await get_tree().create_timer(0.12).timeout
	positions = transport.stem_positions()
	_expect(positions.x > 0.0 and positions.x < 1.0 and is_equal_approx(positions.x, positions.y), "Restart the stems together from the beginning")
	var fallback := recording.duplicate() as ShiftRecording
	fallback.instrumental = null
	transport.set_recording(fallback)
	_expect(transport.available() and not transport.uses_stems() and transport.duration() == fallback.audio.get_length(), "Fall back to the full recording if either stem is missing")
	transport.queue_free()
	# Godot processes the playback fade and releases its references on the mixer thread.
	await get_tree().create_timer(0.1).timeout


func _record_music(music: AdaptiveMusic, judgment: ScoreManager.Judgment, time: float, count: int) -> void:
	for _index in count:
		music.record(judgment, time)


func _judge(chart: Beatmap, score: ScoreManager) -> InputJudge:
	var judge := InputJudge.new()
	judge.setup(chart)
	judge.settled.connect(func(_note: int, rating: ScoreManager.Judgment) -> void: score.record(rating))
	return judge


func _expect(ok: bool, message: String) -> void:
	if not ok:
		_failures += 1
		push_error(message)
