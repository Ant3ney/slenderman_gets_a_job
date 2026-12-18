extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Direction := preload("res://scripts/gameplay/march/direction.gd")
const Soldier := preload("res://scripts/gameplay/march/soldier.gd")
const HIDE := Color("#383042")
const DARK := Color("#241d2a")

var skull: Node3D
var claws: Array[Node3D] = []
var feet: Array[Node3D] = []


func _init() -> void:
	var body := Kit.new()
	body.lathe(Vector3.ZERO, [Vector3(-0.921, 0.183, 0.147), Vector3(-0.743, 0.257, 0.188),
		Vector3(-0.376, 0.349, 0.218), Vector3(-0.169, 0.408, 0.259),
		Vector3(0.084, 0.156, 0.149)], 7, HIDE, Kit.CLOTH)
	var mask := Kit.new()
	mask.oval(Vector3(0, 0.141, 0), Vector3(0.273, 0.241, 0.219), DARK, 7)
	for s: int in [-1, 1]:
		mask.rod(Vector3(s * 0.145, 0.272, 0), Vector3(s * 0.262, 0.519, -0.136),
			0.101, HIDE, 0.002, Kit.STONE, 5)
		mask.box(Vector3(s * 0.096, 0.176, 0.204), Vector3(0.089, 0.018, 0.021),
			Color("#ee9e55"), Kit.GLOW, Vector3(0, 0.318 * s, 0.214 * s))
		var arm := Kit.new()
		arm.tube([Vector3.ZERO, Vector3(0.143 * s, -0.426, -0.06),
			Vector3(0.109 * s, -0.851, 0.143)], 0.139, HIDE, 0.074)
		for k in 3:
			arm.rod(Vector3(0.061 * (k - 1) + s * 0.114, -0.814, 0.143),
				Vector3(0.12 * (k - 1) + s * 0.134, -1.117, 0.253), 0.049, DARK, 0.001, Kit.STONE, 5)
		claws.append(arm.build(self, Vector3(s * 0.317, -0.201, 0)))
		var leg := Kit.new()
		leg.tube([Vector3.ZERO, Vector3(s * 0.024, -0.491, 0.126),
			Vector3(s * 0.074, -0.925, -0.133)], 0.145, DARK, 0.046)
		feet.append(leg.build(self, Vector3(s * 0.141, -0.795, 0)))
	body.build(self)
	skull = mask.build(self)


func play(c: Direction, man: Soldier) -> void:
	visible = c.exchange == 29 or (c.exchange == 30 and c.progress < 0.839)
	if c.exchange not in [29, 30]:
		return
	var t := c.progress + (1 if c.exchange == 30 else 0)
	var catch := smoothstep(0.049, 0.285, t)
	var lift := smoothstep(0.278, 0.632, t) - smoothstep(1.392, 1.701, t)
	var release := smoothstep(1.683, 1.857, t)
	var effort := 1.0 - smoothstep(0.967, 1.593, t)
	var target := Vector3(-1.091 + 0.075 * lift, 1.728 + 0.526 * lift - 0.291 * release, 0.238)
	var hold := catch - smoothstep(1.692, 1.971, t)
	man.reach(0, man.arms[0].tip.position.lerp(target, hold), 0, Vector3(0, 0, -1.547 * hold))
	position = target + Vector3(-0.183 - 3.629 * (1.0 - catch) - 1.43 * release,
		-2.28 * release, -0.153 + 0.37 * release)
	var motion := 0.16 if c.reduced_motion else 1.0
	rotation = Vector3(0.163 + release * 0.76, 0.574, -0.097 - 0.43 * release)
	skull.rotation_degrees = Vector3(49 * (1 - effort), 21, -34 * (1 - effort))
	for i in 2:
		var s := i * 2 - 1
		var kick := motion * sin(c.time * 8.6 + 1.5 * i) * effort
		claws[i].rotation.z = s * (0.064 + 0.72 * effort + 0.434 * kick)
		claws[i].rotation.x = -0.584 * effort
		feet[i].rotation.x = kick * 0.636
