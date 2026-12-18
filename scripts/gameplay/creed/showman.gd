extends "res://scripts/gameplay/creed/waltz.gd"

const Bass := preload("res://scripts/gameplay/night/petition.gd")
const Timeline := preload("res://scripts/gameplay/creed/timeline.gd")

var _reduced: bool
var _p: float
var _finger: float
var _side: float


func perform(bear: Bass, at: Vector3, verse: int, p: float, seconds: float, count: float,
		voice: float, reduced: bool) -> void:
	_reduced = reduced
	_p = p
	_finger = 0
	_side = 0
	bear.visible = true
	match verse:
		Timeline.INTRO:
			var enter := smoothstep(0.0, 0.16, p)
			at += Vector3(1.19, 0, -2.26) * (1.0 - enter)
			_prologue(enter, seconds)
		Timeline.OVERTURE:
			step(count, 0.16, reduced, 0.0)
			var arm := _hold(0.19, 0.43, 0.67, 0.88)
			look = -46 * _hold(0.0, 0.246, 0.39, 0.78)
			lean = 8 + 7 * p
			nod = 14 - 18 * arm
			bend = 0.139 * p
			open(arm, 1.695 + 0.181 * sway, 1.035)
			_hush(smoothstep(0.76, 1.0, p))
		Timeline.OUTRO:
			var exit := clampf(inverse_lerp(0.574, 0.84, p), 0, 1)
			at += Vector3(13.0 * exit, 0, -0.4 * exit - 2.64 * sin(PI * exit))
			bear.visible = p < 0.84
			_epilogue(exit, seconds)
		Timeline.INTERLUDE, Timeline.BOW:
			step(count, 0, reduced, 0.0)
			_curtain(seconds, verse == Timeline.BOW)
		_:
			step(count, 1, reduced)
			_dance(verse)
	at.x += _side * (0.42 if reduced else 1.0)
	pose(bear, at, voice)
	bear._index.rotation.x = -1.25 * _finger
	bear._thumb.rotation.y = 0.58 * _finger


func _hold(start: float, peak: float, release: float, end: float) -> float:
	return smoothstep(start, peak, _p) - smoothstep(release, end, _p)


func _prologue(enter: float, seconds: float) -> void:
	var walk := smoothstep(0.0, 0.117, enter) - smoothstep(0.837, 1.0, enter)
	step(enter * 6, walk, _reduced, 0.421 * walk)
	var stand := smoothstep(0.21, 0.36, _p)
	var offer := _hold(0.28, 0.38, 0.41, 0.5)
	var listen := _hold(0.39, 0.45, 0.51, 0.61)
	var audience := smoothstep(0.71, 0.89, _p)
	yaw = -31 + 62 * stand - 54 * listen - 31 * audience
	look = 12 * stand - 46 * listen - 12 * audience
	lean = 14 - 12 * stand + 9 * audience
	bend = 0.134 * (1.0 - stand)
	nod = 12 - 14 * stand + 9 * listen + 11 * audience
	tilt = -11 * audience
	if not _reduced:
		nod += 2 * sin(seconds * 2.3)
	open(offer, 1.58, 1.01)
	left = left.lerp(Vector3(-0.54, 1.15, 0.26), offer)
	right = right.lerp(Vector3(0.198, 1.339, 0.516), audience)
	right_wrist.z -= 1.65 * audience


func _epilogue(exit: float, seconds: float) -> void:
	var turn := smoothstep(0.54, 0.59, _p)
	var glance := _hold(0.08, 0.24, 0.32, 0.42)
	var go := _hold(0.56, 0.62, 0.79, 0.84)
	step(exit * 18, go, _reduced, 0.67 * go)
	yaw = 37 * glance + turn * (90 + 33 * cos(PI * exit))
	look = 22 * glance - 38 * _hold(0.31, 0.4, 0.5, 0.59)
	lean = 14 - 12 * smoothstep(0.0, 0.14, _p)
	tilt = 6 * glance
	nod = -3 + 9 * _hold(0.34, 0.42, 0.46, 0.53)
	var tidy := _hold(0.0, 0.054, 0.08, 0.16)
	right = right.lerp(Vector3(0.057, 1.68, 0.501), tidy)
	right_wrist.z -= 1.81 * tidy
	var flourish := _hold(0.62, 0.646, 0.668, 0.712)
	kick = flourish
	open(flourish, 1.87, 1.17)
	if not _reduced:
		right.z += 0.31 * go * sin(beat * PI)
		left.z -= 0.31 * go * sin(beat * PI)
		nod += 1.6 * sin(seconds * 1.8)


func _dance(verse: int) -> void:
	nod = (-4 + 6 * accent) * energy
	tilt = -6 * sway * energy
	look = -7 * sway * energy
	kick = 0.42
	left += Vector3(-0.09, 0.23, 0.29 * sweep) * energy
	right += Vector3(0.09, 0.23, -0.29 * sweep) * energy
	match verse:
		1, 17:
			_whisper()
		2, 18:
			var rise := smoothstep(0.06, 0.52, _p)
			yaw = -18 * (1 - rise)
			look = -26 * (1 - rise)
			kick = 0.26 + 0.29 * rise
			open(1 - rise, 1.55, 1.06)
			_bow(_hold(0.48, 0.624, 0.69, 0.801), 24)
			_conduct(smoothstep(0.73, 0.88, _p))
		3, 19:
			_swagger()
			_strut(1 - smoothstep(0.17, 0.267, _p))
			_shuffle(_hold(0.19, 0.26, 0.42, 0.52))
			_ballroom(_hold(0.43, 0.55, 0.7, 0.81))
			look += 32 * smoothstep(0.68, 0.86, _p)
			_conduct(smoothstep(0.72, 0.94, _p))
		5, 11, 21, 27, 30:
			_swagger()
			if verse in [5, 21]:
				_strut(1 - smoothstep(0.08, 0.159, _p))
			if verse == 30:
				_bow(_hold(0.0, 0.1, 0.13, 0.22), 32)
			_shuffle(_hold(0.26, 0.32, 0.49, 0.56))
			if verse != 27:
				_spin(0.51, 0.706)
			_conduct(smoothstep(0.695, 0.805, _p))
		6, 12, 22:
			_statesman(verse == 12)
		8, 26:
			_ballroom(_hold(0, 0.05, 0.39, 0.53))
			_bow(_hold(0.441, 0.551, 0.588, 0.72), 29)
			_conduct(smoothstep(0.62, 0.81, _p))
			if verse == 26:
				look += 56 * _hold(0, 0.07, 0.116, 0.19) - 55 * _hold(0.13, 0.2, 0.25, 0.33)
		9, 25:
			_cabaret()
		14, 15, 16, 29, 32:
			_finale(verse)
		_:
			yaw = 39
			look = 16
			_shuffle(0.73)
			_conduct(0.69)


func _strut(amount: float) -> void:
	lean -= amount * 9
	stride += 0.049 * amount
	right = right.lerp(Vector3(0.579, 1.916, 0.651), amount)
	right_wrist.z += amount * 1.12
	left = left.lerp(Vector3(-0.637, 0.959, -0.298), amount)
	left_wrist.z += amount


func _whisper() -> void:
	var lift := 1.0 - smoothstep(0.72, 0.96, _p)
	var window := _hold(0.18, 0.335, 0.435, 0.591)
	energy *= 0.36
	hips *= 0.37
	roll *= 0.29
	twist *= 0.35
	kick = 0
	bend = 0.15 * lift
	yaw = 23 * window
	look = 29 * window - 13 * _hold(0.5, 0.599, 0.686, 0.78)
	nod = 13 * lift - 4 * window + 2.0 * accent
	lean = 15 * lift
	tilt = -8 * lift + 15 * window
	_hush(lift)
	left = left.lerp(Vector3(-0.91, 1.514, 0.63), window)
	left_wrist.z -= window * 1.61


func _hush(lift: float) -> void:
	right = right.lerp(Vector3(0.51, 1.877, 0.711), lift)
	right_wrist = right_wrist.lerp(Vector3(-0.18, -0.88, 2.92), lift)
	_finger = lift


func _bow(amount: float, depth: float) -> void:
	lean += depth * amount
	bend += 0.138 * amount
	nod += depth * 1.11 * amount
	left = left.lerp(Vector3(-0.94, 1.08, -0.21), amount)
	right = right.lerp(Vector3(0.161, 1.235, 0.718), amount)
	right_wrist = right_wrist.lerp(Vector3(-0.29, 0, -1.46), amount)


func _swagger() -> void:
	kick = 1.0
	swivel = 0.62
	lean = -3
	var swing := energy * sweep
	_side = -0.208 * sweep
	roll += 0.159 * swing
	twist += 0.182 * energy * sway
	tilt -= 9 * swing
	nod -= 3.0
	open(1, 1.72, 1.095)
	left.y += 0.479 * swing
	right.y -= 0.479 * swing
	right_wrist.z += 0.74 * swing
	left_wrist.z += 0.74 * swing


func _shuffle(amount: float) -> void:
	shuffle = amount
	swivel = amount
	_side += 0.312 * amount * sway
	twist += 0.264 * amount * sweep * energy
	hips.x -= 0.129 * amount * sway * energy
	left = left.lerp(Vector3(-0.691, 1.445 + 0.344 * sweep, 0.754), amount)
	right = right.lerp(Vector3(0.691, 1.445 - 0.344 * sweep, 0.754), amount)
	left_wrist.z -= (0.59 + pulse * 0.48) * amount * energy
	right_wrist.z += (0.59 + pulse * 0.48) * amount * energy


func _ballroom(amount: float) -> void:
	yaw += 81 * sin(TAU * _p * 2) * amount * energy
	look -= yaw * 0.38
	tilt -= 14 * amount
	twist *= 1.0 - amount * 0.53
	left = left.lerp(Vector3(-0.344, 1.443, 0.759), amount)
	right = right.lerp(Vector3(0.898, 2.074, 0.559), amount)
	left_wrist = left_wrist.lerp(Vector3(-0.22, -0.56, 1.534), amount)
	right_wrist = right_wrist.lerp(Vector3(-0.37, 0.22, 2.644), amount)


func _spin(start: float, end: float) -> void:
	var fraction := smoothstep(start, end, _p)
	var curve := sin(PI * fraction)
	yaw += 17 * curve if _reduced else 360 * fraction
	look -= 29 * curve
	stance -= 0.042 * curve
	lean -= 6 * curve
	left = left.lerp(Vector3(-0.446, 1.775, 0.628), curve)
	right = right.lerp(Vector3(0.483, 1.284, 0.625), curve)


func _statesman(pride: bool) -> void:
	kick = 0.16
	yaw = -27 * (1 - smoothstep(0.12, 0.26, _p))
	look = -0.74 * yaw
	nod -= 8 * _hold(0.17, 0.273, 0.447, 0.509)
	var chest := _hold(0.021 if pride else 0.174, 0.215 if pride else 0.3, 0.55, 0.81)
	right = right.lerp(Vector3(0.153, 1.483, 0.548), chest)
	right_wrist.z -= 1.895 * chest
	var sweep_out := smoothstep(0.449, 0.577, _p)
	left = left.lerp(Vector3(-1.223, 1.774, 0.487), sweep_out)
	left_wrist.z -= 1.724 * sweep_out
	_conduct(smoothstep(0.726, 0.87, _p) * (1.0 if pride else 0.48))


func _cabaret() -> void:
	var tip := _hold(0.02, 0.104, 0.165, 0.252)
	right = right.lerp(Vector3(0.374, 2.376, 0.47), tip)
	right_wrist.z += 3.15 * tip
	tilt -= 18 * tip
	_bow(_hold(0.163, 0.264, 0.349, 0.458), 38)
	_shuffle(_hold(0.384, 0.48, 0.659, 0.746))
	yaw += 49 * _hold(0.661, 0.78, 0.825, 0.907)
	look += 22 * _hold(0.661, 0.78, 0.825, 0.907)
	_spin(0.824, 0.986)
	_conduct(smoothstep(0.85, 0.96, _p))


func _conduct(amount: float) -> void:
	var baton := sway * energy
	var beat_lift := 0.184 * accent * energy
	open(amount, 1.87 + beat_lift, 1.065)
	left.y += amount * 0.418 * baton
	right.y -= amount * 0.418 * baton
	nod -= amount * 9
	tilt += amount * 8 * baton
	right_wrist.z += amount * (0.61 - baton)
	left_wrist.z -= amount * (0.61 + baton)


func _finale(verse: int) -> void:
	kick = 1
	var tall := 1 - smoothstep(0.121, 0.29, _p)
	lean -= 9 * tall
	hips.y += 0.061 * tall
	_conduct(1.0)
	if verse == 15:
		_spin(0.271, 0.467)
	else:
		yaw += 39 * _hold(0.23, 0.312, 0.338, 0.456) * energy
		look -= 0.43 * yaw
	if verse in [16, 32]:
		var face := smoothstep(0.497, 0.641, _p)
		look *= 1.0 - face
		_final_pose(smoothstep(0.681, 0.777, _p))


func _final_pose(amount: float) -> void:
	var motion := 1.0 - amount
	twist *= motion
	roll *= motion
	hips *= motion
	energy *= motion
	stride *= motion
	stance = lerpf(stance, 0.428, amount)
	tilt *= motion
	nod = lerpf(nod, -10, amount)
	lean = lerpf(lean, -3, amount)
	open(amount, 2.243, 1.126)
	left_wrist.z -= 0.64 * amount
	right_wrist.z += 0.64 * amount


func _curtain(seconds: float, last: bool) -> void:
	_final_pose(1)
	var bow := _hold(0.048, 0.237, 0.404, 0.556)
	var laugh := bow
	if last:
		laugh = _hold(0.032, 0.061, 0.208, 0.236) + _hold(0.82, 0.839, 0.882, 0.91)
		bow = _hold(0.033, 0.138, 0.173, 0.264) + _hold(0.786, 0.829, 0.871, 0.97)
		var sweep_out := _hold(0.246, 0.417, 0.504, 0.612)
		look -= 36 * sweep_out
		left.y -= sweep_out * 0.938
		right.y += sweep_out * 0.119
		# The separated orchestral accents lead into the last cackle.
		for t: float in [362.42, 362.93, 363.495, 364.14, 366.0]:
			var stroke := smoothstep(t - 0.16, t, seconds) - smoothstep(t, t + 0.27, seconds)
			nod += stroke * 15
			right.y -= stroke * 0.52
			left.y -= stroke * 0.52
			bend += stroke * 0.111
	_bow(bow, 31)
	if not _reduced:
		roll += 0.047 * laugh * sin(seconds * 16)
		bend += 0.03 * laugh * sin(seconds * 21)
	var lower := smoothstep(0.79 if last else 0.54, 0.96, _p)
	left = left.lerp(Vector3(-0.58, 1.014, 0.17), lower)
	right = right.lerp(Vector3(0.58, 1.014, 0.17), lower)
	left_wrist *= 1.0 - lower
	right_wrist *= 1.0 - lower
	nod += 23 * lower
	lean += 17 * lower
	stance -= 0.159 * lower
