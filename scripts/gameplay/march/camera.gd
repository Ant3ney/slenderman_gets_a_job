extends Camera3D

const Direction := preload("res://scripts/gameplay/march/direction.gd")
const Dialogue := preload("res://scripts/gameplay/march/dialogue.gd")
const Sheet := preload("res://scripts/gameplay/march/military_vocal_map.gd")
const Lens := preload("res://scripts/gameplay/passage/lens.gd")

# Screenplay F1 through F10. Calls lead into wider responses on the same axis.
const SHOTS := [
	1, 2, 3, 2, 4, 3, 5, 3, 6, 2, 4, 3, 7,
	1, 4, 2, 5, 3, 8, 2, 9, 5, 3, 4, 9, 7,
	3, 2, 10, 10, 5, 4, 2, 3, 8, 2, 6, 3, 7,
	1, 3, 2, 8, 2, 3, 2, 3, 6, 2, 3, 4, 7,
]

# Camera height, distance ahead of the officer, aim height, vertical angle.
const FRONT := Vector4(1.52, 5.21, 1.19, 38)
const COMPANY := Vector4(1.67, 7.12, 0.83, 43)
const PORTRAIT := Vector4(1.86, 3.24, 1.91, 29)
const REVEAL := Vector4(3.69, 8.84, 0.83, 46)
const FLAG := Vector4(1.18, 7.69, 1.31, 42)
const LEDGE := Vector4(1.06, 9.58, 2.21, 48)
const INTRUDER := Vector4(1.47, 6.03, 1.14, 42)
const LOW := Vector4(0.53, 7.36, 0.37, 38)
const SIDE := Vector4(1.7, 7.25, 0.95, 41)


func _ready() -> void:
	near = 0.055
	far = 85.0


func _call(shot: int, q: int) -> Vector4:
	match shot:
		2: return PORTRAIT
		3: return COMPANY if q in [3, 6, 18, 27, 41, 50] else FRONT
		4: return LOW
		5: return Vector4(1.54, 4.77, 1.44, 36)
		6: return FLAG
		7: return PORTRAIT if q == 52 else Vector4(1.79, 5.17, 1.51, 32)
		8: return SIDE
		9: return LEDGE
		10: return INTRUDER
	return FRONT


func _reply(shot: int, q: int) -> Vector4:
	match shot:
		2: return COMPANY if q in [2, 4, 16, 20, 28, 36] else FRONT
		3: return Vector4(3.15 if q in [3, 18, 27, 41, 50] else 2.04, 8.13, 0.78, 43)
		4: return Vector4(0.91, 7.39, 0.54, 39)
		6: return FLAG
		7: return REVEAL
		8: return SIDE
		9: return LEDGE
		10: return INTRUDER
	return COMPANY


func _offset(shot: int, q: int) -> Vector2:
	match shot:
		5: return Vector2(0.15, 0)
		6: return Vector2(0.43, 0.17) if q == 48 else Vector2(-0.43, -0.17)
		8: return Vector2(0.45, 0.36)
		10: return Vector2(-0.32, -0.34)
	return Vector2.ZERO


func frame(c: Direction) -> void:
	if c.dialogue >= 0:
		_spoken(c)
		return
	var q := c.exchange
	var shot: int = SHOTS[q - 1]
	var line := (q - 1) * 2
	var t := c.time
	var elapsed: float = t - Sheet.TIMES[line]
	var answer: float = t - Sheet.TIMES[line + 1]
	var view := _call(shot, q)
	var offset := _offset(shot, q)
	var roll := 0.0
	if c.reduced_motion:
		if answer >= 0.0:
			view = _reply(shot, q)
	else:
		if q == 1 and elapsed < 0.0:
			view = COMPANY.lerp(FRONT, smoothstep(0.8, Sheet.TIMES[0], t))
		elif q > 1:
			var last: int = SHOTS[q - 2]
			var blend := smoothstep(0, 0.64 if shot == 2 or last == 7 else 0.42, elapsed)
			view = _reply(last, q - 1).lerp(view, blend)
			offset = _offset(last, q - 1).lerp(offset, blend)
		if shot == 4:
			view.z += 0.22 * smoothstep(0.49, 1.18, elapsed)
		elif shot == 5:
			var punch := smoothstep(0.41, 0.59, elapsed) - smoothstep(0.59, 1.0, elapsed)
			view.w -= 5.4 * punch
			roll = punch * 0.48
		elif shot == 2:
			view.y -= 0.18 * smoothstep(0.55, 1.6, elapsed)
		var widen := smoothstep(0, 0.41 if shot == 7 else 0.57, answer)
		view = view.lerp(_reply(shot, q), widen)
		if q == 52 and t >= Sheet.END:
			view = view.lerp(COMPANY, smoothstep(Sheet.END, Sheet.DURATION, t))
		var sway := 1.0 - smoothstep(Sheet.END, Sheet.DURATION, t)
		offset.x += sway * (0.023 * sin(t * 2.71) + 0.012 * sin(t * 3.83))
		view.x += sway * (0.026 * cos(c.beat * TAU) + 0.012 * cos(t * 2.1))
		roll += 0.29 * sway * sin(2.56 * t)
	_aim(c.z, view, offset, roll)


func _aim(z: float, view: Vector4, offset := Vector2.ZERO, roll := 0.0) -> void:
	Lens.aim(self, Vector3(offset.x, view.x, z + view.y), Vector3(offset.y, view.z, z),
		view.w, deg_to_rad(roll))


func _spoken(c: Direction) -> void:
	var q := c.dialogue
	var p := 0.5 if c.reduced_motion else c.phase
	if q == 0:
		var rise := smoothstep(0.23, 0.94, p)
		Lens.aim(self, Vector3(-1.83 + 1.45 * rise, 0.65 + rise * 0.78, 6.4 - rise * 2.0),
			Vector3(lerpf(-1.13, 0.0, rise), 0.88 + 0.4 * rise, -1.92), 36)
	elif q <= 10:
		if q == 8:
			_aim(c.z, PORTRAIT)
		else:
			var x := -0.52 if q in [1, 3, 5, 7, 9] else -0.12
			_aim(c.z, Vector4(0.95, 5.2 - 0.25 * p, 1.46 + 0.08 * p, 32), Vector2(-0.15, x))
	elif q < Dialogue.RETURN:
		_aim(c.z, FRONT if q == 11 else COMPANY)
	elif q == Dialogue.RETURN:
		_aim(c.z, COMPANY.lerp(Vector4(1.67, 8.4, 1.48, 43), smoothstep(0, 1, p)))
	elif q <= 15:
		_aim(c.z, Vector4(1.59, 5.31, 1.53, 33), Vector2(-0.44, -0.31))
	elif q <= 21:
		_aim(c.z, Vector4(1.45, 5.12, 1.46, 35), Vector2(0.77, 0.29))
	elif q == 22:
		_aim(c.z, FRONT)
	else:
		var base := c.z - 14.0 * c.phase
		var slide := 1.0 if c.reduced_motion else smoothstep(0, 0.31, p)
		var eye := Vector3(5.76 * slide, 1.52 + 0.41 * slide, base + 5.21)
		var target := Vector3(0, 1.19 + 0.23 * slide, base - 3.9 * slide)
		Lens.aim(self, eye, target, 38.0 + 11.0 * slide)
