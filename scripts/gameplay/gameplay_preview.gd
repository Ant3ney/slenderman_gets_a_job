class_name GameplayPreview
extends StageScreen

@export var recording: ShiftRecording = preload("res://resources/audio/bakery_shift.tres")

@onready var _transport: SongTransport = $SongTransport

var practice := false
var paused := false

var _ready_to_play := false
var _started := false
var _leaving := false
var _hud: RhythmHUD
var _progress: ProgressBar
var _time: Label
var _last_second := -1
var _pause_button: Button
var _held: Array[Dictionary] = [{}, {}, {}, {}]


func _ready() -> void:
	_transport.set_recording(recording.audio if recording else null)
	_transport.finished.connect(_song_finished)
	draw_backdrop()
	BakeryUI.shade(self, Rect2(0, 448, 1280, 272), Color(0.025, 0.04, 0.06, 0), Color("#0b1218"), true)
	_build_top_band()
	_build_hud()


func _build_top_band() -> void:
	BakeryUI.plaque(self, Rect2(31, 31, 356, 88))
	var title := recording.title if recording else "Bakery Shift"
	BakeryUI.label(self, title, Rect2(50, 37, 321, 52), 40, &"Heading")
	var mode := "Practice preview" if practice else "Unscored gameplay preview"
	BakeryUI.label(self, mode, Rect2(52, 84, 259, 25), 18, &"Quiet")

	BakeryUI.plaque(self, Rect2(836, 32, 274, 69))
	_progress = ProgressBar.new()
	_progress.show_percentage = false
	_progress.max_value = maxf(1.0, _transport.duration())
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, _progress, Rect2(851, 48, 244, 8))
	_time = BakeryUI.label(self, "", Rect2(851, 59, 244, 29), 18, &"Label", true)
	_update_time()

	_pause_button = action("Pause", Rect2(1130, 32, 114, 53), &"pause")


func _build_hud() -> void:
	_hud = RhythmHUD.new()
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, _hud, Rect2(280, 507, 720, 182))

	var captions := BakeryUI.label(self, "", Rect2(301, 459, 678, 43), 28, &"Label", true)
	captions.name = "CaptionBand"
	captions.hide()
	var feedback := BakeryUI.label(self, "", Rect2(1027, 514, 218, 175), 23, &"Label", true)
	feedback.name = "TimingFeedback"
	feedback.hide()

	if not _transport.available():
		BakeryUI.label(self, "Recording unavailable", Rect2(38, 535, 223, 44), 27, &"Heading")
		var hint := BakeryUI.label(
			self, "You can still try the bench controls.", Rect2(40, 582, 201, 64), 21, &"Quiet"
		)
		hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART


func reveal_finished() -> void:
	_ready_to_play = true
	if not paused:
		_start_once()


func _start_once() -> void:
	if _started or not _ready_to_play or _leaving:
		return
	_started = true
	_transport.start()


func pause_preview() -> void:
	if paused or _leaving:
		return
	paused = true
	_transport.pause()
	_pause_button.disabled = true
	_clear_lane_inputs()


func resume_preview() -> void:
	paused = false
	_pause_button.disabled = false
	if _started:
		_transport.resume()
	else:
		_start_once()


func restart_preview() -> void:
	_clear_lane_inputs()
	paused = false
	_pause_button.disabled = false
	_started = true
	_transport.restart()
	_update_time()


func stop_preview() -> void:
	_leaving = true
	_transport.stop()
	_clear_lane_inputs()


func _clear_lane_inputs() -> void:
	for sources in _held:
		sources.clear()
	_hud.clear()


func _process(_delta: float) -> void:
	if _started and not paused and not _leaving and _transport.available():
		_update_time()


func _update_time() -> void:
	if not _transport.available():
		_time.text = "Song progress unavailable"
		return
	var seconds := _transport.position()
	_progress.value = seconds
	var whole_second := floori(seconds)
	if _last_second != whole_second:
		_last_second = whole_second
		_time.text = "%s  /  %s" % [_format_time(seconds), _format_time(_transport.duration())]


func _format_time(seconds: float) -> String:
	var whole := floori(seconds)
	return "%02d:%02d" % [floori(whole / 60.0), whole % 60]


func _song_finished() -> void:
	if not _leaving:
		requested.emit(&"results")


func _input(event: InputEvent) -> void:
	if paused or not _ready_to_play or _leaving or event.is_echo():
		return
	if not (event is InputEventKey or event is InputEventJoypadButton):
		return
	for lane in GamePrefs.RHYTHM_ACTIONS.size():
		var rhythm_action := GamePrefs.RHYTHM_ACTIONS[lane]
		var source := "keyboard" if event is InputEventKey else "controller%d" % event.device
		if event.is_action_pressed(rhythm_action):
			_held[lane][source] = true
		elif event.is_action_released(rhythm_action):
			_held[lane].erase(source)
		else:
			continue
		_hud.set_active(lane, not _held[lane].is_empty())
		get_viewport().set_input_as_handled()
		return


func handle_back() -> bool:
	requested.emit(&"pause")
	return true
