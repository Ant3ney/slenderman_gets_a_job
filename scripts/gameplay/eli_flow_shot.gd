class_name EliFlowShot
extends Node3D

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const ITEMS := ["loaf", "rolling_pin", "bowl", "loaf", "pendant"]

var progress := 0.0
var _start := 0.0
var _end := 1.0
var _effect := ShaderMaterial.new()


func _ready() -> void:
	_effect.shader = preload("res://assets/art/eli-flow/workbench.gdshader")
	hide()


func begin(start_time: float, end_time: float) -> void:
	_start = start_time
	_end = end_time
	show()


func sync(song_time: float, shop: Shop) -> void:
	progress = clampf(inverse_lerp(_start, _end, song_time), 0, 1)
	var p := 0.0 if GamePrefs.reduced_motion else progress
	var t := p * (_end - _start)
	_effect.set_shader_parameter("progress", p)
	_effect.set_shader_parameter("beat", t * 2.0)
	shop.reset()
	shop.pose("ruth", -3.12, -2.78, "stir", t, 7.0, 0.0, 18.0)
	shop.pose("ben", 2.46, -2.37, "hold", t, 121.0, 6.0, 4.0)
	shop.pose("nora", 3.71, -1.59, "weigh", t, -8.0, -11.0, 15.0)
	var eli := shop.pose("eli", 0.0, 0.02, "knead", t * 1.2, 0.0, 0.0, -10.0)
	shop.prop("pin", "rolling_pin", Vector3(-1.2, 0.91, 0.78), Vector3(0, 26, 0))
	var dough := shop.prop("solo_dough", "dough", Vector3(0, 0.91, 0.55), Vector3.ZERO, 1.21)
	var pulse := 0.5 + 0.5 * cos(TAU * t * 2.0)
	dough.scale *= Vector3(1 + 0.08 * pulse, 1 - 0.17 * pulse, 1 + 0.04 * pulse)
	var push := smoothstep(0, 0.91, p)
	var eyes := smoothstep(0.68, 1.0, p)
	var gaze := eli.head.to_global(Vector3(0, 0.119, 0.19))
	var target := Vector3(0, 1.17 + 0.164 * push, 0.22).lerp(gaze, eyes)
	var camera := Vector3(0, 1.58, 3.31 - push * 1.51).lerp(gaze + Vector3(0, -0.08, 0.73), eyes)
	shop.aim(camera, target, 37 - eyes * 11)
	var dream := smoothstep(0.4, 0.85, p)
	shop.fill.light_color = shop.fill.light_color.lerp(Color("#8779ff"), dream)
	shop.fill.light_energy += dream * 0.77
	if dream <= 0.0:
		return
	if not shop.props.has("orbit4"):
		var lamp := Kit.new()
		lamp.lathe(Vector3.ZERO, [Vector3(0, 0.241, 0.241), Vector3(0.186, 0.086, 0.086),
			Vector3(0.259, 0.067, 0.067)], 10, Color("#573e48"), Kit.STONE)
		lamp.lathe(Vector3.ZERO, [Vector3(-0.009, 0.209, 0.209), Vector3(0, 0.211, 0.211)],
			10, Color("#ffbc56"), Kit.GLOW)
		shop.props["orbit4"] = lamp.build(shop)
	var radius := camera.distance_to(target) * lerpf(0.58, 0.37, dream)
	for i in ITEMS.size():
		var angle := t * 1.45 + TAU * i / ITEMS.size()
		var orbit := Vector3(cos(angle), 0.68 * sin(angle) + 0.15 * cos(angle), -0.08 + 0.11 * sin(angle))
		var turn := Vector3(22.0, 53 * angle, 25 * sin(angle + i) + 12 * angle)
		shop.prop("orbit%d" % i, ITEMS[i], target + orbit * radius,
			turn, radius * (0.55 + 0.32 * dream))
