class_name RhythmGameController
extends StageScreen

const HORROR_EFFECTS := preload("res://scenes/components/horror_feedback.tscn")
const HIGHWAY_FADE_SECONDS := 0.45
const KEYBOARD_SOURCE := -1
const MOUSE_SOURCE := -2
const FIRST_TOUCH_SOURCE := -3

@export var recording: ShiftRecording = preload("res://resources/audio/bakery_shift.tres")
@export_file("*.json") var chart_path := "res://resources/charts/slenderman_standard_draft.chart.json"
@export var music_settings := AdaptiveMusicSettings.new()
@export var allow_collapse := true
@export var resume_count_in := false
@export var fade_in_lanes := true
@export var horror_effects: PackedScene = HORROR_EFFECTS

@onready var _transport: SongTransport = $SongTransport
@onready var _sequence: ShiftSequence = $Sequence

var practice := false
var theater := false
var practice_movement := 0
var playback_rate := 1.0
var scoring_start := 0.0
var teach_practice := false
var morning_rush := false
var result: ScoreManager
var paused := false
var lost := false

var _clock: SongClock
var _music: AdaptiveMusic
var _music_debug: MusicDebug
var _horror: HorrorFeedback
var _lesson: PracticeLesson
var _chart: Beatmap
var _judge: InputJudge
var _score := ScoreManager.new()
var _highway := NoteHighway.new()
var _hud := RhythmHUD.new()
var _held: Array[Dictionary] = [{}, {}, {}, {}]
var _held_mask := 0
var _revealed := false
var _started := false
var _song_ended := false
var _fade_rhythm := true
var _rhythm_visible := true
var _rhythm_visibility_time := -HIGHWAY_FADE_SECONDS
var _leaving := false
var _resume_in := 0.0


func _ready() -> void:
	_transport.set_recording(recording)
	_transport.playback_rate = playback_rate
	_transport.finished.connect(_song_finished)
	_transport.playback_failed.connect(_playback_failed)
	_clock = SongClock.new(_transport)
	_music = AdaptiveMusic.new(music_settings)
	_transport.set_stem_mix(_music.mix)
	_load_chart()
	_sequence.theater = theater
	_sequence.rhythm_visibility_changed.connect(_set_rhythm_visibility)
	_sequence.setup(self)
	_sequence.opening_finished.connect(_start_once)
	_sequence.coda_finished.connect(func() -> void: requested.emit(&"theater" if theater else &"results"))
	_sequence.pause_requested.connect(func() -> void: requested.emit(&"pause"))

	BakeryUI.place(self, _highway, BakeryUI.STAGE)
	if not theater:
		_highway.setup(_chart, _judge)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, _hud, BakeryUI.STAGE)
	_hud.setup(recording.title if recording else "Bakery Shift", _clock.duration(), practice, _score)
	_hud.pause_requested.connect(func() -> void: requested.emit(&"pause"))
	if not theater:
		_setup_music_debug()
	if allow_collapse and not theater:
		_horror = horror_effects.instantiate() as HorrorFeedback
		BakeryUI.place(self, _horror, BakeryUI.STAGE)
		_horror.scare_finished.connect(_finish_loss)
	if not _transport.available():
		_hud.show_notice("Recording unavailable.")
	elif _chart == null and not theater:
		_hud.show_notice("Chart unavailable. The recording will still play.")
	if teach_practice:
		_lesson = PracticeLesson.new()
		BakeryUI.place(self, _lesson, BakeryUI.STAGE)
		_lesson.play_song_requested.connect(_start_once)
		_lesson.main_menu_requested.connect(func() -> void: requested.emit(&"main_menu"))
		_lesson.pause_requested.connect(func() -> void: requested.emit(&"pause"))
	Input.joy_connection_changed.connect(_on_controller_connection)
	_prepare_shift()
	_render(0.0)


func _load_chart() -> void:
	if not _transport.available():
		return
	var loader := BeatmapLoader.new()
	_chart = loader.load_file(chart_path, _clock.duration())
	if _chart == null:
		push_warning(loader.error)
		return
	if theater:
		return
	_judge = InputJudge.new()
	_judge.setup(_chart)
	_judge.settled.connect(_note_settled)
	_judge.struck.connect(_note_struck)


func reveal_finished() -> void:
	_revealed = true
	if not paused:
		_begin_shift()


func _prepare_shift() -> void:
	_highway.hide()
	_hud.hide()
	if practice:
		_sequence.stop()
		_sequence.show_song()
	else:
		_sequence.prepare_opening()
		primary = _sequence.entry


func _begin_shift() -> void:
	if not _revealed:
		return
	if _lesson and _lesson.visible:
		_lesson.start()
	elif practice:
		_start_once()
	else:
		_sequence.reveal_opening()


func _start_once() -> void:
	if _started or not _revealed or paused or _leaving:
		return
	if _lesson and _lesson.visible:
		_lesson.stop()
		_lesson.hide()
	_started = true
	_fade_rhythm = fade_in_lanes and not GamePrefs.reduced_motion and _transport.available()
	_sequence.show_song()
	var start := _transport.start_offset
	_sequence.sync(start)
	_sync_held()
	lost = false
	if _horror:
		_horror.reset()
		_horror.set_paused(false)
	_music.reset()
	_transport.set_stem_mix(_music.mix)
	_clock.start()
	if _judge:
		if scoring_start > 0.0:
			_judge.setup(_chart, scoring_start)
		_judge.restore_held(_judgment_time(start), _held_mask)
	_render(start)
	_highway.visible = not theater
	_hud.show()


func pause_gameplay() -> void:
	if paused or _leaving or lost:
		return
	_clock.pause()
	if _horror:
		_horror.set_paused(true)
	paused = true
	_sequence.set_paused(true)
	_hud.set_paused(true)
	_reset_held()
	if _lesson and _lesson.visible:
		_lesson.set_paused(true)
	_render(_clock.sample())


func resume_gameplay() -> void:
	paused = false
	_hud.set_paused(false)
	if not theater and resume_count_in and _started and not _song_ended and _rhythm_visible:
		_resume_in = 3.0
		_hud.count_in(3)
		return
	_resume_playback()


func _resume_playback() -> void:
	_sequence.set_paused(false)
	if _lesson and _lesson.visible:
		_sync_held()
		_lesson.set_paused(false, _held_mask)
	if _song_ended:
		return
	if not _started:
		_begin_shift()
		return
	_sync_held()
	if _judge:
		_judge.restore_held(_judgment_time(_clock.sample()), _held_mask)
	_clock.resume()
	if _horror:
		_horror.set_paused(false)


func restart_gameplay() -> void:
	_resume_in = 0.0
	if _lesson and _lesson.visible:
		paused = false
		_sequence.set_paused(false)
		_hud.set_paused(false)
		_sync_held()
		_lesson.restart()
		return
	_clock.stop()
	if _horror:
		_horror.reset()
	_reset_chart()
	if _music_debug:
		_music_debug.show_error("")
	paused = false
	_hud.set_paused(false)
	_started = false
	_song_ended = false
	_prepare_shift()
	_sequence.set_paused(false)
	_begin_shift()
	_render(_transport.start_offset)


func _reset_chart(start_at := 0.0) -> void:
	_score.reset()
	result = null
	if _judge:
		_judge.setup(_chart, start_at)
	_set_rhythm_visibility(true, -HIGHWAY_FADE_SECONDS)
	_sequence.reset()
	_highway.reset()
	_hud.reset()


func stop_gameplay() -> void:
	_leaving = true
	if _lesson:
		_lesson.stop()
	_clock.stop()
	if _horror:
		_horror.stop()
	_sequence.stop()
	_reset_held()


func _process(delta: float) -> void:
	if paused or not _started or _song_ended or _leaving or lost:
		return
	if _resume_in > 0.0:
		_resume_in = maxf(0.0, _resume_in - delta)
		# A practice pickup supplies the remaining beats of the count-in.
		if _resume_in > maxf(0.0, scoring_start - _clock.sample()):
			_hud.count_in(ceili(_resume_in))
			return
		_resume_in = 0.0
		_hud.clear_feedback()
		_resume_playback()
	var time := _clock.sample()
	if _judge:
		_judge.advance(_judgment_time(time))
	if _horror:
		_music.advance(time)
		_transport.set_stem_mix(_music.mix)
		_horror.update_mix(_music.stage, delta)
		if _music.stage == AdaptiveMusic.Stage.COLLAPSE and not _music.overridden and is_zero_approx(_music.mix.y):
			_begin_loss()
			return
	_sequence.sync(time)
	_render(time)


func _render(time: float) -> void:
	var alpha := smoothstep(0.0, HIGHWAY_FADE_SECONDS, time) if _fade_rhythm else 1.0
	var rhythm_alpha := _rhythm_alpha(time)
	_highway.modulate.a = alpha * rhythm_alpha
	_hud.modulate.a = alpha
	_hud.set_readout_alpha(rhythm_alpha)
	_hud.frame(time, _clock.duration())
	if theater:
		return
	if resume_count_in and time < scoring_start:
		_hud.count_in(ceili(scoring_start - time))
	_highway.render(time, time + GamePrefs.visual_offset_ms * 0.001 * playback_rate, _held_mask)
	if _music_debug and _music_debug.visible:
		_music_debug.frame(_music, _transport)


func _set_rhythm_visibility(enabled: bool, seconds: float) -> void:
	_rhythm_visible = enabled
	_rhythm_visibility_time = seconds


func _rhythm_alpha(time: float) -> float:
	if GamePrefs.reduced_motion:
		return 1.0 if _rhythm_visible else 0.0
	var blend := smoothstep(0.0, HIGHWAY_FADE_SECONDS, time - _rhythm_visibility_time)
	return blend if _rhythm_visible else 1.0 - blend


func _judgment_time(time: float) -> float:
	return time - GamePrefs.input_offset_ms * 0.001 * playback_rate


func _note_settled(_note: int, rating: ScoreManager.Judgment) -> void:
	_score.record(rating)
	if _hud.duet and rating == ScoreManager.Judgment.MISS:
		_hud.judgment(rating, _clock.sample())
	if allow_collapse and _transport.is_playing():
		_music.record(rating, _clock.sample())


func _note_struck(lane: int, rating: ScoreManager.Judgment) -> void:
	var time := _clock.sample()
	_highway.strike(lane, time)
	_hud.judgment(rating, time)


func _song_finished() -> void:
	if _leaving or lost or _song_ended:
		return
	_song_ended = true
	if _horror:
		_horror.stop()
	if _judge:
		_judge.finish(_clock.duration())
		result = _score
	_sequence.sync(_clock.duration())
	if practice:
		requested.emit(&"results")
	else:
		_highway.hide()
		_hud.hide()
		if _music_debug:
			_music_debug.hide()
		_sequence.play_coda()


func _begin_loss() -> void:
	lost = true
	result = _score if _judge else null
	_clock.stop()
	_reset_held()
	_hud.set_paused(true)
	_horror.play_scare()


func _finish_loss() -> void:
	if not _leaving:
		requested.emit(&"results")


func _playback_failed(message: String) -> void:
	if _horror:
		_horror.stop()
	_fade_rhythm = false
	_hud.show_notice(message)
	if _music_debug:
		_music_debug.show_error(message)


func _setup_music_debug() -> void:
	var show_on_start := OS.has_feature("web") and bool(JavaScriptBridge.eval(
		"new URLSearchParams(location.search).has('music_debug')", true
	))
	if not (show_on_start or OS.is_debug_build()):
		return
	_music_debug = MusicDebug.new()
	BakeryUI.place(self, _music_debug, BakeryUI.STAGE)
	_music_debug.setup()
	_music_debug.stage_requested.connect(_simulate_music_stage)
	_music_debug.automatic_requested.connect(_music.use_judgments)
	_music_debug.seek_requested.connect(_seek_debug)
	_music_debug.visible = show_on_start


func _simulate_music_stage(stage: AdaptiveMusic.Stage) -> void:
	_music.simulate(stage, _clock.sample())


func _seek_debug(seconds: float) -> void:
	if not _started or _song_ended or lost:
		return
	var previous := _clock.sample()
	var time := clampf(previous + seconds, _transport.start_offset, maxf(0.0, _clock.duration() - 0.1))
	_music.shift_time(time - previous)
	_clock.seek(time)
	_reset_chart(maxf(scoring_start, _judgment_time(time)))
	_sync_held()
	if _judge:
		_judge.restore_held(_judgment_time(time), _held_mask)
	_sequence.sync(time)
	_render(time)


func _input(event: InputEvent) -> void:
	if not _accepting_notes() or event.is_echo():
		return
	if _started and _music_debug and event is InputEventKey and event.pressed and event.physical_keycode == KEY_F2:
		_music_debug.visible = not _music_debug.visible
		get_viewport().set_input_as_handled()
		return
	if event.device != InputEvent.DEVICE_ID_EMULATION:
		if event is InputEventScreenTouch:
			_pointer_input(event.position, FIRST_TOUCH_SOURCE - event.index, event.is_pressed())
			return
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			_pointer_input(event.position, MOUSE_SOURCE, event.is_pressed())
			return
	if not (event is InputEventKey or event is InputEventJoypadButton):
		return
	var source := KEYBOARD_SOURCE if event is InputEventKey else event.device
	for lane in Beatmap.LANE_COUNT:
		var action := GamePrefs.RHYTHM_ACTIONS[lane]
		if event.is_action_pressed(action):
			_set_source(lane, source, true)
		elif event.is_action_released(action):
			_set_source(lane, source, false)
		else:
			continue
		get_viewport().set_input_as_handled()
		return


func _pointer_input(viewport_position: Vector2, source: int, pressed: bool) -> void:
	for lane in Beatmap.LANE_COUNT:
		if _held[lane].has(source):
			_set_source(lane, source, pressed)
			get_viewport().set_input_as_handled()
			return
	if not pressed or not _rhythm_visible:
		return
	var lane := (
		_lesson.lane_at(viewport_position) if _lesson and _lesson.visible
		else _highway.lane_at(viewport_position)
	)
	if lane >= 0:
		_set_source(lane, source, true)
		get_viewport().set_input_as_handled()


func _set_source(lane: int, source: int, pressed: bool) -> void:
	var was_held := not _held[lane].is_empty()
	if pressed:
		_held[lane][source] = true
	else:
		_held[lane].erase(source)
	var is_held := not _held[lane].is_empty()
	if was_held == is_held:
		return
	var bit := 1 << lane
	if is_held:
		_held_mask |= bit
	else:
		_held_mask &= ~bit
	if _lesson and _lesson.visible:
		_lesson.lane_input(lane, is_held, _held_mask)
	elif _judge:
		var time := _judgment_time(_clock.sample())
		if is_held:
			_judge.press(lane, time)
		else:
			_judge.release(lane, time)


func _reset_held() -> void:
	_held_mask = 0
	for sources in _held:
		sources.clear()


func _sync_held() -> void:
	_reset_held()
	if theater:
		return
	var controllers := Input.get_connected_joypads()
	for lane in Beatmap.LANE_COUNT:
		if Input.is_physical_key_pressed(GamePrefs.physical_key(lane)):
			_held[lane][KEYBOARD_SOURCE] = true
		var button := ControllerInput.LANE_BUTTONS[lane]
		for device in controllers:
			if Input.is_joy_button_pressed(device, button):
				_held[lane][device] = true
		if not _held[lane].is_empty():
			_held_mask |= 1 << lane


func _on_controller_connection(device: int, connected: bool) -> void:
	if connected or not _accepting_notes():
		return
	for lane in Beatmap.LANE_COUNT:
		_set_source(lane, device, false)


func _accepting_notes() -> bool:
	return not (theater or paused or _leaving or lost or _song_ended or _resume_in > 0.0) and (
		_started or (_lesson != null and _lesson.handles_lane_input())
	)


func handle_back() -> bool:
	if not lost:
		requested.emit(&"pause")
	return true
