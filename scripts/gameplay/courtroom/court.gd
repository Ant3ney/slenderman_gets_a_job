extends Node3D

const Chamber := preload("res://scripts/gameplay/courtroom/chamber.gd")
const Justice := preload("res://scripts/gameplay/courtroom/justice.gd")
const Witnesses := preload("res://scripts/gameplay/courtroom/witnesses.gd")
const Gallery := preload("res://scripts/gameplay/courtroom/gallery.gd")
const Herald := preload("res://scripts/gameplay/courtroom/herald.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")

var chamber := Chamber.new()
var judge := Justice.new()
var witnesses := Witnesses.new()
var gallery := Gallery.new()
var freddy := Herald.new()
var camera := Camera3D.new()
var _sun := DirectionalLight3D.new()
var _rim := DirectionalLight3D.new()
var _key := OmniLight3D.new()
var _glass := MeshInstance3D.new()
var _light := ShaderMaterial.new()
var _paneling := ShaderMaterial.new()
var _focus := 4.0
var _iris := 0.0


func build() -> void:
	for node: Node3D in [chamber, judge, witnesses, gallery, freddy, camera, _sun, _rim, _key]:
		add_child(node)
	chamber.build()
	_paneling.shader = preload("res://scripts/gameplay/courtroom/paneling.gdshader")
	for panel: MeshInstance3D in chamber.find_children("*", "MeshInstance3D", true, false):
		if panel != chamber.dawn:
			panel.material_override = _paneling
	gallery.build()
	witnesses.build()
	freddy.build(self)
	camera.near = 0.063
	camera.far = 45
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("#c3b4e0")
	_sun.rotation_degrees = Vector3(-31, -55, 0)
	_rim.rotation_degrees = Vector3(-24, 141, 0)
	_key.omni_range = 5.9
	var screen := QuadMesh.new()
	screen.size = Vector2(2, 2)
	_glass.mesh = screen
	_glass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_glass.position.z = -1
	_light.shader = preload("res://scripts/gameplay/courtroom/court_light.gdshader")
	_glass.material_override = _light
	camera.add_child(_glass)


func play(cue: Dictionary) -> void:
	var c := cue.duplicate()
	var id: String = c.id
	c.act = id.get_slice(".", 0)
	var unit := id.get_slice(".", 1)
	c.line = c.intro if c.act == "P08" else unit.left(2).to_int()
	c.part = "ABCDEF".find(unit.right(1))
	chamber.hall.visible = not c.memory
	gallery.visible = not c.memory
	judge.visible = not c.memory
	if not c.memory:
		gallery.play(c)
		judge.play(c)
	witnesses.play(c)
	freddy.perform(c)
	_doors(c)
	_iris = 0.0
	match c.act:
		"P08": _formal(c)
		"J1", "J2": _statement(c)
		"M": _testimony(c)
		"B": _alibi(c)
		"F", "O": _confession(c)
	_illuminate(c)


func _doors(c: Dictionary) -> void:
	var angle := 1.47 * freddy.opening
	if c.act == "M":
		var t: float = c.act_time
		angle = 1.68 * smoothstep(0, 0.218, t) - 0.24 * smoothstep(0.218, 0.347, t)
		angle += 0.11 * smoothstep(0.347, 0.493, t) - 1.55 * smoothstep(4.77, 7.35, t)
	for i in 2:
		chamber.doors[i].visible = not c.memory
		chamber.doors[i].rotation.y = angle * (2 * i - 1)
	chamber.dawn.visible = freddy.opening > 0


func _illuminate(c: Dictionary) -> void:
	var shadow: bool = c.act in ["F", "O"]
	var olive: bool = c.act == "M"
	var glow := freddy.opening
	camera.environment.ambient_light_energy = 0.196 if shadow else (0.316 if olive else 0.391)
	_sun.light_energy = 0.466 if shadow else (0.91 if olive else 0.951)
	_sun.light_color = Color("#ed7851") if shadow else (Color("#f6dca1") if olive else Color("#ffcc86"))
	_rim.light_energy = 0.819 if shadow else (1.08 if olive else 0.662)
	_rim.light_color = Color("#ff9246") if shadow else (Color("#b4c1e7") if olive else Color("#ffde9d"))
	_key.light_color = Color("#ffc98a") if shadow else Color("#ffe1b0")
	_key.light_energy = 1.68 - glow * 0.37 if shadow else 0.97
	var hero := judge.position
	var offset := Vector3(1.42, 2.68, 1.36)
	if shadow:
		hero = freddy.position
		offset = Vector3(-2.17, 2.94, -1.37)
	elif c.act in ["M", "B"]:
		hero = witnesses.officer.position if olive else Witnesses.STAND
		offset = Vector3(1.59, 2.61, -2.6 if olive and c.line <= 1 else 2.51)
	_key.position = hero + offset
	_paneling.set_shader_parameter(&"principal", hero)
	_paneling.set_shader_parameter(&"evening", 1.0 if shadow else (0.3 if olive else 0.0))
	_paneling.set_shader_parameter(&"sunlight", 1.0 if not shadow and not olive else 0.18)
	# The court's transparent areas must remain clear for the separate memory viewport.
	_glass.visible = not c.memory and (not c.effects or glow > 0)
	if not _glass.visible:
		return
	var uv := Vector2(-1, -1)
	if glow > 0:
		uv = camera.unproject_position(Vector3(0.42, 2.09, 14)) / get_viewport().get_visible_rect().size
	_light.set_shader_parameter(&"source", uv)
	_light.set_shader_parameter(&"focus", _focus)
	_light.set_shader_parameter(&"iris", 0.0 if c.effects else _iris)
	_light.set_shader_parameter(&"sun", 0.0 if shadow else (0.34 if olive else 0.66))
	_light.set_shader_parameter(&"glow", glow * (0.19 if c.effects else 1.34))


func _aim(eye: Vector3, target: Vector3, fov: float, roll := 0.0, iris := 0.0) -> void:
	Lens.aim(camera, eye, target, fov, deg_to_rad(roll))
	_focus = eye.distance_to(target)
	_iris = iris


func _formal(c: Dictionary) -> void:
	var p: float = 0.5 if c.motion else c.phase
	match c.line:
		0:
			if c.phase < 0.48:
				_master(p)
			else:
				_aim(Vector3(-2.81, 2.11, 3.24), judge.position + Vector3(0.27, 1.03, 0), 34)
		1:
			_aim(Vector3(-1.87, 1.73, 3.84 - p * 0.28), Vector3(-3.59, 1.12, -0.23), 31, 0, 6)
		2: _master(0.74)
		3: _aim(Vector3(1.31, 2.18, 1.64), Vector3(0, 2.06 - 0.21 * p, -1.58), 31)
		4, 5:
			if c.line == 5 and c.phase > 0.66:
				_defense(c)
			else:
				var side := 1 if c.line == 4 else -1
				_aim(Vector3(side * (1.14 - p * 0.38), 1.95, 1.42),
					Vector3(0, 2.0, -1.54), 25.1, 0, 9.4)
		6: _defense(c)
		_: _bench(p)


func _master(p: float) -> void:
	_aim(Vector3(0, 3.76 - p * 0.77, 12.42 - 3.8 * p), Vector3(0, 1.13, -0.4), 42)


func _bench(p: float) -> void:
	_aim(Vector3(-1.07 + p * 0.41, 2.01 + p * 0.26, 1.37),
		Vector3(0.03, 1.89, -1.55), 31.2, 0, 7)


func _defense(c: Dictionary) -> void:
	var p: float = 0.5 if c.motion else c.phase
	_aim(Vector3(-1.96, 1.63, 0.89 + p * 0.18), Vector3(-2.04, 1.34, 4.53), 35, 0, 4.1)


func _public(p: float) -> void:
	_aim(Vector3(-1.29 + p * 2.57, 2.37, 2.96), Vector3(0, 1.18, 7.07), 48)


func _statement(c: Dictionary) -> void:
	var p: float = 0.5 if c.motion else c.phase
	var line: int = c.line
	var second: bool = c.act == "J2"
	var place := judge.position
	if not second and c.time < 6.94:
		_master(0.5 if c.motion else c.time / 6.94)
	elif second and line == 0:
		if c.phase < 0.48:
			_aim(Vector3(1.22, 2.24, 4.42), Vector3(1.32, 1.78, -0.51), 41)
		else:
			_bench(p)
	elif line in [1, 2, 3]:
		if line == 2 and c.phase < 0.46:
			_aim(Vector3(0.83, 2.93, 0.86), Vector3(0, 1.96, -1.19), 31.5, 0, 7.6)
		elif second and line in [1, 3]:
			_aim(Vector3(2.21, 2.16, 2.54), Vector3(0.31, 1.87, -1.43), 28, 0, 6)
		else:
			_bench(p)
	elif line == 4 or (second and line == 5 and c.phase < 0.32):
		_aim(Vector3(-2.12, 2.31, 2.31), place + Vector3(0, 1.11, 0), 32 + 5 * p)
	elif line in [5, 6]:
		var at := Vector3(0.46, 1.35, 5.06)
		_aim(at, place + Vector3(0.19, 0.789, 0), 34 + 6 * p)
	elif (not second and line == 11 and c.phase > 0.49) or (second and line in [7, 12] and c.phase > 0.45):
		_defense(c)
	elif (second and line == 14) or (not second and line == 13):
		_public(p)
	elif not second and line == 16:
		if c.phase > 0.81:
			_aim(Vector3(0, 1.28, 6.74), Vector3(0, 1.73, 14), 38)
		elif c.phase > 0.35:
			_public(p)
		else:
			_aim(Vector3(-1.24, 1.62, -0.56), Vector3(-1.56, 1.04, 2.64), 49)
	elif second and line in [9, 10]:
		_aim(Vector3(0.64 - p * 0.71, 1.73, 5.23), Vector3(1.92, 1.46, 0.21), 40.5)
	elif second and line in [15, 16]:
		if line == 16 and c.phase > 0.83:
			_pair(p)
		else:
			_aim(Vector3(-0.38, 2.76, 8.21), Vector3(0.67, 0.97, 1.17), 39)
	elif line in [7, 8, 11, 12]:
		var x := clampf(place.x + 1.021 - p * 0.78, -1.21, 1.21)
		_aim(Vector3(x, 1.42, place.z + 3.44), place + Vector3(0, 1.21, 0), 29.4, 0, 7.71)
	else:
		var pan := clampf(place.x - 0.96 + 2.36 * p, -1.17, 1.17)
		var eye := Vector3(pan, 0.96, place.z + 4.41)
		_aim(eye, place + Vector3(0.89, 0.843, 0), 42.0 + 3 * p)


func _testimony(c: Dictionary) -> void:
	var p: float = 0.5 if c.motion else c.phase
	var q: float = c.line + c.phase
	var at := witnesses.officer.position
	if c.line == 0:
		var jolt := 0.0 if c.motion else 0.113 * sin(PI * minf(1, c.act_time * 4.0))
		_aim(Vector3(0, 1.28 + jolt, 6.74), Vector3(0, 1.56, 14), 38 + jolt * 36)
	elif q < 1.69:
		var z := at.z - 5.97
		if c.motion:
			z = 3.67 if q < 1.34 else 0.14
		_aim(Vector3(0, 1.43, maxf(0.14, z)), at + Vector3(0, 1.084, 0), 38)
	elif q < 2.14:
		var center := 2.11 if c.motion else lerpf(3.16, 1.13, smoothstep(1.69, 2.14, q))
		_aim(Vector3(-4.58, 1.71, 2.23), Vector3(0, 1.34, center), 45)
	elif q < 2.85:
		_aim(Vector3(0.03, 2.37, 5.81), at + Vector3(0.26, 1.13, 0), 38)
	elif c.memory:
		_aim(Vector3(2.21, 1.616, 5.32), Vector3(4.91, 1.979, 0), 35.4)
	elif c.line == 9 and c.phase > 0.58:
		_aim(Vector3(-2.59, 1.62, 2.42), Vector3(-4.04, 1.04, 0.14), 29, 0, 6.8)
	elif c.line in [8, 10] and c.phase > 0.49:
		_defense(c)
	elif c.line == 11 and c.phase > 0.55:
		_bench(p)
	elif c.line == 12:
		_aim(Vector3(-0.29, 1.86, 5.79), Vector3(2.93, 1.36, 0.51), 37 + 6 * p)
	else:
		_aim(Vector3(2.98, 1.811, 3.02), Vector3(3.18, 2.164, 0), 35.1, 0, 8)


func _pair(p: float) -> void:
	_aim(Vector3(2.31 + p * 0.35, 1.734, 3.23), Vector3(3.115, 1.526, 0), 34)


func _alibi(c: Dictionary) -> void:
	var p: float = 0.5 if c.motion else c.phase
	if c.memory:
		var accent := 0.0 if c.motion else smoothstep(0, 0.153, c.elapsed) - smoothstep(0.17, 0.45, c.elapsed)
		var pan := 0.14 if c.role == "Ben" else -0.1
		var rock := 0.0 if c.motion else sin(c.time * 3.82) * 0.029
		var eye := Vector3(1.91 + rock + p * 0.59, 1.76 + rock, 4.72)
		_aim(eye, Vector3(4.37 + pan, 1.56, 0), 34.9 - 2.61 * accent, rock * 22)
	elif c.line == 7 and c.part == 2 and c.phase > 0.84:
		_aim(Vector3(0.55, 2.49, 5.68), Vector3(1.73, 1.29, 0), 41)
	else:
		_pair(p)


func _confession(c: Dictionary) -> void:
	var p: float = 0.5 if c.motion else c.phase
	var at := freddy.position
	var q: float = freddy.phrase
	if q >= 26:
		var push := 0.0 if c.motion else smoothstep(26, 27.41, q)
		_aim(Vector3(-1.31 + 0.16 * push, 0.85, 3.31),
			Vector3(0.13, 1.314, 7.73), 37.4, -9.1 - 1.32 * push)
	elif q >= 25 or (q >= 5.67 and q < 6) or (q >= 11.12 and q < 11.71):
		_defense(c)
	elif q > 15.97 and q < 16.7:
		_public(p)
	elif c.id in ["F.01D", "F.02A", "F.02D", "F.03B", "F.04A", "F.04B", "F.04C", "F.04E"]:
		var lurch := smoothstep(19.83, 20.29, q) - smoothstep(20.59, 20.93, q)
		_aim(at + Vector3(-0.89, 1.76, -3.62 + (0.0 if c.motion else lurch * 0.18)),
			at + Vector3(0, 2.05, -0.179), 31.3 - 2.17 * lurch, 0, 11)
	else:
		var arc := 0.21 if c.motion else 0.57 * sin(q * 0.97)
		var eye := Vector3(-0.48 + arc, 1.11, at.z - 5.71)
		_aim(eye, at + Vector3(0, 1.414, 0), 36.8, 0, 5)
