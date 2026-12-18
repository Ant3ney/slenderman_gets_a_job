extends Node3D

const SIDES := 5
const SHADER := preload("res://scripts/gameplay/passage/blaze.gdshader")
static var _geometry: ArrayMesh

var light_scale := 1.0
var _glow := OmniLight3D.new()
var _material := ShaderMaterial.new()


func _ready() -> void:
	hide()
	if not _geometry:
		_geometry = _build()
	var flames := MeshInstance3D.new()
	flames.mesh = _geometry
	flames.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material.shader = SHADER
	flames.material_override = _material
	add_child(flames)
	_glow.omni_range = 6.4
	_glow.light_color = Color("#ff7224")
	add_child(_glow)


func burn(t: float, strength: float) -> void:
	var heat := clampf(strength, 0, 1)
	visible = heat > 0.001
	if not visible:
		return
	_material.set_shader_parameter(&"seconds", t)
	_material.set_shader_parameter(&"heat", heat)
	_glow.visible = light_scale > 0.0
	if not _glow.visible:
		return
	var flare := 0.27 * sin(t * 7.3) + 0.18 * sin(t * 13.9)
	_glow.position = Vector3(sin(t * 3.2) * 0.72, 0.25 + heat * (1.1 + flare), 0.17)
	_glow.light_energy = light_scale * heat * (3.1 + flare * 1.7)


# A single indexed draw for the whole strip. Each ring carries its source,
# radial direction and rise fraction so seeking the song also seeks the sparks.
static func _build() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start := 0
	var rng := RandomNumberGenerator.new()
	rng.seed = 2194
	for row in 3:
		var count := 12 + 4 * row
		for i in count:
			var x := 6.0 * (i + rng.randf_range(0.22, 0.78)) / count - 3.0
			var z := 0.38 * (row - 1) + rng.randf_range(-0.14, 0.14)
			var height := (3.8 - row * 1.28) * rng.randf_range(0.56, 1.0)
			var radius := (0.56 - 0.13 * row) * rng.randf_range(0.67, 1.1)
			start = _plume(surface, start, Vector3(x, height, z), radius, rng.randf() * TAU, 9)
	for i in 161:
		var source := Vector3(rng.randf_range(-3, 3), rng.randf_range(2, 6), rng.randf_range(-0.6, 0.6))
		var size := rng.randf_range(0.048, 0.11) if i % 6 == 0 else rng.randf_range(0.01, 0.043)
		start = _plume(surface, start, source, -size, rng.randf() * TAU, 2)
	var mesh := surface.commit()
	mesh.custom_aabb = AABB(Vector3(-5, -0.1, -2), Vector3(10, 6.5, 4))
	return mesh


static func _plume(surface: SurfaceTool, first: int, source: Vector3, radius: float,
		phase: float, rings: int) -> int:
	var sides := SIDES if radius > 0 else 3
	surface.set_uv2(Vector2(radius, phase))
	for level in rings + 1:
		for side in sides:
			var angle := phase + TAU * side / sides
			surface.set_uv(Vector2(cos(angle), sin(angle)))
			surface.set_color(Color(float(level) / rings, 0, 0))
			surface.add_vertex(source)
			if level == 0:
				continue
			var a := first + level * sides + side
			var b := first + level * sides + (side + 1) % sides
			for j in [a, b, b - sides, a, b - sides, a - sides]:
				surface.add_index(j)
	return first + sides * (rings + 1)
