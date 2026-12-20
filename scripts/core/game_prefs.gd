extends Node

signal accessibility_changed
signal bindings_changed
signal save_failed
signal audio_changed
signal output_delay_changed

const SAVE_PATH := "user://preferences.cfg"
const RHYTHM_ACTIONS: Array[StringName] = [&"rhythm_press", &"rhythm_fold", &"rhythm_slide", &"rhythm_check"]
const ACTION_NAMES: Array[String] = ["Lane 1", "Lane 2", "Lane 3", "Lane 4"]
const DEFAULT_KEYS: Array[int] = [KEY_D, KEY_F, KEY_J, KEY_K]
const MAX_TIMING_OFFSET_MS := 250
const MAX_OUTPUT_DELAY_MS := 1500

var master := 0.85
var music := 1.0
var sfx := 0.65
var muted := false
var fullscreen := false
var reduced_motion := false
var reduced_effects := false
var high_contrast := false
var intro_seen := false
var confrontation_complete := false
var night_complete := false
var creed_complete := false
var march_complete := false
var courtroom_complete := false
var truth_complete := false
var ruth_complete := false
var input_offset_ms := 0
var visual_offset_ms := 0
var output_delay_ms := 0

var _keys: Array[int] = []
var _config := ConfigFile.new()
var _save_timer := Timer.new()
var _click := AudioStreamPlayer.new()
var _changed := false


func _ready() -> void:
	var display := _mobile_web_display()
	if display:
		fullscreen = bool(display.autoFullscreen)
	_read_preferences()
	if display:
		display.autoFullscreen = fullscreen
	_apply_bindings()
	_apply_audio()

	_save_timer.one_shot = true
	_save_timer.wait_time = 0.25
	_save_timer.timeout.connect(flush)
	add_child(_save_timer)

	_click.stream = load("res://assets/audio/sfx/menu_tick.wav") as AudioStream
	_click.bus = &"SFX"
	_click.volume_db = -13.0
	add_child(_click)

	if fullscreen and not OS.has_feature("web"):
		apply_fullscreen()


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT or what == NOTIFICATION_WM_CLOSE_REQUEST:
		flush()


func _read_preferences() -> void:
	var error := _config.load(SAVE_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Could not read saved preferences. Using defaults.")
		_config.clear()

	master = clampf(float(_config.get_value("audio", "master", master)), 0.0, 1.0)
	music = clampf(float(_config.get_value("audio", "music", music)), 0.0, 1.0)
	sfx = clampf(float(_config.get_value("audio", "sfx", sfx)), 0.0, 1.0)
	muted = bool(_config.get_value("audio", "muted", muted))
	fullscreen = bool(_config.get_value("display", "fullscreen", fullscreen))
	reduced_motion = bool(_config.get_value("display", "reduced_motion", reduced_motion))
	reduced_effects = bool(_config.get_value("display", "reduced_effects", reduced_effects))
	confrontation_complete = bool(_config.get_value("progress", "confrontation", false))
	night_complete = bool(_config.get_value("progress", "night", false))
	creed_complete = bool(_config.get_value("progress", "creed", false))
	march_complete = bool(_config.get_value("progress", "march", false))
	courtroom_complete = bool(_config.get_value("progress", "courtroom", false))
	truth_complete = bool(_config.get_value("progress", "truth", false))
	ruth_complete = bool(_config.get_value("progress", "ruth", false))
	high_contrast = bool(_config.get_value("display", "high_contrast", high_contrast))
	intro_seen = bool(_config.get_value("startup", "intro_seen", intro_seen))
	input_offset_ms = _read_timing_offset("input_ms")
	visual_offset_ms = _read_timing_offset("visual_ms")
	output_delay_ms = clampi(int(_config.get_value("timing", "output_delay_ms", 0)), 0, MAX_OUTPUT_DELAY_MS)

	for lane in RHYTHM_ACTIONS.size():
		var key := int(_config.get_value("controls", RHYTHM_ACTIONS[lane], DEFAULT_KEYS[lane]))
		if not is_bindable_key(key) or key in _keys:
			_keys.assign(DEFAULT_KEYS)
			return
		_keys.append(key)


func set_volume(bus: StringName, value: float) -> void:
	match bus:
		&"Master": master = value
		&"Music": music = value
		&"SFX": sfx = value
	_apply_audio()
	_queue_save()


func set_muted(value: bool) -> void:
	muted = value
	_apply_audio()
	_queue_save()


func _apply_audio() -> void:
	var master_index := AudioServer.get_bus_index(&"Master")
	AudioServer.set_bus_volume_linear(master_index, master)
	AudioServer.set_bus_mute(master_index, muted)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(&"Music"), music)
	AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(&"SFX"), sfx)
	audio_changed.emit()


func play_click() -> void:
	_click.play()


func supports_fullscreen() -> bool:
	if OS.has_feature("web"):
		return bool(JavaScriptBridge.eval(
			"Boolean(document.fullscreenEnabled || (!globalThis.BakeryDisplay?.mobile && document.webkitFullscreenEnabled))", true
		))
	return DisplayServer.get_name() != "headless"


func is_fullscreen() -> bool:
	if _mobile_web_display():
		return bool(JavaScriptBridge.eval("Boolean(document.fullscreenElement)", true))
	return fullscreen


func set_fullscreen(value: bool) -> void:
	fullscreen = value
	apply_fullscreen()
	_queue_save()


func apply_fullscreen() -> void:
	if supports_fullscreen():
		var display := _mobile_web_display()
		if display:
			display.autoFullscreen = fullscreen
			display.setFullscreen(fullscreen)
			return
		var target := DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED
		DisplayServer.window_set_mode(target)


func _mobile_web_display() -> JavaScriptObject:
	if not OS.has_feature("web"):
		return null
	var display := JavaScriptBridge.get_interface("BakeryDisplay")
	return display if display and bool(display.mobile) else null


func set_reduced_motion(value: bool) -> void:
	reduced_motion = value
	accessibility_changed.emit()
	_queue_save()


func set_reduced_effects(value: bool) -> void:
	reduced_effects = value
	accessibility_changed.emit()
	_queue_save()


func complete_duet(shift: StringName) -> void:
	match shift:
		&"confrontation":
			confrontation_complete = true
		&"night":
			night_complete = true
		&"creed":
			creed_complete = true
		&"march":
			march_complete = true
		&"courtroom":
			courtroom_complete = true
		&"truth":
			truth_complete = true
		&"ruth":
			ruth_complete = true
		_:
			return
	_changed = true
	flush()


func set_high_contrast(value: bool) -> void:
	high_contrast = value
	accessibility_changed.emit()
	_queue_save()


func mark_intro_seen() -> void:
	if not intro_seen:
		intro_seen = true
		_queue_save()


func key_label(lane: int) -> String:
	var key := physical_key(lane)
	if OS.has_feature("web") or DisplayServer.get_name() == "headless":
		return OS.get_keycode_string(key)
	var logical_key := DisplayServer.keyboard_get_keycode_from_physical(key)
	return OS.get_keycode_string(logical_key if logical_key != KEY_NONE else key)


func active_lane_label(lane: int) -> String:
	return ControllerInput.lane_label(lane) if ControllerInput.using_controller() else key_label(lane)


func physical_key(lane: int) -> Key:
	return _keys[lane] as Key


func _read_timing_offset(field: String) -> int:
	return clampi(int(_config.get_value("timing", field, 0)), -MAX_TIMING_OFFSET_MS, MAX_TIMING_OFFSET_MS)


func set_input_offset(milliseconds: int) -> void:
	input_offset_ms = clampi(milliseconds, -MAX_TIMING_OFFSET_MS, MAX_TIMING_OFFSET_MS)
	_queue_save()


func set_visual_offset(milliseconds: int) -> void:
	visual_offset_ms = clampi(milliseconds, -MAX_TIMING_OFFSET_MS, MAX_TIMING_OFFSET_MS)
	_queue_save()


func set_output_delay(milliseconds: int) -> void:
	output_delay_ms = clampi(milliseconds, 0, MAX_OUTPUT_DELAY_MS)
	output_delay_changed.emit()
	_queue_save()


func is_bindable_key(key: int) -> bool:
	return (
		(key >= KEY_A and key <= KEY_Z)
		or (key >= KEY_0 and key <= KEY_9)
		or key in [KEY_COMMA, KEY_PERIOD, KEY_SLASH, KEY_MINUS, KEY_EQUAL, KEY_SEMICOLON]
	)


func rebind(lane: int, key: int) -> String:
	if not is_bindable_key(key):
		return "Choose a letter, number, or punctuation key."
	var existing := _keys.find(key)
	if existing >= 0 and existing != lane:
		return "%s already uses that key." % ACTION_NAMES[existing]
	_keys[lane] = key
	_apply_bindings()
	bindings_changed.emit()
	_queue_save()
	return ""


func restore_bindings() -> void:
	_keys.assign(DEFAULT_KEYS)
	_apply_bindings()
	bindings_changed.emit()
	_queue_save()


func _apply_bindings() -> void:
	for lane in RHYTHM_ACTIONS.size():
		var action := RHYTHM_ACTIONS[lane]
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		InputMap.action_erase_events(action)
		var key := InputEventKey.new()
		key.physical_keycode = _keys[lane] as Key
		InputMap.action_add_event(action, key)
		InputMap.action_add_event(action, ControllerInput.button_event(ControllerInput.LANE_BUTTONS[lane]))


func _queue_save() -> void:
	_changed = true
	_save_timer.start()


func flush() -> void:
	if not _changed:
		return
	_save_timer.stop()
	_config.set_value("audio", "master", master)
	_config.set_value("audio", "music", music)
	_config.set_value("audio", "sfx", sfx)
	_config.set_value("audio", "muted", muted)
	_config.set_value("display", "fullscreen", fullscreen)
	_config.set_value("display", "reduced_motion", reduced_motion)
	_config.set_value("display", "reduced_effects", reduced_effects)
	_config.set_value("progress", "confrontation", confrontation_complete)
	_config.set_value("progress", "night", night_complete)
	_config.set_value("progress", "creed", creed_complete)
	_config.set_value("progress", "march", march_complete)
	_config.set_value("progress", "courtroom", courtroom_complete)
	_config.set_value("progress", "truth", truth_complete)
	_config.set_value("progress", "ruth", ruth_complete)
	_config.set_value("display", "high_contrast", high_contrast)
	_config.set_value("startup", "intro_seen", intro_seen)
	_config.set_value("timing", "input_ms", input_offset_ms)
	_config.set_value("timing", "visual_ms", visual_offset_ms)
	_config.set_value("timing", "output_delay_ms", output_delay_ms)
	for lane in RHYTHM_ACTIONS.size():
		_config.set_value("controls", RHYTHM_ACTIONS[lane], _keys[lane])
	if _config.save(SAVE_PATH) == OK:
		_changed = false
		if OS.has_feature("web"):
			JavaScriptBridge.force_fs_sync()
	else:
		push_warning("Could not save preferences to user storage.")
		save_failed.emit()
