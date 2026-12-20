class_name Playbill
extends StageScreen

enum Page { PRACTICE, CREDITS, RESULTS, EXIT, SHIFTS }

@export var page: Page
@export var recording: ShiftRecording = preload("res://resources/audio/bakery_shift.tres")

var performance: ScoreManager
var theater := false
var practice_result := false
var failed_result := false
var duet_result := false
var next_shift_available := false
var difficulty := RhythmDifficulty.Level.NORMAL


func _ready() -> void:
	draw_backdrop()
	BakeryUI.tint(self, Color(BakeryUI.NIGHT, 0.38 if GamePrefs.high_contrast else 0.14))
	match page:
		Page.PRACTICE: _practice()
		Page.CREDITS: _credits()
		Page.RESULTS: _results()
		Page.EXIT: _exit_page()
		Page.SHIFTS: _shifts()


func _centered_title(copy: String, y: int, point_size := 74) -> void:
	BakeryUI.label(self, copy, Rect2(190, y, 900, 104), point_size, &"Heading", true)
	BakeryUI.rule(self, Vector2(640, y + 107), 162)


func _practice() -> void:
	_centered_title("Practice", 140)
	BakeryUI.label(
		self, "Ruth will show you which button goes with each lane.",
		Rect2(210, 300, 860, 56), 28, &"Label", true
	)
	primary = action("Start Lesson", Rect2(403, 515, 218, 54), &"practice_play")
	var back := action("Main Menu", Rect2(646, 515, 218, 54), &"main_menu")
	_link_pair(primary, back)


func _shifts() -> void:
	_centered_title("Theater Mode" if theater else "Choose a Shift", 6, 66)
	primary = _shift_choice("Eli’s First Day", recording.title, &"first_shift", 0)
	var rush := _shift_choice("The Morning Rush", "Knead and Shape", &"morning_rush", 1)
	var tribunal := _shift_choice("Slender Must Fall", "", &"slender_must_fall", 2)
	var tea := _shift_choice("Take It Easy, Do It Well", "", &"take_it_easy", 3)
	var passage := _shift_choice("The Weight of a Name", "", &"weight_of_a_name", 4)
	var status := "Completed" if not theater and GamePrefs.confrontation_complete else ""
	var duet := _shift_choice("The Confrontation", status, &"confrontation", 5)
	status = "Completed" if not theater and GamePrefs.night_complete else ""
	var night := _shift_choice("Let the Night Unfold", status, &"night", 6)
	status = "Completed" if not theater and GamePrefs.creed_complete else ""
	var creed := _shift_choice("Freddy’s Creed", status, &"creed", 7)
	status = "Completed" if not theater and GamePrefs.march_complete else ""
	var march := _shift_choice("We March Until It’s Done", status, &"march", 8)
	status = "Completed" if not theater and GamePrefs.courtroom_complete else ""
	var trial := _shift_choice("The Trial of Slenderman", status, &"courtroom", 9)
	status = "Completed" if not theater and GamePrefs.truth_complete else ""
	var truth := _shift_choice("I Choose the Truth", status, &"truth", 10)
	status = "Completed" if not theater and GamePrefs.ruth_complete else ""
	var dawn := _shift_choice("We Shall Rise With Each New Dawn", status, &"ruth", 11)
	var back := action("Main Menu", Rect2(530, 649, 220, 53), &"main_menu")
	BakeryUI.link_vertical([primary, rush, tribunal, tea, passage, duet, night, creed, march, trial, truth, dawn, back])


func _shift_choice(title: String, song: String, destination: StringName, row: int) -> Button:
	var choice := action(title, Rect2(234, 120 + row * 43, 812, 41), destination, &"MenuChoice")
	choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
	choice.add_theme_font_size_override(&"font_size", 33)
	if not song.is_empty():
		BakeryUI.label(choice, song, Rect2(526, 0, 268, 41), 27, &"Quiet")
	return choice


func _credits() -> void:
	_centered_title("Credits", 12, 66)
	_credit_row(117, "Game design", "Slenderman Gets a Job Ultra Game Design Document")
	_credit_row(165, "Music", "%s · %s" % [recording.title, recording.credits])
	_credit_row(213, "", "Knead and Shape and Slender Must Fall · Supplied recordings")
	_credit_row(261, "", "Take It Easy, Do It Well and The Weight of a Name · Supplied recordings")
	_credit_row(309, "", "The Confrontation and Let the Night Unfold · Supplied recordings")
	_credit_row(357, "", "Freddy’s Creed and We March Until It’s Done · Supplied recordings")
	_credit_row(405, "", "The Trial of Slenderman and I Choose the Truth · Supplied recordings")
	_credit_row(453, "", "We Shall Rise With Each New Dawn · Supplied recording")
	_credit_row(501, "Visual assets", "Bakery, headphone, and scare artwork by OpenAI ImageGen")
	_credit_row(549, "Audio", "Dialogue, ambience and effects by ElevenLabs (elevenlabs.io)")
	BakeryUI.label(self, "Special thanks to the Godot Engine community", Rect2(154, 594, 972, 26), 18, &"Quiet", true)
	BakeryUI.label(
		self, "Cinzel Decorative, Cormorant Garamond, and Source Sans 3 · SIL Open Font License",
		Rect2(154, 617, 972, 32), 18, &"Quiet", true
	)
	primary = action("Main Menu", Rect2(537, 656, 206, 50), &"main_menu")


func _credit_row(y: int, role: String, name_or_note: String) -> void:
	BakeryUI.label(self, role, Rect2(190, y, 255, 43), 34, &"Heading")
	BakeryUI.label(self, name_or_note, Rect2(473, y + 3, 652, 42), 23)
	BakeryUI.tint(self, Color(BakeryUI.BRASS, 0.27), Rect2(190, y + 46, 900, 1))


func _results() -> void:
	if duet_result:
		_centered_title("Timing", 59, 70)
	else:
		_centered_title("SHIFT FAILED" if failed_result else "SHIFT COMPLETE", 59, 79)
	var mode := "Practice" if practice_result else RhythmDifficulty.TITLES[difficulty]
	var subtitle := "%s · %s" % [recording.title, mode]
	BakeryUI.label(self, subtitle, Rect2(260, 188, 760, 59), 40, &"Accent", true)
	if performance:
		_result_value("Final Score", str(performance.score), 382)
		_result_value("Accuracy", "%.1f%%" % (performance.accuracy() * 100.0), 640)
		_result_value("Highest Combo", str(performance.highest_combo), 898)
		BakeryUI.rule(self, Vector2(640, 395), 720)
		_result_count("On Beat" if duet_result else "Perfect", performance.perfect, 382)
		_result_count("Close" if duet_result else "Good", performance.good, 640)
		_result_count("Miss", performance.misses, 898)
	else:
		BakeryUI.label(self, "No chart results for this shift.", Rect2(210, 341, 860, 52), 27, &"Label", true)

	var retry_or_replay := "Retry Shift" if failed_result else "Replay Song"
	if next_shift_available:
		primary = action("Next Shift", Rect2(305, 559, 206, 56), &"next_shift")
		var replay := action(retry_or_replay, Rect2(537, 559, 206, 56), &"replay")
		var back := action("Main Menu", Rect2(769, 559, 206, 56), &"main_menu")
		BakeryUI.link_vertical([primary, replay, back])
		replay.focus_neighbor_left = replay.get_path_to(primary)
		replay.focus_neighbor_right = replay.get_path_to(back)
		primary.focus_neighbor_right = primary.get_path_to(replay)
		back.focus_neighbor_left = back.get_path_to(replay)
	else:
		primary = action(retry_or_replay, Rect2(414, 559, 205, 56), &"replay")
		var back := action("Main Menu", Rect2(646, 559, 225, 56), &"main_menu")
		_link_pair(primary, back)


func _result_value(copy: String, value: String, center: int) -> void:
	BakeryUI.label(self, copy, Rect2(center - 120, 267, 240, 32), 23, &"Quiet", true)
	BakeryUI.label(self, value, Rect2(center - 120, 296, 240, 78), 63, &"Heading", true)


func _result_count(copy: String, count: int, center: int) -> void:
	BakeryUI.label(self, copy, Rect2(center - 100, 421, 200, 32), 23, &"Quiet", true)
	BakeryUI.label(self, str(count), Rect2(center - 100, 453, 200, 55), 42, &"Heading", true)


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
