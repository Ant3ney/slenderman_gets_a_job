extends RefCounted

const Sets := preload("res://scripts/gameplay/courtroom/opening.gd")
const Lines := preload("res://scripts/gameplay/truth/dialogue.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const GROUP := [Vector3.ZERO, Vector3(0.91, 0, 0.21), Vector3(-0.25, 0, 2.02),
	Vector3(1.72, 0, 1.01), Vector3(-0.97, 0, 0.83)]
var sets: Sets
var shop: Sets.Shop


func build(opening: Sets) -> void:
	sets = opening
	shop = sets.shop
	shop.actor("june")
	shop.actor("nora")
	var crowd := sets.neighbors.residents
	var shopkeeper := crowd[2]
	crowd[2] = crowd[5]
	crowd[5] = shopkeeper


func play(c: Dictionary) -> void:
	var street: bool = c.line < Lines.SHOP
	sets.street.visible = street
	sets.neighbors.visible = street
	shop.visible = not street
	if street:
		_walk(c)
	else:
		_shop(c)


func _walk(c: Dictionary) -> void:
	var street := sets.street
	var q: float = c.line + c.phase - Lines.STREET
	var t: float = c.time
	var z := 255.05 - 2.19 * q
	street.camera.make_current()
	street.timeline.speech(17, t)
	var scene := street.timeline.cue
	scene.z = z
	street.town.play(scene)
	street.company.hide()
	street.town.people.hide()
	street.town.encounters.hide()
	street.town.district._rim.light_color = Color("#abbadd")
	street.town.district._key.light_color = Color("#c6cde5")
	street._court_steps.position.z = 253
	street._court_steps.show()
	var meet := smoothstep(0.24, 2.77, q)
	var glance := smoothstep(2.38, 3.04, q) - smoothstep(3.49, 4.16, q)
	for i in GROUP.size():
		var baker := street._party[i]
		var mark: Vector3 = GROUP[i] + Vector3(0, 0, z)
		var turn := 0.0
		var nod := 20.0
		var yaw := 180.0
		if i == 0:
			turn = -23 * smoothstep(5.32, 6.8, q)
			nod += 9 * sin(q * 0.47)
		elif i == 1:
			turn = 24 - 96 * glance + 18 * smoothstep(4.56, 5.89, q)
			yaw -= 47 * glance
			nod = 9 - 25 * smoothstep(4.1, 5.7, q)
		elif i >= 3:
			mark.z -= 1.12 * meet
			turn = (39 if i == 3 else -42) * meet
			nod = 4 - 18 * meet
		var talk: float = c.voice if c.role.to_lower() == baker._who else 0.0
		baker.act(street._climb(mark), "walk", t * 0.83 + i * 0.29, yaw, turn, nod, talk, 0.55)
		baker.apron.hide()
		baker.cap.hide()
		if not baker.tall:
			baker._smile.hide()
	for officer in sets.neighbors.officers:
		officer.hide()
	for i in sets.neighbors.residents.size():
		var citizen := sets.neighbors.residents[i]
		var side := 1.0 if i % 2 else -1.0
		var recoil := smoothstep(1.97, 2.9, q) if i == 3 else 0.0
		var at := Vector3(side * (2.94 + 0.28 * sin(i) + recoil), 0, 252.31 - 1.11 * i)
		var focus := clampf((z - at.z) * 15.0, -65, 64)
		var calling: bool = c.line - Lines.STREET == i and i < 3
		var action := "point" if calling and i != 1 else ("talk" if i < 5 else "rest")
		citizen.act(at, action, t + i, side * (-90 + focus * 0.71), side * focus * 0.29,
			-13 if calling else i - 7, c.voice if calling else 0, 0.75)
		citizen.apron.hide()
		citizen._smile.hide()
	var anchor := Vector3(0, 0, z)
	if c.motion:
		anchor.z = 255.05 - 2.19 * (c.line - Lines.STREET + 0.91)
	match c.line:
		20: Lens.aim(street.camera, Vector3(-1.41, 1.51, 248.23), Vector3(0, 1.89, 253.7), 42)
		21, 22:
			var side := 1 if c.line == 21 else -1
			var at := sets.neighbors.residents[c.line - 20].position
			Lens.aim(street.camera, at + Vector3(-side * 1.16, 1.46, -1.48), at + Vector3(0, 1.34, 0), 39)
		23, 24:
			var x := -0.93 if c.line == 23 else 1.73
			Lens.aim(street.camera, anchor + Vector3(x * 0.72, 1.85, -4.17), anchor + Vector3(x * 0.62, 1.65, 0), 39)
		25: Lens.aim(street.camera, anchor + Vector3(2.02, 1.85, -2.79), anchor + Vector3(0.08, 1.94, 0), 37)
		26: Lens.aim(street.camera, anchor + Vector3(1.31, 1.87, -3.89), anchor + Vector3(0.68, 1.87, 0), 42)


func _shop(c: Dictionary) -> void:
	var t: float = c.time * 0.47
	var q: float = c.line + c.phase
	shop.set_shop(16.64, 0)
	var watch := smoothstep(27, 27.64, q) - smoothstep(35.38, 36.43, q)
	var start := smoothstep(35.48, 36.11, q)
	var welcome := smoothstep(27.37, 28.8, q)
	var back := smoothstep(30.09, 31.36, q)
	var ruth := shop.crew("ruth", 1.43 + 1.41 * welcome - 2.74 * back, -0.76 - 0.63 * back,
		"pack" if q > 36.14 else "listen", t, 82 * watch, -14, -16 * watch, c.voice if c.role == "Ruth" else 0)
	ruth.apron.visible = q > 31
	shop.crew("june", -2.18, -1.72, "roll" if q > 36.46 else "rest", t, 46 * watch,
		32 * watch - 102 * sin(PI * smoothstep(32, 34, q)), 4, 0, 0.56)
	shop.crew("nora", 2.54, -1.56, "pack" if q > 36.2 else "rest", t, 31 * watch, 28 * watch, 6)
	if q < 31:
		_door(c, q, t)
	else:
		var settle := smoothstep(31, 32, q)
		shop.crew("ben", 1.47, -1.61, "pack" if q > 32 else "listen", t, -19, -46 * (1 - settle), 7, 0, 0.51)
		shop.crew("tomas", -1.36, -1.53, "roll" if q > 32 else "listen", t, 24, 48 * (1 - settle), 7, 0, 0.43)
		if c.line == 31:
			_apron(c, t)
		else:
			_bench(c, q, t, start)
	shop.lighting.light("r12-knead", t, 0, false, 0)
	shop.lighting._glass.set_shader_parameter(&"sunshine", 0.0 if c.effects else 0.14)
	shop.lighting._glass.set_shader_parameter(&"depth", 80.0)
	shop.sun.light_color = Color("#ffc387")
	shop.sun.light_energy = 0.46
	shop.fill.light_color = Color("#afb8db")
	shop.fill.light_energy = 0.33
	shop.camera.environment.ambient_light_energy = 0.28


func _door(c: Dictionary, q: float, t: float) -> void:
	var enter := smoothstep(27, 28.48, q)
	shop.entry.door.rotation.y = -1.47 * smoothstep(27, 27.43, q)
	var x := 5.71 - 1.95 * enter
	var action := "walk" if enter < 1 else "rest"
	var nod := 13 * sin(PI * smoothstep(29, 29.78, q))
	var tall := shop.crew("slender", x, -0.12, action, t, -98, 23, 17 + nod)
	tall.apron.hide()
	shop.crew("eli", x + 0.38, 0.84, action, t + 0.2, -114, 4, 16).apron.hide()
	shop.crew("ben", x + 1.39, -0.6, action, t, -79, 0, 5).apron.hide()
	shop.crew("tomas", x + 1.91, 0.33, action, t, -94, 0, 8).apron.hide()
	shop.prop("hanging", "", Sets.Shop.HOOK)
	if c.line == 27:
		shop.aim(Vector3(1.39, 2.06, 1.76), Vector3(4.74, 1.46, -0.14), 48)
	elif c.line == 29:
		shop.aim(Vector3(1.28, 1.85, 1.69), Vector3(3.91, 1.83, 0.05), 41)
	else:
		shop.aim(Vector3(3.28, 1.87, 1.71), Vector3(2.81 - 0.73 * smoothstep(30, 31, q), 1.47, -0.61), 38)


func _apron(c: Dictionary, t: float) -> void:
	var reach := smoothstep(0.03, 0.26, c.phase)
	var tie := smoothstep(0.3, 0.79, c.phase)
	var tall := shop.crew("slender", 3.75, 0.89, "rest", t, 67 - 62 * tie, -16, 21 - 23 * reach + 21 * tie)
	var hook := tall.to_local(Sets.Shop.HOOK)
	var grip := Vector3(-0.19, 1.48, 0.29).lerp(hook, reach).lerp(Vector3(-0.14, 1.9, 0.27), tie)
	tall.hands(grip, Vector3(0.21, 1.39 + 0.36 * tie, 0.32))
	tall.apron.visible = tie > 0.84
	if not tall.apron.visible:
		shop.prop("hanging", "", tall.to_global(hook.lerp(grip, tie)), Vector3(0, -73 * tie, 0))
	shop.aim(Vector3(1.83, 1.59, 3.56), Vector3(3.98, 1.73, 1.13), 42)


func _bench(c: Dictionary, q: float, t: float, start: float) -> void:
	var turn := sin(PI * smoothstep(34.21, 35.59, q))
	var lead := shop.work(t)
	var left := lead.left.position
	var right := lead.right.position
	var eli := shop.crew("eli", 0.56, 0.02, "knead" if start > 0.1 else "listen", t + 0.16,
		-31 * (1 - start), -21 * (1 - start), 9 - 27 * turn, c.voice if c.role == "Eli" else 0, 0.63)
	var dough := shop.prop("learner", "dough", Vector3(0.56, 0.91, 0.55))
	dough.scale.y = 1 - 0.12 * start * (0.5 + 0.5 * sin((t + 0.16) * TAU / 1.2))
	var towel := shop.prop("cloth", "towel", Vector3(-1.43, 0.94, 0.67))
	if start < 1:
		lead = shop.crew("slender", -0.79, 0.02, "rest", t, 4 * start, 34 * turn, 25 - 11 * turn - 12 * start)
		var move := smoothstep(32.22, 32.84, q)
		towel.rotation.y = -0.36 * (1 - move)
		towel.position.x += 0.22 * (1 - move)
		lead.hands(Vector3(-0.41 - 0.14 * move, 1.05, 0.57).lerp(left, start),
			Vector3(0.24, 1.06, 0.61).lerp(right, start))
		var master: Node3D = shop.props["master"]
		master.scale = Vector3.ONE.lerp(master.scale, start)
		master.rotation.y *= start
		eli.hands(Vector3(-0.39, 1.07, 0.43).lerp(eli.left.position, start),
			Vector3(0.29, 1.06, 0.49).lerp(eli.right.position, start))
	match c.line:
		32: shop.aim(Vector3(-1.66, 1.73, 2.46), Vector3(-0.89, 1.17, 0.34), 33)
		33:
			var passer := shop._runner
			passer.act(Vector3(-6.03, 0.37, -2.11 + 3.34 * c.phase), "walk", t * 2,
				0, 67 - 118 * smoothstep(0.36, 0.72, c.phase), 5, 0, 0.67)
			passer._smile.hide()
			passer.apron.hide()
			shop.aim(Vector3(-2.25, 1.66, -0.11), Vector3(-6.13, 1.57, -0.59), 37)
		34: shop.aim(Vector3(1.94, 1.81, 2.74), Vector3(0.39, 1.44, -0.08), 32)
		35: shop.aim(Vector3(-1.27, 1.65, 3.54), Vector3(-0.56, 1.81, 0), 37)
		_: shop.aim(Vector3(-0.16, 1.83, 4.93), Vector3(0, 1.36, 0.03), 38)
