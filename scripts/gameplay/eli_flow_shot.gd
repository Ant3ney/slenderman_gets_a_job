class_name EliFlowShot
extends Control

const BACKDROP := preload("res://assets/art/eli-flow/workbench.webp")
const PROPS := preload("res://assets/art/eli-flow/props.webp")
const EFFECT := preload("res://assets/art/eli-flow/workbench.gdshader")
const PROP_REGIONS: Array[Rect2] = [
	Rect2(0, 0, 512, 512), Rect2(512, 0, 512, 512),
	Rect2(0, 512, 512, 512), Rect2(512, 512, 512, 512),
]
const PROP_ORDER: Array[int] = [0, 2, 1, 0, 3]
const ORBIT_CENTER := Vector2(640.0, 257.0)
const BEATS_PER_SECOND := 2.0

var progress := 0.0
var _start := 0.0
var _end := 1.0
var _elapsed := 0.0
var _clock_time := 0.0
var _dream := 0.0
var _effect := ShaderMaterial.new()
var _props := Node2D.new()


func _ready() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE
	_effect.shader = EFFECT
	BakeryUI.art(self, BACKDROP).material = _effect
	add_child(_props)
	_props.draw.connect(_draw_props)
	GamePrefs.accessibility_changed.connect(_refresh)
	hide()


func begin(start_time: float, end_time: float) -> void:
	_start = start_time
	_end = end_time
	show()


func sync(song_time: float) -> void:
	_clock_time = song_time
	_refresh()


func _refresh() -> void:
	if not visible:
		return
	_elapsed = clampf(_clock_time - _start, 0.0, _end - _start)
	progress = inverse_lerp(_start, _end, _start + _elapsed)
	var moving := not GamePrefs.reduced_motion
	_effect.set_shader_parameter("progress", progress if moving else 0.0)
	_effect.set_shader_parameter("beat", _elapsed * BEATS_PER_SECOND if moving else 0.0)
	_effect.set_shader_parameter("motion", 1.0 if moving else 0.0)
	_dream = smoothstep(0.52, 0.90, progress) if moving else 0.0
	_props.queue_redraw()


func _draw_props() -> void:
	if _dream <= 0.0:
		return
	for afterimage: int in [2, 1, 0]:
		for index in PROP_ORDER.size():
			var angle := _elapsed * 1.45 + TAU * index / PROP_ORDER.size() - 0.16 * afterimage
			var depth := 0.5 + 0.5 * sin(angle)
			var radius := Vector2(lerpf(640.0, 405.0, _dream), 112.0 + 65.0 * _dream)
			var orbit := Vector2(cos(angle), sin(angle)) * radius
			orbit.y += 0.15 * orbit.x
			var width := lerpf(107.0, 218.0, depth) * (0.60 + _dream * 0.40)
			var turn := 0.44 * sin(angle + index) + 0.23 * angle
			var alpha := _dream * (0.17 if afterimage > 0 else lerpf(0.76, 1.0, depth))
			_props.draw_set_transform(ORBIT_CENTER + orbit, turn)
			_props.draw_texture_rect_region(
				PROPS, Rect2(-width * 0.5, -width * 0.5, width, width),
				PROP_REGIONS[PROP_ORDER[index]], Color(1.0, 0.95, 0.87, alpha)
			)
	_props.draw_set_transform(Vector2.ZERO)
