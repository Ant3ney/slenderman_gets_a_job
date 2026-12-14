class_name NoteHighway
extends Control

const RIM := Color("#b69a60")
const CATCH := Color("#e9d7ad")
const BACK := -NoteRenderer.BEHIND
const FRONT := NoteRenderer.APPROACH
const STRIKE_LIFETIME := 0.34
const LANE_ACTIONS := ["Press", "Fold", "Slide", "Check"]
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
var _keys: Array[Label] = []
var _hits := PackedFloat64Array([-10.0, -10.0, -10.0, -10.0])
var _time := 0.0
var _visual_time := 0.0
var _held := 0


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
		var key_bounds := Rect2(x - 36.0, NoteRenderer.RECEPTOR_Y + 22.0, 72, 36)
		var label := BakeryUI.label(self, GamePrefs.key_label(lane), key_bounds, 22, &"Label", true)
		_keys.append(label)
		var action_bounds := Rect2(x - 48.0, NoteRenderer.RECEPTOR_Y + 58.0, 96, 23)
		BakeryUI.label(self, LANE_ACTIONS[lane], action_bounds, 18, &"Label", true)
	GamePrefs.bindings_changed.connect(_refresh_keys)
	GamePrefs.accessibility_changed.connect(queue_redraw)


func setup(chart: Beatmap, judge: InputJudge) -> void:
	_chart = chart
	_renderer.setup(chart, judge)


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


func _refresh_keys() -> void:
	for lane in Beatmap.LANE_COUNT:
		_keys[lane].text = GamePrefs.key_label(lane)


func _lane_shape(left: float, right: float) -> PackedVector2Array:
	return PackedVector2Array([
		NoteRenderer.project(left, FRONT), NoteRenderer.project(right, FRONT),
		NoteRenderer.project(right, BACK), NoteRenderer.project(left, BACK)
	])


func _draw() -> void:
	draw_colored_polygon(_shadow, Color("#080e17ad"))
	for lane in Beatmap.LANE_COUNT:
		_draw_lane(lane)
	_draw_markers()
	var half := NoteRenderer.HALF_WIDTH
	_draw_rail(-half, Color(RIM, 0.86), 2.0)
	_draw_rail(half, Color(RIM, 0.86), 2.0)
	draw_line(NoteRenderer.project(-half, 0.0), NoteRenderer.project(half, 0.0), CATCH, 2.0, true)
	for lane in Beatmap.LANE_COUNT:
		_draw_receptor(lane)


func _draw_lane(lane: int) -> void:
	var paint: Color = NoteRenderer.PAINT[lane]
	var pressed := (_held & (1 << lane)) != 0
	var recent := maxf(0.0, 1.0 - (_time - _hits[lane]) / STRIKE_LIFETIME)
	var opacity := 0.43 if GamePrefs.high_contrast else 0.30
	var surface := Color("#111d28").lerp(paint, 0.30 if pressed else 0.08)
	draw_colored_polygon(_lane_shapes[lane], Color(surface.lightened(recent * 0.18), opacity))
	if lane > 0:
		var x := lane * NoteRenderer.LANE_WIDTH - NoteRenderer.HALF_WIDTH
		_draw_rail(x, Color(CATCH, 0.60), 1.0)


func _draw_markers() -> void:
	if not _chart:
		return
	var first := _chart.markers.bsearch(_visual_time + BACK)
	var last := _chart.markers.bsearch(_visual_time + FRONT, false)
	for index in range(first, last):
		var at := _chart.markers[index] - _visual_time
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
	var elapsed := _time - _hits[lane]
	var flash := clampf(1.0 - elapsed / STRIKE_LIFETIME, 0.0, 1.0)
	draw_set_transform(center)
	draw_colored_polygon(_receptor, Color("#0b151e"))
	draw_colored_polygon(_receptor_inner, paint if pressed else paint.darkened(0.71))
	draw_polyline(_receptor_rim, paint.lightened(flash * 0.4), 2.0 + flash, true)
	draw_set_transform(Vector2.ZERO)

	var key := Rect2(center + Vector2(-28, 23), Vector2(56, 34))
	draw_rect(key, Color("#0b151eee"))
	draw_rect(key, Color(paint, 0.85 if pressed else 0.52), false, 1.0)
	if flash > 0.0:
		draw_circle(center, 12.0 + (1.0 - flash) * 30.0, Color(paint, flash * 0.22))
		if not GamePrefs.reduced_motion:
			for index in SPARK_DIRECTIONS.size():
				var direction: Vector2 = SPARK_DIRECTIONS[index]
				var origin := center + Vector2((index - 3) * 6.0, -5.0)
				var spark := origin + direction * (10.0 + elapsed * 120.0)
				draw_circle(spark, 1.8 + flash, Color(paint.lightened(0.43), flash * 0.91))
