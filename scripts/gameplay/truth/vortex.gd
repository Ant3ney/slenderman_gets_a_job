extends Node3D

const Court := preload("res://scripts/gameplay/courtroom/court.gd")
const Chamber := preload("res://scripts/gameplay/truth/folding_chamber.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Pressure := preload("res://scripts/gameplay/truth/pressure.gd")
const Storm := preload("res://scripts/gameplay/truth/storm.gd")
const Score := preload("res://scripts/gameplay/truth/score.gd")
const TRUTH := Score.WORDS[38][-1]
const DESKS := [
	Vector3(0, 1.72, -1.08), Vector3(-4.12, 0.899, 0.43),
	Vector3(3.67, 0.902, 3.66), Vector3(-3.67, 0.902, 3.66),
	Vector3(2.55, 0.91, 3.37), Vector3(-2.6, 0.91, 3.71),
	Vector3(3.26, 1.226, 5.75), Vector3(-3.3, 1.226, 5.76),
	Vector3(1.53, 0.049, 7.35), Vector3(-1.2, 0.049, 8.63),
	Vector3(-4.67, 1.22, 7.01), Vector3(4.82, 1.22, 8.52),
]

var _lens: Camera3D
var _room: Chamber
var _pressure := Pressure.new()
var _storm := Storm.new()
var _backdrop := MeshInstance3D.new()
var _wind := ShaderMaterial.new()
var _pages: Array[Node3D] = []


func build(court: Court) -> void:
	_lens = court.camera
	_room = court.chamber
	add_child(_pressure)
	_pressure.build()
	add_child(_storm)
	_storm.build()
	var screen := QuadMesh.new()
	screen.size = Vector2(3.6, 2.02)
	_wind.shader = preload("res://scripts/gameplay/truth/throat.gdshader")
	_backdrop.mesh = screen
	_backdrop.material_override = _wind
	_backdrop.hide()
	_room.hall.add_child(_backdrop)
	for at: Vector3 in DESKS:
		var paper := _letter().build(_room.hall, at)
		_pages.append(paper)


func _letter() -> Kit:
	var page := Kit.new()
	page.box(Vector3.ZERO, Vector3(0.3, 0.004, 0.26), Chamber.PAPER)
	for line in 6:
		var width := 0.138 + 0.056 * cos(line * 0.84)
		page.box(Vector3(-0.12 + width / 2, 0.002, line * 0.023 - 0.08),
			Vector3(width, 0.002, 0.008), Chamber.INSET)
	page.box(Vector3(0.08, 0.002, 0.072), Vector3(0.051, 0.002, 0.028), Chamber.VELVET)
	return page


func play(c: Dictionary, torso: Vector3, recall: bool) -> void:
	_pressure.visible = not recall
	_pressure.play(c, torso)
	_storm.play(c, recall)
	var turn: float = 0.36 if c.motion else c.spin
	var stage: float = c.fold
	if c.motion:
		stage = 1.0 if c.fold > 0.5 else (0.32 if c.fold > 0.16 else 0.0)
	_room.fold(stage, turn, _lens, c.second)
	_stir_room(c)
	_backdrop.visible = c.fold > 0.0
	if _backdrop.visible:
		_wind.set_shader_parameter(&"turn", turn)
		_wind.set_shader_parameter(&"force", c.fold * (0.5 if c.effects else 1.0))
		_wind.set_shader_parameter(&"second", c.second)
		_wind.set_shader_parameter(&"glint", 0.0 if c.effects or c.motion else c.pulse)
		var crest: float = c.time - TRUTH
		var hold := smoothstep(0.0, 0.37, crest) - smoothstep(0.52, 1.38, crest)
		_wind.set_shader_parameter(&"truth_light", hold * (0.4 if c.motion or c.effects else 1.0))
		var distance := 39.0
		var radius := distance * tan(deg_to_rad(_lens.fov * 0.5))
		_backdrop.transform = Transform3D(_lens.basis.scaled(Vector3.ONE * radius),
			_lens.position - _lens.basis.z * distance)


func _stir_room(c: Dictionary) -> void:
	for lamp in _room.lamps:
		var amount := Pressure.wind_at(c.waves, lamp.position, 0.11, 1.12)
		var sway := 0.34 if c.motion else 0.63 + 0.38 * sin(5.32 * c.time - 0.80 * lamp.position.z)
		var outward := (lamp.position - Pressure.CENTER) * Vector3(1, 0, 1)
		lamp.rotation = Vector3.UP.cross(outward.normalized()) * (-amount * sway)

	for i in _pages.size():
		var at: Vector3 = DESKS[i]
		var delay := 0.14 + 0.11 * (i % 6)
		var wind := Pressure.wind_at(c.waves, at, delay, 0.78 + 0.07 * (i % 3))
		if i < 2:
			wind *= 0.32
		var flutter: float = 0.6 if c.motion else c.time * (4.31 + i * 0.38) + 1.34 * i
		var outward := ((at - Pressure.CENTER) * Vector3(1, 0, 1)).normalized()
		var sideways := Vector3.UP.cross(outward)
		var drift := outward * (1.36 + 0.43 * cos(flutter * 0.52)) + sideways * sin(flutter * 0.43) * 0.79
		var lift := 0.49 + 0.24 * sin(flutter) + 0.47 * (i % 4)
		if c.motion:
			lift *= 0.48
			drift *= 0.37
		_pages[i].position = at + wind * (drift + Vector3.UP * lift)
		_pages[i].rotation = wind * Vector3(0.48 + 0.72 * sin(flutter), 0.89 * cos(0.51 * flutter), 0.78 * lift)
