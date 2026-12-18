extends "res://scripts/gameplay/tribunal/dance.gd"

const Actor := preload("res://scripts/gameplay/tribunal/performer.gd")

var beat: float
var bar: float
var sway: float
var sweep: float
var accent: float
var pulse: float
var energy: float
var stride: float
var shuffle: float
var swivel: float
var stance: float
var yaw: float
var lean: float
var look: float
var left_wrist: Vector3
var right_wrist: Vector3
var _pitch := Vector2.ZERO
var _turn := Vector2.ZERO


func step(count: float, strength: float, reduced: bool, distance := 0.25) -> void:
	weight = 1.0
	beat = count
	bar = beat / 3.0
	energy = strength * (0.55 if reduced else 1.0)
	stride = distance
	sway = sin(PI * bar)
	sweep = cos(PI * bar)
	accent = cos(TAU * bar)
	pulse = sin(TAU * beat)
	kick = 0.0
	shuffle = 0.0
	swivel = 0.0
	stance = 0.261
	jump = 0.0
	bend = 0.0
	yaw = 0.0
	lean = 4.0
	look = 0.0
	nod = 0.0
	tilt = 0.0
	hips = Vector3(-0.064 * sweep, -0.066 - 0.039 * pulse, 0) * energy
	roll = 0.057 * sweep * energy
	twist = 0.173 * sway * energy
	left = Vector3(-0.58, 0.94, 0.17)
	right = Vector3(0.58, 0.94, 0.17)
	left_wrist = Vector3(-0.17, 0, -0.15)
	right_wrist = Vector3(-0.17, 0, 0.15)


# The tribunal rig calls this for each ankle before solving its two leg bones.
# The heel stays down for just over a beat. The long step peaks on count one.
func foot_target(side: int, _foot: Vector3) -> Vector3:
	var index := 0 if side < 0 else 1
	var phase := fposmod(beat - 0.4 + index, 2.0)
	var swing := smoothstep(1.2, 2.0, phase)
	var lift := sin(PI * clampf((phase - 1.2) / 0.8, 0, 1))
	var plant := 1.0 - 2.0 * minf(1, phase / 1.2) + 2.0 * swing
	var high := kick * smoothstep(-0.21, 0.91, accent)
	var tap := lift * energy
	var pitch := -0.38 * high + 0.23 * (1.0 - high)
	_pitch[index] = tap * pitch
	_turn[index] = side * (0.16 + swivel * 0.46 * sway * energy) + shuffle * 0.43 * sweep * energy
	var x := side * (stance + tap * 0.12 * high) + tap * shuffle * 0.21 * sway
	var y := 0.126 + tap * (0.145 + 0.465 * high)
	var z := plant * stride * 0.6 + tap * (0.639 * high + 0.15 * shuffle)
	return Vector3(x, y, z)


func pose(actor: Actor, at: Vector3, mouth: float, blaze := false) -> void:
	actor.pose(at, yaw, lean, look, 0, 0, mouth, left, right, 0, Vector2.ZERO, 0.0, true, blaze)
	for i in 2:
		actor.legs[i].end.rotation = Vector3(_pitch[i], _turn[i], 0)
	actor.arms[0].end.rotation = left_wrist
	actor.arms[1].end.rotation = right_wrist


func open(amount: float, high: float, width: float) -> void:
	left = left.lerp(Vector3(-width, high, 0.41), amount)
	right = right.lerp(Vector3(width, high, 0.41), amount)
	left_wrist = left_wrist.lerp(Vector3(-1.15, -0.12, -1.68), amount)
	right_wrist = right_wrist.lerp(Vector3(-1.15, 0.12, 1.68), amount)
