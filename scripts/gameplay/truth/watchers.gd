extends RefCounted

const Court := preload("res://scripts/gameplay/courtroom/court.gd")
const Gallery := preload("res://scripts/gameplay/courtroom/gallery.gd")
const Witnesses := preload("res://scripts/gameplay/courtroom/witnesses.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Wave := preload("res://scripts/gameplay/truth/pressure.gd")
const DEFENSE := Vector3(-2.44, 0, 4.35)
const ELI := Vector3(-2.12, 0, 6.69)
const STAFF := [Vector3(-2.99, 0, 6.68), Vector3(2.01, 0, 6.67), Vector3(2.91, 0, 6.67)]

var _gallery: Gallery
var _arms: Array[Node3D] = []
var _tie: Node3D
var _crew: Array[Worker] = []


func build(court: Court) -> void:
	_gallery = court.gallery
	_crew = [_gallery.ruth, court.witnesses.tomas, court.witnesses.ben]
	for i in _gallery.seats.size():
		_spectator(i)
	var silk := Kit.new()
	silk.box(Vector3.DOWN * 0.147, Vector3(0.061, 0.295, 0.013), Color("#191523"), Kit.CLOTH)
	silk.triangle(Vector3(-0.031, -0.294, 0), Vector3(0, -0.321, 0), Vector3(0.031, -0.294, 0), Worker.SUIT)
	_tie = silk.build(_gallery.slender.chest, Vector3(0, 0.753, 0.177))


func _spectator(i: int) -> void:
	# Trial's seated figures have both arms baked into their coats. Keep each head,
	# seat, costume and scale, but give each sleeve a pivot at the shoulder.
	var actor := _gallery.seats[i] as MeshInstance3D
	var row := roundi((actor.position.z - 6.7) / 1.48)
	var skin := Color(Gallery.FACES[(i * 3 + row) % Gallery.FACES.size()])
	var wool := Color(Gallery.SHIRTS[(i * 7 + row * 3) % Gallery.SHIRTS.size()])
	var coat := Kit.new()
	coat.lathe(Vector3.ZERO, [Vector3(-0.19, 0.272, 0.184), Vector3(0.16, 0.239, 0.14),
		Vector3(0.459, 0.339, 0.166), Vector3(0.54, 0.187, 0.128)], 7, wool, Kit.CLOTH)
	coat.rod(Vector3.UP * 0.5, Vector3.UP * 0.657, 0.098, skin)
	coat.triangle(Vector3(0, 0.256, 0.162), Vector3(-0.093, 0.552, 0.131),
		Vector3(0.093, 0.552, 0.131), Worker.LINEN, Kit.CLOTH)
	for s: int in [-1, 1]:
		coat.box(Vector3(s * 0.125, -0.29, 0.114), Vector3(0.186, 0.457, 0.235), Worker.SUIT)
		var arm := Kit.new()
		var elbow := Vector3(s * 0.065, -0.288, 0.087)
		var hand := Vector3(-s * 0.13, -0.336, 0.372)
		arm.rod(Vector3.ZERO, elbow, 0.11, wool, 0.092, Kit.CLOTH)
		arm.rod(elbow, hand, 0.103, wool, 0.068, Kit.CLOTH)
		arm.oval(hand, Vector3(0.089, 0.079, 0.115), skin, 5)
		_arms.append(arm.build(actor, Vector3(s * 0.251, 0.445, 0)))
	actor.mesh = coat._surface.commit()


static func force(c: Dictionary, at: Vector3, delay := 0.0, rise := 0.87) -> float:
	return Wave.wind_at(c.waves, at, delay, rise)


func play(c: Dictionary) -> void:
	var q: float = c.line + c.phase
	var intro: bool = c.act == "pre"
	var out := q if c.act == "out" else 0.0
	var song := q if c.act == "song" else (-1.0 if intro else 40.0)
	var rear := 1 - smoothstep(1, 1.83, q) if intro else 0.0
	var look := smoothstep(23.04, 23.43, song) - smoothstep(23.73, 24.28, song)
	_slender(c, rear, song, out)
	_eli(c, rear, look, song, out)
	_staff(c, rear, look, out)
	_officials(c, out)
	for i in _gallery.seats.size():
		var seat := _gallery.seats[i]
		var s := signf(seat.position.x)
		var shift := sin(7.29 * i)
		var lag := 0.13 * (1 + shift)
		var wind := force(c, seat.position, lag * 0.56)
		var chatter := smoothstep(14.86 + lag, 15.31 + lag, out) - smoothstep(16, 16.45, out)
		var swivel := 0.92 * s * rear + 0.31 * shift * chatter
		var crane := 0.0 if not intro else sin(PI * smoothstep(8 + i * 0.17, 23, c.time))
		seat.rotation = Vector3(0.026 - (0.30 + 0.083 * shift) * wind + 0.14 * crane,
			PI + s * 0.18 - 0.22 + swivel, wind * (0.19 * shift - 0.13))
		_gallery.faces[i].rotation = Vector3(-0.062 + 0.28 * wind + chatter * (0.3 + shift * 0.19),
			s * (0.19 + 0.66 * rear) + shift * (0.12 + 0.62 * chatter) + 0.51 * s * look,
			0.19 * shift * wind)
		for j in 2:
			var arm := _arms[2 * i + j]
			var early := (i + j) % 2 == 1
			var delay := lag + (0.16 if early else 0.49)
			var lift := force(c, seat.position, delay, 1.14 if early else 1.42)
			var tilt := -1.36 + 0.29 * sin(3.71 * i + 2.2 * j)
			if not early and i % 3 == 0:
				tilt *= 0.47
			arm.rotation = Vector3(tilt * lift, 0, shift * lift * 0.41)


func _slender(c: Dictionary, rear: float, song: float, out: float) -> void:
	var man := _gallery.slender
	var wind := force(c, DEFENSE)
	var lift := 1.0 - smoothstep(4.97, 6.69, c.time) if c.act == "pre" else 0.0
	var look := smoothstep(1, 1.37, song) - smoothstep(2.17, 2.83, song)
	look += smoothstep(20.05, 21.47, song) - smoothstep(22.64, 24.04, song)
	if c.act == "pre":
		look += smoothstep(6.56, 7.46, c.line + c.phase) - smoothstep(9.45, 10.25, c.line + c.phase)
	var rise := smoothstep(17.06, 17.69, out)
	var turn := smoothstep(17.39, 18, out)
	var leave := clampf(out - 19, 0, 1)
	var at := DEFENSE.lerp(Vector3(-1.32, 0, 4.82), turn)
	at = at.lerp(Vector3(-0.54, 0, 10.76), leave)
	var accepted := smoothstep(13.02, 13.81, out) - smoothstep(16.73, 17.43, out)
	var shame := 19 + 19 * lift - 22 * look - 13 * rear + 17 * wind + 9 * accepted
	shame += 11 * sin(PI * smoothstep(18.42, 18.97, out)) + 7 * sin(PI * smoothstep(19.11, 19.83, song))
	var yaw := 152 - 43 * rear - 122 * turn - 23 * smoothstep(18.83, 19.14, out)
	var glance := -24 - 43 * rear + 62 * lift + 28 * turn
	man.chest.rotation.z = wind * 0.15
	man.pose(at, yaw, 1 - rise, 9 + 15 * wind + 5 * accepted, glance, shame, Vector3.ZERO, 0,
		Worker.walk(turn, 1) + Worker.walk(leave, 4), c.time)
	man.apron.hide()
	man.show()
	_tie.rotation = Vector3(-wind * 1.16, 0, wind * (1.1 + (0.0 if c.motion else 0.36 * sin(19 * c.time))))
	if rise < 1:
		var release := Vector3.FORWARD * 0.44 + Vector3.UP * (0.14 + 0.26 * sin(PI * rise))
		man.hands(Vector3(-0.305 - 0.121 * wind, 0.942, 0.59) + release * rise,
			Vector3(0.26 - 0.051 * accepted, 0.945 + 0.061 * wind, 0.642) + release * rise)
	for limb in man._limbs:
		limb.fingers.scale.z = 1 + wind * 0.26


func _eli(c: Dictionary, rear: float, look: float, song: float, out: float) -> void:
	var eli := _gallery.eli
	var wind := force(c, ELI) * (1 - 0.55 * smoothstep(36.34, 37.86, song))
	var glance := 0.0 if c.act != "pre" else sin(PI * smoothstep(6.72, 8.16, c.time))
	var rise := smoothstep(16.88, 17.36, out)
	var approach := smoothstep(17.18, 17.77, out)
	var follow := clampf(out - 19, 0, 1)
	var at := ELI.lerp(Vector3(-0.43, 0, 6.32), approach)
	at = at.lerp(Vector3(0.31, 0, 10.35), follow)
	var listen := rear * smoothstep(2.14, 6.67, c.time)
	var yaw := 152 + 9 * rear - 51 * listen + 57 * approach - 202 * smoothstep(18.89, 19.14, out)
	var turn := -14 - 36 * rear - 12 * listen + 66 * glance + 51 * look + 17 * approach - 11 * follow
	var nod := -8 - 5 * rear + 0.76 * maxf(song - 29, 0) + 17 * wind - 8 * look
	nod += 22 * smoothstep(9.9, 11.72, out) - 43 * approach + 27 * follow
	eli.chest.rotation.z = -wind * 0.19
	eli.pose(at, yaw, 1 - rise, 5 - 21 * wind, turn, nod, Vector3.ZERO, 0,
		Worker.walk(approach, 1.5) + Worker.walk(follow, 4), c.time)
	eli.show()
	eli.apron.hide()
	eli._smile.hide()
	eli._eyes.position.x = 0.011 * (glance - rear + 1.4 * look)
	eli._eyes.scale.y *= 1 + 0.27 * look + 0.18 * rear - 0.48 * wind
	eli._mouth.scale.y = 1 + (5.4 * c.voice if c.role == "Eli" else 0.0)
	eli.head.rotation.z += 0.12 * smoothstep(10, 13, out)
	_shield(eli, c, 0.0, 1.0 - 0.39 * smoothstep(36.34, 37.86, song))


func _shield(actor: Worker, c: Dictionary, delay := 0.0, strength := 1.0) -> void:
	# Blend from the current arm pose so the wrist and fingers stay continuous at contact.
	for i in 2:
		var lift := strength * force(c, actor.position, delay + (0.17 if i == 0 else 0.49),
			1.17 if i == 0 else 1.43)
		if lift <= 0.0:
			continue
		var side := float(2 * i - 1)
		var limb := actor._limbs[i]
		var guard := Vector3(0.007, 1.31, 0.254) if i == 0 else Vector3(0.221, 1.233, 0.317)
		var wrist := limb.palm.position.lerp(guard, lift)
		wrist.z += sin(PI * lift) * 0.084
		var shoulder := actor.chest.transform * Vector3(side * 0.284, actor._height - 0.06, 0.0)
		actor._bend(limb.sleeve, limb.cuff, shoulder, wrist, Vector3(side * 0.75, -0.81, -0.59), 0.317)
		limb.palm.position = wrist
		limb.palm.rotation.x -= 0.82 * lift


func _staff(c: Dictionary, rear: float, look: float, out: float) -> void:
	for i in _crew.size():
		var baker := _crew[i]
		var pos: Vector3 = STAFF[i]
		if c.act == "pre" and i > 0 and c.time < 13:
			_return_to_bench(baker, i, pos, c.time)
			continue
		var wind := force(c, pos, i * 0.053)
		var stand := smoothstep(17 + i * 0.11, 17.75 + i * 0.11, out)
		var follow := smoothstep(18.57 + i * 0.21, 20, out)
		var s := signf(pos.x)
		pos.x = lerpf(pos.x, s * (0.41 + 0.69 * i), smoothstep(0, 0.75, follow))
		pos.z -= stand * 0.33
		if i == 0:
			pos.z += 1.66 * smoothstep(0.56, 1, follow)
		var yaw := 165 + s * 24 + (29 + 30 * s) * rear + (-148 if i == 0 else 126) * follow
		baker.seated = 1 - stand
		baker.act(pos, "walk", c.time, yaw, 29 * s * (rear + look), -7 + 14 * wind + 17 * stand,
			0, sin(PI * follow))
		baker.apron.hide()
		baker.cap.hide()
		baker._smile.hide()
		baker.chest.rotation.x -= 0.31 * wind
		_shield(baker, c, 0.08 * i)


func _return_to_bench(baker: Worker, i: int, seat: Vector3, time: float) -> void:
	var path := clampf((time - 2.56 - 0.69 * (i - 1)) / 9.58, 0, 1)
	var start := Witnesses.STAND + Vector3.RIGHT * (i * 1.12 - 1.68)
	var pos := start.lerp(Witnesses.ENTRY + Vector3.RIGHT * (0.77 + 0.28 * i), smoothstep(0, 0.24, path))
	pos = pos.lerp(Vector3(0.89, 0, 6.16), smoothstep(0.24, 0.77, path))
	pos = pos.lerp(seat, smoothstep(0.77, 0.97, path))
	var yaw := (-6 if i == 1 else -21) - 66 * sin(PI * smoothstep(0, 0.29, path))
	yaw += 19 * smoothstep(0.14, 0.27, path) + 212 * smoothstep(0.69, 1, path)
	var turn := (-27 if i == 1 else -41) + 67 * smoothstep(0, 0.53, path)
	baker.seated = smoothstep(0.91, 1, path)
	baker.act(pos, "listen" if path == 0 else "walk", time, yaw, turn, -6 * path, 0,
		0.41 if path == 0 else 0.86 * sin(PI * path))
	baker.cap.hide()
	baker.apron.hide()
	baker._smile.hide()


func _officials(c: Dictionary, out: float) -> void:
	var clerk := _gallery.clerk
	var wind := force(c, Vector3(-4.12, 0, -0.16))
	var guard_hand := force(c, Vector3(-4.12, 0, -0.16), 0.34, 1.32)
	var oath := 0.0
	if c.act == "pre":
		oath = smoothstep(10.74, 11.3, c.line + c.phase)
	elif c.act == "song":
		oath = 1 - smoothstep(0, 0.52, c.line + c.phase)
	var writing := (1 - smoothstep(0.11, 0.61, wind)) * (1 - oath)
	if c.act == "out":
		writing *= smoothstep(0.16, 0.79, out)
	clerk.act(Vector3(-4.12, 0, -0.16), "rest", c.time, 0, 17 + 29 * wind + 31 * oath,
		18 * writing - 6 * wind - 11 * oath,
		c.voice if c.role == "Clerk" else 0.0, 0)
	clerk._smile.hide()
	_gallery.pen.position = Vector3(-4.13 + 0.103 * writing * sin(8.3 * c.time), 0.895, 0.326)
	clerk.hands(clerk.to_local(_gallery.pen.position) + Vector3(-0.043, 0.081, -0.079),
		Vector3(0.211, 0.91, 0.52).lerp(Vector3(0.23, 1.42, 0.28), guard_hand))
	for i in 2:
		var counsel := _gallery.counsel[i]
		var s := 2 * i - 1
		counsel.act(Vector3(4.19 * s, 0, 4.34), "rest", c.time, 148 + 19 * s, 17 * s, 0, 0, 0)
		counsel._smile.hide()
		counsel.apron.hide()
		_shield(counsel, c, 0.11 * i)
	var guard := _gallery.bailiff
	var advance := smoothstep(0.63, 2.15, out)
	var position := Vector3(5.8, 0, 3.7).lerp(Vector3(3.22, 0, 5.12), advance)
	guard.act(position, "walk", c.time, -76 + 32 * advance, 0, 0, 0, sin(PI * advance))
	guard.apron.hide()
	guard._smile.hide()
	var brace := force(c, position, 0.075)
	guard.chest.rotation.x -= 0.12 * brace
	_shield(guard, c, 0.14)
