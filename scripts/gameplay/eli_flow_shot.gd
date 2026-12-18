class_name EliFlowShot
extends Node3D

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Ensemble := preload("res://scripts/gameplay/bakery/ensemble.gd")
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


func sync(song_time: float, shop: Shop, player: Ensemble) -> void:
	progress = clampf(inverse_lerp(_start, _end, song_time), 0, 1)
	# Keep the utensils aloft in the still, with room for the full workbench.
	var p := 0.59 if GamePrefs.reduced_motion else progress
	var t := p * (_end - _start)
	var move := 0.0 if GamePrefs.reduced_motion else p
	_effect.set_shader_parameter("progress", move)
	_effect.set_shader_parameter("beat", t * 2.0)
	shop.reset()
	shop.pose("ruth", -3.12, -2.78, "stir", t, 7.0, 0.0, 18.0)
	shop.pose("ben", 2.46, -2.37, "hold", t, 121.0, 6.0, 4.0).cap.hide()
	shop.pose("nora", 3.71, -1.59, "weigh", t, -8.0, -11.0, 15.0)
	var dream := smoothstep(0.18, 0.77, p)
	var play := sin(t * PI * 0.5) * smoothstep(0.0, 0.17, p) * (1.0 - smoothstep(0.69, 0.96, p))
	var glide := smoothstep(0.46, 0.87, p)
	var eli := shop.pose("eli", 0.0, 0.02, "knead", t * 1.2, 0.0, -6 * play, -10 - glide * 9)
	player.lean(-4 * glide, 7 * play, 6 * play)
	player.close_eyes(p > 0.47 and p < 0.76)
	eli.head.rotation.z += 0.17 * play
	eli._smile.scale.y = 1.0 + glide * 0.89
	var hit := sin(TAU * t)
	var split := 0.23 * sin(t * PI) * (1.0 - glide)
	eli.hands(Vector3(-0.13 - 0.06 * play, 1.09 - 0.058 * hit + maxf(split, 0), 0.56),
		Vector3(0.13 - 0.06 * play, 1.09 - 0.058 * hit + maxf(-split, 0), 0.56))
	shop.prop("pin", "rolling_pin", Vector3(-1.2, 0.91, 0.78), Vector3(0, 26, 0))
	var dough := shop.prop("solo_dough", "dough", Vector3(0, 0.91, 0.55), Vector3.ZERO, 1.21)
	var pulse := 0.5 + 0.5 * hit
	dough.scale *= Vector3(1 + 0.08 * pulse, 1 - 0.17 * pulse, 1 + 0.04 * pulse)
	var push := smoothstep(0, 0.81, move)
	var eyes := smoothstep(0.73, 1.0, move)
	var orbit_angle := 0.48 * sin(move * TAU * 1.4) * sin(move * PI)
	var target := Vector3(0, 1.17 + 0.19 * push, 0.22).lerp(Vector3(0, 1.58, 0.34), eyes)
	var offset := Vector3(0, 0.382 - push * 0.55, 2.87 - push * 1.12)
	var camera := target + offset.rotated(Vector3.UP, orbit_angle).lerp(Vector3(0, -0.07, 1.08), eyes)
	shop.aim(camera, target, 37 - eyes * 9, -0.51 * orbit_angle)
	shop.fill.light_color = shop.fill.light_color.lerp(Color("#8779ff"), dream)
	shop.fill.light_energy += dream * 0.39
	shop.sun.light_energy *= 1.0 - 0.77 * dream
	if dream <= 0.0:
		return
	if not shop.props.has("orbit4"):
		var lamp := Kit.new()
		lamp.lathe(Vector3.ZERO, [Vector3(0, 0.241, 0.241), Vector3(0.186, 0.086, 0.086),
			Vector3(0.259, 0.067, 0.067)], 10, Color("#573e48"), Kit.STONE)
		lamp.lathe(Vector3.ZERO, [Vector3(-0.009, 0.209, 0.209), Vector3(0, 0.211, 0.211)],
			10, Color("#ffbc56"), Kit.GLOW)
		shop.props["orbit4"] = lamp.build(shop)
	var radius := camera.distance_to(target) * lerpf(0.51, 0.37, dream)
	for i in ITEMS.size():
		var angle := t * PI / 2 + TAU * i / ITEMS.size()
		var orbit := Vector3(cos(angle), 0.66 * sin(angle) + 0.18 * cos(angle), 0.20 + 0.14 * sin(angle))
		var turn := Vector3(22.0, 53 * angle, 25 * sin(angle + i) + 12 * angle)
		shop.prop("orbit%d" % i, ITEMS[i], target + orbit * radius,
			turn, radius * smoothstep(0.0, 0.34, dream) * (0.65 + 0.36 * dream))
