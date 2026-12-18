extends "res://scripts/gameplay/bakery/blocking.gd"

const Winter := preload("res://scripts/gameplay/bakery/winter.gd")
const COMPANY := ["s14", "s14a", "s15", "s15a", "s24", "s24a", "s25", "s25a", "s27", "s27a", "s28", "s28a"]
const TRAY := Vector3(0, BENCH, 0.68)
const TEA := Vector3(-0.99, BENCH, 0.71)
const PAIL := Vector3(-1.46, 0, 1.64)

var winter := Winter.new()


func _init(workplace: Shop) -> void:
	super(workplace)
	shop.add_child(winter)
	shop.props["forest"] = winter
	var bin := Kit.new()
	bin.lathe(Vector3.ZERO, [Vector3(0, 0.184, 0.18), Vector3(0.41, 0.221, 0.22),
		Vector3(0.423, 0.21, 0.21)], 9, Color("#534646"), Kit.WOOD)
	bin.oval(Vector3(0, 0.421, 0), Vector3(0.193, 0.009, 0.193), Color("#241e28"))
	shop.props["discard"] = bin.build(shop)
	var peg := Kit.new()
	peg.box(Vector3(0, 0.96, 0), Vector3(0.061, 1.92, 0.061), Color("#6b3d28"), Kit.WOOD)
	peg.box(Vector3(0, 1.74, 0.068), Vector3(0.31, 0.046, 0.094), Color("#cd9348"))
	peg.box(Vector3(0, 0.047, 0), Vector3(0.56, 0.094, 0.52), Color("#6b3d28"), Kit.WOOD)
	shop.props["peg"] = peg.build(shop)
	var linen := Kit.new()
	for x in [-0.114, 0.114]:
		linen.box(Vector3(x, 1.64, 0.152), Vector3(0.046, 0.294, 0.04), Worker.APRON, Kit.CLOTH)
	linen.box(Vector3(0, 1.09, 0.152), Vector3(0.46, 0.87, 0.05), Worker.APRON, Kit.CLOTH)
	linen.box(Vector3(0, 1.13, 0.185), Vector3(0.5, 0.05, 0.02), Worker.APRON.darkened(0.14), Kit.CLOTH)
	shop.props["hanging"] = linen.build(shop)


func _held_pose(seconds: float) -> float:
	match shot:
		"s03": return 3.7
		"s06": return 5.7 if seconds > 4.8 else 2.0
		"s07": return 4.2
		"s08": return 4.1
		"s09": return 2.76 if seconds > 2.4 else 0.9
		"s10": return 3.45
		"s11": return 0.57
		"s14": return 0.43 if seconds < 1.6 else 3.27
		"s16": return 2.91 if seconds < 3.8 else 5.56
		"s19":
			if seconds < 1.78: return 1.1
			return 2.12 if seconds < 4.65 else 6.2
		"s20": return 7.8
		"s21": return 1.0 if seconds < 3.2 else 4.1
		"s22": return 3.92 if seconds < 6.84 else 7.8
		"s26":
			if seconds < 4.78: return 3.82
			if seconds < 6.3: return 5.4
			return 8.36 if seconds < 11.3 else 11.9
		"s27a": return 1.93
		"s28a": return 0.69
	return 2.12


func _inside(seconds: float) -> void:
	if shot in ["s04", "s05"]:
		lens.follow(Camera.LESSON, BakeryScreenplay.SHOTS.find_key(shot) + t)
	elif shot in BakeryScreenplay.SHOTS.values() and shot not in BakeryScreenplay.MEMORIES:
		lens.follow(Camera.FIRST_DAY, BakeryScreenplay.SHOTS.find_key(shot) + t)
	if shot in COMPANY:
		_company()
		return
	match shot:
		"s02": _welcome()
		"s03": _reveal()
		"s04", "s05", "s13", "s16", "s17": _lesson()
		"s06", "s07", "s08": _woodland()
		"s10", "s11", "s12": _first_job()
		"s18", "s19", "s20", "s21", "s22", "s23", "s26": _order(seconds)
		"s29": _tomorrow()
		"s30": _coda()


func _welcome() -> void:
	_crew("ruth")
	shop.aim(Vector3(-0.24, 1.63, 3.94), Vector3(0, 1.23, 0.06), 31)
	var ruth := _pose("ruth", -0.55, 0.02, "point" if line == 3 else "talk", 26, 12)
	var eli := _pose("eli", 0.52, 0.02, "talk" if speaker == "eli" else "listen", -31, -17)
	eli.apron.visible = line == 3 and progress > 0.33
	var take := smoothstep(0.55, 1.83, t)
	var card := Vector3(-0.21 + 0.49 * take, 1.184 - 0.044 * take, 0.449)
	shop.prop("card", "ticket", card, Vector3(-14, 5, -14))
	_hand(eli, card + Vector3.RIGHT * 0.069, false)
	if line < 3:
		_hand(ruth, card - Vector3.RIGHT * 0.098, true)
	shop.prop("order_book", "ledger", Vector3(-0.82, BENCH, 0.71))
	if line == 3 and progress > 0.48:
		shop.prop("docket", "ticket", Vector3(-0.41, BENCH, 0.61))


func _reveal() -> void:
	var lift := smoothstep(0.26, 1.88, t)
	var settle := smoothstep(1.88, 3.61, t)
	var eye := Vector3(-0.14, 1.43, 2.02).lerp(Vector3(-0.08, 1.76, 3.63), lift)
	var target := Vector3(-0.68, 1.079, 0.55).lerp(Vector3(-0.48, 1.99, 0.05), lift)
	shop.aim(eye.lerp(Vector3(0, 1.94, 4.96), settle),
		target.lerp(Vector3(0, 1.39, 0), settle), 32 + settle * 4.0)
	var tap := smoothstep(0.73, 0.92, progress) if line == 8 else 0.0
	var lead := _pose("slender", -0.71, 0.02, "knead" if t < 1.5 else "talk",
		12, 28 * lift, 5 + 10 * lift, 0.56)
	if t >= 1.5:
		var courtesy := smoothstep(1.46, 2.26, t) * (1.0 - 0.58 * smoothstep(4.0, 6.0, t))
		_players["slender"].lean(23 * courtesy, 8 * courtesy, -14 * courtesy)
		_hand(lead, Vector3(-0.89, 1.04, 0.51), false)
		_hand(lead, Vector3(-0.35, 1.13, 0.58).lerp(Vector3(0.2, 1.46, 0.37), courtesy), true)
	var reaction := "surprise" if line == 5 else "listen"
	_pose("eli", 0.76, 0.02, "talk" if speaker == "eli" and line != 5 else reaction,
		-19, -19, 8 - lift * 31)
	if line == 8:
		_hand(lead, Vector3(-0.26, 1.24 - tap * 0.282, 0.54), true)
	_dough("master", -0.7, 0.54, 1.0 - lift)
	_crew()


func _lesson() -> void:
	if shot == "s13":
		_crew("ruth")
		_pose("ruth", -2.84, -1.2, "sweep", 15, 11, 4)
		_bakers("wave" if t > 1.7 and t < 3.76 else "knead", "roll")
		return
	_crew()
	if shot == "s16":
		var lift := smoothstep(0, 2, t) - smoothstep(3.2, 4.91, t)
		var stop := smoothstep(2.54, 3.1, t)
		var sack := Vector3(0.25, BENCH + 0.27 * lift, 0.53)
		shop.prop("mishap", "sack", sack, Vector3(0, 0, -66 * lift))
		var eli := _pose("eli", 0.72, 0.02, "pour" if t < 2.68 else "surprise", -11, -17, 9)
		var lead := _pose("slender", -0.68, 0.02, "point", 10, 9, 13)
		_players["slender"].lean(8 * stop, 16 * lift, -14 * lift)
		_hand(lead, Vector3(-0.9, 1.04, 0.55), false)
		var wipe := smoothstep(3.5, 4.05, t) - smoothstep(4.7, 5.26, t)
		var cheek := eli.head.to_global(Vector3(0.14, 0.13, 0.24))
		_hand(eli, Vector3(1.07, 1.13 + 0.51 * lift, 0.32).lerp(cheek, wipe), true)
		_hand(eli, sack + Vector3(0.144, 0.21, 0), false)
		_hand(lead, Vector3(-0.41, 1.21, 0.47).lerp(sack + Vector3(-0.104, 0.16, 0), stop), true)
		_dough("pupil", 0.83)
		_puff(Vector3(0.74, 1.18, 0.53), (t - 2.35) / 1.11, 1.8)
		return
	var lag := 0.13 if shot == "s17" else 0.6
	var actions := ["knead", "fold", "roll", "knead"]
	_bakers(actions[floori(t / 1.2) % 4], actions[floori(maxf(t - lag, 0) / 1.2) % 4], lag)
	if shot == "s04":
		shop.sun.light_energy *= 0.48 + 0.52 * smoothstep(0, 7.8, t)
	if shot == "s17" and t > 7.56:
		_pose("slender", -0.79, 0.02, "listen", 12, 24, 15 + 6 * sin((t - 7.56) * 4))


func _woodland() -> void:
	shop.room.hide()
	shop.bench.hide()
	shop.dressing.hide()
	winter.show()
	winter.frame(shot, t)
	shop.camera.environment.background_color = Color("#8886a4")
	shop.camera.environment.ambient_light_color = Color("#9cadd5")
	shop.sun.light_color = Color("#becdef")
	shop.sun.light_energy = 0.6
	shop.fill.light_color = Color("#8189c7")
	lens.follow(Camera.WINTER, BakeryScreenplay.SHOTS.find_key(shot) + t)
	match shot:
		"s06":
			var sink := smoothstep(4, 8, t)
			var step := smoothstep(7.8, 10.0, t)
			_pose("past", -0.91 - 0.65 * step, -0.14, "rest", 51 - 35 * step, 31 - 25 * sink, 3 + 17 * sink)
		"s07":
			var regret := smoothstep(0.25, 3.71, t)
			shop.actor("past").seated = regret
			var past := _pose("past", -1.56, -0.14, "bow", 16, 6, 19 + 12 * regret, 0.76 * regret)
			past.hands(Vector3(-0.25, 0.99 - 0.54 * regret, 0.21 + 0.62 * regret),
				Vector3(0.26, 0.99 - 0.51 * regret, 0.17 + 0.58 * regret))
		"s08":
			var rise := smoothstep(0.0, 1.1, t)
			var step := smoothstep(1.0, 1.87, t)
			shop.actor("past").seated = 1.0 - rise
			var past := _pose("past", -1.56 + 0.31 * t * step, -0.14 - 0.72 * (t - 1.0) * step,
				"walk", 16 + 149 * smoothstep(0.6, 1.96, t), 2, 24 - 21 * rise, step)
			past.chest.rotation.x += 0.45 * (1.0 - rise)


func _first_job() -> void:
	if shot == "s12":
		shop.aim(Vector3(0.17, 2.28, 4.68), Vector3(0, 1.35, 0.16), 36)
		_pose("ruth", 0.68, 0.02, "point" if t < 4.4 else "knead", -8, -21, 8)
		_pose("slender", -0.79, 0.02, "bow" if t > 2.3 and t < 4.41 else "knead",
			3, -13, 17, 0.6)
		_dough("master", -0.79)
		_dough("pupil", 0.68)
		shop.prop("bad_pan", "tray", Vector3(-0.06, BENCH, 1.06), Vector3.ZERO, 0.78)
		shop.prop("burnt", "burnt", Vector3(-0.06, 0.95, 1.06))
		return
	shop.bench.hide()
	shop.dressing.hide()
	shop.sun.light_color = Color("#b7bde6")
	shop.sun.light_energy = 0.69
	var first := shot == "s10"
	var sweep_in := 0.0 if first else smoothstep(0.0, 3.21, t)
	shop.aim(Vector3(-0.22 + 1.21 * sweep_in, 1.74 - 0.65 * sweep_in, 4.98 + 0.81 * sweep_in),
		Vector3(-0.27 * sweep_in, 1.32 - sweep_in * 0.11, 0), 36 + 2 * sweep_in, -0.05 * sweep_in)
	if first:
		var offer := smoothstep(0.7, 4.51, t)
		var at := Vector3(0.31 - 0.59 * offer, 0.34 + 0.055 * sin(offer * PI), 0.4)
		shop.prop("first_broom", "broom", at)
		var ruth := _pose("ruth", 0.62, 0, "present" if t < 4.71 else "listen", -43, -12, -18)
		var lead := _pose("past", -0.66, 0, "bow", 32, 8, 13, 0.52)
		lead.hands(lead.to_local(at + Vector3.UP), lead.to_local(at + Vector3.UP * 0.76))
		if offer < 0.96:
			_hand(ruth, at + Vector3.UP * 0.61, false)
		return
	var sweep := sin(t * TAU / 2.28) * (1.38 - 0.69 * smoothstep(3.76, 5.1, t))
	var put := smoothstep(7.14, 9.25, t)
	var start := Vector3(-0.69 + sweep * 0.63, 0.005, 0.72)
	var foot := start.lerp(Vector3(2.78, 0, -1.98), put)
	var broom := shop.prop("first_broom", "broom", foot, Vector3(-12, 0, -16 * sweep * (1 - put)))
	var senior := _pose("past", -0.65 + 0.28 * sweep + put * 2.97, -2.33 * put, "bow",
		13 * sweep, 3, 14, (1.13 + 0.15 * absf(sweep)) * (1 - put))
	senior.hands(senior.to_local(broom.to_global(Vector3.UP * 0.86)),
		senior.to_local(broom.to_global(Vector3.UP * 1.17)))
	_puff(foot, fmod(t, 1.14) * 1.42 * (1 - put))


func _company() -> void:
	chorus = true
	var finale := shot in ["s27", "s27a", "s28", "s28a"]
	var second := shot in ["s24", "s24a", "s25", "s25a"]
	var face_eli := shot in ["s15a", "s24a", "s25a", "s27a", "s28a"]
	var work := shot in ["s14", "s14a", "s27"]
	var time := t if shot != "s28a" else minf(t, 0.69)
	t = time
	beat = t / 0.59
	var accent := smoothstep(0, 0.53, time)
	var pose := "cheer" if finale else "present"
	var energy := 1.06 if finale else 0.76
	shop.sun.light_energy += (0.49 if finale else 0.21) * accent
	for i in CREW.size():
		var act := pose
		if work:
			act = ["wave", "stir", "tray", "sweep", "present"][i]
		if shot == "s25" and i == 0:
			act = "wave"
		var turn := 19.0 * signf(0.79 - STATIONS[i]) if face_eli else 2.0
		if shot == "s15":
			turn = 21 - 43 * smoothstep(1.4, 2.5, t)
		if shot == "s28":
			turn = 24 * signf(0.79 - STATIONS[i]) * smoothstep(0.72, 1.11, t)
		var shift := 0.115 * sin(PI * beat * 0.5 - i * 0.18)
		if shot in ["s27", "s27a"]:
			shift += [-0.03, -0.16, -0.08, 0.46, 0.2][i]
		var actor := _station(i, act, turn, -8 * accent + 4 * sin(t * 5.23), energy,
			shift, -1.72 + (i * 0.146 if shot == "s25" else 0.0))
		if work and i == 4:
			shop.prop("fold", "towel", actor.right.global_position)
	var lead := _pose("slender", -0.79, 0.02, "knead" if work and not finale else pose,
		5, 15 if face_eli else 0, -4 + 4 * sin(t * 5.23), energy)
	if shot == "s14":
		var call := smoothstep(0.0, 0.43, t) - smoothstep(1.75, 2.57, t)
		_players["slender"].lean(-18 * call, 9 * call, -6 * call)
		lead.head.rotation.z += 0.25 * call
		_hand(lead, lead.left.global_position.lerp(Vector3(-1.42, 1.85, 0.36), call), false)
		_hand(lead, lead.right.global_position.lerp(Vector3(0.13, 2.56, 0.17), call), true)
	if finale:
		_finale()
	elif second:
		_packing()
	elif shot == "s15":
		var take := smoothstep(0.38, 2.77, t)
		var at := TRAY + Vector3(0.38 - 0.76 * take, 0.16, -0.21)
		var eli := _pose("eli", 0.64, 0.02, "tray", -26, -9, 9)
		shop.prop("proof", "tray", at)
		for i in 6:
			shop.prop("raw%d" % i, "dough", at + Vector3(-0.31 + i % 3 * 0.31, 0.04,
				-0.12 + floori(i / 3.0) * 0.24), Vector3.ZERO, 0.46)
		_hand(lead, at - Vector3.RIGHT * 0.44, true)
		_hand(eli, at + Vector3.RIGHT * 0.44, false)
	else:
		var act := "check" if shot == "s15a" else "knead"
		if shot == "s14" and t < 1.26:
			act = "surprise"
		_pose("eli", 0.79, 0.02, act, -3, 22 * sin(t * 3.7), 5)
		_dough("master", -0.79)
		_dough("pupil", 0.79)
		if shot == "s15a":
			shop.prop("docket", "ticket", Vector3(1.15, BENCH, 0.54))


func _slot(i: int) -> Vector3:
	return TRAY + Vector3((i % 6 - 2.5) * 0.21, 0.044, -0.129 if i < 6 else 0.129)


func _rolls(count: int, pack := 0.0) -> void:
	shop.prop("order_tray", "tray", TRAY, Vector3.ZERO, 1.37)
	for i in count:
		var lift := clampf(pack - i, 0, 1)
		if lift == 1.0:
			continue
		var at := _slot(i).lerp(Vector3(0.96, BENCH + 0.5, 0.57), lift)
		at.y += 0.397 * sin(lift * PI)
		shop.prop("roll%d" % i, "roll", at, Vector3.ZERO, 1.08)


func _order(seconds: float) -> void:
	shop.dressing.hide()
	var eli := _pose("eli", 0.68, 0.02, "check", -12, -17, 18)
	var lead := _pose("slender", -0.79, 0.02, "listen", 12, 15, 21)
	shop.prop("book", "ledger", Vector3(1.3, BENCH, 0.98))
	shop.prop("bag", "bag", Vector3(0.96, BENCH, 0.54))
	var spare := shot in ["s18", "s19", "s20", "s21"]
	shop.prop("plate", "saucer", TEA)
	if spare:
		var at := TEA + Vector3.UP * 0.044
		if shot == "s18":
			var place := smoothstep(0.31, 1.94, t)
			at.y += 0.36 * (1.0 - place)
			_hand(lead, at + Vector3.UP * 0.083, false)
		shop.prop("tea_roll", "roll", at, Vector3.ZERO, 1.08)
	match shot:
		"s18":
			_rolls(12)
			var customer := _pose("customer", -2.33, -1.93 + 1.16 * smoothstep(0, 5.67, t), "walk", 19, 15)
			_basket("linen", customer.left.global_position)
			var glance := smoothstep(1.31, 2.24, t) - smoothstep(4.03, 5.01, t)
			eli = _pose("eli", 0.67, 0.04, "check", -5, -51 * glance, 13 - 17 * glance)
			_hand(eli, Vector3(1.16, 1.067 + 0.06 * sin(t * 8), 0.84), true)
		"s19":
			_rolls(11)
			_drop(seconds, lead, eli)
		"s20", "s26":
			var full := shot == "s26"
			var pack := clampf((t - 5.61) * 2.13, 0, 12) if full else 0.0
			_rolls(12 if full else 11, pack)
			var i := mini(floori(t * (2.52 if full else 1.27)), 11 if full else 10)
			var at := _slot(i) + Vector3.UP * 0.18
			if not full:
				_hand(lead, at, true)
				if t > 8.9:
					_hand(eli, Vector3(1.15, 1.08, 0.84), true)
			elif pack > 0:
				var fill := _slot(mini(floori(pack), 11)).lerp(Vector3(0.96, 1.42, 0.57), fmod(pack, 1))
				fill.y += 0.397 * sin(fmod(pack, 1) * PI)
				_hand(eli, fill + Vector3.UP * 0.11 if pack < 12 else Vector3(0.92, 1.41, 0.55), false)
			elif t < 4.78:
				_hand(eli, at, false)
			else:
				_hand(eli, Vector3(1.16, 1.066, 0.87), true)
		"s21":
			_rolls(11)
			_pose("ruth", -0.09, -0.86, "listen", 32, 7, 7)
			var amend := smoothstep(2.8, 3.38, t)
			eli = _pose("eli", 0.69, 0.03, "check" if amend > 0.8 else "heart",
				-46 + 51 * amend, -26 + 42 * amend, 16 * amend)
			if amend > 0.5:
				_hand(eli, Vector3(1.13 + sin(t * 8) * 0.074, 1.06, 0.89), true)
		"s22":
			_rolls(11)
			var give := smoothstep(0.62, 3.51, t)
			var place := smoothstep(4.82, 6.84, t)
			var accept := smoothstep(3.26, 4.49, t)
			var pause := smoothstep(1.85, 2.53, t) - smoothstep(2.57, 3.21, t)
			var plate := TEA.lerp(Vector3(0, 1.22, 0.58), give).lerp(TEA, smoothstep(5.21, 7.5, t))
			shop.prop("plate", "saucer", plate)
			var roll := TEA.lerp(Vector3(0, 1.22, 0.58), give)
			roll = (roll + Vector3.UP * 0.044).lerp(_slot(11), place)
			roll.y += sin(PI * place) * 0.17
			shop.prop("tea_roll", "roll", roll, Vector3.ZERO, 1.08)
			_players["slender"].lean(12 * give, 11 * give, -9 * give)
			_grip(lead, plate, 0.16, 0.02)
			_hand(eli, Vector3(0.48 - 0.16 * pause, 1.18 + 0.13 * pause, 0.38).lerp(
				roll + Vector3(0.08, 0.081, 0.0), accept), false)
		"s23":
			_rolls(12)
			_pose("slender", -0.8, 0.02, "present" if t < 6.84 else "pack", 14, 4, 23)
			_pose("eli", 0.73, 0.02, "listen", -22, -15, -18)


func _drop(seconds: float, lead: Worker, eli: Worker) -> void:
	var snap := smoothstep(0.43, 1.04, t)
	var descend := smoothstep(1.26, 1.97, t)
	var lift := smoothstep(2.97, 3.67, t)
	var discard := smoothstep(3.62, 4.65, t)
	var floor_at := Vector3(-0.87, 0.02, 1.61)
	var roll := _slot(11).lerp(Vector3(0.09, 0.984, 1.38), snap)
	roll = roll.lerp(floor_at, descend * descend)
	roll.y += 0.087 * maxf(0, sin((t - 1.97) * PI / 0.36)) if t > 1.97 and t < 2.33 else 0.0
	roll = roll.lerp(Vector3(-0.86, 0.67, 1.79), lift).lerp(PAIL + Vector3.UP * 0.39, discard)
	if seconds < 4.65:
		shop.prop("dropped", "roll", roll, Vector3(0, 145 * descend, 360 * descend), 1.08)
	shop.prop("discard", "", PAIL)
	_hand(eli, Vector3(0.56 + snap * 0.277, 1.017 + 0.23 * snap, 0.74), false)
	if t >= 1.15 and t < 5.41:
		var reach := smoothstep(1.15, 2.84, t) - smoothstep(4.65, 5.41, t)
		lead.seated = 0.76 * reach
		lead = _pose("slender", -0.79 - 0.37 * reach, 0.02 + 1.41 * reach,
			"bow", 37 - 110 * discard, 0, 13, (1.34 - 0.52 * lift) * reach)
		roll = lead.right.global_position.lerp(roll, smoothstep(2.35, 2.97, t) - smoothstep(4.64, 5, t))
		_hand(lead, roll + Vector3.UP * 0.097, true)
	if t >= 5.08:
		_pose("eli", 0.68, 0.02, "surprise", -24, -17, 14)


func _packing() -> void:
	shop.dressing.hide()
	_rolls(12)
	shop.prop("plate", "saucer", TEA)
	shop.prop("bag", "bag", Vector3(0.93, BENCH, 0.56))
	shop.prop("docket", "ticket", Vector3(1.15, BENCH, 0.93))
	var eli := _pose("eli", 0.73, 0.02, "pack" if shot == "s24" else "check", 0, -8, 12)
	if shot == "s25a":
		eli = _pose("eli", 0.39, 0.02, "check", -19, -16, 17)
		_hand(eli, _slot(0) + Vector3.UP * 0.149, false)
	else:
		_hand(eli, Vector3(0.96, 1.365, 0.52), true)
	if shot in ["s25", "s25a"]:
		var enter := smoothstep(0.18, 4.0, t) if shot == "s25" else 1.0
		var woman := _pose("customer", -3.26 + enter * 0.68, -3.3 + 3.84 * enter, "walk", 4 + 64 * enter, 6)
		_basket("linen", woman.left.global_position)
		shop.prop("sign", "ticket", Vector3(-3.58, 1.88, -3.55), Vector3(90, 180 * enter, 0), 2.8)


func _finale() -> void:
	shop.dressing.hide()
	shop.prop("order_tray", "tray", TRAY, Vector3.ZERO, 1.37)
	if shot in ["s27", "s27a"]:
		var approach := smoothstep(0.19, 3.1, t) if shot == "s27" else 1.0
		var give := smoothstep(0.12, 1.81, t) if shot == "s27a" else 0.0
		var eli := _pose("eli", 0.79 + 0.29 * approach, 0.02, "hold", 18 + 12 * approach, 16, 8)
		var bag := Vector3(eli.position.x + 0.18 + 0.26 * give, 1.067 - 0.128 * give, 0.47 + give * 0.55)
		shop.prop("bag", "bag", bag)
		_grip(eli, bag, 0.159, 0.21)
		if shot == "s27a":
			var woman := _pose("customer", 1.93, 1.57, "catch", -123, -7, 14 * give)
			if give > 0.24:
				_grip(woman, bag, 0.155, 0.116)
			_basket("linen", woman.left.global_position)
		return
	var fold := smoothstep(0, 1.52, t) if shot == "s28" else 1.0
	var eli := _pose("eli", 0.82, 0.02, "pack", 0, -13, 5 - 15 * fold)
	var cloth := Vector3(0.93, BENCH + fold * 0.26, 0.62 - fold * 0.18)
	shop.prop("fold", "towel", cloth, Vector3(-78 * fold, 0, 0))
	_grip(eli, cloth, 0.175)


func _tomorrow() -> void:
	_crew()
	shop.dressing.hide()
	_pose("slender", -0.79, 0.02, "cup", 18, 12, 8 + 14 * smoothstep(0.1, 1.18, t))
	_pose("eli", 0.79, 0.02, "listen", -15, -12, -17)
	shop.prop("plate", "saucer", TEA)
	shop.prop("fold", "towel", Vector3(0.95, BENCH, 0.6))


func _coda() -> void:
	shop.dressing.hide()
	var peg := Vector3(1.41, 0, -0.27)
	shop.prop("peg", "", peg)
	if line >= 5:
		shop.prop("hanging", "", peg)
	shop.prop("bell", "", Vector3(-1.43, BENCH, 0.88))
	shop.prop("plate", "saucer", Vector3(0.09, BENCH, 0.59))
	shop.prop("goodnight", "mug", Vector3(-1.1, BENCH, 0.51))
	shop.aim(Vector3(0.21, 1.96, 4.69), Vector3(0, 1.37, 0), 37)
	if line > 5:
		shop.aim(Vector3(-0.66, 1.41, 2.69), Vector3(-1.18, 1.06, 0.64), 31)
		return
	var take := smoothstep(1, 3.2, t)
	var wipe := smoothstep(4.15, 6.81, t)
	_pose("slender", -1.15, 0.02, "talk" if speaker == "slenderman" else "listen", 12, 16, 21)
	var ruth := _pose("ruth", -0.29, -0.26, "talk", 25, 14, 6)
	var eli := _pose("eli", 0.64, 0.01, "pack" if wipe > 0 else "listen", -22, -21, -6)
	if line <= 2:
		var card := Vector3(-0.026 + take * 0.36, 1.26 - take * 0.09, 0.32)
		shop.prop("card", "ticket", card, Vector3(-36, 0, 0))
		_hand(ruth, card - Vector3.RIGHT * 0.1, true)
		_hand(eli, card + Vector3.RIGHT * 0.105, false)
	var towel := Vector3(0.87, 1.07, 0.59).lerp(Vector3(0.084, 0.972, 0.59), wipe)
	towel.x += 0.097 * sin(t * 9) * wipe
	shop.prop("fold", "towel", towel, Vector3.ZERO, 0.69)
	_hand(eli, towel + Vector3.UP * 0.084, false)
	if line == 5:
		_hand(eli, (peg + Vector3(0.0, 1.76, 0.19)).lerp(eli.right.global_position, progress), true)
	eli.apron.visible = line < 5
