extends RefCounted

var weight := 0.0
var hips: Vector3
var roll: float
var twist: float
var tilt: float
var nod: float
var left: Vector3
var right: Vector3
var strum: float
var kick: float
var reach: float
var jump: float
var bend: float


func sample(role: String, count: float, energy: float, kicks: float) -> void:
	weight = energy
	if weight <= 0.0:
		return
	var phase := count * PI * 0.5
	var sway := sin(phase)
	var rock := cos(phase)
	var pump := sin(phase * 2.0)
	var stomp := cos(phase * 2.0)
	var dip := 1.0 - stomp * stomp
	kick = lerpf(sway, stomp, kicks)
	reach = lerpf(0.36, 0.69, kicks)
	hips = Vector3(-0.13 * kick, -0.15 * dip, 0)
	roll = 0.115 * kick
	twist = 0.23 * rock
	nod = 12.0 * pump
	tilt = -13.0 * sway
	match role:
		"bear":
			left = Vector3(-0.45, 1.78 + 0.16 * stomp, 0.65)
			right = Vector3(0.68 + 0.19 * sway, 1.82 + 0.68 * rock, 0.45)
			twist = 0.4 * sway
			nod = -9.0 + 14.0 * dip
		"rabbit":
			strum = 0.82 + 1.12 * pump
			nod = 27.0 * stomp
			tilt = 17.0 * rock
		"chick":
			left = Vector3(-0.64 - 0.14 * rock, 1.65 + 0.29 * sway, 0.53)
			right = Vector3(0.73 + 0.32 * pump, 1.52 + 0.38 * stomp, 0.36)
			tilt = 23.0 * rock
		"fox":
			left = Vector3(-0.59 + 0.28 * rock, 2.03 + 0.44 * sway, 0.36)
			right = Vector3(0.73, 1.27 - 0.42 * sway, 0.49)
			twist = -0.46 * sway
		"clown":
			left = Vector3(-0.85, 1.78 + 0.64 * sway, 0.32)
			right = Vector3(0.85, 1.78 - 0.64 * sway, 0.32)
			tilt = 26.0 * sway
			roll = 0.18 * rock
		"growth":
			left = Vector3(-0.59 + 0.18 * sway, 2.23 + 0.27 * pump, 0.31)
			right = Vector3(0.55 + 0.22 * sway, 2.28 - 0.25 * pump, 0.34)
			roll = -0.19 * sway
		"diver":
			left = Vector3(-0.52, 1.54 + 0.49 * pump, 0.53 + 0.31 * stomp)
			right = Vector3(0.52, 1.54 - 0.49 * pump, 0.53 - 0.31 * stomp)
			nod = 18.0 * rock
		"flesher":
			left = Vector3(-0.37 + 0.26 * rock, 1.56 + 0.29 * sway, 0.69)
			right = Vector3(0.47, 2.19 + 0.34 * rock, 0.32)
			twist = 0.56 * pump
		"alien":
			left = Vector3(-0.49, 1.17 + 0.33 * rock, 0.63 + 0.22 * sway)
			right = Vector3(0.49, 1.17 - 0.33 * rock, 0.63 - 0.22 * sway)
			nod = 26.0 * pump
			roll = -0.16 * rock
		"grunt":
			left = Vector3(-0.71, 1.62 + 0.65 * stomp, 0.36)
			right = Vector3(0.71, 1.62 + 0.65 * stomp, 0.36)
			tilt = -25.0 * rock
		"brute":
			left = Vector3(-0.36, 1.49, 0.51 + 0.39 * sway)
			right = Vector3(0.41, 1.69, 0.54 - 0.36 * sway)
			twist = 0.48 * sway
		"bunker":
			left = Vector3(-0.49 - 0.25 * rock, 0.93 + 0.31 * stomp, 0.72)
			right = Vector3(0.49 + 0.25 * rock, 0.93 + 0.31 * stomp, 0.72)
			hips.y += 0.17 * stomp
			nod = -20.0 * stomp
		"thorn":
			left = Vector3(-0.61 + 0.3 * sway, 1.81 + 0.63 * rock, 0.39)
			right = Vector3(0.61 - 0.3 * sway, 1.81 - 0.63 * rock, 0.39)
			tilt = 21.0 * pump
		"conductor":
			left = Vector3(-0.61, 1.97 + 0.39 * rock, 0.47)
			right = Vector3(0.55 + 0.48 * pump, 1.74 + 0.59 * stomp, 0.46)
			nod = 19.0 * stomp


func foot_target(side: int, foot: Vector3) -> Vector3:
	var lift := maxf(0.0, side * kick)
	lift *= lift
	var target := Vector3(side * (0.27 + 0.19 * lift), 0.121 + lift * reach * 0.78, lift * reach)
	return foot.lerp(target, weight)
