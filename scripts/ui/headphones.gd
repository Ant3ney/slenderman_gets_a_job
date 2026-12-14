extends StageScreen

@export var illustration: Texture2D

var _prompt: Label


func _ready() -> void:
	draw_backdrop()
	BakeryUI.tint(self, Color(BakeryUI.NIGHT, 0.24))
	var image := BakeryUI.art(self, illustration, Rect2(483, 88, 314, 314))
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	BakeryUI.rule(self, Vector2(640, 422), 106)
	var message := BakeryUI.label(
		self, "This game is best experienced\nwith headphones.",
		Rect2(190, 446, 900, 118), 48, &"Heading", true
	)
	message.add_theme_constant_override(&"line_spacing", -7)
	_prompt = BakeryUI.label(self, "", Rect2(230, 600, 820, 37), 23, &"Quiet", true)
	ControllerInput.prompts_changed.connect(_refresh_prompt)
	_refresh_prompt()


func _refresh_prompt() -> void:
	if _needs_web_activation():
		_prompt.text = "Click or press a keyboard key to enable browser audio."
	elif ControllerInput.using_controller():
		_prompt.text = "Press %s to continue." % ControllerInput.confirm_label()
	else:
		_prompt.text = "Press any key or click to continue."


func _needs_web_activation() -> bool:
	return OS.has_feature("web") and not bool(JavaScriptBridge.eval(
		"!navigator.userActivation || navigator.userActivation.hasBeenActive", true
	))


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if not (
		event is InputEventKey or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"pause_game")
		or (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT)
	):
		return
	get_viewport().set_input_as_handled()
	if _needs_web_activation():
		_refresh_prompt()
		return
	if OS.has_feature("web"):
		SongTransport.unlock_web_audio()
		if GamePrefs.fullscreen:
			GamePrefs.apply_fullscreen()
	requested.emit(&"title")
