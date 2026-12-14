extends StageScreen

var _contrast: ColorRect


func _ready() -> void:
	draw_backdrop()
	BakeryUI.shade(self, Rect2(0, 0, 696, 720), Color("#071219"), Color(0.04, 0.08, 0.10, 0))
	var dust := FlourDust.new()
	dust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, dust, Rect2(491, 135, 725, 383))

	_contrast = BakeryUI.tint(self, Color("#071018e8"), Rect2(58, 63, 444, 600))
	var nameplate := BakeryUI.label(
		self, "Morrow Street\nBakery", Rect2(97, 90, 400, 148), 66, &"Heading"
	)
	nameplate.add_theme_constant_override(&"line_spacing", -16)
	BakeryUI.rule(self, Vector2(238, 255), 283)

	var choices: Array[Control] = []
	choices.append(_menu_choice("Play", &"gameplay", 278))
	choices.append(_menu_choice("Practice", &"practice", 341))
	choices.append(_menu_choice("Settings", &"settings", 404))
	choices.append(_menu_choice("Credits", &"credits", 467))
	choices.append(_menu_choice("Quit", &"quit", 530))
	primary = choices[0]
	BakeryUI.link_vertical(choices)

	BakeryUI.label(self, "Esc / B   Title screen", Rect2(104, 608, 265, 36), 18, &"Quiet")
	_apply_contrast()
	GamePrefs.accessibility_changed.connect(_apply_contrast)


func _menu_choice(copy: String, destination: StringName, y: int) -> Button:
	var control := action(copy, Rect2(96, y, 289, 54), destination, &"MenuChoice")
	control.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return control


func _apply_contrast() -> void:
	_contrast.visible = GamePrefs.high_contrast


func handle_back() -> bool:
	requested.emit(&"title")
	return true
