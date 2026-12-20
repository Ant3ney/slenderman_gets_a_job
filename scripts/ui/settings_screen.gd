extends StageScreen

var _keys: Array[Button] = []
var _controller_labels: Array[Label] = []
var _controls: Array[Control] = []
var _audio_display: Array[Control] = []
var _capture: Control
var _capture_prompt: Label
var _capture_lane := -1
var _save_status: Label
var _timing_button: Button
var _timing: TimingSettings


func _ready() -> void:
	draw_backdrop()
	BakeryUI.tint(self, Color(BakeryUI.NIGHT, 0.4 if GamePrefs.high_contrast else 0.22))
	BakeryUI.label(self, "Settings", Rect2(190, 35, 900, 96), 68, &"Heading", true)
	BakeryUI.rule(self, Vector2(640, 137), 150)
	BakeryUI.tint(self, Color(BakeryUI.BRASS, 0.42), Rect2(641, 193, 1, 374))

	BakeryUI.label(self, "Audio", Rect2(164, 172, 432, 44), 39, &"Heading")
	_volume_row("Master", &"Master", GamePrefs.master, 230)
	_volume_row("Music", &"Music", GamePrefs.music, 280)
	_volume_row("Sound effects", &"SFX", GamePrefs.sfx, 330)
	_audio_display.append(_check("Mute", 167, 372, 400, GamePrefs.muted, GamePrefs.set_muted))

	BakeryUI.label(self, "Display", Rect2(164, 432, 432, 44), 39, &"Heading")
	var fullscreen_available := GamePrefs.supports_fullscreen()
	var fullscreen := _check(
		"Fullscreen" if fullscreen_available else "Fullscreen unavailable",
		167, 483, 410, GamePrefs.is_fullscreen() and fullscreen_available, GamePrefs.set_fullscreen
	)
	fullscreen.disabled = not fullscreen_available
	if fullscreen_available:
		_audio_display.append(fullscreen)
	_audio_display.append(_check("Reduced motion", 167, 528, 207, GamePrefs.reduced_motion, GamePrefs.set_reduced_motion))
	_audio_display.append(_check("High contrast", 384, 528, 202, GamePrefs.high_contrast, GamePrefs.set_high_contrast))
	var effects := _check("Reduced effects", 167, 573, 410, GamePrefs.reduced_effects, GamePrefs.set_reduced_effects)
	effects.tooltip_text = "Reduce static, distortion and lens effects in duets"
	_audio_display.append(effects)

	_build_bindings()
	primary = action("Back", Rect2(167, 624, 162, 48), &"back_settings")
	_save_status = BakeryUI.label(self, "", Rect2(355, 627, 759, 40), 20, &"Accent")
	_link_settings_focus()
	GamePrefs.bindings_changed.connect(_refresh_keys)
	ControllerInput.prompts_changed.connect(_refresh_controller_labels)
	GamePrefs.save_failed.connect(_show_save_error)


func _volume_row(copy: String, bus: StringName, volume: float, y: int) -> void:
	BakeryUI.label(self, copy, Rect2(168, y, 155, 38), 23)
	var percent := BakeryUI.label(self, "%d%%" % roundi(volume * 100), Rect2(525, y, 66, 38), 21, &"Quiet")
	percent.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT

	var slider := HSlider.new()
	slider.max_value = 100.0
	slider.step = 1.0
	slider.value = volume * 100.0
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.tooltip_text = "%s volume" % copy
	BakeryUI.place(self, slider, Rect2(321, y, 185, 38))
	slider.value_changed.connect(func(value: float) -> void:
		percent.text = "%d%%" % roundi(value)
		GamePrefs.set_volume(bus, value * 0.01)
	)
	slider.drag_ended.connect(func(changed: bool) -> void:
		if changed:
			GamePrefs.play_click()
	)
	_audio_display.append(slider)


func _check(copy: String, x: int, y: int, width: int, state: bool, callback: Callable) -> CheckBox:
	var control := CheckBox.new()
	control.text = copy
	control.button_pressed = state
	control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	control.toggled.connect(callback)
	control.toggled.connect(func(_value: bool) -> void: GamePrefs.play_click())
	BakeryUI.place(self, control, Rect2(x, y, width, 42))
	return control


func _build_bindings() -> void:
	BakeryUI.label(self, "Controls", Rect2(700, 172, 413, 44), 39, &"Heading")
	BakeryUI.label(self, "Keyboard", Rect2(867, 222, 112, 30), 19, &"Quiet", true)
	BakeryUI.label(self, "Controller", Rect2(1002, 222, 104, 30), 19, &"Quiet", true)
	for lane in GamePrefs.RHYTHM_ACTIONS.size():
		var y := 259 + lane * 55
		BakeryUI.label(self, GamePrefs.ACTION_NAMES[lane], Rect2(703, y, 142, 42), 26)
		var button := BakeryUI.button(GamePrefs.key_label(lane))
		button.tooltip_text = "Remap %s" % GamePrefs.ACTION_NAMES[lane]
		button.pressed.connect(_begin_capture.bind(lane))
		BakeryUI.place(self, button, Rect2(867, y, 112, 42))
		_controller_labels.append(BakeryUI.label(
			self, ControllerInput.lane_label(lane), Rect2(992, y, 124, 42), 21, &"Quiet", true
		))
		_keys.append(button)
		_controls.append(button)

	var restore := BakeryUI.button("Restore Default Controls")
	BakeryUI.place(self, restore, Rect2(704, 505, 293, 51))
	restore.pressed.connect(GamePrefs.restore_bindings)
	_controls.append(restore)
	_timing_button = BakeryUI.button("Timing Calibration")
	BakeryUI.place(self, _timing_button, Rect2(704, 571, 293, 48))
	_timing_button.pressed.connect(_open_timing)
	_controls.append(_timing_button)


func _link_settings_focus() -> void:
	var order: Array[Control] = _audio_display.duplicate()
	order.append_array(_controls)
	order.append(primary)
	BakeryUI.link_vertical(order)

	for index in _audio_display.size():
		var left := _audio_display[index]
		var right := _controls[mini(index, _controls.size() - 1)]
		left.focus_neighbor_right = left.get_path_to(right)
	for index in _controls.size():
		var right := _controls[index]
		right.focus_neighbor_left = right.get_path_to(_audio_display[mini(index, _audio_display.size() - 1)])
	primary.focus_neighbor_right = primary.get_path_to(_controls.back())
	_controls.back().focus_neighbor_right = _controls.back().get_path_to(primary)


func _open_timing() -> void:
	_timing = TimingSettings.new()
	_timing.closed.connect(_close_timing)
	BakeryUI.place(self, _timing, BakeryUI.STAGE)


func _close_timing() -> void:
	remove_child(_timing)
	_timing.queue_free()
	_timing = null
	_timing_button.grab_focus()
	GamePrefs.flush()


func _begin_capture(lane: int) -> void:
	if is_instance_valid(_capture):
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus:
		focus.release_focus()
	_capture_lane = lane
	_capture = Control.new()
	_capture.mouse_filter = Control.MOUSE_FILTER_STOP
	BakeryUI.place(self, _capture, BakeryUI.STAGE)
	BakeryUI.tint(_capture, Color(0.03, 0.05, 0.06, 0.78))
	BakeryUI.plaque(_capture, Rect2(325, 211, 630, 298))
	BakeryUI.label(
		_capture, "Remap %s" % GamePrefs.ACTION_NAMES[lane],
		Rect2(350, 232, 580, 74), 50, &"Heading", true
	)
	_capture_prompt = BakeryUI.label(
		_capture, "Press the new keyboard key.", Rect2(348, 320, 584, 50), 24, &"Label", true
	)
	var cancel := BakeryUI.button("Cancel")
	BakeryUI.place(_capture, cancel, Rect2(552, 410, 176, 48))
	cancel.pressed.connect(_stop_capture)
	BakeryUI.link_vertical([cancel])
	cancel.focus_neighbor_left = cancel.get_path_to(cancel)
	cancel.focus_neighbor_right = cancel.get_path_to(cancel)
	cancel.grab_focus()


func _input(event: InputEvent) -> void:
	if not is_instance_valid(_capture) or not event.is_pressed() or event.is_echo():
		return
	if event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_stop_capture()
	elif event is InputEventKey:
		get_viewport().set_input_as_handled()
		var key := int(event.physical_keycode)
		if event.ctrl_pressed or event.alt_pressed or event.meta_pressed or event.shift_pressed:
			_capture_prompt.text = "Press a single key without a modifier."
			return
		var error := GamePrefs.rebind(_capture_lane, key)
		if error.is_empty():
			GamePrefs.play_click()
			_stop_capture()
		else:
			_capture_prompt.text = error


func _stop_capture() -> void:
	remove_child(_capture)
	_capture.queue_free()
	_capture = null
	_keys[_capture_lane].grab_focus()
	_capture_lane = -1


func _refresh_keys() -> void:
	for lane in _keys.size():
		_keys[lane].text = GamePrefs.key_label(lane)


func _refresh_controller_labels() -> void:
	for lane in _controller_labels.size():
		_controller_labels[lane].text = ControllerInput.lane_label(lane)


func _show_save_error() -> void:
	_save_status.text = "Preferences could not be saved on this device."


func handle_back() -> bool:
	if is_instance_valid(_timing):
		_close_timing()
	elif is_instance_valid(_capture):
		_stop_capture()
	else:
		requested.emit(&"back_settings")
	return true
