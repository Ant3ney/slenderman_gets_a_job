class_name MusicDebug
extends Control

signal stage_requested(stage: AdaptiveMusic.Stage)
signal automatic_requested
signal seek_requested(seconds: float)

var _stage_label: Label
var _track_values: Array[Label] = []
var _stage_buttons: Array[Button] = []
var _seek_buttons: Array[Button] = []
var _automatic: Button
var _error := ""


func setup() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.plaque(self, Rect2(807, 107, 439, 461))
	BakeryUI.label(self, "Music Debug", Rect2(826, 117, 265, 35), 30, &"Heading")
	_automatic = _button("Auto", Rect2(1142, 121, 85, 35))
	_automatic.pressed.connect(func() -> void: automatic_requested.emit())
	_stage_label = BakeryUI.label(self, "", Rect2(827, 155, 399, 29), 19, &"Accent")

	BakeryUI.label(self, "Track", Rect2(828, 190, 116, 25), 17, &"Quiet")
	BakeryUI.label(self, "Gain", Rect2(948, 190, 62, 25), 17, &"Quiet")
	BakeryUI.label(self, "Distortion", Rect2(1018, 190, 89, 25), 17, &"Quiet")
	BakeryUI.label(self, "Position (s)", Rect2(1122, 190, 102, 25), 17, &"Quiet")
	BakeryUI.label(self, "Vocals", Rect2(828, 217, 116, 24), 18)
	BakeryUI.label(self, "Instrumental", Rect2(828, 243, 116, 24), 18)
	for y in [217, 243]:
		_track_values.append(BakeryUI.label(self, "", Rect2(948, y, 62, 24), 18))
		_track_values.append(BakeryUI.label(self, "", Rect2(1018, y, 89, 24), 18))
		_track_values.append(BakeryUI.label(self, "", Rect2(1122, y, 102, 24), 18))
	BakeryUI.tint(self, Color(BakeryUI.BRASS, 0.45), Rect2(827, 275, 399, 1))
	BakeryUI.label(self, "Deterioration", Rect2(828, 282, 193, 23), 18, &"Quiet")
	BakeryUI.label(self, "Recovery", Rect2(1033, 282, 193, 23), 18, &"Quiet")
	for index in AdaptiveMusic.STAGE_NAMES.size():
		var recovery := index >= AdaptiveMusic.Stage.VOCAL_CLARITY
		var row := index - AdaptiveMusic.Stage.VOCAL_CLARITY if recovery else index
		var button := _button(
			AdaptiveMusic.STAGE_NAMES[index], Rect2(1033 if recovery else 827, 307 + row * 40, 196, 35)
		)
		button.pressed.connect(stage_requested.emit.bind(index as AdaptiveMusic.Stage))
		_stage_buttons.append(button)
	_seek_buttons = [
		_button("Back 15 s", Rect2(827, 513, 196, 37)),
		_button("Forward 15 s", Rect2(1033, 513, 196, 37)),
	]
	_seek_buttons[0].pressed.connect(seek_requested.emit.bind(-15.0))
	_seek_buttons[1].pressed.connect(seek_requested.emit.bind(15.0))
	for button in _seek_buttons:
		button.tooltip_text = "Seek both tracks and start scoring from the new position."


func frame(music: AdaptiveMusic, transport: SongTransport) -> void:
	var stems := transport.uses_stems() and _error.is_empty()
	_automatic.disabled = not (stems and music.overridden)
	for button in _stage_buttons:
		button.disabled = not stems
	for button in _seek_buttons:
		button.disabled = not transport.available() or not _error.is_empty()
	if not stems:
		_stage_label.text = "Full-song fallback" if transport.available() else "Recording unavailable"
		if not _error.is_empty():
			_stage_label.text = _error
		for label in _track_values:
			label.text = "--"
		return
	_stage_label.text = "%s / %s" % [
		AdaptiveMusic.STAGE_NAMES[music.stage], "Manual" if music.overridden else "Automatic",
	]
	var position := transport.stem_positions()
	_show_track(0, music.mix.x, music.mix.z, position.x)
	_show_track(1, music.mix.y, music.mix.w, position.y)


func show_error(message: String) -> void:
	_error = message


func _show_track(index: int, volume: float, distortion: float, position: float) -> void:
	var column := 3 * index
	_track_values[column].text = "%d%%" % roundi(volume * 100.0)
	_track_values[column + 1].text = "%d%%" % roundi(distortion * 100.0)
	_track_values[column + 2].text = "%07.3f" % position


func _button(title: String, bounds: Rect2) -> Button:
	var button := Button.new()
	button.text = title
	button.add_theme_font_size_override(&"font_size", 17)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	BakeryUI.place(self, button, bounds)
	return button
