extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Uniform := preload("res://scripts/gameplay/march/uniform.gd")
const HAIR := Color("#291d1b")
const INK := Color("#19161b")
const GOLD := Color("#d7ac5c")

var eyes: Node3D
var brows: Array[Node3D] = []
var lips: Node3D
var jaw: Node3D


func _init(id: int) -> void:
	var skin: Color = Uniform.SKIN[id]
	var hair := HAIR if id not in [1, 4, 7] else Color("#5a4235")
	var face := Kit.new()
	face.lathe(Vector3.ZERO, [Vector3(-0.145, 0.189, 0.191), Vector3(-0.058, 0.233, 0.21),
		Vector3(0.039, 0.221, 0.21), Vector3(0.171, 0.211, 0.195),
		Vector3(0.235, 0.15, 0.152)], 8, skin)
	face.oval(Vector3(0, 0.086, -0.087), Vector3(0.243, 0.192, 0.163), hair)
	var nose := skin.darkened(0.143)
	face.lathe(Vector3(0, 0, 0.209), [Vector3(-0.059, 0.028, 0.027), Vector3(-0.037, 0.056, 0.062),
		Vector3(-0.014, 0.042, 0.061), Vector3(0.055, 0.02, 0.016)], 6, nose)
	var gaze := Kit.new()
	var chin := Kit.new()
	var beard := skin.lerp(hair, 0.39 if id in [0, 1, 4, 8] else 0.158)
	chin.lathe(Vector3(0, 0, 0.024), [Vector3(-0.226, 0.155, 0.166), Vector3(-0.204, 0.208, 0.193),
		Vector3(-0.124, 0.226, 0.192), Vector3(-0.077, 0.216, 0.18)], 8, beard, Kit.CLOTH)
	for s: int in [-1, 1]:
		face.oval(Vector3(s * 0.221, -0.016, -0.016), Vector3(0.039, 0.071, 0.051), nose, 6)
		face.box(Vector3(s * 0.219, 0.063, 0.048), Vector3(0.034, 0.157, 0.101),
			hair, Kit.PLAIN, Vector3(-0.16, s * 0.267, 0))
		face.triangle(Vector3(s * 0.101, -0.011, 0.192), Vector3(s * 0.133, -0.088, 0.182),
			Vector3(s * 0.199, -0.023, 0.103), skin.darkened(0.105))
		face.box(Vector3(s * 0.094, -0.012, 0.195), Vector3(0.064, 0.008, 0.007),
			skin.darkened(0.337), Kit.PLAIN, Vector3(0, s * 0.239, s * 0.158))
		face.box(Vector3(s * 0.116, -0.066, 0.185), Vector3(0.009, 0.063, 0.009),
			skin.darkened(0.322), Kit.PLAIN, Vector3(0.467, s * 0.37, s * 0.439))
		var brow := Kit.new()
		brow.box(Vector3.ZERO, Vector3(0.121, 0.029, 0.026), hair)
		brow.box(Vector3(s * 0.067, -0.008, 0), Vector3(0.037, 0.022, 0.024), hair,
			Kit.PLAIN, Vector3(0, 0, -s * 0.549))
		brows.append(brow.build(self, Vector3(s * 0.09, 0.073, 0.21)))
		gaze.box(Vector3(0.088 * s, 0, 0), Vector3(0.032, 0.056, 0.019), INK)
		gaze.box(Vector3(0.088 * s - 0.007, 0.012, 0.011), Vector3.ONE * 0.008,
			Color("#f2d9aa"), Kit.GLOW)
		if id in [0, 1, 4, 8]:
			var root := Vector3(0.011 * s, -0.052, 0.223)
			var arch := Vector3(0.071 * s, -0.065, 0.219)
			var tip := Vector3(0.141 * s, -0.107, 0.184)
			face.rod(root, arch, 0.027, hair, 0.035, Kit.CLOTH, 6)
			face.rod(arch, tip, 0.035, hair, 0.011, Kit.CLOTH, 6)
		if id == 0:
			for j in 6:
				var x := s * (0.036 + fposmod(j * 0.0543 + s * 0.0065, 0.093))
				chin.box(Vector3(x, -0.162 - 0.02 * sin(j * 1.9), 0.202 - 0.039 * absf(x)),
					Vector3(0.008, 0.009, 0.007), beard.darkened(0.295))
	if id == 0:
		_cap(face)
	else:
		_helmet(face, id)
	face.build(self)
	eyes = gaze.build(self, Vector3(0, 0.025, 0.196))
	var vowel := Kit.new()
	vowel.lathe(Vector3.ZERO, [Vector3(-0.081, 0.043, 0.015), Vector3(-0.055, 0.086, 0.02),
		Vector3(-0.016, 0.092, 0.021), Vector3(0, 0.058, 0.017)], 8, Color("#32131b"))
	vowel.box(Vector3(0, -0.014, 0.017), Vector3(0.129, 0.024, 0.014), Color("#eeddbb"))
	vowel.oval(Vector3(0, -0.064, 0.014), Vector3(0.043, 0.011, 0.008), Color("#af534f"), 6)
	lips = vowel.build(self, Vector3(0, -0.087, 0.206))
	jaw = chin.build(self)


func _cap(face: Kit) -> void:
	face.lathe(Vector3.ZERO, [Vector3(0.106, 0.244, 0.232), Vector3(0.209, 0.255, 0.247)],
		12, Color("#383521"), Kit.CLOTH)
	face.lathe(Vector3(0, 0.221, 0.013), [Vector3(-0.046, 0.244, 0.238),
		Vector3(0.036, 0.31, 0.286), Vector3(0.117, 0.301, 0.272),
		Vector3(0.151, 0.197, 0.215)], 12, Color("#64663d"), Kit.CLOTH, Vector3(-0.182, -0.03, -0.063))
	face.lathe(Vector3(0, 0.12, 0.159), [Vector3(-0.011, 0.249, 0.213), Vector3(0.015, 0.232, 0.209)],
		10, INK, Kit.STONE, Vector3(0.13, 0, 0))
	face.lathe(Vector3.ZERO, [Vector3(0.139, 0.254, 0.243), Vector3(0.155, 0.257, 0.246)], 12, GOLD)
	face.rod(Vector3(0, 0.239, 0.246), Vector3(0, 0.239, 0.287), 0.056, INK)
	face.star(Vector3(0, 0.239, 0.294), 0.052, GOLD)
	for s: int in [-1, 1]:
		face.rod(Vector3(s * 0.054, 0.213, 0.27), Vector3(s * 0.137, 0.254, 0.245),
			0.023, GOLD, 0.005, Kit.STONE, 5)


func _helmet(face: Kit, id: int) -> void:
	var cloth: Color = Uniform.DRAB[id]
	face.lathe(Vector3.ZERO, [Vector3(0.086, 0.288, 0.284), Vector3(0.118, 0.295, 0.289),
		Vector3(0.207, 0.264, 0.262), Vector3(0.316, 0.189, 0.178),
		Vector3(0.353, 0.084, 0.099)], 10, cloth, Kit.CLOTH)
	face.lathe(Vector3.ZERO, [Vector3(0.117, 0.297, 0.29), Vector3(0.15, 0.292, 0.29)],
		10, Uniform.TAN if id in [1, 2] else Uniform.LEATHER, Kit.CLOTH)
	if id == 1:
		for s: int in [-1, 1]:
			face.rod(Vector3(0, 0.25, 0.249), Vector3(0.069 * s, 0.209, 0.26),
				0.015, Uniform.LINEN, 0.014, Kit.PLAIN, 5)


func sing(amount: float, glance: float, frown: float, surprise: float, smile := 0.0) -> void:
	eyes.position.x = 0.014 * glance
	eyes.scale.y = clampf(1.0 - 0.41 * frown + 0.23 * surprise, 0.34, 1.1)
	for i in 2:
		var s := 2 * i - 1
		brows[i].rotation.z = s * (0.054 + 0.31 * frown - 0.126 * surprise)
		brows[i].rotation.y = s * 0.22
		brows[i].position.y = 0.069 - 0.015 * frown + 0.021 * surprise + s * 0.015 * smile
	lips.scale = Vector3(1.11 - 0.227 * amount + 0.174 * smile, 0.11 + 1.064 * amount, 1)
	lips.rotation.z = 0.137 * smile
	jaw.position.y = -0.045 * amount
