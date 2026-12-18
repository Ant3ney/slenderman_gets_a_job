extends Node3D

const Direction := preload("res://scripts/gameplay/march/direction.gd")
const Timeline := preload("res://scripts/gameplay/march/timeline.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Soldier := preload("res://scripts/gameplay/march/soldier.gd")
const Props := preload("res://scripts/gameplay/march/properties.gd")

var shopkeeper := preload("res://scripts/gameplay/march/shopkeeper.gd").new()
var _resident := Worker.new("resident")
var _helpers: Array[Soldier] = []
var _shelter: MeshInstance3D
var _bakery: MeshInstance3D
var _storefront := Timeline.floor_z(50)
var _lamp := OmniLight3D.new()
var _bag: MeshInstance3D


func build() -> void:
	add_child(shopkeeper)
	add_child(_resident)
	_resident.scale = Vector3.ONE * 0.97
	var hat := Props.new()
	hat.lathe(Vector3(0, 0.398, 0), [Vector3(-0.05, 0.33, 0.31), Vector3(-0.02, 0.32, 0.31),
		Vector3(0, 0.236, 0.23), Vector3(0.16, 0.209, 0.19)], 8, Props.WOODWORK, Props.CLOTH)
	hat.build(_resident.head)
	for id in [3, 5, 7]:
		var guard := Soldier.new(id)
		add_child(guard)
		_helpers.append(guard)
	var door := Props.new()
	door.refuge()
	_shelter = door.build(self)
	_shelter.rotation.y = -1.05
	_shelter.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var window := Props.new()
	window.refuge(true)
	_bakery = window.build(self)
	_bakery.rotation.y = -0.96
	_bakery.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bag := Props.new()
	bag.bag()
	_bag = bag.build(self)
	_lamp.light_color = Color("#ffdba1")
	_lamp.omni_range = 4.7
	_lamp.light_energy = 0.73
	add_child(_lamp)


func play(cue: Direction, anchor: float) -> void:
	var q := cue.exchange
	var p := cue.progress
	var t := 0.0 if cue.reduced_motion else cue.time
	position.z = anchor
	shopkeeper.hide()
	_resident.hide()
	for man in _helpers:
		man.hide()
	_shelter.visible = q in [6, 19, 35, 41, 43]
	_bakery.visible = q >= 48
	_bakery.position = Vector3(5.88, 0, _storefront - anchor - 1.18)
	_shelter.position = Vector3(5.88, 0, -1.18)
	_lamp.visible = _shelter.visible or q in [50, 53]
	_lamp.position = Vector3(5.4, 2.21, -0.57)
	_lamp.light_energy = 0.73
	_bag.visible = q == 6
	_bag.position = Vector3(3.69, 0.0, -0.28)
	match q:
		6, 41:
			_escort(cue)
		12:
			_support(cue)
		19:
			var guide := _helper(0, Vector3(4.99, 0, -0.53), 0.61, cue.beat, 0.0)
			guide.reach(1, Vector3(0.43 + 0.55 * smoothstep(0.13, 0.43, p), 1.86, 0.46))
			_resident.act(Vector3(4.06, 0, -3.75 + p * 3.13), "walk", t, -9, -18, 3, 0, 0.89)
			_thanks(Vector3(3.74, 0, 0.69), t, 0.0, 0.0)
		35:
			_thanks(Vector3(4.02, 0, 0.83), t, 0.0, sin(PI * p))
		43:
			_thanks(Vector3(3.99, 0, 0.29), t, 0.0, 0.7)
			var apart := 0.062 + 0.17 * absf(cos(t * 7.0))
			shopkeeper.hands(Vector3(-apart, 1.31, 0.43), Vector3(apart, 1.31, 0.43))
		50:
			_resident.act(Vector3(4.91 - 1.12 * p, 0, 0.46), "walk", t, -67, 13, 0, 0, 0.73)
			_thanks(Vector3(4.13, 0, -0.12), t, 0.0, 0.0)
		53:
			_coda(cue, t)


func _helper(index: int, at: Vector3, yaw: float, step: float, pace: float) -> Soldier:
	var man := _helpers[index]
	man.show()
	man.position = at
	man.rotation.y = yaw
	man.walk(step, pace, 0.0)
	man.rifle.hide()
	return man


func _escort(cue: Direction) -> void:
	var leaving := cue.exchange == 41
	var p := cue.progress if not leaving else 1.0 - cue.progress
	var center := Vector3(3.74 + 1.28 * p, 0, -0.74 + 0.91 * p)
	var yaw := -0.46 if leaving else 0.27
	var t := 0.0 if cue.reduced_motion else cue.time
	_resident.act(center, "walk", t, rad_to_deg(yaw), 0, 12, 0, 0.78)
	_resident.hands(Vector3(-0.17, 1.18, 0.35), Vector3(0.11, 1.27, 0.36))
	for i in 2:
		var direction := 1 - 2 * i
		var at := center + Vector3(0.79 * direction, 0, -0.09).rotated(Vector3.UP, yaw)
		var man := _helper(i, at, yaw, cue.beat, 0.82)
		man.reach(i, Vector3(-direction * 0.76, 1.61, 0.37))


func _support(cue: Direction) -> void:
	var center := Vector3(-4.36, 0, cue.z - position.z - 3.23)
	var tired := _helper(2, center + Vector3.DOWN * 0.11, 0.0, cue.beat, 0.68)
	for i in 2:
		var side := 2 * i - 1
		var man := _helper(i, center + Vector3.RIGHT * 0.63 * side, 0.0, cue.beat, 0.89)
		tired.reach(i, Vector3(0.96 * side, 1.93, 0.09))
		man.reach(1 - i, Vector3(-0.71 * side, 1.42, 0.27))


func _thanks(at: Vector3, t: float, voice: float, nod: float) -> void:
	shopkeeper.act(at, "heart", t, -39, -17, -14 + 17 * nod, voice, 0.6)
	shopkeeper.apron.show()


func _coda(cue: Direction, t: float) -> void:
	var moment := cue.dialogue + cue.phase
	if moment < 15 or moment >= 23:
		_lamp.hide()
		return
	var entry := smoothstep(15.0, 16.05, moment)
	var exit := smoothstep(21.76, 23.0, moment)
	var at := Vector3(1.72 + 4.18 * (1.0 - entry + exit), 0, 0.38)
	_lamp.position = Vector3(2.67, 2.18, 1.42)
	_lamp.light_energy = 0.13 * (entry - exit)
	if entry < 0.99 or exit > 0.01:
		var walking := sin((entry + exit) * PI)
		shopkeeper.act(at, "walk", t, 74 if exit > 0.01 else -73, 0, -7, cue.shopkeeper, absf(walking))
		shopkeeper.apron.show()
	else:
		var nod := smoothstep(16.17, 16.55, moment) - smoothstep(16.55, 17.11, moment)
		_thanks(at, t, cue.shopkeeper, nod)
