extends Node3D

const Actor := preload("res://scripts/gameplay/tribunal/performer.gd")
const House := preload("res://scripts/gameplay/tribunal/theatre.gd")
const LipSync := preload("res://scripts/gameplay/tribunal/lip_sync.gd")
const Sheet := preload("res://scripts/gameplay/tribunal/cue_sheet.gd")
const BAND := ["rabbit", "chick", "fox"]
const CAST := ["clown", "growth", "diver", "flesher", "alien", "grunt", "brute", "bunker", "thorn", "conductor"]
const STATURE := [0.887, 0.804, 0.811, 0.77, 0.987, 0.763, 0.876, 0.97, 1.06, 0.954]
const MARKS := [
	Vector3(1.17, 0, 1.514), Vector3(-4.055, 0, 2.34), Vector3(-2.988, 0, 1.621),
	Vector3(-1.935, 0, 2.447), Vector3(4.33, 0, 3.831), Vector3(3.508, 0, 2.692),
	Vector3(2.572, 0, 1.774), Vector3(4.84, 0, 1.803), Vector3(-4.876, 0, 1.045),
	Vector3(5.36, 0, 0.71)
]
const FINAL := [
	Vector3(-1.61, 0, 2.639), Vector3(-4.63, 0, 1.984), Vector3(1.65, 0, 2.51),
	Vector3(2.59, 0, 2.89), Vector3(4.75, 0, 1.68), Vector3(-3.52, 0, 2.582),
	Vector3(-2.72, 0, 2.127), Vector3(3.53, 0, 2.44), Vector3(-6.08, 0, 0.868),
	Vector3(6.09, 0, 0.91)
]
const STAGE := Vector3(-0.535, 0.624, -0.98)
const WINGS := 130.065
const TITLE := 206.0

var house := House.new()
var band := Node3D.new()
var company := Node3D.new()
var lead := Actor.new("bear")
var wings: Array[Actor] = []
var guests: Array[Actor] = []
var markers := PackedFloat64Array()
var _dancers: Array[Actor] = [lead]
var _t: float
var _pulse: float
var _beat: float
var _accent: float
var _final: float
var _crescendo: float
var _red: float
var _costumes := ShaderMaterial.new()


func _ready() -> void:
	add_child(house)
	add_child(band)
	add_child(company)
	band.add_child(lead)
	for id: String in BAND:
		var player := Actor.new(id)
		player.scale = Vector3.ONE * 0.928
		wings.append(player)
		band.add_child(player)
	for i in CAST.size():
		var guest := Actor.new(CAST[i])
		guest.scale = Vector3.ONE * STATURE[i]
		guests.append(guest)
		company.add_child(guest)
	_dancers.append_array(wings)
	_dancers.append_array(guests)
	var finish := ShaderMaterial.new()
	finish.shader = preload("res://scripts/gameplay/tribunal/finish.gdshader")
	_costumes.shader = finish.shader
	for mesh: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if not mesh.material_override:
			mesh.material_override = finish if house.is_ancestor_of(mesh) else _costumes


func frame(t: float, cue: Sheet.Cue, singers: int, mouth: float, fade: float) -> void:
	var count := _music_beat(t)
	_t = minf(t, TITLE)
	_pulse = sin(PI * cue.phrase_progress(_t)) if t < TITLE and cue.line > 0 else 0.0
	_accent = 0.0
	if cue.line > 0 and t < TITLE:
		var hit := _t - cue.verified_start_seconds
		_accent = smoothstep(0.0, 0.211, hit) - smoothstep(0.384, 0.863, hit)
	_beat = smoothstep(0, 0.188, _t - cue.verified_start_seconds) * _pulse
	_final = smoothstep(174.305, 175.624, t)
	_crescendo = _final * 0.47 + smoothstep(185.315, 188.14, t) * 0.294 + smoothstep(197.62, 200.245, t) * 0.236
	_red = smoothstep(197.62, 205.92, t)
	_dance(t, count)
	company.visible = t >= 87.115
	var solo := mouth if singers & LipSync.FREDDY else 0.0
	var choir := mouth if singers & LipSync.COMPANY else 0.0
	_bear(solo, cue)
	_band(choir)
	if company.visible:
		for i in guests.size():
			_guest(i, mouth if i == 0 and singers & LipSync.PENNYWISE else choir)
	var hero := guests[0].position
	if t >= 118.935 and t < 120.175 or t >= 146.565 and t < 147.955:
		hero = guests[2].position
	if t >= 120.175 and t < 121.5:
		hero = guests[4].position
	if t >= 92.695 and t < 93.93 or t >= 147.955 and t < 148.915:
		hero = guests[6].position
	var key := smoothstep(Sheet.LEAD_WAKES_SECONDS, 16.419, t)
	_costumes.set_shader_parameter(&"kicker", (0.055 + 0.24 * key + 0.21 * smoothstep(63, WINGS, t)
		+ 0.58 * _crescendo) * (1.0 - fade))
	house.frame(t, lead.position, hero, key, smoothstep(WINGS, WINGS + 0.231, t),
		_crescendo, _red, fade, count)


func _music_beat(t: float) -> float:
	if markers.size() < 2:
		return t / 0.46
	var next := clampi(markers.bsearch(t), 1, markers.size() - 1)
	return next - 1 + clampf(inverse_lerp(markers[next - 1], markers[next], t), 0.0, 1.0)


func _dance(t: float, count: float) -> void:
	# Return to the title pose between the kick line and the orchestral encore.
	var dance := smoothstep(174.305, 176.915, t) - smoothstep(204.57, TITLE, t)
	dance += smoothstep(206.618, 208.62, t) - smoothstep(216.953, 217.888, t)
	dance += smoothstep(218.485, 220.022, t) - smoothstep(227.162, 227.835, t)
	var energy := dance * (0.32 + 0.68 * _crescendo)
	var kicks := smoothstep(188.0, 193.655, t)
	var flight := clampf(inverse_lerp(227.5, Sheet.FINAL_CHORD, t), 0, 1)
	var bend := smoothstep(227.162, 227.402, t) - smoothstep(227.402, 227.55, t)
	bend += smoothstep(228.03, 228.18, t) - smoothstep(228.18, 228.55, t)
	for dancer in _dancers:
		dancer.dance.sample(dancer.role, count, energy, kicks)
		dancer.dance.jump = 1.59 * flight * (1.0 - flight)
		dancer.dance.bend = 0.167 * bend


func _bear(mouth: float, cue: Sheet.Cue) -> void:
	var wake := smoothstep(Sheet.LEAD_WAKES_SECONDS + 0.321, 17.421, _t)
	var ready := smoothstep(16.756, 18.224, _t)
	var step := smoothstep(23.55, 26.546, _t)
	var advance := smoothstep(163.21, 168.7, _t)
	var step_out := smoothstep(16.031, 17.47, _t)
	var at := STAGE + Vector3(0, 0, 0.734 * step_out + 0.105 * step)
	at = at.lerp(Vector3(-0.214, 0.623, 0.973), advance)
	at += Vector3(0.214, 0.221, 0.218) * _final
	house.podium.position = Vector3(at.x, at.y - 0.004, 1.193)
	house.podium.visible = advance > 0.0
	var walk := _stride(step_out, 1) + _stride(step, 1) + _stride(advance, 2)
	var yaw := -6.0 + 11.0 * step
	var turn := 3.8 * sin(_t * 1.12) * ready
	var lift := ready
	var lean := 9.0 - 7.0 * wake + 4.3 * _pulse
	var nod := lerpf(25.0, -4.0, wake) + 2.2 * _beat
	var tilt := -12.0 * (1.0 - smoothstep(15.625, 15.982, _t)) - 3.1 * wake * sin(_t * 1.79)
	var reach := 0.0
	var raise := 0.0
	var point := 0.0
	match cue.shot_id:
		9:
			turn -= (1.0 - step) * (8.0 + 11.0 * _beat)
			reach = smoothstep(23.55, 24.577, _t)
			raise = smoothstep(25.105, 28.444, _t) * 0.317
		10:
			turn -= 23.0
			nod -= 7.0
			reach = 0.53
		11:
			var bow := smoothstep(46.58, 47.296, _t) - smoothstep(47.945, 48.72, _t)
			lean += bow * 28.0
			nod += bow * 41.0
			reach = bow
		12:
			reach = 1.0 - smoothstep(57.65, 58.915, _t)
			turn = -18.0 + smoothstep(59.175, 60.5, _t) * 34
		13:
			raise = smoothstep(64.785, 67.36, _t) * 0.814
			reach = 1.0
			nod -= raise * 6.0
		14:
			turn = lerpf(-52.0, 61.0, smoothstep(76.12, 79.79, _t))
			yaw = 41.0 * smoothstep(82.885, 84.861, _t)
			turn -= yaw * 0.73
		15, 16, 17, 18, 19:
			yaw = 44.0
			point = 1.0 - smoothstep(91.265, 93.93, _t)
			point += smoothstep(96.78, 98.195, _t) - smoothstep(102.275, 104.885, _t)
			lean += 13.0 * (smoothstep(102.275, 105.225, _t) - smoothstep(107.81, 108.75, _t))
			nod += 19.0
			lift = 1.0 - smoothstep(107.15, 108.32, _t) + smoothstep(112.87, 113.77, _t)
		20, 21, 22, 23:
			yaw = 9.0
			nod += 12
			point = 0.0 if cue.shot_id in [21, 23] else 0.861 * _pulse
			if cue.shot_id in [21, 23]:
				lift = 0.0
				turn = 46.0 - 82.0 * smoothstep(132.614, 135.897, _t)
			if cue.shot_id == 22:
				yaw = -43.0 + 81.0 * smoothstep(147.385, 147.955, _t) - 34.0 * smoothstep(148.82, 150.2, _t)
		24:
			reach = 1.0 - smoothstep(171.38, 173.076, _t)
			raise = 0.329 * reach
			tilt = -7.0 + reach * 7.0
		_:
			if cue.shot_id >= 25:
				yaw = -14.0 * smoothstep(190.78, 193.655, _t) * (1.0 - _red)
				turn *= 1.0 - _red
				reach = 0.93 * _final
				raise = _final * 0.737 + 0.229 * _accent
				lean = 8.481 * _pulse + _red * 4.0
				nod = -6.0 - _beat * 7.224
				tilt = 4.0 + 5.1 * _accent
				if cue.shot_id == 27:
					point = 1.0 - smoothstep(186.67, 187.89, _t)
					nod += 21.0 * (1.0 - smoothstep(186.67, 187.39, _t))
				if cue.shot_id == 29:
					reach *= 0.41
					raise = 0.164
	var left := Vector3(-0.566, 0.969, 0.19).lerp(Vector3(-0.428, 1.733, 0.618 + lean * 0.011), lift)
	var right := Vector3(0.547, 0.948, 0.114).lerp(Vector3(1.12, 1.677 + raise, 0.403), reach)
	right = right.lerp(Vector3(0.476, 1.729, 0.971 + lean * 0.013), point)
	if cue.shot_id == 9 and cue.line <= 2:
		right = Vector3(0.535, 1.259, 0.243).lerp(Vector3(0.525, 1.582, 0.891), _pulse)
	if cue.shot_id in [11, 12] and reach < 0.37:
		right = right.lerp(Vector3(0.357, 1.673, 0.396), 1.0 - reach)
	if cue.shot_id >= 25:
		walk += Vector2(-0.628 - 0.21 * _accent, 0)
		left.x -= 0.292 * _final * (_beat + 0.366)
		left.y += 0.298 * _accent
		left.z += 0.144 * _red
		if cue.shot_id == 27:
			right = Vector3(0.553, 1.953, 0.792)
		if cue.shot_id == 29:
			right = Vector3(0.24, 1.653, 0.526)
		if cue.shot_id >= 30:
			var sweep := smoothstep(203.245, 205.966, _t)
			right = Vector3(0.24, 1.653, 0.526).lerp(Vector3(1.054, 2.389, 0.577), sweep)
	var sink := _final * 0.084 + smoothstep(171.38, 174.305, _t) * (1.0 - _final) * 0.142
	lead.pose(at, yaw, lean, turn, nod, tilt, mouth, left, right, lift, walk, sink,
		_t >= Sheet.LEAD_WAKES_SECONDS)


func _band(mouth: float) -> void:
	for i in wings.size():
		var player := wings[i]
		var start := WINGS + i * 0.047
		var wake := smoothstep(start, start + 0.332, _t)
		var unite := smoothstep(152.145, 153.573, _t)
		var from_x: float = [-2.513, 1.351, 3.042][i]
		var final_x: float = [-2.46, 1.837, 3.23][i]
		var mark := Vector3(lerpf(from_x, final_x, unite), 0.624, -0.96 - i * 0.049 + unite * 0.542)
		if i == 2:
			mark.z += 0.295 * _final
		var raise := _final + (0.28 + 0.17 * unite) * wake * _pulse
		var tilt := (i - 1.419) * lerpf(12.2, -3.61, wake) + wake * _beat * (i - 0.5) * 4.0
		var nod := lerpf(22, 0, wake) - _pulse * wake * 5.01 - _red * 4.9
		var turn := -signf(from_x) * (6.0 + 18.0 * wake - 22.0 * unite)
		var left := Vector3(-0.64, 1.114, 0.444)
		if i == 1:
			left = Vector3(-0.543, 1.349 + 0.38 * wake, 0.492)
		if i == 2:
			left = Vector3(-0.536, 1.337, 0.413).lerp(Vector3(-0.807, 2.443, 0.316), wake * 0.52 + raise * 0.48)
		var right := Vector3(0.549, 0.951, 0.137).lerp(Vector3(0.94, 1.824, 0.33), raise)
		var stance := _stride(unite, 1)
		var tilt_body := 8.4 - wake * 4.2
		var strum := wake * 0.417 + raise * 0.499
		if _t >= 152.145:
			var force := _accent * (0.55 + 0.45 * _final)
			stance.x += (_final + force * 0.32) * (-0.749 if i == 1 else 0.742)
			match i:
				0:
					strum += 0.308 * force + 0.141 * sin(_t * 12.82) * _beat
					tilt -= 13.0 * force
					tilt_body -= force * 8.5
				1:
					left.x -= _red * 0.216
					right = right.lerp(Vector3(0.276, 1.721, 0.413), _accent)
					tilt += force * 17.0
					nod -= 12.0 * _pulse
				2:
					left += Vector3(0.137, 0.211, -0.083) * force
					right += Vector3(0.067, -0.269, 0.157) * _final
					tilt_body += force * 9.39
		player.pose(mark, turn * 0.381, tilt_body, turn, nod, tilt, mouth, left, right, strum,
			stance, _red * 0.079, _t >= WINGS)


func _guest(i: int, mouth: float) -> void:
	var guest := guests[i]
	var climb := clampf((_t - 87.115 - i * 0.352) / 4.551, 0, 1)
	var enter := clampf((_t - 91.666 - i * 0.352) / 3.618, 0, 1)
	var march := smoothstep(152.145, 157.595, _t)
	var formation := smoothstep(163.21, 171.38, _t)
	var step := _stride(climb, 6) + _stride(enter, 5) + _stride(formation, 2)
	var landing := House.PORTAL + Vector3((i % 2 - 0.5) * 0.83, 0, 0.286)
	var start := landing + Vector3(0, -2.518, -7.542)
	var at := start.lerp(landing, climb)
	var turn := 0.0
	var yaw := 0.0
	if enter > 0:
		at = landing.lerp(MARKS[i], enter)
		at.z += sin(PI * enter) * 1.717
		yaw = -66.0 * (1.0 - smoothstep(0.671, 1.0, enter))
		if i == 0:
			at.x += 0.427 * march
		var ranks := smoothstep(179.785, 180.825, _t) + smoothstep(181.105, 181.665, _t)
		at = at.lerp(FINAL[i], formation)
		at.x *= 1.0 - 0.028 * ranks - 0.021 * _red
		var face := -signf(at.x) * (39.0 - 29.0 * march)
		yaw += face * enter + (-22.0 - face) * (smoothstep(190.78, 193.655, _t) - _red)
		turn = -signf(at.x) * (18.0 - 15.0 * march) * enter
		if i == 0:
			var answer := smoothstep(106.494, 107.81, _t) - smoothstep(112.87, 113.32, _t)
			yaw += 24.0 * answer
			turn += 18.0 * answer
		if _t > 124.36 and _t < 141.065:
			turn += 21.0 * cos(_t * 1.42 + i)
	if i == 4:
		yaw -= 34.0 * march
		turn -= 13.0
	if i == 2 and (118.935 <= _t and _t < 120.175 or 146.565 <= _t and _t < 147.955):
		yaw = -16.0
		turn = 0.0
	if i == 6 and 147.955 <= _t and _t < 148.915:
		yaw = 11.0
		turn = 0.0
	var rise := smoothstep(174.475 + i * 0.104, 175.265 + i * 0.104, _t)
	var doubt := smoothstep(171.38, 174.305, _t) - rise
	var listen := 1.0 - march
	var force := _beat * (1.0 - listen * 0.763)
	var hunch := 0.231 if i == 7 else (0.106 if i in [4, 5] else 0.0)
	var nod := -11.0 * listen - 8.0 * force + doubt * 21.0
	var lean := 4.0 + (1.0 - enter) * 12.0 + _red * 8.0 + hunch * 53.0
	var tilt := (3.0 + _pulse * 4.0) * sin(i * 3.47 + _t * 0.881)
	var open := rise * 0.667 + 0.153 * march + 0.143 * force
	var height := 1.397 + 0.359 * sin(i * 4.83) + open * 0.648
	if _t >= 185.315 and _t < 190.78:
		height = 1.731 + 0.336 * force
		nod += 18.0 * (1.0 - smoothstep(186.67, 187.611, _t))
	if i in [6, 7]:
		lean += 4.14 * _pulse
	if i == 0 and _t >= 99.435 and _t < 113.32:
		tilt = 13.0 - 26.0 * smoothstep(107.45, 108.71, _t)
		nod += 12.0 * smoothstep(107.45, 108.71, _t)
		open = 0.41 + 0.317 * _pulse
		height = 1.87
		if _t < 107.81:
			mouth = 0.36 * _pulse
	var left := Vector3(-0.527, 0.859 - hunch, 0.185 + 0.228 * step.x)
	var right := Vector3(0.521, 0.894 - hunch, 0.252 - 0.228 * step.x)
	left = left.lerp(Vector3(-0.886, height - 0.111, 0.528), open)
	right = right.lerp(Vector3(0.856, height, 0.478), open)
	if i == 0 and ((_t >= 107.81 and _t < 110.385) or (_t >= 159.0 and _t < 160.125)):
		left = Vector3(-0.511, 1.647 + 0.238 * _pulse, 0.713)
		right = Vector3(0.52, 1.634 + 0.247 * _pulse, 0.67)
		tilt *= 0.23
		nod = 4.0
	if i == 2 and (118.935 <= _t and _t < 120.175 or 146.565 <= _t and _t < 147.955):
		left = Vector3(-0.759, 1.436 + 0.258 * _pulse, 0.682)
	if i == 0 and 102.275 <= _t and _t < 107.81:
		left = Vector3(-0.18, 1.882, 0.571)
		nod = 11.0
		tilt = -11.0 - 6.0 * _pulse
	if _t >= 152.145:
		var march_forward := smoothstep(190.78, 193.655, _t) - smoothstep(197.62, 200.245, _t)
		var attack := _accent * (0.5 + 0.5 * _final)
		var flank := signf(at.x)
		var gesture := clampf(0.521 * march + rise * 0.416 + 0.133 * force, 0, 1)
		step.x += flank * gesture * (0.56 + 0.314 * attack)
		lean += attack * (15.0 if i in [0, 4, 7] else 7.0) - 7.0 * march_forward
		tilt += flank * 8.0 * _accent - 4.0 * rise
		hunch += gesture * (0.048 + attack * 0.083)
		match i:
			0:
				var open_arms := smoothstep(174.305, 176.915, _t)
				lean -= open_arms * (10.0 + force * 11.0)
				left = left.lerp(Vector3(-1.174, 1.954 + 0.446 * attack, 0.114), open_arms)
				right = right.lerp(Vector3(1.09, 1.896 + 0.559 * force, 0.28), open_arms)
				nod -= 19.0 * force + 7.0 * _red
				if 159.0 <= _t and _t < 160.125:
					nod = 2.0
					tilt = 3.0
			1:
				left = left.lerp(Vector3(-0.786, 2.346 - attack * 0.62, 0.485), gesture)
				right = right.lerp(Vector3(0.19, 1.471, 0.516), gesture)
				nod -= 17.0 * force
			2:
				right = right.lerp(Vector3(0.443, 1.393 + 0.306 * attack, 0.834), gesture)
				left = left.lerp(Vector3(-1.037, 1.036, 0.356), gesture)
				tilt -= 9.0 * _beat
			3:
				left = left.lerp(Vector3(-0.437, 1.648 + attack * 0.43, 0.752), gesture)
				right = right.lerp(Vector3(0.632, 2.327, 0.472), gesture)
				turn += 21.0 * force
			4:
				lean += 11.0 * _pulse
				left = left.lerp(Vector3(-0.477, 1.88 + 0.411 * attack, 0.792), gesture)
				right = right.lerp(Vector3(0.536, 1.423, 0.773), gesture)
				nod -= 16.0 * _pulse
			5:
				lean -= 13.0 * gesture
				right = right.lerp(Vector3(0.679, 0.887 + 0.34 * force, 0.333), gesture)
				nod -= 17.5 * attack
			6:
				tilt += 13.2 * force
				right = right.lerp(Vector3(0.314, 1.611, 0.433), gesture)
				left = left.lerp(Vector3(-0.652, 1.197 + 0.372 * force, 0.731), gesture)
			7:
				hunch += 0.123 * gesture
				lean += 12.0 * attack
				left = left.lerp(Vector3(-0.433, 0.943 + attack * 0.732, 0.818), gesture)
				right = right.lerp(Vector3(0.587, 0.749 + force * 0.531, 0.759), gesture)
			8:
				left = left.lerp(Vector3(-0.41, 2.356, 0.602), gesture)
				right = right.lerp(Vector3(0.961, 2.123 + 0.21 * force, 0.466), gesture)
				tilt -= 16.0 * gesture
			9:
				left = left.lerp(Vector3(-0.841, 1.677, 0.531), gesture)
				right = right.lerp(Vector3(0.638, 1.961 + 0.376 * attack, 0.327), gesture)
				nod = -14.0
		if 185.315 <= _t and _t < 190.78:
			var refuse := smoothstep(185.315, 186.243, _t) - smoothstep(188.0, 190.52, _t)
			left = left.lerp(Vector3(-0.311, 1.822, 0.827), refuse)
			turn += flank * 24.0 * refuse
	var blaze := i == 0 and ((_t >= 107.81 and _t < 110.385) or (_t >= 159.0 and _t < 160.125)
		or (_t >= 175.63 and _t < 179.785) or (_t >= 199.23))
	guest.pose(at, yaw, lean, turn, nod, tilt, mouth, left, right, open, step, hunch + 0.215 * doubt, true, blaze)


func _stride(progress: float, cycles: int) -> Vector2:
	var phase := TAU * cycles * progress
	var ease := smoothstep(0, 0.13, progress) - smoothstep(0.87, 1, progress)
	return Vector2(sin(phase), cos(phase)) * ease
