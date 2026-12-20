extends RefCounted

const Court := preload("res://scripts/gameplay/courtroom/court.gd")
const Justice := preload("res://scripts/gameplay/courtroom/justice.gd")
const Accuser := preload("res://scripts/gameplay/confrontation/accuser.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Uniform := preload("res://scripts/gameplay/march/uniform.gd")
const Watchers := preload("res://scripts/gameplay/truth/watchers.gd")
const FREDDY := Vector3(1.12, 0, 7.44)
const OFFICER := Vector3(5.64, 0, 2.115)

var accuser: Accuser
var _court: Court
var _solo := preload("res://scripts/gameplay/truth/testimony.gd").new()
var _watchers := Watchers.new()
var _letter: Node3D
var _lids: Array[Node3D] = []
var _fists: Array[Node3D] = []
var _cloth: Array[Node3D] = []


func build(court: Court) -> void:
	_court = court
	accuser = court.freddy.accuser
	_solo.build(accuser)
	_watchers.build(court)
	_uniform()
	_mask()
	var paper := Kit.new()
	paper.box(Vector3.ZERO, Vector3(0.39, 0.009, 0.31), Color("#f4daab"))
	for i in 7:
		var width := 0.17 if i in [0, 6] else 0.3
		paper.box(Vector3(-0.15 + width * 0.5, 0.005, i * 0.032 - 0.103),
			Vector3(width, 0.001, 0.006), Color("#87604d"))
	_letter = paper.build(court.judge)


func torso() -> Vector3:
	return accuser.chest.to_global(Vector3(0, 0.31, 0.045))


func play(c: Dictionary) -> void:
	_solo.play(c)
	_watchers.play(c)
	_judge(c)
	_freddy(c)
	_gust(c)


func _uniform() -> void:
	# The commander had cleared the rail on J2. Keep that last mark for the hearing.
	var man := _court.witnesses.officer
	man.show()
	man.position = OFFICER
	man.rotation.y = deg_to_rad(-86)
	man.walk(0, 0, 0)
	man.chest.rotation = Vector3.ZERO
	man.head.rotation = Vector3.ZERO
	for i in 2:
		var s := i * 2 - 1
		man.reach(i, Vector3(s * 0.051, 1.213 + 0.046 * s, -0.421), 0,
			Vector3(-0.26, -0.84 * s, -1.26 * s))
		var wool: Color = Uniform.DRAB[0]
		var hem := Kit.new()
		for j in 4:
			var start := Vector3((j * 0.082 - 0.16) * s, -0.026, 0.093 - 0.025 * j * j)
			var end := Vector3((j * 0.101 - 0.16) * s, -0.319, 0.135 - 0.032 * j * j)
			var width := Vector3(0.055 * s, 0, -0.026 * j)
			var col := wool.lightened(0.048 * (j % 2))
			hem.quad(start - width, end - width, end + width, start + width, col, Kit.CLOTH)
			hem.quad(start + width, end + width, end - width, start - width, col, Kit.CLOTH)
		_cloth.append(hem.build(man.chest, Vector3(0.186 * s, 0.035, 0.136)))
		var strap := Kit.new()
		strap.box(Vector3.DOWN * 0.169, Vector3(0.072, 0.338, 0.025), Uniform.LEATHER, Kit.CLOTH)
		strap.box(Vector3.DOWN * 0.317, Vector3(0.079, 0.014, 0.028), Uniform.BUCKLE)
		_cloth.append(strap.build(man.chest, Vector3(0.295 * s, 0.526, 0.263)))
		var lapel := Kit.new()
		lapel.box(Vector3(0, -0.085, 0), Vector3(0.132, 0.164, 0.031), wool.lightened(0.146),
			Kit.CLOTH, Vector3(0, 0, -0.35 * s))
		_cloth.append(lapel.build(man.chest, Vector3(0.136 * s, 0.702, 0.201)))


func _gust(c: Dictionary) -> void:
	var wind := Watchers.force(c, OFFICER)
	for i in 2:
		var s := i * 2 - 1
		var r := 0.0 if c.motion else sin(c.time * 20.7 + 1.81 * i) * 0.34 + sin(c.time * 12.11) * 0.18
		_cloth[i * 3].rotation = Vector3(-0.14 + wind * (0.94 + r), 0, s * (0.08 + wind * (1.03 - r)))
		_cloth[i * 3 + 1].rotation = Vector3(0.12 - wind * (1.33 + r), 0, s * (0.07 + wind * (1.24 + r)))
		_cloth[i * 3 + 2].rotation = Vector3(-0.55 - wind * (1.51 - r), s * wind, s * r * wind)


func _mask() -> void:
	var bear := _court.freddy
	var brown: Color = bear.Costume.PALETTE.bear
	for i in 2:
		var side := 2 * i - 1
		var lid := Kit.new()
		lid.box(Vector3.ZERO, Vector3(0.221, 0.078, 0.046), Color("#1a101c"), Kit.CLOTH)
		_lids.append(lid.build(bear.head, Vector3(0.146 * side, 0.161, 0.394)))
		var fist := Kit.new()
		fist.oval(Vector3(0, -0.046, 0), Vector3(0.159, 0.161, 0.127), brown, 7)
		for j in 4:
			var knuckle := Vector3((j - 1.5) * 0.068, -0.127, 0.067)
			fist.rod(knuckle, knuckle + Vector3(0, -0.043, -0.158), 0.048, brown)
		fist.rod(Vector3(-0.114 * side, -0.031, 0.115), Vector3(0.017 * side, -0.137, 0.078),
			0.062, brown, 0.05)
		_fists.append(fist.build(bear))


func _freddy(c: Dictionary) -> void:
	var bear := _court.freddy
	var pre: bool = c.act == "pre"
	var q: float = (c.line + c.phase) if c.act == "song" else (40 if c.act == "out" else -1)
	var upright := smoothstep(2.85, 4.92, c.time) if pre else 1.0
	var front := smoothstep(23.12, 26.79, c.time) if pre else 1.0
	var nod := sin(PI * smoothstep(4.17, 4.83, c.line + c.phase)) if pre else 0.0
	var pride := smoothstep(3.24, 4.48, c.time) if pre else 1.0 - smoothstep(20, 20.16, q)
	var unsure := smoothstep(17.32, 19.61, q) - smoothstep(20, 20.22, q)
	var startle := smoothstep(20, 20.16, q) - smoothstep(23, 23.07, q)
	var fury := smoothstep(23, 23.07, q)
	var hands_tense := smoothstep(20.04, 20.29, q) - smoothstep(22.89, 23.15, q)
	var hands_clench := smoothstep(23.03, 23.29, q)
	var snap := sin(PI * smoothstep(23, 23.19, q))
	var composure := sin(PI * smoothstep(23.22, 23.76, q)) + sin(PI * smoothstep(28.94, 29.88, q))
	if c.act == "out":
		composure = sin(PI * smoothstep(1, 1.81, c.line + c.phase))
	var crouch := fury * (0.62 + 0.19 * smoothstep(29, 32, q) + 0.19 * smoothstep(37, 39, q))
	crouch -= 0.58 * composure
	var wind := Watchers.force(c, FREDDY)
	var tremor := 0.0 if c.motion else 0.016 * sin(c.time * 24) * fury + 0.036 * sin(c.time * 8.6) * wind
	var brace := wind * (1 - 0.67 * fury)
	var chest := 31 - 35 * upright + 13 * unsure - 20 * brace - 6 * startle + 34 * crouch + 14 * snap
	var chin := 31 - 36 * upright + 16 * nod - 5 * wind + 11 * unsure + 11 * startle + 16 * fury + 8 * snap
	var yaw := 228 + 82 * upright - 144 * front
	var turn := 47 - 11 * upright - 37 * front
	var tilt := -7 + 15 * upright - 4 * front - 6 * unsure - 9 * startle - 9 * fury + 7 * wind
	var hand := Vector3(-0.242, 1.462, 0.491).lerp(Vector3(-0.161, 1.211, 0.528), upright)
	var offer := Vector3(1.264, 1.289, 0.567).lerp(Vector3(0.165, 1.153, 0.517), upright)
	offer.y += 0.146 * sin(PI * upright)
	hand = hand.lerp(Vector3(-0.615, 1.697, 0.409), brace)
	offer = offer.lerp(Vector3(0.917, 0.962, 0.261), brace)
	hand = hand.lerp(Vector3(-0.512, 1.311, 0.524), hands_tense)
	offer = offer.lerp(Vector3(0.634, 1.119, 0.484), hands_tense)
	hand = hand.lerp(Vector3(-0.508 - tremor, 0.831 + composure * 0.62, 0.461), hands_clench)
	offer = offer.lerp(Vector3(0.647, 0.799 - tremor, 0.467), hands_clench)
	var bend := 0.217 * (1 - upright) + 0.137 * brace + 0.11 * snap + 0.279 * crouch
	bear.pose(FREDDY, yaw, chest, turn, chin, tilt, 0, hand, offer, 0, Vector2.ZERO, bend)
	bear.arms[0].end.rotation = Vector3(-1.119 + upright * 0.66, 0.52 * brace, -0.85 + 1.74 * upright)
	bear.arms[1].end.rotation = Vector3(-0.44 * upright, -0.23, 1.643 - 2.45 * upright)
	bear._index.rotation.x = -0.96 * maxf(hands_tense, hands_clench)
	bear._thumb.rotation.z = 0.68 * hands_clench
	bear.eyes.scale.y = 1 + 0.21 * startle - 0.39 * fury - 0.07 * pride
	bear.eyes.position = Vector3(0.017 * (1 - front) * upright, 0.016 * fury, 0)
	bear.jaw.position.y = -0.22 + 0.024 * fury + 0.008 * pride
	for i in 2:
		var side := i * 2 - 1
		_lids[i].visible = pride + fury > 0.05
		_lids[i].position.y = 0.18 - (0.035 + side * 0.011) * pride - 0.066 * fury
		_lids[i].rotation.z = side * (0.29 - 0.46 * pride + 0.19 * fury)
		var paw := bear.arms[i].end
		paw.visible = hands_clench < 0.66
		paw.scale.y = 1 - 0.45 * hands_clench
		_fists[i].visible = not paw.visible
		_fists[i].position = paw.position
		_fists[i].rotation = Vector3(-0.36, 0.75 * side, -0.23 * side)


func _judge(c: Dictionary) -> void:
	var judge := _court.judge
	var q: float = c.line + c.phase
	var wind := Watchers.force(c, Justice.BENCH)
	var guard := Watchers.force(c, Justice.BENCH, 0.36, 1.41)
	var lean := -11 * wind
	var turn := 0.0
	var nod := 0.0
	var indicate := 0.0
	var ready := 0.0
	var record := 0.0
	var tap := 0.0
	var brow := -0.15
	match c.act:
		"pre":
			lean += 17 * smoothstep(9.58, 11.43, c.time) - 12 * smoothstep(2, 3, q)
			indicate = 0.47 * sin(PI * smoothstep(2, 3.2, q)) + sin(PI * smoothstep(9, 10.69, q))
			turn += 54 * smoothstep(10.27, 10.92, q) - 33 * sin(PI * smoothstep(6, 7.52, q))
			brow -= 0.13 * sin(PI * smoothstep(9.72, 11.43, c.time))
		"song":
			turn = 48 - 38 * sin(PI * smoothstep(23, 24.7, q)) - 37 * sin(PI * smoothstep(28, 29.41, q))
			lean += 13 * sin(PI * smoothstep(16.42, 20.2, q))
			ready = smoothstep(-0.7, 0.47, q) - smoothstep(10, 11, q)
			ready += sin(PI * smoothstep(28.07, 29.18, q)) * (1 - guard)
			nod += 23 * ready * (0.5 + 0.5 * cos(1.22 * q))
			brow += 0.47 * smoothstep(20, 23.4, q)
		"out":
			turn = 46 - 40 * smoothstep(0.77, 1.38, q) + 41 * smoothstep(2.6, 3.32, q)
			turn -= 81 * smoothstep(6, 6.43, q) - 75 * smoothstep(6.93, 7.36, q)
			turn -= 58 * smoothstep(9.24, 10.57, q)
			record = smoothstep(9.54, 10.23, q) - smoothstep(13.16, 13.82, q)
			lean += 12 * sin(PI * smoothstep(1.6, 3.03, q))
			nod = 22 * record * (1 - smoothstep(11.5, 12.52, q))
			if c.line in [2, 14]:
				tap = smoothstep(0, 0.38, c.elapsed) - smoothstep(0.38, 0.50, c.elapsed)
				tap += 0.134 * sin(PI * smoothstep(0.5, 0.65, c.elapsed))
			brow = 0.36
	judge.pose(Justice.BENCH, 0, 1, lean, turn, nod - lean, Vector3.ZERO, 0, Vector2.ZERO, c.time)
	judge.hem.position = judge._chest.position
	judge.hem.scale = Vector3(1 + wind * 0.42, 0.54, 1 + wind * 0.49)
	judge.hem.rotation.z = 0.24 * wind
	judge._cup.position = judge.to_local(Justice.SAUCER)
	judge.smile.hide()
	var voice: float = c.voice if c.role == "Judge" else 0.0
	judge._mouth.scale = Vector3(1 + voice * 0.14, 0.136 + voice, 1)
	judge._eyes.scale.y *= 1 - 0.49 * guard
	judge.gavel.rotation = Vector3(-0.93 * tap, 0, 0)
	judge.gavel.position = judge.to_local(Justice.BLOCK) + Vector3(0.074, 0.423, -0.057) * tap
	var right := judge.gavel.position - judge.gavel.basis.z * 0.255
	var left := Vector3(0.32, 1.066, 0.339).lerp(Vector3(0.716, 1.36, 0.49), indicate)
	judge.pen.rotation.x = -1.57 + ready * 1.36
	judge.pen.position = judge.to_local(Justice.PEN).lerp(Vector3(0.126 + 0.065 * sin(7.6 * c.time), 1.013, 0.554), ready)
	left = left.lerp(judge.pen.position + Vector3(0.057, 0.08, -0.06), ready)
	_letter.position = Vector3(0, 1.011, 0.547).lerp(Vector3(0.14, 1.092, 0.52), record)
	_letter.rotation.x = -0.65 * record
	left = left.lerp(_letter.position + Vector3(0.188, 0, -0.035), record)
	left = left.lerp(Vector3(0.21, 1.457, 0.323), guard)
	for i in 2:
		var s := 2 * i - 1
		judge.brows[i].rotation.z = s * brow
		var limb := judge._limbs[i]
		var wrist := (right if i == 0 else left) - Vector3(0.032 * s, 0.014, 0.068)
		var shoulder := judge._chest.transform * Vector3(s * 0.291, 0.491, 0)
		judge._bend(limb.sleeve, limb.cuff, shoulder, wrist, Vector3(s, -1, -0.71), 0.317)
		limb.palm.position = wrist
		limb.palm.rotation = Vector3(-1.51 - guard * i, 0.38 * s, -0.22 * s)
		limb.fingers.rotation.z = 1.17 if i == 0 else -0.23 - 0.86 * ready
