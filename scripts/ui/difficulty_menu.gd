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

var shift_title := "Eli’s First Day"


func _ready() -> void:
	draw_backdrop()
	BakeryUI.label(self, "Choose Difficulty", Rect2(190, 29, 900, 83), 66, &"Heading", true)
	BakeryUI.label(self, shift_title, Rect2(190, 112, 900, 36), 29, &"Accent", true)
	BakeryUI.rule(self, Vector2(640, 157), 172)

	var choices: Array[Control] = []
	for index in RhythmDifficulty.LEVELS.size():
		var level := RhythmDifficulty.LEVELS[index]
		choices.append(_choice(level, 172 + index * 80))
	choices.append(action("Back to Shifts", Rect2(525, 597, 230, 52), &"shifts"))
	BakeryUI.link_vertical(choices)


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
	BakeryUI.label(control, DESCRIPTIONS[level], Rect2(299, 0, 490, 66), 26, &"Label" if recommended else &"Quiet")
	return control


func handle_back() -> bool:
	requested.emit(&"shifts")
	return true
