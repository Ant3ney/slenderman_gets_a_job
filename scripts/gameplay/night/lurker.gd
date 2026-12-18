extends "res://scripts/gameplay/tribunal/performer.gd"

var _crawl := 0.0
var _weight := 0.0
var _stiff := false
var _reach := 0.0
var _cant := 0.0


func _init(identity: String) -> void:
	super(identity)
	if _fire:
		_fire.free()
		_fire = null
	if _guitar:
		_guitar.free()
		_guitar = null
	for label: Label3D in find_children("*", "Label3D", true, false):
		label.free()
	# The band's props are fused to the hand meshes. Mirror the empty hand.
	if role in Costume.BAND:
		_stiff = true
		_mirror(arms[0].end, arms[1].end)
	elif role == "conductor":
		_mirror(arms[1].end, arms[0].end)
	elif role == "brute":
		_mirror(arms[1].lower, arms[0].lower)
	match role:
		"alien":
			_crawl = 1.0
		"thorn":
			_crawl = 0.96
			_cant = -0.16
		"growth":
			_crawl = 0.61
			_cant = 0.23
		"flesher":
			_crawl = 0.43
			_cant = -0.24
		"grunt":
			_crawl = 0.67
			_reach = 0.37
		"bunker":
			_weight = 0.66
			_reach = 0.39
		"brute", "diver":
			_weight = 1.0
			_cant = 0.14 if role == "brute" else -0.09
		"clown":
			_cant = 0.31
			_reach = 0.88
		"conductor":
			_reach = 0.72
		"fox":
			_cant = -0.21
			_reach = 0.42
		"rabbit", "chick":
			_cant = 0.14 if role == "rabbit" else -0.16
			_reach = 0.24
	if _throat:
		_throat.scale.y = 0.215
		jaw.position.y = -0.349
	elif role in ["fox", "alien"]:
		jaw.rotation.x = 0.31


func _mirror(part: MeshInstance3D, source: MeshInstance3D) -> void:
	part.mesh = source.mesh
	part.scale.x = -1.0


func _watch(target: Vector3, fix: float, scan: float, dip: float, strain: float, tremor: float) -> void:
	var gaze := scan * (0.37 + _reach * 0.22)
	var pitch := 0.14 - 0.22 * _crawl + 0.076 * scan
	if role != "thorn":
		var mark := to_local(target) - chest.transform * head.position
		var bearing := atan2(mark.x, mark.z)
		var down := -atan2(mark.y, Vector2(mark.x, mark.z).length())
		var lock := fix * (1.0 - smoothstep(1.37, 2.44, absf(bearing)))
		gaze = lerpf(gaze, clampf(bearing, -1.02, 1.02), lock)
		pitch = lerpf(pitch, clampf(down, -0.78, 0.46), lock)
	var tilt := _cant + 0.17 * scan - 0.47 * chest.rotation.z + 0.058 * tremor
	match role:
		"clown":
			tilt -= 0.71 * strain
		"chick", "rabbit":
			tilt += 0.21 * dip
		"thorn":
			gaze += 0.51 * strain
			tilt -= 0.35 * dip
		"diver", "brute":
			pitch += 0.19 * (1.0 - fix)
		"growth", "flesher":
			tilt -= 0.37 * dip
	head.basis = chest.basis.inverse() * Basis.from_euler(Vector3(pitch - 0.22 * dip, gaze, tilt))
	# A held intake of breath, independent of the two voices.
	if _throat:
		var depth := strain * (0.165 if role == "clown" else 0.101)
		_throat.scale.y = 0.215 + depth
		jaw.position.y = -0.349 - depth
	elif role in ["fox", "alien"]:
		jaw.rotation.x = 0.16 + strain * 0.39
	elif _stiff:
		jaw.rotation.x = 0.19 * smoothstep(0.69, 0.81, strain)


# The front foot plants opposite the rear one. Gait advances by one per footfall.
func creep(t: float, pos: Vector3, yaw: float, gait: float, speed: float, low: float,
		variant: int, target := Vector3(-0.72, 1.67, 0.12)) -> void:
	position = pos
	rotation.y = deg_to_rad(yaw)
	var phase := gait * PI + float(variant % 2) * PI
	var drive := sqrt(speed)
	var stride := cos(phase) * drive
	var pass_by := sin(phase) * drive
	var crawl := lerpf(_crawl, 1.0, low) if _crawl > 0 else 0.0
	var slow := t * (1.0 - 0.39 * _weight) + variant * 2.39996
	var breath := sin(slow * 1.85)
	var scan := sin(slow * 0.87) + 0.41 * sin(slow * 1.97)
	# Each creature looks away, fixes on the man, then lifts its shoulders.
	# Vary both the length of the stare and the delay before the body follows.
	var wait := 3.49 + (variant % 5) * 0.56 + _weight
	var beat := fposmod(t + variant * 1.79 + 0.29 * sin(slow * 0.91), wait)
	var snap := 0.13 if _stiff else 0.24 + 0.27 * _weight
	var hold := smoothstep(0.22, 0.22 + snap, beat) - smoothstep(wait - 1.13, wait - 0.27, beat)
	var fix := (0.16 + 0.84 * hold) * (1.0 - speed)
	var dip := smoothstep(0.12, 0.28, beat) - smoothstep(0.28, 0.68, beat)
	var strain := smoothstep(0.37, 1.42, beat) - smoothstep(wait - 1.33, wait - 0.37, beat)
	strain *= 1.0 - speed
	var tremor := sin(slow * 29.1) * (smoothstep(1.23, 1.49, beat) - smoothstep(1.52, 1.94, beat)) * strain
	if GamePrefs.reduced_motion:
		breath = 0
		scan = 0
		tremor = 0
		dip = 0
		fix = 1 - speed
		strain *= 0.5
	if _stiff:
		# The whole head catches up to the eyes in one short mechanical turn.
		scan = smoothstep(-0.29, -0.18, scan) + smoothstep(0.18, 0.29, scan) - 1
	var sink := low * (0.36 if role != "conductor" else 0.12)
	var height := lerpf(0.971 - sink, 0.529 + 0.065 * (1 - low), crawl)
	height += breath * 0.029 - 0.058 * speed + 0.068 * absf(pass_by)
	height += strain * (0.094 * crawl - 0.052)
	var lean := lerpf(0.21 + 0.47 * low + 0.24 * speed, 1.23 + 0.17 * low, crawl)
	lean += 0.061 * breath + (0.245 - 0.37 * crawl) * strain - 0.08 * dip
	var roll := _cant * 0.31 + pass_by * (0.047 + _weight * 0.056)
	roll += (_cant * 0.61 + 0.06 * scan) * strain + 0.022 * tremor
	var twist := stride * (0.16 - _weight * 0.08) + 0.054 * scan
	var drift := 0.024 * scan + (0.068 + 0.041 * _weight) * pass_by
	chest.position = Vector3(drift, height, -crawl * 0.41 + 0.068 * strain)
	chest.rotation = Vector3(lean, twist, roll)
	_watch(target, fix, scan * (1 - 0.65 * speed), dip * (1 - speed), strain, tremor)
	for i in 2:
		var s := 2 * i - 1
		var lift := maxf(0, -s * pass_by)
		var plant := s * stride
		var hip := chest.position + Vector3(0.191 * s, 0, 0)
		var foot := Vector3(s * (0.257 + 0.16 * crawl + 0.073 * low),
			0.125 + lift * (0.13 + 0.092 * speed), plant * 0.317 - 0.63 * crawl + s * 0.059)
		legs[i].bend(hip, foot, Vector3(s * (0.24 + 0.97 * crawl), 0.32 * crawl, 1.0))
		legs[i].end.rotation = Vector3(-0.28 * lift, s * (0.19 + 0.64 * crawl), 0)
		var shoulder := chest.transform * Vector3(0.456 * s, 0.665, 0)
		var near := 1.0 if i == variant % 2 else 0.41
		var hook := _reach * (0.53 + 0.31 * s + 0.16 * fix)
		shoulder.y += 0.106 * strain * near
		var hand := shoulder + Vector3(s * (0.104 + 0.088 * hook), -0.749 + 0.26 * absf(plant)
			+ 0.34 * hook, 0.161 + 0.41 * hook - 0.459 * plant)
		hand += Vector3(0.078 * s, 0.35 + _reach * 0.15, 0.119) * strain * near
		hand.y = maxf(hand.y, 0.395)
		var front := Vector3(s * (0.564 + 0.132 * lift),
			0.157 + maxf(0, s * pass_by) * 0.221, 0.348 - 0.31 * plant)
		front += Vector3(s * 0.076, 0.104, 0.19) * strain * near
		hand = hand.lerp(front, crawl)
		hand.y += 0.036 * tremor * near
		arms[i].bend(shoulder, hand, Vector3(s * (0.52 + 0.64 * crawl), -0.64, -1))
		var wrist := Vector3(-0.29 - 0.93 * hook + 0.54 * plant, s * 0.21, 0.19 * s)
		wrist += Vector3(-0.47, 0.29 * s, 0.41 * s) * strain * near
		wrist.z += 0.15 * tremor
		arms[i].end.rotation = wrist.lerp(Vector3(1.57, s * 0.27, s * PI), crawl)
