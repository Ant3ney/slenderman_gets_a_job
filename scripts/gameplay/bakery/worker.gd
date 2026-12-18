extends "res://scripts/gameplay/passage/baker.gd"

const Goods := preload("res://scripts/gameplay/bakery/goods.gd")
const INK := Color("#26151b")
const DYES := {
	"ruth": Color("#a24239"), "nora": Color("#d3902f"), "june": Color("#a93737"),
	"tomas": Color("#903329"), "ben": Color("#394f39"), "customer": Color("#777293")
}

var head: Node3D
var chest: Node3D
var left: Node3D
var right: Node3D
var apron: Node3D
var mug: Node3D
var cap := Node3D.new()
var seated := 0.0
var _who: String
var _broom: Node3D
var _loaf: Node3D
var _smile: Node3D
var _phase: float
var _working := false
var _action := "rest"


func _init(who: String) -> void:
	_who = who
	_phase = float(who.hash() % 43) * 0.17
	super(who in ["slender", "past"], true)
	head = _head
	chest = _chest
	left = _limbs[0].palm
	right = _limbs[1].palm
	mug = _cup
	head.add_child(cap)
	if who in ["ben", "tomas"]:
		_newsboy()
	hide()


func _build_uniform(_on_shift: bool) -> void:
	if tall:
		super._build_uniform(false)
	else:
		if _who == "tomas":
			_skin = Color("#bd7343")
		elif _who == "ben":
			_skin = Color("#f5bc80")
		var tunic := Kit.new()
		var tint := SHIRT if _who == "eli" else LINEN
		tunic.lathe(Vector3.ZERO, [Vector3(-0.08, 0.24, 0.16), Vector3(0.13, 0.22, 0.15),
			Vector3(0.49, 0.32, 0.16), Vector3(0.56, 0.224, 0.117)], 8, tint, CLOTH)
		tunic.lathe(Vector3(0, 0.55, 0), [Vector3(-0.025, 0.096, 0.09), Vector3(0.14, 0.089, 0.087)], 8, _skin)
		tunic.triangle(Vector3(-0.081, 0.565, 0.14), Vector3(0, 0.422, 0.161),
			Vector3(0.081, 0.565, 0.14), _skin)
		for side in [-1.0, 1.0]:
			tunic.triangle(Vector3(0, 0.456, 0.169), Vector3(side * 0.107, 0.386, 0.174),
				Vector3(side * 0.116, 0.576, 0.129), tint.darkened(0.085), CLOTH)
		_chest = tunic.build(self)
	var cloth := Kit.new()
	var dye: Color = DYES.get(_who, APRON)
	var top := 0.59 * _height
	for side in [-1.0, 1.0]:
		cloth.box(Vector3(side * 0.155, _height * 0.78, 0.15), Vector3(0.052, _height * 0.5, 0.033),
			dye, CLOTH, Vector3(-0.08, 0, -side * 0.125))
		cloth.box(Vector3(side * 0.18, _height, 0), Vector3(0.056, 0.029, 0.31), dye, CLOTH)
		cloth.box(Vector3(side * 0.154, _height * 0.53, -0.139), Vector3(0.053, _height, 0.023),
			dye, CLOTH, Vector3(0, 0, -side * 0.085))
	cloth.quad(Vector3(-0.194, 0, 0.187), Vector3(0.194, 0, 0.187),
		Vector3(0.175, top, 0.194), Vector3(-0.175, top, 0.194), dye, CLOTH)
	cloth.box(Vector3(0, top, 0.19), Vector3(0.354, 0.023, 0.021), dye.lightened(0.06), CLOTH)
	cloth.lathe(Vector3.ZERO, [Vector3(-0.023, 0.275, 0.204), Vector3(0.083, 0.254, 0.19)], 8, dye, CLOTH)
	cloth.box(Vector3(0, 0.045, 0.192), Vector3(0.432, 0.053, 0.015), dye.darkened(0.12), CLOTH)
	apron = cloth.build(_chest)
	var skirt := Kit.new()
	var hem := -0.6 if tall else -0.405
	skirt.quad(Vector3(-0.26, hem, 0), Vector3(0.26, hem, 0), Vector3(0.215, 0.03, 0),
		Vector3(-0.215, 0.03, 0), dye, CLOTH)
	for s in [-1.0, 1.0]:
		skirt.quad(Vector3(s * 0.26, hem, 0), Vector3(s * 0.279, hem, -0.176),
			Vector3(s * 0.244, 0.02, -0.145), Vector3(s * 0.215, 0.03, 0), dye.darkened(0.06), CLOTH)
	skirt.box(Vector3(0, hem + 0.018, 0), Vector3(0.515, 0.023, 0.009), dye.darkened(0.09), CLOTH)
	_skirt = skirt.build(self)
	apron.visibility_changed.connect(func(): _skirt.visible = apron.visible)


func _build_limbs(side: int) -> Limb:
	var limb := super._build_limbs(side)
	limb.fingers.free()
	var fingers := Kit.new()
	for i in 4:
		var offset := i - 1.5
		var length := (0.108 if tall else 0.087) - absf(offset - 0.28) * 0.016
		var slant := Vector3(-0.116 * offset, 0, -side * 0.049)
		fingers.box(Vector3(0, -length * 0.5, offset * 0.035), Vector3(0.041, length, 0.028), _skin, Kit.PLAIN, slant)
		fingers.box(Vector3(-side * 0.008, -length, offset * 0.04), Vector3(0.036, 0.025, 0.026),
			_skin, Kit.PLAIN, slant + Vector3(0, 0, -side * 0.2))
	limb.fingers = fingers.build(limb.palm, Vector3(0, -0.103, 0))
	if not tall and _who != "eli":
		limb.sleeve.free()
		var sleeve := Kit.new()
		sleeve.lathe(Vector3.ZERO, [Vector3(-0.275, 0.091, 0.1), Vector3(-0.19, 0.12, 0.115),
			Vector3(-0.01, 0.121, 0.12), Vector3(0.063, 0.07, 0.088)], 7, LINEN, CLOTH)
		sleeve.box(Vector3(0, -0.269, 0), Vector3(0.202, 0.084, 0.209), Color("#decaaf"), CLOTH)
		limb.sleeve = sleeve.build(self)
	return limb


func _build_head() -> void:
	if tall or _who == "eli":
		super._build_head()
		if not tall:
			_expression()
		return
	var face := Kit.new()
	var eyes := Kit.new()
	var hair := Color("#402524")
	match _who:
		"june": hair = Color("#26191c")
		"nora": hair = Color("#c9bcb7")
		"ben": hair = Color("#dead5e")
		"tomas": hair = Color("#311b19")
	face.lathe(Vector3(0, 0.21, 0.009), [Vector3(-0.188, 0.128, 0.132),
		Vector3(-0.14, 0.191, 0.179), Vector3(0.084, 0.216, 0.201),
		Vector3(0.171, 0.168, 0.149)], 8, _skin)
	face.oval(Vector3(0, 0.293, -0.046), Vector3(0.255, 0.205, 0.231), hair)
	for side in [-1.0, 1.0]:
		face.oval(Vector3(side * 0.204, 0.174, 0), Vector3(0.044, 0.066, 0.045), _skin, 6)
		face.box(Vector3(side * 0.19, 0.261, 0.091), Vector3(0.048, 0.14, 0.085), hair)
		face.box(Vector3(side * 0.08, 0.256, 0.197), Vector3(0.067, 0.015, 0.016),
			hair.darkened(0.22), Kit.PLAIN, Vector3(0, 0, -side * 0.13))
		eyes.box(Vector3(side * 0.079, 0, 0), Vector3(0.028, 0.076, 0.017), INK)
	match _who:
		"ruth", "customer":
			face.oval(Vector3(-0.03, 0.415, -0.193), Vector3(0.148, 0.156, 0.15), hair.lightened(0.055))
			face.oval(Vector3(-0.068, 0.339, 0.145), Vector3(0.21, 0.089, 0.113), hair.lightened(0.035),
				7, Vector3(0, 0, 0.39))
			face.oval(Vector3(0.125, 0.336, 0.133), Vector3(0.143, 0.1, 0.09), hair, 7, Vector3(0, 0, -0.63))
		"nora", "june":
			for s in [-1.0, 1.0]:
				face.box(Vector3(s * 0.221, 0.21, -0.006), Vector3(0.065, 0.315, 0.301),
					hair, Kit.PLAIN, Vector3(0, 0, s * 0.07))
				face.oval(Vector3(s * 0.126, 0.336, 0.125), Vector3(0.158, 0.106, 0.108),
					hair, 7, Vector3(0, 0, -s * 0.35))
			if _who == "june":
				face.oval(Vector3(0, 0.296, 0.03), Vector3(0.277, 0.222, 0.061), Color("#bc3426"))
			else:
				for x in [-0.157, -0.015, 0.015, 0.157]:
					face.box(Vector3(x, 0.191, 0.223), Vector3(0.017, 0.132, 0.017), INK)
				for y in [0.135, 0.251]:
					face.box(Vector3(0, y, 0.223), Vector3(0.331, 0.017, 0.017), INK)
				for s in [-1.0, 1.0]:
					face.box(Vector3(s * 0.196, 0.216, 0.15), Vector3(0.02, 0.017, 0.166),
						INK, Kit.PLAIN, Vector3(0, -s * 0.41, 0))
		"tomas":
			for i in 16:
				var a := i * TAU / 16
				var p := Vector3(0.215 * sin(a), 0.258 + 0.101 * cos(a), 0.178 * cos(a) - 0.04)
				face.oval(p, Vector3(0.082, 0.095, 0.097), hair.lightened((i % 3) * 0.028), 6)
			for s in [-1.0, 1.0]:
				face.oval(Vector3(s * 0.059, 0.119, 0.2), Vector3(0.069, 0.021, 0.032), hair, 6,
					Vector3(0, 0, -s * 0.13))
				face.box(Vector3(s * 0.126, 0.133, 0.187), Vector3(0.019, 0.066, 0.029),
					hair, Kit.PLAIN, Vector3(0, 0, -s * 0.62))
		"ben":
			for i in 5:
				face.oval(Vector3(-0.175 + i * 0.084, 0.331 + sin(i) * 0.028, 0.137),
					Vector3(0.11, 0.086, 0.086), hair.lightened(i * 0.024), 5, Vector3(0, 0, -0.49))
			var beard := hair.darkened(0.21)
			for s in [-1.0, 1.0]:
				face.box(Vector3(s * 0.124, 0.086, 0.141), Vector3(0.073, 0.107, 0.1),
					beard, Kit.PLAIN, Vector3(0, s * 0.63, -s * 0.377))
			face.oval(Vector3(0, 0.031, 0.083), Vector3(0.157, 0.059, 0.118), beard)
	_head = face.build(_chest, Vector3(0, _height + 0.041, 0))
	_eyes = eyes.build(_head, Vector3(0, 0.19, 0.187))
	_expression()


func _expression() -> void:
	if _mouth:
		_mouth.free()
	var lips := Kit.new()
	lips.box(Vector3.ZERO, Vector3(0.073, 0.011, 0.012), Color("#521d1d"))
	lips.box(Vector3(0, -0.0028, 0.006), Vector3(0.049, 0.003, 0.002), Color("#bf5750"))
	_mouth = lips.build(_head, Vector3(0, 0.082 if _who == "tomas" else 0.098, 0.186))
	var smile := Kit.new()
	for s in [-1.0, 1.0]:
		smile.box(Vector3(s * 0.046, 0.006, 0), Vector3(0.031, 0.01, 0.009), INK,
			Kit.PLAIN, Vector3(0, 0, s * 0.56))
	_smile = smile.build(_head, _mouth.position)


func _newsboy() -> void:
	var cloth := Kit.new()
	var dye := Color("#515334") if _who == "ben" else Color("#443b41")
	cloth.lathe(Vector3(0, 0.362, 0), [Vector3(-0.035, 0.247, 0.223), Vector3(0.045, 0.313, 0.289),
		Vector3(0.143, 0.211, 0.213), Vector3(0.179, 0.06, 0.07)], 10, dye, CLOTH, Vector3(-0.08, 0, -0.112))
	cloth.oval(Vector3(0, 0.332, 0.189), Vector3(0.238, 0.024, 0.136), dye.darkened(0.12), 10,
		Vector3(0.14, 0, -0.102))
	cloth.oval(Vector3(0, 0.543, 0), Vector3(0.042, 0.017, 0.04), dye.lightened(0.06))
	cloth.build(cap)


func act(at: Vector3, action: String, t: float, yaw: float, turn: float, nod: float, mouth: float, strength: float) -> void:
	show()
	apron.visible = _who not in ["past", "customer"]
	cap.show()
	if _loaf:
		_loaf.hide()
	if _broom:
		_broom.hide()
	_action = action
	var cycle := (t + _phase) * 5.5
	if action in ["knead", "roll", "fold"]:
		cycle = t * TAU / 1.2 + PI * 0.5
	var pulse := (0.5 - 0.5 * cos(cycle)) * strength
	var lean := 0.0
	var stride := Vector2.ZERO
	_working = action in ["knead", "roll", "fold", "weigh", "stir", "pack", "flour", "check"]
	if _working:
		lean = (17.0 if tall else 7.0) + pulse * 9.0
		nod += 12.0 - pulse * 4.0
	match action:
		"walk":
			stride = Vector2(sin(t * 7), cos(t * 7)) * strength
			lean = strength * 4.0
		"sit": seated = 1.0
		"bow": lean = strength * 34.0
		"listen": lean = 6.0 * strength
		"laugh":
			lean = -pulse * 9.0
			nod -= 11.0 * strength
		"surprise", "catch": lean = -6.0 * strength
		"talk", "count", "point": nod += 3.0 * sin(cycle) * strength
	mug.visible = action in ["cup", "drink", "toast", "sit"]
	var sip := clampf(strength, 0, 1) if action == "drink" else 0.0
	pose(at, yaw, seated, lean, turn, nod, Vector3.ZERO, float(mug.visible), stride, t + _phase, false, sip)
	if not tall:
		_mouth.scale.y = 1.0 + 6.3 * mouth
		_mouth.scale.x = 1.0 + 0.42 * mouth
		_smile.visible = mouth < 0.24 and action not in ["surprise", "catch", "check"]
	var h := chest.position.y + (0.387 if tall else 0.221)
	var grip := Vector3(0.22, h, 0.44)
	var a := Vector3(-0.31, h - 0.21, 0.24)
	var b := Vector3(0.31, h - 0.21, 0.24)
	match action:
		"knead", "roll", "fold", "pack":
			var spread := 0.112 + (0.1 if action == "roll" else 0.0)
			var push := 0.46 + 0.194 * pulse
			var lift := 1.124 - 0.083 * pulse
			if action == "fold":
				lift += 0.095 * (1.0 - pulse)
				spread += 0.078 * pulse
			if action == "pack":
				spread += 0.13 * pulse
				push += 0.091 * sin(cycle)
			a = Vector3(-spread, lift, push)
			b = Vector3(spread, lift, push + sin(cycle) * 0.026)
		"tray", "hold", "lift", "carry":
			var y := (1.39 if tall else 1.02) + (0.33 * strength if action == "lift" else 0.0)
			var width := 0.443 if action in ["tray", "lift"] else 0.208
			a = Vector3(-width, y, 0.49)
			b = Vector3(width, y, 0.49)
			if action == "carry":
				if not _loaf:
					_loaf = Goods.make(self, "loaf")
				_loaf.position = Vector3(0, y - 0.037, 0.49)
				_loaf.show()
		"weigh", "check", "flour":
			a = Vector3(-0.174, 1.034, 0.428)
			b = Vector3(0.193 + 0.137 * cos(cycle), 1.12 + 0.241 * pulse, 0.521)
		"stir", "pour":
			a = Vector3(-0.223, 1.106, 0.451)
			b = Vector3(0.11 * sin(cycle), 1.24 + 0.047 * pulse, 0.474 + 0.128 * cos(cycle))
			if action == "pour":
				b += Vector3(0.186, 0.135 * pulse, 0)
		"wave", "salute":
			b = Vector3(0.505 + 0.098 * sin(cycle), h + 0.48, 0.281)
			if action == "salute":
				b = chest.transform * Vector3(0.205, _height + 0.333, 0.233)
		"talk", "count", "point", "present", "reach":
			var reach := 0.29 if action in ["point", "reach"] else 0.0
			b = Vector3(0.35, h + 0.17 * pulse, 0.38 + reach)
			if action == "present":
				a = Vector3(-0.41, h + 0.066 * pulse, 0.43)
			if action == "count":
				b.x -= pulse * 0.328
		"laugh", "heart", "listen", "bow":
			b = chest.transform * Vector3(-0.063, _height * 0.58, 0.245)
			if action == "listen":
				b = Vector3(0.08, h, 0.343)
			a = b + Vector3(-0.09, -0.124, 0.023)
		"cheer", "surprise", "catch":
			var stretch := (1.01 if tall else 0.698) * strength
			grip.x += (0.728 if tall else 0.43) + 0.098 * sin(cycle * 0.551)
			grip.y += stretch + 0.116 * pulse
			grip.z = 0.165 + 0.068 * cos(cycle)
			if action == "catch":
				grip = Vector3(0.15 + 0.07 * pulse, h + 0.25 * strength, 0.56)
			if action == "surprise":
				grip = Vector3(0.372, h + 0.28 + 0.087 * pulse, 0.332)
			a = grip * Vector3(-1, 1, 1)
			b = grip
		"toast", "cup", "drink", "sit":
			if action == "toast":
				mug.position += Vector3(0, 0.3, 0.112) * strength
			a = mug.position + Vector3(-0.103 if tall else -0.136, -0.02, -0.01)
			b = mug.position + Vector3(0.136 if tall else 0.103, -0.02, -0.01)
		"sweep":
			if not _broom:
				_broom = Goods.make(self, "broom")
			_broom.show()
			_broom.position = Vector3(0.422 * sin(cycle * 0.57), 0.013, 0.583)
			_broom.rotation = Vector3(-0.18, 0, 0.29 * sin(cycle * 0.57) - 0.195)
			a = _broom.transform * Vector3(0, h * 0.71, 0)
			b = _broom.transform * Vector3(0, h * 0.994, 0)
		_:
			return
	hands(a, b)


func hands(a: Vector3, b: Vector3) -> void:
	for i in 2:
		var s := float(i * 2 - 1)
		var limb := _limbs[i]
		var target := a if i == 0 else b
		var start := chest.transform * Vector3(s * (0.314 if tall else 0.284), _height - 0.06, 0)
		var direction := Vector3(-s * 0.192, -0.203, 1).normalized()
		var normal := Vector3.RIGHT
		var curl := 0.48
		if _working:
			normal = s * Vector3.UP
			curl = 0.146
		elif _action in ["tray", "lift", "present", "carry"]:
			normal = s * Vector3.DOWN
			direction.y = 0.107
			curl = 0.22
		elif _action == "cheer" or (_action in ["wave", "surprise"] and target.y > start.y):
			normal = -s * Vector3.BACK
			direction = Vector3(s * 0.41, 0.903, 0.16).normalized()
			curl = 0.062
		elif _action in ["cup", "drink", "sit", "toast", "sweep"]:
			curl = 1.2
		var wrist := target - 0.067 * direction
		var pole := Vector3(s * 0.75, -0.81, -0.59)
		_bend(limb.sleeve, limb.cuff, start, wrist, pole, 0.512 if tall else 0.317)
		limb.palm.position = wrist
		var y := -direction.normalized()
		var x := normal.slide(y).normalized()
		limb.palm.basis = Basis(x, y, x.cross(y))
		limb.fingers.rotation.z = -s * curl
