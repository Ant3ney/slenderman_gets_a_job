extends Camera3D

const Cast := preload("res://scripts/gameplay/tribunal/company.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")
const Sheet := preload("res://scripts/gameplay/tribunal/cue_sheet.gd")
const Turn := preload("res://scripts/gameplay/camera_turn.gd")

# Seconds on either side of the lyric. Allow the reverse angles a longer arc
# and leave a clear beat on each of the two "And you" replies.
const LEAD := {
	"asleep": 1.13, "solo": 0.94, "respect": 1.32, "reproach": 1.25,
	"creed": 1.39, "doubt": 1.05, "descent": 0.57, "ascent": 0.61,
	"threshold": 0.81, "amnesia": 0.53, "landing": 0.8, "duet": 0.99,
	"grin": 0.8, "teeth": 0.84, "clown": 0.68, "counter": 0.86,
	"soma": 0.62, "alien": 0.59, "challenge": 0.62, "exchange": 1.02,
	"await": 0.8, "skeptics": 1.1, "demand": 0.81, "address": 0.6,
	"band": 0.93, "united": 0.82, "judgment": 1.07, "chorus": 1.37,
	"formation": 1.05, "refuse": 0.89, "diagonal": 1.36, "oath": 1.08,
}

var focus_plane := MeshInstance3D.new()
var _focus := ShaderMaterial.new()
var _target: Vector3
var _turn := Turn.new()
var _plane: Vector2


func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	_focus.shader = preload("res://scripts/gameplay/tribunal/focus.gdshader")
	# The depth pass reads opaque scenery. Leave the transparent light shafts on top.
	_focus.render_priority = -100
	focus_plane.mesh = quad
	focus_plane.material_override = _focus
	focus_plane.position.z = -1.0
	focus_plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(focus_plane)


func _aim(eye: Vector3, target: Vector3, fov_degrees := 40.0, roll := 0.0) -> void:
	_target = target
	Lens.aim(self, eye, target, fov_degrees, roll)


# Both ends use the live cast at this instant, even after a seek.
func sample_neighbor(cast: Cast, shot: String, t: float, u: float) -> void:
	_compose(cast, shot, t, u, false)
	_turn.capture(self, _plane.x, _plane.y)


func frame(cast: Cast, shot: String, t: float, u: float, cue: Sheet.Cue, reduced: bool, weight: float) -> void:
	_compose(cast, shot, t, u, reduced)
	if weight < 1.0:
		_plane = _turn.blend(self, _plane.x, _plane.y, weight)
	if not reduced:
		_handheld(t, cue)
	_focus.set_shader_parameter(&"focus_distance", _plane.x - 0.23)
	_focus.set_shader_parameter(&"sharp_range", _plane.y)


func _compose(cast: Cast, shot: String, t: float, u: float, reduced: bool) -> void:
	var face := cast.lead.head.global_position
	# Follow the floor marks through the rapid replies. The clown snaps his
	# head forward on "teeth" and should move independently of the lens.
	if t >= 96.78:
		face = cast.lead.global_position + Vector3(0, 2.28, 0.17)
	var neck := face - Vector3.UP * 0.271
	var clown := cast.guests[0].global_position + Vector3(0, 2.37, 0.22) * Cast.STATURE[0]
	match shot:
		"asleep":
			if t < 12.605:
				_aim(Vector3(3.149, 2.176, 7.76).lerp(Vector3(0, 2.29, 7.126), u),
					Vector3(0, 2.258, -0.959), 38)
			else:
				_aim(Vector3(-1.866, 2.315, 1.749).lerp(Vector3(-1.246, 2.194, 1.163), u), face, 33)
		"first_light":
			_aim(Vector3(-1.246, 2.194, 1.163).lerp(Vector3(-0.934, 2.741, 2.559), u),
				face - Vector3.UP * 0.272 * u, 33)
		"solo":
			_aim(face + Vector3(-2.592, -0.159, 0.485).lerp(Vector3(-2.349, -0.27, 1.239), u),
				neck + Vector3(0.021, 0.013, 0.746), 41)
		"pride":
			_aim(Vector3(1.845, 1.236, 4.513).lerp(Vector3(0.73, 1.011, 3.618), u),
				neck + Vector3(-0.469, -0.242, 0.06), 38)
		"respect":
			_aim(Vector3(-2.871, 2.843, 2.35 + u * 0.334), neck + Vector3(0.39, 0.016, 0.278), 35)
		"bow":
			_aim(Vector3(0.884, 2.023, 4.813 - u * 0.779), Vector3(0.041, 2.287, 0.135), 38)
		"reproach":
			_aim(face + Vector3(2.464, -0.196, 2.03 + u * 0.52),
				neck + Vector3(-0.117, 0.027, 0.51), 38, -0.052 * u)
		"creed":
			_aim(Vector3(-2.671, 0.661, 4.795).lerp(Vector3(-0.937, 0.876, 3.239), u),
				Vector3(0.073, 2.326, 0), 39)
		"doubt":
			_aim(Vector3(-1.572 + 3.23 * u, 2.378, 5.736 - 1.623 * u), Vector3(-0.071, 2.611, 0), 39, u * 0.044)
		"turn", "summon":
			var follow := 0.0 if shot == "turn" else u
			_aim(Vector3(0.826, 2.437, 4.706).lerp(Vector3(3.724, 1.913, 4.764), follow),
				Vector3(0.584, 2.413, 0.006).lerp(Vector3(4.681, 1.736, 0.241), follow), 42)
		"descent", "ascent", "threshold":
			var door := cast.house.PORTAL
			if shot == "descent":
				_aim(door + Vector3(-0.413, 1.831, 2.071 - u * 3.243), door + Vector3(0, -0.333, -5.216), 58)
			elif shot == "ascent":
				_aim(door + Vector3(0.311, 0.767, 0.186 + u * 0.784), clown.lerp(
					door + Vector3(0, 1.234, -1.942), 0.479), 53)
			else:
				_aim(door + Vector3(-3.456, 1.227, 4.473 + 0.52 * u), door + Vector3(-0.791, 1.31, 0.394), 46)
		"landing":
			_aim(Vector3(-4.354, 3.419, 6.892).lerp(Vector3(-2.113, 3.583, 8.1), u),
				Vector3(1.129, 1.726, 1.311), 43)
		"duet":
			_aim(Vector3(-0.216, 1.93, 5.071 - 0.356 * u), neck.lerp(clown, 0.46) - Vector3.UP * 0.37, 42)
		"grin":
			_aim(Vector3(-1.572, 2.494, 4.856 - u), clown + Vector3(-0.533, -0.267, 0), 33)
		"teeth":
			if t > 150:
				_aim(Vector3(0.52, 3.95, 17.8), clown + Vector3(-0.37, -0.135, 0), 6.3 - 1.3 * u, 0.057 * u)
			else:
				var view := Vector3(-0.413, -0.111, 2.384 - u * 0.496)
				_aim(clown + view, clown + Vector3(-0.548, -0.143, 0), 36, 0.057 * u)
		"clown":
			_aim(clown + Vector3(-1.412 + u * 1.364, 0.563, 3.136), clown + Vector3(-0.614, -0.372, 0), 37)
		"counter":
			_aim(face + Vector3(0.298, -0.384, 3.719 - 0.484 * u), neck + Vector3(0.693, -0.164, 0.416), 37)
		"soma":
			var helmet := cast.guests[2].global_position + Vector3.UP * 2.29 * Cast.STATURE[2]
			_aim(Vector3(-0.85, 2.53, 7.8), helmet + Vector3(0.38, -0.25, 0), 25 - 3 * u)
		"alien":
			var dome := cast.guests[4].head.global_position
			_aim(Vector3(-0.85, 2.53, 7.8), dome + Vector3(-0.31, -0.22, 0), 22 - 3 * u)
		"amnesia":
			if t < 96:
				var entry := cast.house.PORTAL
				_aim(entry + Vector3(-3.153, 3.428, 3.521), entry + Vector3(-0.146, 1.391, 0.129), 43)
			else:
				var brute := cast.guests[6].global_position + Vector3.UP * 2.29 * Cast.STATURE[6]
				_aim(Vector3(-0.85, 2.53, 7.8), brute + Vector3(-0.25, -0.25, 0), 22 - 3 * u)
		"challenge":
			_aim(face + Vector3(-1.245 + 1.073 * u, -0.317, 2.842), neck + Vector3(0.563, 0, 0), 37)
		"exchange":
			_aim(Vector3(3.215, 3.858, 8.118).lerp(Vector3(0.953, 3.243, 8.123), u), Vector3(0, 1.933, 1.246), 40)
		"await", "answer", "band":
			var distance := 7.299
			if shot == "await":
				distance += 0.769 * (1 - u)
			elif shot == "answer":
				distance -= u * 0.642
			_aim(Vector3(0, 3.598, distance), Vector3(0, 2.375, -0.461), 35)
		"skeptics":
			_aim(Vector3(-2.631 + 5.25 * u, 3.144, 4.067), Vector3(-1.952 + 4.453 * u, 2.611, -0.242), 36)
		"demand", "address", "judgment":
			var reach := 1.0 - u
			if shot == "judgment" and t > 168.325:
				reach = 0.421
			var side := -1.0 if shot == "demand" else 1.0
			_aim(face + Vector3(side * 0.654, -0.629, 2.798 + reach * 0.78),
				neck + Vector3(side * 0.663, -0.069, 0), 38)
		"united", "chorus":
			_aim(Vector3(0, 3.956, 12.314 - 0.863 * u), Vector3(0, 1.914, 0.832), 41 if shot == "chorus" else 38)
		"formation":
			_aim(Vector3(-1.543 + 1.364 * u, 1.64, 11.646), Vector3(-0.36 * (1.0 - u), 2.148, 1.265), 42)
		"refuse":
			_aim(Vector3(1.676 - u * 2.571, 2.483, 8.117), Vector3(-0.287, 2.233, 1.412), 39)
		"diagonal":
			_aim(Vector3(5.42 - u * 6.274, 7.656, 9.773), Vector3(0.36 * (1.0 - u), 1.376, 1.517), 45, 0.081 * (1.0 - u))
		"oath":
			_aim(Vector3(0, 4.562 - 2.926 * u, 11.931), Vector3(0, 1.949, 1.019), 41)
		"crimson":
			var focus := smoothstep(203.245, 205.977, t)
			var retreat := u if t >= 218.035 else 0.0
			_aim(Vector3(0, 1.636 + 1.494 * focus, 11.931 - 0.586 * focus + retreat * 2.338), Vector3(0, 1.949, 1.019), 41)
	_lens(shot, t, reduced, face, clown)


func _lens(shot: String, t: float, reduced: bool, face: Vector3, clown: Vector3) -> void:
	var subject := _target
	var depth := 0.43
	match shot:
		"asleep":
			if t < 12.605:
				_pull_back(30)
			else:
				subject = face
		"first_light", "solo", "pride", "respect", "bow", "reproach", "creed", "doubt", \
				"counter", "challenge", "demand", "address", "judgment":
			subject = face
		"grin", "teeth", "clown", "ascent":
			subject = clown
		"duet":
			subject = face.lerp(clown, smoothstep(98.19, 99.55, t))
		"await", "answer", "band":
			_pull_back(24)
			depth = 0.91
		"exchange", "landing":
			_pull_back(31)
			depth = 1.24
		"united", "chorus", "formation", "oath", "crimson":
			_pull_back(22)
			depth = 1.78
			if shot == "crimson" and not reduced:
				var punch := smoothstep(208.25, 208.62, t) - smoothstep(208.93, 209.65, t)
				_target = _target.lerp(face - Vector3.UP * 0.35, punch * 0.77)
				Lens.aim(self, position, _target, fov - 10.0 * punch, -0.14 * punch)
				subject = _target
				depth -= 1.32 * punch
		"diagonal":
			_pull_back(27)
			depth = 2.85
		"refuse":
			var reply := smoothstep(186.25, 186.91, t) - smoothstep(187.72, 188.49, t)
			subject = face.lerp(clown, reply)
			_pull_back(25)
			if not reduced:
				_target = _target.lerp(Vector3(clown.x, 2.45, clown.z), reply * 0.76)
				Lens.aim(self, position, _target, fov - 5.1 * reply, 0.143 * reply)
	_plane = Vector2(-to_local(subject).z, depth)


func _pull_back(angle: float) -> void:
	# Match the storyboard's width at the subject while compressing the rows behind it.
	var ratio := tan(deg_to_rad(fov * 0.5)) / tan(deg_to_rad(angle * 0.5))
	position = _target + (position - _target) * ratio
	fov = angle


func _handheld(t: float, cue: Sheet.Cue) -> void:
	var finale := smoothstep(152.145, 185.315, t)
	var lock := smoothstep(205.35, 205.975, t) - smoothstep(206.45, 208.62, t)
	lock += smoothstep(216.47, 217.888, t) - smoothstep(218.485, 220.475, t)
	var motion := smoothstep(Sheet.LEAD_WAKES_SECONDS, 23.55, t) * (1.0 - lock)
	motion *= 1.0 - smoothstep(Sheet.FINAL_CHORD, 228.7, t)
	var elapsed := t - cue.verified_start_seconds
	var hit := (smoothstep(0.0, 0.18, elapsed) - smoothstep(0.23, 0.7, elapsed)) if cue.line else 0.0
	var swing := sin(t * 2.29) + 0.32 * sin(t * 6.53) + 0.11 * sin(t * 15.45)
	var bounce := cos(t * 3.11) + 0.29 * sin(t * 9.78) + 0.09 * cos(t * 17.63)
	var height := position.distance_to(_target) * tan(deg_to_rad(fov * 0.5))
	var drift := Vector3(swing, bounce * 0.58, 0) * (0.019 + 0.022 * finale)
	var bank := 0.019 * swing + hit * (0.027 + 0.034 * finale) * (-1 if cue.line % 2 else 1)
	var landing := smoothstep(227.835, Sheet.FINAL_CHORD, t) - smoothstep(228.12, 228.6, t)
	drift.y -= 0.059 * landing
	position += basis * drift * height * motion
	basis = basis * Basis(Vector3.BACK, bank * motion)
	fov *= 1.0 - motion * (hit * (0.043 + 0.026 * finale) + landing * 0.11)
