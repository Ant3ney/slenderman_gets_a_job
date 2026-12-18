extends RefCounted

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const DARK := Color("#150e1a")
const CAVITY := Color("#360f1a")
const IVORY := Color("#ffe8be")
const SILVER := Color("#79828b")
const RED := Color("#bf2921")
const GOLD := Color("#ffbb45")


# 0.0 is the eye line. Lower teeth are built around a hinge 0.22 below it.
static func sculpt(role: String, face: Kit, eyes: Kit, jaw: Kit, shell: Color) -> void:
	match role:
		"bear", "rabbit", "chick", "fox":
			_band(role, face, eyes, jaw, shell)
		"clown":
			_clown(face, eyes, jaw)
		"diver", "growth", "flesher":
			_deep(role, face, eyes, shell)
		"alien":
			_alien(face, jaw)
		"thorn", "conductor":
			_watch(role, face, eyes, shell)
		_:
			_ruins(role, face, eyes, jaw, shell)


static func _eye(face: Kit, eyes: Kit, at: Vector3, iris: Color, size := 1.0) -> void:
	face.oval(at, Vector3(0.132, 0.145, 0.08) * size, DARK, 10)
	eyes.oval(at + Vector3(0, 0, 0.031) * size, Vector3(0.098, 0.105, 0.089) * size, IVORY, 12)
	eyes.rod(at + Vector3(0, 0, 0.107) * size, at + Vector3(0, 0, 0.122) * size, 0.058 * size, iris, -1, Kit.GLOW, 12)
	eyes.rod(at + Vector3(0, 0, 0.122) * size, at + Vector3(0, 0, 0.126) * size, 0.03 * size, DARK)
	eyes.rod(at + Vector3(-0.017, 0.023, 0.126) * size, at + Vector3(-0.017, 0.023, 0.129) * size,
		0.012 * size, Color.WHITE, -1, Kit.GLOW)


static func _teeth(face: Kit, jaw: Kit, sharp: bool, rows := 1, width := 0.23) -> void:
	for row in rows:
		for i in range(-4, 5):
			var u := i / 4.0
			var upper := Vector3(width * u, -0.208, 0.45 - u * u * 0.125 - row * 0.067)
			var lower := upper + Vector3(0, 0.116, -0.02)
			var length := 0.072 + 0.031 * cos(i * 4.0 + row) if sharp else 0.049
			if sharp:
				face.rod(upper, upper + Vector3.DOWN * length, 0.029, IVORY, 0.002)
				jaw.rod(lower, lower + Vector3.UP * length, 0.029, IVORY, 0.002)
			else:
				face.box(upper + Vector3.DOWN * 0.012, Vector3(0.052, 0.063, 0.064), IVORY)
				jaw.box(lower + Vector3.UP * 0.012, Vector3(0.052, 0.059, 0.059), IVORY)


static func _band(role: String, face: Kit, eyes: Kit, jaw: Kit, shell: Color) -> void:
	var muzzle := Color("#d28a4b")
	var iris := Color("#5ebeff")
	match role:
		"rabbit":
			muzzle = Color("#c2a4bb")
			iris = Color("#fe6f74")
		"fox":
			muzzle = Color("#c66437")
			iris = GOLD
		"chick":
			muzzle = Color("#e96816")
			iris = Color("#d566bc")
	face.lathe(Vector3.ZERO, [Vector3(-0.24, 0.31, 0.22), Vector3(-0.1, 0.42, 0.36),
		Vector3(0.18, 0.39, 0.34), Vector3(0.33, 0.23, 0.22)], 10, shell, Kit.CLOTH)
	face.oval(Vector3(0, -0.21, 0.106), Vector3(0.31, 0.154, 0.21), DARK)
	for side: int in [-1, 1]:
		var ear := Vector3(side * 0.396, 0.235, 0)
		match role:
			"bear":
				face.rod(ear, ear + Vector3.BACK * 0.128, 0.174, shell, 0.165, Kit.CLOTH, 10)
				face.rod(ear + Vector3.BACK * 0.127, ear + Vector3.BACK * 0.148, 0.112, muzzle, -1, Kit.CLOTH)
			"rabbit":
				var base := Vector3(side * 0.15, 0.26, 0)
				var joint := base + Vector3(side * 0.042, 0.28, 0)
				var end := joint + Vector3(side * 0.095, 0.26, 0.096)
				face.rod(base, joint, 0.089, shell, 0.125, Kit.CLOTH)
				face.rod(base + Vector3.BACK * 0.064, joint + Vector3.BACK * 0.085, 0.05, muzzle, 0.075)
				face.oval(joint, Vector3.ONE * 0.115, DARK)
				face.rod(joint, end, 0.132, shell, 0.086, Kit.CLOTH)
			"chick":
				face.oval(Vector3(side * 0.081, 0.367, 0), Vector3(0.062, 0.18, 0.054), shell,
					6, Vector3(0, 0, side * -0.73))
			"fox":
				var tip := ear + Vector3(side * 0.173, 0.255, 0.07)
				face.rod(ear, tip, 0.149, shell, 0.014, Kit.CLOTH)
				face.rod(ear + Vector3.BACK * 0.076, tip + Vector3.BACK * 0.012, 0.09, muzzle, 0.002)
				for i in 3:
					face.rod(Vector3(side * 0.31, -0.086 - i * 0.06, 0.13),
						Vector3(side * (0.59 - i * 0.05), -0.01 - i * 0.089, 0.087),
						0.072, shell, 0.002, Kit.CLOTH)
		if role == "fox" and side < 0:
			face.oval(Vector3(-0.15, 0.065, 0.33), Vector3(0.157, 0.133, 0.093), DARK)
			face.box(Vector3(-0.07, 0.144, 0.33), Vector3(0.56, 0.049, 0.045), DARK, Kit.CLOTH, Vector3(0, 0, 0.55))
		else:
			_eye(face, eyes, Vector3(side * 0.146, 0.062, 0.286), iris)
			face.box(Vector3(side * 0.142, 0.177, 0.353), Vector3(0.213, 0.062, 0.065),
				DARK, Kit.CLOTH, Vector3(0, 0, side * 0.29))
		if role != "chick":
			face.oval(Vector3(side * 0.111, -0.119, 0.378), Vector3(0.178, 0.114, 0.13), muzzle, 10)
			for i in 3:
				face.oval(Vector3(side * (0.092 + i * 0.035), -0.12 + (i % 2) * 0.032, 0.502),
					Vector3.ONE * 0.011, DARK, 5)
	if role == "chick":
		face.oval(Vector3(0, 0.39, 0), Vector3(0.072, 0.168, 0.064), shell)
		face.oval(Vector3(0, -0.144, 0.395), Vector3(0.271, 0.102, 0.213), muzzle)
	else:
		face.oval(Vector3(0, -0.026, 0.474), Vector3(0.105, 0.064, 0.076), DARK)
	if role == "bear":
		face.rod(Vector3(0, 0.293, 0), Vector3(0, 0.34, 0), 0.28, DARK, -1, Kit.CLOTH, 12)
		face.rod(Vector3(0, 0.336, 0), Vector3(0, 0.56, 0), 0.181, DARK, 0.208, Kit.CLOTH, 12)
		face.rod(Vector3(0, 0.344, 0), Vector3(0, 0.406, 0), 0.189, Color("#59323d"), -1, Kit.CLOTH, 12)
	_teeth(face, jaw, role == "fox")
	jaw.oval(Vector3(0, -0.116, 0.184), Vector3(0.312, 0.094, 0.303), muzzle if role == "chick" else shell)
	jaw.oval(Vector3(0, -0.065, 0.203), Vector3(0.26, 0.054, 0.223), CAVITY)


static func _clown(face: Kit, eyes: Kit, jaw: Kit) -> void:
	var chalk := Color("#e8d7cc")
	face.lathe(Vector3.ZERO, [Vector3(-0.26, 0.189, 0.236), Vector3(-0.082, 0.269, 0.348),
		Vector3(0.094, 0.292, 0.354), Vector3(0.319, 0.248, 0.287),
		Vector3(0.404, 0.133, 0.164)], 12, chalk, Kit.CLOTH)
	for i in range(-3, 4):
		var p := Vector3(sin(i * 0.49) * 0.282, 0.111 + cos(i * 0.48) * 0.304, -0.077)
		face.oval(p, Vector3(0.121, 0.146, 0.28), Color("#993309").darkened(0.049 * absf(i)),
			8, Vector3(0.103 * i, 0.0, 0.29 * i))
	for s: int in [-1, 1]:
		for i in 3:
			var hair := Color("#ab340e").darkened(0.098 * i)
			face.oval(Vector3(s * (0.361 + i * 0.039), -0.093 + i * 0.074, -0.028),
				Vector3(0.27, 0.145, 0.245), hair, 9, Vector3(0, 0.128 * s, 0.48 * s))
			face.rod(Vector3(s * 0.462, 0.053, -0.067),
				Vector3(s * (0.578 + 0.038 * i), 0.306 - i * 0.042, -0.137), 0.166, hair, 0.014, Kit.CLOTH)
		_eye(face, eyes, Vector3(s * 0.118, 0.021, 0.311), GOLD, 0.481)
		face.box(Vector3(s * 0.119, 0.069, 0.352), Vector3(0.176, 0.052, 0.054), Color("#39222a"),
			Kit.CLOTH, Vector3(0, 0, s * 0.376))
		face.box(Vector3(s * 0.119, 0.108, 0.337), Vector3(0.193, 0.072, 0.072), chalk,
			Kit.CLOTH, Vector3(0, 0, s * 0.376))
		face.tube([Vector3(s * 0.214, -0.177, 0.359), Vector3(s * 0.139, -0.073, 0.351),
			Vector3(s * 0.176, 0.281, 0.264)], 0.018, Color("#831312"), 0.003)
		face.rod(Vector3(s * 0.16, 0.076, 0.382), Vector3(s * 0.17, 0.188, 0.302),
			0.009, RED, 0.002)
		face.oval(Vector3(s * 0.126, -0.101, 0.273), Vector3(0.129, 0.094, 0.089), chalk)
	face.oval(Vector3(0, -0.074, 0.37), Vector3(0.067, 0.046, 0.051), Color("#851320"))
	face.oval(Vector3(0, -0.187, 0.303), Vector3(0.247, 0.045, 0.149), Color("#881223"))
	jaw.oval(Vector3(0, -0.133, 0.208), Vector3(0.202, 0.091, 0.261), chalk)
	jaw.oval(Vector3(0, -0.098, 0.219), Vector3(0.195, 0.049, 0.259), Color("#881223"))
	jaw.oval(Vector3(0, -0.086, 0.217), Vector3(0.176, 0.054, 0.224), CAVITY)
	_teeth(face, jaw, true, 3, 0.171)


static func throat() -> Kit:
	var m := Kit.new()
	m.lathe(Vector3.ZERO, [Vector3(-1.0, 0.177, 0.154), Vector3(-0.657, 0.203, 0.164),
		Vector3(-0.103, 0.257, 0.217), Vector3(0.071, 0.226, 0.179)], 12, CAVITY)
	for s: int in [-1, 1]:
		m.rod(Vector3(s * 0.239, 0, 0.193), Vector3(s * 0.169, -1.0, 0.233), 0.024, Color("#8b2621"))
		for i in 12:
			var p := Vector3(s * (0.204 - 0.0054 * i), -i / 12.0, 0.211)
			m.rod(p, p + Vector3(-0.055 * s, 0.045 * cos(i), 0.036), 0.018, IVORY, 0.002)
	return m


static func _deep(role: String, face: Kit, eyes: Kit, shell: Color) -> void:
	if role == "diver":
		face.oval(Vector3.ZERO, Vector3(0.405, 0.438, 0.39), shell, 12)
		face.rod(Vector3(0, 0, 0.214), Vector3(0, 0, 0.33), 0.322, SILVER, 0.3, Kit.STONE, 12)
		face.oval(Vector3(0, 0, 0.297), Vector3(0.284, 0.267, 0.157), Color("#3d8790"), 12)
		for i in 7:
			var p := Vector3(-0.087, 0.037, 0.447)
			var v := Vector3(cos(i * 1.86), sin(i * 1.86), 0)
			face.tube([p, p + v * 0.091 - Vector3.BACK * 0.012,
				p + v.rotated(Vector3.BACK, 0.23) * 0.182 - Vector3.BACK * 0.034], 0.009, IVORY, 0.001)
		for side: int in [-1, 1]:
			face.rod(Vector3(side * 0.319, 0, 0), Vector3(side * 0.441, 0, 0), 0.126, GOLD)
	else:
		face.oval(Vector3.ZERO, Vector3(0.308, 0.341, 0.33), shell)
		for i in 28:
			var v := Vector3(sin(i * 1.74), sin(i * 1.12), cos(i * 1.74)).normalized()
			var p := v * (0.288 + 0.045 * cos(i))
			if role == "growth":
				face.oval(p, Vector3.ONE * (0.112 + 0.062 * sin(2 * i)), GOLD.darkened(0.44 + 0.17 * sin(i)), 6)
			else:
				face.oval(p, Vector3.ONE * 0.112, Color("#274246"), 6)
				eyes.rod(p + v * 0.097, p + v * 0.115, 0.033, Color("#56ffff"), -1, Kit.GLOW)
		if role == "growth":
			face.oval(Vector3(0.089, 0.085, 0.318), Vector3(0.155, 0.18, 0.125), CAVITY)
	if role != "growth":
		for s: int in [-1, 1]:
			for i in 2:
				var x := s * (0.075 + i * 0.086)
				face.tube([Vector3(x, -0.18, 0.323), Vector3(x, -0.43, 0.492),
					Vector3(x * 2.1, -0.634 - 0.107 * i, 0.405), Vector3(s * 0.304, -0.71, 0.13)],
					0.055, DARK)


static func _alien(face: Kit, jaw: Kit) -> void:
	face.oval(Vector3(0, 0.091, -0.371), Vector3(0.288, 0.232, 0.918), Color("#30394e"),
		12, Vector3(0.199, 0, 0))
	face.oval(Vector3(0, -0.131, 0.154), Vector3(0.223, 0.163, 0.301), DARK)
	for s: int in [-1, 1]:
		face.tube([Vector3(s * 0.147, -0.145, 0.273), Vector3(s * 0.254, 0.014, -0.159),
			Vector3(s * 0.228, 0.138, -0.634), Vector3(s * 0.086, 0.176, -1.219)], 0.041, Color("#536278"))
		for i in 8:
			var x := s * 0.171
			face.tube([Vector3(x, -0.06, 0.014 - 0.083 * i),
				Vector3(x * 1.17, -0.152, 0.084 - 0.07 * i), Vector3(x, -0.296, 0.132 - 0.043 * i)],
				0.028, SILVER.darkened(0.36))
	jaw.oval(Vector3(0, -0.115, 0.227), Vector3(0.213, 0.081, 0.239), DARK)
	_teeth(face, jaw, true, 2, 0.155)


static func _watch(role: String, face: Kit, eyes: Kit, shell: Color) -> void:
	face.oval(Vector3.ZERO, Vector3(0.305, 0.359, 0.273), DARK)
	if role == "thorn":
		for i in 10:
			var a := TAU * i / 10
			face.tube([Vector3(0, -0.51, 0.067), Vector3(cos(a) * 0.363, -0.025, sin(a) * 0.323),
				Vector3(cos(a + 0.76) * 0.311, 0.244, sin(a + 0.76) * 0.233), Vector3(0, 0.418, 0)], 0.039, shell)
		eyes.rod(Vector3(0, 0.044, 0.243), Vector3(0, 0.044, 0.326), 0.036, IVORY, -1, Kit.GLOW)
	else:
		for s: int in [-1, 1]:
			face.tube([Vector3(s * 0.196, 0.152, 0.033), Vector3(s * 0.32, 0.367, 0.022),
				Vector3(s * 0.18, 0.58, 0)], 0.093, GOLD, 0.004)
			face.rod(Vector3(s * 0.134, 0.064, 0.204), Vector3(0, -0.283, 0.444), 0.15,
				RED if s < 0 else GOLD, 0.004)
			_eye(face, eyes, Vector3(s * 0.126, 0.072, 0.297), GOLD, 0.42)


static func _ruins(role: String, face: Kit, eyes: Kit, jaw: Kit, shell: Color) -> void:
	if role == "brute":
		face.oval(Vector3(0, 0.024, 0), Vector3(0.293, 0.411, 0.328), shell)
		face.oval(Vector3(0, 0.012, 0.229), Vector3(0.193, 0.329, 0.172), DARK)
		for s: int in [-1, 1]:
			face.tube([Vector3(-0.057, -0.358, 0.183), Vector3(s * 0.204, -0.115, 0.341),
				Vector3(s * 0.14 + 0.072, 0.207, 0.336), Vector3(0.082, 0.439, 0.136)], 0.075, shell)
			for i in 7:
				var p := Vector3(s * 0.113 + 0.034 * sin(i * 0.7) + 0.031, i * 0.062 - 0.159, 0.411)
				face.rod(p, p - Vector3(s * (0.038 + 0.027 * sin(1.26 * i)), 0.028, 0), 0.026, IVORY, 0.007)
		jaw.oval(Vector3(0, -0.124, 0.136), Vector3(0.144, 0.113, 0.145), shell)
		return
	var grunt := role == "grunt"
	var width := 0.233 if grunt else 0.366
	face.oval(Vector3(0, 0.041, 0), Vector3(width, 0.319, 0.371), shell, 10)
	face.oval(Vector3(0, -0.169, 0.202), Vector3(width * 0.89, 0.258, 0.203), CAVITY)
	for s: int in [-1, 1]:
		_eye(face, eyes, Vector3(s * width * 0.55, 0.059, 0.298), GOLD, 0.254)
		face.oval(Vector3(s * width * 0.547, 0.098, 0.291), Vector3(0.134, 0.079, 0.057), shell,
			7, Vector3(0, 0.287 * s, 0.164 * s))
		face.rod(Vector3(s * width * 0.231, 0.017, 0.322),
			Vector3(s * width * 0.968, -0.173, 0.338), 0.078, shell, 0.066, Kit.CLOTH)
	if grunt:
		face.oval(Vector3(0, -0.096, 0.36), Vector3(0.212, 0.081, 0.146), shell)
	else:
		face.oval(Vector3(0, -0.077, 0.324), Vector3(0.291, 0.114, 0.137), shell)
		_teeth(face, jaw, true, 2, 0.224)
	jaw.oval(Vector3(0, -0.113, 0.168), Vector3(width, 0.091, 0.296), shell)
