extends Node3D

const Bakery := preload("res://scripts/gameplay/bakery/bakery.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Accuser := preload("res://scripts/gameplay/confrontation/accuser.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Goods := preload("res://scripts/gameplay/bakery/goods.gd")
const Vowels := preload("res://scripts/gameplay/confrontation/vowels.gd")
const Duet := preload("res://scripts/gameplay/confrontation/duet.gd")
const Workbench := preload("res://scripts/gameplay/confrontation/workbench.gd")
const CREW := ["ruth", "tomas", "ben", "nora", "june"]

var bakery := Bakery.new()
var slender := bakery.actor("slender")
var accuser := Accuser.new()
var eli := bakery.actor("eli")
var tray: Node3D
var towel: Node3D
var door: Node3D
var _work := Workbench.new()
var rabbit := _work.rabbit
var _duet := Duet.new()
var _counter := Node3D.new()
var _staff := Node3D.new()
var _watching := false


func build() -> void:
	add_child(bakery)
	add_child(accuser)
	add_child(_counter)
	add_child(_staff)
	for who in CREW:
		var worker := bakery.actor(who)
		worker.reparent(_staff, false)
		worker._smile.hide()
	eli._smile.hide()
	eli.mug.hide()
	slender.mug.hide()
	eli.show()
	slender.show()
	_packing()
	_entrance()
	_counter.add_child(_work)
	_work.setup(eli, bakery.actor("ruth"), slender, towel)
	_duet.setup(slender, accuser, towel, door)
	act(-1, 0, 0)


func ordinary_roots() -> Array[Node3D]:
	return [bakery.room, bakery.dressing, bakery.bench, _counter, _staff, eli]


func ordinary(on: bool) -> void:
	for group in ordinary_roots():
		group.visible = on


func act(q: int, p: float, time: float) -> void:
	bakery.room.firelight(time)
	if q <= -11:
		accuser.hide()
		door.rotation.y = 0
		tray.position = Vector3(-1.89, 0.916, 0.427)
		tray.rotation.z = 0
		towel.scale = Vector3.ONE
		_work.play(q, p, time)
		_crew(q, p, time)
		return
	_work.rest()
	eli._smile.hide()
	_duet.play(q, p, time)
	_witness(q, p, time)
	_crew(q, p, time)


func _packing() -> void:
	var oak := Color("#915231")
	var ledge := Kit.new()
	for i in 5:
		ledge.box(Vector3(0, 1.008, -0.983 + i * 0.266), Vector3(1.136, 0.132, 0.264),
			oak.lightened(0.035 * i), Kit.WOOD)
	ledge.box(Vector3(0, 0.475, -0.445), Vector3(1.03, 0.952, 1.154), oak, Kit.WOOD)
	for s in [-1, 1]:
		ledge.box(Vector3(s * 0.533, 0.841, -0.446), Vector3(0.079, 0.085, 1.173), Goods.OAK, Kit.WOOD)
	ledge.box(Vector3(-3.352, 0.847, 0.78), Vector3(1.253, 0.126, 1.136), oak, Kit.WOOD)
	ledge.box(Vector3(-3.71, 0.387, 0.729), Vector3(0.169, 0.805, 1.027), Goods.OAK, Kit.WOOD)
	# Clear room for the tray along the back lip of the bench.
	bakery.dressing.get_child(0).position = Vector3(-3.106, 0.91, 0.947)
	bakery.dressing.get_child(1).position.z += 0.332
	tray = Goods.make(_counter, "tray")
	tray.scale = Vector3.ONE * 0.828
	Goods.make(tray, "towel").position = Vector3(0.185, 0.034, 0)
	Goods.make(tray, "roll").position = Vector3(-0.236, 0.034, 0.026)
	towel = Goods.make(_counter, "towel")
	Goods.make(_counter, "loaf").position = Vector3(0.385, 0.914, 0.505)
	Goods.make(_counter, "loaf").position = Vector3(0.789, 0.914, 0.831)
	Goods.make(_counter, "bowl").position = Vector3(-2.74, 0.89, -2.432)
	Goods.make(_counter, "dough").position = Vector3(0.025, 0.89, -2.378)
	var till := Vector3(-3.702, 0.913, 0.608)
	ledge.box(till + Vector3.UP * 0.071, Vector3(0.601, 0.144, 0.61), Goods.OAK, Kit.WOOD)
	ledge.box(till + Vector3.UP * 0.318, Vector3(0.48, 0.355, 0.291), Goods.IRON, Kit.STONE)
	ledge.box(till + Vector3(0, 0.399, 0.149), Vector3(0.357, 0.088, 0.027), Goods.BRASS)
	for row in 3:
		for key in 5:
			ledge.box(till + Vector3((key - 2) * 0.08, 0.183 + 0.041 * row, 0.259 - 0.046 * row),
				Vector3(0.045, 0.05, 0.047), Goods.CHINA)
	ledge.build(_counter)


func _entrance() -> void:
	var frame := Kit.new()
	var hinge := Vector3(3.85, 0, -1.02)
	for z in [0, 1.58]:
		frame.box(Vector3(0, 1.48, z), Vector3(0.214, 2.96, 0.146), Goods.OAK, Kit.WOOD)
	frame.box(Vector3(0, 2.917, 0.79), Vector3(0.232, 0.169, 1.801), Goods.OAK, Kit.WOOD)
	frame.lathe(Vector3(-0.16, 2.43, 1.506), [Vector3(0, 0.107, 0.107),
		Vector3(0.156, 0.047, 0.047)], 8, Goods.BRASS)
	frame.box(Vector3(0, 1.51, 2.71), Vector3(0.129, 3.018, 2.139), Color("#966e73"), Kit.STONE)
	var ceiling := Kit.new()
	ceiling.box(Vector3(0, 4.72, 0), Vector3(11.32, 0.145, 8.41), Color("#49302a"), Kit.WOOD)
	ceiling.build(_counter).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	frame.build(_counter, hinge)
	var panel := Kit.new()
	panel.box(Vector3(0, 1.411, 0.79), Vector3(0.096, 2.811, 1.496), Goods.OAK, Kit.WOOD)
	for y in [0.56, 1.46, 2.34]:
		panel.box(Vector3(0, y, 0.79), Vector3(0.139, 0.738, 1.231), Color("#aa5d31"), Kit.WOOD)
	panel.oval(Vector3(-0.119, 0.981, 1.32), Vector3.ONE * 0.084, Goods.BRASS)
	door = panel.build(_counter, hinge)


func _witness(q: int, p: float, t: float) -> void:
	var steady := _step(q, p, -5)
	var slide := _step(q, p, -6)
	var look := _step(q, p, -7)
	var check := _step(q, p, 36)
	var hesitate := _step(q, p, 30)
	tray.position = Vector3(-1.89 - 0.735 * slide, 0.916 + 0.016 * (slide - check), 0.427)
	tray.rotation.z = 0.036 * (slide - check)
	var at := Vector3(-1.91 - 0.614 * slide + 0.18 * hesitate - 0.11 * check, 0, -0.103)
	var lean := 5.0 + 6.0 * (steady - look)
	var nod := -19.0
	var turn := 52.0
	if q < 0:
		nod += 48.0 * (_step(q, p, -4) - look)
		turn -= 52.0 * (_step(q, p, -4) - look)
	elif q < 29:
		var follow := smoothstep(0, 0.23, p)
		if q % 2 == 1:
			follow = 1.0 - follow
		if q == 0:
			follow = 0.0
		nod -= follow * 15.0
		turn += 12.0 * (1.0 - follow)
	else:
		nod += 23.0 * hesitate - 15.0 - 17.0 * _step(q, p, 31) + 55.0 * _step(q, p, 35) - 41.0 * check
		turn -= 45.0 * _step(q, p, 35) - 57.0 * check
	var stride := Worker.walk(p, 0.5) if q == -6 or q == 30 else Vector2.ZERO
	eli.pose(at, 8.0, 0, lean, turn, nod, Vector3.ZERO, 0, stride, t)
	if q == -3 or q == 32:
		eli._mouth.scale.y += 4.7 * Vowels.opening(q, p, t)
	for i in 2:
		var side := 2 * i - 1
		var grip := tray.position + Vector3(side * 0.378, 0.067, -0.093)
		var hand := at + Vector3(side * 0.279, 1.026, 0.367)
		var hold := steady - look + sin(PI * check)
		Duet.reach(eli, i, hand.lerp(grip, hold), 0.49 * hold, 0.224)


func _crew(q: int, p: float, time: float) -> void:
	var working := q <= -11
	var stop := -q - 1.0 + p if q < 0 else 8.0
	if working:
		stop = 0.0
	var turn := 18.0 * (_step(q, p, 30) - _step(q, p, 31))
	for i in CREW.size():
		# Only Ruth keeps moving after the last baker has turned.
		if i > 0 and _watching and stop >= 4.1:
			break
		if working and i == 0:
			continue
		var watch := smoothstep(i * 0.701, 1.27 + i * 0.701, stop)
		var t := lerpf(stop * 1.95, 2.1 + 0.563 * i, watch)
		if working:
			t = time
		var actor := bakery.actor(CREW[i])
		match i:
			0:
				actor.act(Vector3(-3.35, 0, -0.144), "rest", time, 21, 38 * watch + turn, -9 * watch, 0, 1)
				actor.hands(Vector3(-0.295, 1.072, 0.461),
					Vector3(0.214, 1.061 + 0.267 * watch, 0.362))
			1: actor.act(Vector3(-1.458, 0, -1.475), "carry", t, 25, 14 * watch, -9 * watch, 0, 1)
			2: actor.act(Vector3(3.347, 0, -1.742), "sweep", t, -31, -21 * watch, -6 * watch, 0, 1)
			3: actor.act(Vector3(-2.744, 0, -1.788), "stir", t, 176, 0, 0, 0, 0.78)
			4: actor.act(Vector3(-0.094, 0, -1.738), "fold", t, 180, 0, 0, 0, 0.67)
		if i >= 3 and not working:
			actor.rotation.y -= 2.49 * watch
			actor.head.rotation.x -= 0.495 * watch
			actor.chest.rotation.x *= 1 - watch
			actor.head.rotation.y = watch * (0.41 if i == 3 else -0.381)
			var a := actor.left.position - actor.left.basis.y * 0.067
			var b := actor.right.position - actor.right.basis.y * 0.067
			actor.hands(a.lerp(Vector3(-0.15, 0.95, 0.341), watch), b.lerp(Vector3(0.07, 1.03, 0.368), watch))
		actor._smile.visible = working and q + p < -10.227
	_watching = stop >= 4.1


static func _step(q: int, p: float, cue: int) -> float:
	if q == cue:
		return smoothstep(0.025, 0.947, p)
	var after := (q < cue or q >= 0) if cue < 0 else q > cue
	return 1.0 if after else 0.0
