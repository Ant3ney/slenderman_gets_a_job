extends "res://scripts/gameplay/bakery/blocking.gd"

const CLOCK := Vector3(-2.45, 2.61, -3.32)
const LAST_BATCH := Vector3(1.08, BENCH, 0.65)
const SHIFTS := ["knead", "fold", "roll", "pack"]


func _init(workplace: Shop) -> void:
	super(workplace)
	var clock := Kit.new()
	var axis := Vector3(PI / 2, 0, 0)
	clock.lathe(Vector3.ZERO, [Vector3(-0.043, 0.313, 0.313), Vector3(0, 0.313, 0.313)], 16,
		Color("#452e2b"), Kit.WOOD, axis)
	clock.lathe(Vector3.ZERO, [Vector3(0, 0.269, 0.269), Vector3(0.017, 0.269, 0.269)], 16,
		Color("#ffe3b1"), Kit.CLOTH, axis)
	for i in 12:
		var a := TAU * i / 12
		clock.box(Vector3(-0.234 * sin(a), 0.234 * cos(a), 0.022), Vector3(0.021, 0.058, 0.016),
			Color("#452e2b"), Kit.PLAIN, Vector3(0, 0, a))
	shop.props["clock"] = clock.build(shop)
	for i in 2:
		var hand := Kit.new()
		var h := 0.117 - i * 0.051
		hand.box(Vector3(0, h, 0), Vector3(0.021, h * 2.3, 0.012), Color("#412623"))
		shop.props["hand%d" % i] = hand.build(shop)
	var stool := Kit.new()
	stool.lathe(Vector3.ZERO, [Vector3(0.501, 0.253, 0.253), Vector3(0.555, 0.26, 0.26)],
		9, Color("#9a5b30"), Kit.WOOD)
	for i in 3:
		var a := TAU * i / 3
		stool.box(Vector3(cos(a) * 0.18, 0.262, sin(a) * 0.18),
			Vector3(0.056, 0.522, 0.056), Color("#603520"), Kit.WOOD)
	shop.props["stool"] = stool.build(shop)


func _inside(_seconds: float) -> void:
	var opening := shot.begins_with("rt")
	chorus = not opening and shot != "r15"
	var hour := 4.75
	if shot in ["r14", "r14a", "r14b", "r15"]:
		hour = 18.74 if shot == "r15" else 18.3
		shop.room.stock.hide()
	elif shot.begins_with("r12-") or shot == "r13":
		hour = 16.5
	elif not opening:
		hour = 5.0 + (MorningRushScreenplay.SHOTS.find_key(shot) + t) / 20.0
	_daylight(hour)
	if opening:
		_morning()
	elif shot.begins_with("r12-"):
		_quiet()
	elif shot in ["r13", "r14", "r14a", "r14b", "r15"]:
		_finish()
	else:
		_shift()


func _daylight(hour: float) -> void:
	var noon := smoothstep(5, 9, hour) - smoothstep(14, 17, hour)
	var dusk := smoothstep(16.0, 18.71, hour)
	shop.sun.light_color = Color("#ffc181").lerp(Color("#ffe9c9"), noon).lerp(Color("#ff935c"), dusk)
	shop.sun.light_energy = 1.21 + 0.17 * noon - 0.33 * dusk
	shop.fill.light_color = Color("#ffd8cd").lerp(Color("#b6a3f0"), dusk)
	shop.prop("clock", "", CLOCK)
	for i in 2:
		shop.prop("hand%d" % i, "", CLOCK + Vector3.BACK * (0.031 + i * 0.014),
			Vector3(0, 0, -hour * (360 if i == 0 else 30)))
	shop.prop("bell", "", Vector3(-1.43, BENCH, 0.88))


func _morning() -> void:
	_wide()
	match shot:
		"rt02":
			var arrive := smoothstep(0.38, 3.73, t)
			_pose("eli", 3.27 - 2.44 * arrive, -0.94 + 0.94 * arrive,
				"walk" if arrive < 1 else "listen", -83 + arrive * 56, 2, 6).apron.visible = line > 4
			_pose("slender", -0.78, 0.02, "listen", 13, 14, 14)
			for i in CREW.size():
				_station(i, "talk" if CREW[i] == speaker else JOBS[i], 8, 7)
			_dough("master", -0.78)
			shop.prop("tea", "mug", Vector3(-0.28, BENCH, 0.59))
		"rt03":
			shop.aim(Vector3(-0.19, 1.79, 4.5), Vector3(0, 1.36, 0.07), 36)
			_pose("ruth", -0.99, 0, "present" if speaker == "ruth" else "listen", 28, 7)
			_pose("eli", 0.0, 0, "talk" if speaker == "eli" else "listen", -12, -21)
			_pose("slender", 1.11, -0.21, "cup", -19, -11, 23)
			for i in 2:
				shop.prop("tea%d" % i, "mug", Vector3(-0.91 + 0.8 * i, BENCH, 0.53))
			shop.prop("pastry", "spare", Vector3(-0.42, BENCH, 0.88))
		"rt04":
			_conversation()
			shop.prop("stool", "", Vector3(1.89, 0, 1.62), Vector3(0, 9, 6.6 * sin(5 * t)))
		"rt05":
			var notice := smoothstep(0, 1.12, t)
			_line(4, Vector3(-2.52, 0, -3.15), Vector3(-0.74, 0, 0), 8)
			_pose("slender", -0.68, 0.01, "point", -17 * notice, -31 * notice, 5)
			_pose("eli", 0.86, 0.01, "pack", -21, -22 * notice, 2)
			shop.prop("towel", "towel", Vector3(0.75, BENCH, 0.54))
			_dough("master", -0.68)
			shop.aim(Vector3(-0.39, 1.79, 4.91), Vector3(-0.57, 1.41, -0.43), 36)
		"rt07", "rt12":
			_crew()
			var order := shot == "rt07"
			_pose("slender", -0.79, 0.02, "present" if order else "listen", 8,
				-21 if line <= 22 else 24, 9)
			_pose("eli", 0.79, 0.02, "listen" if order else "flour", -9, -21, -3)
			_dough("master", -0.79)
			_dough("pupil", 0.79)
			if not order:
				_puff(Vector3(0.79, 1.13, 0.55), fmod(t, 1.61))
				_bags(2)
		"rt08", "rt09":
			var fold := shot == "rt09"
			var action := "fold" if fold else "knead"
			_bakers(action, action, 0.32)
			if fold:
				_crew()
				shop.props["master"].rotation.y = smoothstep(0.71, 1.44, fmod(t, 2.53)) * PI / 2
			shop.aim(Vector3(0.18, 2.16, 4.26), Vector3(0, 1.4, 0.19), 36)
		"rt10":
			var take := smoothstep(0, 0.96, progress) if line == 32 else 1.0
			var at := Vector3(0.26 - 0.67 * take, BENCH + 0.037, 0.56)
			shop.prop("lesson", "tray", at)
			_proof(at)
			_pose("slender", -0.24, -0.76, "listen", 12, 17, 22)
			var eli := _pose("eli", 0.75, 0.01, "tray", -31, -9, 17)
			var tomas := _pose("tomas", -1.03, 0.01, "tray", 29, 7, 16)
			if line <= 32:
				_hand(eli, at + Vector3.RIGHT * 0.449, false)
			_hand(tomas, at - Vector3.RIGHT * 0.449, true)
		"rt11":
			_pose("slender", -0.86, 0.02, "point", 16, 9, 19)
			_pose("june", 1.22, 0.02, "pack", -17, -8, 13)
			var checker := _pose("eli", 0.16, 0.02, "check", -5, 6, 16)
			shop.prop("slip", "ticket", Vector3(-0.56, BENCH, 0.62))
			shop.prop("lesson", "tray", Vector3(0.15, BENCH, 0.61))
			shop.prop("open", "bag", Vector3(1.0, BENCH, 0.62))
			for i in 6:
				var roll := Vector3(-0.18 + i % 3 * 0.317, BENCH + 0.034, 0.51 + floori(i / 3.0) * 0.197)
				shop.prop("sample%d" % i, "roll", roll)
				if line == 38 and mini(floori(progress * 6), 5) == i:
					_hand(checker, roll + Vector3.UP * 0.153, true)


func _conversation() -> void:
	_wide(36)
	var closing := shot == "r15"
	var group := ["ruth", "slender", "eli", "nora", "tomas", "ben", "june"]
	var speaker_index := group.find("slender" if speaker == "slenderman" else speaker)
	for i in group.size():
		var who: String = group[i]
		var turn := 16.0 * signf(speaker_index - i)
		var drink := "drink" if i == 5 else "cup"
		var action := "talk" if speaker_index == i else drink
		if closing:
			action = "toast" if i in [1, 2] else "sit" if i in [3, 4] else drink
		var x := (i - 3) * 0.94
		if closing:
			x = [-2.34, -0.81, 0.81, -2.09, 0.0, 2.12, 2.35][i]
		var z := -1.79 if closing and i in [3, 4, 5] else -0.27
		_pose(who, x, z, action, -6 * x, turn, 6, 0.66 + 0.32 * sin(t * 1.55))
	if closing:
		shop.prop("kettle", "kettle", Vector3(-1.87, BENCH, 0.62))
		shop.prop("pastry", "spare", Vector3(0.0, BENCH, 0.74))
	else:
		_dough("master", -0.79)
		_dough("pupil", 0.79)


func _tickets(count: int) -> void:
	for i in count:
		shop.prop("clip%d" % i, "ticket", Vector3(0.48 + i * 0.26, 0.815, 1.363),
			Vector3(90.0, 0, 6 * sin(t * 3 + i)), 1.19)


func _bags(count: int) -> void:
	for i in count:
		shop.prop("pack%d" % i, "bag", Vector3(1.27 + 0.32 * i, BENCH, 0.65))


func _proof(at: Vector3) -> void:
	for i in 8:
		shop.prop("proof%d" % i, "dough", at + Vector3((i % 4 - 1.5) * 0.222, 0.083,
			-0.092 + floori(i / 4.0) * 0.187), Vector3.ZERO, 0.45)


func _shift() -> void:
	_wide(35)
	match shot:
		"r01":
			var cue := clampf(t * 2, 0, 3.99)
			var rise := 0.46 + 0.14 * floorf(cue) + 0.22 * sin(fmod(cue, 1) * PI)
			_wide(33 if t < 0.17 else 36)
			for i in CREW.size():
				var actor := _station(i, "cheer", 0, -8 * rise, rise)
				if i == 1:
					var bowl := actor.to_global(Vector3(0, 0.94 + rise * 0.37, 0.47))
					shop.prop("bowl", "bowl", bowl)
					_grip(actor, bowl, 0.18)
				elif i == 2:
					_tray(actor, "tray", rise * 0.31)
			_pose("slender", -0.79, 0.02, "cheer", 8, 0, -13 * rise, rise)
			_pose("eli", 0.79, 0.02, "surprise" if t < 2.35 else "knead", -3, -27, -9 * rise)
			_dough("master", -0.79)
			_dough("pupil", 0.79)
		"r02", "r04", "r07", "r10":
			_relay()
		"r03":
			_line(3 + int(t > 2.6), Vector3(-3.31, 0, -2.8), Vector3(-0.6, 0, 0.33), 19)
			_crew("ruth")
			_bakers("point", "knead")
			shop.aim(Vector3(-0.31, 2.29, 5.96), Vector3(-0.45, 1.23, -0.11), 36)
			_station(0, "wave" if t > 2.51 else "present", 16, 0.0, 1.0, 0.22, -1.25)
			_tickets(3 + int(t > 1.1) + int(t > 1.33) + int(t > 1.5))
		"r05", "r08":
			_trays()
		"r06", "r09":
			_mix()


func _relay() -> void:
	var early := shot == "r02"
	var rush := shot == "r07"
	var late := shot == "r10"
	var end := 20.0 if early else 23.75 if rush else 31.75 if late else 25.75
	var lift := smoothstep(end - 5.0, end - 3.83, t)
	var shift: String = SHIFTS[floori(t * 1.5) % 4]
	var role := "present" if lift > 0.5 and not early else shift
	var side := -0.79 if rush else 0.67 if late else 0.0
	_wide(35 if early else 36 if rush else 35.5, side, 1.77 if rush else 2.14)
	_bakers(role, shift)
	_tickets(2 if early else 4 if rush else 5)
	var arrivals := 1 + int(t > end - 4) + int(t > end - 2)
	_line(arrivals, Vector3(-3.72, 0, -2.92), Vector3(-0.71, 0, 0.28), 28)
	var gesture := lift > 0.5 and not early
	_station(0, "wave" if gesture else "point", -12, -4)
	_station(1, "present" if gesture else "stir", 14, 8)
	var carry := _station(2, "present" if gesture else "hold", 12, 7)
	var ben := _station(3, "present" if gesture else "hold", -11, 8)
	if not gesture:
		var pass_amount := smoothstep(1.0, 3.0, fmod(t, 8.0))
		var at := Vector3(0.74 + 0.51 * pass_amount, 1.15, -1.23)
		shop.prop("relay", "tray", at)
		_proof(at)
		_hand(carry, at - Vector3.RIGHT * 0.425, true)
		_hand(ben, at + Vector3.RIGHT * 0.425, false)
	var help := (rush and t > 9.6) or (not early and not late and t > 13)
	if help:
		var offer := smoothstep(0, 1.69, t - (9.6 if rush else 13.0))
		var june := _pose("june", 2.17, -0.08, "hold", -23, -16, 7)
		var eli := _pose("eli", 0.84, 0.01, "hold", 21, 9, 7)
		var bag := Vector3(1.21 + 0.47 * offer, 1.04, 0.46)
		for i in 3:
			shop.prop("share%d" % i, "bag", bag + Vector3(0.01 * i, 0.025 * i, 0.0),
				Vector3(92, 14, 0), 0.75)
		_hand(eli, bag - Vector3.RIGHT * 0.1, true)
		_hand(june, bag + Vector3.RIGHT * 0.11, false)
	else:
		_station(4, "wave" if gesture else "pack", -16, 4)
		_bags(1 if early else 2)
	if late and t < 1.7:
		shop.aim(Vector3(-0.08, 2.55, 5.62), Vector3(0, 1.47, -0.51), 32)


func _trays() -> void:
	var tapping := shot == "r08"
	_wide(36, -0.51, 2.34 if tapping else 1.96)
	_station(0, "wave", 16)
	_station(1, "stir", -7, 7)
	var ben := _station(3, "hold", 13, 7)
	_tray(ben, "dozen")
	_station(4, "pack", -8, 6)
	_pose("slender", -0.99, -0.18, "present", 9, 10, 9)
	var eli := _pose("eli", 0.87, 0.02, "check", -12, -7, 12)
	var tomas := _pose("tomas", -0.11, 0, "tray", 4, 0, 16)
	var tap := smoothstep(0.5, 0.75, t)
	var pass_tray := smoothstep(1.83, 3.36, t)
	var at := Vector3(-0.1 + 0.57 * pass_tray, BENCH + (1.0 - tap) * 0.43, 0.62)
	shop.prop("relay", "tray", at)
	_hand(tomas, at - Vector3.RIGHT * 0.43, true)
	_hand(eli, at + Vector3.RIGHT * 0.415, false)
	if tapping:
		_puff(at + Vector3.UP * 0.06, (t - 0.71) * 1.28)
		if t > 1.86:
			_proof(at)
		shop.prop("cooled", "dozen", LAST_BATCH + Vector3(0.57, 0, 0))
	else:
		shop.prop("finish_towel", "towel", at + Vector3.UP * 0.04)
		_bags(2)
	_tickets(3)


func _mix() -> void:
	var second := shot == "r09"
	_wide(35, -0.35 if second else 0.55, 1.78 if second else 2.55)
	_station(0, "point", 12, 0.0, 1.0, -0.15)
	_station(2, "tray", 13, 0.0, 1.0, 0.14)
	_station(3, "carry", -8, 9)
	_station(4, "hold", 11)
	var nora := _pose("nora", -1.83, 0, "pour" if t < 1.8 else "stir", 19, 6, 9)
	var lead := _pose("slender", -0.62, 0, "fold" if second else "knead", 0, 7, 11)
	var eli := _pose("eli", 0.81, 0.02, "roll", -8, -12, 12)
	_dough("master", -0.62)
	_dough("pupil", 0.81)
	var share := smoothstep(2.34, 4.16, t) if second else smoothstep(15.7, 18.1, t)
	var bowl := Vector3(-1.48 + (0.78 if second else 1.96) * share, BENCH + sin(share * PI) * 0.34, 0.517)
	shop.prop("bowl", "bowl", bowl)
	if share < 0.26:
		_hand(nora, bowl - Vector3.RIGHT * 0.18, true)
	else:
		_hand(lead, bowl - Vector3.RIGHT * 0.18, bowl.x > -0.62)
	if share > 0.61 and not second:
		_hand(eli, bowl + Vector3.RIGHT * 0.18, false)
	_puff(bowl + Vector3.UP * 0.19, fmod(t, 4.24) * 1.29)
	_bags(2)
	_tickets(2 if second else 4)


func _quiet() -> void:
	# One long, weight-bearing stroke for each exposed harmony.
	t = 0.1 + progress * 0.85
	shop.sun.light_energy = 1.69
	shop.sun.light_color = Color("#ffbe82")
	var drift := smoothstep(0, 1, progress)
	match shot:
		"r12-knead":
			_crew()
			_bakers("knead", "fold")
			shop.aim(Vector3(-0.17, 1.76, 5.31 - drift * 0.24), Vector3(0, 1.38, 0.16), 34)
		"r12-counter":
			_pose("slender", -1.22, -1.59, "knead", 8, 4, 11)
			_pose("eli", -2.29, -1.44, "roll", 4, 7, 9)
			_station(1, "stir", 9, 9, 1, 1.82)
			_station(2, "tray", -6, 9, 1, 0.91)
			_station(3, "carry", 2, 8)
			var june := _pose("june", -0.27, 0.02, "hold", 24, 16, 18)
			var ruth := _pose("ruth", 1.02, 0.02, "hold", -26, -8, 19)
			var at := Vector3(0.15 + 0.49 * drift, BENCH + 0.084, 0.66)
			shop.prop("parcel", "bag", at)
			_hand(june, at - Vector3.RIGHT * 0.133, true)
			_hand(ruth, at + Vector3.RIGHT * 0.133, false)
			shop.aim(Vector3(1.07, 1.66, 3.85 - drift * 0.23), Vector3(0.12, 1.4, 0.07), 35)
		"r12-relay", "r12-turning-point":
			var turning := shot == "r12-turning-point"
			var front := -1.61 if turning else 0.02
			var rear := 0.02 if turning else -1.61
			_pose("slender", -1.18, rear, "knead", 16, 4, 14)
			_pose("eli", -0.47 if turning else 0.07, rear, "roll", 0, 5, 11)
			_pose("nora", -2.17, 0.02, "stir", 9, 14, 12)
			_pose("june", 2.94, -1.63, "carry", -21, -9, 13)
			_pose("ruth", 2.13, -1.63, "pack", 7, 5, 8)
			var tomas := _pose("tomas", 0.12 if turning else -0.33, front, "tray", 33, 14, 19)
			var ben := _pose("ben", 1.17, front, "hold", -31, -12, 17)
			var batch := Vector3(0.29 + drift * 0.31, 1.09 + sin(PI * drift) * 0.13, front + 0.48)
			shop.prop("relay", "tray", batch)
			_proof(batch)
			_hand(ben, batch + Vector3.RIGHT * 0.441, false)
			_hand(tomas, batch - Vector3.RIGHT * 0.441, true)
			shop.aim(Vector3(-0.52 + drift * 0.25, 1.72, 5.17), Vector3(-0.04, 1.39, -0.16), 37)
			_dough("pupil", -0.47 if turning else 0.07, rear + 0.55)
			_dough("master", -1.18, rear + 0.55)


func _finish() -> void:
	match shot:
		"r13":
			_wide(35)
			_tickets(3 if t < 17 else 1)
			_bags(2)
			var oven := smoothstep(3.19, 7.36, t)
			var cool := smoothstep(12.27, 16.49, t)
			var lead := "cheer" if t < 1.8 else "present"
			_pose("slender", -0.83, 0, lead, 5, 16, 3)
			_pose("eli", 0.74, 0, "pack", 0, -11, 8)
			_station(0, "wave", -8)
			_station(1, "present", 17)
			var tomas := _station(2, "hold", 7, 8, 1, 0.82 * oven - 0.57 * cool)
			var ben := _station(3, "hold", 3, 8, 1, 0, -1.33)
			_station(4, "pack", -7, 14)
			var at := Vector3(0.53, 1.16, -1.19).lerp(Vector3(2.92, 1.17, -2.28), oven)
			at = at.lerp(Vector3(1.33, 1.15, -1.07), cool)
			if t < 8.51:
				shop.prop("relay", "tray", at)
				_proof(at)
			else:
				shop.prop("cooled", "dozen", at)
			if oven < 0.26 or cool > 0.74:
				_hand(tomas, at - Vector3.RIGHT * 0.43, true)
			else:
				_grip(ben, at, 0.45)
			shop.prop("towel", "towel", Vector3(0.73, BENCH, 0.6))
		"r14":
			_wide(37)
			_pose("slender", -0.79, 0, "present", 0, 7, -6)
			_pose("eli", 0.79, 0, "pack", 12, 9, 12)
			for i in CREW.size():
				_station(i, "wave" if i == 0 else "present", 9, -6)
			shop.prop("cooled", "dozen", LAST_BATCH)
			_tickets(1)
			_bags(2)
		"r14a":
			_wide(38, 1.25, 1.78)
			shop.dressing.hide()
			var give := smoothstep(0.24, 2.46, t)
			var move := smoothstep(2.63, 4.0, t)
			_pose("slender", -1.11, -0.17, "present", 14, 9, -6)
			_station(1, "present", 16)
			_station(2, "cheer", 15)
			_station(3, "present", 2)
			_station(4, "wave", -12)
			var eli := _pose("eli", -2.08 + move * 0.86, 0, "tray", 13, 14, -3)
			_tray(eli, "tray")
			var ruth := _pose("ruth", 0.83, 0.02, "hold", 16, 8, 8)
			var buyer := _pose("customer", 1.56 + 0.75 * move, 1.82, "hold", -151, -9, 11 * give)
			var bag := Vector3(1.1 + 0.24 * give, BENCH + 0.047, 0.61 + 0.62 * give)
			bag = bag.lerp(buyer.to_global(Vector3(0, 1.04, 0.49)), move)
			shop.prop("parcel", "bag", bag)
			if give < 1:
				_grip(ruth, bag, 0.136, 0.16)
			if give > 0.44:
				_grip(buyer, bag, 0.146, 0.21)
		"r14b":
			_wide(40, 0, 1.43)
			shop.dressing.hide()
			t = minf(t, 1.24)
			var lift := smoothstep(0.04, 0.71, t)
			_pose("slender", -0.86, 0.01, "cheer", 2, 0, -12, lift)
			_pose("eli", 0.86, 0.01, "cheer", -9, -9, -7, smoothstep(0.35, 1.21, t))
			for i in CREW.size():
				_station(i, "cheer", 2, -8, lift)
			shop.prop("relay", "tray", LAST_BATCH)
		"r15":
			shop.dressing.hide()
			_conversation()
