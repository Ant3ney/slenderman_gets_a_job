class_name DifficultyMenu
extends StageScreen

signal selected(level: RhythmDifficulty.Level)

const DESCRIPTIONS: Dictionary[RhythmDifficulty.Level, String] = {
	RhythmDifficulty.Level.SUPER_EASY: "Two keys, single notes",
	RhythmDifficulty.Level.EASY: "More space between notes",
	RhythmDifficulty.Level.NORMAL: "Recommended",
	RhythmDifficulty.Level.HARD: "Quicker runs and more chords",
	RhythmDifficulty.Level.SUPER_HARD: "Dense runs, chords, and overlapping holds",
}

const TEA_DESCRIPTIONS: Dictionary[RhythmDifficulty.Level, String] = {
	RhythmDifficulty.Level.SUPER_EASY: "Two keys, single notes",
	RhythmDifficulty.Level.EASY: "Story · Single taps on strong beats",
	RhythmDifficulty.Level.NORMAL: "Standard · Recommended",
	RhythmDifficulty.Level.HARD: "Showtime · Quicker runs and pairs",
	RhythmDifficulty.Level.SUPER_HARD: "Fast alternations and slide holds",
}

var shift_title := "Eli’s First Day"
var offer_rehearsal := false
var rehearsing := false
var movement := 0
var speed := 1.0


func _ready() -> void:
	draw_backdrop()
	var heading := BakeryUI.label(self, "Choose Difficulty", Rect2(190, 29, 900, 83), 66, &"Heading", true)
	BakeryUI.label(self, shift_title, Rect2(190, 112, 900, 36), 29, &"Accent", true)
	BakeryUI.rule(self, Vector2(640, 157), 172)

	var choices: Array[Control] = []
	for index in RhythmDifficulty.LEVELS.size():
		var level := RhythmDifficulty.LEVELS[index]
		choices.append(_choice(level, 172 + index * 80))
	if offer_rehearsal:
		_add_rehearsal(choices, heading)
	else:
		choices.append(action("Back to Shifts", Rect2(525, 597, 230, 52), &"shifts"))
	BakeryUI.link_vertical(choices)


func _add_rehearsal(choices: Array[Control], heading: Label) -> void:
	const MOVEMENTS := ["Playful", "Mischievous", "Quiet", "Triumphant"]
	const SPEEDS := [1.0, 0.75, 0.9]
	var toggle := BakeryUI.button("Practice")
	var section := BakeryUI.button(MOVEMENTS[0])
	var tempo := BakeryUI.button("100% speed")
	BakeryUI.place(self, toggle, Rect2(234, 597, 162, 52))
	BakeryUI.place(self, section, Rect2(409, 597, 214, 52))
	BakeryUI.place(self, tempo, Rect2(636, 597, 167, 52))
	var back := action("Back to Shifts", Rect2(816, 597, 230, 52), &"shifts")
	section.disabled = true
	tempo.disabled = true
	toggle.pressed.connect(func() -> void:
		rehearsing = not rehearsing
		heading.text = "Practice" if rehearsing else "Choose Difficulty"
		toggle.text = "Full Shift" if rehearsing else "Practice"
		section.disabled = not rehearsing
		tempo.disabled = not rehearsing
		toggle.focus_neighbor_right = toggle.get_path_to(section if rehearsing else back)
		back.focus_neighbor_left = back.get_path_to(tempo if rehearsing else toggle)
	)
	section.pressed.connect(func() -> void:
		movement = (movement + 1) % MOVEMENTS.size()
		section.text = MOVEMENTS[movement]
	)
	tempo.pressed.connect(func() -> void:
		speed = SPEEDS[(SPEEDS.find(speed) + 1) % SPEEDS.size()]
		tempo.text = "%d%% speed" % roundi(speed * 100.0)
	)
	choices.append_array([toggle, section, tempo, back])


func _choice(level: RhythmDifficulty.Level, y: int) -> Button:
	var recommended := level == RhythmDifficulty.Level.NORMAL
	var control := BakeryUI.button(RhythmDifficulty.TITLES[level], &"StartButton" if recommended else &"MenuChoice")
	control.alignment = HORIZONTAL_ALIGNMENT_LEFT
	control.add_theme_font_size_override(&"font_size", 38)
	BakeryUI.place(self, control, Rect2(234, y, 812, 66))
	control.pressed.connect(func() -> void: selected.emit(level))
	if recommended:
		control.add_theme_font_override(&"font", get_theme_font(&"font", &"MenuChoice"))
		primary = control
	var descriptions := TEA_DESCRIPTIONS if offer_rehearsal else DESCRIPTIONS
	BakeryUI.label(control, descriptions[level], Rect2(299, 0, 490, 66), 26, &"Label" if recommended else &"Quiet")
	return control


func handle_back() -> bool:
	requested.emit(&"shifts")
	return true
