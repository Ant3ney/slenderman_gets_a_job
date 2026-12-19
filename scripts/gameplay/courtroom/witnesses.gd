extends Node3D

const Soldier := preload("res://scripts/gameplay/march/soldier.gd")
const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const STAND := Vector3(3.15, 0.32, -0.045)
const ENTRY := Vector3(0, 0, -0.045)

var officer := Soldier.new(0)
var squad: Array[Soldier] = []
var tomas := Worker.new("tomas")
var ben := Worker.new("ben")


func build() -> void:
	add_child(officer)
	officer.rifle.hide()
	officer.scrape.show()
	for id: int in [1, 3, 5, 7]:
		var guard := Soldier.new(id)
		guard.rifle.hide()
		add_child(guard)
		squad.append(guard)
	add_child(tomas)
	add_child(ben)
	ben.scale = Vector3(1.17, 1.04, 1.05)


func play(c: Dictionary) -> void:
	var q: float = c.line + c.phase
	officer.visible = c.act == "M" or (c.act == "J2" and q < 11.96)
	if officer.visible:
		_command(c, q)
	for i in squad.size():
		var guard := squad[i]
		guard.visible = officer.visible and not c.memory
		if guard.visible:
			_escort(guard, i, c, q)
	_baker(tomas, true, c, q)
	_baker(ben, false, c, q)


func _command(c: Dictionary, q: float) -> void:
	var entering: bool = c.act == "M"
	var enter := smoothstep(2.13, 2.79, q) if entering else 1.0
	var retreat := 0.0 if entering else smoothstep(10.11, 11.0, q)
	var depart := 0.0 if entering else smoothstep(11, 12, q)
	var approach := clampf(c.act_time / 9.41, 0, 1) if entering else 1.0
	var place := ENTRY
	place.z += 14.7 * (1 - approach)
	place.x = STAND.x * enter + 2.49 * retreat
	place.y = 0.32 * smoothstep(1.1, 1.86, place.x)
	place.y *= 1 - smoothstep(0.58, 0.84, retreat)
	place.z += 2.16 * depart
	var steady := smoothstep(0.78, 1, enter) * (1 - smoothstep(0, 0.22, retreat))
	var mouth: float = c.jaw if c.role == "Commander" else 0.0
	var direction := -7.0
	if entering:
		direction = 180 - 90 * smoothstep(1.97, 2.17, q) - 97 * smoothstep(2.44, 2.72, q)
	else:
		direction += 97 * (smoothstep(0, 0.33, retreat) - smoothstep(0.77, 1.0, retreat))
	officer.position = place
	officer.rotation.y = deg_to_rad(direction)
	officer.walk((14.7 - place.z + place.x) / 0.64, 1 - steady, mouth, 0, 0.21 * sin(2.3 * c.time))
	officer.head.rotation.x -= 0.037 * mouth
	var clasp := smoothstep(0.21, 0.91, c.act_time) if entering else 1.0
	for i in 2:
		var side := 2 * i - 1
		var hand := Vector3(side * 0.908, 1.72, 0.315).lerp(Vector3(side * 0.051, 1.213 + 0.046 * side, -0.421), clasp)
		hand.x += side * 0.429 * sin(PI * clasp)
		officer.reach(i, hand, 0, Vector3(-0.26, -0.84 * side, -1.26 * side))


func _escort(man: Soldier, i: int, c: Dictionary, q: float) -> void:
	var side := 2 * (i % 2) - 1
	var pair := floorf(i / 2.0)
	var start := Vector3(0.557 * side, 0, 15.83 + pair * 1.51)
	var at := Vector3(0.614 * side, 0, 1.83 + pair * 1.02)
	var entering: bool = c.act == "M"
	var progress := clampf(c.act_time / (9.36 + 0.38 * pair), 0, 1) if entering else 1.0
	var split := smoothstep(2.11, 2.73, q - 0.1 * pair) if entering else 1.0
	var leave := 0.0 if entering else smoothstep(10.27, 11.81, q)
	man.position = start.lerp(at, progress)
	man.position.x += side * ((3.83 + pair * 0.15) * split + 0.47 * leave)
	man.position.z += leave * 0.17
	man.rotation.y = PI - side * (1.51 * split + PI * smoothstep(0.02, 0.55, leave))
	man.walk(c.beat, 0.83 * (1 - smoothstep(0.69, 1, split) + sin(PI * leave)), 0)
	for j in 2:
		man.reach(j, Vector3((2 * j - 1) * 0.091, 1.213, -0.401))


func _baker(actor: Worker, quick: bool, c: Dictionary, q: float) -> void:
	if c.memory and c.act != "B":
		actor.hide()
		return
	var seat := Vector3(2.01 if quick else 2.91, 0, 6.67)
	var pos := STAND + Vector3.RIGHT * (-0.56 if quick else 0.56)
	var yaw := -157.0
	var turn := 0.0
	var nod := 0.0
	var energy := 0.0
	var action := "rest"
	var part: int = c.part
	actor.seated = 0.0
	var voice: bool = c.role == "Both" or c.role == ("Tomas" if quick else "Ben")
	var jaw: float = c.jaw if voice else 0.0
	var pulse := sin(PI * c.beat)
	var beat := 0.5 + 0.5 * sin(TAU * c.beat)
	if c.act == "B":
		var accent := sin(c.phase * PI)
		var effort := 1.0 if voice else 0.34
		effort *= 0.58 if c.motion else 1.0
		var bounce := (0.071 * beat if quick else -0.021 * pulse) * effort
		pos.y += bounce
		pos.x += pulse * effort * 0.069
		yaw = (-13 if quick else -22) + pulse * (14 if quick else 4)
		turn = (19 * pulse if quick else -9 * beat) + (0 if voice else (47 if quick else -32))
		nod = -3.81 + effort * (10 * beat if quick else 4 * pulse)
		action = "present" if voice else "listen"
		energy = 0.41 * effort
		if c.line == 3 and part == 0:
			action = "surprise" if quick else "listen"
		if c.line == 4 and part == 2:
			action = "bow" if quick else "present"
			energy = 0.93 * accent
		if c.line == 7 and part == 2:
			action = "cheer" if quick else "present"
			energy = 1.0
	elif c.act in ["F", "O"]:
		turn = -27 if quick else -41
		yaw = -6 if quick else -21
		action = "surprise" if c.act_time < 1.51 else "listen"
		energy = 0.41
	else:
		actor.seated = 1.0
		pos = seat
		if c.act == "P08":
			actor.seated = 1 - smoothstep(0.12, 0.4, q) + smoothstep(3.55, 3.93, q)
		elif c.act == "J2":
			var path := clampf((q - (14.43 if quick else 14.77)) / (1.79 if quick else 2.19), 0, 1)
			actor.seated = 1 - smoothstep(0, 0.12, path)
			if quick:
				actor.seated -= 0.41 * (smoothstep(11, 11.32, q) - smoothstep(11.43, 11.96, q))
			var mark := Vector3(1.0 if quick else 1.27, 0, 6.1)
			pos = seat.lerp(mark, smoothstep(0, 0.23, path)).lerp(ENTRY + mark * Vector3.RIGHT, smoothstep(0.23, 0.73, path))
			pos = pos.lerp(STAND + Vector3.RIGHT * (-0.56 if quick else 0.56), smoothstep(0.73, 1, path))
			yaw -= 195 * smoothstep(0.61, 1, path)
			turn = 18 * sin(PI * c.beat)
			action = "walk"
			energy = 1.0 - actor.seated if path < 0.99 else 0.0
	actor.act(pos, action, c.time, yaw, turn, nod, jaw, energy)
	actor.cap.hide()
	actor.apron.hide()
	actor._smile.visible = c.act == "B" and jaw < 0.18
	if c.act == "B":
		_duet(actor, quick, c, beat)


func _duet(baker: Worker, quick: bool, c: Dictionary, beat: float) -> void:
	var right := Vector3(-0.21, 1.046, 0.571)
	var left := Vector3(0.27, 1.034, 0.578)
	var across := smoothstep(0.05, 0.65, c.phase)
	var snap := sin(PI * c.phase)
	match c.line:
		1:
			if quick:
				right += Vector3(-0.524, 0.536, -0.302) * across
				left += Vector3(0.123, 0.711, -0.351) * snap
		2:
			if not quick:
				left = Vector3(0.599, 1.214 + 0.371 * snap, 0.164)
				right += Vector3(-0.112, 0.32 * beat, -0.093)
		3:
			if quick:
				right += Vector3(-0.274, 0.363 * beat, -0.269)
				left = Vector3(0.261 + 0.391 * across, 1.242 + 0.491 * across, 0.286)
		4:
			if not quick:
				if c.part == 2:
					right = Vector3(-0.681, 1.413, 0.126)
					left = Vector3(0.764, 1.403, 0.151)
				else:
					right = Vector3(-0.217, 1.088 + 0.22 * beat, 0.562)
					left = Vector3(0.211, 1.093 + 0.22 * beat, 0.576)
		5:
			if quick:
				left = Vector3(0.27 * across, 1.29, 0.472)
				right = Vector3(-0.48, 1.421 + 0.34 * snap, 0.32)
		6:
			if not quick and c.part == 0:
				left = Vector3(0.246 + 0.36 * across, 1.631, 0.092)
				right = Vector3(-0.291 - 0.35 * across, 1.12 + 0.39 * across, 0.312)
			if not quick and c.part == 1:
				right.x -= 0.44 * across
				left.x -= 0.44 * across
		7:
			if c.part == 0:
				right = Vector3(-0.794, 1.34, 0.425)
				left = Vector3(0.327, 1.011 + 0.66 * across, 0.241)
			elif c.part == 1:
				left.y += 0.23 * beat
				right.y += 0.23 * beat
			else:
				right = Vector3(-0.701, 1.914, 0.174) if quick else Vector3(-0.325, 1.326, 0.438)
				left = Vector3(0.505, 1.826, 0.231) if quick else Vector3(0.851, 1.376, 0.191)
	baker.hands(right, left)
