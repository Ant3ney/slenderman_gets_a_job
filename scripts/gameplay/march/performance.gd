extends "res://scripts/gameplay/duet_sequence.gd"

const Sheet := preload("res://scripts/gameplay/march/military_vocal_map.gd")
const Dialogue := preload("res://scripts/gameplay/march/dialogue.gd")
const Timeline := preload("res://scripts/gameplay/march/timeline.gd")
const Stage := preload("res://scripts/gameplay/march/staging.gd")
const WIND := preload("res://assets/audio/dialogue/night/wind.mp3")
const STEP := preload("res://assets/audio/dialogue/night/step.mp3")
const WOOD := preload("res://assets/audio/dialogue/tea/bowl.mp3")
const RELEASE := 173.74

@onready var _stage: Stage = $Stage
var _prior_time := -1.0


func setup(game: RhythmGameController) -> void:
	var start := Timeline.entrance(game.practice_movement) if game.practice else 0.0
	_stage.build()
	_setup_duet(game, start, RhythmDifficulty.MARCH_CHARTS, WIND)
	_highway.voice_labels = ["Step", "Shoulder", "Stride", "Mark"]
	_highway.solid_backing = true
	_highway.preview_seconds = 1.5


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_stage.speech(0, 0)


func warm_up() -> void:
	# Compile the changing lights, crowd, cables and flag under the curtain on WebGL.
	for i in [0, 3, 11, 17, 33, 40, 57, 59, 72, 84, 95, 103]:
		_stage.march(Sheet.TIMES[i] + 0.38)
		await RenderingServer.frame_post_draw
	_stage.speech(16, 0.6)
	await RenderingServer.frame_post_draw
	if _phase == Phase.OPENING:
		_stage.speech(0, 0)
	else:
		_stage.march(_entrance)


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_room.volume_db = 8.0
	_room.play()
	_begin(0)


func play_coda() -> void:
	stop()
	_phase = Phase.CODA
	_revealed = true
	_room.volume_db = -36.0
	_room.play()
	_begin(Dialogue.RETURN)


func _begin(index: int) -> void:
	_show_dialogue(index, Dialogue.LINES, false)
	_focus()
	_stage.speech(_cue, 0)
	set_process(true)


func _process(delta: float) -> void:
	var before := _elapsed
	_elapsed += delta
	match _cue:
		0:
			_steps(before, 0.48, lerpf(-19.0, 0.0, smoothstep(2.0, 8.0, _elapsed)), 2.0)
		11, 12:
			_steps(before, 0.68, -3.0)
			if _cue == 12:
				_room.volume_db = lerpf(8.0, -45.0, smoothstep(0, Dialogue.DURATIONS[12], _elapsed))
		Dialogue.RETURN:
			_room.volume_db = lerpf(-36.0, 6.0, smoothstep(0.0, 1.22, _elapsed))
			if before < 1.59 and _elapsed >= 1.59:
				_sound(WOOD, -11.0, 0.68)
		Dialogue.DEPARTURE:
			_steps(before, 0.42, -2.0 - 2.75 * _elapsed)
			_room.volume_db = lerpf(6.0, -42.0, smoothstep(6.2, 9.0, _elapsed))
	_stage.speech(_cue, _elapsed)
	if _elapsed >= Dialogue.DURATIONS[_cue] and not _voice.playing:
		_next()


func _steps(before: float, period: float, gain: float, after := 0.0) -> void:
	var step := floori((_elapsed - after) / period)
	if step >= 0 and step > floori((before - after) / period):
		_sound(STEP, gain, 0.72 if step % 2 else 0.84)


func _next() -> void:
	if not _revealed or _paused:
		return
	if _cue == Dialogue.RETURN - 1 or _cue == Dialogue.DEPARTURE:
		_finish_scene()
	else:
		_begin(_cue + 1)


func _skip_scene() -> void:
	if _revealed and not _paused:
		_finish_scene()


func _perform() -> void:
	_next()


func _prompt() -> void:
	pass


func reset() -> void:
	super.reset()
	_prior_time = -1.0


func sync(seconds: float) -> void:
	var i := _stage.march(maxf(_entrance, seconds))
	var counting := seconds < _entrance
	_lyric.text = Sheet.LINES[i] if i >= 0 and not counting else ""
	_singer.text = Sheet.singer(i)
	_words.visible = _cc.button_pressed and not _lyric.text.is_empty()
	if _prior_time < RELEASE and seconds >= RELEASE and seconds - _prior_time < 0.3:
		_sound(STEP, -1.0, 0.52)
	_prior_time = seconds
	if not _faded and seconds >= _fade_at:
		_faded = true
		rhythm_visibility_changed.emit(false, _fade_at)
