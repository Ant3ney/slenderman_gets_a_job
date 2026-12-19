extends "res://scripts/gameplay/bakery/bakery.gd"

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Lighting := preload("res://scripts/gameplay/bakery/lighting.gd")
const Accuser := preload("res://scripts/gameplay/confrontation/accuser.gd")
const Lurker := preload("res://scripts/gameplay/night/lurker.gd")
const HOOK := Vector3(4.3, 2.13, 1.21)
const CLOCK := Vector3(-2.175, 3.07, -3.259)

var lighting: Lighting
var entry: FrontDoor
var _hour: Node3D
var _minute: Node3D
var _outsider := Accuser.new()
var _shadow := Lurker.new("thorn")
var _runner := Worker.new("resident")
var _peel: Node3D
var _night: MeshInstance3D
var _dust: MeshInstance3D


class FrontDoor extends "res://scripts/gameplay/bakery/market_door.gd":
	# The dawn after the raid has the same shopfront without market day bunting.
	func _market() -> void:
		var street := Kit.new()
		for x in 13:
			for z in 14:
				street.box(Vector3(0.49 + x * 0.71, -0.058, (z - 7) * 0.51),
					Vector3(0.705, 0.099, 0.5), Color("#87757b").darkened(0.046 * ((x + z) % 4)), Kit.STONE)
		for i in range(-4, 9):
			var p := Vector3(8.33 + 0.84 * (i % 2), 0, (i - 2) * 2.5)
			street.box(p + Vector3.UP * 2.47, Vector3(2.2, 4.95, 2.47), Color("#916458"), Kit.STONE)
			for y in [1.32, 3.64]:
				street.box(p + Vector3(-1.11, y, 0), Vector3(0.09, 1.54, 1.26), Room.BEAM, Kit.WOOD)
				for side: float in [-1, 1]:
					var color := Color("#574456") if i == 2 else Color("#f8bd82")
					street.box(p + Vector3(-1.17, y, 0.28 * side), Vector3(0.04, 1.32, 0.51), color, Kit.GLOW)
			if i == 2:
				for j in 3:
					street.box(p + Vector3(-1.24, 0.77 + j * 0.54, 0), Vector3(0.08, 0.18, 1.84),
						Room.WOOD, Kit.WOOD, Vector3(0.43 * cos(j * 4.1), 0, 0))
		street.box(Vector3(6.28, -0.14, 0), Vector3(12.3, 0.15, 29.2), Color("#665965"), Kit.STONE)
		for side: float in [-1, 1]:
			street.box(Vector3(4.47, 3.05, side * 10.2), Vector3(8.95, 6.1, 0.4), Room.PLASTER, Kit.STONE)
		street.build(self)
		var light := OmniLight3D.new()
		light.position = Vector3(1.23, 2.87, -0.23)
		light.light_color = Color("#c4d4fa")
		light.light_energy = 1.7
		light.omni_range = 5.0
		add_child(light)


func build() -> void:
	lighting = Lighting.new(self)
	entry = FrontDoor.new(room)
	for who in ["slender", "ben", "tomas", "eli", "ruth"]:
		actor(who)
	actor("ben").scale = Vector3(1.17, 1.05, 1.06)
	add_child(_outsider)
	add_child(_shadow)
	add_child(_runner)
	_clock()
	var night := Kit.new()
	for i in 15:
		var color := Color("#af5541").lerp(Color("#363267"), smoothstep(0, 8, i))
		night.box(Vector3(-10.85, 0.23 + 0.48 * i, 0), Vector3(0.06, 0.51, 27.6),
			color, Kit.GLOW)
		night.box(Vector3(-3.833, 0.946 + 0.184 * i, -3.652), Vector3(3.31, 0.191, 0.009),
			color, Kit.GLOW)
	_night = night.build(self)
	_night.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var flour := Kit.new()
	for i in 36:
		var offset := Vector3(cos(12.06 * i), sin(1.37 * i), sin(3.11 * i))
		flour.oval(offset * (0.026 + i * 0.0021), Vector3.ONE * (0.0044 + (i % 3) * 0.0015), Worker.WHITE, 4)
	_dust = flour.build(self)
	# Close the fourth wall only beyond the original bench camera marks.
	var wall := Kit.new()
	wall.box(Vector3(0, 2.42, 5.51), Vector3(11.64, 5.1, 0.19), Joinery.PLASTER, Kit.STONE)
	for y in [0.16, 0.82, 3.63]:
		wall.box(Vector3(0, y, 5.38), Vector3(11.46, 0.14, 0.12), Joinery.WOOD, Kit.WOOD)
	for x in [-5.49, -2.73, 0, 2.72, 4.59, 5.49]:
		wall.box(Vector3(x, 2.44, 5.36), Vector3(0.22, 4.97, 0.24), Joinery.BEAM, Kit.WOOD)
		if x > 3:
			continue
		wall.box(Vector3(x + 1.34, 2.12, 5.33), Vector3(1.85, 2.17, 0.06), Color("#f9ad76"), Kit.GLOW)
		for i in 5:
			wall.box(Vector3(x + 0.42 + i * 0.46, 2.12, 5.25), Vector3(0.063, 2.21, 0.08), Joinery.BEAM, Kit.WOOD)
			wall.box(Vector3(x + 1.34, 1.03 + i * 0.545, 5.25), Vector3(1.91, 0.064, 0.08), Joinery.BEAM, Kit.WOOD)
	wall.box(Vector3(0, 5.06, 0.75), Vector3(11.54, 0.12, 9.53), Joinery.BEAM, Kit.WOOD)
	wall.build(self)
	var hook := Kit.new()
	hook.box(Vector3(0.09, 0, 0), Vector3(0.22, 0.054, 0.057), Joinery.BRASS)
	hook.oval(Vector3(-0.05, 0.034, 0), Vector3.ONE * 0.052, Joinery.BRASS)
	hook.build(self, HOOK)
	var hanger := Kit.new()
	for side: float in [-1, 1]:
		hanger.box(Vector3(0, -0.158, side * 0.082), Vector3(0.04, 0.35, 0.046),
			Worker.APRON, Kit.CLOTH, Vector3(-side * 0.46, 0, 0))
	hanger.box(Vector3(0, -0.51, 0), Vector3(0.072, 0.48, 0.36), Worker.APRON, Kit.CLOTH)
	hanger.box(Vector3(0, -1, 0), Vector3(0.088, 0.53, 0.491), Worker.APRON, Kit.CLOTH)
	hanger.box(Vector3(0, -0.74, 0), Vector3(0.099, 0.06, 0.501), Worker.APRON.darkened(0.13), Kit.CLOTH)
	props["hanging"] = hanger.build(self)
	var tool := Kit.new()
	tool.box(Vector3(0, 0.63, 0), Vector3(0.059, 1.55, 0.053), Joinery.WOOD, Kit.WOOD)
	tool.box(Vector3(0, 1.55, 0), Vector3(0.43, 0.54, 0.037), Joinery.METAL)
	_peel = tool.build(self)
	# Prepare every tray before the duet's first rapid change of shot.
	for i in 3:
		prop("loaves%d" % i, "dozen", Vector3.ZERO)
	for i in 5:
		prop("rack%d" % i, "tray", Vector3.ZERO)
	prop("ledger", "ledger", Vector3(1.72, 0.912, 0.49), Vector3(0, 15, 0))
	prop("master", "dough", Vector3.ZERO)
	prop("towel", "towel", Vector3.ZERO)


func _clock() -> void:
	var face := Kit.new()
	for i in 2:
		var r := 0.376 - 0.041 * i
		face.lathe(Vector3(0, 0, i * 0.042), [Vector3(-0.042, r, r), Vector3(0.031, r, r)],
			24, Joinery.LIGHT if i else Joinery.BEAM, Kit.PLAIN, Vector3(PI / 2, 0, 0))
	for i in 12:
		var a := i * PI / 6
		face.box(Vector3(0.29 * sin(a), 0.29 * cos(a), 0.08), Vector3(0.021, 0.061, 0.011),
			Joinery.BEAM, Kit.PLAIN, Vector3(0, 0, -a))
	face.build(self, CLOCK)
	var hand := Kit.new()
	hand.box(Vector3(0, 0.111, 0.09), Vector3(0.029, 0.28, 0.017), Joinery.METAL)
	_minute = hand.build(self, CLOCK)
	_hour = _minute.duplicate()
	add_child(_hour)
	_hour.scale = Vector3(1.54, 0.79, 1.03)


func set_shop(hour: float, trays := 3) -> void:
	reset()
	camera.make_current()
	_outsider.hide()
	_night.hide()
	_dust.hide()
	_runner.hide()
	_shadow.hide()
	entry.door.rotation.y = 0.0
	_hour.rotation.z = -TAU * hour / 12.0
	_minute.rotation.z = -TAU * hour
	_peel.position = Vector3(1.88, 0.35, -2.16)
	_peel.rotation.z = -0.25
	props["ledger"].show()
	for i in trays:
		prop("loaves%d" % i, "dozen", Vector3(0.06 + 0.6 * i, 0.913, 0.78), Vector3(0, 90, 0))


func crew(who: String, x: float, z: float, action: String, t: float, yaw := 0.0,
		turn := 0.0, nod := 0.0, mouth := 0.0, strength := 1.0) -> Worker:
	var person := pose(who, x, z, action, t, yaw, turn, nod, mouth, strength)
	person.cap.hide()
	if not person.tall:
		person._smile.hide()
	return person


func work(t: float, stop := 0.0) -> Worker:
	var tall := crew("slender", -0.79, 0.02, "knead", t, 4 + 27 * stop, 36 * stop, 13 - 26 * stop)
	tall.chest.rotation.x *= 1.0 - stop
	if stop > 0:
		tall.hands(Vector3(-0.18, 1.051, 0.52), Vector3(0.16, 1.056 + 0.31 * stop, 0.39))
	var pulse := (0.5 + 0.5 * sin(t * TAU / 1.2)) * (1 - stop)
	var dough := prop("master", "dough", Vector3(-0.79, 0.91, 0.55), Vector3(0, 19 * pulse, 0))
	dough.scale = Vector3(1 + 0.098 * pulse, 1 - 0.17 * pulse, 1 + 0.036 * pulse)
	if stop > 0.01 and stop < 0.95 and not GamePrefs.reduced_effects:
		_dust.show()
		_dust.position = tall.to_global(tall.right.position)
		_dust.position.y -= 0.32 * stop
		_dust.scale = Vector3.ONE * sin(PI * stop)
	return tall


func testimony(id: String, phase: float, seconds: float, full_screen: bool) -> void:
	var t := 0.18 if GamePrefs.reduced_motion else seconds
	var p := phase
	var batch := mini(floori(3.0 * p), 2) if id == "B.05B" else 2
	set_shop(1.86 + 1.58 * batch, batch + 1)
	_night.visible = id < "B.05A" or (id == "B.05B" and batch < 2)
	var lead := work(t)
	var tomas := crew("tomas", -1.94, -0.64, "listen", t, 38, 22, -14)
	var ben := crew("ben", 0.42, -0.58, "rest", t, -27, -21, -9)
	var rack := 0.0
	var shot := _shot(id, p)
	var eye: Vector3 = shot[0]
	var target: Vector3 = shot[1]
	var fov: float = shot[2]
	match id:
		"B.01A", "B.01B":
			var step := p if id == "B.01B" else 0.0
			lead.visible = id == "B.01A"
			crew("tomas", -2.65 + step * 1.58, -1.46, "walk", t, 57, 32, 7)
			tomas.hands(Vector3(-0.407, 1.104, 0.48), Vector3(0.407, 1.104, 0.48))
			for i in 5:
				var tray := prop("rack%d" % i, "tray", tomas.transform * Vector3(0, 1.104 + 0.06 * i, 0.48))
				tray.rotation.y = tomas.rotation.y
			crew("ben", 1.22, -0.09, "pack", t, -4, -21, 5)
		"B.02A", "B.03B":
			_outside(t, phase)
			crew("tomas", -1.81, -0.48, "point", t, -51, -20, -3)
			crew("ben", 0.46, -0.61, "surprise", t, -37, -31, 1)
			tomas.hands(Vector3(-0.54, 1.47, 0.53), Vector3(0.23, 1.17, 0.34))
			rack = lerpf(3.32, 8.11, smoothstep(0.12, 0.51, p) - smoothstep(0.8, 1, p))
		"B.02B":
			var put := smoothstep(0.01, 0.5, p)
			crew("ben", 1.32, -1.23, "present", t, 31, -47 * put, 3)
			_peel.position = Vector3(1.95, 0.52, -1.15).lerp(_peel.position, put)
			_peel.rotation.z = 0.32 - 0.57 * put
			var grip := ben.to_local(_peel.to_global(Vector3(0, 0.69, 0)))
			ben.hands(Vector3(-0.49, 1.46, 0.41), grip.lerp(Vector3(0.5, 1.09, 0.26), smoothstep(0.34, 0.76, p)))
		"B.02C":
			var near := smoothstep(0, 0.8, p)
			crew("tomas", -1.93, -1.45 + near, "point", t, 54, -31, -11)
			crew("ben", 0.86 - 0.48 * near, -1.53 + near, "heart", t, -21, -32, -11)
		"B.03A", "B.03C", "B.06B":
			lead.hands(Vector3(-0.163, 1.05, 0.54), Vector3(0.76, 1.28, 0.63))
			crew("tomas", -1.81, -0.48, "surprise", t, 35, 19, -16)
			crew("ben", 0.46, -0.06, "pack" if id == "B.06B" else "listen", t, -13, -18, -3)
			if id == "B.06B":
				props["loaves1"].position.z += 0.32 - 0.53 * smoothstep(0.12, 0.81, p)
		"B.04B":
			var tray := props["loaves%d" % mini(2, floori(phase * 3))]
			var adjust := 0.13 * (1 - smoothstep(0.09, 0.81, fmod(p * 3, 1)))
			tray.position.z -= adjust
			lead.position.x = tray.position.x - 0.29
			lead.hands(Vector3(-0.047, 1.02, 0.28), Vector3(0.44, 1.04, 0.36 - adjust))
			ben.position.z = -1.39
			tomas.head.rotation.y -= smoothstep(0.44, 0.84, p) * 2.34
		"B.04C":
			_outside(t, phase)
		"B.05A":
			if p > 0.23 and p < 0.84:
				_outsider.show()
				_outsider.pose(Vector3(0.18, 0, 1.78), -133, 0, 9, 12, -22, Vector3.ZERO, 0, Vector2.ZERO, t)
				_outsider.express(1.0, 0.26, 0.0, 0.34)
				_outsider.hands(Vector3(-0.21, 1.28, 0.36), Vector3(0.23, 1.41, 0.64))
				crew("slender", -0.79, 0.02, "rest", t, 26, 3, 26)
				tomas.hide()
				ben.hide()
				eye = Vector3(-3.68, 1.97, -1.19)
				target = Vector3(-0.49, 1.47, 1.05)
				fov = 44.0
		"B.05B":
			tomas.head.rotation.x += 0.26 * batch
			ben.head.rotation.x += 0.18 * batch
		"B.05C":
			ben.hide()
			var eli := crew("eli", 0.13, -0.06, "toast", t, -47, -16, -13, 0, 0.88)
			eli.mug.position.z += 0.105 * sin(PI * p)
			eli.hands(eli.mug.position + Vector3(-0.11, -0.02, 0), eli.mug.position + Vector3(0.11, -0.02, 0))
		"B.06A":
			crew("ben", 0.13, -0.07, "present", t, -47, 4, -12, 0.45 + 0.42 * sin(t * 17.0))
			ben.hands(Vector3(-0.31, 1.54, 0.14), Vector3(0.44, 1.23, 0.31))
			rack = lerpf(3.0, 2.1, smoothstep(0.31, 0.78, p))
		"B.07A", "B.07B", "B.07C":
			crew("tomas", -1.74, 0, "roll", t + 0.29, 4, 16, 1)
			crew("ben", 0.38, 0, "pack", t, -6, -19, 2)
	if not GamePrefs.reduced_motion:
		eye.x += 0.038 * sin(t * 2.36)
		eye.y += 0.019 * sin(t * 4.2)
	aim(eye, target, fov)
	if not full_screen:
		camera.rotate_y(deg_to_rad(fov * 0.23))
	if rack == 0.0:
		rack = eye.distance_to(target)
	lighting.light("r12-knead", t, 0, false, rack)
	lighting._glass.set_shader_parameter(&"sunshine", 0.27)
	sun.light_color = Color("#a1b9fb")
	sun.light_energy = 0.25 + 0.11 * batch
	if GamePrefs.reduced_effects:
		lighting._glass.set_shader_parameter(&"sunshine", 0.0)
		lighting._glass.set_shader_parameter(&"depth", 80.0)


func _outside(t: float, phase: float) -> void:
	var run := 0.46 if GamePrefs.reduced_motion else phase
	_runner.act(Vector3(-6.03, 0.36, -4.19 + run * 6.4), "walk", 2 * t, 0, 0, 13, 0, 1.4)
	_runner.apron.hide()
	_runner._smile.hide()
	_runner.chest.rotation.x += 0.17
	_shadow.show()
	_shadow.creep(t, Vector3(-7.41, 0, 3.53 - 5.69 * run), 143, run * 5, 0.85, 0.0, 1)
	_shadow.scale = Vector3.ONE * 1.38


func _shot(id: String, phase: float) -> Array:
	var p := 0.5 if GamePrefs.reduced_motion else phase
	var punch := 0.0 if GamePrefs.reduced_motion else smoothstep(0.26, 0.41, p) - smoothstep(0.56, 0.92, p)
	match id:
		"B.01B": return [Vector3(0.63, 1.66, -0.16), Vector3(-2.39 + 1.47 * p, 1.44, -1.2), 45]
		"B.01C": return [Vector3(-1.14, 1.52, 4.32), Vector3(-0.77, 1.63, 0.38), 42 - 4 * punch]
		"B.02A": return [Vector3(-2.15, 1.82, -0.04), Vector3(-6.2, 1.61, -0.06), 38]
		"B.03B": return [Vector3(0.54, 1.86, -1.68), Vector3(-2.69, 1.56, -0.49), 43]
		"B.02B": return [Vector3(0.09, 1.54, 1.98), Vector3(1.28, 1.31, -1.32), 34]
		"B.02C": return [Vector3(-1.28, 1.57, 4.49), Vector3(-0.81, 1.47, 0), 35 + 6 * smoothstep(0, 0.32, p)]
		"B.03A": return [Vector3(-2.81, 1.95, 3.74), Vector3(-0.93, 1.83, -0.23), 39 - punch * 3]
		"B.03C": return [Vector3(1.43, 1.43, 1.73), Vector3(-0.24, 1.02, 0.46), 32 - 7 * punch]
		"B.04A": return [Vector3(-1.41, 1.44, 1.69), Vector3(-0.8, 1.04, 0.45), 31]
		"B.04B": return [Vector3(0.23, 3.18, 1.27), Vector3(0.53, 0.89, 0.67), 42]
		"B.05A": return [Vector3(-1.82, 1.35, 2.91), Vector3(-1.62, 1.46, -0.61), 36]
		"B.05C", "B.06A": return [Vector3(-0.33, 1.53, 4.12), Vector3(-0.42, 1.51, 0), 42]
		"B.06B": return [Vector3(-0.39, 1.44, 2.11), Vector3(0.16, 0.94, 0.56), 32 - 3.4 * punch]
		"B.07B": return [Vector3(1.35 - 2.28 * p, 1.38, 4.39), Vector3(-0.78, 1.59, 0.1), 41]
		_: return [Vector3(-1.42, 1.84, 4.91), Vector3(-0.63, 1.51, -0.11), 38]
