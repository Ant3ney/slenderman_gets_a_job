extends RefCounted

const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")
const Shop := preload("res://scripts/gameplay/bakery/bakery.gd")
const Properties := preload("res://scripts/gameplay/tea/properties.gd")
const Delivery := preload("res://scripts/gameplay/tea/delivery.gd")
const TOP := 0.91
const MARKS := {"tomas": -1.57, "slender": 0.0, "ben": 1.56}

# Each change of hands is tied to a lyric, including the successive two solos at the rack.
const SCORE := {
	1: ["check", "count", "present"],
	2: ["weigh", "present", "heart"],
	3: ["check", "salute", "tray"],
	4: ["check", "count", "heart"],
	5: ["point", "hold", "present"],
	6: ["listen", "talk", "laugh"],
	7: ["knead", "present", "knead"],
	8: ["point", "heart", "present"],
	9: ["count", "check", "present"],
	11: ["talk", "count", "laugh"],
	12: ["listen", "listen", "present"],
	13: ["surprise", "present", "cheer"],
	14: ["point", "reach", "heart"],
	15: ["present", "hold", "knead"],
	16: ["hold", "surprise", "wave"],
	17: ["present", "point", "check"],
	18: ["sweep", "sweep", "sweep"],
	19: ["hold", "present", "point"],
	21: ["listen", "check", "heart"],
	22: ["heart", "listen", "present"],
	23: ["hold", "talk", "hold"],
	24: ["check", "count", "present"],
	25: ["point", "heart", "present"],
	26: ["present", "heart", "hold"],
	27: ["listen", "present", "listen"],
	28: ["tray", "point", "tray"],
	29: ["flour", "knead", "roll"],
	31: ["point", "count", "cheer"],
	32: ["reach", "tray", "lift"],
	33: ["listen", "count", "present"],
	34: ["surprise", "point", "laugh"],
	35: ["talk", "point", "present"],
	36: ["check", "check", "present"],
	37: ["tray", "fold", "hold"],
	38: ["check", "present", "point"],
	39: ["pour", "present", "heart"],
}

const BACK_COUNTER := {"ruth": -3.41, "nora": -0.84, "eli": 1.03, "june": 3.54}

var shop: Shop
var props: Properties
var _cast: Dictionary[String, Delivery] = {}
var stations: Dictionary[String, Properties] = {}
var _station: Properties


func _init(bakery: Shop, stock: Properties) -> void:
	shop = bakery
	props = stock
	for role: String in MARKS:
		stations[role] = Properties.new()
		props.add_child(stations[role])
		_cast[role] = Delivery.new(shop.actor(role))


func reset() -> void:
	for role: String in _cast:
		_cast[role].reset()
		stations[role].clear()
	shop.actors["slender"].right.show()


static func soloist(n: int) -> String:
	var who: String = Sheet.LINES[(n - 1) * 3][2]
	return "slender" if who == "Slenderman" else who.to_lower()


func pickup(seconds: float) -> void:
	_background(0, seconds)
	var ready := smoothstep(13.45, 16.95, seconds)
	_cast["slender"].listen(0, -1, seconds, ready)
	_cast["ben"].listen(MARKS.ben, -1, seconds, ready)
	var tomas := shop.actor("tomas")
	if ready > 0:
		tomas.head.rotation.x += 0.32 * ready
		tomas.chest.rotation.x += 0.12 * ready


func song(stanza: int, singer: String, seconds: float, line: int, voice: float) -> void:
	var first := line - line % 3
	var start: float = Sheet.LINES[first][0]
	var finish: float = Sheet.LINES[first + 2][1]
	var t := seconds - start
	var end: float = Sheet.LINES[first + 3][0] if stanza < 40 else finish
	if stanza % 10 == 0:
		_group(stanza, t, clampf(t / (finish - start), 0, 1), voice)
		var gather := 1.0 - smoothstep(0, 0.65, t)
		if stanza < 40:
			gather += 1.0 - smoothstep(0, 0.58, end - seconds)
		for role: String in MARKS:
			_cast[role].sing(stanza, line, seconds, voice)
			_cast[role].listen(MARKS[role], -signf(MARKS[role]), seconds, gather)
	else:
		# The two stations must coexist until the camera clears the outgoing baker.
		for role: String in MARKS:
			var side := -signf(MARKS[role])
			var listen := 1.0
			if role == singer:
				_solo(stanza, role, seconds, line, voice)
				listen = 0.0
				if stanza % 10 == 9:
					listen = 1.0 - smoothstep(0, 0.54, end - seconds)
				elif stanza % 10 == 1 and stanza > 1:
					listen = 1.0 - smoothstep(0, 0.47, t)
			elif stanza > 1 and t < 2.0 and soloist(stanza - 1) == role:
				_solo(stanza - 1, role, Sheet.LINES[first - 1][1], first - 1, 0.0)
				listen = smoothstep(0.53, 2.0, t)
			elif end - seconds < 2.0 and soloist(stanza + 1) == role:
				_solo(stanza + 1, role, end, first + 3, 0.0)
				listen = smoothstep(0.6, 2.0, end - seconds)
			if role == "slender" and singer != role:
				side = _glance(stanza, seconds, start, end, singer)
			_cast[role].listen(MARKS[role], side, seconds, listen)
		if stanza == 12:
			shop.sun.light_energy -= 0.49 * sin(PI * smoothstep(0.26, 0.8, t / (finish - start)))
		elif stanza == 18:
			shop.bench.hide()
		elif stanza == 21:
			shop.sun.light_energy *= 0.73
	_background(stanza, seconds)


func _glance(n: int, seconds: float, start: float, end: float, singer: String) -> float:
	var direction := signf(MARKS[singer])
	if seconds < start + 0.74:
		var prior: float = MARKS.get(soloist(n - 1), 0.0) if n > 1 else 0.0
		return lerpf(signf(prior), direction, smoothstep(start - 0.74, start + 0.74, seconds))
	var next: float = MARKS.get(soloist(n + 1), 0.0)
	return lerpf(direction, signf(next), smoothstep(end - 0.74, end + 0.74, seconds))


func _solo(stanza: int, singer: String, seconds: float, line: int, voice: float) -> void:
	var phrase := line % 3
	var first := line - phrase
	var start: float = Sheet.LINES[first][0]
	var finish: float = Sheet.LINES[first + 2][1]
	var t := seconds - start
	var progress := clampf(t / (finish - start), 0, 1)
	var elapsed: float = seconds - Sheet.LINES[line][0]
	var tall := singer == "slender"
	var look := -1.0 if singer == "ben" else 1.0
	var turns := Vector3(8, -15, 12)
	var nods := Vector3(1, -6, 0)
	if stanza in [3, 7, 15, 24, 29, 36, 37]:
		nods = Vector3(7, 2, 6)
	if stanza in [12, 18, 21, 22, 23, 26]:
		nods = Vector3(2, 8, 1)
	if stanza in [4, 14, 31]:
		turns = Vector3(22, 27, 2)
		nods = Vector3(-11, -16, 1)
	var a := smoothstep(0, 0.44, elapsed)
	var previous := maxi(0, phrase - 1)
	var turn := lerpf(turns[previous], turns[phrase], a) * look
	var nod := lerpf(nods[previous], nods[phrase], a) + voice * (4.2 if tall else 1.9)
	var action: String = SCORE[stanza][phrase]
	var x := -0.22 if stanza in [4, 8, 14, 19] else 0.0
	var yaw := look * 6.0
	if action in ["check", "roll", "knead", "weigh", "flour", "fold"]:
		nod -= 11.0
	var actor := shop.actor(singer)
	var previous_action: String = SCORE[stanza][previous]
	var blend := previous_action != action and a < 1.0
	var left := Vector3.ZERO
	var right := Vector3.ZERO
	var lean := 0.0
	if blend:
		shop.pose(singer, x, 0.02, previous_action, t, yaw, turn, nod)
		lean = actor.chest.rotation.x
		left = actor.left.position
		right = actor.right.position
	shop.pose(singer, x, 0.02, action, t, yaw, turn, nod, voice if not tall else 0.0)
	if blend:
		actor.chest.rotation.x = lerpf(lean, actor.chest.rotation.x, a)
		var wrist := Vector3(0, 0.026, -0.068)
		actor.hands(left.lerp(actor.left.position, a) - wrist, right.lerp(actor.right.position, a) - wrist)
	_station = stations[singer]
	_station.position.x = MARKS[singer]
	_cast[singer].sing(stanza, line, seconds, voice)
	_solo_props(stanza, actor, seconds, t, progress, phrase)
	_acting(stanza, actor, t, progress, phrase)
	actor.position.x += _station.position.x


func _solo_props(n: int, actor, seconds: float, t: float, u: float, phrase: int) -> void:
	var lift := smoothstep(0.08, 0.35, u) * (1.0 - smoothstep(0.81, 1.0, u))
	match n:
		1:
			_station.goods("book", "ledger", Vector3(-0.42, TOP, 0.74), Vector3(0, 18, 0))
			var pinch := Vector3(0.39, 1.24 + 0.55 * lift, 0.4)
			var jar := Vector3(0.29, TOP + 0.27 * lift, 0.46)
			actor.hands(jar + Vector3(-0.115, 0.08, 0.01), pinch)
			_station.put("salt", actor.transform * jar)
			if phrase == 1:
				for i in 9:
					var fall := fmod(t * 2.14 + i * 0.11, 1.0)
					var grain := pinch.lerp(jar + Vector3.UP * 0.23, fall * fall)
					grain.z += 0.12 * (1.0 - fall)
					grain.x += 0.021 * sin(i * 1.82)
					_station.put("grain_%d" % i, actor.transform * grain)
		2:
			_station.put("scale", Vector3(-0.83, TOP, 0.67), 0.41 - 0.35 * lift)
			_station.goods("dough", "dough", Vector3(0.08, TOP, 0.62))
		3:
			var parade := smoothstep(0.04, 0.24, u) - smoothstep(0.63, 0.82, u)
			var tray := Vector3(0.31 * parade, TOP + 0.29 * parade, 0.56)
			var buns := _station.put("loaded", tray, -0.15 * parade)
			buns.scale.x = 1.21
			buns.rotation.x = 0.19 * parade
			var grip: Vector3 = actor.to_local(tray + Vector3(0.18, -0.032, 0.05))
			var salute: Vector3 = actor.to_local(actor.head.to_global(Vector3(-0.29, 0.34, 0.29)))
			actor.hands(Vector3(-0.38, 1.05, 0.47).lerp(salute, parade), grip)
			actor.left.rotation = actor.left.rotation.lerp(Vector3(-0.22, 0.07, 1.46), parade)
		4: _station.clock(Vector3(0.46, 2.12, -1.14), t)
		5:
			_station.put("rail", Vector3(0.92, 1.42, 0.49))
		6: _station.goods("towel", "towel", Vector3(-0.73, TOP, 0.48))
		7, 12, 15:
			var dough := _station.goods("dough", "dough", Vector3(0, TOP, 0.55))
			if SCORE[n][phrase] == "knead":
				var press := 0.5 + 0.5 * sin(t * 5.2)
				dough.scale = Vector3(1 + 0.31 * press, 1 - 0.28 * press, 1 + 0.08 * press)
		8, 19:
			_station.stand(Vector3(1.02, 1.36, -0.15))
			_station.goods("pot", "kettle", Vector3(1.43, 1.36, -0.15))
			for i in 3:
				_station.put("cup_%d" % i, Vector3(0.50 + i * 0.227, 1.36, -0.15), PI / 2)
			var cup := Vector3(0.17, TOP, 0.5).lerp(Vector3(0.32, 1.36, -0.15),
				smoothstep(0.09, 0.64, u) if n == 19 else 1.0)
			cup.y += 0.27 * sin(smoothstep(0.09, 0.64, u) * PI) if n == 19 else 0.0
			_station.put("cup_3", cup, PI / 2)
			if n == 19 and u < 0.68:
				actor.hands(actor.left.position, actor.transform.affine_inverse() * (cup + Vector3(-0.11, 0.1, 0)))
		9:
			for i in range(-1, 2):
				_station.put("empty_%d" % i, Vector3(i * 0.704, TOP, 0.62))
		11:
			var hand := Vector3(0.32, 1.11 + 0.32 * lift, 0.36)
			actor.hands(actor.left.position, hand)
			_station.put("paper", actor.transform * hand + Vector3(0, 0.022, 0.05), -0.12)
		13:
			for i in 8:
				_station.put("roll_%d" % i, Vector3((i - 3.5) * 0.21, TOP, 0.67))
		14:
			_station.stand(Vector3(1.16, 2.04, -0.56))
			for i in 3:
				_station.put("loaf_%d" % i, Vector3(0.74 + 0.39 * i, 2.04, -0.56))
			actor.position.y += lift * 0.046
			actor.hands(actor.left.position, Vector3(0.28, 1.18, 0.37).lerp(Vector3(0.70, 1.92, -0.03), lift))
		16: _phone(actor, seconds, u, phrase)
		17:
			_station.goods("broom", "broom", Vector3(1.04, 0, -1.01)).rotation.z = -0.105
			var l := Vector3(-0.37, 1.26 + 0.17 * lift, 0.32)
			var r := Vector3(0.36, 1.38 + 0.09 * lift, 0.32)
			actor.hands(l, r)
			_station.put("milk", actor.transform * (l + Vector3(0.034, -0.069, 0.074)))
			_station.put("tag", actor.transform * (r + Vector3(-0.054, 0.072, 0.09)), 0.21)
		21: _station.put("empty", Vector3(0.55, TOP, 0.69))
		22: _station.put("loaf", Vector3(0.03, TOP, 0.74))
		25:
			shop.pose("customer", -3.64 + 0.96 * u, -1.89, "walk", t, 64)
			_station.goods("rolling_pin", "rolling_pin", Vector3(0.78, TOP, 0.84))
		23: _station.cap_off(actor, smoothstep(0, 0.15, u) * (1 - smoothstep(0.87, 1.0, u)))
		24:
			_station.goods("book", "ledger", Vector3(0, TOP, 0.62), Vector3(0, 5, 0))
			actor.hands(Vector3(-0.18, 1.04, 0.47), actor.right.position)
		26, 27: _station.goods("dough", "dough", Vector3(0.32, TOP, 0.63))
		28:
			var first := Vector3(-0.27, TOP, 0.5).lerp(Vector3(-0.18, 1.24, 0.52), lift)
			var second := Vector3(0.43, TOP, 0.47).lerp(Vector3(0.38, 1.46, 0.41), lift)
			_station.put("loaded", actor.transform * first, actor.rotation.y).scale.x = 0.86
			_station.put("baked", actor.transform * second, actor.rotation.y).scale.x = 0.83
			actor.hands(first - Vector3.RIGHT * 0.25, second + Vector3.RIGHT * 0.25)
		29:
			_station.put("yeast", Vector3(-0.48, TOP, 0.53))
			_station.put("salt", Vector3(-0.76, TOP, 0.64))
			_station.goods("dough", "dough", Vector3(0.09, TOP, 0.54))
		32:
			var place := smoothstep(0.08, 0.29, u)
			_station.stand(Vector3(1.19, 1.39, -0.22))
			var pot := Vector3(0.39, 1.12, 0.35).lerp(Vector3(0.79, 1.39, -0.21), place)
			_station.goods("pot", "kettle", pot)
			var tray := Vector3(-0.24, TOP + 0.29 * smoothstep(0.52, 0.89, u), 0.58)
			_station.put("empty", tray)
			var handle := pot + Vector3(0, 0.42, 0)
			actor.hands(tray - Vector3.RIGHT * 0.29, handle.lerp(tray + Vector3.RIGHT * 0.28,
				smoothstep(0.38, 0.61, u)))
		33, 34: _station.put("scale", Vector3(-0.85, TOP, 0.62))
		35:
			_station.put("stool", Vector3(1.35, 0, -1.21))
			var tray := Vector3(0.41, 1.34 + 0.16 * lift, 0.34)
			actor.hands(Vector3(-0.54, 1.22 + 0.22 * lift, 0.44), tray - Vector3.UP * 0.089)
			_station.put("empty", actor.transform * tray).rotation_degrees = Vector3(28, -21, 9)
		36, 37: _finish_batch(n, actor, u, phrase)
		38:
			_station.put("cup", Vector3(0.78, TOP, 0.43))
			_station.put("cup_2", Vector3(0.97, TOP, 0.39))
		39:
			var cup := Vector3(0.41, 1.87 - 0.12 * u, 0.39)
			actor.hands(Vector3(-0.12, 1.82, 0.26), cup - Vector3(0, 0.033, 0))
			_station.goods("saucer", "saucer", actor.transform * cup)
			_station.tea("cup", actor.transform * cup + Vector3.UP * 0.043, 0, t)
			_station.goods("towel", "towel", Vector3(-0.89, TOP, 0.58))


func _phone(actor, seconds: float, u: float, phrase: int) -> void:
	var draw := smoothstep(0, 0.18, u) * (1 - smoothstep(0.83, 1.0, u))
	var hand := Vector3(0.39, 0.85 + 0.58 * draw, 0.35)
	actor.hands(actor.left.position, hand)
	var position: Vector3 = actor.transform * hand + Vector3(-0.039, 0.073, 0.083)
	_station.put("phone", position)
	if phrase == 1 and seconds >= Sheet.PHONE_STATIC_AT and seconds < Sheet.LINES[46][1]:
		var snow := _station.put("snow", position + Vector3(0, 0.034, 0.037))
		if not GamePrefs.reduced_motion and floori(seconds * 9.0) % 2 == 1:
			snow.rotation.z = PI


func _finish_batch(stanza: int, actor, u: float, phrase: int) -> void:
	var send := smoothstep(0.02, 0.37, u) if stanza == 37 else 0.0
	for i in 2:
		var verify := 0.0
		if stanza == 36 and phrase == i:
			verify = sin(PI * smoothstep(0.35 * i, 0.35 * i + 0.32, u))
		var at := Vector3((i * 2 - 1) * (0.37 + verify * 0.24) + 2.9 * send, TOP + 0.72 * verify, 0.58)
		if at.x > 2.49:
			continue
		_station.put("baked_%d" % i, at)
		_station.put("tag_%d" % i, at + Vector3(0, 0.054, 0.24))
		if stanza == 37 or phrase > i:
			_station.put("check_%d" % i, at + Vector3(0, 0.047, 0.251))
		if stanza == 36 and phrase == i:
			actor.hands(at + Vector3(-0.19, 0.02, -0.016), at + Vector3(0.19, 0.02, -0.016))
	if stanza == 37:
		var at := Vector3(-0.57 + 0.78 * sin(smoothstep(0.38, 0.96, u) * TAU), TOP, 0.54)
		var towel := _station.goods("towel", "towel", at)
		towel.scale.z = 1.0 - 0.47 * smoothstep(0.72, 0.86, u)
		if phrase >= 1:
			actor.hands(at + Vector3(-0.06, 0.135, 0), at + Vector3(0.17, 0.125, 0))


func _group(n: int, t: float, progress: float, voice: float) -> void:
	var sway := sin(t * PI * 1.35)
	var beat := 0.041 * sway
	match n:
		10:
			var senior := shop.pose("slender", 0.0, 0.02, "knead", t, 8, 11, 3 + voice * 4)
			var brush := Vector3(-0.21 + 0.07 * sway, 1.24, 0.49)
			senior.hands(brush, Vector3(0.24, 1.03, 0.47))
			props.put("brush", senior.transform * brush)
			shop.pose("tomas", -1.17 + beat, 0, "roll", t, 2, 14 * sway, -14, voice)
			var ben := shop.pose("ben", 1.03 + beat, 0, "tray", t, -10, -12, 8, voice)
			var pinch := Vector3(-0.09, 1.32 + sway * 0.04, 0.47)
			ben.hands(pinch, Vector3(0.26, 1.01, 0.46))
			props.put("sifter", ben.transform * pinch).rotation.z = -0.67
			shop.pose("eli", 2.13, 0, "stir", t, -11, -16, 13)
			props.put("loaded", Vector3(1.03, TOP, 0.56))
			shop.prop("dough", "dough", Vector3(0, TOP, 0.56))
			shop.prop("pot", "kettle", Vector3(-2.07, TOP, 0.58))
			shop.prop("mix", "bowl", Vector3(2.09, TOP, 0.54))
			for i in 3:
				props.put("roll_%d" % i, Vector3(-1.37 + i * 0.2, TOP, 0.55))
		20:
			var spread := 1.22 - 0.21 * smoothstep(0, 0.48, progress)
			shop.pose("slender", 0, -0.21, "present", t, 0, 14 * sway, voice * 4)
			shop.pose("tomas", -spread + beat, 0, "present", t, 20, 8, -6, voice)
			shop.pose("ben", spread + beat, 0, "present", t, -20, -8, -4, voice)
			props.put("loaf", Vector3(0, TOP, 0.61))
			props.put("salt", Vector3(-1.18, TOP, 0.5))
		30:
			var senior := shop.pose("slender", -0.17, -0.42, "hold", t, 14, 8, 12 + voice * 4)
			var cloth := Vector3(0.18, 1.57 + beat, 0.42)
			senior.hands(Vector3(-0.31, 1.01, 0.58), cloth)
			shop.prop("towel", "towel", senior.transform * cloth, Vector3(70, 0, 4))
			shop.pose("tomas", -1.42, 0, "knead", t, 10, 12, -7, voice)
			shop.pose("ben", 0.69, 0, "tray", t, -7, -8, 6, voice)
			shop.pose("eli", 1.87, 0, "fold", t, -9, -8, 18)
			props.put("scale", Vector3(-2.14, TOP, 0.49))
			shop.prop("mix", "bowl", Vector3(-0.71, TOP, 0.64))
			shop.prop("dough", "dough", Vector3(-1.42, TOP, 0.52))
			props.put("loaded", Vector3(0.61, TOP, 0.55))
			shop.prop("dough_eli", "dough", Vector3(1.81, TOP, 0.54))
		40:
			_hero(t, voice, progress)


func _hero(t: float, voice: float, progress: float) -> void:
	shop.bench.hide()
	shop.pose("eli", 2.63, -0.02, "cup", t, -28, -13, -4)
	var open := smoothstep(0.07, 0.31, progress) - 0.73 * smoothstep(0.32, 0.48, progress)
	open += 0.73 * smoothstep(0.49, 0.71, progress)
	var sway := sin(t * 2.86) * (1.0 - smoothstep(0.61, 0.93, progress))
	var lift := smoothstep(0.62, 0.86, progress)
	for who in ["tomas", "slender", "ben"]:
		var tall: bool = who == "slender"
		var side := -1 if who == "tomas" else (1 if who == "ben" else 0)
		var actor := shop.pose(who, side * 1.36, -0.09 if tall else 0.19,
			"cheer", t, -15 * side, -5 * side + 11 * sway, 4 * voice if tall else -8, 0.0 if tall else voice)
		var reach := Vector3(0.33, 1.72 if tall else 1.18, 0.38)
		reach = reach.lerp(Vector3(1.21 if tall else 0.81, 2.34 if tall else 1.39, 0.1), open)
		var wave := Vector3.UP * (0.2 * sway + side * 0.21 * lift)
		actor.hands(reach * Vector3(-1, 1, 1) - wave, reach + wave)


func toast(t: float) -> void:
	_hero(t, 0, 1.0)
	for who in ["tomas", "slender", "ben", "eli"]:
		var actor := shop.actor(who)
		var tall: bool = who == "slender"
		var side := 1 if who in ["slender", "tomas"] else -1
		var lift := smoothstep(0, 0.74, t)
		var start := Vector3(0.36 * side, 1.72 if tall else 1.16, 0.34)
		var top := Vector3(0.51 * side, 2.78 if tall else 2.0, 0.16)
		var hand := start.lerp(top, lift)
		actor.head.rotation.z = -0.18 * side * lift
		actor.head.rotation.x = -0.17 * lift
		var rest := Vector3(-side * 0.46, 1.15 if tall else 0.82, 0.21)
		actor.hands(hand if side < 0 else rest, hand if side > 0 else rest)
		actor.mug.hide()
		var at := actor.transform * (hand + Vector3(side * 0.104, -0.07, 0.015))
		props.tea("cup_" + who, at, PI if side > 0 else 0, t)


func _background(stanza: int, seconds: float) -> void:
	# Keep the back counter fixed as each solo passes in front of it.
	if stanza >= 40:
		return
	var queue := smoothstep(289.0, 291.25, seconds) - smoothstep(296.2, 298.9, seconds)
	if queue > 0:
		for i in 4:
			var x := -5.9 + 3.91 * queue - i * 0.63
			var customer := shop.pose("customer" if i == 0 else "visitor_%d" % i, x,
				-2.64 - i * 0.21, "walk" if queue < 1 else "listen", seconds, 42 - 9 * i)
			customer.scale.y = [1.0, 1.11, 0.96, 1.06][i]
			customer.apron.hide()
		props.put("rail", Vector3(-2.54, 1.27, -1.41))
	for who: String in BACK_COUNTER:
		if who == "eli" and stanza in [0, 10, 30]:
			continue
		var x: float = BACK_COUNTER[who]
		var spot := Vector3(x, 0, -1.48)
		var action := "stir" if who in ["ruth", "nora"] else "knead"
		var look := 5.0 if x < 0 else -5.0
		shop.pose(who, x, -2.02, action, seconds, look - 24 * queue, 3 - 38 * queue, -3, 0, 0.54)
		props.put("station_" + who, spot)
		var kind := "bowl" if action == "stir" else "dough"
		shop.prop("rear_" + who + kind, kind, spot + Vector3.UP * 0.91)


func _acting(n: int, actor, t: float, u: float, phrase: int) -> void:
	var main := smoothstep(0.15, 0.34, u) * (1 - smoothstep(0.72, 0.92, u))
	var beat := sin(t * 4.24)
	var chest := Vector3(-0.065, 1.81 if actor.tall else 1.32, 0.28)
	var forward := Vector3(0.68, 1.83 if actor.tall else 1.43, 0.39)
	forward.y += beat * 0.04
	var outward := Vector3(-forward.x, forward.y, forward.z)
	if n in [2, 5, 7, 9, 11, 12, 16, 22, 24, 25, 26, 27, 28, 31, 33, 34, 35]:
		var edge := 1.31 if actor.tall else 0.94
		if n not in [2, 16, 24, 26]:
			_station.put("scale", Vector3(-edge, TOP, 0.66))
		_station.goods("mix", "bowl", Vector3(0.89 if n == 2 else -edge + 0.39, TOP, 0.63))
		_station.goods("towel", "towel", Vector3(-edge, TOP, 1.07))
	if n in [5, 7, 11, 12, 16, 22, 25, 26, 28, 31, 33, 34, 35]:
		_station.put("loaded_edge", Vector3(1.31 if actor.tall else 0.99, TOP, 0.66))
	if n in [1, 25, 31, 33, 34]:
		_station.goods("dough", "dough", Vector3(0.55 if n == 1 else 0.0, TOP, 0.6))
	match n:
		2, 22, 33:
			actor.hands(chest, Vector3(0.28, 1.35, 0.39).lerp(forward, 0.58 + main * 0.42))
			actor.right.rotation.z = -1.5
		4, 8, 34:
			var up := Vector3(0.0, main * 0.24 + 0.21 * smoothstep(0.69, 0.81, u), 0.0)
			actor.hands(chest, forward + up)
			actor.right.rotation.z = -1.38
		5, 6:
			var palm := Vector3(0.41, (1.51 if n == 5 else 1.2) + main * 0.17, 0.37)
			actor.hands(outward if n == 5 else Vector3(-0.47, 1.03, 0.56), palm)
			actor.right.rotation.z = -1.41
			_station.goods("crust", "loaf", actor.transform * palm + Vector3(0, 0.049, 0.06),
				Vector3.ZERO, 0.86)
		7:
			if phrase == 1:
				actor.hands(outward, Vector3(0.18, 1.116, 0.47))
				actor.left.rotation.z = 1.43
		9:
			var at := Vector3(0.43, 1.51 + 0.57 * main, 0.34)
			actor.hands(chest, at)
			actor.right.hide()
			_station.put("count", actor.transform * at, -0.19)
		12, 13, 26, 27, 38:
			var spread := 0.45 + 0.43 * main
			if n == 12:
				spread = 0.43
			var offset := Vector3(0.0, 0.39 * (1.0 - main), 0)
			actor.hands(outward * Vector3(spread, 1, 1) - offset, forward * Vector3(spread, 1, 1) - offset)
			actor.left.rotation.z = 1.41
			actor.right.rotation.z = -1.41
		21:
			actor.hands(chest, forward * Vector3(0.53, 1.0, 1.0))
		24:
			actor.hands(Vector3(-0.18, 1.04, 0.47), Vector3(0.33, 1.14 + 0.42 * main, 0.42))
		25, 31:
			actor.hands(outward * Vector3(1.24, 1.09, 1), chest)
			actor.left.rotation.z = 1.47
		29:
			if phrase == 0:
				actor.hands(Vector3(-0.4, 1.35, 0.26), Vector3(0.24, 1.13, 0.51))
		36:
			for i in [-1, 1]:
				_station.goods("bag_%d" % i, "bag", Vector3(i * 1.17, TOP, 0.61))
		37:
			if phrase == 2:
				var cloth := Vector3(-0.39, 1.69, 0.36)
				actor.hands(cloth, forward)
				_station.goods("towel", "towel", actor.transform * cloth, Vector3(71, 0, -9))
