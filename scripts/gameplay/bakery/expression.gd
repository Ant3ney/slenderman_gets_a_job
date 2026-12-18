extends RefCounted

const Worker := preload("res://scripts/gameplay/bakery/worker.gd")
const Kit := preload("res://scripts/gameplay/passage/facets.gd")

var actor: Worker
var _grin: Node3D
var _lids: Node3D


func _init(baker: Worker) -> void:
	actor = baker
	if actor.tall:
		return
	var lips := Kit.new()
	var enamel := Color("#fff4cf")
	for side in [-1, 1]:
		var edge := Vector3(side * 0.077, 0.038, 0)
		var base := Vector3(side * 0.041, -0.033, 0)
		lips.quad(edge, base, Vector3(0, -0.038, 0), Vector3(0, 0.021, 0), Color("#321020"))
		lips.quad(edge, Vector3(side * 0.052, 0.013, 0.002), Vector3(0, 0.004, 0.002),
			Vector3(0, 0.022, 0.002), enamel)
		lips.triangle(Vector3(0, -0.013, 0.003), base, Vector3(0, -0.036, 0.003), Color("#db6050"))
	_grin = lips.build(actor.head, actor._mouth.position + Vector3(0, -0.007, 0.013))
	var eyes := Kit.new()
	for side in [-1, 1]:
		for corner in [-1, 1]:
			eyes.box(Vector3(side * 0.078 + corner * 0.019, 0, 0), Vector3(0.049, 0.013, 0.018),
				Worker.INK, Kit.PLAIN, Vector3(0, 0, -corner * 0.47))
	_lids = eyes.build(actor.head, actor._eyes.position + Vector3(0, 0, 0.004))
	reset()


func reset() -> void:
	actor.chest.rotation.y = 0.0
	actor.chest.rotation.z = 0.0
	if not actor.tall:
		actor._eyes.show()
		actor._mouth.show()
		actor.cap.rotation.z = 0.0
		_grin.hide()
		_lids.hide()


func close_eyes(closed: bool) -> void:
	actor._eyes.visible = not closed
	_lids.visible = closed


func sing_note(width: float, height: float) -> void:
	actor._mouth.hide()
	actor._smile.hide()
	_grin.show()
	_grin.scale.x = width
	_grin.scale.y = height
