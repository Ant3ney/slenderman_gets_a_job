extends RefCounted

const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Properties := preload("res://scripts/gameplay/tea/properties.gd")
const TOP := 0.91
const SEATS := {
	"ben": Vector3(-1.28, 53, 0.08),
	"tomas": Vector3(-0.71, 18, -0.78),
	"slender": Vector3(0.54, -12, -0.88),
	"eli": Vector3(1.23, -51, -0.03),
}

var shop: Shop
var props: Properties
var _lead: String
var _cue: int
var _t: float
var _u: float
var _voice: float


func _init(bakery: Shop, stock: Properties) -> void:
	shop = bakery
	props = stock


func frame(key: String, speaker: String, cue: int, time: float, fraction: float, speaking: bool) -> void:
	_lead = "slender" if speaker == "Slenderman" else speaker.to_lower()
	_cue = cue
	_t = 0.0 if GamePrefs.reduced_motion else time
	_u = 0.8 if GamePrefs.reduced_motion else fraction
	_voice = 0
	if speaking and _lead != "slender":
		_voice = 0.59 if GamePrefs.reduced_motion else absf(sin(_t * 13.8) * cos(_t * 5.32))
	match key:
		"pre01": _morning()
		"pre02": _argument()
		"pre03": _cups()
		"pre04": _debate()
		"pre05": _lesson()
		"pre06": _pickup()
		_: _rest(key)


func _play(who: String, x: float, z: float, action: String, yaw: float, turn := 0.0, nod := 0.0):
	var mouth := _voice if who == _lead else 0.0
	var emphasis := 4 * sin(_u * TAU) if who == _lead else 0.0
	if action in ["roll", "knead", "weigh", "check"]:
		nod -= 14.0
	return shop.pose(who, x, z, action, _t, yaw, turn, nod + emphasis, mouth)


func _wide() -> void:
	shop.aim(Vector3(0, 1.92, 5.19), Vector3(0, 1.34, 0), 34)


func _focus(who: String) -> void:
	var actor := shop.actor(who)
	var y := 1.79 if who == "slender" else 1.46
	if actor.seated > 0.5:
		y -= 0.43 if who == "slender" else 0.25
	var target := actor.position + Vector3.UP * y
	var side := -actor.position.x * (0.87 if actor.seated > 0.5 else 0.38)
	var distance := 3.83 if who == "slender" and actor.seated < 0.5 else 2.9
	shop.aim(target + Vector3(side, 0.22, distance), target, 32)


func _morning() -> void:
	var arrival := 1.0 if GamePrefs.reduced_motion else smoothstep(0, 3.2, _t)
	_play("eli", lerpf(2.46, 0.53, arrival), -1.81 * (1 - arrival),
		"walk" if arrival < 1.0 else "hold", -34, -4, -9)
	var senior = _play("slender", -0.83, 0, "weigh", 9, 17, 9)
	senior.hands(Vector3(-0.4, 1.36 + 0.05 * sin(_t), 0.44), Vector3(-0.28, 1.11, 0.6))
	_play("tomas", -0.17, -1.91, "roll", 11, 9, 14)
	_play("ben", 1.69, -1.85, "check", -11, -8, 14)
	props.put("station_tomas", Vector3(-0.17, 0, -1.36))
	shop.prop("rear_tomas", "dough", Vector3(-0.17, TOP, -1.36))
	props.put("station_ben", Vector3(1.69, 0, -1.3))
	props.put("baked", Vector3(1.69, TOP, -1.3))
	props.put("scale", Vector3(-1.23 + 0.055 * smoothstep(4, 5.2, _t), TOP, 0.57))
	shop.prop("mix", "bowl", Vector3(-0.31, TOP, 0.54))
	shop.prop("dough", "dough", Vector3(0.41, TOP, 0.52))
	props.put("loaded", Vector3(1.73, TOP, 0.55))
	var eye := Vector3(2.41, 1.75, 5.9).lerp(Vector3(-0.11, 1.83, 4.56), arrival)
	shop.aim(eye, Vector3(1.91 * (1 - arrival), 1.34, 0), 36)


func _argument() -> void:
	var enter := 1.0 if GamePrefs.reduced_motion else smoothstep(0, 1.8, _t)
	_play("slender", -1.67, 0, "present" if _cue == 4 else "weigh", 12, 11, 16)
	var eli = _play("eli", -0.57, 0.06, "listen", 16, 11, -5)
	eli.hands(Vector3(-0.14, 1.47, 0.23), Vector3(0.11, 0.99, 0.37))
	props.put("loaded_side", Vector3(1.89, TOP, 0.56))
	shop.prop("dough", "dough", Vector3(1.17, TOP, 0.58))
	shop.prop("towel", "towel", Vector3(-1.79, TOP, 1.07))
	var tomas = _play("tomas", 0.49 + 0.58 * (1 - enter), -1.8 * (1 - enter),
		"tray", 6, 17 if _cue in [1, 5] else -16, -3)
	_play("ben", 1.57, -0.08, "talk" if _lead == "ben" else "listen", -22,
		28 if _cue < 3 else -8, -15 if _cue < 3 else 1)
	props.put("scale", Vector3(-1.92, TOP, 0.53))
	shop.prop("mix", "bowl", Vector3(-1.26, TOP, 0.51))
	props.put("loaded", tomas.transform * Vector3(0, 1.06, 0.46), tomas.rotation.y)
	props.clock(Vector3(1.12, 2.25, -1.36), _t)
	if _cue in [0, 1, 7]:
		_wide()
	else:
		_focus(_lead)


func _cups() -> void:
	_play("tomas", -1.79, 0, "present", 24, 12, 1)
	_play("slender", -0.71, 0, "point", 9, 18, 12)
	var ben = _play("ben", 0.63, 0, "pour" if _cue <= 1 else "talk", -11, -16, 2)
	_play("eli", 1.82, 0, "listen", -20, -13, -8)
	for i in range(-1, 2):
		props.put("empty_%d" % i, Vector3(i * 0.71, TOP, 1.01))
	var set_down := 1.0 if GamePrefs.reduced_motion else smoothstep(0.2, 1.4, _t)
	var pot := Vector3(0.82, TOP + 0.28 * (1 - set_down), 0.48)
	shop.prop("pot", "kettle", pot)
	if _cue <= 1:
		ben.hands(Vector3(-0.28, 1.08, 0.44), ben.transform.affine_inverse() * (pot + Vector3.UP * 0.42))
	props.put("scale", Vector3(-2.22, TOP, 0.89))
	props.put("loaded_side", Vector3(1.86, TOP, 0.72))
	for i in 4:
		var place := 1.0 if GamePrefs.reduced_motion else smoothstep(1 + i, 1.87 + i, _t)
		if place > 0.0:
			props.put("cup_%d" % i, Vector3(-2.11 + i * 0.28, TOP + 0.2 * (1 - place), 0.54))
	if _cue <= 1:
		_focus("ben")
	elif _cue == 3:
		_focus("tomas")
	else:
		_wide()


func _debate() -> void:
	_play("ruth", -2.22 - (_u if _cue == 9 else 0.0), 0,
		"walk" if _cue == 9 else "check", 31, 9)
	_play("slender", -1.12, 0, "knead" if _cue == 9 else "talk", 16, 11, 13)
	_play("tomas", 0.0, 0, "present" if _lead == "tomas" else "listen", -16, -8, -5)
	_play("ben", 1.01, -0.11, "listen", -9, -17)
	_play("eli", 2.11, 0, "talk" if _lead == "eli" else "hold", -23, -8, -5)
	props.put("rail", Vector3(-2.18, 1.31, 0.57))
	shop.prop("dough", "dough", Vector3(-1.09, TOP, 0.5))
	shop.prop("mix", "bowl", Vector3(0.33, TOP, 0.64))
	props.put("loaded", Vector3(1.95, TOP, 0.62))
	if _cue in [0, 1, 8]:
		_focus("ruth")
	elif _cue == 7:
		_focus("eli")
	else:
		shop.aim(Vector3(-1.94, 1.82, 4.75), Vector3(0, 1.39, 0), 35)


func _lesson() -> void:
	var tomas = _play("tomas", -1.22, 0, "roll" if _cue <= 4 else "surprise", 8, 12, 13)
	if _cue <= 4:
		tomas.hands(Vector3(-0.42, 1.41, 0.53), Vector3(0.003 + 0.052 * sin(_t * 5), 1.085, 0.51))
	_play("slender", -0.26, -0.42, "listen", -9, -8, 12)
	_play("ben", 0.66, 0, "tray", -3, -14)
	_play("eli", 1.7, 0, "listen", -17, -15)
	props.put("scale", Vector3(-1.72, TOP, 0.61))
	var shape := smoothstep(0, 0.83, _u) if _cue == 1 else float(_cue >= 2)
	var roll := props.put("roll", Vector3(-1.14, TOP, 0.52))
	roll.scale = Vector3(2.1 - 0.56 * shape, 0.79 + 0.42 * shape, 1.27)
	props.put("loaded", Vector3(0.68, 1.06, 0.47))
	if _cue < 2:
		_focus("tomas")
	elif _cue == 4:
		shop.aim(Vector3(-1.42, 1.43, 1.57), Vector3(-1.63, 1.09, 0.61), 34)
	else:
		_wide()


func _pickup() -> void:
	_play("tomas", -1.57, 0, "count", 11, 9, 8)
	var ben = _play("ben", 1.56, 0, "stir", -9, -11, 8)
	_play("eli", 2.46, -0.12, "tray", -27, -7, 15)
	_play("slender", 0, 0, "knead", -7, -7, 16)
	shop.prop("book", "ledger", Vector3(-1.33, TOP, 0.76), Vector3(0, 9, 0))
	props.put("scale", Vector3(-2.11, TOP, 0.5))
	shop.prop("dough", "dough", Vector3(0, TOP, 0.51))
	props.put("empty", Vector3(2.33, TOP, 0.58))
	shop.prop("mix", "bowl", Vector3(1.46, TOP, 0.5))
	var tap := Vector3(-0.09, 1.14 + absf(sin(_t * 4.2)) * 0.09, 0.49)
	ben.hands(tap, Vector3(0.18, 1.1, 0.46))
	props.put("spoon", ben.transform * tap + Vector3(0.065, 0, 0.036)).rotation.z = -0.18
	shop.prop("towel", "towel", Vector3(0.88, TOP, 1.06))
	_wide()


func _rest(key: String) -> void:
	shop.bench.hide()
	props.put("table", Vector3(0, 0, 0.25))
	props.clock(Vector3(2.19, 2.45, -3.57), _t)
	var pouring := key == "post01" and _cue == 0
	var seated := 1.0
	if key == "post01":
		seated = smoothstep(0.15, 0.94, _u) if _cue == 5 else 0.0
	var cap := 0.0 if key == "post01" else 1.0
	if key == "post02" and _cue == 0:
		cap = smoothstep(0.18, 0.83, _u)
	for who: String in SEATS:
		var seat: Vector3 = SEATS[who]
		var sit := seated if who == "slender" else 1.0
		shop.actor(who).seated = sit
		var target: Vector3 = SEATS.get(_lead, Vector3.ZERO)
		var turn := clampf((target.x - seat.x) * 22, -35, 35) - seat.y * 0.49
		var action := "talk" if _lead == who else "listen"
		if (key == "post02" and _cue == 0 and who == "ben") or (key == "post04" and who == "tomas"):
			action = "present"
		if key == "post04" and who == "eli":
			action = "laugh"
		var actor = _play(who, seat.x, seat.z, action, seat.y, turn, 7 if pouring else 0)
		var stool := Vector3(seat.x, 0, seat.z - 0.37 * (1 - sit))
		props.put("stool_" + who, stool)
		if who == "tomas":
			props.cap_off(actor, cap)
		if who == "ben" and key == "post04":
			actor.cap.rotation.x = -0.15 * smoothstep(0, 0.26, _u)
		elif who == "ben":
			actor.cap.rotation.x = 0
		var index := SEATS.keys().find(who)
		var at := Vector3((index - 1.5) * 0.28, 0.78, -0.19)
		var collect := 1.0
		if key == "post01":
			collect = smoothstep(0.0, 0.82, _u) if _cue == 1 else float(_cue > 1)
		var settled := Vector3(seat.x * 0.64, 0.78, seat.z * 0.45 + 0.12)
		at = at.lerp(settled, collect)
		var held := key in ["post01", "post04"] or (key == "post02" and who in ["ben", "slender"])
		if held and not pouring:
			var side := 1 if seat.x < 0 else -1
			var lift := 1.76 - 0.44 * sit if who == "slender" else 1.04
			var hand := Vector3(side * 0.16, lift + 0.029 * sin(_t * 1.3), 0.41)
			at = at.lerp(actor.transform * (hand + Vector3(0.12 * side, -0.08, 0)), collect)
			var rest := Vector3(-0.21 * side, lift - 0.19, 0.29)
			actor.hands(hand if side < 0 else rest, hand if side > 0 else rest)
		if who == "eli" and key in ["post02", "post03"]:
			actor.hands(Vector3(-0.14, 1.18, 0.23), Vector3(0.11, 0.86, 0.39))
		props.tea("cup_" + who, at, 0 if seat.x > 0 else PI, _t)
	if pouring:
		_pour()
	else:
		shop.prop("pot", "kettle", Vector3(0, 0.78, 0.57), Vector3(0, 17, 0))
	if key == "post03":
		var arrive := smoothstep(0.0, 0.84, _u) if _cue == 0 else 1.0
		var exit := smoothstep(0, 0.97, _u) if _cue == 6 else float(_cue > 6)
		var at := Vector3(-0.07, 0.78 + 0.38 * (1 - arrive), -1.23 + arrive * 1.24)
		if _cue <= 6:
			var ruth = _play("ruth", -0.06 + 1.03 * exit, -2.03 + arrive * 1.12 - 0.96 * exit,
				"walk" if exit > 0.0 else "hold", 18 + 90 * exit, 7, 9)
			if _cue == 0:
				var tray: Vector3 = ruth.transform.affine_inverse() * at
				ruth.hands(tray + Vector3(-0.22, 0.025, 0), tray + Vector3(0.22, 0.025, 0))
		props.put("plate", at)
	elif key == "post04":
		props.put("plate", Vector3(-0.31, 0.78, 0.21))
		props.put("plate_second", Vector3(0.34, 0.78, 0.23))
		shop.prop("towel", "towel", Vector3(0.66, 0.78, 0.32))
	_rest_camera(key)


func _pour() -> void:
	var slender := shop.actor("slender")
	var mug := mini(3, floori(_u * 4))
	var phase := _u * 4 - mug
	var angle := 0.75 * smoothstep(0, 0.24, phase) * (1 - smoothstep(0.66, 0.9, phase))
	var x := (mug - 1.5 + smoothstep(0.7, 1.0, phase)) * 0.28
	var spout := Vector3(x, 1.07, -0.19)
	var at := spout - Vector3(-0.293, 0.267, 0).rotated(Vector3.BACK, angle)
	var pot := shop.prop("pot", "kettle", at)
	pot.rotation.z = angle
	var grip := slender.transform.affine_inverse() * (pot.transform * Vector3(0, 0.41, 0))
	slender.hands(grip + Vector3(-0.083, 0, 0), grip + Vector3(0.083, 0, 0))
	if angle > 0.49:
		props.put("stream", spout - Vector3(0, 0.077, 0)).scale.y = 0.164


func _rest_camera(key: String) -> void:
	if key == "post01" and _cue == 0:
		shop.aim(Vector3(0.24, 1.61, 1.57), Vector3(0.03, 1.055, -0.19), 29)
	elif key == "post02" and _cue in [1, 2, 3, 4, 5, 6, 7]:
		_focus("slender" if _cue == 7 else _lead)
	elif key == "post03" and _cue in [0, 1, 3]:
		_focus("ruth")
	elif key == "post03" and _cue >= 7:
		shop.aim(Vector3(0.04, 1.58, 2.76), Vector3(0.92, 1.27, -0.56), 32)
	elif key == "post04":
		var ease := 1.0 if GamePrefs.reduced_motion else smoothstep(0.0, 0.86, _u)
		shop.aim(Vector3(0, 1.61 + 0.29 * ease, 3.85 + 1.26 * ease),
			Vector3(0, 1.14 - 0.12 * ease, 0), 34)
	else:
		shop.aim(Vector3(0.17, 1.64, 4.41), Vector3(0, 1.26, -0.34), 35)
