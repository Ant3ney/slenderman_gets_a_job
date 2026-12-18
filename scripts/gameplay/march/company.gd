extends Node3D

const Direction := preload("res://scripts/gameplay/march/direction.gd")
const Sheet := preload("res://scripts/gameplay/march/military_vocal_map.gd")
const Soldier := preload("res://scripts/gameplay/march/soldier.gd")
const Column := preload("res://scripts/gameplay/march/column.gd")
const Intruder := preload("res://scripts/gameplay/march/intruder.gd")
const Standard := preload("res://scripts/gameplay/march/standard.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const MARKS := [
	Vector3(-1.19, 0, -0.815), Vector3(1.18, 0, -1.03), Vector3(-2.23, 0, -1.46),
	Vector3(2.23, 0, -1.42), Vector3(-3.35, 0, -1.90), Vector3(3.35, 0, -1.92),
	Vector3(-0.61, 0, -2.62)
]

var officer := Soldier.new(0)
var sergeant := Soldier.new(1)
var ranks: Array[Soldier] = []
var column := Column.new()
var standard := Standard.new()
var intruder := Intruder.new()
var _flyers: Array[Soldier] = []
var _contacts := MultiMesh.new()
var _front: Array[Soldier] = []


func build() -> void:
	add_child(officer)
	for i in MARKS.size():
		var man := sergeant if i == 0 else Soldier.new(i + 2)
		ranks.append(man)
		add_child(man)
		man.position = MARKS[i]
	add_child(column)
	add_child(standard)
	add_child(intruder)
	_shadows()
	var rim := ShaderMaterial.new()
	rim.shader = preload("res://scripts/gameplay/tribunal/finish.gdshader")
	rim.set_shader_parameter(&"kicker", 0.494)
	for i in 2:
		var flyer := Soldier.new(3 + 4 * i)
		add_child(flyer)
		_flyers.append(flyer)
		var cable := Kit.new()
		cable.rod(Vector3(-0.034, -0.54, 0.0), Vector3(-0.034, 13, 0),
			0.032, Color("#af854b"), -1, Kit.CLOTH, 5)
		cable.build(flyer.arms[0].tip)
		for part: MeshInstance3D in flyer.find_children("*", "MeshInstance3D", true, false):
			part.material_override = rim
		flyer.hide()


func _shadows() -> void:
	var texture := GradientTexture2D.new()
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.gradient = Gradient.new()
	texture.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.765), Color(0, 0, 0, 0)])
	var shadow := StandardMaterial3D.new()
	shadow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.vertex_color_use_as_albedo = true
	shadow.albedo_texture = texture
	var plane := PlaneMesh.new()
	plane.size = Vector2(0.801, 1.065)
	plane.material = shadow
	_front.append(officer)
	_front.append_array(ranks)
	_front.append(standard.bearer)
	_contacts.mesh = plane
	_contacts.transform_format = MultiMesh.TRANSFORM_3D
	_contacts.use_colors = true
	_contacts.instance_count = _front.size() * 2
	var instance := MultiMeshInstance3D.new()
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	instance.multimesh = _contacts
	add_child(instance)


func _ground() -> void:
	var count := _front.size() if standard.visible else _front.size() - 1
	_contacts.visible_instance_count = count * 2
	for i in count:
		var man := _front[i]
		for j in 2:
			var foot := man.transform * man.legs[j].tip.position
			var weight := 1.0 - 0.71 * smoothstep(0.108, 0.284, foot.y / man.scale.y)
			var size := 1.0 if i == 0 else 0.741
			var center := Vector3(foot.x, 0.011, foot.z + 0.07)
			_contacts.set_instance_transform(i * 2 + j, Transform3D(Basis.from_scale(Vector3.ONE * size), center))
			_contacts.set_instance_color(i * 2 + j, Color(1, 1, 1, weight))


func face() -> Vector3:
	return officer.head.to_global(Vector3(0, 0, 0.177))


func sergeant_face() -> Vector3:
	return sergeant.head.to_global(Vector3(0, 0, 0.177))


func flag_center() -> Vector3:
	return standard.cloth.global_position


func play(c: Direction) -> void:
	position.z = c.z
	visible = c.dialogue != 0 or c.time >= 2.0
	var q := c.exchange
	var p := c.progress
	var spoken := c.dialogue + c.phase
	var stride := 1.0
	var salute := 0.0
	if q == 0:
		stride = 1.0 - smoothstep(0.821, 1, spoken) + smoothstep(11, 11.28, spoken)
	elif q == 53:
		stride = 1.0 - smoothstep(0.57, 2.0, c.time) + smoothstep(23, 23.05, spoken)
	elif q in [9, 37, 48, 10, 38, 49]:
		var flag := q if q in [9, 37, 48] else q - 1
		var start: float = Sheet.TIMES[2 * flag - 2] + 0.27 if flag == 48 else Sheet.TIMES[2 * flag - 1] - 0.19
		var drop: float = Sheet.ENDS[2 * flag - 1]
		salute = smoothstep(start, start + 0.42, c.time) - smoothstep(drop, drop + 0.419, c.time)
	_lead(c, stride)
	_support(c, stride, salute)
	officer.salute(salute)
	intruder.play(c, officer)
	standard.play(c, stride)
	column.play(c, stride, salute)
	_descend(c)
	_ground()


func _lead(c: Direction, stride: float) -> void:
	var q := c.exchange
	var p := c.progress
	var scene := q + p
	var line := c.dialogue + c.phase
	var lift := 0.0
	var shrug := 0.0
	if q in [5, 24]:
		lift = 0.112 * (1.0 - smoothstep(0.13, 0.34, p))
	elif q == 15:
		lift = 0.214 * (1.0 - smoothstep(0.121, 0.337, p))
	elif q in [17, 33]:
		shrug = (1.53 if q == 17 else 0.78) * _hold(p, 0.0, 0.48, 0.109)
	elif q == 29:
		stride *= 1.0 - 0.258 * _hold(p, 0.067, 0.344, 0.093)
	elif q == 46:
		shrug = -0.81 * _hold(p, 0.394, 0.816, 0.128)
	var settle := _hold(scene, 39, 51.31, 0.323)
	shrug += 0.37 * sin(2.312 * c.time) - 0.44 * settle
	officer.walk(c.beat, stride, c.officer, lift, shrug)
	officer.scrape.visible = q >= 31
	var tilt := -0.086 * c.officer
	var look := 0.0
	var glance := 0.0
	var frown := 0.71 + 0.107 * c.officer - 0.235 * settle
	var surprise := 0.0
	var smile := 0.0
	var accent := _hold(p, 0.008, 0.561, 0.132)
	match q:
		0, 53:
			var serge := _hold(line, 0.84, 8.13, 0.345) + _hold(line, 9.25, 11.37, 0.371)
			serge += _hold(line, 13.67, 16.24, 0.33) + _hold(line, 17.79, 21.36, 0.325)
			var guest := _hold(line, 15.83, 18.134, 0.369)
			look += -0.634 * serge + 0.891 * guest
			tilt += 0.243 * serge + 0.237 * guest
			tilt += 0.117 * (_hold(line, 10.0, 10.85, 0.363) + _hold(line, 17.0, 17.78, 0.31))
			frown -= 0.34 * guest
			var direct := _hold(line, 4.0, 4.96, 0.248)
			_pose(Vector3(-0.993, 1.71, 0.397), direct, 1, Vector3(0.43, 0.51, -1.528))
			var call_men := _hold(line, 11, 12.65, 0.31) + _hold(line, 22, 23.07, 0.307)
			_pose(Vector3(-0.738, 2.152, 0.406), call_men, 1, Vector3(-0.453, 0, -2.914))
		2, 6, 12, 34, 41, 47, 50:
			look = (-0.62 if q in [2, 12, 34, 47] else 0.667) * accent
			if q == 6:
				tilt += 0.362 * accent
				frown -= 0.329 * accent
		3:
			look = -0.423 * sin(TAU * p)
			var onward := _hold(p, 0.046, 0.641, 0.165)
			var reach := smoothstep(0.192, 0.442, p)
			_pose(Vector3(-0.834, 2.19, 0.374).lerp(Vector3(-0.489, 1.812, 0.763), reach),
				onward, 1, Vector3(-0.67 - 0.932 * reach, 0, -2.95 + 2.95 * reach))
		4, 20, 28, 33, 44, 46:
			officer.head.rotation.z -= 0.096 * accent
			surprise = 0.638 * accent
			smile = (0.96 if q == 4 else 0.249) * accent
			frown += (0.19 if q == 28 else -0.277) * accent
		7, 36, 49:
			officer.head.rotation = -officer.chest.rotation
			tilt = 0.0
		8:
			glance = -accent
			_pose(Vector3(-0.086, 1.688, 0.359), accent, 1, Vector3(-0.11, 0.25, 1.792))
		10:
			surprise = accent
			frown -= 0.557 * accent
		13:
			_pose(Vector3(-0.393, 1.876, 0.805), accent, 2, Vector3(-1.724, -0.184, 0.107))
		16:
			frown += 0.578 * accent
		17:
			_pose(Vector3(-0.961, 1.772, 0.478), accent, 1, Vector3(-0.66, -0.15, -1.947))
		19, 35, 43:
			look = 0.721 * accent
			tilt += 0.178 * accent + 0.15 * _hold(p, 0.192, 0.424, 0.116)
			if q == 19:
				_pose(Vector3(-0.613, 1.112, 0.278), accent, 1, Vector3(0, 0, -0.273))
		22, 25:
			tilt -= (0.228 if q == 25 else 0.116) * accent
			if q == 25:
				look = 0.402 * accent
		29, 30:
			look = -0.387 * _hold(scene, 29.054, 30.872, 0.202)
			frown += 0.21
		31:
			look = -0.601 * accent
			tilt += 0.454 * accent
			_pose(Vector3(-0.912, 1.467, 0.429), accent, 0, Vector3(0, 0, -0.984))
		42:
			frown -= 0.247 * accent
		51, 52:
			tilt -= 0.053 * smoothstep(51.05, 51.371, scene)
	officer.head.rotation += Vector3(tilt, look, 0)
	officer.head.sing(c.officer, clampf(glance + look * 1.63, -1, 1), frown, surprise, smile)


func _pose(target: Vector3, weight: float, hand: int, rotation: Vector3) -> void:
	if weight <= 0.0:
		return
	var wrist := officer.arms[0].tip.position.lerp(target, weight)
	wrist.z += 0.124 * sin(weight * PI)
	officer.reach(0, wrist, hand if weight > 0.218 else 0, rotation * weight)


func _support(c: Direction, stride: float, salute: float) -> void:
	var q := c.exchange
	var p := c.progress
	var line := c.dialogue + c.phase
	for i in ranks.size():
		var man := ranks[i]
		var mouth := maxf(c.ranks, c.sergeant) if i == 0 else c.ranks
		var turn := 0.0
		var nod := -0.082 * mouth
		var stagger := sin(5.6 * i + 1.67 * c.time)
		var shrug := 0.287 * stagger
		man.position = MARKS[i]
		if i == 5 and q in [6, 41]:
			man.position += Vector3(-0.5, 0.0, -0.11) * _hold(p, 0.0, 1.0, 0.193)
		if c.dialogue >= 0 and i == 0:
			var address := _hold(line, 0.82, 11.37, 0.334) + _hold(line, 13.674, 21.574, 0.347)
			var about := _hold(line, 8.93, 9.85, 0.228)
			turn += 0.892 * address - 2.049 * about
			nod -= 0.309 * (address - about)
			nod += 0.164 * (_hold(line, 5.034, 5.927, 0.358) + _hold(line, 20.11, 20.829, 0.349))
		elif q in [8, 47]:
			var close := _hold(p, 0, 1, 0.212)
			man.position.x *= 1.0 - 0.092 * close
			turn = (-1.0 if i % 2 == 1 else 1.0) * 0.633 * _hold(p, 0.026 * i, 0.743, 0.183)
		elif q == 20 and i == 1:
			shrug += 2.73 * _hold(p, 0.332, 0.589, 0.143)
		elif q == 32:
			turn += 0.395 * sin(p * TAU + 2.5 * i) * sin(PI * p)
		elif q == 43:
			nod += 0.158 * _hold(p, 0.551, 0.826, 0.131)
		elif q == 44 and i == 0:
			turn += 0.413 * sin(TAU * 2.32 * p) * _hold(p, 0.466, 0.975, 0.097)
		if q == 4:
			nod -= 0.201 * _hold(p, 0.489, 0.776, 0.097)
		if q == 51:
			shrug += 0.726 * smoothstep(0.107, 0.364, p)
		var lag := 0.0 if q in [1, 5, 11, 24, 32, 51, 52] else 0.022 * cos(i * 2.031)
		man.walk(c.beat + lag, stride, mouth, 0.0, shrug)
		man.head.rotation += Vector3(nod, turn, 0)
		var salute_amount := salute
		if i == 0:
			salute_amount += _hold(line, 0.919, 1.64, 0.221)
		man.salute(salute_amount)
		if q == 46 and i == 1:
			var wipe := _hold(p, 0.02, 0.422, 0.124)
			var cheek := man.chest.transform * Vector3(-0.213 + 0.119 * wipe, 0.897, 0.248)
			man.reach(0, man.arms[0].tip.position.lerp(cheek, wipe), 0, Vector3(0, 0, 2.287 * wipe))


func _descend(c: Direction) -> void:
	for i in 2:
		var flyer := _flyers[i]
		flyer.visible = c.exchange in [21, 25]
		if not flyer.visible:
			continue
		var side := 2 * i - 1
		var fall := smoothstep(0.034 * i, 0.579 + i * 0.036, c.progress)
		var arc := 0.0 if c.reduced_motion else 0.24 * sin(PI * fall)
		flyer.position = Vector3(side * (5.17 - arc), 0.612 + 5.02 * (1.0 - fall), -2.61)
		flyer.rotation.y = -0.319 * side
		flyer.walk(0.361 + i + 0.119 * sin(c.time * 3.37), 0.674 * (1 - fall), c.ranks, 0.211)
		flyer.reach(0, Vector3(-0.497, 2.429, 0.198))


func _hold(t: float, start: float, stop: float, edge: float) -> float:
	return smoothstep(start, start + edge, t) - smoothstep(stop - edge, stop, t)
