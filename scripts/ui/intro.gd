extends StageScreen

@export var studio_logo: Texture2D

var _done := false


func _ready() -> void:
	BakeryUI.tint(self, Color("#080d12"))
	var mark := Control.new()
	mark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, mark, BakeryUI.STAGE)
	mark.pivot_offset = Vector2(640, 360)

	if studio_logo:
		var image := BakeryUI.art(mark, studio_logo, Rect2(370, 192, 540, 300))
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	else:
		BakeryUI.rule(mark, Vector2(640, 263), 150)
		var wordmark := BakeryUI.label(mark, "ANTHONY’S GAMES", Rect2(165, 289, 950, 100), 47, &"Heading", true)
		wordmark.add_theme_font_override(&"font", BakeryUI.TITLE_FACE)
		BakeryUI.rule(mark, Vector2(640, 415), 150)

	if GamePrefs.intro_seen:
		BakeryUI.label(mark, "Press a key or click to skip", Rect2(440, 610, 400, 44), 18, &"Quiet", true)

	mark.modulate.a = 0.0
	var reveal := create_tween()
	if not GamePrefs.reduced_motion:
		mark.scale = Vector2(0.974, 0.974)
		reveal.set_parallel(true)
		reveal.tween_property(mark, "scale", Vector2.ONE, 2.62).set_trans(Tween.TRANS_SINE)
	reveal.tween_property(mark, "modulate:a", 1.0, 0.68).set_trans(Tween.TRANS_SINE)
	reveal.set_parallel(false)
	reveal.tween_interval(0.16 if not GamePrefs.reduced_motion else 1.76)
	reveal.tween_property(mark, "modulate:a", 0.0, 0.56).set_trans(Tween.TRANS_SINE)
	reveal.tween_callback(_advance)


func _unhandled_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey or event is InputEventJoypadButton or (
		event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT
	):
		get_viewport().set_input_as_handled()
		_advance()


func _advance() -> void:
	if _done:
		return
	_done = true
	GamePrefs.mark_intro_seen()
	requested.emit(&"headphones")
