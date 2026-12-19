extends "res://scripts/gameplay/duet_sequence.gd"

const Sheet := preload("res://scripts/gameplay/courtroom/courtroom_vocal_map.gd")
const Dialogue := preload("res://scripts/gameplay/courtroom/dialogue.gd")
const Stage := preload("res://scripts/gameplay/courtroom/staging.gd")
const STREET := preload("res://assets/audio/dialogue/bakery_street.mp3")
const TAP := preload("res://assets/audio/dialogue/bakery_bench_tap.mp3")
const BOWL := preload("res://assets/audio/dialogue/tea/bowl.mp3")
const ROOM := preload("res://assets/audio/dialogue/tea/room.mp3")
const STEP := preload("res://assets/audio/dialogue/night/step.mp3")
const GAVEL := preload("res://assets/audio/dialogue/courtroom/gavel.wav")
const DOORS := preload("res://assets/audio/dialogue/courtroom/doors.wav")

@onready var _stage: Stage = $Stage
var _previous := -1.0


func setup(game: RhythmGameController) -> void:
	_stage.build()
	var start: float = Sheet.ACTS[game.practice_movement] if game.practice else 0.0
	_setup_duet(game, start, RhythmDifficulty.COURTROOM_CHARTS, STREET)
	_highway.voice_labels = NoteHighway.LANE_ACTIONS
	_highway.solid_backing = true
	_highway.preview_seconds = 1.5
	if game._chart:
		_fade_at = game._chart.ends[-1] + 0.85
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.size.y = 100
	_lyric.add_theme_font_size_override(&"font_size", 25)
	_lyric.size.y = 95
	_words.size.y = 149


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_stage.speech(0, 0)


func warm_up() -> void:
	# WebGL compiles each lighting and transparency variant on its first draw.
	_stage.speech(Dialogue.ESCORT, 2.0)
	await RenderingServer.frame_post_draw
	for id in ["J1.10", "M.03", "M.06", "B.01B", "B.03C", "F.02C", "F.05F"]:
		var i := Sheet.IDS.find(id)
		_stage.perform(Sheet.TIMES[i] + 0.2)
		await RenderingServer.frame_post_draw
	if _phase == Phase.OPENING:
		_stage.speech(0, 0)
	else:
		_stage.perform(_entrance)


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_begin(0)


func _begin(index: int) -> void:
	_show_dialogue(index, Dialogue.LINES, false)
	_stage.speech(index, 0)
	match index:
		0, Dialogue.COURT:
			_room.stream = (STREET if index == 0 else ROOM).duplicate()
			_room.stream.loop = true
			_room.volume_db = -18 if index == 0 else 9
			_room.play()
		9:
			_room.volume_db = -29
		Dialogue.WINDOW:
			_room.volume_db = -6
			_sound(TAP, 0, 0.78)
		Dialogue.POLICE:
			_room.volume_db = -12
		Dialogue.APRON:
			_sound(BOWL, -10, 0.86)
	_focus()
	set_process(true)


func _process(delta: float) -> void:
	var before := _elapsed
	_elapsed += delta
	if _cue < Dialogue.WINDOW:
		var contact := Dialogue.clock(_cue, _elapsed) - 0.30
		if floori((contact - delta) / 1.2) < floori(contact / 1.2):
			_sound(TAP, -18 if _cue == 9 else -12, 0.73)
	elif _cue == Dialogue.ESCORT:
		if floori(before / 0.56) < floori(_elapsed / 0.56):
			_sound(STEP, -1, 0.84)
	elif _cue == Dialogue.DURATIONS.size() - 1 and before < 0.51 and _elapsed >= 0.51:
		_sound(GAVEL, -8)
	_stage.speech(_cue, _elapsed)
	if _elapsed >= Dialogue.DURATIONS[_cue] and not _voice.playing:
		_next()


func _next() -> void:
	if not _revealed or _paused:
		return
	if _cue + 1 < Dialogue.DURATIONS.size():
		_begin(_cue + 1)
	else:
		_finish_scene()


func _skip_scene() -> void:
	if _revealed and not _paused:
		_finish_scene()


func _perform() -> void:
	_next()


func _prompt() -> void:
	pass


func reset() -> void:
	super.reset()
	_previous = -1.0
	_effect.stop()


func sync(seconds: float) -> void:
	var i := _stage.perform(maxf(_entrance, seconds))
	_lyric.text = Sheet.LINES[i] if i >= 0 and seconds >= _entrance else ""
	_singer.text = Sheet.singer(i)
	_words.visible = _cc.button_pressed and not _lyric.text.is_empty()
	if _previous >= 0 and seconds - _previous < 0.3 and _previous < Sheet.ACTS[1] and seconds >= Sheet.ACTS[1]:
		_sound(DOORS, -5.0)
	_previous = seconds
	if not _faded and seconds >= _fade_at:
		_faded = true
		rhythm_visibility_changed.emit(false, _fade_at)
