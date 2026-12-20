extends RefCounted

const Theatre := preload("res://scripts/gameplay/ruth/theatre.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Face := preload("res://scripts/gameplay/bakery/expression.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Dance := preload("res://scripts/gameplay/ruth/dance.gd")
const STAFF := ["nora", "tomas", "slender", "eli", "june", "ben"]
const WORK := [Vector3(-3.17, 0, -1.55), Vector3(-1.22, 0, -1.47),
	Vector3(-0.62, 0, -0.085), Vector3(0.51, 0, -0.085), Vector3(1.48, 0, -0.09),
	Vector3(3.75, 0, -0.54)]
const SUPPORT := [Vector3(-3.08, 0, -0.48), Vector3(-1.81, 0, -0.29),
	Vector3(-0.68, 0, -0.08), Vector3(0.61, 0, -0.72), Vector3(1.76, 0, -0.34),
	Vector3(3.04, 0, -0.57)]
const WINGS := [Vector3(-3.64, 0, -0.73), Vector3(-2.08, 0, -0.74),
	Vector3(-1.19, 0, 0.35), Vector3(0.14, 0, -0.67), Vector3(1.36, 0, 0.05),
	Vector3(2.72, 0, -0.42)]
const WATCH := [Vector3(-3.36, 0, -0.54), Vector3(-1.95, 0, -0.33),
	Vector3(-0.14, 0, 1.19), Vector3(0.2, 0, -1.02), Vector3(1.17, 0, -0.67),
	Vector3(3.12, 0, -0.51)]

var shop: Theatre
var faces: Dictionary[String, Face] = {}
var q: float
var t: float
var beat: float
var voice: float
var motion: float
var slide: float


func build(stage: Theatre) -> void:
	shop = stage
	for who: String in STAFF + ["ruth"]:
		faces[who] = Face.new(shop.actor(who))
	shop.actor("ben").act(WORK[5], "sweep", 0, 0, 0, 0, 0, 1)
	for id: String in ["senior", "trainee", "packing"]:
		shop.prop(id, "dough", Vector3.ZERO)
	shop.prop("mix", "bowl", Vector3.ZERO)
	shop.prop("batch", "dozen", Vector3.ZERO)
	shop.prop("tin", "tray", Vector3.ZERO)
	shop.prop("saved", "roll", Vector3.ZERO)
	shop.prop("order", "loaf", Vector3.ZERO)
	var spoon := Kit.new()
	spoon.box(Vector3(0, 0.03, 0), Vector3(0.029, 0.396, 0.028), Theatre.Joinery.WOOD, Kit.WOOD)
	spoon.oval(Vector3(0, -0.18, 0), Vector3(0.071, 0.092, 0.024), Theatre.Joinery.WOOD, 6)
	shop.props["spoon"] = spoon.build(shop)


func play(cue: float, seconds: float, pulse: float, mouth: float) -> void:
	q = cue
	t = seconds
	beat = pulse
	voice = mouth
	motion = 0.24 if GamePrefs.reduced_motion else 1.0
	slide = Theatre.slide(q)
	for face: Face in faces.values():
		face.reset()
	_lead()
	for i in STAFF.size():
		_baker(i)
	_trays()


func _actor(who: String, at: Vector3, action: String, time: float, yaw: float, turn: float,
		nod: float, strength := 1.0) -> Worker:
	var solo := who == "ruth" and q < 31.0
	var singing := q >= 0 and q < 31 and (solo or (q >= 21 and who != "eli"))
	var mouth := voice if singing or solo else 0.0
	var a := shop.pose(who, at.x, at.z, action, time, yaw, turn, nod, mouth, strength)
	a.cap.hide()
	if not a.tall:
		a._smile.visible = (q >= 15 or (who == "ruth" and (q >= 10 and q < 14 or q >= -3 and q < -2.27))) and mouth < 0.1
		if singing and mouth > 0.1 and q >= 15:
			faces[who].sing_note(0.61 + 0.36 * mouth, 0.26 + mouth * 0.77)
	return a


func _lead() -> void:
	var from := Vector3(-1.64, 0, -0.08)
	var open := smoothstep(-1.7, -1.49, q)
	var around := smoothstep(-1.49, -1.30, q)
	var aisle := smoothstep(-1.30, -1.0, q)
	var at := from.lerp(Vector3(-3.28, 0, -0.12), open)
	at.z += 2.07 * around
	at.x += 3.28 * aisle
	var yaw := -88 * open + 88 * around + 83 * aisle - 83 * smoothstep(-1.14, -0.98, q)
	if q < -1.69:
		var talk := smoothstep(-4.12, -3.86, q) - smoothstep(-3.54, -3.15, q)
		var appeal := smoothstep(-3.06, -2.76, q)
		var falter := smoothstep(-2.31, -2.18, q)
		var stop := smoothstep(-2.15, -1.79, q)
		var wait := smoothstep(-2.97, -2.81, q) - smoothstep(-2.23, -2.14, q)
		var search := 16 * _arc(-3.73, -3.22) + 24 * _arc(-2.79, -2.37)
		var work := (1 - stop) * (1 - wait)
		var ruth := _actor("ruth", at, "stir", t * 0.59, 9 * talk + 17 * appeal,
			42 * talk + 36 * appeal - 59 * falter + 37 * stop + search,
			5 - 16 * talk - 16 * appeal + 26 * falter - 21 * stop, work)
		ruth._eyes.scale.y *= 1 - 0.93 * _arc(-2.25, -2.23)
		ruth.head.rotation.z += 0.076 * wait
		var spoon := Vector3(0.095 * sin(t * 3) * work, 1.23 + 0.045 * wait, 0.63)
		spoon = spoon.lerp(Vector3(0.26, 1.02, 0.46), smoothstep(-1.83, -1.76, q))
		ruth.hands(Vector3(-0.19, 1.13, 0.65), spoon)
		return
	if q < -1.0:
		_actor("ruth", at, "walk", t, yaw, 12, 5, motion)
		return
	var invite := smoothstep(3.74, 4.15, q) - smoothstep(5.54, 6.3, q)
	var guide := smoothstep(8.76, 9.22, q) - smoothstep(12.42, 13.0, q)
	var bench := smoothstep(17.62, 18.17, q) - smoothstep(18.61, 19.05, q)
	var approach := smoothstep(6, 7.52, q) - smoothstep(15.25, 16.41, q)
	at.x += 0.94 * approach + 0.32 * bench
	at.z -= 0.31 * smoothstep(19.62, 20.67, q) + 0.51 * smoothstep(21.68, 23.48, q)
	yaw = -124 * invite - 101 * guide - 118 * bench + 45 * _arc(6, 7)
	var look := 28 * sin(q * 3.18) - 33 * invite - 19 * guide - 29 * bench
	var nod := 9.0 - 12 * smoothstep(-0.95, 1, q) - 14 * invite + 12 * _arc(13.92, 15)
	var action := "listen"
	match floori(q):
		-1: action = "rest"
		1, 2: action = "heart"
		3, 7, 10, 11, 13, 15, 17: action = "talk"
		6, 8, 18: action = "point"
		12, 16, 19, 20: action = "present"
		14:
			action = "rest"
			look *= 0.16
			nod += 4 * _arc(14, 14.85)
	if q >= 21 and q < 32:
		_dance("ruth", at, 0)
		return
	if q >= 32:
		var turn := smoothstep(32.14, 32.69, q)
		var aside := smoothstep(32.1, 33.18, q)
		var back := smoothstep(37.65, 38.74, q)
		at.x += 1.93 * aside + 0.41 * back
		at.z -= 0.57 * aside + 1.17 * back
		yaw = -72 * turn + 49 * back
		look = -29 * turn + 41 * back + 36 * smoothstep(39.32, 39.92, q)
		nod = 15 * _arc(32, 32.49) - 18 * turn - 12 * smoothstep(35, 35.3, q) + 31 * back
		action = "heart" if q < 32.46 or q >= 37.82 else "present"
	if q >= 37.9:
		yaw = -34 + 71 * smoothstep(39, 39.9, q)
		look = -31 + 42 * smoothstep(39, 39.62, q)
		nod = -5 + 11 * smoothstep(39, 39.62, q)
	var lead := _actor("ruth", at, action, t, yaw, look, nod, 0.73 * motion)
	if q >= 14 and q < 15:
		lead._eyes.scale.y *= 1.0 - 0.88 * _arc(14.29, 14.78)
	if q >= 3 and q < 4:
		lead.hands(Vector3(-0.22, 1.06, 0.36), Vector3(0.29, 1.02 + 0.48 * _arc(3, 3.9), 0.44))
	elif q >= 32.35 and q < 33.64:
		var spread := smoothstep(32.35, 32.71, q) - smoothstep(33.32, 33.64, q)
		var from_left := Vector3(-0.15, 1.06, 0.26)
		var from_right := Vector3(-0.06, 1.19, 0.25)
		if q > 33.32:
			from_left = Vector3(-0.21, 1.36, 0.41)
			from_right = Vector3(0.21, 1.36, 0.41)
		lead.hands(from_left.lerp(Vector3(-0.45, 1.42, 0.64), spread),
			from_right.lerp(Vector3(0.27, 1.45, 0.70), spread))
	elif q >= 33.64 and q < 37.82:
		clap(lead, beat, motion)


func _baker(i: int) -> void:
	var who: String = STAFF[i]
	var join := smoothstep(16.87 + i * 0.04, 17.68, q)
	var at: Vector3 = WORK[i].lerp(SUPPORT[i], join)
	if i == 2:
		at.x += 0.32 * smoothstep(18.12, 18.69, q)
	if q >= 21 and q < 32:
		_dance(who, at, i - 3 if i < 3 else i - 2)
		return
	if q >= 32:
		if i == 2:
			return # The audience directs both sides of the handshake and lift.
		var clear := smoothstep(32.38, 33.51, q)
		var home := smoothstep(37.91, 39.42, q)
		at = WINGS[i].lerp(WATCH[i], clear).lerp(WORK[i], home)
		var side := signf(at.x)
		var a := _actor(who, at, "walk" if home > 0 and home < 1 else "rest", t + i,
			-43 * side * (1 - home), -24 * side * (1 - home), -12 - 18 * smoothstep(35, 35.27, q) + 36 * home, motion)
		if home >= 1:
			var work: String = ["stir", "pack", "", "fold", "pack", "sweep"][i]
			_actor(who, at, work, t + i, 180 if i < 2 else 0, 0, 4, motion * 0.72)
		elif q < 37.7:
			clap(a, beat + i * 0.14, motion)
		return
	var time := lerpf(t * (0.56 + i * 0.041) + i * 0.39, beat * 0.6, smoothstep(11, 13.78, q))
	var notice := smoothstep(10.32 + 0.19 * i, 13.3, q)
	var turn := -signf(at.x) * (23 * notice + 21 * join)
	var nod := 3.0 - 14 * notice - 6 * join
	var yaw := 0.0
	var action: String = ["stir", "tray", "knead", "fold", "pack", "sweep"][i]
	if q >= 16.22 and i in [2, 3, 4]:
		action = "rest"
	if i == 1:
		yaw = 180 * (smoothstep(-2.98, -2.53, q) - smoothstep(12.09, 12.68, q))
		if q > -2.36 and q < 11.88:
			action = "pack"
	if i == 0:
		yaw = (180 - 143 * join) * (1 - smoothstep(20.64, 21, q))
		turn += -46 * _arc(-3.9, -3.41)
		nod += 11 * _arc(-3.78, -3.6)
		if join > 0:
			action = "present"
	elif i == 2:
		nod += 8 - 13 * smoothstep(9.49, 10.12, q) - 7 * smoothstep(15.1, 15.45, q)
		turn += 31 * _arc(5.85, 6.97) + 28 * _arc(9.49, 10.29) + 25 * _arc(12.73, 13.87)
		if q > 4.85 and q < 5.72 or q > 14.82:
			action = "rest"
	elif i == 3:
		var glance := _arc(-2.71, -2.54)
		turn -= 42 * glance
		nod -= 17 * glance
		turn -= 31 * _arc(11, 11.71) + 28 * _arc(12.81, 14)
		nod += 14 * _arc(11.28, 11.66) - 26 * _arc(13, 13.93)
	elif i == 4:
		turn += 27 * _arc(-2.66, -2.48)
		turn -= 17 * _arc(-2, -1.65) + 16 * _arc(1.95, 2.36)
	elif i == 5:
		at.x += (0.31 * sin(t * 0.69) * motion - 0.51 * _arc(6, 7)) * (1 - join)
		at.z += 2.54 * (smoothstep(6.66, 7.83, q) - smoothstep(8.75, 9.91, q))
		at.x -= 1.13 * _arc(7.75, 9.21)
		yaw = (-44 - 29 * _arc(7.74, 9.3)) * (1 - smoothstep(20.56, 21, q))
		if q > 16.88:
			action = "rest"
	var a := _actor(who, at, action, time, yaw, turn, nod, (0.7 + 0.3 * notice) * motion)
	if i == 2 and q > 14.8 and q < 16.42:
		a.head.rotation.x += 0.39 * (1 - smoothstep(15.08, 15.64, q))
	if q >= 20.13:
		var rise := smoothstep(20.13, 20.85, q)
		a.head.rotation.x -= rise * 0.17
		a.hands(Vector3(-0.4, 1 + rise * 0.29, 0.24), Vector3(0.39, 1 + rise * 0.35, 0.32))


func _dance(who: String, at: Vector3, place: int) -> void:
	var slot := place + 3
	var side := signi(place)
	var start: Vector3 = Dance.TRAYS[slot]
	if absi(place) == 3:
		start.x -= side * 0.53 * (smoothstep(22.61, 23.02, q) - smoothstep(23.87, 24.28, q))
		start.z += 0.20 * (smoothstep(22.14, 22.35, q) - smoothstep(22.61, 22.89, q))
		start.z += 0.20 * (smoothstep(23.87, 24.12, q) - smoothstep(24.33, 24.5, q))
	var end: Vector3 = Vector3(0, 0, 1.13) if place == 0 else WINGS[slot if place < 0 else slot - 1]
	var enter := smoothstep(21.32, 22.35, q)
	if who == "eli":
		at.z -= 0.33 * _arc(21.32, 22.35)
	var finish := smoothstep(31.47, 32, q)
	var final := smoothstep(30.06, 30.73, q)
	var dance := (1 - final) * motion * smoothstep(21.4, 22.3, q)
	var travel := Dance.mark(slot, beat + 0.19, start, end) - Dance.mark(slot, beat - 0.19, start, end)
	var run := smoothstep(0.025, 0.28, travel.length())
	var active := smoothstep(258.8, 260, beat)
	var swing := sin(PI * beat * 0.5) * dance
	var step := sin(PI * beat) * dance
	var brace := (1 - run) * active
	var sway := swing * brace
	var kick := step * brace * (smoothstep(282, 283, beat) - smoothstep(291, 292, beat))
	at = at.lerp(Dance.mark(slot, beat, start, end), enter)
	at.x += 0.108 * sway
	var stride := PI * (beat + clampf(beat - 260, 0, 52))
	var back := smoothstep(0, 0.12, -travel.z - absf(travel.x))
	var yaw := (swing * 11 - side * 9) * active * (1 - finish)
	var facing := rad_to_deg(atan2(travel.x, absf(travel.z)))
	yaw = lerpf(yaw, facing, run) - side * (21 if who == "slender" else 43) * finish
	var nod := -4.0 - 12 * final + 3 * step + 8 * run
	var a := _actor(who, at, "walk", stride / 7.0, yaw, -yaw * 0.47, nod, dance * (0.62 + run * 0.62))
	if active > 0:
		Dance.feet(a, stride, run * motion, kick, sway, back)
	a.chest.rotation.x += 0.15 * run * motion
	a.chest.rotation.z = -0.144 * sway
	a.chest.rotation.y = 0.12 * step * (1 - run)
	var level := a.chest.position.y + (0.52 if a.tall else 0.42)
	if a.tall:
		level -= 0.47 * (1 - enter)
	var hand := 0.34 + 0.02 * enter
	var left := Vector3(-hand, level - 0.082 * step, 0.37)
	var right := Vector3(hand, level - 0.082 * step, 0.37 + 0.11 * swing)
	var raise := smoothstep(22.84, 23.15, q) - smoothstep(24.46, 24.73, q)
	left.y += (0.29 + 0.20 * step) * raise
	right.y += (0.29 - 0.20 * step) * raise
	if active > 0:
		# Open from the heart, punch up in pairs, then pass a wave down the line.
		var invite := smoothstep(262.6, 264, beat) - smoothstep(274, 275.8, beat)
		var punch := smoothstep(280.7, 282.4, beat) - smoothstep(292, 293, beat)
		var line := smoothstep(294.72, 296.0, beat) - smoothstep(300, 301.2, beat)
		var ripple := sin(PI * beat * 0.5 - place * 0.62) * motion
		var open := smoothstep(304.8, 306.1, beat)
		var height := 0.27 * open + 0.39 * final + 0.32 * punch + 0.09 * line
		var accent := (0.29 * step * punch + 0.40 * ripple * line + 0.17 * sway * open)
		var width := 0.405 + 0.105 * open + 0.08 * swing * invite - 0.06 * line
		left = left.lerp(Vector3(-width, level + height - accent, 0.24), active)
		right = right.lerp(Vector3(width, level + height + accent, 0.24), active)
		var heart := Vector3(0.05, level + 0.04, 0.32)
		if side >= 0:
			left = left.lerp(heart, invite)
		if side <= 0:
			right = right.lerp(heart + Vector3(0.1, 0, 0), invite)
		var pump := sin(stride) * motion * (1 - 2 * back)
		left = left.lerp(Vector3(-0.32, level - 0.18 + 0.14 * pump, 0.23 + 0.29 * pump), run)
		right = right.lerp(Vector3(0.32, level - 0.18 - 0.14 * pump, 0.23 - 0.29 * pump), run)
	if a.tall:
		a.head.rotation.x -= voice * 0.09
		var tuck := smoothstep(259.7, 260.8, beat) - smoothstep(262.45, 263.8, beat)
		tuck += _arc(286.8, 290.8) + _arc(301.4, 305.4) + _arc(308.36, 311.99)
		left = left.lerp(Vector3(-0.08, 1.63, 0.34), tuck)
	if q >= 26:
		a._action = "wave"
	if a.tall:
		left = left.lerp(Vector3(-0.39, 1.14, 0.24), finish)
		right = right.lerp(Vector3(0.39, 1.17, 0.25), finish)
	elif place == 0:
		left = left.lerp(Vector3(-0.15, 1.06, 0.26), finish)
		right = right.lerp(Vector3(-0.06, 1.19, 0.25), finish)
	else:
		left = left.lerp(Vector3(-0.21, 1.36, 0.41), finish)
		right = right.lerp(Vector3(0.21, 1.36, 0.41), finish)
	a.hands(left, right)


func bench() -> void:
	var spoon := shop.prop("spoon", "", Vector3(-1.6 - slide, 1.15, 0.69), Vector3(-10, 0, -14))
	var stir := 1.0 - smoothstep(-1.82, -1.765, q)
	var ruth := shop.actor("ruth")
	spoon.position = Vector3(-1.30 - slide, 0.956, 0.38).lerp(ruth.transform * ruth.right.position, stir)
	spoon.rotation.z = lerpf(-PI / 2, -0.2, stir)
	shop.prop("mix", "bowl", Vector3(-3.17, 0.89, -2.2))
	for i in 3:
		var clear := smoothstep(16.1, 17.1, q)
		if i > 0:
			clear -= smoothstep(38.9, 39.4, q)
		var x: float = WORK[i + 2].x
		var at := Vector3(x + signf(x) * slide, 0.92, 0.52 + 0.42 * clear)
		if i == 0:
			at.x -= 0.55 * clear
		if (i == 2 and q < 21) or (i == 1 and q >= 38):
			at.y += 0.035 * (1 - clear)
		var dough := shop.prop(["senior", "trainee", "packing"][i], "dough", at)
		if q < 16.22:
			var press := clampf((1.12 - shop.actor(STAFF[i + 2]).left.position.y) * 12, 0, 1)
			dough.scale = Vector3(1 + 0.11 * press, 1 - 0.21 * press, 1 + 0.09 * press)
	shop.prop("saved", "roll", Vector3(-0.22 - slide, 0.913, 0.77))
	var serve := smoothstep(39.28, 39.82, q)
	var loaf := Vector3(-0.71 - slide, 0.918, 1.024)
	if serve > 0:
		var baker := shop.actor("slender")
		loaf = loaf.lerp(Vector3(-0.47, 1.23, 0.75), serve)
		var reach := smoothstep(39, 39.46, q)
		baker.hands(baker.left.position.lerp(baker.to_local(loaf + Vector3(-0.19, 0.08, 0)), reach),
			baker.right.position.lerp(baker.to_local(loaf + Vector3(0.19, 0.08, 0)), reach))
	shop.prop("order", "loaf", loaf)


func _trays() -> void:
	var tomas := shop.actor("tomas")
	var nora := shop.actor("nora")
	var tin := Vector3(1.33 + slide, 0.916, 0.465)
	if q >= 21:
		var plate := nora.transform * Vector3(0, 1.14, 0.51)
		shop.prop("batch", "dozen", _relay(nora, tomas, plate, -1.0))
		shop.prop("tin", "tray", _relay(shop.actor("ben"), shop.actor("june"), tin, 1.0))
		return
	shop.prop("tin", "tray", tin)
	var pass_to_nora := smoothstep(18.9, 19.62, q)
	var lower := smoothstep(-2.55, -2.5, q) - smoothstep(11.85, 12.33, q)
	var carry := tomas.transform * Vector3(0, 1.15, 0.57)
	carry.x += 0.52 * _arc(-5, -4.17)
	carry.y -= 0.17 * lower
	var ledge := Vector3(-1.1, 0.89, -2.33)
	var set_down := smoothstep(-2.55, -2.5, q) - smoothstep(11.87, 12.23, q)
	var plate := carry.lerp(ledge, set_down)
	plate = plate.lerp(nora.transform * Vector3(0, 1.14, 0.51), pass_to_nora)
	shop.prop("batch", "dozen", plate, Vector3(0, 180 if set_down > 0.2 else 0, 0))
	if set_down < 0.67:
		var owner := nora if pass_to_nora > 0.5 else tomas
		owner._action = "tray"
		var edge := owner.basis.x * 0.43
		owner.hands(owner.to_local(plate - edge), owner.to_local(plate + edge))
		shop.props["batch"].rotation.y = owner.rotation.y


func _relay(outer: Worker, inner: Worker, start: Vector3, side: float) -> Vector3:
	var rest := Vector3(side * (0.72 + slide), 0.916, 0.465)
	if q >= 24.46:
		return rest
	# Both pairs share the load on “trays” and pass it back on “to rise”.
	var across := smoothstep(22.98, 23.35, q) - smoothstep(23.58, 23.94, q)
	var lift := smoothstep(22.48, 22.94, q)
	var lower := smoothstep(23.95, 24.28, q)
	var high := outer.position.lerp(inner.position, across)
	high += Vector3(0, 1.55 + 0.115 * motion * sin(PI * beat), 0.68)
	if side < 0:
		high.x -= 0.18 * across # Leave Slenderman room to turn beside Tomas.
	var tray := start.lerp(high, lift).lerp(rest, lower)
	var release := smoothstep(24.28, 24.46, q)
	var take := 1.0 if side < 0 else smoothstep(22.24, 22.46, q)
	var rim := smoothstep(21.52, 22.42, q) if side < 0 else 1.0
	_tray_grip(outer, tray, take - release, rim)
	if across > 0:
		_tray_grip(inner, tray, 1.0, 1.0)
	return tray


func _tray_grip(a: Worker, tray: Vector3, weight: float, rim: float) -> void:
	var center := a.to_local(tray)
	if absf(center.x) > 1.1 or weight <= 0:
		return
	# The rear rim sits 0.245 from center. Let the nearer hand keep its grip
	# as the opposite hand opens, until the next baker can support that edge.
	var grips: Array[Vector3] = []
	for i in 2:
		var sign_x := float(i * 2 - 1)
		var reach := sign_x * 0.28 - center.x
		var hold := weight * (1 - smoothstep(0.62, 0.81, absf(reach)))
		var palm := a._limbs[i].palm
		var free := palm.position - palm.basis.y * 0.067
		var edge := Vector3(clampf(reach, -0.34, 0.34), 0.034, -0.302)
		var target := center + Vector3(sign_x * 0.43, 0, 0).lerp(edge, rim)
		grips.append(free.lerp(target, hold))
	a._action = "tray"
	a.hands(grips[0], grips[1])


static func clap(a: Worker, beat_time: float, scale: float) -> void:
	var apart := 0.052 + scale * 0.223 * absf(sin(PI * beat_time))
	var y := 1.36 + 0.07 * scale * cos(PI * beat_time)
	a.hands(Vector3(-apart, y, 0.41), Vector3(apart, y, 0.41))


func _arc(start: float, end: float) -> float:
	return sin(PI * smoothstep(start, end, q))
