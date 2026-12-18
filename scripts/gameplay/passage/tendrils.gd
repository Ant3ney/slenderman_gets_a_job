extends Node3D

const Baker := preload("res://scripts/gameplay/passage/baker.gd")
const SIDES := 7
const KNOTS := 7
const RINGS := 1 + (KNOTS - 1) * 4
# The inner pair can pin pages. The crown, wings and low hooks move independently.
const CURLS := [
	[Vector3(0.09, 1.66, -0.07), Vector3(0.57, 1.48, -0.41), Vector3(1.08, 1.56, -0.44),
		Vector3(1.55, 1.96, -0.26), Vector3(2.02, 2.14, 0.2), Vector3(2.41, 1.79, 0.55),
		Vector3(2.22, 1.32, 0.87)],
	[Vector3(0.1, 2, -0.07), Vector3(0.47, 2.4, -0.46), Vector3(0.64, 3.06, -0.58),
		Vector3(1.01, 3.64, -0.46), Vector3(1.68, 3.72, -0.24), Vector3(2.01, 3.42, 0.16),
		Vector3(1.75, 3.1, 0.53)],
	[Vector3(0.1, 1.85, -0.07), Vector3(0.68, 2.01, -0.58), Vector3(1.18, 2.64, -0.75),
		Vector3(1.71, 2.82, -0.94), Vector3(2.31, 2.55, -1.15), Vector3(2.91, 2.68, -1.01),
		Vector3(3.1, 3.32, -0.47)],
	[Vector3(0.1, 1.51, -0.07), Vector3(0.42, 1.12, -0.62), Vector3(0.93, 0.61, -0.71),
		Vector3(1.69, 0.52, -0.45), Vector3(2.12, 0.86, -0.2), Vector3(2.61, 1.09, 0.12),
		Vector3(2.98, 0.84, 0.51)],
]
static var _tubes: ArrayMesh
var _ink := ShaderMaterial.new()
var _knots := PackedVector3Array()


func _init() -> void:
	hide()
	_knots.resize(CURLS.size() * 2 * KNOTS)
	if not _tubes:
		_tubes = _mesh()
	_ink.shader = preload("res://scripts/gameplay/passage/tendrils.gdshader")
	var arms := MeshInstance3D.new()
	arms.mesh = _tubes
	arms.material_override = _ink
	arms.custom_aabb = AABB(Vector3(-4, -1, -3), Vector3(8, 6, 9))
	add_child(arms)


# One indexed mesh for all eight arms. UV stores the knot interval and arm ID.
static func _mesh() -> ArrayMesh:
	var tubes := SurfaceTool.new()
	tubes.begin(Mesh.PRIMITIVE_TRIANGLES)
	for arm in CURLS.size() * 2:
		for ring in RINGS:
			var u := float(ring) / (RINGS - 1)
			var radius := 0.114 * (1.0 - u) ** 0.72
			for segment in SIDES:
				var angle := TAU * segment / SIDES
				tubes.set_uv(Vector2(u * (KNOTS - 1), arm * KNOTS))
				tubes.add_vertex(Vector3(cos(angle), sin(angle), 0) * radius)
				if ring == 0:
					continue
				var base := (arm * RINGS + ring) * SIDES
				var a := base + segment
				var b := base + (segment + 1) % SIDES
				for i in [a - SIDES, a, b, a - SIDES, b, b - SIDES]:
					tubes.add_index(i)
	return tubes.commit()


func reach(t: float, amount: float, targets: Array[Vector3] = [], carry := false) -> void:
	visible = amount > 0.001
	if not visible:
		return
	var host := get_parent() as Baker
	var unfolding := sin(PI * amount)
	for arm in CURLS.size() * 2:
		var side := -1.0 if arm % 2 == 0 else 1.0
		var path: Array = CURLS[arm >> 1]
		var index := arm * KNOTS
		var root: Vector3 = path[0]
		var offset := host.back_anchor(root) - root if host else Vector3.ZERO
		for i in KNOTS:
			var u := float(i) / (KNOTS - 1)
			var wave := t * (1.83 + 0.085 * arm) - u * 6.6 + arm * 2.73
			var sway := Vector3(0.24 * cos(wave), 0.34 * sin(wave), 0.52 * sin(wave * 1.32))
			var extension := amount + unfolding * (0.15 - 0.29 * u)
			var p := root.lerp(path[i] + sway * u, extension) + offset * (1.0 - u)
			p.x *= side
			_knots[index + i] = p
		if arm < targets.size():
			_pin(index, targets[arm], side, t, amount, carry)
	_ink.set_shader_parameter(&"knots", _knots)
	_ink.set_shader_parameter(&"width", smoothstep(0.0, 0.7, amount))


# Hook outward near the chest, then fold inward as the tip reaches the trunk.
func _pin(index: int, tip: Vector3, side: float, t: float, amount: float, carry: bool) -> void:
	var bend := side * lerpf(0.24, -0.2, smoothstep(0.86, 1.65, tip.x * side))
	var hook := tip + (Vector3(0.21 * side, -0.22, -0.12) if carry else Vector3(bend, 0.31, 0.35))
	var rise := -0.21 if carry else 0.25 + 0.08 * sin(t * 4.3 + side * 0.7)
	var weight := smoothstep(0.42, 1.0, amount)
	var elbow := _knots[index + 2].lerp(hook, 0.35) + Vector3.UP * rise
	_knots[index + 3] = _knots[index + 3].lerp(elbow, weight)
	_knots[index + 4] = _knots[index + 4].lerp(hook + Vector3(bend, rise, -0.31), weight)
	_knots[index + 5] = _knots[index + 5].lerp(hook, weight)
	_knots[index + 6] = _knots[index + 6].lerp(tip, weight)
