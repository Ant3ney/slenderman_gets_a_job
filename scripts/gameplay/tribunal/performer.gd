extends Node3D

const Craft := preload("res://scripts/gameplay/tribunal/craft.gd")

enum Role { LION, EGRET, DRUM, HARLEQUIN, DIVER, SIGNAL, SHADE, MANTIS, ORACLE, BINDING, BRUTE, BOAR }

const INK := Color("181722")
const IRON := Color("414350")
const BRASS := Color("bd793b")
const GOLD := Color("f5be61")
const BONE := Color("f2d9ac")
const BLOOD := Color("8f2835")
const TEAL := Color("397a77")
const VIOLET := Color("573862")
const SIDES: Array[int] = [-1, 1]

var role: Role
var trunk: Node3D
var head: Node3D
var jaw: Node3D
var arms: Array[Node3D] = []
var elbows: Array[Node3D] = []
var legs: Array[Node3D] = []
var hands: Array[Node3D] = []
var _iris: StandardMaterial3D
static var _worn_paint: ImageTexture


func _init(part: Role) -> void:
	role = part
	name = Role.keys()[role].to_pascal_case()
	trunk = Craft.joint(self, Vector3(0, 0.87, 0))
	head = Craft.joint(trunk, Vector3(0, 0.875, 0))
	jaw = Craft.joint(head, Vector3(0, 0.085, 0))
	match role:
		Role.LION:
			scale *= 1.31
			_frame(BLOOD, BRASS, 0.375, 0.14)
			_ringmaster()
		Role.EGRET:
			scale *= 1.08
			_frame(TEAL, IRON, 0.255, 0.092)
			_egret()
		Role.DRUM:
			scale *= 1.045
			_frame(VIOLET, BLOOD, 0.34, 0.135)
			_drum_major()
		Role.HARLEQUIN:
			scale *= 0.96
			_frame(VIOLET, TEAL, 0.265, 0.096)
			_jester()
		Role.DIVER, Role.SIGNAL:
			var bulky := role == Role.DIVER
			scale *= 0.94 if bulky else 1.04
			_frame(TEAL if bulky else IRON, BRASS, 0.36 if bulky else 0.25, 0.14 if bulky else 0.084)
			_deep_sea(bulky)
		Role.SHADE:
			scale *= Vector3(0.84, 1.18, 0.84)
			_frame(INK, IRON, 0.21, 0.062)
			_shade()
		Role.MANTIS:
			scale *= Vector3(1.07, 0.78, 1.04)
			_frame(Color("354837"), INK, 0.32, 0.095)
			_mantis()
		Role.ORACLE:
			_frame(BLOOD, INK, 0.24, 0.076)
			_oracle()
		Role.BINDING:
			scale *= Vector3(0.87, 1.06, 0.87)
			_frame(Color("927263"), Color("b7a685"), 0.245, 0.094)
			_bound()
		Role.BRUTE:
			scale *= Vector3(1.16, 1.0, 1.12)
			_frame(Color("804035"), IRON, 0.39, 0.168)
			_brute()
		Role.BOAR:
			scale *= Vector3(1.23, 0.83, 1.16)
			_frame(Color("764138"), Color("49303a"), 0.39, 0.146)
			_boar()
	for joint in [head, jaw, trunk] + arms + elbows + legs + hands:
		Craft.batch(joint)
		if role <= Role.DRUM:
			_weather(joint)


func _weather(joint: Node3D) -> void:
	if not _worn_paint:
		var image := Image.create(64, 64, false, Image.FORMAT_RGB8)
		var random := RandomNumberGenerator.new()
		random.seed = 1557
		for y in 64:
			for x in 64:
				var tone := random.randf_range(0.75, 1.0)
				image.set_pixel(x, y, Color(tone, tone, tone))
		for chip in 118:
			var pos := Vector2i(random.randi_range(0, 63), random.randi_range(0, 63))
			for pixel in random.randi_range(1, 6):
				var shade := random.randf_range(0.362, 0.72)
				image.set_pixelv(pos, Color(shade, shade, shade))
				pos.x = (pos.x + random.randi_range(-1, 1)) & 63
				pos.y = (pos.y + random.randi_range(0, 1)) & 63
		image.generate_mipmaps()
		_worn_paint = ImageTexture.create_from_image(image)
	for part in joint.get_children():
		if part is MeshInstance3D and part.material_override.vertex_color_use_as_albedo:
			part.material_override.albedo_texture = _worn_paint


func _frame(coat: Color, trim: Color, width: float, radius: float) -> void:
	Craft.taper(trunk, Vector3(0, 0.39, 0), width * 0.66, width, 0.65, coat)
	Craft.taper(trunk, Vector3(0, 0.04, 0), width * 0.82, width * 0.7, 0.2, INK)
	Craft.taper(trunk, Vector3(0, 0.14, 0), width * 0.73, width * 0.73, 0.068, trim)
	Craft.taper(trunk, Vector3(0, 0.79, 0), width * 0.42, width * 0.36, 0.27, IRON)
	for side: int in SIDES:
		var leg := Craft.joint(self, Vector3(side * width * 0.54, 0.87, 0))
		legs.append(leg)
		Craft.taper(leg, Vector3(0, -0.21, 0), radius * 0.88, radius * 1.12, 0.41, coat)
		Craft.ball(leg, Vector3(0, -0.43, 0), Vector3.ONE * radius * 1.85, IRON)
		Craft.taper(leg, Vector3(0, -0.61, 0), radius * 0.76, radius * 1.02, 0.28, INK)
		Craft.taper(leg, Vector3(0, -0.5, 0), radius, radius * 1.1, 0.056, trim)
		Craft.ball(leg, Vector3(0, -0.787, 0.065), Vector3(radius * 2.28, 0.166, radius * 3.0), INK)
		var arm := Craft.joint(trunk, Vector3(side * (width + radius * 0.46), 0.635, 0))
		arms.append(arm)
		Craft.ball(arm, Vector3.ZERO, Vector3.ONE * radius * 2.18, IRON)
		Craft.taper(arm, Vector3(0, -0.21, 0), radius * 0.81, radius, 0.29, coat)
		Craft.taper(arm, Vector3(0, -0.315, 0), radius * 0.94, radius * 0.94, 0.042, trim)
		var elbow := Craft.joint(arm, Vector3(0, -0.408, 0))
		elbows.append(elbow)
		Craft.ball(elbow, Vector3.ZERO, Vector3.ONE * radius * 1.56, IRON)
		Craft.taper(elbow, Vector3(0, -0.21, 0), radius * 0.8, radius, 0.28, coat)
		Craft.taper(elbow, Vector3(0, -0.32, 0), radius * 0.92, radius * 0.92, 0.074, trim)
		var hand := Craft.joint(elbow, Vector3(0, -0.354, 0))
		hands.append(hand)
		Craft.ball(hand, Vector3(0, -0.084, 0), Vector3(1.64, 1.95, 1.58) * radius, trim)
		if role in [Role.LION, Role.HARLEQUIN, Role.SHADE, Role.BINDING]:
			for finger in range(-1, 2):
				var x := radius * 0.54 * finger
				var claw := Vector3(x, -0.19 - radius * 0.83, 0.027)
				Craft.rod(hand, Vector3(x, -0.117, 0), claw, radius * 0.205, BONE, 5)
				Craft.rod(hand, claw, claw + Vector3(-side * 0.03, -0.045, 0.05), radius * 0.16, BRASS, 5)
			Craft.rod(hand, Vector3.ZERO, Vector3(-side * radius, -0.156, 0.085), radius * 0.34, BONE, 6)


func _lamp(at: Vector3, size: Vector3, color: Color) -> void:
	var lamp := Craft.ball(head, at, size, color, 0.92)
	if role <= Role.DRUM:
		if _iris == null:
			_iris = Craft.material(color, 1.0).duplicate()
		lamp.material_override = _iris
		power(0.0)


func power(amount: float) -> void:
	_iris.albedo_color = INK.lerp(GOLD, amount)
	_iris.emission_energy_multiplier = amount * 1.55


func _ringmaster() -> void:
	var bronze := Color("86502f")
	var copper := Color("d79047")
	var verdigris := Color("538076")
	Craft.taper(trunk, Vector3(0, 0.0, -0.025), 0.385, 0.25, 0.34, BLOOD)
	Craft.ball(trunk, Vector3(0, 0.491, 0.144), Vector3(0.31, 0.529, 0.424), INK)
	for side: int in SIDES:
		var index := 0 if side < 0 else 1
		var lapel := Craft.box(trunk, Vector3(side * 0.13, 0.534, 0.307), Vector3(0.094, 0.395, 0.069), BRASS)
		lapel.rotation.z = -side * 0.415
		var mantle := Craft.box(trunk, Vector3(side * 0.155, 0.167, -0.245), Vector3(0.32, 1.275, 0.094), Color("682034"))
		mantle.rotation = Vector3(0.24, side * 0.18, side * 0.133)
		for row in range(3):
			var y := 0.249 + 0.086 * row
			Craft.ball(trunk, Vector3(side * 0.155, y, 0.251 + 0.025 * row), Vector3.ONE * 0.056, GOLD)
		Craft.taper(arms[index], Vector3(0, 0.032, 0), 0.202, 0.145, 0.13, BRASS)
		Craft.taper(arms[index], Vector3(0, -0.028, 0), 0.208, 0.208, 0.038, GOLD)
		for tassel in range(5):
			var angle := (tassel - 2) * 0.54
			Craft.taper(arms[index], Vector3(side * sin(angle) * 0.178, -0.08, cos(angle) * 0.178), 0.025, 0.031, 0.117, copper, 5)
		Craft.ball(legs[index], Vector3(0, -0.423, 0.108), Vector3(0.187, 0.208, 0.079), BRASS)
	Craft.ball(trunk, Vector3(0, 0.688, 0.364), Vector3(0.123, 0.154, 0.067), verdigris)
	# A cracked sunburst mane with one blade broken away to its copper mounting.
	Craft.ball(head, Vector3(0, 0.255, -0.078), Vector3(0.96, 0.959, 0.456), bronze)
	for ray in range(13):
		var angle := ray * TAU / 13.0
		var direction := Vector3(sin(angle), cos(angle), 0)
		var chipped := ray == 2
		var length := 0.19 if chipped else 0.39 + 0.036 * (ray % 3)
		var pos := Vector3(0, 0.25, -0.04) + direction * (0.314 + length * 0.42)
		var blade := Craft.taper(head, pos, 0.176, 0.039, length, bronze if ray % 2 else BRASS, 5)
		blade.rotation.z = -angle
		var bevel := Craft.taper(head, pos + Vector3(0, 0, 0.074), 0.127, 0.006, length, verdigris if chipped else copper, 5)
		bevel.rotation.z = -angle
		Craft.ball(head, Vector3(0, 0.24, 0.103) + direction * 0.456, Vector3.ONE * 0.061, IRON)
	Craft.ball(head, Vector3(0, 0.302, 0.045), Vector3(0.782, 0.77, 0.664), copper)
	Craft.ball(head, Vector3(0, 0.224, 0.119), Vector3(0.792, 0.534, 0.61), bronze)
	for side: int in SIDES:
		var eye_x := side * 0.164
		Craft.ball(head, Vector3(eye_x, 0.285, 0.367), Vector3(0.273, 0.231, 0.154), INK)
		_lamp(Vector3(eye_x, 0.285, 0.438), Vector3(0.105, 0.118, 0.056), GOLD)
		Craft.box(head, Vector3(eye_x, 0.285, 0.467), Vector3(0.021, 0.087, 0.014), INK)
		var brow := Craft.box(head, Vector3(eye_x, 0.408, 0.402), Vector3(0.347, 0.099, 0.143), BRASS)
		brow.rotation = Vector3(-0.13, side * 0.22, side * 0.328)
		Craft.ball(head, Vector3(side * 0.128, 0.127, 0.419), Vector3(0.325, 0.197, 0.267), BONE)
		for dot in range(3):
			Craft.ball(head, Vector3(side * (0.116 + dot * 0.043), 0.128 + 0.03 * (dot % 2), 0.542 - dot * 0.003), Vector3.ONE * 0.022, bronze)
		var fang_length := 0.158 if side > 0 else 0.103
		Craft.taper(head, Vector3(side * 0.17, 0.062 - fang_length / 2, 0.462), 0.009, 0.046, fang_length, BONE, 5)
		Craft.ball(head, Vector3(side * 0.335, 0.112, 0.205), Vector3(0.141, 0.151, 0.115), IRON)
		Craft.ball(head, Vector3(side * 0.345, 0.112, 0.253), Vector3.ONE * 0.068, verdigris)
	Craft.ball(head, Vector3(0, 0.194, 0.509), Vector3(0.215, 0.146, 0.131), INK)
	Craft.ball(head, Vector3(0, 0.486, 0.336), Vector3(0.105, 0.165, 0.066), verdigris)
	Craft.ball(head, Vector3(0, 0.009, 0.202), Vector3(0.505, 0.255, 0.408), INK)
	Craft.ball(jaw, Vector3(0, -0.162, 0.26), Vector3(0.51, 0.19, 0.412), bronze)
	Craft.ball(jaw, Vector3(0, -0.184, 0.399), Vector3(0.296, 0.169, 0.182), BONE)
	Craft.taper(jaw, Vector3(0, -0.278, 0.27), 0.038, 0.129, 0.228, BRASS, 5)
	for tooth in range(-2, 3):
		Craft.box(jaw, Vector3(tooth * 0.063, -0.079, 0.404), Vector3(0.055, 0.089, 0.065), BONE)
	for scar in range(3):
		var gash := Craft.box(head, Vector3(-0.168 + scar * 0.027, 0.556 + scar * 0.016, 0.269), Vector3(0.024, 0.116 - scar * 0.018, 0.045), bronze)
		gash.rotation = Vector3(-0.653, 0, -0.4)


func _egret() -> void:
	var china := Color("b1d2c3")
	Craft.ball(head, Vector3(0, 0.185, 0), Vector3(0.535, 0.637, 0.538), china)
	for side: int in SIDES:
		Craft.ball(head, Vector3(side * 0.137, 0.224, 0.204), Vector3(0.173, 0.227, 0.141), INK)
		_lamp(Vector3(side * 0.137, 0.228, 0.267), Vector3(0.083, 0.111, 0.046), GOLD)
		for quill in range(3):
			var arm := arms[0 if side < 0 else 1]
			var feather := Craft.taper(arm, Vector3(side * (0.063 + 0.049 * quill), -0.294, 0.061 - 0.068 * quill), 0.01, 0.078, 0.735 - quill * 0.088, china if quill == 1 else TEAL, 5)
			feather.rotation.z = side * (0.087 + quill * 0.189)
	for feather in range(-1, 2):
		var crest := Craft.taper(head, Vector3(0.09 * feather, 0.556, -0.169), 0.094, 0.008, 0.513, BLOOD if feather == 0 else TEAL, 5)
		crest.rotation = Vector3(-0.81, 0, feather * 0.41)
	Craft.taper(head, Vector3(0, 0.102, 0.387), 0.158, 0.008, 0.491, GOLD, 5).rotation.x = 1.65
	Craft.taper(jaw, Vector3(0, -0.059, 0.383), 0.107, 0.005, 0.443, BRASS, 5).rotation.x = 1.71
	Craft.taper(trunk, Vector3(0, 0, 0), 0.405, 0.163, 0.39, TEAL)
	Craft.taper(trunk, Vector3(0, -0.172, 0), 0.416, 0.394, 0.042, GOLD)
	Craft.ball(trunk, Vector3(0, 0.558, 0.186), Vector3(0.341, 0.455, 0.247), china)


func _drum_major() -> void:
	Craft.taper(trunk, Vector3(0, 0.417, 0), 0.363, 0.363, 0.547, BLOOD, 12)
	for height in [0.16, 0.691]:
		Craft.taper(trunk, Vector3(0, height, 0), 0.388, 0.388, 0.079, BRASS, 12)
	for tooth in range(12):
		var angle := tooth * TAU / 12
		var base := Vector3(0.37 * sin(angle), 0.414, 0.37 * cos(angle))
		var rope := Craft.box(trunk, base, Vector3(0.032, 0.506, 0.037), GOLD)
		rope.rotation = Vector3(0, angle, 0.292 if tooth % 2 else -0.292)
	Craft.taper(head, Vector3(0, 0.186, 0), 0.301, 0.318, 0.341, BONE)
	Craft.taper(head, Vector3(0, 0.479, 0), 0.332, 0.391, 0.338, VIOLET)
	Craft.taper(head, Vector3(0, 0.591, 0), 0.388, 0.399, 0.058, BRASS)
	Craft.taper(head, Vector3(0, 0.331, 0.045), 0.367, 0.359, 0.042, INK)
	Craft.ball(head, Vector3(-0.143, 0.677, 0.228), Vector3(0.109, 0.386, 0.151), BLOOD).rotation.z = 0.565
	for side: int in SIDES:
		Craft.box(head, Vector3(side * 0.119, 0.209, 0.271), Vector3(0.13, 0.123, 0.089), INK)
		_lamp(Vector3(side * 0.119, 0.209, 0.318), Vector3(0.072, 0.074, 0.05), GOLD)
		Craft.ball(head, Vector3(side * 0.195, 0.088, 0.207), Vector3.ONE * 0.131, BLOOD)
		Craft.taper(head, Vector3(side * 0.337, 0.152, 0), 0.068, 0.165, 0.193, BRASS).rotation.z = -side * PI / 2
	Craft.box(head, Vector3(0, 0.032, 0.205), Vector3(0.255, 0.157, 0.181), INK)
	Craft.box(jaw, Vector3(0, -0.157, 0.192), Vector3(0.287, 0.116, 0.211), BONE)
	for key in range(-2, 3):
		Craft.box(jaw, Vector3(0.05 * key, -0.093, 0.274), Vector3(0.041, 0.064, 0.038), GOLD)


func _jester() -> void:
	var violet := Color("874774")
	var mint := Color("62b2a7")
	head.position += Vector3(0, 0.074, 0.054)
	jaw.position.z = 0.05
	Craft.ball(head, Vector3(0, 0.229, 0), Vector3(0.744, 0.653, 0.589), BONE)
	Craft.ball(head, Vector3(0, 0.047, 0.13), Vector3(0.654, 0.224, 0.368), INK)
	Craft.ball(jaw, Vector3(0, -0.158, 0.174), Vector3(0.658, 0.251, 0.425), violet)
	Craft.ball(jaw, Vector3(0, -0.104, 0.211), Vector3(0.619, 0.204, 0.343), INK)
	for side: int in SIDES:
		var accent := violet if side < 0 else mint
		var cap := Craft.taper(head, Vector3(side * 0.258, 0.551, -0.044), 0.232, 0.03, 0.595, accent, 7)
		cap.rotation.z = -side * 0.89
		Craft.ball(head, Vector3(side * 0.496, 0.726, -0.044), Vector3.ONE * 0.122, GOLD)
		var socket := Craft.ball(head, Vector3(side * 0.141, 0.252, 0.244), Vector3(0.198, 0.275, 0.112), INK)
		socket.rotation.z = -side * 0.42
		_lamp(Vector3(side * 0.143, 0.228, 0.29), Vector3(0.062, 0.081, 0.039), Color("ffff99"))
		Craft.ball(head, Vector3(side * 0.28, 0.154, 0.189), Vector3(0.118, 0.115, 0.066), accent)
		Craft.taper(arms[0 if side < 0 else 1], Vector3(0, -0.082, 0), 0.159, 0.106, 0.286, accent)
		Craft.taper(elbows[0 if side < 0 else 1], Vector3(0, -0.287, 0), 0.159, 0.075, 0.138, BONE)
	for tooth in range(-5, 6):
		var x := tooth * 0.052
		var arc := x * x
		var height := 0.137 if tooth % 2 else 0.115
		Craft.taper(head, Vector3(x, 0.018 + arc, 0.339 - 0.886 * arc), 0.001, 0.029, height, BONE, 5)
		Craft.taper(jaw, Vector3(x, -0.123 + arc * 0.89, 0.391 - 0.936 * arc), 0.03, 0.001, height, BONE, 5)
	for ruffle in range(12):
		var angle := ruffle * TAU / 12.0
		var piece := Craft.box(trunk, Vector3(0.283 * sin(angle), 0.679, 0.283 * cos(angle)), Vector3(0.144, 0.09, 0.301), GOLD if ruffle % 2 else BONE)
		piece.rotation = Vector3(0.492, angle, 0)
	for button in range(3):
		Craft.box(trunk, Vector3(0, 0.243 + button * 0.14, 0.204 + button * 0.027), Vector3(0.099, 0.099, 0.042), GOLD).rotation.z = PI / 4


func _deep_sea(bulky: bool) -> void:
	var blue := Color("7cfff7")
	if bulky:
		Craft.ball(head, Vector3(0, 0.189, 0), Vector3(0.771, 0.76, 0.724), BRASS)
		Craft.taper(head, Vector3(0, 0.184, 0.298), 0.256, 0.283, 0.189, IRON, 10).rotation.x = PI / 2
		_lamp(Vector3(0, 0.184, 0.391), Vector3(0.37, 0.37, 0.071), blue)
		for bar in range(-1, 2):
			Craft.box(head, Vector3(0.101 * bar, 0.184, 0.432), Vector3(0.029, 0.412, 0.04), IRON)
		for side: int in SIDES:
			Craft.taper(trunk, Vector3(side * 0.233, 0.468, -0.301), 0.138, 0.138, 0.896, BRASS)
			Craft.rod(trunk, Vector3(side * 0.24, 0.912, -0.301), Vector3(side * 0.326, 1.04, 0), 0.064, IRON)
			Craft.taper(arms[0 if side < 0 else 1], Vector3(0, -0.069, 0), 0.189, 0.162, 0.215, BRASS)
	else:
		Craft.box(head, Vector3(0, 0.169, 0), Vector3(0.606, 0.343, 0.442), TEAL)
		Craft.box(head, Vector3(0, 0.176, 0.23), Vector3(0.579, 0.221, 0.101), INK)
		_lamp(Vector3(0, 0.176, 0.282), Vector3(0.398, 0.103, 0.045), blue)
		for side: int in SIDES:
			var tip := Vector3(side * 0.294, 0.624 + side * 0.08, -0.124)
			Craft.rod(head, Vector3(side * 0.183, 0.302, 0), tip, 0.025, BRASS)
			Craft.ball(head, tip, Vector3.ONE * 0.082, BLOOD)
	for slot in range(4):
		Craft.box(trunk, Vector3(0, 0.29 + slot * 0.076, (0.269 if bulky else 0.181) + slot * 0.016), Vector3(0.262, 0.034, 0.079), GOLD)


func _shade() -> void:
	Craft.taper(head, Vector3(0, 0.161, 0), 0.281, 0.062, 0.599, INK, 6)
	Craft.taper(head, Vector3(0, 0.151, 0.156), 0.174, 0.028, 0.463, IRON, 6)
	_lamp(Vector3(0, 0.172, 0.249), Vector3(0.042, 0.225, 0.087), Color("ffe3ce"))
	for arm in arms:
		arm.scale.y = 1.298
	for strip in range(-2, 3):
		var flap := Craft.taper(trunk, Vector3(0.103 * strip, 0.02, -0.105), 0.006, 0.166, 1.267 - 0.142 * (strip % 2), INK if strip % 2 else IRON, 4)
		flap.rotation.z = 0.082 * strip


func _mantis() -> void:
	var jade := Color("6e8d52")
	Craft.ball(head, Vector3(0, 0.159, 0.18), Vector3(0.604, 0.506, 0.751), Color("497358"))
	Craft.ball(jaw, Vector3(0, -0.133, 0.287), Vector3(0.434, 0.139, 0.536), IRON)
	for side: int in SIDES:
		var index := 0 if side < 0 else 1
		_lamp(Vector3(side * 0.183, 0.19, 0.41), Vector3(0.131, 0.187, 0.119), Color("e7f165"))
		Craft.taper(head, Vector3(side * 0.264, 0.378, -0.012), 0.123, 0.009, 0.655, jade, 5).rotation = Vector3(-0.617, 0, -side * 0.54)
		Craft.taper(jaw, Vector3(side * 0.217, -0.06, 0.495), 0.065, 0.002, 0.31, BONE, 5).rotation.z = side * 0.367
		Craft.ball(trunk, Vector3(side * 0.22, 0.44, -0.243), Vector3(0.365, 0.98, 0.478), jade).rotation.z = -side * 0.306
		Craft.taper(hands[index], Vector3(0, -0.21, 0.113), 0.009, 0.097, 0.443, BONE, 4).rotation.x = -0.431
		for tooth in range(3):
			Craft.taper(head, Vector3(side * (0.033 + 0.056 * tooth), -0.006, 0.476 - tooth * 0.026), 0.006, 0.034, 0.107, BONE, 4)


func _oracle() -> void:
	var ruby := Color("d23038")
	Craft.taper(trunk, Vector3(0, -0.261, 0), 0.375, 0.149, 1.045, INK, 10)
	Craft.taper(trunk, Vector3(0, -0.73, 0), 0.371, 0.355, 0.047, BRASS)
	Craft.taper(trunk, Vector3(0, 0.635, 0), 0.175, 0.441, 0.31, INK)
	Craft.ball(head, Vector3(0, 0.203, -0.029), Vector3(0.491, 0.615, 0.431), INK)
	Craft.taper(head, Vector3(0, 0.187, 0.132), 0.064, 0.269, 0.499, ruby, 6)
	for side: int in SIDES:
		var eye := Vector3(side * 0.088, 0.231, 0.298)
		_lamp(eye, Vector3(0.085, 0.044, 0.041), BONE)
		Craft.taper(head, Vector3(side * 0.279, 0.098, 0.075), 0.011, 0.052, 0.314, BRASS, 5)
		for tine in range(2):
			var horn := Craft.taper(head, Vector3(side * (0.182 + 0.107 * tine), 0.483, -0.059), 0.091, 0.004, 0.57 - 0.091 * tine, BRASS, 5)
			horn.rotation.z = -side * (0.269 + 0.477 * tine)
	Craft.box(head, Vector3(0, 0.362, 0.36), Vector3(0.076, 0.076, 0.039), GOLD).rotation.z = PI / 4


func _bound() -> void:
	var canvas := Color("d3b886")
	Craft.ball(head, Vector3(0, 0.178, 0), Vector3(0.473, 0.569, 0.477), INK)
	for band in range(5):
		if band != 3:
			var wrap := Craft.taper(head, Vector3(0, -0.012 + band * 0.099, 0), 0.247, 0.23, 0.121, canvas, 7)
			wrap.rotation.z = 0.145 if band % 2 else -0.151
	_lamp(Vector3(-0.082, 0.279, 0.189), Vector3(0.077, 0.069, 0.069), GOLD)
	arms[0].scale.y = 1.18
	for band in range(3):
		var strip := Craft.taper(trunk, Vector3(0, 0.291 + band * 0.129, 0), 0.233, 0.25, 0.113, canvas, 8)
		strip.rotation.z = 0.44 if band != 1 else -0.317
	Craft.box(trunk, Vector3(0.145, 0, -0.168), Vector3(0.142, 1.181, 0.062), canvas).rotation = Vector3(0.29, 0, 0.253)


func _brute() -> void:
	Craft.taper(head, Vector3(0, 0.149, 0), 0.32, 0.302, 0.479, IRON, 7)
	Craft.taper(head, Vector3(0, 0.417, 0), 0.323, 0.117, 0.136, IRON, 7)
	Craft.box(head, Vector3(0, 0.121, 0.255), Vector3(0.419, 0.187, 0.11), INK)
	for bar in range(-2, 3):
		Craft.box(head, Vector3(bar * 0.091, 0.121, 0.318), Vector3(0.036, 0.212, 0.045), BRASS)
	for side: int in SIDES:
		_lamp(Vector3(side * 0.132, 0.162, 0.307), Vector3(0.041, 0.072, 0.029), GOLD)
		var index := 0 if side < 0 else 1
		Craft.taper(arms[index], Vector3(0, -0.039, 0), 0.24, 0.192, 0.27, IRON, 6)
		Craft.taper(elbows[index], Vector3(0, -0.287, 0), 0.186, 0.193, 0.22, IRON, 6)
		Craft.taper(elbows[index], Vector3(0, -0.217, 0), 0.201, 0.201, 0.044, BRASS, 6)
	Craft.box(trunk, Vector3(0, 0.427, 0.307), Vector3(0.136, 0.854, 0.052), INK).rotation.z = -0.691


func _boar() -> void:
	var hide := Color("754539")
	Craft.ball(head, Vector3(0, 0.135, 0.116), Vector3(0.735, 0.576, 0.669), hide)
	Craft.ball(head, Vector3(0, 0.045, 0.395), Vector3(0.505, 0.289, 0.376), IRON)
	Craft.ball(jaw, Vector3(0, -0.223, 0.325), Vector3(0.591, 0.21, 0.355), hide)
	for side: int in SIDES:
		_lamp(Vector3(side * 0.193, 0.19, 0.361), Vector3(0.107, 0.072, 0.056), GOLD)
		Craft.ball(head, Vector3(side * 0.091, 0.052, 0.567), Vector3(0.089, 0.129, 0.065), INK)
		Craft.taper(head, Vector3(side * 0.296, 0.354, 0.077), 0.141, 0.005, 0.38, hide, 4).rotation.z = -side * 0.746
		Craft.taper(jaw, Vector3(side * 0.296, -0.083, 0.481), 0.082, 0.008, 0.443, BONE, 6).rotation.z = -side * 0.329
		for spine in range(3):
			var spike := Craft.taper(trunk, Vector3(side * (0.365 + 0.061 * spine), 0.842, -0.307 + spine * 0.161), 0.097, 0.007, 0.445 - 0.089 * spine, BONE, 5)
			spike.rotation.z = -side * (0.32 + spine * 0.269)
