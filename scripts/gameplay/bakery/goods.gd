extends RefCounted

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const BAKER := preload("res://scripts/gameplay/passage/baker.gd")
const BRASS := Color("#c89345")
const CHINA := Color("#efdfbf")
const IRON := Color("#39323a")
const OAK := Color("#875031")
const SAGE := Color("#7e813c")
const PAPER := Color("#e9cd96")


static func make(parent: Node3D, kind: String) -> Node3D:
	var k := Kit.new()
	match kind:
		"roll", "loaf", "dough", "burnt":
			bread(k, Vector3.ZERO, kind)
		"tray", "dozen", "eleven":
			k.box(Vector3(0, 0.016, 0), Vector3(0.97, 0.032, 0.49), IRON)
			for s in [-1.0, 1.0]:
				k.box(Vector3(s * 0.473, 0.031, 0), Vector3(0.022, 0.047, 0.488), IRON.lightened(0.18))
				k.box(Vector3(0, 0.031, s * 0.233), Vector3(0.969, 0.047, 0.022), IRON.lightened(0.17))
			if kind != "tray":
				for i in (12 if kind == "dozen" else 11):
					bread(k, Vector3((i % 4 - 1.5) * 0.226, 0.032, (floorf(i / 4.0) - 1) * 0.149), "roll")
		"saucer", "spare":
			k.lathe(Vector3.ZERO, [Vector3(0, 0.122, 0.122), Vector3(0.035, 0.18, 0.18),
				Vector3(0.044, 0.179, 0.179)], 16, CHINA)
			if kind == "spare":
				bread(k, Vector3(0, 0.04, 0), "roll")
		"bowl":
			k.lathe(Vector3.ZERO, [Vector3(0, 0.112, 0.112), Vector3(0.12, 0.192, 0.192),
				Vector3(0.194, 0.204, 0.204)], 12, SAGE, Kit.STONE)
			k.lathe(Vector3.ZERO, [Vector3(0.166, 0.209, 0.209), Vector3(0.201, 0.211, 0.211)], 12, SAGE.lightened(0.18))
			k.oval(Vector3(0, 0.196, 0), Vector3(0.186, 0.032, 0.186), CHINA)
		"mug":
			var base := Node3D.new()
			parent.add_child(base)
			BAKER.cup_mesh(base, false).position.y = 0.087
			return base
		"broom":
			k.box(Vector3(0, 0.944, 0), Vector3(0.039, 1.657, 0.042), OAK, Kit.WOOD)
			for i in range(-7, 8):
				k.box(Vector3(i * 0.017, 0.124, 0), Vector3(0.022, 0.247, 0.069),
					BRASS.lightened(0.075 * (i % 4)), Kit.WOOD, Vector3(0, 0, i * 0.054))
			k.box(Vector3(0, 0.222, 0), Vector3(0.181, 0.05, 0.08), OAK)
		"rolling_pin":
			for h in [0.061, 0.027]:
				var w := 0.201 if h > 0.04 else 0.318
				k.lathe(Vector3(0, 0.061, 0), [Vector3(-w, h, h), Vector3(w, h, h)], 10,
					OAK.lightened(h * 5), Kit.WOOD, Vector3(0, 0, PI / 2))
		"ticket":
			k.box(Vector3(0, 0, 0), Vector3(0.199, 0.004, 0.119), CHINA, Kit.CLOTH)
			for i in 3:
				k.box(Vector3(-0.014, 0.003, i * 0.022 - 0.014), Vector3(0.132, 0.002, 0.006), OAK)
		"ledger":
			k.box(Vector3(0, 0.021, 0), Vector3(0.62, 0.042, 0.39), Color("#612b24"), Kit.CLOTH)
			for s in [-1.0, 1.0]:
				k.box(Vector3(s * 0.146, 0.05, 0), Vector3(0.278, 0.055, 0.364), PAPER, Kit.CLOTH)
				for i in 10:
					k.box(Vector3(s * 0.15, 0.079, i * 0.031 - 0.132), Vector3(0.161 + sin(i) * 0.059, 0.002, 0.006), OAK)
		"bag", "sack":
			var sack := kind == "sack"
			var width := 0.248 if sack else 0.154
			var dye := CHINA if sack else Color("#be8a57")
			k.lathe(Vector3.ZERO, [Vector3(0, width, width * 0.69), Vector3(0.26, width * 1.08, width * 0.73),
				Vector3(0.419, width * 0.66, width * 0.52), Vector3(0.5, width * 0.89, width * 0.68)], 8, dye, Kit.CLOTH)
			k.box(Vector3(0, 0.421, 0), Vector3(width * 1.537, 0.043, width * 1.14), OAK)
		"towel":
			k.box(Vector3(0, 0.027, 0), Vector3(0.335, 0.053, 0.441), CHINA, Kit.CLOTH)
			for i in [0.09, 0.123]:
				k.box(Vector3(i, 0.027, 0), Vector3(0.018, 0.057, 0.446), Color("#ad4136"), Kit.CLOTH)
		"kettle":
			k.oval(Vector3(0, 0.124, 0), Vector3(0.19, 0.149, 0.186), IRON)
			k.oval(Vector3(0, 0.264, 0), Vector3(0.105, 0.034, 0.105), BRASS)
			k.oval(Vector3(0, 0.308, 0), Vector3(0.033, 0.025, 0.033), IRON)
			k.lathe(Vector3(-0.206, 0.187, 0), [Vector3(-0.128, 0.056, 0.056), Vector3(0.118, 0.032, 0.032)],
				8, IRON, Kit.PLAIN, Vector3(0, 0, 0.83))
			for i in 9:
				var a := i * PI / 8
				k.box(Vector3(0.158 * cos(a), 0.223 + 0.193 * sin(a), 0), Vector3(0.026, 0.085, 0.026),
					IRON, Kit.PLAIN, Vector3(0, 0, a))
		_:
			push_error("Missing bakery prop " + kind)
			return Node3D.new()
	return k.build(parent)


static func bread(k: Kit, at: Vector3, kind: String) -> void:
	var size := 0.365 if kind == "roll" else 1.0
	var crust := Color("#512320") if kind == "burnt" else Color("#cd742d")
	if kind == "dough":
		k.oval(at + Vector3.UP * 0.06, Vector3(0.239, 0.112, 0.181), Color("#f4d49f"))
		return
	k.lathe(at, [Vector3(0, 0.19, 0.129) * size, Vector3(0.061, 0.25, 0.19) * size,
		Vector3(0.155, 0.224, 0.164) * size, Vector3(0.214, 0.161, 0.112) * size,
		Vector3(0.235, 0.105, 0.059) * size], 10, crust, Kit.CLOTH)
	for i in range(-1, 2):
		k.oval(at + Vector3(i * 0.112, 0.218 - abs(i) * 0.02, 0.036) * size,
			Vector3(0.034, 0.026, 0.101) * size, crust.lightened(0.39), 5, Vector3(0.33, 0.36, -0.29 * i))
