extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const COATS := [Color("#cc4835"), Color("#438d91"), Color("#cd9036")]
const HANDS := [Color("#eca778"), Color("#aa6043"), Color("#f1c497")]
const GRIP := Vector3(-0.15, -0.109, 0.01)

var _beam := SpotLight3D.new()
var _bounce := OmniLight3D.new()
var _grips: Array[Node3D] = []
var _sleeves: Array[Node3D] = []
var _torches: Array[Node3D] = []


func _ready() -> void:
	for i in COATS.size():
		_hands(COATS[i], HANDS[i])
	_beam.spot_range = 17
	_beam.spot_angle = 19
	_beam.spot_angle_attenuation = 0.48
	_beam.light_color = Color("#ffe6bc")
	_beam.spot_attenuation = 1.25
	add_child(_beam)
	_bounce.position = Vector3(0, 0.19, -0.14)
	_bounce.omni_range = 1.44
	_bounce.light_color = Color("#ffeecd")
	add_child(_bounce)


func _hands(coat: Color, skin: Color) -> void:
	var cuff := Kit.new()
	cuff.lathe(Vector3.ZERO, [Vector3(0, 0.084, 0.083), Vector3(0.94, 0.053, 0.054),
		Vector3(1.0, 0.044, 0.045)], 7, coat, Kit.CLOTH)
	cuff.lathe(Vector3.ZERO, [Vector3(0.86, 0.062, 0.061), Vector3(0.96, 0.06, 0.059)],
		8, coat.darkened(0.36), Kit.CLOTH)
	_sleeves.append(cuff.build(self))
	var grab := Kit.new()
	grab.oval(Vector3(-0.026, -0.008, -0.013), Vector3(0.049, 0.056, 0.035), skin, 7)
	for i in 4:
		grab.box(Vector3(0.016, 0.028 - i * 0.021, -0.028), Vector3(0.097, 0.02, 0.026), skin)
	grab.oval(Vector3(0.014, 0.015, 0.015), Vector3(0.019, 0.049, 0.018), skin, 7, Vector3(0, 0, -0.88))
	_grips.append(grab.build(self))
	var torch := Kit.new()
	torch.box(Vector3(0.073, -0.123, 0.087), Vector3(0.129, 0.137, 0.22), coat,
		Kit.CLOTH, Vector3(0.73, 0.6, 0.0))
	torch.oval(Vector3(0.035, -0.053, 0.015), Vector3(0.068, 0.059, 0.08), skin, 7)
	for i in 4:
		torch.box(Vector3(-0.034, -0.028, 0.051 - 0.026 * i), Vector3(0.042, 0.067, 0.025),
			skin, Kit.PLAIN, Vector3(0, 0, -0.36))
	torch.oval(Vector3(0.036, 0.016, 0.011), Vector3(0.022, 0.024, 0.065), skin, 7, Vector3(0.33, 0.21, 0.0))
	_flashlight(torch, true)
	_torches.append(torch.build(self))


static func abandoned(parent: Node3D) -> Node3D:
	var torch := Kit.new()
	_flashlight(torch, false)
	return torch.build(parent)


static func _flashlight(torch: Kit, lit: bool) -> void:
	var iron := Color("#273142")
	var axis := Vector3(-PI / 2.0, 0, 0)
	torch.lathe(Vector3.ZERO, [Vector3(-0.061, 0.043, 0.043), Vector3(0.087, 0.043, 0.043),
		Vector3(0.151, 0.075, 0.075), Vector3(0.218, 0.075, 0.075)], 10, iron, Kit.STONE, axis)
	for h in [0.078, 0.17, 0.209]:
		var r := 0.05 if h < 0.1 else 0.08
		torch.lathe(Vector3.ZERO, [Vector3(h, r, r), Vector3(h + 0.01, r, r)], 10, Color("#ebaf56"), Kit.PLAIN, axis)
	torch.lathe(Vector3.ZERO, [Vector3(0.218, 0.07, 0.07), Vector3(0.221, 0.07, 0.07)],
		10, Color("#ffefbd") if lit else Color("#748d9a"), Kit.GLOW if lit else Kit.PLAIN, axis)


func record(camera: Camera3D, t: float, person: int, beam: float, focus := 0.0) -> void:
	show()
	global_transform = camera.global_transform
	for i in _torches.size():
		_torches[i].visible = i == person
		_grips[i].hide()
		_sleeves[i].hide()
	var torch := _torches[person]
	torch.position = Vector3(0.232 + sin(4.2 * t) * 0.014, -0.117 + 0.013 * sin(t * 9.2), -0.386)
	torch.rotation = Vector3(0.16 + 0.06 * sin(t * 4.6), 0.23 + cos(t * 3.1) * 0.065, 0.08)
	_beam.position = torch.position + torch.basis * Vector3.FORWARD * 0.22
	_beam.rotation = Vector3(0.05 + 0.08 * sin(t * 3.5), 0.1 + 0.16 * cos(t * 2.23), 0)
	_beam.light_energy = beam * (1.0 - 0.9 * focus) * 5.8
	_bounce.light_energy = 0.25 + 0.54 * focus


func snatch(page: Node3D, person: int, reach: float, pull: float, lower: float) -> void:
	var face := Basis.from_euler(Vector3(0.06, 0.24, -0.17 + lower * 0.43))
	var held := Transform3D(face, Vector3(-0.381, 0.006 - 0.76 * lower, -0.8))
	page.global_transform = page.global_transform.interpolate_with(global_transform * held, pull)
	var hand := _grips[person]
	var arm := _sleeves[person]
	hand.visible = reach > 0.01
	arm.visible = hand.visible
	hand.global_transform = page.global_transform.translated_local(GRIP)
	hand.position = Vector3(-0.33, -0.48, -0.33).lerp(hand.position, reach)
	var elbow := Vector3(-0.235, -0.22, -0.18)
	var line := hand.position + Vector3(-0.028, -0.018, 0) - elbow
	arm.transform = Transform3D(Basis(Quaternion(Vector3.UP, line.normalized())).scaled_local(
		Vector3(1, line.length(), 1)), elbow)
