extends StageScreen

enum Page { PRACTICE, CREDITS, RESULTS, EXIT }

@export var page: Page
@export var recording: ShiftRecording = preload("res://resources/audio/bakery_shift.tres")

var _metrics: Control


func _ready() -> void:
	draw_backdrop()
	BakeryUI.tint(self, Color(BakeryUI.NIGHT, 0.38 if GamePrefs.high_contrast else 0.14))
	match page:
		Page.PRACTICE: _practice()
		Page.CREDITS: _credits()
		Page.RESULTS: _results()
		Page.EXIT: _exit_page()


func _centered_title(copy: String, y: int, point_size := 74) -> void:
	BakeryUI.label(self, copy, Rect2(190, y, 900, 104), point_size, &"Heading", true)
	BakeryUI.rule(self, Vector2(640, y + 107), 162)


func _practice() -> void:
	_centered_title("Practice", 140)
	BakeryUI.label(self, recording.title, Rect2(260, 281, 760, 60), 47, &"Accent", true)
	BakeryUI.label(
		self, "Try the four bench actions in the unscored preview.",
		Rect2(210, 357, 860, 46), 26, &"Label", true
	)
	BakeryUI.label(
		self, "Section selection and practice speeds are planned for the full game.",
		Rect2(210, 406, 860, 34), 21, &"Quiet", true
	)
	primary = action("Start Practice", Rect2(403, 515, 218, 54), &"practice_play")
	var back := action("Main Menu", Rect2(646, 515, 218, 54), &"main_menu")
	_link_pair(primary, back)


func _credits() -> void:
	_centered_title("Credits", 52, 66)
	_credit_row(200, "Game development", "Contributor credits pending")
	_credit_row(264, "Game design", "Slenderman Gets a Job Ultra Game Design Document")
	_credit_row(328, "Music", "%s · %s" % [recording.title, recording.credits])
	_credit_row(392, "Visual assets", "Original bakery and headphone illustrations by OpenAI ImageGen")
	_credit_row(456, "Special thanks", "The Godot Engine community")
	BakeryUI.label(
		self, "Cinzel Decorative, Cormorant Garamond, and Source Sans 3 · SIL Open Font License",
		Rect2(154, 538, 972, 36), 18, &"Quiet", true
	)
	primary = action("Main Menu", Rect2(537, 600, 206, 50), &"main_menu")


func _credit_row(y: int, role: String, name_or_note: String) -> void:
	BakeryUI.label(self, role, Rect2(190, y, 255, 43), 34, &"Heading")
	BakeryUI.label(self, name_or_note, Rect2(473, y + 3, 652, 42), 23)
	BakeryUI.tint(self, Color(BakeryUI.BRASS, 0.27), Rect2(190, y + 52, 900, 1))


func _results() -> void:
	_centered_title("SHIFT COMPLETE", 119, 79)
	BakeryUI.label(self, recording.title, Rect2(260, 259, 760, 62), 44, &"Accent", true)
	BakeryUI.label(self, "Unscored gameplay preview", Rect2(210, 341, 860, 52), 27, &"Label", true)

	_metrics = Control.new()
	_metrics.name = "PerformanceMetrics"
	_metrics.mouse_filter = Control.MOUSE_FILTER_IGNORE
	BakeryUI.place(self, _metrics, Rect2(244, 405, 792, 98))

	primary = action("Replay Song", Rect2(414, 525, 205, 56), &"replay")
	var back := action("Main Menu", Rect2(646, 525, 225, 56), &"main_menu")
	_link_pair(primary, back)


func _exit_page() -> void:
	_centered_title("Thank you for playing!", 227, 72)
	primary = action("Return to Title", Rect2(510, 414, 260, 57), &"title")


func _link_pair(left: Control, right: Control) -> void:
	left.focus_neighbor_left = left.get_path_to(right)
	left.focus_neighbor_right = left.get_path_to(right)
	right.focus_neighbor_left = right.get_path_to(left)
	right.focus_neighbor_right = right.get_path_to(left)
	BakeryUI.link_vertical([left, right])


func handle_back() -> bool:
	var destination := &"title" if page == Page.EXIT else &"main_menu"
	requested.emit(destination)
	return true
