extends Camera3D

const Cast := preload("res://scripts/gameplay/tribunal/company.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")


func _aim(eye: Vector3, target: Vector3, fov_degrees := 40.0, roll := 0.0) -> void:
	Lens.aim(self, eye, target, fov_degrees, roll)


func frame(cast: Cast, shot: String, t: float, u: float) -> void:
	var face := cast.lead.head.global_position
	var neck := face - Vector3.UP * 0.271
	var clown := cast.guests[0].head.global_position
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
			_aim(Vector3(-2.871, 2.843, 1.243 + u * 0.334), neck + Vector3(0.39, 0.016, 0.278), 35)
		"bow":
			_aim(Vector3(0.884, 2.023, 4.813 - u * 0.779), Vector3(0.041, 2.287, 0.135), 38)
		"reproach":
			_aim(face + Vector3(2.464, -0.196, 0.429 + u * 0.824),
				neck + Vector3(-0.117, 0.027, 0.741), 42, -0.052 * u)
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
			var view := Vector3(-0.413, -0.111, 2.384 - u * 0.496)
			_aim(clown + view, clown + Vector3(-0.548, -0.143, 0), 36, 0.057 * u)
		"clown":
			_aim(clown + Vector3(-1.412 + u * 1.364, 0.563, 3.136), clown + Vector3(-0.614, -0.372, 0), 37)
		"counter":
			_aim(face + Vector3(0.298, -0.384, 3.719 - 0.484 * u), neck + Vector3(0.693, -0.164, 0.416), 37)
		"soma":
			var helmet := cast.guests[2].head.global_position
			var detail := 0.79 if t > 140 else 1.0
			_aim(helmet + Vector3(-0.273, -0.143, 3.421 - u * 0.441) * detail,
				helmet + Vector3(0.572, -0.299, 0), 41)
		"alien":
			var dome := cast.guests[4].head.global_position
			_aim(dome + Vector3(-0.372, 0.247, 2.732 - u * 0.643), dome + Vector3(-0.273, -0.259, 0), 41)
		"amnesia":
			if t < 96:
				var entry := cast.house.PORTAL
				_aim(entry + Vector3(-3.153, 3.428, 3.521), entry + Vector3(-0.146, 1.391, 0.129), 43)
			else:
				var brute := cast.guests[6].head.global_position
				_aim(brute + Vector3(0.114, -0.229, 2.449 - 0.324 * u), brute + Vector3(-0.441, -0.264, 0), 39)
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
			_aim(Vector3(0, 3.956, 12.314 - 0.863 * u), Vector3(0, 1.914, 0.832), 38)
		"formation":
			_aim(Vector3(-1.543 + 1.364 * u, 1.147, 11.646), Vector3(0, 2.148, 1.265), 39)
		"refuse":
			_aim(Vector3(1.676 - u * 2.571, 2.483, 8.117), Vector3(-0.287, 2.233, 1.412), 39)
		"diagonal":
			_aim(Vector3(5.42 - u * 6.274, 7.656, 9.773), Vector3(0, 1.376, 1.517), 41, 0.081 * (1.0 - u))
		"oath":
			_aim(Vector3(0, 4.562 - 2.926 * u, 11.931), Vector3(0, 1.949, 1.019), 38)
		"crimson":
			var focus := smoothstep(203.245, 205.977, t)
			var retreat := u if t >= 218.035 else 0.0
			_aim(Vector3(0, 1.636 + 1.494 * focus, 11.931 - 0.586 * focus + retreat * 2.338), Vector3(0, 1.949, 1.019), 38)
