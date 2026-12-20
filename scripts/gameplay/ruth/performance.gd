extends "res://scripts/gameplay/duet_sequence.gd"

const Score := preload("res://scripts/gameplay/ruth/ruth_score.gd")
const Stage := preload("res://scripts/gameplay/ruth/staging.gd")
const Audio := preload("res://scripts/gameplay/ruth/ruth_audio.gd")
const STARTS := [0.0, Score.LINES[5][0], Score.LINES[10][0], Score.LINES[15][0],
	Score.LINES[20][0], Score.LINES[25][0], Score.CODA[0]]

@onready var _stage: Stage = $Stage
var _mix := Audio.new()


func setup(game: RhythmGameController) -> void:
	_stage.build()
	_setup_duet(game, STARTS[game.practice_movement] if game.practice else 0.0,
		RhythmDifficulty.RUTH_CHARTS, Audio.ROOM)
	_mix.setup(_voice, _room, _effect, game.playback_rate)
	_highway.voice_labels = NoteHighway.LANE_ACTIONS
	_highway.solid_backing = true
	_highway.preview_seconds = 1.5
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_line.size.y = 100
	_lyric.add_theme_font_size_override(&"font_size", 25)
	_lyric.size.y = 95
	_words.size.y = 149


func warm_up() -> void:
	for seconds: float in [Score.LINES[29][0], Score.CODA[5], _entrance]:
		_stage.perform(seconds)
		await RenderingServer.frame_post_draw
	if _phase == Phase.OPENING:
		_stage.dialogue(false, 0, 0)


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_stage.dialogue(false, 0, 0)


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_begin(0)


func play_coda() -> void:
	stop()
	_phase = Phase.CODA
	_revealed = true
	_begin(0)


func _begin(i: int) -> void:
	_show_dialogue(i, Audio.OUT if _phase == Phase.CODA else Audio.PRE, false)
	_focus()
	set_process(true)
	_speech()


func _speech() -> void:
	var out := _phase == Phase.CODA
	var at := _stage.dialogue(out, _cue, _elapsed)
	if not out and _subtitle.visible and _elapsed > _voice.stream.get_length() + 0.55:
		_subtitle.hide()
	_mix.dialogue(out, at)


func _process(delta: float) -> void:
	_elapsed += delta
	var times := Audio.OUT_TIMES if _phase == Phase.CODA else Audio.PRE_TIMES
	if _elapsed >= times[_cue] and not _voice.playing:
		_next()
	else:
		_speech()


func _next() -> void:
	if not _revealed or _paused:
		return
	var times := Audio.OUT_TIMES if _phase == Phase.CODA else Audio.PRE_TIMES
	if _cue + 1 < times.size():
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


func set_paused(paused: bool) -> void:
	_mix.paused = paused
	super(paused)


func sync(seconds: float) -> void:
	if _phase == Phase.SONG:
		_mix.sync(seconds)
	var line := _stage.perform(seconds)
	_lyric.text = Score.LINES[line][2] if line >= 0 and seconds >= _entrance else ""
	_singer.text = "Ruth" if line < 20 else "Bakery ensemble"
	_words.visible = _cc.button_pressed and not _lyric.text.is_empty()
