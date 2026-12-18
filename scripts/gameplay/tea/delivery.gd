extends "res://scripts/gameplay/bakery/expression.gd"

const Sheet := preload("res://scripts/gameplay/tea/cue_sheet.gd")


func listen(mark: float, side: float, t: float, amount: float) -> void:
	if amount <= 0:
		return
	var at := Vector3(mark, 0, -0.32)
	var nod := 3.0 * sin(t * 2.05)
	if amount >= 1.0:
		actor.act(at, "listen", t, side * 16, side * 19, nod, 0, 1)
		return
	actor.position = actor.position.lerp(at, amount)
	actor.rotation.y = lerp_angle(actor.rotation.y, deg_to_rad(side * 16), amount)
	actor.head.rotation_degrees = actor.head.rotation_degrees.lerp(Vector3(nod, side * 19, 0), amount)
	actor.chest.rotation_degrees = actor.chest.rotation_degrees.lerp(Vector3(6, 0, 0), amount)
	var grip := Vector3(0.08, 1.697 if actor.tall else 1.081, 0.343)
	var a := actor.left.position - actor.left.basis.y * 0.067
	var b := actor.right.position - actor.right.basis.y * 0.067
	actor.hands(a.lerp(grip + Vector3(-0.09, -0.124, 0.023), amount), b.lerp(grip, amount))


func sing(n: int, line: int, seconds: float, voice: float) -> void:
	var row: Array = Sheet.LINES[line]
	var t: float = seconds - row[0]
	var phrase := line % 3
	var extent := 0.4 if n in [12, 18, 21, 22, 23, 24, 25, 26, 39] else 1.0
	var sign_x := -1.0 if actor.name == "ben" else 1.0
	var line_progress := clampf(t / (row[1] - row[0]), 0, 1)
	var arch := sin(line_progress * PI)
	var pulse := smoothstep(0, 0.23, t) - smoothstep(0.32, 0.87, t)
	var sway := sin(t * TAU / 3.05) * arch
	var accent := sign_x * extent * (1.0 if phrase != 1 else -1.0)
	var belt := n in [4, 6, 8, 13, 14, 20, 31, 34, 35, 38, 40]
	var sweep := 0.12 * sway + 0.15 * pulse
	var bow := 0.13 * pulse - (0.11 if belt else 0.04) * arch
	if actor.tall:
		actor.head.rotation.z += accent * (0.18 * arch + 0.11 * sway)
		actor.head.rotation.x += 0.14 * pulse - 0.05 * arch
	else:
		var smile := (0.92 if belt else 0.66) * extent
		var closed := belt and phrase == 2 and arch > 0.52
		close_eyes(closed)
		actor._eyes.scale.y *= 1.0 - 0.52 * pulse
		sing_note(0.59 + 0.39 * smile + 0.19 * voice, 0.13 + 0.24 * smile + 0.96 * voice)
		actor.head.rotation.z += accent * (0.135 * arch + 0.083 * pulse)
		actor.cap.rotation.z = accent * (0.14 * arch + 0.08 * pulse)
		if n == 3 and phrase == 0:
			actor.head.rotation.x -= 0.57 * arch
		elif belt and phrase == 2:
			actor.head.rotation.x -= 0.21 * arch
	# Keep the hands anchored to the counter and props as the shoulders turn.
	var a := actor.left.position - actor.left.basis.y * 0.067
	var b := actor.right.position - actor.right.basis.y * 0.067
	actor.chest.rotation += Vector3(bow * extent, sweep * accent, (0.08 * arch + 0.05 * sway) * accent)
	actor.hands(a, b)
