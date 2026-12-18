extends "res://scripts/gameplay/duet_sequence.gd"

const Sheet := preload("res://scripts/gameplay/creed/cue_sheet.gd")
const Timeline := preload("res://scripts/gameplay/creed/timeline.gd")
const Dialogue := preload("res://scripts/gameplay/creed/dialogue.gd")
const Stage := preload("res://scripts/gameplay/creed/staging.gd")
const WIND := preload("res://assets/audio/dialogue/night/wind.mp3")
const STEP := preload("res://assets/audio/dialogue/night/step.mp3")

@onready var _stage: Stage = $Stage


func setup(game: RhythmGameController) -> void:
	var start := Timeline.entrance(game.practice_movement) if game.practice else 0.0
	_stage.build()
	_setup_duet(game, start, RhythmDifficulty.CREED_CHARTS, WIND)
	_highway.voice_labels = ["Low", "Turn", "Answer", "Final"]
	_highway.solid_backing = true
	_highway.preview_seconds = 1.5


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_stage.dialogue(false, 0, 0, 0)


func warm_up() -> void:
	# The whisper and the front rank each introduce a WebGL light combination.
	for t in [15.71, 52.72]:
		_stage.sing(t)
		await RenderingServer.frame_post_draw
	for i in [0, 18, 26, 72, 85, 90, 96, 152, 186]:
		_stage.sing(Sheet.TIMES[i] + 0.4)
		await RenderingServer.frame_post_draw
	if _phase == Phase.OPENING:
		_stage.dialogue(false, 0, 0, 0)
	else:
		sync(maxf(0, _entrance - 3.0))


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_room.volume_db = 9.0
	_room.play()
	_begin(0)


func play_coda() -> void:
	stop()
	_phase = Phase.CODA
	_revealed = true
	_room.volume_db = -40.0
	_room.play()
	_begin(Dialogue.RETURN)


func _begin(cue: int) -> void:
	_show_dialogue(cue, Dialogue.LINES, cue == Dialogue.READINESS)
	_prompt()
	_focus()
	_pose()
	set_process(true)


func _prompt() -> void:
	if not _waiting:
		return
	var keys := PackedStringArray()
	for i in Beatmap.LANE_COUNT:
		keys.append(GamePrefs.active_lane_label(i))
	_action.text = "Ready     " + "   ".join(keys)


func _pose() -> void:
	_stage.dialogue(_phase == Phase.CODA, Dialogue.progress(_cue, _elapsed),
		Dialogue.clock(_cue, _elapsed), Dialogue.mouth(_cue, _elapsed))


func _process(delta: float) -> void:
	var before := _elapsed
	_elapsed += delta
	match _cue:
		0, 10:
			var interval := 0.52 if _cue == 0 else 0.42
			var step := floori(_elapsed / interval)
			if step > floori(before / interval):
				var gain := lerpf(-12.0, 0.0, _elapsed / 2.9) if _cue == 0 else -3.5 * _elapsed
				_sound(STEP, gain, 0.83 if step % 2 else 0.96)
		Dialogue.READINESS, Dialogue.EMPTY:
			_room.volume_db = lerpf(9.0, -40.0, smoothstep(0, Dialogue.DURATIONS[_cue], _elapsed))
		Dialogue.RETURN:
			_room.volume_db = lerpf(-40.0, 9.0, smoothstep(0, 1.5, _elapsed))
	_pose()
	if _elapsed >= Dialogue.DURATIONS[_cue] and not _voice.playing:
		_next()


func _next() -> void:
	if not _revealed or _paused:
		return
	if _cue in [Dialogue.READINESS, Dialogue.EMPTY]:
		_finish_scene()
	else:
		_begin(_cue + 1)


func _perform() -> void:
	if _waiting:
		_next()


func _skip_scene() -> void:
	if _revealed and not _paused:
		_finish_scene()


func sync(seconds: float) -> void:
	var i := _stage.sing(maxf(_entrance, seconds))
	var counting := seconds < _entrance
	_lesson.visible = counting
	if counting:
		_lesson.text = str(ceili(_entrance - seconds))
	_lyric.text = Sheet.LINES[i] if i >= 0 and not counting else ""
	_singer.text = Sheet.singer(i) if i >= 0 else ""
	_words.visible = _cc.button_pressed and not _lyric.text.is_empty()
	if not _faded and seconds >= _fade_at:
		_faded = true
		rhythm_visibility_changed.emit(false, _fade_at)
