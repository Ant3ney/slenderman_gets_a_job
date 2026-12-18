extends "res://scripts/gameplay/bakery/blocking.gd"

const Dance := preload("res://scripts/gameplay/bakery/market_dance.gd")
const Entrance := preload("res://scripts/gameplay/bakery/market_door.gd")
const CLOCK := Vector3(-2.45, 2.61, -3.32)
const LAST_BATCH := Vector3(1.08, BENCH, 0.65)
const SHIFTS := ["knead", "fold", "roll", "pack"]

# Each still pairs the work accent with the camera landing, in song seconds.
const STILLS := {
	"r01": [1.54],
	"r02": [5.52, 8.48, 12.85, 16.5, 22.0],
	"r03": [26.35],
	"r04": [30.5, 34.85, 39.55, 44.28, 49.54],
	"r05": [55.5, 57.65],
	"r06": [64.25, 67.84, 73.0, 78.53],
	"r07": [81.24, 83.83, 88.8, 92.51, 97.02, 101.0],
	"r08": [105.22, 109.5, 111.74, 115.87, 120.2],
	"r09": [125.87, 129.74, 134.05, 138.79, 143.54],
	"r10": [148.33, 153.9, 157.67, 162.83, 166.36, 171.0, 175.91],
	"r13": [220.5, 224.5, 227.86, 231.84, 236.91, 241.79],
	"r14": [245.01, 248.45],
	"r14a": [252.08],
	"r14b": [255.86],
}

var entrance: Entrance
var _dance: Dance
var _markers := PackedFloat64Array()


func _init(workplace: Shop, chart: Beatmap = null) -> void:
	super(workplace)
	entrance = Entrance.new(shop.room)
	shop.room.sack.hide()
	_dance = Dance.new(shop)
	if chart:
		_markers = chart.markers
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


func _held_pose(seconds: float) -> float:
	if shot == "rt02":
		return 4.0
	if shot == "rt05":
		return 2.94
	if not STILLS.has(shot):
		return 1.85
	var start: float = MorningRushScreenplay.SHOTS.find_key(shot)
	var poses: Array = STILLS[shot]
	var index := maxi(0, poses.bsearch(start + seconds, false) - 1)
	return poses[index] - start


func _pulse(time: float) -> float:
	var next := _markers.bsearch(time)
	if next == 0 or next == _markers.size() or _markers[next] - _markers[next - 1] > 0.65:
		return maxf(0.0, time - MorningRushScreenplay.MP3_LEAD) * 2.0
	var last := _markers[next - 1]
	# The choir has no markers. Resume on the song grid after the rest.
	return roundf(last * 2.0) + inverse_lerp(last, _markers[next], time)


func _inside(_seconds: float) -> void:
	var opening := shot.begins_with("rt")
	if not opening and shot != "r15" and not shot.begins_with("r12-"):
		_work_rate = 1.2
		var seconds: float = MorningRushScreenplay.SHOTS.find_key(shot) + t
		beat = _pulse(seconds + (0.0 if shot == "r01" else MorningRushScreenplay.MP3_LEAD))
		_dance.count(beat)
		lens.follow(Camera.MARKET if seconds < 220 else Camera.LAST_BATCH, seconds)
	chorus = not opening and shot != "r15"
	var closed := shot in ["rt02", "rt03", "rt04", "rt05", "r15"]
	entrance.door.rotation.y = 0.0 if closed else 2.53
	if shot in ["r13", "r14"]:
		_pose("customer", Entrance.FIRST.x, Entrance.FIRST.z, "listen", -71)
	elif shot == "rt05" or (not closed and shot not in ["r14a", "r14b"]):
		_line(6, Entrance.FIRST, Entrance.SPACING, -61)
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
	if chorus and shop.props.has("held_bowl") and shop.props["held_bowl"].visible:
		_dance.whisk(shop.actor("nora"), shop.props["held_bowl"].position)


func _pose(who: String, x: float, z: float, action: String, yaw := 0.0,
		turn := 0.0, nod := 0.0, strength := 1.0, phase := 0.0) -> Worker:
	var actor := super(who, x, z, action, yaw, turn, nod, strength, phase)
	if chorus and shot not in ["r14a", "r14b"] and _players.has(who):
		_dance.perform(_players[who], who, action)
	return actor


func _dough(id: String, x: float, z := 0.55, work := 1.0, delay := 0.0) -> void:
	if not chorus:
		super(id, x, z, work, delay)
		return
	var press := _dance.hit * work
	var dough := shop.prop(id, "dough", Vector3(x, BENCH, z))
	dough.scale = Vector3(1 + 0.34 * press, 1.14 - 0.44 * press, 1 + 0.22 * press)
	dough.rotation.y = _dance.rock * 0.33
	var side := 2.0 if id == "pupil" else 0.0
	if fposmod(beat + side, 4.0) < 1.0 and shop.actor("eli" if id == "pupil" else "slender")._working:
		_puff(dough.position + Vector3.UP * 0.11, fposmod(beat, 1.0), 1.42)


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
	shop.prop("bell", "", Vector3(-2.48, BENCH, 1.04))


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
			_pose("slender", -0.68, 0.01, "point", 20 * notice, 36 * notice, 5)
			_pose("eli", 0.86, 0.01, "listen", 16, 45 * notice, -4)
			shop.prop("towel", "towel", Vector3(0.75, BENCH, 0.54))
			_dough("master", -0.68)
			var look := smoothstep(1.08, 3.0, t)
			shop.aim(Vector3(-1.09 - 0.34 * look, 1.64, 4.93 - 2.67 * look),
				Vector3(0.64 + 3.09 * look, 1.36, -0.14), 37 - 11 * look, -0.049 * look)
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
	match shot:
		"r01":
			var cue := clampf(t * 2, 0, 3.99)
			var rise := 0.46 + 0.14 * floorf(cue) + 0.22 * sin(fmod(cue, 1) * PI)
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
			_crew("june")
			_bakers("point", "knead")
			_order_at_door()
			_tickets(3 + int(t > 1.1) + int(t > 1.33) + int(t > 1.5))
		"r05", "r08":
			_trays()
		"r06", "r09":
			_mix()


func _order_at_door() -> void:
	var reach := smoothstep(0, 1.31, t) - smoothstep(2.89, 4.23, t)
	var june := _pose("june", 3.12 + 0.84 * reach, -1.72 + 1.02 * reach, "hold", 25, 16, 3)
	var take := smoothstep(1.16, 2.46, t)
	var at := Entrance.FIRST + Vector3(-0.39 - 0.28 * take, 1.22 + 0.13 * sin(take * PI), 0.04)
	at = at.lerp(june.to_global(Vector3(0.14, 1.17, 0.4)), smoothstep(2.54, 3.05, t))
	shop.prop("order", "ticket", at, Vector3(13, 0, 11 - take * 28), 1.6)
	if take < 0.85:
		_hand(customers.front(), at + Vector3.RIGHT * 0.13, false)
	if t > 0.71:
		_hand(june, at - Vector3.RIGHT * 0.14, true)


func _relay() -> void:
	var early := shot == "r02"
	var rush := shot == "r07"
	var late := shot == "r10"
	var end := 20.0 if early else 23.75 if rush else 31.75 if late else 25.75
	var start: float = MorningRushScreenplay.SHOTS.find_key(shot)
	var phrase := fposmod(beat * 0.5 - floorf(start), 8.0)
	var cue := smoothstep(5.3, 6.0, phrase) - smoothstep(7.5, 8.0, phrase)
	var finish := smoothstep(end - 5.0, end - 3.83, t)
	var gesture := cue > 0.38 or (not early and finish > 0.4)
	var shift: String = SHIFTS[floori(beat * 0.5) % 4]
	var advance := smoothstep(27.25, 31.7, t) if late else 0.0
	var lead_x := -0.79 - advance * 1.34
	var eli_x := 0.79 * (1.0 - advance)
	_pose("slender", lead_x, 0.02 - advance, "present" if gesture else shift, 5, 19, 9)
	_pose("eli", eli_x, 0.02, shift, -4, -16 * (1 - advance), 15 - advance * 25)
	_dough("master", lead_x, 0.55, 1.0 - advance)
	_dough("pupil", eli_x)
	_tickets(2 if early else 4 if rush else 5)
	_station(0, "check", -12, -4)
	_station(1, "present" if gesture else "stir", 14, 8)
	# The tray clears the bench between phrases so both hands can open on the reply.
	var pass_tray := smoothstep(0.96, 2.62, phrase)
	var rack := smoothstep(3.57, 5.43, phrase)
	if gesture:
		_station(2, "present", 14, 7)
		_station(3, "present", -12, 8)
	else:
		_oven_relay(pass_tray, rack, false)
	var start_help := 9.6 if rush else 13.0
	var help := t - start_help
	if (rush or shot == "r04") and help > 0.0 and help < 5.6:
		var arrive := smoothstep(0, 1.23, help) - smoothstep(3.67, 5.6, help)
		var offer := smoothstep(1.07, 2.87, help)
		var june := _pose("june", 3.12 - 0.95 * arrive, -1.72 + 1.64 * arrive, "hold", -23, -16, 7)
		var eli := _pose("eli", 0.79, 0.02, "hold", 21, 9, -5)
		var bag := Vector3(1.13 + 0.52 * offer, 1.02 + 0.27 * sin(offer * PI) + 0.12 * _dance.lift, 0.46)
		bag = bag.lerp(june.to_global(Vector3(0, 1.07, 0.4)), smoothstep(2.88, 3.87, help))
		for i in 3:
			shop.prop("share%d" % i, "bag", bag + Vector3(0.01 * i, 0.025 * i, 0.0),
				Vector3(92, 14, 0), 0.75)
		if help < 3.06:
			_hand(eli, bag - Vector3.RIGHT * 0.1, true)
		if help > 1.63:
			_hand(june, bag + Vector3.RIGHT * 0.11, false)
	else:
		_station(4, "wave" if gesture else "pack", -16, 4, 1, 0.21, -1.34)
		_bags(1 if early else 2)


func _oven_relay(pass_tray: float, rack: float, baked: bool) -> void:
	var tomas := _station(2, "hold", 14, 7, 1, 0.32 * (pass_tray - rack))
	var ben := _pose("ben", 1.91 + 0.14 * rack, -1.81 + 0.26 * rack, "hold",
		-13 + 95 * rack, -9 + 19 * rack, 7)
	var slide := smoothstep(0.16, 0.89, rack)
	var insert := smoothstep(0.71, 1.0, rack)
	var at := Vector3(0.42 + 0.86 * pass_tray, 1.15 + 0.26 * sin(pass_tray * PI), -1.22)
	at.x += 1.57 * slide
	at.z -= 1.04 * insert
	at.y += (0.19 * _dance.lift + 0.11 * sin(rack * PI)) * (1.0 - insert)
	if baked:
		shop.prop("cooled", "dozen", at)
	else:
		shop.prop("relay", "tray", at)
		_proof(at)
	if rack < 0.31:
		_hand(tomas, at - Vector3.RIGHT * 0.43, true)
	if pass_tray > 0.45:
		var catch := at + Vector3.RIGHT * 0.43
		var push := at + Vector3(-0.43, 0.04, 0.14)
		var guide := smoothstep(0.13, 0.36, slide)
		var steady := smoothstep(0.36, 0.64, slide)
		var brace := at + Vector3(-0.41, 0.05, -0.16)
		_hand(ben, catch.lerp(brace, steady), false)
		_hand(ben, ben.to_global(Vector3(0.42, 1.36, 0.34)).lerp(push, guide), true)


func _trays() -> void:
	var tapping := shot == "r08"
	_station(0, "wave", 16)
	_station(1, "stir", -7, 7)
	var ben := _station(3, "hold", 13, 7)
	_tray(ben, "dozen")
	_station(4, "pack", -8, 6)
	_pose("slender", -0.99, -0.18, "present", 9, 10, 9)
	var eli := _pose("eli", 0.87, 0.02, "check", -12, -7, 12)
	var tomas := _pose("tomas", -0.11, 0, "tray", 4, 0, 16)
	var tap := smoothstep(0.64, 0.99, t)
	if tapping and t > 4.0:
		var rhythm := fposmod(beat, 8.0) * 0.5
		var lift := smoothstep(0.12, 0.93, rhythm) - smoothstep(1.71, 2.0, rhythm)
		var echo := smoothstep(2.1, 2.5, rhythm) - smoothstep(3.37, 3.97, rhythm)
		var drum := Vector3(0.47 - 0.26 * lift, BENCH + 0.35 * lift + 0.119 * _dance.lift, 0.62)
		shop.prop("relay", "tray", drum, Vector3(0, 0, 4 * lift))
		_proof(drum)
		_hand(tomas, drum - Vector3.RIGHT * 0.44, true)
		_hand(eli, drum + Vector3.RIGHT * 0.44, false)
		_players["eli"].lean(-13 * lift, -9 * echo, 7 * lift)
		_players["tomas"].lean(-14 * lift, 13 * echo, -10 * lift)
		_puff(drum + Vector3.UP * 0.04, (rhythm - 2.0) * 1.76)
		shop.prop("cooled", "dozen", LAST_BATCH + Vector3(0.57, 0, 0))
		_tickets(3)
		return
	var pass_tray := smoothstep(1.83, 3.36, t)
	var at := Vector3(-0.1 + 0.57 * pass_tray, BENCH + (1.0 - tap) * 0.43 + 0.18 * _dance.lift, 0.62)
	shop.prop("relay", "tray", at)
	_hand(tomas, at - Vector3.RIGHT * 0.43, true)
	_hand(eli, at + Vector3.RIGHT * 0.415, false)
	if tapping:
		_puff(at + Vector3.UP * 0.06, (t - 1.0) * 1.28)
		if t > 1.86:
			_proof(at)
		shop.prop("cooled", "dozen", LAST_BATCH + Vector3(0.57, 0, 0))
	else:
		shop.prop("finish_towel", "towel", at + Vector3.UP * 0.04)
		_bags(2)
	_tickets(3)


func _mix() -> void:
	var second := shot == "r09"
	_station(0, "point", 12, 0.0, 1.0, -0.15)
	_station(2, "tray", 13, 0.0, 1.0, 0.14)
	_station(3, "carry", -8, 9)
	_station(4, "pack", 11)
	shop.dressing.hide()
	var nora := _pose("nora", -1.83, 0, "stir", 10, 6, 9)
	var lead := _pose("slender", -0.62, 0, "fold" if second else "knead", 0, 7, 11)
	var eli := _pose("eli", 0.81, 0.02, "roll", -8, -12, 12)
	_dough("master", -0.62)
	_dough("pupil", 0.81)
	var share := smoothstep(2.34, 4.16, t) if second else smoothstep(15.7, 18.1, t)
	if second:
		share -= smoothstep(7.38, 9.0, t)
	var bowl := Vector3(-1.48 + (0.39 if second else 1.96) * share, BENCH + sin(share * PI) * 0.34, 0.517)
	var tip := smoothstep(4.32, 5.4, t) - smoothstep(6.3, 7.3, t) if second else 0.0
	bowl.y += tip * 0.4
	bowl.x += tip * 0.21
	shop.prop("bowl", "bowl", bowl, Vector3(0, 0, -42 * tip))
	if share < 0.26:
		_dance.whisk(nora, bowl)
		_puff(bowl + Vector3.UP * 0.19, fposmod(beat, 2.0))
	else:
		_hand(lead, bowl - Vector3.RIGHT * 0.18, bowl.x > -0.62)
		if share > 0.61 and not second:
			_hand(eli, bowl + Vector3.RIGHT * 0.18, false)
	_bags(2)
	_tickets(2 if second else 4)


func _quiet() -> void:
	# A single stroke for each exposed harmony. Brace the hands at the far
	# edge of the press before the camera passes them.
	t = 0.1 + progress * 0.85
	beat = progress * 0.65
	chorus = false
	var drift := smoothstep(0, 1, progress)
	var stroke := sin(drift * PI)
	shop.sun.light_color = Color("#ffbb70")
	shop.prop("linen", "towel", Vector3(-1.27, BENCH, 1.03), Vector3(0, -11, 0))
	match shot:
		"r12-knead":
			_crew()
			_bakers("knead", "fold", 0.12)
			_players["slender"].lean(11 + 5 * stroke, 11, -15)
			_players["eli"].lean(4 * stroke, -6, 6)
			_puff(Vector3(-0.78, 0.92, 0.58), 0.64 * drift, 1.47)
			shop.prop("clip", "ticket", Vector3(1.14, BENCH + 0.01, 1.06), Vector3(0, -12, 0), 1.8)
			shop.aim(Vector3(-0.85 + drift, 1.58 - 0.12 * drift, 4.1 - drift * 0.16),
				Vector3(0, 1.53, 0.3), 39, -0.079 + 0.12 * drift)
		"r12-counter":
			_pose("slender", -1.22, -1.59, "knead", 8, 4, 11)
			_pose("eli", -2.29, -1.44, "roll", 4, 7, 9)
			_dough("master", -1.18, -1.03)
			_dough("pupil", -2.22, -0.92)
			_station(1, "stir", 9, 9, 1, 1.82)
			_station(2, "tray", -6, 9, 1, 0.91)
			_station(3, "carry", 2, 8)
			var june := _pose("june", -0.29, 0.02, "hold", 26, 16, 9)
			var ruth := _pose("ruth", 0.97, 0.02, "hold", -12 + 33 * drift, 9, 8)
			_players["june"].lean(17, 12, -11)
			_players["ruth"].lean(11, 9 * drift, 6 - 18 * drift)
			var at := Vector3(0.14 + 0.48 * drift, BENCH + 0.047 * stroke, 0.66 + 0.19 * drift)
			shop.prop("parcel", "bag", at, Vector3(0, -14 * drift, -6 * stroke))
			shop.prop("loaf", "loaf", at + Vector3(0, 0.39, 0), Vector3(12, 25, -4), 0.68)
			_hand(june, at + Vector3(-0.13, 0.31, 0), true)
			_hand(ruth, at + Vector3(0.15, 0.19, 0), false)
			shop.prop("docket", "ticket", Vector3(0.6, BENCH, 1.18), Vector3(0, 11, 0))
			_bags(2)
			shop.aim(Vector3(1.93 - drift * 0.71, 1.73, 3.67 - drift * 0.24),
				Vector3(0.13 + 0.19 * drift, 1.42, 0.12), 33, -0.083)
		"r12-relay":
			_pose("slender", -1.18, -1.61, "knead", 16, 4, 14)
			_pose("eli", 0.07, -1.61, "roll", 0, 5, 11)
			_pose("nora", -1.69, 0.02, "stir", 9, 14, 12)
			_pose("june", 2.94, -1.63, "carry", -21, -9, 13)
			_pose("ruth", 2.13, -1.63, "pack", 7, 5, 8)
			var tomas := _pose("tomas", -0.36, 0.02, "tray", 33, 18, 4)
			var ben := _pose("ben", 1.18, 0.02, "hold", -31, -17, 6)
			_players["tomas"].lean(15 * drift, 11, -13)
			_players["ben"].lean(11 * (1 - drift), -15, 11)
			_relay_tray(tomas, ben, Vector3(0.22 + drift * 0.36, 1.09 + stroke * 0.21, 0.61))
			_dough("master", -1.14, -1.04)
			_dough("pupil", 0.07, -1.04)
			shop.aim(Vector3(-1.64 + drift * 0.89, 1.41 + 0.22 * drift, 3.61),
				Vector3(0, 1.5, 0.21), 39, 0.064 + drift * 0.034)
		"r12-turning-point":
			var eli := _pose("eli", -0.96, 0.02, "fold", 16, 12, 9)
			_players["eli"].lean(11 * stroke, 9, -9)
			_hand(eli, Vector3(-1.07, 1.06 + 0.107 * drift, 0.79 - drift * 0.21), false)
			_dough("pupil", -0.84, 0.71)
			var lead := _pose("slender", -0.11, -0.08, "present", 21, 7, 7)
			_players["slender"].lean(22, 9, -11)
			var tomas := _pose("tomas", 0.67, -0.59, "tray", 27, 11, 10)
			var batch := Vector3(0.64 + 0.61 * drift, 1.22 + 0.1 * stroke, 0.24)
			_relay_tray(lead, tomas, batch)
			var ben := _pose("ben", 1.78, -0.21, "hold", -33, -10, 7)
			_players["ben"].lean(9, -9, 9)
			_hand(ben, batch + Vector3(0.45, 0, 0.1), false)
			_station(1, "stir", 9, 12)
			_station(4, "pack", -13, 8)
			_station(0, "carry", 4)
			_puff(Vector3(-0.87, 0.93, 0.68), 0.62 * drift, 1.53)
			shop.aim(Vector3(-1.94 + drift * 1.2, 1.65, 3.86 - drift * 0.49),
				Vector3(-0.11 - 0.21 * drift, 1.58, 0.18), 39, 0.12 - drift * 0.13)


func _relay_tray(sender: Worker, receiver: Worker, batch: Vector3) -> void:
	shop.prop("relay", "tray", batch)
	_proof(batch)
	_hand(receiver, batch + Vector3(0.414, 0.062, -0.082), false)
	_hand(sender, batch + Vector3(-0.437, 0.054, 0.057), true)


func _finish() -> void:
	match shot:
		"r13":
			_tickets(3 if t < 17 else 1)
			_bags(2)
			var oven := smoothstep(4.5, 7.36, t)
			var cool := smoothstep(12.27, 16.49, t)
			var lead := "cheer" if t < 1.8 else "present"
			_pose("slender", -0.83, 0, lead, 5, 16, 3)
			var clear := smoothstep(1.05, 3.12, t) - smoothstep(7.7, 10.6, t)
			var eli := _pose("eli", 0.74 + 0.81 * clear, 0, "pack", 0, -11, 8)
			_grip(eli, eli.to_global(Vector3(0, 1.01 + 0.27 * _dance.lift, 0.5)), 0.124)
			_station(0, "wave", -8)
			_station(1, "present", 17)
			_station(4, "pack", -7, 14)
			var pass_tray := smoothstep(2.5, 4.5, t)
			_oven_relay(pass_tray, oven - cool, t >= 8.51)
			shop.prop("towel", "towel", eli.to_global(Vector3(0, 0.95 + 0.27 * _dance.lift, 0.5)))
		"r14":
			_pose("slender", -0.79, 0, "present", 0, 7, -6)
			_pose("eli", 0.79, 0, "pack", 12, 9, 12)
			for i in range(1, CREW.size()):
				_station(i, "present", 9, -6)
			_cross_to_door()
			shop.prop("cooled", "dozen", LAST_BATCH)
			_tickets(1)
			_bags(2)
		"r14a":
			shop.dressing.hide()
			var give := smoothstep(0.45, 2.21, t)
			var move := smoothstep(2.52, 4.0, t)
			_pose("slender", -0.79, 0, "present", 14, 9, -6)
			var fan := smoothstep(1.22, 3.92, t)
			for i in range(1, CREW.size()):
				_station(i, "cheer" if i == 2 else "present", 7, -7, 1, (STATIONS[i - 1] - STATIONS[i]) * fan)
			_tray(_pose("eli", 0.79, 0, "tray", 13, 14, -3), "tray")
			_pickup(give, move)
		"r14b":
			shop.dressing.hide()
			t = minf(t, 1.24)
			beat = t * 2.0
			var lift := smoothstep(0.04, 0.71, t)
			_pose("slender", -0.86, 0.01, "cheer", 2, 0, -12, lift)
			_pose("eli", 0.86, 0.01, "cheer", -9, -9, -7, smoothstep(0.35, 1.21, t))
			for i in CREW.size():
				var who: String = CREW[(i + 1) % CREW.size()]
				var x: float = STATIONS[i]
				_pose(who, x, -1.72, "cheer", -x * 4.5, 2, -8, lift)
			shop.prop("relay", "tray", LAST_BATCH)
		"r15":
			shop.dressing.hide()
			_conversation()


func _cross_to_door() -> void:
	var cross := smoothstep(0.02, 5.86, t)
	var turn := smoothstep(0.0, 0.56, t) - smoothstep(5.14, 5.98, t)
	var x := lerpf(-3.12, Entrance.THRESHOLD.x - 0.62, cross)
	var z := lerpf(-1.72, -0.84, smoothstep(0.0, 1.5, t)) + 0.24 * smoothstep(4.13, 5.65, t)
	var ruth := _pose("ruth", x, z, "walk", 61 + 21 * turn, -8, 6)
	var bag := ruth.to_global(Vector3(0, 1.01 + 0.15 * _dance.lift, 0.46))
	bag = bag.lerp(Entrance.THRESHOLD + Vector3(-0.25, 1.03, 0.06), smoothstep(5.43, 5.99, t))
	shop.prop("parcel", "bag", bag, Vector3(0, -54, 0))
	_grip(ruth, bag, 0.137, 0.14)


func _pickup(give: float, move: float) -> void:
	var jamb := Entrance.THRESHOLD
	var back := smoothstep(2.83, 4.0, t)
	var ruth := _pose("ruth", lerpf(jamb.x - 0.62, 3.12, back), lerpf(jamb.z - 0.24, -1.72, back),
		"hold", 61 - 75 * back, 12, 5)
	var buyer := _pose("customer", Entrance.FIRST.x + move * 1.42, Entrance.FIRST.z + 0.52 * move,
		"walk" if move > 0 else "hold", -71 + 133 * move, -8, 8 * give)
	var bag := jamb + Vector3(-0.25 + 0.32 * give, 1.03 + 0.14 * sin(give * PI), 0.06)
	bag = bag.lerp(buyer.to_global(Vector3(0, 1.01, 0.41)), move)
	shop.prop("parcel", "bag", bag, Vector3(0, -54 + 116 * move, 0))
	if give < 1.0:
		_grip(ruth, bag, 0.137, 0.14)
	else:
		var wave := ruth.to_global(Vector3(0.37, 1.68, 0.21))
		_hand(ruth, bag.lerp(wave, smoothstep(0.0, 0.24, move)), true)
	if give > 0.35:
		_grip(buyer, bag, 0.14, 0.24)
