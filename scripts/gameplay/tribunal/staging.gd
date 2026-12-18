extends Control

const Sheet := preload("res://scripts/gameplay/tribunal/cue_sheet.gd")
const LipSync := preload("res://scripts/gameplay/tribunal/lip_sync.gd")
const ART := "res://assets/art/tribunal/%s.webp"
const BAKERY := "res://assets/art/screenplay/%s.webp"
const MEMORIES := ["r15", "s06", "s15", "s22"]
const FOREGROUND := ["watchers", "court_left", "court_right"]
const ENSEMBLE := ["chorus", "oath", "crimson"]


class Shot:
	var art: String
	var start_zoom: float
	var end_zoom: float
	var focus: Vector2
	var pan: float

	func _init(image: String, first: float, last: float, x := 0.5, y := 0.35, travel := 0.0) -> void:
		art = image
		start_zoom = first
		end_zoom = last
		focus = Vector2(x, y)
		pan = travel


# Lines without a cut continue the preceding camera move.
var _shots := {
	"F01.0": Shot.new("r15", 1.00, 1.07, 0.44, 0.52),
	"F02.0": Shot.new("window", 1.26, 1.00),
	"F03.0": Shot.new("street", 1.33, 1.27, 0.00, 0.47, 1.00),
	"F04.0": Shot.new("pizza", 1.00, 1.19, 0.5, 0.31),
	"F05.0": Shot.new("dining", 1.09, 1.23, 0.02, 0.40, 0.86),
	"F06.0": Shot.new("monitors", 1.19, 1.17, 0.02, 0.53, 0.98),
	"F07.0": Shot.new("asleep", 1.00, 1.13, 0.4),
	"F08.0": Shot.new("asleep", 2.00, 2.52, 0.38, 0.22),
	"F09.1": Shot.new("solo", 1.19, 1.00, 0.00, 0.12),
	"F09.3": Shot.new("dining", 1.27, 1.10, 0.22, 0.48),
	"F09.4": Shot.new("pride", 1.00, 1.18, 0.46, 0.18),
	"F10.1": Shot.new("respect", 1.14, 1.02),
	"F10.3": Shot.new("s06", 1.08, 1.36, 0.02, 0.0),
	"F11.1": Shot.new("s15", 1.08, 1.25, 0.10),
	"F11.4": Shot.new("bow", 1.00, 1.14, 0.51),
	"F11.6": Shot.new("reproach", 1.31, 1.41, 0.78, 0.28),
	"F12.1": Shot.new("respect", 1.00, 1.13),
	"F12.4": Shot.new("reproach", 1.00, 1.28, 0.92, 0.18),
	"F13.1": Shot.new("creed", 1.00, 1.17, 0.4, 0.04),
	"F14.1": Shot.new("doubt", 1.21, 1.00, 0.0, 0.12),
	"F14.4": Shot.new("r15", 1.40, 1.47, 0.20),
	"F14.5": Shot.new("s22", 1.31, 1.45, 0.27, 1.00),
	"F14.6": Shot.new("turn", 1.12, 1.00, 0.32, 0.18),
	"F15.1": Shot.new("summon", 1.00, 1.10, 0.15, 0.04, 0.55),
	"F15.2": Shot.new("descent", 1.00, 1.17, 0.49, 0.54),
	"F15.3": Shot.new("ascent", 1.00, 1.12),
	"F16.4": Shot.new("threshold", 1.03, 1.11),
	"F16.5": Shot.new("amnesia", 1.11, 1.02),
	"F16.6": Shot.new("landing", 1.14, 1.00, 0.57),
	"F17.1": Shot.new("duet", 1.00, 1.08, 0.2, 0.19),
	"F17.4": Shot.new("grin", 1.00, 1.17, 0.77),
	"F18.1": Shot.new("teeth", 1.05, 1.23, 0.52, 0.27),
	"F18.3": Shot.new("clown", 1.14, 1.00),
	"F19.4": Shot.new("counter", 1.00, 1.14, 0.31, 0.17),
	"F20.1": Shot.new("soma", 1.08, 1.01),
	"F20.2": Shot.new("alien", 1.01, 1.11, 0.28),
	"F20.3": Shot.new("challenge", 1.00, 1.10, 0.47, 0.14),
	"F20.4": Shot.new("exchange", 1.10, 1.00),
	"F20.6": Shot.new("await", 1.08, 1.00),
	"F21.1": Shot.new("answer", 1.00, 1.05, 0.30, 0.12),
	"F21.4": Shot.new("skeptics", 1.00, 1.11, 0.73),
	"F22.1": Shot.new("demand", 1.00, 1.14, 0.44, 0.22),
	"F22.3": Shot.new("address", 1.09, 1.17, 0.0, 0.0),
	"F22.4": Shot.new("soma", 1.65, 1.73, 0.49, 0.14),
	"F22.5": Shot.new("amnesia", 1.69, 1.77, 0.53, 0.08),
	"F22.6": Shot.new("address", 1.18, 1.06, 0.0, 0.0),
	"F23.1": Shot.new("band", 1.00, 1.05, 0.30, 0.12),
	"F23.2": Shot.new("united", 1.07, 1.00, 0.55),
	"F23.5": Shot.new("teeth", 1.24, 1.38, 0.51, 0.43),
	"F23.6": Shot.new("united", 1.00, 1.05),
	"F24.1": Shot.new("judgment", 1.22, 1.31, 0.51, 0.18),
	"F24.3": Shot.new("s22", 1.45, 1.62, 0.70, 1.0),
	"F24.4": Shot.new("judgment", 1.00, 1.10),
	"F25.1": Shot.new("chorus", 1.00, 1.04, 0.41, 0.0),
	"F26.4": Shot.new("formation", 1.08, 1.00, 0.51, 0.28),
	"F27.1": Shot.new("refuse", 1.00, 1.07, 0.33, 0.72),
	"F28.4": Shot.new("diagonal", 1.11, 1.00, 0.26, 0.46),
	"F29.1": Shot.new("oath", 1.00, 1.04, 0.41, 0.0),
	"F30.4": Shot.new("crimson", 1.04, 1.08, 0.41, 0.0),
	"F30.6": Shot.new("crimson", 1.08, 1.08, 0.41, 0.0),
	"F31.0": Shot.new("crimson", 1.08, 1.00, 0.41, 0.0),
}

var _starts := PackedFloat64Array()
var _cuts: Array[Shot] = []
var _sheet: Sheet
var _end: float
var _index := -1
var _backdrop: Texture2D
var _guests: Array[Texture2D] = []
var _progress: float
var _reduced: bool
var _singers := 0
var _mouth_opening := 0.0


func setup(sheet: Sheet) -> void:
	_sheet = sheet
	# Decode the transparent layers before play so the first chorus needs only one upload.
	for group in FOREGROUND:
		_guests.append(load(ART % group))
	for cue in sheet.cues:
		if _shots.has(cue.cue_id):
			_starts.append(cue.verified_start_seconds)
			_cuts.append(_shots[cue.cue_id])
		if cue.shot_id == 8:
			# The only mid-instrumental cut is the first light on Freddy.
			_starts.append(Sheet.LEAD_WAKES_SECONDS)
			_cuts.append(Shot.new("first_light", 2.52, 1.58, 0.38, 0.18))
	_end = sheet.cues.back().shot_end


func present(seconds: float, reduced: bool) -> void:
	var index := maxi(_starts.bsearch(seconds, false) - 1, 0)
	if index != _index:
		_index = index
		var art := _cuts[index].art
		var path := BAKERY if art in MEMORIES else ART
		_backdrop = load(path % art)
	var end := _starts[index + 1] if index + 1 < _starts.size() else _end
	_reduced = reduced
	_progress = smoothstep(_starts[index], end, seconds)
	if not reduced:
		var cue := _sheet.at(seconds)
		_singers = LipSync.singers_for(cue.speaker)
		_mouth_opening = LipSync.opening_for(cue.cue_id, seconds)
	queue_redraw()


func _draw() -> void:
	if not _backdrop:
		return
	var shot := _cuts[_index]
	var travel := 0.5 if _reduced else _progress
	var zoom := lerpf(shot.start_zoom, shot.end_zoom, travel)
	if _reduced and shot.art == "crimson":
		zoom = 1.0
	var anchor := shot.focus + Vector2(shot.pan * travel, 0.0)
	var light := Color.WHITE
	if shot.art == "asleep":
		light = Color(0.64, 0.69, 0.80)
	elif shot.art == "first_light" and not _reduced:
		light = Color(0.71, 0.75, 0.85).lerp(Color.WHITE, smoothstep(0.0, 0.16, _progress))
	elif _index == _cuts.size() - 1 and not _reduced:
		light = Color.WHITE.lerp(Color(0.46, 0.38, 0.45), _progress)
	_draw_art(shot.art, _backdrop, Rect2((1.0 - zoom) * size * anchor, zoom * size), light)
	if shot.art in ENSEMBLE:
		_draw_front_row(zoom, light)


func _draw_front_row(zoom: float, light: Color) -> void:
	# Keep the two flanks outside the vanishing point of the note lanes.
	var center_width := size.x * 0.58 * zoom
	var center_height := center_width / _guests[0].get_size().aspect()
	var center := Vector2(size.x * 0.445 - center_width / 2.0, size.y - center_height)
	_draw_art(FOREGROUND[0], _guests[0], Rect2(center, Vector2(center_width, center_height)), light)
	var left := Vector2(size.x * 0.46 * zoom, 0.0)
	left.y = left.x / _guests[1].get_size().aspect()
	var right := Vector2(size.x * 0.43 * zoom, 0.0)
	right.y = right.x / _guests[2].get_size().aspect()
	_draw_art(FOREGROUND[1], _guests[1], Rect2(size * Vector2(0.44, 1.0) - left, left), light)
	_draw_art(FOREGROUND[2], _guests[2], Rect2(size.x * 0.57, size.y * 1.06 - right.y, right.x, right.y), light)


func _draw_art(art: String, texture: Texture2D, frame: Rect2, light: Color) -> void:
	draw_texture_rect(texture, frame, false, light)
	if not _reduced:
		LipSync.draw_mouths(self, art, texture, frame, light, _singers, _mouth_opening)
