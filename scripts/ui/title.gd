extends StageScreen

var _contrast: ColorRect
var _start: Button


func _ready() -> void:
	draw_backdrop()
	BakeryUI.shade(self, Rect2(0, 0, 790, 720), Color("#0b141b"), Color(0.04, 0.07, 0.10, 0))
	BakeryUI.shade(self, Rect2(0, 576, 1280, 144), Color(0.02, 0.04, 0.06, 0), Color("#0b151c"), true)

	var dust := FlourDust.new()
	dust.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, dust, Rect2(650, 310, 615, 330))

	_contrast = BakeryUI.tint(self, Color("#071018dc"), Rect2(39, 150, 620, 410))
	var title := BakeryUI.label(self, "SLENDERMAN", Rect2(73, 216, 610, 99), 64, &"Heading")
	title.add_theme_font_override(&"font", BakeryUI.TITLE_FACE)
	var subtitle := BakeryUI.label(self, "GETS A JOB", Rect2(80, 297, 556, 101), 96, &"Accent")
	subtitle.add_theme_font_override(&"font", BakeryUI.ITALIC_FACE)
	BakeryUI.rule(self, Vector2(309, 412), 445)
	_start = action("PRESS START", Rect2(187, 461, 244, 58), &"main_menu", &"StartButton")
	primary = _start
	ControllerInput.prompts_changed.connect(_refresh_start)
	_refresh_start()
	_primary_contrast()
	GamePrefs.accessibility_changed.connect(_primary_contrast)


func _primary_contrast() -> void:
	_contrast.visible = GamePrefs.high_contrast


func _refresh_start() -> void:
	_start.text = "%s   Start" % ControllerInput.confirm_label() if ControllerInput.using_controller() else "PRESS START"


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"pause_game") or (
		event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed
	):
		get_viewport().set_input_as_handled()
		GamePrefs.play_click()
		requested.emit(&"main_menu")
