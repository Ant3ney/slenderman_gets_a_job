extends "res://scripts/gameplay/night/petition.gd"

const Accuser := preload("res://scripts/gameplay/confrontation/accuser.gd")

var accuser := Accuser.new()
var opening := 0.0
var phrase := 0.0


func build(stage: Node3D) -> void:
	stage.add_child(accuser)
	var charcoal := StandardMaterial3D.new()
	charcoal.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	charcoal.albedo_color = Color("#493838")
	for part: MeshInstance3D in accuser.find_children("*", "MeshInstance3D", true, false):
		part.material_override = charcoal
	accuser.pose(Vector3(0, 0, 14.56), 180, 0, 3, 0, 5, Vector3.ZERO, 0, Vector2.ZERO, 0)


func perform(c: Dictionary) -> void:
	visible = c.act in ["F", "O"]
	accuser.hide()
	opening = 0
	if not visible:
		return
	# Keep every handoff on the vocal map, including the slower second opening.
	var q: float = (c.line - 1) * 6 + c.part + c.phase if c.act == "F" else 30.0
	phrase = q
	var bow := smoothstep(23.31, 24.39, q)
	var gesture := smoothstep(26.13, 27.46, q)
	opening = 0.116 * smoothstep(26.17, 27.92, q) + 0.884 * smoothstep(28, 29.36, q)
	accuser.visible = q >= 28.71
	var entry := smoothstep(0, 3.82, q)
	var advance := smoothstep(3.92, 7.8, q)
	var claim := smoothstep(9, 9.51, q) - smoothstep(16.52, 17, q)
	var step := smoothstep(14.69, 16.55, q)
	var pride := smoothstep(5.64, 7.33, q) - smoothstep(9.01, 9.48, q)
	var revulsion := smoothstep(18.35, 20.43, q) - smoothstep(20.67, 21.43, q)
	var sorrow := smoothstep(17.71, 18.56, q) - smoothstep(23.62, 24.16, q)
	var place := Vector3(-1.5, 0, 12.48).lerp(Vector3(-0.13, 0, 10.94), entry)
	place = place.lerp(Vector3(0.08, 0, 8.23), advance).lerp(Vector3(0.17, 0, 7.53), step)
	place = place.lerp(Vector3(1.12, 0, 7.44), bow)
	var yaw := 166.0 + 28.0 * entry + 19.0 * claim + 34 * bow
	var nod := 9 - 23 * pride + 6 * claim - 29 * revulsion + 5 * sorrow + 22 * bow
	var turn := 17 * sin(PI * q / 3) + 12 * claim - 36 * revulsion
	turn = lerpf(turn, 47.0, smoothstep(24.91, 25.53, q))
	var tilt := 9.0 * revulsion - 7 * bow - 8 * _pulse(q, 12.98, 13.99)
	var lean := 4.0 - 12 * pride - 16 * revulsion + 8 * sorrow + 27 * bow
	var march := 0.71 * sin(entry * PI) + 0.88 * sin(advance * PI) + 0.56 * sin(PI * step)
	var phase := place.z * 5.47
	var stance := Vector2(sin(phase), cos(phase)) * march
	var heart := Vector3(-0.242, 1.462, 0.491)
	var right := Vector3(-0.41, 1.094, 0.513)
	var left := Vector3(0.418, 1.107, 0.571)
	var peace := smoothstep(0, 0.31, q) - smoothstep(2.44, 3.59, q)
	var second := smoothstep(1, 1.36, q) - smoothstep(3.15, 4.77, q)
	right = right.lerp(Vector3(-0.86, 2.041, 0.46), peace)
	left = left.lerp(Vector3(0.781, 2.078, 0.58), second)
	var testify := smoothstep(4.31, 5.57, q) - smoothstep(6.67, 7.57, q)
	right = right.lerp(heart, testify)
	var boast := smoothstep(6.91, 8.28, q) - smoothstep(8.73, 9.74, q)
	right = right.lerp(Vector3(-1.227, 2.146, 0.043), boast)
	left = left.lerp(Vector3(0.432, 1.757, 0.674), pride)
	var blame := smoothstep(9.74, 10.35, q) - smoothstep(11.65, 12.25, q)
	blame += _pulse(q, 12, 12.92) * 0.6 + _pulse(q, 13.92, 15) + _pulse(q, 16.86, 17.99)
	left = left.lerp(Vector3(0.826, 1.81, 0.76), blame)
	right = right.lerp(Vector3(-0.959, 1.569, 0.417), _pulse(q, 15.8, 17.12))
	right = right.lerp(heart, sorrow + bow)
	left = left.lerp(Vector3(0.177, 1.451, 0.665), sorrow)
	left = left.lerp(Vector3(0.758, 1.87, 0.57), revulsion)
	left = left.lerp(Vector3(1.264, 1.289, 0.567), gesture)
	var mouth: float = c.jaw if c.role == "Freddy" else 0.0
	pose(place, yaw, lean, turn, nod, tilt, mouth, right, left, 0, stance, bow * 0.217)
	arms[0].end.rotation = Vector3(-1.119 - peace * 1.69, 0.814 * pride, -0.85 - 0.91 * boast)
	arms[1].end.rotation = Vector3(-1.21 - 1.73 * second + 0.43 * blame, -0.61 * revulsion, 1.14 + revulsion)
	arms[1].end.rotation = arms[1].end.rotation.lerp(Vector3(0.0, -0.23, 1.643), gesture)
	_index.rotation.x = -0.43 * blame
	_thumb.rotation.z = 0.14 * claim


func _pulse(q: float, start: float, stop: float) -> float:
	return sin(PI * smoothstep(start, stop, q))
