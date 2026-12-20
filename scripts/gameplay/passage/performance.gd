extends ShiftSequence

enum Phase { OPENING, ARIA, CODA, STOPPED }

const Dialogue := preload("res://scripts/gameplay/passage/dialogue.gd")
const Sheet := preload("res://scripts/gameplay/passage/cue_sheet.gd")
const Staging := preload("res://scripts/gameplay/passage/staging.gd")
const ROOM := preload("res://assets/audio/dialogue/tea/room.mp3")
const TAP := preload("res://assets/audio/dialogue/bakery_bench_tap.mp3")
const CLINK := preload("res://assets/audio/dialogue/tea/bowl.mp3")
const CLIP := "res://assets/audio/dialogue/passage/%02d_%s.mp3"

@onready var _stage: Staging = $Stage
@onready var _voice: AudioStreamPlayer = $Voice
@onready var _room: AudioStreamPlayer = $Room
@onready var _effect: AudioStreamPlayer = $Effect

var _paused := false
var _fade_at := INF
var _faded := false
var _phase := Phase.OPENING
var _cue := Dialogue.TRAY
var _elapsed := 0.0
var _length := 0.0
var _gap := 0.0
var _revealed := false
var _controls := Control.new()
var _subtitle := Control.new()
var _speaker: Label
var _line: Label
var _lyric: Label
var _words: Panel
var _skip: Button
var _cc: Button


func setup(game: RhythmGameController) -> void:
	game._hud.compact_readouts = true
	game._highway.label_keyboard_notes = true
	if game._chart:
		_fade_at = game._chart.ends[0] + 0.7
		for ending in game._chart.ends:
			_fade_at = maxf(_fade_at, ending + 0.7)
	if game._judge:
		game._judge.configure_timing(game.playback_rate, game.chart_path in [
			RhythmDifficulty.WEIGHT_OF_A_NAME_CHARTS[RhythmDifficulty.Level.SUPER_EASY],
			RhythmDifficulty.WEIGHT_OF_A_NAME_CHARTS[RhythmDifficulty.Level.EASY],
		])
	_room.stream = ROOM.duplicate()
	_room.stream.loop = true
	_build_controls()


func _build_controls() -> void:
	for layer: Control in [_controls, _subtitle]:
		layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		BakeryUI.place(self, layer, BakeryUI.STAGE)
	var pause := BakeryUI.button("Pause")
	pause.pressed.connect(func() -> void: pause_requested.emit())
	BakeryUI.place(_controls, pause, Rect2(1137, 28, 113, 46))
	_skip = BakeryUI.button("Skip")
	_skip.pressed.connect(_skip_dialogue)
	BakeryUI.place(_controls, _skip, Rect2(1031, 28, 92, 46))
	entry = BakeryUI.button("Next")
	entry.pressed.connect(_advance)
	BakeryUI.place(_controls, entry, Rect2(925, 28, 92, 46))
	_cc = BakeryUI.button("CC")
	_cc.toggle_mode = true
	_cc.button_pressed = true
	_cc.tooltip_text = "Hide lyrics"
	_cc.toggled.connect(func(on: bool) -> void:
		_cc.tooltip_text = "Hide lyrics" if on else "Show lyrics"
		_words.visible = on and not _lyric.text.is_empty()
	)
	BakeryUI.place(self, _cc, Rect2(1169, 96, 77, 42))
	BakeryUI.link_vertical([pause, entry, _skip])
	BakeryUI.shade(_subtitle, Rect2(0, 461, 1280, 259), Color(BakeryUI.NIGHT, 0),
		Color(BakeryUI.NIGHT, 0.97), true)
	_speaker = BakeryUI.label(_subtitle, "", Rect2(90, 553, 1100, 39), 27, &"Accent", true)
	_line = BakeryUI.label(_subtitle, "", Rect2(160, 586, 960, 97), 31, &"Label", true)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words = BakeryUI.plaque(self, Rect2(914, 465, 332, 142))
	_lyric = BakeryUI.label(_words, "", Rect2(15, 5, 302, 132), 28, &"Label", true)
	_lyric.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	for label: Label in [_speaker, _line]:
		label.add_theme_constant_override(&"outline_size", 5)
		label.add_theme_color_override(&"font_outline_color", Color(BakeryUI.NIGHT, 0.86))
	_subtitle.hide()


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_controls.show()
	_skip.tooltip_text = "Skip opening"
	_begin(Dialogue.TRAY)


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_room.volume_db = 19
	_room.play()
	set_process(true)
	entry.grab_focus()


func _begin(cue: int) -> void:
	_cue = cue
	_elapsed = 0
	_gap = 0
	_subtitle.hide()
	_lyric.text = ""
	_speaker.text = ""
	_line.text = ""
	if cue < 0:
		_length = Dialogue.ACTION_TIME[cue]
	else:
		var row: Array = Dialogue.LINES[cue]
		_speaker.text = row[0]
		_line.text = row[1]
		_subtitle.show()
		var path := CLIP % [cue, _speaker.text.to_lower()]
		if ResourceLoader.exists(path):
			_voice.stream = load(path)
			_voice.volume_db = row[2]
			_voice.play()
			_length = maxf(_voice.stream.get_length(), 1.15)
		else:
			_length = maxf(1.6, _line.text.length() / 15.0)
		_gap = Dialogue.PAUSES.get(cue, 0.42)
	_stage.dialogue(_cue, 0, 0, _talking())


func _talking() -> bool:
	return _speaker.text == "Eli" and _voice.playing and not GamePrefs.reduced_motion


func _advance() -> void:
	if not _revealed or _paused or _phase not in [Phase.OPENING, Phase.CODA]:
		return
	_voice.stop()
	_effect.stop()
	if _cue in [Dialogue.RISE, Dialogue.EXIT]:
		_skip_dialogue()
	else:
		_begin(Dialogue.following(_cue))


func _skip_dialogue() -> void:
	if not _revealed or _paused or _phase not in [Phase.OPENING, Phase.CODA]:
		return
	_stop_dialogue()
	if _phase == Phase.CODA:
		coda_finished.emit()
	else:
		opening_finished.emit()


func _stop_dialogue() -> void:
	set_process(false)
	_revealed = false
	for player: AudioStreamPlayer in [_room, _voice, _effect]:
		player.stop()
		player.stream_paused = false
	_controls.hide()
	_subtitle.hide()
	_speaker.text = ""
	_line.text = ""


func show_song() -> void:
	_stop_dialogue()
	_phase = Phase.ARIA
	_cc.show()
	reset()


func reset() -> void:
	_faded = false
	_lyric.text = ""
	_words.hide()


func sync(seconds: float) -> void:
	_stage.aria(seconds)
	_lyric.text = Sheet.lyric(seconds)
	_words.visible = _cc.button_pressed and not _lyric.text.is_empty()
	if not _faded and seconds >= _fade_at:
		_faded = true
		rhythm_visibility_changed.emit(false, _fade_at)


func play_coda() -> void:
	_phase = Phase.CODA
	_revealed = true
	_controls.show()
	_words.hide()
	_cc.hide()
	_skip.tooltip_text = "Skip closing dialogue"
	_room.volume_db = -30
	_room.play()
	_begin(Dialogue.SILENCE)
	set_process(true)
	entry.grab_focus()


func _process(delta: float) -> void:
	var before := _elapsed
	_elapsed += delta
	if _cue == Dialogue.SILENCE:
		_room.volume_db = lerpf(-30, 15, minf(1, _elapsed / _length))
	_foley(before)
	_stage.dialogue(_cue, minf(_elapsed / _length, 1), _elapsed, _talking())
	if _elapsed >= _length and not _voice.playing:
		_gap -= delta
		if _gap <= 0:
			_advance()


func _foley(before: float) -> void:
	var at := -1.0
	match _cue:
		Dialogue.TRAY: at = 1.04
		Dialogue.ARRIVAL: at = 1.94
		Dialogue.JOIN: at = 1.51
		Dialogue.CLATTER: at = 1.39
		Dialogue.EXIT: at = 5.74
	if before < at and _elapsed >= at:
		var tray := _cue in [Dialogue.CLATTER, Dialogue.TRAY]
		_effect.stream = CLINK if tray else TAP
		_effect.volume_db = -5 if tray else -9
		_effect.pitch_scale = 0.83 if tray else 0.7
		_effect.play()


func _unhandled_input(event: InputEvent) -> void:
	if not _paused and _phase == Phase.ARIA and event is InputEventKey:
		if event.pressed and not event.echo and event.keycode == KEY_C:
			_cc.button_pressed = not _cc.button_pressed
			get_viewport().set_input_as_handled()


func set_paused(paused: bool) -> void:
	_paused = paused
	for player: AudioStreamPlayer in [_room, _voice, _effect]:
		player.stream_paused = paused
	set_process(not paused and _revealed)
	if not paused and _controls.visible:
		entry.grab_focus()


func stop() -> void:
	_phase = Phase.STOPPED
	_stop_dialogue()
	_cc.hide()
	_words.hide()
