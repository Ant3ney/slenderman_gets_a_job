extends Node3D

const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Neighbors := preload("res://scripts/gameplay/courtroom/neighbors.gd")
const FACES := ["#d69264", "#b57253", "#efbf8e", "#8d4f38", "#f1b986"]
const HAIR := ["#4a2723", "#321c24", "#b9a69b", "#2c1b22", "#945327", "#bc8232"]
const SHIRTS := ["#bb8454", "#51817e", "#935446", "#774534", "#65809a", "#51475b", "#8f674a", "#ced0ad"]

var slender := Worker.new("slender")
var eli := Worker.new("eli")
var ruth := Worker.new("ruth")
var clerk := Worker.new("customer")
var bailiff: Worker
var counsel: Array[Worker] = []
var seats: Array[Node3D] = []
var faces: Array[Node3D] = []
var pen: Node3D


func build() -> void:
	var neighbors := Neighbors.new()
	bailiff = neighbors.officers[0]
	neighbors.remove_child(bailiff)
	for baker: Worker in [slender, eli, ruth, clerk, bailiff]:
		add_child(baker)
	neighbors._clothes(ruth, Color("#773831"), 2)
	neighbors._clothes(clerk, Color("#474352"), 2)
	for i in 2:
		var lawyer := Worker.new("resident" if i == 0 else "june")
		add_child(lawyer)
		neighbors._clothes(lawyer, Color("#394258") if i == 0 else Color("#634d4c"), 2)
		counsel.append(lawyer)
	neighbors.free()
	var quill := Kit.new()
	quill.rod(Vector3.ZERO, Vector3(-0.051, 0.17, -0.083), 0.012, Color("#241d23"))
	pen = quill.build(self)
	for side: int in [-1, 1]:
		for limb in slender._limbs:
			var flour := Kit.new()
			for i in 11:
				var speck := Vector3(side * 0.087 * sin(i * 0.74), -0.441 + 0.11 * cos(i * 0.86), 0.071 * cos(i * 0.74))
				flour.box(speck, Vector3.ONE * (0.013 + 0.002 * (i % 5)), Color("#e2d6c4"))
			flour.build(limb.cuff)
		for row in 4:
			for col in 5:
				if row == 0 and col < 2:
					continue
				_spectator(row, col, side)


func _spectator(row: int, col: int, side: int) -> void:
	var i := seats.size()
	var skin := Color(FACES[(i * 3 + row) % FACES.size()])
	var hair := Color(HAIR[(i * 5 + col * 2) % HAIR.size()])
	var coat := Color(SHIRTS[(i * 7 + row * 3) % SHIRTS.size()])
	var figure := Kit.new()
	figure.lathe(Vector3.ZERO, [Vector3(-0.19, 0.272, 0.184), Vector3(0.16, 0.239, 0.14),
		Vector3(0.459, 0.339, 0.166), Vector3(0.54, 0.187, 0.128)], 7, coat, Kit.CLOTH)
	figure.rod(Vector3.UP * 0.5, Vector3.UP * 0.657, 0.098, skin)
	figure.triangle(Vector3(0, 0.256, 0.162), Vector3(-0.093, 0.552, 0.131),
		Vector3(0.093, 0.552, 0.131), Worker.LINEN, Kit.CLOTH)
	var head := Kit.new()
	head.oval(Vector3(0, 0.205, 0), Vector3(0.211, 0.239, 0.21), skin, 7)
	head.oval(Vector3(0, 0.272, -0.076), Vector3(0.233, 0.206, 0.216), hair, 7)
	head.box(Vector3(0, 0.087, 0.175), Vector3(0.061, 0.012, 0.021), Worker.INK)
	if i % 3 == 1:
		head.oval(Vector3(0, 0.261, -0.246), Vector3(0.171, 0.163, 0.166), hair, 6)
	elif i % 5 == 1:
		var felt := coat.darkened(0.29)
		head.oval(Vector3(0, 0.372, 0), Vector3(0.341, 0.035, 0.362), felt, 8)
		head.rod(Vector3.UP * 0.367, Vector3.UP * 0.532, 0.251, felt, 0.193, Kit.CLOTH)
	else:
		head.oval(Vector3(-0.04, 0.346, 0.12), Vector3(0.205, 0.103, 0.101),
			hair, 6, Vector3(0, 0, -0.319))
	for s: int in [-1, 1]:
		var elbow := Vector3(s * 0.316, 0.157, 0.087)
		var hand := Vector3(s * 0.121, 0.109, 0.372)
		figure.rod(Vector3(s * 0.251, 0.445, 0), elbow, 0.11, coat, 0.092, Kit.CLOTH)
		figure.rod(elbow, hand, 0.103, coat, 0.068, Kit.CLOTH)
		figure.oval(hand, Vector3(0.089, 0.079, 0.115), skin, 5)
		figure.box(Vector3(s * 0.125, -0.29, 0.114), Vector3(0.186, 0.457, 0.235), Worker.SUIT)
		head.box(Vector3(s * 0.073, 0.206, 0.19), Vector3(0.028, 0.063, 0.025), Worker.INK)
		head.box(Vector3(s * 0.162, 0.282, 0.103), Vector3(0.089, 0.123, 0.084), hair)
	var torso := figure.build(self, Vector3(side * (1.981 + col * 0.892), 0.578, 6.7 + row * 1.48))
	torso.scale = Vector3(0.897 + 0.133 * sin(i * 0.59), 0.951 + 0.107 * cos(i * 3.83), 0.94)
	seats.append(torso)
	faces.append(head.build(torso, Vector3.UP * 0.573))


func play(c: Dictionary) -> void:
	var q: float = c.line + c.phase
	var seated := 1.0
	if c.act == "P08":
		seated = 1 - smoothstep(0.09, 0.38, q) + smoothstep(3.54, 3.99, q)
	var groove := 0.0
	if c.act in ["J1", "J2"]:
		groove = q - 0.45 if c.act == "J1" else q + 0.21
		if c.act == "J1":
			groove *= 1 - 0.86 * (smoothstep(6.77, 7, q) - smoothstep(8.24, 8.91, q))
	elif c.act == "B":
		groove = 9 + 5 * smoothstep(6.82, 7.26, q)
	var charge := 0.0
	if c.act == "M":
		charge = smoothstep(9.98, 10.61, q)
	elif c.act == "J1":
		charge = smoothstep(10.93, 11.38, q) - smoothstep(12.09, 12.67, q)
	elif c.act == "J2":
		charge = 1 - smoothstep(7.87, 8.66, q)
	elif c.act in ["F", "O"]:
		charge = 1
	var rear := 1.0 if c.act in ["F", "O"] else 0.0
	if c.act == "M":
		rear = 1 - smoothstep(1.19, 1.91, q)
	var startle := 1.0 - smoothstep(0, 1.7, c.act_time) if c.act in ["F", "M"] else 0.0
	var soft := 0.47 if c.motion else 1.0
	for i in seats.size():
		var actor := seats[i]
		var row := (actor.position.z - 6.7) / 1.48
		var offset := 1.31 + row * 2.31 + fmod(3.14 * i, 2.5)
		var nod := smoothstep(offset, offset + 3.2, groove)
		var weight := soft * (0.36 + 0.64 * absf(sin(3.71 * i)))
		var rock := smoothstep(offset + 2.13, 15.91, groove) * weight
		var wave: float = PI * c.beat - 0.16 * row + 0.18 * sin(i * 1.72)
		var side := signf(actor.position.x)
		actor.position.y = 0.578 + 0.296 * (1 - seated) + rock * 0.052 * sin(wave * 2)
		actor.rotation = Vector3(0.026 - startle * 0.31, PI + side * (0.18 + 0.61 * rear), rock * 0.21 * sin(wave))
		var look := side * rear * 0.74 + (charge * 0.31 + 0.19 * side)
		faces[i].rotation = Vector3(-0.062 + nod * weight * 0.16 * cos(wave * 2), look, -0.081 * sin(wave) * rock)
	var sway := soft * smoothstep(5.0, 16, groove) * sin(PI * c.beat)
	_family(c, seated, charge, rear, sway)
	_officials(c, seated, sway, startle)


func _family(c: Dictionary, seated: float, charge: float, rear: float, sway: float) -> void:
	var reaction := 0.0
	if c.act == "F":
		reaction = 1 - smoothstep(0.1, 1.81, c.act_time)
		if c.line == 2 and c.part == 5:
			reaction += 0.56 * sin(c.phase * PI)
	elif c.act == "M" and c.line == 10:
		reaction = 0.57 * sin(PI * c.phase)
	var turn := -41 * rear - 8 * charge
	if c.act == "P08" and c.line == 6:
		turn = 0
	slender.seated = seated - reaction * 0.37
	slender.act(Vector3(-2.44, 0, 4.35), "rest", c.time, 162 - 44 * rear, turn,
		13.2 - 17 * charge - 2.3 * sway, 0, 0)
	slender.chest.rotation.x = 0.11 + 0.09 * (1 - charge)
	if seated > 0.87:
		slender.hands(Vector3(-0.31, 0.907 + 0.053 * reaction, 0.61),
			Vector3(0.28 - 0.15 * reaction, 0.915 + 0.048 * reaction, 0.666))
	slender.apron.hide()
	eli.seated = seated
	eli.act(Vector3(-2.12, 0, 6.69), "rest", c.time, 161, -12 - 38 * rear, -3 - 7 * charge, 0, 0)
	ruth.seated = seated
	ruth.act(Vector3(-2.99, 0, 6.68), "rest", c.time, 162, -15 - 23 * rear, 8 * charge, 0, 0)
	for person: Worker in [eli, ruth]:
		person._smile.visible = c.act == "B" or c.act == "J2" and c.line > 8
		person.apron.hide()
		person.chest.rotation.z = 0.041 * sway


func _officials(c: Dictionary, seated: float, sway: float, startle: float) -> void:
	for i in counsel.size():
		var lawyer := counsel[i]
		lawyer.seated = seated
		lawyer.act(Vector3(4.19 * (2 * i - 1), 0, 4.34), "rest", c.time + i, 152 + 56 * i, 0, 0, 0, 0)
		lawyer.apron.hide()
		lawyer._smile.hide()
		lawyer.chest.rotation.z = 0.07 * sway
	clerk.seated = seated
	clerk.act(Vector3(-4.12, 0, -0.16), "rest", c.time, 0, 21, 15 * seated,
		c.jaw if c.role == "Clerk" else 0.0, 0)
	clerk.chest.rotation.z = 0.073 * sway
	clerk.apron.hide()
	clerk._smile.hide()
	pen.position = Vector3(-4.13 + 0.103 * sin(8.3 * c.time), 0.889 + absf(sway) * 0.061, 0.326)
	clerk.hands(clerk.to_local(pen.position) + Vector3(-0.043, 0.081, -0.079), Vector3(0.211, 0.91, 0.52))
	bailiff.act(Vector3(5.32 - 0.163 * startle, 0, 2.21), "rest", c.time, -61, 0, 0,
		c.jaw if c.role == "Bailiff" else 0.0, 0)
	bailiff.apron.hide()
	bailiff._smile.hide()
	bailiff.chest.rotation.z = 0.101 * sway
	if startle > 0:
		bailiff.hands(Vector3(-0.45 - 0.31 * startle, 1.282, 0.39), Vector3(0.33, 1.02, 0.19))
