extends RefCounted

const Theatre := preload("res://scripts/gameplay/ruth/theatre.gd")
const Audience := preload("res://scripts/gameplay/ruth/audience.gd")


static func frame(shop: Theatre, q: float, audience: Audience, time: float, beat: float) -> void:
	var p := 0.5 if GamePrefs.reduced_motion else smoothstep(0, 1, q - floorf(q))
	if q < 0:
		_opening(shop, q, p)
	elif q < 21:
		_solo(shop, q, p)
	elif q < 31:
		_company(shop, q, p)
	else:
		_applause(shop, q, p, audience)
	if not GamePrefs.reduced_motion and q > 21 and q < 37:
		_handheld(shop.camera, q, time, beat)


static func _handheld(camera: Camera3D, q: float, t: float, beat: float) -> void:
	# Rebuild the operator's step and shoulder drift from the song clock on every seek.
	var drive := 0.57 * smoothstep(21, 23, q) + 0.43 * smoothstep(24, 26, q)
	drive -= smoothstep(30.64, 31.91, q)
	drive += 0.63 * (smoothstep(34.5, 35.5, q) - smoothstep(36.13, 36.98, q))
	var sway := sin(2.24 * t) + 0.34 * sin(4.81 * t + 0.5) + 0.09 * sin(16.3 * t)
	var step := sin(TAU * beat - 0.6) + 0.29 * sin(13.45 * t) + 0.13 * sin(23.7 * t)
	var rise := 0.031 * step + 0.034 * sin(3.33 * t + 1.0)
	var push := 0.135 * cos(1.32 * t) + 0.032 * sin(PI * beat)
	camera.position += camera.basis * Vector3(0.078 * sway, rise, push) * drive
	var roll := 0.017 * sin(2.57 * t - 0.3) + 0.005 * sin(6.27 * t) + 0.0016 * sin(19.1 * t)
	var pitch := 0.005 * sin(4.43 * t) + 0.002 * step
	var pan := 0.006 * sin(2.24 * t - 0.61) + 0.0024 * sin(9.36 * t)
	camera.basis *= Basis.from_euler(Vector3(pitch, pan, roll) * drive)


static func _opening(s: Theatre, q: float, p: float) -> void:
	if q < -4.57:
		s.aim(Vector3(0.17, 3.24, 7.28 - p * 0.51), Vector3(0, 1.38, 0.78), 46)
	elif q < -4.35:
		s.aim(s.CLOCK + Vector3(0.42, -0.35, 1.66), s.CLOCK, 29)
	elif q < -4.18:
		s.aim(Vector3(-2.64, 1.52, -0.19), Vector3(-1.12, 1.12, -1.09), 34)
	elif q < -4:
		s.aim(Vector3(0.17, 1.61, 1.95), Vector3(-0.63, 1.47, 0.12), 46)
	elif q < -3.39:
		s.aim(Vector3(-2.89, 1.71, 2.43), Vector3(-1.27, 1.49, -0.26), 37)
	elif q < -3:
		s.aim(Vector3(-0.64, 2.19, 4.78), Vector3(-0.42, 1.27, 0.36), 41)
	elif q < -2.68:
		s.aim(Vector3(-1.02, 1.55, 1.99), Vector3(-1.58, 1.51, 0), 32)
	elif q < -2.54:
		s.aim(Vector3(-0.03, 1.61, 1.67), Vector3(0.48, 1.44, 0.12), 40)
	elif q < -2.42:
		s.aim(Vector3(-2.49, 1.55, -1.36), Vector3(-1.16, 1.08, -2.18), 35)
	elif q < -2.31:
		s.aim(s.CLOCK + Vector3(0.24, -0.14, 1.44), s.CLOCK, 28)
	elif q < -2.15:
		s.aim(Vector3(-1.24, 1.54, 1.61), Vector3(-1.63, 1.49, 0), 31)
	elif q < -2:
		s.aim(Vector3(-0.45, 1.97, 3.39), Vector3(-0.49, 1.42, 0), 36)
	elif q < -1.79:
		s.aim(Vector3(-3.31, 1.93, 2.69), Vector3(-1.25, 1.48, -0.08), 34)
	elif q < -1.67:
		s.aim(Vector3(-1.97, 1.96, 1.56), Vector3(-1.57, 1.02, 0.46), 32)
	elif q < -1:
		s.aim(Vector3(0, 3.42, 6.21), Vector3(-1.64, 1.26, 0.22), 45)
	else:
		s.aim(Vector3(0.47, 1.65, 6.31 - 1.13 * p), Vector3(0, 1.32, 1.86), 36 - 4 * p)


static func _solo(s: Theatre, q: float, p: float) -> void:
	match floori(q):
		0: s.aim(Vector3(0.47, 1.65, 5.18 - 0.39 * p), Vector3(0, 1.32, 1.86), 32)
		1: s.aim(Vector3(-0.58 + 0.58 * p, 2.27, 6.95), Vector3(-0.05, 1.09, 0.22), 42 - 3 * p)
		2:
			if q < 2.4:
				s.aim(Vector3(0.54, 1.76, 1.69), Vector3(1.49, 1.49, 0.12), 31)
			else:
				s.aim(Vector3(-0.73, 1.56, 4.36), Vector3(-0.02, 1.45, 1.97), 31)
		3: s.aim(Vector3(0.25 + 0.57 * p, 1.57, 4.12), Vector3(0.03, 1.49, 1.98), 32)
		4: s.aim(Vector3(0.96, 2.04, 3.26), Vector3(-0.54, 1.61, 0.31), 39)
		5:
			if q < 5.53:
				s.aim(Vector3(-4.34, 2.06, 2.51), Vector3(-0.48, 1.45, 0.72), 42)
			else:
				s.aim(Vector3(-2.38, 1.85, 2.31), Vector3(-0.64, 1.93, -0.08), 42)
		6: s.aim(Vector3(0.21, 1.84, 5.21), Vector3(1.24, 1.59, 0.37), 48)
		7: s.aim(Vector3(1.74, 1.57, 4.29), Vector3(-0.87 - 0.67 * p, 1.25, 0.12), 40)
		8:
			if q < 8.34:
				s.aim(Vector3(1.04, 1.53, 4.58), Vector3(3.72, 0.96, 2.09), 48)
			else:
				s.aim(Vector3(1.15, 0.74, 3.52), Vector3(2.41, 0.21, 2.12), 39)
		9:
			if q < 9.51:
				s.aim(Vector3(-1.39, 1.56, 1.65), Vector3(-0.67, 0.93, 0.54), 32)
			else:
				s.aim(Vector3(0.23, 1.97, 2.08), Vector3(-0.66, 2.09, 0.13), 44)
		10: s.aim(Vector3(-0.35, 1.69, 4.43), Vector3(0.87, 1.45, 1.93), 30)
		11: s.aim(Vector3(-0.03, 1.61, 1.67), Vector3(0.48, 1.44, 0.12), 40)
		12: s.aim(Vector3(-1.54, 1.91, 2.54), Vector3(-0.54, 1.77, -0.18), 49)
		13:
			if q < 13.33:
				s.aim(Vector3(-0.26, 1.31, 1.79), Vector3(-0.21, 0.95, 0.74), 26)
			else:
				s.aim(Vector3(0.04, 1.57, 3.02), Vector3(-0.09, 1.79, 0), 48)
		14: s.aim(Vector3(0.93, 1.57, 4.23 - p * 0.27), Vector3(0.9, 1.47, 1.93), 32)
		15: s.aim(Vector3(-1.35, 1.5, 3.25), Vector3(-0.27, 1.67, 0), 44)
		16:
			if q < 16.58:
				s.aim(Vector3(-2.3, 1.78, 0.83), Vector3(0.99, 1.27, 2.25), 42)
			else:
				s.aim(Vector3(-1.26, 1.33, 4.56), Vector3(0.16, 0.98, 0.45), 42)
		17: s.aim(Vector3(-1.57, 2.13, 4.37), Vector3(-0.57, 1.35, -0.1), 42)
		18: s.aim(Vector3(-3.47, 1.69, 1.59), Vector3(-0.29, 1.92, 0.56), 49)
		19: s.aim(Vector3(-2.45 + p * 0.52, 1.52, 2.56), Vector3(-2.39, 1.26, -0.13), 43)
		20: s.aim(Vector3(-0.57 + 0.53 * p, 1.33, 4.12 + 2.13 * p), Vector3(0.07, 1.29, 1.14), 33 + 8 * p)


static func _company(s: Theatre, q: float, p: float) -> void:
	match floori(q):
		21: s.aim(Vector3(0, 2.1, 7.14), Vector3(-0.17, 1.15, 0.08), 43)
		22: s.aim(Vector3(-1.49 + p * 1.36, 1.62, 6.64), Vector3(-0.1, 1.08, 0.09), 43)
		23: s.aim(Vector3(0, 2.23, 5.97), Vector3(-0.45 + p * 0.72, 1.32, 0.38), 44)
		24: s.aim(Vector3(-1.17 + 2.35 * p, 1.71, 6.73), Vector3(0, 1.19, 0.32), 45)
		25: s.aim(Vector3(0.14, 2.46 + p * 0.85, 6.64 + p * 0.55), Vector3(-0.08, 1.13, 0.34), 46)
		26: s.aim(Vector3(0, 0.84, 6.65), Vector3(-0.18, 1.31, 0), 45)
		27: s.aim(Vector3(0.19, 3.79, 7.21), Vector3(0, 1.08, 0.79), 47)
		28: s.aim(Vector3(0.94 - p * 1.67, 1.62, 6.37), Vector3(-0.08, 1.19, 0.17), 44)
		29: s.aim(Vector3(-0.94 + p * 1.14, 2.34 - p, 6.77), Vector3(0, 1.25, 0.35), 46)
		30: s.aim(Vector3(0, 1.05, 6.3), Vector3(0, 1.30, 0.18), 41)


static func _applause(s: Theatre, q: float, p: float, crowd: Audience) -> void:
	if q < 32:
		s.aim(Vector3(-0.11, 3.45, 7.19), Vector3(0, 1.12, 0.77), 49)
	elif q < 32.47:
		s.aim(Vector3(0.41, 1.78, 3.82), Vector3(0.24, 1.43, 1.07), 35)
	elif q < 33:
		s.aim(Vector3(0.62, 1.73, 4.79), Vector3(0.63 - p * 0.68, 1.68, 0.35), 43)
	elif q < 33.39:
		s.aim(Vector3(-0.52, 1.95, 4.09), Vector3(-0.41, 1.97, 0.45), 40)
	elif q < 34:
		s.aim(Vector3(-0.37, 1.62, 4.93), Vector3(-0.18, 1.72, 1.34), 42)
	elif q < 35:
		s.aim(Vector3(-0.57, 4.32, 5.71), Vector3(-0.14, 1.02, 1.13), 43)
	elif q < 35.37:
		s.aim(Vector3(-0.75, 1.95, 7.01), Vector3(0, 1.71, 1.12), 46)
	elif q < 37.21:
		var advance := 0.5 if GamePrefs.reduced_motion else smoothstep(35.37, 36.47, q)
		s.aim(Vector3(1.53 - 1.77 * advance, 1.25, 6.71), Vector3(-0.03, 1.94, 1.42), 42 - 3 * advance)
	elif q < 38:
		s.aim(Vector3(-1.63, 2.19, 6.83), Vector3(-0.03, 1.75, 1.35), 43)
	elif q < 38.09:
		s.aim(Vector3(0.19, 1.97, 4.04), Vector3(0.08, 1.79, 0.41), 42)
	elif q < 38.18:
		s.aim(Vector3(1.98, 1.76, 1.92), Vector3(2.33, 1.52, -0.02), 33)
	elif q < 38.64:
		var customer := crowd.residents[1]
		s.aim(Vector3(0.13, 1.94, -0.07), customer.position + Vector3(0, 1.54, 0), 32)
	elif q < 39:
		s.aim(Vector3(-1.31, 1.79, 2.88), Vector3(-0.52, 1.93, 0), 38)
	else:
		s.aim(Vector3(-1.59, 1.96, 3.94), Vector3(0.01, 1.45, 0.64), 43 + 3 * p)
