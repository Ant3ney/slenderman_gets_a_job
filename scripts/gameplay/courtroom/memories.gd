extends "res://scripts/gameplay/march/staging.gd"

const Sheet := preload("res://scripts/gameplay/march/military_vocal_map.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Neighbors := preload("res://scripts/gameplay/courtroom/neighbors.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const MARKS := [
	Vector3(0, 0, 0), Vector3(-1.05, 0, -1.87), Vector3(0.04, 0, -2.2),
	Vector3(-0.58, 0, -3.54), Vector3(0.87, 0, -3.11),
]

var _party: Array[Worker] = []
var _court_steps: MeshInstance3D


func build() -> void:
	super()
	for role in ["slender", "eli", "ruth", "tomas", "ben"]:
		var baker := Worker.new(role)
		if role == "ben":
			baker.scale = Vector3(1.17, 1.04, 1.05)
		add_child(baker)
		_party.append(baker)
	var entrance := Kit.new()
	var stone := Color("#ad9c89")
	var wood := Color("#6b3e30")
	for i in 5:
		entrance.box(Vector3(0, 0.09 + 0.18 * i, 0.38 * i), Vector3(7.0, 0.18, 0.4), stone, Kit.STONE)
	entrance.box(Vector3(0, 0.45, 2.88), Vector3(12, 0.9, 2.38), stone, Kit.STONE)
	entrance.box(Vector3(0, 3.43, 4), Vector3(12, 6.8, 0.48), stone, Kit.STONE)
	for side: float in [-1.0, 1.0]:
		entrance.box(Vector3(side * 0.96, 3, 3.69), Vector3(1.91, 4.2, 0.16), wood, Kit.WOOD)
		for y in [1.91, 3.98]:
			entrance.box(Vector3(side * 0.96, y, 3.58), Vector3(1.47, 1.77, 0.09), wood.darkened(0.31), Kit.WOOD)
		entrance.box(Vector3(side * 0.13, 2.38, 3.55), Vector3(0.08, 0.46, 0.1), Neighbors.BRASS)
		for y in [1.03, 5.45]:
			entrance.box(Vector3(side * 2.73, y, 2.82), Vector3(1.08, 0.33, 1.08), stone, Kit.STONE)
		entrance.lathe(Vector3(side * 2.73, 1.17, 2.82), [Vector3(0, 0.47, 0.47),
			Vector3(4.24, 0.4, 0.4)], 10, stone.lightened(0.23), Kit.STONE)
		entrance.box(Vector3(side * 3.19, 0.85, 0.76), Vector3(0.49, 0.68, 2.4),
			stone.lightened(0.1), Kit.STONE, Vector3(-0.446, 0, 0))
	_court_steps = entrance.build(self)


func escort(phase: float, t: float, neighbors: Neighbors) -> void:
	camera.make_current()
	timeline.speech(17, t)
	var c := timeline.cue
	var z := 245.0 + phase * 9.1
	c.z = z
	town.play(c)
	company.hide()
	_court_steps.position.z = 253.0
	_court_steps.visible = phase >= 0.7
	for i in _party.size():
		var baker := _party[i]
		var mark: Vector3 = MARKS[i] + Vector3(0, 0, z)
		baker.act(_climb(mark), "walk", t + i * 0.23, 0, i * 4, 21 if i == 0 else 4, 0, 0.78)
		baker.apron.hide()
		baker.cap.hide()
		if not baker.tall:
			baker._smile.hide()
	for i in 2:
		var mark := Vector3(1.13 * (1 - 2 * i), 0, z + (0.42 if i == 1 else -0.27))
		var officer := neighbors.officers[i]
		officer.act(_climb(mark), "walk", t + i * 0.37, 0, 13 * (2 * i - 1), 0, 0, 0.89)
		officer.apron.hide()
		officer._smile.hide()
	for i in neighbors.residents.size():
		var person := neighbors.residents[i]
		person.visible = i < 5
		if person.visible:
			var mark := Vector3((-5.34 if i % 2 else 4.61), 0, 244.0 + i * 1.68)
			person.act(mark, "sweep" if i == 2 else "rest", t + i, 74 if i % 2 else -74, 0, 5, 0, 0.9)
			person.apron.visible = i == 2
			person._smile.hide()
	for i in 2:
		var guard := town.people._helpers[i]
		guard.show()
		guard.position = Vector3(-3.6 + 1.4 * i, 0, -6.36 - 3.7 * phase)
		guard.rotation.y = -0.43
		guard.walk(0.2, 0.0, 0.0)
		guard.rifle.hide()
	# The guard marks are relative to the street's moving anchor.
	town.people.show()
	town.people.shopkeeper.hide()
	town.people._bakery.hide()
	if phase < 0.38:
		var follow := 246.5 if c.reduced_motion else z
		Lens.aim(camera, Vector3(2.96, 2.01, follow + 5.17), Vector3(0.43, 1.29, follow), 39)
	elif phase < 0.7:
		var follow := 249.83 if c.reduced_motion else z
		Lens.aim(camera, Vector3(-5.75, 1.67, follow - 1.41), Vector3(0, 1.5, follow - 0.78), 34)
	else:
		Lens.aim(camera, Vector3(-3.13, 1.95, 248.89), Vector3(0, 2.23, 255.43), 44)


func _climb(mark: Vector3) -> Vector3:
	mark.y = clampf((mark.z - 252.81) * 0.474, 0, 0.9)
	return mark


func testimony(id: String, phase: float, full_screen: bool) -> void:
	camera.make_current()
	for baker in _party:
		baker.hide()
	_court_steps.hide()
	# Rewind the ninth shift to the exchange the officer is describing.
	# The grab and release are two different halves of the same encounter.
	match id:
		"M.02": _exchange(1, (phase - 0.85) / 0.15)
		"M.03": _exchange(4, phase)
		"M.04": _exchange(29, phase)
		"M.05": _exchange(6, phase)
		"M.06": _exchange(25, phase)
		"M.07": _exchange(30, phase)
		"M.08": _exchange(41 if phase < 0.4 else 50, fmod(phase, 0.4) / 0.4)
		_: _exchange(1, 0.0)
	var c := timeline.cue
	c.officer = 0.0
	c.ranks = 0.0
	_pose()
	# Keep the testifying officer unique until his remembered lift and release.
	company.officer.visible = full_screen or id in ["M.04", "M.07"]
	if id in ["M.02", "M.03"]:
		var x := 0.0 if full_screen else -1.91
		Lens.aim(camera, Vector3(0.64, 1.31, c.z + 5.59), Vector3(x, 1.02, c.z - 0.86), 39)
	elif id in ["M.05", "M.08"]:
		company.hide()
		var z := town.people.position.z
		var focus := 4.12 if full_screen else 2.93
		Lens.aim(camera, Vector3(2.02, 1.57, z + 4.02), Vector3(focus, 0.95, z - 0.34), 39)
	elif id == "M.06":
		if full_screen:
			Lens.aim(camera, Vector3(0, 0.96, c.z + 7.57), Vector3(0, 2.41, c.z - 2.6), 47)
		else:
			var fall := 0.5 if c.reduced_motion else smoothstep(0.034, 0.615, c.progress)
			var target := Vector3(3.41, 5.52 - 3.27 * fall, c.z - 2.61)
			Lens.aim(camera, Vector3(1.91, 1.56, c.z + 4.09), target, 58 if c.reduced_motion else 47)
	elif not full_screen:
		camera.rotate_y(0.176)


func _exchange(exchange: int, phase: float) -> void:
	var start := (exchange - 1) * 2
	var half := 1 if phase >= 0.5 else 0
	var t := lerpf(Sheet.TIMES[start + half], Sheet.TIMES[start + half + 1], 2.0 * phase - half)
	timeline.song(minf(t, Sheet.TIMES[start + 2] - 0.001))
