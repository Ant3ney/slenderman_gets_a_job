extends StageScreen

@export var confirm_quit := false

var _resume_hint: Label


func _ready() -> void:
	BakeryUI.tint(self, Color(0.021, 0.039, 0.052, 0.72))
	if confirm_quit:
		_build_confirmation()
	else:
		_build_pause()


func _build_pause() -> void:
	BakeryUI.plaque(self, Rect2(418, 93, 444, 534))
	BakeryUI.label(self, "SHIFT PAUSED", Rect2(449, 118, 382, 76), 58, &"Heading", true)
	BakeryUI.rule(self, Vector2(640, 201), 130)
	var choices: Array[Control] = []
	choices.append(action("Resume", Rect2(479, 227, 322, 54), &"resume", &"MenuChoice"))
	choices.append(action("Restart", Rect2(479, 291, 322, 54), &"restart", &"MenuChoice"))
	choices.append(action("Settings", Rect2(479, 355, 322, 54), &"settings", &"MenuChoice"))
	choices.append(action("Main Menu", Rect2(479, 419, 322, 54), &"main_menu", &"MenuChoice"))
	choices.append(action("Quit", Rect2(479, 483, 322, 54), &"quit", &"MenuChoice"))
	_resume_hint = BakeryUI.label(self, "", Rect2(460, 552, 360, 42), 19, &"Quiet", true)
	ControllerInput.prompts_changed.connect(_refresh_resume_hint)
	_refresh_resume_hint()
	BakeryUI.link_vertical(choices)
	primary = choices[0]


func _refresh_resume_hint() -> void:
	var back := ControllerInput.back_label() if ControllerInput.using_controller() else "Esc"
	_resume_hint.text = "%s   Resume" % back


func _build_confirmation() -> void:
	BakeryUI.plaque(self, Rect2(355, 209, 570, 302))
	BakeryUI.label(self, "Leave the bakery?", Rect2(372, 231, 536, 75), 56, &"Heading", true)
	BakeryUI.rule(self, Vector2(640, 322), 154)
	BakeryUI.label(self, "Quit Slenderman Gets a Job?", Rect2(383, 339, 514, 46), 23, &"Quiet", true)
	primary = action("Stay", Rect2(447, 417, 175, 51), &"cancel_quit")
	var leave := action("Quit", Rect2(656, 417, 175, 51), &"exit_application")
	BakeryUI.link_vertical([primary, leave])
	primary.focus_neighbor_left = primary.get_path_to(leave)
	primary.focus_neighbor_right = primary.get_path_to(leave)
	leave.focus_neighbor_left = leave.get_path_to(primary)
	leave.focus_neighbor_right = leave.get_path_to(primary)


func handle_back() -> bool:
	requested.emit(&"cancel_quit" if confirm_quit else &"resume")
	return true
