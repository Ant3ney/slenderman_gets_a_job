extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Costume := preload("res://scripts/gameplay/tribunal/costume.gd")
const Masks := preload("res://scripts/gameplay/tribunal/masks.gd")
const Dance := preload("res://scripts/gameplay/tribunal/dance.gd")


class Limb:
	var upper: Node3D
	var lower: Node3D
	var end: Node3D

	func _init(parent: Node3D, first: Kit, second: Kit, tip: Kit) -> void:
		upper = first.build(parent)
		lower = second.build(parent)
		end = tip.build(parent)

	func bend(start: Vector3, finish: Vector3, pole: Vector3) -> void:
		var axis := finish - start
		var reach := sqrt(maxf(0.0, 0.46 * 0.46 - axis.length_squared() * 0.25))
		var joint := (start + finish) * 0.5 + pole.slide(axis.normalized()).normalized() * reach
		upper.transform = _segment(start, joint)
		lower.transform = _segment(joint, finish)
		end.position = finish

	func _segment(start: Vector3, finish: Vector3) -> Transform3D:
		var line := finish - start
		var aim := Basis(Quaternion(Vector3.DOWN, line.normalized()))
		return Transform3D(aim.scaled_local(Vector3(1, line.length() / 0.46, 1)), start)


var role: String
var dance := Dance.new()
var chest := Node3D.new()
var head := Node3D.new()
var eyes := Node3D.new()
var jaw := Node3D.new()
var arms: Array[Limb] = []
var legs: Array[Limb] = []
var _guitar: Node3D
var _fire: Node3D
var _throat: Node3D


func _init(identity: String) -> void:
	role = identity
	name = role
	var color: Color = Costume.PALETTE[role]
	add_child(chest)
	chest.add_child(head)
	head.position.y = 1.26
	head.add_child(jaw)
	head.add_child(eyes)
	jaw.position.y = -0.22
	Costume.torso(role, chest, color)
	var face := Kit.new()
	var gaze := Kit.new()
	var chin := Kit.new()
	Masks.sculpt(role, face, gaze, chin, color)
	face.build(head)
	if role not in ["diver", "growth", "alien"]:
		gaze.build(eyes)
	if role not in ["diver", "growth", "flesher", "thorn", "conductor"]:
		chin.build(jaw)
	for side: int in [-1, 1]:
		arms.append(Limb.new(self, Costume.limb(role, color, true, false, side),
			Costume.limb(role, color, true, true, side), Costume.hand(role, color, side)))
		legs.append(Limb.new(self, Costume.limb(role, color, false, false, side),
			Costume.limb(role, color, false, true, side), Costume.shoe(role, color)))
	if role == "rabbit":
		_guitar = Costume.guitar().build(self)
	if role in ["clown", "grunt", "bunker"]:
		_throat = Masks.throat().build(head, Vector3(0, -0.198, 0.112))
	if role == "clown":
		# The light lives inside the throat and follows the head even in reverse angle shots.
		_fire = Node3D.new()
		head.add_child(_fire)
		_fire.position = Vector3(0, -0.363, 0.139)
		var core := Kit.new()
		core.rod(Vector3.ZERO, Vector3.BACK * 0.056, 0.109, Color("#ff5e0d"), 0.103, Kit.GLOW, 12)
		core.rod(Vector3.BACK * 0.056, Vector3.BACK * 0.064, 0.074, Color("#ffa023"), -1, Kit.GLOW, 12)
		core.rod(Vector3.BACK * 0.064, Vector3.BACK * 0.078, 0.043, Color("#fffdad"), -1, Kit.GLOW, 12)
		core.build(_fire)
		var heat := OmniLight3D.new()
		heat.position.z = 0.111
		heat.omni_range = 0.68
		heat.light_color = Color("#ff6122")
		heat.light_energy = 1.861
		_fire.add_child(heat)


func pose(at: Vector3, yaw: float, lean: float, turn: float, nod: float, tilt: float,
		mouth: float, left: Vector3, right: Vector3, lift: float, step := Vector2.ZERO,
		crouch := 0.0, powered := true, blaze := false) -> void:
	position = at + Vector3.UP * dance.jump
	crouch += dance.bend
	rotation.y = deg_to_rad(yaw)
	chest.position = Vector3(0, 1.028 - crouch + absf(step.x) * 0.038, 0)
	chest.rotation = Vector3(deg_to_rad(lean), 0, deg_to_rad(tilt * 0.25))
	head.rotation_degrees = Vector3(nod - lean, turn, tilt)
	if dance.weight > 0.0:
		var offset := Basis.from_euler(Vector3(0, dance.twist, dance.roll))
		chest.position += dance.hips * dance.weight
		chest.rotation += Vector3(0, dance.twist, dance.roll) * dance.weight
		head.rotation_degrees += Vector3(dance.nod, -rad_to_deg(dance.twist) * 0.55, dance.tilt) * dance.weight
		if _guitar:
			lift = lerpf(lift, dance.strum, dance.weight)
		else:
			left = left.lerp(chest.position + offset * (dance.left - Vector3.UP), dance.weight)
			right = right.lerp(chest.position + offset * (dance.right - Vector3.UP), dance.weight)
	eyes.visible = powered
	var gap := 0.0
	if role in ["grunt", "bunker", "fox", "alien"]:
		gap = 0.24
	if role == "grunt":
		gap = 0.58
	if _throat:
		var depth := 0.142 + 0.18 * mouth
		if role == "grunt":
			depth = 0.392 + 0.128 * mouth
		if _fire:
			depth = 0.015 + 0.133 * mouth
			if blaze:
				depth += 0.244
			head.position = Vector3(0, 1.426, 0.191) if blaze else Vector3(0, 1.303, 0.144)
			_fire.visible = blaze
			_fire.position = Vector3(0, -0.294 - depth * 0.41, 0.325)
		_throat.scale.y = depth + 0.086
		jaw.position.y = -0.22 - depth
		jaw.rotation.x = 0.082 * mouth
	else:
		jaw.rotation.x = gap + mouth * 0.572
	if _guitar:
		_guitar.rotation = Vector3(0, chest.rotation.y, 0.47 + lift * 0.249)
		_guitar.position = chest.transform * Vector3(-0.267, 0.168, 0.465)
		left = _guitar.transform * Vector3(0.03, 0.049 * cos(lift * 5.0), 0.101)
		right = _guitar.transform * Vector3(0.645 + lift * 0.097, 0.04, 0.067)
	for i in 2:
		var s := i * 2 - 1
		var hip := chest.position + Vector3(s * 0.191, 0, 0)
		var foot := Vector3(s * (0.267 + crouch * 0.36), 0.121 + maxf(0, step.y * s) * 0.167,
			s * (0.059 + step.x * 0.281))
		if dance.weight > 0.0:
			foot = dance.foot_target(s, foot)
		legs[i].bend(hip, foot, Vector3(s * 0.264, 0, 1))
		legs[i].end.rotation.x = -maxf(0, dance.kick * s) * dance.weight * 0.56
		legs[i].end.rotation.y = 0.22 * s
		var shoulder := chest.transform * Vector3(0.456 * s, 0.665, 0)
		var hand := left if i == 0 else right
		arms[i].bend(shoulder, hand, Vector3(0.62 * s, -1.0, -0.65))
		var palm := clampf((hand.y - shoulder.y + 0.679) * 1.22, 0.0, 1.0)
		arms[i].end.rotation = Vector3(-1.29 * palm, s * 0.196, s * palm * 1.59)
		if i == 0 and role in ["bear", "chick", "fox"]:
			arms[i].end.rotation = Vector3.ZERO
			if role == "bear":
				arms[i].end.rotation = Vector3(-0.29, 0, -0.32) * lift
			if role == "fox":
				arms[i].end.rotation.z = lerpf(1.48, 0.32, lift)
