extends Node3D

const Craft := preload("res://scripts/gameplay/tribunal/craft.gd")
const PORCELAIN := Color("d0b896")
const GOLD := Color("bf8537")
const BREAD := Color("c98336")
const OAK := Color("6b3d26")
const CUFF := Color("cbbfa8")

var _cups: Array[Node3D] = []


func _ready() -> void:
	_back_bench()
	for side: int in [-1, 1]:
		var cup := Craft.joint(self, Vector3.ZERO)
		_cups.append(cup)
		_teacup(cup, side)
		_hand(cup, side)
		Craft.batch(cup)
	Craft.batch(self)
	var sun := OmniLight3D.new()
	sun.position = Vector3(-2.6, 1.6, -0.35)
	sun.light_color = Color("ffaf4c")
	sun.light_energy = 1.1
	sun.omni_range = 6.0
	add_child(sun)


func present(camera: Camera3D, progress: float) -> void:
	camera.fov = 42.0
	camera.global_position = to_global(Vector3(-0.08 + progress * 0.15, 0.57, 2.81 - progress * 0.16))
	camera.look_at(to_global(Vector3(0, 0.08, 0)))
	for i in _cups.size():
		var side := -1 if i == 0 else 1
		var t := progress + i * 0.035 * sin(progress * TAU)
		var raise_cup := smoothstep(0.0, 0.45, t) - smoothstep(0.55, 1.0, t)
		var touch := smoothstep(0.0, 0.481, t) - smoothstep(0.483, 0.91, t)
		var settle := sin(maxf(t - 0.48, 0.0) * 27.0) * exp(-absf(t - 0.48) * 8.0)
		var cup := _cups[i]
		cup.position = Vector3(side * (0.91 - 0.556 * touch + 0.039 * settle), 0.28 * raise_cup, 0)
		cup.rotation.z = side * (0.043 * touch - 0.044 * settle)


func _teacup(cup: Node3D, side: int) -> void:
	Craft.taper(cup, Vector3(0, -0.116, 0), 0.173, 0.284, 0.18, PORCELAIN, 12)
	Craft.taper(cup, Vector3(0, 0.088, 0), 0.284, 0.346, 0.23, PORCELAIN, 12)
	Craft.taper(cup, Vector3(0, -0.212, 0), 0.182, 0.176, 0.026, GOLD, 12)
	Craft.taper(cup, Vector3(0, 0.204, 0), 0.352, 0.352, 0.023, GOLD, 12)
	Craft.taper(cup, Vector3(0, 0.154, 0), 0.339, 0.339, 0.009, GOLD, 12)
	Craft.taper(cup, Vector3(0, 0.216, 0), 0.326, 0.326, 0.004, PORCELAIN, 12)
	Craft.taper(cup, Vector3(0, 0.22, 0), 0.303, 0.303, 0.005, Color("4b2315"), 12)
	var grip := Vector3(0.292 * side, -0.046, 0)
	for i in range(1, 8):
		var phase := i * PI / 7.0
		var point := Vector3(side * (0.293 + 0.214 * sin(phase)), 0.055 - 0.12 * cos(phase), 0)
		Craft.rod(cup, grip, point, 0.035, PORCELAIN, 6)
		grip = point


func _hand(cup: Node3D, side: int) -> void:
	var skin := Color("e3e2e1") if side < 0 else Color("c2895e")
	var sleeve := Color("282329") if side < 0 else Color("435080")
	var wrist := Vector3(0.815 * side, -0.072, 0.055)
	var cuff := wrist + Vector3(side * 0.22, -0.098, 0.01)
	var elbow := wrist + Vector3(side * 1.47, -0.912, 0.10)
	Craft.rod(cup, cuff, elbow, 0.225, sleeve, 7)
	Craft.rod(cup, wrist, cuff, 0.194, CUFF, 7)
	Craft.ball(cup, Vector3(0.672 * side, -0.008, 0.023), Vector3(0.42, 0.34, 0.29), skin, 0, 7)
	var thumb := Craft.ball(cup, Vector3(0.516 * side, 0.134, 0.092), Vector3(0.3, 0.128, 0.145), skin, 0, 7)
	thumb.rotation.z = -side * 0.14
	for i in 3:
		var finger := Vector3((0.491 + i * 0.029) * side, 0.025 - 0.087 * i, 0.06)
		Craft.ball(cup, finger, Vector3(0.215, 0.116, 0.181), skin, 0, 6)


func _back_bench() -> void:
	Craft.box(self, Vector3(0, 0, -2.21), Vector3(8, 5, 0.1), Color("835e54"))
	Craft.box(self, Vector3(0, -0.82, -0.25), Vector3(6, 0.18, 3.8), OAK)
	for x in [-2.26, 2.26]:
		Craft.box(self, Vector3(x, 0, -1.96), Vector3(0.25, 5, 0.24), Color("53301e"))
	for y: float in [-0.44, 0.94]:
		Craft.box(self, Vector3(0, y, -1.79), Vector3(4.84, 0.12, 0.52), OAK)
	var plate := Vector3(0, -0.694, 0.12)
	Craft.taper(self, plate, 0.58, 0.761, 0.074, PORCELAIN, 16)
	Craft.taper(self, plate + Vector3.UP * 0.042, 0.761, 0.763, 0.012, GOLD, 16)
	Craft.taper(self, plate + Vector3.UP * 0.05, 0.721, 0.724, 0.007, PORCELAIN, 16)
	for i in 3:
		var slice := Craft.joint(self, plate + Vector3(-0.28 + i * 0.203, 0.124, 0.04))
		slice.rotation.y = 0.26 - 0.17 * i
		Craft.ball(slice, Vector3.ZERO, Vector3(0.30, 0.27, 0.47), BREAD, 0, 9)
		Craft.ball(slice, Vector3(0.031, 0.018, 0), Vector3(0.26, 0.252, 0.42), Color("ddae72"), 0, 9)
		Craft.batch(slice)
