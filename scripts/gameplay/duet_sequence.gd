@abstract
extends ShiftSequence

enum Phase { STOPPED, OPENING, SONG, CODA }

@onready var _voice: AudioStreamPlayer = $Voice
@onready var _effect: AudioStreamPlayer = $Effect
@onready var _room: AudioStreamPlayer = $Room

var _phase := Phase.STOPPED
var _paused := false
var _revealed := false
var _cue: int
var _elapsed := 0.0
var _waiting := false
var _highway: NoteHighway
var _fade_at := INF
var _faded := false
var _entrance := 0.0
var _controls := Control.new()
var _subtitle := Control.new()
var _speaker: Label
var _line: Label
var _skip: Button
var _action: Button
var _cc: Button
var _words: Panel
var _singer: Label
var _lyric: Label
var _lesson: Label


@abstract func _next() -> void
@abstract func _prompt() -> void
@abstract func _perform() -> void
@abstract func _skip_scene() -> void


func _setup_duet(game: RhythmGameController, entrance: float, charts: Dictionary, room: AudioStreamMP3) -> void:
	_highway = game._highway
	_highway.duet = true
	_highway.label_keyboard_notes = true
	game._hud.compact_readouts = true
	game._hud.duet = true
	_entrance = entrance
	if _entrance > 0.0:
		game.scoring_start = _entrance
		game._transport.start_offset = _entrance - 3.0
	if game._chart:
		_fade_at = game._chart.times[-1] + 0.85
	if game._judge:
		game._judge.configure_timing(game.playback_rate, game.chart_path in [
			charts.get(RhythmDifficulty.Level.SUPER_EASY, ""),
			charts[RhythmDifficulty.Level.EASY],
		])
	_room.stream = room.duplicate()
	_room.stream.loop = true
	_build_controls()
	GamePrefs.bindings_changed.connect(_prompt)
	ControllerInput.prompts_changed.connect(_prompt)


func _build_controls() -> void:
	for layer: Control in [_controls, _subtitle]:
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		BakeryUI.place(self, layer, BakeryUI.STAGE)
	var pause := BakeryUI.button("Pause")
	pause.pressed.connect(func() -> void: pause_requested.emit())
	BakeryUI.place(_controls, pause, Rect2(1137, 28, 113, 46))
	_skip = BakeryUI.button("Skip")
	_skip.pressed.connect(_skip_scene)
	BakeryUI.place(_controls, _skip, Rect2(1009, 28, 114, 46))
	entry = BakeryUI.button("Next")
	entry.pressed.connect(_next)
	BakeryUI.place(_controls, entry, Rect2(852, 28, 143, 46))
	_action = BakeryUI.button("")
	_action.pressed.disconnect(GamePrefs.play_click)
	_action.pressed.connect(_perform)
	BakeryUI.place(_controls, _action, Rect2(424, 596, 432, 63))
	BakeryUI.link_vertical([entry, _action, _skip, pause])

	BakeryUI.shade(_subtitle, Rect2(0, 475, 1280, 245), Color(BakeryUI.NIGHT, 0),
		Color(BakeryUI.NIGHT, 0.96), true)
	_speaker = BakeryUI.label(_subtitle, "", Rect2(90, 548, 1100, 40), 26, &"Accent", true)
	_line = BakeryUI.label(_subtitle, "", Rect2(90, 588, 1100, 67), 36, &"Label", true)
	_lesson = BakeryUI.label(self, "", Rect2(360, 373, 560, 52), 31, &"Label", true)
	for label: Label in [_speaker, _line, _lesson]:
		label.add_theme_constant_override(&"outline_size", 6)
		label.add_theme_color_override(&"font_outline_color", Color(BakeryUI.NIGHT, 0.93))

	_words = BakeryUI.plaque(self, Rect2(906, 492, 348, 138))
	_singer = BakeryUI.label(_words, "", Rect2(12, 10, 324, 32), 22, &"Accent", true)
	_lyric = BakeryUI.label(_words, "", Rect2(12, 40, 324, 85), 29, &"Label", true)
	_lyric.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_cc = BakeryUI.button("CC")
	_cc.toggle_mode = true
	_cc.button_pressed = true
	_cc.tooltip_text = "Hide lyrics"
	_cc.toggled.connect(func(on: bool) -> void:
		_cc.tooltip_text = "Hide lyrics" if on else "Show lyrics"
		_words.visible = on and not _lyric.text.is_empty()
	)
	BakeryUI.place(self, _cc, Rect2(1169, 96, 77, 42))


func _show_dialogue(cue: int, lines: Dictionary, waiting: bool, last := false) -> void:
	_voice.stop()
	_cue = cue
	_elapsed = 0.0
	_controls.show()
	_waiting = waiting
	_action.visible = _waiting and not theater
	entry.visible = not _waiting and not (last and theater)
	entry.text = "Continue" if last else "Next"
	_skip.visible = not _waiting and not last
	_skip.text = "Skip"
	_subtitle.visible = lines.has(cue)
	if _subtitle.visible:
		var row: Array = lines[cue]
		_speaker.text = row[0]
		_line.text = row[1]
		_voice.stream = row[2]
		_voice.volume_db = row[3]
		_voice.play()


func _focus() -> void:
	if _action.visible:
		_action.grab_focus()
	elif entry.visible:
		entry.grab_focus()


func _sound(clip: AudioStream, gain: float, pitch := 1.0) -> void:
	_effect.stream = clip
	_effect.volume_db = gain
	_effect.pitch_scale = pitch
	_effect.play()


func _finish_scene() -> void:
	var closing := _phase == Phase.CODA
	stop()
	if closing:
		coda_finished.emit()
	else:
		opening_finished.emit()


func show_song() -> void:
	stop()
	_phase = Phase.SONG
	_cc.show()
	reset()


func reset() -> void:
	_faded = false
	_lyric.text = ""
	_words.hide()
	_lesson.hide()
	_highway.guide_lane(-1)


func _unhandled_input(event: InputEvent) -> void:
	if not _paused and _phase == Phase.SONG and event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_C:
			_cc.button_pressed = not _cc.button_pressed
			get_viewport().set_input_as_handled()


func set_paused(paused: bool) -> void:
	_paused = paused
	for player: AudioStreamPlayer in [_room, _voice, _effect]:
		player.stream_paused = paused
	set_process(not paused and _revealed)
	if not paused and _revealed:
		_focus()


func stop() -> void:
	set_process(false)
	_phase = Phase.STOPPED
	_revealed = false
	_waiting = false
	for player: AudioStreamPlayer in [_room, _voice, _effect]:
		player.stop()
		player.stream_paused = false
	_controls.hide()
	_subtitle.hide()
	_words.hide()
	_cc.hide()
	_lesson.hide()
