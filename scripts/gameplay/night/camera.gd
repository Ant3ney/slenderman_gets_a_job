extends Camera3D

const Company := preload("res://scripts/gameplay/night/company.gd")
const Alley := preload("res://scripts/gameplay/night/passage.gd")
const Sheet := preload("res://scripts/gameplay/night/cue_sheet.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const Turn := preload("res://scripts/gameplay/camera_turn.gd")

enum Rig { ALLEY, FOLLOW, PAIR, HUMBLE, COAT, GRIEF, BASS, ADDRESS, PROFILE, HAND, RETREAT, ALONE }

var rig: Rig
var _cast: Company
var _plane := Vector2.ZERO
var _turn := Turn.new()
var _glass := ShaderMaterial.new()
var _still := false
var _man: Vector3
var _bear: Vector3


func _ready() -> void:
	var frame_surface := MeshInstance3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	frame_surface.mesh = quad
	frame_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	frame_surface.position.z = -1.0
	_glass.shader = preload("res://scripts/gameplay/night/lamplight.gdshader")
	frame_surface.material_override = _glass
	add_child(frame_surface)
	near = 0.032
	far = 68.0


func _aim(eye: Vector3, at: Vector3, lens: float, depth: float, roll := 0.0) -> void:
	Lens.aim(self, eye, at, lens, 0.0 if _still else deg_to_rad(roll))
	_plane = Vector2(eye.distance_to(at), depth)


# Use image height at the eyes so a change in focal length keeps brows and
# jaw above the highway. The player sees the same composition on small screens.
func _portrait(mark: Vector3, height: float, bearing: float, elevation: float,
		x: float, drop: float, lens: float, roll := 0.0) -> void:
	var facing := Basis.from_euler(Vector3(-deg_to_rad(elevation), deg_to_rad(bearing), 0))
	var at := mark + facing.x * x - facing.y * drop
	var eye := at + facing.z * (height * 0.5 / tan(deg_to_rad(lens * 0.5)))
	_aim(eye, at, lens, maxf(0.34, height * 0.26), roll)


func _view(shot: Rig, q: int, p: float) -> void:
	rig = shot
	var u := 0.55 if _still else smoothstep(0, 1, p)
	match shot:
		Rig.ALLEY:
			if q < 0:
				_aim(Vector3(0.69, 2.24, 5.84), Vector3(-0.85, 1.35, 1.16), 48, 2.75)
			else:
				_aim(Vector3(0.28, 1.74, 4.75), Vector3(-0.28, 1.34, -2.0), 48, 3.66)
		Rig.FOLLOW:
			var at := _cast.accuser.position
			_aim(at + Vector3(0.58, 1.97, 2.14), at + Vector3(0.19, 1.22, -0.62), 52, 1.26)
		Rig.PAIR:
			var slide := 0.15 * u if q == 0 else 0.0
			var rise := 0.24 if q == 0 else 0.0
			if q == -13:
				rise = 0.24 * u
			_aim(Vector3(0.47 + slide, 1.9, 4.23), Vector3(-0.18, 1.26 + rise, -0.62), 42, 2.43)
		Rig.HUMBLE:
			var push := 0.06 * (float(q == -5) + u) if q in [-4, -5] else 0.12 * u
			_portrait(_bear, 2.76 - push, 14 if q == 3 else 7, 10, -0.3, 0.51, 40)
		Rig.COAT:
			if q <= 2:
				_portrait(_man, 1.86 - 0.07 * u, 81, 8, -0.066, 0.45, 40)
			elif q >= 8:
				# Look farther down the passage on each return to the man.
				# Leave room over his shoulder as the company closes in.
				var angle := 14.0 if q == 8 else (8.0 if q == 10 else -5.8)
				var height := 2.24 if q == 8 else 2.46
				_portrait(_man, height - 0.08 * u, angle, 7, 0.29, 0.51, 42,
					3.0 if q == 8 else (-3.5 if q == 10 else 0.0))
				_plane.y = 3.95
			else:
				_portrait(_man, 2.08 - 0.09 * u, 19, 8, 0.13, 0.52, 42)
				_plane.y = 2.49
		Rig.GRIEF:
			var angle := 59.0 if q <= 4 else 31.0
			var tilt := 0.0
			if q == 6:
				tilt = 1.5 * smoothstep(0.8, 0.87, p)
			if q == 8 or q == 10:
				tilt = -3.5 if q == 10 else 3.0
			var lens := 34 if q in [8,12] else (35 if q == 4 else 36)
			var margin := -0.1 if q in [6,12] else -0.042
			var approach := smoothstep(0.53, 0.79, p) if q == 12 and not _still else u
			_portrait(_man, 1.16 - 0.08 * approach, angle, 6, margin, 0.14, lens, tilt)
		Rig.BASS:
			var angle := -41.0 if q <= 5 else -55.0
			if q == 3:
				angle = -6.0 if _still else lerpf(7, -32, smoothstep(0.5, 0.82, p))
			if q == 13:
				angle = -47.0
			var lens := 38 if q == 5 else (36 if q in [3,11] else 37)
			var span := 2.3 if q == 13 else 1.97
			_portrait(_bear, span, angle, 0, -0.04, 0.43 if q == 13 else 0.245, lens)
		Rig.ADDRESS:
			# Rise just enough to see the runners at the end of the passage
			# between the two performers.
			var angle := -18.0 + 5.0 * u
			var elevation := 3.6
			if q == 5:
				angle = -32.0 - 5.0 * u
				elevation = lerpf(-7.0, 6.0, 0.85 if _still else smoothstep(0.3, 0.58, p))
			elif q == 7:
				elevation = lerpf(-3.0, 6.0, 0.75 if _still else smoothstep(0.0, 0.35, p))
			var lens := 54.0 if q == 11 else (50.0 if q == 9 else 52.0)
			_portrait(_bear, 3.34 - 0.19 * u, angle, elevation, -0.36, 0.69, lens)
			_plane.y = 6.38
		Rig.PROFILE:
			var side := 1.65 if q <= 1 else 1.12
			var target := Vector3(0.04, 1.35, -0.28) if q <= 1 else Vector3(0.26, 1.8, -0.28)
			_aim(Vector3(side, 1.74, 3.82), target, 45, 4.43 if q == 9 else 1.82)
		Rig.HAND:
			# Leave the trembling fingers free to move within the shot.
			_portrait(Vector3(-0.7, 0.87, 0.55), 0.71, 24, 9, 0, 0.08, 40)
		Rig.RETREAT:
			_aim(Vector3(0.08, 2.94, 3.91), Vector3(0.19, 1.44, -0.7), 46, 5.6)
		Rig.ALONE:
			_portrait(_man, 1.26, 28.0, 8, 0.045, 0.25, 35)


func _move(a: Rig, b: Rig, q: int, p: float, weight: float) -> void:
	if weight <= 0.0 or _still and weight < 0.5:
		_view(a, q, p)
		return
	if weight >= 1.0 or _still:
		_view(b, q, p)
		return
	_view(a, q, p)
	_turn.capture(self, _plane.x, _plane.y)
	_view(b, q, p)
	_plane = _turn.blend(self, _plane.x, _plane.y, weight)


func _song(q: int, p: float, t: float) -> void:
	match q:
		0:
			_view(Rig.PAIR if p < 0.93 else Rig.HUMBLE, q, p)
		1:
			_move(Rig.HUMBLE, Rig.PROFILE, q, p, smoothstep(0.46, 0.68, p))
		2, 6:
			_move(Rig.COAT, Rig.GRIEF, q, p, smoothstep(0.39, 0.56, p))
		3:
			_view(Rig.HUMBLE if p < 0.5 else Rig.BASS, q, p)
			if p >= 0.5 and not _still:
				_plane.x = lerpf(_plane.x + 1.56, _plane.x, smoothstep(0.5, 0.67, p))
		4:
			var wide := smoothstep(0.46, 0.59, p) - smoothstep(0.76, 0.86, p)
			_move(Rig.GRIEF, Rig.COAT, q, p, wide)
		5:
			_move(Rig.BASS, Rig.ADDRESS, q, p, smoothstep(0.31, 0.46, p))
		7:
			_view(Rig.ADDRESS if p < 0.5 else Rig.BASS, q, p)
		8:
			_view(Rig.COAT if p >= 0.5 and p < 5.0 / 6 else Rig.GRIEF, q, p)
		9:
			_view(Rig.ADDRESS if p < 0.5 else Rig.PROFILE, q, p)
		10:
			# A single beat of the pickup into "And yet".
			if not _still and t >= 122.695 and t < Sheet.TIMES[10][3]:
				_view(Rig.HAND, q, p)
			else:
				var wide := smoothstep(0.24, 0.4, p) - smoothstep(0.7, 0.82, p)
				_move(Rig.GRIEF, Rig.COAT, q, p, wide)
		11:
			_view(Rig.ADDRESS if p < 5.0 / 6 else Rig.BASS, q, p)
		12:
			_move(Rig.COAT, Rig.GRIEF, q, p, smoothstep(0.53, 0.79, p))
		13:
			# "Means" lasts nearly eighteen seconds. The first steps only
			# open the frame a little while the audience can see his face.
			var retreat := 0.22 * smoothstep(0.5, 0.87, p)
			retreat += 0.78 * smoothstep(164.0, 174.42, t)
			_move(Rig.BASS, Rig.RETREAT, q, p, retreat)
		14:
			_move(Rig.RETREAT, Rig.ALONE, q, p, smoothstep(0.62, 0.88, p))


func _dialogue(q: int, p: float) -> void:
	match q:
		-1, 21:
			_view(Rig.ALLEY, q, p)
		-2, 20:
			if _still:
				_view(Rig.ALLEY, q, p)
			elif q == -2:
				_move(Rig.FOLLOW, Rig.PAIR, q, p, smoothstep(0.68, 1.0, p))
			else:
				_move(Rig.FOLLOW, Rig.ALLEY, q, p, smoothstep(0.20, 0.74, p))
		-4, -5:
			_view(Rig.HUMBLE, q, p)
		-6:
			_view(Rig.COAT, q, p)
		-8:
			_view(Rig.GRIEF, q, p)
		-9:
			_view(Rig.PROFILE, q, p)
		15, 16:
			_view(Rig.ALONE, q, p)
		17:
			_move(Rig.ALONE, Rig.PAIR, q, p, smoothstep(0.08, 0.44, p))
		_:
			_view(Rig.PAIR, q, p)


# Static equivalents use the middle of a walk. Looking and nodding can still
# move the performer's face within the frame.
func _fixed_bass(q: int, p: float) -> Vector3:
	match q:
		-4, -5:
			return Vector3(0.06, 1.92, -1.85)
		0, 1:
			return Vector3(-0.06, 1.92, -1.28)
		3:
			return Vector3(-0.1, 2.08, -0.94) if p < 0.5 else Vector3(0.23, 2.19, -0.27)
		5:
			return Vector3(0.63, 2.22, -0.07) if p < 0.385 else Vector3(0.66, 2.31, 0.56)
		11:
			return Vector3(0.71, 2.31, 0.16) if p < 5.0 / 6 else Vector3(0.59, 2.23, 0.33)
		13:
			return Vector3(0.88, 2.31, 0.1)
	return Vector3(0.62, 2.23, 0.41)


func frame(cast: Company, q: int, p: float, t: float) -> void:
	_cast = cast
	_still = GamePrefs.reduced_motion
	var follow := 0.0 if _still else 0.22
	if q == 12:
		follow *= 1.0 - smoothstep(0.63, 0.8, p)
	_man = Vector3(-0.49, 1.61, 0.27).lerp(cast.man_face(), follow)
	_bear = _fixed_bass(q, p) if _still else cast.bear_face()
	if q >= 0 and q <= 14:
		_song(q, p, t)
	else:
		_dialogue(q, p)
	if not _still and q in [8, 10] and p < 0.82:
		position += basis.x * (0.012 * sin(t * 2.37)) + basis.y * (0.009 * sin(t * 3.33))
	var shade := smoothstep(9.72, 10.23, q + p) - smoothstep(10.83, 11.18, q + p)
	shade += smoothstep(12.47, 12.96, q + p) - smoothstep(13, 13.53, q + p)
	_glass.set_shader_parameter(&"focus", _plane.x)
	_glass.set_shader_parameter(&"field", _plane.y)
	_glass.set_shader_parameter(&"lamp", to_local(Alley.WICK))
	_glass.set_shader_parameter(&"shadow", 0.11 + 0.14 * shade)
	_glass.set_shader_parameter(&"fade", smoothstep(0.54, 1.0, p) if q == 21 else 0.0)
	_glass.set_shader_parameter(&"simple", GamePrefs.reduced_effects)
