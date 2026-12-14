class_name RhythmHUD
extends Control

const LANE_COUNT := 4
const LANE_HEIGHT := 182.0
const JUDGMENT_Y := 103.0
const LANE_TINTS := [Color("#d69a51"), Color("#a8bb8a"), Color("#9cbace"), Color("#d8a196")]
const LANE_PANELS := [Color("#392d21"), Color("#26352c"), Color("#23333c"), Color("#392a2c")]

var _active: Array[bool] = [false, false, false, false]
var _keyboard: Array[Label] = []


func _ready() -> void:
	GamePrefs.bindings_changed.connect(_refresh_bindings)
	GamePrefs.accessibility_changed.connect(queue_redraw)
	resized.connect(_align_labels)
	for lane in LANE_COUNT:
		var center := (lane + 0.5) * size.x / LANE_COUNT
		var action := BakeryUI.label(
			self, GamePrefs.ACTION_NAMES[lane], Rect2(center - 73, 113, 146, 35), 27, &"Heading", true
		)
		action.name = "Action%d" % lane
		var keyboard := BakeryUI.label(
			self, GamePrefs.key_label(lane), Rect2(center - 45, 147, 36, 25), 18, &"Label", true
		)
		_keyboard.append(keyboard)
		var pad := BakeryUI.label(
			self, GamePrefs.PAD_LABELS[lane], Rect2(center + 9, 147, 36, 25), 16, &"Quiet", true
		)
		pad.name = "Controller%d" % lane


func _align_labels() -> void:
	if _keyboard.size() != LANE_COUNT:
		return
	for lane in LANE_COUNT:
		var center := (lane + 0.5) * size.x / LANE_COUNT
		get_node("Action%d" % lane).position.x = center - 73
		_keyboard[lane].position.x = center - 45
		get_node("Controller%d" % lane).position.x = center + 9
	queue_redraw()


func _refresh_bindings() -> void:
	for lane in _keyboard.size():
		_keyboard[lane].text = GamePrefs.key_label(lane)


func set_active(lane: int, active: bool) -> void:
	_active[lane] = active
	queue_redraw()


func clear() -> void:
	_active.fill(false)
	queue_redraw()


func _draw() -> void:
	var lane_width := size.x / LANE_COUNT
	var high_contrast := GamePrefs.high_contrast
	var edge := Color("#f5d590") if high_contrast else Color("#b69a60b8")
	draw_rect(Rect2(Vector2(0, -1), Vector2(size.x, LANE_HEIGHT + 2)), Color("#081016"))
	for lane in LANE_COUNT:
		var x := lane * lane_width
		var tint: Color = LANE_TINTS[lane]
		var panel: Color = Color("#090e15") if high_contrast else LANE_PANELS[lane]
		if _active[lane]:
			panel = tint.darkened(0.46)
		draw_rect(Rect2(x + 1, 1, lane_width - 2, LANE_HEIGHT - 2), panel)
		draw_rect(Rect2(x + 1, 1, lane_width - 2, 3), Color(tint, 1.0 if _active[lane] else 0.76))
		draw_line(Vector2(x, 0), Vector2(x, LANE_HEIGHT), edge)
		var center := x + lane_width / 2.0
		var shape_color := Color.WHITE if high_contrast or _active[lane] else tint
		_draw_symbol(lane, Vector2(center, 58), shape_color)
		var keycap := Rect2(center - 45, 147, 36, 25)
		draw_rect(keycap, Color("#0a121aee"))
		draw_rect(keycap, Color(tint, 0.72), false, 1)
	draw_rect(Rect2(0, 0, size.x, LANE_HEIGHT), edge, false, 1)
	draw_line(Vector2(0, JUDGMENT_Y), Vector2(size.x, JUDGMENT_Y), Color(BakeryUI.IVORY, 0.945), 2.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(-1, JUDGMENT_Y), Vector2(-9, JUDGMENT_Y - 5), Vector2(-9, JUDGMENT_Y + 5)
	]), BakeryUI.IVORY)
	draw_colored_polygon(PackedVector2Array([
		Vector2(size.x + 1, JUDGMENT_Y), Vector2(size.x + 9, JUDGMENT_Y - 5), Vector2(size.x + 9, JUDGMENT_Y + 5)
	]), BakeryUI.IVORY)


func _draw_symbol(lane: int, center: Vector2, ink: Color) -> void:
	match lane:
		0:
			draw_arc(center, 14.0, 0.0, TAU, 36, ink, 3.0, true)
		1:
			draw_polyline(PackedVector2Array([
				center + Vector2(-13, -6), center + Vector2(0, 7), center + Vector2(13, -6)
			]), ink, 3.0, true)
		2:
			draw_line(center - Vector2(15, 0), center + Vector2(14, 0), ink, 3.0, true)
			draw_polyline(PackedVector2Array([
				center + Vector2(5, -9), center + Vector2(15, 0), center + Vector2(5, 9)
			]), ink, 3.0, true)
		3:
			draw_rect(Rect2(center - Vector2(12, 12), Vector2(24, 24)), ink, false, 3.0)
