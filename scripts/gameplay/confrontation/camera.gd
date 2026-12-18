extends RefCounted

const Company := preload("res://scripts/gameplay/confrontation/company.gd")
const Sheet := preload("res://scripts/gameplay/confrontation/cue_sheet.gd")
const BREAD := Vector3(0.385, 1.01, 0.5)
const FACE := Vector3(0, 0.21, 0.009)
const OVAL := Vector3(0, 0.287, 0.021)
const CENTER := Vector3(0, 1.15, -0.23)

var _cast: Company
var _camera: Camera3D
var _glass := ShaderMaterial.new()
var _focus: Vector3
var _range := 0.0
var _still := false
var _jitter := Vector3.ZERO
var _sway := 0.0


func _init(cast: Company) -> void:
	_cast = cast
	_camera = cast.bakery.camera
	var screen := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	screen.mesh = quad
	screen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	screen.position.z = -1.0
	_glass.shader = preload("res://scripts/gameplay/confrontation/lens.gdshader")
	screen.material_override = _glass
	_camera.add_child(screen)


func _aim(eye: Vector3, mark: Vector3, lens: float, roll := 0.0) -> void:
	_cast.bakery.aim(eye + _jitter, mark, lens, 0.0 if _still else deg_to_rad(roll + _sway))


# Frame height controls the image scale at the head, independent of focal length.
func _portrait(head: Vector3, height: float, lens: float, yaw: float, elevation: float,
		horizontal: float, down: float, roll := 0.0) -> void:
	var axis := Basis.from_euler(Vector3(deg_to_rad(-elevation), deg_to_rad(yaw), 0))
	var mark := head + axis.x * horizontal - axis.y * down
	_aim(mark + axis.z * (height * 0.5 / tan(deg_to_rad(lens * 0.5))), mark, lens, roll)
	_focus = head
	_range = maxf(0.28, height * 0.29)


func _duet(dolly := 0.0) -> void:
	_focus = Vector3(0.18, 1.355, -0.23)
	_range = 1.44
	_aim(Vector3(0.18, 2.14, 5.42 - dolly), _focus, 43)


func _eli_at_counter() -> void:
	_focus = Vector3(-2.56, 1.63, -0.08)
	_range = 0.54
	_aim(Vector3(-1.23, 1.94, 1.66), Vector3(-2.61, 1.51, 0), 32)


func _orbit(t: float, q: int, p: float, angle: float) -> void:
	var turn := smoothstep(22.5, 23.0, q + p)
	var rise := smoothstep(22.5, 23.5, q + p)
	var radius := 4.07 - 0.58 * rise
	var roll := 10.0 + (sin(2.7 * t) * 11.0 - 10.0) * turn
	var lens := 68.0 + 6.0 * turn + 4.0 * rise
	if q == 26:
		# Return to the front of the stage on the cut out of the tenor's close-up.
		angle = lerpf(-0.72, 0.79, 1.0 - (1.0 - p * 2.0) ** 1.6)
		radius = 4.56
		lens = 76
		roll = 8.0 * (1.0 - p * 2.0)
	if _still:
		radius = 4.4
		lens = 54
		angle = 0.0
	var lift := 1.06 if _still else 0.74 + rise * 0.72
	if not _still:
		lift += 2.0 * pow(sin(angle), 4)
	var mark := CENTER
	if not _still and q != 26:
		mark += Vector3(0.26, -0.22, 0.0) * pow(sin(angle), 4)
	_focus = mark
	_range = 2.65
	_aim(CENTER + Vector3(sin(angle) * radius, lift, cos(angle) * radius), mark, lens, roll)


func _workbench(q: int, p: float, u: float) -> void:
	var bun := _cast.rabbit.to_global(Vector3(0, 0.154, 0))
	var eli := _cast.eli.head.to_global(FACE)
	var ruth := _cast.bakery.actor("ruth").head.to_global(FACE)
	var baker := _cast.slender.head.to_global(OVAL)
	match q:
		-20:
			_focus = Vector3(-1.93, 1.64, 0.06)
			_range = 1.86
			_aim(Vector3(-0.26 - 0.68 * u, 2.51, 3.94 - 0.33 * u), _focus, 43)
		-19:
			_portrait(ruth, 1.3, 36, 37, 3, 0.31, 0.18)
		-18:
			_focus = bun
			_range = 0.46
			_aim(Vector3(-2.27, 2.1, 1.39), Vector3(-2.34, 1.21, 0.39), 40)
		-17, -15:
			_focus = eli.lerp(bun, 0.42)
			_range = 0.57
			var eye := Vector3(-1.86, 1.99, 1.88) if q == -17 else Vector3(-1.46, 1.75, 1.77)
			_aim(eye - Vector3.BACK * 0.08 * u, Vector3(-2.16, 1.47, 0.18), 36)
		-16:
			_focus = baker.lerp(eli, 0.51)
			_range = 1.02
			_aim(Vector3(-2.16, 1.68, 2.37), Vector3(-1.56, 1.88, 0.13), 46)
		-14:
			_portrait(baker, 1.47, 38, -42, -9, -0.21, 0.29)
		-13:
			_portrait(ruth, 1.38, 34, 26, 5, 0.41, 0.23)
		-12:
			_focus = bun
			_range = 0.62
			_aim(Vector3(-2.28, 2.8, 1.28), Vector3(-2.66, 1.11, 0.3), 33)
		-11:
			if p < 0.54:
				_focus = Vector3(-3.19, 1.36, 0.17)
				_range = 0.82
				_aim(Vector3(-1.9, 2.43, 1.85), _focus, 35)
			else:
				_focus = Vector3(-1.68, 1.8, 0.08)
				_range = 1.54
				_aim(Vector3(-2.42, 1.71, 3.43), _focus, 41)


func _shot(q: int, p: float, t: float, angle: float) -> void:
	var man := _cast.accuser.head.to_global(FACE)
	var baker := _cast.slender.head.to_global(OVAL)
	var u := 0.62 if _still else smoothstep(0, 1, p)
	if q <= -11:
		_workbench(q, p, u)
		return
	var first := 1.0 if _still else smoothstep(0, 0.5, p)
	match q:
		-6, -5:
			_focus = _cast.tray.global_position
			_range = 0.67
			_aim(Vector3(-2.91, 2.99, 1.93), Vector3(-2.23, 1.24, 0.15), 43)
		-8:
			_portrait(man, 2.08, 39, -42, 3, -0.37, 0.38)
		-4, -3, -2, -1, -7, 0:
			_duet(0.25 * u if q == 0 else 0.25)
		1:
			_portrait(man, 1.79, 35, -39 - 2 * first, 1, -0.31, 0.355)
		2, 4, 6, 10, 14, 16:
			_bass(q, p, baker, u, first)
		3:
			_portrait(man, 1.69 - 0.07 * u, 33, -26, 5, -0.23, 0.33)
		5:
			_portrait(man, 1.11, 36, -51, 0, -0.13, 0.134)
		7:
			_portrait(man, 1.29 - 0.21 * u, 38 - 6 * u, -34, 4, -0.078, 0.147)
		8:
			_portrait(baker, 1.02, 36, 40, 1, 0.13, 0.114)
		9:
			if t < Sheet.STARTS[9] + 0.48 and not _still:
				_duet(0.25)
			else:
				_portrait(man, 1.91, 38, -39, -2, -0.30, 0.415, 2)
		11:
			_portrait(man, 1.04, 34, -47, 0, -0.067, 0.125)
		12:
			_portrait(baker, 1.13, 36, 48, -1, 0.15, 0.15)
		13:
			_portrait(man, 1.78 + 0.146 * u, 40, -36, 5, -0.29, 0.405, -3 * (1 - u))
		15:
			_portrait(man, 2.2, 43, -23, 13, -0.34, 0.484)
			_focus = BREAD.lerp(man, first)
			_range = 0.25 + 0.27 * first
		17:
			var push := 0.5 if _still else smoothstep(0.60, 0.98, p)
			_portrait(man, 1.11 - 0.10 * push, 31, -41, -2, -0.048, 0.117, 3.5)
		18:
			_portrait(baker, 1.04, 37 + 8 * u, 31, -4, 0.079, 0.123, -3 * u)
		19:
			_portrait(man, 2.0 - 0.29 * u * u, 50, -47, -5.1, -0.28, 0.315, -7)
		20, 22:
			if q == 22 and p >= 0.5:
				_orbit(t, q, p, angle)
			elif _still:
				_portrait(baker, 3.46, 52, 34, -8, 0.0, 0.72)
			else:
				var push := first if q == 22 else u
				var lens := 72.0 + 3.0 * push if q == 22 else 68.0 + 6.0 * push
				_focus = baker
				_range = 1.35
				_aim(Vector3(-0.47, 1.06, 1.56 - push * 0.26), baker - Vector3.UP * 0.77, lens, 8)
		21:
			_portrait(man, 1.12 - 0.15 * u, 44, -47, -7, -0.03, 0.105, -8)
		23:
			if p < 0.5:
				_orbit(t, q, p, angle)
			else:
				_portrait(man, 0.995, 42, -46, -2, -0.022, 0.135)
		24:
			_portrait(baker, 0.919, 46, 51, 0, 0, 0.159)
		25:
			_portrait(man, 1.01, 41, -56, 2, -0.012, 0.143)
		26:
			if p < 0.5:
				_orbit(t, q, p, angle)
			else:
				_portrait(baker, 1.06, 42, 35, 3, 0.084, 0.177)
		27:
			_portrait(Vector3(0.99, 1.65, -0.2), 1.32, 36, -41, 0, -0.085, 0.175)
		28:
			if t < Sheet.ACCUSER_REACTION:
				_portrait(Vector3(-0.84, 2.34, -0.1), 2.48, 38, 54, 25, 0.06, 0.802)
			elif t < Sheet.ELI_REACTION:
				_focus = Vector3(1.0, 1.66, -0.17)
				_range = 0.24
				_aim(Vector3(-1.73, 2.54, 0.44), Vector3(0.68, 1.53, -0.14), 23)
			else:
				_eli_at_counter()
		31, 32:
			_eli_at_counter()
		_:
			_duet(0.25)


func _bass(q: int, p: float, head: Vector3, u: float, first: float) -> void:
	match q:
		2:
			_portrait(head, 3.41, 37, 31, 7, 0.46, 1.12)
			var palms := _cast.slender.left.global_position.lerp(_cast.slender.right.global_position, 0.5)
			_focus = palms.lerp(head, first)
			_range = 0.22 + 0.65 * first
		4:
			_portrait(head, 3.38, 40, 42, 17, 0.46, 1.14)
		6:
			_portrait(head, 3.44, 37, 33, 4, 0.48, 1.13)
		10:
			_portrait(head, 3.48 - 0.11 * u, 38, 42, 5, 0.38, 1.14, -1.5)
		14:
			if p < 0.5:
				_focus = Vector3(-0.72, 1.58, -0.28)
				_range = 1.6
				_aim(Vector3(-3.69, 2.11, 1.5), _focus, 47)
			else:
				_portrait(head, 3.44, 35, 32, 4, 0.46, 1.12)
		16:
			var dip := 0.0 if _still else 0.17 * sin(PI * first)
			_portrait(head, 3.14, 40, 46, 4, 0.29, 0.91 + dip)


func frame(q: int, p: float, t: float, angle: float, strength: float, rupture: float,
		still: bool, simple: bool) -> void:
	_still = still
	var shake := 0.0
	if not still and q >= 9 and q <= 22 and q != 11 and (q != 22 or p < 0.5):
		shake = clampf(strength * 1.55, 0.38, 1.0)
	_jitter = Vector3(sin(5.8 * t) * 0.031, sin(8.3 * t) * 0.019, sin(4.2 * t) * 0.011) * shake
	_sway = sin(6.3 * t) * shake * (1.45 if q >= 19 else 0.65)
	_shot(q, p, t, angle)
	_glass.set_shader_parameter(&"focus", -_camera.to_local(_focus).z)
	_glass.set_shader_parameter(&"field", _range)
	_glass.set_shader_parameter(&"pressure", strength)
	_glass.set_shader_parameter(&"clock", t)
	_glass.set_shader_parameter(&"angle", angle)
	_glass.set_shader_parameter(&"rupture", rupture)
	var fade := (smoothstep(22.36, 22.5, q + p) - smoothstep(22.5, 22.62, q + p))
	fade += smoothstep(26.74, 26.87, q + p) - smoothstep(26.87, 27.0, q + p)
	_glass.set_shader_parameter(&"fade", fade)
	_glass.set_shader_parameter(&"rim", q == 20 or (q == 22 and p < 0.5))
	_glass.set_shader_parameter(&"clean", still or simple)
