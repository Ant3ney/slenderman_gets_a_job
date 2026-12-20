class_name DifficultyMenu
extends StageScreen

signal selected(level: RhythmDifficulty.Level)

const CreedTimeline := preload("res://scripts/gameplay/creed/timeline.gd")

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

const DUET_DESCRIPTIONS: Dictionary[RhythmDifficulty.Level, String] = {
	RhythmDifficulty.Level.SUPER_EASY: "One pulse key per voice",
	RhythmDifficulty.Level.EASY: "Story · Trade phrases across four lanes",
	RhythmDifficulty.Level.NORMAL: "Standard · Offbeats and paired taps",
	RhythmDifficulty.Level.HARD: "Showtime · Fast runs and chords",
	RhythmDifficulty.Level.SUPER_HARD: "Rapid runs and two-hand chords",
}

const NIGHT_DESCRIPTIONS: Dictionary[RhythmDifficulty.Level, String] = {
	RhythmDifficulty.Level.SUPER_EASY: "One pulse key per voice",
	RhythmDifficulty.Level.EASY: "Story · Melody and offbeats",
	RhythmDifficulty.Level.NORMAL: "Standard · Offbeats and chords",
	RhythmDifficulty.Level.HARD: "Showtime · Fast runs and chords",
	RhythmDifficulty.Level.SUPER_HARD: "Sixteenth-note runs and chords",
}

const CREED_DESCRIPTIONS: Dictionary[RhythmDifficulty.Level, String] = {
	RhythmDifficulty.Level.SUPER_EASY: "Two lanes, single taps",
	RhythmDifficulty.Level.EASY: "Story · Follow each phrase",
	RhythmDifficulty.Level.NORMAL: "Standard · Follow the waltz",
	RhythmDifficulty.Level.HARD: "Showtime · Play the full melody",
	RhythmDifficulty.Level.SUPER_HARD: "Fast runs and chords",
}

const MARCH_DESCRIPTIONS: Dictionary[RhythmDifficulty.Level, String] = {
	RhythmDifficulty.Level.SUPER_EASY: "Single taps on the march",
	RhythmDifficulty.Level.EASY: "Story · Follow each call and reply",
	RhythmDifficulty.Level.NORMAL: "Standard · Keep the drum pulse",
	RhythmDifficulty.Level.HARD: "Showtime · Offbeats and pairs",
	RhythmDifficulty.Level.SUPER_HARD: "Dense runs and chords",
}

const COURTROOM_DESCRIPTIONS: Dictionary[RhythmDifficulty.Level, String] = {
	RhythmDifficulty.Level.EASY: "Story · Single taps on strong beats",
	RhythmDifficulty.Level.NORMAL: "Standard · Offbeats, pairs and holds",
	RhythmDifficulty.Level.HARD: "Showtime · Fast runs and chords",
}

var courtroom := false
var truth := false
var ruth := false
var shift_title := "Eli’s First Day"
var offer_rehearsal := false
var duet := false
var night := false
var creed := false
var march := false
var rehearsing := false
var movement := 0
var speed := 1.0


func _ready() -> void:
	draw_backdrop()
	var heading := BakeryUI.label(self, "Choose Difficulty", Rect2(190, 29, 900, 83), 66, &"Heading", true)
	BakeryUI.label(self, shift_title, Rect2(190, 112, 900, 36), 29, &"Accent", true)
	BakeryUI.rule(self, Vector2(640, 157), 172)

	var choices: Array[Control] = []
	var levels := RhythmDifficulty.COURTROOM_CHARTS.keys() if courtroom else RhythmDifficulty.LEVELS
	for index in levels.size():
		choices.append(_choice(levels[index], (233 + 96 * index) if courtroom else (172 + 80 * index)))
	if offer_rehearsal:
		_add_rehearsal(choices, heading)
	else:
		choices.append(action("Back to Shifts", Rect2(525, 597, 230, 52), &"shifts"))
	BakeryUI.link_vertical(choices)


func _add_rehearsal(choices: Array[Control], heading: Label) -> void:
	var movements := ["Recognition", "Testimony", "Provocation", "Apology"] if duet else [
		"Playful", "Mischievous", "Quiet", "Triumphant"
	]
	if night:
		movements = ["Passage", "The warning", "Refusal", "One word", "Confession"]
	if creed:
		movements = CreedTimeline.SECTIONS.keys()
	if march:
		movements = ["Arrival", "Clearing town", "The officer", "Dawn"]
	if courtroom:
		movements = ["Opening", "Commander", "Reprise", "Bakers", "Confession"]
	if truth:
		movements = ["Oath", "Memories", "Grief", "Revelation", "The plan", "Truth"]
	if ruth:
		movements = ["Opening", "The broom", "Eli", "The bench", "Ensemble", "Finale", "Applause"]
	const SPEEDS := [1.0, 0.75, 0.9]
	var toggle := BakeryUI.button("Practice")
	var section := BakeryUI.button(movements[0])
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
		movement = (movement + 1) % movements.size()
		section.text = movements[movement]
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
	if courtroom:
		descriptions = COURTROOM_DESCRIPTIONS
	elif march:
		descriptions = MARCH_DESCRIPTIONS
	elif creed:
		descriptions = CREED_DESCRIPTIONS
	elif night:
		descriptions = NIGHT_DESCRIPTIONS
	elif duet:
		descriptions = DUET_DESCRIPTIONS
	BakeryUI.label(control, descriptions[level], Rect2(299, 0, 490, 66), 26, &"Label" if recommended else &"Quiet")
	return control


func handle_back() -> bool:
	requested.emit(&"shifts")
	return true
