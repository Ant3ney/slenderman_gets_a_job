class_name FlourDust
extends Control

const COUNT := 18

var _points := PackedVector2Array()
var _phase := 0.0


func _ready() -> void:
	var random := RandomNumberGenerator.new()
	random.seed = 1932
	for index in COUNT:
		_points.append(Vector2(random.randf(), random.randf()))
	GamePrefs.accessibility_changed.connect(_apply_preference)
	_apply_preference()


func _apply_preference() -> void:
	visible = not GamePrefs.reduced_motion
	set_process(visible)


func _process(delta: float) -> void:
	_phase = fmod(_phase + delta, 300.0)
	queue_redraw()


func _draw() -> void:
	for index in _points.size():
		var start := _points[index]
		var x := fposmod(start.x + _phase * (0.008 + start.y * 0.008), 1.0)
		var y := start.y + sin(_phase * 0.6 + index) * 0.046
		var alpha := 0.09 + 0.16 * (0.5 + 0.5 * sin(index + _phase * 0.9))
		draw_circle(Vector2(x, y) * size, 0.85 + start.x, Color(BakeryUI.IVORY, alpha))
