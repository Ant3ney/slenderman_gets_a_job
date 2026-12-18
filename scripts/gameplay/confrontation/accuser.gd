extends "res://scripts/gameplay/bakery/worker.gd"

const WOOL := Color("#533b32")
const LAPEL := Color("#6b4b3c")
const SALT := Color("#9e8d80")
const PEPPER := Color("#332728")

var _brows: Array[Node3D] = []


func _init() -> void:
	super("accuser")
	mug.hide()
	show()


func _build_uniform(_on_shift: bool) -> void:
	_skin = Color("#d69871")
	var coat := Kit.new()
	coat.lathe(Vector3.ZERO, [Vector3(-0.05, 0.259, 0.186), Vector3(0.104, 0.239, 0.174),
		Vector3(0.16, 0.26, 0.166), Vector3(0.494, 0.339, 0.185), Vector3(0.568, 0.201, 0.127)],
		8, WOOL, CLOTH)
	coat.lathe(Vector3.UP * 0.55, [Vector3(-0.03, 0.111, 0.103), Vector3(0.131, 0.1, 0.088)], 8, _skin)
	coat.triangle(Vector3(-0.14, 0.57, 0.14), Vector3(-0.02, 0.207, 0.19),
		Vector3(0.14, 0.57, 0.14), Color("#d6bb92"), CLOTH)
	for s in [-1, 1]:
		coat.triangle(Vector3(0, 0.514, 0.17), Vector3(s * 0.07, 0.436, 0.18),
			Vector3(s * 0.123, 0.58, 0.15), LINEN, CLOTH)
		coat.triangle(Vector3(s * 0.092, 0.602, 0.138), Vector3(s * 0.117, 0.43, 0.188),
			Vector3(s * 0.243, 0.5, 0.152), LAPEL, CLOTH)
		coat.triangle(Vector3(s * 0.089, 0.498, 0.184), Vector3(-0.027, 0.147, 0.197),
			Vector3(s * 0.221, 0.432, 0.17), LAPEL.darkened(0.088), CLOTH)
		coat.box(Vector3(s * 0.177, 0.061, 0.134), Vector3(0.176, 0.039, 0.025),
			LAPEL, CLOTH, Vector3(0, s * 0.435, s * 0.136))
	for button in [-0.05, 0.082, 0.192]:
		coat.box(Vector3(-0.036, button, 0.184), Vector3(0.032, 0.033, 0.018), Color("#261e1d"))
	_chest = coat.build(self)
	var hem := Kit.new()
	hem.lathe(Vector3(0, 0, -0.184), [Vector3(-0.313, 0.328, 0.246), Vector3(-0.287, 0.326, 0.239),
		Vector3(0.037, 0.258, 0.173)], 8, WOOL, CLOTH)
	_skirt = hem.build(self)


func _build_limbs(side: int) -> Limb:
	var limb := super._build_limbs(side)
	limb.sleeve.free()
	limb.cuff.free()
	var sleeve := Kit.new()
	sleeve.lathe(Vector3.ZERO, [Vector3(-0.353, 0.095, 0.089), Vector3(-0.26, 0.117, 0.106),
		Vector3(-0.219, 0.109, 0.099), Vector3(-0.016, 0.131, 0.126), Vector3(0.059, 0.074, 0.068)],
		7, WOOL, CLOTH)
	limb.sleeve = sleeve.build(self)
	var arm := Kit.new()
	arm.lathe(Vector3.ZERO, [Vector3(-0.315, 0.081, 0.084), Vector3(-0.069, 0.107, 0.106),
		Vector3(0.026, 0.097, 0.094)], 7, WOOL, CLOTH)
	arm.box(Vector3(0, -0.316, 0), Vector3(0.123, 0.033, 0.135), LINEN, CLOTH)
	for y in [-0.246, -0.19]:
		arm.box(Vector3(side * 0.087, y, 0), Vector3(0.019, 0.022, 0.022), LAPEL)
	limb.cuff = arm.build(self)
	return limb


func _build_head() -> void:
	var face := Kit.new()
	var crease := Color("#ac6e52")
	face.lathe(Vector3(0, 0.21, 0.009), [Vector3(-0.197, 0.126, 0.134),
		Vector3(-0.147, 0.187, 0.182), Vector3(-0.061, 0.218, 0.198),
		Vector3(0.083, 0.214, 0.201), Vector3(0.17, 0.16, 0.15)], 8, _skin)
	face.lathe(Vector3(0, 0.21, 0.009), [Vector3(-0.198, 0.126, 0.134),
		Vector3(-0.149, 0.188, 0.181)], 8, Color("#bd815e"))
	face.oval(Vector3(0, 0.281, -0.075), Vector3(0.249, 0.186, 0.196), PEPPER)
	for s in [-1, 1]:
		face.oval(Vector3(s * 0.206, 0.176, -0.01), Vector3(0.043, 0.063, 0.044), _skin, 6)
		face.box(Vector3(s * 0.202, 0.259, 0.068), Vector3(0.044, 0.157, 0.103),
			PEPPER, Kit.PLAIN, Vector3(0, s * 0.337, 0))
		for i in 3:
			face.box(Vector3(s * (0.213 - i * 0.008), 0.269 - i * 0.02, 0.097 + i * 0.019),
				Vector3(0.012, 0.106, 0.017), SALT.darkened(0.19 * i), Kit.PLAIN,
				Vector3(-0.223, s * 0.349, 0))
		# Narrow creases below the eyes read at both the counter and the vortex close-up.
		face.box(Vector3(s * 0.083, 0.149, 0.193), Vector3(0.053, 0.007, 0.005), crease,
			Kit.PLAIN, Vector3(0, s * 0.28, s * 0.164))
		face.box(Vector3(s * 0.102, 0.101, 0.183), Vector3(0.005, 0.043, 0.007), crease,
			Kit.PLAIN, Vector3(0.229, s * 0.34, s * 0.512))
		face.box(Vector3(s * 0.213, 0.222, 0.071), Vector3(0.026, 0.098, 0.054),
			SALT.darkened(0.36), Kit.PLAIN, Vector3(0, s * 0.245, 0))
	for i in 5:
		var tuft := Vector3(-0.18 + i * 0.08, 0.388 + 0.029 * sin(i * 2.1), 0.101 + sin(i * 0.79) * 0.06)
		face.lathe(tuft, [Vector3(-0.111, 0.021, 0.019), Vector3(0.017, 0.107, 0.083),
			Vector3(0.099, 0.051, 0.051)], 6, PEPPER.lightened(i * 0.023),
			Kit.PLAIN, Vector3(-0.229, 0, -0.54))
	_head = face.build(_chest, Vector3(0, _height + 0.041, 0))
	for s in [-1, 1]:
		var brow := Kit.new()
		brow.box(Vector3.ZERO, Vector3(0.098, 0.021, 0.017), PEPPER)
		brow.box(Vector3(s * 0.054, -0.005, 0), Vector3(0.032, 0.014, 0.016), PEPPER,
			Kit.PLAIN, Vector3(0, 0, -s * 0.39))
		_brows.append(brow.build(_head, Vector3(s * 0.08, 0.264, 0.199)))
	var eyes := Kit.new()
	for s in [-1, 1]:
		eyes.box(Vector3(s * 0.079, 0, 0), Vector3(0.03, 0.071, 0.019), INK)
	_eyes = eyes.build(_head, Vector3(0, 0.199, 0.193))
	var lips := Kit.new()
	var base := Vector3(0, -0.043, 0)
	var top := Vector3(0, 0.033, 0)
	var l := Vector3(-0.064, 0, 0)
	var r := Vector3(0.064, 0, 0)
	lips.quad(l, Vector3(-0.041, -0.036, 0), Vector3(0.041, -0.036, 0), r, Color("#331723"))
	lips.quad(l, r, Vector3(0.043, 0.027, 0), Vector3(-0.043, 0.027, 0), Color("#331723"))
	lips.triangle(Vector3(-0.043, 0.027, 0), Vector3(0.043, 0.027, 0), top, Color("#331723"))
	lips.triangle(Vector3(-0.041, -0.035, 0.002), base, Vector3(0.041, -0.035, 0.002), Color("#af5450"))
	lips.triangle(Vector3(-0.041, -0.035, 0.002), Vector3(0.041, -0.035, 0.002),
		Vector3(0, -0.021, 0.003), Color("#af5450"))
	lips.box(Vector3(0, 0.019, 0.002), Vector3(0.084, 0.011, 0.002), LINEN)
	_mouth = lips.build(_head, Vector3(0, 0.092, 0.19))


func express(strain: float, grief: float, vowel: float, gaze: float) -> void:
	_eyes.position.x = 0.008 * gaze
	_eyes.scale.y *= 1.0 - 0.23 * strain
	for i in 2:
		var s := i * 2 - 1
		var brow := _brows[i]
		brow.rotation.z = s * (0.045 + 0.29 * strain - 0.397 * grief) - 0.037
		brow.position.y = 0.257 + 0.012 * grief - 0.014 * strain + 0.003 * s
	_mouth.scale = Vector3(0.69 + 0.24 * strain + 0.315 * vowel, 0.119 + vowel, 1)
	_mouth.rotation.z = -0.058 * grief
