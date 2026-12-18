extends "res://scripts/gameplay/confrontation/accuser.gd"

const Blocking := preload("res://scripts/gameplay/night/blocking.gd")
const Duet := preload("res://scripts/gameplay/confrontation/duet.gd")
const START := Vector3(-1.52, 0, 2.62)
const BACK := Vector3(-1.07, 0, 0.5)

enum Feeling { TIRED, WARY, GRIEF, ANGER, DISBELIEF, CONFLICT, SHAME, DEFEAT }

# Brow tension, lifted inner brow, eyelid height and the gap between phrases.
const FACES := [
	Vector4(0.06, 0.29, 0.71, 0.0),
	Vector4(0.41, 0.09, 0.97, 0.0),
	Vector4(0.12, 1.0, 0.85, 0.175),
	Vector4(1.17, 0.0, 0.91, 0.0),
	Vector4(0.09, 0.33, 1.21, 0.234),
	Vector4(0.81, 0.77, 1.01, 0.088),
	Vector4(0.29, 1.13, 0.67, 0.077),
	Vector4(0.17, 0.79, 0.48, 0.03)
]
const BEATS := [
	[-5, 0.13, 0.68, Feeling.WARY], [-9, 0.36, 0.93, Feeling.GRIEF],
	[-11, 0, 0.41, Feeling.WARY], [-13, 0.44, 1, Feeling.TIRED],
	[1, 4.64, 5.2, Feeling.WARY], [1, 5.45, 5.88, Feeling.GRIEF],
	[2, 0, 0.44, Feeling.WARY], [2, 3, 3.87, Feeling.GRIEF],
	[3, 1.22, 2.06, Feeling.CONFLICT], [3, 4.65, 5.66, Feeling.GRIEF],
	[5, 5.32, 5.64, Feeling.DISBELIEF], [6, 3.59, 4.35, Feeling.CONFLICT],
	[7, 2.2, 2.56, Feeling.DISBELIEF], [8, 1.04, 1.78, Feeling.ANGER],
	[8, 3.62, 4.73, Feeling.CONFLICT], [9, 2.14, 2.72, Feeling.GRIEF],
	[9, 5.08, 5.78, Feeling.CONFLICT], [10, 2.09, 2.61, Feeling.ANGER],
	[10, 2.92, 3.49, Feeling.CONFLICT], [10, 4.8, 5.22, Feeling.ANGER],
	[11, 0, 0.94, Feeling.CONFLICT], [11, 4.38, 5.68, Feeling.SHAME],
	[12, 4.85, 5.32, Feeling.DEFEAT], [15, 0.03, 0.39, Feeling.SHAME],
	[17, 0.5, 0.78, Feeling.GRIEF], [19, 0.0, 0.42, Feeling.DEFEAT]
]


func _expression_track(c: Blocking, voice: float, glance: float) -> void:
	var face: Vector4 = FACES[Feeling.TIRED]
	var wary := 0.0
	var recoil := 0.0
	for beat: Array in BEATS:
		var w := c.after(beat[0], beat[1], beat[2])
		if w <= 0:
			break
		face = face.lerp(FACES[beat[3]], w)
		wary = lerpf(wary, float(beat[3] == Feeling.WARY), w)
		recoil = lerpf(recoil, float(beat[3] == Feeling.DISBELIEF), w)
	var catch := c.hold(4, 4.56, 4.76, 4.89, 5.03)
	face.w += 0.39 * c.accent(15, 0.13, 0.26, 0.36)
	face.y += 0.28 * c.accent(12, 3, 3.71, 4.88)
	var conflict := c.accent(10, 0.2, 0.71, 1.02) + c.accent(10, 1.15, 1.69, 2.0)
	face.x -= 0.31 * conflict
	var shut := c.hold(11, 3.01, 3.63, 4.34, 4.94) + c.hold(12, 5.38, 5.63, 5.79, 6)
	shut += 0.8 * c.accent(18, 0.64, 0.77, 0.97)
	express(face.x, face.y, lerpf(face.w, 1.05, voice) * (1 - catch), glance)
	_eyes.scale.y *= lerpf(face.z, 0.073, shut)
	_eyes.position.y = 0.199 + 0.008 * recoil - 0.005 * shut
	_brows[0].position.y += wary * 0.027 + recoil * 0.018
	_brows[1].position.y += recoil * 0.018
	_brows[0].rotation.z += wary * 0.29
	var quiver := c.accent(12, 4.57, 4.95, 5.35) + c.accent(16, 0, 0.18, 0.54)
	_mouth.position.y = 0.092 + catch * 0.006
	if not c.quiet:
		_mouth.position.y += quiver * 0.005 * sin(c.t * 31.0)


func _head_shake_no_small(c: Blocking, start: float, duration: float) -> float:
	var u := (c.x - start) / duration
	var weight := 0.47 if c.quiet else 1.0
	return weight * (-8 * smoothstep(0, 0.21, u) + 15 * smoothstep(0.21, 0.49, u)
		- 11 * smoothstep(0.49, 0.78, u) + 4 * smoothstep(0.78, 1, u))


func _head_shake_conflicted(c: Blocking, start: float, duration: float) -> float:
	var u := (c.x - start) / duration
	var weight := 0.48 if c.quiet else 1.0
	return weight * (-13 * smoothstep(0, 0.26, u) + 22 * smoothstep(0.28, 0.46, u)
		- 14 * smoothstep(0.46, 0.79, u) + 5 * smoothstep(0.84, 1.0, u))


func _denial(c: Blocking) -> float:
	match c.q:
		-13, 15:
			return _head_shake_no_small(c, 0.31, 0.42)
		2:
			return _head_shake_no_small(c, 5.11, 0.37)
		3:
			return 0.61 * _head_shake_no_small(c, 5.45, 0.39)
		4:
			return _head_shake_no_small(c, 0.05, 0.62) + _head_shake_no_small(c, 1.21, 0.65)
		6:
			return _head_shake_no_small(c, 0.79, 0.7)
		7:
			return _head_shake_conflicted(c, 5.14, 0.8)
		8:
			return _head_shake_conflicted(c, 0.18, 1.45) + _head_shake_conflicted(c, 5.04, 0.82)
		10:
			return (_head_shake_no_small(c, 0.33, 0.61) + _head_shake_no_small(c, 1.32, 0.62)
				+ _head_shake_conflicted(c, 3.15, 1.54))
		12:
			return 0.56 * _head_shake_no_small(c, 0.56, 0.68) + _head_shake_no_small(c, 4.18, 0.68)
	return 0.0


func _body_tension(c: Blocking) -> float:
	return (c.hold(4, 3, 3.74, 4.74, 5.37) + c.hold(8, 1.03, 1.86, 4.14, 4.8)
		+ c.hold(8, 4.83, 5.15, 5.69, 6) + c.hold(10, 2, 2.53, 3.08, 3.82)
		+ c.hold(12, 1.93, 2.31, 2.95, 3.57))


func _look_to_bakery(c: Blocking) -> float:
	return (c.after(-10, 0.27, 0.94) - c.after(-11, 0.01, 0.44)
		+ c.hold(0, 0.07, 0.4, 0.67, 0.88) + c.hold(4, 2.93, 3.52, 4.36, 4.92)
		+ c.hold(6, 2.59, 3.14, 3.88, 4.59) + c.hold(9, 3.34, 4.09, 4.56, 5.12)
		+ c.after(17, 0.23, 0.55) - c.after(19, 0, 0.47))


func _look_down_recover(c: Blocking) -> float:
	var lowered := c.after(-2, 0.8, 1) - c.after(-5, 0.12, 0.74)
	lowered += c.after(-13, 0.14, 0.66) - c.after(0, 0.04, 0.41)
	lowered += c.hold(2, 2.71, 3.75, 4.46, 5.14)
	lowered += c.after(3, 2.64, 3.59) - c.after(4, 2.73, 3.56)
	lowered += c.after(4, 4.35, 5.18) - c.after(5, 5.36, 5.8)
	lowered += c.hold(6, 3.27, 4.01, 4.27, 5.16) + c.hold(8, 2.93, 3.78, 4.32, 5.05)
	lowered += c.after(9, 4.59, 5.24) - c.after(10, 0.12, 0.69)
	lowered += c.hold(10, 2.58, 3.28, 3.51, 3.85) + c.hold(10, 3.93, 4.35, 4.65, 5.02)
	lowered += c.after(10, 5.67, 6) - c.after(14, 0.03, 0.21)
	lowered += c.after(14, 0.56, 0.7) - c.after(17, 0.24, 0.56)
	return lowered + c.after(19, 0, 0.37) - 0.58 * c.after(20, 0, 0.26)


func _fist_tremble(c: Blocking) -> float:
	if c.quiet:
		return 0.0
	return (c.accent(4, 4.88, 5.12, 5.29) + c.accent(8, 3.54, 3.78, 4.1)
		+ c.accent(10, 2.68, 2.96, 3.2) + c.accent(10, 3.82, 4.13, 4.39)
		+ c.accent(12, 2.37, 2.51, 2.75) + c.accent(12, 3.27, 3.6, 3.9)
		+ c.accent(14, 0.66, 0.7, 0.75) + c.accent(15, 0.57, 0.77, 0.97))


func _hands(c: Blocking, stride: float, tense: float) -> void:
	var look := c.after(-3, 0.02, 0.51) - c.after(-5, 0.2, 0.79)
	look += c.after(15, 0, 0.36) - c.after(17, 0.02, 0.41)
	var ask := c.hold(2, 1.96, 2.34, 2.88, 3.61)
	var question := c.hold(6, 1.89, 2.28, 2.73, 3.38)
	var ache := c.hold(4, 1.91, 2.41, 2.72, 3.21) + c.hold(10, 4.79, 5.14, 5.62, 5.97)
	var protest := c.hold(8, 1.72, 2.13, 2.78, 3.43)
	var grip := c.hold(10, 3.14, 3.8, 4.07, 4.61)
	var release := c.hold(12, 2.89, 3.66, 4.54, 5.41)
	var both := c.hold(12, 1.86, 2.32, 2.92, 3.4)
	var fist := (c.hold(4, 3.27, 4.12, 5.22, 5.81) + c.hold(8, 3.03, 3.49, 4.24, 4.75)
		+ c.hold(10, 2, 2.67, 4.23, 4.68))
	var ache_lift := c.accent(8, 3.96, 4.31, 4.77)
	var tremor := _fist_tremble(c)
	for i in 2:
		var s := 2 * i - 1
		var arm := _limbs[i]
		arm.sleeve.position = chest.transform * Vector3(s * 0.284, _height - 0.06, 0)
		arm.sleeve.position.y += 0.052 * tense
		var palm := Vector3(s * (0.332 - 0.025 * tense), 0.77, 0.115 - s * stride * 0.165)
		var study := look if i == 0 or c.q >= 15 else 0.0
		var close := both + (fist if i == 0 else ask)
		var offer := question + (ask + ache + release if i == 0 else 0.0)
		var stop := protest if i == 0 else 0.0
		palm = palm.lerp(Vector3(s * 0.31, 0.924, 0.243), close)
		palm = palm.lerp(Vector3(s * 0.339, 1.103, 0.456), offer)
		palm += Vector3(-0.092, 0.187, -0.084) * ache if i == 0 else Vector3.ZERO
		palm = palm.lerp(Vector3(s * 0.181, 1.216, 0.429), study)
		palm = palm.lerp(Vector3(s * 0.311, 1.291, 0.486), stop)
		var coat := grip + ache_lift if i == 0 else 0.0
		palm = palm.lerp(Vector3(s * 0.154, 1.304, 0.288), coat)
		var shake := tremor * (1.0 if i == 0 or both > 0 else 0.27)
		palm += Vector3(sin(c.t * 36.7), cos(c.t * 43.8), 0.43 * sin(c.t * 34)) * 0.014 * shake
		var fingers := 0.23 + 1.84 * close - 0.17 * (offer + stop)
		fingers += shake * sin(c.t * 32.67) * 0.16
		var up := offer + study
		var lift := -1.42 + 1.42 * up + 2.63 * stop + 1.87 * coat + 0.51 * close
		var roll := -0.08 - 1.39 * up + 1.46 * stop - 0.56 * close
		Duet.reach(self, i, to_global(palm), fingers, roll, lift, -s * (coat * 1.47 + 0.28 * study))


func _route(c: Blocking) -> Blocking.Walk:
	var path := Blocking.Walk.new(START)
	path.travel(Blocking.LANTERN, c.x if c.q == -2 else c.after(-2, 0, 1), 8, 0.086)
	path.travel(BACK, c.after(17, 0.51, 0.82), 2, 0.069)
	var walk := c.x if c.q == 20 else c.after(20, 0, 1)
	path.travel(Vector3(0, 0, -8.91), minf(1, walk / 0.84), 20, 0.106)
	path.travel(Vector3(-2.1, 0, -9.05), maxf(0, (walk - 0.84) / 0.16), 4, 0.106)
	return path


func _feet(path: Blocking.Walk) -> void:
	for i in 2:
		var side := i * 2 - 1
		var limb := _limbs[i]
		var hip := chest.position + Vector3(side * 0.114, 0, 0)
		limb.shoe.position += basis.inverse() * path.feet[i]
		limb.shoe.rotation.x = -0.14 * maxf(0, side * path.swing)
		_bend(limb.thigh, limb.shin, hip, limb.shoe.position, Vector3(side * 0.18, 0, 1), 0.389)


func play(c: Blocking, voice: float, target: Vector3) -> void:
	visible = c.q < 21
	var path := _route(c)
	var weary := _look_down_recover(c)
	var lantern := _look_to_bakery(c)
	var tense := _body_tension(c)
	var denial := _denial(c)
	var turn_away := c.after(0, 0.69, 0.99) - c.after(1, 4.92, 5.58)
	var recoil := c.accent(1, 5.12, 5.33, 5.77) + c.hold(5, 5.41, 5.68, 5.89, 6)
	recoil += c.accent(6, 0, 0.24, 0.84) + c.hold(7, 2.28, 2.69, 3.91, 4.66)
	recoil += c.hold(8, 0, 0.52, 1.19, 2.13)
	var shame := c.after(11, 3.24, 4.36) - c.after(14, 0.07, 0.18)
	var buckle := c.after(12, 3.17, 4.32) - c.after(14, 0.1, 0.38)
	var struggle := c.accent(10, 3.08, 3.41, 3.85) + c.accent(10, 3.9, 4.18, 4.72)
	var nod := c.accent(10, 0.05, 0.24, 0.41) + c.accent(10, 1.09, 1.26, 1.48)
	nod += 0.69 * c.accent(12, 0.12, 0.53, 1.14)
	var yaw := -90.0 - 108.0 * c.after(-1, 0.38, 1.0)
	yaw -= 53 * c.after(-3, 0.08, 0.65) + 61 * c.after(-4, 0.42, 0.89)
	yaw += 18 * c.after(-8, 0.04, 0.6) - 18 * c.after(-13, 0, 0.74)
	yaw += 73 * turn_away - 14 * c.hold(2, 1.28, 2.63, 4.17, 5.75)
	yaw -= 37 * lantern + 13 * shame + 20 * c.after(14, 0.55, 0.8)
	yaw -= 32 * c.after(17, 0.27, 0.67) + 42 * c.after(19, 0, 0.49) + 146 * c.after(19, 0.41, 1.0)
	yaw += 90 * c.after(20, 0.81, 0.89)
	yaw += 29.0 * c.hold(14, 0.08, 0.29, 0.51, 0.73)
	var face := 0.66 * c.after(-4, 0.2, 0.87) + 0.34 * c.after(-8, 0, 0.52) - c.after(14, 0.5, 0.74)
	face *= (1.0 - turn_away) * (1.0 - weary)
	var to_bear := target - path.center
	var to_window := Blocking.WARM - path.center
	var bearing := rad_to_deg(atan2(to_bear.x, to_bear.z))
	var tilt := rad_to_deg(atan2(to_bear.y - 1.63, Vector2(to_bear.x, to_bear.z).length()))
	var turn := clampf(wrapf(bearing - yaw, -180, 180), -35, 35) * face
	var away := c.hold(6, 0, 0.4, 5.6, 6) + c.hold(8, 0, 0.4, 5.6, 6) + c.hold(10, 0, 0.4, 5.6, 6)
	turn -= 5.0 * away * face
	var glance := face - 0.61 * weary
	turn += 16 * turn_away - 13 * weary + denial
	turn += 9.0 * c.accent(2, 5.27, 5.76, 6) - 9 * c.accent(11, 2, 3.47, 4.93)
	var light_yaw := rad_to_deg(atan2(to_window.x, to_window.z))
	turn = lerpf(turn, clampf(wrapf(light_yaw - yaw, -180, 180), -47, 47), lantern)
	var breath := 0.0 if c.quiet else sin(c.t * 2.17) + 0.35 * sin(c.t * 3.97)
	var lean := 6.8 - 6.0 * face + 5.1 * buckle - 8.7 * recoil + 2.1 * struggle
	lean += 0.89 * breath * (1.0 - buckle) - 2.1 * tense
	var pitch := 5.0 - face * (tilt + 5.0) + 16.8 * weary + 10 * nod + 0.37 * absf(denial)
	pitch += 4.0 * buckle - 5.6 * recoil - 4 * c.accent(4, 4.61, 4.81, 5)
	pitch += 7.0 * (c.after(15, 0, 0.35) - c.after(17, 0, 0.43))
	pitch = lerpf(pitch, -3.1, lantern)
	pose(path.center, yaw, 0, lean, turn, pitch - lean, Vector3.ZERO, 0, Vector2.ZERO, c.t)
	head.rotation.z += deg_to_rad(4.2 * weary + 3.2 * recoil)
	chest.rotation.z = deg_to_rad(-2.7 * struggle + 1.6 * path.swing)
	if not c.quiet:
		chest.rotation.z += 0.013 * struggle * sin(c.t * 29.37)
	_expression_track(c, voice, lerpf(glance, -1, lantern))
	_feet(path)
	var stride := (path.feet[1] - path.feet[0]).dot(basis.z)
	_hands(c, clampf(1.87 * stride, -1, 1), tense)
