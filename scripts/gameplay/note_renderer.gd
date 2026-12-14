class_name NoteRenderer
extends Node2D

const CENTER := 640.0
const VANISH_Y := 395.0
const RECEPTOR_Y := 628.0
const LANE_WIDTH := 115.0
const HALF_WIDTH := LANE_WIDTH * Beatmap.LANE_COUNT * 0.5
const APPROACH := 2.25
const BEHIND := 0.20
const DEPTH := 1.27

const PAINT := [
	Color("#f0ac73"), Color("#b4d29c"), Color("#a8d5eb"), Color("#eb9fa3")
]
var _edge := PackedVector2Array([
	Vector2(-39, -1), Vector2(-31, -9), Vector2(31, -9), Vector2(39, -1),
	Vector2(39, 6), Vector2(30, 13), Vector2(-30, 13), Vector2(-39, 6)
])
var _top := PackedVector2Array([
	Vector2(-38, -3), Vector2(-28, -13), Vector2(28, -13), Vector2(38, -3),
	Vector2(29, 6), Vector2(-29, 6)
])
var _face := PackedVector2Array([
	Vector2(-29, -3), Vector2(-23, -9), Vector2(23, -9), Vector2(29, -3),
	Vector2(23, 2), Vector2(-23, 2)
])
var _chevron := PackedVector2Array([Vector2(-6, -5), Vector2(0, 0), Vector2(6, -5)])
var _diamond := PackedVector2Array([Vector2(-5, -3), Vector2(0, -7), Vector2(5, -3), Vector2(0, 1), Vector2(-5, -3)])

var _chart: Beatmap
var _judge: InputJudge
var _pool := PackedInt32Array()
var _slot_count := 0
var _time := 0.0
var _high_contrast := false
var _trail := PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO])


static func depth_scale(distance: float) -> float:
	return 1.0 / (1.0 + DEPTH * distance)


static func project(x: float, distance: float) -> Vector2:
	var scale := depth_scale(distance)
	return Vector2(CENTER + x * scale, VANISH_Y + (RECEPTOR_Y - VANISH_Y) * scale)


static func lane_x(lane: int) -> float:
	return (lane + 0.5) * LANE_WIDTH - HALF_WIDTH


func setup(chart: Beatmap, judge: InputJudge) -> void:
	_chart = chart
	_judge = judge
	if chart:
		_pool.resize(chart.size())


func frame(time: float, high_contrast: bool) -> void:
	_time = time
	_high_contrast = high_contrast
	_slot_count = 0
	if _chart:
		# Slots belong to the chart and are recycled as the visible time range shifts.
		var first := _chart.times.bsearch(time - BEHIND - _chart.longest_hold)
		var last := _chart.times.bsearch(time + APPROACH, false)
		for note in range(first, last):
			var state := _judge.states[note]
			if _chart.ends[note] < time - BEHIND or state == InputJudge.NoteState.HIT or state == InputJudge.NoteState.SKIPPED:
				continue
			_pool[_slot_count] = note
			_slot_count += 1
	queue_redraw()


func _draw() -> void:
	# Draw distant notes first so foreground caps occlude distant ones.
	for slot in range(_slot_count - 1, -1, -1):
		var note := _pool[slot]
		var lane := _chart.lanes[note]
		var distance := _chart.times[note] - _time
		var end := _chart.ends[note] - _time
		var state := _judge.states[note]
		var held := state == InputJudge.NoteState.HOLDING
		var missed := state == InputJudge.NoteState.MISSED
		var paint: Color = PAINT[lane]
		if end > distance:
			_draw_trail(lane, 0.0 if held else distance, end, paint, missed)

		if held:
			_draw_cap(lane, 0.0, paint, 1.0)
		elif distance >= -BEHIND:
			var fade_in := smoothstep(0.0, 0.34, APPROACH - distance)
			var fade_out := smoothstep(0.0, 0.15, BEHIND + distance) if distance < 0.0 else 1.0
			_draw_cap(lane, distance, paint.darkened(0.33) if missed else paint, fade_in * fade_out)


func _draw_trail(lane: int, start: float, end: float, paint: Color, missed: bool) -> void:
	start = clampf(start, -BEHIND, APPROACH)
	end = clampf(end, -BEHIND, APPROACH)
	if end <= start:
		return
	var x := lane_x(lane)
	_trail[0] = project(x - 12.0, start)
	_trail[1] = project(x + 12.0, start)
	_trail[2] = project(x + 12.0, end)
	_trail[3] = project(x - 12.0, end)
	var alpha := 0.24 if missed else 0.84
	draw_colored_polygon(_trail, Color(paint.darkened(0.43), alpha))
	draw_line(_trail[0], _trail[3], Color(paint, alpha), 1.8)
	draw_line(_trail[1], _trail[2], Color(paint, alpha), 1.8)
	draw_line(project(x, start), project(x, end), Color(paint.lightened(0.3), alpha), 1.5)
	draw_line(_trail[2], _trail[3], Color(paint, alpha), 1.5)


func _draw_cap(lane: int, distance: float, paint: Color, alpha: float) -> void:
	var scale := depth_scale(distance)
	draw_set_transform(project(lane_x(lane), distance), 0.0, Vector2(scale, scale))
	draw_colored_polygon(_edge, Color("#0b131c", alpha))
	draw_colored_polygon(_top, Color(paint.darkened(0.28), alpha))
	draw_colored_polygon(_face, Color(paint.lightened(0.20), alpha))
	draw_line(Vector2(-22, -9), Vector2(22, -9), Color("#f8ead2", alpha), 1.0, true)
	var mark_color := Color("#080f17", alpha) if _high_contrast else Color("#22303a", alpha)
	match lane:
		0:
			draw_circle(Vector2(0, -3), 4.0, mark_color, false, 1.5, true)
		1:
			draw_polyline(_chevron, mark_color, 1.8, true)
		2:
			draw_polyline(_diamond, mark_color, 1.7, true)
		3:
			draw_rect(Rect2(-4, -7, 8, 8), mark_color, false, 1.6)
	draw_set_transform(Vector2.ZERO)
