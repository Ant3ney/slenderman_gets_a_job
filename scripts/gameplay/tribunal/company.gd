extends Node3D

const Actor := preload("res://scripts/gameplay/tribunal/performer.gd")
const Role := Actor.Role
const Craft := preload("res://scripts/gameplay/tribunal/craft.gd")

# X, Z marks from the audience. Entry order also determines the two stair lanes.
const VISITORS := {
	Role.HARLEQUIN: Vector2(-2.95, 2.8),
	Role.DIVER: Vector2(-5.5, 0.85),
	Role.SIGNAL: Vector2(-4.2, 1.8),
	Role.SHADE: Vector2(-1.55, 1.15),
	Role.MANTIS: Vector2(-0.4, 2.65),
	Role.ORACLE: Vector2(0.95, 1.35),
	Role.BINDING: Vector2(2.3, 2.38),
	Role.BRUTE: Vector2(3.85, 1.3),
	Role.BOAR: Vector2(5.36, 0.67),
}
const GALLERY := [Role.LION, Role.EGRET, Role.DRUM]
const SIDES: Array[int] = [-1, 1]
var cast: Array[Actor] = []


func _ready() -> void:
	for role in Role.values():
		var actor := Actor.new(role)
		add_child(actor)
		cast.append(actor)
		var width := 0.85 * actor.scale.x if role in GALLERY else 0.93
		Craft.ball(actor, Vector3(0, 0.012, 0), Vector3(width, 0.025, 0.58), Color("1d1721"))
	cast[Role.EGRET].position = Vector3(-3.65, 1.2, -1)
	cast[Role.DRUM].position = Vector3(3.65, 1.2, -1)
	perform(7, 0, 0, 0, 0, false)


func perform(shot: int, line: int, progress: float, phrase: float, seconds: float, reduced: bool) -> void:
	var motion := 0.24 if reduced else 1.0
	var accent := smoothstep(0.0, 0.21, phrase) * (1.0 - smoothstep(0.68, 1.0, phrase))
	if line == 0:
		accent = 0.0
	var mouth := smoothstep(0.0, 0.09, phrase) * (1.0 - smoothstep(0.85, 1.0, phrase))
	var voice := mouth * (0.64 + 0.23 * sin(seconds * 19.0) + 0.13 * cos(seconds * 11.0))
	if shot == 30 and line == 6:
		# The last word is sustained for nearly seven seconds on one vowel.
		var sustain := smoothstep(0.28, 0.33, phrase)
		voice = lerpf(voice, 0.93, sustain) * (1.0 - smoothstep(0.97, 1.0, phrase))
	_lead(shot, line, progress, seconds, accent, voice, motion)
	for performer in [cast[Role.EGRET], cast[Role.DRUM]]:
		if shot < 21:
			_sleep(performer, 0.0)
		else:
			var rise := 1.0
			if shot == 21 and line == 1:
				rise = smoothstep(0.0, 0.23, phrase)
			performer.power(minf(1.0, 0.34 + rise * 2.5))
			_company_pose(performer, shot, line, progress, seconds, accent, voice, motion)
			performer.head.rotation.x += (1.0 - rise) * 0.775
			performer.trunk.rotation.x += (1.0 - rise) * 0.22
	var order := 0
	for role in VISITORS:
		var member := cast[role]
		member.visible = shot >= 15
		if member.visible:
			var mark: Vector2 = VISITORS[role]
			if shot == 15 or (shot == 16 and progress < 0.97):
				_arrive(member, order, mark, shot, progress, seconds, motion)
			else:
				var formation := clampf((shot - 23 + progress) / 7.0, 0.0, 1.0)
				var x := mark.x * (1.0 - 0.057 * formation)
				if role == Role.HARLEQUIN:
					x += 0.258 * smoothstep(0, 1, formation)
				if role == Role.BRUTE:
					x -= 0.18 * smoothstep(0, 1, formation)
				member.position = Vector3(x, 0, mark.y + 0.26 * formation)
				member.trunk.position.y = 0.87
				for leg in member.legs:
					leg.position.y = 0.87
					leg.rotation.x = 0
				_company_pose(member, shot, line, progress, seconds, accent, voice, motion)
		order += 1


func _sleep(actor: Actor, wake: float) -> void:
	actor.rotation.y = 0
	actor.power(smoothstep(0.14, 0.34, wake))
	var low := 1.0 - smoothstep(0.35, 0.95, wake)
	var click := smoothstep(0.215, 0.25, wake) - smoothstep(0.35, 0.64, wake)
	actor.head.rotation = Vector3(0.695 * low - 0.098 * click, -0.18 * low, 0.158 * low)
	actor.trunk.rotation = Vector3(0.228 * low, 0, 0.065 * low)
	actor.jaw.rotation.x = 0.142 * low
	for joint in 2:
		actor.arms[joint].rotation = Vector3(0.123 * low, 0, SIDES[joint] * 0.066)
		actor.elbows[joint].rotation = Vector3(-0.096, 0, 0)
		actor.hands[joint].rotation = Vector3.ZERO


func _lead(shot: int, line: int, t: float, seconds: float, accent: float, voice: float, motion: float) -> void:
	var lion := cast[Role.LION]
	var step := 1.0 if shot > 12 else 0.0
	if shot == 12:
		step = smoothstep(0.025, 0.28, t)
	lion.position = Vector3(0, 1.2, -1.0 + 0.45 * step)
	lion.legs[0].rotation.x = -0.29 * sin(PI * step)
	lion.legs[1].rotation.x = 0.19 * sin(PI * step)
	if shot < 9:
		_sleep(lion, t if shot == 8 else 0.0)
		return
	lion.power(1.0)
	var singing := shot not in [18, 21, 23, 31]
	var yaw := 0.0
	var pitch := -0.041
	var lean := 0.0
	var tilt := 0.0
	var reach := Vector2(0.135, 0.135)
	var spread := Vector2(0.107, 0.107)
	match shot:
		9:
			yaw = lerpf(-0.68, 0.06, smoothstep(0.09, 0.75, t))
			pitch = lerpf(0.145, -0.152, smoothstep(0.37, 0.75, t))
			reach.x += smoothstep(0.43, 0.72, t) * 0.59
		10:
			yaw = 0.31
			pitch = -0.235 + accent * 0.121
			tilt = 0.09
		11:
			lean = 0.42 * (smoothstep(0.46, 0.54, t) - smoothstep(0.606, 0.659, t))
			pitch = lean * 0.5
			tilt = -0.114
			spread.y += lean
		12:
			var salute := smoothstep(0.04, 0.27, t) - smoothstep(0.52, 0.763, t)
			reach.x += 1.42 * salute
			spread.x += 0.635 * salute
			yaw = -0.379 * (1.0 - smoothstep(0.46, 0.788, t))
			pitch = 0.11 * accent
		13:
			pitch = 0.26 - 0.357 * smoothstep(0.19, 0.416, t)
			spread += Vector2.ONE * (smoothstep(0.186, 0.347, t) - smoothstep(0.53, 0.85, t)) * 1.055
			reach += spread * 0.5
		14:
			yaw = -1.15 + 2.3 * smoothstep(0.104, 0.44, t)
			tilt = 0.149 * sin(t * TAU)
		15, 16:
			var call := smoothstep(0, 0.122, t) if shot == 15 else 1.0 - smoothstep(0.04, 0.951, t)
			yaw = 1.15 * (1.0 - 0.86 * t if shot == 16 else 1.0)
			spread.y += 1.29 * call
			reach.y += 0.76 * call
		17, 18, 19:
			yaw = -0.782
			pitch = 0.301
			lean = 0.091 + (0.129 * smoothstep(0.41, 0.672, t) if shot == 17 else 0.129)
			if shot == 19:
				reach.x += 0.82 * smoothstep(0.03, 0.31, t)
				spread.x += 0.61
			elif shot == 17:
				spread.x += 0.478 * sin(PI * t)
		20:
			yaw = lerpf(-0.86, 0.54, smoothstep(0.076, 0.412, t)) * (1.0 - smoothstep(0.6, 0.94, t))
			pitch = 0.172
			spread += Vector2.ONE * 0.761 * sin(PI * t)
		21, 23:
			yaw = 0.59 * cos(t * PI)
			pitch = 0.219 if shot == 21 else -0.126
			lean = 0.087
		22:
			var left := smoothstep(0.13, 0.44, t) - smoothstep(0.543, 0.62, t)
			var right := smoothstep(0.564, 0.675, t) - smoothstep(0.75, 0.916, t)
			yaw = 0.924 * (right - left)
			pitch = 0.211
			reach += Vector2(left, right)
			spread += Vector2(left, right) * 0.83
		24:
			yaw = -0.443 * (1.0 - smoothstep(0.03, 0.34, t))
			reach.y += 1.29 * (smoothstep(0.11, 0.424, t) - smoothstep(0.71, 0.894, t))
			pitch = 0.05
		_:
			var crest := clampf((shot - 25 + t) / 5.0, 0, 1)
			spread = Vector2.ONE * (0.943 + crest * 0.714 + accent * 0.194)
			reach = Vector2.ONE * (0.443 + crest * 0.274)
			pitch = -0.128 + 0.17 * crest
			lean = 0.127 * crest
	var idle := motion * (1.0 - smoothstep(0.01, 0.244, t) if shot == 31 else 1.0)
	lion.trunk.rotation = Vector3(lean + 0.017 * sin(seconds * 2.4) * idle, yaw * 0.54, tilt * 0.41)
	lion.head.rotation = Vector3(pitch + accent * 0.073 * idle, yaw * 0.46, tilt * 0.59)
	lion.jaw.rotation.x = voice * 0.647 if singing else 0.0
	for i in 2:
		lion.arms[i].rotation = Vector3(-reach[i], 0, spread[i] * SIDES[i])
		lion.elbows[i].rotation = Vector3(-0.171 - 0.173 * accent, 0, 0)
		var curl := 1.072 * smoothstep(0.46, 0.537, t) if shot == 12 else 0.0
		lion.hands[i].rotation = Vector3(-curl, 0, 0.053 * SIDES[i])


func _arrive(actor: Actor, order: int, mark: Vector2, shot: int, t: float, seconds: float, motion: float) -> void:
	# The chamber and landing edits compress the climb while preserving file order.
	var lane := 1.0 if order % 2 else -1.0
	var rank := floorf(order / 2.0)
	var speed := 1.0
	var yaw := 0.0
	if shot == 15:
		var leave := 0.29 + 0.034 * order
		var move := smoothstep(leave, 1.13, t)
		var from := Vector3(7.5 + lane * (1.02 + fmod(rank * 0.843, 2.1)), -3.5, -11.32 - rank * 0.84)
		var to := Vector3(7.5 + lane * 0.58, -3.5, -7.48 - rank * 0.99)
		actor.position = from.lerp(to, move)
		yaw = -lane * 0.33
		speed = smoothstep(leave, leave + 0.076, t)
	elif t < 0.41:
		var z := -3.186 - order * 0.711 + 9.59 * t
		actor.position = Vector3(7.5 + lane * 0.572, clampf(z * 0.5, -3.5, 0), z)
		yaw = -0.801 * smoothstep(-0.42, 1.354, z)
	else:
		var entrance := clampf((t - 0.41) / 0.55, 0, 1)
		var route := Vector3(mark.x, 0.0, mark.y)
		var start := Vector3(minf(7.5, mark.x + 5.57), 0.0, mark.y)
		if order > 5:
			start = Vector3(7.5 - lane * 0.43, 0, -0.24 - 1.09 * (order - 6))
			var landing := Vector3(start.x, 0, mark.y)
			var approach := 0.244 + 0.192 * (order - 6)
			var leave_stair := clampf(entrance / approach, 0, 1)
			start = start.lerp(landing, leave_stair)
			start.y = minf(0.0, start.z * 0.5)
			yaw = -1.463 * smoothstep(0.75, 1.0, leave_stair)
			entrance = clampf((entrance - approach) / (1.0 - approach), 0, 1)
		else:
			yaw = -1.463
		actor.position = start.lerp(route, entrance * (1.46 - 0.46 * entrance))
		speed = 1.0 - smoothstep(0.743, 1.0, entrance)
		yaw = lerpf(yaw, -signf(mark.x) * 0.72, 1.0 - speed)
	var cycle := seconds * (10.3 if actor.role in [Role.BOAR, Role.BRUTE] else 12.06) + order * 1.82
	var stride := sin(cycle) * speed * (0.52 + 0.48 * motion)
	actor.trunk.position.y = 0.87 - absf(stride) * 0.048 * motion
	actor.rotation.y = yaw
	actor.trunk.rotation = Vector3(0.1 + 0.05 * speed, 0.071 * stride, -0.043 * stride)
	actor.head.rotation = Vector3(-0.217, 0.088 * stride, 0.06 * lane)
	actor.jaw.rotation.x = 0.0
	if actor.role == Role.HARLEQUIN:
		actor.jaw.rotation.x = 0.185 + 0.455 * sin(t * PI)
	for i in 2:
		var leg := actor.legs[i]
		leg.rotation.x = 0.428 * stride * SIDES[i]
		var lift := maxf(cos(cycle) * SIDES[i], 0.0) * speed * 0.15
		leg.position.y = 0.87 * cos(leg.rotation.x) + lift
		actor.arms[i].rotation = Vector3(-0.312 * stride * SIDES[i], 0, SIDES[i] * 0.086)
		actor.elbows[i].rotation = Vector3(-0.37, 0, 0)


func _company_pose(actor: Actor, shot: int, line: int, t: float, seconds: float, accent: float, voice: float, motion: float) -> void:
	var role := actor.role
	var side := signf(actor.position.x)
	var phase := role * 0.933
	var pulse := sin(seconds * 2.6 + phase) * motion
	var sing := shot == 21 or shot == 23 or (shot >= 25 and shot < 31)
	var turn := -side * 0.488
	var glance := -side * 0.286 + pulse * 0.115
	var tilt := 0.076 * cos(phase)
	var nod := -0.14
	var reach := 0.108
	var spread := 0.076
	var lean := 0.022
	var open := voice * 0.513 if sing else 0.0
	if shot == 20:
		glance += 0.57 * sin(PI * t) * cos(phase)
		if line == 2 and role == Role.MANTIS:
			open = 0.49 * accent
	elif shot == 21:
		turn *= 0.482
		glance = sin(t * TAU + phase) * 0.633
		tilt += 0.182 * sin(phase + t * PI)
		lean -= 0.147 * sin(PI * t)
		reach += 0.491 * accent * absf(cos(phase))
		spread += 0.328 * accent
	elif shot == 22:
		var answer := (role == Role.DIVER and line == 4) or (role == Role.BRUTE and line == 5)
		if answer:
			glance -= side * 0.646 * accent
			lean -= 0.17 * accent
			reach += 0.54 * accent
		var persuaded := smoothstep(0.689, 0.99, t)
		tilt *= 1.0 - persuaded
		turn *= 1.0 - 0.631 * persuaded
	elif shot == 23:
		var straighten := smoothstep(0.463, 0.536, t)
		turn *= 0.332 * (1.0 - straighten)
		glance *= 0.45
		lean = 0.152 - 0.214 * straighten
		nod = 0.062 - 0.181 * straighten
		reach = 0.235 + 0.51 * accent
		spread += 0.19 * straighten
		if line == 2 and side > 0 and role > Role.DRUM:
			actor.legs[0].rotation.x = -0.25 * accent
			actor.position.z += 0.079 * accent
	elif shot == 24:
		turn *= 1.0 - smoothstep(0.5, 1.0, t)
		glance *= 1.0 - smoothstep(0.5, 1.0, t)
	elif shot >= 25:
		var weight := clampf((shot - 25 + t) / 4.5, 0, 1)
		var rise := 1.0
		if shot == 25:
			var delay := role * 0.014
			rise = smoothstep(delay, delay + 0.103, t)
		turn = -side * 0.092
		glance = 0
		tilt = 0
		lean = (1.0 - rise) * 0.201 + 0.21 * weight
		nod = 0.091 - 0.22 * rise - 0.054 * accent
		reach = (0.348 + weight * 0.786 + 0.38 * accent) * rise
		spread = 0.157 + 0.116 * accent
		if shot == 27:
			if line == 1:
				turn += side * 0.22 * accent
				reach += 0.51 * accent
				spread += 0.62 * accent
			elif line == 2:
				lean -= 0.28 * accent
				nod -= 0.18 * accent
				reach -= 0.45 * accent
			else:
				turn += 0.26 * accent
		if shot == 28:
			turn -= 0.406 * (1.0 - smoothstep(0.246, 0.751, t))
	match role:
		Role.DIVER, Role.SIGNAL, Role.DRUM:
			nod += 0.12 * accent
			reach *= 0.831
			tilt *= 0.215
		Role.BOAR, Role.BRUTE:
			lean += 0.162
			nod -= 0.111
			spread *= 0.49
		Role.EGRET:
			spread += 0.891 * reach
		Role.SHADE:
			tilt += 0.31
			reach *= 0.381
			if shot < 21:
				turn *= smoothstep(0, 1.0, t)
		Role.ORACLE:
			var composed := shot < 23
			if composed:
				tilt = 0
				glance = 0
				pulse = 0
				lean = 0
		Role.BINDING:
			lean += 0.191
			tilt -= 0.238
		Role.MANTIS:
			lean += 0.32
			nod -= 0.28
			reach += 0.402
		Role.HARLEQUIN:
			if shot < 21:
				turn = 0.897
				glance = 0.152
				nod = -0.203
				tilt = 0.23
				open = 0.174
			if shot == 17 and line == 3:
				open += 0.523 * accent
			elif shot == 18:
				var shrug := smoothstep(0.02, 0.21, t) - smoothstep(0.63, 0.94, t)
				turn -= 0.32 * shrug
				glance = -0.081
				nod = 0.088 * shrug
				open = 0.272 + 0.436 * voice
				tilt = -0.292 * cos(PI * t)
				spread += 0.781 * smoothstep(0.21, 0.311, t)
				reach += 0.648 * accent
			elif shot == 19:
				open *= 1.0 - smoothstep(0.23, 0.738, t)
				tilt *= 1.0 - t
			elif sing:
				open = 0.226 + 0.428 * voice
				if line in [2, 5]:
					open += 0.109 * accent
			if shot >= 29:
				open = maxf(open, 0.658)
	if shot == 31:
		pulse *= 1.0 - smoothstep(0.0, 0.4, t)
	actor.rotation.y = turn
	actor.trunk.rotation = Vector3(lean + 0.024 * pulse, 0.041 * pulse, 0.042 * tilt)
	actor.head.rotation = Vector3(nod + 0.043 * pulse, glance, tilt)
	actor.jaw.rotation.x = open
	for i in 2:
		var bias := 1.0 + 0.22 * SIDES[i] * sin(phase)
		actor.arms[i].rotation = Vector3(-reach * bias, 0, spread * SIDES[i])
		actor.elbows[i].rotation = Vector3(-0.241 - 0.274 * reach, 0, 0)
		if role == Role.ORACLE and shot < 23:
			actor.elbows[i].rotation = Vector3(-1.447, 0, -SIDES[i] * 0.832)
	if shot >= 25:
		_chorus_gesture(actor, shot, t, accent)


func _chorus_gesture(actor: Actor, shot: int, t: float, accent: float) -> void:
	var weight := clampf((shot - 25 + t) / 4.5, 0.0, 1.0)
	var lift := 0.53 + 0.28 * weight + 0.19 * accent
	if shot == 25:
		lift *= smoothstep(0.0, 0.306, t)
	match actor.role:
		Role.DRUM:
			actor.elbows[0].rotation.x -= 0.94 * lift
			actor.elbows[1].rotation.x -= 0.43 * lift
		Role.HARLEQUIN:
			actor.arms[0].rotation.z -= 0.324 * lift
			actor.arms[1].rotation.z += 0.172 * lift
			actor.elbows[1].rotation.x -= 0.769 * lift
			actor.head.rotation.z += 0.182 * lift
		Role.DIVER:
			actor.arms[0].rotation.z += 0.228 * lift
			actor.elbows[0].rotation.x -= 1.86 * lift
		Role.SIGNAL:
			actor.arms[1].rotation.x -= 1.46 * lift
			actor.elbows[1].rotation.x += 0.52 * lift
			actor.arms[0].rotation.z += 0.251 * lift
		Role.SHADE:
			for elbow in actor.elbows:
				elbow.rotation.x -= 0.82 * lift
		Role.MANTIS:
			for i in 2:
				actor.arms[i].rotation.x += 0.95 * lift
				actor.arms[i].rotation.z += 0.176 * SIDES[i] * lift
				actor.elbows[i].rotation.x -= 1.231 * lift
		Role.ORACLE:
			for i in 2:
				actor.arms[i].rotation.x -= 0.991 * lift
				actor.arms[i].rotation.z += SIDES[i] * 0.227 * lift
		Role.BINDING:
			actor.elbows[0].rotation.x -= 1.68 * lift
			actor.arms[1].rotation.x += 0.795 * lift
		Role.BRUTE:
			for i in 2:
				actor.arms[i].rotation.z -= 0.349 * SIDES[i] * lift
				actor.elbows[i].rotation.x -= 0.82 * lift
		Role.BOAR:
			for i in 2:
				actor.arms[i].rotation.x += 0.617 * lift
				actor.arms[i].rotation.z -= 0.227 * SIDES[i] * lift
