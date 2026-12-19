extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Shopkeeper := preload("res://scripts/gameplay/march/shopkeeper.gd")
const Dialogue := preload("res://scripts/gameplay/courtroom/dialogue.gd")
const HUES := ["#653d34", "#566451", "#86502a", "#635275", "#583d40", "#385057", "#874b40", "#9e7744"]
const UNIFORM := Color("#243249")
const BRASS := Color("#eeaf54")

var residents: Array[Worker] = []
var officers: Array[Worker] = []


func _init() -> void:
	for i in HUES.size():
		var neighbor: Worker
		if i == 2:
			neighbor = Shopkeeper.new()
		else:
			neighbor = Worker.new(["resident", "customer", "", "nora", "resident", "june", "customer", "resident"][i])
			_clothes(neighbor, Color(HUES[i]), i)
		neighbor.scale = Vector3.ONE * (1.04 - 0.048 * (i % 4))
		add_child(neighbor)
		residents.append(neighbor)
	for i in 2:
		var officer := Worker.new("police")
		_clothes(officer, UNIFORM, i, true)
		officer.scale = Vector3.ONE * (1.13 - i * 0.06)
		add_child(officer)
		officers.append(officer)


func _clothes(person: Worker, dye: Color, id: int, badge := false) -> void:
	var coat := Kit.new()
	coat.lathe(Vector3.ZERO, [Vector3(-0.26, 0.32, 0.226), Vector3(0.06, 0.27, 0.201),
		Vector3(0.47, 0.356, 0.199), Vector3(0.559, 0.245, 0.182)], 8, dye, Kit.CLOTH)
	for side in [-1, 1]:
		var s := float(side)
		coat.triangle(Vector3(0, 0.194, 0.205), Vector3(s * 0.223, 0.46, 0.179),
			Vector3(s * 0.117, 0.57, 0.169), dye.lightened(0.15), Kit.CLOTH)
		for j in 3:
			coat.oval(Vector3(0.07 * s, -0.09 + j * 0.158, 0.199), Vector3.ONE * 0.019, BRASS, 5)
	if badge:
		coat.oval(Vector3(0.157, 0.359, 0.207), Vector3(0.047, 0.061, 0.016), BRASS, 6)
		coat.lathe(Vector3.ZERO, [Vector3(-0.013, 0.292, 0.218), Vector3(0.06, 0.286, 0.212)], 8, Worker.INK)
		coat.box(Vector3(0, 0.02, 0.223), Vector3(0.113, 0.079, 0.021), BRASS)
	for limb in person._limbs:
		var upper := Kit.new()
		upper.lathe(Vector3.ZERO, [Vector3(-0.33, 0.102, 0.103), Vector3(-0.018, 0.134, 0.134),
			Vector3(0.065, 0.082, 0.079)], 7, dye, Kit.CLOTH)
		limb.sleeve.free()
		limb.sleeve = upper.build(person)
		var lower := Kit.new()
		lower.lathe(Vector3.ZERO, [Vector3(-0.293, 0.08, 0.076), Vector3(0.013, 0.098, 0.105)], 7, dye, Kit.CLOTH)
		lower.box(Vector3(0, -0.29, 0), Vector3(0.151, 0.044, 0.149), Worker.LINEN)
		limb.cuff.free()
		limb.cuff = lower.build(person)
	coat.build(person.chest)
	if not badge and id not in [0, 4, 6, 7]:
		return
	var hat := Kit.new()
	hat.lathe(Vector3(0, 0.375, 0), [Vector3(-0.02, 0.248, 0.248), Vector3(0.056, 0.295, 0.284),
		Vector3(0.148, 0.236, 0.252)], 9, dye, Kit.CLOTH)
	if badge:
		hat.oval(Vector3(0, 0.367, 0.177), Vector3(0.23, 0.019, 0.166), Worker.INK, 8)
		hat.oval(Vector3(0, 0.449, 0.285), Vector3(0.041, 0.05, 0.017), BRASS, 5)
	elif id != 6:
		hat.oval(Vector3(0, 0.371, 0), Vector3(0.36, 0.028, 0.35), dye.darkened(0.24), 9)
	if id == 0 and not badge:
		hat.oval(Vector3(0, 0.14, 0.203), Vector3(0.093, 0.025, 0.039), Worker.INK, 6)
	hat.build(person.head)


func crowd(index: int, phase: float, t: float, mouth: float) -> void:
	var line := index + phase
	var part := smoothstep(Dialogue.POLICE, Dialogue.POLICE + 0.49, line)
	for i in residents.size():
		var person := residents[i]
		var side := 1 if i % 2 else -1
		var voice: bool = Dialogue.speaker(index) == "Citizen %d" % (i + 1)
		var row := floorf(i / 3.0)
		var z := -0.36 + 0.81 * ((i + 1) % 3 - 1) + (0.29 if row == 1 else 0.0)
		var entry := 0.25 * smoothstep(11.0, 11.46 + 0.18 * row, line)
		var x := 5.31 + row * 0.79 - entry + 0.13 * (i % 3) + smoothstep(25.0, 25.76, line) * 0.79
		var step := Vector3(x + 0.47 * part, 0, lerpf(z, side * (1.52 + i * 0.25), part))
		var action := "rest"
		if voice:
			action = ["point", "present", "heart"][i]
		elif i in [3, 5, 6]:
			action = "listen" if part > 0.1 else "talk"
		elif i == 0 and index == Dialogue.WINDOW:
			action = "wave"
		if part > 0.01 and part < 0.99:
			action = "walk"
		person.act(step, action, t + i, -90 - 11 * z, 6 * sin(t + i), -4 + 4 * sin(i + t),
			mouth if voice else 0.0, 0.81 if voice else 0.43)
		person.apron.visible = i == 2
		person._smile.hide()
		if action == "wave":
			person.hands(Vector3(-0.29, 0.92, 0.18), Vector3(0.23, 1.56, 0.49))
	for i in 2:
		var officer := officers[i]
		officer.visible = index >= Dialogue.POLICE
		if officer.visible:
			var walk := smoothstep(30.18 + 0.1 * i, 30.82 + 0.13 * i, line)
			var voice: bool = i == 0 and Dialogue.speaker(index) == "Police Officer"
			var action := "walk" if walk < 1.0 else ("talk" if voice else "rest")
			officer.act(Vector3(8.4 - walk * 3.36 + 0.61 * i, 0, -0.12 - i * 0.94),
				action, t + i, -88 + i * 13, 2, -6, mouth if voice else 0.0, 0.77)
			officer.apron.hide()
			officer._smile.hide()
			if index == Dialogue.POLICE:
				var lift := 1.0 - smoothstep(0.52, 0.84, phase)
				officer.hands(Vector3(-0.34 - lift * 0.43, 0.91 + lift * 0.38, 0.09),
					Vector3(0.34 + lift * 0.43, 0.91 + lift * 0.38, 0.09))
