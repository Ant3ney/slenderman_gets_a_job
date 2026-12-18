extends RefCounted

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const LEATHER := Color("#493528")
const BOOT := Color("#282122")
const STEEL := Color("#474855")
const BUCKLE := Color("#c7984d")
const INK := Color("#1d191e")
const TAN := Color("#bda575")
const LINEN := Color("#ebe3bf")
const DRAB := [
	Color("#676538"), Color("#53583b"), Color("#444a3c"),
	Color("#6a693f"), Color("#63624a"), Color("#434738"),
	Color("#6d7143"), Color("#54553b"), Color("#4c594c"),
]
const SKIN := [
	Color("#ca8056"), Color("#a66a48"), Color("#7f482f"),
	Color("#dc986c"), Color("#bc7549"), Color("#efb184"),
	Color("#965736"), Color("#d79168"), Color("#643926"),
]


static func jacket(parent: Node3D, id: int) -> Node3D:
	var cloth: Color = DRAB[id]
	var coat := Kit.new()
	coat.lathe(Vector3.ZERO, [Vector3(-0.153, 0.331, 0.229), Vector3(0.11, 0.347, 0.225),
		Vector3(0.29, 0.352, 0.233), Vector3(0.5, 0.432, 0.269), Vector3(0.62, 0.447, 0.244),
		Vector3(0.714, 0.332, 0.177), Vector3(0.742, 0.175, 0.147)], 10, cloth, Kit.CLOTH)
	coat.lathe(Vector3.UP * 0.666, [Vector3(0, 0.182, 0.156), Vector3(0.286, 0.144, 0.129)],
		8, SKIN[id].darkened(0.21))
	coat.triangle(Vector3(-0.134, 0.708, 0.189), Vector3(0, 0.498, 0.276),
		Vector3(0.134, 0.708, 0.189), Color("#272623"), Kit.CLOTH)
	coat.box(Vector3(0, 0.355, 0.247), Vector3(0.044, 0.313, 0.036),
		cloth.darkened(0.12), Kit.CLOTH, Vector3(0.118, 0, 0))
	for y: float in [0.243, 0.363, 0.483]:
		coat.box(Vector3(0, y, 0.246 + y * 0.067), Vector3(0.022, 0.024, 0.011), BOOT)
	coat.lathe(Vector3.ZERO, [Vector3(0.028, 0.366, 0.246), Vector3(0.152, 0.367, 0.246)],
		10, LEATHER, Kit.CLOTH)
	coat.box(Vector3(0, 0.087, 0.244), Vector3(0.149, 0.104, 0.037), BUCKLE, Kit.STONE)
	coat.box(Vector3(0, 0.087, 0.265), Vector3(0.112, 0.065, 0.013), LEATHER)
	coat.box(Vector3(-0.032, 0.087, 0.27), Vector3(0.078, 0.015, 0.022), BUCKLE)
	for s: int in [-1, 1]:
		coat.triangle(Vector3(s * 0.154, 0.737, 0.173), Vector3(s * 0.024, 0.624, 0.237),
			Vector3(s * 0.121, 0.541, 0.286), cloth.lightened(0.165), Kit.CLOTH)
		coat.triangle(Vector3(s * 0.154, 0.737, 0.173), Vector3(s * 0.121, 0.541, 0.286),
			Vector3(s * 0.211, 0.674, 0.21), cloth, Kit.CLOTH)
		coat.box(Vector3(s * 0.134, 0.422, 0.247), Vector3(0.163, 0.158, 0.048),
			cloth.darkened(0.14), Kit.CLOTH, Vector3(0.193, 0.178 * s, 0))
		coat.box(Vector3(s * 0.134, 0.477, 0.267), Vector3(0.169, 0.055, 0.031),
			cloth.lightened(0.087), Kit.CLOTH, Vector3(0.17, 0.178 * s, 0))
		coat.box(Vector3(s * 0.134, 0.465, 0.29), Vector3(0.018, 0.018, 0.01), BUCKLE)
		var strap := TAN if id == 2 and s == -1 else LEATHER
		var slope := Vector3(0.126, 0.478 * s, -0.135 * s)
		coat.box(Vector3(s * 0.282, 0.421, 0.204), Vector3(0.106, 0.556, 0.056),
			strap, Kit.CLOTH, slope)
		coat.box(Vector3(s * 0.309, 0.693, 0.049), Vector3(0.119, 0.073, 0.36),
			strap, Kit.CLOTH, Vector3(0.083, 0, -0.096 * s))
		coat.box(Vector3(s * 0.289, 0.546, 0.251), Vector3(0.107, 0.063, 0.023),
			BUCKLE, Kit.STONE, slope)
		coat.box(Vector3(s * 0.293, 0.546, 0.26), Vector3(0.08, 0.034, 0.019), BOOT, Kit.PLAIN, slope)
		for n in 2:
			var pouch := Vector3(s * (0.153 + n * 0.114), 0.09, 0.238 - 0.056 * n)
			var angle := Vector3(0, s * (0.3 + n * 0.34), 0)
			coat.box(pouch, Vector3(0.108, 0.181, 0.098), LEATHER, Kit.CLOTH, angle)
			coat.box(pouch + Vector3(0, 0.053, 0.023), Vector3(0.111, 0.069, 0.088),
				LEATHER.lightened(0.118), Kit.CLOTH, angle)
			coat.box(pouch + Vector3(0.025 * s, 0.037, 0.068), Vector3.ONE * 0.017, BUCKLE)
		if id == 0:
			coat.box(Vector3(s * 0.345, 0.719, 0), Vector3(0.198, 0.049, 0.148),
				BOOT, Kit.CLOTH, Vector3(0, 0, -s * 0.227))
			for n in 3:
				coat.box(Vector3(s * (0.314 + n * 0.041), 0.746 - n * 0.009, 0), Vector3(0.019, 0.015, 0.156),
					BUCKLE, Kit.STONE, Vector3(0, 0, -s * 0.227))
	if id != 0:
		coat.box(Vector3(0, 0.392, -0.287), Vector3(0.526, 0.528, 0.221), cloth.darkened(0.22), Kit.CLOTH)
		coat.rod(Vector3(-0.362, 0.629, -0.269), Vector3(0.362, 0.629, -0.269), 0.083, cloth)
	return coat.build(parent)


static func sleeve(parent: Node3D, id: int, side: int) -> Node3D:
	var m := Kit.new()
	var cloth: Color = DRAB[id]
	m.lathe(Vector3.ZERO, [Vector3(-0.417, 0.121, 0.121), Vector3(-0.214, 0.169, 0.16),
		Vector3(-0.069, 0.174, 0.179), Vector3(0.042, 0.162, 0.161), Vector3(0.126, 0.084, 0.096)],
		8, cloth, Kit.CLOTH)
	m.lathe(Vector3.ZERO, [Vector3(-0.351, 0.164, 0.158), Vector3(-0.259, 0.177, 0.172)],
		8, cloth.lightened(0.095), Kit.CLOTH)
	if id in [0, 1, 2]:
		m.box(Vector3(0, -0.122, 0.163), Vector3(0.132, 0.156, 0.024), BOOT, Kit.CLOTH)
		for n in (3 if id == 1 else 2):
			for s: int in [-1, 1]:
				m.box(Vector3(s * 0.027, -0.091 - 0.033 * n, 0.179), Vector3(0.062, 0.016, 0.008),
					LINEN if id else BUCKLE, Kit.PLAIN, Vector3(0, 0, -0.47 * s))
	if id == 0:
		m.oval(Vector3(0.047 * side, -0.03, 0.096), Vector3(0.106, 0.083, 0.05), cloth, 5)
	return m.build(parent)


static func forearm(parent: Node3D, id: int) -> Node3D:
	var arm := Kit.new()
	arm.lathe(Vector3.ZERO, [Vector3(-0.442, 0.083, 0.089), Vector3(-0.165, 0.136, 0.133),
		Vector3(-0.047, 0.139, 0.151), Vector3(0.072, 0.106, 0.103)], 8,
		SKIN[id] if id == 0 else DRAB[id], Kit.CLOTH)
	arm.lathe(Vector3.ZERO, [Vector3(-0.424, 0.101, 0.104), Vector3(-0.326, 0.118, 0.118)],
		8, LEATHER, Kit.CLOTH)
	arm.box(Vector3(0, -0.382, 0.099), Vector3(0.057, 0.051, 0.019), BUCKLE)
	return arm.build(parent)


static func hand(parent: Node3D, id: int, flat: bool, point: bool) -> Node3D:
	var m := Kit.new()
	var skin: Color = SKIN[id] if id == 0 else LEATHER
	m.lathe(Vector3.ZERO, [Vector3(-0.128, 0.109, 0.085), Vector3(-0.019, 0.097, 0.089),
		Vector3(0.042, 0.069, 0.061)], 7, skin)
	for i in 4:
		var x := 0.052 * (i - 1.5)
		var len := 0.323 - 0.026 * absf(i - 1) if flat or (point and i == 3) else 0.182
		m.box(Vector3(x, (-0.081 - len) * 0.5, 0.039), Vector3(0.051, len - 0.081, 0.087),
			skin, Kit.PLAIN, Vector3(0.136, 0, 0))
	m.rod(Vector3(0.084, -0.019, 0.036), Vector3(0.111, -0.122, 0.068),
		0.037, skin, 0.033, Kit.PLAIN, 5)
	return m.build(parent)


static func leg(parent: Node3D, id: int, lower: bool) -> Node3D:
	var m := Kit.new()
	var fabric: Color = DRAB[id].darkened(0.2)
	m.lathe(Vector3.ZERO, [Vector3(-0.512, 0.133, 0.136), Vector3(-0.23, 0.171, 0.171),
		Vector3(-0.05, 0.162, 0.164), Vector3(0.08, 0.121, 0.12)], 8, fabric, Kit.CLOTH)
	if lower:
		m.lathe(Vector3.ZERO, [Vector3(-0.548, 0.126, 0.125), Vector3(-0.278, 0.146, 0.154),
			Vector3(-0.19, 0.163, 0.169)], 8, BOOT, Kit.CLOTH)
		for i in 4:
			m.box(Vector3(0, -0.234 - 0.063 * i, 0.152 - 0.009 * i),
				Vector3(0.126, 0.018, 0.015), LEATHER.lightened(0.063))
	return m.build(parent)


static func boot(parent: Node3D) -> Node3D:
	var m := Kit.new()
	m.lathe(Vector3(0, 0, 0.086), [Vector3(-0.109, 0.147, 0.244), Vector3(-0.067, 0.146, 0.24)],
		8, INK, Kit.STONE)
	m.lathe(Vector3(0, 0, 0.086), [Vector3(-0.067, 0.139, 0.234), Vector3(0.027, 0.14, 0.222),
		Vector3(0.102, 0.104, 0.128)], 8, BOOT, Kit.CLOTH)
	m.box(Vector3(0, -0.032, 0.294), Vector3(0.194, 0.066, 0.039), STEEL.darkened(0.24), Kit.STONE)
	return m.build(parent)


static func rifle(parent: Node3D) -> Node3D:
	var prop := Kit.new()
	var shell := Color("#343942")
	var wood := Color("#824729")
	prop.lathe(Vector3.ZERO, [Vector3(-1.056, 0.098, 0.103), Vector3(-0.915, 0.102, 0.105),
		Vector3(-0.87, 0.067, 0.069), Vector3(0.211, 0.082, 0.084)], 8, STEEL, Kit.STONE)
	for r in 4:
		prop.box(Vector3(0, -0.872 + 0.052 * r, 0), Vector3(0.169, 0.024, 0.174), INK, Kit.STONE)
	prop.box(Vector3(0, -0.435, 0), Vector3(0.195, 0.504, 0.224), shell, Kit.STONE)
	prop.box(Vector3(0, -0.125, 0), Vector3(0.205, 0.374, 0.286), INK, Kit.STONE)
	prop.box(Vector3(0, -0.235, 0.184), Vector3(0.164, 0.197, 0.289), shell, Kit.STONE, Vector3(0.182, 0, 0))
	prop.box(Vector3(0, 0.316, 0), Vector3(0.131, 0.526, 0.146), wood, Kit.WOOD)
	prop.box(Vector3(0, 0.538, -0.064), Vector3(0.162, 0.273, 0.247), wood, Kit.WOOD)
	prop.box(Vector3(0, 0.691, -0.064), Vector3(0.182, 0.055, 0.271), BOOT, Kit.STONE)
	for s: int in [-1, 1]:
		prop.box(Vector3(s * 0.096, -0.452, 0), Vector3(0.035, 0.359, 0.208), wood, Kit.WOOD)
		for i in 3:
			prop.box(Vector3(s * 0.118, -0.543 + i * 0.093, 0), Vector3(0.018, 0.036, 0.149), INK)
		prop.box(Vector3(s * 0.108, -0.094, 0.076), Vector3(0.031, 0.063, 0.116), BUCKLE)
	return prop.build(parent)
