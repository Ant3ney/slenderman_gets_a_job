extends "res://scripts/gameplay/duet_sequence.gd"

const Sheet := preload("res://scripts/gameplay/night/cue_sheet.gd")
const Dialogue := preload("res://scripts/gameplay/night/dialogue.gd")
const Stage := preload("res://scripts/gameplay/night/staging.gd")
const Vocals := preload("res://scripts/gameplay/night/vocals.gd")
const SECTIONS := [0, 5, 8, 11, 12]
const WIND := preload("res://assets/audio/dialogue/night/wind.mp3")
const STEP := preload("res://assets/audio/dialogue/night/step.mp3")
const TRAY := preload("res://assets/audio/dialogue/tea/bowl.mp3")
const WIND_DB := 10.0

@onready var _stage: Stage = $Stage

var _hud: RhythmHUD
var _beat := -1
var _foot := 0
var _last_song_time := -1.0


func setup(game: RhythmGameController) -> void:
	var start: float = Sheet.STARTS[SECTIONS[game.practice_movement]] if game.practice else 0.0
	_stage.build()
	_hud = game._hud
	_setup_duet(game, start, RhythmDifficulty.NIGHT_CHARTS, WIND)
	_highway.voice_labels = ["Tenor pulse", "Tenor return", "Bass pulse", "Bass return"]


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_stage.show_cue(-1, 0, 0, 0)


func warm_up() -> void:
	# The two bass close-ups and the retreat reveal different sets of lights
	# in WebGL. Compile them under the curtain before the first scored tap.
	for t: float in [13.0, 59.335, 65.78, 83.0, 88.28, 88.46, 88.64, 150.0, 177.2, 180.865]:
		_stage.show_cue(Sheet.phrase(t), Sheet.progress(t), t, Vocals.mouth(t))
		await RenderingServer.frame_post_draw
	if _phase == Phase.OPENING:
		_stage.show_cue(-1, 0, 0, 0)
	else:
		sync(maxf(0, _entrance - 3.0))


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_room.volume_db = WIND_DB
	_room.play()
	_begin(-1)


func play_coda() -> void:
	stop()
	_phase = Phase.CODA
	_revealed = true
	_room.volume_db = -40.0
	_room.play()
	_begin(15)


func _begin(cue: int) -> void:
	_show_dialogue(cue, Dialogue.LINES, Dialogue.ACTIONS.has(cue))
	_foot = 0
	if cue == 21:
		_controls.hide()
	_stage_dialogue(0)
	_prompt()
	_focus()
	set_process(true)


func _prompt() -> void:
	if _waiting:
		var action: Array = Dialogue.ACTIONS[_cue]
		_action.text = "%s   ·   %s" % [GamePrefs.active_lane_label(action[0]), action[1]]


func _perform() -> void:
	if not _waiting or _paused:
		return
	_waiting = false
	_elapsed = 0.0
	_action.hide()


func _stage_dialogue(p: float) -> void:
	_stage.show_cue(_cue, p, _elapsed, Dialogue.mouth(_cue, _elapsed))


func _process(delta: float) -> void:
	var before := _elapsed
	_elapsed += delta
	if _waiting:
		_stage_dialogue(0)
		if _elapsed >= (3.0 if _cue == -10 else 5.0):
			_perform()
		return
	var p := minf(1.0, _elapsed / Dialogue.DURATIONS[_cue])
	match _cue:
		-1:
			if before < 0.72 and _elapsed >= 0.72:
				_sound(TRAY, -15, 0.86)
		-2:
			_steps(p * 8.0, 4.0)
		-13:
			_room.volume_db = lerpf(WIND_DB, -40, smoothstep(0.6, 1.0, p))
		15:
			_room.volume_db = lerpf(-40, WIND_DB, smoothstep(0, 0.52, p))
		17:
			_steps(smoothstep(0.51, 0.82, p) * 2.0, 1.0)
		20:
			var walk := 20.0 * minf(1, p / 0.84) + 4.0 * maxf(0, (p - 0.84) / 0.16)
			_steps(walk, 4.0 - 19.0 * smoothstep(0.5, 1.0, p))
		21:
			_room.volume_db = lerpf(WIND_DB, -40, smoothstep(0.54, 1.0, p))
	_stage_dialogue(p)
	if p >= 1.0 and not _voice.playing:
		_next()


func _steps(phase: float, gain: float) -> void:
	var foot := floori(phase + 0.16)
	if foot > _foot:
		_sound(STEP, gain, 0.94 if foot % 2 == 0 else 1.07)
	_foot = foot


func _next() -> void:
	if not _revealed or _paused or _waiting:
		return
	if _cue == -13 or _cue == 21:
		_finish_scene()
	else:
		_begin(_cue - 1 if _cue < 0 else _cue + 1)


func _skip_scene() -> void:
	if _revealed and not _paused:
		_finish_scene()


func _input(event: InputEvent) -> void:
	if theater or not _waiting or _paused or event.is_echo():
		return
	var lane: int = Dialogue.ACTIONS[_cue][0]
	if event.is_action_pressed(GamePrefs.RHYTHM_ACTIONS[lane]) or event.is_action_pressed(&"ui_up"):
		_perform()
		get_viewport().set_input_as_handled()


func reset() -> void:
	super()
	_pulse(-1)
	_last_song_time = -1.0
	_effect.stop()


func _pulse(beat: int) -> void:
	if beat != _beat:
		_beat = beat
		_highway.guide_lane([2, 3, 3, 3, 2, 2][beat] if beat >= 0 else -1)
		queue_redraw()


func _draw() -> void:
	if _beat < 0:
		return
	for i in 3:
		var pos := Vector2(616 + i * 24, 394)
		draw_circle(pos, 8, BakeryUI.NIGHT, true, -1, true)
		var active := i == _beat % 3
		draw_circle(pos, 5, NoteHighway.CATCH, active, -1.0 if active else 1.5, true)


func sync(seconds: float) -> void:
	var time := maxf(seconds, _entrance)
	var q := Sheet.phrase(time)
	var line := Sheet.line(time)
	var singing := line >= 0 and seconds >= _entrance and seconds < float(Sheet.ENDS[q][line])
	var p := Sheet.progress(time)
	_stage.show_cue(q, p, time, Vocals.mouth(time) if singing else 0.0)
	# A late miss with positive input calibration can otherwise hang over the admission.
	if q == 12 and line == 5:
		_hud.clear_feedback()
	_lyric.text = Sheet.LINES[q][line] if singing else ""
	_singer.text = "Freddy  ·  Bass" if q % 2 == 1 else "Accuser  ·  Tenor"
	_words.visible = _cc.button_pressed and singing
	_lesson.visible = seconds < _entrance
	if _lesson.visible:
		_lesson.text = str(ceili(_entrance - seconds))
	_pulse(Sheet.BEATS.bsearch(seconds, false) - 1 if time < Sheet.BEATS[6] else -1)
	if q == 14 and p < 0.6 and absf(seconds - _last_song_time) < 0.2:
		var walk := 3.0 * smoothstep(0.01, 0.2, p) + 4.0 * smoothstep(0.2, 0.41, p)
		_steps(walk + 3.0 * smoothstep(0.41, 0.59, p), -6.0 - 19.0 * p)
	else:
		_foot = 0
	_last_song_time = seconds
	if not _faded and seconds >= _fade_at:
		_faded = true
		rhythm_visibility_changed.emit(false, _fade_at)
