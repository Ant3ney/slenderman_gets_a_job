class_name TimingSettings
extends Control

signal closed

var _input_slider: HSlider
var _visual_slider: HSlider
var _output_slider: HSlider


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	BakeryUI.tint(self, Color(0.03, 0.05, 0.06, 0.78))
	var shift := -48 if OS.has_feature("web") else 0
	BakeryUI.plaque(self, Rect2(297, 136 + shift, 686, 448 - shift * 2))
	BakeryUI.label(self, "Timing Calibration", Rect2(330, 154 + shift, 620, 84), 54, &"Heading", true)
	BakeryUI.rule(self, Vector2(640, 239 + shift), 146)
	_input_slider = _offset_row(
		"Input offset", "Positive values compensate for late key presses.",
		GamePrefs.input_offset_ms, GamePrefs.set_input_offset, 265 + shift
	)
	_visual_slider = _offset_row(
		"Visual offset", "Positive values bring notes to the line sooner.",
		GamePrefs.visual_offset_ms, GamePrefs.set_visual_offset, 372 + shift
	)
	var focus_order: Array[Control] = [_input_slider, _visual_slider]
	if OS.has_feature("web"):
		_output_slider = _offset_row(
			"Audio delay", "Increase if you hear the music after the notes or the stage move.",
			GamePrefs.output_delay_ms, GamePrefs.set_output_delay, 479 + shift,
			Vector2i(0, GamePrefs.MAX_OUTPUT_DELAY_MS)
		)
		focus_order.append(_output_slider)
	var reset := BakeryUI.button("Reset Offsets")
	BakeryUI.place(self, reset, Rect2(416, 501 - shift, 205, 48))
	reset.pressed.connect(func() -> void:
		_input_slider.value = 0
		_visual_slider.value = 0
		if _output_slider:
			_output_slider.value = 0
	)
	var done := BakeryUI.button("Done")
	BakeryUI.place(self, done, Rect2(657, 501 - shift, 205, 48))
	done.pressed.connect(func() -> void: closed.emit())
	focus_order.append_array([reset, done])
	BakeryUI.link_vertical(focus_order)
	reset.focus_neighbor_left = reset.get_path_to(reset)
	reset.focus_neighbor_right = reset.get_path_to(done)
	done.focus_neighbor_left = done.get_path_to(reset)
	done.focus_neighbor_right = done.get_path_to(done)
	_input_slider.grab_focus()


func _offset_row(copy: String, hint: String, value: int, commit: Callable, y: int,
		limits := Vector2i(-GamePrefs.MAX_TIMING_OFFSET_MS, GamePrefs.MAX_TIMING_OFFSET_MS)) -> HSlider:
	BakeryUI.label(self, copy, Rect2(356, y, 180, 43), 26, &"Heading")
	BakeryUI.label(self, hint, Rect2(356, y + 44, 575, 36), 20, &"Quiet")
	var readout := BakeryUI.label(self, "%+d ms" % value, Rect2(838, y, 87, 43), 22, &"Accent")
	readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var slider := HSlider.new()
	slider.min_value = limits.x
	slider.max_value = limits.y
	slider.step = 5.0
	slider.value = value
	slider.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	slider.tooltip_text = copy
	BakeryUI.place(self, slider, Rect2(546, y + 5, 272, 34))
	slider.value_changed.connect(func(next: float) -> void:
		var milliseconds := roundi(next)
		readout.text = "%+d ms" % milliseconds
		commit.call(milliseconds)
	)
	return slider
