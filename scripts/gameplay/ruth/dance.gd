extends RefCounted

const Worker := preload("res://scripts/gameplay/bakery/worker.gd")

# Stage left to right at the first entrance: Nora, Tomas, Slenderman, Ruth, Eli, June, Ben.
const TRAYS := [Vector3(-3.27, 0, -0.33), Vector3(-1.43, 0, -0.28), Vector3(-0.57, 0, 0.46),
	Vector3(0, 0, 1.79), Vector3(0.21, 0, -0.86), Vector3(1.34, 0, -0.28), Vector3(3.27, 0, -0.33)]
const WELCOME := [Vector3(-3.38, 0, -1.29), Vector3(-2.0, 0, 1.35), Vector3(-0.55, 0, 0.22),
	Vector3(0.04, 0, 1.72), Vector3(0.17, 0, -1.18), Vector3(2.0, 0, 1.35), Vector3(3.38, 0, -1.29)]
const CROSS := [Vector3(-2.17, 0, -1.44), Vector3(-2.09, 0, -0.21), Vector3(-0.83, 0, 0.54),
	Vector3(0, 0, 1.36), Vector3(0.44, 0, -0.72), Vector3(2.09, 0, -0.21), Vector3(2.17, 0, -1.44)]
const CHEVRON := [Vector3(-2.02, 0, 0.12), Vector3(-3.34, 0, -0.56), Vector3(-0.67, 0, 0.72),
	Vector3(0, 0, 1.83), Vector3(0.67, 0, 0.72), Vector3(3.34, 0, -0.56), Vector3(2.02, 0, 0.12)]
const BELLS := [Vector3(-1.96, 0, 1.40), Vector3(-3.2, 0, -0.49), Vector3(-0.74, 0, -1.06),
	Vector3(0, 0, 1.13), Vector3(0.74, 0, -1.06), Vector3(3.2, 0, -0.49), Vector3(1.96, 0, 1.40)]
const LINE := [Vector3(-2.10, 0, -0.54), Vector3(-3.46, 0, -0.54), Vector3(-0.78, 0, -0.54),
	Vector3(0, 0, 1.26), Vector3(0.55, 0, -0.54), Vector3(3.46, 0, -0.54), Vector3(2.03, 0, -0.54)]


static func mark(slot: int, beat: float, start: Vector3, end: Vector3) -> Vector3:
	var pair := absi(slot - 3)
	var delay := pair * 0.32
	var at: Vector3 = start.lerp(WELCOME[slot], smoothstep(260.5 + delay, 262.20 + delay, beat))
	# Each outside pair passes behind the other two bakers, clear of the split bench.
	at = at.lerp(CROSS[slot], smoothstep(276.3, 278.0, beat))
	var cross_delay := 1.18 if pair == 3 else 0.0
	at = at.lerp(CHEVRON[slot], smoothstep(278.0 + cross_delay, 279.92 + cross_delay, beat))
	var bells_delay := 1.41 if pair == 0 else (0.72 if pair == 1 else 0.0)
	at = at.lerp(BELLS[slot], smoothstep(287.50, 289.30, beat - bells_delay))
	at = at.lerp(LINE[slot], smoothstep(293.0 + delay, 294.75 + delay, beat))
	at = at.lerp(CROSS[slot], smoothstep(300.35, 302.11, beat - (1.32 if pair == 2 else 0.0)))
	at = at.lerp(WELCOME[slot], smoothstep(303.47, 305.12, beat))
	var settle := 0.0 if pair == 2 else 1.14
	return at.lerp(end, smoothstep(308.71 + settle, 310.65 + settle, beat))


static func feet(a: Worker, stride: float, run: float, kick: float, sway: float, back: float) -> void:
	var hip := a.chest.position
	var dip := 0.072 * absf(sway) + 0.068 * run
	hip.y -= dip
	a.chest.position = hip
	if a._skirt:
		a._skirt.position.y -= dip
	for i in 2:
		var leg := a._limbs[i]
		var side := i * 2 - 1
		var toe := leg.shoe.position
		var up := maxf(0, side * cos(stride))
		var flick := maxf(0, kick * side)
		toe.z += side * sin(stride) * run * (0.113 - 0.76 * back) + flick * 0.36
		toe.y += up * run * 0.19 + flick * 0.24
		toe.x += side * (flick * 0.09 + 0.12 * maxf(0, sway * side))
		leg.shoe.position = toe
		a._bend(leg.thigh, leg.shin, hip + Vector3(side * 0.114, 0, 0), toe,
			Vector3(side * 0.18, 0, 1), 0.614 if a.tall else 0.389)
