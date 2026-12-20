extends "res://scripts/gameplay/courtroom/neighbors.gd"

const Theatre := preload("res://scripts/gameplay/ruth/theatre.gd")
const Company := preload("res://scripts/gameplay/ruth/company.gd")
const QUEUE := [
	Vector3(-2.40, 0, 3.14), Vector3(2.67, 0, 3.48), Vector3(-2.95, 0, 3.97),
	Vector3(3.42, 0, 3.65), Vector3(-2.59, 0, 4.79), Vector3(3.11, 0, 4.52),
	Vector3(-3.29, 0, 5.44), Vector3(3.98, 0, 4.61), Vector3(-4.12, 0, 5.97), Vector3(4.41, 0, 5.47)
]
const SEATS := [
	Vector3(-2.33, 0, 2.93), Vector3(2.42, 0, 2.85), Vector3(-3.01, 0, 2.35),
	Vector3(3.08, 0, 2.18), Vector3(-3.15, 0, 3.26), Vector3(3.39, 0, 3.44),
	Vector3(-2.82, 0, 4.37), Vector3(3.19, 0, 4.49), Vector3(-4.14, 0, 3.91), Vector3(4.18, 0, 4.06)
]
const GRIPS := [Vector3(-0.71, 0, 0.36), Vector3(0.71, 0, 0.36),
	Vector3(-0.44, 0, -0.57), Vector3(0.44, 0, -0.57)]
var support := Transform3D.IDENTITY
var lift := 0.0
var contact := 0.0
var handclasp := Vector3.ZERO


func _init() -> void:
	super()
	for officer in officers:
		officer.hide()
	for i in 2:
		var resident := Worker.new("customer" if i == 0 else "resident")
		_clothes(resident, Color("#9e6440") if i == 0 else Color("#39456a"), 4 - i)
		add_child(resident)
		residents.append(resident)
	for i in 4:
		residents[i].scale = Vector3.ONE * (1.07 - 0.02 * i)


func play(shop: Theatre, q: float, t: float, beat: float, voice: float) -> void:
	var motion := 0.23 if GamePrefs.reduced_motion else 1.0
	var slender := shop.actor("slender")
	var shake := smoothstep(33.36, 33.53, q) - smoothstep(33.73, 33.86, q)
	var pat := smoothstep(33.61, 33.77, q) - smoothstep(33.94, 34.08, q)
	var clear := smoothstep(37.76, 38.24, q)
	lift = smoothstep(35, 35.205, q) - smoothstep(37.23, 37.79, q)
	contact = smoothstep(34.71, 34.97, q) - smoothstep(37.76, 37.97, q)
	var advance := smoothstep(32.81, 33.38, q)
	var cross := smoothstep(35.22, 36.18, q) - smoothstep(37.3, 37.92, q)
	var mark: Vector3 = Company.WINGS[2].lerp(Company.WATCH[2], advance)
	mark += Vector3(0.21, 0, 0.48) * cross
	support = Transform3D(Basis(Vector3.UP, -0.16 * cross), mark)
	if q >= 32:
		_guest(slender, q, t, shake, voice, motion)
	for i in residents.size():
		var person := residents[i]
		var side := 1.0 if i % 2 else -1.0
		var audience := smoothstep(20.43 + i * 0.34, 24.1 + i * 0.13, q)
		var approach := smoothstep(33.05, 33.46, q) if i == 0 else smoothstep(33.27, 33.74, q)
		if i >= 2:
			approach = smoothstep(33.82 + 0.037 * i, 34.54 + 0.04 * i, q)
		var at: Vector3 = QUEUE[i].lerp(SEATS[i], audience)
		var dest: Vector3
		if i < 4:
			dest = support * GRIPS[i]
			if i >= 2:
				var arc := sin(PI * approach)
				dest += Vector3(side * arc * 0.63, 0, -arc * 0.61)
			else:
				dest.z += 0.45 * (1 - smoothstep(34.18, 34.68, q))
				dest.x += side * 0.27 * (1 - smoothstep(34.18, 34.68, q))
		else:
			dest = Vector3(side * (1.59 + 0.5 * (i - 4)), 0, 1.99 + 0.44 * (i % 3))
		at = at.lerp(dest, approach)
		var back: Vector3 = QUEUE[i]
		if i == 1:
			back = Vector3(1.14, 0, 2.33).lerp(Vector3(-0.07, 0, 1.82), smoothstep(38, 38.38, q))
		at = at.lerp(back, clear)
		var interest := smoothstep(15.96 + 0.44 * i, 19.72 + 0.54 * i, q)
		var redirect := smoothstep(32.51 + i * 0.04, 33.18 + i * 0.04, q)
		var focus := shop.actor("ruth").position.lerp(slender.position, redirect)
		var aim := rad_to_deg(atan2(focus.x - at.x, focus.z - at.z))
		var yaw := lerp_angle(deg_to_rad(-side * 154), deg_to_rad(aim), interest)
		var nod := lerpf(8 + 4 * sin(t + i), -6, interest) - 13 * redirect * (1 - clear) - 13 * lift - 9 * clear
		var clapping := q >= 23.26 + i * 0.21 and q < 37.8
		var walking := (approach > 0 and approach < 1) or (clear > 0 and clear < 1) or (i == 1 and q >= 38 and q < 38.32)
		var talking := i == 1 and q >= 38.32 and q < 38.64
		var calling := q >= 31 and q < 37.62 and i >= 4
		var mouth := 0.35 + 0.34 * sin(beat * PI + i) if calling else 0.0
		person.act(at, "walk" if walking else "rest", t + i, rad_to_deg(yaw), 0, nod,
			voice if talking else mouth, motion)
		person.apron.visible = i == 2
		person._smile.visible = q > 21 and not talking
		if i < 4 and contact > 0:
			_carry(person, slender, i, side)
		elif i == 0 and shake > 0:
			var grip := person.to_local(handclasp + Vector3(-0.043, 0, 0.041))
			person.hands(person.left.position, person.right.position.lerp(grip, shake))
		elif i == 1 and pat > 0:
			var arm := slender.to_global(Vector3(0.38, 1.87, 0.04))
			arm.x += 0.063 * absf(sin(q * 40)) * motion
			person.hands(person.left.position.lerp(person.to_local(arm), pat), person.right.position)
		elif clapping and (i >= 4 or q < 33):
			if i >= 4 and q >= 26 and i % 3 != 0:
				var h := 1.88 + 0.16 * motion * sin(beat * PI + i)
				person._action = "cheer"
				person.hands(Vector3(-0.49, h, 0.14), Vector3(0.49, h, 0.14))
			else:
				Company.clap(person, beat + i * 0.083, motion)


func _guest(a: Worker, q: float, t: float, shake: float, voice: float, motion: float) -> void:
	var check := sin(PI * smoothstep(32.76, 33.34, q))
	var me := sin(PI * smoothstep(32.97, 33.52, q))
	var home := smoothstep(37.96, 38.33, q)
	var answer := sin(PI * smoothstep(38.61, 38.96, q))
	var at := support.origin.lerp(Company.WORK[2], home)
	var sway := motion * lift * sin(3.68 * t) * 0.022
	at.y = 1.19 * lift + sway
	var yaw := rad_to_deg(support.basis.get_euler().y) + 21 * (1 - smoothstep(32.74, 33.35, q)) - 37 * shake + 17 * home
	var nod := 12 + 16 * shake + 7 * me - 15 * lift + 14 * smoothstep(36.16, 36.83, q) + 11 * answer
	var turn := 32 * (1 - smoothstep(32.66, 33.13, q)) - 58 * check + 21 * sin(q * 5) * lift
	turn += 44 * sin(PI * smoothstep(37.71, 38.28, q))
	a.seated = 0.69 * lift
	a.act(at, "rest", t, yaw, turn, nod, 0, 1)
	a.chest.rotation.x -= 0.09 * lift
	var apron := sin(PI * smoothstep(37.86, 38.33, q))
	var h := a.chest.position.y
	var l := Vector3(-0.39 - 0.29 * lift, h - 0.17 + 0.73 * lift, 0.24)
	var r := Vector3(0.39 + 0.37 * lift, h - 0.14 + 0.79 * lift, 0.25)
	r = r.lerp(Vector3(0.07, h + 0.45, 0.34), me)
	handclasp = support * Vector3(-0.49, 1.31 + 0.05 * motion * sin(12 * t), 0.52)
	l = l.lerp(a.to_local(handclasp), shake)
	if q >= 38.64 and q < 39:
		a.head.rotation.x += voice * 0.09
		r = r.lerp(Vector3(0.17, 1.61, 0.33), answer)
	a.hands(l.lerp(Vector3(-0.21, 1.29, 0.25), apron), r.lerp(Vector3(0.21, 1.29, 0.25), apron))


func _carry(person: Worker, baker: Worker, i: int, side: float) -> void:
	# Follow the posed thigh and sash, including their rotation as his knees fold.
	var hip := baker.chest.position
	var knee := baker._limbs[i % 2].shin.position
	var a := hip + Vector3(0.23 * side, 0.01, 0.06)
	var b := (hip + Vector3(0.15 * side, 0, 0)).lerp(knee, 0.65) + Vector3(0.065 * side, -0.086 * lift, 0)
	if i >= 2:
		a = hip + Vector3(side * 0.113, 0.04, -0.19)
		b = hip + Vector3(side * 0.212, 0.25 - 0.13 * lift, -0.15)
	if side < 0:
		var swap := a
		a = b
		b = swap
	person._action = "lift"
	person.hands(person.left.position.lerp(person.to_local(baker.to_global(a)), contact),
		person.right.position.lerp(person.to_local(baker.to_global(b)), contact))
