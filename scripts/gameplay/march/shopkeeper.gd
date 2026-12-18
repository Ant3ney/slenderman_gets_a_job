extends "res://scripts/gameplay/bakery/worker.gd"

const HAIR_TINT := Color("#ccc3b8")


func _init() -> void:
	super("customer")
	for cloth: MeshInstance3D in [apron, _skirt]:
		var surface := cloth.mesh.surface_get_arrays(0)
		var colors: PackedColorArray = surface[Mesh.ARRAY_COLOR]
		for i in colors.size():
			colors[i] = Color(Color("#6e4032"), CLOTH)
		surface[Mesh.ARRAY_COLOR] = colors
		var linen := ArrayMesh.new()
		linen.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, surface)
		linen.surface_set_material(0, cloth.mesh.surface_get_material(0))
		cloth.mesh = linen


func _build_head() -> void:
	var face := Kit.new()
	var eyes := Kit.new()
	face.lathe(Vector3(0, 0.21, 0.009), [Vector3(-0.188, 0.158, 0.151),
		Vector3(-0.107, 0.204, 0.184), Vector3(0.119, 0.201, 0.183),
		Vector3(0.209, 0.168, 0.147)], 8, _skin)
	face.oval(Vector3(0, 0.318, -0.084), Vector3(0.247, 0.19, 0.218), HAIR_TINT)
	face.oval(Vector3(-0.087, 0.398, 0.078), Vector3(0.219, 0.086, 0.155),
		HAIR_TINT.lightened(0.09), 7, Vector3(0, 0, 0.37))
	face.box(Vector3(0, 0.167, 0.194), Vector3(0.059, 0.066, 0.074), _skin.darkened(0.07))
	face.box(Vector3(0, 0.226, 0.237), Vector3(0.071, 0.017, 0.014), INK)
	for side: int in [-1, 1]:
		face.oval(Vector3(0.201 * side, 0.187, 0.02), Vector3(0.053, 0.067, 0.041), _skin, 6)
		face.box(Vector3(side * 0.194, 0.293, 0.051), Vector3(0.065, 0.146, 0.143), HAIR_TINT)
		face.box(Vector3(side * 0.084, 0.283, 0.194), Vector3(0.099, 0.031, 0.021),
			HAIR_TINT, Kit.PLAIN, Vector3(0, 0, -0.15 * side))
		face.box(Vector3(side * 0.187, 0.227, 0.142), Vector3(0.018, 0.017, 0.2),
			INK, Kit.PLAIN, Vector3(0, -0.29 * side, 0))
		for border: int in [-1, 1]:
			face.box(Vector3(side * 0.094, 0.211 + 0.057 * border, 0.237), Vector3(0.148, 0.018, 0.02), INK)
			face.box(Vector3(side * 0.094 + 0.066 * border, 0.211, 0.237), Vector3(0.016, 0.12, 0.02), INK)
		eyes.box(Vector3(side * 0.079, 0, 0), Vector3(0.032, 0.069, 0.018), INK)
	_head = face.build(_chest, Vector3(0, _height + 0.041, 0))
	_eyes = eyes.build(_head, Vector3(0, 0.209, 0.191))
	_expression()
