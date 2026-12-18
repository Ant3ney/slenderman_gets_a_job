extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Baker := preload("res://scripts/gameplay/passage/baker.gd")
const OAK := Color("#9b5a2e")
const CLOTH := Color("#f4dfbd")
const PEWTER := Color("#605150")
const IRON := Color("#302931")

var _tray: Node3D
var _tea: Node3D
var _hands: Array[Node3D] = []


func _ready() -> void:
	var bench := Kit.new()
	for i in 6:
		bench.box(Vector3(0, -0.077, -0.66 + i * 0.253), Vector3(3.1, 0.149, 0.25),
			OAK.darkened(0.043 * (i % 3)), Kit.WOOD)
	bench.box(Vector3(0, 0.42, -0.94), Vector3(5.4, 1.5, 0.17), Color("#8c655a"), Kit.STONE)
	bench.box(Vector3(-0.57, 0.45, -0.53), Vector3(0.71, 1.0, 0.25), IRON, Kit.CLOTH)
	bench.box(Vector3(-0.57, 0.45, -0.397), Vector3(0.477, 1, 0.023), Color("#c6a679"), Kit.CLOTH)
	bench.box(Vector3(-0.57, 0.54, -0.38), Vector3(0.52, 0.048, 0.03), Color("#ad8d64"), Kit.CLOTH)
	bench.box(Vector3(-0.06, 0.016, 0.18), Vector3(0.54, 0.04, 0.55), CLOTH, Kit.CLOTH)
	for x in [-0.28, -0.247, 0.134]:
		bench.box(Vector3(x, 0.038, 0.18), Vector3(0.018, 0.004, 0.55), Color("#a34931"))
	var kettle := Vector3(0.81, 0, -0.22)
	bench.lathe(kettle, [Vector3(0, 0.18, 0.18), Vector3(0.11, 0.204, 0.204),
		Vector3(0.28, 0.15, 0.15), Vector3(0.31, 0.083, 0.083)], 9, IRON, Kit.STONE)
	bench.lathe(kettle + Vector3(-0.194, 0.18, 0), [Vector3(-0.127, 0.072, 0.072),
		Vector3(0.15, 0.043, 0.043)], 6, IRON, Kit.STONE, Vector3(0, 0, 0.73))
	bench.box(kettle + Vector3.UP * 0.51, Vector3(0.42, 0.04, 0.06), PEWTER)
	for s in [-1, 1]:
		bench.box(kettle + Vector3(s * 0.179, 0.32, 0), Vector3(0.027, 0.4, 0.046), PEWTER)
	bench.oval(kettle + Vector3.UP * 0.34, Vector3(0.05, 0.04, 0.05), PEWTER)
	bench.build(self)
	var tray := Kit.new()
	tray.box(Vector3.ZERO, Vector3(0.67, 0.024, 0.52), PEWTER, Kit.STONE)
	for s in [-1, 1]:
		tray.box(Vector3(s * 0.33, 0.029, 0), Vector3(0.023, 0.061, 0.52), IRON)
		tray.box(Vector3(0, 0.029, s * 0.251), Vector3(0.67, 0.061, 0.022), IRON)
		var hand := Kit.new()
		hand.box(Vector3(s * 0.081, 0.316, -0.239), Vector3(0.154, 0.761, 0.155), IRON,
			Kit.CLOTH, Vector3(-0.64, 0, -s * 0.23))
		hand.box(Vector3(0, 0.086, -0.065), Vector3(0.14, 0.062, 0.14), CLOTH)
		hand.box(Vector3(0, 0.016, 0), Vector3(0.127, 0.103, 0.155), Baker.WHITE)
		for i in 4:
			hand.box(Vector3((i - 1.5) * 0.032, 0, 0.102), Vector3(0.029, 0.067, 0.09), Baker.WHITE)
		hand.box(Vector3(-s * 0.069, 0, 0.034), Vector3(0.042, 0.062, 0.079), Baker.WHITE)
		_hands.append(hand.build(self))
	_tray = tray.build(self)
	_tea = Baker.cup_mesh(self, true)
	var work_light := OmniLight3D.new()
	work_light.position = Vector3(-0.16, 1.55, 0.38)
	work_light.light_color = Color("#ffc885")
	work_light.light_energy = 0.96
	work_light.shadow_enabled = true
	add_child(work_light)


func frame(t: float) -> void:
	var place := smoothstep(0, 1.12, t)
	var wipe := smoothstep(1.14, 1.75, t)
	var take := smoothstep(2.42, 3.05, t)
	var lift := smoothstep(3.1, 3.96, t)
	_tray.position = Vector3(-0.46 - 0.34 * place, 0.017 + 0.275 * (1 - place), 0.113)
	_tea.position = Vector3(0.42 - 0.42 * lift, 0.091 + lift * 0.52, 0.125 - lift * 0.35)
	for i in 2:
		var s := 2 * i - 1
		var drying := Vector3(-0.066 + s * 0.122, 0.081, 0.116 + sin(t * 10 + i) * 0.081)
		var grip := _tea.position + Vector3(0.131, 0.033, -0.042)
		var rest := Vector3(-0.756, 0.433, -0.26)
		_hands[i].position = (_tray.position + Vector3(s * 0.323, 0.102, 0)).lerp(
			drying, wipe).lerp(grip if i == 1 else rest, take)
