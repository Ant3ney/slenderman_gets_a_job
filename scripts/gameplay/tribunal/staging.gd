extends Node3D

const Sheet := preload("res://scripts/gameplay/tribunal/cue_sheet.gd")
const Street := preload("res://scripts/gameplay/tribunal/street.gd")
const Venue := preload("res://scripts/gameplay/tribunal/venue.gd")
const Company := preload("res://scripts/gameplay/tribunal/company.gd")

const WIDE := Vector3(0, 3.1, 12.6)
const CENTER := Vector3(0, 2.04, 0.5)
const LEAD := Vector3(0, 3.37, -0.5)
const FINAL := Vector3(0, 1.67, 12.4)

var street := Street.new()
var venue := Venue.new()
var company := Company.new()
var camera := Camera3D.new()
var key := DirectionalLight3D.new()


func _ready() -> void:
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("4a5067")
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("c4ccdf")
	camera.environment.ambient_light_energy = 0.52
	camera.far = 65.0
	add_child(camera)
	key.rotation_degrees = Vector3(-42, -30, 0)
	key.shadow_enabled = true
	key.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	key.directional_shadow_max_distance = 24.0
	key.shadow_opacity = 0.72
	add_child(key)
	add_child(street)
	add_child(venue)
	add_child(company)


func present(cue: Sheet.Cue, seconds: float, reduced: bool) -> void:
	var shot := cue.shot_id
	var progress := cue.shot_progress(seconds)
	var phrase := cue.phrase_progress(seconds)
	var insert := _insert(shot, cue.line)
	street.visible = insert != 0
	venue.visible = not street.visible
	company.visible = venue.visible and shot >= 7
	if street.visible:
		var dusk := smoothstep(-5.0, 0.0, seconds) if shot <= 4 else 0.0
		key.light_color = Color("ffe3c2").lerp(Color("aab8d5"), dusk)
		key.light_energy = lerpf(0.85, 0.52, dusk)
		camera.environment.ambient_light_energy = 0.52
		key.rotation_degrees = Vector3(-42, -30, 0)
		street.present(camera, insert, progress, reduced)
		return
	key.light_color = Color("b8c6ed")
	var assembly := smoothstep(104.91, 116.88, seconds)
	var curtain := 1.0 - smoothstep(245.0, 255.8, seconds)
	camera.environment.ambient_light_energy = (0.29 + 0.10 * assembly) * (0.62 + 0.38 * curtain)
	key.light_energy = (0.19 + 0.25 * assembly) * curtain
	key.rotation_degrees = Vector3(-26, -40, 0)
	venue.light_stage(shot, progress, reduced)
	if company.visible:
		company.perform(shot, cue.line, progress, phrase, seconds, reduced)
	if shot in [5, 6, 15, 16]:
		venue.tour(camera, shot, progress, reduced)
	else:
		_stage_view(shot, cue.line, progress, reduced)


func _insert(shot: int, line: int) -> int:
	if shot <= 4:
		return shot
	if shot == 10 and line >= 3:
		return 10
	if (shot == 11 and line <= 3) or (shot == 14 and line in [4, 5]):
		return 11
	if shot == 24 and line == 3:
		return 22
	return 0


func _frame(eye: Vector3, aim: Vector3, fov: float) -> void:
	camera.position = eye
	camera.look_at(aim)
	camera.fov = fov


func _stage_view(shot: int, line: int, progress: float, reduced: bool) -> void:
	var t := 0.5 if reduced else smoothstep(0.0, 1.0, progress)
	match shot:
		7:
			_frame(Vector3(-4.2, 2.6, 10.3).lerp(Vector3(0, 3, 8.8), t), Vector3(0, 2.77, -1), 37)
		8:
			var face := Vector3(0, 3.32 + 0.48 * t, -0.65)
			_frame(Vector3(-0.8, 3.55, 3.7).lerp(Vector3(0.18, 3.37, 2.56), t), face, 38)
		9:
			var push := 0.65 if reduced else smoothstep(0.14, 0.76, progress)
			var eye := Vector3(4.5, 2.35, 12.0).lerp(Vector3(1.42, 2.21, 4.85), push)
			_frame(eye, Vector3(0, 2.6, -1).lerp(LEAD, push), 38)
		10:
			_frame(Vector3(-2.5 + 0.7 * t, 3.5, 3.2), LEAD, 36)
		11:
			_frame(Vector3(1.0, 3.02, 4.1 - t), LEAD, 39)
		12:
			_frame(Vector3(-3.6, 2.65, 6.4).lerp(Vector3(-1.65, 3.69, 2.6), t), LEAD, 35)
		13:
			_frame(Vector3(1.15, 1.44, 11.6 - 5.4 * t), Vector3(0, 2.92, -1), 40)
		14:
			_frame(Vector3(3.4 - 5.8 * t, 3.18, 8.6 - t), Vector3(0.6 * t, 3.1, -1), 38)
		17:
			_frame(Vector3(-2.4 + t, 2.55, 8.65 - 0.6 * t), Vector3(-1.63, 2.52, 1.1), 37)
		18:
			_frame(Vector3(-1.55 - 0.63 * t, 1.2, 5.6), Vector3(-2.95, 1.58, 2.8), 39)
		19:
			_frame(Vector3(-2.7 + 0.37 * t, 2.85, 4.3), LEAD, 33)
		20:
			if line == 1:
				_frame(Vector3(-3.75, 1.82, 5.9), Vector3(-4.72, 1.41, 1.05), 34)
			elif line == 2:
				_frame(Vector3(3.9, 1.3, 5.92), Vector3(4.35, 1.41, 1.2), 34)
			else:
				var pull := 1.0 if reduced else smoothstep(0.26, 0.88, progress)
				_frame(Vector3(0.21, 3.65, 5.7).lerp(WIDE, pull), LEAD.lerp(CENTER, pull), 37)
		21:
			var slide := 0.0 if reduced else smoothstep(0.48, 1.0, progress)
			_frame(WIDE + Vector3(0.78, 0.45, -0.43) * slide, CENTER, 37)
		22:
			if line == 4:
				_frame(Vector3(-3.62, 1.67, 5.7), Vector3(-5.04, 1.53, 1.12), 36)
			elif line == 5:
				_frame(Vector3(3.02, 1.95, 5.62), Vector3(3.78, 1.56, 1.32), 36)
			elif line == 6:
				_frame(WIDE, CENTER, 37)
			else:
				_frame(Vector3(1.8 - t, 3.13, 5.6), LEAD, 37)
		23:
			_frame(Vector3(0, 3.9 - t, 13.35 - 1.55 * t), CENTER, 37)
		24:
			_frame(Vector3(-0.72 + t, 2.52, 7.7 - 3.0 * t), LEAD, 33)
		25:
			_frame(Vector3(-0.55 + t, 3.63 - 0.66 * t, 13.4 - 1.0 * t), CENTER, 37)
		26:
			_frame(Vector3(0, 1.45, 12.22 + 0.66 * t), CENTER, 39)
		27:
			_frame(Vector3(-1.5 + 1.55 * t, 3.45, 12.55), CENTER, 38)
		28:
			_frame(Vector3(3.38 - 1.7 * t, 5.36 + 1.8 * t, 12.25), Vector3(0, 1.85, 0.94), 37)
		29:
			_frame(Vector3(0, 3.48, 13.0).lerp(FINAL, t), CENTER, 37)
		30:
			var settle := 1.0 if reduced else smoothstep(0.0, 0.36, progress)
			_frame(FINAL, CENTER, 37.0 - settle)
		31:
			var pull := 0.0 if reduced else t
			_frame(FINAL + Vector3(0, 0.47, 2.7) * pull, CENTER, 36)
