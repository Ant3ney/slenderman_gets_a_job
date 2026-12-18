extends Node3D

const Kit := preload("res://scripts/gameplay/passage/facets.gd")
const SUIT := Color("#292431")
const SHIRT := Color("#536996")
const LINEN := Color("#eee1d0")
const APRON := Color("#c6a679")
const HAIR := Color("#65371e")
const TEA := Color("#703319")
const WHITE := Color("#f5f5f5")
const SKIN := Color("#efad75")
const CLOTH := Kit.CLOTH

var tall: bool
var _skin: Color
var _chest: Node3D
var _head: Node3D
var _eyes: Node3D
var _mouth: Node3D
var _skirt: Node3D
var _cup: Node3D
var cup_rest := Vector3.ZERO
var _limbs: Array[Limb] = []
var _height: float

class Limb:
	var thigh: Node3D
	var shin: Node3D
	var shoe: Node3D
	var sleeve: Node3D
	var cuff: Node3D
	var palm: Node3D
	var fingers: Node3D


func _init(senior: bool, on_shift := true) -> void:
	tall = senior
	_skin = WHITE if tall else SKIN
	_height = 0.85 if tall else 0.56
	_build_uniform(on_shift)
	_build_head()
	for side in [-1, 1]:
		_limbs.append(_build_limbs(side))
	if on_shift:
		_cup = cup_mesh(self, tall)


func _build_uniform(on_shift: bool) -> void:
	var body := Kit.new()
	var h := _height
	var coat := SUIT if tall else SHIRT
	body.lathe(Vector3.ZERO, [Vector3(-0.06, 0.24, 0.146), Vector3(h * 0.23, 0.20, 0.132),
		Vector3(h * 0.9, 0.316, 0.159), Vector3(h, 0.21, 0.116)], 8, coat, CLOTH)
	body.lathe(Vector3(0, h, 0), [Vector3(-0.046, 0.079, 0.08), Vector3(0.2, 0.072, 0.075)], 8, _skin)
	var collar := LINEN if tall else SHIRT.lightened(0.1)
	if tall:
		body.triangle(Vector3(-0.113, h, 0.138), Vector3(0, h * 0.51, 0.169),
			Vector3(0.113, h, 0.138), LINEN)
		body.box(Vector3(0, h - 0.074, 0.167), Vector3(0.06, 0.069, 0.036),
			Color("#181620"), Kit.PLAIN, Vector3(0, 0, PI / 4))
		body.box(Vector3(0, h * 0.704, 0.16), Vector3(0.057, 0.299, 0.033), Color("#171624"))
	for side in [-1, 1]:
		var s := float(side)
		body.triangle(Vector3(0, h - 0.054, 0.169), Vector3(s * 0.061, h - 0.146, 0.175),
			Vector3(s * 0.139, h + 0.014, 0.151), collar)
		if tall:
			body.triangle(Vector3(s * 0.118, h, 0.149), Vector3(0, h * 0.49, 0.167),
				Vector3(s * 0.225, h * 0.88, 0.144), Color("#39303a"), CLOTH)
	if on_shift:
		_apron(body)
	else:
		body.lathe(Vector3.ZERO, [Vector3(-0.19, 0.269, 0.175),
			Vector3(0.12, 0.216, 0.143)], 8, coat, CLOTH)
		for button in [0.08, 0.22, 0.36]:
			body.box(Vector3(0, button, 0.147), Vector3(0.025, 0.025, 0.025), Color("#56495a"))
	_chest = body.build(self)


func _apron(body: Kit) -> void:
	var h := _height
	for s in [-1.0, 1.0]:
		body.box(Vector3(s * 0.158, h * 0.77, 0.148), Vector3(0.049, h * 0.5, 0.03),
			APRON, CLOTH, Vector3(-0.086, 0, -s * 0.106))
		body.box(Vector3(s * 0.18, h * 0.984, -0.006), Vector3(0.05, 0.035, 0.308), APRON, CLOTH)
		body.box(Vector3(s * 0.148, h * 0.61, -0.141), Vector3(0.046, h * 0.79, 0.021),
			APRON, CLOTH, Vector3(0, 0, -s * 0.105))
	body.quad(Vector3(-0.18, 0, 0.166), Vector3(0.18, 0, 0.166),
		Vector3(0.155, h * 0.606, 0.188), Vector3(-0.155, h * 0.606, 0.188), APRON, CLOTH)
	body.box(Vector3(0, h * 0.593, 0.19), Vector3(0.314, 0.019, 0.012), APRON.lightened(0.08), CLOTH)
	body.lathe(Vector3.ZERO, [Vector3(-0.016, 0.25, 0.183), Vector3(0.094, 0.238, 0.178)],
		8, APRON, CLOTH)
	body.box(Vector3(0, 0.081, 0.18), Vector3(0.38, 0.051, 0.02), APRON.darkened(0.1), CLOTH)
	var skirt := Kit.new()
	var length := 0.56 if tall else 0.367
	skirt.quad(Vector3(-0.255, -length, 0), Vector3(0.255, -length, 0),
		Vector3(0.195, 0.035, 0), Vector3(-0.195, 0.035, 0), APRON, CLOTH)
	for s in [-1.0, 1.0]:
		skirt.quad(Vector3(0.255 * s, -length, 0), Vector3(0.275 * s, -length, -0.12),
			Vector3(0.225 * s, 0.02, -0.147), Vector3(0.195 * s, 0.035, 0), APRON.darkened(0.05), CLOTH)
	skirt.box(Vector3(0, -length + 0.022, 0.002), Vector3(0.505, 0.025, 0.009), APRON.darkened(0.08), CLOTH)
	_skirt = skirt.build(self)


func _build_head() -> void:
	var face := Kit.new()
	if tall:
		face.lathe(Vector3(0, 0.287, 0.021), [Vector3(-0.246, 0.059, 0.062),
			Vector3(-0.177, 0.125, 0.122), Vector3(-0.05, 0.182, 0.167),
			Vector3(0.092, 0.19, 0.188), Vector3(0.196, 0.142, 0.149),
			Vector3(0.25, 0.066, 0.065)], 9, WHITE)
		_head = face.build(_chest, Vector3(0, _height + 0.073, 0))
		return
	face.lathe(Vector3(0, 0.21, 0.009), [Vector3(-0.188, 0.127, 0.131),
		Vector3(-0.137, 0.19, 0.18), Vector3(0.093, 0.211, 0.198),
		Vector3(0.159, 0.155, 0.138)], 8, SKIN)
	face.oval(Vector3(0, 0.313, -0.041), Vector3(0.261, 0.212, 0.245), HAIR)
	for side in [-1, 1]:
		face.oval(Vector3(side * 0.196, 0.17, 0), Vector3(0.049, 0.067, 0.043), SKIN, 6)
		face.box(Vector3(side * 0.185, 0.264, 0.09), Vector3(0.057, 0.149, 0.08), HAIR)
		face.box(Vector3(side * 0.078, 0.253, 0.197), Vector3(0.066, 0.013, 0.014),
			HAIR, Kit.PLAIN, Vector3(0, 0, -side * 0.12))
	for i in 6:
		var tuft := Vector3(-0.206 + i * 0.079, 0.362 + sin(i * 3.8) * 0.03, 0.15 if i in [0, 5] else 0.195)
		face.lathe(tuft, [Vector3(-0.103, 0.013, 0.015), Vector3(0.019, 0.115, 0.109),
			Vector3(0.124, 0.029, 0.047)], 5, HAIR.lightened(0.035 * (i % 3)),
			Kit.PLAIN, Vector3(-0.35, i * 0.55, 0.58 - i * 0.23))
	_head = face.build(_chest, Vector3(0, _height + 0.041, 0))
	var eyes := Kit.new()
	for side in [-1, 1]:
		eyes.box(Vector3(side * 0.076, 0, 0), Vector3(0.028, 0.079, 0.018), Color("#170e13"))
	_eyes = eyes.build(_head, Vector3(0, 0.189, 0.188))
	var lips := Kit.new()
	lips.box(Vector3.ZERO, Vector3(0.052, 0.009, 0.009), Color("#603129"))
	_mouth = lips.build(_head, Vector3(0, 0.097, 0.181))


func _build_limbs(side: int) -> Limb:
	var limb := Limb.new()
	var trouser := SUIT if tall else Color("#463b41")
	var thigh := Kit.new()
	var length := 0.614 if tall else 0.389
	thigh.box(Vector3.DOWN * length * 0.5, Vector3(0.179, length + 0.1, 0.206), trouser, CLOTH)
	limb.thigh = thigh.build(self)
	var shin := Kit.new()
	shin.box(Vector3.DOWN * length * 0.5, Vector3(0.16, length + 0.067, 0.169), trouser, CLOTH)
	limb.shin = shin.build(self)
	var shoe := Kit.new()
	shoe.box(Vector3(0, -0.017, 0.057), Vector3(0.182, 0.126, 0.305), Color("#231e26"))
	shoe.box(Vector3(0, -0.075, 0.06), Vector3(0.19, 0.036, 0.328), Color("#1d1821"))
	limb.shoe = shoe.build(self)
	length = 0.512 if tall else 0.317
	var sleeve := Kit.new()
	sleeve.lathe(Vector3.ZERO, [Vector3(-length - 0.046, 0.091, 0.095),
		Vector3(0.019, 0.114, 0.112), Vector3(0.066, 0.064, 0.073)], 6, SUIT if tall else SHIRT, CLOTH)
	if not tall:
		sleeve.box(Vector3(0, -length + 0.019, 0), Vector3(0.192, 0.1, 0.201), LINEN, CLOTH)
	limb.sleeve = sleeve.build(self)
	var forearm := Kit.new()
	forearm.lathe(Vector3.ZERO, [Vector3(-length, 0.07, 0.07),
		Vector3(0.046, 0.087, 0.085)], 6, SUIT if tall else _skin, CLOTH if tall else Kit.PLAIN)
	if tall:
		forearm.box(Vector3(0, -length, 0), Vector3(0.128, 0.055, 0.13), LINEN)
	limb.cuff = forearm.build(self)
	var hand := Kit.new()
	hand.box(Vector3(0, -0.051, 0), Vector3(0.077, 0.128, 0.125), _skin)
	hand.box(Vector3(-side * 0.036, -0.074, 0.063), Vector3(0.046, 0.095, 0.051), _skin,
		Kit.PLAIN, Vector3(-0.33, 0, -side * 0.58))
	limb.palm = hand.build(self)
	var fingers := Kit.new()
	for i in 4:
		var size := 0.088 - 0.015 * absf(i - 1.8)
		fingers.box(Vector3(0, -size * 0.5, (i - 1.5) * 0.031), Vector3(0.052, size, 0.028), _skin)
	limb.fingers = fingers.build(limb.palm, Vector3(0, -0.106, 0))
	return limb


static func cup_mesh(parent: Node3D, senior: bool) -> Node3D:
	var mug := Kit.new()
	var color := Color("#ecd2a6") if senior else Color("#87b8ae")
	mug.lathe(Vector3.ZERO, [Vector3(-0.087, 0.071, 0.071), Vector3(0.077, 0.089, 0.089),
		Vector3(0.088, 0.09, 0.09)], 12, color)
	mug.lathe(Vector3.ZERO, [Vector3(0.088, 0.076, 0.076), Vector3(0.089, 0.076, 0.076)], 12, TEA)
	var s := 1 if senior else -1
	for h in [-0.045, 0.052]:
		mug.box(Vector3(s * 0.112, h, 0), Vector3(0.088, 0.022, 0.027), color)
	mug.box(Vector3(s * 0.146, 0, 0), Vector3(0.022, 0.112, 0.027), color)
	return mug.build(parent)


static func walk(progress: float, cycles: float) -> Vector2:
	var phase := progress * cycles * TAU
	var weight := smoothstep(0, 0.22, minf(progress, 1.0 - progress) * cycles)
	return Vector2(sin(phase), cos(phase)) * weight


func pose(at: Vector3, yaw: float, sit: float, lean: float, turn: float, nod: float,
		gesture: Vector3, cup: float, step: Vector2, t: float, speaking := false,
		sip := 0.0, left_only := false) -> void:
	position = at
	rotation.y = deg_to_rad(yaw)
	var stride := step.x
	var breath := sin(1.62 * t) if not GamePrefs.reduced_motion else 0.0
	var hip := Vector3.UP * (lerpf(1.31 if tall else 0.86, 0.574, sit) + absf(stride) * 0.027)
	_chest.position = hip
	_chest.rotation.x = deg_to_rad(lean + breath * 0.56)
	_head.rotation_degrees = Vector3(nod + breath, turn, 0.07 * turn)
	if _skirt:
		_skirt.position = hip + Vector3(0, 0.029 + sit * 0.124, 0.184 - sit * 0.076)
		_skirt.rotation.x = -lerpf(0.24, 1.94 if tall else 1.56, sit)
	if not tall:
		_eyes.scale.y = 0.09 if fmod(t, 5.93) > 5.78 and not GamePrefs.reduced_motion else 1.0
		_mouth.scale.y = 1.0 + 3.5 * absf(sin(t * 14)) if speaking else 1.0
	if _cup:
		var mug_spot := Vector3(-2.0, 0.549, 0.168 if tall else -0.168) + cup_rest
		var carry := hip + Vector3(0.12 if tall else -0.10, 0.405 if tall else 0.268, 0.424)
		carry = carry.lerp(_chest.transform * Vector3(0, _height + 0.125, 0.288), sip)
		_cup.position = (transform.affine_inverse() * mug_spot).lerp(carry, cup)
		_cup.position.y += 0.08 * sin(cup * PI)
		_cup.rotation = Vector3(sip * 0.62, (PI / 2 - rotation.y) * (1 - cup), 0)
	for i in 2:
		var side := i * 2 - 1
		var limb := _limbs[i]
		var start := hip + Vector3(side * 0.114, 0, 0)
		var foot := Vector3(side * (0.16 + sit * 0.057), 0.105,
			sit * (0.75 + side * 0.14 if tall else 0.45) + side * 0.05)
		foot.z += side * stride * 0.217
		foot.y += maxf(0, side * step.y) * 0.093
		limb.shoe.position = foot
		limb.shoe.rotation.y = side * 0.16
		_bend(limb.thigh, limb.shin, start, foot, Vector3(side * 0.18, 0, 1), 0.614 if tall else 0.389)
		var motion := Vector3.ZERO if left_only and side < 0 else gesture
		_arm(limb, side, hip, sit, motion, cup, stride)


func _arm(limb: Limb, side: int, hip: Vector3, sit: float, gesture: Vector3, cup: float, stride: float) -> void:
	var shoulder := _chest.transform * Vector3(side * (0.314 if tall else 0.284), _height - 0.06, 0)
	var hand := shoulder + Vector3(side * 0.035, -0.997 if tall else -0.608, 0.119 - stride * side * 0.16)
	var knee := hip + Vector3(side * 0.19, 0.407 if tall else 0.21, 0.43 if tall else 0.321)
	hand = hand.lerp(knee, sit)
	var opening := maxf(0, gesture.x)
	var clasp := maxf(0, -gesture.x)
	hand = hand.lerp(hip + Vector3(side * 0.107, 0.197, 0.297), clasp)
	hand += Vector3(side * opening * 0.28, opening * 0.25 + gesture.y, opening * 0.31)
	var holding := 0.0
	if _cup and (side > 0) == tall:
		holding = smoothstep(0.0, 0.22, cup)
		var grip := _cup.position + Vector3(side * 0.13, 0.08, -0.008)
		hand = hand.lerp(grip, holding)
	var pole := Vector3(side * 0.51, -0.84, -0.62)
	_bend(limb.sleeve, limb.cuff, shoulder, hand, pole, 0.512 if tall else 0.317)
	limb.palm.position = hand
	var palm_up := maxf(gesture.z, 0.0)
	var reach := clampf(sit * 0.7 + opening + palm_up + clasp, 0.0, 1.0)
	limb.palm.rotation_order = EULER_ORDER_ZXY
	limb.palm.rotation = Vector3(-reach * (1.0 - holding) * 1.42, 0, -side * palm_up * 1.32)
	limb.fingers.rotation.z = -side * (0.22 + clasp * 0.9 + holding * 0.88 - palm_up * 0.15)


func back_anchor(rest: Vector3) -> Vector3:
	return _chest.transform * (rest - Vector3.UP * 1.31)


func hold_door(door: Node3D, weight: float) -> void:
	var arm := _limbs[0]
	var brace := to_local(door.to_global(Vector3(0.17, 1.61, 0.25)))
	arm.palm.position = arm.palm.position.lerp(brace, weight)
	arm.palm.rotation.x = -1.86 * weight
	_bend(arm.sleeve, arm.cuff, arm.sleeve.position, arm.palm.position, Vector3(-0.5, -1, 0), 0.512)


# The pole chooses the plane of the elbow or knee. Both segments meet at
# the circle halfway between the fixed shoulder/hip and the moving target.
func _bend(first: Node3D, last: Node3D, start: Vector3, end: Vector3, pole: Vector3, length: float) -> void:
	var line := end - start
	var offset := sqrt(maxf(0.0, length * length - 0.25 * line.length_squared()))
	var middle := start.lerp(end, 0.5) + pole.slide(line.normalized()).normalized() * offset
	first.position = start
	last.position = middle
	for part: Node3D in [first, last]:
		var delta := middle - start if part == first else end - middle
		part.basis = Basis(Quaternion(Vector3.DOWN, delta.normalized())).scaled_local(
			Vector3(1, delta.length() / length, 1))
