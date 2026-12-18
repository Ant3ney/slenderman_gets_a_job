class_name NoteHighway
extends Control

const RIM := Color("#b69a60")
const CATCH := Color("#e9d7ad")
const BACK := -NoteRenderer.BEHIND
const FRONT := NoteRenderer.APPROACH
const STRIKE_LIFETIME := 0.34
const LANE_ACTIONS := ["Press", "Fold", "Slide", "Check"]
var voice_labels := ["Tenor pulse", "Tenor answer", "Bass pulse", "Bass answer"]
var duet := false
var solid_backing := false
var preview_seconds := FRONT
var label_keyboard_notes := false
var _receptor := PackedVector2Array([
	Vector2(-46, 0), Vector2(-37, -12), Vector2(37, -12), Vector2(46, 0),
	Vector2(37, 12), Vector2(-37, 12)
])
var _receptor_inner := PackedVector2Array([
	Vector2(-38, 0), Vector2(-31, -8), Vector2(31, -8), Vector2(38, 0),
	Vector2(31, 8), Vector2(-31, 8)
])
var _receptor_rim := PackedVector2Array([
	Vector2(-46, 0), Vector2(-37, -12), Vector2(37, -12), Vector2(46, 0),
	Vector2(37, 12), Vector2(-37, 12), Vector2(-46, 0)
])
const SPARK_DIRECTIONS := [
	Vector2(-1.0, -0.55), Vector2(-0.8, -0.96), Vector2(-0.36, -1.22),
	Vector2(0.0, -0.88), Vector2(0.42, -1.2), Vector2(0.84, -0.85), Vector2(1.1, -0.56)
]

var _chart: Beatmap
var _renderer := NoteRenderer.new()
var _lane_shapes: Array[PackedVector2Array] = []
var _shadow := PackedVector2Array()
var _binding_labels: Array[Label] = []
var _hits := PackedFloat64Array([-10.0, -10.0, -10.0, -10.0])
var _time := 0.0
var _visual_time := 0.0
var _held := 0
var _guide_lane := -1


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var half := NoteRenderer.HALF_WIDTH
	_shadow = _lane_shape(-half - 7.0, half + 7.0)
	for lane in Beatmap.LANE_COUNT:
		var left := lane * NoteRenderer.LANE_WIDTH - half
		_lane_shapes.append(_lane_shape(left, left + NoteRenderer.LANE_WIDTH))
	add_child(_renderer)

	for lane in Beatmap.LANE_COUNT:
		var x := NoteRenderer.CENTER + NoteRenderer.lane_x(lane)
		var key_bounds := Rect2(x - 52.0, NoteRenderer.RECEPTOR_Y + 22.0, 104, 36)
		_binding_labels.append(BakeryUI.label(self, "", key_bounds, 22, &"Label", true))
		var action_bounds := Rect2(x - 55.0, NoteRenderer.RECEPTOR_Y + 58.0, 110, 23)
		var copy: String = voice_labels[lane] if duet else LANE_ACTIONS[lane]
		BakeryUI.label(self, copy, action_bounds, 17 if duet else 18, &"Label", true)
	GamePrefs.bindings_changed.connect(_refresh_prompts)
	ControllerInput.prompts_changed.connect(_refresh_prompts)
	GamePrefs.accessibility_changed.connect(queue_redraw)
	_refresh_prompts()


func setup(chart: Beatmap, judge: InputJudge) -> void:
	_chart = chart
	_renderer.setup(chart, judge)
	_renderer.travel_rate = FRONT / preview_seconds


func lane_at(viewport_position: Vector2) -> int:
	if not is_visible_in_tree():
		return -1
	var local_position := make_canvas_position_local(viewport_position)
	for lane in _lane_shapes.size():
		if Geometry2D.is_point_in_polygon(local_position, _lane_shapes[lane]):
			return lane
	return -1


func guide_lane(lane: int) -> void:
	_guide_lane = lane
	queue_redraw()


func reset() -> void:
	_hits.fill(-10.0)
	_held = 0


func strike(lane: int, time: float) -> void:
	_hits[lane] = time


func render(audible_time: float, visual_time: float, held: int) -> void:
	_time = audible_time
	_visual_time = visual_time
	_held = held
	_renderer.frame(_visual_time, GamePrefs.high_contrast)
	queue_redraw()


func _refresh_prompts() -> void:
	var controller := ControllerInput.using_controller()
	var note_prompts := PackedStringArray()
	for lane in Beatmap.LANE_COUNT:
		var label := _binding_labels[lane]
		label.text = GamePrefs.active_lane_label(lane)
		label.add_theme_font_size_override(&"font_size", 19 if controller else 22)
		if controller or label_keyboard_notes:
			note_prompts.append(label.text)
	_renderer.set_button_prompts(note_prompts, get_theme_default_font())
	queue_redraw()


func _lane_shape(left: float, right: float) -> PackedVector2Array:
	return PackedVector2Array([
		NoteRenderer.project(left, FRONT), NoteRenderer.project(right, FRONT),
		NoteRenderer.project(right, BACK), NoteRenderer.project(left, BACK)
	])


func _draw() -> void:
	draw_colored_polygon(_shadow, Color("#080e17") if solid_backing else Color("#080e17ad"))
	for lane in Beatmap.LANE_COUNT:
		_draw_lane(lane)
	_draw_markers()
	var half := NoteRenderer.HALF_WIDTH
	_draw_rail(-half, Color(RIM, 0.86), 2.0)
	_draw_rail(half, Color(RIM, 0.86), 2.0)
	if _guide_lane >= 0:
		var left := _guide_lane * NoteRenderer.LANE_WIDTH - half
		_draw_rail(left, NoteRenderer.PAINT[_guide_lane], 2.5)
		_draw_rail(left + NoteRenderer.LANE_WIDTH, NoteRenderer.PAINT[_guide_lane], 2.5)
	draw_line(NoteRenderer.project(-half, 0.0), NoteRenderer.project(half, 0.0), CATCH, 2.0, true)
	for lane in Beatmap.LANE_COUNT:
		_draw_receptor(lane)


func _draw_lane(lane: int) -> void:
	var paint: Color = NoteRenderer.PAINT[lane]
	var pressed := (_held & (1 << lane)) != 0
	var recent := maxf(0.0, 1.0 - (_time - _hits[lane]) / STRIKE_LIFETIME)
	var opacity := 0.43 if GamePrefs.high_contrast else 0.30
	var surface := Color("#111d28").lerp(paint, 0.30 if pressed else 0.08)
	if duet and _guide_lane >= 0 and (lane >> 1) == (_guide_lane >> 1):
		surface = surface.lerp(paint, 0.19)
		opacity = 0.72
	if lane == _guide_lane:
		surface = surface.lerp(paint, 0.36)
		opacity = 0.72
	draw_colored_polygon(_lane_shapes[lane], Color(surface.lightened(recent * 0.18), opacity))
	if lane > 0:
		var x := lane * NoteRenderer.LANE_WIDTH - NoteRenderer.HALF_WIDTH
		_draw_rail(x, Color(CATCH, 0.60), 1.0)


func _draw_markers() -> void:
	if not _chart:
		return
	var first := _chart.markers.bsearch(_visual_time + BACK)
	var last := _chart.markers.bsearch(_visual_time + preview_seconds, false)
	for index in range(first, last):
		var at := _chart.markers[index] - _visual_time
		if at > 0:
			at *= _renderer.travel_rate
		var half := NoteRenderer.HALF_WIDTH - 3.0
		var alpha := 0.33 * smoothstep(0.0, 0.33, FRONT - at)
		alpha *= smoothstep(BACK, 0.0, at) if at < 0.0 else 1.0
		var weight := 1.9 * NoteRenderer.depth_scale(at)
		draw_line(NoteRenderer.project(-half, at), NoteRenderer.project(half, at), Color(CATCH, alpha), weight, true)


func _draw_rail(x: float, color: Color, width: float) -> void:
	draw_line(NoteRenderer.project(x, FRONT), NoteRenderer.project(x, BACK), color, width, true)


func _draw_receptor(lane: int) -> void:
	var center := NoteRenderer.project(NoteRenderer.lane_x(lane), 0.0)
	var paint: Color = NoteRenderer.PAINT[lane]
	var pressed := (_held & (1 << lane)) != 0
	var guided := lane == _guide_lane
	var elapsed := _time - _hits[lane]
	var flash := clampf(1.0 - elapsed / STRIKE_LIFETIME, 0.0, 1.0)
	draw_set_transform(center)
	draw_colored_polygon(_receptor, Color("#0b151e"))
	var idle_color := paint.darkened(0.43 if guided else 0.71)
	draw_colored_polygon(_receptor_inner, paint if pressed else idle_color)
	draw_polyline(_receptor_rim, paint.lightened(flash * 0.4), 2.0 + flash, true)
	draw_set_transform(Vector2.ZERO)

	var key_width := 100.0 if ControllerInput.using_controller() else 56.0
	var key := Rect2(center + Vector2(-key_width * 0.5, 23), Vector2(key_width, 34))
	draw_rect(key, Color("#0b151eee"))
	draw_rect(key, Color(paint, 0.95 if pressed or guided else 0.52), false, 1.0)
	if flash > 0.0 and not duet:
		draw_circle(center, 12.0 + (1.0 - flash) * 30.0, Color(paint, flash * 0.22))
		if not GamePrefs.reduced_motion:
			for index in SPARK_DIRECTIONS.size():
				var direction: Vector2 = SPARK_DIRECTIONS[index]
				var origin := center + Vector2((index - 3) * 6.0, -5.0)
				var spark := origin + direction * (10.0 + elapsed * 120.0)
				draw_circle(spark, 1.8 + flash, Color(paint.lightened(0.43), flash * 0.91))
