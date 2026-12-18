extends "res://scripts/gameplay/bakery/expression.gd"

var _flour: Node3D


func prepare() -> void:
	reset()
	if actor.tall:
		return
	actor._eyes.scale.x = 1.0
	actor._smile.scale = Vector3.ONE
	if _flour:
		_flour.hide()


func _dust_cheeks() -> void:
	if not _flour:
		var dust := Kit.new()
		for i in 19:
			var x := sin(i * 12.35) * 0.149
			var y := 0.124 + 0.018 * cos(7 * i)
			var z := 0.192 - absf(x) * 0.38
			dust.oval(Vector3(x, y, z), Vector3.ONE * (0.007 + 0.004 * (i % 3)),
				Color("#fff6df"), 5)
		_flour = dust.build(actor.head)
	_flour.show()


# Change the silhouette from the hips up without sliding the hands off a prop.
func lean(pitch: float, twist: float, roll: float) -> void:
	var a := actor.left.position - actor.left.basis.y * 0.067
	var b := actor.right.position - actor.right.basis.y * 0.067
	actor.chest.rotation_degrees += Vector3(pitch, twist, roll)
	actor.hands(a, b)


func react(shot: String, t: float, beat: float, line: int, speaking: bool) -> void:
	var glance := sin(beat * PI * 0.5)
	var nod := sin(beat * PI)
	var surprise := 0.0
	var proud := 0.0
	var worry := 0.0
	match shot:
		"s02", "s04", "s05", "s12", "rt08", "rt09":
			var watch := 1.0 - smoothstep(1.1, 2.3, fmod(t, 4.8))
			actor.head.rotation_degrees += Vector3(-34 * watch, -15 * watch, -7 * watch)
			worry = watch * 0.6 if shot in ["s02", "s04"] else 0.0
		"s03":
			surprise = smoothstep(0.45, 1.81, t) if line <= 5 else 0.0
			worry = 1.0 if line in [6, 7] else 0.0
		"s13", "s17", "s23", "s29", "s30", "rt03", "rt12", "r15":
			proud = 0.7 + 0.3 * nod
			actor.head.rotation.z -= 0.14
			if shot == "s23":
				actor.head.rotation.x += 0.43 * (1.0 - smoothstep(1.4, 4.0, t))
		"s14", "r01":
			surprise = 1.0 - smoothstep(0.8, 2.6, t)
			actor.head.rotation_degrees += Vector3(-20, 30 * glance, 8 * glance) * surprise
		"s16":
			surprise = smoothstep(2.07, 2.57, t) - smoothstep(3.0, 4.1, t)
			worry = smoothstep(3.2, 4.0, t)
			if t > 2.6:
				_dust_cheeks()
				close_eyes(t < 3.15 or (t > 3.38 and t < 3.63))
				actor.head.rotation_degrees += Vector3(-23, -14, -11) * smoothstep(3.2, 4.6, t)
		"s19", "s20", "s21", "s22":
			surprise = smoothstep(0.45, 0.96, t) - smoothstep(1.8, 3.4, t) if shot == "s19" else 0.0
			worry = (1.0 - smoothstep(2.0, 5.5, t)) if shot == "s22" else 1.0
			actor.head.rotation.z -= 0.19 * worry
			if shot == "s22":
				proud = 1.0 - worry
				actor.head.rotation.x -= 0.93 * proud
		"s24", "s24a", "s25", "s25a", "s27", "s27a", "s28", "s28a", "r14", "r14a", "r14b":
			proud = 1.0
			actor.head.rotation.x -= 0.24 + 0.08 * nod
			close_eyes(shot in ["s28a", "r14b"] and t > 0.43)
		_:
			if shot.begins_with("r") and not shot.begins_with("rt"):
				proud = 0.55 + 0.37 * glance
				actor.head.rotation.x -= 0.19 + 0.12 * nod
				actor.head.rotation.z += 0.15 * glance
	if not speaking:
		actor._smile.visible = surprise < 0.3
		actor._smile.scale = Vector3(1.0 + 0.35 * proud, 1.0 + 0.62 * proud, 1.0)
		actor._mouth.scale.x = 1.0 - 0.29 * surprise + 0.35 * proud
		if worry > 0.4:
			actor._smile.scale.y = -1.0
	actor._eyes.scale.x += 0.58 * surprise
	actor._eyes.scale.y *= 1.0 + 0.23 * surprise - 0.31 * proud
	actor.head.rotation.x += 0.15 * worry - 0.09 * surprise
	lean(7 * worry - 12 * surprise - 4 * proud, -7 * surprise, 6 * surprise + proud * glance * 6)


func chorus(role: String, action: String, beat: float, strength: float, voice: float, hold: float) -> void:
	var side := -1.0 if role in ["ruth", "nora", "slender"] else 1.0
	var wave := sin(beat * PI * 0.5)
	var bounce := cos(beat * PI)
	var up := 0.5 + 0.5 * bounce
	var open := action in ["cheer", "present", "wave"]
	var sway := lerpf(wave, side * 0.86, hold) * strength
	var accent := lerpf(up, 1.0, hold) * strength
	var turn := 12 * sway
	var bow := -6.0 * accent
	if not actor.tall:
		if voice > 0.05:
			sing_note(0.87 + 0.36 * voice, 0.12 + 1.36 * voice)
		close_eyes((up > 0.74 and role in ["nora", "june"]) or (hold > 0.8 and role == "tomas"))
		actor.cap.rotation.z = -0.17 * sway
		actor.head.rotation_degrees += Vector3(-7 - 13 * accent, 6 * sway, 9 * sway)
	else:
		actor.head.rotation_degrees += Vector3(-9 * accent, -13 * sway, 11 * sway)
	if not open:
		lean(bow, turn * 0.6, 7 * sway)
		return
	var a := actor.left.position - actor.left.basis.y * 0.067
	var b := actor.right.position - actor.right.basis.y * 0.067
	actor.chest.rotation_degrees += Vector3(bow, turn, 11 * sway)
	match role:
		"slender":
			# One hand cues the crew, the other carries the following downbeat.
			var arc := sway * (1.0 - hold)
			var reach := 0.89 + 0.14 * strength
			var height := 1.93 + 0.43 * accent + 0.12 * hold
			var lift := lerpf(1.93 - 0.33 * arc, 2.11, hold)
			a = Vector3(-lerpf(0.69, reach, hold), lift, 0.44 - 0.21 * hold)
			b = Vector3(reach, height + 0.45 * arc + 0.13 * hold, 0.33)
		"ruth":
			a = Vector3(-0.44, 1.0, 0.21)
			b = Vector3(0.51 + 0.11 * sway, 1.58 + 0.39 * accent, 0.24)
		"nora":
			a = Vector3(-0.46, 1.33 + 0.52 * accent, 0.18)
			b = Vector3(-0.06, 1.29, 0.28)
		"tomas":
			a = Vector3(-0.64, 1.29 + 0.42 * accent, 0.43)
			b = Vector3(0.67, 1.34 + 0.34 * accent, 0.43)
		"ben":
			a = Vector3(-0.39 + 0.16 * sway, 1.63 + 0.32 * accent, 0.26)
			b = Vector3(0.48, 1.07 + 0.19 * up, 0.22)
		"june":
			a = Vector3(-0.58, 1.54 + 0.23 * sway, 0.25)
			b = Vector3(0.53, 1.36 + 0.37 * accent, 0.18)
	actor.hands(a, b)
