extends RefCounted

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const INK := Color("#1b1420")
const SILVER := Color("#928a80")
const LINEN := Color("#ffebca")
const WINE := Color("#a60e1b")
const BRASS := Color("#c78944")
const STEEL := Color("#483e43")
const PALETTE := {
	"bear": Color("#b95b27"), "chick": Color("#ffc42c"), "fox": Color("#bd4021"),
	"rabbit": Color("#845dae"), "clown": Color("#b49f96"), "growth": Color("#967155"),
	"diver": Color("#a27c58"), "flesher": Color("#718b85"), "grunt": Color("#bc8959"),
	"brute": Color("#8b675e"), "bunker": Color("#84463e"), "alien": Color("#32415a"),
	"thorn": Color("#5e4035"), "conductor": Color("#632331"),
}
const BAND := ["bear", "rabbit", "chick", "fox"]


static func torso(role: String, chest: Node3D, shell: Color) -> void:
	var m := Kit.new()
	var wide := 1.21 if role in ["diver", "bunker"] else 1.0
	var base := INK if role in ["alien", "thorn", "conductor"] else shell
	m.rod(Vector3(0, 0.656, 0), Vector3(0, 1.19, 0), 0.18, STEEL)
	m.lathe(Vector3.ZERO, [
		Vector3(0.05, 0.234, 0.195), Vector3(0.15, 0.334, 0.248),
		Vector3(0.45, 0.407 * wide, 0.31), Vector3(0.659, 0.423 * wide, 0.283),
		Vector3(0.787, 0.324, 0.229)], 10, base, Kit.CLOTH)
	m.oval(Vector3(0, 0.012, 0), Vector3(0.329, 0.163, 0.21), base)
	if role in BAND:
		var bib := Color("#ce8043") if role == "bear" else Color("#c0aabb")
		if role == "chick":
			bib = LINEN
			var words := Label3D.new()
			words.text = "LET'S\nEAT!!!"
			words.font_size = 52
			words.pixel_size = 0.002
			words.outline_size = 9
			words.modulate = Color("#ee840e")
			words.outline_modulate = Color("#792452")
			words.position = Vector3(0, 0.49, 0.377)
			chest.add_child(words)
		if role != "fox":
			m.oval(Vector3(0, 0.423, 0.207), Vector3(0.31, 0.321, 0.154), bib, 10)
		else:
			for i in 4:
				m.box(Vector3(0.078 * i - 0.14, 0.44 + 0.059 * i, 0.296), Vector3(0.065, 0.27, 0.05),
					INK, Kit.STONE, Vector3(0, 0, 0.34))
				m.rod(Vector3(0.077 * i - 0.193, 0.411 + 0.059 * i, 0.321),
					Vector3(0.077 * i - 0.11, 0.552 + 0.059 * i, 0.321), 0.014, SILVER)
		if role in ["bear", "rabbit"]:
			var bow := INK if role == "bear" else WINE
			for s: int in [-1, 1]:
				m.rod(Vector3(0, 0.748, 0.305), Vector3(s * 0.169, 0.764, 0.296), 0.041, bow, 0.107, Kit.CLOTH, 5)
			m.oval(Vector3(0, 0.748, 0.317), Vector3.ONE * 0.069, bow)
		if role == "bear":
			for y in [0.348, 0.542]:
				m.oval(Vector3(0, y, 0.361), Vector3(0.056, 0.056, 0.031), INK)
	elif role == "clown":
		m.lathe(Vector3.ZERO, [Vector3(-0.112, 0.41, 0.329), Vector3(0.054, 0.357, 0.278),
			Vector3(0.154, 0.313, 0.247)], 16, shell, Kit.CLOTH)
		for i in 26:
			var a := i * TAU / 26
			var n := Vector3(sin(a), 0, cos(a))
			m.rod(n * 0.197 + Vector3.UP * 0.841, n * 0.46 + Vector3.UP * (0.746 + 0.059 * (i % 2)),
				0.03, LINEN, 0.092, Kit.CLOTH, 6)
		for i in 3:
			m.oval(Vector3(0, 0.189 + 0.21 * i, 0.31), Vector3.ONE * 0.107, WINE)
	elif role in ["alien", "thorn"]:
		if role == "alien":
			var spine := [Vector3(0, 0.1, -0.1), Vector3(0.394, -0.24, -0.707),
				Vector3(0.926, -0.47, -0.794), Vector3(1.167, -0.356, -0.422),
				Vector3(1.072, 0.089, -0.075), Vector3(0.877, 0.208, 0.115)]
			m.tube(spine, 0.099, shell, 0.017)
			for p: Vector3 in spine:
				m.rod(p, p + Vector3(0.075, 0.166, -0.039), 0.073, shell, 0.005)
		for s: int in [-1, 1]:
			for i in 6:
				var h := 0.25 + i * 0.079
				m.tube([Vector3(0, h, 0.294), Vector3(s * 0.173, h + 0.09, 0.318),
					Vector3(s * 0.4, h + 0.097, 0.038)], 0.035, shell)
			for i in 3:
				m.tube([Vector3(s * 0.226, 0.26, -0.093), Vector3(s * 0.31, 0.477, -0.34 - i * 0.173),
					Vector3(s * 0.349, 0.98 + 0.05 * i, -0.466 - i * 0.151)], 0.084, shell, 0.053)
	elif role == "conductor":
		m.lathe(Vector3.ZERO, [Vector3(-0.844, 0.61, 0.367), Vector3(0.25, 0.344, 0.251)], 10, shell, Kit.CLOTH)
		for s: int in [-1, 1]:
			m.rod(Vector3(0, 0.12, 0.257), Vector3(s * 0.447, 0.892, 0.079), 0.036, shell, 0.212, Kit.CLOTH)
			m.rod(Vector3(0, 0.12, 0.297), Vector3(s * 0.418, 0.977, 0.283), 0.022, BRASS)
			for i in 4:
				m.oval(Vector3(s * 0.072, 0.118 + i * 0.117, 0.31), Vector3.ONE * 0.033, BRASS)
		m.rod(Vector3(0, 0.883, 0.271), Vector3(0, 0.46, 0.34), 0.057, LINEN, 0.171, Kit.CLOTH)
	else:
		_uniform(m, role, shell)
	m.build(chest)


static func _uniform(m: Kit, role: String, shell: Color) -> void:
	if role in ["diver", "brute"]:
		for i in 4:
			m.rod(Vector3.UP * (0.019 + i * 0.131), Vector3.UP * (0.153 + i * 0.131),
				0.39 + 0.022 * i, shell.darkened(0.27), 0.36 + 0.024 * i, Kit.STONE, 10)
		m.rod(Vector3.UP * 0.748, Vector3.UP * 0.851, 0.44, STEEL, 0.418, Kit.STONE, 12)
	if role == "brute":
		for n in range(-2, 3):
			m.box(Vector3(n * 0.13, -0.076, 0.322 - absf(n) * 0.017), Vector3(0.126, 0.444, 0.062),
				STEEL, Kit.STONE, Vector3(-0.16, 0.176 * n, 0.109 * n))
			m.oval(Vector3(n * 0.13, 0.075, 0.36 - absf(n) * 0.016), Vector3.ONE * 0.027, SILVER)
	if role in ["grunt", "growth"]:
		for i in 5:
			m.oval(Vector3(0, 0.287 + i * 0.083, 0.179), Vector3(0.326, 0.076, 0.144), shell)
		m.rod(Vector3.UP * -0.213, Vector3.UP * 0.147, 0.394, Color("#654335"), 0.321, Kit.CLOTH, 10)
	for side: int in [-1, 1]:
		if role != "grunt":
			var z := 0.448 if role in ["brute", "diver"] else 0.264
			var start := Vector3(side * 0.121, 0.188, z)
			var end := Vector3(side * 0.311, 0.748, z * 0.69)
			m.rod(start, end, 0.071, STEEL, 0.091, Kit.CLOTH, 5)
			for i in 4:
				m.oval(start.lerp(end, i / 4.0) + Vector3.BACK * 0.061, Vector3.ONE * 0.021, SILVER)
		if role == "growth":
			for i in 9:
				var p := Vector3(side * 0.32, 0.38 + sin(i) * 0.32, 0.122 + 0.094 * cos(i))
				m.oval(p, Vector3.ONE * (0.097 + 0.049 * cos(i)), BRASS.darkened(i * 0.051), 6)


static func limb(role: String, shell: Color, arm: bool, lower: bool, side: int) -> Kit:
	var m := Kit.new()
	var radius := 0.131 if arm else 0.157
	if role in ["alien", "thorn", "growth", "grunt"]:
		radius *= 0.69
	if role in ["bunker", "diver"]:
		radius *= 1.21
	var mechanical := role in BAND
	if mechanical:
		m.rod(Vector3.ZERO, Vector3.DOWN * 0.46, 0.061, STEEL, -1, Kit.STONE)
		m.oval(Vector3.ZERO, Vector3.ONE * radius * 0.77, STEEL)
		for i in 3:
			var wire := WINE if i == 1 else SILVER
			m.rod(Vector3(0.055 * (i - 1), 0, 0.062), Vector3(0.055 * (i - 1), -0.449, 0.062), 0.014, wire)
		if (role == "fox" and not arm) or (role == "bear" and not arm and side == 1 and not lower):
			for i in 4:
				m.rod(Vector3.DOWN * (0.051 + i * 0.113), Vector3.DOWN * (0.094 + i * 0.113),
					0.104, SILVER)
			if role == "fox":
				return m
			m.tube([Vector3(-0.041, -0.02, 0.047), Vector3(-0.132, -0.21, 0.166),
				Vector3(-0.078, -0.344, 0.077)], 0.018, INK)
	var split := mechanical and ((role == "bear" and not arm and side == 1 and not lower) or
		(role == "fox" and lower))
	var start := -0.25 if split else (-0.376 if mechanical else -0.47)
	var puff := 1.46 if role == "clown" and not lower else 1.08
	var r := radius * puff
	var top := -0.05 if lower and mechanical else 0.043
	m.lathe(Vector3.ZERO, [Vector3(start, radius * 0.79, radius * 0.79),
		Vector3(start + 0.05, radius, radius), Vector3(-0.131, r, r), Vector3(top, r * 0.75, r * 0.75)],
		8, shell, Kit.CLOTH)
	if role == "growth" and side < 0:
		for i in 8:
			var p := Vector3(sin(i) * radius, -0.035 - 0.042 * i, 0.074)
			m.oval(p, Vector3.ONE * (0.055 + 0.022 * sin(i)), BRASS.darkened(0.27 * absf(cos(i))), 6)
	if role == "brute" and arm and lower and side > 0:
		m.rod(Vector3(0, -0.17, 0), Vector3(0, -0.908, 0.239), 0.143, SILVER, 0.002, Kit.STONE, 4)
	if mechanical:
		for i in 4:
			var pos := Vector3(0.053 * sin(i * 7), start + i * 0.046, radius * 0.924)
			m.box(pos, Vector3(0.028, 0.049, 0.012), shell.darkened(0.39), Kit.STONE, Vector3(0, 0, 0.72 * i))
	elif lower and role in ["grunt", "diver", "clown", "brute", "bunker"]:
		var lining := LINEN if role in ["grunt", "clown"] else STEEL
		for i in range(1, 5):
			var y := -0.39 + i * 0.047
			m.rod(Vector3.UP * y, Vector3.UP * (y + 0.042), radius * 1.19, lining, radius * 1.07, Kit.CLOTH)
	return m


static func shoe(role: String, shell: Color) -> Kit:
	var m := Kit.new()
	var sole := shell
	if role in ["fox", "diver", "clown", "chick"]:
		sole = {"fox": STEEL, "diver": INK, "clown": WINE, "chick": Color("#e96619")}[role]
	m.oval(Vector3(0, 0.012, 0.065), Vector3(0.192, 0.136, 0.237), sole)
	for i in range(-1, 2):
		m.oval(Vector3(i * 0.124, -0.027, 0.231), Vector3(0.08, 0.093, 0.14), sole, 6)
	return m


static func hand(role: String, shell: Color, side: int) -> Kit:
	var m := Kit.new()
	if role == "fox" and side < 0:
		m.rod(Vector3.DOWN * 0.07, Vector3.UP * 0.12, 0.1, STEEL)
		var hook := [Vector3(0, 0.079, 0)]
		for i in 10:
			var a := i * 0.51
			hook.append(Vector3(-sin(a) * 0.147, 0.308 - cos(a) * 0.147, 0))
		m.tube(hook, 0.046, SILVER, 0.003)
		return m
	var color := shell
	if role == "diver":
		color = INK
	elif role in ["clown", "conductor"]:
		color = LINEN
	var claws := role in ["clown", "bunker", "thorn", "alien", "brute", "growth", "grunt", "fox"]
	var width := 0.028 if claws else 0.046
	var grips := side < 0 and role in ["bear", "rabbit", "chick"]
	m.oval(Vector3.ZERO, Vector3(0.137, 0.122, 0.101), color)
	for i in 4:
		var x := (i - 1.5) * 0.064
		var start := Vector3(x, -0.058, 0.032)
		var knuckle := Vector3(x * 1.35, -0.159 + 0.027 * absf(i - 2), 0.048)
		var end := Vector3(x * 1.52, -0.304 + 0.037 * absf(i - 2), 0.101)
		if grips:
			end = Vector3(x, -0.081, 0.15)
		m.rod(start, knuckle, width, color)
		m.rod(knuckle, end, width, color, 0.007 if claws else 0.037)
	m.rod(Vector3(-side * 0.094, -0.014, 0.028), Vector3(-side * 0.179, -0.098, 0.096), width * 1.26, color)
	if role == "bear" and side < 0:
		m.rod(Vector3(0, -0.276, 0.087), Vector3(0, 0.176, 0.087), 0.048, INK, 0.078)
		m.oval(Vector3(0, 0.232, 0.087), Vector3.ONE * 0.133, SILVER, 12)
		m.rod(Vector3(0, 0.21, 0.087), Vector3(0, 0.248, 0.087), 0.137, STEEL, -1, Kit.PLAIN, 12)
	if role == "chick" and side < 0:
		_cake(m)
	if role == "conductor" and side > 0:
		m.rod(Vector3.ZERO, Vector3(0.116, -0.667, 0), 0.023, BRASS, 0.005)
	return m


static func _cake(m: Kit) -> void:
	m.rod(Vector3.UP * 0.107, Vector3.UP * 0.129, 0.282, SILVER, 0.31, Kit.STONE, 12)
	m.rod(Vector3.UP * 0.129, Vector3.UP * 0.256, 0.121, WINE, 0.174, Kit.CLOTH, 12)
	m.oval(Vector3.UP * 0.286, Vector3(0.191, 0.114, 0.188), Color("#ec548b"))
	for s: int in [-1, 1]:
		m.oval(Vector3(s * 0.067, 0.287, 0.154), Vector3.ONE * 0.048, LINEN)
		m.oval(Vector3(s * 0.067, 0.284, 0.188), Vector3.ONE * 0.026, INK)
	m.rod(Vector3.UP * 0.366, Vector3.UP * 0.504, 0.019, LINEN)
	m.rod(Vector3.UP * 0.51, Vector3.UP * 0.596, 0.026, Color("#ffd56e"), 0.002, Kit.GLOW)


static func guitar() -> Kit:
	var m := Kit.new()
	for s: int in [-1, 1]:
		m.rod(Vector3(0.113, 0, 0), Vector3(-0.464, s * 0.276, 0), 0.155, WINE, 0.017, Kit.CLOTH, 5)
	m.box(Vector3(0.469, 0, 0), Vector3(0.953, 0.128, 0.088), INK, Kit.WOOD)
	for i in 14:
		m.box(Vector3(0.16 + i * 0.05, 0, 0.045), Vector3(0.012, 0.126, 0.012), SILVER)
	for i in 4:
		m.box(Vector3(0.438, (i - 1.5) * 0.025, 0.077), Vector3(1.038, 0.007, 0.007), LINEN)
	m.rod(Vector3(0.86, 0, 0), Vector3(1.082, 0.075, 0), 0.116, WINE, 0.034)
	return m
