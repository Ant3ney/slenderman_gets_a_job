extends RefCounted

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Street := preload("res://scripts/gameplay/bakery/street.gd")
const Camera := preload("res://scripts/gameplay/bakery/camera.gd")
const Ensemble := preload("res://scripts/gameplay/bakery/ensemble.gd")
const Vocals := preload("res://scripts/gameplay/bakery/vocals.gd")
const Lighting := preload("res://scripts/gameplay/bakery/lighting.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const CREW := ["ruth", "nora", "tomas", "ben", "june"]
const STATIONS := [-3.12, -2.01, 0.0, 2.01, 3.12]
const JOBS := ["check", "stir", "tray", "hold", "pack"]
const BENCH := 0.91
const APRONS := [Color("#355354"), Color("#785636"), Color("#a44b3d"), Color("#414766")]

var shop: Shop
var lens: Camera
var lights: Lighting
var street := Street.new()
var customers: Array[Worker] = []
var shot: String
var t: float
var speaker: String
var line: int
var syllable: float
var progress: float
var chorus := false
var beat: float
var _players: Dictionary[String, Ensemble] = {}
var _work_rate := 1.0
var _voice := 0.0


func _init(workplace: Shop) -> void:
	shop = workplace
	lights = Lighting.new(shop)
	lens = Camera.new(shop)
	shop.add_child(street)
	street.hide()
	var bell := Kit.new()
	bell.lathe(Vector3.ZERO, [Vector3(0, 0.104, 0.104), Vector3(0.021, 0.104, 0.104),
		Vector3(0.024, 0.081, 0.081), Vector3(0.072, 0.062, 0.062),
		Vector3(0.093, 0.03, 0.03), Vector3(0.124, 0.021, 0.021)], 12, Color("#df9e2d"))
	bell.oval(Vector3(0, 0.13, 0), Vector3(0.032, 0.015, 0.032), Color("#f3ca73"))
	shop.props["bell"] = bell.build(shop)
	var dust := Kit.new()
	for i in 48:
		var point := Vector3(sin(i * 5.73), 0.57 * cos(i * 0.28), sin(i * 1.432))
		dust.oval(point * (0.11 + 0.0038 * i), Vector3.ONE * (0.005 + (i % 5) * 0.0021),
			Color("#fff2ce"), 4)
	shop.props["puff"] = dust.build(shop)
	_customer(shop.actor("customer"), Color("#69304e"))
	for who: String in CREW + ["slender", "eli"]:
		_players[who] = Ensemble.new(shop.actor(who))


func _customer(person: Worker, color: Color) -> void:
	var coat := Kit.new()
	coat.lathe(Vector3.ZERO, [Vector3(-0.43, 0.346, 0.251), Vector3(0.11, 0.27, 0.209),
		Vector3(0.47, 0.362, 0.22), Vector3(0.55, 0.25, 0.195)], 8, color, Kit.CLOTH)
	for i in 3:
		coat.oval(Vector3(-0.065, -0.19 + i * 0.19, 0.211), Vector3.ONE * 0.025, Color("#e4bd79"))
	coat.build(person.chest)
	var scarf := Kit.new()
	scarf.lathe(Vector3.ZERO, [Vector3(0.437, 0.23, 0.236), Vector3(0.511, 0.25, 0.259),
		Vector3(0.591, 0.18, 0.198)], 8, Color("#286365"), Kit.CLOTH)
	scarf.box(Vector3(0.089, 0.262, 0.235), Vector3(0.11, 0.46, 0.054), Color("#387780"),
		Kit.CLOTH, Vector3(0.024, 0, -0.103))
	scarf.build(person.chest)


func _basket(id: String, hand: Vector3) -> void:
	if not shop.props.has(id):
		var basket := Kit.new()
		var wheat := Color("#bc8547")
		basket.lathe(Vector3.ZERO, [Vector3(0, 0.151, 0.106), Vector3(0.21, 0.207, 0.152)],
			9, wheat.darkened(0.36), Kit.WOOD)
		for i in 5:
			var radius := 0.176 + i * 0.011
			basket.lathe(Vector3.UP * (0.023 + i * 0.044), [Vector3(0, radius, radius * 0.74),
				Vector3(0.028, radius, radius * 0.74)], 9, wheat, Kit.WOOD)
		for i in 9:
			var a := PI * i / 8
			basket.box(Vector3(0.186 * cos(a), 0.21 + 0.184 * sin(a), 0), Vector3(0.023, 0.083, 0.02),
				wheat, Kit.WOOD, Vector3(0, 0, a))
		for i in 3:
			basket.oval(Vector3((i - 1) * 0.106, 0.22, 0), Vector3(0.067, 0.044, 0.084),
				Color("#d7d1c3"), 6)
		shop.props[id] = basket.build(shop)
	shop.prop(id, "", hand - Vector3.UP * 0.426)


func frame(id: String, seconds: float, who := "", line_index := 0, elapsed := 0.0, fraction := 0.0) -> void:
	shot = id
	line = line_index
	speaker = who
	t = seconds
	progress = fraction
	syllable = absf(sin(12.17 * elapsed) * cos(3.46 * elapsed))
	if GamePrefs.reduced_motion:
		t = _held_pose(seconds)
		syllable = 0.48
		progress = 0.55
	_work_rate = 1.0
	beat = t / 0.6
	_voice = Vocals.voice(shot, t) if Vocals.LEVELS.has(shot) else 0.0
	shop.reset()
	street.hide()
	shop.camera.environment.background_color = Color("#f9ab86")
	chorus = false
	lens.focus_distance = 0.0
	match shot:
		"s01", "s09", "rt01", "rt06": _street()
		_: _inside(seconds)
	lens.dialogue(shot, line, progress)
	lights.light(shot, t, beat, chorus, lens.focus_distance if chorus and shot.begins_with("r") else 0.0)


func _held_pose(_seconds: float) -> float:
	return 1.85


func soloist() -> Ensemble:
	street.hide()
	# A direct seek may skip the last work phrase or interrupt a chorus.
	for who in ["eli", "ruth", "ben", "nora"]:
		_players[who].prepare()
	return _players["eli"]


func _inside(_seconds: float) -> void:
	pass


func _mouth(who: String) -> float:
	if who == "slender" or who == "customer":
		return 0.0
	if who == speaker:
		return 0.08 + 0.9 * syllable
	if chorus and who != "eli":
		return _voice
	return 0.0


func _pose(who: String, x: float, z: float, action: String, yaw := 0.0,
		turn := 0.0, nod := 0.0, strength := 1.0, phase := 0.0) -> Worker:
	if not _players.has(who):
		return shop.pose(who, x, z, action, t + phase, yaw, turn, nod, _mouth(who), strength)
	var player := _players[who]
	player.prepare()
	var voice := _mouth(who)
	var time := t + phase
	if action in ["knead", "fold", "roll"]:
		time *= _work_rate
	var actor := shop.pose(who, x, z, action, time, yaw, turn, nod, voice, strength)
	actor.cap.hide()
	if who == "eli":
		player.react(shot, t, beat, line, speaker == who)
	elif chorus:
		var hold := 0.0
		if shot in ["s28a", "r14b"]:
			hold = smoothstep(0.05, 0.68 if shot == "s28a" else 1.21, t)
		var energy := 1.06 if shot in ["s27", "s27a", "s28", "s28a", "r13", "r14", "r14a", "r14b"] else 0.8
		player.chorus(who, action, beat - phase, energy, voice, hold)
	elif speaker == who or (who == "slender" and speaker == "slenderman"):
		var emphasis := sin(progress * PI)
		actor.head.rotation.z += 0.17 * emphasis
		player.lean(5 * emphasis, 8 * emphasis, -4 * emphasis)
	elif who == "slender" and action in ["knead", "fold", "roll"]:
		var glance := smoothstep(0.22, 1.59, t) - smoothstep(2.7, 3.71, t)
		var sway := sin(beat * PI * 0.5)
		player.lean(2.8 * sway, 7.0 * glance, -7 * glance + 4.8 * sway)
		actor.head.rotation_degrees += Vector3(-17, 26, -14) * glance
	return actor


func _grip(actor: Worker, at: Vector3, width: float, height := 0.05) -> void:
	var grip := actor.to_local(at + Vector3.UP * height)
	actor.hands(grip - Vector3.RIGHT * width, grip + Vector3.RIGHT * width)


func _hand(actor: Worker, point: Vector3, right: bool) -> void:
	if right:
		actor.hands(actor.left.position - actor.left.basis.y * 0.067, actor.to_local(point))
	else:
		actor.hands(actor.to_local(point), actor.right.position - actor.right.basis.y * 0.067)


func _tray(actor: Worker, kind: String, lift := 0.0) -> Node3D:
	var at := actor.to_global(Vector3(0, (1.39 if actor.tall else 1.02) + lift, 0.49))
	var tray := shop.prop("carried_" + actor.name + kind, kind, at, actor.rotation_degrees)
	_grip(actor, at, 0.458)
	return tray


func _dough(id: String, x: float, z := 0.55, work := 1.0, delay := 0.0) -> void:
	var pulse := 0.5 + 0.5 * sin((t - delay) * _work_rate * TAU / 1.2)
	var dough := shop.prop(id, "dough", Vector3(x, BENCH, z), Vector3(0, 19 * pulse * work, 0))
	var squash := 0.17 * pulse * work
	dough.scale = Vector3(1.0 + squash * 0.58, 1.0 - squash, 1.0 + squash * 0.21)


func _bakers(action := "knead", copy := "knead", lag := 0.0) -> void:
	_pose("slender", -0.79, 0.02, action, 4, 12, 13)
	_pose("eli", 0.79, 0.02, copy, -4, -16, 13, 1, -lag)
	_dough("master", -0.79)
	_dough("pupil", 0.79, 0.55, 1.0, lag)


func _station(i: int, action: String, turn := 0.0, nod := 0.0, strength := 1.0,
		dx := 0.0, z := -1.72) -> Worker:
	var x: float = STATIONS[i] + dx
	var actor := _pose(CREW[i], x, z, action, -x * 4.5, turn, nod, strength, i * 0.05)
	if action == "tray":
		_tray(actor, "tray" if chorus else "dozen")
	elif action in ["stir", "weigh"]:
		var at := actor.to_global(Vector3(0, 0.987, 0.42))
		shop.prop("held_bowl", "bowl", at)
		_hand(actor, at + Vector3(-0.18, 0.08, 0), false)
	return actor


func _crew(except := "") -> void:
	for i in CREW.size():
		if CREW[i] != except:
			_station(i, JOBS[i], 8, 9)


func _wide(fov := 34.0, side := 0.0, y := 1.98, focus := 1.31) -> void:
	shop.aim(Vector3(side, y, 5.65), Vector3(0, focus, -0.26), fov)


func _puff(at: Vector3, amount: float, size := 1.0) -> void:
	if amount > 0 and amount < 1:
		shop.prop("puff", "", at + Vector3.UP * (0.58 * amount - 0.25 * amount * amount),
			Vector3(0, 16 * amount, 0), sin(amount * PI) * 1.12 * size)


func _line(count: int, at: Vector3, step: Vector3, yaw: float) -> void:
	for i in count:
		if i == customers.size():
			var shopper := Worker.new("customer")
			_customer(shopper, APRONS[i % APRONS.size()])
			var hat := Kit.new()
			hat.lathe(Vector3(0, 0.37, 0), [Vector3(-0.033, 0.37, 0.34), Vector3(0.006, 0.34, 0.31),
				Vector3(0.04, 0.285, 0.27), Vector3(0.17, 0.202, 0.196)], 9, APRONS[(i + 1) % APRONS.size()])
			hat.build(shopper.head)
			shop.actors["queue%d" % i] = shopper
			shop.add_child(shopper)
			customers.append(shopper)
		var person := customers[i]
		var glance := sin(t * 0.73 + i)
		person.act(at + i * step, "listen", t + i, yaw + 8 * sin(i * 2.4), 13 * glance, 4 * glance, 0, 0.5)
		person.scale = Vector3.ONE * (0.92 + 0.052 * (i % 3))
		person.apron.hide()
		_basket("basket%d" % i, person.right.global_position)


func _street() -> void:
	street.show()
	shop.room.hide()
	shop.bench.hide()
	shop.dressing.hide()
	street.door.rotation.y = 0.0
	shop.camera.environment.background_color = Color("#e8a0a0")
	shop.sun.light_color = Color("#ffb48b")
	shop.sun.light_energy = 1.07
	shop.fill.light_color = Color("#97a2de")
	shop.fill.light_energy = 0.6
	if shot == "s09":
		var open := smoothstep(1.41, 2.41, t)
		street.door.rotation.y = -1.42 * open
		shop.sun.light_color = Color("#9da9d5")
		var leader := _pose("slender", 0.44, 0.34, "reach", 117, 3, 20 * open)
		leader.apron.hide()
		var hand := Vector3(0.928, 1.76, -0.29 + 0.06 * cos(t * 15))
		_hand(leader, hand.lerp(Vector3(0.47, 1.12, 0.14), open), false)
		_pose("ruth", 1.66, -1.17 + 0.63 * open, "listen", -25, -12, -22 * open)
		var greet := smoothstep(0.3, 3.9, t)
		shop.aim(Vector3(-1.62 + 1.62 * greet, 1.78 - 0.21 * greet, 4.66 - 0.43 * greet),
			Vector3(0.93 + 0.11 * greet, 1.45, -0.1), 38, 0.065 * (1 - greet))
		return
	if shot != "s01":
		_pose("slender", -2.21, -1.72, "knead", 0, -8, 13)
		_pose("ruth", -3.11, -1.71, "weigh", 9, 7, 17)
		_pose("nora", -1.28, -1.78, "stir", 0, 0, 18)
		_pose("june", -0.38, -1.75, "pack", -4, -8, 18)
		shop.prop("shop_window", "dough", Vector3(-2.21, 0.92, -1.21))
		shop.prop("shop_bowl", "bowl", Vector3(-1.28, 0.92, -1.21))
	if shot == "rt06":
		street.door.rotation.y = -1.32
		_line(9, Vector3(1.64, 0, 0.81), Vector3(0.83, 0, 0.14), -104.0)
		var pan := smoothstep(0.0, 6.5, t)
		shop.aim(Vector3(-1.69 + 2.1 * pan, 1.64, 6.86), Vector3(2.18 + 2.08 * pan, 1.32, 0.27),
			32 + 3 * pan, -0.06 * pan)
		return
	var walk := smoothstep(0, 1.73, t)
	var enter := smoothstep(1.46, 2.31, t)
	var action := "walk" if walk < 1.0 else "reach"
	var eli := _pose("eli", 2.16 - 0.89 * walk, 1.69 - 1.55 * walk, action,
		-142 - enter * 17, 21.0 * sin(t * 1.89), 13 - 17 * enter)
	eli.apron.hide()
	_hand(eli, eli.right.global_position.lerp(Vector3(0.99, 0.98, -0.31), enter), true)
	var arrive := smoothstep(0, 3.86, t)
	var fear := 1.0 - smoothstep(0.0, 1.62, t) if shot == "s01" else 0.0
	_players["eli"].lean(11 * fear, -16 * fear, 7 * fear)
	shop.aim(Vector3(-2.53 + arrive * 1.78, 1.27 + arrive * 0.43, 6.54 - arrive * 1.31),
		Vector3(0.01 + 0.76 * arrive, 1.51, -0.13), 40 - 3 * arrive, -0.04 * (1 - arrive))
