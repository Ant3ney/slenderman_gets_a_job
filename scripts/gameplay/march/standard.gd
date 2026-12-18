extends Node3D

const Kit := preload("res://scripts/gameplay/tribunal/kit.gd")
const Soldier := preload("res://scripts/gameplay/march/soldier.gd")
const Direction := preload("res://scripts/gameplay/march/direction.gd")

var bearer := Soldier.new(2)
var pole := Node3D.new()
var cloth := MeshInstance3D.new()
var _silk := ShaderMaterial.new()


func _init() -> void:
	add_child(bearer)
	bearer.slung = true
	add_child(pole)
	var wood := Kit.new()
	wood.rod(Vector3(0, 0.595, 0), Vector3(0, 3.525, 0), 0.029, Color("#714325"), -1, Kit.WOOD)
	wood.rod(Vector3(0, 3.49, 0), Vector3(0, 3.556, 0), 0.055, Color("#cd9e52"))
	wood.oval(Vector3(0, 3.572, 0), Vector3.ONE * 0.073, Color("#ffbf56"))
	wood.build(pole)
	var fabric := QuadMesh.new()
	fabric.size = Vector2(1.938, 1.02)
	fabric.subdivide_width = 28
	fabric.subdivide_depth = 8
	cloth.mesh = fabric
	_silk.shader = preload("res://scripts/gameplay/march/banner.gdshader")
	cloth.material_override = _silk
	cloth.position = Vector3(0.966, 2.928, 0.0)
	pole.add_child(cloth)


func play(c: Direction, stride: float) -> void:
	var number := c.exchange
	var leaving := number in [10, 38, 49] and c.progress < 0.236
	visible = number in [9, 37, 48, 52, 53] or leaving
	if not visible:
		return
	var rise := 0.0 if number == 53 else 1.0 - smoothstep(0, 0.314, c.progress)
	if leaving:
		rise = smoothstep(0.03, 0.236, c.progress)
	var x := -3.01 if number < 48 else 0.985
	if number < 52:
		x += signf(x) * 5.631 * rise
	bearer.position = Vector3(x, 0, -2.735)
	bearer.rotation.y = signf(x) * (1.0 if leaving else -1.0) * sin(rise * PI) * 0.824
	bearer.walk(c.beat, stride, c.ranks)
	var sway := sin(c.beat * PI) * stride * (0.0 if c.reduced_motion else 1.0)
	pole.position = bearer.position + Vector3(0.167, -0.517 * rise + 0.031 * sway, 0.289)
	pole.rotation.z = 0.029 * sway
	_silk.set_shader_parameter(&"wind", 0.0 if c.reduced_motion else c.time)
	bearer.reach(0, bearer.to_local(pole.to_global(Vector3.UP * (0.914 + 0.314 * rise))))
	bearer.reach(1, bearer.to_local(pole.to_global(Vector3.UP * (1.383 + 0.319 * rise))))
