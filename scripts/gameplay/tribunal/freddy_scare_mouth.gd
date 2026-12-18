extends Node3D

const LipSync := preload("res://scripts/gameplay/tribunal/lip_sync.gd")
const Performer := preload("res://scripts/gameplay/tribunal/performer.gd")
const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const SPEECH_START := 5.277
const WORDS := [
	[0.22, 0.41], [0.64, 1.31], [1.60, 2.08], [2.16, 2.68],
	[2.96, 3.28], [3.44, 3.60], [3.68, 3.92], [4.00, 4.29],
]

var bear := Performer.new("bear")
var camera := Camera3D.new()


func _ready() -> void:
	add_child(bear)
	add_child(camera)
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("#b7bcf0")
	camera.environment.ambient_light_energy = 0.19
	_light(Vector3(-25, -34, 0), Color("#ffc596"), 0.46)
	_light(Vector3(-21, -127, 0), Color("#ffb242"), 2.88)
	_light(Vector3(-31, 126, 0), Color("#68adff"), 2.42)
	var edge := OmniLight3D.new()
	edge.light_color = Color("#448afa")
	edge.light_energy = 2.9
	edge.omni_range = 2.17
	edge.position = Vector3(1.09, 2.81, 0.17)
	add_child(edge)
	_curtain()


func _light(angle: Vector3, color: Color, energy: float) -> void:
	var lamp := DirectionalLight3D.new()
	lamp.rotation_degrees = angle
	lamp.light_color = color
	lamp.light_energy = energy
	add_child(lamp)


func _curtain() -> void:
	var mesh := Kit.new()
	for i in range(-16, 17):
		var color := Color("#5a1023") if i >= 8 else Color("#172043")
		var start := Vector3(i * 0.21, 0, -1.42)
		var end := start + Vector3(0.21, 0, 0)
		var fold := start.lerp(end, 0.5) + Vector3.BACK * 0.09
		for pair in [[start, fold], [fold, end]]:
			mesh.quad(pair[0], pair[1], pair[1] + Vector3.UP * 5, pair[0] + Vector3.UP * 5,
				color, Kit.CLOTH)
	mesh.star(Vector3(-1.45, 2.07, -1.28), 0.145, Color("#b87e35"))
	mesh.star(Vector3(1.13, 2.61, -1.28), 0.125, Color("#b87e35"))
	for i in 5:
		var color := Color("#841429").darkened(i * 0.094)
		var knot := Vector3(2.04, 1.98, -1.17)
		mesh.rod(knot, Vector3(0.92 + 0.42 * i, 3.82, -1.18), 0.094, color, 0.229, Kit.CLOTH)
		mesh.rod(knot, Vector3(1.42 + 0.28 * i, 0, -1.18), 0.094, color, 0.203, Kit.CLOTH)
	mesh.box(Vector3(1.97, 1.98, -1.05), Vector3(0.62, 0.185, 0.07),
		Color("#d18d30"), Kit.CLOTH, Vector3(0, 0, 0.36))
	var shade := Vector3(-1.62, 2.99, -0.49)
	mesh.rod(shade, shade + Vector3.UP * 0.19, 0.217, Color("#936137"), 0.08)
	mesh.rod(shade, shade + Vector3.UP, 0.02, Color("#4e342d"))
	mesh.oval(shade, Vector3(0.17, 0.032, 0.17), Color("#ffd071"))
	mesh.build(self)
	var bulb := OmniLight3D.new()
	bulb.position = shade - Vector3.UP * 0.08
	bulb.light_color = Color("#ffab43")
	bulb.light_energy = 4.1
	bulb.omni_range = 2.41
	add_child(bulb)
	var light := MeshInstance3D.new()
	var cone := QuadMesh.new()
	cone.size = Vector2(2.01, 1.84)
	cone.center_offset = Vector3.DOWN * 0.92
	light.mesh = cone
	light.position = shade
	light.rotation.z = 0.37
	var beam := ShaderMaterial.new()
	beam.shader = preload("res://scripts/gameplay/tribunal/beam.gdshader")
	beam.set_shader_parameter(&"power", 0.53)
	light.material_override = beam
	add_child(light)


func frame(t: float, zoom: float) -> void:
	var words := LipSync.word_opening(WORDS, t - SPEECH_START)
	var scream := (0.96 + 0.04 * sin(26 * t)) * (1 - smoothstep(4.93, SPEECH_START, t))
	var mouth := maxf(scream, words)
	var lean := 13 + 2.0 * sin(t * 2.09)
	var mic := Vector3(-0.46, 1.74 + 0.045 * words, 0.74)
	var reach := Vector3(0.49, 1.89, 1.02 + 0.045 * sin(t * 4))
	bear.pose(Vector3.ZERO, 0, lean, 3, 8 + words * 5, 13.0 + 2 * sin(t * 2.5),
		mouth, mic, reach, 1.0)
	bear.arms[1].end.rotation = Vector3(-1.97, 0.24, 0.06)
	camera.position = Vector3(0.04, 2.112, 0.42 + 2.19 / zoom)
	camera.look_at(Vector3(0.04, 2.112, 0.42))
	camera.fov = 44
