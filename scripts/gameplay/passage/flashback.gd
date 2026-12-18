extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const Woodland := preload("res://scripts/gameplay/passage/woodland.gd")
const Operator := preload("res://scripts/gameplay/passage/field_camera.gd")
const Baker := preload("res://scripts/gameplay/passage/baker.gd")
const Tendrils := preload("res://scripts/gameplay/passage/tendrils.gd")
const Blaze := preload("res://scripts/gameplay/passage/blaze.gd")
const Relics := preload("res://scripts/gameplay/passage/relics.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const PINS := [
	Vector3(-1.75, 1.62, 8.36), Vector3(1.65, 1.75, 0.36), Vector3(-1.65, 1.52, 0.36),
	Vector3(-1.83, 1.58, -7.64), Vector3(1.57, 1.72, -14.64), Vector3(-1.72, 1.62, -22.64),
	Vector3(1.95, 1.7, 16.36), Vector3(1.74, 1.51, -29.64),
]
enum Shot { TRAIL, FOOTSTEPS, TAKE, WINGS, POST, FALL, SUNRISE, YEARS, REWIND, TOWER,
	CHASE, FACE, CIRCLE, REMNANT }
# In, out, shot, representative fraction for reduced motion, optional page.
const CUTS := [
	[34.00, 40.14, Shot.TRAIL, 0.59],
	[40.14, 45.11, Shot.FOOTSTEPS, 0.83],
	[45.11, 50.62, Shot.TAKE, 0.74, 0],
	[50.62, 56.45, Shot.TAKE, 0.54, 1],
	[56.45, 62.38, Shot.WINGS, 0.79],
	[68.18, 74.12, Shot.POST, 0.64],
	[74.12, 79.95, Shot.FALL, 0.8],
	[79.95, 85.13, Shot.SUNRISE, 0.77],
	[97.77, 105.18, Shot.YEARS, 0.51],
	[105.18, 111.6, Shot.TRAIL, 0.78],
	[125.01, 129.34, Shot.REMNANT, 0.42],
	[152.41, 157.65, Shot.POST, 0.76],
	[169.91, 175.87, Shot.TAKE, 0.77, 3],
	[175.87, 181.82, Shot.REWIND, 0.38, 4],
	[181.82, 187.99, Shot.TOWER, 0.64],
	[187.99, 194.05, Shot.WINGS, 0.87],
	[194.05, 198.52, Shot.CHASE, 0.69],
	[198.52, 204.28, Shot.FACE, 0.71],
	[226.46, 232.59, Shot.TAKE, 0.82, 5],
	[232.59, 238.42, Shot.CIRCLE, 0.61],
	[238.42, 244.01, Shot.FALL, 0.82],
]

var woods := Woodland.new()
var past := Baker.new(true, false)
var arms := Tendrils.new()
var operator := Operator.new()
var pages: Array[MeshInstance3D] = []
var _camera: Camera3D
var _fires: Array[Blaze] = []
var _fill := OmniLight3D.new()
var _tree_set := Node3D.new()
var _lanterns := Node3D.new()
var _lamps: Array[OmniLight3D] = []
var _abandoned := Node3D.new()


func _ready() -> void:
	hide()
	add_child(woods)
	add_child(past)
	past.add_child(arms)
	add_child(operator)
	add_child(_tree_set)
	var bark := Kit.new()
	for i in PINS.size():
		var point: Vector3 = PINS[i]
		var trunk := Vector3(point.x, 0, point.z - 0.36)
		bark.lathe(trunk, [Vector3(-0.12, 0.68, 0.68), Vector3(0.73, 0.38, 0.38),
			Vector3(3.4, 0.33, 0.33), Vector3(12, 0.13, 0.13)], 10, Woodland.BARK, Kit.WOOD)
		for j in 6:
			var yaw := 2.4 * j
			var start := trunk + Vector3.UP * (3.8 + 0.82 * j)
			bark.lathe(start, [Vector3(0, 0.13, 0.13), Vector3(1.87, 0.017, 0.017)], 5,
				Woodland.BARK, Kit.WOOD, Vector3(0, yaw, -1.19))
			var foot := Vector3.RIGHT.rotated(Vector3.UP, yaw)
			var side := foot.cross(Vector3.UP) * 0.14
			bark.quad(trunk + foot * 0.4 - side, trunk + foot, trunk + foot * 0.4 + side,
				trunk + foot * 0.33 + Vector3.UP * 0.89, Woodland.BARK, Kit.WOOD)
		pages.append(Relics.page(_tree_set, i))
	bark.build(_tree_set)
	_trail_lights()
	add_child(_abandoned)
	var torch := Operator.abandoned(_abandoned)
	torch.rotation = Vector3(-0.15, -2.17, 0.0)
	torch.position = Vector3(-0.35, 0.055, -0.16)
	var drawing := Relics.page(_abandoned, 0)
	drawing.rotation = Vector3(-PI / 2, 0.62, 0)
	drawing.position = Vector3(0.023, 0.019, -0.138)
	var needles := Kit.new()
	for i in 53:
		var p := Vector3(cos(2.4 * i) * 0.73, 0.014, -0.53 - sin(5.8 * i) * 0.15)
		for j in 4:
			var blade := Vector3.RIGHT.rotated(Vector3.UP, i + j * 1.6)
			var edge := blade.cross(Vector3.UP) * 0.028
			needles.triangle(p - edge, p + blade * 0.13 + Vector3.UP * (0.12 + 0.04 * sin(i)),
				p + edge, Color("#73884a").darkened(j * 0.16))
	needles.build(_abandoned)
	add_child(_fill)
	_fill.omni_range = 5.0
	_fill.light_color = Color("#c3d8ff")
	for i in 6:
		var fire := Blaze.new()
		fire.light_scale = 0.74 if i < 3 else 0.0
		add_child(fire)
		_fires.append(fire)


func _trail_lights() -> void:
	add_child(_lanterns)
	var metal := Kit.new()
	var iron := Color("#302636")
	for i in 4:
		var side := -1.0 if i % 2 else 1.0
		var p := Vector3(side * 1.39, 1.73, [13.8, 5.9, -0.74, -0.74][i])
		metal.box(p + Vector3.DOWN * 0.97, Vector3(0.11, 1.58, 0.11), Woodland.BARK, Kit.WOOD)
		for h in [0.18, -0.18]:
			metal.box(p + Vector3.UP * h, Vector3(0.36, 0.055, 0.36), iron)
		metal.lathe(p, [Vector3(0.2, 0.29, 0.29), Vector3(0.36, 0.022, 0.022)], 4, iron)
		for x in [-0.14, 0.14]:
			for z in [-0.14, 0.14]:
				metal.box(p + Vector3(x, 0, z), Vector3(0.029, 0.34, 0.029), iron)
		var lamp := OmniLight3D.new()
		_lanterns.add_child(lamp)
		lamp.position = p
		lamp.light_color = Color("#ffa455")
		lamp.omni_range = 3.85
		var glass := Kit.new()
		glass.box(Vector3.ZERO, Vector3(0.26, 0.34, 0.26), Color("#ffdb82"), Kit.GLOW)
		glass.build(lamp).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_lamps.append(lamp)
	metal.build(_lanterns)


func play(seconds: float, camera: Camera3D, lens: Lens) -> bool:
	for cut: Array in CUTS:
		if seconds < cut[0]:
			break
		if seconds < cut[1]:
			_camera = camera
			_camera.environment = woods.atmosphere
			show()
			var t := lerpf(cut[0], cut[1], cut[3]) if GamePrefs.reduced_motion else seconds
			_frame(t, cut, lens)
			return true
	hide()
	camera.environment = null
	return false


func _frame(t: float, cut: Array, lens: Lens) -> void:
	var u := inverse_lerp(cut[0], cut[1], t)
	var shot: Shot = cut[2]
	var dawn := smoothstep(79.95, 84.15, t) - smoothstep(97.77, 104.5, t)
	var fire := smoothstep(171, 191.4, t) * 0.68 + smoothstep(226.46, 235.8, t) * 0.32
	woods.light(t, dawn, fire)
	operator.hide()
	past.hide()
	_lanterns.visible = t < 50.62
	if _lanterns.visible:
		for lamp in _lamps:
			lamp.visible = t < 47.51
			lamp.light_energy = 2.75 - 1.91 * smoothstep(41.61, 44.55, t)
	_abandoned.visible = shot == Shot.REMNANT
	_tree_set.visible = shot not in [Shot.CIRCLE, Shot.FACE, Shot.WINGS, Shot.YEARS]
	for i in pages.size():
		pages[i].transform = Transform3D(Basis(Vector3.BACK, sin(i * 3.3 + 1.2) * 0.08), PINS[i])
		pages[i].visible = not (i < 2 and t > 56.45 and t < 68.18)
	_fill.light_energy = 0.0
	match shot:
		Shot.TRAIL, Shot.CHASE: _run(t, u, shot == Shot.CHASE)
		Shot.TAKE, Shot.REWIND: _take(t, u if shot == Shot.TAKE else 1.0 - u, cut[4])
		Shot.FALL: _fall(t, u)
		Shot.POST: _pin(t, u)
		Shot.SUNRISE, Shot.TOWER: _flight(u, shot == Shot.TOWER)
		Shot.REMNANT:
			_fill.position = Vector3(0.18, 0.41, -0.32)
			_fill.light_energy = 0.23
			Lens.aim(_camera, Vector3(-0.29 + u * 0.52, 0.43 - u * 0.21, 0.58),
				Vector3(-0.09, -0.035, -0.16), 39)
		_: _portrait(t, u, shot)
	if fire > 0.0:
		_ignite(t, fire, shot)
	else:
		for strip in _fires:
			strip.hide()
	var source := _camera.position + Woodland.MOON * 80
	var flare := 0.23 + 0.53 * dawn + 0.54 * fire
	lens.expose(_camera, t, 0.26 + 0.56 * fire, source, flare, dawn < 0.3 and fire < 0.2, operator.visible)


func _appear(at: Vector3, t: float, spread: float, turn := 0.0, step := Vector2.ZERO) -> void:
	past.show()
	past.pose(at, turn, 0, 3, 12 * sin(t), 13 + 8 * cos(t * 1.7),
		Vector3(0.28, 0.13, 0.18) * spread, 0, step, t)
	arms.reach(t, spread)
	_fill.position = at + Vector3(-0.52, 2.95, 1.48)
	_fill.light_energy = 0.71


func _run(t: float, u: float, chase: bool) -> void:
	var phase := t * (7.7 if chase else 5.6)
	var z := 23.0 - 18.0 * u if t < 50 else 9.0 - 27.0 * u
	var stride := Vector3(0.09 * sin(phase), 0.054 * sin(phase * 2.0), 0)
	var eye := Vector3(0.6 * sin(z * 0.39), 1.59, z) + stride
	var aim := Vector3(0.64 * sin((z - 4) * 0.48), 1.94, z - 4)
	if chase:
		eye.z = -10 + 17 * u
		aim.z = eye.z - 5
		_appear(Vector3(0, 0, eye.z - 7 + 4 * u), t, 1.0, 0, Baker.walk(u, 7))
	elif t > 100:
		_appear(Vector3(0, 0, -21), t, 0.35 + 0.65 * u)
	else:
		_appear(Vector3(0.12, 0, -5.1), t, 0.0)
		aim = aim.lerp(PINS[0], 0.49 * sin(PI * smoothstep(0.36, 0.77, u)))
	Lens.aim(_camera, eye, aim, 63 if chase else 58, 0.043 * sin(phase) - 0.045 * sin(z * 0.41))
	operator.record(_camera, t, 2 if chase else 0, 1.0 - smoothstep(38.9, 40.1, t) * 0.6)


func _take(t: float, u: float, index: int) -> void:
	var point: Vector3 = PINS[index]
	var stop := smoothstep(0.0, 0.54, u)
	var reach := smoothstep(0.4, 0.56, u)
	var pull := smoothstep(0.565, 0.74, u)
	var lower := smoothstep(0.87, 1.0, u)
	var eye := point + Vector3(-signf(point.x) * (0.25 + 0.48 * pull), -0.105, 0.89 + 0.41 * pull)
	var phase := t * 5.81
	var start := Vector3(sin(phase) * 0.13 + sin(phase * 0.4) * 0.46,
		1.54 + sin(phase * 2) * 0.05, point.z + (12.0 if t > 150 else 8.9))
	eye = start.lerp(eye, stop)
	var ahead := Vector3(0, 1.94, eye.z - 4.6)
	var target := ahead.lerp(point + Vector3(0.103, -0.072, 0), smoothstep(0.08, 0.47, u))
	target = target.lerp(ahead, smoothstep(0.59, 0.93, u))
	Lens.aim(_camera, eye, target, 57.0 + 4.0 * (1 - stop), 0.048 * sin(phase) * (1 - stop) - 0.05 * reach)
	var person := index % 3
	operator.record(_camera, t, person, 1.0, stop)
	operator.snatch(pages[index], person, reach, pull, lower)
	var beast := Vector3(point.x * 0.1, 0, point.z - 5.73 + pull * (2.65 if index >= 3 else 0.0))
	_appear(beast, t, smoothstep(0.59, 0.92, u) if index >= 1 else 0.0)


func _pin(t: float, u: float) -> void:
	var detail := t > 100
	var sweep := smoothstep(0.0, 1.0, u)
	_appear(Vector3(0, 0, -0.26), t, 1.0)
	var targets: Array[Vector3] = []
	for i in 2:
		var side := -1.0 if i == 0 else 1.0
		var sheet := pages[2 - i]
		var start := Vector3(side * 0.61, 1.42, 0.35)
		var to_tree := smoothstep(0.08 + i * 0.32, 0.44 + i * 0.32, u)
		var away := smoothstep(0.5 + i * 0.32, 0.68 + i * 0.32, u)
		var arc := sin(to_tree * PI)
		sheet.position = start.lerp(sheet.position, to_tree) + Vector3(0, arc * 0.67, arc * 0.21)
		sheet.rotation.z += side * (1 - to_tree) * 0.53
		sheet.rotation.y = -side * arc * 0.57
		var pin := sheet.transform * Vector3(0.0, 0.17, 0.014)
		targets.append(past.to_local(pin + Vector3(-side * 0.55, 0.24, 0.41) * away))
	arms.reach(t, 1, targets)
	if detail:
		var pan := smoothstep(0.38, 0.65, u)
		var follow := pages[2].position.lerp(pages[1].position, pan)
		Lens.aim(_camera, Vector3(-0.7 + 1.4 * sweep, 1.7 + 0.52 * sin(PI * u), 1.85),
			follow + Vector3(0, -0.07, 0), 39, 0.09 - pan * 0.14)
	else:
		Lens.aim(_camera, Vector3(-1.37 + 2.56 * sweep, 1.29 + 0.36 * sweep, 3.59 + 0.48 * sin(PI * u)),
			Vector3(-0.22 + sweep * 0.49, 1.73, 0), 45, -0.06 + 0.12 * sweep)


func _fall(t: float, u: float) -> void:
	var last := t > 200
	var drop := smoothstep(0.39, 0.58, u)
	var bounce := sin(PI * smoothstep(0.58, 0.69, u))
	var at := Vector3(0, 0, -4.3 + 3.1 * u)
	_appear(at, t, 1.0, 0, Baker.walk(u, 2))
	var eye := Vector3(0.48 * sin(t * 3.4) * (1 - drop), 1.65 - 1.47 * drop + bounce * 0.15, 2.36)
	var aim := at + Vector3.UP * (1.91 - 0.55 * drop + 0.26 * bounce)
	Lens.aim(_camera, eye, aim, 55 + drop * 12, (-0.64 if last else 0.56) * (drop - 0.1 * bounce))
	var lash := smoothstep(0.22, 0.44, u) - smoothstep(0.47, 0.64, u)
	if lash > 0:
		arms.reach(t, 1, [Vector3(-2.14, 1.39, 0.7).lerp(past.to_local(eye) + Vector3(0, 0, 0.1), lash)])
	operator.record(_camera, t, 1 if last else 0, 1.0 - drop)
	# The camera falls away from the operator. Only the viewfinder survives.
	if drop > 0:
		operator.position.y -= drop * 1.48


func _flight(u: float, tower: bool) -> void:
	if tower:
		var eye := Vector3(0, 1.3, -19).lerp(Vector3(-1.6, 9.8, -32), smoothstep(0.0, 1.0, u))
		Lens.aim(_camera, eye, Vector3(-4.6, 8.3 + 2.4 * u, -39), 55 - 13 * u, -0.14 * sin(PI * u))
	else:
		var eye := Vector3(0.42, 0.47 + u * u * 6, 5.9 - 20 * u)
		Lens.aim(_camera, eye, Vector3(0.26, 2.4 + u * 3.82, eye.z - 9), 61, 0.075 * sin(TAU * u))


func _portrait(t: float, u: float, shot: Shot) -> void:
	var sweep := smoothstep(0, 1, u)
	var front := Vector3(0, 1.91, 0)
	match shot:
		Shot.FOOTSTEPS:
			_appear(Vector3(0, 0, -3.6 + u * 2.4), t, 0.0, 0, Baker.walk(u, 2))
			Lens.aim(_camera, Vector3(-0.8 + 1.52 * sweep, 0.25 + 1.5 * sweep, 2.04),
				past.position + Vector3.UP * (0.83 + 1.15 * sweep), 45)
			_fill.light_energy *= 1.0 - smoothstep(41.61, 43.6, t)
		Shot.WINGS:
			var late := t > 100
			_appear(Vector3.ZERO, t, smoothstep(0.08, 0.69, u))
			var eye := Vector3(-0.83 + 1.8 * u, 1.87 - 1.27 * sweep, 2.22 + 2.86 * sweep)
			if late:
				eye = Vector3(1.97 * cos(u * 3.6), 0.39 + sweep * 1.72, 5 - 2.8 * sweep)
			Lens.aim(_camera, eye, front, 51, (0.14 if late else -0.07) * sin(TAU * u))
		Shot.YEARS, Shot.CIRCLE:
			var orbit := shot == Shot.CIRCLE
			var angle := (u - 0.5) * (TAU if orbit else 2.84)
			_appear(Vector3.ZERO, t, 1.0 if orbit else 0.35 * (1.0 - sweep))
			var eye := Vector3(0, 1.9 - 1.54 * cos(angle), 3.42 if orbit else 3.8).rotated(Vector3.UP, angle)
			Lens.aim(_camera, eye, front, 65 if orbit else 46, sin(angle) * (0.2 if orbit else 0.08))
		Shot.FACE:
			_appear(Vector3.ZERO, t, 1.0)
			_fill.light_energy *= 1.0 - 0.84 * sweep
			Lens.aim(_camera, Vector3(-0.87 * (1 - sweep), 1.19 + sweep * 1.12, 6.27 - 4.81 * sweep),
				front.lerp(Vector3(0, 2.39, 0.1), sweep), 48 - sweep * 12)


func _ignite(t: float, heat: float, shot: Shot) -> void:
	var circle := shot == Shot.CIRCLE
	var z := 0.0
	match shot:
		Shot.TOWER:
			_lookout_fire(t)
			return
		Shot.TAKE: z = -27.0 if t > 200 else -12.0
		Shot.REWIND: z = -19.0
		Shot.FALL: z = -3.0
		Shot.CHASE: z = -6.0
	for i in _fires.size():
		var strip := _fires[i]
		strip.scale.x = 1.0
		var side := -1 if i % 2 == 0 else 1
		if circle:
			var angle := TAU * i / _fires.size()
			strip.position = Vector3(0, 0, -4.75).rotated(Vector3.UP, angle)
			strip.rotation.y = angle
		else:
			var gap := 8.8 if shot == Shot.CHASE else 5.4
			strip.position = Vector3(side * 2.81, 0, z + [0.0, -gap, gap][i >> 1])
			strip.rotation.y = -side * 1.32
		strip.burn(t + i * 0.64, heat)


func _lookout_fire(t: float) -> void:
	# The fire climbs the supports before it catches the gallery and roof.
	for i in _fires.size():
		var strip := _fires[i]
		var angle := -PI / 2 if i == 4 else 0.0
		var offset := Vector3(0, 3.1 * i, 1.17)
		if i == 4:
			offset = Vector3(1.91, 9.92, 0)
		elif i == 5:
			offset = Vector3(0, 11.91, -0.73)
		strip.position = Woodland.LOOKOUT + offset
		strip.scale.x = 0.64 if i < 5 else 0.72
		strip.rotation.y = angle
		strip.burn(t + i * 0.56, smoothstep(181.9 + i * 0.73, 184.1 + i * 0.73, t))
