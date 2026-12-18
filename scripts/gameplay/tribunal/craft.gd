extends RefCounted

# Shared grain follows local surfaces so the painted flecks travel with the actors.
static var _grain: ImageTexture
static var _finishes: Dictionary = {}


static func _paint() -> ImageTexture:
	if not _grain:
		var image := Image.create(32, 32, false, Image.FORMAT_RGB8)
		var rng := RandomNumberGenerator.new()
		rng.seed = 3187
		for row in 32:
			for col in 32:
				var tone := rng.randf_range(0.87, 1.0)
				if rng.randf() < 0.055:
					tone *= 0.78
				image.set_pixel(col, row, Color(tone, tone, tone))
		image.generate_mipmaps()
		_grain = ImageTexture.create_from_image(image)
	return _grain


static func material(color: Color, glow := 0.0) -> StandardMaterial3D:
	var key := Vector2i(color.to_rgba32(), roundi(glow * 1000))
	if not _finishes.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.95
		if glow > 0:
			mat.emission_enabled = true
			mat.emission = color
			mat.emission_energy_multiplier = glow
		elif color.a < 1.0:
			mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		else:
			mat.albedo_texture = _paint()
			mat.uv1_triplanar = true
			mat.uv1_scale = Vector3.ONE * 0.64
			mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST_WITH_MIPMAPS
		_finishes[key] = mat
	return _finishes[key]


static func joint(parent: Node3D, pos: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pos
	parent.add_child(pivot)
	return pivot


static func _part(parent: Node3D, pos: Vector3, shape: Mesh, color: Color, glow: float) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = shape
	part.position = pos
	part.material_override = material(color, glow)
	parent.add_child(part)
	return part


static func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, glow := 0.0) -> MeshInstance3D:
	var shape := BoxMesh.new()
	shape.size = size
	return _part(parent, pos, shape, color, glow)


static func ball(parent: Node3D, pos: Vector3, size: Vector3, color: Color, glow := 0.0, sides := 10) -> MeshInstance3D:
	var shape := SphereMesh.new()
	shape.radial_segments = sides
	shape.rings = maxi(3, sides / 2 - 1)
	var part := _part(parent, pos, shape, color, glow)
	part.scale = size
	return part


static func taper(parent: Node3D, pos: Vector3, bottom: float, top: float, height: float, color: Color, sides := 8, glow := 0.0) -> MeshInstance3D:
	var shape := CylinderMesh.new()
	shape.radial_segments = sides
	shape.rings = 0
	shape.bottom_radius = bottom
	shape.top_radius = top
	shape.height = height
	return _part(parent, pos, shape, color, glow)


static func rod(parent: Node3D, start: Vector3, end: Vector3, radius: float, color: Color, sides := 8) -> MeshInstance3D:
	var part := taper(parent, (start + end) / 2, radius, radius, start.distance_to(end), color, sides)
	part.quaternion = Quaternion(Vector3.UP, start.direction_to(end))
	return part


# Bake static pieces together per joint. Animated lights and moving parts stay independent.
static func batch(root: Node3D) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	surface.set_smooth_group(-1)
	var has_faces := false
	for part in root.get_children():
		if not part is MeshInstance3D or part.has_meta("moving") or not part.visible:
			continue
		var mat := part.material_override as StandardMaterial3D
		if not mat or mat.albedo_texture != _grain or mat.emission_enabled:
			continue
		var vertices: PackedVector3Array = part.mesh.get_faces()
		if vertices.is_empty():
			continue
		has_faces = true
		surface.set_color(mat.albedo_color)
		for vertex in vertices:
			surface.add_vertex(part.transform * vertex)
		part.free()
	if has_faces:
		surface.generate_normals()
		surface.index()
		var combined := MeshInstance3D.new()
		combined.mesh = surface.commit()
		var finish := material(Color.WHITE).duplicate() as StandardMaterial3D
		finish.vertex_color_use_as_albedo = true
		finish.vertex_color_is_srgb = true
		combined.material_override = finish
		root.add_child(combined)
