extends "res://scripts/gameplay/duet_sequence.gd"

const Sheet := preload("res://scripts/gameplay/confrontation/cue_sheet.gd")
const Dialogue := preload("res://scripts/gameplay/confrontation/dialogue.gd")
const Stage := preload("res://scripts/gameplay/confrontation/staging.gd")
const SECTIONS := [0, 9, 19, 27]
const BELL := preload("res://assets/audio/dialogue/bakery_doorbell.mp3")
const TAP := preload("res://assets/audio/dialogue/bakery_bench_tap.mp3")
const CLINK := preload("res://assets/audio/dialogue/tea/bowl.mp3")
const ROOM := preload("res://assets/audio/dialogue/tea/room.mp3")

@onready var _stage: Stage = $Stage

var _work_time := 0.0
var _assist := false


func setup(game: RhythmGameController) -> void:
	var start: float = Sheet.STARTS[SECTIONS[game.practice_movement]] if game.practice else 0.0
	_stage.build()
	_setup_duet(game, start, RhythmDifficulty.CONFRONTATION_CHARTS, ROOM)


func prepare_opening() -> void:
	stop()
	_phase = Phase.OPENING
	_assist = false
	_work_time = 0.0
	_stage.show_cue(Dialogue.FIRST, 0, 0, GamePrefs.reduced_motion, GamePrefs.reduced_effects)


func warm_up() -> void:
	# Warm the WebGL lighting variants on both sides of the orbit before the clock starts.
	for time: float in [Sheet.SECOND[22] + 0.12, Sheet.SECOND[23] - 0.05, Sheet.SECOND[23] + 0.12]:
		_stage.show_cue(Sheet.phrase(time), Sheet.progress(time), time,
			GamePrefs.reduced_motion, GamePrefs.reduced_effects)
		await RenderingServer.frame_post_draw
	if _phase == Phase.OPENING:
		_stage.show_cue(Dialogue.FIRST, 0, 0, GamePrefs.reduced_motion, GamePrefs.reduced_effects)
	else:
		sync(maxf(0, _entrance - 3.0))


func reveal_opening() -> void:
	if _revealed or _paused:
		return
	_revealed = true
	_room.volume_db = 17
	_room.play()
	_begin(Dialogue.FIRST)


func play_coda() -> void:
	_phase = Phase.CODA
	_revealed = true
	_words.hide()
	_cc.hide()
	_lesson.hide()
	_room.volume_db = -30
	_room.play()
	_begin(29)


func _begin(cue: int) -> void:
	_show_dialogue(cue, Dialogue.LINES, Dialogue.ACTIONS.has(cue), cue == 37)
	_stage_dialogue(0)
	_prompt()
	if _waiting and _assist:
		_perform()
	else:
		_focus()
	set_process(true)


func _prompt() -> void:
	if not _waiting or theater:
		return
	var action: Array = Dialogue.ACTIONS[_cue]
	var key := GamePrefs.active_lane_label(action[0])
	var show_key := _cue <= Dialogue.LAST_WORK or _elapsed >= 2 or _cue == 36
	_action.text = "%s   ·   %s" % [key, action[1]] if show_key else action[1]


func _perform() -> void:
	if not _waiting or _paused:
		return
	_waiting = false
	_elapsed = 0.0
	_action.hide()
	_skip.hide()
	if _cue == -6 or _cue == 36:
		_sound(CLINK, -8, 0.76)


func _stage_dialogue(p: float) -> void:
	var t := _work_time if _cue <= Dialogue.LAST_WORK else _elapsed
	_stage.show_cue(_cue, p, t, GamePrefs.reduced_motion, GamePrefs.reduced_effects)


func _process(delta: float) -> void:
	var before := _elapsed
	_elapsed += delta
	if _cue <= Dialogue.LAST_WORK:
		_work_time += delta
		if _waiting:
			_stage_dialogue(0)
	if _waiting:
		if theater:
			if _elapsed >= 1.6:
				_perform()
			return
		if before < 2.0 and _elapsed >= 2.0:
			_prompt()
		if _cue == 36 and _elapsed >= 4.0:
			_perform()
		elif _elapsed >= 6.0:
			_skip.text = "Assist"
			_skip.show()
		return
	if _cue == 29:
		_room.volume_db = lerpf(-30, 16, smoothstep(0, 2, _elapsed))
	if _cue == -20 and before < 1.2 and _elapsed >= 1.2:
		_sound(TAP, -14, 0.9)
	if _cue == -12 and before < 0.77 and _elapsed >= 0.77:
		_sound(CLINK, -6, 1.15)
	if _cue == Dialogue.LAST_WORK and before < 2.9 and _elapsed >= 2.9:
		_sound(BELL, -13)
	if _cue == 30 and before < 2.4 and _elapsed >= 2.4:
		_sound(BELL, -7)
	var p := minf(1, _elapsed / Dialogue.DURATIONS[_cue])
	_stage_dialogue(p)
	if p >= 1.0 and not _voice.playing:
		if _cue == 37 and not theater:
			set_process(false)
		else:
			_next()


func _next() -> void:
	if not _revealed or _paused or _waiting:
		return
	if _cue == -8 or _cue == 37:
		_skip_scene()
	elif _cue == Dialogue.LAST_WORK:
		_begin(-1)
	else:
		_begin(_cue - 1 if _cue < 0 and _cue > Dialogue.LAST_WORK else _cue + 1)


func _skip_scene() -> void:
	if not _revealed or _paused:
		return
	if _waiting:
		_assist = true
		_perform()
		return
	_finish_scene()


func sync(seconds: float) -> void:
	# Hold the selected entrance during the count-in, especially after the orbit.
	var time := maxf(seconds, _entrance)
	var q := Sheet.phrase(time)
	_stage.show_cue(q, Sheet.progress(time), time, GamePrefs.reduced_motion, GamePrefs.reduced_effects)
	var demo := -1
	if seconds >= 0.215 and seconds < 2.85:
		demo = 0 if seconds < Sheet.SECOND[0] else 2
	_highway.guide_lane(demo)
	_lesson.visible = not theater and (seconds < 2.85 or seconds < _entrance)
	if _lesson.visible:
		_lesson.text = "Follow the two voices" if _entrance == 0 else str(ceili(_entrance - seconds))
	var line := int(seconds >= Sheet.SECOND[q])
	var singing: bool = q > 0 and seconds >= _entrance and seconds < Sheet.ENDS[q][line]
	_lyric.text = Sheet.LINES[q][line] if singing else ""
	_singer.text = "Accuser  ·  Tenor" if q % 2 == 1 else "Slenderman  ·  Bass"
	_words.visible = _cc.button_pressed and not _lyric.text.is_empty()
	if not _faded and seconds >= _fade_at:
		_faded = true
		rhythm_visibility_changed.emit(false, _fade_at)


func _input(event: InputEvent) -> void:
	if theater or _paused or not _revealed or not _waiting or event.is_echo():
		return
	var lane: int = Dialogue.ACTIONS[_cue][0]
	if event.is_action_pressed(GamePrefs.RHYTHM_ACTIONS[lane]):
		_perform()
		get_viewport().set_input_as_handled()
	elif _action.has_focus() and _cue < 0 and event is InputEventJoypadButton and event.is_action_pressed(&"ui_accept"):
		# The same face button confirms menus and plays Slide.
		get_viewport().set_input_as_handled()
