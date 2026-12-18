extends RefCounted

# A single surface per rigid part keeps the brickwork, grass and articulated
# costumes inexpensive to draw. Alpha selects a finish, UVs measure texels.
const GLOW := 0.0
const CLOTH := 0.25
const STONE := 0.5
const WOOD := 0.75
const GRASS := 0.94
const PLAIN := 1.0
static var _material: ShaderMaterial
var _surface := SurfaceTool.new()


func _init() -> void:
	if not _material:
		_material = ShaderMaterial.new()
		_material.shader = preload("res://scripts/gameplay/passage/surface.gdshader")
	_surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	_surface.set_material(_material)


func build(parent: Node3D, at := Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = _surface.commit()
	part.position = at
	parent.add_child(part)
	return part


func triangle(a: Vector3, b: Vector3, c: Vector3, color: Color, finish := PLAIN) -> void:
	var normal := (b - a).cross(c - a).normalized()
	var axis := normal.abs().max_axis_index()
	_surface.set_normal(normal)
	_surface.set_color(Color(color, finish))
	for point: Vector3 in [a, c, b]:
		var uv := Vector2(point.x, point.y)
		if axis == 0:
			uv = Vector2(point.z, point.y)
		elif axis == 1:
			uv = Vector2(point.z, point.x)
		_surface.set_uv(uv * (47.0 if finish == CLOTH else 21.0))
		_surface.add_vertex(point)


func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, color: Color, finish := PLAIN) -> void:
	triangle(a, b, c, color, finish)
	triangle(a, c, d, color, finish)


func box(center: Vector3, size: Vector3, color: Color, finish := PLAIN, rotation := Vector3.ZERO) -> void:
	var basis := Basis.from_euler(rotation)
	var x := basis.x * size.x * 0.5
	var y := basis.y * size.y * 0.5
	var z := basis.z * size.z * 0.5
	for sign_side: float in [-1.0, 1.0]:
		_face(center + z * sign_side, x * sign_side, y, color, finish)
		_face(center + x * sign_side, y * sign_side, z, color, finish)
		_face(center + y * sign_side, z * sign_side, x, color, finish)


func _face(center: Vector3, x: Vector3, y: Vector3, color: Color, finish: float) -> void:
	quad(center - x - y, center + x - y, center + x + y, center - x + y, color, finish)


# Profiles run bottom to top. Each ring gives height and the two horizontal radii.
func lathe(center: Vector3, profile: Array, sides: int, color: Color, finish := PLAIN,
		rotation := Vector3.ZERO) -> void:
	var basis := Basis.from_euler(rotation)
	var previous := PackedVector3Array()
	for row in profile.size():
		var ring := PackedVector3Array()
		var level: Vector3 = profile[row]
		var origin := center + basis.y * level.x
		for i in sides:
			var angle := (i + 0.5) * TAU / sides
			ring.append(origin + basis.x * (cos(angle) * level.y) + basis.z * (sin(angle) * level.z))
		for i in sides:
			if row == 0:
				triangle(origin, ring[i - 1], ring[i], color, finish)
			else:
				quad(previous[i - 1], ring[i - 1], ring[i], previous[i], color, finish)
			if row == profile.size() - 1:
				triangle(origin, ring[i], ring[i - 1], color, finish)
		previous = ring


func oval(at: Vector3, radii: Vector3, color: Color, sides := 8, rotation := Vector3.ZERO) -> void:
	var profile := []
	for fraction: float in [-0.98, -0.72, -0.22, 0.32, 0.79, 0.98]:
		var width := sqrt(1.0 - fraction * fraction)
		profile.append(Vector3(fraction * radii.y, radii.x * width, radii.z * width))
	lathe(at, profile, sides, color, PLAIN, rotation)
