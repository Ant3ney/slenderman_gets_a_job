extends Node3D

const Shop := preload("res://scripts/gameplay/courtroom/bakery.gd")
const Dialogue := preload("res://scripts/gameplay/courtroom/dialogue.gd")
const Street := preload("res://scripts/gameplay/courtroom/memories.gd")
const Neighbors := preload("res://scripts/gameplay/courtroom/neighbors.gd")

var shop := Shop.new()
var street := Street.new()
var neighbors := Neighbors.new()
var _speaker: String
var _mouth: float


func build() -> void:
	add_child(shop)
	add_child(street)
	add_child(neighbors)
	shop.build()
	street.build()
	speech(0, 0.0)


func memory(id: String, phase: float, seconds: float, full_screen: bool) -> void:
	neighbors.hide()
	street.visible = id.begins_with("M.")
	shop.visible = not street.visible
	if street.visible:
		street.testimony(id, phase, full_screen)
	else:
		shop.testimony(id, phase, seconds, full_screen)


func speech(index: int, elapsed: float) -> void:
	var phase := clampf(elapsed / Dialogue.DURATIONS[index], 0, 1)
	street.visible = index == Dialogue.ESCORT
	shop.visible = not street.visible
	neighbors.visible = index >= Dialogue.WINDOW
	if street.visible:
		street.escort(phase, elapsed, neighbors)
		return
	_speaker = Dialogue.speaker(index)
	_mouth = Dialogue.mouth(index, elapsed)
	var t := Dialogue.clock(index, elapsed)
	var pose := 0.21 if GamePrefs.reduced_motion else t
	shop.set_shop(5.88 + t / 3600.0)
	if neighbors.visible:
		neighbors.crowd(index, phase, pose, _mouth)
	var focus := 0.0
	if index < Dialogue.ACCUSATION:
		focus = _bench(index, phase, pose)
	elif index < Dialogue.APRON:
		focus = _threshold(index, phase, pose)
	else:
		focus = _departure(phase, pose)
	shop.lighting.light("rt03", pose, 0.0, false, focus)
	if index == Dialogue.APRON:
		shop.lighting._lamp.position = Vector3(3.64, 2.82, 2.14)
		shop.lighting._lamp.light_energy = 1.36
	if GamePrefs.reduced_effects:
		shop.lighting._glass.set_shader_parameter(&"sunshine", 0.0)
		shop.lighting._glass.set_shader_parameter(&"depth", 80.0)


func _voice(who: String) -> float:
	return _mouth if _speaker == who else 0.0


func _bench(index: int, phase: float, t: float) -> float:
	var line := index + phase
	var listen := smoothstep(10.98, 11.86, line)
	var worry := smoothstep(8.5, 9.02, line) - smoothstep(10.28, 10.82, line)
	var approach := smoothstep(9.64, 10.61, line)
	var lead := shop.work(t, listen)
	if index == 15:
		lead.head.rotation_degrees += Vector3(37, -42, 0) * smoothstep(0.29, 0.91, phase)
	var tomas_pose := "listen"
	if index == 0:
		tomas_pose = "carry"
	elif _speaker == "Tomas":
		tomas_pose = "present" if index in [4, 8] else "talk"
	var tomas := shop.crew("tomas", -1.8, -0.44, tomas_pose, t, 43, 19 + 29 * worry, -14, _voice("Tomas"))
	if index == 4:
		var shrug := sin(PI * phase)
		tomas.hands(Vector3(-0.54, 1.04 + 0.52 * shrug, 0.31), Vector3(0.54, 1.04 + 0.43 * shrug, 0.31))
	var ben := shop.crew("ben", 0.54, -0.18, "talk" if _speaker == "Ben" else "rest", t,
		-26 + 62 * listen, -28 + 49 * listen, -12 + 23 * worry, _voice("Ben"))
	if index < 3:
		ben.hands(Vector3(-0.23, 0.99, 0.48), Vector3(0.31, 1.1, 0.46))
	var step := "walk" if approach > 0.0 and approach < 1.0 else "listen"
	shop.crew("eli", -0.14, -1.68 + 0.81 * approach, step, t, -9 + 63 * listen, -24 + 47 * listen,
		-14, _voice("Eli"), 0.54)
	shop.crew("ruth", 2.74, -1.15, "present" if index == 13 else "rest", t, 68 - 125 * listen,
		20 - 39 * listen, -3, _voice("Ruth"))
	var push := 0.5 if GamePrefs.reduced_motion else phase
	match index:
		0:
			if phase > 0.44 and phase < 0.67:
				shop.aim(Vector3(-2.1, 2.99, -1.69), Shop.CLOCK, 33)
				return 1.85
			if phase >= 0.67:
				shop.aim(Vector3(1.12, 1.87, 1.34), Vector3(1.53, 0.94, 0.51), 32)
				return 1.32
		1, 5, 14:
			shop.aim(Vector3(-0.97, 1.73, 4.45), Vector3(-0.54, 1.51, -0.11), 38)
			return 4.41
		2, 7, 15:
			shop.aim(Vector3(-1.49, 1.77, 2.91), Vector3(0.32, 1.57, -0.12), 30.6 - 2.1 * push)
			return 3.5
		3, 9:
			if index == 9 and phase > 0.62:
				shop.aim(Vector3(-1.53, 1.74, 2.46), Vector3(-0.8, 1.46, 0.33), 43)
				return 2.44
			shop.aim(Vector3(-0.21, 1.37, 1.81 - 0.21 * push), Vector3(-0.76, 1.04, 0.53), 32)
			return 1.34
		4, 6, 8:
			shop.aim(Vector3(-0.71, 1.64, 2.34), Vector3(-1.46, 1.47, -0.35), 32)
			return 2.91
		10:
			shop.aim(Vector3(0.53, 1.68, 2.73), Vector3(-0.24, 1.57, -0.55), 34)
			return 3.34
		11:
			if phase < 0.56:
				shop.aim(Vector3(1.99, 1.71, -0.05), Vector3(4.95, 1.49, -0.36), 35)
				return lerpf(2.14, 3.31, smoothstep(0, 0.46, phase))
		12:
			shop.aim(Vector3(1.82, 1.52, 4.17), Vector3(-0.71, 1.57, -0.02), 34)
			return 4.6
		13:
			shop.aim(Vector3(1.09, 1.59, 1.58), Vector3(2.67, 1.43, -1.19), 31)
			return 3.17
	shop.aim(Vector3(-0.18, 1.97, 4.84), Vector3(0, 1.44, -0.02), 38)
	return 4.53


func _threshold(index: int, phase: float, t: float) -> float:
	var line := index + phase
	var enter := smoothstep(18.8, 21.0, line)
	var defend := smoothstep(22.97, 23.48, line) - smoothstep(28.05, 28.82, line)
	var protect := smoothstep(25.78, 26.36, line)
	var close := smoothstep(27.77, 28.84, line)
	shop.entry.door.rotation.y = -1.48 * smoothstep(18.55, 19.35, line)
	var position_x := lerpf(0.17, 3.04, enter) + 0.69 * protect
	var action := "walk" if (enter > 0 and enter < 1) or (protect > 0 and protect < 1) else "rest"
	var lead := shop.crew("slender", position_x, -0.71, action, t, 78, -39 * (protect - close),
		11 + 18 * (protect - close) + 8 * sin(PI * phase), 0.0, 0.86)
	var answer := "present" if index in [23, 25, 27, 39] else "listen"
	if defend > 0 and defend < 1:
		answer = "walk"
	var regroup := smoothstep(34.0, 35.6, line)
	var eli := shop.crew("eli", 2.37 + 1.23 * defend - 2.27 * regroup, 0.07, answer, t, 67, -6 + 33 * (protect - close),
		-9 - 22 * (protect - close), _voice("Eli"), 0.8)
	if line > 25.79 and line < 28.85:
		# Carry the palm from the gap in front of Eli to his shoulder, then let go.
		var reach := smoothstep(25.79, 26.13, line) - close
		var touch := smoothstep(26.27, 26.64, line) - smoothstep(27.94, 28.26, line)
		var shoulder := lead.to_local(eli.to_global(Vector3(0.23, 1.484, -0.013)))
		var palm := Vector3(-0.38, 1.1, 0.1).lerp(Vector3(-0.97, 1.39, 0.58), reach)
		lead.hands(palm.lerp(shoulder, touch), Vector3(0.38, 1.17, 0.06))
	var step := smoothstep(18.92, 20.3, line)
	shop.crew("ruth", 3.79 - step * 2.05 - 2.68 * regroup, 0.66 - 0.69 * regroup, "talk" if _speaker == "Ruth" else "rest",
		t, 82 - 32 * step, 9, -7, _voice("Ruth"))
	shop.crew("ben", 1.43 + 0.61 * regroup, -1.24 + 0.84 * regroup, "present" if _speaker == "Ben" else "rest", t, 52, 19, -8, _voice("Ben"))
	shop.crew("tomas", 0.38 + 0.63 * regroup, -0.86 + 0.47 * regroup, "point" if _speaker == "Tomas" else "heart",
		t, 54, 22, -12, _voice("Tomas"))
	shop.prop("master", "dough", Vector3(-0.79, 0.91, 0.55))
	if line >= 35.64:
		lead.head.rotation.y -= 1.18 * smoothstep(35.64, 36, line)
	match index:
		16, 17, 18, 20, 22, 24:
			var slide := 0.0 if GamePrefs.reduced_motion else 0.11 * phase
			shop.aim(Vector3(3.01, 1.71, -0.26 + slide), Vector3(5.31, 1.41, -0.32), 37)
			if index == 17:
				shop.aim(Vector3(3.18, 1.57, -0.42), Vector3(5.16, 1.51, 0.51), 36)
			elif index == 18:
				shop.aim(Vector3(3.17, 1.61, -0.68), Vector3(5.16, 1.52, -1.14), 34)
			elif index >= 20:
				shop.aim(Vector3(3.84, 1.61, -0.26), Vector3(5.18, 1.59, 0.33 if index == 22 else -0.32), 51)
			return shop.camera.position.distance_to(Vector3(5.17, 1.5, -0.24))
		19:
			shop.aim(Vector3(4.29, 1.68, 3.01), Vector3(3.17, 1.43, 0.47), 33)
			return 2.16
		23, 25, 27:
			shop.aim(Vector3(4.07, 1.65, 2.48), Vector3(3.37, 1.52, 0.05), 33)
			return 2.54
		26, 28:
			shop.aim(Vector3(5.51, 1.68, 0.19), Vector3(3.53, 1.82, -0.32), 67)
			return 1.95
		30, 32, 33, 35:
			shop.aim(Vector3(3.13, 1.69, 0.51), Vector3(5.16, 1.66, -0.38), 46)
			return 2.13
		36, 39:
			shop.aim(Vector3(1.28, 1.84, 2.47), Vector3(-0.51, 1.41, 0.01), 31)
			return 2.74
		37, 38:
			shop.aim(Vector3(3.31, 1.92, 1.48), Vector3(1.48, 1.46, -0.47), 36)
			return 2.71
	shop.aim(Vector3(4.05, 1.7, 2.72), Vector3(position_x - 0.18, 1.74, -0.7), 41)
	return 3.21


func _departure(p: float, t: float) -> float:
	var reach := smoothstep(0.19, 0.49, p)
	var cover := smoothstep(0.6, 0.95, p)
	var lead := shop.crew("slender", 3.75, 0.89, "rest", t, 67, -8, 24 - 23 * reach)
	lead.apron.visible = p < 0.19
	var palm := Vector3(-0.18, 1.49, 0.19).lerp(lead.to_local(Shop.HOOK), reach)
	lead.hands(palm, Vector3(0.19, 1.37 + 0.44 * reach, 0.25))
	if not lead.apron.visible:
		shop.prop("hanging", "", lead.to_global(palm))
	var ruth := shop.crew("ruth", -0.79, 0.02, "pack", t, 0, 0, 11)
	var height := 1.31 - 0.24 * cover
	ruth.hands(Vector3(-0.21, height, 0.56), Vector3(0.21, height, 0.56))
	shop.prop("master", "dough", Vector3(-0.79, 0.91, 0.55))
	var towel := shop.prop("towel", "towel", Vector3(-0.79, height - 0.036, 0.55))
	towel.scale = Vector3(1.62, 0.7, 1.19)
	shop.entry.door.rotation.y = -1.48
	if p < 0.59:
		shop.aim(Vector3(1.83, 1.46, 3.56), Vector3(3.98, 1.73, 1.13), 42)
		return 2.88
	shop.aim(Vector3(-0.12, 1.46, 1.91), Vector3(-0.77, 1.11, 0.59), 36)
	return 1.53
