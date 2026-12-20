extends ShiftSequence

enum Phase { OPENING, SONG, CODA }

const Dialogue := preload("res://scripts/gameplay/tea/dialogue.gd")
const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")
const Stage := preload("res://scripts/gameplay/tea/staging.gd")
const Bench := preload("res://scripts/gameplay/tea/workbench.gd")
const LINE_GAP := 0.22
const COUNT_IN := 3.0

var _game: RhythmGameController
var _stage := Stage.new()
var _bench := Bench.new()
var _inset: Panel
var _ticket: Label
var _count: Label
var _captions: Button
var _subtitles: Panel
var _speaker: Label
var _line: Label
var _skip: Button
var _next: Button
var _voice := AudioStreamPlayer.new()
var _room := AudioStreamPlayer.new()
var _effect := AudioStreamPlayer.new()
var _wait := Timer.new()
var _phase := Phase.OPENING
var _lines: Array
var _index := -1
var _elapsed := 0.0
var _duration := 1.0
var _cue := 0
var _shot_time := 0.0
var _onsets := PackedFloat64Array()
var _first_note := 0.0
var _fade_at := INF
var _misses := 0
var _guide := -1
var _theater_note := 0
var _paused := false


func setup(game: RhythmGameController) -> void:
	_game = game
	game._hud.compact_readouts = true
	game._highway.label_keyboard_notes = true
	for row: Array in Sheet.LINES:
		_onsets.append(row[0])
	if game.practice and game.practice_movement > 0:
		game.scoring_start = _onsets[game.practice_movement * 30] - 0.2
		game._transport.start_offset = game.scoring_start - COUNT_IN
	if game._chart:
		var chart := game._chart
		_first_note = chart.times[chart.times.bsearch(game.scoring_start)]
		_fade_at = chart.ends[-1] + 0.8
	if game._judge:
		var story := game.chart_path in [
			RhythmDifficulty.TAKE_IT_EASY_CHARTS[RhythmDifficulty.Level.SUPER_EASY],
			RhythmDifficulty.TAKE_IT_EASY_CHARTS[RhythmDifficulty.Level.EASY]
		]
		game._judge.configure_timing(game.playback_rate, story)
		game._judge.struck.connect(_work)
		game._judge.settled.connect(_settled)
	add_child(_stage)
	add_child(_bench)
	_inset = BakeryUI.plaque(self, Rect2(930, 472, 320, 218))
	BakeryUI.art(_inset, _bench.get_texture(), Rect2(4, 4, 312, 176))
	_ticket = BakeryUI.label(_inset, "", Rect2(6, 180, 308, 36), 21, &"Label", true)
	_count = BakeryUI.label(self, "", Rect2(550, 356, 180, 77), 54, &"Heading", true)
	_count.add_theme_constant_override(&"outline_size", 6)
	_count.add_theme_color_override(&"font_outline_color", BakeryUI.NIGHT)
	_make_controls()
	for player in [_voice, _room, _effect]:
		player.bus = &"SFX"
		add_child(player)
	_room.stream = preload("res://assets/audio/dialogue/tea/room.mp3").duplicate()
	_room.stream.loop = true
	_room.volume_db = 17.0
	add_child(_wait)
	_wait.one_shot = true
	_wait.timeout.connect(_advance)
	_voice.finished.connect(func() -> void: _wait.start(LINE_GAP))


func _make_controls() -> void:
	entry = BakeryUI.button("Pause")
	BakeryUI.place(self, entry, Rect2(1127, 31, 119, 52))
	entry.pressed.connect(func() -> void: pause_requested.emit())
	_skip = BakeryUI.button("Skip")
	BakeryUI.place(self, _skip, Rect2(1025, 36, 86, 42))
	_skip.pressed.connect(_end_dialogue)
	_next = BakeryUI.button("Next")
	BakeryUI.place(self, _next, Rect2(921, 36, 88, 42))
	_next.pressed.connect(_advance)
	BakeryUI.link_vertical([entry, _skip, _next])
	_captions = BakeryUI.button("CC")
	_captions.toggle_mode = true
	_captions.button_pressed = true
	_captions.tooltip_text = "Hide lyrics"
	BakeryUI.place(self, _captions, Rect2(1169, 96, 77, 42))
	_captions.toggled.connect(func(enabled: bool) -> void:
		_captions.tooltip_text = "Hide lyrics" if enabled else "Show lyrics"
		_subtitles.visible = enabled and not _line.text.is_empty()
	)
	_subtitles = BakeryUI.plaque(self, Rect2(196, 558, 888, 128))
	_speaker = BakeryUI.label(_subtitles, "", Rect2(20, 8, 848, 28), 22, &"Accent")
	_line = BakeryUI.label(_subtitles, "", Rect2(20, 35, 848, 82), 26)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func prepare_opening() -> void:
	stop()
	_prepare_dialogue(Phase.OPENING)
	_skip.disabled = true
	_next.disabled = true


func _prepare_dialogue(phase: Phase) -> void:
	_phase = phase
	_lines = Dialogue.OPENING if phase == Phase.OPENING else Dialogue.CLOSING
	_index = -1
	_shot_time = 0.0
	_stage.frame_dialogue(_lines[0][0], "", 0, 0.0, 0.0, false)
	_skip.tooltip_text = "Skip opening" if phase == Phase.OPENING else "Skip closing dialogue"
	entry.show()
	_next.show()
	_skip.show()
	_captions.hide()
	_inset.hide()
	_count.hide()
	_subtitles.hide()
	_subtitles.size = Vector2(888, 128)
	_subtitles.position = Vector2(196, 558)
	_speaker.size.x = 848
	_line.size.x = 848


func reveal_opening() -> void:
	if _index < 0 and not _paused:
		_begin_dialogue()


func play_coda() -> void:
	_prepare_dialogue(Phase.CODA)
	_begin_dialogue()
	_effect.stream = preload("res://assets/audio/dialogue/tea/pour.mp3")
	_effect.volume_db = 0.0
	_effect.play()
	_next.grab_focus()


func _begin_dialogue() -> void:
	_next.disabled = false
	_skip.disabled = false
	_room.play()
	_advance()
	set_process(true)


func _advance() -> void:
	if _paused or _phase == Phase.SONG:
		return
	_wait.stop()
	_voice.stop()
	_index += 1
	if _index >= _lines.size():
		if _phase == Phase.OPENING:
			_effect.stream = preload("res://assets/audio/dialogue/tea/bowl.mp3")
			_effect.volume_db = -1.0
			_effect.play()
		_end_dialogue()
		return
	var row: Array = _lines[_index]
	_elapsed = 0.0
	_cue += 1
	if _index == 0 or _stage.shot != row[0]:
		_cue = 0
		_shot_time = 0.0
	_caption(row[1], row[2])
	if row[3] == "":
		_wait.start(row[4])
	elif ResourceLoader.exists(row[3]):
		_voice.stream = load(row[3])
		_voice.volume_db = row[4]
		_voice.play()
	else:
		_wait.start(maxf(1.6, _line.text.length() / 16.0))
	_duration = _voice.stream.get_length() if _voice.playing else _wait.wait_time
	_stage.frame_dialogue(row[0], row[1], _cue, _shot_time, 0.0, _voice.playing)


func _process(delta: float) -> void:
	_elapsed += delta
	_shot_time += delta
	_stage.frame_dialogue(_stage.shot, _speaker.text, _cue, _shot_time,
		clampf(_elapsed / _duration, 0.0, 1.0), _voice.playing)


func _end_dialogue() -> void:
	if _paused or _phase == Phase.SONG:
		return
	_stop_dialogue()
	if _phase == Phase.OPENING:
		opening_finished.emit()
	else:
		coda_finished.emit()


func _stop_dialogue() -> void:
	set_process(false)
	_wait.stop()
	_voice.stop()
	_room.stop()
	_skip.hide()
	_next.hide()
	entry.hide()
	_subtitles.hide()


func show_song() -> void:
	_stop_dialogue()
	_phase = Phase.SONG
	_captions.show()
	_subtitles.position = Vector2(32, 409)
	_subtitles.size = Vector2(362, 140)
	_speaker.size.x = 322
	_line.size.x = 322
	reset()


func reset() -> void:
	_index = -2
	_bench.reset()
	_theater_note = 0
	_misses = 0
	_set_guide(-1)
	_count.hide()
	_caption("", "")
	rhythm_visibility_changed.emit(true, -RhythmGameController.HIGHWAY_FADE_SECONDS)


func sync(seconds: float) -> void:
	var current := _onsets.bsearch(seconds, false) - 1
	var singing: bool = current >= 0 and seconds < Sheet.LINES[current][1]
	if current != _index or (not singing and not _line.text.is_empty()):
		_index = current
		if singing:
			var row: Array = Sheet.LINES[current]
			_caption(row[2], row[3])
		else:
			_caption("", "")
		_ticket.text = Stage.order_at(current)
	_stage.frame_song(seconds, current, singing)
	var working := seconds < _fade_at
	if working != _game._rhythm_visible:
		rhythm_visibility_changed.emit(working, _fade_at if not working else seconds - 1.0)
	_inset.visible = working
	if working:
		if theater and _game._chart:
			var chart := _game._chart
			while _theater_note < chart.size() and chart.times[_theater_note] <= seconds:
				_bench.strike(chart.lanes[_theater_note], chart.times[_theater_note], chart.ends[_theater_note])
				_theater_note += 1
		_bench.frame(seconds, current >= 109)
		var until := _first_note - seconds
		_count.visible = not theater and until > 0.0 and until <= COUNT_IN
		if _count.visible:
			_count.text = str(ceili(until))
		if _misses >= 3:
			_guide_next_note(seconds)


func _caption(speaker: String, words: String) -> void:
	_speaker.text = speaker
	_line.text = words
	_subtitles.visible = not words.is_empty() and (_phase != Phase.SONG or _captions.button_pressed)


func _work(lane: int, _rating: ScoreManager.Judgment) -> void:
	var now := _game._clock.sample()
	_bench.strike(lane, now, _game._judge.hold_end(lane, now))
	_misses = 0
	_set_guide(-1)


func _settled(_note: int, rating: ScoreManager.Judgment) -> void:
	if rating == ScoreManager.Judgment.MISS:
		_misses += 1


func _guide_next_note(seconds: float) -> void:
	var chart := _game._chart
	var next := chart.times.bsearch(seconds)
	var approaching := next < chart.size() and chart.times[next] - seconds < NoteRenderer.APPROACH
	_set_guide(chart.lanes[next] if approaching else -1)


func _set_guide(lane: int) -> void:
	if _guide == lane:
		return
	_guide = lane
	_game._highway.guide_lane(lane)


func set_paused(paused: bool) -> void:
	_paused = paused
	_wait.paused = paused
	for player in [_voice, _room, _effect]:
		player.stream_paused = paused
	set_process(not paused and _phase != Phase.SONG and _index >= 0)
	if not paused and _next.visible and not _next.disabled:
		_next.grab_focus()


func stop() -> void:
	_stop_dialogue()
	_effect.stop()
	_set_guide(-1)
