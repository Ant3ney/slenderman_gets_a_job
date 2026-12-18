extends Node3D

const Bass := preload("res://scripts/gameplay/night/petition.gd")
const Actor := preload("res://scripts/gameplay/tribunal/performer.gd")
const Lurker := preload("res://scripts/gameplay/night/lurker.gd")
const Showman := preload("res://scripts/gameplay/creed/showman.gd")
const Waltz := preload("res://scripts/gameplay/creed/waltz.gd")
const Sheet := preload("res://scripts/gameplay/creed/cue_sheet.gd")
const Timeline := preload("res://scripts/gameplay/creed/timeline.gd")

# Body scale, then x/z floor marks in the full company and the chorus line.
const RANKS := [
	["clown", 0.91, -1.8, -0.9, 0, 0],
	["chick", 0.9, 1.8, -0.9, 2.71, -2.48],
	["rabbit", 0.944, -3.55, -0.26, -2.72, -2.43],
	["fox", 0.898, 3.55, -0.26, 1.8, -0.84],
	["grunt", 0.827, -4.72, -2.22, -3.55, -0.26],
	["brute", 0.964, -2.71, -2.76, -1.8, -0.84],
	["bunker", 0.935, 2.71, -2.76, 3.55, -0.26],
	["alien", 1.023, 4.72, -2.22, 4.72, -2.22],
	["diver", 0.957, -0.94, -2.27, -0.94, -2.27],
	["flesher", 0.81, 0.94, -2.27, 0.94, -2.27],
	["growth", 0.893, -3.79, -4.48, -4.59, -3.08],
	["conductor", 1.13, 0, -4.09, 0, -4.1],
	["thorn", 1.09, 3.79, -4.48, 3.79, -4.48]
]
const WINGS := [
	Vector3(-3.44, 0, -4.4), Vector3(3.44, 0, -4.6),
	Vector3(-5.14, 0, -3.78), Vector3(5.14, 0, -3.87),
	Vector3(-5.37, 0, -5.86), Vector3(-3.79, 0, -6.62),
	Vector3(3.79, 0, -6.72), Vector3(5.37, 0, -5.92),
	Vector3(-2.18, 0, -5.95), Vector3(2.18, 0, -6.12),
	Vector3(-3.92, 0, -8.6), Vector3(0, 0, -8.15), Vector3(3.92, 0, -8.66),
]

var freddy := Bass.new()
var clown := Actor.new("clown")
var troupe: Array[Actor] = []
var _lead := Showman.new()
var _rim := ShaderMaterial.new()
var _shade := ShaderMaterial.new()
var _parts: Array[Array] = []
var _verse := -1


func build() -> void:
	freddy.dance = _lead
	add_child(freddy)
	for mark: Array in RANKS:
		var actor := clown if mark[0] == "clown" else Lurker.new(mark[0])
		actor.scale = Vector3.ONE * float(mark[1])
		actor.dance = Waltz.new()
		troupe.append(actor)
		add_child(actor)
		_parts.append(actor.find_children("*", "MeshInstance3D", true, false))
	_rim.shader = preload("res://scripts/gameplay/tribunal/finish.gdshader")
	_shade.shader = preload("res://scripts/gameplay/creed/wings.gdshader")
	for mesh: MeshInstance3D in freddy.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = _rim
	_add_shadows()


func _add_shadows() -> void:
	var texture := GradientTexture2D.new()
	texture.fill = GradientTexture2D.FILL_RADIAL
	texture.fill_from = Vector2(0.5, 0.5)
	texture.fill_to = Vector2(1.0, 0.5)
	texture.gradient = Gradient.new()
	texture.gradient.colors = PackedColorArray([Color(0, 0, 0, 0.66), Color(0, 0, 0, 0)])
	var shadow := StandardMaterial3D.new()
	shadow.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	shadow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shadow.albedo_texture = texture
	var ground := PlaneMesh.new()
	ground.size = Vector2(2.138, 1.391)
	ground.material = shadow
	for actor: Actor in get_children():
		var mesh := MeshInstance3D.new()
		mesh.mesh = ground
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mesh.position.y = 0.012
		actor.add_child(mesh)


func bear_face() -> Vector3:
	return freddy.head.to_global(Vector3(0, 0.021, 0.279))


func clown_face() -> Vector3:
	return clown.head.to_global(Vector3(0, -0.053, 0.285))


func play(verse: int, progress: float, time: float, z: float, beat: float, mouth: float,
		reduced_motion: bool) -> void:
	position.z = z
	var monster := verse == Timeline.INTRO and progress >= 0.44 and progress < 0.55
	monster = monster or (verse == Timeline.OUTRO and progress >= 0.16 and progress < 0.36)
	var company := verse in Sheet.CHORUS
	var together := verse in Sheet.JOINT
	var from_song := verse >= 1 and verse <= 32
	if from_song:
		beat -= roundf(Sheet.beat_at(Sheet.TIMES[6 * (verse - 1)]))
	if _verse != verse:
		var dark := verse in [Timeline.INTRO, 1, 17, Timeline.OUTRO, Timeline.OVERTURE]
		_rim.set_shader_parameter(&"kicker", 0.071 if dark else (0.284 if together else 0.198))
		_shade.set_shader_parameter(&"warm", 0.0 if dark or verse in [2, 3, 18, 19] else 1.0)
	var start := Vector3(-4.77, 0, -1.249) if company else Vector3.ZERO
	_lead.perform(freddy, start, verse, progress, time, beat,
		0.0 if monster or company else mouth, reduced_motion)
	for i in troupe.size():
		var actor := troupe[i]
		var cue := actor.dance as Waltz
		var at := _mark(i, verse, progress, company, together)
		if _verse != verse:
			var lit := company or together or verse in [Timeline.INTERLUDE, Timeline.BOW]
			lit = lit or (verse in [11, 26] and at.z >= -1.0)
			lit = lit or (i == 0 and verse in [Timeline.INTRO, Timeline.OUTRO])
			var shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			if lit:
				shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
			for part: MeshInstance3D in _parts[i]:
				part.material_override = _rim if lit else _shade
				part.cast_shadow = shadow
		var voice := mouth if company or together or (actor == clown and monster) else 0.0
		actor.visible = absf(at.x) < 12.96
		if not actor.visible:
			continue
		if from_song:
			_chorus(cue, i, at, verse, progress, beat, reduced_motion)
		elif verse in [Timeline.INTERLUDE, Timeline.BOW]:
			cue.step(beat, 0, reduced_motion, 0)
			_tableau(cue, i, at, 1.0)
			var bow := smoothstep(0.17, 0.38, progress) - smoothstep(0.55, 0.81, progress)
			cue.lean += bow * 19
			cue.nod += bow * 23
			var lower := smoothstep(0.35, 0.91, progress)
			cue.left = cue.left.lerp(Vector3(-0.59, 0.912, 0.11), lower)
			cue.right = cue.right.lerp(Vector3(0.59, 0.912, 0.11), lower)
			cue.left_wrist *= 1.0 - lower
			cue.right_wrist *= 1.0 - lower
		else:
			_wait(cue, i, at, verse, progress, time, reduced_motion)
		at.x += 0.146 * cue.shuffle * cue.sway * cue.energy
		var teeth := together and verse != 15 and progress >= 0.125 and progress < 0.25
		cue.pose(actor, at, voice * (0.89 + 0.11 * cos(i * 1.683)), teeth and not GamePrefs.reduced_effects)
	_verse = verse


func _exit(i: int, p: float) -> float:
	if i == 0:
		return clampf(inverse_lerp(0.366, 0.637, p), 0, 1) * 11.2
	return maxf(0, p - 0.014) * 33.2


func _mark(i: int, verse: int, p: float, company: bool, together: bool) -> Vector3:
	var mark: Array = RANKS[i]
	if company:
		return Vector3(mark[4], 0, mark[5])
	var at := Vector3(mark[2], 0, mark[3])
	if together or verse in [Timeline.INTERLUDE, Timeline.BOW]:
		return at
	if verse == Timeline.OUTRO:
		# Keep ranks in parallel until the arches. An equal arrival time
		# would send inner dancers through the backs of the outer row.
		at.x += _exit(i, p) * (1.0 if at.x > 0 else -1.0)
		at.z = lerpf(at.z, at.z * 0.74 + 1.656, smoothstep(4, 10.5, absf(at.x)))
		return at
	if i == 0 and verse == Timeline.INTRO:
		at.z -= 0.812 * (1 - smoothstep(0.145, 0.374, p))
		return at
	# The two answering duos trade places at matched cuts. Keep a clear
	# traveling lane in front of the other dancers on the side camera.
	if verse == 11 and i in [1, 2]:
		return Vector3(1.894 if i == 1 else -1.894, 0, -0.923)
	if verse == 26 and i in [0, 5]:
		return Vector3(-1.894 if i == 0 else 1.894, 0, -0.923)
	var shade := 0.0
	if verse in [Timeline.INTRO, 1, 17, Timeline.OVERTURE]:
		shade = 1
	if verse in [2, 18]:
		shade = 1 - smoothstep(0.08, 0.74, p)
	at = WINGS[i]
	at.z -= 2.36 * shade
	if verse == Timeline.OVERTURE and i == 0:
		at = Vector3(-1.8, 0, -0.9).lerp(at, smoothstep(0.0, 0.717, p))
	return at


func _wait(c: Waltz, i: int, at: Vector3, verse: int, p: float, t: float, reduced: bool) -> void:
	var breathe := 0.0 if reduced else sin(t * 1.9 + i * 2.4)
	var turn := -signf(at.x)
	var leave := verse == Timeline.OUTRO
	var distance := _exit(i, p) if leave else 0.0
	if verse == Timeline.OVERTURE and i == 0:
		distance = 6.0 * smoothstep(0.0, 0.717, p)
	var walk := smoothstep(0.0, 0.77, distance)
	if not leave:
		walk *= 1.0 - smoothstep(5.25, 6.0, distance)
	c.step(distance / 0.59, walk, reduced, 0.59 * walk)
	c.yaw = turn * lerpf(14, -80 if leave else 34, walk)
	c.look = turn * 12 * (1.0 - walk)
	c.lean = 7 + 2 * breathe
	c.nod = 6 + 2.4 * breathe
	c.tilt = 8 * cos(i * 0.923)
	if i == 0 and verse != Timeline.OVERTURE:
		c.yaw += 26 * (1 - walk)
		c.look += 15 * (1 - walk)
		var query := smoothstep(0.049, 0.174, p) - smoothstep(0.329, 0.397, p) if leave else 0.0
		var wait := 0.0 if leave else smoothstep(0.066, 0.19, p) - smoothstep(0.489, 0.595, p)
		c.tilt += 19 * (query + wait)
		c.nod -= 14 * (query + wait)
		c.right = c.right.lerp(Vector3(0.56, 1.388, 0.709), query)
		c.right_wrist.z += 1.84 * query


func _chorus(c: Waltz, i: int, at: Vector3, verse: int, p: float, beat: float, reduced: bool) -> void:
	var front := at.z >= -1.0
	var duo := verse in [11, 26] and front
	var side := signf(at.x)
	var phase := 0.0 if front else 3.0 * (i % 2) + 0.054 * i
	var height: float = RANKS[i][1]
	var strength := 1.0 if front else 0.495
	if verse in [1, 2, 17, 18]:
		strength *= 0.214 if verse in [1, 17] else 0.81
	c.step(beat + phase, strength, reduced, 0.25 / height)
	var weight := c.energy
	var character := sin(i * 2.41)
	c.yaw = -side * (8.0 if front else 17.0)
	c.lean = 6 + 4 * character
	c.tilt = 9 * character + 7 * c.sway * weight
	c.nod = -4 + c.pulse * 4 * weight
	c.roll += 0.073 * weight * c.sweep * (1.0 + 0.41 * character)
	c.stance = 0.25 + 0.06 * absf(character)
	var step := c.sweep * weight
	var raise := 0.73 + 0.27 * c.accent
	var spread := 0.0
	c.left.z -= 0.357 * step
	c.right.z += 0.357 * step
	c.left.y += maxf(0, -step) * 0.47
	c.right.y += maxf(0, step) * 0.47
	if not front and verse not in Sheet.CHORUS and verse not in Sheet.JOINT:
		c.look = -side * 19
		c.shuffle = 0.46
		c.kick = 0.38
		c.open(0.284 * weight * raise, 1.735, 0.976)
	elif verse in [4, 20]:
		# Stomp and flourish. The shoulder follows the heel by one beat.
		c.kick = 0.651
		c.bend = 0.141 * smoothstep(0.0, 1.0, c.accent) * weight
		c.roll += 0.17 * weight * sin(PI * (c.bar - 0.333))
		spread = 0.417 + 0.429 * cos(TAU * (c.bar - 0.666))
	elif verse in [7, 23, 24]:
		c.shuffle = 1.0
		c.swivel = 0.814
		c.kick = 0.71
		var turn := smoothstep(0.458, 0.568, p) - smoothstep(0.62, 0.731, p)
		c.yaw += side * turn * 46 * weight
		c.look -= side * turn * 22
		c.twist += 0.217 * step
		spread = 0.542 + 0.447 * smoothstep(0.579, 0.748, p)
	else:
		c.kick = 1 if duo or verse in Sheet.JOINT else 0.763
		c.swivel = 0.67
		c.shuffle = 1.0 if duo else 0.48
		c.twist += 0.104 * step
		var wave := p - 0.009 * absf(at.x)
		var turn := smoothstep(0.23, 0.314, wave) - smoothstep(0.343, 0.465, wave)
		c.yaw += side * 58 * weight * turn
		c.look -= side * turn * 29
		spread = 0.72 + 0.27 * c.accent
	if i in [6, 7]:
		c.bend += 0.21
		c.lean += 16
		c.nod += 9
	if i in [5, 6, 8]:
		c.roll += 0.127 * step
		c.kick *= 0.63
	if i == 0:
		c.tilt += 14 * c.sway * weight
		c.lean -= 9
	c.open(clampf(spread, 0, 1), 1.77 + 0.227 * character, 1.02 / height)
	c.left.y += 0.374 * step
	c.right.y -= 0.374 * step
	c.left_wrist.z -= 0.446 * c.pulse * weight
	c.right_wrist.z += 0.446 * c.pulse * weight
	if verse in [16, 32]:
		_tableau(c, i, at, smoothstep(0.681, 0.777, p))


func _tableau(c: Waltz, i: int, at: Vector3, amount: float) -> void:
	var move := 1.0 - amount
	c.yaw = lerpf(c.yaw, -6 * at.x, amount)
	c.look = lerpf(c.look, 2 * at.x, amount)
	c.nod = lerpf(c.nod, -7, amount)
	c.tilt = lerpf(c.tilt, 5 * signf(at.x), amount)
	c.lean = lerpf(c.lean, 2, amount)
	c.bend *= move
	c.hips *= move
	c.roll *= move
	c.twist *= move
	c.energy *= move
	c.stride *= move
	c.stance = lerpf(c.stance, 0.387, amount)
	c.open(amount, 1.943 + 0.273 * cos(i * 1.7), 0.984)
	c.left_wrist.z -= 0.56 * amount
	c.right_wrist.z += 0.56 * amount
