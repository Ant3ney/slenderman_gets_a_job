extends StageScreen

var _contrast: ColorRect
var _navigation_hint: Label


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
	choices.append(_menu_choice("Play", &"shifts", 278))
	choices.append(_menu_choice("Theater Mode", &"theater", 331))
	choices.append(_menu_choice("Practice", &"practice", 384))
	choices.append(_menu_choice("Settings", &"settings", 437))
	choices.append(_menu_choice("Credits", &"credits", 490))
	choices.append(_menu_choice("Quit", &"quit", 543))
	primary = choices[0]
	BakeryUI.link_vertical(choices)

	_navigation_hint = BakeryUI.label(self, "", Rect2(104, 599, 400, 44), 18, &"Quiet")
	ControllerInput.prompts_changed.connect(_refresh_navigation_hint)
	_refresh_navigation_hint()
	_apply_contrast()
	GamePrefs.accessibility_changed.connect(_apply_contrast)


func _menu_choice(copy: String, destination: StringName, y: int) -> Button:
	var control := action(copy, Rect2(96, y, 289, 49), destination, &"MenuChoice")
	control.alignment = HORIZONTAL_ALIGNMENT_LEFT
	return control


func _apply_contrast() -> void:
	_contrast.visible = GamePrefs.high_contrast


func _refresh_navigation_hint() -> void:
	if ControllerInput.using_controller():
		_navigation_hint.text = "D-pad / stick  Move    %s  Select    %s  Back" % [
			ControllerInput.confirm_label(), ControllerInput.back_label()
		]
	else:
		_navigation_hint.text = "Esc   Title screen"


func handle_back() -> bool:
	requested.emit(&"title")
	return true
