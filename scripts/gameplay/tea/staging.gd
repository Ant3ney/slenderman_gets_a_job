extends Node2D

const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")
const Poses := preload("res://scripts/gameplay/tea/poses.gd")
const ART := "res://assets/art/tea/%s.webp"
const DIALOGUE_FOCUS := {
	"pre01": {"Slenderman": 0.18, "Eli": 0.68},
	"pre02": {"Slenderman": 0.02, "Eli": 0.30, "Tomas": 0.66, "Ben": 1.0},
	"pre03": {"Slenderman": 0.28, "Eli": 1.0, "Tomas": 0.0, "Ben": 0.76},
	"pre04": {"Ruth": 0.0, "Slenderman": 0.12, "Tomas": 0.53, "Ben": 0.78, "Eli": 1.0},
	"pre05": {"Slenderman": 0.43, "Eli": 1.0, "Tomas": 0.07, "Ben": 0.86},
	"pre06": {"Slenderman": 1.0, "Eli": 0.64, "Tomas": 0.0, "Ben": 0.35},
	"post01": {"Slenderman": 0.75, "Tomas": 0.28, "Ben": 0.03},
	"post02": {"Slenderman": 0.76, "Eli": 1.0, "Tomas": 0.28, "Ben": 0.04},
	"post03": {"Ruth": 0.48, "Slenderman": 0.73, "Eli": 1.0, "Tomas": 0.22, "Ben": 0.0},
}

var shot := ""
var _image: Texture2D
var _next: Texture2D
var _poses := Poses.new()


func _ready() -> void:
	add_child(_poses)


static func order_at(line: int) -> String:
	@warning_ignore("integer_division")
	var stanza := 1 + line / 3
	if stanza < 16:
		return "Morning order · 3 trays"
	if stanza < 28:
		return "Morning order · 1 tray filled"
	if stanza < 30:
		return "Ben takes the last 2 trays"
	if stanza == 30:
		return "Morning order · 3 trays baked"
	if stanza < 36:
		return ["New order · 6 trays", "6 trays in the oven", "First trays cooling",
			"4 trays left to send", "2 trays left to send"][stanza - 31]
	if stanza == 36:
		return ["2 trays to check", "First tray checked", "Both trays checked"][line % 3]
	if stanza == 37 and line % 3 == 0:
		return "Last 2 trays to the rack"
	return "6 trays sent · Bench clean" if stanza >= 38 else "6 trays sent · Clean up"


func show_shot(key: String) -> void:
	if shot == key:
		return
	shot = key
	var path := ART % key
	_image = _next if _next and _next.resource_path == path else load(path) as Texture2D
	_next = null
	queue_redraw()


func frame_dialogue(speaker: String, scene_time: float, elapsed: float) -> void:
	_poses.hide()
	if GamePrefs.reduced_motion:
		_frame(1.0, 0.5)
		return
	if shot == "post04":
		_frame(lerpf(1.24, 1.0, smoothstep(0.0, 5.8, scene_time)), 0.5)
		return
	var actors: Dictionary = DIALOGUE_FOCUS.get(shot, {})
	if actors.has(speaker):
		_frame(1.32 + 0.035 * smoothstep(0.0, 3.0, elapsed), actors[speaker])
	else:
		_frame(1.0 + 0.055 * smoothstep(0, 5, scene_time), 0.5)


func frame_song(seconds: float, line: int, singing: bool) -> void:
	if seconds >= Sheet.LINES[-1][1]:
		show_shot("toast")
		_poses.hide()
		_frame(1.0, 0.5)
		return
	if line < 0:
		_poses.hide()
		show_shot("pre06")
		_frame(1.0 + 0.09 * smoothstep(0.0, Sheet.LINES[0][0], seconds), 0.12)
		return
	var first := line - line % 3
	@warning_ignore("integer_division")
	var stanza := first / 3 + 1
	show_shot("m%02d" % stanza)
	_poses.show()
	_poses.perform(shot, seconds, line, singing)
	var start: float = Sheet.LINES[first][0]
	var end: float = Sheet.LINES[first + 2][1]
	var push := smoothstep(start, end, seconds)
	if stanza % 10 == 0:
		_frame(1.055 - 0.055 * push, 0.5)
	elif stanza in [1, 5, 8, 16, 18, 23, 33, 34]:
		_frame(1.0 + 0.075 * smoothstep(Sheet.LINES[first + 1][0], end, seconds), 0.5)
	else:
		_frame(1.0 + 0.04 * push, 0.5)
	if not _next and stanza < 40 and seconds > end - 1.0:
		_next = load(ART % ("m%02d" % (stanza + 1))) as Texture2D


func _frame(zoom: float, x: float) -> void:
	if GamePrefs.reduced_motion:
		zoom = 1.0
	scale = Vector2.ONE * zoom
	position = Vector2(x, 0.29) * BakeryUI.STAGE.size * (1.0 - zoom)


func _draw() -> void:
	if _image:
		draw_texture_rect(_image, BakeryUI.STAGE, false)
