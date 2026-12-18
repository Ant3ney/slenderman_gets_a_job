extends Node3D

const Portrait := preload("res://scripts/gameplay/march/portrait.gd")
const Uniform := preload("res://scripts/gameplay/march/uniform.gd")

class Limb:
	var upper: Node3D
	var lower: Node3D
	var tip: Node3D
	var length: float

	func _init(a: Node3D, b: Node3D, c: Node3D, size: float) -> void:
		upper = a
		lower = b
		tip = c
		length = size

	func bend(from: Vector3, to: Vector3, pole: Vector3) -> void:
		var axis := to - from
		var d := maxf(0, length * length - axis.length_squared() * 0.25)
		var hinge := (from + to) * 0.5 + pole.slide(axis.normalized()).normalized() * sqrt(d)
		upper.transform = _bone(from, hinge)
		lower.transform = _bone(hinge, to)
		tip.position = to

	func _bone(start: Vector3, stop: Vector3) -> Transform3D:
		var axis := stop - start
		var aim := Basis(Quaternion(Vector3.DOWN, axis.normalized()))
		return Transform3D(aim.scaled_local(Vector3(1, axis.length() / length, 1)), start)


var style: int
var chest: Node3D
var head: Portrait
var rifle: Node3D
var arms: Array[Limb] = []
var legs: Array[Limb] = []
var fingers: Array[Node3D] = []
var slung := false
var scrape: Node3D


func _init(id: int) -> void:
	style = id
	chest = Uniform.jacket(self, id)
	head = Portrait.new(id)
	chest.add_child(head)
	head.position = Vector3(0, 1.017, 0.008)
	for s: int in [-1, 1]:
		var wrist := Node3D.new()
		add_child(wrist)
		var fist := Uniform.hand(wrist, id, false, false)
		if s == -1:
			fingers.append(fist)
		arms.append(Limb.new(Uniform.sleeve(self, id, s), Uniform.forearm(self, id),
			wrist, 0.421))
		legs.append(Limb.new(Uniform.leg(self, id, false), Uniform.leg(self, id, true),
			Uniform.boot(self), 0.515))
	fingers.append(Uniform.hand(arms[0].tip, id, true, false))
	if id == 0:
		fingers.append(Uniform.hand(arms[0].tip, id, false, true))
		var mark := Uniform.Kit.new()
		for i in 3:
			mark.box(Vector3(-0.104, -0.236 + i * 0.041, 0.126),
				Vector3(0.126, 0.016, 0.015), Color("#c4a175"), Uniform.Kit.CLOTH, Vector3(0, -0.463, -0.355))
		scrape = mark.build(arms[0].upper)
		scrape.hide()
	else:
		var height := 0.713 + 0.029 * sin(1.785 * id)
		scale = Vector3(height * (0.763 + 0.058 * cos(1.67 * id)), height, height)
		head.scale.x = 1.175
	rifle = Uniform.rifle(self)
	if id > 0:
		rifle.scale = Vector3(0.87, 0.88, 0.88)
	walk(0, 0, 0)


func walk(beat: float, strength: float, mouth: float, lift := 0.0, shrug := 0.0) -> void:
	var rock := sin(PI * beat) * strength
	var swing := cos(PI * beat) * strength
	var stomp := cos(TAU * beat) * strength
	chest.position = Vector3(0.045 * rock, 1.129 - 0.039 * strength - 0.035 * stomp + 0.031 * shrug, 0)
	chest.rotation = Vector3(0.046 + 0.024 * stomp, -0.122 * swing, -0.04 * rock)
	head.rotation = chest.rotation * -0.72
	head.sing(mouth, 0.0, 0.75 if style == 0 else 0.54, 0.0)
	for i in 2:
		var s := i * 2 - 1
		var phase := fposmod(beat + i, 2)
		var progress := smoothstep(1.0, 2.0, phase)
		var plant := 0.5 - phase + 2.0 * progress
		var high := maxf(0, -sin(phase * PI)) * strength
		var ankle := Vector3(s * (0.207 + 0.074 * (1 - strength)),
			0.11 + high * (0.166 + lift), plant * strength * 0.64 / scale.z)
		var hip := chest.position + Vector3(0.171 * s, 0.0, -s * 0.037 * swing)
		legs[i].bend(hip, ankle, Vector3(s * 0.092, 0, 1))
		legs[i].tip.rotation = Vector3(-high * 0.28, s * 0.108, 0)
	reach(0, Vector3(-0.524, 0.97 + 0.163 * absf(swing), 0.077 - 0.436 * swing))
	reach(1, Vector3(0.522, 1.126 + 0.052 * swing, 0.376 + 0.099 * swing))
	if slung:
		rifle.position = chest.transform * Vector3(0.302, 0.315, -0.385)
		rifle.rotation = Vector3(0.04, -0.726, -0.339)
	else:
		rifle.position = arms[1].tip.position + Vector3(0.017, -0.114, -0.031)
		rifle.rotation = Vector3(-0.28 + 0.076 * rock, -0.49, 0.716 + 0.06 * swing)


func reach(index: int, wrist: Vector3, pose := 0, angle := Vector3.ZERO) -> void:
	var s := index * 2 - 1
	var shoulder := chest.transform * Vector3(s * 0.433, 0.626, 0)
	var arm := arms[index]
	arm.bend(shoulder, wrist, Vector3(s * 0.49, -0.737, -0.67))
	arm.tip.rotation = angle
	if index == 0:
		for i in fingers.size():
			fingers[i].visible = i == pose


func salute(amount: float) -> void:
	if amount <= 0:
		return
	var brim := chest.transform * (head.transform * Vector3(-0.191, 0.128, 0.166))
	var wrist := arms[0].tip.position.lerp(brim + Vector3(-0.256, -0.126, 0.082), amount)
	wrist.z += 0.294 * sin(amount * PI)
	reach(0, wrist, 1 if amount > 0.19 else 0, Vector3(0.16, 0.19, 2.038) * amount)
